(** Exhaustive unit suite for {!Ocaml_serde.C_struct} reflection, path accessors, CLI/form/JSON/patch serde, and zero-JSON-text OCaml Record/Class bridges. *)

(** Executes the reflected C89 struct serde and bridge test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
