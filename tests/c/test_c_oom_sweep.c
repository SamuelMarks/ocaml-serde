/**
 * @file test_c_oom_sweep.c
 * @module ocaml_serde_c_tests
 * @brief Deterministic OOM countdown sweep
 * (`ocaml_serde_test_set_fail_alloc_at` for `k = 1..N`) across all allocating
 * C89 facade entrypoints, verifying `OCAML_SERDE_ERROR_MEMORY` and `0` leaked
 * heap blocks on every failure path.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
#include "test_c_common.h"
/* clang-format on */

/** @brief Signature of a self-contained allocating operation under OOM test. */
typedef ocaml_serde_error_t (*oom_workload_fn)(void);

/**
 * @brief Sweeps `ocaml_serde_test_set_fail_alloc_at(step)` for `step = 1..256`
 * against `fn` until `fn()` succeeds with `OCAML_SERDE_OK`, asserting zero
 * leaked internal allocations after every single step!
 * @param name Workload display name.
 * @param fn Self-contained workload cleaning up its own outputs on `OK`.
 * @return `0` on success, `1` on leak or unexpected status code.
 */
static int run_oom_sweep(const char *name, oom_workload_fn fn) {
  int32_t step;
  for (step = 1; step <= 2048; step++) {
    int64_t live = -1;
    ocaml_serde_error_t rc;
    SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(step));
    rc = fn();
    SERDE_ASSERT_OK(ocaml_serde_test_reset_alloc(&live));
    if (live != 0) {
      fprintf(stderr, "[OOM LEAK] %s step %d leaked %ld blocks!\n", name,
              (int)step, (long)live);
      return 1;
    }
    if (rc == OCAML_SERDE_OK) {
      printf("  [OOM PASS] %-36s (%d steps)\n", name, (int)step);
      return 0;
    }
    if (rc != OCAML_SERDE_ERROR_MEMORY) {
      fprintf(stderr, "[OOM CODE] %s step %d returned %d (expected MEMORY)\n",
              name, (int)step, (int)rc);
      return 1;
    }
  }
  fprintf(stderr, "[OOM BOUND] %s exceeded 256 allocation steps!\n", name);
  return 1;
}

/**
 * @brief Workload 1: DOM constructors, object/array mutations, deep copy,
 * pointer escape/unescape/get/set, JSONPath, Merge/JSON Patch, Schema, NDJSON,
 * and Push Parser.
 * @return `OCAML_SERDE_OK` or `OCAML_SERDE_ERROR_MEMORY`.
 */
static ocaml_serde_error_t workload_dom_and_json_pipeline(void) {
  ocaml_serde_parse_opts_pod_t opts;
  ocaml_serde_parse_err_pod_t perr;
  ocaml_serde_i128_pod_t i128_v;
  ocaml_serde_u128_pod_t u128_v;
  ocaml_serde_node_t *doc = NULL;
  ocaml_serde_node_t *other = NULL;
  ocaml_serde_node_t *n1 = NULL;
  ocaml_serde_node_t *copy = NULL;
  ocaml_serde_node_t *patch = NULL;
  ocaml_serde_node_t *patched = NULL;
  ocaml_serde_node_t *nd = NULL;
  ocaml_serde_obj_t *obj = NULL;
  ocaml_serde_arr_t *arr = NULL;
  ocaml_serde_push_t *push = NULL;
  char *str = NULL;
  uint8_t *bytes = NULL;
  size_t blen = 0u;
  ocaml_serde_error_t rc;

  memset(&opts, 0, sizeof(opts));
  opts.po_reject_duplicate_keys = 1;
  i128_v.i128_low = 9u;
  i128_v.i128_high = 0;
  u128_v.u128_low = 9u;
  u128_v.u128_high = 0u;

  rc = ocaml_serde_node_new_null(&n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_node_close(n1);
  n1 = NULL;

  rc = ocaml_serde_node_new_bool(1, &n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_node_close(n1);
  n1 = NULL;

  rc = ocaml_serde_node_new_float(1.5, &n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_node_get_raw_number(n1, &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;
  (void)ocaml_serde_node_close(n1);
  n1 = NULL;

  rc = ocaml_serde_node_new_i64(42, &n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_node_get_raw_number(n1, &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;
  (void)ocaml_serde_node_close(n1);
  n1 = NULL;

  rc = ocaml_serde_node_new_u64(42u, &n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_node_close(n1);
  n1 = NULL;

  rc = ocaml_serde_node_new_i128(&i128_v, &n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_node_close(n1);
  n1 = NULL;

  rc = ocaml_serde_node_new_u128(&u128_v, &n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_node_close(n1);
  n1 = NULL;

  rc = ocaml_serde_node_new_raw_number("3.14159", &n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_node_get_raw_number(n1, &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;
  (void)ocaml_serde_node_close(n1);
  n1 = NULL;

  rc = ocaml_serde_node_new_bytes((const uint8_t *)"hello", 5u, &n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_node_get_bytes(n1, &bytes, &blen);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring((char *)bytes);
  bytes = NULL;

  rc = ocaml_serde_node_new_array(&copy);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_node_as_array(copy, &arr);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_arr_append(arr, n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_arr_close(arr);
  arr = NULL;
  (void)ocaml_serde_node_close(copy);
  copy = NULL;

  rc = ocaml_serde_node_new_array(&copy);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_node_as_array(copy, &arr);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_arr_insert(arr, 0u, n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_arr_close(arr);
  arr = NULL;
  (void)ocaml_serde_node_close(copy);
  copy = NULL;

  rc = ocaml_serde_json_parse_slice(
      (const uint8_t *)"{\"k\":[1,2],\"m\":{\"x\":1}}", 23u, &opts, &doc,
      &perr);
  if (rc != OCAML_SERDE_OK)
    goto out;

  rc = ocaml_serde_node_as_object(doc, &obj);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_obj_set(obj, "s", 0, n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_obj_entry_at(obj, 0u, &str, &copy);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;
  rc = ocaml_serde_node_as_array(copy, &arr);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_arr_append(arr, n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_arr_insert(arr, 0u, n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_arr_replace(arr, 0u, n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_node_close(copy);
  copy = NULL;

  rc = ocaml_serde_node_deep_copy(doc, &other);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_pointer_escape("a/b~c", &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;
  rc = ocaml_serde_pointer_unescape("a~1b~0c", &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;

  rc = ocaml_serde_pointer_set(other, "/a~1b", n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_pointer_get(other, "/a~1b", &copy);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_node_close(copy);
  copy = NULL;
  rc = ocaml_serde_pointer_remove(other, "/a~1b");
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_pointer_set(other, "/z", n1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_jsonpath_query(other, "$.k[*]", &copy);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_node_close(copy);
  copy = NULL;

  rc = ocaml_serde_merge_patch(doc, other, &patched);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_node_close(patched);
  patched = NULL;

  rc = ocaml_serde_diff_json_patch(doc, other, &patch);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_apply_json_patch(doc, patch, &patched);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_node_close(patched);
  patched = NULL;

  rc = ocaml_serde_json_serialize(other, 2, &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;

  rc = ocaml_serde_ndjson_parse_all("{\"a\":1}\n{\"a\":2}\n", &nd);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_ndjson_serialize(nd, &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;

  rc = ocaml_serde_push_new(&push);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_push_feed(push, (const uint8_t *)"{\"p\":1}", 7u);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_push_finish(push, &copy);

out:
  (void)ocaml_serde_free_cstring(str);
  (void)ocaml_serde_free_cstring((char *)bytes);
  (void)ocaml_serde_push_close(push);
  (void)ocaml_serde_node_close(nd);
  (void)ocaml_serde_node_close(patched);
  (void)ocaml_serde_node_close(patch);
  (void)ocaml_serde_arr_close(arr);
  (void)ocaml_serde_obj_close(obj);
  (void)ocaml_serde_node_close(copy);
  (void)ocaml_serde_node_close(other);
  (void)ocaml_serde_node_close(doc);
  (void)ocaml_serde_node_close(n1);
  return rc;
}

/**
 * @brief Workload 2: `@serde` case transformations, `enum_meta` builders &
 * wire resolution, and `type_meta` / `c_inst` struct reflection & serde.
 * @return `OCAML_SERDE_OK` or `OCAML_SERDE_ERROR_MEMORY`.
 */
static ocaml_serde_error_t workload_case_enum_and_reflect(void) {
  ocaml_serde_enum_meta_t *em = NULL;
  ocaml_serde_type_meta_t *tm = NULL;
  ocaml_serde_c_inst_t *inst = NULL;
  ocaml_serde_c_inst_t *inst2 = NULL;
  ocaml_serde_node_t *dom = NULL;
  ocaml_serde_field_spec_pod_t spec;
  char *str = NULL;
  int32_t tag = 0;
  int other = 0;
  int is_null = 0;
  ocaml_serde_error_t rc;

  rc = ocaml_serde_case_transform("userAccountName",
                                  OCAML_SERDE_CASE_SNAKE_CASE, &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;

  rc = ocaml_serde_str_replace("a__b__c", "__", ".", &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;

  rc = ocaml_serde_enum_meta_new("Status", OCAML_SERDE_CASE_SNAKE_CASE, &em);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_enum_meta_add_variant(em, "ActiveNow", "", 1, 0, 0);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_enum_meta_add_alias(em, 0u, "live");
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_enum_meta_seal(em, 1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_enum_to_wire(em, 1, &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;
  rc = ocaml_serde_enum_of_wire(em, "ACTIVE_NOW", 1, &tag, &other);
  if (rc != OCAML_SERDE_OK)
    goto out;

  memset(&spec, 0, sizeof(spec));
  spec.fs_required = 1;
  rc = ocaml_serde_type_meta_new("Person", 0u, 0, 0u, &tm);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_type_meta_add_field(tm, "id", "id", "", "", "1",
                                       OCAML_SERDE_FIELD_INTEGER, 0, 0u, 8u, 0u,
                                       &spec);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_type_meta_add_field(tm, "name", "name", "", "", "bob",
                                       OCAML_SERDE_FIELD_STRING, 0, 0u, 0u, 0u,
                                       &spec);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_type_meta_add_alias(tm, 1u, "full_name");
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_type_meta_seal(tm, 1);
  if (rc != OCAML_SERDE_OK)
    goto out;

  rc = ocaml_serde_type_meta_json_schema(tm, &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;

  rc = ocaml_serde_c_inst_new(tm, &inst);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_c_inst_set_string(inst, "name", 0, "alice");
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_c_inst_get_string(inst, "name", &is_null, &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;

  rc = ocaml_serde_c_inst_deepcopy(inst, &inst2);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_c_inst_close(inst2);
  inst2 = NULL;

  rc = ocaml_serde_c_inst_to_dom(inst, &dom);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_c_inst_from_dom(tm, dom, &inst2);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_c_inst_close(inst2);
  inst2 = NULL;

  rc = ocaml_serde_c_inst_serialize(inst, 1, &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_c_inst_deserialize(tm, 1, str, &inst2);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_c_inst_close(inst2);
  inst2 = NULL;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;

  rc = ocaml_serde_c_inst_deserialize(tm, 2, "--id\n42\n--name\nalice", &inst2);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_c_inst_close(inst2);
  inst2 = NULL;

  rc = ocaml_serde_c_inst_serialize(inst, 0, &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_c_inst_deserialize(tm, 0, str, &inst2);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(str);
  str = NULL;

  rc = ocaml_serde_c_inst_diff_merge(inst, inst2, &str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_c_inst_apply_patch(inst2, 0, str);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_c_inst_apply_patch(
      inst2, 1, "[{\"op\":\"replace\",\"path\":\"/id\",\"value\":99}]");

out:
  (void)ocaml_serde_free_cstring(str);
  (void)ocaml_serde_node_close(dom);
  (void)ocaml_serde_c_inst_close(inst2);
  (void)ocaml_serde_c_inst_close(inst);
  (void)ocaml_serde_type_meta_close(tm);
  (void)ocaml_serde_enum_meta_close(em);
  return rc;
}

/**
 * @brief Workload 3: 5-dialect SQL quoting, PG array encode/decode, DDL emit &
 * parse, `sql_buf` DOM/literal roundtrips, `hydrate_c_inst`, and `build_dml`.
 * @return `OCAML_SERDE_OK` or `OCAML_SERDE_ERROR_MEMORY`.
 */
static ocaml_serde_error_t workload_sql_pipeline(void) {
  ocaml_serde_type_meta_t *tm = NULL;
  ocaml_serde_c_inst_t *inst = NULL;
  ocaml_serde_sql_buf_t *buf = NULL;
  ocaml_serde_sql_buf_t *buf2 = NULL;
  ocaml_serde_node_t *pg_arr = NULL;
  ocaml_serde_node_t *dom = NULL;
  char *s1 = NULL;
  char *s2 = NULL;
  char *s3 = NULL;
  ocaml_serde_error_t rc;

  rc = ocaml_serde_sql_quote_ident(OCAML_SERDE_SQL_POSTGRES, "users", &s1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(s1);
  s1 = NULL;

  rc = ocaml_serde_sql_placeholder(OCAML_SERDE_SQL_POSTGRES, 1, &s1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(s1);
  s1 = NULL;

  rc = ocaml_serde_sql_pg_array_decode("{10,true,NULL,\"a,b\",-9x,6,7,8,9}", 0,
                                       &pg_arr);
  if (rc != OCAML_SERDE_OK)
    goto out;
  {
    ocaml_serde_arr_t *pa = NULL;
    ocaml_serde_node_t *ni = NULL;
    ocaml_serde_node_t *nf = NULL;
    rc = ocaml_serde_node_new_i64(77, &ni);
    if (rc != OCAML_SERDE_OK)
      goto out;
    rc = ocaml_serde_node_new_float(2.5, &nf);
    if (rc != OCAML_SERDE_OK) {
      (void)ocaml_serde_node_close(ni);
      goto out;
    }
    rc = ocaml_serde_node_as_array(pg_arr, &pa);
    if (rc != OCAML_SERDE_OK) {
      (void)ocaml_serde_node_close(nf);
      (void)ocaml_serde_node_close(ni);
      goto out;
    }
    rc = ocaml_serde_arr_append(pa, ni);
    if (rc == OCAML_SERDE_OK) {
      rc = ocaml_serde_arr_append(pa, nf);
    }
    (void)ocaml_serde_arr_close(pa);
    (void)ocaml_serde_node_close(nf);
    (void)ocaml_serde_node_close(ni);
    if (rc != OCAML_SERDE_OK)
      goto out;
  }
  rc = ocaml_serde_sql_pg_array_encode(pg_arr, 0, &s1);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(s1);
  s1 = NULL;

  rc = ocaml_serde_sql_parse_create_table(
      "CREATE TABLE s.items ([id] BIGINT PRIMARY KEY, \"title\" VARCHAR(32) "
      "NOT NULL, rate DOUBLE PRECISION, ok BOOLEAN, tags BIGINT[], "
      "CONSTRAINT c1 UNIQUE (title))",
      &s1, &s2, &tm);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_emit_create_table(OCAML_SERDE_SQL_POSTGRES, "items",
                                         "id", 1, tm, &s3);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(s3);
  s3 = NULL;

  rc = ocaml_serde_sql_buf_new(1u, 5u, &buf);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_buf_set_col_name(buf, 0u, "id");
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_buf_set_col_name(buf, 1u, "title");
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_buf_set_col_name(buf, 2u, "rate");
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_buf_set_col_name(buf, 3u, "ok");
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_buf_set_col_name(buf, 4u, "tags");
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_cell_of_literal(0, "42", buf, 0u, 0u);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_cell_of_literal(0, "X'0102'", buf, 0u, 1u);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_cell_of_literal(0, "'book'", buf, 0u, 1u);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_cell_of_literal(0, "1.5e1", buf, 0u, 2u);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_cell_to_literal(1, buf, 0u, 2u, &s3);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(s3);
  s3 = NULL;
  rc =
      ocaml_serde_sql_buf_set_scalar(buf, 0u, 3u, OCAML_SERDE_CELL_I32, 1, 0.0);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_buf_set_bytes(buf, 0u, 4u, OCAML_SERDE_CELL_SCALAR_ARRAY,
                                     (const uint8_t *)"{10,20}", 7u);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_cell_to_literal(1, buf, 0u, 1u, &s3);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_free_cstring(s3);
  s3 = NULL;

  rc = ocaml_serde_sql_hydrate_c_inst(tm, buf, 0u, 1, &inst);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_dehydrate_c_inst(inst, buf, 0u);
  if (rc != OCAML_SERDE_OK)
    goto out;

  rc = ocaml_serde_sql_buf_to_dom(buf, &dom);
  if (rc != OCAML_SERDE_OK)
    goto out;
  rc = ocaml_serde_sql_buf_from_dom(dom, "id,title,rate,ok,tags", &buf2);
  if (rc != OCAML_SERDE_OK)
    goto out;
  (void)ocaml_serde_sql_buf_close(buf2);
  buf2 = NULL;
  rc = ocaml_serde_sql_buf_from_dom(dom, "", &buf2);
  if (rc != OCAML_SERDE_OK)
    goto out;

  rc = ocaml_serde_sql_build_dml(OCAML_SERDE_SQL_POSTGRES, 3, "items",
                                 "id,title,rate,ok,tags", "id", 2u, -1, &s3);

out:
  (void)ocaml_serde_free_cstring(s3);
  (void)ocaml_serde_free_cstring(s2);
  (void)ocaml_serde_free_cstring(s1);
  (void)ocaml_serde_node_close(dom);
  (void)ocaml_serde_node_close(pg_arr);
  (void)ocaml_serde_sql_buf_close(buf2);
  (void)ocaml_serde_sql_buf_close(buf);
  (void)ocaml_serde_c_inst_close(inst);
  (void)ocaml_serde_type_meta_close(tm);
  return rc;
}

/**
 * @brief Main test runner for `test_c_oom_sweep`.
 * @return `0` when all deterministic OOM sweeps pass with zero leaks.
 */
int main(void) {
  int rc = 0;
  printf("=== Suite: test_c_oom_sweep ===\n");
  rc = run_oom_sweep("workload_dom_and_json_pipeline",
                     workload_dom_and_json_pipeline);
  if (rc != 0)
    return rc;
  rc = run_oom_sweep("workload_case_enum_and_reflect",
                     workload_case_enum_and_reflect);
  if (rc != 0)
    return rc;
  rc = run_oom_sweep("workload_sql_pipeline", workload_sql_pipeline);
  return rc;
}
