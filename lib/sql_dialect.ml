(** Multi-dialect SQL target identifiers, phantom markers, identifier quoting, and bind parameter placeholders. *)

open Result_syntax

(** Phantom marker type for SQLite 3 dialect. *)
type sqlite

(** Phantom marker type for PostgreSQL dialect. *)
type postgres

(** Phantom marker type for MySQL / MariaDB dialect. *)
type mysql

(** Phantom marker type for IBM Db2 dialect. *)
type db2

(** Phantom marker type for ANSI / ODBC 3.52 dialect. *)
type odbc

(** Closed algebraic sum of all five supported SQL dialects. *)
type t =
  | Sqlite  (** SQLite 3 (["ident"], [?] placeholders, JSON array columns). *)
  | Postgres  (** PostgreSQL (["ident"], [$1..$N] placeholders, native ['{...}'] arrays). *)
  | Mysql  (** MySQL / MariaDB ([`ident`], [?] placeholders, [JSON] columns). *)
  | Db2  (** IBM Db2 (["ident"], [?] placeholders, [MERGE] / [DECFLOAT]). *)
  | Odbc  (** ANSI / ODBC 3.52 (["ident"], [?] placeholders). *)

(** Maps {!t} to its integer `ocaml_serde_sql_dialect_t` C enumerator tag.
    @param d SQL dialect.
    @return C integer tag ([0l..4l]). *)
let to_c_tag d =
  match d with
  | Sqlite -> Int32.of_int Raw_ffi.Ocaml_serde_sql_dialect.ocaml_serde_sql_sqlite
  | Postgres ->
      Int32.of_int Raw_ffi.Ocaml_serde_sql_dialect.ocaml_serde_sql_postgres
  | Mysql -> Int32.of_int Raw_ffi.Ocaml_serde_sql_dialect.ocaml_serde_sql_mysql
  | Db2 -> Int32.of_int Raw_ffi.Ocaml_serde_sql_dialect.ocaml_serde_sql_db2
  | Odbc -> Int32.of_int Raw_ffi.Ocaml_serde_sql_dialect.ocaml_serde_sql_odbc

(** Maps an integer `ocaml_serde_sql_dialect_t` C enumerator tag into {!t}.
    @param tag C integer tag.
    @return [Ok dialect] or [Error Invalid_argument]. *)
let of_c_tag tag =
  match tag with
  | 0l -> Ok Sqlite
  | 1l -> Ok Postgres
  | 2l -> Ok Mysql
  | 3l -> Ok Db2
  | 4l -> Ok Odbc
  | n ->
      fail Error.Invalid_argument
        (Printf.sprintf "Invalid SQL dialect C tag %ld" n)

(** Parses a case-insensitive dialect identifier (["sqlite"], ["postgres"]/["postgresql"], ["mysql"], ["db2"], ["odbc"]).
    @param s Dialect string.
    @return [Ok dialect] or [Error Invalid_argument]. *)
let of_string s =
  match String.lowercase_ascii (String.trim s) with
  | "sqlite" | "sqlite3" -> Ok Sqlite
  | "postgres" | "postgresql" | "pg" -> Ok Postgres
  | "mysql" | "mariadb" -> Ok Mysql
  | "db2" -> Ok Db2
  | "odbc" | "ansi" -> Ok Odbc
  | _ ->
      fail Error.Invalid_argument
        (Printf.sprintf "Unsupported SQL dialect '%s'" s)

(** Returns the canonical lowercase identifier of [d].
    @param d SQL dialect.
    @return Canonical dialect name string. *)
let to_string d =
  match d with
  | Sqlite -> "sqlite"
  | Postgres -> "postgres"
  | Mysql -> "mysql"
  | Db2 -> "db2"
  | Odbc -> "odbc"

(** Quotes a SQL table or column identifier safely for [d] (`"id"` with doubled quotes, or `` `id` `` on MySQL).
    @param d Target SQL dialect.
    @param ident Non-empty identifier string (rejects embedded NULs).
    @return [Ok quoted_ident] or [Error Invalid_argument]. *)
let quote_ident d ident =
  Error.lift_ffi ~detail:ident
    (Raw_ffi.ocaml_serde_sql_quote_ident (to_c_tag d) ident)

(** Formats a 1-based parameter placeholder token for [d] ([$1..$N] for {!Postgres}, [?] otherwise).
    @param d Target SQL dialect.
    @param index_1based 1-based bind parameter index ([>= 1]).
    @return [Ok placeholder_str] or [Error Invalid_argument]. *)
let placeholder d index_1based =
  if index_1based < 1 then
    fail Error.Invalid_argument "SQL parameter index must be >= 1"
  else
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_sql_placeholder (to_c_tag d)
         (Int32.of_int index_1based))

(** Tests equality of two {!t} dialects.
    @param a First dialect.
    @param b Second dialect.
    @return [true] when identical. *)
let equal a b = Int32.equal (to_c_tag a) (to_c_tag b)

(** Pretty-prints [d] onto [fmt].
    @param fmt Destination formatter.
    @param d SQL dialect.
    @return [()]. *)
let pp fmt d = Format.pp_print_string fmt (to_string d)
