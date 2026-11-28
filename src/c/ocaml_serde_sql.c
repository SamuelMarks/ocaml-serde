/**
 * @file ocaml_serde_sql.c
 * @module ocaml_serde_sql
 * @brief 5-dialect SQL identifier quoting, placeholders, PostgreSQL & JSON
 * scalar-array wire codecs, `CREATE TABLE` DDL synthesis & parsing,
 * parameterized DML generation, and tabular `ocaml_serde_sql_buf_t` hydration &
 * dehydration.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
/* clang-format on */

/**
 * @brief Dynamic tracked byte buffer used to assemble SQL DDL, DML, and
 * literals without fixed-length truncation.
 */
struct serde_sbuf {
  /** @brief Tracked heap buffer (`NULL` before first append). */
  char *data;
  /** @brief Current byte length excluding NUL terminator. */
  size_t len;
  /** @brief Allocated byte capacity. */
  size_t cap;
  /** @brief Sticky error status (`OCAML_SERDE_OK` while healthy). */
  ocaml_serde_error_t err;
};

/**
 * @brief Frees internal storage of `sb` on error paths.
 * @param[in,out] sb Dynamic string buffer to clean up.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sbuf_cleanup(struct serde_sbuf *sb) {
  ocaml_serde_error_t rc = ocaml_serde_free(sb->data);
  sb->data = NULL;
  sb->len = 0u;
  sb->cap = 0u;
  return rc;
}

/**
 * @brief Appends `n` (`>= 1`) bytes from `src` onto `sb`, recording sticky OOM
 * in `sb->err` if allocation fails.
 * @param[in,out] sb Target dynamic string buffer.
 * @param[in] src Non-NULL source bytes.
 * @param[in] n Positive byte count to append.
 * @return `OCAML_SERDE_OK` or sticky error in `sb->err`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sbuf_append_len(struct serde_sbuf *sb, const char *src, size_t n) {
  if (sb->err != OCAML_SERDE_OK) {
    return sb->err;
  }
  if (sb->len + n + 1u > sb->cap) {
    size_t next_cap = sb->cap == 0u ? 64u : sb->cap * 2u;
    void *new_mem = NULL;
    ocaml_serde_error_t rc;
    while (next_cap < sb->len + n + 1u) {
      next_cap *= 2u;
    }
    rc = ocaml_serde_calloc(next_cap, &new_mem);
    if (rc != OCAML_SERDE_OK) {
      sb->err = rc;
      return rc;
    }
    if (sb->len > 0u) {
      memcpy(new_mem, sb->data, sb->len);
    }
    rc = ocaml_serde_free(sb->data);
    (void)rc;
    sb->data = (char *)new_mem;
    sb->cap = next_cap;
  }
  memcpy(sb->data + sb->len, src, n);
  sb->len += n;
  sb->data[sb->len] = '\0';
  return OCAML_SERDE_OK;
}

/**
 * @brief Appends non-empty NUL-terminated `s` onto `sb`.
 * @param[in,out] sb Target dynamic string buffer.
 * @param[in] s Non-empty NUL-terminated string to append.
 * @return `OCAML_SERDE_OK` or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sbuf_append_str(struct serde_sbuf *sb, const char *s) {
  return sbuf_append_len(sb, s, strlen(s));
}

/**
 * @brief Appends a single character `ch` onto `sb`.
 * @param[in,out] sb Target dynamic string buffer.
 * @param[in] ch Character to append.
 * @return `OCAML_SERDE_OK` or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sbuf_append_ch(struct serde_sbuf *sb, char ch) {
  return sbuf_append_len(sb, &ch, 1u);
}

/**
 * @brief Finalizes `sb` into a standard-`free` FFI heap string `*out_str` (or
 * propagates `sb->err`) and releases `sb`'s tracked buffer.
 * @param[in,out] sb Dynamic string buffer to finalize.
 * @param[out] out_str Receives newly allocated FFI string (`NULL` on error).
 * @return `OCAML_SERDE_OK` or error code.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sbuf_finish_ffi(struct serde_sbuf *sb, char **out_str) {
  ocaml_serde_error_t rc;
  ocaml_serde_error_t clrc;
  if (sb->err != OCAML_SERDE_OK) {
    rc = sb->err;
    clrc = sbuf_cleanup(sb);
    (void)clrc;
    *out_str = NULL;
    return rc;
  }
  rc = ocaml_serde_alloc_ffi_str_len(sb->data != NULL ? sb->data : "", sb->len,
                                     out_str);
  clrc = sbuf_cleanup(sb);
  (void)clrc;
  return rc;
}

/**
 * @brief Advances `*cursor` past ASCII whitespace (`' '`, `'\t'`, `'\r'`,
 * `'\n'`).
 * @param[in,out] cursor Input SQL/wire pointer cursor.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_skip_ascii_ws(const char **cursor) {
  const char *p = *cursor;
  while (*p != '\0' && strchr(" \t\r\n", *p) != NULL) {
    p++;
  }
  *cursor = p;
  return OCAML_SERDE_OK;
}

/**
 * @brief Tests whether `ch` is an unquoted ASCII SQL identifier character
 * (`[A-Za-z0-9_]`).
 * @param[in] ch ASCII character to test (`'\0'` returns `0`).
 * @param[out] out_is Receives `1` if identifier character, `0` otherwise.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_is_ident_char(char ch, int *out_is) {
  static const char k_ident_chars[] =
      "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_";
  *out_is = (ch != '\0' && strchr(k_ident_chars, ch) != NULL) ? 1 : 0;
  return OCAML_SERDE_OK;
}

/**
 * @brief Validates a `dialect` integer against `OCAML_SERDE_SQL_SQLITE..ODBC`.
 * @param[in] dialect Candidate dialect tag.
 * @return `OCAML_SERDE_OK` or `OCAML_SERDE_ERROR_INVALID_ARGUMENT`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_check_dialect(int dialect) {
  if (dialect < (int)OCAML_SERDE_SQL_SQLITE ||
      dialect > (int)OCAML_SERDE_SQL_ODBC) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Appends a dialect-quoted SQL identifier onto `sb`.
 * @param[in,out] sb Destination dynamic string buffer.
 * @param[in] dialect Validated SQL dialect tag.
 * @param[in] ident Non-empty identifier string.
 * @return `OCAML_SERDE_OK` or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_append_quoted_ident(struct serde_sbuf *sb, int dialect, const char *ident) {
  char q = (dialect == (int)OCAML_SERDE_SQL_MYSQL) ? '`' : '"';
  size_t i;
  ocaml_serde_error_t rc = sbuf_append_ch(sb, q);
  (void)rc;
  for (i = 0u; ident[i] != '\0'; i++) {
    if (ident[i] == q) {
      rc = sbuf_append_ch(sb, q);
      (void)rc;
    }
    rc = sbuf_append_ch(sb, ident[i]);
    (void)rc;
  }
  return sbuf_append_ch(sb, q);
}

/**
 * @brief Formats an unsigned integer into `out` in decimal ASCII without
 * calling deprecated `sprintf`.
 * @param[in] val Unsigned integer value.
 * @param[out] out Stack buffer of at least 24 bytes.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_fmt_ulong(unsigned long val, char *out) {
  char rev[24];
  size_t n = 0u;
  size_t i = 0u;
  if (val == 0ul) {
    out[0] = '0';
    out[1] = '\0';
    return OCAML_SERDE_OK;
  }
  while (val > 0ul) {
    rev[n++] = (char)('0' + (char)(val % 10ul));
    val /= 10ul;
  }
  while (n > 0u) {
    out[i++] = rev[--n];
  }
  out[i] = '\0';
  return OCAML_SERDE_OK;
}

/**
 * @brief Appends a 1-based parameter placeholder onto `sb` (`$N` on PostgreSQL,
 * `?` otherwise).
 * @param[in,out] sb Destination dynamic string buffer.
 * @param[in] dialect Validated SQL dialect tag.
 * @param[in] idx1 1-based bind parameter index.
 * @return `OCAML_SERDE_OK` or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_append_placeholder(struct serde_sbuf *sb, int dialect, size_t idx1) {
  if (dialect == (int)OCAML_SERDE_SQL_POSTGRES) {
    char tmp[32];
    ocaml_serde_error_t rc;
    tmp[0] = '$';
    rc = sql_fmt_ulong((unsigned long)idx1, tmp + 1);
    (void)rc;
    return sbuf_append_str(sb, tmp);
  }
  return sbuf_append_ch(sb, '?');
}

/**
 * @brief Compares `n` ASCII characters of `a` case-insensitively against a
 * `n`-byte lowercase ASCII keyword `b_lower`.
 * @param[in] a Candidate string slice.
 * @param[in] b_lower Lowercase ASCII keyword of length `>= n`.
 * @param[in] n Character count to compare.
 * @param[out] out_eq Receives `1` if equal, `0` otherwise.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_ascii_nieq(const char *a, const char *b_lower, size_t n, int *out_eq) {
  size_t i;
  for (i = 0u; i < n; i++) {
    unsigned char ca = (unsigned char)a[i];
    if (ca == 0u) {
      *out_eq = 0;
      return OCAML_SERDE_OK;
    }
    if (ca >= (unsigned char)'A' && ca <= (unsigned char)'Z') {
      ca = (unsigned char)(ca + ((unsigned char)'a' - (unsigned char)'A'));
    }
    if (ca != (unsigned char)b_lower[i]) {
      *out_eq = 0;
      return OCAML_SERDE_OK;
    }
  }
  *out_eq = 1;
  return OCAML_SERDE_OK;
}

/**
 * @brief Quotes a SQL table or column identifier safely for `dialect`.
 * @param[in] dialect `OCAML_SERDE_SQL_*` dialect tag.
 * @param[in] ident Non-empty identifier string.
 * @param[out] out_quoted Receives heap-allocated quoted SQL identifier.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_quote_ident(int dialect, const char *ident, char **out_quoted) {
  struct serde_sbuf sb;
  ocaml_serde_error_t rc;
  if (ident == NULL || ident[0] == '\0' || out_quoted == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = sql_check_dialect(dialect);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  memset(&sb, 0, sizeof(sb));
  rc = sql_append_quoted_ident(&sb, dialect, ident);
  (void)rc;
  return sbuf_finish_ffi(&sb, out_quoted);
}

/**
 * @brief Formats a 1-based parameter placeholder for `dialect`.
 * @param[in] dialect `OCAML_SERDE_SQL_*` dialect tag.
 * @param[in] param_index_1based 1-based parameter index (`>= 1`).
 * @param[out] out_placeholder Receives heap-allocated placeholder token.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_placeholder(
    int dialect, int32_t param_index_1based, char **out_placeholder) {
  struct serde_sbuf sb;
  ocaml_serde_error_t rc;
  if (param_index_1based < 1 || out_placeholder == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = sql_check_dialect(dialect);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  memset(&sb, 0, sizeof(sb));
  rc = sql_append_placeholder(&sb, dialect, (size_t)param_index_1based);
  (void)rc;
  return sbuf_finish_ffi(&sb, out_placeholder);
}

/**
 * @brief Appends a single-quoted SQL string literal (`'escaped''str'`) onto
 * `sb`.
 * @param[in,out] sb Destination dynamic string buffer.
 * @param[in] s Raw UTF-8 bytes.
 * @param[in] len Byte length of `s`.
 * @return `OCAML_SERDE_OK`, `SQL_SYNTAX` (if embedded NUL), or `MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_append_single_quoted_str(struct serde_sbuf *sb, const char *s, size_t len) {
  size_t i;
  ocaml_serde_error_t rc = sbuf_append_ch(sb, '\'');
  (void)rc;
  for (i = 0u; i < len; i++) {
    if (s[i] == '\0') {
      sb->err = OCAML_SERDE_ERROR_SQL_SYNTAX;
      return OCAML_SERDE_ERROR_SQL_SYNTAX;
    }
    if (s[i] == '\'') {
      rc = sbuf_append_ch(sb, '\'');
      (void)rc;
    }
    rc = sbuf_append_ch(sb, s[i]);
    (void)rc;
  }
  return sbuf_append_ch(sb, '\'');
}

/**
 * @brief Encodes a JSON array DOM node of scalars/nulls into a PostgreSQL text
 * array wire literal (`'{...}'` or `ARRAY[...]`).
 * @param[in] json_arr JSON array DOM node handle of scalar/null items.
 * @param[in] as_array_ctor `0` for PG wire `'{...}'`, `1` for `ARRAY[...]`.
 * @param[out] out_pg_wire Receives heap-allocated PostgreSQL array string.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_pg_array_encode(
    const ocaml_serde_node_t *json_arr, int as_array_ctor, char **out_pg_wire) {
  struct serde_sbuf sb;
  const JSON_Array *arr;
  size_t i;
  ocaml_serde_error_t rc;
  if (out_pg_wire == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(json_arr, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_pg_wire = NULL;
    return rc;
  }
  if (json_arr->val->type != JSONArray) {
    *out_pg_wire = NULL;
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  memset(&sb, 0, sizeof(sb));
  rc = sbuf_append_str(&sb, as_array_ctor ? "ARRAY[" : "{");
  (void)rc;
  arr = json_arr->val->array_val;
  for (i = 0u; i < arr->count && sb.err == OCAML_SERDE_OK; i++) {
    const JSON_Value *it = arr->items[i];
    if (i > 0u) {
      rc = sbuf_append_ch(&sb, ',');
      (void)rc;
    }
    if (it->type == JSONNull) {
      rc = sbuf_append_str(&sb, "NULL");
      (void)rc;
    } else if (it->type == JSONBoolean) {
      if (as_array_ctor) {
        rc = sbuf_append_str(&sb, it->boolean_val ? "TRUE" : "FALSE");
      } else {
        rc = sbuf_append_str(&sb, it->boolean_val ? "true" : "false");
      }
      (void)rc;
    } else if (it->type == JSONNumber) {
      if (it->raw_num_str != NULL) {
        rc = sbuf_append_str(&sb, it->raw_num_str);
        (void)rc;
      } else {
        char *ser = NULL;
        if (cdd_json_serialize_to_string(it, &ser) != CDD_C_SUCCESS) {
          sb.err = OCAML_SERDE_ERROR_MEMORY;
        } else {
          ocaml_serde_error_t frc;
          rc = sbuf_append_str(&sb, ser);
          (void)rc;
          frc = ocaml_serde_free(ser);
          (void)frc;
        }
      }
    } else if (it->type == JSONString) {
      const char *s = it->string_val;
      size_t slen = it->string_len;
      if (as_array_ctor) {
        rc = sql_append_single_quoted_str(&sb, s, slen);
        (void)rc;
      } else {
        size_t k;
        int need_q = (slen == 0u) ? 1 : 0;
        if (slen == 4u) {
          int eq_null = 0;
          ocaml_serde_error_t nrc = sql_ascii_nieq(s, "null", 4u, &eq_null);
          (void)nrc;
          if (eq_null) {
            need_q = 1;
          }
        }
        for (k = 0u; k < slen; k++) {
          char c = s[k];
          if (c == '\0') {
            sb.err = OCAML_SERDE_ERROR_SQL_SYNTAX;
            break;
          }
          if (strchr(",{}\"\\ \t\r\n", c) != NULL) {
            need_q = 1;
          }
        }
        if (sb.err == OCAML_SERDE_OK) {
          if (!need_q) {
            rc = sbuf_append_len(&sb, s, slen);
            (void)rc;
          } else {
            rc = sbuf_append_ch(&sb, '"');
            (void)rc;
            for (k = 0u; k < slen; k++) {
              if (s[k] == '"' || s[k] == '\\') {
                rc = sbuf_append_ch(&sb, '\\');
                (void)rc;
              }
              rc = sbuf_append_ch(&sb, s[k]);
              (void)rc;
            }
            rc = sbuf_append_ch(&sb, '"');
            (void)rc;
          }
        }
      }
    } else {
      sb.err = OCAML_SERDE_ERROR_TYPE_MISMATCH;
    }
  }
  rc = sbuf_append_ch(&sb, as_array_ctor ? ']' : '}');
  (void)rc;
  return sbuf_finish_ffi(&sb, out_pg_wire);
}

/**
 * @brief Appends a decoded PostgreSQL array element into `arr` (converting
 * unquoted booleans/numbers when `string_mode == 0`, or emitting `JSONString`
 * when `string_mode != 0` or `was_quoted != 0`).
 * @param[in,out] arr Target `JSON_Array *`.
 * @param[in] tok Element text bytes.
 * @param[in] len Byte length of `tok`.
 * @param[in] was_quoted Non-zero if element was quoted (`"..."` or `'...'`).
 * @param[in] string_mode Non-zero to keep all non-NULL elements as strings.
 * @return `OCAML_SERDE_OK` or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_pg_append_elem(JSON_Array *arr, const char *tok, size_t len, int was_quoted,
                   int string_mode) {
  JSON_Value *jv = NULL;
  if (!was_quoted) {
    int is_null = 0;
    if (len == 4u) {
      ocaml_serde_error_t nrc = sql_ascii_nieq(tok, "null", 4u, &is_null);
      (void)nrc;
    }
    if (is_null) {
      cdd_c_error_t nrc2 = cdd_json_value_init_null(&jv);
      (void)nrc2;
    } else if (!string_mode) {
      int is_true = 0;
      int is_false = 0;
      if (len == 4u) {
        ocaml_serde_error_t trc = sql_ascii_nieq(tok, "true", 4u, &is_true);
        (void)trc;
      } else if (len == 5u) {
        ocaml_serde_error_t frc2 = sql_ascii_nieq(tok, "false", 5u, &is_false);
        (void)frc2;
      }
      if ((len == 1u && (tok[0] == 't' || tok[0] == 'f')) || is_true ||
          is_false) {
        int b = (is_true || (len == 1u && tok[0] == 't')) ? 1 : 0;
        cdd_c_error_t brc = cdd_json_value_init_boolean(b, &jv);
        (void)brc;
      } else if (tok[0] == '-' || (tok[0] >= '0' && tok[0] <= '9')) {
        cdd_c_error_t prc = cdd_json_parse_string(tok, &jv);
        if (prc == CDD_C_ERROR_MEMORY) {
          return OCAML_SERDE_ERROR_MEMORY;
        }
        if (prc != CDD_C_SUCCESS) {
          cdd_c_error_t src =
              cdd_json_value_init_string_with_len(tok, len, &jv);
          (void)src;
        }
      } else {
        cdd_c_error_t src = cdd_json_value_init_string_with_len(tok, len, &jv);
        (void)src;
      }
    } else {
      cdd_c_error_t src = cdd_json_value_init_string_with_len(tok, len, &jv);
      (void)src;
    }
  } else {
    cdd_c_error_t src = cdd_json_value_init_string_with_len(tok, len, &jv);
    (void)src;
  }
  if (jv == NULL) {
    return OCAML_SERDE_ERROR_MEMORY;
  }
  if (cdd_json_array_append_value(arr, jv) != CDD_C_SUCCESS) {
    cdd_c_error_t frc = cdd_json_value_free(jv);
    (void)frc;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Parses a PostgreSQL text array wire literal (`'{...}'` or
 * `ARRAY[...]`) into a JSON array DOM node.
 * @param[in] pg_wire PostgreSQL array literal text.
 * @param[in] string_mode Non-zero to emit all non-NULL elements as JSON
 * strings.
 * @param[out] out_json_arr Receives newly allocated JSON array DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or `SQL_SYNTAX` / `MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_pg_array_decode(
    const char *pg_wire, int string_mode, ocaml_serde_node_t **out_json_arr) {
  const char *p;
  char close_ch;
  int is_ctor = 0;
  JSON_Value *arr_val = NULL;
  ocaml_serde_error_t rc;
  if (pg_wire == NULL || out_json_arr == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  p = pg_wire;
  rc = sql_skip_ascii_ws(&p);
  (void)rc;
  if (*p == '{') {
    close_ch = '}';
    p++;
  } else {
    int eq_arr = 0;
    rc = sql_ascii_nieq(p, "array", 5u, &eq_arr);
    (void)rc;
    if (!eq_arr) {
      *out_json_arr = NULL;
      return OCAML_SERDE_ERROR_SQL_SYNTAX;
    }
    p += 5u;
    rc = sql_skip_ascii_ws(&p);
    (void)rc;
    if (*p != '[') {
      *out_json_arr = NULL;
      return OCAML_SERDE_ERROR_SQL_SYNTAX;
    }
    close_ch = ']';
    is_ctor = 1;
    p++;
  }
  if (cdd_json_value_init_array(&arr_val) != CDD_C_SUCCESS) {
    *out_json_arr = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  rc = sql_skip_ascii_ws(&p);
  (void)rc;
  if (*p == close_ch) {
    p++;
    rc = sql_skip_ascii_ws(&p);
    (void)rc;
    if (*p != '\0') {
      cdd_c_error_t frc = cdd_json_value_free(arr_val);
      (void)frc;
      *out_json_arr = NULL;
      return OCAML_SERDE_ERROR_SQL_SYNTAX;
    }
    return ocaml_serde_dom_wrap_root(arr_val, 1, 1, out_json_arr);
  }

  for (;;) {
    struct serde_sbuf tok;
    int quoted = 0;
    memset(&tok, 0, sizeof(tok));
    rc = sql_skip_ascii_ws(&p);
    (void)rc;
    if (!is_ctor && *p == '"') {
      quoted = 1;
      p++;
      while (*p != '\0' && *p != '"') {
        if (*p == '\\') {
          p++;
          if (*p == '\0') {
            rc = OCAML_SERDE_ERROR_SQL_SYNTAX;
            goto elem_err;
          }
        }
        rc = sbuf_append_ch(&tok, *p);
        (void)rc;
        p++;
      }
      if (*p != '"') {
        rc = OCAML_SERDE_ERROR_SQL_SYNTAX;
        goto elem_err;
      }
      p++;
    } else if (is_ctor && *p == '\'') {
      quoted = 1;
      p++;
      for (;;) {
        if (*p == '\0') {
          rc = OCAML_SERDE_ERROR_SQL_SYNTAX;
          goto elem_err;
        }
        if (*p == '\'') {
          if (p[1] == '\'') {
            rc = sbuf_append_ch(&tok, '\'');
            (void)rc;
            p += 2u;
            continue;
          }
          p++;
          break;
        }
        rc = sbuf_append_ch(&tok, *p);
        (void)rc;
        p++;
      }
    } else {
      const char *start = p;
      size_t ulen;
      while (*p != '\0' && *p != ',' && *p != close_ch &&
             (is_ctor || (*p != '{' && *p != '"'))) {
        p++;
      }
      ulen = (size_t)(p - start);
      while (ulen > 0u && strchr(" \t\r\n", start[ulen - 1u]) != NULL) {
        ulen--;
      }
      if (ulen == 0u) {
        rc = OCAML_SERDE_ERROR_SQL_SYNTAX;
        goto elem_err;
      }
      rc = sbuf_append_len(&tok, start, ulen);
      (void)rc;
    }
    if (tok.err != OCAML_SERDE_OK) {
      rc = tok.err;
      goto elem_err;
    }

    rc = sql_skip_ascii_ws(&p);
    (void)rc;
    /* Strip optional PostgreSQL ::type cast inside ARRAY[...] */
    if (is_ctor && p[0] == ':' && p[1] == ':') {
      p += 2u;
      while (*p != '\0' && *p != ',' && *p != close_ch) {
        p++;
      }
    }

    rc =
        sql_pg_append_elem(arr_val->array_val, tok.data != NULL ? tok.data : "",
                           tok.len, quoted, string_mode);
    {
      ocaml_serde_error_t clrc = sbuf_cleanup(&tok);
      (void)clrc;
    }
    if (rc != OCAML_SERDE_OK) {
      cdd_c_error_t frc = cdd_json_value_free(arr_val);
      (void)frc;
      *out_json_arr = NULL;
      return rc;
    }
    if (*p == ',') {
      p++;
      continue;
    }
    if (*p == close_ch) {
      p++;
      break;
    }
    {
      cdd_c_error_t frc = cdd_json_value_free(arr_val);
      (void)frc;
      *out_json_arr = NULL;
      return OCAML_SERDE_ERROR_SQL_SYNTAX;
    }

  elem_err: {
    ocaml_serde_error_t clrc = sbuf_cleanup(&tok);
    cdd_c_error_t frc = cdd_json_value_free(arr_val);
    (void)clrc;
    (void)frc;
    *out_json_arr = NULL;
    return rc;
  }
  }

  rc = sql_skip_ascii_ws(&p);
  (void)rc;
  if (*p != '\0') {
    cdd_c_error_t frc = cdd_json_value_free(arr_val);
    (void)frc;
    *out_json_arr = NULL;
    return OCAML_SERDE_ERROR_SQL_SYNTAX;
  }
  return ocaml_serde_dom_wrap_root(arr_val, 1, 1, out_json_arr);
}

/**
 * @brief Appends the dialect-specific SQL column type for `f` onto `sb`.
 * @param[in,out] sb Destination dynamic string buffer.
 * @param[in] dialect Validated SQL dialect tag.
 * @param[in] f Reflected field descriptor.
 * @param[in] is_pk Non-zero if this column is the primary key.
 * @return `OCAML_SERDE_OK` or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_append_field_ddl_type(struct serde_sbuf *sb, int dialect,
                          const struct cdd_field_info *f, int is_pk) {
  char buf[64];
  switch (f->kind) {
  case CDD_FIELD_KIND_INTEGER:
    if (f->size == 16u) {
      return sbuf_append_str(sb, dialect == (int)OCAML_SERDE_SQL_SQLITE
                                     ? "TEXT"
                                     : "NUMERIC(39,0)");
    }
    return sbuf_append_str(sb, f->size <= 4u ? "INTEGER" : "BIGINT");
  case CDD_FIELD_KIND_NUMBER:
    if (dialect == (int)OCAML_SERDE_SQL_SQLITE) {
      return sbuf_append_str(sb, "REAL");
    }
    if (dialect == (int)OCAML_SERDE_SQL_MYSQL) {
      return sbuf_append_str(sb, "DOUBLE");
    }
    return sbuf_append_str(sb, "DOUBLE PRECISION");
  case CDD_FIELD_KIND_BOOLEAN:
    if (dialect == (int)OCAML_SERDE_SQL_SQLITE) {
      return sbuf_append_str(sb, "INTEGER");
    }
    if (dialect == (int)OCAML_SERDE_SQL_ODBC) {
      return sbuf_append_str(sb, "SMALLINT");
    }
    return sbuf_append_str(sb, "BOOLEAN");
  case CDD_FIELD_KIND_STRING:
  case CDD_FIELD_KIND_ENUM:
    if (f->has_max_len && f->max_len > 0u) {
      ocaml_serde_error_t rc;
      memcpy(buf, "VARCHAR(", 8u);
      rc = sql_fmt_ulong((unsigned long)f->max_len, buf + 8u);
      (void)rc;
      rc = sbuf_append_str(sb, buf);
      (void)rc;
      return sbuf_append_ch(sb, ')');
    }
    if (is_pk && dialect != (int)OCAML_SERDE_SQL_SQLITE &&
        dialect != (int)OCAML_SERDE_SQL_POSTGRES) {
      return sbuf_append_str(sb, "VARCHAR(255)");
    }
    if (dialect == (int)OCAML_SERDE_SQL_DB2 ||
        dialect == (int)OCAML_SERDE_SQL_ODBC) {
      return sbuf_append_str(sb, "VARCHAR(1024)");
    }
    return sbuf_append_str(sb, "TEXT");
  case CDD_FIELD_KIND_ARRAY:
    if (dialect == (int)OCAML_SERDE_SQL_POSTGRES) {
      if (f->elem_kind == CDD_FIELD_KIND_INTEGER) {
        return sbuf_append_str(sb, "BIGINT[]");
      }
      if (f->elem_kind == CDD_FIELD_KIND_NUMBER) {
        return sbuf_append_str(sb, "DOUBLE PRECISION[]");
      }
      if (f->elem_kind == CDD_FIELD_KIND_BOOLEAN) {
        return sbuf_append_str(sb, "BOOLEAN[]");
      }
      return sbuf_append_str(sb, "TEXT[]");
    }
    return sbuf_append_str(sb, dialect == (int)OCAML_SERDE_SQL_MYSQL ? "JSON"
                                                                     : "TEXT");
  default:
    if (dialect == (int)OCAML_SERDE_SQL_POSTGRES) {
      return sbuf_append_str(sb, "JSONB");
    }
    return sbuf_append_str(sb, dialect == (int)OCAML_SERDE_SQL_MYSQL ? "JSON"
                                                                     : "TEXT");
  }
}

/**
 * @brief Synthesizes a dialect-specific `CREATE TABLE` DDL statement from a
 * sealed `ocaml_serde_type_meta_t` schema.
 * @param[in] dialect `OCAML_SERDE_SQL_*` dialect tag.
 * @param[in] table_name Target SQL table name (`""` defaults to struct name).
 * @param[in] pk_column Optional primary-key column name (`""` if none).
 * @param[in] if_not_exists Non-zero to emit `IF NOT EXISTS` where supported.
 * @param[in] meta Sealed type metadata handle.
 * @param[out] out_ddl Receives heap-allocated SQL `CREATE TABLE` statement.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_emit_create_table(
    int dialect, const char *table_name, const char *pk_column,
    int if_not_exists, const ocaml_serde_type_meta_t *meta, char **out_ddl) {
  struct serde_sbuf sb;
  const struct cdd_type_info *ti;
  const char *eff_tbl;
  size_t i;
  size_t emitted = 0u;
  ocaml_serde_error_t rc;
  if (table_name == NULL || pk_column == NULL || out_ddl == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = sql_check_dialect(dialect);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (meta == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!meta->core->is_sealed) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  ti = meta->core->info;
  eff_tbl = table_name[0] != '\0' ? table_name : ti->name;
  memset(&sb, 0, sizeof(sb));
  rc = sbuf_append_str(&sb, "CREATE TABLE ");
  (void)rc;
  if (if_not_exists && (dialect == (int)OCAML_SERDE_SQL_SQLITE ||
                        dialect == (int)OCAML_SERDE_SQL_POSTGRES ||
                        dialect == (int)OCAML_SERDE_SQL_MYSQL)) {
    rc = sbuf_append_str(&sb, "IF NOT EXISTS ");
    (void)rc;
  }
  rc = sql_append_quoted_ident(&sb, dialect, eff_tbl);
  (void)rc;
  rc = sbuf_append_str(&sb, " (");
  (void)rc;

  for (i = 0u; i < ti->n_fields; i++) {
    const struct cdd_field_info *f = &ti->fields[i];
    const char *col = f->wire_name != NULL ? f->wire_name : f->name;
    int is_pk;
    if (f->skip) {
      continue;
    }
    is_pk = (pk_column[0] != '\0' &&
             (strcmp(col, pk_column) == 0 || strcmp(f->name, pk_column) == 0))
                ? 1
                : 0;
    if (emitted > 0u) {
      rc = sbuf_append_str(&sb, ", ");
      (void)rc;
    }
    rc = sql_append_quoted_ident(&sb, dialect, col);
    (void)rc;
    rc = sbuf_append_ch(&sb, ' ');
    (void)rc;
    rc = sql_append_field_ddl_type(&sb, dialect, f, is_pk);
    (void)rc;
    if (is_pk) {
      rc = sbuf_append_str(&sb, " PRIMARY KEY");
      (void)rc;
    } else if (f->required && !f->is_nullable) {
      rc = sbuf_append_str(&sb, " NOT NULL");
      (void)rc;
    }
    emitted++;
  }
  if (emitted == 0u) {
    sb.err = OCAML_SERDE_ERROR_CONSTRAINT_VIOLATION;
  }
  rc = sbuf_append_ch(&sb, ')');
  (void)rc;
  return sbuf_finish_ffi(&sb, out_ddl);
}

/**
 * @brief Skips ASCII whitespace and `--` SQL line comments at `*cursor`.
 * @param[in,out] cursor Input SQL pointer cursor.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_skip_ws(const char **cursor) {
  const char *p = *cursor;
  for (;;) {
    ocaml_serde_error_t rc = sql_skip_ascii_ws(&p);
    (void)rc;
    if (p[0] == '-' && p[1] == '-') {
      p += 2u;
      while (*p != '\0' && *p != '\n') {
        p++;
      }
      continue;
    }
    break;
  }
  *cursor = p;
  return OCAML_SERDE_OK;
}

/**
 * @brief Consumes a quoted (`"..."`, `` `...` ``, `[...]`) or unquoted SQL
 * identifier at `*cursor` into `sb`.
 * @param[in,out] cursor SQL cursor.
 * @param[out] sb Destination identifier buffer.
 * @return `OCAML_SERDE_OK`, `SQL_SYNTAX`, or `MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_read_ident(const char **cursor, struct serde_sbuf *sb) {
  const char *p;
  ocaml_serde_error_t rc = sql_skip_ws(cursor);
  (void)rc;
  p = *cursor;
  if (*p == '"' || *p == '`') {
    char q = *p++;
    for (;;) {
      if (*p == '\0') {
        return OCAML_SERDE_ERROR_SQL_SYNTAX;
      }
      if (*p == q) {
        if (p[1] == q) {
          rc = sbuf_append_ch(sb, q);
          (void)rc;
          p += 2u;
          continue;
        }
        p++;
        break;
      }
      rc = sbuf_append_ch(sb, *p++);
      (void)rc;
    }
  } else if (*p == '[') {
    p++;
    while (*p != '\0' && *p != ']') {
      rc = sbuf_append_ch(sb, *p++);
      (void)rc;
    }
    if (*p != ']') {
      return OCAML_SERDE_ERROR_SQL_SYNTAX;
    }
    p++;
  } else {
    for (;;) {
      int is_id = 0;
      rc = sql_is_ident_char(*p, &is_id);
      (void)rc;
      if (!is_id) {
        break;
      }
      rc = sbuf_append_ch(sb, *p++);
      (void)rc;
    }
  }
  if (sb->err != OCAML_SERDE_OK) {
    return sb->err;
  }
  if (sb->len == 0u) {
    return OCAML_SERDE_ERROR_SQL_SYNTAX;
  }
  *cursor = p;
  return OCAML_SERDE_OK;
}

/**
 * @brief Checks if `*cursor` starts with lowercase keyword `kw_lower` (ASCII
 * case-insensitive) followed by a non-identifier boundary, advancing `*cursor`
 * when matched.
 * @param[in,out] cursor SQL cursor.
 * @param[in] kw_lower Lowercase keyword string.
 * @param[out] out_matched Receives `1` if matched and consumed, `0` otherwise.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_consume_kw(const char **cursor, const char *kw_lower, int *out_matched) {
  const char *p;
  size_t klen = strlen(kw_lower);
  int eq = 0;
  ocaml_serde_error_t rc = sql_skip_ws(cursor);
  (void)rc;
  p = *cursor;
  rc = sql_ascii_nieq(p, kw_lower, klen, &eq);
  (void)rc;
  if (eq) {
    int is_id = 0;
    rc = sql_is_ident_char(p[klen], &is_id);
    (void)rc;
    if (!is_id) {
      *cursor = p + klen;
      *out_matched = 1;
      return OCAML_SERDE_OK;
    }
  }
  *out_matched = 0;
  return OCAML_SERDE_OK;
}

/**
 * @brief Parses a SQL `CREATE TABLE` DDL statement into a sealed dynamic
 * `ocaml_serde_type_meta_t` schema.
 * @param[in] ddl_sql SQL `CREATE TABLE ... (...)` statement text.
 * @param[out] out_table_name Receives heap-allocated unquoted table name.
 * @param[out] out_pk_col Receives heap-allocated PK column name (`""` if none).
 * @param[out] out_meta Receives newly allocated sealed `type_meta` handle.
 * @return `OCAML_SERDE_OK` on success, or `SQL_SYNTAX` / `MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_parse_create_table(
    const char *ddl_sql, char **out_table_name, char **out_pk_col,
    ocaml_serde_type_meta_t **out_meta) {
  const char *p;
  int matched = 0;
  struct serde_sbuf tbl_sb;
  struct serde_sbuf pk_sb;
  ocaml_serde_type_meta_t *meta = NULL;
  char *ffi_tbl = NULL;
  char *ffi_pk = NULL;
  ocaml_serde_error_t rc;

  if (ddl_sql == NULL || out_table_name == NULL || out_pk_col == NULL ||
      out_meta == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  *out_table_name = NULL;
  *out_pk_col = NULL;
  *out_meta = NULL;

  memset(&tbl_sb, 0, sizeof(tbl_sb));
  memset(&pk_sb, 0, sizeof(pk_sb));
  p = ddl_sql;

  rc = sql_consume_kw(&p, "create", &matched);
  (void)rc;
  if (!matched) {
    return OCAML_SERDE_ERROR_SQL_SYNTAX;
  }
  rc = sql_consume_kw(&p, "temporary", &matched);
  (void)rc;
  if (!matched) {
    rc = sql_consume_kw(&p, "temp", &matched);
    (void)rc;
  }
  rc = sql_consume_kw(&p, "table", &matched);
  (void)rc;
  if (!matched) {
    return OCAML_SERDE_ERROR_SQL_SYNTAX;
  }
  rc = sql_consume_kw(&p, "if", &matched);
  (void)rc;
  if (matched) {
    rc = sql_consume_kw(&p, "not", &matched);
    (void)rc;
    if (!matched) {
      return OCAML_SERDE_ERROR_SQL_SYNTAX;
    }
    rc = sql_consume_kw(&p, "exists", &matched);
    (void)rc;
    if (!matched) {
      return OCAML_SERDE_ERROR_SQL_SYNTAX;
    }
  }

  rc = sql_read_ident(&p, &tbl_sb);
  if (rc != OCAML_SERDE_OK) {
    goto parse_fail;
  }
  rc = sql_skip_ws(&p);
  (void)rc;
  /* Support schema-qualified `schema.table` */
  if (*p == '.') {
    ocaml_serde_error_t clrc = sbuf_cleanup(&tbl_sb);
    (void)clrc;
    p++;
    rc = sql_read_ident(&p, &tbl_sb);
    if (rc != OCAML_SERDE_OK) {
      goto parse_fail;
    }
    rc = sql_skip_ws(&p);
    (void)rc;
  }
  if (*p != '(') {
    rc = OCAML_SERDE_ERROR_SQL_SYNTAX;
    goto parse_fail;
  }
  p++;

  rc = ocaml_serde_type_meta_new(tbl_sb.data, 0u, 0, 0u, &meta);
  if (rc != OCAML_SERDE_OK) {
    goto parse_fail;
  }

  for (;;) {
    int depth = 0;
    const char *item_start;
    const char *item_end;
    rc = sql_skip_ws(&p);
    (void)rc;
    if (*p == ')') {
      p++;
      break;
    }
    if (*p == '\0') {
      rc = OCAML_SERDE_ERROR_SQL_SYNTAX;
      goto parse_fail;
    }
    item_start = p;
    while (*p != '\0') {
      if (*p == '\'' || *p == '"' || *p == '`') {
        char q = *p++;
        while (*p != '\0' && *p != q) {
          p++;
        }
        if (*p == q) {
          p++;
        }
        continue;
      }
      if (*p == '(') {
        depth++;
      } else if (*p == ')') {
        if (depth == 0) {
          break;
        }
        depth--;
      } else if (*p == ',' && depth == 0) {
        break;
      }
      p++;
    }
    item_end = p;
    if (*p == ',') {
      p++;
    } else if (*p != ')') {
      rc = OCAML_SERDE_ERROR_SQL_SYNTAX;
      goto parse_fail;
    }

    /* Parse single clause [item_start .. item_end) */
    {
      const char *cp = item_start;
      int is_tbl_constraint = 0;
      rc = sql_consume_kw(&cp, "constraint", &matched);
      (void)rc;
      if (matched) {
        struct serde_sbuf ign;
        memset(&ign, 0, sizeof(ign));
        rc = sql_read_ident(&cp, &ign);
        {
          ocaml_serde_error_t clrc = sbuf_cleanup(&ign);
          (void)clrc;
        }
        if (rc != OCAML_SERDE_OK) {
          goto parse_fail;
        }
      }
      rc = sql_consume_kw(&cp, "primary", &is_tbl_constraint);
      (void)rc;
      if (is_tbl_constraint) {
        rc = sql_consume_kw(&cp, "key", &matched);
        (void)rc;
        rc = sql_skip_ws(&cp);
        (void)rc;
        if (matched && *cp == '(') {
          cp++;
          if (pk_sb.len == 0u) {
            rc = sql_read_ident(&cp, &pk_sb);
            if (rc != OCAML_SERDE_OK) {
              goto parse_fail;
            }
          }
        }
        continue;
      }
      rc = sql_consume_kw(&cp, "foreign", &is_tbl_constraint);
      (void)rc;
      if (!is_tbl_constraint) {
        rc = sql_consume_kw(&cp, "unique", &is_tbl_constraint);
        (void)rc;
      }
      if (!is_tbl_constraint) {
        rc = sql_consume_kw(&cp, "check", &is_tbl_constraint);
        (void)rc;
      }
      if (is_tbl_constraint) {
        continue;
      }

      /* Column definition: <col_ident> <sql_type> [constraints...] */
      {
        struct serde_sbuf col_sb;
        struct serde_sbuf typ_sb;
        ocaml_serde_field_spec_pod_t spec;
        int kind = (int)OCAML_SERDE_FIELD_STRING;
        int elem_kind = 0;
        size_t explicit_sz = 0u;
        int is_not_null = 0;
        int is_col_pk = 0;
        int eq = 0;

        memset(&col_sb, 0, sizeof(col_sb));
        memset(&typ_sb, 0, sizeof(typ_sb));
        memset(&spec, 0, sizeof(spec));
        cp = item_start;
        rc = sql_read_ident(&cp, &col_sb);
        if (rc != OCAML_SERDE_OK) {
          ocaml_serde_error_t clrc = sbuf_cleanup(&col_sb);
          (void)clrc;
          goto parse_fail;
        }
        rc = sql_skip_ws(&cp);
        (void)rc;
        while (cp < item_end) {
          int is_id = 0;
          rc = sql_is_ident_char(*cp, &is_id);
          (void)rc;
          if (!is_id) {
            break;
          }
          rc = sbuf_append_ch(&typ_sb, *cp++);
          (void)rc;
        }
        if (typ_sb.err != OCAML_SERDE_OK) {
          ocaml_serde_error_t c1 = sbuf_cleanup(&col_sb);
          ocaml_serde_error_t c2 = sbuf_cleanup(&typ_sb);
          (void)c1;
          (void)c2;
          rc = OCAML_SERDE_ERROR_MEMORY;
          goto parse_fail;
        }
        /* Optional DOUBLE PRECISION second word */
        if (typ_sb.len == 6u) {
          rc = sql_ascii_nieq(typ_sb.data, "double", 6u, &eq);
          (void)rc;
          if (eq) {
            int m_prec = 0;
            rc = sql_consume_kw(&cp, "precision", &m_prec);
            (void)rc;
          }
        }
        rc = sql_skip_ws(&cp);
        (void)rc;
        if (cp < item_end && *cp == '(') {
          long vlen;
          char *endp = NULL;
          cp++;
          vlen = strtol(cp, &endp, 10);
          if (vlen > 0L) {
            spec.fs_has_max_len = 1;
            spec.fs_max_len = (int64_t)vlen;
          }
          while (*cp != ')') {
            cp++;
          }
          cp++;
        }
        rc = sql_skip_ws(&cp);
        (void)rc;
        /* Classify base type */
        if (typ_sb.len > 0u) {
          const char *tn = typ_sb.data;
          size_t tl = typ_sb.len;
          int e1 = 0;
          int e2 = 0;
          int e3 = 0;
          if (tl >= 3u) {
            rc = sql_ascii_nieq(tn, "int", 3u, &e1);
            (void)rc;
          }
          if (tl == 6u) {
            rc = sql_ascii_nieq(tn, "bigint", 6u, &e2);
            (void)rc;
            if (!e2) {
              rc = sql_ascii_nieq(tn, "serial", 6u, &e2);
              (void)rc;
            }
          }
          if (tl == 8u) {
            rc = sql_ascii_nieq(tn, "smallint", 8u, &e3);
            (void)rc;
          }
          if (e1 || e2 || e3) {
            kind = (int)OCAML_SERDE_FIELD_INTEGER;
            explicit_sz = e2 ? 8u : 4u;
            spec.fs_has_max_len = 0;
            spec.fs_max_len = 0;
          } else {
            e1 = 0;
            e2 = 0;
            if (tl >= 4u) {
              rc = sql_ascii_nieq(tn, "real", 4u, &e1);
              (void)rc;
              if (!e1) {
                rc = sql_ascii_nieq(tn, "doub", 4u, &e1);
                (void)rc;
              }
              if (!e1) {
                rc = sql_ascii_nieq(tn, "floa", 4u, &e1);
                (void)rc;
              }
              if (!e1) {
                rc = sql_ascii_nieq(tn, "deci", 4u, &e1);
                (void)rc;
              }
              if (!e1) {
                rc = sql_ascii_nieq(tn, "nume", 4u, &e1);
                (void)rc;
              }
            }
            if (tl >= 4u) {
              rc = sql_ascii_nieq(tn, "bool", 4u, &e2);
              (void)rc;
            }
            if (e1) {
              kind = (int)OCAML_SERDE_FIELD_NUMBER;
              spec.fs_has_max_len = 0;
              spec.fs_max_len = 0;
            } else if (e2) {
              kind = (int)OCAML_SERDE_FIELD_BOOLEAN;
            } else if (tl >= 4u) {
              int ej = 0;
              rc = sql_ascii_nieq(tn, "json", 4u, &ej);
              (void)rc;
              if (ej) {
                kind = (int)OCAML_SERDE_FIELD_OBJECT;
              }
            }
          }
        }
        /* Detect PostgreSQL `[]` array suffix */
        if (cp + 1 < item_end && cp[0] == '[' && cp[1] == ']') {
          elem_kind = kind;
          kind = (int)OCAML_SERDE_FIELD_ARRAY;
          cp += 2u;
        }
        /* Scan remaining column constraints */
        while (cp < item_end) {
          int m_not = 0;
          int m_pk = 0;
          rc = sql_consume_kw(&cp, "not", &m_not);
          (void)rc;
          if (m_not) {
            int m_null = 0;
            rc = sql_consume_kw(&cp, "null", &m_null);
            (void)rc;
            if (m_null) {
              is_not_null = 1;
              continue;
            }
          }
          rc = sql_consume_kw(&cp, "primary", &m_pk);
          (void)rc;
          if (m_pk) {
            int m_key = 0;
            rc = sql_consume_kw(&cp, "key", &m_key);
            (void)rc;
            if (m_key) {
              is_col_pk = 1;
              is_not_null = 1;
              if (pk_sb.len == 0u) {
                rc = sbuf_append_str(&pk_sb, col_sb.data);
                if (rc != OCAML_SERDE_OK) {
                  ocaml_serde_error_t c1 = sbuf_cleanup(&col_sb);
                  ocaml_serde_error_t c2 = sbuf_cleanup(&typ_sb);
                  (void)c1;
                  (void)c2;
                  goto parse_fail;
                }
              }
              continue;
            }
          }
          cp++;
        }
        spec.fs_required = (is_not_null || is_col_pk) ? 1 : 0;
        spec.fs_nullable = spec.fs_required ? 0 : 1;
        rc = ocaml_serde_type_meta_add_field(meta, col_sb.data, col_sb.data, "",
                                             "", "", kind, elem_kind, 0u,
                                             explicit_sz, 0u, &spec);
        {
          ocaml_serde_error_t c1 = sbuf_cleanup(&col_sb);
          ocaml_serde_error_t c2 = sbuf_cleanup(&typ_sb);
          (void)c1;
          (void)c2;
        }
        if (rc != OCAML_SERDE_OK) {
          goto parse_fail;
        }
      }
    }
  }

  if (meta->core->n_entries == 0u) {
    rc = OCAML_SERDE_ERROR_SQL_SYNTAX;
    goto parse_fail;
  }
  rc = ocaml_serde_type_meta_seal(meta, 0);
  if (rc != OCAML_SERDE_OK) {
    goto parse_fail;
  }
  rc = sbuf_finish_ffi(&tbl_sb, &ffi_tbl);
  if (rc != OCAML_SERDE_OK) {
    goto parse_fail;
  }
  rc = sbuf_finish_ffi(&pk_sb, &ffi_pk);
  if (rc != OCAML_SERDE_OK) {
    ocaml_serde_error_t frc = ocaml_serde_free_cstring(ffi_tbl);
    (void)frc;
    goto parse_fail;
  }
  *out_table_name = ffi_tbl;
  *out_pk_col = ffi_pk;
  *out_meta = meta;
  return OCAML_SERDE_OK;

parse_fail: {
  ocaml_serde_error_t c1 = sbuf_cleanup(&tbl_sb);
  ocaml_serde_error_t c2 = sbuf_cleanup(&pk_sb);
  ocaml_serde_error_t c3 = ocaml_serde_type_meta_close(meta);
  (void)c1;
  (void)c2;
  (void)c3;
  return rc;
}
}

/**
 * @brief Allocates a tabular `rows x cols` SQL cell buffer.
 * @param[in] n_rows Initial row count (`>= 0`).
 * @param[in] n_cols Column count (`>= 1`).
 * @param[out] out_buf Receives newly allocated SQL buffer handle.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT` / `MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_buf_new(
    size_t n_rows, size_t n_cols, ocaml_serde_sql_buf_t **out_buf) {
  void *raw_buf = NULL;
  void *raw_cols = NULL;
  void *raw_cells = NULL;
  ocaml_serde_sql_buf_t *b;
  ocaml_serde_error_t rc;
  if (n_cols == 0u || out_buf == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_calloc(sizeof(struct ocaml_serde_sql_buf), &raw_buf);
  if (rc != OCAML_SERDE_OK) {
    *out_buf = NULL;
    return rc;
  }
  rc = ocaml_serde_calloc(n_cols * sizeof(char *), &raw_cols);
  if (rc != OCAML_SERDE_OK) {
    ocaml_serde_error_t frc = ocaml_serde_free(raw_buf);
    (void)frc;
    *out_buf = NULL;
    return rc;
  }
  if (n_rows > 0u) {
    rc = ocaml_serde_calloc(
        n_rows * n_cols * sizeof(struct ocaml_serde_sql_cell), &raw_cells);
    if (rc != OCAML_SERDE_OK) {
      ocaml_serde_error_t f1 = ocaml_serde_free(raw_cols);
      ocaml_serde_error_t f2 = ocaml_serde_free(raw_buf);
      (void)f1;
      (void)f2;
      *out_buf = NULL;
      return rc;
    }
  }
  b = (ocaml_serde_sql_buf_t *)raw_buf;
  b->n_rows = n_rows;
  b->n_cols = n_cols;
  b->col_names = (char **)raw_cols;
  b->cells = (struct ocaml_serde_sql_cell *)raw_cells;
  *out_buf = b;
  return OCAML_SERDE_OK;
}

/**
 * @brief Releases an `ocaml_serde_sql_buf_t` handle and all owned cell bytes.
 * @param[in] buf SQL cell buffer handle (safe if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_buf_close(ocaml_serde_sql_buf_t *buf) {
  size_t i;
  size_t total;
  ocaml_serde_error_t frc;
  if (buf == NULL) {
    return OCAML_SERDE_OK;
  }
  for (i = 0u; i < buf->n_cols; i++) {
    frc = ocaml_serde_free(buf->col_names[i]);
    (void)frc;
  }
  frc = ocaml_serde_free(buf->col_names);
  (void)frc;
  total = buf->n_rows * buf->n_cols;
  for (i = 0u; i < total; i++) {
    frc = ocaml_serde_free(buf->cells[i].bytes);
    (void)frc;
  }
  frc = ocaml_serde_free(buf->cells);
  (void)frc;
  return ocaml_serde_free(buf);
}

/**
 * @brief Queries `(n_rows, n_cols)` dimensions of `buf`.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[out] out_rows Receives row count.
 * @param[out] out_cols Receives column count.
 * @return `OCAML_SERDE_OK` on success, or `CLOSED_HANDLE`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_buf_dims(
    const ocaml_serde_sql_buf_t *buf, size_t *out_rows, size_t *out_cols) {
  if (out_rows == NULL || out_cols == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (buf == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  *out_rows = buf->n_rows;
  *out_cols = buf->n_cols;
  return OCAML_SERDE_OK;
}

/**
 * @brief Sets the column identifier for column `col` (`0 <= col < n_cols`).
 * @param[in] buf Live SQL cell buffer handle.
 * @param[in] col Zero-based column index.
 * @param[in] col_name Non-empty column identifier.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` / `MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_buf_set_col_name(
    ocaml_serde_sql_buf_t *buf, size_t col, const char *col_name) {
  char *dup = NULL;
  ocaml_serde_error_t rc;
  if (col_name == NULL || col_name[0] == '\0') {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (buf == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (col >= buf->n_cols) {
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  rc = ocaml_serde_strdup_tracked(col_name, &dup);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  rc = ocaml_serde_free(buf->col_names[col]);
  (void)rc;
  buf->col_names[col] = dup;
  return OCAML_SERDE_OK;
}

/**
 * @brief Queries the column identifier for column `col`.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[in] col Zero-based column index.
 * @param[out] out_name Receives heap-allocated column name string.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_buf_get_col_name(
    const ocaml_serde_sql_buf_t *buf, size_t col, char **out_name) {
  const char *nm;
  if (out_name == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (buf == NULL) {
    *out_name = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (col >= buf->n_cols) {
    *out_name = NULL;
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  nm = buf->col_names[col] != NULL ? buf->col_names[col] : "";
  return ocaml_serde_alloc_ffi_str_len(nm, strlen(nm), out_name);
}

/**
 * @brief Clears and zeroes cell `(row, col)` inside `buf` after bounds checks.
 * @param[in,out] buf Live SQL cell buffer handle.
 * @param[in] row Row index.
 * @param[in] col Column index.
 * @param[out] out_cell Receives pointer to cleared cell slot.
 * @return `OCAML_SERDE_OK`, `CLOSED_HANDLE`, or `OUT_OF_BOUNDS`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_prepare_cell(ocaml_serde_sql_buf_t *buf, size_t row, size_t col,
                 struct ocaml_serde_sql_cell **out_cell) {
  struct ocaml_serde_sql_cell *c;
  ocaml_serde_error_t frc;
  if (buf == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (row >= buf->n_rows || col >= buf->n_cols) {
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  c = &buf->cells[row * buf->n_cols + col];
  frc = ocaml_serde_free(c->bytes);
  (void)frc;
  memset(c, 0, sizeof(*c));
  *out_cell = c;
  return OCAML_SERDE_OK;
}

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
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_buf_set_scalar(
    ocaml_serde_sql_buf_t *buf, size_t row, size_t col, int cell_kind,
    int64_t i64_bits, double f64_val) {
  struct ocaml_serde_sql_cell *c = NULL;
  ocaml_serde_error_t rc;
  if (cell_kind != (int)OCAML_SERDE_CELL_NULL &&
      cell_kind != (int)OCAML_SERDE_CELL_BOOL &&
      cell_kind != (int)OCAML_SERDE_CELL_I32 &&
      cell_kind != (int)OCAML_SERDE_CELL_I64 &&
      cell_kind != (int)OCAML_SERDE_CELL_U64 &&
      cell_kind != (int)OCAML_SERDE_CELL_F64) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (cell_kind == (int)OCAML_SERDE_CELL_I32 &&
      (i64_bits < -(int64_t)2147483647 - 1 || i64_bits > (int64_t)2147483647)) {
    return OCAML_SERDE_ERROR_NUMERIC_OVERFLOW;
  }
  if (cell_kind == (int)OCAML_SERDE_CELL_F64) {
    double diff = f64_val - f64_val;
    if (!(f64_val == f64_val && diff == 0.0)) {
      return OCAML_SERDE_ERROR_NUMERIC_OVERFLOW;
    }
  }
  rc = sql_prepare_cell(buf, row, col, &c);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  c->kind = cell_kind;
  c->i64_val =
      (cell_kind == (int)OCAML_SERDE_CELL_BOOL) ? (i64_bits ? 1 : 0) : i64_bits;
  c->f64_val = f64_val;
  return OCAML_SERDE_OK;
}

/**
 * @brief Stores a signed 128-bit integer cell at `(row, col)`.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[in] row Zero-based row index.
 * @param[in] col Zero-based column index.
 * @param[in] val Signed 128-bit POD value.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_buf_set_i128(ocaml_serde_sql_buf_t *buf, size_t row, size_t col,
                             const ocaml_serde_i128_pod_t *val) {
  struct ocaml_serde_sql_cell *c = NULL;
  ocaml_serde_error_t rc;
  if (val == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = sql_prepare_cell(buf, row, col, &c);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  c->kind = (int)OCAML_SERDE_CELL_I128;
  c->i128_val = *val;
  return OCAML_SERDE_OK;
}

/**
 * @brief Stores a 38-digit fixed-point decimal cell at `(row, col)`.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[in] row Zero-based row index.
 * @param[in] col Zero-based column index.
 * @param[in] dec Decimal POD value (`dec_scale` in `0..38`, `dec_is_nan == 0`).
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` / `NUMERIC_OVERFLOW`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_buf_set_decimal(
    ocaml_serde_sql_buf_t *buf, size_t row, size_t col,
    const ocaml_serde_decimal_pod_t *dec) {
  struct ocaml_serde_sql_cell *c = NULL;
  size_t i;
  ocaml_serde_error_t rc;
  if (dec == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (dec->dec_is_nan != 0 || dec->dec_scale < 0 || dec->dec_scale > 38) {
    return OCAML_SERDE_ERROR_NUMERIC_OVERFLOW;
  }
  for (i = 0u; i < 4u; i++) {
    if (dec->dec_limbs[i] >= 1000000000u) {
      return OCAML_SERDE_ERROR_NUMERIC_OVERFLOW;
    }
  }
  rc = sql_prepare_cell(buf, row, col, &c);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  c->kind = (int)OCAML_SERDE_CELL_DECIMAL;
  c->dec_val = *dec;
  return OCAML_SERDE_OK;
}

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
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_buf_set_bytes(
    ocaml_serde_sql_buf_t *buf, size_t row, size_t col, int cell_kind,
    const uint8_t *data, size_t len) {
  struct ocaml_serde_sql_cell *c = NULL;
  void *copy = NULL;
  ocaml_serde_error_t rc;
  if ((data == NULL && len > 0u) ||
      (cell_kind != (int)OCAML_SERDE_CELL_TEXT &&
       cell_kind != (int)OCAML_SERDE_CELL_BLOB &&
       cell_kind != (int)OCAML_SERDE_CELL_SCALAR_ARRAY &&
       cell_kind != (int)OCAML_SERDE_CELL_JSON)) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (buf == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (row >= buf->n_rows || col >= buf->n_cols) {
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  rc = ocaml_serde_calloc(len + 1u, &copy);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (len > 0u) {
    memcpy(copy, data, len);
  }
  rc = sql_prepare_cell(buf, row, col, &c);
  (void)rc;
  c->kind = cell_kind;
  c->bytes = (uint8_t *)copy;
  c->len = len;
  return OCAML_SERDE_OK;
}

/**
 * @brief Inspects a cell at `(row, col)` in `buf`.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[in] row Zero-based row index.
 * @param[in] col Zero-based column index.
 * @param[out] out_kind Receives `OCAML_SERDE_CELL_*` tag.
 * @param[out] out_i64 Receives integer/bool/u64 bits.
 * @param[out] out_f64 Receives float64 payload.
 * @param[out] out_i128 Receives signed 128-bit POD.
 * @param[out] out_dec Receives 38-digit decimal POD.
 * @param[out] out_bytes Receives newly allocated byte payload.
 * @param[out] out_len Receives byte payload length.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` / `MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_buf_get_cell(
    const ocaml_serde_sql_buf_t *buf, size_t row, size_t col, int *out_kind,
    int64_t *out_i64, double *out_f64, ocaml_serde_i128_pod_t *out_i128,
    ocaml_serde_decimal_pod_t *out_dec, uint8_t **out_bytes, size_t *out_len) {
  const struct ocaml_serde_sql_cell *c;
  if (out_kind == NULL || out_i64 == NULL || out_f64 == NULL ||
      out_i128 == NULL || out_dec == NULL || out_bytes == NULL ||
      out_len == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (buf == NULL) {
    *out_bytes = NULL;
    *out_len = 0u;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (row >= buf->n_rows || col >= buf->n_cols) {
    *out_bytes = NULL;
    *out_len = 0u;
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  c = &buf->cells[row * buf->n_cols + col];
  *out_kind = c->kind;
  *out_i64 = c->i64_val;
  *out_f64 = c->f64_val;
  *out_i128 = c->i128_val;
  *out_dec = c->dec_val;
  return ocaml_serde_alloc_ffi_bytes(c->bytes, c->len, out_bytes, out_len);
}

/**
 * @brief Writes a zero-padded 9-digit base-10^9 limb into `out9[0..8]`.
 * @param[in] limb Limb value (`< 10^9`).
 * @param[out] out9 Destination 9-byte slice.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t sql_fmt_limb9(uint32_t limb,
                                                                char *out9) {
  int k;
  uint32_t v = limb;
  for (k = 8; k >= 0; k--) {
    out9[k] = (char)('0' + (char)(v % 10u));
    v /= 10u;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Formats a 38-digit base-10^9 `ocaml_serde_decimal_pod_t` into a stack
 * ASCII buffer (`cap >= 64`).
 * @param[in] dec Decimal POD value.
 * @param[out] out_buf Stack character buffer of at least 64 bytes.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_format_decimal(const ocaml_serde_decimal_pod_t *dec, char *out_buf) {
  char digits[40];
  size_t first_nz = 0u;
  size_t total_d = 36u;
  size_t pos = 0u;
  size_t scale = (dec->dec_scale > 0 && dec->dec_scale <= 36)
                     ? (size_t)dec->dec_scale
                     : 0u;
  int all_zero;
  ocaml_serde_error_t lrc;
  lrc = sql_fmt_limb9(dec->dec_limbs[3], digits);
  (void)lrc;
  lrc = sql_fmt_limb9(dec->dec_limbs[2], digits + 9);
  (void)lrc;
  lrc = sql_fmt_limb9(dec->dec_limbs[1], digits + 18);
  (void)lrc;
  lrc = sql_fmt_limb9(dec->dec_limbs[0], digits + 27);
  (void)lrc;
  digits[36] = '\0';
  while (first_nz < total_d && digits[first_nz] == '0') {
    first_nz++;
  }
  all_zero = (first_nz == total_d) ? 1 : 0;
  if (dec->dec_sign != 0 && !all_zero) {
    out_buf[pos++] = '-';
  }
  if (scale == 0u) {
    if (all_zero) {
      out_buf[pos++] = '0';
    } else {
      memcpy(out_buf + pos, digits + first_nz, total_d - first_nz);
      pos += total_d - first_nz;
    }
  } else {
    size_t int_end = total_d - scale;
    if (first_nz >= int_end) {
      out_buf[pos++] = '0';
    } else {
      memcpy(out_buf + pos, digits + first_nz, int_end - first_nz);
      pos += int_end - first_nz;
    }
    out_buf[pos++] = '.';
    memcpy(out_buf + pos, digits + int_end, scale);
    pos += scale;
  }
  out_buf[pos] = '\0';
  return OCAML_SERDE_OK;
}

/**
 * @brief Formats a signed 128-bit POD into a decimal ASCII string (`cap >=
 * 48`).
 * @param[in] v Signed 128-bit POD value.
 * @param[out] out_buf Stack character buffer of at least 48 bytes.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_format_i128(const ocaml_serde_i128_pod_t *v, char *out_buf) {
  uint64_t lo = v->i128_low;
  uint64_t hi;
  int neg = (v->i128_high < 0) ? 1 : 0;
  char rev[44];
  size_t rlen = 0u;
  size_t pos = 0u;
  if (neg) {
    uint64_t uhi = (uint64_t)v->i128_high;
    lo = ~lo + 1u;
    hi = ~uhi + (lo == 0u ? 1u : 0u);
  } else {
    hi = (uint64_t)v->i128_high;
  }
  if (lo == 0u && hi == 0u) {
    out_buf[0] = '0';
    out_buf[1] = '\0';
    return OCAML_SERDE_OK;
  }
  while (hi != 0u || lo != 0u) {
    uint32_t w[4];
    uint64_t rem = 0u;
    int k;
    w[3] = (uint32_t)(hi >> 32);
    w[2] = (uint32_t)(hi & (uint64_t)0xFFFFFFFFu);
    w[1] = (uint32_t)(lo >> 32);
    w[0] = (uint32_t)(lo & (uint64_t)0xFFFFFFFFu);
    for (k = 3; k >= 0; k--) {
      uint64_t cur = (rem << 32) | (uint64_t)w[k];
      w[k] = (uint32_t)(cur / 10u);
      rem = cur % 10u;
    }
    hi = ((uint64_t)w[3] << 32) | (uint64_t)w[2];
    lo = ((uint64_t)w[1] << 32) | (uint64_t)w[0];
    rev[rlen++] = (char)('0' + (char)rem);
  }
  if (neg) {
    out_buf[pos++] = '-';
  }
  while (rlen > 0u) {
    out_buf[pos++] = rev[--rlen];
  }
  out_buf[pos] = '\0';
  return OCAML_SERDE_OK;
}

/**
 * @brief Formats cell `(row, col)` as a dialect-safe SQL literal.
 * @param[in] dialect `OCAML_SERDE_SQL_*` dialect tag.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[in] row Zero-based row index.
 * @param[in] col Zero-based column index.
 * @param[out] out_sql_lit Receives heap-allocated SQL literal string.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_sql_cell_to_literal(int dialect, const ocaml_serde_sql_buf_t *buf,
                                size_t row, size_t col, char **out_sql_lit) {
  const struct ocaml_serde_sql_cell *c;
  struct serde_sbuf sb;
  char tmp[64];
  ocaml_serde_error_t rc;
  if (out_sql_lit == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = sql_check_dialect(dialect);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (buf == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (row >= buf->n_rows || col >= buf->n_cols) {
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  c = &buf->cells[row * buf->n_cols + col];
  memset(&sb, 0, sizeof(sb));

  switch (c->kind) {
  case OCAML_SERDE_CELL_NULL:
    rc = sbuf_append_str(&sb, "NULL");
    (void)rc;
    break;
  case OCAML_SERDE_CELL_BOOL:
    if (dialect == (int)OCAML_SERDE_SQL_SQLITE ||
        dialect == (int)OCAML_SERDE_SQL_ODBC) {
      rc = sbuf_append_str(&sb, c->i64_val ? "1" : "0");
    } else {
      rc = sbuf_append_str(&sb, c->i64_val ? "TRUE" : "FALSE");
    }
    (void)rc;
    break;
  case OCAML_SERDE_CELL_I32:
  case OCAML_SERDE_CELL_I64: {
    ocaml_serde_i128_pod_t w;
    w.i128_low = (uint64_t)c->i64_val;
    w.i128_high = c->i64_val < 0 ? -1 : 0;
    rc = sql_format_i128(&w, tmp);
    (void)rc;
    rc = sbuf_append_str(&sb, tmp);
    (void)rc;
    break;
  }
  case OCAML_SERDE_CELL_U64: {
    ocaml_serde_i128_pod_t w;
    w.i128_low = (uint64_t)c->i64_val;
    w.i128_high = 0;
    rc = sql_format_i128(&w, tmp);
    (void)rc;
    rc = sbuf_append_str(&sb, tmp);
    (void)rc;
    break;
  }
  case OCAML_SERDE_CELL_I128:
    rc = sql_format_i128(&c->i128_val, tmp);
    (void)rc;
    rc = sbuf_append_str(&sb, tmp);
    (void)rc;
    break;
  case OCAML_SERDE_CELL_F64: {
    JSON_Value *fjv = NULL;
    char *fser = NULL;
    ocaml_serde_error_t irc = ocaml_serde_alloc_init();
    (void)irc;
    if (cdd_json_value_init_number(c->f64_val, &fjv) != CDD_C_SUCCESS ||
        cdd_json_serialize_to_string(fjv, &fser) != CDD_C_SUCCESS) {
      cdd_c_error_t f1 = cdd_json_value_free(fjv);
      (void)f1;
      sb.err = OCAML_SERDE_ERROR_MEMORY;
    } else {
      ocaml_serde_error_t f2;
      cdd_c_error_t f3;
      rc = sbuf_append_str(&sb, fser);
      (void)rc;
      f2 = ocaml_serde_free(fser);
      f3 = cdd_json_value_free(fjv);
      (void)f2;
      (void)f3;
    }
    break;
  }
  case OCAML_SERDE_CELL_DECIMAL:
    rc = sql_format_decimal(&c->dec_val, tmp);
    (void)rc;
    rc = sbuf_append_str(&sb, tmp);
    (void)rc;
    break;
  case OCAML_SERDE_CELL_BLOB: {
    static const char k_hex[] = "0123456789ABCDEF";
    size_t i;
    rc = sbuf_append_str(&sb, dialect == (int)OCAML_SERDE_SQL_POSTGRES ? "'\\x"
                                                                       : "X'");
    (void)rc;
    for (i = 0u; i < c->len; i++) {
      char pair[2];
      pair[0] = k_hex[(c->bytes[i] >> 4) & 0x0Fu];
      pair[1] = k_hex[c->bytes[i] & 0x0Fu];
      rc = sbuf_append_len(&sb, pair, 2u);
      (void)rc;
    }
    rc = sbuf_append_ch(&sb, '\'');
    (void)rc;
    break;
  }
  default: /* TEXT, SCALAR_ARRAY, JSON */
    rc = sql_append_single_quoted_str(&sb, (const char *)c->bytes, c->len);
    (void)rc;
    break;
  }
  return sbuf_finish_ffi(&sb, out_sql_lit);
}

/**
 * @brief Converts a hexadecimal ASCII digit into `0..15` (`-1` if invalid).
 * @param[in] ch ASCII character.
 * @param[out] out_nib Receives `0..15` or `-1`.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t sql_hex_nibble(char ch,
                                                                 int *out_nib) {
  if (ch >= '0' && ch <= '9') {
    *out_nib = (int)(ch - '0');
  } else if (ch >= 'a' && ch <= 'f') {
    *out_nib = 10 + (int)(ch - 'a');
  } else if (ch >= 'A' && ch <= 'F') {
    *out_nib = 10 + (int)(ch - 'A');
  } else {
    *out_nib = -1;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Parses an exact fixed-point decimal string (`-?digits.digits`) into a
 * base-10^9 `ocaml_serde_decimal_pod_t`.
 * @param[in] s Trimmed numeric token containing `.` (no exponent).
 * @param[in] len Byte length of `s`.
 * @param[out] out_dec Receives parsed 38-digit decimal POD.
 * @return `OCAML_SERDE_OK` or `SQL_SYNTAX` / `NUMERIC_OVERFLOW`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_parse_decimal_str(const char *s, size_t len,
                      ocaml_serde_decimal_pod_t *out_dec) {
  size_t i = 0u;
  int sign = 0;
  int seen_dot = 0;
  int has_digit = 0;
  size_t scale = 0u;
  size_t sig_digits = 0u;
  uint32_t limbs[4];
  memset(out_dec, 0, sizeof(*out_dec));
  memset(limbs, 0, sizeof(limbs));
  if (s[i] == '-' || s[i] == '+') {
    sign = (s[i] == '-') ? 1 : 0;
    i++;
  }
  for (; i < len; i++) {
    char ch = s[i];
    if (ch == '.') {
      if (seen_dot) {
        return OCAML_SERDE_ERROR_SQL_SYNTAX;
      }
      seen_dot = 1;
      continue;
    }
    if (ch < '0' || ch > '9') {
      return OCAML_SERDE_ERROR_SQL_SYNTAX;
    }
    has_digit = 1;
    if (seen_dot) {
      scale++;
    }
    if (sig_digits > 0u || ch != '0' || seen_dot) {
      uint64_t carry = (uint64_t)(ch - '0');
      size_t k;
      if (sig_digits >= 36u) {
        return OCAML_SERDE_ERROR_NUMERIC_OVERFLOW;
      }
      if (sig_digits > 0u || ch != '0') {
        sig_digits++;
      }
      for (k = 0u; k < 4u; k++) {
        uint64_t prod = (uint64_t)limbs[k] * 10u + carry;
        limbs[k] = (uint32_t)(prod % 1000000000u);
        carry = prod / 1000000000u;
      }
    }
  }
  if (!has_digit) {
    return OCAML_SERDE_ERROR_SQL_SYNTAX;
  }
  if (scale > 36u) {
    return OCAML_SERDE_ERROR_NUMERIC_OVERFLOW;
  }
  memcpy(out_dec->dec_limbs, limbs, sizeof(limbs));
  out_dec->dec_scale = (int32_t)scale;
  out_dec->dec_sign = sign;
  out_dec->dec_is_nan = 0;
  return OCAML_SERDE_OK;
}

/**
 * @brief Parses a SQL literal token into cell `(row, col)` of `buf`.
 * @param[in] dialect `OCAML_SERDE_SQL_*` dialect tag.
 * @param[in] sql_lit SQL literal expression string.
 * @param[in] buf Target SQL cell buffer handle.
 * @param[in] row Destination row index.
 * @param[in] col Destination column index.
 * @return `OCAML_SERDE_OK` on success, or `SQL_SYNTAX` / `OUT_OF_BOUNDS`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_cell_of_literal(
    int dialect, const char *sql_lit, ocaml_serde_sql_buf_t *buf, size_t row,
    size_t col) {
  const char *p;
  size_t len;
  int eq = 0;
  ocaml_serde_error_t rc;
  if (sql_lit == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = sql_check_dialect(dialect);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  if (buf == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (row >= buf->n_rows || col >= buf->n_cols) {
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  p = sql_lit;
  rc = sql_skip_ascii_ws(&p);
  (void)rc;
  len = strlen(p);
  if (len == 0u) {
    return OCAML_SERDE_ERROR_SQL_SYNTAX;
  }
  while (strchr(" \t\r\n", p[len - 1u]) != NULL) {
    len--;
  }

  /* NULL */
  if (len == 4u) {
    rc = sql_ascii_nieq(p, "null", 4u, &eq);
    (void)rc;
    if (eq) {
      return ocaml_serde_sql_buf_set_scalar(buf, row, col,
                                            (int)OCAML_SERDE_CELL_NULL, 0, 0.0);
    }
    rc = sql_ascii_nieq(p, "true", 4u, &eq);
    (void)rc;
    if (eq) {
      return ocaml_serde_sql_buf_set_scalar(buf, row, col,
                                            (int)OCAML_SERDE_CELL_BOOL, 1, 0.0);
    }
  }
  if (len == 5u) {
    rc = sql_ascii_nieq(p, "false", 5u, &eq);
    (void)rc;
    if (eq) {
      return ocaml_serde_sql_buf_set_scalar(buf, row, col,
                                            (int)OCAML_SERDE_CELL_BOOL, 0, 0.0);
    }
  }

  /* Hex BLOB: X'...' or '\x...' or E'\x...' */
  if (((p[0] == 'X' || p[0] == 'x') && len >= 3u && p[1] == '\'' &&
       p[len - 1u] == '\'') ||
      (len >= 4u && p[0] == '\'' && p[1] == '\\' &&
       (p[2] == 'x' || p[2] == 'X') && p[len - 1u] == '\'') ||
      (len >= 5u && (p[0] == 'E' || p[0] == 'e') && p[1] == '\'' &&
       p[2] == '\\' && (p[3] == 'x' || p[3] == 'X') && p[len - 1u] == '\'')) {
    size_t hstart =
        (p[0] == '\'') ? 3u : ((p[0] == 'X' || p[0] == 'x') ? 2u : 4u);
    size_t hlen = (len - 1u) - hstart;
    size_t nb = hlen / 2u;
    void *raw_b = NULL;
    uint8_t *bytes;
    size_t i;
    if ((hlen & 1u) != 0u) {
      return OCAML_SERDE_ERROR_SQL_SYNTAX;
    }
    rc = ocaml_serde_calloc(nb + 1u, &raw_b);
    if (rc != OCAML_SERDE_OK) {
      return rc;
    }
    bytes = (uint8_t *)raw_b;
    for (i = 0u; i < nb; i++) {
      int hi = -1;
      int lo = -1;
      rc = sql_hex_nibble(p[hstart + i * 2u], &hi);
      (void)rc;
      rc = sql_hex_nibble(p[hstart + i * 2u + 1u], &lo);
      (void)rc;
      if (hi < 0 || lo < 0) {
        ocaml_serde_error_t frc = ocaml_serde_free(raw_b);
        (void)frc;
        return OCAML_SERDE_ERROR_SQL_SYNTAX;
      }
      bytes[i] = (uint8_t)((hi << 4) | lo);
    }
    rc = ocaml_serde_sql_buf_set_bytes(buf, row, col,
                                       (int)OCAML_SERDE_CELL_BLOB, bytes, nb);
    {
      ocaml_serde_error_t frc = ocaml_serde_free(raw_b);
      (void)frc;
    }
    return rc;
  }

  /* Single-quoted string literal '...' */
  if (p[0] == '\'' && len >= 2u && p[len - 1u] == '\'') {
    struct serde_sbuf sb;
    size_t i = 1u;
    memset(&sb, 0, sizeof(sb));
    while (i < len - 1u) {
      if (p[i] == '\'') {
        if (i + 1u >= len - 1u || p[i + 1u] != '\'') {
          ocaml_serde_error_t clrc = sbuf_cleanup(&sb);
          (void)clrc;
          return OCAML_SERDE_ERROR_SQL_SYNTAX;
        }
        rc = sbuf_append_ch(&sb, '\'');
        (void)rc;
        i += 2u;
      } else {
        rc = sbuf_append_ch(&sb, p[i++]);
        (void)rc;
      }
    }
    if (sb.err != OCAML_SERDE_OK) {
      ocaml_serde_error_t clrc = sbuf_cleanup(&sb);
      (void)clrc;
      return OCAML_SERDE_ERROR_MEMORY;
    }
    rc = ocaml_serde_sql_buf_set_bytes(
        buf, row, col, (int)OCAML_SERDE_CELL_TEXT,
        (const uint8_t *)(sb.data != NULL ? sb.data : ""), sb.len);
    {
      ocaml_serde_error_t clrc = sbuf_cleanup(&sb);
      (void)clrc;
    }
    return rc;
  }

  /* Numeric literal: integer, scientific float, or exact fixed-point decimal */
  {
    size_t i;
    int has_dot = 0;
    int has_exp = 0;
    char *num_copy = NULL;
    for (i = 0u; i < len; i++) {
      if (p[i] == '.') {
        has_dot = 1;
      } else if (p[i] == 'e' || p[i] == 'E') {
        has_exp = 1;
      }
    }
    if (has_dot && !has_exp) {
      ocaml_serde_decimal_pod_t dec;
      rc = sql_parse_decimal_str(p, len, &dec);
      if (rc != OCAML_SERDE_OK) {
        return rc;
      }
      return ocaml_serde_sql_buf_set_decimal(buf, row, col, &dec);
    }
    rc = ocaml_serde_strdup_tracked_len(p, len, &num_copy);
    if (rc != OCAML_SERDE_OK) {
      return rc;
    }
    if (has_exp) {
      char *endp = NULL;
      double dv = strtod(num_copy, &endp);
      int ok_end = (endp != num_copy && *endp == '\0') ? 1 : 0;
      ocaml_serde_error_t frc = ocaml_serde_free(num_copy);
      (void)frc;
      if (!ok_end) {
        return OCAML_SERDE_ERROR_SQL_SYNTAX;
      }
      return ocaml_serde_sql_buf_set_scalar(buf, row, col,
                                            (int)OCAML_SERDE_CELL_F64, 0, dv);
    }
    {
      JSON_Value *jv = NULL;
      cdd_c_error_t prc;
      ocaml_serde_error_t frc;
      rc = ocaml_serde_alloc_init();
      (void)rc;
      prc = cdd_json_parse_string(num_copy, &jv);
      frc = ocaml_serde_free(num_copy);
      (void)frc;
      if (prc != CDD_C_SUCCESS || jv->type != JSONNumber) {
        if (jv != NULL) {
          cdd_c_error_t jfrc = cdd_json_value_free(jv);
          (void)jfrc;
        }
        return prc == CDD_C_ERROR_MEMORY ? OCAML_SERDE_ERROR_MEMORY
                                         : OCAML_SERDE_ERROR_SQL_SYNTAX;
      }
      if (jv->num_kind == 1) {
        int64_t iv = jv->int64_val;
        cdd_c_error_t jfrc = cdd_json_value_free(jv);
        (void)jfrc;
        return ocaml_serde_sql_buf_set_scalar(
            buf, row, col, (int)OCAML_SERDE_CELL_I64, iv, 0.0);
      }
      if (jv->num_kind == 2) {
        uint64_t uv = jv->uint64_val;
        cdd_c_error_t jfrc = cdd_json_value_free(jv);
        (void)jfrc;
        return ocaml_serde_sql_buf_set_scalar(
            buf, row, col, (int)OCAML_SERDE_CELL_U64, (int64_t)uv, 0.0);
      }
      if (jv->num_kind == 3 || jv->num_kind == 4) {
        ocaml_serde_i128_pod_t pod;
        cdd_c_error_t jfrc;
        pod.i128_low = jv->int128_val.low;
        pod.i128_high = jv->int128_val.high;
        jfrc = cdd_json_value_free(jv);
        (void)jfrc;
        return ocaml_serde_sql_buf_set_i128(buf, row, col, &pod);
      }
      {
        cdd_c_error_t jfrc = cdd_json_value_free(jv);
        (void)jfrc;
        return OCAML_SERDE_ERROR_NUMERIC_OVERFLOW;
      }
    }
  }
}

/**
 * @brief Converts a single `ocaml_serde_sql_cell` into a newly allocated
 * `JSON_Value *`.
 * @param[in] c Source SQL cell.
 * @param[out] out_jv Receives newly allocated `JSON_Value *`.
 * @return `OCAML_SERDE_OK` or `MEMORY` / `PARSE`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_cell_to_json_val(const struct ocaml_serde_sql_cell *c,
                     JSON_Value **out_jv) {
  cdd_c_error_t crc;
  switch (c->kind) {
  case OCAML_SERDE_CELL_NULL:
    crc = cdd_json_value_init_null(out_jv);
    return crc == CDD_C_SUCCESS ? OCAML_SERDE_OK : OCAML_SERDE_ERROR_MEMORY;
  case OCAML_SERDE_CELL_BOOL:
    crc = cdd_json_value_init_boolean(c->i64_val ? 1 : 0, out_jv);
    return crc == CDD_C_SUCCESS ? OCAML_SERDE_OK : OCAML_SERDE_ERROR_MEMORY;
  case OCAML_SERDE_CELL_I32:
  case OCAML_SERDE_CELL_I64:
    crc = cdd_json_value_init_int64(c->i64_val, out_jv);
    return crc == CDD_C_SUCCESS ? OCAML_SERDE_OK : OCAML_SERDE_ERROR_MEMORY;
  case OCAML_SERDE_CELL_U64:
    crc = cdd_json_value_init_uint64((uint64_t)c->i64_val, out_jv);
    return crc == CDD_C_SUCCESS ? OCAML_SERDE_OK : OCAML_SERDE_ERROR_MEMORY;
  case OCAML_SERDE_CELL_I128: {
    cdd_int128_t ci;
    ci.low = c->i128_val.i128_low;
    ci.high = c->i128_val.i128_high;
    crc = cdd_json_value_init_int128(ci, out_jv);
    return crc == CDD_C_SUCCESS ? OCAML_SERDE_OK : OCAML_SERDE_ERROR_MEMORY;
  }
  case OCAML_SERDE_CELL_F64:
    crc = cdd_json_value_init_number(c->f64_val, out_jv);
    return crc == CDD_C_SUCCESS ? OCAML_SERDE_OK : OCAML_SERDE_ERROR_MEMORY;
  case OCAML_SERDE_CELL_DECIMAL: {
    char dec_str[64];
    ocaml_serde_error_t rc = sql_format_decimal(&c->dec_val, dec_str);
    (void)rc;
    crc = cdd_json_parse_string(dec_str, out_jv);
    return crc == CDD_C_SUCCESS ? OCAML_SERDE_OK : OCAML_SERDE_ERROR_MEMORY;
  }
  case OCAML_SERDE_CELL_JSON:
    crc = cdd_json_parse_string((const char *)c->bytes, out_jv);
    return crc == CDD_C_SUCCESS
               ? OCAML_SERDE_OK
               : (crc == CDD_C_ERROR_MEMORY ? OCAML_SERDE_ERROR_MEMORY
                                            : OCAML_SERDE_ERROR_PARSE);
  default: /* TEXT, BLOB, SCALAR_ARRAY */
    crc = cdd_json_value_init_string_with_len((const char *)c->bytes, c->len,
                                              out_jv);
    return crc == CDD_C_SUCCESS ? OCAML_SERDE_OK : OCAML_SERDE_ERROR_MEMORY;
  }
}

/**
 * @brief Converts all rows of `buf` into a JSON array of JSON objects keyed by
 * column names.
 * @param[in] buf Live SQL cell buffer handle.
 * @param[out] out_arr_node Receives newly allocated JSON array DOM node handle.
 * @return `OCAML_SERDE_OK` on success, or error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_buf_to_dom(
    const ocaml_serde_sql_buf_t *buf, ocaml_serde_node_t **out_arr_node) {
  JSON_Value *arr_val = NULL;
  size_t r;
  size_t c;
  ocaml_serde_error_t rc;
  if (out_arr_node == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (buf == NULL) {
    *out_arr_node = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (cdd_json_value_init_array(&arr_val) != CDD_C_SUCCESS) {
    *out_arr_node = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  for (r = 0u; r < buf->n_rows; r++) {
    JSON_Value *row_obj = NULL;
    if (cdd_json_value_init_object(&row_obj) != CDD_C_SUCCESS) {
      cdd_c_error_t frc = cdd_json_value_free(arr_val);
      (void)frc;
      *out_arr_node = NULL;
      return OCAML_SERDE_ERROR_MEMORY;
    }
    for (c = 0u; c < buf->n_cols; c++) {
      char fallback[32];
      const char *cname = buf->col_names[c];
      JSON_Value *cell_jv = NULL;
      if (cname == NULL) {
        ocaml_serde_error_t ulrc;
        memcpy(fallback, "col_", 4u);
        ulrc = sql_fmt_ulong((unsigned long)c, fallback + 4u);
        (void)ulrc;
        cname = fallback;
      }
      rc = sql_cell_to_json_val(&buf->cells[r * buf->n_cols + c], &cell_jv);
      if (rc != OCAML_SERDE_OK ||
          cdd_json_object_set_value(row_obj->object_val, cname, cell_jv) !=
              CDD_C_SUCCESS) {
        cdd_c_error_t f1 = cdd_json_value_free(cell_jv);
        cdd_c_error_t f2 = cdd_json_value_free(row_obj);
        cdd_c_error_t f3 = cdd_json_value_free(arr_val);
        (void)f1;
        (void)f2;
        (void)f3;
        *out_arr_node = NULL;
        return rc != OCAML_SERDE_OK ? rc : OCAML_SERDE_ERROR_MEMORY;
      }
    }
    if (cdd_json_array_append_value(arr_val->array_val, row_obj) !=
        CDD_C_SUCCESS) {
      cdd_c_error_t f1 = cdd_json_value_free(row_obj);
      cdd_c_error_t f2 = cdd_json_value_free(arr_val);
      (void)f1;
      (void)f2;
      *out_arr_node = NULL;
      return OCAML_SERDE_ERROR_MEMORY;
    }
  }
  return ocaml_serde_dom_wrap_root(arr_val, 1, 1, out_arr_node);
}

/**
 * @brief Populates cell `(r, c)` of `buf` from `JSON_Value *jv`.
 * @param[in,out] buf Target SQL cell buffer.
 * @param[in] r Row index.
 * @param[in] c Column index.
 * @param[in] jv Source `JSON_Value *` (`NULL` stores `CELL_NULL`).
 * @return `OCAML_SERDE_OK` or error code.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_set_cell_from_json_val(ocaml_serde_sql_buf_t *buf, size_t r, size_t c,
                           const JSON_Value *jv) {
  if (jv == NULL || jv->type == JSONNull) {
    return ocaml_serde_sql_buf_set_scalar(buf, r, c, (int)OCAML_SERDE_CELL_NULL,
                                          0, 0.0);
  }
  if (jv->type == JSONBoolean) {
    return ocaml_serde_sql_buf_set_scalar(buf, r, c, (int)OCAML_SERDE_CELL_BOOL,
                                          jv->boolean_val ? 1 : 0, 0.0);
  }
  if (jv->type == JSONNumber) {
    if (jv->num_kind == 1) {
      return ocaml_serde_sql_buf_set_scalar(
          buf, r, c, (int)OCAML_SERDE_CELL_I64, jv->int64_val, 0.0);
    }
    if (jv->num_kind == 2) {
      return ocaml_serde_sql_buf_set_scalar(
          buf, r, c, (int)OCAML_SERDE_CELL_U64, (int64_t)jv->uint64_val, 0.0);
    }
    if (jv->num_kind == 3 || jv->num_kind == 4) {
      ocaml_serde_i128_pod_t pod;
      pod.i128_low = jv->int128_val.low;
      pod.i128_high = jv->int128_val.high;
      return ocaml_serde_sql_buf_set_i128(buf, r, c, &pod);
    }
    return ocaml_serde_sql_buf_set_scalar(buf, r, c, (int)OCAML_SERDE_CELL_F64,
                                          0, jv->number_val);
  }
  if (jv->type == JSONString) {
    return ocaml_serde_sql_buf_set_bytes(buf, r, c, (int)OCAML_SERDE_CELL_TEXT,
                                         (const uint8_t *)jv->string_val,
                                         jv->string_len);
  }
  {
    char *ser = NULL;
    ocaml_serde_error_t rc;
    ocaml_serde_error_t frc;
    if (cdd_json_serialize_to_string(jv, &ser) != CDD_C_SUCCESS) {
      return OCAML_SERDE_ERROR_MEMORY;
    }
    rc = ocaml_serde_sql_buf_set_bytes(buf, r, c, (int)OCAML_SERDE_CELL_JSON,
                                       (const uint8_t *)ser, strlen(ser));
    frc = ocaml_serde_free(ser);
    (void)frc;
    return rc;
  }
}

/**
 * @brief Splits a comma-separated column list `cols_csv` into tracked strings.
 * @param[in] cols_csv Non-empty comma-separated column names.
 * @param[out] out_names Receives tracked `char **` array.
 * @param[out] out_count Receives column count (`>= 1`).
 * @return `OCAML_SERDE_OK`, `INVALID_ARGUMENT`, or `MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_split_csv_cols(const char *cols_csv, char ***out_names, size_t *out_count) {
  size_t n = 1u;
  size_t i;
  size_t idx = 0u;
  const char *start;
  void *raw = NULL;
  char **arr;
  ocaml_serde_error_t rc;
  if (cols_csv[0] == '\0') {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  for (i = 0u; cols_csv[i] != '\0'; i++) {
    if (cols_csv[i] == ',') {
      n++;
    }
  }
  rc = ocaml_serde_calloc(n * sizeof(char *), &raw);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  arr = (char **)raw;
  start = cols_csv;
  for (i = 0u;; i++) {
    if (cols_csv[i] == ',' || cols_csv[i] == '\0') {
      const char *s = start;
      const char *e = cols_csv + i;
      while (s < e && (*s == ' ' || *s == '\t')) {
        s++;
      }
      while (e > s && (e[-1] == ' ' || e[-1] == '\t')) {
        e--;
      }
      if (e == s) {
        rc = OCAML_SERDE_ERROR_INVALID_ARGUMENT;
        goto csv_fail;
      }
      rc = ocaml_serde_strdup_tracked_len(s, (size_t)(e - s), &arr[idx++]);
      if (rc != OCAML_SERDE_OK) {
        goto csv_fail;
      }
      if (cols_csv[i] == '\0') {
        break;
      }
      start = cols_csv + i + 1u;
    }
  }
  *out_names = arr;
  *out_count = idx;
  return OCAML_SERDE_OK;

csv_fail: {
  size_t k;
  ocaml_serde_error_t frc;
  for (k = 0u; k < idx; k++) {
    frc = ocaml_serde_free(arr[k]);
    (void)frc;
  }
  frc = ocaml_serde_free(arr);
  (void)frc;
  return rc;
}
}

/**
 * @brief Populates a new `ocaml_serde_sql_buf_t` from a JSON array of JSON
 * objects.
 * @param[in] arr_node JSON array of objects DOM node handle.
 * @param[in] cols_csv Optional comma-separated column order (`""` to infer).
 * @param[out] out_buf Receives newly allocated populated SQL cell buffer.
 * @return `OCAML_SERDE_OK` on success, or `TYPE_MISMATCH` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_buf_from_dom(
    const ocaml_serde_node_t *arr_node, const char *cols_csv,
    ocaml_serde_sql_buf_t **out_buf) {
  const JSON_Array *arr;
  char **cols = NULL;
  size_t n_cols = 0u;
  size_t cap_cols = 0u;
  size_t r;
  size_t c;
  ocaml_serde_sql_buf_t *buf = NULL;
  ocaml_serde_error_t rc;

  if (cols_csv == NULL || out_buf == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_node_check(arr_node, 0);
  if (rc != OCAML_SERDE_OK) {
    *out_buf = NULL;
    return rc;
  }
  if (arr_node->val->type != JSONArray) {
    *out_buf = NULL;
    return OCAML_SERDE_ERROR_TYPE_MISMATCH;
  }
  arr = arr_node->val->array_val;
  for (r = 0u; r < arr->count; r++) {
    if (arr->items[r]->type != JSONObject) {
      *out_buf = NULL;
      return OCAML_SERDE_ERROR_TYPE_MISMATCH;
    }
  }
  if (cols_csv[0] != '\0') {
    rc = sql_split_csv_cols(cols_csv, &cols, &n_cols);
    if (rc != OCAML_SERDE_OK) {
      *out_buf = NULL;
      return rc;
    }
  } else {
    for (r = 0u; r < arr->count; r++) {
      const JSON_Object *obj = arr->items[r]->object_val;
      size_t k;
      for (k = 0u; k < obj->count; k++) {
        const char *key = obj->names[k];
        int found = 0;
        for (c = 0u; c < n_cols; c++) {
          if (strcmp(cols[c], key) == 0) {
            found = 1;
            break;
          }
        }
        if (!found) {
          char *dup = NULL;
          if (n_cols == cap_cols) {
            size_t next_cap = cap_cols == 0u ? 8u : cap_cols * 2u;
            void *new_arr = NULL;
            rc = ocaml_serde_calloc(next_cap * sizeof(char *), &new_arr);
            if (rc != OCAML_SERDE_OK) {
              goto from_dom_fail;
            }
            if (n_cols > 0u) {
              memcpy(new_arr, cols, n_cols * sizeof(char *));
            }
            rc = ocaml_serde_free(cols);
            (void)rc;
            cols = (char **)new_arr;
            cap_cols = next_cap;
          }
          rc = ocaml_serde_strdup_tracked(key, &dup);
          if (rc != OCAML_SERDE_OK) {
            goto from_dom_fail;
          }
          cols[n_cols++] = dup;
        }
      }
    }
    if (n_cols == 0u) {
      *out_buf = NULL;
      return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
    }
  }

  rc = ocaml_serde_sql_buf_new(arr->count, n_cols, &buf);
  if (rc != OCAML_SERDE_OK) {
    goto from_dom_fail;
  }
  for (c = 0u; c < n_cols; c++) {
    rc = ocaml_serde_sql_buf_set_col_name(buf, c, cols[c]);
    if (rc != OCAML_SERDE_OK) {
      goto from_dom_fail;
    }
  }
  for (r = 0u; r < arr->count; r++) {
    const JSON_Object *obj = arr->items[r]->object_val;
    for (c = 0u; c < n_cols; c++) {
      JSON_Value *jv = NULL;
      cdd_c_error_t grc = cdd_json_object_get_value(obj, cols[c], &jv);
      if (grc != CDD_C_SUCCESS) {
        jv = NULL;
      }
      rc = sql_set_cell_from_json_val(buf, r, c, jv);
      if (rc != OCAML_SERDE_OK) {
        goto from_dom_fail;
      }
    }
  }
  for (c = 0u; c < n_cols; c++) {
    ocaml_serde_error_t frc = ocaml_serde_free(cols[c]);
    (void)frc;
  }
  rc = ocaml_serde_free(cols);
  (void)rc;
  *out_buf = buf;
  return OCAML_SERDE_OK;

from_dom_fail: {
  ocaml_serde_error_t frc;
  for (c = 0u; c < n_cols; c++) {
    frc = ocaml_serde_free(cols[c]);
    (void)frc;
  }
  frc = ocaml_serde_free(cols);
  (void)frc;
  frc = ocaml_serde_sql_buf_close(buf);
  (void)frc;
  *out_buf = NULL;
  return rc;
}
}

/**
 * @brief Finds the column index in `buf` matching reflected field `f` (checking
 * `de_wire_name`, `wire_name`, `name`, and `aliases`).
 * @param[in] buf Source SQL cell buffer.
 * @param[in] f Reflected struct field descriptor.
 * @param[out] out_col Receives matched column index (`buf->n_cols` if absent).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
sql_find_col_for_field(const ocaml_serde_sql_buf_t *buf,
                       const struct cdd_field_info *f, size_t *out_col) {
  size_t c;
  size_t a;
  for (c = 0u; c < buf->n_cols; c++) {
    const char *cn = buf->col_names[c];
    if (cn == NULL) {
      continue;
    }
    if ((f->de_wire_name != NULL && strcmp(cn, f->de_wire_name) == 0) ||
        (f->wire_name != NULL && strcmp(cn, f->wire_name) == 0) ||
        strcmp(cn, f->name) == 0) {
      *out_col = c;
      return OCAML_SERDE_OK;
    }
    if (f->aliases != NULL) {
      for (a = 0u; a < f->n_aliases; a++) {
        if (strcmp(cn, f->aliases[a]) == 0) {
          *out_col = c;
          return OCAML_SERDE_OK;
        }
      }
    }
  }
  *out_col = buf->n_cols;
  return OCAML_SERDE_OK;
}

/**
 * @brief Hydrates row `row` of `buf` directly into a reflected C struct
 * instance of `meta`.
 * @param[in] meta Sealed type metadata handle.
 * @param[in] buf Source SQL cell buffer handle.
 * @param[in] row Row index to hydrate.
 * @param[in] require_single_row Non-zero to require `n_rows == 1`.
 * @param[out] out_inst Receives newly allocated hydrated C struct instance.
 * @return `OCAML_SERDE_OK` on success, or `SQL_CARDINALITY` / `MISSING_FIELD` /
 * `TYPE_MISMATCH`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_hydrate_c_inst(
    const ocaml_serde_type_meta_t *meta, const ocaml_serde_sql_buf_t *buf,
    size_t row, int require_single_row, ocaml_serde_c_inst_t **out_inst) {
  const struct cdd_type_info *ti;
  JSON_Value *jobj_val = NULL;
  ocaml_serde_node_t *dom_node = NULL;
  size_t i;
  ocaml_serde_error_t rc;
  if (out_inst == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (meta == NULL || buf == NULL) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (!meta->core->is_sealed) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  if (require_single_row && buf->n_rows != 1u) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_SQL_CARDINALITY;
  }
  if (row >= buf->n_rows) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }

  ti = meta->core->info;
  rc = ocaml_serde_alloc_init();
  (void)rc;
  if (cdd_json_value_init_object(&jobj_val) != CDD_C_SUCCESS) {
    *out_inst = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }

  for (i = 0u; i < ti->n_fields; i++) {
    const struct cdd_field_info *f = &ti->fields[i];
    size_t col = buf->n_cols;
    const struct ocaml_serde_sql_cell *cell;
    const char *key = f->wire_name != NULL ? f->wire_name : f->name;
    JSON_Value *jv = NULL;
    if (f->skip || f->skip_deserializing) {
      continue;
    }
    rc = sql_find_col_for_field(buf, f, &col);
    (void)rc;
    if (col >= buf->n_cols && f->default_val != NULL) {
      continue;
    }
    cell = (col < buf->n_cols) ? &buf->cells[row * buf->n_cols + col] : NULL;
    if (cell == NULL || cell->kind == (int)OCAML_SERDE_CELL_NULL) {
      if (f->required && !f->is_nullable) {
        rc = OCAML_SERDE_ERROR_MISSING_FIELD;
        goto hyd_fail;
      }
      if (!f->required) {
        continue;
      }
      if (cdd_json_value_init_null(&jv) != CDD_C_SUCCESS) {
        rc = OCAML_SERDE_ERROR_MEMORY;
        goto hyd_fail;
      }
    } else if (f->kind == CDD_FIELD_KIND_ARRAY &&
               (cell->kind == (int)OCAML_SERDE_CELL_SCALAR_ARRAY ||
                cell->kind == (int)OCAML_SERDE_CELL_TEXT)) {
      const char *w = (const char *)cell->bytes;
      if (w[0] == '[') {
        if (cdd_json_parse_string(w, &jv) != CDD_C_SUCCESS) {
          rc = ocaml_serde_oom_or_err(OCAML_SERDE_ERROR_TYPE_MISMATCH);
          goto hyd_fail;
        }
      } else {
        ocaml_serde_node_t *pg_arr = NULL;
        rc = ocaml_serde_sql_pg_array_decode(w, 0, &pg_arr);
        if (rc != OCAML_SERDE_OK) {
          goto hyd_fail;
        }
        if (cdd_json_value_deep_copy(pg_arr->val, &jv) != CDD_C_SUCCESS) {
          ocaml_serde_error_t nrc = ocaml_serde_node_close(pg_arr);
          (void)nrc;
          rc = OCAML_SERDE_ERROR_MEMORY;
          goto hyd_fail;
        }
        {
          ocaml_serde_error_t nrc = ocaml_serde_node_close(pg_arr);
          (void)nrc;
        }
      }
    } else if (f->kind == CDD_FIELD_KIND_OBJECT &&
               (cell->kind == (int)OCAML_SERDE_CELL_TEXT ||
                cell->kind == (int)OCAML_SERDE_CELL_JSON)) {
      const char *w = (const char *)cell->bytes;
      if (cdd_json_parse_string(w, &jv) != CDD_C_SUCCESS ||
          jv->type != JSONObject) {
        cdd_c_error_t frc = cdd_json_value_free(jv);
        (void)frc;
        rc = ocaml_serde_oom_or_err(OCAML_SERDE_ERROR_TYPE_MISMATCH);
        goto hyd_fail;
      }
    } else if (f->kind == CDD_FIELD_KIND_BOOLEAN &&
               (cell->kind == (int)OCAML_SERDE_CELL_I32 ||
                cell->kind == (int)OCAML_SERDE_CELL_I64)) {
      if (cdd_json_value_init_boolean(cell->i64_val != 0 ? 1 : 0, &jv) !=
          CDD_C_SUCCESS) {
        rc = OCAML_SERDE_ERROR_MEMORY;
        goto hyd_fail;
      }
    } else {
      /* Strict type compatibility check against target reflected C field */
      if ((f->kind == CDD_FIELD_KIND_INTEGER &&
           cell->kind != (int)OCAML_SERDE_CELL_I32 &&
           cell->kind != (int)OCAML_SERDE_CELL_I64 &&
           cell->kind != (int)OCAML_SERDE_CELL_U64 &&
           cell->kind != (int)OCAML_SERDE_CELL_I128) ||
          (f->kind == CDD_FIELD_KIND_NUMBER &&
           cell->kind != (int)OCAML_SERDE_CELL_F64 &&
           cell->kind != (int)OCAML_SERDE_CELL_DECIMAL &&
           cell->kind != (int)OCAML_SERDE_CELL_I32 &&
           cell->kind != (int)OCAML_SERDE_CELL_I64) ||
          (f->kind == CDD_FIELD_KIND_BOOLEAN &&
           cell->kind != (int)OCAML_SERDE_CELL_BOOL) ||
          (f->kind == CDD_FIELD_KIND_STRING &&
           cell->kind != (int)OCAML_SERDE_CELL_TEXT) ||
          f->kind == CDD_FIELD_KIND_ARRAY || f->kind == CDD_FIELD_KIND_OBJECT) {
        rc = OCAML_SERDE_ERROR_TYPE_MISMATCH;
        goto hyd_fail;
      }
      rc = sql_cell_to_json_val(cell, &jv);
      if (rc != OCAML_SERDE_OK) {
        goto hyd_fail;
      }
    }
    if (cdd_json_object_set_value(jobj_val->object_val, key, jv) !=
        CDD_C_SUCCESS) {
      cdd_c_error_t frc = cdd_json_value_free(jv);
      (void)frc;
      rc = OCAML_SERDE_ERROR_MEMORY;
      goto hyd_fail;
    }
  }

  rc = ocaml_serde_dom_wrap_root(jobj_val, 1, 1, &dom_node);
  if (rc != OCAML_SERDE_OK) {
    *out_inst = NULL;
    return rc;
  }
  rc = ocaml_serde_c_inst_from_dom(meta, dom_node, out_inst);
  {
    ocaml_serde_error_t nrc = ocaml_serde_node_close(dom_node);
    (void)nrc;
  }
  return rc;

hyd_fail: {
  cdd_c_error_t frc = cdd_json_value_free(jobj_val);
  (void)frc;
  *out_inst = NULL;
  return rc;
}
}

/**
 * @brief Dehydrates a reflected C struct instance `inst` into row `row` of
 * `buf`.
 * @param[in] inst Source reflected C struct instance.
 * @param[in] buf Destination SQL cell buffer.
 * @param[in] row Destination row index in `buf`.
 * @return `OCAML_SERDE_OK` on success, or `OUT_OF_BOUNDS` / error code.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_dehydrate_c_inst(
    const ocaml_serde_c_inst_t *inst, ocaml_serde_sql_buf_t *buf, size_t row) {
  const struct cdd_type_info *ti;
  ocaml_serde_node_t *dom_node = NULL;
  size_t active_cols = 0u;
  size_t col = 0u;
  size_t i;
  ocaml_serde_error_t rc;

  if (inst == NULL || buf == NULL) {
    return OCAML_SERDE_ERROR_CLOSED_HANDLE;
  }
  if (row >= buf->n_rows) {
    return OCAML_SERDE_ERROR_OUT_OF_BOUNDS;
  }
  ti = inst->core->info;
  for (i = 0u; i < ti->n_fields; i++) {
    if (!ti->fields[i].skip && !ti->fields[i].skip_serializing) {
      active_cols++;
    }
  }
  if (active_cols != buf->n_cols) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = ocaml_serde_c_inst_to_dom(inst, &dom_node);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  for (i = 0u; i < ti->n_fields; i++) {
    const struct cdd_field_info *f = &ti->fields[i];
    const char *key = f->wire_name != NULL ? f->wire_name : f->name;
    JSON_Value *jv = NULL;
    cdd_c_error_t grc;
    if (f->skip || f->skip_serializing) {
      continue;
    }
    if (row == 0u) {
      rc = ocaml_serde_sql_buf_set_col_name(buf, col, key);
      if (rc != OCAML_SERDE_OK) {
        ocaml_serde_error_t nrc = ocaml_serde_node_close(dom_node);
        (void)nrc;
        return rc;
      }
    }
    grc = cdd_json_object_get_value(dom_node->val->object_val, key, &jv);
    (void)grc;
    rc = sql_set_cell_from_json_val(buf, row, col, jv);
    if (rc != OCAML_SERDE_OK) {
      ocaml_serde_error_t nrc = ocaml_serde_node_close(dom_node);
      (void)nrc;
      return rc;
    }
    col++;
  }
  return ocaml_serde_node_close(dom_node);
}

/**
 * @brief Synthesizes parameterized SQL DML statements across all 5 dialects:
 * `0`=`SELECT`, `1`=batched `INSERT`, `2`=dirty-mask `UPDATE`, `3`=`UPSERT`,
 * `4`=`IN (...)`.
 * @param[in] dialect `OCAML_SERDE_SQL_*` dialect tag.
 * @param[in] dml_kind DML operation kind (`0..4`).
 * @param[in] table_name SQL table name (ignored for `dml_kind == 4`).
 * @param[in] cols_csv Comma-separated column names (`col1,col2,...`).
 * @param[in] pk_col Primary-key or target `IN` column name (`""` if none).
 * @param[in] n_rows Row / element count.
 * @param[in] dirty_mask Bitmask of columns to include in `SET` (`-1` for all).
 * @param[out] out_sql Receives heap-allocated parameterized SQL statement.
 * @return `OCAML_SERDE_OK` on success, or `INVALID_ARGUMENT` / `NOT_SUPPORTED`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_sql_build_dml(
    int dialect, int dml_kind, const char *table_name, const char *cols_csv,
    const char *pk_col, size_t n_rows, int64_t dirty_mask, char **out_sql) {
  struct serde_sbuf sb;
  char **cols = NULL;
  size_t n_cols = 0u;
  size_t i;
  size_t r;
  size_t p_idx = 1u;
  ocaml_serde_error_t rc;

  if (table_name == NULL || cols_csv == NULL || pk_col == NULL ||
      out_sql == NULL || dml_kind < 0 || dml_kind > 4) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = sql_check_dialect(dialect);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }
  memset(&sb, 0, sizeof(sb));

  /* Mode 4: `<pk_col> IN (?, ...)` or `1 = 0` when `n_rows == 0` */
  if (dml_kind == 4) {
    if (pk_col[0] == '\0') {
      return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
    }
    if (n_rows == 0u) {
      rc = sbuf_append_str(&sb, "1 = 0");
      (void)rc;
    } else {
      rc = sql_append_quoted_ident(&sb, dialect, pk_col);
      (void)rc;
      rc = sbuf_append_str(&sb, " IN (");
      (void)rc;
      for (r = 0u; r < n_rows; r++) {
        if (r > 0u) {
          rc = sbuf_append_str(&sb, ", ");
          (void)rc;
        }
        rc = sql_append_placeholder(&sb, dialect, p_idx++);
        (void)rc;
      }
      rc = sbuf_append_ch(&sb, ')');
      (void)rc;
    }
    return sbuf_finish_ffi(&sb, out_sql);
  }

  if (table_name[0] == '\0') {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  rc = sql_split_csv_cols(cols_csv, &cols, &n_cols);
  if (rc != OCAML_SERDE_OK) {
    return rc;
  }

  if (dml_kind == 0) {
    /* SELECT <cols> FROM <tbl> [WHERE <pk> = <p1>] */
    rc = sbuf_append_str(&sb, "SELECT ");
    (void)rc;
    for (i = 0u; i < n_cols; i++) {
      if (i > 0u) {
        rc = sbuf_append_str(&sb, ", ");
        (void)rc;
      }
      rc = sql_append_quoted_ident(&sb, dialect, cols[i]);
      (void)rc;
    }
    rc = sbuf_append_str(&sb, " FROM ");
    (void)rc;
    rc = sql_append_quoted_ident(&sb, dialect, table_name);
    (void)rc;
    if (pk_col[0] != '\0') {
      rc = sbuf_append_str(&sb, " WHERE ");
      (void)rc;
      rc = sql_append_quoted_ident(&sb, dialect, pk_col);
      (void)rc;
      rc = sbuf_append_str(&sb, " = ");
      (void)rc;
      rc = sql_append_placeholder(&sb, dialect, 1u);
      (void)rc;
    }
  } else if (dml_kind == 1) {
    /* INSERT INTO <tbl> (<cols>) VALUES (...), ... */
    if (n_rows == 0u) {
      sb.err = OCAML_SERDE_ERROR_INVALID_ARGUMENT;
    } else {
      rc = sbuf_append_str(&sb, "INSERT INTO ");
      (void)rc;
      rc = sql_append_quoted_ident(&sb, dialect, table_name);
      (void)rc;
      rc = sbuf_append_str(&sb, " (");
      (void)rc;
      for (i = 0u; i < n_cols; i++) {
        if (i > 0u) {
          rc = sbuf_append_str(&sb, ", ");
          (void)rc;
        }
        rc = sql_append_quoted_ident(&sb, dialect, cols[i]);
        (void)rc;
      }
      rc = sbuf_append_str(&sb, ") VALUES ");
      (void)rc;
      for (r = 0u; r < n_rows; r++) {
        if (r > 0u) {
          rc = sbuf_append_str(&sb, ", ");
          (void)rc;
        }
        rc = sbuf_append_ch(&sb, '(');
        (void)rc;
        for (i = 0u; i < n_cols; i++) {
          if (i > 0u) {
            rc = sbuf_append_str(&sb, ", ");
            (void)rc;
          }
          rc = sql_append_placeholder(&sb, dialect, p_idx++);
          (void)rc;
        }
        rc = sbuf_append_ch(&sb, ')');
        (void)rc;
      }
    }
  } else if (dml_kind == 2) {
    /* UPDATE <tbl> SET <dirty_cols> WHERE <pk> = <p_last> */
    size_t set_cnt = 0u;
    if (pk_col[0] == '\0') {
      sb.err = OCAML_SERDE_ERROR_INVALID_ARGUMENT;
    } else {
      rc = sbuf_append_str(&sb, "UPDATE ");
      (void)rc;
      rc = sql_append_quoted_ident(&sb, dialect, table_name);
      (void)rc;
      rc = sbuf_append_str(&sb, " SET ");
      (void)rc;
      for (i = 0u; i < n_cols; i++) {
        int bit_set =
            (dirty_mask < 0) ||
            ((((uint64_t)dirty_mask >> (i & 63u)) & (uint64_t)1u) != 0u);
        if (!bit_set || strcmp(cols[i], pk_col) == 0) {
          continue;
        }
        if (set_cnt > 0u) {
          rc = sbuf_append_str(&sb, ", ");
          (void)rc;
        }
        rc = sql_append_quoted_ident(&sb, dialect, cols[i]);
        (void)rc;
        rc = sbuf_append_str(&sb, " = ");
        (void)rc;
        rc = sql_append_placeholder(&sb, dialect, p_idx++);
        (void)rc;
        set_cnt++;
      }
      if (set_cnt == 0u) {
        sb.err = OCAML_SERDE_ERROR_INVALID_ARGUMENT;
      } else {
        rc = sbuf_append_str(&sb, " WHERE ");
        (void)rc;
        rc = sql_append_quoted_ident(&sb, dialect, pk_col);
        (void)rc;
        rc = sbuf_append_str(&sb, " = ");
        (void)rc;
        rc = sql_append_placeholder(&sb, dialect, p_idx);
        (void)rc;
      }
    }
  } else {
    /* Mode 3: 5-dialect UPSERT */
    if (pk_col[0] == '\0' || n_rows == 0u) {
      sb.err = OCAML_SERDE_ERROR_INVALID_ARGUMENT;
    } else if (dialect == (int)OCAML_SERDE_SQL_DB2 ||
               dialect == (int)OCAML_SERDE_SQL_ODBC) {
      /* MERGE INTO <tbl> AS tgt USING (VALUES (...)) AS src (<cols>) ON ... */
      size_t upd_cnt = 0u;
      rc = sbuf_append_str(&sb, "MERGE INTO ");
      (void)rc;
      rc = sql_append_quoted_ident(&sb, dialect, table_name);
      (void)rc;
      rc = sbuf_append_str(&sb, " AS tgt USING (VALUES ");
      (void)rc;
      for (r = 0u; r < n_rows; r++) {
        if (r > 0u) {
          rc = sbuf_append_str(&sb, ", ");
          (void)rc;
        }
        rc = sbuf_append_ch(&sb, '(');
        (void)rc;
        for (i = 0u; i < n_cols; i++) {
          if (i > 0u) {
            rc = sbuf_append_str(&sb, ", ");
            (void)rc;
          }
          rc = sql_append_placeholder(&sb, dialect, p_idx++);
          (void)rc;
        }
        rc = sbuf_append_ch(&sb, ')');
        (void)rc;
      }
      rc = sbuf_append_str(&sb, ") AS src (");
      (void)rc;
      for (i = 0u; i < n_cols; i++) {
        if (i > 0u) {
          rc = sbuf_append_str(&sb, ", ");
          (void)rc;
        }
        rc = sql_append_quoted_ident(&sb, dialect, cols[i]);
        (void)rc;
      }
      rc = sbuf_append_str(&sb, ") ON tgt.");
      (void)rc;
      rc = sql_append_quoted_ident(&sb, dialect, pk_col);
      (void)rc;
      rc = sbuf_append_str(&sb, " = src.");
      (void)rc;
      rc = sql_append_quoted_ident(&sb, dialect, pk_col);
      (void)rc;
      for (i = 0u; i < n_cols; i++) {
        if (strcmp(cols[i], pk_col) == 0) {
          continue;
        }
        if (upd_cnt == 0u) {
          rc = sbuf_append_str(&sb, " WHEN MATCHED THEN UPDATE SET ");
        } else {
          rc = sbuf_append_str(&sb, ", ");
        }
        (void)rc;
        rc = sbuf_append_str(&sb, "tgt.");
        (void)rc;
        rc = sql_append_quoted_ident(&sb, dialect, cols[i]);
        (void)rc;
        rc = sbuf_append_str(&sb, " = src.");
        (void)rc;
        rc = sql_append_quoted_ident(&sb, dialect, cols[i]);
        (void)rc;
        upd_cnt++;
      }
      rc = sbuf_append_str(&sb, " WHEN NOT MATCHED THEN INSERT (");
      (void)rc;
      for (i = 0u; i < n_cols; i++) {
        if (i > 0u) {
          rc = sbuf_append_str(&sb, ", ");
          (void)rc;
        }
        rc = sql_append_quoted_ident(&sb, dialect, cols[i]);
        (void)rc;
      }
      rc = sbuf_append_str(&sb, ") VALUES (");
      (void)rc;
      for (i = 0u; i < n_cols; i++) {
        if (i > 0u) {
          rc = sbuf_append_str(&sb, ", ");
          (void)rc;
        }
        rc = sbuf_append_str(&sb, "src.");
        (void)rc;
        rc = sql_append_quoted_ident(&sb, dialect, cols[i]);
        (void)rc;
      }
      rc = sbuf_append_ch(&sb, ')');
      (void)rc;
    } else {
      /* SQLite/Postgres ON CONFLICT vs MySQL ON DUPLICATE KEY UPDATE */
      size_t upd_cnt = 0u;
      char *ins_sql = NULL;
      rc = ocaml_serde_sql_build_dml(dialect, 1, table_name, cols_csv, pk_col,
                                     n_rows, dirty_mask, &ins_sql);
      if (rc != OCAML_SERDE_OK) {
        sb.err = rc;
      } else {
        ocaml_serde_error_t frc;
        rc = sbuf_append_str(&sb, ins_sql);
        (void)rc;
        frc = ocaml_serde_free_cstring(ins_sql);
        (void)frc;
        if (dialect == (int)OCAML_SERDE_SQL_MYSQL) {
          for (i = 0u; i < n_cols; i++) {
            if (strcmp(cols[i], pk_col) == 0) {
              continue;
            }
            if (upd_cnt == 0u) {
              rc = sbuf_append_str(&sb, " ON DUPLICATE KEY UPDATE ");
            } else {
              rc = sbuf_append_str(&sb, ", ");
            }
            (void)rc;
            rc = sql_append_quoted_ident(&sb, dialect, cols[i]);
            (void)rc;
            rc = sbuf_append_str(&sb, " = VALUES(");
            (void)rc;
            rc = sql_append_quoted_ident(&sb, dialect, cols[i]);
            (void)rc;
            rc = sbuf_append_ch(&sb, ')');
            (void)rc;
            upd_cnt++;
          }
          if (upd_cnt == 0u) {
            rc = sbuf_append_str(&sb, " ON DUPLICATE KEY UPDATE ");
            (void)rc;
            rc = sql_append_quoted_ident(&sb, dialect, pk_col);
            (void)rc;
            rc = sbuf_append_str(&sb, " = ");
            (void)rc;
            rc = sql_append_quoted_ident(&sb, dialect, pk_col);
            (void)rc;
          }
        } else {
          rc = sbuf_append_str(&sb, " ON CONFLICT (");
          (void)rc;
          rc = sql_append_quoted_ident(&sb, dialect, pk_col);
          (void)rc;
          rc = sbuf_append_ch(&sb, ')');
          (void)rc;
          for (i = 0u; i < n_cols; i++) {
            if (strcmp(cols[i], pk_col) == 0) {
              continue;
            }
            if (upd_cnt == 0u) {
              rc = sbuf_append_str(&sb, " DO UPDATE SET ");
            } else {
              rc = sbuf_append_str(&sb, ", ");
            }
            (void)rc;
            rc = sql_append_quoted_ident(&sb, dialect, cols[i]);
            (void)rc;
            rc = sbuf_append_str(&sb, " = EXCLUDED.");
            (void)rc;
            rc = sql_append_quoted_ident(&sb, dialect, cols[i]);
            (void)rc;
            upd_cnt++;
          }
          if (upd_cnt == 0u) {
            rc = sbuf_append_str(&sb, " DO NOTHING");
            (void)rc;
          }
        }
      }
    }
  }

  for (i = 0u; i < n_cols; i++) {
    ocaml_serde_error_t frc = ocaml_serde_free(cols[i]);
    (void)frc;
  }
  rc = ocaml_serde_free(cols);
  (void)rc;
  return sbuf_finish_ffi(&sb, out_sql);
}
