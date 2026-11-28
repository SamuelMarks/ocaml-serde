/**
 * @file ocaml_serde_internal.h
 * @module ocaml_serde_internal
 * @brief Private ISO C89 structures, ref-counted/epoch-validated envelopes, and
 * internal tracked-allocator prototypes shared across `src/c/ocaml_serde_*.c`.
 */

#ifndef OCAML_SERDE_INTERNAL_H
/** @brief Header include guard for `ocaml_serde_internal.h`. */
#define OCAML_SERDE_INTERNAL_H

/* clang-format off */
#include "ocaml_serde_ffi.h"
#include "c_cdd/context.h"
#include "c_cdd/int128.h"
#include "c_cdd/json_dom.h"
#include "c_cdd/reflect.h"
#include "classes/emit/enum.h"
#include "classes/parse/cdd_serde.h"
/* clang-format on */

/** @brief Semantic version constant for `ocaml-serde`. */
#define OCAML_SERDE_VERSION_STR "0.1.0"

/**
 * @brief Shared reference-counted and epoch-versioned envelope owning or
 * borrowing a `JSON_Value *` document tree.
 */
struct ocaml_serde_dom_root {
  /** @brief Root `JSON_Value *` pointer (`NULL` after `into_ptr` handoff). */
  JSON_Value *root_val;
  /** @brief Non-zero when `root_val` must be freed when `ref_count` hits 0. */
  int owns_root;
  /** @brief Non-zero when mutations are permitted on handles to this root. */
  int is_mutable;
  /** @brief Active handle reference count (`>= 1` while any handle lives). */
  long ref_count;
  /** @brief Monotonically increasing destructive-mutation epoch counter. */
  uint64_t mutation_epoch;
};

/**
 * @brief Concrete representation of opaque `ocaml_serde_node_t`.
 */
struct ocaml_serde_node {
  /** @brief Shared root ownership and epoch envelope. */
  struct ocaml_serde_dom_root *root;
  /** @brief Target `JSON_Value *` within `root`. */
  JSON_Value *val;
  /** @brief Non-zero if this handle directly targets `root->root_val`. */
  int is_root_handle;
  /** @brief Snapshot of `root->mutation_epoch` when child handle was minted. */
  uint64_t snapshot_epoch;
};

/**
 * @brief Concrete representation of opaque `ocaml_serde_obj_t`.
 */
struct ocaml_serde_obj {
  /** @brief Shared root ownership and epoch envelope. */
  struct ocaml_serde_dom_root *root;
  /** @brief Wrapping `JSON_Value *` for `obj`. */
  JSON_Value *wrap_val;
  /** @brief Underlying `JSON_Object *` pointer. */
  JSON_Object *obj;
  /** @brief Non-zero if `wrap_val` is `root->root_val`. */
  int is_root_handle;
  /** @brief Snapshot of `root->mutation_epoch` when handle was minted. */
  uint64_t snapshot_epoch;
};

/**
 * @brief Concrete representation of opaque `ocaml_serde_arr_t`.
 */
struct ocaml_serde_arr {
  /** @brief Shared root ownership and epoch envelope. */
  struct ocaml_serde_dom_root *root;
  /** @brief Wrapping `JSON_Value *` for `arr`. */
  JSON_Value *wrap_val;
  /** @brief Underlying `JSON_Array *` pointer. */
  JSON_Array *arr;
  /** @brief Non-zero if `wrap_val` is `root->root_val`. */
  int is_root_handle;
  /** @brief Snapshot of `root->mutation_epoch` when handle was minted. */
  uint64_t snapshot_epoch;
};

/**
 * @brief Concrete representation of opaque `ocaml_serde_push_t`.
 */
struct ocaml_serde_push {
  /** @brief Embedded `cdd-c` incremental push parser state. */
  struct cdd_json_push_parser parser;
};

/**
 * @brief Mutable per-variant builder entry inside `ocaml_serde_enum_meta_t`.
 */
struct ocaml_serde_enum_var_entry {
  /** @brief Owned C variant name string. */
  char *name;
  /** @brief Owned resolved wire name string. */
  char *wire_name;
  /** @brief Owned array of alias strings. */
  char **aliases;
  /** @brief Number of aliases in `aliases`. */
  size_t n_aliases;
  /** @brief Enumerator integer value. */
  int32_t value;
  /** @brief Non-zero if skipped in wire serde. */
  int is_skip;
  /** @brief Non-zero if `@serde(other)` fallback variant. */
  int is_other;
};

/**
 * @brief Concrete representation of opaque `ocaml_serde_enum_meta_t`.
 */
struct ocaml_serde_enum_meta {
  /** @brief Active `cdd_enum_info` pointer (points to `owned_info` or static C
   * descriptor). */
  const struct cdd_enum_info *info;
  /** @brief Non-zero if this handle owns heap storage in `owned_*`. */
  int is_owned;
  /** @brief Non-zero once `seal` has completed (or when imported from C). */
  int is_sealed;
  /** @brief Non-zero if registered in `cdd_reflect` global registry (in which
   * case descriptor memory stays pinned until process exit or registry clear).
   */
  int is_registered;
  /** @brief Container-level `CddSerdeCaseRule` integer tag. */
  int rename_all_rule;
  /** @brief Owned enum tag name. */
  char *owned_name;
  /** @brief Dynamic builder entries prior to/backing `owned_variants`. */
  struct ocaml_serde_enum_var_entry *entries;
  /** @brief Number of variants in `entries`. */
  size_t n_entries;
  /** @brief Capacity of `entries` array. */
  size_t cap_entries;
  /** @brief Sealed `cdd_enum_variant_info` array. */
  struct cdd_enum_variant_info *owned_variants;
  /** @brief Sealed `cdd_enum_info` struct. */
  struct cdd_enum_info owned_info;
};

/**
 * @brief Mutable per-field builder entry inside `ocaml_serde_type_meta_t`.
 */
struct ocaml_serde_field_entry {
  /** @brief Owned C field name. */
  char *name;
  /** @brief Owned serialized wire name. */
  char *wire_name;
  /** @brief Owned deserialized wire name. */
  char *de_wire_name;
  /** @brief Optional owned referenced struct/enum name. */
  char *ref_name;
  /** @brief Optional owned default value literal. */
  char *default_val;
  /** @brief Owned array of deserialization alias strings. */
  char **aliases;
  /** @brief Number of aliases in `aliases`. */
  size_t n_aliases;
  /** @brief Assembled `cdd_field_info` template. */
  struct cdd_field_info info;
};

/**
 * @brief Reference-counted backing store for dynamic `cdd_type_info` tables so
 * `c_inst` handles keep their `cdd_type_info` alive across GC cycles.
 */
struct ocaml_serde_type_core {
  /** @brief Active `cdd_type_info` pointer (`&owned_info` or static C ptr). */
  const struct cdd_type_info *info;
  /** @brief Reference count across `type_meta_t` and `c_inst_t` handles. */
  long ref_count;
  /** @brief Non-zero if heap-owned by `ocaml-serde`. */
  int is_owned;
  /** @brief Non-zero once sealed. */
  int is_sealed;
  /** @brief Non-zero if registered globally in `cdd_reflect`. */
  int is_registered;
  /** @brief Non-zero if layout offsets are auto-computed (`explicit_size==0`).
   */
  int auto_layout;
  /** @brief Current running byte offset for `auto_layout`. */
  size_t next_offset;
  /** @brief Owned struct tag name. */
  char *owned_name;
  /** @brief Builder field entries. */
  struct ocaml_serde_field_entry *entries;
  /** @brief Number of field entries. */
  size_t n_entries;
  /** @brief Capacity of `entries` array. */
  size_t cap_entries;
  /** @brief Sealed `cdd_field_info` table. */
  struct cdd_field_info *owned_fields;
  /** @brief Sealed `cdd_type_info` descriptor. */
  struct cdd_type_info owned_info;
};

/**
 * @brief Concrete representation of opaque `ocaml_serde_type_meta_t`.
 */
struct ocaml_serde_type_meta {
  /** @brief Shared ref-counted `type_core` pointer. */
  struct ocaml_serde_type_core *core;
};

/**
 * @brief Concrete representation of opaque `ocaml_serde_c_inst_t`.
 */
struct ocaml_serde_c_inst {
  /** @brief Retained `type_core` descriptor governing `data`. */
  struct ocaml_serde_type_core *core;
  /** @brief Pointer to live C struct instance bytes. */
  void *data;
  /** @brief Non-zero if `data` is owned and cleaned up on `close`. */
  int owns_data;
  /** @brief Non-zero if `data` may be mutated. */
  int is_mutable;
};

/**
 * @brief Single typed SQL cell inside `ocaml_serde_sql_buf_t`.
 */
struct ocaml_serde_sql_cell {
  /** @brief Active `ocaml_serde_sql_cell_kind_t` tag. */
  int kind;
  /** @brief Integer/boolean/uint64 payload bits. */
  int64_t i64_val;
  /** @brief IEEE-754 double payload. */
  double f64_val;
  /** @brief Signed 128-bit integer POD payload. */
  ocaml_serde_i128_pod_t i128_val;
  /** @brief 38-digit fixed-point decimal POD payload. */
  ocaml_serde_decimal_pod_t dec_val;
  /** @brief Owned heap byte buffer for `TEXT`/`BLOB`/`SCALAR_ARRAY`/`JSON`. */
  uint8_t *bytes;
  /** @brief Byte length of `bytes`. */
  size_t len;
};

/**
 * @brief Concrete representation of opaque `ocaml_serde_sql_buf_t`.
 */
struct ocaml_serde_sql_buf {
  /** @brief Number of rows (`>= 0`). */
  size_t n_rows;
  /** @brief Number of columns (`>= 1`). */
  size_t n_cols;
  /** @brief Array of `n_cols` owned column name strings. */
  char **col_names;
  /** @brief Row-major flat array of `n_rows * n_cols` cells (`NULL` when
   * `n_rows == 0`). */
  struct ocaml_serde_sql_cell *cells;
};

/* ==========================================================================
 * Internal Tracked Allocator, Handoff & Envelope Helpers
 * ========================================================================== */

/**
 * @brief Ensures `cdd-c` JSON allocator hooks point to our tracked callbacks.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_alloc_init(void);

/**
 * @brief Allocates `size` zero-initialized bytes through the tracked allocator
 * (honoring deterministic OOM fault injection).
 * @param[in] size Number of bytes to allocate (`0` allocates 1 byte).
 * @param[out] out_ptr Receives allocated zeroed memory block.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_calloc(size_t size,
                                                              void **out_ptr);

/**
 * @brief Frees a block previously allocated by `ocaml_serde_calloc` or
 * `serde_cdd_malloc_cb` and decrements live block count.
 * @param[in] ptr Block to free (safe no-op if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_free(void *ptr);

/**
 * @brief Duplicates `len` bytes into a tracked NUL-terminated `char *` string.
 * @param[in] src Source bytes (may be NULL when `len == 0`).
 * @param[in] len Byte count to copy.
 * @param[out] out_str Receives tracked NUL-terminated heap string.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_strdup_tracked_len(const char *src, size_t len, char **out_str);

/**
 * @brief Duplicates a NUL-terminated string into a tracked `char *`.
 * @param[in] src Non-NULL NUL-terminated string.
 * @param[out] out_str Receives tracked NUL-terminated heap string.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_strdup_tracked(const char *src, char **out_str);

/**
 * @brief Allocates an untracked standard `malloc` NUL-terminated string for FFI
 * `char **` return slots (still honoring deterministic OOM countdown!).
 * @param[in] src Source bytes (may be NULL when `len == 0`).
 * @param[in] len Number of bytes to copy before NUL terminator.
 * @param[out] out_str Receives standard-`free`-compatible heap string.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_alloc_ffi_str_len(const char *src, size_t len, char **out_str);

/**
 * @brief Converts a `cdd_json` tracked heap string `cdd_str` into an FFI
 * standard-`free` heap string `*out_str`, freeing `cdd_str` unconditionally.
 * @param[in] cdd_str Tracked string returned by `cdd_json_*` / `cdd_reflect_*`.
 * @param[out] out_str Receives standard-`free`-compatible heap string.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_handoff_cdd_str(char *cdd_str, char **out_str);

/**
 * @brief Allocates an untracked standard `malloc` byte buffer for FFI
 * `(uint8_t **out_bytes, size_t *out_len)` return slots (honoring OOM
 * countdown).
 * @param[in] src Source bytes (may be NULL when `len == 0`).
 * @param[in] len Number of bytes to copy.
 * @param[out] out_bytes Receives standard-`free`-compatible byte buffer.
 * @param[out] out_len Receives `len`.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_alloc_ffi_bytes(
    const uint8_t *src, size_t len, uint8_t **out_bytes, size_t *out_len);

/**
 * @brief Allocates a new `ocaml_serde_node_t` owning or borrowing `root_val`.
 * @param[in] root_val Non-NULL `JSON_Value *` tree.
 * @param[in] owns_root Non-zero if `root_val` should be freed with root.
 * @param[in] is_mutable Non-zero if mutations are allowed.
 * @param[out] out_node Receives newly allocated DOM node handle (`frees
 * root_val` on failure when `owns_root != 0`!).
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_dom_wrap_root(JSON_Value *root_val, int owns_root, int is_mutable,
                          ocaml_serde_node_t **out_node);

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
    ocaml_serde_node_t **out_node);

/**
 * @brief Increments or decrements `root->ref_count` (`delta` is `+1` or `-1`),
 * freeing `root->root_val` (if `owns_root`) and `root` when `ref_count == 0`.
 * @param[in] root DOM root envelope.
 * @param[in] delta Reference count delta (`+1` or `-1`).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_dom_root_adj_ref(struct ocaml_serde_dom_root *root, long delta);

/**
 * @brief Validates that `node` is non-NULL, its root is live, its epoch has
 * not been invalidated, and (when `require_mut != 0`) its root is mutable.
 * @param[in] node DOM node handle to validate.
 * @param[in] require_mut Non-zero to require `root->is_mutable != 0`.
 * @return `OCAML_SERDE_OK` if valid, or `CLOSED_HANDLE` / `INVALIDATED_HANDLE`
 * / `BORROWED_IMMUTABLE`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_node_check(const ocaml_serde_node_t *node, int require_mut);

/**
 * @brief Validates that `obj` is non-NULL, live, epoch-valid, and (when
 * `require_mut != 0`) mutable.
 * @param[in] obj DOM object handle to validate.
 * @param[in] require_mut Non-zero to require `root->is_mutable != 0`.
 * @return `OCAML_SERDE_OK` if valid, or handle error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_obj_check(const ocaml_serde_obj_t *obj, int require_mut);

/**
 * @brief Validates that `arr` is non-NULL, live, epoch-valid, and (when
 * `require_mut != 0`) mutable.
 * @param[in] arr DOM array handle to validate.
 * @param[in] require_mut Non-zero to require `root->is_mutable != 0`.
 * @return `OCAML_SERDE_OK` if valid, or handle error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_arr_check(const ocaml_serde_arr_t *arr, int require_mut);

/**
 * @brief Returns `OCAML_SERDE_ERROR_MEMORY` if the deterministic OOM countdown
 * fired during the active call, or `fallback_err` otherwise.
 * @param[in] fallback_err Error code to return when OOM was not triggered.
 * @return `OCAML_SERDE_ERROR_MEMORY` or `fallback_err`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_oom_or_err(ocaml_serde_error_t fallback_err);

/**
 * @brief Adjusts reference count on a `type_core` descriptor (`+1` or `-1`),
 * freeing owned heap strings/tables when `ref_count == 0`.
 * @param[in] core Type core pointer.
 * @param[in] delta Reference delta (`+1` or `-1`).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_type_core_adj_ref(struct ocaml_serde_type_core *core, long delta);

#endif /* OCAML_SERDE_INTERNAL_H */
