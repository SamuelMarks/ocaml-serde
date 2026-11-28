(** Exhaustive unit suite for {!Ocaml_serde.Sql_ddl}, {!Ocaml_serde.Sql_dml}, {!Ocaml_serde.Sql} struct/class/record & array shapes, and {!Ocaml_serde.Sql.Make_driver}. *)

(** Executes the 5-dialect SQL DDL, DML, struct/class/record hydration, and driver functor test suite.
    @param () Unit trigger.
    @return [0] when all assertions pass, [1] otherwise. *)
val run_all : unit -> int
