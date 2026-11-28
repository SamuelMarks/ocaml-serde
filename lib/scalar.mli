(** Unified GADT scalar witness across JSON, form-urlencoded, and 5-dialect SQL serde. *)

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
val bool : bool t

(** Platform signed [int] scalar witness constant. *)
val int : int t

(** Signed 32-bit [int32] scalar witness constant. *)
val int32 : int32 t

(** Signed 64-bit [int64] scalar witness constant. *)
val int64 : int64 t

(** Unsigned 64-bit {!Int128.Uint64.t} scalar witness constant. *)
val uint64 : Int128.Uint64.t t

(** Signed 128-bit {!Int128.t} scalar witness constant. *)
val int128 : Int128.t t

(** Unsigned 128-bit {!Int128.Uint128.t} scalar witness constant. *)
val uint128 : Int128.Uint128.t t

(** Finite IEEE-754 [float] scalar witness constant. *)
val float : float t

(** Exact 38-digit {!Decimal.t} scalar witness constant. *)
val decimal : Decimal.t t

(** UTF-8 [string] scalar witness constant. *)
val string : string t

(** RFC 4648 Base64-encoded [bytes] scalar witness constant. *)
val bytes_base64 : bytes t

(** Hexadecimal-encoded [bytes] scalar witness constant. *)
val bytes_hex : bytes t

(** Lifts a sealed {!Enum.t} codec into a scalar witness.
    @param codec Sealed enum codec.
    @return Enum scalar witness. *)
val enum : 'e Enum.t -> 'e t

(** Constructs a refined or isomorphic custom scalar witness over [base].
    @param equal Optional equality predicate on ['a] (defaults to comparing encoded ['b] values).
    @param name Logical scalar name for diagnostics and schema generation.
    @param base Underlying wire scalar witness.
    @param decode Fallible decoder from ['b] to ['a].
    @param encode Fallible encoder from ['a] to ['b].
    @param () Trailing unit argument.
    @return Custom scalar witness for ['a]. *)
val custom :
  ?equal:('a -> 'a -> bool) ->
  name:string ->
  base:'b t ->
  decode:('b -> ('a, Error.t) result) ->
  encode:('a -> ('b, Error.t) result) ->
  unit ->
  'a t

(** Encodes [bytes] to standard RFC 4648 Base64 text.
    @param data Raw byte buffer.
    @return Base64-encoded ASCII string. *)
val encode_base64 : bytes -> string

(** Decodes standard RFC 4648 Base64 text into [bytes].
    @param s Base64-encoded string (ignoring ASCII whitespace).
    @return [Ok decoded_bytes] or [Error Parse]. *)
val decode_base64 : string -> (bytes, Error.t) result

(** Encodes [bytes] to lowercase hexadecimal text.
    @param data Raw byte buffer.
    @return Lowercase hex string of length [2 * Bytes.length data]. *)
val encode_hex : bytes -> string

(** Decodes hexadecimal text (upper or lowercase, optional ["0x"] / ["\\x"] prefix) into [bytes].
    @param s Hexadecimal input string.
    @return [Ok decoded_bytes] or [Error Parse]. *)
val decode_hex : string -> (bytes, Error.t) result

(** Returns a human-readable type name for [witness].
    @param witness Scalar witness.
    @return Descriptive scalar type name. *)
val type_name : 'a t -> string

(** Tests value equality of two scalars of type ['a] described by [witness].
    @param witness Scalar witness.
    @param a First scalar value.
    @param b Second scalar value.
    @return [true] if equal. *)
val equal : 'a t -> 'a -> 'a -> bool

(** Encodes a scalar [v] directly into an owned mutable C {!Dom.t} node.
    @param witness Scalar witness.
    @param v Scalar value to encode.
    @return [Ok dom_node] or [Error e]. *)
val to_dom : 'a t -> 'a -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Decodes a scalar value directly from a live C {!Dom.t} node.
    @param witness Scalar witness.
    @param dom Source DOM node.
    @return [Ok v] or [Error Type_mismatch] / [Error Numeric_overflow] / [Error Parse]. *)
val of_dom : 'a t -> ('own, 'perm) Dom.t -> ('a, Error.t) result

(** Encodes a scalar [v] into a pure {!Json_value.t} AST node.
    @param witness Scalar witness.
    @param v Scalar value to encode.
    @return [Ok json_val] or [Error e]. *)
val to_json_value : 'a t -> 'a -> (Json_value.t, Error.t) result

(** Decodes a scalar value from a pure {!Json_value.t} AST node.
    @param witness Scalar witness.
    @param jv Source JSON AST node.
    @return [Ok v] or [Error e]. *)
val of_json_value : 'a t -> Json_value.t -> ('a, Error.t) result

(** Formats a scalar [v] as a flat wire string (for form-urlencoded, query params, and PostgreSQL array elements).
    @param witness Scalar witness.
    @param v Scalar value to format.
    @return [Ok wire_str] or [Error e]. *)
val to_wire_string : 'a t -> 'a -> (string, Error.t) result

(** Parses a scalar value from a flat wire string.
    @param witness Scalar witness.
    @param s Input wire string.
    @return [Ok v] or [Error Parse] / [Error Numeric_overflow] / [Error Unknown_variant]. *)
val of_wire_string : 'a t -> string -> ('a, Error.t) result

(** Extracts a numeric [float] approximation of [v] when [witness] is numeric (for `min`/`max` constraint checking).
    @param witness Scalar witness.
    @param v Scalar value.
    @return [Some float_val] for numeric witnesses, or [None] for non-numeric scalars. *)
val numeric_value : 'a t -> 'a -> float option

(** Extracts a byte/character length of [v] when [witness] is string- or byte-backed (for `min_len`/`max_len` checks).
    @param witness Scalar witness.
    @param v Scalar value.
    @return [Some len] for string/bytes witnesses, or [None] otherwise. *)
val length_value : 'a t -> 'a -> int option

(** Emits a Draft 2020-12 / OpenAPI 3.2 JSON Schema object for [witness].
    @param witness Scalar witness.
    @return JSON Schema AST describing the wire type and format of [witness]. *)
val to_json_schema : 'a t -> Json_value.t
