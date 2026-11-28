(** Unified GADT scalar witness across JSON, form-urlencoded, and 5-dialect SQL serde. *)

open Result_syntax

(** Strongly-typed GADT witness describing bidirectional wire codecs for scalar type ['a]. *)
type _ t =
  | Bool : bool t  (** Boolean scalar ([true] / [false]). *)
  | Int : int t  (** Platform signed integer scalar. *)
  | Int32 : int32 t  (** Signed 32-bit integer scalar. *)
  | Int64 : int64 t  (** Signed 64-bit integer scalar. *)
  | Uint64 : Int128.Uint64.t t  (** Unsigned 64-bit integer scalar. *)
  | Int128 : Int128.t t  (** Signed 128-bit integer scalar. *)
  | Uint128 : Int128.Uint128.t t  (** Unsigned 128-bit integer scalar. *)
  | Float : float t  (** Finite IEEE-754 double-precision floating-point scalar. *)
  | Decimal : Decimal.t t  (** Exact 38-digit fixed-point decimal scalar. *)
  | String : string t  (** Binary-safe UTF-8 string scalar. *)
  | Bytes_base64 : bytes t  (** Binary byte buffer encoded as RFC 4648 Base64 on text/JSON wires. *)
  | Bytes_hex : bytes t  (** Binary byte buffer encoded as lowercase hexadecimal on text/JSON wires. *)
  | Enum : 'e Enum.t -> 'e t  (** Bijective wire-string enum scalar backed by {!Enum.t}. *)
  | Custom : {
      name : string;  (** Logical type name for diagnostics and JSON Schema. *)
      base : 'b t;  (** Underlying wire representation scalar witness. *)
      decode : 'b -> ('a, Error.t) result;  (** Validated projection from base scalar ['b] to ['a]. *)
      encode : 'a -> ('b, Error.t) result;  (** Validated injection from ['a] to base scalar ['b]. *)
      equal : ('a -> 'a -> bool) option;  (** Optional direct equality predicate on ['a]. *)
    } -> 'a t  (** User-defined refined or isomorphic scalar witness. *)

(** Boolean scalar witness constant. *)
let bool = Bool

(** Platform signed [int] scalar witness constant. *)
let int = Int

(** Signed 32-bit [int32] scalar witness constant. *)
let int32 = Int32

(** Signed 64-bit [int64] scalar witness constant. *)
let int64 = Int64

(** Unsigned 64-bit {!Int128.Uint64.t} scalar witness constant. *)
let uint64 = Uint64

(** Signed 128-bit {!Int128.t} scalar witness constant. *)
let int128 = Int128

(** Unsigned 128-bit {!Int128.Uint128.t} scalar witness constant. *)
let uint128 = Uint128

(** Finite IEEE-754 [float] scalar witness constant. *)
let float = Float

(** Exact 38-digit {!Decimal.t} scalar witness constant. *)
let decimal = Decimal

(** UTF-8 [string] scalar witness constant. *)
let string = String

(** RFC 4648 Base64-encoded [bytes] scalar witness constant. *)
let bytes_base64 = Bytes_base64

(** Hexadecimal-encoded [bytes] scalar witness constant. *)
let bytes_hex = Bytes_hex

(** Lifts a sealed {!Enum.t} codec into a scalar witness.
    @param codec Sealed enum codec.
    @return Enum scalar witness. *)
let enum codec = Enum codec

(** Constructs a refined or isomorphic custom scalar witness over [base].
    @param equal Optional equality predicate on ['a] (defaults to comparing encoded ['b] values).
    @param name Logical scalar name for diagnostics and schema generation.
    @param base Underlying wire scalar witness.
    @param decode Fallible decoder from ['b] to ['a].
    @param encode Fallible encoder from ['a] to ['b].
    @param () Trailing unit argument.
    @return Custom scalar witness for ['a]. *)
let custom ?equal ~name ~base ~decode ~encode () =
  Custom { name; base; decode; encode; equal }

(** RFC 4648 Base64 encoding alphabet. *)
let b64_alphabet =
  "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

(** Encodes [bytes] to standard RFC 4648 Base64 text.
    @param data Raw byte buffer.
    @return Base64-encoded ASCII string. *)
let encode_base64 data =
  let len = Bytes.length data in
  if Int.equal len 0 then ""
  else
    let out_len = (len + 2) / 3 * 4 in
    let out = Bytes.create out_len in
    let rec loop i j =
      if i >= len then ()
      else
        let b0 = Bytes.get_uint8 data i in
        let has1 = i + 1 < len in
        let has2 = i + 2 < len in
        let b1 = if has1 then Bytes.get_uint8 data (i + 1) else 0 in
        let b2 = if has2 then Bytes.get_uint8 data (i + 2) else 0 in
        let triple = (b0 lsl 16) lor (b1 lsl 8) lor b2 in
        Bytes.set out j b64_alphabet.[(triple lsr 18) land 0x3F];
        Bytes.set out (j + 1) b64_alphabet.[(triple lsr 12) land 0x3F];
        Bytes.set out (j + 2)
          (if has1 then b64_alphabet.[(triple lsr 6) land 0x3F] else '=');
        Bytes.set out (j + 3)
          (if has2 then b64_alphabet.[triple land 0x3F] else '=');
        loop (i + 3) (j + 4)
    in
    loop 0 0;
    Bytes.to_string out

(** Maps a single Base64 character to its 6-bit value (`0..63`), `-1` for `'='`, or `-2` for invalid.
    @param c Input character.
    @return 6-bit sextet, `-1`, or `-2`. *)
let b64_sextet c =
  if c >= 'A' && c <= 'Z' then Char.code c - Char.code 'A'
  else if c >= 'a' && c <= 'z' then Char.code c - Char.code 'a' + 26
  else if c >= '0' && c <= '9' then Char.code c - Char.code '0' + 52
  else if Char.equal c '+' then 62
  else if Char.equal c '/' then 63
  else if Char.equal c '=' then -1
  else -2

(** Decodes standard RFC 4648 Base64 text into [bytes].
    @param s Base64-encoded string (ignoring ASCII whitespace).
    @return [Ok decoded_bytes] or [Error Parse]. *)
let decode_base64 s =
  let clean_buf = Buffer.create (String.length s) in
  String.iter
    (fun c ->
      if
        not
          (Char.equal c ' ' || Char.equal c '\t' || Char.equal c '\n'
         || Char.equal c '\r')
      then Buffer.add_char clean_buf c
      else ())
    s;
  let clean = Buffer.contents clean_buf in
  let n = String.length clean in
  if Int.equal n 0 then Ok Bytes.empty
  else if not (Int.equal (n mod 4) 0) then
    fail Error.Parse "Base64 input length must be a multiple of 4"
  else
    let pad =
      if Char.equal clean.[n - 1] '=' then
        if Char.equal clean.[n - 2] '=' then 2 else 1
      else 0
    in
    let out_len = (n / 4 * 3) - pad in
    let out = Bytes.create out_len in
    let rec loop i j =
      if i >= n then Ok out
      else
        let is_last = Int.equal (i + 4) n in
        let s0 = b64_sextet clean.[i] in
        let s1 = b64_sextet clean.[i + 1] in
        let s2 = b64_sextet clean.[i + 2] in
        let s3 = b64_sextet clean.[i + 3] in
        if
          s0 < 0 || s1 < 0 || s2 < -1 || s3 < -1
          || ((not is_last) && (Int.equal s2 (-1) || Int.equal s3 (-1)))
          || (Int.equal s2 (-1) && not (Int.equal s3 (-1)))
        then fail Error.Parse "Invalid character or padding in Base64 payload"
        else
          let v2 = if s2 < 0 then 0 else s2 in
          let v3 = if s3 < 0 then 0 else s3 in
          let triple = (s0 lsl 18) lor (s1 lsl 12) lor (v2 lsl 6) lor v3 in
          Bytes.set_uint8 out j ((triple lsr 16) land 0xFF);
          if j + 1 < out_len then
            Bytes.set_uint8 out (j + 1) ((triple lsr 8) land 0xFF)
          else ();
          if j + 2 < out_len then Bytes.set_uint8 out (j + 2) (triple land 0xFF)
          else ();
          loop (i + 4) (j + 3)
    in
    loop 0 0

(** Lowercase hexadecimal digit table. *)
let hex_digits = "0123456789abcdef"

(** Encodes [bytes] to lowercase hexadecimal text.
    @param data Raw byte buffer.
    @return Lowercase hex string of length [2 * Bytes.length data]. *)
let encode_hex data =
  let n = Bytes.length data in
  let out = Bytes.create (n * 2) in
  for i = 0 to n - 1 do
    let b = Bytes.get_uint8 data i in
    Bytes.set out (i * 2) hex_digits.[(b lsr 4) land 0x0F];
    Bytes.set out ((i * 2) + 1) hex_digits.[b land 0x0F]
  done;
  Bytes.to_string out

(** Converts a single hex character into `0..15` or `-1` when invalid.
    @param c Candidate hex character.
    @return Nibble value or `-1`. *)
let hex_nibble c =
  if c >= '0' && c <= '9' then Char.code c - Char.code '0'
  else if c >= 'a' && c <= 'f' then Char.code c - Char.code 'a' + 10
  else if c >= 'A' && c <= 'F' then Char.code c - Char.code 'A' + 10
  else -1

(** Decodes hexadecimal text (upper or lowercase, optional ["0x"] / ["\\x"] prefix) into [bytes].
    @param s Hexadecimal input string.
    @return [Ok decoded_bytes] or [Error Parse]. *)
let decode_hex s =
  let trimmed = String.trim s in
  let start =
    if
      String.starts_with ~prefix:"0x" trimmed
      || String.starts_with ~prefix:"0X" trimmed
      || String.starts_with ~prefix:"\\x" trimmed
      || String.starts_with ~prefix:"\\X" trimmed
    then 2
    else 0
  in
  let rem = String.length trimmed - start in
  if not (Int.equal (rem mod 2) 0) then
    fail Error.Parse "Hexadecimal string must have an even number of digits"
  else
    let out_len = rem / 2 in
    let out = Bytes.create out_len in
    let rec loop idx =
      if idx >= out_len then Ok out
      else
        let hi = hex_nibble trimmed.[start + (idx * 2)] in
        let lo = hex_nibble trimmed.[start + (idx * 2) + 1] in
        if hi < 0 || lo < 0 then
          fail Error.Parse "Invalid hexadecimal digit in byte payload"
        else (
          Bytes.set_uint8 out idx ((hi lsl 4) lor lo);
          loop (idx + 1))
    in
    loop 0

(** Narrows a signed 64-bit integer to [int32] with range validation.
    @param i64 Signed 64-bit integer.
    @return [Ok i32] or [Error Numeric_overflow]. *)
let int32_of_int64_checked i64 =
  if
    Int64.compare i64 (Int64.of_int32 Int32.min_int) < 0
    || Int64.compare i64 (Int64.of_int32 Int32.max_int) > 0
  then fail Error.Numeric_overflow "Integer out of 32-bit signed range"
  else Ok (Int64.to_int32 i64)

(** Returns a human-readable type name for [witness].
    @param witness Scalar witness.
    @return Descriptive scalar type name. *)
let type_name : type a. a t -> string =
 fun witness ->
  match witness with
  | Bool -> "bool"
  | Int -> "int"
  | Int32 -> "int32"
  | Int64 -> "int64"
  | Uint64 -> "uint64"
  | Int128 -> "int128"
  | Uint128 -> "uint128"
  | Float -> "float"
  | Decimal -> "decimal"
  | String -> "string"
  | Bytes_base64 -> "bytes(base64)"
  | Bytes_hex -> "bytes(hex)"
  | Enum ec -> Enum.name ec
  | Custom { name; _ } -> name

(** Tests value equality of two scalars of type ['a] described by [witness].
    @param witness Scalar witness.
    @param a First scalar value.
    @param b Second scalar value.
    @return [true] if equal. *)
let rec equal : type a. a t -> a -> a -> bool =
 fun witness a b ->
  match witness with
  | Bool -> Bool.equal a b
  | Int -> Int.equal a b
  | Int32 -> Int32.equal a b
  | Int64 -> Int64.equal a b
  | Uint64 -> Int128.Uint64.equal a b
  | Int128 -> Int128.equal a b
  | Uint128 -> Int128.Uint128.equal a b
  | Float -> Float.equal a b
  | Decimal -> Decimal.equal a b
  | String -> String.equal a b
  | Bytes_base64 -> Bytes.equal a b
  | Bytes_hex -> Bytes.equal a b
  | Enum ec -> Enum.Internal.equal_val ec a b
  | Custom { base; encode; equal = eq_opt; _ } -> (
      match eq_opt with
      | Some eq -> eq a b
      | None -> (
          match (encode a, encode b) with
          | Ok ba, Ok bb -> equal base ba bb
          | Error _, _ | _, Error _ -> false))

(** Encodes a scalar [v] directly into an owned mutable C {!Dom.t} node.
    @param witness Scalar witness.
    @param v Scalar value to encode.
    @return [Ok dom_node] or [Error e]. *)
let rec to_dom : type a. a t -> a -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result
    =
 fun witness v ->
  match witness with
  | Bool -> Dom.bool v
  | Int -> Dom.int v
  | Int32 -> Dom.int64 (Int64.of_int32 v)
  | Int64 -> Dom.int64 v
  | Uint64 -> Dom.uint64 v
  | Int128 -> Dom.int128 v
  | Uint128 -> Dom.uint128 v
  | Float -> Dom.float v
  | Decimal -> Dom.decimal v
  | String -> Dom.string v
  | Bytes_base64 -> Dom.string (encode_base64 v)
  | Bytes_hex -> Dom.string (encode_hex v)
  | Enum ec -> Enum.to_dom ec v
  | Custom { base; encode; _ } ->
      let* b = encode v in
      to_dom base b

(** Decodes a scalar value directly from a live C {!Dom.t} node.
    @param witness Scalar witness.
    @param dom Source DOM node.
    @return [Ok v] or [Error Type_mismatch] / [Error Numeric_overflow] / [Error Parse]. *)
let rec of_dom : type a own perm.
    a t -> (own, perm) Dom.t -> (a, Error.t) result =
 fun witness dom ->
  match witness with
  | Bool -> Dom.get_bool dom
  | Int -> Dom.get_int dom
  | Int32 ->
      let* i64 = Dom.get_int64 dom in
      int32_of_int64_checked i64
  | Int64 -> Dom.get_int64 dom
  | Uint64 -> Dom.get_uint64 dom
  | Int128 -> Dom.get_int128 dom
  | Uint128 -> Dom.get_uint128 dom
  | Float -> Dom.get_float dom
  | Decimal -> (
      let* k = Dom.get_kind dom in
      match k with
      | Dom.String ->
          let* s = Dom.get_string dom in
          Decimal.of_string s
      | Dom.Number -> Dom.get_decimal dom
      | Dom.Null | Dom.Bool | Dom.Array | Dom.Object ->
          fail Error.Type_mismatch "Expected JSON number or decimal string")
  | String -> Dom.get_string dom
  | Bytes_base64 ->
      let* s = Dom.get_string dom in
      decode_base64 s
  | Bytes_hex ->
      let* s = Dom.get_string dom in
      decode_hex s
  | Enum ec -> Enum.of_dom ec dom
  | Custom { base; decode; _ } ->
      let* b = of_dom base dom in
      decode b

(** Encodes a scalar [v] into a pure {!Json_value.t} AST node.
    @param witness Scalar witness.
    @param v Scalar value to encode.
    @return [Ok json_val] or [Error e]. *)
let rec to_json_value : type a. a t -> a -> (Json_value.t, Error.t) result =
 fun witness v ->
  match witness with
  | Bool -> Ok (Json_value.bool v)
  | Int -> Ok (Json_value.int v)
  | Int32 -> Ok (Json_value.int64 (Int64.of_int32 v))
  | Int64 -> Ok (Json_value.int64 v)
  | Uint64 -> Ok (Json_value.uint64 v)
  | Int128 -> Ok (Json_value.int128 v)
  | Uint128 -> Ok (Json_value.uint128 v)
  | Float -> Json_value.float v
  | Decimal -> Json_value.decimal v
  | String -> Ok (Json_value.string v)
  | Bytes_base64 -> Ok (Json_value.string (encode_base64 v))
  | Bytes_hex -> Ok (Json_value.string (encode_hex v))
  | Enum ec -> Enum.to_json_value ec v
  | Custom { base; encode; _ } ->
      let* b = encode v in
      to_json_value base b

(** Decodes a scalar value from a pure {!Json_value.t} AST node.
    @param witness Scalar witness.
    @param jv Source JSON AST node.
    @return [Ok v] or [Error e]. *)
let rec of_json_value : type a. a t -> Json_value.t -> (a, Error.t) result =
 fun witness jv ->
  match witness with
  | Bool -> Json_value.as_bool jv
  | Int -> Json_value.as_int jv
  | Int32 ->
      let* i64 = Json_value.as_int64 jv in
      int32_of_int64_checked i64
  | Int64 -> Json_value.as_int64 jv
  | Uint64 ->
      let* num = Json_value.as_number jv in
      Number.to_uint64 num
  | Int128 ->
      let* num = Json_value.as_number jv in
      Number.to_int128 num
  | Uint128 ->
      let* num = Json_value.as_number jv in
      Number.to_uint128 num
  | Float -> Json_value.as_float jv
  | Decimal -> (
      match jv with
      | Json_value.String s -> Decimal.of_string s
      | Json_value.Number num -> Number.to_decimal num
      | Json_value.Null | Json_value.Bool _ | Json_value.Array _
      | Json_value.Object _ ->
          fail Error.Type_mismatch "Expected JSON number or decimal string")
  | String -> Json_value.as_string jv
  | Bytes_base64 ->
      let* s = Json_value.as_string jv in
      decode_base64 s
  | Bytes_hex ->
      let* s = Json_value.as_string jv in
      decode_hex s
  | Enum ec -> Enum.of_json_value ec jv
  | Custom { base; decode; _ } ->
      let* b = of_json_value base jv in
      decode b

(** Formats a scalar [v] as a flat wire string (for form-urlencoded, query params, and PostgreSQL array elements).
    @param witness Scalar witness.
    @param v Scalar value to format.
    @return [Ok wire_str] or [Error e]. *)
let rec to_wire_string : type a. a t -> a -> (string, Error.t) result =
 fun witness v ->
  match witness with
  | Bool -> Ok (if v then "true" else "false")
  | Int -> Ok (Int.to_string v)
  | Int32 -> Ok (Int32.to_string v)
  | Int64 -> Ok (Int64.to_string v)
  | Uint64 -> Ok (Int128.Uint64.to_string v)
  | Int128 -> Ok (Int128.to_string v)
  | Uint128 -> Ok (Int128.Uint128.to_string v)
  | Float ->
      let* num = Number.of_float v in
      Number.to_lexeme num
  | Decimal ->
      if v.Decimal.is_nan then
        fail Error.Numeric_overflow "Cannot serialize NaN decimal to wire"
      else Ok (Decimal.to_string v)
  | String -> Ok v
  | Bytes_base64 -> Ok (encode_base64 v)
  | Bytes_hex -> Ok (encode_hex v)
  | Enum ec -> Enum.to_string ec v
  | Custom { base; encode; _ } ->
      let* b = encode v in
      to_wire_string base b

(** Parses a signed 64-bit integer from trimmed decimal digits.
    @param s Input string.
    @return [Ok i64] or [Error Parse] / [Error Numeric_overflow]. *)
let parse_int64_wire s =
  let trimmed = String.trim s in
  if String.equal trimmed "" then fail Error.Parse "Empty integer wire string"
  else
    let* i128 = Int128.of_string trimmed in
    Int128.to_int64 i128

(** Parses a scalar value from a flat wire string.
    @param witness Scalar witness.
    @param s Input wire string.
    @return [Ok v] or [Error Parse] / [Error Numeric_overflow] / [Error Unknown_variant]. *)
let rec of_wire_string : type a. a t -> string -> (a, Error.t) result =
 fun witness s ->
  match witness with
  | Bool -> (
      match String.lowercase_ascii (String.trim s) with
      | "true" | "1" | "t" -> Ok true
      | "false" | "0" | "f" -> Ok false
      | _ -> fail Error.Parse (Printf.sprintf "Invalid boolean literal '%s'" s))
  | Int ->
      let* i64 = parse_int64_wire s in
      if
        Int64.compare i64 (Int64.of_int Int.min_int) < 0
        || Int64.compare i64 (Int64.of_int Int.max_int) > 0
      then fail Error.Numeric_overflow "Integer out of platform int range"
      else Ok (Int64.to_int i64)
  | Int32 ->
      let* i64 = parse_int64_wire s in
      int32_of_int64_checked i64
  | Int64 -> parse_int64_wire s
  | Uint64 -> Int128.Uint64.of_string (String.trim s)
  | Int128 -> Int128.of_string (String.trim s)
  | Uint128 -> Int128.Uint128.of_string (String.trim s)
  | Float -> (
      let trimmed = String.trim s in
      match float_of_string_opt trimmed with
      | None -> fail Error.Parse (Printf.sprintf "Invalid float literal '%s'" s)
      | Some f ->
          if Float.is_finite f then Ok f
          else fail Error.Numeric_overflow "Non-finite float literal rejected")
  | Decimal -> Decimal.of_string (String.trim s)
  | String -> Ok s
  | Bytes_base64 -> decode_base64 s
  | Bytes_hex -> decode_hex s
  | Enum ec -> Enum.of_string ec s
  | Custom { base; decode; _ } ->
      let* b = of_wire_string base s in
      decode b

(** Extracts a numeric [float] approximation of [v] when [witness] is numeric (for `min`/`max` constraint checking).
    @param witness Scalar witness.
    @param v Scalar value.
    @return [Some float_val] for numeric witnesses, or [None] for non-numeric scalars. *)
let rec numeric_value : type a. a t -> a -> float option =
 fun witness v ->
  match witness with
  | Int -> Some (Float.of_int v)
  | Int32 -> Some (Int32.to_float v)
  | Int64 -> Some (Int64.to_float v)
  | Uint64 -> Some (float_of_string (Int128.Uint64.to_string v))
  | Int128 -> Some (float_of_string (Int128.to_string v))
  | Uint128 -> Some (float_of_string (Int128.Uint128.to_string v))
  | Float -> Some v
  | Decimal -> Some (Decimal.to_float v)
  | Bool | String | Bytes_base64 | Bytes_hex | Enum _ -> None
  | Custom { base; encode; _ } -> (
      match encode v with Ok b -> numeric_value base b | Error _ -> None)

(** Extracts a byte/character length of [v] when [witness] is string- or byte-backed (for `min_len`/`max_len` checks).
    @param witness Scalar witness.
    @param v Scalar value.
    @return [Some len] for string/bytes witnesses, or [None] otherwise. *)
let rec length_value : type a. a t -> a -> int option =
 fun witness v ->
  match witness with
  | String -> Some (String.length v)
  | Bytes_base64 -> Some (Bytes.length v)
  | Bytes_hex -> Some (Bytes.length v)
  | Bool | Int | Int32 | Int64 | Uint64 | Int128 | Uint128 | Float | Decimal
  | Enum _ ->
      None
  | Custom { base; encode; _ } -> (
      match encode v with Ok b -> length_value base b | Error _ -> None)

(** Produces the Draft 2020-12 JSON Schema property list for [witness].
    @param witness Scalar witness.
    @return Association list of JSON Schema keywords. *)
let rec schema_props : type a. a t -> (string * Json_value.t) list =
 fun witness ->
  let jstr = Json_value.string in
  let jint = Json_value.int in
  let jarr = Json_value.array in
  match witness with
  | Bool -> [ ("type", jstr "boolean") ]
  | Int -> [ ("type", jstr "integer") ]
  | Int32 -> [ ("type", jstr "integer"); ("format", jstr "int32") ]
  | Int64 -> [ ("type", jstr "integer"); ("format", jstr "int64") ]
  | Uint64 ->
      [ ("type", jstr "integer"); ("format", jstr "uint64"); ("minimum", jint 0) ]
  | Int128 -> [ ("type", jstr "integer"); ("format", jstr "int128") ]
  | Uint128 ->
      [
        ("type", jstr "integer");
        ("format", jstr "uint128");
        ("minimum", jint 0);
      ]
  | Float -> [ ("type", jstr "number"); ("format", jstr "double") ]
  | Decimal -> [ ("type", jstr "number"); ("format", jstr "decimal") ]
  | String -> [ ("type", jstr "string") ]
  | Bytes_base64 ->
      [ ("type", jstr "string"); ("contentEncoding", jstr "base64") ]
  | Bytes_hex -> [ ("type", jstr "string"); ("format", jstr "hex") ]
  | Enum ec ->
      [ ("type", jstr "string"); ("enum", jarr (List.map jstr (Enum.wire_names ec))) ]
  | Custom { name; base; _ } -> ("title", jstr name) :: schema_props base

(** Emits a Draft 2020-12 / OpenAPI 3.2 JSON Schema object for [witness].
    @param witness Scalar witness.
    @return JSON Schema AST describing the wire type and format of [witness]. *)
let to_json_schema witness = Json_value.object_ (schema_props witness)
