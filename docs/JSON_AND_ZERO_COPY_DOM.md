# JSON & Zero-Copy C89 DOM (`Axis 1`)

`ocaml-serde` provides two complementary, losslessly interoperable representations for JSON data:

1. **`Ocaml_serde.Json_value` (aliased as `Ocaml_serde.Json`)** — a pure, immutable algebraic OCaml AST ideal for pattern matching, recursive transformations, and functional pipelines.
2. **`Ocaml_serde.Dom`** — a phantom-typed `('own, 'perm) Dom.t` handle wrapping a live C89 `JSON_Value *` tree allocated on the `cdd-c` heap, enabling zero-OCaml-AST parsing, in-place mutation, `Bigstring` unlocked I/O, and zero-copy pointer handoff with C services.

---

## 1. Lossless Numbers: `Int128`, `Decimal` & `Number`

Unlike JSON libraries that coerce every number into an IEEE-754 `float` (losing precision above $2^{53}$ and silently permitting `NaN`/`Infinity`), `Ocaml_serde.Number.t` preserves exact numeric representations:

| Variant | Range / Representation | Notes |
|---|---|---|
| `Number.Int of int` | Platform signed integer | Zero heap boxing overhead inside AST |
| `Number.Int64 of int64` | $[-2^{63}, 2^{63}-1]$ | Exact 64-bit signed integer |
| `Number.Uint64 of Int128.Uint64.t` | $[0, 2^{64}-1]$ | Distinct `{ bits : int64 }` wrapper |
| `Number.Int128 of Int128.t` | $[-2^{127}, 2^{127}-1]$ | Two's-complement `{ low; high }` |
| `Number.Uint128 of Int128.Uint128.t` | $[0, 2^{128}-1]$ | Unsigned `{ low; high }` |
| `Number.Float of float` | Finite IEEE-754 `double` | `NaN` and `Infinity` rejected (`Error.Numeric_overflow`) |
| `Number.Decimal of Decimal.t` | 38 digits, scale `0..38` | 4 base-$10^9$ limbs; matches `ocaml-orm` `c_orm_decimal_t` |
| `Number.Raw_lexeme of string` | Arbitrary-precision RFC 8259 token | Validated via `Number.of_lexeme` |

```ocaml
open Ocaml_serde
open Result_syntax

let exact_numbers () : (string, Error.t) result =
  let* big_id = Int128.Uint128.of_string "340282366920938463463374607431768211455" in
  let* price = Decimal.of_string "19999999999999999999.123456789" in
  let* price_jv = Json_value.decimal price in
  let doc =
    Json_value.object_
      [
        ("tx_id", Json_value.uint128 big_id);
        ("amount", price_jv);
      ]
  in
  Json_value.to_string ~canonical:true doc
```

---

## 2. Binary-Safe Byte Slices & Unlocked `Bigstring` (`Payload`)

`Ocaml_serde.Payload.t` provides validated, bounds-checked byte views over:
- `Payload.String_slice` (immutable OCaml `string`, preserving embedded `\x00` bytes),
- `Payload.Bytes_slice` (mutable OCaml `bytes`), and
- `Payload.Bigstring_slice` (`(int, Bigarray.int8_unsigned_elt, Bigarray.c_layout) Bigarray.Array1.t`).

When a `Bigstring_slice` is passed to `Dom.parse` or `Dom.serialize_to_bigstring`, the C stub releases the OCaml 5 runtime domain lock (`caml_release_runtime_system`), parsing or serializing directly in C heap memory without copying the payload onto the OCaml minor/major heap:

```ocaml
open Ocaml_serde
open Result_syntax

let parse_and_rewrite_bigstring (bs : Payload.bigstring) : (int, Error.t) result =
  let* doc = Dom.parse (Payload.of_bigstring bs) in
  protect ~finally:(fun () -> Dom.close doc) @@ fun () ->
  let* out_buf = Payload.create_bigstring 4096 in
  Dom.serialize_to_bigstring ~canonical:true doc out_buf
```

---

## 3. Configurable Strict RFC 8259 & JSONC Profiles (`Parse_options`)

`Ocaml_serde.Parse_options` controls lexical extensions, duplicate-key rejection, and recursion limits:

- `Parse_options.strict` — strict RFC 8259, `max_depth = 512`.
- `Parse_options.jsonc` — allows `//` line comments, `/* ... */` block comments, and trailing commas in objects and arrays.
- `Parse_options.strict_unique_keys` — strict RFC 8259 + rejects duplicate object keys with `Error.Duplicate_key`.
- `Parse_options.make ?allow_comments ?allow_trailing_commas ?reject_duplicate_keys ?max_depth ()` — custom validated profile.

Whenever parsing fails, `Dom.parse*` and `Json_value.of_*` attach a precise 1-based `line`, 1-based `column`, and 0-based `byte_offset` `Span.t` to `Error.t`.

---

## 4. Phantom-Typed Zero-Copy DOM (`Dom`)

`('own, 'perm) Dom.t` tracks two orthogonal static invariants:
1. **Ownership (`'own`)**: `Dom.owned` (root document ownership) vs `Dom.borrowed` (child view or external C borrow).
2. **Permission (`'perm`)**: `Dom.ro` (immutable view) vs `Dom.rw` (mutable handle).

### Object (`Dom.Obj`) and Array (`Dom.Arr`) Navigation & Mutation

```ocaml
open Ocaml_serde
open Result_syntax

let mutate_dom () : (string, Error.t) result =
  let* root = Dom.parse_string {|{"meta":{"version":1},"items":["a","b"]}|} in
  protect ~finally:(fun () -> Dom.close root) @@ fun () ->
  let* obj = Dom.Obj.of_dom root in
  let* v2 = Dom.int 2 in
  let* () = Dom.Obj.dotset obj "meta.version" v2 in
  let* items_node = Dom.Obj.get obj "items" in
  let* arr = Dom.Arr.of_dom items_node in
  let* elem_c = Dom.string "c" in
  let* () = Dom.Arr.append arr elem_c in
  let ro_view : (Dom.owned, Dom.ro) Dom.t = Dom.read_only root in
  Dom.to_string ro_view
```

### Reference Counting & Destructive-Mutation Epochs

- Extracting `items_node` via `Dom.Obj.get` increments the shared C `ocaml_serde_dom_root` reference count; even if `root` becomes unreachable in OCaml and is garbage-collected, `items_node` keeps the C allocation alive until all handles are closed or finalized.
- Destructive parent mutations (`Dom.Obj.remove`, `Dom.Obj.clear`, replacing an existing key via `Dom.Obj.set`, `Dom.Arr.replace`, `Dom.Arr.remove`, `Dom.Arr.clear`, `Pointer.set_dom`, `Pointer.remove_dom`, or `Raw_ptr.into_json_value_ptr`) bump the root's `mutation_epoch`. Any previously minted `borrowed` child handle immediately fails safely with `Error.Invalidated_handle` on subsequent access.

---

## 5. Zero-Copy `JSON_Value *` Interop (`Raw_ptr`)

When embedding OCaml handlers inside [`../c-rest-framework`](../c-rest-framework) or [`../ocaml-abstract-http`](../ocaml-abstract-http), HTTP request/response bodies already exist in C memory as `cdd-c` `JSON_Value *` pointers:

- `Raw_ptr.borrow_json_value_ro ptr` — wraps a C-owned `const JSON_Value *` (`nativeint`) as `(Dom.borrowed, Dom.ro) Dom.t` (never frees on `Dom.close` or GC).
- `Raw_ptr.borrow_json_value_rw ptr` — wraps a C-owned mutable `JSON_Value *` as `(Dom.borrowed, Dom.rw) Dom.t`.
- `Raw_ptr.take_json_value ptr` — takes ownership of a `JSON_Value *` into `(Dom.owned, Dom.rw) Dom.t`.
- `Raw_ptr.into_json_value_ptr dom` — transfers ownership of a root `(Dom.owned, 'perm) Dom.t` out to C as `nativeint`, invalidating `dom` and its child handles so OCaml GC will never double-free it.

---

## 6. RFC 6901 JSON Pointer (`Pointer`) & RFC 9535 JSONPath (`Jsonpath`)

### RFC 6901 JSON Pointer
`Pointer` compiles and validates pointer expressions (`""`, `"/a/b/0"`, or URI fragment `"#/a~1b"`), handling `~0` (`~`) and `~1` (`/`) escaping automatically:

```ocaml
open Ocaml_serde
open Result_syntax

let pointer_demo (doc : (Dom.owned, Dom.rw) Dom.t) : (string, Error.t) result =
  let* ptr = Pointer.of_tokens [ "paths"; "/users/{id}"; "get"; "operationId" ] in
  (* ptr string is "/paths/~1users~1{id}/get/operationId" *)
  let* node = Pointer.get_dom doc ptr in
  Dom.get_string node
```

### RFC 9535 JSONPath
`Jsonpath` compiles `$`-rooted selector queries (wildcards, recursive descent `..`, array slices, filter expressions) and evaluates them over either `Dom.t` or `Json_value.t`:

```ocaml
open Ocaml_serde

let query_authors (catalog_json : string) : (Json_value.t list, Error.t) result =
  Jsonpath.eval_string "$.store.book[?@.price < 15].author" catalog_json
```

---

## 7. RFC 7396 Merge Patch & RFC 6902 JSON Patch (`Patch`)

`Ocaml_serde.Patch` supports both IETF JSON patching standards over `Dom.t` and `Json_value.t`:

1. **RFC 7396 JSON Merge Patch**: `Patch.merge_patch_dom`, `Patch.merge_patch_value`, `Patch.merge_patch_string`.
2. **RFC 6902 JSON Patch**: Structural diffing (`Patch.diff_dom`, `Patch.diff_values`) and atomic patch application (`Patch.apply_dom`, `Patch.apply_values`) across all 6 operations (`Add`, `Remove`, `Replace`, `Move`, `Copy`, `Test`, returning `Error.Patch_test_failed` when a `Test` assertion fails):

```ocaml
open Ocaml_serde
open Result_syntax

let diff_and_verify (v1 : Json_value.t) (v2 : Json_value.t) : (bool, Error.t) result =
  let* ops = Patch.diff_values v1 v2 in
  let* reconstructed = Patch.apply_values v1 ops in
  Ok (Json_value.equal reconstructed v2)
```

---

## 8. Draft 2020-12 / OpenAPI 3.2 Validation (`Json_schema`)

`Ocaml_serde.Json_schema` compiles a schema document once into an immutable read-only C DOM handle and validates arbitrary `Dom.t`, `Json_value.t`, or raw JSON strings against it via `cdd_json_validate`:

```ocaml
open Ocaml_serde
open Result_syntax

let validate_payload () : (unit, Error.t) result =
  let* schema =
    Json_schema.of_string
      {|{
        "$schema": "https://json-schema.org/draft/2020-12/schema",
        "type": "object",
        "required": ["id", "tags"],
        "properties": {
          "id": { "type": "integer", "minimum": 1 },
          "tags": { "type": "array", "items": { "type": "string" }, "uniqueItems": true }
        },
        "additionalProperties": false
      }|}
  in
  protect ~finally:(fun () -> Json_schema.close schema) @@ fun () ->
  Json_schema.validate_string schema {|{"id": 7, "tags": ["ocaml", "c89"]}|}
```

---

## 9. NDJSON (`Ndjson`) & Incremental Push Parsing (`Push_parser`)

### Newline-Delimited JSON (`Ndjson`)
`Ndjson` parses and emits `\n`-delimited JSON Lines streams eagerly (`parse_all_dom`, `parse_values`, `serialize_dom`, `serialize_values`) or lazily line-by-line via OCaml 5.5 `Seq.t` (`Ndjson.to_seq`).

### Non-Blocking Incremental Push Parser (`Push_parser`)
For socket, pipe, or HTTP chunked-transfer streams where JSON arrives in arbitrary byte fragments (even 1 byte at a time), `Push_parser` wraps `cdd_json_push_parser`:

```ocaml
open Ocaml_serde
open Result_syntax

let parse_chunks (chunks : string list) : ((Dom.owned, Dom.rw) Dom.t, Error.t) result =
  let* parser = Push_parser.create () in
  protect
    ~finally:(fun () -> Push_parser.close parser)
    (fun () ->
      let* () =
        fold_left_m
          (fun () chunk -> Push_parser.feed_string parser chunk)
          () chunks
      in
      let* st = Push_parser.status parser in
      let* () =
        guard (st.buffered_bytes > 0) (fun () ->
            Error.make Error.Parse "Empty JSON stream")
      in
      Push_parser.finish_dom parser)
```
