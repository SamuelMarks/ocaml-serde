(** Binary entrypoint for the [ocaml-serde] command-line tool. *)

(** Transfers process control to {!Ocaml_serde_cli.Cli_runner.run_stdio}. *)
let () =
  Stdlib.exit (Ocaml_serde_cli.Cli_runner.run_stdio (Array.to_list Sys.argv))
