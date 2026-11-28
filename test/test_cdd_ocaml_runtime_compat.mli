(** End-to-end compatibility and 100% coverage suite for {!Ocaml_serde.Runtime} as a drop-in [Json_runtime] for [../cdd-ocaml] [Codec_gen]. *)

(** Executes the [cdd-ocaml] [Json_runtime] compatibility test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
