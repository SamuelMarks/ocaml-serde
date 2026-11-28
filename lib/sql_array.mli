(** Bidirectional SQL `array of scalar` (`'s array`) codecs across PostgreSQL braced / [ARRAY[...]], JSON array columns, and 1-column multi-row result sets. *)

(** Converts a single {!Sql_value.cell} into a scalar value of type ['s].
    @param witness Target scalar witness.
    @param c Source SQL cell.
    @return [Ok v] or [Error Sql_unexpected_null] / [Error Sql_type_mismatch] / [Error Numeric_overflow]. *)
val scalar_of_cell : 's Scalar.t -> Sql_value.cell -> ('s, Error.t) result

(** Converts a scalar value [v] of type ['s] into its native {!Sql_value.cell} representation.
    @param witness Source scalar witness.
    @param v Scalar value to dehydrate.
    @return [Ok cell] or [Error e]. *)
val cell_of_scalar : 's Scalar.t -> 's -> (Sql_value.cell, Error.t) result

(** Encodes an ['s array] into a PostgreSQL braced array wire literal (['{a,"b,c"}']) or [ARRAY[...]] expression via `cdd-c`.
    @param as_array_ctor Emit SQL [ARRAY[...]] syntax instead of braced wire text when [true] (defaults to [false]).
    @param witness Element scalar witness.
    @param items Array of scalar values.
    @return [Ok pg_wire_str] or [Error e]. *)
val encode_pg_array :
  ?as_array_ctor:bool -> 's Scalar.t -> 's array -> (string, Error.t) result

(** Decodes a PostgreSQL braced array wire literal (['{...}']) or [ARRAY[...]] expression into ['s array] via `cdd-c`.
    @param witness Element scalar witness.
    @param pg_wire PostgreSQL array text literal.
    @return [Ok items] or [Error Sql_syntax] / [Error Sql_unexpected_null] / [Error e]. *)
val decode_pg_array : 's Scalar.t -> string -> ('s array, Error.t) result

(** Encodes an ['s option array] (supporting SQL [NULL] elements) into PostgreSQL array wire text or [ARRAY[...]].
    @param as_array_ctor Emit SQL [ARRAY[...]] syntax when [true] (defaults to [false]).
    @param witness Element scalar witness.
    @param items Array of optional scalar values.
    @return [Ok pg_wire_str] or [Error e]. *)
val encode_pg_opt_array :
  ?as_array_ctor:bool ->
  's Scalar.t ->
  's option array ->
  (string, Error.t) result

(** Decodes a PostgreSQL array literal containing optional [NULL] elements into ['s option array].
    @param witness Element scalar witness.
    @param pg_wire PostgreSQL array text literal.
    @return [Ok opt_items] or [Error Sql_syntax] / [Error e]. *)
val decode_pg_opt_array :
  's Scalar.t -> string -> ('s option array, Error.t) result

(** Encodes an ['s array] as a compact RFC 8259 JSON array column string (['[elem1,elem2]']) for SQLite, MySQL, Db2, and ODBC.
    @param witness Element scalar witness.
    @param items Array of scalar values.
    @return [Ok json_arr_str] or [Error e]. *)
val encode_json_array : 's Scalar.t -> 's array -> (string, Error.t) result

(** Decodes a JSON array column string (['[elem1, elem2]']) into ['s array].
    @param witness Element scalar witness.
    @param json_str JSON array literal string.
    @return [Ok items] or [Error Type_mismatch] / [Error Parse] / [Error e]. *)
val decode_json_array : 's Scalar.t -> string -> ('s array, Error.t) result

(** Hydrates [N] rows of a single-column SQL result set ([SELECT col FROM tbl]) into ['s array].
    @param column Optional column name to select when [rs] has multiple columns (uses column [0] when omitted).
    @param witness Element scalar witness.
    @param rs Source SQL rowset.
    @return [Ok items] or [Error Missing_field] / [Error Sql_unexpected_null] / [Error e]. *)
val hydrate_column_rows :
  ?column:string -> 's Scalar.t -> Sql_value.rowset -> ('s array, Error.t) result

(** Dehydrates an ['s array] into a single-column [N]-row {!Sql_value.rowset}.
    @param column Column header name (defaults to ["value"]).
    @param witness Element scalar witness.
    @param items Scalar array to dehydrate.
    @return [Ok rs] or [Error e]. *)
val dehydrate_column_rows :
  ?column:string -> 's Scalar.t -> 's array -> (Sql_value.rowset, Error.t) result
