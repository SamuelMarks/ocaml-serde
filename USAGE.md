# `ocaml-serde` Usage Guide

Practical recipes for building `ocaml-serde`, integrating `Ocaml_serde` and `Ocaml_serde_ctypes` into OCaml 5.5+ projects, running the `ocaml-serde` CLI, accelerating `cdd-ocaml` generated codecs via `Ocaml_serde.Runtime`, and connecting `Ocaml_serde.Sql.Make_driver` to `ocaml-orm`.

---

## 1. Prerequisites & Building from Source

### Toolchain Requirements

- **OCaml** `>= 5.5.0` and **Dune** `>= 3.17`
- **CMake** `>= 3.15` and an ISO C89-capable C compiler (`clang`, `gcc`, or MSVC)
- Sibling [`../cdd-c`](../cdd-c) checkout (discovered automatically offline; falls back to CMake `FetchContent` only if absent)
- Optional (for `ocaml-serde-ctypes`): `ctypes >= 0.21.0` and `ctypes-foreign >= 0.21.0`
- Optional (for documentation & coverage gates): `odoc`, `bisect_ppx_ng`, `doxygen`, `clang-format`, `cppcheck`, `gcovr`, Python 3 `clang`

### Build & Test Commands

```sh
# Verify local OCaml 5.5+, Dune 3.17+, and CMake versions
make deps

# Step 1: Build ISO C89 static & shared libraries (build/lib/libocaml_serde_c.*)
make build-c

# Step 2: Build OCaml 5.5 SDK, optional Ctypes bindings, and CLI executable
make build

# Run C89 and OCaml 5.5 test suites
make test-c
make test

# Or invoke Dune directly once build-c has populated build/lib/:
dune build @all @install
dune exec ocaml-serde -- --version
```

> **Dynamic Library Path Note (Bytecode & `ocaml-serde-ctypes`)**: Native executables statically link `libocaml_serde_c.a` and `libc_cdd.a` automatically via `c_library_flags.sexp`. When running bytecode tests or dynamically loading via `Ocaml_serde_ctypes`, set `OCAML_SERDE_C_LIB_PATH="$PWD/build/lib/libocaml_serde_c.dylib"` (macOS) or `.so` (Linux) — `make test` and `make coverage` configure this automatically.

---

## 2. Adding `ocaml-serde` to an OCaml 5.5+ Dune Project

`ocaml-serde` requires **zero PPX preprocessors** and **zero third-party runtime OPAM dependencies**.

### `dune-project`

```lisp
(lang dune 3.17)

(package
 (name my_service)
 (depends
  (ocaml (>= 5.5.0))
  (dune (>= 3.17))
  ocaml-serde))
```

### `bin/dune` or `lib/dune`

```lisp
; Core zero-dependency SDK:
(executable
 (name main)
 (libraries ocaml-serde))

; Optional Ctypes foreign bindings:
(executable
 (name ctypes_tool)
 (libraries ocaml-serde ocaml-serde-ctypes ctypes ctypes.foreign))
```

### End-to-End Application Recipe (JSONC + Form + Validation + Merge Patch)

```ocaml
open Ocaml_serde
open Result_syntax

type role = Admin | Member | Guest

let equal_role a b =
  match (a, b) with
  | Admin, Admin | Member, Member | Guest, Guest -> true
  | _ -> false

type create_member_req = {
  username : string;
  role : role;
  quota_mb : int64;
  tags : string list;
}

let build_member_schema () : (create_member_req Record.schema, Error.t) result =
  let* role_enum =
    Enum.make ~name:"role" ~rename_all:Case_rule.Lowercase ~equal:equal_role
      [
        Enum.variant "Admin" Admin ();
        Enum.variant "Member" Member ();
        Enum.variant "Guest" Guest ();
      ]
  in
  let container =
    Field_attr.container ~rename_all:Case_rule.Camel_case
      ~deny_unknown_fields:true ()
  in
  Ok
    (Record.object_ ~attr:container "CreateMemberReq"
       (fun username role quota_mb tags -> { username; role; quota_mb; tags })
    |> Record.field
         ~attr:(Field_attr.make ~min_len:3 ~max_len:32 ())
         "username" Scalar.string
         (fun r -> r.username)
    |> Record.field_default ~default:Member "role" (Scalar.enum role_enum)
         (fun r -> r.role)
    |> Record.field
         ~attr:(Field_attr.make ~min:1.0 ~max:1048576.0 ())
         "quota_mb" Scalar.int64
         (fun r -> r.quota_mb)
    |> Record.field_list ~default:[]
         ~attr:(Field_attr.make ~unique_items:true ())
         "tags" (Record.Elem.scalar Scalar.string)
         (fun r -> r.tags)
    |> Record.seal)

let handle_payload (raw_json : string) : (string, Error.t) result =
  let* schema = build_member_schema () in
  let* req =
    Record.of_json_string ~options:Parse_options.jsonc schema raw_json
  in
  let* updated =
    Record.apply_merge_patch schema req {|{"quotaMb": 2048}|}
  in
  Record.to_json_string ~canonical:true schema updated
```

You can also generate a self-contained typed codec module via `Record.Make`:

```ocaml
module Search_spec = struct
  type t = { query : string; limit : int }

  let schema : t Ocaml_serde.Record.schema =
    let open Ocaml_serde in
    Record.object_ "search" (fun query limit -> { query; limit })
    |> Record.field "query" Scalar.string (fun r -> r.query)
    |> Record.field_default ~default:20 "limit" Scalar.int (fun r -> r.limit)
    |> Record.seal
end

module Search_codec = Ocaml_serde.Record.Make (Search_spec)
(* Exposes Search_codec.{to_dom, of_dom, to_json_string, of_json_string,
   to_form_urlencoded, of_form_urlencoded, apply_merge_patch, json_schema, ...} *)
```

---

## 3. CLI Recipes (`ocaml-serde`)

Every subcommand reads from `-i <path|->` (defaulting to standard input `-`) and writes to `-o <path|->` (defaulting to standard output `-`). Exit codes follow POSIX conventions: `0` on success, `1` on validation/parse/runtime error, and `2` on invalid CLI flags.

### `ocaml-serde json`

```sh
# Pretty-print JSONC (stripping // and /* */ comments and trailing commas)
ocaml-serde json fmt --jsonc -i settings.jsonc -o settings.json

# Minify JSON for compact wire transmission
ocaml-serde json fmt --compact -i settings.json -o settings.min.json

# Canonicalize JSON per RFC 8785 (JCS) for cryptographic signing / hashing
ocaml-serde json canonicalize -i invoice.json -o invoice.jcs.json

# Validate an instance against Draft 2020-12 / OpenAPI 3.2 JSON Schema
ocaml-serde json validate --schema openapi_component.schema.json -i body.json

# Lookup a single node with RFC 6901 JSON Pointer
ocaml-serde json get --pointer /servers/0/url -i openapi.json

# Query multiple nodes with RFC 9535 JSONPath
ocaml-serde json query --path '$.store.book[*].title' -i catalog.json

# Generate an RFC 6902 JSON Patch diff and apply it
ocaml-serde json diff --target next.json -i prev.json -o migration.patch.json
ocaml-serde json patch --patch migration.patch.json -i prev.json -o verified.json

# Apply an RFC 7396 JSON Merge Patch
ocaml-serde json merge-patch --patch override.json -i base.json -o merged.json

# Validate and normalize Newline-Delimited JSON (NDJSON / JSON Lines)
ocaml-serde json ndjson -i events.ndjson -o clean_events.ndjson
```

### `ocaml-serde case`

```sh
ocaml-serde case --rule snake_case UserAccountId
# -> user_account_id

ocaml-serde case --rule camelCase user_account_id
# -> userAccountId

ocaml-serde case --rule SCREAMING-KEBAB-CASE maxRetryCount
# -> MAX-RETRY-COUNT
```

Supported `--rule` values: `none`, `lowercase`, `UPPERCASE`, `PascalCase`, `camelCase`, `snake_case`, `SCREAMING_SNAKE_CASE`, `kebab-case`, `SCREAMING-KEBAB-CASE`, `Train-Case`.

### `ocaml-serde sql`

```sh
# Parse a CREATE TABLE statement and emit a Draft 2020-12 JSON Schema
ocaml-serde sql ddl-to-json-schema --dialect postgres -i migrations/001_users.sql -o user.schema.json

# Convert a JSON array of objects into a dialect-quoted multi-row INSERT script
ocaml-serde sql json-to-insert --table audit_logs --dialect mysql -i logs.json -o logs_seed.sql
```

Supported `--dialect` values: `sqlite`, `postgres` (or `postgresql`), `mysql`, `db2`, `odbc`.

---

## 4. Using `Ocaml_serde.Runtime` with `cdd-ocaml`

[`../cdd-ocaml`](../cdd-ocaml)'s `Codec_gen` emits zero-PPX OpenAPI model codecs parameterized by a `Json_runtime` module name. Pointing `runtime_module` at `"Ocaml_serde.Runtime"` replaces pure-OCaml JSON parsing with `cdd-c`'s C89 parser and serializer while keeping 100% signature compatibility:

```ocaml
(* When invoking cdd-ocaml's Codec_gen: *)
let generated_ml : string =
  Cdd_ocaml.Codec_gen.emit_models
    ~runtime_module:"Ocaml_serde.Runtime"
    openapi_spec
```

Inside generated models, `Ocaml_serde.Runtime.parse_string`, `to_string`, `expect_object`, `find_field`, `decode_string`, `decode_int`, `decode_float`, `decode_bool`, `decode_nullable`, and `decode_list` execute directly via `Ocaml_serde.Runtime`.

To bridge `Ocaml_serde.Runtime` values into the unified `Ocaml_serde` SDK:

```ocaml
open Ocaml_serde

let runtime_to_sdk (raw : string) : (Json_value.t, Error.t) result =
  match Runtime.parse_string raw with
  | Ok rt_json -> Ok (Runtime.to_json_value rt_json)
  | Error dec_err -> Error (Runtime.to_serde_error dec_err)
```

---

## 5. Using `Ocaml_serde.Sql.Make_driver` with `ocaml-orm`

`Ocaml_serde.Sql.Make_driver` wraps any database connection or pool implementing `Ocaml_serde.Sql.EXECUTOR` — whether direct-style OCaml 5.5 effects (`type 'a io = 'a`), `Lwt.t`, or an [`../ocaml-orm`](../ocaml-orm) session — without introducing circular OPAM dependencies.

### Defining an `EXECUTOR` & Instantiating `Make_driver`

```ocaml
open Ocaml_serde

type app_user = { id : int64; email : string; active : bool }

let app_user_schema : app_user Record.schema =
  Record.object_ "users" (fun id email active -> { id; email; active })
  |> Record.field "id" Scalar.int64 (fun u -> u.id)
  |> Record.field "email" Scalar.string (fun u -> u.email)
  |> Record.field_default ~default:true "active" Scalar.bool (fun u -> u.active)
  |> Record.seal

module Direct_exec (Conn : sig
  val query_rows :
    string -> Sql_value.cell array -> (Sql_value.rowset, Error.t) result
  val exec_stmt :
    string -> Sql_value.cell array -> (int, Error.t) result
end) : Sql.EXECUTOR with type 'a io = 'a = struct
  type 'a io = 'a

  let dialect = Sql_dialect.Postgres
  let bind m f = f m
  let return v = v
  let query sql params = Conn.query_rows sql params
  let execute sql params = Conn.exec_stmt sql params
end

module Make_user_repo (Conn : sig
  val query_rows :
    string -> Sql_value.cell array -> (Sql_value.rowset, Error.t) result
  val exec_stmt :
    string -> Sql_value.cell array -> (int, Error.t) result
end) = struct
  module Db = Sql.Make_driver (Direct_exec (Conn))

  (* Batch-insert an array of OCaml records using PostgreSQL $1..$N placeholders *)
  let seed_users (users : app_user array) : (int, Error.t) result =
    Db.insert_records app_user_schema users

  (* Dialect-native UPSERT (INSERT ... ON CONFLICT ("id") DO UPDATE SET ...) *)
  let save_user (u : app_user) : (int, Error.t) result =
    Db.upsert_record ~pk:"id" app_user_schema u

  (* Hydrate a single scalar count *)
  let count_active_users () : (int64, Error.t) result =
    Db.query_shape
      ~params:[| Sql_value.Bool true |]
      (Sql.Shape.scalar Scalar.int64)
      {|SELECT COUNT(1) FROM "users" WHERE "active" = $1|}

  (* Hydrate a single user row (enforcing exact 1-row cardinality) *)
  let find_user (id : int64) : (app_user, Error.t) result =
    Db.query_shape
      ~params:[| Sql_value.Int64 id |]
      (Sql.Shape.record app_user_schema)
      {|SELECT "id", "email", "active" FROM "users" WHERE "id" = $1|}
end
```

Note that `Ocaml_serde.Decimal.t` shares the exact 4-limb little-endian base-$10^9$ layout (`dec_limbs[4]`, `dec_scale`, `dec_sign`, `dec_is_nan`) with `c_orm_decimal_t` in `ocaml-orm`, allowing exact 38-digit `NUMERIC`/`DECIMAL`/`DECFLOAT` values to cross between `ocaml-orm` and `ocaml-serde` losslessy.

---

## 6. Optional Dynamic Foreign Calls (`Ocaml_serde_ctypes`)

When using `ocaml-serde-ctypes`, lift any Ctypes FFI result directly into `Ocaml_serde.Error.t` via `Ocaml_serde_ctypes.lift_result`:

```ocaml
open Ocaml_serde
open Result_syntax

let roundtrip_via_ctypes () : (int64, Error.t) result =
  let* node =
    Ocaml_serde_ctypes.ocaml_serde_node_new_i64 99L
    |> Ocaml_serde_ctypes.lift_result
  in
  protect
    ~finally:(fun () ->
      Ocaml_serde_ctypes.ocaml_serde_node_close node
      |> Ocaml_serde_ctypes.lift_result)
    (fun () ->
      Ocaml_serde_ctypes.ocaml_serde_node_get_i64 node
      |> Ocaml_serde_ctypes.lift_result)
```

---

## 7. Further Reading

- [docs/API_REFERENCE.md](./docs/API_REFERENCE.md) — Full module and signature catalog.
- [docs/JSON_AND_ZERO_COPY_DOM.md](./docs/JSON_AND_ZERO_COPY_DOM.md) — `Dom.t` ownership, `Bigstring` zero-copy parsing, Pointer, JSONPath, Patch, Schema, NDJSON, and `Push_parser`.
- [docs/STRUCT_CLASS_RECORD_SERDE.md](./docs/STRUCT_CLASS_RECORD_SERDE.md) — Tagged unions, flattened records, recursive types, OOP classes, and C89 struct bridges.
- [docs/ENUM_AND_CASE_SERDE.md](./docs/ENUM_AND_CASE_SERDE.md) — `@serde` case rules and open/closed enum codecs.
- [docs/SQL_SERDE_AND_ORM_BRIDGE.md](./docs/SQL_SERDE_AND_ORM_BRIDGE.md) — All 5 SQL dialects, scalar arrays, partial `UPDATE`, and `Sql.Shape`.
- [docs/ERRORS_AND_STRONG_TYPING.md](./docs/ERRORS_AND_STRONG_TYPING.md) — Closed `Error.t` diagnostics and compile-time safety guarantees.
- [docs/MULTICORE_AND_EFFECTS.md](./docs/MULTICORE_AND_EFFECTS.md) — Multicore `Domains`, `Effect.Deep` handlers, and `Classes` OOP wrappers.
