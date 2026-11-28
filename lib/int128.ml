(** Exact 64-bit unsigned and 128-bit signed/unsigned fixed-width integers. *)

(** Checks whether character [c] is an ASCII decimal digit ['0'..'9'].
    @param c Character to inspect.
    @return [true] for ['0'..'9']. *)
let is_digit (c : char) : bool = c >= '0' && c <= '9'

(** Unsigned comparison of two [int64] bit patterns.
    @param a First unsigned 64-bit pattern.
    @param b Second unsigned 64-bit pattern.
    @return Negative if [a < b], [0] if equal, positive if [a > b]. *)
let u64_compare (a : int64) (b : int64) : int = Int64.unsigned_compare a b

(** Multiplies an unsigned 64-bit integer by 10 and adds digit [d] ([0..9]), detecting overflow.
    @param acc Current unsigned 64-bit value.
    @param d Decimal digit [0..9].
    @return [Some (acc * 10 + d)] if [< 2^64], else [None]. *)
let u64_mul10_add (acc : int64) (d : int) : int64 option =
  let max_div10 = Int64.unsigned_div (-1L) 10L in
  let cmp = u64_compare acc max_div10 in
  if cmp > 0 then None
  else if Int.equal cmp 0 && d > 5 then None
  else
    let prod = Int64.mul acc 10L in
    Some (Int64.add prod (Int64.of_int d))

(** Formats an unsigned 64-bit bit pattern in base 10.
    @param bits Unsigned 64-bit pattern.
    @return Base-10 decimal string. *)
let u64_to_dec_string (bits : int64) : string =
  if Int64.equal bits 0L then "0"
  else if Int64.compare bits 0L >= 0 then Int64.to_string bits
  else
    let q = Int64.unsigned_div bits 10L in
    let r = Int64.unsigned_rem bits 10L in
    Int64.to_string q ^ Int64.to_string r

(** Strongly-typed 64-bit unsigned integer ([0 .. 18446744073709551615]). *)
module Uint64 = struct
  (** Boxed two's-complement bit representation distinct from signed [int64]. *)
  type t = {
    bits : int64;  (** Raw 64-bit unsigned payload stored in [int64] bits. *)
  }

  (** Unsigned zero ([0]). *)
  let zero : t = { bits = 0L }

  (** Maximum 64-bit unsigned integer ([2^64 - 1]). *)
  let max_int : t = { bits = -1L }

  (** Wraps raw 64-bit unsigned bits directly without range restriction.
      @param bits Raw 64-bit pattern.
      @return Unsigned {!t}. *)
  let of_bits (bits : int64) : t = { bits }

  (** Extracts the raw 64-bit bit pattern for FFI marshaling.
      @param u Unsigned 64-bit value.
      @return Raw [int64] bit pattern. *)
  let to_bits (u : t) : int64 = u.bits

  (** Converts a non-negative OCaml [int] to {!t}.
      @param n Signed OCaml integer.
      @return [Ok u] when [n >= 0], else [Error Numeric_overflow]. *)
  let of_int (n : int) : (t, Error.t) result =
    if Int.compare n 0 < 0 then
      Error
        (Error.make Error.Numeric_overflow
           "Negative int cannot convert to Uint64")
    else Ok { bits = Int64.of_int n }

  (** Converts {!t} to a non-negative OCaml [int] if it fits in [Int.max_int].
      @param u Unsigned 64-bit value.
      @return [Ok n] if representable, else [Error Numeric_overflow]. *)
  let to_int (u : t) : (int, Error.t) result =
    let max_i = Int64.of_int Int.max_int in
    if u64_compare u.bits max_i > 0 then
      Error
        (Error.make Error.Numeric_overflow "Uint64 exceeds OCaml Int.max_int")
    else Ok (Int64.to_int u.bits)

  (** Converts a non-negative signed [int64] to {!t}.
      @param n Signed 64-bit integer.
      @return [Ok u] when [n >= 0L], else [Error Numeric_overflow]. *)
  let of_int64 (n : int64) : (t, Error.t) result =
    if Int64.compare n 0L < 0 then
      Error
        (Error.make Error.Numeric_overflow
           "Negative int64 cannot convert to Uint64")
    else Ok { bits = n }

  (** Converts {!t} to signed [int64] if bit 63 is clear ([<= Int64.max_int]).
      @param u Unsigned 64-bit value.
      @return [Ok n] when [u <= 9223372036854775807], else [Error Numeric_overflow]. *)
  let to_int64 (u : t) : (int64, Error.t) result =
    if Int64.compare u.bits 0L < 0 then
      Error (Error.make Error.Numeric_overflow "Uint64 exceeds Int64.max_int")
    else Ok u.bits

  (** Parses a base-10 unsigned 64-bit integer string.
      @param s Base-10 decimal digits (optional leading ['+']).
      @return [Ok u] on valid in-range input, or [Error Parse] / [Numeric_overflow]. *)
  let of_string (s : string) : (t, Error.t) result =
    let len = String.length s in
    if Int.equal len 0 then
      Error (Error.make Error.Parse "Empty Uint64 string")
    else if Char.equal s.[0] '-' then
      Error (Error.make Error.Numeric_overflow "Negative string for Uint64")
    else
      let start = if Char.equal s.[0] '+' then 1 else 0 in
      if start >= len then
        Error (Error.make Error.Parse "Invalid Uint64 sign-only string")
      else
        let rec loop idx acc =
          if idx >= len then Ok { bits = acc }
          else
            let c = s.[idx] in
            if not (is_digit c) then
              Error (Error.make Error.Parse ("Invalid digit in Uint64: " ^ s))
            else
              match u64_mul10_add acc (Char.code c - Char.code '0') with
              | Some next -> loop (idx + 1) next
              | None ->
                  Error
                    (Error.make Error.Numeric_overflow
                       ("Uint64 overflow: " ^ s))
        in
        loop start 0L

  (** Formats {!t} as an exact base-10 decimal string.
      @param u Unsigned 64-bit value.
      @return Base-10 string representation. *)
  let to_string (u : t) : string = u64_to_dec_string u.bits

  (** Tests equality of two {!t} values.
      @param a First unsigned 64-bit value.
      @param b Second unsigned 64-bit value.
      @return [true] when [a] and [b] are equal. *)
  let equal (a : t) (b : t) : bool = Int64.equal a.bits b.bits

  (** Unsigned total order over {!t}.
      @param a First unsigned 64-bit value.
      @param b Second unsigned 64-bit value.
      @return Negative if [a < b], [0] if equal, positive if [a > b]. *)
  let compare a b = u64_compare a.bits b.bits

  (** Pretty-prints {!t} in base 10.
      @param fmt Destination formatter.
      @param u Value to format.
      @return [()]. *)
  let pp (fmt : Format.formatter) (u : t) : unit =
    Format.pp_print_string fmt (to_string u)
end

(** Multiplies unsigned 128-bit [(low, high)] by [10] and adds digit [d] ([0..9]), detecting 128-bit overflow.
    @param low Lower 64 bits.
    @param high Upper 64 bits.
    @param d Decimal digit [0..9].
    @return [Some (new_low, new_high)] or [None] on overflow. *)
let u128_mul10_add (low : int64) (high : int64) (d : int) :
    (int64 * int64) option =
  let mask32 = 0xFFFF_FFFFL in
  let w0 = Int64.logand low mask32 in
  let w1 = Int64.shift_right_logical low 32 in
  let w2 = Int64.logand high mask32 in
  let w3 = Int64.shift_right_logical high 32 in
  let p0 = Int64.add (Int64.mul w0 10L) (Int64.of_int d) in
  let c0 = Int64.shift_right_logical p0 32 in
  let p1 = Int64.add (Int64.mul w1 10L) c0 in
  let c1 = Int64.shift_right_logical p1 32 in
  let p2 = Int64.add (Int64.mul w2 10L) c1 in
  let c2 = Int64.shift_right_logical p2 32 in
  let p3 = Int64.add (Int64.mul w3 10L) c2 in
  let c3 = Int64.shift_right_logical p3 32 in
  if not (Int64.equal c3 0L) then None
  else
    let n_low =
      Int64.logor (Int64.logand p0 mask32)
        (Int64.shift_left (Int64.logand p1 mask32) 32)
    in
    let n_high =
      Int64.logor (Int64.logand p2 mask32)
        (Int64.shift_left (Int64.logand p3 mask32) 32)
    in
    Some (n_low, n_high)

(** Divides unsigned 128-bit [(low, high)] by [10], returning [(q_low, q_high, rem)].
    @param low Lower 64 bits.
    @param high Upper 64 bits.
    @return Quotient limbs and remainder digit [0..9]. *)
let u128_divmod10 (low : int64) (high : int64) : int64 * int64 * int =
  let mask32 = 0xFFFF_FFFFL in
  let w3 = Int64.shift_right_logical high 32 in
  let w2 = Int64.logand high mask32 in
  let w1 = Int64.shift_right_logical low 32 in
  let w0 = Int64.logand low mask32 in
  let q3 = Int64.div w3 10L in
  let r3 = Int64.rem w3 10L in
  let v2 = Int64.logor (Int64.shift_left r3 32) w2 in
  let q2 = Int64.div v2 10L in
  let r2 = Int64.rem v2 10L in
  let v1 = Int64.logor (Int64.shift_left r2 32) w1 in
  let q1 = Int64.div v1 10L in
  let r1 = Int64.rem v1 10L in
  let v0 = Int64.logor (Int64.shift_left r1 32) w0 in
  let q0 = Int64.div v0 10L in
  let r0 = Int64.to_int (Int64.rem v0 10L) in
  let q_low = Int64.logor q0 (Int64.shift_left q1 32) in
  let q_high = Int64.logor q2 (Int64.shift_left q3 32) in
  (q_low, q_high, r0)

(** Formats an unsigned 128-bit [(low, high)] value in base 10.
    @param low Lower 64 bits.
    @param high Upper 64 bits.
    @return Base-10 decimal string. *)
let u128_to_dec_string (low : int64) (high : int64) : string =
  if Int64.equal high 0L then u64_to_dec_string low
  else
    let rec digits lo hi acc =
      if Int64.equal lo 0L && Int64.equal hi 0L then acc
      else
        let q_lo, q_hi, rem = u128_divmod10 lo hi in
        digits q_lo q_hi (Char.chr (Char.code '0' + rem) :: acc)
    in
    let chars = digits low high [] in
    let buf = Bytes.create (List.length chars) in
    List.iteri (fun i ch -> Bytes.set buf i ch) chars;
    String.of_bytes buf

(** Negates a two's-complement 128-bit [(low, high)] pair (~x + 1).
    @param low Lower 64 bits.
    @param high Upper 64 bits.
    @return Two's-complement negation [(neg_low, neg_high)]. *)
let negate_128 (low : int64) (high : int64) : int64 * int64 =
  let inv_lo = Int64.lognot low in
  let inv_hi = Int64.lognot high in
  let n_lo = Int64.add inv_lo 1L in
  let carry = if Int64.equal n_lo 0L then 1L else 0L in
  (n_lo, Int64.add inv_hi carry)

(** Strongly-typed 128-bit unsigned integer ([0 .. 2^128 - 1]). *)
module Uint128 = struct
  (** Little-endian pair of unsigned 64-bit limbs. *)
  type t = {
    low : int64;  (** Lower unsigned 64 bits. *)
    high : int64;  (** Upper unsigned 64 bits. *)
  }

  (** Unsigned 128-bit zero ([0]). *)
  let zero : t = { low = 0L; high = 0L }

  (** Maximum unsigned 128-bit integer ([2^128 - 1]). *)
  let max_int : t = { low = -1L; high = -1L }

  (** Widens an unsigned 64-bit integer to 128 bits.
      @param u Source 64-bit unsigned value.
      @return Equivalent 128-bit unsigned value. *)
  let of_uint64 (u : Uint64.t) : t = { low = u.Uint64.bits; high = 0L }

  (** Narrows {!t} to {!Uint64.t} when [high = 0L].
      @param u Source 128-bit unsigned value.
      @return [Ok u64] when [high = 0L], else [Error Numeric_overflow]. *)
  let to_uint64 (u : t) : (Uint64.t, Error.t) result =
    if Int64.equal u.high 0L then Ok (Uint64.of_bits u.low)
    else
      Error
        (Error.make Error.Numeric_overflow "Uint128 exceeds Uint64.max_int")

  (** Converts a raw FFI POD struct into {!t}.
      @param pod Generated [Raw_ffi.ocaml_serde_u128_pod] record.
      @return Equivalent {!t}. *)
  let of_pod (pod : Raw_ffi.ocaml_serde_u128_pod) : t =
    { low = pod.Raw_ffi.u128_low; high = pod.Raw_ffi.u128_high }

  (** Converts {!t} into a raw FFI POD struct.
      @param u 128-bit unsigned value.
      @return Generated [Raw_ffi.ocaml_serde_u128_pod] record. *)
  let to_pod (u : t) : Raw_ffi.ocaml_serde_u128_pod =
    { Raw_ffi.u128_low = u.low; Raw_ffi.u128_high = u.high }

  (** Parses a base-10 unsigned 128-bit integer string.
      @param s Base-10 decimal digits (optional leading ['+']).
      @return [Ok u] or [Error Parse] / [Numeric_overflow]. *)
  let of_string (s : string) : (t, Error.t) result =
    let len = String.length s in
    if Int.equal len 0 then
      Error (Error.make Error.Parse "Empty Uint128 string")
    else if Char.equal s.[0] '-' then
      Error (Error.make Error.Numeric_overflow "Negative string for Uint128")
    else
      let start = if Char.equal s.[0] '+' then 1 else 0 in
      if start >= len then
        Error (Error.make Error.Parse "Sign-only Uint128 string")
      else
        let rec loop idx lo hi =
          if idx >= len then Ok { low = lo; high = hi }
          else
            let c = s.[idx] in
            if not (is_digit c) then
              Error (Error.make Error.Parse ("Invalid digit in Uint128: " ^ s))
            else
              match u128_mul10_add lo hi (Char.code c - Char.code '0') with
              | Some (n_lo, n_hi) -> loop (idx + 1) n_lo n_hi
              | None ->
                  Error
                    (Error.make Error.Numeric_overflow
                       ("Uint128 overflow: " ^ s))
        in
        loop start 0L 0L

  (** Formats {!t} as an exact base-10 decimal string.
      @param u 128-bit unsigned value.
      @return Base-10 string representation. *)
  let to_string (u : t) : string = u128_to_dec_string u.low u.high

  (** Tests equality of two {!t} values.
      @param a First value.
      @param b Second value.
      @return [true] when both limbs match. *)
  let equal (a : t) (b : t) : bool =
    Int64.equal a.low b.low && Int64.equal a.high b.high

  (** Unsigned total order over {!t}.
      @param a First value.
      @param b Second value.
      @return Negative if [a < b], [0] if equal, positive if [a > b]. *)
  let compare a b =
    let ch = u64_compare a.high b.high in
    if not (Int.equal ch 0) then ch else u64_compare a.low b.low

  (** Pretty-prints {!t} in base 10.
      @param fmt Destination formatter.
      @param u Value to format.
      @return [()]. *)
  let pp (fmt : Format.formatter) (u : t) : unit =
    Format.pp_print_string fmt (to_string u)
end

(** Two's-complement signed 128-bit integer ([-2^127 .. 2^127 - 1]). *)
type t = {
  low : int64;  (** Lower unsigned 64 bits. *)
  high : int64;  (** Upper two's-complement signed 64 bits. *)
}

(** Signed 128-bit zero ([0]). *)
let zero : t = { low = 0L; high = 0L }

(** Minimum signed 128-bit integer ([-2^127]). *)
let min_int : t = { low = 0L; high = Int64.min_int }

(** Maximum signed 128-bit integer ([2^127 - 1]). *)
let max_int : t = { low = -1L; high = Int64.max_int }

(** Widens a signed [int64] to 128 bits with sign extension.
    @param n Signed 64-bit integer.
    @return Equivalent 128-bit signed integer. *)
let of_int64 (n : int64) : t =
  { low = n; high = (if Int64.compare n 0L < 0 then -1L else 0L) }

(** Widens a signed OCaml [int] to 128 bits with sign extension.
    @param n Signed OCaml integer.
    @return Equivalent 128-bit signed integer. *)
let of_int (n : int) : t = of_int64 (Int64.of_int n)

(** Narrows {!t} to signed [int64] if in [Int64.min_int .. Int64.max_int].
    @param v Signed 128-bit value.
    @return [Ok i64] if representable, else [Error Numeric_overflow]. *)
let to_int64 (v : t) : (int64, Error.t) result =
  if Int64.equal v.high 0L && Int64.compare v.low 0L >= 0 then Ok v.low
  else if Int64.equal v.high (-1L) && Int64.compare v.low 0L < 0 then Ok v.low
  else
    Error
      (Error.make Error.Numeric_overflow "Int128 out of signed int64 range")

(** Converts a raw FFI signed 128-bit POD struct into {!t}.
    @param pod Generated [Raw_ffi.ocaml_serde_i128_pod] record.
    @return Equivalent {!t}. *)
let of_pod (pod : Raw_ffi.ocaml_serde_i128_pod) : t =
  { low = pod.Raw_ffi.i128_low; high = pod.Raw_ffi.i128_high }

(** Converts {!t} into a raw FFI signed 128-bit POD struct.
    @param v Signed 128-bit value.
    @return Generated [Raw_ffi.ocaml_serde_i128_pod] record. *)
let to_pod (v : t) : Raw_ffi.ocaml_serde_i128_pod =
  { Raw_ffi.i128_low = v.low; Raw_ffi.i128_high = v.high }

(** Parses a base-10 signed 128-bit integer string.
    @param s Base-10 integer string with optional leading ['+'] or ['-'].
    @return [Ok v] or [Error Parse] / [Numeric_overflow]. *)
let of_string (s : string) : (t, Error.t) result =
  let len = String.length s in
  if Int.equal len 0 then Error (Error.make Error.Parse "Empty Int128 string")
  else
    let neg, start =
      if Char.equal s.[0] '-' then (true, 1)
      else if Char.equal s.[0] '+' then (false, 1)
      else (false, 0)
    in
    if start >= len then
      Error (Error.make Error.Parse "Sign-only Int128 string")
    else
      let digits_sub = String.sub s start (len - start) in
      match Uint128.of_string digits_sub with
      | Error e -> Error e
      | Ok mag ->
          if not neg then
            if Int64.compare mag.Uint128.high 0L < 0 then
              Error
                (Error.make Error.Numeric_overflow ("Int128 overflow: " ^ s))
            else Ok { low = mag.Uint128.low; high = mag.Uint128.high }
          else if
            Int64.equal mag.Uint128.high Int64.min_int
            && Int64.equal mag.Uint128.low 0L
          then Ok min_int
          else if Int64.compare mag.Uint128.high 0L < 0 then
            Error
              (Error.make Error.Numeric_overflow ("Int128 underflow: " ^ s))
          else
            let n_lo, n_hi = negate_128 mag.Uint128.low mag.Uint128.high in
            Ok { low = n_lo; high = n_hi }

(** Formats {!t} as an exact base-10 signed decimal string.
    @param v Signed 128-bit value.
    @return Base-10 string representation. *)
let to_string (v : t) : string =
  if Int64.compare v.high 0L >= 0 then u128_to_dec_string v.low v.high
  else
    let mag_lo, mag_hi = negate_128 v.low v.high in
    "-" ^ u128_to_dec_string mag_lo mag_hi

(** Tests equality of two signed 128-bit integers.
    @param a First value.
    @param b Second value.
    @return [true] when both limbs match. *)
let equal (a : t) (b : t) : bool =
  Int64.equal a.low b.low && Int64.equal a.high b.high

(** Signed two's-complement total order over {!t}.
    @param a First value.
    @param b Second value.
    @return Negative if [a < b], [0] if equal, positive if [a > b]. *)
let compare a b =
  let ch = Int64.compare a.high b.high in
  if not (Int.equal ch 0) then ch else u64_compare a.low b.low

(** Pretty-prints {!t} in base 10.
    @param fmt Destination formatter.
    @param v Value to format.
    @return [()]. *)
let pp (fmt : Format.formatter) (v : t) : unit =
  Format.pp_print_string fmt (to_string v)
