(** Exact 38-digit fixed-point decimal matching C [c_orm_decimal_t] / [ocaml_serde_decimal_pod_t]. *)

(** Base for each 32-bit decimal limb ([10^9]). *)
let limb_base : int64 = 1_000_000_000L

(** Fixed-point base-10 decimal with four base-[1_000_000_000] unsigned limbs and [0..38] scale. *)
type t = {
  limbs : int64 array;  (** Four little-endian base-[1_000_000_000] limbs ([0L .. 999_999_999L]). *)
  scale : int;  (** Number of fractional digits after the decimal point ([0 .. 38]). *)
  negative : bool;  (** [true] if strictly negative (canonicalized to [false] when zero). *)
  is_nan : bool;  (** [true] for SQL [DECFLOAT] [NaN] sentinel values. *)
}

(** Canonical zero decimal ([0]). *)
let zero : t =
  { limbs = [| 0L; 0L; 0L; 0L |]; scale = 0; negative = false; is_nan = false }

(** Canonical unit decimal ([1]). *)
let one : t =
  { limbs = [| 1L; 0L; 0L; 0L |]; scale = 0; negative = false; is_nan = false }

(** SQL [DECFLOAT] [NaN] sentinel value. *)
let nan : t =
  { limbs = [| 0L; 0L; 0L; 0L |]; scale = 0; negative = false; is_nan = true }

(** Checks whether all four limbs of [limbs] equal [0L].
    @param limbs Four-element limb array.
    @return [true] when every limb is [0L]. *)
let limbs_are_zero (limbs : int64 array) : bool =
  Int64.equal limbs.(0) 0L
  && Int64.equal limbs.(1) 0L
  && Int64.equal limbs.(2) 0L
  && Int64.equal limbs.(3) 0L

(** Checks whether all four limbs of [d] are zero (and not [is_nan]).
    @param d Decimal value.
    @return [true] if [d] represents exact numeric zero. *)
let is_zero (d : t) : bool = (not d.is_nan) && limbs_are_zero d.limbs

(** Multiplies a 4-limb array in-place by [10] and adds digit [digit] ([0..9]).
    @param limbs Mutable 4-limb array.
    @param digit Decimal digit [0..9].
    @return [true] if no overflow past limb 3, [false] on overflow. *)
let limbs_mul10_add (limbs : int64 array) (digit : int) : bool =
  let carry = ref (Int64.of_int digit) in
  for i = 0 to 3 do
    let prod = Int64.add (Int64.mul limbs.(i) 10L) !carry in
    limbs.(i) <- Int64.rem prod limb_base;
    carry := Int64.div prod limb_base
  done;
  Int64.equal !carry 0L

(** Formats a 4-limb unscaled unsigned integer into an exact digit string (no leading zeros except ["0"]).
    @param limbs 4-limb array.
    @return Unscaled base-10 digit string. *)
let limbs_to_digits (limbs : int64 array) : string =
  let top =
    if not (Int64.equal limbs.(3) 0L) then 3
    else if not (Int64.equal limbs.(2) 0L) then 2
    else if not (Int64.equal limbs.(1) 0L) then 1
    else 0
  in
  let buf = Buffer.create 38 in
  Buffer.add_string buf (Int64.to_string limbs.(top));
  for i = top - 1 downto 0 do
    Buffer.add_string buf (Printf.sprintf "%09Ld" limbs.(i))
  done;
  Buffer.contents buf

(** Formats {!t} as an exact canonical decimal string without scientific notation.
    @param d Decimal value to format.
    @return Exact base-10 decimal string (or ["NaN"] if [d.is_nan]). *)
let to_string (d : t) : string =
  if d.is_nan then "NaN"
  else
    let digits = limbs_to_digits d.limbs in
    let sign_prefix =
      if d.negative && not (limbs_are_zero d.limbs) then "-" else ""
    in
    if Int.equal d.scale 0 then sign_prefix ^ digits
    else
      let dlen = String.length digits in
      if dlen <= d.scale then
        let zeros = String.make (d.scale - dlen) '0' in
        sign_prefix ^ "0." ^ zeros ^ digits
      else
        let split = dlen - d.scale in
        sign_prefix
        ^ String.sub digits 0 split
        ^ "."
        ^ String.sub digits split d.scale

(** Checks whether character [c] is an ASCII digit ['0'..'9'].
    @param c Character to inspect.
    @return [true] for ['0'..'9']. *)
let is_digit (c : char) : bool = c >= '0' && c <= '9'

(** Parses a signed exponent suffix starting after ['e']/['E'].
    @param s Full input string.
    @param pos Index immediately after ['e']/['E'].
    @return [Ok exp_int] or [Error Parse] / [Numeric_overflow]. *)
let parse_exponent (s : string) (pos : int) : (int, Error.t) result =
  let len = String.length s in
  if pos >= len then
    Error (Error.make Error.Parse ("Incomplete exponent in decimal: " ^ s))
  else
    let neg, start =
      if Char.equal s.[pos] '-' then (true, pos + 1)
      else if Char.equal s.[pos] '+' then (false, pos + 1)
      else (false, pos)
    in
    if start >= len then
      Error (Error.make Error.Parse ("Empty exponent in decimal: " ^ s))
    else
      let rec loop idx acc =
        if idx >= len then Ok (if neg then -acc else acc)
        else
          let c = s.[idx] in
          if not (is_digit c) then
            Error
              (Error.make Error.Parse
                 ("Invalid exponent character in decimal: " ^ s))
          else if acc > 1000 then
            Error
              (Error.make Error.Numeric_overflow
                 ("Decimal exponent out of range: " ^ s))
          else loop (idx + 1) ((acc * 10) + (Char.code c - Char.code '0'))
      in
      loop start 0

(** Parses an exact base-10 decimal string (up to 36-38 significant digits, scale [0..38]).
    @param allow_nan Whether ["NaN"] / ["nan"] is accepted as {!nan} (defaults to [false]).
    @param s Input decimal string (supports optional sign, ['.'], and ['e']/['E'] exponent).
    @return [Ok dec] or [Error Parse] / [Numeric_overflow]. *)
let of_string ?(allow_nan : bool = false) (s : string) : (t, Error.t) result =
  let trimmed = String.trim s in
  let len = String.length trimmed in
  if Int.equal len 0 then Error (Error.make Error.Parse "Empty decimal string")
  else if String.equal (String.lowercase_ascii trimmed) "nan" then
    if allow_nan then Ok nan
    else
      Error
        (Error.make Error.Numeric_overflow "NaN is not a valid strict decimal")
  else
    let negative, start =
      if Char.equal trimmed.[0] '-' then (true, 1)
      else if Char.equal trimmed.[0] '+' then (false, 1)
      else (false, 0)
    in
    if start >= len then
      Error (Error.make Error.Parse ("Sign-only decimal: " ^ s))
    else
      let digits_buf = Buffer.create len in
      let seen_dot = ref false in
      let frac_digits = ref 0 in
      let any_digit = ref false in
      let exp_pos = ref (-1) in
      let err_opt = ref None in
      let idx = ref start in
      while
        !idx < len && Option.is_none !err_opt && Int.equal !exp_pos (-1)
      do
        let c = trimmed.[!idx] in
        if is_digit c then (
          any_digit := true;
          Buffer.add_char digits_buf c;
          if !seen_dot then incr frac_digits;
          incr idx)
        else if Char.equal c '.' && not !seen_dot then (
          seen_dot := true;
          incr idx)
        else if Char.equal c 'e' || Char.equal c 'E' then exp_pos := !idx + 1
        else
          err_opt :=
            Some
              (Error.make Error.Parse
                 ("Unexpected character in decimal: " ^ s))
      done;
      match !err_opt with
      | Some e -> Error e
      | None -> (
          if not !any_digit then
            Error (Error.make Error.Parse ("No digits in decimal: " ^ s))
          else
            let exp_res =
              if Int.equal !exp_pos (-1) then Ok 0
              else parse_exponent trimmed !exp_pos
            in
            match exp_res with
            | Error e -> Error e
            | Ok exp_val -> (
                let raw_digits = Buffer.contents digits_buf in
                let raw_scale = !frac_digits - exp_val in
                let adj_digits, final_scale_res =
                  if raw_scale < 0 then
                    let zeros_to_add = -raw_scale in
                    if zeros_to_add > 38 then
                      ( "",
                        Error
                          (Error.make Error.Numeric_overflow
                             ("Decimal overflow: " ^ s)) )
                    else (raw_digits ^ String.make zeros_to_add '0', Ok 0)
                  else if raw_scale > 38 then
                    ( "",
                      Error
                        (Error.make Error.Numeric_overflow
                           ("Decimal scale > 38: " ^ s)) )
                  else (raw_digits, Ok raw_scale)
                in
                match final_scale_res with
                | Error e -> Error e
                | Ok scale ->
                    let limbs = [| 0L; 0L; 0L; 0L |] in
                    let dlen = String.length adj_digits in
                    let rec feed i =
                      if i >= dlen then
                        let z = limbs_are_zero limbs in
                        Ok
                          {
                            limbs;
                            scale;
                            negative = (if z then false else negative);
                            is_nan = false;
                          }
                      else
                        let d = Char.code adj_digits.[i] - Char.code '0' in
                        if limbs_mul10_add limbs d then feed (i + 1)
                        else
                          Error
                            (Error.make Error.Numeric_overflow
                               ("Decimal exceeds 36-38 digit precision: " ^ s))
                    in
                    feed 0))

(** Converts a signed [int64] to an exact scale-0 {!t}.
    @param n Signed 64-bit integer.
    @return Exact {!t}. *)
let of_int64 (n : int64) : t =
  if Int64.equal n 0L then zero
  else
    let negative = Int64.compare n 0L < 0 in
    let mag_u64 =
      if Int64.equal n Int64.min_int then Int64.min_int
      else if negative then Int64.neg n
      else n
    in
    let limb0 = Int64.unsigned_rem mag_u64 limb_base in
    let q1 = Int64.unsigned_div mag_u64 limb_base in
    let limb1 = Int64.unsigned_rem q1 limb_base in
    let limb2 = Int64.unsigned_div q1 limb_base in
    {
      limbs = [| limb0; limb1; limb2; 0L |];
      scale = 0;
      negative;
      is_nan = false;
    }

(** Converts a signed OCaml [int] to an exact scale-0 {!t}.
    @param n Signed integer.
    @return Exact {!t}. *)
let of_int (n : int) : t = of_int64 (Int64.of_int n)

(** Converts an integral ([scale = 0] or zero-fractional) {!t} to [int64].
    @param d Decimal value.
    @return [Ok i64] if integral and within [Int64] bounds, else [Error Numeric_overflow]. *)
let to_int64 (d : t) : (int64, Error.t) result =
  if d.is_nan then
    Error
      (Error.make Error.Numeric_overflow "Decimal NaN cannot convert to int64")
  else
    let s = to_string d in
    let int_str_res =
      match String.index_opt s '.' with
      | None -> Ok s
      | Some dot ->
          let frac = String.sub s (dot + 1) (String.length s - dot - 1) in
          let rec all_zero idx =
            if idx >= String.length frac then true
            else if Char.equal frac.[idx] '0' then all_zero (idx + 1)
            else false
          in
          if all_zero 0 then Ok (String.sub s 0 dot)
          else
            Error
              (Error.make Error.Numeric_overflow
                 ("Non-integral decimal cannot convert to int64: " ^ s))
    in
    match int_str_res with
    | Error e -> Error e
    | Ok istr -> (
        match Int64.of_string_opt istr with
        | Some v -> Ok v
        | None ->
            Error
              (Error.make Error.Numeric_overflow
                 ("Decimal out of int64 range: " ^ s)))

(** Converts a finite [float] into {!t} via shortest decimal formatting.
    @param f Finite IEEE-754 float.
    @return [Ok dec] when finite, else [Error Numeric_overflow] for [NaN]/[Infinity]. *)
let of_float (f : float) : (t, Error.t) result =
  if not (Float.is_finite f) then
    Error
      (Error.make Error.Numeric_overflow
         "Non-finite float cannot convert to Decimal")
  else of_string (Printf.sprintf "%.15g" f)

(** Approximates {!t} as an IEEE-754 [float] ([Float.nan] when [d.is_nan = true]).
    @param d Decimal value.
    @return Closest IEEE-754 [float]. *)
let to_float (d : t) : float =
  if d.is_nan then Float.nan
  else Option.value ~default:0.0 (Float.of_string_opt (to_string d))

(** Converts a raw FFI [ocaml_serde_decimal_pod] into a validated {!t}.
    @param pod Raw FFI POD struct.
    @return [Ok dec] when limbs/scale are valid, else [Error Invalid_argument]. *)
let of_pod (pod : Raw_ffi.ocaml_serde_decimal_pod) : (t, Error.t) result =
  let scale = Int32.to_int pod.Raw_ffi.dec_scale in
  if not (Int.equal (Array.length pod.Raw_ffi.dec_limbs) 4) then
    Error (Error.make Error.Invalid_argument "Decimal POD must have 4 limbs")
  else if scale < 0 || scale > 38 then
    Error
      (Error.make Error.Invalid_argument
         "Decimal POD scale out of range 0..38")
  else
    let limbs = Array.copy pod.Raw_ffi.dec_limbs in
    let valid_limbs =
      Array.for_all
        (fun x -> Int64.compare x 0L >= 0 && Int64.compare x limb_base < 0)
        limbs
    in
    if not valid_limbs then
      Error
        (Error.make Error.Invalid_argument "Decimal POD limb >= 1_000_000_000")
    else
      let is_nan = not (Int32.equal pod.Raw_ffi.dec_is_nan 0l) in
      let neg_raw = not (Int32.equal pod.Raw_ffi.dec_sign 0l) in
      let negative =
        if is_nan || limbs_are_zero limbs then false else neg_raw
      in
      Ok { limbs; scale = (if is_nan then 0 else scale); negative; is_nan }

(** Converts {!t} into a raw FFI [ocaml_serde_decimal_pod] struct.
    @param d Validated {!t}.
    @return FFI POD struct with 4 limbs. *)
let to_pod (d : t) : Raw_ffi.ocaml_serde_decimal_pod =
  {
    Raw_ffi.dec_limbs =
      [| d.limbs.(0); d.limbs.(1); d.limbs.(2); d.limbs.(3) |];
    Raw_ffi.dec_scale = Int32.of_int d.scale;
    Raw_ffi.dec_sign = (if d.negative && not (is_zero d) then 1l else 0l);
    Raw_ffi.dec_is_nan = (if d.is_nan then 1l else 0l);
  }

(** Tests exact representation equality (after normalizing zero sign) of two decimals.
    @param a First decimal.
    @param b Second decimal.
    @return [true] when limbs, scale, sign, and [is_nan] match. *)
let equal (a : t) (b : t) : bool =
  Bool.equal a.is_nan b.is_nan
  && (a.is_nan
     || (Int.equal a.scale b.scale
        && Bool.equal
             (a.negative && not (is_zero a))
             (b.negative && not (is_zero b))
        && Int64.equal a.limbs.(0) b.limbs.(0)
        && Int64.equal a.limbs.(1) b.limbs.(1)
        && Int64.equal a.limbs.(2) b.limbs.(2)
        && Int64.equal a.limbs.(3) b.limbs.(3)))

(** Compares two non-negative unscaled decimal digit strings with scales [sa] and [sb].
    @param da Unscaled digit string of [a].
    @param sa Scale of [a].
    @param db Unscaled digit string of [b].
    @param sb Scale of [b].
    @return Negative if [a < b], [0] if equal, positive if [a > b]. *)
let compare_aligned_unsigned (da : string) (sa : int) (db : string) (sb : int) :
    int =
  let max_s = Int.max sa sb in
  let na = da ^ String.make (max_s - sa) '0' in
  let nb = db ^ String.make (max_s - sb) '0' in
  let strip_leading_zeros s =
    let len = String.length s in
    let rec find idx =
      if idx >= len - 1 then idx
      else if Char.equal s.[idx] '0' then find (idx + 1)
      else idx
    in
    let st = find 0 in
    String.sub s st (len - st)
  in
  let ca = strip_leading_zeros na in
  let cb = strip_leading_zeros nb in
  let cl = Int.compare (String.length ca) (String.length cb) in
  if not (Int.equal cl 0) then cl else String.compare ca cb

(** Numeric total ordering over {!t} (aligning scales and ordering [NaN] last).
    @param a First decimal.
    @param b Second decimal.
    @return Negative if [a < b], [0] if numerically equal, positive if [a > b]. *)
let compare a b =
  if a.is_nan && b.is_nan then 0
  else if a.is_nan then 1
  else if b.is_nan then -1
  else
    let za = is_zero a in
    let zb = is_zero b in
    if za && zb then 0
    else
      let na = a.negative && not za in
      let nb = b.negative && not zb in
      if na && not nb then -1
      else if (not na) && nb then 1
      else
        let mag_cmp =
          compare_aligned_unsigned (limbs_to_digits a.limbs) a.scale
            (limbs_to_digits b.limbs) b.scale
        in
        if na then -mag_cmp else mag_cmp

(** Pretty-prints {!t} onto [fmt].
    @param fmt Destination formatter.
    @param d Decimal value.
    @return [()]. *)
let pp (fmt : Format.formatter) (d : t) : unit =
  Format.pp_print_string fmt (to_string d)
