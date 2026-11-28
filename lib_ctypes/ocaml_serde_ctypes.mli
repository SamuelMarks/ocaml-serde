(** Auto-generated OCaml Ctypes interface for ocaml_serde_c *)

open! Ctypes

(** Opens the shared foreign library handle.
    @param () Unit trigger.
    @return Loaded dynamic library handle. *)
val _open_lib : unit -> Dl.library

(** Built-in FFI error struct tag. *)
type cdd_ffi_error_t

(** Ctypes descriptor for cdd_ffi_error_t. *)
val cdd_ffi_error_t : cdd_ffi_error_t structure typ

(** Error status code field. *)
val cdd_ffi_error_t_code : (int, cdd_ffi_error_t structure) field

(** Optional error message field. *)
val cdd_ffi_error_t_message : (string option, cdd_ffi_error_t structure) field

(** Foreign C declaration. *)
module Ocaml_serde_error : sig
  (** Enumerator constant. *)
  val ocaml_serde_ok : int

  (** Enumerator constant. *)
  val ocaml_serde_error_memory : int

  (** Enumerator constant. *)
  val ocaml_serde_error_invalid_argument : int

  (** Enumerator constant. *)
  val ocaml_serde_error_io : int

  (** Enumerator constant. *)
  val ocaml_serde_error_system : int

  (** Enumerator constant. *)
  val ocaml_serde_error_not_found : int

  (** Enumerator constant. *)
  val ocaml_serde_error_parse : int

  (** Enumerator constant. *)
  val ocaml_serde_error_not_supported : int

  (** Enumerator constant. *)
  val ocaml_serde_error_type_mismatch : int

  (** Enumerator constant. *)
  val ocaml_serde_error_missing_field : int

  (** Enumerator constant. *)
  val ocaml_serde_error_unknown_field : int

  (** Enumerator constant. *)
  val ocaml_serde_error_unknown_variant : int

  (** Enumerator constant. *)
  val ocaml_serde_error_skipped_variant : int

  (** Enumerator constant. *)
  val ocaml_serde_error_out_of_bounds : int

  (** Enumerator constant. *)
  val ocaml_serde_error_numeric_overflow : int

  (** Enumerator constant. *)
  val ocaml_serde_error_constraint_violation : int

  (** Enumerator constant. *)
  val ocaml_serde_error_duplicate_key : int

  (** Enumerator constant. *)
  val ocaml_serde_error_max_depth : int

  (** Enumerator constant. *)
  val ocaml_serde_error_schema_validation : int

  (** Enumerator constant. *)
  val ocaml_serde_error_patch_test_failed : int

  (** Enumerator constant. *)
  val ocaml_serde_error_sql_syntax : int

  (** Enumerator constant. *)
  val ocaml_serde_error_sql_cardinality : int

  (** Enumerator constant. *)
  val ocaml_serde_error_closed_handle : int

  (** Enumerator constant. *)
  val ocaml_serde_error_invalidated_handle : int

  (** Enumerator constant. *)
  val ocaml_serde_error_borrowed_immutable : int

  (** Enumerator constant. *)
  val ocaml_serde_error_buffer_too_small : int

  (** Polymorphic variant representation. *)
  type t = [
    | `OCAML_SERDE_OK  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_MEMORY  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_INVALID_ARGUMENT  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_IO  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_SYSTEM  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_NOT_FOUND  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_PARSE  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_NOT_SUPPORTED  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_TYPE_MISMATCH  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_MISSING_FIELD  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_UNKNOWN_FIELD  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_UNKNOWN_VARIANT  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_SKIPPED_VARIANT  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_OUT_OF_BOUNDS  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_NUMERIC_OVERFLOW  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_CONSTRAINT_VIOLATION  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_DUPLICATE_KEY  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_MAX_DEPTH  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_SCHEMA_VALIDATION  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_PATCH_TEST_FAILED  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_SQL_SYNTAX  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_SQL_CARDINALITY  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_CLOSED_HANDLE  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_INVALIDATED_HANDLE  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_BORROWED_IMMUTABLE  (** Enumerator tag. *)
    | `OCAML_SERDE_ERROR_BUFFER_TOO_SMALL  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Folds an enum return status and output value into a [result].
      @param code Returned enum status ([0] denotes success).
      @param ok_val Output value when [code] is [0].
      @return [Ok ok_val] when [to_int code = 0], otherwise [Error code]. *)
  val to_result : t -> 'a -> ('a, t) result

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type ocaml_serde_error = Ocaml_serde_error.t

(** Ctypes view for ocaml_serde_error. *)
val ocaml_serde_error : ocaml_serde_error typ

(** Foreign C declaration. *)
type ocaml_serde_error_t = ocaml_serde_error

(** Ctypes descriptor for ocaml_serde_error_t. *)
val ocaml_serde_error_t : ocaml_serde_error_t typ

(**  Converts an `ocaml_serde_error_t` code into a static NUL-terminated   descriptive string.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_error_to_string : ocaml_serde_error_t -> (char ptr, ocaml_serde_error_t) result

(**  Maps an upstream `cdd_c_error_t` integer status code into the   corresponding `ocaml_serde_error_t` enumerator.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_error_from_cdd : int32 -> (ocaml_serde_error_t, ocaml_serde_error_t) result

(**  Schedules a deterministic allocation failure on the `step`-th future   allocation (`<= 0` disables fault injection).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_test_set_fail_alloc_at : int32 -> (unit, ocaml_serde_error_t) result

(**  Disables OOM fault injection and reports currently live internal heap   blocks allocated through the `ocaml-serde` / `cdd-c` tracked allocator.
    @param () Unit argument.
    @return Wrapped call result. *)
val ocaml_serde_test_reset_alloc : unit -> (int64, ocaml_serde_error_t) result

(**  Frees a C heap string or byte buffer returned by an `ocaml-serde` FFI   serializer when called directly from C or `ctypes`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_free_cstring : char ptr -> (unit, ocaml_serde_error_t) result

(**  Queries the static semantic version string of `ocaml-serde`.
    @param () Unit argument.
    @return Wrapped call result. *)
val ocaml_serde_version : unit -> (char ptr, ocaml_serde_error_t) result

(**  Opaque ref-counted & epoch-checked handle to a `JSON_Value` node. *)
type ocaml_serde_node

(** Ctypes structure descriptor for ocaml_serde_node. *)
val ocaml_serde_node : ocaml_serde_node structure typ

(**  Typedef alias for opaque `JSON_Value` node handle. *)
type ocaml_serde_node_t = ocaml_serde_node structure

(** Ctypes descriptor for ocaml_serde_node_t. *)
val ocaml_serde_node_t : ocaml_serde_node_t typ

(**  Releases an `ocaml_serde_node_t` handle and decrements its root   envelope reference count.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_close : ocaml_serde_node_t ptr -> (unit, ocaml_serde_error_t) result

(**  Allocates a new mutable `null` JSON DOM node.
    @param () Unit argument.
    @return Wrapped call result. *)
val ocaml_serde_node_new_null : unit -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Allocates a new mutable boolean JSON DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_new_bool : int32 -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Allocates a new mutable IEEE-754 finite `double` JSON DOM node   (rejecting `NaN` and `Infinity` with `NUMERIC_OVERFLOW`).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_new_float : float -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Allocates a new mutable lossless `int64_t` JSON DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_new_i64 : int64 -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Allocates a new mutable lossless `uint64_t` JSON DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_new_u64 : Unsigned.uint64 -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(** Foreign C declaration. *)
type ocaml_serde_i128_pod

(** Ctypes structure descriptor for ocaml_serde_i128_pod. *)
val ocaml_serde_i128_pod : ocaml_serde_i128_pod structure typ

(**  Lower unsigned 64 bits. *)
val ocaml_serde_i128_pod_i128_low : (Unsigned.uint64, ocaml_serde_i128_pod structure) field

(**  Upper two's-complement signed 64 bits. *)
val ocaml_serde_i128_pod_i128_high : (int64, ocaml_serde_i128_pod structure) field

(**  Typedef alias for signed 128-bit POD struct. *)
type ocaml_serde_i128_pod_t = ocaml_serde_i128_pod structure

(** Ctypes descriptor for ocaml_serde_i128_pod_t. *)
val ocaml_serde_i128_pod_t : ocaml_serde_i128_pod_t typ

(**  Allocates a new mutable lossless signed 128-bit integer DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_new_i128 : ocaml_serde_i128_pod_t ptr -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(** Foreign C declaration. *)
type ocaml_serde_u128_pod

(** Ctypes structure descriptor for ocaml_serde_u128_pod. *)
val ocaml_serde_u128_pod : ocaml_serde_u128_pod structure typ

(**  Lower unsigned 64 bits. *)
val ocaml_serde_u128_pod_u128_low : (Unsigned.uint64, ocaml_serde_u128_pod structure) field

(**  Upper unsigned 64 bits. *)
val ocaml_serde_u128_pod_u128_high : (Unsigned.uint64, ocaml_serde_u128_pod structure) field

(**  Typedef alias for unsigned 128-bit POD struct. *)
type ocaml_serde_u128_pod_t = ocaml_serde_u128_pod structure

(** Ctypes descriptor for ocaml_serde_u128_pod_t. *)
val ocaml_serde_u128_pod_t : ocaml_serde_u128_pod_t typ

(**  Allocates a new mutable lossless unsigned 128-bit integer DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_new_u128 : ocaml_serde_u128_pod_t ptr -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Allocates a new mutable JSON number node preserving an exact decimal   or arbitrary-precision numeric lexeme string.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_new_raw_number : string -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Allocates a new mutable binary-safe JSON string node (preserving   embedded NUL bytes).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_new_bytes : string -> Unsigned.size_t -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Allocates a new mutable empty JSON object node.
    @param () Unit argument.
    @return Wrapped call result. *)
val ocaml_serde_node_new_object : unit -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Allocates a new mutable empty JSON array node.
    @param () Unit argument.
    @return Wrapped call result. *)
val ocaml_serde_node_new_array : unit -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Deep-copies any live DOM node into an independent owned mutable root.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_deep_copy : ocaml_serde_node_t ptr -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Tests structural equality of two live JSON DOM nodes.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_equals : ocaml_serde_node_t ptr -> ocaml_serde_node_t ptr -> (int32, ocaml_serde_error_t) result

(**  Queries the runtime JSON value kind (`ocaml_serde_json_kind_t`) of a   DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_get_kind : ocaml_serde_node_t ptr -> (int32, ocaml_serde_error_t) result

(**  Queries the numeric storage subtype (`ocaml_serde_num_kind_t`) of a   JSON number node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_get_num_kind : ocaml_serde_node_t ptr -> (int32, ocaml_serde_error_t) result

(**  Reads a boolean value from a JSON boolean DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_get_bool : ocaml_serde_node_t ptr -> (int32, ocaml_serde_error_t) result

(**  Reads an IEEE-754 `double` from a JSON number DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_get_float : ocaml_serde_node_t ptr -> (float, ocaml_serde_error_t) result

(**  Reads a lossless `int64_t` from a JSON number DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_get_i64 : ocaml_serde_node_t ptr -> (int64, ocaml_serde_error_t) result

(**  Reads a lossless `uint64_t` from a JSON number DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_get_u64 : ocaml_serde_node_t ptr -> (Unsigned.uint64, ocaml_serde_error_t) result

(**  Reads a lossless signed 128-bit integer from a JSON number DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_get_i128 : ocaml_serde_node_t ptr -> (ocaml_serde_i128_pod_t, ocaml_serde_error_t) result

(**  Reads a lossless unsigned 128-bit integer from a JSON number DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_get_u128 : ocaml_serde_node_t ptr -> (ocaml_serde_u128_pod_t, ocaml_serde_error_t) result

(**  Reads the exact raw numeric lexeme string of a JSON number DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_get_raw_number : ocaml_serde_node_t ptr -> (char ptr, ocaml_serde_error_t) result

(**  Reads binary-safe string bytes (preserving embedded NULs) from a JSON   string DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_get_bytes : ocaml_serde_node_t ptr -> ((Unsigned.uint8 ptr * Unsigned.size_t), ocaml_serde_error_t) result

(** Foreign C declaration. *)
type ocaml_serde_loc_pod

(** Ctypes structure descriptor for ocaml_serde_loc_pod. *)
val ocaml_serde_loc_pod : ocaml_serde_loc_pod structure typ

(**  1-based source line number (`0` for synthetic nodes). *)
val ocaml_serde_loc_pod_loc_line : (int64, ocaml_serde_loc_pod structure) field

(**  1-based source column number (`0` for synthetic nodes). *)
val ocaml_serde_loc_pod_loc_column : (int64, ocaml_serde_loc_pod structure) field

(**  0-based byte offset from start of input buffer. *)
val ocaml_serde_loc_pod_loc_byte_offset : (int64, ocaml_serde_loc_pod structure) field

(**  Typedef alias for DOM node source location POD struct. *)
type ocaml_serde_loc_pod_t = ocaml_serde_loc_pod structure

(** Ctypes descriptor for ocaml_serde_loc_pod_t. *)
val ocaml_serde_loc_pod_t : ocaml_serde_loc_pod_t typ

(**  Queries the 1-based line, column, and byte offset of a parsed DOM   node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_get_location : ocaml_serde_node_t ptr -> (ocaml_serde_loc_pod_t, ocaml_serde_error_t) result

(**  Opaque ref-counted & epoch-checked handle to a `JSON_Object`. *)
type ocaml_serde_obj

(** Ctypes structure descriptor for ocaml_serde_obj. *)
val ocaml_serde_obj : ocaml_serde_obj structure typ

(**  Typedef alias for opaque `JSON_Object` handle. *)
type ocaml_serde_obj_t = ocaml_serde_obj structure

(** Ctypes descriptor for ocaml_serde_obj_t. *)
val ocaml_serde_obj_t : ocaml_serde_obj_t typ

(**  Obtains a ref-counted `ocaml_serde_obj_t` view of a JSON object node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_as_object : ocaml_serde_node_t ptr -> (ocaml_serde_obj_t ptr, ocaml_serde_error_t) result

(**  Opaque ref-counted & epoch-checked handle to a `JSON_Array`. *)
type ocaml_serde_arr

(** Ctypes structure descriptor for ocaml_serde_arr. *)
val ocaml_serde_arr : ocaml_serde_arr structure typ

(**  Typedef alias for opaque `JSON_Array` handle. *)
type ocaml_serde_arr_t = ocaml_serde_arr structure

(** Ctypes descriptor for ocaml_serde_arr_t. *)
val ocaml_serde_arr_t : ocaml_serde_arr_t typ

(**  Obtains a ref-counted `ocaml_serde_arr_t` view of a JSON array node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_as_array : ocaml_serde_node_t ptr -> (ocaml_serde_arr_t ptr, ocaml_serde_error_t) result

(**  Takes ownership of an external `JSON_Value ` pointer (`uintptr_t`)   without copying (`c-rest-framework` zero-copy import).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_take_ptr : Unsigned.size_t -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Borrows an external `JSON_Value ` pointer (`uintptr_t`) without   taking ownership (frees neither on `close` nor on GC finalization).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_borrow_ptr : Unsigned.size_t -> int32 -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Transfers ownership of a root owned `JSON_Value ` out of `node`,   invalidating `node` and any outstanding child handles.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_into_ptr : ocaml_serde_node_t ptr -> (Unsigned.size_t, ocaml_serde_error_t) result

(**  Inspects the underlying `JSON_Value ` address without transferring   ownership.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_node_as_ptr : ocaml_serde_node_t ptr -> (Unsigned.size_t, ocaml_serde_error_t) result

(**  Releases an `ocaml_serde_obj_t` handle and decrements its root ref.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_obj_close : ocaml_serde_obj_t ptr -> (unit, ocaml_serde_error_t) result

(**  Wraps an `ocaml_serde_obj_t` back into a ref-counted   `ocaml_serde_node_t`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_obj_to_node : ocaml_serde_obj_t ptr -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Queries the number of key-value pairs in a JSON object.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_obj_count : ocaml_serde_obj_t ptr -> (Unsigned.size_t, ocaml_serde_error_t) result

(**  Retrieves the member key and child node at 0-based insertion index   `idx`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_obj_entry_at : ocaml_serde_obj_t ptr -> Unsigned.size_t -> ((char ptr * ocaml_serde_node_t ptr), ocaml_serde_error_t) result

(**  Checks whether `key` (or dot-separated path when `use_dot != 0`)   exists in `obj`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_obj_has : ocaml_serde_obj_t ptr -> string -> int32 -> (int32, ocaml_serde_error_t) result

(**  Looks up a child node by `key` (or dot path when `use_dot != 0`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_obj_get : ocaml_serde_obj_t ptr -> string -> int32 -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Sets or replaces a property on `obj` with a deep copy of `val` (or   along a dot path when `use_dot != 0`), bumping epoch if an existing key is   replaced.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_obj_set : ocaml_serde_obj_t ptr -> string -> int32 -> ocaml_serde_node_t ptr -> (unit, ocaml_serde_error_t) result

(**  Removes a property (or dot path when `use_dot != 0`) from `obj` and   increments the root mutation epoch.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_obj_remove : ocaml_serde_obj_t ptr -> string -> int32 -> (unit, ocaml_serde_error_t) result

(**  Removes all entries from `obj` and increments root mutation epoch.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_obj_clear : ocaml_serde_obj_t ptr -> (unit, ocaml_serde_error_t) result

(**  Releases an `ocaml_serde_arr_t` handle and decrements its root ref.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_arr_close : ocaml_serde_arr_t ptr -> (unit, ocaml_serde_error_t) result

(**  Wraps an `ocaml_serde_arr_t` back into a ref-counted   `ocaml_serde_node_t`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_arr_to_node : ocaml_serde_arr_t ptr -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Queries the element count of a JSON array.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_arr_count : ocaml_serde_arr_t ptr -> (Unsigned.size_t, ocaml_serde_error_t) result

(**  Retrieves a ref-counted child node at 0-based index `idx`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_arr_get : ocaml_serde_arr_t ptr -> Unsigned.size_t -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Appends a deep copy of `val` to the end of `arr`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_arr_append : ocaml_serde_arr_t ptr -> ocaml_serde_node_t ptr -> (unit, ocaml_serde_error_t) result

(**  Inserts a deep copy of `val` at index `idx` (`0 <= idx <= count`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_arr_insert : ocaml_serde_arr_t ptr -> Unsigned.size_t -> ocaml_serde_node_t ptr -> (unit, ocaml_serde_error_t) result

(**  Replaces element `idx` with a deep copy of `val` and increments root   mutation epoch.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_arr_replace : ocaml_serde_arr_t ptr -> Unsigned.size_t -> ocaml_serde_node_t ptr -> (unit, ocaml_serde_error_t) result

(**  Removes element `idx` from `arr` and increments root mutation epoch.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_arr_remove : ocaml_serde_arr_t ptr -> Unsigned.size_t -> (unit, ocaml_serde_error_t) result

(**  Clears all elements from `arr` and increments root mutation epoch.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_arr_clear : ocaml_serde_arr_t ptr -> (unit, ocaml_serde_error_t) result

(** Foreign C declaration. *)
type ocaml_serde_parse_opts_pod

(** Ctypes structure descriptor for ocaml_serde_parse_opts_pod. *)
val ocaml_serde_parse_opts_pod : ocaml_serde_parse_opts_pod structure typ

(**  Non-zero to permit C/C++ line and block comments (JSONC). *)
val ocaml_serde_parse_opts_pod_po_allow_comments : (int32, ocaml_serde_parse_opts_pod structure) field

(**  Non-zero to permit trailing commas in arrays and objects. *)
val ocaml_serde_parse_opts_pod_po_allow_trailing_commas : (int32, ocaml_serde_parse_opts_pod structure) field

(**  Non-zero to reject duplicate object keys with `DUPLICATE_KEY`. *)
val ocaml_serde_parse_opts_pod_po_reject_duplicate_keys : (int32, ocaml_serde_parse_opts_pod structure) field

(**  Maximum container nesting depth (`<= 0` uses default `512`). *)
val ocaml_serde_parse_opts_pod_po_max_depth : (int32, ocaml_serde_parse_opts_pod structure) field

(**  Typedef alias for JSON parser options POD struct. *)
type ocaml_serde_parse_opts_pod_t = ocaml_serde_parse_opts_pod structure

(** Ctypes descriptor for ocaml_serde_parse_opts_pod_t. *)
val ocaml_serde_parse_opts_pod_t : ocaml_serde_parse_opts_pod_t typ

(** Foreign C declaration. *)
type ocaml_serde_parse_err_pod

(** Ctypes structure descriptor for ocaml_serde_parse_err_pod. *)
val ocaml_serde_parse_err_pod : ocaml_serde_parse_err_pod structure typ

(**  1-based line number where parsing failed (`0` if unavailable). *)
val ocaml_serde_parse_err_pod_pe_line : (int64, ocaml_serde_parse_err_pod structure) field

(**  1-based column number where parsing failed (`0` if unavailable). *)
val ocaml_serde_parse_err_pod_pe_column : (int64, ocaml_serde_parse_err_pod structure) field

(**  0-based byte offset where parsing failed. *)
val ocaml_serde_parse_err_pod_pe_byte_offset : (int64, ocaml_serde_parse_err_pod structure) field

(**  Typedef alias for JSON parse error location POD struct. *)
type ocaml_serde_parse_err_pod_t = ocaml_serde_parse_err_pod structure

(** Ctypes descriptor for ocaml_serde_parse_err_pod_t. *)
val ocaml_serde_parse_err_pod_t : ocaml_serde_parse_err_pod_t typ

(**  Parses a byte slice of UTF-8 JSON / JSONC using `opts` and populates   structured error coordinates in `out_err` when parsing fails (`pe_line == 0`   on success; returns `OCAML_SERDE_OK` with `out_err` when `out_node` succeeds,   or specific parse/depth/duplicate-key error on failure).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_json_parse_slice : string -> Unsigned.size_t -> ocaml_serde_parse_opts_pod_t ptr -> ((ocaml_serde_node_t ptr * ocaml_serde_parse_err_pod_t), ocaml_serde_error_t) result

(**  Zero-copy Bigarray (`Bigstring`) byte element alias for OCaml 5.5. *)
type ocaml_serde_bigbytes_t = Unsigned.uint8

(** Ctypes descriptor for ocaml_serde_bigbytes_t. *)
val ocaml_serde_bigbytes_t : ocaml_serde_bigbytes_t typ

(**  Parses a slice of a zero-copy OCaml `Bigstring` (`Bigarray.Array1`)   while releasing the OCaml 5 runtime domain lock.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_json_parse_bigstring : ocaml_serde_bigbytes_t ptr -> Unsigned.size_t -> Unsigned.size_t -> ocaml_serde_parse_opts_pod_t ptr -> ((ocaml_serde_node_t ptr * ocaml_serde_parse_err_pod_t), ocaml_serde_error_t) result

(**  Parses a JSON file directly from disk while releasing the OCaml 5   domain lock.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_json_parse_file : string -> ocaml_serde_parse_opts_pod_t ptr -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Serializes a JSON DOM node to a heap-allocated UTF-8 string in   compact (`mode = 0`), pretty (`mode = 1`), or RFC 8785 JCS canonical   (`mode = 2`) format.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_json_serialize : ocaml_serde_node_t ptr -> int32 -> (char ptr, ocaml_serde_error_t) result

(**  Serializes a JSON DOM node directly into a caller-supplied zero-copy   `Bigstring` slice (`bigbuf + offset`, capacity `cap`) while releasing the   OCaml 5 domain lock.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_json_serialize_bigstring : ocaml_serde_node_t ptr -> int32 -> ocaml_serde_bigbytes_t ptr -> Unsigned.size_t -> Unsigned.size_t -> (Unsigned.size_t, ocaml_serde_error_t) result

(**  Writes a JSON DOM node to a filesystem path while releasing the OCaml   5 domain lock.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_json_write_file : ocaml_serde_node_t ptr -> string -> int32 -> (unit, ocaml_serde_error_t) result

(**  Escapes a single raw string token into an RFC 6901 reference token   (`~` -> `~0`, `/` -> `~1`).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_pointer_escape : string -> (char ptr, ocaml_serde_error_t) result

(**  Unescapes a single RFC 6901 reference token (`~1` -> `/`, `~0` ->   `~`).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_pointer_unescape : string -> (char ptr, ocaml_serde_error_t) result

(**  Evaluates an RFC 6901 JSON Pointer against `root` and returns a   ref-counted handle to the matched node.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_pointer_get : ocaml_serde_node_t ptr -> string -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Sets or inserts a deep copy of `val` at `pointer` inside mutable   `root`, bumping mutation epoch.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_pointer_set : ocaml_serde_node_t ptr -> string -> ocaml_serde_node_t ptr -> (unit, ocaml_serde_error_t) result

(**  Removes the target of `pointer` from mutable `root`, bumping mutation   epoch.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_pointer_remove : ocaml_serde_node_t ptr -> string -> (unit, ocaml_serde_error_t) result

(**  Evaluates an RFC 9535 JSONPath query (`$...`) against `root` and   returns a newly allocated owned JSON array node containing deep copies of all   matched nodes.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_jsonpath_query : ocaml_serde_node_t ptr -> string -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Applies an RFC 7396 JSON Merge Patch `patch` to `target`, returning a   newly allocated patched DOM tree without mutating `target`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_merge_patch : ocaml_serde_node_t ptr -> ocaml_serde_node_t ptr -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Computes an RFC 6902 JSON Patch array transforming `src` into `dst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_diff_json_patch : ocaml_serde_node_t ptr -> ocaml_serde_node_t ptr -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Applies an RFC 6902 JSON Patch array `patch_arr` to `doc`, returning   a newly allocated patched DOM tree (or `PATCH_TEST_FAILED` if a `test` op   fails).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_apply_json_patch : ocaml_serde_node_t ptr -> ocaml_serde_node_t ptr -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Validates `instance` against a JSON Schema Draft 2020-12 / OpenAPI 3.2   `schema` DOM node (`JSONObject` or `JSONBoolean`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_schema_validate : ocaml_serde_node_t ptr -> ocaml_serde_node_t ptr -> (unit, ocaml_serde_error_t) result

(**  Parses a single NDJSON line (ignoring trailing `\r`/`\n`) into an   owned DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_ndjson_parse_line : string -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Parses a multi-line NDJSON document (skipping blank lines) into a JSON   array DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_ndjson_parse_all : string -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Serializes a JSON array DOM node into a `\n`-delimited NDJSON string.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_ndjson_serialize : ocaml_serde_node_t ptr -> (char ptr, ocaml_serde_error_t) result

(**  Opaque handle to an incremental non-blocking `cdd_json_push_parser`. *)
type ocaml_serde_push

(** Ctypes structure descriptor for ocaml_serde_push. *)
val ocaml_serde_push : ocaml_serde_push structure typ

(**  Typedef alias for opaque incremental push parser handle. *)
type ocaml_serde_push_t = ocaml_serde_push structure

(** Ctypes descriptor for ocaml_serde_push_t. *)
val ocaml_serde_push_t : ocaml_serde_push_t typ

(**  Allocates and initializes an incremental non-blocking push JSON   parser.
    @param () Unit argument.
    @return Wrapped call result. *)
val ocaml_serde_push_new : unit -> (ocaml_serde_push_t ptr, ocaml_serde_error_t) result

(**  Releases an `ocaml_serde_push_t` handle and its internal buffer.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_push_close : ocaml_serde_push_t ptr -> (unit, ocaml_serde_error_t) result

(**  Feeds a chunk of UTF-8 JSON bytes into an active push parser.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_push_feed : ocaml_serde_push_t ptr -> string -> Unsigned.size_t -> (unit, ocaml_serde_error_t) result

(**  Queries current buffered byte length and container depth of `push`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_push_status : ocaml_serde_push_t ptr -> ((Unsigned.size_t * int32), ocaml_serde_error_t) result

(**  Finalizes an incremental push parser, returning the parsed root DOM   node and resetting the push buffer for reuse.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_push_finish : ocaml_serde_push_t ptr -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Parses a case-rule name (`"snake_case"`, `"camelCase"`,   `"PascalCase"`,   `"SCREAMING_SNAKE_CASE"`, `"kebab-case"`, `"SCREAMING-KEBAB-CASE"`,   `"Train-Case"`, `"lowercase"`, `"UPPERCASE"`, `"none"`) into   `ocaml_serde_case_rule_t`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_case_parse : string -> (int32, ocaml_serde_error_t) result

(**  Returns the canonical string spelling of a case rule tag.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_case_to_string : int32 -> (char ptr, ocaml_serde_error_t) result

(**  Rewrites `ident` according to `rule` via `cdd_serde_transform_case`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_case_transform : string -> int32 -> (char ptr, ocaml_serde_error_t) result

(**  Replaces all occurrences of non-empty `from_pat` with `to_pat` in   `input` via `cdd_serde_replace_str`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_str_replace : string -> string -> string -> (char ptr, ocaml_serde_error_t) result

(**  Opaque handle to a dynamic or static `cdd_enum_info` descriptor. *)
type ocaml_serde_enum_meta

(** Ctypes structure descriptor for ocaml_serde_enum_meta. *)
val ocaml_serde_enum_meta : ocaml_serde_enum_meta structure typ

(**  Typedef alias for opaque enum reflection descriptor handle. *)
type ocaml_serde_enum_meta_t = ocaml_serde_enum_meta structure

(** Ctypes descriptor for ocaml_serde_enum_meta_t. *)
val ocaml_serde_enum_meta_t : ocaml_serde_enum_meta_t typ

(**  Allocates a dynamic `cdd_enum_info` builder handle with container-wide   `rename_all` case rule.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_enum_meta_new : string -> int32 -> (ocaml_serde_enum_meta_t ptr, ocaml_serde_error_t) result

(**  Releases an `ocaml_serde_enum_meta_t` handle.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_enum_meta_close : ocaml_serde_enum_meta_t ptr -> (unit, ocaml_serde_error_t) result

(**  Appends a variant to an unsealed `ocaml_serde_enum_meta_t` builder.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_enum_meta_add_variant : ocaml_serde_enum_meta_t ptr -> string -> string -> int32 -> int32 -> int32 -> (unit, ocaml_serde_error_t) result

(**  Appends an accepted deserialization alias to the variant at   `variant_idx` on an unsealed `ocaml_serde_enum_meta_t`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_enum_meta_add_alias : ocaml_serde_enum_meta_t ptr -> Unsigned.size_t -> string -> (unit, ocaml_serde_error_t) result

(**  Finalizes an `ocaml_serde_enum_meta_t` builder into a live immutable   `struct cdd_enum_info` table and optionally registers it globally when   `register_globally != 0`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_enum_meta_seal : ocaml_serde_enum_meta_t ptr -> int32 -> (unit, ocaml_serde_error_t) result

(**  Wraps a static C `const struct cdd_enum_info ` pointer (or looks up   by registered `name` when `raw_enum_info_ptr == 0`) into a borrowed   `ocaml_serde_enum_meta_t` handle.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_enum_meta_from_c : Unsigned.size_t -> string -> (ocaml_serde_enum_meta_t ptr, ocaml_serde_error_t) result

(**  Resolves an integer enum value `int_val` to its canonical wire string   (failing with `SKIPPED_VARIANT` if `skip != 0`, or `UNKNOWN_VARIANT`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_enum_to_wire : ocaml_serde_enum_meta_t ptr -> int32 -> (char ptr, ocaml_serde_error_t) result

(**  Resolves a wire string (matching wire name, aliases, optional ASCII   `case_insensitive` fold, or `\@serde(other)` fallback) to its integer tag.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_enum_of_wire : ocaml_serde_enum_meta_t ptr -> string -> int32 -> ((int32 * int32), ocaml_serde_error_t) result

(**  Queries variant count and variant metadata at `idx` on a sealed enum.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_enum_variant_info : ocaml_serde_enum_meta_t ptr -> Unsigned.size_t -> ((Unsigned.size_t * char ptr * int32 * int32), ocaml_serde_error_t) result

(**  Opaque handle to a dynamic or static `cdd_type_info` descriptor. *)
type ocaml_serde_type_meta

(** Ctypes structure descriptor for ocaml_serde_type_meta. *)
val ocaml_serde_type_meta : ocaml_serde_type_meta structure typ

(**  Typedef alias for opaque struct reflection descriptor handle. *)
type ocaml_serde_type_meta_t = ocaml_serde_type_meta structure

(** Ctypes descriptor for ocaml_serde_type_meta_t. *)
val ocaml_serde_type_meta_t : ocaml_serde_type_meta_t typ

(**  Allocates a dynamic `cdd_type_info` builder handle. If `struct_size`   is `0`, offsets and total size are laid out automatically as fields are   added!
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_type_meta_new : string -> Unsigned.size_t -> int32 -> Unsigned.size_t -> (ocaml_serde_type_meta_t ptr, ocaml_serde_error_t) result

(**  Releases an `ocaml_serde_type_meta_t` handle.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_type_meta_close : ocaml_serde_type_meta_t ptr -> (unit, ocaml_serde_error_t) result

(** Foreign C declaration. *)
type ocaml_serde_field_spec_pod

(** Ctypes structure descriptor for ocaml_serde_field_spec_pod. *)
val ocaml_serde_field_spec_pod : ocaml_serde_field_spec_pod structure typ

(**  Minimum numeric bound (active when `fs_has_min != 0`). *)
val ocaml_serde_field_spec_pod_fs_min_val : (float, ocaml_serde_field_spec_pod structure) field

(**  Maximum numeric bound (active when `fs_has_max != 0`). *)
val ocaml_serde_field_spec_pod_fs_max_val : (float, ocaml_serde_field_spec_pod structure) field

(**  Minimum string/array length (active when `fs_has_min_len != 0`). *)
val ocaml_serde_field_spec_pod_fs_min_len : (int64, ocaml_serde_field_spec_pod structure) field

(**  Maximum string/array length (active when `fs_has_max_len != 0`). *)
val ocaml_serde_field_spec_pod_fs_max_len : (int64, ocaml_serde_field_spec_pod structure) field

(**  Non-zero when `fs_min_val` is enforced. *)
val ocaml_serde_field_spec_pod_fs_has_min : (int32, ocaml_serde_field_spec_pod structure) field

(**  Non-zero when `fs_max_val` is enforced. *)
val ocaml_serde_field_spec_pod_fs_has_max : (int32, ocaml_serde_field_spec_pod structure) field

(**  Non-zero when `fs_min_len` is enforced. *)
val ocaml_serde_field_spec_pod_fs_has_min_len : (int32, ocaml_serde_field_spec_pod structure) field

(**  Non-zero when `fs_max_len` is enforced. *)
val ocaml_serde_field_spec_pod_fs_has_max_len : (int32, ocaml_serde_field_spec_pod structure) field

(**  Non-zero when field is required during deserialization. *)
val ocaml_serde_field_spec_pod_fs_required : (int32, ocaml_serde_field_spec_pod structure) field

(**  Non-zero when pointer/optional field accepts JSON `null`. *)
val ocaml_serde_field_spec_pod_fs_nullable : (int32, ocaml_serde_field_spec_pod structure) field

(**  Non-zero when nested object fields are flattened inline. *)
val ocaml_serde_field_spec_pod_fs_flatten : (int32, ocaml_serde_field_spec_pod structure) field

(**  Non-zero to omit field during serialization. *)
val ocaml_serde_field_spec_pod_fs_skip_ser : (int32, ocaml_serde_field_spec_pod structure) field

(**  Non-zero to ignore field during deserialization. *)
val ocaml_serde_field_spec_pod_fs_skip_de : (int32, ocaml_serde_field_spec_pod structure) field

(**  Non-zero when `fs_min_val` is strictly exclusive. *)
val ocaml_serde_field_spec_pod_fs_exclusive_min : (int32, ocaml_serde_field_spec_pod structure) field

(**  Non-zero when `fs_max_val` is strictly exclusive. *)
val ocaml_serde_field_spec_pod_fs_exclusive_max : (int32, ocaml_serde_field_spec_pod structure) field

(**  Non-zero when array elements must be pairwise unique. *)
val ocaml_serde_field_spec_pod_fs_unique_items : (int32, ocaml_serde_field_spec_pod structure) field

(**  Typedef alias for reflected field specification POD struct. *)
type ocaml_serde_field_spec_pod_t = ocaml_serde_field_spec_pod structure

(** Ctypes descriptor for ocaml_serde_field_spec_pod_t. *)
val ocaml_serde_field_spec_pod_t : ocaml_serde_field_spec_pod_t typ

(**  Appends a scalar, string, enum, nested-object, or dynamic-array field   descriptor to an unsealed `ocaml_serde_type_meta_t` builder.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @param _arg_6 Input argument.
    @param _arg_7 Input argument.
    @param _arg_8 Input argument.
    @param _arg_9 Input argument.
    @param _arg_10 Input argument.
    @param _arg_11 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_type_meta_add_field : ocaml_serde_type_meta_t ptr -> string -> string -> string -> string -> string -> int32 -> int32 -> Unsigned.size_t -> Unsigned.size_t -> Unsigned.size_t -> ocaml_serde_field_spec_pod_t ptr -> (unit, ocaml_serde_error_t) result

(**  Appends a deserialization alias to field `field_idx` on an unsealed   `ocaml_serde_type_meta_t`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_type_meta_add_alias : ocaml_serde_type_meta_t ptr -> Unsigned.size_t -> string -> (unit, ocaml_serde_error_t) result

(**  Seals a dynamic `ocaml_serde_type_meta_t` into a live `struct   cdd_type_info` descriptor and optionally registers it in `cdd_reflect`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_type_meta_seal : ocaml_serde_type_meta_t ptr -> int32 -> (unit, ocaml_serde_error_t) result

(**  Wraps a static C `const struct cdd_type_info ` pointer (or looks up   by registered `lookup_name` when `raw_type_info_ptr == 0`) into a borrowed   `ocaml_serde_type_meta_t` handle.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_type_meta_from_c : Unsigned.size_t -> string -> (ocaml_serde_type_meta_t ptr, ocaml_serde_error_t) result

(**  Queries struct name, byte size, and field count of a sealed   `type_meta`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_type_meta_info : ocaml_serde_type_meta_t ptr -> ((char ptr * Unsigned.size_t * Unsigned.size_t), ocaml_serde_error_t) result

(**  Emits a Draft 2020-12 / OpenAPI 3.2 JSON Schema string for `meta` via   `cdd_reflect_to_json_schema`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_type_meta_json_schema : ocaml_serde_type_meta_t ptr -> (char ptr, ocaml_serde_error_t) result

(**  Opaque handle owning/borrowing a live reflected C struct instance. *)
type ocaml_serde_c_inst

(** Ctypes structure descriptor for ocaml_serde_c_inst. *)
val ocaml_serde_c_inst : ocaml_serde_c_inst structure typ

(**  Typedef alias for opaque reflected C struct instance handle. *)
type ocaml_serde_c_inst_t = ocaml_serde_c_inst structure

(** Ctypes descriptor for ocaml_serde_c_inst_t. *)
val ocaml_serde_c_inst_t : ocaml_serde_c_inst_t typ

(**  Allocates a default-initialized reflected C struct instance from   `meta` via `cdd_reflect_struct_default`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_new : ocaml_serde_type_meta_t ptr -> (ocaml_serde_c_inst_t ptr, ocaml_serde_error_t) result

(**  Releases an `ocaml_serde_c_inst_t` handle (running   `cdd_reflect_struct_cleanup` + freeing struct memory when owned).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_close : ocaml_serde_c_inst_t ptr -> (unit, ocaml_serde_error_t) result

(**  Imports a raw C struct pointer (`uintptr_t`) as an owned (`take != 0`)   or borrowed (`take == 0`) `ocaml_serde_c_inst_t` handle.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_from_ptr : ocaml_serde_type_meta_t ptr -> Unsigned.size_t -> int32 -> int32 -> (ocaml_serde_c_inst_t ptr, ocaml_serde_error_t) result

(**  Queries the raw C struct address (`uintptr_t`) of `inst`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_as_ptr : ocaml_serde_c_inst_t ptr -> (Unsigned.size_t, ocaml_serde_error_t) result

(**  Deep-copies `inst` via `cdd_reflect_struct_deepcopy`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_deepcopy : ocaml_serde_c_inst_t ptr -> (ocaml_serde_c_inst_t ptr, ocaml_serde_error_t) result

(**  Tests structural equality of two reflected C struct instances via   `cdd_reflect_struct_eq`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_equals : ocaml_serde_c_inst_t ptr -> ocaml_serde_c_inst_t ptr -> (int32, ocaml_serde_error_t) result

(**  Validates all fields of `inst` against their `cdd_field_info`   constraints via `cdd_reflect_validate`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_validate : ocaml_serde_c_inst_t ptr -> (unit, ocaml_serde_error_t) result

(**  Reads a signed 64-bit integer (or widened narrower int / enum / bool)   at nested path or field name `path` on `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_get_i64 : ocaml_serde_c_inst_t ptr -> string -> (int64, ocaml_serde_error_t) result

(**  Writes a signed 64-bit integer (or narrower int / enum / bool) at   `path` on mutable `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_set_i64 : ocaml_serde_c_inst_t ptr -> string -> int64 -> (unit, ocaml_serde_error_t) result

(**  Reads a boolean (`0` or `1`) at `path` on `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_get_bool : ocaml_serde_c_inst_t ptr -> string -> (int32, ocaml_serde_error_t) result

(**  Writes a boolean (`0` or `1`) at `path` on mutable `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_set_bool : ocaml_serde_c_inst_t ptr -> string -> int32 -> (unit, ocaml_serde_error_t) result

(**  Reads a `double` at `path` on `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_get_double : ocaml_serde_c_inst_t ptr -> string -> (float, ocaml_serde_error_t) result

(**  Writes a finite `double` at `path` on mutable `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_set_double : ocaml_serde_c_inst_t ptr -> string -> float -> (unit, ocaml_serde_error_t) result

(**  Reads a nullable `char ` string field at `path` on `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_get_string : ocaml_serde_c_inst_t ptr -> string -> ((int32 * char ptr), ocaml_serde_error_t) result

(**  Writes a `char ` string field (or `NULL` when `is_null != 0`) at   `path` on mutable `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_set_string : ocaml_serde_c_inst_t ptr -> string -> int32 -> string -> (unit, ocaml_serde_error_t) result

(**  Serializes `inst` directly into a newly allocated JSON object DOM node   via `cdd_reflect_to_json_object` (zero JSON text parsing!).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_to_dom : ocaml_serde_c_inst_t ptr -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Hydrates a newly allocated C struct instance of `meta` directly from   a JSON object DOM node via `cdd_reflect_from_json_object` (zero JSON text!).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_from_dom : ocaml_serde_type_meta_t ptr -> ocaml_serde_node_t ptr -> (ocaml_serde_c_inst_t ptr, ocaml_serde_error_t) result

(**  Serializes `inst` to a compact JSON string (`format = 0`) or   `application/x-www-form-urlencoded` string (`format = 1`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_serialize : ocaml_serde_c_inst_t ptr -> int32 -> (char ptr, ocaml_serde_error_t) result

(**  Deserializes a JSON string (`format = 0`), `x-www-form-urlencoded`   string (`format = 1`), or `\n`-separated CLI argument list (`format = 2`)   into a newly allocated C struct instance of `meta`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_deserialize : ocaml_serde_type_meta_t ptr -> int32 -> string -> (ocaml_serde_c_inst_t ptr, ocaml_serde_error_t) result

(**  Computes an RFC 7396 Merge Patch JSON string transforming `src` into   `dst` via `cdd_reflect_merge_patch`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_diff_merge : ocaml_serde_c_inst_t ptr -> ocaml_serde_c_inst_t ptr -> (char ptr, ocaml_serde_error_t) result

(**  Applies an RFC 7396 Merge Patch (`is_json_patch = 0`) or RFC 6902 JSON   Patch (`is_json_patch = 1`) onto mutable `inst` in place.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_c_inst_apply_patch : ocaml_serde_c_inst_t ptr -> int32 -> string -> (unit, ocaml_serde_error_t) result

(**  Quotes a SQL table or column identifier safely for `dialect` (`"id"`   with doubled `""` for SQLite/Postgres/Db2/ODBC, `` `id` `` with doubled   `` `` `` for MySQL).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_quote_ident : int32 -> string -> (char ptr, ocaml_serde_error_t) result

(**  Formats a 1-based parameter placeholder for `dialect` (`$1..$N` on   `POSTGRES`, `?` on `SQLITE`/`MYSQL`/`DB2`/`ODBC`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_placeholder : int32 -> int32 -> (char ptr, ocaml_serde_error_t) result

(**  Encodes a JSON array DOM node of scalars/nulls into a PostgreSQL text   array wire literal (`as_array_ctor == 0`) or `ARRAY\[...\]` SQL expression   (`as_array_ctor != 0`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_pg_array_encode : ocaml_serde_node_t ptr -> int32 -> (char ptr, ocaml_serde_error_t) result

(**  Parses a PostgreSQL text array wire literal or `ARRAY\[...\]` SQL   expression into a JSON array DOM node of strings / numbers / booleans /   nulls (forcing all non-NULL elements to JSON strings when `string_mode !=   0`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_pg_array_decode : string -> int32 -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Synthesizes a dialect-specific `CREATE TABLE` DDL statement from a   sealed `ocaml_serde_type_meta_t` schema.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_emit_create_table : int32 -> string -> string -> int32 -> ocaml_serde_type_meta_t ptr -> (char ptr, ocaml_serde_error_t) result

(**  Parses a SQL `CREATE TABLE` DDL statement into a sealed dynamic   `ocaml_serde_type_meta_t` schema and extracts the unquoted table and primary   key column names.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_parse_create_table : string -> ((char ptr * char ptr * ocaml_serde_type_meta_t ptr), ocaml_serde_error_t) result

(**  Opaque handle to a typed multi-row/multi-column SQL cell buffer. *)
type ocaml_serde_sql_buf

(** Ctypes structure descriptor for ocaml_serde_sql_buf. *)
val ocaml_serde_sql_buf : ocaml_serde_sql_buf structure typ

(**  Typedef alias for opaque SQL bind and hydration cell buffer. *)
type ocaml_serde_sql_buf_t = ocaml_serde_sql_buf structure

(** Ctypes descriptor for ocaml_serde_sql_buf_t. *)
val ocaml_serde_sql_buf_t : ocaml_serde_sql_buf_t typ

(**  Allocates a tabular `rows x cols` SQL cell buffer for rowset hydration   and parameterized DML binding.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_buf_new : Unsigned.size_t -> Unsigned.size_t -> (ocaml_serde_sql_buf_t ptr, ocaml_serde_error_t) result

(**  Releases an `ocaml_serde_sql_buf_t` handle and all owned cell bytes.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_buf_close : ocaml_serde_sql_buf_t ptr -> (unit, ocaml_serde_error_t) result

(**  Queries `(n_rows, n_cols)` dimensions of `buf`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_buf_dims : ocaml_serde_sql_buf_t ptr -> ((Unsigned.size_t * Unsigned.size_t), ocaml_serde_error_t) result

(**  Sets the column identifier for column `col` (`0 <= col < n_cols`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_buf_set_col_name : ocaml_serde_sql_buf_t ptr -> Unsigned.size_t -> string -> (unit, ocaml_serde_error_t) result

(**  Queries the column identifier for column `col`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_buf_get_col_name : ocaml_serde_sql_buf_t ptr -> Unsigned.size_t -> (char ptr, ocaml_serde_error_t) result

(**  Stores a `NULL`, `BOOL`, `I32`, `I64`, `U64`, or `F64` cell at   `(row, col)`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_buf_set_scalar : ocaml_serde_sql_buf_t ptr -> Unsigned.size_t -> Unsigned.size_t -> int32 -> int64 -> float -> (unit, ocaml_serde_error_t) result

(**  Stores a signed 128-bit integer cell at `(row, col)`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_buf_set_i128 : ocaml_serde_sql_buf_t ptr -> Unsigned.size_t -> Unsigned.size_t -> ocaml_serde_i128_pod_t ptr -> (unit, ocaml_serde_error_t) result

(** Foreign C declaration. *)
type ocaml_serde_decimal_pod

(** Ctypes structure descriptor for ocaml_serde_decimal_pod. *)
val ocaml_serde_decimal_pod : ocaml_serde_decimal_pod structure typ

(**  Four little-endian base-1,000,000,000 unsigned limbs (36-38     digits). *)
val ocaml_serde_decimal_pod_dec_limbs : (Unsigned.uint32 Ctypes.carray, ocaml_serde_decimal_pod structure) field

(**  Fractional base-10 scale (`0..38`). *)
val ocaml_serde_decimal_pod_dec_scale : (int32, ocaml_serde_decimal_pod structure) field

(**  Algebraic sign (`0` non-negative, `1` negative). *)
val ocaml_serde_decimal_pod_dec_sign : (int32, ocaml_serde_decimal_pod structure) field

(**  Non-zero if value represents SQL `NaN` (`DECFLOAT`). *)
val ocaml_serde_decimal_pod_dec_is_nan : (int32, ocaml_serde_decimal_pod structure) field

(**  Typedef alias for 38-digit fixed-point decimal POD struct. *)
type ocaml_serde_decimal_pod_t = ocaml_serde_decimal_pod structure

(** Ctypes descriptor for ocaml_serde_decimal_pod_t. *)
val ocaml_serde_decimal_pod_t : ocaml_serde_decimal_pod_t typ

(**  Stores a 38-digit fixed-point decimal cell at `(row, col)`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_buf_set_decimal : ocaml_serde_sql_buf_t ptr -> Unsigned.size_t -> Unsigned.size_t -> ocaml_serde_decimal_pod_t ptr -> (unit, ocaml_serde_error_t) result

(**  Stores a binary-safe `TEXT`, `BLOB`, `SCALAR_ARRAY`, or `JSON` byte   slice cell at `(row, col)`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_buf_set_bytes : ocaml_serde_sql_buf_t ptr -> Unsigned.size_t -> Unsigned.size_t -> int32 -> string -> Unsigned.size_t -> (unit, ocaml_serde_error_t) result

(**  Inspects a cell at `(row, col)` in `buf`, returning its discriminator   tag and scalar/128-bit/decimal/byte payloads.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_buf_get_cell : ocaml_serde_sql_buf_t ptr -> Unsigned.size_t -> Unsigned.size_t -> ((int32 * int64 * float * ocaml_serde_i128_pod_t * ocaml_serde_decimal_pod_t * Unsigned.uint8 ptr * Unsigned.size_t), ocaml_serde_error_t) result

(**  Formats cell `(row, col)` as a dialect-safe SQL literal (`NULL`,   `TRUE`/`1`, `'escaped''text'`, `X'...'`/`'\\x...'`, exact decimal, etc.).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_cell_to_literal : int32 -> ocaml_serde_sql_buf_t ptr -> Unsigned.size_t -> Unsigned.size_t -> (char ptr, ocaml_serde_error_t) result

(**  Parses a SQL literal token (`NULL`, `TRUE`/`FALSE`, integer, decimal,   `'...'` string, `X'...'` / `E'\\x...'` hex blob) into cell `(row, col)` of   `buf`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_cell_of_literal : int32 -> string -> ocaml_serde_sql_buf_t ptr -> Unsigned.size_t -> Unsigned.size_t -> (unit, ocaml_serde_error_t) result

(**  Converts all rows of `buf` into a JSON array of JSON objects keyed by   column names (zero intermediate text parsing!).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_buf_to_dom : ocaml_serde_sql_buf_t ptr -> (ocaml_serde_node_t ptr, ocaml_serde_error_t) result

(**  Populates a new `ocaml_serde_sql_buf_t` from a JSON array of JSON   objects (inferring union of column names in first-seen order when `cols_csv`   is `""`, or using comma-separated `cols_csv` column order).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_buf_from_dom : ocaml_serde_node_t ptr -> string -> (ocaml_serde_sql_buf_t ptr, ocaml_serde_error_t) result

(**  Hydrates row `row` of `buf` directly into a reflected C struct   instance of `meta` (matching column names against field `wire_name`,   `de_wire_name`, `name`, and `aliases`; enforcing single-row cardinality when   `require_single_row != 0`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_hydrate_c_inst : ocaml_serde_type_meta_t ptr -> ocaml_serde_sql_buf_t ptr -> Unsigned.size_t -> int32 -> (ocaml_serde_c_inst_t ptr, ocaml_serde_error_t) result

(**  Dehydrates a reflected C struct instance `inst` into row `row` of   `buf` (populating column names on row `0`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_dehydrate_c_inst : ocaml_serde_c_inst_t ptr -> ocaml_serde_sql_buf_t ptr -> Unsigned.size_t -> (unit, ocaml_serde_error_t) result

(**  Synthesizes parameterized SQL DML statements across all 5 dialects:   - `dml_kind = 0`: `SELECT <cols> FROM <tbl> \[WHERE <pk> = <p1>\]`   - `dml_kind = 1`: `INSERT INTO <tbl> (<cols>) VALUES (...), ...` (`n_rows >=   1` batch!)   - `dml_kind = 2`: `UPDATE <tbl> SET <dirty_cols> WHERE <pk> = <p_last>`   - `dml_kind = 3`: Dialect-native `UPSERT` (`ON CONFLICT DO UPDATE`, `ON   DUPLICATE KEY UPDATE`, or `MERGE INTO` for Db2/ODBC!)   - `dml_kind = 4`: ` <pk_or_col> IN (<p1>, ..., <pN>)` (or `1 = 0` when
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @param _arg_6 Input argument.
    @return Wrapped call result. *)
val ocaml_serde_sql_build_dml : int32 -> int32 -> string -> string -> string -> Unsigned.size_t -> int64 -> (char ptr, ocaml_serde_error_t) result

(** Foreign C declaration. *)
module Ocaml_serde_json_kind : sig
  (** Enumerator constant. *)
  val ocaml_serde_json_null : int

  (** Enumerator constant. *)
  val ocaml_serde_json_bool : int

  (** Enumerator constant. *)
  val ocaml_serde_json_number : int

  (** Enumerator constant. *)
  val ocaml_serde_json_string : int

  (** Enumerator constant. *)
  val ocaml_serde_json_array : int

  (** Enumerator constant. *)
  val ocaml_serde_json_object : int

  (** Polymorphic variant representation. *)
  type t = [
    | `OCAML_SERDE_JSON_NULL  (** Enumerator tag. *)
    | `OCAML_SERDE_JSON_BOOL  (** Enumerator tag. *)
    | `OCAML_SERDE_JSON_NUMBER  (** Enumerator tag. *)
    | `OCAML_SERDE_JSON_STRING  (** Enumerator tag. *)
    | `OCAML_SERDE_JSON_ARRAY  (** Enumerator tag. *)
    | `OCAML_SERDE_JSON_OBJECT  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Folds an enum return status and output value into a [result].
      @param code Returned enum status ([0] denotes success).
      @param ok_val Output value when [code] is [0].
      @return [Ok ok_val] when [to_int code = 0], otherwise [Error code]. *)
  val to_result : t -> 'a -> ('a, t) result

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type ocaml_serde_json_kind = Ocaml_serde_json_kind.t

(** Ctypes view for ocaml_serde_json_kind. *)
val ocaml_serde_json_kind : ocaml_serde_json_kind typ

(** Foreign C declaration. *)
module Ocaml_serde_num_kind : sig
  (** Enumerator constant. *)
  val ocaml_serde_num_double : int

  (** Enumerator constant. *)
  val ocaml_serde_num_int64 : int

  (** Enumerator constant. *)
  val ocaml_serde_num_uint64 : int

  (** Enumerator constant. *)
  val ocaml_serde_num_int128 : int

  (** Enumerator constant. *)
  val ocaml_serde_num_uint128 : int

  (** Polymorphic variant representation. *)
  type t = [
    | `OCAML_SERDE_NUM_DOUBLE  (** Enumerator tag. *)
    | `OCAML_SERDE_NUM_INT64  (** Enumerator tag. *)
    | `OCAML_SERDE_NUM_UINT64  (** Enumerator tag. *)
    | `OCAML_SERDE_NUM_INT128  (** Enumerator tag. *)
    | `OCAML_SERDE_NUM_UINT128  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Folds an enum return status and output value into a [result].
      @param code Returned enum status ([0] denotes success).
      @param ok_val Output value when [code] is [0].
      @return [Ok ok_val] when [to_int code = 0], otherwise [Error code]. *)
  val to_result : t -> 'a -> ('a, t) result

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type ocaml_serde_num_kind = Ocaml_serde_num_kind.t

(** Ctypes view for ocaml_serde_num_kind. *)
val ocaml_serde_num_kind : ocaml_serde_num_kind typ

(** Foreign C declaration. *)
module Ocaml_serde_case_rule : sig
  (** Enumerator constant. *)
  val ocaml_serde_case_none : int

  (** Enumerator constant. *)
  val ocaml_serde_case_lowercase : int

  (** Enumerator constant. *)
  val ocaml_serde_case_uppercase : int

  (** Enumerator constant. *)
  val ocaml_serde_case_pascal_case : int

  (** Enumerator constant. *)
  val ocaml_serde_case_camel_case : int

  (** Enumerator constant. *)
  val ocaml_serde_case_snake_case : int

  (** Enumerator constant. *)
  val ocaml_serde_case_screaming_snake_case : int

  (** Enumerator constant. *)
  val ocaml_serde_case_kebab_case : int

  (** Enumerator constant. *)
  val ocaml_serde_case_screaming_kebab_case : int

  (** Enumerator constant. *)
  val ocaml_serde_case_train_case : int

  (** Polymorphic variant representation. *)
  type t = [
    | `OCAML_SERDE_CASE_NONE  (** Enumerator tag. *)
    | `OCAML_SERDE_CASE_LOWERCASE  (** Enumerator tag. *)
    | `OCAML_SERDE_CASE_UPPERCASE  (** Enumerator tag. *)
    | `OCAML_SERDE_CASE_PASCAL_CASE  (** Enumerator tag. *)
    | `OCAML_SERDE_CASE_CAMEL_CASE  (** Enumerator tag. *)
    | `OCAML_SERDE_CASE_SNAKE_CASE  (** Enumerator tag. *)
    | `OCAML_SERDE_CASE_SCREAMING_SNAKE_CASE  (** Enumerator tag. *)
    | `OCAML_SERDE_CASE_KEBAB_CASE  (** Enumerator tag. *)
    | `OCAML_SERDE_CASE_SCREAMING_KEBAB_CASE  (** Enumerator tag. *)
    | `OCAML_SERDE_CASE_TRAIN_CASE  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Folds an enum return status and output value into a [result].
      @param code Returned enum status ([0] denotes success).
      @param ok_val Output value when [code] is [0].
      @return [Ok ok_val] when [to_int code = 0], otherwise [Error code]. *)
  val to_result : t -> 'a -> ('a, t) result

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type ocaml_serde_case_rule = Ocaml_serde_case_rule.t

(** Ctypes view for ocaml_serde_case_rule. *)
val ocaml_serde_case_rule : ocaml_serde_case_rule typ

(** Foreign C declaration. *)
module Ocaml_serde_field_kind : sig
  (** Enumerator constant. *)
  val ocaml_serde_field_unknown : int

  (** Enumerator constant. *)
  val ocaml_serde_field_integer : int

  (** Enumerator constant. *)
  val ocaml_serde_field_number : int

  (** Enumerator constant. *)
  val ocaml_serde_field_boolean : int

  (** Enumerator constant. *)
  val ocaml_serde_field_string : int

  (** Enumerator constant. *)
  val ocaml_serde_field_enum : int

  (** Enumerator constant. *)
  val ocaml_serde_field_object : int

  (** Enumerator constant. *)
  val ocaml_serde_field_array : int

  (** Polymorphic variant representation. *)
  type t = [
    | `OCAML_SERDE_FIELD_UNKNOWN  (** Enumerator tag. *)
    | `OCAML_SERDE_FIELD_INTEGER  (** Enumerator tag. *)
    | `OCAML_SERDE_FIELD_NUMBER  (** Enumerator tag. *)
    | `OCAML_SERDE_FIELD_BOOLEAN  (** Enumerator tag. *)
    | `OCAML_SERDE_FIELD_STRING  (** Enumerator tag. *)
    | `OCAML_SERDE_FIELD_ENUM  (** Enumerator tag. *)
    | `OCAML_SERDE_FIELD_OBJECT  (** Enumerator tag. *)
    | `OCAML_SERDE_FIELD_ARRAY  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Folds an enum return status and output value into a [result].
      @param code Returned enum status ([0] denotes success).
      @param ok_val Output value when [code] is [0].
      @return [Ok ok_val] when [to_int code = 0], otherwise [Error code]. *)
  val to_result : t -> 'a -> ('a, t) result

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type ocaml_serde_field_kind = Ocaml_serde_field_kind.t

(** Ctypes view for ocaml_serde_field_kind. *)
val ocaml_serde_field_kind : ocaml_serde_field_kind typ

(** Foreign C declaration. *)
module Ocaml_serde_sql_dialect : sig
  (** Enumerator constant. *)
  val ocaml_serde_sql_sqlite : int

  (** Enumerator constant. *)
  val ocaml_serde_sql_postgres : int

  (** Enumerator constant. *)
  val ocaml_serde_sql_mysql : int

  (** Enumerator constant. *)
  val ocaml_serde_sql_db2 : int

  (** Enumerator constant. *)
  val ocaml_serde_sql_odbc : int

  (** Polymorphic variant representation. *)
  type t = [
    | `OCAML_SERDE_SQL_SQLITE  (** Enumerator tag. *)
    | `OCAML_SERDE_SQL_POSTGRES  (** Enumerator tag. *)
    | `OCAML_SERDE_SQL_MYSQL  (** Enumerator tag. *)
    | `OCAML_SERDE_SQL_DB2  (** Enumerator tag. *)
    | `OCAML_SERDE_SQL_ODBC  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Folds an enum return status and output value into a [result].
      @param code Returned enum status ([0] denotes success).
      @param ok_val Output value when [code] is [0].
      @return [Ok ok_val] when [to_int code = 0], otherwise [Error code]. *)
  val to_result : t -> 'a -> ('a, t) result

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type ocaml_serde_sql_dialect = Ocaml_serde_sql_dialect.t

(** Ctypes view for ocaml_serde_sql_dialect. *)
val ocaml_serde_sql_dialect : ocaml_serde_sql_dialect typ

(** Foreign C declaration. *)
module Ocaml_serde_sql_cell_kind : sig
  (** Enumerator constant. *)
  val ocaml_serde_cell_null : int

  (** Enumerator constant. *)
  val ocaml_serde_cell_bool : int

  (** Enumerator constant. *)
  val ocaml_serde_cell_i32 : int

  (** Enumerator constant. *)
  val ocaml_serde_cell_i64 : int

  (** Enumerator constant. *)
  val ocaml_serde_cell_u64 : int

  (** Enumerator constant. *)
  val ocaml_serde_cell_i128 : int

  (** Enumerator constant. *)
  val ocaml_serde_cell_f64 : int

  (** Enumerator constant. *)
  val ocaml_serde_cell_decimal : int

  (** Enumerator constant. *)
  val ocaml_serde_cell_text : int

  (** Enumerator constant. *)
  val ocaml_serde_cell_blob : int

  (** Enumerator constant. *)
  val ocaml_serde_cell_scalar_array : int

  (** Enumerator constant. *)
  val ocaml_serde_cell_json : int

  (** Polymorphic variant representation. *)
  type t = [
    | `OCAML_SERDE_CELL_NULL  (** Enumerator tag. *)
    | `OCAML_SERDE_CELL_BOOL  (** Enumerator tag. *)
    | `OCAML_SERDE_CELL_I32  (** Enumerator tag. *)
    | `OCAML_SERDE_CELL_I64  (** Enumerator tag. *)
    | `OCAML_SERDE_CELL_U64  (** Enumerator tag. *)
    | `OCAML_SERDE_CELL_I128  (** Enumerator tag. *)
    | `OCAML_SERDE_CELL_F64  (** Enumerator tag. *)
    | `OCAML_SERDE_CELL_DECIMAL  (** Enumerator tag. *)
    | `OCAML_SERDE_CELL_TEXT  (** Enumerator tag. *)
    | `OCAML_SERDE_CELL_BLOB  (** Enumerator tag. *)
    | `OCAML_SERDE_CELL_SCALAR_ARRAY  (** Enumerator tag. *)
    | `OCAML_SERDE_CELL_JSON  (** Enumerator tag. *)
    | `Unknown of int  (** Unrecognized integer code. *)
  ]

  (** Converts integer code to variant.
      @param v Integer code.
      @return Decoded variant tag. *)
  val of_int : int -> t

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  val to_int : t -> int

  (** Folds an enum return status and output value into a [result].
      @param code Returned enum status ([0] denotes success).
      @param ok_val Output value when [code] is [0].
      @return [Ok ok_val] when [to_int code = 0], otherwise [Error code]. *)
  val to_result : t -> 'a -> ('a, t) result

  (** Ctypes view for enum values. *)
  val t_view : t typ
end

(** Foreign C declaration. *)
type ocaml_serde_sql_cell_kind = Ocaml_serde_sql_cell_kind.t

(** Ctypes view for ocaml_serde_sql_cell_kind. *)
val ocaml_serde_sql_cell_kind : ocaml_serde_sql_cell_kind typ

(** Foreign C declaration. *)
type ocaml_serde_json_kind_t = ocaml_serde_json_kind

(** Ctypes descriptor for ocaml_serde_json_kind_t. *)
val ocaml_serde_json_kind_t : ocaml_serde_json_kind_t typ

(** Foreign C declaration. *)
type ocaml_serde_num_kind_t = ocaml_serde_num_kind

(** Ctypes descriptor for ocaml_serde_num_kind_t. *)
val ocaml_serde_num_kind_t : ocaml_serde_num_kind_t typ

(** Foreign C declaration. *)
type ocaml_serde_case_rule_t = ocaml_serde_case_rule

(** Ctypes descriptor for ocaml_serde_case_rule_t. *)
val ocaml_serde_case_rule_t : ocaml_serde_case_rule_t typ

(** Foreign C declaration. *)
type ocaml_serde_field_kind_t = ocaml_serde_field_kind

(** Ctypes descriptor for ocaml_serde_field_kind_t. *)
val ocaml_serde_field_kind_t : ocaml_serde_field_kind_t typ

(** Foreign C declaration. *)
type ocaml_serde_sql_dialect_t = ocaml_serde_sql_dialect

(** Ctypes descriptor for ocaml_serde_sql_dialect_t. *)
val ocaml_serde_sql_dialect_t : ocaml_serde_sql_dialect_t typ

(** Foreign C declaration. *)
type ocaml_serde_sql_cell_kind_t = ocaml_serde_sql_cell_kind

(** Ctypes descriptor for ocaml_serde_sql_cell_kind_t. *)
val ocaml_serde_sql_cell_kind_t : ocaml_serde_sql_cell_kind_t typ

(** Companion C-stub ABI verification primitives. *)
module Stubs : sig
  (** Queries compiled C-stub ABI version.
      @param () Unit argument.
      @return Stub ABI version integer. *)
  val stub_abi_version : unit -> int

  (** Stub symbol ping for ocaml_serde_error_to_string.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_error_to_string : unit -> int

  (** Stub symbol ping for ocaml_serde_error_from_cdd.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_error_from_cdd : unit -> int

  (** Stub symbol ping for ocaml_serde_test_set_fail_alloc_at.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_test_set_fail_alloc_at : unit -> int

  (** Stub symbol ping for ocaml_serde_test_reset_alloc.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_test_reset_alloc : unit -> int

  (** Stub symbol ping for ocaml_serde_free_cstring.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_free_cstring : unit -> int

  (** Stub symbol ping for ocaml_serde_version.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_version : unit -> int

  (** Stub symbol ping for ocaml_serde_node_close.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_close : unit -> int

  (** Stub symbol ping for ocaml_serde_node_new_null.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_new_null : unit -> int

  (** Stub symbol ping for ocaml_serde_node_new_bool.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_new_bool : unit -> int

  (** Stub symbol ping for ocaml_serde_node_new_float.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_new_float : unit -> int

  (** Stub symbol ping for ocaml_serde_node_new_i64.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_new_i64 : unit -> int

  (** Stub symbol ping for ocaml_serde_node_new_u64.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_new_u64 : unit -> int

  (** Stub symbol ping for ocaml_serde_node_new_i128.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_new_i128 : unit -> int

  (** Stub symbol ping for ocaml_serde_node_new_u128.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_new_u128 : unit -> int

  (** Stub symbol ping for ocaml_serde_node_new_raw_number.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_new_raw_number : unit -> int

  (** Stub symbol ping for ocaml_serde_node_new_bytes.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_new_bytes : unit -> int

  (** Stub symbol ping for ocaml_serde_node_new_object.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_new_object : unit -> int

  (** Stub symbol ping for ocaml_serde_node_new_array.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_new_array : unit -> int

  (** Stub symbol ping for ocaml_serde_node_deep_copy.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_deep_copy : unit -> int

  (** Stub symbol ping for ocaml_serde_node_equals.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_equals : unit -> int

  (** Stub symbol ping for ocaml_serde_node_get_kind.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_get_kind : unit -> int

  (** Stub symbol ping for ocaml_serde_node_get_num_kind.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_get_num_kind : unit -> int

  (** Stub symbol ping for ocaml_serde_node_get_bool.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_get_bool : unit -> int

  (** Stub symbol ping for ocaml_serde_node_get_float.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_get_float : unit -> int

  (** Stub symbol ping for ocaml_serde_node_get_i64.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_get_i64 : unit -> int

  (** Stub symbol ping for ocaml_serde_node_get_u64.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_get_u64 : unit -> int

  (** Stub symbol ping for ocaml_serde_node_get_i128.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_get_i128 : unit -> int

  (** Stub symbol ping for ocaml_serde_node_get_u128.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_get_u128 : unit -> int

  (** Stub symbol ping for ocaml_serde_node_get_raw_number.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_get_raw_number : unit -> int

  (** Stub symbol ping for ocaml_serde_node_get_bytes.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_get_bytes : unit -> int

  (** Stub symbol ping for ocaml_serde_node_get_location.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_get_location : unit -> int

  (** Stub symbol ping for ocaml_serde_node_as_object.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_as_object : unit -> int

  (** Stub symbol ping for ocaml_serde_node_as_array.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_as_array : unit -> int

  (** Stub symbol ping for ocaml_serde_node_take_ptr.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_take_ptr : unit -> int

  (** Stub symbol ping for ocaml_serde_node_borrow_ptr.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_borrow_ptr : unit -> int

  (** Stub symbol ping for ocaml_serde_node_into_ptr.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_into_ptr : unit -> int

  (** Stub symbol ping for ocaml_serde_node_as_ptr.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_node_as_ptr : unit -> int

  (** Stub symbol ping for ocaml_serde_obj_close.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_obj_close : unit -> int

  (** Stub symbol ping for ocaml_serde_obj_to_node.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_obj_to_node : unit -> int

  (** Stub symbol ping for ocaml_serde_obj_count.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_obj_count : unit -> int

  (** Stub symbol ping for ocaml_serde_obj_entry_at.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_obj_entry_at : unit -> int

  (** Stub symbol ping for ocaml_serde_obj_has.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_obj_has : unit -> int

  (** Stub symbol ping for ocaml_serde_obj_get.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_obj_get : unit -> int

  (** Stub symbol ping for ocaml_serde_obj_set.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_obj_set : unit -> int

  (** Stub symbol ping for ocaml_serde_obj_remove.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_obj_remove : unit -> int

  (** Stub symbol ping for ocaml_serde_obj_clear.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_obj_clear : unit -> int

  (** Stub symbol ping for ocaml_serde_arr_close.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_arr_close : unit -> int

  (** Stub symbol ping for ocaml_serde_arr_to_node.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_arr_to_node : unit -> int

  (** Stub symbol ping for ocaml_serde_arr_count.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_arr_count : unit -> int

  (** Stub symbol ping for ocaml_serde_arr_get.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_arr_get : unit -> int

  (** Stub symbol ping for ocaml_serde_arr_append.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_arr_append : unit -> int

  (** Stub symbol ping for ocaml_serde_arr_insert.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_arr_insert : unit -> int

  (** Stub symbol ping for ocaml_serde_arr_replace.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_arr_replace : unit -> int

  (** Stub symbol ping for ocaml_serde_arr_remove.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_arr_remove : unit -> int

  (** Stub symbol ping for ocaml_serde_arr_clear.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_arr_clear : unit -> int

  (** Stub symbol ping for ocaml_serde_json_parse_slice.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_json_parse_slice : unit -> int

  (** Stub symbol ping for ocaml_serde_json_parse_bigstring.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_json_parse_bigstring : unit -> int

  (** Stub symbol ping for ocaml_serde_json_parse_file.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_json_parse_file : unit -> int

  (** Stub symbol ping for ocaml_serde_json_serialize.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_json_serialize : unit -> int

  (** Stub symbol ping for ocaml_serde_json_serialize_bigstring.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_json_serialize_bigstring : unit -> int

  (** Stub symbol ping for ocaml_serde_json_write_file.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_json_write_file : unit -> int

  (** Stub symbol ping for ocaml_serde_pointer_escape.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_pointer_escape : unit -> int

  (** Stub symbol ping for ocaml_serde_pointer_unescape.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_pointer_unescape : unit -> int

  (** Stub symbol ping for ocaml_serde_pointer_get.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_pointer_get : unit -> int

  (** Stub symbol ping for ocaml_serde_pointer_set.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_pointer_set : unit -> int

  (** Stub symbol ping for ocaml_serde_pointer_remove.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_pointer_remove : unit -> int

  (** Stub symbol ping for ocaml_serde_jsonpath_query.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_jsonpath_query : unit -> int

  (** Stub symbol ping for ocaml_serde_merge_patch.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_merge_patch : unit -> int

  (** Stub symbol ping for ocaml_serde_diff_json_patch.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_diff_json_patch : unit -> int

  (** Stub symbol ping for ocaml_serde_apply_json_patch.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_apply_json_patch : unit -> int

  (** Stub symbol ping for ocaml_serde_schema_validate.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_schema_validate : unit -> int

  (** Stub symbol ping for ocaml_serde_ndjson_parse_line.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_ndjson_parse_line : unit -> int

  (** Stub symbol ping for ocaml_serde_ndjson_parse_all.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_ndjson_parse_all : unit -> int

  (** Stub symbol ping for ocaml_serde_ndjson_serialize.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_ndjson_serialize : unit -> int

  (** Stub symbol ping for ocaml_serde_push_new.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_push_new : unit -> int

  (** Stub symbol ping for ocaml_serde_push_close.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_push_close : unit -> int

  (** Stub symbol ping for ocaml_serde_push_feed.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_push_feed : unit -> int

  (** Stub symbol ping for ocaml_serde_push_status.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_push_status : unit -> int

  (** Stub symbol ping for ocaml_serde_push_finish.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_push_finish : unit -> int

  (** Stub symbol ping for ocaml_serde_case_parse.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_case_parse : unit -> int

  (** Stub symbol ping for ocaml_serde_case_to_string.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_case_to_string : unit -> int

  (** Stub symbol ping for ocaml_serde_case_transform.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_case_transform : unit -> int

  (** Stub symbol ping for ocaml_serde_str_replace.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_str_replace : unit -> int

  (** Stub symbol ping for ocaml_serde_enum_meta_new.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_enum_meta_new : unit -> int

  (** Stub symbol ping for ocaml_serde_enum_meta_close.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_enum_meta_close : unit -> int

  (** Stub symbol ping for ocaml_serde_enum_meta_add_variant.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_enum_meta_add_variant : unit -> int

  (** Stub symbol ping for ocaml_serde_enum_meta_add_alias.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_enum_meta_add_alias : unit -> int

  (** Stub symbol ping for ocaml_serde_enum_meta_seal.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_enum_meta_seal : unit -> int

  (** Stub symbol ping for ocaml_serde_enum_meta_from_c.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_enum_meta_from_c : unit -> int

  (** Stub symbol ping for ocaml_serde_enum_to_wire.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_enum_to_wire : unit -> int

  (** Stub symbol ping for ocaml_serde_enum_of_wire.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_enum_of_wire : unit -> int

  (** Stub symbol ping for ocaml_serde_enum_variant_info.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_enum_variant_info : unit -> int

  (** Stub symbol ping for ocaml_serde_type_meta_new.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_type_meta_new : unit -> int

  (** Stub symbol ping for ocaml_serde_type_meta_close.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_type_meta_close : unit -> int

  (** Stub symbol ping for ocaml_serde_type_meta_add_field.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_type_meta_add_field : unit -> int

  (** Stub symbol ping for ocaml_serde_type_meta_add_alias.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_type_meta_add_alias : unit -> int

  (** Stub symbol ping for ocaml_serde_type_meta_seal.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_type_meta_seal : unit -> int

  (** Stub symbol ping for ocaml_serde_type_meta_from_c.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_type_meta_from_c : unit -> int

  (** Stub symbol ping for ocaml_serde_type_meta_info.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_type_meta_info : unit -> int

  (** Stub symbol ping for ocaml_serde_type_meta_json_schema.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_type_meta_json_schema : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_new.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_new : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_close.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_close : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_from_ptr.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_from_ptr : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_as_ptr.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_as_ptr : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_deepcopy.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_deepcopy : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_equals.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_equals : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_validate.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_validate : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_get_i64.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_get_i64 : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_set_i64.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_set_i64 : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_get_bool.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_get_bool : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_set_bool.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_set_bool : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_get_double.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_get_double : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_set_double.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_set_double : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_get_string.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_get_string : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_set_string.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_set_string : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_to_dom.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_to_dom : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_from_dom.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_from_dom : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_serialize.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_serialize : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_deserialize.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_deserialize : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_diff_merge.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_diff_merge : unit -> int

  (** Stub symbol ping for ocaml_serde_c_inst_apply_patch.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_c_inst_apply_patch : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_quote_ident.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_quote_ident : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_placeholder.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_placeholder : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_pg_array_encode.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_pg_array_encode : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_pg_array_decode.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_pg_array_decode : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_emit_create_table.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_emit_create_table : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_parse_create_table.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_parse_create_table : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_buf_new.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_buf_new : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_buf_close.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_buf_close : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_buf_dims.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_buf_dims : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_buf_set_col_name.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_buf_set_col_name : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_buf_get_col_name.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_buf_get_col_name : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_buf_set_scalar.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_buf_set_scalar : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_buf_set_i128.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_buf_set_i128 : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_buf_set_decimal.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_buf_set_decimal : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_buf_set_bytes.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_buf_set_bytes : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_buf_get_cell.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_buf_get_cell : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_cell_to_literal.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_cell_to_literal : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_cell_of_literal.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_cell_of_literal : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_buf_to_dom.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_buf_to_dom : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_buf_from_dom.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_buf_from_dom : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_hydrate_c_inst.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_hydrate_c_inst : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_dehydrate_c_inst.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_dehydrate_c_inst : unit -> int

  (** Stub symbol ping for ocaml_serde_sql_build_dml.
      @param () Unit argument.
      @return Zero status integer. *)
  val stub_ping_ocaml_serde_sql_build_dml : unit -> int
end


(** Converts a generated Ctypes {!Ocaml_serde_error.t} code into {!Ocaml_serde.Error.t}.
    @param err Generated Ctypes error enum variant.
    @return Unified {!Ocaml_serde.Error.t} value. *)
val to_serde_error : Ocaml_serde_error.t -> Ocaml_serde.Error.t

(** Maps a Ctypes FFI [result] into a unified [Ocaml_serde.Error.t] [result].
    @param res Result returned by any [Ocaml_serde_ctypes] FFI function.
    @return Equivalent result carrying {!Ocaml_serde.Error.t} on failure. *)
val lift_result : ('a, Ocaml_serde_error.t) result -> ('a, Ocaml_serde.Error.t) result
