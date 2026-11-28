(** Strongly-typed bidirectional `Enum <-> String` (and C int, JSON, SQL) serde backed by `cdd_enum_info`. *)

(** Descriptor for a single variant in an OCaml algebraic or polymorphic enum type ['e]. *)
type 'e variant

(** Open-enum unknown-wire fallback specification (`@serde(other)`). *)
type 'e fallback_spec

(** Sealed, bijective, alias-aware enum codec backed by C89 `ocaml_serde_enum_meta_t`. *)
type 'e t

(** Declares a single enum variant mapping between OCaml value [v] and its wire/integer representation.
    @param wire_name Optional explicit wire string override (bypasses [rename_all]).
    @param value Optional explicit C integer tag (defaults to sequential index).
    @param aliases Optional list of extra wire strings accepted during deserialization.
    @param skip When [true], rejects wire serde with {!Error.Skipped_variant} (defaults to [false]).
    @param ident Source OCaml constructor identifier (e.g. ["InProgress"]).
    @param v Corresponding OCaml variant value.
    @param () Trailing unit argument.
    @return Variant descriptor for {!make}. *)
val variant :
  ?wire_name:string ->
  ?value:int ->
  ?aliases:string list ->
  ?skip:bool ->
  string ->
  'e ->
  unit ->
  'e variant

(** Constructs an open-enum `@serde(other)` fallback specification for forward-compatible wire strings.
    @param to_other Constructs an OCaml fallback variant from an unrecognized wire string.
    @param of_other Extracts [Some raw_wire] when an OCaml value is the fallback constructor, else [None].
    @return Fallback specification for {!make}. *)
val fallback :
  to_other:(string -> 'e) ->
  of_other:('e -> string option) ->
  'e fallback_spec

(** Compiles and seals a bidirectional enum codec backed by C89 `cdd_enum_info`.
    @param name Non-empty enum type name.
    @param rename_all Container-wide case transformation rule (defaults to {!Case_rule.None_}).
    @param case_insensitive Enable ASCII case-insensitive wire matching on decode (defaults to [false]).
    @param other Optional `@serde(other)` open-enum fallback specification.
    @param register_c Register in global `cdd_reflect` C registry when [true] (defaults to [false]).
    @param equal Equality predicate over ['e] values.
    @param variants Non-empty list of {!type-variant} descriptors.
    @return [Ok enum_codec] or [Error Invalid_argument] / [Error Duplicate_key]. *)
val make :
  name:string ->
  ?rename_all:Case_rule.t ->
  ?case_insensitive:bool ->
  ?other:'e fallback_spec ->
  ?register_c:bool ->
  equal:('e -> 'e -> bool) ->
  'e variant list ->
  ('e t, Error.t) result

(** Wraps an existing C `const struct cdd_enum_info *` pointer (or registered C enum name when [0n])
    as an [int32 t] enum codec.
    @param case_insensitive Enable ASCII case-insensitive wire matching (defaults to [false]).
    @param lookup_name Registered C enum name when [ptr = 0n] (defaults to [""]).
    @param ptr Raw `struct cdd_enum_info *` address or [0n].
    @return [Ok int32_enum_codec] or [Error Not_found] / [Error Invalid_argument]. *)
val of_c_enum_meta :
  ?case_insensitive:bool ->
  ?lookup_name:string ->
  nativeint ->
  (int32 t, Error.t) result

(** Explicitly releases the underlying C `ocaml_serde_enum_meta_t` handle.
    @param codec Enum codec handle.
    @return [Ok ()] or [Error e]. *)
val close : 'e t -> (unit, Error.t) result

(** Checks whether [codec] still wraps an open C handle.
    @param codec Enum codec handle.
    @return [true] when live, [false] after {!close}. *)
val is_valid : 'e t -> bool

(** Returns the declared enum type name.
    @param codec Enum codec handle.
    @return Enum name string. *)
val name : 'e t -> string

(** Returns the ordered list of non-skipped canonical wire strings for [codec].
    @param codec Enum codec handle.
    @return Canonical wire string list. *)
val wire_names : 'e t -> string list

(** Serializes an enum value [v] to its canonical wire string (`Enum -> String`).
    @param codec Enum codec handle.
    @param v Enum value to encode.
    @return [Ok wire_str], [Error Skipped_variant], or [Error Unknown_variant]. *)
val to_string : 'e t -> 'e -> (string, Error.t) result

(** Deserializes a wire string [s] into an enum value (`String -> Enum`), matching canonical wire names,
    aliases, optional [case_insensitive] folding, and `@serde(other)` fallback.
    @param codec Enum codec handle.
    @param s Input wire string.
    @return [Ok v], [Error Skipped_variant], or [Error Unknown_variant] listing valid wire names. *)
val of_string : 'e t -> string -> ('e, Error.t) result

(** Resolves an enum value [v] to its C integer enumerator tag (`Enum -> Int`).
    @param codec Enum codec handle.
    @param v Enum value.
    @return [Ok int_tag] or [Error Unknown_variant]. *)
val to_int : 'e t -> 'e -> (int, Error.t) result

(** Resolves a C integer enumerator tag [tag] into its OCaml enum value (`Int -> Enum`).
    @param codec Enum codec handle.
    @param tag C integer tag.
    @return [Ok v] or [Error Unknown_variant]. *)
val of_int : 'e t -> int -> ('e, Error.t) result

(** Encodes an enum value [v] into a {!Json_value.t} string (or integer when [as_int = true]).
    @param as_int Emit integer tag instead of wire string when [true] (defaults to [false]).
    @param codec Enum codec handle.
    @param v Enum value.
    @return [Ok json_val] or [Error Skipped_variant] / [Error Unknown_variant]. *)
val to_json_value :
  ?as_int:bool -> 'e t -> 'e -> (Json_value.t, Error.t) result

(** Decodes an enum value from a {!Json_value.t} string (or integer when [allow_int = true]).
    @param allow_int Accept JSON integer tags in addition to strings when [true] (defaults to [false]).
    @param codec Enum codec handle.
    @param jv JSON value.
    @return [Ok v] or [Error Type_mismatch] / [Error Unknown_variant]. *)
val of_json_value :
  ?allow_int:bool -> 'e t -> Json_value.t -> ('e, Error.t) result

(** Encodes an enum value [v] directly into an owned mutable C {!Dom.t} node.
    @param as_int Emit integer tag instead of wire string when [true] (defaults to [false]).
    @param codec Enum codec handle.
    @param v Enum value.
    @return [Ok dom_node] or [Error e]. *)
val to_dom :
  ?as_int:bool ->
  'e t ->
  'e ->
  ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Decodes an enum value directly from a live C {!Dom.t} node.
    @param allow_int Accept JSON integer tags in addition to strings when [true] (defaults to [false]).
    @param codec Enum codec handle.
    @param dom JSON DOM node.
    @return [Ok v] or [Error Type_mismatch] / [Error Unknown_variant]. *)
val of_dom :
  ?allow_int:bool -> 'e t -> ('own, 'perm) Dom.t -> ('e, Error.t) result

(** Serializes an enum value [v] to a UTF-8 JSON literal string.
    @param as_int Emit JSON integer literal when [true] (defaults to [false]).
    @param codec Enum codec handle.
    @param v Enum value.
    @return [Ok json_str] or [Error e]. *)
val to_json_string : ?as_int:bool -> 'e t -> 'e -> (string, Error.t) result

(** Parses a UTF-8 JSON literal string into an enum value.
    @param allow_int Accept JSON integer literals when [true] (defaults to [false]).
    @param options Optional JSON parser profile.
    @param codec Enum codec handle.
    @param json_str JSON literal string.
    @return [Ok v] or [Error Parse] / [Error Unknown_variant]. *)
val of_json_string :
  ?allow_int:bool ->
  ?options:Parse_options.t ->
  'e t ->
  string ->
  ('e, Error.t) result

(** Emits a Draft 2020-12 JSON Schema for [codec] with [type = "string"] and [enum] wire array.
    @param codec Enum codec handle.
    @return JSON Schema AST. *)
val to_json_schema : 'e t -> Json_value.t

(** Emits a SQL `CHECK` predicate (`<column> IN ('w1', 'w2', ...)`) for [codec].
    @param column Unquoted or quoted SQL column expression.
    @param codec Enum codec handle.
    @return [Ok check_sql] or [Error Invalid_argument] if no wire names exist. *)
val to_sql_check_expr : column:string -> 'e t -> (string, Error.t) result

(** Emits a PostgreSQL `CREATE TYPE <type_name> AS ENUM ('w1', ...);` DDL statement.
    @param type_name Optional PostgreSQL enum type identifier (defaults to [name codec]).
    @param codec Enum codec handle.
    @return [Ok ddl_sql] or [Error Invalid_argument]. *)
val to_postgres_create_enum_sql :
  ?type_name:string -> 'e t -> (string, Error.t) result

(** Internal FFI accessors for sibling `Ocaml_serde` reflection and SQL modules. *)
module Internal : sig
  (** Exposes the underlying sealed {!Raw_ffi.ocaml_serde_enum_meta} handle.
      @param codec Enum codec handle.
      @return Raw FFI enum metadata handle. *)
  val raw_meta : 'e t -> Raw_ffi.ocaml_serde_enum_meta

  (** Tests equality of two ['e] values using [codec]'s equality predicate.
      @param codec Enum codec handle.
      @param a First value.
      @param b Second value.
      @return [true] when equal. *)
  val equal_val : 'e t -> 'e -> 'e -> bool
end
