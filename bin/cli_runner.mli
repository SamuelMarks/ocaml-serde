(** Pure capability-injected execution engine for the [ocaml-serde] CLI. *)

(** Injected I/O capabilities enabling 100% deterministic in-memory unit testing of all CLI paths. *)
type capabilities = {
  read_stdin : unit -> (string, Ocaml_serde.Error.t) result;  (** Reads all UTF-8 bytes from standard input. *)
  read_file : string -> (string, Ocaml_serde.Error.t) result;  (** Reads all UTF-8 bytes from a filesystem path. *)
  write_stdout : string -> (unit, Ocaml_serde.Error.t) result;  (** Writes output text to standard output. *)
  write_stderr : string -> unit;  (** Writes diagnostic text to standard error. *)
  write_file : string -> string -> (unit, Ocaml_serde.Error.t) result;  (** Writes output text to a filesystem path. *)
}

(** Default OS standard-stream and filesystem {!capabilities}. *)
val default_capabilities : capabilities

(** Executes a CLI invocation ([args] without [argv\[0\]]) under [caps] and returns a POSIX exit code ([0] success, [1] runtime/validation failure, [2] CLI usage error).
    @param caps Injected I/O capability record.
    @param args Raw argument list ([argv] without [argv\[0\]]).
    @return Process exit code ([0], [1], or [2]). *)
val run : capabilities -> string list -> int

(** Executes a full [Sys.argv] list ([argv\[0\] :: args]) against {!default_capabilities}.
    @param argv Full [Sys.argv] token list.
    @return Process exit code ([0], [1], or [2]). *)
val run_stdio : string list -> int
