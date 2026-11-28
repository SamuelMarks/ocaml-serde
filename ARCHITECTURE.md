# `ocaml-serde` Architecture

`ocaml-serde` unifies bidirectional serialization and deserialization across JSON/DOM, C89 structs / OCaml classes / OCaml records, Enum-String wire codecs, and 5-dialect SQL DDL/DML/hydration over a single **ISO C89** engine ([`../cdd-c`](../cdd-c)) and a zero-runtime-dependency **OCaml 5.5+** SDK.

---

## 1. End-to-End Layered Architecture

```text
+==============================================================================+
|                         ECOSYSTEM CONSUMERS                                  |
|  +------------------+  +-------------------+  +---------------------------+  |
|  |   ../cdd-ocaml   |  |   ../ocaml-orm    |  |   ../c-rest-framework &   |  |
|  | Codec_gen emits  |  | Implements        |  |   ../ocaml-abstract-http  |  |
|  | calls targeting  |  | Sql.EXECUTOR for  |  | Zero-copy JSON_Value *    |  |
|  | Ocaml_serde.     |  | Sql.Make_driver   |  | handoff via Raw_ptr &     |  |
|  | Runtime          |  | (zero -lparson)   |  | C_struct.of_c_type_info   |  |
|  +--------+---------+  +---------+---------+  +-------------+-------------+  |
+===========|======================|==========================|================+
            v                      v                          v
+==============================================================================+
|                    OCAML 5.5+ SAFE TYPED SDK (lib/)                          |
|                                                                              |
|  +------------------------------------------------------------------------+  |
|  | Diagnostics & Numerics: Span, Error, Result_syntax, Int128, Decimal,   |  |
|  |                         Number, Payload (Bigstring), Parse_options     |  |
|  +------------------------------------------------------------------------+  |
|  | Axis 1 (JSON & DOM):    Json_value, Dom (('own,'perm) t), Raw_ptr,     |  |
|  |                         Pointer, Jsonpath, Patch, Json_schema,         |  |
|  |                         Ndjson, Push_parser                            |  |
|  +------------------------------------------------------------------------+  |
|  | Axis 2 (Record/Class/C):Field_attr, Scalar, Record (GADT + Union +     |  |
|  |                         fix + Make), Class_serde, C_struct, Runtime    |  |
|  +------------------------------------------------------------------------+  |
|  | Axis 3 (Enum & Case):   Case_rule (10 rules), Enum (wire/alias/other)  |  |
|  +------------------------------------------------------------------------+  |
|  | Axis 4 (5-Dialect SQL): Sql_dialect, Sql_value, Sql_array, Sql_ddl,    |  |
|  |                         Sql_dml, Sql (Shape GADT + Make_driver)        |  |
|  +------------------------------------------------------------------------+  |
|  | OCaml 5.5 Native:       Domains (Multicore), Effects, Classes (OOP)    |  |
|  +------------------------------------------------------------------------+  |
+======================+====================================+==================+
                       |                                    |
     Primary Zero-Dep Path                      Optional Dynamic Path
     (package: ocaml-serde)                     (package: ocaml-serde-ctypes)
                       |                                    |
                       v                                    v
+--------------------------------------+  +------------------------------------+
| Generated OCaml 5.5 external FFI     |  | Generated Ctypes.Foreign Bindings  |
| - lib/raw/raw_ffi.{mli,ml}           |  | - lib_ctypes/ocaml_serde_ctypes.*  |
| - src/generated/ocaml_serde_c_stubs.c|  | - lib_ctypes/*_ctypes_stubs.c      |
| (`cdd-c bind -l ocaml5,ir`)          |  | (`cdd-c bind -l ocaml`)            |
+------------------+-------------------+  +-----------------+------------------+
                   |                                        |
                   +-------------------+--------------------+
                                       v
+==============================================================================+
|             STRONGLY-TYPED ISO C89 FFI FACADE (libocaml_serde_c)             |
|  Headers: include/ocaml_serde_{export,error,types,ffi}.h                     |
|  Sources: src/c/ocaml_serde_{alloc,dom_value,dom_object,dom_array,           |
|           json_parse_ser,json_query_patch,json_schema_stream,                |
|           case_enum,reflect_struct,sql}.c                                    |
|                                                                              |
|  * Every function returns ocaml_serde_error_t with OCAML_SERDE_NO_DISCARD    |
|  * 8 distinct opaque handle structs (zero void * handle aliasing)            |
|  * Reference-counted ocaml_serde_dom_root + uint64_t mutation_epoch          |
|  * Tracked allocator + deterministic countdown OOM injection                 |
+======================================+=======================================+
                                       v
+==============================================================================+
|             NATIVE C89 ENGINE: ../cdd-c (libc_cdd.a — ZERO parson)           |
|  * cdd_json_* (RFC 8259, JSONC, RFC 8785 JCS, Pointer, JSONPath, Patch,      |
|    Draft 2020-12 / OpenAPI 3.2 Schema, NDJSON, Incremental Push Parser)      |
|  * cdd_serde_* (10 @serde case rules, string replacement, wire attributes)   |
|  * cdd_reflect_* & cdd_enum_info (C89 struct/enum reflection, form, CLI)     |
|  * SQL DDL parser/emitter, parameterized DML, PostgreSQL & JSON array codecs |
|  * Transitive C89 archives: libcfs.a, libc89stringutils.a, libc_str_span.a   |
+==============================================================================+
```

---

## 2. Native `../cdd-c` C89 Foundation (Zero `parson`)

`ocaml-serde` links directly against [`../cdd-c`](../cdd-c) (`libc_cdd.a`) and strictly forbids any legacy `parson` target or header in [`CMakeLists.txt`](./CMakeLists.txt):

```cmake
if(TARGET parson)
  message(FATAL_ERROR "Forbidden parson target detected; ocaml-serde must use cdd-c natively")
endif()
```

During CMake configuration, sibling directories (`../cdd-c`, `../c-fs`, `../c89stringutils`, `../c-str-span`, `../greatest`) are discovered automatically on local disk for 100% offline reproducible builds, falling back to `FetchContent` only if absent.

All C sources in `src/c/` compile under strict ISO C89 (`-std=c90 -pedantic -Wall -Wextra -Werror -Wdeclaration-after-statement -Wmissing-prototypes -Wstrict-prototypes -Wold-style-definition -Wwrite-strings -Wcast-qual -Wshadow -Wconversion -Wpointer-arith -Wnested-externs`).

---

## 3. Strongly-Typed ISO C89 FFI Facade

The public C header layer in [`include/`](./include/ocaml_serde_ffi.h) is specifically structured so automated binding generators produce safe, idiomatic OCaml bindings without manual C glue:

- **Uniform Enum Return Convention**: Every C facade function returns `ocaml_serde_error_t` (`0 = OCAML_SERDE_OK`, `1..25` typed error codes) and carries `OCAML_SERDE_NO_DISCARD` (`[[nodiscard]]` / `__attribute__((warn_unused_result))` / `_Check_return_`). Output values are written strictly through typed out-parameters (`T *out_*`).
- **Eight Distinct Opaque Handle Types**: Instead of untyped `void *` pointers, [`include/ocaml_serde_types.h`](./include/ocaml_serde_types.h) declares 8 distinct incomplete struct types:
  1. `ocaml_serde_node_t` (`JSON_Value *` DOM node)
  2. `ocaml_serde_obj_t` (`JSON_Object *` view)
  3. `ocaml_serde_arr_t` (`JSON_Array *` view)
  4. `ocaml_serde_push_t` (`cdd_json_push_parser` state machine)
  5. `ocaml_serde_enum_meta_t` (`cdd_enum_info` descriptor)
  6. `ocaml_serde_type_meta_t` (`cdd_type_info` struct descriptor)
  7. `ocaml_serde_c_inst_t` (live reflected C89 struct instance)
  8. `ocaml_serde_sql_buf_t` (tabular multi-row/multi-column SQL cell buffer)
- **Fixed-Width Pure POD Records**: Fixed-size C structs (`ocaml_serde_i128_pod_t`, `ocaml_serde_u128_pod_t`, `ocaml_serde_decimal_pod_t`, `ocaml_serde_parse_opts_pod_t`, `ocaml_serde_parse_err_pod_t`, `ocaml_serde_loc_pod_t`, `ocaml_serde_field_spec_pod_t`) contain exclusively explicit-width integers and `double`, marshaling directly to typed OCaml records.
- **Unlocked Multicore Execution (`@blocking`)**: Bulk parse, serialization, and file I/O entrypoints (`ocaml_serde_json_parse_bigstring`, `ocaml_serde_json_parse_file`, `ocaml_serde_json_serialize_bigstring`, `ocaml_serde_json_write_file`) carry `@blocking` annotations so `cdd-c bind` emits `caml_release_runtime_system()` / `caml_acquire_runtime_system()` around the C work.

---

## 4. Reference-Counted Envelopes & Mutation-Epoch Handle Safety

A classic hazard in zero-copy C DOM bindings is **dangling child pointers**:
1. An OCaml program parses a root `Dom.t` and extracts a child `Dom.t` (or `Dom.Obj.obj` / `Dom.Arr.arr`).
2. Either the OCaml GC collects the root `Dom.t` while the child is still reachable, **or** the caller mutates the parent object/array (`remove`, `clear`, `replace`, `into_json_value_ptr`), freeing the C `JSON_Value *` to which the child handle points.

`ocaml-serde` eliminates both hazards deterministically in [`src/c/ocaml_serde_internal.h`](./src/c/ocaml_serde_internal.h) without copying subtrees on read:

```text
  Root Handle (owned, rw)             Child Handle (borrowed, rw)
  +------------------------+          +-------------------------+
  | root: 0x7f01 ----------+----+---->| root: 0x7f01            |
  | val:  JSON_Value (root)|    |     | val:  JSON_Value (child)|
  | is_root_handle: 1      |    |     | is_root_handle: 0       |
  | snapshot_epoch: 0      |    |     | snapshot_epoch: 4       |
  +------------------------+    |     +-------------------------+
                                v
                 +------------------------------+
                 | struct ocaml_serde_dom_root   |
                 |  root_val: JSON_Value *       |
                 |  owns_root: 1                 |
                 |  is_mutable: 1                |
                 |  ref_count: 2                 |
                 |  mutation_epoch: 4            |
                 +------------------------------+
```

1. **Shared Root Reference Counting (`ref_count`)**: Every `ocaml_serde_node_t`, `ocaml_serde_obj_t`, and `ocaml_serde_arr_t` increments `root->ref_count` on creation and decrements it on `close` or OCaml GC custom-block finalization. `json_value_free(root->root_val)` runs only when `ref_count == 0` **and** `owns_root != 0`.
2. **Mutation Epoch Validation (`mutation_epoch` vs `snapshot_epoch`)**: Non-root child handles snapshot `root->mutation_epoch` when minted. Any destructive parent operation (`obj_remove`, `obj_clear`, replacing an existing key in `obj_set`, `arr_replace`, `arr_remove`, `arr_clear`, `pointer_set`, `pointer_remove`, or `node_into_ptr`) increments `root->mutation_epoch`. Subsequent access through a stale child handle sees `node->snapshot_epoch != root->mutation_epoch` and returns `OCAML_SERDE_ERROR_INVALIDATED_HANDLE` (`Error.Invalidated_handle`) instead of touching freed C memory.
3. **Compile-Time + Runtime Permission Guards**: Phantom types `('own, 'perm) Dom.t` prevent calling mutators on `('own, Dom.ro) Dom.t` at compile time, while `root->is_mutable` enforces `OCAML_SERDE_ERROR_BORROWED_IMMUTABLE` (`Error.Borrowed_immutable`) across FFI boundaries.
4. **Ref-Counted Struct Reflection (`ocaml_serde_type_core`)**: Similarly, `ocaml_serde_c_inst_t` retains a reference count on `ocaml_serde_type_core`, guaranteeing `cdd_type_info` metadata outlives every live C struct instance across arbitrary GC cycles.

---

## 5. Dual `cdd-c bind` Code Generation Pipeline

[`scripts/generate_bindings.sh`](./scripts/generate_bindings.sh) drives `cdd-c bind` over `include/` to emit **7 committed artifacts** verified for zero byte drift (`make regen-check`):

| Generated Artifact | Target Mode | Role |
|---|---|---|
| `ffi/ocaml_serde_ffi.json` | `-l ir` | Normalized C89 header intermediate representation |
| `src/generated/ocaml_serde_c_stubs.c` | `-l ocaml5` | Custom-block C stubs (`CAMLparam*`/`CAMLreturn*`, GC finalizers, `caml_release_runtime_system`) |
| `lib/raw/raw_ffi.mli` & `lib/raw/raw_ffi.ml` | `-l ocaml5` | Zero-dependency OCaml 5.5 `external` declarations (`Raw_ffi`) |
| `lib_ctypes/ocaml_serde_ctypes.{mli,ml}` & `*_stubs.c` | `-l ocaml` | Optional `ctypes` / `ctypes.foreign` bindings (`Ocaml_serde_ctypes`) + `lift_result` bridge |

Notably, `src/generated/ocaml_serde_c_stubs.c` is compile-checked in **two** modes during `make build-c`:
1. `-DCDD_OCAML_STUB_STANDALONE -std=c90 -pedantic -Werror` (allowing 100% C89 standalone unit and branch coverage testing in `tests/c/test_c_stubs_standalone.c` without requiring the OCaml runtime), and
2. Against OCaml 5.5's C11 `<caml/*.h>` headers (`-std=c11 -Wall -Wextra -Werror`).

---

## 6. Canonical Single-`libc_cdd.a` Ecosystem Linkage

Across the broader OCaml/C stack, multiple libraries interact with `cdd-c` structures:

- **`ocaml-serde`** builds and exports `libocaml_serde_c.a`, `libc_cdd.a`, `libcfs.a`, `libc89stringutils.a`, and `libc_str_span.a` via `c_library_flags.sexp`, serving as the **canonical OCaml owner of `libc_cdd.a`**.
- **[`../ocaml-orm`](../ocaml-orm)** links alongside `ocaml-serde` without legacy `-lparson` duplicate symbol collisions (`ld` / `LNK2005`), sharing identical `Decimal.t` (`c_orm_decimal_t` / 4-limb base-$10^9$ layout) and plugging into `Ocaml_serde.Sql.Make_driver`.
- **[`../cdd-ocaml`](../cdd-ocaml)** generates OpenAPI client/server codecs via `Codec_gen` configured with `~runtime_module:"Ocaml_serde.Runtime"`, routing JSON parsing and serialization straight through `cdd-c` FFI with zero external OPAM JSON libraries.
- **[`../c-rest-framework`](../c-rest-framework)** and **[`../ocaml-abstract-http`](../ocaml-abstract-http)** exchange live `JSON_Value *` trees via `Ocaml_serde.Raw_ptr` (`take_json_value`, `borrow_json_value_ro`, `borrow_json_value_rw`, `into_json_value_ptr`) and static `cdd_type_info *` descriptors via `Ocaml_serde.C_struct.of_c_type_info_ptr` with **zero re-parsing**.

---

## 7. Deterministic OOM Injection & 100% Quality Gates

Every allocation inside `src/c/` and `cdd-c`'s JSON/reflection hooks routes through [`src/c/ocaml_serde_alloc.c`](./src/c/ocaml_serde_alloc.c):

- `ocaml_serde_test_set_fail_alloc_at(k)` arms a deterministic countdown failing the $k$-th allocation with `NULL`.
- `ocaml_serde_test_reset_alloc(&live_blocks)` disables fault injection and reports exact unfreed internal heap blocks.
- `tests/c/test_c_oom_sweep.c` sweeps $k = 1 \dots N$ across every allocating FFI entrypoint, proving every error path returns `OCAML_SERDE_ERROR_MEMORY` cleanly and leaks `0` bytes.

Alongside OOM sweeps, the build enforces:
- **100.00% C89 test & doc coverage** (`scripts/generate_undercovered.py --doc --cov`, `gcovr`, Doxygen `WARN_AS_ERROR = YES`),
- **100.00% OCaml 5.5 test & doc coverage** (`tools/check_coverage.exe` over Bisect Cobertura XML + per-file point summary, and `tools/check_doc_coverage.exe` + `dune build @doc` fatal odoc warnings),
- **AST-level C89 return checking** (`scripts/check_enum_returns_clang.py` banning non-enum returns, missing `OCAML_SERDE_NO_DISCARD`, and `(void)fn(...)` discards), and
- **Safe OCaml subset auditing** (`tools/check_no_unsafe.exe` banning `Obj`, `unsafe_*`, partial unwraps, `assert`, `raise`/`failwith`, polymorphic `compare`, and warning/coverage suppressions).
