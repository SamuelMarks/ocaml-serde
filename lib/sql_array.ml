(** Bidirectional SQL `array of scalar` (`'s array`) codecs across PostgreSQL braced / [ARRAY[...]], JSON array columns, and 1-column multi-row result sets. *)

open Result_syntax

(** Narrows a signed [int64] to OCaml [int] with range validation.
    @param i64 Signed 64-bit integer.
    @return [Ok n] or [Error Numeric_overflow]. *)
let int_of_i64 i64 =
  if
    Int64.compare i64 (Int64.of_int Int.min_int) < 0
    || Int64.compare i64 (Int64.of_int Int.max_int) > 0
  then fail Error.Numeric_overflow "SQL integer out of OCaml int range"
  else Ok (Int64.to_int i64)

(** Narrows a signed [int64] to [int32] with range validation.
    @param i64 Signed 64-bit integer.
    @return [Ok i32] or [Error Numeric_overflow]. *)
let int32_of_i64 i64 =
  if
    Int64.compare i64 (Int64.of_int32 Int32.min_int) < 0
    || Int64.compare i64 (Int64.of_int32 Int32.max_int) > 0
  then fail Error.Numeric_overflow "SQL integer out of 32-bit signed range"
  else Ok (Int64.to_int32 i64)

(** Reports a SQL cell type mismatch for [witness].
    @param witness Expected scalar witness.
    @return [Error Sql_type_mismatch]. *)
let mismatch witness =
  fail Error.Sql_type_mismatch
    (Printf.sprintf "SQL cell incompatible with scalar type '%s'"
       (Scalar.type_name witness))

(** Reports an unexpected SQL [NULL] cell for non-nullable [witness].
    @param witness Expected non-nullable scalar witness.
    @return [Error Sql_unexpected_null]. *)
let unexpected_null witness =
  fail Error.Sql_unexpected_null
    (Printf.sprintf "Unexpected SQL NULL for non-nullable %s"
       (Scalar.type_name witness))

(** Converts a single {!Sql_value.cell} into a scalar value of type ['s].
    @param witness Target scalar witness.
    @param c Source SQL cell.
    @return [Ok v] or [Error Sql_unexpected_null] / [Error Sql_type_mismatch] / [Error Numeric_overflow]. *)
let rec scalar_of_cell : type s. s Scalar.t -> Sql_value.cell -> (s, Error.t) result
    =
 fun witness c ->
  match witness with
  | Scalar.Bool -> (
      match c with
      | Sql_value.Null -> unexpected_null witness
      | Sql_value.Bool b -> Ok b
      | Sql_value.Int32 n -> Ok (not (Int32.equal n 0l))
      | Sql_value.Int64 n -> Ok (not (Int64.equal n 0L))
      | Sql_value.Text s -> Scalar.of_wire_string Scalar.Bool s
      | Sql_value.Uint64 _ | Sql_value.Int128 _ | Sql_value.Float _
      | Sql_value.Decimal _ | Sql_value.Blob _ | Sql_value.Array _
      | Sql_value.Json _ ->
          mismatch witness)
  | Scalar.Int -> (
      match c with
      | Sql_value.Null -> unexpected_null witness
      | Sql_value.Int32 n -> Ok (Int32.to_int n)
      | Sql_value.Int64 n -> int_of_i64 n
      | Sql_value.Text s -> Scalar.of_wire_string Scalar.Int s
      | Sql_value.Bool _ | Sql_value.Uint64 _ | Sql_value.Int128 _
      | Sql_value.Float _ | Sql_value.Decimal _ | Sql_value.Blob _
      | Sql_value.Array _ | Sql_value.Json _ ->
          mismatch witness)
  | Scalar.Int32 -> (
      match c with
      | Sql_value.Null -> unexpected_null witness
      | Sql_value.Int32 n -> Ok n
      | Sql_value.Int64 n -> int32_of_i64 n
      | Sql_value.Text s -> Scalar.of_wire_string Scalar.Int32 s
      | Sql_value.Bool _ | Sql_value.Uint64 _ | Sql_value.Int128 _
      | Sql_value.Float _ | Sql_value.Decimal _ | Sql_value.Blob _
      | Sql_value.Array _ | Sql_value.Json _ ->
          mismatch witness)
  | Scalar.Int64 -> (
      match c with
      | Sql_value.Null -> unexpected_null witness
      | Sql_value.Int32 n -> Ok (Int64.of_int32 n)
      | Sql_value.Int64 n -> Ok n
      | Sql_value.Text s -> Scalar.of_wire_string Scalar.Int64 s
      | Sql_value.Bool _ | Sql_value.Uint64 _ | Sql_value.Int128 _
      | Sql_value.Float _ | Sql_value.Decimal _ | Sql_value.Blob _
      | Sql_value.Array _ | Sql_value.Json _ ->
          mismatch witness)
  | Scalar.Uint64 -> (
      match c with
      | Sql_value.Null -> unexpected_null witness
      | Sql_value.Uint64 u -> Ok u
      | Sql_value.Int64 n -> Int128.Uint64.of_int64 n
      | Sql_value.Int32 n -> Int128.Uint64.of_int64 (Int64.of_int32 n)
      | Sql_value.Text s -> Scalar.of_wire_string Scalar.Uint64 s
      | Sql_value.Bool _ | Sql_value.Int128 _ | Sql_value.Float _
      | Sql_value.Decimal _ | Sql_value.Blob _ | Sql_value.Array _
      | Sql_value.Json _ ->
          mismatch witness)
  | Scalar.Int128 -> (
      match c with
      | Sql_value.Null -> unexpected_null witness
      | Sql_value.Int128 v -> Ok v
      | Sql_value.Int64 n -> Ok (Int128.of_int64 n)
      | Sql_value.Int32 n -> Ok (Int128.of_int64 (Int64.of_int32 n))
      | Sql_value.Text s -> Scalar.of_wire_string Scalar.Int128 s
      | Sql_value.Bool _ | Sql_value.Uint64 _ | Sql_value.Float _
      | Sql_value.Decimal _ | Sql_value.Blob _ | Sql_value.Array _
      | Sql_value.Json _ ->
          mismatch witness)
  | Scalar.Uint128 -> (
      match c with
      | Sql_value.Null -> unexpected_null witness
      | Sql_value.Uint64 u -> Ok (Int128.Uint128.of_uint64 u)
      | Sql_value.Int64 n ->
          let+ u = Int128.Uint64.of_int64 n in
          Int128.Uint128.of_uint64 u
      | Sql_value.Text s -> Scalar.of_wire_string Scalar.Uint128 s
      | Sql_value.Bool _ | Sql_value.Int32 _ | Sql_value.Int128 _
      | Sql_value.Float _ | Sql_value.Decimal _ | Sql_value.Blob _
      | Sql_value.Array _ | Sql_value.Json _ ->
          mismatch witness)
  | Scalar.Float -> (
      match c with
      | Sql_value.Null -> unexpected_null witness
      | Sql_value.Float f ->
          if Float.is_finite f then Ok f
          else fail Error.Numeric_overflow "Non-finite SQL float cell"
      | Sql_value.Int32 n -> Ok (Int32.to_float n)
      | Sql_value.Int64 n -> Ok (Int64.to_float n)
      | Sql_value.Decimal d -> Ok (Decimal.to_float d)
      | Sql_value.Text s -> Scalar.of_wire_string Scalar.Float s
      | Sql_value.Bool _ | Sql_value.Uint64 _ | Sql_value.Int128 _
      | Sql_value.Blob _ | Sql_value.Array _ | Sql_value.Json _ ->
          mismatch witness)
  | Scalar.Decimal -> (
      match c with
      | Sql_value.Null -> unexpected_null witness
      | Sql_value.Decimal d -> Ok d
      | Sql_value.Int32 n -> Ok (Decimal.of_int64 (Int64.of_int32 n))
      | Sql_value.Int64 n -> Ok (Decimal.of_int64 n)
      | Sql_value.Float f -> Decimal.of_float f
      | Sql_value.Text s -> Decimal.of_string s
      | Sql_value.Bool _ | Sql_value.Uint64 _ | Sql_value.Int128 _
      | Sql_value.Blob _ | Sql_value.Array _ | Sql_value.Json _ ->
          mismatch witness)
  | Scalar.String -> (
      match c with
      | Sql_value.Null -> unexpected_null witness
      | Sql_value.Text s -> Ok s
      | Sql_value.Bool _ | Sql_value.Int32 _ | Sql_value.Int64 _
      | Sql_value.Uint64 _ | Sql_value.Int128 _ | Sql_value.Float _
      | Sql_value.Decimal _ | Sql_value.Blob _ | Sql_value.Array _
      | Sql_value.Json _ ->
          mismatch witness)
  | Scalar.Bytes_base64 -> (
      match c with
      | Sql_value.Null -> unexpected_null witness
      | Sql_value.Blob b -> Ok b
      | Sql_value.Text s -> Scalar.decode_base64 s
      | Sql_value.Bool _ | Sql_value.Int32 _ | Sql_value.Int64 _
      | Sql_value.Uint64 _ | Sql_value.Int128 _ | Sql_value.Float _
      | Sql_value.Decimal _ | Sql_value.Array _ | Sql_value.Json _ ->
          mismatch witness)
  | Scalar.Bytes_hex -> (
      match c with
      | Sql_value.Null -> unexpected_null witness
      | Sql_value.Blob b -> Ok b
      | Sql_value.Text s -> Scalar.decode_hex s
      | Sql_value.Bool _ | Sql_value.Int32 _ | Sql_value.Int64 _
      | Sql_value.Uint64 _ | Sql_value.Int128 _ | Sql_value.Float _
      | Sql_value.Decimal _ | Sql_value.Array _ | Sql_value.Json _ ->
          mismatch witness)
  | Scalar.Enum ec -> (
      match c with
      | Sql_value.Null -> unexpected_null witness
      | Sql_value.Text s -> Enum.of_string ec s
      | Sql_value.Int32 n -> Enum.of_int ec (Int32.to_int n)
      | Sql_value.Int64 n ->
          let* i = int_of_i64 n in
          Enum.of_int ec i
      | Sql_value.Bool _ | Sql_value.Uint64 _ | Sql_value.Int128 _
      | Sql_value.Float _ | Sql_value.Decimal _ | Sql_value.Blob _
      | Sql_value.Array _ | Sql_value.Json _ ->
          mismatch witness)
  | Scalar.Custom { base; decode; _ } ->
      let* b = scalar_of_cell base c in
      decode b

(** Converts a scalar value [v] of type ['s] into its native {!Sql_value.cell} representation.
    @param witness Source scalar witness.
    @param v Scalar value to dehydrate.
    @return [Ok cell] or [Error e]. *)
let rec cell_of_scalar : type s. s Scalar.t -> s -> (Sql_value.cell, Error.t) result
    =
 fun witness v ->
  match witness with
  | Scalar.Bool -> Ok (Sql_value.Bool v)
  | Scalar.Int -> Ok (Sql_value.Int64 (Int64.of_int v))
  | Scalar.Int32 -> Ok (Sql_value.Int32 v)
  | Scalar.Int64 -> Ok (Sql_value.Int64 v)
  | Scalar.Uint64 -> Ok (Sql_value.Uint64 v)
  | Scalar.Int128 -> Ok (Sql_value.Int128 v)
  | Scalar.Uint128 -> Ok (Sql_value.Text (Int128.Uint128.to_string v))
  | Scalar.Float ->
      if Float.is_finite v then Ok (Sql_value.Float v)
      else fail Error.Numeric_overflow "Cannot dehydrate non-finite float to SQL"
  | Scalar.Decimal ->
      if v.Decimal.is_nan then
        fail Error.Numeric_overflow "Cannot dehydrate NaN decimal to SQL"
      else Ok (Sql_value.Decimal v)
  | Scalar.String -> Ok (Sql_value.Text v)
  | Scalar.Bytes_base64 -> Ok (Sql_value.Blob v)
  | Scalar.Bytes_hex -> Ok (Sql_value.Blob v)
  | Scalar.Enum ec ->
      let+ w = Enum.to_string ec v in
      Sql_value.Text w
  | Scalar.Custom { base; encode; _ } ->
      let* b = encode v in
      cell_of_scalar base b

(** Encodes an ['s option array] (supporting SQL [NULL] elements) into PostgreSQL array wire text or [ARRAY[...]].
    @param as_array_ctor Emit SQL [ARRAY[...]] syntax when [true] (defaults to [false]).
    @param witness Element scalar witness.
    @param items Array of optional scalar values.
    @return [Ok pg_wire_str] or [Error e]. *)
let encode_pg_opt_array ?(as_array_ctor = false) witness items =
  let* arr_dom = Dom.empty_array () in
  let* arr = Dom.Arr.of_dom arr_dom in
  let build_res =
    Result_syntax.iter_array
      (fun opt_v ->
        let* elem_node =
          match opt_v with
          | None -> Dom.null ()
          | Some v -> Scalar.to_dom witness v
        in
        let r = Dom.Arr.append arr elem_node in
        let _ = Dom.close elem_node in
        r)
      items
  in
  let _ = Dom.Arr.close arr in
  let* () =
    match build_res with
    | Ok () -> Ok ()
    | Error e ->
        let _ = Dom.close arr_dom in
        Error e
  in
  let encode_res =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_sql_pg_array_encode
         (Dom.Internal.raw_node arr_dom)
         (if as_array_ctor then 1l else 0l))
  in
  let _ = Dom.close arr_dom in
  encode_res

(** Encodes an ['s array] into a PostgreSQL braced array wire literal (['{a,"b,c"}']) or [ARRAY[...]] expression via `cdd-c`.
    @param as_array_ctor Emit SQL [ARRAY[...]] syntax instead of braced wire text when [true] (defaults to [false]).
    @param witness Element scalar witness.
    @param items Array of scalar values.
    @return [Ok pg_wire_str] or [Error e]. *)
let encode_pg_array ?(as_array_ctor = false) witness items =
  encode_pg_opt_array ~as_array_ctor witness (Array.map (fun x -> Some x) items)

(** Decodes a PostgreSQL array literal containing optional [NULL] elements into ['s option array].
    @param witness Element scalar witness.
    @param pg_wire PostgreSQL array text literal.
    @return [Ok opt_items] or [Error Sql_syntax] / [Error e]. *)
let decode_pg_opt_array witness pg_wire =
  let* raw_arr =
    Error.lift_ffi ~detail:pg_wire
      (Raw_ffi.ocaml_serde_sql_pg_array_decode pg_wire 1l)
  in
  let arr_dom = Dom.Internal.wrap_owned_rw raw_arr in
  let decode_all () =
    let* arr = Dom.Arr.of_dom arr_dom in
    let* children = Dom.Arr.to_array arr in
    let _ = Dom.Arr.close arr in
    Result_syntax.map_array
      (fun child ->
        match Dom.get_string child with
        | Ok s ->
            let+ v = Scalar.of_wire_string witness s in
            Some v
        | Error _ -> Ok None)
      children
  in
  let res = decode_all () in
  let _ = Dom.close arr_dom in
  res

(** Decodes a PostgreSQL braced array wire literal (['{...}']) or [ARRAY[...]] expression into ['s array] via `cdd-c`.
    @param witness Element scalar witness.
    @param pg_wire PostgreSQL array text literal.
    @return [Ok items] or [Error Sql_syntax] / [Error Sql_unexpected_null] / [Error e]. *)
let decode_pg_array witness pg_wire =
  let* opts = decode_pg_opt_array witness pg_wire in
  Result_syntax.map_array
    (fun opt_v ->
      match opt_v with
      | Some v -> Ok v
      | None ->
          fail Error.Sql_unexpected_null
            "Unexpected NULL element inside non-nullable SQL scalar array")
    opts

(** Encodes an ['s array] as a compact RFC 8259 JSON array column string (['[elem1,elem2]']) for SQLite, MySQL, Db2, and ODBC.
    @param witness Element scalar witness.
    @param items Array of scalar values.
    @return [Ok json_arr_str] or [Error e]. *)
let encode_json_array witness items =
  let* jvs =
    Result_syntax.map_list (Scalar.to_json_value witness) (Array.to_list items)
  in
  Json_value.to_string (Json_value.Array jvs)

(** Decodes a JSON array column string (['[elem1, elem2]']) into ['s array].
    @param witness Element scalar witness.
    @param json_str JSON array literal string.
    @return [Ok items] or [Error Type_mismatch] / [Error Parse] / [Error e]. *)
let decode_json_array witness json_str =
  let* jv = Json_value.of_string json_str in
  let* xs = Json_value.as_list jv in
  Result_syntax.map_array (Scalar.of_json_value witness) (Array.of_list xs)

(** Hydrates [N] rows of a single-column SQL result set ([SELECT col FROM tbl]) into ['s array].
    @param column Optional column name to select when [rs] has multiple columns (uses column [0] when omitted).
    @param witness Element scalar witness.
    @param rs Source SQL rowset.
    @return [Ok items] or [Error Missing_field] / [Error Sql_unexpected_null] / [Error e]. *)
let hydrate_column_rows ?column witness rs =
  let n_cols = Array.length rs.Sql_value.Rowset.columns in
  if n_cols < 1 then
    if Int.equal (Array.length rs.Sql_value.Rowset.rows) 0 then Ok [||]
    else fail Error.Missing_field "SQL rowset has zero columns"
  else
    let* col_idx =
      match column with
      | None -> Ok 0
      | Some target ->
          let rec find_col i =
            if i >= n_cols then None
            else if
              String.equal
                (String.lowercase_ascii rs.Sql_value.Rowset.columns.(i))
                (String.lowercase_ascii target)
            then Some i
            else find_col (i + 1)
          in
          (match find_col 0 with
          | Some idx -> Ok idx
          | None ->
              Error
                (Error.make ~column_or_field:target Error.Missing_field
                   (Printf.sprintf "Column '%s' not found in SQL rowset" target)))
    in
    Result_syntax.map_array
      (fun row_cells ->
        if col_idx >= Array.length row_cells then
          fail Error.Out_of_bounds "Row has fewer cells than column index"
        else scalar_of_cell witness row_cells.(col_idx))
      rs.Sql_value.Rowset.rows

(** Dehydrates an ['s array] into a single-column [N]-row {!Sql_value.rowset}.
    @param column Column header name (defaults to ["value"]).
    @param witness Element scalar witness.
    @param items Scalar array to dehydrate.
    @return [Ok rs] or [Error e]. *)
let dehydrate_column_rows ?(column = "value") witness items =
  let+ rows =
    Result_syntax.map_array
      (fun v ->
        let+ c = cell_of_scalar witness v in
        [| c |])
      items
  in
  { Sql_value.Rowset.columns = [| column |]; rows }
