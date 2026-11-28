/**
 * @file ocaml_serde_dom_value.c
 * @module ocaml_serde_dom_value
 * @brief Ref-counted, epoch-validated `JSON_Value` DOM node handles, scalar and
 * 128-bit constructors/accessors, binary-safe string buffers, and zero-copy
 * `JSON_Value *` pointer handoff.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
#include <math.h>
#include <string.h>
/* clang-format on */

#if defined(__GNUC__) || defined(__clang__)
/** @brief Atomic ref-count adjustment on `long`. */
#define DOM_REF_ADD(ptr, delta) __sync_add_and_fetch((ptr), (delta))
#else
/** @brief Portable C89 fallback ref-count adjustment. */
#define DOM_REF_ADD(ptr, delta) (*(ptr) += (delta))
#endif

/**
 * @brief Tests whether an IEEE-754 `double` is finite (`!isnan && !isinf`) in
 * strict ISO C89 without relying on C99 `isfinite`.
 * @param[in] v Floating-point value to inspect.
 * @param[out] out_finite Receives `1` if finite, `0` if `NaN` or `+-Infinity`.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
serde_is_finite_double(double v, int *out_finite) {
  double diff = v - v;
  *out_finite = (v == v && diff == 0.0) ? 1 : 0;
  return OCAML_SERDE_OK;
}

/**
 * @brief Validates RFC 8259 numeric literal grammar (optional leading `-`,
 * integer `0` or non-zero digits, optional `.digits` fraction, and optional
 * `e`/`E` signed exponent).
 * @param[in] s Candidate NUL-terminated numeric lexeme.
 * @param[out] out_valid Receives `1` if valid RFC 8259 number, `0` otherwise.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
serde_validate_num_lexeme(const char *s, int *out_valid) {
  size_t i = 0u;
  if (s[0] == '\0') {
    *out_valid = 0;
    return OCAML_SERDE_OK;
  }
  if (s[i] == '-') {
    i++;
  }
  if (s[i] == '0') {
    i++;
    if (s[i] >= '0' && s[i] <= '9') {
      *out_valid = 0;
      return OCAML_SERDE_OK;
    }
  } else if (s[i] >= '1' && s[i] <= '9') {
    while (s[i] >= '0' && s[i] <= '9') {
      i++;
    }
  } else {
    *out_valid = 0;
    return OCAML_SERDE_OK;
  }
  if (s[i] == '.') {
    i++;
    if (s[i] < '0' || s[i] > '9') {
      *out_valid = 0;
      return OCAML_SERDE_OK;
    }
    while (s[i] >= '0' && s[i] <= '9') {
      i++;
    }
  }
  if (s[i] == 'e' || s[i] == 'E') {
    i++;
    if (s[i] == '+' || s[i] == '-') {
      i++;
    }
    if (s[i] < '0' || s[i] > '9') {
      *out_valid = 0;
      return OCAML_SERDE_OK;
    }
    while (s[i] >= '0' && s[i] <= '9') {
      i++;
    }
  }
  *out_valid = (s[i] == '\0') ? 1 : 0;
  return OCAML_SERDE_OK;
}

/**
 * @brief Increments or decrements `root->ref_count`, freeing `root_val` (when
 * `owns_root != 0`) and `root` when `ref_count` reaches `0`.
 * @param[in] root DOM root envelope.
 * @param[in] delta Reference count delta (`+1` or `-1`).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_dom_root_adj_ref(struct ocaml_serde_dom_root *root, long delta) {
  long after = DOM_REF_ADD(&root->ref_count, delta);
  if (after <= 0) {
    if (root->owns_root) {
      cdd_c_error_t frc = cdd_json_value_free(root->root_val);
      (void)frc;
      root->root_val = NULL;
    }
    return ocaml_serde_free(root);
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Allocates a new `ocaml_serde_node_t` owning or borrowing `root_val`.
 * @param[in] root_val Non-NULL `JSON_Value *` tree.
 * @param[in] owns_root Non-zero if `root_val` should be freed with root.
 * @param[in] is_mutable Non-zero if mutations are allowed.
 * @param[out] out_node Receives newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_dom_wrap_root(JSON_Value *root_val, int owns_root, int is_mutable,
                          ocaml_serde_node_t **out_node) {
  void *raw_root = NULL;
  void *raw_node = NULL;
  struct ocaml_serde_dom_root *root;
  ocaml_serde_node_t *node;
  ocaml_serde_error_t rc =
      ocaml_serde_calloc(sizeof(struct ocaml_serde_dom_root), &raw_root);
  if (rc != OCAML_SERDE_OK) {
    if (owns_root) {
      cdd_c_error_t frc = cdd_json_value_free(root_val);
      (void)frc;
    }
    *out_node = NULL;
    return rc;
  }
  rc = ocaml_serde_calloc(sizeof(struct ocaml_serde_node), &raw_node);
  if (rc != OCAML_SERDE_OK) {
    ocaml_serde_error_t frc2 = ocaml_serde_free(raw_root);
    (void)frc2;
    if (owns_root) {
      cdd_c_error_t frc = cdd_json_value_free(root_val);
      (void)frc;
    }
    *out_node = NULL;
    return rc;
  }
  root = (struct ocaml_serde_dom_root *)raw_root;
  root->root_val = root_val;
  root->owns_root = owns_root ? 1 : 0;
  root->is_mutable = is_mutable ? 1 : 0;
  root->ref_count = 1;
  root->mutation_epoch = 1u;

  node = (ocaml_serde_node_t *)raw_node;
  node->root = root;
  node->val = root_val;
  node->is_root_handle = 1;
  node->snapshot_epoch = 1u;
  *out_node = node;
  return OCAML_SERDE_OK;
}

/**
 * @brief Mints a child `ocaml_serde_node_t` sharing `root` and capturing its
 * current `mutation_epoch`.
 * @param[in] root Shared DOM root envelope.
 * @param[in] child_val Target `JSON_Value *` within `root`.
 * @param[out] out_node Receives child DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_dom_wrap_child(
    struct ocaml_serde_dom_root *root, JSON_Value *child_val,
    ocaml_serde_node_t **out_node) {
  void *raw_node = NULL;
  ocaml_serde_node_t *node;
  ocaml_serde_error_t rc =
      ocaml_serde_calloc(sizeof(struct ocaml_serde_node), &raw_node);
  if (rc != OCAML_SERDE_OK) {
    *out_node = NULL;
    return rc;
  }
  rc = ocaml_serde_dom_root_adj_ref(root, 1);
  node = (ocaml_serde_node_t *)raw_node;
  node->root = root;
  node->val = child_val;
  node->is_root_handle = (child_val == root->root_val) ? 1 : 0;
  node->snapshot_epoch = root->mutation_epoch;
  *out_node = node;
  return rc;
}

/**
 * @brief Validates that `node` is non-NULL, live, epoch-valid, and (when
 * `require_mut != 0`) mutable.
 * @param[in] node DOM node handle to validate.
 * @param[in] require_mut Non-zero to require `root->is_mutable != 0`.
 * @return `OCAML_SERDE_OK` if valid, or handle error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_check(const ocaml_serde_node_t *node, int require_mut) {
  if (node == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (node->root->root_val == NULL) {
    return OCAML_SERDE_ERROR_INVALIDATED_HANDLE;
  }
  if (!node->is_root_handle &&
      node->snapshot_epoch != node->root->mutation_epoch) {
    return OCAML_SERDE_ERROR_INVALIDATED_HANDLE;
  }
  if (require_mut && !node->root->is_mutable) {
    return OCAML_SERDE_ERROR_BORROWED_IMMUTABLE;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Releases an `ocaml_serde_node_t` handle and decrements its root
 * envelope reference count.
 * @param[in] node DOM node handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_close(ocaml_serde_node_t *node) {
  ocaml_serde_error_t rc;
  if (node == NULL) {
    return OCAML_SERDE_OK;
  }
  rc = ocaml_serde_dom_root_adj_ref(node->root, -1);
  (void)rc;
  return ocaml_serde_free(node);
}

/**
 * @brief Allocates a new mutable `null` JSON DOM node.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_null(ocaml_serde_node_t **out_node) {
  JSON_Value *v = NULL;
  ocaml_serde_error_t rc;
  if (out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (cdd_json_value_init_null(&v) != CDD_C_SUCCESS) {
    *out_node = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_dom_wrap_root(v, 1, 1, out_node);
}

/**
 * @brief Allocates a new mutable boolean JSON DOM node.
 * @param[in] val Boolean flag (`0` for `false`, non-zero for `true`).
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_bool(int val, ocaml_serde_node_t **out_node) {
  JSON_Value *v = NULL;
  ocaml_serde_error_t rc;
  if (out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (cdd_json_value_init_boolean(val ? 1 : 0, &v) != CDD_C_SUCCESS) {
    *out_node = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_dom_wrap_root(v, 1, 1, out_node);
}

/**
 * @brief Allocates a new mutable IEEE-754 finite `double` JSON DOM node.
 * @param[in] val Finite floating-point value.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_float(double val, ocaml_serde_node_t **out_node) {
  JSON_Value *v = NULL;
  int finite = 0;
  ocaml_serde_error_t rc;
  if (out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = serde_is_finite_double(val, &finite);
  (void)rc;
  if (!finite) {
    *out_node = NULL;
    return OCAML_SERDE_ERROR_NUMERIC_OVERFLOW;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (cdd_json_value_init_number(val, &v) != CDD_C_SUCCESS) {
    *out_node = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_dom_wrap_root(v, 1, 1, out_node);
}

/**
 * @brief Allocates a new mutable lossless `int64_t` JSON DOM node.
 * @param[in] val Signed 64-bit integer.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_i64(int64_t val, ocaml_serde_node_t **out_node) {
  JSON_Value *v = NULL;
  ocaml_serde_error_t rc;
  if (out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (cdd_json_value_init_int64(val, &v) != CDD_C_SUCCESS) {
    *out_node = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_dom_wrap_root(v, 1, 1, out_node);
}

/**
 * @brief Allocates a new mutable lossless `uint64_t` JSON DOM node.
 * @param[in] val Unsigned 64-bit integer.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_u64(uint64_t val, ocaml_serde_node_t **out_node) {
  JSON_Value *v = NULL;
  ocaml_serde_error_t rc;
  if (out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (cdd_json_value_init_uint64(val, &v) != CDD_C_SUCCESS) {
    *out_node = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_dom_wrap_root(v, 1, 1, out_node);
}

/**
 * @brief Allocates a new mutable lossless signed 128-bit integer DOM node.
 * @param[in] val Signed 128-bit integer POD pointer.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_new_i128(
    const ocaml_serde_i128_pod_t *val, ocaml_serde_node_t **out_node) {
  JSON_Value *v = NULL;
  cdd_int128_t ci;
  ocaml_serde_error_t rc;
  if (val == NULL || out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  ci.low = val->i128_low;
  ci.high = val->i128_high;
  if (cdd_json_value_init_int128(ci, &v) != CDD_C_SUCCESS) {
    *out_node = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_dom_wrap_root(v, 1, 1, out_node);
}

/**
 * @brief Allocates a new mutable lossless unsigned 128-bit integer DOM node.
 * @param[in] val Unsigned 128-bit integer POD pointer.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_new_u128(
    const ocaml_serde_u128_pod_t *val, ocaml_serde_node_t **out_node) {
  JSON_Value *v = NULL;
  cdd_uint128_t cu;
  ocaml_serde_error_t rc;
  if (val == NULL || out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  cu.low = val->u128_low;
  cu.high = val->u128_high;
  if (cdd_json_value_init_uint128(cu, &v) != CDD_C_SUCCESS) {
    *out_node = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_dom_wrap_root(v, 1, 1, out_node);
}

/**
 * @brief Allocates a new mutable JSON number node preserving an exact decimal
 * or arbitrary-precision numeric lexeme string.
 * @param[in] lexeme Valid RFC 8259 numeric literal string.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_PARSE`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_new_raw_number(
    const char *lexeme, ocaml_serde_node_t **out_node) {
  int valid = 0;
  JSON_Value *v = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (lexeme == NULL || out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = serde_validate_num_lexeme(lexeme, &valid);
  (void)rc;
  if (!valid) {
    *out_node = NULL;
    return OCAML_SERDE_ERROR_PARSE;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  crc = cdd_json_parse_string(lexeme, &v);
  if (crc != CDD_C_SUCCESS) {
    *out_node = NULL;
    return crc == CDD_C_ERROR_MEMORY ? OCAML_SERDE_ERROR_MEMORY
                                     : OCAML_SERDE_ERROR_PARSE;
  }
  if (v->raw_num_str == NULL) {
    rc = ocaml_serde_strdup_tracked(lexeme, &v->raw_num_str);
    if (rc != OCAML_SERDE_OK) {
      cdd_c_error_t frc = cdd_json_value_free(v);
      (void)frc;
      *out_node = NULL;
      return rc;
    }
  }
  return ocaml_serde_dom_wrap_root(v, 1, 1, out_node);
}

/**
 * @brief Allocates a new mutable binary-safe JSON string node.
 * @param[in] bytes Source UTF-8 / byte buffer.
 * @param[in] len Byte length of `bytes`.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_new_bytes(
    const uint8_t *bytes, size_t len, ocaml_serde_node_t **out_node) {
  JSON_Value *v = NULL;
  const char *src;
  ocaml_serde_error_t rc;
  if (out_node == NULL || (bytes == NULL && len > 0u)) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  src = bytes != NULL ? (const char *)bytes : "";
  if (cdd_json_value_init_string_with_len(src, len, &v) != CDD_C_SUCCESS) {
    *out_node = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_dom_wrap_root(v, 1, 1, out_node);
}

/**
 * @brief Allocates a new mutable empty JSON object node.
 * @param[out] out_node Receives the newly allocated DOM object node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_object(ocaml_serde_node_t **out_node) {
  JSON_Value *v = NULL;
  ocaml_serde_error_t rc;
  if (out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (cdd_json_value_init_object(&v) != CDD_C_SUCCESS) {
    *out_node = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_dom_wrap_root(v, 1, 1, out_node);
}

/**
 * @brief Allocates a new mutable empty JSON array node.
 * @param[out] out_node Receives the newly allocated DOM array node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_array(ocaml_serde_node_t **out_node) {
  JSON_Value *v = NULL;
  ocaml_serde_error_t rc;
  if (out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (cdd_json_value_init_array(&v) != CDD_C_SUCCESS) {
    *out_node = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_dom_wrap_root(v, 1, 1, out_node);
}

/**
 * @brief Deep-copies any live DOM node into an independent owned mutable root.
 * @param[in] node Source DOM node handle.
 * @param[out] out_copy Receives newly allocated deep-copied DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_deep_copy(
    const ocaml_serde_node_t *node, ocaml_serde_node_t **out_copy) {
  JSON_Value *cloned = NULL;
  ocaml_serde_error_t rc;
  if (out_copy == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_copy = NULL;
    return rc;
  }
  if (cdd_json_value_deep_copy(node->val, &cloned) != CDD_C_SUCCESS) {
    *out_copy = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_dom_wrap_root(cloned, 1, 1, out_copy);
}

/**
 * @brief Tests structural equality of two live JSON DOM nodes.
 * @param[in] a First DOM node handle.
 * @param[in] b Second DOM node handle.
 * @param[out] out_equal Receives `1` if structurally equal, `0` otherwise.
 * @return `OCAML_SERDE_OK` on success, or handle/argument error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_equals(
    const ocaml_serde_node_t *a, const ocaml_serde_node_t *b, int *out_equal) {
  ocaml_serde_error_t rc;
  int eq = 0;
  if (out_equal == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(a, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  rc = ocaml_serde_node_check(b, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  {
    cdd_c_error_t crc = cdd_json_value_equals(a->val, b->val, &eq);
    (void)crc;
  }
  *out_equal = eq ? 1 : 0;
  return OCAML_SERDE_OK;
}

/**
 * @brief Queries the runtime JSON value kind (`ocaml_serde_json_kind_t`) of a
 * DOM node.
 * @param[in] node DOM node handle.
 * @param[out] out_kind Receives `OCAML_SERDE_JSON_*` kind integer.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_kind(const ocaml_serde_node_t *node, int *out_kind) {
  ocaml_serde_error_t rc;
  if (out_kind == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  switch (node->val->type) {
  case JSONNull:
    *out_kind = OCAML_SERDE_JSON_NULL;
    break;
  case JSONBoolean:
    *out_kind = OCAML_SERDE_JSON_BOOL;
    break;
  case JSONNumber:
    *out_kind = OCAML_SERDE_JSON_NUMBER;
    break;
  case JSONString:
    *out_kind = OCAML_SERDE_JSON_STRING;
    break;
  case JSONArray:
    *out_kind = OCAML_SERDE_JSON_ARRAY;
    break;
  case JSONObject:
    *out_kind = OCAML_SERDE_JSON_OBJECT;
    break;
  default:
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Queries the numeric storage subtype (`ocaml_serde_num_kind_t`) of a
 * JSON number node.
 * @param[in] node JSON number DOM node handle.
 * @param[out] out_num_kind Receives `OCAML_SERDE_NUM_*` subtype integer.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_get_num_kind(
    const ocaml_serde_node_t *node, int *out_num_kind) {
  ocaml_serde_error_t rc;
  if (out_num_kind == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (node->val->type != JSONNumber) {
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  *out_num_kind = node->val->num_kind;
  return OCAML_SERDE_OK;
}

/**
 * @brief Reads a boolean value from a JSON boolean DOM node.
 * @param[in] node JSON boolean DOM node handle.
 * @param[out] out_val Receives `0` or `1`.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_bool(const ocaml_serde_node_t *node, int *out_val) {
  ocaml_serde_error_t rc;
  if (out_val == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (cdd_json_value_get_boolean(node->val, out_val) != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Reads an IEEE-754 `double` from a JSON number DOM node.
 * @param[in] node JSON number DOM node handle.
 * @param[out] out_val Receives floating-point value.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_float(const ocaml_serde_node_t *node, double *out_val) {
  ocaml_serde_error_t rc;
  if (out_val == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (cdd_json_value_get_number(node->val, out_val) != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Reads a lossless `int64_t` from a JSON number DOM node.
 * @param[in] node JSON number DOM node handle.
 * @param[out] out_val Receives signed 64-bit integer.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`/`NUMERIC_OVERFLOW`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_i64(const ocaml_serde_node_t *node, int64_t *out_val) {
  ocaml_serde_error_t rc;
  if (out_val == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (node->val->type != JSONNumber) {
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  if (cdd_json_value_get_int64(node->val, out_val) != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_NUMERIC_OVERFLOW;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Reads a lossless `uint64_t` from a JSON number DOM node.
 * @param[in] node JSON number DOM node handle.
 * @param[out] out_val Receives unsigned 64-bit integer.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`/`NUMERIC_OVERFLOW`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_u64(const ocaml_serde_node_t *node, uint64_t *out_val) {
  ocaml_serde_error_t rc;
  if (out_val == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (node->val->type != JSONNumber) {
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  if (cdd_json_value_get_uint64(node->val, out_val) != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_NUMERIC_OVERFLOW;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Reads a lossless signed 128-bit integer from a JSON number DOM node.
 * @param[in] node JSON number DOM node handle.
 * @param[out] out_val Receives signed 128-bit POD value.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`/`NUMERIC_OVERFLOW`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_get_i128(
    const ocaml_serde_node_t *node, ocaml_serde_i128_pod_t *out_val) {
  cdd_int128_t ci;
  ocaml_serde_error_t rc;
  if (out_val == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (node->val->type != JSONNumber) {
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  if (cdd_json_value_get_int128(node->val, &ci) != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_NUMERIC_OVERFLOW;
  }
  out_val->i128_low = ci.low;
  out_val->i128_high = ci.high;
  return OCAML_SERDE_OK;
}

/**
 * @brief Reads a lossless unsigned 128-bit integer from a JSON number DOM node.
 * @param[in] node JSON number DOM node handle.
 * @param[out] out_val Receives unsigned 128-bit POD value.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`/`NUMERIC_OVERFLOW`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_get_u128(
    const ocaml_serde_node_t *node, ocaml_serde_u128_pod_t *out_val) {
  cdd_uint128_t cu;
  ocaml_serde_error_t rc;
  if (out_val == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (node->val->type != JSONNumber) {
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  if (cdd_json_value_get_uint128(node->val, &cu) != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_NUMERIC_OVERFLOW;
  }
  out_val->u128_low = cu.low;
  out_val->u128_high = cu.high;
  return OCAML_SERDE_OK;
}

/**
 * @brief Reads the exact raw numeric lexeme string of a JSON number DOM node.
 * @param[in] node JSON number DOM node handle.
 * @param[out] out_lexeme Receives heap-allocated numeric lexeme string.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_get_raw_number(
    const ocaml_serde_node_t *node, char **out_lexeme) {
  ocaml_serde_error_t rc;
  char *ser = NULL;
  if (out_lexeme == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (node->val->type != JSONNumber) {
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  if (node->val->raw_num_str != NULL) {
    return ocaml_serde_alloc_ffi_str_len(
        node->val->raw_num_str, strlen(node->val->raw_num_str), out_lexeme);
  }
  if (cdd_json_serialize_to_string(node->val, &ser) != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_handoff_cdd_str(ser, out_lexeme);
}

/**
 * @brief Reads binary-safe string bytes (preserving embedded NULs) from a JSON
 * string DOM node.
 * @param[in] node JSON string DOM node handle.
 * @param[out] out_bytes Receives newly allocated byte copy.
 * @param[out] out_len Receives exact byte length.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_get_bytes(
    const ocaml_serde_node_t *node, uint8_t **out_bytes, size_t *out_len) {
  const char *s = NULL;
  size_t len = 0u;
  ocaml_serde_error_t rc;
  if (out_bytes == NULL || out_len == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (cdd_json_value_get_string(node->val, &s) != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  {
    cdd_c_error_t lrc = cdd_json_value_get_string_len(node->val, &len);
    (void)lrc;
  }
  return ocaml_serde_alloc_ffi_bytes((const uint8_t *)s, len, out_bytes,
                                     out_len);
}

/**
 * @brief Queries the 1-based line, column, and byte offset of a parsed DOM
 * node.
 * @param[in] node DOM node handle.
 * @param[out] out_loc Receives source span coordinates POD.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_get_location(
    const ocaml_serde_node_t *node, ocaml_serde_loc_pod_t *out_loc) {
  size_t ln = 0u;
  size_t cl = 0u;
  size_t off = 0u;
  ocaml_serde_error_t rc;
  if (out_loc == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  {
    cdd_c_error_t crc = cdd_json_value_get_location(node->val, &ln, &cl, &off);
    (void)crc;
  }
  out_loc->loc_line = (int64_t)ln;
  out_loc->loc_column = (int64_t)cl;
  out_loc->loc_byte_offset = (int64_t)off;
  return OCAML_SERDE_OK;
}

/**
 * @brief Obtains a ref-counted `ocaml_serde_obj_t` view of a JSON object node.
 * @param[in] node JSON object DOM node handle.
 * @param[out] out_obj Receives ref-counted object handle keeping root alive.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_as_object(
    const ocaml_serde_node_t *node, ocaml_serde_obj_t **out_obj) {
  JSON_Object *jobj = NULL;
  void *raw = NULL;
  ocaml_serde_obj_t *h;
  ocaml_serde_error_t rc;
  if (out_obj == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_obj = NULL;
    return rc;
  }
  if (cdd_json_value_get_object(node->val, &jobj) != CDD_C_SUCCESS) {
    *out_obj = NULL;
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  rc = ocaml_serde_calloc(sizeof(struct ocaml_serde_obj), &raw);
  if (rc != OCAML_SERDE_OK) {
    *out_obj = NULL;
    return rc;
  }
  rc = ocaml_serde_dom_root_adj_ref(node->root, 1);
  h = (ocaml_serde_obj_t *)raw;
  h->root = node->root;
  h->wrap_val = node->val;
  h->obj = jobj;
  h->is_root_handle = node->is_root_handle;
  h->snapshot_epoch = node->root->mutation_epoch;
  *out_obj = h;
  return rc;
}

/**
 * @brief Obtains a ref-counted `ocaml_serde_arr_t` view of a JSON array node.
 * @param[in] node JSON array DOM node handle.
 * @param[out] out_arr Receives ref-counted array handle keeping root alive.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_as_array(
    const ocaml_serde_node_t *node, ocaml_serde_arr_t **out_arr) {
  JSON_Array *jarr = NULL;
  void *raw = NULL;
  ocaml_serde_arr_t *h;
  ocaml_serde_error_t rc;
  if (out_arr == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_arr = NULL;
    return rc;
  }
  if (cdd_json_value_get_array(node->val, &jarr) != CDD_C_SUCCESS) {
    *out_arr = NULL;
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  rc = ocaml_serde_calloc(sizeof(struct ocaml_serde_arr), &raw);
  if (rc != OCAML_SERDE_OK) {
    *out_arr = NULL;
    return rc;
  }
  rc = ocaml_serde_dom_root_adj_ref(node->root, 1);
  h = (ocaml_serde_arr_t *)raw;
  h->root = node->root;
  h->wrap_val = node->val;
  h->arr = jarr;
  h->is_root_handle = node->is_root_handle;
  h->snapshot_epoch = node->root->mutation_epoch;
  *out_arr = h;
  return rc;
}

/**
 * @brief Takes ownership of an external `JSON_Value *` pointer (`uintptr_t`).
 * @param[in] raw_json_value Non-zero `JSON_Value *` address.
 * @param[out] out_node Receives owned mutable DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT` if `0`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_take_ptr(
    uintptr_t raw_json_value, ocaml_serde_node_t **out_node) {
  if (raw_json_value == (uintptr_t)0 || out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  return ocaml_serde_dom_wrap_root((JSON_Value *)raw_json_value, 1, 1,
                                   out_node);
}

/**
 * @brief Borrows an external `JSON_Value *` pointer (`uintptr_t`) without
 * taking ownership.
 * @param[in] raw_json_value Non-zero `JSON_Value *` address.
 * @param[in] writable Non-zero to permit mutation, `0` for read-only borrow.
 * @param[out] out_node Receives borrowed DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT` if `0`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_borrow_ptr(
    uintptr_t raw_json_value, int writable, ocaml_serde_node_t **out_node) {
  if (raw_json_value == (uintptr_t)0 || out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  return ocaml_serde_dom_wrap_root((JSON_Value *)raw_json_value, 0, writable,
                                   out_node);
}

/**
 * @brief Transfers ownership of a root owned `JSON_Value *` out of `node`,
 * invalidating `node` and any outstanding child handles.
 * @param[in] node Owned root DOM node handle.
 * @param[out] out_raw_ptr Receives the raw `JSON_Value *` address.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_into_ptr(ocaml_serde_node_t *node, uintptr_t *out_raw_ptr) {
  ocaml_serde_error_t rc;
  if (out_raw_ptr == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 1);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (!node->root->owns_root) {
    return OCAML_SERDE_ERROR_BORROWED_IMMUTABLE;
  }
  if (!node->is_root_handle) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  *out_raw_ptr = (uintptr_t)node->root->root_val;
  node->root->root_val = NULL;
  node->root->owns_root = 0;
  node->root->mutation_epoch++;
  return OCAML_SERDE_OK;
}

/**
 * @brief Inspects the underlying `JSON_Value *` address without transferring
 * ownership.
 * @param[in] node Live DOM node handle.
 * @param[out] out_raw_ptr Receives the borrowed `JSON_Value *` address.
 * @return `OCAML_SERDE_OK` on success, or handle error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_node_as_ptr(
    const ocaml_serde_node_t *node, uintptr_t *out_raw_ptr) {
  ocaml_serde_error_t rc;
  if (out_raw_ptr == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  *out_raw_ptr = (uintptr_t)node->val;
  return OCAML_SERDE_OK;
}
