(** Auto-generated OCaml Ctypes bindings for ocaml_serde_c. *)

open! Ctypes
open! Foreign

(** Opens the shared foreign library handle.
    @param () Unit trigger.
    @return Loaded dynamic library handle. *)
let _open_lib () =
  let env_path k =
    match Sys.getenv_opt k with
    | Some p when String.length p > 0 -> [ p ]
    | _ -> []
  in
  let candidates =
    env_path "OCAML_SERDE_C_LIB_PATH" @ env_path "OCAML_ORM_LIB_PATH" @ [
      "libocaml_serde_c.so";
      "libocaml_serde_c.dylib";
      "ocaml_serde_c.dll";
      "libocaml_serde_c.dll";
    ]
  in
  let handle =
    List.fold_left
      (fun acc filename ->
        if Option.is_some acc then acc
        else
          try Some (Dl.dlopen ~filename ~flags:[Dl.RTLD_NOW])
          with Dl.DL_error _ -> None)
      None candidates
  in
  Option.value handle
    ~default:(Dl.dlopen ?filename:None ~flags:[Dl.RTLD_NOW; Dl.RTLD_GLOBAL])

(** Cached foreign library handle. *)
let _lib = _open_lib ()

(** Built-in FFI error struct tag. *)
type cdd_ffi_error_t

(** Ctypes descriptor for cdd_ffi_error_t. *)
let cdd_ffi_error_t : cdd_ffi_error_t structure typ = structure "cdd_ffi_error_t"

(** Error status code field. *)
let cdd_ffi_error_t_code = field cdd_ffi_error_t "code" int

(** Optional error message field. *)
let cdd_ffi_error_t_message = field cdd_ffi_error_t "message" string_opt

(** Seals the cdd_ffi_error_t struct layout. *)
let () = seal cdd_ffi_error_t

(** Foreign C declaration. *)
module Ocaml_serde_error = struct
  (** Enumerator constant. *)
  let ocaml_serde_ok = 0

  (** Enumerator constant. *)
  let ocaml_serde_error_memory = 1

  (** Enumerator constant. *)
  let ocaml_serde_error_invalid_argument = 2

  (** Enumerator constant. *)
  let ocaml_serde_error_io = 3

  (** Enumerator constant. *)
  let ocaml_serde_error_system = 4

  (** Enumerator constant. *)
  let ocaml_serde_error_not_found = 5

  (** Enumerator constant. *)
  let ocaml_serde_error_parse = 6

  (** Enumerator constant. *)
  let ocaml_serde_error_not_supported = 7

  (** Enumerator constant. *)
  let ocaml_serde_error_type_mismatch = 8

  (** Enumerator constant. *)
  let ocaml_serde_error_missing_field = 9

  (** Enumerator constant. *)
  let ocaml_serde_error_unknown_field = 10

  (** Enumerator constant. *)
  let ocaml_serde_error_unknown_variant = 11

  (** Enumerator constant. *)
  let ocaml_serde_error_skipped_variant = 12

  (** Enumerator constant. *)
  let ocaml_serde_error_out_of_bounds = 13

  (** Enumerator constant. *)
  let ocaml_serde_error_numeric_overflow = 14

  (** Enumerator constant. *)
  let ocaml_serde_error_constraint_violation = 15

  (** Enumerator constant. *)
  let ocaml_serde_error_duplicate_key = 16

  (** Enumerator constant. *)
  let ocaml_serde_error_max_depth = 17

  (** Enumerator constant. *)
  let ocaml_serde_error_schema_validation = 18

  (** Enumerator constant. *)
  let ocaml_serde_error_patch_test_failed = 19

  (** Enumerator constant. *)
  let ocaml_serde_error_sql_syntax = 20

  (** Enumerator constant. *)
  let ocaml_serde_error_sql_cardinality = 21

  (** Enumerator constant. *)
  let ocaml_serde_error_closed_handle = 22

  (** Enumerator constant. *)
  let ocaml_serde_error_invalidated_handle = 23

  (** Enumerator constant. *)
  let ocaml_serde_error_borrowed_immutable = 24

  (** Enumerator constant. *)
  let ocaml_serde_error_buffer_too_small = 25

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
  let of_int v =
    if v = ocaml_serde_ok then `OCAML_SERDE_OK
    else if v = ocaml_serde_error_memory then `OCAML_SERDE_ERROR_MEMORY
    else if v = ocaml_serde_error_invalid_argument then `OCAML_SERDE_ERROR_INVALID_ARGUMENT
    else if v = ocaml_serde_error_io then `OCAML_SERDE_ERROR_IO
    else if v = ocaml_serde_error_system then `OCAML_SERDE_ERROR_SYSTEM
    else if v = ocaml_serde_error_not_found then `OCAML_SERDE_ERROR_NOT_FOUND
    else if v = ocaml_serde_error_parse then `OCAML_SERDE_ERROR_PARSE
    else if v = ocaml_serde_error_not_supported then `OCAML_SERDE_ERROR_NOT_SUPPORTED
    else if v = ocaml_serde_error_type_mismatch then `OCAML_SERDE_ERROR_TYPE_MISMATCH
    else if v = ocaml_serde_error_missing_field then `OCAML_SERDE_ERROR_MISSING_FIELD
    else if v = ocaml_serde_error_unknown_field then `OCAML_SERDE_ERROR_UNKNOWN_FIELD
    else if v = ocaml_serde_error_unknown_variant then `OCAML_SERDE_ERROR_UNKNOWN_VARIANT
    else if v = ocaml_serde_error_skipped_variant then `OCAML_SERDE_ERROR_SKIPPED_VARIANT
    else if v = ocaml_serde_error_out_of_bounds then `OCAML_SERDE_ERROR_OUT_OF_BOUNDS
    else if v = ocaml_serde_error_numeric_overflow then `OCAML_SERDE_ERROR_NUMERIC_OVERFLOW
    else if v = ocaml_serde_error_constraint_violation then `OCAML_SERDE_ERROR_CONSTRAINT_VIOLATION
    else if v = ocaml_serde_error_duplicate_key then `OCAML_SERDE_ERROR_DUPLICATE_KEY
    else if v = ocaml_serde_error_max_depth then `OCAML_SERDE_ERROR_MAX_DEPTH
    else if v = ocaml_serde_error_schema_validation then `OCAML_SERDE_ERROR_SCHEMA_VALIDATION
    else if v = ocaml_serde_error_patch_test_failed then `OCAML_SERDE_ERROR_PATCH_TEST_FAILED
    else if v = ocaml_serde_error_sql_syntax then `OCAML_SERDE_ERROR_SQL_SYNTAX
    else if v = ocaml_serde_error_sql_cardinality then `OCAML_SERDE_ERROR_SQL_CARDINALITY
    else if v = ocaml_serde_error_closed_handle then `OCAML_SERDE_ERROR_CLOSED_HANDLE
    else if v = ocaml_serde_error_invalidated_handle then `OCAML_SERDE_ERROR_INVALIDATED_HANDLE
    else if v = ocaml_serde_error_borrowed_immutable then `OCAML_SERDE_ERROR_BORROWED_IMMUTABLE
    else if v = ocaml_serde_error_buffer_too_small then `OCAML_SERDE_ERROR_BUFFER_TOO_SMALL
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `OCAML_SERDE_OK -> ocaml_serde_ok
    | `OCAML_SERDE_ERROR_MEMORY -> ocaml_serde_error_memory
    | `OCAML_SERDE_ERROR_INVALID_ARGUMENT -> ocaml_serde_error_invalid_argument
    | `OCAML_SERDE_ERROR_IO -> ocaml_serde_error_io
    | `OCAML_SERDE_ERROR_SYSTEM -> ocaml_serde_error_system
    | `OCAML_SERDE_ERROR_NOT_FOUND -> ocaml_serde_error_not_found
    | `OCAML_SERDE_ERROR_PARSE -> ocaml_serde_error_parse
    | `OCAML_SERDE_ERROR_NOT_SUPPORTED -> ocaml_serde_error_not_supported
    | `OCAML_SERDE_ERROR_TYPE_MISMATCH -> ocaml_serde_error_type_mismatch
    | `OCAML_SERDE_ERROR_MISSING_FIELD -> ocaml_serde_error_missing_field
    | `OCAML_SERDE_ERROR_UNKNOWN_FIELD -> ocaml_serde_error_unknown_field
    | `OCAML_SERDE_ERROR_UNKNOWN_VARIANT -> ocaml_serde_error_unknown_variant
    | `OCAML_SERDE_ERROR_SKIPPED_VARIANT -> ocaml_serde_error_skipped_variant
    | `OCAML_SERDE_ERROR_OUT_OF_BOUNDS -> ocaml_serde_error_out_of_bounds
    | `OCAML_SERDE_ERROR_NUMERIC_OVERFLOW -> ocaml_serde_error_numeric_overflow
    | `OCAML_SERDE_ERROR_CONSTRAINT_VIOLATION -> ocaml_serde_error_constraint_violation
    | `OCAML_SERDE_ERROR_DUPLICATE_KEY -> ocaml_serde_error_duplicate_key
    | `OCAML_SERDE_ERROR_MAX_DEPTH -> ocaml_serde_error_max_depth
    | `OCAML_SERDE_ERROR_SCHEMA_VALIDATION -> ocaml_serde_error_schema_validation
    | `OCAML_SERDE_ERROR_PATCH_TEST_FAILED -> ocaml_serde_error_patch_test_failed
    | `OCAML_SERDE_ERROR_SQL_SYNTAX -> ocaml_serde_error_sql_syntax
    | `OCAML_SERDE_ERROR_SQL_CARDINALITY -> ocaml_serde_error_sql_cardinality
    | `OCAML_SERDE_ERROR_CLOSED_HANDLE -> ocaml_serde_error_closed_handle
    | `OCAML_SERDE_ERROR_INVALIDATED_HANDLE -> ocaml_serde_error_invalidated_handle
    | `OCAML_SERDE_ERROR_BORROWED_IMMUTABLE -> ocaml_serde_error_borrowed_immutable
    | `OCAML_SERDE_ERROR_BUFFER_TOO_SMALL -> ocaml_serde_error_buffer_too_small
    | `Unknown v -> v

  (** Folds an enum return status and output value into a [result].
      @param code Returned enum status ([0] denotes success).
      @param ok_val Output value when [code] is [0].
      @return [Ok ok_val] when [to_int code = 0], otherwise [Error code]. *)
  let to_result code ok_val =
    if to_int code <> 0 then Error code else Ok ok_val

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type ocaml_serde_error = Ocaml_serde_error.t

(** Ctypes view for ocaml_serde_error. *)
let ocaml_serde_error : ocaml_serde_error typ = Ocaml_serde_error.t_view

(** Foreign C declaration. *)
type ocaml_serde_error_t = ocaml_serde_error

(** Ctypes descriptor for ocaml_serde_error_t. *)
let ocaml_serde_error_t : ocaml_serde_error_t typ = ocaml_serde_error

(** Raw Ctypes foreign binding for ocaml_serde_error_to_string. *)
let _raw_ocaml_serde_error_to_string = foreign ~from:_lib "ocaml_serde_error_to_string" (ocaml_serde_error_t @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Converts an `ocaml_serde_error_t` code into a static NUL-terminated   descriptive string.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_error_to_string _arg_0 =
  let _out_1 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_error_to_string _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_error_from_cdd. *)
let _raw_ocaml_serde_error_from_cdd = foreign ~from:_lib "ocaml_serde_error_from_cdd" (int32_t @-> (ptr ocaml_serde_error_t) @-> returning ocaml_serde_error_t)

(**  Maps an upstream `cdd_c_error_t` integer status code into the   corresponding `ocaml_serde_error_t` enumerator.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_error_from_cdd _arg_0 =
  let _out_1 = Ctypes.allocate ocaml_serde_error_t (Ocaml_serde_error.of_int 0) in
  let _ret = _raw_ocaml_serde_error_from_cdd _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_test_set_fail_alloc_at. *)
let _raw_ocaml_serde_test_set_fail_alloc_at = foreign ~from:_lib "ocaml_serde_test_set_fail_alloc_at" (int32_t @-> returning ocaml_serde_error_t)

(**  Schedules a deterministic allocation failure on the `step`-th future   allocation (`<= 0` disables fault injection).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_test_set_fail_alloc_at _arg_0 =
  let _ret = _raw_ocaml_serde_test_set_fail_alloc_at _arg_0 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_test_reset_alloc. *)
let _raw_ocaml_serde_test_reset_alloc = foreign ~from:_lib "ocaml_serde_test_reset_alloc" ((ptr int64_t) @-> returning ocaml_serde_error_t)

(**  Disables OOM fault injection and reports currently live internal heap   blocks allocated through the `ocaml-serde` / `cdd-c` tracked allocator.
    @param () Unit argument.
    @return Wrapped call result. *)
let ocaml_serde_test_reset_alloc () =
  let _out_0 = Ctypes.allocate int64_t 0L in
  let _ret = _raw_ocaml_serde_test_reset_alloc _out_0 in
  Ocaml_serde_error.to_result _ret (!@ _out_0)

(** Raw Ctypes foreign binding for ocaml_serde_free_cstring. *)
let _raw_ocaml_serde_free_cstring = foreign ~from:_lib "ocaml_serde_free_cstring" ((ptr char) @-> returning ocaml_serde_error_t)

(**  Frees a C heap string or byte buffer returned by an `ocaml-serde` FFI   serializer when called directly from C or `ctypes`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_free_cstring _arg_0 =
  let _ret = _raw_ocaml_serde_free_cstring _arg_0 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_version. *)
let _raw_ocaml_serde_version = foreign ~from:_lib "ocaml_serde_version" ((ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Queries the static semantic version string of `ocaml-serde`.
    @param () Unit argument.
    @return Wrapped call result. *)
let ocaml_serde_version () =
  let _out_0 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_version _out_0 in
  Ocaml_serde_error.to_result _ret (!@ _out_0)

(**  Opaque ref-counted & epoch-checked handle to a `JSON_Value` node. *)
type ocaml_serde_node

(** Ctypes structure descriptor for ocaml_serde_node. *)
let ocaml_serde_node : ocaml_serde_node structure typ = structure "ocaml_serde_node"

(**  Typedef alias for opaque `JSON_Value` node handle. *)
type ocaml_serde_node_t = ocaml_serde_node structure

(** Ctypes descriptor for ocaml_serde_node_t. *)
let ocaml_serde_node_t : ocaml_serde_node_t typ = ocaml_serde_node

(** Raw Ctypes foreign binding for ocaml_serde_node_close. *)
let _raw_ocaml_serde_node_close = foreign ~from:_lib "ocaml_serde_node_close" ((ptr ocaml_serde_node_t) @-> returning ocaml_serde_error_t)

(**  Releases an `ocaml_serde_node_t` handle and decrements its root   envelope reference count.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_close _arg_0 =
  let _ret = _raw_ocaml_serde_node_close _arg_0 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_node_new_null. *)
let _raw_ocaml_serde_node_new_null = foreign ~from:_lib "ocaml_serde_node_new_null" ((ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a new mutable `null` JSON DOM node.
    @param () Unit argument.
    @return Wrapped call result. *)
let ocaml_serde_node_new_null () =
  let _out_0 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_node_new_null _out_0 in
  Ocaml_serde_error.to_result _ret (!@ _out_0)

(** Raw Ctypes foreign binding for ocaml_serde_node_new_bool. *)
let _raw_ocaml_serde_node_new_bool = foreign ~from:_lib "ocaml_serde_node_new_bool" (int32_t @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a new mutable boolean JSON DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_new_bool _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_node_new_bool _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_new_float. *)
let _raw_ocaml_serde_node_new_float = foreign ~from:_lib "ocaml_serde_node_new_float" (double @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a new mutable IEEE-754 finite `double` JSON DOM node   (rejecting `NaN` and `Infinity` with `NUMERIC_OVERFLOW`).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_new_float _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_node_new_float _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_new_i64. *)
let _raw_ocaml_serde_node_new_i64 = foreign ~from:_lib "ocaml_serde_node_new_i64" (int64_t @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a new mutable lossless `int64_t` JSON DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_new_i64 _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_node_new_i64 _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_new_u64. *)
let _raw_ocaml_serde_node_new_u64 = foreign ~from:_lib "ocaml_serde_node_new_u64" (uint64_t @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a new mutable lossless `uint64_t` JSON DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_new_u64 _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_node_new_u64 _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Foreign C declaration. *)
type ocaml_serde_i128_pod

(** Ctypes structure descriptor for ocaml_serde_i128_pod. *)
let ocaml_serde_i128_pod : ocaml_serde_i128_pod structure typ = structure "ocaml_serde_i128_pod"

(**  Lower unsigned 64 bits. *)
let ocaml_serde_i128_pod_i128_low = field ocaml_serde_i128_pod "i128_low" uint64_t

(**  Upper two's-complement signed 64 bits. *)
let ocaml_serde_i128_pod_i128_high = field ocaml_serde_i128_pod "i128_high" int64_t

(** Seals the ocaml_serde_i128_pod layout. *)
let () = seal ocaml_serde_i128_pod

(**  Typedef alias for signed 128-bit POD struct. *)
type ocaml_serde_i128_pod_t = ocaml_serde_i128_pod structure

(** Ctypes descriptor for ocaml_serde_i128_pod_t. *)
let ocaml_serde_i128_pod_t : ocaml_serde_i128_pod_t typ = ocaml_serde_i128_pod

(** Raw Ctypes foreign binding for ocaml_serde_node_new_i128. *)
let _raw_ocaml_serde_node_new_i128 = foreign ~from:_lib "ocaml_serde_node_new_i128" ((ptr ocaml_serde_i128_pod_t) @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a new mutable lossless signed 128-bit integer DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_new_i128 _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_node_new_i128 _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Foreign C declaration. *)
type ocaml_serde_u128_pod

(** Ctypes structure descriptor for ocaml_serde_u128_pod. *)
let ocaml_serde_u128_pod : ocaml_serde_u128_pod structure typ = structure "ocaml_serde_u128_pod"

(**  Lower unsigned 64 bits. *)
let ocaml_serde_u128_pod_u128_low = field ocaml_serde_u128_pod "u128_low" uint64_t

(**  Upper unsigned 64 bits. *)
let ocaml_serde_u128_pod_u128_high = field ocaml_serde_u128_pod "u128_high" uint64_t

(** Seals the ocaml_serde_u128_pod layout. *)
let () = seal ocaml_serde_u128_pod

(**  Typedef alias for unsigned 128-bit POD struct. *)
type ocaml_serde_u128_pod_t = ocaml_serde_u128_pod structure

(** Ctypes descriptor for ocaml_serde_u128_pod_t. *)
let ocaml_serde_u128_pod_t : ocaml_serde_u128_pod_t typ = ocaml_serde_u128_pod

(** Raw Ctypes foreign binding for ocaml_serde_node_new_u128. *)
let _raw_ocaml_serde_node_new_u128 = foreign ~from:_lib "ocaml_serde_node_new_u128" ((ptr ocaml_serde_u128_pod_t) @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a new mutable lossless unsigned 128-bit integer DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_new_u128 _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_node_new_u128 _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_new_raw_number. *)
let _raw_ocaml_serde_node_new_raw_number = foreign ~from:_lib "ocaml_serde_node_new_raw_number" (string @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a new mutable JSON number node preserving an exact decimal   or arbitrary-precision numeric lexeme string.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_new_raw_number _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_node_new_raw_number _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_new_bytes. *)
let _raw_ocaml_serde_node_new_bytes = foreign ~from:_lib "ocaml_serde_node_new_bytes" (string @-> size_t @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a new mutable binary-safe JSON string node (preserving   embedded NUL bytes).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_new_bytes _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_node_new_bytes _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_node_new_object. *)
let _raw_ocaml_serde_node_new_object = foreign ~from:_lib "ocaml_serde_node_new_object" ((ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a new mutable empty JSON object node.
    @param () Unit argument.
    @return Wrapped call result. *)
let ocaml_serde_node_new_object () =
  let _out_0 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_node_new_object _out_0 in
  Ocaml_serde_error.to_result _ret (!@ _out_0)

(** Raw Ctypes foreign binding for ocaml_serde_node_new_array. *)
let _raw_ocaml_serde_node_new_array = foreign ~from:_lib "ocaml_serde_node_new_array" ((ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a new mutable empty JSON array node.
    @param () Unit argument.
    @return Wrapped call result. *)
let ocaml_serde_node_new_array () =
  let _out_0 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_node_new_array _out_0 in
  Ocaml_serde_error.to_result _ret (!@ _out_0)

(** Raw Ctypes foreign binding for ocaml_serde_node_deep_copy. *)
let _raw_ocaml_serde_node_deep_copy = foreign ~from:_lib "ocaml_serde_node_deep_copy" ((ptr ocaml_serde_node_t) @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Deep-copies any live DOM node into an independent owned mutable root.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_deep_copy _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_node_deep_copy _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_equals. *)
let _raw_ocaml_serde_node_equals = foreign ~from:_lib "ocaml_serde_node_equals" ((ptr ocaml_serde_node_t) @-> (ptr ocaml_serde_node_t) @-> (ptr int32_t) @-> returning ocaml_serde_error_t)

(**  Tests structural equality of two live JSON DOM nodes.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_equals _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_ocaml_serde_node_equals _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_node_get_kind. *)
let _raw_ocaml_serde_node_get_kind = foreign ~from:_lib "ocaml_serde_node_get_kind" ((ptr ocaml_serde_node_t) @-> (ptr int32_t) @-> returning ocaml_serde_error_t)

(**  Queries the runtime JSON value kind (`ocaml_serde_json_kind_t`) of a   DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_get_kind _arg_0 =
  let _out_1 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_ocaml_serde_node_get_kind _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_get_num_kind. *)
let _raw_ocaml_serde_node_get_num_kind = foreign ~from:_lib "ocaml_serde_node_get_num_kind" ((ptr ocaml_serde_node_t) @-> (ptr int32_t) @-> returning ocaml_serde_error_t)

(**  Queries the numeric storage subtype (`ocaml_serde_num_kind_t`) of a   JSON number node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_get_num_kind _arg_0 =
  let _out_1 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_ocaml_serde_node_get_num_kind _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_get_bool. *)
let _raw_ocaml_serde_node_get_bool = foreign ~from:_lib "ocaml_serde_node_get_bool" ((ptr ocaml_serde_node_t) @-> (ptr int32_t) @-> returning ocaml_serde_error_t)

(**  Reads a boolean value from a JSON boolean DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_get_bool _arg_0 =
  let _out_1 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_ocaml_serde_node_get_bool _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_get_float. *)
let _raw_ocaml_serde_node_get_float = foreign ~from:_lib "ocaml_serde_node_get_float" ((ptr ocaml_serde_node_t) @-> (ptr double) @-> returning ocaml_serde_error_t)

(**  Reads an IEEE-754 `double` from a JSON number DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_get_float _arg_0 =
  let _out_1 = Ctypes.allocate double 0.0 in
  let _ret = _raw_ocaml_serde_node_get_float _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_get_i64. *)
let _raw_ocaml_serde_node_get_i64 = foreign ~from:_lib "ocaml_serde_node_get_i64" ((ptr ocaml_serde_node_t) @-> (ptr int64_t) @-> returning ocaml_serde_error_t)

(**  Reads a lossless `int64_t` from a JSON number DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_get_i64 _arg_0 =
  let _out_1 = Ctypes.allocate int64_t 0L in
  let _ret = _raw_ocaml_serde_node_get_i64 _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_get_u64. *)
let _raw_ocaml_serde_node_get_u64 = foreign ~from:_lib "ocaml_serde_node_get_u64" ((ptr ocaml_serde_node_t) @-> (ptr uint64_t) @-> returning ocaml_serde_error_t)

(**  Reads a lossless `uint64_t` from a JSON number DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_get_u64 _arg_0 =
  let _out_1 = Ctypes.allocate uint64_t Unsigned.UInt64.zero in
  let _ret = _raw_ocaml_serde_node_get_u64 _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_get_i128. *)
let _raw_ocaml_serde_node_get_i128 = foreign ~from:_lib "ocaml_serde_node_get_i128" ((ptr ocaml_serde_node_t) @-> (ptr ocaml_serde_i128_pod_t) @-> returning ocaml_serde_error_t)

(**  Reads a lossless signed 128-bit integer from a JSON number DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_get_i128 _arg_0 =
  let _out_1 = Ctypes.allocate ocaml_serde_i128_pod_t (make ocaml_serde_i128_pod) in
  let _ret = _raw_ocaml_serde_node_get_i128 _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_get_u128. *)
let _raw_ocaml_serde_node_get_u128 = foreign ~from:_lib "ocaml_serde_node_get_u128" ((ptr ocaml_serde_node_t) @-> (ptr ocaml_serde_u128_pod_t) @-> returning ocaml_serde_error_t)

(**  Reads a lossless unsigned 128-bit integer from a JSON number DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_get_u128 _arg_0 =
  let _out_1 = Ctypes.allocate ocaml_serde_u128_pod_t (make ocaml_serde_u128_pod) in
  let _ret = _raw_ocaml_serde_node_get_u128 _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_get_raw_number. *)
let _raw_ocaml_serde_node_get_raw_number = foreign ~from:_lib "ocaml_serde_node_get_raw_number" ((ptr ocaml_serde_node_t) @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Reads the exact raw numeric lexeme string of a JSON number DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_get_raw_number _arg_0 =
  let _out_1 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_node_get_raw_number _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_get_bytes. *)
let _raw_ocaml_serde_node_get_bytes = foreign ~from:_lib "ocaml_serde_node_get_bytes" ((ptr ocaml_serde_node_t) @-> (ptr (ptr uint8_t)) @-> (ptr size_t) @-> returning ocaml_serde_error_t)

(**  Reads binary-safe string bytes (preserving embedded NULs) from a JSON   string DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_get_bytes _arg_0 =
  let _out_1 = Ctypes.allocate (ptr uint8_t) (from_voidp uint8_t null) in
  let _out_2 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _ret = _raw_ocaml_serde_node_get_bytes _arg_0 _out_1 _out_2 in
  Ocaml_serde_error.to_result _ret ((!@ _out_1), (!@ _out_2))

(** Foreign C declaration. *)
type ocaml_serde_loc_pod

(** Ctypes structure descriptor for ocaml_serde_loc_pod. *)
let ocaml_serde_loc_pod : ocaml_serde_loc_pod structure typ = structure "ocaml_serde_loc_pod"

(**  1-based source line number (`0` for synthetic nodes). *)
let ocaml_serde_loc_pod_loc_line = field ocaml_serde_loc_pod "loc_line" int64_t

(**  1-based source column number (`0` for synthetic nodes). *)
let ocaml_serde_loc_pod_loc_column = field ocaml_serde_loc_pod "loc_column" int64_t

(**  0-based byte offset from start of input buffer. *)
let ocaml_serde_loc_pod_loc_byte_offset = field ocaml_serde_loc_pod "loc_byte_offset" int64_t

(** Seals the ocaml_serde_loc_pod layout. *)
let () = seal ocaml_serde_loc_pod

(**  Typedef alias for DOM node source location POD struct. *)
type ocaml_serde_loc_pod_t = ocaml_serde_loc_pod structure

(** Ctypes descriptor for ocaml_serde_loc_pod_t. *)
let ocaml_serde_loc_pod_t : ocaml_serde_loc_pod_t typ = ocaml_serde_loc_pod

(** Raw Ctypes foreign binding for ocaml_serde_node_get_location. *)
let _raw_ocaml_serde_node_get_location = foreign ~from:_lib "ocaml_serde_node_get_location" ((ptr ocaml_serde_node_t) @-> (ptr ocaml_serde_loc_pod_t) @-> returning ocaml_serde_error_t)

(**  Queries the 1-based line, column, and byte offset of a parsed DOM   node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_get_location _arg_0 =
  let _out_1 = Ctypes.allocate ocaml_serde_loc_pod_t (make ocaml_serde_loc_pod) in
  let _ret = _raw_ocaml_serde_node_get_location _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(**  Opaque ref-counted & epoch-checked handle to a `JSON_Object`. *)
type ocaml_serde_obj

(** Ctypes structure descriptor for ocaml_serde_obj. *)
let ocaml_serde_obj : ocaml_serde_obj structure typ = structure "ocaml_serde_obj"

(**  Typedef alias for opaque `JSON_Object` handle. *)
type ocaml_serde_obj_t = ocaml_serde_obj structure

(** Ctypes descriptor for ocaml_serde_obj_t. *)
let ocaml_serde_obj_t : ocaml_serde_obj_t typ = ocaml_serde_obj

(** Raw Ctypes foreign binding for ocaml_serde_node_as_object. *)
let _raw_ocaml_serde_node_as_object = foreign ~from:_lib "ocaml_serde_node_as_object" ((ptr ocaml_serde_node_t) @-> (ptr (ptr ocaml_serde_obj_t)) @-> returning ocaml_serde_error_t)

(**  Obtains a ref-counted `ocaml_serde_obj_t` view of a JSON object node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_as_object _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_obj_t) (from_voidp ocaml_serde_obj_t null) in
  let _ret = _raw_ocaml_serde_node_as_object _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(**  Opaque ref-counted & epoch-checked handle to a `JSON_Array`. *)
type ocaml_serde_arr

(** Ctypes structure descriptor for ocaml_serde_arr. *)
let ocaml_serde_arr : ocaml_serde_arr structure typ = structure "ocaml_serde_arr"

(**  Typedef alias for opaque `JSON_Array` handle. *)
type ocaml_serde_arr_t = ocaml_serde_arr structure

(** Ctypes descriptor for ocaml_serde_arr_t. *)
let ocaml_serde_arr_t : ocaml_serde_arr_t typ = ocaml_serde_arr

(** Raw Ctypes foreign binding for ocaml_serde_node_as_array. *)
let _raw_ocaml_serde_node_as_array = foreign ~from:_lib "ocaml_serde_node_as_array" ((ptr ocaml_serde_node_t) @-> (ptr (ptr ocaml_serde_arr_t)) @-> returning ocaml_serde_error_t)

(**  Obtains a ref-counted `ocaml_serde_arr_t` view of a JSON array node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_as_array _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_arr_t) (from_voidp ocaml_serde_arr_t null) in
  let _ret = _raw_ocaml_serde_node_as_array _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_take_ptr. *)
let _raw_ocaml_serde_node_take_ptr = foreign ~from:_lib "ocaml_serde_node_take_ptr" (size_t @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Takes ownership of an external `JSON_Value ` pointer (`uintptr_t`)   without copying (`c-rest-framework` zero-copy import).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_take_ptr _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_node_take_ptr _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_borrow_ptr. *)
let _raw_ocaml_serde_node_borrow_ptr = foreign ~from:_lib "ocaml_serde_node_borrow_ptr" (size_t @-> int32_t @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Borrows an external `JSON_Value ` pointer (`uintptr_t`) without   taking ownership (frees neither on `close` nor on GC finalization).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_borrow_ptr _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_node_borrow_ptr _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_node_into_ptr. *)
let _raw_ocaml_serde_node_into_ptr = foreign ~from:_lib "ocaml_serde_node_into_ptr" ((ptr ocaml_serde_node_t) @-> (ptr size_t) @-> returning ocaml_serde_error_t)

(**  Transfers ownership of a root owned `JSON_Value ` out of `node`,   invalidating `node` and any outstanding child handles.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_into_ptr _arg_0 =
  let _out_1 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _ret = _raw_ocaml_serde_node_into_ptr _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_node_as_ptr. *)
let _raw_ocaml_serde_node_as_ptr = foreign ~from:_lib "ocaml_serde_node_as_ptr" ((ptr ocaml_serde_node_t) @-> (ptr size_t) @-> returning ocaml_serde_error_t)

(**  Inspects the underlying `JSON_Value ` address without transferring   ownership.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_node_as_ptr _arg_0 =
  let _out_1 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _ret = _raw_ocaml_serde_node_as_ptr _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_obj_close. *)
let _raw_ocaml_serde_obj_close = foreign ~from:_lib "ocaml_serde_obj_close" ((ptr ocaml_serde_obj_t) @-> returning ocaml_serde_error_t)

(**  Releases an `ocaml_serde_obj_t` handle and decrements its root ref.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_obj_close _arg_0 =
  let _ret = _raw_ocaml_serde_obj_close _arg_0 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_obj_to_node. *)
let _raw_ocaml_serde_obj_to_node = foreign ~from:_lib "ocaml_serde_obj_to_node" ((ptr ocaml_serde_obj_t) @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Wraps an `ocaml_serde_obj_t` back into a ref-counted   `ocaml_serde_node_t`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_obj_to_node _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_obj_to_node _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_obj_count. *)
let _raw_ocaml_serde_obj_count = foreign ~from:_lib "ocaml_serde_obj_count" ((ptr ocaml_serde_obj_t) @-> (ptr size_t) @-> returning ocaml_serde_error_t)

(**  Queries the number of key-value pairs in a JSON object.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_obj_count _arg_0 =
  let _out_1 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _ret = _raw_ocaml_serde_obj_count _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_obj_entry_at. *)
let _raw_ocaml_serde_obj_entry_at = foreign ~from:_lib "ocaml_serde_obj_entry_at" ((ptr ocaml_serde_obj_t) @-> size_t @-> (ptr (ptr char)) @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Retrieves the member key and child node at 0-based insertion index   `idx`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_obj_entry_at _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _out_3 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_obj_entry_at _arg_0 _arg_1 _out_2 _out_3 in
  Ocaml_serde_error.to_result _ret ((!@ _out_2), (!@ _out_3))

(** Raw Ctypes foreign binding for ocaml_serde_obj_has. *)
let _raw_ocaml_serde_obj_has = foreign ~from:_lib "ocaml_serde_obj_has" ((ptr ocaml_serde_obj_t) @-> string @-> int32_t @-> (ptr int32_t) @-> returning ocaml_serde_error_t)

(**  Checks whether `key` (or dot-separated path when `use_dot != 0`)   exists in `obj`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_obj_has _arg_0 _arg_1 _arg_2 =
  let _out_3 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_ocaml_serde_obj_has _arg_0 _arg_1 _arg_2 _out_3 in
  Ocaml_serde_error.to_result _ret (!@ _out_3)

(** Raw Ctypes foreign binding for ocaml_serde_obj_get. *)
let _raw_ocaml_serde_obj_get = foreign ~from:_lib "ocaml_serde_obj_get" ((ptr ocaml_serde_obj_t) @-> string @-> int32_t @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Looks up a child node by `key` (or dot path when `use_dot != 0`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_obj_get _arg_0 _arg_1 _arg_2 =
  let _out_3 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_obj_get _arg_0 _arg_1 _arg_2 _out_3 in
  Ocaml_serde_error.to_result _ret (!@ _out_3)

(** Raw Ctypes foreign binding for ocaml_serde_obj_set. *)
let _raw_ocaml_serde_obj_set = foreign ~from:_lib "ocaml_serde_obj_set" ((ptr ocaml_serde_obj_t) @-> string @-> int32_t @-> (ptr ocaml_serde_node_t) @-> returning ocaml_serde_error_t)

(**  Sets or replaces a property on `obj` with a deep copy of `val` (or   along a dot path when `use_dot != 0`), bumping epoch if an existing key is   replaced.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_obj_set _arg_0 _arg_1 _arg_2 _arg_3 =
  let _ret = _raw_ocaml_serde_obj_set _arg_0 _arg_1 _arg_2 _arg_3 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_obj_remove. *)
let _raw_ocaml_serde_obj_remove = foreign ~from:_lib "ocaml_serde_obj_remove" ((ptr ocaml_serde_obj_t) @-> string @-> int32_t @-> returning ocaml_serde_error_t)

(**  Removes a property (or dot path when `use_dot != 0`) from `obj` and   increments the root mutation epoch.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_obj_remove _arg_0 _arg_1 _arg_2 =
  let _ret = _raw_ocaml_serde_obj_remove _arg_0 _arg_1 _arg_2 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_obj_clear. *)
let _raw_ocaml_serde_obj_clear = foreign ~from:_lib "ocaml_serde_obj_clear" ((ptr ocaml_serde_obj_t) @-> returning ocaml_serde_error_t)

(**  Removes all entries from `obj` and increments root mutation epoch.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_obj_clear _arg_0 =
  let _ret = _raw_ocaml_serde_obj_clear _arg_0 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_arr_close. *)
let _raw_ocaml_serde_arr_close = foreign ~from:_lib "ocaml_serde_arr_close" ((ptr ocaml_serde_arr_t) @-> returning ocaml_serde_error_t)

(**  Releases an `ocaml_serde_arr_t` handle and decrements its root ref.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_arr_close _arg_0 =
  let _ret = _raw_ocaml_serde_arr_close _arg_0 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_arr_to_node. *)
let _raw_ocaml_serde_arr_to_node = foreign ~from:_lib "ocaml_serde_arr_to_node" ((ptr ocaml_serde_arr_t) @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Wraps an `ocaml_serde_arr_t` back into a ref-counted   `ocaml_serde_node_t`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_arr_to_node _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_arr_to_node _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_arr_count. *)
let _raw_ocaml_serde_arr_count = foreign ~from:_lib "ocaml_serde_arr_count" ((ptr ocaml_serde_arr_t) @-> (ptr size_t) @-> returning ocaml_serde_error_t)

(**  Queries the element count of a JSON array.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_arr_count _arg_0 =
  let _out_1 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _ret = _raw_ocaml_serde_arr_count _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_arr_get. *)
let _raw_ocaml_serde_arr_get = foreign ~from:_lib "ocaml_serde_arr_get" ((ptr ocaml_serde_arr_t) @-> size_t @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Retrieves a ref-counted child node at 0-based index `idx`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_arr_get _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_arr_get _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_arr_append. *)
let _raw_ocaml_serde_arr_append = foreign ~from:_lib "ocaml_serde_arr_append" ((ptr ocaml_serde_arr_t) @-> (ptr ocaml_serde_node_t) @-> returning ocaml_serde_error_t)

(**  Appends a deep copy of `val` to the end of `arr`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_arr_append _arg_0 _arg_1 =
  let _ret = _raw_ocaml_serde_arr_append _arg_0 _arg_1 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_arr_insert. *)
let _raw_ocaml_serde_arr_insert = foreign ~from:_lib "ocaml_serde_arr_insert" ((ptr ocaml_serde_arr_t) @-> size_t @-> (ptr ocaml_serde_node_t) @-> returning ocaml_serde_error_t)

(**  Inserts a deep copy of `val` at index `idx` (`0 <= idx <= count`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_arr_insert _arg_0 _arg_1 _arg_2 =
  let _ret = _raw_ocaml_serde_arr_insert _arg_0 _arg_1 _arg_2 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_arr_replace. *)
let _raw_ocaml_serde_arr_replace = foreign ~from:_lib "ocaml_serde_arr_replace" ((ptr ocaml_serde_arr_t) @-> size_t @-> (ptr ocaml_serde_node_t) @-> returning ocaml_serde_error_t)

(**  Replaces element `idx` with a deep copy of `val` and increments root   mutation epoch.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_arr_replace _arg_0 _arg_1 _arg_2 =
  let _ret = _raw_ocaml_serde_arr_replace _arg_0 _arg_1 _arg_2 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_arr_remove. *)
let _raw_ocaml_serde_arr_remove = foreign ~from:_lib "ocaml_serde_arr_remove" ((ptr ocaml_serde_arr_t) @-> size_t @-> returning ocaml_serde_error_t)

(**  Removes element `idx` from `arr` and increments root mutation epoch.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_arr_remove _arg_0 _arg_1 =
  let _ret = _raw_ocaml_serde_arr_remove _arg_0 _arg_1 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_arr_clear. *)
let _raw_ocaml_serde_arr_clear = foreign ~from:_lib "ocaml_serde_arr_clear" ((ptr ocaml_serde_arr_t) @-> returning ocaml_serde_error_t)

(**  Clears all elements from `arr` and increments root mutation epoch.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_arr_clear _arg_0 =
  let _ret = _raw_ocaml_serde_arr_clear _arg_0 in
  Ocaml_serde_error.to_result _ret ()

(** Foreign C declaration. *)
type ocaml_serde_parse_opts_pod

(** Ctypes structure descriptor for ocaml_serde_parse_opts_pod. *)
let ocaml_serde_parse_opts_pod : ocaml_serde_parse_opts_pod structure typ = structure "ocaml_serde_parse_opts_pod"

(**  Non-zero to permit C/C++ line and block comments (JSONC). *)
let ocaml_serde_parse_opts_pod_po_allow_comments = field ocaml_serde_parse_opts_pod "po_allow_comments" int32_t

(**  Non-zero to permit trailing commas in arrays and objects. *)
let ocaml_serde_parse_opts_pod_po_allow_trailing_commas = field ocaml_serde_parse_opts_pod "po_allow_trailing_commas" int32_t

(**  Non-zero to reject duplicate object keys with `DUPLICATE_KEY`. *)
let ocaml_serde_parse_opts_pod_po_reject_duplicate_keys = field ocaml_serde_parse_opts_pod "po_reject_duplicate_keys" int32_t

(**  Maximum container nesting depth (`<= 0` uses default `512`). *)
let ocaml_serde_parse_opts_pod_po_max_depth = field ocaml_serde_parse_opts_pod "po_max_depth" int32_t

(** Seals the ocaml_serde_parse_opts_pod layout. *)
let () = seal ocaml_serde_parse_opts_pod

(**  Typedef alias for JSON parser options POD struct. *)
type ocaml_serde_parse_opts_pod_t = ocaml_serde_parse_opts_pod structure

(** Ctypes descriptor for ocaml_serde_parse_opts_pod_t. *)
let ocaml_serde_parse_opts_pod_t : ocaml_serde_parse_opts_pod_t typ = ocaml_serde_parse_opts_pod

(** Foreign C declaration. *)
type ocaml_serde_parse_err_pod

(** Ctypes structure descriptor for ocaml_serde_parse_err_pod. *)
let ocaml_serde_parse_err_pod : ocaml_serde_parse_err_pod structure typ = structure "ocaml_serde_parse_err_pod"

(**  1-based line number where parsing failed (`0` if unavailable). *)
let ocaml_serde_parse_err_pod_pe_line = field ocaml_serde_parse_err_pod "pe_line" int64_t

(**  1-based column number where parsing failed (`0` if unavailable). *)
let ocaml_serde_parse_err_pod_pe_column = field ocaml_serde_parse_err_pod "pe_column" int64_t

(**  0-based byte offset where parsing failed. *)
let ocaml_serde_parse_err_pod_pe_byte_offset = field ocaml_serde_parse_err_pod "pe_byte_offset" int64_t

(** Seals the ocaml_serde_parse_err_pod layout. *)
let () = seal ocaml_serde_parse_err_pod

(**  Typedef alias for JSON parse error location POD struct. *)
type ocaml_serde_parse_err_pod_t = ocaml_serde_parse_err_pod structure

(** Ctypes descriptor for ocaml_serde_parse_err_pod_t. *)
let ocaml_serde_parse_err_pod_t : ocaml_serde_parse_err_pod_t typ = ocaml_serde_parse_err_pod

(** Raw Ctypes foreign binding for ocaml_serde_json_parse_slice. *)
let _raw_ocaml_serde_json_parse_slice = foreign ~from:_lib "ocaml_serde_json_parse_slice" (string @-> size_t @-> (ptr ocaml_serde_parse_opts_pod_t) @-> (ptr (ptr ocaml_serde_node_t)) @-> (ptr ocaml_serde_parse_err_pod_t) @-> returning ocaml_serde_error_t)

(**  Parses a byte slice of UTF-8 JSON / JSONC using `opts` and populates   structured error coordinates in `out_err` when parsing fails (`pe_line == 0`   on success; returns `OCAML_SERDE_OK` with `out_err` when `out_node` succeeds,   or specific parse/depth/duplicate-key error on failure).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_json_parse_slice _arg_0 _arg_1 _arg_2 =
  let _out_3 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _out_4 = Ctypes.allocate ocaml_serde_parse_err_pod_t (make ocaml_serde_parse_err_pod) in
  let _ret = _raw_ocaml_serde_json_parse_slice _arg_0 _arg_1 _arg_2 _out_3 _out_4 in
  Ocaml_serde_error.to_result _ret ((!@ _out_3), (!@ _out_4))

(**  Zero-copy Bigarray (`Bigstring`) byte element alias for OCaml 5.5. *)
type ocaml_serde_bigbytes_t = Unsigned.uint8

(** Ctypes descriptor for ocaml_serde_bigbytes_t. *)
let ocaml_serde_bigbytes_t : ocaml_serde_bigbytes_t typ = uint8_t

(** Raw Ctypes foreign binding for ocaml_serde_json_parse_bigstring. *)
let _raw_ocaml_serde_json_parse_bigstring = foreign ~from:_lib ~release_runtime_lock:true "ocaml_serde_json_parse_bigstring" ((ptr ocaml_serde_bigbytes_t) @-> size_t @-> size_t @-> (ptr ocaml_serde_parse_opts_pod_t) @-> (ptr (ptr ocaml_serde_node_t)) @-> (ptr ocaml_serde_parse_err_pod_t) @-> returning ocaml_serde_error_t)

(**  Parses a slice of a zero-copy OCaml `Bigstring` (`Bigarray.Array1`)   while releasing the OCaml 5 runtime domain lock.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_json_parse_bigstring _arg_0 _arg_1 _arg_2 _arg_3 =
  let _out_4 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _out_5 = Ctypes.allocate ocaml_serde_parse_err_pod_t (make ocaml_serde_parse_err_pod) in
  let _ret = _raw_ocaml_serde_json_parse_bigstring _arg_0 _arg_1 _arg_2 _arg_3 _out_4 _out_5 in
  Ocaml_serde_error.to_result _ret ((!@ _out_4), (!@ _out_5))

(** Raw Ctypes foreign binding for ocaml_serde_json_parse_file. *)
let _raw_ocaml_serde_json_parse_file = foreign ~from:_lib ~release_runtime_lock:true "ocaml_serde_json_parse_file" (string @-> (ptr ocaml_serde_parse_opts_pod_t) @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Parses a JSON file directly from disk while releasing the OCaml 5   domain lock.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_json_parse_file _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_json_parse_file _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_json_serialize. *)
let _raw_ocaml_serde_json_serialize = foreign ~from:_lib "ocaml_serde_json_serialize" ((ptr ocaml_serde_node_t) @-> int32_t @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Serializes a JSON DOM node to a heap-allocated UTF-8 string in   compact (`mode = 0`), pretty (`mode = 1`), or RFC 8785 JCS canonical   (`mode = 2`) format.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_json_serialize _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_json_serialize _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_json_serialize_bigstring. *)
let _raw_ocaml_serde_json_serialize_bigstring = foreign ~from:_lib ~release_runtime_lock:true "ocaml_serde_json_serialize_bigstring" ((ptr ocaml_serde_node_t) @-> int32_t @-> (ptr ocaml_serde_bigbytes_t) @-> size_t @-> size_t @-> (ptr size_t) @-> returning ocaml_serde_error_t)

(**  Serializes a JSON DOM node directly into a caller-supplied zero-copy   `Bigstring` slice (`bigbuf + offset`, capacity `cap`) while releasing the   OCaml 5 domain lock.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_json_serialize_bigstring _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 =
  let _out_5 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _ret = _raw_ocaml_serde_json_serialize_bigstring _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _out_5 in
  Ocaml_serde_error.to_result _ret (!@ _out_5)

(** Raw Ctypes foreign binding for ocaml_serde_json_write_file. *)
let _raw_ocaml_serde_json_write_file = foreign ~from:_lib ~release_runtime_lock:true "ocaml_serde_json_write_file" ((ptr ocaml_serde_node_t) @-> string @-> int32_t @-> returning ocaml_serde_error_t)

(**  Writes a JSON DOM node to a filesystem path while releasing the OCaml   5 domain lock.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_json_write_file _arg_0 _arg_1 _arg_2 =
  let _ret = _raw_ocaml_serde_json_write_file _arg_0 _arg_1 _arg_2 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_pointer_escape. *)
let _raw_ocaml_serde_pointer_escape = foreign ~from:_lib "ocaml_serde_pointer_escape" (string @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Escapes a single raw string token into an RFC 6901 reference token   (`~` -> `~0`, `/` -> `~1`).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_pointer_escape _arg_0 =
  let _out_1 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_pointer_escape _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_pointer_unescape. *)
let _raw_ocaml_serde_pointer_unescape = foreign ~from:_lib "ocaml_serde_pointer_unescape" (string @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Unescapes a single RFC 6901 reference token (`~1` -> `/`, `~0` ->   `~`).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_pointer_unescape _arg_0 =
  let _out_1 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_pointer_unescape _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_pointer_get. *)
let _raw_ocaml_serde_pointer_get = foreign ~from:_lib "ocaml_serde_pointer_get" ((ptr ocaml_serde_node_t) @-> string @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Evaluates an RFC 6901 JSON Pointer against `root` and returns a   ref-counted handle to the matched node.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_pointer_get _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_pointer_get _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_pointer_set. *)
let _raw_ocaml_serde_pointer_set = foreign ~from:_lib "ocaml_serde_pointer_set" ((ptr ocaml_serde_node_t) @-> string @-> (ptr ocaml_serde_node_t) @-> returning ocaml_serde_error_t)

(**  Sets or inserts a deep copy of `val` at `pointer` inside mutable   `root`, bumping mutation epoch.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_pointer_set _arg_0 _arg_1 _arg_2 =
  let _ret = _raw_ocaml_serde_pointer_set _arg_0 _arg_1 _arg_2 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_pointer_remove. *)
let _raw_ocaml_serde_pointer_remove = foreign ~from:_lib "ocaml_serde_pointer_remove" ((ptr ocaml_serde_node_t) @-> string @-> returning ocaml_serde_error_t)

(**  Removes the target of `pointer` from mutable `root`, bumping mutation   epoch.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_pointer_remove _arg_0 _arg_1 =
  let _ret = _raw_ocaml_serde_pointer_remove _arg_0 _arg_1 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_jsonpath_query. *)
let _raw_ocaml_serde_jsonpath_query = foreign ~from:_lib "ocaml_serde_jsonpath_query" ((ptr ocaml_serde_node_t) @-> string @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Evaluates an RFC 9535 JSONPath query (`$...`) against `root` and   returns a newly allocated owned JSON array node containing deep copies of all   matched nodes.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_jsonpath_query _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_jsonpath_query _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_merge_patch. *)
let _raw_ocaml_serde_merge_patch = foreign ~from:_lib "ocaml_serde_merge_patch" ((ptr ocaml_serde_node_t) @-> (ptr ocaml_serde_node_t) @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Applies an RFC 7396 JSON Merge Patch `patch` to `target`, returning a   newly allocated patched DOM tree without mutating `target`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_merge_patch _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_merge_patch _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_diff_json_patch. *)
let _raw_ocaml_serde_diff_json_patch = foreign ~from:_lib "ocaml_serde_diff_json_patch" ((ptr ocaml_serde_node_t) @-> (ptr ocaml_serde_node_t) @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Computes an RFC 6902 JSON Patch array transforming `src` into `dst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_diff_json_patch _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_diff_json_patch _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_apply_json_patch. *)
let _raw_ocaml_serde_apply_json_patch = foreign ~from:_lib "ocaml_serde_apply_json_patch" ((ptr ocaml_serde_node_t) @-> (ptr ocaml_serde_node_t) @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Applies an RFC 6902 JSON Patch array `patch_arr` to `doc`, returning   a newly allocated patched DOM tree (or `PATCH_TEST_FAILED` if a `test` op   fails).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_apply_json_patch _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_apply_json_patch _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_schema_validate. *)
let _raw_ocaml_serde_schema_validate = foreign ~from:_lib "ocaml_serde_schema_validate" ((ptr ocaml_serde_node_t) @-> (ptr ocaml_serde_node_t) @-> returning ocaml_serde_error_t)

(**  Validates `instance` against a JSON Schema Draft 2020-12 / OpenAPI 3.2   `schema` DOM node (`JSONObject` or `JSONBoolean`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_schema_validate _arg_0 _arg_1 =
  let _ret = _raw_ocaml_serde_schema_validate _arg_0 _arg_1 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_ndjson_parse_line. *)
let _raw_ocaml_serde_ndjson_parse_line = foreign ~from:_lib "ocaml_serde_ndjson_parse_line" (string @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Parses a single NDJSON line (ignoring trailing `\r`/`\n`) into an   owned DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_ndjson_parse_line _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_ndjson_parse_line _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_ndjson_parse_all. *)
let _raw_ocaml_serde_ndjson_parse_all = foreign ~from:_lib "ocaml_serde_ndjson_parse_all" (string @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Parses a multi-line NDJSON document (skipping blank lines) into a JSON   array DOM node.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_ndjson_parse_all _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_ndjson_parse_all _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_ndjson_serialize. *)
let _raw_ocaml_serde_ndjson_serialize = foreign ~from:_lib "ocaml_serde_ndjson_serialize" ((ptr ocaml_serde_node_t) @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Serializes a JSON array DOM node into a `\n`-delimited NDJSON string.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_ndjson_serialize _arg_0 =
  let _out_1 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_ndjson_serialize _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(**  Opaque handle to an incremental non-blocking `cdd_json_push_parser`. *)
type ocaml_serde_push

(** Ctypes structure descriptor for ocaml_serde_push. *)
let ocaml_serde_push : ocaml_serde_push structure typ = structure "ocaml_serde_push"

(**  Typedef alias for opaque incremental push parser handle. *)
type ocaml_serde_push_t = ocaml_serde_push structure

(** Ctypes descriptor for ocaml_serde_push_t. *)
let ocaml_serde_push_t : ocaml_serde_push_t typ = ocaml_serde_push

(** Raw Ctypes foreign binding for ocaml_serde_push_new. *)
let _raw_ocaml_serde_push_new = foreign ~from:_lib "ocaml_serde_push_new" ((ptr (ptr ocaml_serde_push_t)) @-> returning ocaml_serde_error_t)

(**  Allocates and initializes an incremental non-blocking push JSON   parser.
    @param () Unit argument.
    @return Wrapped call result. *)
let ocaml_serde_push_new () =
  let _out_0 = Ctypes.allocate (ptr ocaml_serde_push_t) (from_voidp ocaml_serde_push_t null) in
  let _ret = _raw_ocaml_serde_push_new _out_0 in
  Ocaml_serde_error.to_result _ret (!@ _out_0)

(** Raw Ctypes foreign binding for ocaml_serde_push_close. *)
let _raw_ocaml_serde_push_close = foreign ~from:_lib "ocaml_serde_push_close" ((ptr ocaml_serde_push_t) @-> returning ocaml_serde_error_t)

(**  Releases an `ocaml_serde_push_t` handle and its internal buffer.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_push_close _arg_0 =
  let _ret = _raw_ocaml_serde_push_close _arg_0 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_push_feed. *)
let _raw_ocaml_serde_push_feed = foreign ~from:_lib "ocaml_serde_push_feed" ((ptr ocaml_serde_push_t) @-> string @-> size_t @-> returning ocaml_serde_error_t)

(**  Feeds a chunk of UTF-8 JSON bytes into an active push parser.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_push_feed _arg_0 _arg_1 _arg_2 =
  let _ret = _raw_ocaml_serde_push_feed _arg_0 _arg_1 _arg_2 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_push_status. *)
let _raw_ocaml_serde_push_status = foreign ~from:_lib "ocaml_serde_push_status" ((ptr ocaml_serde_push_t) @-> (ptr size_t) @-> (ptr int32_t) @-> returning ocaml_serde_error_t)

(**  Queries current buffered byte length and container depth of `push`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_push_status _arg_0 =
  let _out_1 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _out_2 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_ocaml_serde_push_status _arg_0 _out_1 _out_2 in
  Ocaml_serde_error.to_result _ret ((!@ _out_1), (!@ _out_2))

(** Raw Ctypes foreign binding for ocaml_serde_push_finish. *)
let _raw_ocaml_serde_push_finish = foreign ~from:_lib "ocaml_serde_push_finish" ((ptr ocaml_serde_push_t) @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Finalizes an incremental push parser, returning the parsed root DOM   node and resetting the push buffer for reuse.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_push_finish _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_push_finish _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_case_parse. *)
let _raw_ocaml_serde_case_parse = foreign ~from:_lib "ocaml_serde_case_parse" (string @-> (ptr int32_t) @-> returning ocaml_serde_error_t)

(**  Parses a case-rule name (`"snake_case"`, `"camelCase"`,   `"PascalCase"`,   `"SCREAMING_SNAKE_CASE"`, `"kebab-case"`, `"SCREAMING-KEBAB-CASE"`,   `"Train-Case"`, `"lowercase"`, `"UPPERCASE"`, `"none"`) into   `ocaml_serde_case_rule_t`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_case_parse _arg_0 =
  let _out_1 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_ocaml_serde_case_parse _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_case_to_string. *)
let _raw_ocaml_serde_case_to_string = foreign ~from:_lib "ocaml_serde_case_to_string" (int32_t @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Returns the canonical string spelling of a case rule tag.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_case_to_string _arg_0 =
  let _out_1 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_case_to_string _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_case_transform. *)
let _raw_ocaml_serde_case_transform = foreign ~from:_lib "ocaml_serde_case_transform" (string @-> int32_t @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Rewrites `ident` according to `rule` via `cdd_serde_transform_case`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_case_transform _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_case_transform _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_str_replace. *)
let _raw_ocaml_serde_str_replace = foreign ~from:_lib "ocaml_serde_str_replace" (string @-> string @-> string @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Replaces all occurrences of non-empty `from_pat` with `to_pat` in   `input` via `cdd_serde_replace_str`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_str_replace _arg_0 _arg_1 _arg_2 =
  let _out_3 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_str_replace _arg_0 _arg_1 _arg_2 _out_3 in
  Ocaml_serde_error.to_result _ret (!@ _out_3)

(**  Opaque handle to a dynamic or static `cdd_enum_info` descriptor. *)
type ocaml_serde_enum_meta

(** Ctypes structure descriptor for ocaml_serde_enum_meta. *)
let ocaml_serde_enum_meta : ocaml_serde_enum_meta structure typ = structure "ocaml_serde_enum_meta"

(**  Typedef alias for opaque enum reflection descriptor handle. *)
type ocaml_serde_enum_meta_t = ocaml_serde_enum_meta structure

(** Ctypes descriptor for ocaml_serde_enum_meta_t. *)
let ocaml_serde_enum_meta_t : ocaml_serde_enum_meta_t typ = ocaml_serde_enum_meta

(** Raw Ctypes foreign binding for ocaml_serde_enum_meta_new. *)
let _raw_ocaml_serde_enum_meta_new = foreign ~from:_lib "ocaml_serde_enum_meta_new" (string @-> int32_t @-> (ptr (ptr ocaml_serde_enum_meta_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a dynamic `cdd_enum_info` builder handle with container-wide   `rename_all` case rule.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_enum_meta_new _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_enum_meta_t) (from_voidp ocaml_serde_enum_meta_t null) in
  let _ret = _raw_ocaml_serde_enum_meta_new _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_enum_meta_close. *)
let _raw_ocaml_serde_enum_meta_close = foreign ~from:_lib "ocaml_serde_enum_meta_close" ((ptr ocaml_serde_enum_meta_t) @-> returning ocaml_serde_error_t)

(**  Releases an `ocaml_serde_enum_meta_t` handle.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_enum_meta_close _arg_0 =
  let _ret = _raw_ocaml_serde_enum_meta_close _arg_0 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_enum_meta_add_variant. *)
let _raw_ocaml_serde_enum_meta_add_variant = foreign ~from:_lib "ocaml_serde_enum_meta_add_variant" ((ptr ocaml_serde_enum_meta_t) @-> string @-> string @-> int32_t @-> int32_t @-> int32_t @-> returning ocaml_serde_error_t)

(**  Appends a variant to an unsealed `ocaml_serde_enum_meta_t` builder.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_enum_meta_add_variant _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 =
  let _ret = _raw_ocaml_serde_enum_meta_add_variant _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_enum_meta_add_alias. *)
let _raw_ocaml_serde_enum_meta_add_alias = foreign ~from:_lib "ocaml_serde_enum_meta_add_alias" ((ptr ocaml_serde_enum_meta_t) @-> size_t @-> string @-> returning ocaml_serde_error_t)

(**  Appends an accepted deserialization alias to the variant at   `variant_idx` on an unsealed `ocaml_serde_enum_meta_t`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_enum_meta_add_alias _arg_0 _arg_1 _arg_2 =
  let _ret = _raw_ocaml_serde_enum_meta_add_alias _arg_0 _arg_1 _arg_2 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_enum_meta_seal. *)
let _raw_ocaml_serde_enum_meta_seal = foreign ~from:_lib "ocaml_serde_enum_meta_seal" ((ptr ocaml_serde_enum_meta_t) @-> int32_t @-> returning ocaml_serde_error_t)

(**  Finalizes an `ocaml_serde_enum_meta_t` builder into a live immutable   `struct cdd_enum_info` table and optionally registers it globally when   `register_globally != 0`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_enum_meta_seal _arg_0 _arg_1 =
  let _ret = _raw_ocaml_serde_enum_meta_seal _arg_0 _arg_1 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_enum_meta_from_c. *)
let _raw_ocaml_serde_enum_meta_from_c = foreign ~from:_lib "ocaml_serde_enum_meta_from_c" (size_t @-> string @-> (ptr (ptr ocaml_serde_enum_meta_t)) @-> returning ocaml_serde_error_t)

(**  Wraps a static C `const struct cdd_enum_info ` pointer (or looks up   by registered `name` when `raw_enum_info_ptr == 0`) into a borrowed   `ocaml_serde_enum_meta_t` handle.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_enum_meta_from_c _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_enum_meta_t) (from_voidp ocaml_serde_enum_meta_t null) in
  let _ret = _raw_ocaml_serde_enum_meta_from_c _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_enum_to_wire. *)
let _raw_ocaml_serde_enum_to_wire = foreign ~from:_lib "ocaml_serde_enum_to_wire" ((ptr ocaml_serde_enum_meta_t) @-> int32_t @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Resolves an integer enum value `int_val` to its canonical wire string   (failing with `SKIPPED_VARIANT` if `skip != 0`, or `UNKNOWN_VARIANT`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_enum_to_wire _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_enum_to_wire _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_enum_of_wire. *)
let _raw_ocaml_serde_enum_of_wire = foreign ~from:_lib "ocaml_serde_enum_of_wire" ((ptr ocaml_serde_enum_meta_t) @-> string @-> int32_t @-> (ptr int32_t) @-> (ptr int32_t) @-> returning ocaml_serde_error_t)

(**  Resolves a wire string (matching wire name, aliases, optional ASCII   `case_insensitive` fold, or `\@serde(other)` fallback) to its integer tag.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_enum_of_wire _arg_0 _arg_1 _arg_2 =
  let _out_3 = Ctypes.allocate int32_t 0l in
  let _out_4 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_ocaml_serde_enum_of_wire _arg_0 _arg_1 _arg_2 _out_3 _out_4 in
  Ocaml_serde_error.to_result _ret ((!@ _out_3), (!@ _out_4))

(** Raw Ctypes foreign binding for ocaml_serde_enum_variant_info. *)
let _raw_ocaml_serde_enum_variant_info = foreign ~from:_lib "ocaml_serde_enum_variant_info" ((ptr ocaml_serde_enum_meta_t) @-> size_t @-> (ptr size_t) @-> (ptr (ptr char)) @-> (ptr int32_t) @-> (ptr int32_t) @-> returning ocaml_serde_error_t)

(**  Queries variant count and variant metadata at `idx` on a sealed enum.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_enum_variant_info _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _out_3 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _out_4 = Ctypes.allocate int32_t 0l in
  let _out_5 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_ocaml_serde_enum_variant_info _arg_0 _arg_1 _out_2 _out_3 _out_4 _out_5 in
  Ocaml_serde_error.to_result _ret ((!@ _out_2), (!@ _out_3), (!@ _out_4), (!@ _out_5))

(**  Opaque handle to a dynamic or static `cdd_type_info` descriptor. *)
type ocaml_serde_type_meta

(** Ctypes structure descriptor for ocaml_serde_type_meta. *)
let ocaml_serde_type_meta : ocaml_serde_type_meta structure typ = structure "ocaml_serde_type_meta"

(**  Typedef alias for opaque struct reflection descriptor handle. *)
type ocaml_serde_type_meta_t = ocaml_serde_type_meta structure

(** Ctypes descriptor for ocaml_serde_type_meta_t. *)
let ocaml_serde_type_meta_t : ocaml_serde_type_meta_t typ = ocaml_serde_type_meta

(** Raw Ctypes foreign binding for ocaml_serde_type_meta_new. *)
let _raw_ocaml_serde_type_meta_new = foreign ~from:_lib "ocaml_serde_type_meta_new" (string @-> size_t @-> int32_t @-> size_t @-> (ptr (ptr ocaml_serde_type_meta_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a dynamic `cdd_type_info` builder handle. If `struct_size`   is `0`, offsets and total size are laid out automatically as fields are   added!
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_type_meta_new _arg_0 _arg_1 _arg_2 _arg_3 =
  let _out_4 = Ctypes.allocate (ptr ocaml_serde_type_meta_t) (from_voidp ocaml_serde_type_meta_t null) in
  let _ret = _raw_ocaml_serde_type_meta_new _arg_0 _arg_1 _arg_2 _arg_3 _out_4 in
  Ocaml_serde_error.to_result _ret (!@ _out_4)

(** Raw Ctypes foreign binding for ocaml_serde_type_meta_close. *)
let _raw_ocaml_serde_type_meta_close = foreign ~from:_lib "ocaml_serde_type_meta_close" ((ptr ocaml_serde_type_meta_t) @-> returning ocaml_serde_error_t)

(**  Releases an `ocaml_serde_type_meta_t` handle.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_type_meta_close _arg_0 =
  let _ret = _raw_ocaml_serde_type_meta_close _arg_0 in
  Ocaml_serde_error.to_result _ret ()

(** Foreign C declaration. *)
type ocaml_serde_field_spec_pod

(** Ctypes structure descriptor for ocaml_serde_field_spec_pod. *)
let ocaml_serde_field_spec_pod : ocaml_serde_field_spec_pod structure typ = structure "ocaml_serde_field_spec_pod"

(**  Minimum numeric bound (active when `fs_has_min != 0`). *)
let ocaml_serde_field_spec_pod_fs_min_val = field ocaml_serde_field_spec_pod "fs_min_val" double

(**  Maximum numeric bound (active when `fs_has_max != 0`). *)
let ocaml_serde_field_spec_pod_fs_max_val = field ocaml_serde_field_spec_pod "fs_max_val" double

(**  Minimum string/array length (active when `fs_has_min_len != 0`). *)
let ocaml_serde_field_spec_pod_fs_min_len = field ocaml_serde_field_spec_pod "fs_min_len" int64_t

(**  Maximum string/array length (active when `fs_has_max_len != 0`). *)
let ocaml_serde_field_spec_pod_fs_max_len = field ocaml_serde_field_spec_pod "fs_max_len" int64_t

(**  Non-zero when `fs_min_val` is enforced. *)
let ocaml_serde_field_spec_pod_fs_has_min = field ocaml_serde_field_spec_pod "fs_has_min" int32_t

(**  Non-zero when `fs_max_val` is enforced. *)
let ocaml_serde_field_spec_pod_fs_has_max = field ocaml_serde_field_spec_pod "fs_has_max" int32_t

(**  Non-zero when `fs_min_len` is enforced. *)
let ocaml_serde_field_spec_pod_fs_has_min_len = field ocaml_serde_field_spec_pod "fs_has_min_len" int32_t

(**  Non-zero when `fs_max_len` is enforced. *)
let ocaml_serde_field_spec_pod_fs_has_max_len = field ocaml_serde_field_spec_pod "fs_has_max_len" int32_t

(**  Non-zero when field is required during deserialization. *)
let ocaml_serde_field_spec_pod_fs_required = field ocaml_serde_field_spec_pod "fs_required" int32_t

(**  Non-zero when pointer/optional field accepts JSON `null`. *)
let ocaml_serde_field_spec_pod_fs_nullable = field ocaml_serde_field_spec_pod "fs_nullable" int32_t

(**  Non-zero when nested object fields are flattened inline. *)
let ocaml_serde_field_spec_pod_fs_flatten = field ocaml_serde_field_spec_pod "fs_flatten" int32_t

(**  Non-zero to omit field during serialization. *)
let ocaml_serde_field_spec_pod_fs_skip_ser = field ocaml_serde_field_spec_pod "fs_skip_ser" int32_t

(**  Non-zero to ignore field during deserialization. *)
let ocaml_serde_field_spec_pod_fs_skip_de = field ocaml_serde_field_spec_pod "fs_skip_de" int32_t

(**  Non-zero when `fs_min_val` is strictly exclusive. *)
let ocaml_serde_field_spec_pod_fs_exclusive_min = field ocaml_serde_field_spec_pod "fs_exclusive_min" int32_t

(**  Non-zero when `fs_max_val` is strictly exclusive. *)
let ocaml_serde_field_spec_pod_fs_exclusive_max = field ocaml_serde_field_spec_pod "fs_exclusive_max" int32_t

(**  Non-zero when array elements must be pairwise unique. *)
let ocaml_serde_field_spec_pod_fs_unique_items = field ocaml_serde_field_spec_pod "fs_unique_items" int32_t

(** Seals the ocaml_serde_field_spec_pod layout. *)
let () = seal ocaml_serde_field_spec_pod

(**  Typedef alias for reflected field specification POD struct. *)
type ocaml_serde_field_spec_pod_t = ocaml_serde_field_spec_pod structure

(** Ctypes descriptor for ocaml_serde_field_spec_pod_t. *)
let ocaml_serde_field_spec_pod_t : ocaml_serde_field_spec_pod_t typ = ocaml_serde_field_spec_pod

(** Raw Ctypes foreign binding for ocaml_serde_type_meta_add_field. *)
let _raw_ocaml_serde_type_meta_add_field = foreign ~from:_lib "ocaml_serde_type_meta_add_field" ((ptr ocaml_serde_type_meta_t) @-> string @-> string @-> string @-> string @-> string @-> int32_t @-> int32_t @-> size_t @-> size_t @-> size_t @-> (ptr ocaml_serde_field_spec_pod_t) @-> returning ocaml_serde_error_t)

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
let ocaml_serde_type_meta_add_field _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 _arg_6 _arg_7 _arg_8 _arg_9 _arg_10 _arg_11 =
  let _ret = _raw_ocaml_serde_type_meta_add_field _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 _arg_6 _arg_7 _arg_8 _arg_9 _arg_10 _arg_11 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_type_meta_add_alias. *)
let _raw_ocaml_serde_type_meta_add_alias = foreign ~from:_lib "ocaml_serde_type_meta_add_alias" ((ptr ocaml_serde_type_meta_t) @-> size_t @-> string @-> returning ocaml_serde_error_t)

(**  Appends a deserialization alias to field `field_idx` on an unsealed   `ocaml_serde_type_meta_t`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_type_meta_add_alias _arg_0 _arg_1 _arg_2 =
  let _ret = _raw_ocaml_serde_type_meta_add_alias _arg_0 _arg_1 _arg_2 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_type_meta_seal. *)
let _raw_ocaml_serde_type_meta_seal = foreign ~from:_lib "ocaml_serde_type_meta_seal" ((ptr ocaml_serde_type_meta_t) @-> int32_t @-> returning ocaml_serde_error_t)

(**  Seals a dynamic `ocaml_serde_type_meta_t` into a live `struct   cdd_type_info` descriptor and optionally registers it in `cdd_reflect`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_type_meta_seal _arg_0 _arg_1 =
  let _ret = _raw_ocaml_serde_type_meta_seal _arg_0 _arg_1 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_type_meta_from_c. *)
let _raw_ocaml_serde_type_meta_from_c = foreign ~from:_lib "ocaml_serde_type_meta_from_c" (size_t @-> string @-> (ptr (ptr ocaml_serde_type_meta_t)) @-> returning ocaml_serde_error_t)

(**  Wraps a static C `const struct cdd_type_info ` pointer (or looks up   by registered `lookup_name` when `raw_type_info_ptr == 0`) into a borrowed   `ocaml_serde_type_meta_t` handle.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_type_meta_from_c _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_type_meta_t) (from_voidp ocaml_serde_type_meta_t null) in
  let _ret = _raw_ocaml_serde_type_meta_from_c _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_type_meta_info. *)
let _raw_ocaml_serde_type_meta_info = foreign ~from:_lib "ocaml_serde_type_meta_info" ((ptr ocaml_serde_type_meta_t) @-> (ptr (ptr char)) @-> (ptr size_t) @-> (ptr size_t) @-> returning ocaml_serde_error_t)

(**  Queries struct name, byte size, and field count of a sealed   `type_meta`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_type_meta_info _arg_0 =
  let _out_1 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _out_2 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _out_3 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _ret = _raw_ocaml_serde_type_meta_info _arg_0 _out_1 _out_2 _out_3 in
  Ocaml_serde_error.to_result _ret ((!@ _out_1), (!@ _out_2), (!@ _out_3))

(** Raw Ctypes foreign binding for ocaml_serde_type_meta_json_schema. *)
let _raw_ocaml_serde_type_meta_json_schema = foreign ~from:_lib "ocaml_serde_type_meta_json_schema" ((ptr ocaml_serde_type_meta_t) @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Emits a Draft 2020-12 / OpenAPI 3.2 JSON Schema string for `meta` via   `cdd_reflect_to_json_schema`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_type_meta_json_schema _arg_0 =
  let _out_1 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_type_meta_json_schema _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(**  Opaque handle owning/borrowing a live reflected C struct instance. *)
type ocaml_serde_c_inst

(** Ctypes structure descriptor for ocaml_serde_c_inst. *)
let ocaml_serde_c_inst : ocaml_serde_c_inst structure typ = structure "ocaml_serde_c_inst"

(**  Typedef alias for opaque reflected C struct instance handle. *)
type ocaml_serde_c_inst_t = ocaml_serde_c_inst structure

(** Ctypes descriptor for ocaml_serde_c_inst_t. *)
let ocaml_serde_c_inst_t : ocaml_serde_c_inst_t typ = ocaml_serde_c_inst

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_new. *)
let _raw_ocaml_serde_c_inst_new = foreign ~from:_lib "ocaml_serde_c_inst_new" ((ptr ocaml_serde_type_meta_t) @-> (ptr (ptr ocaml_serde_c_inst_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a default-initialized reflected C struct instance from   `meta` via `cdd_reflect_struct_default`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_new _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_c_inst_t) (from_voidp ocaml_serde_c_inst_t null) in
  let _ret = _raw_ocaml_serde_c_inst_new _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_close. *)
let _raw_ocaml_serde_c_inst_close = foreign ~from:_lib "ocaml_serde_c_inst_close" ((ptr ocaml_serde_c_inst_t) @-> returning ocaml_serde_error_t)

(**  Releases an `ocaml_serde_c_inst_t` handle (running   `cdd_reflect_struct_cleanup` + freeing struct memory when owned).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_close _arg_0 =
  let _ret = _raw_ocaml_serde_c_inst_close _arg_0 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_from_ptr. *)
let _raw_ocaml_serde_c_inst_from_ptr = foreign ~from:_lib "ocaml_serde_c_inst_from_ptr" ((ptr ocaml_serde_type_meta_t) @-> size_t @-> int32_t @-> int32_t @-> (ptr (ptr ocaml_serde_c_inst_t)) @-> returning ocaml_serde_error_t)

(**  Imports a raw C struct pointer (`uintptr_t`) as an owned (`take != 0`)   or borrowed (`take == 0`) `ocaml_serde_c_inst_t` handle.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_from_ptr _arg_0 _arg_1 _arg_2 _arg_3 =
  let _out_4 = Ctypes.allocate (ptr ocaml_serde_c_inst_t) (from_voidp ocaml_serde_c_inst_t null) in
  let _ret = _raw_ocaml_serde_c_inst_from_ptr _arg_0 _arg_1 _arg_2 _arg_3 _out_4 in
  Ocaml_serde_error.to_result _ret (!@ _out_4)

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_as_ptr. *)
let _raw_ocaml_serde_c_inst_as_ptr = foreign ~from:_lib "ocaml_serde_c_inst_as_ptr" ((ptr ocaml_serde_c_inst_t) @-> (ptr size_t) @-> returning ocaml_serde_error_t)

(**  Queries the raw C struct address (`uintptr_t`) of `inst`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_as_ptr _arg_0 =
  let _out_1 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _ret = _raw_ocaml_serde_c_inst_as_ptr _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_deepcopy. *)
let _raw_ocaml_serde_c_inst_deepcopy = foreign ~from:_lib "ocaml_serde_c_inst_deepcopy" ((ptr ocaml_serde_c_inst_t) @-> (ptr (ptr ocaml_serde_c_inst_t)) @-> returning ocaml_serde_error_t)

(**  Deep-copies `inst` via `cdd_reflect_struct_deepcopy`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_deepcopy _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_c_inst_t) (from_voidp ocaml_serde_c_inst_t null) in
  let _ret = _raw_ocaml_serde_c_inst_deepcopy _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_equals. *)
let _raw_ocaml_serde_c_inst_equals = foreign ~from:_lib "ocaml_serde_c_inst_equals" ((ptr ocaml_serde_c_inst_t) @-> (ptr ocaml_serde_c_inst_t) @-> (ptr int32_t) @-> returning ocaml_serde_error_t)

(**  Tests structural equality of two reflected C struct instances via   `cdd_reflect_struct_eq`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_equals _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_ocaml_serde_c_inst_equals _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_validate. *)
let _raw_ocaml_serde_c_inst_validate = foreign ~from:_lib "ocaml_serde_c_inst_validate" ((ptr ocaml_serde_c_inst_t) @-> returning ocaml_serde_error_t)

(**  Validates all fields of `inst` against their `cdd_field_info`   constraints via `cdd_reflect_validate`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_validate _arg_0 =
  let _ret = _raw_ocaml_serde_c_inst_validate _arg_0 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_get_i64. *)
let _raw_ocaml_serde_c_inst_get_i64 = foreign ~from:_lib "ocaml_serde_c_inst_get_i64" ((ptr ocaml_serde_c_inst_t) @-> string @-> (ptr int64_t) @-> returning ocaml_serde_error_t)

(**  Reads a signed 64-bit integer (or widened narrower int / enum / bool)   at nested path or field name `path` on `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_get_i64 _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate int64_t 0L in
  let _ret = _raw_ocaml_serde_c_inst_get_i64 _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_set_i64. *)
let _raw_ocaml_serde_c_inst_set_i64 = foreign ~from:_lib "ocaml_serde_c_inst_set_i64" ((ptr ocaml_serde_c_inst_t) @-> string @-> int64_t @-> returning ocaml_serde_error_t)

(**  Writes a signed 64-bit integer (or narrower int / enum / bool) at   `path` on mutable `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_set_i64 _arg_0 _arg_1 _arg_2 =
  let _ret = _raw_ocaml_serde_c_inst_set_i64 _arg_0 _arg_1 _arg_2 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_get_bool. *)
let _raw_ocaml_serde_c_inst_get_bool = foreign ~from:_lib "ocaml_serde_c_inst_get_bool" ((ptr ocaml_serde_c_inst_t) @-> string @-> (ptr int32_t) @-> returning ocaml_serde_error_t)

(**  Reads a boolean (`0` or `1`) at `path` on `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_get_bool _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate int32_t 0l in
  let _ret = _raw_ocaml_serde_c_inst_get_bool _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_set_bool. *)
let _raw_ocaml_serde_c_inst_set_bool = foreign ~from:_lib "ocaml_serde_c_inst_set_bool" ((ptr ocaml_serde_c_inst_t) @-> string @-> int32_t @-> returning ocaml_serde_error_t)

(**  Writes a boolean (`0` or `1`) at `path` on mutable `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_set_bool _arg_0 _arg_1 _arg_2 =
  let _ret = _raw_ocaml_serde_c_inst_set_bool _arg_0 _arg_1 _arg_2 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_get_double. *)
let _raw_ocaml_serde_c_inst_get_double = foreign ~from:_lib "ocaml_serde_c_inst_get_double" ((ptr ocaml_serde_c_inst_t) @-> string @-> (ptr double) @-> returning ocaml_serde_error_t)

(**  Reads a `double` at `path` on `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_get_double _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate double 0.0 in
  let _ret = _raw_ocaml_serde_c_inst_get_double _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_set_double. *)
let _raw_ocaml_serde_c_inst_set_double = foreign ~from:_lib "ocaml_serde_c_inst_set_double" ((ptr ocaml_serde_c_inst_t) @-> string @-> double @-> returning ocaml_serde_error_t)

(**  Writes a finite `double` at `path` on mutable `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_set_double _arg_0 _arg_1 _arg_2 =
  let _ret = _raw_ocaml_serde_c_inst_set_double _arg_0 _arg_1 _arg_2 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_get_string. *)
let _raw_ocaml_serde_c_inst_get_string = foreign ~from:_lib "ocaml_serde_c_inst_get_string" ((ptr ocaml_serde_c_inst_t) @-> string @-> (ptr int32_t) @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Reads a nullable `char ` string field at `path` on `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_get_string _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate int32_t 0l in
  let _out_3 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_c_inst_get_string _arg_0 _arg_1 _out_2 _out_3 in
  Ocaml_serde_error.to_result _ret ((!@ _out_2), (!@ _out_3))

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_set_string. *)
let _raw_ocaml_serde_c_inst_set_string = foreign ~from:_lib "ocaml_serde_c_inst_set_string" ((ptr ocaml_serde_c_inst_t) @-> string @-> int32_t @-> string @-> returning ocaml_serde_error_t)

(**  Writes a `char ` string field (or `NULL` when `is_null != 0`) at   `path` on mutable `inst`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_set_string _arg_0 _arg_1 _arg_2 _arg_3 =
  let _ret = _raw_ocaml_serde_c_inst_set_string _arg_0 _arg_1 _arg_2 _arg_3 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_to_dom. *)
let _raw_ocaml_serde_c_inst_to_dom = foreign ~from:_lib "ocaml_serde_c_inst_to_dom" ((ptr ocaml_serde_c_inst_t) @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Serializes `inst` directly into a newly allocated JSON object DOM node   via `cdd_reflect_to_json_object` (zero JSON text parsing!).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_to_dom _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_c_inst_to_dom _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_from_dom. *)
let _raw_ocaml_serde_c_inst_from_dom = foreign ~from:_lib "ocaml_serde_c_inst_from_dom" ((ptr ocaml_serde_type_meta_t) @-> (ptr ocaml_serde_node_t) @-> (ptr (ptr ocaml_serde_c_inst_t)) @-> returning ocaml_serde_error_t)

(**  Hydrates a newly allocated C struct instance of `meta` directly from   a JSON object DOM node via `cdd_reflect_from_json_object` (zero JSON text!).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_from_dom _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_c_inst_t) (from_voidp ocaml_serde_c_inst_t null) in
  let _ret = _raw_ocaml_serde_c_inst_from_dom _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_serialize. *)
let _raw_ocaml_serde_c_inst_serialize = foreign ~from:_lib "ocaml_serde_c_inst_serialize" ((ptr ocaml_serde_c_inst_t) @-> int32_t @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Serializes `inst` to a compact JSON string (`format = 0`) or   `application/x-www-form-urlencoded` string (`format = 1`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_serialize _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_c_inst_serialize _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_deserialize. *)
let _raw_ocaml_serde_c_inst_deserialize = foreign ~from:_lib "ocaml_serde_c_inst_deserialize" ((ptr ocaml_serde_type_meta_t) @-> int32_t @-> string @-> (ptr (ptr ocaml_serde_c_inst_t)) @-> returning ocaml_serde_error_t)

(**  Deserializes a JSON string (`format = 0`), `x-www-form-urlencoded`   string (`format = 1`), or `\n`-separated CLI argument list (`format = 2`)   into a newly allocated C struct instance of `meta`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_deserialize _arg_0 _arg_1 _arg_2 =
  let _out_3 = Ctypes.allocate (ptr ocaml_serde_c_inst_t) (from_voidp ocaml_serde_c_inst_t null) in
  let _ret = _raw_ocaml_serde_c_inst_deserialize _arg_0 _arg_1 _arg_2 _out_3 in
  Ocaml_serde_error.to_result _ret (!@ _out_3)

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_diff_merge. *)
let _raw_ocaml_serde_c_inst_diff_merge = foreign ~from:_lib "ocaml_serde_c_inst_diff_merge" ((ptr ocaml_serde_c_inst_t) @-> (ptr ocaml_serde_c_inst_t) @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Computes an RFC 7396 Merge Patch JSON string transforming `src` into   `dst` via `cdd_reflect_merge_patch`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_diff_merge _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_c_inst_diff_merge _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_c_inst_apply_patch. *)
let _raw_ocaml_serde_c_inst_apply_patch = foreign ~from:_lib "ocaml_serde_c_inst_apply_patch" ((ptr ocaml_serde_c_inst_t) @-> int32_t @-> string @-> returning ocaml_serde_error_t)

(**  Applies an RFC 7396 Merge Patch (`is_json_patch = 0`) or RFC 6902 JSON   Patch (`is_json_patch = 1`) onto mutable `inst` in place.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_c_inst_apply_patch _arg_0 _arg_1 _arg_2 =
  let _ret = _raw_ocaml_serde_c_inst_apply_patch _arg_0 _arg_1 _arg_2 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_sql_quote_ident. *)
let _raw_ocaml_serde_sql_quote_ident = foreign ~from:_lib "ocaml_serde_sql_quote_ident" (int32_t @-> string @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Quotes a SQL table or column identifier safely for `dialect` (`"id"`   with doubled `""` for SQLite/Postgres/Db2/ODBC, `` `id` `` with doubled   `` `` `` for MySQL).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_quote_ident _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_sql_quote_ident _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_sql_placeholder. *)
let _raw_ocaml_serde_sql_placeholder = foreign ~from:_lib "ocaml_serde_sql_placeholder" (int32_t @-> int32_t @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Formats a 1-based parameter placeholder for `dialect` (`$1..$N` on   `POSTGRES`, `?` on `SQLITE`/`MYSQL`/`DB2`/`ODBC`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_placeholder _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_sql_placeholder _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_sql_pg_array_encode. *)
let _raw_ocaml_serde_sql_pg_array_encode = foreign ~from:_lib "ocaml_serde_sql_pg_array_encode" ((ptr ocaml_serde_node_t) @-> int32_t @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Encodes a JSON array DOM node of scalars/nulls into a PostgreSQL text   array wire literal (`as_array_ctor == 0`) or `ARRAY\[...\]` SQL expression   (`as_array_ctor != 0`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_pg_array_encode _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_sql_pg_array_encode _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_sql_pg_array_decode. *)
let _raw_ocaml_serde_sql_pg_array_decode = foreign ~from:_lib "ocaml_serde_sql_pg_array_decode" (string @-> int32_t @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Parses a PostgreSQL text array wire literal or `ARRAY\[...\]` SQL   expression into a JSON array DOM node of strings / numbers / booleans /   nulls (forcing all non-NULL elements to JSON strings when `string_mode !=   0`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_pg_array_decode _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_sql_pg_array_decode _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_sql_emit_create_table. *)
let _raw_ocaml_serde_sql_emit_create_table = foreign ~from:_lib "ocaml_serde_sql_emit_create_table" (int32_t @-> string @-> string @-> int32_t @-> (ptr ocaml_serde_type_meta_t) @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Synthesizes a dialect-specific `CREATE TABLE` DDL statement from a   sealed `ocaml_serde_type_meta_t` schema.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_emit_create_table _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 =
  let _out_5 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_sql_emit_create_table _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _out_5 in
  Ocaml_serde_error.to_result _ret (!@ _out_5)

(** Raw Ctypes foreign binding for ocaml_serde_sql_parse_create_table. *)
let _raw_ocaml_serde_sql_parse_create_table = foreign ~from:_lib "ocaml_serde_sql_parse_create_table" (string @-> (ptr (ptr char)) @-> (ptr (ptr char)) @-> (ptr (ptr ocaml_serde_type_meta_t)) @-> returning ocaml_serde_error_t)

(**  Parses a SQL `CREATE TABLE` DDL statement into a sealed dynamic   `ocaml_serde_type_meta_t` schema and extracts the unquoted table and primary   key column names.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_parse_create_table _arg_0 =
  let _out_1 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _out_2 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _out_3 = Ctypes.allocate (ptr ocaml_serde_type_meta_t) (from_voidp ocaml_serde_type_meta_t null) in
  let _ret = _raw_ocaml_serde_sql_parse_create_table _arg_0 _out_1 _out_2 _out_3 in
  Ocaml_serde_error.to_result _ret ((!@ _out_1), (!@ _out_2), (!@ _out_3))

(**  Opaque handle to a typed multi-row/multi-column SQL cell buffer. *)
type ocaml_serde_sql_buf

(** Ctypes structure descriptor for ocaml_serde_sql_buf. *)
let ocaml_serde_sql_buf : ocaml_serde_sql_buf structure typ = structure "ocaml_serde_sql_buf"

(**  Typedef alias for opaque SQL bind and hydration cell buffer. *)
type ocaml_serde_sql_buf_t = ocaml_serde_sql_buf structure

(** Ctypes descriptor for ocaml_serde_sql_buf_t. *)
let ocaml_serde_sql_buf_t : ocaml_serde_sql_buf_t typ = ocaml_serde_sql_buf

(** Raw Ctypes foreign binding for ocaml_serde_sql_buf_new. *)
let _raw_ocaml_serde_sql_buf_new = foreign ~from:_lib "ocaml_serde_sql_buf_new" (size_t @-> size_t @-> (ptr (ptr ocaml_serde_sql_buf_t)) @-> returning ocaml_serde_error_t)

(**  Allocates a tabular `rows x cols` SQL cell buffer for rowset hydration   and parameterized DML binding.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_buf_new _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_sql_buf_t) (from_voidp ocaml_serde_sql_buf_t null) in
  let _ret = _raw_ocaml_serde_sql_buf_new _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_sql_buf_close. *)
let _raw_ocaml_serde_sql_buf_close = foreign ~from:_lib "ocaml_serde_sql_buf_close" ((ptr ocaml_serde_sql_buf_t) @-> returning ocaml_serde_error_t)

(**  Releases an `ocaml_serde_sql_buf_t` handle and all owned cell bytes.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_buf_close _arg_0 =
  let _ret = _raw_ocaml_serde_sql_buf_close _arg_0 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_sql_buf_dims. *)
let _raw_ocaml_serde_sql_buf_dims = foreign ~from:_lib "ocaml_serde_sql_buf_dims" ((ptr ocaml_serde_sql_buf_t) @-> (ptr size_t) @-> (ptr size_t) @-> returning ocaml_serde_error_t)

(**  Queries `(n_rows, n_cols)` dimensions of `buf`.
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_buf_dims _arg_0 =
  let _out_1 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _out_2 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _ret = _raw_ocaml_serde_sql_buf_dims _arg_0 _out_1 _out_2 in
  Ocaml_serde_error.to_result _ret ((!@ _out_1), (!@ _out_2))

(** Raw Ctypes foreign binding for ocaml_serde_sql_buf_set_col_name. *)
let _raw_ocaml_serde_sql_buf_set_col_name = foreign ~from:_lib "ocaml_serde_sql_buf_set_col_name" ((ptr ocaml_serde_sql_buf_t) @-> size_t @-> string @-> returning ocaml_serde_error_t)

(**  Sets the column identifier for column `col` (`0 <= col < n_cols`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_buf_set_col_name _arg_0 _arg_1 _arg_2 =
  let _ret = _raw_ocaml_serde_sql_buf_set_col_name _arg_0 _arg_1 _arg_2 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_sql_buf_get_col_name. *)
let _raw_ocaml_serde_sql_buf_get_col_name = foreign ~from:_lib "ocaml_serde_sql_buf_get_col_name" ((ptr ocaml_serde_sql_buf_t) @-> size_t @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Queries the column identifier for column `col`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_buf_get_col_name _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_sql_buf_get_col_name _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_sql_buf_set_scalar. *)
let _raw_ocaml_serde_sql_buf_set_scalar = foreign ~from:_lib "ocaml_serde_sql_buf_set_scalar" ((ptr ocaml_serde_sql_buf_t) @-> size_t @-> size_t @-> int32_t @-> int64_t @-> double @-> returning ocaml_serde_error_t)

(**  Stores a `NULL`, `BOOL`, `I32`, `I64`, `U64`, or `F64` cell at   `(row, col)`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_buf_set_scalar _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 =
  let _ret = _raw_ocaml_serde_sql_buf_set_scalar _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_sql_buf_set_i128. *)
let _raw_ocaml_serde_sql_buf_set_i128 = foreign ~from:_lib "ocaml_serde_sql_buf_set_i128" ((ptr ocaml_serde_sql_buf_t) @-> size_t @-> size_t @-> (ptr ocaml_serde_i128_pod_t) @-> returning ocaml_serde_error_t)

(**  Stores a signed 128-bit integer cell at `(row, col)`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_buf_set_i128 _arg_0 _arg_1 _arg_2 _arg_3 =
  let _ret = _raw_ocaml_serde_sql_buf_set_i128 _arg_0 _arg_1 _arg_2 _arg_3 in
  Ocaml_serde_error.to_result _ret ()

(** Foreign C declaration. *)
type ocaml_serde_decimal_pod

(** Ctypes structure descriptor for ocaml_serde_decimal_pod. *)
let ocaml_serde_decimal_pod : ocaml_serde_decimal_pod structure typ = structure "ocaml_serde_decimal_pod"

(**  Four little-endian base-1,000,000,000 unsigned limbs (36-38     digits). *)
let ocaml_serde_decimal_pod_dec_limbs = field ocaml_serde_decimal_pod "dec_limbs" (Ctypes.array 4 uint32_t)

(**  Fractional base-10 scale (`0..38`). *)
let ocaml_serde_decimal_pod_dec_scale = field ocaml_serde_decimal_pod "dec_scale" int32_t

(**  Algebraic sign (`0` non-negative, `1` negative). *)
let ocaml_serde_decimal_pod_dec_sign = field ocaml_serde_decimal_pod "dec_sign" int32_t

(**  Non-zero if value represents SQL `NaN` (`DECFLOAT`). *)
let ocaml_serde_decimal_pod_dec_is_nan = field ocaml_serde_decimal_pod "dec_is_nan" int32_t

(** Seals the ocaml_serde_decimal_pod layout. *)
let () = seal ocaml_serde_decimal_pod

(**  Typedef alias for 38-digit fixed-point decimal POD struct. *)
type ocaml_serde_decimal_pod_t = ocaml_serde_decimal_pod structure

(** Ctypes descriptor for ocaml_serde_decimal_pod_t. *)
let ocaml_serde_decimal_pod_t : ocaml_serde_decimal_pod_t typ = ocaml_serde_decimal_pod

(** Raw Ctypes foreign binding for ocaml_serde_sql_buf_set_decimal. *)
let _raw_ocaml_serde_sql_buf_set_decimal = foreign ~from:_lib "ocaml_serde_sql_buf_set_decimal" ((ptr ocaml_serde_sql_buf_t) @-> size_t @-> size_t @-> (ptr ocaml_serde_decimal_pod_t) @-> returning ocaml_serde_error_t)

(**  Stores a 38-digit fixed-point decimal cell at `(row, col)`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_buf_set_decimal _arg_0 _arg_1 _arg_2 _arg_3 =
  let _ret = _raw_ocaml_serde_sql_buf_set_decimal _arg_0 _arg_1 _arg_2 _arg_3 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_sql_buf_set_bytes. *)
let _raw_ocaml_serde_sql_buf_set_bytes = foreign ~from:_lib "ocaml_serde_sql_buf_set_bytes" ((ptr ocaml_serde_sql_buf_t) @-> size_t @-> size_t @-> int32_t @-> string @-> size_t @-> returning ocaml_serde_error_t)

(**  Stores a binary-safe `TEXT`, `BLOB`, `SCALAR_ARRAY`, or `JSON` byte   slice cell at `(row, col)`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_buf_set_bytes _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 =
  let _ret = _raw_ocaml_serde_sql_buf_set_bytes _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_sql_buf_get_cell. *)
let _raw_ocaml_serde_sql_buf_get_cell = foreign ~from:_lib "ocaml_serde_sql_buf_get_cell" ((ptr ocaml_serde_sql_buf_t) @-> size_t @-> size_t @-> (ptr int32_t) @-> (ptr int64_t) @-> (ptr double) @-> (ptr ocaml_serde_i128_pod_t) @-> (ptr ocaml_serde_decimal_pod_t) @-> (ptr (ptr uint8_t)) @-> (ptr size_t) @-> returning ocaml_serde_error_t)

(**  Inspects a cell at `(row, col)` in `buf`, returning its discriminator   tag and scalar/128-bit/decimal/byte payloads.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_buf_get_cell _arg_0 _arg_1 _arg_2 =
  let _out_3 = Ctypes.allocate int32_t 0l in
  let _out_4 = Ctypes.allocate int64_t 0L in
  let _out_5 = Ctypes.allocate double 0.0 in
  let _out_6 = Ctypes.allocate ocaml_serde_i128_pod_t (make ocaml_serde_i128_pod) in
  let _out_7 = Ctypes.allocate ocaml_serde_decimal_pod_t (make ocaml_serde_decimal_pod) in
  let _out_8 = Ctypes.allocate (ptr uint8_t) (from_voidp uint8_t null) in
  let _out_9 = Ctypes.allocate size_t Unsigned.Size_t.zero in
  let _ret = _raw_ocaml_serde_sql_buf_get_cell _arg_0 _arg_1 _arg_2 _out_3 _out_4 _out_5 _out_6 _out_7 _out_8 _out_9 in
  Ocaml_serde_error.to_result _ret ((!@ _out_3), (!@ _out_4), (!@ _out_5), (!@ _out_6), (!@ _out_7), (!@ _out_8), (!@ _out_9))

(** Raw Ctypes foreign binding for ocaml_serde_sql_cell_to_literal. *)
let _raw_ocaml_serde_sql_cell_to_literal = foreign ~from:_lib "ocaml_serde_sql_cell_to_literal" (int32_t @-> (ptr ocaml_serde_sql_buf_t) @-> size_t @-> size_t @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Formats cell `(row, col)` as a dialect-safe SQL literal (`NULL`,   `TRUE`/`1`, `'escaped''text'`, `X'...'`/`'\\x...'`, exact decimal, etc.).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_cell_to_literal _arg_0 _arg_1 _arg_2 _arg_3 =
  let _out_4 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_sql_cell_to_literal _arg_0 _arg_1 _arg_2 _arg_3 _out_4 in
  Ocaml_serde_error.to_result _ret (!@ _out_4)

(** Raw Ctypes foreign binding for ocaml_serde_sql_cell_of_literal. *)
let _raw_ocaml_serde_sql_cell_of_literal = foreign ~from:_lib "ocaml_serde_sql_cell_of_literal" (int32_t @-> string @-> (ptr ocaml_serde_sql_buf_t) @-> size_t @-> size_t @-> returning ocaml_serde_error_t)

(**  Parses a SQL literal token (`NULL`, `TRUE`/`FALSE`, integer, decimal,   `'...'` string, `X'...'` / `E'\\x...'` hex blob) into cell `(row, col)` of   `buf`.
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_cell_of_literal _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 =
  let _ret = _raw_ocaml_serde_sql_cell_of_literal _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_sql_buf_to_dom. *)
let _raw_ocaml_serde_sql_buf_to_dom = foreign ~from:_lib "ocaml_serde_sql_buf_to_dom" ((ptr ocaml_serde_sql_buf_t) @-> (ptr (ptr ocaml_serde_node_t)) @-> returning ocaml_serde_error_t)

(**  Converts all rows of `buf` into a JSON array of JSON objects keyed by   column names (zero intermediate text parsing!).
    @param _arg_0 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_buf_to_dom _arg_0 =
  let _out_1 = Ctypes.allocate (ptr ocaml_serde_node_t) (from_voidp ocaml_serde_node_t null) in
  let _ret = _raw_ocaml_serde_sql_buf_to_dom _arg_0 _out_1 in
  Ocaml_serde_error.to_result _ret (!@ _out_1)

(** Raw Ctypes foreign binding for ocaml_serde_sql_buf_from_dom. *)
let _raw_ocaml_serde_sql_buf_from_dom = foreign ~from:_lib "ocaml_serde_sql_buf_from_dom" ((ptr ocaml_serde_node_t) @-> string @-> (ptr (ptr ocaml_serde_sql_buf_t)) @-> returning ocaml_serde_error_t)

(**  Populates a new `ocaml_serde_sql_buf_t` from a JSON array of JSON   objects (inferring union of column names in first-seen order when `cols_csv`   is `""`, or using comma-separated `cols_csv` column order).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_buf_from_dom _arg_0 _arg_1 =
  let _out_2 = Ctypes.allocate (ptr ocaml_serde_sql_buf_t) (from_voidp ocaml_serde_sql_buf_t null) in
  let _ret = _raw_ocaml_serde_sql_buf_from_dom _arg_0 _arg_1 _out_2 in
  Ocaml_serde_error.to_result _ret (!@ _out_2)

(** Raw Ctypes foreign binding for ocaml_serde_sql_hydrate_c_inst. *)
let _raw_ocaml_serde_sql_hydrate_c_inst = foreign ~from:_lib "ocaml_serde_sql_hydrate_c_inst" ((ptr ocaml_serde_type_meta_t) @-> (ptr ocaml_serde_sql_buf_t) @-> size_t @-> int32_t @-> (ptr (ptr ocaml_serde_c_inst_t)) @-> returning ocaml_serde_error_t)

(**  Hydrates row `row` of `buf` directly into a reflected C struct   instance of `meta` (matching column names against field `wire_name`,   `de_wire_name`, `name`, and `aliases`; enforcing single-row cardinality when   `require_single_row != 0`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_hydrate_c_inst _arg_0 _arg_1 _arg_2 _arg_3 =
  let _out_4 = Ctypes.allocate (ptr ocaml_serde_c_inst_t) (from_voidp ocaml_serde_c_inst_t null) in
  let _ret = _raw_ocaml_serde_sql_hydrate_c_inst _arg_0 _arg_1 _arg_2 _arg_3 _out_4 in
  Ocaml_serde_error.to_result _ret (!@ _out_4)

(** Raw Ctypes foreign binding for ocaml_serde_sql_dehydrate_c_inst. *)
let _raw_ocaml_serde_sql_dehydrate_c_inst = foreign ~from:_lib "ocaml_serde_sql_dehydrate_c_inst" ((ptr ocaml_serde_c_inst_t) @-> (ptr ocaml_serde_sql_buf_t) @-> size_t @-> returning ocaml_serde_error_t)

(**  Dehydrates a reflected C struct instance `inst` into row `row` of   `buf` (populating column names on row `0`).
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_dehydrate_c_inst _arg_0 _arg_1 _arg_2 =
  let _ret = _raw_ocaml_serde_sql_dehydrate_c_inst _arg_0 _arg_1 _arg_2 in
  Ocaml_serde_error.to_result _ret ()

(** Raw Ctypes foreign binding for ocaml_serde_sql_build_dml. *)
let _raw_ocaml_serde_sql_build_dml = foreign ~from:_lib "ocaml_serde_sql_build_dml" (int32_t @-> int32_t @-> string @-> string @-> string @-> size_t @-> int64_t @-> (ptr (ptr char)) @-> returning ocaml_serde_error_t)

(**  Synthesizes parameterized SQL DML statements across all 5 dialects:   - `dml_kind = 0`: `SELECT <cols> FROM <tbl> \[WHERE <pk> = <p1>\]`   - `dml_kind = 1`: `INSERT INTO <tbl> (<cols>) VALUES (...), ...` (`n_rows >=   1` batch!)   - `dml_kind = 2`: `UPDATE <tbl> SET <dirty_cols> WHERE <pk> = <p_last>`   - `dml_kind = 3`: Dialect-native `UPSERT` (`ON CONFLICT DO UPDATE`, `ON   DUPLICATE KEY UPDATE`, or `MERGE INTO` for Db2/ODBC!)   - `dml_kind = 4`: ` <pk_or_col> IN (<p1>, ..., <pN>)` (or `1 = 0` when
    @param _arg_0 Input argument.
    @param _arg_1 Input argument.
    @param _arg_2 Input argument.
    @param _arg_3 Input argument.
    @param _arg_4 Input argument.
    @param _arg_5 Input argument.
    @param _arg_6 Input argument.
    @return Wrapped call result. *)
let ocaml_serde_sql_build_dml _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 _arg_6 =
  let _out_7 = Ctypes.allocate (ptr char) (from_voidp char null) in
  let _ret = _raw_ocaml_serde_sql_build_dml _arg_0 _arg_1 _arg_2 _arg_3 _arg_4 _arg_5 _arg_6 _out_7 in
  Ocaml_serde_error.to_result _ret (!@ _out_7)

(** Foreign C declaration. *)
module Ocaml_serde_json_kind = struct
  (** Enumerator constant. *)
  let ocaml_serde_json_null = 1

  (** Enumerator constant. *)
  let ocaml_serde_json_bool = 2

  (** Enumerator constant. *)
  let ocaml_serde_json_number = 3

  (** Enumerator constant. *)
  let ocaml_serde_json_string = 4

  (** Enumerator constant. *)
  let ocaml_serde_json_array = 5

  (** Enumerator constant. *)
  let ocaml_serde_json_object = 6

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
  let of_int v =
    if v = ocaml_serde_json_null then `OCAML_SERDE_JSON_NULL
    else if v = ocaml_serde_json_bool then `OCAML_SERDE_JSON_BOOL
    else if v = ocaml_serde_json_number then `OCAML_SERDE_JSON_NUMBER
    else if v = ocaml_serde_json_string then `OCAML_SERDE_JSON_STRING
    else if v = ocaml_serde_json_array then `OCAML_SERDE_JSON_ARRAY
    else if v = ocaml_serde_json_object then `OCAML_SERDE_JSON_OBJECT
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `OCAML_SERDE_JSON_NULL -> ocaml_serde_json_null
    | `OCAML_SERDE_JSON_BOOL -> ocaml_serde_json_bool
    | `OCAML_SERDE_JSON_NUMBER -> ocaml_serde_json_number
    | `OCAML_SERDE_JSON_STRING -> ocaml_serde_json_string
    | `OCAML_SERDE_JSON_ARRAY -> ocaml_serde_json_array
    | `OCAML_SERDE_JSON_OBJECT -> ocaml_serde_json_object
    | `Unknown v -> v

  (** Folds an enum return status and output value into a [result].
      @param code Returned enum status ([0] denotes success).
      @param ok_val Output value when [code] is [0].
      @return [Ok ok_val] when [to_int code = 0], otherwise [Error code]. *)
  let to_result code ok_val =
    if to_int code <> 0 then Error code else Ok ok_val

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type ocaml_serde_json_kind = Ocaml_serde_json_kind.t

(** Ctypes view for ocaml_serde_json_kind. *)
let ocaml_serde_json_kind : ocaml_serde_json_kind typ = Ocaml_serde_json_kind.t_view

(** Foreign C declaration. *)
module Ocaml_serde_num_kind = struct
  (** Enumerator constant. *)
  let ocaml_serde_num_double = 0

  (** Enumerator constant. *)
  let ocaml_serde_num_int64 = 1

  (** Enumerator constant. *)
  let ocaml_serde_num_uint64 = 2

  (** Enumerator constant. *)
  let ocaml_serde_num_int128 = 3

  (** Enumerator constant. *)
  let ocaml_serde_num_uint128 = 4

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
  let of_int v =
    if v = ocaml_serde_num_double then `OCAML_SERDE_NUM_DOUBLE
    else if v = ocaml_serde_num_int64 then `OCAML_SERDE_NUM_INT64
    else if v = ocaml_serde_num_uint64 then `OCAML_SERDE_NUM_UINT64
    else if v = ocaml_serde_num_int128 then `OCAML_SERDE_NUM_INT128
    else if v = ocaml_serde_num_uint128 then `OCAML_SERDE_NUM_UINT128
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `OCAML_SERDE_NUM_DOUBLE -> ocaml_serde_num_double
    | `OCAML_SERDE_NUM_INT64 -> ocaml_serde_num_int64
    | `OCAML_SERDE_NUM_UINT64 -> ocaml_serde_num_uint64
    | `OCAML_SERDE_NUM_INT128 -> ocaml_serde_num_int128
    | `OCAML_SERDE_NUM_UINT128 -> ocaml_serde_num_uint128
    | `Unknown v -> v

  (** Folds an enum return status and output value into a [result].
      @param code Returned enum status ([0] denotes success).
      @param ok_val Output value when [code] is [0].
      @return [Ok ok_val] when [to_int code = 0], otherwise [Error code]. *)
  let to_result code ok_val =
    if to_int code <> 0 then Error code else Ok ok_val

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type ocaml_serde_num_kind = Ocaml_serde_num_kind.t

(** Ctypes view for ocaml_serde_num_kind. *)
let ocaml_serde_num_kind : ocaml_serde_num_kind typ = Ocaml_serde_num_kind.t_view

(** Foreign C declaration. *)
module Ocaml_serde_case_rule = struct
  (** Enumerator constant. *)
  let ocaml_serde_case_none = 0

  (** Enumerator constant. *)
  let ocaml_serde_case_lowercase = 1

  (** Enumerator constant. *)
  let ocaml_serde_case_uppercase = 2

  (** Enumerator constant. *)
  let ocaml_serde_case_pascal_case = 3

  (** Enumerator constant. *)
  let ocaml_serde_case_camel_case = 4

  (** Enumerator constant. *)
  let ocaml_serde_case_snake_case = 5

  (** Enumerator constant. *)
  let ocaml_serde_case_screaming_snake_case = 6

  (** Enumerator constant. *)
  let ocaml_serde_case_kebab_case = 7

  (** Enumerator constant. *)
  let ocaml_serde_case_screaming_kebab_case = 8

  (** Enumerator constant. *)
  let ocaml_serde_case_train_case = 9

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
  let of_int v =
    if v = ocaml_serde_case_none then `OCAML_SERDE_CASE_NONE
    else if v = ocaml_serde_case_lowercase then `OCAML_SERDE_CASE_LOWERCASE
    else if v = ocaml_serde_case_uppercase then `OCAML_SERDE_CASE_UPPERCASE
    else if v = ocaml_serde_case_pascal_case then `OCAML_SERDE_CASE_PASCAL_CASE
    else if v = ocaml_serde_case_camel_case then `OCAML_SERDE_CASE_CAMEL_CASE
    else if v = ocaml_serde_case_snake_case then `OCAML_SERDE_CASE_SNAKE_CASE
    else if v = ocaml_serde_case_screaming_snake_case then `OCAML_SERDE_CASE_SCREAMING_SNAKE_CASE
    else if v = ocaml_serde_case_kebab_case then `OCAML_SERDE_CASE_KEBAB_CASE
    else if v = ocaml_serde_case_screaming_kebab_case then `OCAML_SERDE_CASE_SCREAMING_KEBAB_CASE
    else if v = ocaml_serde_case_train_case then `OCAML_SERDE_CASE_TRAIN_CASE
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `OCAML_SERDE_CASE_NONE -> ocaml_serde_case_none
    | `OCAML_SERDE_CASE_LOWERCASE -> ocaml_serde_case_lowercase
    | `OCAML_SERDE_CASE_UPPERCASE -> ocaml_serde_case_uppercase
    | `OCAML_SERDE_CASE_PASCAL_CASE -> ocaml_serde_case_pascal_case
    | `OCAML_SERDE_CASE_CAMEL_CASE -> ocaml_serde_case_camel_case
    | `OCAML_SERDE_CASE_SNAKE_CASE -> ocaml_serde_case_snake_case
    | `OCAML_SERDE_CASE_SCREAMING_SNAKE_CASE -> ocaml_serde_case_screaming_snake_case
    | `OCAML_SERDE_CASE_KEBAB_CASE -> ocaml_serde_case_kebab_case
    | `OCAML_SERDE_CASE_SCREAMING_KEBAB_CASE -> ocaml_serde_case_screaming_kebab_case
    | `OCAML_SERDE_CASE_TRAIN_CASE -> ocaml_serde_case_train_case
    | `Unknown v -> v

  (** Folds an enum return status and output value into a [result].
      @param code Returned enum status ([0] denotes success).
      @param ok_val Output value when [code] is [0].
      @return [Ok ok_val] when [to_int code = 0], otherwise [Error code]. *)
  let to_result code ok_val =
    if to_int code <> 0 then Error code else Ok ok_val

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type ocaml_serde_case_rule = Ocaml_serde_case_rule.t

(** Ctypes view for ocaml_serde_case_rule. *)
let ocaml_serde_case_rule : ocaml_serde_case_rule typ = Ocaml_serde_case_rule.t_view

(** Foreign C declaration. *)
module Ocaml_serde_field_kind = struct
  (** Enumerator constant. *)
  let ocaml_serde_field_unknown = 0

  (** Enumerator constant. *)
  let ocaml_serde_field_integer = 1

  (** Enumerator constant. *)
  let ocaml_serde_field_number = 2

  (** Enumerator constant. *)
  let ocaml_serde_field_boolean = 3

  (** Enumerator constant. *)
  let ocaml_serde_field_string = 4

  (** Enumerator constant. *)
  let ocaml_serde_field_enum = 5

  (** Enumerator constant. *)
  let ocaml_serde_field_object = 6

  (** Enumerator constant. *)
  let ocaml_serde_field_array = 7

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
  let of_int v =
    if v = ocaml_serde_field_unknown then `OCAML_SERDE_FIELD_UNKNOWN
    else if v = ocaml_serde_field_integer then `OCAML_SERDE_FIELD_INTEGER
    else if v = ocaml_serde_field_number then `OCAML_SERDE_FIELD_NUMBER
    else if v = ocaml_serde_field_boolean then `OCAML_SERDE_FIELD_BOOLEAN
    else if v = ocaml_serde_field_string then `OCAML_SERDE_FIELD_STRING
    else if v = ocaml_serde_field_enum then `OCAML_SERDE_FIELD_ENUM
    else if v = ocaml_serde_field_object then `OCAML_SERDE_FIELD_OBJECT
    else if v = ocaml_serde_field_array then `OCAML_SERDE_FIELD_ARRAY
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `OCAML_SERDE_FIELD_UNKNOWN -> ocaml_serde_field_unknown
    | `OCAML_SERDE_FIELD_INTEGER -> ocaml_serde_field_integer
    | `OCAML_SERDE_FIELD_NUMBER -> ocaml_serde_field_number
    | `OCAML_SERDE_FIELD_BOOLEAN -> ocaml_serde_field_boolean
    | `OCAML_SERDE_FIELD_STRING -> ocaml_serde_field_string
    | `OCAML_SERDE_FIELD_ENUM -> ocaml_serde_field_enum
    | `OCAML_SERDE_FIELD_OBJECT -> ocaml_serde_field_object
    | `OCAML_SERDE_FIELD_ARRAY -> ocaml_serde_field_array
    | `Unknown v -> v

  (** Folds an enum return status and output value into a [result].
      @param code Returned enum status ([0] denotes success).
      @param ok_val Output value when [code] is [0].
      @return [Ok ok_val] when [to_int code = 0], otherwise [Error code]. *)
  let to_result code ok_val =
    if to_int code <> 0 then Error code else Ok ok_val

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type ocaml_serde_field_kind = Ocaml_serde_field_kind.t

(** Ctypes view for ocaml_serde_field_kind. *)
let ocaml_serde_field_kind : ocaml_serde_field_kind typ = Ocaml_serde_field_kind.t_view

(** Foreign C declaration. *)
module Ocaml_serde_sql_dialect = struct
  (** Enumerator constant. *)
  let ocaml_serde_sql_sqlite = 0

  (** Enumerator constant. *)
  let ocaml_serde_sql_postgres = 1

  (** Enumerator constant. *)
  let ocaml_serde_sql_mysql = 2

  (** Enumerator constant. *)
  let ocaml_serde_sql_db2 = 3

  (** Enumerator constant. *)
  let ocaml_serde_sql_odbc = 4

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
  let of_int v =
    if v = ocaml_serde_sql_sqlite then `OCAML_SERDE_SQL_SQLITE
    else if v = ocaml_serde_sql_postgres then `OCAML_SERDE_SQL_POSTGRES
    else if v = ocaml_serde_sql_mysql then `OCAML_SERDE_SQL_MYSQL
    else if v = ocaml_serde_sql_db2 then `OCAML_SERDE_SQL_DB2
    else if v = ocaml_serde_sql_odbc then `OCAML_SERDE_SQL_ODBC
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `OCAML_SERDE_SQL_SQLITE -> ocaml_serde_sql_sqlite
    | `OCAML_SERDE_SQL_POSTGRES -> ocaml_serde_sql_postgres
    | `OCAML_SERDE_SQL_MYSQL -> ocaml_serde_sql_mysql
    | `OCAML_SERDE_SQL_DB2 -> ocaml_serde_sql_db2
    | `OCAML_SERDE_SQL_ODBC -> ocaml_serde_sql_odbc
    | `Unknown v -> v

  (** Folds an enum return status and output value into a [result].
      @param code Returned enum status ([0] denotes success).
      @param ok_val Output value when [code] is [0].
      @return [Ok ok_val] when [to_int code = 0], otherwise [Error code]. *)
  let to_result code ok_val =
    if to_int code <> 0 then Error code else Ok ok_val

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type ocaml_serde_sql_dialect = Ocaml_serde_sql_dialect.t

(** Ctypes view for ocaml_serde_sql_dialect. *)
let ocaml_serde_sql_dialect : ocaml_serde_sql_dialect typ = Ocaml_serde_sql_dialect.t_view

(** Foreign C declaration. *)
module Ocaml_serde_sql_cell_kind = struct
  (** Enumerator constant. *)
  let ocaml_serde_cell_null = 0

  (** Enumerator constant. *)
  let ocaml_serde_cell_bool = 1

  (** Enumerator constant. *)
  let ocaml_serde_cell_i32 = 2

  (** Enumerator constant. *)
  let ocaml_serde_cell_i64 = 3

  (** Enumerator constant. *)
  let ocaml_serde_cell_u64 = 4

  (** Enumerator constant. *)
  let ocaml_serde_cell_i128 = 5

  (** Enumerator constant. *)
  let ocaml_serde_cell_f64 = 6

  (** Enumerator constant. *)
  let ocaml_serde_cell_decimal = 7

  (** Enumerator constant. *)
  let ocaml_serde_cell_text = 8

  (** Enumerator constant. *)
  let ocaml_serde_cell_blob = 9

  (** Enumerator constant. *)
  let ocaml_serde_cell_scalar_array = 10

  (** Enumerator constant. *)
  let ocaml_serde_cell_json = 11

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
  let of_int v =
    if v = ocaml_serde_cell_null then `OCAML_SERDE_CELL_NULL
    else if v = ocaml_serde_cell_bool then `OCAML_SERDE_CELL_BOOL
    else if v = ocaml_serde_cell_i32 then `OCAML_SERDE_CELL_I32
    else if v = ocaml_serde_cell_i64 then `OCAML_SERDE_CELL_I64
    else if v = ocaml_serde_cell_u64 then `OCAML_SERDE_CELL_U64
    else if v = ocaml_serde_cell_i128 then `OCAML_SERDE_CELL_I128
    else if v = ocaml_serde_cell_f64 then `OCAML_SERDE_CELL_F64
    else if v = ocaml_serde_cell_decimal then `OCAML_SERDE_CELL_DECIMAL
    else if v = ocaml_serde_cell_text then `OCAML_SERDE_CELL_TEXT
    else if v = ocaml_serde_cell_blob then `OCAML_SERDE_CELL_BLOB
    else if v = ocaml_serde_cell_scalar_array then `OCAML_SERDE_CELL_SCALAR_ARRAY
    else if v = ocaml_serde_cell_json then `OCAML_SERDE_CELL_JSON
    else `Unknown v

  (** Converts variant tag to integer code.
      @param x Variant tag.
      @return Encoded integer code. *)
  let to_int x =
    match x with
    | `OCAML_SERDE_CELL_NULL -> ocaml_serde_cell_null
    | `OCAML_SERDE_CELL_BOOL -> ocaml_serde_cell_bool
    | `OCAML_SERDE_CELL_I32 -> ocaml_serde_cell_i32
    | `OCAML_SERDE_CELL_I64 -> ocaml_serde_cell_i64
    | `OCAML_SERDE_CELL_U64 -> ocaml_serde_cell_u64
    | `OCAML_SERDE_CELL_I128 -> ocaml_serde_cell_i128
    | `OCAML_SERDE_CELL_F64 -> ocaml_serde_cell_f64
    | `OCAML_SERDE_CELL_DECIMAL -> ocaml_serde_cell_decimal
    | `OCAML_SERDE_CELL_TEXT -> ocaml_serde_cell_text
    | `OCAML_SERDE_CELL_BLOB -> ocaml_serde_cell_blob
    | `OCAML_SERDE_CELL_SCALAR_ARRAY -> ocaml_serde_cell_scalar_array
    | `OCAML_SERDE_CELL_JSON -> ocaml_serde_cell_json
    | `Unknown v -> v

  (** Folds an enum return status and output value into a [result].
      @param code Returned enum status ([0] denotes success).
      @param ok_val Output value when [code] is [0].
      @return [Ok ok_val] when [to_int code = 0], otherwise [Error code]. *)
  let to_result code ok_val =
    if to_int code <> 0 then Error code else Ok ok_val

  (** Ctypes view for enum values. *)
  let t_view : t typ = view ~read:of_int ~write:to_int int
end

(** Foreign C declaration. *)
type ocaml_serde_sql_cell_kind = Ocaml_serde_sql_cell_kind.t

(** Ctypes view for ocaml_serde_sql_cell_kind. *)
let ocaml_serde_sql_cell_kind : ocaml_serde_sql_cell_kind typ = Ocaml_serde_sql_cell_kind.t_view

(** Foreign C declaration. *)
type ocaml_serde_json_kind_t = ocaml_serde_json_kind

(** Ctypes descriptor for ocaml_serde_json_kind_t. *)
let ocaml_serde_json_kind_t : ocaml_serde_json_kind_t typ = ocaml_serde_json_kind

(** Foreign C declaration. *)
type ocaml_serde_num_kind_t = ocaml_serde_num_kind

(** Ctypes descriptor for ocaml_serde_num_kind_t. *)
let ocaml_serde_num_kind_t : ocaml_serde_num_kind_t typ = ocaml_serde_num_kind

(** Foreign C declaration. *)
type ocaml_serde_case_rule_t = ocaml_serde_case_rule

(** Ctypes descriptor for ocaml_serde_case_rule_t. *)
let ocaml_serde_case_rule_t : ocaml_serde_case_rule_t typ = ocaml_serde_case_rule

(** Foreign C declaration. *)
type ocaml_serde_field_kind_t = ocaml_serde_field_kind

(** Ctypes descriptor for ocaml_serde_field_kind_t. *)
let ocaml_serde_field_kind_t : ocaml_serde_field_kind_t typ = ocaml_serde_field_kind

(** Foreign C declaration. *)
type ocaml_serde_sql_dialect_t = ocaml_serde_sql_dialect

(** Ctypes descriptor for ocaml_serde_sql_dialect_t. *)
let ocaml_serde_sql_dialect_t : ocaml_serde_sql_dialect_t typ = ocaml_serde_sql_dialect

(** Foreign C declaration. *)
type ocaml_serde_sql_cell_kind_t = ocaml_serde_sql_cell_kind

(** Ctypes descriptor for ocaml_serde_sql_cell_kind_t. *)
let ocaml_serde_sql_cell_kind_t : ocaml_serde_sql_cell_kind_t typ = ocaml_serde_sql_cell_kind

(** Companion C-stub ABI verification primitives. *)
module Stubs = struct
  (** Queries compiled C-stub ABI version.
      @param () Unit argument.
      @return Stub ABI version integer. *)
  external stub_abi_version : unit -> int = "cdd_ocaml_ocaml_serde_c_abi_version"

  (** Stub symbol ping for ocaml_serde_error_to_string.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_error_to_string : unit -> int = "cdd_ocaml_stub_ocaml_serde_error_to_string"

  (** Stub symbol ping for ocaml_serde_error_from_cdd.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_error_from_cdd : unit -> int = "cdd_ocaml_stub_ocaml_serde_error_from_cdd"

  (** Stub symbol ping for ocaml_serde_test_set_fail_alloc_at.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_test_set_fail_alloc_at : unit -> int = "cdd_ocaml_stub_ocaml_serde_test_set_fail_alloc_at"

  (** Stub symbol ping for ocaml_serde_test_reset_alloc.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_test_reset_alloc : unit -> int = "cdd_ocaml_stub_ocaml_serde_test_reset_alloc"

  (** Stub symbol ping for ocaml_serde_free_cstring.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_free_cstring : unit -> int = "cdd_ocaml_stub_ocaml_serde_free_cstring"

  (** Stub symbol ping for ocaml_serde_version.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_version : unit -> int = "cdd_ocaml_stub_ocaml_serde_version"

  (** Stub symbol ping for ocaml_serde_node_close.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_close : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_close"

  (** Stub symbol ping for ocaml_serde_node_new_null.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_new_null : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_new_null"

  (** Stub symbol ping for ocaml_serde_node_new_bool.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_new_bool : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_new_bool"

  (** Stub symbol ping for ocaml_serde_node_new_float.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_new_float : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_new_float"

  (** Stub symbol ping for ocaml_serde_node_new_i64.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_new_i64 : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_new_i64"

  (** Stub symbol ping for ocaml_serde_node_new_u64.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_new_u64 : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_new_u64"

  (** Stub symbol ping for ocaml_serde_node_new_i128.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_new_i128 : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_new_i128"

  (** Stub symbol ping for ocaml_serde_node_new_u128.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_new_u128 : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_new_u128"

  (** Stub symbol ping for ocaml_serde_node_new_raw_number.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_new_raw_number : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_new_raw_number"

  (** Stub symbol ping for ocaml_serde_node_new_bytes.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_new_bytes : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_new_bytes"

  (** Stub symbol ping for ocaml_serde_node_new_object.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_new_object : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_new_object"

  (** Stub symbol ping for ocaml_serde_node_new_array.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_new_array : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_new_array"

  (** Stub symbol ping for ocaml_serde_node_deep_copy.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_deep_copy : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_deep_copy"

  (** Stub symbol ping for ocaml_serde_node_equals.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_equals : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_equals"

  (** Stub symbol ping for ocaml_serde_node_get_kind.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_get_kind : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_get_kind"

  (** Stub symbol ping for ocaml_serde_node_get_num_kind.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_get_num_kind : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_get_num_kind"

  (** Stub symbol ping for ocaml_serde_node_get_bool.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_get_bool : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_get_bool"

  (** Stub symbol ping for ocaml_serde_node_get_float.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_get_float : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_get_float"

  (** Stub symbol ping for ocaml_serde_node_get_i64.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_get_i64 : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_get_i64"

  (** Stub symbol ping for ocaml_serde_node_get_u64.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_get_u64 : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_get_u64"

  (** Stub symbol ping for ocaml_serde_node_get_i128.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_get_i128 : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_get_i128"

  (** Stub symbol ping for ocaml_serde_node_get_u128.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_get_u128 : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_get_u128"

  (** Stub symbol ping for ocaml_serde_node_get_raw_number.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_get_raw_number : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_get_raw_number"

  (** Stub symbol ping for ocaml_serde_node_get_bytes.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_get_bytes : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_get_bytes"

  (** Stub symbol ping for ocaml_serde_node_get_location.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_get_location : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_get_location"

  (** Stub symbol ping for ocaml_serde_node_as_object.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_as_object : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_as_object"

  (** Stub symbol ping for ocaml_serde_node_as_array.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_as_array : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_as_array"

  (** Stub symbol ping for ocaml_serde_node_take_ptr.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_take_ptr : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_take_ptr"

  (** Stub symbol ping for ocaml_serde_node_borrow_ptr.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_borrow_ptr : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_borrow_ptr"

  (** Stub symbol ping for ocaml_serde_node_into_ptr.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_into_ptr : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_into_ptr"

  (** Stub symbol ping for ocaml_serde_node_as_ptr.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_node_as_ptr : unit -> int = "cdd_ocaml_stub_ocaml_serde_node_as_ptr"

  (** Stub symbol ping for ocaml_serde_obj_close.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_obj_close : unit -> int = "cdd_ocaml_stub_ocaml_serde_obj_close"

  (** Stub symbol ping for ocaml_serde_obj_to_node.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_obj_to_node : unit -> int = "cdd_ocaml_stub_ocaml_serde_obj_to_node"

  (** Stub symbol ping for ocaml_serde_obj_count.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_obj_count : unit -> int = "cdd_ocaml_stub_ocaml_serde_obj_count"

  (** Stub symbol ping for ocaml_serde_obj_entry_at.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_obj_entry_at : unit -> int = "cdd_ocaml_stub_ocaml_serde_obj_entry_at"

  (** Stub symbol ping for ocaml_serde_obj_has.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_obj_has : unit -> int = "cdd_ocaml_stub_ocaml_serde_obj_has"

  (** Stub symbol ping for ocaml_serde_obj_get.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_obj_get : unit -> int = "cdd_ocaml_stub_ocaml_serde_obj_get"

  (** Stub symbol ping for ocaml_serde_obj_set.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_obj_set : unit -> int = "cdd_ocaml_stub_ocaml_serde_obj_set"

  (** Stub symbol ping for ocaml_serde_obj_remove.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_obj_remove : unit -> int = "cdd_ocaml_stub_ocaml_serde_obj_remove"

  (** Stub symbol ping for ocaml_serde_obj_clear.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_obj_clear : unit -> int = "cdd_ocaml_stub_ocaml_serde_obj_clear"

  (** Stub symbol ping for ocaml_serde_arr_close.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_arr_close : unit -> int = "cdd_ocaml_stub_ocaml_serde_arr_close"

  (** Stub symbol ping for ocaml_serde_arr_to_node.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_arr_to_node : unit -> int = "cdd_ocaml_stub_ocaml_serde_arr_to_node"

  (** Stub symbol ping for ocaml_serde_arr_count.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_arr_count : unit -> int = "cdd_ocaml_stub_ocaml_serde_arr_count"

  (** Stub symbol ping for ocaml_serde_arr_get.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_arr_get : unit -> int = "cdd_ocaml_stub_ocaml_serde_arr_get"

  (** Stub symbol ping for ocaml_serde_arr_append.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_arr_append : unit -> int = "cdd_ocaml_stub_ocaml_serde_arr_append"

  (** Stub symbol ping for ocaml_serde_arr_insert.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_arr_insert : unit -> int = "cdd_ocaml_stub_ocaml_serde_arr_insert"

  (** Stub symbol ping for ocaml_serde_arr_replace.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_arr_replace : unit -> int = "cdd_ocaml_stub_ocaml_serde_arr_replace"

  (** Stub symbol ping for ocaml_serde_arr_remove.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_arr_remove : unit -> int = "cdd_ocaml_stub_ocaml_serde_arr_remove"

  (** Stub symbol ping for ocaml_serde_arr_clear.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_arr_clear : unit -> int = "cdd_ocaml_stub_ocaml_serde_arr_clear"

  (** Stub symbol ping for ocaml_serde_json_parse_slice.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_json_parse_slice : unit -> int = "cdd_ocaml_stub_ocaml_serde_json_parse_slice"

  (** Stub symbol ping for ocaml_serde_json_parse_bigstring.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_json_parse_bigstring : unit -> int = "cdd_ocaml_stub_ocaml_serde_json_parse_bigstring"

  (** Stub symbol ping for ocaml_serde_json_parse_file.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_json_parse_file : unit -> int = "cdd_ocaml_stub_ocaml_serde_json_parse_file"

  (** Stub symbol ping for ocaml_serde_json_serialize.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_json_serialize : unit -> int = "cdd_ocaml_stub_ocaml_serde_json_serialize"

  (** Stub symbol ping for ocaml_serde_json_serialize_bigstring.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_json_serialize_bigstring : unit -> int = "cdd_ocaml_stub_ocaml_serde_json_serialize_bigstring"

  (** Stub symbol ping for ocaml_serde_json_write_file.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_json_write_file : unit -> int = "cdd_ocaml_stub_ocaml_serde_json_write_file"

  (** Stub symbol ping for ocaml_serde_pointer_escape.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_pointer_escape : unit -> int = "cdd_ocaml_stub_ocaml_serde_pointer_escape"

  (** Stub symbol ping for ocaml_serde_pointer_unescape.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_pointer_unescape : unit -> int = "cdd_ocaml_stub_ocaml_serde_pointer_unescape"

  (** Stub symbol ping for ocaml_serde_pointer_get.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_pointer_get : unit -> int = "cdd_ocaml_stub_ocaml_serde_pointer_get"

  (** Stub symbol ping for ocaml_serde_pointer_set.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_pointer_set : unit -> int = "cdd_ocaml_stub_ocaml_serde_pointer_set"

  (** Stub symbol ping for ocaml_serde_pointer_remove.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_pointer_remove : unit -> int = "cdd_ocaml_stub_ocaml_serde_pointer_remove"

  (** Stub symbol ping for ocaml_serde_jsonpath_query.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_jsonpath_query : unit -> int = "cdd_ocaml_stub_ocaml_serde_jsonpath_query"

  (** Stub symbol ping for ocaml_serde_merge_patch.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_merge_patch : unit -> int = "cdd_ocaml_stub_ocaml_serde_merge_patch"

  (** Stub symbol ping for ocaml_serde_diff_json_patch.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_diff_json_patch : unit -> int = "cdd_ocaml_stub_ocaml_serde_diff_json_patch"

  (** Stub symbol ping for ocaml_serde_apply_json_patch.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_apply_json_patch : unit -> int = "cdd_ocaml_stub_ocaml_serde_apply_json_patch"

  (** Stub symbol ping for ocaml_serde_schema_validate.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_schema_validate : unit -> int = "cdd_ocaml_stub_ocaml_serde_schema_validate"

  (** Stub symbol ping for ocaml_serde_ndjson_parse_line.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_ndjson_parse_line : unit -> int = "cdd_ocaml_stub_ocaml_serde_ndjson_parse_line"

  (** Stub symbol ping for ocaml_serde_ndjson_parse_all.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_ndjson_parse_all : unit -> int = "cdd_ocaml_stub_ocaml_serde_ndjson_parse_all"

  (** Stub symbol ping for ocaml_serde_ndjson_serialize.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_ndjson_serialize : unit -> int = "cdd_ocaml_stub_ocaml_serde_ndjson_serialize"

  (** Stub symbol ping for ocaml_serde_push_new.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_push_new : unit -> int = "cdd_ocaml_stub_ocaml_serde_push_new"

  (** Stub symbol ping for ocaml_serde_push_close.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_push_close : unit -> int = "cdd_ocaml_stub_ocaml_serde_push_close"

  (** Stub symbol ping for ocaml_serde_push_feed.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_push_feed : unit -> int = "cdd_ocaml_stub_ocaml_serde_push_feed"

  (** Stub symbol ping for ocaml_serde_push_status.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_push_status : unit -> int = "cdd_ocaml_stub_ocaml_serde_push_status"

  (** Stub symbol ping for ocaml_serde_push_finish.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_push_finish : unit -> int = "cdd_ocaml_stub_ocaml_serde_push_finish"

  (** Stub symbol ping for ocaml_serde_case_parse.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_case_parse : unit -> int = "cdd_ocaml_stub_ocaml_serde_case_parse"

  (** Stub symbol ping for ocaml_serde_case_to_string.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_case_to_string : unit -> int = "cdd_ocaml_stub_ocaml_serde_case_to_string"

  (** Stub symbol ping for ocaml_serde_case_transform.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_case_transform : unit -> int = "cdd_ocaml_stub_ocaml_serde_case_transform"

  (** Stub symbol ping for ocaml_serde_str_replace.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_str_replace : unit -> int = "cdd_ocaml_stub_ocaml_serde_str_replace"

  (** Stub symbol ping for ocaml_serde_enum_meta_new.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_enum_meta_new : unit -> int = "cdd_ocaml_stub_ocaml_serde_enum_meta_new"

  (** Stub symbol ping for ocaml_serde_enum_meta_close.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_enum_meta_close : unit -> int = "cdd_ocaml_stub_ocaml_serde_enum_meta_close"

  (** Stub symbol ping for ocaml_serde_enum_meta_add_variant.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_enum_meta_add_variant : unit -> int = "cdd_ocaml_stub_ocaml_serde_enum_meta_add_variant"

  (** Stub symbol ping for ocaml_serde_enum_meta_add_alias.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_enum_meta_add_alias : unit -> int = "cdd_ocaml_stub_ocaml_serde_enum_meta_add_alias"

  (** Stub symbol ping for ocaml_serde_enum_meta_seal.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_enum_meta_seal : unit -> int = "cdd_ocaml_stub_ocaml_serde_enum_meta_seal"

  (** Stub symbol ping for ocaml_serde_enum_meta_from_c.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_enum_meta_from_c : unit -> int = "cdd_ocaml_stub_ocaml_serde_enum_meta_from_c"

  (** Stub symbol ping for ocaml_serde_enum_to_wire.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_enum_to_wire : unit -> int = "cdd_ocaml_stub_ocaml_serde_enum_to_wire"

  (** Stub symbol ping for ocaml_serde_enum_of_wire.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_enum_of_wire : unit -> int = "cdd_ocaml_stub_ocaml_serde_enum_of_wire"

  (** Stub symbol ping for ocaml_serde_enum_variant_info.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_enum_variant_info : unit -> int = "cdd_ocaml_stub_ocaml_serde_enum_variant_info"

  (** Stub symbol ping for ocaml_serde_type_meta_new.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_type_meta_new : unit -> int = "cdd_ocaml_stub_ocaml_serde_type_meta_new"

  (** Stub symbol ping for ocaml_serde_type_meta_close.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_type_meta_close : unit -> int = "cdd_ocaml_stub_ocaml_serde_type_meta_close"

  (** Stub symbol ping for ocaml_serde_type_meta_add_field.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_type_meta_add_field : unit -> int = "cdd_ocaml_stub_ocaml_serde_type_meta_add_field"

  (** Stub symbol ping for ocaml_serde_type_meta_add_alias.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_type_meta_add_alias : unit -> int = "cdd_ocaml_stub_ocaml_serde_type_meta_add_alias"

  (** Stub symbol ping for ocaml_serde_type_meta_seal.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_type_meta_seal : unit -> int = "cdd_ocaml_stub_ocaml_serde_type_meta_seal"

  (** Stub symbol ping for ocaml_serde_type_meta_from_c.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_type_meta_from_c : unit -> int = "cdd_ocaml_stub_ocaml_serde_type_meta_from_c"

  (** Stub symbol ping for ocaml_serde_type_meta_info.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_type_meta_info : unit -> int = "cdd_ocaml_stub_ocaml_serde_type_meta_info"

  (** Stub symbol ping for ocaml_serde_type_meta_json_schema.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_type_meta_json_schema : unit -> int = "cdd_ocaml_stub_ocaml_serde_type_meta_json_schema"

  (** Stub symbol ping for ocaml_serde_c_inst_new.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_new : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_new"

  (** Stub symbol ping for ocaml_serde_c_inst_close.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_close : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_close"

  (** Stub symbol ping for ocaml_serde_c_inst_from_ptr.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_from_ptr : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_from_ptr"

  (** Stub symbol ping for ocaml_serde_c_inst_as_ptr.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_as_ptr : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_as_ptr"

  (** Stub symbol ping for ocaml_serde_c_inst_deepcopy.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_deepcopy : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_deepcopy"

  (** Stub symbol ping for ocaml_serde_c_inst_equals.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_equals : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_equals"

  (** Stub symbol ping for ocaml_serde_c_inst_validate.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_validate : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_validate"

  (** Stub symbol ping for ocaml_serde_c_inst_get_i64.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_get_i64 : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_get_i64"

  (** Stub symbol ping for ocaml_serde_c_inst_set_i64.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_set_i64 : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_set_i64"

  (** Stub symbol ping for ocaml_serde_c_inst_get_bool.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_get_bool : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_get_bool"

  (** Stub symbol ping for ocaml_serde_c_inst_set_bool.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_set_bool : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_set_bool"

  (** Stub symbol ping for ocaml_serde_c_inst_get_double.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_get_double : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_get_double"

  (** Stub symbol ping for ocaml_serde_c_inst_set_double.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_set_double : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_set_double"

  (** Stub symbol ping for ocaml_serde_c_inst_get_string.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_get_string : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_get_string"

  (** Stub symbol ping for ocaml_serde_c_inst_set_string.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_set_string : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_set_string"

  (** Stub symbol ping for ocaml_serde_c_inst_to_dom.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_to_dom : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_to_dom"

  (** Stub symbol ping for ocaml_serde_c_inst_from_dom.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_from_dom : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_from_dom"

  (** Stub symbol ping for ocaml_serde_c_inst_serialize.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_serialize : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_serialize"

  (** Stub symbol ping for ocaml_serde_c_inst_deserialize.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_deserialize : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_deserialize"

  (** Stub symbol ping for ocaml_serde_c_inst_diff_merge.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_diff_merge : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_diff_merge"

  (** Stub symbol ping for ocaml_serde_c_inst_apply_patch.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_c_inst_apply_patch : unit -> int = "cdd_ocaml_stub_ocaml_serde_c_inst_apply_patch"

  (** Stub symbol ping for ocaml_serde_sql_quote_ident.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_quote_ident : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_quote_ident"

  (** Stub symbol ping for ocaml_serde_sql_placeholder.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_placeholder : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_placeholder"

  (** Stub symbol ping for ocaml_serde_sql_pg_array_encode.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_pg_array_encode : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_pg_array_encode"

  (** Stub symbol ping for ocaml_serde_sql_pg_array_decode.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_pg_array_decode : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_pg_array_decode"

  (** Stub symbol ping for ocaml_serde_sql_emit_create_table.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_emit_create_table : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_emit_create_table"

  (** Stub symbol ping for ocaml_serde_sql_parse_create_table.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_parse_create_table : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_parse_create_table"

  (** Stub symbol ping for ocaml_serde_sql_buf_new.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_buf_new : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_buf_new"

  (** Stub symbol ping for ocaml_serde_sql_buf_close.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_buf_close : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_buf_close"

  (** Stub symbol ping for ocaml_serde_sql_buf_dims.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_buf_dims : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_buf_dims"

  (** Stub symbol ping for ocaml_serde_sql_buf_set_col_name.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_buf_set_col_name : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_buf_set_col_name"

  (** Stub symbol ping for ocaml_serde_sql_buf_get_col_name.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_buf_get_col_name : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_buf_get_col_name"

  (** Stub symbol ping for ocaml_serde_sql_buf_set_scalar.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_buf_set_scalar : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_buf_set_scalar"

  (** Stub symbol ping for ocaml_serde_sql_buf_set_i128.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_buf_set_i128 : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_buf_set_i128"

  (** Stub symbol ping for ocaml_serde_sql_buf_set_decimal.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_buf_set_decimal : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_buf_set_decimal"

  (** Stub symbol ping for ocaml_serde_sql_buf_set_bytes.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_buf_set_bytes : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_buf_set_bytes"

  (** Stub symbol ping for ocaml_serde_sql_buf_get_cell.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_buf_get_cell : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_buf_get_cell"

  (** Stub symbol ping for ocaml_serde_sql_cell_to_literal.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_cell_to_literal : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_cell_to_literal"

  (** Stub symbol ping for ocaml_serde_sql_cell_of_literal.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_cell_of_literal : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_cell_of_literal"

  (** Stub symbol ping for ocaml_serde_sql_buf_to_dom.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_buf_to_dom : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_buf_to_dom"

  (** Stub symbol ping for ocaml_serde_sql_buf_from_dom.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_buf_from_dom : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_buf_from_dom"

  (** Stub symbol ping for ocaml_serde_sql_hydrate_c_inst.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_hydrate_c_inst : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_hydrate_c_inst"

  (** Stub symbol ping for ocaml_serde_sql_dehydrate_c_inst.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_dehydrate_c_inst : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_dehydrate_c_inst"

  (** Stub symbol ping for ocaml_serde_sql_build_dml.
      @param () Unit argument.
      @return Zero status integer. *)
  external stub_ping_ocaml_serde_sql_build_dml : unit -> int = "cdd_ocaml_stub_ocaml_serde_sql_build_dml"
end


(** Converts a generated Ctypes {!Ocaml_serde_error.t} code into {!Ocaml_serde.Error.t}.
    @param err Generated Ctypes error enum variant.
    @return Unified {!Ocaml_serde.Error.t} value. *)
let to_serde_error (err : Ocaml_serde_error.t) : Ocaml_serde.Error.t =
  Ocaml_serde.Error.of_c_code (Ocaml_serde_error.to_int err)

(** Maps a Ctypes FFI [result] into a unified [Ocaml_serde.Error.t] [result].
    @param res Result returned by any [Ocaml_serde_ctypes] FFI function.
    @return Equivalent result carrying {!Ocaml_serde.Error.t} on failure. *)
let lift_result (res : ('a, Ocaml_serde_error.t) result) : ('a, Ocaml_serde.Error.t) result =
  match res with
  | Ok v -> Ok v
  | Error e -> Error (to_serde_error e)
