(** Zero-dependency OCaml 5.5 native FFI interface for ocaml_serde_c. *)

(** C enumeration constants. *)
module Ocaml_serde_error : sig
  (** Enumerator (OCAML_SERDE_OK). *)
  val ocaml_serde_ok : int

  (** Enumerator (OCAML_SERDE_ERROR_MEMORY). *)
  val ocaml_serde_error_memory : int

  (** Enumerator (OCAML_SERDE_ERROR_INVALID_ARGUMENT). *)
  val ocaml_serde_error_invalid_argument : int

  (** Enumerator (OCAML_SERDE_ERROR_IO). *)
  val ocaml_serde_error_io : int

  (** Enumerator (OCAML_SERDE_ERROR_SYSTEM). *)
  val ocaml_serde_error_system : int

  (** Enumerator (OCAML_SERDE_ERROR_NOT_FOUND). *)
  val ocaml_serde_error_not_found : int

  (** Enumerator (OCAML_SERDE_ERROR_PARSE). *)
  val ocaml_serde_error_parse : int

  (** Enumerator (OCAML_SERDE_ERROR_NOT_SUPPORTED). *)
  val ocaml_serde_error_not_supported : int

  (** Enumerator (OCAML_SERDE_ERROR_TYPE_MISMATCH). *)
  val ocaml_serde_error_type_mismatch : int

  (** Enumerator (OCAML_SERDE_ERROR_MISSING_FIELD). *)
  val ocaml_serde_error_missing_field : int

  (** Enumerator (OCAML_SERDE_ERROR_UNKNOWN_FIELD). *)
  val ocaml_serde_error_unknown_field : int

  (** Enumerator (OCAML_SERDE_ERROR_UNKNOWN_VARIANT). *)
  val ocaml_serde_error_unknown_variant : int

  (** Enumerator (OCAML_SERDE_ERROR_SKIPPED_VARIANT). *)
  val ocaml_serde_error_skipped_variant : int

  (** Enumerator (OCAML_SERDE_ERROR_OUT_OF_BOUNDS). *)
  val ocaml_serde_error_out_of_bounds : int

  (** Enumerator (OCAML_SERDE_ERROR_NUMERIC_OVERFLOW). *)
  val ocaml_serde_error_numeric_overflow : int

  (** Enumerator (OCAML_SERDE_ERROR_CONSTRAINT_VIOLATION). *)
  val ocaml_serde_error_constraint_violation : int

  (** Enumerator (OCAML_SERDE_ERROR_DUPLICATE_KEY). *)
  val ocaml_serde_error_duplicate_key : int

  (** Enumerator (OCAML_SERDE_ERROR_MAX_DEPTH). *)
  val ocaml_serde_error_max_depth : int

  (** Enumerator (OCAML_SERDE_ERROR_SCHEMA_VALIDATION). *)
  val ocaml_serde_error_schema_validation : int

  (** Enumerator (OCAML_SERDE_ERROR_PATCH_TEST_FAILED). *)
  val ocaml_serde_error_patch_test_failed : int

  (** Enumerator (OCAML_SERDE_ERROR_SQL_SYNTAX). *)
  val ocaml_serde_error_sql_syntax : int

  (** Enumerator (OCAML_SERDE_ERROR_SQL_CARDINALITY). *)
  val ocaml_serde_error_sql_cardinality : int

  (** Enumerator (OCAML_SERDE_ERROR_CLOSED_HANDLE). *)
  val ocaml_serde_error_closed_handle : int

  (** Enumerator (OCAML_SERDE_ERROR_INVALIDATED_HANDLE). *)
  val ocaml_serde_error_invalidated_handle : int

  (** Enumerator (OCAML_SERDE_ERROR_BORROWED_IMMUTABLE). *)
  val ocaml_serde_error_borrowed_immutable : int

  (** Enumerator (OCAML_SERDE_ERROR_BUFFER_TOO_SMALL). *)
  val ocaml_serde_error_buffer_too_small : int
end

(** Integer representation of (ocaml_serde_error). *)
type ocaml_serde_error = int

(** C typedef alias. *)
type ocaml_serde_error_t = ocaml_serde_error

(**  Converts an `ocaml_serde_error_t` code into a static NUL-terminated   descriptive string.
    @param err Input parameter.
    @return Operation result. *)
val ocaml_serde_error_to_string : int -> (string, int) result

(**  Maps an upstream `cdd_c_error_t` integer status code into the   corresponding `ocaml_serde_error_t` enumerator.
    @param cdd_err Input parameter.
    @return Operation result. *)
val ocaml_serde_error_from_cdd : int32 -> (int, int) result

(**  Schedules a deterministic allocation failure on the `step`-th future   allocation (`<= 0` disables fault injection).
    @param step Input parameter.
    @return Operation result. *)
val ocaml_serde_test_set_fail_alloc_at : int32 -> (unit, int) result

(**  Disables OOM fault injection and reports currently live internal heap   blocks allocated through the `ocaml-serde` / `cdd-c` tracked allocator.
    @param () Unit argument.
    @return Operation result. *)
val ocaml_serde_test_reset_alloc : unit -> (int64, int) result

(**  Frees a C heap string or byte buffer returned by an `ocaml-serde` FFI   serializer when called directly from C or `ctypes`.
    @param ptr_ Input parameter.
    @return Operation result. *)
val ocaml_serde_free_cstring : string -> (unit, int) result

(**  Queries the static semantic version string of `ocaml-serde`.
    @param () Unit argument.
    @return Operation result. *)
val ocaml_serde_version : unit -> (string, int) result

(**  Opaque ref-counted & epoch-checked handle to a `JSON_Value` node. *)
type ocaml_serde_node = external "cdd_ocaml_ocaml_serde_node"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_node).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val ocaml_serde_node_of_ptr : nativeint -> ocaml_serde_node

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_node).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val ocaml_serde_node_to_ptr : ocaml_serde_node -> nativeint

(** Checks whether opaque handle (ocaml_serde_node) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val ocaml_serde_node_is_valid : ocaml_serde_node -> bool

(**  Typedef alias for opaque `JSON_Value` node handle. *)
type ocaml_serde_node_t = ocaml_serde_node

(**  Releases an `ocaml_serde_node_t` handle and decrements its root   envelope reference count.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_close : ocaml_serde_node -> (unit, int) result

(**  Allocates a new mutable `null` JSON DOM node.
    @param () Unit argument.
    @return Operation result. *)
val ocaml_serde_node_new_null : unit -> (ocaml_serde_node, int) result

(**  Allocates a new mutable boolean JSON DOM node.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_node_new_bool : int32 -> (ocaml_serde_node, int) result

(**  Allocates a new mutable IEEE-754 finite `double` JSON DOM node   (rejecting `NaN` and `Infinity` with `NUMERIC_OVERFLOW`).
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_node_new_float : float -> (ocaml_serde_node, int) result

(**  Allocates a new mutable lossless `int64_t` JSON DOM node.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_node_new_i64 : int64 -> (ocaml_serde_node, int) result

(**  Allocates a new mutable lossless `uint64_t` JSON DOM node.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_node_new_u64 : int64 -> (ocaml_serde_node, int) result

(** Foreign C struct binding. *)
type ocaml_serde_i128_pod = {
  i128_low : int64;  (**  Lower unsigned 64 bits. *)
  i128_high : int64;  (**  Upper two's-complement signed 64 bits. *)
}

(** Queries host C `sizeof(struct ocaml_serde_i128_pod)` in bytes.
    @param () Unit argument.
    @return Size of `struct ocaml_serde_i128_pod` in bytes. *)
val sizeof_ocaml_serde_i128_pod : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_i128_pod, i128_low)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `i128_low`. *)
val offsetof_ocaml_serde_i128_pod_i128_low : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_i128_pod, i128_high)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `i128_high`. *)
val offsetof_ocaml_serde_i128_pod_i128_high : unit -> int

(**  Typedef alias for signed 128-bit POD struct. *)
type ocaml_serde_i128_pod_t = ocaml_serde_i128_pod

(**  Allocates a new mutable lossless signed 128-bit integer DOM node.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_node_new_i128 : ocaml_serde_i128_pod -> (ocaml_serde_node, int) result

(** Foreign C struct binding. *)
type ocaml_serde_u128_pod = {
  u128_low : int64;  (**  Lower unsigned 64 bits. *)
  u128_high : int64;  (**  Upper unsigned 64 bits. *)
}

(** Queries host C `sizeof(struct ocaml_serde_u128_pod)` in bytes.
    @param () Unit argument.
    @return Size of `struct ocaml_serde_u128_pod` in bytes. *)
val sizeof_ocaml_serde_u128_pod : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_u128_pod, u128_low)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `u128_low`. *)
val offsetof_ocaml_serde_u128_pod_u128_low : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_u128_pod, u128_high)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `u128_high`. *)
val offsetof_ocaml_serde_u128_pod_u128_high : unit -> int

(**  Typedef alias for unsigned 128-bit POD struct. *)
type ocaml_serde_u128_pod_t = ocaml_serde_u128_pod

(**  Allocates a new mutable lossless unsigned 128-bit integer DOM node.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_node_new_u128 : ocaml_serde_u128_pod -> (ocaml_serde_node, int) result

(**  Allocates a new mutable JSON number node preserving an exact decimal   or arbitrary-precision numeric lexeme string.
    @param lexeme Input parameter.
    @return Operation result. *)
val ocaml_serde_node_new_raw_number : string -> (ocaml_serde_node, int) result

(**  Allocates a new mutable binary-safe JSON string node (preserving   embedded NUL bytes).
    @param bytes Input parameter.
    @param len Input parameter.
    @return Operation result. *)
val ocaml_serde_node_new_bytes : bytes -> int -> (ocaml_serde_node, int) result

(**  Allocates a new mutable empty JSON object node.
    @param () Unit argument.
    @return Operation result. *)
val ocaml_serde_node_new_object : unit -> (ocaml_serde_node, int) result

(**  Allocates a new mutable empty JSON array node.
    @param () Unit argument.
    @return Operation result. *)
val ocaml_serde_node_new_array : unit -> (ocaml_serde_node, int) result

(**  Deep-copies any live DOM node into an independent owned mutable root.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_deep_copy : ocaml_serde_node -> (ocaml_serde_node, int) result

(**  Tests structural equality of two live JSON DOM nodes.
    @param a Input parameter.
    @param b Input parameter.
    @return Operation result. *)
val ocaml_serde_node_equals : ocaml_serde_node -> ocaml_serde_node -> (int32, int) result

(**  Queries the runtime JSON value kind (`ocaml_serde_json_kind_t`) of a   DOM node.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_get_kind : ocaml_serde_node -> (int32, int) result

(**  Queries the numeric storage subtype (`ocaml_serde_num_kind_t`) of a   JSON number node.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_get_num_kind : ocaml_serde_node -> (int32, int) result

(**  Reads a boolean value from a JSON boolean DOM node.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_get_bool : ocaml_serde_node -> (int32, int) result

(**  Reads an IEEE-754 `double` from a JSON number DOM node.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_get_float : ocaml_serde_node -> (float, int) result

(**  Reads a lossless `int64_t` from a JSON number DOM node.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_get_i64 : ocaml_serde_node -> (int64, int) result

(**  Reads a lossless `uint64_t` from a JSON number DOM node.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_get_u64 : ocaml_serde_node -> (int64, int) result

(**  Reads a lossless signed 128-bit integer from a JSON number DOM node.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_get_i128 : ocaml_serde_node -> (ocaml_serde_i128_pod, int) result

(**  Reads a lossless unsigned 128-bit integer from a JSON number DOM node.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_get_u128 : ocaml_serde_node -> (ocaml_serde_u128_pod, int) result

(**  Reads the exact raw numeric lexeme string of a JSON number DOM node.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_get_raw_number : ocaml_serde_node -> (string, int) result

(**  Reads binary-safe string bytes (preserving embedded NULs) from a JSON   string DOM node.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_get_bytes : ocaml_serde_node -> (bytes, int) result

(** Foreign C struct binding. *)
type ocaml_serde_loc_pod = {
  loc_line : int64;  (**  1-based source line number (`0` for synthetic nodes). *)
  loc_column : int64;  (**  1-based source column number (`0` for synthetic nodes). *)
  loc_byte_offset : int64;  (**  0-based byte offset from start of input buffer. *)
}

(** Queries host C `sizeof(struct ocaml_serde_loc_pod)` in bytes.
    @param () Unit argument.
    @return Size of `struct ocaml_serde_loc_pod` in bytes. *)
val sizeof_ocaml_serde_loc_pod : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_loc_pod, loc_line)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `loc_line`. *)
val offsetof_ocaml_serde_loc_pod_loc_line : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_loc_pod, loc_column)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `loc_column`. *)
val offsetof_ocaml_serde_loc_pod_loc_column : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_loc_pod, loc_byte_offset)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `loc_byte_offset`. *)
val offsetof_ocaml_serde_loc_pod_loc_byte_offset : unit -> int

(**  Typedef alias for DOM node source location POD struct. *)
type ocaml_serde_loc_pod_t = ocaml_serde_loc_pod

(**  Queries the 1-based line, column, and byte offset of a parsed DOM   node.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_get_location : ocaml_serde_node -> (ocaml_serde_loc_pod, int) result

(**  Opaque ref-counted & epoch-checked handle to a `JSON_Object`. *)
type ocaml_serde_obj = external "cdd_ocaml_ocaml_serde_obj"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_obj).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val ocaml_serde_obj_of_ptr : nativeint -> ocaml_serde_obj

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_obj).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val ocaml_serde_obj_to_ptr : ocaml_serde_obj -> nativeint

(** Checks whether opaque handle (ocaml_serde_obj) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val ocaml_serde_obj_is_valid : ocaml_serde_obj -> bool

(**  Typedef alias for opaque `JSON_Object` handle. *)
type ocaml_serde_obj_t = ocaml_serde_obj

(**  Obtains a ref-counted `ocaml_serde_obj_t` view of a JSON object node.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_as_object : ocaml_serde_node -> (ocaml_serde_obj, int) result

(**  Opaque ref-counted & epoch-checked handle to a `JSON_Array`. *)
type ocaml_serde_arr = external "cdd_ocaml_ocaml_serde_arr"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_arr).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val ocaml_serde_arr_of_ptr : nativeint -> ocaml_serde_arr

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_arr).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val ocaml_serde_arr_to_ptr : ocaml_serde_arr -> nativeint

(** Checks whether opaque handle (ocaml_serde_arr) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val ocaml_serde_arr_is_valid : ocaml_serde_arr -> bool

(**  Typedef alias for opaque `JSON_Array` handle. *)
type ocaml_serde_arr_t = ocaml_serde_arr

(**  Obtains a ref-counted `ocaml_serde_arr_t` view of a JSON array node.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_as_array : ocaml_serde_node -> (ocaml_serde_arr, int) result

(**  Takes ownership of an external `JSON_Value ` pointer (`uintptr_t`)   without copying (`c-rest-framework` zero-copy import).
    @param raw_json_value Input parameter.
    @return Operation result. *)
val ocaml_serde_node_take_ptr : nativeint -> (ocaml_serde_node, int) result

(**  Borrows an external `JSON_Value ` pointer (`uintptr_t`) without   taking ownership (frees neither on `close` nor on GC finalization).
    @param raw_json_value Input parameter.
    @param writable Input parameter.
    @return Operation result. *)
val ocaml_serde_node_borrow_ptr : nativeint -> int32 -> (ocaml_serde_node, int) result

(**  Transfers ownership of a root owned `JSON_Value ` out of `node`,   invalidating `node` and any outstanding child handles.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_into_ptr : ocaml_serde_node -> (nativeint, int) result

(**  Inspects the underlying `JSON_Value ` address without transferring   ownership.
    @param node Input parameter.
    @return Operation result. *)
val ocaml_serde_node_as_ptr : ocaml_serde_node -> (nativeint, int) result

(**  Releases an `ocaml_serde_obj_t` handle and decrements its root ref.
    @param obj Input parameter.
    @return Operation result. *)
val ocaml_serde_obj_close : ocaml_serde_obj -> (unit, int) result

(**  Wraps an `ocaml_serde_obj_t` back into a ref-counted   `ocaml_serde_node_t`.
    @param obj Input parameter.
    @return Operation result. *)
val ocaml_serde_obj_to_node : ocaml_serde_obj -> (ocaml_serde_node, int) result

(**  Queries the number of key-value pairs in a JSON object.
    @param obj Input parameter.
    @return Operation result. *)
val ocaml_serde_obj_count : ocaml_serde_obj -> (int, int) result

(**  Retrieves the member key and child node at 0-based insertion index   `idx`.
    @param obj Input parameter.
    @param idx Input parameter.
    @return Operation result. *)
val ocaml_serde_obj_entry_at : ocaml_serde_obj -> int -> ((string * ocaml_serde_node), int) result

(**  Checks whether `key` (or dot-separated path when `use_dot != 0`)   exists in `obj`.
    @param obj Input parameter.
    @param key Input parameter.
    @param use_dot Input parameter.
    @return Operation result. *)
val ocaml_serde_obj_has : ocaml_serde_obj -> string -> int32 -> (int32, int) result

(**  Looks up a child node by `key` (or dot path when `use_dot != 0`).
    @param obj Input parameter.
    @param key Input parameter.
    @param use_dot Input parameter.
    @return Operation result. *)
val ocaml_serde_obj_get : ocaml_serde_obj -> string -> int32 -> (ocaml_serde_node, int) result

(**  Sets or replaces a property on `obj` with a deep copy of `val` (or   along a dot path when `use_dot != 0`), bumping epoch if an existing key is   replaced.
    @param obj Input parameter.
    @param key Input parameter.
    @param use_dot Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_obj_set : ocaml_serde_obj -> string -> int32 -> ocaml_serde_node -> (unit, int) result

(**  Removes a property (or dot path when `use_dot != 0`) from `obj` and   increments the root mutation epoch.
    @param obj Input parameter.
    @param key Input parameter.
    @param use_dot Input parameter.
    @return Operation result. *)
val ocaml_serde_obj_remove : ocaml_serde_obj -> string -> int32 -> (unit, int) result

(**  Removes all entries from `obj` and increments root mutation epoch.
    @param obj Input parameter.
    @return Operation result. *)
val ocaml_serde_obj_clear : ocaml_serde_obj -> (unit, int) result

(**  Releases an `ocaml_serde_arr_t` handle and decrements its root ref.
    @param arr Input parameter.
    @return Operation result. *)
val ocaml_serde_arr_close : ocaml_serde_arr -> (unit, int) result

(**  Wraps an `ocaml_serde_arr_t` back into a ref-counted   `ocaml_serde_node_t`.
    @param arr Input parameter.
    @return Operation result. *)
val ocaml_serde_arr_to_node : ocaml_serde_arr -> (ocaml_serde_node, int) result

(**  Queries the element count of a JSON array.
    @param arr Input parameter.
    @return Operation result. *)
val ocaml_serde_arr_count : ocaml_serde_arr -> (int, int) result

(**  Retrieves a ref-counted child node at 0-based index `idx`.
    @param arr Input parameter.
    @param idx Input parameter.
    @return Operation result. *)
val ocaml_serde_arr_get : ocaml_serde_arr -> int -> (ocaml_serde_node, int) result

(**  Appends a deep copy of `val` to the end of `arr`.
    @param arr Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_arr_append : ocaml_serde_arr -> ocaml_serde_node -> (unit, int) result

(**  Inserts a deep copy of `val` at index `idx` (`0 <= idx <= count`).
    @param arr Input parameter.
    @param idx Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_arr_insert : ocaml_serde_arr -> int -> ocaml_serde_node -> (unit, int) result

(**  Replaces element `idx` with a deep copy of `val` and increments root   mutation epoch.
    @param arr Input parameter.
    @param idx Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_arr_replace : ocaml_serde_arr -> int -> ocaml_serde_node -> (unit, int) result

(**  Removes element `idx` from `arr` and increments root mutation epoch.
    @param arr Input parameter.
    @param idx Input parameter.
    @return Operation result. *)
val ocaml_serde_arr_remove : ocaml_serde_arr -> int -> (unit, int) result

(**  Clears all elements from `arr` and increments root mutation epoch.
    @param arr Input parameter.
    @return Operation result. *)
val ocaml_serde_arr_clear : ocaml_serde_arr -> (unit, int) result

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
val sizeof_ocaml_serde_parse_opts_pod : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_parse_opts_pod, po_allow_comments)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `po_allow_comments`. *)
val offsetof_ocaml_serde_parse_opts_pod_po_allow_comments : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_parse_opts_pod, po_allow_trailing_commas)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `po_allow_trailing_commas`. *)
val offsetof_ocaml_serde_parse_opts_pod_po_allow_trailing_commas : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_parse_opts_pod, po_reject_duplicate_keys)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `po_reject_duplicate_keys`. *)
val offsetof_ocaml_serde_parse_opts_pod_po_reject_duplicate_keys : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_parse_opts_pod, po_max_depth)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `po_max_depth`. *)
val offsetof_ocaml_serde_parse_opts_pod_po_max_depth : unit -> int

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
val sizeof_ocaml_serde_parse_err_pod : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_parse_err_pod, pe_line)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `pe_line`. *)
val offsetof_ocaml_serde_parse_err_pod_pe_line : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_parse_err_pod, pe_column)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `pe_column`. *)
val offsetof_ocaml_serde_parse_err_pod_pe_column : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_parse_err_pod, pe_byte_offset)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `pe_byte_offset`. *)
val offsetof_ocaml_serde_parse_err_pod_pe_byte_offset : unit -> int

(**  Typedef alias for JSON parse error location POD struct. *)
type ocaml_serde_parse_err_pod_t = ocaml_serde_parse_err_pod

(**  Parses a byte slice of UTF-8 JSON / JSONC using `opts` and populates   structured error coordinates in `out_err` when parsing fails (`pe_line == 0`   on success; returns `OCAML_SERDE_OK` with `out_err` when `out_node` succeeds,   or specific parse/depth/duplicate-key error on failure).
    @param bytes Input parameter.
    @param len Input parameter.
    @param opts Input parameter.
    @return Operation result. *)
val ocaml_serde_json_parse_slice : bytes -> int -> ocaml_serde_parse_opts_pod -> ((ocaml_serde_node * ocaml_serde_parse_err_pod), int) result

(**  Zero-copy Bigarray (`Bigstring`) byte element alias for OCaml 5.5. *)
type ocaml_serde_bigbytes_t = (int, Bigarray.int8_unsigned_elt, Bigarray.c_layout) Bigarray.Array1.t

(**  Parses a slice of a zero-copy OCaml `Bigstring` (`Bigarray.Array1`)   while releasing the OCaml 5 runtime domain lock.
    @param bigbuf Input parameter.
    @param offset Input parameter.
    @param len Input parameter.
    @param opts Input parameter.
    @return Operation result. *)
val ocaml_serde_json_parse_bigstring : (int, Bigarray.int8_unsigned_elt, Bigarray.c_layout) Bigarray.Array1.t -> int -> int -> ocaml_serde_parse_opts_pod -> ((ocaml_serde_node * ocaml_serde_parse_err_pod), int) result

(**  Parses a JSON file directly from disk while releasing the OCaml 5   domain lock.
    @param path Input parameter.
    @param opts Input parameter.
    @return Operation result. *)
val ocaml_serde_json_parse_file : string -> ocaml_serde_parse_opts_pod -> (ocaml_serde_node, int) result

(**  Serializes a JSON DOM node to a heap-allocated UTF-8 string in   compact (`mode = 0`), pretty (`mode = 1`), or RFC 8785 JCS canonical   (`mode = 2`) format.
    @param node Input parameter.
    @param mode Input parameter.
    @return Operation result. *)
val ocaml_serde_json_serialize : ocaml_serde_node -> int32 -> (string, int) result

(**  Serializes a JSON DOM node directly into a caller-supplied zero-copy   `Bigstring` slice (`bigbuf + offset`, capacity `cap`) while releasing the   OCaml 5 domain lock.
    @param node Input parameter.
    @param mode Input parameter.
    @param bigbuf Input parameter.
    @param offset Input parameter.
    @param cap Input parameter.
    @return Operation result. *)
val ocaml_serde_json_serialize_bigstring : ocaml_serde_node -> int32 -> (int, Bigarray.int8_unsigned_elt, Bigarray.c_layout) Bigarray.Array1.t -> int -> int -> (int, int) result

(**  Writes a JSON DOM node to a filesystem path while releasing the OCaml   5 domain lock.
    @param node Input parameter.
    @param path Input parameter.
    @param pretty Input parameter.
    @return Operation result. *)
val ocaml_serde_json_write_file : ocaml_serde_node -> string -> int32 -> (unit, int) result

(**  Escapes a single raw string token into an RFC 6901 reference token   (`~` -> `~0`, `/` -> `~1`).
    @param token Input parameter.
    @return Operation result. *)
val ocaml_serde_pointer_escape : string -> (string, int) result

(**  Unescapes a single RFC 6901 reference token (`~1` -> `/`, `~0` ->   `~`).
    @param escaped Input parameter.
    @return Operation result. *)
val ocaml_serde_pointer_unescape : string -> (string, int) result

(**  Evaluates an RFC 6901 JSON Pointer against `root` and returns a   ref-counted handle to the matched node.
    @param root Input parameter.
    @param pointer Input parameter.
    @return Operation result. *)
val ocaml_serde_pointer_get : ocaml_serde_node -> string -> (ocaml_serde_node, int) result

(**  Sets or inserts a deep copy of `val` at `pointer` inside mutable   `root`, bumping mutation epoch.
    @param root Input parameter.
    @param pointer Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_pointer_set : ocaml_serde_node -> string -> ocaml_serde_node -> (unit, int) result

(**  Removes the target of `pointer` from mutable `root`, bumping mutation   epoch.
    @param root Input parameter.
    @param pointer Input parameter.
    @return Operation result. *)
val ocaml_serde_pointer_remove : ocaml_serde_node -> string -> (unit, int) result

(**  Evaluates an RFC 9535 JSONPath query (`$...`) against `root` and   returns a newly allocated owned JSON array node containing deep copies of all   matched nodes.
    @param root Input parameter.
    @param expr Input parameter.
    @return Operation result. *)
val ocaml_serde_jsonpath_query : ocaml_serde_node -> string -> (ocaml_serde_node, int) result

(**  Applies an RFC 7396 JSON Merge Patch `patch` to `target`, returning a   newly allocated patched DOM tree without mutating `target`.
    @param target Input parameter.
    @param patch Input parameter.
    @return Operation result. *)
val ocaml_serde_merge_patch : ocaml_serde_node -> ocaml_serde_node -> (ocaml_serde_node, int) result

(**  Computes an RFC 6902 JSON Patch array transforming `src` into `dst`.
    @param src Input parameter.
    @param dst Input parameter.
    @return Operation result. *)
val ocaml_serde_diff_json_patch : ocaml_serde_node -> ocaml_serde_node -> (ocaml_serde_node, int) result

(**  Applies an RFC 6902 JSON Patch array `patch_arr` to `doc`, returning   a newly allocated patched DOM tree (or `PATCH_TEST_FAILED` if a `test` op   fails).
    @param doc Input parameter.
    @param patch_arr Input parameter.
    @return Operation result. *)
val ocaml_serde_apply_json_patch : ocaml_serde_node -> ocaml_serde_node -> (ocaml_serde_node, int) result

(**  Validates `instance` against a JSON Schema Draft 2020-12 / OpenAPI 3.2   `schema` DOM node (`JSONObject` or `JSONBoolean`).
    @param schema Input parameter.
    @param instance Input parameter.
    @return Operation result. *)
val ocaml_serde_schema_validate : ocaml_serde_node -> ocaml_serde_node -> (unit, int) result

(**  Parses a single NDJSON line (ignoring trailing `\r`/`\n`) into an   owned DOM node.
    @param line Input parameter.
    @return Operation result. *)
val ocaml_serde_ndjson_parse_line : string -> (ocaml_serde_node, int) result

(**  Parses a multi-line NDJSON document (skipping blank lines) into a JSON   array DOM node.
    @param ndjson_text Input parameter.
    @return Operation result. *)
val ocaml_serde_ndjson_parse_all : string -> (ocaml_serde_node, int) result

(**  Serializes a JSON array DOM node into a `\n`-delimited NDJSON string.
    @param arr_node Input parameter.
    @return Operation result. *)
val ocaml_serde_ndjson_serialize : ocaml_serde_node -> (string, int) result

(**  Opaque handle to an incremental non-blocking `cdd_json_push_parser`. *)
type ocaml_serde_push = external "cdd_ocaml_ocaml_serde_push"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_push).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val ocaml_serde_push_of_ptr : nativeint -> ocaml_serde_push

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_push).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val ocaml_serde_push_to_ptr : ocaml_serde_push -> nativeint

(** Checks whether opaque handle (ocaml_serde_push) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val ocaml_serde_push_is_valid : ocaml_serde_push -> bool

(**  Typedef alias for opaque incremental push parser handle. *)
type ocaml_serde_push_t = ocaml_serde_push

(**  Allocates and initializes an incremental non-blocking push JSON   parser.
    @param () Unit argument.
    @return Operation result. *)
val ocaml_serde_push_new : unit -> (ocaml_serde_push, int) result

(**  Releases an `ocaml_serde_push_t` handle and its internal buffer.
    @param push Input parameter.
    @return Operation result. *)
val ocaml_serde_push_close : ocaml_serde_push -> (unit, int) result

(**  Feeds a chunk of UTF-8 JSON bytes into an active push parser.
    @param push Input parameter.
    @param chunk Input parameter.
    @param len Input parameter.
    @return Operation result. *)
val ocaml_serde_push_feed : ocaml_serde_push -> bytes -> int -> (unit, int) result

(**  Queries current buffered byte length and container depth of `push`.
    @param push Input parameter.
    @return Operation result. *)
val ocaml_serde_push_status : ocaml_serde_push -> ((int * int32), int) result

(**  Finalizes an incremental push parser, returning the parsed root DOM   node and resetting the push buffer for reuse.
    @param push Input parameter.
    @return Operation result. *)
val ocaml_serde_push_finish : ocaml_serde_push -> (ocaml_serde_node, int) result

(**  Parses a case-rule name (`"snake_case"`, `"camelCase"`,   `"PascalCase"`,   `"SCREAMING_SNAKE_CASE"`, `"kebab-case"`, `"SCREAMING-KEBAB-CASE"`,   `"Train-Case"`, `"lowercase"`, `"UPPERCASE"`, `"none"`) into   `ocaml_serde_case_rule_t`.
    @param rule_str Input parameter.
    @return Operation result. *)
val ocaml_serde_case_parse : string -> (int32, int) result

(**  Returns the canonical string spelling of a case rule tag.
    @param rule Input parameter.
    @return Operation result. *)
val ocaml_serde_case_to_string : int32 -> (string, int) result

(**  Rewrites `ident` according to `rule` via `cdd_serde_transform_case`.
    @param ident Input parameter.
    @param rule Input parameter.
    @return Operation result. *)
val ocaml_serde_case_transform : string -> int32 -> (string, int) result

(**  Replaces all occurrences of non-empty `from_pat` with `to_pat` in   `input` via `cdd_serde_replace_str`.
    @param input Input parameter.
    @param from_pat Input parameter.
    @param to_pat Input parameter.
    @return Operation result. *)
val ocaml_serde_str_replace : string -> string -> string -> (string, int) result

(**  Opaque handle to a dynamic or static `cdd_enum_info` descriptor. *)
type ocaml_serde_enum_meta = external "cdd_ocaml_ocaml_serde_enum_meta"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_enum_meta).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val ocaml_serde_enum_meta_of_ptr : nativeint -> ocaml_serde_enum_meta

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_enum_meta).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val ocaml_serde_enum_meta_to_ptr : ocaml_serde_enum_meta -> nativeint

(** Checks whether opaque handle (ocaml_serde_enum_meta) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val ocaml_serde_enum_meta_is_valid : ocaml_serde_enum_meta -> bool

(**  Typedef alias for opaque enum reflection descriptor handle. *)
type ocaml_serde_enum_meta_t = ocaml_serde_enum_meta

(**  Allocates a dynamic `cdd_enum_info` builder handle with container-wide   `rename_all` case rule.
    @param name Input parameter.
    @param rename_all_rule Input parameter.
    @return Operation result. *)
val ocaml_serde_enum_meta_new : string -> int32 -> (ocaml_serde_enum_meta, int) result

(**  Releases an `ocaml_serde_enum_meta_t` handle.
    @param meta Input parameter.
    @return Operation result. *)
val ocaml_serde_enum_meta_close : ocaml_serde_enum_meta -> (unit, int) result

(**  Appends a variant to an unsealed `ocaml_serde_enum_meta_t` builder.
    @param meta Input parameter.
    @param name Input parameter.
    @param wire_override Input parameter.
    @param int_val Input parameter.
    @param is_skip Input parameter.
    @param is_other Input parameter.
    @return Operation result. *)
val ocaml_serde_enum_meta_add_variant : ocaml_serde_enum_meta -> string -> string -> int32 -> int32 -> int32 -> (unit, int) result

(**  Appends an accepted deserialization alias to the variant at   `variant_idx` on an unsealed `ocaml_serde_enum_meta_t`.
    @param meta Input parameter.
    @param variant_idx Input parameter.
    @param alias Input parameter.
    @return Operation result. *)
val ocaml_serde_enum_meta_add_alias : ocaml_serde_enum_meta -> int -> string -> (unit, int) result

(**  Finalizes an `ocaml_serde_enum_meta_t` builder into a live immutable   `struct cdd_enum_info` table and optionally registers it globally when   `register_globally != 0`.
    @param meta Input parameter.
    @param register_globally Input parameter.
    @return Operation result. *)
val ocaml_serde_enum_meta_seal : ocaml_serde_enum_meta -> int32 -> (unit, int) result

(**  Wraps a static C `const struct cdd_enum_info ` pointer (or looks up   by registered `name` when `raw_enum_info_ptr == 0`) into a borrowed   `ocaml_serde_enum_meta_t` handle.
    @param raw_enum_info_ptr Input parameter.
    @param lookup_name Input parameter.
    @return Operation result. *)
val ocaml_serde_enum_meta_from_c : nativeint -> string -> (ocaml_serde_enum_meta, int) result

(**  Resolves an integer enum value `int_val` to its canonical wire string   (failing with `SKIPPED_VARIANT` if `skip != 0`, or `UNKNOWN_VARIANT`).
    @param meta Input parameter.
    @param int_val Input parameter.
    @return Operation result. *)
val ocaml_serde_enum_to_wire : ocaml_serde_enum_meta -> int32 -> (string, int) result

(**  Resolves a wire string (matching wire name, aliases, optional ASCII   `case_insensitive` fold, or `\@serde(other)` fallback) to its integer tag.
    @param meta Input parameter.
    @param wire_str Input parameter.
    @param case_insensitive Input parameter.
    @return Operation result. *)
val ocaml_serde_enum_of_wire : ocaml_serde_enum_meta -> string -> int32 -> ((int32 * int32), int) result

(**  Queries variant count and variant metadata at `idx` on a sealed enum.
    @param meta Input parameter.
    @param idx Input parameter.
    @return Operation result. *)
val ocaml_serde_enum_variant_info : ocaml_serde_enum_meta -> int -> ((int * string * int32 * int32), int) result

(**  Opaque handle to a dynamic or static `cdd_type_info` descriptor. *)
type ocaml_serde_type_meta = external "cdd_ocaml_ocaml_serde_type_meta"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_type_meta).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val ocaml_serde_type_meta_of_ptr : nativeint -> ocaml_serde_type_meta

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_type_meta).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val ocaml_serde_type_meta_to_ptr : ocaml_serde_type_meta -> nativeint

(** Checks whether opaque handle (ocaml_serde_type_meta) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val ocaml_serde_type_meta_is_valid : ocaml_serde_type_meta -> bool

(**  Typedef alias for opaque struct reflection descriptor handle. *)
type ocaml_serde_type_meta_t = ocaml_serde_type_meta

(**  Allocates a dynamic `cdd_type_info` builder handle. If `struct_size`   is `0`, offsets and total size are laid out automatically as fields are   added!
    @param name Input parameter.
    @param struct_size Input parameter.
    @param is_union Input parameter.
    @param tag_offset Input parameter.
    @return Operation result. *)
val ocaml_serde_type_meta_new : string -> int -> int32 -> int -> (ocaml_serde_type_meta, int) result

(**  Releases an `ocaml_serde_type_meta_t` handle.
    @param meta Input parameter.
    @return Operation result. *)
val ocaml_serde_type_meta_close : ocaml_serde_type_meta -> (unit, int) result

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
val sizeof_ocaml_serde_field_spec_pod : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_min_val)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_min_val`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_min_val : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_max_val)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_max_val`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_max_val : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_min_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_min_len`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_min_len : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_max_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_max_len`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_max_len : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_has_min)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_has_min`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_has_min : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_has_max)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_has_max`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_has_max : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_has_min_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_has_min_len`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_has_min_len : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_has_max_len)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_has_max_len`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_has_max_len : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_required)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_required`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_required : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_nullable)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_nullable`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_nullable : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_flatten)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_flatten`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_flatten : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_skip_ser)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_skip_ser`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_skip_ser : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_skip_de)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_skip_de`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_skip_de : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_exclusive_min)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_exclusive_min`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_exclusive_min : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_exclusive_max)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_exclusive_max`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_exclusive_max : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_field_spec_pod, fs_unique_items)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `fs_unique_items`. *)
val offsetof_ocaml_serde_field_spec_pod_fs_unique_items : unit -> int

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
val ocaml_serde_type_meta_add_field : ocaml_serde_type_meta -> string -> string -> string -> string -> string -> int32 -> int32 -> int -> int -> int -> ocaml_serde_field_spec_pod -> (unit, int) result

(**  Appends a deserialization alias to field `field_idx` on an unsealed   `ocaml_serde_type_meta_t`.
    @param meta Input parameter.
    @param field_idx Input parameter.
    @param alias Input parameter.
    @return Operation result. *)
val ocaml_serde_type_meta_add_alias : ocaml_serde_type_meta -> int -> string -> (unit, int) result

(**  Seals a dynamic `ocaml_serde_type_meta_t` into a live `struct   cdd_type_info` descriptor and optionally registers it in `cdd_reflect`.
    @param meta Input parameter.
    @param register_globally Input parameter.
    @return Operation result. *)
val ocaml_serde_type_meta_seal : ocaml_serde_type_meta -> int32 -> (unit, int) result

(**  Wraps a static C `const struct cdd_type_info ` pointer (or looks up   by registered `lookup_name` when `raw_type_info_ptr == 0`) into a borrowed   `ocaml_serde_type_meta_t` handle.
    @param raw_type_info_ptr Input parameter.
    @param lookup_name Input parameter.
    @return Operation result. *)
val ocaml_serde_type_meta_from_c : nativeint -> string -> (ocaml_serde_type_meta, int) result

(**  Queries struct name, byte size, and field count of a sealed   `type_meta`.
    @param meta Input parameter.
    @return Operation result. *)
val ocaml_serde_type_meta_info : ocaml_serde_type_meta -> ((string * int * int), int) result

(**  Emits a Draft 2020-12 / OpenAPI 3.2 JSON Schema string for `meta` via   `cdd_reflect_to_json_schema`.
    @param meta Input parameter.
    @return Operation result. *)
val ocaml_serde_type_meta_json_schema : ocaml_serde_type_meta -> (string, int) result

(**  Opaque handle owning/borrowing a live reflected C struct instance. *)
type ocaml_serde_c_inst = external "cdd_ocaml_ocaml_serde_c_inst"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_c_inst).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val ocaml_serde_c_inst_of_ptr : nativeint -> ocaml_serde_c_inst

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_c_inst).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val ocaml_serde_c_inst_to_ptr : ocaml_serde_c_inst -> nativeint

(** Checks whether opaque handle (ocaml_serde_c_inst) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val ocaml_serde_c_inst_is_valid : ocaml_serde_c_inst -> bool

(**  Typedef alias for opaque reflected C struct instance handle. *)
type ocaml_serde_c_inst_t = ocaml_serde_c_inst

(**  Allocates a default-initialized reflected C struct instance from   `meta` via `cdd_reflect_struct_default`.
    @param meta Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_new : ocaml_serde_type_meta -> (ocaml_serde_c_inst, int) result

(**  Releases an `ocaml_serde_c_inst_t` handle (running   `cdd_reflect_struct_cleanup` + freeing struct memory when owned).
    @param inst Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_close : ocaml_serde_c_inst -> (unit, int) result

(**  Imports a raw C struct pointer (`uintptr_t`) as an owned (`take != 0`)   or borrowed (`take == 0`) `ocaml_serde_c_inst_t` handle.
    @param meta Input parameter.
    @param raw_struct_ptr Input parameter.
    @param take Input parameter.
    @param writable Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_from_ptr : ocaml_serde_type_meta -> nativeint -> int32 -> int32 -> (ocaml_serde_c_inst, int) result

(**  Queries the raw C struct address (`uintptr_t`) of `inst`.
    @param inst Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_as_ptr : ocaml_serde_c_inst -> (nativeint, int) result

(**  Deep-copies `inst` via `cdd_reflect_struct_deepcopy`.
    @param inst Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_deepcopy : ocaml_serde_c_inst -> (ocaml_serde_c_inst, int) result

(**  Tests structural equality of two reflected C struct instances via   `cdd_reflect_struct_eq`.
    @param a Input parameter.
    @param b Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_equals : ocaml_serde_c_inst -> ocaml_serde_c_inst -> (int32, int) result

(**  Validates all fields of `inst` against their `cdd_field_info`   constraints via `cdd_reflect_validate`.
    @param inst Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_validate : ocaml_serde_c_inst -> (unit, int) result

(**  Reads a signed 64-bit integer (or widened narrower int / enum / bool)   at nested path or field name `path` on `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_get_i64 : ocaml_serde_c_inst -> string -> (int64, int) result

(**  Writes a signed 64-bit integer (or narrower int / enum / bool) at   `path` on mutable `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_set_i64 : ocaml_serde_c_inst -> string -> int64 -> (unit, int) result

(**  Reads a boolean (`0` or `1`) at `path` on `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_get_bool : ocaml_serde_c_inst -> string -> (int32, int) result

(**  Writes a boolean (`0` or `1`) at `path` on mutable `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_set_bool : ocaml_serde_c_inst -> string -> int32 -> (unit, int) result

(**  Reads a `double` at `path` on `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_get_double : ocaml_serde_c_inst -> string -> (float, int) result

(**  Writes a finite `double` at `path` on mutable `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_set_double : ocaml_serde_c_inst -> string -> float -> (unit, int) result

(**  Reads a nullable `char ` string field at `path` on `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_get_string : ocaml_serde_c_inst -> string -> ((int32 * string), int) result

(**  Writes a `char ` string field (or `NULL` when `is_null != 0`) at   `path` on mutable `inst`.
    @param inst Input parameter.
    @param path Input parameter.
    @param is_null Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_set_string : ocaml_serde_c_inst -> string -> int32 -> string -> (unit, int) result

(**  Serializes `inst` directly into a newly allocated JSON object DOM node   via `cdd_reflect_to_json_object` (zero JSON text parsing!).
    @param inst Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_to_dom : ocaml_serde_c_inst -> (ocaml_serde_node, int) result

(**  Hydrates a newly allocated C struct instance of `meta` directly from   a JSON object DOM node via `cdd_reflect_from_json_object` (zero JSON text!).
    @param meta Input parameter.
    @param dom_node Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_from_dom : ocaml_serde_type_meta -> ocaml_serde_node -> (ocaml_serde_c_inst, int) result

(**  Serializes `inst` to a compact JSON string (`format = 0`) or   `application/x-www-form-urlencoded` string (`format = 1`).
    @param inst Input parameter.
    @param format Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_serialize : ocaml_serde_c_inst -> int32 -> (string, int) result

(**  Deserializes a JSON string (`format = 0`), `x-www-form-urlencoded`   string (`format = 1`), or `\n`-separated CLI argument list (`format = 2`)   into a newly allocated C struct instance of `meta`.
    @param meta Input parameter.
    @param format Input parameter.
    @param wire_input Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_deserialize : ocaml_serde_type_meta -> int32 -> string -> (ocaml_serde_c_inst, int) result

(**  Computes an RFC 7396 Merge Patch JSON string transforming `src` into   `dst` via `cdd_reflect_merge_patch`.
    @param src Input parameter.
    @param dst Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_diff_merge : ocaml_serde_c_inst -> ocaml_serde_c_inst -> (string, int) result

(**  Applies an RFC 7396 Merge Patch (`is_json_patch = 0`) or RFC 6902 JSON   Patch (`is_json_patch = 1`) onto mutable `inst` in place.
    @param inst Input parameter.
    @param is_json_patch Input parameter.
    @param patch_json Input parameter.
    @return Operation result. *)
val ocaml_serde_c_inst_apply_patch : ocaml_serde_c_inst -> int32 -> string -> (unit, int) result

(**  Quotes a SQL table or column identifier safely for `dialect` (`"id"`   with doubled `""` for SQLite/Postgres/Db2/ODBC, `` `id` `` with doubled   `` `` `` for MySQL).
    @param dialect Input parameter.
    @param ident Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_quote_ident : int32 -> string -> (string, int) result

(**  Formats a 1-based parameter placeholder for `dialect` (`$1..$N` on   `POSTGRES`, `?` on `SQLITE`/`MYSQL`/`DB2`/`ODBC`).
    @param dialect Input parameter.
    @param param_index_1based Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_placeholder : int32 -> int32 -> (string, int) result

(**  Encodes a JSON array DOM node of scalars/nulls into a PostgreSQL text   array wire literal (`as_array_ctor == 0`) or `ARRAY\[...\]` SQL expression   (`as_array_ctor != 0`).
    @param json_arr Input parameter.
    @param as_array_ctor Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_pg_array_encode : ocaml_serde_node -> int32 -> (string, int) result

(**  Parses a PostgreSQL text array wire literal or `ARRAY\[...\]` SQL   expression into a JSON array DOM node of strings / numbers / booleans /   nulls (forcing all non-NULL elements to JSON strings when `string_mode !=   0`).
    @param pg_wire Input parameter.
    @param string_mode Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_pg_array_decode : string -> int32 -> (ocaml_serde_node, int) result

(**  Synthesizes a dialect-specific `CREATE TABLE` DDL statement from a   sealed `ocaml_serde_type_meta_t` schema.
    @param dialect Input parameter.
    @param table_name Input parameter.
    @param pk_column Input parameter.
    @param if_not_exists Input parameter.
    @param meta Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_emit_create_table : int32 -> string -> string -> int32 -> ocaml_serde_type_meta -> (string, int) result

(**  Parses a SQL `CREATE TABLE` DDL statement into a sealed dynamic   `ocaml_serde_type_meta_t` schema and extracts the unquoted table and primary   key column names.
    @param ddl_sql Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_parse_create_table : string -> ((string * string * ocaml_serde_type_meta), int) result

(**  Opaque handle to a typed multi-row/multi-column SQL cell buffer. *)
type ocaml_serde_sql_buf = external "cdd_ocaml_ocaml_serde_sql_buf"

(** Wraps a raw C pointer address into opaque handle (ocaml_serde_sql_buf).
    @param ptr Raw C pointer address (`0n` for NULL).
    @return Boxed opaque handle. *)
val ocaml_serde_sql_buf_of_ptr : nativeint -> ocaml_serde_sql_buf

(** Extracts the raw C pointer address from opaque handle (ocaml_serde_sql_buf).
    @param h Opaque handle to inspect.
    @return Raw C pointer address (`0n` when closed/NULL). *)
val ocaml_serde_sql_buf_to_ptr : ocaml_serde_sql_buf -> nativeint

(** Checks whether opaque handle (ocaml_serde_sql_buf) points to a live C object.
    @param h Opaque handle to inspect.
    @return True when live and non-null, false when closed. *)
val ocaml_serde_sql_buf_is_valid : ocaml_serde_sql_buf -> bool

(**  Typedef alias for opaque SQL bind and hydration cell buffer. *)
type ocaml_serde_sql_buf_t = ocaml_serde_sql_buf

(**  Allocates a tabular `rows x cols` SQL cell buffer for rowset hydration   and parameterized DML binding.
    @param n_rows Input parameter.
    @param n_cols Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_buf_new : int -> int -> (ocaml_serde_sql_buf, int) result

(**  Releases an `ocaml_serde_sql_buf_t` handle and all owned cell bytes.
    @param buf Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_buf_close : ocaml_serde_sql_buf -> (unit, int) result

(**  Queries `(n_rows, n_cols)` dimensions of `buf`.
    @param buf Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_buf_dims : ocaml_serde_sql_buf -> ((int * int), int) result

(**  Sets the column identifier for column `col` (`0 <= col < n_cols`).
    @param buf Input parameter.
    @param col Input parameter.
    @param col_name Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_buf_set_col_name : ocaml_serde_sql_buf -> int -> string -> (unit, int) result

(**  Queries the column identifier for column `col`.
    @param buf Input parameter.
    @param col Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_buf_get_col_name : ocaml_serde_sql_buf -> int -> (string, int) result

(**  Stores a `NULL`, `BOOL`, `I32`, `I64`, `U64`, or `F64` cell at   `(row, col)`.
    @param buf Input parameter.
    @param row Input parameter.
    @param col Input parameter.
    @param cell_kind Input parameter.
    @param i64_bits Input parameter.
    @param f64_val Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_buf_set_scalar : ocaml_serde_sql_buf -> int -> int -> int32 -> int64 -> float -> (unit, int) result

(**  Stores a signed 128-bit integer cell at `(row, col)`.
    @param buf Input parameter.
    @param row Input parameter.
    @param col Input parameter.
    @param val_ Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_buf_set_i128 : ocaml_serde_sql_buf -> int -> int -> ocaml_serde_i128_pod -> (unit, int) result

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
val sizeof_ocaml_serde_decimal_pod : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_decimal_pod, dec_limbs)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `dec_limbs`. *)
val offsetof_ocaml_serde_decimal_pod_dec_limbs : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_decimal_pod, dec_scale)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `dec_scale`. *)
val offsetof_ocaml_serde_decimal_pod_dec_scale : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_decimal_pod, dec_sign)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `dec_sign`. *)
val offsetof_ocaml_serde_decimal_pod_dec_sign : unit -> int

(** Queries host C `offsetof(struct ocaml_serde_decimal_pod, dec_is_nan)` in bytes.
    @param () Unit argument.
    @return Byte offset of field `dec_is_nan`. *)
val offsetof_ocaml_serde_decimal_pod_dec_is_nan : unit -> int

(**  Typedef alias for 38-digit fixed-point decimal POD struct. *)
type ocaml_serde_decimal_pod_t = ocaml_serde_decimal_pod

(**  Stores a 38-digit fixed-point decimal cell at `(row, col)`.
    @param buf Input parameter.
    @param row Input parameter.
    @param col Input parameter.
    @param dec Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_buf_set_decimal : ocaml_serde_sql_buf -> int -> int -> ocaml_serde_decimal_pod -> (unit, int) result

(**  Stores a binary-safe `TEXT`, `BLOB`, `SCALAR_ARRAY`, or `JSON` byte   slice cell at `(row, col)`.
    @param buf Input parameter.
    @param row Input parameter.
    @param col Input parameter.
    @param cell_kind Input parameter.
    @param data Input parameter.
    @param len Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_buf_set_bytes : ocaml_serde_sql_buf -> int -> int -> int32 -> bytes -> int -> (unit, int) result

(**  Inspects a cell at `(row, col)` in `buf`, returning its discriminator   tag and scalar/128-bit/decimal/byte payloads.
    @param buf Input parameter.
    @param row Input parameter.
    @param col Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_buf_get_cell : ocaml_serde_sql_buf -> int -> int -> ((int32 * int64 * float * ocaml_serde_i128_pod * ocaml_serde_decimal_pod * bytes), int) result

(**  Formats cell `(row, col)` as a dialect-safe SQL literal (`NULL`,   `TRUE`/`1`, `'escaped''text'`, `X'...'`/`'\\x...'`, exact decimal, etc.).
    @param dialect Input parameter.
    @param buf Input parameter.
    @param row Input parameter.
    @param col Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_cell_to_literal : int32 -> ocaml_serde_sql_buf -> int -> int -> (string, int) result

(**  Parses a SQL literal token (`NULL`, `TRUE`/`FALSE`, integer, decimal,   `'...'` string, `X'...'` / `E'\\x...'` hex blob) into cell `(row, col)` of   `buf`.
    @param dialect Input parameter.
    @param sql_lit Input parameter.
    @param buf Input parameter.
    @param row Input parameter.
    @param col Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_cell_of_literal : int32 -> string -> ocaml_serde_sql_buf -> int -> int -> (unit, int) result

(**  Converts all rows of `buf` into a JSON array of JSON objects keyed by   column names (zero intermediate text parsing!).
    @param buf Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_buf_to_dom : ocaml_serde_sql_buf -> (ocaml_serde_node, int) result

(**  Populates a new `ocaml_serde_sql_buf_t` from a JSON array of JSON   objects (inferring union of column names in first-seen order when `cols_csv`   is `""`, or using comma-separated `cols_csv` column order).
    @param arr_node Input parameter.
    @param cols_csv Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_buf_from_dom : ocaml_serde_node -> string -> (ocaml_serde_sql_buf, int) result

(**  Hydrates row `row` of `buf` directly into a reflected C struct   instance of `meta` (matching column names against field `wire_name`,   `de_wire_name`, `name`, and `aliases`; enforcing single-row cardinality when   `require_single_row != 0`).
    @param meta Input parameter.
    @param buf Input parameter.
    @param row Input parameter.
    @param require_single_row Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_hydrate_c_inst : ocaml_serde_type_meta -> ocaml_serde_sql_buf -> int -> int32 -> (ocaml_serde_c_inst, int) result

(**  Dehydrates a reflected C struct instance `inst` into row `row` of   `buf` (populating column names on row `0`).
    @param inst Input parameter.
    @param buf Input parameter.
    @param row Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_dehydrate_c_inst : ocaml_serde_c_inst -> ocaml_serde_sql_buf -> int -> (unit, int) result

(**  Synthesizes parameterized SQL DML statements across all 5 dialects:   - `dml_kind = 0`: `SELECT <cols> FROM <tbl> \[WHERE <pk> = <p1>\]`   - `dml_kind = 1`: `INSERT INTO <tbl> (<cols>) VALUES (...), ...` (`n_rows >=   1` batch!)   - `dml_kind = 2`: `UPDATE <tbl> SET <dirty_cols> WHERE <pk> = <p_last>`   - `dml_kind = 3`: Dialect-native `UPSERT` (`ON CONFLICT DO UPDATE`, `ON   DUPLICATE KEY UPDATE`, or `MERGE INTO` for Db2/ODBC!)   - `dml_kind = 4`: ` <pk_or_col> IN (<p1>, ..., <pN>)` (or `1 = 0` when
    @param dialect Input parameter.
    @param dml_kind Input parameter.
    @param table_name Input parameter.
    @param cols_csv Input parameter.
    @param pk_col Input parameter.
    @param n_rows Input parameter.
    @param dirty_mask Input parameter.
    @return Operation result. *)
val ocaml_serde_sql_build_dml : int32 -> int32 -> string -> string -> string -> int -> int64 -> (string, int) result

(** C enumeration constants. *)
module Ocaml_serde_json_kind : sig
  (** Enumerator (OCAML_SERDE_JSON_NULL). *)
  val ocaml_serde_json_null : int

  (** Enumerator (OCAML_SERDE_JSON_BOOL). *)
  val ocaml_serde_json_bool : int

  (** Enumerator (OCAML_SERDE_JSON_NUMBER). *)
  val ocaml_serde_json_number : int

  (** Enumerator (OCAML_SERDE_JSON_STRING). *)
  val ocaml_serde_json_string : int

  (** Enumerator (OCAML_SERDE_JSON_ARRAY). *)
  val ocaml_serde_json_array : int

  (** Enumerator (OCAML_SERDE_JSON_OBJECT). *)
  val ocaml_serde_json_object : int
end

(** Integer representation of (ocaml_serde_json_kind). *)
type ocaml_serde_json_kind = int

(** C enumeration constants. *)
module Ocaml_serde_num_kind : sig
  (** Enumerator (OCAML_SERDE_NUM_DOUBLE). *)
  val ocaml_serde_num_double : int

  (** Enumerator (OCAML_SERDE_NUM_INT64). *)
  val ocaml_serde_num_int64 : int

  (** Enumerator (OCAML_SERDE_NUM_UINT64). *)
  val ocaml_serde_num_uint64 : int

  (** Enumerator (OCAML_SERDE_NUM_INT128). *)
  val ocaml_serde_num_int128 : int

  (** Enumerator (OCAML_SERDE_NUM_UINT128). *)
  val ocaml_serde_num_uint128 : int
end

(** Integer representation of (ocaml_serde_num_kind). *)
type ocaml_serde_num_kind = int

(** C enumeration constants. *)
module Ocaml_serde_case_rule : sig
  (** Enumerator (OCAML_SERDE_CASE_NONE). *)
  val ocaml_serde_case_none : int

  (** Enumerator (OCAML_SERDE_CASE_LOWERCASE). *)
  val ocaml_serde_case_lowercase : int

  (** Enumerator (OCAML_SERDE_CASE_UPPERCASE). *)
  val ocaml_serde_case_uppercase : int

  (** Enumerator (OCAML_SERDE_CASE_PASCAL_CASE). *)
  val ocaml_serde_case_pascal_case : int

  (** Enumerator (OCAML_SERDE_CASE_CAMEL_CASE). *)
  val ocaml_serde_case_camel_case : int

  (** Enumerator (OCAML_SERDE_CASE_SNAKE_CASE). *)
  val ocaml_serde_case_snake_case : int

  (** Enumerator (OCAML_SERDE_CASE_SCREAMING_SNAKE_CASE). *)
  val ocaml_serde_case_screaming_snake_case : int

  (** Enumerator (OCAML_SERDE_CASE_KEBAB_CASE). *)
  val ocaml_serde_case_kebab_case : int

  (** Enumerator (OCAML_SERDE_CASE_SCREAMING_KEBAB_CASE). *)
  val ocaml_serde_case_screaming_kebab_case : int

  (** Enumerator (OCAML_SERDE_CASE_TRAIN_CASE). *)
  val ocaml_serde_case_train_case : int
end

(** Integer representation of (ocaml_serde_case_rule). *)
type ocaml_serde_case_rule = int

(** C enumeration constants. *)
module Ocaml_serde_field_kind : sig
  (** Enumerator (OCAML_SERDE_FIELD_UNKNOWN). *)
  val ocaml_serde_field_unknown : int

  (** Enumerator (OCAML_SERDE_FIELD_INTEGER). *)
  val ocaml_serde_field_integer : int

  (** Enumerator (OCAML_SERDE_FIELD_NUMBER). *)
  val ocaml_serde_field_number : int

  (** Enumerator (OCAML_SERDE_FIELD_BOOLEAN). *)
  val ocaml_serde_field_boolean : int

  (** Enumerator (OCAML_SERDE_FIELD_STRING). *)
  val ocaml_serde_field_string : int

  (** Enumerator (OCAML_SERDE_FIELD_ENUM). *)
  val ocaml_serde_field_enum : int

  (** Enumerator (OCAML_SERDE_FIELD_OBJECT). *)
  val ocaml_serde_field_object : int

  (** Enumerator (OCAML_SERDE_FIELD_ARRAY). *)
  val ocaml_serde_field_array : int
end

(** Integer representation of (ocaml_serde_field_kind). *)
type ocaml_serde_field_kind = int

(** C enumeration constants. *)
module Ocaml_serde_sql_dialect : sig
  (** Enumerator (OCAML_SERDE_SQL_SQLITE). *)
  val ocaml_serde_sql_sqlite : int

  (** Enumerator (OCAML_SERDE_SQL_POSTGRES). *)
  val ocaml_serde_sql_postgres : int

  (** Enumerator (OCAML_SERDE_SQL_MYSQL). *)
  val ocaml_serde_sql_mysql : int

  (** Enumerator (OCAML_SERDE_SQL_DB2). *)
  val ocaml_serde_sql_db2 : int

  (** Enumerator (OCAML_SERDE_SQL_ODBC). *)
  val ocaml_serde_sql_odbc : int
end

(** Integer representation of (ocaml_serde_sql_dialect). *)
type ocaml_serde_sql_dialect = int

(** C enumeration constants. *)
module Ocaml_serde_sql_cell_kind : sig
  (** Enumerator (OCAML_SERDE_CELL_NULL). *)
  val ocaml_serde_cell_null : int

  (** Enumerator (OCAML_SERDE_CELL_BOOL). *)
  val ocaml_serde_cell_bool : int

  (** Enumerator (OCAML_SERDE_CELL_I32). *)
  val ocaml_serde_cell_i32 : int

  (** Enumerator (OCAML_SERDE_CELL_I64). *)
  val ocaml_serde_cell_i64 : int

  (** Enumerator (OCAML_SERDE_CELL_U64). *)
  val ocaml_serde_cell_u64 : int

  (** Enumerator (OCAML_SERDE_CELL_I128). *)
  val ocaml_serde_cell_i128 : int

  (** Enumerator (OCAML_SERDE_CELL_F64). *)
  val ocaml_serde_cell_f64 : int

  (** Enumerator (OCAML_SERDE_CELL_DECIMAL). *)
  val ocaml_serde_cell_decimal : int

  (** Enumerator (OCAML_SERDE_CELL_TEXT). *)
  val ocaml_serde_cell_text : int

  (** Enumerator (OCAML_SERDE_CELL_BLOB). *)
  val ocaml_serde_cell_blob : int

  (** Enumerator (OCAML_SERDE_CELL_SCALAR_ARRAY). *)
  val ocaml_serde_cell_scalar_array : int

  (** Enumerator (OCAML_SERDE_CELL_JSON). *)
  val ocaml_serde_cell_json : int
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

