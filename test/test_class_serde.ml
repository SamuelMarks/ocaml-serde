(** Exhaustive unit suite for {!Ocaml_serde.Class_serde} OCaml 5.5 OOP object serialization, deserialization, and atomic in-place patching. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

(** Alias for {!Ocaml_serde.Json_value}. *)
module J = Ocaml_serde.Json_value

(** Alias for {!Ocaml_serde.Patch}. *)
module Patch = Ocaml_serde.Patch

(** Alias for {!Ocaml_serde.Field_attr}. *)
module FA = Ocaml_serde.Field_attr

(** Alias for {!Ocaml_serde.Scalar}. *)
module Scalar = Ocaml_serde.Scalar

(** Alias for {!Ocaml_serde.Record}. *)
module Record = Ocaml_serde.Record

(** Alias for {!Ocaml_serde.Class_serde}. *)
module CS = Ocaml_serde.Class_serde

(** Nested contact record attached to {!profile_obj}. *)
type contact = {
  email : string;  (** Contact email address. *)
}

(** Schema for {!contact}. *)
let contact_schema : contact Record.schema =
  Record.object_ "contact" (fun email -> { email })
  |> Record.field "email" Scalar.string (fun c -> c.email)
  |> Record.seal

(** Mutable OCaml 5.5 class exercising all {!CS} method combinators and atomic in-place patching.
    @param init_id Initial identifier.
    @param init_name Initial username.
    @param init_bio Initial optional bio.
    @param init_role Initial defaulted role.
    @param init_contact Initial nested contact record.
    @param init_tags Initial tags array.
    @param init_scores Initial scores list. *)
class profile_obj (init_id : int) (init_name : string) (init_bio : string option)
  (init_role : string) (init_contact : contact) (init_tags : string array)
  (init_scores : int list) =
  object
    (** Mutable identifier. *)
    val mutable id_v = init_id

    (** Mutable username. *)
    val mutable name_v = init_name

    (** Mutable optional bio. *)
    val mutable bio_v = init_bio

    (** Mutable defaulted role. *)
    val mutable role_v = init_role

    (** Mutable nested contact record. *)
    val mutable contact_v = init_contact

    (** Mutable tags array. *)
    val mutable tags_v = init_tags

    (** Mutable scores list. *)
    val mutable scores_v = init_scores

    (** Reads identifier.
        @return Current [id]. *)
    method id = id_v

    (** Updates identifier.
        @param v New [id].
        @return [()]. *)
    method set_id v = id_v <- v

    (** Reads username.
        @return Current [name]. *)
    method name = name_v

    (** Updates username.
        @param v New [name].
        @return [()]. *)
    method set_name v = name_v <- v

    (** Reads optional bio.
        @return Current [bio]. *)
    method bio = bio_v

    (** Updates optional bio.
        @param v New [bio].
        @return [()]. *)
    method set_bio v = bio_v <- v

    (** Reads role.
        @return Current [role]. *)
    method role = role_v

    (** Updates role.
        @param v New [role].
        @return [()]. *)
    method set_role v = role_v <- v

    (** Reads nested contact.
        @return Current {!contact}. *)
    method contact = contact_v

    (** Updates nested contact.
        @param v New {!contact}.
        @return [()]. *)
    method set_contact v = contact_v <- v

    (** Reads tags array.
        @return Current tags array. *)
    method tags = tags_v

    (** Updates tags array.
        @param v New tags array.
        @return [()]. *)
    method set_tags v = tags_v <- v

    (** Reads scores list.
        @return Current scores list. *)
    method scores = scores_v

    (** Updates scores list.
        @param v New scores list.
        @return [()]. *)
    method set_scores v = scores_v <- v
  end

(** Sealed mutable class schema for {!profile_obj}. *)
let profile_schema : profile_obj CS.schema =
  CS.class_ ~doc:"Profile class" "profile"
    (fun id name bio role contact tags scores ->
      new profile_obj id name bio role contact tags scores)
  |> CS.method_field
       ~set:(fun o v -> o#set_id v)
       ~attr:(FA.make ~min:1.0 ())
       "id" Scalar.int
       (fun o -> o#id)
  |> CS.method_field
       ~set:(fun o v -> o#set_name v)
       ~attr:(FA.make ~min_len:2 ())
       "name" Scalar.string
       (fun o -> o#name)
  |> CS.method_opt ~emit_null:false
       ~set:(fun o v -> o#set_bio v)
       "bio" Scalar.string
       (fun o -> o#bio)
  |> CS.method_default ~omit_default:false
       ~set:(fun o v -> o#set_role v)
       ~default:"member" "role" Scalar.string
       (fun o -> o#role)
  |> CS.method_nested
       ~set:(fun o v -> o#set_contact v)
       "contact" contact_schema
       (fun o -> o#contact)
  |> CS.method_array ~default:[||]
       ~set:(fun o v -> o#set_tags v)
       "tags"
       (Record.Elem.scalar Scalar.string)
       (fun o -> o#tags)
  |> CS.method_list ~default:[]
       ~set:(fun o v -> o#set_scores v)
       "scores"
       (Record.Elem.scalar Scalar.int)
       (fun o -> o#scores)
  |> CS.seal

(** Read-only class schema without [~set] mutators to verify {!Error.Borrowed_immutable}. *)
let readonly_profile_schema : profile_obj CS.schema =
  CS.class_ "ro_profile" (fun id ->
      new profile_obj id "ro" None "member" { email = "a@b" } [||] [])
  |> CS.method_field "id" Scalar.int (fun o -> o#id)
  |> CS.seal

(** Adapter class implementing {!CS.mutable_patchable_object} directly over {!profile_schema}.
    @param inner Wrapped {!profile_obj} instance. *)
class patchable_wrapper (inner : profile_obj) : CS.mutable_patchable_object =
  object
    (** Encodes wrapped object to C DOM.
        @return DOM node result. *)
    method to_json_dom = CS.to_dom profile_schema inner

    (** Encodes wrapped object to {!J.t}.
        @return JSON value result. *)
    method to_json_value = CS.to_json_value profile_schema inner

    (** Serializes wrapped object to JSON string.
        @param pretty Optional pretty flag.
        @param canonical Optional canonical flag.
        @param () Unit argument.
        @return JSON string result. *)
    method to_json_string ?pretty ?canonical () =
      CS.to_json_string ?pretty ?canonical profile_schema inner

    (** Validates wrapped object constraints.
        @return Validation result. *)
    method validate = CS.validate profile_schema inner

    (** Applies RFC 7396 Merge Patch onto wrapped object in place.
        @param patch_json Merge patch text.
        @return Unit result. *)
    method apply_merge_patch patch_json =
      CS.apply_merge_patch_in_place profile_schema inner patch_json

    (** Applies RFC 6902 JSON Patch onto wrapped object in place.
        @param ops RFC 6902 operations.
        @return Unit result. *)
    method apply_json_patch ops =
      CS.apply_json_patch_in_place profile_schema inner ops
  end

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

(** Exercises 100% of {!CS} across DOM, JSON, form-urlencoded, validation, and atomic in-place patching.
    @param ctx Assertion context.
    @return [()]. *)
let test_class_serde_and_patching ctx =
  R.assert_string_eq ctx "schema_name" "profile"
    (CS.schema_name profile_schema);
  let _ = CS.as_record_schema profile_schema in
  let _ = CS.to_json_schema profile_schema in

  let obj =
    new profile_obj 10 "alice" (Some "ocaml dev") "admin"
      { email = "alice@example.com" } [| "ml"; "c89" |] [ 100; 200 ]
  in
  ok ctx "validate" (CS.validate profile_schema obj) (fun () -> ());
  ok ctx "to_dom" (CS.to_dom profile_schema obj) (fun d ->
      ok ctx "of_dom" (CS.of_dom profile_schema d) (fun o2 ->
          R.assert_true ctx "dom eq" (CS.equal profile_schema obj o2)));
  ok ctx "to_jv" (CS.to_json_value profile_schema obj) (fun jv ->
      ok ctx "of_jv" (CS.of_json_value profile_schema jv) (fun o2 ->
          R.assert_true ctx "jv eq" (CS.equal profile_schema obj o2)));
  ok ctx "to_str" (CS.to_json_string ~canonical:true profile_schema obj)
    (fun s ->
      ok ctx "of_str" (CS.of_json_string profile_schema s) (fun o2 ->
          R.assert_true ctx "str eq" (CS.equal profile_schema obj o2)));

  (* Form-urlencoded on simple flat class *)
  let ro_obj = new profile_obj 5 "ro" None "member" { email = "x@y" } [||] [] in
  ok ctx "ro form" (CS.to_form_urlencoded readonly_profile_schema ro_obj)
    (fun f ->
      ok ctx "ro of_form"
        (CS.of_form_urlencoded readonly_profile_schema f)
        (fun o2 -> R.assert_int_eq ctx "id=5" 5 o2#id));
  err_code ctx "ro merge immutable" Error.Borrowed_immutable
    (CS.apply_merge_patch_in_place readonly_profile_schema ro_obj "{\"id\":9}");
  err_code ctx "ro jpatch immutable" Error.Borrowed_immutable
    (CS.apply_json_patch_in_place readonly_profile_schema ro_obj
       [ Patch.Replace { path = "/id"; value = J.int 9 } ]);

  (* Atomic in-place patching through mutable_patchable_object *)
  let wrap = new patchable_wrapper obj in
  ok ctx "wrap dom" wrap#to_json_dom (fun _ -> ());
  ok ctx "wrap jv" wrap#to_json_value (fun _ -> ());
  ok ctx "wrap str" (wrap#to_json_string ~pretty:true ()) (fun _ -> ());
  ok ctx "wrap validate" wrap#validate (fun () -> ());

  ok ctx "in-place merge"
    (wrap#apply_merge_patch "{\"name\":\"alicia\",\"bio\":null}")
    (fun () ->
      R.assert_string_eq ctx "mutated name" "alicia" obj#name;
      R.assert_true ctx "bio cleared" (Option.is_none obj#bio));

  (* Failed constraint must leave `obj` completely unmutated *)
  err_code ctx "atomic rollback merge" Error.Constraint_violation
    (wrap#apply_merge_patch "{\"name\":\"x\",\"id\":0}");
  R.assert_string_eq ctx "still alicia" "alicia" obj#name;
  R.assert_int_eq ctx "still 10" 10 obj#id;

  ok ctx "in-place json patch"
    (wrap#apply_json_patch
       [
         Patch.Test { path = "/id"; value = J.int 10 };
         Patch.Replace { path = "/role"; value = J.string "owner" };
       ])
    (fun () -> R.assert_string_eq ctx "owner" "owner" obj#role);
  err_code ctx "failed test rollback" Error.Patch_test_failed
    (wrap#apply_json_patch
       [ Patch.Test { path = "/id"; value = J.int 999 } ])

(** Executes all test cases in [test_class_serde].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "class_serde"
    [
      {
        R.name = "class_serde_and_patching";
        fn = test_class_serde_and_patching;
      };
    ]

(** Process entrypoint for [test_class_serde]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
