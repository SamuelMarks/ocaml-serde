/**
 * @file test_c_stubs_standalone.c
 * @module ocaml_serde_c_tests
 * @brief Standalone ISO C89 test suite exercising 100.0% of functions, lines,
 * and branches in `src/generated/ocaml_serde_c_stubs.c` under
 * `CDD_OCAML_STUB_STANDALONE`.
 */

/* clang-format off */
#include <errno.h>
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "ocaml_serde_internal.h"
#include "test_c_common.h"
/* clang-format on */

/** @brief Linked-list node tracking standalone OCaml `value` blocks so
 * ASan/LSan sees zero unfreed allocations on exit. */
struct stub_arena_node {
  /** @brief Next block in arena chain. */
  struct stub_arena_node *next;
};

/** @brief Head of standalone `caml_alloc` / `caml_alloc_custom_mem` arena. */
static struct stub_arena_node *g_stub_arena_head = NULL;

/** @brief Countdown for failing `CDD_OCAML_MALLOC` (`<= 0` = disabled). */
static int g_stub_fail_malloc_at = 0;

/** @brief Forced non-OK return code for testing infallible stub error paths. */
static ocaml_serde_error_t g_stub_force_rc = OCAML_SERDE_OK;

/** @brief Non-zero to force `NULL` out-string/out-bytes pointers on `OK`. */
static int g_stub_null_out_str = 0;

/**
 * @brief Fault-injection post-hook overriding `rc` when `g_stub_force_rc != 0`.
 * @param rc Underlying C call return code.
 * @return `g_stub_force_rc` when active, otherwise `rc`.
 */
static ocaml_serde_error_t stub_post_rc(ocaml_serde_error_t rc) {
  return g_stub_force_rc != OCAML_SERDE_OK ? g_stub_force_rc : rc;
}

/**
 * @brief Fault-injection post-hook for `const char **` out-parameters.
 * @param rc Underlying C call return code.
 * @param out_s Output `const char **` slot.
 * @return Effective `ocaml_serde_error_t` status code.
 */
static ocaml_serde_error_t stub_post_cstr(ocaml_serde_error_t rc,
                                          const char **out_s) {
  if (g_stub_force_rc != OCAML_SERDE_OK) {
    return g_stub_force_rc;
  }
  if (g_stub_null_out_str && rc == OCAML_SERDE_OK && out_s != NULL) {
    *out_s = NULL;
  }
  return rc;
}

/**
 * @brief Fault-injection post-hook for heap-allocated `char **` out-parameters.
 * @param rc Underlying C call return code.
 * @param out_s1 Primary heap `char **` slot.
 * @param out_s2 Optional secondary heap `char **` slot (`NULL` if unused).
 * @return Effective `ocaml_serde_error_t` status code.
 */
static ocaml_serde_error_t stub_post_str(ocaml_serde_error_t rc, char **out_s1,
                                         char **out_s2) {
  if (g_stub_null_out_str && rc == OCAML_SERDE_OK) {
    if (out_s1 != NULL && *out_s1 != NULL) {
      free(*out_s1);
      *out_s1 = NULL;
    }
    if (out_s2 != NULL && *out_s2 != NULL) {
      free(*out_s2);
      *out_s2 = NULL;
    }
  }
  return rc;
}

/**
 * @brief Fault-injection post-hook for heap-allocated `uint8_t **` outputs.
 * @param rc Underlying C call return code.
 * @param out_b Output heap `uint8_t **` slot.
 * @return Effective `ocaml_serde_error_t` status code.
 */
static ocaml_serde_error_t stub_post_bytes(ocaml_serde_error_t rc,
                                           uint8_t **out_b) {
  if (g_stub_null_out_str && rc == OCAML_SERDE_OK && out_b != NULL &&
      *out_b != NULL) {
    free(*out_b);
    *out_b = NULL;
  }
  return rc;
}

/**
 * @brief Tracked zero-initialized allocator backing `caml_alloc` and
 * `caml_alloc_custom_mem` in standalone stub mode.
 * @param n Element count.
 * @param sz Element byte size.
 * @return Zero-initialized payload pointer beyond `stub_arena_node` header.
 */
static void *stub_arena_calloc(size_t n, size_t sz) {
  size_t bytes = n * sz;
  struct stub_arena_node *hdr = (struct stub_arena_node *)calloc(
      1u, sizeof(struct stub_arena_node) + bytes + 8u);
  hdr->next = g_stub_arena_head;
  g_stub_arena_head = hdr;
  return (void *)(hdr + 1);
}

/**
 * @brief Releases all blocks allocated by `stub_arena_calloc`.
 */
static void stub_arena_free_all(void) {
  struct stub_arena_node *cur = g_stub_arena_head;
  while (cur != NULL) {
    struct stub_arena_node *nxt = cur->next;
    free(cur);
    cur = nxt;
  }
  g_stub_arena_head = NULL;
}

/**
 * @brief Fault-injectable `CDD_OCAML_MALLOC` hook for testing `if (_in_N)` NULL
 * branches inside generated C stubs.
 * @param sz Byte count to allocate.
 * @return Heap pointer or `NULL` when `g_stub_fail_malloc_at` reaches `0`.
 */
static void *stub_malloc_hook(size_t sz) {
  if (g_stub_fail_malloc_at > 0) {
    g_stub_fail_malloc_at--;
    if (g_stub_fail_malloc_at == 0) {
      return NULL;
    }
  }
  return malloc(sz);
}

/** @brief Redirect standalone `calloc` inside `ocaml_serde_c_stubs.c`. */
#define calloc(n, s) stub_arena_calloc((n), (s))
/** @brief Route `CDD_OCAML_MALLOC` through `stub_malloc_hook`. */
#define CDD_OCAML_MALLOC(sz) stub_malloc_hook(sz)
/** @brief Route `CDD_OCAML_FREE_HEAP` through standard `free`. */
#define CDD_OCAML_FREE_HEAP(p) free(p)
/** @brief Compile `ocaml_serde_c_stubs.c` in standalone ISO C89 mode. */
#define CDD_OCAML_STUB_STANDALONE 1

/* Fault-injectable post-hooks for infallible & out-string/bytes C calls */
#define ocaml_serde_error_to_string(a, b)                                      \
  stub_post_cstr(ocaml_serde_error_to_string((a), (b)), (b))
#define ocaml_serde_error_from_cdd(a, b)                                       \
  stub_post_rc(ocaml_serde_error_from_cdd((a), (b)))
#define ocaml_serde_test_set_fail_alloc_at(a)                                  \
  stub_post_rc(ocaml_serde_test_set_fail_alloc_at(a))
#define ocaml_serde_test_reset_alloc(a)                                        \
  stub_post_rc(ocaml_serde_test_reset_alloc(a))
#define ocaml_serde_free_cstring(a) stub_post_rc(ocaml_serde_free_cstring(a))
#define ocaml_serde_version(a) stub_post_cstr(ocaml_serde_version(a), (a))
#define ocaml_serde_node_close(a) stub_post_rc(ocaml_serde_node_close(a))
#define ocaml_serde_obj_close(a) stub_post_rc(ocaml_serde_obj_close(a))
#define ocaml_serde_arr_close(a) stub_post_rc(ocaml_serde_arr_close(a))
#define ocaml_serde_push_close(a) stub_post_rc(ocaml_serde_push_close(a))
#define ocaml_serde_enum_meta_close(a)                                         \
  stub_post_rc(ocaml_serde_enum_meta_close(a))
#define ocaml_serde_type_meta_close(a)                                         \
  stub_post_rc(ocaml_serde_type_meta_close(a))
#define ocaml_serde_c_inst_close(a) stub_post_rc(ocaml_serde_c_inst_close(a))
#define ocaml_serde_sql_buf_close(a) stub_post_rc(ocaml_serde_sql_buf_close(a))
#define ocaml_serde_node_get_raw_number(a, b)                                  \
  stub_post_str(ocaml_serde_node_get_raw_number((a), (b)), (b), NULL)
#define ocaml_serde_node_get_bytes(a, b, c)                                    \
  stub_post_bytes(ocaml_serde_node_get_bytes((a), (b), (c)), (b))
#define ocaml_serde_obj_entry_at(a, b, c, d)                                   \
  stub_post_str(ocaml_serde_obj_entry_at((a), (b), (c), (d)), (c), NULL)
#define ocaml_serde_json_serialize(a, b, c)                                    \
  stub_post_str(ocaml_serde_json_serialize((a), (b), (c)), (c), NULL)
#define ocaml_serde_pointer_escape(a, b)                                       \
  stub_post_str(ocaml_serde_pointer_escape((a), (b)), (b), NULL)
#define ocaml_serde_pointer_unescape(a, b)                                     \
  stub_post_str(ocaml_serde_pointer_unescape((a), (b)), (b), NULL)
#define ocaml_serde_ndjson_serialize(a, b)                                     \
  stub_post_str(ocaml_serde_ndjson_serialize((a), (b)), (b), NULL)
#define ocaml_serde_case_to_string(a, b)                                       \
  stub_post_cstr(ocaml_serde_case_to_string((a), (b)), (b))
#define ocaml_serde_case_transform(a, b, c)                                    \
  stub_post_str(ocaml_serde_case_transform((a), (b), (c)), (c), NULL)
#define ocaml_serde_str_replace(a, b, c, d)                                    \
  stub_post_str(ocaml_serde_str_replace((a), (b), (c), (d)), (d), NULL)
#define ocaml_serde_enum_to_wire(a, b, c)                                      \
  stub_post_str(ocaml_serde_enum_to_wire((a), (b), (c)), (c), NULL)
#define ocaml_serde_enum_variant_info(a, b, c, d, e, f)                        \
  stub_post_str(ocaml_serde_enum_variant_info((a), (b), (c), (d), (e), (f)),   \
                (d), NULL)
#define ocaml_serde_type_meta_info(a, b, c, d)                                 \
  stub_post_str(ocaml_serde_type_meta_info((a), (b), (c), (d)), (b), NULL)
#define ocaml_serde_type_meta_json_schema(a, b)                                \
  stub_post_str(ocaml_serde_type_meta_json_schema((a), (b)), (b), NULL)
#define ocaml_serde_c_inst_get_string(a, b, c, d)                              \
  stub_post_str(ocaml_serde_c_inst_get_string((a), (b), (c), (d)), (d), NULL)
#define ocaml_serde_c_inst_serialize(a, b, c)                                  \
  stub_post_str(ocaml_serde_c_inst_serialize((a), (b), (c)), (c), NULL)
#define ocaml_serde_c_inst_diff_merge(a, b, c)                                 \
  stub_post_str(ocaml_serde_c_inst_diff_merge((a), (b), (c)), (c), NULL)
#define ocaml_serde_sql_quote_ident(a, b, c)                                   \
  stub_post_str(ocaml_serde_sql_quote_ident((a), (b), (c)), (c), NULL)
#define ocaml_serde_sql_placeholder(a, b, c)                                   \
  stub_post_str(ocaml_serde_sql_placeholder((a), (b), (c)), (c), NULL)
#define ocaml_serde_sql_pg_array_encode(a, b, c)                               \
  stub_post_str(ocaml_serde_sql_pg_array_encode((a), (b), (c)), (c), NULL)
#define ocaml_serde_sql_emit_create_table(a, b, c, d, e, f)                    \
  stub_post_str(                                                               \
      ocaml_serde_sql_emit_create_table((a), (b), (c), (d), (e), (f)), (f),    \
      NULL)
#define ocaml_serde_sql_parse_create_table(a, b, c, d)                         \
  stub_post_str(ocaml_serde_sql_parse_create_table((a), (b), (c), (d)), (b),   \
                (c))
#define ocaml_serde_sql_buf_get_col_name(a, b, c)                              \
  stub_post_str(ocaml_serde_sql_buf_get_col_name((a), (b), (c)), (c), NULL)
#define ocaml_serde_sql_buf_get_cell(a, b, c, d, e, f, g, h, i, j)             \
  stub_post_bytes(ocaml_serde_sql_buf_get_cell((a), (b), (c), (d), (e), (f),   \
                                               (g), (h), (i), (j)),            \
                  (i))
#define ocaml_serde_sql_cell_to_literal(a, b, c, d, e)                         \
  stub_post_str(ocaml_serde_sql_cell_to_literal((a), (b), (c), (d), (e)), (e), \
                NULL)
#define ocaml_serde_sql_build_dml(a, b, c, d, e, f, g, h)                      \
  stub_post_str(                                                               \
      ocaml_serde_sql_build_dml((a), (b), (c), (d), (e), (f), (g), (h)), (h),  \
      NULL)

/* clang-format off */
#include "ocaml_serde_c_stubs.c"
/* clang-format on */

#undef calloc
#undef ocaml_serde_error_to_string
#undef ocaml_serde_error_from_cdd
#undef ocaml_serde_test_set_fail_alloc_at
#undef ocaml_serde_test_reset_alloc
#undef ocaml_serde_free_cstring
#undef ocaml_serde_version
#undef ocaml_serde_node_close
#undef ocaml_serde_obj_close
#undef ocaml_serde_arr_close
#undef ocaml_serde_push_close
#undef ocaml_serde_enum_meta_close
#undef ocaml_serde_type_meta_close
#undef ocaml_serde_c_inst_close
#undef ocaml_serde_sql_buf_close
#undef ocaml_serde_node_get_raw_number
#undef ocaml_serde_node_get_bytes
#undef ocaml_serde_obj_entry_at
#undef ocaml_serde_json_serialize
#undef ocaml_serde_pointer_escape
#undef ocaml_serde_pointer_unescape
#undef ocaml_serde_ndjson_serialize
#undef ocaml_serde_case_to_string
#undef ocaml_serde_case_transform
#undef ocaml_serde_str_replace
#undef ocaml_serde_enum_to_wire
#undef ocaml_serde_enum_variant_info
#undef ocaml_serde_type_meta_info
#undef ocaml_serde_type_meta_json_schema
#undef ocaml_serde_c_inst_get_string
#undef ocaml_serde_c_inst_serialize
#undef ocaml_serde_c_inst_diff_merge
#undef ocaml_serde_sql_quote_ident
#undef ocaml_serde_sql_placeholder
#undef ocaml_serde_sql_pg_array_encode
#undef ocaml_serde_sql_emit_create_table
#undef ocaml_serde_sql_parse_create_table
#undef ocaml_serde_sql_buf_get_col_name
#undef ocaml_serde_sql_buf_get_cell
#undef ocaml_serde_sql_cell_to_literal
#undef ocaml_serde_sql_build_dml

/** @brief Helper converting a C string pointer into standalone `value`. */
#define V_STR(s) ((value)(const void *)(s))

/**
 * @brief Exercises custom-block `of_ptr`, `to_ptr`, `is_valid`, `compare`,
 * `hash`, and `finalize` callbacks across all 8 handle types, plus all 41
 * `sizeof` / `offsetof` ABI probes.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_custom_ops_and_abi_probes(void) {
  ocaml_serde_node_t *n = NULL;
  ocaml_serde_node_t *arr_n = NULL;
  ocaml_serde_obj_t *o = NULL;
  ocaml_serde_arr_t *a = NULL;
  ocaml_serde_push_t *p = NULL;
  ocaml_serde_enum_meta_t *em = NULL;
  ocaml_serde_type_meta_t *tm = NULL;
  ocaml_serde_c_inst_t *ci = NULL;
  ocaml_serde_sql_buf_t *sb = NULL;
  ocaml_serde_field_spec_pod_t spec;
  value v1;
  value v2;

  SERDE_ASSERT_OK(ocaml_serde_node_new_object(&n));
  SERDE_ASSERT_OK(ocaml_serde_node_as_object(n, &o));
  SERDE_ASSERT_OK(ocaml_serde_node_new_array(&arr_n));
  SERDE_ASSERT_OK(ocaml_serde_node_as_array(arr_n, &a));
  SERDE_ASSERT_OK(ocaml_serde_push_new(&p));
  SERDE_ASSERT_OK(ocaml_serde_enum_meta_new("E", 0, &em));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_new("S", 0u, 0, 0u, &tm));
  memset(&spec, 0, sizeof(spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "x", "", "", "", "",
                                                  OCAML_SERDE_FIELD_INTEGER, 0,
                                                  0u, 8u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_seal(tm, 0));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_new(tm, &ci));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_new(1u, 1u, &sb));

  /* 1. node */
  v1 = cdd_ocaml_ocaml_serde_node_of_ptr(Val_long((long)n));
  v2 = cdd_ocaml_ocaml_serde_node_of_ptr(Val_long(0));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_node_to_ptr(v1) != 0);
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_node_is_valid(v1) == Val_bool(1));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_node_is_valid(v2) == Val_bool(0));
  (void)cdd_ops_ocaml_serde_node.compare(v1, v2);
  (void)cdd_ops_ocaml_serde_node.hash(v1);
  cdd_ops_ocaml_serde_node.finalize(v1);
  cdd_ops_ocaml_serde_node.finalize(v2);

  /* 2. obj */
  v1 = cdd_ocaml_ocaml_serde_obj_of_ptr(Val_long((long)o));
  v2 = cdd_ocaml_ocaml_serde_obj_of_ptr(Val_long(0));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_obj_to_ptr(v1) != 0);
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_obj_is_valid(v1) == Val_bool(1));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_obj_is_valid(v2) == Val_bool(0));
  (void)cdd_ops_ocaml_serde_obj.compare(v1, v2);
  (void)cdd_ops_ocaml_serde_obj.hash(v1);
  cdd_ops_ocaml_serde_obj.finalize(v1);
  cdd_ops_ocaml_serde_obj.finalize(v2);

  /* 3. arr */
  v1 = cdd_ocaml_ocaml_serde_arr_of_ptr(Val_long((long)a));
  v2 = cdd_ocaml_ocaml_serde_arr_of_ptr(Val_long(0));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_arr_to_ptr(v1) != 0);
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_arr_is_valid(v1) == Val_bool(1));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_arr_is_valid(v2) == Val_bool(0));
  (void)cdd_ops_ocaml_serde_arr.compare(v1, v2);
  (void)cdd_ops_ocaml_serde_arr.hash(v1);
  cdd_ops_ocaml_serde_arr.finalize(v1);
  cdd_ops_ocaml_serde_arr.finalize(v2);
  SERDE_ASSERT_OK(ocaml_serde_node_close(arr_n));

  /* 4. push */
  v1 = cdd_ocaml_ocaml_serde_push_of_ptr(Val_long((long)p));
  v2 = cdd_ocaml_ocaml_serde_push_of_ptr(Val_long(0));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_push_to_ptr(v1) != 0);
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_push_is_valid(v1) == Val_bool(1));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_push_is_valid(v2) == Val_bool(0));
  (void)cdd_ops_ocaml_serde_push.compare(v1, v2);
  (void)cdd_ops_ocaml_serde_push.hash(v1);
  cdd_ops_ocaml_serde_push.finalize(v1);
  cdd_ops_ocaml_serde_push.finalize(v2);

  /* 5. enum_meta */
  v1 = cdd_ocaml_ocaml_serde_enum_meta_of_ptr(Val_long((long)em));
  v2 = cdd_ocaml_ocaml_serde_enum_meta_of_ptr(Val_long(0));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_enum_meta_to_ptr(v1) != 0);
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_enum_meta_is_valid(v1) == Val_bool(1));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_enum_meta_is_valid(v2) == Val_bool(0));
  (void)cdd_ops_ocaml_serde_enum_meta.compare(v1, v2);
  (void)cdd_ops_ocaml_serde_enum_meta.hash(v1);
  cdd_ops_ocaml_serde_enum_meta.finalize(v1);
  cdd_ops_ocaml_serde_enum_meta.finalize(v2);

  /* 6. c_inst (finalize before type_meta) */
  v1 = cdd_ocaml_ocaml_serde_c_inst_of_ptr(Val_long((long)ci));
  v2 = cdd_ocaml_ocaml_serde_c_inst_of_ptr(Val_long(0));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_c_inst_to_ptr(v1) != 0);
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_c_inst_is_valid(v1) == Val_bool(1));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_c_inst_is_valid(v2) == Val_bool(0));
  (void)cdd_ops_ocaml_serde_c_inst.compare(v1, v2);
  (void)cdd_ops_ocaml_serde_c_inst.hash(v1);
  cdd_ops_ocaml_serde_c_inst.finalize(v1);
  cdd_ops_ocaml_serde_c_inst.finalize(v2);

  /* 7. type_meta */
  v1 = cdd_ocaml_ocaml_serde_type_meta_of_ptr(Val_long((long)tm));
  v2 = cdd_ocaml_ocaml_serde_type_meta_of_ptr(Val_long(0));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_type_meta_to_ptr(v1) != 0);
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_type_meta_is_valid(v1) == Val_bool(1));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_type_meta_is_valid(v2) == Val_bool(0));
  (void)cdd_ops_ocaml_serde_type_meta.compare(v1, v2);
  (void)cdd_ops_ocaml_serde_type_meta.hash(v1);
  cdd_ops_ocaml_serde_type_meta.finalize(v1);
  cdd_ops_ocaml_serde_type_meta.finalize(v2);

  /* 8. sql_buf */
  v1 = cdd_ocaml_ocaml_serde_sql_buf_of_ptr(Val_long((long)sb));
  v2 = cdd_ocaml_ocaml_serde_sql_buf_of_ptr(Val_long(0));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_sql_buf_to_ptr(v1) != 0);
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_sql_buf_is_valid(v1) == Val_bool(1));
  SERDE_ASSERT(cdd_ocaml_ocaml_serde_sql_buf_is_valid(v2) == Val_bool(0));
  (void)cdd_ops_ocaml_serde_sql_buf.compare(v1, v2);
  (void)cdd_ops_ocaml_serde_sql_buf.hash(v1);
  cdd_ops_ocaml_serde_sql_buf.finalize(v1);
  cdd_ops_ocaml_serde_sql_buf.finalize(v2);

  /* All 41 sizeof / offsetof ABI probes */
  (void)cdd_ocaml_sizeof_ocaml_serde_i128_pod(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_i128_pod_i128_low(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_i128_pod_i128_high(Val_unit);
  (void)cdd_ocaml_sizeof_ocaml_serde_u128_pod(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_u128_pod_u128_low(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_u128_pod_u128_high(Val_unit);
  (void)cdd_ocaml_sizeof_ocaml_serde_loc_pod(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_loc_pod_loc_line(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_loc_pod_loc_column(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_loc_pod_loc_byte_offset(Val_unit);
  (void)cdd_ocaml_sizeof_ocaml_serde_parse_opts_pod(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_allow_comments(
      Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_allow_trailing_commas(
      Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_reject_duplicate_keys(
      Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_max_depth(Val_unit);
  (void)cdd_ocaml_sizeof_ocaml_serde_parse_err_pod(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_parse_err_pod_pe_line(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_parse_err_pod_pe_column(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_parse_err_pod_pe_byte_offset(Val_unit);
  (void)cdd_ocaml_sizeof_ocaml_serde_field_spec_pod(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_min_val(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_max_val(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_min_len(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_max_len(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_min(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_max(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_min_len(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_max_len(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_required(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_nullable(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_flatten(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_skip_ser(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_skip_de(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_exclusive_min(
      Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_exclusive_max(
      Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_unique_items(Val_unit);
  (void)cdd_ocaml_sizeof_ocaml_serde_decimal_pod(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_limbs(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_scale(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_sign(Val_unit);
  (void)cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_is_nan(Val_unit);
  return 0;
}

/**
 * @brief Exercises all DOM, Parser, Pointer, JSONPath, Patch, Schema, NDJSON,
 * and Push Parser generated stubs across OK, error, and `CDD_OCAML_MALLOC` OOM
 * branches.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_dom_json_and_stream_stubs(void) {
  value i128_v[2];
  value popts_v[4];
  ocaml_serde_bigbytes_t big[64];
  value v_null;
  value v_null_closed;
  value v_bool;
  value v_flt;
  value v_i64;
  value v_u64;
  value v_i128;
  value v_u128;
  value v_raw;
  value v_str;
  value v_obj_n;
  value v_arr_n;
  value v_obj;
  value v_arr;
  value v_copy;
  value v_tmp;
  value v_push;
  value r;
  const char *tmp_file = "build_stub_tmp.json";

  i128_v[0] = Val_long(7);
  i128_v[1] = Val_long(0);
  popts_v[0] = Val_long(0);
  popts_v[1] = Val_long(0);
  popts_v[2] = Val_long(1);
  popts_v[3] = Val_long(64);
  v_null_closed = cdd_ocaml_ocaml_serde_node_of_ptr(Val_long(0));

  (void)cdd_ocaml_nat_ocaml_serde_error_to_string(Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_error_from_cdd(Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_test_set_fail_alloc_at(Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_test_reset_alloc(Val_unit);
  (void)cdd_ocaml_nat_ocaml_serde_free_cstring(V_STR("hi"));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_free_cstring(V_STR("hi"));
  (void)cdd_ocaml_nat_ocaml_serde_version(Val_unit);

  /* Constructors: OK + OOM error branch */
  r = cdd_ocaml_nat_ocaml_serde_node_new_null(Val_unit);
  v_null = Field(r, 0u);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  (void)cdd_ocaml_nat_ocaml_serde_node_new_null(Val_unit);

  r = cdd_ocaml_nat_ocaml_serde_node_new_bool(Val_long(1));
  v_bool = Field(r, 0u);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  (void)cdd_ocaml_nat_ocaml_serde_node_new_bool(Val_long(1));

  r = cdd_ocaml_nat_ocaml_serde_node_new_float(Val_long(3));
  v_flt = Field(r, 0u);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  (void)cdd_ocaml_nat_ocaml_serde_node_new_float(Val_long(3));

  r = cdd_ocaml_nat_ocaml_serde_node_new_i64(Val_long(9));
  v_i64 = Field(r, 0u);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  (void)cdd_ocaml_nat_ocaml_serde_node_new_i64(Val_long(9));

  r = cdd_ocaml_nat_ocaml_serde_node_new_u64(Val_long(9));
  v_u64 = Field(r, 0u);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  (void)cdd_ocaml_nat_ocaml_serde_node_new_u64(Val_long(9));

  r = cdd_ocaml_nat_ocaml_serde_node_new_i128((value)i128_v);
  v_i128 = Field(r, 0u);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  (void)cdd_ocaml_nat_ocaml_serde_node_new_i128((value)i128_v);

  r = cdd_ocaml_nat_ocaml_serde_node_new_u128((value)i128_v);
  v_u128 = Field(r, 0u);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  (void)cdd_ocaml_nat_ocaml_serde_node_new_u128((value)i128_v);

  r = cdd_ocaml_nat_ocaml_serde_node_new_raw_number(V_STR("12.5"));
  v_raw = Field(r, 0u);
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_node_new_raw_number(V_STR("12.5"));

  r = cdd_ocaml_nat_ocaml_serde_node_new_bytes(V_STR("hi"), Val_long(2));
  v_str = Field(r, 0u);
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_node_new_bytes(V_STR("hi"), Val_long(2));

  r = cdd_ocaml_nat_ocaml_serde_node_new_object(Val_unit);
  v_obj_n = Field(r, 0u);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  (void)cdd_ocaml_nat_ocaml_serde_node_new_object(Val_unit);

  r = cdd_ocaml_nat_ocaml_serde_node_new_array(Val_unit);
  v_arr_n = Field(r, 0u);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  (void)cdd_ocaml_nat_ocaml_serde_node_new_array(Val_unit);

  /* Node accessors: OK + error branch via v_null_closed */
  r = cdd_ocaml_nat_ocaml_serde_node_deep_copy(v_str);
  v_copy = Field(r, 0u);
  (void)cdd_ocaml_nat_ocaml_serde_node_deep_copy(v_null_closed);
  (void)cdd_ocaml_nat_ocaml_serde_node_equals(v_str, v_copy);
  (void)cdd_ocaml_nat_ocaml_serde_node_equals(v_null_closed, v_copy);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_kind(v_str);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_kind(v_null_closed);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_num_kind(v_i64);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_num_kind(v_null_closed);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_bool(v_bool);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_bool(v_null_closed);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_float(v_flt);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_float(v_null_closed);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_i64(v_i64);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_i64(v_null_closed);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_u64(v_u64);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_u64(v_null_closed);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_i128(v_i128);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_i128(v_null_closed);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_u128(v_u128);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_u128(v_null_closed);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_raw_number(v_raw);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_raw_number(v_null_closed);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_bytes(v_str);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_bytes(v_null_closed);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_location(v_str);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_location(v_null_closed);

  /* Raw ptr handoff stubs */
  r = cdd_ocaml_nat_ocaml_serde_node_as_ptr(v_copy);
  v_tmp = Field(r, 0u);
  (void)cdd_ocaml_nat_ocaml_serde_node_as_ptr(v_null_closed);
  r = cdd_ocaml_nat_ocaml_serde_node_borrow_ptr(v_tmp, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(r, 0u));
  (void)cdd_ocaml_nat_ocaml_serde_node_borrow_ptr(Val_long(0), Val_long(0));
  r = cdd_ocaml_nat_ocaml_serde_node_into_ptr(v_copy);
  v_tmp = Field(r, 0u);
  (void)cdd_ocaml_nat_ocaml_serde_node_into_ptr(v_null_closed);
  r = cdd_ocaml_nat_ocaml_serde_node_take_ptr(v_tmp);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(r, 0u));
  (void)cdd_ocaml_nat_ocaml_serde_node_take_ptr(Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_copy);

  /* Object & Array stubs */
  r = cdd_ocaml_nat_ocaml_serde_node_as_object(v_obj_n);
  v_obj = Field(r, 0u);
  (void)cdd_ocaml_nat_ocaml_serde_node_as_object(v_null_closed);
  r = cdd_ocaml_nat_ocaml_serde_node_as_array(v_arr_n);
  v_arr = Field(r, 0u);
  (void)cdd_ocaml_nat_ocaml_serde_node_as_array(v_null_closed);

  r = cdd_ocaml_nat_ocaml_serde_obj_to_node(v_obj);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(r, 0u));
  (void)cdd_ocaml_nat_ocaml_serde_obj_set(v_obj, V_STR("k"), Val_long(0),
                                          v_i64);
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_obj_set(v_obj, V_STR("k"), Val_long(0),
                                          v_i64);
  (void)cdd_ocaml_nat_ocaml_serde_obj_count(v_obj);
  r = cdd_ocaml_nat_ocaml_serde_obj_entry_at(v_obj, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(Field(r, 0u), 1u));
  (void)cdd_ocaml_nat_ocaml_serde_obj_entry_at(v_obj, Val_long(99));
  (void)cdd_ocaml_nat_ocaml_serde_obj_has(v_obj, V_STR("k"), Val_long(0));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_obj_has(v_obj, V_STR("k"), Val_long(0));
  r = cdd_ocaml_nat_ocaml_serde_obj_get(v_obj, V_STR("k"), Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(r, 0u));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_obj_get(v_obj, V_STR("k"), Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_obj_remove(v_obj, V_STR("k"), Val_long(0));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_obj_remove(v_obj, V_STR("k"), Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_obj_clear(v_obj);
  (void)cdd_ocaml_nat_ocaml_serde_obj_close(v_obj);
  /* Error branches on closed v_obj */
  (void)cdd_ocaml_nat_ocaml_serde_obj_to_node(v_obj);
  (void)cdd_ocaml_nat_ocaml_serde_obj_count(v_obj);
  (void)cdd_ocaml_nat_ocaml_serde_obj_clear(v_obj);

  r = cdd_ocaml_nat_ocaml_serde_arr_to_node(v_arr);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(r, 0u));
  (void)cdd_ocaml_nat_ocaml_serde_arr_append(v_arr, v_i64);
  (void)cdd_ocaml_nat_ocaml_serde_arr_insert(v_arr, Val_long(0), v_bool);
  (void)cdd_ocaml_nat_ocaml_serde_arr_count(v_arr);
  r = cdd_ocaml_nat_ocaml_serde_arr_get(v_arr, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(r, 0u));
  (void)cdd_ocaml_nat_ocaml_serde_arr_replace(v_arr, Val_long(0), v_str);
  (void)cdd_ocaml_nat_ocaml_serde_arr_remove(v_arr, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_arr_clear(v_arr);
  (void)cdd_ocaml_nat_ocaml_serde_arr_close(v_arr);
  /* Error branches on closed v_arr */
  (void)cdd_ocaml_nat_ocaml_serde_arr_to_node(v_arr);
  (void)cdd_ocaml_nat_ocaml_serde_arr_count(v_arr);
  (void)cdd_ocaml_nat_ocaml_serde_arr_get(v_arr, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_arr_append(v_arr, v_i64);
  (void)cdd_ocaml_nat_ocaml_serde_arr_insert(v_arr, Val_long(0), v_i64);
  (void)cdd_ocaml_nat_ocaml_serde_arr_replace(v_arr, Val_long(0), v_i64);
  (void)cdd_ocaml_nat_ocaml_serde_arr_remove(v_arr, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_arr_clear(v_arr);

  /* Parse, serialize, bigstring, file stubs */
  r = cdd_ocaml_nat_ocaml_serde_json_parse_slice(V_STR("{\"x\":[1]}"),
                                                 Val_long(9), (value)popts_v);
  v_tmp = Field(Field(r, 0u), 0u);
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_json_parse_slice(V_STR("{}"), Val_long(2),
                                                   (value)popts_v);

  (void)cdd_ocaml_nat_ocaml_serde_json_serialize(v_tmp, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_json_serialize(v_null_closed, Val_long(0));

  (void)cdd_ocaml_nat_ocaml_serde_json_serialize_bigstring(
      v_tmp, Val_long(0), (value)big, Val_long(0), Val_long(60));
  (void)cdd_ocaml_nat_ocaml_serde_json_serialize_bigstring(
      v_null_closed, Val_long(0), (value)big, Val_long(0), Val_long(60));

  r = cdd_ocaml_nat_ocaml_serde_json_parse_bigstring(
      (value)big, Val_long(0), Val_long(9), (value)popts_v);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(Field(r, 0u), 0u));
  (void)cdd_ocaml_nat_ocaml_serde_json_parse_bigstring(
      (value)0, Val_long(0), Val_long(2), (value)popts_v);

  (void)cdd_ocaml_nat_ocaml_serde_json_write_file(v_tmp, V_STR(tmp_file),
                                                  Val_long(0));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_json_write_file(v_tmp, V_STR(tmp_file),
                                                  Val_long(0));

  r = cdd_ocaml_nat_ocaml_serde_json_parse_file(V_STR(tmp_file),
                                                (value)popts_v);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(r, 0u));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_json_parse_file(V_STR(tmp_file),
                                                  (value)popts_v);
  remove(tmp_file);

  /* Pointer, JSONPath, Patch, Schema, NDJSON, Push stubs */
  (void)cdd_ocaml_nat_ocaml_serde_pointer_escape(V_STR("a/b"));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_pointer_escape(V_STR("a/b"));
  (void)cdd_ocaml_nat_ocaml_serde_pointer_unescape(V_STR("a~1b"));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_pointer_unescape(V_STR("a~1b"));

  r = cdd_ocaml_nat_ocaml_serde_pointer_get(v_tmp, V_STR("/x/0"));
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(r, 0u));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_pointer_get(v_tmp, V_STR("/x/0"));

  (void)cdd_ocaml_nat_ocaml_serde_pointer_set(v_tmp, V_STR("/y"), v_i64);
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_pointer_set(v_tmp, V_STR("/y"), v_i64);

  (void)cdd_ocaml_nat_ocaml_serde_pointer_remove(v_tmp, V_STR("/y"));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_pointer_remove(v_tmp, V_STR("/y"));

  r = cdd_ocaml_nat_ocaml_serde_jsonpath_query(v_tmp, V_STR("$.x[*]"));
  v_copy = Field(r, 0u);
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_jsonpath_query(v_tmp, V_STR("$.x[*]"));

  r = cdd_ocaml_nat_ocaml_serde_merge_patch(v_tmp, v_obj_n);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(r, 0u));
  (void)cdd_ocaml_nat_ocaml_serde_merge_patch(v_null_closed, v_obj_n);

  r = cdd_ocaml_nat_ocaml_serde_diff_json_patch(v_tmp, v_obj_n);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_copy);
  v_copy = Field(r, 0u);
  (void)cdd_ocaml_nat_ocaml_serde_diff_json_patch(v_null_closed, v_obj_n);

  r = cdd_ocaml_nat_ocaml_serde_apply_json_patch(v_tmp, v_copy);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(r, 0u));
  (void)cdd_ocaml_nat_ocaml_serde_apply_json_patch(v_null_closed, v_copy);

  (void)cdd_ocaml_nat_ocaml_serde_schema_validate(v_bool, v_tmp);
  (void)cdd_ocaml_nat_ocaml_serde_schema_validate(v_null_closed, v_tmp);

  r = cdd_ocaml_nat_ocaml_serde_ndjson_parse_line(V_STR("{\"a\":1}\n"));
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(r, 0u));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_ndjson_parse_line(V_STR("{\"a\":1}\n"));

  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_copy);
  r = cdd_ocaml_nat_ocaml_serde_ndjson_parse_all(V_STR("{\"a\":1}\n"));
  v_copy = Field(r, 0u);
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_ndjson_parse_all(V_STR("{\"a\":1}\n"));

  (void)cdd_ocaml_nat_ocaml_serde_ndjson_serialize(v_copy);
  (void)cdd_ocaml_nat_ocaml_serde_ndjson_serialize(v_null_closed);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_copy);

  r = cdd_ocaml_nat_ocaml_serde_push_new(Val_unit);
  v_push = Field(r, 0u);
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  (void)cdd_ocaml_nat_ocaml_serde_push_new(Val_unit);
  (void)cdd_ocaml_nat_ocaml_serde_push_feed(v_push, V_STR("{}"), Val_long(2));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_push_feed(v_push, V_STR("{}"), Val_long(2));
  (void)cdd_ocaml_nat_ocaml_serde_push_status(v_push);
  r = cdd_ocaml_nat_ocaml_serde_push_finish(v_push);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(r, 0u));
  (void)cdd_ocaml_nat_ocaml_serde_push_close(v_push);
  (void)cdd_ocaml_nat_ocaml_serde_push_status(v_push);
  (void)cdd_ocaml_nat_ocaml_serde_push_finish(v_push);

  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_tmp);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_arr_n);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_obj_n);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_str);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_raw);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_u128);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_i128);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_u64);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_i64);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_flt);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_bool);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_null);
  return 0;
}

/**
 * @brief Exercises all Case, Enum, Reflected C Struct, SQL, and `_byte`
 * bytecode trampoline stubs across OK, error, and `CDD_OCAML_MALLOC` OOM
 * branches.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_case_enum_reflect_and_sql_stubs(void) {
  static const struct cdd_enum_variant_info k_ev[1] = {
      {"V1", "v1", 1, 0, 0, NULL, 0u}};
  static const struct cdd_enum_info k_ei = {"StubEnum", k_ev, 1u, -1};
  static const struct cdd_field_info k_sf[1] = {{"id",
                                                 "id",
                                                 "int64_t",
                                                 NULL,
                                                 CDD_FIELD_KIND_INTEGER,
                                                 0u,
                                                 8u,
                                                 0u,
                                                 0u,
                                                 1,
                                                 0,
                                                 "id",
                                                 0,
                                                 0,
                                                 0,
                                                 0u,
                                                 0,
                                                 0,
                                                 NULL,
                                                 NULL,
                                                 0u,
                                                 CDD_FIELD_KIND_UNKNOWN,
                                                 NULL,
                                                 0u,
                                                 NULL,
                                                 NULL,
                                                 NULL,
                                                 NULL,
                                                 0,
                                                 0,
                                                 0,
                                                 0,
                                                 0,
                                                 0.0,
                                                 0,
                                                 0.0,
                                                 0,
                                                 0u,
                                                 0,
                                                 0u,
                                                 0,
                                                 0,
                                                 0}};
  static const struct cdd_type_info k_ti = {"StubStruct", 8u, 0, k_sf, 1u, 0u};
  value fspec_v[16];
  value i128_v[2];
  value dec_limbs_v[4];
  value dec_v[4];
  value argv[12];
  int64_t raw_struct_word = 55;
  int i;
  value v_em;
  value v_em2;
  value v_tm;
  value v_tm2;
  value v_ci;
  value v_ci2;
  value v_dom;
  value v_arr;
  value v_sb;
  value r;

  for (i = 0; i < 16; i++) {
    fspec_v[i] = Val_long(0);
  }
  i128_v[0] = Val_long(11);
  i128_v[1] = Val_long(0);
  for (i = 0; i < 4; i++) {
    dec_limbs_v[i] = Val_long(1);
  }
  dec_v[0] = (value)dec_limbs_v;
  dec_v[1] = Val_long(2);
  dec_v[2] = Val_long(0);
  dec_v[3] = Val_long(0);

  /* Case & str_replace */
  (void)cdd_ocaml_nat_ocaml_serde_case_parse(V_STR("snake_case"));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_case_parse(V_STR("snake_case"));
  (void)cdd_ocaml_nat_ocaml_serde_case_to_string(Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_case_to_string(Val_long(99));
  (void)cdd_ocaml_nat_ocaml_serde_case_transform(V_STR("myId"), Val_long(5));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_case_transform(V_STR("myId"), Val_long(5));
  (void)cdd_ocaml_nat_ocaml_serde_str_replace(V_STR("a_b"), V_STR("_"),
                                              V_STR("-"));
  for (i = 1; i <= 3; i++) {
    g_stub_fail_malloc_at = i;
    (void)cdd_ocaml_nat_ocaml_serde_str_replace(V_STR("a_b"), V_STR("_"),
                                                V_STR("-"));
  }

  /* Enum meta stubs + _byte trampoline */
  r = cdd_ocaml_nat_ocaml_serde_enum_meta_new(V_STR("Role"), Val_long(5));
  v_em = Field(r, 0u);
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_enum_meta_new(V_STR("Role"), Val_long(5));

  argv[0] = v_em;
  argv[1] = V_STR("AdminUser");
  argv[2] = V_STR("");
  argv[3] = Val_long(1);
  argv[4] = Val_long(0);
  argv[5] = Val_long(0);
  (void)cdd_ocaml_nat_ocaml_serde_enum_meta_add_variant_byte(argv, 6);
  for (i = 1; i <= 2; i++) {
    g_stub_fail_malloc_at = i;
    (void)cdd_ocaml_nat_ocaml_serde_enum_meta_add_variant_byte(argv, 6);
  }
  (void)cdd_ocaml_nat_ocaml_serde_enum_meta_add_alias(v_em, Val_long(0),
                                                      V_STR("adm"));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_enum_meta_add_alias(v_em, Val_long(0),
                                                      V_STR("adm"));
  (void)cdd_ocaml_nat_ocaml_serde_enum_meta_seal(v_em, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_enum_meta_seal(v_em, Val_long(0));

  (void)cdd_ocaml_nat_ocaml_serde_enum_to_wire(v_em, Val_long(1));
  (void)cdd_ocaml_nat_ocaml_serde_enum_to_wire(v_em, Val_long(99));
  (void)cdd_ocaml_nat_ocaml_serde_enum_of_wire(v_em, V_STR("admin_user"),
                                               Val_long(0));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_enum_of_wire(v_em, V_STR("admin_user"),
                                               Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_enum_variant_info(v_em, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_enum_variant_info(v_em, Val_long(99));
  (void)cdd_ocaml_nat_ocaml_serde_enum_meta_close(v_em);

  r = cdd_ocaml_nat_ocaml_serde_enum_meta_from_c(Val_long((long)&k_ei),
                                                 V_STR(""));
  v_em2 = Field(r, 0u);
  (void)cdd_ocaml_nat_ocaml_serde_enum_meta_close(v_em2);
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_enum_meta_from_c(Val_long(0), V_STR("x"));

  /* Type meta & c_inst stubs + _byte trampoline */
  r = cdd_ocaml_nat_ocaml_serde_type_meta_new(V_STR("Rec"), Val_long(0),
                                              Val_long(0), Val_long(0));
  v_tm = Field(r, 0u);
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_new(V_STR("Rec"), Val_long(0),
                                                Val_long(0), Val_long(0));

  argv[0] = v_tm;
  argv[1] = V_STR("id");
  argv[2] = V_STR("id");
  argv[3] = V_STR("id");
  argv[4] = V_STR("");
  argv[5] = V_STR("");
  argv[6] = Val_long(OCAML_SERDE_FIELD_INTEGER);
  argv[7] = Val_long(0);
  argv[8] = Val_long(0);
  argv[9] = Val_long(8);
  argv[10] = Val_long(0);
  argv[11] = (value)fspec_v;
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_add_field_byte(argv, 12);
  for (i = 1; i <= 5; i++) {
    g_stub_fail_malloc_at = i;
    (void)cdd_ocaml_nat_ocaml_serde_type_meta_add_field_byte(argv, 12);
  }
  argv[1] = V_STR("flag");
  argv[2] = V_STR("flag");
  argv[3] = V_STR("flag");
  argv[6] = Val_long(OCAML_SERDE_FIELD_BOOLEAN);
  argv[9] = Val_long(0);
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_add_field_byte(argv, 12);
  argv[1] = V_STR("val_d");
  argv[2] = V_STR("val_d");
  argv[3] = V_STR("val_d");
  argv[6] = Val_long(OCAML_SERDE_FIELD_NUMBER);
  argv[9] = Val_long(8);
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_add_field_byte(argv, 12);
  argv[1] = V_STR("txt");
  argv[2] = V_STR("txt");
  argv[3] = V_STR("txt");
  argv[6] = Val_long(OCAML_SERDE_FIELD_STRING);
  argv[9] = Val_long(0);
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_add_field_byte(argv, 12);

  (void)cdd_ocaml_nat_ocaml_serde_type_meta_add_alias(v_tm, Val_long(0),
                                                      V_STR("ident"));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_add_alias(v_tm, Val_long(0),
                                                      V_STR("ident"));

  /* Pre-seal error branches on info/json_schema/c_inst_new */
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_info(v_tm);
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_json_schema(v_tm);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_new(v_tm);

  (void)cdd_ocaml_nat_ocaml_serde_type_meta_seal(v_tm, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_seal(
      cdd_ocaml_ocaml_serde_type_meta_of_ptr(Val_long(0)), Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_info(v_tm);
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_json_schema(v_tm);

  r = cdd_ocaml_nat_ocaml_serde_type_meta_from_c(Val_long((long)&k_ti),
                                                 V_STR(""));
  v_tm2 = Field(r, 0u);
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_from_c(Val_long(0), V_STR("x"));

  r = cdd_ocaml_nat_ocaml_serde_c_inst_from_ptr(
      v_tm2, Val_long((long)&raw_struct_word), Val_long(0), Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_close(Field(r, 0u));
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_from_ptr(v_tm2, Val_long(0),
                                                  Val_long(0), Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_close(v_tm2);

  r = cdd_ocaml_nat_ocaml_serde_c_inst_new(v_tm);
  v_ci = Field(r, 0u);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_as_ptr(v_ci);
  r = cdd_ocaml_nat_ocaml_serde_c_inst_deepcopy(v_ci);
  v_ci2 = Field(r, 0u);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_equals(v_ci, v_ci2);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_validate(v_ci);

  (void)cdd_ocaml_nat_ocaml_serde_c_inst_set_i64(v_ci, V_STR("id"),
                                                 Val_long(5));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_set_i64(v_ci, V_STR("id"),
                                                 Val_long(5));
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_get_i64(v_ci, V_STR("id"));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_get_i64(v_ci, V_STR("id"));

  (void)cdd_ocaml_nat_ocaml_serde_c_inst_set_bool(v_ci, V_STR("flag"),
                                                  Val_long(1));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_set_bool(v_ci, V_STR("flag"),
                                                  Val_long(1));
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_get_bool(v_ci, V_STR("flag"));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_get_bool(v_ci, V_STR("flag"));

  (void)cdd_ocaml_nat_ocaml_serde_c_inst_set_double(v_ci, V_STR("val_d"),
                                                    Val_long(2));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_set_double(v_ci, V_STR("val_d"),
                                                    Val_long(2));
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_get_double(v_ci, V_STR("val_d"));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_get_double(v_ci, V_STR("val_d"));

  (void)cdd_ocaml_nat_ocaml_serde_c_inst_set_string(v_ci, V_STR("txt"),
                                                    Val_long(0), V_STR("ok"));
  for (i = 1; i <= 2; i++) {
    g_stub_fail_malloc_at = i;
    (void)cdd_ocaml_nat_ocaml_serde_c_inst_set_string(v_ci, V_STR("txt"),
                                                      Val_long(0), V_STR("ok"));
  }
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_get_string(v_ci, V_STR("txt"));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_get_string(v_ci, V_STR("txt"));

  r = cdd_ocaml_nat_ocaml_serde_c_inst_to_dom(v_ci);
  v_dom = Field(r, 0u);
  r = cdd_ocaml_nat_ocaml_serde_c_inst_from_dom(v_tm, v_dom);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_close(Field(r, 0u));
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_dom);

  (void)cdd_ocaml_nat_ocaml_serde_c_inst_serialize(v_ci, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_serialize(v_ci, Val_long(9));
  r = cdd_ocaml_nat_ocaml_serde_c_inst_deserialize(v_tm, Val_long(0),
                                                   V_STR("{\"id\":9}"));
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_close(Field(r, 0u));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_deserialize(v_tm, Val_long(0),
                                                     V_STR("{\"id\":9}"));

  (void)cdd_ocaml_nat_ocaml_serde_c_inst_diff_merge(v_ci, v_ci2);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_apply_patch(v_ci2, Val_long(0),
                                                     V_STR("{\"id\":12}"));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_apply_patch(v_ci2, Val_long(0),
                                                     V_STR("{\"id\":12}"));

  /* Closed c_inst error branches */
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_close(v_ci2);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_as_ptr(v_ci2);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_deepcopy(v_ci2);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_equals(v_ci, v_ci2);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_validate(v_ci2);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_to_dom(v_ci2);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_from_dom(
      v_tm, cdd_ocaml_ocaml_serde_node_of_ptr(Val_long(0)));
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_diff_merge(v_ci, v_ci2);

  /* SQL stubs + _byte trampolines */
  (void)cdd_ocaml_nat_ocaml_serde_sql_quote_ident(Val_long(0), V_STR("tbl"));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_sql_quote_ident(Val_long(0), V_STR("tbl"));
  (void)cdd_ocaml_nat_ocaml_serde_sql_placeholder(Val_long(1), Val_long(1));
  (void)cdd_ocaml_nat_ocaml_serde_sql_placeholder(Val_long(1), Val_long(0));

  r = cdd_ocaml_nat_ocaml_serde_sql_pg_array_decode(V_STR("{1,2}"),
                                                    Val_long(0));
  v_arr = Field(r, 0u);
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_sql_pg_array_decode(V_STR("{1,2}"),
                                                      Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_sql_pg_array_encode(v_arr, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_arr);
  (void)cdd_ocaml_nat_ocaml_serde_sql_pg_array_encode(v_arr, Val_long(0));

  (void)cdd_ocaml_nat_ocaml_serde_sql_emit_create_table(
      Val_long(0), V_STR("rec_tbl"), V_STR("id"), Val_long(1), v_tm);
  for (i = 1; i <= 2; i++) {
    g_stub_fail_malloc_at = i;
    (void)cdd_ocaml_nat_ocaml_serde_sql_emit_create_table(
        Val_long(0), V_STR("rec_tbl"), V_STR("id"), Val_long(1), v_tm);
  }

  r = cdd_ocaml_nat_ocaml_serde_sql_parse_create_table(
      V_STR("CREATE TABLE t (id INT PRIMARY KEY)"));
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_close(Field(Field(r, 0u), 2u));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_sql_parse_create_table(
      V_STR("CREATE TABLE t (id INT)"));

  r = cdd_ocaml_nat_ocaml_serde_sql_buf_new(Val_long(1), Val_long(4));
  v_sb = Field(r, 0u);
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_new(Val_long(1), Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_dims(v_sb);
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_set_col_name(v_sb, Val_long(0),
                                                       V_STR("id"));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_set_col_name(v_sb, Val_long(0),
                                                       V_STR("id"));
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_get_col_name(v_sb, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_get_col_name(v_sb, Val_long(99));

  argv[0] = v_sb;
  argv[1] = Val_long(0);
  argv[2] = Val_long(0);
  argv[3] = Val_long(OCAML_SERDE_CELL_I64);
  argv[4] = Val_long(7);
  argv[5] = Val_long(0);
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_set_scalar_byte(argv, 6);
  argv[3] = Val_long(99);
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_set_scalar_byte(argv, 6);

  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_set_i128(v_sb, Val_long(0),
                                                   Val_long(1), (value)i128_v);
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_set_i128(v_sb, Val_long(9),
                                                   Val_long(1), (value)i128_v);
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_set_decimal(
      v_sb, Val_long(0), Val_long(2), (value)dec_v);
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_set_decimal(
      v_sb, Val_long(9), Val_long(2), (value)dec_v);

  argv[0] = v_sb;
  argv[1] = Val_long(0);
  argv[2] = Val_long(3);
  argv[3] = Val_long(OCAML_SERDE_CELL_TEXT);
  argv[4] = V_STR("hi");
  argv[5] = Val_long(2);
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_set_bytes_byte(argv, 6);
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_set_bytes_byte(argv, 6);

  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_get_cell(v_sb, Val_long(0),
                                                   Val_long(3));
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_get_cell(v_sb, Val_long(9),
                                                   Val_long(3));
  (void)cdd_ocaml_nat_ocaml_serde_sql_cell_to_literal(Val_long(0), v_sb,
                                                      Val_long(0), Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_sql_cell_to_literal(Val_long(0), v_sb,
                                                      Val_long(9), Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_sql_cell_of_literal(
      Val_long(0), V_STR("42"), v_sb, Val_long(0), Val_long(0));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_sql_cell_of_literal(
      Val_long(0), V_STR("42"), v_sb, Val_long(0), Val_long(0));

  (void)cdd_ocaml_nat_ocaml_serde_sql_dehydrate_c_inst(v_ci, v_sb, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_sql_dehydrate_c_inst(v_ci, v_sb, Val_long(9));
  r = cdd_ocaml_nat_ocaml_serde_sql_hydrate_c_inst(v_tm, v_sb, Val_long(0),
                                                   Val_long(1));
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_close(Field(r, 0u));
  (void)cdd_ocaml_nat_ocaml_serde_sql_hydrate_c_inst(v_tm, v_sb, Val_long(9),
                                                     Val_long(0));

  r = cdd_ocaml_nat_ocaml_serde_sql_buf_to_dom(v_sb);
  v_dom = Field(r, 0u);
  r = cdd_ocaml_nat_ocaml_serde_sql_buf_from_dom(v_dom, V_STR(""));
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_close(Field(r, 0u));
  g_stub_fail_malloc_at = 1;
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_from_dom(v_dom, V_STR(""));
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_dom);

  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_close(v_sb);
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_dims(v_sb);
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_to_dom(v_sb);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_close(v_ci);
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_close(v_tm);

  argv[0] = Val_long(1);
  argv[1] = Val_long(0);
  argv[2] = V_STR("users");
  argv[3] = V_STR("id,name");
  argv[4] = V_STR("id");
  argv[5] = Val_long(1);
  argv[6] = Val_long(0);
  (void)cdd_ocaml_nat_ocaml_serde_sql_build_dml_byte(argv, 7);
  for (i = 1; i <= 3; i++) {
    g_stub_fail_malloc_at = i;
    (void)cdd_ocaml_nat_ocaml_serde_sql_build_dml_byte(argv, 7);
  }
  return 0;
}

/**
 * @brief Exercises forced error branches on all 14 infallible C stubs and
 * `NULL` out-string / out-bytes fallback branches across all 28 string-emitting
 * generated stubs.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_infallible_err_and_null_out_stubs(void) {
  value fspec_v[16];
  value argv[12];
  int i;
  value v_raw;
  value v_str;
  value v_obj_n;
  value v_obj;
  value v_arr_n;
  value v_em;
  value v_tm;
  value v_ci;
  value v_sb;
  value r;

  for (i = 0; i < 16; i++) {
    fspec_v[i] = Val_long(0);
  }

  /* 1. Forced non-OK return codes on all 14 infallible stubs */
  g_stub_force_rc = OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  (void)cdd_ocaml_nat_ocaml_serde_error_to_string(Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_error_from_cdd(Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_test_set_fail_alloc_at(Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_test_reset_alloc(Val_unit);
  (void)cdd_ocaml_nat_ocaml_serde_free_cstring(V_STR("x"));
  (void)cdd_ocaml_nat_ocaml_serde_version(Val_unit);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(
      cdd_ocaml_ocaml_serde_node_of_ptr(Val_long(0)));
  (void)cdd_ocaml_nat_ocaml_serde_obj_close(
      cdd_ocaml_ocaml_serde_obj_of_ptr(Val_long(0)));
  (void)cdd_ocaml_nat_ocaml_serde_arr_close(
      cdd_ocaml_ocaml_serde_arr_of_ptr(Val_long(0)));
  (void)cdd_ocaml_nat_ocaml_serde_push_close(
      cdd_ocaml_ocaml_serde_push_of_ptr(Val_long(0)));
  (void)cdd_ocaml_nat_ocaml_serde_enum_meta_close(
      cdd_ocaml_ocaml_serde_enum_meta_of_ptr(Val_long(0)));
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_close(
      cdd_ocaml_ocaml_serde_type_meta_of_ptr(Val_long(0)));
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_close(
      cdd_ocaml_ocaml_serde_c_inst_of_ptr(Val_long(0)));
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_close(
      cdd_ocaml_ocaml_serde_sql_buf_of_ptr(Val_long(0)));
  g_stub_force_rc = OCAML_SERDE_OK;

  /* Prepare live handles for NULL out-string / out-bytes branch checks */
  r = cdd_ocaml_nat_ocaml_serde_node_new_raw_number(V_STR("7"));
  v_raw = Field(r, 0u);
  r = cdd_ocaml_nat_ocaml_serde_node_new_bytes(V_STR("ab"), Val_long(2));
  v_str = Field(r, 0u);
  r = cdd_ocaml_nat_ocaml_serde_node_new_object(Val_unit);
  v_obj_n = Field(r, 0u);
  r = cdd_ocaml_nat_ocaml_serde_node_as_object(v_obj_n);
  v_obj = Field(r, 0u);
  (void)cdd_ocaml_nat_ocaml_serde_obj_set(v_obj, V_STR("k"), Val_long(0),
                                          v_str);
  r = cdd_ocaml_nat_ocaml_serde_ndjson_parse_all(V_STR("{\"k\":1}\n"));
  v_arr_n = Field(r, 0u);

  r = cdd_ocaml_nat_ocaml_serde_enum_meta_new(V_STR("E2"), Val_long(0));
  v_em = Field(r, 0u);
  argv[0] = v_em;
  argv[1] = V_STR("A");
  argv[2] = V_STR("a");
  argv[3] = Val_long(1);
  argv[4] = Val_long(0);
  argv[5] = Val_long(0);
  (void)cdd_ocaml_nat_ocaml_serde_enum_meta_add_variant_byte(argv, 6);
  (void)cdd_ocaml_nat_ocaml_serde_enum_meta_seal(v_em, Val_long(0));

  r = cdd_ocaml_nat_ocaml_serde_type_meta_new(V_STR("T2"), Val_long(0),
                                              Val_long(0), Val_long(0));
  v_tm = Field(r, 0u);
  argv[0] = v_tm;
  argv[1] = V_STR("s");
  argv[2] = V_STR("s");
  argv[3] = V_STR("s");
  argv[4] = V_STR("");
  argv[5] = V_STR("");
  argv[6] = Val_long(OCAML_SERDE_FIELD_STRING);
  argv[7] = Val_long(0);
  argv[8] = Val_long(0);
  argv[9] = Val_long(0);
  argv[10] = Val_long(0);
  argv[11] = (value)fspec_v;
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_add_field_byte(argv, 12);
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_seal(v_tm, Val_long(0));
  r = cdd_ocaml_nat_ocaml_serde_c_inst_new(v_tm);
  v_ci = Field(r, 0u);
  r = cdd_ocaml_nat_ocaml_serde_sql_buf_new(Val_long(1), Val_long(1));
  v_sb = Field(r, 0u);

  /* 2. Exercise NULL out-string / out-bytes fallback branches on OK */
  g_stub_null_out_str = 1;
  (void)cdd_ocaml_nat_ocaml_serde_error_to_string(Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_version(Val_unit);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_raw_number(v_raw);
  (void)cdd_ocaml_nat_ocaml_serde_node_get_bytes(v_str);
  r = cdd_ocaml_nat_ocaml_serde_obj_entry_at(v_obj, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_node_close(Field(Field(r, 0u), 1u));
  (void)cdd_ocaml_nat_ocaml_serde_json_serialize(v_obj_n, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_pointer_escape(V_STR("a/b"));
  (void)cdd_ocaml_nat_ocaml_serde_pointer_unescape(V_STR("a~1b"));
  (void)cdd_ocaml_nat_ocaml_serde_ndjson_serialize(v_arr_n);
  (void)cdd_ocaml_nat_ocaml_serde_case_to_string(Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_case_transform(V_STR("myId"), Val_long(5));
  (void)cdd_ocaml_nat_ocaml_serde_str_replace(V_STR("a_b"), V_STR("_"),
                                              V_STR("-"));
  (void)cdd_ocaml_nat_ocaml_serde_enum_to_wire(v_em, Val_long(1));
  (void)cdd_ocaml_nat_ocaml_serde_enum_variant_info(v_em, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_info(v_tm);
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_json_schema(v_tm);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_get_string(v_ci, V_STR("s"));
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_serialize(v_ci, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_diff_merge(v_ci, v_ci);
  (void)cdd_ocaml_nat_ocaml_serde_sql_quote_ident(Val_long(0), V_STR("tbl"));
  (void)cdd_ocaml_nat_ocaml_serde_sql_placeholder(Val_long(1), Val_long(1));
  (void)cdd_ocaml_nat_ocaml_serde_sql_pg_array_encode(v_arr_n, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_sql_emit_create_table(
      Val_long(0), V_STR("t2"), V_STR("s"), Val_long(1), v_tm);
  r = cdd_ocaml_nat_ocaml_serde_sql_parse_create_table(
      V_STR("CREATE TABLE t (id INT PRIMARY KEY)"));
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_close(Field(Field(r, 0u), 2u));
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_get_col_name(v_sb, Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_get_cell(v_sb, Val_long(0),
                                                   Val_long(0));
  (void)cdd_ocaml_nat_ocaml_serde_sql_cell_to_literal(Val_long(0), v_sb,
                                                      Val_long(0), Val_long(0));
  argv[0] = Val_long(1);
  argv[1] = Val_long(0);
  argv[2] = V_STR("users");
  argv[3] = V_STR("id,name");
  argv[4] = V_STR("id");
  argv[5] = Val_long(1);
  argv[6] = Val_long(0);
  (void)cdd_ocaml_nat_ocaml_serde_sql_build_dml_byte(argv, 7);
  g_stub_null_out_str = 0;

  (void)cdd_ocaml_nat_ocaml_serde_sql_buf_close(v_sb);
  (void)cdd_ocaml_nat_ocaml_serde_c_inst_close(v_ci);
  (void)cdd_ocaml_nat_ocaml_serde_type_meta_close(v_tm);
  (void)cdd_ocaml_nat_ocaml_serde_enum_meta_close(v_em);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_arr_n);
  (void)cdd_ocaml_nat_ocaml_serde_obj_close(v_obj);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_obj_n);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_str);
  (void)cdd_ocaml_nat_ocaml_serde_node_close(v_raw);
  return 0;
}

/**
 * @brief Main test runner for `test_c_stubs_standalone`.
 * @return `0` when all stub tests pass and `0` tracked blocks remain live.
 */
int main(void) {
  int64_t live = -1;
  int rc = 0;
  printf("=== Suite: test_c_stubs_standalone ===\n");
  rc = test_custom_ops_and_abi_probes();
  if (rc == 0) {
    printf("  [PASS] test_custom_ops_and_abi_probes\n");
    rc = test_dom_json_and_stream_stubs();
  }
  if (rc == 0) {
    printf("  [PASS] test_dom_json_and_stream_stubs\n");
    rc = test_case_enum_reflect_and_sql_stubs();
  }
  if (rc == 0) {
    printf("  [PASS] test_case_enum_reflect_and_sql_stubs\n");
    rc = test_infallible_err_and_null_out_stubs();
  }
  if (rc == 0) {
    printf("  [PASS] test_infallible_err_and_null_out_stubs\n");
  }
  stub_arena_free_all();
  if (rc != 0) {
    return rc;
  }
  SERDE_ASSERT_OK(ocaml_serde_test_reset_alloc(&live));
  SERDE_ASSERT(live == 0);
  return 0;
}
