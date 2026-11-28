(** CLI executable wrapper for {!Ocaml_serde_tools.Update_shields}. *)

(** Runs the README shield updater CLI using process arguments.
    @param () Unit entrypoint trigger.
    @return Exit status code from {!Ocaml_serde_tools.Update_shields.run}. *)
let main () =
  let argc = Array.length Sys.argv in
  let args =
    if argc <= 1 then [] else Array.to_list (Array.sub Sys.argv 1 (argc - 1))
  in
  Ocaml_serde_tools.Update_shields.run args

(** Process entrypoint invoking {!main}. *)
let () =
  let rc = main () in
  if Int.equal rc 0 then () else Stdlib.exit rc
