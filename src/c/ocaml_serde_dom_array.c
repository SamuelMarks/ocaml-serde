/**
 * @file ocaml_serde_dom_array.c
 * @module ocaml_serde_dom_array
 * @brief Ref-counted, epoch-safe `JSON_Array` element access and mutation
 * wrappers.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
/* clang-format on */

/**
 * @brief Validates that `arr` is non-NULL, live, epoch-valid, and (when
 * `require_mut != 0`) mutable.
 * @param[in] arr DOM array handle to validate.
 * @param[in] require_mut Non-zero to require `root->is_mutable != 0`.
 * @return `OCAML_SERDE_OK` if valid, or handle error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_check(const ocaml_serde_arr_t *arr, int require_mut) {
  if (arr == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (arr->root->root_val == NULL) {
    return OCAML_SERDE_ERROR_INVALIDATED_HANDLE;
  }
  if (!arr->is_root_handle &&
      arr->snapshot_epoch != arr->root->mutation_epoch) {
    return OCAML_SERDE_ERROR_INVALIDATED_HANDLE;
  }
  if (require_mut && !arr->root->is_mutable) {
    return OCAML_SERDE_ERROR_BORROWED_IMMUTABLE;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Releases an `ocaml_serde_arr_t` handle and decrements its root ref.
 * @param[in] arr Array handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_close(ocaml_serde_arr_t *arr) {
  ocaml_serde_error_t rc;
  if (arr == NULL) {
    return OCAML_SERDE_OK;
  }
  rc = ocaml_serde_dom_root_adj_ref(arr->root, -1);
  (void)rc;
  return ocaml_serde_free(arr);
}

/**
 * @brief Wraps an `ocaml_serde_arr_t` back into a ref-counted
 * `ocaml_serde_node_t`.
 * @param[in] arr Live JSON array handle.
 * @param[out] out_node Receives ref-counted node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_arr_to_node(
    const ocaml_serde_arr_t *arr, ocaml_serde_node_t **out_node) {
  ocaml_serde_error_t rc;
  if (out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_arr_check(arr, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_node = NULL;
    return rc;
  }
  return ocaml_serde_dom_wrap_child(arr->root, arr->wrap_val, out_node);
}

/**
 * @brief Queries the element count of a JSON array.
 * @param[in] arr Live JSON array handle.
 * @param[out] out_count Receives element count.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_count(const ocaml_serde_arr_t *arr, size_t *out_count) {
  ocaml_serde_error_t rc;
  if (out_count == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_arr_check(arr, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  {
    cdd_c_error_t crc = cdd_json_array_get_count(arr->arr, out_count);
    (void)crc;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Retrieves a ref-counted child node at 0-based index `idx`.
 * @param[in] arr Live JSON array handle.
 * @param[in] idx Zero-based element index.
 * @param[out] out_val Receives ref-counted child node handle.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_arr_get(
    const ocaml_serde_arr_t *arr, size_t idx, ocaml_serde_node_t **out_val) {
  JSON_Value *elem = NULL;
  ocaml_serde_error_t rc;
  if (out_val == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_arr_check(arr, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_val = NULL;
    return rc;
  }
  if (cdd_json_array_get_value(arr->arr, idx, &elem) != CDD_C_SUCCESS) {
    *out_val = NULL;
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  return ocaml_serde_dom_wrap_child(arr->root, elem, out_val);
}

/**
 * @brief Appends a deep copy of `val` to the end of `arr`.
 * @param[in] arr Mutable JSON array handle.
 * @param[in] val Element node handle to append.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_append(ocaml_serde_arr_t *arr, const ocaml_serde_node_t *val) {
  JSON_Value *cloned = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc = ocaml_serde_arr_check(arr, 1);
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
  crc = cdd_json_array_append_value(arr->arr, cloned);
  if (crc != CDD_C_SUCCESS) {
    cdd_c_error_t frc = cdd_json_value_free(cloned);
    (void)frc;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Inserts a deep copy of `val` at index `idx` (`0 <= idx <= count`).
 * @param[in] arr Mutable JSON array handle.
 * @param[in] idx Insertion index.
 * @param[in] val Element node handle to insert.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` /
 * `BORROWED_IMMUTABLE`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_arr_insert(
    ocaml_serde_arr_t *arr, size_t idx, const ocaml_serde_node_t *val) {
  JSON_Value *cloned = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc = ocaml_serde_arr_check(arr, 1);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  rc = ocaml_serde_node_check(val, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (idx > arr->arr->count) {
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  if (cdd_json_value_deep_copy(val->val, &cloned) != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_MEMORY;
  }
  crc = cdd_json_array_insert_value(arr->arr, idx, cloned);
  if (crc != CDD_C_SUCCESS) {
    cdd_c_error_t frc = cdd_json_value_free(cloned);
    (void)frc;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Replaces element `idx` with a deep copy of `val` and increments root
 * mutation epoch.
 * @param[in] arr Mutable JSON array handle.
 * @param[in] idx Element index to replace.
 * @param[in] val Replacement node handle.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` /
 * `BORROWED_IMMUTABLE`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_arr_replace(
    ocaml_serde_arr_t *arr, size_t idx, const ocaml_serde_node_t *val) {
  JSON_Value *cloned = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc = ocaml_serde_arr_check(arr, 1);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  rc = ocaml_serde_node_check(val, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (idx >= arr->arr->count) {
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  if (cdd_json_value_deep_copy(val->val, &cloned) != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_MEMORY;
  }
  crc = cdd_json_array_replace_value(arr->arr, idx, cloned);
  (void)crc;
  arr->root->mutation_epoch++;
  if (!arr->is_root_handle) {
    arr->snapshot_epoch = arr->root->mutation_epoch;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Removes element `idx` from `arr` and increments root mutation epoch.
 * @param[in] arr Mutable JSON array handle.
 * @param[in] idx Element index to remove.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` /
 * `BORROWED_IMMUTABLE`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_remove(ocaml_serde_arr_t *arr, size_t idx) {
  ocaml_serde_error_t rc = ocaml_serde_arr_check(arr, 1);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (cdd_json_array_remove(arr->arr, idx) != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  arr->root->mutation_epoch++;
  if (!arr->is_root_handle) {
    arr->snapshot_epoch = arr->root->mutation_epoch;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Clears all elements from `arr` and increments root mutation epoch.
 * @param[in] arr Mutable JSON array handle.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_clear(ocaml_serde_arr_t *arr) {
  ocaml_serde_error_t rc = ocaml_serde_arr_check(arr, 1);
  cdd_c_error_t crc;
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  crc = cdd_json_array_clear(arr->arr);
  (void)crc;
  arr->root->mutation_epoch++;
  if (!arr->is_root_handle) {
    arr->snapshot_epoch = arr->root->mutation_epoch;
  }
  return OCAML_SERDE_OK;
}
