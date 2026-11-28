(** Exhaustive unit suite for OCaml 5.5 Algebraic Effects in {!Ocaml_serde.Effects}. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

(** Alias for {!Ocaml_serde.Dom}. *)
module Dom = Ocaml_serde.Dom

(** Alias for {!Ocaml_serde.Scalar}. *)
module Scalar = Ocaml_serde.Scalar

(** Alias for {!Ocaml_serde.Record}. *)
module Record = Ocaml_serde.Record

(** Alias for {!Ocaml_serde.Sql}. *)
module Sql = Ocaml_serde.Sql

(** Alias for {!Ocaml_serde.Effects}. *)
module E = Ocaml_serde.Effects

(** Simple item record for NDJSON and SQL ambient effects tests. *)
type row_item = {
  id : int;  (** Item ID. *)
  tag : string;  (** Item tag. *)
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

(** Exercises all 5 algebraic effects, all [Effect.Deep] handlers, and unhandled fallbacks.
    @param ctx Assertion context.
    @return [()]. *)
let test_effects_and_handlers ctx =
  let item_sc =
    Record.object_ "items" (fun id tag -> { id; tag })
    |> Record.field "id" Scalar.int (fun r -> r.id)
    |> Record.field "tag" Scalar.string (fun r -> r.tag)
    |> Record.seal
  in

  (* 1. Unhandled algebraic effects raise Effect.Unhandled when no handler is installed *)
  let assert_unhandled label fn =
    try
      let _ = fn () in
      R.fail ctx (label ^ ": expected Effect.Unhandled")
    with Effect.Unhandled _ -> R.assert_true ctx label true
  in
  assert_unhandled "unhandled stream_parse" (fun () -> E.stream_parse_json ());
  assert_unhandled "unhandled ndjson write" (fun () ->
      E.stream_encode_ndjson item_sc (List.to_seq [ { id = 1; tag = "a" } ]));
  assert_unhandled "unhandled sql" (fun () ->
      E.query_ambient (Sql.Shape.scalar Scalar.int) "SELECT 1");
  assert_unhandled "unhandled ref" (fun () ->
      E.resolve_ref_ambient "https://example.com/s.json");

  (* 2. stream_parse_json WITHOUT telemetry handler (exercises try_telemetry Unhandled no-op) *)
  let res_no_tel =
    E.with_string_stream [ "{\"ok\":"; "true}" ] (fun () ->
        E.stream_parse_json ())
  in
  ok ctx "stream_parse no telemetry" res_no_tel (fun d ->
      ok ctx "close" (Dom.close d) (fun () -> ()));

  (* 3. stream_parse_json + stream_encode_ndjson WITH telemetry & buffer sink *)
  let (parse_res, events) =
    E.with_telemetry (fun () ->
        E.with_string_stream [ "[1,"; "2,"; "3]" ] (fun () ->
            E.stream_parse_json ()))
  in
  ok ctx "stream_parse with telemetry" parse_res (fun d ->
      ok ctx "to_str" (Dom.to_string d) (fun s ->
          R.assert_string_eq ctx "[1,2,3]" "[1,2,3]" s));
  R.assert_int_eq ctx "1 telemetry event" 1 (List.length events);

  let ((enc_res, out_buf), enc_events) =
    E.with_telemetry (fun () ->
        E.with_buffer_sink (fun () ->
            E.stream_encode_ndjson item_sc
              (List.to_seq [ { id = 1; tag = "x" }; { id = 2; tag = "y" } ])))
  in
  ok ctx "ndjson count" enc_res (fun n -> R.assert_int_eq ctx "2" 2 n);
  R.assert_true ctx "has tag y" (String.includes ~affix:"\"tag\":\"y\"" out_buf);
  R.assert_int_eq ctx "1 ndjson telemetry" 1 (List.length enc_events);

  (* Failing Write_chunk handler propagation *)
  let fail_sink () =
    Effect.Deep.try_with
      (fun () ->
        E.stream_encode_ndjson item_sc (List.to_seq [ { id = 1; tag = "x" } ]))
      ()
      {
        Effect.Deep.effc =
          (fun (type a) (eff : a Effect.t) ->
            match eff with
            | E.Write_chunk _ ->
                Some
                  (fun (k : (a, _) Effect.Deep.continuation) ->
                    Effect.Deep.continue k
                      (Error (Error.make Error.Io "disk full")))
            | _ -> None);
      }
  in
  err_code ctx "write_chunk io err" Error.Io (fail_sink ());

  (* 4. Ambient SQL execution: with_mock_sql_rows & with_sql_executor *)
  let mock_rs : Sql.Value.rowset =
    {
      Sql.Value.Rowset.columns = [| "id"; "tag" |];
      rows = [| [| Sql.Value.Int64 7L; Sql.Value.Text "ambient" |] |];
    }
  in
  let (q_res, reqs) =
    E.with_mock_sql_rows mock_rs (fun () ->
        let _ =
          E.exec_insert_ambient ~dialect:Sql.Dialect.Postgres item_sc
            { id = 7; tag = "ambient" }
        in
        E.query_ambient ~params:[| Sql.Value.Int64 7L |]
          (Sql.Shape.record item_sc) "SELECT id, tag FROM items WHERE id = $1")
  in
  ok ctx "ambient query" q_res (fun r ->
      R.assert_int_eq ctx "id=7" 7 r.id;
      R.assert_string_eq ctx "ambient" "ambient" r.tag);
  R.assert_int_eq ctx "2 recorded sql reqs" 2 (List.length reqs);

  let custom_sql =
    E.with_sql_executor
      (fun req ->
        if String.includes ~affix:"FAIL" req.E.sql then
          Error (Error.make Error.Sql_syntax "bad sql")
        else Ok mock_rs)
      (fun () -> E.query_ambient (Sql.Shape.record item_sc) "FAIL")
  in
  err_code ctx "custom sql err" Error.Sql_syntax custom_sql;

  (* 5. Resolve_schema_ref + pass-through (_ -> None) in both handlers *)
  let catalog = [ ("urn:user", "{\"type\":\"object\"}") ] in
  let (r_hit, pass_evs) =
    E.with_ref_resolver catalog (fun () ->
        E.with_telemetry (fun () -> E.resolve_ref_ambient "urn:user"))
  in
  ok ctx "ref hit" r_hit (fun _ -> ());
  R.assert_int_eq ctx "0 tel evs" 0 (List.length pass_evs);
  let (r_miss, miss_evs) =
    E.with_telemetry (fun () ->
        E.with_ref_resolver catalog (fun () ->
            Effect.perform
              (E.Serde_telemetry
                 {
                   E.axis = "json";
                   op = "ref_check";
                   items = 1;
                   elapsed_ns = 0L;
                 });
            E.resolve_ref_ambient "urn:missing"))
  in
  err_code ctx "ref miss" Error.Not_found r_miss;
  R.assert_int_eq ctx "1 passthrough tel ev" 1 (List.length miss_evs)

(** Executes all test cases in [test_effects].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "effects"
    [ { R.name = "effects_and_handlers"; fn = test_effects_and_handlers } ]

(** Process entrypoint for [test_effects]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
