(** Exhaustive unit and subprocess integration suite for {!Ocaml_serde_cli.Cli_args}, {!Ocaml_serde_cli.Cli_runner}, and [bin/main.exe]. *)

(** Alias for {!Test_runner}. *)
module R = Test_runner

(** Alias for {!Ocaml_serde.Error}. *)
module Error = Ocaml_serde.Error

(** Alias for {!Ocaml_serde_cli.Cli_args}. *)
module Args = Ocaml_serde_cli.Cli_args

(** Alias for {!Ocaml_serde_cli.Cli_runner}. *)
module Runner = Ocaml_serde_cli.Cli_runner

(** Spawns [prog] with [args] and [stdin_str], returning its exit status code.
    @param stdin_str UTF-8 payload piped to child standard input.
    @param prog Executable path.
    @param args Arguments excluding [argv.(0)].
    @return Child process exit code. *)
let run_subproc ?(stdin_str = "") prog args =
  let in_r, in_w = Unix.pipe ~cloexec:true () in
  Unix.clear_close_on_exec in_r;
  let dev_null =
    Unix.openfile Filename.null [ Unix.O_WRONLY; Unix.O_CLOEXEC ] 0o666
  in
  Unix.clear_close_on_exec dev_null;
  let argv = Array.of_list (prog :: args) in
  let pid =
    Unix.create_process_env prog argv (Unix.environment ()) in_r dev_null
      dev_null
  in
  Unix.close in_r;
  Unix.close dev_null;
  if String.length stdin_str > 0 then (
    let b = Bytes.of_string stdin_str in
    let _ = Unix.write in_w b 0 (Bytes.length b) in
    ());
  Unix.close in_w;
  let _, st = Unix.waitpid [] pid in
  match st with
  | Unix.WEXITED code -> code
  | Unix.WSIGNALED _ | Unix.WSTOPPED _ -> 128

(** Exercises 100% of {!Args.parse}, {!Runner.run}, {!Runner.default_capabilities}, {!Runner.run_stdio}, and [bin/main.exe].
    @param ctx Assertion context.
    @return [()]. *)
let test_cli_full ctx =
  R.assert_true ctx "usage_text"
    (String.includes ~affix:"ocaml-serde" (Args.usage_text ()));

  (* Valid argument parses *)
  List.iter
    (fun args ->
      R.assert_ok ~pp_err:Error.pp ctx
        (String.concat " " args)
        (Args.parse args)
        (fun _ -> ()))
    [
      [];
      [ "--help" ];
      [ "-h" ];
      [ "help" ];
      [ "--version" ];
      [ "-v" ];
      [ "version" ];
      [ "json"; "fmt"; "--compact"; "--jsonc"; "-i"; "in.json"; "-o"; "out.json" ];
      [ "json"; "canonicalize"; "--input"; "-"; "--output"; "-" ];
      [ "json"; "validate"; "--schema"; "s.json" ];
      [ "json"; "get"; "--pointer"; "/a/0" ];
      [ "json"; "query"; "--path"; "$.a" ];
      [ "json"; "patch"; "--patch"; "p.json" ];
      [ "json"; "merge-patch"; "--patch"; "m.json" ];
      [ "json"; "diff"; "--target"; "t.json" ];
      [ "json"; "ndjson" ];
      [ "case"; "--rule"; "snake_case"; "userId" ];
      [ "case"; "-r"; "camelCase"; "user_id" ];
      [ "sql"; "ddl-to-json-schema"; "--dialect"; "postgres"; "-i"; "-"; "-o"; "-" ];
      [ "sql"; "ddl-to-json-schema"; "--dialect"; "postgres"; "--input"; "-"; "--output"; "-" ];
      [ "sql"; "json-to-insert"; "-t"; "users"; "-d"; "sqlite" ];
    ];

  (* Invalid argument parses *)
  List.iter
    (fun bad_args ->
      R.assert_err ctx (String.concat " " bad_args) (Args.parse bad_args)
        (fun _ -> ()))
    [
      [ "unknown" ];
      [ "json" ];
      [ "json"; "bogus" ];
      [ "json"; "fmt"; "-i" ];
      [ "json"; "fmt"; "-i"; "" ];
      [ "json"; "fmt"; "-o" ];
      [ "json"; "fmt"; "--bogus" ];
      [ "json"; "validate" ];
      [ "json"; "get" ];
      [ "json"; "query" ];
      [ "json"; "patch" ];
      [ "json"; "merge-patch" ];
      [ "json"; "diff" ];
      [ "case" ];
      [ "case"; "--rule"; "snake_case" ];
      [ "case"; "--bad" ];
      [ "sql" ];
      [ "sql"; "bogus" ];
      [ "sql"; "json-to-insert" ];
      [ "sql"; "json-to-insert"; "--table" ];
      [ "sql"; "ddl-to-json-schema"; "-i" ];
      [ "sql"; "ddl-to-json-schema"; "-o" ];
      [ "sql"; "ddl-to-json-schema"; "--dialect" ];
      [ "sql"; "ddl-to-json-schema"; "--bogus" ];
    ];

  (* Pure capability-injected Runner.run across all subcommands & error branches *)
  let files = Hashtbl.create 8 in
  Hashtbl.replace files "s.json" "{\"type\":\"object\",\"required\":[\"a\"]}";
  Hashtbl.replace files "p.json" "[{\"op\":\"add\",\"path\":\"/b\",\"value\":2}]";
  Hashtbl.replace files "m.json" "{\"b\":9}";
  Hashtbl.replace files "t.json" "{\"a\":1,\"c\":3}";
  Hashtbl.replace files "in.json" "{\"b\":2,\"a\":1}";
  let stdin_ref = ref "{\"a\":1}" in
  let stdout_buf = Buffer.create 256 in
  let stderr_buf = Buffer.create 256 in
  let caps : Runner.capabilities =
    {
      Runner.read_stdin = (fun () -> Ok !stdin_ref);
      read_file =
        (fun p ->
          match Hashtbl.find_opt files p with
          | Some v -> Ok v
          | None -> Error (Error.make Error.Io "missing file"));
      write_stdout =
        (fun s ->
          Buffer.add_string stdout_buf s;
          Ok ());
      write_stderr = (fun s -> Buffer.add_string stderr_buf s);
      write_file =
        (fun p s ->
          Hashtbl.replace files p s;
          Ok ());
    }
  in
  R.assert_int_eq ctx "run help" 0 (Runner.run caps [ "--help" ]);
  R.assert_int_eq ctx "run ver" 0 (Runner.run caps [ "--version" ]);
  R.assert_int_eq ctx "run case" 0
    (Runner.run caps [ "case"; "--rule"; "snake_case"; "myField" ]);
  R.assert_int_eq ctx "run fmt" 0
    (Runner.run caps [ "json"; "fmt"; "--compact"; "--jsonc" ]);
  R.assert_int_eq ctx "run fmt pretty file" 0
    (Runner.run caps [ "json"; "fmt"; "-i"; "in.json"; "-o"; "out.json" ]);
  R.assert_int_eq ctx "run canon" 0 (Runner.run caps [ "json"; "canonicalize" ]);
  R.assert_int_eq ctx "run validate" 0
    (Runner.run caps [ "json"; "validate"; "--schema"; "s.json" ]);
  R.assert_int_eq ctx "run get" 0
    (Runner.run caps [ "json"; "get"; "--pointer"; "/a" ]);
  R.assert_int_eq ctx "run query" 0
    (Runner.run caps [ "json"; "query"; "--path"; "$.a" ]);
  R.assert_int_eq ctx "run patch" 0
    (Runner.run caps [ "json"; "patch"; "--patch"; "p.json" ]);
  R.assert_int_eq ctx "run merge" 0
    (Runner.run caps [ "json"; "merge-patch"; "--patch"; "m.json" ]);
  R.assert_int_eq ctx "run diff" 0
    (Runner.run caps [ "json"; "diff"; "--target"; "t.json" ]);
  stdin_ref := "{\"a\":1}\n{\"a\":2}\n";
  R.assert_int_eq ctx "run ndjson" 0 (Runner.run caps [ "json"; "ndjson" ]);
  stdin_ref := "CREATE TABLE t (id BIGINT PRIMARY KEY)";
  R.assert_int_eq ctx "run sql ddl" 0
    (Runner.run caps [ "sql"; "ddl-to-json-schema"; "--dialect"; "postgres" ]);
  stdin_ref := "[{\"id\":1}]";
  R.assert_int_eq ctx "run sql insert" 0
    (Runner.run caps
       [ "sql"; "json-to-insert"; "--table"; "t"; "--dialect"; "sqlite" ]);

  (* Usage error (exit 2) and runtime failure (exit 1) *)
  R.assert_int_eq ctx "usage exit 2" 2 (Runner.run caps [ "bogus" ]);
  stdin_ref := "{bad_json";
  R.assert_int_eq ctx "runtime exit 1" 1
    (Runner.run caps [ "json"; "canonicalize" ]);

  (* default_capabilities & run_stdio on real temporary files + subprocess main.exe *)
  let tmp_in =
    Filename.concat (Filename.get_temp_dir_name ())
      (Printf.sprintf "cli_in_%d.json" (Unix.getpid ()))
  in
  let tmp_out =
    Filename.concat (Filename.get_temp_dir_name ())
      (Printf.sprintf "cli_out_%d.json" (Unix.getpid ()))
  in
  R.assert_ok ~pp_err:Error.pp ctx "def write_file"
    (Runner.default_capabilities.Runner.write_file tmp_in "{\"k\":1}")
    (fun () -> ());
  R.assert_int_eq ctx "run_stdio empty argv" 0 (Runner.run_stdio []);
  R.assert_int_eq ctx "run_stdio file" 0
    (Runner.run_stdio
       [ "ocaml-serde"; "json"; "canonicalize"; "-i"; tmp_in; "-o"; tmp_out ]);
  R.assert_int_eq ctx "run_stdio missing file" 1
    (Runner.run_stdio
       [
         "ocaml-serde";
         "json";
         "canonicalize";
         "-i";
         "/nonexistent_serde_cli_dir/x.json";
       ]);
  R.assert_int_eq ctx "run_stdio bad out path" 1
    (Runner.run_stdio
       [
         "ocaml-serde";
         "json";
         "canonicalize";
         "-i";
         tmp_in;
         "-o";
         "/nonexistent_serde_cli_dir/out.json";
       ]);
  R.assert_int_eq ctx "run_stdio usage err stderr" 2
    (Runner.run_stdio [ "ocaml-serde"; "--unknown-flag" ]);
  Sys.remove tmp_in;
  if Sys.file_exists tmp_out then Sys.remove tmp_out;

  (* Exercise Sys_error guards on closed stdin/stdout fds in default_capabilities *)
  let saved_stdin = Unix.dup Unix.stdin in
  Unix.close Unix.stdin;
  let closed_in_res = Runner.default_capabilities.Runner.read_stdin () in
  Unix.dup2 saved_stdin Unix.stdin;
  Unix.close saved_stdin;
  R.assert_err ctx "closed stdin Sys_error" closed_in_res (fun _ -> ());

  flush stdout;
  let saved_stdout = Unix.dup Unix.stdout in
  let null_fd = Unix.openfile Filename.null [ Unix.O_WRONLY ] 0o666 in
  Unix.close Unix.stdout;
  let closed_out_res = Runner.default_capabilities.Runner.write_stdout "x" in
  Unix.dup2 null_fd Unix.stdout;
  Unix.close null_fd;
  (try flush stdout with Sys_error _ -> ());
  Unix.dup2 saved_stdout Unix.stdout;
  Unix.close saved_stdout;
  R.assert_err ctx "closed stdout Sys_error" closed_out_res (fun _ -> ());

  let main_exe = "../bin/main.exe" in
  R.assert_int_eq ctx "main.exe --version" 0
    (run_subproc main_exe [ "--version" ]);
  R.assert_int_eq ctx "main.exe stdin json fmt" 0
    (run_subproc ~stdin_str:"{\"x\":1}" main_exe [ "json"; "canonicalize" ]);
  R.assert_int_eq ctx "main.exe bad arg exit 2" 2
    (run_subproc main_exe [ "--bogus-flag" ])

(** Executes all test cases in [test_cli].
    @param () Unit trigger.
    @return Exit code ([0] on success). *)
let run_all () =
  R.run_suite "cli" [ { R.name = "cli_full"; fn = test_cli_full } ]

(** Process entrypoint for [test_cli]. *)
let () =
  let rc = run_all () in
  if Int.equal rc 0 then () else exit rc
