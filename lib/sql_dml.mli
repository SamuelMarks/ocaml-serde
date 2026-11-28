(** Parameterized 5-dialect SQL DML (`SELECT`, single/batched `INSERT`, full/partial `UPDATE`, `UPSERT`, `WHERE col IN (...)`) synthesis and bind-parameter extraction. *)

(** Parameterized SQL statement paired with its ordered bind-parameter vector. *)
type query = {
  sql : string;  (** Dialect-specific SQL statement text (`$1..$N` or `?` placeholders). *)
  params : Sql_value.cell array;  (** Positional bind parameters matching placeholders in [sql]. *)
}

(** Dehydrates a single record [v] into an ordered {!Sql_value.row} matching [schema]'s SQL columns.
    @param dialect Optional target dialect (controls PostgreSQL vs JSON scalar-array column encoding; defaults to {!Sql_dialect.Postgres}).
    @param schema Object record schema.
    @param v Record value to dehydrate.
    @return [Ok row] or [Error e]. *)
val dehydrate_record_row :
  ?dialect:Sql_dialect.t ->
  'r Record.schema ->
  'r ->
  (Sql_value.row, Error.t) result

(** Synthesizes a parameterized `SELECT <cols> FROM <tbl> [WHERE <pk> = <p1>]` query for [schema].
    @param table_name Optional SQL table name override (defaults to [Record.schema_name schema]).
    @param pk_col Optional primary-key column name for `WHERE` filtering.
    @param where_pk Optional primary-key bind value (requires [pk_col]).
    @param dialect Target SQL dialect.
    @param schema Object record schema.
    @return [Ok query] or [Error e]. *)
val select_sql :
  ?table_name:string ->
  ?pk_col:string ->
  ?where_pk:Sql_value.cell ->
  dialect:Sql_dialect.t ->
  'r Record.schema ->
  (query, Error.t) result

(** Synthesizes a parameterized single-row `INSERT INTO <tbl> (<cols>) VALUES (...)` query and bind vector for [v].
    @param table_name Optional SQL table name override.
    @param dialect Target SQL dialect.
    @param schema Object record schema.
    @param v Record instance to insert.
    @return [Ok query] or [Error e]. *)
val insert_one_sql :
  ?table_name:string ->
  dialect:Sql_dialect.t ->
  'r Record.schema ->
  'r ->
  (query, Error.t) result

(** Synthesizes a batched multi-row `INSERT INTO <tbl> (<cols>) VALUES (...), ...` query and flat bind vector from an array of records.
    @param table_name Optional SQL table name override.
    @param dialect Target SQL dialect.
    @param schema Object record schema.
    @param items Non-empty array of records to batch-insert.
    @return [Ok query] or [Error Invalid_argument] when [items] is empty. *)
val insert_many_sql :
  ?table_name:string ->
  dialect:Sql_dialect.t ->
  'r Record.schema ->
  'r array ->
  (query, Error.t) result

(** Synthesizes a full `UPDATE <tbl> SET ... WHERE <pk> = <p_last>` query updating all non-PK columns of [v].
    @param table_name Optional SQL table name override.
    @param dialect Target SQL dialect.
    @param pk Primary-key wire column name.
    @param schema Object record schema.
    @param v Updated record instance.
    @return [Ok query] or [Error Missing_field] / [Error e]. *)
val update_sql :
  ?table_name:string ->
  dialect:Sql_dialect.t ->
  pk:string ->
  'r Record.schema ->
  'r ->
  (query, Error.t) result

(** Compares [before] and [after] records column-by-column and emits a partial `UPDATE` touching ONLY changed columns (`Ok None` when identical).
    @param table_name Optional SQL table name override.
    @param dialect Target SQL dialect.
    @param pk Primary-key wire column name.
    @param schema Object record schema.
    @param before Baseline record snapshot.
    @param after Modified record snapshot.
    @return [Ok (Some query)] when dirty columns exist, [Ok None] when unchanged, or [Error e]. *)
val update_partial_sql :
  ?table_name:string ->
  dialect:Sql_dialect.t ->
  pk:string ->
  'r Record.schema ->
  before:'r ->
  after:'r ->
  (query option, Error.t) result

(** Synthesizes a dialect-native `UPSERT` (`ON CONFLICT DO UPDATE` for SQLite/Postgres, `ON DUPLICATE KEY UPDATE` for MySQL, `MERGE INTO` for Db2/ODBC).
    @param table_name Optional SQL table name override.
    @param dialect Target SQL dialect.
    @param pk Primary-key wire column name.
    @param schema Object record schema.
    @param v Record instance to upsert.
    @return [Ok query] or [Error e]. *)
val upsert_sql :
  ?table_name:string ->
  dialect:Sql_dialect.t ->
  pk:string ->
  'r Record.schema ->
  'r ->
  (query, Error.t) result

(** Synthesizes a parameterized `<column> IN (<p1>, ..., <pN>)` SQL predicate and bind vector from a scalar array.
    @param allow_empty Emit safe `1 = 0` predicate when [items] is empty if [true] (default [true]); fail with {!Error.Sql_empty_array_in_clause} if [false].
    @param dialect Target SQL dialect.
    @param column Unquoted SQL column identifier.
    @param witness Element scalar witness.
    @param items Array of scalar filter values.
    @return [Ok query] or [Error Sql_empty_array_in_clause] / [Error e]. *)
val where_in_scalars_sql :
  ?allow_empty:bool ->
  dialect:Sql_dialect.t ->
  column:string ->
  's Scalar.t ->
  's array ->
  (query, Error.t) result

(** Converts a JSON array of objects directly into a literal multi-row `INSERT INTO <table_name> (...) VALUES ...;` SQL script for [dialect].
    @param dialect Target SQL dialect.
    @param table_name Target SQL table identifier.
    @param json_rows JSON array of row objects (or single JSON object).
    @return [Ok insert_sql_script] or [Error e]. *)
val json_to_insert_literal_sql :
  dialect:Sql_dialect.t ->
  table_name:string ->
  Json_value.t ->
  (string, Error.t) result
