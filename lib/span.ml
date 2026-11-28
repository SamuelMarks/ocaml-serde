(** Source byte-offset, line, and column location spans for diagnostic reporting. *)

(** Immutable 1-based line/column and 0-based byte-offset span within an input source. *)
type t = {
  source : string;  (** Logical input label (e.g. ["<string>"] or file path). *)
  line : int;  (** 1-based line number ([0] when unknown/synthetic). *)
  column : int;  (** 1-based column number ([0] when unknown/synthetic). *)
  byte_offset : int;  (** 0-based byte offset from start of input. *)
}

(** Synthetic zeroed span for in-memory values without source coordinates. *)
let dummy : t = { source = "<none>"; line = 0; column = 0; byte_offset = 0 }

(** Constructs a source location span.
    @param source Optional source label (defaults to ["<input>"]).
    @param line 1-based line number.
    @param column 1-based column number.
    @param byte_offset 0-based byte offset.
    @param () Trailing unit argument.
    @return Constructed {!t} record. *)
let make ?(source : string = "<input>") ~(line : int) ~(column : int)
    ~(byte_offset : int) () : t =
  { source; line; column; byte_offset }

(** Converts a C FFI {!Raw_ffi.ocaml_serde_loc_pod} into a {!t}.
    @param source Optional source label.
    @param pod Raw C DOM node location POD.
    @return Converted {!t} record. *)
let of_loc_pod ?(source : string = "<input>")
    (pod : Raw_ffi.ocaml_serde_loc_pod) : t =
  {
    source;
    line = Int64.to_int pod.Raw_ffi.loc_line;
    column = Int64.to_int pod.Raw_ffi.loc_column;
    byte_offset = Int64.to_int pod.Raw_ffi.loc_byte_offset;
  }

(** Converts a C FFI {!Raw_ffi.ocaml_serde_parse_err_pod} into an optional {!t}.
    @param source Optional source label.
    @param pod Raw C parse error POD.
    @return [Some span] when [pe_line > 0], or [None] when unset. *)
let of_parse_err_pod ?(source : string = "<input>")
    (pod : Raw_ffi.ocaml_serde_parse_err_pod) : t option =
  if Int64.compare pod.Raw_ffi.pe_line 0L > 0 then
    Some
      {
        source;
        line = Int64.to_int pod.Raw_ffi.pe_line;
        column = Int64.to_int pod.Raw_ffi.pe_column;
        byte_offset = Int64.to_int pod.Raw_ffi.pe_byte_offset;
      }
  else None

(** Tests structural equality of two spans.
    @param a First span.
    @param b Second span.
    @return [true] if all fields match. *)
let equal (a : t) (b : t) : bool =
  String.equal a.source b.source
  && Int.equal a.line b.line
  && Int.equal a.column b.column
  && Int.equal a.byte_offset b.byte_offset

(** Total lexicographic ordering over spans.
    @param a First span.
    @param b Second span.
    @return Negative, zero, or positive ordering integer. *)
let compare a b =
  let cs = String.compare a.source b.source in
  if not (Int.equal cs 0) then cs
  else
    let cl = Int.compare a.line b.line in
    if not (Int.equal cl 0) then cl
    else
      let cc = Int.compare a.column b.column in
      if not (Int.equal cc 0) then cc
      else Int.compare a.byte_offset b.byte_offset

(** Formats a span as ["source:line:column (offset N)"].
    @param span Span to format.
    @return Human-readable coordinate string. *)
let to_string (span : t) : string =
  Printf.sprintf "%s:%d:%d (offset %d)" span.source span.line span.column
    span.byte_offset

(** Pretty-prints a span onto a [Format.formatter].
    @param fmt Destination formatter.
    @param span Span to print.
    @return [()]. *)
let pp (fmt : Format.formatter) (span : t) : unit =
  Format.pp_print_string fmt (to_string span)
