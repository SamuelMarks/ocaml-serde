(** CLI executable wrapper interface for {!Ocaml_serde_tools.Check_no_unsafe}. *)

(** Runs the strong-typing safety auditor CLI using process arguments.
    @param () Unit entrypoint trigger.
    @return Exit status code from {!Ocaml_serde_tools.Check_no_unsafe.run}. *)
val main : unit -> int
