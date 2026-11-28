/**
 * @file ocaml_serde_json_query_patch.c
 * @module ocaml_serde_json_query_patch
 * @brief RFC 6901 JSON Pointer, RFC 9535 JSONPath, RFC 7396 JSON Merge Patch,
 * and RFC 6902 JSON Patch diff & application wrappers.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
#include <string.h>
/* clang-format on */

/**
 * @brief Escapes a single raw string token into an RFC 6901 reference token
 * (`~` -> `~0`, `/` -> `~1`).
 * @param[in] token Raw unescaped token string.
 * @param[out] out_escaped Receives heap-allocated escaped token string.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_pointer_escape(const char *token, char **out_escaped) {
  size_t i;
  size_t len;
  size_t extra = 0u;
  void *raw = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (token == NULL || out_escaped == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  len = strlen(token);
  for (i = 0u; i < len; i++) {
    if (token[i] == '~' || token[i] == '/') {
      extra++;
    }
  }
  rc = ocaml_serde_calloc(len + extra + 1u, &raw);
  if (rc != OCAML_SERDE_OK) {
    *out_escaped = NULL;
    return rc;
  }
  crc = cdd_json_pointer_escape(token, (char *)raw, len + extra + 1u);
  (void)crc;
  return ocaml_serde_handoff_cdd_str((char *)raw, out_escaped);
}

/**
 * @brief Unescapes a single RFC 6901 reference token (`~1` -> `/`, `~0` ->
 * `~`).
 * @param[in] escaped Escaped RFC 6901 token string.
 * @param[out] out_token Receives heap-allocated unescaped token string.
 * @return `OCAML_SERDE_OK` on success, or `PARSE` on invalid `~` sequence.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_pointer_unescape(const char *escaped, char **out_token) {
  size_t i;
  size_t len;
  char *tok = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (escaped == NULL || out_token == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  len = strlen(escaped);
  for (i = 0u; i < len; i++) {
    if (escaped[i] == '~') {
      if (i + 1u >= len || (escaped[i + 1u] != '0' && escaped[i + 1u] != '1')) {
        *out_token = NULL;
        return OCAML_SERDE_ERROR_PARSE;
      }
      i++;
    }
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  crc = cdd_json_pointer_unescape(escaped, len, &tok);
  if (crc != CDD_C_SUCCESS) {
    *out_token = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_handoff_cdd_str(tok, out_token);
}

/**
 * @brief Qualifier-preserving view for `JSON_Value *` child wrapping.
 */
union serde_ptr_get_view {
  /** @brief Const-qualified matched value pointer. */
  const JSON_Value *c_val;
  /** @brief Mutable value pointer within shared root envelope. */
  JSON_Value *m_val;
};

/**
 * @brief Evaluates an RFC 6901 JSON Pointer against `root` and returns a
 * ref-counted handle to the matched node.
 * @param[in] root Root DOM node handle.
 * @param[in] pointer RFC 6901 JSON Pointer string (`""`, `"/a/0"`, `"#/a"`).
 * @param[out] out_node Receives ref-counted matched DOM node handle.
 * @return `OCAML_SERDE_OK` if found, or `NOT_FOUND` / `INVALID_ARGUMENT`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_pointer_get(const ocaml_serde_node_t *root, const char *pointer,
                        ocaml_serde_node_t **out_node) {
  const JSON_Value *found = NULL;
  union serde_ptr_get_view u;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (pointer == NULL || out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(root, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_node = NULL;
    return rc;
  }
  crc = cdd_json_pointer_get(root->val, pointer, &found);
  if (crc != CDD_C_SUCCESS) {
    *out_node = NULL;
    if (crc == CDD_C_ERROR_MEMORY) {
      return OCAML_SERDE_ERROR_MEMORY;
    }
    return crc == CDD_C_ERROR_NOT_FOUND ? OCAML_SERDE_ERROR_NOT_FOUND
                                        : OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  u.c_val = found;
  return ocaml_serde_dom_wrap_child(root->root, u.m_val, out_node);
}

/**
 * @brief Sets or inserts a deep copy of `val` at `pointer` inside mutable
 * `root`, bumping mutation epoch.
 * @param[in] root Mutable root DOM node handle.
 * @param[in] pointer Non-empty RFC 6901 JSON Pointer path.
 * @param[in] val Value DOM node handle to copy and assign.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_pointer_set(ocaml_serde_node_t *root, const char *pointer,
                        const ocaml_serde_node_t *val) {
  JSON_Value *cloned = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (pointer == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(root, 1);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  rc = ocaml_serde_node_check(val, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (cdd_json_value_deep_copy(val->val, &cloned) != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_MEMORY;
  }
  crc = cdd_json_pointer_set(root->val, pointer, cloned);
  if (crc != CDD_C_SUCCESS) {
    cdd_c_error_t frc = cdd_json_value_free(cloned);
    (void)frc;
    if (crc == CDD_C_ERROR_MEMORY) {
      return OCAML_SERDE_ERROR_MEMORY;
    }
    return crc == CDD_C_ERROR_NOT_FOUND ? OCAML_SERDE_ERROR_NOT_FOUND
                                        : OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  root->root->mutation_epoch++;
  if (!root->is_root_handle) {
    root->snapshot_epoch = root->root->mutation_epoch;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Removes the target of `pointer` from mutable `root`, bumping mutation
 * epoch.
 * @param[in] root Mutable root DOM node handle.
 * @param[in] pointer Non-empty RFC 6901 JSON Pointer path.
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_pointer_remove(ocaml_serde_node_t *root, const char *pointer) {
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (pointer == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(root, 1);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  crc = cdd_json_pointer_remove(root->val, pointer);
  if (crc != CDD_C_SUCCESS) {
    if (crc == CDD_C_ERROR_MEMORY) {
      return OCAML_SERDE_ERROR_MEMORY;
    }
    return crc == CDD_C_ERROR_NOT_FOUND ? OCAML_SERDE_ERROR_NOT_FOUND
                                        : OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  root->root->mutation_epoch++;
  if (!root->is_root_handle) {
    root->snapshot_epoch = root->root->mutation_epoch;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Evaluates an RFC 9535 JSONPath query (`$...`) against `root` and
 * returns a newly allocated owned JSON array node containing deep copies of all
 * matched nodes.
 * @param[in] root Root DOM node handle.
 * @param[in] expr RFC 9535 JSONPath query expression starting with `$`.
 * @param[out] out_nodelist_arr Receives owned JSON array DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `PARSE` / `NOT_SUPPORTED`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_jsonpath_query(const ocaml_serde_node_t *root, const char *expr,
                           ocaml_serde_node_t **out_nodelist_arr) {
  JSON_Value *arr_val = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (expr == NULL || out_nodelist_arr == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(root, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_nodelist_arr = NULL;
    return rc;
  }
  crc = cdd_json_jsonpath_query(root->val, expr, &arr_val);
  if (crc != CDD_C_SUCCESS) {
    *out_nodelist_arr = NULL;
    if (crc == CDD_C_ERROR_MEMORY) {
      return OCAML_SERDE_ERROR_MEMORY;
    }
    return crc == CDD_C_ERROR_NOT_SUPPORTED ? OCAML_SERDE_ERROR_NOT_SUPPORTED
                                            : OCAML_SERDE_ERROR_PARSE;
  }
  return ocaml_serde_dom_wrap_root(arr_val, 1, 1, out_nodelist_arr);
}

/**
 * @brief Applies an RFC 7396 JSON Merge Patch `patch` to `target`, returning a
 * newly allocated patched DOM tree without mutating `target`.
 * @param[in] target Source document DOM node handle.
 * @param[in] patch Merge patch DOM node handle.
 * @param[out] out_patched Receives newly allocated patched DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_merge_patch(
    const ocaml_serde_node_t *target, const ocaml_serde_node_t *patch,
    ocaml_serde_node_t **out_patched) {
  JSON_Value *res = NULL;
  ocaml_serde_error_t rc;
  if (out_patched == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(target, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_patched = NULL;
    return rc;
  }
  rc = ocaml_serde_node_check(patch, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_patched = NULL;
    return rc;
  }
  if (cdd_json_merge_patch(target->val, patch->val, &res) != CDD_C_SUCCESS) {
    *out_patched = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_dom_wrap_root(res, 1, 1, out_patched);
}

/**
 * @brief Computes an RFC 6902 JSON Patch array transforming `src` into `dst`.
 * @param[in] src Baseline document DOM node handle.
 * @param[in] dst Target document DOM node handle.
 * @param[out] out_patch_arr Receives newly allocated JSON array of patch ops.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_diff_json_patch(
    const ocaml_serde_node_t *src, const ocaml_serde_node_t *dst,
    ocaml_serde_node_t **out_patch_arr) {
  JSON_Value *res = NULL;
  ocaml_serde_error_t rc;
  if (out_patch_arr == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(src, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_patch_arr = NULL;
    return rc;
  }
  rc = ocaml_serde_node_check(dst, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_patch_arr = NULL;
    return rc;
  }
  if (cdd_json_diff_patch(src->val, dst->val, &res) != CDD_C_SUCCESS) {
    *out_patch_arr = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_dom_wrap_root(res, 1, 1, out_patch_arr);
}

/**
 * @brief Evaluates a single RFC 6902 `test` operation object against `cur`.
 * @param[in] cur Active document `JSON_Value *`.
 * @param[in] op_obj RFC 6902 operation `JSON_Object *` with `"op": "test"`.
 * @return `OCAML_SERDE_OK` on equality, `PATCH_TEST_FAILED` on mismatch or
 * missing path, or `INVALID_ARGUMENT` if `"path"`/`"value"` is missing.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
serde_eval_patch_test_op(const JSON_Value *cur, const JSON_Object *op_obj) {
  const char *path = NULL;
  JSON_Value *expected = NULL;
  const JSON_Value *actual = NULL;
  int eq = 0;
  cdd_c_error_t crc;
  if (cdd_json_object_get_string(op_obj, "path", &path) != CDD_C_SUCCESS ||
      cdd_json_object_get_value(op_obj, "value", &expected) != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (path[0] != '\0' && path[0] != '/' && path[0] != '#') {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  crc = cdd_json_pointer_get(cur, path, &actual);
  if (crc != CDD_C_SUCCESS) {
    return crc == CDD_C_ERROR_MEMORY ? OCAML_SERDE_ERROR_MEMORY
                                     : OCAML_SERDE_ERROR_PATCH_TEST_FAILED;
  }
  crc = cdd_json_value_equals(actual, expected, &eq);
  (void)crc;
  return eq ? OCAML_SERDE_OK : OCAML_SERDE_ERROR_PATCH_TEST_FAILED;
}

/**
 * @brief Applies an RFC 6902 JSON Patch array `patch_arr` to `doc`, returning
 * a newly allocated patched DOM tree (or `PATCH_TEST_FAILED` if a `test` op
 * fails).
 * @param[in] doc Original document DOM node handle.
 * @param[in] patch_arr JSON array DOM node of RFC 6902 operations.
 * @param[out] out_patched Receives newly allocated patched DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `PATCH_TEST_FAILED` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_apply_json_patch(
    const ocaml_serde_node_t *doc, const ocaml_serde_node_t *patch_arr,
    ocaml_serde_node_t **out_patched) {
  JSON_Value *cur = NULL;
  const JSON_Array *ops;
  size_t i;
  ocaml_serde_error_t rc;
  if (out_patched == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(doc, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_patched = NULL;
    return rc;
  }
  rc = ocaml_serde_node_check(patch_arr, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_patched = NULL;
    return rc;
  }
  if (patch_arr->val->type != JSONArray) {
    *out_patched = NULL;
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  if (cdd_json_value_deep_copy(doc->val, &cur) != CDD_C_SUCCESS) {
    *out_patched = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  ops = patch_arr->val->array_val;
  for (i = 0u; i < ops->count; i++) {
    JSON_Value *op_val = ops->items[i];
    const char *op_name = NULL;
    if (op_val->type != JSONObject ||
        cdd_json_object_get_string(op_val->object_val, "op", &op_name) !=
            CDD_C_SUCCESS) {
      cdd_c_error_t frc = cdd_json_value_free(cur);
      (void)frc;
      *out_patched = NULL;
      return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
    }
    if (strcmp(op_name, "test") == 0) {
      rc = serde_eval_patch_test_op(cur, op_val->object_val);
      if (rc != OCAML_SERDE_OK) {
        cdd_c_error_t frc = cdd_json_value_free(cur);
        (void)frc;
        *out_patched = NULL;
        return rc;
      }
    } else {
      JSON_Array one_arr;
      JSON_Value one_wrap;
      JSON_Value *next = NULL;
      cdd_c_error_t crc;
      cdd_c_error_t frc;
      memset(&one_arr, 0, sizeof(one_arr));
      memset(&one_wrap, 0, sizeof(one_wrap));
      one_arr.wrapping_value = &one_wrap;
      one_arr.items = &op_val;
      one_arr.count = 1u;
      one_arr.capacity = 1u;
      one_wrap.type = JSONArray;
      one_wrap.array_val = &one_arr;
      crc = cdd_json_apply_patch(cur, &one_wrap, &next);
      frc = cdd_json_value_free(cur);
      (void)frc;
      if (crc != CDD_C_SUCCESS) {
        *out_patched = NULL;
        if (crc == CDD_C_ERROR_MEMORY) {
          return OCAML_SERDE_ERROR_MEMORY;
        }
        return crc == CDD_C_ERROR_NOT_FOUND
                   ? OCAML_SERDE_ERROR_NOT_FOUND
                   : OCAML_SERDE_ERROR_INVALID_ARGUMENT;
      }
      cur = next;
    }
  }
  return ocaml_serde_dom_wrap_root(cur, 1, 1, out_patched);
}
