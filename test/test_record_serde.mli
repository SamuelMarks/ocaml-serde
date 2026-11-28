(** Exhaustive unit and property suite for {!Ocaml_serde.Field_attr}, {!Ocaml_serde.Scalar}, and {!Ocaml_serde.Record}. *)

(** Executes the field-attribute, scalar-witness, record, union, and recursive-schema serde test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
