(** Exhaustive unit suite for {!Ocaml_serde.Sql_ddl}, {!Ocaml_serde.Sql_dml}, {!Ocaml_serde.Sql} struct/class/record & array shapes, and {!Ocaml_serde.Sql.Make_driver}. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

(** Alias for {!Ocaml_serde.Int128}. *)
module Int128 = Ocaml_serde.Int128

(** Alias for {!Ocaml_serde.Decimal}. *)
module Decimal = Ocaml_serde.Decimal

(** Alias for {!Ocaml_serde.Json_value}. *)
module J = Ocaml_serde.Json_value

(** Alias for {!Ocaml_serde.Enum}. *)
module Enum = Ocaml_serde.Enum

(** Alias for {!Ocaml_serde.Field_attr}. *)
module FA = Ocaml_serde.Field_attr

(** Alias for {!Ocaml_serde.Scalar}. *)
module Scalar = Ocaml_serde.Scalar

(** Alias for {!Ocaml_serde.Record}. *)
module Record = Ocaml_serde.Record

(** Alias for {!Ocaml_serde.Class_serde}. *)
module CS = Ocaml_serde.Class_serde

(** Alias for {!Ocaml_serde.C_struct}. *)
module C_struct = Ocaml_serde.C_struct

(** Alias for {!Ocaml_serde.Sql}. *)
module Sql = Ocaml_serde.Sql

(** Joined address sub-record hydrated from [addr__city] and [addr__zip] SQL columns. *)
type addr = {
  city : string;  (** City name. *)
  zip : string;  (** Postal code. *)
}

(** Employee record hydrated/dehydrated across all 5 SQL dialects. *)
type employee = {
  id : int64;  (** Employee primary key. *)
  name : string;  (** Full name. *)
  active : bool;  (** Active status. *)
  addr : addr option;  (** Optional joined address sub-record. *)
  tags : string array;  (** Skill tags array. *)
}

(** Record covering all SQL column kinds for DML dehydration and SQL cell hydration. *)
type rich_row = {
  r_b : bool;  (** Boolean column. *)
  r_i32 : int32;  (** 32-bit int column. *)
  r_i64 : int64;  (** 64-bit int column. *)
  r_u64 : Int128.Uint64.t;  (** Unsigned 64-bit int column. *)
  r_i128 : Int128.t;  (** Signed 128-bit int column. *)
  r_u128 : Int128.Uint128.t;  (** Unsigned 128-bit int column. *)
  r_f : float;  (** Float column. *)
  r_dec : Decimal.t;  (** Decimal column. *)
  r_b64 : bytes;  (** Base64 blob column. *)
  r_hex : bytes;  (** Hex blob column. *)
  r_opt_omit : string option;  (** Optional omitted text column. *)
  r_opt_null : string option;  (** Optional explicit-null text column. *)
  r_def : int;  (** Defaulted int column. *)
  r_dunder : string;  (** Field with ["__"] in its own wire name. *)
  r_arr : string array;  (** Scalar array column. *)
  r_json : J.t;  (** Raw JSON column. *)
}

(** Employee OOP class hydrated via {!Sql.Shape.class_} and {!Sql.Shape.class_array}.
    @param i Employee 64-bit ID.
    @param n Employee full name. *)
class emp_cls (i : int64) (n : string) =
  object
    (** Reads employee ID.
        @return 64-bit ID. *)
    method id = i

    (** Reads employee name.
        @return Name string. *)
    method name = n
  end

(** In-memory mock SQL executor used to instantiate {!Sql.Make_driver}. *)
module Mock_exec = struct
  (** Direct synchronous I/O container. *)
  type 'a io = 'a

  (** Active dialect for the mock connection. *)
  let dialect = Sql.Dialect.Postgres

  (** Monadic bind for direct I/O.
      @param m Value.
      @param f Continuation.
      @return [f m]. *)
  let bind m f = f m

  (** Pure lift for direct I/O.
      @param v Value.
      @return [v]. *)
  let return v = v

  (** Last executed SQL statement for assertions. *)
  let last_sql = ref ""

  (** Optional simulated query failure error. *)
  let fail_next : Error.t option ref = ref None

  (** Canned rowset returned by {!query}. *)
  let next_rowset : Sql.Value.rowset ref =
    ref { Sql.Value.Rowset.columns = [| "id" |]; rows = [||] }

  (** Mock parameterized query executor.
      @param sql SQL text.
      @param _params Bind parameters.
      @return [!next_rowset] or [Error e] when [!fail_next] is set. *)
  let query sql _params =
    last_sql := sql;
    match !fail_next with
    | Some e ->
        fail_next := None;
        Error e
    | None -> Ok !next_rowset

  (** Mock parameterized write executor.
      @param sql SQL text.
      @param params Bind parameters.
      @return Parameter count as simulated affected rows. *)
  let execute sql params =
    last_sql := sql;
    Ok (Array.length params)
end

(** Instantiated typed SQL driver over {!Mock_exec}. *)
module Driver = Sql.Make_driver (Mock_exec)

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

(** Builds a 64-column [unit Record.schema] to exercise the [> 62] dirty-bitmask guard in {!Sql.Dml.update_partial_sql}.
    @param () Unit trigger.
    @return Sealed 64-column record schema. *)
let make_64_col_schema () =
  let lift8 k (_ : int) (_ : int) (_ : int) (_ : int) (_ : int) (_ : int)
      (_ : int) (_ : int) =
    k
  in
  let ctor64 =
     () |> lift8 |> lift8 |> lift8 |> lift8 |> lift8 |> lift8 |> lift8 |> lift8
  in
  let p1 idx b =
    Record.field (Printf.sprintf "c%d" idx) Scalar.int (fun () -> 0) b
  in
  let p8 base b =
    b
    |> p1 base
    |> p1 (base + 1)
    |> p1 (base + 2)
    |> p1 (base + 3)
    |> p1 (base + 4)
    |> p1 (base + 5)
    |> p1 (base + 6)
    |> p1 (base + 7)
  in
  Record.object_ "wide64" ctor64
  |> p8 0 |> p8 8 |> p8 16 |> p8 24 |> p8 32 |> p8 40 |> p8 48 |> p8 56
  |> Record.seal

(** Exercises 5-dialect DDL synthesis/parsing, DML builders, joined hydration, and {!Sql.Make_driver}.
    @param ctx Assertion context.
    @return [()]. *)
let test_ddl_dml_shapes_and_driver ctx =
  let dialects =
    [
      Sql.Dialect.Sqlite;
      Sql.Dialect.Postgres;
      Sql.Dialect.Mysql;
      Sql.Dialect.Db2;
      Sql.Dialect.Odbc;
    ]
  in

  (* DDL error & edge cases: 0-column record, empty table_name override, no pk, if_not_exists=false, all-skipped enum *)
  let empty_rec_sc = Record.object_ "empty_tbl" () |> Record.seal in
  err_code ctx "ddl 0 cols" Error.Invalid_argument
    (Sql.Ddl.create_table_of_record ~dialect:Sql.Dialect.Sqlite empty_rec_sc);

  ok ctx "role enum"
    (Enum.make ~name:"role_e" ~equal:String.equal
       [ Enum.variant "staff" "S" (); Enum.variant "lead" "L" () ])
    (fun role_e ->
      ok ctx "all-skipped enum"
        (Enum.make ~name:"skip_e" ~equal:String.equal
           [ Enum.variant ~skip:true "hidden" "H" () ])
        (fun skip_e ->
          let full_ddl_sc =
            Record.object_ "all_cols"
              (fun b i32 i64 u64 i128 f dec txt role sk bl arr j opt_t ->
                (b, i32, i64, u64, i128, f, dec, txt, role, sk, bl, arr, j, opt_t))
            |> Record.field "b" Scalar.bool
                 (fun (x, _, _, _, _, _, _, _, _, _, _, _, _, _) -> x)
            |> Record.field "i32" Scalar.int32
                 (fun (_, x, _, _, _, _, _, _, _, _, _, _, _, _) -> x)
            |> Record.field "i64" Scalar.int64
                 (fun (_, _, x, _, _, _, _, _, _, _, _, _, _, _) -> x)
            |> Record.field "u64" Scalar.uint64
                 (fun (_, _, _, x, _, _, _, _, _, _, _, _, _, _) -> x)
            |> Record.field "i128" Scalar.int128
                 (fun (_, _, _, _, x, _, _, _, _, _, _, _, _, _) -> x)
            |> Record.field "f" Scalar.float
                 (fun (_, _, _, _, _, x, _, _, _, _, _, _, _, _) -> x)
            |> Record.field "dec" Scalar.decimal
                 (fun (_, _, _, _, _, _, x, _, _, _, _, _, _, _) -> x)
            |> Record.field
                 ~attr:(FA.make ~max_len:64 ~doc:"short text" ())
                 "txt" Scalar.string
                 (fun (_, _, _, _, _, _, _, x, _, _, _, _, _, _) -> x)
            |> Record.field "role" (Scalar.enum role_e)
                 (fun (_, _, _, _, _, _, _, _, x, _, _, _, _, _) -> x)
            |> Record.field "sk" (Scalar.enum skip_e)
                 (fun (_, _, _, _, _, _, _, _, _, x, _, _, _, _) -> x)
            |> Record.field "bl" Scalar.bytes_hex
                 (fun (_, _, _, _, _, _, _, _, _, _, x, _, _, _) -> x)
            |> Record.field_array "arr"
                 (Record.Elem.scalar Scalar.int)
                 (fun (_, _, _, _, _, _, _, _, _, _, _, x, _, _) -> x)
            |> Record.field_raw_json "j"
                 (fun (_, _, _, _, _, _, _, _, _, _, _, _, x, _) -> x)
            |> Record.field_opt "opt_t" Scalar.string
                 (fun (_, _, _, _, _, _, _, _, _, _, _, _, _, x) -> x)
            |> Record.seal
          in
          List.iter
            (fun dialect ->
              ok ctx "ddl record ine=true"
                (Sql.Ddl.create_table_of_record ~table_name:"t_all" ~pk:"i64"
                   ~if_not_exists:true ~dialect full_ddl_sc)
                (fun ddl ->
                  R.assert_true ctx "CREATE TABLE"
                    (String.starts_with ~prefix:"CREATE TABLE" ddl));
              ok ctx "ddl record defaults"
                (Sql.Ddl.create_table_of_record ~table_name:"" ~dialect
                   full_ddl_sc)
                (fun ddl ->
                  R.assert_true ctx "all_cols"
                    (String.starts_with ~prefix:"CREATE TABLE" ddl)))
            dialects));

  let cls_sc =
    CS.class_ "emp_cls" (fun id name -> new emp_cls id name)
    |> CS.method_field "id" Scalar.int64 (fun o -> o#id)
    |> CS.method_field "name" Scalar.string (fun o -> o#name)
    |> CS.seal
  in
  ok ctx "ddl class"
    (Sql.Ddl.create_table_of_class ~pk:"id" ~dialect:Sql.Dialect.Postgres cls_sc)
    (fun _ -> ());

  ok ctx "c_struct for sql"
    (C_struct.define ~name:"c_emp"
       [
         C_struct.field_def "id" C_struct.Integer;
         C_struct.field_def "name" C_struct.String;
       ])
    (fun c_sc ->
      ok ctx "ddl c_struct defaults"
        (Sql.Ddl.create_table_of_c_struct ~dialect:Sql.Dialect.Sqlite c_sc)
        (fun _ -> ());
      List.iter
        (fun dialect ->
          ok ctx "ddl c_struct"
            (Sql.Ddl.create_table_of_c_struct ~pk:"id" ~if_not_exists:true
               ~dialect c_sc)
            (fun _ -> ()))
        dialects;

      (* Parse CREATE TABLE with & without PK + emit Draft 2020-12 JSON Schema *)
      let sample_ddl =
        "CREATE TABLE items (id BIGINT PRIMARY KEY, name VARCHAR(40) NOT NULL)"
      in
      ok ctx "parse_create_table pk" (Sql.Ddl.parse_create_table sample_ddl)
        (fun parsed ->
          R.assert_string_eq ctx "items" "items" parsed.Sql.Ddl.table_name;
          R.assert_string_eq ctx "pk id" "id"
            (Option.value ~default:"" parsed.Sql.Ddl.primary_key);
          ok ctx "close parsed c_schema"
            (C_struct.close_schema parsed.Sql.Ddl.c_schema)
            (fun () -> ()));
      ok ctx "parse_create_table no pk"
        (Sql.Ddl.parse_create_table "CREATE TABLE logs (msg TEXT NOT NULL)")
        (fun parsed ->
          R.assert_true ctx "no pk" (Option.is_none parsed.Sql.Ddl.primary_key);
          ok ctx "close logs c_schema"
            (C_struct.close_schema parsed.Sql.Ddl.c_schema)
            (fun () -> ()));
      ok ctx "ddl_to_json_schema" (Sql.Ddl.ddl_to_json_schema sample_ddl)
        (fun jsc -> R.assert_string_eq ctx "obj" "object" (J.kind_name jsc));

      (* Rich record DML dehydration + cell hydration across all column kinds *)
      let rich_sc =
        Record.object_ "rich_tbl"
          (fun
            r_b
            r_i32
            r_i64
            r_u64
            r_i128
            r_u128
            r_f
            r_dec
            r_b64
            r_hex
            r_opt_omit
            r_opt_null
            r_def
            r_dunder
            r_arr
            r_json
          ->
            {
              r_b;
              r_i32;
              r_i64;
              r_u64;
              r_i128;
              r_u128;
              r_f;
              r_dec;
              r_b64;
              r_hex;
              r_opt_omit;
              r_opt_null;
              r_def;
              r_dunder;
              r_arr;
              r_json;
            })
        |> Record.field "r_b" Scalar.bool (fun r -> r.r_b)
        |> Record.field "r_i32" Scalar.int32 (fun r -> r.r_i32)
        |> Record.field "r_i64" Scalar.int64 (fun r -> r.r_i64)
        |> Record.field "r_u64" Scalar.uint64 (fun r -> r.r_u64)
        |> Record.field "r_i128" Scalar.int128 (fun r -> r.r_i128)
        |> Record.field "r_u128" Scalar.uint128 (fun r -> r.r_u128)
        |> Record.field "r_f" Scalar.float (fun r -> r.r_f)
        |> Record.field "r_dec" Scalar.decimal (fun r -> r.r_dec)
        |> Record.field "r_b64" Scalar.bytes_base64 (fun r -> r.r_b64)
        |> Record.field "r_hex" Scalar.bytes_hex (fun r -> r.r_hex)
        |> Record.field_opt ~emit_null:false "r_opt_omit" Scalar.string
             (fun r -> r.r_opt_omit)
        |> Record.field_opt ~emit_null:true "r_opt_null" Scalar.string
             (fun r -> r.r_opt_null)
        |> Record.field_default ~default:7 "r_def" Scalar.int (fun r -> r.r_def)
        |> Record.field "x__y" Scalar.string (fun r -> r.r_dunder)
        |> Record.field_array "r_arr" (Record.Elem.scalar Scalar.string)
             (fun r -> r.r_arr)
        |> Record.field_raw_json "r_json" (fun r -> r.r_json)
        |> Record.seal
      in
      let rich_val =
        {
          r_b = true;
          r_i32 = 12l;
          r_i64 = 34L;
          r_u64 = Int128.Uint64.of_bits 56L;
          r_i128 = Int128.of_int (-78);
          r_u128 = Int128.Uint128.max_int;
          r_f = 1.25;
          r_dec = Decimal.one;
          r_b64 = Bytes.of_string "\x01\x02\x03";
          r_hex = Bytes.of_string "\xff";
          r_opt_omit = None;
          r_opt_null = None;
          r_def = 9;
          r_dunder = "dunder_val";
          r_arr = [| "p"; "q" |];
          r_json = J.object_ [ ("z", J.int 1) ];
        }
      in
      ok ctx "dehydrate_record_row u128 max_int lexeme"
        (Sql.Dml.dehydrate_record_row rich_sc rich_val)
        (fun row_max ->
          R.assert_int_eq ctx "16 cols" 16
            (Array.length row_max.Sql.Value.Row.values));
      let rich_in_i128 =
        {
          rich_val with
          r_u128 = Int128.Uint128.of_uint64 (Int128.Uint64.of_bits 99L);
        }
      in
      ok ctx "dehydrate_record_row default dialect"
        (Sql.Dml.dehydrate_record_row rich_sc rich_in_i128)
        (fun row ->
          row.Sql.Value.Row.values.(9) <- Sql.Value.Text "ff";
          ok ctx "hydrate rich row"
            (Sql.hydrate_row (Sql.Shape.record rich_sc) row)
            (fun _ -> ()));

      (* Hydrate rich_sc from SQLite-style integer bools, text hex blob, PG braced array text, JSON text, omitted default, and extra Blob column *)
      let alt_rich_row : Sql.Value.row =
        {
          Sql.Value.Row.columns =
            [|
              "r_b";
              "r_i32";
              "r_i64";
              "r_u64";
              "r_i128";
              "r_u128";
              "r_f";
              "r_dec";
              "r_b64";
              "r_hex";
              "r_opt_null";
              "x__y";
              "r_arr";
              "r_json";
              "extra_single_u";
              "__lead";
              "trail__";
            |];
          values =
            [|
              Sql.Value.Int32 1l;
              Sql.Value.Int32 12l;
              Sql.Value.Int64 34L;
              Sql.Value.Uint64 (Int128.Uint64.of_bits 56L);
              Sql.Value.Int128 (Int128.of_int (-78));
              Sql.Value.Int128 (Int128.of_int 99);
              Sql.Value.Float 1.25;
              Sql.Value.Decimal Decimal.one;
              Sql.Value.Blob (Bytes.of_string "\x01\x02\x03");
              Sql.Value.Text "ff";
              Sql.Value.Null;
              Sql.Value.Text "dunder_val";
              Sql.Value.Text "{p,q}";
              Sql.Value.Text "{\"z\":1}";
              Sql.Value.Blob (Bytes.of_string "\xaa");
              Sql.Value.Int64 0L;
              Sql.Value.Int64 0L;
            |];
        }
      in
      ok ctx "hydrate alt_rich_row"
        (Sql.hydrate_row (Sql.Shape.record rich_sc) alt_rich_row)
        (fun got -> R.assert_int_eq ctx "default r_def=7" 7 got.r_def);

      let i64_bool_row : Sql.Value.row =
        {
          Sql.Value.Row.columns =
            Array.append alt_rich_row.Sql.Value.Row.columns [| "r_def" |];
          values =
            Array.append
              (Array.mapi
                 (fun i v -> if Int.equal i 0 then Sql.Value.Int64 0L else v)
                 alt_rich_row.Sql.Value.Row.values)
              [| Sql.Value.Null |];
        }
      in
      ok ctx "hydrate i64 bool"
        (Sql.hydrate_row (Sql.Shape.record rich_sc) i64_bool_row)
        (fun got -> R.assert_false ctx "0L->false" got.r_b);

      err_code ctx "unexpected null in non-nullable col"
        Error.Sql_unexpected_null
        (Sql.hydrate_row (Sql.Shape.record rich_sc)
           {
             alt_rich_row with
             Sql.Value.Row.values =
               Array.mapi
                 (fun i v -> if Int.equal i 0 then Sql.Value.Null else v)
                 alt_rich_row.Sql.Value.Row.values;
           });

      (* Joined prefix__col nested sub-record hydration (non-null, all-null, and shadowed by direct column) *)
      let addr_sc =
        Record.object_ "addr" (fun city zip -> { city; zip })
        |> Record.field "city" Scalar.string (fun a -> a.city)
        |> Record.field "zip" Scalar.string (fun a -> a.zip)
        |> Record.seal
      in
      let emp_sc =
        Record.object_ "employees" (fun id name active addr tags ->
            { id; name; active; addr; tags })
        |> Record.field "id" Scalar.int64 (fun e -> e.id)
        |> Record.field "name" Scalar.string (fun e -> e.name)
        |> Record.field "active" Scalar.bool (fun e -> e.active)
        |> Record.field_nested_opt ~emit_null:true "addr" addr_sc
             (fun e -> e.addr)
        |> Record.field_array "tags" (Record.Elem.scalar Scalar.string)
             (fun e -> e.tags)
        |> Record.seal
      in
      let e1 =
        {
          id = 1L;
          name = "Alice";
          active = true;
          addr = Some { city = "Auckland"; zip = "1010" };
          tags = [| "ocaml"; "sql" |];
        }
      in
      let e2 =
        {
          id = 2L;
          name = "Bob";
          active = false;
          addr = None;
          tags = [| "c89" |];
        }
      in

      let joined_some_row : Sql.Value.row =
        {
          Sql.Value.Row.columns =
            [| "id"; "name"; "active"; "addr__city"; "addr__zip"; "tags" |];
          values =
            [|
              Sql.Value.Int64 1L;
              Sql.Value.Text "Alice";
              Sql.Value.Bool true;
              Sql.Value.Text "Auckland";
              Sql.Value.Text "1010";
              Sql.Value.Text "[\"ocaml\",\"sql\"]";
            |];
        }
      in
      ok ctx "joined non-null addr"
        (Sql.hydrate_row (Sql.Shape.record emp_sc) joined_some_row)
        (fun got -> R.assert_true ctx "eq e1" (Record.equal emp_sc e1 got));

      let joined_null_row : Sql.Value.row =
        {
          Sql.Value.Row.columns =
            [| "id"; "name"; "active"; "addr__city"; "addr__zip"; "tags" |];
          values =
            [|
              Sql.Value.Int64 2L;
              Sql.Value.Text "Bob";
              Sql.Value.Bool false;
              Sql.Value.Null;
              Sql.Value.Null;
              Sql.Value.Text "[\"c89\"]";
            |];
        }
      in
      ok ctx "joined all-null addr"
        (Sql.hydrate_row (Sql.Shape.record emp_sc) joined_null_row)
        (fun got -> R.assert_true ctx "addr is None" (Option.is_none got.addr));

      let joined_shadow_row : Sql.Value.row =
        {
          Sql.Value.Row.columns =
            [| "id"; "name"; "active"; "addr"; "addr__city"; "tags" |];
          values =
            [|
              Sql.Value.Int64 2L;
              Sql.Value.Text "Bob";
              Sql.Value.Bool false;
              Sql.Value.Null;
              Sql.Value.Text "Ignored";
              Sql.Value.Text "[\"c89\"]";
            |];
        }
      in
      ok ctx "joined shadowed addr"
        (Sql.hydrate_row (Sql.Shape.record emp_sc) joined_shadow_row)
        (fun got -> R.assert_true ctx "shadow None" (Option.is_none got.addr));

      let sh_rec = Sql.Shape.record emp_sc in
      let sh_rec_arr = Sql.Shape.record_array emp_sc in
      let sh_rec_list = Sql.Shape.as_list sh_rec_arr in
      let sh_rec_seq = Sql.Shape.as_seq sh_rec_arr in

      List.iter
        (fun dialect ->
          ok ctx "dehyd one" (Sql.dehydrate ~dialect sh_rec e1) (fun rs1 ->
              ok ctx "hyd one" (Sql.hydrate sh_rec rs1) (fun got ->
                  R.assert_true ctx "emp eq" (Record.equal emp_sc e1 got)));
          ok ctx "dehyd many"
            (Sql.dehydrate ~dialect sh_rec_arr [| e1; e2 |])
            (fun rs_many ->
              err_code ctx "one on 2 rows" Error.Sql_expected_single_row
                (Sql.hydrate sh_rec rs_many);
              ok ctx "hyd list" (Sql.hydrate sh_rec_list rs_many) (fun ls ->
                  R.assert_int_eq ctx "2 list" 2 (List.length ls));
              ok ctx "hyd seq" (Sql.hydrate sh_rec_seq rs_many) (fun sq ->
                  R.assert_int_eq ctx "2 seq" 2 (List.length (List.of_seq sq))));
          ok ctx "dehyd list" (Sql.dehydrate ~dialect sh_rec_list [ e1 ])
            (fun _ -> ());
          ok ctx "dehyd seq"
            (Sql.dehydrate ~dialect sh_rec_seq (List.to_seq [ e1 ]))
            (fun _ -> ());
          ok ctx "values lit"
            (Sql.to_sql_values_literal ~dialect sh_rec_arr [| e1; e2 |])
            (fun lit ->
              R.assert_true ctx "parens" (String.starts_with ~prefix:"(" lit)))
        [ Sql.Dialect.Postgres; Sql.Dialect.Sqlite ];

      err_code ctx "one on 0 rows" Error.Sql_expected_single_row
        (Sql.hydrate sh_rec
           { Sql.Value.Rowset.columns = [| "id" |]; rows = [||] });

      (* Class & Class_array shapes *)
      let sh_cls = Sql.Shape.class_ cls_sc in
      let sh_cls_arr = Sql.Shape.class_array cls_sc in
      let c1 = new emp_cls 10L "Clara" in
      let c2 = new emp_cls 20L "Dan" in
      ok ctx "dehyd cls" (Sql.dehydrate sh_cls c1) (fun rs ->
          ok ctx "hyd cls" (Sql.hydrate sh_cls rs) (fun g ->
              R.assert_string_eq ctx "Clara" "Clara" g#name));
      ok ctx "dehyd cls_arr" (Sql.dehydrate sh_cls_arr [| c1; c2 |]) (fun rs ->
          ok ctx "hyd cls_arr" (Sql.hydrate sh_cls_arr rs) (fun ga ->
              R.assert_int_eq ctx "2" 2 (Array.length ga)));

      (* C_struct & C_struct_array shapes (including empty 0-row cases) *)
      let sh_cs = Sql.Shape.c_struct c_sc in
      let sh_cs_arr = Sql.Shape.c_struct_array c_sc in
      ok ctx "dehyd empty c_struct_arr" (Sql.dehydrate sh_cs_arr [||])
        (fun rs0 ->
          ok ctx "hyd empty c_struct_arr" (Sql.hydrate sh_cs_arr rs0)
            (fun arr0 -> R.assert_int_eq ctx "0" 0 (Array.length arr0)));
      ok ctx "c_emp inst"
        (C_struct.of_json_string c_sc "{\"id\":7,\"name\":\"Eve\"}")
        (fun ci ->
          ok ctx "dehyd c_struct" (Sql.dehydrate sh_cs ci) (fun rs ->
              ok ctx "hyd c_struct" (Sql.hydrate sh_cs rs) (fun ci2 ->
                  ok ctx "Eve" (C_struct.get_string ci2 "name") (fun nm ->
                      R.assert_string_eq ctx "Eve" "Eve" nm);
                  ok ctx "close ci2" (C_struct.close_inst ci2) (fun () -> ())));
          ok ctx "dehyd c_struct_arr" (Sql.dehydrate sh_cs_arr [| ci |])
            (fun rs ->
              ok ctx "hyd c_struct_arr" (Sql.hydrate sh_cs_arr rs) (fun arr ->
                  R.assert_int_eq ctx "1" 1 (Array.length arr);
                  ok ctx "close arr0" (C_struct.close_inst arr.(0))
                    (fun () -> ())));
          ok ctx "close ci" (C_struct.close_inst ci) (fun () -> ()));

      (* 5-Dialect DML builders + edge cases *)
      List.iter
        (fun dialect ->
          ok ctx "select all"
            (Sql.Dml.select_sql ~table_name:"" ~dialect emp_sc)
            (fun _ -> ());
          ok ctx "select pk_col only"
            (Sql.Dml.select_sql ~table_name:"custom_emp" ~pk_col:"id" ~dialect
               emp_sc)
            (fun _ -> ());
          ok ctx "select pk"
            (Sql.Dml.select_sql ~pk_col:"id" ~where_pk:(Sql.Value.Int64 1L)
               ~dialect emp_sc)
            (fun _ -> ());
          ok ctx "insert one" (Sql.Dml.insert_one_sql ~dialect emp_sc e1)
            (fun _ -> ());
          ok ctx "insert many"
            (Sql.Dml.insert_many_sql ~dialect emp_sc [| e1; e2 |])
            (fun _ -> ());
          ok ctx "update full" (Sql.Dml.update_sql ~dialect ~pk:"id" emp_sc e1)
            (fun _ -> ());
          ok ctx "update partial dirty"
            (Sql.Dml.update_partial_sql ~dialect ~pk:"id" emp_sc ~before:e1
               ~after:e2)
            (fun opt_q -> R.assert_true ctx "dirty Some" (Option.is_some opt_q));
          ok ctx "update partial clean"
            (Sql.Dml.update_partial_sql ~dialect ~pk:"id" emp_sc ~before:e1
               ~after:e1)
            (fun opt_q -> R.assert_true ctx "clean None" (Option.is_none opt_q));
          ok ctx "upsert" (Sql.Dml.upsert_sql ~dialect ~pk:"id" emp_sc e1)
            (fun _ -> ());
          ok ctx "json_to_insert"
            (Sql.Dml.json_to_insert_literal_sql ~dialect ~table_name:"t"
               (J.array
                  [
                    J.object_ [ ("id", J.int 1); ("name", J.string "a") ];
                    J.object_ [ ("id", J.int 2); ("name", J.string "b") ];
                  ]))
            (fun sql ->
              R.assert_true ctx "INSERT"
                (String.starts_with ~prefix:"INSERT" sql)))
        dialects;

      err_code ctx "select where_pk without pk_col" Error.Invalid_argument
        (Sql.Dml.select_sql ~where_pk:(Sql.Value.Int64 1L)
           ~dialect:Sql.Dialect.Postgres emp_sc);
      err_code ctx "insert_many empty" Error.Invalid_argument
        (Sql.Dml.insert_many_sql ~dialect:Sql.Dialect.Sqlite emp_sc [||]);
      err_code ctx "update bad pk" Error.Missing_field
        (Sql.Dml.update_sql ~dialect:Sql.Dialect.Sqlite ~pk:"nope" emp_sc e1);
      let sc64 = make_64_col_schema () in
      err_code ctx "update_partial >62 cols" Error.Not_supported
        (Sql.Dml.update_partial_sql ~dialect:Sql.Dialect.Postgres ~pk:"c0" sc64
           ~before:() ~after:());

      ok ctx "json_to_insert single obj"
        (Sql.Dml.json_to_insert_literal_sql ~dialect:Sql.Dialect.Postgres
           ~table_name:"t" (J.object_ [ ("id", J.int 1) ]))
        (fun _ -> ());
      err_code ctx "json_to_insert empty arr" Error.Invalid_argument
        (Sql.Dml.json_to_insert_literal_sql ~dialect:Sql.Dialect.Postgres
           ~table_name:"t" (J.array []));
      List.iter
        (fun non_arr ->
          err_code ctx "json_to_insert non-arr" Error.Type_mismatch
            (Sql.Dml.json_to_insert_literal_sql ~dialect:Sql.Dialect.Postgres
               ~table_name:"t" non_arr))
        [ J.Null; J.Bool true; J.int 1; J.string "s" ];

      (* Sql.Make_driver functor execution (both Ok and Error paths) *)
      R.assert_true ctx "driver dialect"
        (Sql.Dialect.equal Sql.Dialect.Postgres Driver.dialect);
      ok ctx "driver insert_record" (Driver.insert_record emp_sc e1) (fun n ->
          R.assert_true ctx "params>0" (n > 0));
      ok ctx "driver insert_records"
        (Driver.insert_records emp_sc [| e1; e2 |])
        (fun n -> R.assert_true ctx "batch params>0" (n > 0));
      ok ctx "driver upsert_record" (Driver.upsert_record ~pk:"id" emp_sc e1)
        (fun n -> R.assert_true ctx "upsert params>0" (n > 0));
      ok ctx "prep canned rs" (Sql.dehydrate sh_rec_arr [| e1; e2 |])
        (fun canned ->
          Mock_exec.next_rowset := canned;
          ok ctx "driver select_records" (Driver.select_records emp_sc)
            (fun rows -> R.assert_int_eq ctx "2 rows" 2 (Array.length rows));
          ok ctx "driver query_shape"
            (Driver.query_shape sh_rec_arr "SELECT * FROM employees")
            (fun rows -> R.assert_int_eq ctx "2 rows" 2 (Array.length rows)));

      let union_sc =
        Record.Union.make ~name:"u_not_rec"
          [
            Record.Union.case_unit "Unit" ~inject:() ~match_:(fun () -> true);
          ]
      in
      Mock_exec.fail_next := Some (Error.make Error.Io "db down");
      err_code ctx "driver query_shape err" Error.Io
        (Driver.query_shape sh_rec_arr "SELECT 1");
      err_code ctx "driver insert_record err" Error.Invalid_argument
        (Driver.insert_record union_sc ());
      err_code ctx "driver insert_records err" Error.Invalid_argument
        (Driver.insert_records emp_sc [||]);
      err_code ctx "driver upsert_record err" Error.Missing_field
        (Driver.upsert_record ~pk:"missing_pk" emp_sc e1);
      err_code ctx "driver select_records err" Error.Invalid_argument
        (Driver.select_records ~where_pk:(Sql.Value.Int64 1L) emp_sc);

      ok ctx "close c_sc" (C_struct.close_schema c_sc) (fun () -> ()))

(** Executes all test cases in [test_sql_struct_class_record_and_arrays].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "sql_struct_class_record_and_arrays"
    [
      {
        R.name = "ddl_dml_shapes_and_driver";
        fn = test_ddl_dml_shapes_and_driver;
      };
    ]

(** Process entrypoint for [test_sql_struct_class_record_and_arrays]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
