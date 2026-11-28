(** CLI executable wrapper interface for {!Ocaml_serde_tools.Check_doc_coverage}. *)

(** Runs the documentation coverage CLI using process arguments.
    @param () Unit entrypoint trigger.
    @return Exit status code from {!Ocaml_serde_tools.Check_doc_coverage.run}. *)
val main : unit -> int
