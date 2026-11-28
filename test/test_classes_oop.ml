(** Exhaustive unit suite for all OOP wrapper classes in {!Ocaml_serde.Classes}. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

(** Alias for {!Ocaml_serde.Payload}. *)
module Payload = Ocaml_serde.Payload

(** Alias for {!Ocaml_serde.Json_value}. *)
module J = Ocaml_serde.Json_value

(** Alias for {!Ocaml_serde.Dom}. *)
module Dom = Ocaml_serde.Dom

(** Alias for {!Ocaml_serde.Patch}. *)
module Patch = Ocaml_serde.Patch

(** Alias for {!Ocaml_serde.Json_schema}. *)
module Json_schema = Ocaml_serde.Json_schema

(** Alias for {!Ocaml_serde.Push_parser}. *)
module Push_parser = Ocaml_serde.Push_parser

(** Alias for {!Ocaml_serde.Enum}. *)
module Enum = Ocaml_serde.Enum

(** Alias for {!Ocaml_serde.Scalar}. *)
module Scalar = Ocaml_serde.Scalar

(** Alias for {!Ocaml_serde.Record}. *)
module Record = Ocaml_serde.Record

(** Alias for {!Ocaml_serde.Sql}. *)
module Sql = Ocaml_serde.Sql

(** Alias for {!Ocaml_serde.Classes}. *)
module C = Ocaml_serde.Classes

(** Simple pair record used with {!C.record_codec_obj}. *)
type kv = {
  id : int;  (** Key ID. *)
  name : string;  (** Label text. *)
}

(** Asserts an [Ok] result with {!Error.pp}.
    @param ctx Assertion context.
    @param label Diagnostic label.
    @param res Result under test.
    @param k Continuation invoked on [Ok].
    @return [()]. *)
let ok ctx label res k = R.assert_ok ~pp_err:Error.pp ctx label res k

(** Exercises 100% of methods across all 8 OOP classes in {!Ocaml_serde.Classes}.
    @param ctx Assertion context.
    @return [()]. *)
let test_all_oop_classes ctx =
  (* 1. json_document *)
  ok ctx "parse root" (Dom.parse_string "{\"a\":[1,2],\"b\":true}") (fun dom ->
      let doc = new C.json_document dom in
      let _ = doc#root in
      ok ctx "doc kind" doc#kind (fun _ -> ());
      ok ctx "doc to_string" (doc#to_string ~canonical:true ()) (fun _ -> ());
      ok ctx "doc to_jv" doc#to_json_value (fun _ -> ());
      ok ctx "doc get_pointer" (doc#get_pointer "/a/0") (fun _ -> ());
      ok ctx "doc jsonpath" (doc#query_jsonpath "$.a[*]") (fun res ->
          ok ctx "close res" (Dom.close res) (fun () -> ()));
      ok ctx "doc merge_patch" (doc#apply_merge_patch "{\"c\":3}")
        (fun () -> ());
      ok ctx "doc json_patch"
        (doc#apply_json_patch
           [ Patch.Replace { path = "/c"; value = J.int 4 } ])
        (fun () -> ());
      ok ctx "doc close" doc#close (fun () -> ()));

  (* 2. json_object_view *)
  ok ctx "empty obj" (Dom.empty_object ()) (fun d_obj ->
      ok ctx "as obj" (Dom.Obj.of_dom d_obj) (fun raw_obj ->
          let ov = new C.json_object_view raw_obj in
          ok ctx "v1" (Dom.int 10) (fun v1 ->
              ok ctx "ov set" (ov#set "k" v1) (fun () -> ()));
          ok ctx "ov len" ov#length (fun n -> R.assert_int_eq ctx "1" 1 n);
          ok ctx "ov keys" ov#keys (fun ks ->
              R.assert_int_eq ctx "1" 1 (List.length ks));
          ok ctx "ov has" (ov#has "k") (fun h -> R.assert_true ctx "has" h);
          ok ctx "ov get" (ov#get "k") (fun _ -> ());
          ok ctx "ov remove" (ov#remove "k") (fun () -> ());
          ok ctx "ov clear" ov#clear (fun () -> ());
          ok ctx "ov close" ov#close (fun () -> ())));

  (* 3. json_array_view *)
  ok ctx "empty arr" (Dom.empty_array ()) (fun d_arr ->
      ok ctx "as arr" (Dom.Arr.of_dom d_arr) (fun raw_arr ->
          let av = new C.json_array_view raw_arr in
          ok ctx "v1" (Dom.int 1) (fun v1 ->
              ok ctx "av append" (av#append v1) (fun () -> ());
              ok ctx "av insert" (av#insert 0 v1) (fun () -> ());
              ok ctx "av replace" (av#replace 0 v1) (fun () -> ()));
          ok ctx "av len" av#length (fun n -> R.assert_int_eq ctx "2" 2 n);
          ok ctx "av get" (av#get 0) (fun _ -> ());
          ok ctx "av to_list" av#to_list (fun xs ->
              R.assert_int_eq ctx "2" 2 (List.length xs));
          ok ctx "av remove" (av#remove 0) (fun () -> ());
          ok ctx "av clear" av#clear (fun () -> ());
          ok ctx "av close" av#close (fun () -> ())));

  (* 4. push_parser_obj *)
  ok ctx "push create" (Push_parser.create ()) (fun pp ->
      let p_obj = new C.push_parser_obj pp in
      ok ctx "p feed" (p_obj#feed (Payload.of_string "{\"x\":")) (fun () -> ());
      ok ctx "p feed_str" (p_obj#feed_string "7}") (fun () -> ());
      ok ctx "p status" p_obj#status (fun _ -> ());
      ok ctx "p finish" p_obj#finish (fun d ->
          ok ctx "close d" (Dom.close d) (fun () -> ()));
      ok ctx "p close" p_obj#close (fun () -> ()));

  (* 5. schema_validator_obj *)
  ok ctx "sc compile"
    (Json_schema.of_string "{\"type\":\"object\",\"required\":[\"x\"]}")
    (fun sc ->
      let sv = new C.schema_validator_obj sc in
      ok ctx "d_valid" (Dom.parse_string "{\"x\":1}") (fun dv ->
          ok ctx "sv dom" (sv#validate_dom dv) (fun () -> ()));
      ok ctx "sv val" (sv#validate_value (J.object_ [ ("x", J.int 1) ]))
        (fun () -> ());
      ok ctx "sv str" (sv#validate_string "{\"x\":1}") (fun () -> ());
      ok ctx "sv close" sv#close (fun () -> ()));

  (* 6. enum_codec_obj *)
  ok ctx "enum make"
    (Enum.make ~name:"dir" ~equal:String.equal
       [ Enum.variant ~value:1 "north" "N" (); Enum.variant ~value:2 "south" "S" () ])
    (fun ec ->
      let eo = new C.enum_codec_obj ec in
      R.assert_int_eq ctx "2 wires" 2 (List.length eo#wire_names);
      ok ctx "eo to_str" (eo#to_string "N") (fun s ->
          ok ctx "eo of_str" (eo#of_string s) (fun v ->
              R.assert_string_eq ctx "N" "N" v));
      ok ctx "eo to_int" (eo#to_int "S") (fun i ->
          ok ctx "eo of_int" (eo#of_int i) (fun v ->
              R.assert_string_eq ctx "S" "S" v));
      ok ctx "eo to_json" (eo#to_json "N") (fun js ->
          ok ctx "eo of_json" (eo#of_json js) (fun v ->
              R.assert_string_eq ctx "N" "N" v)));

  (* 7. record_codec_obj *)
  let kv_sc =
    Record.object_ "kv" (fun id name -> { id; name })
    |> Record.field "id" Scalar.int (fun r -> r.id)
    |> Record.field "name" Scalar.string (fun r -> r.name)
    |> Record.seal
  in
  let ro = new C.record_codec_obj kv_sc in
  let item = { id = 1; name = "one" } in
  ok ctx "ro to_json" (ro#to_json ~canonical:true item) (fun js ->
      ok ctx "ro of_json" (ro#of_json js) (fun x ->
          R.assert_int_eq ctx "1" 1 x.id));
  ok ctx "ro to_dom" (ro#to_dom item) (fun d ->
      ok ctx "ro of_dom" (ro#of_dom d) (fun x ->
          R.assert_string_eq ctx "one" "one" x.name));
  ok ctx "ro to_form" (ro#to_form item) (fun f ->
      ok ctx "ro of_form" (ro#of_form f) (fun x ->
          R.assert_int_eq ctx "1" 1 x.id));
  ok ctx "ro ddl" (ro#to_sql_ddl ~pk:"id" Sql.Dialect.Sqlite) (fun _ -> ());
  ok ctx "ro dehyd_one" (ro#dehydrate_one item) (fun rs ->
      ok ctx "ro hyd_one" (ro#hydrate_one rs) (fun x ->
          R.assert_int_eq ctx "1" 1 x.id));
  ok ctx "ro dehyd_many" (ro#dehydrate_many [| item |]) (fun rs ->
      ok ctx "ro hyd_many" (ro#hydrate_many rs) (fun xs ->
          R.assert_int_eq ctx "1" 1 (Array.length xs)));

  (* 8. sql_shape_obj *)
  let so = new C.sql_shape_obj (Sql.Shape.scalar Scalar.int) in
  ok ctx "so dehyd" (so#dehydrate 55) (fun rs ->
      ok ctx "so hyd" (so#hydrate rs) (fun n -> R.assert_int_eq ctx "55" 55 n));
  ok ctx "so lit" (so#to_sql_literal ~dialect:Sql.Dialect.Postgres 55)
    (fun s -> R.assert_string_eq ctx "(55)" "(55)" s)

(** Executes all test cases in [test_classes_oop].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "classes_oop"
    [ { R.name = "all_oop_classes"; fn = test_all_oop_classes } ]

(** Process entrypoint for [test_classes_oop]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
