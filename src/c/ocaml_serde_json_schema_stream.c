/**
 * @file ocaml_serde_json_schema_stream.c
 * @module ocaml_serde_json_schema_stream
 * @brief JSON Schema Draft 2020-12 / OpenAPI 3.2 validation, NDJSON (JSON
 * Lines) parsing & serialization, and incremental non-blocking push JSON
 * parsing.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
/* clang-format on */

/**
 * @brief Validates `instance` against a JSON Schema Draft 2020-12 / OpenAPI 3.2
 * `schema` DOM node (`JSONObject` or `JSONBoolean`).
 * @param[in] schema JSON Schema DOM node handle.
 * @param[in] instance JSON instance DOM node handle to validate.
 * @return `OCAML_SERDE_OK` if valid, or `SCHEMA_VALIDATION` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_schema_validate(
    const ocaml_serde_node_t *schema, const ocaml_serde_node_t *instance) {
  cdd_c_error_t crc;
  ocaml_serde_error_t rc = ocaml_serde_node_check(schema, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  rc = ocaml_serde_node_check(instance, 0);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (schema->val->type != JSONObject && schema->val->type != JSONBoolean) {
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  crc = cdd_json_schema_validate(schema->val, instance->val);
  if (crc == CDD_C_SUCCESS) {
    return OCAML_SERDE_OK;
  }
  return crc == CDD_C_ERROR_MEMORY ? OCAML_SERDE_ERROR_MEMORY
                                   : OCAML_SERDE_ERROR_SCHEMA_VALIDATION;
}

/**
 * @brief Parses a single NDJSON line (ignoring trailing `\r`/`\n`) into an
 * owned DOM node.
 * @param[in] line NUL-terminated NDJSON record line.
 * @param[out] out_node Receives newly allocated DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `PARSE` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_ndjson_parse_line(const char *line, ocaml_serde_node_t **out_node) {
  JSON_Value *val = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (line == NULL || out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  crc = cdd_json_ndjson_parse_line(line, &val);
  if (crc != CDD_C_SUCCESS) {
    *out_node = NULL;
    return crc == CDD_C_ERROR_MEMORY ? OCAML_SERDE_ERROR_MEMORY
                                     : OCAML_SERDE_ERROR_PARSE;
  }
  return ocaml_serde_dom_wrap_root(val, 1, 1, out_node);
}

/**
 * @brief Parses a multi-line NDJSON document (skipping blank lines) into a JSON
 * array DOM node.
 * @param[in] ndjson_text NUL-terminated multi-line NDJSON payload.
 * @param[out] out_arr_node Receives newly allocated JSON array DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `PARSE` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_ndjson_parse_all(
    const char *ndjson_text, ocaml_serde_node_t **out_arr_node) {
  JSON_Value *arr_val = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (ndjson_text == NULL || out_arr_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  crc = cdd_json_ndjson_parse_string(ndjson_text, &arr_val);
  if (crc != CDD_C_SUCCESS) {
    *out_arr_node = NULL;
    return crc == CDD_C_ERROR_MEMORY ? OCAML_SERDE_ERROR_MEMORY
                                     : OCAML_SERDE_ERROR_PARSE;
  }
  return ocaml_serde_dom_wrap_root(arr_val, 1, 1, out_arr_node);
}

/**
 * @brief Serializes a JSON array DOM node into a `\n`-delimited NDJSON string.
 * @param[in] arr_node JSON array DOM node handle.
 * @param[out] out_ndjson Receives heap-allocated NDJSON string.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_ndjson_serialize(
    const ocaml_serde_node_t *arr_node, char **out_ndjson) {
  char *ser = NULL;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (out_ndjson == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(arr_node, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_ndjson = NULL;
    return rc;
  }
  if (arr_node->val->type != JSONArray) {
    *out_ndjson = NULL;
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  crc = cdd_json_ndjson_serialize_array(arr_node->val->array_val, &ser);
  if (crc != CDD_C_SUCCESS) {
    *out_ndjson = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return ocaml_serde_handoff_cdd_str(ser, out_ndjson);
}

/**
 * @brief Allocates and initializes an incremental non-blocking push JSON
 * parser.
 * @param[out] out_push Receives newly allocated push parser handle.
 * @return `OCAML_SERDE_OK` on success, or `MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_push_new(ocaml_serde_push_t **out_push) {
  void *raw = NULL;
  ocaml_serde_push_t *p;
  cdd_c_error_t crc;
  ocaml_serde_error_t rc;
  if (out_push == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_calloc(sizeof(struct ocaml_serde_push), &raw);
  if (rc != OCAML_SERDE_OK) {
    *out_push = NULL;
    return rc;
  }
  p = (ocaml_serde_push_t *)raw;
  crc = cdd_json_push_parser_init(&p->parser);
  (void)crc;
  *out_push = p;
  return OCAML_SERDE_OK;
}

/**
 * @brief Releases an `ocaml_serde_push_t` handle and its internal buffer.
 * @param[in] push Push parser handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_push_close(ocaml_serde_push_t *push) {
  cdd_c_error_t crc;
  if (push == NULL) {
    return OCAML_SERDE_OK;
  }
  crc = cdd_json_push_parser_free(&push->parser);
  (void)crc;
  return ocaml_serde_free(push);
}

/**
 * @brief Feeds a chunk of UTF-8 JSON bytes into an active push parser.
 * @param[in] push Active push parser handle.
 * @param[in] chunk Input byte chunk.
 * @param[in] len Byte length of `chunk`.
 * @return `OCAML_SERDE_OK` on success, or `MEMORY` / `PARSE` / `CLOSED_HANDLE`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_push_feed(
    ocaml_serde_push_t *push, const uint8_t *chunk, size_t len) {
  size_t i;
  cdd_c_error_t crc;
  if (push == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (chunk == NULL && len > 0u) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (len == 0u) {
    return OCAML_SERDE_OK;
  }
  for (i = 0u; i < len; i++) {
    if (chunk[i] == 0u) {
      return OCAML_SERDE_ERROR_PARSE;
    }
  }
  crc = cdd_json_push_parser_feed(&push->parser, (const char *)chunk, len);
  return crc == CDD_C_SUCCESS ? OCAML_SERDE_OK : OCAML_SERDE_ERROR_MEMORY;
}

/**
 * @brief Queries current buffered byte length and container depth of `push`.
 * @param[in] push Active push parser handle.
 * @param[out] out_buffered Receives accumulated byte count.
 * @param[out] out_depth Receives current `{`/`[` nesting depth.
 * @return `OCAML_SERDE_OK` on success, or `CLOSED_HANDLE`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_push_status(
    const ocaml_serde_push_t *push, size_t *out_buffered, int *out_depth) {
  if (out_buffered == NULL || out_depth == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (push == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  *out_buffered = push->parser.len;
  *out_depth = push->parser.depth;
  return OCAML_SERDE_OK;
}

/**
 * @brief Finalizes an incremental push parser, returning the parsed root DOM
 * node and resetting the push buffer for reuse.
 * @param[in] push Active push parser handle.
 * @param[out] out_node Receives newly allocated parsed DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `PARSE` / `MEMORY` / `CLOSED_HANDLE`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_push_finish(
    ocaml_serde_push_t *push, ocaml_serde_node_t **out_node) {
  JSON_Value *val = NULL;
  cdd_c_error_t crc;
  cdd_c_error_t frc;
  cdd_c_error_t irc;
  if (out_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (push == NULL) {
    *out_node = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  crc = cdd_json_push_parser_finish(&push->parser, &val);
  frc = cdd_json_push_parser_free(&push->parser);
  (void)frc;
  irc = cdd_json_push_parser_init(&push->parser);
  (void)irc;
  if (crc != CDD_C_SUCCESS) {
    *out_node = NULL;
    return crc == CDD_C_ERROR_MEMORY ? OCAML_SERDE_ERROR_MEMORY
                                     : OCAML_SERDE_ERROR_PARSE;
  }
  return ocaml_serde_dom_wrap_root(val, 1, 1, out_node);
}
