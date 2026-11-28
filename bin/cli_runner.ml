(** Pure capability-injected execution engine for the [ocaml-serde] CLI. *)

open Ocaml_serde
open Result_syntax

(** Injected I/O capabilities enabling 100% deterministic in-memory unit testing of all CLI paths. *)
type capabilities = {
  read_stdin : unit -> (string, Error.t) result;  (** Reads all UTF-8 bytes from standard input. *)
  read_file : string -> (string, Error.t) result;  (** Reads all UTF-8 bytes from a filesystem path. *)
  write_stdout : string -> (unit, Error.t) result;  (** Writes output text to standard output. *)
  write_stderr : string -> unit;  (** Writes diagnostic text to standard error. *)
  write_file : string -> string -> (unit, Error.t) result;  (** Writes output text to a filesystem path. *)
}

(** Reads all bytes from an [in_channel] into a [Buffer.t].
    @param ic Input channel.
    @return Accumulated string. *)
let read_all_channel ic =
  let buf = Buffer.create 4096 in
  let tmp = Bytes.create 4096 in
  let rec loop () =
    let n = input ic tmp 0 4096 in
    if Int.equal n 0 then Buffer.contents buf
    else (
      Buffer.add_subbytes buf tmp 0 n;
      loop ())
  in
  loop ()

(** Default OS standard-stream and filesystem {!capabilities}. *)
let default_capabilities =
  {
    read_stdin =
      (fun () ->
        try Ok (read_all_channel stdin)
        with Sys_error msg -> Error (Error.make Error.Io msg));
    read_file =
      (fun path ->
        try
          let ic = open_in_bin path in
          let data = read_all_channel ic in
          close_in ic;
          Ok data
        with Sys_error msg -> Error (Error.make Error.Io (path ^ ": " ^ msg)));
    write_stdout =
      (fun s ->
        try
          output_string stdout s;
          flush stdout;
          Ok ()
        with Sys_error msg -> Error (Error.make Error.Io msg));
    write_stderr =
      (fun s ->
        output_string stderr s;
        flush stderr);
    write_file =
      (fun path s ->
        try
          let oc = open_out_bin path in
          output_string oc s;
          close_out oc;
          Ok ()
        with Sys_error msg -> Error (Error.make Error.Io (path ^ ": " ^ msg)));
  }

(** Reads input from ["-"] (stdin) or a file path via [caps].
    @param caps I/O capabilities.
    @param src Path or ["-"].
    @return [Ok content] or [Error Io]. *)
let load_input caps src =
  if String.equal src "-" then caps.read_stdin () else caps.read_file src

(** Writes output to ["-"] (stdout) or a file path via [caps] (appending trailing newline if missing).
    @param caps I/O capabilities.
    @param dst Path or ["-"].
    @param body Output payload string.
    @return [Ok ()] or [Error Io]. *)
let emit_output caps dst body =
  let formatted =
    if String.ends_with ~suffix:"\n" body then body else body ^ "\n"
  in
  if String.equal dst "-" then caps.write_stdout formatted
  else caps.write_file dst formatted

(** Executes a parsed [json] subcommand under [caps].
    @param caps I/O capabilities.
    @param op JSON subcommand variant.
    @param input Input source specifier.
    @param output Output destination specifier.
    @return [Ok ()] or [Error e]. *)
let exec_json caps op input output =
  let* raw_in = load_input caps input in
  match op with
  | Cli_args.Fmt { pretty; jsonc } ->
      let options =
        if jsonc then Parse_options.jsonc else Parse_options.strict
      in
      let* dom = Dom.parse_string ~options raw_in in
      let res = Dom.to_string ~pretty dom in
      let _ = Dom.close dom in
      let* out_str = res in
      emit_output caps output out_str
  | Cli_args.Canonicalize ->
      let* dom = Dom.parse_string raw_in in
      let res = Dom.to_string ~canonical:true dom in
      let _ = Dom.close dom in
      let* out_str = res in
      emit_output caps output out_str
  | Cli_args.Validate { schema_path } ->
      let* schema_raw = caps.read_file schema_path in
      let* sc = Json_schema.of_string schema_raw in
      let res = Json_schema.validate_string sc raw_in in
      let _ = Json_schema.close sc in
      let* () = res in
      emit_output caps output "valid"
  | Cli_args.Get { pointer } ->
      let* dom = Dom.parse_string raw_in in
      let res =
        let* ptr = Pointer.of_string pointer in
        let* child = Pointer.get_dom dom ptr in
        Dom.to_string child
      in
      let _ = Dom.close dom in
      let* out_str = res in
      emit_output caps output out_str
  | Cli_args.Query { jsonpath } ->
      let* dom = Dom.parse_string raw_in in
      let res =
        let* q = Jsonpath.compile jsonpath in
        let* matches = Jsonpath.query_dom dom q in
        let s = Dom.to_string matches in
        let _ = Dom.close matches in
        s
      in
      let _ = Dom.close dom in
      let* out_str = res in
      emit_output caps output out_str
  | Cli_args.Patch { patch_path } ->
      let* patch_raw = caps.read_file patch_path in
      let* doc_jv = Json_value.of_string raw_in in
      let* patch_dom = Dom.parse_string patch_raw in
      let ops_res = Patch.ops_of_dom patch_dom in
      let _ = Dom.close patch_dom in
      let* ops = ops_res in
      let* patched = Patch.apply_values doc_jv ops in
      let* out_str = Json_value.to_string patched in
      emit_output caps output out_str
  | Cli_args.Merge_patch { patch_path } ->
      let* patch_raw = caps.read_file patch_path in
      let* out_str = Patch.merge_patch_string raw_in patch_raw in
      emit_output caps output out_str
  | Cli_args.Diff { target_path } ->
      let* target_raw = caps.read_file target_path in
      let* src_jv = Json_value.of_string raw_in in
      let* dst_jv = Json_value.of_string target_raw in
      let* ops = Patch.diff_values src_jv dst_jv in
      let ops_jv = Json_value.Array (List.map Patch.op_to_json_value ops) in
      let* out_str = Json_value.to_string ~pretty:true ops_jv in
      emit_output caps output out_str
  | Cli_args.Ndjson ->
      let* items = Ndjson.parse_values raw_in in
      let* out_str = Ndjson.serialize_values items in
      emit_output caps output out_str

(** Executes a parsed [sql] subcommand under [caps].
    @param caps I/O capabilities.
    @param op SQL subcommand variant.
    @param input Input source specifier.
    @param output Output destination specifier.
    @return [Ok ()] or [Error e]. *)
let exec_sql caps op input output =
  let* raw_in = load_input caps input in
  match op with
  | Cli_args.Ddl_to_json_schema _ ->
      let* schema_jv = Sql_ddl.ddl_to_json_schema raw_in in
      let* out_str = Json_value.to_string ~pretty:true schema_jv in
      emit_output caps output out_str
  | Cli_args.Json_to_insert { dialect; table } ->
      let* jv = Json_value.of_string raw_in in
      let* sql_str = Sql_dml.json_to_insert_literal_sql ~dialect ~table_name:table jv in
      emit_output caps output sql_str

(** Executes a CLI invocation ([args] without [argv\[0\]]) under [caps] and returns a POSIX exit code ([0] success, [1] runtime/validation failure, [2] CLI usage error).
    @param caps Injected I/O capability record.
    @param args Raw argument list ([argv] without [argv\[0\]]).
    @return Process exit code ([0], [1], or [2]). *)
let run caps args =
  match Cli_args.parse args with
  | Error e ->
      caps.write_stderr (Error.to_string e ^ "\n");
      2
  | Ok cmd -> (
      let outcome =
        match cmd with
        | Cli_args.Help -> caps.write_stdout (Cli_args.usage_text ())
        | Cli_args.Version ->
            let* ver = Ocaml_serde.version () in
            emit_output caps "-" ("ocaml-serde " ^ ver)
        | Cli_args.Case_cmd { rule; ident } ->
            let* transformed = Case_rule.apply rule ident in
            emit_output caps "-" transformed
        | Cli_args.Json_cmd { op; input; output } ->
            exec_json caps op input output
        | Cli_args.Sql_cmd { op; input; output } ->
            exec_sql caps op input output
      in
      match outcome with
      | Ok () -> 0
      | Error e ->
          caps.write_stderr (Error.to_string e ^ "\n");
          1)

(** Executes a full [Sys.argv] list ([argv\[0\] :: args]) against {!default_capabilities}.
    @param argv Full [Sys.argv] token list.
    @return Process exit code ([0], [1], or [2]). *)
let run_stdio argv =
  let args = match argv with [] -> [] | _prog :: rest -> rest in
  run default_capabilities args
