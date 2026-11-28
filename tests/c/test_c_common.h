/**
 * @file test_c_common.h
 * @module ocaml_serde_c_tests
 * @brief Strict ISO C89 assertion macros and leak-verification helpers shared
 * across all `tests/c/test_c_*.c` suites.
 */

#ifndef OCAML_SERDE_TEST_C_COMMON_H
/** @brief Include guard for `test_c_common.h`. */
#define OCAML_SERDE_TEST_C_COMMON_H

/* clang-format off */
#include "ocaml_serde_ffi.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
/* clang-format on */

/**
 * @brief Fails the current test function immediately with file and line info
 * when `cond` evaluates to zero.
 * @param cond Boolean expression expected to be non-zero.
 */
#define SERDE_ASSERT(cond)                                                     \
  do {                                                                         \
    if (!(cond)) {                                                             \
      fprintf(stderr, "[C-TEST FAIL] %s:%d: %s\n", __FILE__, __LINE__, #cond); \
      return 1;                                                                \
    }                                                                          \
  } while (0)

/**
 * @brief Asserts that `expr` evaluates to `OCAML_SERDE_OK`.
 * @param expr Expression returning `ocaml_serde_error_t`.
 */
#define SERDE_ASSERT_OK(expr)                                                  \
  do {                                                                         \
    ocaml_serde_error_t _chk_rc = (expr);                                      \
    if (_chk_rc != OCAML_SERDE_OK) {                                           \
      fprintf(stderr, "[C-TEST FAIL] %s:%d: expected OK, got %d (%s)\n",       \
              __FILE__, __LINE__, (int)_chk_rc, #expr);                        \
      return 1;                                                                \
    }                                                                          \
  } while (0)

/**
 * @brief Asserts that `expr` evaluates to expected error code `expected_rc`.
 * @param expected_rc Expected `ocaml_serde_error_t` enumerator.
 * @param expr Expression returning `ocaml_serde_error_t`.
 */
#define SERDE_ASSERT_ERR(expected_rc, expr)                                    \
  do {                                                                         \
    ocaml_serde_error_t _chk_rc = (expr);                                      \
    if (_chk_rc != (expected_rc)) {                                            \
      fprintf(stderr, "[C-TEST FAIL] %s:%d: expected %d, got %d (%s)\n",       \
              __FILE__, __LINE__, (int)(expected_rc), (int)_chk_rc, #expr);    \
      return 1;                                                                \
    }                                                                          \
  } while (0)

/**
 * @brief Executes a `int fn(void)` test function and propagates non-zero exit.
 * @param fn Zero-argument test function returning `0` on pass.
 */
#define SERDE_RUN_TEST(fn)                                                     \
  do {                                                                         \
    int _trc = (fn)();                                                         \
    if (_trc != 0) {                                                           \
      return _trc;                                                             \
    }                                                                          \
    printf("  [PASS] %s\n", #fn);                                              \
  } while (0)

#endif /* OCAML_SERDE_TEST_C_COMMON_H */
