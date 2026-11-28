(** Exhaustive unit suite for {!Ocaml_serde.C_struct} reflection, path accessors, CLI/form/JSON/patch serde, and zero-JSON-text OCaml Record/Class bridges. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

(** Alias for {!Ocaml_serde.Json_value}. *)
module J = Ocaml_serde.Json_value

(** Alias for {!Ocaml_serde.Patch}. *)
module Patch = Ocaml_serde.Patch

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

(** OCaml record mirroring the reflected C89 [ServiceConfig] struct. *)
type service_cfg = {
  port : int;  (** TCP listen port. *)
  host : string;  (** Bind hostname. *)
  tls : bool;  (** TLS enabled flag. *)
  timeout : float;  (** Request timeout seconds. *)
}

(** OCaml 5.5 class mirroring the reflected C89 [ServiceConfig] struct.
    @param p TCP listen port.
    @param h Bind hostname.
    @param t TLS enabled flag.
    @param tm Request timeout seconds. *)
class service_cls (p : int) (h : string) (t : bool) (tm : float) =
  object
    (** Reads port.
        @return TCP port. *)
    method port = p

    (** Reads host.
        @return Hostname string. *)
    method host = h

    (** Reads TLS flag.
        @return [true] if TLS enabled. *)
    method tls = t

    (** Reads timeout.
        @return Timeout in seconds. *)
    method timeout = tm
  end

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

(** Exercises 100% of {!C_struct} schema builders, getters/setters, serde formats, and OCaml Record/Class bridges.
    @param ctx Assertion context.
    @return [()]. *)
let test_c_struct_all ctx =
  err_code ctx "ptr 0n" Error.Invalid_argument
    (C_struct.of_c_type_info_ptr 0n);
  err_code ctx "lookup empty" Error.Invalid_argument
    (C_struct.lookup_registered "");
  err_code ctx "lookup missing" Error.Not_found
    (C_struct.lookup_registered "NoSuchCStruct");
  err_code ctx "define empty name" Error.Invalid_argument
    (C_struct.define ~name:"" []);
  err_code ctx "define empty field" Error.Invalid_argument
    (C_struct.define ~name:"BadField"
       [ C_struct.field_def "" C_struct.Integer ]);
  ok ctx "define union"
    (C_struct.define ~is_union:true ~name:"SampleUnion"
       [ C_struct.field_def "i" C_struct.Integer ])
    (fun usc -> ok ctx "close usc" (C_struct.close_schema usc) (fun () -> ()));

  (* Register nested C enum and sub-struct to exercise Enum_field, Object_field, Array_field *)
  ok ctx "reg enum"
    (Enum.make ~name:"c_mode_e" ~register_c:true ~equal:Int.equal
       [ Enum.variant ~value:1 "Fast" 1 (); Enum.variant ~value:2 "Safe" 2 () ])
    (fun _enum_c ->
      ok ctx "sub struct"
        (C_struct.define ~register_c:true ~name:"SubMeta"
           [
             C_struct.field_def
               ~attr:(FA.make ~rename_ser:"ver_ser" ~rename_de:"ver_de" ())
               "ver" C_struct.Integer;
           ])
        (fun sub_sc ->
          ok ctx "lookup SubMeta" (C_struct.lookup_registered "SubMeta")
            (fun looked ->
              ok ctx "close looked" (C_struct.close_schema looked)
                (fun () -> ()));
          ok ctx "complex struct"
            (C_struct.define ~name:"ComplexStruct"
               [
                 C_struct.field_def
                   ~attr:(FA.make ~rename:"m_wire" ~aliases:[ "m_alt" ] ())
                   "mode" (C_struct.Enum_field "c_mode_e");
                 C_struct.field_def ~required:false "sub"
                   (C_struct.Object_field "SubMeta");
                 C_struct.field_def ~required:false "nums"
                   (C_struct.Array_field
                      { elem_kind = C_struct.Integer; ref_name = "" });
                 C_struct.field_def ~required:false "subs"
                   (C_struct.Array_field
                      {
                        elem_kind = C_struct.Object_field "SubMeta";
                        ref_name = "SubMeta";
                      });
               ])
            (fun comp_sc ->
              ok ctx "comp schema json" (C_struct.to_json_schema comp_sc)
                (fun _ -> ());
              ok ctx "close comp" (C_struct.close_schema comp_sc)
                (fun () -> ());
              R.assert_false ctx "comp closed"
                (C_struct.is_schema_valid comp_sc));
          ok ctx "close sub_sc" (C_struct.close_schema sub_sc) (fun () -> ())));

  (* ServiceConfig struct for full lifecycle + bridges *)
  ok ctx "define ServiceConfig"
    (C_struct.define ~name:"ServiceConfig"
       [
         C_struct.field_def ~default_literal:"8080"
           ~attr:(FA.make ~min:1.0 ~max:65535.0 ())
           "port" C_struct.Integer;
         C_struct.field_def ~wire_name:"host" ~de_wire_name:"host"
           ~default_literal:"localhost" ~nullable:true
           ~attr:(FA.make ~min_len:1 ())
           "host" C_struct.String;
         C_struct.field_def ~default_literal:"false" "tls" C_struct.Boolean;
         C_struct.field_def ~default_literal:"5.0" "timeout" C_struct.Number;
       ])
    (fun cfg_sc ->
      R.assert_true ctx "valid sc" (C_struct.is_schema_valid cfg_sc);
      let raw_m = C_struct.Internal.raw_meta cfg_sc in
      let _ = C_struct.Internal.wrap_meta raw_m in
      ok ctx "info" (C_struct.info cfg_sc) (fun (nm, sz, nf) ->
          R.assert_string_eq ctx "ServiceConfig" "ServiceConfig" nm;
          R.assert_true ctx "sz>0" (sz > 0);
          R.assert_int_eq ctx "4 fields" 4 nf);

      ok ctx "default_inst" (C_struct.default_inst cfg_sc) (fun inst ->
          R.assert_true ctx "inst valid" (C_struct.is_inst_valid inst);
          let raw_i = C_struct.Internal.raw_inst inst in
          let _ = C_struct.Internal.wrap_inst raw_i in

          ok ctx "set_int64" (C_struct.set_int64 inst "port" 9000L)
            (fun () -> ());
          ok ctx "get_int64" (C_struct.get_int64 inst "port") (fun v ->
              R.assert_int64_eq ctx "9000L" 9000L v);
          ok ctx "set i64 max" (C_struct.set_int64 inst "port" Int64.max_int)
            (fun () ->
              err_code ctx "get_int max ovf" Error.Numeric_overflow
                (C_struct.get_int inst "port"));
          ok ctx "set i64 min" (C_struct.set_int64 inst "port" Int64.min_int)
            (fun () ->
              err_code ctx "get_int min ovf" Error.Numeric_overflow
                (C_struct.get_int inst "port"));
          ok ctx "set_int" (C_struct.set_int inst "port" 8443) (fun () -> ());
          ok ctx "get_int" (C_struct.get_int inst "port") (fun v ->
              R.assert_int_eq ctx "8443" 8443 v);

          ok ctx "set_bool false" (C_struct.set_bool inst "tls" false)
            (fun () -> ());
          ok ctx "set_bool" (C_struct.set_bool inst "tls" true) (fun () -> ());
          ok ctx "get_bool" (C_struct.get_bool inst "tls") (fun b ->
              R.assert_true ctx "tls" b);

          err_code ctx "set_float nan" Error.Numeric_overflow
            (C_struct.set_float inst "timeout" Float.nan);
          ok ctx "set_float" (C_struct.set_float inst "timeout" 12.5)
            (fun () -> ());
          ok ctx "get_float" (C_struct.get_float inst "timeout") (fun f ->
              R.assert_float_approx ctx "12.5" 12.5 f);

          ok ctx "set_string_opt none" (C_struct.set_string_opt inst "host" None)
            (fun () -> ());
          ok ctx "get_string_opt none" (C_struct.get_string_opt inst "host")
            (fun o -> R.assert_true ctx "none" (Option.is_none o));
          err_code ctx "get_string on null" Error.Missing_field
            (C_struct.get_string inst "host");
          ok ctx "set_string" (C_struct.set_string inst "host" "api.local")
            (fun () -> ());
          ok ctx "get_string" (C_struct.get_string inst "host") (fun s ->
              R.assert_string_eq ctx "api.local" "api.local" s);
          ok ctx "validate" (C_struct.validate inst) (fun () -> ());

          (* Borrow pointer read-only & writable *)
          ok ctx "as_ptr" (C_struct.as_ptr inst) (fun raw_p ->
              ok ctx "borrow ro" (C_struct.borrow_ptr cfg_sc raw_p) (fun bro ->
                  err_code ctx "ro set_int" Error.Borrowed_immutable
                    (C_struct.set_int bro "port" 1);
                  ok ctx "close bro" (C_struct.close_inst bro) (fun () -> ()));
              ok ctx "borrow rw"
                (C_struct.borrow_ptr ~writable:true cfg_sc raw_p)
                (fun brw ->
                  ok ctx "rw set_int" (C_struct.set_int brw "port" 8444)
                    (fun () -> ());
                  ok ctx "close brw" (C_struct.close_inst brw) (fun () -> ())));
          err_code ctx "take_ptr 0n" Error.Invalid_argument
            (C_struct.take_ptr cfg_sc 0n);
          (* Direct C cdd_type_info * import & take_ptr ownership handoff *)
          ok ctx "of_c_type_info_ptr" (C_struct.of_c_type_info_ptr 0x1000n)
            (fun ext_sc ->
              ok ctx "close ext_sc" (C_struct.close_schema ext_sc) (fun () -> ()));
          ok ctx "pod_sc"
            (C_struct.define ~name:"PodInt"
               [ C_struct.field_def "x" C_struct.Integer ])
            (fun pod_sc ->
              ok ctx "donor dom" (Ocaml_serde.Dom.null ()) (fun d_null ->
                  ok ctx "into_ptr"
                    (Ocaml_serde.Raw_ptr.into_json_value_ptr d_null)
                    (fun raw_buf ->
                      let _ = Ocaml_serde.Dom.close d_null in
                      ok ctx "take_ptr valid" (C_struct.take_ptr pod_sc raw_buf)
                        (fun taken ->
                          ok ctx "set taken x"
                            (C_struct.set_int64 taken "x" 77L) (fun () -> ());
                          ok ctx "get taken x" (C_struct.get_int64 taken "x")
                            (fun v -> R.assert_int64_eq ctx "77L" 77L v);
                          ok ctx "close taken" (C_struct.close_inst taken)
                            (fun () -> ()))));
              ok ctx "close pod_sc" (C_struct.close_schema pod_sc)
                (fun () -> ()));

          (* deepcopy, equals, DOM, JSON, form, CLI, patch *)
          ok ctx "deepcopy" (C_struct.deepcopy inst) (fun cp ->
              ok ctx "equals" (C_struct.equals inst cp) (fun eq ->
                  R.assert_true ctx "eq" eq);
              ok ctx "set cp port" (C_struct.set_int cp "port" 3000)
                (fun () -> ());
              ok ctx "merge_patch" (C_struct.merge_patch ~src:inst ~dst:cp)
                (fun mp ->
                  ok ctx "apply_merge" (C_struct.apply_merge_patch inst mp)
                    (fun () ->
                      ok ctx "port=3000" (C_struct.get_int inst "port")
                        (fun p -> R.assert_int_eq ctx "3000" 3000 p)));
              ok ctx "apply_json_patch"
                (C_struct.apply_json_patch inst
                   [ Patch.Replace { path = "/port"; value = J.int 4000 } ])
                (fun () ->
                  ok ctx "port=4000" (C_struct.get_int inst "port") (fun p ->
                      R.assert_int_eq ctx "4000" 4000 p));
              ok ctx "close cp" (C_struct.close_inst cp) (fun () -> ()));

          ok ctx "to_dom" (C_struct.to_dom inst) (fun d ->
              ok ctx "of_dom" (C_struct.of_dom cfg_sc d) (fun i2 ->
                  ok ctx "close i2" (C_struct.close_inst i2) (fun () -> ())));
          ok ctx "to_jv" (C_struct.to_json_value inst) (fun jv ->
              ok ctx "of_jv" (C_struct.of_json_value cfg_sc jv) (fun i2 ->
                  ok ctx "close i2" (C_struct.close_inst i2) (fun () -> ())));
          ok ctx "to_json compact" (C_struct.to_json_string inst) (fun js ->
              ok ctx "of_json" (C_struct.of_json_string cfg_sc js) (fun i2 ->
                  ok ctx "close i2" (C_struct.close_inst i2) (fun () -> ())));
          ok ctx "to_json pretty"
            (C_struct.to_json_string ~pretty:true inst)
            (fun _ -> ());
          ok ctx "to_json canon"
            (C_struct.to_json_string ~canonical:true inst)
            (fun _ -> ());
          ok ctx "to_form" (C_struct.to_form_urlencoded inst) (fun fm ->
              ok ctx "of_form" (C_struct.of_form_urlencoded cfg_sc fm)
                (fun i2 ->
                  ok ctx "close i2" (C_struct.close_inst i2) (fun () -> ())));
          ok ctx "of_cli_args"
            (C_struct.of_cli_args cfg_sc
               [ "--port"; "7070"; "--host=cli.local"; "--tls"; "true" ])
            (fun icli ->
              ok ctx "cli port" (C_struct.get_int icli "port") (fun p ->
                  R.assert_int_eq ctx "7070" 7070 p);
              ok ctx "close icli" (C_struct.close_inst icli) (fun () -> ()));
          err_code ctx "cli newline arg" Error.Invalid_argument
            (C_struct.of_cli_args cfg_sc [ "--host\nbad" ]);

          (* Zero-JSON-text direct C_struct <-> Record and C_struct <-> Class_serde bridges *)
          let rec_sc =
            Record.object_ "ServiceConfig" (fun port host tls timeout ->
                { port; host; tls; timeout })
            |> Record.field "port" Scalar.int (fun r -> r.port)
            |> Record.field "host" Scalar.string (fun r -> r.host)
            |> Record.field "tls" Scalar.bool (fun r -> r.tls)
            |> Record.field "timeout" Scalar.float (fun r -> r.timeout)
            |> Record.seal
          in
          let r_bridge = C_struct.bridge_record cfg_sc rec_sc in
          ok ctx "c -> record" (r_bridge.C_struct.to_ocaml inst) (fun rval ->
              R.assert_int_eq ctx "rval port" 4000 rval.port;
              ok ctx "record -> c"
                (r_bridge.C_struct.of_ocaml { rval with port = 5000 })
                (fun inst_r ->
                  ok ctx "5000" (C_struct.get_int inst_r "port") (fun p ->
                      R.assert_int_eq ctx "5000" 5000 p);
                  ok ctx "close inst_r" (C_struct.close_inst inst_r)
                    (fun () -> ())));

          let cls_sc =
            CS.class_ "ServiceConfig" (fun port host tls timeout ->
                new service_cls port host tls timeout)
            |> CS.method_field "port" Scalar.int (fun o -> o#port)
            |> CS.method_field "host" Scalar.string (fun o -> o#host)
            |> CS.method_field "tls" Scalar.bool (fun o -> o#tls)
            |> CS.method_field "timeout" Scalar.float (fun o -> o#timeout)
            |> CS.seal
          in
          let c_bridge = C_struct.bridge_class cfg_sc cls_sc in
          ok ctx "c -> class" (c_bridge.C_struct.to_ocaml inst) (fun cobj ->
              R.assert_int_eq ctx "cobj port" 4000 cobj#port;
              ok ctx "class -> c"
                (c_bridge.C_struct.of_ocaml
                   (new service_cls 6000 "cls.local" false 2.0))
                (fun inst_c ->
                  ok ctx "6000" (C_struct.get_int inst_c "port") (fun p ->
                      R.assert_int_eq ctx "6000" 6000 p);
                  ok ctx "close inst_c" (C_struct.close_inst inst_c)
                    (fun () -> ())));

          ok ctx "close inst" (C_struct.close_inst inst) (fun () -> ());
          R.assert_false ctx "inst closed" (C_struct.is_inst_valid inst)))

(** Executes all test cases in [test_c_struct_reflect_serde].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "c_struct_reflect_serde"
    [ { R.name = "c_struct_all"; fn = test_c_struct_all } ]

(** Process entrypoint for [test_c_struct_reflect_serde]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
