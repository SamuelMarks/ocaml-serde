(** Parity and error-lifting unit suite for {!Ocaml_serde_ctypes} against {!Ocaml_serde.Raw_ffi}. *)

(** Executes the [ocaml-serde-ctypes] parity test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
