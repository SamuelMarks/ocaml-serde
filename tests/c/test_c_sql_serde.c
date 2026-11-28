/**
 * @file test_c_sql_serde.c
 * @module ocaml_serde_c_tests
 * @brief Exhaustive ISO C89 unit tests for 5-dialect SQL identifier quoting,
 * placeholders, PostgreSQL & JSON scalar-array wire codecs, `CREATE TABLE` DDL
 * synthesis & parsing, `ocaml_serde_sql_buf_t` cell/literal/DOM roundtrips,
 * `c_inst` hydration/dehydration, and 5-dialect parameterized DML generation.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
#include "test_c_common.h"
/* clang-format on */

/**
 * @brief Exercises 5-dialect `quote_ident`, `placeholder`, and PostgreSQL
 * text-array / `ARRAY[...]` encode & decode codecs.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_sql_ident_placeholder_and_pg_array(void) {
  char *s = NULL;
  ocaml_serde_node_t *arr_n = NULL;
  ocaml_serde_arr_t *arr = NULL;
  ocaml_serde_node_t *v_null = NULL;
  ocaml_serde_node_t *v_true = NULL;
  ocaml_serde_node_t *v_false = NULL;
  ocaml_serde_node_t *v_i64 = NULL;
  ocaml_serde_node_t *v_raw = NULL;
  ocaml_serde_node_t *v_s1 = NULL;
  ocaml_serde_node_t *v_s2 = NULL;
  ocaml_serde_node_t *v_s3 = NULL;
  ocaml_serde_node_t *v_s4 = NULL;
  ocaml_serde_node_t *v_nul_str = NULL;
  ocaml_serde_node_t *v_obj = NULL;
  ocaml_serde_node_t *decoded = NULL;
  const uint8_t nul_bytes[2] = {'a', 0u};
  int d;

  /* quote_ident & placeholder */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_quote_ident(0, NULL, &s));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_quote_ident(0, "", &s));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_quote_ident(0, "x", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_quote_ident(-1, "x", &s));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_quote_ident(99, "x", &s));

  SERDE_ASSERT_OK(
      ocaml_serde_sql_quote_ident(OCAML_SERDE_SQL_POSTGRES, "a\"b", &s));
  SERDE_ASSERT(strcmp(s, "\"a\"\"b\"") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(s));

  SERDE_ASSERT_OK(
      ocaml_serde_sql_quote_ident(OCAML_SERDE_SQL_MYSQL, "a`b", &s));
  SERDE_ASSERT(strcmp(s, "`a``b`") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(s));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_placeholder(0, 0, &s));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_placeholder(0, 1, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_placeholder(99, 1, &s));

  for (d = 0; d <= 4; d++) {
    SERDE_ASSERT_OK(ocaml_serde_sql_placeholder(d, 3, &s));
    if (d == (int)OCAML_SERDE_SQL_POSTGRES) {
      SERDE_ASSERT(strcmp(s, "$3") == 0);
    } else {
      SERDE_ASSERT(strcmp(s, "?") == 0);
    }
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(s));
  }

  /* PG array encode */
  SERDE_ASSERT_OK(ocaml_serde_node_new_array(&arr_n));
  SERDE_ASSERT_OK(ocaml_serde_node_as_array(arr_n, &arr));
  SERDE_ASSERT_OK(ocaml_serde_node_new_null(&v_null));
  SERDE_ASSERT_OK(ocaml_serde_node_new_bool(1, &v_true));
  SERDE_ASSERT_OK(ocaml_serde_node_new_bool(0, &v_false));
  SERDE_ASSERT_OK(ocaml_serde_node_new_i64(42, &v_i64));
  SERDE_ASSERT_OK(ocaml_serde_node_new_raw_number("3.14", &v_raw));
  SERDE_ASSERT_OK(
      ocaml_serde_node_new_bytes((const uint8_t *)"plain", 5u, &v_s1));
  SERDE_ASSERT_OK(
      ocaml_serde_node_new_bytes((const uint8_t *)"null", 4u, &v_s2));
  SERDE_ASSERT_OK(ocaml_serde_node_new_bytes((const uint8_t *)"", 0u, &v_s3));
  SERDE_ASSERT_OK(
      ocaml_serde_node_new_bytes((const uint8_t *)"a,\"b\\c'd", 8u, &v_s4));
  SERDE_ASSERT_OK(ocaml_serde_node_new_bytes(nul_bytes, 2u, &v_nul_str));
  SERDE_ASSERT_OK(ocaml_serde_node_new_object(&v_obj));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_pg_array_encode(arr_n, 0, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_pg_array_encode(NULL, 0, &s));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_sql_pg_array_encode(v_obj, 0, &s));

  SERDE_ASSERT_OK(ocaml_serde_arr_append(arr, v_null));
  SERDE_ASSERT_OK(ocaml_serde_arr_append(arr, v_true));
  SERDE_ASSERT_OK(ocaml_serde_arr_append(arr, v_false));
  SERDE_ASSERT_OK(ocaml_serde_arr_append(arr, v_i64));
  SERDE_ASSERT_OK(ocaml_serde_arr_append(arr, v_raw));
  {
    ocaml_serde_node_t *v_flt = NULL;
    ocaml_serde_node_t *flt_arr_n = NULL;
    ocaml_serde_arr_t *flt_arr = NULL;
    int32_t fstep;
    SERDE_ASSERT_OK(ocaml_serde_node_new_float(2.5, &v_flt));
    SERDE_ASSERT_OK(ocaml_serde_arr_append(arr, v_flt));
    SERDE_ASSERT_OK(ocaml_serde_node_new_array(&flt_arr_n));
    SERDE_ASSERT_OK(ocaml_serde_node_as_array(flt_arr_n, &flt_arr));
    SERDE_ASSERT_OK(ocaml_serde_arr_append(flt_arr, v_flt));
    for (fstep = 1; fstep <= 8; fstep++) {
      ocaml_serde_error_t frc;
      SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(fstep));
      frc = ocaml_serde_sql_pg_array_encode(flt_arr_n, 0, &s);
      SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(0));
      if (frc == OCAML_SERDE_OK) {
        SERDE_ASSERT_OK(ocaml_serde_free_cstring(s));
        break;
      }
      SERDE_ASSERT(frc == OCAML_SERDE_ERROR_MEMORY);
    }
    SERDE_ASSERT_OK(ocaml_serde_arr_close(flt_arr));
    SERDE_ASSERT_OK(ocaml_serde_node_close(flt_arr_n));
    SERDE_ASSERT_OK(ocaml_serde_node_close(v_flt));
  }
  SERDE_ASSERT_OK(ocaml_serde_arr_append(arr, v_s1));
  SERDE_ASSERT_OK(ocaml_serde_arr_append(arr, v_s2));
  {
    ocaml_serde_node_t *v_four = NULL;
    SERDE_ASSERT_OK(
        ocaml_serde_node_new_bytes((const uint8_t *)"item", 4u, &v_four));
    SERDE_ASSERT_OK(ocaml_serde_arr_append(arr, v_four));
    SERDE_ASSERT_OK(ocaml_serde_node_close(v_four));
  }
  SERDE_ASSERT_OK(ocaml_serde_arr_append(arr, v_s3));
  SERDE_ASSERT_OK(ocaml_serde_arr_append(arr, v_s4));

  SERDE_ASSERT_OK(ocaml_serde_sql_pg_array_encode(arr_n, 0, &s));
  SERDE_ASSERT_OK(ocaml_serde_sql_pg_array_decode(s, 0, &decoded));
  SERDE_ASSERT_OK(ocaml_serde_node_close(decoded));
  SERDE_ASSERT_OK(ocaml_serde_sql_pg_array_decode(s, 1, &decoded));
  SERDE_ASSERT_OK(ocaml_serde_node_close(decoded));
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(s));

  SERDE_ASSERT_OK(ocaml_serde_sql_pg_array_encode(arr_n, 1, &s));
  SERDE_ASSERT_OK(ocaml_serde_sql_pg_array_decode(s, 0, &decoded));
  SERDE_ASSERT_OK(ocaml_serde_node_close(decoded));
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(s));

  /* Embedded NUL and nested object rejection in pg_array_encode */
  SERDE_ASSERT_OK(ocaml_serde_arr_append(arr, v_nul_str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_pg_array_encode(arr_n, 0, &s));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_pg_array_encode(arr_n, 1, &s));
  SERDE_ASSERT_OK(ocaml_serde_arr_remove(arr, 11u));
  SERDE_ASSERT_OK(ocaml_serde_arr_append(arr, v_obj));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_sql_pg_array_encode(arr_n, 0, &s));

  /* pg_array_decode edge cases & syntax error branches */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_pg_array_decode(NULL, 0, &decoded));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_pg_array_decode("{}", 0, NULL));
  SERDE_ASSERT_OK(ocaml_serde_sql_pg_array_decode("  {  }  ", 0, &decoded));
  SERDE_ASSERT_OK(ocaml_serde_node_close(decoded));
  SERDE_ASSERT_OK(ocaml_serde_sql_pg_array_decode("ARRAY [ ] ", 0, &decoded));
  SERDE_ASSERT_OK(ocaml_serde_node_close(decoded));
  SERDE_ASSERT_OK(ocaml_serde_sql_pg_array_decode(
      "ARRAY['o''hare'::text, 10::int4, t, f, -9x, +5, abc , 'end'::text]", 0,
      &decoded));
  SERDE_ASSERT_OK(ocaml_serde_node_close(decoded));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SQL_SYNTAX,
      ocaml_serde_sql_pg_array_decode("ARRAY['x'::int", 0, &decoded));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_pg_array_decode("arr", 0, &decoded));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_pg_array_decode("bad", 0, &decoded));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_pg_array_decode("ARRAY{}", 0, &decoded));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_pg_array_decode("{} extra", 0, &decoded));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_pg_array_decode("{\"unclosed", 0, &decoded));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_pg_array_decode("{\"esc\\", 0, &decoded));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SQL_SYNTAX,
      ocaml_serde_sql_pg_array_decode("ARRAY['unclosed", 0, &decoded));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_pg_array_decode("{,}", 0, &decoded));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_pg_array_decode("{abc", 0, &decoded));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_pg_array_decode("{a{b}", 0, &decoded));
  SERDE_ASSERT_OK(ocaml_serde_sql_pg_array_decode("ARRAY[1:bad]", 0, &decoded));
  SERDE_ASSERT_OK(ocaml_serde_node_close(decoded));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SQL_SYNTAX,
      ocaml_serde_sql_pg_array_decode("ARRAY['x':bad]", 0, &decoded));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SQL_SYNTAX,
      ocaml_serde_sql_pg_array_decode("ARRAY['x'::int", 0, &decoded));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SQL_SYNTAX,
      ocaml_serde_sql_pg_array_decode("{\"a\" \"b\"}", 0, &decoded));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SQL_SYNTAX,
      ocaml_serde_sql_pg_array_decode("{1} trailing", 0, &decoded));

  SERDE_ASSERT_OK(ocaml_serde_node_close(v_obj));
  SERDE_ASSERT_OK(ocaml_serde_node_close(v_nul_str));
  SERDE_ASSERT_OK(ocaml_serde_node_close(v_s4));
  SERDE_ASSERT_OK(ocaml_serde_node_close(v_s3));
  SERDE_ASSERT_OK(ocaml_serde_node_close(v_s2));
  SERDE_ASSERT_OK(ocaml_serde_node_close(v_s1));
  SERDE_ASSERT_OK(ocaml_serde_node_close(v_raw));
  SERDE_ASSERT_OK(ocaml_serde_node_close(v_i64));
  SERDE_ASSERT_OK(ocaml_serde_node_close(v_false));
  SERDE_ASSERT_OK(ocaml_serde_node_close(v_true));
  SERDE_ASSERT_OK(ocaml_serde_node_close(v_null));
  SERDE_ASSERT_OK(ocaml_serde_arr_close(arr));
  SERDE_ASSERT_OK(ocaml_serde_node_close(arr_n));
  return 0;
}

/**
 * @brief Exercises 5-dialect `CREATE TABLE` DDL synthesis and `CREATE TABLE`
 * SQL parser across all column types, constraints, and error branches.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_sql_ddl_emit_and_parse(void) {
  ocaml_serde_type_meta_t *tm = NULL;
  ocaml_serde_type_meta_t *skip_tm = NULL;
  ocaml_serde_type_meta_t *parsed_tm = NULL;
  ocaml_serde_field_spec_pod_t spec;
  char *ddl = NULL;
  char *tbl = NULL;
  char *pk = NULL;
  int d;

  /* Unsealed / empty / skipped DDL emit guards */
  SERDE_ASSERT_OK(ocaml_serde_type_meta_new("Users", 0u, 0, 0u, &tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_emit_create_table(0, NULL, "", 0, tm, &ddl));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_emit_create_table(0, "", NULL, 0, tm, &ddl));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_emit_create_table(0, "", "", 0, tm, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_emit_create_table(99, "", "", 0, tm, &ddl));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_emit_create_table(0, "", "", 0, NULL, &ddl));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_emit_create_table(0, "", "", 0, tm, &ddl));

  memset(&spec, 0, sizeof(spec));
  spec.fs_required = 1;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      tm, "code", "code_wire", "", "", "", OCAML_SERDE_FIELD_STRING, 0, 0u, 0u,
      0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "id64", "", "", "", "",
                                                  OCAML_SERDE_FIELD_INTEGER, 0,
                                                  0u, 8u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "id32", "", "", "", "",
                                                  OCAML_SERDE_FIELD_INTEGER, 0,
                                                  0u, 4u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "id128", "", "", "", "",
                                                  OCAML_SERDE_FIELD_INTEGER, 0,
                                                  0u, 16u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "amount", "", "", "", "",
                                                  OCAML_SERDE_FIELD_NUMBER, 0,
                                                  0u, 8u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "flag", "", "", "", "",
                                                  OCAML_SERDE_FIELD_BOOLEAN, 0,
                                                  0u, 0u, 0u, &spec));

  memset(&spec, 0, sizeof(spec));
  spec.fs_has_max_len = 1;
  spec.fs_max_len = 64;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "short_str", "", "", "",
                                                  "", OCAML_SERDE_FIELD_STRING,
                                                  0, 0u, 0u, 0u, &spec));
  spec.fs_max_len = 0;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "zero_max", "", "", "",
                                                  "", OCAML_SERDE_FIELD_STRING,
                                                  0, 0u, 0u, 0u, &spec));

  memset(&spec, 0, sizeof(spec));
  spec.fs_required = 1;
  spec.fs_nullable = 1;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "req_null", "", "", "",
                                                  "", OCAML_SERDE_FIELD_STRING,
                                                  0, 0u, 0u, 0u, &spec));

  memset(&spec, 0, sizeof(spec));
  spec.fs_nullable = 1;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "bio", "", "", "", "",
                                                  OCAML_SERDE_FIELD_STRING, 0,
                                                  0u, 0u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      tm, "arr_i", "", "", "", "", OCAML_SERDE_FIELD_ARRAY,
      OCAML_SERDE_FIELD_INTEGER, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      tm, "arr_f", "", "", "", "", OCAML_SERDE_FIELD_ARRAY,
      OCAML_SERDE_FIELD_NUMBER, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      tm, "arr_b", "", "", "", "", OCAML_SERDE_FIELD_ARRAY,
      OCAML_SERDE_FIELD_BOOLEAN, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      tm, "arr_s", "", "", "", "", OCAML_SERDE_FIELD_ARRAY,
      OCAML_SERDE_FIELD_STRING, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "meta_json", "", "", "",
                                                  "", OCAML_SERDE_FIELD_OBJECT,
                                                  0, 0u, 0u, 0u, &spec));

  memset(&spec, 0, sizeof(spec));
  spec.fs_skip_ser = 1;
  spec.fs_skip_de = 1;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "skipped_col", "", "", "",
                                                  "", OCAML_SERDE_FIELD_INTEGER,
                                                  0, 0u, 4u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_seal(tm, 0));

  for (d = 0; d <= 4; d++) {
    SERDE_ASSERT_OK(
        ocaml_serde_sql_emit_create_table(d, "", "code", 1, tm, &ddl));
    SERDE_ASSERT(strstr(ddl, "CREATE TABLE") != NULL);
    SERDE_ASSERT_OK(
        ocaml_serde_sql_parse_create_table(ddl, &tbl, &pk, &parsed_tm));
    SERDE_ASSERT(strcmp(tbl, "Users") == 0 && strcmp(pk, "code_wire") == 0);
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(tbl));
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(pk));
    SERDE_ASSERT_OK(ocaml_serde_type_meta_close(parsed_tm));
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(ddl));
  }
  SERDE_ASSERT_OK(
      ocaml_serde_sql_emit_create_table(0, "custom_tbl", "", 0, tm, &ddl));
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(ddl));

  /* Struct with all fields skipped -> CONSTRAINT_VIOLATION */
  SERDE_ASSERT_OK(ocaml_serde_type_meta_new("AllSkip", 0u, 0, 0u, &skip_tm));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      skip_tm, "only_skip", "", "", "", "", OCAML_SERDE_FIELD_INTEGER, 0, 0u,
      4u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_seal(skip_tm, 0));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_CONSTRAINT_VIOLATION,
      ocaml_serde_sql_emit_create_table(0, "t", "", 0, skip_tm, &ddl));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(skip_tm));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(tm));

  /* Rich SQL DDL parser coverage (comments, TEMP, TEMPORARY, IF NOT EXISTS,
   * schema.tbl, `[col]`, `"col"`, `` `col` ``, table constraints, untyped) */
  {
    char ddl_buf[1024];
    strcpy(ddl_buf,
           "-- header comment\n"
           "CREATE TEMPORARY TABLE IF NOT EXISTS \"pu\"\"b\".`orders_\"1` (\n"
           "  [order_id] SERIAL NOT NULL,\n"
           "  \"total\" DECIMAL(12, 2) DEFAULT '0.00',\n"
           "  `rate` FLOAT DEFAULT -1,\n"
           "  qty SMALLINT NOT DEFERRABLE,\n");
    strcat(ddl_buf, "  z0 VARCHAR(0) PRIMARY,\n"
                    "  untyped_col,\n"
                    "  short_t XY,\n"
                    "  bad_br TEXT[,\n"
                    "  bad_br2 TEXT[1],\n"
                    "  tags TEXT[],\n"
                    "  payload JSONB,\n");
    strcat(ddl_buf, "  CONSTRAINT pk_ord PRIMARY KEY ([order_id]),\n"
                    "  PRIMARY KEY (qty),\n"
                    "  PRIMARY,\n"
                    "  PRIMARY KEY,\n"
                    "  FOREIGN KEY (qty) REFERENCES other(id),\n"
                    "  UNIQUE (rate),\n"
                    "  CHECK (qty > 0)\n"
                    ");");
    SERDE_ASSERT_OK(
        ocaml_serde_sql_parse_create_table(ddl_buf, &tbl, &pk, &parsed_tm));
  }
  SERDE_ASSERT(strcmp(pk, "order_id") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(tbl));
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(pk));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(parsed_tm));

  SERDE_ASSERT_OK(ocaml_serde_sql_parse_create_table(
      "CREATE TEMP TABLE no_pk (a INT); -- eof", &tbl, &pk, &parsed_tm));
  SERDE_ASSERT(strcmp(pk, "") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(tbl));
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(pk));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table("CREATE TABLE x -- eof",
                                                      &tbl, &pk, &parsed_tm));

  SERDE_ASSERT_OK(ocaml_serde_sql_parse_create_table(
      "CREATE TABLE two_pk (a INT PRIMARY KEY, b INT PRIMARY KEY)", &tbl, &pk,
      &parsed_tm));
  SERDE_ASSERT(strcmp(pk, "a") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(tbl));
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(pk));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(parsed_tm));

  /* DDL syntax error branches */
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_sql_parse_create_table(NULL, &tbl, &pk, &parsed_tm));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_sql_parse_create_table("x", NULL, &pk, &parsed_tm));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_sql_parse_create_table("x", &tbl, NULL, &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_parse_create_table("x", &tbl, &pk, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table("-- eof_comment", &tbl,
                                                      &pk, &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table("CREATED TABLE x (a INT)",
                                                      &tbl, &pk, &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table("DROP TABLE x", &tbl, &pk,
                                                      &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table("CREATE INDEX x", &tbl,
                                                      &pk, &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table("CREATE TABLE IF x ()",
                                                      &tbl, &pk, &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table(
                       "CREATE TABLE IF NOT x ()", &tbl, &pk, &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table(
                       "CREATE TABLE \"unclosed ()", &tbl, &pk, &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table(
                       "CREATE TABLE [unclosed ()", &tbl, &pk, &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table("CREATE TABLE s. ()",
                                                      &tbl, &pk, &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table("CREATE TABLE ()", &tbl,
                                                      &pk, &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table("CREATE TABLE t", &tbl,
                                                      &pk, &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table("CREATE TABLE t (", &tbl,
                                                      &pk, &parsed_tm));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SQL_SYNTAX,
      ocaml_serde_sql_parse_create_table(
          "CREATE TABLE t (a TEXT DEFAULT 'unclosed", &tbl, &pk, &parsed_tm));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SQL_SYNTAX,
      ocaml_serde_sql_parse_create_table("CREATE TABLE t (CONSTRAINT , id INT)",
                                         &tbl, &pk, &parsed_tm));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SQL_SYNTAX,
      ocaml_serde_sql_parse_create_table(
          "CREATE TABLE t (id INT, PRIMARY KEY ())", &tbl, &pk, &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table("CREATE TABLE t (,)",
                                                      &tbl, &pk, &parsed_tm));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_DUPLICATE_KEY,
      ocaml_serde_sql_parse_create_table("CREATE TABLE t (id INT, id INT)",
                                         &tbl, &pk, &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table("CREATE TABLE t (id INT",
                                                      &tbl, &pk, &parsed_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_parse_create_table("CREATE TABLE t ()", &tbl,
                                                      &pk, &parsed_tm));
  return 0;
}

/**
 * @brief Exercises `ocaml_serde_sql_buf_*`, `cell_to_literal`,
 * `cell_of_literal`, and `buf_to_dom` / `buf_from_dom` across all cell kinds
 * and dialects.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_sql_buf_cells_literals_and_dom(void) {
  ocaml_serde_sql_buf_t *buf = NULL;
  ocaml_serde_sql_buf_t *dom_buf = NULL;
  ocaml_serde_node_t *dom = NULL;
  ocaml_serde_node_t *bad_dom = NULL;
  ocaml_serde_parse_opts_pod_t popts;
  ocaml_serde_parse_err_pod_t perr;
  ocaml_serde_i128_pod_t i128_v;
  ocaml_serde_i128_pod_t i128_out;
  ocaml_serde_decimal_pod_t dec_v;
  ocaml_serde_decimal_pod_t dec_out;
  double zero = 0.0;
  double f_out = 0.0;
  int64_t i_out = 0;
  int k_out = 0;
  uint8_t *b_out = NULL;
  size_t len_out = 0u;
  size_t nr = 0u;
  size_t nc = 0u;
  char *str = NULL;
  const uint8_t blob_b[3] = {0x00u, 0xABu, 0xFFu};
  const uint8_t nul_txt[2] = {'x', 0u};
  size_t col;

  /* Guards & 0-row allocation */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_new(1u, 0u, &buf));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_new(1u, 1u, NULL));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_new(0u, 2u, &buf));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_dims(buf, NULL, &nc));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_dims(buf, &nr, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_buf_dims(NULL, &nr, &nc));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_dims(buf, &nr, &nc));
  SERDE_ASSERT(nr == 0u && nc == 2u);
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_close(buf));

  /* Unnamed col 0 -> "col_0" in buf_to_dom */
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_new(1u, 1u, &buf));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_to_dom(buf, &dom));
  SERDE_ASSERT_OK(ocaml_serde_node_close(dom));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_close(buf));

  /* Populate 1x11 buffer with every cell kind */
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_new(1u, 11u, &buf));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_set_col_name(buf, 0u, ""));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_buf_set_col_name(NULL, 0u, "c"));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_sql_buf_set_col_name(buf, 99u, "c"));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_col_name(buf, 0u, "old_c0"));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_col_name(buf, 0u, "c_null"));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_get_col_name(buf, 0u, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_buf_get_col_name(NULL, 0u, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_sql_buf_get_col_name(buf, 99u, &str));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_get_col_name(buf, 0u, &str));
  SERDE_ASSERT(strcmp(str, "c_null") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));
  /* Unnamed column returns "" */
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_get_col_name(buf, 1u, &str));
  SERDE_ASSERT(strcmp(str, "") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));

  /* set_scalar / set_i128 / set_decimal / set_bytes guards & values */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_set_scalar(buf, 0u, 0u, 99, 0, 0.0));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
      ocaml_serde_sql_buf_set_scalar(buf, 0u, 0u, OCAML_SERDE_CELL_I32,
                                     ((int64_t)2147483647) + 10, 0.0));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
      ocaml_serde_sql_buf_set_scalar(buf, 0u, 0u, OCAML_SERDE_CELL_I32,
                                     -((int64_t)2147483647) - 10, 0.0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_sql_buf_set_scalar(
                       buf, 0u, 0u, OCAML_SERDE_CELL_F64, 0, zero / zero));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_sql_buf_set_scalar(
                       buf, 0u, 0u, OCAML_SERDE_CELL_F64, 0, 1.0 / zero));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_buf_set_scalar(NULL, 0u, 0u, 0, 0, 0.0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_sql_buf_set_scalar(buf, 9u, 0u, 0, 0, 0.0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_sql_buf_set_scalar(buf, 0u, 99u, 0, 0, 0.0));

  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
      buf, 0u, 0u, OCAML_SERDE_CELL_NULL, 0, 0.0));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
      buf, 0u, 1u, OCAML_SERDE_CELL_BOOL, 0, 0.0));
  SERDE_ASSERT_OK(
      ocaml_serde_sql_cell_to_literal(OCAML_SERDE_SQL_ODBC, buf, 0u, 1u, &str));
  SERDE_ASSERT(strcmp(str, "0") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_to_literal(OCAML_SERDE_SQL_POSTGRES, buf,
                                                  0u, 1u, &str));
  SERDE_ASSERT(strcmp(str, "FALSE") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
      buf, 0u, 1u, OCAML_SERDE_CELL_BOOL, 1, 0.0));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
      buf, 0u, 2u, OCAML_SERDE_CELL_I32, -7, 0.0));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(buf, 0u, 3u,
                                                 OCAML_SERDE_CELL_I64, 0, 0.0));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
      buf, 0u, 4u, OCAML_SERDE_CELL_U64, (int64_t)(~((uint64_t)0u)), 0.0));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
      buf, 0u, 5u, OCAML_SERDE_CELL_F64, 0, 12.5));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_set_i128(buf, 0u, 6u, NULL));
  i128_v.i128_low = 0u;
  i128_v.i128_high = -2;
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_i128(buf, 0u, 6u, &i128_v));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_set_decimal(buf, 0u, 7u, NULL));
  memset(&dec_v, 0, sizeof(dec_v));
  dec_v.dec_is_nan = 1;
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_sql_buf_set_decimal(buf, 0u, 7u, &dec_v));
  dec_v.dec_is_nan = 0;
  dec_v.dec_scale = -1;
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_sql_buf_set_decimal(buf, 0u, 7u, &dec_v));
  dec_v.dec_scale = 39;
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_sql_buf_set_decimal(buf, 0u, 7u, &dec_v));
  dec_v.dec_scale = 0;
  dec_v.dec_limbs[0] = 1000000000u;
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_sql_buf_set_decimal(buf, 0u, 7u, &dec_v));
  dec_v.dec_limbs[0] = 12345u;
  dec_v.dec_scale = 2;
  dec_v.dec_sign = 1;
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_decimal(buf, 0u, 7u, &dec_v));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_set_bytes(
                       buf, 0u, 8u, OCAML_SERDE_CELL_TEXT, NULL, 2u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_set_bytes(
                       buf, 0u, 8u, OCAML_SERDE_CELL_I64, blob_b, 3u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_buf_set_bytes(
                       NULL, 0u, 8u, OCAML_SERDE_CELL_TEXT, blob_b, 3u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_sql_buf_set_bytes(
                       buf, 9u, 8u, OCAML_SERDE_CELL_TEXT, blob_b, 3u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_sql_buf_set_bytes(
                       buf, 0u, 99u, OCAML_SERDE_CELL_TEXT, blob_b, 3u));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
      buf, 0u, 8u, OCAML_SERDE_CELL_TEXT, NULL, 0u));

  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
      buf, 0u, 8u, OCAML_SERDE_CELL_TEXT, (const uint8_t *)"o'hare", 6u));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
      buf, 0u, 9u, OCAML_SERDE_CELL_BLOB, blob_b, 3u));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
      buf, 0u, 10u, OCAML_SERDE_CELL_JSON, (const uint8_t *)"{\"k\":1}", 7u));

  /* get_cell & cell_to_literal across dialects */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_get_cell(buf, 0u, 0u, NULL, &i_out,
                                                &f_out, &i128_out, &dec_out,
                                                &b_out, &len_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_get_cell(buf, 0u, 0u, &k_out, NULL,
                                                &f_out, &i128_out, &dec_out,
                                                &b_out, &len_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_get_cell(buf, 0u, 0u, &k_out, &i_out,
                                                NULL, &i128_out, &dec_out,
                                                &b_out, &len_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_get_cell(buf, 0u, 0u, &k_out, &i_out,
                                                &f_out, NULL, &dec_out, &b_out,
                                                &len_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_get_cell(buf, 0u, 0u, &k_out, &i_out,
                                                &f_out, &i128_out, NULL, &b_out,
                                                &len_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_get_cell(buf, 0u, 0u, &k_out, &i_out,
                                                &f_out, &i128_out, &dec_out,
                                                NULL, &len_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_get_cell(buf, 0u, 0u, &k_out, &i_out,
                                                &f_out, &i128_out, &dec_out,
                                                &b_out, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_buf_get_cell(NULL, 0u, 0u, &k_out, &i_out,
                                                &f_out, &i128_out, &dec_out,
                                                &b_out, &len_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_sql_buf_get_cell(buf, 5u, 0u, &k_out, &i_out,
                                                &f_out, &i128_out, &dec_out,
                                                &b_out, &len_out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_sql_buf_get_cell(buf, 0u, 99u, &k_out, &i_out,
                                                &f_out, &i128_out, &dec_out,
                                                &b_out, &len_out));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_cell_to_literal(0, buf, 0u, 0u, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_cell_to_literal(99, buf, 0u, 0u, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_cell_to_literal(0, NULL, 0u, 0u, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_sql_cell_to_literal(0, buf, 5u, 0u, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_sql_cell_to_literal(0, buf, 0u, 99u, &str));

  for (col = 0u; col < 11u; col++) {
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_get_cell(buf, 0u, col, &k_out, &i_out,
                                                 &f_out, &i128_out, &dec_out,
                                                 &b_out, &len_out));
    SERDE_ASSERT_OK(ocaml_serde_free_cstring((char *)b_out));
    SERDE_ASSERT_OK(ocaml_serde_sql_cell_to_literal(OCAML_SERDE_SQL_SQLITE, buf,
                                                    0u, col, &str));
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));
    SERDE_ASSERT_OK(ocaml_serde_sql_cell_to_literal(OCAML_SERDE_SQL_POSTGRES,
                                                    buf, 0u, col, &str));
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));
  }

  /* Decimal scale=0, neg-zero, scale=37 & embedded NUL in TEXT literal */
  memset(&dec_v, 0, sizeof(dec_v));
  dec_v.dec_sign = 1;
  dec_v.dec_scale = 37;
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_decimal(buf, 0u, 7u, &dec_v));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_to_literal(0, buf, 0u, 7u, &str));
  SERDE_ASSERT(strcmp(str, "0") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));
  memset(&dec_v, 0, sizeof(dec_v));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_decimal(buf, 0u, 7u, &dec_v));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_to_literal(0, buf, 0u, 7u, &str));
  SERDE_ASSERT(strcmp(str, "0") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));
  dec_v.dec_limbs[0] = 42u;
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_decimal(buf, 0u, 7u, &dec_v));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_to_literal(0, buf, 0u, 7u, &str));
  SERDE_ASSERT(strcmp(str, "42") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));
  dec_v.dec_limbs[0] = 5u;
  dec_v.dec_scale = 3;
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_decimal(buf, 0u, 7u, &dec_v));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_to_literal(0, buf, 0u, 7u, &str));
  SERDE_ASSERT(strcmp(str, "0.005") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));

  /* buf_to_dom (before & after malformed JSON test) */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_to_dom(buf, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_buf_to_dom(NULL, &dom));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_to_dom(buf, &dom));
  SERDE_ASSERT_OK(ocaml_serde_node_close(dom));

  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
      buf, 0u, 10u, OCAML_SERDE_CELL_JSON, (const uint8_t *)"{bad", 4u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_sql_buf_to_dom(buf, &dom));

  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
      buf, 0u, 8u, OCAML_SERDE_CELL_TEXT, nul_txt, 2u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_to_literal(0, buf, 0u, 8u, &str));

  /* cell_of_literal branches */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_cell_of_literal(0, NULL, buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_cell_of_literal(99, "1", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_cell_of_literal(0, "1", NULL, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_sql_cell_of_literal(0, "1", buf, 9u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_sql_cell_of_literal(0, "1", buf, 0u, 99u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "   ", buf, 0u, 0u));

  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(0, " NULL ", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(0, "true", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(0, "FALSE", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(0, "X'0a1B'", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(0, "x'01'", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(1, "'\\xCAFE'", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(1, "'\\X01'", buf, 0u, 0u));
  SERDE_ASSERT_OK(
      ocaml_serde_sql_cell_of_literal(1, "E'\\xDEAD'", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(1, "e'\\X01'", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "X'", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "Xabc", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "X'01a", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "E'abc'", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "X123", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "X'12", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(1, "'\\x12", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(1, "E'abc'", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(1, "E'\\x12", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "X'ABC'", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "X'ZZ'", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "X'+0'", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "X':0'", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "X'[0'", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "X'g0'", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "X'0+'", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(0, "''", buf, 0u, 0u));
  SERDE_ASSERT_OK(
      ocaml_serde_sql_cell_of_literal(0, "'it''s ok'", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "'", buf, 0u, 0u));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SQL_SYNTAX,
      ocaml_serde_sql_cell_of_literal(0, "'unclosed", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "'''", buf, 0u, 0u));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SQL_SYNTAX,
      ocaml_serde_sql_cell_of_literal(0, "'bad'quote'", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(0, "+0.05", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(0, "-0012.340", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "-.", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "1.2.3", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "1./", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "1.2x", buf, 0u, 0u));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
      ocaml_serde_sql_cell_of_literal(
          0, "1234567890123456789012345678901234567.89", buf, 0u, 0u));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
      ocaml_serde_sql_cell_of_literal(
          0, "0.0000000000000000000000000000000000000", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(0, "1.5e2", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(0, "1.5E2", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "e5", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "1e2x", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(0, "-99", buf, 0u, 0u));
  SERDE_ASSERT_OK(
      ocaml_serde_sql_cell_of_literal(0, "18446744073709551610", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(
      0, "340282366920938463463374607431768211450", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_cell_of_literal(
      0, "-34028236692093846346337460743176821145", buf, 0u, 0u));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
      ocaml_serde_sql_cell_of_literal(
          0, "999999999999999999999999999999999999999999999999", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "{}", buf, 0u, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_cell_of_literal(0, "not_sql", buf, 0u, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_close(buf));

  /* buf_from_dom (>8 inferred columns + explicit CSV + error guards) */
  memset(&popts, 0, sizeof(popts));
  {
    const char *rows_json =
        "[{\"c1\":null,\"c2\":true,\"c3\":1,\"c4\":18446744073709551610,"
        "\"c5\":340282366920938463463374607431768211450,"
        "\"c5b\":-34028236692093846346337460743176821145,\"c6\":1.5,"
        "\"c7\":\"s\",\"c8\":[1],\"c9\":{\"k\":2}},{\"c1\":2,\"c2\":false}]";
    SERDE_ASSERT_OK(ocaml_serde_json_parse_slice(
        (const uint8_t *)rows_json, strlen(rows_json), &popts, &dom, &perr));
  }
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_from_dom(dom, NULL, &dom_buf));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_from_dom(dom, "", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_buf_from_dom(NULL, "", &dom_buf));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_from_dom(dom, "c1, ,c2", &dom_buf));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_from_dom(dom, "", &dom_buf));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_close(dom_buf));
  SERDE_ASSERT_OK(
      ocaml_serde_sql_buf_from_dom(dom, " c1 , c7 , missing ", &dom_buf));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_close(dom_buf));
  SERDE_ASSERT_OK(ocaml_serde_node_close(dom));

  SERDE_ASSERT_OK(ocaml_serde_node_new_object(&bad_dom));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_sql_buf_from_dom(bad_dom, "", &dom_buf));
  SERDE_ASSERT_OK(ocaml_serde_node_close(bad_dom));

  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice((const uint8_t *)"[1]", 3u,
                                               &popts, &bad_dom, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_sql_buf_from_dom(bad_dom, "", &dom_buf));
  SERDE_ASSERT_OK(ocaml_serde_node_close(bad_dom));

  SERDE_ASSERT_OK(ocaml_serde_json_parse_slice((const uint8_t *)"[]", 2u,
                                               &popts, &bad_dom, &perr));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_buf_from_dom(bad_dom, "", &dom_buf));
  SERDE_ASSERT_OK(ocaml_serde_node_close(bad_dom));
  return 0;
}

/**
 * @brief Exercises `hydrate_c_inst`, `dehydrate_c_inst`, and 5-dialect
 * `sql_build_dml` (`SELECT`, batched `INSERT`, dirty-mask `UPDATE`, `UPSERT`,
 * and `IN (...)` including empty `1 = 0`).
 * @return `0` on success, `1` on assertion failure.
 */
static int test_sql_c_inst_hydration_and_dml(void) {
  ocaml_serde_type_meta_t *tm = NULL;
  ocaml_serde_type_meta_t *unsealed = NULL;
  ocaml_serde_sql_buf_t *buf = NULL;
  ocaml_serde_sql_buf_t *empty_buf = NULL;
  ocaml_serde_sql_buf_t *dehyd_buf = NULL;
  ocaml_serde_c_inst_t *inst = NULL;
  ocaml_serde_field_spec_pod_t spec;
  char *sql = NULL;
  int64_t iv = 0;
  int bv = 0;
  int d;

  SERDE_ASSERT_OK(ocaml_serde_type_meta_new("Unsealed", 0u, 0, 0u, &unsealed));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_new("ItemRow", 0u, 0, 0u, &tm));
  memset(&spec, 0, sizeof(spec));
  spec.fs_required = 1;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "id", "item_id", "", "",
                                                  "", OCAML_SERDE_FIELD_INTEGER,
                                                  0, 0u, 8u, 0u, &spec));
  memset(&spec, 0, sizeof(spec));
  spec.fs_nullable = 1;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "label", "", "", "", "",
                                                  OCAML_SERDE_FIELD_STRING, 0,
                                                  0u, 0u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "enabled", "", "", "", "",
                                                  OCAML_SERDE_FIELD_BOOLEAN, 0,
                                                  0u, 0u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      tm, "tags", "", "", "", "", OCAML_SERDE_FIELD_ARRAY,
      OCAML_SERDE_FIELD_INTEGER, 0u, 0u, 0u, &spec));
  memset(&spec, 0, sizeof(spec));
  spec.fs_skip_de = 1;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      tm, "skip_de_only", "", "", "", "", OCAML_SERDE_FIELD_INTEGER, 0, 0u, 4u,
      0u, &spec));
  memset(&spec, 0, sizeof(spec));
  spec.fs_skip_ser = 1;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      tm, "skip_ser_only", "", "", "", "", OCAML_SERDE_FIELD_INTEGER, 0, 0u, 4u,
      0u, &spec));
  memset(&spec, 0, sizeof(spec));
  spec.fs_skip_de = 1;
  spec.fs_skip_ser = 1;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "ignored", "", "", "", "",
                                                  OCAML_SERDE_FIELD_INTEGER, 0,
                                                  0u, 4u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_alias(tm, 1u, "lbl_alias"));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_seal(tm, 0));

  /* Cardinality, bounds, missing field, and type-mismatch guards */
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_new(0u, 1u, &empty_buf));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_hydrate_c_inst(tm, empty_buf, 0u, 1, NULL));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_CLOSED_HANDLE,
      ocaml_serde_sql_hydrate_c_inst(NULL, empty_buf, 0u, 1, &inst));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_hydrate_c_inst(tm, NULL, 0u, 1, &inst));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_sql_hydrate_c_inst(unsealed, empty_buf, 0u, 0, &inst));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_CARDINALITY,
                   ocaml_serde_sql_hydrate_c_inst(tm, empty_buf, 0u, 1, &inst));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_sql_hydrate_c_inst(tm, empty_buf, 0u, 0, &inst));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_close(empty_buf));

  SERDE_ASSERT_OK(ocaml_serde_sql_buf_new(2u, 4u, &buf));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_CARDINALITY,
                   ocaml_serde_sql_hydrate_c_inst(tm, buf, 0u, 1, &inst));
  /* Missing required `item_id` column */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_MISSING_FIELD,
                   ocaml_serde_sql_hydrate_c_inst(tm, buf, 0u, 0, &inst));

  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_col_name(buf, 0u, "item_id"));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_col_name(buf, 1u, "lbl_alias"));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_col_name(buf, 2u, "enabled"));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_col_name(buf, 3u, "tags"));
  /* NULL in required `item_id` -> MISSING_FIELD */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_MISSING_FIELD,
                   ocaml_serde_sql_hydrate_c_inst(tm, buf, 0u, 0, &inst));

  /* Wrong cell kind for integer -> TYPE_MISMATCH */
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
      buf, 0u, 0u, OCAML_SERDE_CELL_TEXT, (const uint8_t *)"bad", 3u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_sql_hydrate_c_inst(tm, buf, 0u, 0, &inst));

  /* Row 0: PG array wire + SQLite integer boolean; Row 1: JSON array wire */
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(buf, 0u, 0u,
                                                 OCAML_SERDE_CELL_I64, 7, 0.0));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
      buf, 0u, 1u, OCAML_SERDE_CELL_TEXT, (const uint8_t *)"widget", 6u));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(buf, 0u, 2u,
                                                 OCAML_SERDE_CELL_I32, 1, 0.0));
  SERDE_ASSERT_OK(
      ocaml_serde_sql_buf_set_bytes(buf, 0u, 3u, OCAML_SERDE_CELL_SCALAR_ARRAY,
                                    (const uint8_t *)"{10,20}", 7u));

  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(buf, 1u, 0u,
                                                 OCAML_SERDE_CELL_I64, 8, 0.0));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
      buf, 1u, 3u, OCAML_SERDE_CELL_TEXT, (const uint8_t *)"[30,40]", 7u));

  SERDE_ASSERT_OK(ocaml_serde_sql_hydrate_c_inst(tm, buf, 0u, 0, &inst));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_get_i64(inst, "id", &iv));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_get_bool(inst, "enabled", &bv));
  SERDE_ASSERT(iv == 7 && bv == 1);

  /* dehydrate_c_inst */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_dehydrate_c_inst(NULL, buf, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_sql_dehydrate_c_inst(inst, NULL, 0u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_sql_dehydrate_c_inst(inst, buf, 9u));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_new(1u, 1u, &dehyd_buf));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_dehydrate_c_inst(inst, dehyd_buf, 0u));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_close(dehyd_buf));

  SERDE_ASSERT_OK(ocaml_serde_sql_buf_new(2u, 5u, &dehyd_buf));
  SERDE_ASSERT_OK(ocaml_serde_sql_dehydrate_c_inst(inst, dehyd_buf, 0u));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_close(inst));

  SERDE_ASSERT_OK(ocaml_serde_sql_hydrate_c_inst(tm, buf, 1u, 0, &inst));
  SERDE_ASSERT_OK(ocaml_serde_sql_dehydrate_c_inst(inst, dehyd_buf, 1u));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_close(inst));

  /* Malformed JSON/PG array wire -> TYPE_MISMATCH / SQL_SYNTAX */
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
      buf, 1u, 3u, OCAML_SERDE_CELL_TEXT, (const uint8_t *)"[bad", 4u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_sql_hydrate_c_inst(tm, buf, 1u, 0, &inst));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
      buf, 1u, 3u, OCAML_SERDE_CELL_TEXT, (const uint8_t *)"[1]", 3u));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
      buf, 1u, 3u, OCAML_SERDE_CELL_SCALAR_ARRAY, (const uint8_t *)"{bad", 4u));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SQL_SYNTAX,
                   ocaml_serde_sql_hydrate_c_inst(tm, buf, 1u, 0, &inst));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(buf, 1u, 3u,
                                                 OCAML_SERDE_CELL_I64, 1, 0.0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_sql_hydrate_c_inst(tm, buf, 1u, 0, &inst));

  /* Extended hydration matrix: static NULL wire_name, default_val, required+
   * nullable, OBJECT, NUMBER (F64/DECIMAL/I32/I64/mismatch), BOOLEAN (I64/BOOL/
   * mismatch), INTEGER (I32/U64/I128), STRING mismatch */
  {
    struct sub_kv {
      int64_t k;
    };
    static const struct cdd_field_info k_sub_f[1] = {{"k",
                                                      NULL,
                                                      "int64_t",
                                                      NULL,
                                                      CDD_FIELD_KIND_INTEGER,
                                                      0u,
                                                      8u,
                                                      0u,
                                                      0u,
                                                      1,
                                                      0,
                                                      NULL,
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
    static const struct cdd_type_info k_sub_ti = {
        "SubKv", sizeof(struct sub_kv), 0, k_sub_f, 1u, 0u};
    ocaml_serde_type_meta_t *sub_tm = NULL;
    ocaml_serde_type_meta_t *rich_tm = NULL;
    ocaml_serde_sql_buf_t *rbuf = NULL;
    ocaml_serde_i128_pod_t i128_c;
    ocaml_serde_decimal_pod_t dec_c;
    char *sub_ddl = NULL;
    cdd_c_error_t reg_rc = cdd_reflect_register_type(&k_sub_ti);
    SERDE_ASSERT(reg_rc == CDD_C_SUCCESS);
    SERDE_ASSERT_OK(
        ocaml_serde_type_meta_from_c((uintptr_t)&k_sub_ti, "", &sub_tm));
    SERDE_ASSERT_OK(ocaml_serde_sql_emit_create_table(0, "sub_t", "k", 0,
                                                      sub_tm, &sub_ddl));
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(sub_ddl));

    SERDE_ASSERT_OK(ocaml_serde_sql_buf_new(1u, 1u, &rbuf));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_col_name(rbuf, 0u, "k"));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
        rbuf, 0u, 0u, OCAML_SERDE_CELL_I32, 9, 0.0));
    SERDE_ASSERT_OK(ocaml_serde_sql_hydrate_c_inst(sub_tm, rbuf, 0u, 1, &inst));
    SERDE_ASSERT_OK(ocaml_serde_sql_dehydrate_c_inst(inst, rbuf, 0u));
    SERDE_ASSERT_OK(ocaml_serde_c_inst_close(inst));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_close(rbuf));
    SERDE_ASSERT_OK(ocaml_serde_type_meta_close(sub_tm));

    SERDE_ASSERT_OK(ocaml_serde_type_meta_new("RichHyd", 0u, 0, 0u, &rich_tm));
    memset(&spec, 0, sizeof(spec));
    spec.fs_required = 1;
    SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
        rich_tm, "def_req", "", "", "", "5", OCAML_SERDE_FIELD_INTEGER, 0, 0u,
        8u, 0u, &spec));
    spec.fs_nullable = 1;
    SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
        rich_tm, "req_nullable", "", "", "", "", OCAML_SERDE_FIELD_STRING, 0,
        0u, 0u, 0u, &spec));
    memset(&spec, 0, sizeof(spec));
    spec.fs_nullable = 1;
    SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
        rich_tm, "iv", "", "", "", "", OCAML_SERDE_FIELD_INTEGER, 0, 0u, 8u, 0u,
        &spec));
    SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
        rich_tm, "fv", "", "", "", "", OCAML_SERDE_FIELD_NUMBER, 0, 0u, 8u, 0u,
        &spec));
    SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
        rich_tm, "bv", "", "", "", "", OCAML_SERDE_FIELD_BOOLEAN, 0, 0u, 0u, 0u,
        &spec));
    SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
        rich_tm, "sv", "", "", "", "", OCAML_SERDE_FIELD_STRING, 0, 0u, 0u, 0u,
        &spec));
    SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
        rich_tm, "sub", "", "", "SubKv", "", OCAML_SERDE_FIELD_OBJECT, 0, 0u,
        0u, 0u, &spec));
    SERDE_ASSERT_OK(ocaml_serde_type_meta_seal(rich_tm, 0));

    SERDE_ASSERT_OK(ocaml_serde_sql_buf_new(1u, 6u, &rbuf));
    /* Absent `req_nullable` column (required + nullable) succeeds cleanly */
    SERDE_ASSERT_OK(
        ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst));
    SERDE_ASSERT_OK(ocaml_serde_c_inst_close(inst));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_col_name(rbuf, 0u, "req_nullable"));
    /* OOM sweep over NULL `req_nullable` cell (`cdd_json_value_init_null`) */
    {
      int32_t hstep;
      for (hstep = 1; hstep <= 24; hstep++) {
        ocaml_serde_error_t hrc;
        SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(hstep));
        hrc = ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst);
        SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(0));
        if (hrc == OCAML_SERDE_OK) {
          SERDE_ASSERT_OK(ocaml_serde_c_inst_close(inst));
          break;
        }
        SERDE_ASSERT(hrc == OCAML_SERDE_ERROR_MEMORY);
      }
    }
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_col_name(rbuf, 1u, "iv"));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_col_name(rbuf, 2u, "fv"));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_col_name(rbuf, 3u, "bv"));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_col_name(rbuf, 4u, "sv"));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_col_name(rbuf, 5u, "sub"));

    /* U64 + F64 + I64(0) bool + JSON obj */
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
        rbuf, 0u, 1u, OCAML_SERDE_CELL_U64, 12, 0.0));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
        rbuf, 0u, 2u, OCAML_SERDE_CELL_F64, 0, 2.5));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
        rbuf, 0u, 3u, OCAML_SERDE_CELL_I64, 0, 0.0));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
        rbuf, 0u, 5u, OCAML_SERDE_CELL_JSON, (const uint8_t *)"{\"k\":7}", 7u));
    SERDE_ASSERT_OK(
        ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst));
    SERDE_ASSERT_OK(ocaml_serde_c_inst_close(inst));
    {
      int step;
      for (step = 1; step <= 32; step++) {
        ocaml_serde_error_t orc;
        SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(step));
        orc = ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst);
        SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(0));
        if (orc == OCAML_SERDE_OK) {
          SERDE_ASSERT_OK(ocaml_serde_c_inst_close(inst));
          break;
        }
        SERDE_ASSERT(orc == OCAML_SERDE_ERROR_MEMORY);
      }
    }

    /* I128 + DECIMAL + BOOL + TEXT obj */
    i128_c.i128_low = 33u;
    i128_c.i128_high = 0;
    memset(&dec_c, 0, sizeof(dec_c));
    dec_c.dec_limbs[0] = 25u;
    dec_c.dec_scale = 1;
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_i128(rbuf, 0u, 1u, &i128_c));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_decimal(rbuf, 0u, 2u, &dec_c));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
        rbuf, 0u, 3u, OCAML_SERDE_CELL_BOOL, 1, 0.0));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
        rbuf, 0u, 5u, OCAML_SERDE_CELL_TEXT, (const uint8_t *)"{\"k\":8}", 7u));
    SERDE_ASSERT_OK(
        ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst));
    SERDE_ASSERT_OK(ocaml_serde_c_inst_close(inst));
    {
      int step;
      for (step = 1; step <= 32; step++) {
        ocaml_serde_error_t orc;
        SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(step));
        orc = ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst);
        SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(0));
        if (orc == OCAML_SERDE_OK) {
          SERDE_ASSERT_OK(ocaml_serde_c_inst_close(inst));
          break;
        }
        SERDE_ASSERT(orc == OCAML_SERDE_ERROR_MEMORY);
      }
    }

    /* NUMBER from I32 and I64 */
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
        rbuf, 0u, 2u, OCAML_SERDE_CELL_I32, 4, 0.0));
    SERDE_ASSERT_OK(
        ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst));
    SERDE_ASSERT_OK(ocaml_serde_c_inst_close(inst));
    {
      int step;
      for (step = 1; step <= 32; step++) {
        ocaml_serde_error_t orc;
        SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(step));
        orc = ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst);
        SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(0));
        if (orc == OCAML_SERDE_OK) {
          SERDE_ASSERT_OK(ocaml_serde_c_inst_close(inst));
          break;
        }
        SERDE_ASSERT(orc == OCAML_SERDE_ERROR_MEMORY);
      }
    }
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
        rbuf, 0u, 2u, OCAML_SERDE_CELL_I64, 5, 0.0));
    SERDE_ASSERT_OK(
        ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst));
    SERDE_ASSERT_OK(ocaml_serde_c_inst_close(inst));
    {
      int step;
      for (step = 1; step <= 32; step++) {
        ocaml_serde_error_t orc;
        SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(step));
        orc = ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst);
        SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(0));
        if (orc == OCAML_SERDE_OK) {
          SERDE_ASSERT_OK(ocaml_serde_c_inst_close(inst));
          break;
        }
        SERDE_ASSERT(orc == OCAML_SERDE_ERROR_MEMORY);
      }
    }

    /* Type mismatch matrix on NUMBER, BOOLEAN, STRING, and OBJECT */
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
        rbuf, 0u, 2u, OCAML_SERDE_CELL_TEXT, (const uint8_t *)"bad", 3u));
    SERDE_ASSERT_ERR(
        OCAML_SERDE_ERROR_TYPE_MISMATCH,
        ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
        rbuf, 0u, 2u, OCAML_SERDE_CELL_F64, 0, 1.0));

    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
        rbuf, 0u, 3u, OCAML_SERDE_CELL_TEXT, (const uint8_t *)"bad", 3u));
    SERDE_ASSERT_ERR(
        OCAML_SERDE_ERROR_TYPE_MISMATCH,
        ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
        rbuf, 0u, 3u, OCAML_SERDE_CELL_BOOL, 1, 0.0));

    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
        rbuf, 0u, 4u, OCAML_SERDE_CELL_I64, 1, 0.0));
    SERDE_ASSERT_ERR(
        OCAML_SERDE_ERROR_TYPE_MISMATCH,
        ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
        rbuf, 0u, 4u, OCAML_SERDE_CELL_NULL, 0, 0.0));

    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
        rbuf, 0u, 5u, OCAML_SERDE_CELL_TEXT, (const uint8_t *)"{bad", 4u));
    SERDE_ASSERT_ERR(
        OCAML_SERDE_ERROR_TYPE_MISMATCH,
        ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_bytes(
        rbuf, 0u, 5u, OCAML_SERDE_CELL_TEXT, (const uint8_t *)"[1]", 3u));
    SERDE_ASSERT_ERR(
        OCAML_SERDE_ERROR_TYPE_MISMATCH,
        ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst));
    SERDE_ASSERT_OK(ocaml_serde_sql_buf_set_scalar(
        rbuf, 0u, 5u, OCAML_SERDE_CELL_I64, 1, 0.0));
    SERDE_ASSERT_ERR(
        OCAML_SERDE_ERROR_TYPE_MISMATCH,
        ocaml_serde_sql_hydrate_c_inst(rich_tm, rbuf, 0u, 1, &inst));

    SERDE_ASSERT_OK(ocaml_serde_sql_buf_close(rbuf));
    SERDE_ASSERT_OK(ocaml_serde_type_meta_close(rich_tm));
    reg_rc = cdd_reflect_clear_registry();
    SERDE_ASSERT(reg_rc == CDD_C_SUCCESS);
  }

  SERDE_ASSERT_OK(ocaml_serde_sql_buf_close(dehyd_buf));
  SERDE_ASSERT_OK(ocaml_serde_sql_buf_close(buf));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(tm));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(unsealed));

  /* 5-dialect sql_build_dml */
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_sql_build_dml(0, 0, NULL, "a", "", 1u, -1, &sql));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_sql_build_dml(0, 0, "t", NULL, "", 1u, -1, &sql));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_sql_build_dml(0, 0, "t", "a", NULL, 1u, -1, &sql));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_build_dml(0, 0, "t", "a", "", 1u, -1, NULL));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_sql_build_dml(0, -1, "t", "a", "", 1u, -1, &sql));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_build_dml(0, 9, "t", "a", "", 1u, -1, &sql));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_sql_build_dml(99, 0, "t", "a", "", 1u, -1, &sql));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_build_dml(0, 0, "", "a", "", 1u, -1, &sql));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_build_dml(0, 0, "t", "", "", 1u, -1, &sql));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_build_dml(0, 1, "t", "a", "", 0u, -1, &sql));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_build_dml(0, 2, "t", "a", "", 1u, -1, &sql));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_sql_build_dml(0, 2, "t", "id,a", "id", 1u, 0, &sql));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_build_dml(0, 3, "t", "a", "", 1u, -1, &sql));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_sql_build_dml(0, 3, "t", "a", "a", 0u, -1, &sql));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_sql_build_dml(0, 4, "", "", "", 1u, -1, &sql));

  for (d = 0; d <= 4; d++) {
    /* SELECT without & with PK */
    SERDE_ASSERT_OK(ocaml_serde_sql_build_dml(d, 0, "users", "id,name,age", "",
                                              1u, -1, &sql));
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(sql));
    SERDE_ASSERT_OK(ocaml_serde_sql_build_dml(d, 0, "users", "id,name,age",
                                              "id", 1u, -1, &sql));
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(sql));

    /* Batched multi-row INSERT */
    SERDE_ASSERT_OK(ocaml_serde_sql_build_dml(d, 1, "users", "id,name", "id",
                                              2u, -1, &sql));
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(sql));

    /* Partial & full dirty-mask UPDATE */
    SERDE_ASSERT_OK(ocaml_serde_sql_build_dml(d, 2, "users", "id,name,age",
                                              "id", 1u, 6, &sql));
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(sql));
    SERDE_ASSERT_OK(ocaml_serde_sql_build_dml(d, 2, "users", "id,name,age",
                                              "id", 1u, -1, &sql));
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(sql));

    /* UPSERT (both multi-col DO UPDATE and PK-only DO NOTHING / self-set) */
    SERDE_ASSERT_OK(ocaml_serde_sql_build_dml(d, 3, "users", "id,name,age",
                                              "id", 2u, -1, &sql));
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(sql));
    SERDE_ASSERT_OK(
        ocaml_serde_sql_build_dml(d, 3, "users", "id", "id", 1u, -1, &sql));
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(sql));

    /* IN (...) non-empty & 0-element `1 = 0` */
    SERDE_ASSERT_OK(
        ocaml_serde_sql_build_dml(d, 4, "", "", "id", 3u, -1, &sql));
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(sql));
    SERDE_ASSERT_OK(
        ocaml_serde_sql_build_dml(d, 4, "", "", "id", 0u, -1, &sql));
    SERDE_ASSERT(strcmp(sql, "1 = 0") == 0);
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(sql));
  }
  return 0;
}

/**
 * @brief Main test runner for `test_c_sql_serde`.
 * @return `0` when all tests pass and `0` blocks remain live.
 */
int main(void) {
  int64_t live = -1;
  printf("=== Suite: test_c_sql_serde ===\n");
  SERDE_RUN_TEST(test_sql_ident_placeholder_and_pg_array);
  SERDE_RUN_TEST(test_sql_ddl_emit_and_parse);
  SERDE_RUN_TEST(test_sql_buf_cells_literals_and_dom);
  SERDE_RUN_TEST(test_sql_c_inst_hydration_and_dml);
  SERDE_ASSERT_OK(ocaml_serde_test_reset_alloc(&live));
  SERDE_ASSERT(live == 0);
  return 0;
}
