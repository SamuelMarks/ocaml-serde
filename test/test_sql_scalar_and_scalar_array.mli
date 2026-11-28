(** Exhaustive unit suite for {!Ocaml_serde.Sql_dialect}, {!Ocaml_serde.Sql_value}, {!Ocaml_serde.Sql_array}, and scalar / scalar-array {!Ocaml_serde.Sql.Shape} codecs across all 5 SQL dialects. *)

(** Executes the SQL scalar and scalar-array serde test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
