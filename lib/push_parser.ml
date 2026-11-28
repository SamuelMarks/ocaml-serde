(** Incremental non-blocking JSON push parser backed by `cdd_json_push_parser`. *)

open Result_syntax

(** Opaque handle to an incremental C89 push parser state machine. *)
type t = Raw_ffi.ocaml_serde_push

(** Snapshot of buffered byte count and open container nesting depth. *)
type status = {
  buffered_bytes : int;  (** Total bytes buffered in current unfinished document. *)
  depth : int;  (** Current open object or array container nesting depth. *)
}

(** Allocates and initializes a new incremental {!t} push parser.
    @param () Unit argument.
    @return [Ok parser] or [Error Memory]. *)
let create () : (t, Error.t) result =
  Error.lift_ffi (Raw_ffi.ocaml_serde_push_new ())

(** Releases [parser] and frees its internal C accumulation buffer (idempotent).
    @param parser Push parser handle.
    @return [Ok ()] or [Error e]. *)
let close (parser : t) : (unit, Error.t) result =
  Error.lift_ffi (Raw_ffi.ocaml_serde_push_close parser)

(** Checks whether [parser] still wraps a live non-closed C handle.
    @param parser Push parser handle.
    @return [true] when live, [false] after {!close}. *)
let is_valid (parser : t) : bool = Raw_ffi.ocaml_serde_push_is_valid parser

(** Feeds a [bytes] slice into [parser].
    @param pos Optional 0-based start offset (defaults to [0]).
    @param len Optional slice byte count (defaults to remaining length).
    @param parser Active push parser handle.
    @param chunk Source bytes buffer.
    @return [Ok ()] or [Error Out_of_bounds] / [Error Closed_handle] / [Error Memory]. *)
let feed_bytes ?(pos : int = 0) ?(len : int option) (parser : t) (chunk : bytes)
    : (unit, Error.t) result =
  let total = Bytes.length chunk in
  let actual_len = match len with Some n -> n | None -> total - pos in
  let* slice = Payload.of_bytes_slice ~pos ~len:actual_len chunk in
  let buf =
    if Int.equal pos 0 && Int.equal actual_len total then chunk
    else Payload.to_bytes slice
  in
  Error.lift_ffi (Raw_ffi.ocaml_serde_push_feed parser buf actual_len)

(** Feeds an UTF-8 [string] chunk into [parser].
    @param parser Active push parser handle.
    @param chunk Source string chunk.
    @return [Ok ()] or [Error Closed_handle] / [Error Memory]. *)
let feed_string (parser : t) (chunk : string) : (unit, Error.t) result =
  let b = Bytes.of_string chunk in
  Error.lift_ffi (Raw_ffi.ocaml_serde_push_feed parser b (Bytes.length b))

(** Feeds a validated {!Payload.t} slice into [parser].
    @param parser Active push parser handle.
    @param payload Source payload slice.
    @return [Ok ()] or [Error Closed_handle] / [Error Memory]. *)
let feed_payload (parser : t) (payload : Payload.t) : (unit, Error.t) result =
  let b = Payload.to_bytes payload in
  Error.lift_ffi (Raw_ffi.ocaml_serde_push_feed parser b (Bytes.length b))

(** Queries the current buffered byte length and container depth of [parser].
    @param parser Active push parser handle.
    @return [Ok status] or [Error Closed_handle]. *)
let status (parser : t) : (status, Error.t) result =
  let+ buffered_bytes, depth_i32 =
    Error.lift_ffi (Raw_ffi.ocaml_serde_push_status parser)
  in
  { buffered_bytes; depth = Int32.to_int depth_i32 }

(** Finalizes the accumulated stream into an owned mutable {!Dom.t} and resets the push buffer for reuse.
    @param parser Active push parser handle.
    @return [Ok dom] or [Error Parse] / [Error Closed_handle] / [Error Memory]. *)
let finish_dom (parser : t) : ((Dom.owned, Dom.rw) Dom.t, Error.t) result =
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_push_finish parser) in
  Dom.Internal.wrap_owned_rw raw

(** Finalizes the accumulated stream into a pure {!Json_value.t} and resets the push buffer for reuse.
    @param parser Active push parser handle.
    @return [Ok value] or [Error Parse] / [Error Closed_handle] / [Error Memory]. *)
let finish_value (parser : t) : (Json_value.t, Error.t) result =
  let* dom = finish_dom parser in
  protect
    ~finally:(fun () -> Dom.close dom)
    (fun () -> Dom.to_json_value dom)
