/**
 * @file ocaml_serde_case_enum.c
 * @module ocaml_serde_case_enum
 * @brief Axis 3 ISO C89 implementation: `@serde` case-rule rewriting across all
 * 10 `CddSerdeCaseRule` conventions, dynamic/static `cdd_enum_info` metadata
 * builders, alias & ASCII case-insensitive wire decoding, and `@serde(other)`
 * fallback resolution.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
#include <string.h>
/* clang-format on */

/**
 * @brief Performs ASCII case-insensitive equality comparison of two strings.
 * @param[in] a First NUL-terminated string.
 * @param[in] b Second NUL-terminated string.
 * @param[out] out_eq Receives `1` if ASCII-case-insensitively equal, `0` else.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
serde_ascii_ieq(const char *a, const char *b, int *out_eq) {
  size_t i = 0u;
  while (a[i] != '\0' && b[i] != '\0') {
    char ca = a[i];
    char cb = b[i];
    if (ca >= 'A' && ca <= 'Z') {
      ca = (char)(ca + ('a' - 'A'));
    }
    if (cb >= 'A' && cb <= 'Z') {
      cb = (char)(cb + ('a' - 'A'));
    }
    if (ca != cb) {
      *out_eq = 0;
      return OCAML_SERDE_OK;
    }
    i++;
  }
  *out_eq = (a[i] == b[i]) ? 1 : 0;
  return OCAML_SERDE_OK;
}

/**
 * @brief Parses a case-rule name into `ocaml_serde_case_rule_t`.
 * @param[in] rule_str Case rule identifier string.
 * @param[out] out_rule Receives `OCAML_SERDE_CASE_*` integer tag.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_case_parse(const char *rule_str, int *out_rule) {
  enum CddSerdeCaseRule parsed = CDD_SERDE_CASE_NONE;
  cdd_c_error_t crc;
  if (rule_str == NULL || out_rule == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  crc = cdd_serde_parse_case_rule(rule_str, &parsed);
  if (crc != CDD_C_SUCCESS) {
    *out_rule = 0;
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  *out_rule = (int)parsed;
  return OCAML_SERDE_OK;
}

/**
 * @brief Returns the canonical string spelling of a case rule tag.
 * @param[in] rule `OCAML_SERDE_CASE_*` integer tag.
 * @param[out] out_str Receives static canonical rule name.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_case_to_string(int rule, const char **out_str) {
  cdd_c_error_t crc;
  if (out_str == NULL || rule < 0 || rule > (int)CDD_SERDE_CASE_TRAINCASE) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  crc = cdd_serde_case_rule_to_str((enum CddSerdeCaseRule)rule, out_str);
  (void)crc;
  return OCAML_SERDE_OK;
}

/**
 * @brief Rewrites `ident` according to `rule` via `cdd_serde_transform_case`.
 * @param[in] ident Source identifier string.
 * @param[in] rule `OCAML_SERDE_CASE_*` integer tag.
 * @param[out] out_transformed Receives heap-allocated rewritten identifier.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_case_transform(
    const char *ident, int rule, char **out_transformed) {
  size_t ilen;
  size_t cap;
  void *buf = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (ident == NULL || out_transformed == NULL || rule < 0 ||
      rule > (int)CDD_SERDE_CASE_TRAINCASE) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  ilen = strlen(ident);
  cap = ilen * 2u + 8u;
  rc = ocaml_serde_calloc(cap, &buf);
  if (rc != OCAML_SERDE_OK) {
    *out_transformed = NULL;
    return rc;
  }
  crc = cdd_serde_transform_case(ident, (enum CddSerdeCaseRule)rule,
                                 (char *)buf, cap);
  (void)crc;
  return ocaml_serde_handoff_cdd_str((char *)buf, out_transformed);
}

/**
 * @brief Replaces all occurrences of non-empty `from_pat` with `to_pat` in
 * `input` via `cdd_serde_replace_str`.
 * @param[in] input Source string.
 * @param[in] from_pat Non-empty substring pattern to replace.
 * @param[in] to_pat Replacement substring.
 * @param[out] out_rewritten Receives heap-allocated rewritten string.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_str_replace(const char *input, const char *from_pat,
                        const char *to_pat, char **out_rewritten) {
  size_t ilen;
  size_t flen;
  size_t tlen;
  size_t count = 0u;
  const char *cur;
  size_t cap;
  void *buf = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (input == NULL || from_pat == NULL || from_pat[0] == '\0' ||
      to_pat == NULL || out_rewritten == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  ilen = strlen(input);
  flen = strlen(from_pat);
  tlen = strlen(to_pat);
  cur = input;
  while ((cur = strstr(cur, from_pat)) != NULL) {
    count++;
    cur += flen;
  }
  cap = ilen + count * tlen + 8u;
  rc = ocaml_serde_calloc(cap, &buf);
  if (rc != OCAML_SERDE_OK) {
    *out_rewritten = NULL;
    return rc;
  }
  crc = cdd_serde_replace_str(input, from_pat, to_pat, (char *)buf, cap);
  (void)crc;
  return ocaml_serde_handoff_cdd_str((char *)buf, out_rewritten);
}

/**
 * @brief Releases internal heap storage owned by `meta` (when not pinned by
 * global registration).
 * @param[in] meta Enum metadata struct.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
serde_enum_meta_free_owned(ocaml_serde_enum_meta_t *meta) {
  size_t i;
  size_t j;
  ocaml_serde_error_t frc;
  for (i = 0u; i < meta->n_entries; i++) {
    struct ocaml_serde_enum_var_entry *e = &meta->entries[i];
    frc = ocaml_serde_free(e->name);
    (void)frc;
    frc = ocaml_serde_free(e->wire_name);
    (void)frc;
    for (j = 0u; j < e->n_aliases; j++) {
      frc = ocaml_serde_free(e->aliases[j]);
      (void)frc;
    }
    frc = ocaml_serde_free(e->aliases);
    (void)frc;
  }
  frc = ocaml_serde_free(meta->entries);
  (void)frc;
  frc = ocaml_serde_free(meta->owned_variants);
  (void)frc;
  frc = ocaml_serde_free(meta->owned_name);
  (void)frc;
  return OCAML_SERDE_OK;
}

/**
 * @brief Allocates a dynamic `cdd_enum_info` builder handle with container-wide
 * `rename_all` case rule.
 * @param[in] name Enum type identifier (non-empty).
 * @param[in] rename_all_rule `OCAML_SERDE_CASE_*` rule tag.
 * @param[out] out_meta Receives newly allocated enum metadata handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_enum_meta_new(
    const char *name, int rename_all_rule, ocaml_serde_enum_meta_t **out_meta) {
  void *raw = NULL;
  ocaml_serde_enum_meta_t *m;
  ocaml_serde_error_t rc;
  if (name == NULL || name[0] == '\0' || out_meta == NULL ||
      rename_all_rule < 0 || rename_all_rule > (int)CDD_SERDE_CASE_TRAINCASE) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_calloc(sizeof(struct ocaml_serde_enum_meta), &raw);
  if (rc != OCAML_SERDE_OK) {
    *out_meta = NULL;
    return rc;
  }
  m = (ocaml_serde_enum_meta_t *)raw;
  rc = ocaml_serde_strdup_tracked(name, &m->owned_name);
  if (rc != OCAML_SERDE_OK) {
    ocaml_serde_error_t frc = ocaml_serde_free(m);
    (void)frc;
    *out_meta = NULL;
    return rc;
  }
  m->is_owned = 1;
  m->is_sealed = 0;
  m->is_registered = 0;
  m->rename_all_rule = rename_all_rule;
  *out_meta = m;
  return OCAML_SERDE_OK;
}

/**
 * @brief Removes `target_ei` from `cdd_reflect`'s global enum registry while
 * preserving all other registered types and enums.
 * @param[in] target_ei Enum descriptor pointer to unregister.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
serde_unregister_enum_global(const struct cdd_enum_info *target_ei) {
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
    saved_t[keep_t++] = ti;
  }
  crc = cdd_reflect_registered_enums_count(&n_e);
  (void)crc;
  for (i = 0u; i < n_e && keep_e < 64u; i++) {
    const struct cdd_enum_info *ei = NULL;
    crc = cdd_reflect_registered_enum_at(i, &ei);
    (void)crc;
    if (ei != target_ei) {
      saved_e[keep_e++] = ei;
    }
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
 * @brief Releases an `ocaml_serde_enum_meta_t` handle.
 * @param[in] meta Enum metadata handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_enum_meta_close(ocaml_serde_enum_meta_t *meta) {
  if (meta == NULL) {
    return OCAML_SERDE_OK;
  }
  if (meta->is_owned) {
    ocaml_serde_error_t frc;
    if (meta->is_registered) {
      frc = serde_unregister_enum_global(&meta->owned_info);
      (void)frc;
    }
    frc = serde_enum_meta_free_owned(meta);
    (void)frc;
  }
  return ocaml_serde_free(meta);
}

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
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_enum_meta_add_variant(
    ocaml_serde_enum_meta_t *meta, const char *name, const char *wire_override,
    int32_t int_val, int is_skip, int is_other) {
  char *dup_name = NULL;
  char *dup_wire = NULL;
  struct ocaml_serde_enum_var_entry *ent;
  ocaml_serde_error_t rc;
  if (meta == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (meta->is_sealed || name == NULL || name[0] == '\0' ||
      wire_override == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (meta->n_entries == meta->cap_entries) {
    size_t new_cap = meta->cap_entries == 0u ? 4u : meta->cap_entries * 2u;
    void *new_arr = NULL;
    rc = ocaml_serde_calloc(new_cap * sizeof(struct ocaml_serde_enum_var_entry),
                            &new_arr);
    if (rc != OCAML_SERDE_OK) {
      return rc;
    }
    if (meta->n_entries > 0u) {
      memcpy(new_arr, meta->entries,
             meta->n_entries * sizeof(struct ocaml_serde_enum_var_entry));
    }
    rc = ocaml_serde_free(meta->entries);
    (void)rc;
    meta->entries = (struct ocaml_serde_enum_var_entry *)new_arr;
    meta->cap_entries = new_cap;
  }
  rc = ocaml_serde_strdup_tracked(name, &dup_name);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (wire_override[0] != '\0') {
    rc = ocaml_serde_strdup_tracked(wire_override, &dup_wire);
  } else {
    size_t cap = strlen(name) * 2u + 8u;
    void *tbuf = NULL;
    rc = ocaml_serde_calloc(cap, &tbuf);
    if (rc == OCAML_SERDE_OK) {
      cdd_c_error_t crc = cdd_serde_transform_case(
          name, (enum CddSerdeCaseRule)meta->rename_all_rule, (char *)tbuf,
          cap);
      (void)crc;
      dup_wire = (char *)tbuf;
    }
  }
  if (rc != OCAML_SERDE_OK) {
    ocaml_serde_error_t frc = ocaml_serde_free(dup_name);
    (void)frc;
    return rc;
  }
  ent = &meta->entries[meta->n_entries];
  ent->name = dup_name;
  ent->wire_name = dup_wire;
  ent->aliases = NULL;
  ent->n_aliases = 0u;
  ent->value = int_val;
  ent->is_skip = is_skip ? 1 : 0;
  ent->is_other = is_other ? 1 : 0;
  meta->n_entries++;
  return OCAML_SERDE_OK;
}

/**
 * @brief Appends an accepted deserialization alias to the variant at
 * `variant_idx` on an unsealed `ocaml_serde_enum_meta_t`.
 * @param[in] meta Unsealed enum metadata handle.
 * @param[in] variant_idx Zero-based variant index.
 * @param[in] alias Non-empty alternative wire string.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_enum_meta_add_alias(
    ocaml_serde_enum_meta_t *meta, size_t variant_idx, const char *alias) {
  struct ocaml_serde_enum_var_entry *ent;
  void *new_arr = NULL;
  char *dup_alias = NULL;
  ocaml_serde_error_t rc;
  if (meta == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (meta->is_sealed || alias == NULL || alias[0] == '\0') {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (variant_idx >= meta->n_entries) {
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  ent = &meta->entries[variant_idx];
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
 * @brief Finalizes an `ocaml_serde_enum_meta_t` builder into a live immutable
 * `struct cdd_enum_info` table and optionally registers it globally.
 * @param[in] meta Enum metadata handle to seal.
 * @param[in] register_globally Non-zero to register in `cdd_reflect` registry.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_enum_meta_seal(
    ocaml_serde_enum_meta_t *meta, int register_globally) {
  void *raw_vars = NULL;
  size_t i;
  int other_idx = -1;
  ocaml_serde_error_t rc;
  if (meta == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (meta->is_sealed || meta->n_entries == 0u) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_calloc(
      meta->n_entries * sizeof(struct cdd_enum_variant_info), &raw_vars);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  meta->owned_variants = (struct cdd_enum_variant_info *)raw_vars;
  for (i = 0u; i < meta->n_entries; i++) {
    const struct ocaml_serde_enum_var_entry *e = &meta->entries[i];
    struct cdd_enum_variant_info *v = &meta->owned_variants[i];
    v->name = e->name;
    v->wire_name = e->wire_name;
    v->value = (int)e->value;
    v->skip = e->is_skip;
    v->is_other = e->is_other;
    v->aliases = (const char *const *)e->aliases;
    v->n_aliases = e->n_aliases;
    if (e->is_other && other_idx < 0) {
      other_idx = (int)i;
    }
  }
  meta->owned_info.name = meta->owned_name;
  meta->owned_info.variants = meta->owned_variants;
  meta->owned_info.n_variants = meta->n_entries;
  meta->owned_info.other_idx = other_idx;
  meta->info = &meta->owned_info;
  meta->is_sealed = 1;
  if (register_globally) {
    cdd_c_error_t crc = cdd_reflect_register_enum(meta->info);
    if (crc != CDD_C_SUCCESS) {
      meta->is_sealed = 0;
      meta->info = NULL;
      rc = ocaml_serde_free(meta->owned_variants);
      (void)rc;
      meta->owned_variants = NULL;
      return OCAML_SERDE_ERROR_MEMORY;
    }
    meta->is_registered = 1;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Wraps a static C `const struct cdd_enum_info *` pointer (or looks up
 * by registered `lookup_name` when `raw_enum_info_ptr == 0`) into a borrowed
 * `ocaml_serde_enum_meta_t` handle.
 * @param[in] raw_enum_info_ptr Address of `struct cdd_enum_info` or `0`.
 * @param[in] lookup_name Registered enum name when `raw_enum_info_ptr == 0`.
 * @param[out] out_meta Receives borrowed sealed enum metadata handle.
 * @return `OCAML_SERDE_OK` on success, or `NOT_FOUND` / `INVALID_ARGUMENT`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_enum_meta_from_c(
    uintptr_t raw_enum_info_ptr, const char *lookup_name,
    ocaml_serde_enum_meta_t **out_meta) {
  const struct cdd_enum_info *ei = NULL;
  void *raw = NULL;
  ocaml_serde_enum_meta_t *m;
  ocaml_serde_error_t rc;
  if (out_meta == NULL || lookup_name == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (raw_enum_info_ptr != (uintptr_t)0u) {
    ei = (const struct cdd_enum_info *)raw_enum_info_ptr;
  } else {
    if (lookup_name[0] == '\0') {
      *out_meta = NULL;
      return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
    }
    if (cdd_reflect_enum_by_name(lookup_name, &ei) != CDD_C_SUCCESS) {
      *out_meta = NULL;
      return OCAML_SERDE_ERROR_NOT_FOUND;
    }
  }
  rc = ocaml_serde_calloc(sizeof(struct ocaml_serde_enum_meta), &raw);
  if (rc != OCAML_SERDE_OK) {
    *out_meta = NULL;
    return rc;
  }
  m = (ocaml_serde_enum_meta_t *)raw;
  m->info = ei;
  m->is_owned = 0;
  m->is_sealed = 1;
  *out_meta = m;
  return OCAML_SERDE_OK;
}

/**
 * @brief Resolves an integer enum value `int_val` to its canonical wire string.
 * @param[in] meta Sealed enum metadata handle.
 * @param[in] int_val Integer enumerator value.
 * @param[out] out_wire Receives heap-allocated canonical wire string.
 * @return `OCAML_SERDE_OK` on success, or `SKIPPED_VARIANT` /
 * `UNKNOWN_VARIANT`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_enum_to_wire(
    const ocaml_serde_enum_meta_t *meta, int32_t int_val, char **out_wire) {
  const struct cdd_enum_variant_info *var = NULL;
  const char *w;
  if (out_wire == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (meta == NULL) {
    *out_wire = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!meta->is_sealed) {
    *out_wire = NULL;
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (cdd_reflect_find_enum_by_value(meta->info, (int)int_val, &var) !=
      CDD_C_SUCCESS) {
    *out_wire = NULL;
    return OCAML_SERDE_ERROR_UNKNOWN_VARIANT;
  }
  if (var->skip) {
    *out_wire = NULL;
    return OCAML_SERDE_ERROR_SKIPPED_VARIANT;
  }
  w = var->wire_name != NULL ? var->wire_name : var->name;
  return ocaml_serde_alloc_ffi_str_len(w, strlen(w), out_wire);
}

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
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_enum_of_wire(
    const ocaml_serde_enum_meta_t *meta, const char *wire_str,
    int case_insensitive, int32_t *out_int_val, int *out_matched_other) {
  const struct cdd_enum_info *ei;
  size_t i;
  size_t j;
  if (wire_str == NULL || out_int_val == NULL || out_matched_other == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  *out_int_val = 0;
  *out_matched_other = 0;
  if (meta == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!meta->is_sealed) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  ei = meta->info;

  /* 1. Exact wire_name / alias match */
  for (i = 0u; i < ei->n_variants; i++) {
    const struct cdd_enum_variant_info *v = &ei->variants[i];
    const char *w = v->wire_name != NULL ? v->wire_name : v->name;
    if (strcmp(w, wire_str) == 0) {
      if (v->skip) {
        return OCAML_SERDE_ERROR_SKIPPED_VARIANT;
      }
      *out_int_val = (int32_t)v->value;
      return OCAML_SERDE_OK;
    }
    for (j = 0u; j < v->n_aliases; j++) {
      if (strcmp(v->aliases[j], wire_str) == 0) {
        if (v->skip) {
          return OCAML_SERDE_ERROR_SKIPPED_VARIANT;
        }
        *out_int_val = (int32_t)v->value;
        return OCAML_SERDE_OK;
      }
    }
  }

  /* 2. Optional ASCII case-insensitive fold */
  if (case_insensitive) {
    for (i = 0u; i < ei->n_variants; i++) {
      const struct cdd_enum_variant_info *v = &ei->variants[i];
      const char *w = v->wire_name != NULL ? v->wire_name : v->name;
      int eq = 0;
      ocaml_serde_error_t irc = serde_ascii_ieq(w, wire_str, &eq);
      (void)irc;
      if (eq) {
        if (v->skip) {
          return OCAML_SERDE_ERROR_SKIPPED_VARIANT;
        }
        *out_int_val = (int32_t)v->value;
        return OCAML_SERDE_OK;
      }
      for (j = 0u; j < v->n_aliases; j++) {
        irc = serde_ascii_ieq(v->aliases[j], wire_str, &eq);
        (void)irc;
        if (eq) {
          if (v->skip) {
            return OCAML_SERDE_ERROR_SKIPPED_VARIANT;
          }
          *out_int_val = (int32_t)v->value;
          return OCAML_SERDE_OK;
        }
      }
    }
  }

  /* 3. @serde(other) fallback */
  if (ei->other_idx >= 0 && (size_t)ei->other_idx < ei->n_variants) {
    const struct cdd_enum_variant_info *ov =
        &ei->variants[(size_t)ei->other_idx];
    *out_int_val = (int32_t)ov->value;
    *out_matched_other = 1;
    return OCAML_SERDE_OK;
  }

  return OCAML_SERDE_ERROR_UNKNOWN_VARIANT;
}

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
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_enum_variant_info(
    const ocaml_serde_enum_meta_t *meta, size_t idx, size_t *out_count,
    char **out_wire, int32_t *out_int_val, int *out_is_skip) {
  const struct cdd_enum_variant_info *v;
  const char *w;
  if (out_count == NULL || out_wire == NULL || out_int_val == NULL ||
      out_is_skip == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (meta == NULL) {
    *out_wire = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!meta->is_sealed) {
    *out_wire = NULL;
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  *out_count = meta->info->n_variants;
  if (idx >= meta->info->n_variants) {
    *out_wire = NULL;
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  v = &meta->info->variants[idx];
  *out_int_val = (int32_t)v->value;
  *out_is_skip = v->skip ? 1 : 0;
  w = v->wire_name != NULL ? v->wire_name : v->name;
  return ocaml_serde_alloc_ffi_str_len(w, strlen(w), out_wire);
}
