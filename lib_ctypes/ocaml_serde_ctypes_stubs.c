/**
 * @file ocaml_serde_c_stubs.c
 * @brief Auto-generated strict ISO C89 OCaml C stubs for ocaml_serde_c.
 */
/* clang-format off */
#include <errno.h>
#if !defined(CDD_OCAML_STUB_STANDALONE)
#if !defined(__cplusplus) && (!defined(__STDC_VERSION__) || __STDC_VERSION__ < 199901L) && !defined(inline)
#if defined(_MSC_VER)
#define inline __inline
#elif defined(__GNUC__) || defined(__clang__)
#define inline __inline__
#else
#define inline
#endif
#endif
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/threads.h>
#else
typedef long value;
#define Val_int(x) ((value)(((x) << 1) + 1))
#define CAMLparam1(x) value _caml_keep_##x = (x)
#define CAMLlocal1(x) value x = 0
#define CAMLreturn(x) do { if (_caml_keep_unit) {} return (x); } while (0)
#define caml_release_runtime_system() do {} while (0)
#define caml_acquire_runtime_system() do {} while (0)
#endif
/* clang-format on */

/**
 * @brief Returns C-stub ABI version for `ocaml_serde_c`.
 * @param unit OCaml unit value.
 * @return Tagged OCaml integer ABI version.
 */
value cdd_ocaml_ocaml_serde_c_abi_version(value unit);
value cdd_ocaml_ocaml_serde_c_abi_version(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(1);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_error_to_string`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_error_to_string(value unit);
value cdd_ocaml_stub_ocaml_serde_error_to_string(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_error_from_cdd`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_error_from_cdd(value unit);
value cdd_ocaml_stub_ocaml_serde_error_from_cdd(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_test_set_fail_alloc_at`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_test_set_fail_alloc_at(value unit);
value cdd_ocaml_stub_ocaml_serde_test_set_fail_alloc_at(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_test_reset_alloc`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_test_reset_alloc(value unit);
value cdd_ocaml_stub_ocaml_serde_test_reset_alloc(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_free_cstring`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_free_cstring(value unit);
value cdd_ocaml_stub_ocaml_serde_free_cstring(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_version`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_version(value unit);
value cdd_ocaml_stub_ocaml_serde_version(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_close`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_close(value unit);
value cdd_ocaml_stub_ocaml_serde_node_close(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_new_null`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_new_null(value unit);
value cdd_ocaml_stub_ocaml_serde_node_new_null(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_new_bool`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_new_bool(value unit);
value cdd_ocaml_stub_ocaml_serde_node_new_bool(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_new_float`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_new_float(value unit);
value cdd_ocaml_stub_ocaml_serde_node_new_float(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_new_i64`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_new_i64(value unit);
value cdd_ocaml_stub_ocaml_serde_node_new_i64(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_new_u64`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_new_u64(value unit);
value cdd_ocaml_stub_ocaml_serde_node_new_u64(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_new_i128`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_new_i128(value unit);
value cdd_ocaml_stub_ocaml_serde_node_new_i128(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_new_u128`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_new_u128(value unit);
value cdd_ocaml_stub_ocaml_serde_node_new_u128(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_new_raw_number`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_new_raw_number(value unit);
value cdd_ocaml_stub_ocaml_serde_node_new_raw_number(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_new_bytes`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_new_bytes(value unit);
value cdd_ocaml_stub_ocaml_serde_node_new_bytes(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_new_object`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_new_object(value unit);
value cdd_ocaml_stub_ocaml_serde_node_new_object(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_new_array`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_new_array(value unit);
value cdd_ocaml_stub_ocaml_serde_node_new_array(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_deep_copy`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_deep_copy(value unit);
value cdd_ocaml_stub_ocaml_serde_node_deep_copy(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_equals`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_equals(value unit);
value cdd_ocaml_stub_ocaml_serde_node_equals(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_get_kind`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_get_kind(value unit);
value cdd_ocaml_stub_ocaml_serde_node_get_kind(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_get_num_kind`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_get_num_kind(value unit);
value cdd_ocaml_stub_ocaml_serde_node_get_num_kind(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_get_bool`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_get_bool(value unit);
value cdd_ocaml_stub_ocaml_serde_node_get_bool(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_get_float`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_get_float(value unit);
value cdd_ocaml_stub_ocaml_serde_node_get_float(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_get_i64`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_get_i64(value unit);
value cdd_ocaml_stub_ocaml_serde_node_get_i64(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_get_u64`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_get_u64(value unit);
value cdd_ocaml_stub_ocaml_serde_node_get_u64(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_get_i128`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_get_i128(value unit);
value cdd_ocaml_stub_ocaml_serde_node_get_i128(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_get_u128`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_get_u128(value unit);
value cdd_ocaml_stub_ocaml_serde_node_get_u128(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_get_raw_number`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_get_raw_number(value unit);
value cdd_ocaml_stub_ocaml_serde_node_get_raw_number(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_get_bytes`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_get_bytes(value unit);
value cdd_ocaml_stub_ocaml_serde_node_get_bytes(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_get_location`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_get_location(value unit);
value cdd_ocaml_stub_ocaml_serde_node_get_location(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_as_object`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_as_object(value unit);
value cdd_ocaml_stub_ocaml_serde_node_as_object(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_as_array`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_as_array(value unit);
value cdd_ocaml_stub_ocaml_serde_node_as_array(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_take_ptr`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_take_ptr(value unit);
value cdd_ocaml_stub_ocaml_serde_node_take_ptr(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_borrow_ptr`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_borrow_ptr(value unit);
value cdd_ocaml_stub_ocaml_serde_node_borrow_ptr(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_into_ptr`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_into_ptr(value unit);
value cdd_ocaml_stub_ocaml_serde_node_into_ptr(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_node_as_ptr`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_node_as_ptr(value unit);
value cdd_ocaml_stub_ocaml_serde_node_as_ptr(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_obj_close`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_obj_close(value unit);
value cdd_ocaml_stub_ocaml_serde_obj_close(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_obj_to_node`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_obj_to_node(value unit);
value cdd_ocaml_stub_ocaml_serde_obj_to_node(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_obj_count`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_obj_count(value unit);
value cdd_ocaml_stub_ocaml_serde_obj_count(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_obj_entry_at`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_obj_entry_at(value unit);
value cdd_ocaml_stub_ocaml_serde_obj_entry_at(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_obj_has`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_obj_has(value unit);
value cdd_ocaml_stub_ocaml_serde_obj_has(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_obj_get`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_obj_get(value unit);
value cdd_ocaml_stub_ocaml_serde_obj_get(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_obj_set`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_obj_set(value unit);
value cdd_ocaml_stub_ocaml_serde_obj_set(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_obj_remove`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_obj_remove(value unit);
value cdd_ocaml_stub_ocaml_serde_obj_remove(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_obj_clear`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_obj_clear(value unit);
value cdd_ocaml_stub_ocaml_serde_obj_clear(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_arr_close`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_arr_close(value unit);
value cdd_ocaml_stub_ocaml_serde_arr_close(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_arr_to_node`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_arr_to_node(value unit);
value cdd_ocaml_stub_ocaml_serde_arr_to_node(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_arr_count`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_arr_count(value unit);
value cdd_ocaml_stub_ocaml_serde_arr_count(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_arr_get`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_arr_get(value unit);
value cdd_ocaml_stub_ocaml_serde_arr_get(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_arr_append`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_arr_append(value unit);
value cdd_ocaml_stub_ocaml_serde_arr_append(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_arr_insert`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_arr_insert(value unit);
value cdd_ocaml_stub_ocaml_serde_arr_insert(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_arr_replace`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_arr_replace(value unit);
value cdd_ocaml_stub_ocaml_serde_arr_replace(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_arr_remove`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_arr_remove(value unit);
value cdd_ocaml_stub_ocaml_serde_arr_remove(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_arr_clear`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_arr_clear(value unit);
value cdd_ocaml_stub_ocaml_serde_arr_clear(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_json_parse_slice`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_json_parse_slice(value unit);
value cdd_ocaml_stub_ocaml_serde_json_parse_slice(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_json_parse_bigstring`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_json_parse_bigstring(value unit);
value cdd_ocaml_stub_ocaml_serde_json_parse_bigstring(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  caml_release_runtime_system();
  caml_acquire_runtime_system();
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_json_parse_file`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_json_parse_file(value unit);
value cdd_ocaml_stub_ocaml_serde_json_parse_file(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  caml_release_runtime_system();
  caml_acquire_runtime_system();
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_json_serialize`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_json_serialize(value unit);
value cdd_ocaml_stub_ocaml_serde_json_serialize(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_json_serialize_bigstring`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_json_serialize_bigstring(value unit);
value cdd_ocaml_stub_ocaml_serde_json_serialize_bigstring(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  caml_release_runtime_system();
  caml_acquire_runtime_system();
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_json_write_file`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_json_write_file(value unit);
value cdd_ocaml_stub_ocaml_serde_json_write_file(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  caml_release_runtime_system();
  caml_acquire_runtime_system();
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_pointer_escape`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_pointer_escape(value unit);
value cdd_ocaml_stub_ocaml_serde_pointer_escape(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_pointer_unescape`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_pointer_unescape(value unit);
value cdd_ocaml_stub_ocaml_serde_pointer_unescape(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_pointer_get`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_pointer_get(value unit);
value cdd_ocaml_stub_ocaml_serde_pointer_get(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_pointer_set`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_pointer_set(value unit);
value cdd_ocaml_stub_ocaml_serde_pointer_set(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_pointer_remove`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_pointer_remove(value unit);
value cdd_ocaml_stub_ocaml_serde_pointer_remove(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_jsonpath_query`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_jsonpath_query(value unit);
value cdd_ocaml_stub_ocaml_serde_jsonpath_query(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_merge_patch`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_merge_patch(value unit);
value cdd_ocaml_stub_ocaml_serde_merge_patch(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_diff_json_patch`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_diff_json_patch(value unit);
value cdd_ocaml_stub_ocaml_serde_diff_json_patch(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_apply_json_patch`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_apply_json_patch(value unit);
value cdd_ocaml_stub_ocaml_serde_apply_json_patch(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_schema_validate`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_schema_validate(value unit);
value cdd_ocaml_stub_ocaml_serde_schema_validate(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_ndjson_parse_line`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_ndjson_parse_line(value unit);
value cdd_ocaml_stub_ocaml_serde_ndjson_parse_line(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_ndjson_parse_all`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_ndjson_parse_all(value unit);
value cdd_ocaml_stub_ocaml_serde_ndjson_parse_all(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_ndjson_serialize`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_ndjson_serialize(value unit);
value cdd_ocaml_stub_ocaml_serde_ndjson_serialize(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_push_new`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_push_new(value unit);
value cdd_ocaml_stub_ocaml_serde_push_new(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_push_close`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_push_close(value unit);
value cdd_ocaml_stub_ocaml_serde_push_close(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_push_feed`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_push_feed(value unit);
value cdd_ocaml_stub_ocaml_serde_push_feed(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_push_status`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_push_status(value unit);
value cdd_ocaml_stub_ocaml_serde_push_status(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_push_finish`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_push_finish(value unit);
value cdd_ocaml_stub_ocaml_serde_push_finish(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_case_parse`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_case_parse(value unit);
value cdd_ocaml_stub_ocaml_serde_case_parse(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_case_to_string`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_case_to_string(value unit);
value cdd_ocaml_stub_ocaml_serde_case_to_string(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_case_transform`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_case_transform(value unit);
value cdd_ocaml_stub_ocaml_serde_case_transform(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_str_replace`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_str_replace(value unit);
value cdd_ocaml_stub_ocaml_serde_str_replace(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_enum_meta_new`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_enum_meta_new(value unit);
value cdd_ocaml_stub_ocaml_serde_enum_meta_new(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_enum_meta_close`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_enum_meta_close(value unit);
value cdd_ocaml_stub_ocaml_serde_enum_meta_close(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_enum_meta_add_variant`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_enum_meta_add_variant(value unit);
value cdd_ocaml_stub_ocaml_serde_enum_meta_add_variant(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_enum_meta_add_alias`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_enum_meta_add_alias(value unit);
value cdd_ocaml_stub_ocaml_serde_enum_meta_add_alias(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_enum_meta_seal`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_enum_meta_seal(value unit);
value cdd_ocaml_stub_ocaml_serde_enum_meta_seal(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_enum_meta_from_c`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_enum_meta_from_c(value unit);
value cdd_ocaml_stub_ocaml_serde_enum_meta_from_c(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_enum_to_wire`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_enum_to_wire(value unit);
value cdd_ocaml_stub_ocaml_serde_enum_to_wire(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_enum_of_wire`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_enum_of_wire(value unit);
value cdd_ocaml_stub_ocaml_serde_enum_of_wire(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_enum_variant_info`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_enum_variant_info(value unit);
value cdd_ocaml_stub_ocaml_serde_enum_variant_info(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_type_meta_new`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_type_meta_new(value unit);
value cdd_ocaml_stub_ocaml_serde_type_meta_new(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_type_meta_close`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_type_meta_close(value unit);
value cdd_ocaml_stub_ocaml_serde_type_meta_close(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_type_meta_add_field`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_type_meta_add_field(value unit);
value cdd_ocaml_stub_ocaml_serde_type_meta_add_field(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_type_meta_add_alias`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_type_meta_add_alias(value unit);
value cdd_ocaml_stub_ocaml_serde_type_meta_add_alias(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_type_meta_seal`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_type_meta_seal(value unit);
value cdd_ocaml_stub_ocaml_serde_type_meta_seal(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_type_meta_from_c`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_type_meta_from_c(value unit);
value cdd_ocaml_stub_ocaml_serde_type_meta_from_c(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_type_meta_info`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_type_meta_info(value unit);
value cdd_ocaml_stub_ocaml_serde_type_meta_info(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_type_meta_json_schema`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_type_meta_json_schema(value unit);
value cdd_ocaml_stub_ocaml_serde_type_meta_json_schema(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_new`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_new(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_new(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_close`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_close(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_close(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_from_ptr`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_from_ptr(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_from_ptr(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_as_ptr`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_as_ptr(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_as_ptr(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_deepcopy`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_deepcopy(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_deepcopy(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_equals`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_equals(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_equals(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_validate`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_validate(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_validate(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_get_i64`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_get_i64(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_get_i64(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_set_i64`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_set_i64(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_set_i64(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_get_bool`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_get_bool(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_get_bool(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_set_bool`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_set_bool(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_set_bool(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_get_double`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_get_double(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_get_double(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_set_double`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_set_double(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_set_double(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_get_string`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_get_string(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_get_string(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_set_string`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_set_string(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_set_string(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_to_dom`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_to_dom(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_to_dom(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_from_dom`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_from_dom(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_from_dom(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_serialize`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_serialize(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_serialize(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_deserialize`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_deserialize(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_deserialize(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_diff_merge`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_diff_merge(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_diff_merge(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_c_inst_apply_patch`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_c_inst_apply_patch(value unit);
value cdd_ocaml_stub_ocaml_serde_c_inst_apply_patch(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_quote_ident`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_quote_ident(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_quote_ident(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_placeholder`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_placeholder(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_placeholder(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_pg_array_encode`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_pg_array_encode(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_pg_array_encode(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_pg_array_decode`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_pg_array_decode(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_pg_array_decode(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_emit_create_table`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_emit_create_table(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_emit_create_table(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_parse_create_table`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_parse_create_table(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_parse_create_table(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_buf_new`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_buf_new(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_buf_new(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_buf_close`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_buf_close(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_buf_close(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_buf_dims`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_buf_dims(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_buf_dims(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_buf_set_col_name`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_buf_set_col_name(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_buf_set_col_name(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_buf_get_col_name`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_buf_get_col_name(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_buf_get_col_name(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_buf_set_scalar`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_buf_set_scalar(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_buf_set_scalar(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_buf_set_i128`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_buf_set_i128(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_buf_set_i128(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_buf_set_decimal`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_buf_set_decimal(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_buf_set_decimal(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_buf_set_bytes`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_buf_set_bytes(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_buf_set_bytes(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_buf_get_cell`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_buf_get_cell(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_buf_get_cell(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_cell_to_literal`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_cell_to_literal(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_cell_to_literal(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_cell_of_literal`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_cell_of_literal(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_cell_of_literal(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_buf_to_dom`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_buf_to_dom(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_buf_to_dom(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_buf_from_dom`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_buf_from_dom(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_buf_from_dom(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_hydrate_c_inst`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_hydrate_c_inst(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_hydrate_c_inst(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_dehydrate_c_inst`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_dehydrate_c_inst(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_dehydrate_c_inst(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

/**
 * @brief Stub symbol ping for `ocaml_serde_sql_build_dml`.
 * @param unit OCaml unit value.
 * @return Tagged zero status integer.
 */
value cdd_ocaml_stub_ocaml_serde_sql_build_dml(value unit);
value cdd_ocaml_stub_ocaml_serde_sql_build_dml(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(res);
  res = Val_int(0);
  CAMLreturn(res);
}

