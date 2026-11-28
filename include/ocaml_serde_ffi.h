/**
 * @file ocaml_serde_ffi.h
 * @module ocaml_serde_ffi
 * @brief Complete strongly-typed ISO C89 FFI facade exporting `cdd-c` JSON DOM,
 * `@serde` case/enum reflection, `cdd_type_info` struct reflection, and
 * 5-dialect SQL DDL/DML/hydration primitives to OCaml 5.5+.
 */

#ifndef OCAML_SERDE_FFI_H
/** @brief Header include guard for `ocaml_serde_ffi.h`. */
#define OCAML_SERDE_FFI_H

/* clang-format off */
#include "ocaml_serde_export.h"
#include "ocaml_serde_error.h"
#include "ocaml_serde_types.h"
/* clang-format on */

#ifdef __cplusplus
extern "C" {
#endif /* __cplusplus */

/* ==========================================================================
 * 0. Allocator Tracking, Deterministic OOM Injection & Version
 *    (`src/c/ocaml_serde_alloc.c`)
 * ========================================================================== */

/**
 * @brief Schedules a deterministic allocation failure on the `step`-th future
 * allocation (`<= 0` disables fault injection).
 * @param[in] step 1-based countdown step at which allocation returns OOM.
 * @return `OCAML_SERDE_OK` on success.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_test_set_fail_alloc_at(int32_t step);

/**
 * @brief Disables OOM fault injection and reports currently live internal heap
 * blocks allocated through the `ocaml-serde` / `cdd-c` tracked allocator.
 * @param[out] out_live_blocks Receives count of unfreed internal blocks.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_INVALID_ARGUMENT`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_test_reset_alloc(int64_t *out_live_blocks);

/**
 * @brief Frees a C heap string or byte buffer returned by an `ocaml-serde` FFI
 * serializer when called directly from C or `ctypes`.
 * @param[in] ptr Heap string/buffer pointer (safe no-op if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_free_cstring(char *ptr);

/**
 * @brief Queries the static semantic version string of `ocaml-serde`.
 * @param[out] out_ver Receives static NUL-terminated version string.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_INVALID_ARGUMENT`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_version(const char **out_ver);

/* ==========================================================================
 * 1. JSON DOM Values & Raw `JSON_Value *` Interop
 *    (`src/c/ocaml_serde_dom_value.c`)
 * ========================================================================== */

/**
 * @brief Releases an `ocaml_serde_node_t` handle and decrements its root
 * envelope reference count.
 * @param[in] node DOM node handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_close(ocaml_serde_node_t *node);

/**
 * @brief Allocates a new mutable `null` JSON DOM node.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_null(ocaml_serde_node_t **out_node);

/**
 * @brief Allocates a new mutable boolean JSON DOM node.
 * @param[in] val Boolean flag (`0` for `false`, non-zero for `true`).
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_bool(int val, ocaml_serde_node_t **out_node);

/**
 * @brief Allocates a new mutable IEEE-754 finite `double` JSON DOM node
 * (rejecting `NaN` and `Infinity` with `NUMERIC_OVERFLOW`).
 * @param[in] val Finite floating-point value.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_float(double val, ocaml_serde_node_t **out_node);

/**
 * @brief Allocates a new mutable lossless `int64_t` JSON DOM node.
 * @param[in] val Signed 64-bit integer.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_i64(int64_t val, ocaml_serde_node_t **out_node);

/**
 * @brief Allocates a new mutable lossless `uint64_t` JSON DOM node.
 * @param[in] val Unsigned 64-bit integer.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_u64(uint64_t val, ocaml_serde_node_t **out_node);

/**
 * @brief Allocates a new mutable lossless signed 128-bit integer DOM node.
 * @param[in] val Signed 128-bit integer POD pointer.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_i128(const ocaml_serde_i128_pod_t *val,
                          ocaml_serde_node_t **out_node);

/**
 * @brief Allocates a new mutable lossless unsigned 128-bit integer DOM node.
 * @param[in] val Unsigned 128-bit integer POD pointer.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_u128(const ocaml_serde_u128_pod_t *val,
                          ocaml_serde_node_t **out_node);

/**
 * @brief Allocates a new mutable JSON number node preserving an exact decimal
 * or arbitrary-precision numeric lexeme string.
 * @param[in] lexeme Valid RFC 8259 numeric literal string.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_PARSE`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_raw_number(const char *lexeme,
                                ocaml_serde_node_t **out_node);

/**
 * @brief Allocates a new mutable binary-safe JSON string node (preserving
 * embedded NUL bytes).
 * @param[in] bytes Source UTF-8 / byte buffer.
 * @param[in] len Byte length of `bytes`.
 * @param[out] out_node Receives the newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_bytes(const uint8_t *bytes, size_t len,
                           ocaml_serde_node_t **out_node);

/**
 * @brief Allocates a new mutable empty JSON object node.
 * @param[out] out_node Receives the newly allocated DOM object node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_object(ocaml_serde_node_t **out_node);

/**
 * @brief Allocates a new mutable empty JSON array node.
 * @param[out] out_node Receives the newly allocated DOM array node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_new_array(ocaml_serde_node_t **out_node);

/**
 * @brief Deep-copies any live DOM node into an independent owned mutable root.
 * @param[in] node Source DOM node handle.
 * @param[out] out_copy Receives newly allocated deep-copied DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_deep_copy(const ocaml_serde_node_t *node,
                           ocaml_serde_node_t **out_copy);

/**
 * @brief Tests structural equality of two live JSON DOM nodes.
 * @param[in] a First DOM node handle.
 * @param[in] b Second DOM node handle.
 * @param[out] out_equal Receives `1` if structurally equal, `0` otherwise.
 * @return `OCAML_SERDE_OK` on success, or handle/argument error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_equals(const ocaml_serde_node_t *a,
                        const ocaml_serde_node_t *b, int *out_equal);

/**
 * @brief Queries the runtime JSON value kind (`ocaml_serde_json_kind_t`) of a
 * DOM node.
 * @param[in] node DOM node handle.
 * @param[out] out_kind Receives `OCAML_SERDE_JSON_*` kind integer.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_kind(const ocaml_serde_node_t *node, int *out_kind);

/**
 * @brief Queries the numeric storage subtype (`ocaml_serde_num_kind_t`) of a
 * JSON number node.
 * @param[in] node JSON number DOM node handle.
 * @param[out] out_num_kind Receives `OCAML_SERDE_NUM_*` subtype integer.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_num_kind(const ocaml_serde_node_t *node,
                              int *out_num_kind);

/**
 * @brief Reads a boolean value from a JSON boolean DOM node.
 * @param[in] node JSON boolean DOM node handle.
 * @param[out] out_val Receives `0` or `1`.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_bool(const ocaml_serde_node_t *node, int *out_val);

/**
 * @brief Reads an IEEE-754 `double` from a JSON number DOM node.
 * @param[in] node JSON number DOM node handle.
 * @param[out] out_val Receives floating-point value.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_float(const ocaml_serde_node_t *node, double *out_val);

/**
 * @brief Reads a lossless `int64_t` from a JSON number DOM node.
 * @param[in] node JSON number DOM node handle.
 * @param[out] out_val Receives signed 64-bit integer.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`/`NUMERIC_OVERFLOW`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_i64(const ocaml_serde_node_t *node, int64_t *out_val);

/**
 * @brief Reads a lossless `uint64_t` from a JSON number DOM node.
 * @param[in] node JSON number DOM node handle.
 * @param[out] out_val Receives unsigned 64-bit integer.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`/`NUMERIC_OVERFLOW`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_u64(const ocaml_serde_node_t *node, uint64_t *out_val);

/**
 * @brief Reads a lossless signed 128-bit integer from a JSON number DOM node.
 * @param[in] node JSON number DOM node handle.
 * @param[out] out_val Receives signed 128-bit POD value.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`/`NUMERIC_OVERFLOW`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_i128(const ocaml_serde_node_t *node,
                          ocaml_serde_i128_pod_t *out_val);

/**
 * @brief Reads a lossless unsigned 128-bit integer from a JSON number DOM node.
 * @param[in] node JSON number DOM node handle.
 * @param[out] out_val Receives unsigned 128-bit POD value.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`/`NUMERIC_OVERFLOW`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_u128(const ocaml_serde_node_t *node,
                          ocaml_serde_u128_pod_t *out_val);

/**
 * @brief Reads the exact raw numeric lexeme string of a JSON number DOM node.
 * @param[in] node JSON number DOM node handle.
 * @param[out] out_lexeme Receives heap-allocated numeric lexeme string.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_raw_number(const ocaml_serde_node_t *node,
                                char **out_lexeme);

/**
 * @brief Reads binary-safe string bytes (preserving embedded NULs) from a JSON
 * string DOM node.
 * @param[in] node JSON string DOM node handle.
 * @param[out] out_bytes Receives newly allocated byte copy.
 * @param[out] out_len Receives exact byte length.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_bytes(const ocaml_serde_node_t *node, uint8_t **out_bytes,
                           size_t *out_len);

/**
 * @brief Queries the 1-based line, column, and byte offset of a parsed DOM
 * node.
 * @param[in] node DOM node handle.
 * @param[out] out_loc Receives source span coordinates POD.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_get_location(const ocaml_serde_node_t *node,
                              ocaml_serde_loc_pod_t *out_loc);

/**
 * @brief Obtains a ref-counted `ocaml_serde_obj_t` view of a JSON object node.
 * @param[in] node JSON object DOM node handle.
 * @param[out] out_obj Receives ref-counted object handle keeping root alive.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_as_object(const ocaml_serde_node_t *node,
                           ocaml_serde_obj_t **out_obj);

/**
 * @brief Obtains a ref-counted `ocaml_serde_arr_t` view of a JSON array node.
 * @param[in] node JSON array DOM node handle.
 * @param[out] out_arr Receives ref-counted array handle keeping root alive.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_as_array(const ocaml_serde_node_t *node,
                          ocaml_serde_arr_t **out_arr);

/**
 * @brief Takes ownership of an external `JSON_Value *` pointer (`uintptr_t`)
 * without copying (`c-rest-framework` zero-copy import).
 * @param[in] raw_json_value Non-zero `JSON_Value *` address cast to
 * `uintptr_t`.
 * @param[out] out_node Receives owned mutable DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT` if `0`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_take_ptr(uintptr_t raw_json_value,
                          ocaml_serde_node_t **out_node);

/**
 * @brief Borrows an external `JSON_Value *` pointer (`uintptr_t`) without
 * taking ownership (frees neither on `close` nor on GC finalization).
 * @param[in] raw_json_value Non-zero `JSON_Value *` address cast to
 * `uintptr_t`.
 * @param[in] writable Non-zero to permit mutation, `0` for read-only borrow.
 * @param[out] out_node Receives borrowed DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT` if `0`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_borrow_ptr(uintptr_t raw_json_value, int writable,
                            ocaml_serde_node_t **out_node);

/**
 * @brief Transfers ownership of a root owned `JSON_Value *` out of `node`,
 * invalidating `node` and any outstanding child handles.
 * @param[in] node Owned root DOM node handle.
 * @param[out] out_raw_ptr Receives the raw `JSON_Value *` address.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE` /
 * `INVALID_ARGUMENT` if `node` is a non-root child or borrowed handle.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_into_ptr(ocaml_serde_node_t *node, uintptr_t *out_raw_ptr);

/**
 * @brief Inspects the underlying `JSON_Value *` address without transferring
 * ownership.
 * @param[in] node Live DOM node handle.
 * @param[out] out_raw_ptr Receives the borrowed `JSON_Value *` address.
 * @return `OCAML_SERDE_OK` on success, or handle error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_as_ptr(const ocaml_serde_node_t *node, uintptr_t *out_raw_ptr);

/* ==========================================================================
 * 2. JSON Object Operations (`src/c/ocaml_serde_dom_object.c`)
 * ========================================================================== */

/**
 * @brief Releases an `ocaml_serde_obj_t` handle and decrements its root ref.
 * @param[in] obj Object handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_close(ocaml_serde_obj_t *obj);

/**
 * @brief Wraps an `ocaml_serde_obj_t` back into a ref-counted
 * `ocaml_serde_node_t`.
 * @param[in] obj Live JSON object handle.
 * @param[out] out_node Receives ref-counted node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_to_node(const ocaml_serde_obj_t *obj,
                        ocaml_serde_node_t **out_node);

/**
 * @brief Queries the number of key-value pairs in a JSON object.
 * @param[in] obj Live JSON object handle.
 * @param[out] out_count Receives member count.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_count(const ocaml_serde_obj_t *obj, size_t *out_count);

/**
 * @brief Retrieves the member key and child node at 0-based insertion index
 * `idx`.
 * @param[in] obj Live JSON object handle.
 * @param[in] idx Zero-based entry index.
 * @param[out] out_key Receives newly allocated key string.
 * @param[out] out_val Receives ref-counted child node handle.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_entry_at(const ocaml_serde_obj_t *obj, size_t idx,
                         char **out_key, ocaml_serde_node_t **out_val);

/**
 * @brief Checks whether `key` (or dot-separated path when `use_dot != 0`)
 * exists in `obj`.
 * @param[in] obj Live JSON object handle.
 * @param[in] key Property key or dot path.
 * @param[in] use_dot Non-zero for `dothas`, `0` for exact key lookup.
 * @param[out] out_has Receives `1` if present, `0` if absent.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_has(const ocaml_serde_obj_t *obj, const char *key, int use_dot,
                    int *out_has);

/**
 * @brief Looks up a child node by `key` (or dot path when `use_dot != 0`).
 * @param[in] obj Live JSON object handle.
 * @param[in] key Property key or dot path.
 * @param[in] use_dot Non-zero for `dotget`, `0` for exact key lookup.
 * @param[out] out_val Receives ref-counted child node handle.
 * @return `OCAML_SERDE_OK` if found, or `NOT_FOUND`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_get(const ocaml_serde_obj_t *obj, const char *key, int use_dot,
                    ocaml_serde_node_t **out_val);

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
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_set(ocaml_serde_obj_t *obj, const char *key, int use_dot,
                    const ocaml_serde_node_t *val);

/**
 * @brief Removes a property (or dot path when `use_dot != 0`) from `obj` and
 * increments the root mutation epoch.
 * @param[in] obj Mutable JSON object handle.
 * @param[in] key Property key or dot path to remove.
 * @param[in] use_dot Non-zero for `dotremove`, `0` for exact key removal.
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / `BORROWED_IMMUTABLE`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_remove(ocaml_serde_obj_t *obj, const char *key, int use_dot);

/**
 * @brief Removes all entries from `obj` and increments root mutation epoch.
 * @param[in] obj Mutable JSON object handle.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_clear(ocaml_serde_obj_t *obj);

/* ==========================================================================
 * 3. JSON Array Operations (`src/c/ocaml_serde_dom_array.c`)
 * ========================================================================== */

/**
 * @brief Releases an `ocaml_serde_arr_t` handle and decrements its root ref.
 * @param[in] arr Array handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_close(ocaml_serde_arr_t *arr);

/**
 * @brief Wraps an `ocaml_serde_arr_t` back into a ref-counted
 * `ocaml_serde_node_t`.
 * @param[in] arr Live JSON array handle.
 * @param[out] out_node Receives ref-counted node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_to_node(const ocaml_serde_arr_t *arr,
                        ocaml_serde_node_t **out_node);

/**
 * @brief Queries the element count of a JSON array.
 * @param[in] arr Live JSON array handle.
 * @param[out] out_count Receives element count.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_count(const ocaml_serde_arr_t *arr, size_t *out_count);

/**
 * @brief Retrieves a ref-counted child node at 0-based index `idx`.
 * @param[in] arr Live JSON array handle.
 * @param[in] idx Zero-based element index.
 * @param[out] out_val Receives ref-counted child node handle.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_get(const ocaml_serde_arr_t *arr, size_t idx,
                    ocaml_serde_node_t **out_val);

/**
 * @brief Appends a deep copy of `val` to the end of `arr`.
 * @param[in] arr Mutable JSON array handle.
 * @param[in] val Element node handle to append.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_append(ocaml_serde_arr_t *arr, const ocaml_serde_node_t *val);

/**
 * @brief Inserts a deep copy of `val` at index `idx` (`0 <= idx <= count`).
 * @param[in] arr Mutable JSON array handle.
 * @param[in] idx Insertion index.
 * @param[in] val Element node handle to insert.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` /
 * `BORROWED_IMMUTABLE`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_insert(ocaml_serde_arr_t *arr, size_t idx,
                       const ocaml_serde_node_t *val);

/**
 * @brief Replaces element `idx` with a deep copy of `val` and increments root
 * mutation epoch.
 * @param[in] arr Mutable JSON array handle.
 * @param[in] idx Element index to replace.
 * @param[in] val Replacement node handle.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` /
 * `BORROWED_IMMUTABLE`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_replace(ocaml_serde_arr_t *arr, size_t idx,
                        const ocaml_serde_node_t *val);

/**
 * @brief Removes element `idx` from `arr` and increments root mutation epoch.
 * @param[in] arr Mutable JSON array handle.
 * @param[in] idx Element index to remove.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` /
 * `BORROWED_IMMUTABLE`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_remove(ocaml_serde_arr_t *arr, size_t idx);

/**
 * @brief Clears all elements from `arr` and increments root mutation epoch.
 * @param[in] arr Mutable JSON array handle.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_clear(ocaml_serde_arr_t *arr);

/* ==========================================================================
 * 4. JSON / JSONC Parsing & JCS Serialization
 *    (`src/c/ocaml_serde_json_parse_ser.c`)
 * ========================================================================== */

/**
 * @brief Parses a byte slice of UTF-8 JSON / JSONC using `opts` and populates
 * structured error coordinates in `out_err` when parsing fails (`pe_line == 0`
 * on success; returns `OCAML_SERDE_OK` with `out_err` when `out_node` succeeds,
 * or specific parse/depth/duplicate-key error on failure).
 * @param[in] bytes UTF-8 JSON byte buffer.
 * @param[in] len Byte length of `bytes`.
 * @param[in] opts Parser configuration POD.
 * @param[out] out_node Receives parsed root DOM node (`NULL` on parse failure).
 * @param[out] out_err Receives structured line/col/offset diagnostics.
 * @return `OCAML_SERDE_OK` on success, or `PARSE` / `DUPLICATE_KEY` /
 * `MAX_DEPTH` / `MEMORY`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_json_parse_slice(const uint8_t *bytes, size_t len,
                             const ocaml_serde_parse_opts_pod_t *opts,
                             ocaml_serde_node_t **out_node,
                             ocaml_serde_parse_err_pod_t *out_err);

/**
 * @brief Parses a slice of a zero-copy OCaml `Bigstring` (`Bigarray.Array1`)
 * while releasing the OCaml 5 runtime domain lock.
 * @blocking
 * @param[in] bigbuf Rooted `Bigstring` data pointer.
 * @param[in] offset Starting byte offset in `bigbuf`.
 * @param[in] len Number of bytes to parse from `bigbuf + offset`.
 * @param[in] opts Parser configuration POD.
 * @param[out] out_node Receives parsed root DOM node.
 * @param[out] out_err Receives structured line/col/offset diagnostics.
 * @return `OCAML_SERDE_OK` on success, or parse/memory error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_json_parse_bigstring(const ocaml_serde_bigbytes_t *bigbuf,
                                 size_t offset, size_t len,
                                 const ocaml_serde_parse_opts_pod_t *opts,
                                 ocaml_serde_node_t **out_node,
                                 ocaml_serde_parse_err_pod_t *out_err);

/**
 * @brief Parses a JSON file directly from disk while releasing the OCaml 5
 * domain lock.
 * @blocking
 * @param[in] path Filesystem path to read.
 * @param[in] opts Parser configuration POD.
 * @param[out] out_node Receives parsed root DOM node.
 * @return `OCAML_SERDE_OK` on success, or `IO` / `PARSE` / `MEMORY`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_json_parse_file(const char *path,
                            const ocaml_serde_parse_opts_pod_t *opts,
                            ocaml_serde_node_t **out_node);

/**
 * @brief Serializes a JSON DOM node to a heap-allocated UTF-8 string in
 * compact (`mode = 0`), pretty (`mode = 1`), or RFC 8785 JCS canonical
 * (`mode = 2`) format.
 * @param[in] node Live DOM node handle.
 * @param[in] mode `0` = compact, `1` = pretty, `2` = RFC 8785 JCS canonical.
 * @param[out] out_json Receives newly allocated NUL-terminated JSON string.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_json_serialize(const ocaml_serde_node_t *node, int mode,
                           char **out_json);

/**
 * @brief Serializes a JSON DOM node directly into a caller-supplied zero-copy
 * `Bigstring` slice (`bigbuf + offset`, capacity `cap`) while releasing the
 * OCaml 5 domain lock.
 * @blocking
 * @param[in] node Live DOM node handle.
 * @param[in] mode `0` = compact, `1` = pretty, `2` = RFC 8785 JCS canonical.
 * @param[in,out] bigbuf Destination `Bigstring` buffer.
 * @param[in] offset Byte offset in `bigbuf`.
 * @param[in] cap Available byte capacity starting at `offset`.
 * @param[out] out_written Receives number of UTF-8 JSON bytes written.
 * @return `OCAML_SERDE_OK` on success, or `BUFFER_TOO_SMALL` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_json_serialize_bigstring(const ocaml_serde_node_t *node, int mode,
                                     ocaml_serde_bigbytes_t *bigbuf,
                                     size_t offset, size_t cap,
                                     size_t *out_written);

/**
 * @brief Writes a JSON DOM node to a filesystem path while releasing the OCaml
 * 5 domain lock.
 * @blocking
 * @param[in] node Live DOM node handle.
 * @param[in] path Destination file path.
 * @param[in] pretty Non-zero for pretty-printed formatting.
 * @return `OCAML_SERDE_OK` on success, or `IO` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_json_write_file(const ocaml_serde_node_t *node, const char *path,
                            int pretty);

/* ==========================================================================
 * 5. RFC 6901 Pointer, RFC 9535 JSONPath, RFC 7396 & RFC 6902 Patch
 *    (`src/c/ocaml_serde_json_query_patch.c`)
 * ========================================================================== */

/**
 * @brief Escapes a single raw string token into an RFC 6901 reference token
 * (`~` -> `~0`, `/` -> `~1`).
 * @param[in] token Raw unescaped token string.
 * @param[out] out_escaped Receives heap-allocated escaped token string.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_pointer_escape(const char *token, char **out_escaped);

/**
 * @brief Unescapes a single RFC 6901 reference token (`~1` -> `/`, `~0` ->
 * `~`).
 * @param[in] escaped Escaped RFC 6901 token string.
 * @param[out] out_token Receives heap-allocated unescaped token string.
 * @return `OCAML_SERDE_OK` on success, or `PARSE` on invalid `~` sequence.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_pointer_unescape(const char *escaped, char **out_token);

/**
 * @brief Evaluates an RFC 6901 JSON Pointer against `root` and returns a
 * ref-counted handle to the matched node.
 * @param[in] root Root DOM node handle.
 * @param[in] pointer RFC 6901 JSON Pointer string (`""`, `"/a/0"`, `"#/a"`).
 * @param[out] out_node Receives ref-counted matched DOM node handle.
 * @return `OCAML_SERDE_OK` if found, or `NOT_FOUND` / `INVALID_ARGUMENT`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_pointer_get(const ocaml_serde_node_t *root, const char *pointer,
                        ocaml_serde_node_t **out_node);

/**
 * @brief Sets or inserts a deep copy of `val` at `pointer` inside mutable
 * `root`, bumping mutation epoch.
 * @param[in] root Mutable root DOM node handle.
 * @param[in] pointer Non-empty RFC 6901 JSON Pointer path.
 * @param[in] val Value DOM node handle to copy and assign.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_pointer_set(ocaml_serde_node_t *root, const char *pointer,
                        const ocaml_serde_node_t *val);

/**
 * @brief Removes the target of `pointer` from mutable `root`, bumping mutation
 * epoch.
 * @param[in] root Mutable root DOM node handle.
 * @param[in] pointer Non-empty RFC 6901 JSON Pointer path.
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_pointer_remove(ocaml_serde_node_t *root, const char *pointer);

/**
 * @brief Evaluates an RFC 9535 JSONPath query (`$...`) against `root` and
 * returns a newly allocated owned JSON array node containing deep copies of all
 * matched nodes.
 * @param[in] root Root DOM node handle.
 * @param[in] expr RFC 9535 JSONPath query expression starting with `$`.
 * @param[out] out_nodelist_arr Receives owned JSON array DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `PARSE` / `NOT_SUPPORTED`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_jsonpath_query(const ocaml_serde_node_t *root, const char *expr,
                           ocaml_serde_node_t **out_nodelist_arr);

/**
 * @brief Applies an RFC 7396 JSON Merge Patch `patch` to `target`, returning a
 * newly allocated patched DOM tree without mutating `target`.
 * @param[in] target Source document DOM node handle.
 * @param[in] patch Merge patch DOM node handle.
 * @param[out] out_patched Receives newly allocated patched DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_merge_patch(const ocaml_serde_node_t *target,
                        const ocaml_serde_node_t *patch,
                        ocaml_serde_node_t **out_patched);

/**
 * @brief Computes an RFC 6902 JSON Patch array transforming `src` into `dst`.
 * @param[in] src Baseline document DOM node handle.
 * @param[in] dst Target document DOM node handle.
 * @param[out] out_patch_arr Receives newly allocated JSON array of patch ops.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_diff_json_patch(const ocaml_serde_node_t *src,
                            const ocaml_serde_node_t *dst,
                            ocaml_serde_node_t **out_patch_arr);

/**
 * @brief Applies an RFC 6902 JSON Patch array `patch_arr` to `doc`, returning
 * a newly allocated patched DOM tree (or `PATCH_TEST_FAILED` if a `test` op
 * fails).
 * @param[in] doc Original document DOM node handle.
 * @param[in] patch_arr JSON array DOM node of RFC 6902 operations.
 * @param[out] out_patched Receives newly allocated patched DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `PATCH_TEST_FAILED` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_apply_json_patch(const ocaml_serde_node_t *doc,
                             const ocaml_serde_node_t *patch_arr,
                             ocaml_serde_node_t **out_patched);

/* ==========================================================================
 * 6. JSON Schema Validation, NDJSON & Incremental Push Parser
 *    (`src/c/ocaml_serde_json_schema_stream.c`)
 * ========================================================================== */

/**
 * @brief Validates `instance` against a JSON Schema Draft 2020-12 / OpenAPI 3.2
 * `schema` DOM node (`JSONObject` or `JSONBoolean`).
 * @param[in] schema JSON Schema DOM node handle.
 * @param[in] instance JSON instance DOM node handle to validate.
 * @return `OCAML_SERDE_OK` if valid, or `SCHEMA_VALIDATION` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_schema_validate(const ocaml_serde_node_t *schema,
                            const ocaml_serde_node_t *instance);

/**
 * @brief Parses a single NDJSON line (ignoring trailing `\r`/`\n`) into an
 * owned DOM node.
 * @param[in] line NUL-terminated NDJSON record line.
 * @param[out] out_node Receives newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `PARSE` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_ndjson_parse_line(const char *line, ocaml_serde_node_t **out_node);

/**
 * @brief Parses a multi-line NDJSON document (skipping blank lines) into a JSON
 * array DOM node.
 * @param[in] ndjson_text NUL-terminated multi-line NDJSON payload.
 * @param[out] out_arr_node Receives newly allocated JSON array DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `PARSE` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_ndjson_parse_all(const char *ndjson_text,
                             ocaml_serde_node_t **out_arr_node);

/**
 * @brief Serializes a JSON array DOM node into a `\n`-delimited NDJSON string.
 * @param[in] arr_node JSON array DOM node handle.
 * @param[out] out_ndjson Receives heap-allocated NDJSON string.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_ndjson_serialize(const ocaml_serde_node_t *arr_node,
                             char **out_ndjson);

/**
 * @brief Allocates and initializes an incremental non-blocking push JSON
 * parser.
 * @param[out] out_push Receives newly allocated push parser handle.
 * @return `OCAML_SERDE_OK` on success, or `MEMORY`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_push_new(ocaml_serde_push_t **out_push);

/**
 * @brief Releases an `ocaml_serde_push_t` handle and its internal buffer.
 * @param[in] push Push parser handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_push_close(ocaml_serde_push_t *push);

/**
 * @brief Feeds a chunk of UTF-8 JSON bytes into an active push parser.
 * @param[in] push Active push parser handle.
 * @param[in] chunk Input byte chunk.
 * @param[in] len Byte length of `chunk`.
 * @return `OCAML_SERDE_OK` on success, or `MEMORY` / `CLOSED_HANDLE`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_push_feed(ocaml_serde_push_t *push, const uint8_t *chunk,
                      size_t len);

/**
 * @brief Queries current buffered byte length and container depth of `push`.
 * @param[in] push Active push parser handle.
 * @param[out] out_buffered Receives accumulated byte count.
 * @param[out] out_depth Receives current `{`/`[` nesting depth.
 * @return `OCAML_SERDE_OK` on success, or `CLOSED_HANDLE`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_push_status(const ocaml_serde_push_t *push, size_t *out_buffered,
                        int *out_depth);

/**
 * @brief Finalizes an incremental push parser, returning the parsed root DOM
 * node and resetting the push buffer for reuse.
 * @param[in] push Active push parser handle.
 * @param[out] out_node Receives newly allocated parsed DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `PARSE` / `MEMORY` / `CLOSED_HANDLE`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_push_finish(ocaml_serde_push_t *push,
                        ocaml_serde_node_t **out_node);

/* ==========================================================================
 * 7. Axis 3: `@serde` Case Rules & `cdd_enum_info` Engine
 *    (`src/c/ocaml_serde_case_enum.c`)
 * ========================================================================== */

/**
 * @brief Parses a case-rule name (`"snake_case"`, `"camelCase"`,
 * `"PascalCase"`,
 * `"SCREAMING_SNAKE_CASE"`, `"kebab-case"`, `"SCREAMING-KEBAB-CASE"`,
 * `"Train-Case"`, `"lowercase"`, `"UPPERCASE"`, `"none"`) into
 * `ocaml_serde_case_rule_t`.
 * @param[in] rule_str Case rule identifier string.
 * @param[out] out_rule Receives `OCAML_SERDE_CASE_*` integer tag.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_case_parse(const char *rule_str, int *out_rule);

/**
 * @brief Returns the canonical string spelling of a case rule tag.
 * @param[in] rule `OCAML_SERDE_CASE_*` integer tag.
 * @param[out] out_str Receives static canonical rule name.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_case_to_string(int rule, const char **out_str);

/**
 * @brief Rewrites `ident` according to `rule` via `cdd_serde_transform_case`.
 * @param[in] ident Source identifier string.
 * @param[in] rule `OCAML_SERDE_CASE_*` integer tag.
 * @param[out] out_transformed Receives heap-allocated rewritten identifier.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_case_transform(const char *ident, int rule, char **out_transformed);

/**
 * @brief Replaces all occurrences of non-empty `from_pat` with `to_pat` in
 * `input` via `cdd_serde_replace_str`.
 * @param[in] input Source string.
 * @param[in] from_pat Non-empty substring pattern to replace.
 * @param[in] to_pat Replacement substring.
 * @param[out] out_rewritten Receives heap-allocated rewritten string.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_str_replace(const char *input, const char *from_pat,
                        const char *to_pat, char **out_rewritten);

/**
 * @brief Allocates a dynamic `cdd_enum_info` builder handle with container-wide
 * `rename_all` case rule.
 * @param[in] name Enum type identifier (non-empty).
 * @param[in] rename_all_rule `OCAML_SERDE_CASE_*` rule tag.
 * @param[out] out_meta Receives newly allocated enum metadata handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_enum_meta_new(const char *name, int rename_all_rule,
                          ocaml_serde_enum_meta_t **out_meta);

/**
 * @brief Releases an `ocaml_serde_enum_meta_t` handle.
 * @param[in] meta Enum metadata handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_enum_meta_close(ocaml_serde_enum_meta_t *meta);

/**
 * @brief Appends a variant to an unsealed `ocaml_serde_enum_meta_t` builder.
 * @param[in] meta Unsealed enum metadata handle.
 * @param[in] name Variant identifier (non-empty).
 * @param[in] wire_override Optional explicit wire name (`""` to derive via
 * `rename_all`).
 * @param[in] int_val C integer enumerator tag.
 * @param[in] is_skip Non-zero if skipped during wire serde.
 * @param[in] is_other Non-zero if `@serde(other)` fallback variant.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_enum_meta_add_variant(ocaml_serde_enum_meta_t *meta,
                                  const char *name, const char *wire_override,
                                  int32_t int_val, int is_skip, int is_other);

/**
 * @brief Appends an accepted deserialization alias to the variant at
 * `variant_idx` on an unsealed `ocaml_serde_enum_meta_t`.
 * @param[in] meta Unsealed enum metadata handle.
 * @param[in] variant_idx Zero-based variant index.
 * @param[in] alias Non-empty alternative wire string.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_enum_meta_add_alias(ocaml_serde_enum_meta_t *meta,
                                size_t variant_idx, const char *alias);

/**
 * @brief Finalizes an `ocaml_serde_enum_meta_t` builder into a live immutable
 * `struct cdd_enum_info` table and optionally registers it globally when
 * `register_globally != 0`.
 * @param[in] meta Enum metadata handle to seal.
 * @param[in] register_globally Non-zero to register in `cdd_reflect` registry.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_enum_meta_seal(ocaml_serde_enum_meta_t *meta,
                           int register_globally);

/**
 * @brief Wraps a static C `const struct cdd_enum_info *` pointer (or looks up
 * by registered `name` when `raw_enum_info_ptr == 0`) into a borrowed
 * `ocaml_serde_enum_meta_t` handle.
 * @param[in] raw_enum_info_ptr Address of `struct cdd_enum_info` or `0`.
 * @param[in] lookup_name Registered enum name when `raw_enum_info_ptr == 0`.
 * @param[out] out_meta Receives borrowed sealed enum metadata handle.
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / `INVALID_ARGUMENT`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_enum_meta_from_c(uintptr_t raw_enum_info_ptr,
                             const char *lookup_name,
                             ocaml_serde_enum_meta_t **out_meta);

/**
 * @brief Resolves an integer enum value `int_val` to its canonical wire string
 * (failing with `SKIPPED_VARIANT` if `skip != 0`, or `UNKNOWN_VARIANT`).
 * @param[in] meta Sealed enum metadata handle.
 * @param[in] int_val Integer enumerator value.
 * @param[out] out_wire Receives heap-allocated canonical wire string.
 * @return `OCAML_SERDE_OK` on success, or `SKIPPED_VARIANT` /
 * `UNKNOWN_VARIANT`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_enum_to_wire(const ocaml_serde_enum_meta_t *meta, int32_t int_val,
                         char **out_wire);

/**
 * @brief Resolves a wire string (matching wire name, aliases, optional ASCII
 * `case_insensitive` fold, or `@serde(other)` fallback) to its integer tag.
 * @param[in] meta Sealed enum metadata handle.
 * @param[in] wire_str Input wire string to decode.
 * @param[in] case_insensitive Non-zero for ASCII case-insensitive matching.
 * @param[out] out_int_val Receives matched variant integer value.
 * @param[out] out_matched_other Receives `1` if `@serde(other)` matched, else
 * `0`.
 * @return `OCAML_SERDE_OK` on success, or `SKIPPED_VARIANT` /
 * `UNKNOWN_VARIANT`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_enum_of_wire(const ocaml_serde_enum_meta_t *meta,
                         const char *wire_str, int case_insensitive,
                         int32_t *out_int_val, int *out_matched_other);

/**
 * @brief Queries variant count and variant metadata at `idx` on a sealed enum.
 * @param[in] meta Sealed enum metadata handle.
 * @param[in] idx Zero-based variant index.
 * @param[out] out_count Receives total variant count.
 * @param[out] out_wire Receives heap-allocated wire string of variant `idx`.
 * @param[out] out_int_val Receives integer value of variant `idx`.
 * @param[out] out_is_skip Receives `1` if skipped, `0` otherwise.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_enum_variant_info(const ocaml_serde_enum_meta_t *meta, size_t idx,
                              size_t *out_count, char **out_wire,
                              int32_t *out_int_val, int *out_is_skip);

/* ==========================================================================
 * 8. Axis 2: Reflected C89 `cdd_type_info` & `C_struct` Serde Engine
 *    (`src/c/ocaml_serde_reflect_struct.c`)
 * ========================================================================== */

/**
 * @brief Allocates a dynamic `cdd_type_info` builder handle. If `struct_size`
 * is `0`, offsets and total size are laid out automatically as fields are
 * added!
 * @param[in] name Struct/union tag identifier (non-empty).
 * @param[in] struct_size Explicit `sizeof(struct T)` or `0` for auto-layout.
 * @param[in] is_union Non-zero if tagged union struct.
 * @param[in] tag_offset Byte offset of union `int` tag when `is_union != 0`.
 * @param[out] out_meta Receives newly allocated type metadata handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_type_meta_new(const char *name, size_t struct_size, int is_union,
                          size_t tag_offset,
                          ocaml_serde_type_meta_t **out_meta);

/**
 * @brief Releases an `ocaml_serde_type_meta_t` handle.
 * @param[in] meta Type metadata handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_type_meta_close(ocaml_serde_type_meta_t *meta);

/**
 * @brief Appends a scalar, string, enum, nested-object, or dynamic-array field
 * descriptor to an unsealed `ocaml_serde_type_meta_t` builder.
 * @param[in] meta Unsealed type metadata handle.
 * @param[in] name C field identifier (non-empty).
 * @param[in] wire_name Serialized wire name (`""` defaults to `name`).
 * @param[in] de_wire_name Deserialized wire name (`""` defaults to
 * `wire_name`).
 * @param[in] ref_name Referenced struct/enum name (`""` if none).
 * @param[in] default_val Optional default literal string (`""` if none).
 * @param[in] kind `OCAML_SERDE_FIELD_*` logical kind.
 * @param[in] elem_kind `OCAML_SERDE_FIELD_*` element kind when `kind == ARRAY`.
 * @param[in] explicit_offset Explicit byte offset (used when `struct_size >
 * 0`).
 * @param[in] explicit_size Explicit field byte width (`0` uses canonical C
 * width: 8 for int64/double/ptr, 4 for bool/enum).
 * @param[in] array_len_offset Companion `size_t` count offset for manual
 * arrays.
 * @param[in] spec Validation bounds and `@serde` attribute flags POD.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_type_meta_add_field(ocaml_serde_type_meta_t *meta, const char *name,
                                const char *wire_name, const char *de_wire_name,
                                const char *ref_name, const char *default_val,
                                int kind, int elem_kind, size_t explicit_offset,
                                size_t explicit_size, size_t array_len_offset,
                                const ocaml_serde_field_spec_pod_t *spec);

/**
 * @brief Appends a deserialization alias to field `field_idx` on an unsealed
 * `ocaml_serde_type_meta_t`.
 * @param[in] meta Unsealed type metadata handle.
 * @param[in] field_idx Zero-based field index.
 * @param[in] alias Non-empty alternative wire name.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_type_meta_add_alias(ocaml_serde_type_meta_t *meta, size_t field_idx,
                                const char *alias);

/**
 * @brief Seals a dynamic `ocaml_serde_type_meta_t` into a live `struct
 * cdd_type_info` descriptor and optionally registers it in `cdd_reflect`.
 * @param[in] meta Type metadata handle to seal.
 * @param[in] register_globally Non-zero to register in `cdd_reflect` registry.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_type_meta_seal(ocaml_serde_type_meta_t *meta,
                           int register_globally);

/**
 * @brief Wraps a static C `const struct cdd_type_info *` pointer (or looks up
 * by registered `lookup_name` when `raw_type_info_ptr == 0`) into a borrowed
 * `ocaml_serde_type_meta_t` handle.
 * @param[in] raw_type_info_ptr Address of `struct cdd_type_info` or `0`.
 * @param[in] lookup_name Registered struct name when `raw_type_info_ptr == 0`.
 * @param[out] out_meta Receives borrowed sealed type metadata handle.
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / `INVALID_ARGUMENT`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_type_meta_from_c(uintptr_t raw_type_info_ptr,
                             const char *lookup_name,
                             ocaml_serde_type_meta_t **out_meta);

/**
 * @brief Queries struct name, byte size, and field count of a sealed
 * `type_meta`.
 * @param[in] meta Sealed type metadata handle.
 * @param[out] out_name Receives heap-allocated struct name string.
 * @param[out] out_size Receives `sizeof` struct in bytes.
 * @param[out] out_n_fields Receives number of reflected fields.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_type_meta_info(const ocaml_serde_type_meta_t *meta, char **out_name,
                           size_t *out_size, size_t *out_n_fields);

/**
 * @brief Emits a Draft 2020-12 / OpenAPI 3.2 JSON Schema string for `meta` via
 * `cdd_reflect_to_json_schema`.
 * @param[in] meta Sealed type metadata handle.
 * @param[out] out_schema_json Receives heap-allocated JSON Schema string.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_type_meta_json_schema(const ocaml_serde_type_meta_t *meta,
                                  char **out_schema_json);

/**
 * @brief Allocates a default-initialized reflected C struct instance from
 * `meta` via `cdd_reflect_struct_default`.
 * @param[in] meta Sealed type metadata handle.
 * @param[out] out_inst Receives newly allocated reflected C struct instance.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_new(const ocaml_serde_type_meta_t *meta,
                       ocaml_serde_c_inst_t **out_inst);

/**
 * @brief Releases an `ocaml_serde_c_inst_t` handle (running
 * `cdd_reflect_struct_cleanup` + freeing struct memory when owned).
 * @param[in] inst Reflected C struct instance handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_close(ocaml_serde_c_inst_t *inst);

/**
 * @brief Imports a raw C struct pointer (`uintptr_t`) as an owned (`take != 0`)
 * or borrowed (`take == 0`) `ocaml_serde_c_inst_t` handle.
 * @param[in] meta Sealed type metadata handle describing `raw_struct_ptr`.
 * @param[in] raw_struct_ptr Non-zero C struct address.
 * @param[in] take Non-zero to take ownership, `0` to borrow.
 * @param[in] writable Non-zero to permit mutation when borrowing.
 * @param[out] out_inst Receives reflected C struct instance handle.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_from_ptr(const ocaml_serde_type_meta_t *meta,
                            uintptr_t raw_struct_ptr, int take, int writable,
                            ocaml_serde_c_inst_t **out_inst);

/**
 * @brief Queries the raw C struct address (`uintptr_t`) of `inst`.
 * @param[in] inst Live reflected C struct instance handle.
 * @param[out] out_raw_ptr Receives C struct pointer address.
 * @return `OCAML_SERDE_OK` on success, or `CLOSED_HANDLE`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_as_ptr(const ocaml_serde_c_inst_t *inst,
                          uintptr_t *out_raw_ptr);

/**
 * @brief Deep-copies `inst` via `cdd_reflect_struct_deepcopy`.
 * @param[in] inst Source reflected C struct instance.
 * @param[out] out_copy Receives newly allocated owned copy.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_deepcopy(const ocaml_serde_c_inst_t *inst,
                            ocaml_serde_c_inst_t **out_copy);

/**
 * @brief Tests structural equality of two reflected C struct instances via
 * `cdd_reflect_struct_eq`.
 * @param[in] a First C struct instance.
 * @param[in] b Second C struct instance.
 * @param[out] out_eq Receives `1` if equal, `0` otherwise.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_equals(const ocaml_serde_c_inst_t *a,
                          const ocaml_serde_c_inst_t *b, int *out_eq);

/**
 * @brief Validates all fields of `inst` against their `cdd_field_info`
 * constraints via `cdd_reflect_validate`.
 * @param[in] inst C struct instance to validate.
 * @return `OCAML_SERDE_OK` if valid, or `CONSTRAINT_VIOLATION` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_validate(const ocaml_serde_c_inst_t *inst);

/**
 * @brief Reads a signed 64-bit integer (or widened narrower int / enum / bool)
 * at nested path or field name `path` on `inst`.
 * @param[in] inst Live C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[out] out_val Receives signed 64-bit integer value.
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / `TYPE_MISMATCH`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_get_i64(const ocaml_serde_c_inst_t *inst, const char *path,
                           int64_t *out_val);

/**
 * @brief Writes a signed 64-bit integer (or narrower int / enum / bool) at
 * `path` on mutable `inst`.
 * @param[in] inst Mutable C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[in] val Signed 64-bit integer value to store.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_set_i64(ocaml_serde_c_inst_t *inst, const char *path,
                           int64_t val);

/**
 * @brief Reads a boolean (`0` or `1`) at `path` on `inst`.
 * @param[in] inst Live C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[out] out_val Receives `0` or `1`.
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / `TYPE_MISMATCH`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_get_bool(const ocaml_serde_c_inst_t *inst, const char *path,
                            int *out_val);

/**
 * @brief Writes a boolean (`0` or `1`) at `path` on mutable `inst`.
 * @param[in] inst Mutable C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[in] val Boolean value (`0` or non-zero).
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_set_bool(ocaml_serde_c_inst_t *inst, const char *path,
                            int val);

/**
 * @brief Reads a `double` at `path` on `inst`.
 * @param[in] inst Live C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[out] out_val Receives floating-point value.
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / `TYPE_MISMATCH`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_get_double(const ocaml_serde_c_inst_t *inst,
                              const char *path, double *out_val);

/**
 * @brief Writes a finite `double` at `path` on mutable `inst`.
 * @param[in] inst Mutable C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[in] val Finite floating-point value.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_set_double(ocaml_serde_c_inst_t *inst, const char *path,
                              double val);

/**
 * @brief Reads a nullable `char *` string field at `path` on `inst`.
 * @param[in] inst Live C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[out] out_is_null Receives `1` if field is `NULL`, `0` otherwise.
 * @param[out] out_str Receives heap-allocated string copy (`""` when `NULL`).
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / `TYPE_MISMATCH`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_get_string(const ocaml_serde_c_inst_t *inst,
                              const char *path, int *out_is_null,
                              char **out_str);

/**
 * @brief Writes a `char *` string field (or `NULL` when `is_null != 0`) at
 * `path` on mutable `inst`.
 * @param[in] inst Mutable C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[in] is_null Non-zero to assign `NULL`, `0` to duplicate `val`.
 * @param[in] val NUL-terminated string value when `is_null == 0`.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_set_string(ocaml_serde_c_inst_t *inst, const char *path,
                              int is_null, const char *val);

/**
 * @brief Serializes `inst` directly into a newly allocated JSON object DOM node
 * via `cdd_reflect_to_json_object` (zero JSON text parsing!).
 * @param[in] inst Live C struct instance.
 * @param[out] out_dom_node Receives newly allocated JSON object DOM node.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_to_dom(const ocaml_serde_c_inst_t *inst,
                          ocaml_serde_node_t **out_dom_node);

/**
 * @brief Hydrates a newly allocated C struct instance of `meta` directly from
 * a JSON object DOM node via `cdd_reflect_from_json_object` (zero JSON text!).
 * @param[in] meta Sealed type metadata handle.
 * @param[in] dom_node JSON object DOM node handle.
 * @param[out] out_inst Receives newly allocated populated C struct instance.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_from_dom(const ocaml_serde_type_meta_t *meta,
                            const ocaml_serde_node_t *dom_node,
                            ocaml_serde_c_inst_t **out_inst);

/**
 * @brief Serializes `inst` to a compact JSON string (`format = 0`) or
 * `application/x-www-form-urlencoded` string (`format = 1`).
 * @param[in] inst Live C struct instance.
 * @param[in] format `0` = JSON string, `1` = `x-www-form-urlencoded`.
 * @param[out] out_wire Receives heap-allocated serialized string.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_serialize(const ocaml_serde_c_inst_t *inst, int format,
                             char **out_wire);

/**
 * @brief Deserializes a JSON string (`format = 0`), `x-www-form-urlencoded`
 * string (`format = 1`), or `\n`-separated CLI argument list (`format = 2`)
 * into a newly allocated C struct instance of `meta`.
 * @param[in] meta Sealed type metadata handle.
 * @param[in] format `0` = JSON, `1` = form-urlencoded, `2` = CLI flags.
 * @param[in] wire_input Input payload string.
 * @param[out] out_inst Receives newly allocated C struct instance.
 * @return `OCAML_SERDE_OK` on success, or `PARSE` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_deserialize(const ocaml_serde_type_meta_t *meta, int format,
                               const char *wire_input,
                               ocaml_serde_c_inst_t **out_inst);

/**
 * @brief Computes an RFC 7396 Merge Patch JSON string transforming `src` into
 * `dst` via `cdd_reflect_merge_patch`.
 * @param[in] src Baseline C struct instance.
 * @param[in] dst Modified C struct instance.
 * @param[out] out_patch_json Receives heap-allocated Merge Patch JSON string.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_diff_merge(const ocaml_serde_c_inst_t *src,
                              const ocaml_serde_c_inst_t *dst,
                              char **out_patch_json);

/**
 * @brief Applies an RFC 7396 Merge Patch (`is_json_patch = 0`) or RFC 6902 JSON
 * Patch (`is_json_patch = 1`) onto mutable `inst` in place.
 * @param[in] inst Mutable C struct instance.
 * @param[in] is_json_patch `0` for RFC 7396 Merge Patch, `1` for RFC 6902.
 * @param[in] patch_json Serialized patch JSON string.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_apply_patch(ocaml_serde_c_inst_t *inst, int is_json_patch,
                               const char *patch_json);

/* ==========================================================================
 * 9. Axis 4: 5-Dialect SQL Literals, Arrays, DDL, DML & Tabular Cell Buffer
 *    (`src/c/ocaml_serde_sql.c`)
 * ========================================================================== */

/**
 * @brief Quotes a SQL table or column identifier safely for `dialect` (`"id"`
 * with doubled `""` for SQLite/Postgres/Db2/ODBC, `` `id` `` with doubled
 * `` `` `` for MySQL).
 * @param[in] dialect `OCAML_SERDE_SQL_*` dialect tag.
 * @param[in] ident Non-empty identifier string (rejects embedded NUL).
 * @param[out] out_quoted Receives heap-allocated quoted SQL identifier.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_quote_ident(int dialect, const char *ident, char **out_quoted);

/**
 * @brief Formats a 1-based parameter placeholder for `dialect` (`$1..$N` on
 * `POSTGRES`, `?` on `SQLITE`/`MYSQL`/`DB2`/`ODBC`).
 * @param[in] dialect `OCAML_SERDE_SQL_*` dialect tag.
 * @param[in] param_index_1based 1-based parameter index (`>= 1`).
 * @param[out] out_placeholder Receives heap-allocated placeholder token.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_placeholder(int dialect, int32_t param_index_1based,
                            char **out_placeholder);

/**
 * @brief Encodes a JSON array DOM node of scalars/nulls into a PostgreSQL text
 * array wire literal (`as_array_ctor == 0`) or `ARRAY[...]` SQL expression
 * (`as_array_ctor != 0`).
 * @param[in] json_arr JSON array DOM node handle of scalar/null items.
 * @param[in] as_array_ctor `0` for braced PG wire text, `1` for `ARRAY[...]`.
 * @param[out] out_pg_wire Receives heap-allocated PostgreSQL array string.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_pg_array_encode(const ocaml_serde_node_t *json_arr,
                                int as_array_ctor, char **out_pg_wire);

/**
 * @brief Parses a PostgreSQL text array wire literal or `ARRAY[...]` SQL
 * expression into a JSON array DOM node of strings / numbers / booleans /
 * nulls (forcing all non-NULL elements to JSON strings when `string_mode !=
 * 0`).
 * @param[in] pg_wire PostgreSQL array literal text.
 * @param[in] string_mode Non-zero to emit all non-NULL elements as JSON
 * strings for exact caller-side `Scalar.t` decoding; `0` to auto-type scalars.
 * @param[out] out_json_arr Receives newly allocated JSON array DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `SQL_SYNTAX` / `MEMORY`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_pg_array_decode(const char *pg_wire, int string_mode,
                                ocaml_serde_node_t **out_json_arr);

/**
 * @brief Synthesizes a dialect-specific `CREATE TABLE` DDL statement from a
 * sealed `ocaml_serde_type_meta_t` schema.
 * @param[in] dialect `OCAML_SERDE_SQL_*` dialect tag.
 * @param[in] table_name Target SQL table name (defaults to struct name if
 * `""`).
 * @param[in] pk_column Optional primary-key column name (`""` if none).
 * @param[in] if_not_exists Non-zero to emit `IF NOT EXISTS` where supported.
 * @param[in] meta Sealed type metadata handle.
 * @param[out] out_ddl Receives heap-allocated SQL `CREATE TABLE` statement.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_emit_create_table(int dialect, const char *table_name,
                                  const char *pk_column, int if_not_exists,
                                  const ocaml_serde_type_meta_t *meta,
                                  char **out_ddl);

/**
 * @brief Parses a SQL `CREATE TABLE` DDL statement into a sealed dynamic
 * `ocaml_serde_type_meta_t` schema and extracts the unquoted table and primary
 * key column names.
 * @param[in] ddl_sql SQL `CREATE TABLE ... (...)` statement text.
 * @param[out] out_table_name Receives heap-allocated unquoted table name.
 * @param[out] out_pk_col Receives heap-allocated PK column name (`""` if none).
 * @param[out] out_meta Receives newly allocated sealed `type_meta` handle.
 * @return `OCAML_SERDE_OK` on success, or `SQL_SYNTAX` / `MEMORY`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_parse_create_table(const char *ddl_sql, char **out_table_name,
                                   char **out_pk_col,
                                   ocaml_serde_type_meta_t **out_meta);

/**
 * @brief Allocates a tabular `rows x cols` SQL cell buffer for rowset hydration
 * and parameterized DML binding.
 * @param[in] n_rows Initial row count (`>= 0`).
 * @param[in] n_cols Column count (`>= 1`).
 * @param[out] out_buf Receives newly allocated SQL buffer handle.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT` / `MEMORY`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_buf_new(size_t n_rows, size_t n_cols,
                        ocaml_serde_sql_buf_t **out_buf);

/**
 * @brief Releases an `ocaml_serde_sql_buf_t` handle and all owned cell bytes.
 * @param[in] buf SQL cell buffer handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_buf_close(ocaml_serde_sql_buf_t *buf);

/**
 * @brief Queries `(n_rows, n_cols)` dimensions of `buf`.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[out] out_rows Receives row count.
 * @param[out] out_cols Receives column count.
 * @return `OCAML_SERDE_OK` on success, or `CLOSED_HANDLE`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_buf_dims(const ocaml_serde_sql_buf_t *buf, size_t *out_rows,
                         size_t *out_cols);

/**
 * @brief Sets the column identifier for column `col` (`0 <= col < n_cols`).
 * @param[in] buf Live SQL cell buffer handle.
 * @param[in] col Zero-based column index.
 * @param[in] col_name Non-empty column identifier.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` / `MEMORY`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_buf_set_col_name(ocaml_serde_sql_buf_t *buf, size_t col,
                                 const char *col_name);

/**
 * @brief Queries the column identifier for column `col`.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[in] col Zero-based column index.
 * @param[out] out_name Receives heap-allocated column name string.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_buf_get_col_name(const ocaml_serde_sql_buf_t *buf, size_t col,
                                 char **out_name);

/**
 * @brief Stores a `NULL`, `BOOL`, `I32`, `I64`, `U64`, or `F64` cell at
 * `(row, col)`.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[in] row Zero-based row index.
 * @param[in] col Zero-based column index.
 * @param[in] cell_kind `OCAML_SERDE_CELL_NULL | BOOL | I32 | I64 | U64 | F64`.
 * @param[in] i64_bits Integer/bool/uint64 payload bits.
 * @param[in] f64_val Floating-point payload when `cell_kind == CELL_F64`.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` / `NUMERIC_OVERFLOW`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_buf_set_scalar(ocaml_serde_sql_buf_t *buf, size_t row,
                               size_t col, int cell_kind, int64_t i64_bits,
                               double f64_val);

/**
 * @brief Stores a signed 128-bit integer cell at `(row, col)`.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[in] row Zero-based row index.
 * @param[in] col Zero-based column index.
 * @param[in] val Signed 128-bit POD value.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_buf_set_i128(ocaml_serde_sql_buf_t *buf, size_t row, size_t col,
                             const ocaml_serde_i128_pod_t *val);

/**
 * @brief Stores a 38-digit fixed-point decimal cell at `(row, col)`.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[in] row Zero-based row index.
 * @param[in] col Zero-based column index.
 * @param[in] dec Decimal POD value (`dec_scale` in `0..38`, `dec_is_nan == 0`).
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` / `NUMERIC_OVERFLOW`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_buf_set_decimal(ocaml_serde_sql_buf_t *buf, size_t row,
                                size_t col,
                                const ocaml_serde_decimal_pod_t *dec);

/**
 * @brief Stores a binary-safe `TEXT`, `BLOB`, `SCALAR_ARRAY`, or `JSON` byte
 * slice cell at `(row, col)`.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[in] row Zero-based row index.
 * @param[in] col Zero-based column index.
 * @param[in] cell_kind `CELL_TEXT | CELL_BLOB | CELL_SCALAR_ARRAY | CELL_JSON`.
 * @param[in] data Byte payload pointer.
 * @param[in] len Byte length of `data`.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` / `MEMORY`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_buf_set_bytes(ocaml_serde_sql_buf_t *buf, size_t row,
                              size_t col, int cell_kind, const uint8_t *data,
                              size_t len);

/**
 * @brief Inspects a cell at `(row, col)` in `buf`, returning its discriminator
 * tag and scalar/128-bit/decimal/byte payloads.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[in] row Zero-based row index.
 * @param[in] col Zero-based column index.
 * @param[out] out_kind Receives `OCAML_SERDE_CELL_*` tag.
 * @param[out] out_i64 Receives integer/bool/u64 bits.
 * @param[out] out_f64 Receives float64 payload.
 * @param[out] out_i128 Receives signed 128-bit POD.
 * @param[out] out_dec Receives 38-digit decimal POD.
 * @param[out] out_bytes Receives newly allocated byte payload (`TEXT`/`BLOB`).
 * @param[out] out_len Receives byte payload length.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` / `MEMORY`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_buf_get_cell(const ocaml_serde_sql_buf_t *buf, size_t row,
                             size_t col, int *out_kind, int64_t *out_i64,
                             double *out_f64, ocaml_serde_i128_pod_t *out_i128,
                             ocaml_serde_decimal_pod_t *out_dec,
                             uint8_t **out_bytes, size_t *out_len);

/**
 * @brief Formats cell `(row, col)` as a dialect-safe SQL literal (`NULL`,
 * `TRUE`/`1`, `'escaped''text'`, `X'...'`/`'\\x...'`, exact decimal, etc.).
 * @param[in] dialect `OCAML_SERDE_SQL_*` dialect tag.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[in] row Zero-based row index.
 * @param[in] col Zero-based column index.
 * @param[out] out_sql_lit Receives heap-allocated SQL literal string.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_cell_to_literal(int dialect, const ocaml_serde_sql_buf_t *buf,
                                size_t row, size_t col, char **out_sql_lit);

/**
 * @brief Parses a SQL literal token (`NULL`, `TRUE`/`FALSE`, integer, decimal,
 * `'...'` string, `X'...'` / `E'\\x...'` hex blob) into cell `(row, col)` of
 * `buf`.
 * @param[in] dialect `OCAML_SERDE_SQL_*` dialect tag.
 * @param[in] sql_lit SQL literal expression string.
 * @param[in] buf Target SQL cell buffer handle.
 * @param[in] row Destination row index.
 * @param[in] col Destination column index.
 * @return `OCAML_SERDE_OK` on success, or `SQL_SYNTAX` / `OUT_OF_BOUNDS`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_cell_of_literal(int dialect, const char *sql_lit,
                                ocaml_serde_sql_buf_t *buf, size_t row,
                                size_t col);

/**
 * @brief Converts all rows of `buf` into a JSON array of JSON objects keyed by
 * column names (zero intermediate text parsing!).
 * @param[in] buf Live SQL cell buffer handle.
 * @param[out] out_arr_node Receives newly allocated JSON array DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_buf_to_dom(const ocaml_serde_sql_buf_t *buf,
                           ocaml_serde_node_t **out_arr_node);

/**
 * @brief Populates a new `ocaml_serde_sql_buf_t` from a JSON array of JSON
 * objects (inferring union of column names in first-seen order when `cols_csv`
 * is `""`, or using comma-separated `cols_csv` column order).
 * @param[in] arr_node JSON array of objects DOM node handle.
 * @param[in] cols_csv Optional comma-separated column order (`""` to infer).
 * @param[out] out_buf Receives newly allocated populated SQL cell buffer.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_buf_from_dom(const ocaml_serde_node_t *arr_node,
                             const char *cols_csv,
                             ocaml_serde_sql_buf_t **out_buf);

/**
 * @brief Hydrates row `row` of `buf` directly into a reflected C struct
 * instance of `meta` (matching column names against field `wire_name`,
 * `de_wire_name`, `name`, and `aliases`; enforcing single-row cardinality when
 * `require_single_row != 0`).
 * @param[in] meta Sealed type metadata handle.
 * @param[in] buf Source SQL cell buffer handle.
 * @param[in] row Row index to hydrate (`0` when `require_single_row != 0`).
 * @param[in] require_single_row Non-zero to require `n_rows == 1`
 * (`SQL_CARDINALITY` on `0` or `> 1` rows).
 * @param[out] out_inst Receives newly allocated hydrated C struct instance.
 * @return `OCAML_SERDE_OK` on success, or `SQL_CARDINALITY` / `MISSING_FIELD` /
 * `TYPE_MISMATCH`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_hydrate_c_inst(const ocaml_serde_type_meta_t *meta,
                               const ocaml_serde_sql_buf_t *buf, size_t row,
                               int require_single_row,
                               ocaml_serde_c_inst_t **out_inst);

/**
 * @brief Dehydrates a reflected C struct instance `inst` into row `row` of
 * `buf` (populating column names on row `0`).
 * @param[in] inst Source reflected C struct instance.
 * @param[in] buf Destination SQL cell buffer (`n_cols` must match non-skipped
 * field count).
 * @param[in] row Destination row index in `buf`.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` / error code.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_dehydrate_c_inst(const ocaml_serde_c_inst_t *inst,
                                 ocaml_serde_sql_buf_t *buf, size_t row);

/**
 * @brief Synthesizes parameterized SQL DML statements across all 5 dialects:
 * - `dml_kind = 0`: `SELECT <cols> FROM <tbl> [WHERE <pk> = <p1>]`
 * - `dml_kind = 1`: `INSERT INTO <tbl> (<cols>) VALUES (...), ...` (`n_rows >=
 * 1` batch!)
 * - `dml_kind = 2`: `UPDATE <tbl> SET <dirty_cols> WHERE <pk> = <p_last>`
 * - `dml_kind = 3`: Dialect-native `UPSERT` (`ON CONFLICT DO UPDATE`, `ON
 * DUPLICATE KEY UPDATE`, or `MERGE INTO` for Db2/ODBC!)
 * - `dml_kind = 4`: ` <pk_or_col> IN (<p1>, ..., <pN>)` (or `1 = 0` when
 * `n_rows == 0`!)
 * @param[in] dialect `OCAML_SERDE_SQL_*` dialect tag.
 * @param[in] dml_kind DML operation kind (`0..4`).
 * @param[in] table_name SQL table name (ignored for `dml_kind == 4`).
 * @param[in] cols_csv Comma-separated column names (`col1,col2,...`).
 * @param[in] pk_col Primary-key or target `IN` column name (`""` if none).
 * @param[in] n_rows Row / element count (`>= 1` for INSERT, `>= 0` for IN).
 * @param[in] dirty_mask Bitmask of columns to include in `SET` when `dml_kind
 * == 2` (`-1` for all non-PK columns).
 * @param[out] out_sql Receives heap-allocated parameterized SQL statement.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT` / `NOT_SUPPORTED`.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_build_dml(int dialect, int dml_kind, const char *table_name,
                          const char *cols_csv, const char *pk_col,
                          size_t n_rows, int64_t dirty_mask, char **out_sql);

#ifdef __cplusplus
}
#endif /* __cplusplus */

#endif /* OCAML_SERDE_FFI_H */
