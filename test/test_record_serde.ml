(** Exhaustive unit and property suite for {!Ocaml_serde.Field_attr}, {!Ocaml_serde.Scalar}, and {!Ocaml_serde.Record}. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

(** Alias for {!Ocaml_serde.Int128}. *)
module Int128 = Ocaml_serde.Int128

(** Alias for {!Ocaml_serde.Decimal}. *)
module Decimal = Ocaml_serde.Decimal

(** Alias for {!Ocaml_serde.Json_value}. *)
module J = Ocaml_serde.Json_value

(** Alias for {!Ocaml_serde.Patch}. *)
module Patch = Ocaml_serde.Patch

(** Alias for {!Ocaml_serde.Case_rule}. *)
module Case_rule = Ocaml_serde.Case_rule

(** Alias for {!Ocaml_serde.Enum}. *)
module Enum = Ocaml_serde.Enum

(** Alias for {!Ocaml_serde.Field_attr}. *)
module FA = Ocaml_serde.Field_attr

(** Alias for {!Ocaml_serde.Scalar}. *)
module Scalar = Ocaml_serde.Scalar

(** Alias for {!Ocaml_serde.Record}. *)
module Record = Ocaml_serde.Record

(** Nested metadata record flattened or embedded inside {!account}. *)
type meta = {
  created_by : string;  (** Creator username. *)
  version : int;  (** Schema revision counter. *)
}

(** Full-featured record exercising all {!Record} field combinators. *)
type account = {
  id : int64;  (** Primary identifier. *)
  username : string;  (** Login handle. *)
  nickname : string option;  (** Optional display nickname. *)
  retries : int;  (** Defaulted retry counter. *)
  meta : meta;  (** Flattened metadata sub-record. *)
  backup_meta : meta option;  (** Optional nested sub-record. *)
  tags : string array;  (** Unique tag array. *)
  scores : int list;  (** Score list. *)
  labels : (string * string) list;  (** Key-value string map. *)
  extra : J.t;  (** Raw JSON pass-through payload. *)
}

(** Algebraic sum type exercising all 4 {!Record.Union.tagging} conventions and unmatched cases. *)
type event =
  | Ping  (** Unit event. *)
  | Count of int  (** Scalar payload event. *)
  | Meta_ev of meta  (** Record payload event. *)
  | Unlisted  (** Unregistered constructor exercising unknown-variant branches. *)

(** Record exercising required collection, nested, and raw JSON fields across JSON and form codecs. *)
type req_bundle = {
  rb_sc : int;  (** Required scalar. *)
  rb_opt : int option;  (** Optional scalar. *)
  rb_def : int;  (** Defaulted scalar. *)
  rb_nest : meta;  (** Required nested record. *)
  rb_opt_nest : meta option;  (** Optional nested record. *)
  rb_arr : meta array;  (** Array of nested schemas. *)
  rb_list : J.t list;  (** List of raw JSON values. *)
  rb_map : (string * meta) list;  (** Map of nested schemas. *)
  rb_raw : J.t;  (** Raw JSON value. *)
}

(** Recursive tree type exercising {!Record.fix} and [$defs]/[$ref]. *)
type tree = {
  label : string;  (** Node label. *)
  children : tree list;  (** Child subtrees. *)
}

(** Schema for {!meta} used to instantiate {!Record.Make}. *)
let meta_schema : meta Record.schema =
  Record.object_ ~doc:"Metadata record" "meta" (fun created_by version ->
      { created_by; version })
  |> Record.field
       ~attr:(FA.make ~min_len:1 ~max_len:32 ~doc:"creator" ())
       "created_by" Scalar.string
       (fun m -> m.created_by)
  |> Record.field_default ~omit_default:true ~default:1 "version" Scalar.int
       (fun m -> m.version)
  |> Record.seal

(** Functor-generated serde module for {!meta}. *)
module Meta_serde = Record.Make (struct
  (** Target record type. *)
  type t = meta

  (** Sealed schema for {!meta}. *)
  let schema = meta_schema
end)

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

(** Exercises 100% of {!Field_attr} and {!Scalar}.
    @param ctx Assertion context.
    @return [()]. *)
let test_field_attr_and_scalar ctx =
  let _ = FA.container () in
  let cont =
    FA.container ~rename_all:Case_rule.Snake_case
      ~rename_all_ser:Case_rule.Camel_case
      ~rename_all_de:Case_rule.Snake_case ~prefix:"p_" ~suffix:"_s"
      ~deny_unknown_fields:true ~tag_field:"kind" ()
  in
  let f_def = FA.default () in
  err_code ctx "empty field_name" Error.Invalid_argument
    (FA.resolve_ser_name FA.default_container f_def "");
  err_code ctx "empty rename_ser" Error.Invalid_argument
    (FA.resolve_ser_name FA.default_container (FA.make ~rename_ser:"" ()) "x");
  err_code ctx "empty rename ser" Error.Invalid_argument
    (FA.resolve_ser_name FA.default_container (FA.make ~rename:"" ()) "x");
  err_code ctx "empty rename_de" Error.Invalid_argument
    (FA.resolve_de_name FA.default_container (FA.make ~rename_de:"" ()) "x");
  err_code ctx "empty rename de" Error.Invalid_argument
    (FA.resolve_de_name FA.default_container (FA.make ~rename:"" ()) "x");
  err_code ctx "empty alias" Error.Invalid_argument
    (FA.accepted_de_names FA.default_container
       (FA.make ~aliases:[ "" ] ())
       "x");
  ok ctx "ser name" (FA.resolve_ser_name cont f_def "userId") (fun s ->
      R.assert_string_eq ctx "p_userId_s" "p_userId_s" s);
  ok ctx "de name" (FA.resolve_de_name cont f_def "userId") (fun s ->
      R.assert_string_eq ctx "p_user_id_s" "p_user_id_s" s);
  let f_ovr =
    FA.make ~rename:"base_n" ~rename_ser:"ser_n" ~rename_de:"de_n"
      ~aliases:[ "de_n"; "alt1" ] ~skip:false ~skip_serializing:false
      ~skip_serializing_if:(fun n -> Int.equal n 0)
      ~skip_deserializing:false ~flatten:false ~read_only:true ~write_only:true
      ~doc:"field doc" ~min:0.0 ~max:10.0 ~exclusive_min:true
      ~exclusive_max:true ~min_len:2 ~max_len:5 ~unique_items:true ()
  in
  ok ctx "ovr ser" (FA.resolve_ser_name FA.default_container f_ovr "x")
    (fun s -> R.assert_string_eq ctx "ser_n" "ser_n" s);
  ok ctx "ovr accepted"
    (FA.accepted_de_names FA.default_container f_ovr "x")
    (fun ns -> R.assert_int_eq ctx "dedup 2" 2 (List.length ns));
  let f_ren = FA.make ~rename:"only_ren" () in
  ok ctx "ren ser" (FA.resolve_ser_name cont f_ren "x") (fun s ->
      R.assert_string_eq ctx "only_ren" "only_ren" s);
  ok ctx "ren de" (FA.resolve_de_name cont f_ren "x") (fun s ->
      R.assert_string_eq ctx "only_ren" "only_ren" s);

  R.assert_true ctx "skip_ser_if 0" (FA.should_skip_ser f_ovr 0);
  R.assert_false ctx "skip_ser_if 5" (FA.should_skip_ser f_ovr 5);
  R.assert_true ctx "skip flag ser"
    (FA.should_skip_ser (FA.make ~skip:true ()) 1);
  R.assert_true ctx "skip_ser flag"
    (FA.should_skip_ser (FA.make ~skip_serializing:true ()) 1);
  R.assert_true ctx "skip both" (FA.should_skip_de (FA.make ~skip:true ()));
  R.assert_true ctx "skip_de"
    (FA.should_skip_de (FA.make ~skip_deserializing:true ()));
  R.assert_false ctx "no skip_de" (FA.should_skip_de f_ovr);

  ok ctx "num ok" (FA.check_numeric_bounds ~field:"f" f_ovr 5.0) (fun () -> ());
  err_code ctx "excl min" Error.Constraint_violation
    (FA.check_numeric_bounds ~field:"f" f_ovr 0.0);
  err_code ctx "excl max" Error.Constraint_violation
    (FA.check_numeric_bounds ~field:"f" f_ovr 10.0);
  let f_inc = FA.make ~min:1.0 ~max:5.0 () in
  err_code ctx "inc min" Error.Constraint_violation
    (FA.check_numeric_bounds ~field:"f" f_inc 0.5);
  err_code ctx "inc max" Error.Constraint_violation
    (FA.check_numeric_bounds ~field:"f" f_inc 5.5);
  ok ctx "inc edge" (FA.check_numeric_bounds ~field:"f" f_inc 1.0)
    (fun () -> ());

  ok ctx "len ok" (FA.check_length_bounds ~field:"s" f_ovr 3) (fun () -> ());
  err_code ctx "len < min" Error.Constraint_violation
    (FA.check_length_bounds ~field:"s" f_ovr 1);
  err_code ctx "len > max" Error.Constraint_violation
    (FA.check_length_bounds ~field:"s" f_ovr 6);
  let pod = FA.to_c_spec_pod ~required:true ~nullable:false f_ovr in
  R.assert_int32_eq ctx "pod req" 1l pod.Ocaml_serde.Raw_ffi.fs_required;
  let _ =
    FA.to_c_spec_pod ~required:false ~nullable:true (FA.make ~skip:true ())
  in
  let _ =
    FA.to_c_spec_pod ~required:false ~nullable:true
      (FA.make ~skip_serializing:true ~skip_deserializing:true ())
  in

  (* Base64 & Hex *)
  List.iter
    (fun raw ->
      let b = Bytes.of_string raw in
      let b64 = Scalar.encode_base64 b in
      ok ctx "b64 roundtrip" (Scalar.decode_base64 (" \t\r" ^ b64 ^ "\n"))
        (fun b2 -> R.assert_bytes_eq ctx "b64 eq" b b2);
      let hx = Scalar.encode_hex b in
      ok ctx "hex roundtrip" (Scalar.decode_hex ("0x" ^ String.uppercase_ascii hx))
        (fun b2 -> R.assert_bytes_eq ctx "hex eq" b b2))
    [ ""; "a"; "ab"; "abc"; "abcd\x00\xff\xfb\xfe\x3e" ];
  ok ctx "hex 0X" (Scalar.decode_hex "0X0a1b") (fun _ -> ());
  ok ctx "hex \\x" (Scalar.decode_hex "\\x0a1b") (fun b ->
      R.assert_int_eq ctx "2 bytes" 2 (Bytes.length b));
  ok ctx "hex \\X" (Scalar.decode_hex "\\X0a1b") (fun _ -> ());
  ok ctx "hex plain" (Scalar.decode_hex "0a1b") (fun _ -> ());
  err_code ctx "b64 bad len" Error.Parse (Scalar.decode_base64 "abc");
  List.iter
    (fun bad_b64 ->
      err_code ctx ("b64 " ^ bad_b64) Error.Parse
        (Scalar.decode_base64 bad_b64))
    [ "=AAA"; "A=AA"; "AA=A"; "AA==AAAA"; "AAA=AAAA"; "AA$A"; "AAA$" ];
  err_code ctx "hex odd" Error.Parse (Scalar.decode_hex "abc");
  err_code ctx "hex bad hi" Error.Parse (Scalar.decode_hex "zz");
  err_code ctx "hex bad lo" Error.Parse (Scalar.decode_hex "0z");

  (* Every Scalar.t witness roundtrip across DOM, Json_value, wire_string, schema *)
  let check_scalar (type a) label (w : a Scalar.t) (v : a) =
    R.assert_true ctx (label ^ " name") (String.length (Scalar.type_name w) > 0);
    R.assert_true ctx (label ^ " eq") (Scalar.equal w v v);
    let _ = Scalar.numeric_value w v in
    let _ = Scalar.length_value w v in
    let _ = Scalar.to_json_schema w in
    ok ctx (label ^ " dom") (Scalar.to_dom w v) (fun d ->
        ok ctx (label ^ " of_dom") (Scalar.of_dom w d) (fun v2 ->
            R.assert_true ctx (label ^ " dom eq") (Scalar.equal w v v2)));
    ok ctx (label ^ " jv") (Scalar.to_json_value w v) (fun jv ->
        ok ctx (label ^ " of_jv") (Scalar.of_json_value w jv) (fun v2 ->
            R.assert_true ctx (label ^ " jv eq") (Scalar.equal w v v2)));
    ok ctx (label ^ " wire") (Scalar.to_wire_string w v) (fun ws ->
        ok ctx (label ^ " of_wire") (Scalar.of_wire_string w ws) (fun v2 ->
            R.assert_true ctx (label ^ " wire eq") (Scalar.equal w v v2)))
  in
  check_scalar "bool" Scalar.bool true;
  check_scalar "int" Scalar.int (-42);
  check_scalar "int32" Scalar.int32 123456l;
  check_scalar "int64" Scalar.int64 (-9876543210L);
  check_scalar "uint64" Scalar.uint64 Int128.Uint64.max_int;
  check_scalar "int128" Scalar.int128 Int128.min_int;
  check_scalar "uint128" Scalar.uint128 Int128.Uint128.max_int;
  check_scalar "float" Scalar.float 3.5;
  check_scalar "decimal" Scalar.decimal Decimal.one;
  check_scalar "string" Scalar.string "hello";
  check_scalar "b64" Scalar.bytes_base64 (Bytes.of_string "\x01\x02\x03");
  check_scalar "hex" Scalar.bytes_hex (Bytes.of_string "\xde\xad");
  ok ctx "enum for scalar"
    (Enum.make ~name:"color" ~equal:String.equal
       [ Enum.variant "red" "R" (); Enum.variant "blue" "B" () ])
    (fun ec -> check_scalar "enum" (Scalar.enum ec) "R");

  let pos_int_eq =
    Scalar.custom ~equal:Int.equal ~name:"pos_int" ~base:Scalar.int
      ~decode:(fun n ->
        if n > 0 then Ok n
        else Error (Error.make Error.Constraint_violation "must be > 0"))
      ~encode:(fun n ->
        if n > 0 then Ok n
        else Error (Error.make Error.Constraint_violation "must be > 0"))
      ()
  in
  let pos_int_no_eq =
    Scalar.custom ~name:"pos_int2" ~base:Scalar.int
      ~decode:(fun n ->
        if n > 0 then Ok n
        else Error (Error.make Error.Constraint_violation "must be > 0"))
      ~encode:(fun n ->
        if n > 0 then Ok n
        else Error (Error.make Error.Constraint_violation "must be > 0"))
      ()
  in
  let non_empty_str =
    Scalar.custom ~name:"non_empty" ~base:Scalar.string
      ~decode:(fun s -> Ok s)
      ~encode:(fun s ->
        if String.length s > 0 then Ok s
        else Error (Error.make Error.Constraint_violation "empty"))
      ()
  in
  check_scalar "custom eq" pos_int_eq 7;
  check_scalar "custom base eq" pos_int_no_eq 7;
  check_scalar "custom str" non_empty_str "ok";
  R.assert_false ctx "custom eq err a" (Scalar.equal pos_int_no_eq 0 7);
  R.assert_false ctx "custom eq err b" (Scalar.equal pos_int_no_eq 7 0);
  R.assert_true ctx "custom num err none"
    (Option.is_none (Scalar.numeric_value pos_int_no_eq 0));
  R.assert_true ctx "custom len err none"
    (Option.is_none (Scalar.length_value non_empty_str ""));
  err_code ctx "custom decode fail" Error.Constraint_violation
    (Scalar.of_json_value pos_int_eq (J.int 0));
  err_code ctx "int32 ovf hi" Error.Numeric_overflow
    (Scalar.of_json_value Scalar.int32 (J.int64 99999999999L));
  err_code ctx "int32 ovf lo" Error.Numeric_overflow
    (Scalar.of_json_value Scalar.int32 (J.int64 (-99999999999L)));
  ok ctx "bool false wire" (Scalar.to_wire_string Scalar.bool false) (fun s ->
      R.assert_string_eq ctx "false" "false" s);
  List.iter
    (fun s ->
      ok ctx ("bool " ^ s) (Scalar.of_wire_string Scalar.bool s) (fun _ -> ()))
    [ "true"; "1"; "t"; "false"; "0"; "f" ];
  err_code ctx "bool wire err" Error.Parse
    (Scalar.of_wire_string Scalar.bool "maybe");
  err_code ctx "int wire empty" Error.Parse
    (Scalar.of_wire_string Scalar.int "   ");
  err_code ctx "int wire ovf hi" Error.Numeric_overflow
    (Scalar.of_wire_string Scalar.int "9223372036854775807");
  err_code ctx "int wire ovf lo" Error.Numeric_overflow
    (Scalar.of_wire_string Scalar.int "-9223372036854775808");
  err_code ctx "float wire bad" Error.Parse
    (Scalar.of_wire_string Scalar.float "not_float");
  err_code ctx "float wire inf" Error.Numeric_overflow
    (Scalar.of_wire_string Scalar.float "inf");
  ok ctx "dec from jv str"
    (Scalar.of_json_value Scalar.decimal (J.string "12.5"))
    (fun _ -> ());
  List.iter
    (fun bad_jv ->
      err_code ctx "dec bad jv" Error.Type_mismatch
        (Scalar.of_json_value Scalar.decimal bad_jv))
    [ J.null; J.bool true; J.array []; J.object_ [] ];
  ok ctx "dec from dom str" (Ocaml_serde.Dom.string "12.5") (fun ds ->
      ok ctx "of_dom dec str" (Scalar.of_dom Scalar.decimal ds) (fun _ -> ()));
  List.iter
    (fun s_json ->
      ok ctx "parse dom" (Ocaml_serde.Dom.parse_string s_json) (fun d ->
          err_code ctx "dec bad dom" Error.Type_mismatch
            (Scalar.of_dom Scalar.decimal d)))
    [ "null"; "true"; "[]"; "{}" ];
  err_code ctx "float wire nan" Error.Numeric_overflow
    (Scalar.to_wire_string Scalar.float Float.nan);
  err_code ctx "dec wire nan" Error.Numeric_overflow
    (Scalar.to_wire_string Scalar.decimal Decimal.nan)

(** Exercises {!Record} schemas, unions, recursive schemas, patches, form-urlencoded, and {!Record.Make}.
    @param ctx Assertion context.
    @return [()]. *)
let test_record_and_unions ctx =
  let acc_schema =
    Record.object_
      ~attr:(FA.container ~deny_unknown_fields:true ())
      ~doc:"User account" "account"
      (fun id username nickname retries meta backup_meta tags scores labels extra ->
        {
          id;
          username;
          nickname;
          retries;
          meta;
          backup_meta;
          tags;
          scores;
          labels;
          extra;
        })
    |> Record.field ~attr:(FA.make ~min:1.0 ()) "id" Scalar.int64 (fun r -> r.id)
    |> Record.field
         ~attr:(FA.make ~aliases:[ "login" ] ~min_len:2 ~max_len:20 ())
         "username" Scalar.string
         (fun r -> r.username)
    |> Record.field_opt ~emit_null:true "nickname" Scalar.string (fun r ->
           r.nickname)
    |> Record.field_default ~omit_default:false ~default:3 "retries" Scalar.int
         (fun r -> r.retries)
    |> Record.field_flatten meta_schema (fun r -> r.meta)
    |> Record.field_nested_opt ~emit_null:false "backup_meta" meta_schema
         (fun r -> r.backup_meta)
    |> Record.field_array ~default:[||]
         ~attr:(FA.make ~unique_items:true ~max_len:5 ())
         "tags"
         (Record.Elem.scalar Scalar.string)
         (fun r -> r.tags)
    |> Record.field_list ~default:[] "scores"
         (Record.Elem.scalar Scalar.int)
         (fun r -> r.scores)
    |> Record.field_map ~default:[] "labels"
         (Record.Elem.scalar Scalar.string)
         (fun r -> r.labels)
    |> Record.field_raw_json ~default:J.null "extra" (fun r -> r.extra)
    |> Record.seal
  in
  R.assert_string_eq ctx "schema_name" "account" (Record.schema_name acc_schema);
  ok ctx "validate_schema" (Record.validate_schema acc_schema) (fun () -> ());
  ok ctx "extract_columns" (Record.Internal.extract_columns acc_schema)
    (fun cols -> R.assert_true ctx "cols >= 9" (List.length cols >= 9));

  let sample =
    {
      id = 42L;
      username = "alice";
      nickname = None;
      retries = 3;
      meta = { created_by = "root"; version = 1 };
      backup_meta = Some { created_by = "ops"; version = 2 };
      tags = [| "admin"; "ml" |];
      scores = [ 10; 20 ];
      labels = [ ("env", "prod") ];
      extra = J.object_ [ ("k", J.bool true) ];
    }
  in
  ok ctx "validate ok" (Record.validate acc_schema sample) (fun () -> ());
  err_code ctx "validate dup tags" Error.Constraint_violation
    (Record.validate acc_schema { sample with tags = [| "x"; "x" |] });

  ok ctx "to_dom" (Record.to_dom acc_schema sample) (fun d ->
      ok ctx "of_dom" (Record.of_dom acc_schema d) (fun r2 ->
          R.assert_true ctx "dom eq" (Record.equal acc_schema sample r2)));
  ok ctx "to_jv" (Record.to_json_value acc_schema sample) (fun jv ->
      ok ctx "of_jv" (Record.of_json_value acc_schema jv) (fun r2 ->
          R.assert_true ctx "jv eq" (Record.equal acc_schema sample r2)));
  ok ctx "to_json_str"
    (Record.to_json_string ~canonical:true acc_schema sample)
    (fun js ->
      ok ctx "of_json_str" (Record.of_json_string acc_schema js) (fun r2 ->
          R.assert_true ctx "str eq" (Record.equal acc_schema sample r2)));

  (* Alias decode + defaults + deny_unknown_fields *)
  ok ctx "minimal alias decode"
    (Record.of_json_string acc_schema "{\"id\":7,\"login\":\"bob\",\"created_by\":\"sys\"}")
    (fun r_min ->
      R.assert_string_eq ctx "bob" "bob" r_min.username;
      R.assert_int_eq ctx "default retries 3" 3 r_min.retries);
  err_code ctx "deny unknown" Error.Unknown_field
    (Record.of_json_string acc_schema
       "{\"id\":7,\"username\":\"bob\",\"created_by\":\"sys\",\"surprise\":1}");

  (* Merge patch & JSON patch on records *)
  let updated = { sample with username = "alicia"; retries = 5 } in
  ok ctx "diff_merge" (Record.diff_merge_patch acc_schema ~src:sample ~dst:updated)
    (fun mp ->
      ok ctx "apply_merge" (Record.apply_merge_patch acc_schema sample mp)
        (fun r3 ->
          R.assert_true ctx "merge eq" (Record.equal acc_schema updated r3)));
  ok ctx "apply_json_patch"
    (Record.apply_json_patch acc_schema sample
       [ Patch.Replace { path = "/username"; value = J.string "carol" } ])
    (fun r4 -> R.assert_string_eq ctx "carol" "carol" r4.username);

  (* Record.Make functor + form-urlencoded *)
  let m1 = { created_by = "a b+c/d"; version = 2 } in
  let m2 = { created_by = "z"; version = 1 } in
  R.assert_false ctx "meta neq" (Meta_serde.equal m1 m2);
  ok ctx "meta validate" (Meta_serde.validate m1) (fun () -> ());
  ok ctx "meta dom" (Meta_serde.to_dom m1) (fun d ->
      ok ctx "meta of_dom" (Meta_serde.of_dom d) (fun x ->
          R.assert_true ctx "eq" (Meta_serde.equal m1 x)));
  ok ctx "meta jv" (Meta_serde.to_json_value m1) (fun j ->
      ok ctx "meta of_jv" (Meta_serde.of_json_value j) (fun x ->
          R.assert_true ctx "eq" (Meta_serde.equal m1 x)));
  ok ctx "meta str" (Meta_serde.to_json_string ~pretty:true m1) (fun s ->
      ok ctx "meta of_str" (Meta_serde.of_json_string s) (fun x ->
          R.assert_true ctx "eq" (Meta_serde.equal m1 x)));
  ok ctx "meta diff" (Meta_serde.diff_merge_patch ~src:m1 ~dst:m2) (fun mp ->
      ok ctx "meta merge" (Meta_serde.apply_merge_patch m1 mp) (fun x ->
          R.assert_true ctx "eq m2" (Meta_serde.equal m2 x)));
  ok ctx "meta jpatch"
    (Meta_serde.apply_json_patch m1
       [ Patch.Replace { path = "/version"; value = J.int 9 } ])
    (fun x -> R.assert_int_eq ctx "v=9" 9 x.version);
  ok ctx "meta form" (Meta_serde.to_form_urlencoded m1) (fun f ->
      ok ctx "meta of_form" (Meta_serde.of_form_urlencoded ("?" ^ f)) (fun x ->
          R.assert_true ctx "form eq" (Meta_serde.equal m1 x)));
  let _ = Meta_serde.json_schema () in
  err_code ctx "bad url_decode" Error.Parse (Record.url_decode "%ZZ");
  err_code ctx "short url_decode" Error.Parse (Record.url_decode "%2");

  (* Duplicate wire schema validation error *)
  let dup_sc =
    Record.object_ "dup" (fun a b -> (a, b))
    |> Record.field ~attr:(FA.make ~rename:"k" ()) "a" Scalar.int fst
    |> Record.field ~attr:(FA.make ~rename:"k" ()) "b" Scalar.int snd
    |> Record.seal
  in
  err_code ctx "dup schema" Error.Duplicate_key (Record.validate_schema dup_sc);

  (* All 4 Union tagging modes *)
  let cases =
    [
      Record.Union.case_unit ~aliases:[ "pong"; "pong" ] "Ping" ~inject:Ping
        ~match_:(fun e ->
          match e with Ping -> true | Count _ | Meta_ev _ | Unlisted -> false);
      Record.Union.case_scalar ~wire_name:"count" "Count" Scalar.int
        ~inject:(fun n -> Count n)
        ~project:(fun e ->
          match e with Count n -> Some n | Ping | Meta_ev _ | Unlisted -> None);
      Record.Union.case_record "Meta" meta_schema
        ~inject:(fun m -> Meta_ev m)
        ~project:(fun e ->
          match e with Meta_ev m -> Some m | Ping | Count _ | Unlisted -> None);
    ]
  in
  let taggings : Record.Union.tagging list =
    [
      Record.Union.External;
      Record.Union.Adjacent { tag = "t"; content = "c" };
      Record.Union.Untagged;
    ]
  in
  List.iter
    (fun tagging ->
      let us =
        Record.Union.make ~doc:"event union" ~tagging
          ~rename_all:Case_rule.Snake_case ~name:"event" cases
      in
      ok ctx "union validate_schema" (Record.validate_schema us) (fun () -> ());
      let _ = Record.to_json_schema us in
      List.iter
        (fun ev ->
          ok ctx "union validate" (Record.validate us ev) (fun () -> ());
          ok ctx "union str" (Record.to_json_string us ev) (fun js ->
              ok ctx "union of_str" (Record.of_json_string us js) (fun ev2 ->
                  R.assert_true ctx "union eq" (Record.equal us ev ev2)));
          ok ctx "union jv" (Record.to_json_value us ev) (fun jv ->
              ok ctx "union of_jv" (Record.of_json_value us jv) (fun ev2 ->
                  R.assert_true ctx "union jv eq" (Record.equal us ev ev2))))
        [ Ping; Count 7; Meta_ev { created_by = "u"; version = 3 } ])
    taggings;

  (* Default union make (omitting ?tagging and ?rename_all), union equal, validate, & decode edge cases *)
  let ext_us = Record.Union.make ~name:"ext_event" cases in
  R.assert_string_eq ctx "union schema_name" "ext_event"
    (Record.schema_name ext_us);
  R.assert_false ctx "eq Ping vs Count" (Record.equal ext_us Ping (Count 1));
  R.assert_false ctx "eq Count vs Ping" (Record.equal ext_us (Count 1) Ping);
  R.assert_false ctx "eq Count vs Meta"
    (Record.equal ext_us (Count 1) (Meta_ev m1));
  R.assert_false ctx "eq Meta vs Count"
    (Record.equal ext_us (Meta_ev m1) (Count 1));
  R.assert_false ctx "eq Meta vs Unlisted"
    (Record.equal ext_us (Meta_ev m1) Unlisted);
  R.assert_false ctx "eq Unlisted vs Meta"
    (Record.equal ext_us Unlisted (Meta_ev m1));
  R.assert_false ctx "eq Unlisted vs Unlisted"
    (Record.equal ext_us Unlisted Unlisted);
  err_code ctx "validate Unlisted" Error.Unknown_variant
    (Record.validate ext_us Unlisted);
  err_code ctx "to_dom Unlisted" Error.Unknown_variant
    (Record.to_json_string ext_us Unlisted);

  (* External union decode edge cases + all 6 Dom.kind arms in is_dom_null *)
  err_code ctx "ext str scalar case" Error.Type_mismatch
    (Record.of_json_string ext_us "\"count\"");
  err_code ctx "ext str rec case" Error.Type_mismatch
    (Record.of_json_string ext_us "\"Meta\"");
  err_code ctx "ext str unknown" Error.Unknown_variant
    (Record.of_json_string ext_us "\"nope\"");
  ok ctx "ext unit null obj" (Record.of_json_string ext_us "{\"Ping\":null}")
    (fun ev -> R.assert_true ctx "Ping" (Record.equal ext_us Ping ev));
  List.iter
    (fun non_null_json ->
      err_code ctx "ext unit non-null payload" Error.Type_mismatch
        (Record.of_json_string ext_us ("{\"Ping\":" ^ non_null_json ^ "}")))
    [ "true"; "1"; "\"s\""; "[]"; "{}" ];
  err_code ctx "ext obj unknown" Error.Unknown_variant
    (Record.of_json_string ext_us "{\"nope\":1}");
  err_code ctx "ext obj empty" Error.Type_mismatch
    (Record.of_json_string ext_us "{}");
  List.iter
    (fun bad_lit ->
      err_code ctx "ext non-str/obj" Error.Type_mismatch
        (Record.of_json_string ext_us bad_lit))
    [ "null"; "true"; "42"; "[]" ];

  (* External union wrapping a nested union via case_record *)
  let nested_union_sc =
    Record.Union.make ~name:"outer_u"
      [
        Record.Union.case_record "Inner" ext_us
          ~inject:(fun x -> x)
          ~project:(fun x -> Some x);
      ]
  in
  ok ctx "nested union validate_schema"
    (Record.validate_schema nested_union_sc)
    (fun () -> ());
  ok ctx "nested union encode" (Record.to_json_string nested_union_sc Ping)
    (fun js ->
      ok ctx "nested union decode"
        (Record.of_json_string nested_union_sc js)
        (fun ev -> R.assert_true ctx "Ping" (Record.equal ext_us Ping ev)));

  (* Internal tagging on unit + record cases + error branches *)
  let int_us =
    Record.Union.make
      ~tagging:(Record.Union.Internal { tag = "type" })
      ~name:"int_event"
      [
        Record.Union.case_unit "Ping" ~inject:Ping ~match_:(fun e ->
            match e with Ping -> true | Count _ | Meta_ev _ | Unlisted -> false);
        Record.Union.case_record "Meta" meta_schema
          ~inject:(fun m -> Meta_ev m)
          ~project:(fun e ->
            match e with Meta_ev m -> Some m | Ping | Count _ | Unlisted -> None);
      ]
  in
  List.iter
    (fun ev ->
      ok ctx "internal union" (Record.to_json_string int_us ev) (fun js ->
          ok ctx "internal of_str" (Record.of_json_string int_us js)
            (fun ev2 ->
              R.assert_true ctx "int union eq" (Record.equal int_us ev ev2))))
    [ Ping; Meta_ev { created_by = "in"; version = 2 } ];
  let _ = Record.to_json_schema int_us in
  err_code ctx "int missing tag" Error.Missing_field
    (Record.of_json_string int_us "{}");
  err_code ctx "int non-str tag" Error.Type_mismatch
    (Record.of_json_string int_us "{\"type\":1}");
  err_code ctx "int unknown tag" Error.Unknown_variant
    (Record.of_json_string int_us "{\"type\":\"Unknown\"}");
  let int_bad_case_us =
    Record.Union.make
      ~tagging:(Record.Union.Internal { tag = "type" })
      ~name:"int_bad_case"
      [
        Record.Union.case_unit "" ~inject:Ping ~match_:(fun _ -> true);
      ]
  in
  err_code ctx "int bad case wire" Error.Invalid_argument
    (Record.of_json_string int_bad_case_us "{\"type\":\"x\"}");
  let int_scalar_us =
    Record.Union.make
      ~tagging:(Record.Union.Internal { tag = "type" })
      ~name:"int_scalar"
      [
        Record.Union.case_scalar "Count" Scalar.int
          ~inject:(fun n -> Count n)
          ~project:(fun e ->
            match e with Count n -> Some n | Ping | Meta_ev _ | Unlisted -> None);
      ]
  in
  err_code ctx "int scalar validate_schema" Error.Invalid_argument
    (Record.validate_schema int_scalar_us);
  err_code ctx "int scalar to_dom" Error.Invalid_argument
    (Record.to_json_string int_scalar_us (Count 1));
  err_code ctx "int scalar of_dom" Error.Invalid_argument
    (Record.of_json_string int_scalar_us "{\"type\":\"Count\"}");
  let _ = Record.to_json_schema int_scalar_us in

  (* Adjacent & Untagged union error branches *)
  let adj_us =
    Record.Union.make
      ~tagging:(Record.Union.Adjacent { tag = "t"; content = "c" })
      ~name:"adj_event" cases
  in
  err_code ctx "adj missing tag" Error.Missing_field
    (Record.of_json_string adj_us "{\"c\":1}");
  err_code ctx "adj unknown tag" Error.Unknown_variant
    (Record.of_json_string adj_us "{\"t\":\"nope\"}");
  err_code ctx "adj missing scalar content" Error.Missing_field
    (Record.of_json_string adj_us "{\"t\":\"count\"}");
  err_code ctx "adj missing rec content" Error.Missing_field
    (Record.of_json_string adj_us "{\"t\":\"Meta\"}");

  let untag_us =
    Record.Union.make ~tagging:Record.Union.Untagged ~name:"untag_event" cases
  in
  err_code ctx "untag unmatched str" Error.Type_mismatch
    (Record.of_json_string untag_us "\"not_ping\"");
  err_code ctx "untag unmatched bool" Error.Type_mismatch
    (Record.of_json_string untag_us "true");

  (* Recursive schema via Record.fix + parent embedding two fix schemas *)
  let make_tree_schema () : tree Record.schema =
    Record.fix (fun self ->
        Record.object_ "tree" (fun label children -> { label; children })
        |> Record.field "label" Scalar.string (fun t -> t.label)
        |> Record.field_list "children" (Record.Elem.schema self) (fun t ->
               t.children)
        |> Record.seal)
  in
  let tree_schema = make_tree_schema () in
  let tree_schema2 = make_tree_schema () in
  R.assert_string_eq ctx "fix schema_name" "tree"
    (Record.schema_name tree_schema);
  ok ctx "fix validate_schema" (Record.validate_schema tree_schema)
    (fun () -> ());
  let tval =
    {
      label = "root";
      children =
        [ { label = "leaf1"; children = [] }; { label = "leaf2"; children = [] } ];
    }
  in
  ok ctx "tree roundtrip" (Record.to_json_string tree_schema tval) (fun js ->
      ok ctx "tree decode" (Record.of_json_string tree_schema js) (fun t2 ->
          R.assert_true ctx "tree eq" (Record.equal tree_schema tval t2)));
  let _ = Record.to_json_schema tree_schema in
  let forest_sc =
    Record.object_ "forest" (fun a b -> (a, b))
    |> Record.field_nested "t1" tree_schema fst
    |> Record.field_nested "t2" tree_schema2 snd
    |> Record.seal
  in
  let forest_json_sc = Record.to_json_schema forest_sc in
  ok ctx "forest schema str" (J.to_string forest_json_sc) (fun s ->
      R.assert_true ctx "has $defs" (String.includes ~affix:"$defs" s));

  (* Schema validation error matrix & shared graph visited branches *)
  let shared_graph_sc =
    Record.object_ "shared_graph" (fun m_a m_b u_a u_b sk1 sk2 ->
        (m_a, m_b, u_a, u_b, sk1, sk2))
    |> Record.field_nested "m_a" meta_schema (fun (x, _, _, _, _, _) -> x)
    |> Record.field_nested "m_b" meta_schema (fun (_, x, _, _, _, _) -> x)
    |> Record.field_nested "u_a" int_us (fun (_, _, x, _, _, _) -> x)
    |> Record.field_nested "u_b" int_us (fun (_, _, _, x, _, _) -> x)
    |> Record.field ~attr:(FA.make ~skip:true ()) "sk1" Scalar.int
         (fun (_, _, _, _, x, _) -> x)
    |> Record.field ~attr:(FA.make ~skip_serializing:true ()) "sk2" Scalar.int
         (fun (_, _, _, _, _, x) -> x)
    |> Record.seal
  in
  ok ctx "shared_graph validate_schema"
    (Record.validate_schema shared_graph_sc)
    (fun () -> ());
  err_code ctx "empty rec name" Error.Invalid_argument
    (Record.validate_schema (Record.object_ "" () |> Record.seal));
  let flat_union_sc =
    Record.object_ "flat_u" (fun x -> x)
    |> Record.field_flatten int_us (fun x -> x)
    |> Record.seal
  in
  err_code ctx "flatten union validate_schema" Error.Invalid_argument
    (Record.validate_schema flat_union_sc);
  err_code ctx "flatten union to_dom" Error.Invalid_argument
    (Record.to_json_string flat_union_sc Ping);
  err_code ctx "flatten union of_dom" Error.Invalid_argument
    (Record.of_json_string flat_union_sc "{}");
  let _ = Record.to_json_schema flat_union_sc in
  err_code ctx "empty union name" Error.Invalid_argument
    (Record.validate_schema (Record.Union.make ~name:"" cases));
  err_code ctx "empty union cases" Error.Invalid_argument
    (Record.validate_schema (Record.Union.make ~name:"empty_u" []));
  err_code ctx "empty internal tag" Error.Invalid_argument
    (Record.validate_schema
       (Record.Union.make ~tagging:(Record.Union.Internal { tag = "" })
          ~name:"u" [ Record.Union.case_unit "A" ~inject:() ~match_:(fun () -> true) ]));
  err_code ctx "adj empty tag" Error.Invalid_argument
    (Record.validate_schema
       (Record.Union.make
          ~tagging:(Record.Union.Adjacent { tag = ""; content = "c" })
          ~name:"u" cases));
  err_code ctx "adj empty content" Error.Invalid_argument
    (Record.validate_schema
       (Record.Union.make
          ~tagging:(Record.Union.Adjacent { tag = "t"; content = "" })
          ~name:"u" cases));
  err_code ctx "adj same tag/content" Error.Invalid_argument
    (Record.validate_schema
       (Record.Union.make
          ~tagging:(Record.Union.Adjacent { tag = "t"; content = "t" })
          ~name:"u" cases));
  err_code ctx "int union sub-union" Error.Invalid_argument
    (Record.validate_schema
       (Record.Union.make
          ~tagging:(Record.Union.Internal { tag = "type" })
          ~name:"u_sub"
          [
            Record.Union.case_record "Sub" ext_us
              ~inject:(fun x -> x)
              ~project:(fun x -> Some x);
          ]));
  err_code ctx "case empty wire_name" Error.Invalid_argument
    (Record.validate_schema
       (Record.Union.make ~name:"u"
          [
            Record.Union.case_unit ~wire_name:"" "A" ~inject:()
              ~match_:(fun () -> true);
          ]));
  err_code ctx "case empty name" Error.Invalid_argument
    (Record.validate_schema
       (Record.Union.make ~name:"u"
          [ Record.Union.case_unit "" ~inject:() ~match_:(fun () -> true) ]));
  err_code ctx "case empty alias" Error.Invalid_argument
    (Record.validate_schema
       (Record.Union.make ~name:"u"
          [
            Record.Union.case_unit ~aliases:[ "" ] "A" ~inject:()
              ~match_:(fun () -> true);
          ]));
  err_code ctx "dup union case wire" Error.Duplicate_key
    (Record.validate_schema
       (Record.Union.make ~name:"u"
          [
            Record.Union.case_unit ~wire_name:"same" "A" ~inject:()
              ~match_:(fun () -> true);
            Record.Union.case_unit ~wire_name:"same" "B" ~inject:()
              ~match_:(fun () -> false);
          ]));

  (* Required/defaulted/skipped field matrix across JSON, Form, Schema, and SQL extract_columns *)
  let req_sc : req_bundle Record.schema =
    Record.object_ "req_bundle"
      (fun rb_sc rb_opt rb_def rb_nest rb_opt_nest rb_arr rb_list rb_map rb_raw ->
        {
          rb_sc;
          rb_opt;
          rb_def;
          rb_nest;
          rb_opt_nest;
          rb_arr;
          rb_list;
          rb_map;
          rb_raw;
        })
    |> Record.field
         ~attr:(FA.make ~read_only:true ~min:0.0 ~max:100.0 ~exclusive_min:true
                  ~exclusive_max:true ())
         "rb_sc" Scalar.int
         (fun r -> r.rb_sc)
    |> Record.field_opt
         ~attr:(FA.make ~write_only:true ~min:0.0 ~max:50.0 ())
         "rb_opt" Scalar.int
         (fun r -> r.rb_opt)
    |> Record.field_default ~default:5 "rb_def" Scalar.int (fun r -> r.rb_def)
    |> Record.field_nested "rb_nest" meta_schema (fun r -> r.rb_nest)
    |> Record.field_nested_opt "rb_opt_nest" meta_schema (fun r -> r.rb_opt_nest)
    |> Record.field_array
         ~attr:(FA.make ~min_len:0 ~max_len:4 ~unique_items:true ())
         "rb_arr"
         (Record.Elem.schema meta_schema)
         (fun r -> r.rb_arr)
    |> Record.field_list
         ~attr:(FA.make ~unique_items:true ())
         "rb_list" Record.Elem.raw_json
         (fun r -> r.rb_list)
    |> Record.field_map "rb_map" (Record.Elem.schema meta_schema) (fun r ->
           r.rb_map)
    |> Record.field_raw_json "rb_raw" (fun r -> r.rb_raw)
    |> Record.seal
  in
  ok ctx "req_sc validate_schema" (Record.validate_schema req_sc) (fun () -> ());
  let _ = Record.to_json_schema req_sc in
  ok ctx "req_sc extract_columns"
    (Record.Internal.extract_columns ~join_prefix:"p__" req_sc)
    (fun _ -> ());
  let rb1 =
    {
      rb_sc = 10;
      rb_opt = Some 20;
      rb_def = 5;
      rb_nest = m1;
      rb_opt_nest = Some m2;
      rb_arr = [| m1 |];
      rb_list = [ J.int 1; J.string "two" ];
      rb_map = [ ("k", m2) ];
      rb_raw = J.array [ J.bool true ];
    }
  in
  let rb2 =
    {
      rb1 with
      rb_opt = None;
      rb_opt_nest = None;
      rb_arr = [| m1; m2 |];
      rb_map = [ ("k", m1) ];
    }
  in
  R.assert_true ctx "req_sc eq self" (Record.equal req_sc rb1 rb1);
  R.assert_false ctx "req_sc neq" (Record.equal req_sc rb1 rb2);
  ok ctx "req_sc validate rb1" (Record.validate req_sc rb1) (fun () -> ());
  ok ctx "req_sc validate rb2" (Record.validate req_sc rb2) (fun () -> ());
  err_code ctx "req_sc dup list" Error.Constraint_violation
    (Record.validate req_sc { rb1 with rb_list = [ J.int 1; J.int 1 ] });
  err_code ctx "req_sc bad map val" Error.Constraint_violation
    (Record.validate req_sc
       { rb1 with rb_map = [ ("bad", { created_by = ""; version = 1 }) ] });

  ok ctx "req_sc json roundtrip" (Record.to_json_string req_sc rb1) (fun js ->
      ok ctx "req_sc json decode" (Record.of_json_string req_sc js) (fun got ->
          R.assert_true ctx "json eq" (Record.equal req_sc rb1 got)));
  ok ctx "req_sc form roundtrip rb1" (Record.to_form_urlencoded req_sc rb1)
    (fun fs ->
      ok ctx "req_sc form decode rb1" (Record.of_form_urlencoded req_sc fs)
        (fun got -> R.assert_true ctx "form eq rb1" (Record.equal req_sc rb1 got)));
  ok ctx "req_sc form roundtrip rb2" (Record.to_form_urlencoded req_sc rb2)
    (fun fs ->
      ok ctx "req_sc form decode rb2" (Record.of_form_urlencoded req_sc fs)
        (fun got -> R.assert_true ctx "form eq rb2" (Record.equal req_sc rb2 got)));

  (* Missing required fields on both JSON and Form for every field kind *)
  err_code ctx "miss json scalar" Error.Missing_field
    (Record.of_json_string req_sc "{}");
  err_code ctx "miss form scalar" Error.Missing_field
    (Record.of_form_urlencoded req_sc "");
  err_code ctx "miss json nested" Error.Missing_field
    (Record.of_json_string req_sc "{\"rb_sc\":10}");
  err_code ctx "miss form nested" Error.Missing_field
    (Record.of_form_urlencoded req_sc "rb_sc=10");
  err_code ctx "miss json arr" Error.Missing_field
    (Record.of_json_string req_sc
       "{\"rb_sc\":10,\"rb_nest\":{\"created_by\":\"a\"}}");
  err_code ctx "miss json list" Error.Missing_field
    (Record.of_json_string req_sc
       "{\"rb_sc\":10,\"rb_nest\":{\"created_by\":\"a\"},\"rb_arr\":[]}");
  err_code ctx "miss json map" Error.Missing_field
    (Record.of_json_string req_sc
       "{\"rb_sc\":10,\"rb_nest\":{\"created_by\":\"a\"},\"rb_arr\":[],\"rb_list\":[]}");
  err_code ctx "miss form map" Error.Missing_field
    (Record.of_form_urlencoded req_sc
       "rb_sc=10&rb_nest=%7B%22created_by%22%3A%22a%22%7D");
  err_code ctx "miss json raw" Error.Missing_field
    (Record.of_json_string req_sc
       "{\"rb_sc\":10,\"rb_nest\":{\"created_by\":\"a\"},\"rb_arr\":[],\"rb_list\":[],\"rb_map\":{}}");
  err_code ctx "miss form raw" Error.Missing_field
    (Record.of_form_urlencoded req_sc
       "rb_sc=10&rb_nest=%7B%22created_by%22%3A%22a%22%7D&rb_map=%7B%7D");

  (* Explicit null & default handling for F_default_scalar, F_opt_nested emit_null=true, F_nested default *)
  let def_nest_sc =
    Record.object_ "def_nest" (fun d_sc o_nest d_nest -> (d_sc, o_nest, d_nest))
    |> Record.field_default ~default:9 "d_sc" Scalar.int
         (fun (x, _, _) -> x)
    |> Record.field_nested_opt ~emit_null:true "o_nest" meta_schema
         (fun (_, x, _) -> x)
    |> Record.field_nested ~default:m2 "d_nest" meta_schema
         (fun (_, _, x) -> x)
    |> Record.seal
  in
  ok ctx "def_nest encode null"
    (Record.to_json_string def_nest_sc (9, None, m2))
    (fun js ->
      ok ctx "def_nest decode null"
        (Record.of_json_string def_nest_sc "{\"d_sc\":null,\"o_nest\":null}")
        (fun (d_sc, o_n, _) ->
          R.assert_int_eq ctx "d_sc=9" 9 d_sc;
          R.assert_true ctx "o_n None" (Option.is_none o_n));
      let _ = js in
      ());
  ok ctx "def_nest form defaults"
    (Record.of_form_urlencoded def_nest_sc "")
    (fun (d_sc, _, _) -> R.assert_int_eq ctx "9" 9 d_sc);
  let _ = Record.to_json_schema def_nest_sc in

  (* skip_deserializing & skip_serializing across all field kinds (JSON + Form) *)
  let skip_all_ok_sc =
    Record.object_ "skip_all_ok"
      (fun o_sc d_sc d_nest o_nest arr ls mp rj ->
        (o_sc, d_sc, d_nest, o_nest, arr, ls, mp, rj))
    |> Record.field_opt ~attr:(FA.make ~skip:true ()) "o_sc" Scalar.int
         (fun (x, _, _, _, _, _, _, _) -> x)
    |> Record.field_default ~attr:(FA.make ~skip_deserializing:true ())
         ~default:4 "d_sc" Scalar.int
         (fun (_, x, _, _, _, _, _, _) -> x)
    |> Record.field_nested ~attr:(FA.make ~skip_deserializing:true ())
         ~default:m2 "d_nest" meta_schema
         (fun (_, _, x, _, _, _, _, _) -> x)
    |> Record.field_nested_opt ~attr:(FA.make ~skip_serializing:true ~skip_deserializing:true ())
         "o_nest" meta_schema
         (fun (_, _, _, x, _, _, _, _) -> x)
    |> Record.field_array ~attr:(FA.make ~skip_deserializing:true ()) "arr"
         (Record.Elem.scalar Scalar.int)
         (fun (_, _, _, _, x, _, _, _) -> x)
    |> Record.field_list ~attr:(FA.make ~skip_deserializing:true ()) "ls"
         (Record.Elem.scalar Scalar.int)
         (fun (_, _, _, _, _, x, _, _) -> x)
    |> Record.field_map ~attr:(FA.make ~skip_deserializing:true ()) "mp"
         (Record.Elem.scalar Scalar.int)
         (fun (_, _, _, _, _, _, x, _) -> x)
    |> Record.field_raw_json ~attr:(FA.make ~skip_deserializing:true ()) "rj"
         (fun (_, _, _, _, _, _, _, x) -> x)
    |> Record.seal
  in
  let skip_sample = (None, 4, m2, None, [||], [], [], J.Null) in
  ok ctx "skip_all to_json" (Record.to_json_string skip_all_ok_sc skip_sample)
    (fun _ -> ());
  ok ctx "skip_all of_json" (Record.of_json_string skip_all_ok_sc "{}")
    (fun _ -> ());
  ok ctx "skip_all to_form"
    (Record.to_form_urlencoded skip_all_ok_sc skip_sample)
    (fun _ -> ());
  ok ctx "skip_all of_form" (Record.of_form_urlencoded skip_all_ok_sc "")
    (fun _ -> ());
  let _ = Record.to_json_schema skip_all_ok_sc in
  ok ctx "skip_all extract_columns"
    (Record.Internal.extract_columns skip_all_ok_sc)
    (fun _ -> ());

  let skip_err_sc =
    Record.object_ "skip_err_sc" (fun x -> x)
    |> Record.field ~attr:(FA.make ~skip_deserializing:true ()) "x" Scalar.int
         (fun x -> x)
    |> Record.seal
  in
  err_code ctx "skip scalar json" Error.Missing_field
    (Record.of_json_string skip_err_sc "{\"x\":1}");
  err_code ctx "skip scalar form" Error.Missing_field
    (Record.of_form_urlencoded skip_err_sc "x=1");

  let skip_err_nest =
    Record.object_ "skip_err_nest" (fun x -> x)
    |> Record.field_nested ~attr:(FA.make ~skip_deserializing:true ()) "x"
         meta_schema
         (fun x -> x)
    |> Record.seal
  in
  err_code ctx "skip nested json" Error.Missing_field
    (Record.of_json_string skip_err_nest "{}");
  err_code ctx "skip nested form" Error.Missing_field
    (Record.of_form_urlencoded skip_err_nest "");

  (* Map encode/decode error cleanup + duplicate key tracking in DOM and Form *)
  let float_map_sc =
    Record.object_ "fmap" (fun m -> m)
    |> Record.field_map "m" (Record.Elem.scalar Scalar.float) (fun m -> m)
    |> Record.seal
  in
  err_code ctx "map to_dom nan" Error.Numeric_overflow
    (Record.to_json_string float_map_sc [ ("bad", Float.nan) ]);
  err_code ctx "map of_dom bad elem" Error.Type_mismatch
    (Record.of_json_string float_map_sc "{\"m\":{\"bad\":\"nope\"}}");

  let dup_used_sc =
    Record.object_ "dup_used" (fun a b -> (a, b))
    |> Record.field "k" Scalar.int fst
    |> Record.field ~attr:(FA.make ~rename_de:"k" ~skip_serializing:true ())
         "k2" Scalar.int snd
    |> Record.seal
  in
  ok ctx "dup used_keys dom"
    (Record.of_json_string dup_used_sc "{\"k\":5}")
    (fun (a, b) -> R.assert_int_eq ctx "5=5" a b);

  (* Form-urlencoded full account roundtrip, duplicate keys, strict unknown key, union error, url_encode/decode *)
  let enc_sample = Record.url_encode "azAZ09-_.~ !" in
  ok ctx "url_decode sample" (Record.url_decode (enc_sample ^ "%2f%2F"))
    (fun dec_s ->
      R.assert_string_eq ctx "url roundtrip" "azAZ09-_.~ !//" dec_s);
  err_code ctx "url_decode bad lo" Error.Parse (Record.url_decode "%0Z");
  err_code ctx "form bad seg" Error.Parse
    (Record.of_form_urlencoded acc_schema "no_equals");
  err_code ctx "form union to" Error.Invalid_argument
    (Record.to_form_urlencoded ext_us Ping);
  err_code ctx "form union of" Error.Invalid_argument
    (Record.of_form_urlencoded ext_us "a=1");
  ok ctx "acc to_form" (Record.to_form_urlencoded acc_schema sample) (fun fs ->
      ok ctx "acc of_form dup+strict"
        (Record.of_form_urlencoded acc_schema ("id=1&" ^ fs))
        (fun got -> R.assert_int64_eq ctx "last id=42" 42L got.id);
      err_code ctx "acc of_form unknown" Error.Unknown_field
        (Record.of_form_urlencoded acc_schema (fs ^ "&unknown=1")));
  ok ctx "acc of_form defaults"
    (Record.of_form_urlencoded acc_schema "id=7&username=bob&created_by=sys")
    (fun got -> R.assert_int_eq ctx "retries=3" 3 got.retries);

  (* Merge patch: added nested object key, removed key, and all non-Object dst_jv types + bad patch JSON *)
  let s_no_bmeta = { sample with backup_meta = None } in
  List.iter
    (fun extra_v ->
      let dst_v = { sample with extra = extra_v } in
      ok ctx "diff extra"
        (Record.diff_merge_patch acc_schema ~src:s_no_bmeta ~dst:dst_v)
        (fun _ -> ()))
    [ J.Null; J.Bool false; J.int 1; J.string "s"; J.array [] ];
  ok ctx "diff removed key"
    (Record.diff_merge_patch acc_schema ~src:sample ~dst:s_no_bmeta)
    (fun _ -> ());
  err_code ctx "apply_merge bad json" Error.Parse
    (Record.apply_merge_patch acc_schema sample "{bad");

  let _ = Record.to_json_schema acc_schema in
  (* SQL column extraction across all scalar_to_col_kind arms & union error *)
  ok ctx "enum for cols"
    (Enum.make ~name:"col_e" ~equal:String.equal [ Enum.variant "a" "A" () ])
    (fun col_ec ->
      let custom_i =
        Scalar.custom ~name:"ci" ~base:Scalar.int
          ~decode:(fun x -> Ok x)
          ~encode:(fun x -> Ok x)
          ()
      in
      let extra_cols_sc =
        Record.object_ "extra_cols"
          (fun bl i32 u64 i128 u128 dec b64 bhx en cu arr ls ->
            (bl, i32, u64, i128, u128, dec, b64, bhx, en, cu, arr, ls))
        |> Record.field "bl" Scalar.bool
             (fun (x, _, _, _, _, _, _, _, _, _, _, _) -> x)
        |> Record.field "i32" Scalar.int32
             (fun (_, x, _, _, _, _, _, _, _, _, _, _) -> x)
        |> Record.field "u64" Scalar.uint64
             (fun (_, _, x, _, _, _, _, _, _, _, _, _) -> x)
        |> Record.field "i128" Scalar.int128
             (fun (_, _, _, x, _, _, _, _, _, _, _, _) -> x)
        |> Record.field "u128" Scalar.uint128
             (fun (_, _, _, _, x, _, _, _, _, _, _, _) -> x)
        |> Record.field "dec" Scalar.decimal
             (fun (_, _, _, _, _, x, _, _, _, _, _, _) -> x)
        |> Record.field "b64" Scalar.bytes_base64
             (fun (_, _, _, _, _, _, x, _, _, _, _, _) -> x)
        |> Record.field "bhx" Scalar.bytes_hex
             (fun (_, _, _, _, _, _, _, x, _, _, _, _) -> x)
        |> Record.field "en" (Scalar.enum col_ec)
             (fun (_, _, _, _, _, _, _, _, x, _, _, _) -> x)
        |> Record.field "cu" custom_i
             (fun (_, _, _, _, _, _, _, _, _, x, _, _) -> x)
        |> Record.field_array "arr" (Record.Elem.scalar Scalar.int)
             (fun (_, _, _, _, _, _, _, _, _, _, x, _) -> x)
        |> Record.field_list "ls" (Record.Elem.scalar Scalar.int)
             (fun (_, _, _, _, _, _, _, _, _, _, _, x) -> x)
        |> Record.seal
      in
      ok ctx "extra extract_columns"
        (Record.Internal.extract_columns extra_cols_sc)
        (fun cols -> R.assert_int_eq ctx "12 cols" 12 (List.length cols)));
  err_code ctx "union extract_columns" Error.Invalid_argument
    (Record.Internal.extract_columns ext_us)

(** Executes all test cases in [test_record_serde].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "record_serde"
    [
      { R.name = "field_attr_and_scalar"; fn = test_field_attr_and_scalar };
      { R.name = "record_and_unions"; fn = test_record_and_unions };
    ]

(** Process entrypoint for [test_record_serde]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
