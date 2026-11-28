(** Unified Axis 4 GADT [SQL <-> struct/class/record | array of struct/class/record | array of scalar | scalar] serde engine and `ocaml-orm` driver functor. *)

open Result_syntax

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
type one = unit

(** Phantom cardinality marker denoting a multi-row SQL target. *)
type many = bool

(** Wire encoding convention for single-cell SQL scalar array columns. *)
type array_wire_encoding =
  | Postgres_array  (** PostgreSQL braced text array literal (['{a,b}']). *)
  | Json_array  (** RFC 8259 JSON array column text (['[a,b]']). *)

(** GADT describing bidirectional SQL hydration and dehydration across all 4 target shapes. *)
module Shape = struct
  (** Strongly-typed SQL projection & hydration witness producing ['a] with row cardinality ['card]. *)
  type (_, _) t =
    | Sh_scalar : {
        col : string option;  (** Optional column name. *)
        witness : 's Scalar.t;  (** Scalar witness. *)
      } -> ('s, one) t  (** Non-nullable single scalar shape. *)
    | Sh_scalar_opt : {
        col : string option;  (** Optional column name. *)
        witness : 's Scalar.t;  (** Inner scalar witness. *)
      } -> ('s option, one) t  (** Nullable single scalar shape. *)
    | Sh_scalar_col_array : {
        col : string option;  (** Optional column name. *)
        witness : 's Scalar.t;  (** Element scalar witness. *)
      } -> ('s array, many) t  (** Multi-row 1-column scalar array shape. *)
    | Sh_scalar_wire_array : {
        encoding : array_wire_encoding;  (** Wire array format. *)
        col : string option;  (** Optional column name. *)
        witness : 's Scalar.t;  (** Element scalar witness. *)
      } -> ('s array, one) t  (** Single-cell encoded scalar array shape. *)
    | Sh_record : 'r Record.schema -> ('r, one) t  (** Single-row record shape. *)
    | Sh_class : 'c Class_serde.schema -> ('c, one) t  (** Single-row class shape. *)
    | Sh_c_struct : 's C_struct.schema -> ('s C_struct.inst, one) t  (** Single-row C struct shape. *)
    | Sh_record_array : 'r Record.schema -> ('r array, many) t  (** Multi-row record array shape. *)
    | Sh_class_array : 'c Class_serde.schema -> ('c array, many) t  (** Multi-row class array shape. *)
    | Sh_c_struct_array : 's C_struct.schema -> ('s C_struct.inst array, many) t  (** Multi-row C struct array shape. *)
    | Sh_map : {
        base : ('a, 'card) t;  (** Underlying shape. *)
        to_out : 'a -> 'b;  (** Projection from ['a] to ['b]. *)
        of_out : 'b -> 'a;  (** Injection from ['b] back to ['a]. *)
      } -> ('b, 'card) t  (** Isomorphic container adapter ([as_list], [as_seq]). *)

  (** Shape 1a: Non-nullable single scalar cell ([SELECT COUNT(1)], [RETURNING id]).
      @param column Optional column name to extract (uses column [0] when omitted).
      @param witness Scalar witness for ['s].
      @return Single-row scalar shape [('s, one) t]. *)
  let scalar ?column witness = Sh_scalar { col = column; witness }

  (** Shape 1b: Nullable single scalar cell ([SELECT MAX(score)]).
      @param column Optional column name to extract (uses column [0] when omitted).
      @param witness Scalar witness for ['s].
      @return Single-row nullable scalar shape [('s option, one) t]. *)
  let scalar_opt ?column witness = Sh_scalar_opt { col = column; witness }

  (** Shape 2a: Multi-row 1-column scalar array ([SELECT id FROM users] <-> ['s array]).
      @param column Optional column name (defaults to column [0] on hydrate, ["value"] on dehydrate).
      @param witness Element scalar witness.
      @return Multi-row scalar array shape [('s array, many) t]. *)
  let scalar_column_array ?column witness =
    Sh_scalar_col_array { col = column; witness }

  (** Shape 2b: Single-row SQL array column cell ([SELECT tags FROM posts WHERE id = 1] <-> ['s array]).
      @param encoding Wire format ({!Postgres_array} or {!Json_array}; defaults to {!Postgres_array}).
      @param column Optional column name (defaults to column [0] on hydrate, ["items"] on dehydrate).
      @param witness Element scalar witness.
      @return Single-row wire-array shape [('s array, one) t]. *)
  let scalar_wire_array ?(encoding = Postgres_array) ?column witness =
    Sh_scalar_wire_array { encoding; col = column; witness }

  (** Shape 3a: Single-row OCaml record ([SELECT cols FROM users WHERE id = $1] <-> ['r]).
      @param schema Object record schema (supports joined [prefix__col] nested sub-records).
      @return Single-row record shape [('r, one) t]. *)
  let record schema = Sh_record schema

  (** Shape 3b: Single-row OCaml 5.5 OOP class instance ([SELECT cols FROM users WHERE id = $1] <-> ['c]).
      @param schema Class serde schema.
      @return Single-row class shape [('c, one) t]. *)
  let class_ schema = Sh_class schema

  (** Shape 3c: Single-row reflected ISO C89 [struct] instance ([cdd_type_info] <-> ['s C_struct.inst]).
      @param schema Reflected C struct schema.
      @return Single-row C struct shape [('s C_struct.inst, one) t]. *)
  let c_struct schema = Sh_c_struct schema

  (** Shape 4a: Multi-row array of OCaml records ([SELECT cols FROM users] <-> ['r array]).
      @param schema Object record schema.
      @return Multi-row record array shape [('r array, many) t]. *)
  let record_array schema = Sh_record_array schema

  (** Shape 4b: Multi-row array of OCaml 5.5 OOP class instances ([SELECT cols FROM users] <-> ['c array]).
      @param schema Class serde schema.
      @return Multi-row class array shape [('c array, many) t]. *)
  let class_array schema = Sh_class_array schema

  (** Shape 4c: Multi-row array of reflected ISO C89 [struct] instances ([SELECT cols FROM users] <-> ['s C_struct.inst array]).
      @param schema Reflected C struct schema.
      @return Multi-row C struct array shape [('s C_struct.inst array, many) t]. *)
  let c_struct_array schema = Sh_c_struct_array schema

  (** Adapts any ['a array] shape into an ['a list] shape preserving cardinality ['card].
      @param base Underlying array shape.
      @return List-valued shape [('a list, 'card) t]. *)
  let as_list base =
    Sh_map { base; to_out = Array.to_list; of_out = Array.of_list }

  (** Adapts any ['a array] shape into an OCaml 5.5 lazy ['a Seq.t] shape preserving cardinality ['card].
      @param base Underlying array shape.
      @return Sequence-valued shape [('a Seq.t, 'card) t]. *)
  let as_seq base =
    Sh_map { base; to_out = Array.to_seq; of_out = Array.of_seq }
end

(** Hydrates a single {!Sql_value.cell} directly into scalar ['s].
    @param witness Scalar witness.
    @param c Source SQL cell.
    @return [Ok v] or [Error Sql_unexpected_null] / [Error Sql_type_mismatch]. *)
let hydrate_cell witness c = Sql_array.scalar_of_cell witness c

(** Extracts a single cell from [r] by optional column name (or column [0] when [None]).
    @param col Optional column name.
    @param r Source SQL row.
    @return [Ok cell] or [Error Missing_field] / [Error Out_of_bounds]. *)
let extract_single_cell col (r : Sql_value.row) =
  match col with
  | None ->
      if Array.length r.Sql_value.Row.values < 1 then
        fail Error.Out_of_bounds "SQL row has zero columns"
      else Ok r.Sql_value.Row.values.(0)
  | Some cname -> (
      match Sql_value.find_column r [ cname ] with
      | Some cell -> Ok cell
      | None ->
          Error
            (Error.make ~column_or_field:cname Error.Missing_field
               (Printf.sprintf "SQL column '%s' not found in row" cname)))

(** Splits a [prefix__rest] SQL join alias on the first ["__"] delimiter when non-empty on both sides.
    @param col_name SQL column identifier.
    @return [Some (prefix, rest)] if [prefix__rest] is present, else [None]. *)
let split_double_underscore col_name =
  let len = String.length col_name in
  let rec scan i =
    if i + 2 > len then None
    else if Char.equal col_name.[i] '_' && Char.equal col_name.[i + 1] '_' then
      if i > 0 && i + 2 < len then
        Some
          ( String.sub col_name 0 i,
            String.sub col_name (i + 2) (len - i - 2) )
      else None
    else scan (i + 1)
  in
  scan 0

(** Classifies an optional reflected column kind into a cell-coercion tag ([1] bool, [2] blob, [3] json, [4] scalar_array, [0] default).
    @param col_kind_opt Optional reflected column kind hint.
    @return Integer coercion tag in [0..4]. *)
let col_coercion_tag col_kind_opt =
  match col_kind_opt with
  | Some Record.Internal.Col_bool -> 1
  | Some Record.Internal.Col_blob -> 2
  | Some Record.Internal.Col_json -> 3
  | Some (Record.Internal.Col_scalar_array _) -> 4
  | None
  | Some
      ( Record.Internal.Col_int32 | Record.Internal.Col_int64
      | Record.Internal.Col_uint64 | Record.Internal.Col_int128
      | Record.Internal.Col_float | Record.Internal.Col_decimal
      | Record.Internal.Col_text _ ) ->
      0

(** Converts a {!Sql_value.cell} into a JSON value adaptable to the expected SQL/record column kind [col_kind_opt].
    @param col_kind_opt Optional reflected column kind hint.
    @param c SQL cell value.
    @return [Ok jv] or [Error e]. *)
let sql_cell_to_record_jv col_kind_opt c =
  let tag = col_coercion_tag col_kind_opt in
  match c with
  | Sql_value.Null -> Ok Json_value.Null
  | Sql_value.Int32 n ->
      if Int.equal tag 1 then Ok (Json_value.Bool (not (Int32.equal n 0l)))
      else Sql_value.cell_to_json_value c
  | Sql_value.Int64 n ->
      if Int.equal tag 1 then Ok (Json_value.Bool (not (Int64.equal n 0L)))
      else Sql_value.cell_to_json_value c
  | Sql_value.Blob b ->
      if Int.equal tag 2 then Ok (Json_value.String (Scalar.encode_base64 b))
      else Sql_value.cell_to_json_value c
  | Sql_value.Text s ->
      if Int.equal tag 3 then Json_value.of_string s
      else if Int.equal tag 4 then
        let trimmed = String.trim s in
        if String.starts_with ~prefix:"[" trimmed then
          Json_value.of_string trimmed
        else
          let* raw_arr =
            Error.lift_ffi ~detail:s
              (Raw_ffi.ocaml_serde_sql_pg_array_decode trimmed 0l)
          in
          let arr_dom = Dom.Internal.wrap_owned_rw raw_arr in
          let res = Dom.to_json_value arr_dom in
          let _ = Dom.close arr_dom in
          res
      else Sql_value.cell_to_json_value c
  | Sql_value.Bool _ | Sql_value.Uint64 _ | Sql_value.Int128 _
  | Sql_value.Float _ | Sql_value.Decimal _ | Sql_value.Array _
  | Sql_value.Json _ ->
      Sql_value.cell_to_json_value c

(** Hydrates a single {!Sql_value.row} into an OCaml record via [schema] (supporting [prefix__col] joined sub-records and strict [Sql_unexpected_null] checks).
    @param schema Object record schema.
    @param r Source SQL row.
    @return [Ok record] or [Error e]. *)
let hydrate_record_from_row schema (r : Sql_value.row) =
  let* cols = Record.Internal.extract_columns schema in
  let* () =
    let rec check_non_null cs =
      match cs with
      | [] -> Ok ()
      | (c : Record.Internal.col_desc) :: rest -> (
          match Sql_value.find_column r c.Record.Internal.col_aliases with
          | Some cell ->
              if
                Sql_value.equal_cell cell Sql_value.Null
                && (not c.Record.Internal.col_nullable)
                && not c.Record.Internal.col_has_default
              then
                let w = c.Record.Internal.col_wire_name in
                Error
                  (Error.make ~path:[ w ] ~column_or_field:w
                     Error.Sql_unexpected_null
                     (Printf.sprintf
                        "Unexpected SQL NULL in non-nullable column '%s'" w))
              else check_non_null rest
          | None -> check_non_null rest)
    in
    check_non_null cols
  in
  let find_col_kind col_name =
    let ci_eq a b =
      String.equal (String.lowercase_ascii a) (String.lowercase_ascii b)
    in
    match
      List.find_opt
        (fun (c : Record.Internal.col_desc) ->
          List.exists (ci_eq col_name) c.Record.Internal.col_aliases)
        cols
    with
    | Some c -> Some c.Record.Internal.col_kind
    | None -> None
  in
  let top_kvs = ref [] in
  let nested_groups : (string * (string * Sql_value.cell) list ref) list ref =
    ref []
  in
  let n =
    Int.min
      (Array.length r.Sql_value.Row.columns)
      (Array.length r.Sql_value.Row.values)
  in
  let rec collect_row i =
    if i >= n then Ok ()
    else
      let cname = r.Sql_value.Row.columns.(i) in
      let cval = r.Sql_value.Row.values.(i) in
      match split_double_underscore cname with
      | Some (prefix, sub_col) when Option.is_none (find_col_kind cname) -> (
          let bucket =
            match List.assoc_opt prefix !nested_groups with
            | Some b -> b
            | None ->
                let b = ref [] in
                nested_groups := (prefix, b) :: !nested_groups;
                b
          in
          bucket := (sub_col, cval) :: !bucket;
          collect_row (i + 1))
      | Some _ | None ->
          let kind_hint = find_col_kind cname in
          let* jv = sql_cell_to_record_jv kind_hint cval in
          top_kvs := (cname, jv) :: !top_kvs;
          collect_row (i + 1)
  in
  let* () = collect_row 0 in
  let rec build_nested groups acc =
    match groups with
    | [] -> Ok acc
    | (prefix, items_ref) :: rest ->
        if Option.is_some (List.assoc_opt prefix acc) then build_nested rest acc
        else
          let sub_entries = List.rev !items_ref in
          let all_null =
            List.for_all
              (fun (_, cv) -> Sql_value.equal_cell cv Sql_value.Null)
              sub_entries
          in
          if all_null then
            build_nested rest ((prefix, Json_value.Null) :: acc)
          else
            let* sub_jvs =
              Result_syntax.map_list
                (fun (sc, cv) ->
                  let+ jv = sql_cell_to_record_jv None cv in
                  (sc, jv))
                sub_entries
            in
            build_nested rest ((prefix, Json_value.Object sub_jvs) :: acc)
  in
  let* final_kvs = build_nested (List.rev !nested_groups) (List.rev !top_kvs) in
  Record.of_json_value schema (Json_value.Object final_kvs)

(** Hydrates a single {!Sql_value.row} into a [one]-cardinality target ['a].
    @param shape Single-row SQL target shape.
    @param r Source SQL row.
    @return [Ok target] or structured [Error e]. *)
let rec hydrate_row : type a.
    (a, one) Shape.t -> Sql_value.row -> (a, Error.t) result =
 fun shape r ->
  match shape with
  | Shape.Sh_scalar { col; witness } ->
      let* cell = extract_single_cell col r in
      hydrate_cell witness cell
  | Shape.Sh_scalar_opt { col; witness } ->
      let* cell = extract_single_cell col r in
      if Sql_value.equal_cell cell Sql_value.Null then Ok None
      else
        let+ v = hydrate_cell witness cell in
        Some v
  | Shape.Sh_scalar_wire_array { encoding; col; witness } -> (
      let* cell = extract_single_cell col r in
      match cell with
      | Sql_value.Null ->
          fail Error.Sql_unexpected_null
            "Unexpected SQL NULL for non-nullable scalar array column"
      | Sql_value.Array cells ->
          Result_syntax.map_array (hydrate_cell witness) cells
      | Sql_value.Json jv ->
          let* xs = Json_value.as_list jv in
          Result_syntax.map_array (Scalar.of_json_value witness)
            (Array.of_list xs)
      | Sql_value.Text s -> (
          match encoding with
          | Postgres_array -> Sql_array.decode_pg_array witness s
          | Json_array -> Sql_array.decode_json_array witness s)
      | Sql_value.Bool _ | Sql_value.Int32 _ | Sql_value.Int64 _
      | Sql_value.Uint64 _ | Sql_value.Int128 _ | Sql_value.Float _
      | Sql_value.Decimal _ | Sql_value.Blob _ ->
          fail Error.Sql_type_mismatch
            "Expected ARRAY, TEXT, or JSON cell for scalar_wire_array")
  | Shape.Sh_record rec_s -> hydrate_record_from_row rec_s r
  | Shape.Sh_class cls_s ->
      hydrate_record_from_row (Class_serde.as_record_schema cls_s) r
  | Shape.Sh_c_struct c_s ->
      let rs =
        {
          Sql_value.Rowset.columns = r.Sql_value.Row.columns;
          rows = [| r.Sql_value.Row.values |];
        }
      in
      let* buf = Sql_value.rowset_to_c_buf rs in
      let res =
        Error.lift_ffi
          (Raw_ffi.ocaml_serde_sql_hydrate_c_inst
             (C_struct.Internal.raw_meta c_s)
             buf 0 1l)
      in
      let _ = Raw_ffi.ocaml_serde_sql_buf_close buf in
      let+ raw_inst = res in
      C_struct.Internal.wrap_inst raw_inst
  | Shape.Sh_map { base; to_out; _ } ->
      let+ inner = hydrate_row base r in
      to_out inner

(** Enforces exact 1-row cardinality on [rs] before running [hydrate_row].
    @param shape Single-row shape.
    @param rs Source SQL rowset.
    @return [Ok v] or [Error Sql_expected_single_row]. *)
let hydrate_single_rowset shape (rs : Sql_value.rowset) =
  let n_rows = Array.length rs.Sql_value.Rowset.rows in
  if not (Int.equal n_rows 1) then
    fail Error.Sql_expected_single_row
      (Printf.sprintf "Expected exactly 1 SQL row, got %d" n_rows)
  else
    hydrate_row shape
      {
        Sql_value.Row.columns = rs.Sql_value.Rowset.columns;
        values = rs.Sql_value.Rowset.rows.(0);
      }

(** Hydrates a {!Sql_value.rowset} into ['a] (enforcing exact 1-row cardinality on [one] shapes with {!Error.Sql_expected_single_row}).
    @param shape SQL target shape ([one] or [many]).
    @param rs Source SQL rowset.
    @return [Ok target] or [Error Sql_expected_single_row] / [Error e]. *)
let rec hydrate : type a card.
    (a, card) Shape.t -> Sql_value.rowset -> (a, Error.t) result =
 fun shape rs ->
  match shape with
  | Shape.Sh_scalar _ as s1 -> hydrate_single_rowset s1 rs
  | Shape.Sh_scalar_opt _ as s1 -> hydrate_single_rowset s1 rs
  | Shape.Sh_scalar_wire_array _ as s1 -> hydrate_single_rowset s1 rs
  | Shape.Sh_record _ as s1 -> hydrate_single_rowset s1 rs
  | Shape.Sh_class _ as s1 -> hydrate_single_rowset s1 rs
  | Shape.Sh_c_struct _ as s1 -> hydrate_single_rowset s1 rs
  | Shape.Sh_scalar_col_array { col; witness } ->
      Sql_array.hydrate_column_rows ?column:col witness rs
  | Shape.Sh_record_array rec_s ->
      Result_syntax.map_array
        (fun vals ->
          hydrate_record_from_row rec_s
            {
              Sql_value.Row.columns = rs.Sql_value.Rowset.columns;
              values = vals;
            })
        rs.Sql_value.Rowset.rows
  | Shape.Sh_class_array cls_s ->
      let rec_s = Class_serde.as_record_schema cls_s in
      Result_syntax.map_array
        (fun vals ->
          hydrate_record_from_row rec_s
            {
              Sql_value.Row.columns = rs.Sql_value.Rowset.columns;
              values = vals;
            })
        rs.Sql_value.Rowset.rows
  | Shape.Sh_c_struct_array c_s ->
      if Int.equal (Array.length rs.Sql_value.Rowset.rows) 0 then Ok [||]
      else
        let* buf = Sql_value.rowset_to_c_buf rs in
        let n_rows = Array.length rs.Sql_value.Rowset.rows in
        let res =
          Result_syntax.mapi_array
            (fun r () ->
              let+ raw_inst =
                Error.lift_ffi
                  (Raw_ffi.ocaml_serde_sql_hydrate_c_inst
                     (C_struct.Internal.raw_meta c_s)
                     buf r 0l)
              in
              C_struct.Internal.wrap_inst raw_inst)
            (Array.make n_rows ())
        in
        let _ = Raw_ffi.ocaml_serde_sql_buf_close buf in
        res
  | Shape.Sh_map { base; to_out; _ } ->
      let+ inner = hydrate base rs in
      to_out inner

(** Dehydrates an array of reflected C struct instances into a {!Sql_value.rowset} via `ocaml_serde_sql_dehydrate_c_inst`.
    @param schema Reflected C struct schema.
    @param items Array of C struct instances.
    @return [Ok rs] or [Error e]. *)
let dehydrate_c_structs schema items =
  let* _, _, n_fields = C_struct.info schema in
  let n_cols = Int.max 1 n_fields in
  let n_rows = Array.length items in
  if Int.equal n_rows 0 then
    Ok { Sql_value.Rowset.columns = Array.make n_cols "col"; rows = [||] }
  else
    let* buf = Error.lift_ffi (Raw_ffi.ocaml_serde_sql_buf_new n_rows n_cols) in
    let populate () =
      let rec loop r =
        if r >= n_rows then Ok ()
        else
          let* () =
            Error.lift_ffi
              (Raw_ffi.ocaml_serde_sql_dehydrate_c_inst
                 (C_struct.Internal.raw_inst items.(r))
                 buf r)
          in
          loop (r + 1)
      in
      let* () = loop 0 in
      Sql_value.rowset_of_c_buf buf
    in
    let res = populate () in
    let _ = Raw_ffi.ocaml_serde_sql_buf_close buf in
    res

(** Dehydrates ['a] into a tabular {!Sql_value.rowset} according to [shape].
    @param dialect Target SQL dialect (defaults to {!Sql_dialect.Postgres}).
    @param shape SQL target shape.
    @param v Value to dehydrate.
    @return [Ok rowset] or [Error e]. *)
let rec dehydrate : type a card.
    ?dialect:Sql_dialect.t ->
    (a, card) Shape.t ->
    a ->
    (Sql_value.rowset, Error.t) result =
 fun ?(dialect = Sql_dialect.Postgres) shape v ->
  match shape with
  | Shape.Sh_scalar { col; witness } ->
      let cname = Option.value ~default:"value" col in
      let+ c = Sql_array.cell_of_scalar witness v in
      { Sql_value.Rowset.columns = [| cname |]; rows = [| [| c |] |] }
  | Shape.Sh_scalar_opt { col; witness } -> (
      let cname = Option.value ~default:"value" col in
      match v with
      | None ->
          Ok
            {
              Sql_value.Rowset.columns = [| cname |];
              rows = [| [| Sql_value.Null |] |];
            }
      | Some inner ->
          let+ c = Sql_array.cell_of_scalar witness inner in
          { Sql_value.Rowset.columns = [| cname |]; rows = [| [| c |] |] })
  | Shape.Sh_scalar_col_array { col; witness } ->
      Sql_array.dehydrate_column_rows ?column:col witness v
  | Shape.Sh_scalar_wire_array { encoding; col; witness } ->
      let cname = Option.value ~default:"items" col in
      let+ wire_text =
        match encoding with
        | Postgres_array -> Sql_array.encode_pg_array witness v
        | Json_array -> Sql_array.encode_json_array witness v
      in
      {
        Sql_value.Rowset.columns = [| cname |];
        rows = [| [| Sql_value.Text wire_text |] |];
      }
  | Shape.Sh_record rec_s ->
      let+ r = Sql_dml.dehydrate_record_row ~dialect rec_s v in
      {
        Sql_value.Rowset.columns = r.Sql_value.Row.columns;
        rows = [| r.Sql_value.Row.values |];
      }
  | Shape.Sh_class cls_s ->
      let+ r =
        Sql_dml.dehydrate_record_row ~dialect
          (Class_serde.as_record_schema cls_s)
          v
      in
      {
        Sql_value.Rowset.columns = r.Sql_value.Row.columns;
        rows = [| r.Sql_value.Row.values |];
      }
  | Shape.Sh_c_struct c_s -> dehydrate_c_structs c_s [| v |]
  | Shape.Sh_record_array rec_s ->
      let* cols = Record.Internal.extract_columns rec_s in
      let col_names =
        Array.of_list
          (List.map
             (fun (c : Record.Internal.col_desc) ->
               c.Record.Internal.col_wire_name)
             cols)
      in
      let+ rows =
        Result_syntax.map_array
          (fun item ->
            let+ r = Sql_dml.dehydrate_record_row ~dialect rec_s item in
            r.Sql_value.Row.values)
          v
      in
      { Sql_value.Rowset.columns = col_names; rows }
  | Shape.Sh_class_array cls_s ->
      dehydrate ~dialect
        (Shape.record_array (Class_serde.as_record_schema cls_s))
        v
  | Shape.Sh_c_struct_array c_s -> dehydrate_c_structs c_s v
  | Shape.Sh_map { base; of_out; _ } -> dehydrate ~dialect base (of_out v)

(** Dehydrates ['a] into a flat positional bind-parameter vector ([Sql_value.cell array]).
    @param dialect Target SQL dialect (defaults to {!Sql_dialect.Postgres}).
    @param shape SQL target shape.
    @param v Value to dehydrate.
    @return [Ok bind_params] or [Error e]. *)
let dehydrate_params ?dialect shape v =
  let+ rs = dehydrate ?dialect shape v in
  Array.concat (Array.to_list rs.Sql_value.Rowset.rows)

(** Formats ['a] as a dialect-safe SQL [VALUES (...)] literal tuple list ([(v1, v2), ...]).
    @param dialect Target SQL dialect.
    @param shape SQL target shape.
    @param v Value to format.
    @return [Ok sql_values_expr] or [Error e]. *)
let to_sql_values_literal ~dialect shape v =
  let* rs = dehydrate ~dialect shape v in
  if Int.equal (Array.length rs.Sql_value.Rowset.rows) 0 then
    fail Error.Invalid_argument
      "Cannot format empty rowset as SQL VALUES literal"
  else
    let+ tuples =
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
    String.concat ", " tuples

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
module Make_driver (Exec : EXECUTOR) : DRIVER with type 'a io = 'a Exec.io =
struct
  (** Underlying executor I/O type. *)
  type 'a io = 'a Exec.io

  (** Active SQL dialect. *)
  let dialect = Exec.dialect

  (** Executes a parameterized SQL query and hydrates its result set via [shape].
      @param params Optional positional bind parameters (defaults to [[||]]).
      @param shape Target hydration shape ([one] or [many]).
      @param sql SQL query text.
      @return Hydrated ['a] result inside {!io}. *)
  let query_shape ?(params = [||]) shape sql =
    Exec.bind (Exec.query sql params) (fun rs_res ->
        match rs_res with
        | Error e -> Exec.return (Error e)
        | Ok rs -> Exec.return (hydrate shape rs))

  (** Synthesizes and executes a single-row [INSERT] for record [v].
      @param table_name Optional table name override.
      @param schema Object record schema.
      @param v Record to insert.
      @return Affected row count inside {!io}. *)
  let insert_record ?table_name schema v =
    match Sql_dml.insert_one_sql ?table_name ~dialect schema v with
    | Error e -> Exec.return (Error e)
    | Ok q -> Exec.execute q.Sql_dml.sql q.Sql_dml.params

  (** Synthesizes and executes a batched multi-row [INSERT] for [items].
      @param table_name Optional table name override.
      @param schema Object record schema.
      @param items Non-empty record array to insert.
      @return Affected row count inside {!io}. *)
  let insert_records ?table_name schema items =
    match Sql_dml.insert_many_sql ?table_name ~dialect schema items with
    | Error e -> Exec.return (Error e)
    | Ok q -> Exec.execute q.Sql_dml.sql q.Sql_dml.params

  (** Synthesizes and executes a dialect-native [UPSERT] for record [v].
      @param table_name Optional table name override.
      @param pk Primary-key column name.
      @param schema Object record schema.
      @param v Record to upsert.
      @return Affected row count inside {!io}. *)
  let upsert_record ?table_name ~pk schema v =
    match Sql_dml.upsert_sql ?table_name ~dialect ~pk schema v with
    | Error e -> Exec.return (Error e)
    | Ok q -> Exec.execute q.Sql_dml.sql q.Sql_dml.params

  (** Selects all rows (or 1 row by [where_pk]) for [schema] and hydrates them into ['r array].
      @param table_name Optional table name override.
      @param pk_col Optional primary-key column name.
      @param where_pk Optional primary-key filter cell.
      @param schema Object record schema.
      @return Hydrated ['r array] inside {!io}. *)
  let select_records ?table_name ?pk_col ?where_pk schema =
    match Sql_dml.select_sql ?table_name ?pk_col ?where_pk ~dialect schema with
    | Error e -> Exec.return (Error e)
    | Ok q ->
        query_shape ~params:q.Sql_dml.params (Shape.record_array schema)
          q.Sql_dml.sql
end
