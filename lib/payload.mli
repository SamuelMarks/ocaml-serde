(** Binary-safe byte slice payloads across [string], [bytes], and zero-copy [Bigstring]. *)

(** Unsigned 8-bit C-layout 1D [Bigarray] buffer supporting unlocked C FFI access. *)
type bigstring =
  (int, Bigarray.int8_unsigned_elt, Bigarray.c_layout) Bigarray.Array1.t

(** Validated in-bounds byte slice view over [string], [bytes], or {!bigstring}. *)
type t =
  | String_slice of {
      buf : string;  (** Immutable OCaml string backing buffer. *)
      pos : int;  (** Validated 0-based start offset ([0 <= pos <= length buf]). *)
      len : int;  (** Validated slice byte length ([0 <= len <= length buf - pos]). *)
    }  (** Immutable string byte slice. *)
  | Bytes_slice of {
      buf : bytes;  (** Mutable OCaml bytes backing buffer. *)
      pos : int;  (** Validated 0-based start offset. *)
      len : int;  (** Validated slice byte length. *)
    }  (** Mutable bytes byte slice. *)
  | Bigstring_slice of {
      buf : bigstring;  (** C-heap [Bigarray.Array1] backing buffer. *)
      pos : int;  (** Validated 0-based start offset. *)
      len : int;  (** Validated slice byte length. *)
    }  (** Zero-copy Bigstring byte slice. *)

(** Wraps an entire [string] as a {!t} slice.
    @param s Source string (may contain embedded NUL bytes).
    @return Full-length [String_slice]. *)
val of_string : string -> t

(** Wraps a bounds-checked sub-range of [s].
    @param pos 0-based start index.
    @param len Number of bytes.
    @param s Source string.
    @return [Ok slice] when in bounds, else [Error Out_of_bounds]. *)
val of_string_slice : pos:int -> len:int -> string -> (t, Error.t) result

(** Wraps an entire [bytes] buffer as a {!t} slice.
    @param b Source bytes buffer.
    @return Full-length [Bytes_slice]. *)
val of_bytes : bytes -> t

(** Wraps a bounds-checked sub-range of [b].
    @param pos 0-based start index.
    @param len Number of bytes.
    @param b Source bytes buffer.
    @return [Ok slice] when in bounds, else [Error Out_of_bounds]. *)
val of_bytes_slice : pos:int -> len:int -> bytes -> (t, Error.t) result

(** Wraps an entire {!bigstring} buffer as a zero-copy {!t} slice.
    @param bs Source [Bigstring] buffer.
    @return Full-length [Bigstring_slice]. *)
val of_bigstring : bigstring -> t

(** Wraps a bounds-checked sub-range of {!bigstring} [bs].
    @param pos 0-based start index.
    @param len Number of bytes.
    @param bs Source [Bigstring] buffer.
    @return [Ok slice] when in bounds, else [Error Out_of_bounds]. *)
val of_bigstring_slice : pos:int -> len:int -> bigstring -> (t, Error.t) result

(** Allocates a fresh {!bigstring} of [len] zero-initialized bytes.
    @param len Desired byte capacity ([>= 0]).
    @return [Ok bigstring] or [Error Invalid_argument] if [len < 0]. *)
val create_bigstring : int -> (bigstring, Error.t) result

(** Copies an OCaml [string] into a newly allocated {!bigstring}.
    @param s Source byte string.
    @return Populated {!bigstring}. *)
val bigstring_of_string : string -> bigstring

(** Copies [len] bytes starting at [pos] from {!bigstring} [bs] into an OCaml [string].
    @param pos Optional 0-based start offset (defaults to [0]).
    @param len Optional byte count (defaults to [Bigarray.Array1.dim bs - pos]).
    @param bs Source [Bigstring].
    @return [Ok str] when in bounds, else [Error Out_of_bounds]. *)
val bigstring_to_string : ?pos:int -> ?len:int -> bigstring -> (string, Error.t) result

(** Queries the byte length of payload slice [p].
    @param p Payload slice.
    @return Non-negative byte count. *)
val length : t -> int

(** Materializes payload slice [p] into a freshly copied [bytes] buffer of exact length.
    @param p Payload slice.
    @return Fresh [bytes] containing the slice bytes. *)
val to_bytes : t -> bytes

(** Materializes payload slice [p] into an immutable [string].
    @param p Payload slice.
    @return Exact [string] copy (or original string when full [String_slice]). *)
val to_string : t -> string
