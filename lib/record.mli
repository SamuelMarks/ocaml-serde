(** Zero-PPX, GADT-typed bidirectional OCaml record and tagged-union serde across C DOM, JSON, form-urlencoded, RFC 7396/6902 patch, and Draft 2020-12 JSON Schema. *)

(** Sealed bidirectional schema for an OCaml record, union, or recursive algebraic type ['r]. *)
type 'r schema

(** Applicative + getter field-pipeline builder constructing a ['r schema] via curried constructor ['ctor]. *)
type ('r, 'ctor) builder

(** Element codec witness for homogeneous arrays, lists, and string-keyed maps. *)
type 'a elem_codec

(** Combinators constructing {!elem_codec} witnesses for collection and map fields. *)
module Elem : sig
  (** Lifts a {!Scalar.t} witness into a collection/map element codec.
      @param witness Scalar witness.
      @return Element codec for ['a]. *)
  val scalar : 'a Scalar.t -> 'a elem_codec

  (** Lifts a nested {!type-schema} into a collection/map element codec.
      @param sub Nested record or union schema.
      @return Element codec for ['a]. *)
  val schema : 'a schema -> 'a elem_codec

  (** Element codec preserving arbitrary {!Json_value.t} values verbatim. *)
  val raw_json : Json_value.t elem_codec
end

(** Starts an applicative record schema builder for type ['r].
    @param attr Optional container-wide `@serde` attributes (defaults to {!Field_attr.default_container}).
    @param doc Optional schema-level documentation emitted as JSON Schema [description].
    @param name Logical record/table type name.
    @param ctor Curried constructor function receiving decoded fields in declaration order.
    @return Unsealed builder of type [('r, 'ctor) builder]. *)
val object_ :
  ?attr:Field_attr.container ->
  ?doc:string ->
  string ->
  'ctor ->
  ('r, 'ctor) builder

(** Appends a required scalar field to a record builder.
    @param attr Optional `@serde` field and validation attributes.
    @param name Source OCaml field name.
    @param witness Scalar witness for field type ['a].
    @param get Field projection function extracting ['a] from ['r].
    @param b Upstream record builder expecting ['a -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
val field :
  ?attr:'a Field_attr.t ->
  string ->
  'a Scalar.t ->
  ('r -> 'a) ->
  ('r, 'a -> 'rest) builder ->
  ('r, 'rest) builder

(** Appends an optional/nullable scalar field (`'a option`) to a record builder.
    @param emit_null Emit explicit JSON [null] when [None] instead of omitting property (defaults to [false]).
    @param attr Optional `@serde` field and validation attributes.
    @param name Source OCaml field name.
    @param witness Underlying scalar witness for ['a].
    @param get Field projection function extracting ['a option] from ['r].
    @param b Upstream record builder expecting ['a option -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
val field_opt :
  ?emit_null:bool ->
  ?attr:'a option Field_attr.t ->
  string ->
  'a Scalar.t ->
  ('r -> 'a option) ->
  ('r, 'a option -> 'rest) builder ->
  ('r, 'rest) builder

(** Appends a scalar field that falls back to [default] when omitted or [null] on decode.
    @param omit_default Omit property during serialization when equal to [default] (defaults to [false]).
    @param attr Optional `@serde` field and validation attributes.
    @param default Fallback value used when omitted, [null], or [skip_deserializing].
    @param name Source OCaml field name.
    @param witness Scalar witness for ['a].
    @param get Field projection function extracting ['a] from ['r].
    @param b Upstream record builder expecting ['a -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
val field_default :
  ?omit_default:bool ->
  ?attr:'a Field_attr.t ->
  default:'a ->
  string ->
  'a Scalar.t ->
  ('r -> 'a) ->
  ('r, 'a -> 'rest) builder ->
  ('r, 'rest) builder

(** Appends a required nested record/union field to a record builder.
    @param default Optional fallback value used when [skip_deserializing = true].
    @param attr Optional `@serde` field attributes.
    @param name Source OCaml field name.
    @param sub Nested record or union schema.
    @param get Field projection function extracting ['sub] from ['r].
    @param b Upstream record builder expecting ['sub -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
val field_nested :
  ?default:'sub ->
  ?attr:'sub Field_attr.t ->
  string ->
  'sub schema ->
  ('r -> 'sub) ->
  ('r, 'sub -> 'rest) builder ->
  ('r, 'rest) builder

(** Appends an optional/nullable nested record/union field (`'sub option`) to a record builder.
    @param emit_null Emit explicit JSON [null] when [None] (defaults to [false]).
    @param attr Optional `@serde` field attributes.
    @param name Source OCaml field name.
    @param sub Nested record or union schema.
    @param get Field projection function extracting ['sub option] from ['r].
    @param b Upstream record builder expecting ['sub option -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
val field_nested_opt :
  ?emit_null:bool ->
  ?attr:'sub option Field_attr.t ->
  string ->
  'sub schema ->
  ('r -> 'sub option) ->
  ('r, 'sub option -> 'rest) builder ->
  ('r, 'rest) builder

(** Appends an ['a array] collection field to a record builder.
    @param default Optional fallback array when omitted (if set, field becomes optional on wire).
    @param attr Optional `@serde` field and `min_len`/`max_len`/`unique_items` attributes.
    @param name Source OCaml field name.
    @param elem Element codec witness.
    @param get Field projection function extracting ['a array] from ['r].
    @param b Upstream record builder expecting ['a array -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
val field_array :
  ?default:'a array ->
  ?attr:'a array Field_attr.t ->
  string ->
  'a elem_codec ->
  ('r -> 'a array) ->
  ('r, 'a array -> 'rest) builder ->
  ('r, 'rest) builder

(** Appends an ['a list] collection field to a record builder.
    @param default Optional fallback list when omitted (if set, field becomes optional on wire).
    @param attr Optional `@serde` field and `min_len`/`max_len`/`unique_items` attributes.
    @param name Source OCaml field name.
    @param elem Element codec witness.
    @param get Field projection function extracting ['a list] from ['r].
    @param b Upstream record builder expecting ['a list -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
val field_list :
  ?default:'a list ->
  ?attr:'a list Field_attr.t ->
  string ->
  'a elem_codec ->
  ('r -> 'a list) ->
  ('r, 'a list -> 'rest) builder ->
  ('r, 'rest) builder

(** Appends a JSON object map field (`(string * 'v) list`) to a record builder.
    @param default Optional fallback association list when omitted.
    @param attr Optional `@serde` field and `min_len`/`max_len` attributes.
    @param name Source OCaml field name.
    @param elem Map value codec witness.
    @param get Field projection function extracting [(string * 'v) list] from ['r].
    @param b Upstream record builder expecting [(string * 'v) list -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
val field_map :
  ?default:(string * 'v) list ->
  ?attr:(string * 'v) list Field_attr.t ->
  string ->
  'v elem_codec ->
  ('r -> (string * 'v) list) ->
  ('r, (string * 'v) list -> 'rest) builder ->
  ('r, 'rest) builder

(** Inlines (`@serde(flatten)`) all properties of nested object schema [sub] directly into the enclosing JSON object.
    @param attr Optional `@serde` field attributes.
    @param sub Flattened sub-record schema.
    @param get Projection function extracting ['sub] from ['r].
    @param b Upstream record builder expecting ['sub -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
val field_flatten :
  ?attr:'sub Field_attr.t ->
  'sub schema ->
  ('r -> 'sub) ->
  ('r, 'sub -> 'rest) builder ->
  ('r, 'rest) builder

(** Appends an untyped pass-through {!Json_value.t} field to a record builder.
    @param default Optional fallback JSON value when omitted.
    @param attr Optional `@serde` field attributes.
    @param name Source OCaml field name.
    @param get Projection function extracting {!Json_value.t} from ['r].
    @param b Upstream record builder expecting [Json_value.t -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
val field_raw_json :
  ?default:Json_value.t ->
  ?attr:Json_value.t Field_attr.t ->
  string ->
  ('r -> Json_value.t) ->
  ('r, Json_value.t -> 'rest) builder ->
  ('r, 'rest) builder

(** Finalizes a fully saturated [('r, 'r) builder] into a reusable {!type-schema}.
    @param b Saturated record builder.
    @return Sealed {!type-schema}. *)
val seal : ('r, 'r) builder -> 'r schema

(** Tagged and untagged algebraic sum-type (`variant`) schemas. *)
module Union : sig
  (** Wire tagging representation convention for algebraic sum types. *)
  type tagging =
    | External  (** Externally tagged ([{"Variant": payload}] or ["UnitVariant"]). *)
    | Internal of {
        tag : string;  (** Discriminator property injected into record payload object. *)
      }  (** Internally tagged ([{"type": "Variant", ...fields}]). *)
    | Adjacent of {
        tag : string;  (** Discriminator property key. *)
        content : string;  (** Payload property key for non-unit cases. *)
      }  (** Adjacently tagged ([{"tag": "Variant", "content": payload}]). *)
    | Untagged  (** Untagged ([oneOf]): attempts each variant decoder in declaration order. *)

  (** Single variant constructor branch inside a {!Union.make} schema. *)
  type 'u case

  (** Declares a payload-less constant constructor case.
      @param wire_name Optional explicit wire tag override.
      @param aliases Optional extra wire tags accepted on decode.
      @param name Source constructor identifier.
      @param inject Constant OCaml variant value.
      @param match_ Predicate returning [true] when a ['u] value matches this case.
      @return Variant {!case} descriptor. *)
  val case_unit :
    ?wire_name:string ->
    ?aliases:string list ->
    string ->
    inject:'u ->
    match_:('u -> bool) ->
    'u case

  (** Declares a single-scalar payload constructor case.
      @param wire_name Optional explicit wire tag override.
      @param aliases Optional extra wire tags accepted on decode.
      @param name Source constructor identifier.
      @param witness Payload scalar witness.
      @param inject Constructor injecting ['a] into ['u].
      @param project Partial projector returning [Some a] when ['u] matches this case.
      @return Variant {!case} descriptor. *)
  val case_scalar :
    ?wire_name:string ->
    ?aliases:string list ->
    string ->
    'a Scalar.t ->
    inject:('a -> 'u) ->
    project:('u -> 'a option) ->
    'u case

  (** Declares a nested-record/schema payload constructor case.
      @param wire_name Optional explicit wire tag override.
      @param aliases Optional extra wire tags accepted on decode.
      @param name Source constructor identifier.
      @param sub Payload record/nested schema.
      @param inject Constructor injecting ['sub] into ['u].
      @param project Partial projector returning [Some s] when ['u] matches this case.
      @return Variant {!case} descriptor. *)
  val case_record :
    ?wire_name:string ->
    ?aliases:string list ->
    string ->
    'sub schema ->
    inject:('sub -> 'u) ->
    project:('u -> 'sub option) ->
    'u case

  (** Compiles an algebraic sum-type schema over [cases].
      @param doc Optional schema description.
      @param tagging Wire tagging layout (defaults to {!External}).
      @param rename_all Case rule applied to constructor names (defaults to {!Case_rule.None_}).
      @param name Logical union type name.
      @param cases Non-empty list of variant {!case} descriptors.
      @return Sealed ['u schema]. *)
  val make :
    ?doc:string ->
    ?tagging:tagging ->
    ?rename_all:Case_rule.t ->
    name:string ->
    'u case list ->
    'u schema
end

(** Constructs a recursive schema via lazy fixed-point tying (`$defs`/`$ref`-aware in JSON Schema).
    @param f Recursive schema combinator receiving its own knot-tied schema handle.
    @return Recursive ['a schema]. *)
val fix : ('a schema -> 'a schema) -> 'a schema

(** Returns the logical type/table name of [schema].
    @param s Record or union schema.
    @return Schema name string. *)
val schema_name : 'r schema -> string

(** Validates structural well-formedness of [s] (non-empty names, non-duplicate wire keys, valid union layout).
    @param s Schema to audit.
    @return [Ok ()] or [Error Invalid_argument] / [Error Duplicate_key]. *)
val validate_schema : 'r schema -> (unit, Error.t) result

(** Tests structural equality of two ['r] values according to [s].
    @param s Record or union schema.
    @param a First value.
    @param b Second value.
    @return [true] when all fields/cases compare equal. *)
val equal : 'r schema -> 'r -> 'r -> bool

(** Validates all field and nested constraints (`min`, `max`, `min_len`, `max_len`, `unique_items`) on [v].
    @param s Record or union schema.
    @param v Value to validate.
    @return [Ok ()] or [Error Constraint_violation]. *)
val validate : 'r schema -> 'r -> (unit, Error.t) result

(** Serializes [v] directly into an owned mutable C {!Dom.t} node without intermediate {!Json_value.t} allocation.
    @param s Record or union schema.
    @param v Value to encode.
    @return [Ok dom_node] or [Error e]. *)
val to_dom : 'r schema -> 'r -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Deserializes and validates a ['r] value directly from a live C {!Dom.t} node.
    @param s Record or union schema.
    @param dom Source DOM node.
    @return [Ok record] or structured [Error e] with field path breadcrumbs. *)
val of_dom : 'r schema -> ('own, 'perm) Dom.t -> ('r, Error.t) result

(** Serializes [v] into a pure {!Json_value.t} AST.
    @param s Record or union schema.
    @param v Value to encode.
    @return [Ok json_val] or [Error e]. *)
val to_json_value : 'r schema -> 'r -> (Json_value.t, Error.t) result

(** Deserializes and validates a ['r] value from a pure {!Json_value.t} AST.
    @param s Record or union schema.
    @param jv Source JSON value.
    @return [Ok record] or structured [Error e]. *)
val of_json_value : 'r schema -> Json_value.t -> ('r, Error.t) result

(** Serializes [v] to a UTF-8 JSON string (compact, pretty, or RFC 8785 JCS canonical).
    @param pretty Pretty-print with indentation when [true] (defaults to [false]).
    @param canonical Emit RFC 8785 JCS canonical JSON when [true] (defaults to [false]).
    @param s Record or union schema.
    @param v Value to serialize.
    @return [Ok json_str] or [Error e]. *)
val to_json_string :
  ?pretty:bool -> ?canonical:bool -> 'r schema -> 'r -> (string, Error.t) result

(** Parses and deserializes a UTF-8 JSON / JSONC string into ['r].
    @param options Optional parser profile (defaults to {!Parse_options.strict}).
    @param s Record or union schema.
    @param json_str Input JSON text.
    @return [Ok record] or structured [Error e]. *)
val of_json_string :
  ?options:Parse_options.t -> 'r schema -> string -> ('r, Error.t) result

(** Computes an RFC 7396 JSON Merge Patch string transforming [src] into [dst].
    @param s Record or union schema.
    @param src Baseline value.
    @param dst Target value.
    @return [Ok merge_patch_json] or [Error e]. *)
val diff_merge_patch :
  'r schema -> src:'r -> dst:'r -> (string, Error.t) result

(** Applies an RFC 7396 JSON Merge Patch string onto [v] and decodes the updated ['r].
    @param s Record or union schema.
    @param v Baseline value.
    @param patch_json RFC 7396 Merge Patch JSON text.
    @return [Ok updated_record] or [Error e]. *)
val apply_merge_patch :
  'r schema -> 'r -> string -> ('r, Error.t) result

(** Applies an RFC 6902 JSON Patch operation list onto [v] and decodes the updated ['r].
    @param s Record or union schema.
    @param v Baseline value.
    @param ops Ordered list of RFC 6902 patch operations.
    @return [Ok updated_record] or [Error Patch_test_failed] / [Error e]. *)
val apply_json_patch :
  'r schema -> 'r -> Patch.op list -> ('r, Error.t) result

(** Percent-encodes [s] for `application/x-www-form-urlencoded` keys and values.
    @param s Raw UTF-8 string.
    @return URL-encoded ASCII string. *)
val url_encode : string -> string

(** Decodes an `application/x-www-form-urlencoded` component (`+` -> space, `%XX` -> byte).
    @param s URL-encoded component string.
    @return [Ok decoded] or [Error Parse]. *)
val url_decode : string -> (string, Error.t) result

(** Serializes an object record [v] to `application/x-www-form-urlencoded` wire text.
    @param s Object record schema.
    @param v Record value to encode.
    @return [Ok form_str] or [Error e]. *)
val to_form_urlencoded : 'r schema -> 'r -> (string, Error.t) result

(** Deserializes and validates an object record from `application/x-www-form-urlencoded` wire text.
    @param s Object record schema.
    @param form_str URL-encoded query/form string (optional leading ['?']).
    @return [Ok record] or [Error e]. *)
val of_form_urlencoded : 'r schema -> string -> ('r, Error.t) result

(** Emits a canonical Draft 2020-12 / OpenAPI 3.2 JSON Schema AST for [s] (with `$defs` for recursive schemas).
    @param s Record or union schema.
    @return Draft 2020-12 JSON Schema {!Json_value.t}. *)
val to_json_schema : 'r schema -> Json_value.t

(** Input specification for {!Make}. *)
module type SCHEMA = sig
  (** Target OCaml record or variant type. *)
  type t

  (** Sealed schema describing {!t}. *)
  val schema : t schema
end

(** Output signature produced by {!Make}. *)
module type S = sig
  (** Target OCaml record or variant type. *)
  type t

  (** Underlying schema value. *)
  val schema : t schema

  (** Tests equality of two {!t} values.
      @param a First value.
      @param b Second value.
      @return [true] when equal. *)
  val equal : t -> t -> bool

  (** Validates field constraints on [v].
      @param v Value to validate.
      @return [Ok ()] or [Error Constraint_violation]. *)
  val validate : t -> (unit, Error.t) result

  (** Encodes [v] into an owned mutable C {!Dom.t}.
      @param v Value to encode.
      @return [Ok dom_node] or [Error e]. *)
  val to_dom : t -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

  (** Decodes {!t} from a live C {!Dom.t}.
      @param dom Source DOM node.
      @return [Ok v] or [Error e]. *)
  val of_dom : ('own, 'perm) Dom.t -> (t, Error.t) result

  (** Encodes [v] into {!Json_value.t}.
      @param v Value to encode.
      @return [Ok jv] or [Error e]. *)
  val to_json_value : t -> (Json_value.t, Error.t) result

  (** Decodes {!t} from {!Json_value.t}.
      @param jv Source JSON value.
      @return [Ok v] or [Error e]. *)
  val of_json_value : Json_value.t -> (t, Error.t) result

  (** Serializes [v] to a UTF-8 JSON string.
      @param pretty Pretty-print when [true].
      @param canonical RFC 8785 JCS canonical when [true].
      @param v Value to serialize.
      @return [Ok json_str] or [Error e]. *)
  val to_json_string :
    ?pretty:bool -> ?canonical:bool -> t -> (string, Error.t) result

  (** Parses a UTF-8 JSON string into {!t}.
      @param options Optional parser profile.
      @param s Input JSON text.
      @return [Ok v] or [Error e]. *)
  val of_json_string : ?options:Parse_options.t -> string -> (t, Error.t) result

  (** Computes an RFC 7396 Merge Patch transforming [src] into [dst].
      @param src Baseline value.
      @param dst Target value.
      @return [Ok patch_json] or [Error e]. *)
  val diff_merge_patch : src:t -> dst:t -> (string, Error.t) result

  (** Applies an RFC 7396 Merge Patch JSON string onto [v].
      @param v Baseline value.
      @param patch_json Merge patch JSON string.
      @return [Ok updated] or [Error e]. *)
  val apply_merge_patch : t -> string -> (t, Error.t) result

  (** Applies RFC 6902 JSON Patch operations onto [v].
      @param v Baseline value.
      @param ops RFC 6902 operations.
      @return [Ok updated] or [Error e]. *)
  val apply_json_patch : t -> Patch.op list -> (t, Error.t) result

  (** Encodes [v] as `application/x-www-form-urlencoded`.
      @param v Value to encode.
      @return [Ok form_str] or [Error e]. *)
  val to_form_urlencoded : t -> (string, Error.t) result

  (** Decodes {!t} from `application/x-www-form-urlencoded`.
      @param form_str Input query/form string.
      @return [Ok v] or [Error e]. *)
  val of_form_urlencoded : string -> (t, Error.t) result

  (** Returns the Draft 2020-12 JSON Schema for {!t}.
      @param () Unit argument.
      @return JSON Schema AST. *)
  val json_schema : unit -> Json_value.t
end

(** Generates a complete typed serde module from a {!SCHEMA} specification.
    @param Spec Record or union schema module.
    @return Complete serde operations module {!S}. *)
module Make (Spec : SCHEMA) : S with type t = Spec.t

(** Internal structural reflection hooks shared with `Class_serde`, `C_struct`, and `Sql`. *)
module Internal : sig
  (** Logical SQL/DDL classification of a flattened or leaf record column. *)
  type sql_col_kind =
    | Col_bool  (** Boolean column. *)
    | Col_int32  (** 32-bit integer column. *)
    | Col_int64  (** 64-bit / platform integer column. *)
    | Col_uint64  (** Unsigned 64-bit integer column. *)
    | Col_int128  (** 128-bit integer column. *)
    | Col_float  (** Double-precision floating-point column. *)
    | Col_decimal  (** Fixed-point `DECIMAL(38, s)` column. *)
    | Col_text of {
        max_len : int option;  (** Optional `VARCHAR(n)` bound. *)
        enum_wires : string list option;  (** Optional `ENUM` / `CHECK` wire values. *)
      }  (** UTF-8 text or enum column. *)
    | Col_blob  (** Binary `BLOB` / `BYTEA` column. *)
    | Col_scalar_array of sql_col_kind  (** Homogeneous scalar array column. *)
    | Col_json  (** JSON / JSONB column (nested objects, maps, raw JSON). *)

  (** Reflected SQL/C column metadata extracted from a record schema. *)
  type col_desc = {
    col_ocaml_name : string;  (** Source OCaml field identifier. *)
    col_wire_name : string;  (** Canonical wire / SQL column name. *)
    col_aliases : string list;  (** Accepted column/wire aliases (including `de_name`). *)
    col_nullable : bool;  (** Whether SQL `NULL` is permitted. *)
    col_has_default : bool;  (** Whether field carries a default value. *)
    col_kind : sql_col_kind;  (** Logical SQL column type classification. *)
    col_doc : string option;  (** Optional documentation comment. *)
  }

  (** Extracts ordered SQL/C column descriptors from an object record schema (expanding flattened sub-records with `prefix__col` or inline).
      @param join_prefix Optional prefix prepended to nested record columns (`""` for top-level).
      @param s Object record schema.
      @return [Ok columns] or [Error Invalid_argument] if [s] is not an object schema. *)
  val extract_columns :
    ?join_prefix:string -> 'r schema -> (col_desc list, Error.t) result
end
