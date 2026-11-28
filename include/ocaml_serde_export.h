/**
 * @file ocaml_serde_export.h
 * @module ocaml_serde_ffi
 * @brief Symbol visibility and unused-result enforcement macros for the
 * `ocaml-serde` ISO C89 FFI facade.
 */

#ifndef OCAML_SERDE_EXPORT_H
/** @brief Header include guard for `ocaml_serde_export.h`. */
#define OCAML_SERDE_EXPORT_H

#if defined(_WIN32) || defined(__CYGWIN__)
#if defined(OCAML_SERDE_SHARED)
#if defined(OCAML_SERDE_BUILDING_DLL)
/** @brief Exports public C ABI symbols when building shared DLL on Windows. */
#define OCAML_SERDE_EXPORT __declspec(dllexport)
#else
/** @brief Imports public C ABI symbols when linking shared DLL on Windows. */
#define OCAML_SERDE_EXPORT __declspec(dllimport)
#endif
#else
/** @brief Static library linkage specifier on Windows. */
#define OCAML_SERDE_EXPORT extern
#endif
#elif defined(__GNUC__) && (__GNUC__ >= 4)
/** @brief Default ELF/Mach-O symbol visibility attribute for public APIs. */
#define OCAML_SERDE_EXPORT extern __attribute__((visibility("default")))
#else
/** @brief Portable ISO C89 external linkage specifier fallback. */
#define OCAML_SERDE_EXPORT extern
#endif

#if defined(__GNUC__) || defined(__clang__)
/** @brief Compiler attribute requiring callers to inspect `ocaml_serde_error_t`
 * return values. */
#define OCAML_SERDE_NO_DISCARD __attribute__((warn_unused_result))
#elif defined(_MSC_VER) && (_MSC_VER >= 1700)
/** @brief SAL annotation requiring callers to inspect `ocaml_serde_error_t`
 * return values. */
#define OCAML_SERDE_NO_DISCARD _Check_return_
#else
/** @brief Portable fallback when unused-result attributes are unavailable. */
#define OCAML_SERDE_NO_DISCARD
#endif

#endif /* OCAML_SERDE_EXPORT_H */
