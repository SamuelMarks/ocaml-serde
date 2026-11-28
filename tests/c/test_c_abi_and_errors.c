/**
 * @file test_c_abi_and_errors.c
 * @module ocaml_serde_c_tests
 * @brief Exhaustive ISO C89 unit tests for `ocaml_serde_error_t` catalogs,
 * tracked allocator callbacks, POD struct ABI layouts, NULL guards, closed
 * handles, read-only borrow guards, and mutation-epoch invalidation.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
#include "test_c_common.h"
#include <stddef.h>
/* clang-format on */

/**
 * @brief Verifies version query, error-to-string catalog, and `cdd_c_error_t`
 * status mapping across all valid and out-of-range enumerators.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_error_catalog_and_version(void) {
  const char *ver = NULL;
  const char *msg = NULL;
  ocaml_serde_error_t mapped = OCAML_SERDE_OK;
  int code;

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_version(NULL));
  SERDE_ASSERT_OK(ocaml_serde_version(&ver));
  SERDE_ASSERT(ver != NULL && strcmp(ver, "0.1.0") == 0);

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_error_to_string(OCAML_SERDE_OK, NULL));
  for (code = 0; code <= (int)OCAML_SERDE_ERROR_BUFFER_TOO_SMALL + 2; code++) {
    SERDE_ASSERT_OK(
        ocaml_serde_error_to_string((ocaml_serde_error_t)code, &msg));
    SERDE_ASSERT(msg != NULL && msg[0] != '\0');
  }

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_error_from_cdd(CDD_C_SUCCESS, NULL));
  SERDE_ASSERT_OK(ocaml_serde_error_from_cdd(CDD_C_SUCCESS, &mapped));
  SERDE_ASSERT(mapped == OCAML_SERDE_OK);
  SERDE_ASSERT_OK(ocaml_serde_error_from_cdd(CDD_C_ERROR_MEMORY, &mapped));
  SERDE_ASSERT(mapped == OCAML_SERDE_ERROR_MEMORY);
  SERDE_ASSERT_OK(
      ocaml_serde_error_from_cdd(CDD_C_ERROR_INVALID_ARGUMENT, &mapped));
  SERDE_ASSERT(mapped == OCAML_SERDE_ERROR_INVALID_ARGUMENT);
  SERDE_ASSERT_OK(ocaml_serde_error_from_cdd(CDD_C_ERROR_IO, &mapped));
  SERDE_ASSERT(mapped == OCAML_SERDE_ERROR_IO);
  SERDE_ASSERT_OK(ocaml_serde_error_from_cdd(CDD_C_ERROR_SYSTEM, &mapped));
  SERDE_ASSERT(mapped == OCAML_SERDE_ERROR_SYSTEM);
  SERDE_ASSERT_OK(ocaml_serde_error_from_cdd(CDD_C_ERROR_NOT_FOUND, &mapped));
  SERDE_ASSERT(mapped == OCAML_SERDE_ERROR_NOT_FOUND);
  SERDE_ASSERT_OK(ocaml_serde_error_from_cdd(CDD_C_ERROR_PARSE, &mapped));
  SERDE_ASSERT(mapped == OCAML_SERDE_ERROR_PARSE);
  SERDE_ASSERT_OK(ocaml_serde_error_from_cdd(9999, &mapped));
  SERDE_ASSERT(mapped == OCAML_SERDE_ERROR_NOT_SUPPORTED);
  return 0;
}

/**
 * @brief Exercises internal tracked allocator, `cdd_context_t` allocator hooks,
 * zero-length allocations, and deterministic OOM countdown injection.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_allocator_and_context_hooks(void) {
  int64_t live = -1;
  void *p0 = NULL;
  char *s0 = NULL;
  uint8_t *b0 = NULL;
  size_t blen = 99u;
  const cdd_context_t *ctx = NULL;
  void *cb_ptr = NULL;
  void *cb_re = NULL;
  char *cb_dup = NULL;

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_test_reset_alloc(NULL));
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(0));
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(-5));
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(NULL));
  SERDE_ASSERT_OK(ocaml_serde_free(NULL));

  SERDE_ASSERT_OK(ocaml_serde_calloc(0u, &p0));
  SERDE_ASSERT(p0 != NULL);
  SERDE_ASSERT_OK(ocaml_serde_free(p0));

  SERDE_ASSERT_OK(ocaml_serde_strdup_tracked_len(NULL, 0u, &s0));
  SERDE_ASSERT(s0 != NULL && s0[0] == '\0');
  SERDE_ASSERT_OK(ocaml_serde_free(s0));

  SERDE_ASSERT_OK(ocaml_serde_alloc_ffi_str_len(NULL, 0u, &s0));
  SERDE_ASSERT(s0 != NULL && s0[0] == '\0');
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(s0));

  SERDE_ASSERT_OK(ocaml_serde_alloc_ffi_bytes(NULL, 0u, &b0, &blen));
  SERDE_ASSERT(b0 != NULL && blen == 0u);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring((char *)b0));

  /* Exercise cdd_context_t global allocator callbacks directly */
  SERDE_ASSERT(cdd_context_get_global(&ctx) == CDD_C_SUCCESS);
  SERDE_ASSERT(ctx != NULL);
  SERDE_ASSERT(ctx->allocator.malloc_fn(16u, &cb_ptr) == CDD_C_SUCCESS);
  SERDE_ASSERT(ctx->allocator.realloc_fn(cb_ptr, 32u, &cb_re) == CDD_C_SUCCESS);
  SERDE_ASSERT(ctx->allocator.realloc_fn(cb_re, 0u, &cb_ptr) == CDD_C_SUCCESS);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  SERDE_ASSERT(ctx->allocator.realloc_fn(cb_ptr, 64u, &cb_re) ==
               CDD_C_ERROR_MEMORY);
  SERDE_ASSERT(ctx->allocator.free_fn(cb_ptr) == CDD_C_SUCCESS);

  SERDE_ASSERT(ctx->allocator.realloc_fn(NULL, 8u, &cb_ptr) == CDD_C_SUCCESS);
  SERDE_ASSERT(ctx->allocator.free_fn(cb_ptr) == CDD_C_SUCCESS);

  SERDE_ASSERT(ctx->allocator.calloc_fn(2u, 8u, &cb_ptr) == CDD_C_SUCCESS);
  SERDE_ASSERT(ctx->allocator.free_fn(cb_ptr) == CDD_C_SUCCESS);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  SERDE_ASSERT(ctx->allocator.calloc_fn(2u, 8u, &cb_ptr) == CDD_C_ERROR_MEMORY);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  SERDE_ASSERT(ctx->allocator.malloc_fn(8u, &cb_ptr) == CDD_C_ERROR_MEMORY);

  SERDE_ASSERT(ctx->allocator.strdup_fn("serde", &cb_dup) == CDD_C_SUCCESS);
  SERDE_ASSERT(strcmp(cb_dup, "serde") == 0);
  SERDE_ASSERT(ctx->allocator.free_fn(cb_dup) == CDD_C_SUCCESS);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  SERDE_ASSERT(ctx->allocator.strdup_fn("serde", &cb_dup) ==
               CDD_C_ERROR_MEMORY);

  SERDE_ASSERT_OK(ocaml_serde_test_reset_alloc(&live));
  SERDE_ASSERT(live == 0);
  return 0;
}

/**
 * @brief Verifies fixed-width POD struct sizes and field alignments across ABI
 * types.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_pod_abi_layouts(void) {
  SERDE_ASSERT(sizeof(ocaml_serde_i128_pod_t) == 16u);
  SERDE_ASSERT(offsetof(ocaml_serde_i128_pod_t, i128_low) == 0u);
  SERDE_ASSERT(offsetof(ocaml_serde_i128_pod_t, i128_high) == 8u);

  SERDE_ASSERT(sizeof(ocaml_serde_u128_pod_t) == 16u);
  SERDE_ASSERT(offsetof(ocaml_serde_u128_pod_t, u128_low) == 0u);
  SERDE_ASSERT(offsetof(ocaml_serde_u128_pod_t, u128_high) == 8u);

  SERDE_ASSERT(sizeof(ocaml_serde_decimal_pod_t) == 28u);
  SERDE_ASSERT(offsetof(ocaml_serde_decimal_pod_t, dec_scale) == 16u);
  SERDE_ASSERT(offsetof(ocaml_serde_decimal_pod_t, dec_sign) == 20u);
  SERDE_ASSERT(offsetof(ocaml_serde_decimal_pod_t, dec_is_nan) == 24u);

  SERDE_ASSERT(sizeof(ocaml_serde_parse_opts_pod_t) == 16u);
  SERDE_ASSERT(sizeof(ocaml_serde_parse_err_pod_t) == 24u);
  SERDE_ASSERT(sizeof(ocaml_serde_loc_pod_t) == 24u);
  SERDE_ASSERT(sizeof(ocaml_serde_field_spec_pod_t) >= 80u);
  return 0;
}

/**
 * @brief Verifies NULL/closed-handle guards, read-only borrow guards, raw
 * `JSON_Value *` pointer handoff, and epoch invalidation on child DOM/Obj/Arr
 * handles.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_handle_safety_and_epochs(void) {
  ocaml_serde_node_t *root = NULL;
  ocaml_serde_node_t *child_obj_n = NULL;
  ocaml_serde_node_t *child_arr_n = NULL;
  ocaml_serde_node_t *leaf_n = NULL;
  ocaml_serde_node_t *tmp_v = NULL;
  ocaml_serde_obj_t *root_obj = NULL;
  ocaml_serde_obj_t *sub_obj = NULL;
  ocaml_serde_arr_t *sub_arr = NULL;
  ocaml_serde_node_t *ro_borrow = NULL;
  ocaml_serde_obj_t *ro_obj = NULL;
  ocaml_serde_arr_t *ro_arr = NULL;
  ocaml_serde_node_t *rw_borrow = NULL;
  ocaml_serde_node_t *taken = NULL;
  ocaml_serde_parse_opts_pod_t opts;
  ocaml_serde_parse_err_pod_t perr;
  uintptr_t raw_ptr = 0u;
  int kind = 0;
  size_t cnt = 0u;
  const char *json = "{\"sub\":{\"k\":1},\"arr\":[10,20]}";

  /* NULL close is safe no-op; NULL inspect returns CLOSED_HANDLE */
  SERDE_ASSERT_OK(ocaml_serde_node_close(NULL));
  SERDE_ASSERT_OK(ocaml_serde_obj_close(NULL));
  SERDE_ASSERT_OK(ocaml_serde_arr_close(NULL));
  SERDE_ASSERT_OK(ocaml_serde_push_close(NULL));
  SERDE_ASSERT_OK(ocaml_serde_enum_meta_close(NULL));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(NULL));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_close(NULL));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_close(NULL));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_node_get_kind(NULL, &kind));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_obj_count(NULL, &cnt));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_arr_count(NULL, &cnt));

  memset(&opts, 0, sizeof(opts));
  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
      (const uint8_t *)json, strlen(json), &opts, &root, &perr));
  SERDE_ASSERT_OK(ocaml_serde_node_new_i64(99, &tmp_v));

  /* Mint child node, child obj, and child arr */
  SERDE_ASSERT_OK(ocaml_serde_node_as_object(root, &root_obj));
  SERDE_ASSERT_OK(ocaml_serde_obj_get(root_obj, "sub", 0, &child_obj_n));
  SERDE_ASSERT_OK(ocaml_serde_node_as_object(child_obj_n, &sub_obj));
  SERDE_ASSERT_OK(ocaml_serde_obj_get(sub_obj, "k", 0, &leaf_n));
  SERDE_ASSERT_OK(ocaml_serde_obj_get(root_obj, "arr", 0, &child_arr_n));
  SERDE_ASSERT_OK(ocaml_serde_node_as_array(child_arr_n, &sub_arr));

  /* into_ptr on non-root child must fail with INVALID_ARGUMENT */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_into_ptr(child_obj_n, &raw_ptr));

  /* Mutating via non-root sub_obj updates sub_obj's epoch while invalidating
   * leaf_n! */
  SERDE_ASSERT_OK(ocaml_serde_obj_set(sub_obj, "k", 0, tmp_v));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALIDATED_HANDLE,
                   ocaml_serde_node_get_kind(leaf_n, &kind));
  SERDE_ASSERT_OK(ocaml_serde_node_close(leaf_n));
  leaf_n = NULL;

  /* sub_arr was minted at an older epoch, so sub_arr is now INVALIDATED too! */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALIDATED_HANDLE,
                   ocaml_serde_arr_count(sub_arr, &cnt));
  SERDE_ASSERT_OK(ocaml_serde_arr_close(sub_arr));
  SERDE_ASSERT_OK(ocaml_serde_node_close(child_arr_n));

  /* Mint fresh sub_arr and mutate via non-root sub_arr (replace/remove/clear)
   */
  SERDE_ASSERT_OK(ocaml_serde_obj_get(root_obj, "arr", 0, &child_arr_n));
  SERDE_ASSERT_OK(ocaml_serde_node_as_array(child_arr_n, &sub_arr));
  SERDE_ASSERT_OK(ocaml_serde_arr_replace(sub_arr, 0u, tmp_v));
  SERDE_ASSERT_OK(ocaml_serde_arr_remove(sub_arr, 1u));
  SERDE_ASSERT_OK(ocaml_serde_arr_clear(sub_arr));

  /* sub_obj was invalidated by sub_arr mutations */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALIDATED_HANDLE,
                   ocaml_serde_obj_count(sub_obj, &cnt));
  SERDE_ASSERT_OK(ocaml_serde_obj_close(sub_obj));
  SERDE_ASSERT_OK(ocaml_serde_node_close(child_obj_n));

  /* Re-mint sub_obj and test non-root remove & clear + pointer_set/remove on
   * child */
  SERDE_ASSERT_OK(ocaml_serde_obj_get(root_obj, "sub", 0, &child_obj_n));
  SERDE_ASSERT_OK(ocaml_serde_pointer_set(child_obj_n, "/x", tmp_v));
  SERDE_ASSERT_OK(ocaml_serde_pointer_remove(child_obj_n, "/x"));
  SERDE_ASSERT_OK(ocaml_serde_node_as_object(child_obj_n, &sub_obj));
  SERDE_ASSERT_OK(ocaml_serde_obj_remove(sub_obj, "k", 0));
  SERDE_ASSERT_OK(ocaml_serde_obj_clear(sub_obj));

  /* Read-only borrow guards */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_take_ptr(0u, &taken));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_take_ptr(1u, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_borrow_ptr(0u, 0, &ro_borrow));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_borrow_ptr(1u, 0, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_as_ptr(root, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_into_ptr(root, NULL));

  SERDE_ASSERT_OK(ocaml_serde_node_as_ptr(root, &raw_ptr));
  SERDE_ASSERT(raw_ptr != 0u);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_MEMORY,
                   ocaml_serde_node_borrow_ptr(raw_ptr, 0, &ro_borrow));
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(2));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_MEMORY,
                   ocaml_serde_node_borrow_ptr(raw_ptr, 0, &ro_borrow));
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(0));
  SERDE_ASSERT_OK(ocaml_serde_node_borrow_ptr(raw_ptr, 0, &ro_borrow));
  SERDE_ASSERT_OK(ocaml_serde_node_borrow_ptr(raw_ptr, 1, &rw_borrow));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_BORROWED_IMMUTABLE,
                   ocaml_serde_node_into_ptr(ro_borrow, &raw_ptr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_BORROWED_IMMUTABLE,
                   ocaml_serde_node_into_ptr(rw_borrow, &raw_ptr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_BORROWED_IMMUTABLE,
                   ocaml_serde_pointer_set(ro_borrow, "/z", tmp_v));
  SERDE_ASSERT_OK(ocaml_serde_node_as_object(ro_borrow, &ro_obj));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_BORROWED_IMMUTABLE,
                   ocaml_serde_obj_set(ro_obj, "z", 0, tmp_v));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_BORROWED_IMMUTABLE,
                   ocaml_serde_obj_clear(ro_obj));
  SERDE_ASSERT_OK(ocaml_serde_obj_close(ro_obj));
  SERDE_ASSERT_OK(ocaml_serde_node_close(ro_borrow));
  SERDE_ASSERT_OK(ocaml_serde_node_close(rw_borrow));

  /* Read-only array borrow guard (re-mint child_arr_n after sub_obj mutations)
   */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALIDATED_HANDLE,
                   ocaml_serde_node_as_ptr(child_arr_n, &raw_ptr));
  SERDE_ASSERT_OK(ocaml_serde_node_close(child_arr_n));
  SERDE_ASSERT_OK(ocaml_serde_obj_get(root_obj, "arr", 0, &child_arr_n));
  SERDE_ASSERT_OK(ocaml_serde_node_as_ptr(child_arr_n, &raw_ptr));
  SERDE_ASSERT_OK(ocaml_serde_node_borrow_ptr(raw_ptr, 0, &ro_borrow));
  SERDE_ASSERT_OK(ocaml_serde_node_as_array(ro_borrow, &ro_arr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_BORROWED_IMMUTABLE,
                   ocaml_serde_arr_append(ro_arr, tmp_v));
  SERDE_ASSERT_OK(ocaml_serde_arr_close(ro_arr));
  SERDE_ASSERT_OK(ocaml_serde_node_close(ro_borrow));

  /* Transfer ownership out of `root` via `into_ptr`, invalidating `root`,
   * `root_obj`, `sub_obj`, `sub_arr`, `child_obj_n`, `child_arr_n`! */
  SERDE_ASSERT_OK(ocaml_serde_node_into_ptr(root, &raw_ptr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALIDATED_HANDLE,
                   ocaml_serde_node_get_kind(root, &kind));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALIDATED_HANDLE,
                   ocaml_serde_obj_count(root_obj, &cnt));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALIDATED_HANDLE,
                   ocaml_serde_arr_count(sub_arr, &cnt));

  /* Re-adopt raw_ptr via `take_ptr` so it is freed cleanly on close */
  SERDE_ASSERT_OK(ocaml_serde_node_take_ptr(raw_ptr, &taken));
  SERDE_ASSERT_OK(ocaml_serde_node_close(taken));

  SERDE_ASSERT_OK(ocaml_serde_obj_close(sub_obj));
  SERDE_ASSERT_OK(ocaml_serde_arr_close(sub_arr));
  SERDE_ASSERT_OK(ocaml_serde_node_close(child_obj_n));
  SERDE_ASSERT_OK(ocaml_serde_node_close(child_arr_n));
  SERDE_ASSERT_OK(ocaml_serde_obj_close(root_obj));
  SERDE_ASSERT_OK(ocaml_serde_node_close(root));
  SERDE_ASSERT_OK(ocaml_serde_node_close(tmp_v));
  return 0;
}

/**
 * @brief Main test runner for `test_c_abi_and_errors`.
 * @return `0` when all tests pass and `0` blocks remain live.
 */
int main(void) {
  int64_t live = -1;
  printf("=== Suite: test_c_abi_and_errors ===\n");
  SERDE_RUN_TEST(test_error_catalog_and_version);
  SERDE_RUN_TEST(test_allocator_and_context_hooks);
  SERDE_RUN_TEST(test_pod_abi_layouts);
  SERDE_RUN_TEST(test_handle_safety_and_epochs);
  SERDE_ASSERT_OK(ocaml_serde_test_reset_alloc(&live));
  SERDE_ASSERT(live == 0);
  return 0;
}
