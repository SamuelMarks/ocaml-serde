(** CLI executable wrapper interface for {!Ocaml_serde_tools.Check_coverage}. *)

(** Runs the test coverage CLI using process arguments.
    @param () Unit entrypoint trigger.
    @return Exit status code from {!Ocaml_serde_tools.Check_coverage.run}. *)
val main : unit -> int
