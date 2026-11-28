(** Exhaustive unit and property suite for {!Ocaml_serde.Span}, {!Ocaml_serde.Error}, {!Ocaml_serde.Result_syntax}, {!Ocaml_serde.Int128}, {!Ocaml_serde.Decimal}, {!Ocaml_serde.Number}, {!Ocaml_serde.Payload}, and {!Ocaml_serde.Parse_options}. *)

(** Executes the core error, span, numeric, payload, and parse-options test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
