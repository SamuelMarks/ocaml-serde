(** Exhaustive unit suite for {!Ocaml_serde.Case_rule} and {!Ocaml_serde.Enum}. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

(** Alias for {!Ocaml_serde.Case_rule}. *)
module Case_rule = Ocaml_serde.Case_rule

(** Alias for {!Ocaml_serde.Enum}. *)
module Enum = Ocaml_serde.Enum

(** Alias for {!Ocaml_serde.Json_value}. *)
module J = Ocaml_serde.Json_value

(** Alias for {!Ocaml_serde.Dom}. *)
module Dom = Ocaml_serde.Dom

(** Sample open enum sum type including skipped and [@serde(other)] constructors. *)
type job_state =
  | Queued  (** Waiting in queue. *)
  | In_progress  (** Currently running. *)
  | Internal_only  (** Skipped on wire. *)
  | Other_state of string  (** Forward-compatible unknown wire string. *)

(** Equality over {!job_state}.
    @param a First job state.
    @param b Second job state.
    @return [true] when equal. *)
let equal_job_state a b =
  match (a, b) with
  | Queued, Queued | In_progress, In_progress | Internal_only, Internal_only ->
      true
  | Other_state x, Other_state y -> String.equal x y
  | (Queued | In_progress | Internal_only | Other_state _), _ -> false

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

(** Exercises all 10 {!Case_rule.t} rules and string replacement.
    @param ctx Assertion context.
    @return [()]. *)
let test_case_rules ctx =
  let rules : (Case_rule.t * string) list =
    [
      (Case_rule.None_, "userAccountId");
      (Case_rule.Lowercase, "useraccountid");
      (Case_rule.Uppercase, "USERACCOUNTID");
      (Case_rule.Pascal_case, "UserAccountId");
      (Case_rule.Camel_case, "userAccountId");
      (Case_rule.Snake_case, "user_account_id");
      (Case_rule.Screaming_snake_case, "USER_ACCOUNT_ID");
      (Case_rule.Kebab_case, "user-account-id");
      (Case_rule.Screaming_kebab_case, "USER-ACCOUNT-ID");
      (Case_rule.Train_case, "User-Account-Id");
    ]
  in
  List.iter
    (fun (rule, expected) ->
      let tag = Case_rule.to_c_tag rule in
      ok ctx "of_c_tag" (Case_rule.of_c_tag tag) (fun r2 ->
          R.assert_true ctx "equal" (Case_rule.equal rule r2));
      let s = Case_rule.to_string rule in
      ok ctx "of_string" (Case_rule.of_string s) (fun r3 ->
          R.assert_true ctx "str roundtrip" (Case_rule.equal rule r3));
      R.assert_string_eq ctx "pp" s (Format.asprintf "%a" Case_rule.pp rule);
      ok ctx "apply" (Case_rule.apply rule "userAccountId") (fun actual ->
          R.assert_string_eq ctx s expected actual))
    rules;
  R.assert_false ctx "diff rules"
    (Case_rule.equal Case_rule.Snake_case Case_rule.Camel_case);
  err_code ctx "bad c_tag neg" Error.Invalid_argument (Case_rule.of_c_tag (-1l));
  err_code ctx "bad c_tag 99" Error.Invalid_argument (Case_rule.of_c_tag 99l);
  err_code ctx "bad name" Error.Invalid_argument
    (Case_rule.of_string "not_a_case");
  err_code ctx "nul rule" Error.Invalid_argument
    (Case_rule.of_string "snake\x00case");
  err_code ctx "nul ident" Error.Invalid_argument
    (Case_rule.apply Case_rule.Snake_case "a\x00b");
  err_code ctx "replace empty sub" Error.Invalid_argument
    (Case_rule.replace_all ~sub:"" ~by:"x" "abc");
  ok ctx "replace nul sub"
    (Case_rule.replace_all ~sub:"\x00" ~by:"_" "a\x00b")
    (fun s -> R.assert_string_eq ctx "a_b" "a_b" s);
  ok ctx "replace nul by"
    (Case_rule.replace_all ~sub:"_" ~by:"\x00" "a_b")
    (fun s -> R.assert_string_eq ctx "a\x00b" "a\x00b" s);
  ok ctx "replace nul input"
    (Case_rule.replace_all ~sub:"a" ~by:"z" "a\x00b")
    (fun s -> R.assert_string_eq ctx "z\x00b" "z\x00b" s);
  ok ctx "replace_all"
    (Case_rule.replace_all ~sub:"::" ~by:"." "a::b::c")
    (fun out -> R.assert_string_eq ctx "a.b.c" "a.b.c" out)

(** Exercises 100% of {!Enum} across open/closed variants, C tags, JSON, DOM, and SQL DDL.
    @param ctx Assertion context.
    @return [()]. *)
let test_enum_serde ctx =
  err_code ctx "empty name" Error.Invalid_argument
    (Enum.make ~name:"" ~equal:Int.equal [ Enum.variant "A" 1 () ]);
  err_code ctx "nul name" Error.Invalid_argument
    (Enum.make ~name:"a\x00b" ~equal:Int.equal [ Enum.variant "A" 1 () ]);
  err_code ctx "empty variants" Error.Invalid_argument
    (Enum.make ~name:"Empty" ~equal:Int.equal []);
  err_code ctx "empty variant ident" Error.Invalid_argument
    (Enum.make ~name:"BadV" ~equal:Int.equal [ Enum.variant "" 1 () ]);
  err_code ctx "dup int tag" Error.Duplicate_key
    (Enum.make ~name:"DupTag" ~equal:Int.equal
       [ Enum.variant ~value:5 "A" 1 (); Enum.variant ~value:5 "B" 2 () ]);
  err_code ctx "dup wire" Error.Duplicate_key
    (Enum.make ~name:"Dup" ~equal:Int.equal
       [
         Enum.variant ~wire_name:"same" "A" 1 ();
         Enum.variant ~wire_name:"same" "B" 2 ();
       ]);

  let fb =
    Enum.fallback
      ~to_other:(fun s -> Other_state s)
      ~of_other:(fun v ->
        match v with
        | Other_state s -> Some s
        | Queued | In_progress | Internal_only -> None)
  in
  ok ctx "min_int tag collision for pick_other_tag"
    (Enum.make ~name:"min_tag_e" ~other:fb ~equal:equal_job_state
       [ Enum.variant ~value:(Int32.to_int Int32.min_int) "Queued" Queued () ])
    (fun mc ->
      err_code ctx "unreg in open enum" Error.Unknown_variant
        (Enum.to_string mc In_progress);
      ok ctx "close mc" (Enum.close mc) (fun () -> ()));
  ok ctx "open enum make"
    (Enum.make ~name:"job_state" ~rename_all:Case_rule.Snake_case
       ~case_insensitive:true ~other:fb ~register_c:true ~equal:equal_job_state
       [
         Enum.variant ~value:10 "Queued" Queued ();
         Enum.variant ~value:20 ~aliases:[ "running"; "active" ] "InProgress"
           In_progress ();
         Enum.variant ~value:30 ~skip:true "InternalOnly" Internal_only ();
       ])
    (fun codec ->
      R.assert_true ctx "valid" (Enum.is_valid codec);
      R.assert_string_eq ctx "name" "job_state" (Enum.name codec);
      R.assert_int_eq ctx "2 wire names" 2 (List.length (Enum.wire_names codec));
      let _ = Enum.Internal.raw_meta codec in
      R.assert_true ctx "equal_val"
        (Enum.Internal.equal_val codec Queued Queued);

      ok ctx "to_str" (Enum.to_string codec In_progress) (fun s ->
          R.assert_string_eq ctx "in_progress" "in_progress" s);
      ok ctx "to_str other" (Enum.to_string codec (Other_state "custom'v"))
        (fun s -> R.assert_string_eq ctx "custom'v" "custom'v" s);
      err_code ctx "to_str skip" Error.Skipped_variant
        (Enum.to_string codec Internal_only);

      ok ctx "of_str exact" (Enum.of_string codec "queued") (fun v ->
          R.assert_true ctx "Queued" (equal_job_state Queued v));
      ok ctx "of_str alias ci" (Enum.of_string codec "RUNNING") (fun v ->
          R.assert_true ctx "In_progress" (equal_job_state In_progress v));
      err_code ctx "of_str skip" Error.Skipped_variant
        (Enum.of_string codec "internal_only");
      ok ctx "of_str fallback" (Enum.of_string codec "future_state") (fun v ->
          R.assert_true ctx "Other_state"
            (equal_job_state (Other_state "future_state") v));

      ok ctx "to_int" (Enum.to_int codec In_progress) (fun i ->
          R.assert_int_eq ctx "20" 20 i);
      err_code ctx "to_int other" Error.Unknown_variant
        (Enum.to_int codec (Other_state "x"));
      ok ctx "of_int 10" (Enum.of_int codec 10) (fun v ->
          R.assert_true ctx "Queued" (equal_job_state Queued v));
      err_code ctx "of_int miss" Error.Unknown_variant (Enum.of_int codec 999);

      (* JSON value / DOM / string (~as_int & ~allow_int) *)
      ok ctx "to_jv str" (Enum.to_json_value codec Queued) (fun jv ->
          ok ctx "of_jv str" (Enum.of_json_value codec jv) (fun v ->
              R.assert_true ctx "Queued" (equal_job_state Queued v)));
      ok ctx "to_jv int" (Enum.to_json_value ~as_int:true codec Queued)
        (fun jv ->
          err_code ctx "of_jv int disallowed" Error.Type_mismatch
            (Enum.of_json_value codec jv);
          ok ctx "of_jv allow_int"
            (Enum.of_json_value ~allow_int:true codec jv)
            (fun v -> R.assert_true ctx "Queued" (equal_job_state Queued v)));
      err_code ctx "of_jv bool" Error.Type_mismatch
        (Enum.of_json_value ~allow_int:true codec (J.bool true));

      ok ctx "to_dom str" (Enum.to_dom codec In_progress) (fun d ->
          ok ctx "of_dom str" (Enum.of_dom codec d) (fun v ->
              R.assert_true ctx "In_progress" (equal_job_state In_progress v)));
      ok ctx "to_dom int" (Enum.to_dom ~as_int:true codec In_progress)
        (fun d ->
          err_code ctx "of_dom int disallowed" Error.Type_mismatch
            (Enum.of_dom codec d);
          ok ctx "of_dom allow_int" (Enum.of_dom ~allow_int:true codec d)
            (fun v ->
              R.assert_true ctx "In_progress" (equal_job_state In_progress v)));
      ok ctx "dom null" (Dom.null ()) (fun dn ->
          err_code ctx "of_dom null" Error.Type_mismatch
            (Enum.of_dom ~allow_int:true codec dn));

      ok ctx "to_json_str" (Enum.to_json_string codec Queued) (fun js ->
          ok ctx "of_json_str" (Enum.of_json_string codec js) (fun v ->
              R.assert_true ctx "Queued" (equal_job_state Queued v)));
      ok ctx "to_json_str int"
        (Enum.to_json_string ~as_int:true codec Queued)
        (fun js ->
          ok ctx "of_json_str int"
            (Enum.of_json_string ~allow_int:true codec js)
            (fun v -> R.assert_true ctx "Queued" (equal_job_state Queued v)));

      let schema_jv = Enum.to_json_schema codec in
      R.assert_string_eq ctx "schema obj" "object" (J.kind_name schema_jv);
      ok ctx "sql check" (Enum.to_sql_check_expr ~column:"st" codec) (fun s ->
          R.assert_true ctx "IN" (String.includes ~affix:"IN (" s));
      ok ctx "pg create enum"
        (Enum.to_postgres_create_enum_sql ~type_name:"job_st_t" codec)
        (fun s ->
          R.assert_true ctx "AS ENUM" (String.includes ~affix:"AS ENUM" s));

      err_code ctx "of_str nul" Error.Unknown_variant
        (Enum.of_string codec "a\x00b");
      List.iter
        (fun bad_jv ->
          err_code ctx "of_jv bad" Error.Type_mismatch
            (Enum.of_json_value ~allow_int:false codec bad_jv))
        [ J.null; J.bool true; J.int 1; J.array []; J.object_ [] ];
      List.iter
        (fun s_json ->
          ok ctx "parse bad dom" (Dom.parse_string s_json) (fun bd ->
              err_code ctx "of_dom bad" Error.Type_mismatch
                (Enum.of_dom ~allow_int:false codec bd);
              ok ctx "close bd" (Dom.close bd) (fun () -> ())))
        [ "null"; "true"; "1"; "[]"; "{}" ];
      err_code ctx "empty col sql check" Error.Invalid_argument
        (Enum.to_sql_check_expr ~column:"" codec);

      (* Registered C enum lookup via of_c_enum_meta *)
      err_code ctx "c_enum 0n empty" Error.Invalid_argument
        (Enum.of_c_enum_meta 0n);
      err_code ctx "c_enum miss" Error.Not_found
        (Enum.of_c_enum_meta ~lookup_name:"NoSuchEnum" 0n);
      ok ctx "c_enum lookup"
        (Enum.of_c_enum_meta ~case_insensitive:true ~lookup_name:"job_state" 0n)
        (fun c_enum ->
          ok ctx "c_enum to_str" (Enum.to_string c_enum 10l) (fun w ->
              R.assert_string_eq ctx "queued" "queued" w);
          err_code ctx "c_enum unreg tag" Error.Unknown_variant
            (Enum.to_string c_enum 999l);
          err_code ctx "c_enum matched_other without fb" Error.Unknown_variant
            (Enum.of_string c_enum "unrecognized_wire");
          ok ctx "c_enum close" (Enum.close c_enum) (fun () -> ()));

      ok ctx "close codec" (Enum.close codec) (fun () -> ());
      R.assert_false ctx "closed" (Enum.is_valid codec));

  (* Closed enum without @serde(other) + all-skipped SQL check error *)
  ok ctx "closed enum"
    (Enum.make ~name:"closed_e" ~equal:String.equal
       [
         Enum.variant ~wire_name:"a'b" "AB" "ab" ();
         Enum.variant ~skip:true "SkipOnly" "sk" ();
       ])
    (fun ce ->
      err_code ctx "unknown var" Error.Unknown_variant
        (Enum.of_string ce "nope");
      err_code ctx "unregistered ocaml val" Error.Unknown_variant
        (Enum.to_string ce "unregistered");
      ok ctx "sql check escaped quote"
        (Enum.to_sql_check_expr ~column:"c" ce)
        (fun s -> R.assert_true ctx "escaped ''" (String.includes ~affix:"'a''b'" s)));

  ok ctx "all skipped enum"
    (Enum.make ~name:"all_skip" ~equal:Int.equal
       [ Enum.variant ~skip:true "S" 0 () ])
    (fun sk ->
      err_code ctx "all_skip of_string <none>" Error.Unknown_variant
        (Enum.of_string sk "anything");
      err_code ctx "empty check err" Error.Invalid_argument
        (Enum.to_sql_check_expr ~column:"c" sk);
      err_code ctx "empty pg enum err" Error.Invalid_argument
        (Enum.to_postgres_create_enum_sql sk))

(** Executes all test cases in [test_case_rule_and_enum].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "case_rule_and_enum"
    [
      { R.name = "case_rules"; fn = test_case_rules };
      { R.name = "enum_serde"; fn = test_enum_serde };
    ]

(** Process entrypoint for [test_case_rule_and_enum]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
