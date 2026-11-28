(** Zero-dependency OCaml 5.5 native FFI bindings for ocaml_serde_c. *)

(** C enumeration constants. *)
module Ocaml_serde_error = struct
  (** Enumerator (OCAML_SERDE_OK). *)
  let ocaml_serde_ok = 0

  (** Enumerator (OCAML_SERDE_ERROR_MEMORY). *)
  let ocaml_serde_error_memory = 1

  (** Enumerator (OCAML_SERDE_ERROR_INVALID_ARGUMENT). *)
  let ocaml_serde_error_invalid_argument = 2

  (** Enumerator (OCAML_SERDE_ERROR_IO). *)
  let ocaml_serde_error_io = 3

  (** Enumerator (OCAML_SERDE_ERROR_SYSTEM). *)
  let ocaml_serde_error_system = 4

  (** Enumerator (OCAML_SERDE_ERROR_NOT_FOUND). *)
  let ocaml_serde_error_not_found = 5

  (** Enumerator (OCAML_SERDE_ERROR_PARSE). *)
  let ocaml_serde_error_parse = 6

  (** Enumerator (OCAML_SERDE_ERROR_NOT_SUPPORTED). *)
  let ocaml_serde_error_not_supported = 7

  (** Enumerator (OCAML_SERDE_ERROR_TYPE_MISMATCH). *)
  let ocaml_serde_error_type_mismatch = 8

  (** Enumerator (OCAML_SERDE_ERROR_MISSING_FIELD). *)
  let ocaml_serde_error_missing_field = 9

  (** Enumerator (OCAML_SERDE_ERROR_UNKNOWN_FIELD). *)
  let ocaml_serde_error_unknown_field = 10

  (** Enumerator (OCAML_SERDE_ERROR_UNKNOWN_VARIANT). *)
  let ocaml_serde_error_unknown_variant = 11

  (** Enumerator (OCAML_SERDE_ERROR_SKIPPED_VARIANT). *)
  let ocaml_serde_error_skipped_variant = 12

  (** Enumerator (OCAML_SERDE_ERROR_OUT_OF_BOUNDS). *)
  let ocaml_serde_error_out_of_bounds = 13

  (** Enumerator (OCAML_SERDE_ERROR_NUMERIC_OVERFLOW). *)
  let ocaml_serde_error_numeric_overflow = 14

  (** Enumerator (OCAML_SERDE_ERROR_CONSTRAINT_VIOLATION). *)
  let ocaml_serde_error_constraint_violation = 15

  (** Enumerator (OCAML_SERDE_ERROR_DUPLICATE_KEY). *)
  let ocaml_serde_error_duplicate_key = 16

  (** Enumerator (OCAML_SERDE_ERROR_MAX_DEPTH). *)
  let ocaml_serde_error_max_depth = 17

  (** Enumerator (OCAML_SERDE_ERROR_SCHEMA_VALIDATION). *)
  let ocaml_serde_error_schema_validation = 18

  (** Enumerator (OCAML_SERDE_ERROR_PATCH_TEST_FAILED). *)
  let ocaml_serde_error_patch_test_failed = 19

  (** Enumerator (OCAML_SERDE_ERROR_SQL_SYNTAX). *)
  let ocaml_serde_error_sql_syntax = 20

  (** Enumerator (OCAML_SERDE_ERROR_SQL_CARDINALITY). *)
  let ocaml_serde_error_sql_cardinality = 21

  (** Enumerator (OCAML_SERDE_ERROR_CLOSED_HANDLE). *)
  let ocaml_serde_error_closed_handle = 22

  (** Enumerator (OCAML_SERDE_ERROR_INVALIDATED_HANDLE). *)
  let ocaml_serde_error_invalidated_handle = 23

  (** Enumerator (OCAML_SERDE_ERROR_BORROWED_IMMUTABLE). *)
  let ocaml_serde_error_borrowed_immutable = 24

  (** Enumerator (OCAML_SERDE_ERROR_BUFFER_TOO_SMALL). *)
  let ocaml_serde_error_buffer_too_small = 25
end

(** Integer representation of (ocaml_serde_error). *)
type ocaml_serde_error = int

(** C typedef alias. *)
type ocaml_serde_error_t = ocaml_serde_error

(**  Converts an `ocaml_serde_error_t` code into a static NUL-terminated   descriptive string.
    @param err Input parameter.
    @return Operation result. *)
external ocaml_serde_error_to_string : int -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_error_to_string"

(**  Maps an upstream `cdd_c_error_t` integer status code into the   corresponding `ocaml_serde_error_t` enumerator.
    @param cdd_err Input parameter.
    @return Operation result. *)
external ocaml_serde_error_from_cdd : int32 -> (int, int) result = "cdd_ocaml_nat_ocaml_serde_error_from_cdd"

(**  Schedules a deterministic allocation failure on the `step`-th future   allocation (`<= 0` disables fault injection).
    @param step Input parameter.
    @return Operation result. *)
external ocaml_serde_test_set_fail_alloc_at : int32 -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_test_set_fail_alloc_at"

(**  Disables OOM fault injection and reports currently live internal heap   blocks allocated through the `ocaml-serde` / `cdd-c` tracked allocator.
    @param () Unit argument.
    @return Operation result. *)
external ocaml_serde_test_reset_alloc : unit -> (int64, int) result = "cdd_ocaml_nat_ocaml_serde_test_reset_alloc"

(**  Frees a C heap string or byte buffer returned by an `ocaml-serde` FFI   serializer when called directly from C or `ctypes`.
    @param ptr_ Input parameter.
    @return Operation result. *)
external ocaml_serde_free_cstring : string -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_free_cstring"

(**  Queries the static semantic version string of `ocaml-serde`.
    @param () Unit argument.
    @return Operation result. *)
external ocaml_serde_version : unit -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_version"

(**  Opaque ref-counted & epoch-checked handle to a `JSON_Value` node. *)
type ocaml_serde_node = external "cdd_ocaml_ocaml_serde_node"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_node).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external ocaml_serde_node_of_ptr : nativeint -> ocaml_serde_node = "cdd_ocaml_ocaml_serde_node_of_ptr"

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_node).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external ocaml_serde_node_to_ptr : ocaml_serde_node -> nativeint = "cdd_ocaml_ocaml_serde_node_to_ptr"

(** Checks whether opaque handle (ocaml_serde_node) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external ocaml_serde_node_is_valid : ocaml_serde_node -> bool = "cdd_ocaml_ocaml_serde_node_is_valid"

(**  Typedef alias for opaque `JSON_Value` node handle. *)
type ocaml_serde_node_t = ocaml_serde_node

(**  Releases an `ocaml_serde_node_t` handle and decrements its root   envelope reference count.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_close : ocaml_serde_node -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_node_close"

(**  Allocates a new mutable `null` JSON DOM node.
    @param () Unit argument.
    @return Operation result. *)
external ocaml_serde_node_new_null : unit -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_node_new_null"

(**  Allocates a new mutable boolean JSON DOM node.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_node_new_bool : int32 -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_node_new_bool"

(**  Allocates a new mutable IEEE-754 finite `double` JSON DOM node   (rejecting `NaN` and `Infinity` with `NUMERIC_OVERFLOW`).
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_node_new_float : float -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_node_new_float"

(**  Allocates a new mutable lossless `int64_t` JSON DOM node.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_node_new_i64 : int64 -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_node_new_i64"

(**  Allocates a new mutable lossless `uint64_t` JSON DOM node.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_node_new_u64 : int64 -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_node_new_u64"

(** Foreign C struct binding. *)
type ocaml_serde_i128_pod = {
  i128_low : int64;  (**  Lower unsigned 64 bits. *)
  i128_high : int64;  (**  Upper two's-complement signed 64 bits. *)
}

(** Queries host C `sizeof(struct ocaml_serde_i128_pod)` in bytes.
    @param () Unit argument.
    @return Size of `struct ocaml_serde_i128_pod` in bytes. *)
external sizeof_ocaml_serde_i128_pod : unit -> int = "cdd_ocaml_sizeof_ocaml_serde_i128_pod"

(** Queries host C `offsetof(struct ocaml_serde_i128_pod, i128_low)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `i128_low`. *)
external offsetof_ocaml_serde_i128_pod_i128_low : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_i128_pod_i128_low"

(** Queries host C `offsetof(struct ocaml_serde_i128_pod, i128_high)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `i128_high`. *)
external offsetof_ocaml_serde_i128_pod_i128_high : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_i128_pod_i128_high"

(**  Typedef alias for signed 128-bit POD struct. *)
type ocaml_serde_i128_pod_t = ocaml_serde_i128_pod

(**  Allocates a new mutable lossless signed 128-bit integer DOM node.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_node_new_i128 : ocaml_serde_i128_pod -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_node_new_i128"

(** Foreign C struct binding. *)
type ocaml_serde_u128_pod = {
  u128_low : int64;  (**  Lower unsigned 64 bits. *)
  u128_high : int64;  (**  Upper unsigned 64 bits. *)
}

(** Queries host C `sizeof(struct ocaml_serde_u128_pod)` in bytes.
    @param () Unit argument.
    @return Size of `struct ocaml_serde_u128_pod` in bytes. *)
external sizeof_ocaml_serde_u128_pod : unit -> int = "cdd_ocaml_sizeof_ocaml_serde_u128_pod"

(** Queries host C `offsetof(struct ocaml_serde_u128_pod, u128_low)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `u128_low`. *)
external offsetof_ocaml_serde_u128_pod_u128_low : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_u128_pod_u128_low"

(** Queries host C `offsetof(struct ocaml_serde_u128_pod, u128_high)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `u128_high`. *)
external offsetof_ocaml_serde_u128_pod_u128_high : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_u128_pod_u128_high"

(**  Typedef alias for unsigned 128-bit POD struct. *)
type ocaml_serde_u128_pod_t = ocaml_serde_u128_pod

(**  Allocates a new mutable lossless unsigned 128-bit integer DOM node.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_node_new_u128 : ocaml_serde_u128_pod -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_node_new_u128"

(**  Allocates a new mutable JSON number node preserving an exact decimal   or arbitrary-precision numeric lexeme string.
    @param lexeme Input parameter.
    @return Operation result. *)
external ocaml_serde_node_new_raw_number : string -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_node_new_raw_number"

(**  Allocates a new mutable binary-safe JSON string node (preserving   embedded NUL bytes).
    @param bytes Input parameter.
    @param len Input parameter.
    @return Operation result. *)
external ocaml_serde_node_new_bytes : bytes -> int -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_node_new_bytes"

(**  Allocates a new mutable empty JSON object node.
    @param () Unit argument.
    @return Operation result. *)
external ocaml_serde_node_new_object : unit -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_node_new_object"

(**  Allocates a new mutable empty JSON array node.
    @param () Unit argument.
    @return Operation result. *)
external ocaml_serde_node_new_array : unit -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_node_new_array"

(**  Deep-copies any live DOM node into an independent owned mutable root.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_deep_copy : ocaml_serde_node -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_node_deep_copy"

(**  Tests structural equality of two live JSON DOM nodes.
    @param a Input parameter.
    @param b Input parameter.
    @return Operation result. *)
external ocaml_serde_node_equals : ocaml_serde_node -> ocaml_serde_node -> (int32, int) result = "cdd_ocaml_nat_ocaml_serde_node_equals"

(**  Queries the runtime JSON value kind (`ocaml_serde_json_kind_t`) of a   DOM node.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_get_kind : ocaml_serde_node -> (int32, int) result = "cdd_ocaml_nat_ocaml_serde_node_get_kind"

(**  Queries the numeric storage subtype (`ocaml_serde_num_kind_t`) of a   JSON number node.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_get_num_kind : ocaml_serde_node -> (int32, int) result = "cdd_ocaml_nat_ocaml_serde_node_get_num_kind"

(**  Reads a boolean value from a JSON boolean DOM node.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_get_bool : ocaml_serde_node -> (int32, int) result = "cdd_ocaml_nat_ocaml_serde_node_get_bool"

(**  Reads an IEEE-754 `double` from a JSON number DOM node.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_get_float : ocaml_serde_node -> (float, int) result = "cdd_ocaml_nat_ocaml_serde_node_get_float"

(**  Reads a lossless `int64_t` from a JSON number DOM node.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_get_i64 : ocaml_serde_node -> (int64, int) result = "cdd_ocaml_nat_ocaml_serde_node_get_i64"

(**  Reads a lossless `uint64_t` from a JSON number DOM node.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_get_u64 : ocaml_serde_node -> (int64, int) result = "cdd_ocaml_nat_ocaml_serde_node_get_u64"

(**  Reads a lossless signed 128-bit integer from a JSON number DOM node.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_get_i128 : ocaml_serde_node -> (ocaml_serde_i128_pod, int) result = "cdd_ocaml_nat_ocaml_serde_node_get_i128"

(**  Reads a lossless unsigned 128-bit integer from a JSON number DOM node.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_get_u128 : ocaml_serde_node -> (ocaml_serde_u128_pod, int) result = "cdd_ocaml_nat_ocaml_serde_node_get_u128"

(**  Reads the exact raw numeric lexeme string of a JSON number DOM node.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_get_raw_number : ocaml_serde_node -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_node_get_raw_number"

(**  Reads binary-safe string bytes (preserving embedded NULs) from a JSON   string DOM node.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_get_bytes : ocaml_serde_node -> (bytes, int) result = "cdd_ocaml_nat_ocaml_serde_node_get_bytes"

(** Foreign C struct binding. *)
type ocaml_serde_loc_pod = {
  loc_line : int64;  (**  1-based source line number (`0` for synthetic nodes). *)
  loc_column : int64;  (**  1-based source column number (`0` for synthetic nodes). *)
  loc_byte_offset : int64;  (**  0-based byte offset from start of input buffer. *)
}

(** Queries host C `sizeof(struct ocaml_serde_loc_pod)` in bytes.
    @param () Unit argument.
    @return Size of `struct ocaml_serde_loc_pod` in bytes. *)
external sizeof_ocaml_serde_loc_pod : unit -> int = "cdd_ocaml_sizeof_ocaml_serde_loc_pod"

(** Queries host C `offsetof(struct ocaml_serde_loc_pod, loc_line)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `loc_line`. *)
external offsetof_ocaml_serde_loc_pod_loc_line : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_loc_pod_loc_line"

(** Queries host C `offsetof(struct ocaml_serde_loc_pod, loc_column)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `loc_column`. *)
external offsetof_ocaml_serde_loc_pod_loc_column : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_loc_pod_loc_column"

(** Queries host C `offsetof(struct ocaml_serde_loc_pod, loc_byte_offset)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `loc_byte_offset`. *)
external offsetof_ocaml_serde_loc_pod_loc_byte_offset : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_loc_pod_loc_byte_offset"

(**  Typedef alias for DOM node source location POD struct. *)
type ocaml_serde_loc_pod_t = ocaml_serde_loc_pod

(**  Queries the 1-based line, column, and byte offset of a parsed DOM   node.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_get_location : ocaml_serde_node -> (ocaml_serde_loc_pod, int) result = "cdd_ocaml_nat_ocaml_serde_node_get_location"

(**  Opaque ref-counted & epoch-checked handle to a `JSON_Object`. *)
type ocaml_serde_obj = external "cdd_ocaml_ocaml_serde_obj"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_obj).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external ocaml_serde_obj_of_ptr : nativeint -> ocaml_serde_obj = "cdd_ocaml_ocaml_serde_obj_of_ptr"

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_obj).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external ocaml_serde_obj_to_ptr : ocaml_serde_obj -> nativeint = "cdd_ocaml_ocaml_serde_obj_to_ptr"

(** Checks whether opaque handle (ocaml_serde_obj) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external ocaml_serde_obj_is_valid : ocaml_serde_obj -> bool = "cdd_ocaml_ocaml_serde_obj_is_valid"

(**  Typedef alias for opaque `JSON_Object` handle. *)
type ocaml_serde_obj_t = ocaml_serde_obj

(**  Obtains a ref-counted `ocaml_serde_obj_t` view of a JSON object node.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_as_object : ocaml_serde_node -> (ocaml_serde_obj, int) result = "cdd_ocaml_nat_ocaml_serde_node_as_object"

(**  Opaque ref-counted & epoch-checked handle to a `JSON_Array`. *)
type ocaml_serde_arr = external "cdd_ocaml_ocaml_serde_arr"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_arr).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external ocaml_serde_arr_of_ptr : nativeint -> ocaml_serde_arr = "cdd_ocaml_ocaml_serde_arr_of_ptr"

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_arr).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external ocaml_serde_arr_to_ptr : ocaml_serde_arr -> nativeint = "cdd_ocaml_ocaml_serde_arr_to_ptr"

(** Checks whether opaque handle (ocaml_serde_arr) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external ocaml_serde_arr_is_valid : ocaml_serde_arr -> bool = "cdd_ocaml_ocaml_serde_arr_is_valid"

(**  Typedef alias for opaque `JSON_Array` handle. *)
type ocaml_serde_arr_t = ocaml_serde_arr

(**  Obtains a ref-counted `ocaml_serde_arr_t` view of a JSON array node.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_as_array : ocaml_serde_node -> (ocaml_serde_arr, int) result = "cdd_ocaml_nat_ocaml_serde_node_as_array"

(**  Takes ownership of an external `JSON_Value ` pointer (`uintptr_t`)   without copying (`c-rest-framework` zero-copy import).
    @param raw_json_value Input parameter.
    @return Operation result. *)
external ocaml_serde_node_take_ptr : nativeint -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_node_take_ptr"

(**  Borrows an external `JSON_Value ` pointer (`uintptr_t`) without   taking ownership (frees neither on `close` nor on GC finalization).
    @param raw_json_value Input parameter.
    @param writable Input parameter.
    @return Operation result. *)
external ocaml_serde_node_borrow_ptr : nativeint -> int32 -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_node_borrow_ptr"

(**  Transfers ownership of a root owned `JSON_Value ` out of `node`,   invalidating `node` and any outstanding child handles.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_into_ptr : ocaml_serde_node -> (nativeint, int) result = "cdd_ocaml_nat_ocaml_serde_node_into_ptr"

(**  Inspects the underlying `JSON_Value ` address without transferring   ownership.
    @param node Input parameter.
    @return Operation result. *)
external ocaml_serde_node_as_ptr : ocaml_serde_node -> (nativeint, int) result = "cdd_ocaml_nat_ocaml_serde_node_as_ptr"

(**  Releases an `ocaml_serde_obj_t` handle and decrements its root ref.
    @param obj Input parameter.
    @return Operation result. *)
external ocaml_serde_obj_close : ocaml_serde_obj -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_obj_close"

(**  Wraps an `ocaml_serde_obj_t` back into a ref-counted   `ocaml_serde_node_t`.
    @param obj Input parameter.
    @return Operation result. *)
external ocaml_serde_obj_to_node : ocaml_serde_obj -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_obj_to_node"

(**  Queries the number of key-value pairs in a JSON object.
    @param obj Input parameter.
    @return Operation result. *)
external ocaml_serde_obj_count : ocaml_serde_obj -> (int, int) result = "cdd_ocaml_nat_ocaml_serde_obj_count"

(**  Retrieves the member key and child node at 0-based insertion index   `idx`.
    @param obj Input parameter.
    @param idx Input parameter.
    @return Operation result. *)
external ocaml_serde_obj_entry_at : ocaml_serde_obj -> int -> ((string * ocaml_serde_node), int) result = "cdd_ocaml_nat_ocaml_serde_obj_entry_at"

(**  Checks whether `key` (or dot-separated path when `use_dot != 0`)   exists in `obj`.
    @param obj Input parameter.
    @param key Input parameter.
    @param use_dot Input parameter.
    @return Operation result. *)
external ocaml_serde_obj_has : ocaml_serde_obj -> string -> int32 -> (int32, int) result = "cdd_ocaml_nat_ocaml_serde_obj_has"

(**  Looks up a child node by `key` (or dot path when `use_dot != 0`).
    @param obj Input parameter.
    @param key Input parameter.
    @param use_dot Input parameter.
    @return Operation result. *)
external ocaml_serde_obj_get : ocaml_serde_obj -> string -> int32 -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_obj_get"

(**  Sets or replaces a property on `obj` with a deep copy of `val` (or   along a dot path when `use_dot != 0`), bumping epoch if an existing key is   replaced.
    @param obj Input parameter.
    @param key Input parameter.
    @param use_dot Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_obj_set : ocaml_serde_obj -> string -> int32 -> ocaml_serde_node -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_obj_set"

(**  Removes a property (or dot path when `use_dot != 0`) from `obj` and   increments the root mutation epoch.
    @param obj Input parameter.
    @param key Input parameter.
    @param use_dot Input parameter.
    @return Operation result. *)
external ocaml_serde_obj_remove : ocaml_serde_obj -> string -> int32 -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_obj_remove"

(**  Removes all entries from `obj` and increments root mutation epoch.
    @param obj Input parameter.
    @return Operation result. *)
external ocaml_serde_obj_clear : ocaml_serde_obj -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_obj_clear"

(**  Releases an `ocaml_serde_arr_t` handle and decrements its root ref.
    @param arr Input parameter.
    @return Operation result. *)
external ocaml_serde_arr_close : ocaml_serde_arr -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_arr_close"

(**  Wraps an `ocaml_serde_arr_t` back into a ref-counted   `ocaml_serde_node_t`.
    @param arr Input parameter.
    @return Operation result. *)
external ocaml_serde_arr_to_node : ocaml_serde_arr -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_arr_to_node"

(**  Queries the element count of a JSON array.
    @param arr Input parameter.
    @return Operation result. *)
external ocaml_serde_arr_count : ocaml_serde_arr -> (int, int) result = "cdd_ocaml_nat_ocaml_serde_arr_count"

(**  Retrieves a ref-counted child node at 0-based index `idx`.
    @param arr Input parameter.
    @param idx Input parameter.
    @return Operation result. *)
external ocaml_serde_arr_get : ocaml_serde_arr -> int -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_arr_get"

(**  Appends a deep copy of `val` to the end of `arr`.
    @param arr Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_arr_append : ocaml_serde_arr -> ocaml_serde_node -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_arr_append"

(**  Inserts a deep copy of `val` at index `idx` (`0 <= idx <= count`).
    @param arr Input parameter.
    @param idx Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_arr_insert : ocaml_serde_arr -> int -> ocaml_serde_node -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_arr_insert"

(**  Replaces element `idx` with a deep copy of `val` and increments root   mutation epoch.
    @param arr Input parameter.
    @param idx Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_arr_replace : ocaml_serde_arr -> int -> ocaml_serde_node -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_arr_replace"

(**  Removes element `idx` from `arr` and increments root mutation epoch.
    @param arr Input parameter.
    @param idx Input parameter.
    @return Operation result. *)
external ocaml_serde_arr_remove : ocaml_serde_arr -> int -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_arr_remove"

(**  Clears all elements from `arr` and increments root mutation epoch.
    @param arr Input parameter.
    @return Operation result. *)
external ocaml_serde_arr_clear : ocaml_serde_arr -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_arr_clear"

(** Foreign C struct binding. *)
type ocaml_serde_parse_opts_pod = {
  po_allow_comments : int32;  (**  Non-zero to permit C/C++ line and block comments (JSONC). *)
  po_allow_trailing_commas : int32;  (**  Non-zero to permit trailing commas in arrays and objects. *)
  po_reject_duplicate_keys : int32;  (**  Non-zero to reject duplicate object keys with `DUPLICATE_KEY`. *)
  po_max_depth : int32;  (**  Maximum container nesting depth (`<= 0` uses default `512`). *)
}

(** Queries host C `sizeof(struct ocaml_serde_parse_opts_pod)` in bytes.
    @param () Unit argument.
    @return Size of `struct ocaml_serde_parse_opts_pod` in bytes. *)
external sizeof_ocaml_serde_parse_opts_pod : unit -> int = "cdd_ocaml_sizeof_ocaml_serde_parse_opts_pod"

(** Queries host C `offsetof(struct ocaml_serde_parse_opts_pod, po_allow_comments)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `po_allow_comments`. *)
external offsetof_ocaml_serde_parse_opts_pod_po_allow_comments : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_allow_comments"

(** Queries host C `offsetof(struct ocaml_serde_parse_opts_pod, po_allow_trailing_commas)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `po_allow_trailing_commas`. *)
external offsetof_ocaml_serde_parse_opts_pod_po_allow_trailing_commas : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_allow_trailing_commas"

(** Queries host C `offsetof(struct ocaml_serde_parse_opts_pod, po_reject_duplicate_keys)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `po_reject_duplicate_keys`. *)
external offsetof_ocaml_serde_parse_opts_pod_po_reject_duplicate_keys : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_reject_duplicate_keys"

(** Queries host C `offsetof(struct ocaml_serde_parse_opts_pod, po_max_depth)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `po_max_depth`. *)
external offsetof_ocaml_serde_parse_opts_pod_po_max_depth : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_max_depth"

(**  Typedef alias for JSON parser options POD struct. *)
type ocaml_serde_parse_opts_pod_t = ocaml_serde_parse_opts_pod

(** Foreign C struct binding. *)
type ocaml_serde_parse_err_pod = {
  pe_line : int64;  (**  1-based line number where parsing failed (`0` if unavailable). *)
  pe_column : int64;  (**  1-based column number where parsing failed (`0` if unavailable). *)
  pe_byte_offset : int64;  (**  0-based byte offset where parsing failed. *)
}

(** Queries host C `sizeof(struct ocaml_serde_parse_err_pod)` in bytes.
    @param () Unit argument.
    @return Size of `struct ocaml_serde_parse_err_pod` in bytes. *)
external sizeof_ocaml_serde_parse_err_pod : unit -> int = "cdd_ocaml_sizeof_ocaml_serde_parse_err_pod"

(** Queries host C `offsetof(struct ocaml_serde_parse_err_pod, pe_line)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `pe_line`. *)
external offsetof_ocaml_serde_parse_err_pod_pe_line : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_parse_err_pod_pe_line"

(** Queries host C `offsetof(struct ocaml_serde_parse_err_pod, pe_column)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `pe_column`. *)
external offsetof_ocaml_serde_parse_err_pod_pe_column : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_parse_err_pod_pe_column"

(** Queries host C `offsetof(struct ocaml_serde_parse_err_pod, pe_byte_offset)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `pe_byte_offset`. *)
external offsetof_ocaml_serde_parse_err_pod_pe_byte_offset : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_parse_err_pod_pe_byte_offset"

(**  Typedef alias for JSON parse error location POD struct. *)
type ocaml_serde_parse_err_pod_t = ocaml_serde_parse_err_pod

(**  Parses a byte slice of UTF-8 JSON / JSONC using `opts` and populates   structured error coordinates in `out_err` when parsing fails (`pe_line == 0`   on success; returns `OCAML_SERDE_OK` with `out_err` when `out_node` succeeds,   or specific parse/depth/duplicate-key error on failure).
    @param bytes Input parameter.
    @param len Input parameter.
    @param opts Input parameter.
    @return Operation result. *)
external ocaml_serde_json_parse_slice : bytes -> int -> ocaml_serde_parse_opts_pod -> ((ocaml_serde_node * ocaml_serde_parse_err_pod), int) result = "cdd_ocaml_nat_ocaml_serde_json_parse_slice"

(**  Zero-copy Bigarray (`Bigstring`) byte element alias for OCaml 5.5. *)
type ocaml_serde_bigbytes_t = (int, Bigarray.int8_unsigned_elt, Bigarray.c_layout) Bigarray.Array1.t

(**  Parses a slice of a zero-copy OCaml `Bigstring` (`Bigarray.Array1`)   while releasing the OCaml 5 runtime domain lock.
    @param bigbuf Input parameter.
    @param offset Input parameter.
    @param len Input parameter.
    @param opts Input parameter.
    @return Operation result. *)
external ocaml_serde_json_parse_bigstring : (int, Bigarray.int8_unsigned_elt, Bigarray.c_layout) Bigarray.Array1.t -> int -> int -> ocaml_serde_parse_opts_pod -> ((ocaml_serde_node * ocaml_serde_parse_err_pod), int) result = "cdd_ocaml_nat_ocaml_serde_json_parse_bigstring"

(**  Parses a JSON file directly from disk while releasing the OCaml 5   domain lock.
    @param path Input parameter.
    @param opts Input parameter.
    @return Operation result. *)
external ocaml_serde_json_parse_file : string -> ocaml_serde_parse_opts_pod -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_json_parse_file"

(**  Serializes a JSON DOM node to a heap-allocated UTF-8 string in   compact (`mode = 0`), pretty (`mode = 1`), or RFC 8785 JCS canonical   (`mode = 2`) format.
    @param node Input parameter.
    @param mode Input parameter.
    @return Operation result. *)
external ocaml_serde_json_serialize : ocaml_serde_node -> int32 -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_json_serialize"

(**  Serializes a JSON DOM node directly into a caller-supplied zero-copy   `Bigstring` slice (`bigbuf + offset`, capacity `cap`) while releasing the   OCaml 5 domain lock.
    @param node Input parameter.
    @param mode Input parameter.
    @param bigbuf Input parameter.
    @param offset Input parameter.
    @param cap Input parameter.
    @return Operation result. *)
external ocaml_serde_json_serialize_bigstring : ocaml_serde_node -> int32 -> (int, Bigarray.int8_unsigned_elt, Bigarray.c_layout) Bigarray.Array1.t -> int -> int -> (int, int) result = "cdd_ocaml_nat_ocaml_serde_json_serialize_bigstring"

(**  Writes a JSON DOM node to a filesystem path while releasing the OCaml   5 domain lock.
    @param node Input parameter.
    @param path Input parameter.
    @param pretty Input parameter.
    @return Operation result. *)
external ocaml_serde_json_write_file : ocaml_serde_node -> string -> int32 -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_json_write_file"

(**  Escapes a single raw string token into an RFC 6901 reference token   (`~` -> `~0`, `/` -> `~1`).
    @param token Input parameter.
    @return Operation result. *)
external ocaml_serde_pointer_escape : string -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_pointer_escape"

(**  Unescapes a single RFC 6901 reference token (`~1` -> `/`, `~0` ->   `~`).
    @param escaped Input parameter.
    @return Operation result. *)
external ocaml_serde_pointer_unescape : string -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_pointer_unescape"

(**  Evaluates an RFC 6901 JSON Pointer against `root` and returns a   ref-counted handle to the matched node.
    @param root Input parameter.
    @param pointer Input parameter.
    @return Operation result. *)
external ocaml_serde_pointer_get : ocaml_serde_node -> string -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_pointer_get"

(**  Sets or inserts a deep copy of `val` at `pointer` inside mutable   `root`, bumping mutation epoch.
    @param root Input parameter.
    @param pointer Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_pointer_set : ocaml_serde_node -> string -> ocaml_serde_node -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_pointer_set"

(**  Removes the target of `pointer` from mutable `root`, bumping mutation   epoch.
    @param root Input parameter.
    @param pointer Input parameter.
    @return Operation result. *)
external ocaml_serde_pointer_remove : ocaml_serde_node -> string -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_pointer_remove"

(**  Evaluates an RFC 9535 JSONPath query (`$...`) against `root` and   returns a newly allocated owned JSON array node containing deep copies of all   matched nodes.
    @param root Input parameter.
    @param expr Input parameter.
    @return Operation result. *)
external ocaml_serde_jsonpath_query : ocaml_serde_node -> string -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_jsonpath_query"

(**  Applies an RFC 7396 JSON Merge Patch `patch` to `target`, returning a   newly allocated patched DOM tree without mutating `target`.
    @param target Input parameter.
    @param patch Input parameter.
    @return Operation result. *)
external ocaml_serde_merge_patch : ocaml_serde_node -> ocaml_serde_node -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_merge_patch"

(**  Computes an RFC 6902 JSON Patch array transforming `src` into `dst`.
    @param src Input parameter.
    @param dst Input parameter.
    @return Operation result. *)
external ocaml_serde_diff_json_patch : ocaml_serde_node -> ocaml_serde_node -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_diff_json_patch"

(**  Applies an RFC 6902 JSON Patch array `patch_arr` to `doc`, returning   a newly allocated patched DOM tree (or `PATCH_TEST_FAILED` if a `test` op   fails).
    @param doc Input parameter.
    @param patch_arr Input parameter.
    @return Operation result. *)
external ocaml_serde_apply_json_patch : ocaml_serde_node -> ocaml_serde_node -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_apply_json_patch"

(**  Validates `instance` against a JSON Schema Draft 2020-12 / OpenAPI 3.2   `schema` DOM node (`JSONObject` or `JSONBoolean`).
    @param schema Input parameter.
    @param instance Input parameter.
    @return Operation result. *)
external ocaml_serde_schema_validate : ocaml_serde_node -> ocaml_serde_node -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_schema_validate"

(**  Parses a single NDJSON line (ignoring trailing `\r`/`\n`) into an   owned DOM node.
    @param line Input parameter.
    @return Operation result. *)
external ocaml_serde_ndjson_parse_line : string -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_ndjson_parse_line"

(**  Parses a multi-line NDJSON document (skipping blank lines) into a JSON   array DOM node.
    @param ndjson_text Input parameter.
    @return Operation result. *)
external ocaml_serde_ndjson_parse_all : string -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_ndjson_parse_all"

(**  Serializes a JSON array DOM node into a `\n`-delimited NDJSON string.
    @param arr_node Input parameter.
    @return Operation result. *)
external ocaml_serde_ndjson_serialize : ocaml_serde_node -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_ndjson_serialize"

(**  Opaque handle to an incremental non-blocking `cdd_json_push_parser`. *)
type ocaml_serde_push = external "cdd_ocaml_ocaml_serde_push"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_push).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external ocaml_serde_push_of_ptr : nativeint -> ocaml_serde_push = "cdd_ocaml_ocaml_serde_push_of_ptr"

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_push).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external ocaml_serde_push_to_ptr : ocaml_serde_push -> nativeint = "cdd_ocaml_ocaml_serde_push_to_ptr"

(** Checks whether opaque handle (ocaml_serde_push) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external ocaml_serde_push_is_valid : ocaml_serde_push -> bool = "cdd_ocaml_ocaml_serde_push_is_valid"

(**  Typedef alias for opaque incremental push parser handle. *)
type ocaml_serde_push_t = ocaml_serde_push

(**  Allocates and initializes an incremental non-blocking push JSON   parser.
    @param () Unit argument.
    @return Operation result. *)
external ocaml_serde_push_new : unit -> (ocaml_serde_push, int) result = "cdd_ocaml_nat_ocaml_serde_push_new"

(**  Releases an `ocaml_serde_push_t` handle and its internal buffer.
    @param push Input parameter.
    @return Operation result. *)
external ocaml_serde_push_close : ocaml_serde_push -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_push_close"

(**  Feeds a chunk of UTF-8 JSON bytes into an active push parser.
    @param push Input parameter.
    @param chunk Input parameter.
    @param len Input parameter.
    @return Operation result. *)
external ocaml_serde_push_feed : ocaml_serde_push -> bytes -> int -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_push_feed"

(**  Queries current buffered byte length and container depth of `push`.
    @param push Input parameter.
    @return Operation result. *)
external ocaml_serde_push_status : ocaml_serde_push -> ((int * int32), int) result = "cdd_ocaml_nat_ocaml_serde_push_status"

(**  Finalizes an incremental push parser, returning the parsed root DOM   node and resetting the push buffer for reuse.
    @param push Input parameter.
    @return Operation result. *)
external ocaml_serde_push_finish : ocaml_serde_push -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_push_finish"

(**  Parses a case-rule name (`"snake_case"`, `"camelCase"`,   `"PascalCase"`,   `"SCREAMING_SNAKE_CASE"`, `"kebab-case"`, `"SCREAMING-KEBAB-CASE"`,   `"Train-Case"`, `"lowercase"`, `"UPPERCASE"`, `"none"`) into   `ocaml_serde_case_rule_t`.
    @param rule_str Input parameter.
    @return Operation result. *)
external ocaml_serde_case_parse : string -> (int32, int) result = "cdd_ocaml_nat_ocaml_serde_case_parse"

(**  Returns the canonical string spelling of a case rule tag.
    @param rule Input parameter.
    @return Operation result. *)
external ocaml_serde_case_to_string : int32 -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_case_to_string"

(**  Rewrites `ident` according to `rule` via `cdd_serde_transform_case`.
    @param ident Input parameter.
    @param rule Input parameter.
    @return Operation result. *)
external ocaml_serde_case_transform : string -> int32 -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_case_transform"

(**  Replaces all occurrences of non-empty `from_pat` with `to_pat` in   `input` via `cdd_serde_replace_str`.
    @param input Input parameter.
    @param from_pat Input parameter.
    @param to_pat Input parameter.
    @return Operation result. *)
external ocaml_serde_str_replace : string -> string -> string -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_str_replace"

(**  Opaque handle to a dynamic or static `cdd_enum_info` descriptor. *)
type ocaml_serde_enum_meta = external "cdd_ocaml_ocaml_serde_enum_meta"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_enum_meta).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external ocaml_serde_enum_meta_of_ptr : nativeint -> ocaml_serde_enum_meta = "cdd_ocaml_ocaml_serde_enum_meta_of_ptr"

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_enum_meta).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external ocaml_serde_enum_meta_to_ptr : ocaml_serde_enum_meta -> nativeint = "cdd_ocaml_ocaml_serde_enum_meta_to_ptr"

(** Checks whether opaque handle (ocaml_serde_enum_meta) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external ocaml_serde_enum_meta_is_valid : ocaml_serde_enum_meta -> bool = "cdd_ocaml_ocaml_serde_enum_meta_is_valid"

(**  Typedef alias for opaque enum reflection descriptor handle. *)
type ocaml_serde_enum_meta_t = ocaml_serde_enum_meta

(**  Allocates a dynamic `cdd_enum_info` builder handle with container-wide   `rename_all` case rule.
    @param name Input parameter.
    @param rename_all_rule Input parameter.
    @return Operation result. *)
external ocaml_serde_enum_meta_new : string -> int32 -> (ocaml_serde_enum_meta, int) result = "cdd_ocaml_nat_ocaml_serde_enum_meta_new"

(**  Releases an `ocaml_serde_enum_meta_t` handle.
    @param meta Input parameter.
    @return Operation result. *)
external ocaml_serde_enum_meta_close : ocaml_serde_enum_meta -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_enum_meta_close"

(**  Appends a variant to an unsealed `ocaml_serde_enum_meta_t` builder.
    @param meta Input parameter.
    @param name Input parameter.
    @param wire_override Input parameter.
    @param int_val Input parameter.
    @param is_skip Input parameter.
    @param is_other Input parameter.
    @return Operation result. *)
external ocaml_serde_enum_meta_add_variant : ocaml_serde_enum_meta -> string -> string -> int32 -> int32 -> int32 -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_enum_meta_add_variant_byte" "cdd_ocaml_nat_ocaml_serde_enum_meta_add_variant"

(**  Appends an accepted deserialization alias to the variant at   `variant_idx` on an unsealed `ocaml_serde_enum_meta_t`.
    @param meta Input parameter.
    @param variant_idx Input parameter.
    @param alias Input parameter.
    @return Operation result. *)
external ocaml_serde_enum_meta_add_alias : ocaml_serde_enum_meta -> int -> string -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_enum_meta_add_alias"

(**  Finalizes an `ocaml_serde_enum_meta_t` builder into a live immutable   `struct cdd_enum_info` table and optionally registers it globally when   `register_globally != 0`.
    @param meta Input parameter.
    @param register_globally Input parameter.
    @return Operation result. *)
external ocaml_serde_enum_meta_seal : ocaml_serde_enum_meta -> int32 -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_enum_meta_seal"

(**  Wraps a static C `const struct cdd_enum_info ` pointer (or looks up   by registered `name` when `raw_enum_info_ptr == 0`) into a borrowed   `ocaml_serde_enum_meta_t` handle.
    @param raw_enum_info_ptr Input parameter.
    @param lookup_name Input parameter.
    @return Operation result. *)
external ocaml_serde_enum_meta_from_c : nativeint -> string -> (ocaml_serde_enum_meta, int) result = "cdd_ocaml_nat_ocaml_serde_enum_meta_from_c"

(**  Resolves an integer enum value `int_val` to its canonical wire string   (failing with `SKIPPED_VARIANT` if `skip != 0`, or `UNKNOWN_VARIANT`).
    @param meta Input parameter.
    @param int_val Input parameter.
    @return Operation result. *)
external ocaml_serde_enum_to_wire : ocaml_serde_enum_meta -> int32 -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_enum_to_wire"

(**  Resolves a wire string (matching wire name, aliases, optional ASCII   `case_insensitive` fold, or `\@serde(other)` fallback) to its integer tag.
    @param meta Input parameter.
    @param wire_str Input parameter.
    @param case_insensitive Input parameter.
    @return Operation result. *)
external ocaml_serde_enum_of_wire : ocaml_serde_enum_meta -> string -> int32 -> ((int32 * int32), int) result = "cdd_ocaml_nat_ocaml_serde_enum_of_wire"

(**  Queries variant count and variant metadata at `idx` on a sealed enum.
    @param meta Input parameter.
    @param idx Input parameter.
    @return Operation result. *)
external ocaml_serde_enum_variant_info : ocaml_serde_enum_meta -> int -> ((int * string * int32 * int32), int) result = "cdd_ocaml_nat_ocaml_serde_enum_variant_info"

(**  Opaque handle to a dynamic or static `cdd_type_info` descriptor. *)
type ocaml_serde_type_meta = external "cdd_ocaml_ocaml_serde_type_meta"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_type_meta).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external ocaml_serde_type_meta_of_ptr : nativeint -> ocaml_serde_type_meta = "cdd_ocaml_ocaml_serde_type_meta_of_ptr"

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_type_meta).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external ocaml_serde_type_meta_to_ptr : ocaml_serde_type_meta -> nativeint = "cdd_ocaml_ocaml_serde_type_meta_to_ptr"

(** Checks whether opaque handle (ocaml_serde_type_meta) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external ocaml_serde_type_meta_is_valid : ocaml_serde_type_meta -> bool = "cdd_ocaml_ocaml_serde_type_meta_is_valid"

(**  Typedef alias for opaque struct reflection descriptor handle. *)
type ocaml_serde_type_meta_t = ocaml_serde_type_meta

(**  Allocates a dynamic `cdd_type_info` builder handle. If `struct_size`   is `0`, offsets and total size are laid out automatically as fields are   added!
    @param name Input parameter.
    @param struct_size Input parameter.
    @param is_union Input parameter.
    @param tag_offset Input parameter.
    @return Operation result. *)
external ocaml_serde_type_meta_new : string -> int -> int32 -> int -> (ocaml_serde_type_meta, int) result = "cdd_ocaml_nat_ocaml_serde_type_meta_new"

(**  Releases an `ocaml_serde_type_meta_t` handle.
    @param meta Input parameter.
    @return Operation result. *)
external ocaml_serde_type_meta_close : ocaml_serde_type_meta -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_type_meta_close"

(** Foreign C struct binding. *)
type ocaml_serde_field_spec_pod = {
  fs_min_val : float;  (**  Minimum numeric bound (active when `fs_has_min != 0`). *)
  fs_max_val : float;  (**  Maximum numeric bound (active when `fs_has_max != 0`). *)
  fs_min_len : int64;  (**  Minimum string/array length (active when `fs_has_min_len != 0`). *)
  fs_max_len : int64;  (**  Maximum string/array length (active when `fs_has_max_len != 0`). *)
  fs_has_min : int32;  (**  Non-zero when `fs_min_val` is enforced. *)
  fs_has_max : int32;  (**  Non-zero when `fs_max_val` is enforced. *)
  fs_has_min_len : int32;  (**  Non-zero when `fs_min_len` is enforced. *)
  fs_has_max_len : int32;  (**  Non-zero when `fs_max_len` is enforced. *)
  fs_required : int32;  (**  Non-zero when field is required during deserialization. *)
  fs_nullable : int32;  (**  Non-zero when pointer/optional field accepts JSON `null`. *)
  fs_flatten : int32;  (**  Non-zero when nested object fields are flattened inline. *)
  fs_skip_ser : int32;  (**  Non-zero to omit field during serialization. *)
  fs_skip_de : int32;  (**  Non-zero to ignore field during deserialization. *)
  fs_exclusive_min : int32;  (**  Non-zero when `fs_min_val` is strictly exclusive. *)
  fs_exclusive_max : int32;  (**  Non-zero when `fs_max_val` is strictly exclusive. *)
  fs_unique_items : int32;  (**  Non-zero when array elements must be pairwise unique. *)
}

(** Queries host C `sizeof(struct ocaml_serde_field_spec_pod)` in bytes.
    @param () Unit argument.
    @return Size of `struct ocaml_serde_field_spec_pod` in bytes. *)
external sizeof_ocaml_serde_field_spec_pod : unit -> int = "cdd_ocaml_sizeof_ocaml_serde_field_spec_pod"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_min_val)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_min_val`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_min_val : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_min_val"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_max_val)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_max_val`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_max_val : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_max_val"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_min_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_min_len`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_min_len : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_min_len"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_max_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_max_len`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_max_len : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_max_len"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_has_min)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_has_min`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_has_min : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_min"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_has_max)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_has_max`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_has_max : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_max"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_has_min_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_has_min_len`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_has_min_len : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_min_len"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_has_max_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_has_max_len`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_has_max_len : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_max_len"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_required)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_required`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_required : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_required"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_nullable)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_nullable`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_nullable : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_nullable"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_flatten)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_flatten`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_flatten : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_flatten"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_skip_ser)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_skip_ser`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_skip_ser : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_skip_ser"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_skip_de)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_skip_de`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_skip_de : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_skip_de"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_exclusive_min)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_exclusive_min`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_exclusive_min : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_exclusive_min"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_exclusive_max)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_exclusive_max`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_exclusive_max : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_exclusive_max"

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_unique_items)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_unique_items`. *)
external offsetof_ocaml_serde_field_spec_pod_fs_unique_items : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_unique_items"

(**  Typedef alias for reflected field specification POD struct. *)
type ocaml_serde_field_spec_pod_t = ocaml_serde_field_spec_pod

(**  Appends a scalar, string, enum, nested-object, or dynamic-array field   descriptor to an unsealed `ocaml_serde_type_meta_t` builder.
    @param meta Input parameter.
    @param name Input parameter.
    @param wire_name Input parameter.
    @param de_wire_name Input parameter.
    @param ref_name Input parameter.
    @param default_val Input parameter.
    @param kind Input parameter.
    @param elem_kind Input parameter.
    @param explicit_offset Input parameter.
    @param explicit_size Input parameter.
    @param array_len_offset Input parameter.
    @param spec Input parameter.
    @return Operation result. *)
external ocaml_serde_type_meta_add_field : ocaml_serde_type_meta -> string -> string -> string -> string -> string -> int32 -> int32 -> int -> int -> int -> ocaml_serde_field_spec_pod -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_type_meta_add_field_byte" "cdd_ocaml_nat_ocaml_serde_type_meta_add_field"

(**  Appends a deserialization alias to field `field_idx` on an unsealed   `ocaml_serde_type_meta_t`.
    @param meta Input parameter.
    @param field_idx Input parameter.
    @param alias Input parameter.
    @return Operation result. *)
external ocaml_serde_type_meta_add_alias : ocaml_serde_type_meta -> int -> string -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_type_meta_add_alias"

(**  Seals a dynamic `ocaml_serde_type_meta_t` into a live `struct   cdd_type_info` descriptor and optionally registers it in `cdd_reflect`.
    @param meta Input parameter.
    @param register_globally Input parameter.
    @return Operation result. *)
external ocaml_serde_type_meta_seal : ocaml_serde_type_meta -> int32 -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_type_meta_seal"

(**  Wraps a static C `const struct cdd_type_info ` pointer (or looks up   by registered `lookup_name` when `raw_type_info_ptr == 0`) into a borrowed   `ocaml_serde_type_meta_t` handle.
    @param raw_type_info_ptr Input parameter.
    @param lookup_name Input parameter.
    @return Operation result. *)
external ocaml_serde_type_meta_from_c : nativeint -> string -> (ocaml_serde_type_meta, int) result = "cdd_ocaml_nat_ocaml_serde_type_meta_from_c"

(**  Queries struct name, byte size, and field count of a sealed   `type_meta`.
    @param meta Input parameter.
    @return Operation result. *)
external ocaml_serde_type_meta_info : ocaml_serde_type_meta -> ((string * int * int), int) result = "cdd_ocaml_nat_ocaml_serde_type_meta_info"

(**  Emits a Draft 2020-12 / OpenAPI 3.2 JSON Schema string for `meta` via   `cdd_reflect_to_json_schema`.
    @param meta Input parameter.
    @return Operation result. *)
external ocaml_serde_type_meta_json_schema : ocaml_serde_type_meta -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_type_meta_json_schema"

(**  Opaque handle owning/borrowing a live reflected C struct instance. *)
type ocaml_serde_c_inst = external "cdd_ocaml_ocaml_serde_c_inst"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_c_inst).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external ocaml_serde_c_inst_of_ptr : nativeint -> ocaml_serde_c_inst = "cdd_ocaml_ocaml_serde_c_inst_of_ptr"

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_c_inst).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external ocaml_serde_c_inst_to_ptr : ocaml_serde_c_inst -> nativeint = "cdd_ocaml_ocaml_serde_c_inst_to_ptr"

(** Checks whether opaque handle (ocaml_serde_c_inst) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external ocaml_serde_c_inst_is_valid : ocaml_serde_c_inst -> bool = "cdd_ocaml_ocaml_serde_c_inst_is_valid"

(**  Typedef alias for opaque reflected C struct instance handle. *)
type ocaml_serde_c_inst_t = ocaml_serde_c_inst

(**  Allocates a default-initialized reflected C struct instance from   `meta` via `cdd_reflect_struct_default`.
    @param meta Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_new : ocaml_serde_type_meta -> (ocaml_serde_c_inst, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_new"

(**  Releases an `ocaml_serde_c_inst_t` handle (running   `cdd_reflect_struct_cleanup` + freeing struct memory when owned).
    @param inst Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_close : ocaml_serde_c_inst -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_close"

(**  Imports a raw C struct pointer (`uintptr_t`) as an owned (`take != 0`)   or borrowed (`take == 0`) `ocaml_serde_c_inst_t` handle.
    @param meta Input parameter.
    @param raw_struct_ptr Input parameter.
    @param take Input parameter.
    @param writable Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_from_ptr : ocaml_serde_type_meta -> nativeint -> int32 -> int32 -> (ocaml_serde_c_inst, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_from_ptr"

(**  Queries the raw C struct address (`uintptr_t`) of `inst`.
    @param inst Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_as_ptr : ocaml_serde_c_inst -> (nativeint, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_as_ptr"

(**  Deep-copies `inst` via `cdd_reflect_struct_deepcopy`.
    @param inst Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_deepcopy : ocaml_serde_c_inst -> (ocaml_serde_c_inst, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_deepcopy"

(**  Tests structural equality of two reflected C struct instances via   `cdd_reflect_struct_eq`.
    @param a Input parameter.
    @param b Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_equals : ocaml_serde_c_inst -> ocaml_serde_c_inst -> (int32, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_equals"

(**  Validates all fields of `inst` against their `cdd_field_info`   constraints via `cdd_reflect_validate`.
    @param inst Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_validate : ocaml_serde_c_inst -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_validate"

(**  Reads a signed 64-bit integer (or widened narrower int / enum / bool)   at nested path or field name `path` on `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_get_i64 : ocaml_serde_c_inst -> string -> (int64, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_get_i64"

(**  Writes a signed 64-bit integer (or narrower int / enum / bool) at   `path` on mutable `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_set_i64 : ocaml_serde_c_inst -> string -> int64 -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_set_i64"

(**  Reads a boolean (`0` or `1`) at `path` on `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_get_bool : ocaml_serde_c_inst -> string -> (int32, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_get_bool"

(**  Writes a boolean (`0` or `1`) at `path` on mutable `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_set_bool : ocaml_serde_c_inst -> string -> int32 -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_set_bool"

(**  Reads a `double` at `path` on `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_get_double : ocaml_serde_c_inst -> string -> (float, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_get_double"

(**  Writes a finite `double` at `path` on mutable `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_set_double : ocaml_serde_c_inst -> string -> float -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_set_double"

(**  Reads a nullable `char ` string field at `path` on `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_get_string : ocaml_serde_c_inst -> string -> ((int32 * string), int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_get_string"

(**  Writes a `char ` string field (or `NULL` when `is_null != 0`) at   `path` on mutable `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @param is_null Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_set_string : ocaml_serde_c_inst -> string -> int32 -> string -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_set_string"

(**  Serializes `inst` directly into a newly allocated JSON object DOM node   via `cdd_reflect_to_json_object` (zero JSON text parsing!).
    @param inst Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_to_dom : ocaml_serde_c_inst -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_to_dom"

(**  Hydrates a newly allocated C struct instance of `meta` directly from   a JSON object DOM node via `cdd_reflect_from_json_object` (zero JSON text!).
    @param meta Input parameter.
    @param dom_node Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_from_dom : ocaml_serde_type_meta -> ocaml_serde_node -> (ocaml_serde_c_inst, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_from_dom"

(**  Serializes `inst` to a compact JSON string (`format = 0`) or   `application/x-www-form-urlencoded` string (`format = 1`).
    @param inst Input parameter.
    @param format Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_serialize : ocaml_serde_c_inst -> int32 -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_serialize"

(**  Deserializes a JSON string (`format = 0`), `x-www-form-urlencoded`   string (`format = 1`), or `\n`-separated CLI argument list (`format = 2`)   into a newly allocated C struct instance of `meta`.
    @param meta Input parameter.
    @param format Input parameter.
    @param wire_input Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_deserialize : ocaml_serde_type_meta -> int32 -> string -> (ocaml_serde_c_inst, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_deserialize"

(**  Computes an RFC 7396 Merge Patch JSON string transforming `src` into   `dst` via `cdd_reflect_merge_patch`.
    @param src Input parameter.
    @param dst Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_diff_merge : ocaml_serde_c_inst -> ocaml_serde_c_inst -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_diff_merge"

(**  Applies an RFC 7396 Merge Patch (`is_json_patch = 0`) or RFC 6902 JSON   Patch (`is_json_patch = 1`) onto mutable `inst` in place.
    @param inst Input parameter.
    @param is_json_patch Input parameter.
    @param patch_json Input parameter.
    @return Operation result. *)
external ocaml_serde_c_inst_apply_patch : ocaml_serde_c_inst -> int32 -> string -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_c_inst_apply_patch"

(**  Quotes a SQL table or column identifier safely for `dialect` (`"id"`   with doubled `""` for SQLite/Postgres/Db2/ODBC, `` `id` `` with doubled   `` `` `` for MySQL).
    @param dialect Input parameter.
    @param ident Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_quote_ident : int32 -> string -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_sql_quote_ident"

(**  Formats a 1-based parameter placeholder for `dialect` (`$1..$N` on   `POSTGRES`, `?` on `SQLITE`/`MYSQL`/`DB2`/`ODBC`).
    @param dialect Input parameter.
    @param param_index_1based Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_placeholder : int32 -> int32 -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_sql_placeholder"

(**  Encodes a JSON array DOM node of scalars/nulls into a PostgreSQL text   array wire literal (`as_array_ctor == 0`) or `ARRAY\[...\]` SQL expression   (`as_array_ctor != 0`).
    @param json_arr Input parameter.
    @param as_array_ctor Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_pg_array_encode : ocaml_serde_node -> int32 -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_sql_pg_array_encode"

(**  Parses a PostgreSQL text array wire literal or `ARRAY\[...\]` SQL   expression into a JSON array DOM node of strings / numbers / booleans /   nulls (forcing all non-NULL elements to JSON strings when `string_mode !=   0`).
    @param pg_wire Input parameter.
    @param string_mode Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_pg_array_decode : string -> int32 -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_sql_pg_array_decode"

(**  Synthesizes a dialect-specific `CREATE TABLE` DDL statement from a   sealed `ocaml_serde_type_meta_t` schema.
    @param dialect Input parameter.
    @param table_name Input parameter.
    @param pk_column Input parameter.
    @param if_not_exists Input parameter.
    @param meta Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_emit_create_table : int32 -> string -> string -> int32 -> ocaml_serde_type_meta -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_sql_emit_create_table"

(**  Parses a SQL `CREATE TABLE` DDL statement into a sealed dynamic   `ocaml_serde_type_meta_t` schema and extracts the unquoted table and primary   key column names.
    @param ddl_sql Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_parse_create_table : string -> ((string * string * ocaml_serde_type_meta), int) result = "cdd_ocaml_nat_ocaml_serde_sql_parse_create_table"

(**  Opaque handle to a typed multi-row/multi-column SQL cell buffer. *)
type ocaml_serde_sql_buf = external "cdd_ocaml_ocaml_serde_sql_buf"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_sql_buf).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
external ocaml_serde_sql_buf_of_ptr : nativeint -> ocaml_serde_sql_buf = "cdd_ocaml_ocaml_serde_sql_buf_of_ptr"

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_sql_buf).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
external ocaml_serde_sql_buf_to_ptr : ocaml_serde_sql_buf -> nativeint = "cdd_ocaml_ocaml_serde_sql_buf_to_ptr"

(** Checks whether opaque handle (ocaml_serde_sql_buf) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
external ocaml_serde_sql_buf_is_valid : ocaml_serde_sql_buf -> bool = "cdd_ocaml_ocaml_serde_sql_buf_is_valid"

(**  Typedef alias for opaque SQL bind and hydration cell buffer. *)
type ocaml_serde_sql_buf_t = ocaml_serde_sql_buf

(**  Allocates a tabular `rows x cols` SQL cell buffer for rowset hydration   and parameterized DML binding.
    @param n_rows Input parameter.
    @param n_cols Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_buf_new : int -> int -> (ocaml_serde_sql_buf, int) result = "cdd_ocaml_nat_ocaml_serde_sql_buf_new"

(**  Releases an `ocaml_serde_sql_buf_t` handle and all owned cell bytes.
    @param buf Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_buf_close : ocaml_serde_sql_buf -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_sql_buf_close"

(**  Queries `(n_rows, n_cols)` dimensions of `buf`.
    @param buf Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_buf_dims : ocaml_serde_sql_buf -> ((int * int), int) result = "cdd_ocaml_nat_ocaml_serde_sql_buf_dims"

(**  Sets the column identifier for column `col` (`0 <= col < n_cols`).
    @param buf Input parameter.
    @param col Input parameter.
    @param col_name Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_buf_set_col_name : ocaml_serde_sql_buf -> int -> string -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_sql_buf_set_col_name"

(**  Queries the column identifier for column `col`.
    @param buf Input parameter.
    @param col Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_buf_get_col_name : ocaml_serde_sql_buf -> int -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_sql_buf_get_col_name"

(**  Stores a `NULL`, `BOOL`, `I32`, `I64`, `U64`, or `F64` cell at   `(row, col)`.
    @param buf Input parameter.
    @param row Input parameter.
    @param col Input parameter.
    @param cell_kind Input parameter.
    @param i64_bits Input parameter.
    @param f64_val Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_buf_set_scalar : ocaml_serde_sql_buf -> int -> int -> int32 -> int64 -> float -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_sql_buf_set_scalar_byte" "cdd_ocaml_nat_ocaml_serde_sql_buf_set_scalar"

(**  Stores a signed 128-bit integer cell at `(row, col)`.
    @param buf Input parameter.
    @param row Input parameter.
    @param col Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_buf_set_i128 : ocaml_serde_sql_buf -> int -> int -> ocaml_serde_i128_pod -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_sql_buf_set_i128"

(** Foreign C struct binding. *)
type ocaml_serde_decimal_pod = {
  dec_limbs : int64 array;  (**  Four little-endian base-1,000,000,000 unsigned limbs (36-38     digits). *)
  dec_scale : int32;  (**  Fractional base-10 scale (`0..38`). *)
  dec_sign : int32;  (**  Algebraic sign (`0` non-negative, `1` negative). *)
  dec_is_nan : int32;  (**  Non-zero if value represents SQL `NaN` (`DECFLOAT`). *)
}

(** Queries host C `sizeof(struct ocaml_serde_decimal_pod)` in bytes.
    @param () Unit argument.
    @return Size of `struct ocaml_serde_decimal_pod` in bytes. *)
external sizeof_ocaml_serde_decimal_pod : unit -> int = "cdd_ocaml_sizeof_ocaml_serde_decimal_pod"

(** Queries host C `offsetof(struct ocaml_serde_decimal_pod, dec_limbs)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `dec_limbs`. *)
external offsetof_ocaml_serde_decimal_pod_dec_limbs : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_limbs"

(** Queries host C `offsetof(struct ocaml_serde_decimal_pod, dec_scale)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `dec_scale`. *)
external offsetof_ocaml_serde_decimal_pod_dec_scale : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_scale"

(** Queries host C `offsetof(struct ocaml_serde_decimal_pod, dec_sign)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `dec_sign`. *)
external offsetof_ocaml_serde_decimal_pod_dec_sign : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_sign"

(** Queries host C `offsetof(struct ocaml_serde_decimal_pod, dec_is_nan)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `dec_is_nan`. *)
external offsetof_ocaml_serde_decimal_pod_dec_is_nan : unit -> int = "cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_is_nan"

(**  Typedef alias for 38-digit fixed-point decimal POD struct. *)
type ocaml_serde_decimal_pod_t = ocaml_serde_decimal_pod

(**  Stores a 38-digit fixed-point decimal cell at `(row, col)`.
    @param buf Input parameter.
    @param row Input parameter.
    @param col Input parameter.
    @param dec Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_buf_set_decimal : ocaml_serde_sql_buf -> int -> int -> ocaml_serde_decimal_pod -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_sql_buf_set_decimal"

(**  Stores a binary-safe `TEXT`, `BLOB`, `SCALAR_ARRAY`, or `JSON` byte   slice cell at `(row, col)`.
    @param buf Input parameter.
    @param row Input parameter.
    @param col Input parameter.
    @param cell_kind Input parameter.
    @param data Input parameter.
    @param len Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_buf_set_bytes : ocaml_serde_sql_buf -> int -> int -> int32 -> bytes -> int -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_sql_buf_set_bytes_byte" "cdd_ocaml_nat_ocaml_serde_sql_buf_set_bytes"

(**  Inspects a cell at `(row, col)` in `buf`, returning its discriminator   tag and scalar/128-bit/decimal/byte payloads.
    @param buf Input parameter.
    @param row Input parameter.
    @param col Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_buf_get_cell : ocaml_serde_sql_buf -> int -> int -> ((int32 * int64 * float * ocaml_serde_i128_pod * ocaml_serde_decimal_pod * bytes), int) result = "cdd_ocaml_nat_ocaml_serde_sql_buf_get_cell"

(**  Formats cell `(row, col)` as a dialect-safe SQL literal (`NULL`,   `TRUE`/`1`, `'escaped''text'`, `X'...'`/`'\\x...'`, exact decimal, etc.).
    @param dialect Input parameter.
    @param buf Input parameter.
    @param row Input parameter.
    @param col Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_cell_to_literal : int32 -> ocaml_serde_sql_buf -> int -> int -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_sql_cell_to_literal"

(**  Parses a SQL literal token (`NULL`, `TRUE`/`FALSE`, integer, decimal,   `'...'` string, `X'...'` / `E'\\x...'` hex blob) into cell `(row, col)` of   `buf`.
    @param dialect Input parameter.
    @param sql_lit Input parameter.
    @param buf Input parameter.
    @param row Input parameter.
    @param col Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_cell_of_literal : int32 -> string -> ocaml_serde_sql_buf -> int -> int -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_sql_cell_of_literal"

(**  Converts all rows of `buf` into a JSON array of JSON objects keyed by   column names (zero intermediate text parsing!).
    @param buf Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_buf_to_dom : ocaml_serde_sql_buf -> (ocaml_serde_node, int) result = "cdd_ocaml_nat_ocaml_serde_sql_buf_to_dom"

(**  Populates a new `ocaml_serde_sql_buf_t` from a JSON array of JSON   objects (inferring union of column names in first-seen order when `cols_csv`   is `""`, or using comma-separated `cols_csv` column order).
    @param arr_node Input parameter.
    @param cols_csv Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_buf_from_dom : ocaml_serde_node -> string -> (ocaml_serde_sql_buf, int) result = "cdd_ocaml_nat_ocaml_serde_sql_buf_from_dom"

(**  Hydrates row `row` of `buf` directly into a reflected C struct   instance of `meta` (matching column names against field `wire_name`,   `de_wire_name`, `name`, and `aliases`; enforcing single-row cardinality when   `require_single_row != 0`).
    @param meta Input parameter.
    @param buf Input parameter.
    @param row Input parameter.
    @param require_single_row Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_hydrate_c_inst : ocaml_serde_type_meta -> ocaml_serde_sql_buf -> int -> int32 -> (ocaml_serde_c_inst, int) result = "cdd_ocaml_nat_ocaml_serde_sql_hydrate_c_inst"

(**  Dehydrates a reflected C struct instance `inst` into row `row` of   `buf` (populating column names on row `0`).
    @param inst Input parameter.
    @param buf Input parameter.
    @param row Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_dehydrate_c_inst : ocaml_serde_c_inst -> ocaml_serde_sql_buf -> int -> (unit, int) result = "cdd_ocaml_nat_ocaml_serde_sql_dehydrate_c_inst"

(**  Synthesizes parameterized SQL DML statements across all 5 dialects:   - `dml_kind = 0`: `SELECT <cols> FROM <tbl> \[WHERE <pk> = <p1>\]`   - `dml_kind = 1`: `INSERT INTO <tbl> (<cols>) VALUES (...), ...` (`n_rows >=   1` batch!)   - `dml_kind = 2`: `UPDATE <tbl> SET <dirty_cols> WHERE <pk> = <p_last>`   - `dml_kind = 3`: Dialect-native `UPSERT` (`ON CONFLICT DO UPDATE`, `ON   DUPLICATE KEY UPDATE`, or `MERGE INTO` for Db2/ODBC!)   - `dml_kind = 4`: ` <pk_or_col> IN (<p1>, ..., <pN>)` (or `1 = 0` when
    @param dialect Input parameter.
    @param dml_kind Input parameter.
    @param table_name Input parameter.
    @param cols_csv Input parameter.
    @param pk_col Input parameter.
    @param n_rows Input parameter.
    @param dirty_mask Input parameter.
    @return Operation result. *)
external ocaml_serde_sql_build_dml : int32 -> int32 -> string -> string -> string -> int -> int64 -> (string, int) result = "cdd_ocaml_nat_ocaml_serde_sql_build_dml_byte" "cdd_ocaml_nat_ocaml_serde_sql_build_dml"

(** C enumeration constants. *)
module Ocaml_serde_json_kind = struct
  (** Enumerator (OCAML_SERDE_JSON_NULL). *)
  let ocaml_serde_json_null = 1

  (** Enumerator (OCAML_SERDE_JSON_BOOL). *)
  let ocaml_serde_json_bool = 2

  (** Enumerator (OCAML_SERDE_JSON_NUMBER). *)
  let ocaml_serde_json_number = 3

  (** Enumerator (OCAML_SERDE_JSON_STRING). *)
  let ocaml_serde_json_string = 4

  (** Enumerator (OCAML_SERDE_JSON_ARRAY). *)
  let ocaml_serde_json_array = 5

  (** Enumerator (OCAML_SERDE_JSON_OBJECT). *)
  let ocaml_serde_json_object = 6
end

(** Integer representation of (ocaml_serde_json_kind). *)
type ocaml_serde_json_kind = int

(** C enumeration constants. *)
module Ocaml_serde_num_kind = struct
  (** Enumerator (OCAML_SERDE_NUM_DOUBLE). *)
  let ocaml_serde_num_double = 0

  (** Enumerator (OCAML_SERDE_NUM_INT64). *)
  let ocaml_serde_num_int64 = 1

  (** Enumerator (OCAML_SERDE_NUM_UINT64). *)
  let ocaml_serde_num_uint64 = 2

  (** Enumerator (OCAML_SERDE_NUM_INT128). *)
  let ocaml_serde_num_int128 = 3

  (** Enumerator (OCAML_SERDE_NUM_UINT128). *)
  let ocaml_serde_num_uint128 = 4
end

(** Integer representation of (ocaml_serde_num_kind). *)
type ocaml_serde_num_kind = int

(** C enumeration constants. *)
module Ocaml_serde_case_rule = struct
  (** Enumerator (OCAML_SERDE_CASE_NONE). *)
  let ocaml_serde_case_none = 0

  (** Enumerator (OCAML_SERDE_CASE_LOWERCASE). *)
  let ocaml_serde_case_lowercase = 1

  (** Enumerator (OCAML_SERDE_CASE_UPPERCASE). *)
  let ocaml_serde_case_uppercase = 2

  (** Enumerator (OCAML_SERDE_CASE_PASCAL_CASE). *)
  let ocaml_serde_case_pascal_case = 3

  (** Enumerator (OCAML_SERDE_CASE_CAMEL_CASE). *)
  let ocaml_serde_case_camel_case = 4

  (** Enumerator (OCAML_SERDE_CASE_SNAKE_CASE). *)
  let ocaml_serde_case_snake_case = 5

  (** Enumerator (OCAML_SERDE_CASE_SCREAMING_SNAKE_CASE). *)
  let ocaml_serde_case_screaming_snake_case = 6

  (** Enumerator (OCAML_SERDE_CASE_KEBAB_CASE). *)
  let ocaml_serde_case_kebab_case = 7

  (** Enumerator (OCAML_SERDE_CASE_SCREAMING_KEBAB_CASE). *)
  let ocaml_serde_case_screaming_kebab_case = 8

  (** Enumerator (OCAML_SERDE_CASE_TRAIN_CASE). *)
  let ocaml_serde_case_train_case = 9
end

(** Integer representation of (ocaml_serde_case_rule). *)
type ocaml_serde_case_rule = int

(** C enumeration constants. *)
module Ocaml_serde_field_kind = struct
  (** Enumerator (OCAML_SERDE_FIELD_UNKNOWN). *)
  let ocaml_serde_field_unknown = 0

  (** Enumerator (OCAML_SERDE_FIELD_INTEGER). *)
  let ocaml_serde_field_integer = 1

  (** Enumerator (OCAML_SERDE_FIELD_NUMBER). *)
  let ocaml_serde_field_number = 2

  (** Enumerator (OCAML_SERDE_FIELD_BOOLEAN). *)
  let ocaml_serde_field_boolean = 3

  (** Enumerator (OCAML_SERDE_FIELD_STRING). *)
  let ocaml_serde_field_string = 4

  (** Enumerator (OCAML_SERDE_FIELD_ENUM). *)
  let ocaml_serde_field_enum = 5

  (** Enumerator (OCAML_SERDE_FIELD_OBJECT). *)
  let ocaml_serde_field_object = 6

  (** Enumerator (OCAML_SERDE_FIELD_ARRAY). *)
  let ocaml_serde_field_array = 7
end

(** Integer representation of (ocaml_serde_field_kind). *)
type ocaml_serde_field_kind = int

(** C enumeration constants. *)
module Ocaml_serde_sql_dialect = struct
  (** Enumerator (OCAML_SERDE_SQL_SQLITE). *)
  let ocaml_serde_sql_sqlite = 0

  (** Enumerator (OCAML_SERDE_SQL_POSTGRES). *)
  let ocaml_serde_sql_postgres = 1

  (** Enumerator (OCAML_SERDE_SQL_MYSQL). *)
  let ocaml_serde_sql_mysql = 2

  (** Enumerator (OCAML_SERDE_SQL_DB2). *)
  let ocaml_serde_sql_db2 = 3

  (** Enumerator (OCAML_SERDE_SQL_ODBC). *)
  let ocaml_serde_sql_odbc = 4
end

(** Integer representation of (ocaml_serde_sql_dialect). *)
type ocaml_serde_sql_dialect = int

(** C enumeration constants. *)
module Ocaml_serde_sql_cell_kind = struct
  (** Enumerator (OCAML_SERDE_CELL_NULL). *)
  let ocaml_serde_cell_null = 0

  (** Enumerator (OCAML_SERDE_CELL_BOOL). *)
  let ocaml_serde_cell_bool = 1

  (** Enumerator (OCAML_SERDE_CELL_I32). *)
  let ocaml_serde_cell_i32 = 2

  (** Enumerator (OCAML_SERDE_CELL_I64). *)
  let ocaml_serde_cell_i64 = 3

  (** Enumerator (OCAML_SERDE_CELL_U64). *)
  let ocaml_serde_cell_u64 = 4

  (** Enumerator (OCAML_SERDE_CELL_I128). *)
  let ocaml_serde_cell_i128 = 5

  (** Enumerator (OCAML_SERDE_CELL_F64). *)
  let ocaml_serde_cell_f64 = 6

  (** Enumerator (OCAML_SERDE_CELL_DECIMAL). *)
  let ocaml_serde_cell_decimal = 7

  (** Enumerator (OCAML_SERDE_CELL_TEXT). *)
  let ocaml_serde_cell_text = 8

  (** Enumerator (OCAML_SERDE_CELL_BLOB). *)
  let ocaml_serde_cell_blob = 9

  (** Enumerator (OCAML_SERDE_CELL_SCALAR_ARRAY). *)
  let ocaml_serde_cell_scalar_array = 10

  (** Enumerator (OCAML_SERDE_CELL_JSON). *)
  let ocaml_serde_cell_json = 11
end

(** Integer representation of (ocaml_serde_sql_cell_kind). *)
type ocaml_serde_sql_cell_kind = int

(** C typedef alias. *)
type ocaml_serde_json_kind_t = ocaml_serde_json_kind

(** C typedef alias. *)
type ocaml_serde_num_kind_t = ocaml_serde_num_kind

(** C typedef alias. *)
type ocaml_serde_case_rule_t = ocaml_serde_case_rule

(** C typedef alias. *)
type ocaml_serde_field_kind_t = ocaml_serde_field_kind

(** C typedef alias. *)
type ocaml_serde_sql_dialect_t = ocaml_serde_sql_dialect

(** C typedef alias. *)
type ocaml_serde_sql_cell_kind_t = ocaml_serde_sql_cell_kind

