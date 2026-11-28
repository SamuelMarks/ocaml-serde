(** Exhaustive parity, enum/POD view, dynamic loader, and error-lifting unit suite for {!Ocaml_serde_ctypes} against {!Ocaml_serde.Raw_ffi}. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

(** Alias for {!Ocaml_serde.Raw_ffi}. *)
module Raw = Ocaml_serde.Raw_ffi

(** Alias for {!Ocaml_serde_ctypes}. *)
module Ct = Ocaml_serde_ctypes

(** Asserts an [Ok] result carrying {!Error.t}.
    @param ctx Assertion context.
    @param label Diagnostic label.
    @param res Result under test.
    @param k Continuation invoked on [Ok].
    @return [()]. *)
let ok ctx label res k = R.assert_ok ~pp_err:Error.pp ctx label res k

(** Asserts an [Ok] result directly from a {!Ct} FFI call.
    @param ctx Assertion context.
    @param label Diagnostic label.
    @param res Ctypes FFI result under test.
    @param k Continuation invoked on [Ok].
    @return [()]. *)
let ct_ok ctx label res k =
  R.assert_ok
    ~pp_err:(fun fmt ce -> Error.pp fmt (Ct.to_serde_error ce))
    ctx label res k

(** Asserts an [Error] result directly from a {!Ct} FFI call.
    @param ctx Assertion context.
    @param label Diagnostic label.
    @param res Ctypes FFI result expected to fail.
    @return [()]. *)
let ct_err ctx label res =
  R.assert_err ctx label res (fun ce ->
      let mapped = Ct.to_serde_error ce in
      R.assert_true ctx (label ^ " msg") (String.length mapped.Error.message > 0))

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

(** Releases a heap C string returned by a {!Ct} serializer.
    @param ctx Assertion context.
    @param p Heap character pointer.
    @return [()]. *)
let free_cstr ctx p = ct_ok ctx "free_cstring" (Ct.ocaml_serde_free_cstring p) (fun () -> ())

(** Exercises all 7 Ctypes enum modules ([of_int], [to_int], [to_result], and [t_view]) across all valid and unknown codes.
    @param ctx Assertion context.
    @return [()]. *)
let exercise_all_enum_modules ctx =
  let codes = List.init 32 (fun i -> i - 1) @ [ 999 ] in
  List.iter
    (fun c ->
      let e1 = Ct.Ocaml_serde_error.of_int c in
      R.assert_int_eq ctx "err enum" c (Ct.Ocaml_serde_error.to_int e1);
      R.assert_true ctx "err to_result"
        (Bool.equal (Int.equal c 0)
           (Result.is_ok (Ct.Ocaml_serde_error.to_result e1 ())));
      let p1 = Ctypes.allocate Ct.Ocaml_serde_error.t_view e1 in
      R.assert_int_eq ctx "err view" c (Ct.Ocaml_serde_error.to_int (Ctypes.(!@) p1));

      let e2 = Ct.Ocaml_serde_json_kind.of_int c in
      R.assert_int_eq ctx "jkind enum" c (Ct.Ocaml_serde_json_kind.to_int e2);
      R.assert_true ctx "jkind to_result"
        (Bool.equal (Int.equal c 0)
           (Result.is_ok (Ct.Ocaml_serde_json_kind.to_result e2 ())));
      let p2 = Ctypes.allocate Ct.Ocaml_serde_json_kind.t_view e2 in
      R.assert_int_eq ctx "jkind view" c
        (Ct.Ocaml_serde_json_kind.to_int (Ctypes.(!@) p2));

      let e3 = Ct.Ocaml_serde_num_kind.of_int c in
      R.assert_int_eq ctx "nkind enum" c (Ct.Ocaml_serde_num_kind.to_int e3);
      R.assert_true ctx "nkind to_result"
        (Bool.equal (Int.equal c 0)
           (Result.is_ok (Ct.Ocaml_serde_num_kind.to_result e3 ())));
      let p3 = Ctypes.allocate Ct.Ocaml_serde_num_kind.t_view e3 in
      R.assert_int_eq ctx "nkind view" c
        (Ct.Ocaml_serde_num_kind.to_int (Ctypes.(!@) p3));

      let e4 = Ct.Ocaml_serde_case_rule.of_int c in
      R.assert_int_eq ctx "crule enum" c (Ct.Ocaml_serde_case_rule.to_int e4);
      R.assert_true ctx "crule to_result"
        (Bool.equal (Int.equal c 0)
           (Result.is_ok (Ct.Ocaml_serde_case_rule.to_result e4 ())));
      let p4 = Ctypes.allocate Ct.Ocaml_serde_case_rule.t_view e4 in
      R.assert_int_eq ctx "crule view" c
        (Ct.Ocaml_serde_case_rule.to_int (Ctypes.(!@) p4));

      let e5 = Ct.Ocaml_serde_field_kind.of_int c in
      R.assert_int_eq ctx "fkind enum" c (Ct.Ocaml_serde_field_kind.to_int e5);
      R.assert_true ctx "fkind to_result"
        (Bool.equal (Int.equal c 0)
           (Result.is_ok (Ct.Ocaml_serde_field_kind.to_result e5 ())));
      let p5 = Ctypes.allocate Ct.Ocaml_serde_field_kind.t_view e5 in
      R.assert_int_eq ctx "fkind view" c
        (Ct.Ocaml_serde_field_kind.to_int (Ctypes.(!@) p5));

      let e6 = Ct.Ocaml_serde_sql_dialect.of_int c in
      R.assert_int_eq ctx "dial enum" c (Ct.Ocaml_serde_sql_dialect.to_int e6);
      R.assert_true ctx "dial to_result"
        (Bool.equal (Int.equal c 0)
           (Result.is_ok (Ct.Ocaml_serde_sql_dialect.to_result e6 ())));
      let p6 = Ctypes.allocate Ct.Ocaml_serde_sql_dialect.t_view e6 in
      R.assert_int_eq ctx "dial view" c
        (Ct.Ocaml_serde_sql_dialect.to_int (Ctypes.(!@) p6));

      let e7 = Ct.Ocaml_serde_sql_cell_kind.of_int c in
      R.assert_int_eq ctx "ckind enum" c (Ct.Ocaml_serde_sql_cell_kind.to_int e7);
      R.assert_true ctx "ckind to_result"
        (Bool.equal (Int.equal c 0)
           (Result.is_ok (Ct.Ocaml_serde_sql_cell_kind.to_result e7 ())));
      let p7 = Ctypes.allocate Ct.Ocaml_serde_sql_cell_kind.t_view e7 in
      R.assert_int_eq ctx "ckind view" c
        (Ct.Ocaml_serde_sql_cell_kind.to_int (Ctypes.(!@) p7)))
    codes

(** Exercises POD struct descriptors, companion ABI stubs, and all DOM node/object/array FFI wrappers on both [Ok] and [Error] paths.
    @param ctx Assertion context.
    @return [()]. *)
let exercise_dom_and_query_wrappers ctx =
  let ffi_err = Ctypes.make Ct.cdd_ffi_error_t in
  Ctypes.setf ffi_err Ct.cdd_ffi_error_t_code 2;
  Ctypes.setf ffi_err Ct.cdd_ffi_error_t_message (Some "sample");
  R.assert_int_eq ctx "ffi_err code" 2
    (Ctypes.getf ffi_err Ct.cdd_ffi_error_t_code);
  R.assert_int_eq ctx "stub_abi_version" 1 (Ct.Stubs.stub_abi_version ());
  R.assert_int_eq ctx "stub_ping_ver" 0 (Ct.Stubs.stub_ping_ocaml_serde_version ());

  let raw_ver = Error.lift_ffi (Raw.ocaml_serde_version ()) in
  let ct_ver = Ct.lift_result (Ct.ocaml_serde_version ()) in
  ok ctx "raw version" raw_ver (fun rv ->
      ok ctx "ctypes version" ct_ver (fun cv_ptr ->
          let cv = Ctypes.coerce (Ctypes.ptr Ctypes.char) Ctypes.string cv_ptr in
          R.assert_string_eq ctx "version parity" rv cv));

  ct_ok ctx "err_to_str"
    (Ct.ocaml_serde_error_to_string `OCAML_SERDE_OK)
    (fun p ->
      let s = Ctypes.coerce (Ctypes.ptr Ctypes.char) Ctypes.string p in
      R.assert_string_eq ctx "ok" "ok" s);
  ct_ok ctx "err_from_cdd" (Ct.ocaml_serde_error_from_cdd 0l) (fun tag ->
      R.assert_int_eq ctx "0" 0 (Ct.Ocaml_serde_error.to_int tag));
  ct_ok ctx "reset_alloc0" (Ct.ocaml_serde_test_reset_alloc ()) (fun _ -> ());
  free_cstr ctx (Ctypes.from_voidp Ctypes.char Ctypes.null);

  let null_node = Ctypes.from_voidp Ct.ocaml_serde_node_t Ctypes.null in
  let null_obj = Ctypes.from_voidp Ct.ocaml_serde_obj_t Ctypes.null in
  let null_arr = Ctypes.from_voidp Ct.ocaml_serde_arr_t Ctypes.null in
  let null_push = Ctypes.from_voidp Ct.ocaml_serde_push_t Ctypes.null in

  (* Deterministic OOM failure paths on 0-arg / non-pointer constructors *)
  let run_oom1 label f =
    ct_ok ctx (label ^ " arm") (Ct.ocaml_serde_test_set_fail_alloc_at 1l) (fun () -> ());
    ct_err ctx (label ^ " oom") (f ());
    ct_ok ctx (label ^ " disarm") (Ct.ocaml_serde_test_set_fail_alloc_at 0l)
      (fun () -> ())
  in
  run_oom1 "new_null" Ct.ocaml_serde_node_new_null;
  run_oom1 "new_bool" (fun () -> Ct.ocaml_serde_node_new_bool 1l);
  run_oom1 "new_i64" (fun () -> Ct.ocaml_serde_node_new_i64 1L);
  run_oom1 "new_u64" (fun () -> Ct.ocaml_serde_node_new_u64 Unsigned.UInt64.one);
  run_oom1 "new_bytes" (fun () ->
      Ct.ocaml_serde_node_new_bytes "ab" (Unsigned.Size_t.of_int 2));
  run_oom1 "new_obj" Ct.ocaml_serde_node_new_object;
  run_oom1 "new_arr" Ct.ocaml_serde_node_new_array;
  run_oom1 "push_new" Ct.ocaml_serde_push_new;
  run_oom1 "ptr_esc" (fun () -> Ct.ocaml_serde_pointer_escape "a/b");

  ct_err ctx "new_float nan" (Ct.ocaml_serde_node_new_float Float.nan);
  ct_err ctx "new_i128 null"
    (Ct.ocaml_serde_node_new_i128
       (Ctypes.from_voidp Ct.ocaml_serde_i128_pod_t Ctypes.null));
  ct_err ctx "new_u128 null"
    (Ct.ocaml_serde_node_new_u128
       (Ctypes.from_voidp Ct.ocaml_serde_u128_pod_t Ctypes.null));
  ct_err ctx "new_raw_num bad" (Ct.ocaml_serde_node_new_raw_number "bad");

  let i128_v = Ctypes.make Ct.ocaml_serde_i128_pod in
  Ctypes.setf i128_v Ct.ocaml_serde_i128_pod_i128_low
    (Unsigned.UInt64.of_int 77);
  Ctypes.setf i128_v Ct.ocaml_serde_i128_pod_i128_high (-1L);
  let i128_p = Ctypes.allocate Ct.ocaml_serde_i128_pod_t i128_v in

  let u128_v = Ctypes.make Ct.ocaml_serde_u128_pod in
  Ctypes.setf u128_v Ct.ocaml_serde_u128_pod_u128_low
    (Unsigned.UInt64.of_int 88);
  Ctypes.setf u128_v Ct.ocaml_serde_u128_pod_u128_high Unsigned.UInt64.one;
  let u128_p = Ctypes.allocate Ct.ocaml_serde_u128_pod_t u128_v in

  ct_ok ctx "new_null ok" (Ct.ocaml_serde_node_new_null ()) (fun n_null ->
  ct_ok ctx "new_bool ok" (Ct.ocaml_serde_node_new_bool 1l) (fun n_bool ->
  ct_ok ctx "new_flt ok" (Ct.ocaml_serde_node_new_float 3.5) (fun n_flt ->
  ct_ok ctx "new_i64 ok" (Ct.ocaml_serde_node_new_i64 (-42L)) (fun n_i64 ->
  ct_ok ctx "new_u64 ok"
    (Ct.ocaml_serde_node_new_u64 (Unsigned.UInt64.of_int 42))
    (fun n_u64 ->
  ct_ok ctx "new_i128 ok" (Ct.ocaml_serde_node_new_i128 i128_p) (fun n_i128 ->
  ct_ok ctx "new_u128 ok" (Ct.ocaml_serde_node_new_u128 u128_p) (fun n_u128 ->
  ct_ok ctx "new_raw ok" (Ct.ocaml_serde_node_new_raw_number "12.50")
    (fun n_raw ->
  ct_ok ctx "new_bytes ok"
    (Ct.ocaml_serde_node_new_bytes "hi" (Unsigned.Size_t.of_int 2))
    (fun n_str ->
  ct_ok ctx "new_obj ok" (Ct.ocaml_serde_node_new_object ()) (fun n_obj ->
  ct_ok ctx "new_arr ok" (Ct.ocaml_serde_node_new_array ()) (fun n_arr ->
    ct_ok ctx "deep_copy ok" (Ct.ocaml_serde_node_deep_copy n_bool) (fun nc ->
        ct_ok ctx "close nc" (Ct.ocaml_serde_node_close nc) (fun () -> ()));
    ct_err ctx "deep_copy err" (Ct.ocaml_serde_node_deep_copy null_node);

    ct_ok ctx "equals ok" (Ct.ocaml_serde_node_equals n_bool n_bool) (fun eq ->
        R.assert_int32_eq ctx "eq=1" 1l eq);
    ct_err ctx "equals err" (Ct.ocaml_serde_node_equals null_node n_bool);

    ct_ok ctx "get_kind ok" (Ct.ocaml_serde_node_get_kind n_bool) (fun _ -> ());
    ct_err ctx "get_kind err" (Ct.ocaml_serde_node_get_kind null_node);

    ct_ok ctx "get_num_kind ok" (Ct.ocaml_serde_node_get_num_kind n_i64)
      (fun _ -> ());
    ct_err ctx "get_num_kind err" (Ct.ocaml_serde_node_get_num_kind n_bool);

    ct_ok ctx "get_bool ok" (Ct.ocaml_serde_node_get_bool n_bool) (fun _ -> ());
    ct_err ctx "get_bool err" (Ct.ocaml_serde_node_get_bool n_i64);

    ct_ok ctx "get_float ok" (Ct.ocaml_serde_node_get_float n_flt) (fun _ -> ());
    ct_err ctx "get_float err" (Ct.ocaml_serde_node_get_float n_bool);

    ct_ok ctx "get_i64 ok" (Ct.ocaml_serde_node_get_i64 n_i64) (fun _ -> ());
    ct_err ctx "get_i64 err" (Ct.ocaml_serde_node_get_i64 n_bool);

    ct_ok ctx "get_u64 ok" (Ct.ocaml_serde_node_get_u64 n_u64) (fun _ -> ());
    ct_err ctx "get_u64 err" (Ct.ocaml_serde_node_get_u64 n_bool);

    ct_ok ctx "get_i128 ok" (Ct.ocaml_serde_node_get_i128 n_i128) (fun _ -> ());
    ct_err ctx "get_i128 err" (Ct.ocaml_serde_node_get_i128 n_bool);

    ct_ok ctx "get_u128 ok" (Ct.ocaml_serde_node_get_u128 n_u128) (fun _ -> ());
    ct_err ctx "get_u128 err" (Ct.ocaml_serde_node_get_u128 n_bool);

    ct_ok ctx "get_raw ok" (Ct.ocaml_serde_node_get_raw_number n_raw)
      (fun p -> free_cstr ctx p);
    ct_err ctx "get_raw err" (Ct.ocaml_serde_node_get_raw_number n_bool);

    ct_ok ctx "get_bytes ok" (Ct.ocaml_serde_node_get_bytes n_str)
      (fun (bp, _len) ->
        free_cstr ctx
          (Ctypes.coerce (Ctypes.ptr Ctypes.uint8_t) (Ctypes.ptr Ctypes.char) bp));
    ct_err ctx "get_bytes err" (Ct.ocaml_serde_node_get_bytes n_bool);

    ct_ok ctx "get_loc ok" (Ct.ocaml_serde_node_get_location n_bool)
      (fun loc ->
        let _ = Ctypes.getf loc Ct.ocaml_serde_loc_pod_loc_line in
        let _ = Ctypes.getf loc Ct.ocaml_serde_loc_pod_loc_column in
        let _ = Ctypes.getf loc Ct.ocaml_serde_loc_pod_loc_byte_offset in
        ());
    ct_err ctx "get_loc err" (Ct.ocaml_serde_node_get_location null_node);

    (* Zero-copy raw JSON_Value* pointer handoff *)
    ct_err ctx "as_ptr err" (Ct.ocaml_serde_node_as_ptr null_node);
    ct_err ctx "into_ptr err" (Ct.ocaml_serde_node_into_ptr null_node);
    ct_err ctx "borrow_ptr err"
      (Ct.ocaml_serde_node_borrow_ptr Unsigned.Size_t.zero 0l);
    ct_err ctx "take_ptr err"
      (Ct.ocaml_serde_node_take_ptr Unsigned.Size_t.zero);
    ct_ok ctx "xfer node" (Ct.ocaml_serde_node_new_i64 9L) (fun nx ->
        ct_ok ctx "as_ptr ok" (Ct.ocaml_serde_node_as_ptr nx) (fun addr ->
            ct_ok ctx "borrow_ptr ok"
              (Ct.ocaml_serde_node_borrow_ptr addr 0l)
              (fun nb ->
                ct_ok ctx "close nb" (Ct.ocaml_serde_node_close nb)
                  (fun () -> ())));
        ct_ok ctx "into_ptr ok" (Ct.ocaml_serde_node_into_ptr nx) (fun oaddr ->
            ct_ok ctx "close invalidated nx" (Ct.ocaml_serde_node_close nx)
              (fun () -> ());
            ct_ok ctx "take_ptr ok" (Ct.ocaml_serde_node_take_ptr oaddr)
              (fun nt ->
                ct_ok ctx "close nt" (Ct.ocaml_serde_node_close nt)
                  (fun () -> ()))));

    (* Object operations *)
    ct_err ctx "as_obj err" (Ct.ocaml_serde_node_as_object n_bool);
    ct_ok ctx "as_obj ok" (Ct.ocaml_serde_node_as_object n_obj) (fun oh ->
        ct_ok ctx "obj_to_node ok" (Ct.ocaml_serde_obj_to_node oh) (fun on ->
            ct_ok ctx "close on" (Ct.ocaml_serde_node_close on) (fun () -> ()));
        ct_err ctx "obj_to_node err" (Ct.ocaml_serde_obj_to_node null_obj);

        ct_ok ctx "obj_set ok" (Ct.ocaml_serde_obj_set oh "k" 0l n_bool)
          (fun () -> ());
        ct_err ctx "obj_set err" (Ct.ocaml_serde_obj_set null_obj "k" 0l n_bool);

        ct_ok ctx "obj_count ok" (Ct.ocaml_serde_obj_count oh) (fun _ -> ());
        ct_err ctx "obj_count err" (Ct.ocaml_serde_obj_count null_obj);

        ct_ok ctx "obj_entry_at ok"
          (Ct.ocaml_serde_obj_entry_at oh Unsigned.Size_t.zero)
          (fun (kp, vn) ->
            free_cstr ctx kp;
            ct_ok ctx "close vn" (Ct.ocaml_serde_node_close vn) (fun () -> ()));
        ct_err ctx "obj_entry_at err"
          (Ct.ocaml_serde_obj_entry_at oh (Unsigned.Size_t.of_int 99));

        ct_ok ctx "obj_has ok" (Ct.ocaml_serde_obj_has oh "k" 0l) (fun _ -> ());
        ct_err ctx "obj_has err" (Ct.ocaml_serde_obj_has null_obj "k" 0l);

        ct_ok ctx "obj_get ok" (Ct.ocaml_serde_obj_get oh "k" 0l) (fun gv ->
            ct_ok ctx "close gv" (Ct.ocaml_serde_node_close gv) (fun () -> ()));
        ct_err ctx "obj_get err" (Ct.ocaml_serde_obj_get oh "missing" 0l);

        ct_ok ctx "obj_remove ok" (Ct.ocaml_serde_obj_remove oh "k" 0l)
          (fun () -> ());
        ct_err ctx "obj_remove err" (Ct.ocaml_serde_obj_remove oh "missing" 0l);

        ct_ok ctx "obj_clear ok" (Ct.ocaml_serde_obj_clear oh) (fun () -> ());
        ct_err ctx "obj_clear err" (Ct.ocaml_serde_obj_clear null_obj);

        ct_ok ctx "obj_close ok" (Ct.ocaml_serde_obj_close oh) (fun () -> ()));

    (* Array operations *)
    ct_err ctx "as_arr err" (Ct.ocaml_serde_node_as_array n_bool);
    ct_ok ctx "as_arr ok" (Ct.ocaml_serde_node_as_array n_arr) (fun ah ->
        ct_ok ctx "arr_to_node ok" (Ct.ocaml_serde_arr_to_node ah) (fun an ->
            ct_ok ctx "close an" (Ct.ocaml_serde_node_close an) (fun () -> ()));
        ct_err ctx "arr_to_node err" (Ct.ocaml_serde_arr_to_node null_arr);

        ct_ok ctx "arr_append ok" (Ct.ocaml_serde_arr_append ah n_bool)
          (fun () -> ());
        ct_err ctx "arr_append err" (Ct.ocaml_serde_arr_append null_arr n_bool);

        ct_ok ctx "arr_insert ok"
          (Ct.ocaml_serde_arr_insert ah Unsigned.Size_t.zero n_i64)
          (fun () -> ());
        ct_err ctx "arr_insert err"
          (Ct.ocaml_serde_arr_insert ah (Unsigned.Size_t.of_int 99) n_i64);

        ct_ok ctx "arr_replace ok"
          (Ct.ocaml_serde_arr_replace ah Unsigned.Size_t.zero n_flt)
          (fun () -> ());
        ct_err ctx "arr_replace err"
          (Ct.ocaml_serde_arr_replace ah (Unsigned.Size_t.of_int 99) n_flt);

        ct_ok ctx "arr_count ok" (Ct.ocaml_serde_arr_count ah) (fun _ -> ());
        ct_err ctx "arr_count err" (Ct.ocaml_serde_arr_count null_arr);

        ct_ok ctx "arr_get ok"
          (Ct.ocaml_serde_arr_get ah Unsigned.Size_t.zero)
          (fun ge ->
            ct_ok ctx "close ge" (Ct.ocaml_serde_node_close ge) (fun () -> ()));
        ct_err ctx "arr_get err"
          (Ct.ocaml_serde_arr_get ah (Unsigned.Size_t.of_int 99));

        ct_ok ctx "arr_remove ok"
          (Ct.ocaml_serde_arr_remove ah Unsigned.Size_t.zero)
          (fun () -> ());
        ct_err ctx "arr_remove err"
          (Ct.ocaml_serde_arr_remove ah (Unsigned.Size_t.of_int 99));

        ct_ok ctx "arr_clear ok" (Ct.ocaml_serde_arr_clear ah) (fun () -> ());
        ct_err ctx "arr_clear err" (Ct.ocaml_serde_arr_clear null_arr);

        ct_ok ctx "arr_close ok" (Ct.ocaml_serde_arr_close ah) (fun () -> ()));

    (* Parse, Serialize, Pointer, JSONPath, Patch, Schema, NDJSON, Push, Case *)
    let po = Ctypes.make Ct.ocaml_serde_parse_opts_pod in
    Ctypes.setf po Ct.ocaml_serde_parse_opts_pod_po_allow_comments 1l;
    Ctypes.setf po Ct.ocaml_serde_parse_opts_pod_po_allow_trailing_commas 1l;
    Ctypes.setf po Ct.ocaml_serde_parse_opts_pod_po_reject_duplicate_keys 1l;
    Ctypes.setf po Ct.ocaml_serde_parse_opts_pod_po_max_depth 64l;
    let opts_p = Ctypes.allocate Ct.ocaml_serde_parse_opts_pod_t po in

    ct_err ctx "parse_slice err"
      (Ct.ocaml_serde_json_parse_slice "{bad" (Unsigned.Size_t.of_int 4) opts_p);
    ct_ok ctx "parse_slice ok"
      (Ct.ocaml_serde_json_parse_slice "{\"a\":[1,2]}"
         (Unsigned.Size_t.of_int 11) opts_p)
      (fun (n_doc, perr) ->
        let _ = Ctypes.getf perr Ct.ocaml_serde_parse_err_pod_pe_line in
        let _ = Ctypes.getf perr Ct.ocaml_serde_parse_err_pod_pe_column in
        let _ = Ctypes.getf perr Ct.ocaml_serde_parse_err_pod_pe_byte_offset in

        let bs_in = Ctypes.CArray.make Ctypes.uint8_t 4 in
        Ctypes.CArray.set bs_in 0 (Unsigned.UInt8.of_int (Char.code '{'));
        Ctypes.CArray.set bs_in 1 (Unsigned.UInt8.of_int (Char.code '}'));
        ct_ok ctx "parse_bs ok"
          (Ct.ocaml_serde_json_parse_bigstring
             (Ctypes.CArray.start bs_in)
             Unsigned.Size_t.zero (Unsigned.Size_t.of_int 2) opts_p)
          (fun (n_bs, _) ->
            ct_ok ctx "close n_bs" (Ct.ocaml_serde_node_close n_bs)
              (fun () -> ()));
        ct_err ctx "parse_bs err"
          (Ct.ocaml_serde_json_parse_bigstring
             (Ctypes.from_voidp Ctypes.uint8_t Ctypes.null)
             Unsigned.Size_t.zero (Unsigned.Size_t.of_int 2) opts_p);

        let tmp_json = Filename.temp_file "ct_parity_" ".json" in
        Fun.protect
          ~finally:(fun () ->
            if Sys.file_exists tmp_json then Sys.remove tmp_json else ())
          (fun () ->
            ct_ok ctx "write_file ok"
              (Ct.ocaml_serde_json_write_file n_doc tmp_json 0l)
              (fun () -> ());
            ct_err ctx "write_file err"
              (Ct.ocaml_serde_json_write_file null_node tmp_json 0l);
            ct_ok ctx "parse_file ok"
              (Ct.ocaml_serde_json_parse_file tmp_json opts_p)
              (fun nf ->
                ct_ok ctx "close nf" (Ct.ocaml_serde_node_close nf)
                  (fun () -> ()));
            ct_err ctx "parse_file err"
              (Ct.ocaml_serde_json_parse_file "/nonexistent_ct_dir/x.json"
                 opts_p));

        ct_ok ctx "json_ser ok" (Ct.ocaml_serde_json_serialize n_doc 0l)
          (fun sp -> free_cstr ctx sp);
        ct_err ctx "json_ser err" (Ct.ocaml_serde_json_serialize null_node 0l);

        let bs_out = Ctypes.CArray.make Ctypes.uint8_t 64 in
        ct_ok ctx "ser_bs ok"
          (Ct.ocaml_serde_json_serialize_bigstring n_doc 0l
             (Ctypes.CArray.start bs_out)
             Unsigned.Size_t.zero
             (Unsigned.Size_t.of_int 64))
          (fun _ -> ());
        ct_err ctx "ser_bs err"
          (Ct.ocaml_serde_json_serialize_bigstring n_doc 0l
             (Ctypes.CArray.start bs_out)
             Unsigned.Size_t.zero Unsigned.Size_t.one);

        ct_ok ctx "ptr_esc ok" (Ct.ocaml_serde_pointer_escape "a/b~c")
          (fun ep -> free_cstr ctx ep);
        ct_ok ctx "ptr_unesc ok" (Ct.ocaml_serde_pointer_unescape "a~1b~0c")
          (fun up -> free_cstr ctx up);
        ct_err ctx "ptr_unesc err" (Ct.ocaml_serde_pointer_unescape "a~9b");

        ct_ok ctx "ptr_get ok" (Ct.ocaml_serde_pointer_get n_doc "/a/0")
          (fun pn ->
            ct_ok ctx "close pn" (Ct.ocaml_serde_node_close pn) (fun () -> ()));
        ct_err ctx "ptr_get err" (Ct.ocaml_serde_pointer_get n_doc "/nope");

        ct_ok ctx "ptr_set ok" (Ct.ocaml_serde_pointer_set n_doc "/b" n_bool)
          (fun () -> ());
        ct_err ctx "ptr_set err"
          (Ct.ocaml_serde_pointer_set n_doc "bad_ptr" n_bool);

        ct_ok ctx "ptr_rm ok" (Ct.ocaml_serde_pointer_remove n_doc "/b")
          (fun () -> ());
        ct_err ctx "ptr_rm err" (Ct.ocaml_serde_pointer_remove n_doc "/nope");

        ct_ok ctx "jpath ok" (Ct.ocaml_serde_jsonpath_query n_doc "$.a[*]")
          (fun qn ->
            ct_ok ctx "close qn" (Ct.ocaml_serde_node_close qn) (fun () -> ()));
        ct_err ctx "jpath err" (Ct.ocaml_serde_jsonpath_query n_doc "bad_path");

        ct_ok ctx "merge_patch ok" (Ct.ocaml_serde_merge_patch n_doc n_obj)
          (fun mn ->
            ct_ok ctx "close mn" (Ct.ocaml_serde_node_close mn) (fun () -> ()));
        ct_err ctx "merge_patch err"
          (Ct.ocaml_serde_merge_patch null_node n_obj);

        ct_err ctx "diff_patch err"
          (Ct.ocaml_serde_diff_json_patch null_node n_obj);
        ct_err ctx "apply_patch err"
          (Ct.ocaml_serde_apply_json_patch n_doc n_bool);
        ct_ok ctx "diff_patch ok" (Ct.ocaml_serde_diff_json_patch n_doc n_obj)
          (fun parr ->
            ct_ok ctx "apply_patch ok"
              (Ct.ocaml_serde_apply_json_patch n_doc parr)
              (fun patched ->
                ct_ok ctx "close patched" (Ct.ocaml_serde_node_close patched)
                  (fun () -> ()));
            ct_ok ctx "close parr" (Ct.ocaml_serde_node_close parr)
              (fun () -> ()));

        ct_ok ctx "schema_val ok" (Ct.ocaml_serde_schema_validate n_bool n_doc)
          (fun () -> ());
        ct_err ctx "schema_val err" (Ct.ocaml_serde_schema_validate n_str n_doc);

        ct_ok ctx "close n_doc" (Ct.ocaml_serde_node_close n_doc) (fun () -> ()));

    ct_ok ctx "ndjson_line ok" (Ct.ocaml_serde_ndjson_parse_line "{\"x\":1}\n")
      (fun nl ->
        ct_ok ctx "close nl" (Ct.ocaml_serde_node_close nl) (fun () -> ()));
    ct_err ctx "ndjson_line err" (Ct.ocaml_serde_ndjson_parse_line "{bad");

    ct_err ctx "ndjson_all err" (Ct.ocaml_serde_ndjson_parse_all "{bad\n");
    ct_err ctx "ndjson_ser err" (Ct.ocaml_serde_ndjson_serialize n_bool);
    ct_ok ctx "ndjson_all ok"
      (Ct.ocaml_serde_ndjson_parse_all "{\"x\":1}\n{\"x\":2}\n")
      (fun nd_arr ->
        ct_ok ctx "ndjson_ser ok" (Ct.ocaml_serde_ndjson_serialize nd_arr)
          (fun s -> free_cstr ctx s);
        ct_ok ctx "close nd_arr" (Ct.ocaml_serde_node_close nd_arr)
          (fun () -> ()));

    ct_err ctx "push_feed err"
      (Ct.ocaml_serde_push_feed null_push "[1]" (Unsigned.Size_t.of_int 3));
    ct_err ctx "push_status err" (Ct.ocaml_serde_push_status null_push);
    ct_err ctx "push_finish err" (Ct.ocaml_serde_push_finish null_push);
    ct_ok ctx "push_new ok" (Ct.ocaml_serde_push_new ()) (fun ph ->
        ct_ok ctx "push_feed ok"
          (Ct.ocaml_serde_push_feed ph "[1,2]" (Unsigned.Size_t.of_int 5))
          (fun () -> ());
        ct_ok ctx "push_status ok" (Ct.ocaml_serde_push_status ph) (fun _ -> ());
        ct_ok ctx "push_finish ok" (Ct.ocaml_serde_push_finish ph) (fun pn ->
            ct_ok ctx "close pn" (Ct.ocaml_serde_node_close pn) (fun () -> ()));
        ct_err ctx "push_finish empty err" (Ct.ocaml_serde_push_finish ph);
        ct_ok ctx "push_close ok" (Ct.ocaml_serde_push_close ph) (fun () -> ()));

    err_code ctx "ctypes bad case parse" Error.Invalid_argument
      (Ct.lift_result (Ct.ocaml_serde_case_parse "invalid_rule_name"));
    ok ctx "ctypes valid case parse"
      (Ct.lift_result (Ct.ocaml_serde_case_parse "snake_case"))
      (fun rule_tag -> R.assert_int32_eq ctx "snake_case=5" 5l rule_tag);
    ct_ok ctx "case_to_str ok" (Ct.ocaml_serde_case_to_string 5l) (fun _ -> ());
    ct_err ctx "case_to_str err" (Ct.ocaml_serde_case_to_string 999l);
    ct_ok ctx "case_xform ok" (Ct.ocaml_serde_case_transform "userId" 5l)
      (fun p -> free_cstr ctx p);
    ct_err ctx "case_xform err" (Ct.ocaml_serde_case_transform "userId" 999l);
    ct_ok ctx "str_replace ok" (Ct.ocaml_serde_str_replace "a_b" "_" "-")
      (fun p -> free_cstr ctx p);
    ct_err ctx "str_replace err" (Ct.ocaml_serde_str_replace "a_b" "" "-");

    List.iter
      (fun n ->
        ct_ok ctx "close node" (Ct.ocaml_serde_node_close n) (fun () -> ()))
      [
        n_null;
        n_bool;
        n_flt;
        n_i64;
        n_u64;
        n_i128;
        n_u128;
        n_raw;
        n_str;
        n_obj;
        n_arr;
      ])))))))))))

(** Exercises all enum reflection, struct reflection, C struct instance, and SQL FFI wrappers on both [Ok] and [Error] paths.
    @param ctx Assertion context.
    @return [()]. *)
let exercise_reflect_and_sql_wrappers ctx =
  let null_em = Ctypes.from_voidp Ct.ocaml_serde_enum_meta_t Ctypes.null in
  let null_tm = Ctypes.from_voidp Ct.ocaml_serde_type_meta_t Ctypes.null in
  let null_ci = Ctypes.from_voidp Ct.ocaml_serde_c_inst_t Ctypes.null in
  let null_sb = Ctypes.from_voidp Ct.ocaml_serde_sql_buf_t Ctypes.null in
  let null_node = Ctypes.from_voidp Ct.ocaml_serde_node_t Ctypes.null in

  (* Enum reflection *)
  ct_err ctx "em_new err" (Ct.ocaml_serde_enum_meta_new "" 0l);
  ct_err ctx "em_add_var err"
    (Ct.ocaml_serde_enum_meta_add_variant null_em "A" "a" 0l 0l 0l);
  ct_err ctx "em_add_alias err"
    (Ct.ocaml_serde_enum_meta_add_alias null_em Unsigned.Size_t.zero "x");
  ct_err ctx "em_seal err" (Ct.ocaml_serde_enum_meta_seal null_em 0l);
  ct_err ctx "em_from_c err"
    (Ct.ocaml_serde_enum_meta_from_c Unsigned.Size_t.zero "missing_enum");
  ct_err ctx "em_to_wire err" (Ct.ocaml_serde_enum_to_wire null_em 0l);
  ct_err ctx "em_of_wire err" (Ct.ocaml_serde_enum_of_wire null_em "a" 0l);
  ct_err ctx "em_var_info err"
    (Ct.ocaml_serde_enum_variant_info null_em Unsigned.Size_t.zero);

  ct_ok ctx "em_new ok" (Ct.ocaml_serde_enum_meta_new "ct_color_e" 0l)
    (fun em ->
      ct_ok ctx "em_add_var ok"
        (Ct.ocaml_serde_enum_meta_add_variant em "Red" "red" 10l 0l 0l)
        (fun () -> ());
      ct_ok ctx "em_add_alias ok"
        (Ct.ocaml_serde_enum_meta_add_alias em Unsigned.Size_t.zero "r")
        (fun () -> ());
      ct_ok ctx "em_seal ok" (Ct.ocaml_serde_enum_meta_seal em 1l) (fun () -> ());
      ct_ok ctx "em_from_c ok"
        (Ct.ocaml_serde_enum_meta_from_c Unsigned.Size_t.zero "ct_color_e")
        (fun em_b ->
          ct_ok ctx "close em_b" (Ct.ocaml_serde_enum_meta_close em_b)
            (fun () -> ()));
      ct_ok ctx "em_to_wire ok" (Ct.ocaml_serde_enum_to_wire em 10l)
        (fun wp -> free_cstr ctx wp);
      ct_ok ctx "em_of_wire ok" (Ct.ocaml_serde_enum_of_wire em "r" 0l)
        (fun (tag, _) -> R.assert_int32_eq ctx "tag=10" 10l tag);
      ct_ok ctx "em_var_info ok"
        (Ct.ocaml_serde_enum_variant_info em Unsigned.Size_t.zero)
        (fun (_cnt, wp, _, _) -> free_cstr ctx wp);
      ct_ok ctx "em_close ok" (Ct.ocaml_serde_enum_meta_close em) (fun () -> ()));

  (* Struct reflection & C_inst *)
  let fspec = Ctypes.make Ct.ocaml_serde_field_spec_pod in
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_min_val 0.0;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_max_val 100.0;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_min_len 0L;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_max_len 64L;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_has_min 0l;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_has_max 0l;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_has_min_len 0l;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_has_max_len 0l;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_required 1l;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_nullable 0l;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_flatten 0l;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_skip_ser 0l;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_skip_de 0l;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_exclusive_min 0l;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_exclusive_max 0l;
  Ctypes.setf fspec Ct.ocaml_serde_field_spec_pod_fs_unique_items 0l;
  let fspec_p = Ctypes.allocate Ct.ocaml_serde_field_spec_pod_t fspec in

  ct_err ctx "tm_new err"
    (Ct.ocaml_serde_type_meta_new "" Unsigned.Size_t.zero 0l
       Unsigned.Size_t.zero);
  ct_err ctx "tm_add_field err"
    (Ct.ocaml_serde_type_meta_add_field null_tm "id" "id" "" "" "" 1l 0l
       Unsigned.Size_t.zero Unsigned.Size_t.zero Unsigned.Size_t.zero fspec_p);
  ct_err ctx "tm_add_alias err"
    (Ct.ocaml_serde_type_meta_add_alias null_tm Unsigned.Size_t.zero "x");
  ct_err ctx "tm_seal err" (Ct.ocaml_serde_type_meta_seal null_tm 0l);
  ct_err ctx "tm_from_c err"
    (Ct.ocaml_serde_type_meta_from_c Unsigned.Size_t.zero "missing_struct");
  ct_err ctx "tm_info err" (Ct.ocaml_serde_type_meta_info null_tm);
  ct_err ctx "tm_schema err" (Ct.ocaml_serde_type_meta_json_schema null_tm);

  ct_ok ctx "tm_new ok"
    (Ct.ocaml_serde_type_meta_new "ct_rec_s" Unsigned.Size_t.zero 0l
       Unsigned.Size_t.zero)
    (fun tm ->
      let z = Unsigned.Size_t.zero in
      ct_ok ctx "f_id"
        (Ct.ocaml_serde_type_meta_add_field tm "id" "id" "" "" "" 1l 0l z z z
           fspec_p)
        (fun () -> ());
      ct_ok ctx "f_flag"
        (Ct.ocaml_serde_type_meta_add_field tm "flag" "flag" "" "" "" 3l 0l z z z
           fspec_p)
        (fun () -> ());
      ct_ok ctx "f_score"
        (Ct.ocaml_serde_type_meta_add_field tm "score" "score" "" "" "" 2l 0l z
           z z fspec_p)
        (fun () -> ());
      ct_ok ctx "f_label"
        (Ct.ocaml_serde_type_meta_add_field tm "label" "label" "" "" "" 4l 0l z
           z z fspec_p)
        (fun () -> ());
      ct_ok ctx "tm_alias ok"
        (Ct.ocaml_serde_type_meta_add_alias tm z "ident")
        (fun () -> ());
      ct_ok ctx "tm_seal ok" (Ct.ocaml_serde_type_meta_seal tm 1l) (fun () -> ());
      ct_ok ctx "tm_from_c ok"
        (Ct.ocaml_serde_type_meta_from_c z "ct_rec_s")
        (fun tm_b ->
          ct_ok ctx "close tm_b" (Ct.ocaml_serde_type_meta_close tm_b)
            (fun () -> ()));
      ct_ok ctx "tm_info ok" (Ct.ocaml_serde_type_meta_info tm)
        (fun (np, _, _) -> free_cstr ctx np);
      ct_ok ctx "tm_schema ok" (Ct.ocaml_serde_type_meta_json_schema tm)
        (fun sp -> free_cstr ctx sp);

      ct_err ctx "ci_new err" (Ct.ocaml_serde_c_inst_new null_tm);
      ct_err ctx "ci_from_ptr err"
        (Ct.ocaml_serde_c_inst_from_ptr tm z 0l 0l);
      ct_err ctx "ci_as_ptr err" (Ct.ocaml_serde_c_inst_as_ptr null_ci);
      ct_err ctx "ci_copy err" (Ct.ocaml_serde_c_inst_deepcopy null_ci);
      ct_err ctx "ci_eq err" (Ct.ocaml_serde_c_inst_equals null_ci null_ci);
      ct_err ctx "ci_val err" (Ct.ocaml_serde_c_inst_validate null_ci);
      ct_err ctx "ci_get_i64 err" (Ct.ocaml_serde_c_inst_get_i64 null_ci "id");
      ct_err ctx "ci_set_i64 err"
        (Ct.ocaml_serde_c_inst_set_i64 null_ci "id" 1L);
      ct_err ctx "ci_get_bool err"
        (Ct.ocaml_serde_c_inst_get_bool null_ci "flag");
      ct_err ctx "ci_set_bool err"
        (Ct.ocaml_serde_c_inst_set_bool null_ci "flag" 1l);
      ct_err ctx "ci_get_dbl err"
        (Ct.ocaml_serde_c_inst_get_double null_ci "score");
      ct_err ctx "ci_set_dbl err"
        (Ct.ocaml_serde_c_inst_set_double null_ci "score" 1.0);
      ct_err ctx "ci_get_str err"
        (Ct.ocaml_serde_c_inst_get_string null_ci "label");
      ct_err ctx "ci_set_str err"
        (Ct.ocaml_serde_c_inst_set_string null_ci "label" 0l "x");
      ct_err ctx "ci_to_dom err" (Ct.ocaml_serde_c_inst_to_dom null_ci);
      ct_err ctx "ci_from_dom err"
        (Ct.ocaml_serde_c_inst_from_dom null_tm null_node);
      ct_err ctx "ci_ser err" (Ct.ocaml_serde_c_inst_serialize null_ci 0l);
      ct_err ctx "ci_deser err"
        (Ct.ocaml_serde_c_inst_deserialize tm 0l "{bad");
      ct_err ctx "ci_diff err"
        (Ct.ocaml_serde_c_inst_diff_merge null_ci null_ci);
      ct_err ctx "ci_patch err"
        (Ct.ocaml_serde_c_inst_apply_patch null_ci 0l "{}");

      ct_ok ctx "ci_new ok" (Ct.ocaml_serde_c_inst_new tm) (fun ci ->
          ct_ok ctx "ci_as_ptr ok" (Ct.ocaml_serde_c_inst_as_ptr ci)
            (fun rptr ->
              ct_ok ctx "ci_from_ptr ok"
                (Ct.ocaml_serde_c_inst_from_ptr tm rptr 0l 0l)
                (fun cb ->
                  ct_ok ctx "close cb" (Ct.ocaml_serde_c_inst_close cb)
                    (fun () -> ())));
          ct_ok ctx "set_i64" (Ct.ocaml_serde_c_inst_set_i64 ci "id" 7L)
            (fun () -> ());
          ct_ok ctx "get_i64" (Ct.ocaml_serde_c_inst_get_i64 ci "id")
            (fun v -> R.assert_int64_eq ctx "7L" 7L v);
          ct_ok ctx "set_bool" (Ct.ocaml_serde_c_inst_set_bool ci "flag" 1l)
            (fun () -> ());
          ct_ok ctx "get_bool" (Ct.ocaml_serde_c_inst_get_bool ci "flag")
            (fun _ -> ());
          ct_ok ctx "set_dbl"
            (Ct.ocaml_serde_c_inst_set_double ci "score" 4.5)
            (fun () -> ());
          ct_ok ctx "get_dbl" (Ct.ocaml_serde_c_inst_get_double ci "score")
            (fun _ -> ());
          ct_ok ctx "set_str"
            (Ct.ocaml_serde_c_inst_set_string ci "label" 0l "ok")
            (fun () -> ());
          ct_ok ctx "get_str" (Ct.ocaml_serde_c_inst_get_string ci "label")
            (fun (_, sp) -> free_cstr ctx sp);
          ct_ok ctx "ci_val ok" (Ct.ocaml_serde_c_inst_validate ci)
            (fun () -> ());
          ct_ok ctx "ci_copy ok" (Ct.ocaml_serde_c_inst_deepcopy ci)
            (fun ci2 ->
              ct_ok ctx "ci_eq ok" (Ct.ocaml_serde_c_inst_equals ci ci2)
                (fun _ -> ());
              ct_ok ctx "ci_patch ok"
                (Ct.ocaml_serde_c_inst_apply_patch ci2 0l "{\"score\":8.0}")
                (fun () -> ());
              ct_ok ctx "ci_diff ok" (Ct.ocaml_serde_c_inst_diff_merge ci ci2)
                (fun mp -> free_cstr ctx mp);
              ct_ok ctx "close ci2" (Ct.ocaml_serde_c_inst_close ci2)
                (fun () -> ()));
          ct_ok ctx "ci_to_dom ok" (Ct.ocaml_serde_c_inst_to_dom ci)
            (fun cdom ->
              ct_ok ctx "ci_from_dom ok"
                (Ct.ocaml_serde_c_inst_from_dom tm cdom)
                (fun ci3 ->
                  ct_ok ctx "close ci3" (Ct.ocaml_serde_c_inst_close ci3)
                    (fun () -> ()));
              ct_ok ctx "close cdom" (Ct.ocaml_serde_node_close cdom)
                (fun () -> ()));
          ct_ok ctx "ci_ser ok" (Ct.ocaml_serde_c_inst_serialize ci 0l)
            (fun jp ->
              let js = Ctypes.coerce (Ctypes.ptr Ctypes.char) Ctypes.string jp in
              free_cstr ctx jp;
              ct_ok ctx "ci_deser ok"
                (Ct.ocaml_serde_c_inst_deserialize tm 0l js)
                (fun ci4 ->
                  ct_ok ctx "close ci4" (Ct.ocaml_serde_c_inst_close ci4)
                    (fun () -> ())));

          (* SQL FFI wrappers *)
          ct_ok ctx "sql_quote ok"
            (Ct.ocaml_serde_sql_quote_ident 1l "users")
            (fun p -> free_cstr ctx p);
          ct_err ctx "sql_quote err"
            (Ct.ocaml_serde_sql_quote_ident 99l "users");

          ct_ok ctx "sql_ph ok" (Ct.ocaml_serde_sql_placeholder 1l 1l)
            (fun p -> free_cstr ctx p);
          ct_err ctx "sql_ph err" (Ct.ocaml_serde_sql_placeholder 1l 0l);

          ct_err ctx "pg_dec err"
            (Ct.ocaml_serde_sql_pg_array_decode "bad" 0l);
          ct_err ctx "pg_enc err"
            (Ct.ocaml_serde_sql_pg_array_encode null_node 0l);
          ct_ok ctx "pg_dec ok"
            (Ct.ocaml_serde_sql_pg_array_decode "{1,2}" 0l)
            (fun pga ->
              ct_ok ctx "pg_enc ok"
                (Ct.ocaml_serde_sql_pg_array_encode pga 0l)
                (fun p -> free_cstr ctx p);
              ct_ok ctx "close pga" (Ct.ocaml_serde_node_close pga)
                (fun () -> ()));

          ct_ok ctx "emit_ddl ok"
            (Ct.ocaml_serde_sql_emit_create_table 1l "ct_tbl" "id" 1l tm)
            (fun p -> free_cstr ctx p);
          ct_err ctx "emit_ddl err"
            (Ct.ocaml_serde_sql_emit_create_table 99l "ct_tbl" "id" 0l tm);

          ct_err ctx "parse_ddl err"
            (Ct.ocaml_serde_sql_parse_create_table "BAD SQL");
          ct_ok ctx "parse_ddl ok"
            (Ct.ocaml_serde_sql_parse_create_table
               "CREATE TABLE t1 (id BIGINT PRIMARY KEY, name TEXT)")
            (fun (tp, pkp, ptm) ->
              free_cstr ctx tp;
              free_cstr ctx pkp;
              ct_ok ctx "close ptm" (Ct.ocaml_serde_type_meta_close ptm)
                (fun () -> ()));

          let i128_p =
            Ctypes.allocate Ct.ocaml_serde_i128_pod_t
              (Ctypes.make Ct.ocaml_serde_i128_pod)
          in
          let dec_v = Ctypes.make Ct.ocaml_serde_decimal_pod in
          let limbs = Ctypes.getf dec_v Ct.ocaml_serde_decimal_pod_dec_limbs in
          Ctypes.CArray.set limbs 0 (Unsigned.UInt32.of_int 125);
          Ctypes.setf dec_v Ct.ocaml_serde_decimal_pod_dec_scale 2l;
          Ctypes.setf dec_v Ct.ocaml_serde_decimal_pod_dec_sign 0l;
          Ctypes.setf dec_v Ct.ocaml_serde_decimal_pod_dec_is_nan 0l;
          let dec_p = Ctypes.allocate Ct.ocaml_serde_decimal_pod_t dec_v in

          ct_err ctx "sbuf_new err" (Ct.ocaml_serde_sql_buf_new z z);
          ct_err ctx "sbuf_dims err" (Ct.ocaml_serde_sql_buf_dims null_sb);
          ct_err ctx "sbuf_set_col err"
            (Ct.ocaml_serde_sql_buf_set_col_name null_sb z "id");
          ct_err ctx "sbuf_get_col err"
            (Ct.ocaml_serde_sql_buf_get_col_name null_sb z);
          ct_err ctx "sbuf_set_sc err"
            (Ct.ocaml_serde_sql_buf_set_scalar null_sb z z 3l 0L 0.0);
          ct_err ctx "sbuf_set_i128 err"
            (Ct.ocaml_serde_sql_buf_set_i128 null_sb z z i128_p);
          ct_err ctx "sbuf_set_dec err"
            (Ct.ocaml_serde_sql_buf_set_decimal null_sb z z dec_p);
          ct_err ctx "sbuf_set_bytes err"
            (Ct.ocaml_serde_sql_buf_set_bytes null_sb z z 8l "a"
               Unsigned.Size_t.one);
          ct_err ctx "sbuf_get_cell err"
            (Ct.ocaml_serde_sql_buf_get_cell null_sb z z);
          ct_err ctx "cell_to_lit err"
            (Ct.ocaml_serde_sql_cell_to_literal 1l null_sb z z);
          ct_err ctx "cell_of_lit err"
            (Ct.ocaml_serde_sql_cell_of_literal 1l "1" null_sb z z);
          ct_err ctx "sbuf_to_dom err" (Ct.ocaml_serde_sql_buf_to_dom null_sb);
          ct_err ctx "sbuf_from_dom err"
            (Ct.ocaml_serde_sql_buf_from_dom null_node "");
          ct_err ctx "hyd_ci err"
            (Ct.ocaml_serde_sql_hydrate_c_inst null_tm null_sb z 1l);
          ct_err ctx "dehyd_ci err"
            (Ct.ocaml_serde_sql_dehydrate_c_inst null_ci null_sb z);
          ct_err ctx "build_dml err"
            (Ct.ocaml_serde_sql_build_dml 99l 0l "t" "id" "" z (-1L));

          ct_ok ctx "sbuf_new ok"
            (Ct.ocaml_serde_sql_buf_new Unsigned.Size_t.one
               (Unsigned.Size_t.of_int 4))
            (fun sb ->
              ct_ok ctx "sbuf_dims ok" (Ct.ocaml_serde_sql_buf_dims sb)
                (fun _ -> ());
              ct_ok ctx "set_col ok"
                (Ct.ocaml_serde_sql_buf_set_col_name sb z "id")
                (fun () -> ());
              ct_ok ctx "get_col ok"
                (Ct.ocaml_serde_sql_buf_get_col_name sb z)
                (fun p -> free_cstr ctx p);
              ct_ok ctx "set_sc ok"
                (Ct.ocaml_serde_sql_buf_set_scalar sb z z 3l 42L 0.0)
                (fun () -> ());
              ct_ok ctx "set_i128 ok"
                (Ct.ocaml_serde_sql_buf_set_i128 sb z z i128_p)
                (fun () -> ());
              ct_ok ctx "set_dec ok"
                (Ct.ocaml_serde_sql_buf_set_decimal sb z z dec_p)
                (fun () -> ());
              ct_ok ctx "set_bytes ok"
                (Ct.ocaml_serde_sql_buf_set_bytes sb z z 8l "hi"
                   (Unsigned.Size_t.of_int 2))
                (fun () -> ());
              ct_ok ctx "get_cell ok"
                (Ct.ocaml_serde_sql_buf_get_cell sb z z)
                (fun (_, _, _, _, _, bp, _) ->
                  free_cstr ctx
                    (Ctypes.coerce (Ctypes.ptr Ctypes.uint8_t)
                       (Ctypes.ptr Ctypes.char) bp));
              ct_ok ctx "cell_to_lit ok"
                (Ct.ocaml_serde_sql_cell_to_literal 1l sb z z)
                (fun p -> free_cstr ctx p);
              ct_ok ctx "cell_of_lit ok"
                (Ct.ocaml_serde_sql_cell_of_literal 1l "123" sb z z)
                (fun () -> ());
              ct_ok ctx "dehyd_ci ok"
                (Ct.ocaml_serde_sql_dehydrate_c_inst ci sb z)
                (fun () -> ());
              ct_ok ctx "hyd_ci ok"
                (Ct.ocaml_serde_sql_hydrate_c_inst tm sb z 1l)
                (fun ci_h ->
                  ct_ok ctx "close ci_h" (Ct.ocaml_serde_c_inst_close ci_h)
                    (fun () -> ()));
              ct_ok ctx "sbuf_to_dom ok" (Ct.ocaml_serde_sql_buf_to_dom sb)
                (fun sdom ->
                  ct_ok ctx "sbuf_from_dom ok"
                    (Ct.ocaml_serde_sql_buf_from_dom sdom "")
                    (fun sb2 ->
                      ct_ok ctx "close sb2"
                        (Ct.ocaml_serde_sql_buf_close sb2)
                        (fun () -> ()));
                  ct_ok ctx "close sdom" (Ct.ocaml_serde_node_close sdom)
                    (fun () -> ()));
              ct_ok ctx "build_dml ok"
                (Ct.ocaml_serde_sql_build_dml 1l 0l "t" "id,label" "id" z (-1L))
                (fun p -> free_cstr ctx p);
              ct_ok ctx "sbuf_close ok" (Ct.ocaml_serde_sql_buf_close sb)
                (fun () -> ()));

          ct_ok ctx "close ci" (Ct.ocaml_serde_c_inst_close ci) (fun () -> ()));
      ct_ok ctx "close tm" (Ct.ocaml_serde_type_meta_close tm) (fun () -> ()));

  ct_ok ctx "final leak check" (Ct.ocaml_serde_test_reset_alloc ())
    (fun live -> R.assert_int64_eq ctx "0 live C blocks" 0L live)

(** Exercises {!Ct._open_lib} environment variable and candidate fallback branches via child invocations.
    @param ctx Assertion context.
    @return [()]. *)
let exercise_loader_env_branches ctx =
  let exe = Filename.quote Sys.executable_name in
  let cmd_empty =
    Printf.sprintf
      "OCAML_SERDE_C_LIB_PATH='' OCAML_ORM_LIB_PATH='' env -u DYLD_LIBRARY_PATH -u LD_LIBRARY_PATH %s --child-env-check"
      exe
  in
  let rc1 = Sys.command cmd_empty in
  R.assert_int_eq ctx "child-env-empty rc" 0 rc1;
  let dylib =
    match Sys.getenv_opt "OCAML_SERDE_C_LIB_PATH" with
    | Some p when String.length p > 0 -> p
    | Some _ | None -> "libocaml_serde_c.dylib"
  in
  let cmd_orm =
    Printf.sprintf
      "env -u OCAML_SERDE_C_LIB_PATH OCAML_ORM_LIB_PATH=%s %s --child-env-check"
      (Filename.quote dylib) exe
  in
  let rc2 = Sys.command cmd_orm in
  R.assert_int_eq ctx "child-env-orm rc" 0 rc2

(** Exercises {!Ocaml_serde_ctypes} dynamic FFI bindings, enums, PODs, loader paths, and parity with {!Raw}.
    @param ctx Assertion context.
    @return [()]. *)
let test_ctypes_and_raw_parity ctx =
  exercise_all_enum_modules ctx;
  exercise_dom_and_query_wrappers ctx;
  exercise_reflect_and_sql_wrappers ctx;
  exercise_loader_env_branches ctx

(** Executes all test cases in [test_ctypes_parity].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "ctypes_parity"
    [ { R.name = "ctypes_and_raw_parity"; fn = test_ctypes_and_raw_parity } ]

(** Process entrypoint for [test_ctypes_parity]. *)
let () =
  let argv = Array.to_list Sys.argv in
  let rc =
    if List.exists (String.equal "--child-env-check") argv then (
      match Ct.ocaml_serde_version () with Ok _ -> 0 | Error _ -> 1)
    else run_all ()
  in
  if Int.equal rc 0 then () else exit rc
