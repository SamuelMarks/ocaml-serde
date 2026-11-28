(** Exhaustive unit and subprocess integration suite for {!Ocaml_serde_cli.Cli_args}, {!Ocaml_serde_cli.Cli_runner}, and [bin/main.exe]. *)

(** Executes the [ocaml-serde] CLI argument parser, runner, and subprocess test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
