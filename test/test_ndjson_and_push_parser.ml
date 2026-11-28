(** Exhaustive unit and 1-byte chunk torture suite for {!Ocaml_serde.Ndjson} and {!Ocaml_serde.Push_parser}. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

(** Alias for {!Ocaml_serde.Json_value}. *)
module J = Ocaml_serde.Json_value

(** Alias for {!Ocaml_serde.Dom}. *)
module Dom = Ocaml_serde.Dom

(** Alias for {!Ocaml_serde.Payload}. *)
module Payload = Ocaml_serde.Payload

(** Alias for {!Ocaml_serde.Parse_options}. *)
module Parse_options = Ocaml_serde.Parse_options

(** Alias for {!Ocaml_serde.Ndjson}. *)
module Ndjson = Ocaml_serde.Ndjson

(** Alias for {!Ocaml_serde.Push_parser}. *)
module Push_parser = Ocaml_serde.Push_parser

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

(** Exercises 100% of {!Ndjson} line/batch/sequence codecs.
    @param ctx Assertion context.
    @return [()]. *)
let test_ndjson ctx =
  err_code ctx "nul in line" Error.Invalid_argument
    (Ndjson.parse_line_dom "a\x00b");
  ok ctx "parse_line_dom" (Ndjson.parse_line_dom "{\"id\":1}\r\n") (fun d ->
      ok ctx "close" (Dom.close d) (fun () -> ()));
  ok ctx "parse_line_value" (Ndjson.parse_line_value "{\"id\":2}\n") (fun v ->
      R.assert_true ctx "id=2" (J.equal v (J.object_ [ ("id", J.int 2) ])));
  err_code ctx "bad line" Error.Parse (Ndjson.parse_line_value "{bad\n");

  let sample = "{\"a\":1}\n\n   \r\n{\"a\":2}\r\n" in
  ok ctx "parse_all_dom" (Ndjson.parse_all_dom sample) (fun arr_d ->
      ok ctx "serialize_dom" (Ndjson.serialize_dom arr_d) (fun out ->
          R.assert_true ctx "has a:2" (String.includes ~affix:"{\"a\":2}" out));
      ok ctx "close" (Dom.close arr_d) (fun () -> ()));
  ok ctx "non-array serialize_dom" (Dom.empty_object ()) (fun obj_d ->
      err_code ctx "type mismatch" Error.Type_mismatch
        (Ndjson.serialize_dom obj_d));

  ok ctx "parse_values" (Ndjson.parse_values sample) (fun vs ->
      R.assert_int_eq ctx "2" 2 (List.length vs);
      ok ctx "serialize_values" (Ndjson.serialize_values vs) (fun encoded ->
          ok ctx "roundtrip" (Ndjson.parse_values encoded) (fun vs2 ->
              R.assert_int_eq ctx "2 again" 2 (List.length vs2))));

  let seq_items =
    List.of_seq (Ndjson.to_seq ~options:Parse_options.jsonc sample)
  in
  R.assert_int_eq ctx "seq 2 non-blank" 2 (List.length seq_items);
  let seq_empty = List.of_seq (Ndjson.to_seq " \t\r\n") in
  R.assert_int_eq ctx "seq 0 blank" 0 (List.length seq_empty)

(** Exercises 100% of {!Push_parser} including 1-byte torture chunks, slices, and reuse.
    @param ctx Assertion context.
    @return [()]. *)
let test_push_parser_torture ctx =
  ok ctx "create" (Push_parser.create ()) (fun p ->
      R.assert_true ctx "valid" (Push_parser.is_valid p);
      let doc_str =
        "{\"users\":[{\"id\":1,\"tags\":[\"a\",\"b\"]},{\"id\":2,\"ok\":true}]}"
      in
      for i = 0 to String.length doc_str - 1 do
        let ch = String.sub doc_str i 1 in
        ok ctx "feed 1 byte" (Push_parser.feed_string p ch) (fun () -> ())
      done;
      ok ctx "status" (Push_parser.status p) (fun st ->
          R.assert_int_eq ctx "buffered" (String.length doc_str)
            st.Push_parser.buffered_bytes;
          R.assert_int_eq ctx "depth 0" 0 st.Push_parser.depth);
      ok ctx "finish_value" (Push_parser.finish_value p) (fun jv ->
          ok ctx "expected" (J.of_string doc_str) (fun exp ->
              R.assert_true ctx "torture eq" (J.equal exp jv)));

      (* Reuse parser with feed_bytes & feed_payload (String/Bytes/Bigstring) *)
      let b = Bytes.of_string "xx[10," in
      err_code ctx "feed_bytes oob" Error.Out_of_bounds
        (Push_parser.feed_bytes ~pos:4 ~len:5 p b);
      ok ctx "feed_bytes slice" (Push_parser.feed_bytes ~pos:2 ~len:4 p b)
        (fun () -> ());
      ok ctx "feed_payload str" (Push_parser.feed_payload p (Payload.of_string "20,"))
        (fun () -> ());
      ok ctx "feed_payload bytes"
        (Push_parser.feed_payload p (Payload.of_bytes (Bytes.of_string "30")))
        (fun () -> ());
      let bs = Payload.bigstring_of_string "]" in
      ok ctx "feed_payload bs"
        (Push_parser.feed_payload p (Payload.of_bigstring bs))
        (fun () -> ());
      ok ctx "finish_dom" (Push_parser.finish_dom p) (fun d ->
          ok ctx "to_str" (Dom.to_string d) (fun s ->
              R.assert_string_eq ctx "[10,20,30]" "[10,20,30]" s));

      (* Malformed finish resets cleanly, then full/prefix/suffix feed_bytes & close *)
      ok ctx "feed_bytes full"
        (Push_parser.feed_bytes p (Bytes.of_string "{}"))
        (fun () -> ());
      ok ctx "finish {}" (Push_parser.finish_value p) (fun _ -> ());
      ok ctx "feed_bytes prefix"
        (Push_parser.feed_bytes ~len:2 p (Bytes.of_string "{}extra"))
        (fun () -> ());
      ok ctx "finish prefix {}" (Push_parser.finish_value p) (fun _ -> ());
      ok ctx "feed_bytes suffix"
        (Push_parser.feed_bytes ~pos:1 p (Bytes.of_string "x{}"))
        (fun () -> ());
      ok ctx "finish suffix {}" (Push_parser.finish_value p) (fun _ -> ());
      ok ctx "feed bad" (Push_parser.feed_string p "{unclosed") (fun () -> ());
      err_code ctx "finish bad" Error.Parse (Push_parser.finish_dom p);
      ok ctx "close" (Push_parser.close p) (fun () -> ());
      R.assert_false ctx "closed" (Push_parser.is_valid p);
      err_code ctx "feed after close" Error.Closed_handle
        (Push_parser.feed_string p "{}"))

(** Executes all test cases in [test_ndjson_and_push_parser].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "ndjson_and_push_parser"
    [
      { R.name = "ndjson"; fn = test_ndjson };
      { R.name = "push_parser_torture"; fn = test_push_parser_torture };
    ]

(** Process entrypoint for [test_ndjson_and_push_parser]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
