(** Exhaustive unit, property, GC root-retention, epoch-invalidation, and zero-copy {!Ocaml_serde.Raw_ptr} suite for {!Ocaml_serde.Json_value} and {!Ocaml_serde.Dom}. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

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

(** Alias for {!Ocaml_serde.Json_value}. *)
module J = Ocaml_serde.Json_value

(** Alias for {!Ocaml_serde.Dom}. *)
module Dom = Ocaml_serde.Dom

(** Alias for {!Ocaml_serde.Raw_ptr}. *)
module Raw_ptr = Ocaml_serde.Raw_ptr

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

(** Generates a random {!J.t} tree up to [depth] using [rng].
    @param rng Deterministic PRNG state.
    @param depth Maximum remaining container depth.
    @return Pseudo-random pure JSON value. *)
let rec gen_json rng depth =
  let choice = R.next_int rng (if depth <= 0 then 4 else 6) in
  if Int.equal choice 0 then J.null
  else if Int.equal choice 1 then J.bool (R.next_bool rng)
  else if Int.equal choice 2 then J.int64 (Int64.rem (R.next_int64 rng) 1000000L)
  else if Int.equal choice 3 then J.string (R.next_ascii_string rng 6)
  else if Int.equal choice 4 then
    let n = R.next_int rng 4 in
    J.array (List.init n (fun _ -> gen_json rng (depth - 1)))
  else
    let n = R.next_int rng 4 in
    J.object_
      (List.init n (fun i ->
           (Printf.sprintf "k%d_%s" i (R.next_ascii_string rng 3), gen_json rng (depth - 1))))

(** Exercises 100% of {!Ocaml_serde.Json_value} constructors, extractors, and roundtrips.
    @param ctx Assertion context.
    @return [()]. *)
let test_json_value_ast ctx =
  let v_null = J.null in
  let v_bool = J.bool true in
  let v_int = J.int 7 in
  let v_i64 = J.int64 (-99L) in
  let v_u64 = J.uint64 Int128.Uint64.max_int in
  let v_i128 = J.int128 Int128.min_int in
  let v_u128 = J.uint128 Int128.Uint128.max_int in
  let v_str = J.string "hi\x00there" in
  let v_arr = J.array [ v_null; v_bool; v_int ] in
  let v_obj =
    J.object_
      [
        ("n", v_null);
        ("b", v_bool);
        ("i64", v_i64);
        ("u64", v_u64);
        ("i128", v_i128);
        ("u128", v_u128);
        ("s", v_str);
        ("arr", v_arr);
      ]
  in
  R.assert_string_eq ctx "kind null" "null" (J.kind_name v_null);
  R.assert_string_eq ctx "kind bool" "boolean" (J.kind_name v_bool);
  R.assert_string_eq ctx "kind num" "number" (J.kind_name v_int);
  R.assert_string_eq ctx "kind str" "string" (J.kind_name v_str);
  R.assert_string_eq ctx "kind arr" "array" (J.kind_name v_arr);
  R.assert_string_eq ctx "kind obj" "object" (J.kind_name v_obj);

  err_code ctx "float nan" Error.Numeric_overflow (J.float Float.nan);
  err_code ctx "dec nan" Error.Numeric_overflow (J.decimal Decimal.nan);
  ok ctx "float ok" (J.float 3.25) (fun vf ->
      ok ctx "as_float" (J.as_float vf) (fun f ->
          R.assert_float_approx ctx "3.25" 3.25 f));
  ok ctx "dec ok" (J.decimal Decimal.one) (fun vd ->
      ok ctx "as_decimal" (J.as_decimal vd) (fun d ->
          R.assert_true ctx "one" (Decimal.equal Decimal.one d));
      ok ctx "dec dom roundtrip" (Dom.of_json_value vd) (fun dnode ->
          ok ctx "dom to jv" (Dom.to_json_value dnode) (fun jv2 ->
              R.assert_true ctx "jv eq" (J.equal vd jv2))));
  ok ctx "raw_lexeme dom"
    (Number.of_lexeme "340282366920938463463374607431768211455")
    (fun rnum ->
      let jraw = J.Number rnum in
      ok ctx "raw to dom" (Dom.of_json_value jraw) (fun dnode ->
          ok ctx "dom to jv" (Dom.to_json_value dnode) (fun jv2 ->
              R.assert_true ctx "big raw eq" (J.equal jraw jv2))));

  ok ctx "as_bool" (J.as_bool v_bool) (fun b -> R.assert_true ctx "b" b);
  err_code ctx "as_bool err" Error.Type_mismatch (J.as_bool v_null);
  ok ctx "as_number" (J.as_number v_int) (fun _ -> ());
  err_code ctx "as_number err" Error.Type_mismatch (J.as_number v_null);
  ok ctx "as_int" (J.as_int v_int) (fun i -> R.assert_int_eq ctx "7" 7 i);
  err_code ctx "as_int err" Error.Type_mismatch (J.as_int v_null);
  ok ctx "as_int64" (J.as_int64 v_i64) (fun i ->
      R.assert_int64_eq ctx "-99" (-99L) i);
  ok ctx "as_string" (J.as_string v_str) (fun s ->
      R.assert_string_eq ctx "nul str" "hi\x00there" s);
  err_code ctx "as_string err" Error.Type_mismatch (J.as_string v_int);
  ok ctx "as_list" (J.as_list v_arr) (fun xs ->
      R.assert_int_eq ctx "3" 3 (List.length xs));
  err_code ctx "as_list err" Error.Type_mismatch (J.as_list v_int);
  ok ctx "as_assoc" (J.as_assoc v_obj) (fun kvs ->
      R.assert_int_eq ctx "8" 8 (List.length kvs));
  err_code ctx "as_assoc err" Error.Type_mismatch (J.as_assoc v_int);

  ok ctx "find_opt some" (J.find_opt "b" v_obj) (fun o ->
      R.assert_true ctx "some" (Option.is_some o));
  ok ctx "find_opt none" (J.find_opt "missing" v_obj) (fun o ->
      R.assert_true ctx "none" (Option.is_none o));
  err_code ctx "find_opt non-obj" Error.Type_mismatch (J.find_opt "b" v_arr);
  ok ctx "find hit" (J.find "b" v_obj) (fun _ -> ());
  err_code ctx "find miss" Error.Missing_field (J.find "missing" v_obj);
  err_code ctx "find non-obj" Error.Type_mismatch (J.find "b" v_arr);

  ok ctx "v_obj dom roundtrip" (Dom.of_json_value v_obj) (fun dn ->
      ok ctx "back to jv" (Dom.to_json_value dn) (fun back ->
          R.assert_true ctx "v_obj eq" (J.equal v_obj back)));

  R.assert_false ctx "jv diff types" (J.equal v_null v_bool);
  R.assert_false ctx "jv diff arr len" (J.equal v_arr (J.array []));
  R.assert_false ctx "jv diff obj len" (J.equal v_obj (J.object_ []));
  R.assert_false ctx "jv diff obj key"
    (J.equal (J.object_ [ ("a", v_int) ]) (J.object_ [ ("b", v_int) ]));
  R.assert_true ctx "jv pp"
    (String.length (Format.asprintf "%a" J.pp v_obj) > 10);
  R.assert_string_eq ctx "jv pp invalid" "<invalid-json>"
    (Format.asprintf "%a" J.pp (J.Number (Number.Float Float.nan)));
  err_code ctx "arr nan to dom" Error.Numeric_overflow
    (Dom.of_json_value (J.array [ J.Number (Number.Float Float.nan) ]));
  err_code ctx "obj nan to dom" Error.Numeric_overflow
    (Dom.of_json_value
       (J.object_ [ ("k", J.Number (Number.Float Float.nan)) ]));
  let all_kinds = [ v_null; v_bool; v_int; v_str; v_arr; v_obj ] in
  List.iter
    (fun sample ->
      let _ = J.as_bool sample in
      let _ = J.as_number sample in
      let _ = J.as_string sample in
      let _ = J.as_list sample in
      let _ = J.as_assoc sample in
      List.iter (fun other -> let _ = J.equal sample other in ()) all_kinds)
    all_kinds;
  ok ctx "dom raw 40-digit -> jv"
    (Dom.raw_number "9999999999999999999999999999999999999999")
    (fun dr40 -> ok ctx "dr40 to_jv" (Dom.to_json_value dr40) (fun _ -> ()));
  ok ctx "dom raw 1e500 -> jv" (Dom.raw_number "1e500") (fun dr500 ->
      ok ctx "dr500 to_jv" (Dom.to_json_value dr500) (fun _ -> ()));
  ok ctx "dom raw 1E40 -> jv" (Dom.raw_number "1E40") (fun dr_e40 ->
      ok ctx "dr_e40 to_jv" (Dom.to_json_value dr_e40) (fun _ -> ()));
  err_code ctx "bad json parse err" Error.Parse (J.of_string "{bad");
  ok ctx "dom float 5.0 -> jv" (Dom.float 5.0) (fun df5 ->
      ok ctx "df5 to_jv" (Dom.to_json_value df5) (fun _ -> ()));
  ok ctx "of_payload bytes"
    (J.of_payload (Payload.of_bytes (Bytes.of_string "1")))
    (fun _ -> ());

  (* JSONC, duplicate keys, max_depth, Bigstring, and file I/O *)
  ok ctx "jsonc parse"
    (J.of_string ~options:Parse_options.jsonc ~source:"c.jsonc"
       "/* hdr */\n{\"a\": [1, 2,], // line\n}")
    (fun jv ->
      ok ctx "canonical" (J.to_string ~canonical:true jv) (fun s ->
          R.assert_string_eq ctx "jcs" "{\"a\":[1,2]}" s);
      ok ctx "pretty" (J.to_string ~pretty:true jv) (fun s ->
          R.assert_true ctx "pretty nl" (String.contains s '\n')));
  err_code ctx "dup key strict" Error.Duplicate_key
    (J.of_string ~options:Parse_options.strict_unique_keys "{\"a\":1,\"a\":2}");
  ok ctx "max_depth 1 opts" (Parse_options.make ~max_depth:1 ()) (fun d1 ->
      err_code ctx "exceed depth" Error.Max_depth (J.of_string ~options:d1 "[[1]]"));

  let bs_payload = Payload.of_bigstring (Payload.bigstring_of_string "{\"z\":9}") in
  ok ctx "of_payload bs" (J.of_payload bs_payload) (fun jv ->
      ok ctx "z=9" (J.find "z" jv) (fun z ->
          ok ctx "as_int" (J.as_int z) (fun n -> R.assert_int_eq ctx "9" 9 n)));

  let tmp_f =
    Filename.concat (Filename.get_temp_dir_name ())
      (Printf.sprintf "serde_jv_%d.json" (Unix.getpid ()))
  in
  ok ctx "dom parse" (Dom.parse_string "{\"file\":true}") (fun d ->
      ok ctx "write_file" (Dom.write_file ~pretty:true tmp_f d) (fun () -> ()));
  ok ctx "J.of_file" (J.of_file tmp_f) (fun jv ->
      R.assert_true ctx "eq" (J.equal jv (J.object_ [ ("file", J.bool true) ])));
  Sys.remove tmp_f;
  err_code ctx "of_file missing" Error.Io
    (J.of_file "/nonexistent_dir_serde/missing.json");

  (* Property roundtrip across 40 pseudo-random JSON trees *)
  let rng = R.make_rng 0x5EED_1234L in
  for _ = 1 to 40 do
    let tree = gen_json rng 3 in
    ok ctx "prop to_string" (J.to_string tree) (fun encoded ->
        ok ctx "prop of_string" (J.of_string encoded) (fun decoded ->
            R.assert_true ctx "prop equal" (J.equal tree decoded)))
  done

(** Exercises 100% of {!Ocaml_serde.Dom}, {!Dom.Obj}, {!Dom.Arr}, GC retention, epoch invalidation, and {!Raw_ptr}.
    @param ctx Assertion context.
    @return [()]. *)
let test_dom_gc_epoch_and_raw_ptr ctx =
  (* Scalar constructors & getters *)
  ok ctx "dom null" (Dom.null ()) (fun dn ->
      R.assert_true ctx "valid" (Dom.is_valid dn);
      let ro = Dom.read_only dn in
      ok ctx "kind null" (Dom.get_kind ro) (fun k ->
          R.assert_true ctx "is null"
            (match k with
            | Dom.Null -> true
            | Dom.Bool | Dom.Number | Dom.String | Dom.Array | Dom.Object -> false));
      ok ctx "close" (Dom.close dn) (fun () -> ());
      R.assert_false ctx "closed invalid" (Dom.is_valid dn);
      err_code ctx "closed get_kind" Error.Closed_handle (Dom.get_kind dn));

  ok ctx "dom bool" (Dom.bool true) (fun db ->
      ok ctx "kind bool" (Dom.get_kind db) (fun _ -> ());
      ok ctx "get_bool" (Dom.get_bool db) (fun b -> R.assert_true ctx "t" b));
  ok ctx "dom int" (Dom.int 123) (fun di ->
      ok ctx "get_int" (Dom.get_int di) (fun v -> R.assert_int_eq ctx "123" 123 v);
      ok ctx "get_i64" (Dom.get_int64 di) (fun v ->
          R.assert_int64_eq ctx "123L" 123L v);
      ok ctx "get_f64" (Dom.get_float di) (fun f ->
          R.assert_float_approx ctx "123.0" 123.0 f);
      ok ctx "get_dec" (Dom.get_decimal di) (fun _ -> ());
      ok ctx "get_num" (Dom.get_number di) (fun _ -> ()));
  ok ctx "dom u64" (Dom.uint64 Int128.Uint64.max_int) (fun du ->
      err_code ctx "get_int ovf" Error.Numeric_overflow (Dom.get_int du);
      ok ctx "get_u64" (Dom.get_uint64 du) (fun u ->
          R.assert_true ctx "u64 max" (Int128.Uint64.equal u Int128.Uint64.max_int));
      ok ctx "get_num u64" (Dom.get_number du) (fun _ -> ()));
  ok ctx "dom i128" (Dom.int128 Int128.min_int) (fun d128 ->
      ok ctx "get_i128" (Dom.get_int128 d128) (fun v ->
          R.assert_true ctx "min128" (Int128.equal v Int128.min_int));
      ok ctx "get_num i128" (Dom.get_number d128) (fun _ -> ()));
  ok ctx "dom u128" (Dom.uint128 Int128.Uint128.max_int) (fun du128 ->
      ok ctx "get_u128" (Dom.get_uint128 du128) (fun v ->
          R.assert_true ctx "maxu128"
            (Int128.Uint128.equal v Int128.Uint128.max_int));
      err_code ctx "get_dec ovf" Error.Numeric_overflow (Dom.get_decimal du128);
      ok ctx "get_num u128" (Dom.get_number du128) (fun _ -> ()));
  err_code ctx "dom float nan" Error.Numeric_overflow (Dom.float Float.nan);
  ok ctx "dom float" (Dom.float 1.5) (fun df ->
      ok ctx "get_num f" (Dom.get_number df) (fun _ -> ()));
  err_code ctx "dom dec nan" Error.Numeric_overflow (Dom.decimal Decimal.nan);
  err_code ctx "dom bad raw_num" Error.Parse (Dom.raw_number "+bad");
  ok ctx "dom raw_num" (Dom.raw_number "1e200") (fun dr ->
      ok ctx "get_num raw" (Dom.get_number dr) (fun _ -> ()));
  ok ctx "dom bytes" (Dom.bytes (Bytes.of_string "x\x00y")) (fun dbs ->
      ok ctx "get_bytes" (Dom.get_bytes dbs) (fun b ->
          R.assert_bytes_eq ctx "x0y" (Bytes.of_string "x\x00y") b);
      ok ctx "get_str" (Dom.get_string dbs) (fun s ->
          R.assert_string_eq ctx "x0y s" "x\x00y" s));

  (*Dom.Obj & Dom.Arr + Seq + serialize_to_bigstring + spans *)
  ok ctx "empty_object" (Dom.empty_object ()) (fun root ->
      ok ctx "obj view" (Dom.Obj.of_dom root) (fun obj ->
          ok ctx "v1" (Dom.int 10) (fun v1 ->
              ok ctx "set a" (Dom.Obj.set obj "a" v1) (fun () -> ());
              ok ctx "dotset b.c" (Dom.Obj.dotset obj "b.c" v1) (fun () -> ()));
          ok ctx "len 2" (Dom.Obj.length obj) (fun n ->
              R.assert_int_eq ctx "2" 2 n);
          ok ctx "has a" (Dom.Obj.has obj "a") (fun h -> R.assert_true ctx "h" h);
          ok ctx "dothas b.c" (Dom.Obj.dothas obj "b.c") (fun h ->
              R.assert_true ctx "dh" h);
          ok ctx "entry_at 0" (Dom.Obj.entry_at obj 0) (fun (k, _) ->
              R.assert_string_eq ctx "a" "a" k);
          ok ctx "get a" (Dom.Obj.get obj "a") (fun _ -> ());
          ok ctx "get_opt some" (Dom.Obj.get_opt obj "a") (fun o ->
              R.assert_true ctx "some" (Option.is_some o));
          ok ctx "get_opt none" (Dom.Obj.get_opt obj "nope") (fun o ->
              R.assert_true ctx "none" (Option.is_none o));
          ok ctx "dotget b.c" (Dom.Obj.dotget obj "b.c") (fun _ -> ());
          ok ctx "keys" (Dom.Obj.keys obj) (fun ks ->
              R.assert_int_eq ctx "2 keys" 2 (List.length ks));
          ok ctx "to_list" (Dom.Obj.to_list obj) (fun ls ->
              R.assert_int_eq ctx "2 entries" 2 (List.length ls));
          let seq_items = List.of_seq (Dom.Obj.to_seq obj) in
          R.assert_int_eq ctx "seq 2" 2 (List.length seq_items);
          ok ctx "to_dom" (Dom.Obj.to_dom obj) (fun dn ->
              ok ctx "equals" (Dom.equals root dn) (fun eq ->
                  R.assert_true ctx "eq" eq);
              ok ctx "deep_copy" (Dom.deep_copy dn) (fun cp ->
                  ok ctx "cp eq" (Dom.equals root cp) (fun eq ->
                      R.assert_true ctx "cp eq" eq)));

          (* Epoch invalidation on remove / dotremove / clear *)
          ok ctx "borrow child" (Dom.Obj.get obj "a") (fun stale_child ->
              ok ctx "dotremove b.c" (Dom.Obj.dotremove obj "b.c") (fun () -> ());
              err_code ctx "stale child invalidated" Error.Invalidated_handle
                (Dom.get_int stale_child));
          ok ctx "remove a" (Dom.Obj.remove obj "a") (fun () -> ());
          ok ctx "clear obj" (Dom.Obj.clear obj) (fun () -> ());
          ok ctx "close obj" (Dom.Obj.close obj) (fun () -> ());
          err_code ctx "closed obj get_opt" Error.Closed_handle
            (Dom.Obj.get_opt obj "a");
          let closed_seq = List.of_seq (Dom.Obj.to_seq obj) in
          R.assert_int_eq ctx "closed seq err item" 1 (List.length closed_seq)));

  ok ctx "empty_array" (Dom.empty_array ()) (fun root ->
      ok ctx "kind arr" (Dom.get_kind root) (fun _ -> ());
      ok ctx "arr view" (Dom.Arr.of_dom root) (fun arr ->
          ok ctx "v1" (Dom.string "x") (fun vx ->
              ok ctx "v2" (Dom.string "y") (fun vy ->
                  ok ctx "append" (Dom.Arr.append arr vx) (fun () -> ());
                  ok ctx "insert 0" (Dom.Arr.insert arr 0 vy) (fun () -> ());
                  ok ctx "replace 1" (Dom.Arr.replace arr 1 vy) (fun () -> ())));
          ok ctx "arr len" (Dom.Arr.length arr) (fun n ->
              R.assert_int_eq ctx "2" 2 n);
          ok ctx "arr get 0" (Dom.Arr.get arr 0) (fun ch ->
              ok ctx "arr remove 1" (Dom.Arr.remove arr 1) (fun () -> ());
              err_code ctx "arr epoch invalid" Error.Invalidated_handle
                (Dom.get_string ch));
          ok ctx "arr to_list" (Dom.Arr.to_list arr) (fun xs ->
              R.assert_int_eq ctx "1" 1 (List.length xs));
          ok ctx "arr to_array" (Dom.Arr.to_array arr) (fun xa ->
              R.assert_int_eq ctx "1" 1 (Array.length xa));
          let aseq = List.of_seq (Dom.Arr.to_seq arr) in
          R.assert_int_eq ctx "arr seq 1" 1 (List.length aseq);
          ok ctx "arr to_dom" (Dom.Arr.to_dom arr) (fun _ -> ());
          ok ctx "arr clear" (Dom.Arr.clear arr) (fun () -> ());
          ok ctx "arr close" (Dom.Arr.close arr) (fun () -> ());
          let cseq = List.of_seq (Dom.Arr.to_seq arr) in
          R.assert_int_eq ctx "closed arr seq" 1 (List.length cseq)));

  (* GC root retention: drop parent DOM & run Gc.full_major () while child lives *)
  let retained_child =
    match Dom.parse_string ~source:"mem.json" "{\"nested\":{\"val\":777}}" with
    | Error e ->
        R.fail ctx (Error.to_string e);
        None
    | Ok parent -> (
        match Dom.Obj.of_dom parent with
        | Error e ->
            R.fail ctx (Error.to_string e);
            None
        | Ok pobj -> (
            match Dom.Obj.dotget pobj "nested.val" with
            | Error e ->
                R.fail ctx (Error.to_string e);
                None
            | Ok ch -> Some ch))
  in
  Gc.full_major ();
  Gc.compact ();
  (match retained_child with
  | None -> ()
  | Some ch ->
      ok ctx "child survives parent GC" (Dom.get_int ch) (fun n ->
          R.assert_int_eq ctx "777" 777 n);
      ok ctx "get_span default" (Dom.get_span ch) (fun _ -> ());
      ok ctx "get_span on child" (Dom.get_span ~source:"mem.json" ch)
        (fun sp ->
          R.assert_string_eq ctx "src" "mem.json" sp.Ocaml_serde.Span.source));

  (* Bigstring parse + serialize_to_bigstring bounds & capacity *)
  let bs_in = Payload.bigstring_of_string "  {\"k\":123}  " in
  ok ctx "bs slice" (Payload.of_bigstring_slice ~pos:2 ~len:9 bs_in) (fun p ->
      ok ctx "Dom.parse bs" (Dom.parse p) (fun node ->
          ok ctx "alloc bs_out" (Payload.create_bigstring 64) (fun bs_out ->
              err_code ctx "neg offset" Error.Out_of_bounds
                (Dom.serialize_to_bigstring ~offset:(-1) node bs_out);
              err_code ctx "neg len" Error.Out_of_bounds
                (Dom.serialize_to_bigstring ~len:(-1) node bs_out);
              err_code ctx "oob len" Error.Out_of_bounds
                (Dom.serialize_to_bigstring ~offset:60 ~len:10 node bs_out);
              err_code ctx "too small" Error.Buffer_too_small
                (Dom.serialize_to_bigstring ~len:3 node bs_out);
              ok ctx "ser bs compact"
                (Dom.serialize_to_bigstring ~offset:4 node bs_out) (fun n ->
                  ok ctx "slice str"
                    (Payload.bigstring_to_string ~pos:4 ~len:n bs_out)
                    (fun s -> R.assert_string_eq ctx "compact" "{\"k\":123}" s));
              ok ctx "ser bs canon"
                (Dom.serialize_to_bigstring ~canonical:true node bs_out)
                (fun n -> R.assert_true ctx "n>0" (n > 0));
              ok ctx "ser bs pretty"
                (Dom.serialize_to_bigstring ~pretty:true node bs_out)
                (fun n -> R.assert_true ctx "n>0" (n > 0)))));
  let bytes_p = Payload.of_bytes (Bytes.of_string "[1,2]") in
  ok ctx "Dom.parse bytes" (Dom.parse bytes_p) (fun _ -> ());

  let tmp_f =
    Filename.concat (Filename.get_temp_dir_name ())
      (Printf.sprintf "serde_dom_%d.json" (Unix.getpid ()))
  in
  ok ctx "dom str" (Dom.string "disk") (fun ds ->
      ok ctx "write compact" (Dom.write_file tmp_f ds) (fun () -> ()));
  ok ctx "parse_file strict" (Dom.parse_file tmp_f) (fun d ->
      ok ctx "read disk" (Dom.get_string d) (fun s ->
          R.assert_string_eq ctx "disk" "disk" s));
  ok ctx "parse_file jsonc"
    (Dom.parse_file ~options:Parse_options.jsonc tmp_f) (fun _ -> ());
  Sys.remove tmp_f;

  (* Dom.Internal & Json_value.Internal helpers *)
  ok ctx "dom int 5" (Dom.int 5) (fun d5 ->
      let raw = Dom.Internal.raw_node d5 in
      let _ = Dom.Internal.wrap_owned_rw raw in
      let _ = Dom.Internal.wrap_borrowed_ro raw in
      let _ = Dom.Internal.wrap_borrowed_rw raw in
      let _ = Dom.Internal.wrap_borrowed raw in
      ok ctx "jv of_raw_node" (J.Internal.of_raw_node raw) (fun jv ->
          ok ctx "jv to_raw_node" (J.Internal.to_raw_node jv) (fun raw2 ->
              let wrapped = Dom.Internal.wrap_owned_rw raw2 in
              ok ctx "close wrapped" (Dom.close wrapped) (fun () -> ()))));

  (* Raw_ptr zero-copy c-rest-framework handoff *)
  err_code ctx "take 0n" Error.Invalid_argument (Raw_ptr.take_json_value 0n);
  err_code ctx "borrow_ro 0n" Error.Invalid_argument
    (Raw_ptr.borrow_json_value_ro 0n);
  err_code ctx "borrow_rw 0n" Error.Invalid_argument
    (Raw_ptr.borrow_json_value_rw 0n);
  ok ctx "make handoff dom" (Dom.parse_string "{\"rest\":42}") (fun owned ->
      ok ctx "as_ptr" (Raw_ptr.as_json_value_ptr owned) (fun p0 ->
          R.assert_false ctx "non-null" (Nativeint.equal p0 0n));
      ok ctx "into_ptr" (Raw_ptr.into_json_value_ptr owned) (fun raw_jv ->
          err_code ctx "owned invalidated after into_ptr"
            Error.Invalidated_handle (Dom.get_kind owned);
          ok ctx "borrow_ro" (Raw_ptr.borrow_json_value_ro raw_jv) (fun bro ->
              ok ctx "ro to_str" (Dom.to_string bro) (fun s ->
                  R.assert_string_eq ctx "rest" "{\"rest\":42}" s);
              ok ctx "close bro" (Dom.close bro) (fun () -> ()));
          ok ctx "borrow_rw" (Raw_ptr.borrow_json_value_rw raw_jv) (fun brw ->
              ok ctx "rw obj" (Dom.Obj.of_dom brw) (fun bo ->
                  ok ctx "v99" (Dom.int 99) (fun v99 ->
                      ok ctx "mutate borrowed rw" (Dom.Obj.set bo "rest" v99)
                        (fun () -> ())));
              ok ctx "close brw" (Dom.close brw) (fun () -> ()));
          ok ctx "take_json_value" (Raw_ptr.take_json_value raw_jv)
            (fun reclaimed ->
              ok ctx "verify 99" (Dom.to_string reclaimed) (fun s ->
                  R.assert_string_eq ctx "99" "{\"rest\":99}" s);
              ok ctx "close reclaimed" (Dom.close reclaimed) (fun () -> ()))))

(** Executes all test cases in [test_json_value_and_dom].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "json_value_and_dom"
    [
      { R.name = "json_value_ast"; fn = test_json_value_ast };
      {
        R.name = "dom_gc_epoch_and_raw_ptr";
        fn = test_dom_gc_epoch_and_raw_ptr;
      };
    ]

(** Process entrypoint for [test_json_value_and_dom]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
