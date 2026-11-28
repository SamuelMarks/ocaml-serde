(** Source byte-offset, line, and column location spans for diagnostic reporting. *)

(** Immutable 1-based line/column and 0-based byte-offset span within an input source. *)
type t = {
  source : string;  (** Logical input label (e.g. ["<string>"] or file path). *)
  line : int;  (** 1-based line number ([0] when unknown/synthetic). *)
  column : int;  (** 1-based column number ([0] when unknown/synthetic). *)
  byte_offset : int;  (** 0-based byte offset from start of input. *)
}

(** Synthetic zeroed span for in-memory values without source coordinates. *)
val dummy : t

(** Constructs a source location span.
    @param source Optional source label (defaults to ["<input>"]).
    @param line 1-based line number.
    @param column 1-based column number.
    @param byte_offset 0-based byte offset.
    @param () Trailing unit argument.
    @return Constructed {!t} record. *)
val make :
  ?source:string -> line:int -> column:int -> byte_offset:int -> unit -> t

(** Converts a C FFI {!Raw_ffi.ocaml_serde_loc_pod} into a {!t}.
    @param source Optional source label.
    @param pod Raw C DOM node location POD.
    @return Converted {!t} record. *)
val of_loc_pod : ?source:string -> Raw_ffi.ocaml_serde_loc_pod -> t

(** Converts a C FFI {!Raw_ffi.ocaml_serde_parse_err_pod} into an optional {!t}.
    @param source Optional source label.
    @param pod Raw C parse error POD.
    @return [Some span] when [pe_line > 0], or [None] when unset. *)
val of_parse_err_pod :
  ?source:string -> Raw_ffi.ocaml_serde_parse_err_pod -> t option

(** Tests structural equality of two spans.
    @param a First span.
    @param b Second span.
    @return [true] if all fields match. *)
val equal : t -> t -> bool

(** Total lexicographic ordering over spans.
    @param a First span.
    @param b Second span.
    @return Negative, zero, or positive ordering integer. *)
val compare : t -> t -> int

(** Formats a span as ["source:line:column (offset N)"].
    @param span Span to format.
    @return Human-readable coordinate string. *)
val to_string : t -> string

(** Pretty-prints a span onto a [Format.formatter].
    @param fmt Destination formatter.
    @param span Span to print.
    @return [()]. *)
val pp : Format.formatter -> t -> unit
