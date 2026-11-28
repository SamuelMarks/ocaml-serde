(** Exhaustive unit and 1-byte chunk torture suite for {!Ocaml_serde.Ndjson} and {!Ocaml_serde.Push_parser}. *)

(** Executes the NDJSON and incremental push-parser test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
