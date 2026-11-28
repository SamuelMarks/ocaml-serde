(** Strongly-typed OCaml 5.5 OOP class (`object ... end`) bidirectional JSON, DOM, form-urlencoded, and in-place patch serde. *)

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

(** Sealed bidirectional schema for an OCaml class type ['cls]. *)
type 'cls schema

(** Applicative constructor + method-getter/setter builder for an OCaml class type ['cls]. *)
type ('cls, 'ctor) builder

(** Starts an applicative class schema builder from a class factory/constructor [ctor].
    @param attr Optional container-wide `@serde` attributes.
    @param doc Optional class description for JSON Schema.
    @param name Logical class/table name.
    @param ctor Curried factory function (e.g. [fun id name -> new user ~id ~name ()]).
    @return Unsealed [('cls, 'ctor) builder]. *)
val class_ :
  ?attr:Field_attr.container ->
  ?doc:string ->
  string ->
  'ctor ->
  ('cls, 'ctor) builder

(** Appends a required scalar method property to a class builder.
    @param set Optional mutable setter ([fun obj v -> obj#set_prop v]) enabling in-place patching.
    @param attr Optional `@serde` field and constraint attributes.
    @param name Method / wire base name.
    @param witness Scalar witness for ['a].
    @param get Method getter ([fun obj -> obj#prop]).
    @param b Upstream class builder expecting ['a -> 'rest].
    @return Advanced class builder expecting ['rest]. *)
val method_field :
  ?set:('cls -> 'a -> unit) ->
  ?attr:'a Field_attr.t ->
  string ->
  'a Scalar.t ->
  ('cls -> 'a) ->
  ('cls, 'a -> 'rest) builder ->
  ('cls, 'rest) builder

(** Appends an optional/nullable scalar method property (`'a option`) to a class builder.
    @param emit_null Emit JSON [null] when [None] (defaults to [false]).
    @param set Optional mutable setter ([fun obj v -> obj#set_prop v]).
    @param attr Optional `@serde` field and constraint attributes.
    @param name Method / wire base name.
    @param witness Inner scalar witness.
    @param get Method getter ([fun obj -> obj#prop]).
    @param b Upstream class builder expecting ['a option -> 'rest].
    @return Advanced class builder expecting ['rest]. *)
val method_opt :
  ?emit_null:bool ->
  ?set:('cls -> 'a option -> unit) ->
  ?attr:'a option Field_attr.t ->
  string ->
  'a Scalar.t ->
  ('cls -> 'a option) ->
  ('cls, 'a option -> 'rest) builder ->
  ('cls, 'rest) builder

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
val method_default :
  ?omit_default:bool ->
  ?set:('cls -> 'a -> unit) ->
  ?attr:'a Field_attr.t ->
  default:'a ->
  string ->
  'a Scalar.t ->
  ('cls -> 'a) ->
  ('cls, 'a -> 'rest) builder ->
  ('cls, 'rest) builder

(** Appends a nested class or record property (via any {!Record.type-schema}) to a class builder.
    @param default Optional fallback value when [skip_deserializing = true].
    @param set Optional mutable setter.
    @param attr Optional `@serde` field attributes.
    @param name Method / wire base name.
    @param sub Nested record or class schema (use {!as_record_schema} for nested classes).
    @param get Method getter.
    @param b Upstream class builder expecting ['sub -> 'rest].
    @return Advanced class builder expecting ['rest]. *)
val method_nested :
  ?default:'sub ->
  ?set:('cls -> 'sub -> unit) ->
  ?attr:'sub Field_attr.t ->
  string ->
  'sub Record.schema ->
  ('cls -> 'sub) ->
  ('cls, 'sub -> 'rest) builder ->
  ('cls, 'rest) builder

(** Appends an ['a array] method property to a class builder.
    @param default Optional fallback array when omitted.
    @param set Optional mutable setter.
    @param attr Optional `@serde` field and length/uniqueness attributes.
    @param name Method / wire base name.
    @param elem Element codec witness.
    @param get Method getter.
    @param b Upstream class builder expecting ['a array -> 'rest].
    @return Advanced class builder expecting ['rest]. *)
val method_array :
  ?default:'a array ->
  ?set:('cls -> 'a array -> unit) ->
  ?attr:'a array Field_attr.t ->
  string ->
  'a Record.elem_codec ->
  ('cls -> 'a array) ->
  ('cls, 'a array -> 'rest) builder ->
  ('cls, 'rest) builder

(** Appends an ['a list] method property to a class builder.
    @param default Optional fallback list when omitted.
    @param set Optional mutable setter.
    @param attr Optional `@serde` field and length/uniqueness attributes.
    @param name Method / wire base name.
    @param elem Element codec witness.
    @param get Method getter.
    @param b Upstream class builder expecting ['a list -> 'rest].
    @return Advanced class builder expecting ['rest]. *)
val method_list :
  ?default:'a list ->
  ?set:('cls -> 'a list -> unit) ->
  ?attr:'a list Field_attr.t ->
  string ->
  'a Record.elem_codec ->
  ('cls -> 'a list) ->
  ('cls, 'a list -> 'rest) builder ->
  ('cls, 'rest) builder

(** Finalizes a saturated [('cls, 'cls) builder] into a reusable class {!type-schema}.
    @param b Saturated class builder.
    @return Sealed {!type-schema}. *)
val seal : ('cls, 'cls) builder -> 'cls schema

(** Projects a class schema onto its underlying {!Record.type-schema} for composition with nested fields, `C_struct`, and `Sql`.
    @param s Class schema.
    @return Underlying {!Record.type-schema}. *)
val as_record_schema : 'cls schema -> 'cls Record.schema

(** Returns the logical class/table name of [s].
    @param s Class schema.
    @return Class name string. *)
val schema_name : 'cls schema -> string

(** Tests value equality of two class instances via their declared method getters.
    @param s Class schema.
    @param a First object instance.
    @param b Second object instance.
    @return [true] if all declared properties compare equal. *)
val equal : 'cls schema -> 'cls -> 'cls -> bool

(** Validates all field constraints on an object instance [obj].
    @param s Class schema.
    @param obj Object instance to validate.
    @return [Ok ()] or [Error Constraint_violation]. *)
val validate : 'cls schema -> 'cls -> (unit, Error.t) result

(** Encodes [obj] directly into an owned mutable C {!Dom.t} node.
    @param s Class schema.
    @param obj Object instance.
    @return [Ok dom_node] or [Error e]. *)
val to_dom : 'cls schema -> 'cls -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Instantiates a ['cls] object directly from a live C {!Dom.t} node.
    @param s Class schema.
    @param dom Source DOM node.
    @return [Ok instance] or [Error e]. *)
val of_dom : 'cls schema -> ('own, 'perm) Dom.t -> ('cls, Error.t) result

(** Encodes [obj] into a pure {!Json_value.t} AST.
    @param s Class schema.
    @param obj Object instance.
    @return [Ok json_val] or [Error e]. *)
val to_json_value : 'cls schema -> 'cls -> (Json_value.t, Error.t) result

(** Instantiates a ['cls] object from a pure {!Json_value.t} AST.
    @param s Class schema.
    @param jv Source JSON value.
    @return [Ok instance] or [Error e]. *)
val of_json_value : 'cls schema -> Json_value.t -> ('cls, Error.t) result

(** Serializes [obj] to a UTF-8 JSON string (compact, pretty, or RFC 8785 JCS canonical).
    @param pretty Pretty-print when [true] (defaults to [false]).
    @param canonical Emit RFC 8785 JCS canonical JSON when [true] (defaults to [false]).
    @param s Class schema.
    @param obj Object instance.
    @return [Ok json_str] or [Error e]. *)
val to_json_string :
  ?pretty:bool -> ?canonical:bool -> 'cls schema -> 'cls -> (string, Error.t) result

(** Parses a UTF-8 JSON / JSONC string into a newly instantiated ['cls] object.
    @param options Optional parser profile.
    @param s Class schema.
    @param json_str Input JSON text.
    @return [Ok instance] or [Error e]. *)
val of_json_string :
  ?options:Parse_options.t -> 'cls schema -> string -> ('cls, Error.t) result

(** Applies an RFC 7396 JSON Merge Patch string onto [obj] in place via its registered `~set` mutator methods.
    @param s Class schema with `~set` mutators.
    @param obj Mutable target object instance.
    @param patch_json RFC 7396 Merge Patch JSON text.
    @return [Ok ()] or [Error Borrowed_immutable] / [Error e] (atomic: [obj] is untouched if validation fails). *)
val apply_merge_patch_in_place :
  'cls schema -> 'cls -> string -> (unit, Error.t) result

(** Applies RFC 6902 JSON Patch operations onto [obj] in place via its registered `~set` mutator methods.
    @param s Class schema with `~set` mutators.
    @param obj Mutable target object instance.
    @param ops Ordered list of RFC 6902 operations.
    @return [Ok ()] or [Error Borrowed_immutable] / [Error e] (atomic: [obj] is untouched if validation fails). *)
val apply_json_patch_in_place :
  'cls schema -> 'cls -> Patch.op list -> (unit, Error.t) result

(** Serializes [obj] to `application/x-www-form-urlencoded` wire text.
    @param s Class schema.
    @param obj Object instance.
    @return [Ok form_str] or [Error e]. *)
val to_form_urlencoded : 'cls schema -> 'cls -> (string, Error.t) result

(** Instantiates a ['cls] object from `application/x-www-form-urlencoded` wire text.
    @param s Class schema.
    @param form_str Input query/form string.
    @return [Ok instance] or [Error e]. *)
val of_form_urlencoded : 'cls schema -> string -> ('cls, Error.t) result

(** Emits a Draft 2020-12 / OpenAPI 3.2 JSON Schema for [s].
    @param s Class schema.
    @return Draft 2020-12 JSON Schema AST. *)
val to_json_schema : 'cls schema -> Json_value.t
