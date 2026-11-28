(** Exhaustive unit suite for {!Ocaml_serde.Class_serde} OCaml 5.5 OOP object serialization, deserialization, and atomic in-place patching. *)

(** Executes the OOP class serde test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
