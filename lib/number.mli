(** Lossless RFC 8259 JSON numeric representation rejecting [NaN] and [Infinity]. *)

(** Multi-representation JSON number preserving exact integers, 38-digit decimals, and raw lexemes. *)
type t =
  | Int of int  (** Exact platform signed integer. *)
  | Int64 of int64  (** Exact 64-bit signed integer. *)
  | Uint64 of Int128.Uint64.t  (** Exact 64-bit unsigned integer. *)
  | Int128 of Int128.t  (** Exact 128-bit signed integer. *)
  | Uint128 of Int128.Uint128.t  (** Exact 128-bit unsigned integer. *)
  | Float of float  (** Finite IEEE-754 double-precision float ([NaN]/[Infinity] rejected). *)
  | Decimal of Decimal.t  (** Exact 38-digit fixed-point decimal ([is_nan = false]). *)
  | Raw_lexeme of string  (** Validated arbitrary-precision RFC 8259 numeric lexeme. *)

(** Wraps an OCaml [int] as a JSON number.
    @param n Signed integer.
    @return [Int n]. *)
val of_int : int -> t

(** Wraps an [int64] as a JSON number.
    @param n Signed 64-bit integer.
    @return [Int64 n]. *)
val of_int64 : int64 -> t

(** Wraps an unsigned 64-bit integer as a JSON number.
    @param u Unsigned 64-bit integer.
    @return [Uint64 u]. *)
val of_uint64 : Int128.Uint64.t -> t

(** Wraps a signed 128-bit integer as a JSON number.
    @param v Signed 128-bit integer.
    @return [Int128 v]. *)
val of_int128 : Int128.t -> t

(** Wraps an unsigned 128-bit integer as a JSON number.
    @param u Unsigned 128-bit integer.
    @return [Uint128 u]. *)
val of_uint128 : Int128.Uint128.t -> t

(** Wraps a finite [float] as a JSON number, rejecting [NaN] and [Infinity].
    @param f IEEE-754 floating-point value.
    @return [Ok (Float f)] if finite, else [Error Numeric_overflow]. *)
val of_float : float -> (t, Error.t) result

(** Wraps a finite {!Decimal.t} as a JSON number, rejecting [Decimal.nan].
    @param d Fixed-point decimal value.
    @return [Ok (Decimal d)] when [not d.is_nan], else [Error Numeric_overflow]. *)
val of_decimal : Decimal.t -> (t, Error.t) result

(** Validates an RFC 8259 JSON number lexeme and wraps it in [Raw_lexeme].
    @param lexeme UTF-8 numeric token (no leading ['+'], no leading zeros like ["01"], finite).
    @return [Ok (Raw_lexeme lexeme)] if valid RFC 8259 number syntax, else [Error Parse]. *)
val of_lexeme : string -> (t, Error.t) result

(** Validates whether [lexeme] conforms strictly to the RFC 8259 JSON number grammar.
    @param lexeme Candidate numeric string.
    @return [true] when [lexeme] is a valid RFC 8259 JSON number token. *)
val is_valid_json_lexeme : string -> bool

(** Renders any {!t} variant as a valid RFC 8259 JSON numeric lexeme string.
    @param num JSON number value.
    @return [Ok lexeme] or [Error Numeric_overflow] if an unvalidated non-finite value was constructed directly. *)
val to_lexeme : t -> (string, Error.t) result

(** Converts {!t} losslessly to [int64] when integral and within signed 64-bit range.
    @param num JSON number value.
    @return [Ok i64] or [Error Numeric_overflow] / [Parse]. *)
val to_int64 : t -> (int64, Error.t) result

(** Converts {!t} losslessly to OCaml [int] when integral and within [Int] range.
    @param num JSON number value.
    @return [Ok n] or [Error Numeric_overflow] / [Parse]. *)
val to_int : t -> (int, Error.t) result

(** Converts {!t} losslessly to {!Int128.Uint64.t} when integral and in [0 .. 2^64-1].
    @param num JSON number value.
    @return [Ok u64] or [Error Numeric_overflow] / [Parse]. *)
val to_uint64 : t -> (Int128.Uint64.t, Error.t) result

(** Converts {!t} losslessly to {!Int128.t} when integral and in signed 128-bit range.
    @param num JSON number value.
    @return [Ok i128] or [Error Numeric_overflow] / [Parse]. *)
val to_int128 : t -> (Int128.t, Error.t) result

(** Converts {!t} losslessly to {!Int128.Uint128.t} when integral and in unsigned 128-bit range.
    @param num JSON number value.
    @return [Ok u128] or [Error Numeric_overflow] / [Parse]. *)
val to_uint128 : t -> (Int128.Uint128.t, Error.t) result

(** Converts {!t} to a finite IEEE-754 [float].
    @param num JSON number value.
    @return [Ok f] when finite, else [Error Numeric_overflow]. *)
val to_float : t -> (float, Error.t) result

(** Converts {!t} to an exact {!Decimal.t} (up to 38 digits).
    @param num JSON number value.
    @return [Ok dec] or [Error Numeric_overflow] / [Parse]. *)
val to_decimal : t -> (Decimal.t, Error.t) result

(** Tests canonical numeric lexeme / structural equality of two {!t} values.
    @param a First JSON number.
    @param b Second JSON number.
    @return [true] when [a] and [b] represent the same numeric value. *)
val equal : t -> t -> bool

(** Pretty-prints {!t} onto [fmt].
    @param fmt Destination formatter.
    @param num JSON number value.
    @return [()]. *)
val pp : Format.formatter -> t -> unit
