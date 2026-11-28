/**
 * @file test_c_case_enum_and_reflect.c
 * @module ocaml_serde_c_tests
 * @brief Exhaustive ISO C89 unit tests for all 10 `@serde` case transformation
 * rules, dynamic & static `cdd_enum_info` resolution, and `cdd_type_info`
 * `c_inst_*` struct reflection across JSON, DOM, form-urlencoded, CLI, and
 * RFC 7396/6902 patching.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
#include "test_c_common.h"
/* clang-format on */

/** @brief Static C enum descriptor used to test `ocaml_serde_enum_meta_from_c`.
 */
static const struct cdd_enum_variant_info k_static_vars[2] = {
    {"ROLE_ADMIN", "admin", 10, 0, 0, NULL, 0u},
    {"ROLE_GUEST", "ROLE_GUEST", 20, 0, 0, NULL, 0u}};

/** @brief Static C enum descriptor with a `NULL` `wire_name` fallback. */
static const struct cdd_enum_variant_info k_null_wire_vars[1] = {
    {"RAW_FALLBACK", NULL, 30, 0, 0, NULL, 0u}};

/** @brief Static `cdd_enum_info` table for `NullWireEnum`. */
static const struct cdd_enum_info k_null_wire_enum = {"NullWireEnum",
                                                      k_null_wire_vars, 1u, -1};

/** @brief Static `cdd_enum_info` table for `StaticRole`. */
static const struct cdd_enum_info k_static_enum = {"StaticRole", k_static_vars,
                                                   2u, -1};

/** @brief Concrete C89 struct used to test explicit-layout `from_c` &
 * `from_ptr`. */
struct sample_point {
  /** @brief X coordinate. */
  int64_t x;
  /** @brief Y coordinate. */
  double y;
};

/** @brief Static field descriptors for `struct sample_point`. */
static const struct cdd_field_info k_point_fields[2] = {
    {"x",
     "x",
     "int64_t",
     NULL,
     CDD_FIELD_KIND_INTEGER,
     offsetof(struct sample_point, x),
     sizeof(int64_t),
     0u,
     0u,
     1,
     0,
     "x",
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
     0},
    {"y",
     "y",
     "double",
     NULL,
     CDD_FIELD_KIND_NUMBER,
     offsetof(struct sample_point, y),
     sizeof(double),
     0u,
     0u,
     1,
     0,
     "y",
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

/** @brief Static `cdd_type_info` descriptor for `struct sample_point`. */
static const struct cdd_type_info k_point_type = {
    "sample_point", sizeof(struct sample_point), 0, k_point_fields, 2u, 0u};

/**
 * @brief Exercises all 10 `CddSerdeCaseRule` transformations and `str_replace`.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_case_rules_and_replace(void) {
  static const char *const k_names[10] = {"none",
                                          "lowercase",
                                          "UPPERCASE",
                                          "PascalCase",
                                          "camelCase",
                                          "snake_case",
                                          "SCREAMING_SNAKE_CASE",
                                          "kebab-case",
                                          "SCREAMING-KEBAB-CASE",
                                          "Train-Case"};
  int i;
  int rule = -1;
  const char *canon = NULL;
  char *out = NULL;

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_case_parse(NULL, &rule));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_case_parse("snake_case", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_case_parse("not_a_rule", &rule));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_case_to_string(-1, &canon));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_case_to_string(99, &canon));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_case_to_string(0, NULL));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_case_transform(NULL, 0, &out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_case_transform("id", 0, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_case_transform("id", -1, &out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_case_transform("id", 99, &out));

  for (i = 0; i < 10; i++) {
    SERDE_ASSERT_OK(ocaml_serde_case_parse(k_names[i], &rule));
    SERDE_ASSERT(rule == i);
    SERDE_ASSERT_OK(ocaml_serde_case_to_string(rule, &canon));
    SERDE_ASSERT(canon != NULL && canon[0] != '\0');
    SERDE_ASSERT_OK(ocaml_serde_case_transform("userProfileId", rule, &out));
    SERDE_ASSERT(out != NULL && out[0] != '\0');
    SERDE_ASSERT_OK(ocaml_serde_free_cstring(out));
  }

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_str_replace(NULL, "a", "b", &out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_str_replace("abc", NULL, "b", &out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_str_replace("abc", "", "b", &out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_str_replace("abc", "a", NULL, &out));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_str_replace("abc", "a", "b", NULL));
  SERDE_ASSERT_OK(ocaml_serde_str_replace("foo__bar__baz", "__", ".", &out));
  SERDE_ASSERT(strcmp(out, "foo.bar.baz") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(out));
  return 0;
}

/**
 * @brief Exercises dynamic and static `ocaml_serde_enum_meta_t` builders,
 * aliases, `case_insensitive` matching, `skip`, and `@serde(other)` fallback.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_enum_meta_engine(void) {
  ocaml_serde_enum_meta_t *em = NULL;
  ocaml_serde_enum_meta_t *closed_em = NULL;
  ocaml_serde_enum_meta_t *static_em = NULL;
  char *wire = NULL;
  int32_t tag = 0;
  int matched_other = 0;
  size_t count = 0u;
  int is_skip = 0;
  cdd_c_error_t crc;

  /* Guard checks */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_meta_new(NULL, 0, &em));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_meta_new("", 0, &em));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_meta_new("E", 0, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_meta_new("E", -1, &em));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_meta_new("E", 99, &em));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_enum_meta_add_variant(NULL, "A", "", 0, 0, 0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_enum_meta_add_alias(NULL, 0u, "a"));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_enum_meta_seal(NULL, 0));

  /* Empty enum seal error */
  SERDE_ASSERT_OK(
      ocaml_serde_enum_meta_new("EmptyE", OCAML_SERDE_CASE_SNAKE_CASE, &em));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_meta_seal(em, 0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_to_wire(em, 0, &wire));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_of_wire(em, "a", 0, &tag, &matched_other));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_enum_variant_info(em, 0u, &count, &wire, &tag, &is_skip));
  SERDE_ASSERT_OK(ocaml_serde_enum_meta_close(em));

  /* Open enum (>4 variants for capacity doubling + aliases + skip + other) */
  SERDE_ASSERT_OK(
      ocaml_serde_enum_meta_new("Status", OCAML_SERDE_CASE_SNAKE_CASE, &em));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_meta_add_variant(em, "", "", 0, 0, 0));
  SERDE_ASSERT_OK(
      ocaml_serde_enum_meta_add_variant(em, "InProgress", "", 1, 0, 0));
  SERDE_ASSERT_OK(
      ocaml_serde_enum_meta_add_variant(em, "Completed", "done", 2, 0, 0));
  SERDE_ASSERT_OK(
      ocaml_serde_enum_meta_add_variant(em, "InternalSkip", "", 3, 1, 0));
  SERDE_ASSERT_OK(
      ocaml_serde_enum_meta_add_variant(em, "QueuedItem", "v1-item", 4, 0, 0));
  SERDE_ASSERT_OK(
      ocaml_serde_enum_meta_add_variant(em, "UnknownFallback", "", 99, 0, 1));
  SERDE_ASSERT_OK(
      ocaml_serde_enum_meta_add_variant(em, "SecondOther", "", 100, 0, 1));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_meta_add_alias(em, 0u, ""));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_enum_meta_add_alias(em, 99u, "x"));
  SERDE_ASSERT_OK(ocaml_serde_enum_meta_add_alias(em, 0u, "running"));
  SERDE_ASSERT_OK(ocaml_serde_enum_meta_add_alias(em, 0u, "active_now"));
  SERDE_ASSERT_OK(ocaml_serde_enum_meta_add_alias(em, 2u, "skip_alias"));

  crc = cdd_reflect_register_type(&k_point_type);
  SERDE_ASSERT(crc == CDD_C_SUCCESS);
  crc = cdd_reflect_register_enum(&k_static_enum);
  SERDE_ASSERT(crc == CDD_C_SUCCESS);
  SERDE_ASSERT_OK(ocaml_serde_enum_meta_seal(em, 1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_meta_seal(em, 0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_meta_add_variant(em, "Late", "", 5, 0, 0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_meta_add_alias(em, 0u, "late"));

  /* to_wire / of_wire / variant_info */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_to_wire(em, 1, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_enum_to_wire(NULL, 1, &wire));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_SKIPPED_VARIANT,
                   ocaml_serde_enum_to_wire(em, 3, &wire));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_UNKNOWN_VARIANT,
                   ocaml_serde_enum_to_wire(em, 777, &wire));
  SERDE_ASSERT_OK(ocaml_serde_enum_to_wire(em, 1, &wire));
  SERDE_ASSERT(strcmp(wire, "in_progress") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(wire));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_of_wire(em, NULL, 0, &tag, &matched_other));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_of_wire(em, "a", 0, NULL, &matched_other));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_of_wire(em, "a", 0, &tag, NULL));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_CLOSED_HANDLE,
      ocaml_serde_enum_of_wire(NULL, "done", 0, &tag, &matched_other));
  SERDE_ASSERT_OK(
      ocaml_serde_enum_of_wire(em, "done", 0, &tag, &matched_other));
  SERDE_ASSERT(tag == 2 && matched_other == 0);
  SERDE_ASSERT_OK(
      ocaml_serde_enum_of_wire(em, "V1-ITEM", 1, &tag, &matched_other));
  SERDE_ASSERT(tag == 4 && matched_other == 0);
  SERDE_ASSERT_OK(
      ocaml_serde_enum_of_wire(em, "done_extra", 1, &tag, &matched_other));
  SERDE_ASSERT(tag == 99 && matched_other == 1);
  SERDE_ASSERT_OK(ocaml_serde_enum_of_wire(em, "in", 1, &tag, &matched_other));
  SERDE_ASSERT(tag == 99 && matched_other == 1);
  SERDE_ASSERT_OK(
      ocaml_serde_enum_of_wire(em, "active_now", 0, &tag, &matched_other));
  SERDE_ASSERT(tag == 1 && matched_other == 0);
  SERDE_ASSERT_OK(
      ocaml_serde_enum_of_wire(em, "IN_PROGRESS", 1, &tag, &matched_other));
  SERDE_ASSERT(tag == 1 && matched_other == 0);
  SERDE_ASSERT_OK(
      ocaml_serde_enum_of_wire(em, "RUNNING", 1, &tag, &matched_other));
  SERDE_ASSERT(tag == 1 && matched_other == 0);

  /* Skipped variant errors on exact wire, alias, and case-insensitive */
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SKIPPED_VARIANT,
      ocaml_serde_enum_of_wire(em, "internal_skip", 0, &tag, &matched_other));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SKIPPED_VARIANT,
      ocaml_serde_enum_of_wire(em, "skip_alias", 0, &tag, &matched_other));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SKIPPED_VARIANT,
      ocaml_serde_enum_of_wire(em, "INTERNAL_SKIP", 1, &tag, &matched_other));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_SKIPPED_VARIANT,
      ocaml_serde_enum_of_wire(em, "SKIP_ALIAS", 1, &tag, &matched_other));

  /* @serde(other) fallback */
  SERDE_ASSERT_OK(
      ocaml_serde_enum_of_wire(em, "brand_new_v2", 1, &tag, &matched_other));
  SERDE_ASSERT(tag == 99 && matched_other == 1);

  /* Closed enum without @serde(other) -> UNKNOWN_VARIANT */
  SERDE_ASSERT_OK(
      ocaml_serde_enum_meta_new("ClosedE", OCAML_SERDE_CASE_NONE, &closed_em));
  SERDE_ASSERT_OK(
      ocaml_serde_enum_meta_add_variant(closed_em, "OnlyOne", "", 7, 0, 0));
  SERDE_ASSERT_OK(ocaml_serde_enum_meta_seal(closed_em, 0));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_UNKNOWN_VARIANT,
      ocaml_serde_enum_of_wire(closed_em, "Other", 0, &tag, &matched_other));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_UNKNOWN_VARIANT,
      ocaml_serde_enum_of_wire(closed_em, "Other", 1, &tag, &matched_other));
  SERDE_ASSERT_OK(ocaml_serde_enum_meta_close(closed_em));

  /* variant_info */
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_enum_variant_info(em, 0u, NULL, &wire, &tag, &is_skip));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_enum_variant_info(em, 0u, &count, NULL, &tag, &is_skip));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_enum_variant_info(em, 0u, &count, &wire, NULL, &is_skip));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_enum_variant_info(em, 0u, &count, &wire, &tag, NULL));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_CLOSED_HANDLE,
      ocaml_serde_enum_variant_info(NULL, 0u, &count, &wire, &tag, &is_skip));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
      ocaml_serde_enum_variant_info(em, 50u, &count, &wire, &tag, &is_skip));
  SERDE_ASSERT_OK(
      ocaml_serde_enum_variant_info(em, 1u, &count, &wire, &tag, &is_skip));
  SERDE_ASSERT(count == 6u && strcmp(wire, "done") == 0 && tag == 2);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(wire));
  SERDE_ASSERT_OK(ocaml_serde_enum_meta_close(em));

  /* Static C enum descriptor via pointer and global registry */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_meta_from_c(0u, "x", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_meta_from_c(0u, NULL, &static_em));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_enum_meta_from_c(0u, "", &static_em));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_enum_meta_from_c(0u, "MissingRole", &static_em));
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_MEMORY,
      ocaml_serde_enum_meta_from_c((uintptr_t)&k_static_enum, "", &static_em));
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(0));
  SERDE_ASSERT_OK(
      ocaml_serde_enum_meta_from_c((uintptr_t)&k_static_enum, "", &static_em));
  SERDE_ASSERT_OK(ocaml_serde_enum_to_wire(static_em, 20, &wire));
  SERDE_ASSERT(strcmp(wire, "ROLE_GUEST") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(wire));
  SERDE_ASSERT_OK(ocaml_serde_enum_meta_close(static_em));

  SERDE_ASSERT_OK(ocaml_serde_enum_meta_from_c((uintptr_t)&k_null_wire_enum, "",
                                               &static_em));
  SERDE_ASSERT_OK(ocaml_serde_enum_to_wire(static_em, 30, &wire));
  SERDE_ASSERT(strcmp(wire, "RAW_FALLBACK") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(wire));
  SERDE_ASSERT_OK(ocaml_serde_enum_of_wire(static_em, "RAW_FALLBACK", 0, &tag,
                                           &matched_other));
  SERDE_ASSERT(tag == 30);
  SERDE_ASSERT_OK(ocaml_serde_enum_of_wire(static_em, "raw_fallback", 1, &tag,
                                           &matched_other));
  SERDE_ASSERT(tag == 30);
  SERDE_ASSERT_OK(ocaml_serde_enum_variant_info(static_em, 0u, &count, &wire,
                                                &tag, &is_skip));
  SERDE_ASSERT(strcmp(wire, "RAW_FALLBACK") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(wire));
  SERDE_ASSERT_OK(ocaml_serde_enum_meta_close(static_em));
  {
    static const struct cdd_enum_info k_bad_other = {"BadOther",
                                                     k_null_wire_vars, 1u, 5};
    SERDE_ASSERT_OK(
        ocaml_serde_enum_meta_from_c((uintptr_t)&k_bad_other, "", &static_em));
    SERDE_ASSERT_ERR(
        OCAML_SERDE_ERROR_UNKNOWN_VARIANT,
        ocaml_serde_enum_of_wire(static_em, "nope", 0, &tag, &matched_other));
    SERDE_ASSERT_OK(ocaml_serde_enum_meta_close(static_em));
  }

  SERDE_ASSERT_OK(ocaml_serde_enum_meta_from_c(0u, "StaticRole", &static_em));
  SERDE_ASSERT_OK(ocaml_serde_enum_meta_close(static_em));
  crc = cdd_reflect_clear_registry();
  SERDE_ASSERT(crc == CDD_C_SUCCESS);
  return 0;
}

/**
 * @brief Exercises `ocaml_serde_type_meta_*` and `ocaml_serde_c_inst_*` across
 * all field widths, unions, nested structs, arrays, validation, JSON/DOM/form/
 * CLI serde, and RFC 7396/6902 patching.
 * @return `0` on success, `1` on assertion failure.
 */
static int test_c_struct_reflection_and_serde(void) {
  ocaml_serde_type_meta_t *tm = NULL;
  ocaml_serde_type_meta_t *un_tm = NULL;
  ocaml_serde_type_meta_t *dup_tm = NULL;
  ocaml_serde_type_meta_t *pt_tm = NULL;
  ocaml_serde_c_inst_t *inst = NULL;
  ocaml_serde_c_inst_t *copy = NULL;
  ocaml_serde_c_inst_t *other_inst = NULL;
  ocaml_serde_c_inst_t *ro_pt = NULL;
  ocaml_serde_node_t *dom = NULL;
  ocaml_serde_node_t *bad_dom = NULL;
  ocaml_serde_field_spec_pod_t spec;
  struct sample_point raw_pt;
  char *str = NULL;
  size_t sz = 0u;
  size_t nf = 0u;
  uintptr_t ptr = 0u;
  int64_t iv = 0;
  int bv = 0;
  double dv = 0.0;
  double zero = 0.0;
  int is_null = 0;
  int eq = 0;
  cdd_c_error_t crc;

  /* Guard checks & field layout width matrix */
  memset(&spec, 0, sizeof(spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_new(NULL, 0u, 0, 0u, &tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_new("", 0u, 0, 0u, &tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_new("X", 0u, 0, 0u, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_type_meta_add_field(NULL, "a", "", "", "", "", 1,
                                                   0, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_type_meta_add_alias(NULL, 0u, "a"));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_type_meta_seal(NULL, 0));

  /* Empty struct seal + manual explicit layout struct (boolean/object widths)
   */
  SERDE_ASSERT_OK(ocaml_serde_type_meta_new("EmptyS", 0u, 0, 0u, &un_tm));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_seal(un_tm, 0));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(un_tm));

  SERDE_ASSERT_OK(ocaml_serde_type_meta_new("ManualS", 32u, 0, 0u, &un_tm));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(un_tm, "b1", "", "", "", "",
                                                  OCAML_SERDE_FIELD_BOOLEAN, 0,
                                                  0u, 1u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(un_tm, "b4", "", "", "", "",
                                                  OCAML_SERDE_FIELD_BOOLEAN, 0,
                                                  4u, sizeof(int), 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(un_tm, "b8", "", "", "", "",
                                                  OCAML_SERDE_FIELD_BOOLEAN, 0,
                                                  8u, 8u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      un_tm, "sub", "", "", "sample_point", "", OCAML_SERDE_FIELD_OBJECT, 0,
      16u, sizeof(struct sample_point), 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_add_field(
                       un_tm, "bad_b", "", "", "", "",
                       OCAML_SERDE_FIELD_BOOLEAN, 0, 0u, 3u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_seal(un_tm, 0));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(un_tm));

  /* Auto-layout union with array & scalar */
  memset(&spec, 0, sizeof(spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_new("SampleUnion", 0u, 1, 0u, &un_tm));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(un_tm, "f32", "", "", "", "",
                                                  OCAML_SERDE_FIELD_NUMBER, 0,
                                                  0u, 4u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      un_tm, "items", "", "", "", "", OCAML_SERDE_FIELD_ARRAY,
      OCAML_SERDE_FIELD_INTEGER, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      un_tm, "items2", "", "", "", "", OCAML_SERDE_FIELD_ARRAY,
      OCAML_SERDE_FIELD_INTEGER, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(un_tm, "num", "", "", "", "",
                                                  OCAML_SERDE_FIELD_INTEGER, 0,
                                                  0u, 16u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_seal(un_tm, 0));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(un_tm));

  /* Duplicate key detection on seal (both wire_name and field name + skip) */
  SERDE_ASSERT_OK(ocaml_serde_type_meta_new("DupName", 0u, 0, 0u, &dup_tm));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(dup_tm, "a", "w1", "", "", "",
                                                  OCAML_SERDE_FIELD_INTEGER, 0,
                                                  0u, 4u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(dup_tm, "a", "w2", "", "", "",
                                                  OCAML_SERDE_FIELD_INTEGER, 0,
                                                  0u, 4u, 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_DUPLICATE_KEY,
                   ocaml_serde_type_meta_seal(dup_tm, 0));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(dup_tm));

  SERDE_ASSERT_OK(ocaml_serde_type_meta_new("DupStruct", 0u, 0, 0u, &dup_tm));
  spec.fs_skip_ser = 1;
  spec.fs_skip_de = 1;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      dup_tm, "sk0", "same_w", "", "", "", OCAML_SERDE_FIELD_INTEGER, 0, 0u, 4u,
      0u, &spec));
  memset(&spec, 0, sizeof(spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(dup_tm, "a", "same_w", "", "",
                                                  "", OCAML_SERDE_FIELD_INTEGER,
                                                  0, 0u, 4u, 0u, &spec));
  spec.fs_skip_ser = 1;
  spec.fs_skip_de = 1;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      dup_tm, "sk1", "same_w", "", "", "", OCAML_SERDE_FIELD_INTEGER, 0, 0u, 4u,
      0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      dup_tm, "sk2", "same_w", "", "", "", OCAML_SERDE_FIELD_INTEGER, 0, 0u, 4u,
      0u, &spec));
  memset(&spec, 0, sizeof(spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(dup_tm, "b", "same_w", "", "",
                                                  "", OCAML_SERDE_FIELD_INTEGER,
                                                  0, 0u, 2u, 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_DUPLICATE_KEY,
                   ocaml_serde_type_meta_seal(dup_tm, 0));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(dup_tm));

  /* Full dynamic struct covering all integer/float widths & constraints */
  SERDE_ASSERT_OK(ocaml_serde_type_meta_new("Account", 0u, 0, 0u, &tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_info(tm, &str, &sz, &nf));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_json_schema(tm, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_new(tm, &inst));

  /* Invalid widths & nested array rejection */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_add_field(tm, NULL, "", "", "", "", 1,
                                                   0, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_add_field(tm, "", "", "", "", "", 1, 0,
                                                   0u, 0u, 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_add_field(tm, "x", NULL, "", "", "", 1,
                                                   0, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_add_field(tm, "x", "", NULL, "", "", 1,
                                                   0, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_add_field(tm, "x", "", "", NULL, "", 1,
                                                   0, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_add_field(tm, "x", "", "", "", NULL, 1,
                                                   0, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_add_field(tm, "x", "", "", "", "", 1,
                                                   0, 0u, 0u, 0u, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_add_field(tm, "bad_i", "", "", "", "",
                                                   OCAML_SERDE_FIELD_INTEGER, 0,
                                                   0u, 3u, 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_add_field(tm, "bad_f", "", "", "", "",
                                                   OCAML_SERDE_FIELD_NUMBER, 0,
                                                   0u, 2u, 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_add_field(tm, "bad_k", "", "", "", "",
                                                   99, 0, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_add_field(
                       tm, "bad_a", "", "", "", "", OCAML_SERDE_FIELD_ARRAY,
                       OCAML_SERDE_FIELD_ARRAY, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_add_field(tm, "bad_ae", "", "", "", "",
                                                   OCAML_SERDE_FIELD_ARRAY, 99,
                                                   0u, 0u, 0u, &spec));

  memset(&spec, 0, sizeof(spec));
  spec.fs_required = 1;
  spec.fs_has_min = 1;
  spec.fs_min_val = 1.0;
  spec.fs_has_max = 1;
  spec.fs_max_val = 1000.0;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      tm, "id", "id", "id", "", "10", OCAML_SERDE_FIELD_INTEGER, 0, 0u, 8u, 0u,
      &spec));

  memset(&spec, 0, sizeof(spec));
  spec.fs_nullable = 1;
  spec.fs_has_min_len = 1;
  spec.fs_min_len = 2;
  spec.fs_has_max_len = 1;
  spec.fs_max_len = 32;
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      tm, "name", "username", "", "", "anon", OCAML_SERDE_FIELD_STRING, 0, 0u,
      0u, 0u, &spec));

  memset(&spec, 0, sizeof(spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "active", "", "", "", "",
                                                  OCAML_SERDE_FIELD_BOOLEAN, 0,
                                                  0u, 0u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "score", "", "", "", "",
                                                  OCAML_SERDE_FIELD_NUMBER, 0,
                                                  0u, 8u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(tm, "tiny", "", "", "", "",
                                                  OCAML_SERDE_FIELD_INTEGER, 0,
                                                  0u, 1u, 0u, &spec));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_field(
      tm, "role_tag", "", "", "StaticRole", "", OCAML_SERDE_FIELD_ENUM, 0, 0u,
      0u, 0u, &spec));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_add_alias(tm, 0u, ""));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_OUT_OF_BOUNDS,
                   ocaml_serde_type_meta_add_alias(tm, 99u, "x"));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_alias(tm, 1u, "login"));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_add_alias(tm, 1u, "handle"));

  /* Seal first locally, then re-seal with register_globally = 0, OOM, and 1 */
  SERDE_ASSERT_OK(ocaml_serde_type_meta_seal(tm, 0));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_seal(tm, 0));
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_MEMORY, ocaml_serde_type_meta_seal(tm, 1));
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(0));

  crc = cdd_reflect_register_enum(&k_static_enum);
  SERDE_ASSERT(crc == CDD_C_SUCCESS);
  crc = cdd_reflect_register_type(&k_point_type);
  SERDE_ASSERT(crc == CDD_C_SUCCESS);

  SERDE_ASSERT_OK(ocaml_serde_type_meta_seal(tm, 1));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_seal(tm, 1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_BORROWED_IMMUTABLE,
                   ocaml_serde_type_meta_add_field(tm, "late", "", "", "", "",
                                                   1, 0, 0u, 0u, 0u, &spec));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_BORROWED_IMMUTABLE,
                   ocaml_serde_type_meta_add_alias(tm, 0u, "late"));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_info(tm, NULL, &sz, &nf));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_info(tm, &str, NULL, &nf));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_info(tm, &str, &sz, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_type_meta_info(NULL, &str, &sz, &nf));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_info(tm, &str, &sz, &nf));
  SERDE_ASSERT(strcmp(str, "Account") == 0 && nf == 6u && sz >= 32u);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_json_schema(tm, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_type_meta_json_schema(NULL, &str));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_json_schema(tm, &str));
  SERDE_ASSERT(strstr(str, "\"username\"") != NULL);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));

  /* c_inst lifecycle, getters/setters, validation */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_new(tm, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_new(NULL, &inst));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_new(tm, &inst));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_as_ptr(inst, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_as_ptr(NULL, &ptr));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_as_ptr(inst, &ptr));
  SERDE_ASSERT(ptr != 0u);

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_get_i64(inst, NULL, &iv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_get_i64(inst, "", &iv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_get_i64(inst, "id", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_get_i64(NULL, "id", &iv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_c_inst_get_i64(inst, "name", &iv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_set_i64(inst, NULL, 1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_set_i64(inst, "", 1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_set_i64(NULL, "id", 1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_c_inst_set_i64(inst, "name", 1));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_set_i64(inst, "id", 42));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_get_i64(inst, "id", &iv));
  SERDE_ASSERT(iv == 42);
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_c_inst_get_i64(inst, "nope", &iv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_c_inst_set_i64(inst, "nope", 1));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_get_bool(inst, NULL, &bv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_get_bool(inst, "", &bv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_get_bool(inst, "active", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_get_bool(NULL, "active", &bv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_c_inst_get_bool(inst, "name", &bv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_set_bool(inst, NULL, 1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_set_bool(inst, "", 1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_set_bool(NULL, "active", 1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_c_inst_set_bool(inst, "name", 1));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_set_bool(inst, "active", 0));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_set_bool(inst, "active", 1));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_get_bool(inst, "active", &bv));
  SERDE_ASSERT(bv == 1);
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_c_inst_get_bool(inst, "nope", &bv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_c_inst_set_bool(inst, "nope", 1));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_get_double(inst, NULL, &dv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_get_double(inst, "", &dv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_get_double(inst, "score", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_get_double(NULL, "score", &dv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_c_inst_get_double(inst, "name", &dv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_set_double(inst, NULL, 1.0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_set_double(inst, "", 1.0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_c_inst_set_double(inst, "score", zero / zero));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NUMERIC_OVERFLOW,
                   ocaml_serde_c_inst_set_double(inst, "score", 1.0 / zero));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_set_double(NULL, "score", 1.0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_c_inst_set_double(inst, "name", 1.0));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_set_double(inst, "score", 98.5));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_get_double(inst, "score", &dv));
  SERDE_ASSERT(dv == 98.5);
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_c_inst_get_double(inst, "nope", &dv));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_c_inst_set_double(inst, "nope", 1.0));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_get_string(inst, NULL, &is_null, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_get_string(inst, "", &is_null, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_get_string(inst, "name", NULL, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_get_string(inst, "name", &is_null, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_get_string(NULL, "name", &is_null, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_c_inst_get_string(inst, "id", &is_null, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_set_string(inst, NULL, 0, "a"));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_set_string(inst, "", 0, "a"));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_set_string(inst, "name", 0, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_set_string(NULL, "name", 0, "a"));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_c_inst_set_string(inst, "id", 0, "a"));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_set_string(inst, "name", 1, ""));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_get_string(inst, "name", &is_null, &str));
  SERDE_ASSERT(is_null == 1);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));

  SERDE_ASSERT_OK(ocaml_serde_c_inst_set_string(inst, "name", 0, "alice"));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_get_string(inst, "name", &is_null, &str));
  SERDE_ASSERT(is_null == 0 && strcmp(str, "alice") == 0);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_c_inst_get_string(inst, "nope", &is_null, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_c_inst_set_string(inst, "nope", 0, "x"));

  SERDE_ASSERT_OK(ocaml_serde_c_inst_set_i64(inst, "role_tag", 10));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_validate(inst));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_set_i64(inst, "id", 0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CONSTRAINT_VIOLATION,
                   ocaml_serde_c_inst_validate(inst));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_set_i64(inst, "id", 42));

  /* deepcopy, equals, DOM/JSON/form/CLI serde, diff_merge, apply_patch */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_deepcopy(inst, NULL));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_deepcopy(inst, &copy));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_equals(inst, copy, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_equals(NULL, copy, &eq));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_equals(inst, copy, &eq));
  SERDE_ASSERT(eq == 1);

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_to_dom(inst, NULL));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_to_dom(inst, &dom));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_from_dom(tm, dom, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_from_dom(NULL, dom, &other_inst));
  SERDE_ASSERT_OK(ocaml_serde_node_new_object(&bad_dom));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CONSTRAINT_VIOLATION,
                   ocaml_serde_c_inst_from_dom(tm, bad_dom, &other_inst));
  SERDE_ASSERT_OK(ocaml_serde_node_close(bad_dom));
  SERDE_ASSERT_OK(ocaml_serde_node_new_i64(5, &bad_dom));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_c_inst_from_dom(tm, bad_dom, &other_inst));
  SERDE_ASSERT_OK(ocaml_serde_node_close(bad_dom));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_from_dom(tm, dom, &other_inst));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_close(other_inst));
  SERDE_ASSERT_OK(ocaml_serde_node_close(dom));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_serialize(inst, 0, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_serialize(inst, -1, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_serialize(inst, 2, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_serialize(NULL, 0, &str));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_serialize(inst, 0, &str));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_deserialize(tm, 0, str, &other_inst));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_close(other_inst));
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));

  SERDE_ASSERT_OK(ocaml_serde_c_inst_serialize(inst, 1, &str));
  SERDE_ASSERT(strstr(str, "username=alice") != NULL);
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_deserialize(
      tm, 1,
      "id=42&username=alice&active=true&score=98.5&tiny=0&role_tag=admin",
      &other_inst));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_close(other_inst));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_deserialize(tm, 0, NULL, &other_inst));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_deserialize(tm, 0, "{}", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_deserialize(tm, -1, "{}", &other_inst));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_deserialize(tm, 3, "{}", &other_inst));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_deserialize(NULL, 0, "{}", &other_inst));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_c_inst_deserialize(tm, 0, "{bad", &other_inst));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_deserialize(tm, 2, "", &other_inst));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_close(other_inst));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_c_inst_deserialize(tm, 2, "--id", &other_inst));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_deserialize(
      tm, 2, "--id\r\n77\n\n--username\nbob", &other_inst));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_get_i64(other_inst, "id", &iv));
  SERDE_ASSERT(iv == 77);

  /* diff_merge & apply_patch */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_diff_merge(inst, other_inst, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_diff_merge(NULL, other_inst, &str));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_diff_merge(inst, other_inst, &str));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_apply_patch(copy, 0, str));
  SERDE_ASSERT_OK(ocaml_serde_free_cstring(str));

  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_apply_patch(copy, 0, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_apply_patch(copy, -1, "{}"));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_CLOSED_HANDLE,
                   ocaml_serde_c_inst_apply_patch(NULL, 0, "{}"));

  SERDE_ASSERT_OK(ocaml_serde_c_inst_apply_patch(
      copy, 1, "[{\"op\":\"replace\",\"path\":\"/id\",\"value\":88}]"));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_PATCH_TEST_FAILED,
      ocaml_serde_c_inst_apply_patch(
          copy, 1, "[{\"op\":\"test\",\"path\":\"/id\",\"value\":999}]"));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_c_inst_apply_patch(copy, 0, "{bad"));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_PARSE,
                   ocaml_serde_c_inst_apply_patch(copy, 1, "{bad"));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_apply_patch(copy, 2, "{}"));

  /* Static C struct import & read-only borrow guards */
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_from_c(0u, "x", NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_from_c(0u, NULL, &pt_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_type_meta_from_c(0u, "", &pt_tm));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_NOT_FOUND,
                   ocaml_serde_type_meta_from_c(0u, "MissingType", &pt_tm));
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_MEMORY,
                   ocaml_serde_type_meta_from_c(0u, "sample_point", &pt_tm));
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(2));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_MEMORY,
                   ocaml_serde_type_meta_from_c(0u, "sample_point", &pt_tm));
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(0));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_from_c(0u, "sample_point", &pt_tm));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(pt_tm));
  SERDE_ASSERT_OK(
      ocaml_serde_type_meta_from_c((uintptr_t)&k_point_type, "", &pt_tm));
  raw_pt.x = 5;
  raw_pt.y = 2.5;
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_INVALID_ARGUMENT,
      ocaml_serde_c_inst_from_ptr(pt_tm, (uintptr_t)&raw_pt, 0, 0, NULL));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                   ocaml_serde_c_inst_from_ptr(pt_tm, 0u, 0, 0, &ro_pt));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_CLOSED_HANDLE,
      ocaml_serde_c_inst_from_ptr(NULL, (uintptr_t)&raw_pt, 0, 0, &ro_pt));
  {
    ocaml_serde_type_meta_t *un_s = NULL;
    ocaml_serde_c_inst_t *rw_pt = NULL;
    void *owned_pt_mem = NULL;
    SERDE_ASSERT_OK(ocaml_serde_type_meta_new("UnsealedS", 8u, 0, 0u, &un_s));
    SERDE_ASSERT_ERR(
        OCAML_SERDE_ERROR_INVALID_ARGUMENT,
        ocaml_serde_c_inst_from_ptr(un_s, (uintptr_t)&raw_pt, 0, 0, &ro_pt));
    SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                     ocaml_serde_c_inst_from_dom(un_s, NULL, &ro_pt));
    SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_INVALID_ARGUMENT,
                     ocaml_serde_c_inst_deserialize(un_s, 0, "{}", &ro_pt));
    SERDE_ASSERT_OK(ocaml_serde_type_meta_close(un_s));

    SERDE_ASSERT_OK(
        ocaml_serde_c_inst_from_ptr(pt_tm, (uintptr_t)&raw_pt, 0, 1, &rw_pt));
    SERDE_ASSERT_OK(ocaml_serde_c_inst_close(rw_pt));
    SERDE_ASSERT_OK(
        ocaml_serde_calloc(sizeof(struct sample_point), &owned_pt_mem));
    SERDE_ASSERT_OK(ocaml_serde_c_inst_from_ptr(pt_tm, (uintptr_t)owned_pt_mem,
                                                1, 0, &rw_pt));
    SERDE_ASSERT_OK(ocaml_serde_c_inst_close(rw_pt));

    /* Same name, different size -> TYPE_MISMATCH in equals and diff_merge */
    SERDE_ASSERT_OK(
        ocaml_serde_type_meta_new("sample_point", 8u, 0, 0u, &un_s));
    SERDE_ASSERT_OK(ocaml_serde_type_meta_seal(un_s, 0));
    SERDE_ASSERT_OK(
        ocaml_serde_c_inst_from_ptr(un_s, (uintptr_t)&raw_pt, 0, 0, &rw_pt));
    SERDE_ASSERT_OK(
        ocaml_serde_c_inst_from_ptr(pt_tm, (uintptr_t)&raw_pt, 0, 0, &ro_pt));
    SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                     ocaml_serde_c_inst_equals(ro_pt, rw_pt, &eq));
    SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                     ocaml_serde_c_inst_diff_merge(ro_pt, rw_pt, &str));
    SERDE_ASSERT_OK(ocaml_serde_c_inst_close(ro_pt));
    SERDE_ASSERT_OK(ocaml_serde_c_inst_close(rw_pt));
    SERDE_ASSERT_OK(ocaml_serde_type_meta_close(un_s));
  }
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(1));
  SERDE_ASSERT_ERR(
      OCAML_SERDE_ERROR_MEMORY,
      ocaml_serde_c_inst_from_ptr(pt_tm, (uintptr_t)&raw_pt, 0, 0, &ro_pt));
  SERDE_ASSERT_OK(ocaml_serde_test_set_fail_alloc_at(0));
  SERDE_ASSERT_OK(
      ocaml_serde_c_inst_from_ptr(pt_tm, (uintptr_t)&raw_pt, 0, 0, &ro_pt));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_c_inst_equals(inst, ro_pt, &eq));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_TYPE_MISMATCH,
                   ocaml_serde_c_inst_diff_merge(inst, ro_pt, &str));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_BORROWED_IMMUTABLE,
                   ocaml_serde_c_inst_set_i64(ro_pt, "x", 9));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_BORROWED_IMMUTABLE,
                   ocaml_serde_c_inst_set_bool(ro_pt, "x", 1));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_BORROWED_IMMUTABLE,
                   ocaml_serde_c_inst_set_double(ro_pt, "y", 9.0));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_BORROWED_IMMUTABLE,
                   ocaml_serde_c_inst_set_string(ro_pt, "x", 0, "a"));
  SERDE_ASSERT_ERR(OCAML_SERDE_ERROR_BORROWED_IMMUTABLE,
                   ocaml_serde_c_inst_apply_patch(ro_pt, 0, "{}"));

  SERDE_ASSERT_OK(ocaml_serde_c_inst_close(ro_pt));
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(pt_tm));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_close(other_inst));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_close(copy));
  SERDE_ASSERT_OK(ocaml_serde_c_inst_close(inst));
  /* Closing `tm` unregisters `Account` while preserving `k_point_type` &
   * `k_static_enum`! */
  SERDE_ASSERT_OK(ocaml_serde_type_meta_close(tm));
  crc = cdd_reflect_clear_registry();
  SERDE_ASSERT(crc == CDD_C_SUCCESS);
  return 0;
}

/**
 * @brief Main test runner for `test_c_case_enum_and_reflect`.
 * @return `0` when all tests pass and `0` blocks remain live.
 */
int main(void) {
  int64_t live = -1;
  printf("=== Suite: test_c_case_enum_and_reflect ===\n");
  SERDE_RUN_TEST(test_case_rules_and_replace);
  SERDE_RUN_TEST(test_enum_meta_engine);
  SERDE_RUN_TEST(test_c_struct_reflection_and_serde);
  SERDE_ASSERT_OK(ocaml_serde_test_reset_alloc(&live));
  SERDE_ASSERT(live == 0);
  return 0;
}
