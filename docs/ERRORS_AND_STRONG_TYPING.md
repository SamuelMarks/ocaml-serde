# Closed Error Model, Strong Typing & Quality Gates

`ocaml-serde` is engineered around **total functions**, **zero unchecked exceptions**, **zero unsafe casts**, **compile-time phantom/GADT invariants**, and **100.00% verified documentation and test coverage** across both ISO C89 and OCaml 5.5+.

---

## 1. Single Closed Algebraic Error Type (`Error.t` & `Span.t`)

Every fallible operation across JSON/DOM, Struct/Class/Record, Enum, SQL, and Ctypes lifts into a single closed diagnostic type `Ocaml_serde.Error.t` — eliminating `exn` stringly-typed catch-alls and open polymorphic error tangles:

```ocaml
type t = {
  code : Error.code;               (* Closed 28-variant algebraic discriminator *)
  message : string;                (* Human-readable diagnostic explanation *)
  path : string list;              (* Outermost-first traversal breadcrumbs, e.g. ["users"; "[2]"; "email"] *)
  column_or_field : string option; (* Leaf SQL column or record field identifier *)
  span : Span.t option;            (* 1-based line, 1-based column, 0-based byte_offset *)
}
```

### All 28 Closed `Error.code` Variants

| Axis / Domain | Variants |
|---|---|
| **Allocation / System / I/O** | `Memory`, `Invalid_argument`, `Io`, `System`, `Not_found`, `Not_supported`, `Buffer_too_small` |
| **JSON / Lexical / Schema / Patch** | `Parse`, `Duplicate_key`, `Max_depth`, `Schema_validation`, `Patch_test_failed` |
| **Struct / Class / Record / Enum** | `Type_mismatch`, `Missing_field`, `Unknown_field`, `Unknown_variant`, `Skipped_variant`, `Out_of_bounds`, `Numeric_overflow`, `Constraint_violation` |
| **5-Dialect SQL** | `Sql_syntax`, `Sql_type_mismatch`, `Sql_expected_single_row`, `Sql_unexpected_null`, `Sql_empty_array_in_clause` |
| **FFI Handle Lifetimes** | `Closed_handle`, `Invalidated_handle`, `Borrowed_immutable` |

### Contextual Breadcrumb Enrichment & `Result_syntax`

As decoders traverse nested objects, arrays, and SQL rows, errors are enriched functionally via `Error.with_field`, `Error.with_index`, `Error.with_column`, and `Error.with_span`, formatting paths as `$.users[2].email` via `Error.format_path`:

```ocaml
open Ocaml_serde
open Result_syntax

let load_and_check (raw : string) : (int, Error.t) result =
  let* jv = Json_value.of_string ~source:"request.json" raw in
  let* items = Json_value.find "items" jv |> Result.map_error (Error.with_field "root") in
  let* xs = Json_value.as_list items in
  let+ parsed = map_array Json_value.as_int (Array.of_list xs) in
  Array.fold_left ( + ) 0 parsed
```

`Result_syntax.protect ~finally body` guarantees deterministic resource cleanup (`Dom.close`, `Push_parser.close`, `C_struct.close_inst`) regardless of whether `body ()` returns `Ok` or `Error`, preserving the primary `Error` if both `body` and `finally` fail.

---

## 2. Phantom Types & GADT Compile-Time Guarantees

`ocaml-serde` pushes state-machine, mutability, and cardinality checks to the OCaml 5.5 typechecker:

1. **DOM Ownership & Mutability (`('own, 'perm) Dom.t`)**:
   - `Dom.Obj.set`, `Dom.Obj.remove`, `Dom.Arr.append`, `Pointer.set_dom`, etc. require `('own, Dom.rw) Dom.t` (or `obj`/`arr`). Passing a `Dom.read_only` view or `Raw_ptr.borrow_json_value_ro` handle is a **compile-time type error**.
   - `Raw_ptr.into_json_value_ptr` requires `(Dom.owned, 'perm) Dom.t`, statically rejecting `Dom.borrowed` child views.
2. **Reflected C89 Struct Identity (`!'s C_struct.schema` & `!'s C_struct.inst`)**:
   - Invariant type parameter `!'s` prevents mixing instances or bridges belonging to distinct C struct layouts.
3. **Applicative Record & Class Builders (`('r, 'ctor) Record.builder`)**:
   - Each `Record.field` peels one parameter `'a -> 'rest` off `'ctor`; `Record.seal` accepts **only** a fully saturated `('r, 'r) builder`, making omitted or out-of-order constructor arguments unrepresentable.
4. **Unified Scalar & SQL Shape GADTs (`'a Scalar.t`, `('a, 'card) Sql.Shape.t`)**:
   - `Sql.hydrate_row` statically requires `('a, Sql.one) Sql.Shape.t`, preventing multi-row shapes (`Sql.many`) from being hydrated from a single row.

---

## 3. Statically Enforced Safe OCaml Subset (`check_no_unsafe.exe`)

All OCaml code in `lib/`, `lib_ctypes/`, `bin/`, `tools/`, and `test/` compiles with `-w +A -warn-error +A -strict-sequence -strict-formats` and is audited by [`tools/check_no_unsafe.ml`](../tools/check_no_unsafe.ml), which rejects any occurrence of:

- **Memory unsafety**: `Obj.*` (`Obj.magic`, `Obj.repr`, `Obj.obj`) and any `*.unsafe_*` function (`String.unsafe_get`, `Bytes.unsafe_set`, `Array.unsafe_get`, etc.).
- **Partial unwraps**: `Option.get`, `Result.get_ok`, `Result.get_error`, `List.hd`, `List.tl`.
- **Unchecked exceptions & assertions**: `failwith`, `invalid_arg`, `raise`, `raise_notrace`, `assert`, `assert false`.
- **Polymorphic comparison traps**: `Stdlib.compare` and unqualified `compare` (preventing runtime crashes on closures, GADTs, or custom C blocks; explicit `Int.compare`, `String.compare`, `Span.compare`, etc. are required).
- **Process termination in libraries**: `exit` / `Stdlib.exit` outside CLI/test entrypoints.
- **Warning or coverage suppressions**: `[@warning "-..."]`, `[@coverage off]`, and `(* BISECT-IGNORE *)`.

---

## 4. ISO C89 AST & Sanitizer Enforcement

On the C89 side (`include/`, `src/c/`):

1. **`scripts/check_enum_returns_clang.py` (libclang AST Verifier)**:
   Parses every translation unit and header with `libclang` (`-std=c90`) and verifies:
   - Every C function (except `malloc`/`free` signature callbacks) returns the `ocaml_serde_error_t` enum.
   - Every public prototype in `include/*.h` carries `OCAML_SERDE_NO_DISCARD`.
   - Zero `(void)fn(...)` return-value discards exist anywhere in the AST or macro expansions.
2. **Strict Compiler + Static Analysis**:
   `-std=c90 -pedantic -Wall -Wextra -Werror` (plus `-Wconversion`, `-Wcast-qual`, `-Wshadow`, `-Wstrict-prototypes`, `-Wdeclaration-after-statement`) alongside `cppcheck --std=c89 --error-exitcode=1`.
3. **Sanitizers & Deterministic OOM Sweeps**:
   `make asan` executes all C suites under `AddressSanitizer` + `UndefinedBehaviorSanitizer` (`halt_on_error=1`), while `test_c_oom_sweep` injects deterministic allocation failures at every allocation site $k = 1 \dots N$ and verifies `0` leaked blocks via `ocaml_serde_test_reset_alloc`.

---

## 5. 100.00% Documentation & Test Coverage Gates

| Gate | Tooling | Requirement |
|---|---|---|
| **OCaml Doc Coverage** | `tools/check_doc_coverage.exe` + `dune build @doc` (`(odoc (warnings fatal))`) | **100.00%** across files, modules, functors, types, record fields, variant constructors, classes, methods, functions, `@param`, and `@return` |
| **C89 Doc Coverage** | `scripts/generate_undercovered.py --doc` + Doxygen (`WARN_AS_ERROR = YES`) | **100.00%** across `@file`, `@module`/`@brief`, structs, enums, fields, functions, `@param`, and `@return` |
| **OCaml Test Coverage** | `bisect_ppx_ng` + `tools/check_coverage.exe` | **100.00%** function, line, and branch/point coverage across `lib`, `lib_ctypes`, `bin`, and `tools` |
| **C89 Test Coverage** | `gcovr` + `scripts/generate_undercovered.py --cov` | **100.00%** function, line, and branch coverage across `src/c/` and `src/generated/` |
| **Shield Synchronization** | `tools/update_shields.exe` (`make shields`) | Keeps `README.md` `Test Coverage` and `Doc Coverage` badges locked to verified metrics |
