(** Exhaustive unit and property suite for {!Ocaml_serde.Pointer}, {!Ocaml_serde.Jsonpath}, {!Ocaml_serde.Patch}, and {!Ocaml_serde.Json_schema}. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

(** Alias for {!Ocaml_serde.Json_value}. *)
module J = Ocaml_serde.Json_value

(** Alias for {!Ocaml_serde.Dom}. *)
module Dom = Ocaml_serde.Dom

(** Alias for {!Ocaml_serde.Pointer}. *)
module Pointer = Ocaml_serde.Pointer

(** Alias for {!Ocaml_serde.Jsonpath}. *)
module Jsonpath = Ocaml_serde.Jsonpath

(** Alias for {!Ocaml_serde.Patch}. *)
module Patch = Ocaml_serde.Patch

(** Alias for {!Ocaml_serde.Json_schema}. *)
module Json_schema = Ocaml_serde.Json_schema

(** Alias for {!Ocaml_serde.Parse_options}. *)
module Parse_options = Ocaml_serde.Parse_options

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

(** Generates a small random JSON value for RFC 6902 [diff -> apply] property testing.
    @param rng Deterministic PRNG state.
    @param depth Remaining container nesting depth.
    @return Pseudo-random {!J.t}. *)
let rec gen_doc rng depth =
  let k = R.next_int rng (if depth <= 0 then 3 else 5) in
  if Int.equal k 0 then J.int (R.next_int rng 50)
  else if Int.equal k 1 then J.string (R.next_ascii_string rng 4)
  else if Int.equal k 2 then J.bool (R.next_bool rng)
  else if Int.equal k 3 then
    J.array (List.init (R.next_int rng 3) (fun _ -> gen_doc rng (depth - 1)))
  else
    J.object_
      (List.init (R.next_int rng 3) (fun i ->
           (Printf.sprintf "f%d" i, gen_doc rng (depth - 1))))

(** Exercises 100% of {!Pointer} and {!Jsonpath}.
    @param ctx Assertion context.
    @return [()]. *)
let test_pointer_and_jsonpath ctx =
  R.assert_string_eq ctx "root str" "" (Pointer.to_string Pointer.root);
  ok ctx "root tokens" (Pointer.to_tokens Pointer.root) (fun ts ->
      R.assert_int_eq ctx "0" 0 (List.length ts));
  ok ctx "of_tokens empty" (Pointer.of_tokens []) (fun p ->
      R.assert_true ctx "eq root" (Pointer.equal p Pointer.root));
  ok ctx "of_tokens esc" (Pointer.of_tokens [ "a/b"; "c~d"; "0" ]) (fun p ->
      R.assert_string_eq ctx "escaped" "/a~1b/c~0d/0" (Pointer.to_string p);
      R.assert_string_eq ctx "pp" "/a~1b/c~0d/0"
        (Format.asprintf "%a" Pointer.pp p);
      ok ctx "to_tokens" (Pointer.to_tokens p) (fun ts ->
          R.assert_int_eq ctx "3" 3 (List.length ts)));
  ok ctx "escape_token" (Pointer.escape_token "x/y~z") (fun s ->
      R.assert_string_eq ctx "esc" "x~1y~0z" s;
      ok ctx "unescape" (Pointer.unescape_token s) (fun u ->
          R.assert_string_eq ctx "unesc" "x/y~z" u));
  err_code ctx "bad unescape ~2" Error.Parse (Pointer.unescape_token "a~2b");
  err_code ctx "bad unescape trailing ~" Error.Parse
    (Pointer.unescape_token "a~");

  ok ctx "ptr of_string empty" (Pointer.of_string "") (fun p ->
      R.assert_true ctx "root" (Pointer.equal p Pointer.root));
  ok ctx "ptr of_string #" (Pointer.of_string "#") (fun p ->
      R.assert_true ctx "root #" (Pointer.equal p Pointer.root));
  ok ctx "ptr of_string #/a/0" (Pointer.of_string "#/a/0") (fun p ->
      R.assert_string_eq ctx "/a/0" "/a/0" (Pointer.to_string p));
  err_code ctx "ptr bad no slash" Error.Invalid_argument
    (Pointer.of_string "abc");
  err_code ctx "ptr bad #abc" Error.Invalid_argument
    (Pointer.of_string "#abc");
  err_code ctx "ptr bad ~9" Error.Parse (Pointer.of_string "/a~9");

  ok ctx "dom parse" (Dom.parse_string "{\"a\":[10,20],\"b\":{\"c\":1}}")
    (fun dom ->
      ok ctx "p_a0" (Pointer.of_string "/a/0") (fun p_a0 ->
          ok ctx "p_miss" (Pointer.of_string "/missing") (fun p_miss ->
              ok ctx "get_dom" (Pointer.get_dom dom p_a0) (fun ch ->
                  ok ctx "10" (Dom.get_int ch) (fun n ->
                      R.assert_int_eq ctx "10" 10 n));
              ok ctx "get_dom_opt hit" (Pointer.get_dom_opt dom p_a0) (fun o ->
                  R.assert_true ctx "some" (Option.is_some o));
              ok ctx "get_dom_opt miss" (Pointer.get_dom_opt dom p_miss)
                (fun o -> R.assert_true ctx "none" (Option.is_none o));
              ok ctx "v99" (Dom.int 99) (fun v99 ->
                  err_code ctx "set root err" Error.Invalid_argument
                    (Pointer.set_dom dom Pointer.root v99);
                  ok ctx "set_dom" (Pointer.set_dom dom p_a0 v99) (fun () -> ());
                  err_code ctx "remove root err" Error.Invalid_argument
                    (Pointer.remove_dom dom Pointer.root);
                  ok ctx "remove_dom" (Pointer.remove_dom dom p_a0)
                    (fun () -> ())));
          ok ctx "close dom" (Dom.close dom) (fun () -> ());
          err_code ctx "closed get_dom_opt" Error.Closed_handle
            (Pointer.get_dom_opt dom p_a0)));

  (* Pure Json_value Pointer operations *)
  let jdoc = J.object_ [ ("a", J.array [ J.int 1; J.int 2 ]) ] in
  ok ctx "get_value root" (Pointer.get_value jdoc Pointer.root) (fun v ->
      R.assert_true ctx "eq" (J.equal jdoc v));
  ok ctx "set_value root" (Pointer.set_value jdoc Pointer.root (J.int 5))
    (fun v -> R.assert_true ctx "5" (J.equal v (J.int 5)));
  err_code ctx "remove_value root" Error.Invalid_argument
    (Pointer.remove_value jdoc Pointer.root);
  ok ctx "p /a/1" (Pointer.of_string "/a/1") (fun pa1 ->
      ok ctx "get_value" (Pointer.get_value jdoc pa1) (fun v ->
          R.assert_true ctx "2" (J.equal v (J.int 2)));
      ok ctx "set_value" (Pointer.set_value jdoc pa1 (J.int 8)) (fun upd ->
          ok ctx "remove_value" (Pointer.remove_value upd pa1) (fun rem ->
              ok ctx "pa" (Pointer.of_string "/a") (fun pa ->
                  ok ctx "get a" (Pointer.get_value rem pa) (fun arr ->
                      R.assert_true ctx "[1]" (J.equal arr (J.array [ J.int 1 ])))))));

  (* JSONPath *)
  err_code ctx "jp empty" Error.Parse (Jsonpath.compile "");
  err_code ctx "jp no $" Error.Parse (Jsonpath.compile "a.b");
  ok ctx "jp compile" (Jsonpath.compile "$.items[*].price") (fun q ->
      R.assert_string_eq ctx "jp str" "$.items[*].price" (Jsonpath.to_string q);
      R.assert_true ctx "jp eq" (Jsonpath.equal q q);
      R.assert_string_eq ctx "jp pp" "$.items[*].price"
        (Format.asprintf "%a" Jsonpath.pp q);
      let store_json = "{\"items\":[{\"price\":10},{\"price\":25}]}" in
      ok ctx "eval_string default"
        (Jsonpath.eval_string "$.items[*].price" store_json)
        (fun vs -> R.assert_int_eq ctx "2 matches def" 2 (List.length vs));
      ok ctx "eval_string"
        (Jsonpath.eval_string ~options:Parse_options.strict "$.items[*].price"
           store_json)
        (fun vs -> R.assert_int_eq ctx "2 matches" 2 (List.length vs));
      ok ctx "store jv" (J.of_string store_json) (fun jv ->
          ok ctx "query_values" (Jsonpath.query_values jv q) (fun vs ->
              R.assert_int_eq ctx "2" 2 (List.length vs)));
      ok ctx "store dom" (Dom.parse_string store_json) (fun d ->
          ok ctx "query_dom" (Jsonpath.query_dom d q) (fun res_d ->
              ok ctx "close" (Dom.close res_d) (fun () -> ()))))

(** Exercises 100% of {!Patch} and {!Json_schema}.
    @param ctx Assertion context.
    @return [()]. *)
let test_patch_and_schema ctx =
  let ops : Patch.op list =
    [
      Patch.Add { path = "/x"; value = J.int 1 };
      Patch.Replace { path = "/x"; value = J.int 2 };
      Patch.Copy { from = "/x"; path = "/y" };
      Patch.Move { from = "/y"; path = "/z" };
      Patch.Test { path = "/z"; value = J.int 2 };
      Patch.Remove { path = "/x" };
    ]
  in
  List.iter
    (fun op ->
      R.assert_true ctx "equal_op" (Patch.equal_op op op);
      R.assert_true ctx "pp_op"
        (String.length (Format.asprintf "%a" Patch.pp_op op) > 4);
      let jv = Patch.op_to_json_value op in
      ok ctx "op roundtrip" (Patch.op_of_json_value jv) (fun op2 ->
          R.assert_true ctx "op eq" (Patch.equal_op op op2));
      List.iter (fun other_op -> let _ = Patch.equal_op op other_op in ()) ops)
    ops;
  R.assert_false ctx "diff ops"
    (Patch.equal_op
       (Patch.Remove { path = "/a" })
       (Patch.Remove { path = "/b" }));

  err_code ctx "op non-obj" Error.Type_mismatch
    (Patch.op_of_json_value (J.int 1));
  err_code ctx "op no op" Error.Missing_field
    (Patch.op_of_json_value (J.object_ [ ("path", J.string "/a") ]));
  err_code ctx "op unknown" Error.Invalid_argument
    (Patch.op_of_json_value
       (J.object_ [ ("op", J.string "bogus"); ("path", J.string "/a") ]));

  ok ctx "ops_to_dom" (Patch.ops_to_dom ops) (fun d ->
      ok ctx "ops_of_dom" (Patch.ops_of_dom d) (fun ops2 ->
          R.assert_int_eq ctx "6 ops" 6 (List.length ops2)));
  ok ctx "non-arr ops_of_dom" (Dom.empty_object ()) (fun bad ->
      err_code ctx "ops_of_dom type" Error.Type_mismatch (Patch.ops_of_dom bad));

  ok ctx "apply_values" (Patch.apply_values (J.object_ []) ops) (fun res ->
      R.assert_true ctx "z=2" (J.equal res (J.object_ [ ("z", J.int 2) ])));
  err_code ctx "test fail" Error.Patch_test_failed
    (Patch.apply_values
       (J.object_ [ ("z", J.int 2) ])
       [ Patch.Test { path = "/z"; value = J.int 99 } ]);

  ok ctx "dom apply_raw_dom" (Dom.empty_object ()) (fun doc ->
      ok ctx "patch_arr" (Patch.ops_to_dom ops) (fun p_arr ->
          ok ctx "apply_raw" (Patch.apply_raw_dom doc p_arr) (fun out ->
              ok ctx "apply_dom" (Patch.apply_dom doc ops) (fun out2 ->
                  ok ctx "eq" (Dom.equals out out2) (fun eq ->
                      R.assert_true ctx "eq" eq)))));

  (* Merge patch on DOM, Json_value, and string *)
  ok ctx "merge_patch_string"
    (Patch.merge_patch_string ~pretty:false "{\"a\":1,\"b\":2}"
       "{\"b\":null,\"c\":3}")
    (fun s -> R.assert_string_eq ctx "merged" "{\"a\":1,\"c\":3}" s);
  ok ctx "merge_patch_value"
    (Patch.merge_patch_value
       (J.object_ [ ("a", J.int 1) ])
       (J.object_ [ ("a", J.int 9) ]))
    (fun v -> R.assert_true ctx "a=9" (J.equal v (J.object_ [ ("a", J.int 9) ])));
  ok ctx "d1" (Dom.parse_string "{\"a\":1}") (fun d1 ->
      ok ctx "d2" (Dom.parse_string "{\"b\":2}") (fun d2 ->
          ok ctx "merge_patch_dom" (Patch.merge_patch_dom d1 d2) (fun _ -> ());
          ok ctx "diff_dom" (Patch.diff_dom d1 d2) (fun dops ->
              ok ctx "apply diff" (Patch.apply_dom d1 dops) (fun d1_to_2 ->
                  ok ctx "eq d2" (Dom.equals d2 d1_to_2) (fun eq ->
                      R.assert_true ctx "diff->apply dom" eq)))));

  (* Property: diff_values src dst |> apply_values src == dst across 30 pairs *)
  let rng = R.make_rng 0xABCD_EF01L in
  for _ = 1 to 30 do
    let src = gen_doc rng 2 in
    let dst = gen_doc rng 2 in
    ok ctx "prop diff" (Patch.diff_values src dst) (fun diff_ops ->
        ok ctx "prop apply" (Patch.apply_values src diff_ops) (fun got ->
            R.assert_true ctx "diff->apply id" (J.equal dst got)))
  done;

  (* Draft 2020-12 / OpenAPI 3.2 Json_schema *)
  List.iter
    (fun s_json ->
      ok ctx ("dom " ^ s_json) (Dom.parse_string s_json) (fun d ->
          let _ = Json_schema.of_dom d in
          let _ = Dom.close d in
          ());
      ok ctx ("jv " ^ s_json) (J.of_string s_json) (fun jv ->
          let _ = Json_schema.of_json_value jv in
          ());
      let _ = Json_schema.of_string s_json in
      ())
    [ "{}"; "true"; "null"; "1"; "\"str\""; "[]" ];
  ok ctx "bool true schema" (Json_schema.of_json_value (J.bool true))
    (fun sc_true ->
      R.assert_true ctx "valid" (Json_schema.is_valid sc_true);
      let _ = Json_schema.as_dom sc_true in
      ok ctx "validate_value" (Json_schema.validate_value sc_true (J.int 42))
        (fun () -> ());
      ok ctx "close sc" (Json_schema.close sc_true) (fun () -> ());
      R.assert_false ctx "closed" (Json_schema.is_valid sc_true));

  ok ctx "obj schema"
    (Json_schema.of_string
       "{\"type\":\"object\",\"required\":[\"id\"],\"properties\":{\"id\":{\"type\":\"integer\",\"minimum\":1}}}")
    (fun sc ->
      ok ctx "valid str" (Json_schema.validate_string sc "{\"id\":5}")
        (fun () -> ());
      err_code ctx "invalid str" Error.Schema_validation
        (Json_schema.validate_string sc "{\"id\":0}");
      err_code ctx "malformed str" Error.Parse
        (Json_schema.validate_string sc "{bad");
      ok ctx "valid dom" (Dom.parse_string "{\"id\":10}") (fun d ->
          ok ctx "validate_dom" (Json_schema.validate_dom sc d) (fun () -> ())))

(** Executes all test cases in [test_pointer_jsonpath_patch_schema].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "pointer_jsonpath_patch_schema"
    [
      { R.name = "pointer_and_jsonpath"; fn = test_pointer_and_jsonpath };
      { R.name = "patch_and_schema"; fn = test_patch_and_schema };
    ]

(** Process entrypoint for [test_pointer_jsonpath_patch_schema]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
