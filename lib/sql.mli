(** Unified Axis 4 GADT [SQL <-> struct/class/record | array of struct/class/record | array of scalar | scalar] serde engine and `ocaml-orm` driver functor. *)

(** Re-exported 5-dialect SQL identifiers and quoting helpers. *)
module Dialect = Sql_dialect

(** Re-exported typed SQL cell, row, and rowset structures. *)
module Value = Sql_value

(** Re-exported PostgreSQL, JSON, and 1-column rowset scalar-array codecs. *)
module Array_codec = Sql_array

(** Re-exported 5-dialect [CREATE TABLE] DDL synthesizer and parser. *)
module Ddl = Sql_ddl

(** Re-exported parameterized [SELECT]/[INSERT]/[UPDATE]/[UPSERT]/[IN] DML builders. *)
module Dml = Sql_dml

(** Phantom cardinality marker denoting a single-row / single-cell SQL target. *)
type one

(** Phantom cardinality marker denoting a multi-row SQL target. *)
type many

(** Wire encoding convention for single-cell SQL scalar array columns. *)
type array_wire_encoding =
  | Postgres_array  (** PostgreSQL braced text array literal (['{a,b}']). *)
  | Json_array  (** RFC 8259 JSON array column text (['[a,b]']). *)

(** GADT describing bidirectional SQL hydration and dehydration across all 4 target shapes. *)
module Shape : sig
  (** Strongly-typed SQL projection & hydration witness producing ['a] with row cardinality ['card]. *)
  type ('a, 'card) t

  (** Shape 1a: Non-nullable single scalar cell ([SELECT COUNT(1)], [RETURNING id]).
      @param column Optional column name to extract (uses column [0] when omitted).
      @param witness Scalar witness for ['s].
      @return Single-row scalar shape [('s, one) t]. *)
  val scalar : ?column:string -> 's Scalar.t -> ('s, one) t

  (** Shape 1b: Nullable single scalar cell ([SELECT MAX(score)]).
      @param column Optional column name to extract (uses column [0] when omitted).
      @param witness Scalar witness for ['s].
      @return Single-row nullable scalar shape [('s option, one) t]. *)
  val scalar_opt : ?column:string -> 's Scalar.t -> ('s option, one) t

  (** Shape 2a: Multi-row 1-column scalar array ([SELECT id FROM users] <-> ['s array]).
      @param column Optional column name (defaults to column [0] on hydrate, ["value"] on dehydrate).
      @param witness Element scalar witness.
      @return Multi-row scalar array shape [('s array, many) t]. *)
  val scalar_column_array : ?column:string -> 's Scalar.t -> ('s array, many) t

  (** Shape 2b: Single-row SQL array column cell ([SELECT tags FROM posts WHERE id = 1] <-> ['s array]).
      @param encoding Wire format ({!Postgres_array} or {!Json_array}; defaults to {!Postgres_array}).
      @param column Optional column name (defaults to column [0] on hydrate, ["items"] on dehydrate).
      @param witness Element scalar witness.
      @return Single-row wire-array shape [('s array, one) t]. *)
  val scalar_wire_array :
    ?encoding:array_wire_encoding ->
    ?column:string ->
    's Scalar.t ->
    ('s array, one) t

  (** Shape 3a: Single-row OCaml record ([SELECT cols FROM users WHERE id = $1] <-> ['r]).
      @param schema Object record schema (supports joined [prefix__col] nested sub-records).
      @return Single-row record shape [('r, one) t]. *)
  val record : 'r Record.schema -> ('r, one) t

  (** Shape 3b: Single-row OCaml 5.5 OOP class instance ([SELECT cols FROM users WHERE id = $1] <-> ['c]).
      @param schema Class serde schema.
      @return Single-row class shape [('c, one) t]. *)
  val class_ : 'c Class_serde.schema -> ('c, one) t

  (** Shape 3c: Single-row reflected ISO C89 [struct] instance ([cdd_type_info] <-> ['s C_struct.inst]).
      @param schema Reflected C struct schema.
      @return Single-row C struct shape [('s C_struct.inst, one) t]. *)
  val c_struct : 's C_struct.schema -> ('s C_struct.inst, one) t

  (** Shape 4a: Multi-row array of OCaml records ([SELECT cols FROM users] <-> ['r array]).
      @param schema Object record schema.
      @return Multi-row record array shape [('r array, many) t]. *)
  val record_array : 'r Record.schema -> ('r array, many) t

  (** Shape 4b: Multi-row array of OCaml 5.5 OOP class instances ([SELECT cols FROM users] <-> ['c array]).
      @param schema Class serde schema.
      @return Multi-row class array shape [('c array, many) t]. *)
  val class_array : 'c Class_serde.schema -> ('c array, many) t

  (** Shape 4c: Multi-row array of reflected ISO C89 [struct] instances ([SELECT cols FROM users] <-> ['s C_struct.inst array]).
      @param schema Reflected C struct schema.
      @return Multi-row C struct array shape [('s C_struct.inst array, many) t]. *)
  val c_struct_array : 's C_struct.schema -> ('s C_struct.inst array, many) t

  (** Adapts any ['a array] shape into an ['a list] shape preserving cardinality ['card].
      @param base Underlying array shape.
      @return List-valued shape [('a list, 'card) t]. *)
  val as_list : ('a array, 'card) t -> ('a list, 'card) t

  (** Adapts any ['a array] shape into an OCaml 5.5 lazy ['a Seq.t] shape preserving cardinality ['card].
      @param base Underlying array shape.
      @return Sequence-valued shape [('a Seq.t, 'card) t]. *)
  val as_seq : ('a array, 'card) t -> ('a Seq.t, 'card) t
end

(** Hydrates a single {!Sql_value.cell} directly into scalar ['s].
    @param witness Scalar witness.
    @param c Source SQL cell.
    @return [Ok v] or [Error Sql_unexpected_null] / [Error Sql_type_mismatch]. *)
val hydrate_cell : 's Scalar.t -> Sql_value.cell -> ('s, Error.t) result

(** Hydrates a single {!Sql_value.row} into a [one]-cardinality target ['a].
    @param shape Single-row SQL target shape.
    @param r Source SQL row.
    @return [Ok target] or structured [Error e]. *)
val hydrate_row : ('a, one) Shape.t -> Sql_value.row -> ('a, Error.t) result

(** Hydrates a {!Sql_value.rowset} into ['a] (enforcing exact 1-row cardinality on [one] shapes with {!Error.Sql_expected_single_row}).
    @param shape SQL target shape ([one] or [many]).
    @param rs Source SQL rowset.
    @return [Ok target] or [Error Sql_expected_single_row] / [Error e]. *)
val hydrate : ('a, 'card) Shape.t -> Sql_value.rowset -> ('a, Error.t) result

(** Dehydrates ['a] into a tabular {!Sql_value.rowset} according to [shape].
    @param dialect Target SQL dialect (defaults to {!Sql_dialect.Postgres}).
    @param shape SQL target shape.
    @param v Value to dehydrate.
    @return [Ok rowset] or [Error e]. *)
val dehydrate :
  ?dialect:Sql_dialect.t ->
  ('a, 'card) Shape.t ->
  'a ->
  (Sql_value.rowset, Error.t) result

(** Dehydrates ['a] into a flat positional bind-parameter vector ([Sql_value.cell array]).
    @param dialect Target SQL dialect (defaults to {!Sql_dialect.Postgres}).
    @param shape SQL target shape.
    @param v Value to dehydrate.
    @return [Ok bind_params] or [Error e]. *)
val dehydrate_params :
  ?dialect:Sql_dialect.t ->
  ('a, 'card) Shape.t ->
  'a ->
  (Sql_value.cell array, Error.t) result

(** Formats ['a] as a dialect-safe SQL [VALUES (...)] literal tuple list ([(v1, v2), ...]).
    @param dialect Target SQL dialect.
    @param shape SQL target shape.
    @param v Value to format.
    @return [Ok sql_values_expr] or [Error e]. *)
val to_sql_values_literal :
  dialect:Sql_dialect.t ->
  ('a, 'card) Shape.t ->
  'a ->
  (string, Error.t) result

(** Minimal database driver execution interface for zero-circular-dependency integration with `../ocaml-orm` or custom drivers. *)
module type EXECUTOR = sig
  (** Effect / monadic I/O container (['a] for direct OCaml 5 effects, ['a Lwt.t], etc.). *)
  type 'a io

  (** Target SQL dialect of this database connection/pool. *)
  val dialect : Sql_dialect.t

  (** Monadic bind over {!io}.
      @param m Upstream computation.
      @param f Continuation.
      @return Chained computation. *)
  val bind : 'a io -> ('a -> 'b io) -> 'b io

  (** Lifts a pure value into {!io}.
      @param v Value to lift.
      @return Pure {!io} computation. *)
  val return : 'a -> 'a io

  (** Executes a parameterized read query returning a {!Sql_value.rowset}.
      @param sql Dialect SQL query string.
      @param params Positional bind parameters.
      @return Rowset result inside {!io}. *)
  val query :
    string -> Sql_value.cell array -> (Sql_value.rowset, Error.t) result io

  (** Executes a parameterized write statement returning affected row count.
      @param sql Dialect SQL DML/DDL statement.
      @param params Positional bind parameters.
      @return Affected row count result inside {!io}. *)
  val execute : string -> Sql_value.cell array -> (int, Error.t) result io
end

(** Typed query/mutation driver produced by {!Make_driver}. *)
module type DRIVER = sig
  (** Underlying executor I/O type. *)
  type 'a io

  (** Active SQL dialect. *)
  val dialect : Sql_dialect.t

  (** Executes a parameterized SQL query and hydrates its result set via [shape].
      @param params Optional positional bind parameters (defaults to [[||]]).
      @param shape Target hydration shape ([one] or [many]).
      @param sql SQL query text.
      @return Hydrated ['a] result inside {!io}. *)
  val query_shape :
    ?params:Sql_value.cell array ->
    ('a, 'card) Shape.t ->
    string ->
    ('a, Error.t) result io

  (** Synthesizes and executes a single-row [INSERT] for record [v].
      @param table_name Optional table name override.
      @param schema Object record schema.
      @param v Record to insert.
      @return Affected row count inside {!io}. *)
  val insert_record :
    ?table_name:string -> 'r Record.schema -> 'r -> (int, Error.t) result io

  (** Synthesizes and executes a batched multi-row [INSERT] for [items].
      @param table_name Optional table name override.
      @param schema Object record schema.
      @param items Non-empty record array to insert.
      @return Affected row count inside {!io}. *)
  val insert_records :
    ?table_name:string ->
    'r Record.schema ->
    'r array ->
    (int, Error.t) result io

  (** Synthesizes and executes a dialect-native [UPSERT] for record [v].
      @param table_name Optional table name override.
      @param pk Primary-key column name.
      @param schema Object record schema.
      @param v Record to upsert.
      @return Affected row count inside {!io}. *)
  val upsert_record :
    ?table_name:string ->
    pk:string ->
    'r Record.schema ->
    'r ->
    (int, Error.t) result io

  (** Selects all rows (or 1 row by [where_pk]) for [schema] and hydrates them into ['r array].
      @param table_name Optional table name override.
      @param pk_col Optional primary-key column name.
      @param where_pk Optional primary-key filter cell.
      @param schema Object record schema.
      @return Hydrated ['r array] inside {!io}. *)
  val select_records :
    ?table_name:string ->
    ?pk_col:string ->
    ?where_pk:Sql_value.cell ->
    'r Record.schema ->
    ('r array, Error.t) result io
end

(** Functor instantiating a typed {!DRIVER} over any {!EXECUTOR} (such as `../ocaml-orm`).
    @param Exec Underlying database executor.
    @return Typed serde SQL driver. *)
module Make_driver (Exec : EXECUTOR) : DRIVER with type 'a io = 'a Exec.io
