(** Strongly-typed command-line argument parser for the [ocaml-serde] CLI. *)

open Ocaml_serde
open Result_syntax

(** Subcommands under [ocaml-serde json ...]. *)
type json_op =
  | Fmt of {
      pretty : bool;  (** Pretty-print output ([true] unless [--compact]). *)
      jsonc : bool;  (** Allow comments and trailing commas on input. *)
    }  (** Format or minify a JSON / JSONC document. *)
  | Canonicalize  (** Emit RFC 8785 JCS canonical JSON. *)
  | Validate of {
      schema_path : string;  (** Path to Draft 2020-12 / OpenAPI 3.2 schema file. *)
    }  (** Validate input JSON against a JSON Schema file. *)
  | Get of {
      pointer : string;  (** RFC 6901 JSON Pointer expression. *)
    }  (** Extract value at an RFC 6901 JSON Pointer. *)
  | Query of {
      jsonpath : string;  (** RFC 9535 JSONPath selector expression. *)
    }  (** Evaluate an RFC 9535 JSONPath query. *)
  | Patch of {
      patch_path : string;  (** Path to RFC 6902 JSON Patch array file. *)
    }  (** Apply an RFC 6902 JSON Patch document. *)
  | Merge_patch of {
      patch_path : string;  (** Path to RFC 7396 Merge Patch file. *)
    }  (** Apply an RFC 7396 JSON Merge Patch document. *)
  | Diff of {
      target_path : string;  (** Path to target JSON document for RFC 6902 diff. *)
    }  (** Compute RFC 6902 JSON Patch diff from input to target. *)
  | Ndjson  (** Normalize and re-emit Newline-Delimited JSON records. *)

(** Subcommands under [ocaml-serde sql ...]. *)
type sql_op =
  | Ddl_to_json_schema of {
      dialect : Sql_dialect.t;  (** Source/target SQL dialect. *)
    }  (** Parse SQL [CREATE TABLE] DDL into Draft 2020-12 JSON Schema. *)
  | Json_to_insert of {
      dialect : Sql_dialect.t;  (** Target SQL dialect. *)
      table : string;  (** Target SQL table identifier. *)
    }  (** Convert JSON row array into a dialect-safe SQL [INSERT] statement. *)

(** Parsed top-level CLI command specification. *)
type command =
  | Help  (** Print CLI usage synopsis. *)
  | Version  (** Print semantic version string. *)
  | Json_cmd of {
      op : json_op;  (** JSON operation variant. *)
      input : string;  (** Input file path (["-"] for standard input). *)
      output : string;  (** Output file path (["-"] for standard output). *)
    }  (** Execute a JSON subcommand. *)
  | Case_cmd of {
      rule : Case_rule.t;  (** Target [@serde] case transformation rule. *)
      ident : string;  (** Source identifier string to transform. *)
    }  (** Rewrite an identifier using a [@serde] case rule. *)
  | Sql_cmd of {
      op : sql_op;  (** SQL operation variant. *)
      input : string;  (** Input file path (["-"] for standard input). *)
      output : string;  (** Output file path (["-"] for standard output). *)
    }  (** Execute a SQL subcommand. *)

(** Returns the full multi-line [--help] usage text for [ocaml-serde].
    @param () Unit argument.
    @return Formatted help message string. *)
let usage_text () =
  String.concat "\n"
    [
      "Usage: ocaml-serde <command> [options]";
      "";
      "Commands:";
      "  json fmt [--compact] [--jsonc] [-i <in|->] [-o <out|->]";
      "  json canonicalize [-i <in|->] [-o <out|->]";
      "  json validate --schema <schema.json> [-i <in|->]";
      "  json get --pointer </a/0> [-i <in|->] [-o <out|->]";
      "  json query --path <$.items[*]> [-i <in|->] [-o <out|->]";
      "  json patch --patch <ops.json> [-i <in|->] [-o <out|->]";
      "  json merge-patch --patch <merge.json> [-i <in|->] [-o <out|->]";
      "  json diff --target <dst.json> [-i <src|->] [-o <out|->]";
      "  json ndjson [-i <in|->] [-o <out|->]";
      "  case --rule <snake_case|camelCase|PascalCase|...> <identifier>";
      "  sql ddl-to-json-schema --dialect <sqlite|postgres|mysql|db2|odbc> [-i <in|->] [-o <out|->]";
      "  sql json-to-insert --table <tbl> --dialect <d> [-i <in|->] [-o <out|->]";
      "  --help | -h       Print this help message";
      "  --version | -v    Print ocaml-serde version";
      "";
    ]

(** Requires a flag value following [flag_name].
    @param flag_name CLI flag name.
    @param rest Remaining CLI tokens.
    @return [Ok (value, tail)] or [Error Invalid_argument]. *)
let take_flag_val flag_name rest =
  match rest with
  | v :: tl when not (String.equal v "") -> Ok (v, tl)
  | [] | _ :: _ ->
      fail Error.Invalid_argument
        (Printf.sprintf "Missing argument value after '%s'" flag_name)

(** Parses options for [ocaml-serde json <subcmd> ...].
    @param sub JSON subcommand token.
    @param rest Remaining CLI tokens.
    @return [Ok command] or [Error Invalid_argument]. *)
let parse_json_sub sub rest =
  let inp = ref "-" in
  let outp = ref "-" in
  let pretty = ref true in
  let jsonc = ref false in
  let aux_arg : string option ref = ref None in
  let rec scan toks =
    match toks with
    | [] -> Ok ()
    | ("-i" | "--input") :: tl ->
        let* v, rem = take_flag_val "-i" tl in
        inp := v;
        scan rem
    | ("-o" | "--output") :: tl ->
        let* v, rem = take_flag_val "-o" tl in
        outp := v;
        scan rem
    | "--compact" :: tl ->
        pretty := false;
        scan tl
    | "--jsonc" :: tl ->
        jsonc := true;
        scan tl
    | ("--schema" | "--pointer" | "--path" | "--patch" | "--target") as fl :: tl
      ->
        let* v, rem = take_flag_val fl tl in
        aux_arg := Some v;
        scan rem
    | unknown :: _ ->
        fail Error.Invalid_argument
          (Printf.sprintf "Unrecognized json option '%s'" unknown)
  in
  let* () = scan rest in
  let require_aux label =
    match !aux_arg with
    | Some v -> Ok v
    | None ->
        fail Error.Invalid_argument
          (Printf.sprintf "Missing required '%s' flag for 'json %s'" label sub)
  in
  let+ op =
    match sub with
    | "fmt" -> Ok (Fmt { pretty = !pretty; jsonc = !jsonc })
    | "canonicalize" -> Ok Canonicalize
    | "validate" ->
        let+ schema_path = require_aux "--schema" in
        Validate { schema_path }
    | "get" ->
        let+ pointer = require_aux "--pointer" in
        Get { pointer }
    | "query" ->
        let+ jsonpath = require_aux "--path" in
        Query { jsonpath }
    | "patch" ->
        let+ patch_path = require_aux "--patch" in
        Patch { patch_path }
    | "merge-patch" ->
        let+ patch_path = require_aux "--patch" in
        Merge_patch { patch_path }
    | "diff" ->
        let+ target_path = require_aux "--target" in
        Diff { target_path }
    | "ndjson" -> Ok Ndjson
    | _ ->
        fail Error.Invalid_argument
          (Printf.sprintf "Unknown json subcommand '%s'" sub)
  in
  Json_cmd { op; input = !inp; output = !outp }

(** Parses [ocaml-serde case --rule <r> <ident>].
    @param toks Tokens after ["case"].
    @return [Ok Case_cmd] or [Error Invalid_argument]. *)
let parse_case toks =
  let rule_opt = ref None in
  let ident_opt = ref None in
  let rec loop ts =
    match ts with
    | [] -> Ok ()
    | ("--rule" | "-r") :: tl ->
        let* r_str, rem = take_flag_val "--rule" tl in
        let* r = Case_rule.of_string r_str in
        rule_opt := Some r;
        loop rem
    | tok :: tl ->
        if String.starts_with ~prefix:"-" tok then
          fail Error.Invalid_argument
            (Printf.sprintf "Unknown case flag '%s'" tok)
        else (
          ident_opt := Some tok;
          loop tl)
  in
  let* () = loop toks in
  match (!rule_opt, !ident_opt) with
  | Some rule, Some ident -> Ok (Case_cmd { rule; ident })
  | None, _ -> fail Error.Invalid_argument "Missing '--rule <rule>' for 'case'"
  | Some _, None ->
      fail Error.Invalid_argument "Missing '<identifier>' argument for 'case'"

(** Parses [ocaml-serde sql <subcmd> ...].
    @param sub SQL subcommand token.
    @param rest Remaining CLI tokens.
    @return [Ok Sql_cmd] or [Error Invalid_argument]. *)
let parse_sql_sub sub rest =
  let inp = ref "-" in
  let outp = ref "-" in
  let dialect_opt = ref None in
  let table_opt = ref None in
  let rec scan toks =
    match toks with
    | [] -> Ok ()
    | ("-i" | "--input") :: tl ->
        let* v, rem = take_flag_val "-i" tl in
        inp := v;
        scan rem
    | ("-o" | "--output") :: tl ->
        let* v, rem = take_flag_val "-o" tl in
        outp := v;
        scan rem
    | ("--dialect" | "-d") :: tl ->
        let* d_str, rem = take_flag_val "--dialect" tl in
        let* d = Sql_dialect.of_string d_str in
        dialect_opt := Some d;
        scan rem
    | ("--table" | "-t") :: tl ->
        let* t_str, rem = take_flag_val "--table" tl in
        table_opt := Some t_str;
        scan rem
    | unknown :: _ ->
        fail Error.Invalid_argument
          (Printf.sprintf "Unrecognized sql option '%s'" unknown)
  in
  let* () = scan rest in
  let dialect = Option.value ~default:Sql_dialect.Postgres !dialect_opt in
  let+ op =
    match sub with
    | "ddl-to-json-schema" -> Ok (Ddl_to_json_schema { dialect })
    | "json-to-insert" -> (
        match !table_opt with
        | Some table -> Ok (Json_to_insert { dialect; table })
        | None ->
            fail Error.Invalid_argument
              "Missing '--table <tbl>' for 'sql json-to-insert'")
    | _ ->
        fail Error.Invalid_argument
          (Printf.sprintf "Unknown sql subcommand '%s'" sub)
  in
  Sql_cmd { op; input = !inp; output = !outp }

(** Parses raw CLI arguments (excluding [argv\[0\]]) into a strongly-typed {!command}.
    @param args Argument token list after executable name.
    @return [Ok command] or [Error Error.t]. *)
let parse args =
  match args with
  | [] | [ "--help" ] | [ "-h" ] | [ "help" ] -> Ok Help
  | [ "--version" ] | [ "-v" ] | [ "version" ] -> Ok Version
  | "json" :: sub :: rest -> parse_json_sub sub rest
  | [ "json" ] ->
      fail Error.Invalid_argument "Missing subcommand after 'json'"
  | "case" :: rest -> parse_case rest
  | "sql" :: sub :: rest -> parse_sql_sub sub rest
  | [ "sql" ] ->
      fail Error.Invalid_argument "Missing subcommand after 'sql'"
  | cmd :: _ ->
      fail Error.Invalid_argument
        (Printf.sprintf "Unknown top-level command '%s'" cmd)
