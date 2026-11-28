(** Lossless RFC 8259 JSON numeric representation rejecting [NaN] and [Infinity]. *)

(** Multi-representation JSON number preserving exact integers, 38-digit decimals, and raw lexemes. *)
type t =
  | Int of int  (** Exact platform signed integer. *)
  | Int64 of int64  (** Exact 64-bit signed integer. *)
  | Uint64 of Int128.Uint64.t  (** Exact 64-bit unsigned integer. *)
  | Int128 of Int128.t  (** Exact 128-bit signed integer. *)
  | Uint128 of Int128.Uint128.t  (** Exact 128-bit unsigned integer. *)
  | Float of float  (** Finite IEEE-754 float. *)
  | Decimal of Decimal.t  (** Exact 38-digit fixed-point decimal. *)
  | Raw_lexeme of string  (** Validated RFC 8259 numeric lexeme. *)

(** Checks whether character [c] is an ASCII decimal digit ['0'..'9'].
    @param c Character to inspect.
    @return [true] for ['0'..'9']. *)
let is_digit (c : char) : bool = c >= '0' && c <= '9'

(** Validates whether [lexeme] conforms strictly to the RFC 8259 JSON number grammar.
    @param lexeme Candidate numeric string.
    @return [true] when [lexeme] is a valid RFC 8259 JSON number token. *)
let is_valid_json_lexeme (lexeme : string) : bool =
  let len = String.length lexeme in
  if Int.equal len 0 then false
  else
    let p0 = if Char.equal lexeme.[0] '-' then 1 else 0 in
    if p0 >= len then false
    else
      let after_int_opt =
        if Char.equal lexeme.[p0] '0' then Some (p0 + 1)
        else if lexeme.[p0] >= '1' && lexeme.[p0] <= '9' then
          let rec skip_digits i =
            if i < len && is_digit lexeme.[i] then skip_digits (i + 1) else i
          in
          Some (skip_digits (p0 + 1))
        else None
      in
      match after_int_opt with
      | None -> false
      | Some p1 -> (
          let after_frac_opt =
            if p1 < len && Char.equal lexeme.[p1] '.' then
              let f0 = p1 + 1 in
              if f0 >= len || not (is_digit lexeme.[f0]) then None
              else
                let rec skip_f i =
                  if i < len && is_digit lexeme.[i] then skip_f (i + 1) else i
                in
                Some (skip_f (f0 + 1))
            else Some p1
          in
          match after_frac_opt with
          | None -> false
          | Some p2 ->
              if Int.equal p2 len then true
              else if Char.equal lexeme.[p2] 'e' || Char.equal lexeme.[p2] 'E'
              then
                let e0 =
                  if
                    p2 + 1 < len
                    && (Char.equal lexeme.[p2 + 1] '+'
                       || Char.equal lexeme.[p2 + 1] '-')
                  then p2 + 2
                  else p2 + 1
                in
                if e0 >= len || not (is_digit lexeme.[e0]) then false
                else
                  let rec skip_e i =
                    if i < len && is_digit lexeme.[i] then skip_e (i + 1) else i
                  in
                  Int.equal (skip_e (e0 + 1)) len
              else false)

(** Wraps an OCaml [int] as a JSON number.
    @param n Signed integer.
    @return [Int n]. *)
let of_int (n : int) : t = Int n

(** Wraps an [int64] as a JSON number.
    @param n Signed 64-bit integer.
    @return [Int64 n]. *)
let of_int64 (n : int64) : t = Int64 n

(** Wraps an unsigned 64-bit integer as a JSON number.
    @param u Unsigned 64-bit integer.
    @return [Uint64 u]. *)
let of_uint64 (u : Int128.Uint64.t) : t = Uint64 u

(** Wraps a signed 128-bit integer as a JSON number.
    @param v Signed 128-bit integer.
    @return [Int128 v]. *)
let of_int128 (v : Int128.t) : t = Int128 v

(** Wraps an unsigned 128-bit integer as a JSON number.
    @param u Unsigned 128-bit integer.
    @return [Uint128 u]. *)
let of_uint128 (u : Int128.Uint128.t) : t = Uint128 u

(** Wraps a finite [float] as a JSON number, rejecting [NaN] and [Infinity].
    @param f IEEE-754 floating-point value.
    @return [Ok (Float f)] if finite, else [Error Numeric_overflow]. *)
let of_float (f : float) : (t, Error.t) result =
  if Float.is_finite f then Ok (Float f)
  else
    Error
      (Error.make Error.Numeric_overflow
         "JSON numbers cannot be NaN or Infinity")

(** Wraps a finite {!Decimal.t} as a JSON number, rejecting [Decimal.nan].
    @param d Fixed-point decimal value.
    @return [Ok (Decimal d)] when [not d.is_nan], else [Error Numeric_overflow]. *)
let of_decimal (d : Decimal.t) : (t, Error.t) result =
  if d.Decimal.is_nan then
    Error
      (Error.make Error.Numeric_overflow
         "Decimal NaN is not a valid JSON number")
  else Ok (Decimal d)

(** Validates an RFC 8259 JSON number lexeme and wraps it in [Raw_lexeme].
    @param lexeme UTF-8 numeric token (no leading ['+'], no leading zeros like ["01"], finite).
    @return [Ok (Raw_lexeme lexeme)] if valid RFC 8259 number syntax, else [Error Parse]. *)
let of_lexeme (lexeme : string) : (t, Error.t) result =
  if is_valid_json_lexeme lexeme then Ok (Raw_lexeme lexeme)
  else
    Error
      (Error.make Error.Parse ("Invalid RFC 8259 JSON number lexeme: " ^ lexeme))

(** Formats a finite [float] into a valid RFC 8259 JSON number string (canonicalizing [-0.0] to ["0"]).
    @param f Finite float.
    @return Valid JSON number string. *)
let format_finite_float (f : float) : string =
  if Float.equal f 0.0 then "0" else Printf.sprintf "%.17g" f

(** Renders any {!t} variant as a valid RFC 8259 JSON numeric lexeme string.
    @param num JSON number value.
    @return [Ok lexeme] or [Error Numeric_overflow] if an unvalidated non-finite value was constructed directly. *)
let to_lexeme (num : t) : (string, Error.t) result =
  match num with
  | Int n -> Ok (Int.to_string n)
  | Int64 n -> Ok (Int64.to_string n)
  | Uint64 u -> Ok (Int128.Uint64.to_string u)
  | Int128 v -> Ok (Int128.to_string v)
  | Uint128 u -> Ok (Int128.Uint128.to_string u)
  | Float f ->
      if Float.is_finite f then Ok (format_finite_float f)
      else
        Error (Error.make Error.Numeric_overflow "Non-finite Float in Number.t")
  | Decimal d ->
      if d.Decimal.is_nan then
        Error (Error.make Error.Numeric_overflow "Decimal NaN in Number.t")
      else Ok (Decimal.to_string d)
  | Raw_lexeme s ->
      if is_valid_json_lexeme s then Ok s
      else Error (Error.make Error.Parse ("Invalid Raw_lexeme in Number.t: " ^ s))

(** Converts {!t} losslessly to {!Int128.t} when integral and in signed 128-bit range.
    @param num JSON number value.
    @return [Ok i128] or [Error Numeric_overflow] / [Parse]. *)
let to_int128 (num : t) : (Int128.t, Error.t) result =
  match num with
  | Int n -> Ok (Int128.of_int n)
  | Int64 n -> Ok (Int128.of_int64 n)
  | Int128 v -> Ok v
  | Uint64 u -> Ok { Int128.low = u.Int128.Uint64.bits; Int128.high = 0L }
  | Uint128 u ->
      if Int64.compare u.Int128.Uint128.high 0L < 0 then
        Error
          (Error.make Error.Numeric_overflow "Uint128 exceeds Int128.max_int")
      else
        Ok
          {
            Int128.low = u.Int128.Uint128.low;
            Int128.high = u.Int128.Uint128.high;
          }
  | Float f ->
      if not (Float.is_finite f && Float.is_integer f) then
        Error
          (Error.make Error.Numeric_overflow "Non-integral float for Int128")
      else Int128.of_string (Printf.sprintf "%.0f" f)
  | Decimal d -> (
      match Decimal.to_int64 d with
      | Ok i64 -> Ok (Int128.of_int64 i64)
      | Error _ ->
          if d.Decimal.is_nan then
            Error (Error.make Error.Numeric_overflow "Decimal NaN")
          else
            let s = Decimal.to_string d in
            if String.contains s '.' then
              Error
                (Error.make Error.Numeric_overflow ("Fractional decimal: " ^ s))
            else Int128.of_string s)
  | Raw_lexeme s -> Int128.of_string s

(** Converts {!t} losslessly to [int64] when integral and within signed 64-bit range.
    @param num JSON number value.
    @return [Ok i64] or [Error Numeric_overflow] / [Parse]. *)
let to_int64 (num : t) : (int64, Error.t) result =
  match num with
  | Int n -> Ok (Int64.of_int n)
  | Int64 n -> Ok n
  | Uint64 _ | Int128 _ | Uint128 _ | Float _ | Decimal _ | Raw_lexeme _ -> (
      match to_int128 num with
      | Ok v -> Int128.to_int64 v
      | Error e -> Error e)

(** Converts {!t} losslessly to OCaml [int] when integral and within [Int] range.
    @param num JSON number value.
    @return [Ok n] or [Error Numeric_overflow] / [Parse]. *)
let to_int (num : t) : (int, Error.t) result =
  match num with
  | Int n -> Ok n
  | Int64 _ | Uint64 _ | Int128 _ | Uint128 _ | Float _ | Decimal _
  | Raw_lexeme _ -> (
      match to_int64 num with
      | Error e -> Error e
      | Ok i64 ->
          if
            Int64.compare i64 (Int64.of_int Int.min_int) < 0
            || Int64.compare i64 (Int64.of_int Int.max_int) > 0
          then
            Error
              (Error.make Error.Numeric_overflow
                 "Number out of OCaml int range")
          else Ok (Int64.to_int i64))

(** Converts {!t} losslessly to {!Int128.Uint128.t} when integral and in unsigned 128-bit range.
    @param num JSON number value.
    @return [Ok u128] or [Error Numeric_overflow] / [Parse]. *)
let to_uint128 (num : t) : (Int128.Uint128.t, Error.t) result =
  match num with
  | Uint64 u -> Ok (Int128.Uint128.of_uint64 u)
  | Uint128 u -> Ok u
  | Int n -> (
      match Int128.Uint64.of_int n with
      | Ok u -> Ok (Int128.Uint128.of_uint64 u)
      | Error e -> Error e)
  | Int64 n -> (
      match Int128.Uint64.of_int64 n with
      | Ok u -> Ok (Int128.Uint128.of_uint64 u)
      | Error e -> Error e)
  | Int128 v ->
      if Int64.compare v.Int128.high 0L < 0 then
        Error (Error.make Error.Numeric_overflow "Negative Int128 for Uint128")
      else
        Ok
          {
            Int128.Uint128.low = v.Int128.low;
            Int128.Uint128.high = v.Int128.high;
          }
  | Float f ->
      if
        not
          (Float.is_finite f && Float.is_integer f && Float.compare f 0.0 >= 0)
      then Error (Error.make Error.Numeric_overflow "Invalid float for Uint128")
      else Int128.Uint128.of_string (Printf.sprintf "%.0f" f)
  | Decimal d ->
      if d.Decimal.is_nan || (d.Decimal.negative && not (Decimal.is_zero d))
      then
        Error (Error.make Error.Numeric_overflow "Invalid Decimal for Uint128")
      else Int128.Uint128.of_string (Decimal.to_string d)
  | Raw_lexeme s -> Int128.Uint128.of_string s

(** Converts {!t} losslessly to {!Int128.Uint64.t} when integral and in [0 .. 2^64-1].
    @param num JSON number value.
    @return [Ok u64] or [Error Numeric_overflow] / [Parse]. *)
let to_uint64 (num : t) : (Int128.Uint64.t, Error.t) result =
  match num with
  | Uint64 u -> Ok u
  | Int _ | Int64 _ | Int128 _ | Uint128 _ | Float _ | Decimal _ | Raw_lexeme _
    -> (
      match to_uint128 num with
      | Ok u128 -> Int128.Uint128.to_uint64 u128
      | Error e -> Error e)

(** Converts {!t} to a finite IEEE-754 [float].
    @param num JSON number value.
    @return [Ok f] when finite, else [Error Numeric_overflow]. *)
let to_float (num : t) : (float, Error.t) result =
  match num with
  | Int n -> Ok (Float.of_int n)
  | Int64 n -> Ok (Int64.to_float n)
  | Float f ->
      if Float.is_finite f then Ok f
      else
        Error (Error.make Error.Numeric_overflow "Non-finite Float in Number.t")
  | Decimal d ->
      if d.Decimal.is_nan then
        Error (Error.make Error.Numeric_overflow "Decimal NaN")
      else Ok (Decimal.to_float d)
  | Uint64 _ | Int128 _ | Uint128 _ | Raw_lexeme _ -> (
      match to_lexeme num with
      | Error e -> Error e
      | Ok s ->
          let f = Option.value ~default:Float.nan (Float.of_string_opt s) in
          if Float.is_finite f then Ok f
          else
            Error
              (Error.make Error.Numeric_overflow
                 ("Number overflows float64: " ^ s)))

(** Converts {!t} to an exact {!Decimal.t} (up to 38 digits).
    @param num JSON number value.
    @return [Ok dec] or [Error Numeric_overflow] / [Parse]. *)
let to_decimal (num : t) : (Decimal.t, Error.t) result =
  match num with
  | Int n -> Ok (Decimal.of_int n)
  | Int64 n -> Ok (Decimal.of_int64 n)
  | Decimal d ->
      if d.Decimal.is_nan then
        Error (Error.make Error.Numeric_overflow "Decimal NaN")
      else Ok d
  | Float f -> Decimal.of_float f
  | Uint64 _ | Int128 _ | Uint128 _ | Raw_lexeme _ -> (
      match to_lexeme num with
      | Error e -> Error e
      | Ok s -> Decimal.of_string s)

(** Tests canonical numeric lexeme / structural equality of two {!t} values.
    @param a First JSON number.
    @param b Second JSON number.
    @return [true] when [a] and [b] represent the same numeric value. *)
let equal (a : t) (b : t) : bool =
  match to_decimal a with
  | Ok da -> (
      match to_decimal b with
      | Ok db -> Int.equal (Decimal.compare da db) 0
      | Error _ -> false)
  | Error _ -> (
      match to_lexeme a with
      | Error _ -> false
      | Ok la -> (
          match to_lexeme b with
          | Ok lb -> String.equal la lb
          | Error _ -> false))

(** Pretty-prints {!t} onto [fmt].
    @param fmt Destination formatter.
    @param num JSON number value.
    @return [()]. *)
let pp (fmt : Format.formatter) (num : t) : unit =
  match to_lexeme num with
  | Ok s -> Format.pp_print_string fmt s
  | Error _ -> Format.pp_print_string fmt "<invalid-number>"
