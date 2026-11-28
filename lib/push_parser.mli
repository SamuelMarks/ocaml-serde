(** Incremental non-blocking JSON push parser backed by `cdd_json_push_parser`. *)

(** Opaque handle to an incremental C89 push parser state machine. *)
type t

(** Snapshot of buffered byte count and open container nesting depth. *)
type status = {
  buffered_bytes : int;  (** Total bytes buffered in current unfinished document. *)
  depth : int;  (** Current open object or array container nesting depth. *)
}

(** Allocates and initializes a new incremental {!t} push parser.
    @param () Unit argument.
    @return [Ok parser] or [Error Memory]. *)
val create : unit -> (t, Error.t) result

(** Releases [parser] and frees its internal C accumulation buffer (idempotent).
    @param parser Push parser handle.
    @return [Ok ()] or [Error e]. *)
val close : t -> (unit, Error.t) result

(** Checks whether [parser] still wraps a live non-closed C handle.
    @param parser Push parser handle.
    @return [true] when live, [false] after {!close}. *)
val is_valid : t -> bool

(** Feeds a [bytes] slice into [parser].
    @param pos Optional 0-based start offset (defaults to [0]).
    @param len Optional slice byte count (defaults to remaining length).
    @param parser Active push parser handle.
    @param chunk Source bytes buffer.
    @return [Ok ()] or [Error Out_of_bounds] / [Error Closed_handle] / [Error Memory]. *)
val feed_bytes :
  ?pos:int -> ?len:int -> t -> bytes -> (unit, Error.t) result

(** Feeds an UTF-8 [string] chunk into [parser].
    @param parser Active push parser handle.
    @param chunk Source string chunk.
    @return [Ok ()] or [Error Closed_handle] / [Error Memory]. *)
val feed_string : t -> string -> (unit, Error.t) result

(** Feeds a validated {!Payload.t} slice into [parser].
    @param parser Active push parser handle.
    @param payload Source payload slice.
    @return [Ok ()] or [Error Closed_handle] / [Error Memory]. *)
val feed_payload : t -> Payload.t -> (unit, Error.t) result

(** Queries the current buffered byte length and container depth of [parser].
    @param parser Active push parser handle.
    @return [Ok status] or [Error Closed_handle]. *)
val status : t -> (status, Error.t) result

(** Finalizes the accumulated stream into an owned mutable {!Dom.t} and resets the push buffer for reuse.
    @param parser Active push parser handle.
    @return [Ok dom] or [Error Parse] / [Error Closed_handle] / [Error Memory]. *)
val finish_dom : t -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Finalizes the accumulated stream into a pure {!Json_value.t} and resets the push buffer for reuse.
    @param parser Active push parser handle.
    @return [Ok value] or [Error Parse] / [Error Closed_handle] / [Error Memory]. *)
val finish_value : t -> (Json_value.t, Error.t) result
