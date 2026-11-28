(** Bidirectional 5-dialect SQL DDL (`CREATE TABLE`, `ENUM` / `CHECK`) synthesis and `CREATE TABLE` parser. *)

open Result_syntax

(** Result of parsing a SQL `CREATE TABLE` statement into a dynamic reflected C89 schema. *)
type parsed_ddl = {
  table_name : string;  (** Unquoted SQL table identifier. *)
  primary_key : string option;  (** Primary key column name when declared. *)
  c_schema : unit C_struct.schema;  (** Sealed reflected C89 schema representing the table columns. *)
}

(** Synthesizes a dialect-specific `CREATE TABLE` DDL statement from a reflected {!C_struct.type-schema} via `cdd-c`.
    @param table_name Optional SQL table name override (defaults to C struct tag name).
    @param pk Optional primary key column name.
    @param if_not_exists Emit `IF NOT EXISTS` where supported by [dialect] (defaults to [false]).
    @param dialect Target SQL dialect.
    @param schema Reflected C89 struct schema.
    @return [Ok ddl_sql] or [Error e]. *)
let create_table_of_c_struct ?(table_name = "") ?(pk = "")
    ?(if_not_exists = false) ~dialect schema =
  Error.lift_ffi
    (Raw_ffi.ocaml_serde_sql_emit_create_table
       (Sql_dialect.to_c_tag dialect)
       table_name pk
       (if if_not_exists then 1l else 0l)
       (C_struct.Internal.raw_meta schema))

(** Maps a logical {!Record.Internal.sql_col_kind} to its SQL column type string for [dialect].
    @param dialect Target SQL dialect.
    @param k Logical column kind.
    @return SQL data type expression. *)
let rec sql_type_of_col_kind dialect k =
  let open Record.Internal in
  match (dialect, k) with
  | Sql_dialect.Sqlite, Col_bool -> "INTEGER"
  | Sql_dialect.Postgres, Col_bool -> "BOOLEAN"
  | Sql_dialect.Mysql, Col_bool -> "TINYINT(1)"
  | Sql_dialect.Db2, Col_bool -> "BOOLEAN"
  | Sql_dialect.Odbc, Col_bool -> "SMALLINT"
  | Sql_dialect.Sqlite, (Col_int32 | Col_int64 | Col_uint64) -> "INTEGER"
  | ( ( Sql_dialect.Postgres | Sql_dialect.Mysql | Sql_dialect.Db2
      | Sql_dialect.Odbc ),
      Col_int32 ) ->
      "INTEGER"
  | (Sql_dialect.Postgres | Sql_dialect.Db2 | Sql_dialect.Odbc), Col_int64 ->
      "BIGINT"
  | Sql_dialect.Mysql, Col_int64 -> "BIGINT"
  | Sql_dialect.Mysql, Col_uint64 -> "BIGINT UNSIGNED"
  | (Sql_dialect.Postgres | Sql_dialect.Db2 | Sql_dialect.Odbc), Col_uint64 ->
      "NUMERIC(20, 0)"
  | Sql_dialect.Sqlite, Col_int128 -> "TEXT"
  | ( ( Sql_dialect.Postgres | Sql_dialect.Mysql | Sql_dialect.Db2
      | Sql_dialect.Odbc ),
      Col_int128 ) ->
      "DECIMAL(38, 0)"
  | Sql_dialect.Sqlite, Col_float -> "REAL"
  | (Sql_dialect.Postgres | Sql_dialect.Odbc), Col_float -> "DOUBLE PRECISION"
  | (Sql_dialect.Mysql | Sql_dialect.Db2), Col_float -> "DOUBLE"
  | Sql_dialect.Sqlite, Col_decimal -> "NUMERIC"
  | Sql_dialect.Db2, Col_decimal -> "DECFLOAT(34)"
  | (Sql_dialect.Postgres | Sql_dialect.Mysql | Sql_dialect.Odbc), Col_decimal ->
      "DECIMAL(38, 9)"
  | Sql_dialect.Sqlite, Col_text _ -> "TEXT"
  | ( ( Sql_dialect.Postgres | Sql_dialect.Mysql | Sql_dialect.Db2
      | Sql_dialect.Odbc ),
      Col_text { max_len = Some n; _ } ) ->
      Printf.sprintf "VARCHAR(%d)" (Int.max 1 n)
  | Sql_dialect.Postgres, Col_text { max_len = None; _ } -> "TEXT"
  | Sql_dialect.Mysql, Col_text { max_len = None; _ } -> "TEXT"
  | (Sql_dialect.Db2 | Sql_dialect.Odbc), Col_text { max_len = None; _ } ->
      "VARCHAR(4096)"
  | Sql_dialect.Postgres, Col_blob -> "BYTEA"
  | (Sql_dialect.Sqlite | Sql_dialect.Mysql | Sql_dialect.Db2), Col_blob ->
      "BLOB"
  | Sql_dialect.Odbc, Col_blob -> "VARBINARY(4096)"
  | Sql_dialect.Postgres, Col_scalar_array elem_k ->
      sql_type_of_col_kind dialect elem_k ^ "[]"
  | Sql_dialect.Mysql, Col_scalar_array _ -> "JSON"
  | (Sql_dialect.Sqlite | Sql_dialect.Db2 | Sql_dialect.Odbc), Col_scalar_array _
    ->
      sql_type_of_col_kind dialect (Col_text { max_len = None; enum_wires = None })
  | Sql_dialect.Postgres, Col_json -> "JSONB"
  | Sql_dialect.Mysql, Col_json -> "JSON"
  | Sql_dialect.Sqlite, Col_json -> "TEXT"
  | (Sql_dialect.Db2 | Sql_dialect.Odbc), Col_json -> "CLOB"

(** Formats a SQL single-quoted string literal escaping embedded `'` as `''`.
    @param s Input string.
    @return Quoted SQL string literal. *)
let quote_sql_str s =
  "'" ^ String.replace_all ~sub:"'" ~by:"''" s ^ "'"

(** Synthesizes a dialect-specific `CREATE TABLE` DDL statement from an OCaml {!Record.type-schema}.
    @param table_name Optional SQL table name override (defaults to [Record.schema_name schema]).
    @param pk Optional primary key column name.
    @param if_not_exists Emit `IF NOT EXISTS` where supported by [dialect] (defaults to [false]).
    @param dialect Target SQL dialect.
    @param schema Object record schema.
    @return [Ok ddl_sql] or [Error e]. *)
let create_table_of_record ?table_name ?pk ?(if_not_exists = false) ~dialect
    schema =
  let* cols = Record.Internal.extract_columns schema in
  if Int.equal (List.length cols) 0 then
    fail Error.Invalid_argument
      "Cannot emit CREATE TABLE for record schema with zero columns"
  else
    let raw_tbl =
      match table_name with
      | Some t -> if String.equal t "" then Record.schema_name schema else t
      | None -> Record.schema_name schema
    in
    let* q_tbl = Sql_dialect.quote_ident dialect raw_tbl in
    let ine =
      if not if_not_exists then ""
      else
        match dialect with
        | Sql_dialect.Sqlite | Sql_dialect.Postgres | Sql_dialect.Mysql ->
            "IF NOT EXISTS "
        | Sql_dialect.Db2 | Sql_dialect.Odbc -> ""
    in
    let* col_defs =
      Result_syntax.map_list
        (fun (c : Record.Internal.col_desc) ->
          let* q_col =
            Sql_dialect.quote_ident dialect c.Record.Internal.col_wire_name
          in
          let sql_ty = sql_type_of_col_kind dialect c.Record.Internal.col_kind in
          let is_pk =
            match pk with
            | Some pk_name ->
                String.equal pk_name c.Record.Internal.col_wire_name
            | None -> false
          in
          let null_clause =
            if is_pk then " PRIMARY KEY NOT NULL"
            else if c.Record.Internal.col_nullable then ""
            else " NOT NULL"
          in
          let check_clause =
            match c.Record.Internal.col_kind with
            | Record.Internal.Col_text { enum_wires = Some (_ :: _ as wires); _ }
              ->
                let lits = String.concat ", " (List.map quote_sql_str wires) in
                Printf.sprintf " CHECK (%s IN (%s))" q_col lits
            | Record.Internal.Col_text { enum_wires = Some [] | None; _ }
            | Record.Internal.Col_bool | Record.Internal.Col_int32
            | Record.Internal.Col_int64 | Record.Internal.Col_uint64
            | Record.Internal.Col_int128 | Record.Internal.Col_float
            | Record.Internal.Col_decimal | Record.Internal.Col_blob
            | Record.Internal.Col_scalar_array _ | Record.Internal.Col_json ->
                ""
          in
          Ok ("  " ^ q_col ^ " " ^ sql_ty ^ null_clause ^ check_clause))
        cols
    in
    Ok
      (Printf.sprintf "CREATE TABLE %s%s (\n%s\n);" ine q_tbl
         (String.concat ",\n" col_defs))

(** Synthesizes a dialect-specific `CREATE TABLE` DDL statement from an OCaml {!Class_serde.type-schema}.
    @param table_name Optional SQL table name override (defaults to [Class_serde.schema_name schema]).
    @param pk Optional primary key column name.
    @param if_not_exists Emit `IF NOT EXISTS` where supported by [dialect] (defaults to [false]).
    @param dialect Target SQL dialect.
    @param schema OCaml class schema.
    @return [Ok ddl_sql] or [Error e]. *)
let create_table_of_class ?table_name ?pk ?if_not_exists ~dialect schema =
  create_table_of_record ?table_name ?pk ?if_not_exists ~dialect
    (Class_serde.as_record_schema schema)

(** Parses a SQL `CREATE TABLE` DDL statement into a {!parsed_ddl} record via C `ocaml_serde_sql_parse_create_table`.
    @param ddl_sql SQL `CREATE TABLE ... (...)` statement text.
    @return [Ok parsed] or [Error Sql_syntax] / [Error e]. *)
let parse_create_table ddl_sql =
  let+ tbl, pk_raw, raw_meta =
    Error.lift_ffi (Raw_ffi.ocaml_serde_sql_parse_create_table ddl_sql)
  in
  {
    table_name = tbl;
    primary_key = (if String.equal pk_raw "" then None else Some pk_raw);
    c_schema = C_struct.Internal.wrap_meta raw_meta;
  }

(** Parses a SQL `CREATE TABLE` DDL statement and emits its equivalent Draft 2020-12 JSON Schema AST.
    @param ddl_sql SQL `CREATE TABLE ... (...)` statement text.
    @return [Ok json_schema] or [Error Sql_syntax] / [Error e]. *)
let ddl_to_json_schema ddl_sql =
  let* parsed = parse_create_table ddl_sql in
  let res = C_struct.to_json_schema parsed.c_schema in
  let _ = C_struct.close_schema parsed.c_schema in
  res
