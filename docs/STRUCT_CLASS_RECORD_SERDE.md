# Struct, OOP Class & Record Serde (`Axis 2`)

`ocaml-serde` provides unified, zero-PPX bidirectional codecs across **OCaml records & algebraic unions** (`Record`), **OCaml 5.5 OOP classes** (`Class_serde`), **reflected ISO C89 `struct`s** (`C_struct`), and **`cdd-ocaml` generated OpenAPI codecs** (`Runtime`).

---

## 1. `@serde` Attributes & Validation Bounds (`Field_attr`)

`Field_attr` models both container-level and field-level `@serde` metadata together with Draft 2020-12 / OpenAPI 3.2 validation rules:

- **Container attributes (`Field_attr.container`)**:
  - `~rename_all`, `~rename_all_ser`, `~rename_all_de` (`Case_rule.t`)
  - `~prefix`, `~suffix` (prepended/appended to derived wire names)
  - `~deny_unknown_fields:true` (rejects unknown JSON/form keys with `Error.Unknown_field`)
  - `~tag_field` (discriminator key metadata)
- **Field attributes (`Field_attr.make`)**:
  - Wire naming: `~rename`, `~rename_ser`, `~rename_de`, `~aliases:[...]`
  - Conditional omission: `~skip`, `~skip_serializing`, `~skip_serializing_if`, `~skip_deserializing`
  - Structural: `~flatten:true`, `~read_only:true`, `~write_only:true`, `~doc:"..."`
  - Constraints (checked on both decode and `validate`, and emitted into JSON Schema & SQL `VARCHAR(n)`): `~min`, `~max`, `~exclusive_min`, `~exclusive_max`, `~min_len`, `~max_len`, `~unique_items`.

---

## 2. GADT Scalar Witnesses (`Scalar`)

`'a Scalar.t` unifies primitive and refined scalar codecs across JSON, `Dom.t`, `application/x-www-form-urlencoded`, and 5-dialect SQL:

- Built-in witnesses: `Scalar.bool`, `Scalar.int`, `Scalar.int32`, `Scalar.int64`, `Scalar.uint64`, `Scalar.int128`, `Scalar.uint128`, `Scalar.float`, `Scalar.decimal`, `Scalar.string`, `Scalar.bytes_base64`, `Scalar.bytes_hex`, and `Scalar.enum codec`.
- Refined/isomorphic scalars via `Scalar.custom`:

```ocaml
open Ocaml_serde
open Result_syntax

type port = Port of int

let port_scalar : port Scalar.t =
  Scalar.custom
    ~equal:(fun (Port a) (Port b) -> Int.equal a b)
    ~name:"port"
    ~base:Scalar.int
    ~decode:(fun n ->
      let+ () =
        guard (n >= 1 && n <= 65535) (fun () ->
            Error.make Error.Constraint_violation "Port must be in 1..65535")
      in
      Port n)
    ~encode:(fun (Port n) -> Ok n)
    ()
```

---

## 3. Zero-PPX OCaml Records, Unions & Recursive Schemas (`Record`)

### 3.1 Applicative Pipeline + Flattening + Collections + Maps

`Record.object_` pairs a curried constructor with field combinators (`field`, `field_opt`, `field_default`, `field_nested`, `field_nested_opt`, `field_array`, `field_list`, `field_map`, `field_flatten`, `field_raw_json`) and seals into `'r Record.schema`:

```ocaml
open Ocaml_serde

type audit_meta = { created_by : string; revision : int }

let audit_meta_schema : audit_meta Record.schema =
  Record.object_ "AuditMeta" (fun created_by revision -> { created_by; revision })
  |> Record.field "created_by" Scalar.string (fun m -> m.created_by)
  |> Record.field_default ~default:1 "revision" Scalar.int (fun m -> m.revision)
  |> Record.seal

type document = {
  id : int64;
  title : string;
  labels : (string * string) list;
  meta : audit_meta;
}

let document_schema : document Record.schema =
  Record.object_
    ~attr:(Field_attr.container ~rename_all:Case_rule.Camel_case ())
    "Document"
    (fun id title labels meta -> { id; title; labels; meta })
  |> Record.field "id" Scalar.int64 (fun d -> d.id)
  |> Record.field "title" Scalar.string (fun d -> d.title)
  |> Record.field_map ~default:[] "labels"
       (Record.Elem.scalar Scalar.string)
       (fun d -> d.labels)
  (* Inlines createdBy and revision directly into the enclosing JSON object! *)
  |> Record.field_flatten audit_meta_schema (fun d -> d.meta)
  |> Record.seal
```

Every `'r Record.schema` immediately supports:
- **Zero-AST C DOM Serde**: `Record.to_dom`, `Record.of_dom`
- **Pure JSON & JCS Strings**: `Record.to_json_value`, `Record.of_json_value`, `Record.to_json_string ?pretty ?canonical`, `Record.of_json_string ?options`
- **HTML Form / Query Strings**: `Record.to_form_urlencoded`, `Record.of_form_urlencoded`
- **RFC 7396 & RFC 6902 Patching**: `Record.diff_merge_patch`, `Record.apply_merge_patch`, `Record.apply_json_patch`
- **Draft 2020-12 JSON Schema**: `Record.to_json_schema`
- **Functor Module Generation**: `module Doc = Record.Make (struct type t = document let schema = document_schema end)`

### 3.2 Tagged & Untagged Algebraic Sum Types (`Record.Union`)

`Record.Union` supports all four standard `@serde` union representations:
1. `Union.External` — `{"Ok": 42}` or `"Ping"`
2. `Union.Internal { tag = "type" }` — `{"type": "click", "x": 10, "y": 20}`
3. `Union.Adjacent { tag = "t"; content = "c" }` — `{"t": "msg", "c": "hello"}`
4. `Union.Untagged` — attempts each branch in declaration order (`oneOf` in JSON Schema)

```ocaml
open Ocaml_serde

type point = { x : int; y : int }

let point_schema : point Record.schema =
  Record.object_ "Point" (fun x y -> { x; y })
  |> Record.field "x" Scalar.int (fun p -> p.x)
  |> Record.field "y" Scalar.int (fun p -> p.y)
  |> Record.seal

type ui_event =
  | Ping
  | Key_press of string
  | Click of point

let ui_event_schema : ui_event Record.schema =
  Record.Union.make
    ~tagging:(Record.Union.Adjacent { tag = "kind"; content = "payload" })
    ~rename_all:Case_rule.Snake_case
    ~name:"UiEvent"
    [
      Record.Union.case_unit "Ping" ~inject:Ping ~match_:(function
        | Ping -> true
        | _ -> false);
      Record.Union.case_scalar "KeyPress" Scalar.string
        ~inject:(fun k -> Key_press k)
        ~project:(function Key_press k -> Some k | _ -> None);
      Record.Union.case_record "Click" point_schema
        ~inject:(fun p -> Click p)
        ~project:(function Click p -> Some p | _ -> None);
    ]
```

### 3.3 Recursive Algebraic Types (`Record.fix`)

`Record.fix` ties recursive schemas lazily and emits cycle-safe `$defs` / `$ref` entries in `Record.to_json_schema`:

```ocaml
open Ocaml_serde

type tree = { label : string; children : tree list }

let tree_schema : tree Record.schema =
  Record.fix (fun self ->
      Record.object_ "Tree" (fun label children -> { label; children })
      |> Record.field "label" Scalar.string (fun t -> t.label)
      |> Record.field_list ~default:[] "children" (Record.Elem.schema self)
           (fun t -> t.children)
      |> Record.seal)
```

---

## 4. OCaml 5.5 OOP Classes & Atomic In-Place Patching (`Class_serde`)

`Class_serde` brings full bidirectional JSON, C `Dom.t`, `x-www-form-urlencoded`, SQL, and **atomic in-place patching** to OCaml 5.5 objects (`object ... end`).

When `~set` mutator methods are supplied to `method_field`, `method_opt`, `method_default`, `method_nested`, `method_array`, or `method_list`, `Class_serde.apply_merge_patch_in_place` and `Class_serde.apply_json_patch_in_place` decode and validate the entire patched state **before** invoking any setter — guaranteeing strong error atomicity (the target object is completely unmutated if any field fails type or constraint validation):

```ocaml
open Ocaml_serde
open Result_syntax

class service_cfg ~host ~port = object
  val mutable host_v : string = host
  val mutable port_v : int = port
  method host : string = host_v
  method port : int = port_v
  method set_host (v : string) : unit = host_v <- v
  method set_port (v : int) : unit = port_v <- v
end

let service_cfg_schema : service_cfg Class_serde.schema =
  Class_serde.class_ "ServiceCfg" (fun host port -> new service_cfg ~host ~port)
  |> Class_serde.method_field
       ~set:(fun o v -> o#set_host v)
       ~attr:(Field_attr.make ~min_len:1 ())
       "host" Scalar.string (fun o -> o#host)
  |> Class_serde.method_field
       ~set:(fun o v -> o#set_port v)
       ~attr:(Field_attr.make ~min:1.0 ~max:65535.0 ())
       "port" Scalar.int (fun o -> o#port)
  |> Class_serde.seal

let patch_live_object () : (int, Error.t) result =
  let cfg = new service_cfg ~host:"127.0.0.1" ~port:8080 in
  let _rejected = Class_serde.apply_merge_patch_in_place service_cfg_schema cfg {|{"port":99999}|} in
  let* () = Class_serde.apply_merge_patch_in_place service_cfg_schema cfg {|{"port":9090}|} in
  Ok cfg#port
```

Use `Class_serde.as_record_schema` to nest a class schema inside a `Record` or pass it to any `Record`-accepting combinator.

---

## 5. Reflected ISO C89 Structs & Zero-JSON-Text Bridges (`C_struct`)

`C_struct` wraps `cdd-c`'s `cdd_type_info` reflection engine (`cdd_reflect_*`), supporting both:
1. Dynamically defined C89 struct layouts (`C_struct.define` with automatic C alignment or explicit byte offsets), and
2. Static `const struct cdd_type_info *` descriptors exported by C libraries (`C_struct.of_c_type_info_ptr` and `C_struct.lookup_registered`).

### Capabilities on `'s C_struct.inst`
- **Path-based field access**: `get_int64`/`set_int64`, `get_int`/`set_int`, `get_bool`/`set_bool`, `get_float`/`set_float`, `get_string`/`set_string`, `get_string_opt`/`set_string_opt` (supporting dot/bracket paths and RFC 6901 JSON Pointers).
- **Wire formats**: `to_dom`/`of_dom`, `to_json_string`/`of_json_string`, `to_form_urlencoded`/`of_form_urlencoded`, `of_cli_args` (hydrating C structs directly from `["--host"; "0.0.0.0"; "--port"; "8080"]`), `merge_patch`/`apply_merge_patch`/`apply_json_patch`, and `to_json_schema`.
- **Zero-JSON-Text Bridges (`bridge_record`, `bridge_class`)**: Converts directly between live C struct memory (`'s C_struct.inst`) and OCaml records or classes through an in-memory C `JSON_Value *` DOM tree (`cdd_reflect_to_json_object` <-> `Record.of_dom`) without ever serializing or parsing UTF-8 JSON text:

```ocaml
open Ocaml_serde
open Result_syntax

let cli_to_ocaml_class (argv_flags : string list) : (service_cfg, Error.t) result =
  let* c_schema =
    C_struct.define ~name:"service_cfg_c"
      [
        C_struct.field_def "host" C_struct.String;
        C_struct.field_def "port" C_struct.Integer;
      ]
  in
  let* c_inst = C_struct.of_cli_args c_schema argv_flags in
  let bridge = C_struct.bridge_class c_schema service_cfg_schema in
  protect
    ~finally:(fun () -> C_struct.close_inst c_inst)
    (fun () -> bridge.to_ocaml c_inst)
```

---

## 6. `cdd-ocaml` Compatibility Layer (`Runtime`)

`Ocaml_serde.Runtime` implements the exact `Json_runtime` module signature expected by [`../cdd-ocaml`](../cdd-ocaml)'s `Codec_gen` (`type json`, `type decode_error`, `parse_string`, `to_string`, `expect_object`, `find_field`, `decode_bool`, `decode_int`, `decode_float`, `decode_string`, `decode_nullable`, `decode_list`), backed by `cdd-c` FFI and bridged to `Ocaml_serde` via `Runtime.to_json_value`, `Runtime.of_json_value`, and `Runtime.to_serde_error`.
