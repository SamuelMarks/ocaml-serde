(** Exact 64-bit unsigned and 128-bit signed/unsigned fixed-width integers. *)

(** Strongly-typed 64-bit unsigned integer ([0 .. 18446744073709551615]). *)
module Uint64 : sig
  (** Boxed two's-complement bit representation distinct from signed [int64]. *)
  type t = {
    bits : int64;  (** Raw 64-bit unsigned payload stored in [int64] bits. *)
  }

  (** Unsigned zero ([0]). *)
  val zero : t

  (** Maximum 64-bit unsigned integer ([2^64 - 1]). *)
  val max_int : t

  (** Wraps raw 64-bit unsigned bits directly without range restriction.
      @param bits Raw 64-bit pattern.
      @return Unsigned {!t}. *)
  val of_bits : int64 -> t

  (** Extracts the raw 64-bit bit pattern for FFI marshaling.
      @param u Unsigned 64-bit value.
      @return Raw [int64] bit pattern. *)
  val to_bits : t -> int64

  (** Converts a non-negative OCaml [int] to {!t}.
      @param n Signed OCaml integer.
      @return [Ok u] when [n >= 0], else [Error Numeric_overflow]. *)
  val of_int : int -> (t, Error.t) result

  (** Converts {!t} to a non-negative OCaml [int] if it fits in [Int.max_int].
      @param u Unsigned 64-bit value.
      @return [Ok n] if representable, else [Error Numeric_overflow]. *)
  val to_int : t -> (int, Error.t) result

  (** Converts a non-negative signed [int64] to {!t}.
      @param n Signed 64-bit integer.
      @return [Ok u] when [n >= 0L], else [Error Numeric_overflow]. *)
  val of_int64 : int64 -> (t, Error.t) result

  (** Converts {!t} to signed [int64] if bit 63 is clear ([<= Int64.max_int]).
      @param u Unsigned 64-bit value.
      @return [Ok n] when [u <= 9223372036854775807], else [Error Numeric_overflow]. *)
  val to_int64 : t -> (int64, Error.t) result

  (** Parses a base-10 unsigned 64-bit integer string.
      @param s Base-10 decimal digits (optional leading ['+']).
      @return [Ok u] on valid in-range input, or [Error Parse] / [Numeric_overflow]. *)
  val of_string : string -> (t, Error.t) result

  (** Formats {!t} as an exact base-10 decimal string.
      @param u Unsigned 64-bit value.
      @return Base-10 string representation. *)
  val to_string : t -> string

  (** Tests equality of two {!t} values.
      @param a First unsigned 64-bit value.
      @param b Second unsigned 64-bit value.
      @return [true] when [a] and [b] are equal. *)
  val equal : t -> t -> bool

  (** Unsigned total order over {!t}.
      @param a First unsigned 64-bit value.
      @param b Second unsigned 64-bit value.
      @return Negative if [a < b], [0] if equal, positive if [a > b]. *)
  val compare : t -> t -> int

  (** Pretty-prints {!t} in base 10.
      @param fmt Destination formatter.
      @param u Value to format.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** Strongly-typed 128-bit unsigned integer ([0 .. 2^128 - 1]). *)
module Uint128 : sig
  (** Little-endian pair of unsigned 64-bit limbs. *)
  type t = {
    low : int64;  (** Lower unsigned 64 bits. *)
    high : int64;  (** Upper unsigned 64 bits. *)
  }

  (** Unsigned 128-bit zero ([0]). *)
  val zero : t

  (** Maximum unsigned 128-bit integer ([2^128 - 1]). *)
  val max_int : t

  (** Widens an unsigned 64-bit integer to 128 bits.
      @param u Source 64-bit unsigned value.
      @return Equivalent 128-bit unsigned value. *)
  val of_uint64 : Uint64.t -> t

  (** Narrows {!t} to {!Uint64.t} when [high = 0L].
      @param u Source 128-bit unsigned value.
      @return [Ok u64] when [high = 0L], else [Error Numeric_overflow]. *)
  val to_uint64 : t -> (Uint64.t, Error.t) result

  (** Converts a raw FFI POD struct into {!t}.
      @param pod Generated [Raw_ffi.ocaml_serde_u128_pod] record.
      @return Equivalent {!t}. *)
  val of_pod : Raw_ffi.ocaml_serde_u128_pod -> t

  (** Converts {!t} into a raw FFI POD struct.
      @param u 128-bit unsigned value.
      @return Generated [Raw_ffi.ocaml_serde_u128_pod] record. *)
  val to_pod : t -> Raw_ffi.ocaml_serde_u128_pod

  (** Parses a base-10 unsigned 128-bit integer string.
      @param s Base-10 decimal digits (optional leading ['+']).
      @return [Ok u] or [Error Parse] / [Numeric_overflow]. *)
  val of_string : string -> (t, Error.t) result

  (** Formats {!t} as an exact base-10 decimal string.
      @param u 128-bit unsigned value.
      @return Base-10 string representation. *)
  val to_string : t -> string

  (** Tests equality of two {!t} values.
      @param a First value.
      @param b Second value.
      @return [true] when both limbs match. *)
  val equal : t -> t -> bool

  (** Unsigned total order over {!t}.
      @param a First value.
      @param b Second value.
      @return Negative if [a < b], [0] if equal, positive if [a > b]. *)
  val compare : t -> t -> int

  (** Pretty-prints {!t} in base 10.
      @param fmt Destination formatter.
      @param u Value to format.
      @return [()]. *)
  val pp : Format.formatter -> t -> unit
end

(** Two's-complement signed 128-bit integer ([-2^127 .. 2^127 - 1]). *)
type t = {
  low : int64;  (** Lower unsigned 64 bits. *)
  high : int64;  (** Upper two's-complement signed 64 bits. *)
}

(** Signed 128-bit zero ([0]). *)
val zero : t

(** Minimum signed 128-bit integer ([-2^127]). *)
val min_int : t

(** Maximum signed 128-bit integer ([2^127 - 1]). *)
val max_int : t

(** Widens a signed OCaml [int] to 128 bits with sign extension.
    @param n Signed OCaml integer.
    @return Equivalent 128-bit signed integer. *)
val of_int : int -> t

(** Widens a signed [int64] to 128 bits with sign extension.
    @param n Signed 64-bit integer.
    @return Equivalent 128-bit signed integer. *)
val of_int64 : int64 -> t

(** Narrows {!t} to signed [int64] if in [Int64.min_int .. Int64.max_int].
    @param v Signed 128-bit value.
    @return [Ok i64] if representable, else [Error Numeric_overflow]. *)
val to_int64 : t -> (int64, Error.t) result

(** Converts a raw FFI signed 128-bit POD struct into {!t}.
    @param pod Generated [Raw_ffi.ocaml_serde_i128_pod] record.
    @return Equivalent {!t}. *)
val of_pod : Raw_ffi.ocaml_serde_i128_pod -> t

(** Converts {!t} into a raw FFI signed 128-bit POD struct.
    @param v Signed 128-bit value.
    @return Generated [Raw_ffi.ocaml_serde_i128_pod] record. *)
val to_pod : t -> Raw_ffi.ocaml_serde_i128_pod

(** Parses a base-10 signed 128-bit integer string.
    @param s Base-10 integer string with optional leading ['+'] or ['-'].
    @return [Ok v] or [Error Parse] / [Numeric_overflow]. *)
val of_string : string -> (t, Error.t) result

(** Formats {!t} as an exact base-10 signed decimal string.
    @param v Signed 128-bit value.
    @return Base-10 string representation. *)
val to_string : t -> string

(** Tests equality of two signed 128-bit integers.
    @param a First value.
    @param b Second value.
    @return [true] when both limbs match. *)
val equal : t -> t -> bool

(** Signed two's-complement total order over {!t}.
    @param a First value.
    @param b Second value.
    @return Negative if [a < b], [0] if equal, positive if [a > b]. *)
val compare : t -> t -> int

(** Pretty-prints {!t} in base 10.
    @param fmt Destination formatter.
    @param v Value to format.
    @return [()]. *)
val pp : Format.formatter -> t -> unit
