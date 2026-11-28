(** Exhaustive unit suite for {!Ocaml_serde.Sql_dialect}, {!Ocaml_serde.Sql_value}, {!Ocaml_serde.Sql_array}, and scalar / scalar-array {!Ocaml_serde.Sql.Shape} codecs across all 5 SQL dialects. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

(** Alias for {!Ocaml_serde.Raw_ffi}. *)
module Raw = Ocaml_serde.Raw_ffi

(** Alias for {!Ocaml_serde.Int128}. *)
module Int128 = Ocaml_serde.Int128

(** Alias for {!Ocaml_serde.Decimal}. *)
module Decimal = Ocaml_serde.Decimal

(** Alias for {!Ocaml_serde.Number}. *)
module Number = Ocaml_serde.Number

(** Alias for {!Ocaml_serde.Json_value}. *)
module J = Ocaml_serde.Json_value

(** Alias for {!Ocaml_serde.Enum}. *)
module Enum = Ocaml_serde.Enum

(** Alias for {!Ocaml_serde.Scalar}. *)
module Scalar = Ocaml_serde.Scalar

(** Alias for {!Ocaml_serde.Sql_dialect}. *)
module D = Ocaml_serde.Sql_dialect

(** Alias for {!Ocaml_serde.Sql_value}. *)
module V = Ocaml_serde.Sql_value

(** Alias for {!Ocaml_serde.Sql_array}. *)
module SA = Ocaml_serde.Sql_array

(** Alias for {!Ocaml_serde.Sql_dml}. *)
module Dml = Ocaml_serde.Sql_dml

(** Alias for {!Ocaml_serde.Sql}. *)
module Sql = Ocaml_serde.Sql

(** Existentially packed scalar witness for exhaustive cross-cell matrix testing. *)
type any_witness =
  | Any_w : 'a Scalar.t -> any_witness  (** Packed scalar witness constructor. *)

(** Asserts an [Ok] result with {!Error.pp}.
    @param ctx Assertion context.
    @param label Diagnostic label.
    @param res Result under test.
    @param k Continuation invoked on [Ok].
    @return [()]. *)
let ok ctx label res k = R.assert_ok ~pp_err:Error.pp ctx label res k

(** Asserts an [Error] result with expected {!Error.code}.
    @param ctx Assertion context.
    @param label Diagnostic label.
    @param code Expected error classification code.
    @param res Result under test.
    @return [()]. *)
let err_code ctx label code res =
  R.assert_err_code ~eq_code:Error.code_equal
    ~pp_code:(fun fmt c -> Format.pp_print_string fmt (Error.code_to_string c))
    ~get_code:(fun (e : Error.t) -> e.Error.code)
    ctx label code res

(** Exercises {!Sql_dialect} and {!Sql_value} across all 5 dialects, aliases, and all 12×12 cell pairs.
    @param ctx Assertion context.
    @return [()]. *)
let test_dialects_and_sql_values ctx =
  let dialects = [ D.Sqlite; D.Postgres; D.Mysql; D.Db2; D.Odbc ] in
  List.iter
    (fun d ->
      R.assert_true ctx "d eq" (D.equal d d);
      let s = D.to_string d in
      R.assert_string_eq ctx "d pp" s (Format.asprintf "%a" D.pp d);
      ok ctx "of_c_tag" (D.of_c_tag (D.to_c_tag d)) (fun d2 ->
          R.assert_true ctx "tag eq" (D.equal d d2));
      ok ctx "of_str" (D.of_string (String.uppercase_ascii s)) (fun d3 ->
          R.assert_true ctx "str eq" (D.equal d d3));
      ok ctx "quote" (D.quote_ident d "us\"er`s") (fun q ->
          R.assert_true ctx "quoted" (String.length q >= 8));
      ok ctx "placeholder" (D.placeholder d 2) (fun ph ->
          if D.equal d D.Postgres then R.assert_string_eq ctx "$2" "$2" ph
          else R.assert_string_eq ctx "?" "?" ph))
    dialects;
  List.iter
    (fun (alias, expected) ->
      ok ctx alias (D.of_string alias) (fun d ->
          R.assert_true ctx alias (D.equal expected d)))
    [
      ("sqlite3", D.Sqlite);
      ("postgresql", D.Postgres);
      ("pg", D.Postgres);
      ("mariadb", D.Mysql);
      ("ansi", D.Odbc);
    ];
  err_code ctx "bad dialect tag" Error.Invalid_argument (D.of_c_tag 99l);
  err_code ctx "bad dialect str" Error.Invalid_argument (D.of_string "oracle");
  err_code ctx "quote empty" Error.Invalid_argument (D.quote_ident D.Sqlite "");
  err_code ctx "placeholder 0" Error.Invalid_argument (D.placeholder D.Sqlite 0);

  let cells : V.cell list =
    [
      V.Null;
      V.Bool true;
      V.Int32 (-12l);
      V.Int64 9000000000L;
      V.Uint64 Int128.Uint64.max_int;
      V.Int128 Int128.min_int;
      V.Float 2.5;
      V.Decimal Decimal.one;
      V.Text "it's ok";
      V.Blob (Bytes.of_string "\xca\xfe");
      V.Array [| V.Int64 1L; V.Bool false |];
      V.Json (J.object_ [ ("k", J.int 3) ]);
    ]
  in
  (* Exhaustive 12x12 equal_cell matrix covering every cross-constructor arm *)
  List.iteri
    (fun i c1 ->
      List.iteri
        (fun j c2 ->
          R.assert_equal ~eq:Bool.equal ~pp:Format.pp_print_bool ctx "eq_cell"
            (Int.equal i j) (V.equal_cell c1 c2))
        cells)
    cells;
  R.assert_false ctx "arr len diff"
    (V.equal_cell (V.Array [| V.Null |]) (V.Array [| V.Null; V.Null |]));
  R.assert_false ctx "arr elem diff"
    (V.equal_cell (V.Array [| V.Null |]) (V.Array [| V.Bool false |]));

  List.iter
    (fun c ->
      R.assert_true ctx "pp_cell"
        (String.length (Format.asprintf "%a" V.pp_cell c) > 0);
      ok ctx "cell_to_jv" (V.cell_to_json_value c) (fun jv ->
          let _ = V.cell_of_json_value jv in
          ());
      List.iter
        (fun d ->
          ok ctx "cell_to_lit" (V.cell_to_sql_literal d c) (fun lit ->
              R.assert_true ctx "lit non-empty" (String.length lit > 0)))
        dialects)
    cells;
  R.assert_true ctx "bool false lit"
    (Result.is_ok (V.cell_to_sql_literal D.Sqlite (V.Bool false)));

  (* Exercise cell_of_json_value across Number.Int, Uint128, and Raw_lexeme *)
  let _ = V.cell_of_json_value (J.int 5) in
  let _ = V.cell_of_json_value (J.uint128 Int128.Uint128.max_int) in
  let _ = V.cell_of_json_value (J.Number (Number.Raw_lexeme "12.34")) in
  let _ = V.cell_of_json_value (J.Number (Number.Raw_lexeme "1e999")) in

  (* Exercise read_cell_from_c_buf scalar_array fallback for non-array JSON / PG text *)
  ok ctx "raw sql_buf" (Error.lift_ffi (Raw.ocaml_serde_sql_buf_new 1 1))
    (fun buf ->
      ok ctx "set col"
        (Error.lift_ffi (Raw.ocaml_serde_sql_buf_set_col_name buf 0 "arr"))
        (fun () -> ());
      List.iter
        (fun payload ->
          let ck_arr =
            Int32.of_int
              Raw.Ocaml_serde_sql_cell_kind.ocaml_serde_cell_scalar_array
          in
          let b = Bytes.of_string payload in
          ok ctx "set_bytes"
            (Error.lift_ffi
               (Raw.ocaml_serde_sql_buf_set_bytes buf 0 0 ck_arr b
                  (Bytes.length b)))
            (fun () -> ());
          ok ctx "of_c_buf fallback" (V.rowset_of_c_buf buf) (fun rs_fb ->
              R.assert_int_eq ctx "1 row" 1 (Array.length rs_fb.V.Rowset.rows)))
        [ "null"; "true"; "42"; "\"str\""; "{}"; "{1,2}" ];
      let _ = Raw.ocaml_serde_sql_buf_close buf in
      ());

  List.iter
    (fun (d, lit) ->
      ok ctx lit (V.cell_of_sql_literal d lit) (fun _ -> ()))
    [
      (D.Sqlite, "NULL");
      (D.Postgres, "TRUE");
      (D.Postgres, "FALSE");
      (D.Sqlite, "42");
      (D.Sqlite, "12.50");
      (D.Sqlite, "'hello''world'");
      (D.Sqlite, "X'CAFE'");
      (D.Postgres, "'\\xCAFE'");
    ];
  err_code ctx "bad sql lit" Error.Sql_syntax
    (V.cell_of_sql_literal D.Sqlite "'unterminated");

  (* Row, Rowset, C buf, DOM, and JSON roundtrips + error branches *)
  let rs : V.rowset =
    {
      V.Rowset.columns =
        [|
          "c_null";
          "c_b";
          "c_i32";
          "c_i64";
          "c_u64";
          "c_i128";
          "c_f";
          "c_d";
          "c_t";
          "c_bl";
          "c_arr";
          "c_j";
        |];
      rows = [| Array.of_list cells |];
    }
  in
  R.assert_true ctx "equal_rowset" (V.equal_rowset rs rs);
  ok ctx "row_at 0" (V.row_at rs 0) (fun r0 ->
      R.assert_true ctx "equal_row" (V.equal_row r0 r0);
      R.assert_true ctx "find exact"
        (Option.is_some (V.find_column r0 [ "c_i64" ]));
      R.assert_true ctx "find ci"
        (Option.is_some (V.find_column r0 [ "miss"; "C_I64" ]));
      R.assert_true ctx "find miss"
        (Option.is_none (V.find_column r0 [ "nope" ])));
  err_code ctx "row_at neg" Error.Out_of_bounds (V.row_at rs (-1));
  err_code ctx "row_at oob" Error.Out_of_bounds (V.row_at rs 5);

  ok ctx "to_c_buf" (V.rowset_to_c_buf rs) (fun cbuf ->
      ok ctx "of_c_buf" (V.rowset_of_c_buf cbuf) (fun rs2 ->
          R.assert_int_eq ctx "1 row" 1 (Array.length rs2.V.Rowset.rows)));
  err_code ctx "0 col c_buf" Error.Invalid_argument
    (V.rowset_to_c_buf { V.Rowset.columns = [||]; rows = [||] });
  err_code ctx "col mismatch c_buf" Error.Invalid_argument
    (V.rowset_to_c_buf
       { V.Rowset.columns = [| "a"; "b" |]; rows = [| [| V.Null |] |] });

  ok ctx "rs to_dom" (V.rowset_to_dom rs) (fun d ->
      ok ctx "rs of_dom" (V.rowset_of_dom d) (fun _ -> ());
      ok ctx "rs of_dom cols" (V.rowset_of_dom ~columns:[ "c_b"; "c_t" ] d)
        (fun rs_sub ->
          R.assert_int_eq ctx "2 cols" 2
            (Array.length rs_sub.V.Rowset.columns)));
  ok ctx "rs to_jv" (V.rowset_to_json_value rs) (fun jv ->
      ok ctx "rs of_jv" (V.rowset_of_json_value jv) (fun _ -> ()))

(** Exercises {!Sql_array}, all cross-type cell coercions/mismatches, scalar shapes, wire-array shapes, column-array shapes, and [WHERE col IN (...)].
    @param ctx Assertion context.
    @return [()]. *)
let test_sql_scalars_and_arrays ctx =
  let check_sql_scalar (type s) label (w : s Scalar.t) (v : s) =
    ok ctx (label ^ " cell") (SA.cell_of_scalar w v) (fun cell ->
        ok ctx (label ^ " scalar") (SA.scalar_of_cell w cell) (fun v2 ->
            R.assert_true ctx (label ^ " eq") (Scalar.equal w v v2));
        ok ctx (label ^ " hydrate_cell") (Sql.hydrate_cell w cell) (fun v3 ->
            R.assert_true ctx (label ^ " eq3") (Scalar.equal w v v3)))
  in
  check_sql_scalar "bool" Scalar.bool true;
  check_sql_scalar "int" Scalar.int 77;
  check_sql_scalar "int32" Scalar.int32 (-5l);
  check_sql_scalar "int64" Scalar.int64 12345L;
  check_sql_scalar "uint64" Scalar.uint64 Int128.Uint64.max_int;
  check_sql_scalar "int128" Scalar.int128 Int128.min_int;
  check_sql_scalar "uint128" Scalar.uint128 Int128.Uint128.max_int;
  check_sql_scalar "float" Scalar.float 6.25;
  check_sql_scalar "decimal" Scalar.decimal Decimal.one;
  check_sql_scalar "string" Scalar.string "sql_text";
  check_sql_scalar "bytes_b64" Scalar.bytes_base64 (Bytes.of_string "\x01\x02");
  check_sql_scalar "bytes_hex" Scalar.bytes_hex (Bytes.of_string "\xab\xcd");

  let cust =
    Scalar.custom ~name:"double_int" ~base:Scalar.int
      ~decode:(fun n -> Ok (n * 2))
      ~encode:(fun n -> Ok (n / 2))
      ()
  in
  check_sql_scalar "custom" cust 8;

  ok ctx "enum sql"
    (Enum.make ~name:"tier" ~equal:String.equal
       [ Enum.variant ~value:1 "pro" "PRO" () ])
    (fun ec ->
      let ew = Scalar.enum ec in
      check_sql_scalar "enum" ew "PRO";
      (* Exhaustive 14-witness x 12-cell coercion & mismatch matrix *)
      let witnesses =
        [
          Any_w Scalar.bool;
          Any_w Scalar.int;
          Any_w Scalar.int32;
          Any_w Scalar.int64;
          Any_w Scalar.uint64;
          Any_w Scalar.int128;
          Any_w Scalar.uint128;
          Any_w Scalar.float;
          Any_w Scalar.decimal;
          Any_w Scalar.string;
          Any_w Scalar.bytes_base64;
          Any_w Scalar.bytes_hex;
          Any_w ew;
          Any_w cust;
        ]
      in
      let sample_cells : V.cell list =
        [
          V.Null;
          V.Bool false;
          V.Int32 1l;
          V.Int64 1L;
          V.Uint64 (Int128.Uint64.of_bits 1L);
          V.Int128 (Int128.of_int 1);
          V.Float 1.5;
          V.Decimal Decimal.one;
          V.Text "1";
          V.Blob (Bytes.of_string "\x01");
          V.Array [| V.Int64 1L |];
          V.Json (J.int 1);
        ]
      in
      List.iter
        (fun (Any_w w) ->
          List.iter
            (fun c ->
              let _ = SA.scalar_of_cell w c in
              ())
            sample_cells)
        witnesses;
      ok ctx "enum from i32" (SA.scalar_of_cell ew (V.Int32 1l)) (fun v ->
          R.assert_string_eq ctx "PRO" "PRO" v);
      ok ctx "enum from i64" (SA.scalar_of_cell ew (V.Int64 1L)) (fun v ->
          R.assert_string_eq ctx "PRO" "PRO" v);
      err_code ctx "enum from huge i64" Error.Numeric_overflow
        (SA.scalar_of_cell ew (V.Int64 Int64.max_int)));

  (* Numeric range bounds, non-finite float/decimal errors *)
  err_code ctx "int_of_i64 min" Error.Numeric_overflow
    (SA.scalar_of_cell Scalar.int (V.Int64 Int64.min_int));
  err_code ctx "int_of_i64 max" Error.Numeric_overflow
    (SA.scalar_of_cell Scalar.int (V.Int64 Int64.max_int));
  err_code ctx "i32_of_i64 min" Error.Numeric_overflow
    (SA.scalar_of_cell Scalar.int32 (V.Int64 Int64.min_int));
  err_code ctx "i32_of_i64 max" Error.Numeric_overflow
    (SA.scalar_of_cell Scalar.int32 (V.Int64 Int64.max_int));
  err_code ctx "float cell nan" Error.Numeric_overflow
    (SA.scalar_of_cell Scalar.float (V.Float Float.nan));
  err_code ctx "cell_of_scalar float inf" Error.Numeric_overflow
    (SA.cell_of_scalar Scalar.float Float.infinity);
  err_code ctx "cell_of_scalar dec nan" Error.Numeric_overflow
    (SA.cell_of_scalar Scalar.decimal
       { Decimal.zero with Decimal.is_nan = true });
  ok ctx "b64 text cell"
    (SA.scalar_of_cell Scalar.bytes_base64 (V.Text "AQID"))
    (fun b -> R.assert_int_eq ctx "3B" 3 (Bytes.length b));
  ok ctx "hex text cell"
    (SA.scalar_of_cell Scalar.bytes_hex (V.Text "cafe"))
    (fun b -> R.assert_int_eq ctx "2B" 2 (Bytes.length b));

  (* PostgreSQL braced array, ARRAY[...], opt array, JSON array, and 1-col rows *)
  let str_arr = [| "alpha"; "b,c"; "d\"e" |] in
  ok ctx "pg encode" (SA.encode_pg_array Scalar.string str_arr) (fun pg_s ->
      ok ctx "pg decode" (SA.decode_pg_array Scalar.string pg_s) (fun got ->
          R.assert_int_eq ctx "3" 3 (Array.length got);
          R.assert_string_eq ctx "b,c" "b,c" got.(1)));
  ok ctx "pg ARRAY ctor"
    (SA.encode_pg_array ~as_array_ctor:true Scalar.int [| 10; 20 |])
    (fun ctor_s ->
      ok ctx "pg decode ctor" (SA.decode_pg_array Scalar.int ctor_s) (fun a ->
          R.assert_int_eq ctx "20" 20 a.(1)));
  err_code ctx "pg encode nan err" Error.Numeric_overflow
    (SA.encode_pg_opt_array Scalar.float [| Some Float.nan |]);
  err_code ctx "pg decode null in non-opt" Error.Sql_unexpected_null
    (SA.decode_pg_array Scalar.int "{1,NULL}");

  let opt_arr = [| Some "x"; None; Some "NULL" |] in
  ok ctx "pg opt encode" (SA.encode_pg_opt_array Scalar.string opt_arr)
    (fun s ->
      ok ctx "pg opt decode" (SA.decode_pg_opt_array Scalar.string s)
        (fun got ->
          R.assert_true ctx "idx 1 None" (Option.is_none got.(1));
          R.assert_string_eq ctx "quoted NULL str" "NULL"
            (Option.value ~default:"" got.(2))));
  ok ctx "pg opt ARRAY ctor"
    (SA.encode_pg_opt_array ~as_array_ctor:true Scalar.int [| Some 1; None |])
    (fun s ->
      ok ctx "pg opt ctor dec" (SA.decode_pg_opt_array Scalar.int s)
        (fun got -> R.assert_true ctx "None" (Option.is_none got.(1))));

  ok ctx "json arr enc" (SA.encode_json_array Scalar.int [| 3; 4 |]) (fun js ->
      ok ctx "json arr dec" (SA.decode_json_array Scalar.int js) (fun a ->
          R.assert_int_eq ctx "2" 2 (Array.length a)));
  err_code ctx "json arr non-arr" Error.Type_mismatch
    (SA.decode_json_array Scalar.int "{}");

  (* hydrate_column_rows edge cases *)
  ok ctx "hydrate 0col 0row"
    (SA.hydrate_column_rows Scalar.int
       { V.Rowset.columns = [||]; rows = [||] })
    (fun a -> R.assert_int_eq ctx "0" 0 (Array.length a));
  err_code ctx "hydrate 0col 1row" Error.Missing_field
    (SA.hydrate_column_rows Scalar.int
       { V.Rowset.columns = [||]; rows = [| [||] |] });
  let multi_col_rs : V.rowset =
    {
      V.Rowset.columns = [| "other"; "uid" |];
      rows = [| [| V.Int64 1L; V.Int64 99L |] |];
    }
  in
  ok ctx "hydrate col idx 1"
    (SA.hydrate_column_rows ~column:"UID" Scalar.int multi_col_rs)
    (fun a -> R.assert_int_eq ctx "99" 99 a.(0));
  err_code ctx "hydrate missing col" Error.Missing_field
    (SA.hydrate_column_rows ~column:"absent" Scalar.int multi_col_rs);
  err_code ctx "hydrate short row" Error.Out_of_bounds
    (SA.hydrate_column_rows ~column:"uid" Scalar.int
       { V.Rowset.columns = [| "other"; "uid" |]; rows = [| [| V.Int64 1L |] |] });

  ok ctx "dehydrate_col_rows default col"
    (SA.dehydrate_column_rows Scalar.int [| 11 |])
    (fun rs_def ->
      R.assert_string_eq ctx "value col" "value" rs_def.V.Rowset.columns.(0));
  ok ctx "dehydrate_col_rows"
    (SA.dehydrate_column_rows ~column:"uid" Scalar.int [| 11; 22 |])
    (fun rs ->
      ok ctx "hydrate_col_rows named"
        (SA.hydrate_column_rows ~column:"uid" Scalar.int rs)
        (fun a -> R.assert_int_eq ctx "22" 22 a.(1));
      ok ctx "hydrate_col_rows col0" (SA.hydrate_column_rows Scalar.int rs)
        (fun a -> R.assert_int_eq ctx "11" 11 a.(0)));

  (* Sql.Shape: scalar, scalar_opt, scalar_column_array, scalar_wire_array *)
  let sh_sc = Sql.Shape.scalar ~column:"cnt" Scalar.int in
  ok ctx "dehyd sc" (Sql.dehydrate sh_sc 42) (fun rs ->
      ok ctx "hyd sc" (Sql.hydrate sh_sc rs) (fun n ->
          R.assert_int_eq ctx "42" 42 n);
      ok ctx "row_at" (V.row_at rs 0) (fun r0 ->
          ok ctx "hyd_row" (Sql.hydrate_row sh_sc r0) (fun n ->
              R.assert_int_eq ctx "42" 42 n)));
  err_code ctx "hyd_row 0 cols" Error.Out_of_bounds
    (Sql.hydrate_row (Sql.Shape.scalar Scalar.int)
       { V.Row.columns = [||]; values = [||] });
  err_code ctx "hyd_row missing col" Error.Missing_field
    (Sql.hydrate_row sh_sc
       { V.Row.columns = [| "x" |]; values = [| V.Int64 1L |] });
  ok ctx "params sc" (Sql.dehydrate_params sh_sc 42) (fun ps ->
      R.assert_int_eq ctx "1 param" 1 (Array.length ps));
  ok ctx "lit sc" (Sql.to_sql_values_literal ~dialect:D.Postgres sh_sc 42)
    (fun lit -> R.assert_string_eq ctx "(42)" "(42)" lit);

  (* Exercise Sh_scalar_opt across all 11 non-Null cell variants *)
  let sh_opt = Sql.Shape.scalar_opt Scalar.int in
  ok ctx "dehyd opt none" (Sql.dehydrate sh_opt None) (fun rs ->
      ok ctx "hyd opt none" (Sql.hydrate sh_opt rs) (fun o ->
          R.assert_true ctx "None" (Option.is_none o)));
  ok ctx "dehyd opt some" (Sql.dehydrate sh_opt (Some 9)) (fun rs ->
      ok ctx "hyd opt some" (Sql.hydrate sh_opt rs) (fun o ->
          R.assert_int_eq ctx "9" 9 (Option.value ~default:0 o)));
  List.iter
    (fun c ->
      let _ =
        Sql.hydrate_row sh_opt { V.Row.columns = [| "v" |]; values = [| c |] }
      in
      ())
    [
      V.Bool true;
      V.Int32 1l;
      V.Int64 1L;
      V.Uint64 (Int128.Uint64.of_bits 1L);
      V.Int128 (Int128.of_int 1);
      V.Float 1.0;
      V.Decimal Decimal.one;
      V.Text "1";
      V.Blob (Bytes.of_string "x");
      V.Array [||];
      V.Json J.Null;
    ];

  let sh_col_arr = Sql.Shape.scalar_column_array Scalar.string in
  ok ctx "dehyd col_arr" (Sql.dehydrate sh_col_arr [| "a"; "b" |]) (fun rs ->
      ok ctx "hyd col_arr" (Sql.hydrate sh_col_arr rs) (fun a ->
          R.assert_int_eq ctx "2" 2 (Array.length a)));
  err_code ctx "empty values lit" Error.Invalid_argument
    (Sql.to_sql_values_literal ~dialect:D.Postgres sh_col_arr [||]);

  (* Exercise default ?encoding on scalar_wire_array + all cell arms & Sh_map in hydrate_row *)
  let sh_pg_def = Sql.Shape.scalar_wire_array Scalar.int in
  ok ctx "dehyd pg def" (Sql.dehydrate sh_pg_def [| 7; 8 |]) (fun rs ->
      ok ctx "hyd pg def" (Sql.hydrate sh_pg_def rs) (fun a ->
          R.assert_int_eq ctx "8" 8 a.(1)));
  let sh_pg_list = Sql.Shape.as_list sh_pg_def in
  ok ctx "hyd_row Sh_map"
    (Sql.hydrate_row sh_pg_list
       { V.Row.columns = [| "items" |]; values = [| V.Text "{5,6}" |] })
    (fun ls -> R.assert_int_eq ctx "len 2" 2 (List.length ls));
  ok ctx "hyd_row wire V.Array"
    (Sql.hydrate_row sh_pg_def
       {
         V.Row.columns = [| "items" |];
         values = [| V.Array [| V.Int64 1L; V.Int64 2L |] |];
       })
    (fun a -> R.assert_int_eq ctx "2" 2 (Array.length a));
  ok ctx "hyd_row wire V.Json"
    (Sql.hydrate_row sh_pg_def
       {
         V.Row.columns = [| "items" |];
         values = [| V.Json (J.array [ J.int 3; J.int 4 ]) |];
       })
    (fun a -> R.assert_int_eq ctx "2" 2 (Array.length a));
  err_code ctx "hyd_row wire Null" Error.Sql_unexpected_null
    (Sql.hydrate_row sh_pg_def
       { V.Row.columns = [| "items" |]; values = [| V.Null |] });
  List.iter
    (fun bad_cell ->
      err_code ctx "hyd_row wire mismatch" Error.Sql_type_mismatch
        (Sql.hydrate_row sh_pg_def
           { V.Row.columns = [| "items" |]; values = [| bad_cell |] }))
    [
      V.Bool true;
      V.Int32 1l;
      V.Int64 1L;
      V.Uint64 (Int128.Uint64.of_bits 1L);
      V.Int128 (Int128.of_int 1);
      V.Float 1.0;
      V.Decimal Decimal.one;
      V.Blob (Bytes.of_string "x");
    ];

  let sh_json_wire =
    Sql.Shape.scalar_wire_array ~encoding:Sql.Json_array Scalar.string
  in
  ok ctx "dehyd json wire" (Sql.dehydrate sh_json_wire [| "u"; "v" |])
    (fun rs ->
      ok ctx "hyd json wire" (Sql.hydrate sh_json_wire rs) (fun a ->
          R.assert_string_eq ctx "v" "v" a.(1)));

  (* WHERE col IN (...) across all 5 dialects + empty policies *)
  List.iter
    (fun dialect ->
      ok ctx "where in"
        (Dml.where_in_scalars_sql ~dialect ~column:"id" Scalar.int
           [| 10; 20; 30 |])
        (fun q ->
          R.assert_int_eq ctx "3 params" 3 (Array.length q.Dml.params);
          R.assert_true ctx "IN non-empty" (String.length q.Dml.sql > 5)))
    [ D.Sqlite; D.Postgres; D.Mysql; D.Db2; D.Odbc ];
  ok ctx "where in empty allow"
    (Dml.where_in_scalars_sql ~allow_empty:true ~dialect:D.Postgres ~column:"id"
       Scalar.int [||])
    (fun q -> R.assert_string_eq ctx "1 = 0" "1 = 0" q.Dml.sql);
  err_code ctx "where in empty reject" Error.Sql_empty_array_in_clause
    (Dml.where_in_scalars_sql ~allow_empty:false ~dialect:D.Postgres
       ~column:"id" Scalar.int [||])

(** Executes all test cases in [test_sql_scalar_and_scalar_array].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "sql_scalar_and_scalar_array"
    [
      {
        R.name = "dialects_and_sql_values";
        fn = test_dialects_and_sql_values;
      };
      { R.name = "sql_scalars_and_arrays"; fn = test_sql_scalars_and_arrays };
    ]

(** Process entrypoint for [test_sql_scalar_and_scalar_array]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
