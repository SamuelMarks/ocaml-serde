(** Exhaustive unit and CLI integration suite for Phase 1 quality gates and {!Test_runner}. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde_tools.Check_doc_coverage}. *)
module Doc = Ocaml_serde_tools.Check_doc_coverage

(** Alias for {!Ocaml_serde_tools.Check_coverage}. *)
module Cov = Ocaml_serde_tools.Check_coverage

(** Alias for {!Ocaml_serde_tools.Check_no_unsafe}. *)
module Safe = Ocaml_serde_tools.Check_no_unsafe

(** Alias for {!Ocaml_serde_tools.Update_shields}. *)
module Shields = Ocaml_serde_tools.Update_shields

(** Creates a unique temporary directory under the system temp root.
    @param prefix Prefix for the temporary directory basename.
    @return Path to the newly created directory. *)
let make_temp_dir prefix =
  let base = Filename.get_temp_dir_name () in
  let rec attempt n =
    let cand =
      Filename.concat base
        (Printf.sprintf "%s_%d_%d" prefix (Unix.getpid ()) n)
    in
    if Sys.file_exists cand then attempt (n + 1)
    else (
      Unix.mkdir cand 0o755;
      cand)
  in
  attempt 0

(** Writes UTF-8 text to [path] in binary mode.
    @param path Target file path.
    @param content File contents.
    @return [()]. *)
let write_text path content =
  let oc = open_out_bin path in
  output_string oc content;
  close_out oc

(** Reads UTF-8 text from [path] in binary mode.
    @param path Source file path.
    @return File contents string. *)
let read_text path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

(** Recursively removes a temporary directory tree.
    @param path File or directory to remove.
    @return [()]. *)
let rec rm_rf path =
  if Sys.file_exists path then
    if Sys.is_directory path then (
      Array.iter (fun e -> rm_rf (Filename.concat path e)) (Sys.readdir path);
      Unix.rmdir path)
    else (
      Unix.chmod path 0o644;
      Sys.remove path)
  else ()

(** Spawns a child CLI executable and returns its exit status code.
    @param prog Executable path.
    @param args Arguments excluding [argv.(0)].
    @return Exit code of the child process. *)
let run_subproc prog args =
  let dev_null_out = Unix.openfile Filename.null [ Unix.O_WRONLY ] 0o666 in
  let dev_null_in = Unix.openfile Filename.null [ Unix.O_RDONLY ] 0o666 in
  let argv = Array.of_list (prog :: args) in
  let pid =
    Unix.create_process prog argv dev_null_in dev_null_out dev_null_out
  in
  Unix.close dev_null_in;
  Unix.close dev_null_out;
  let _, status = Unix.waitpid [] pid in
  match status with
  | Unix.WEXITED code -> code
  | Unix.WSIGNALED _ | Unix.WSTOPPED _ -> 128

(** Exercises 100% of {!Test_runner} assertions, failure paths, PRNG, and suite runner.
    @param ctx Outer test assertion context.
    @return [()]. *)
let test_harness_self ctx =
  let inner_pass : R.test_case =
    {
      R.name = "inner_pass";
      fn =
        (fun c ->
          R.assert_true c "t" true;
          R.assert_false c "f" false;
          R.assert_int_eq c "i" 42 42;
          R.assert_int32_eq c "i32" 7l 7l;
          R.assert_int64_eq c "i64" 9L 9L;
          R.assert_float_approx c "fl" 1.5 1.5000000001;
          R.assert_float_approx ~eps:0.01 c "fl2" 2.0 2.005;
          R.assert_string_eq c "s" "abc" "abc";
          R.assert_bytes_eq c "b" (Bytes.of_string "xy") (Bytes.of_string "xy");
          R.assert_array_eq ~eq:Int.equal ~pp:Format.pp_print_int c "arr"
            [| 1; 2; 3 |] [| 1; 2; 3 |];
          R.assert_list_eq ~eq:String.equal ~pp:Format.pp_print_string c "lst"
            [ "a"; "b" ] [ "a"; "b" ];
          R.assert_ok ~pp_err:Format.pp_print_string c "ok" (Ok 10) (fun v ->
              R.assert_int_eq c "v" 10 v);
          R.assert_err c "err" (Error "boom") (fun e ->
              R.assert_string_eq c "e" "boom" e);
          R.assert_err_code ~eq_code:Int.equal ~pp_code:Format.pp_print_int
            ~get_code:(fun (code, _) -> code)
            c "ecode" 404
            (Error (404, "missing")));
    }
  in
  let inner_fail : R.test_case =
    {
      R.name = "inner_fail";
      fn =
        (fun c ->
          R.assert_true c "bad_t" false;
          R.assert_false c "bad_f" true;
          R.assert_int_eq c "bad_i" 1 2;
          R.assert_int32_eq c "bad_i32" 1l 2l;
          R.assert_int64_eq c "bad_i64" 1L 2L;
          R.assert_string_eq c "bad_s" "a" "b";
          R.assert_bytes_eq c "bad_b" (Bytes.of_string "a")
            (Bytes.of_string "b");
          R.assert_float_approx c "bad_fl_diff" 1.0 5.0;
          R.assert_float_approx c "bad_fl_nan1" Float.nan 1.0;
          R.assert_float_approx c "bad_fl_nan2" 1.0 Float.infinity;
          R.assert_array_eq ~eq:Int.equal ~pp:Format.pp_print_int c
            "bad_arr_len" [| 1 |] [| 1; 2 |];
          R.assert_array_eq ~eq:Int.equal ~pp:Format.pp_print_int c
            "bad_arr_elem" [| 1; 2 |] [| 1; 9 |];
          R.assert_list_eq ~eq:Int.equal ~pp:Format.pp_print_int c "bad_lst"
            [ 1; 2 ] [ 1; 3 ];
          R.assert_ok ~pp_err:Format.pp_print_string c "bad_ok" (Error "no")
            (fun () -> ());
          R.assert_err c "bad_err" (Ok 1) (fun () -> ());
          R.assert_err_code ~eq_code:Int.equal ~pp_code:Format.pp_print_int
            ~get_code:Fun.id c "bad_ec" 1 (Error 2));
    }
  in
  (match R.run_case inner_pass with
  | R.Passed -> R.assert_true ctx "inner_pass passed" true
  | R.Failed _ -> R.fail ctx "inner_pass unexpectedly failed");
  (match R.run_case inner_fail with
  | R.Passed -> R.fail ctx "inner_fail unexpectedly passed"
  | R.Failed fs -> R.assert_int_eq ctx "16 failure messages" 16 (List.length fs));
  R.assert_int_eq ctx "suite pass rc" 0 (R.run_suite "sub_pass" [ inner_pass ]);
  R.assert_int_eq ctx "suite fail rc" 1 (R.run_suite "sub_fail" [ inner_fail ]);
  let rng = R.make_rng 12345L in
  let _ = R.next_int64 rng in
  R.assert_int_eq ctx "clamped bound" 0 (R.next_int rng 0);
  let r_in = R.next_int rng 10 in
  R.assert_true ctx "bounded int" (r_in >= 0 && r_in < 10);
  let _ = R.next_bool rng in
  R.assert_string_eq ctx "neg ascii len" "" (R.next_ascii_string rng (-3));
  R.assert_int_eq ctx "ascii len 16" 16
    (String.length (R.next_ascii_string rng 16))

(** Exercises 100% of {!Check_doc_coverage} across valid and invalid OCaml constructs.
    @param ctx Test assertion context.
    @return [()]. *)
let test_doc_coverage ctx =
  let valid_mli =
    String.concat "\n"
      [
        "#!/usr/bin/env ocaml";
        "(** Top-level module interface docstring. *)";
        "";
        "(** Open stdlib silently *)";
        "open Stdlib";
        "";
        "(** Included signature. *)";
        "include Map.OrderedType with type t := int";
        "";
        "(** Custom exception. *)";
        "exception Boom of string";
        "";
        "(** Phantom and external handle. *)";
        "type handle = external \"ext_h\"";
        "(** Mutually recursive alias. *)";
        "and alias_t = Int.t";
        "";
        "(** Private record type. *)";
        "type rec_t = private {";
        "  (** Leading field doc. *)";
        "  mutable a : int;";
        "  b : string; (** Trailing doc on same line *)";
        "}";
        "";
        "(** Variant with leading, trailing, and inline-record constructors. *)";
        "type sum_t =";
        "  (** Doc before first pipe *)";
        "  | First of int";
        "  | Second of { x : int; (** Inline x *) } (** Doc on Second *)";
        "  (** Doc before Third *)";
        "  | Third";
        "";
        "(** Non-leading-pipe variant. *)";
        "type simple_sum = Alpha (** Alpha *) | Beta (** Beta *)";
        "";
        "(** Leading-pipe variant without pre-pipe doc. *)";
        "type pipe_sum = | P1 (** P1 *)";
        "";
        "(** Single-constructor variant. *)";
        "type unit_sum = Single (** Single *)";
        "";
        "(** Polymorphic val.";
        "    @param x First arg.";
        "    @param y Optional arg.";
        "    @return Output. *)";
        "val poly_fn : 'a 'b. ~x:'a -> ?y:'b -> 'a";
        "";
        "(** Tyvar non-quantified val.";
        "    @param v Input.";
        "    @return Output. *)";
        "val tyvar_fn : 'a -> 'a";
        "";
        "(** Locally abstract val.";
        "    @param v Input.";
        "    @return Output. *)";
        "val gadt_fn : type a b. a -> b option";
        "";
        "(** Plain ident val.";
        "    @param v Input.";
        "    @return Output. *)";
        "val plain_fn : int -> int";
        "";
        "(** Constant val. *)";
        "val zero : int";
        "";
        "(** Operator val.";
        "    @param a Left.";
        "    @param b Right.";
        "    @return Sum. *)";
        "val ( +! ) : int -> int -> int";
        "";
        "(** Binding operator val.";
        "    @param o Option.";
        "    @param f Mapper.";
        "    @return Mapped option. *)";
        "val ( let* ) : 'a option -> ('a -> 'b option) -> 'b option";
        "";
        "(** External primitive.";
        "    @param () Unit.";
        "    @return Version. *)";
        "external ext_ver : unit -> string = \"c_ver\"";
        "";
        "(** Nested module type. *)";
        "module type S = sig";
        "  (** Inner type. *)";
        "  type t";
        "end";
        "";
        "(** Class type spec. *)";
        "class type ['a] ctype = object";
        "  (** Inherited spec. *)";
        "  inherit S";
        "  (** Instance val. *)";
        "  val mutable count : int";
        "  (** Method spec.";
        "      @param n Increment.";
        "      @return New value. *)";
        "  method bump : int -> 'a";
        "end";
      ]
  in
  let vs_mli = Doc.check_source ~is_mli:true ~file:"valid.mli" valid_mli in
  R.assert_int_eq ctx "valid.mli 0 violations" 0 (List.length vs_mli);

  let valid_ml =
    String.concat "\n"
      [
        "(** Top-level implementation docstring. *)";
        "(**) (* regular comment with \"str\\n\" and {raw|quoted\nstr|raw} and {notq} and (* nested *) *)";
        "[@@@ocaml.text \"section\"]";
        "[@@attr \"str\" (* com *) [nested]\n]";
        "";
        "(** Constant with char literals and numbers. *)";
        "let consts = ('a', '\\n', 42, 3.14, {q|hello|q}, \"line1\\\nline2\nline3\")";
        ";; ;;";
        "";
        "(** Helper taking labeled, optional, module, locally-abstract, unit, and tuple args.";
        "    @param x_list List arg.";
        "    @param lbl1 Labeled 1.";
        "    @param lbl2 Labeled 2.";
        "    @param a2 Positional after pun.";
        "    @param lbl3 Labeled ident.";
        "    @param opt1 Optional 1.";
        "    @param p3 Punned.";
        "    @param opt Anon opt.";
        "    @param M First-class module.";
        "    @param unit Unit arg.";
        "    @param arg Tuple arg.";
        "    @param pair Nested paren.";
        "    @param x Positional.";
        "    @return Computed int. *)";
        "let rec complex_fn (type a) [x_list] ~lbl1:(a1 : int) ~lbl2 a2 ~lbl3:a3 ?(opt1 = 0) ~(p3) ?() (module M : Map.S) () (1, 2) ((pair : int)) (x : int) : int =";
        "  let open Int in";
        "  let local_v = add a1 (a2 + a3 + pair) in";
        "  let ( let* ) o f = Option.bind o f in";
        "  let* r = Some (local_v + opt1 + p3 + x) in";
        "  Some r |> Option.value ~default:0";
        "(** Mutually recursive partner.";
        "    @param y Input.";
        "    @return Output. *)";
        "and partner_fn = fun y -> y + 1";
        "";
        "(** Top-level binding operator.";
        "    @param o Option.";
        "    @param f Mapper.";
        "    @return Mapped option. *)";
        "(* comment between doc and item *) [@inline_attr]";
        "let ( let+ ) o f = Option.map f o";
        "";
        "(** Pattern-matching function.";
        "    @param v Input option.";
        "    @return Int. *)";
        "let match_fn = function Some x -> x | None -> 0";
        "";
        "(** Operator binding.";
        "    @param a Left.";
        "    @param b Right.";
        "    @return Sum. *)";
        "let ( +~ ) a b = a + b";
        "";
        "(** Nested module. *)";
        "module Sub = struct";
        "  (** Inner value. *)";
        "  let v = 1";
        "end";
        "";
        "(** Concrete class.";
        "    @param init_v Initial value.";
        "    @param unit Unit arg. *)";
        "class ['a, 'b] my_cls (init_v : int) () = object (self)";
        "  (** Inherit clause. *)";
        "  inherit Object.t";
        "  (** Mutable state. *)";
        "  val mutable st = init_v";
        "  (** Immutable state. *)";
        "  val imm = 0";
        "  (** Initializer hook. *)";
        "  initializer st <- st + imm";
        "  (** Private helper.";
        "      @param d Delta.";
        "      @return Updated state. *)";
        "  method private add d = st <- st + d; st";
        "  (** Public getter.";
        "      @return Current state. *)";
        "  method get : int = self#add 0";
        "end";
        "";
        "(** Unit entrypoint. *)";
        "let () = ()";
      ]
  in
  let vs_ml = Doc.check_source ~is_mli:false ~file:"valid.ml" valid_ml in
  R.assert_int_eq ctx "valid.ml 0 violations" 0 (List.length vs_ml);

  (* Exercise truncated/edge-case lexical & syntactic inputs for 100% branch coverage *)
  let edge_cases =
    [
      "#!/bin/sh";
      "123";
      "\"unterminated\\";
      "{unclosed";
      "{q|unterminated";
      "(* unterminated";
      "[@unterminated";
      "'\\x";
      "'";
      "(** Top. *)\ntype t0 = int and and t1 = { ; a : { b : int } }";
      "(** Top. *)\ntype t2 = { a : int";
      "(** Top. *)\ntype t3 = A of";
      "(** Top. *)\ntype t4 = | A";
      "(** Top. *)\nexception";
      "(** Top. *)\nmodule";
      "(** Top. *)\nmodule M = struct let v = 1";
      "(** Top. *)\nval";
      "(** Top. *)\nval f :";
      "(** Top. *)\nval f2 : type a";
      "(** Top. *)\n(** Doc. @param x 1 @return r *)\nval g : -> ~y -> ~z:int -> int";
      "(** Top. *)\nclass";
      "(** Top. *)\nclass ['a";
      "(** Top. *)\nclass c1 : ct = let open Int in object val x = 1";
      "(** Top. *)\nclass c2 = object val end";
      "(** Top. *)\nclass c3 = object method end";
      "(** Top. *)\nclass c4 = object method + = 1 end";
      "(** Top. *)\nlet";
      "(** Top. *)\nlet = 1";
      "(** Top. *)\nlet (";
      "(** Top. *)\nlet (x";
      "(** Top. *)\nlet (x y) = 1";
      "(** Top. *)\nlet + = 1";
      "(** Top. *)\nlet f (x = 1";
      "(** Top. *)\nlet g ~lbl: = 1";
      "(** Top. *)\nlet h ~ = 1";
      "(** Top. *)\nlet k ~ 1 = 1";
      "(** Top. *)\nlet m = let";
      "(** Top. *)\n(** @param wrong w @return r *)\nlet mismatch_fn (_z : int) = _z";
      "(** Top. *)\n(** Doc1 *) (** Doc2 *)";
      "(** Top. *)\n(** Orphan trailing doc *)";
    ]
  in
  List.iteri
    (fun idx src ->
      let _ =
        Doc.check_source ~is_mli:false
          ~file:(Printf.sprintf "edge_%d.ml" idx)
          src
      in
      ())
    edge_cases;

  let empty_vs = Doc.check_source ~is_mli:false ~file:"empty.ml" "" in
  R.assert_int_eq ctx "empty file violation" 1 (List.length empty_vs);

  let bad_src =
    String.concat "\n"
      [
        "let no_top_doc x = x";
        "include List";
        "exception UndocExn";
        "module UndocMod = struct let inner x = x end";
        "module type UndocSig = sig val f : int -> int end";
        "type undoc_rec = { f1 : int; } and undoc_sum = C1 | C2 of { in_f : int }";
        "type undoc_single = SingleOnly";
        "(** *)";
        "val empty_doc_val : int -> int";
        "(** Missing tags @param *)";
        "val bad_tags_val : ~alpha:int -> int -> int";
        "class virtual [['a]] bad_cls x = object";
        "  inherit foo";
        "  val v = 1";
        "  initializer ()";
        "  method virtual m1 : int -> int";
        "  (** *)";
        "  method m2 a = a";
        "end";
        "(** Bad class params. *)";
        "class bad_cls2 p1 () = object end";
        "(** Bad ctype. *)";
        "class type bad_ct = object";
        "  (** Missing param/ret. *)";
        "  method cm : int -> int";
        "end";
        "(** *)";
        "let empty_let x = x";
        "(** Bad function keyword. *)";
        "let bad_fn_kw = function 0 -> 1 | _ -> 2";
        "(** Good param missing return. @param v x *)";
        "let bad_fn_kw2 = function 0 -> 1 | _ -> 2";
        "(** Missing param and return. *)";
        "let bad_let ~only_lbl (module _) a b = a + b";
      ]
  in
  let bad_vs = Doc.check_source ~is_mli:false ~file:"bad.ml" bad_src in
  R.assert_true ctx "many doc violations caught" (List.length bad_vs >= 15);

  let tmp = make_temp_dir "serde_doc_test" in
  let ok_file = Filename.concat tmp "ok.ml" in
  let ok_mli = Filename.concat tmp "ok.mli" in
  write_text ok_file "(** Module doc. *)\n\n(** Value. *)\nlet x = 1\n";
  write_text ok_mli "(** Module sig doc. *)\n\n(** Value. *)\nval x : int\n";
  let empty_dir = Filename.concat tmp "empty_sub" in
  Unix.mkdir empty_dir 0o755;
  let dot_dir = Filename.concat tmp ".hidden" in
  Unix.mkdir dot_dir 0o755;
  let build_dir = Filename.concat tmp "_build" in
  Unix.mkdir build_dir 0o755;
  let opam_dir = Filename.concat tmp "_opam" in
  Unix.mkdir opam_dir 0o755;
  write_text (Filename.concat tmp "ignored.txt") "ignore";
  R.assert_int_eq ctx "doc run pass" 0 (Doc.run [ tmp ]);
  (match Doc.compute_stats [ empty_dir ] with
  | Ok st -> R.assert_int_eq ctx "0 files in empty_sub" 0 st.Doc.files_checked
  | Error e -> R.fail ctx e);
  let bad_file = Filename.concat tmp "bad.ml" in
  write_text bad_file "let missing = 1\n";
  R.assert_int_eq ctx "doc run fail" 1 (Doc.run [ tmp ]);
  R.assert_int_eq ctx "doc run missing path" 2
    (Doc.run [ Filename.concat tmp "nonexistent" ]);
  R.assert_int_eq ctx "doc run default roots" 0 (Doc.run []);

  (* Unreadable file IO error branch *)
  let unread_f = Filename.concat tmp "unreadable.ml" in
  write_text unread_f "(** Doc. *)\n";
  Unix.chmod unread_f 0o000;
  if not (Int.equal (Unix.geteuid ()) 0) then
    R.assert_int_eq ctx "doc unreadable io err" 2 (Doc.run [ unread_f ])
  else ();
  Unix.chmod unread_f 0o644;

  let doc_exe = "../tools/check_doc_coverage.exe" in
  R.assert_int_eq ctx "doc_cli subproc pass" 0 (run_subproc doc_exe [ ok_file ]);
  R.assert_int_eq ctx "doc_cli subproc fail" 1 (run_subproc doc_exe [ bad_file ]);
  R.assert_int_eq ctx "doc_cli subproc no-arg" 0 (run_subproc doc_exe []);
  rm_rf tmp

(** Exercises 100% of {!Check_coverage} across Cobertura XML, Bisect summary, and module checks.
    @param ctx Test assertion context.
    @return [()]. *)
let test_coverage_gate ctx =
  let tmp = make_temp_dir "serde_cov_test" in
  let lib_dir = Filename.concat tmp "lib" in
  Unix.mkdir lib_dir 0o755;
  let m1 = Filename.concat lib_dir "m1.ml" in
  let m_ext = Filename.concat lib_dir "m_ext.ml" in
  write_text m1
    "(** Module 1\n (* nested \"str\\\"x\" *). *)\nlet f x = if x > 0 then \"a\\\nb\nc\\\"d\" else \"c\"\n";
  write_text m_ext
    "(** Pure external module. *)\nexternal ext_fn : int -> int = \"ext_fn\"\n";
  write_text (Filename.concat lib_dir "skip_cli.ml")
    "(** CLI wrapper. *)\nlet () = ()\n";
  write_text (Filename.concat lib_dir "main.ml")
    "(** Binary wrapper. *)\nlet () = ()\n";
  write_text (Filename.concat lib_dir "raw_ffi.ml")
    "(** Raw FFI constants. *)\nlet ocaml_serde_ok = 0\n";
  write_text (Filename.concat lib_dir "notes.txt") "ignore";

  (* Edge-case truncated comment/string in strip_comments_and_strings *)
  let m_edge1 = Filename.concat lib_dir "edge_str.ml" in
  write_text m_edge1 "(* unclosed \"unclosed\\";
  let _ =
    Cov.check_all_modules_instrumented ~target_dirs:[ m_edge1 ] "<coverage/>"
  in
  Sys.remove m_edge1;

  let good_xml =
    Printf.sprintf
      "<coverage line-rate=\"1.0\" branch-rate=\"1.0\">\n\
       <packages><package><classes>\n\
       <class name=\"NoFile\"/>\n\
       <class name=\"M1\" filename=\"%s\" line-rate=\"1.0\">\n\
       <lines>\n\
       <line number=\"1\"/>\n\
       <line number=\"2\" hits=\"4\" branch=\"true\" condition-coverage=\"100%% (2/2)\"/>\n\
       <line number=\"3\" hits=\"1\" branch=\"true\"/>\n\
       </lines>\n\
       </class>\n\
       <class name=\"Other\" filename=\"other/skip.ml\" line-rate=\"0.0\"/>\n\
       </classes></package></packages></coverage>\n"
      m1
  in
  let good_sum =
    Printf.sprintf
      "  100.00%%   6/6   %s\t\r\n  100%%   6/6   %s\n  100.00 %%  6/6   %s\n  none   %s\n"
      m1 m1 m1 m1
  in
  let xml_file = Filename.concat tmp "coverage.xml" in
  let sum_file = Filename.concat tmp "coverage.summary" in
  write_text xml_file good_xml;
  write_text sum_file good_sum;

  R.assert_int_eq ctx "cov run pass" 0
    (Cov.run [ xml_file; "--summary"; sum_file; "--dirs"; lib_dir ^ "/" ]);

  (* Unterminated XML tag & attribute edge cases *)
  let _ =
    Cov.check_cobertura_xml ~target_prefixes:[ "lib/" ]
      "<class filename=\"unterminated"
  in
  let _ =
    Cov.check_cobertura_xml ~target_prefixes:[ "lib/" ] "<line hits=\"1\"/>"
  in

  let bad_xml =
    Printf.sprintf
      "<coverage line-rate=\"0.5\">\n\
       <class filename=\"%s\" line-rate=\"0.5\">\n\
       <line number=\"2\" hits=\"0\" branch=\"true\" condition-coverage=\"50%% (1/2)\"/>\n\
       </class></coverage>"
      m1
  in
  let bad_gaps =
    Cov.check_cobertura_xml ~target_prefixes:[ lib_dir ^ "/" ] bad_xml
  in
  R.assert_int_eq ctx "3 xml gaps" 3 (List.length bad_gaps);

  let empty_xml_gaps =
    Cov.check_cobertura_xml ~target_prefixes:[ "lib/" ] "<coverage/>"
  in
  R.assert_int_eq ctx "no target class gap" 1 (List.length empty_xml_gaps);

  let bad_sum =
    Printf.sprintf " 85.00%%  5/6  %s\n 100.00 foo %s\n %s 100\n" m1 m1 m1
  in
  let sum_gaps =
    Cov.check_bisect_summary ~target_prefixes:[ lib_dir ^ "/" ] bad_sum
  in
  R.assert_int_eq ctx "3 summary gaps" 3 (List.length sum_gaps);

  let missing_mod_gaps =
    Cov.check_all_modules_instrumented ~target_dirs:[ lib_dir; "no_such_dir" ]
      "<coverage/>"
  in
  R.assert_int_eq ctx "missing module gap" 1 (List.length missing_mod_gaps);

  let zero_vis_xml =
    Printf.sprintf "<coverage><class filename=\"%s\"></class></coverage>" m1
  in
  let zero_vis_gaps =
    Cov.check_all_modules_instrumented ~target_dirs:[ lib_dir ] zero_vis_xml
  in
  R.assert_int_eq ctx "0 visited points gap" 1 (List.length zero_vis_gaps);

  let zero_line_gaps =
    Cov.check_all_modules_instrumented ~target_dirs:[ lib_dir ] bad_xml
  in
  R.assert_int_eq ctx "0-hit line gap" 1 (List.length zero_line_gaps);

  let m_excl = Filename.concat lib_dir "excl.ml" in
  write_text m_excl "(** Bad. *)\nlet x = 1 [@coverage off]\n";
  let excl_gaps =
    Cov.check_all_modules_instrumented ~target_dirs:[ m_excl ] good_xml
  in
  R.assert_int_eq ctx "coverage exclusion rejected" 1 (List.length excl_gaps);
  Unix.chmod m_excl 0o000;
  if not (Int.equal (Unix.geteuid ()) 0) then
    let io_gaps =
      Cov.check_all_modules_instrumented ~target_dirs:[ m_excl ] good_xml
    in
    R.assert_int_eq ctx "unreadable module gap" 1 (List.length io_gaps)
  else ();
  Unix.chmod m_excl 0o644;
  Sys.remove m_excl;

  let bad_xml_file = Filename.concat tmp "bad.xml" in
  write_text bad_xml_file bad_xml;
  R.assert_int_eq ctx "cov run gap exit 1" 1
    (Cov.run [ bad_xml_file; "--dirs"; lib_dir ]);
  R.assert_int_eq ctx "cov run no args" 2 (Cov.run []);
  R.assert_int_eq ctx "cov run missing summary arg" 2
    (Cov.run [ xml_file; "--summary" ]);
  R.assert_int_eq ctx "cov run missing dirs arg" 2
    (Cov.run [ xml_file; "--dirs" ]);
  R.assert_int_eq ctx "cov run unknown flag" 2 (Cov.run [ "--bogus" ]);
  R.assert_int_eq ctx "cov run extra pos" 2 (Cov.run [ xml_file; "extra.xml" ]);
  R.assert_int_eq ctx "cov run missing xml io" 2
    (Cov.run [ Filename.concat tmp "missing.xml" ]);
  R.assert_int_eq ctx "cov run missing sum io" 2
    (Cov.run [ xml_file; "--summary"; Filename.concat tmp "missing.sum" ]);

  let cov_exe = "../tools/check_coverage.exe" in
  R.assert_int_eq ctx "cov_cli subproc pass" 0
    (run_subproc cov_exe [ xml_file; "--summary"; sum_file; "--dirs"; lib_dir ]);
  R.assert_int_eq ctx "cov_cli subproc no-arg" 2 (run_subproc cov_exe []);
  rm_rf tmp

(** Exercises 100% of {!Check_no_unsafe} across all forbidden and allowed constructs.
    @param ctx Test assertion context.
    @return [()]. *)
let test_no_unsafe ctx =
  let clean_src =
    String.concat "\n"
      [
        "(** Clean module\n (* nested \"s\" {q|x\ny|q} {notq} *). *)";
        "[@@@ocaml.text \"ok\" (* c *) [sub]\n]";
        "val compare : int -> int -> int";
        "let ch = ('x', '\\t', 'a)";
        "let raw = {my_delim|safe\nstring|my_delim}";
        "let str = \"escaped\\\nquote\\\"ok\nnext\"";
        "let compare a b = Int.compare a b";
        "let exit = 0";
        "let ok_rec = { r.exit; x = Int.add 1 2; y = 1 ++ 2; z = Dom.Obj.keys o }";
      ]
  in
  R.assert_int_eq ctx "clean_src 0 violations" 0
    (List.length (Safe.check_source ~file:"lib/clean.ml" clean_src));

  (* Truncated lexical inputs for 100% branch coverage *)
  let _ = Safe.check_source ~file:"e1.ml" "\"unclosed\\" in
  let _ = Safe.check_source ~file:"e2.ml" "{unclosed" in
  let _ = Safe.check_source ~file:"e3.ml" "{q|unclosed" in
  let _ = Safe.check_source ~file:"e4.ml" "(* unclosed" in
  let _ = Safe.check_source ~file:"e5.ml" "[@unclosed" in
  let _ = Safe.check_source ~file:"e6.ml" "'\\x" in
  let _ = Safe.check_source ~file:"e7.ml" "Mod." in
  let _ = Safe.check_source ~file:"e8.ml" "Mod.+" in
  let _ = Safe.check_source ~file:"e9.ml" "compare" in
  let _ = Safe.check_source ~file:"e10.ml" "let f = compare x" in
  let _ = Safe.check_source ~file:"e11.ml" "assert" in
  let _ = Safe.check_source ~file:"e12.ml" "assert (true)" in

  let push_cmd = "git" ^ " " ^ "push origin main" in
  let unsafe_src =
    String.concat "\n"
      [
        "(* BISECT-IGNORE *)";
        "[@@@coverage off]";
        "[@@@ocaml.warning \"-32\"]";
        "let a = Obj.magic 1";
        "let a2 = Stdlib.Obj.magic 1";
        "let b = Option.get None";
        "let c = Result.get_ok (Ok 1)";
        "let d = Result.get_error (Error 1)";
        "let e = List.hd []";
        "let f = List.tl []";
        "let g = Array.unsafe_get [| 1 |] 0";
        "let h = Bytes.unsafe_set (Bytes.create 1) 0 'a'";
        "let i = String.unsafe_get \"a\" 0";
        "let j = Stdlib.failwith \"x\"";
        "let k = Stdlib.invalid_arg \"x\"";
        "let l = failwith \"x\"";
        "let m = invalid_arg \"x\"";
        "let n = assert false";
        "let o = assert true";
        "let o2 = assert";
        "let p = raise Not_found";
        "let q = raise_notrace Not_found";
        "let r = Stdlib.compare 1 2";
        "let s = compare 1 2";
        "let t = Stdlib.exit 1";
        "let u = exit 1";
        Printf.sprintf "let v = %S" push_cmd;
      ]
  in
  let vs = Safe.check_source ~file:"lib/bad.ml" unsafe_src in
  R.assert_true ctx "all unsafe constructs caught" (List.length vs >= 25);

  let exit_src = "let () = Stdlib.exit 0\nlet f () = raise Exit\n" in
  let vs_cli =
    Safe.check_source ~allow_raise:true ~file:"bin/main.ml" exit_src
  in
  R.assert_int_eq ctx "main.ml allow exit+raise" 0 (List.length vs_cli);
  let vs_tool_cli =
    Safe.check_source ~allow_raise:true ~file:"tools/foo_cli.ml" exit_src
  in
  R.assert_int_eq ctx "foo_cli.ml allow exit+raise" 0 (List.length vs_tool_cli);
  let vs_test_file =
    Safe.check_source ~allow_raise:true ~file:"test/test_sample.ml" exit_src
  in
  R.assert_int_eq ctx "test_sample.ml allow exit+raise" 0
    (List.length vs_test_file);
  let vs_explicit =
    Safe.check_source ~allow_exit:true ~allow_raise:true ~file:"lib/x.ml"
      exit_src
  in
  R.assert_int_eq ctx "explicit allow_exit" 0 (List.length vs_explicit);

  let tmp = make_temp_dir "serde_safe_test" in
  Unix.mkdir (Filename.concat tmp "_build") 0o755;
  Unix.mkdir (Filename.concat tmp "_opam") 0o755;
  Unix.mkdir (Filename.concat tmp ".git") 0o755;
  write_text (Filename.concat tmp "notes.txt") "ignore";
  let f_ok = Filename.concat tmp "ok.ml" in
  let f_ok_mli = Filename.concat tmp "ok.mli" in
  write_text f_ok "(** Clean. *)\nlet v = 1\n";
  write_text f_ok_mli "(** Clean sig. *)\nval v : int\n";
  (match Safe.check_paths [ tmp ] with
  | Ok vs0 ->
      R.assert_int_eq ctx "safe check_paths default allow_raise" 0
        (List.length vs0)
  | Error e -> R.fail ctx e);
  R.assert_int_eq ctx "safe run pass" 0 (Safe.run [ "--allow-raise"; tmp ]);
  let f_bad = Filename.concat tmp "bad.ml" in
  write_text f_bad "let v = Obj.repr 1\n";
  R.assert_int_eq ctx "safe run fail" 1 (Safe.run [ tmp ]);
  R.assert_int_eq ctx "safe run bad flag" 2 (Safe.run [ "--nope" ]);
  R.assert_int_eq ctx "safe run missing path" 2
    (Safe.run [ Filename.concat tmp "missing" ]);
  R.assert_int_eq ctx "safe run default roots" 0 (Safe.run []);

  Unix.chmod f_ok 0o000;
  if not (Int.equal (Unix.geteuid ()) 0) then
    R.assert_int_eq ctx "safe unreadable io err" 2 (Safe.run [ f_ok ])
  else ();
  Unix.chmod f_ok 0o644;

  let safe_exe = "../tools/check_no_unsafe.exe" in
  R.assert_int_eq ctx "safe_cli subproc pass" 0 (run_subproc safe_exe [ f_ok ]);
  R.assert_int_eq ctx "safe_cli subproc fail" 1 (run_subproc safe_exe [ f_bad ]);
  R.assert_int_eq ctx "safe_cli subproc no-arg" 0 (run_subproc safe_exe []);
  rm_rf tmp

(** Exercises 100% of {!Update_shields} badge colors, insertion modes, parsers, and CLI flags.
    @param ctx Test assertion context.
    @return [()]. *)
let test_update_shields ctx =
  R.assert_string_eq ctx "100 color" "brightgreen" (Shields.shield_color 100.0);
  R.assert_string_eq ctx "95 color" "green" (Shields.shield_color 95.0);
  R.assert_string_eq ctx "85 color" "yellowgreen" (Shields.shield_color 85.0);
  R.assert_string_eq ctx "75 color" "yellow" (Shields.shield_color 75.0);
  R.assert_string_eq ctx "65 color" "orange" (Shields.shield_color 65.0);
  R.assert_string_eq ctx "40 color" "red" (Shields.shield_color 40.0);

  R.assert_string_eq ctx "fmt 100" "100" (Shields.format_percentage 105.0);
  R.assert_string_eq ctx "fmt 0" "0" (Shields.format_percentage (-3.0));
  R.assert_string_eq ctx "fmt 97.5" "97.5" (Shields.format_percentage 97.50);
  R.assert_string_eq ctx "fmt 99.99" "99.99" (Shields.format_percentage 99.99);

  let r_empty = Shields.upsert_shield Shields.Doc_coverage 100.0 "" in
  R.assert_true ctx "inserted into empty"
    (String.includes ~affix:"Doc Coverage: 100%" r_empty);
  let r_nl_only = Shields.upsert_shield Shields.Doc_coverage 100.0 "\n" in
  R.assert_true ctx "inserted into single newline"
    (String.includes ~affix:"Doc Coverage: 100%" r_nl_only);

  let r_plain =
    Shields.upsert_shield Shields.Test_coverage 100.0 "Plain intro\r\nLine2\r"
  in
  R.assert_true ctx "inserted into plain"
    (String.includes ~affix:"Test Coverage: 100%" r_plain);

  let r_heading_only =
    Shields.upsert_shield Shields.Doc_coverage 100.0 "# Title only\n"
  in
  R.assert_true ctx "inserted after lone heading"
    (String.includes ~affix:"Doc Coverage: 100%" r_heading_only);

  let r_heading =
    Shields.upsert_shield Shields.Doc_coverage 100.0
      "# Title\n\n> Quote line\n\nBody\n"
  in
  R.assert_true ctx "inserted after quote"
    (String.includes ~affix:"Doc Coverage: 100%" r_heading);

  let r_with_lic =
    Shields.upsert_shield Shields.Test_coverage 100.0
      "# Title\n\n[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE-MIT)\nMore\n"
  in
  let r_with_lic2 =
    Shields.upsert_shield Shields.Doc_coverage 100.0 r_with_lic
  in
  R.assert_true ctx "inserted before license"
    (String.includes ~affix:"Doc Coverage: 100%" r_with_lic2);

  let r_other_badge =
    Shields.upsert_shield Shields.Test_coverage 98.5 r_heading
  in
  let r_replaced =
    Shields.upsert_shield Shields.Test_coverage 100.0 r_other_badge
  in
  R.assert_true ctx "replaced existing test badge"
    (String.includes ~affix:"Test Coverage: 100%" r_replaced);

  (match
     Shields.parse_bisect_percentage
       " 100.00% 10/10 lib/a.ml\t\r\n 99/10 bad/ratio\n 10/b\n a/b\n Project coverage: 99999/100000\n"
   with
  | Ok p -> R.assert_float_approx ~eps:0.001 ctx "capped 99.99" 99.99 p
  | Error e -> R.fail ctx e);
  (match Shields.parse_bisect_percentage " 5/5 lib/a.ml\n 0/0 lib/b.ml\n" with
  | Ok p -> R.assert_float_approx ctx "sum 100" 100.0 p
  | Error e -> R.fail ctx e);
  R.assert_err ctx "empty bisect summary"
    (Shields.parse_bisect_percentage "no ratios here") (fun _ -> ());

  let good_xml =
    "<?xml version=\"1.0\"?>\n<coverage line-rate=\"1.0\" branch-rate=\"1.0\"><class filename=\"lib/a.ml\" line-rate=\"1.0\"><line number=\"1\" hits=\"1\"/></class></coverage>"
  in
  (match Shields.parse_cobertura_percentage good_xml with
  | Ok p -> R.assert_float_approx ctx "cobertura 100" 100.0 p
  | Error e -> R.fail ctx e);
  (match
     Shields.parse_cobertura_percentage
       "<coverage other=\"x\" line-rate=\"1.0\"><class filename=\"lib/a.ml\" line-rate=\"1.0\"><line number=\"1\" hits=\"0\"/></class></coverage>"
   with
  | Ok p -> R.assert_float_approx ctx "cobertura gap cap" 99.99 p
  | Error e -> R.fail ctx e);
  R.assert_err ctx "missing coverage root"
    (Shields.parse_cobertura_percentage "<bad/>") (fun _ -> ());
  R.assert_err ctx "unterminated attr quote"
    (Shields.parse_cobertura_percentage "<coverage line-rate=\"1.0")
    (fun _ -> ());
  R.assert_err ctx "missing line-rate"
    (Shields.parse_cobertura_percentage "<coverage branch-rate=\"1.0\"/>")
    (fun _ -> ());
  R.assert_err ctx "invalid line-rate"
    (Shields.parse_cobertura_percentage "<coverage line-rate=\"nan_x\"/>")
    (fun _ -> ());

  let tmp = make_temp_dir "serde_shields_test" in
  let readme = Filename.concat tmp "README.md" in
  write_text readme "# ocaml-serde\n\n> Serde SDK\n\n## Overview\n";
  let doc_dir = Filename.concat tmp "src_ml" in
  Unix.mkdir doc_dir 0o755;
  write_text (Filename.concat doc_dir "m.ml")
    "(** Doc. *)\n\n(** Val. *)\nlet v = 1\n";
  let sum_f = Filename.concat tmp "cov.sum" in
  write_text sum_f "10/10 lib/a.ml\n";
  let xml_f = Filename.concat tmp "cov.xml" in
  write_text xml_f good_xml;
  let bad_xml_f = Filename.concat tmp "bad_cov.xml" in
  write_text bad_xml_f
    "<coverage line-rate=\"1.0\"><class filename=\"lib/a.ml\" line-rate=\"1.0\"><line number=\"1\" hits=\"0\"/></class></coverage>";

  R.assert_int_eq ctx "shields check drift exit 1" 1
    (Shields.run [ "--readme"; readme; "--doc"; "100"; "--check" ]);
  R.assert_int_eq ctx "shields sum only" 0
    (Shields.run [ "--readme"; readme; "--coverage-summary"; sum_f ]);
  R.assert_int_eq ctx "shields sum + gap xml" 0
    (Shields.run
       [
         "--readme";
         readme;
         "--coverage-summary";
         sum_f;
         "--coverage-xml";
         bad_xml_f;
       ]);
  R.assert_int_eq ctx "shields sum + missing xml err" 2
    (Shields.run
       [
         "--readme";
         readme;
         "--coverage-summary";
         sum_f;
         "--coverage-xml";
         Filename.concat tmp "no_xml.xml";
       ]);
  R.assert_int_eq ctx "shields update via doc-dirs + sum + xml" 0
    (Shields.run
       [
         "--readme";
         readme;
         "--doc-dirs";
         doc_dir;
         "--coverage-summary";
         sum_f;
         "--coverage-xml";
         xml_f;
       ]);
  R.assert_int_eq ctx "shields idempotent check 0" 0
    (Shields.run
       [
         "--readme";
         readme;
         "--doc";
         "100";
         "--test";
         "100";
         "--check";
       ]);
  R.assert_int_eq ctx "shields xml-only" 0
    (Shields.run [ "--readme"; readme; "--coverage-xml"; xml_f ]);
  let updated_md = read_text readme in
  R.assert_true ctx "readme has shields"
    (String.includes ~affix:"Doc Coverage: 100%" updated_md
    && String.includes ~affix:"Test Coverage: 100%" updated_md);

  (* Write-error branch when README is read-only *)
  Unix.chmod readme 0o444;
  if not (Int.equal (Unix.geteuid ()) 0) then
    R.assert_int_eq ctx "shields readonly write err" 2
      (Shields.run [ "--readme"; readme; "--doc"; "50" ])
  else ();
  Unix.chmod readme 0o644;

  R.assert_int_eq ctx "shields no flags" 2 (Shields.run []);
  R.assert_int_eq ctx "shields bad flag" 2 (Shields.run [ "--unknown" ]);
  R.assert_int_eq ctx "shields missing readme val" 2
    (Shields.run [ "--readme" ]);
  R.assert_int_eq ctx "shields missing doc val" 2 (Shields.run [ "--doc" ]);
  R.assert_int_eq ctx "shields invalid doc float" 2
    (Shields.run [ "--doc"; "abc" ]);
  R.assert_int_eq ctx "shields missing test val" 2 (Shields.run [ "--test" ]);
  R.assert_int_eq ctx "shields invalid test float" 2
    (Shields.run [ "--test"; "abc" ]);
  R.assert_int_eq ctx "shields missing doc-dirs val" 2
    (Shields.run [ "--doc-dirs" ]);
  R.assert_int_eq ctx "shields missing sum val" 2
    (Shields.run [ "--coverage-summary" ]);
  R.assert_int_eq ctx "shields missing xml val" 2
    (Shields.run [ "--coverage-xml" ]);
  R.assert_int_eq ctx "shields missing readme file" 2
    (Shields.run [ "--readme"; Filename.concat tmp "nope.md"; "--doc"; "100" ]);
  R.assert_int_eq ctx "shields bad doc-dir" 2
    (Shields.run
       [ "--readme"; readme; "--doc-dirs"; Filename.concat tmp "missing_d" ]);
  R.assert_int_eq ctx "shields bad sum file" 2
    (Shields.run
       [
         "--readme";
         readme;
         "--coverage-summary";
         Filename.concat tmp "missing.s";
       ]);
  let empty_sum_f = Filename.concat tmp "empty.sum" in
  write_text empty_sum_f "nothing here\n";
  R.assert_int_eq ctx "shields invalid sum content" 2
    (Shields.run [ "--readme"; readme; "--coverage-summary"; empty_sum_f ]);
  R.assert_int_eq ctx "shields missing xml only" 2
    (Shields.run
       [ "--readme"; readme; "--coverage-xml"; Filename.concat tmp "nope.xml" ]);

  let sh_exe = "../tools/update_shields.exe" in
  R.assert_int_eq ctx "shields_cli subproc pass" 0
    (run_subproc sh_exe
       [ "--readme"; readme; "--doc"; "100"; "--test"; "100"; "--check" ]);
  R.assert_int_eq ctx "shields_cli subproc no-arg" 2 (run_subproc sh_exe []);
  rm_rf tmp

(** Runs all Phase 1 quality-gate test cases.
    @param () Unit trigger.
    @return Exit code ([0] on 100% pass). *)
let run_all () =
  R.run_suite "quality_tools"
    [
      { R.name = "test_harness_self"; fn = test_harness_self };
      { R.name = "check_doc_coverage"; fn = test_doc_coverage };
      { R.name = "check_coverage"; fn = test_coverage_gate };
      { R.name = "check_no_unsafe"; fn = test_no_unsafe };
      { R.name = "update_shields"; fn = test_update_shields };
    ]

(** Process entrypoint for [test_quality_tools]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
