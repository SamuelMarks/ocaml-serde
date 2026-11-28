# Enum & `@serde` Case Transformation Serde (`Axis 3`)

`Ocaml_serde.Case_rule` and `Ocaml_serde.Enum` provide deterministic `@serde` identifier case rewriting and bijective, alias-aware `Enum <-> String` (plus C `int`, JSON/DOM, JSON Schema, and SQL DDL) codecs powered by `cdd-c`'s `cdd_serde_transform_case` and `cdd_enum_info`.

---

## 1. All 10 `@serde` Case Rules (`Case_rule`)

`Case_rule.t` exposes every `CddSerdeCaseRule` supported by `cdd-c`, splitting words cleanly across camelCase humps, underscores, hyphens, and digit/acronym boundaries:

| OCaml Constructor | Canonical `@serde` String | Example (`"Http2StreamId"`) |
|---|---|---|
| `Case_rule.None_` | `"none"` | `"Http2StreamId"` |
| `Case_rule.Lowercase` | `"lowercase"` | `"http2streamid"` |
| `Case_rule.Uppercase` | `"UPPERCASE"` | `"HTTP2STREAMID"` |
| `Case_rule.Pascal_case` | `"PascalCase"` | `"Http2StreamId"` |
| `Case_rule.Camel_case` | `"camelCase"` | `"http2StreamId"` |
| `Case_rule.Snake_case` | `"snake_case"` | `"http2_stream_id"` |
| `Case_rule.Screaming_snake_case` | `"SCREAMING_SNAKE_CASE"` | `"HTTP2_STREAM_ID"` |
| `Case_rule.Kebab_case` | `"kebab-case"` | `"http2-stream-id"` |
| `Case_rule.Screaming_kebab_case` | `"SCREAMING-KEBAB-CASE"` | `"HTTP2-STREAM-ID"` |
| `Case_rule.Train_case` | `"Train-Case"` | `"Http2-Stream-Id"` |

```ocaml
open Ocaml_serde
open Result_syntax

let rewrite_identifier () : (string * string, Error.t) result =
  let* rule = Case_rule.of_string "kebab-case" in
  let* kebab = Case_rule.apply rule "MaxConnectionTimeoutMs" in
  let* replaced = Case_rule.replace_all ~sub:"-" ~by:"_" kebab in
  Ok (kebab, replaced)
```

---

## 2. Bijective Closed & Open Enum Codecs (`Enum`)

`'e Enum.t` compiles a list of `'e Enum.variant` descriptors into a sealed C89 `ocaml_serde_enum_meta_t` (`cdd_enum_info`) table while verifying that no two non-skipped variants collide on wire names or aliases (`Error.Duplicate_key`).

### 2.1 Closed Enum with `rename_all`, Explicit `wire_name`, `aliases`, `value` & `skip`

```ocaml
open Ocaml_serde
open Result_syntax

type http_method = Get | Post | Put | Delete | Internal_debug

let equal_method a b =
  match (a, b) with
  | Get, Get | Post, Post | Put, Put | Delete, Delete
  | Internal_debug, Internal_debug ->
      true
  | _ -> false

let make_http_method_enum () : (http_method Enum.t, Error.t) result =
  Enum.make ~name:"http_method" ~rename_all:Case_rule.Uppercase
    ~case_insensitive:true ~equal:equal_method
    [
      Enum.variant ~value:1 "Get" Get ();
      Enum.variant ~value:2 "Post" Post ();
      Enum.variant ~value:3 ~aliases:[ "PATCH_REPLACE" ] "Put" Put ();
      Enum.variant ~value:4 ~wire_name:"DEL" ~aliases:[ "DELETE" ] "Delete" Delete ();
      Enum.variant ~value:99 ~skip:true "InternalDebug" Internal_debug ();
    ]
```

Behavior of the sealed codec:
- `Enum.to_string codec Delete` $\rightarrow$ `Ok "DEL"` (`~wire_name` overrides `~rename_all`).
- `Enum.of_string codec "delete"` $\rightarrow$ `Ok Delete` (`~aliases` + `~case_insensitive:true`).
- `Enum.to_string codec Internal_debug` $\rightarrow$ `Error { code = Error.Skipped_variant; ... }`.
- `Enum.of_string codec "INTERNALDEBUG"` $\rightarrow$ `Error { code = Error.Skipped_variant; ... }`.
- `Enum.of_string codec "CONNECT"` $\rightarrow$ `Error { code = Error.Unknown_variant; ... }` (diagnostic message lists valid wire names: `GET, POST, PUT, DEL`).
- `Enum.wire_names codec` $\rightarrow$ `["GET"; "POST"; "PUT"; "DEL"]` (omitting `@serde(skip)` variants).

---

### 2.2 Forward-Compatible Open Enums (`@serde(other)` via `Enum.fallback`)

APIs that evolve over time often add new server-side enum strings that older clients do not yet know at compile time. `Enum.fallback` models `@serde(other)` without losing the exact unrecognized wire string on roundtrip:

```ocaml
open Ocaml_serde
open Result_syntax

type webhook_topic =
  | Order_created
  | Order_paid
  | Unrecognized_topic of string

let equal_topic a b =
  match (a, b) with
  | Order_created, Order_created | Order_paid, Order_paid -> true
  | Unrecognized_topic x, Unrecognized_topic y -> String.equal x y
  | _ -> false

let webhook_topic_enum () : (webhook_topic Enum.t, Error.t) result =
  Enum.make ~name:"webhook_topic" ~rename_all:Case_rule.Kebab_case
    ~other:
      (Enum.fallback
         ~to_other:(fun raw -> Unrecognized_topic raw)
         ~of_other:(function Unrecognized_topic raw -> Some raw | _ -> None))
    ~equal:equal_topic
    [
      Enum.variant "OrderCreated" Order_created ();
      Enum.variant "OrderPaid" Order_paid ();
    ]

let open_roundtrip () : (string, Error.t) result =
  let* codec = webhook_topic_enum () in
  let* v = Enum.of_string codec "order-refunded-v2" in
  Enum.to_string codec v
```

---

### 2.3 C Integer Tags & Importing Existing `cdd_enum_info *` Tables

- **C Integer Tag Mapping**: `Enum.to_int` and `Enum.of_int` map bijectively between OCaml constructors and explicit `~value:int` C enumerator tags.
- **Integer Wire Mode in JSON/DOM**: `Enum.to_json_value ~as_int:true`, `Enum.to_dom ~as_int:true`, and `Enum.to_json_string ~as_int:true` emit integer tags, while `~allow_int:true` on `of_json_value` / `of_dom` / `of_json_string` accepts either string wire names or integer tags.
- **Importing Static C Enums (`Enum.of_c_enum_meta`)**: Wraps a C `const struct cdd_enum_info *` pointer (or looks up a globally registered C enum when `ptr = 0n` and `~lookup_name` is supplied) directly as an `int32 Enum.t` codec. Setting `~register_c:true` on `Enum.make` also registers the OCaml-defined enum into the global C `cdd_reflect` registry so `C_struct.Enum_field "name"` can reference it directly.

---

### 2.4 JSON Schema, SQL `CHECK` & PostgreSQL `CREATE TYPE ... AS ENUM`

A single `'e Enum.t` generates schemas and database constraints across Axis 1, Axis 2 (`Scalar.enum codec`), and Axis 4:

```ocaml
open Ocaml_serde
open Result_syntax

let enum_ddl_and_schema (codec : http_method Enum.t) :
    (Json_value.t * string * string, Error.t) result =
  let json_schema = Enum.to_json_schema codec in
  (* {"type": "string", "enum": ["GET", "POST", "PUT", "DEL"]} *)
  let* check_sql = Enum.to_sql_check_expr ~column:"method" codec in
  (* method IN ('GET', 'POST', 'PUT', 'DEL') *)
  let* pg_enum_sql =
    Enum.to_postgres_create_enum_sql ~type_name:"http_method_t" codec
  in
  (* CREATE TYPE "http_method_t" AS ENUM ('GET', 'POST', 'PUT', 'DEL'); *)
  Ok (json_schema, check_sql, pg_enum_sql)
```
