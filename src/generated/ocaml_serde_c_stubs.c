/**
 * @file ocaml_serde_c_native_stubs.c
 * @brief Auto-generated OCaml 5.5 C runtime stubs for ocaml_serde_c.
 */

/* clang-format off */
#include <errno.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>
#include "ocaml_serde_ffi.h"

#if !defined(CDD_OCAML_STUB_STANDALONE)
#ifndef CAML_NAME_SPACE
/** @brief Restrict OCaml headers to prefixed namespace. */
#define CAML_NAME_SPACE
#endif
#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/custom.h>
#include <caml/threads.h>
#include <caml/bigarray.h>
#else
typedef long value;
typedef long intnat;
typedef unsigned long uintnat;
typedef unsigned long mlsize_t;
#define Val_unit ((value)1)
#define Val_long(x) ((value)((long)(((unsigned long)(long)(x) << 1) + 1u)))
#define Long_val(x) ((long)((x) >> 1))
#define Val_bool(x) ((x) ? (value)3 : (value)1)
#define Bool_val(x) ((x) != (value)1)
#define Int32_val(x) ((int32_t)Long_val(x))
#define Int64_val(x) ((int64_t)Long_val(x))
#define Nativeint_val(x) ((intnat)Long_val(x))
#define Double_val(x) ((double)Long_val(x))
#define String_val(x) ((const char *)(x))
#define Bytes_val(x) ((unsigned char *)(x))
#define Caml_ba_data_val(x) ((void *)(x))
#define caml_string_length(x) strlen((const char *)(x))
#define Data_custom_val(x) ((void *)(x))
#define Field(x, i) (((value *)(x))[i])
#define Store_field(b, i, v) (((value *)(b))[i] = (v))
#define CAMLparam0() int _caml_f0 = 0
#define CAMLparam1(a) int _caml_f0 = (int)(a)
#define CAMLparam2(a,b) int _caml_f0 = (int)((a)+(b))
#define CAMLparam3(a,b,c) int _caml_f0 = (int)((a)+(b)+(c))
#define CAMLparam4(a,b,c,d) int _caml_f0 = (int)((a)+(b)+(c)+(d))
#define CAMLparam5(a,b,c,d,e) int _caml_f0 = (int)((a)+(b)+(c)+(d)+(e))
#if defined(__GNUC__) || defined(__clang__)
#define CDD_CAMLP_UNUSED __attribute__((__unused__))
#else
#define CDD_CAMLP_UNUSED
#endif
#define CAMLxparam1(a) CDD_CAMLP_UNUSED int _caml_xp1_##a = (int)(a)
#define CAMLxparam2(a,b) CDD_CAMLP_UNUSED int _caml_xp2_##a = (int)((a)+(b))
#define CAMLxparam3(a,b,c) CDD_CAMLP_UNUSED int _caml_xp3_##a = (int)((a)+(b)+(c))
#define CAMLxparam4(a,b,c,d) CDD_CAMLP_UNUSED int _caml_xp4_##a = (int)((a)+(b)+(c)+(d))
#define CAMLxparam5(a,b,c,d,e) CDD_CAMLP_UNUSED int _caml_xp5_##a = (int)((a)+(b)+(c)+(d)+(e))
#define CAMLlocal1(a) value a = 0
#define CAMLlocal2(a,b) value a = 0, b = 0
#define CAMLlocal3(a,b,c) value a = 0, b = 0, c = 0
#define CAMLlocal4(a,b,c,d) value a = 0, b = 0, c = 0, d = 0
#define CAMLreturn(x) return ((void)_caml_f0, (x))
#define caml_release_runtime_system() (void)0
#define caml_acquire_runtime_system() (void)0
/** @brief Standalone OCaml custom_operations table. */
struct custom_operations {
  const char *identifier; /**< Custom block identifier. */
  void (*finalize)(value v); /**< Finalizer callback. */
  int (*compare)(value v1, value v2); /**< Structural comparator. */
  intnat (*hash)(value v); /**< Hash callback. */
  void (*serialize)(value v, uintnat *b32, uintnat *b64); /**< Serializer. */
  uintnat (*deserialize)(void *dst); /**< Deserializer. */
  int (*compare_ext)(value v1, value v2); /**< External comparator. */
  const void *fixed_length; /**< Fixed length descriptor. */
};
#define custom_serialize_default NULL
#define custom_deserialize_default NULL
#define custom_compare_ext_default NULL
#define custom_fixed_length_default NULL
#define caml_alloc(w, tag) ((void)(tag), (value)calloc((w) + 1u, sizeof(value)))
#define caml_alloc_tuple(w) caml_alloc((w), 0)
#define caml_copy_int32(x) Val_long(x)
#define caml_copy_int64(x) Val_long((long)(x))
#define caml_copy_nativeint(x) Val_long(x)
#define caml_copy_double(x) Val_long((long)(x))
#define caml_copy_string(s) ((void)(s), Val_unit)
#define caml_alloc_initialized_string(n, p) ((void)(n), (void)(p), Val_unit)
#define caml_alloc_custom_mem(ops, sz, mem) ((void)(ops), (void)(mem), (value)calloc(1u, (sz) + 1u))
#endif
#ifndef CDD_OCAML_MALLOC
/** @brief Overridable C heap allocator macro for FFI stubs. */
#define CDD_OCAML_MALLOC(sz) malloc(sz)
#endif
#ifndef CDD_OCAML_FREE_HEAP
/** @brief Overridable C heap deallocator macro for FFI stubs. */
#define CDD_OCAML_FREE_HEAP(p) free(p)
#endif
/* clang-format on */

/** @brief Boxed OCaml custom-block cell for `struct ocaml_serde_node`. */
struct cdd_wrap_ocaml_serde_node {
  struct ocaml_serde_node *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct ocaml_serde_node` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_ocaml_serde_node(value v) {
  struct cdd_wrap_ocaml_serde_node *w = (struct cdd_wrap_ocaml_serde_node *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)ocaml_serde_node_close(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct ocaml_serde_node` custom blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_ocaml_serde_node(value v1, value v2) {
  const struct cdd_wrap_ocaml_serde_node *a = (const struct cdd_wrap_ocaml_serde_node *)Data_custom_val(v1);
  const struct cdd_wrap_ocaml_serde_node *b = (const struct cdd_wrap_ocaml_serde_node *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct ocaml_serde_node` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_ocaml_serde_node(value v) {
  const struct cdd_wrap_ocaml_serde_node *w = (const struct cdd_wrap_ocaml_serde_node *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct ocaml_serde_node`. */
static struct custom_operations cdd_ops_ocaml_serde_node = {
  "cdd_ocaml.ocaml_serde_node",
  cdd_finalize_ocaml_serde_node,
  cdd_compare_ocaml_serde_node,
  cdd_hash_ocaml_serde_node,
  custom_serialize_default,
  custom_deserialize_default,
  custom_compare_ext_default,
  custom_fixed_length_default
};

/**
 * @brief Boxes a `struct ocaml_serde_node *` pointer into an OCaml custom block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_ocaml_serde_node(struct ocaml_serde_node *p) {
  value v = caml_alloc_custom_mem(&cdd_ops_ocaml_serde_node, sizeof(struct cdd_wrap_ocaml_serde_node), 64u);
  struct cdd_wrap_ocaml_serde_node *w = (struct cdd_wrap_ocaml_serde_node *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct ocaml_serde_node *` pointer from an OCaml custom block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct ocaml_serde_node *cdd_unbox_ocaml_serde_node(value v) {
  struct cdd_wrap_ocaml_serde_node *w = (struct cdd_wrap_ocaml_serde_node *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_node_of_ptr(value v);
#endif
/**
 * @brief Wraps a raw C pointer into boxed handle `ocaml_serde_node`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_ocaml_serde_node_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_ocaml_serde_node((struct ocaml_serde_node *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_node_to_ptr(value v);
#endif
/**
 * @brief Extracts the raw C pointer from boxed handle `ocaml_serde_node`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_ocaml_serde_node_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_ocaml_serde_node(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_node_is_valid(value v);
#endif
/**
 * @brief Checks whether boxed handle `ocaml_serde_node` still wraps a non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
value cdd_ocaml_ocaml_serde_node_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_ocaml_serde_node(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct ocaml_serde_obj`. */
struct cdd_wrap_ocaml_serde_obj {
  struct ocaml_serde_obj *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct ocaml_serde_obj` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_ocaml_serde_obj(value v) {
  struct cdd_wrap_ocaml_serde_obj *w = (struct cdd_wrap_ocaml_serde_obj *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)ocaml_serde_obj_close(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct ocaml_serde_obj` custom blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_ocaml_serde_obj(value v1, value v2) {
  const struct cdd_wrap_ocaml_serde_obj *a = (const struct cdd_wrap_ocaml_serde_obj *)Data_custom_val(v1);
  const struct cdd_wrap_ocaml_serde_obj *b = (const struct cdd_wrap_ocaml_serde_obj *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct ocaml_serde_obj` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_ocaml_serde_obj(value v) {
  const struct cdd_wrap_ocaml_serde_obj *w = (const struct cdd_wrap_ocaml_serde_obj *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct ocaml_serde_obj`. */
static struct custom_operations cdd_ops_ocaml_serde_obj = {
  "cdd_ocaml.ocaml_serde_obj",
  cdd_finalize_ocaml_serde_obj,
  cdd_compare_ocaml_serde_obj,
  cdd_hash_ocaml_serde_obj,
  custom_serialize_default,
  custom_deserialize_default,
  custom_compare_ext_default,
  custom_fixed_length_default
};

/**
 * @brief Boxes a `struct ocaml_serde_obj *` pointer into an OCaml custom block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_ocaml_serde_obj(struct ocaml_serde_obj *p) {
  value v = caml_alloc_custom_mem(&cdd_ops_ocaml_serde_obj, sizeof(struct cdd_wrap_ocaml_serde_obj), 64u);
  struct cdd_wrap_ocaml_serde_obj *w = (struct cdd_wrap_ocaml_serde_obj *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct ocaml_serde_obj *` pointer from an OCaml custom block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct ocaml_serde_obj *cdd_unbox_ocaml_serde_obj(value v) {
  struct cdd_wrap_ocaml_serde_obj *w = (struct cdd_wrap_ocaml_serde_obj *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_obj_of_ptr(value v);
#endif
/**
 * @brief Wraps a raw C pointer into boxed handle `ocaml_serde_obj`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_ocaml_serde_obj_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_ocaml_serde_obj((struct ocaml_serde_obj *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_obj_to_ptr(value v);
#endif
/**
 * @brief Extracts the raw C pointer from boxed handle `ocaml_serde_obj`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_ocaml_serde_obj_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_ocaml_serde_obj(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_obj_is_valid(value v);
#endif
/**
 * @brief Checks whether boxed handle `ocaml_serde_obj` still wraps a non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
value cdd_ocaml_ocaml_serde_obj_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_ocaml_serde_obj(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct ocaml_serde_arr`. */
struct cdd_wrap_ocaml_serde_arr {
  struct ocaml_serde_arr *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct ocaml_serde_arr` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_ocaml_serde_arr(value v) {
  struct cdd_wrap_ocaml_serde_arr *w = (struct cdd_wrap_ocaml_serde_arr *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)ocaml_serde_arr_close(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct ocaml_serde_arr` custom blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_ocaml_serde_arr(value v1, value v2) {
  const struct cdd_wrap_ocaml_serde_arr *a = (const struct cdd_wrap_ocaml_serde_arr *)Data_custom_val(v1);
  const struct cdd_wrap_ocaml_serde_arr *b = (const struct cdd_wrap_ocaml_serde_arr *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct ocaml_serde_arr` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_ocaml_serde_arr(value v) {
  const struct cdd_wrap_ocaml_serde_arr *w = (const struct cdd_wrap_ocaml_serde_arr *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct ocaml_serde_arr`. */
static struct custom_operations cdd_ops_ocaml_serde_arr = {
  "cdd_ocaml.ocaml_serde_arr",
  cdd_finalize_ocaml_serde_arr,
  cdd_compare_ocaml_serde_arr,
  cdd_hash_ocaml_serde_arr,
  custom_serialize_default,
  custom_deserialize_default,
  custom_compare_ext_default,
  custom_fixed_length_default
};

/**
 * @brief Boxes a `struct ocaml_serde_arr *` pointer into an OCaml custom block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_ocaml_serde_arr(struct ocaml_serde_arr *p) {
  value v = caml_alloc_custom_mem(&cdd_ops_ocaml_serde_arr, sizeof(struct cdd_wrap_ocaml_serde_arr), 64u);
  struct cdd_wrap_ocaml_serde_arr *w = (struct cdd_wrap_ocaml_serde_arr *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct ocaml_serde_arr *` pointer from an OCaml custom block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct ocaml_serde_arr *cdd_unbox_ocaml_serde_arr(value v) {
  struct cdd_wrap_ocaml_serde_arr *w = (struct cdd_wrap_ocaml_serde_arr *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_arr_of_ptr(value v);
#endif
/**
 * @brief Wraps a raw C pointer into boxed handle `ocaml_serde_arr`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_ocaml_serde_arr_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_ocaml_serde_arr((struct ocaml_serde_arr *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_arr_to_ptr(value v);
#endif
/**
 * @brief Extracts the raw C pointer from boxed handle `ocaml_serde_arr`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_ocaml_serde_arr_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_ocaml_serde_arr(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_arr_is_valid(value v);
#endif
/**
 * @brief Checks whether boxed handle `ocaml_serde_arr` still wraps a non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
value cdd_ocaml_ocaml_serde_arr_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_ocaml_serde_arr(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct ocaml_serde_push`. */
struct cdd_wrap_ocaml_serde_push {
  struct ocaml_serde_push *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct ocaml_serde_push` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_ocaml_serde_push(value v) {
  struct cdd_wrap_ocaml_serde_push *w = (struct cdd_wrap_ocaml_serde_push *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)ocaml_serde_push_close(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct ocaml_serde_push` custom blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_ocaml_serde_push(value v1, value v2) {
  const struct cdd_wrap_ocaml_serde_push *a = (const struct cdd_wrap_ocaml_serde_push *)Data_custom_val(v1);
  const struct cdd_wrap_ocaml_serde_push *b = (const struct cdd_wrap_ocaml_serde_push *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct ocaml_serde_push` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_ocaml_serde_push(value v) {
  const struct cdd_wrap_ocaml_serde_push *w = (const struct cdd_wrap_ocaml_serde_push *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct ocaml_serde_push`. */
static struct custom_operations cdd_ops_ocaml_serde_push = {
  "cdd_ocaml.ocaml_serde_push",
  cdd_finalize_ocaml_serde_push,
  cdd_compare_ocaml_serde_push,
  cdd_hash_ocaml_serde_push,
  custom_serialize_default,
  custom_deserialize_default,
  custom_compare_ext_default,
  custom_fixed_length_default
};

/**
 * @brief Boxes a `struct ocaml_serde_push *` pointer into an OCaml custom block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_ocaml_serde_push(struct ocaml_serde_push *p) {
  value v = caml_alloc_custom_mem(&cdd_ops_ocaml_serde_push, sizeof(struct cdd_wrap_ocaml_serde_push), 64u);
  struct cdd_wrap_ocaml_serde_push *w = (struct cdd_wrap_ocaml_serde_push *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct ocaml_serde_push *` pointer from an OCaml custom block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct ocaml_serde_push *cdd_unbox_ocaml_serde_push(value v) {
  struct cdd_wrap_ocaml_serde_push *w = (struct cdd_wrap_ocaml_serde_push *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_push_of_ptr(value v);
#endif
/**
 * @brief Wraps a raw C pointer into boxed handle `ocaml_serde_push`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_ocaml_serde_push_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_ocaml_serde_push((struct ocaml_serde_push *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_push_to_ptr(value v);
#endif
/**
 * @brief Extracts the raw C pointer from boxed handle `ocaml_serde_push`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_ocaml_serde_push_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_ocaml_serde_push(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_push_is_valid(value v);
#endif
/**
 * @brief Checks whether boxed handle `ocaml_serde_push` still wraps a non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
value cdd_ocaml_ocaml_serde_push_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_ocaml_serde_push(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct ocaml_serde_enum_meta`. */
struct cdd_wrap_ocaml_serde_enum_meta {
  struct ocaml_serde_enum_meta *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct ocaml_serde_enum_meta` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_ocaml_serde_enum_meta(value v) {
  struct cdd_wrap_ocaml_serde_enum_meta *w = (struct cdd_wrap_ocaml_serde_enum_meta *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)ocaml_serde_enum_meta_close(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct ocaml_serde_enum_meta` custom blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_ocaml_serde_enum_meta(value v1, value v2) {
  const struct cdd_wrap_ocaml_serde_enum_meta *a = (const struct cdd_wrap_ocaml_serde_enum_meta *)Data_custom_val(v1);
  const struct cdd_wrap_ocaml_serde_enum_meta *b = (const struct cdd_wrap_ocaml_serde_enum_meta *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct ocaml_serde_enum_meta` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_ocaml_serde_enum_meta(value v) {
  const struct cdd_wrap_ocaml_serde_enum_meta *w = (const struct cdd_wrap_ocaml_serde_enum_meta *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct ocaml_serde_enum_meta`. */
static struct custom_operations cdd_ops_ocaml_serde_enum_meta = {
  "cdd_ocaml.ocaml_serde_enum_meta",
  cdd_finalize_ocaml_serde_enum_meta,
  cdd_compare_ocaml_serde_enum_meta,
  cdd_hash_ocaml_serde_enum_meta,
  custom_serialize_default,
  custom_deserialize_default,
  custom_compare_ext_default,
  custom_fixed_length_default
};

/**
 * @brief Boxes a `struct ocaml_serde_enum_meta *` pointer into an OCaml custom block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_ocaml_serde_enum_meta(struct ocaml_serde_enum_meta *p) {
  value v = caml_alloc_custom_mem(&cdd_ops_ocaml_serde_enum_meta, sizeof(struct cdd_wrap_ocaml_serde_enum_meta), 64u);
  struct cdd_wrap_ocaml_serde_enum_meta *w = (struct cdd_wrap_ocaml_serde_enum_meta *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct ocaml_serde_enum_meta *` pointer from an OCaml custom block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct ocaml_serde_enum_meta *cdd_unbox_ocaml_serde_enum_meta(value v) {
  struct cdd_wrap_ocaml_serde_enum_meta *w = (struct cdd_wrap_ocaml_serde_enum_meta *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_enum_meta_of_ptr(value v);
#endif
/**
 * @brief Wraps a raw C pointer into boxed handle `ocaml_serde_enum_meta`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_ocaml_serde_enum_meta_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_ocaml_serde_enum_meta((struct ocaml_serde_enum_meta *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_enum_meta_to_ptr(value v);
#endif
/**
 * @brief Extracts the raw C pointer from boxed handle `ocaml_serde_enum_meta`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_ocaml_serde_enum_meta_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_ocaml_serde_enum_meta(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_enum_meta_is_valid(value v);
#endif
/**
 * @brief Checks whether boxed handle `ocaml_serde_enum_meta` still wraps a non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
value cdd_ocaml_ocaml_serde_enum_meta_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_ocaml_serde_enum_meta(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct ocaml_serde_type_meta`. */
struct cdd_wrap_ocaml_serde_type_meta {
  struct ocaml_serde_type_meta *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct ocaml_serde_type_meta` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_ocaml_serde_type_meta(value v) {
  struct cdd_wrap_ocaml_serde_type_meta *w = (struct cdd_wrap_ocaml_serde_type_meta *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)ocaml_serde_type_meta_close(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct ocaml_serde_type_meta` custom blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_ocaml_serde_type_meta(value v1, value v2) {
  const struct cdd_wrap_ocaml_serde_type_meta *a = (const struct cdd_wrap_ocaml_serde_type_meta *)Data_custom_val(v1);
  const struct cdd_wrap_ocaml_serde_type_meta *b = (const struct cdd_wrap_ocaml_serde_type_meta *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct ocaml_serde_type_meta` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_ocaml_serde_type_meta(value v) {
  const struct cdd_wrap_ocaml_serde_type_meta *w = (const struct cdd_wrap_ocaml_serde_type_meta *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct ocaml_serde_type_meta`. */
static struct custom_operations cdd_ops_ocaml_serde_type_meta = {
  "cdd_ocaml.ocaml_serde_type_meta",
  cdd_finalize_ocaml_serde_type_meta,
  cdd_compare_ocaml_serde_type_meta,
  cdd_hash_ocaml_serde_type_meta,
  custom_serialize_default,
  custom_deserialize_default,
  custom_compare_ext_default,
  custom_fixed_length_default
};

/**
 * @brief Boxes a `struct ocaml_serde_type_meta *` pointer into an OCaml custom block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_ocaml_serde_type_meta(struct ocaml_serde_type_meta *p) {
  value v = caml_alloc_custom_mem(&cdd_ops_ocaml_serde_type_meta, sizeof(struct cdd_wrap_ocaml_serde_type_meta), 64u);
  struct cdd_wrap_ocaml_serde_type_meta *w = (struct cdd_wrap_ocaml_serde_type_meta *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct ocaml_serde_type_meta *` pointer from an OCaml custom block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct ocaml_serde_type_meta *cdd_unbox_ocaml_serde_type_meta(value v) {
  struct cdd_wrap_ocaml_serde_type_meta *w = (struct cdd_wrap_ocaml_serde_type_meta *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_type_meta_of_ptr(value v);
#endif
/**
 * @brief Wraps a raw C pointer into boxed handle `ocaml_serde_type_meta`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_ocaml_serde_type_meta_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_ocaml_serde_type_meta((struct ocaml_serde_type_meta *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_type_meta_to_ptr(value v);
#endif
/**
 * @brief Extracts the raw C pointer from boxed handle `ocaml_serde_type_meta`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_ocaml_serde_type_meta_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_ocaml_serde_type_meta(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_type_meta_is_valid(value v);
#endif
/**
 * @brief Checks whether boxed handle `ocaml_serde_type_meta` still wraps a non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
value cdd_ocaml_ocaml_serde_type_meta_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_ocaml_serde_type_meta(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct ocaml_serde_c_inst`. */
struct cdd_wrap_ocaml_serde_c_inst {
  struct ocaml_serde_c_inst *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct ocaml_serde_c_inst` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_ocaml_serde_c_inst(value v) {
  struct cdd_wrap_ocaml_serde_c_inst *w = (struct cdd_wrap_ocaml_serde_c_inst *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)ocaml_serde_c_inst_close(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct ocaml_serde_c_inst` custom blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_ocaml_serde_c_inst(value v1, value v2) {
  const struct cdd_wrap_ocaml_serde_c_inst *a = (const struct cdd_wrap_ocaml_serde_c_inst *)Data_custom_val(v1);
  const struct cdd_wrap_ocaml_serde_c_inst *b = (const struct cdd_wrap_ocaml_serde_c_inst *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct ocaml_serde_c_inst` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_ocaml_serde_c_inst(value v) {
  const struct cdd_wrap_ocaml_serde_c_inst *w = (const struct cdd_wrap_ocaml_serde_c_inst *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct ocaml_serde_c_inst`. */
static struct custom_operations cdd_ops_ocaml_serde_c_inst = {
  "cdd_ocaml.ocaml_serde_c_inst",
  cdd_finalize_ocaml_serde_c_inst,
  cdd_compare_ocaml_serde_c_inst,
  cdd_hash_ocaml_serde_c_inst,
  custom_serialize_default,
  custom_deserialize_default,
  custom_compare_ext_default,
  custom_fixed_length_default
};

/**
 * @brief Boxes a `struct ocaml_serde_c_inst *` pointer into an OCaml custom block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_ocaml_serde_c_inst(struct ocaml_serde_c_inst *p) {
  value v = caml_alloc_custom_mem(&cdd_ops_ocaml_serde_c_inst, sizeof(struct cdd_wrap_ocaml_serde_c_inst), 64u);
  struct cdd_wrap_ocaml_serde_c_inst *w = (struct cdd_wrap_ocaml_serde_c_inst *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct ocaml_serde_c_inst *` pointer from an OCaml custom block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct ocaml_serde_c_inst *cdd_unbox_ocaml_serde_c_inst(value v) {
  struct cdd_wrap_ocaml_serde_c_inst *w = (struct cdd_wrap_ocaml_serde_c_inst *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_c_inst_of_ptr(value v);
#endif
/**
 * @brief Wraps a raw C pointer into boxed handle `ocaml_serde_c_inst`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_ocaml_serde_c_inst_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_ocaml_serde_c_inst((struct ocaml_serde_c_inst *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_c_inst_to_ptr(value v);
#endif
/**
 * @brief Extracts the raw C pointer from boxed handle `ocaml_serde_c_inst`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_ocaml_serde_c_inst_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_ocaml_serde_c_inst(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_c_inst_is_valid(value v);
#endif
/**
 * @brief Checks whether boxed handle `ocaml_serde_c_inst` still wraps a non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
value cdd_ocaml_ocaml_serde_c_inst_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_ocaml_serde_c_inst(v) != NULL));
}

/** @brief Boxed OCaml custom-block cell for `struct ocaml_serde_sql_buf`. */
struct cdd_wrap_ocaml_serde_sql_buf {
  struct ocaml_serde_sql_buf *ptr; /**< Underlying C handle pointer (NULL when closed) */
};

/**
 * @brief GC finalizer for `struct ocaml_serde_sql_buf` custom blocks.
 * @param v OCaml custom block value.
 */
static void cdd_finalize_ocaml_serde_sql_buf(value v) {
  struct cdd_wrap_ocaml_serde_sql_buf *w = (struct cdd_wrap_ocaml_serde_sql_buf *)Data_custom_val(v);
  if (w->ptr != NULL) {
    (void)ocaml_serde_sql_buf_close(w->ptr);
    w->ptr = NULL;
  }
}

/**
 * @brief Pointer-identity comparator for `struct ocaml_serde_sql_buf` custom blocks.
 * @param v1 First custom block.
 * @param v2 Second custom block.
 * @return -1, 0, or 1.
 */
static int cdd_compare_ocaml_serde_sql_buf(value v1, value v2) {
  const struct cdd_wrap_ocaml_serde_sql_buf *a = (const struct cdd_wrap_ocaml_serde_sql_buf *)Data_custom_val(v1);
  const struct cdd_wrap_ocaml_serde_sql_buf *b = (const struct cdd_wrap_ocaml_serde_sql_buf *)Data_custom_val(v2);
  const void *pa = (const void *)a->ptr;
  const void *pb = (const void *)b->ptr;
  return (pa > pb) - (pa < pb);
}

/**
 * @brief Address hash callback for `struct ocaml_serde_sql_buf` custom blocks.
 * @param v Custom block value.
 * @return Address-derived integer hash.
 */
static intnat cdd_hash_ocaml_serde_sql_buf(value v) {
  const struct cdd_wrap_ocaml_serde_sql_buf *w = (const struct cdd_wrap_ocaml_serde_sql_buf *)Data_custom_val(v);
  return (intnat)(size_t)w->ptr;
}

/** @brief OCaml custom-block operations table for `struct ocaml_serde_sql_buf`. */
static struct custom_operations cdd_ops_ocaml_serde_sql_buf = {
  "cdd_ocaml.ocaml_serde_sql_buf",
  cdd_finalize_ocaml_serde_sql_buf,
  cdd_compare_ocaml_serde_sql_buf,
  cdd_hash_ocaml_serde_sql_buf,
  custom_serialize_default,
  custom_deserialize_default,
  custom_compare_ext_default,
  custom_fixed_length_default
};

/**
 * @brief Boxes a `struct ocaml_serde_sql_buf *` pointer into an OCaml custom block.
 * @param p C handle pointer to wrap.
 * @return Newly allocated OCaml custom block.
 */
static value cdd_box_ocaml_serde_sql_buf(struct ocaml_serde_sql_buf *p) {
  value v = caml_alloc_custom_mem(&cdd_ops_ocaml_serde_sql_buf, sizeof(struct cdd_wrap_ocaml_serde_sql_buf), 64u);
  struct cdd_wrap_ocaml_serde_sql_buf *w = (struct cdd_wrap_ocaml_serde_sql_buf *)Data_custom_val(v);
  w->ptr = p;
  return v;
}

/**
 * @brief Unboxes a `struct ocaml_serde_sql_buf *` pointer from an OCaml custom block.
 * @param v OCaml custom block value.
 * @return Underlying C pointer (or NULL if already closed).
 */
static struct ocaml_serde_sql_buf *cdd_unbox_ocaml_serde_sql_buf(value v) {
  struct cdd_wrap_ocaml_serde_sql_buf *w = (struct cdd_wrap_ocaml_serde_sql_buf *)Data_custom_val(v);
  return w->ptr;
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_sql_buf_of_ptr(value v);
#endif
/**
 * @brief Wraps a raw C pointer into boxed handle `ocaml_serde_sql_buf`.
 * @param v OCaml `nativeint` pointer address.
 * @return Newly allocated OCaml custom block.
 */
value cdd_ocaml_ocaml_serde_sql_buf_of_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(cdd_box_ocaml_serde_sql_buf((struct ocaml_serde_sql_buf *)Nativeint_val(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_sql_buf_to_ptr(value v);
#endif
/**
 * @brief Extracts the raw C pointer from boxed handle `ocaml_serde_sql_buf`.
 * @param v OCaml custom block value.
 * @return Boxed OCaml `nativeint` pointer address.
 */
value cdd_ocaml_ocaml_serde_sql_buf_to_ptr(value v) {
  CAMLparam1(v);
  CAMLreturn(caml_copy_nativeint((intnat)cdd_unbox_ocaml_serde_sql_buf(v)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_ocaml_serde_sql_buf_is_valid(value v);
#endif
/**
 * @brief Checks whether boxed handle `ocaml_serde_sql_buf` still wraps a non-NULL C pointer.
 * @param v OCaml custom block value.
 * @return `Val_bool(1)` when non-NULL, else `Val_bool(0)`.
 */
value cdd_ocaml_ocaml_serde_sql_buf_is_valid(value v) {
  CAMLparam1(v);
  CAMLreturn(Val_bool(cdd_unbox_ocaml_serde_sql_buf(v) != NULL));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_ocaml_serde_i128_pod(value _unit);
#endif
/**
 * @brief Returns `sizeof(struct ocaml_serde_i128_pod)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_ocaml_serde_i128_pod(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct ocaml_serde_i128_pod)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_i128_pod_i128_low(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_i128_pod, i128_low)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_i128_pod_i128_low(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_i128_pod, i128_low)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_i128_pod_i128_high(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_i128_pod, i128_high)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_i128_pod_i128_high(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_i128_pod, i128_high)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_ocaml_serde_u128_pod(value _unit);
#endif
/**
 * @brief Returns `sizeof(struct ocaml_serde_u128_pod)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_ocaml_serde_u128_pod(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct ocaml_serde_u128_pod)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_u128_pod_u128_low(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_u128_pod, u128_low)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_u128_pod_u128_low(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_u128_pod, u128_low)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_u128_pod_u128_high(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_u128_pod, u128_high)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_u128_pod_u128_high(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_u128_pod, u128_high)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_ocaml_serde_loc_pod(value _unit);
#endif
/**
 * @brief Returns `sizeof(struct ocaml_serde_loc_pod)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_ocaml_serde_loc_pod(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct ocaml_serde_loc_pod)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_loc_pod_loc_line(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_loc_pod, loc_line)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_loc_pod_loc_line(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_loc_pod, loc_line)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_loc_pod_loc_column(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_loc_pod, loc_column)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_loc_pod_loc_column(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_loc_pod, loc_column)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_loc_pod_loc_byte_offset(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_loc_pod, loc_byte_offset)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_loc_pod_loc_byte_offset(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_loc_pod, loc_byte_offset)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_ocaml_serde_parse_opts_pod(value _unit);
#endif
/**
 * @brief Returns `sizeof(struct ocaml_serde_parse_opts_pod)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_ocaml_serde_parse_opts_pod(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct ocaml_serde_parse_opts_pod)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_allow_comments(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_parse_opts_pod, po_allow_comments)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_allow_comments(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_parse_opts_pod, po_allow_comments)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_allow_trailing_commas(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_parse_opts_pod, po_allow_trailing_commas)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_allow_trailing_commas(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_parse_opts_pod, po_allow_trailing_commas)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_reject_duplicate_keys(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_parse_opts_pod, po_reject_duplicate_keys)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_reject_duplicate_keys(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_parse_opts_pod, po_reject_duplicate_keys)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_max_depth(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_parse_opts_pod, po_max_depth)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_parse_opts_pod_po_max_depth(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_parse_opts_pod, po_max_depth)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_ocaml_serde_parse_err_pod(value _unit);
#endif
/**
 * @brief Returns `sizeof(struct ocaml_serde_parse_err_pod)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_ocaml_serde_parse_err_pod(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct ocaml_serde_parse_err_pod)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_parse_err_pod_pe_line(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_parse_err_pod, pe_line)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_parse_err_pod_pe_line(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_parse_err_pod, pe_line)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_parse_err_pod_pe_column(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_parse_err_pod, pe_column)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_parse_err_pod_pe_column(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_parse_err_pod, pe_column)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_parse_err_pod_pe_byte_offset(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_parse_err_pod, pe_byte_offset)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_parse_err_pod_pe_byte_offset(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_parse_err_pod, pe_byte_offset)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_ocaml_serde_field_spec_pod(value _unit);
#endif
/**
 * @brief Returns `sizeof(struct ocaml_serde_field_spec_pod)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_ocaml_serde_field_spec_pod(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct ocaml_serde_field_spec_pod)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_min_val(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_min_val)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_min_val(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_min_val)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_max_val(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_max_val)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_max_val(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_max_val)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_min_len(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_min_len)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_min_len(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_min_len)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_max_len(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_max_len)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_max_len(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_max_len)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_min(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_has_min)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_min(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_has_min)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_max(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_has_max)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_max(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_has_max)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_min_len(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_has_min_len)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_min_len(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_has_min_len)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_max_len(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_has_max_len)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_has_max_len(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_has_max_len)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_required(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_required)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_required(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_required)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_nullable(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_nullable)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_nullable(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_nullable)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_flatten(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_flatten)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_flatten(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_flatten)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_skip_ser(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_skip_ser)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_skip_ser(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_skip_ser)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_skip_de(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_skip_de)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_skip_de(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_skip_de)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_exclusive_min(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_exclusive_min)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_exclusive_min(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_exclusive_min)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_exclusive_max(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_exclusive_max)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_exclusive_max(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_exclusive_max)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_unique_items(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_field_spec_pod, fs_unique_items)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_field_spec_pod_fs_unique_items(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_field_spec_pod, fs_unique_items)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_sizeof_ocaml_serde_decimal_pod(value _unit);
#endif
/**
 * @brief Returns `sizeof(struct ocaml_serde_decimal_pod)` as an OCaml integer.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte size.
 */
value cdd_ocaml_sizeof_ocaml_serde_decimal_pod(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)sizeof(struct ocaml_serde_decimal_pod)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_limbs(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_decimal_pod, dec_limbs)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_limbs(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_decimal_pod, dec_limbs)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_scale(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_decimal_pod, dec_scale)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_scale(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_decimal_pod, dec_scale)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_sign(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_decimal_pod, dec_sign)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_sign(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_decimal_pod, dec_sign)));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_is_nan(value _unit);
#endif
/**
 * @brief Returns `offsetof(struct ocaml_serde_decimal_pod, dec_is_nan)` as an OCaml int.
 * @param _unit OCaml unit value.
 * @return Tagged OCaml byte offset.
 */
value cdd_ocaml_offsetof_ocaml_serde_decimal_pod_dec_is_nan(value _unit) {
  CAMLparam1(_unit);
  (void)_unit;
  CAMLreturn(Val_long((long)offsetof(struct ocaml_serde_decimal_pod, dec_is_nan)));
}

/**
 * @brief Converts `struct ocaml_serde_i128_pod` into an OCaml record value.
 * @param src Non-NULL C struct pointer.
 * @return Newly allocated OCaml record.
 */
static value cdd_c_to_ml_ocaml_serde_i128_pod(const struct ocaml_serde_i128_pod *src) {
  CAMLparam0();
  CAMLlocal3(_rec, _fv, _arr);
  size_t _ai;
  (void)_arr;
  (void)_ai;
  _rec = caml_alloc_tuple(2u);
    _fv = caml_copy_int64((int64_t)(src->i128_low));
  Store_field(_rec, 0u, _fv);
    _fv = caml_copy_int64((int64_t)(src->i128_high));
  Store_field(_rec, 1u, _fv);
  CAMLreturn(_rec);
}

/**
 * @brief Populates `struct ocaml_serde_i128_pod` from an OCaml record value.
 * @param v OCaml record value.
 * @param dst Destination C struct pointer.
 */
static void cdd_ml_to_c_ocaml_serde_i128_pod(value v, struct ocaml_serde_i128_pod *dst) {
  size_t _ai;
  (void)_ai;
  memset(dst, 0, sizeof(*dst));
  dst->i128_low = (uint64_t)Int64_val(Field(v, 0u));
  dst->i128_high = (int64_t)Int64_val(Field(v, 1u));
}

/**
 * @brief Converts `struct ocaml_serde_u128_pod` into an OCaml record value.
 * @param src Non-NULL C struct pointer.
 * @return Newly allocated OCaml record.
 */
static value cdd_c_to_ml_ocaml_serde_u128_pod(const struct ocaml_serde_u128_pod *src) {
  CAMLparam0();
  CAMLlocal3(_rec, _fv, _arr);
  size_t _ai;
  (void)_arr;
  (void)_ai;
  _rec = caml_alloc_tuple(2u);
    _fv = caml_copy_int64((int64_t)(src->u128_low));
  Store_field(_rec, 0u, _fv);
    _fv = caml_copy_int64((int64_t)(src->u128_high));
  Store_field(_rec, 1u, _fv);
  CAMLreturn(_rec);
}

/**
 * @brief Populates `struct ocaml_serde_u128_pod` from an OCaml record value.
 * @param v OCaml record value.
 * @param dst Destination C struct pointer.
 */
static void cdd_ml_to_c_ocaml_serde_u128_pod(value v, struct ocaml_serde_u128_pod *dst) {
  size_t _ai;
  (void)_ai;
  memset(dst, 0, sizeof(*dst));
  dst->u128_low = (uint64_t)Int64_val(Field(v, 0u));
  dst->u128_high = (uint64_t)Int64_val(Field(v, 1u));
}

/**
 * @brief Converts `struct ocaml_serde_loc_pod` into an OCaml record value.
 * @param src Non-NULL C struct pointer.
 * @return Newly allocated OCaml record.
 */
static value cdd_c_to_ml_ocaml_serde_loc_pod(const struct ocaml_serde_loc_pod *src) {
  CAMLparam0();
  CAMLlocal3(_rec, _fv, _arr);
  size_t _ai;
  (void)_arr;
  (void)_ai;
  _rec = caml_alloc_tuple(3u);
    _fv = caml_copy_int64((int64_t)(src->loc_line));
  Store_field(_rec, 0u, _fv);
    _fv = caml_copy_int64((int64_t)(src->loc_column));
  Store_field(_rec, 1u, _fv);
    _fv = caml_copy_int64((int64_t)(src->loc_byte_offset));
  Store_field(_rec, 2u, _fv);
  CAMLreturn(_rec);
}

/**
 * @brief Populates `struct ocaml_serde_parse_opts_pod` from an OCaml record value.
 * @param v OCaml record value.
 * @param dst Destination C struct pointer.
 */
static void cdd_ml_to_c_ocaml_serde_parse_opts_pod(value v, struct ocaml_serde_parse_opts_pod *dst) {
  size_t _ai;
  (void)_ai;
  memset(dst, 0, sizeof(*dst));
  dst->po_allow_comments = (int32_t)Int32_val(Field(v, 0u));
  dst->po_allow_trailing_commas = (int32_t)Int32_val(Field(v, 1u));
  dst->po_reject_duplicate_keys = (int32_t)Int32_val(Field(v, 2u));
  dst->po_max_depth = (int32_t)Int32_val(Field(v, 3u));
}

/**
 * @brief Converts `struct ocaml_serde_parse_err_pod` into an OCaml record value.
 * @param src Non-NULL C struct pointer.
 * @return Newly allocated OCaml record.
 */
static value cdd_c_to_ml_ocaml_serde_parse_err_pod(const struct ocaml_serde_parse_err_pod *src) {
  CAMLparam0();
  CAMLlocal3(_rec, _fv, _arr);
  size_t _ai;
  (void)_arr;
  (void)_ai;
  _rec = caml_alloc_tuple(3u);
    _fv = caml_copy_int64((int64_t)(src->pe_line));
  Store_field(_rec, 0u, _fv);
    _fv = caml_copy_int64((int64_t)(src->pe_column));
  Store_field(_rec, 1u, _fv);
    _fv = caml_copy_int64((int64_t)(src->pe_byte_offset));
  Store_field(_rec, 2u, _fv);
  CAMLreturn(_rec);
}

/**
 * @brief Populates `struct ocaml_serde_field_spec_pod` from an OCaml record value.
 * @param v OCaml record value.
 * @param dst Destination C struct pointer.
 */
static void cdd_ml_to_c_ocaml_serde_field_spec_pod(value v, struct ocaml_serde_field_spec_pod *dst) {
  size_t _ai;
  (void)_ai;
  memset(dst, 0, sizeof(*dst));
  dst->fs_min_val = (double)Double_val(Field(v, 0u));
  dst->fs_max_val = (double)Double_val(Field(v, 1u));
  dst->fs_min_len = (int64_t)Int64_val(Field(v, 2u));
  dst->fs_max_len = (int64_t)Int64_val(Field(v, 3u));
  dst->fs_has_min = (int32_t)Int32_val(Field(v, 4u));
  dst->fs_has_max = (int32_t)Int32_val(Field(v, 5u));
  dst->fs_has_min_len = (int32_t)Int32_val(Field(v, 6u));
  dst->fs_has_max_len = (int32_t)Int32_val(Field(v, 7u));
  dst->fs_required = (int32_t)Int32_val(Field(v, 8u));
  dst->fs_nullable = (int32_t)Int32_val(Field(v, 9u));
  dst->fs_flatten = (int32_t)Int32_val(Field(v, 10u));
  dst->fs_skip_ser = (int32_t)Int32_val(Field(v, 11u));
  dst->fs_skip_de = (int32_t)Int32_val(Field(v, 12u));
  dst->fs_exclusive_min = (int32_t)Int32_val(Field(v, 13u));
  dst->fs_exclusive_max = (int32_t)Int32_val(Field(v, 14u));
  dst->fs_unique_items = (int32_t)Int32_val(Field(v, 15u));
}

/**
 * @brief Converts `struct ocaml_serde_decimal_pod` into an OCaml record value.
 * @param src Non-NULL C struct pointer.
 * @return Newly allocated OCaml record.
 */
static value cdd_c_to_ml_ocaml_serde_decimal_pod(const struct ocaml_serde_decimal_pod *src) {
  CAMLparam0();
  CAMLlocal3(_rec, _fv, _arr);
  size_t _ai;
  (void)_arr;
  (void)_ai;
  _rec = caml_alloc_tuple(4u);
  _arr = caml_alloc_tuple(4u);
  for (_ai = 0; _ai < 4u; _ai++) {
    _fv = caml_copy_int64((int64_t)(src->dec_limbs[_ai]));
    Store_field(_arr, _ai, _fv);
  }
  Store_field(_rec, 0u, _arr);
    _fv = caml_copy_int32((int32_t)(src->dec_scale));
  Store_field(_rec, 1u, _fv);
    _fv = caml_copy_int32((int32_t)(src->dec_sign));
  Store_field(_rec, 2u, _fv);
    _fv = caml_copy_int32((int32_t)(src->dec_is_nan));
  Store_field(_rec, 3u, _fv);
  CAMLreturn(_rec);
}

/**
 * @brief Populates `struct ocaml_serde_decimal_pod` from an OCaml record value.
 * @param v OCaml record value.
 * @param dst Destination C struct pointer.
 */
static void cdd_ml_to_c_ocaml_serde_decimal_pod(value v, struct ocaml_serde_decimal_pod *dst) {
  size_t _ai;
  (void)_ai;
  memset(dst, 0, sizeof(*dst));
  for (_ai = 0; _ai < 4u; _ai++) {
  dst->dec_limbs[_ai] = (uint32_t)Int64_val(Field(Field(v, 0u), _ai));
  }
  dst->dec_scale = (int32_t)Int32_val(Field(v, 1u));
  dst->dec_sign = (int32_t)Int32_val(Field(v, 2u));
  dst->dec_is_nan = (int32_t)Int32_val(Field(v, 3u));
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_error_to_string(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_error_to_string`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_error_to_string(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  ocaml_serde_error_t _in_0;
  const char * _out_1 = (const char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (ocaml_serde_error_t)Long_val(_p0);
  _rc = ocaml_serde_error_to_string(_in_0, &_out_1);
  (void)_rc;
  {
    _vtmp = caml_copy_string(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_error_from_cdd(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_error_from_cdd`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_error_from_cdd(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  int32_t _in_0;
  ocaml_serde_error_t _out_1 = (ocaml_serde_error_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (int32_t)Int32_val(_p0);
  _rc = ocaml_serde_error_from_cdd(_in_0, &_out_1);
  (void)_rc;
  {
    _vtmp = Val_long((long)(_out_1));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_test_set_fail_alloc_at(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_test_set_fail_alloc_at`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_test_set_fail_alloc_at(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  int32_t _in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (int32_t)Int32_val(_p0);
  _rc = ocaml_serde_test_set_fail_alloc_at(_in_0);
  (void)_rc;
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_test_reset_alloc(value _unit);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_test_reset_alloc`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_test_reset_alloc(value _unit) {
  CAMLparam1(_unit);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  int64_t _out_0 = (int64_t)0;
  (void)_tup;
  (void)_vtmp;
  (void)_unit;
  _rc = ocaml_serde_test_reset_alloc(&_out_0);
  (void)_rc;
  {
    _vtmp = caml_copy_int64((int64_t)(_out_0));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_free_cstring(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_free_cstring`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_free_cstring(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  char *_in_0 = NULL;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_free_cstring((char *)0);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  (void)_rc;
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_version(value _unit);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_version`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_version(value _unit) {
  CAMLparam1(_unit);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const char * _out_0 = (const char *)0;
  (void)_tup;
  (void)_vtmp;
  (void)_unit;
  _rc = ocaml_serde_version(&_out_0);
  (void)_rc;
  {
    _vtmp = caml_copy_string(_out_0);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_close(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_close`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_close(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_node * _in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_close(_in_0);
  {
    struct cdd_wrap_ocaml_serde_node *_dw = (struct cdd_wrap_ocaml_serde_node *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  (void)_rc;
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_new_null(value _unit);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_new_null`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_new_null(value _unit) {
  CAMLparam1(_unit);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_node * _out_0 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  (void)_unit;
  _rc = ocaml_serde_node_new_null(&_out_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_0);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_new_bool(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_new_bool`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_new_bool(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  int32_t _in_0;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (int32_t)Int32_val(_p0);
  _rc = ocaml_serde_node_new_bool(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_new_float(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_new_float`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_new_float(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  double _in_0;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (double)Double_val(_p0);
  _rc = ocaml_serde_node_new_float(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_new_i64(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_new_i64`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_new_i64(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  int64_t _in_0;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (int64_t)Int64_val(_p0);
  _rc = ocaml_serde_node_new_i64(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_new_u64(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_new_u64`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_new_u64(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  uint64_t _in_0;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (uint64_t)Int64_val(_p0);
  _rc = ocaml_serde_node_new_u64(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_new_i128(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_new_i128`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_new_i128(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_i128_pod _in_0;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  cdd_ml_to_c_ocaml_serde_i128_pod(_p0, &_in_0);
  _rc = ocaml_serde_node_new_i128(&_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_new_u128(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_new_u128`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_new_u128(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_u128_pod _in_0;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  cdd_ml_to_c_ocaml_serde_u128_pod(_p0, &_in_0);
  _rc = ocaml_serde_node_new_u128(&_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_new_raw_number(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_new_raw_number`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_new_raw_number(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  char *_in_0 = NULL;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_node_new_raw_number((const char *)_in_0, &_out_1);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_new_bytes(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_new_bytes`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_new_bytes(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  uint8_t *_in_0 = NULL;
  size_t _in_1;
  struct ocaml_serde_node * _out_2 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _blen = caml_string_length(_p0);
    _in_0 = (uint8_t *)CDD_OCAML_MALLOC(_blen + 1u);
    if (_in_0) {
      memcpy(_in_0, Bytes_val(_p0), _blen);
      _in_0[_blen] = 0u;
    }
  }
  _in_1 = (size_t)Long_val(_p1);
  _rc = ocaml_serde_node_new_bytes((const uint8_t *)_in_0, _in_1, &_out_2);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_new_object(value _unit);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_new_object`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_new_object(value _unit) {
  CAMLparam1(_unit);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_node * _out_0 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  (void)_unit;
  _rc = ocaml_serde_node_new_object(&_out_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_0);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_new_array(value _unit);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_new_array`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_new_array(value _unit) {
  CAMLparam1(_unit);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_node * _out_0 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  (void)_unit;
  _rc = ocaml_serde_node_new_array(&_out_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_0);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_deep_copy(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_deep_copy`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_deep_copy(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_deep_copy(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_equals(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_equals`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_equals(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  const struct ocaml_serde_node * _in_1;
  int32_t _out_2 = (int32_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _in_1 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p1);
  _rc = ocaml_serde_node_equals(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_int32((int32_t)(_out_2));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_get_kind(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_get_kind`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_get_kind(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  int32_t _out_1 = (int32_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_get_kind(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_int32((int32_t)(_out_1));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_get_num_kind(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_get_num_kind`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_get_num_kind(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  int32_t _out_1 = (int32_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_get_num_kind(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_int32((int32_t)(_out_1));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_get_bool(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_get_bool`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_get_bool(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  int32_t _out_1 = (int32_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_get_bool(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_int32((int32_t)(_out_1));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_get_float(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_get_float`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_get_float(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  double _out_1 = (double)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_get_float(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_double((double)(_out_1));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_get_i64(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_get_i64`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_get_i64(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  int64_t _out_1 = (int64_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_get_i64(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_int64((int64_t)(_out_1));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_get_u64(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_get_u64`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_get_u64(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  uint64_t _out_1 = (uint64_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_get_u64(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_int64((int64_t)(_out_1));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_get_i128(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_get_i128`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_get_i128(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  struct ocaml_serde_i128_pod _out_1;
  (void)_tup;
  (void)_vtmp;
  memset(&_out_1, 0, sizeof(_out_1));
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_get_i128(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_c_to_ml_ocaml_serde_i128_pod(&_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_get_u128(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_get_u128`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_get_u128(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  struct ocaml_serde_u128_pod _out_1;
  (void)_tup;
  (void)_vtmp;
  memset(&_out_1, 0, sizeof(_out_1));
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_get_u128(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_c_to_ml_ocaml_serde_u128_pod(&_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_get_raw_number(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_get_raw_number`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_get_raw_number(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  char * _out_1 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_get_raw_number(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_1);
    CDD_OCAML_FREE_HEAP(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_get_bytes(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_get_bytes`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_get_bytes(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  uint8_t *_out_1 = NULL;
  size_t _out_2 = 0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_get_bytes(_in_0, &_out_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_alloc_initialized_string(_out_2, (const char *)_out_1);
    CDD_OCAML_FREE_HEAP(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_get_location(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_get_location`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_get_location(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  struct ocaml_serde_loc_pod _out_1;
  (void)_tup;
  (void)_vtmp;
  memset(&_out_1, 0, sizeof(_out_1));
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_get_location(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_c_to_ml_ocaml_serde_loc_pod(&_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_as_object(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_as_object`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_as_object(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  struct ocaml_serde_obj * _out_1 = (struct ocaml_serde_obj *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_as_object(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_obj(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_as_array(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_as_array`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_as_array(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  struct ocaml_serde_arr * _out_1 = (struct ocaml_serde_arr *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_as_array(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_arr(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_take_ptr(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_take_ptr`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_take_ptr(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  uintptr_t _in_0;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (uintptr_t)Nativeint_val(_p0);
  _rc = ocaml_serde_node_take_ptr(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_borrow_ptr(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_borrow_ptr`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_borrow_ptr(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  uintptr_t _in_0;
  int32_t _in_1;
  struct ocaml_serde_node * _out_2 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (uintptr_t)Nativeint_val(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _rc = ocaml_serde_node_borrow_ptr(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_into_ptr(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_into_ptr`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_into_ptr(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_node * _in_0;
  uintptr_t _out_1 = (uintptr_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_into_ptr(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_nativeint((intnat)(_out_1));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_node_as_ptr(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_node_as_ptr`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_node_as_ptr(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  uintptr_t _out_1 = (uintptr_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_node_as_ptr(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_nativeint((intnat)(_out_1));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_obj_close(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_obj_close`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_obj_close(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_obj * _in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_obj *)cdd_unbox_ocaml_serde_obj(_p0);
  _rc = ocaml_serde_obj_close(_in_0);
  {
    struct cdd_wrap_ocaml_serde_obj *_dw = (struct cdd_wrap_ocaml_serde_obj *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  (void)_rc;
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_obj_to_node(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_obj_to_node`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_obj_to_node(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_obj * _in_0;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_obj *)cdd_unbox_ocaml_serde_obj(_p0);
  _rc = ocaml_serde_obj_to_node(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_obj_count(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_obj_count`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_obj_count(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_obj * _in_0;
  size_t _out_1 = (size_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_obj *)cdd_unbox_ocaml_serde_obj(_p0);
  _rc = ocaml_serde_obj_count(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = Val_long((long)(_out_1));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_obj_entry_at(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_obj_entry_at`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_obj_entry_at(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_obj * _in_0;
  size_t _in_1;
  char * _out_2 = (char *)0;
  struct ocaml_serde_node * _out_3 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_obj *)cdd_unbox_ocaml_serde_obj(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _rc = ocaml_serde_obj_entry_at(_in_0, _in_1, &_out_2, &_out_3);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _tup = caml_alloc_tuple(2u);
  {
    _vtmp = caml_copy_string(_out_2);
    CDD_OCAML_FREE_HEAP(_out_2);
    Store_field(_tup, 0u, _vtmp);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_3);
    Store_field(_tup, 1u, _vtmp);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _tup);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_obj_has(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_obj_has`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_obj_has(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_obj * _in_0;
  char *_in_1 = NULL;
  int32_t _in_2;
  int32_t _out_3 = (int32_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_obj *)cdd_unbox_ocaml_serde_obj(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (int32_t)Int32_val(_p2);
  _rc = ocaml_serde_obj_has(_in_0, (const char *)_in_1, _in_2, &_out_3);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_int32((int32_t)(_out_3));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_obj_get(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_obj_get`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_obj_get(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_obj * _in_0;
  char *_in_1 = NULL;
  int32_t _in_2;
  struct ocaml_serde_node * _out_3 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_obj *)cdd_unbox_ocaml_serde_obj(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (int32_t)Int32_val(_p2);
  _rc = ocaml_serde_obj_get(_in_0, (const char *)_in_1, _in_2, &_out_3);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_3);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_obj_set(value _p0, value _p1, value _p2, value _p3);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_obj_set`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_obj_set(value _p0, value _p1, value _p2, value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_obj * _in_0;
  char *_in_1 = NULL;
  int32_t _in_2;
  const struct ocaml_serde_node * _in_3;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_obj *)cdd_unbox_ocaml_serde_obj(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (int32_t)Int32_val(_p2);
  _in_3 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p3);
  _rc = ocaml_serde_obj_set(_in_0, (const char *)_in_1, _in_2, _in_3);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_obj_remove(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_obj_remove`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_obj_remove(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_obj * _in_0;
  char *_in_1 = NULL;
  int32_t _in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_obj *)cdd_unbox_ocaml_serde_obj(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (int32_t)Int32_val(_p2);
  _rc = ocaml_serde_obj_remove(_in_0, (const char *)_in_1, _in_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_obj_clear(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_obj_clear`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_obj_clear(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_obj * _in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_obj *)cdd_unbox_ocaml_serde_obj(_p0);
  _rc = ocaml_serde_obj_clear(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_arr_close(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_arr_close`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_arr_close(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_arr * _in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_arr *)cdd_unbox_ocaml_serde_arr(_p0);
  _rc = ocaml_serde_arr_close(_in_0);
  {
    struct cdd_wrap_ocaml_serde_arr *_dw = (struct cdd_wrap_ocaml_serde_arr *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  (void)_rc;
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_arr_to_node(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_arr_to_node`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_arr_to_node(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_arr * _in_0;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_arr *)cdd_unbox_ocaml_serde_arr(_p0);
  _rc = ocaml_serde_arr_to_node(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_arr_count(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_arr_count`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_arr_count(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_arr * _in_0;
  size_t _out_1 = (size_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_arr *)cdd_unbox_ocaml_serde_arr(_p0);
  _rc = ocaml_serde_arr_count(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = Val_long((long)(_out_1));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_arr_get(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_arr_get`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_arr_get(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_arr * _in_0;
  size_t _in_1;
  struct ocaml_serde_node * _out_2 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_arr *)cdd_unbox_ocaml_serde_arr(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _rc = ocaml_serde_arr_get(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_arr_append(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_arr_append`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_arr_append(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_arr * _in_0;
  const struct ocaml_serde_node * _in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_arr *)cdd_unbox_ocaml_serde_arr(_p0);
  _in_1 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p1);
  _rc = ocaml_serde_arr_append(_in_0, _in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_arr_insert(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_arr_insert`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_arr_insert(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_arr * _in_0;
  size_t _in_1;
  const struct ocaml_serde_node * _in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_arr *)cdd_unbox_ocaml_serde_arr(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _in_2 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p2);
  _rc = ocaml_serde_arr_insert(_in_0, _in_1, _in_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_arr_replace(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_arr_replace`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_arr_replace(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_arr * _in_0;
  size_t _in_1;
  const struct ocaml_serde_node * _in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_arr *)cdd_unbox_ocaml_serde_arr(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _in_2 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p2);
  _rc = ocaml_serde_arr_replace(_in_0, _in_1, _in_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_arr_remove(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_arr_remove`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_arr_remove(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_arr * _in_0;
  size_t _in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_arr *)cdd_unbox_ocaml_serde_arr(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _rc = ocaml_serde_arr_remove(_in_0, _in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_arr_clear(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_arr_clear`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_arr_clear(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_arr * _in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_arr *)cdd_unbox_ocaml_serde_arr(_p0);
  _rc = ocaml_serde_arr_clear(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_json_parse_slice(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_json_parse_slice`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_json_parse_slice(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  uint8_t *_in_0 = NULL;
  size_t _in_1;
  struct ocaml_serde_parse_opts_pod _in_2;
  struct ocaml_serde_node * _out_3 = (struct ocaml_serde_node *)0;
  struct ocaml_serde_parse_err_pod _out_4;
  (void)_tup;
  (void)_vtmp;
  memset(&_out_4, 0, sizeof(_out_4));
  {
    size_t _blen = caml_string_length(_p0);
    _in_0 = (uint8_t *)CDD_OCAML_MALLOC(_blen + 1u);
    if (_in_0) {
      memcpy(_in_0, Bytes_val(_p0), _blen);
      _in_0[_blen] = 0u;
    }
  }
  _in_1 = (size_t)Long_val(_p1);
  cdd_ml_to_c_ocaml_serde_parse_opts_pod(_p2, &_in_2);
  _rc = ocaml_serde_json_parse_slice((const uint8_t *)_in_0, _in_1, &_in_2, &_out_3, &_out_4);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _tup = caml_alloc_tuple(2u);
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_3);
    Store_field(_tup, 0u, _vtmp);
  }
  {
    _vtmp = cdd_c_to_ml_ocaml_serde_parse_err_pod(&_out_4);
    Store_field(_tup, 1u, _vtmp);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _tup);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_json_parse_bigstring(value _p0, value _p1, value _p2, value _p3);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_json_parse_bigstring`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_json_parse_bigstring(value _p0, value _p1, value _p2, value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const ocaml_serde_bigbytes_t * _in_0;
  size_t _in_1;
  size_t _in_2;
  struct ocaml_serde_parse_opts_pod _in_3;
  struct ocaml_serde_node * _out_4 = (struct ocaml_serde_node *)0;
  struct ocaml_serde_parse_err_pod _out_5;
  (void)_tup;
  (void)_vtmp;
  memset(&_out_5, 0, sizeof(_out_5));
  _in_0 = (const ocaml_serde_bigbytes_t *)Caml_ba_data_val(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _in_2 = (size_t)Long_val(_p2);
  cdd_ml_to_c_ocaml_serde_parse_opts_pod(_p3, &_in_3);
  caml_release_runtime_system();
  _rc = ocaml_serde_json_parse_bigstring(_in_0, _in_1, _in_2, &_in_3, &_out_4, &_out_5);
  caml_acquire_runtime_system();
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _tup = caml_alloc_tuple(2u);
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_4);
    Store_field(_tup, 0u, _vtmp);
  }
  {
    _vtmp = cdd_c_to_ml_ocaml_serde_parse_err_pod(&_out_5);
    Store_field(_tup, 1u, _vtmp);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _tup);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_json_parse_file(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_json_parse_file`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_json_parse_file(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  char *_in_0 = NULL;
  struct ocaml_serde_parse_opts_pod _in_1;
  struct ocaml_serde_node * _out_2 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  cdd_ml_to_c_ocaml_serde_parse_opts_pod(_p1, &_in_1);
  caml_release_runtime_system();
  _rc = ocaml_serde_json_parse_file((const char *)_in_0, &_in_1, &_out_2);
  caml_acquire_runtime_system();
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_json_serialize(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_json_serialize`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_json_serialize(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  int32_t _in_1;
  char * _out_2 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _rc = ocaml_serde_json_serialize(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_2);
    CDD_OCAML_FREE_HEAP(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_json_serialize_bigstring(value _p0, value _p1, value _p2, value _p3, value _p4);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_json_serialize_bigstring`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_json_serialize_bigstring(value _p0, value _p1, value _p2, value _p3, value _p4) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  int32_t _in_1;
  ocaml_serde_bigbytes_t * _in_2;
  size_t _in_3;
  size_t _in_4;
  size_t _out_5 = (size_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _in_2 = (ocaml_serde_bigbytes_t *)Caml_ba_data_val(_p2);
  _in_3 = (size_t)Long_val(_p3);
  _in_4 = (size_t)Long_val(_p4);
  caml_release_runtime_system();
  _rc = ocaml_serde_json_serialize_bigstring(_in_0, _in_1, _in_2, _in_3, _in_4, &_out_5);
  caml_acquire_runtime_system();
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = Val_long((long)(_out_5));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_json_write_file(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_json_write_file`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_json_write_file(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  char *_in_1 = NULL;
  int32_t _in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (int32_t)Int32_val(_p2);
  caml_release_runtime_system();
  _rc = ocaml_serde_json_write_file(_in_0, (const char *)_in_1, _in_2);
  caml_acquire_runtime_system();
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_pointer_escape(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_pointer_escape`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_pointer_escape(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  char *_in_0 = NULL;
  char * _out_1 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_pointer_escape((const char *)_in_0, &_out_1);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_1);
    CDD_OCAML_FREE_HEAP(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_pointer_unescape(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_pointer_unescape`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_pointer_unescape(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  char *_in_0 = NULL;
  char * _out_1 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_pointer_unescape((const char *)_in_0, &_out_1);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_1);
    CDD_OCAML_FREE_HEAP(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_pointer_get(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_pointer_get`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_pointer_get(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  char *_in_1 = NULL;
  struct ocaml_serde_node * _out_2 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_pointer_get(_in_0, (const char *)_in_1, &_out_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_pointer_set(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_pointer_set`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_pointer_set(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_node * _in_0;
  char *_in_1 = NULL;
  const struct ocaml_serde_node * _in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p2);
  _rc = ocaml_serde_pointer_set(_in_0, (const char *)_in_1, _in_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_pointer_remove(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_pointer_remove`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_pointer_remove(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_node * _in_0;
  char *_in_1 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_pointer_remove(_in_0, (const char *)_in_1);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_jsonpath_query(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_jsonpath_query`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_jsonpath_query(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  char *_in_1 = NULL;
  struct ocaml_serde_node * _out_2 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_jsonpath_query(_in_0, (const char *)_in_1, &_out_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_merge_patch(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_merge_patch`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_merge_patch(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  const struct ocaml_serde_node * _in_1;
  struct ocaml_serde_node * _out_2 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _in_1 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p1);
  _rc = ocaml_serde_merge_patch(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_diff_json_patch(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_diff_json_patch`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_diff_json_patch(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  const struct ocaml_serde_node * _in_1;
  struct ocaml_serde_node * _out_2 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _in_1 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p1);
  _rc = ocaml_serde_diff_json_patch(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_apply_json_patch(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_apply_json_patch`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_apply_json_patch(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  const struct ocaml_serde_node * _in_1;
  struct ocaml_serde_node * _out_2 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _in_1 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p1);
  _rc = ocaml_serde_apply_json_patch(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_schema_validate(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_schema_validate`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_schema_validate(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  const struct ocaml_serde_node * _in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _in_1 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p1);
  _rc = ocaml_serde_schema_validate(_in_0, _in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_ndjson_parse_line(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_ndjson_parse_line`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_ndjson_parse_line(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  char *_in_0 = NULL;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_ndjson_parse_line((const char *)_in_0, &_out_1);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_ndjson_parse_all(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_ndjson_parse_all`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_ndjson_parse_all(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  char *_in_0 = NULL;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_ndjson_parse_all((const char *)_in_0, &_out_1);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_ndjson_serialize(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_ndjson_serialize`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_ndjson_serialize(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  char * _out_1 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _rc = ocaml_serde_ndjson_serialize(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_1);
    CDD_OCAML_FREE_HEAP(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_push_new(value _unit);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_push_new`.
 * @param _unit OCaml unit value.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_push_new(value _unit) {
  CAMLparam1(_unit);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_push * _out_0 = (struct ocaml_serde_push *)0;
  (void)_tup;
  (void)_vtmp;
  (void)_unit;
  _rc = ocaml_serde_push_new(&_out_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_push(_out_0);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_push_close(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_push_close`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_push_close(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_push * _in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_push *)cdd_unbox_ocaml_serde_push(_p0);
  _rc = ocaml_serde_push_close(_in_0);
  {
    struct cdd_wrap_ocaml_serde_push *_dw = (struct cdd_wrap_ocaml_serde_push *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  (void)_rc;
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_push_feed(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_push_feed`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_push_feed(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_push * _in_0;
  uint8_t *_in_1 = NULL;
  size_t _in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_push *)cdd_unbox_ocaml_serde_push(_p0);
  {
    size_t _blen = caml_string_length(_p1);
    _in_1 = (uint8_t *)CDD_OCAML_MALLOC(_blen + 1u);
    if (_in_1) {
      memcpy(_in_1, Bytes_val(_p1), _blen);
      _in_1[_blen] = 0u;
    }
  }
  _in_2 = (size_t)Long_val(_p2);
  _rc = ocaml_serde_push_feed(_in_0, (const uint8_t *)_in_1, _in_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_push_status(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_push_status`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_push_status(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_push * _in_0;
  size_t _out_1 = (size_t)0;
  int32_t _out_2 = (int32_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_push *)cdd_unbox_ocaml_serde_push(_p0);
  _rc = ocaml_serde_push_status(_in_0, &_out_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _tup = caml_alloc_tuple(2u);
  {
    _vtmp = Val_long((long)(_out_1));
    Store_field(_tup, 0u, _vtmp);
  }
  {
    _vtmp = caml_copy_int32((int32_t)(_out_2));
    Store_field(_tup, 1u, _vtmp);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _tup);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_push_finish(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_push_finish`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_push_finish(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_push * _in_0;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_push *)cdd_unbox_ocaml_serde_push(_p0);
  _rc = ocaml_serde_push_finish(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_case_parse(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_case_parse`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_case_parse(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  char *_in_0 = NULL;
  int32_t _out_1 = (int32_t)0;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_case_parse((const char *)_in_0, &_out_1);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_int32((int32_t)(_out_1));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_case_to_string(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_case_to_string`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_case_to_string(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  int32_t _in_0;
  const char * _out_1 = (const char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (int32_t)Int32_val(_p0);
  _rc = ocaml_serde_case_to_string(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_case_transform(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_case_transform`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_case_transform(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  char *_in_0 = NULL;
  int32_t _in_1;
  char * _out_2 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _in_1 = (int32_t)Int32_val(_p1);
  _rc = ocaml_serde_case_transform((const char *)_in_0, _in_1, &_out_2);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_2);
    CDD_OCAML_FREE_HEAP(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_str_replace(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_str_replace`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_str_replace(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  char *_in_0 = NULL;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  char * _out_3 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_str_replace((const char *)_in_0, (const char *)_in_1, (const char *)_in_2, &_out_3);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2) CDD_OCAML_FREE_HEAP(_in_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_3);
    CDD_OCAML_FREE_HEAP(_out_3);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_enum_meta_new(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_enum_meta_new`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_enum_meta_new(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  char *_in_0 = NULL;
  int32_t _in_1;
  struct ocaml_serde_enum_meta * _out_2 = (struct ocaml_serde_enum_meta *)0;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _in_1 = (int32_t)Int32_val(_p1);
  _rc = ocaml_serde_enum_meta_new((const char *)_in_0, _in_1, &_out_2);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_enum_meta(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_enum_meta_close(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_enum_meta_close`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_enum_meta_close(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_enum_meta * _in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_enum_meta *)cdd_unbox_ocaml_serde_enum_meta(_p0);
  _rc = ocaml_serde_enum_meta_close(_in_0);
  {
    struct cdd_wrap_ocaml_serde_enum_meta *_dw = (struct cdd_wrap_ocaml_serde_enum_meta *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  (void)_rc;
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_enum_meta_add_variant(value _p0, value _p1, value _p2, value _p3, value _p4, value _p5);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_enum_meta_add_variant`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_enum_meta_add_variant(value _p0, value _p1, value _p2, value _p3, value _p4, value _p5) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam1(_p5);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_enum_meta * _in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  int32_t _in_3;
  int32_t _in_4;
  int32_t _in_5;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_enum_meta *)cdd_unbox_ocaml_serde_enum_meta(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  _in_3 = (int32_t)Int32_val(_p3);
  _in_4 = (int32_t)Int32_val(_p4);
  _in_5 = (int32_t)Int32_val(_p5);
  _rc = ocaml_serde_enum_meta_add_variant(_in_0, (const char *)_in_1, (const char *)_in_2, _in_3, _in_4, _in_5);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2) CDD_OCAML_FREE_HEAP(_in_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_enum_meta_add_variant_byte(value *argv, int argn);
#endif
/**
 * @brief Bytecode trampoline (>5 arguments) for `ocaml_serde_enum_meta_add_variant`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_enum_meta_add_variant_byte(value *argv, int argn) {
  (void)argn;
  return cdd_ocaml_nat_ocaml_serde_enum_meta_add_variant(argv[0], argv[1], argv[2], argv[3], argv[4], argv[5]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_enum_meta_add_alias(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_enum_meta_add_alias`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_enum_meta_add_alias(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_enum_meta * _in_0;
  size_t _in_1;
  char *_in_2 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_enum_meta *)cdd_unbox_ocaml_serde_enum_meta(_p0);
  _in_1 = (size_t)Long_val(_p1);
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_enum_meta_add_alias(_in_0, _in_1, (const char *)_in_2);
  if (_in_2) CDD_OCAML_FREE_HEAP(_in_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_enum_meta_seal(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_enum_meta_seal`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_enum_meta_seal(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_enum_meta * _in_0;
  int32_t _in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_enum_meta *)cdd_unbox_ocaml_serde_enum_meta(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _rc = ocaml_serde_enum_meta_seal(_in_0, _in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_enum_meta_from_c(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_enum_meta_from_c`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_enum_meta_from_c(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  uintptr_t _in_0;
  char *_in_1 = NULL;
  struct ocaml_serde_enum_meta * _out_2 = (struct ocaml_serde_enum_meta *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (uintptr_t)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_enum_meta_from_c(_in_0, (const char *)_in_1, &_out_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_enum_meta(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_enum_to_wire(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_enum_to_wire`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_enum_to_wire(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_enum_meta * _in_0;
  int32_t _in_1;
  char * _out_2 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_enum_meta *)cdd_unbox_ocaml_serde_enum_meta(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _rc = ocaml_serde_enum_to_wire(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_2);
    CDD_OCAML_FREE_HEAP(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_enum_of_wire(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_enum_of_wire`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_enum_of_wire(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_enum_meta * _in_0;
  char *_in_1 = NULL;
  int32_t _in_2;
  int32_t _out_3 = (int32_t)0;
  int32_t _out_4 = (int32_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_enum_meta *)cdd_unbox_ocaml_serde_enum_meta(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (int32_t)Int32_val(_p2);
  _rc = ocaml_serde_enum_of_wire(_in_0, (const char *)_in_1, _in_2, &_out_3, &_out_4);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _tup = caml_alloc_tuple(2u);
  {
    _vtmp = caml_copy_int32((int32_t)(_out_3));
    Store_field(_tup, 0u, _vtmp);
  }
  {
    _vtmp = caml_copy_int32((int32_t)(_out_4));
    Store_field(_tup, 1u, _vtmp);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _tup);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_enum_variant_info(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_enum_variant_info`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_enum_variant_info(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_enum_meta * _in_0;
  size_t _in_1;
  size_t _out_2 = (size_t)0;
  char * _out_3 = (char *)0;
  int32_t _out_4 = (int32_t)0;
  int32_t _out_5 = (int32_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_enum_meta *)cdd_unbox_ocaml_serde_enum_meta(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _rc = ocaml_serde_enum_variant_info(_in_0, _in_1, &_out_2, &_out_3, &_out_4, &_out_5);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _tup = caml_alloc_tuple(4u);
  {
    _vtmp = Val_long((long)(_out_2));
    Store_field(_tup, 0u, _vtmp);
  }
  {
    _vtmp = caml_copy_string(_out_3);
    CDD_OCAML_FREE_HEAP(_out_3);
    Store_field(_tup, 1u, _vtmp);
  }
  {
    _vtmp = caml_copy_int32((int32_t)(_out_4));
    Store_field(_tup, 2u, _vtmp);
  }
  {
    _vtmp = caml_copy_int32((int32_t)(_out_5));
    Store_field(_tup, 3u, _vtmp);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _tup);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_type_meta_new(value _p0, value _p1, value _p2, value _p3);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_type_meta_new`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_type_meta_new(value _p0, value _p1, value _p2, value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  char *_in_0 = NULL;
  size_t _in_1;
  int32_t _in_2;
  size_t _in_3;
  struct ocaml_serde_type_meta * _out_4 = (struct ocaml_serde_type_meta *)0;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _in_1 = (size_t)Long_val(_p1);
  _in_2 = (int32_t)Int32_val(_p2);
  _in_3 = (size_t)Long_val(_p3);
  _rc = ocaml_serde_type_meta_new((const char *)_in_0, _in_1, _in_2, _in_3, &_out_4);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_type_meta(_out_4);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_type_meta_close(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_type_meta_close`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_type_meta_close(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_type_meta * _in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_type_meta *)cdd_unbox_ocaml_serde_type_meta(_p0);
  _rc = ocaml_serde_type_meta_close(_in_0);
  {
    struct cdd_wrap_ocaml_serde_type_meta *_dw = (struct cdd_wrap_ocaml_serde_type_meta *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  (void)_rc;
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_type_meta_add_field(value _p0, value _p1, value _p2, value _p3, value _p4, value _p5, value _p6, value _p7, value _p8, value _p9, value _p10, value _p11);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_type_meta_add_field`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @param _p6 Input OCaml value 6.
 * @param _p7 Input OCaml value 7.
 * @param _p8 Input OCaml value 8.
 * @param _p9 Input OCaml value 9.
 * @param _p10 Input OCaml value 10.
 * @param _p11 Input OCaml value 11.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_type_meta_add_field(value _p0, value _p1, value _p2, value _p3, value _p4, value _p5, value _p6, value _p7, value _p8, value _p9, value _p10, value _p11) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam5(_p5, _p6, _p7, _p8, _p9);
  CAMLxparam2(_p10, _p11);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_type_meta * _in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  char *_in_3 = NULL;
  char *_in_4 = NULL;
  char *_in_5 = NULL;
  int32_t _in_6;
  int32_t _in_7;
  size_t _in_8;
  size_t _in_9;
  size_t _in_10;
  struct ocaml_serde_field_spec_pod _in_11;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_type_meta *)cdd_unbox_ocaml_serde_type_meta(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p3);
    _in_3 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_3) {
      memcpy(_in_3, String_val(_p3), _slen);
      _in_3[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p4);
    _in_4 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_4) {
      memcpy(_in_4, String_val(_p4), _slen);
      _in_4[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p5);
    _in_5 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_5) {
      memcpy(_in_5, String_val(_p5), _slen);
      _in_5[_slen] = '\0';
    }
  }
  _in_6 = (int32_t)Int32_val(_p6);
  _in_7 = (int32_t)Int32_val(_p7);
  _in_8 = (size_t)Long_val(_p8);
  _in_9 = (size_t)Long_val(_p9);
  _in_10 = (size_t)Long_val(_p10);
  cdd_ml_to_c_ocaml_serde_field_spec_pod(_p11, &_in_11);
  _rc = ocaml_serde_type_meta_add_field(_in_0, (const char *)_in_1, (const char *)_in_2, (const char *)_in_3, (const char *)_in_4, (const char *)_in_5, _in_6, _in_7, _in_8, _in_9, _in_10, &_in_11);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2) CDD_OCAML_FREE_HEAP(_in_2);
  if (_in_3) CDD_OCAML_FREE_HEAP(_in_3);
  if (_in_4) CDD_OCAML_FREE_HEAP(_in_4);
  if (_in_5) CDD_OCAML_FREE_HEAP(_in_5);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_type_meta_add_field_byte(value *argv, int argn);
#endif
/**
 * @brief Bytecode trampoline (>5 arguments) for `ocaml_serde_type_meta_add_field`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (12).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_type_meta_add_field_byte(value *argv, int argn) {
  (void)argn;
  return cdd_ocaml_nat_ocaml_serde_type_meta_add_field(argv[0], argv[1], argv[2], argv[3], argv[4], argv[5], argv[6], argv[7], argv[8], argv[9], argv[10], argv[11]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_type_meta_add_alias(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_type_meta_add_alias`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_type_meta_add_alias(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_type_meta * _in_0;
  size_t _in_1;
  char *_in_2 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_type_meta *)cdd_unbox_ocaml_serde_type_meta(_p0);
  _in_1 = (size_t)Long_val(_p1);
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_type_meta_add_alias(_in_0, _in_1, (const char *)_in_2);
  if (_in_2) CDD_OCAML_FREE_HEAP(_in_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_type_meta_seal(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_type_meta_seal`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_type_meta_seal(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_type_meta * _in_0;
  int32_t _in_1;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_type_meta *)cdd_unbox_ocaml_serde_type_meta(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _rc = ocaml_serde_type_meta_seal(_in_0, _in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_type_meta_from_c(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_type_meta_from_c`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_type_meta_from_c(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  uintptr_t _in_0;
  char *_in_1 = NULL;
  struct ocaml_serde_type_meta * _out_2 = (struct ocaml_serde_type_meta *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (uintptr_t)Nativeint_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_type_meta_from_c(_in_0, (const char *)_in_1, &_out_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_type_meta(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_type_meta_info(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_type_meta_info`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_type_meta_info(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_type_meta * _in_0;
  char * _out_1 = (char *)0;
  size_t _out_2 = (size_t)0;
  size_t _out_3 = (size_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_type_meta *)cdd_unbox_ocaml_serde_type_meta(_p0);
  _rc = ocaml_serde_type_meta_info(_in_0, &_out_1, &_out_2, &_out_3);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _tup = caml_alloc_tuple(3u);
  {
    _vtmp = caml_copy_string(_out_1);
    CDD_OCAML_FREE_HEAP(_out_1);
    Store_field(_tup, 0u, _vtmp);
  }
  {
    _vtmp = Val_long((long)(_out_2));
    Store_field(_tup, 1u, _vtmp);
  }
  {
    _vtmp = Val_long((long)(_out_3));
    Store_field(_tup, 2u, _vtmp);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _tup);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_type_meta_json_schema(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_type_meta_json_schema`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_type_meta_json_schema(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_type_meta * _in_0;
  char * _out_1 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_type_meta *)cdd_unbox_ocaml_serde_type_meta(_p0);
  _rc = ocaml_serde_type_meta_json_schema(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_1);
    CDD_OCAML_FREE_HEAP(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_new(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_new`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_new(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_type_meta * _in_0;
  struct ocaml_serde_c_inst * _out_1 = (struct ocaml_serde_c_inst *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_type_meta *)cdd_unbox_ocaml_serde_type_meta(_p0);
  _rc = ocaml_serde_c_inst_new(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_c_inst(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_close(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_close`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_close(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_c_inst * _in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  _rc = ocaml_serde_c_inst_close(_in_0);
  {
    struct cdd_wrap_ocaml_serde_c_inst *_dw = (struct cdd_wrap_ocaml_serde_c_inst *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  (void)_rc;
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_from_ptr(value _p0, value _p1, value _p2, value _p3);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_from_ptr`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_from_ptr(value _p0, value _p1, value _p2, value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_type_meta * _in_0;
  uintptr_t _in_1;
  int32_t _in_2;
  int32_t _in_3;
  struct ocaml_serde_c_inst * _out_4 = (struct ocaml_serde_c_inst *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_type_meta *)cdd_unbox_ocaml_serde_type_meta(_p0);
  _in_1 = (uintptr_t)Nativeint_val(_p1);
  _in_2 = (int32_t)Int32_val(_p2);
  _in_3 = (int32_t)Int32_val(_p3);
  _rc = ocaml_serde_c_inst_from_ptr(_in_0, _in_1, _in_2, _in_3, &_out_4);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_c_inst(_out_4);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_as_ptr(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_as_ptr`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_as_ptr(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_c_inst * _in_0;
  uintptr_t _out_1 = (uintptr_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  _rc = ocaml_serde_c_inst_as_ptr(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_nativeint((intnat)(_out_1));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_deepcopy(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_deepcopy`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_deepcopy(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_c_inst * _in_0;
  struct ocaml_serde_c_inst * _out_1 = (struct ocaml_serde_c_inst *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  _rc = ocaml_serde_c_inst_deepcopy(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_c_inst(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_equals(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_equals`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_equals(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_c_inst * _in_0;
  const struct ocaml_serde_c_inst * _in_1;
  int32_t _out_2 = (int32_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  _in_1 = (const struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p1);
  _rc = ocaml_serde_c_inst_equals(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_int32((int32_t)(_out_2));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_validate(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_validate`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_validate(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_c_inst * _in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  _rc = ocaml_serde_c_inst_validate(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_get_i64(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_get_i64`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_get_i64(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_c_inst * _in_0;
  char *_in_1 = NULL;
  int64_t _out_2 = (int64_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_c_inst_get_i64(_in_0, (const char *)_in_1, &_out_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_int64((int64_t)(_out_2));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_set_i64(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_set_i64`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_set_i64(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_c_inst * _in_0;
  char *_in_1 = NULL;
  int64_t _in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (int64_t)Int64_val(_p2);
  _rc = ocaml_serde_c_inst_set_i64(_in_0, (const char *)_in_1, _in_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_get_bool(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_get_bool`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_get_bool(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_c_inst * _in_0;
  char *_in_1 = NULL;
  int32_t _out_2 = (int32_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_c_inst_get_bool(_in_0, (const char *)_in_1, &_out_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_int32((int32_t)(_out_2));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_set_bool(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_set_bool`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_set_bool(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_c_inst * _in_0;
  char *_in_1 = NULL;
  int32_t _in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (int32_t)Int32_val(_p2);
  _rc = ocaml_serde_c_inst_set_bool(_in_0, (const char *)_in_1, _in_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_get_double(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_get_double`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_get_double(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_c_inst * _in_0;
  char *_in_1 = NULL;
  double _out_2 = (double)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_c_inst_get_double(_in_0, (const char *)_in_1, &_out_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_double((double)(_out_2));
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_set_double(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_set_double`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_set_double(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_c_inst * _in_0;
  char *_in_1 = NULL;
  double _in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (double)Double_val(_p2);
  _rc = ocaml_serde_c_inst_set_double(_in_0, (const char *)_in_1, _in_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_get_string(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_get_string`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_get_string(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_c_inst * _in_0;
  char *_in_1 = NULL;
  int32_t _out_2 = (int32_t)0;
  char * _out_3 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_c_inst_get_string(_in_0, (const char *)_in_1, &_out_2, &_out_3);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _tup = caml_alloc_tuple(2u);
  {
    _vtmp = caml_copy_int32((int32_t)(_out_2));
    Store_field(_tup, 0u, _vtmp);
  }
  {
    _vtmp = caml_copy_string(_out_3);
    CDD_OCAML_FREE_HEAP(_out_3);
    Store_field(_tup, 1u, _vtmp);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _tup);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_set_string(value _p0, value _p1, value _p2, value _p3);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_set_string`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_set_string(value _p0, value _p1, value _p2, value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_c_inst * _in_0;
  char *_in_1 = NULL;
  int32_t _in_2;
  char *_in_3 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (int32_t)Int32_val(_p2);
  {
    size_t _slen = caml_string_length(_p3);
    _in_3 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_3) {
      memcpy(_in_3, String_val(_p3), _slen);
      _in_3[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_c_inst_set_string(_in_0, (const char *)_in_1, _in_2, (const char *)_in_3);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_3) CDD_OCAML_FREE_HEAP(_in_3);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_to_dom(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_to_dom`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_to_dom(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_c_inst * _in_0;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  _rc = ocaml_serde_c_inst_to_dom(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_from_dom(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_from_dom`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_from_dom(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_type_meta * _in_0;
  const struct ocaml_serde_node * _in_1;
  struct ocaml_serde_c_inst * _out_2 = (struct ocaml_serde_c_inst *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_type_meta *)cdd_unbox_ocaml_serde_type_meta(_p0);
  _in_1 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p1);
  _rc = ocaml_serde_c_inst_from_dom(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_c_inst(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_serialize(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_serialize`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_serialize(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_c_inst * _in_0;
  int32_t _in_1;
  char * _out_2 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _rc = ocaml_serde_c_inst_serialize(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_2);
    CDD_OCAML_FREE_HEAP(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_deserialize(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_deserialize`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_deserialize(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_type_meta * _in_0;
  int32_t _in_1;
  char *_in_2 = NULL;
  struct ocaml_serde_c_inst * _out_3 = (struct ocaml_serde_c_inst *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_type_meta *)cdd_unbox_ocaml_serde_type_meta(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_c_inst_deserialize(_in_0, _in_1, (const char *)_in_2, &_out_3);
  if (_in_2) CDD_OCAML_FREE_HEAP(_in_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_c_inst(_out_3);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_diff_merge(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_diff_merge`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_diff_merge(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_c_inst * _in_0;
  const struct ocaml_serde_c_inst * _in_1;
  char * _out_2 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  _in_1 = (const struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p1);
  _rc = ocaml_serde_c_inst_diff_merge(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_2);
    CDD_OCAML_FREE_HEAP(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_c_inst_apply_patch(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_c_inst_apply_patch`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_c_inst_apply_patch(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_c_inst * _in_0;
  int32_t _in_1;
  char *_in_2 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_c_inst_apply_patch(_in_0, _in_1, (const char *)_in_2);
  if (_in_2) CDD_OCAML_FREE_HEAP(_in_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_quote_ident(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_quote_ident`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_quote_ident(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  int32_t _in_0;
  char *_in_1 = NULL;
  char * _out_2 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (int32_t)Int32_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_sql_quote_ident(_in_0, (const char *)_in_1, &_out_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_2);
    CDD_OCAML_FREE_HEAP(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_placeholder(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_placeholder`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_placeholder(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  int32_t _in_0;
  int32_t _in_1;
  char * _out_2 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (int32_t)Int32_val(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _rc = ocaml_serde_sql_placeholder(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_2);
    CDD_OCAML_FREE_HEAP(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_pg_array_encode(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_pg_array_encode`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_pg_array_encode(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  int32_t _in_1;
  char * _out_2 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  _rc = ocaml_serde_sql_pg_array_encode(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_2);
    CDD_OCAML_FREE_HEAP(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_pg_array_decode(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_pg_array_decode`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_pg_array_decode(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  char *_in_0 = NULL;
  int32_t _in_1;
  struct ocaml_serde_node * _out_2 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _in_1 = (int32_t)Int32_val(_p1);
  _rc = ocaml_serde_sql_pg_array_decode((const char *)_in_0, _in_1, &_out_2);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_emit_create_table(value _p0, value _p1, value _p2, value _p3, value _p4);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_emit_create_table`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_emit_create_table(value _p0, value _p1, value _p2, value _p3, value _p4) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  int32_t _in_0;
  char *_in_1 = NULL;
  char *_in_2 = NULL;
  int32_t _in_3;
  const struct ocaml_serde_type_meta * _in_4;
  char * _out_5 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (int32_t)Int32_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  _in_3 = (int32_t)Int32_val(_p3);
  _in_4 = (const struct ocaml_serde_type_meta *)cdd_unbox_ocaml_serde_type_meta(_p4);
  _rc = ocaml_serde_sql_emit_create_table(_in_0, (const char *)_in_1, (const char *)_in_2, _in_3, _in_4, &_out_5);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if (_in_2) CDD_OCAML_FREE_HEAP(_in_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_5);
    CDD_OCAML_FREE_HEAP(_out_5);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_parse_create_table(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_parse_create_table`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_parse_create_table(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  char *_in_0 = NULL;
  char * _out_1 = (char *)0;
  char * _out_2 = (char *)0;
  struct ocaml_serde_type_meta * _out_3 = (struct ocaml_serde_type_meta *)0;
  (void)_tup;
  (void)_vtmp;
  {
    size_t _slen = caml_string_length(_p0);
    _in_0 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_0) {
      memcpy(_in_0, String_val(_p0), _slen);
      _in_0[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_sql_parse_create_table((const char *)_in_0, &_out_1, &_out_2, &_out_3);
  if (_in_0) CDD_OCAML_FREE_HEAP(_in_0);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _tup = caml_alloc_tuple(3u);
  {
    _vtmp = caml_copy_string(_out_1);
    CDD_OCAML_FREE_HEAP(_out_1);
    Store_field(_tup, 0u, _vtmp);
  }
  {
    _vtmp = caml_copy_string(_out_2);
    CDD_OCAML_FREE_HEAP(_out_2);
    Store_field(_tup, 1u, _vtmp);
  }
  {
    _vtmp = cdd_box_ocaml_serde_type_meta(_out_3);
    Store_field(_tup, 2u, _vtmp);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _tup);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_buf_new(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_buf_new`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_buf_new(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  size_t _in_0;
  size_t _in_1;
  struct ocaml_serde_sql_buf * _out_2 = (struct ocaml_serde_sql_buf *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (size_t)Long_val(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _rc = ocaml_serde_sql_buf_new(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_sql_buf(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_buf_close(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_buf_close`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_buf_close(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_sql_buf * _in_0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_sql_buf *)cdd_unbox_ocaml_serde_sql_buf(_p0);
  _rc = ocaml_serde_sql_buf_close(_in_0);
  {
    struct cdd_wrap_ocaml_serde_sql_buf *_dw = (struct cdd_wrap_ocaml_serde_sql_buf *)Data_custom_val(_p0);
    _dw->ptr = NULL;
  }
  (void)_rc;
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_buf_dims(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_buf_dims`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_buf_dims(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_sql_buf * _in_0;
  size_t _out_1 = (size_t)0;
  size_t _out_2 = (size_t)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_sql_buf *)cdd_unbox_ocaml_serde_sql_buf(_p0);
  _rc = ocaml_serde_sql_buf_dims(_in_0, &_out_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _tup = caml_alloc_tuple(2u);
  {
    _vtmp = Val_long((long)(_out_1));
    Store_field(_tup, 0u, _vtmp);
  }
  {
    _vtmp = Val_long((long)(_out_2));
    Store_field(_tup, 1u, _vtmp);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _tup);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_buf_set_col_name(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_buf_set_col_name`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_buf_set_col_name(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_sql_buf * _in_0;
  size_t _in_1;
  char *_in_2 = NULL;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_sql_buf *)cdd_unbox_ocaml_serde_sql_buf(_p0);
  _in_1 = (size_t)Long_val(_p1);
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_sql_buf_set_col_name(_in_0, _in_1, (const char *)_in_2);
  if (_in_2) CDD_OCAML_FREE_HEAP(_in_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_buf_get_col_name(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_buf_get_col_name`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_buf_get_col_name(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_sql_buf * _in_0;
  size_t _in_1;
  char * _out_2 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_sql_buf *)cdd_unbox_ocaml_serde_sql_buf(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _rc = ocaml_serde_sql_buf_get_col_name(_in_0, _in_1, &_out_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_2);
    CDD_OCAML_FREE_HEAP(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_buf_set_scalar(value _p0, value _p1, value _p2, value _p3, value _p4, value _p5);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_buf_set_scalar`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_buf_set_scalar(value _p0, value _p1, value _p2, value _p3, value _p4, value _p5) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam1(_p5);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_sql_buf * _in_0;
  size_t _in_1;
  size_t _in_2;
  int32_t _in_3;
  int64_t _in_4;
  double _in_5;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_sql_buf *)cdd_unbox_ocaml_serde_sql_buf(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _in_2 = (size_t)Long_val(_p2);
  _in_3 = (int32_t)Int32_val(_p3);
  _in_4 = (int64_t)Int64_val(_p4);
  _in_5 = (double)Double_val(_p5);
  _rc = ocaml_serde_sql_buf_set_scalar(_in_0, _in_1, _in_2, _in_3, _in_4, _in_5);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_buf_set_scalar_byte(value *argv, int argn);
#endif
/**
 * @brief Bytecode trampoline (>5 arguments) for `ocaml_serde_sql_buf_set_scalar`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_buf_set_scalar_byte(value *argv, int argn) {
  (void)argn;
  return cdd_ocaml_nat_ocaml_serde_sql_buf_set_scalar(argv[0], argv[1], argv[2], argv[3], argv[4], argv[5]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_buf_set_i128(value _p0, value _p1, value _p2, value _p3);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_buf_set_i128`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_buf_set_i128(value _p0, value _p1, value _p2, value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_sql_buf * _in_0;
  size_t _in_1;
  size_t _in_2;
  struct ocaml_serde_i128_pod _in_3;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_sql_buf *)cdd_unbox_ocaml_serde_sql_buf(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _in_2 = (size_t)Long_val(_p2);
  cdd_ml_to_c_ocaml_serde_i128_pod(_p3, &_in_3);
  _rc = ocaml_serde_sql_buf_set_i128(_in_0, _in_1, _in_2, &_in_3);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_buf_set_decimal(value _p0, value _p1, value _p2, value _p3);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_buf_set_decimal`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_buf_set_decimal(value _p0, value _p1, value _p2, value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_sql_buf * _in_0;
  size_t _in_1;
  size_t _in_2;
  struct ocaml_serde_decimal_pod _in_3;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_sql_buf *)cdd_unbox_ocaml_serde_sql_buf(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _in_2 = (size_t)Long_val(_p2);
  cdd_ml_to_c_ocaml_serde_decimal_pod(_p3, &_in_3);
  _rc = ocaml_serde_sql_buf_set_decimal(_in_0, _in_1, _in_2, &_in_3);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_buf_set_bytes(value _p0, value _p1, value _p2, value _p3, value _p4, value _p5);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_buf_set_bytes`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_buf_set_bytes(value _p0, value _p1, value _p2, value _p3, value _p4, value _p5) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam1(_p5);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  struct ocaml_serde_sql_buf * _in_0;
  size_t _in_1;
  size_t _in_2;
  int32_t _in_3;
  uint8_t *_in_4 = NULL;
  size_t _in_5;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (struct ocaml_serde_sql_buf *)cdd_unbox_ocaml_serde_sql_buf(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _in_2 = (size_t)Long_val(_p2);
  _in_3 = (int32_t)Int32_val(_p3);
  {
    size_t _blen = caml_string_length(_p4);
    _in_4 = (uint8_t *)CDD_OCAML_MALLOC(_blen + 1u);
    if (_in_4) {
      memcpy(_in_4, Bytes_val(_p4), _blen);
      _in_4[_blen] = 0u;
    }
  }
  _in_5 = (size_t)Long_val(_p5);
  _rc = ocaml_serde_sql_buf_set_bytes(_in_0, _in_1, _in_2, _in_3, (const uint8_t *)_in_4, _in_5);
  if (_in_4) CDD_OCAML_FREE_HEAP(_in_4);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_buf_set_bytes_byte(value *argv, int argn);
#endif
/**
 * @brief Bytecode trampoline (>5 arguments) for `ocaml_serde_sql_buf_set_bytes`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (6).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_buf_set_bytes_byte(value *argv, int argn) {
  (void)argn;
  return cdd_ocaml_nat_ocaml_serde_sql_buf_set_bytes(argv[0], argv[1], argv[2], argv[3], argv[4], argv[5]);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_buf_get_cell(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_buf_get_cell`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_buf_get_cell(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_sql_buf * _in_0;
  size_t _in_1;
  size_t _in_2;
  int32_t _out_3 = (int32_t)0;
  int64_t _out_4 = (int64_t)0;
  double _out_5 = (double)0;
  struct ocaml_serde_i128_pod _out_6;
  struct ocaml_serde_decimal_pod _out_7;
  uint8_t *_out_8 = NULL;
  size_t _out_9 = 0;
  (void)_tup;
  (void)_vtmp;
  memset(&_out_6, 0, sizeof(_out_6));
  memset(&_out_7, 0, sizeof(_out_7));
  _in_0 = (const struct ocaml_serde_sql_buf *)cdd_unbox_ocaml_serde_sql_buf(_p0);
  _in_1 = (size_t)Long_val(_p1);
  _in_2 = (size_t)Long_val(_p2);
  _rc = ocaml_serde_sql_buf_get_cell(_in_0, _in_1, _in_2, &_out_3, &_out_4, &_out_5, &_out_6, &_out_7, &_out_8, &_out_9);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _tup = caml_alloc_tuple(6u);
  {
    _vtmp = caml_copy_int32((int32_t)(_out_3));
    Store_field(_tup, 0u, _vtmp);
  }
  {
    _vtmp = caml_copy_int64((int64_t)(_out_4));
    Store_field(_tup, 1u, _vtmp);
  }
  {
    _vtmp = caml_copy_double((double)(_out_5));
    Store_field(_tup, 2u, _vtmp);
  }
  {
    _vtmp = cdd_c_to_ml_ocaml_serde_i128_pod(&_out_6);
    Store_field(_tup, 3u, _vtmp);
  }
  {
    _vtmp = cdd_c_to_ml_ocaml_serde_decimal_pod(&_out_7);
    Store_field(_tup, 4u, _vtmp);
  }
  {
    _vtmp = caml_alloc_initialized_string(_out_9, (const char *)_out_8);
    CDD_OCAML_FREE_HEAP(_out_8);
    Store_field(_tup, 5u, _vtmp);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _tup);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_cell_to_literal(value _p0, value _p1, value _p2, value _p3);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_cell_to_literal`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_cell_to_literal(value _p0, value _p1, value _p2, value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  int32_t _in_0;
  const struct ocaml_serde_sql_buf * _in_1;
  size_t _in_2;
  size_t _in_3;
  char * _out_4 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (int32_t)Int32_val(_p0);
  _in_1 = (const struct ocaml_serde_sql_buf *)cdd_unbox_ocaml_serde_sql_buf(_p1);
  _in_2 = (size_t)Long_val(_p2);
  _in_3 = (size_t)Long_val(_p3);
  _rc = ocaml_serde_sql_cell_to_literal(_in_0, _in_1, _in_2, _in_3, &_out_4);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_4);
    CDD_OCAML_FREE_HEAP(_out_4);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_cell_of_literal(value _p0, value _p1, value _p2, value _p3, value _p4);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_cell_of_literal`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_cell_of_literal(value _p0, value _p1, value _p2, value _p3, value _p4) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  int32_t _in_0;
  char *_in_1 = NULL;
  struct ocaml_serde_sql_buf * _in_2;
  size_t _in_3;
  size_t _in_4;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (int32_t)Int32_val(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _in_2 = (struct ocaml_serde_sql_buf *)cdd_unbox_ocaml_serde_sql_buf(_p2);
  _in_3 = (size_t)Long_val(_p3);
  _in_4 = (size_t)Long_val(_p4);
  _rc = ocaml_serde_sql_cell_of_literal(_in_0, (const char *)_in_1, _in_2, _in_3, _in_4);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_buf_to_dom(value _p0);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_buf_to_dom`.
 * @param _p0 Input OCaml value 0.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_buf_to_dom(value _p0) {
  CAMLparam1(_p0);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_sql_buf * _in_0;
  struct ocaml_serde_node * _out_1 = (struct ocaml_serde_node *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_sql_buf *)cdd_unbox_ocaml_serde_sql_buf(_p0);
  _rc = ocaml_serde_sql_buf_to_dom(_in_0, &_out_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_node(_out_1);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_buf_from_dom(value _p0, value _p1);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_buf_from_dom`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_buf_from_dom(value _p0, value _p1) {
  CAMLparam2(_p0, _p1);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_node * _in_0;
  char *_in_1 = NULL;
  struct ocaml_serde_sql_buf * _out_2 = (struct ocaml_serde_sql_buf *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_node *)cdd_unbox_ocaml_serde_node(_p0);
  {
    size_t _slen = caml_string_length(_p1);
    _in_1 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_1) {
      memcpy(_in_1, String_val(_p1), _slen);
      _in_1[_slen] = '\0';
    }
  }
  _rc = ocaml_serde_sql_buf_from_dom(_in_0, (const char *)_in_1, &_out_2);
  if (_in_1) CDD_OCAML_FREE_HEAP(_in_1);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_sql_buf(_out_2);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_hydrate_c_inst(value _p0, value _p1, value _p2, value _p3);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_hydrate_c_inst`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_hydrate_c_inst(value _p0, value _p1, value _p2, value _p3) {
  CAMLparam4(_p0, _p1, _p2, _p3);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_type_meta * _in_0;
  const struct ocaml_serde_sql_buf * _in_1;
  size_t _in_2;
  int32_t _in_3;
  struct ocaml_serde_c_inst * _out_4 = (struct ocaml_serde_c_inst *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_type_meta *)cdd_unbox_ocaml_serde_type_meta(_p0);
  _in_1 = (const struct ocaml_serde_sql_buf *)cdd_unbox_ocaml_serde_sql_buf(_p1);
  _in_2 = (size_t)Long_val(_p2);
  _in_3 = (int32_t)Int32_val(_p3);
  _rc = ocaml_serde_sql_hydrate_c_inst(_in_0, _in_1, _in_2, _in_3, &_out_4);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = cdd_box_ocaml_serde_c_inst(_out_4);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_dehydrate_c_inst(value _p0, value _p1, value _p2);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_dehydrate_c_inst`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_dehydrate_c_inst(value _p0, value _p1, value _p2) {
  CAMLparam3(_p0, _p1, _p2);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  const struct ocaml_serde_c_inst * _in_0;
  struct ocaml_serde_sql_buf * _in_1;
  size_t _in_2;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (const struct ocaml_serde_c_inst *)cdd_unbox_ocaml_serde_c_inst(_p0);
  _in_1 = (struct ocaml_serde_sql_buf *)cdd_unbox_ocaml_serde_sql_buf(_p1);
  _in_2 = (size_t)Long_val(_p2);
  _rc = ocaml_serde_sql_dehydrate_c_inst(_in_0, _in_1, _in_2);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, Val_unit);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_build_dml(value _p0, value _p1, value _p2, value _p3, value _p4, value _p5, value _p6);
#endif
/**
 * @brief Native OCaml 5.5 C stub for `ocaml_serde_sql_build_dml`.
 * @param _p0 Input OCaml value 0.
 * @param _p1 Input OCaml value 1.
 * @param _p2 Input OCaml value 2.
 * @param _p3 Input OCaml value 3.
 * @param _p4 Input OCaml value 4.
 * @param _p5 Input OCaml value 5.
 * @param _p6 Input OCaml value 6.
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_build_dml(value _p0, value _p1, value _p2, value _p3, value _p4, value _p5, value _p6) {
  CAMLparam5(_p0, _p1, _p2, _p3, _p4);
  CAMLxparam2(_p5, _p6);
  CAMLlocal3(_res, _tup, _vtmp);
  ocaml_serde_error_t _rc;
  int32_t _in_0;
  int32_t _in_1;
  char *_in_2 = NULL;
  char *_in_3 = NULL;
  char *_in_4 = NULL;
  size_t _in_5;
  int64_t _in_6;
  char * _out_7 = (char *)0;
  (void)_tup;
  (void)_vtmp;
  _in_0 = (int32_t)Int32_val(_p0);
  _in_1 = (int32_t)Int32_val(_p1);
  {
    size_t _slen = caml_string_length(_p2);
    _in_2 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_2) {
      memcpy(_in_2, String_val(_p2), _slen);
      _in_2[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p3);
    _in_3 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_3) {
      memcpy(_in_3, String_val(_p3), _slen);
      _in_3[_slen] = '\0';
    }
  }
  {
    size_t _slen = caml_string_length(_p4);
    _in_4 = (char *)CDD_OCAML_MALLOC(_slen + 1u);
    if (_in_4) {
      memcpy(_in_4, String_val(_p4), _slen);
      _in_4[_slen] = '\0';
    }
  }
  _in_5 = (size_t)Long_val(_p5);
  _in_6 = (int64_t)Int64_val(_p6);
  _rc = ocaml_serde_sql_build_dml(_in_0, _in_1, (const char *)_in_2, (const char *)_in_3, (const char *)_in_4, _in_5, _in_6, &_out_7);
  if (_in_2) CDD_OCAML_FREE_HEAP(_in_2);
  if (_in_3) CDD_OCAML_FREE_HEAP(_in_3);
  if (_in_4) CDD_OCAML_FREE_HEAP(_in_4);
  if ((int)_rc != 0) {
    _res = caml_alloc(1u, 1);
    Store_field(_res, 0u, Val_long((long)_rc));
    CAMLreturn(_res);
  }
  {
    _vtmp = caml_copy_string(_out_7);
    CDD_OCAML_FREE_HEAP(_out_7);
  }
  _res = caml_alloc(1u, 0);
  Store_field(_res, 0u, _vtmp);
  CAMLreturn(_res);
}

#if !defined(CDD_OCAML_HAS_STUBS_HEADER)
value cdd_ocaml_nat_ocaml_serde_sql_build_dml_byte(value *argv, int argn);
#endif
/**
 * @brief Bytecode trampoline (>5 arguments) for `ocaml_serde_sql_build_dml`.
 * @param argv OCaml bytecode argument vector.
 * @param argn Argument count (7).
 * @return Marshaled OCaml result value.
 */
value cdd_ocaml_nat_ocaml_serde_sql_build_dml_byte(value *argv, int argn) {
  (void)argn;
  return cdd_ocaml_nat_ocaml_serde_sql_build_dml(argv[0], argv[1], argv[2], argv[3], argv[4], argv[5], argv[6]);
}

