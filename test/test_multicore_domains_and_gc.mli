(** 8-Domain concurrent OCaml 5.5 multicore & [Gc.compact ()] torture suite for {!Ocaml_serde.Domains} and {!Ocaml_serde.version}. *)

(** Executes the multicore domains and GC torture test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
