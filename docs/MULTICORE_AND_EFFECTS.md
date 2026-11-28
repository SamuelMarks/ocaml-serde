# OCaml 5.5+ Multicore Domains, Algebraic Effects & OOP Classes

`ocaml-serde` is designed natively for **OCaml 5.5+**, taking full advantage of true shared-memory parallelism (`Domain`), deep algebraic effect handlers (`Effect.Deep`), and object-oriented facade classes (`Classes`).

---

## 1. Multicore Parallelism & Unlocked C FFI (`Domains`)

### 1.1 Runtime Domain Lock Release (`@blocking`)
Heavy C89 operations on non-moving buffers — including `Dom.parse` on `Payload.Bigstring_slice`, `Dom.parse_file`, `Dom.serialize_to_bigstring`, and `Dom.write_file` — release the OCaml 5 runtime domain lock (`caml_release_runtime_system`) before entering `cdd-c`. Multiple OCaml 5 domains execute C parsing, JCS canonicalization, and disk I/O concurrently with zero contention on the OCaml GC lock.

### 1.2 Work-Partitioned Batch Operations (`Ocaml_serde.Domains`)
`Ocaml_serde.Domains` partitions arrays across `Domain.recommended_domain_count ()` (or an explicit `~domains:int` pool) while preserving deterministic input ordering:

- `Domains.parse_json_batch ?domains ?options payloads` $\rightarrow$ `(Json_value.t, Error.t) result array`
- `Domains.validate_json_batch ?domains ~schema payloads` $\rightarrow$ `(bool, Error.t) result array`
- `Domains.canonicalize_json_batch ?domains payloads` $\rightarrow$ `(string, Error.t) result array`
- `Domains.decode_records_parallel ?domains ?options rec_schema payloads` $\rightarrow$ `('r, Error.t) result array`
- `Domains.encode_records_parallel ?domains ?pretty ?canonical rec_schema items` $\rightarrow$ `(string, Error.t) result array`
- `Domains.hydrate_sql_chunks_parallel ?domains rec_schema rowset_chunks` $\rightarrow$ `('r array, Error.t) result`

```ocaml
open Ocaml_serde

type row_item = { id : int64; name : string }

let row_item_schema : row_item Record.schema =
  Record.object_ "items" (fun id name -> { id; name })
  |> Record.field "id" Scalar.int64 (fun r -> r.id)
  |> Record.field "name" Scalar.string (fun r -> r.name)
  |> Record.seal

let hydrate_partitioned_query (chunks : Sql_value.rowset array) :
    (row_item array, Error.t) result =
  (* Hydrates each rowset partition on a separate OCaml 5.5 Domain in parallel
     and concatenates the resulting array in exact chunk order *)
  Domains.hydrate_sql_chunks_parallel ~domains:4 row_item_schema chunks
```

### 1.3 Thread & Handle Concurrency Discipline
- Each `Dom.t` tree and `Push_parser.t` state machine owns independent C heap memory (no global mutable parser state in `cdd-c`), so distinct handles operate concurrently across domains without locks.
- Immutable sealed schemas (`'r Record.schema`, `'e Enum.t`, `'c Class_serde.schema`) are pure/read-only after sealing and can be shared freely across arbitrarily many domains.

---

## 2. Algebraic Effects (`Effects` / `Effect.Deep`)

`Ocaml_serde.Effects` decouples streaming I/O, database query execution, external `$ref` resolution, and observability from concrete transport libraries (`Eio`, `Miou`, `Lwt`, Unix sockets, or in-memory test harnesses) via five extensible OCaml 5.5 effects:

```ocaml
type _ Effect.t +=
  | Read_chunk : Payload.t option Effect.t
  | Write_chunk : string -> (unit, Error.t) result Effect.t
  | Exec_sql_query : sql_request -> (Sql_value.rowset, Error.t) result Effect.t
  | Resolve_schema_ref : string -> (string, Error.t) result Effect.t
  | Serde_telemetry : telemetry_event -> unit Effect.t
```

### 2.1 Streaming JSON Push-Parsing & NDJSON Emission with Telemetry

`Effects.stream_parse_json ()` pulls `Read_chunk` effects into a `Push_parser.t` until `None` (EOF) and emits a `Serde_telemetry` event (`axis = "json"`, `op = "stream_parse_json"`, `items`, `elapsed_ns`). Conversely, `Effects.stream_encode_ndjson schema seq` pushes each serialized record line via `Write_chunk`:

```ocaml
open Ocaml_serde

let stream_pipeline () :
    (((Dom.owned, Dom.rw) Dom.t, Error.t) result * Effects.telemetry_event list) =
  let fragments = [ {|{"stream":|}; {|true,"count":|}; {|42}|} ] in
  Effects.with_telemetry (fun () ->
      Effects.with_string_stream fragments (fun () ->
          Effects.stream_parse_json ()))

let encode_ndjson_to_memory (items : row_item list) :
    (int, Error.t) result * string =
  Effects.with_buffer_sink (fun () ->
      Effects.stream_encode_ndjson row_item_schema (List.to_seq items))
```

### 2.2 Ambient SQL Execution & Deterministic Mock Testing

`Effects.query_ambient` and `Effects.exec_insert_ambient` perform `Exec_sql_query` in the ambient context. Production code installs a real connection pool via `Effects.with_sql_executor`, while unit tests inspect exact generated SQL and bind parameters with `Effects.with_mock_sql_rows`:

```ocaml
open Ocaml_serde

let test_repository_query () :
    (int64, Error.t) result * Effects.sql_request list =
  let canned : Sql_value.rowset =
    {
      columns = [| "count" |];
      rows = [| [| Sql_value.Int64 17L |] |];
    }
  in
  Effects.with_mock_sql_rows canned (fun () ->
      Effects.query_ambient
        ~params:[| Sql_value.Bool true |]
        (Sql.Shape.scalar Scalar.int64)
        {|SELECT COUNT(1) FROM "users" WHERE "active" = $1|})
```

### 2.3 External JSON Schema `$ref` Resolution

`Effects.resolve_ref_ambient uri` performs `Resolve_schema_ref uri` and parses the returned schema text into `Json_value.t`. Use `Effects.with_ref_resolver catalog` to serve an offline `(uri * schema_json) list` catalog with zero network calls.

---

## 3. Unified OOP Facade Wrappers (`Classes`)

For object-oriented codebases, [`Ocaml_serde.Classes`](../lib/classes.mli) wraps all four serde axes in typed OCaml 5.5 classes and class types:

| Class | Class Type | Wrapped Handle / Schema | Key Methods |
|---|---|---|---|
| `new Classes.json_document dom` | `json_document_ops` | `(Dom.owned, Dom.rw) Dom.t` | `#root`, `#kind`, `#to_string`, `#to_json_value`, `#get_pointer`, `#query_jsonpath`, `#apply_merge_patch`, `#apply_json_patch`, `#close` |
| `new Classes.json_object_view obj` | `json_object_ops` | `(Dom.owned, Dom.rw) Dom.Obj.obj` | `#length`, `#keys`, `#has`, `#get`, `#set`, `#remove`, `#clear`, `#close` |
| `new Classes.json_array_view arr` | `json_array_ops` | `(Dom.owned, Dom.rw) Dom.Arr.arr` | `#length`, `#get`, `#append`, `#insert`, `#replace`, `#remove`, `#clear`, `#to_list`, `#close` |
| `new Classes.push_parser_obj p` | `push_parser_ops` | `Push_parser.t` | `#feed`, `#feed_string`, `#status`, `#finish`, `#close` |
| `new Classes.schema_validator_obj s` | `schema_validator_ops` | `Json_schema.t` | `#validate_dom`, `#validate_value`, `#validate_string`, `#close` |
| `new Classes.enum_codec_obj e` | `['e] enum_codec_ops` | `'e Enum.t` | `#to_string`, `#of_string`, `#to_int`, `#of_int`, `#to_json`, `#of_json`, `#wire_names` |
| `new Classes.record_codec_obj r` | `['r] record_codec_ops` | `'r Record.schema` | `#to_json`, `#of_json`, `#to_dom`, `#of_dom`, `#to_form`, `#of_form`, `#to_sql_ddl`, `#hydrate_one`, `#hydrate_many`, `#dehydrate_one`, `#dehydrate_many` |
| `new Classes.sql_shape_obj sh` | `['a, 'card] sql_shape_ops` | `('a, 'card) Sql.Shape.t` | `#hydrate`, `#dehydrate`, `#to_sql_literal` |

```ocaml
open Ocaml_serde
open Result_syntax

let oop_document_demo () : (string, Error.t) result =
  let* raw_dom = Dom.parse_string {|{"status": "draft", "views": 1}|} in
  let doc = new Classes.json_document raw_dom in
  protect
    ~finally:(fun () -> doc#close)
    (fun () ->
      let* () = doc#apply_merge_patch {|{"status": "published", "views": 2}|} in
      doc#to_string ~canonical:true ())
```
