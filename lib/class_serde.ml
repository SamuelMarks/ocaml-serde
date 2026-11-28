(** Strongly-typed OCaml 5.5 OOP class (`object ... end`) bidirectional JSON, DOM, form-urlencoded, and in-place patch serde. *)

open Result_syntax

(** Standard OOP interface implemented by serializable OCaml 5.5 objects. *)
class type serializable_object = object
  (** Encodes [self] into a newly allocated C {!Dom.t} node.
      @return [Ok dom_node] or [Error e]. *)
  method to_json_dom : ((Dom.owned, Dom.rw) Dom.t, Error.t) result

  (** Encodes [self] into a pure {!Json_value.t} AST.
      @return [Ok jv] or [Error e]. *)
  method to_json_value : (Json_value.t, Error.t) result

  (** Serializes [self] to a UTF-8 JSON string (compact, pretty, or RFC 8785 JCS canonical).
      @param pretty Pretty-print with indentation when [true].
      @param canonical Emit RFC 8785 JCS canonical JSON when [true].
      @param () Trailing unit argument.
      @return [Ok json_str] or [Error e]. *)
  method to_json_string :
    ?pretty:bool -> ?canonical:bool -> unit -> (string, Error.t) result

  (** Validates all field constraints on [self].
      @return [Ok ()] or [Error Constraint_violation]. *)
  method validate : (unit, Error.t) result
end

(** OOP interface extending {!serializable_object} with in-place RFC 7396 and RFC 6902 patching. *)
class type mutable_patchable_object = object
  (** Inherit read/serialize operations from {!serializable_object}. *)
  inherit serializable_object

  (** Applies an RFC 7396 JSON Merge Patch string onto [self] in place.
      @param patch_json RFC 7396 Merge Patch JSON text.
      @return [Ok ()] or [Error e] (leaving [self] unmutated on validation error). *)
  method apply_merge_patch : string -> (unit, Error.t) result

  (** Applies RFC 6902 JSON Patch operations onto [self] in place.
      @param ops Ordered list of RFC 6902 patch operations.
      @return [Ok ()] or [Error e] (leaving [self] unmutated on failure). *)
  method apply_json_patch : Patch.op list -> (unit, Error.t) result
end

(** Applicative constructor + method-getter/setter builder for an OCaml class type ['cls]. *)
type ('cls, 'ctor) builder = {
  cb_rec : ('cls, 'ctor) Record.builder;  (** Underlying applicative record builder. *)
  cb_total_props : int;  (** Count of declared method properties. *)
  cb_syncs_rev : ('cls -> 'cls -> unit) list;  (** Reversed property sync thunks (`dst -> src -> ()`). *)
}

(** Sealed bidirectional schema for an OCaml class type ['cls]. *)
type 'cls schema = {
  cs_rec : 'cls Record.schema;  (** Underlying sealed record schema. *)
  cs_total_props : int;  (** Total property count. *)
  cs_syncs : ('cls -> 'cls -> unit) list;  (** Ordered property sync thunks (`dst -> src -> ()`). *)
}

(** Starts an applicative class schema builder from a class factory/constructor [ctor].
    @param attr Optional container-wide `@serde` attributes.
    @param doc Optional class description for JSON Schema.
    @param name Logical class/table name.
    @param ctor Curried factory function (e.g. [fun id name -> new user ~id ~name ()]).
    @return Unsealed [('cls, 'ctor) builder]. *)
let class_ ?attr ?doc name ctor =
  {
    cb_rec = Record.object_ ?attr ?doc name ctor;
    cb_total_props = 0;
    cb_syncs_rev = [];
  }

(** Appends an optional `~set` mutator sync thunk onto [syncs_rev].
    @param set Optional mutator method.
    @param get Getter method.
    @param syncs_rev Existing reversed sync thunks.
    @return Updated reversed sync thunks. *)
let record_setter set get syncs_rev =
  match set with
  | None -> syncs_rev
  | Some setter -> (fun dst src -> setter dst (get src)) :: syncs_rev

(** Appends a required scalar method property to a class builder.
    @param set Optional mutable setter ([fun obj v -> obj#set_prop v]) enabling in-place patching.
    @param attr Optional `@serde` field and constraint attributes.
    @param name Method / wire base name.
    @param witness Scalar witness for ['a].
    @param get Method getter ([fun obj -> obj#prop]).
    @param b Upstream class builder expecting ['a -> 'rest].
    @return Advanced class builder expecting ['rest]. *)
let method_field ?set ?attr name witness get b =
  {
    cb_rec = Record.field ?attr name witness get b.cb_rec;
    cb_total_props = b.cb_total_props + 1;
    cb_syncs_rev = record_setter set get b.cb_syncs_rev;
  }

(** Appends an optional/nullable scalar method property (`'a option`) to a class builder.
    @param emit_null Emit JSON [null] when [None] (defaults to [false]).
    @param set Optional mutable setter ([fun obj v -> obj#set_prop v]).
    @param attr Optional `@serde` field and constraint attributes.
    @param name Method / wire base name.
    @param witness Inner scalar witness.
    @param get Method getter ([fun obj -> obj#prop]).
    @param b Upstream class builder expecting ['a option -> 'rest].
    @return Advanced class builder expecting ['rest]. *)
let method_opt ?emit_null ?set ?attr name witness get b =
  {
    cb_rec = Record.field_opt ?emit_null ?attr name witness get b.cb_rec;
    cb_total_props = b.cb_total_props + 1;
    cb_syncs_rev = record_setter set get b.cb_syncs_rev;
  }

(** Appends a defaulted scalar method property to a class builder.
    @param omit_default Omit property on serialize when equal to [default] (defaults to [false]).
    @param set Optional mutable setter.
    @param attr Optional `@serde` field attributes.
    @param default Fallback value when omitted or [null].
    @param name Method / wire base name.
    @param witness Scalar witness.
    @param get Method getter.
    @param b Upstream class builder expecting ['a -> 'rest].
    @return Advanced class builder expecting ['rest]. *)
let method_default ?omit_default ?set ?attr ~default name witness get b =
  {
    cb_rec =
      Record.field_default ?omit_default ?attr ~default name witness get
        b.cb_rec;
    cb_total_props = b.cb_total_props + 1;
    cb_syncs_rev = record_setter set get b.cb_syncs_rev;
  }

(** Appends a nested class or record property (via any {!Record.type-schema}) to a class builder.
    @param default Optional fallback value when [skip_deserializing = true].
    @param set Optional mutable setter.
    @param attr Optional `@serde` field attributes.
    @param name Method / wire base name.
    @param sub Nested record or class schema (use {!as_record_schema} for nested classes).
    @param get Method getter.
    @param b Upstream class builder expecting ['sub -> 'rest].
    @return Advanced class builder expecting ['rest]. *)
let method_nested ?default ?set ?attr name sub get b =
  {
    cb_rec = Record.field_nested ?default ?attr name sub get b.cb_rec;
    cb_total_props = b.cb_total_props + 1;
    cb_syncs_rev = record_setter set get b.cb_syncs_rev;
  }

(** Appends an ['a array] method property to a class builder.
    @param default Optional fallback array when omitted.
    @param set Optional mutable setter.
    @param attr Optional `@serde` field and length/uniqueness attributes.
    @param name Method / wire base name.
    @param elem Element codec witness.
    @param get Method getter.
    @param b Upstream class builder expecting ['a array -> 'rest].
    @return Advanced class builder expecting ['rest]. *)
let method_array ?default ?set ?attr name elem get b =
  {
    cb_rec = Record.field_array ?default ?attr name elem get b.cb_rec;
    cb_total_props = b.cb_total_props + 1;
    cb_syncs_rev = record_setter set get b.cb_syncs_rev;
  }

(** Appends an ['a list] method property to a class builder.
    @param default Optional fallback list when omitted.
    @param set Optional mutable setter.
    @param attr Optional `@serde` field and length/uniqueness attributes.
    @param name Method / wire base name.
    @param elem Element codec witness.
    @param get Method getter.
    @param b Upstream class builder expecting ['a list -> 'rest].
    @return Advanced class builder expecting ['rest]. *)
let method_list ?default ?set ?attr name elem get b =
  {
    cb_rec = Record.field_list ?default ?attr name elem get b.cb_rec;
    cb_total_props = b.cb_total_props + 1;
    cb_syncs_rev = record_setter set get b.cb_syncs_rev;
  }

(** Finalizes a saturated [('cls, 'cls) builder] into a reusable class {!type-schema}.
    @param b Saturated class builder.
    @return Sealed {!type-schema}. *)
let seal b =
  {
    cs_rec = Record.seal b.cb_rec;
    cs_total_props = b.cb_total_props;
    cs_syncs = List.rev b.cb_syncs_rev;
  }

(** Projects a class schema onto its underlying {!Record.type-schema} for composition with nested fields, `C_struct`, and `Sql`.
    @param s Class schema.
    @return Underlying {!Record.type-schema}. *)
let as_record_schema s = s.cs_rec

(** Returns the logical class/table name of [s].
    @param s Class schema.
    @return Class name string. *)
let schema_name s = Record.schema_name s.cs_rec

(** Tests value equality of two class instances via their declared method getters.
    @param s Class schema.
    @param a First object instance.
    @param b Second object instance.
    @return [true] if all declared properties compare equal. *)
let equal s a b = Record.equal s.cs_rec a b

(** Validates all field constraints on an object instance [obj].
    @param s Class schema.
    @param obj Object instance to validate.
    @return [Ok ()] or [Error Constraint_violation]. *)
let validate s obj = Record.validate s.cs_rec obj

(** Encodes [obj] directly into an owned mutable C {!Dom.t} node.
    @param s Class schema.
    @param obj Object instance.
    @return [Ok dom_node] or [Error e]. *)
let to_dom s obj = Record.to_dom s.cs_rec obj

(** Instantiates a ['cls] object directly from a live C {!Dom.t} node.
    @param s Class schema.
    @param dom Source DOM node.
    @return [Ok instance] or [Error e]. *)
let of_dom s dom = Record.of_dom s.cs_rec dom

(** Encodes [obj] into a pure {!Json_value.t} AST.
    @param s Class schema.
    @param obj Object instance.
    @return [Ok json_val] or [Error e]. *)
let to_json_value s obj = Record.to_json_value s.cs_rec obj

(** Instantiates a ['cls] object from a pure {!Json_value.t} AST.
    @param s Class schema.
    @param jv Source JSON value.
    @return [Ok instance] or [Error e]. *)
let of_json_value s jv = Record.of_json_value s.cs_rec jv

(** Serializes [obj] to a UTF-8 JSON string (compact, pretty, or RFC 8785 JCS canonical).
    @param pretty Pretty-print when [true] (defaults to [false]).
    @param canonical Emit RFC 8785 JCS canonical JSON when [true] (defaults to [false]).
    @param s Class schema.
    @param obj Object instance.
    @return [Ok json_str] or [Error e]. *)
let to_json_string ?pretty ?canonical s obj =
  Record.to_json_string ?pretty ?canonical s.cs_rec obj

(** Parses a UTF-8 JSON / JSONC string into a newly instantiated ['cls] object.
    @param options Optional parser profile.
    @param s Class schema.
    @param json_str Input JSON text.
    @return [Ok instance] or [Error e]. *)
let of_json_string ?options s json_str =
  Record.of_json_string ?options s.cs_rec json_str

(** Ensures [s] can mutate [obj] in place (either zero properties or at least one `~set` mutator).
    @param s Class schema.
    @return [Ok ()] or [Error Borrowed_immutable]. *)
let ensure_patchable s =
  if s.cs_total_props > 0 && Int.equal (List.length s.cs_syncs) 0 then
    fail Error.Borrowed_immutable
      (Printf.sprintf
         "Class schema '%s' has no mutable ~set methods for in-place patching"
         (schema_name s))
  else Ok ()

(** Applies an RFC 7396 JSON Merge Patch string onto [obj] in place via its registered `~set` mutator methods.
    @param s Class schema with `~set` mutators.
    @param obj Mutable target object instance.
    @param patch_json RFC 7396 Merge Patch JSON text.
    @return [Ok ()] or [Error Borrowed_immutable] / [Error e] (atomic: [obj] is untouched if validation fails). *)
let apply_merge_patch_in_place s obj patch_json =
  let* () = ensure_patchable s in
  let+ updated = Record.apply_merge_patch s.cs_rec obj patch_json in
  List.iter (fun sync -> sync obj updated) s.cs_syncs

(** Applies RFC 6902 JSON Patch operations onto [obj] in place via its registered `~set` mutator methods.
    @param s Class schema with `~set` mutators.
    @param obj Mutable target object instance.
    @param ops Ordered list of RFC 6902 operations.
    @return [Ok ()] or [Error Borrowed_immutable] / [Error e] (atomic: [obj] is untouched if validation fails). *)
let apply_json_patch_in_place s obj ops =
  let* () = ensure_patchable s in
  let+ updated = Record.apply_json_patch s.cs_rec obj ops in
  List.iter (fun sync -> sync obj updated) s.cs_syncs

(** Serializes [obj] to `application/x-www-form-urlencoded` wire text.
    @param s Class schema.
    @param obj Object instance.
    @return [Ok form_str] or [Error e]. *)
let to_form_urlencoded s obj = Record.to_form_urlencoded s.cs_rec obj

(** Instantiates a ['cls] object from `application/x-www-form-urlencoded` wire text.
    @param s Class schema.
    @param form_str Input query/form string.
    @return [Ok instance] or [Error e]. *)
let of_form_urlencoded s form_str = Record.of_form_urlencoded s.cs_rec form_str

(** Emits a Draft 2020-12 / OpenAPI 3.2 JSON Schema for [s].
    @param s Class schema.
    @return Draft 2020-12 JSON Schema AST. *)
let to_json_schema s = Record.to_json_schema s.cs_rec
