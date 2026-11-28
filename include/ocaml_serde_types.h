/**
 * @file ocaml_serde_types.h
 * @module ocaml_serde_ffi
 * @brief Distinct opaque handle structs, enumerations, and fixed-width POD
 * records for the `ocaml-serde` ISO C89 FFI layer.
 */

#ifndef OCAML_SERDE_TYPES_H
/** @brief Header include guard for `ocaml_serde_types.h`. */
#define OCAML_SERDE_TYPES_H

/* clang-format off */
#include <stddef.h>
#if defined(_MSC_VER) && _MSC_VER < 1600
typedef signed char int8_t;
typedef unsigned char uint8_t;
typedef signed short int16_t;
typedef unsigned short uint16_t;
typedef signed int int32_t;
typedef unsigned int uint32_t;
typedef signed __int64 int64_t;
typedef unsigned __int64 uint64_t;
#else
#include <stdint.h>
#endif
/* clang-format on */

#ifdef __cplusplus
extern "C" {
#endif /* __cplusplus */

/** @brief Zero-copy Bigarray (`Bigstring`) byte element alias for OCaml 5.5. */
typedef uint8_t ocaml_serde_bigbytes_t;

/* ==========================================================================
 * 1. Distinct Opaque Handle Structs (Zero `void *` Handle Aliasing)
 * ========================================================================== */

/** @brief Opaque ref-counted & epoch-checked handle to a `JSON_Value` node. */
struct ocaml_serde_node;
/** @brief Typedef alias for opaque `JSON_Value` node handle. */
typedef struct ocaml_serde_node ocaml_serde_node_t;

/** @brief Opaque ref-counted & epoch-checked handle to a `JSON_Object`. */
struct ocaml_serde_obj;
/** @brief Typedef alias for opaque `JSON_Object` handle. */
typedef struct ocaml_serde_obj ocaml_serde_obj_t;

/** @brief Opaque ref-counted & epoch-checked handle to a `JSON_Array`. */
struct ocaml_serde_arr;
/** @brief Typedef alias for opaque `JSON_Array` handle. */
typedef struct ocaml_serde_arr ocaml_serde_arr_t;

/** @brief Opaque handle to an incremental non-blocking `cdd_json_push_parser`.
 */
struct ocaml_serde_push;
/** @brief Typedef alias for opaque incremental push parser handle. */
typedef struct ocaml_serde_push ocaml_serde_push_t;

/** @brief Opaque handle to a dynamic or static `cdd_enum_info` descriptor. */
struct ocaml_serde_enum_meta;
/** @brief Typedef alias for opaque enum reflection descriptor handle. */
typedef struct ocaml_serde_enum_meta ocaml_serde_enum_meta_t;

/** @brief Opaque handle to a dynamic or static `cdd_type_info` descriptor. */
struct ocaml_serde_type_meta;
/** @brief Typedef alias for opaque struct reflection descriptor handle. */
typedef struct ocaml_serde_type_meta ocaml_serde_type_meta_t;

/** @brief Opaque handle owning/borrowing a live reflected C struct instance. */
struct ocaml_serde_c_inst;
/** @brief Typedef alias for opaque reflected C struct instance handle. */
typedef struct ocaml_serde_c_inst ocaml_serde_c_inst_t;

/** @brief Opaque handle to a typed multi-row/multi-column SQL cell buffer. */
struct ocaml_serde_sql_buf;
/** @brief Typedef alias for opaque SQL bind and hydration cell buffer. */
typedef struct ocaml_serde_sql_buf ocaml_serde_sql_buf_t;

/* ==========================================================================
 * 2. Public FFI Discriminator Enumerations
 * ========================================================================== */

/**
 * @brief Runtime discriminator for JSON DOM value nodes.
 */
typedef enum ocaml_serde_json_kind {
  /** @brief JSON `null` literal. */
  OCAML_SERDE_JSON_NULL = 1,
  /** @brief JSON `true` or `false` boolean. */
  OCAML_SERDE_JSON_BOOL = 2,
  /** @brief JSON number (64-bit, 128-bit, IEEE-754 double, or exact lexeme). */
  OCAML_SERDE_JSON_NUMBER = 3,
  /** @brief JSON UTF-8 / binary-safe string. */
  OCAML_SERDE_JSON_STRING = 4,
  /** @brief JSON ordered array. */
  OCAML_SERDE_JSON_ARRAY = 5,
  /** @brief JSON insertion-ordered key-value object. */
  OCAML_SERDE_JSON_OBJECT = 6
} ocaml_serde_json_kind_t;

/**
 * @brief Exact numeric storage representation tag on a JSON number node.
 */
typedef enum ocaml_serde_num_kind {
  /** @brief IEEE-754 double-precision floating-point representation. */
  OCAML_SERDE_NUM_DOUBLE = 0,
  /** @brief Exact signed 64-bit integer representation. */
  OCAML_SERDE_NUM_INT64 = 1,
  /** @brief Exact unsigned 64-bit integer representation. */
  OCAML_SERDE_NUM_UINT64 = 2,
  /** @brief Exact signed 128-bit integer representation. */
  OCAML_SERDE_NUM_INT128 = 3,
  /** @brief Exact unsigned 128-bit integer representation. */
  OCAML_SERDE_NUM_UINT128 = 4
} ocaml_serde_num_kind_t;

/**
 * @brief `@serde` identifier and wire-name case transformation conventions.
 */
typedef enum ocaml_serde_case_rule {
  /** @brief Preserve original identifier verbatim. */
  OCAML_SERDE_CASE_NONE = 0,
  /** @brief Transform words to `lowercase`. */
  OCAML_SERDE_CASE_LOWERCASE = 1,
  /** @brief Transform words to `UPPERCASE`. */
  OCAML_SERDE_CASE_UPPERCASE = 2,
  /** @brief Transform words to `PascalCase`. */
  OCAML_SERDE_CASE_PASCAL_CASE = 3,
  /** @brief Transform words to `camelCase`. */
  OCAML_SERDE_CASE_CAMEL_CASE = 4,
  /** @brief Transform words to `snake_case`. */
  OCAML_SERDE_CASE_SNAKE_CASE = 5,
  /** @brief Transform words to `SCREAMING_SNAKE_CASE`. */
  OCAML_SERDE_CASE_SCREAMING_SNAKE_CASE = 6,
  /** @brief Transform words to `kebab-case`. */
  OCAML_SERDE_CASE_KEBAB_CASE = 7,
  /** @brief Transform words to `SCREAMING-KEBAB-CASE`. */
  OCAML_SERDE_CASE_SCREAMING_KEBAB_CASE = 8,
  /** @brief Transform words to `Train-Case`. */
  OCAML_SERDE_CASE_TRAIN_CASE = 9
} ocaml_serde_case_rule_t;

/**
 * @brief Logical field kind for reflected C89 `cdd_type_info` members.
 */
typedef enum ocaml_serde_field_kind {
  /** @brief Unclassified field kind. */
  OCAML_SERDE_FIELD_UNKNOWN = 0,
  /** @brief Signed or unsigned integer field (`int8`..`uint64`). */
  OCAML_SERDE_FIELD_INTEGER = 1,
  /** @brief Floating-point number field (`float` or `double`). */
  OCAML_SERDE_FIELD_NUMBER = 2,
  /** @brief Boolean (`0` or `1`) integer field. */
  OCAML_SERDE_FIELD_BOOLEAN = 3,
  /** @brief Heap-allocated NUL-terminated `char *` string field. */
  OCAML_SERDE_FIELD_STRING = 4,
  /** @brief Integer-backed enum field linked to a registered enum. */
  OCAML_SERDE_FIELD_ENUM = 5,
  /** @brief Nested reflected struct field or pointer. */
  OCAML_SERDE_FIELD_OBJECT = 6,
  /** @brief Dynamic or fixed-length array field. */
  OCAML_SERDE_FIELD_ARRAY = 7
} ocaml_serde_field_kind_t;

/**
 * @brief Target SQL dialect for DDL, DML, identifier quoting, and literals.
 */
typedef enum ocaml_serde_sql_dialect {
  /** @brief SQLite 3 dialect (`"ident"`, `?` placeholders, JSON arrays). */
  OCAML_SERDE_SQL_SQLITE = 0,
  /** @brief PostgreSQL dialect (`"ident"`, `$1..$N`, native `'{...}'` arrays).
   */
  OCAML_SERDE_SQL_POSTGRES = 1,
  /** @brief MySQL / MariaDB dialect (`` `ident` ``, `?`, `JSON` columns). */
  OCAML_SERDE_SQL_MYSQL = 2,
  /** @brief IBM Db2 dialect (`"ident"`, `?`, `MERGE` / `DECFLOAT`). */
  OCAML_SERDE_SQL_DB2 = 3,
  /** @brief ANSI / ODBC 3.52 dialect (`"ident"`, `?` placeholders). */
  OCAML_SERDE_SQL_ODBC = 4
} ocaml_serde_sql_dialect_t;

/**
 * @brief Runtime cell value tag inside `ocaml_serde_sql_buf_t`.
 */
typedef enum ocaml_serde_sql_cell_kind {
  /** @brief SQL `NULL` value. */
  OCAML_SERDE_CELL_NULL = 0,
  /** @brief Boolean cell (`0` or `1`). */
  OCAML_SERDE_CELL_BOOL = 1,
  /** @brief Signed 32-bit integer cell. */
  OCAML_SERDE_CELL_I32 = 2,
  /** @brief Signed 64-bit integer cell. */
  OCAML_SERDE_CELL_I64 = 3,
  /** @brief Unsigned 64-bit integer cell. */
  OCAML_SERDE_CELL_U64 = 4,
  /** @brief Signed 128-bit integer cell. */
  OCAML_SERDE_CELL_I128 = 5,
  /** @brief IEEE-754 64-bit floating-point cell. */
  OCAML_SERDE_CELL_F64 = 6,
  /** @brief Exact 38-digit fixed-point decimal cell. */
  OCAML_SERDE_CELL_DECIMAL = 7,
  /** @brief UTF-8 text cell. */
  OCAML_SERDE_CELL_TEXT = 8,
  /** @brief Raw binary `BLOB` byte slice cell. */
  OCAML_SERDE_CELL_BLOB = 9,
  /** @brief Encoded scalar array wire literal cell. */
  OCAML_SERDE_CELL_SCALAR_ARRAY = 10,
  /** @brief Serialized JSON / JSONB document cell. */
  OCAML_SERDE_CELL_JSON = 11
} ocaml_serde_sql_cell_kind_t;

/* ==========================================================================
 * 3. Fixed-Width Pure POD Structs (Automatic OCaml Record Marshaling)
 * ========================================================================== */

/**
 * @brief Fixed-width POD representation of a signed 128-bit integer.
 */
struct ocaml_serde_i128_pod {
  /** @brief Lower unsigned 64 bits. */
  uint64_t i128_low;
  /** @brief Upper two's-complement signed 64 bits. */
  int64_t i128_high;
};
/** @brief Typedef alias for signed 128-bit POD struct. */
typedef struct ocaml_serde_i128_pod ocaml_serde_i128_pod_t;

/**
 * @brief Fixed-width POD representation of an unsigned 128-bit integer.
 */
struct ocaml_serde_u128_pod {
  /** @brief Lower unsigned 64 bits. */
  uint64_t u128_low;
  /** @brief Upper unsigned 64 bits. */
  uint64_t u128_high;
};
/** @brief Typedef alias for unsigned 128-bit POD struct. */
typedef struct ocaml_serde_u128_pod ocaml_serde_u128_pod_t;

/**
 * @brief Fixed-width 38-digit base-10^9 fixed-point decimal POD compatible
 * with `c_orm_decimal_t` (`../ocaml-orm`).
 */
struct ocaml_serde_decimal_pod {
  /** @brief Four little-endian base-1,000,000,000 unsigned limbs (36-38
   * digits). */
  uint32_t dec_limbs[4];
  /** @brief Fractional base-10 scale (`0..38`). */
  int32_t dec_scale;
  /** @brief Algebraic sign (`0` non-negative, `1` negative). */
  int32_t dec_sign;
  /** @brief Non-zero if value represents SQL `NaN` (`DECFLOAT`). */
  int32_t dec_is_nan;
};
/** @brief Typedef alias for 38-digit fixed-point decimal POD struct. */
typedef struct ocaml_serde_decimal_pod ocaml_serde_decimal_pod_t;

/**
 * @brief Configurable parser behavior flags for JSON / JSONC inputs.
 */
struct ocaml_serde_parse_opts_pod {
  /** @brief Non-zero to permit C/C++ line and block comments (JSONC). */
  int32_t po_allow_comments;
  /** @brief Non-zero to permit trailing commas in arrays and objects. */
  int32_t po_allow_trailing_commas;
  /** @brief Non-zero to reject duplicate object keys with `DUPLICATE_KEY`. */
  int32_t po_reject_duplicate_keys;
  /** @brief Maximum container nesting depth (`<= 0` uses default `512`). */
  int32_t po_max_depth;
};
/** @brief Typedef alias for JSON parser options POD struct. */
typedef struct ocaml_serde_parse_opts_pod ocaml_serde_parse_opts_pod_t;

/**
 * @brief Structured line, column, and byte-offset location for parse errors.
 */
struct ocaml_serde_parse_err_pod {
  /** @brief 1-based line number where parsing failed (`0` if unavailable). */
  int64_t pe_line;
  /** @brief 1-based column number where parsing failed (`0` if unavailable). */
  int64_t pe_column;
  /** @brief 0-based byte offset where parsing failed. */
  int64_t pe_byte_offset;
};
/** @brief Typedef alias for JSON parse error location POD struct. */
typedef struct ocaml_serde_parse_err_pod ocaml_serde_parse_err_pod_t;

/**
 * @brief Source span coordinates attached to a parsed JSON DOM node.
 */
struct ocaml_serde_loc_pod {
  /** @brief 1-based source line number (`0` for synthetic nodes). */
  int64_t loc_line;
  /** @brief 1-based source column number (`0` for synthetic nodes). */
  int64_t loc_column;
  /** @brief 0-based byte offset from start of input buffer. */
  int64_t loc_byte_offset;
};
/** @brief Typedef alias for DOM node source location POD struct. */
typedef struct ocaml_serde_loc_pod ocaml_serde_loc_pod_t;

/**
 * @brief Validation and `@serde` attribute flags for dynamic `cdd_field_info`
 * registration.
 */
struct ocaml_serde_field_spec_pod {
  /** @brief Minimum numeric bound (active when `fs_has_min != 0`). */
  double fs_min_val;
  /** @brief Maximum numeric bound (active when `fs_has_max != 0`). */
  double fs_max_val;
  /** @brief Minimum string/array length (active when `fs_has_min_len != 0`). */
  int64_t fs_min_len;
  /** @brief Maximum string/array length (active when `fs_has_max_len != 0`). */
  int64_t fs_max_len;
  /** @brief Non-zero when `fs_min_val` is enforced. */
  int32_t fs_has_min;
  /** @brief Non-zero when `fs_max_val` is enforced. */
  int32_t fs_has_max;
  /** @brief Non-zero when `fs_min_len` is enforced. */
  int32_t fs_has_min_len;
  /** @brief Non-zero when `fs_max_len` is enforced. */
  int32_t fs_has_max_len;
  /** @brief Non-zero when field is required during deserialization. */
  int32_t fs_required;
  /** @brief Non-zero when pointer/optional field accepts JSON `null`. */
  int32_t fs_nullable;
  /** @brief Non-zero when nested object fields are flattened inline. */
  int32_t fs_flatten;
  /** @brief Non-zero to omit field during serialization. */
  int32_t fs_skip_ser;
  /** @brief Non-zero to ignore field during deserialization. */
  int32_t fs_skip_de;
  /** @brief Non-zero when `fs_min_val` is strictly exclusive. */
  int32_t fs_exclusive_min;
  /** @brief Non-zero when `fs_max_val` is strictly exclusive. */
  int32_t fs_exclusive_max;
  /** @brief Non-zero when array elements must be pairwise unique. */
  int32_t fs_unique_items;
};
/** @brief Typedef alias for reflected field specification POD struct. */
typedef struct ocaml_serde_field_spec_pod ocaml_serde_field_spec_pod_t;

#ifdef __cplusplus
}
#endif /* __cplusplus */

#endif /* OCAML_SERDE_TYPES_H */
