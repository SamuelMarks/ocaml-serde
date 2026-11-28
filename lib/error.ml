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

(** Maps each {!code} to a dense integer rank for total equality testing.
    @param c Error code variant.
    @return Unique integer rank. *)
let code_rank c =
  match c with
  | Memory -> 1
  | Invalid_argument -> 2
  | Io -> 3
  | System -> 4
  | Not_found -> 5
  | Parse -> 6
  | Not_supported -> 7
  | Type_mismatch -> 8
  | Missing_field -> 9
  | Unknown_field -> 10
  | Unknown_variant -> 11
  | Skipped_variant -> 12
  | Out_of_bounds -> 13
  | Numeric_overflow -> 14
  | Constraint_violation -> 15
  | Duplicate_key -> 16
  | Max_depth -> 17
  | Schema_validation -> 18
  | Patch_test_failed -> 19
  | Sql_syntax -> 20
  | Sql_type_mismatch -> 21
  | Sql_expected_single_row -> 22
  | Sql_unexpected_null -> 23
  | Sql_empty_array_in_clause -> 24
  | Closed_handle -> 25
  | Invalidated_handle -> 26
  | Borrowed_immutable -> 27
  | Buffer_too_small -> 28

(** Returns the canonical snake_case identifier of an error {!code}.
    @param c Error code variant.
    @return Static snake_case name string. *)
let code_to_string c =
  match c with
  | Memory -> "memory"
  | Invalid_argument -> "invalid_argument"
  | Io -> "io"
  | System -> "system"
  | Not_found -> "not_found"
  | Parse -> "parse"
  | Not_supported -> "not_supported"
  | Type_mismatch -> "type_mismatch"
  | Missing_field -> "missing_field"
  | Unknown_field -> "unknown_field"
  | Unknown_variant -> "unknown_variant"
  | Skipped_variant -> "skipped_variant"
  | Out_of_bounds -> "out_of_bounds"
  | Numeric_overflow -> "numeric_overflow"
  | Constraint_violation -> "constraint_violation"
  | Duplicate_key -> "duplicate_key"
  | Max_depth -> "max_depth"
  | Schema_validation -> "schema_validation"
  | Patch_test_failed -> "patch_test_failed"
  | Sql_syntax -> "sql_syntax"
  | Sql_type_mismatch -> "sql_type_mismatch"
  | Sql_expected_single_row -> "sql_expected_single_row"
  | Sql_unexpected_null -> "sql_unexpected_null"
  | Sql_empty_array_in_clause -> "sql_empty_array_in_clause"
  | Closed_handle -> "closed_handle"
  | Invalidated_handle -> "invalidated_handle"
  | Borrowed_immutable -> "borrowed_immutable"
  | Buffer_too_small -> "buffer_too_small"

(** Tests equality of two {!code} variants.
    @param a First error code.
    @param b Second error code.
    @return [true] when identical. *)
let code_equal a b = Int.equal (code_rank a) (code_rank b)

(** Constructs a structured {!t} error value.
    @param path Optional traversal path segments (defaults to [[]]).
    @param column_or_field Optional leaf column or field name.
    @param span Optional source span.
    @param code Error classification tag.
    @param message Human-readable diagnostic string.
    @return Constructed {!t} record. *)
let make ?(path = []) ?column_or_field ?span code message =
  { code; message; path; column_or_field; span }

(** Maps a C `ocaml_serde_error_t` integer to {!code}.
    @param c_code Integer C status code.
    @return Corresponding {!code} variant. *)
let code_of_c_int c_code =
  match c_code with
  | 1 -> Memory
  | 2 -> Invalid_argument
  | 3 -> Io
  | 4 -> System
  | 5 -> Not_found
  | 6 -> Parse
  | 7 -> Not_supported
  | 8 -> Type_mismatch
  | 9 -> Missing_field
  | 10 -> Unknown_field
  | 11 -> Unknown_variant
  | 12 -> Skipped_variant
  | 13 -> Out_of_bounds
  | 14 -> Numeric_overflow
  | 15 -> Constraint_violation
  | 16 -> Duplicate_key
  | 17 -> Max_depth
  | 18 -> Schema_validation
  | 19 -> Patch_test_failed
  | 20 -> Sql_syntax
  | 21 -> Sql_expected_single_row
  | 22 -> Closed_handle
  | 23 -> Invalidated_handle
  | 24 -> Borrowed_immutable
  | 25 -> Buffer_too_small
  | _ -> System

(** Translates an integer `ocaml_serde_error_t` C status code into a {!t}.
    @param span Optional source span to attach.
    @param detail Optional context detail suffix.
    @param c_code Integer status code returned by {!Raw_ffi}.
    @return Translated {!t} value. *)
let of_c_code ?span ?detail c_code =
  let code = code_of_c_int c_code in
  let base_msg =
    Result.value ~default:(code_to_string code)
      (Raw_ffi.ocaml_serde_error_to_string c_code)
  in
  let msg =
    match detail with
    | None -> base_msg
    | Some d -> if String.is_empty d then base_msg else base_msg ^ ": " ^ d
  in
  make ?span code msg

(** Lifts a raw C FFI [('a, int) result] into [('a, t) result].
    @param span Optional source span to attach on failure.
    @param detail Optional context detail suffix on failure.
    @param res Raw FFI result.
    @return Equivalent [('a, t) result]. *)
let lift_ffi ?span ?detail res =
  match res with
  | Ok v -> Ok v
  | Error c_code -> Error (of_c_code ?span ?detail c_code)

(** Prepends an enclosing object/record field segment onto [err.path].
    @param field Enclosing field or property name.
    @param err Inner error to enrich.
    @return Updated {!t} with [field] prepended to [path]. *)
let with_field field err =
  let leaf =
    match err.column_or_field with
    | Some _ as existing -> existing
    | None -> Some field
  in
  { err with path = field :: err.path; column_or_field = leaf }

(** Prepends an enclosing array/row index segment onto [err.path].
    @param idx Zero-based element or row index.
    @param err Inner error to enrich.
    @return Updated {!t} with ["[idx]"] prepended to [path]. *)
let with_index idx err =
  { err with path = Printf.sprintf "[%d]" idx :: err.path }

(** Attaches a SQL column name to [err.column_or_field] if not already set.
    @param col SQL column identifier.
    @param err Error to enrich.
    @return Updated {!t} record. *)
let with_column col err =
  match err.column_or_field with
  | Some _ -> err
  | None -> { err with column_or_field = Some col }

(** Attaches a source {!Span.t} to [err] when [err.span] is [None].
    @param span Source coordinates.
    @param err Error to enrich.
    @return Updated {!t} record. *)
let with_span span err =
  match err.span with
  | Some _ -> err
  | None -> { err with span = Some span }

(** Formats traversal path segments as JSONPath-like ["$.a[0].b"].
    @param path Path segment list.
    @return Formatted path string (["$"] when empty). *)
let format_path path =
  let buf = Buffer.create 32 in
  Buffer.add_char buf '$';
  List.iter
    (fun seg ->
      if String.starts_with ~prefix:"[" seg then Buffer.add_string buf seg
      else (
        Buffer.add_char buf '.';
        Buffer.add_string buf seg))
    path;
  Buffer.contents buf

(** Formats a complete diagnostic string including code, path, column, span, and message.
    @param err Error value to format.
    @return Human-readable diagnostic string. *)
let to_string err =
  let buf = Buffer.create 64 in
  Buffer.add_char buf '[';
  Buffer.add_string buf (code_to_string err.code);
  Buffer.add_string buf "] ";
  (match err.path with
  | [] -> ()
  | _ :: _ ->
      Buffer.add_string buf "at ";
      Buffer.add_string buf (format_path err.path);
      Buffer.add_string buf ": ");
  (match err.column_or_field with
  | None -> ()
  | Some cf ->
      Buffer.add_char buf '(';
      Buffer.add_string buf cf;
      Buffer.add_string buf ") ");
  Buffer.add_string buf err.message;
  (match err.span with
  | None -> ()
  | Some sp ->
      Buffer.add_string buf " @ ";
      Buffer.add_string buf (Span.to_string sp));
  Buffer.contents buf

(** Pretty-prints a {!t} onto a [Format.formatter].
    @param fmt Destination formatter.
    @param err Error value to print.
    @return [()]. *)
let pp fmt err = Format.pp_print_string fmt (to_string err)

(** Tests structural equality of two {!t} values.
    @param a First error.
    @param b Second error.
    @return [true] if all fields match. *)
let equal a b =
  code_equal a.code b.code
  && String.equal a.message b.message
  && List.equal String.equal a.path b.path
  && Option.equal String.equal a.column_or_field b.column_or_field
  && Option.equal Span.equal a.span b.span

(** Checks whether [err.code] is [Not_found] or [Missing_field].
    @param err Error value to inspect.
    @return [true] for lookup-absence errors. *)
let is_not_found err =
  match err.code with
  | Not_found | Missing_field -> true
  | Memory | Invalid_argument | Io | System | Parse | Not_supported
  | Type_mismatch | Unknown_field | Unknown_variant | Skipped_variant
  | Out_of_bounds | Numeric_overflow | Constraint_violation | Duplicate_key
  | Max_depth | Schema_validation | Patch_test_failed | Sql_syntax
  | Sql_type_mismatch | Sql_expected_single_row | Sql_unexpected_null
  | Sql_empty_array_in_clause | Closed_handle | Invalidated_handle
  | Borrowed_immutable | Buffer_too_small ->
      false

(** Checks whether [err.code] is a schema, constraint, or type validation failure.
    @param err Error value to inspect.
    @return [true] for validation/constraint/type errors. *)
let is_validation_error err =
  match err.code with
  | Type_mismatch | Missing_field | Unknown_field | Unknown_variant
  | Constraint_violation | Schema_validation | Sql_type_mismatch
  | Sql_unexpected_null ->
      true
  | Memory | Invalid_argument | Io | System | Not_found | Parse | Not_supported
  | Skipped_variant | Out_of_bounds | Numeric_overflow | Duplicate_key
  | Max_depth | Patch_test_failed | Sql_syntax | Sql_expected_single_row
  | Sql_empty_array_in_clause | Closed_handle | Invalidated_handle
  | Borrowed_immutable | Buffer_too_small ->
      false
