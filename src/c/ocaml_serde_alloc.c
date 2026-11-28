/**
 * @file ocaml_serde_alloc.c
 * @module ocaml_serde_alloc
 * @brief Thread/Domain-safe tracked heap allocator, deterministic OOM countdown
 * fault injection (`cdd_context_t` + `cdd_json_set_allocation_functions`),
 * error-string catalog, and semantic version queries.
 */

/* clang-format off */
#include "ocaml_serde_internal.h"
#include <stdlib.h>
#include <string.h>
/* clang-format on */

#if defined(__GNUC__) || defined(__clang__)
/** @brief Atomic fetch-and-add helper for GCC/Clang multicore safety. */
#define SERDE_ATOMIC_ADD(ptr, delta) __sync_add_and_fetch((ptr), (delta))
/** @brief Atomic fetch-and-sub helper for GCC/Clang multicore safety. */
#define SERDE_ATOMIC_SUB(ptr, delta) __sync_sub_and_fetch((ptr), (delta))
/** @brief Atomic load helper for GCC/Clang multicore safety. */
#define SERDE_ATOMIC_LOAD(ptr) __sync_add_and_fetch((ptr), 0)
#else
/** @brief Portable C89 fallback add. */
#define SERDE_ATOMIC_ADD(ptr, delta) (*(ptr) += (delta))
/** @brief Portable C89 fallback subtract. */
#define SERDE_ATOMIC_SUB(ptr, delta) (*(ptr) -= (delta))
/** @brief Portable C89 fallback load. */
#define SERDE_ATOMIC_LOAD(ptr) (*(ptr))
#endif

/** @brief Active 1-based OOM countdown (`<= 0` means disabled). */
static int32_t g_fail_alloc_countdown = 0;

/** @brief Non-zero once deterministic OOM fired in the current test step. */
static int32_t g_oom_triggered = 0;

/** @brief Count of currently live internal/cdd-c heap blocks. */
static int64_t g_live_blocks = 0;

/** @brief One-time flag indicating `cdd-c` allocator hooks are installed. */
static int32_t g_alloc_hooked = 0;

/** @brief Global `cdd_context_t` routing `C_CDD_*` allocations through tracker.
 */
static cdd_context_t g_serde_cdd_ctx;

/**
 * @brief Checks and advances the deterministic OOM countdown state.
 * @param[out] out_should_fail Receives `1` if this allocation must fail, `0`
 * otherwise.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD static ocaml_serde_error_t
serde_consume_oom_step(int *out_should_fail) {
  int32_t cur = SERDE_ATOMIC_LOAD(&g_fail_alloc_countdown);
  if (cur > 0) {
    int32_t after = SERDE_ATOMIC_SUB(&g_fail_alloc_countdown, 1);
    if (after == 0) {
      int32_t fired = SERDE_ATOMIC_ADD(&g_oom_triggered, 1);
      (void)fired;
      *out_should_fail = 1;
      return OCAML_SERDE_OK;
    }
  }
  *out_should_fail = 0;
  return OCAML_SERDE_OK;
}

/**
 * @brief Custom `JSON_Malloc_Function` callback registered with `cdd-c` so all
 * `JSON_Value` allocations participate in live-block tracking and OOM
 * injection.
 * @param[in] sz Requested allocation byte size.
 * @return Zero-initialized heap pointer, or `NULL` on simulated/real OOM.
 */
static void *serde_cdd_malloc_cb(size_t sz) {
  int fail = 0;
  ocaml_serde_error_t step_rc = serde_consume_oom_step(&fail);
  void *p;
  (void)step_rc;
  p = fail ? NULL : calloc(1u, sz > 0u ? sz : 1u);
  if (p != NULL) {
    int64_t live_after = SERDE_ATOMIC_ADD(&g_live_blocks, 1);
    (void)live_after;
  }
  return p;
}

/**
 * @brief Custom `JSON_Free_Function` callback registered with `cdd-c`.
 * @param[in] ptr Heap pointer to release (safe no-op if NULL).
 */
static void serde_cdd_free_cb(void *ptr) {
  if (ptr != NULL) {
    int64_t live_after = SERDE_ATOMIC_SUB(&g_live_blocks, 1);
    (void)live_after;
    free(ptr);
  }
}

/**
 * @brief `cdd_context_t` `malloc_fn` callback routing `C_CDD_MALLOC` through
 * our tracked allocator.
 * @param[in] size Byte count to allocate.
 * @param[out] out_ptr Receives allocated block or `NULL`.
 * @return `CDD_C_SUCCESS` or `CDD_C_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static cdd_c_error_t serde_ctx_malloc(size_t size,
                                                             void **out_ptr) {
  void *p = serde_cdd_malloc_cb(size);
  *out_ptr = p;
  return p != NULL ? CDD_C_SUCCESS : CDD_C_ERROR_MEMORY;
}

/**
 * @brief `cdd_context_t` `calloc_fn` callback routing `C_CDD_CALLOC` through
 * our tracked allocator.
 * @param[in] count Element count.
 * @param[in] size Element byte width.
 * @param[out] out_ptr Receives allocated zeroed block or `NULL`.
 * @return `CDD_C_SUCCESS` or `CDD_C_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static cdd_c_error_t
serde_ctx_calloc(size_t count, size_t size, void **out_ptr) {
  void *p = serde_cdd_malloc_cb(count * size);
  *out_ptr = p;
  return p != NULL ? CDD_C_SUCCESS : CDD_C_ERROR_MEMORY;
}

/**
 * @brief `cdd_context_t` `realloc_fn` callback routing `C_CDD_REALLOC` through
 * our tracked allocator.
 * @param[in,out] ptr Existing pointer (or `NULL`).
 * @param[in] new_size Requested new byte size.
 * @param[out] out_ptr Receives resized pointer or `NULL`.
 * @return `CDD_C_SUCCESS` or `CDD_C_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static cdd_c_error_t
serde_ctx_realloc(void *ptr, size_t new_size, void **out_ptr) {
  int fail = 0;
  ocaml_serde_error_t step_rc;
  void *np;
  if (ptr == NULL) {
    return serde_ctx_malloc(new_size, out_ptr);
  }
  step_rc = serde_consume_oom_step(&fail);
  (void)step_rc;
  np = fail ? NULL : realloc(ptr, new_size > 0u ? new_size : 1u);
  *out_ptr = np;
  return np != NULL ? CDD_C_SUCCESS : CDD_C_ERROR_MEMORY;
}

/**
 * @brief `cdd_context_t` `strdup_fn` callback routing `C_CDD_STRDUP` through
 * our tracked allocator.
 * @param[in] str Source NUL-terminated string.
 * @param[out] out_str Receives duplicated string or `NULL`.
 * @return `CDD_C_SUCCESS` or `CDD_C_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD static cdd_c_error_t serde_ctx_strdup(const char *str,
                                                             char **out_str) {
  size_t len = strlen(str);
  void *p = serde_cdd_malloc_cb(len + 1u);
  if (p == NULL) {
    *out_str = NULL;
    return CDD_C_ERROR_MEMORY;
  }
  memcpy(p, str, len + 1u);
  *out_str = (char *)p;
  return CDD_C_SUCCESS;
}

/**
 * @brief `cdd_context_t` `free_fn` callback routing `C_CDD_FREE` through our
 * tracked allocator.
 * @param[in] ptr Block to release (may be `NULL`).
 * @return `CDD_C_SUCCESS`.
 */
OCAML_SERDE_NO_DISCARD static cdd_c_error_t serde_ctx_free(void *ptr) {
  serde_cdd_free_cb(ptr);
  return CDD_C_SUCCESS;
}

/**
 * @brief Ensures `cdd-c` JSON and `cdd_context_t` allocator hooks point to our
 * tracked callbacks.
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_alloc_init(void) {
  if (SERDE_ATOMIC_LOAD(&g_alloc_hooked) == 0) {
    cdd_c_error_t irc = cdd_context_init_default(&g_serde_cdd_ctx);
    cdd_c_error_t src;
    cdd_c_error_t jrc;
    int32_t hooked_after;
    (void)irc;
    g_serde_cdd_ctx.allocator.malloc_fn = serde_ctx_malloc;
    g_serde_cdd_ctx.allocator.calloc_fn = serde_ctx_calloc;
    g_serde_cdd_ctx.allocator.realloc_fn = serde_ctx_realloc;
    g_serde_cdd_ctx.allocator.strdup_fn = serde_ctx_strdup;
    g_serde_cdd_ctx.allocator.free_fn = serde_ctx_free;
    src = cdd_context_set_global(&g_serde_cdd_ctx);
    (void)src;
    jrc = cdd_json_set_allocation_functions(serde_cdd_malloc_cb,
                                            serde_cdd_free_cb);
    (void)jrc;
    hooked_after = SERDE_ATOMIC_ADD(&g_alloc_hooked, 1);
    (void)hooked_after;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Allocates `size` zero-initialized bytes through the tracked allocator.
 * @param[in] size Number of bytes to allocate (`0` allocates 1 byte).
 * @param[out] out_ptr Receives allocated zeroed memory block.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_calloc(size_t size,
                                                              void **out_ptr) {
  ocaml_serde_error_t irc = ocaml_serde_alloc_init();
  void *p;
  (void)irc;
  p = serde_cdd_malloc_cb(size);
  *out_ptr = p;
  return p != NULL ? OCAML_SERDE_OK : OCAML_SERDE_ERROR_MEMORY;
}

/**
 * @brief Frees a block previously allocated by `ocaml_serde_calloc` or
 * `serde_cdd_malloc_cb`.
 * @param[in] ptr Block to free (safe no-op if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_free(void *ptr) {
  serde_cdd_free_cb(ptr);
  return OCAML_SERDE_OK;
}

/**
 * @brief Duplicates `len` bytes into a tracked NUL-terminated `char *` string.
 * @param[in] src Source bytes (may be NULL when `len == 0`).
 * @param[in] len Byte count to copy.
 * @param[out] out_str Receives tracked NUL-terminated heap string.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_strdup_tracked_len(const char *src, size_t len, char **out_str) {
  void *raw = NULL;
  ocaml_serde_error_t rc = ocaml_serde_calloc(len + 1u, &raw);
  if (rc != OCAML_SERDE_OK) {
    *out_str = NULL;
    return rc;
  }
  if (len > 0u) {
    memcpy(raw, src, len);
  }
  ((char *)raw)[len] = '\0';
  *out_str = (char *)raw;
  return OCAML_SERDE_OK;
}

/**
 * @brief Duplicates a NUL-terminated string into a tracked `char *`.
 * @param[in] src Non-NULL NUL-terminated string.
 * @param[out] out_str Receives tracked NUL-terminated heap string.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_strdup_tracked(const char *src, char **out_str) {
  return ocaml_serde_strdup_tracked_len(src, strlen(src), out_str);
}

/**
 * @brief Allocates an untracked standard `malloc` NUL-terminated string for FFI
 * `char **` return slots while honoring deterministic OOM countdown.
 * @param[in] src Source bytes (may be NULL when `len == 0`).
 * @param[in] len Number of bytes to copy before NUL terminator.
 * @param[out] out_str Receives standard-`free`-compatible heap string.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_alloc_ffi_str_len(const char *src, size_t len, char **out_str) {
  int fail = 0;
  char *buf;
  ocaml_serde_error_t rc = serde_consume_oom_step(&fail);
  (void)rc;
  buf = fail ? NULL : (char *)malloc(len + 1u);
  if (buf == NULL) {
    *out_str = NULL;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  if (len > 0u) {
    memcpy(buf, src, len);
  }
  buf[len] = '\0';
  *out_str = buf;
  return OCAML_SERDE_OK;
}

/**
 * @brief Converts a `cdd_json` / `cdd_reflect` tracked heap string `cdd_str`
 * into an FFI standard-`free` heap string `*out_str`, freeing `cdd_str`
 * unconditionally.
 * @param[in] cdd_str Tracked string returned by `cdd_json_*` / `cdd_reflect_*`.
 * @param[out] out_str Receives standard-`free`-compatible heap string.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_MEMORY`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_handoff_cdd_str(char *cdd_str, char **out_str) {
  ocaml_serde_error_t rc =
      ocaml_serde_alloc_ffi_str_len(cdd_str, strlen(cdd_str), out_str);
  ocaml_serde_error_t frc = ocaml_serde_free(cdd_str);
  (void)frc;
  return rc;
}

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
    const uint8_t *src, size_t len, uint8_t **out_bytes, size_t *out_len) {
  int fail = 0;
  uint8_t *buf;
  ocaml_serde_error_t rc = serde_consume_oom_step(&fail);
  (void)rc;
  buf = fail ? NULL : (uint8_t *)malloc(len > 0u ? len : 1u);
  if (buf == NULL) {
    *out_bytes = NULL;
    *out_len = 0u;
    return OCAML_SERDE_ERROR_MEMORY;
  }
  if (len > 0u) {
    memcpy(buf, src, len);
  } else {
    buf[0] = 0u;
  }
  *out_bytes = buf;
  *out_len = len;
  return OCAML_SERDE_OK;
}

/**
 * @brief Schedules a deterministic allocation failure on the `step`-th future
 * allocation (`<= 0` disables fault injection).
 * @param[in] step 1-based countdown step at which allocation returns OOM.
 * @return `OCAML_SERDE_OK` on success.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_test_set_fail_alloc_at(int32_t step) {
  ocaml_serde_error_t rc = ocaml_serde_alloc_init();
  g_oom_triggered = 0;
  g_fail_alloc_countdown = step > 0 ? step : 0;
  return rc;
}

/**
 * @brief Returns `OCAML_SERDE_ERROR_MEMORY` if the deterministic OOM countdown
 * fired during the active call, or `fallback_err` otherwise.
 * @param[in] fallback_err Error code to return when OOM was not triggered.
 * @return `OCAML_SERDE_ERROR_MEMORY` or `fallback_err`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_oom_or_err(ocaml_serde_error_t fallback_err) {
  return SERDE_ATOMIC_LOAD(&g_oom_triggered) != 0 ? OCAML_SERDE_ERROR_MEMORY
                                                  : fallback_err;
}

/**
 * @brief Disables OOM fault injection and reports currently live internal heap
 * blocks allocated through the `ocaml-serde` / `cdd-c` tracked allocator.
 * @param[out] out_live_blocks Receives count of unfreed internal blocks.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_INVALID_ARGUMENT`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_test_reset_alloc(int64_t *out_live_blocks) {
  if (out_live_blocks == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  g_oom_triggered = 0;
  g_fail_alloc_countdown = 0;
  *out_live_blocks = SERDE_ATOMIC_LOAD(&g_live_blocks);
  return OCAML_SERDE_OK;
}

/**
 * @brief Frees a C heap string or byte buffer returned by an `ocaml-serde` FFI
 * serializer when called directly from C or `ctypes`.
 * @param[in] ptr Heap string/buffer pointer (safe no-op if NULL).
 * @return `OCAML_SERDE_OK`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t ocaml_serde_free_cstring(char *ptr) {
  if (ptr != NULL) {
    free(ptr);
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Queries the static semantic version string of `ocaml-serde`.
 * @param[out] out_ver Receives static NUL-terminated version string.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_INVALID_ARGUMENT`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_version(const char **out_ver) {
  if (out_ver == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  *out_ver = OCAML_SERDE_VERSION_STR;
  return OCAML_SERDE_OK;
}

/**
 * @brief Converts an `ocaml_serde_error_t` code into a static NUL-terminated
 * descriptive string.
 * @param[in] err Error code to describe.
 * @param[out] out_str Receives a non-NULL static NUL-terminated description.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_INVALID_ARGUMENT`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_error_to_string(ocaml_serde_error_t err, const char **out_str) {
  if (out_str == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  switch (err) {
  case OCAML_SERDE_OK:
    *out_str = "ok";
    break;
  case OCAML_SERDE_ERROR_MEMORY:
    *out_str = "out of memory";
    break;
  case OCAML_SERDE_ERROR_INVALID_ARGUMENT:
    *out_str = "invalid argument";
    break;
  case OCAML_SERDE_ERROR_IO:
    *out_str = "input/output error";
    break;
  case OCAML_SERDE_ERROR_SYSTEM:
    *out_str = "system error";
    break;
  case OCAML_SERDE_ERROR_NOT_FOUND:
    *out_str = "not found";
    break;
  case OCAML_SERDE_ERROR_PARSE:
    *out_str = "parse error";
    break;
  case OCAML_SERDE_ERROR_NOT_SUPPORTED:
    *out_str = "operation not supported";
    break;
  case OCAML_SERDE_ERROR_TYPE_MISMATCH:
    *out_str = "type mismatch";
    break;
  case OCAML_SERDE_ERROR_MISSING_FIELD:
    *out_str = "missing required field";
    break;
  case OCAML_SERDE_ERROR_UNKNOWN_FIELD:
    *out_str = "unknown field";
    break;
  case OCAML_SERDE_ERROR_UNKNOWN_VARIANT:
    *out_str = "unknown enum variant";
    break;
  case OCAML_SERDE_ERROR_SKIPPED_VARIANT:
    *out_str = "skipped enum variant";
    break;
  case OCAML_SERDE_ERROR_OUT_OF_BOUNDS:
    *out_str = "index out of bounds";
    break;
  case OCAML_SERDE_ERROR_NUMERIC_OVERFLOW:
    *out_str = "numeric overflow or non-finite float";
    break;
  case OCAML_SERDE_ERROR_CONSTRAINT_VIOLATION:
    *out_str = "field constraint violation";
    break;
  case OCAML_SERDE_ERROR_DUPLICATE_KEY:
    *out_str = "duplicate object key";
    break;
  case OCAML_SERDE_ERROR_MAX_DEPTH:
    *out_str = "maximum nesting depth exceeded";
    break;
  case OCAML_SERDE_ERROR_SCHEMA_VALIDATION:
    *out_str = "JSON Schema validation failed";
    break;
  case OCAML_SERDE_ERROR_PATCH_TEST_FAILED:
    *out_str = "JSON Patch test assertion failed";
    break;
  case OCAML_SERDE_ERROR_SQL_SYNTAX:
    *out_str = "SQL syntax error";
    break;
  case OCAML_SERDE_ERROR_SQL_CARDINALITY:
    *out_str = "SQL single-row cardinality mismatch";
    break;
  case OCAML_SERDE_ERROR_CLOSED_HANDLE:
    *out_str = "closed or null handle";
    break;
  case OCAML_SERDE_ERROR_INVALIDATED_HANDLE:
    *out_str = "handle invalidated by parent mutation";
    break;
  case OCAML_SERDE_ERROR_BORROWED_IMMUTABLE:
    *out_str = "cannot mutate immutable borrowed handle";
    break;
  case OCAML_SERDE_ERROR_BUFFER_TOO_SMALL:
    *out_str = "destination buffer too small";
    break;
  default:
    *out_str = "unrecognized error code";
    break;
  }
  return OCAML_SERDE_OK;
}

/**
 * @brief Maps an upstream `cdd_c_error_t` integer status code into the
 * corresponding `ocaml_serde_error_t` enumerator.
 * @param[in] cdd_err Upstream `cdd-c` status code (`0` = `CDD_C_SUCCESS`).
 * @param[out] out_err Receives the translated `ocaml_serde_error_t` code.
 * @return `OCAML_SERDE_OK` on success, or `OCAML_SERDE_ERROR_INVALID_ARGUMENT`.
 */
OCAML_SERDE_NO_DISCARD ocaml_serde_error_t
ocaml_serde_error_from_cdd(int cdd_err, ocaml_serde_error_t *out_err) {
  if (out_err == NULL) {
    return OCAML_SERDE_ERROR_INVALID_ARGUMENT;
  }
  switch (cdd_err) {
  case CDD_C_SUCCESS:
    *out_err = OCAML_SERDE_OK;
    break;
  case CDD_C_ERROR_MEMORY:
    *out_err = OCAML_SERDE_ERROR_MEMORY;
    break;
  case CDD_C_ERROR_INVALID_ARGUMENT:
    *out_err = OCAML_SERDE_ERROR_INVALID_ARGUMENT;
    break;
  case CDD_C_ERROR_IO:
    *out_err = OCAML_SERDE_ERROR_IO;
    break;
  case CDD_C_ERROR_SYSTEM:
    *out_err = OCAML_SERDE_ERROR_SYSTEM;
    break;
  case CDD_C_ERROR_NOT_FOUND:
    *out_err = OCAML_SERDE_ERROR_NOT_FOUND;
    break;
  case CDD_C_ERROR_PARSE:
    *out_err = OCAML_SERDE_ERROR_PARSE;
    break;
  default:
    *out_err = OCAML_SERDE_ERROR_NOT_SUPPORTED;
    break;
  }
  return OCAML_SERDE_OK;
}
