# 5-Dialect SQL Serde & ORM Bridge (`Axis 4`)

`ocaml-serde` treats relational SQL databases as a first-class bidirectional wire target alongside JSON and HTML forms, supporting **five SQL dialects**, native **scalar arrays**, **DDL synthesis & parsing**, **parameterized DML** (including dirty-column partial `UPDATE` and dialect-native `UPSERT`), a **GADT `Sql.Shape` hydration engine**, and a zero-circular-dependency **`Sql.Make_driver` functor** for [`../ocaml-orm`](../ocaml-orm).

---

## 1. The Five Supported SQL Dialects (`Sql_dialect`)

`Sql_dialect.t` governs identifier quoting, positional parameter placeholders, array column representations, decimal types, and `UPSERT` syntax:

| Dialect Variant | `quote_ident` | `placeholder k` | Scalar Array Column | Native `UPSERT` Syntax |
|---|---|---|---|---|
| `Sql_dialect.Sqlite` | `"ident"` | `?` | Compact JSON `TEXT` | `INSERT ... ON CONFLICT ("pk") DO UPDATE SET ...` |
| `Sql_dialect.Postgres` | `"ident"` | `$1 .. $N` | Native `TYPE[]` (`'{...}'`) | `INSERT ... ON CONFLICT ("pk") DO UPDATE SET ...` |
| `Sql_dialect.Mysql` | `` `ident` `` | `?` | `JSON` column | `INSERT ... ON DUPLICATE KEY UPDATE ...` |
| `Sql_dialect.Db2` | `"ident"` | `?` | JSON `CLOB` | `MERGE INTO "tbl" AS t USING (...) AS s ON ...` |
| `Sql_dialect.Odbc` | `"ident"` | `?` | JSON `VARCHAR`/`TEXT` | `MERGE INTO "tbl" ...` (ANSI / ODBC 3.52) |

Phantom dialect marker types (`Sql_dialect.sqlite`, `postgres`, `mysql`, `db2`, `odbc`) are also exported for phantom-typed connection wrappers.

---

## 2. Typed Cells, Rows, Rowsets & C `sql_buf` (`Sql_value`)

`Sql_value` defines the strongly-typed intermediate representation shared by OCaml schemas, database drivers, and the C89 `ocaml_serde_sql_buf_t` tabular buffer:

- **`Sql_value.cell`**:
  `Null | Bool of bool | Int32 of int32 | Int64 of int64 | Uint64 of Int128.Uint64.t | Int128 of Int128.t | Float of float | Decimal of Decimal.t | Text of string | Blob of bytes | Array of cell array | Json of Json_value.t`
- **`Sql_value.row` (`Sql_value.Row.t`)**: `{ columns : string array; values : cell array }`
- **`Sql_value.rowset` (`Sql_value.Rowset.t`)**: `{ columns : string array; rows : cell array array }`

Key conversions:
- **SQL Literal Escaping & Parsing**: `Sql_value.cell_to_sql_literal dialect cell` and `Sql_value.cell_of_sql_literal dialect lit` format and parse SQL literals (`NULL`, `TRUE`/`1`, doubled single-quote strings, hex blobs, 38-digit decimals) in C89.
- **C Buffer & Zero-Copy DOM Bridges**: `rowset_to_c_buf` / `rowset_of_c_buf` marshal tabular results across `ocaml_serde_sql_buf_t`, while `rowset_to_dom` / `rowset_of_dom` convert directly between SQL rowsets and JSON arrays of objects in C DOM memory.

---

## 3. Bidirectional `SQL <-> array of scalar` (`Sql_array`)

`Sql_array` handles all four relational patterns for scalar arrays (`'s array` and `'s option array` for any `'s Scalar.t`):

1. **PostgreSQL Braced Text & `ARRAY[...]` Constructors**:
   ```ocaml
   open Ocaml_serde
   open Result_syntax

   let pg_arrays () : (string * string * int32 option array, Error.t) result =
     let* braced = Sql_array.encode_pg_array Scalar.string [| "alpha"; "b,c"; "d\"e" |] in
     let* ctor = Sql_array.encode_pg_array ~as_array_ctor:true Scalar.int64 [| 10L; 20L |] in
     let* nullable = Sql_array.decode_pg_opt_array Scalar.int32 "{1,NULL,3}" in
     Ok (braced, ctor, nullable)
   ```
2. **RFC 8259 JSON Array Columns** (for SQLite, MySQL, Db2, ODBC):
   `Sql_array.encode_json_array witness items` and `Sql_array.decode_json_array witness json_str`.
3. **1-Column Multi-Row Result Sets** (`SELECT tag FROM post_tags`):
   `Sql_array.hydrate_column_rows ?column witness rowset` and `Sql_array.dehydrate_column_rows ?column witness items`.
4. **Parameterized `WHERE col IN (...)` Clauses**:
   `Sql_dml.where_in_scalars_sql ?allow_empty ~dialect ~column witness items` (emitting safe `1 = 0` when `items = [||]` and `allow_empty = true`, or failing with `Error.Sql_empty_array_in_clause` when `allow_empty = false`).

---

## 4. 5-Dialect `CREATE TABLE` DDL Synthesis & Parsing (`Sql_ddl`)

`Sql_ddl` synthesizes dialect-accurate `CREATE TABLE` DDL from any Axis 2 type and parses SQL DDL back into reflected schemas or Draft 2020-12 JSON Schema:

- **Synthesis**:
  - `Sql_ddl.create_table_of_record ?table_name ?pk ?if_not_exists ~dialect rec_schema`
  - `Sql_ddl.create_table_of_class ?table_name ?pk ?if_not_exists ~dialect cls_schema`
  - `Sql_ddl.create_table_of_c_struct ?table_name ?pk ?if_not_exists ~dialect c_schema`
  - Automatically maps `Field_attr` `max_len` to `VARCHAR(n)`, `Decimal` to `DECIMAL(38, 9)` / `DECFLOAT`, `Enum` to `CHECK (col IN (...))`, nested objects/maps to `JSONB`/`JSON`, and scalar arrays to PostgreSQL `TYPE[]` or `JSON`.
- **Parsing & Schema Translation**:
  - `Sql_ddl.parse_create_table ddl_sql` $\rightarrow$ `(Sql_ddl.parsed_ddl, Error.t) result` (extracting `table_name`, `primary_key`, and a sealed `unit C_struct.schema`).
  - `Sql_ddl.ddl_to_json_schema ddl_sql` $\rightarrow$ `(Json_value.t, Error.t) result`.

---

## 5. Parameterized DML, Batch Insert, Dirty Partial Update & Upsert (`Sql_dml`)

Every DML builder returns `Sql_dml.query = { sql : string; params : Sql_value.cell array }` with dialect-quoted identifiers and positional placeholders (`$1..$N` on PostgreSQL, `?` elsewhere):

- **`select_sql ?table_name ?pk_col ?where_pk ~dialect schema`** — `SELECT` all mapped columns, optionally filtered by primary key.
- **`insert_one_sql ?table_name ~dialect schema record`** — single-row parameterized `INSERT`.
- **`insert_many_sql ?table_name ~dialect schema records_array`** — single-roundtrip multi-row `INSERT INTO ... VALUES (...), (...), ...` with flattened bind vector.
- **`update_sql ?table_name ~dialect ~pk schema record`** — full `UPDATE` of all non-PK columns.
- **`update_partial_sql ?table_name ~dialect ~pk schema ~before ~after`** — compares `before` and `after` column-by-column, returning `Ok None` when identical or `Ok (Some query)` updating **only dirty columns**:

```ocaml
open Ocaml_serde

type product = { id : int64; title : string; price : Decimal.t; stock : int }

let product_schema : product Record.schema =
  Record.object_ "products" (fun id title price stock -> { id; title; price; stock })
  |> Record.field "id" Scalar.int64 (fun p -> p.id)
  |> Record.field "title" Scalar.string (fun p -> p.title)
  |> Record.field "price" Scalar.decimal (fun p -> p.price)
  |> Record.field "stock" Scalar.int (fun p -> p.stock)
  |> Record.seal

let compute_dirty_update (p_old : product) (p_new : product) :
    (Sql_dml.query option, Error.t) result =
  Sql_dml.update_partial_sql ~dialect:Sql_dialect.Postgres ~pk:"id"
    product_schema ~before:p_old ~after:p_new
(* If only stock changed from 10 to 9:
   sql    = "UPDATE \"products\" SET \"stock\" = $1 WHERE \"id\" = $2"
   params = [| Sql_value.Int64 9L; Sql_value.Int64 p_old.id |] *)
```

- **`upsert_sql ?table_name ~dialect ~pk schema record`** — emits `ON CONFLICT ("pk") DO UPDATE` (SQLite/PostgreSQL), `ON DUPLICATE KEY UPDATE` (MySQL), or `MERGE INTO` (Db2/ODBC).

---

## 6. Unified GADT `Sql.Shape` Across All Four Shapes (`Sql`)

`('a, 'card) Sql.Shape.t` encodes both the **OCaml target type `'a`** and its **row-count cardinality `'card`** (`Sql.one` vs `Sql.many`):

| Shape Family | `Sql.Shape` Constructor | Type `('a, 'card) Sql.Shape.t` |
|---|---|---|
| **1. Scalar** | `Shape.scalar ?column w` | `('s, Sql.one) Shape.t` |
| **1b. Nullable Scalar** | `Shape.scalar_opt ?column w` | `('s option, Sql.one) Shape.t` |
| **2a. 1-Col Multi-Row Array** | `Shape.scalar_column_array ?column w` | `('s array, Sql.many) Shape.t` |
| **2b. Wire Array Column** | `Shape.scalar_wire_array ?encoding ?column w` | `('s array, Sql.one) Shape.t` |
| **3a. Single OCaml Record** | `Shape.record rec_schema` | `('r, Sql.one) Shape.t` |
| **3b. Single OCaml Class** | `Shape.class_ cls_schema` | `('c, Sql.one) Shape.t` |
| **3c. Single C89 Struct** | `Shape.c_struct c_schema` | `('s C_struct.inst, Sql.one) Shape.t` |
| **4a. Array of Records** | `Shape.record_array rec_schema` | `('r array, Sql.many) Shape.t` |
| **4b. Array of Classes** | `Shape.class_array cls_schema` | `('c array, Sql.many) Shape.t` |
| **4c. Array of C89 Structs** | `Shape.c_struct_array c_schema` | `('s C_struct.inst array, Sql.many) Shape.t` |
| **Adapters** | `Shape.as_list base` / `Shape.as_seq base` | `('a list, 'card) Shape.t` / `('a Seq.t, 'card) Shape.t` |

### Cardinality & Joined-Column Semantics
- Calling `Sql.hydrate` with any `Sql.one` shape on a rowset having `0` or `>= 2` rows deterministically returns `Error.Sql_expected_single_row`.
- Non-nullable fields encountering `Sql_value.Null` return `Error.Sql_unexpected_null` with `column_or_field` populated.
- Flattened or nested sub-records hydrate seamlessly from SQL `JOIN` projections using either inline column names or `prefix__col` column aliases.

---

## 7. `Sql.Make_driver` Functor for `ocaml-orm`

`Sql.Make_driver (Exec : Sql.EXECUTOR)` produces a full `Sql.DRIVER` module (`query_shape`, `insert_record`, `insert_records`, `upsert_record`, `select_records`) parameterized over any `'a Exec.io` monad or direct OCaml 5.5 effect handler. Because `ocaml-serde` is the canonical owner of `libc_cdd.a` and shares the exact 4-limb `Decimal.t` POD layout with `ocaml-orm`, linking both packages in the same binary requires zero extra C shims and zero duplicate symbols.
