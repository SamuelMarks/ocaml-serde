(** Exhaustive unit and property suite for {!Ocaml_serde.Pointer}, {!Ocaml_serde.Jsonpath}, {!Ocaml_serde.Patch}, and {!Ocaml_serde.Json_schema}. *)

(** Executes the RFC 6901 Pointer, RFC 9535 JSONPath, RFC 6902/7396 Patch, and Draft 2020-12 Schema test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
