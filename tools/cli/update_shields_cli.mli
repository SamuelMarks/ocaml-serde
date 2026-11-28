(** CLI executable wrapper interface for {!Ocaml_serde_tools.Update_shields}. *)

(** Runs the README shield updater CLI using process arguments.
    @param () Unit entrypoint trigger.
    @return Exit status code from {!Ocaml_serde_tools.Update_shields.run}. *)
val main : unit -> int
