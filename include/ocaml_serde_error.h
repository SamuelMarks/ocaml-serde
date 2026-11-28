/**
 * @file ocaml_serde_error.h
 * @module ocaml_serde_ffi
 * @brief Closed error status enumeration and diagnostic conversion primitives
 * across all four `ocaml-serde` axes (JSON, Struct/Class/Record, Enum, SQL).
 */

#ifndef OCAML_SERDE_ERROR_H
/** @brief Header include guard for `ocaml_serde_error.h`. */
#define OCAML_SERDE_ERROR_H

/* clang-format off */
#include "ocaml_serde_export.h"
/* clang-format on */

#ifdef __cplusplus
extern "C" {
#endif /* __cplusplus */

/**
 * @brief Closed status code enumeration returned by every `ocaml-serde` C89
 * facade function (`0` denotes success).
 */
typedef enum ocaml_serde_error {
  /** @brief Operation completed without error. */
  OCAML_SERDE_OK = 0,
  /** @brief Heap memory allocation failed (out of memory). */
  OCAML_SERDE_ERROR_MEMORY = 1,
  /** @brief Null output pointer or invalid argument value supplied. */
  OCAML_SERDE_ERROR_INVALID_ARGUMENT = 2,
  /** @brief Filesystem or stream input/output failure. */
  OCAML_SERDE_ERROR_IO = 3,
  /** @brief Underlying operating system or runtime failure. */
  OCAML_SERDE_ERROR_SYSTEM = 4,
  /** @brief Requested key, index, path, type, or variant was not found. */
  OCAML_SERDE_ERROR_NOT_FOUND = 5,
  /** @brief Malformed JSON, form-urlencoded, or wire literal syntax. */
  OCAML_SERDE_ERROR_PARSE = 6,
  /** @brief Requested dialect, selector, or feature is not supported. */
  OCAML_SERDE_ERROR_NOT_SUPPORTED = 7,
  /** @brief JSON, struct, or SQL cell runtime type did not match expectation.
   */
  OCAML_SERDE_ERROR_TYPE_MISMATCH = 8,
  /** @brief Required struct, class, record, or SQL column was missing. */
  OCAML_SERDE_ERROR_MISSING_FIELD = 9,
  /** @brief Unrecognized wire field encountered under `deny_unknown_fields`. */
  OCAML_SERDE_ERROR_UNKNOWN_FIELD = 10,
  /** @brief Unrecognized enum wire string or integer discriminator tag. */
  OCAML_SERDE_ERROR_UNKNOWN_VARIANT = 11,
  /** @brief Attempted to serialize or deserialize a `@serde(skip)` variant. */
  OCAML_SERDE_ERROR_SKIPPED_VARIANT = 12,
  /** @brief Array, row, or column index exceeded valid bounds. */
  OCAML_SERDE_ERROR_OUT_OF_BOUNDS = 13,
  /** @brief Integer, 128-bit, float, or 38-digit decimal overflow/NaN/Inf. */
  OCAML_SERDE_ERROR_NUMERIC_OVERFLOW = 14,
  /** @brief Field value violated min/max, length, pattern, or unique bounds. */
  OCAML_SERDE_ERROR_CONSTRAINT_VIOLATION = 15,
  /** @brief Duplicate JSON object key rejected under strict unique-key mode. */
  OCAML_SERDE_ERROR_DUPLICATE_KEY = 16,
  /** @brief Input nesting depth exceeded configured `max_depth`. */
  OCAML_SERDE_ERROR_MAX_DEPTH = 17,
  /** @brief Instance failed JSON Schema Draft 2020-12 / OAS 3.2 validation. */
  OCAML_SERDE_ERROR_SCHEMA_VALIDATION = 18,
  /** @brief RFC 6902 JSON Patch `test` operation assertion failed. */
  OCAML_SERDE_ERROR_PATCH_TEST_FAILED = 19,
  /** @brief Malformed SQL DDL, SQL literal, or PostgreSQL array wire text. */
  OCAML_SERDE_ERROR_SQL_SYNTAX = 20,
  /** @brief SQL row count violated expected single-row (`one`) cardinality. */
  OCAML_SERDE_ERROR_SQL_CARDINALITY = 21,
  /** @brief Operation attempted on a NULL or already-closed FFI handle. */
  OCAML_SERDE_ERROR_CLOSED_HANDLE = 22,
  /** @brief Child DOM handle accessed after destructive parent mutation. */
  OCAML_SERDE_ERROR_INVALIDATED_HANDLE = 23,
  /** @brief Mutating operation attempted on an immutable borrowed handle. */
  OCAML_SERDE_ERROR_BORROWED_IMMUTABLE = 24,
  /** @brief Caller-supplied destination buffer capacity was insufficient. */
  OCAML_SERDE_ERROR_BUFFER_TOO_SMALL = 25
} ocaml_serde_error_t;

/**
 * @brief Converts an `ocaml_serde_error_t` code into a static NUL-terminated
 * descriptive string.
 * @param[in] err Error code to describe.
 * @param[out] out_str Receives a non-NULL static NUL-terminated description.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_INVALID_ARGUMENT`
 * if `out_str` is NULL.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_error_to_string(ocaml_serde_error_t err, const char **out_str);

/**
 * @brief Maps an upstream `cdd_c_error_t` integer status code into the
 * corresponding `ocaml_serde_error_t` enumerator.
 * @param[in] cdd_err Upstream `cdd-c` status code (`0` = `CDD_C_SUCCESS`).
 * @param[out] out_err Receives the translated `ocaml_serde_error_t` code.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_INVALID_ARGUMENT`
 * if `out_err` is NULL.
 */
OCAML_SERDE_EXPORT OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_error_from_cdd(int cdd_err, ocaml_serde_error_t *out_err);

#ifdef __cplusplus
}
#endif /* __cplusplus */

#endif /* OCAML_SERDE_ERROR_H */
