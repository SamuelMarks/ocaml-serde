/**
 * @file ocaml_serde_dom_object.c
 * @module ocaml_serde_dom_object
 * @brief Ref-counted, epoch-safe `JSON_Object` inspection, dot-path traversal,
 * and mutation wrappers.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
#include <string.h>
/* clang-format on */

/**
 * @brief Validates that `obj` is non-NULL, live, epoch-valid, and (when
 * `require_mut != 0`) mutable.
 * @param[in] obj DOM object handle to validate.
 * @param[in] require_mut Non-zero to require `root->is_mutable != 0`.
 * @return `OCAML_SERDE_OK` if valid, or handle error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_check(const ocaml_serde_obj_t *obj, int require_mut) {
  if (obj == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (obj->root->root_val == NULL) {
    return OCAML_SERDE_ERROR_INVALIDATED_HANDLE;
  }
  if (!obj->is_root_handle &&
      obj->snapshot_epoch != obj->root->mutation_epoch) {
    return OCAML_SERDE_ERROR_INVALIDATED_HANDLE;
  }
  if (require_mut && !obj->root->is_mutable) {
    return OCAML_SERDE_ERROR_BORROWED_IMMUTABLE;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Releases an `ocaml_serde_obj_t` handle and decrements its root ref.
 * @param[in] obj Object handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_close(ocaml_serde_obj_t *obj) {
  ocaml_serde_error_t rc;
  if (obj == NULL) {
    return OCAML_SERDE_OK;
  }
  rc = ocaml_serde_dom_root_adj_ref(obj->root, -1);
  (void)rc;
  return ocaml_serde_free(obj);
}

/**
 * @brief Wraps an `ocaml_serde_obj_t` back into a ref-counted
 * `ocaml_serde_node_t`.
 * @param[in] obj Live JSON object handle.
 * @param[out] out_node Receives ref-counted node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_obj_to_node(
    const ocaml_serde_obj_t *obj, ocaml_serde_node_t **out_node) {
  ocaml_serde_error_t rc;
  if (out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_obj_check(obj, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_node = NULL;
    return rc;
  }
  return ocaml_serde_dom_wrap_child(obj->root, obj->wrap_val, out_node);
}

/**
 * @brief Queries the number of key-value pairs in a JSON object.
 * @param[in] obj Live JSON object handle.
 * @param[out] out_count Receives member count.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_count(const ocaml_serde_obj_t *obj, size_t *out_count) {
  ocaml_serde_error_t rc;
  if (out_count == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_obj_check(obj, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  {
    cdd_c_error_t crc = cdd_json_object_get_count(obj->obj, out_count);
    (void)crc;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Retrieves the member key and child node at 0-based insertion index
 * `idx`.
 * @param[in] obj Live JSON object handle.
 * @param[in] idx Zero-based entry index.
 * @param[out] out_key Receives newly allocated key string.
 * @param[out] out_val Receives ref-counted child node handle.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_entry_at(const ocaml_serde_obj_t *obj, size_t idx,
                         char **out_key, ocaml_serde_node_t **out_val) {
  const char *kname = NULL;
  JSON_Value *cval = NULL;
  char *kcopy = NULL;
  ocaml_serde_error_t rc;
  if (out_key == NULL || out_val == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_obj_check(obj, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_key = NULL;
    *out_val = NULL;
    return rc;
  }
  if (cdd_json_object_get_name(obj->obj, idx, &kname) != CDD_C_SUCCESS) {
    *out_key = NULL;
    *out_val = NULL;
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  {
    cdd_c_error_t vrc = cdd_json_object_get_value_at(obj->obj, idx, &cval);
    (void)vrc;
  }
  rc = ocaml_serde_alloc_ffi_str_len(kname, obj->obj->name_lens[idx], &kcopy);
  if (rc != OCAML_SERDE_OK) {
    *out_key = NULL;
    *out_val = NULL;
    return rc;
  }
  rc = ocaml_serde_dom_wrap_child(obj->root, cval, out_val);
  if (rc != OCAML_SERDE_OK) {
    ocaml_serde_error_t frc = ocaml_serde_free_cstring(kcopy);
    (void)frc;
    *out_key = NULL;
    return rc;
  }
  *out_key = kcopy;
  return OCAML_SERDE_OK;
}

/**
 * @brief Checks whether `key` (or dot-separated path when `use_dot != 0`)
 * exists in `obj`.
 * @param[in] obj Live JSON object handle.
 * @param[in] key Property key or dot path.
 * @param[in] use_dot Non-zero for `dothas`, `0` for exact key lookup.
 * @param[out] out_has Receives `1` if present, `0` if absent.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_obj_has(
    const ocaml_serde_obj_t *obj, const char *key, int use_dot, int *out_has) {
  ocaml_serde_error_t rc;
  cdd_c_error_t crc;
  if (key == NULL || out_has == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_obj_check(obj, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  crc = use_dot ? cdd_json_object_dothas_value(obj->obj, key, out_has)
                : cdd_json_object_has_value(obj->obj, key, out_has);
  return crc == CDD_C_SUCCESS ? OCAML_SERDE_OK
                              : OCAML_SERDE_ERROR_INVALID_ARGUMENT;
}

/**
 * @brief Looks up a child node by `key` (or dot path when `use_dot != 0`).
 * @param[in] obj Live JSON object handle.
 * @param[in] key Property key or dot path.
 * @param[in] use_dot Non-zero for `dotget`, `0` for exact key lookup.
 * @param[out] out_val Receives ref-counted child node handle.
 * @return `OCAML_SERDE_OK` if found, or `NOT_FOUND`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_get(const ocaml_serde_obj_t *obj, const char *key, int use_dot,
                    ocaml_serde_node_t **out_val) {
  JSON_Value *cval = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (key == NULL || out_val == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_obj_check(obj, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_val = NULL;
    return rc;
  }
  crc = use_dot ? cdd_json_object_dotget_value(obj->obj, key, &cval)
                : cdd_json_object_get_value(obj->obj, key, &cval);
  if (crc != CDD_C_SUCCESS) {
    *out_val = NULL;
    return OCAML_SERDE_ERROR_NOT_FOUND;
  }
  return ocaml_serde_dom_wrap_child(obj->root, cval, out_val);
}

/**
 * @brief Sets or replaces a property on `obj` with a deep copy of `val` (or
 * along a dot path when `use_dot != 0`), bumping epoch if an existing key is
 * replaced.
 * @param[in] obj Mutable JSON object handle.
 * @param[in] key Property key or dot path.
 * @param[in] use_dot Non-zero for `dotset`, `0` for exact key assignment.
 * @param[in] val Source DOM value handle to copy into `obj`.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_set(ocaml_serde_obj_t *obj, const char *key, int use_dot,
                    const ocaml_serde_node_t *val) {
  JSON_Value *cloned = NULL;
  int existed = 0;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (key == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_obj_check(obj, 1);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  rc = ocaml_serde_node_check(val, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  crc = use_dot ? cdd_json_object_dothas_value(obj->obj, key, &existed)
                : cdd_json_object_has_value(obj->obj, key, &existed);
  (void)crc;
  if (cdd_json_value_deep_copy(val->val, &cloned) != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_MEMORY;
  }
  crc = use_dot ? cdd_json_object_dotset_value(obj->obj, key, cloned)
                : cdd_json_object_set_value(obj->obj, key, cloned);
  if (crc != CDD_C_SUCCESS) {
    cdd_c_error_t frc = cdd_json_value_free(cloned);
    (void)frc;
    return crc == CDD_C_ERROR_MEMORY ? OCAML_SERDE_ERROR_MEMORY
                                     : OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (existed) {
    obj->root->mutation_epoch++;
    if (!obj->is_root_handle) {
      obj->snapshot_epoch = obj->root->mutation_epoch;
    }
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Removes a property (or dot path when `use_dot != 0`) from `obj` and
 * increments the root mutation epoch.
 * @param[in] obj Mutable JSON object handle.
 * @param[in] key Property key or dot path to remove.
 * @param[in] use_dot Non-zero for `dotremove`, `0` for exact key removal.
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / `BORROWED_IMMUTABLE`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_remove(ocaml_serde_obj_t *obj, const char *key, int use_dot) {
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (key == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_obj_check(obj, 1);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  crc = use_dot ? cdd_json_object_dotremove(obj->obj, key)
                : cdd_json_object_remove(obj->obj, key);
  if (crc != CDD_C_SUCCESS) {
    return OCAML_SERDE_ERROR_NOT_FOUND;
  }
  obj->root->mutation_epoch++;
  if (!obj->is_root_handle) {
    obj->snapshot_epoch = obj->root->mutation_epoch;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Removes all entries from `obj` and increments root mutation epoch.
 * @param[in] obj Mutable JSON object handle.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_clear(ocaml_serde_obj_t *obj) {
  ocaml_serde_error_t rc = ocaml_serde_obj_check(obj, 1);
  cdd_c_error_t crc;
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  crc = cdd_json_object_clear(obj->obj);
  (void)crc;
  obj->root->mutation_epoch++;
  if (!obj->is_root_handle) {
    obj->snapshot_epoch = obj->root->mutation_epoch;
  }
  return OCAML_SERDE_OK;
}
