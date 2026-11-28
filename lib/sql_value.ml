(** Strongly-typed SQL cell, single-row, and tabular rowset representations with C `ocaml_serde_sql_buf_t` and JSON DOM bridges. *)

open Result_syntax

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
module Row = struct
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
module Rowset = struct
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

(** Tests equality of two arrays given an element equality predicate.
    @param eq Element equality predicate.
    @param a First array.
    @param b Second array.
    @return [true] when lengths and all elements match. *)
let array_equal eq a b =
  Int.equal (Array.length a) (Array.length b)
  &&
  let rec loop i =
    if i >= Array.length a then true else eq a.(i) b.(i) && loop (i + 1)
  in
  loop 0

(** Tests structural equality of two {!cell} values.
    @param a First SQL cell.
    @param b Second SQL cell.
    @return [true] when identical. *)
let rec equal_cell a b =
  match (a, b) with
  | Null, Null -> true
  | Bool x, Bool y -> Bool.equal x y
  | Int32 x, Int32 y -> Int32.equal x y
  | Int64 x, Int64 y -> Int64.equal x y
  | Uint64 x, Uint64 y -> Int128.Uint64.equal x y
  | Int128 x, Int128 y -> Int128.equal x y
  | Float x, Float y -> Float.equal x y
  | Decimal x, Decimal y -> Decimal.equal x y
  | Text x, Text y -> String.equal x y
  | Blob x, Blob y -> Bytes.equal x y
  | Array xs, Array ys -> array_equal equal_cell xs ys
  | Json x, Json y -> Json_value.equal x y
  | ( Null | Bool _ | Int32 _ | Int64 _ | Uint64 _ | Int128 _ | Float _
    | Decimal _ | Text _ | Blob _ | Array _ | Json _ ),
    _ ->
      false

(** Pretty-prints a {!cell} value onto [fmt].
    @param fmt Destination formatter.
    @param c Cell value to format.
    @return [()]. *)
let rec pp_cell fmt c =
  match c with
  | Null -> Format.pp_print_string fmt "NULL"
  | Bool b -> Format.pp_print_bool fmt b
  | Int32 n -> Format.fprintf fmt "%ldl" n
  | Int64 n -> Format.fprintf fmt "%LdL" n
  | Uint64 u -> Int128.Uint64.pp fmt u
  | Int128 v -> Int128.pp fmt v
  | Float f -> Format.fprintf fmt "%g" f
  | Decimal d -> Decimal.pp fmt d
  | Text s -> Format.fprintf fmt "%S" s
  | Blob b -> Format.fprintf fmt "X'%s'" (Scalar.encode_hex b)
  | Array xs ->
      Format.pp_print_string fmt "[";
      Array.iteri
        (fun i el ->
          if i > 0 then Format.pp_print_string fmt ", " else ();
          pp_cell fmt el)
        xs;
      Format.pp_print_string fmt "]"
  | Json jv -> Json_value.pp fmt jv

(** Tests structural equality of two {!row} values.
    @param a First SQL row.
    @param b Second SQL row.
    @return [true] when columns and cell values match. *)
let equal_row a b =
  array_equal String.equal a.Row.columns b.Row.columns
  && array_equal equal_cell a.Row.values b.Row.values

(** Tests structural equality of two {!rowset} values.
    @param a First SQL rowset.
    @param b Second SQL rowset.
    @return [true] when column headers and all rows match. *)
let equal_rowset a b =
  array_equal String.equal a.Rowset.columns b.Rowset.columns
  && array_equal (array_equal equal_cell) a.Rowset.rows b.Rowset.rows

(** Looks up a cell in [r] matching any column name in [accepted_names] (exact match first, then ASCII case-insensitive).
    @param r SQL row to search.
    @param accepted_names Candidate column names in priority order.
    @return [Some cell] if found, else [None]. *)
let find_column r accepted_names =
  let ncols = Int.min (Array.length r.Row.columns) (Array.length r.Row.values) in
  let find_with eq name =
    let rec loop i =
      if i >= ncols then None
      else if eq r.Row.columns.(i) name then Some r.Row.values.(i)
      else loop (i + 1)
    in
    loop 0
  in
  let rec try_exact ns =
    match ns with
    | [] -> None
    | n :: rest -> (
        match find_with String.equal n with
        | Some v -> Some v
        | None -> try_exact rest)
  in
  match try_exact accepted_names with
  | Some v -> Some v
  | None ->
      let ci_eq a b =
        String.equal (String.lowercase_ascii a) (String.lowercase_ascii b)
      in
      let rec try_ci ns =
        match ns with
        | [] -> None
        | n :: rest -> (
            match find_with ci_eq n with
            | Some v -> Some v
            | None -> try_ci rest)
      in
      try_ci accepted_names

(** Extracts row [idx] from [rs] as a standalone {!row}.
    @param rs Source SQL rowset.
    @param idx Zero-based row index.
    @return [Ok row] or [Error Out_of_bounds]. *)
let row_at rs idx =
  if idx < 0 || idx >= Array.length rs.Rowset.rows then
    fail Error.Out_of_bounds
      (Printf.sprintf "Row index %d out of bounds (row_count = %d)" idx
         (Array.length rs.Rowset.rows))
  else Ok { Row.columns = rs.Rowset.columns; values = rs.Rowset.rows.(idx) }

(** Converts a {!cell} into a {!Json_value.t} AST node.
    @param c SQL cell value.
    @return [Ok jv] or [Error e]. *)
let rec cell_to_json_value c =
  match c with
  | Null -> Ok Json_value.Null
  | Bool b -> Ok (Json_value.Bool b)
  | Int32 n -> Ok (Json_value.int64 (Int64.of_int32 n))
  | Int64 n -> Ok (Json_value.int64 n)
  | Uint64 u -> Ok (Json_value.uint64 u)
  | Int128 v -> Ok (Json_value.int128 v)
  | Float f -> Json_value.float f
  | Decimal d -> Json_value.decimal d
  | Text s -> Ok (Json_value.String s)
  | Blob b -> Ok (Json_value.String (Scalar.encode_base64 b))
  | Array xs ->
      let+ items =
        Result_syntax.map_list cell_to_json_value (Array.to_list xs)
      in
      Json_value.Array items
  | Json jv -> Ok jv

(** Converts a {!Json_value.t} AST node into a {!cell}.
    @param jv JSON AST node.
    @return Equivalent {!cell}. *)
let rec cell_of_json_value jv =
  match jv with
  | Json_value.Null -> Null
  | Json_value.Bool b -> Bool b
  | Json_value.String s -> Text s
  | Json_value.Number num -> (
      match num with
      | Number.Int n -> Int64 (Int64.of_int n)
      | Number.Int64 n -> Int64 n
      | Number.Uint64 u -> Uint64 u
      | Number.Int128 v -> Int128 v
      | Number.Uint128 u -> Text (Int128.Uint128.to_string u)
      | Number.Float f -> Float f
      | Number.Decimal d -> Decimal d
      | Number.Raw_lexeme lex -> (
          match Decimal.of_string lex with
          | Ok d -> Decimal d
          | Error _ -> Text lex))
  | Json_value.Array xs ->
      Array (Array.of_list (List.map cell_of_json_value xs))
  | Json_value.Object _ -> Json jv

(** Writes a single {!cell} into `(row_idx, col_idx)` of C buffer [buf].
    @param buf Target C SQL buffer.
    @param row_idx Zero-based row index.
    @param col_idx Zero-based column index.
    @param c Cell value to store.
    @return [Ok ()] or [Error e]. *)
let write_cell_to_c_buf buf row_idx col_idx c =
  let ck_null =
    Int32.of_int Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_null
  in
  let ck_bool =
    Int32.of_int Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_bool
  in
  let ck_i32 =
    Int32.of_int Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_i32
  in
  let ck_i64 =
    Int32.of_int Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_i64
  in
  let ck_u64 =
    Int32.of_int Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_u64
  in
  let ck_f64 =
    Int32.of_int Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_f64
  in
  let ck_text =
    Int32.of_int Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_text
  in
  let ck_blob =
    Int32.of_int Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_blob
  in
  let ck_arr =
    Int32.of_int Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_scalar_array
  in
  let ck_json =
    Int32.of_int Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_json
  in
  match c with
  | Null ->
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_sql_buf_set_scalar buf row_idx col_idx ck_null 0L
           0.0)
  | Bool b ->
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_sql_buf_set_scalar buf row_idx col_idx ck_bool
           (if b then 1L else 0L)
           0.0)
  | Int32 n ->
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_sql_buf_set_scalar buf row_idx col_idx ck_i32
           (Int64.of_int32 n) 0.0)
  | Int64 n ->
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_sql_buf_set_scalar buf row_idx col_idx ck_i64 n 0.0)
  | Uint64 u ->
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_sql_buf_set_scalar buf row_idx col_idx ck_u64
           (Int128.Uint64.to_bits u) 0.0)
  | Int128 v ->
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_sql_buf_set_i128 buf row_idx col_idx
           (Int128.to_pod v))
  | Float f ->
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_sql_buf_set_scalar buf row_idx col_idx ck_f64 0L f)
  | Decimal d ->
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_sql_buf_set_decimal buf row_idx col_idx
           (Decimal.to_pod d))
  | Text s ->
      let b = Bytes.of_string s in
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_sql_buf_set_bytes buf row_idx col_idx ck_text b
           (Bytes.length b))
  | Blob b ->
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_sql_buf_set_bytes buf row_idx col_idx ck_blob b
           (Bytes.length b))
  | Array xs ->
      let* jv = cell_to_json_value (Array xs) in
      let* js = Json_value.to_string jv in
      let b = Bytes.of_string js in
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_sql_buf_set_bytes buf row_idx col_idx ck_arr b
           (Bytes.length b))
  | Json jv ->
      let* js = Json_value.to_string jv in
      let b = Bytes.of_string js in
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_sql_buf_set_bytes buf row_idx col_idx ck_json b
           (Bytes.length b))

(** Reads a single {!cell} at `(row_idx, col_idx)` from C buffer [buf].
    @param buf Source C SQL buffer.
    @param row_idx Zero-based row index.
    @param col_idx Zero-based column index.
    @return [Ok cell] or [Error e]. *)
let read_cell_from_c_buf buf row_idx col_idx =
  let* kind_i32, i64, f64, i128_pod, dec_pod, raw_bytes =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_sql_buf_get_cell buf row_idx col_idx)
  in
  let kind = Int32.to_int kind_i32 in
  if Int.equal kind Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_null then
    Ok Null
  else if Int.equal kind Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_bool
  then Ok (Bool (not (Int64.equal i64 0L)))
  else if Int.equal kind Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_i32
  then Ok (Int32 (Int64.to_int32 i64))
  else if Int.equal kind Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_i64
  then Ok (Int64 i64)
  else if Int.equal kind Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_u64
  then Ok (Uint64 (Int128.Uint64.of_bits i64))
  else if Int.equal kind Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_i128
  then Ok (Int128 (Int128.of_pod i128_pod))
  else if Int.equal kind Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_f64
  then Ok (Float f64)
  else if
    Int.equal kind Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_decimal
  then
    let+ dec = Decimal.of_pod dec_pod in
    Decimal dec
  else if Int.equal kind Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_text
  then Ok (Text (Bytes.to_string raw_bytes))
  else if Int.equal kind Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_blob
  then Ok (Blob raw_bytes)
  else if
    Int.equal kind
      Raw_ffi.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_scalar_array
  then
    let s = Bytes.to_string raw_bytes in
    match Result.bind (Json_value.of_string s) Json_value.as_list with
    | Ok items ->
        Ok (Array (Array.of_list (List.map cell_of_json_value items)))
    | Error _ -> Ok (Text s)
  else
    let s = Bytes.to_string raw_bytes in
    let+ jv = Json_value.of_string s in
    Json jv

(** Formats [c] as a dialect-safe SQL literal ([NULL], [TRUE]/[1], ['escaped''text'], hex blob, exact decimal) via C FFI.
    @param dialect Target SQL dialect.
    @param c SQL cell value to format.
    @return [Ok sql_literal] or [Error e]. *)
let rec cell_to_sql_literal dialect c =
  match c with
  | Array xs -> (
      match dialect with
      | Sql_dialect.Postgres ->
          let+ parts =
            Result_syntax.map_list (cell_to_sql_literal dialect)
              (Array.to_list xs)
          in
          "ARRAY[" ^ String.concat ", " parts ^ "]"
      | Sql_dialect.Sqlite | Sql_dialect.Mysql | Sql_dialect.Db2
      | Sql_dialect.Odbc ->
          let* jv = cell_to_json_value c in
          let* js = Json_value.to_string jv in
          cell_to_sql_literal dialect (Text js))
  | Null | Bool _ | Int32 _ | Int64 _ | Uint64 _ | Int128 _ | Float _
  | Decimal _ | Text _ | Blob _ | Json _ ->
      let* buf = Error.lift_ffi (Raw_ffi.ocaml_serde_sql_buf_new 1 1) in
      let res =
        let* () =
          Error.lift_ffi (Raw_ffi.ocaml_serde_sql_buf_set_col_name buf 0 "v")
        in
        let* () = write_cell_to_c_buf buf 0 0 c in
        Error.lift_ffi
          (Raw_ffi.ocaml_serde_sql_cell_to_literal
             (Sql_dialect.to_c_tag dialect)
             buf 0 0)
      in
      let _ = Raw_ffi.ocaml_serde_sql_buf_close buf in
      res

(** Parses a SQL literal expression ([NULL], [TRUE]/[FALSE], integer, decimal, ['...'] string, hex blob) into a {!cell} via C FFI.
    @param dialect Source SQL dialect.
    @param sql_lit SQL literal expression text.
    @return [Ok cell] or [Error Sql_syntax] / [Error Parse]. *)
let cell_of_sql_literal dialect sql_lit =
  let* buf = Error.lift_ffi (Raw_ffi.ocaml_serde_sql_buf_new 1 1) in
  let res =
    let* () =
      Error.lift_ffi (Raw_ffi.ocaml_serde_sql_buf_set_col_name buf 0 "v")
    in
    let* () =
      Error.lift_ffi ~detail:sql_lit
        (Raw_ffi.ocaml_serde_sql_cell_of_literal
           (Sql_dialect.to_c_tag dialect)
           sql_lit buf 0 0)
    in
    read_cell_from_c_buf buf 0 0
  in
  let _ = Raw_ffi.ocaml_serde_sql_buf_close buf in
  res

(** Marshals an OCaml {!rowset} into a newly allocated C `ocaml_serde_sql_buf_t` handle.
    @param rs Tabular SQL rowset (requires at least 1 column).
    @return [Ok c_buf] or [Error Invalid_argument] / [Error e]. *)
let rowset_to_c_buf rs =
  let n_cols = Array.length rs.Rowset.columns in
  let n_rows = Array.length rs.Rowset.rows in
  if n_cols < 1 then
    fail Error.Invalid_argument "SQL rowset must declare at least 1 column"
  else
    let* buf = Error.lift_ffi (Raw_ffi.ocaml_serde_sql_buf_new n_rows n_cols) in
    let populate () =
      let rec set_cols c =
        if c >= n_cols then Ok ()
        else
          let* () =
            Error.lift_ffi
              (Raw_ffi.ocaml_serde_sql_buf_set_col_name buf c
                 rs.Rowset.columns.(c))
          in
          set_cols (c + 1)
      in
      let* () = set_cols 0 in
      let rec set_rows r =
        if r >= n_rows then Ok ()
        else
          let rvals = rs.Rowset.rows.(r) in
          if not (Int.equal (Array.length rvals) n_cols) then
            fail Error.Invalid_argument
              (Printf.sprintf
                 "Row %d cell count (%d) does not match column count (%d)" r
                 (Array.length rvals) n_cols)
          else
            let rec set_cells c =
              if c >= n_cols then Ok ()
              else
                let* () = write_cell_to_c_buf buf r c rvals.(c) in
                set_cells (c + 1)
            in
            let* () = set_cells 0 in
            set_rows (r + 1)
      in
      set_rows 0
    in
    match populate () with
    | Ok () -> Ok buf
    | Error e ->
        let _ = Raw_ffi.ocaml_serde_sql_buf_close buf in
        Error e

(** Materializes an OCaml {!rowset} from a live C `ocaml_serde_sql_buf_t` handle.
    @param buf Live C SQL cell buffer handle.
    @return [Ok rs] or [Error e]. *)
let rowset_of_c_buf buf =
  let* n_rows, n_cols = Error.lift_ffi (Raw_ffi.ocaml_serde_sql_buf_dims buf) in
  let* columns =
    Result_syntax.mapi_array
      (fun c () ->
        Error.lift_ffi (Raw_ffi.ocaml_serde_sql_buf_get_col_name buf c))
      (Array.make n_cols ())
  in
  let+ rows =
    Result_syntax.mapi_array
      (fun r () ->
        Result_syntax.mapi_array
          (fun c () -> read_cell_from_c_buf buf r c)
          (Array.make n_cols ()))
      (Array.make n_rows ())
  in
  { Rowset.columns; rows }

(** Converts [rs] into an owned JSON array of JSON objects {!Dom.t} via C `ocaml_serde_sql_buf_to_dom`.
    @param rs Source SQL rowset.
    @return [Ok arr_dom] or [Error e]. *)
let rowset_to_dom rs =
  let* buf = rowset_to_c_buf rs in
  let res = Error.lift_ffi (Raw_ffi.ocaml_serde_sql_buf_to_dom buf) in
  let _ = Raw_ffi.ocaml_serde_sql_buf_close buf in
  let+ raw_node = res in
  Dom.Internal.wrap_owned_rw raw_node

(** Populates a {!rowset} from a JSON array of objects {!Dom.t} via C `ocaml_serde_sql_buf_from_dom`.
    @param columns Optional explicit column order (inferred from object keys when omitted).
    @param dom JSON array of objects DOM node.
    @return [Ok rs] or [Error e]. *)
let rowset_of_dom ?columns dom =
  let cols_csv =
    match columns with None -> "" | Some cs -> String.concat "," cs
  in
  let* buf =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_sql_buf_from_dom (Dom.Internal.raw_node dom) cols_csv)
  in
  let res = rowset_of_c_buf buf in
  let _ = Raw_ffi.ocaml_serde_sql_buf_close buf in
  res

(** Converts [rs] into a pure {!Json_value.t} array of objects.
    @param rs Source SQL rowset.
    @return [Ok json_arr] or [Error e]. *)
let rowset_to_json_value rs =
  let* dom = rowset_to_dom rs in
  let res = Dom.to_json_value dom in
  let _ = Dom.close dom in
  res

(** Populates a {!rowset} from a pure {!Json_value.t} array of objects.
    @param columns Optional explicit column order.
    @param jv JSON array of objects.
    @return [Ok rs] or [Error e]. *)
let rowset_of_json_value ?columns jv =
  let* dom = Dom.of_json_value jv in
  let res = rowset_of_dom ?columns dom in
  let _ = Dom.close dom in
  res
