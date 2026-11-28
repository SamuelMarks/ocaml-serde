/**
 * @file ocaml_serde_reflect_struct.c
 * @module ocaml_serde_reflect_struct
 * @brief Axis 2 dynamic and static `cdd_type_info` struct reflection, nested
 * path getters/setters, constraint validation, Draft 2020-12 JSON Schema
 * emission, JSON/DOM/form-urlencoded/CLI serde, and RFC 7396/6902 patching.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
#include <stdlib.h>
#include <string.h>
/* clang-format on */

#if defined(__GNUC__) || defined(__clang__)
/** @brief Atomic ref-count adjustment on `long`. */
#define CORE_REF_ADD(ptr, delta) __sync_add_and_fetch((ptr), (delta))
#else
/** @brief Portable C89 fallback ref-count adjustment. */
#define CORE_REF_ADD(ptr, delta) (*(ptr) += (delta))
#endif

/**
 * @brief Removes `target_ti` from `cdd_reflect`'s global type registry while
 * preserving all other registered types and enums.
 * @param[in] target_ti Type descriptor pointer to unregister.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
serde_unregister_type_global(const struct cdd_type_info *target_ti) {
  size_t n_t = 0u;
  size_t n_e = 0u;
  const struct cdd_type_info *saved_t[64];
  const struct cdd_enum_info *saved_e[64];
  size_t keep_t = 0u;
  size_t keep_e = 0u;
  size_t i;
  cdd_c_error_t crc;

  crc = cdd_reflect_registered_types_count(&n_t);
  (void)crc;
  for (i = 0u; i < n_t && keep_t < 64u; i++) {
    const struct cdd_type_info *ti = NULL;
    crc = cdd_reflect_registered_type_at(i, &ti);
    (void)crc;
    if (ti != target_ti) {
      saved_t[keep_t++] = ti;
    }
  }
  crc = cdd_reflect_registered_enums_count(&n_e);
  (void)crc;
  for (i = 0u; i < n_e && keep_e < 64u; i++) {
    const struct cdd_enum_info *ei = NULL;
    crc = cdd_reflect_registered_enum_at(i, &ei);
    (void)crc;
    saved_e[keep_e++] = ei;
  }
  crc = cdd_reflect_clear_registry();
  (void)crc;
  for (i = 0u; i < keep_t; i++) {
    crc = cdd_reflect_register_type(saved_t[i]);
    (void)crc;
  }
  for (i = 0u; i < keep_e; i++) {
    crc = cdd_reflect_register_enum(saved_e[i]);
    (void)crc;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Adjusts reference count on a `type_core` descriptor (`+1` or `-1`),
 * freeing owned heap strings/tables when `ref_count == 0`.
 * @param[in] core Type core pointer.
 * @param[in] delta Reference delta (`+1` or `-1`).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_type_core_adj_ref(struct ocaml_serde_type_core *core, long delta) {
  long after = CORE_REF_ADD(&core->ref_count, delta);
  if (after <= 0) {
    ocaml_serde_error_t rc;
    if (core->is_owned) {
      size_t i;
      size_t j;
      if (core->is_registered) {
        rc = serde_unregister_type_global(&core->owned_info);
        (void)rc;
      }
      rc = ocaml_serde_free(core->owned_name);
      (void)rc;
      for (i = 0u; i < core->n_entries; i++) {
        rc = ocaml_serde_free(core->entries[i].name);
        (void)rc;
        rc = ocaml_serde_free(core->entries[i].wire_name);
        (void)rc;
        rc = ocaml_serde_free(core->entries[i].de_wire_name);
        (void)rc;
        rc = ocaml_serde_free(core->entries[i].ref_name);
        (void)rc;
        rc = ocaml_serde_free(core->entries[i].default_val);
        (void)rc;
        for (j = 0u; j < core->entries[i].n_aliases; j++) {
          rc = ocaml_serde_free(core->entries[i].aliases[j]);
          (void)rc;
        }
        rc = ocaml_serde_free(core->entries[i].aliases);
        (void)rc;
      }
      rc = ocaml_serde_free(core->entries);
      (void)rc;
      rc = ocaml_serde_free(core->owned_fields);
      (void)rc;
    }
    return ocaml_serde_free(core);
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Aligns `offset` upward to the next multiple of `align` (`align >= 1`).
 * @param[in] offset Current byte offset.
 * @param[in] align Power-of-two alignment boundary.
 * @param[out] out_aligned Receives aligned byte offset.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
serde_align_up(size_t offset, size_t align, size_t *out_aligned) {
  size_t rem = offset % align;
  *out_aligned = rem == 0u ? offset : offset + (align - rem);
  return OCAML_SERDE_OK;
}

/**
 * @brief Allocates a dynamic `cdd_type_info` builder handle.
 * @param[in] name Struct/union tag identifier (non-empty).
 * @param[in] struct_size Explicit `sizeof(struct T)` or `0` for auto-layout.
 * @param[in] is_union Non-zero if tagged union struct.
 * @param[in] tag_offset Byte offset of union `int` tag when `is_union != 0`.
 * @param[out] out_meta Receives newly allocated type metadata handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_type_meta_new(
    const char *name, size_t struct_size, int is_union, size_t tag_offset,
    ocaml_serde_type_meta_t **out_meta) {
  void *raw_core = NULL;
  void *raw_meta = NULL;
  char *dup_name = NULL;
  struct ocaml_serde_type_core *core;
  ocaml_serde_type_meta_t *meta;
  ocaml_serde_error_t rc;
  if (name == NULL || name[0] == '\0' || out_meta == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_calloc(sizeof(struct ocaml_serde_type_core), &raw_core);
  if (rc != OCAML_SERDE_OK) {
    *out_meta = NULL;
    return rc;
  }
  rc = ocaml_serde_calloc(sizeof(struct ocaml_serde_type_meta), &raw_meta);
  if (rc != OCAML_SERDE_OK) {
    ocaml_serde_error_t frc = ocaml_serde_free(raw_core);
    (void)frc;
    *out_meta = NULL;
    return rc;
  }
  rc = ocaml_serde_strdup_tracked(name, &dup_name);
  if (rc != OCAML_SERDE_OK) {
    ocaml_serde_error_t frc1 = ocaml_serde_free(raw_meta);
    ocaml_serde_error_t frc2 = ocaml_serde_free(raw_core);
    (void)frc1;
    (void)frc2;
    *out_meta = NULL;
    return rc;
  }
  core = (struct ocaml_serde_type_core *)raw_core;
  core->ref_count = 1;
  core->is_owned = 1;
  core->is_sealed = 0;
  core->is_registered = 0;
  core->owned_name = dup_name;
  core->owned_info.is_union = is_union ? 1 : 0;
  if (struct_size == 0u) {
    core->auto_layout = 1;
    core->next_offset = is_union ? 8u : 0u;
    core->owned_info.size = 0u;
    core->owned_info.tag_offset = 0u;
  } else {
    core->auto_layout = 0;
    core->next_offset = struct_size;
    core->owned_info.size = struct_size;
    core->owned_info.tag_offset = tag_offset;
  }
  meta = (ocaml_serde_type_meta_t *)raw_meta;
  meta->core = core;
  *out_meta = meta;
  return OCAML_SERDE_OK;
}

/**
 * @brief Releases an `ocaml_serde_type_meta_t` handle.
 * @param[in] meta Type metadata handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_type_meta_close(ocaml_serde_type_meta_t *meta) {
  ocaml_serde_error_t rc;
  if (meta == NULL) {
    return OCAML_SERDE_OK;
  }
  rc = ocaml_serde_type_core_adj_ref(meta->core, -1);
  (void)rc;
  return ocaml_serde_free(meta);
}

/**
 * @brief Resolves canonical C byte width and `c_type` descriptor string for a
 * reflected field kind.
 * @param[in] kind `OCAML_SERDE_FIELD_*` logical kind.
 * @param[in] explicit_size Caller-requested byte width (`0` for canonical).
 * @param[out] out_size Receives resolved byte width.
 * @param[out] out_align Receives alignment requirement (`1..8`).
 * @param[out] out_is_ptr Receives `1` if stored via pointer indirection.
 * @param[out] out_ctype Receives static C type string.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
serde_resolve_field_layout(int kind, size_t explicit_size, size_t *out_size,
                           size_t *out_align, int *out_is_ptr,
                           const char **out_ctype) {
  *out_is_ptr = 0;
  switch (kind) {
  case OCAML_SERDE_FIELD_INTEGER:
    if (explicit_size == 0u || explicit_size == 8u) {
      *out_size = 8u;
      *out_align = 8u;
      *out_ctype = "int64_t";
    } else if (explicit_size == 4u) {
      *out_size = 4u;
      *out_align = 4u;
      *out_ctype = "int32_t";
    } else if (explicit_size == 2u) {
      *out_size = 2u;
      *out_align = 2u;
      *out_ctype = "int16_t";
    } else if (explicit_size == 1u) {
      *out_size = 1u;
      *out_align = 1u;
      *out_ctype = "int8_t";
    } else if (explicit_size == 16u) {
      *out_size = 16u;
      *out_align = 8u;
      *out_ctype = "cdd_int128_t";
    } else {
      return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
    }
    return OCAML_SERDE_OK;
  case OCAML_SERDE_FIELD_NUMBER:
    if (explicit_size == 4u) {
      *out_size = 4u;
      *out_align = 4u;
      *out_ctype = "float";
    } else if (explicit_size == 0u || explicit_size == 8u) {
      *out_size = 8u;
      *out_align = 8u;
      *out_ctype = "double";
    } else {
      return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
    }
    return OCAML_SERDE_OK;
  case OCAML_SERDE_FIELD_BOOLEAN:
    if (explicit_size == 0u || explicit_size == sizeof(int)) {
      *out_size = sizeof(int);
    } else if (explicit_size == 1u || explicit_size == 8u) {
      *out_size = explicit_size;
    } else {
      return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
    }
    *out_align = *out_size;
    *out_ctype = "int";
    return OCAML_SERDE_OK;
  case OCAML_SERDE_FIELD_ENUM:
    *out_size = sizeof(int);
    *out_align = sizeof(int);
    *out_ctype = "int";
    return OCAML_SERDE_OK;
  case OCAML_SERDE_FIELD_STRING:
    *out_size = sizeof(char *);
    *out_align = sizeof(char *);
    *out_is_ptr = 1;
    *out_ctype = "char *";
    return OCAML_SERDE_OK;
  case OCAML_SERDE_FIELD_OBJECT:
    if (explicit_size > 0u) {
      *out_size = explicit_size;
      *out_align = sizeof(void *);
      *out_is_ptr = 0;
      *out_ctype = "struct object";
    } else {
      *out_size = sizeof(void *);
      *out_align = sizeof(void *);
      *out_is_ptr = 1;
      *out_ctype = "struct object *";
    }
    return OCAML_SERDE_OK;
  case OCAML_SERDE_FIELD_ARRAY:
    *out_size = sizeof(void *);
    *out_align = sizeof(void *);
    *out_is_ptr = 1;
    *out_ctype = "void **";
    return OCAML_SERDE_OK;
  default:
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
}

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
 * width).
 * @param[in] array_len_offset Companion `size_t` count offset for manual
 * arrays.
 * @param[in] spec Validation bounds and `@serde` attribute flags POD.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_type_meta_add_field(
    ocaml_serde_type_meta_t *meta, const char *name, const char *wire_name,
    const char *de_wire_name, const char *ref_name, const char *default_val,
    int kind, int elem_kind, size_t explicit_offset, size_t explicit_size,
    size_t array_len_offset, const ocaml_serde_field_spec_pod_t *spec) {
  struct ocaml_serde_type_core *core;
  struct ocaml_serde_field_entry *ent;
  size_t f_size = 0u;
  size_t f_align = 8u;
  int f_is_ptr = 0;
  const char *f_ctype = NULL;
  size_t elem_sz = 0u;
  size_t f_off = explicit_offset;
  size_t arr_cnt_off = array_len_offset;
  char *d_name = NULL;
  char *d_wire = NULL;
  char *d_de_wire = NULL;
  char *d_ref = NULL;
  char *d_def = NULL;
  const char *eff_wire;
  const char *eff_de_wire;
  ocaml_serde_error_t rc;

  if (meta == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  core = meta->core;
  if (core->is_sealed) {
    return OCAML_SERDE_ERROR_BORROWED_IMMUTABLE;
  }
  if (name == NULL || name[0] == '\0' || wire_name == NULL ||
      de_wire_name == NULL || ref_name == NULL || default_val == NULL ||
      spec == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = serde_resolve_field_layout(kind, explicit_size, &f_size, &f_align,
                                  &f_is_ptr, &f_ctype);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (kind == (int)OCAML_SERDE_FIELD_ARRAY) {
    size_t el_align = 0u;
    int el_ptr = 0;
    const char *el_ct = NULL;
    if (elem_kind == (int)OCAML_SERDE_FIELD_ARRAY) {
      return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
    }
    rc = serde_resolve_field_layout(elem_kind, 0u, &elem_sz, &el_align, &el_ptr,
                                    &el_ct);
    if (rc != OCAML_SERDE_OK) {
      return rc;
    }
  }
  if (core->n_entries >= core->cap_entries) {
    size_t next_cap = core->cap_entries == 0u ? 4u : core->cap_entries * 2u;
    void *new_arr = NULL;
    rc = ocaml_serde_calloc(next_cap * sizeof(struct ocaml_serde_field_entry),
                            &new_arr);
    if (rc != OCAML_SERDE_OK) {
      return rc;
    }
    if (core->n_entries > 0u) {
      memcpy(new_arr, core->entries,
             core->n_entries * sizeof(struct ocaml_serde_field_entry));
    }
    rc = ocaml_serde_free(core->entries);
    (void)rc;
    core->entries = (struct ocaml_serde_field_entry *)new_arr;
    core->cap_entries = next_cap;
  }
  eff_wire = wire_name[0] != '\0' ? wire_name : name;
  eff_de_wire = de_wire_name[0] != '\0' ? de_wire_name : eff_wire;
  rc = ocaml_serde_strdup_tracked(name, &d_name);
  if (rc == OCAML_SERDE_OK) {
    rc = ocaml_serde_strdup_tracked(eff_wire, &d_wire);
  }
  if (rc == OCAML_SERDE_OK) {
    rc = ocaml_serde_strdup_tracked(eff_de_wire, &d_de_wire);
  }
  if (rc == OCAML_SERDE_OK && ref_name[0] != '\0') {
    rc = ocaml_serde_strdup_tracked(ref_name, &d_ref);
  }
  if (rc == OCAML_SERDE_OK && default_val[0] != '\0') {
    rc = ocaml_serde_strdup_tracked(default_val, &d_def);
  }
  if (rc != OCAML_SERDE_OK) {
    ocaml_serde_error_t frc;
    frc = ocaml_serde_free(d_def);
    (void)frc;
    frc = ocaml_serde_free(d_ref);
    (void)frc;
    frc = ocaml_serde_free(d_de_wire);
    (void)frc;
    frc = ocaml_serde_free(d_wire);
    (void)frc;
    frc = ocaml_serde_free(d_name);
    (void)frc;
    return rc;
  }
  if (core->auto_layout) {
    if (core->owned_info.is_union) {
      f_off = 8u;
      if (kind == (int)OCAML_SERDE_FIELD_ARRAY) {
        arr_cnt_off = 8u + sizeof(void *);
        if (8u + sizeof(void *) + sizeof(size_t) > core->next_offset) {
          core->next_offset = 8u + sizeof(void *) + sizeof(size_t);
        }
      } else if (8u + f_size > core->next_offset) {
        core->next_offset = 8u + f_size;
      }
    } else {
      rc = serde_align_up(core->next_offset, f_align, &f_off);
      (void)rc;
      core->next_offset = f_off + f_size;
      if (kind == (int)OCAML_SERDE_FIELD_ARRAY) {
        rc = serde_align_up(core->next_offset, sizeof(size_t), &arr_cnt_off);
        (void)rc;
        core->next_offset = arr_cnt_off + sizeof(size_t);
      }
    }
  }
  ent = &core->entries[core->n_entries];
  memset(ent, 0, sizeof(*ent));
  ent->name = d_name;
  ent->wire_name = d_wire;
  ent->de_wire_name = d_de_wire;
  ent->ref_name = d_ref;
  ent->default_val = d_def;
  ent->info.name = d_name;
  ent->info.wire_name = d_wire;
  ent->info.de_wire_name = d_de_wire;
  ent->info.c_type = f_ctype;
  ent->info.ref_name = d_ref;
  ent->info.default_val = d_def;
  ent->info.kind = (enum CddFieldTypeKind)kind;
  ent->info.offset = f_off;
  ent->info.size = f_size;
  ent->info.array_len_offset = arr_cnt_off;
  ent->info.is_pointer = f_is_ptr;
  ent->info.is_nullable = spec->fs_nullable ? 1 : 0;
  ent->info.required = spec->fs_required ? 1 : 0;
  ent->info.skip = (spec->fs_skip_ser && spec->fs_skip_de) ? 1 : 0;
  ent->info.skip_serializing = spec->fs_skip_ser ? 1 : 0;
  ent->info.skip_deserializing = spec->fs_skip_de ? 1 : 0;
  ent->info.flatten = spec->fs_flatten ? 1 : 0;
  ent->info.elem_size = elem_sz;
  ent->info.elem_kind = (enum CddFieldTypeKind)elem_kind;
  ent->info.has_min = spec->fs_has_min ? 1 : 0;
  ent->info.min_val = spec->fs_min_val;
  ent->info.has_max = spec->fs_has_max ? 1 : 0;
  ent->info.max_val = spec->fs_max_val;
  ent->info.has_min_len =
      (spec->fs_has_min_len && spec->fs_min_len >= 0) ? 1 : 0;
  ent->info.min_len =
      spec->fs_min_len > 0 ? (size_t)spec->fs_min_len : (size_t)0u;
  ent->info.has_max_len =
      (spec->fs_has_max_len && spec->fs_max_len >= 0) ? 1 : 0;
  ent->info.max_len =
      spec->fs_max_len > 0 ? (size_t)spec->fs_max_len : (size_t)0u;
  ent->info.exclusive_min = spec->fs_exclusive_min ? 1 : 0;
  ent->info.exclusive_max = spec->fs_exclusive_max ? 1 : 0;
  ent->info.unique_items = spec->fs_unique_items ? 1 : 0;
  core->n_entries++;
  return OCAML_SERDE_OK;
}

/**
 * @brief Appends a deserialization alias to field `field_idx` on an unsealed
 * `ocaml_serde_type_meta_t`.
 * @param[in] meta Unsealed type metadata handle.
 * @param[in] field_idx Zero-based field index.
 * @param[in] alias Non-empty alternative wire name.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_type_meta_add_alias(
    ocaml_serde_type_meta_t *meta, size_t field_idx, const char *alias) {
  struct ocaml_serde_type_core *core;
  struct ocaml_serde_field_entry *ent;
  char *dup_alias = NULL;
  void *new_arr = NULL;
  ocaml_serde_error_t rc;
  if (meta == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  core = meta->core;
  if (core->is_sealed) {
    return OCAML_SERDE_ERROR_BORROWED_IMMUTABLE;
  }
  if (alias == NULL || alias[0] == '\0') {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (field_idx >= core->n_entries) {
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  ent = &core->entries[field_idx];
  rc = ocaml_serde_strdup_tracked(alias, &dup_alias);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  rc = ocaml_serde_calloc((ent->n_aliases + 1u) * sizeof(char *), &new_arr);
  if (rc != OCAML_SERDE_OK) {
    ocaml_serde_error_t frc = ocaml_serde_free(dup_alias);
    (void)frc;
    return rc;
  }
  if (ent->n_aliases > 0u) {
    memcpy(new_arr, ent->aliases, ent->n_aliases * sizeof(char *));
  }
  rc = ocaml_serde_free(ent->aliases);
  (void)rc;
  ent->aliases = (char **)new_arr;
  ent->aliases[ent->n_aliases] = dup_alias;
  ent->n_aliases++;
  return OCAML_SERDE_OK;
}

/**
 * @brief Qualifier-safe alias array pointer view (`char **` -> `const char
 * *const *`).
 */
union serde_seal_alias_view {
  /** @brief Mutable builder alias or CLI argument array pointer. */
  char **m_arr;
  /** @brief Const-qualified string pointer array view. */
  const char *const *c_arr;
};

/**
 * @brief Seals a dynamic `ocaml_serde_type_meta_t` into a live `struct
 * cdd_type_info` descriptor and optionally registers it in `cdd_reflect`.
 * @param[in] meta Type metadata handle to seal.
 * @param[in] register_globally Non-zero to register in `cdd_reflect` registry.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_type_meta_seal(
    ocaml_serde_type_meta_t *meta, int register_globally) {
  struct ocaml_serde_type_core *core;
  void *raw_fields = NULL;
  size_t i;
  size_t j;
  size_t total_sz;
  ocaml_serde_error_t rc;
  if (meta == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  core = meta->core;
  if (core->is_sealed) {
    if (register_globally && !core->is_registered) {
      if (cdd_reflect_register_type(core->info) != CDD_C_SUCCESS) {
        return OCAML_SERDE_ERROR_MEMORY;
      }
      core->is_registered = 1;
    }
    return OCAML_SERDE_OK;
  }
  for (i = 0u; i < core->n_entries; i++) {
    for (j = i + 1u; j < core->n_entries; j++) {
      if (strcmp(core->entries[i].name, core->entries[j].name) == 0 ||
          (!core->entries[i].info.skip && !core->entries[j].info.skip &&
           strcmp(core->entries[i].wire_name, core->entries[j].wire_name) ==
               0)) {
        return OCAML_SERDE_ERROR_DUPLICATE_KEY;
      }
    }
  }
  if (core->n_entries > 0u) {
    rc = ocaml_serde_calloc(core->n_entries * sizeof(struct cdd_field_info),
                            &raw_fields);
    if (rc != OCAML_SERDE_OK) {
      return rc;
    }
    core->owned_fields = (struct cdd_field_info *)raw_fields;
    for (i = 0u; i < core->n_entries; i++) {
      union serde_seal_alias_view ua;
      ua.m_arr = core->entries[i].aliases;
      core->owned_fields[i] = core->entries[i].info;
      core->owned_fields[i].aliases = ua.c_arr;
      core->owned_fields[i].n_aliases = core->entries[i].n_aliases;
    }
  }
  if (core->auto_layout) {
    rc = serde_align_up(core->next_offset > 0u ? core->next_offset : 8u, 8u,
                        &total_sz);
    (void)rc;
    core->owned_info.size = total_sz;
  }
  core->owned_info.name = core->owned_name;
  core->owned_info.fields = core->owned_fields;
  core->owned_info.n_fields = core->n_entries;
  core->info = &core->owned_info;
  core->is_sealed = 1;
  if (register_globally) {
    if (cdd_reflect_register_type(core->info) != CDD_C_SUCCESS) {
      return OCAML_SERDE_ERROR_MEMORY;
    }
    core->is_registered = 1;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Wraps a static C `const struct cdd_type_info *` pointer (or looks up
 * by registered `lookup_name` when `raw_type_info_ptr == 0`) into a borrowed
 * `ocaml_serde_type_meta_t` handle.
 * @param[in] raw_type_info_ptr Address of `struct cdd_type_info` or `0`.
 * @param[in] lookup_name Registered struct name when `raw_type_info_ptr == 0`.
 * @param[out] out_meta Receives borrowed sealed type metadata handle.
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / `INVALID_ARGUMENT`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_type_meta_from_c(
    uintptr_t raw_type_info_ptr, const char *lookup_name,
    ocaml_serde_type_meta_t **out_meta) {
  const struct cdd_type_info *ti = NULL;
  void *raw_core = NULL;
  void *raw_meta = NULL;
  struct ocaml_serde_type_core *core;
  ocaml_serde_type_meta_t *meta;
  ocaml_serde_error_t rc;
  if (out_meta == NULL || lookup_name == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (raw_type_info_ptr != (uintptr_t)0) {
    ti = (const struct cdd_type_info *)raw_type_info_ptr;
  } else if (lookup_name[0] != '\0') {
    if (cdd_reflect_type_by_name(lookup_name, &ti) != CDD_C_SUCCESS) {
      *out_meta = NULL;
      return OCAML_SERDE_ERROR_NOT_FOUND;
    }
  } else {
    *out_meta = NULL;
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_calloc(sizeof(struct ocaml_serde_type_core), &raw_core);
  if (rc != OCAML_SERDE_OK) {
    *out_meta = NULL;
    return rc;
  }
  rc = ocaml_serde_calloc(sizeof(struct ocaml_serde_type_meta), &raw_meta);
  if (rc != OCAML_SERDE_OK) {
    ocaml_serde_error_t frc = ocaml_serde_free(raw_core);
    (void)frc;
    *out_meta = NULL;
    return rc;
  }
  core = (struct ocaml_serde_type_core *)raw_core;
  core->info = ti;
  core->ref_count = 1;
  core->is_owned = 0;
  core->is_sealed = 1;
  core->is_registered = 0;
  meta = (ocaml_serde_type_meta_t *)raw_meta;
  meta->core = core;
  *out_meta = meta;
  return OCAML_SERDE_OK;
}

/**
 * @brief Queries struct name, byte size, and field count of a sealed
 * `type_meta`.
 * @param[in] meta Sealed type metadata handle.
 * @param[out] out_name Receives heap-allocated struct name string.
 * @param[out] out_size Receives `sizeof` struct in bytes.
 * @param[out] out_n_fields Receives number of reflected fields.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_type_meta_info(const ocaml_serde_type_meta_t *meta, char **out_name,
                           size_t *out_size, size_t *out_n_fields) {
  if (out_name == NULL || out_size == NULL || out_n_fields == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (meta == NULL) {
    *out_name = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!meta->core->is_sealed) {
    *out_name = NULL;
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  *out_size = meta->core->info->size;
  *out_n_fields = meta->core->info->n_fields;
  return ocaml_serde_alloc_ffi_str_len(
      meta->core->info->name, strlen(meta->core->info->name), out_name);
}

/**
 * @brief Emits a Draft 2020-12 / OpenAPI 3.2 JSON Schema string for `meta`.
 * @param[in] meta Sealed type metadata handle.
 * @param[out] out_schema_json Receives heap-allocated JSON Schema string.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_type_meta_json_schema(
    const ocaml_serde_type_meta_t *meta, char **out_schema_json) {
  char *raw_schema = NULL;
  ocaml_serde_error_t rc;
  if (out_schema_json == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (meta == NULL) {
    *out_schema_json = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!meta->core->is_sealed) {
    *out_schema_json = NULL;
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (cdd_reflect_to_json_schema(meta->core->info, &raw_schema) !=
      CDD_C_SUCCESS) {
    *out_schema_json = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_handoff_cdd_str(raw_schema, out_schema_json);
}

/**
 * @brief Wraps a C struct pointer `data` with retained `core` into an
 * `ocaml_serde_c_inst_t` handle (cleaning up `data` on OOM when `owns_data`).
 * @param[in] core Sealed `type_core` descriptor.
 * @param[in] data Non-NULL C struct instance pointer.
 * @param[in] owns_data Non-zero if `data` is owned.
 * @param[in] is_mutable Non-zero if `data` may be mutated.
 * @param[out] out_inst Receives newly allocated `c_inst` handle.
 * @return `OCAML_SERDE_OK` on success, or `MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
serde_wrap_c_inst(struct ocaml_serde_type_core *core, void *data, int owns_data,
                  int is_mutable, ocaml_serde_c_inst_t **out_inst) {
  void *raw = NULL;
  ocaml_serde_c_inst_t *inst;
  ocaml_serde_error_t rc =
      ocaml_serde_calloc(sizeof(struct ocaml_serde_c_inst), &raw);
  if (rc != OCAML_SERDE_OK) {
    if (owns_data) {
      cdd_c_error_t crc = cdd_reflect_struct_cleanup(data, core->info);
      ocaml_serde_error_t frc = ocaml_serde_free(data);
      (void)crc;
      (void)frc;
    }
    *out_inst = NULL;
    return rc;
  }
  rc = ocaml_serde_type_core_adj_ref(core, 1);
  (void)rc;
  inst = (ocaml_serde_c_inst_t *)raw;
  inst->core = core;
  inst->data = data;
  inst->owns_data = owns_data ? 1 : 0;
  inst->is_mutable = is_mutable ? 1 : 0;
  *out_inst = inst;
  return OCAML_SERDE_OK;
}

/**
 * @brief Allocates a default-initialized reflected C struct instance from
 * `meta`.
 * @param[in] meta Sealed type metadata handle.
 * @param[out] out_inst Receives newly allocated reflected C struct instance.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_new(
    const ocaml_serde_type_meta_t *meta, ocaml_serde_c_inst_t **out_inst) {
  void *data = NULL;
  ocaml_serde_error_t rc;
  if (out_inst == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (meta == NULL) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!meta->core->is_sealed) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (cdd_reflect_struct_default(meta->core->info, &data) != CDD_C_SUCCESS) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return serde_wrap_c_inst(meta->core, data, 1, 1, out_inst);
}

/**
 * @brief Releases an `ocaml_serde_c_inst_t` handle.
 * @param[in] inst Reflected C struct instance handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_close(ocaml_serde_c_inst_t *inst) {
  ocaml_serde_error_t rc;
  if (inst == NULL) {
    return OCAML_SERDE_OK;
  }
  if (inst->owns_data) {
    cdd_c_error_t crc =
        cdd_reflect_struct_cleanup(inst->data, inst->core->info);
    ocaml_serde_error_t frc = ocaml_serde_free(inst->data);
    (void)crc;
    (void)frc;
    inst->data = NULL;
  }
  rc = ocaml_serde_type_core_adj_ref(inst->core, -1);
  (void)rc;
  return ocaml_serde_free(inst);
}

/**
 * @brief Imports a raw C struct pointer (`uintptr_t`) as an owned or borrowed
 * `ocaml_serde_c_inst_t` handle.
 * @param[in] meta Sealed type metadata handle describing `raw_struct_ptr`.
 * @param[in] raw_struct_ptr Non-zero C struct address.
 * @param[in] take Non-zero to take ownership, `0` to borrow.
 * @param[in] writable Non-zero to permit mutation when borrowing.
 * @param[out] out_inst Receives reflected C struct instance handle.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_from_ptr(
    const ocaml_serde_type_meta_t *meta, uintptr_t raw_struct_ptr, int take,
    int writable, ocaml_serde_c_inst_t **out_inst) {
  if (out_inst == NULL || raw_struct_ptr == (uintptr_t)0) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (meta == NULL) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!meta->core->is_sealed) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  return serde_wrap_c_inst(meta->core, (void *)raw_struct_ptr, take ? 1 : 0,
                           (take || writable) ? 1 : 0, out_inst);
}

/**
 * @brief Queries the raw C struct address (`uintptr_t`) of `inst`.
 * @param[in] inst Live reflected C struct instance handle.
 * @param[out] out_raw_ptr Receives C struct pointer address.
 * @return `OCAML_SERDE_OK` on success, or `CLOSED_HANDLE`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_as_ptr(
    const ocaml_serde_c_inst_t *inst, uintptr_t *out_raw_ptr) {
  if (out_raw_ptr == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (inst == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  *out_raw_ptr = (uintptr_t)inst->data;
  return OCAML_SERDE_OK;
}

/**
 * @brief Deep-copies `inst` via `cdd_reflect_struct_deepcopy`.
 * @param[in] inst Source reflected C struct instance.
 * @param[out] out_copy Receives newly allocated owned copy.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_deepcopy(
    const ocaml_serde_c_inst_t *inst, ocaml_serde_c_inst_t **out_copy) {
  void *cloned = NULL;
  if (out_copy == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (inst == NULL) {
    *out_copy = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (cdd_reflect_struct_deepcopy(inst->data, &cloned, inst->core->info) !=
      CDD_C_SUCCESS) {
    *out_copy = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return serde_wrap_c_inst(inst->core, cloned, 1, 1, out_copy);
}

/**
 * @brief Tests structural equality of two reflected C struct instances.
 * @param[in] a First C struct instance.
 * @param[in] b Second C struct instance.
 * @param[out] out_eq Receives `1` if equal, `0` otherwise.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_equals(
    const ocaml_serde_c_inst_t *a, const ocaml_serde_c_inst_t *b, int *out_eq) {
  cdd_c_error_t crc;
  if (out_eq == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (a == NULL || b == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (strcmp(a->core->info->name, b->core->info->name) != 0 ||
      a->core->info->size != b->core->info->size) {
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  crc = cdd_reflect_struct_eq(a->data, b->data, a->core->info, out_eq);
  (void)crc;
  return OCAML_SERDE_OK;
}

/**
 * @brief Validates all fields of `inst` against their `cdd_field_info`
 * constraints.
 * @param[in] inst C struct instance to validate.
 * @return `OCAML_SERDE_OK` if valid, or `CONSTRAINT_VIOLATION` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_validate(const ocaml_serde_c_inst_t *inst) {
  if (inst == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  return cdd_reflect_validate(inst->data, inst->core->info) == CDD_C_SUCCESS
             ? OCAML_SERDE_OK
             : OCAML_SERDE_ERROR_CONSTRAINT_VIOLATION;
}

/**
 * @brief Reads a signed 64-bit integer at nested path or field name `path`.
 * @param[in] inst Live C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[out] out_val Receives signed 64-bit integer value.
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / `TYPE_MISMATCH`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_get_i64(
    const ocaml_serde_c_inst_t *inst, const char *path, int64_t *out_val) {
  cdd_c_error_t crc;
  if (path == NULL || path[0] == '\0' || out_val == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (inst == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  crc = cdd_reflect_get_int64_by_path(inst->data, inst->core->info, path,
                                      out_val);
  if (crc == CDD_C_SUCCESS) {
    return OCAML_SERDE_OK;
  }
  return crc == CDD_C_ERROR_NOT_FOUND ? OCAML_SERDE_ERROR_NOT_FOUND
                                      : OCAML_SERDE_ERROR_TYPE_MISMATCH;
}

/**
 * @brief Writes a signed 64-bit integer at `path` on mutable `inst`.
 * @param[in] inst Mutable C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[in] val Signed 64-bit integer value to store.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_set_i64(
    ocaml_serde_c_inst_t *inst, const char *path, int64_t val) {
  cdd_c_error_t crc;
  if (path == NULL || path[0] == '\0') {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (inst == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!inst->is_mutable) {
    return OCAML_SERDE_ERROR_BORROWED_IMMUTABLE;
  }
  crc = cdd_reflect_set_int64_by_path(inst->data, inst->core->info, path, val);
  if (crc == CDD_C_SUCCESS) {
    return OCAML_SERDE_OK;
  }
  return crc == CDD_C_ERROR_NOT_FOUND ? OCAML_SERDE_ERROR_NOT_FOUND
                                      : OCAML_SERDE_ERROR_TYPE_MISMATCH;
}

/**
 * @brief Reads a boolean (`0` or `1`) at `path` on `inst`.
 * @param[in] inst Live C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[out] out_val Receives `0` or `1`.
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / `TYPE_MISMATCH`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_get_bool(
    const ocaml_serde_c_inst_t *inst, const char *path, int *out_val) {
  cdd_c_error_t crc;
  if (path == NULL || path[0] == '\0' || out_val == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (inst == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  crc =
      cdd_reflect_get_bool_by_path(inst->data, inst->core->info, path, out_val);
  if (crc == CDD_C_SUCCESS) {
    return OCAML_SERDE_OK;
  }
  return crc == CDD_C_ERROR_NOT_FOUND ? OCAML_SERDE_ERROR_NOT_FOUND
                                      : OCAML_SERDE_ERROR_TYPE_MISMATCH;
}

/**
 * @brief Writes a boolean (`0` or `1`) at `path` on mutable `inst`.
 * @param[in] inst Mutable C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[in] val Boolean value (`0` or non-zero).
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_set_bool(
    ocaml_serde_c_inst_t *inst, const char *path, int val) {
  cdd_c_error_t crc;
  if (path == NULL || path[0] == '\0') {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (inst == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!inst->is_mutable) {
    return OCAML_SERDE_ERROR_BORROWED_IMMUTABLE;
  }
  crc = cdd_reflect_set_bool_by_path(inst->data, inst->core->info, path,
                                     val ? 1 : 0);
  if (crc == CDD_C_SUCCESS) {
    return OCAML_SERDE_OK;
  }
  return crc == CDD_C_ERROR_NOT_FOUND ? OCAML_SERDE_ERROR_NOT_FOUND
                                      : OCAML_SERDE_ERROR_TYPE_MISMATCH;
}

/**
 * @brief Reads a `double` at `path` on `inst`.
 * @param[in] inst Live C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[out] out_val Receives floating-point value.
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / `TYPE_MISMATCH`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_get_double(
    const ocaml_serde_c_inst_t *inst, const char *path, double *out_val) {
  cdd_c_error_t crc;
  if (path == NULL || path[0] == '\0' || out_val == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (inst == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  crc = cdd_reflect_get_double_by_path(inst->data, inst->core->info, path,
                                       out_val);
  if (crc == CDD_C_SUCCESS) {
    return OCAML_SERDE_OK;
  }
  return crc == CDD_C_ERROR_NOT_FOUND ? OCAML_SERDE_ERROR_NOT_FOUND
                                      : OCAML_SERDE_ERROR_TYPE_MISMATCH;
}

/**
 * @brief Writes a finite `double` at `path` on mutable `inst`.
 * @param[in] inst Mutable C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[in] val Finite floating-point value.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_set_double(
    ocaml_serde_c_inst_t *inst, const char *path, double val) {
  double diff = val - val;
  cdd_c_error_t crc;
  if (path == NULL || path[0] == '\0') {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (!(val == val && diff == 0.0)) {
    return OCAML_SERDE_ERROR_NUMERIC_OVERFLOW;
  }
  if (inst == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!inst->is_mutable) {
    return OCAML_SERDE_ERROR_BORROWED_IMMUTABLE;
  }
  crc = cdd_reflect_set_double_by_path(inst->data, inst->core->info, path, val);
  if (crc == CDD_C_SUCCESS) {
    return OCAML_SERDE_OK;
  }
  return crc == CDD_C_ERROR_NOT_FOUND ? OCAML_SERDE_ERROR_NOT_FOUND
                                      : OCAML_SERDE_ERROR_TYPE_MISMATCH;
}

/**
 * @brief Reads a nullable `char *` string field at `path` on `inst`.
 * @param[in] inst Live C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[out] out_is_null Receives `1` if field is `NULL`, `0` otherwise.
 * @param[out] out_str Receives heap-allocated string copy (`""` when `NULL`).
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / `TYPE_MISMATCH`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_get_string(
    const ocaml_serde_c_inst_t *inst, const char *path, int *out_is_null,
    char **out_str) {
  const char *cstr = NULL;
  cdd_c_error_t crc;
  if (path == NULL || path[0] == '\0' || out_is_null == NULL ||
      out_str == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (inst == NULL) {
    *out_str = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  crc =
      cdd_reflect_get_string_by_path(inst->data, inst->core->info, path, &cstr);
  if (crc != CDD_C_SUCCESS) {
    *out_str = NULL;
    return crc == CDD_C_ERROR_NOT_FOUND ? OCAML_SERDE_ERROR_NOT_FOUND
                                        : OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  if (cstr == NULL) {
    *out_is_null = 1;
    return ocaml_serde_alloc_ffi_str_len("", 0u, out_str);
  }
  *out_is_null = 0;
  return ocaml_serde_alloc_ffi_str_len(cstr, strlen(cstr), out_str);
}

/**
 * @brief Writes a `char *` string field (or `NULL` when `is_null != 0`) at
 * `path` on mutable `inst`.
 * @param[in] inst Mutable C struct instance.
 * @param[in] path Field name, dot/bracket path, or JSON Pointer.
 * @param[in] is_null Non-zero to assign `NULL`, `0` to duplicate `val`.
 * @param[in] val NUL-terminated string value when `is_null == 0`.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_c_inst_set_string(ocaml_serde_c_inst_t *inst, const char *path,
                              int is_null, const char *val) {
  cdd_c_error_t crc;
  if (path == NULL || path[0] == '\0' || (!is_null && val == NULL)) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (inst == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!inst->is_mutable) {
    return OCAML_SERDE_ERROR_BORROWED_IMMUTABLE;
  }
  crc = cdd_reflect_set_string_by_path(inst->data, inst->core->info, path,
                                       is_null ? NULL : val);
  if (crc == CDD_C_SUCCESS) {
    return OCAML_SERDE_OK;
  }
  if (crc == CDD_C_ERROR_MEMORY) {
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return crc == CDD_C_ERROR_NOT_FOUND ? OCAML_SERDE_ERROR_NOT_FOUND
                                      : OCAML_SERDE_ERROR_TYPE_MISMATCH;
}

/**
 * @brief Serializes `inst` directly into a newly allocated JSON object DOM node
 * via `cdd_reflect_to_json_object` (zero JSON text parsing!).
 * @param[in] inst Live C struct instance.
 * @param[out] out_dom_node Receives newly allocated JSON object DOM node.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_to_dom(
    const ocaml_serde_c_inst_t *inst, ocaml_serde_node_t **out_dom_node) {
  JSON_Value *root = NULL;
  ocaml_serde_error_t rc;
  if (out_dom_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (inst == NULL) {
    *out_dom_node = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (cdd_json_value_init_object(&root) != CDD_C_SUCCESS) {
    *out_dom_node = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  if (cdd_reflect_to_json_object(inst->data, inst->core->info,
                                 root->object_val) != CDD_C_SUCCESS) {
    cdd_c_error_t frc = cdd_json_value_free(root);
    (void)frc;
    *out_dom_node = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_dom_wrap_root(root, 1, 1, out_dom_node);
}

/**
 * @brief Hydrates a newly allocated C struct instance of `meta` directly from
 * a JSON object DOM node via `cdd_reflect_from_json_object` (zero JSON text!).
 * @param[in] meta Sealed type metadata handle.
 * @param[in] dom_node JSON object DOM node handle.
 * @param[out] out_inst Receives newly allocated populated C struct instance.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_from_dom(
    const ocaml_serde_type_meta_t *meta, const ocaml_serde_node_t *dom_node,
    ocaml_serde_c_inst_t **out_inst) {
  void *data = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (out_inst == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (meta == NULL) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!meta->core->is_sealed) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(dom_node, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_inst = NULL;
    return rc;
  }
  if (dom_node->val->type != JSONObject) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  if (cdd_reflect_struct_default(meta->core->info, &data) != CDD_C_SUCCESS) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  crc = cdd_reflect_from_json_object(dom_node->val->object_val,
                                     meta->core->info, data);
  if (crc != CDD_C_SUCCESS) {
    cdd_c_error_t frc = cdd_reflect_struct_cleanup(data, meta->core->info);
    ocaml_serde_error_t drc = ocaml_serde_free(data);
    (void)frc;
    (void)drc;
    *out_inst = NULL;
    return ocaml_serde_oom_or_err(OCAML_SERDE_ERROR_CONSTRAINT_VIOLATION);
  }
  return serde_wrap_c_inst(meta->core, data, 1, 1, out_inst);
}

/**
 * @brief Serializes `inst` to a compact JSON string (`format = 0`) or
 * `application/x-www-form-urlencoded` string (`format = 1`).
 * @param[in] inst Live C struct instance.
 * @param[in] format `0` = JSON string, `1` = `x-www-form-urlencoded`.
 * @param[out] out_wire Receives heap-allocated serialized string.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_serialize(
    const ocaml_serde_c_inst_t *inst, int format, char **out_wire) {
  char *raw_wire = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (out_wire == NULL || (format != 0 && format != 1)) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (inst == NULL) {
    *out_wire = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (format == 0) {
    crc = cdd_reflect_to_json(inst->data, inst->core->info, &raw_wire);
  } else {
    crc =
        cdd_reflect_to_form_urlencoded(inst->data, inst->core->info, &raw_wire);
  }
  if (crc != CDD_C_SUCCESS) {
    *out_wire = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_handoff_cdd_str(raw_wire, out_wire);
}

/**
 * @brief Parses `\n`-delimited CLI flag tokens via `cdd_reflect_from_cli`.
 * @param[in] ti Sealed `cdd_type_info` descriptor.
 * @param[in] wire_input `\n`-separated CLI argument tokens.
 * @param[out] out_data Receives allocated C struct instance.
 * @return `OCAML_SERDE_OK` on success, or `PARSE` / `MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
serde_parse_cli_lines(const struct cdd_type_info *ti, const char *wire_input,
                      void **out_data) {
  size_t argc = 0u;
  size_t i;
  const char *p = wire_input;
  void *raw_argv = NULL;
  char **argv = NULL;
  union serde_seal_alias_view ua;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;

  while (*p != '\0') {
    const char *nl = strchr(p, '\n');
    size_t len = nl != NULL ? (size_t)(nl - p) : strlen(p);
    if (len > 0u && p[len - 1u] == '\r') {
      len--;
    }
    if (len > 0u) {
      argc++;
    }
    if (nl == NULL) {
      break;
    }
    p = nl + 1;
  }
  rc = ocaml_serde_calloc((argc > 0u ? argc : 1u) * sizeof(char *), &raw_argv);
  if (rc != OCAML_SERDE_OK) {
    *out_data = NULL;
    return rc;
  }
  argv = (char **)raw_argv;
  p = wire_input;
  i = 0u;
  while (*p != '\0') {
    const char *nl = strchr(p, '\n');
    size_t len = nl != NULL ? (size_t)(nl - p) : strlen(p);
    if (len > 0u && p[len - 1u] == '\r') {
      len--;
    }
    if (len > 0u) {
      rc = ocaml_serde_strdup_tracked_len(p, len, &argv[i]);
      if (rc != OCAML_SERDE_OK) {
        size_t k;
        for (k = 0u; k < i; k++) {
          ocaml_serde_error_t frc = ocaml_serde_free(argv[k]);
          (void)frc;
        }
        rc = ocaml_serde_free(argv);
        (void)rc;
        *out_data = NULL;
        return OCAML_SERDE_ERROR_MEMORY;
      }
      i++;
    }
    if (nl == NULL) {
      break;
    }
    p = nl + 1;
  }
  ua.m_arr = argv;
  crc = cdd_reflect_from_cli((int)argc, ua.c_arr, ti, out_data);
  for (i = 0u; i < argc; i++) {
    rc = ocaml_serde_free(argv[i]);
    (void)rc;
  }
  rc = ocaml_serde_free(argv);
  (void)rc;
  if (crc != CDD_C_SUCCESS) {
    *out_data = NULL;
    return ocaml_serde_oom_or_err(OCAML_SERDE_ERROR_PARSE);
  }
  return OCAML_SERDE_OK;
}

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
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_deserialize(
    const ocaml_serde_type_meta_t *meta, int format, const char *wire_input,
    ocaml_serde_c_inst_t **out_inst) {
  void *data = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (wire_input == NULL || out_inst == NULL || format < 0 || format > 2) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (meta == NULL) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!meta->core->is_sealed) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (format == 2) {
    rc = serde_parse_cli_lines(meta->core->info, wire_input, &data);
    if (rc != OCAML_SERDE_OK) {
      *out_inst = NULL;
      return rc;
    }
    return serde_wrap_c_inst(meta->core, data, 1, 1, out_inst);
  }
  if (format == 0) {
    crc = cdd_reflect_from_json(wire_input, meta->core->info, &data);
  } else {
    crc = cdd_reflect_from_form_urlencoded(wire_input, meta->core->info, &data);
  }
  if (crc != CDD_C_SUCCESS) {
    *out_inst = NULL;
    return ocaml_serde_oom_or_err(OCAML_SERDE_ERROR_PARSE);
  }
  return serde_wrap_c_inst(meta->core, data, 1, 1, out_inst);
}

/**
 * @brief Computes an RFC 7396 Merge Patch JSON string transforming `src` into
 * `dst` via `cdd_reflect_merge_patch`.
 * @param[in] src Baseline C struct instance.
 * @param[in] dst Modified C struct instance.
 * @param[out] out_patch_json Receives heap-allocated Merge Patch JSON string.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_diff_merge(
    const ocaml_serde_c_inst_t *src, const ocaml_serde_c_inst_t *dst,
    char **out_patch_json) {
  char *raw_patch = NULL;
  ocaml_serde_error_t rc;
  if (out_patch_json == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (src == NULL || dst == NULL) {
    *out_patch_json = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (strcmp(src->core->info->name, dst->core->info->name) != 0 ||
      src->core->info->size != dst->core->info->size) {
    *out_patch_json = NULL;
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (cdd_reflect_merge_patch(src->data, dst->data, src->core->info,
                              &raw_patch) != CDD_C_SUCCESS) {
    *out_patch_json = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_handoff_cdd_str(raw_patch, out_patch_json);
}

/**
 * @brief Applies an RFC 7396 Merge Patch (`is_json_patch = 0`) or RFC 6902 JSON
 * Patch (`is_json_patch = 1`) onto mutable `inst` in place.
 * @param[in] inst Mutable C struct instance.
 * @param[in] is_json_patch `0` for RFC 7396 Merge Patch, `1` for RFC 6902.
 * @param[in] patch_json Serialized patch JSON string.
 * @return `OCAML_SERDE_OK` on success, or `BORROWED_IMMUTABLE` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_c_inst_apply_patch(
    ocaml_serde_c_inst_t *inst, int is_json_patch, const char *patch_json) {
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (patch_json == NULL || (is_json_patch != 0 && is_json_patch != 1)) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (inst == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!inst->is_mutable) {
    return OCAML_SERDE_ERROR_BORROWED_IMMUTABLE;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (is_json_patch) {
    crc =
        cdd_reflect_apply_json_patch(inst->data, inst->core->info, patch_json);
    if (crc != CDD_C_SUCCESS) {
      return ocaml_serde_oom_or_err(strstr(patch_json, "\"test\"") != NULL
                                        ? OCAML_SERDE_ERROR_PATCH_TEST_FAILED
                                        : OCAML_SERDE_ERROR_PARSE);
    }
    return OCAML_SERDE_OK;
  }
  crc = cdd_reflect_apply_merge_patch(inst->data, inst->core->info, patch_json);
  if (crc != CDD_C_SUCCESS) {
    return ocaml_serde_oom_or_err(OCAML_SERDE_ERROR_PARSE);
  }
  return OCAML_SERDE_OK;
}
