(** Unified closed algebraic error sum type across JSON, Struct/Class/Record, Enum, and SQL serde axes. *)

(** Closed status discriminator covering all four serde axes and FFI handle safety. *)
type code =
  | Memory  (** Out-of-memory allocation failure. *)
  | Invalid_argument  (** Invalid caller argument or configuration. *)
  | Io  (** Filesystem or stream input/output failure. *)
  | System  (** Underlying runtime or OS failure. *)
  | Not_found  (** Key, index, pointer, type, or variant not found. *)
  | Parse  (** Malformed JSON, form-urlencoded, or wire syntax. *)
  | Not_supported  (** Unsupported selector, dialect, or operation. *)
  | Type_mismatch  (** Runtime JSON, struct, or SQL cell type mismatch. *)
  | Missing_field  (** Required object key, field, or SQL column absent. *)
  | Unknown_field  (** Unrecognized wire field under [deny_unknown_fields]. *)
  | Unknown_variant  (** Unrecognized enum wire string or integer tag. *)
  | Skipped_variant  (** Attempted wire serde on a [@serde(skip)] variant. *)
  | Out_of_bounds  (** Array, slice, row, or column index out of bounds. *)
  | Numeric_overflow  (** Integer, 128-bit, float NaN/Inf, or decimal overflow. *)
  | Constraint_violation  (** Violated min/max, length, or uniqueness bound. *)
  | Duplicate_key  (** Duplicate JSON object key rejected in strict mode. *)
  | Max_depth  (** Container nesting exceeded configured [max_depth]. *)
  | Schema_validation  (** Failed Draft 2020-12 / OpenAPI 3.2 validation. *)
  | Patch_test_failed  (** RFC 6902 JSON Patch [test] assertion failed. *)
  | Sql_syntax  (** Malformed SQL DDL, literal, or PostgreSQL array wire text. *)
  | Sql_type_mismatch  (** SQL cell kind incompatible with target scalar/field. *)
  | Sql_expected_single_row  (** Expected 1 SQL row for [one] shape, got 0 or >1. *)
  | Sql_unexpected_null  (** Non-nullable target hydrated from SQL [NULL]. *)
  | Sql_empty_array_in_clause  (** Disallowed empty array in strict SQL context. *)
  | Closed_handle  (** Operation attempted on a closed or null FFI handle. *)
  | Invalidated_handle  (** Child DOM handle invalidated by parent mutation. *)
  | Borrowed_immutable  (** Mutation attempted on a read-only borrowed handle. *)
  | Buffer_too_small  (** Destination buffer capacity too small for payload. *)

(** Structured diagnostic record carrying error code, message, path, and optional source span. *)
type t = {
  code : code;  (** Closed error classification tag. *)
  message : string;  (** Human-readable diagnostic explanation. *)
  path : string list;  (** Outermost-first traversal path segments. *)
  column_or_field : string option;  (** Leaf SQL column or record field name if applicable. *)
  span : Span.t option;  (** Optional source file/line/column span. *)
}

(** Constructs a structured {!t} error value.
    @param path Optional traversal path segments (defaults to [[]]).
    @param column_or_field Optional leaf column or field name.
    @param span Optional source span.
    @param code Error classification tag.
    @param message Human-readable diagnostic string.
    @return Constructed {!t} record. *)
val make :
  ?path:string list ->
  ?column_or_field:string ->
  ?span:Span.t ->
  code ->
  string ->
  t

(** Translates an integer `ocaml_serde_error_t` C status code into a {!t}.
    @param span Optional source span to attach.
    @param detail Optional context detail suffix.
    @param c_code Integer status code returned by {!Raw_ffi}.
    @return Translated {!t} value. *)
val of_c_code : ?span:Span.t -> ?detail:string -> int -> t

(** Lifts a raw C FFI [('a, int) result] into [('a, t) result].
    @param span Optional source span to attach on failure.
    @param detail Optional context detail suffix on failure.
    @param res Raw FFI result.
    @return Equivalent [('a, t) result]. *)
val lift_ffi : ?span:Span.t -> ?detail:string -> ('a, int) result -> ('a, t) result

(** Prepends an enclosing object/record field segment onto [err.path].
    @param field Enclosing field or property name.
    @param err Inner error to enrich.
    @return Updated {!t} with [field] prepended to [path]. *)
val with_field : string -> t -> t

(** Prepends an enclosing array/row index segment onto [err.path].
    @param idx Zero-based element or row index.
    @param err Inner error to enrich.
    @return Updated {!t} with ["[idx]"] prepended to [path]. *)
val with_index : int -> t -> t

(** Attaches a SQL column name to [err.column_or_field] if not already set.
    @param col SQL column identifier.
    @param err Error to enrich.
    @return Updated {!t} record. *)
val with_column : string -> t -> t

(** Attaches a source {!Span.t} to [err] when [err.span] is [None].
    @param span Source coordinates.
    @param err Error to enrich.
    @return Updated {!t} record. *)
val with_span : Span.t -> t -> t

(** Formats traversal path segments as JSONPath-like ["$.a[0].b"].
    @param path Path segment list.
    @return Formatted path string (["$"] when empty). *)
val format_path : string list -> string

(** Tests equality of two {!type-code} variants.
    @param a First error code.
    @param b Second error code.
    @return [true] when identical. *)
val code_equal : code -> code -> bool

(** Returns the canonical snake_case identifier of an error {!type-code}.
    @param c Error code variant.
    @return Static snake_case name string. *)
val code_to_string : code -> string

(** Formats a complete diagnostic string including code, path, column, span, and message.
    @param err Error value to format.
    @return Human-readable diagnostic string. *)
val to_string : t -> string

(** Pretty-prints a {!t} onto a [Format.formatter].
    @param fmt Destination formatter.
    @param err Error value to print.
    @return [()]. *)
val pp : Format.formatter -> t -> unit

(** Tests structural equality of two {!t} values.
    @param a First error.
    @param b Second error.
    @return [true] if all fields match. *)
val equal : t -> t -> bool

(** Checks whether [err.code] is [Not_found] or [Missing_field].
    @param err Error value to inspect.
    @return [true] for lookup-absence errors. *)
val is_not_found : t -> bool

(** Checks whether [err.code] is a schema, constraint, or type validation failure.
    @param err Error value to inspect.
    @return [true] for validation/constraint/type errors. *)
val is_validation_error : t -> bool
