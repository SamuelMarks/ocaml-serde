(** Exhaustive unit suite for {!Ocaml_serde.Case_rule} and {!Ocaml_serde.Enum}. *)

(** Executes the case-rule and enum-string serde test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
