(** Exhaustive unit and CLI integration suite for Phase 1 quality gates and {!Test_runner}. *)

(** Executes the quality-gate test suite and returns its exit code.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
