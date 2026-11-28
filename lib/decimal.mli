(** Exact 38-digit fixed-point decimal matching C [c_orm_decimal_t] / [ocaml_serde_decimal_pod_t]. *)

(** Fixed-point base-10 decimal with four base-[1_000_000_000] unsigned limbs and [0..38] scale. *)
type t = {
  limbs : int64 array;  (** Four little-endian base-[1_000_000_000] limbs ([0L .. 999_999_999L]). *)
  scale : int;  (** Number of fractional digits after the decimal point ([0 .. 38]). *)
  negative : bool;  (** [true] if strictly negative (canonicalized to [false] when zero). *)
  is_nan : bool;  (** [true] for SQL [DECFLOAT] [NaN] sentinel values. *)
}

(** Canonical zero decimal ([0]). *)
val zero : t

(** Canonical unit decimal ([1]). *)
val one : t

(** SQL [DECFLOAT] [NaN] sentinel value. *)
val nan : t

(** Checks whether all four limbs of [d] are zero (and not [is_nan]).
    @param d Decimal value.
    @return [true] if [d] represents exact numeric zero. *)
val is_zero : t -> bool

(** Converts a signed OCaml [int] to an exact scale-0 {!t}.
    @param n Signed integer.
    @return Exact {!t}. *)
val of_int : int -> t

(** Converts a signed [int64] to an exact scale-0 {!t}.
    @param n Signed 64-bit integer.
    @return Exact {!t}. *)
val of_int64 : int64 -> t

(** Converts an integral ([scale = 0] or zero-fractional) {!t} to [int64].
    @param d Decimal value.
    @return [Ok i64] if integral and within [Int64] bounds, else [Error Numeric_overflow]. *)
val to_int64 : t -> (int64, Error.t) result

(** Converts a finite [float] into {!t} via shortest decimal formatting.
    @param f Finite IEEE-754 float.
    @return [Ok dec] when finite, else [Error Numeric_overflow] for [NaN]/[Infinity]. *)
val of_float : float -> (t, Error.t) result

(** Approximates {!t} as an IEEE-754 [float] ([Float.nan] when [d.is_nan = true]).
    @param d Decimal value.
    @return Closest IEEE-754 [float]. *)
val to_float : t -> float

(** Converts a raw FFI [ocaml_serde_decimal_pod] into a validated {!t}.
    @param pod Raw FFI POD struct.
    @return [Ok dec] when limbs/scale are valid, else [Error Invalid_argument]. *)
val of_pod : Raw_ffi.ocaml_serde_decimal_pod -> (t, Error.t) result

(** Converts {!t} into a raw FFI [ocaml_serde_decimal_pod] struct.
    @param d Validated {!t}.
    @return FFI POD struct with 4 limbs. *)
val to_pod : t -> Raw_ffi.ocaml_serde_decimal_pod

(** Parses an exact base-10 decimal string (up to 36-38 significant digits, scale [0..38]).
    @param allow_nan Whether ["NaN"] / ["nan"] is accepted as {!nan} (defaults to [false]).
    @param s Input decimal string (supports optional sign, ['.'], and ['e']/['E'] exponent).
    @return [Ok dec] or [Error Parse] / [Numeric_overflow]. *)
val of_string : ?allow_nan:bool -> string -> (t, Error.t) result

(** Formats {!t} as an exact canonical decimal string without scientific notation.
    @param d Decimal value to format.
    @return Exact base-10 decimal string (or ["NaN"] if [d.is_nan]). *)
val to_string : t -> string

(** Tests exact representation equality (after normalizing zero sign) of two decimals.
    @param a First decimal.
    @param b Second decimal.
    @return [true] when limbs, scale, sign, and [is_nan] match. *)
val equal : t -> t -> bool

(** Numeric total ordering over {!t} (aligning scales and ordering [NaN] last).
    @param a First decimal.
    @param b Second decimal.
    @return Negative if [a < b], [0] if numerically equal, positive if [a > b]. *)
val compare : t -> t -> int

(** Pretty-prints {!t} onto [fmt].
    @param fmt Destination formatter.
    @param d Decimal value.
    @return [()]. *)
val pp : Format.formatter -> t -> unit
