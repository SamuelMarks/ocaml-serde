# `ocaml-serde` & `ocaml-serde-ctypes` API Reference

Complete module-by-module index and signature reference for the public umbrella module [`Ocaml_serde`](../lib/ocaml_serde.mli) (package `ocaml-serde`) and the optional foreign bindings module [`Ocaml_serde_ctypes`](../lib_ctypes/ocaml_serde_ctypes.mli) (package `ocaml-serde-ctypes`).

---

## 1. Umbrella Module Index (`Ocaml_serde`)

```ocaml
val Ocaml_serde.version : unit -> (string, Ocaml_serde.Error.t) result
```

| Submodule | Interface File | Category | Summary |
|---|---|---|---|
| `Ocaml_serde.Span` | [`lib/span.mli`](../lib/span.mli) | Diagnostics | 1-based line/column and 0-based byte-offset source spans |
| `Ocaml_serde.Error` | [`lib/error.mli`](../lib/error.mli) | Diagnostics | Closed 28-variant `code` sum and structured `t` record |
| `Ocaml_serde.Result_syntax` | [`lib/result_syntax.mli`](../lib/result_syntax.mli) | Combinators | `let*`, `let+`, `and+`, `guard`, `protect`, and collection traversals |
| `Ocaml_serde.Int128` | [`lib/int128.mli`](../lib/int128.mli) | Numerics | Exact `Uint64.t`, `Uint128.t`, and signed 128-bit `Int128.t` |
| `Ocaml_serde.Decimal` | [`lib/decimal.mli`](../lib/decimal.mli) | Numerics | Exact 38-digit 4-limb base-$10^9$ fixed-point decimal (`c_orm_decimal_t` ABI) |
| `Ocaml_serde.Number` | [`lib/number.mli`](../lib/number.mli) | Numerics | Lossless multi-representation RFC 8259 JSON number (`NaN`/`Inf` rejected) |
| `Ocaml_serde.Payload` | [`lib/payload.mli`](../lib/payload.mli) | Buffers | Bounds-checked `string`, `bytes`, and zero-copy `Bigstring` byte slices |
| `Ocaml_serde.Parse_options` | [`lib/parse_options.mli`](../lib/parse_options.mli) | Axis 1 (JSON) | `strict`, `jsonc`, `strict_unique_keys`, and `max_depth` profiles |
| `Ocaml_serde.Json_value` | [`lib/json_value.mli`](../lib/json_value.mli) | Axis 1 (JSON) | Pure immutable algebraic JSON syntax tree (`t`) |
| `Ocaml_serde.Json` | [`lib/ocaml_serde.mli`](../lib/ocaml_serde.mli) | Axis 1 (JSON) | Ergonomic alias for `Ocaml_serde.Json_value` |
| `Ocaml_serde.Dom` | [`lib/dom.mli`](../lib/dom.mli) | Axis 1 (DOM) | Phantom-typed `('own, 'perm) t`, `Dom.Obj`, and `Dom.Arr` C89 DOM handles |
| `Ocaml_serde.Raw_ptr` | [`lib/raw_ptr.mli`](../lib/raw_ptr.mli) | Axis 1 (FFI) | Zero-copy `nativeint` `JSON_Value *` handoff (`c-rest-framework`) |
| `Ocaml_serde.Pointer` | [`lib/pointer.mli`](../lib/pointer.mli) | Axis 1 (JSON) | RFC 6901 JSON Pointer compilation, escaping, lookup, and mutation |
| `Ocaml_serde.Jsonpath` | [`lib/jsonpath.mli`](../lib/jsonpath.mli) | Axis 1 (JSON) | RFC 9535 JSONPath selector compilation and evaluation |
| `Ocaml_serde.Patch` | [`lib/patch.mli`](../lib/patch.mli) | Axis 1 (JSON) | RFC 7396 Merge Patch & RFC 6902 JSON Patch diff and application |
| `Ocaml_serde.Json_schema` | [`lib/json_schema.mli`](../lib/json_schema.mli) | Axis 1 (JSON) | Draft 2020-12 & OpenAPI 3.2 compiled JSON Schema validator |
| `Ocaml_serde.Ndjson` | [`lib/ndjson.mli`](../lib/ndjson.mli) | Axis 1 (JSON) | Newline-Delimited JSON (JSON Lines) batch & lazy `Seq.t` codecs |
| `Ocaml_serde.Push_parser` | [`lib/push_parser.mli`](../lib/push_parser.mli) | Axis 1 (JSON) | Incremental non-blocking chunk-by-chunk JSON push parser |
| `Ocaml_serde.Case_rule` | [`lib/case_rule.mli`](../lib/case_rule.mli) | Axis 3 (Case) | All 10 `@serde(rename_all)` identifier case transformation rules |
| `Ocaml_serde.Enum` | [`lib/enum.mli`](../lib/enum.mli) | Axis 3 (Enum) | Bijective `Enum <-> String` / `int` / JSON / SQL codecs (`cdd_enum_info`) |
| `Ocaml_serde.Field_attr` | [`lib/field_attr.mli`](../lib/field_attr.mli) | Axis 2 (Meta) | `@serde` container/field metadata and Draft 2020-12 validation bounds |
| `Ocaml_serde.Scalar` | [`lib/scalar.mli`](../lib/scalar.mli) | Axis 2/4 | Unified GADT scalar witness (`'a Scalar.t`) across JSON, form, and SQL |
| `Ocaml_serde.Record` | [`lib/record.mli`](../lib/record.mli) | Axis 2 (Record) | Zero-PPX GADT record, `Union`, recursive `fix`, and `Make` functor serde |
| `Ocaml_serde.Class_serde` | [`lib/class_serde.mli`](../lib/class_serde.mli) | Axis 2 (Class) | OCaml 5.5 OOP class (`object ... end`) serde and atomic in-place patching |
| `Ocaml_serde.C_struct` | [`lib/c_struct.mli`](../lib/c_struct.mli) | Axis 2 (C89) | Reflected `cdd_type_info` C89 struct serde and Record/Class DOM bridges |
| `Ocaml_serde.Runtime` | [`lib/runtime.mli`](../lib/runtime.mli) | Axis 2 (Compat)| Drop-in `Json_runtime` implementation for `cdd-ocaml` `Codec_gen` |
| `Ocaml_serde.Sql_dialect` | [`lib/sql_dialect.mli`](../lib/sql_dialect.mli) | Axis 4 (SQL) | 5 SQL dialects (`Sqlite`, `Postgres`, `Mysql`, `Db2`, `Odbc`), quoting & `$N`/`?` |
| `Ocaml_serde.Sql_value` | [`lib/sql_value.mli`](../lib/sql_value.mli) | Axis 4 (SQL) | `cell`, `row` (`Row.t`), `rowset` (`Rowset.t`), literals, and C `sql_buf` bridge |
| `Ocaml_serde.Sql_array` | [`lib/sql_array.mli`](../lib/sql_array.mli) | Axis 4 (SQL) | PostgreSQL `'{...}'` / `ARRAY[...]`, JSON array, and 1-col multi-row codecs |
| `Ocaml_serde.Sql_ddl` | [`lib/sql_ddl.mli`](../lib/sql_ddl.mli) | Axis 4 (SQL) | 5-dialect `CREATE TABLE` DDL synthesis, DDL parser, and DDL-to-JSON-Schema |
| `Ocaml_serde.Sql_dml` | [`lib/sql_dml.mli`](../lib/sql_dml.mli) | Axis 4 (SQL) | Parameterized `SELECT`, single/batch `INSERT`, full/partial `UPDATE`, `UPSERT`, `IN` |
| `Ocaml_serde.Sql` | [`lib/sql.mli`](../lib/sql.mli) | Axis 4 (SQL) | Unified GADT `('a, 'card) Shape.t` hydration/dehydration & `Make_driver` |
| `Ocaml_serde.Classes` | [`lib/classes.mli`](../lib/classes.mli) | OCaml 5.5 OOP | Unified OOP class wrappers for DOM, Push_parser, Schema, Enum, Record, SQL |
| `Ocaml_serde.Domains` | [`lib/domains.mli`](../lib/domains.mli) | Multicore | Parallel `Domain` batch JSON parse/validate/canonicalize, Record, and SQL |
| `Ocaml_serde.Effects` | [`lib/effects.mli`](../lib/effects.mli) | Effects | `Effect.Deep` streaming JSON/NDJSON, ambient SQL, `$ref`, and telemetry |
| `Ocaml_serde.Raw_ffi` | [`lib/raw/raw_ffi.mli`](../lib/raw/raw_ffi.mli) | Low-Level FFI | Generated zero-dependency OCaml 5.5 `external` C89 bindings |

---

## 2. Signature Reference by Subsystem

### 2.1 Diagnostics, Combinators & Exact Numerics

#### `Span`
```ocaml
type t = { source : string; line : int; column : int; byte_offset : int }
val dummy : t
val make : ?source:string -> line:int -> column:int -> byte_offset:int -> unit -> t
val of_loc_pod : ?source:string -> Raw_ffi.ocaml_serde_loc_pod -> t
val of_parse_err_pod : ?source:string -> Raw_ffi.ocaml_serde_parse_err_pod -> t option
val equal : t -> t -> bool
val compare : t -> t -> int
val to_string : t -> string
val pp : Format.formatter -> t -> unit
```

#### `Error`
```ocaml
type code =
  | Memory | Invalid_argument | Io | System | Not_found | Parse | Not_supported
  | Type_mismatch | Missing_field | Unknown_field | Unknown_variant
  | Skipped_variant | Out_of_bounds | Numeric_overflow | Constraint_violation
  | Duplicate_key | Max_depth | Schema_validation | Patch_test_failed
  | Sql_syntax | Sql_type_mismatch | Sql_expected_single_row
  | Sql_unexpected_null | Sql_empty_array_in_clause
  | Closed_handle | Invalidated_handle | Borrowed_immutable | Buffer_too_small

type t = {
  code : code;
  message : string;
  path : string list;
  column_or_field : string option;
  span : Span.t option;
}

val make : ?path:string list -> ?column_or_field:string -> ?span:Span.t -> code -> string -> t
val of_c_code : ?span:Span.t -> ?detail:string -> int -> t
val lift_ffi : ?span:Span.t -> ?detail:string -> ('a, int) result -> ('a, t) result
val with_field : string -> t -> t
val with_index : int -> t -> t
val with_column : string -> t -> t
val with_span : Span.t -> t -> t
val format_path : string list -> string
val code_equal : code -> code -> bool
val code_to_string : code -> string
val to_string : t -> string
val pp : Format.formatter -> t -> unit
val equal : t -> t -> bool
val is_not_found : t -> bool
val is_validation_error : t -> bool
```

#### `Result_syntax`
```ocaml
val ( let* ) : ('a, Error.t) result -> ('a -> ('b, Error.t) result) -> ('b, Error.t) result
val ( let+ ) : ('a, Error.t) result -> ('a -> 'b) -> ('b, Error.t) result
val ( and+ ) : ('a, Error.t) result -> ('b, Error.t) result -> ('a * 'b, Error.t) result
val return : 'a -> ('a, Error.t) result
val fail : Error.code -> string -> ('a, Error.t) result
val guard : bool -> (unit -> Error.t) -> (unit, Error.t) result
val map_list : ('a -> ('b, Error.t) result) -> 'a list -> ('b list, Error.t) result
val map_array : ('a -> ('b, Error.t) result) -> 'a array -> ('b array, Error.t) result
val mapi_array : (int -> 'a -> ('b, Error.t) result) -> 'a array -> ('b array, Error.t) result
val iter_array : ('a -> (unit, Error.t) result) -> 'a array -> (unit, Error.t) result
val fold_left_m : ('acc -> 'a -> ('acc, Error.t) result) -> 'acc -> 'a list -> ('acc, Error.t) result
val protect : finally:(unit -> (unit, Error.t) result) -> (unit -> ('a, Error.t) result) -> ('a, Error.t) result
```

#### `Int128`, `Decimal`, `Number`, `Payload`
- **`Int128.Uint64`**: `type t = { bits : int64 }`, `zero`, `max_int`, `of_bits`, `to_bits`, `of_int`, `to_int`, `of_int64`, `to_int64`, `of_string`, `to_string`, `equal`, `compare`, `pp`.
- **`Int128.Uint128`**: `type t = { low : int64; high : int64 }`, `zero`, `max_int`, `of_uint64`, `to_uint64`, `of_pod`, `to_pod`, `of_string`, `to_string`, `equal`, `compare`, `pp`.
- **`Int128`**: `type t = { low : int64; high : int64 }`, `zero`, `min_int`, `max_int`, `of_int`, `of_int64`, `to_int64`, `of_pod`, `to_pod`, `of_string`, `to_string`, `equal`, `compare`, `pp`.
- **`Decimal`**: `type t = { limbs : int64 array; scale : int; negative : bool; is_nan : bool }`, `zero`, `one`, `nan`, `is_zero`, `of_int`, `of_int64`, `to_int64`, `of_float`, `to_float`, `of_pod`, `to_pod`, `of_string`, `to_string`, `equal`, `compare`, `pp`.
- **`Number`**: `type t = Int of int | Int64 of int64 | Uint64 of Int128.Uint64.t | Int128 of Int128.t | Uint128 of Int128.Uint128.t | Float of float | Decimal of Decimal.t | Raw_lexeme of string`, `of_int`, `of_int64`, `of_uint64`, `of_int128`, `of_uint128`, `of_float`, `of_decimal`, `of_lexeme`, `is_valid_json_lexeme`, `to_lexeme`, `to_int`, `to_int64`, `to_uint64`, `to_int128`, `to_uint128`, `to_float`, `to_decimal`, `equal`, `pp`.
- **`Payload`**: `type bigstring`, `type t = String_slice of ... | Bytes_slice of ... | Bigstring_slice of ...`, `of_string`, `of_string_slice`, `of_bytes`, `of_bytes_slice`, `of_bigstring`, `of_bigstring_slice`, `create_bigstring`, `bigstring_of_string`, `bigstring_to_string`, `length`, `to_bytes`, `to_string`.

---

### 2.2 Axis 1: JSON, Phantom-Typed DOM, Querying, Patching, Schema & Streaming

- **`Parse_options`**: `strict`, `jsonc`, `strict_unique_keys`, `make ?allow_comments ?allow_trailing_commas ?reject_duplicate_keys ?max_depth ()`, `to_pod`, `equal`, `pp`.
- **`Json_value` (`Json`)**: `type t = Null | Bool of bool | Number of Number.t | String of string | Array of t list | Object of (string * t) list`, smart constructors (`null`, `bool`, `int`, `int64`, `uint64`, `int128`, `uint128`, `float`, `decimal`, `string`, `array`, `object_`), typed extractors (`as_bool`, `as_number`, `as_int`, `as_int64`, `as_float`, `as_decimal`, `as_string`, `as_list`, `as_assoc`, `find`, `find_opt`), `of_payload`, `of_string`, `of_file`, `to_string ?pretty ?canonical`, `equal`, `pp`.
- **`Dom`**:
  - Phantom markers: `type owned`, `type borrowed`, `type ro`, `type rw`, `type ('own, 'perm) t`.
  - Lifecycle & inspection: `close`, `is_valid`, `read_only`, `deep_copy`, `equals`, `get_kind`, `get_bool`, `get_int`, `get_float`, `get_int64`, `get_uint64`, `get_int128`, `get_uint128`, `get_decimal`, `get_number`, `get_bytes`, `get_string`, `get_span`, `to_json_value`, `of_json_value`.
  - Parsing & serialization: `parse`, `parse_string`, `parse_file`, `to_string`, `serialize_to_bigstring`, `write_file`.
  - Containers: `Dom.Obj` (`of_dom`, `to_dom`, `close`, `length`, `entry_at`, `has`, `dothas`, `get`, `get_opt`, `dotget`, `set`, `dotset`, `remove`, `dotremove`, `clear`, `to_list`, `keys`, `to_seq`) and `Dom.Arr` (`of_dom`, `to_dom`, `close`, `length`, `get`, `append`, `insert`, `replace`, `remove`, `clear`, `to_list`, `to_array`, `to_seq`).
- **`Raw_ptr`**: `take_json_value`, `borrow_json_value_ro`, `borrow_json_value_rw`, `into_json_value_ptr`, `as_json_value_ptr`.
- **`Pointer`**: `root`, `escape_token`, `unescape_token`, `of_string`, `of_tokens`, `to_tokens`, `to_string`, `get_dom`, `get_dom_opt`, `set_dom`, `remove_dom`, `get_value`, `set_value`, `remove_value`, `equal`, `pp`.
- **`Jsonpath`**: `compile`, `to_string`, `query_dom`, `query_values`, `eval_string`, `equal`, `pp`.
- **`Patch`**: `type op = Add ... | Remove ... | Replace ... | Move ... | Copy ... | Test ...`, `op_to_json_value`, `op_of_json_value`, `ops_to_dom`, `ops_of_dom`, `merge_patch_dom`, `merge_patch_value`, `merge_patch_string`, `diff_dom`, `diff_values`, `apply_dom`, `apply_raw_dom`, `apply_values`, `equal_op`, `pp_op`.
- **`Json_schema`**: `of_dom`, `of_json_value`, `of_string`, `close`, `is_valid`, `as_dom`, `validate_dom`, `validate_value`, `validate_string`.
- **`Ndjson`**: `parse_line_dom`, `parse_line_value`, `parse_all_dom`, `parse_values`, `to_seq`, `serialize_dom`, `serialize_values`.
- **`Push_parser`**: `create`, `close`, `is_valid`, `feed_bytes`, `feed_string`, `feed_payload`, `status`, `finish_dom`, `finish_value`.

---

### 2.3 Axis 2: Record, OOP Class, Reflected C89 Struct & `cdd-ocaml` Runtime

- **`Field_attr`**: `container`, `default_container`, `make`, `default`, `resolve_ser_name`, `resolve_de_name`, `accepted_de_names`, `should_skip_ser`, `should_skip_de`, `check_numeric_bounds`, `check_length_bounds`, `to_c_spec_pod`.
- **`Scalar`**: GADT `'a Scalar.t` (`Bool`, `Int`, `Int32`, `Int64`, `Uint64`, `Int128`, `Uint128`, `Float`, `Decimal`, `String`, `Bytes_base64`, `Bytes_hex`, `Enum`, `Custom`), `custom`, `encode_base64`, `decode_base64`, `encode_hex`, `decode_hex`, `to_dom`, `of_dom`, `to_json_value`, `of_json_value`, `to_wire_string`, `of_wire_string`, `to_json_schema`.
- **`Record`**:
  - Builders: `object_`, `field`, `field_opt`, `field_default`, `field_nested`, `field_nested_opt`, `field_array`, `field_list`, `field_map`, `field_flatten`, `field_raw_json`, `seal`, `fix`.
  - Collections & Unions: `Record.Elem.{scalar, schema, raw_json}`, `Record.Union.{External, Internal, Adjacent, Untagged, case_unit, case_scalar, case_record, make}`.
  - Operations & Functor: `schema_name`, `validate_schema`, `equal`, `validate`, `to_dom`, `of_dom`, `to_json_value`, `of_json_value`, `to_json_string`, `of_json_string`, `diff_merge_patch`, `apply_merge_patch`, `apply_json_patch`, `url_encode`, `url_decode`, `to_form_urlencoded`, `of_form_urlencoded`, `to_json_schema`, `Record.Make`.
- **`Class_serde`**: `serializable_object`, `mutable_patchable_object`, `class_`, `method_field`, `method_opt`, `method_default`, `method_nested`, `method_array`, `method_list`, `seal`, `as_record_schema`, `equal`, `validate`, `to_dom`, `of_dom`, `to_json_value`, `of_json_value`, `to_json_string`, `of_json_string`, `apply_merge_patch_in_place`, `apply_json_patch_in_place`, `to_form_urlencoded`, `of_form_urlencoded`, `to_json_schema`.
- **`C_struct`**: `field_def`, `define`, `of_c_type_info_ptr`, `lookup_registered`, `close_schema`, `info`, `default_inst`, `close_inst`, `take_ptr`, `borrow_ptr`, `as_ptr`, `deepcopy`, `equals`, `validate`, `get_int64`/`set_int64`, `get_int`/`set_int`, `get_bool`/`set_bool`, `get_float`/`set_float`, `get_string_opt`/`set_string_opt`, `get_string`/`set_string`, `to_dom`, `of_dom`, `to_json_value`, `of_json_value`, `to_json_string`, `of_json_string`, `merge_patch`, `apply_merge_patch`, `apply_json_patch`, `to_form_urlencoded`, `of_form_urlencoded`, `of_cli_args`, `to_json_schema`, `bridge_record`, `bridge_class`.
- **`Runtime`**: `type json`, `type decode_error`, `decode_error_to_string`, `to_serde_error`, `to_json_value`, `of_json_value`, `parse_string`, `to_string`, `expect_object`, `find_field`, `decode_bool`, `decode_int`, `decode_float`, `decode_string`, `decode_nullable`, `decode_list`.

---

### 2.4 Axis 3: Case Transformations & Enum Codecs

- **`Case_rule`**: `type t = None_ | Lowercase | Uppercase | Pascal_case | Camel_case | Snake_case | Screaming_snake_case | Kebab_case | Screaming_kebab_case | Train_case`, `to_c_tag`, `of_c_tag`, `of_string`, `to_string`, `apply`, `replace_all`, `equal`, `pp`.
- **`Enum`**: `variant`, `fallback`, `make`, `of_c_enum_meta`, `close`, `is_valid`, `name`, `wire_names`, `to_string`, `of_string`, `to_int`, `of_int`, `to_json_value`, `of_json_value`, `to_dom`, `of_dom`, `to_json_string`, `of_json_string`, `to_json_schema`, `to_sql_check_expr`, `to_postgres_create_enum_sql`.

---

### 2.5 Axis 4: 5-Dialect SQL DDL, DML, Arrays & `Sql.Shape`

- **`Sql_dialect`**: `Sqlite | Postgres | Mysql | Db2 | Odbc`, phantom markers (`sqlite`, `postgres`, `mysql`, `db2`, `odbc`), `of_string`, `to_string`, `quote_ident`, `placeholder`, `equal`, `pp`.
- **`Sql_value`**: `type cell`, `Row.t` (`row`), `Rowset.t` (`rowset`), `find_column`, `row_at`, `cell_to_sql_literal`, `cell_of_sql_literal`, `cell_to_json_value`, `cell_of_json_value`, `rowset_to_c_buf`, `rowset_of_c_buf`, `rowset_to_dom`, `rowset_of_dom`, `rowset_to_json_value`, `rowset_of_json_value`.
- **`Sql_array`**: `scalar_of_cell`, `cell_of_scalar`, `encode_pg_array`, `decode_pg_array`, `encode_pg_opt_array`, `decode_pg_opt_array`, `encode_json_array`, `decode_json_array`, `hydrate_column_rows`, `dehydrate_column_rows`.
- **`Sql_ddl`**: `create_table_of_c_struct`, `create_table_of_record`, `create_table_of_class`, `parse_create_table`, `ddl_to_json_schema`.
- **`Sql_dml`**: `type query = { sql : string; params : Sql_value.cell array }`, `dehydrate_record_row`, `select_sql`, `insert_one_sql`, `insert_many_sql`, `update_sql`, `update_partial_sql`, `upsert_sql`, `where_in_scalars_sql`, `json_to_insert_literal_sql`.
- **`Sql`**:
  - `Sql.Shape`: `scalar`, `scalar_opt`, `scalar_column_array`, `scalar_wire_array`, `record`, `class_`, `c_struct`, `record_array`, `class_array`, `c_struct_array`, `as_list`, `as_seq`.
  - Operations & Functor: `hydrate_cell`, `hydrate_row`, `hydrate`, `dehydrate`, `dehydrate_params`, `to_sql_values_literal`, `EXECUTOR`, `DRIVER`, `Make_driver`.

---

### 2.6 OCaml 5.5+ Native Modules (`Classes`, `Domains`, `Effects`)

- **`Classes`**: `json_document`, `json_object_view`, `json_array_view`, `push_parser_obj`, `schema_validator_obj`, `enum_codec_obj`, `record_codec_obj`, `sql_shape_obj` and their companion `*_ops` class types.
- **`Domains`**: `parse_json_batch`, `validate_json_batch`, `canonicalize_json_batch`, `decode_records_parallel`, `encode_records_parallel`, `hydrate_sql_chunks_parallel`.
- **`Effects`**: `Read_chunk`, `Write_chunk`, `Exec_sql_query`, `Resolve_schema_ref`, `Serde_telemetry`, `stream_parse_json`, `stream_encode_ndjson`, `query_ambient`, `exec_insert_ambient`, `resolve_ref_ambient`, `with_string_stream`, `with_buffer_sink`, `with_sql_executor`, `with_mock_sql_rows`, `with_ref_resolver`, `with_telemetry`.

---

## 3. Optional Ctypes Package (`Ocaml_serde_ctypes`)

Package `ocaml-serde-ctypes` ([`lib_ctypes/ocaml_serde_ctypes.mli`](../lib_ctypes/ocaml_serde_ctypes.mli)) exposes `Ctypes` / `Ctypes.Foreign` bindings generated by `cdd-c bind -l ocaml` for dynamic foreign interoperability:

- **Library Loader**: `val _open_lib : unit -> Dl.library` (honors `OCAML_SERDE_C_LIB_PATH` when set).
- **Status Enum**: `Ocaml_serde_ctypes.Ocaml_serde_error.t` polymorphic variant (`` `OCAML_SERDE_OK `` .. `` `OCAML_SERDE_ERROR_BUFFER_TOO_SMALL `` | `` `Unknown of int ``), `of_int`, `to_int`, `t_view`.
- **Opaque Ctypes Struct Descriptors**: `ocaml_serde_node_t`, `ocaml_serde_obj_t`, `ocaml_serde_arr_t`, `ocaml_serde_push_t`, `ocaml_serde_enum_meta_t`, `ocaml_serde_type_meta_t`, `ocaml_serde_c_inst_t`, `ocaml_serde_sql_buf_t`.
- **POD Ctypes Struct Descriptors**: `ocaml_serde_i128_pod_t`, `ocaml_serde_u128_pod_t`, `ocaml_serde_decimal_pod_t`, `ocaml_serde_parse_opts_pod_t`, `ocaml_serde_parse_err_pod_t`, `ocaml_serde_loc_pod_t`, `ocaml_serde_field_spec_pod_t`.
- **Foreign Functions**: 1-to-1 wrappers for every function in `include/ocaml_serde_ffi.h` returning `('out, ocaml_serde_error_t) result`.
- **Unified `Ocaml_serde.Error.t` Bridge**:
  ```ocaml
  val to_serde_error : Ocaml_serde_error.t -> Ocaml_serde.Error.t
  val lift_result :
    ('a, Ocaml_serde_error.t) result -> ('a, Ocaml_serde.Error.t) result
  ```
