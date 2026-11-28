# `ocaml-serde`

[![OCaml: 5.5+](https://img.shields.io/badge/ocaml-5.5%2B-EC6813.svg)](https://ocaml.org)
[![C Standard: ISO C89](https://img.shields.io/badge/C-ISO%20C89-00599C.svg)](#architecture-overview)
[![Test Coverage: 100%](https://img.shields.io/badge/test%20coverage-100%25-brightgreen.svg)](#quality-gates--verification)
[![Doc Coverage: 100%](https://img.shields.io/badge/doc%20coverage-100%25-brightgreen.svg)](#quality-gates--verification)
[![License: Apache-2.0 OR MIT](https://img.shields.io/badge/license-Apache--2.0%20OR%20MIT-blue.svg)](#license)

Strongly-typed, zero-runtime-dependency **OCaml 5.5+** bidirectional serialization and deserialization SDK, optional Ctypes package, and CLI built directly on top of [`cdd-c`](../cdd-c)'s strict **ISO C89** JSON DOM, `@serde` case/enum engine, `cdd_type_info` struct reflection, and 5-dialect SQL DDL/DML/hydration primitives.

---

## Core Capabilities Across All Four Serde Axes

1. **Axis 1 — Bidirectional JSON & Zero-Copy C DOM (`Json_value`, `Dom`, `Raw_ptr`)**
   - Strict RFC 8259, permissive JSONC (comments + trailing commas), and RFC 8785 JCS canonicalization.
   - Lossless 64-bit, 128-bit (`Int128`, `Uint128`), 38-digit fixed-point (`Decimal`), and raw-lexeme numbers (`NaN` and `Infinity` deterministically rejected).
   - Phantom-typed `('own, 'perm) Dom.t` (`owned`/`borrowed` x `ro`/`rw`) with reference-counted root envelopes and destructive-mutation epochs.
   - Zero-copy `JSON_Value *` pointer handoff (`Raw_ptr`) for [`c-rest-framework`](../c-rest-framework), unlocked `Bigstring` I/O, RFC 6901 Pointer, RFC 9535 JSONPath, RFC 6902 & RFC 7396 Patch, Draft 2020-12 / OpenAPI 3.2 Schema validation, NDJSON, and non-blocking `Push_parser`.
2. **Axis 2 — Bidirectional `{C struct | OCaml class | OCaml record}` & Wire Formats (`Record`, `Class_serde`, `C_struct`)**
   - Zero-PPX GADT schemas for OCaml records, tagged/untagged algebraic unions (`External`, `Internal`, `Adjacent`, `Untagged`), and recursive types (`Record.fix`).
   - First-class OCaml 5.5 OOP class (`object ... end`) schemas (`Class_serde`) with atomic in-place RFC 7396 Merge Patch and RFC 6902 JSON Patch application.
   - Reflected ISO C89 `struct` (`cdd_type_info`) schemas and instances (`C_struct`) with direct C-DOM bridges (`C_struct.bridge_record`, `C_struct.bridge_class`) requiring zero intermediate JSON text serialization, plus `application/x-www-form-urlencoded` and CLI hydration.
   - Drop-in `Ocaml_serde.Runtime` compatibility module accelerating [`cdd-ocaml`](../cdd-ocaml) `Codec_gen` output via C FFI.
3. **Axis 3 — Bidirectional `Enum <-> String` & Case Transformations (`Case_rule`, `Enum`)**
   - All 10 `@serde` case transformation conventions (`snake_case`, `camelCase`, `PascalCase`, `SCREAMING_SNAKE_CASE`, `kebab-case`, `SCREAMING-KEBAB-CASE`, `Train-Case`, `lowercase`, `UPPERCASE`, `none`).
   - Sealed bijective `Enum.t` codecs supporting `@serde(rename)`, `@serde(alias = ...)`, `case_insensitive`, `@serde(skip)`, forward-compatible `@serde(other)` open enums, C integer tags, Draft 2020-12 JSON Schema, SQL `CHECK` predicates, and PostgreSQL `CREATE TYPE ... AS ENUM`.
4. **Axis 4 — Bidirectional 5-Dialect SQL Serde & ORM Bridge (`Sql`, `Sql_ddl`, `Sql_dml`, `Sql_array`)**
   - Targets **SQLite**, **PostgreSQL**, **MySQL / MariaDB**, **IBM Db2**, and **ANSI / ODBC 3.52** (`Sql_dialect.t`).
   - Unified GADT `('a, 'card) Sql.Shape.t` (`Sql.one` vs `Sql.many`) hydrating and dehydrating:
     1. Single scalars and nullable scalars (`SELECT COUNT(1)`, `RETURNING id`),
     2. Arrays of scalars (PostgreSQL `'{...}'` / `ARRAY[...]`, JSON array columns, 1-column multi-row `SELECT`, `WHERE col IN (...)`),
     3. Single `{OCaml record | OCaml class | C89 struct}` rows (including `prefix__col` SQL join prefixes), and
     4. Multi-row arrays/lists/sequences of `{OCaml record | OCaml class | C89 struct}`.
   - Dialect-aware `CREATE TABLE` DDL synthesis/parsing, batched `INSERT`, dirty-column partial `UPDATE`, native `UPSERT` (`ON CONFLICT`, `ON DUPLICATE KEY`, `MERGE INTO`), and zero-circular-dependency `Sql.Make_driver` integration with [`ocaml-orm`](../ocaml-orm).

---

## Architecture Overview

```text
+-----------------------------------------------------------------------------+
|                     OCaml 5.5+ Application / Ecosystem                      |
|   cdd-ocaml (Runtime)  |  ocaml-orm (Sql.Make_driver)  |  c-rest-framework  |
+-----------------------------------------------------------------------------+
|                        Ocaml_serde Public Facade (lib/)                     |
|  Axis 1: Json_value, Dom, Raw_ptr, Pointer, Jsonpath, Patch, Json_schema    |
|  Axis 2: Field_attr, Scalar, Record, Class_serde, C_struct, Runtime         |
|  Axis 3: Case_rule, Enum                                                    |
|  Axis 4: Sql_dialect, Sql_value, Sql_array, Sql_ddl, Sql_dml, Sql           |
|  OCaml 5.5 Native: Domains (Multicore), Effects (Effect.Deep), Classes (OOP)|
|  Errors & Spans: Closed Error.t + Span.t + Result_syntax (Zero Exceptions)  |
+------------------------------------+----------------------------------------+
| Zero-Dep OCaml 5.5 external FFI    | Optional Dynamic Foreign Bindings      |
| lib/raw/raw_ffi.ml                 | lib_ctypes/ocaml_serde_ctypes.ml       |
| src/generated/ocaml_serde_c_stubs.c| lib_ctypes/ocaml_serde_ctypes_stubs.c  |
+------------------------------------+----------------------------------------+
|         Strongly-Typed ISO C89 Facade (include/ocaml_serde_*.h, src/c/)     |
|  Distinct opaque handles * Ref-counted roots * Mutation epochs * OOM hooks  |
+-----------------------------------------------------------------------------+
|            Canonical Single libc_cdd.a (../cdd-c, Zero parson)              |
|  cdd_json_*  |  cdd_serde_*  |  cdd_reflect_*  |  SQL DDL / DML / Arrays    |
+-----------------------------------------------------------------------------+
```

See [ARCHITECTURE.md](./ARCHITECTURE.md) for handle lifetime protocols, mutation epoch safety, `cdd-c bind` code generation, and ecosystem linkage.

---

## Quickstart

Every fallible operation in `Ocaml_serde` returns `('a, Ocaml_serde.Error.t) result` and composes with `Ocaml_serde.Result_syntax` (`let*`, `let+`, `and+`).

### 1. Axis 1: JSON AST & Zero-Copy Phantom-Typed `Dom.t`

```ocaml
open Ocaml_serde
open Result_syntax

let inspect_and_patch_json () : (string, Error.t) result =
  let raw = {|{"service": "auth", "ports": [8080, 8443] // JSONC comment
  }|} in
  let* doc = Dom.parse_string ~options:Parse_options.jsonc raw in
  protect ~finally:(fun () -> Dom.close doc) @@ fun () ->
  let* ptr = Pointer.of_string "/ports/0" in
  let* port_node = Pointer.get_dom doc ptr in
  let* first_port = Dom.get_int port_node in
  let* replacement = Dom.int (first_port + 1000) in
  let* () = Pointer.set_dom doc ptr replacement in
  Dom.to_string ~canonical:true doc
```

### 2. Axis 2: OCaml Record, OCaml Class & Reflected C89 Struct Serde

```ocaml
open Ocaml_serde
open Result_syntax

type user = { id : int64; email : string; active : bool }

let user_schema : user Record.schema =
  Record.object_
    ~attr:(Field_attr.container ~deny_unknown_fields:true ())
    "users"
    (fun id email active -> { id; email; active })
  |> Record.field "id" Scalar.int64 (fun u -> u.id)
  |> Record.field
       ~attr:(Field_attr.make ~min_len:3 ~max_len:254 ())
       "email" Scalar.string (fun u -> u.email)
  |> Record.field_default ~default:true "active" Scalar.bool (fun u -> u.active)
  |> Record.seal

class account ~id ~email = object
  val mutable email_v : string = email
  method id : int64 = id
  method email : string = email_v
  method set_email (v : string) : unit = email_v <- v
end

let account_schema : account Class_serde.schema =
  Class_serde.class_ "accounts" (fun id email -> new account ~id ~email)
  |> Class_serde.method_field "id" Scalar.int64 (fun a -> a#id)
  |> Class_serde.method_field
       ~set:(fun a v -> a#set_email v)
       "email" Scalar.string (fun a -> a#email)
  |> Class_serde.seal

let roundtrip_across_representations () : (string * bool, Error.t) result =
  let* c_schema =
    C_struct.define ~name:"user_c"
      [
        C_struct.field_def "id" C_struct.Integer;
        C_struct.field_def "email" C_struct.String;
        C_struct.field_def "active" C_struct.Boolean;
      ]
  in
  let bridge = C_struct.bridge_record c_schema user_schema in
  let u0 = { id = 42L; email = "ada@example.com"; active = true } in
  let* c_inst = bridge.of_ocaml u0 in
  let* u1 = bridge.to_ocaml c_inst in
  let* form = Record.to_form_urlencoded user_schema u1 in
  let* acc = Class_serde.of_json_string account_schema {|{"id":42,"email":"ada@example.com"}|} in
  let* () = Class_serde.apply_merge_patch_in_place account_schema acc {|{"email":"grace@example.com"}|} in
  Ok (form, String.equal acc#email "grace@example.com")
```

### 3. Axis 3: Bijective `Enum <-> String` & `@serde` Case Rules

```ocaml
open Ocaml_serde
open Result_syntax

type job_state = Queued | In_progress | Failed | Unknown_state of string

let equal_job_state a b =
  match (a, b) with
  | Queued, Queued | In_progress, In_progress | Failed, Failed -> true
  | Unknown_state x, Unknown_state y -> String.equal x y
  | _ -> false

let job_state_enum () : (job_state Enum.t, Error.t) result =
  Enum.make ~name:"job_state" ~rename_all:Case_rule.Snake_case
    ~other:
      (Enum.fallback
         ~to_other:(fun s -> Unknown_state s)
         ~of_other:(function Unknown_state s -> Some s | _ -> None))
    ~equal:equal_job_state
    [
      Enum.variant "Queued" Queued ();
      Enum.variant ~aliases:[ "running"; "working" ] "InProgress" In_progress ();
      Enum.variant "Failed" Failed ();
    ]

let encode_and_decode_enum () : (string * job_state * string, Error.t) result =
  let* codec = job_state_enum () in
  let* wire = Enum.to_string codec In_progress in
  let* parsed = Enum.of_string codec "running" in
  let* pg_ddl = Enum.to_postgres_create_enum_sql codec in
  Ok (wire, parsed, pg_ddl)
```

### 4. Axis 4: 5-Dialect SQL DDL, DML & `Sql.Shape` Hydration

```ocaml
open Ocaml_serde
open Result_syntax

let sql_workflow (u : user) : (string * Sql_dml.query * user * int64 array, Error.t) result =
  let* ddl = Sql_ddl.create_table_of_record ~pk:"id" ~dialect:Sql_dialect.Postgres user_schema in
  let* upsert_q = Sql_dml.upsert_sql ~dialect:Sql_dialect.Postgres ~pk:"id" user_schema u in
  let* rs = Sql.dehydrate ~dialect:Sql_dialect.Postgres (Sql.Shape.record user_schema) u in
  let* hydrated_u = Sql.hydrate (Sql.Shape.record user_schema) rs in
  let* ids = Sql_array.decode_pg_array Scalar.int64 "{101,102,103}" in
  Ok (ddl, upsert_q, hydrated_u, ids)
```

---

## CLI Usage (`ocaml-serde`)

```sh
# Format JSONC input into pretty RFC 8259 JSON
ocaml-serde json fmt --jsonc -i config.jsonc -o config.json

# Emit deterministic RFC 8785 JCS canonical JSON
ocaml-serde json canonicalize -i payload.json

# Validate instance against Draft 2020-12 / OpenAPI 3.2 JSON Schema
ocaml-serde json validate --schema user.schema.json -i user.json

# Extract value via RFC 6901 JSON Pointer or RFC 9535 JSONPath
ocaml-serde json get --pointer /users/0/email -i data.json
ocaml-serde json query --path '$.users[*].email' -i data.json

# Compute and apply RFC 6902 JSON Patch or RFC 7396 Merge Patch
ocaml-serde json diff --target v2.json -i v1.json -o changes.patch.json
ocaml-serde json patch --patch changes.patch.json -i v1.json -o patched.json
ocaml-serde json merge-patch --patch partial.json -i v1.json

# Normalize Newline-Delimited JSON (NDJSON / JSON Lines)
ocaml-serde json ndjson -i events.ndjson -o clean.ndjson

# Transform identifiers with any of the 10 @serde case rules
ocaml-serde case --rule snake_case HttpResponseHeader

# Convert SQL CREATE TABLE DDL to Draft 2020-12 JSON Schema or JSON rows to SQL INSERT
ocaml-serde sql ddl-to-json-schema --dialect postgres -i schema.sql -o table.schema.json
ocaml-serde sql json-to-insert --table users --dialect sqlite -i users.json -o seed.sql
```

---

## Quality Gates & Verification

`ocaml-serde` enforces **100.00% test coverage** (function, line, and branch across both ISO C89 and OCaml 5.5+), **100.00% documentation coverage** (every file, module, struct/type, field, constructor, class, method, function, and parameter), AddressSanitizer + UndefinedBehaviorSanitizer, deterministic OOM sweep testing, and a statically audited safe OCaml subset (`check_no_unsafe.exe`).

```sh
make build-c      # Build ISO C89 static & shared libraries via CMake
make build        # Build OCaml 5.5 SDK, Ctypes package, tools, and CLI
make test-c       # Run CTest C89 suites (ABI, DOM, reflect, SQL, stubs, OOM sweep)
make test         # Run Dune OCaml 5.5 suites
make asan         # Run C89 suites under AddressSanitizer + UndefinedBehaviorSanitizer
make coverage-c   # Enforce 100.00% C89 function, line, and branch coverage
make coverage     # Enforce 100.00% OCaml Bisect function, line, and branch coverage
make doc          # Generate odoc and Doxygen documentation
make doc-check    # Enforce 100.00% OCaml and C89 documentation coverage
make fmt-check    # Check clang-format and Dune formatting
make lint         # Run git-policy, libclang enum check, cppcheck, and check_no_unsafe
make shields      # Synchronize 100% coverage shields in README.md
make all          # Run the full build + test + ASan + coverage + doc + lint pipeline
```

---

## Documentation Suite

- **[ARCHITECTURE.md](./ARCHITECTURE.md)** — End-to-end C89 + OCaml 5.5 architecture, ref-counted/epoch handles, `cdd-c bind` dual codegen, ecosystem `libc_cdd.a` ownership, and OOM/coverage engineering.
- **[USAGE.md](./USAGE.md)** — Installation, Dune integration, CLI recipes, `cdd-ocaml` `Runtime` setup, and `ocaml-orm` `Sql.Make_driver` integration.
- **[docs/API_REFERENCE.md](./docs/API_REFERENCE.md)** — Complete module-by-module index and signature reference for `Ocaml_serde` and `Ocaml_serde_ctypes`.
- **[docs/JSON_AND_ZERO_COPY_DOM.md](./docs/JSON_AND_ZERO_COPY_DOM.md)** — `Json_value`, phantom-typed `Dom.t`, `Raw_ptr`, `Int128`/`Decimal`/`Number`, `Payload`, `Parse_options`, `Pointer`, `Jsonpath`, `Patch`, `Json_schema`, `Ndjson`, and `Push_parser`.
- **[docs/STRUCT_CLASS_RECORD_SERDE.md](./docs/STRUCT_CLASS_RECORD_SERDE.md)** — `Field_attr`, `Scalar`, `Record` (unions, flatten, `fix`, `Make`), `Class_serde`, `C_struct` reflection bridges, and `Runtime`.
- **[docs/ENUM_AND_CASE_SERDE.md](./docs/ENUM_AND_CASE_SERDE.md)** — All 10 `Case_rule` conventions and bijective `Enum` wire, alias, `@serde(other)`, C integer, JSON Schema, and SQL codecs.
- **[docs/SQL_SERDE_AND_ORM_BRIDGE.md](./docs/SQL_SERDE_AND_ORM_BRIDGE.md)** — 5-dialect `Sql_dialect`, `Sql_value`, `Sql_array`, `Sql_ddl`, `Sql_dml`, `Sql.Shape`, and `Sql.Make_driver`.
- **[docs/ERRORS_AND_STRONG_TYPING.md](./docs/ERRORS_AND_STRONG_TYPING.md)** — Single closed `Error.t`, `Span.t`, `Result_syntax`, phantom types, GADTs, `check_no_unsafe`, and `check_enum_returns_clang.py`.
- **[docs/MULTICORE_AND_EFFECTS.md](./docs/MULTICORE_AND_EFFECTS.md)** — OCaml 5.5 `Domains` parallel batch serde, `Effects` (`Effect.Deep` streaming, SQL, `$ref`, telemetry), and `Classes` OOP wrappers.

---

## License

Dual-licensed under either of:

- **Apache License, Version 2.0** ([LICENSE-APACHE](./LICENSE-APACHE))
- **MIT License** ([LICENSE-MIT](./LICENSE-MIT))

at your option.
