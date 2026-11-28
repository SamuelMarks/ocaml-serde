/**
 * @file ocaml_serde_json_parse_ser.c
 * @module ocaml_serde_json_parse_ser
 * @brief RFC 8259 / JSONC parsing with structured `line`/`column`/`byte_offset`
 * diagnostics, zero-copy `Bigstring` parsing & serialization, file I/O, and
 * RFC 8785 JCS canonical serialization.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
#include <stdio.h>
#include <string.h>
/* clang-format on */

/**
 * @brief Computes container nesting depth of `[` and `{` across `buf[0..len)`
 * (skipping strings and comments when `allow_comments != 0`).
 * @param[in] buf Input UTF-8 JSON bytes.
 * @param[in] len Byte count in `buf`.
 * @param[in] allow_comments Non-zero when JSONC comments are permitted.
 * @param[out] out_max_depth Receives peak nesting depth observed.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
serde_scan_max_depth(const char *buf, size_t len, int allow_comments,
                     size_t *out_max_depth) {
  size_t i = 0u;
  size_t depth = 0u;
  size_t peak = 0u;
  int in_str = 0;
  while (i < len) {
    char c = buf[i];
    if (in_str) {
      if (c == '\\' && i + 1u < len) {
        i += 2u;
        continue;
      }
      if (c == '"') {
        in_str = 0;
      }
      i++;
    } else if (allow_comments && c == '/' && i + 1u < len &&
               buf[i + 1u] == '/') {
      i += 2u;
      while (i < len && buf[i] != '\n') {
        i++;
      }
    } else if (allow_comments && c == '/' && i + 1u < len &&
               buf[i + 1u] == '*') {
      i += 2u;
      while (i + 1u < len && !(buf[i] == '*' && buf[i + 1u] == '/')) {
        i++;
      }
      i += 2u;
    } else {
      if (c == '"') {
        in_str = 1;
      } else if (c == '{' || c == '[') {
        depth++;
        if (depth > peak) {
          peak = depth;
        }
      } else if ((c == '}' || c == ']') && depth > 0u) {
        depth--;
      }
      i++;
    }
  }
  *out_max_depth = peak;
  return OCAML_SERDE_OK;
}

/**
 * @brief Parses a byte slice of UTF-8 JSON / JSONC using `opts` and populates
 * structured error coordinates in `out_err` when parsing fails.
 * @param[in] bytes UTF-8 JSON byte buffer.
 * @param[in] len Byte length of `bytes`.
 * @param[in] opts Parser configuration POD.
 * @param[out] out_node Receives parsed root DOM node (`NULL` on parse failure).
 * @param[out] out_err Receives structured line/col/offset diagnostics.
 * @return `OCAML_SERDE_OK` on success, or `PARSE` / `DUPLICATE_KEY` /
 * `MAX_DEPTH` / `MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_json_parse_slice(
    const uint8_t *bytes, size_t len, const ocaml_serde_parse_opts_pod_t *opts,
    ocaml_serde_node_t **out_node, ocaml_serde_parse_err_pod_t *out_err) {
  char *nul_copy = NULL;
  JSON_Value *root_val = NULL;
  struct cdd_json_parse_options copts;
  struct cdd_json_parse_error cerr;
  size_t limit_depth;
  size_t observed_depth = 0u;
  size_t i;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;

  if (opts == NULL || out_node == NULL || out_err == NULL ||
      (bytes == NULL && len > 0u)) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  *out_node = NULL;
  out_err->pe_line = 0;
  out_err->pe_column = 0;
  out_err->pe_byte_offset = 0;

  /* Reject raw unescaped NUL bytes inside JSON text slice per RFC 8259 */
  for (i = 0u; i < len; i++) {
    if (bytes[i] == 0u) {
      out_err->pe_line = 1;
      out_err->pe_column = (int64_t)(i + 1u);
      out_err->pe_byte_offset = (int64_t)i;
      return OCAML_SERDE_ERROR_PARSE;
    }
  }

  limit_depth =
      opts->po_max_depth > 0 ? (size_t)opts->po_max_depth : (size_t)512u;
  rc = serde_scan_max_depth(bytes != NULL ? (const char *)bytes : "", len,
                            opts->po_allow_comments, &observed_depth);
  (void)rc;
  if (observed_depth > limit_depth) {
    return OCAML_SERDE_ERROR_MAX_DEPTH;
  }

  rc = ocaml_serde_strdup_tracked_len(bytes != NULL ? (const char *)bytes : "",
                                      len, &nul_copy);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }

  copts.allow_comments = opts->po_allow_comments ? 1 : 0;
  copts.allow_trailing_commas = opts->po_allow_trailing_commas ? 1 : 0;
  copts.reject_duplicate_keys = 0;
  copts.max_depth = limit_depth;

  if (!copts.allow_comments && !copts.allow_trailing_commas) {
    cerr.line = 1u;
    cerr.column = 1u;
    cerr.byte_offset = 0u;
    crc = cdd_json_parse_string_ex(nul_copy, &root_val, &cerr);
    if (crc != CDD_C_SUCCESS) {
      ocaml_serde_error_t frc = ocaml_serde_free(nul_copy);
      (void)frc;
      out_err->pe_line = (int64_t)cerr.line;
      out_err->pe_column = (int64_t)cerr.column;
      out_err->pe_byte_offset = (int64_t)cerr.byte_offset;
      return crc == CDD_C_ERROR_MEMORY ? OCAML_SERDE_ERROR_MEMORY
                                       : OCAML_SERDE_ERROR_PARSE;
    }
  } else {
    crc = cdd_json_parse_string_with_options(nul_copy, &copts, &root_val);
    if (crc != CDD_C_SUCCESS) {
      ocaml_serde_error_t frc = ocaml_serde_free(nul_copy);
      (void)frc;
      out_err->pe_line = 1;
      out_err->pe_column = 1;
      out_err->pe_byte_offset = 0;
      return crc == CDD_C_ERROR_MEMORY ? OCAML_SERDE_ERROR_MEMORY
                                       : OCAML_SERDE_ERROR_PARSE;
    }
  }

  if (opts->po_reject_duplicate_keys) {
    JSON_Value *dup_chk = NULL;
    copts.reject_duplicate_keys = 1;
    crc = cdd_json_parse_string_with_options(nul_copy, &copts, &dup_chk);
    if (crc != CDD_C_SUCCESS) {
      cdd_c_error_t jfrc = cdd_json_value_free(root_val);
      ocaml_serde_error_t frc = ocaml_serde_free(nul_copy);
      (void)jfrc;
      (void)frc;
      return crc == CDD_C_ERROR_MEMORY ? OCAML_SERDE_ERROR_MEMORY
                                       : OCAML_SERDE_ERROR_DUPLICATE_KEY;
    }
    {
      cdd_c_error_t jfrc = cdd_json_value_free(dup_chk);
      (void)jfrc;
    }
  }

  rc = ocaml_serde_free(nul_copy);
  (void)rc;
  return ocaml_serde_dom_wrap_root(root_val, 1, 1, out_node);
}

/**
 * @brief Parses a slice of a zero-copy OCaml `Bigstring` (`Bigarray.Array1`).
 * @param[in] bigbuf Rooted `Bigstring` data pointer.
 * @param[in] offset Starting byte offset in `bigbuf`.
 * @param[in] len Number of bytes to parse from `bigbuf + offset`.
 * @param[in] opts Parser configuration POD.
 * @param[out] out_node Receives parsed root DOM node.
 * @param[out] out_err Receives structured line/col/offset diagnostics.
 * @return `OCAML_SERDE_OK` on success, or parse/memory error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_json_parse_bigstring(
    const ocaml_serde_bigbytes_t *bigbuf, size_t offset, size_t len,
    const ocaml_serde_parse_opts_pod_t *opts, ocaml_serde_node_t **out_node,
    ocaml_serde_parse_err_pod_t *out_err) {
  if (bigbuf == NULL && len > 0u) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  return ocaml_serde_json_parse_slice(
      bigbuf != NULL ? (const uint8_t *)(bigbuf + offset) : NULL, len, opts,
      out_node, out_err);
}

/**
 * @brief Parses a JSON file directly from disk.
 * @param[in] path Filesystem path to read.
 * @param[in] opts Parser configuration POD.
 * @param[out] out_node Receives parsed root DOM node.
 * @return `OCAML_SERDE_OK` on success, or `IO` / `PARSE` / `MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_json_parse_file(
    const char *path, const ocaml_serde_parse_opts_pod_t *opts,
    ocaml_serde_node_t **out_node) {
  FILE *fp;
  void *buf = NULL;
  size_t total = 0u;
  size_t cap = 0u;
  ocaml_serde_parse_err_pod_t perr;
  ocaml_serde_error_t rc;
  ocaml_serde_error_t frc;

  if (path == NULL || opts == NULL || out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  *out_node = NULL;
  fp = fopen(path, "rb");
  if (fp == NULL) {
    return OCAML_SERDE_ERROR_IO;
  }
  for (;;) {
    uint8_t chunk[64];
    size_t got = fread(chunk, 1u, sizeof(chunk), fp);
    if (got == 0u) {
      break;
    }
    if (total + got + 1u > cap) {
      size_t new_cap = cap == 0u ? 128u : cap * 2u;
      void *new_buf = NULL;
      rc = ocaml_serde_calloc(new_cap, &new_buf);
      if (rc != OCAML_SERDE_OK) {
        frc = ocaml_serde_free(buf);
        (void)frc;
        fclose(fp);
        return rc;
      }
      if (total > 0u) {
        memcpy(new_buf, buf, total);
      }
      frc = ocaml_serde_free(buf);
      (void)frc;
      buf = new_buf;
      cap = new_cap;
    }
    memcpy((uint8_t *)buf + total, chunk, got);
    total += got;
  }
  fclose(fp);
  rc = ocaml_serde_json_parse_slice(buf != NULL ? (const uint8_t *)buf
                                                : (const uint8_t *)"",
                                    total, opts, out_node, &perr);
  frc = ocaml_serde_free(buf);
  (void)frc;
  return rc;
}

/**
 * @brief Serializes a JSON DOM node to a heap-allocated UTF-8 string in
 * compact (`mode = 0`), pretty (`mode = 1`), or RFC 8785 JCS canonical
 * (`mode = 2`) format.
 * @param[in] node Live DOM node handle.
 * @param[in] mode `0` = compact, `1` = pretty, `2` = RFC 8785 JCS canonical.
 * @param[out] out_json Receives newly allocated NUL-terminated JSON string.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_json_serialize(
    const ocaml_serde_node_t *node, int mode, char **out_json) {
  char *ser = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (out_json == NULL || mode < 0 || mode > 2) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(node, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_json = NULL;
    return rc;
  }
  if (mode == 0) {
    crc = cdd_json_serialize_to_string(node->val, &ser);
  } else if (mode == 1) {
    crc = cdd_json_serialize_to_string_pretty(node->val, &ser);
  } else {
    crc = cdd_json_serialize_to_string_canonical(node->val, &ser);
  }
  if (crc != CDD_C_SUCCESS) {
    *out_json = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_handoff_cdd_str(ser, out_json);
}

/**
 * @brief Serializes a JSON DOM node directly into a caller-supplied zero-copy
 * `Bigstring` slice (`bigbuf + offset`, capacity `cap`).
 * @param[in] node Live DOM node handle.
 * @param[in] mode `0` = compact, `1` = pretty, `2` = RFC 8785 JCS canonical.
 * @param[in,out] bigbuf Destination `Bigstring` buffer.
 * @param[in] offset Byte offset in `bigbuf`.
 * @param[in] cap Available byte capacity starting at `offset`.
 * @param[out] out_written Receives number of UTF-8 JSON bytes written.
 * @return `OCAML_SERDE_OK` on success, or `BUFFER_TOO_SMALL` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_json_serialize_bigstring(
    const ocaml_serde_node_t *node, int mode, ocaml_serde_bigbytes_t *bigbuf,
    size_t offset, size_t cap, size_t *out_written) {
  char *ser = NULL;
  size_t len;
  ocaml_serde_error_t rc;
  if (bigbuf == NULL || out_written == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_json_serialize(node, mode, &ser);
  if (rc != OCAML_SERDE_OK) {
    *out_written = 0u;
    return rc;
  }
  len = strlen(ser);
  if (len > cap) {
    ocaml_serde_error_t frc = ocaml_serde_free_cstring(ser);
    (void)frc;
    *out_written = 0u;
    return OCAML_SERDE_ERROR_BUFFER_TOO_SMALL;
  }
  memcpy(bigbuf + offset, ser, len);
  *out_written = len;
  return ocaml_serde_free_cstring(ser);
}

/**
 * @brief Writes a JSON DOM node to a filesystem path.
 * @param[in] node Live DOM node handle.
 * @param[in] path Destination file path.
 * @param[in] pretty Non-zero for pretty-printed formatting.
 * @return `OCAML_SERDE_OK` on success, or `IO` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_json_write_file(
    const ocaml_serde_node_t *node, const char *path, int pretty) {
  char *ser = NULL;
  FILE *fp;
  size_t len;
  size_t nw;
  ocaml_serde_error_t rc;
  ocaml_serde_error_t frc;
  if (path == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_json_serialize(node, pretty ? 1 : 0, &ser);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  fp = fopen(path, "wb");
  if (fp == NULL) {
    frc = ocaml_serde_free_cstring(ser);
    (void)frc;
    return OCAML_SERDE_ERROR_IO;
  }
  len = strlen(ser);
  nw = fwrite(ser, 1u, len, fp);
  fclose(fp);
  frc = ocaml_serde_free_cstring(ser);
  (void)frc;
  return nw == len ? OCAML_SERDE_OK : OCAML_SERDE_ERROR_IO;
}
