(** Parameterized 5-dialect SQL DML (`SELECT`, single/batched `INSERT`, full/partial `UPDATE`, `UPSERT`, `WHERE col IN (...)`) synthesis and bind-parameter extraction. *)

open Result_syntax

(** Parameterized SQL statement paired with its ordered bind-parameter vector. *)
type query = {
  sql : string;  (** Dialect-specific SQL statement text (`$1..$N` or `?` placeholders). *)
  params : Sql_value.cell array;  (** Positional bind parameters matching placeholders in [sql]. *)
}

(** Resolves an effective SQL table name from optional override or schema name.
    @param table_name Optional table name override.
    @param schema Record schema.
    @return Effective table name string. *)
let resolve_table_name table_name schema =
  match table_name with
  | Some t -> if String.equal t "" then Record.schema_name schema else t
  | None -> Record.schema_name schema

(** Converts a JSON value [jv] corresponding to reflected SQL column [col] into its typed {!Sql_value.cell}.
    @param dialect Target SQL dialect (for scalar-array wire formatting when needed).
    @param col Reflected column metadata.
    @param jv_opt Optional serialized JSON value (`None` when omitted optional field).
    @return [Ok cell] or [Error e]. *)
let json_field_to_sql_cell ~dialect (col : Record.Internal.col_desc) jv_opt =
  match jv_opt with
  | None -> Ok Sql_value.Null
  | Some Json_value.Null -> Ok Sql_value.Null
  | Some
      (( Json_value.Bool _ | Json_value.Number _ | Json_value.String _
       | Json_value.Array _ | Json_value.Object _ ) as jv) -> (
      match col.Record.Internal.col_kind with
      | Record.Internal.Col_bool ->
          let+ b = Json_value.as_bool jv in
          Sql_value.Bool b
      | Record.Internal.Col_int32 ->
          let+ i64 = Json_value.as_int64 jv in
          Sql_value.Int32 (Int64.to_int32 i64)
      | Record.Internal.Col_int64 ->
          let+ i64 = Json_value.as_int64 jv in
          Sql_value.Int64 i64
      | Record.Internal.Col_uint64 ->
          let* num = Json_value.as_number jv in
          let+ u64 = Number.to_uint64 num in
          Sql_value.Uint64 u64
      | Record.Internal.Col_int128 -> (
          let* num = Json_value.as_number jv in
          match Number.to_int128 num with
          | Ok i128 -> Ok (Sql_value.Int128 i128)
          | Error _ ->
              let+ lex = Number.to_lexeme num in
              Sql_value.Text lex)
      | Record.Internal.Col_float ->
          let+ f = Json_value.as_float jv in
          Sql_value.Float f
      | Record.Internal.Col_decimal ->
          let+ d = Json_value.as_decimal jv in
          Sql_value.Decimal d
      | Record.Internal.Col_text _ ->
          let+ s = Json_value.as_string jv in
          Sql_value.Text s
      | Record.Internal.Col_blob -> (
          let* s = Json_value.as_string jv in
          match Scalar.decode_base64 s with
          | Ok b -> Ok (Sql_value.Blob b)
          | Error _ ->
              let+ b = Scalar.decode_hex s in
              Sql_value.Blob b)
      | Record.Internal.Col_scalar_array _ -> (
          let* xs = Json_value.as_list jv in
          match dialect with
          | Sql_dialect.Postgres ->
              Ok
                (Sql_value.Array
                   (Array.of_list (List.map Sql_value.cell_of_json_value xs)))
          | Sql_dialect.Sqlite | Sql_dialect.Mysql | Sql_dialect.Db2
          | Sql_dialect.Odbc ->
              let+ js = Json_value.to_string jv in
              Sql_value.Text js)
      | Record.Internal.Col_json -> Ok (Sql_value.Json jv))

(** Dehydrates a single record [v] into an ordered {!Sql_value.row} matching [schema]'s SQL columns.
    @param dialect Optional target dialect (controls PostgreSQL vs JSON scalar-array column encoding; defaults to {!Sql_dialect.Postgres}).
    @param schema Object record schema.
    @param v Record value to dehydrate.
    @return [Ok row] or [Error e]. *)
let dehydrate_record_row ?(dialect = Sql_dialect.Postgres) schema v =
  let* cols = Record.Internal.extract_columns schema in
  let* jv = Record.to_json_value schema v in
  let* assoc = Json_value.as_assoc jv in
  let col_arr =
    Array.of_list
      (List.map
         (fun (c : Record.Internal.col_desc) ->
           c.Record.Internal.col_wire_name)
         cols)
  in
  let+ values =
    Result_syntax.map_array
      (fun (c : Record.Internal.col_desc) ->
        let jv_opt = List.assoc_opt c.Record.Internal.col_wire_name assoc in
        json_field_to_sql_cell ~dialect c jv_opt)
      (Array.of_list cols)
  in
  { Sql_value.Row.columns = col_arr; values }

(** Synthesizes a parameterized `SELECT <cols> FROM <tbl> [WHERE <pk> = <p1>]` query for [schema].
    @param table_name Optional SQL table name override (defaults to [Record.schema_name schema]).
    @param pk_col Optional primary-key column name for `WHERE` filtering.
    @param where_pk Optional primary-key bind value (requires [pk_col]).
    @param dialect Target SQL dialect.
    @param schema Object record schema.
    @return [Ok query] or [Error e]. *)
let select_sql ?table_name ?pk_col ?where_pk ~dialect schema =
  let* cols = Record.Internal.extract_columns schema in
  let tbl = resolve_table_name table_name schema in
  let cols_csv =
    String.concat ","
      (List.map
         (fun (c : Record.Internal.col_desc) ->
           c.Record.Internal.col_wire_name)
         cols)
  in
  let* eff_pk, params =
    match (pk_col, where_pk) with
    | None, None -> Ok ("", [||])
    | Some pk, Some pv -> Ok (pk, [| pv |])
    | Some _, None -> Ok ("", [||])
    | None, Some _ ->
        fail Error.Invalid_argument
          "select_sql requires ~pk_col when ~where_pk is supplied"
  in
  let+ sql =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_sql_build_dml
         (Sql_dialect.to_c_tag dialect)
         0l tbl cols_csv eff_pk 0 (-1L))
  in
  { sql; params }

(** Synthesizes a batched multi-row `INSERT INTO <tbl> (<cols>) VALUES (...), ...` query and flat bind vector from an array of records.
    @param table_name Optional SQL table name override.
    @param dialect Target SQL dialect.
    @param schema Object record schema.
    @param items Non-empty array of records to batch-insert.
    @return [Ok query] or [Error Invalid_argument] when [items] is empty. *)
let insert_many_sql ?table_name ~dialect schema items =
  let n_rows = Array.length items in
  if Int.equal n_rows 0 then
    fail Error.Invalid_argument
      "insert_many_sql requires a non-empty array of records"
  else
    let* rows =
      Result_syntax.map_array (dehydrate_record_row ~dialect schema) items
    in
    let first_cols = rows.(0).Sql_value.Row.columns in
    let cols_csv = String.concat "," (Array.to_list first_cols) in
    let tbl = resolve_table_name table_name schema in
    let+ sql =
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_sql_build_dml
           (Sql_dialect.to_c_tag dialect)
           1l tbl cols_csv "" n_rows (-1L))
    in
    let params =
      Array.concat
        (Array.to_list (Array.map (fun r -> r.Sql_value.Row.values) rows))
    in
    { sql; params }

(** Synthesizes a parameterized single-row `INSERT INTO <tbl> (<cols>) VALUES (...)` query and bind vector for [v].
    @param table_name Optional SQL table name override.
    @param dialect Target SQL dialect.
    @param schema Object record schema.
    @param v Record instance to insert.
    @return [Ok query] or [Error e]. *)
let insert_one_sql ?table_name ~dialect schema v =
  insert_many_sql ?table_name ~dialect schema [| v |]

(** Finds the zero-based index of primary-key column [pk] inside [columns].
    @param pk Primary-key column name.
    @param columns Ordered column header array.
    @return [Ok idx] or [Error Missing_field]. *)
let find_pk_index ~pk columns =
  let n = Array.length columns in
  let rec loop i =
    if i >= n then
      Error
        (Error.make ~column_or_field:pk Error.Missing_field
           (Printf.sprintf "Primary key column '%s' not found in schema" pk))
    else if String.equal columns.(i) pk then Ok i
    else loop (i + 1)
  in
  loop 0

(** Synthesizes a full `UPDATE <tbl> SET ... WHERE <pk> = <p_last>` query updating all non-PK columns of [v].
    @param table_name Optional SQL table name override.
    @param dialect Target SQL dialect.
    @param pk Primary-key wire column name.
    @param schema Object record schema.
    @param v Updated record instance.
    @return [Ok query] or [Error Missing_field] / [Error e]. *)
let update_sql ?table_name ~dialect ~pk schema v =
  let* r = dehydrate_record_row ~dialect schema v in
  let* pk_idx = find_pk_index ~pk r.Sql_value.Row.columns in
  let cols_csv = String.concat "," (Array.to_list r.Sql_value.Row.columns) in
  let tbl = resolve_table_name table_name schema in
  let+ sql =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_sql_build_dml
         (Sql_dialect.to_c_tag dialect)
         2l tbl cols_csv pk 1 (-1L))
  in
  let set_vals = ref [] in
  Array.iteri
    (fun idx cell ->
      if Int.equal idx pk_idx then () else set_vals := cell :: !set_vals)
    r.Sql_value.Row.values;
  let params =
    Array.of_list (List.rev (r.Sql_value.Row.values.(pk_idx) :: !set_vals))
  in
  { sql; params }

(** Compares [before] and [after] records column-by-column and emits a partial `UPDATE` touching ONLY changed columns (`Ok None` when identical).
    @param table_name Optional SQL table name override.
    @param dialect Target SQL dialect.
    @param pk Primary-key wire column name.
    @param schema Object record schema.
    @param before Baseline record snapshot.
    @param after Modified record snapshot.
    @return [Ok (Some query)] when dirty columns exist, [Ok None] when unchanged, or [Error e]. *)
let update_partial_sql ?table_name ~dialect ~pk schema ~before ~after =
  let* r_before = dehydrate_record_row ~dialect schema before in
  let* r_after = dehydrate_record_row ~dialect schema after in
  let* pk_idx = find_pk_index ~pk r_after.Sql_value.Row.columns in
  let n_cols = Array.length r_after.Sql_value.Row.columns in
  if n_cols > 62 then
    fail Error.Not_supported
      "update_partial_sql dirty bitmask supports up to 62 columns"
  else
    let mask = ref 0L in
    let dirty_vals = ref [] in
    for i = 0 to n_cols - 1 do
      if
        (not (Int.equal i pk_idx))
        && not
             (Sql_value.equal_cell r_before.Sql_value.Row.values.(i)
                r_after.Sql_value.Row.values.(i))
      then (
        mask := Int64.logor !mask (Int64.shift_left 1L i);
        dirty_vals := r_after.Sql_value.Row.values.(i) :: !dirty_vals)
      else ()
    done;
    if Int64.equal !mask 0L then Ok None
    else
      let cols_csv =
        String.concat "," (Array.to_list r_after.Sql_value.Row.columns)
      in
      let tbl = resolve_table_name table_name schema in
      let+ sql =
        Error.lift_ffi
          (Raw_ffi.ocaml_serde_sql_build_dml
             (Sql_dialect.to_c_tag dialect)
             2l tbl cols_csv pk 1 !mask)
      in
      let params =
        Array.of_list
          (List.rev (r_after.Sql_value.Row.values.(pk_idx) :: !dirty_vals))
      in
      Some { sql; params }

(** Synthesizes a dialect-native `UPSERT` (`ON CONFLICT DO UPDATE` for SQLite/Postgres, `ON DUPLICATE KEY UPDATE` for MySQL, `MERGE INTO` for Db2/ODBC).
    @param table_name Optional SQL table name override.
    @param dialect Target SQL dialect.
    @param pk Primary-key wire column name.
    @param schema Object record schema.
    @param v Record instance to upsert.
    @return [Ok query] or [Error e]. *)
let upsert_sql ?table_name ~dialect ~pk schema v =
  let* r = dehydrate_record_row ~dialect schema v in
  let* _ = find_pk_index ~pk r.Sql_value.Row.columns in
  let cols_csv = String.concat "," (Array.to_list r.Sql_value.Row.columns) in
  let tbl = resolve_table_name table_name schema in
  let+ sql =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_sql_build_dml
         (Sql_dialect.to_c_tag dialect)
         3l tbl cols_csv pk 1 (-1L))
  in
  { sql; params = r.Sql_value.Row.values }

(** Synthesizes a parameterized `<column> IN (<p1>, ..., <pN>)` SQL predicate and bind vector from a scalar array.
    @param allow_empty Emit safe `1 = 0` predicate when [items] is empty if [true] (default [true]); fail with {!Error.Sql_empty_array_in_clause} if [false].
    @param dialect Target SQL dialect.
    @param column Unquoted SQL column identifier.
    @param witness Element scalar witness.
    @param items Array of scalar filter values.
    @return [Ok query] or [Error Sql_empty_array_in_clause] / [Error e]. *)
let where_in_scalars_sql ?(allow_empty = true) ~dialect ~column witness items =
  let n = Array.length items in
  if Int.equal n 0 && not allow_empty then
    Error
      (Error.make ~column_or_field:column Error.Sql_empty_array_in_clause
         (Printf.sprintf "Empty array disallowed in strict SQL IN clause for '%s'"
            column))
  else
    let* params =
      Result_syntax.map_array (Sql_array.cell_of_scalar witness) items
    in
    let+ sql =
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_sql_build_dml
           (Sql_dialect.to_c_tag dialect)
           4l "" "" column n 0L)
    in
    { sql; params }

(** Converts a JSON array of objects directly into a literal multi-row `INSERT INTO <table_name> (...) VALUES ...;` SQL script for [dialect].
    @param dialect Target SQL dialect.
    @param table_name Target SQL table identifier.
    @param json_rows JSON array of row objects (or single JSON object).
    @return [Ok insert_sql_script] or [Error e]. *)
let json_to_insert_literal_sql ~dialect ~table_name json_rows =
  let* normalized =
    match json_rows with
    | Json_value.Array [] ->
        fail Error.Invalid_argument
          "Cannot generate SQL INSERT from empty JSON array"
    | Json_value.Object _ -> Ok (Json_value.Array [ json_rows ])
    | Json_value.Null | Json_value.Bool _ | Json_value.Number _
    | Json_value.String _ | Json_value.Array (_ :: _) ->
        Ok json_rows
  in
  let* rs = Sql_value.rowset_of_json_value normalized in
  let* q_tbl = Sql_dialect.quote_ident dialect table_name in
  let* q_cols =
    Result_syntax.map_list (Sql_dialect.quote_ident dialect)
      (Array.to_list rs.Sql_value.Rowset.columns)
  in
  let+ row_tuples =
    Result_syntax.map_list
      (fun row_cells ->
        let+ lits =
          Result_syntax.map_list
            (Sql_value.cell_to_sql_literal dialect)
            (Array.to_list row_cells)
        in
        "(" ^ String.concat ", " lits ^ ")")
      (Array.to_list rs.Sql_value.Rowset.rows)
  in
  Printf.sprintf "INSERT INTO %s (%s) VALUES %s;" q_tbl
    (String.concat ", " q_cols)
    (String.concat ", " row_tuples)
