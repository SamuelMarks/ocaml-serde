(** Strong-typing and safe-subset static auditor banning unsafe casts, partial
    unwraps, unchecked exceptions, warning/coverage suppressions, polymorphic
    handle comparisons, and forbidden push commands across OCaml sources. *)

(** Single safety or strong-typing violation discovered in an OCaml file. *)
type violation = {
  file : string;  (** Path to the offending [.ml] or [.mli] file. *)
  line : int;  (** 1-based line number where the forbidden construct starts. *)
  col : int;  (** 1-based column number where the forbidden construct starts. *)
  construct : string;  (** Identifier or directive that triggered the violation. *)
  reason : string;  (** Human-readable explanation of why the construct is banned. *)
}

(** Audits a single OCaml source or interface string for banned constructs.
    @param allow_exit Whether [Stdlib.exit] / [exit] is permitted (true only for CLI entrypoints).
    @param allow_raise Whether [raise] / [raise_notrace] is permitted (false by default).
    @param file Logical file path used in diagnostics.
    @param content UTF-8 source text to inspect.
    @return Ordered list of [violation] records (empty when 100% compliant). *)
val check_source :
  ?allow_exit:bool ->
  ?allow_raise:bool ->
  file:string ->
  string ->
  violation list

(** Recursively audits a list of files or directories for banned constructs.
    @param allow_raise Whether [raise] is permitted in scanned files.
    @param paths File or directory roots to scan (defaults to [["lib"; "lib_ctypes"; "bin"; "tools"]] when empty).
    @return [Ok violations] on success or [Error io_detail] when a root is missing or unreadable. *)
val check_paths :
  ?allow_raise:bool -> string list -> (violation list, string) result

(** Command-line entrypoint scanning target paths and returning a process exit code.
    @param argv Command-line arguments ([--allow-raise] followed by file/directory paths).
    @return [0] when zero violations exist, [1] when violations are found, or [2] on CLI/IO error. *)
val run : string list -> int
