(** Bidirectional 5-dialect SQL DDL (`CREATE TABLE`, `ENUM` / `CHECK`) synthesis and `CREATE TABLE` parser. *)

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
val create_table_of_c_struct :
  ?table_name:string ->
  ?pk:string ->
  ?if_not_exists:bool ->
  dialect:Sql_dialect.t ->
  's C_struct.schema ->
  (string, Error.t) result

(** Synthesizes a dialect-specific `CREATE TABLE` DDL statement (with `VARCHAR(n)`, `DECIMAL(38,9)`, `JSONB`/`JSON`, native arrays, `CHECK` enum constraints, and `PRIMARY KEY`) from an OCaml {!Record.type-schema}.
    @param table_name Optional SQL table name override (defaults to [Record.schema_name schema]).
    @param pk Optional primary key column name.
    @param if_not_exists Emit `IF NOT EXISTS` where supported by [dialect] (defaults to [false]).
    @param dialect Target SQL dialect.
    @param schema Object record schema.
    @return [Ok ddl_sql] or [Error e]. *)
val create_table_of_record :
  ?table_name:string ->
  ?pk:string ->
  ?if_not_exists:bool ->
  dialect:Sql_dialect.t ->
  'r Record.schema ->
  (string, Error.t) result

(** Synthesizes a dialect-specific `CREATE TABLE` DDL statement from an OCaml {!Class_serde.type-schema}.
    @param table_name Optional SQL table name override (defaults to [Class_serde.schema_name schema]).
    @param pk Optional primary key column name.
    @param if_not_exists Emit `IF NOT EXISTS` where supported by [dialect] (defaults to [false]).
    @param dialect Target SQL dialect.
    @param schema OCaml class schema.
    @return [Ok ddl_sql] or [Error e]. *)
val create_table_of_class :
  ?table_name:string ->
  ?pk:string ->
  ?if_not_exists:bool ->
  dialect:Sql_dialect.t ->
  'c Class_serde.schema ->
  (string, Error.t) result

(** Parses a SQL `CREATE TABLE` DDL statement into a {!parsed_ddl} record via C `ocaml_serde_sql_parse_create_table`.
    @param ddl_sql SQL `CREATE TABLE ... (...)` statement text.
    @return [Ok parsed] or [Error Sql_syntax] / [Error e]. *)
val parse_create_table : string -> (parsed_ddl, Error.t) result

(** Parses a SQL `CREATE TABLE` DDL statement and emits its equivalent Draft 2020-12 JSON Schema AST.
    @param ddl_sql SQL `CREATE TABLE ... (...)` statement text.
    @return [Ok json_schema] or [Error Sql_syntax] / [Error e]. *)
val ddl_to_json_schema : string -> (Json_value.t, Error.t) result
