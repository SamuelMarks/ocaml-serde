/**
 * @file test_c_dom_parse_patch_schema.c
 * @module ocaml_serde_c_tests
 * @brief Exhaustive ISO C89 unit tests for JSON DOM values/objects/arrays,
 * 64/128-bit & raw numeric subtypes, JSONC/JCS parsing & serialization,
 * Bigstring & file I/O, RFC 6901 Pointer, RFC 9535 JSONPath, RFC 7396/6902
 * Patch, Draft 2020-12 Schema validation, NDJSON, and Push Parser.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
#include "test_c_common.h"
#include <math.h>
/* clang-format on */

/**
 * @brief Exercises all DOM value constructors, getters, numeric edge cases,
 * embedded-NUL byte strings, deep_copy, equals, and NULL/type-mismatch guards.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_dom_scalars_and_numbers(void) {
  ocaml_serde_node_t *n_null = NULL;
  ocaml_serde_node_t *n_true = NULL;
  ocaml_serde_node_t *n_false = NULL;
  ocaml_serde_node_t *n_flt = NULL;
  ocaml_serde_node_t *n_i64 = NULL;
  ocaml_serde_node_t *n_neg = NULL;
  ocaml_serde_node_t *n_u64 = NULL;
  ocaml_serde_node_t *n_i128 = NULL;
  ocaml_serde_node_t *n_neg128 = NULL;
  ocaml_serde_node_t *n_u128 = NULL;
  ocaml_serde_node_t *n_raw = NULL;
  ocaml_serde_node_t *n_str = NULL;
  ocaml_serde_node_t *n_empty_str = NULL;
  ocaml_serde_node_t *n_copy = NULL;
  ocaml_serde_i128_pod_t i128_in;
  ocaml_serde_i128_pod_t i128_out;
  ocaml_serde_u128_pod_t u128_in;
  ocaml_serde_u128_pod_t u128_out;
  ocaml_serde_loc_pod_t loc;
  double zero = 0.0;
  double nan_v;
  double inf_v;
  double f_out = 0.0;
  int64_t i64_out = 0;
  uint64_t u64_out = 0u;
  int b_out = -1;
  int kind = 0;
  int nkind = -1;
  int eq = 0;
  char *lex = NULL;
  uint8_t *bytes_out = NULL;
  size_t len_out = 0u;
  const uint8_t bin_in[5] = {'a', 0u, 'b', 0u, 'c'};

  memset(&i128_in, 0, sizeof(i128_in));
  memset(&u128_in, 0, sizeof(u128_in));
  nan_v = zero / zero;
  inf_v = 1.0 / zero;

  /* NULL argument guards */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_null(NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_bool(1, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_float(1.0, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_node_new_float(nan_v, &n_flt));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_node_new_float(inf_v, &n_flt));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_node_new_float(-inf_v, &n_flt));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_i64(1, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_u64(1u, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_i128(NULL, &n_i128));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_i128(&i128_in, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_u128(NULL, &n_u128));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_u128(&u128_in, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_raw_number(NULL, &n_raw));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_raw_number("1", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_bytes(NULL, 3u, &n_str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_bytes(bin_in, 5u, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_object(NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_new_array(NULL));

  /* Invalid RFC 8259 raw_number grammar branches */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_node_new_raw_number("", &n_raw));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_node_new_raw_number("-", &n_raw));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_node_new_raw_number("abc", &n_raw));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_node_new_raw_number("01", &n_raw));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_node_new_raw_number("0x", &n_raw));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_node_new_raw_number("1.", &n_raw));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_node_new_raw_number("1.x", &n_raw));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_node_new_raw_number("1.2e", &n_raw));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_node_new_raw_number("1.2ex", &n_raw));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_node_new_raw_number("1.2E+", &n_raw));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_node_new_raw_number("1.2E-9x", &n_raw));

  /* Valid scalar allocations */
  SERDE_ASSERT_OK(ocaml_serde_node_new_null(&n_null));
  SERDE_ASSERT_OK(ocaml_serde_node_new_bool(1, &n_true));
  SERDE_ASSERT_OK(ocaml_serde_node_new_bool(0, &n_false));
  SERDE_ASSERT_OK(ocaml_serde_node_new_float(3.25, &n_flt));
  SERDE_ASSERT_OK(ocaml_serde_node_new_i64(42, &n_i64));
  SERDE_ASSERT_OK(ocaml_serde_node_new_i64(-99, &n_neg));
  SERDE_ASSERT_OK(ocaml_serde_node_new_u64(
      (((uint64_t)0xFFFFFFFFu << 32) | (uint64_t)0xFFFFFFFAu), &n_u64));

  i128_in.i128_low = ((uint64_t)0x11223344u << 32) | (uint64_t)0x55667788u;
  i128_in.i128_high = 12345;
  SERDE_ASSERT_OK(ocaml_serde_node_new_i128(&i128_in, &n_i128));
  i128_in.i128_low = 1u;
  i128_in.i128_high = -1;
  SERDE_ASSERT_OK(ocaml_serde_node_new_i128(&i128_in, &n_neg128));

  u128_in.u128_low = ~(uint64_t)0u;
  u128_in.u128_high = ~(uint64_t)0u;
  SERDE_ASSERT_OK(ocaml_serde_node_new_u128(&u128_in, &n_u128));

  SERDE_ASSERT_OK(ocaml_serde_node_new_raw_number("42", &n_raw));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_raw));
  SERDE_ASSERT_OK(ocaml_serde_node_new_raw_number("-0.25e+2", &n_raw));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_raw));
  SERDE_ASSERT_OK(ocaml_serde_node_new_raw_number("12345.6789E-1", &n_raw));

  SERDE_ASSERT_OK(ocaml_serde_node_new_bytes(bin_in, 5u, &n_str));
  SERDE_ASSERT_OK(ocaml_serde_node_new_bytes(NULL, 0u, &n_empty_str));

  /* Kind & getter checks + NULL/type-mismatch guards */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_get_kind(n_null, NULL));
  SERDE_ASSERT_OK(ocaml_serde_node_get_kind(n_null, &kind));
  SERDE_ASSERT(kind == (int)OCAML_SERDE_JSON_NULL);
  SERDE_ASSERT_OK(ocaml_serde_node_get_kind(n_true, &kind));
  SERDE_ASSERT(kind == (int)OCAML_SERDE_JSON_BOOL);
  SERDE_ASSERT_OK(ocaml_serde_node_get_kind(n_i64, &kind));
  SERDE_ASSERT(kind == (int)OCAML_SERDE_JSON_NUMBER);
  SERDE_ASSERT_OK(ocaml_serde_node_get_kind(n_str, &kind));
  SERDE_ASSERT(kind == (int)OCAML_SERDE_JSON_STRING);
  /* Exercise corrupted/unknown JSON_Value_Type default branch */
  n_null->val->type = (JSON_Value_Type)99;
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_node_get_kind(n_null, &kind));
  n_null->val->type = JSONNull;

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_get_num_kind(n_i64, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_node_get_num_kind(NULL, &nkind));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_node_get_num_kind(n_null, &nkind));
  SERDE_ASSERT_OK(ocaml_serde_node_get_num_kind(n_i64, &nkind));
  SERDE_ASSERT(nkind == (int)OCAML_SERDE_NUM_INT64);

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_get_bool(n_true, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_node_get_bool(NULL, &b_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_node_get_bool(n_null, &b_out));
  SERDE_ASSERT_OK(ocaml_serde_node_get_bool(n_true, &b_out));
  SERDE_ASSERT(b_out == 1);
  SERDE_ASSERT_OK(ocaml_serde_node_get_bool(n_false, &b_out));
  SERDE_ASSERT(b_out == 0);

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_get_float(n_flt, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_node_get_float(NULL, &f_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_node_get_float(n_null, &f_out));
  SERDE_ASSERT_OK(ocaml_serde_node_get_float(n_flt, &f_out));
  SERDE_ASSERT(f_out == 3.25);

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_get_i64(n_i64, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_node_get_i64(NULL, &i64_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_node_get_i64(n_null, &i64_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_node_get_i64(n_u64, &i64_out));
  SERDE_ASSERT_OK(ocaml_serde_node_get_i64(n_i64, &i64_out));
  SERDE_ASSERT(i64_out == 42);

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_get_u64(n_u64, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_node_get_u64(NULL, &u64_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_node_get_u64(n_null, &u64_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_node_get_u64(n_neg, &u64_out));
  SERDE_ASSERT_OK(ocaml_serde_node_get_u64(n_u64, &u64_out));
  SERDE_ASSERT(u64_out ==
               (((uint64_t)0xFFFFFFFFu << 32) | (uint64_t)0xFFFFFFFAu));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_get_i128(n_i128, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_node_get_i128(NULL, &i128_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_node_get_i128(n_null, &i128_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_node_get_i128(n_u128, &i128_out));
  SERDE_ASSERT_OK(ocaml_serde_node_get_i128(n_i128, &i128_out));
  SERDE_ASSERT(i128_out.i128_high == 12345);

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_get_u128(n_u128, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_node_get_u128(NULL, &u128_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_node_get_u128(n_null, &u128_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_node_get_u128(n_neg128, &u128_out));
  SERDE_ASSERT_OK(ocaml_serde_node_get_u128(n_u128, &u128_out));
  SERDE_ASSERT(u128_out.u128_high == ~(uint64_t)0u);

  /* raw_number both with raw_num_str != NULL (parsed) and == NULL (new_i64) */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_get_raw_number(n_raw, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_node_get_raw_number(NULL, &lex));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_node_get_raw_number(n_null, &lex));
  SERDE_ASSERT_OK(ocaml_serde_node_get_raw_number(n_raw, &lex));
  SERDE_ASSERT(lex != NULL && lex[0] != '\0');
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(lex));
  SERDE_ASSERT_OK(ocaml_serde_node_get_raw_number(n_i64, &lex));
  SERDE_ASSERT(strcmp(lex, "42") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(lex));
  /* Also exercise raw_num_str == NULL fallback on new_float (normal + OOM) */
  SERDE_ASSERT_OK(ocaml_serde_node_get_raw_number(n_flt, &lex));
  SERDE_ASSERT(lex != NULL && lex[0] != '\0');
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(lex));
  {
    int32_t fstep;
    for (fstep = 1; fstep <= 4; fstep++) {
      ocaml_serde_error_t frc;
      SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(fstep));
      frc = ocaml_serde_node_get_raw_number(n_flt, &lex);
      SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(0));
      if (frc == OCAML_SERDE_OK) {
        SERDE_ASSERT_OK(ocaml_serde_free_cstring(lex));
        break;
      }
      SERDE_ASSERT(frc == OCAML_SERDE_ERROR_MEMORY);
    }
  }

  /* Binary-safe string get_bytes */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_get_bytes(n_str, NULL, &len_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_get_bytes(n_str, &bytes_out, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_node_get_bytes(NULL, &bytes_out, &len_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_node_get_bytes(n_null, &bytes_out, &len_out));
  SERDE_ASSERT_OK(ocaml_serde_node_get_bytes(n_str, &bytes_out, &len_out));
  SERDE_ASSERT(len_out == 5u && memcmp(bytes_out, bin_in, 5u) == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring((char *)bytes_out));

  /* Location, deep_copy, equals */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_get_location(n_str, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_node_get_location(NULL, &loc));
  SERDE_ASSERT_OK(ocaml_serde_node_get_location(n_str, &loc));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_deep_copy(n_str, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_node_deep_copy(NULL, &n_copy));
  SERDE_ASSERT_OK(ocaml_serde_node_deep_copy(n_str, &n_copy));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_equals(n_str, n_copy, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_node_equals(NULL, n_copy, &eq));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_node_equals(n_str, NULL, &eq));
  SERDE_ASSERT_OK(ocaml_serde_node_equals(n_str, n_copy, &eq));
  SERDE_ASSERT(eq == 1);
  SERDE_ASSERT_OK(ocaml_serde_node_equals(n_str, n_i64, &eq));
  SERDE_ASSERT(eq == 0);

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_as_object(n_str, NULL));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_TYPE_MISMATCH,
      ocaml_serde_node_as_object(n_str, (ocaml_serde_obj_t **)&lex));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_node_as_array(n_str, NULL));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_TYPE_MISMATCH,
      ocaml_serde_node_as_array(n_str, (ocaml_serde_arr_t **)&lex));

  SERDE_ASSERT_OK(ocaml_serde_node_close(n_copy));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_empty_str));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_str));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_raw));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_u128));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_neg128));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_i128));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_u64));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_neg));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_i64));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_flt));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_false));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_true));
  SERDE_ASSERT_OK(ocaml_serde_node_close(n_null));
  return 0;
}

/**
 * @brief Exercises 100% of `ocaml_serde_obj_*` and `ocaml_serde_arr_*`
 * operations including dot-paths, bounds errors, and handle conversions.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_dom_object_and_array(void) {
  ocaml_serde_node_t *obj_n = NULL;
  ocaml_serde_node_t *arr_n = NULL;
  ocaml_serde_node_t *v1 = NULL;
  ocaml_serde_node_t *v2 = NULL;
  ocaml_serde_node_t *got = NULL;
  ocaml_serde_node_t *back = NULL;
  ocaml_serde_obj_t *obj = NULL;
  ocaml_serde_arr_t *arr = NULL;
  char *key = NULL;
  size_t cnt = 0u;
  int has = 0;
  int kind = 0;

  SERDE_ASSERT_OK(ocaml_serde_node_new_object(&obj_n));
  SERDE_ASSERT_OK(ocaml_serde_node_new_array(&arr_n));
  SERDE_ASSERT_OK(ocaml_serde_node_new_i64(10, &v1));
  SERDE_ASSERT_OK(ocaml_serde_node_new_i64(20, &v2));

  SERDE_ASSERT_OK(ocaml_serde_node_get_kind(obj_n, &kind));
  SERDE_ASSERT(kind == (int)OCAML_SERDE_JSON_OBJECT);
  SERDE_ASSERT_OK(ocaml_serde_node_get_kind(arr_n, &kind));
  SERDE_ASSERT(kind == (int)OCAML_SERDE_JSON_ARRAY);

  SERDE_ASSERT_OK(ocaml_serde_node_as_object(obj_n, &obj));
  SERDE_ASSERT_OK(ocaml_serde_node_as_array(arr_n, &arr));

  /* Object operations & guards */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_obj_to_node(obj, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_obj_to_node(NULL, &back));
  SERDE_ASSERT_OK(ocaml_serde_obj_to_node(obj, &back));
  SERDE_ASSERT_OK(ocaml_serde_node_close(back));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_obj_count(obj, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_obj_set(obj, NULL, 0, v1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_obj_set(obj, "a", 0, NULL));
  SERDE_ASSERT_OK(ocaml_serde_obj_set(obj, "a", 0, v1));
  SERDE_ASSERT_OK(ocaml_serde_obj_set(obj, "a", 0, v2));
  SERDE_ASSERT_OK(ocaml_serde_obj_set(obj, "nested.leaf", 1, v1));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_obj_has(obj, NULL, 0, &has));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_obj_has(obj, "a", 0, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_obj_has(NULL, "a", 0, &has));
  SERDE_ASSERT_OK(ocaml_serde_obj_has(obj, "a", 0, &has));
  SERDE_ASSERT(has == 1);
  SERDE_ASSERT_OK(ocaml_serde_obj_has(obj, "nested.leaf", 1, &has));
  SERDE_ASSERT(has == 1);

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_obj_get(obj, NULL, 0, &got));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_obj_get(obj, "a", 0, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_obj_get(NULL, "a", 0, &got));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_obj_get(obj, "missing", 0, &got));
  SERDE_ASSERT_OK(ocaml_serde_obj_get(obj, "nested.leaf", 1, &got));
  SERDE_ASSERT_OK(ocaml_serde_node_close(got));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_obj_entry_at(obj, 0u, NULL, &got));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_obj_entry_at(obj, 0u, &key, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_obj_entry_at(NULL, 0u, &key, &got));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_obj_entry_at(obj, 99u, &key, &got));
  SERDE_ASSERT_OK(ocaml_serde_obj_entry_at(obj, 0u, &key, &got));
  SERDE_ASSERT(strcmp(key, "a") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(key));
  SERDE_ASSERT_OK(ocaml_serde_node_close(got));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_obj_remove(obj, NULL, 0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_obj_remove(NULL, "a", 0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_obj_remove(obj, "nope", 0));
  SERDE_ASSERT_OK(ocaml_serde_obj_remove(obj, "nested.leaf", 1));
  SERDE_ASSERT_OK(ocaml_serde_obj_clear(obj));
  SERDE_ASSERT_OK(ocaml_serde_obj_count(obj, &cnt));
  SERDE_ASSERT(cnt == 0u);

  /* Array operations & guards */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_arr_to_node(arr, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_arr_to_node(NULL, &back));
  SERDE_ASSERT_OK(ocaml_serde_arr_to_node(arr, &back));
  SERDE_ASSERT_OK(ocaml_serde_node_close(back));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_arr_count(arr, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_arr_append(arr, NULL));
  SERDE_ASSERT_OK(ocaml_serde_arr_append(arr, v1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_arr_insert(NULL, 0u, v2));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_arr_insert(arr, 0u, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_arr_insert(arr, 5u, v2));
  SERDE_ASSERT_OK(ocaml_serde_arr_insert(arr, 0u, v2));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_arr_get(arr, 0u, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_arr_get(NULL, 0u, &got));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_arr_get(arr, 9u, &got));
  SERDE_ASSERT_OK(ocaml_serde_arr_get(arr, 0u, &got));
  SERDE_ASSERT_OK(ocaml_serde_node_close(got));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_arr_replace(NULL, 0u, v1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_arr_replace(arr, 0u, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_arr_replace(arr, 9u, v1));
  SERDE_ASSERT_OK(ocaml_serde_arr_replace(arr, 0u, v1));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_arr_remove(NULL, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_arr_remove(arr, 9u));
  SERDE_ASSERT_OK(ocaml_serde_arr_remove(arr, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_arr_clear(NULL));
  SERDE_ASSERT_OK(ocaml_serde_arr_clear(arr));

  SERDE_ASSERT_OK(ocaml_serde_arr_close(arr));
  SERDE_ASSERT_OK(ocaml_serde_obj_close(obj));
  SERDE_ASSERT_OK(ocaml_serde_node_close(v2));
  SERDE_ASSERT_OK(ocaml_serde_node_close(v1));
  SERDE_ASSERT_OK(ocaml_serde_node_close(arr_n));
  SERDE_ASSERT_OK(ocaml_serde_node_close(obj_n));
  return 0;
}

/**
 * @brief Exercises RFC 8259 / JSONC parsing, duplicate-key & max-depth checks,
 * JCS canonicalization, Bigstring zero-copy I/O, and file parse/write.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_parse_serialize_bigstring_and_files(void) {
  ocaml_serde_parse_opts_pod_t opts;
  ocaml_serde_parse_err_pod_t perr;
  ocaml_serde_node_t *node = NULL;
  char *ser = NULL;
  ocaml_serde_bigbytes_t big[128];
  size_t written = 0u;
  const uint8_t nul_slice[4] = {'{', 0u, '}', 0u};
  const char *jsonc_ok =
      "/* hdr */\n{ \"b\": [1, 2,], // line\n \"a\": \"x\\\"y\" }\n";
  const char *dup_top = "{\"k\":1,\"k\":2}";
  const char *dup_nested_obj = "{\"o\":{\"k\":1,\"k\":2}}";
  const char *dup_nested_arr = "[{\"k\":1,\"k\":2}]";
  const char *deep = "[[[[1]]]]";
  const char *tmp_path = "build_c_test_tmp.json";

  memset(&opts, 0, sizeof(opts));
  opts.po_reject_duplicate_keys = 1;

  /* Guard checks */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_json_parse_slice(NULL, 1u, &opts, &node, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_json_parse_slice((const uint8_t *)"1", 1u, NULL,
                                                &node, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_json_parse_slice((const uint8_t *)"1", 1u, &opts,
                                                NULL, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_json_parse_slice((const uint8_t *)"1", 1u, &opts,
                                                &node, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_json_parse_slice(NULL, 0u, &opts, &node, &perr));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_json_parse_bigstring(NULL, 0u, 1u, &opts, &node, &perr));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_PARSE,
      ocaml_serde_json_parse_bigstring(NULL, 0u, 0u, &opts, &node, &perr));

  /* Embedded NUL rejection & max_depth */
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_PARSE,
      ocaml_serde_json_parse_slice(nul_slice, 3u, &opts, &node, &perr));
  SERDE_ASSERT(perr.pe_column == 2);

  opts.po_max_depth = 2;
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_MAX_DEPTH,
                   ocaml_serde_json_parse_slice((const uint8_t *)deep,
                                                strlen(deep), &opts, &node,
                                                &perr));
  opts.po_max_depth = 0;

  /* Strict parse error & duplicate key rejection (top, nested obj, nested arr)
   */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_json_parse_slice((const uint8_t *)"{bad", 4u,
                                                &opts, &node, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_DUPLICATE_KEY,
                   ocaml_serde_json_parse_slice((const uint8_t *)dup_top,
                                                strlen(dup_top), &opts, &node,
                                                &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_DUPLICATE_KEY,
                   ocaml_serde_json_parse_slice((const uint8_t *)dup_nested_obj,
                                                strlen(dup_nested_obj), &opts,
                                                &node, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_DUPLICATE_KEY,
                   ocaml_serde_json_parse_slice((const uint8_t *)dup_nested_arr,
                                                strlen(dup_nested_arr), &opts,
                                                &node, &perr));

  /* JSONC mode: comments, trailing commas, parse error, and duplicate keys */
  opts.po_allow_comments = 0;
  opts.po_allow_trailing_commas = 1;
  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice((const uint8_t *)"[1,]", 4u,
                                               &opts, &node, &perr));
  SERDE_ASSERT_OK(ocaml_serde_node_close(node));

  opts.po_allow_comments = 1;
  opts.po_allow_trailing_commas = 1;
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_json_parse_slice((const uint8_t *)"\"\\", 2u,
                                                &opts, &node, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_json_parse_slice((const uint8_t *)"/", 1u, &opts,
                                                &node, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_json_parse_slice((const uint8_t *)"/x", 2u,
                                                &opts, &node, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_json_parse_slice((const uint8_t *)"/* unclosed",
                                                11u, &opts, &node, &perr));
  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice((const uint8_t *)"1 // eof", 8u,
                                               &opts, &node, &perr));
  SERDE_ASSERT_OK(ocaml_serde_node_close(node));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_json_parse_slice((const uint8_t *)"{bad", 4u,
                                                &opts, &node, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_DUPLICATE_KEY,
                   ocaml_serde_json_parse_slice((const uint8_t *)dup_top,
                                                strlen(dup_top), &opts, &node,
                                                &perr));
  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
      (const uint8_t *)jsonc_ok, strlen(jsonc_ok), &opts, &node, &perr));

  /* Serialize modes 0 (compact), 1 (pretty), 2 (RFC 8785 JCS canonical) */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_json_serialize(node, 0, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_json_serialize(node, -1, &ser));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_json_serialize(node, 3, &ser));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_json_serialize(NULL, 0, &ser));
  SERDE_ASSERT_OK(ocaml_serde_json_serialize(node, 0, &ser));
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(ser));
  SERDE_ASSERT_OK(ocaml_serde_json_serialize(node, 1, &ser));
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(ser));
  SERDE_ASSERT_OK(ocaml_serde_json_serialize(node, 2, &ser));
  /* JCS sorts "a" before "b" */
  SERDE_ASSERT(strcmp(ser, "{\"a\":\"x\\\"y\",\"b\":[1,2]}") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(ser));

  /* Bigstring serialize & parse */
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_json_serialize_bigstring(node, 0, NULL, 0u, 10u, &written));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_json_serialize_bigstring(node, 0, big, 0u, 10u, NULL));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_CLOSED_HANDLE,
      ocaml_serde_json_serialize_bigstring(NULL, 0, big, 0u, 10u, &written));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_BUFFER_TOO_SMALL,
      ocaml_serde_json_serialize_bigstring(node, 2, big, 0u, 4u, &written));
  SERDE_ASSERT_OK(
      ocaml_serde_json_serialize_bigstring(node, 2, big, 4u, 100u, &written));
  SERDE_ASSERT(written > 0u);
  SERDE_ASSERT_OK(ocaml_serde_node_close(node));

  SERDE_ASSERT_OK(
      ocaml_serde_json_parse_bigstring(big, 4u, written, &opts, &node, &perr));

  /* File write & parse */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_json_write_file(node, NULL, 0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_json_write_file(NULL, tmp_path, 0));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_IO,
      ocaml_serde_json_write_file(node, "/nonexistent_dir_xyz/out.json", 1));
  SERDE_ASSERT_OK(ocaml_serde_json_write_file(node, tmp_path, 1));
  SERDE_ASSERT_OK(ocaml_serde_node_close(node));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_json_parse_file(NULL, &opts, &node));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_json_parse_file(tmp_path, NULL, &node));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_json_parse_file(tmp_path, &opts, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_IO,
                   ocaml_serde_json_parse_file("/nonexistent_dir_xyz/in.json",
                                               &opts, &node));
  SERDE_ASSERT_OK(ocaml_serde_json_parse_file(tmp_path, &opts, &node));
  SERDE_ASSERT_OK(ocaml_serde_node_close(node));
  {
    FILE *efp = fopen(tmp_path, "wb");
    size_t k;
    SERDE_ASSERT(efp != NULL);
    fclose(efp);
    SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                     ocaml_serde_json_parse_file(tmp_path, &opts, &node));
    efp = fopen(tmp_path, "wb");
    SERDE_ASSERT(efp != NULL);
    fputc('[', efp);
    for (k = 0u; k < 80u; k++) {
      fputs("12,", efp);
    }
    fputs("99]", efp);
    fclose(efp);
    SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
    SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_MEMORY,
                     ocaml_serde_json_parse_file(tmp_path, &opts, &node));
    SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(2));
    SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_MEMORY,
                     ocaml_serde_json_parse_file(tmp_path, &opts, &node));
    SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(0));
    SERDE_ASSERT_OK(ocaml_serde_json_parse_file(tmp_path, &opts, &node));
    SERDE_ASSERT_OK(ocaml_serde_node_close(node));
  }
  remove(tmp_path);
  return 0;
}

/**
 * @brief Exercises RFC 6901 Pointer, RFC 9535 JSONPath, RFC 7396 Merge Patch,
 * RFC 6902 JSON Patch (`diff` & `apply`), Draft 2020-12 Schema, NDJSON, and
 * incremental Push Parser.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_pointer_jsonpath_patch_schema_stream(void) {
  ocaml_serde_parse_opts_pod_t opts;
  ocaml_serde_parse_err_pod_t perr;
  ocaml_serde_node_t *doc = NULL;
  ocaml_serde_node_t *dst = NULL;
  ocaml_serde_node_t *got = NULL;
  ocaml_serde_node_t *patch = NULL;
  ocaml_serde_node_t *patched = NULL;
  ocaml_serde_node_t *schema = NULL;
  ocaml_serde_node_t *bool_sc = NULL;
  ocaml_serde_node_t *num_sc = NULL;
  ocaml_serde_node_t *nd_arr = NULL;
  ocaml_serde_push_t *push = NULL;
  char *str = NULL;
  size_t buffered = 0u;
  int depth = 0;
  size_t i;
  const char *stream_json = "{\"stream\":[true,false,123]}";

  memset(&opts, 0, sizeof(opts));

  /* Pointer escape / unescape */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_pointer_escape(NULL, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_pointer_escape("a", NULL));
  SERDE_ASSERT_OK(ocaml_serde_pointer_escape("a/b~c", &str));
  SERDE_ASSERT(strcmp(str, "a~1b~0c") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_pointer_unescape(NULL, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_pointer_unescape("a", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_pointer_unescape("bad~", &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_pointer_unescape("bad~2", &str));
  SERDE_ASSERT_OK(ocaml_serde_pointer_unescape("a~1b~0c", &str));
  SERDE_ASSERT(strcmp(str, "a/b~c") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));

  /* Pointer get / set / remove */
  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
      (const uint8_t *)"{\"a\":[10,20]}", 13u, &opts, &doc, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_pointer_get(doc, NULL, &got));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_pointer_get(doc, "/a/0", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_pointer_get(NULL, "/a/0", &got));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_pointer_get(doc, "/missing", &got));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_pointer_get(doc, "no_slash", &got));
  SERDE_ASSERT_OK(ocaml_serde_pointer_get(doc, "/a/1", &got));
  SERDE_ASSERT_OK(ocaml_serde_pointer_set(doc, "/b", got));
  SERDE_ASSERT_OK(ocaml_serde_node_close(got));
  SERDE_ASSERT_OK(ocaml_serde_pointer_get(doc, "/a/1", &got));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_pointer_set(doc, NULL, got));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_pointer_set(doc, "/b", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_pointer_set(doc, "bad", got));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_pointer_set(doc, "/nope/deep", got));
  SERDE_ASSERT_OK(ocaml_serde_node_close(got));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_pointer_remove(doc, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_pointer_remove(NULL, "/b"));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_pointer_remove(doc, "bad"));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_pointer_remove(doc, "/missing"));
  SERDE_ASSERT_OK(ocaml_serde_pointer_remove(doc, "/b"));

  /* JSONPath */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_jsonpath_query(doc, NULL, &got));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_jsonpath_query(doc, "$", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_jsonpath_query(NULL, "$.a[*]", &got));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_jsonpath_query(doc, "invalid_path", &got));
  SERDE_ASSERT_OK(ocaml_serde_jsonpath_query(doc, "$.a[*]", &got));
  SERDE_ASSERT_OK(ocaml_serde_node_close(got));

  /* Merge Patch & JSON Patch (RFC 7396 & RFC 6902) */
  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
      (const uint8_t *)"{\"a\":[10,99],\"c\":true}", 22u, &opts, &dst, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_merge_patch(doc, dst, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_merge_patch(NULL, dst, &patched));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_merge_patch(doc, NULL, &patched));
  SERDE_ASSERT_OK(ocaml_serde_merge_patch(doc, dst, &patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patched));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_diff_json_patch(doc, dst, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_diff_json_patch(NULL, dst, &patch));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_diff_json_patch(doc, NULL, &patch));
  SERDE_ASSERT_OK(ocaml_serde_diff_json_patch(doc, dst, &patch));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_apply_json_patch(doc, patch, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_apply_json_patch(NULL, patch, &patched));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_apply_json_patch(doc, NULL, &patched));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_apply_json_patch(doc, dst, &patched));
  SERDE_ASSERT_OK(ocaml_serde_apply_json_patch(doc, patch, &patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patch));

  /* RFC 6902 `test` operation branches and malformed patch ops */
  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
      (const uint8_t *)"[{\"op\":\"test\",\"path\":\"/a/0\",\"value\":10}]",
      40u, &opts, &patch, &perr));
  SERDE_ASSERT_OK(ocaml_serde_apply_json_patch(doc, patch, &patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patch));

  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
      (const uint8_t *)"[{\"op\":\"test\",\"path\":\"/a/0\",\"value\":99}]",
      40u, &opts, &patch, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PATCH_TEST_FAILED,
                   ocaml_serde_apply_json_patch(doc, patch, &patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patch));

  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
      (const uint8_t *)"[{\"op\":\"test\",\"path\":\"/nope\",\"value\":1}]",
      40u, &opts, &patch, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PATCH_TEST_FAILED,
                   ocaml_serde_apply_json_patch(doc, patch, &patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patch));

  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
      (const uint8_t *)"[{\"op\":\"test\",\"path\":\"bad\",\"value\":1}]", 38u,
      &opts, &patch, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_apply_json_patch(doc, patch, &patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patch));

  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
      (const uint8_t *)"[{\"op\":\"test\",\"path\":\"#/a/0\",\"value\":10}]",
      41u, &opts, &patch, &perr));
  SERDE_ASSERT_OK(ocaml_serde_apply_json_patch(doc, patch, &patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patch));

  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
      (const uint8_t *)"[{\"op\":\"test\",\"path\":\"\",\"value\":0}]", 35u,
      &opts, &patch, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PATCH_TEST_FAILED,
                   ocaml_serde_apply_json_patch(doc, patch, &patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patch));

  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
      (const uint8_t *)"[{\"op\":\"test\",\"path\":\"/a/0\"}]", 29u, &opts,
      &patch, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_apply_json_patch(doc, patch, &patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patch));

  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice((const uint8_t *)"[{}]", 4u,
                                               &opts, &patch, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_apply_json_patch(doc, patch, &patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patch));

  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
      (const uint8_t *)"[{\"op\":\"test\"}]", 15u, &opts, &patch, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_apply_json_patch(doc, patch, &patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patch));

  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice((const uint8_t *)"[123]", 5u,
                                               &opts, &patch, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_apply_json_patch(doc, patch, &patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patch));

  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
      (const uint8_t *)"[{\"op\":\"remove\",\"path\":\"/missing\"}]", 35u,
      &opts, &patch, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_apply_json_patch(doc, patch, &patched));
  SERDE_ASSERT_OK(ocaml_serde_node_close(patch));

  /* Draft 2020-12 Schema validation */
  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
      (const uint8_t *)"{\"type\":\"object\",\"required\":[\"a\"]}", 34u, &opts,
      &schema, &perr));
  SERDE_ASSERT_OK(ocaml_serde_node_new_bool(0, &bool_sc));
  SERDE_ASSERT_OK(ocaml_serde_node_new_i64(1, &num_sc));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_schema_validate(NULL, doc));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_schema_validate(schema, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_schema_validate(num_sc, doc));
  SERDE_ASSERT_OK(ocaml_serde_schema_validate(schema, doc));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SCHEMA_VALIDATION,
                   ocaml_serde_schema_validate(bool_sc, doc));

  /* NDJSON */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_ndjson_parse_line(NULL, &got));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_ndjson_parse_line("{}", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_ndjson_parse_line("{bad\n", &got));
  SERDE_ASSERT_OK(ocaml_serde_ndjson_parse_line("{\"id\":1}\r\n", &got));
  SERDE_ASSERT_OK(ocaml_serde_node_close(got));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_ndjson_parse_all(NULL, &nd_arr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_ndjson_parse_all("{}", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_ndjson_parse_all("{\"id\":1}\n{bad\n", &nd_arr));
  SERDE_ASSERT_OK(
      ocaml_serde_ndjson_parse_all("{\"id\":1}\n\n{\"id\":2}\n", &nd_arr));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_ndjson_serialize(nd_arr, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_ndjson_serialize(NULL, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_ndjson_serialize(doc, &str));
  SERDE_ASSERT_OK(ocaml_serde_ndjson_serialize(nd_arr, &str));
  SERDE_ASSERT(strstr(str, "{\"id\":2}") != NULL);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));
  SERDE_ASSERT_OK(ocaml_serde_node_close(nd_arr));

  /* Push Parser (1-byte chunks + reuse + error branches) */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_push_new(NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_push_feed(NULL, (const uint8_t *)"{}", 2u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_push_status(NULL, NULL, &depth));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_push_status(NULL, &buffered, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_push_status(NULL, &buffered, &depth));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_push_finish(NULL, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_push_finish(NULL, &got));

  SERDE_ASSERT_OK(ocaml_serde_push_new(&push));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_push_feed(push, NULL, 2u));
  SERDE_ASSERT_OK(ocaml_serde_push_feed(push, NULL, 0u));
  {
    const uint8_t nul_b[1] = {0u};
    SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                     ocaml_serde_push_feed(push, nul_b, 1u));
  }
  for (i = 0u; i < strlen(stream_json); i++) {
    SERDE_ASSERT_OK(
        ocaml_serde_push_feed(push, (const uint8_t *)(stream_json + i), 1u));
  }
  SERDE_ASSERT_OK(ocaml_serde_push_status(push, &buffered, &depth));
  SERDE_ASSERT(buffered == strlen(stream_json) && depth == 0);
  SERDE_ASSERT_OK(ocaml_serde_push_finish(push, &got));
  SERDE_ASSERT_OK(ocaml_serde_node_close(got));

  /* Malformed push finish resets cleanly */
  SERDE_ASSERT_OK(ocaml_serde_push_feed(push, (const uint8_t *)"{bad", 4u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_push_finish(push, &got));
  SERDE_ASSERT_OK(ocaml_serde_push_close(push));

  SERDE_ASSERT_OK(ocaml_serde_node_close(num_sc));
  SERDE_ASSERT_OK(ocaml_serde_node_close(bool_sc));
  SERDE_ASSERT_OK(ocaml_serde_node_close(schema));
  SERDE_ASSERT_OK(ocaml_serde_node_close(dst));
  SERDE_ASSERT_OK(ocaml_serde_node_close(doc));
  return 0;
}

/**
 * @brief Main test runner for `test_c_dom_parse_patch_schema`.
 * @return `0` when all tests pass and `0` blocks remain live.
 */
int main(void) {
  int64_t live = -1;
  printf("=== Suite: test_c_dom_parse_patch_schema ===\n");
  SERDE_RUN_TEST(test_dom_scalars_and_numbers);
  SERDE_RUN_TEST(test_dom_object_and_array);
  SERDE_RUN_TEST(test_parse_serialize_bigstring_and_files);
  SERDE_RUN_TEST(test_pointer_jsonpath_patch_schema_stream);
  SERDE_ASSERT_OK(ocaml_serde_test_reset_alloc(&live));
  SERDE_ASSERT(live == 0);
  return 0;
}
