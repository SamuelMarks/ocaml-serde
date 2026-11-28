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

(** Validates [(pos, len)] against backing buffer capacity [cap].
    @param cap Total byte capacity of backing buffer.
    @param pos Requested 0-based offset.
    @param len Requested byte length.
    @return [true] when [0 <= pos], [0 <= len], and [pos + len <= cap]. *)
let check_bounds (cap : int) (pos : int) (len : int) : bool =
  pos >= 0 && len >= 0 && pos <= cap - len

(** Wraps an entire [string] as a {!t} slice.
    @param s Source string (may contain embedded NUL bytes).
    @return Full-length [String_slice]. *)
let of_string (s : string) : t =
  String_slice { buf = s; pos = 0; len = String.length s }

(** Wraps a bounds-checked sub-range of [s].
    @param pos 0-based start index.
    @param len Number of bytes.
    @param s Source string.
    @return [Ok slice] when in bounds, else [Error Out_of_bounds]. *)
let of_string_slice ~(pos : int) ~(len : int) (s : string) : (t, Error.t) result
    =
  if check_bounds (String.length s) pos len then
    Ok (String_slice { buf = s; pos; len })
  else Error (Error.make Error.Out_of_bounds "String slice out of bounds")

(** Wraps an entire [bytes] buffer as a {!t} slice.
    @param b Source bytes buffer.
    @return Full-length [Bytes_slice]. *)
let of_bytes (b : bytes) : t =
  Bytes_slice { buf = b; pos = 0; len = Bytes.length b }

(** Wraps a bounds-checked sub-range of [b].
    @param pos 0-based start index.
    @param len Number of bytes.
    @param b Source bytes buffer.
    @return [Ok slice] when in bounds, else [Error Out_of_bounds]. *)
let of_bytes_slice ~(pos : int) ~(len : int) (b : bytes) : (t, Error.t) result =
  if check_bounds (Bytes.length b) pos len then
    Ok (Bytes_slice { buf = b; pos; len })
  else Error (Error.make Error.Out_of_bounds "Bytes slice out of bounds")

(** Wraps an entire {!bigstring} buffer as a zero-copy {!t} slice.
    @param bs Source [Bigstring] buffer.
    @return Full-length [Bigstring_slice]. *)
let of_bigstring (bs : bigstring) : t =
  Bigstring_slice { buf = bs; pos = 0; len = Bigarray.Array1.dim bs }

(** Wraps a bounds-checked sub-range of {!bigstring} [bs].
    @param pos 0-based start index.
    @param len Number of bytes.
    @param bs Source [Bigstring] buffer.
    @return [Ok slice] when in bounds, else [Error Out_of_bounds]. *)
let of_bigstring_slice ~(pos : int) ~(len : int) (bs : bigstring) :
    (t, Error.t) result =
  if check_bounds (Bigarray.Array1.dim bs) pos len then
    Ok (Bigstring_slice { buf = bs; pos; len })
  else Error (Error.make Error.Out_of_bounds "Bigstring slice out of bounds")

(** Allocates a fresh {!bigstring} of [len] zero-initialized bytes.
    @param len Desired byte capacity ([>= 0]).
    @return [Ok bigstring] or [Error Invalid_argument] if [len < 0]. *)
let create_bigstring (len : int) : (bigstring, Error.t) result =
  if len < 0 then
    Error
      (Error.make Error.Invalid_argument
         "Bigstring length must be non-negative")
  else
    let bs =
      Bigarray.Array1.create Bigarray.int8_unsigned Bigarray.c_layout len
    in
    Bigarray.Array1.fill bs 0;
    Ok bs

(** Copies an OCaml [string] into a newly allocated {!bigstring}.
    @param s Source byte string.
    @return Populated {!bigstring}. *)
let bigstring_of_string (s : string) : bigstring =
  let len = String.length s in
  let bs =
    Bigarray.Array1.create Bigarray.int8_unsigned Bigarray.c_layout len
  in
  for i = 0 to len - 1 do
    Bigarray.Array1.set bs i (Char.code s.[i])
  done;
  bs

(** Copies [len] bytes starting at [pos] from {!bigstring} [bs] into an OCaml [string].
    @param pos Optional 0-based start offset (defaults to [0]).
    @param len Optional byte count (defaults to [Bigarray.Array1.dim bs - pos]).
    @param bs Source [Bigstring].
    @return [Ok str] when in bounds, else [Error Out_of_bounds]. *)
let bigstring_to_string ?(pos : int = 0) ?(len : int option) (bs : bigstring) :
    (string, Error.t) result =
  let dim = Bigarray.Array1.dim bs in
  let actual_len = match len with Some n -> n | None -> dim - pos in
  if not (check_bounds dim pos actual_len) then
    Error
      (Error.make Error.Out_of_bounds "bigstring_to_string slice out of bounds")
  else
    let out = Bytes.create actual_len in
    for i = 0 to actual_len - 1 do
      Bytes.set out i (Char.chr (Bigarray.Array1.get bs (pos + i)))
    done;
    Ok (String.of_bytes out)

(** Queries the byte length of payload slice [p].
    @param p Payload slice.
    @return Non-negative byte count. *)
let length (p : t) : int =
  match p with
  | String_slice { len; _ }
  | Bytes_slice { len; _ }
  | Bigstring_slice { len; _ } ->
      len

(** Materializes payload slice [p] into a freshly copied [bytes] buffer of exact length.
    @param p Payload slice.
    @return Fresh [bytes] containing the slice bytes. *)
let to_bytes (p : t) : bytes =
  match p with
  | String_slice { buf; pos; len } ->
      let out = Bytes.create len in
      Bytes.blit_string buf pos out 0 len;
      out
  | Bytes_slice { buf; pos; len } -> Bytes.sub buf pos len
  | Bigstring_slice { buf; pos; len } ->
      let out = Bytes.create len in
      for i = 0 to len - 1 do
        Bytes.set out i (Char.chr (Bigarray.Array1.get buf (pos + i)))
      done;
      out

(** Materializes payload slice [p] into an immutable [string].
    @param p Payload slice.
    @return Exact [string] copy (or original string when full [String_slice]). *)
let to_string (p : t) : string =
  match p with
  | String_slice { buf; pos; len } ->
      if Int.equal pos 0 && Int.equal len (String.length buf) then buf
      else String.sub buf pos len
  | Bytes_slice _ | Bigstring_slice _ -> String.of_bytes (to_bytes p)
