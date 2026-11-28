(** Strongly-typed SQL cell, single-row, and tabular rowset representations with C `ocaml_serde_sql_buf_t` and JSON DOM bridges. *)

(** Closed algebraic SQL cell value covering scalars, 128-bit ints, 38-digit decimals, binary blobs, arrays, and JSONB. *)
type cell =
  | Null  (** SQL [NULL] value. *)
  | Bool of bool  (** Boolean cell. *)
  | Int32 of int32  (** Signed 32-bit integer cell. *)
  | Int64 of int64  (** Signed 64-bit integer cell. *)
  | Uint64 of Int128.Uint64.t  (** Unsigned 64-bit integer cell. *)
  | Int128 of Int128.t  (** Signed 128-bit integer cell. *)
  | Float of float  (** Finite IEEE-754 double-precision float cell. *)
  | Decimal of Decimal.t  (** Exact 38-digit fixed-point decimal cell. *)
  | Text of string  (** UTF-8 text cell. *)
  | Blob of bytes  (** Raw binary [BLOB] / [BYTEA] cell. *)
  | Array of cell array  (** Homogeneous or nested array of SQL cells. *)
  | Json of Json_value.t  (** Structured JSON / JSONB document cell. *)

(** Disambiguated namespace for single-row record fields (`columns`, `values`). *)
module Row : sig
  (** Named single-row SQL tuple (`columns` and `values` share equal length). *)
  type t = {
    columns : string array;  (** Column identifiers in projection order. *)
    values : cell array;  (** Cell values aligned 1-to-1 with [columns]. *)
  }
end

(** Named single-row SQL tuple (`columns` and `values` share equal length). *)
type row = Row.t = {
  columns : string array;  (** Column identifiers in projection order. *)
  values : cell array;  (** Cell values aligned 1-to-1 with [columns]. *)
}

(** Disambiguated namespace for multi-row result-set fields (`columns`, `rows`). *)
module Rowset : sig
  (** Named multi-row SQL result set (`rows` each have length `Array.length columns`). *)
  type t = {
    columns : string array;  (** Column identifiers in projection order. *)
    rows : cell array array;  (** Ordered array of row cell vectors. *)
  }
end

(** Named multi-row SQL result set (`rows` each have length `Array.length columns`). *)
type rowset = Rowset.t = {
  columns : string array;  (** Column identifiers in projection order. *)
  rows : cell array array;  (** Ordered array of row cell vectors. *)
}

(** Tests structural equality of two {!cell} values.
    @param a First SQL cell.
    @param b Second SQL cell.
    @return [true] when identical. *)
val equal_cell : cell -> cell -> bool

(** Pretty-prints a {!cell} value onto [fmt].
    @param fmt Destination formatter.
    @param c Cell value to format.
    @return [()]. *)
val pp_cell : Format.formatter -> cell -> unit

(** Tests structural equality of two {!row} values.
    @param a First SQL row.
    @param b Second SQL row.
    @return [true] when columns and cell values match. *)
val equal_row : row -> row -> bool

(** Tests structural equality of two {!rowset} values.
    @param a First SQL rowset.
    @param b Second SQL rowset.
    @return [true] when column headers and all rows match. *)
val equal_rowset : rowset -> rowset -> bool

(** Looks up a cell in [r] matching any column name in [accepted_names] (exact match first, then ASCII case-insensitive).
    @param r SQL row to search.
    @param accepted_names Candidate column names in priority order.
    @return [Some cell] if found, else [None]. *)
val find_column : row -> string list -> cell option

(** Extracts row [idx] from [rs] as a standalone {!row}.
    @param rs Source SQL rowset.
    @param idx Zero-based row index.
    @return [Ok row] or [Error Out_of_bounds]. *)
val row_at : rowset -> int -> (row, Error.t) result

(** Formats [c] as a dialect-safe SQL literal ([NULL], [TRUE]/[1], ['escaped''text'], hex blob, exact decimal) via C FFI.
    @param dialect Target SQL dialect.
    @param c SQL cell value to format.
    @return [Ok sql_literal] or [Error e]. *)
val cell_to_sql_literal : Sql_dialect.t -> cell -> (string, Error.t) result

(** Parses a SQL literal expression ([NULL], [TRUE]/[FALSE], integer, decimal, ['...'] string, hex blob) into a {!cell} via C FFI.
    @param dialect Source SQL dialect.
    @param sql_lit SQL literal expression text.
    @return [Ok cell] or [Error Sql_syntax] / [Error Parse]. *)
val cell_of_sql_literal : Sql_dialect.t -> string -> (cell, Error.t) result

(** Converts a {!cell} into a {!Json_value.t} AST node.
    @param c SQL cell value.
    @return [Ok jv] or [Error e]. *)
val cell_to_json_value : cell -> (Json_value.t, Error.t) result

(** Converts a {!Json_value.t} AST node into a {!cell}.
    @param jv JSON AST node.
    @return Equivalent {!cell}. *)
val cell_of_json_value : Json_value.t -> cell

(** Marshals an OCaml {!rowset} into a newly allocated C `ocaml_serde_sql_buf_t` handle.
    @param rs Tabular SQL rowset (requires at least 1 column).
    @return [Ok c_buf] or [Error Invalid_argument] / [Error e]. *)
val rowset_to_c_buf : rowset -> (Raw_ffi.ocaml_serde_sql_buf, Error.t) result

(** Materializes an OCaml {!rowset} from a live C `ocaml_serde_sql_buf_t` handle.
    @param buf Live C SQL cell buffer handle.
    @return [Ok rs] or [Error e]. *)
val rowset_of_c_buf : Raw_ffi.ocaml_serde_sql_buf -> (rowset, Error.t) result

(** Converts [rs] into an owned JSON array of JSON objects {!Dom.t} via C `ocaml_serde_sql_buf_to_dom`.
    @param rs Source SQL rowset.
    @return [Ok arr_dom] or [Error e]. *)
val rowset_to_dom : rowset -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Populates a {!rowset} from a JSON array of objects {!Dom.t} via C `ocaml_serde_sql_buf_from_dom`.
    @param columns Optional explicit column order (inferred from object keys when omitted).
    @param dom JSON array of objects DOM node.
    @return [Ok rs] or [Error e]. *)
val rowset_of_dom :
  ?columns:string list -> ('own, 'perm) Dom.t -> (rowset, Error.t) result

(** Converts [rs] into a pure {!Json_value.t} array of objects.
    @param rs Source SQL rowset.
    @return [Ok json_arr] or [Error e]. *)
val rowset_to_json_value : rowset -> (Json_value.t, Error.t) result

(** Populates a {!rowset} from a pure {!Json_value.t} array of objects.
    @param columns Optional explicit column order.
    @param jv JSON array of objects.
    @return [Ok rs] or [Error e]. *)
val rowset_of_json_value :
  ?columns:string list -> Json_value.t -> (rowset, Error.t) result
