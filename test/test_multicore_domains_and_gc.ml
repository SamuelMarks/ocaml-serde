(** 8-Domain concurrent OCaml 5.5 multicore & [Gc.compact ()] torture suite for {!Ocaml_serde.Domains} and {!Ocaml_serde.version}. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

(** Alias for {!Ocaml_serde.Payload}. *)
module Payload = Ocaml_serde.Payload

(** Alias for {!Ocaml_serde.Json_value}. *)
module J = Ocaml_serde.Json_value

(** Alias for {!Ocaml_serde.Scalar}. *)
module Scalar = Ocaml_serde.Scalar

(** Alias for {!Ocaml_serde.Record}. *)
module Record = Ocaml_serde.Record

(** Alias for {!Ocaml_serde.Sql}. *)
module Sql = Ocaml_serde.Sql

(** Alias for {!Ocaml_serde.Domains}. *)
module Domains = Ocaml_serde.Domains

(** Metric record decoded, encoded, and SQL-hydrated concurrently across 8 Domains. *)
type metric = {
  id : int;  (** Metric identifier. *)
  name : string;  (** Metric key. *)
  value : float;  (** Observed sample value. *)
}

(** Asserts an [Ok] result with {!Error.pp}.
    @param ctx Assertion context.
    @param label Diagnostic label.
    @param res Result under test.
    @param k Continuation invoked on [Ok].
    @return [()]. *)
let ok ctx label res k = R.assert_ok ~pp_err:Error.pp ctx label res k

(** Asserts an [Error] result with expected {!Error.code}.
    @param ctx Assertion context.
    @param label Diagnostic label.
    @param code Expected error classification code.
    @param res Result under test.
    @return [()]. *)
let err_code ctx label code res =
  R.assert_err_code ~eq_code:Error.code_equal
    ~pp_code:(fun fmt c -> Format.pp_print_string fmt (Error.code_to_string c))
    ~get_code:(fun (e : Error.t) -> e.Error.code)
    ctx label code res

(** Exercises {!Ocaml_serde.version}, all {!Domains} parallel batch functions, and 8-Domain concurrent GC stress.
    @param ctx Assertion context.
    @return [()]. *)
let test_domains_and_gc_torture ctx =
  ok ctx "version" (Ocaml_serde.version ()) (fun v ->
      R.assert_string_eq ctx "0.1.0" "0.1.0" v);

  let m_sc =
    Record.object_ "metric" (fun id name value -> { id; name; value })
    |> Record.field "id" Scalar.int (fun m -> m.id)
    |> Record.field "name" Scalar.string (fun m -> m.name)
    |> Record.field "value" Scalar.float (fun m -> m.value)
    |> Record.seal
  in

  (* Empty batch & 1-domain sequential fastpaths *)
  R.assert_int_eq ctx "empty parse" 0
    (Array.length (Domains.parse_json_batch [||]));
  R.assert_int_eq ctx "1-dom parse" 1
    (Array.length
       (Domains.parse_json_batch ~domains:1 [| Payload.of_string "1" |]));

  let items =
    Array.init 64 (fun i ->
        {
          id = i;
          name = Printf.sprintf "m_%d" i;
          value = Float.of_int i *. 1.5;
        })
  in
  let enc_res =
    Domains.encode_records_parallel ~domains:8 ~canonical:true m_sc items
  in
  R.assert_int_eq ctx "64 encoded" 64 (Array.length enc_res);

  let payloads =
    Array.map
      (fun r ->
        match r with
        | Ok s -> Payload.of_bigstring (Payload.bigstring_of_string s)
        | Error _ -> Payload.of_string "{}")
      enc_res
  in
  let parsed = Domains.parse_json_batch payloads in
  R.assert_int_eq ctx "64 parsed" 64 (Array.length parsed);
  let canon = Domains.canonicalize_json_batch ~domains:4 payloads in
  R.assert_int_eq ctx "64 canon" 64 (Array.length canon);
  let decoded = Domains.decode_records_parallel ~domains:8 m_sc payloads in
  R.assert_int_eq ctx "64 decoded" 64 (Array.length decoded);
  ok ctx "decoded[63]" decoded.(63) (fun m ->
      R.assert_int_eq ctx "id=63" 63 m.id);

  (* validate_json_batch: valid, invalid schema mismatch, malformed JSON, and invalid schema *)
  let schema = Record.to_json_schema m_sc in
  let val_outcomes =
    Domains.validate_json_batch ~domains:4 ~schema
      [|
        Payload.of_string "{\"id\":1,\"name\":\"ok\",\"value\":1.0}";
        Payload.of_string "{\"id\":\"wrong\"}";
        Payload.of_string "{malformed";
      |]
  in
  ok ctx "valid true" val_outcomes.(0) (fun b -> R.assert_true ctx "valid" b);
  ok ctx "mismatch false" val_outcomes.(1) (fun b ->
      R.assert_false ctx "invalid" b);
  err_code ctx "malformed err" Error.Parse val_outcomes.(2);

  let bad_sc_out =
    Domains.validate_json_batch ~schema:(J.int 5) [| Payload.of_string "{}" |]
  in
  err_code ctx "bad schema type" Error.Type_mismatch bad_sc_out.(0);
  (match
     J.of_string
       "{\"$defs\":{\"x\":{\"type\":\"integer\"}},\"$ref\":\"#/$defs/x\"}"
   with
  | Error _ -> ()
  | Ok ref_schema ->
      for step = 1 to 25 do
        let _ =
          Ocaml_serde.Raw_ffi.ocaml_serde_test_set_fail_alloc_at
            (Int32.of_int step)
        in
        let _ =
          Domains.validate_json_batch ~domains:1 ~schema:ref_schema
            [| Payload.of_string "1" |]
        in
        let _ = Ocaml_serde.Raw_ffi.ocaml_serde_test_reset_alloc () in
        ()
      done);

  (* hydrate_sql_chunks_parallel: empty, success, and error propagation *)
  ok ctx "empty sql chunks" (Domains.hydrate_sql_chunks_parallel m_sc [||])
    (fun a -> R.assert_int_eq ctx "0" 0 (Array.length a));
  let make_chunk base =
    {
      Sql.Value.Rowset.columns = [| "id"; "name"; "value" |];
      rows =
        Array.init 8 (fun k ->
            let idx = base + k in
            [|
              Sql.Value.Int64 (Int64.of_int idx);
              Sql.Value.Text (Printf.sprintf "c_%d" idx);
              Sql.Value.Float (Float.of_int idx);
            |]);
    }
  in
  let chunks = Array.init 8 (fun c -> make_chunk (c * 8)) in
  ok ctx "8 sql chunks"
    (Domains.hydrate_sql_chunks_parallel ~domains:8 m_sc chunks)
    (fun all_rows ->
      R.assert_int_eq ctx "64 rows" 64 (Array.length all_rows);
      R.assert_int_eq ctx "last id 63" 63 all_rows.(63).id);

  let bad_chunk : Sql.Value.rowset =
    {
      Sql.Value.Rowset.columns = [| "id" |];
      rows = [| [| Sql.Value.Null |] |];
    }
  in
  err_code ctx "sql chunk err" Error.Sql_unexpected_null
    (Domains.hydrate_sql_chunks_parallel ~domains:2 m_sc
       [| make_chunk 0; bad_chunk |]);

  (* 8-Domain concurrent torture loop + Gc.compact () *)
  let workers =
    Array.init 8 (fun dom_id ->
        Domain.spawn (fun () ->
            let ok_all = ref true in
            for iter = 0 to 15 do
              let m =
                {
                  id = (dom_id * 100) + iter;
                  name = "torture";
                  value = 3.14;
                }
              in
              match Record.to_json_string m_sc m with
              | Error _ -> ok_all := false
              | Ok js -> (
                  match Record.of_json_string m_sc js with
                  | Error _ -> ok_all := false
                  | Ok m2 ->
                      if not (Int.equal m.id m2.id) then ok_all := false)
            done;
            !ok_all))
  in
  Gc.full_major ();
  Gc.compact ();
  Array.iter
    (fun d -> R.assert_true ctx "domain worker ok" (Domain.join d))
    workers;
  Gc.compact ()

(** Executes all test cases in [test_multicore_domains_and_gc].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "multicore_domains_and_gc"
    [ { R.name = "domains_and_gc_torture"; fn = test_domains_and_gc_torture } ]

(** Process entrypoint for [test_multicore_domains_and_gc]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
