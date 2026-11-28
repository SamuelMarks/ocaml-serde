(** Reflected ISO C89 `struct` (`cdd_type_info`) bidirectional JSON, DOM, form-urlencoded, CLI, patch, and zero-JSON-text OCaml Record/Class bridge. *)

(** Phantom-typed reflected C89 struct schema wrapping C `ocaml_serde_type_meta_t`. *)
type !'s schema

(** Phantom-typed live reflected C89 struct instance wrapping C `ocaml_serde_c_inst_t`. *)
type !'s inst

(** Logical C89 struct member kind for dynamic `cdd_type_info` layout. *)
type field_kind =
  | Integer  (** 64-bit / explicit-width signed or unsigned integer field. *)
  | Number  (** IEEE-754 `double` / `float` field. *)
  | Boolean  (** C `int` boolean (`0` or `1`) field. *)
  | String  (** Heap-allocated NUL-terminated `char *` string field. *)
  | Enum_field of string  (** Integer-backed C enum field referencing registered enum name. *)
  | Object_field of string  (** Nested reflected C struct field referencing registered struct name. *)
  | Array_field of {
      elem_kind : field_kind;  (** Element field kind (`Integer`, `Number`, `Boolean`, `String`, or `Object_field`). *)
      ref_name : string;  (** Referenced struct/enum name for `Object_field`/`Enum_field` elements (`""` for scalars). *)
    }  (** Dynamic pointer+count array field. *)

(** Declarative descriptor for a single reflected C89 struct member. *)
type field_def

(** Declares a reflected C89 struct member for {!define}.
    @param wire_name Optional explicit serialized wire key override.
    @param de_wire_name Optional explicit deserialization wire key override.
    @param default_literal Optional C/JSON default literal string.
    @param required Require field on wire deserialization (defaults to [true]).
    @param nullable Permit JSON [null] on pointer/string fields (defaults to [false]).
    @param explicit_offset Optional manual byte offset (used when `struct_size > 0`).
    @param explicit_size Optional manual byte width (`0` selects canonical C width).
    @param array_len_offset Companion `size_t` length offset when using manual layout.
    @param attr Optional `@serde` aliases, skip flags, flatten, and numeric/length constraints.
    @param name C struct member identifier.
    @param kind Logical C89 field kind.
    @return Field descriptor for {!define}. *)
val field_def :
  ?wire_name:string ->
  ?de_wire_name:string ->
  ?default_literal:string ->
  ?required:bool ->
  ?nullable:bool ->
  ?explicit_offset:int ->
  ?explicit_size:int ->
  ?array_len_offset:int ->
  ?attr:unit Field_attr.t ->
  string ->
  field_kind ->
  field_def

(** Defines and seals a reflected C89 `cdd_type_info` schema (auto-computing aligned C offsets when [struct_size = 0]).
    @param struct_size Explicit `sizeof(struct S)` or [0] for automatic layout (defaults to [0]).
    @param is_union Non-zero union semantics when [true] (defaults to [false]).
    @param tag_offset Byte offset of union discriminator when [is_union = true] (defaults to [0]).
    @param register_c Register globally in `cdd_reflect` C registry when [true] (defaults to [false]).
    @param name Non-empty C struct tag name.
    @param fields Ordered list of {!type-field_def} member descriptors.
    @return [Ok c_schema] or [Error e]. *)
val define :
  ?struct_size:int ->
  ?is_union:bool ->
  ?tag_offset:int ->
  ?register_c:bool ->
  name:string ->
  field_def list ->
  ('s schema, Error.t) result

(** Imports a static C `const struct cdd_type_info *` pointer exported by a C library (such as `c-rest-framework` or `c-orm`).
    @param ptr Non-zero raw `struct cdd_type_info *` address.
    @return [Ok c_schema] or [Error Invalid_argument] / [Error Not_found]. *)
val of_c_type_info_ptr : nativeint -> ('s schema, Error.t) result

(** Looks up a globally registered `cdd_type_info` descriptor by C struct name.
    @param name Registered C struct name.
    @return [Ok c_schema] or [Error Not_found]. *)
val lookup_registered : string -> ('s schema, Error.t) result

(** Explicitly closes a reflected C struct schema handle.
    @param s C struct schema handle.
    @return [Ok ()] or [Error e]. *)
val close_schema : 's schema -> (unit, Error.t) result

(** Checks whether [s] still wraps an open C `type_meta` handle.
    @param s C struct schema handle.
    @return [true] when live, [false] after {!close_schema}. *)
val is_schema_valid : 's schema -> bool

(** Queries `(struct_name, byte_size, field_count)` of [s].
    @param s C struct schema handle.
    @return [Ok (name, sizeof_bytes, n_fields)] or [Error e]. *)
val info : 's schema -> (string * int * int, Error.t) result

(** Allocates a default-initialized C struct instance via `cdd_reflect_struct_default`.
    @param s C struct schema handle.
    @return [Ok inst] or [Error e]. *)
val default_inst : 's schema -> ('s inst, Error.t) result

(** Explicitly releases a C struct instance (running `cdd_reflect_struct_cleanup` when owned).
    @param inst C struct instance handle.
    @return [Ok ()] or [Error e]. *)
val close_inst : 's inst -> (unit, Error.t) result

(** Checks whether [inst] still wraps a live C struct handle.
    @param inst C struct instance handle.
    @return [true] when live, [false] after {!close_inst}. *)
val is_inst_valid : 's inst -> bool

(** Takes ownership of a raw heap-allocated C struct pointer (`uintptr_t`).
    @param s C struct schema describing [ptr].
    @param ptr Non-zero C struct memory address.
    @return [Ok inst] or [Error Invalid_argument]. *)
val take_ptr : 's schema -> nativeint -> ('s inst, Error.t) result

(** Borrows an external C struct pointer (`uintptr_t`) without taking ownership.
    @param writable Permit in-place field/patch mutation when [true] (defaults to [false]).
    @param s C struct schema describing [ptr].
    @param ptr Non-zero C struct memory address.
    @return [Ok borrowed_inst] or [Error Invalid_argument]. *)
val borrow_ptr :
  ?writable:bool -> 's schema -> nativeint -> ('s inst, Error.t) result

(** Queries the raw C memory address (`uintptr_t`) of [inst].
    @param inst Live C struct instance handle.
    @return [Ok raw_addr] or [Error Closed_handle]. *)
val as_ptr : 's inst -> (nativeint, Error.t) result

(** Deep-copies [inst] into a newly allocated owned C struct instance via `cdd_reflect_struct_deepcopy`.
    @param inst Source C struct instance.
    @return [Ok copy_inst] or [Error e]. *)
val deepcopy : 's inst -> ('s inst, Error.t) result

(** Tests structural equality of two C struct instances via `cdd_reflect_struct_eq`.
    @param a First C struct instance.
    @param b Second C struct instance.
    @return [Ok true] if equal, [Ok false] if distinct, or [Error e]. *)
val equals : 's inst -> 's inst -> (bool, Error.t) result

(** Validates all fields of [inst] against their `cdd_field_info` constraints via `cdd_reflect_validate`.
    @param inst C struct instance to validate.
    @return [Ok ()] or [Error Constraint_violation]. *)
val validate : 's inst -> (unit, Error.t) result

(** Reads a signed 64-bit integer (or widened integer/enum) at field name or nested path [path].
    @param inst C struct instance.
    @param path Field name, dot/bracket path, or RFC 6901 JSON Pointer.
    @return [Ok i64] or [Error Not_found] / [Error Type_mismatch]. *)
val get_int64 : 's inst -> string -> (int64, Error.t) result

(** Writes a signed 64-bit integer at field name or nested path [path] on mutable [inst].
    @param inst Mutable C struct instance.
    @param path Field name, dot/bracket path, or JSON Pointer.
    @param v Signed 64-bit value.
    @return [Ok ()] or [Error Borrowed_immutable] / [Error e]. *)
val set_int64 : 's inst -> string -> int64 -> (unit, Error.t) result

(** Reads an OCaml [int] at field name or nested path [path].
    @param inst C struct instance.
    @param path Field name or nested path.
    @return [Ok n] or [Error Numeric_overflow] / [Error e]. *)
val get_int : 's inst -> string -> (int, Error.t) result

(** Writes an OCaml [int] at field name or nested path [path] on mutable [inst].
    @param inst Mutable C struct instance.
    @param path Field name or nested path.
    @param n Signed integer value.
    @return [Ok ()] or [Error e]. *)
val set_int : 's inst -> string -> int -> (unit, Error.t) result

(** Reads a boolean at field name or nested path [path].
    @param inst C struct instance.
    @param path Field name or nested path.
    @return [Ok b] or [Error e]. *)
val get_bool : 's inst -> string -> (bool, Error.t) result

(** Writes a boolean at field name or nested path [path] on mutable [inst].
    @param inst Mutable C struct instance.
    @param path Field name or nested path.
    @param b Boolean value.
    @return [Ok ()] or [Error e]. *)
val set_bool : 's inst -> string -> bool -> (unit, Error.t) result

(** Reads an IEEE-754 `double` at field name or nested path [path].
    @param inst C struct instance.
    @param path Field name or nested path.
    @return [Ok f] or [Error e]. *)
val get_float : 's inst -> string -> (float, Error.t) result

(** Writes a finite IEEE-754 `double` at field name or nested path [path] on mutable [inst].
    @param inst Mutable C struct instance.
    @param path Field name or nested path.
    @param f Finite float value.
    @return [Ok ()] or [Error Numeric_overflow] / [Error e]. *)
val set_float : 's inst -> string -> float -> (unit, Error.t) result

(** Reads a nullable `char *` string field (`None` when C `NULL`) at [path].
    @param inst C struct instance.
    @param path Field name or nested path.
    @return [Ok (Some str)], [Ok None], or [Error e]. *)
val get_string_opt : 's inst -> string -> (string option, Error.t) result

(** Writes a nullable `char *` string field (`None` sets C `NULL`) at [path] on mutable [inst].
    @param inst Mutable C struct instance.
    @param path Field name or nested path.
    @param opt Optional string value.
    @return [Ok ()] or [Error e]. *)
val set_string_opt : 's inst -> string -> string option -> (unit, Error.t) result

(** Reads a non-null `char *` string field at [path] (failing with {!Error.Sql_unexpected_null} / {!Error.Missing_field} if `NULL`).
    @param inst C struct instance.
    @param path Field name or nested path.
    @return [Ok str] or [Error Missing_field] / [Error e]. *)
val get_string : 's inst -> string -> (string, Error.t) result

(** Writes a non-null `char *` string field at [path] on mutable [inst].
    @param inst Mutable C struct instance.
    @param path Field name or nested path.
    @param s String value.
    @return [Ok ()] or [Error e]. *)
val set_string : 's inst -> string -> string -> (unit, Error.t) result

(** Serializes [inst] directly into an owned C {!Dom.t} object via `cdd_reflect_to_json_object` (zero JSON text!).
    @param inst Live C struct instance.
    @return [Ok dom_node] or [Error e]. *)
val to_dom : 's inst -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Hydrates a newly allocated C struct instance directly from a C {!Dom.t} object via `cdd_reflect_from_json_object` (zero JSON text!).
    @param s C struct schema.
    @param dom Source JSON object DOM node.
    @return [Ok inst] or [Error e]. *)
val of_dom : 's schema -> ('own, 'perm) Dom.t -> ('s inst, Error.t) result

(** Serializes [inst] into a pure {!Json_value.t} AST.
    @param inst Live C struct instance.
    @return [Ok json_val] or [Error e]. *)
val to_json_value : 's inst -> (Json_value.t, Error.t) result

(** Hydrates a C struct instance from a pure {!Json_value.t} AST.
    @param s C struct schema.
    @param jv Source JSON value.
    @return [Ok inst] or [Error e]. *)
val of_json_value : 's schema -> Json_value.t -> ('s inst, Error.t) result

(** Serializes [inst] to a UTF-8 JSON string via `cdd_reflect_to_json` (or pretty/JCS via DOM).
    @param pretty Pretty-print when [true] (defaults to [false]).
    @param canonical Emit RFC 8785 JCS canonical JSON when [true] (defaults to [false]).
    @param inst Live C struct instance.
    @return [Ok json_str] or [Error e]. *)
val to_json_string :
  ?pretty:bool -> ?canonical:bool -> 's inst -> (string, Error.t) result

(** Deserializes a UTF-8 JSON string into a C struct instance via `cdd_reflect_from_json`.
    @param s C struct schema.
    @param json_str Input JSON text.
    @return [Ok inst] or [Error e]. *)
val of_json_string : 's schema -> string -> ('s inst, Error.t) result

(** Computes an RFC 7396 JSON Merge Patch string transforming [src] into [dst] via `cdd_reflect_merge_patch`.
    @param src Baseline C struct instance.
    @param dst Modified C struct instance.
    @return [Ok merge_patch_json] or [Error e]. *)
val merge_patch : src:'s inst -> dst:'s inst -> (string, Error.t) result

(** Applies an RFC 7396 JSON Merge Patch string onto mutable [inst] in place via `cdd_reflect_apply_merge_patch`.
    @param inst Mutable C struct instance.
    @param patch_json RFC 7396 Merge Patch JSON text.
    @return [Ok ()] or [Error e]. *)
val apply_merge_patch : 's inst -> string -> (unit, Error.t) result

(** Applies RFC 6902 JSON Patch operations onto mutable [inst] in place via `cdd_reflect_apply_json_patch`.
    @param inst Mutable C struct instance.
    @param ops Ordered list of RFC 6902 operations.
    @return [Ok ()] or [Error e]. *)
val apply_json_patch : 's inst -> Patch.op list -> (unit, Error.t) result

(** Serializes [inst] to `application/x-www-form-urlencoded` text via `cdd_reflect_to_form_urlencoded`.
    @param inst Live C struct instance.
    @return [Ok form_str] or [Error e]. *)
val to_form_urlencoded : 's inst -> (string, Error.t) result

(** Hydrates a C struct instance from `application/x-www-form-urlencoded` text via `cdd_reflect_from_form_urlencoded`.
    @param s C struct schema.
    @param form_str URL-encoded query/form string.
    @return [Ok inst] or [Error e]. *)
val of_form_urlencoded : 's schema -> string -> ('s inst, Error.t) result

(** Hydrates a C struct instance from CLI flag tokens (e.g. `["--port"; "8080"]`) via `cdd_reflect_from_cli`.
    @param s C struct schema.
    @param args CLI argument list (excluding `argv[0]`).
    @return [Ok inst] or [Error e]. *)
val of_cli_args : 's schema -> string list -> ('s inst, Error.t) result

(** Emits a Draft 2020-12 / OpenAPI 3.2 JSON Schema for [s] via `cdd_reflect_to_json_schema`.
    @param s C struct schema.
    @return [Ok schema_ast] or [Error e]. *)
val to_json_schema : 's schema -> (Json_value.t, Error.t) result

(** Bidirectional zero-JSON-text bridge between a reflected C89 struct ['s inst] and an OCaml type ['a]. *)
type ('s, 'a) bridge = {
  to_ocaml : 's inst -> ('a, Error.t) result;  (** Converts a live C struct instance directly into ['a] via C DOM. *)
  of_ocaml : 'a -> ('s inst, Error.t) result;  (** Allocates and populates a C struct instance directly from ['a] via C DOM. *)
}

(** Constructs a direct C-DOM-backed bridge between a C89 struct schema and an OCaml {!Record.type-schema}.
    @param c_schema Reflected C struct schema.
    @param rec_schema OCaml record schema.
    @return Bidirectional {!bridge} without intermediate JSON string serialization. *)
val bridge_record : 's schema -> 'r Record.schema -> ('s, 'r) bridge

(** Constructs a direct C-DOM-backed bridge between a C89 struct schema and an OCaml {!Class_serde.type-schema}.
    @param c_schema Reflected C struct schema.
    @param cls_schema OCaml class schema.
    @return Bidirectional {!bridge} without intermediate JSON string serialization. *)
val bridge_class : 's schema -> 'c Class_serde.schema -> ('s, 'c) bridge

(** Internal FFI handle accessors shared with `Sql` and `Sql_ddl`. *)
module Internal : sig
  (** Extracts the raw {!Raw_ffi.ocaml_serde_type_meta} handle from [s].
      @param s C struct schema.
      @return Raw FFI type metadata handle. *)
  val raw_meta : 's schema -> Raw_ffi.ocaml_serde_type_meta

  (** Wraps a sealed {!Raw_ffi.ocaml_serde_type_meta} handle into a phantom-typed {!type-schema}.
      @param raw Raw FFI type metadata handle.
      @return Wrapped {!type-schema}. *)
  val wrap_meta : Raw_ffi.ocaml_serde_type_meta -> 's schema

  (** Extracts the raw {!Raw_ffi.ocaml_serde_c_inst} handle from [inst].
      @param inst C struct instance.
      @return Raw FFI struct instance handle. *)
  val raw_inst : 's inst -> Raw_ffi.ocaml_serde_c_inst

  (** Wraps a raw {!Raw_ffi.ocaml_serde_c_inst} handle into a phantom-typed {!type-inst}.
      @param raw Raw FFI struct instance handle.
      @return Wrapped {!type-inst}. *)
  val wrap_inst : Raw_ffi.ocaml_serde_c_inst -> 's inst
end
