(** Exhaustive unit suite for OCaml 5.5 Algebraic Effects in {!Ocaml_serde.Effects}. *)

(** Executes the OCaml 5.5 algebraic effects test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
