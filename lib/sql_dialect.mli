(** Multi-dialect SQL target identifiers, phantom markers, identifier quoting, and bind parameter placeholders. *)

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
val to_c_tag : t -> int32

(** Maps an integer `ocaml_serde_sql_dialect_t` C enumerator tag into {!t}.
    @param tag C integer tag.
    @return [Ok dialect] or [Error Invalid_argument]. *)
val of_c_tag : int32 -> (t, Error.t) result

(** Parses a case-insensitive dialect identifier (["sqlite"], ["postgres"]/["postgresql"], ["mysql"], ["db2"], ["odbc"]).
    @param s Dialect string.
    @return [Ok dialect] or [Error Invalid_argument]. *)
val of_string : string -> (t, Error.t) result

(** Returns the canonical lowercase identifier of [d].
    @param d SQL dialect.
    @return Canonical dialect name string. *)
val to_string : t -> string

(** Quotes a SQL table or column identifier safely for [d] (`"id"` with doubled quotes, or `` `id` `` on MySQL).
    @param d Target SQL dialect.
    @param ident Non-empty identifier string (rejects embedded NULs).
    @return [Ok quoted_ident] or [Error Invalid_argument]. *)
val quote_ident : t -> string -> (string, Error.t) result

(** Formats a 1-based parameter placeholder token for [d] ([$1..$N] for {!Postgres}, [?] otherwise).
    @param d Target SQL dialect.
    @param index_1based 1-based bind parameter index ([>= 1]).
    @return [Ok placeholder_str] or [Error Invalid_argument]. *)
val placeholder : t -> int -> (string, Error.t) result

(** Tests equality of two {!t} dialects.
    @param a First dialect.
    @param b Second dialect.
    @return [true] when identical. *)
val equal : t -> t -> bool

(** Pretty-prints [d] onto [fmt].
    @param fmt Destination formatter.
    @param d SQL dialect.
    @return [()]. *)
val pp : Format.formatter -> t -> unit
