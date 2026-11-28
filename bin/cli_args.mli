(** Strongly-typed command-line argument parser for the [ocaml-serde] CLI. *)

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
      dialect : Ocaml_serde.Sql_dialect.t;  (** Source/target SQL dialect. *)
    }  (** Parse SQL [CREATE TABLE] DDL into Draft 2020-12 JSON Schema. *)
  | Json_to_insert of {
      dialect : Ocaml_serde.Sql_dialect.t;  (** Target SQL dialect. *)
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
      rule : Ocaml_serde.Case_rule.t;  (** Target [@serde] case transformation rule. *)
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
val usage_text : unit -> string

(** Parses raw CLI arguments (excluding [argv\[0\]]) into a strongly-typed {!command}.
    @param args Argument token list after executable name.
    @return [Ok command] or [Error Error.t]. *)
val parse : string list -> (command, Ocaml_serde.Error.t) result
