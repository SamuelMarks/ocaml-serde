(** Exhaustive unit, property, GC root-retention, epoch-invalidation, and zero-copy {!Ocaml_serde.Raw_ptr} suite for {!Ocaml_serde.Json_value} and {!Ocaml_serde.Dom}. *)

(** Executes the JSON AST, zero-copy DOM, and raw-pointer handoff test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
