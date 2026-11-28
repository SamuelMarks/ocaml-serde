(** Exhaustive unit and property suite for {!Ocaml_serde.Span}, {!Ocaml_serde.Error}, {!Ocaml_serde.Result_syntax}, {!Ocaml_serde.Int128}, {!Ocaml_serde.Decimal}, {!Ocaml_serde.Number}, {!Ocaml_serde.Payload}, and {!Ocaml_serde.Parse_options}. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Span}. *)
module Span = Ocaml_serde.Span

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

(** Alias for {!Ocaml_serde.Result_syntax}. *)
module RS = Ocaml_serde.Result_syntax

(** Alias for {!Ocaml_serde.Int128}. *)
module Int128 = Ocaml_serde.Int128

(** Alias for {!Ocaml_serde.Decimal}. *)
module Decimal = Ocaml_serde.Decimal

(** Alias for {!Ocaml_serde.Number}. *)
module Number = Ocaml_serde.Number

(** Alias for {!Ocaml_serde.Payload}. *)
module Payload = Ocaml_serde.Payload

(** Alias for {!Ocaml_serde.Parse_options}. *)
module Parse_options = Ocaml_serde.Parse_options

(** Alias for {!Ocaml_serde.Raw_ffi}. *)
module Raw_ffi = Ocaml_serde.Raw_ffi

(** Asserts an [Ok] result with {!Error.pp} formatting.
    @param ctx Assertion context.
    @param label Diagnostic label.
    @param res Result under test.
    @param k Continuation invoked on [Ok v].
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

(** Exercises 100% of {!Span}, {!Error}, and {!Result_syntax}.
    @param ctx Assertion context.
    @return [()]. *)
let test_span_error_and_result_syntax ctx =
  let s0 = Span.dummy in
  let s1 = Span.make ~line:2 ~column:5 ~byte_offset:14 () in
  let s2 = Span.make ~source:"a.json" ~line:2 ~column:6 ~byte_offset:15 () in
  let s3 = Span.make ~source:"a.json" ~line:3 ~column:1 ~byte_offset:20 () in
  let s4 = Span.make ~source:"a.json" ~line:3 ~column:1 ~byte_offset:21 () in
  R.assert_true ctx "span equal self" (Span.equal s2 s2);
  R.assert_false ctx "span diff" (Span.equal s1 s2);
  R.assert_true ctx "span cmp source" (Span.compare s1 s2 < 0);
  R.assert_true ctx "span cmp line" (Span.compare s2 s3 < 0);
  R.assert_true ctx "span cmp col"
    (Span.compare s2 (Span.make ~source:"a.json" ~line:2 ~column:9 ~byte_offset:15 ()) < 0);
  R.assert_true ctx "span cmp offset" (Span.compare s3 s4 < 0);
  R.assert_int_eq ctx "span cmp eq" 0 (Span.compare s0 Span.dummy);
  R.assert_true ctx "span to_string"
    (String.starts_with ~prefix:"a.json:2:6" (Span.to_string s2));
  R.assert_string_eq ctx "span pp" (Span.to_string s1)
    (Format.asprintf "%a" Span.pp s1);

  let loc_pod : Raw_ffi.ocaml_serde_loc_pod =
    { Raw_ffi.loc_line = 4L; loc_column = 7L; loc_byte_offset = 33L }
  in
  let sp_loc = Span.of_loc_pod loc_pod in
  let sp_loc_src = Span.of_loc_pod ~source:"doc.json" loc_pod in
  R.assert_int_eq ctx "loc_pod line" 4 sp_loc.Span.line;
  R.assert_string_eq ctx "loc_pod src" "doc.json" sp_loc_src.Span.source;

  let perr_zero : Raw_ffi.ocaml_serde_parse_err_pod =
    { Raw_ffi.pe_line = 0L; pe_column = 0L; pe_byte_offset = 0L }
  in
  let perr_pos : Raw_ffi.ocaml_serde_parse_err_pod =
    { Raw_ffi.pe_line = 3L; pe_column = 8L; pe_byte_offset = 19L }
  in
  R.assert_true ctx "perr zero none"
    (Option.is_none (Span.of_parse_err_pod perr_zero));
  R.assert_true ctx "perr pos some"
    (Option.is_some (Span.of_parse_err_pod ~source:"f.json" perr_pos));

  let all_codes : Error.code list =
    [
      Error.Memory;
      Error.Invalid_argument;
      Error.Io;
      Error.System;
      Error.Not_found;
      Error.Parse;
      Error.Not_supported;
      Error.Type_mismatch;
      Error.Missing_field;
      Error.Unknown_field;
      Error.Unknown_variant;
      Error.Skipped_variant;
      Error.Out_of_bounds;
      Error.Numeric_overflow;
      Error.Constraint_violation;
      Error.Duplicate_key;
      Error.Max_depth;
      Error.Schema_validation;
      Error.Patch_test_failed;
      Error.Sql_syntax;
      Error.Sql_type_mismatch;
      Error.Sql_expected_single_row;
      Error.Sql_unexpected_null;
      Error.Sql_empty_array_in_clause;
      Error.Closed_handle;
      Error.Invalidated_handle;
      Error.Borrowed_immutable;
      Error.Buffer_too_small;
    ]
  in
  List.iter
    (fun c ->
      R.assert_true ctx "code_equal" (Error.code_equal c c);
      R.assert_true ctx "code_to_string non-empty"
        (String.length (Error.code_to_string c) > 0);
      let e = Error.make c "msg" in
      let _ = Error.is_not_found e in
      let _ = Error.is_validation_error e in
      ())
    all_codes;

  for code_int = 0 to 30 do
    let e1 = Error.of_c_code code_int in
    let e2 = Error.of_c_code ~span:s2 ~detail:"ctx" code_int in
    let e3 = Error.of_c_code ~detail:"" code_int in
    R.assert_true ctx "of_c_code msg" (String.length e1.Error.message > 0);
    R.assert_true ctx "of_c_code detail" (String.length e2.Error.message > 0);
    R.assert_string_eq ctx "of_c_code empty detail" e1.Error.message
      e3.Error.message
  done;

  ok ctx "lift_ffi ok" (Error.lift_ffi (Ok 42)) (fun v ->
      R.assert_int_eq ctx "lift 42" 42 v);
  err_code ctx "lift_ffi err" Error.Parse
    (Error.lift_ffi ~span:s2 ~detail:"bad" (Error 6));

  let base_e = Error.make Error.Missing_field "need id" in
  let field_first_e = Error.with_field "leaf_f" base_e in
  R.assert_string_eq ctx "with_field sets leaf" "leaf_f"
    (Option.value ~default:"" field_first_e.Error.column_or_field);
  let rich_e =
    base_e
    |> Error.with_column "col_id"
    |> Error.with_column "ignored_second_col"
    |> Error.with_index 2
    |> Error.with_field "users"
    |> Error.with_field "a.b"
    |> Error.with_span s2
    |> Error.with_span s3
  in
  R.assert_string_eq ctx "col preserved" "col_id"
    (Option.value ~default:"" rich_e.Error.column_or_field);
  R.assert_true ctx "span preserved"
    (Option.equal Span.equal (Some s2) rich_e.Error.span);
  R.assert_string_eq ctx "empty path" "$" (Error.format_path []);
  R.assert_true ctx "rich format_path"
    (String.starts_with ~prefix:"$" (Error.format_path rich_e.Error.path));
  R.assert_true ctx "error to_string rich"
    (String.length (Error.to_string rich_e) > 10);
  R.assert_true ctx "error to_string plain"
    (String.length (Error.to_string base_e) > 5);
  R.assert_string_eq ctx "error pp" (Error.to_string rich_e)
    (Format.asprintf "%a" Error.pp rich_e);
  R.assert_true ctx "error equal" (Error.equal rich_e rich_e);
  R.assert_false ctx "error diff" (Error.equal base_e rich_e);
  R.assert_true ctx "is_not_found missing" (Error.is_not_found base_e);
  R.assert_true ctx "is_not_found nf"
    (Error.is_not_found (Error.make Error.Not_found "nf"));
  R.assert_false ctx "is_not_found parse"
    (Error.is_not_found (Error.make Error.Parse "p"));
  R.assert_true ctx "is_validation"
    (Error.is_validation_error (Error.make Error.Constraint_violation "cv"));
  R.assert_false ctx "not is_validation"
    (Error.is_validation_error (Error.make Error.Io "io"));

  let open RS in
  let prod_ok =
    let+ a = return 10 and+ b = return 32 in
    a + b
  in
  ok ctx "and+ ok" prod_ok (fun s -> R.assert_int_eq ctx "sum" 42 s);
  err_code ctx "and+ err1" Error.Parse
    (let+ a = fail Error.Parse "e1" and+ b = return 1 in
     a + b);
  err_code ctx "and+ err2" Error.Io
    (let+ a = return 1 and+ b = fail Error.Io "e2" in
     a + b);
  ok ctx "guard true"
    (guard true (fun () -> Error.make Error.Parse "never"))
    (fun () -> ());
  err_code ctx "guard false" Error.Invalid_argument
    (guard false (fun () -> Error.make Error.Invalid_argument "bad"));
  ok ctx "map_list ok" (map_list (fun x -> return (x + 1)) [ 1; 2; 3 ])
    (fun xs -> R.assert_int_eq ctx "len" 3 (List.length xs));
  err_code ctx "map_list err" Error.Parse
    (map_list
       (fun x -> if Int.equal x 2 then fail Error.Parse "x" else return x)
       [ 1; 2; 3 ]);
  ok ctx "map_array empty" (map_array return [||]) (fun a ->
      R.assert_int_eq ctx "empty" 0 (Array.length a));
  ok ctx "map_array ok" (map_array (fun x -> return (x * 2)) [| 2; 3 |])
    (fun a -> R.assert_int_eq ctx "a1" 6 a.(1));
  err_code ctx "map_array err" Error.Out_of_bounds
    (map_array
       (fun x ->
         if Int.equal x 3 then fail Error.Out_of_bounds "oob" else return x)
       [| 2; 3 |]);
  ok ctx "mapi_array empty" (mapi_array (fun i x -> return (i + x)) [||])
    (fun a -> R.assert_int_eq ctx "empty" 0 (Array.length a));
  ok ctx "mapi_array ok" (mapi_array (fun i x -> return (i + x)) [| 10; 20 |])
    (fun a -> R.assert_int_eq ctx "a1" 21 a.(1));
  err_code ctx "mapi_array err" Error.Parse
    (mapi_array
       (fun i _ -> if Int.equal i 1 then fail Error.Parse "p" else return 0)
       [| 10; 20 |]);
  ok ctx "iter_array ok" (iter_array (fun _ -> return ()) [| 1; 2 |])
    (fun () -> ());
  err_code ctx "iter_array err" Error.Io
    (iter_array
       (fun x -> if Int.equal x 2 then fail Error.Io "io" else return ())
       [| 1; 2 |]);
  ok ctx "fold_left_m ok"
    (fold_left_m (fun acc x -> return (acc + x)) 0 [ 1; 2; 3 ])
    (fun v -> R.assert_int_eq ctx "fold 6" 6 v);
  err_code ctx "fold_left_m err" Error.Parse
    (fold_left_m
       (fun acc x ->
         if Int.equal x 2 then fail Error.Parse "f" else return (acc + x))
       0 [ 1; 2; 3 ]);
  ok ctx "protect ok+ok"
    (protect ~finally:(fun () -> return ()) (fun () -> return 9))
    (fun v -> R.assert_int_eq ctx "9" 9 v);
  err_code ctx "protect ok+err" Error.Closed_handle
    (protect
       ~finally:(fun () -> fail Error.Closed_handle "close")
       (fun () -> return 9));
  err_code ctx "protect err+err" Error.Parse
    (protect
       ~finally:(fun () -> fail Error.Closed_handle "close")
       (fun () -> fail Error.Parse "body"))

(** Exercises 100% of {!Int128.Uint64}, {!Int128.Uint128}, and {!Int128}.
    @param ctx Assertion context.
    @return [()]. *)
let test_fixed_integers ctx =
  let module U64 = Int128.Uint64 in
  let module U128 = Int128.Uint128 in
  R.assert_int64_eq ctx "u64 bits" (-1L) (U64.to_bits (U64.of_bits (-1L)));
  ok ctx "u64 of_int 7" (U64.of_int 7) (fun u ->
      ok ctx "u64 to_int" (U64.to_int u) (fun i ->
          R.assert_int_eq ctx "7" 7 i);
      ok ctx "u64 to_int64" (U64.to_int64 u) (fun i64 ->
          R.assert_int64_eq ctx "7L" 7L i64));
  err_code ctx "u64 of_int neg" Error.Numeric_overflow (U64.of_int (-1));
  err_code ctx "u64 of_int64 neg" Error.Numeric_overflow (U64.of_int64 (-5L));
  ok ctx "u64 of_int64 pos" (U64.of_int64 99L) (fun u ->
      R.assert_string_eq ctx "99" "99" (U64.to_string u));
  err_code ctx "u64 max to_int" Error.Numeric_overflow (U64.to_int U64.max_int);
  err_code ctx "u64 max to_int64" Error.Numeric_overflow
    (U64.to_int64 U64.max_int);
  R.assert_string_eq ctx "u64 zero str" "0" (U64.to_string U64.zero);
  R.assert_string_eq ctx "u64 max str" "18446744073709551615"
    (U64.to_string U64.max_int);
  ok ctx "u64 parse +max" (U64.of_string "+18446744073709551615") (fun u ->
      R.assert_true ctx "u64 eq max" (U64.equal u U64.max_int));
  err_code ctx "u64 parse empty" Error.Parse (U64.of_string "");
  err_code ctx "u64 parse neg" Error.Numeric_overflow (U64.of_string "-1");
  err_code ctx "u64 parse plus only" Error.Parse (U64.of_string "+");
  err_code ctx "u64 parse bad ch" Error.Parse (U64.of_string "12a");
  err_code ctx "u64 parse overflow mul" Error.Numeric_overflow
    (U64.of_string "99999999999999999999");
  err_code ctx "u64 parse overflow add" Error.Numeric_overflow
    (U64.of_string "18446744073709551616");
  R.assert_true ctx "u64 cmp" (U64.compare U64.zero U64.max_int < 0);
  R.assert_string_eq ctx "u64 pp" "0" (Format.asprintf "%a" U64.pp U64.zero);

  let u128_z = U128.of_uint64 U64.zero in
  ok ctx "u128 to_u64" (U128.to_uint64 u128_z) (fun u ->
      R.assert_true ctx "zero" (U64.equal u U64.zero));
  err_code ctx "u128 max to_u64" Error.Numeric_overflow
    (U128.to_uint64 U128.max_int);
  let u128_pod = U128.to_pod U128.max_int in
  R.assert_true ctx "u128 pod roundtrip"
    (U128.equal U128.max_int (U128.of_pod u128_pod));
  R.assert_string_eq ctx "u128 zero" "0" (U128.to_string U128.zero);
  let u128_max_s = U128.to_string U128.max_int in
  R.assert_string_eq ctx "u128 max s"
    "340282366920938463463374607431768211455" u128_max_s;
  ok ctx "u128 parse +max" (U128.of_string ("+" ^ u128_max_s)) (fun u ->
      R.assert_true ctx "eq max" (U128.equal u U128.max_int));
  err_code ctx "u128 empty" Error.Parse (U128.of_string "");
  err_code ctx "u128 neg" Error.Numeric_overflow (U128.of_string "-1");
  err_code ctx "u128 +" Error.Parse (U128.of_string "+");
  err_code ctx "u128 alpha" Error.Parse (U128.of_string "1x");
  err_code ctx "u128 ovf" Error.Numeric_overflow
    (U128.of_string "340282366920938463463374607431768211456");
  err_code ctx "u128 huge ovf" Error.Numeric_overflow
    (U128.of_string "9999999999999999999999999999999999999999");
  R.assert_true ctx "u128 cmp high" (U128.compare U128.zero U128.max_int < 0);
  R.assert_true ctx "u128 cmp low"
    (U128.compare U128.zero { U128.low = 1L; high = 0L } < 0);
  R.assert_int_eq ctx "u128 cmp eq" 0 (U128.compare U128.zero U128.zero);
  R.assert_string_eq ctx "u128 pp" "0" (Format.asprintf "%a" U128.pp U128.zero);

  let i_neg = Int128.of_int (-42) in
  let i_pos = Int128.of_int 42 in
  ok ctx "i128 neg to_i64" (Int128.to_int64 i_neg) (fun v ->
      R.assert_int64_eq ctx "-42" (-42L) v);
  ok ctx "i128 pos to_i64" (Int128.to_int64 i_pos) (fun v ->
      R.assert_int64_eq ctx "42" 42L v);
  err_code ctx "i128 max to_i64" Error.Numeric_overflow
    (Int128.to_int64 Int128.max_int);
  err_code ctx "i128 min to_i64" Error.Numeric_overflow
    (Int128.to_int64 Int128.min_int);
  err_code ctx "i128 high0 msb to_i64" Error.Numeric_overflow
    (Int128.to_int64 { Int128.low = -1L; high = 0L });
  err_code ctx "i128 high-1 poslow to_i64" Error.Numeric_overflow
    (Int128.to_int64 { Int128.low = 5L; high = -1L });
  R.assert_true ctx "i128 pod"
    (Int128.equal Int128.min_int (Int128.of_pod (Int128.to_pod Int128.min_int)));
  let min_s = Int128.to_string Int128.min_int in
  let max_s = Int128.to_string Int128.max_int in
  ok ctx "i128 min roundtrip" (Int128.of_string min_s) (fun v ->
      R.assert_true ctx "eq min" (Int128.equal v Int128.min_int));
  ok ctx "i128 +max roundtrip" (Int128.of_string ("+" ^ max_s)) (fun v ->
      R.assert_true ctx "eq max" (Int128.equal v Int128.max_int));
  ok ctx "i128 -0" (Int128.of_string "-0") (fun v ->
      R.assert_true ctx "eq zero" (Int128.equal v Int128.zero));
  ok ctx "i128 -10" (Int128.of_string "-10") (fun v ->
      R.assert_string_eq ctx "-10" "-10" (Int128.to_string v));
  err_code ctx "i128 empty" Error.Parse (Int128.of_string "");
  err_code ctx "i128 -" Error.Parse (Int128.of_string "-");
  err_code ctx "i128 pos ovf" Error.Numeric_overflow
    (Int128.of_string "170141183460469231731687303715884105728");
  err_code ctx "i128 neg ovf" Error.Numeric_overflow
    (Int128.of_string "-170141183460469231731687303715884105729");
  R.assert_true ctx "i128 cmp signed" (Int128.compare i_neg i_pos < 0);
  R.assert_true ctx "i128 cmp low"
    (Int128.compare Int128.zero i_pos < 0);
  R.assert_string_eq ctx "i128 pp" "42" (Format.asprintf "%a" Int128.pp i_pos)

(** Exercises 100% of {!Decimal}, {!Number}, {!Payload}, and {!Parse_options}.
    @param ctx Assertion context.
    @return [()]. *)
let test_decimal_number_payload_options ctx =
  R.assert_true ctx "dec zero" (Decimal.is_zero Decimal.zero);
  R.assert_false ctx "dec one not zero" (Decimal.is_zero Decimal.one);
  R.assert_false ctx "dec nan not zero" (Decimal.is_zero Decimal.nan);
  R.assert_string_eq ctx "dec nan str" "NaN" (Decimal.to_string Decimal.nan);
  R.assert_true ctx "dec nan float" (Float.is_nan (Decimal.to_float Decimal.nan));
  let d_zero64 = Decimal.of_int64 0L in
  R.assert_true ctx "dec of_int64 0L" (Decimal.is_zero d_zero64);
  let d_i = Decimal.of_int (-123) in
  let d_z0 = Decimal.of_int 0 in
  R.assert_true ctx "dec of_int 0" (Decimal.is_zero d_z0);
  let d_limb1 = Decimal.of_int64 5_000_000_000L in
  R.assert_string_eq ctx "dec limb1" "5000000000" (Decimal.to_string d_limb1);
  ok ctx "dec limb3" (Decimal.of_string "123456789012345678901234567890")
    (fun d30 ->
      R.assert_string_eq ctx "d30 str" "123456789012345678901234567890"
        (Decimal.to_string d30);
      err_code ctx "d30 to_i64 ovf" Error.Numeric_overflow
        (Decimal.to_int64 d30);
      ok ctx "d30 num to_i128" (Number.to_int128 (Number.Decimal d30))
        (fun i128 ->
          R.assert_string_eq ctx "d30 i128" "123456789012345678901234567890"
            (Int128.to_string i128)));
  let d_min64 = Decimal.of_int64 Int64.min_int in
  ok ctx "dec i64 min" (Decimal.to_int64 d_min64) (fun v ->
      R.assert_int64_eq ctx "min64" Int64.min_int v);
  ok ctx "dec i64 pos" (Decimal.to_int64 (Decimal.of_int 45)) (fun v ->
      R.assert_int64_eq ctx "45" 45L v);
  err_code ctx "dec nan to_i64" Error.Numeric_overflow
    (Decimal.to_int64 Decimal.nan);
  ok ctx "dec 12 digits" (Decimal.of_string "123456789012") (fun d12 ->
      R.assert_string_eq ctx "d12" "123456789012" (Decimal.to_string d12));
  ok ctx "dec 22 digits" (Decimal.of_string "1234567890123456789012")
    (fun d22 ->
      R.assert_string_eq ctx "d22" "1234567890123456789012"
        (Decimal.to_string d22);
      err_code ctx "d22 to_int64 ovf" Error.Numeric_overflow
        (Decimal.to_int64 d22));
  ok ctx "dec 30 digits" (Decimal.of_string "123456789012345678901234567890")
    (fun d30 ->
      R.assert_string_eq ctx "d30" "123456789012345678901234567890"
        (Decimal.to_string d30));
  ok ctx "dec 1e2" (Decimal.of_string "1e2") (fun de2 ->
      R.assert_string_eq ctx "100" "100" (Decimal.to_string de2));
  err_code ctx "dec 1e" Error.Parse (Decimal.of_string "1e");
  err_code ctx "dec 1e1x" Error.Parse (Decimal.of_string "1e1x");
  err_code ctx "dec 1e40" Error.Numeric_overflow (Decimal.of_string "1e40");
  ok ctx "dec scaled 10.00 to_i64" (Decimal.of_string "10.00") (fun d ->
      ok ctx "10.00 -> 10L" (Decimal.to_int64 d) (fun v ->
          R.assert_int64_eq ctx "10L" 10L v));
  ok ctx "dec frac 10.25" (Decimal.of_string "10.25") (fun d ->
      err_code ctx "frac to_i64" Error.Numeric_overflow (Decimal.to_int64 d);
      R.assert_float_approx ctx "10.25 float" 10.25 (Decimal.to_float d));
  ok ctx "dec sub-1 -0.005" (Decimal.of_string "-0.005") (fun d ->
      R.assert_string_eq ctx "-0.005" "-0.005" (Decimal.to_string d));
  ok ctx "dec sci pos exp" (Decimal.of_string "+1.25e2") (fun d ->
      R.assert_string_eq ctx "125" "125" (Decimal.to_string d));
  ok ctx "dec sci trailing zeros" (Decimal.of_string "1e3") (fun d ->
      R.assert_string_eq ctx "1000" "1000" (Decimal.to_string d));
  err_code ctx "dec sci zeros > 38" Error.Numeric_overflow
    (Decimal.of_string "1e50");
  ok ctx "dec sci neg exp" (Decimal.of_string "125E-2") (fun d ->
      R.assert_string_eq ctx "1.25" "1.25" (Decimal.to_string d));
  ok ctx "dec -0.00" (Decimal.of_string "-0.00") (fun d ->
      R.assert_true ctx "is_zero" (Decimal.is_zero d);
      R.assert_false ctx "neg false" d.Decimal.negative);
  ok ctx "dec allow_nan" (Decimal.of_string ~allow_nan:true " nan ") (fun d ->
      R.assert_true ctx "is_nan" d.Decimal.is_nan);
  err_code ctx "dec disallow nan" Error.Numeric_overflow
    (Decimal.of_string "NaN");
  err_code ctx "dec empty" Error.Parse (Decimal.of_string "   ");
  err_code ctx "dec sign only" Error.Parse (Decimal.of_string "-");
  err_code ctx "dec dot only" Error.Parse (Decimal.of_string ".");
  err_code ctx "dec incomplete exp" Error.Parse (Decimal.of_string "1e");
  err_code ctx "dec bad exp" Error.Parse (Decimal.of_string "1e+");
  err_code ctx "dec bad exp char" Error.Parse (Decimal.of_string "1e2a");
  err_code ctx "dec trailing junk" Error.Parse (Decimal.of_string "1.2x");
  err_code ctx "dec exp overflow" Error.Numeric_overflow
    (Decimal.of_string "1e999999");
  err_code ctx "dec scale > 38" Error.Numeric_overflow
    (Decimal.of_string "1e-40");
  err_code ctx "dec digits > 36" Error.Numeric_overflow
    (Decimal.of_string "1234567890123456789012345678901234567");
  ok ctx "dec of_float" (Decimal.of_float (-3.5)) (fun d ->
      R.assert_float_approx ctx "-3.5" (-3.5) (Decimal.to_float d));
  err_code ctx "dec of_float nan" Error.Numeric_overflow
    (Decimal.of_float Float.nan);
  err_code ctx "dec of_float inf" Error.Numeric_overflow
    (Decimal.of_float Float.infinity);
  let pod_ok = Decimal.to_pod d_i in
  ok ctx "dec of_pod" (Decimal.of_pod pod_ok) (fun d ->
      R.assert_true ctx "dec eq" (Decimal.equal d d_i));
  let pod_nan = Decimal.to_pod Decimal.nan in
  ok ctx "dec of_pod nan" (Decimal.of_pod pod_nan) (fun d ->
      R.assert_true ctx "dec eq nan" (Decimal.equal d Decimal.nan));
  err_code ctx "dec neg scale pod" Error.Invalid_argument
    (Decimal.of_pod { pod_ok with Raw_ffi.dec_scale = -1l });
  err_code ctx "dec bad scale pod" Error.Invalid_argument
    (Decimal.of_pod { pod_ok with Raw_ffi.dec_scale = 99l });
  ok ctx "dec neg zero pod"
    (Decimal.of_pod
       {
         Raw_ffi.dec_limbs = [| 0L; 0L; 0L; 0L |];
         dec_scale = 0l;
         dec_sign = 1l;
         dec_is_nan = 0l;
       })
    (fun dz -> R.assert_false ctx "neg zero canonicalized" dz.Decimal.negative);
  err_code ctx "dec bad limb pod" Error.Invalid_argument
    (Decimal.of_pod { pod_ok with Raw_ffi.dec_limbs = [| -1L; 0L; 0L; 0L |] });
  err_code ctx "dec short limbs pod" Error.Invalid_argument
    (Decimal.of_pod { pod_ok with Raw_ffi.dec_limbs = [| 0L |] });
  R.assert_int_eq ctx "dec cmp nan nan" 0
    (Decimal.compare Decimal.nan Decimal.nan);
  R.assert_int_eq ctx "dec cmp zero zero" 0
    (Decimal.compare Decimal.zero Decimal.zero);
  R.assert_true ctx "dec cmp zero nan"
    (Decimal.compare Decimal.zero Decimal.nan < 0);
  R.assert_true ctx "dec cmp nan zero"
    (Decimal.compare Decimal.nan Decimal.zero > 0);
  R.assert_true ctx "dec cmp neg pos" (Decimal.compare d_i Decimal.one < 0);
  R.assert_true ctx "dec cmp pos neg" (Decimal.compare Decimal.one d_i > 0);
  R.assert_true ctx "dec cmp diff len"
    (Decimal.compare (Decimal.of_int 5) (Decimal.of_int 12) < 0);
  ok ctx "dec 0.01" (Decimal.of_string "0.01") (fun d001 ->
      R.assert_true ctx "0 < 0.01" (Decimal.compare Decimal.zero d001 < 0);
      ok ctx "dec 0.02" (Decimal.of_string "0.02") (fun d002 ->
          R.assert_true ctx "0.01 < 0.02" (Decimal.compare d001 d002 < 0)));
  R.assert_true ctx "dec cmp neg neg"
    (Decimal.compare (Decimal.of_int (-200)) d_i < 0);
  ok ctx "dec 1.0 vs 1.00" (Decimal.of_string "1.00") (fun d100 ->
      R.assert_true ctx "0 < 1.00" (Decimal.compare Decimal.zero d100 < 0);
      R.assert_int_eq ctx "1 == 1.00" 0 (Decimal.compare Decimal.one d100);
      R.assert_false ctx "exact equal differs on scale"
        (Decimal.equal Decimal.one d100));
  R.assert_string_eq ctx "dec pp" "-123" (Format.asprintf "%a" Decimal.pp d_i);

  (* Number *)
  let n_int = Number.of_int 12 in
  let n_i64 = Number.of_int64 (-9000000000L) in
  let n_u64 = Number.of_uint64 Int128.Uint64.max_int in
  let n_i128 = Number.of_int128 Int128.min_int in
  let n_u128 = Number.of_uint128 Int128.Uint128.max_int in
  ok ctx "num float ok" (Number.of_float 2.5) (fun nf ->
      ok ctx "num int float" (Number.of_float 8.0) (fun nf_int ->
          ok ctx "nf_int to_i64" (Number.to_int64 nf_int) (fun v ->
              R.assert_int64_eq ctx "8L" 8L v);
          ok ctx "nf_int to_u64" (Number.to_uint64 nf_int) (fun _ -> ());
          ok ctx "nf_int to_i128" (Number.to_int128 nf_int) (fun _ -> ());
          ok ctx "nf_int to_u128" (Number.to_uint128 nf_int) (fun _ -> ()));
      err_code ctx "nf frac to_i64" Error.Numeric_overflow (Number.to_int64 nf);
      err_code ctx "nf frac to_u64" Error.Numeric_overflow (Number.to_uint64 nf);
      err_code ctx "nf frac to_i128" Error.Numeric_overflow (Number.to_int128 nf);
      err_code ctx "nf frac to_u128" Error.Numeric_overflow (Number.to_uint128 nf);
      ok ctx "nf to_float" (Number.to_float nf) (fun f ->
          R.assert_float_approx ctx "2.5" 2.5 f);
      ok ctx "nf to_dec" (Number.to_decimal nf) (fun _ -> ()));
  err_code ctx "num float nan" Error.Numeric_overflow (Number.of_float Float.nan);
  err_code ctx "num dec nan" Error.Numeric_overflow
    (Number.of_decimal Decimal.nan);
  ok ctx "num dec ok" (Number.of_decimal Decimal.one) (fun nd ->
      ok ctx "nd to_int" (Number.to_int nd) (fun i ->
          R.assert_int_eq ctx "1" 1 i);
      ok ctx "nd to_u64" (Number.to_uint64 nd) (fun _ -> ());
      ok ctx "nd to_i128" (Number.to_int128 nd) (fun _ -> ());
      ok ctx "nd to_u128" (Number.to_uint128 nd) (fun _ -> ());
      ok ctx "nd to_float" (Number.to_float nd) (fun _ -> ());
      ok ctx "nd to_dec" (Number.to_decimal nd) (fun _ -> ()));

  List.iter
    (fun valid_lex ->
      R.assert_true ctx valid_lex (Number.is_valid_json_lexeme valid_lex))
    [ "0"; "-0"; "42"; "-12.34"; "0.5e+10"; "9E-3" ];
  List.iter
    (fun bad_lex ->
      R.assert_false ctx bad_lex (Number.is_valid_json_lexeme bad_lex))
    [
      "";
      "-";
      "01";
      "-01";
      "1.";
      "1.a";
      ".5";
      "1e";
      "1ea";
      "1e+";
      "1e+a";
      "1e1a";
      "1.2.3";
      "+5";
    ];

  ok ctx "float 0 lexeme" (Number.to_lexeme (Number.Float 0.0)) (fun s ->
      R.assert_string_eq ctx "0" "0" s);
  ok ctx "float -0 lexeme" (Number.to_lexeme (Number.Float (-0.0))) (fun s ->
      R.assert_string_eq ctx "-0 -> 0" "0" s);
  err_code ctx "i64 max to_int" Error.Numeric_overflow
    (Number.to_int (Number.of_int64 Int64.max_int));
  err_code ctx "i64 min to_int" Error.Numeric_overflow
    (Number.to_int (Number.of_int64 Int64.min_int));
  err_code ctx "dec nan to_i128" Error.Numeric_overflow
    (Number.to_int128 (Number.Decimal Decimal.nan));
  ok ctx "big frac dec" (Decimal.of_string "123456789012345678901.5")
    (fun bfd ->
      err_code ctx "big frac to_i128" Error.Numeric_overflow
        (Number.to_int128 (Number.Decimal bfd)));
  ok ctx "big int dec" (Decimal.of_string "1234567890123456789012345")
    (fun bid ->
      ok ctx "big int dec to_i128" (Number.to_int128 (Number.Decimal bid))
        (fun _ -> ()));
  err_code ctx "dec nan to_u128" Error.Numeric_overflow
    (Number.to_uint128 (Number.Decimal Decimal.nan));
  err_code ctx "dec neg to_u128" Error.Numeric_overflow
    (Number.to_uint128 (Number.Decimal (Decimal.of_int (-1))));
  ok ctx "dec zero to_u128" (Number.to_uint128 (Number.Decimal Decimal.zero))
    (fun _ -> ());
  err_code ctx "float nan to_float" Error.Numeric_overflow
    (Number.to_float (Number.Float Float.nan));
  err_code ctx "dec nan to_float" Error.Numeric_overflow
    (Number.to_float (Number.Decimal Decimal.nan));
  err_code ctx "bad lex to_float" Error.Parse
    (Number.to_float (Number.Raw_lexeme "bad"));
  err_code ctx "dec nan to_decimal" Error.Numeric_overflow
    (Number.to_decimal (Number.Decimal Decimal.nan));
  err_code ctx "bad lex to_decimal" Error.Parse
    (Number.to_decimal (Number.Raw_lexeme "bad"));
  R.assert_false ctx "eq ok vs nan"
    (Number.equal n_int (Number.Float Float.nan));
  R.assert_false ctx "eq huge vs nan"
    (Number.equal (Number.Raw_lexeme "1e500") (Number.Float Float.nan));
  R.assert_true ctx "eq huge vs huge"
    (Number.equal (Number.Raw_lexeme "1e500") (Number.Raw_lexeme "1e500"));

  ok ctx "of_lexeme" (Number.of_lexeme "123") (fun nl ->
      ok ctx "lex to_i64" (Number.to_int64 nl) (fun v ->
          R.assert_int64_eq ctx "123L" 123L v);
      ok ctx "lex to_u64" (Number.to_uint64 nl) (fun _ -> ());
      ok ctx "lex to_i128" (Number.to_int128 nl) (fun _ -> ());
      ok ctx "lex to_u128" (Number.to_uint128 nl) (fun _ -> ());
      ok ctx "lex to_float" (Number.to_float nl) (fun _ -> ());
      ok ctx "lex to_dec" (Number.to_decimal nl) (fun _ -> ());
      R.assert_true ctx "num equal int vs lex" (Number.equal n_int (Number.of_int 12)));
  err_code ctx "of_lexeme bad" Error.Parse (Number.of_lexeme "+12");

  (* Direct unvalidated constructors to exercise defensive error branches *)
  err_code ctx "bad raw float lex" Error.Numeric_overflow
    (Number.to_lexeme (Number.Float Float.nan));
  err_code ctx "bad raw dec lex" Error.Numeric_overflow
    (Number.to_lexeme (Number.Decimal Decimal.nan));
  err_code ctx "bad raw lexeme" Error.Parse
    (Number.to_lexeme (Number.Raw_lexeme "bad"));
  R.assert_string_eq ctx "pp bad num" "<invalid-number>"
    (Format.asprintf "%a" Number.pp (Number.Float Float.nan));
  R.assert_false ctx "eq bad num"
    (Number.equal (Number.Float Float.nan) n_int);

  List.iter
    (fun num ->
      let _ = Number.to_int num in
      let _ = Number.to_int64 num in
      let _ = Number.to_uint64 num in
      let _ = Number.to_int128 num in
      let _ = Number.to_uint128 num in
      let _ = Number.to_float num in
      let _ = Number.to_decimal num in
      let _ = Format.asprintf "%a" Number.pp num in
      ())
    [
      n_int;
      Number.of_int (-3);
      n_i64;
      Number.of_int64 5L;
      n_u64;
      Number.of_uint64 Int128.Uint64.zero;
      n_i128;
      Number.of_int128 (Int128.of_int 7);
      n_u128;
      Number.of_uint128 Int128.Uint128.zero;
      Number.Float 1e308;
      Number.Float (-5.0);
      Number.Raw_lexeme "1e500";
    ];

  (* Payload *)
  let p_full_s = Payload.of_string "hello" in
  R.assert_int_eq ctx "p len" 5 (Payload.length p_full_s);
  R.assert_string_eq ctx "p str fastpath" "hello" (Payload.to_string p_full_s);
  R.assert_bytes_eq ctx "p bytes" (Bytes.of_string "hello")
    (Payload.to_bytes p_full_s);
  ok ctx "str slice" (Payload.of_string_slice ~pos:1 ~len:3 "hello") (fun ps ->
      R.assert_string_eq ctx "ell" "ell" (Payload.to_string ps));
  err_code ctx "str slice oob" Error.Out_of_bounds
    (Payload.of_string_slice ~pos:4 ~len:3 "hello");

  let b_src = Bytes.of_string "world" in
  let p_b = Payload.of_bytes b_src in
  R.assert_int_eq ctx "pb len" 5 (Payload.length p_b);
  ok ctx "bytes slice" (Payload.of_bytes_slice ~pos:1 ~len:3 b_src) (fun pb ->
      R.assert_string_eq ctx "orl" "orl" (Payload.to_string pb);
      R.assert_bytes_eq ctx "orl b" (Bytes.of_string "orl")
        (Payload.to_bytes pb));
  err_code ctx "bytes slice oob" Error.Out_of_bounds
    (Payload.of_bytes_slice ~pos:(-1) ~len:1 b_src);

  err_code ctx "create_bs neg" Error.Invalid_argument
    (Payload.create_bigstring (-1));
  ok ctx "create_bs 4" (Payload.create_bigstring 4) (fun bs4 ->
      R.assert_int_eq ctx "bs4 dim" 4 (Bigarray.Array1.dim bs4));
  let bs = Payload.bigstring_of_string "a\x00bc" in
  let p_bs = Payload.of_bigstring bs in
  R.assert_int_eq ctx "pbs len" 4 (Payload.length p_bs);
  R.assert_string_eq ctx "pbs str" "a\x00bc" (Payload.to_string p_bs);
  ok ctx "bs slice" (Payload.of_bigstring_slice ~pos:1 ~len:2 bs) (fun pbs ->
      R.assert_bytes_eq ctx "pbs bytes" (Bytes.of_string "\x00b")
        (Payload.to_bytes pbs));
  err_code ctx "bs slice oob" Error.Out_of_bounds
    (Payload.of_bigstring_slice ~pos:3 ~len:3 bs);
  ok ctx "bs_to_str full" (Payload.bigstring_to_string bs) (fun s ->
      R.assert_string_eq ctx "full" "a\x00bc" s);
  err_code ctx "bs_to_str neg pos" Error.Out_of_bounds
    (Payload.bigstring_to_string ~pos:(-1) bs);
  err_code ctx "bs_to_str oob len" Error.Out_of_bounds
    (Payload.bigstring_to_string ~pos:2 ~len:5 bs);

  (* Parse_options *)
  R.assert_true ctx "opts eq"
    (Parse_options.equal Parse_options.strict Parse_options.strict);
  R.assert_false ctx "opts diff"
    (Parse_options.equal Parse_options.strict Parse_options.jsonc);
  R.assert_false ctx "opts unique"
    (Parse_options.equal Parse_options.strict Parse_options.strict_unique_keys);
  ok ctx "opts make defaults" (Parse_options.make ()) (fun def_o ->
      R.assert_true ctx "def == strict"
        (Parse_options.equal def_o Parse_options.strict));
  err_code ctx "opts depth 0" Error.Invalid_argument
    (Parse_options.make ~max_depth:0 ());
  ok ctx "opts make"
    (Parse_options.make ~allow_comments:true ~allow_trailing_commas:true
       ~reject_duplicate_keys:true ~max_depth:16 ())
    (fun o ->
      let pod = Parse_options.to_pod o in
      R.assert_int32_eq ctx "pod comments" 1l pod.Raw_ffi.po_allow_comments;
      R.assert_int32_eq ctx "pod commas" 1l
        pod.Raw_ffi.po_allow_trailing_commas;
      R.assert_int32_eq ctx "pod dup" 1l pod.Raw_ffi.po_reject_duplicate_keys;
      R.assert_int32_eq ctx "pod depth" 16l pod.Raw_ffi.po_max_depth;
      R.assert_true ctx "opts pp"
        (String.length (Format.asprintf "%a" Parse_options.pp o) > 5))

(** Executes all test cases in [test_error_span_numeric].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "error_span_numeric"
    [
      {
        R.name = "span_error_and_result_syntax";
        fn = test_span_error_and_result_syntax;
      };
      { R.name = "fixed_integers"; fn = test_fixed_integers };
      {
        R.name = "decimal_number_payload_options";
        fn = test_decimal_number_payload_options;
      };
    ]

(** Process entrypoint for [test_error_span_numeric]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
