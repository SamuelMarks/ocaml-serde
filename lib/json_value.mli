(** Pure immutable algebraic JSON syntax tree ([Json_value.t]). *)

(** Closed algebraic JSON AST preserving exact numeric subtypes and binary-safe strings. *)
type t =
  | Null  (** JSON [null] literal. *)
  | Bool of bool  (** JSON [true] or [false] boolean. *)
  | Number of Number.t  (** Lossless 64/128-bit, decimal, float, or raw-lexeme number. *)
  | String of string  (** Binary-safe UTF-8 string (preserving embedded NULs). *)
  | Array of t list  (** Ordered JSON array. *)
  | Object of (string * t) list  (** Insertion-ordered key-value JSON object. *)

(** JSON [null] value constant. *)
val null : t

(** Constructs a JSON boolean value.
    @param b Boolean payload.
    @return [Bool b]. *)
val bool : bool -> t

(** Constructs a JSON integer value from an OCaml [int].
    @param n Signed integer.
    @return [Number (Number.Int n)]. *)
val int : int -> t

(** Constructs a JSON integer value from an [int64].
    @param n Signed 64-bit integer.
    @return [Number (Number.Int64 n)]. *)
val int64 : int64 -> t

(** Constructs a JSON unsigned 64-bit integer value.
    @param u Unsigned 64-bit integer.
    @return [Number (Number.Uint64 u)]. *)
val uint64 : Int128.Uint64.t -> t

(** Constructs a JSON signed 128-bit integer value.
    @param v Signed 128-bit integer.
    @return [Number (Number.Int128 v)]. *)
val int128 : Int128.t -> t

(** Constructs a JSON unsigned 128-bit integer value.
    @param u Unsigned 128-bit integer.
    @return [Number (Number.Uint128 u)]. *)
val uint128 : Int128.Uint128.t -> t

(** Constructs a finite JSON floating-point value (rejecting [NaN]/[Infinity]).
    @param f Candidate float.
    @return [Ok (Number (Float f))] or [Error Numeric_overflow]. *)
val float : float -> (t, Error.t) result

(** Constructs an exact 38-digit decimal JSON number (rejecting [Decimal.nan]).
    @param d Decimal value.
    @return [Ok (Number (Decimal d))] or [Error Numeric_overflow]. *)
val decimal : Decimal.t -> (t, Error.t) result

(** Constructs a JSON string value.
    @param s String payload.
    @return [String s]. *)
val string : string -> t

(** Constructs a JSON array value.
    @param items Element list.
    @return [Array items]. *)
val array : t list -> t

(** Constructs a JSON object value.
    @param fields Association list of [(key, value)] pairs.
    @return [Object fields]. *)
val object_ : (string * t) list -> t

(** Returns the lowercase JSON type name of [v] (["null"], ["boolean"], ["number"], ["string"], ["array"], ["object"]).
    @param v JSON value.
    @return Type name string. *)
val kind_name : t -> string

(** Extracts a boolean from [v].
    @param v JSON value.
    @return [Ok b] or [Error Type_mismatch]. *)
val as_bool : t -> (bool, Error.t) result

(** Extracts a {!Number.t} from [v].
    @param v JSON value.
    @return [Ok n] or [Error Type_mismatch]. *)
val as_number : t -> (Number.t, Error.t) result

(** Extracts an OCaml [int] from [v].
    @param v JSON value.
    @return [Ok n] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
val as_int : t -> (int, Error.t) result

(** Extracts an [int64] from [v].
    @param v JSON value.
    @return [Ok n] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
val as_int64 : t -> (int64, Error.t) result

(** Extracts a finite [float] from [v].
    @param v JSON value.
    @return [Ok f] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
val as_float : t -> (float, Error.t) result

(** Extracts an exact {!Decimal.t} from [v].
    @param v JSON value.
    @return [Ok dec] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
val as_decimal : t -> (Decimal.t, Error.t) result

(** Extracts a [string] from [v].
    @param v JSON value.
    @return [Ok s] or [Error Type_mismatch]. *)
val as_string : t -> (string, Error.t) result

(** Extracts an array element list from [v].
    @param v JSON value.
    @return [Ok xs] or [Error Type_mismatch]. *)
val as_list : t -> (t list, Error.t) result

(** Extracts an object association list from [v].
    @param v JSON value.
    @return [Ok pairs] or [Error Type_mismatch]. *)
val as_assoc : t -> ((string * t) list, Error.t) result

(** Looks up an optional property [key] on a JSON object [v].
    @param key Property name.
    @param v JSON object value.
    @return [Ok (Some child)], [Ok None], or [Error Type_mismatch] if [v] is not an object. *)
val find_opt : string -> t -> (t option, Error.t) result

(** Looks up a required property [key] on a JSON object [v].
    @param key Property name.
    @param v JSON object value.
    @return [Ok child], [Error Missing_field], or [Error Type_mismatch]. *)
val find : string -> t -> (t, Error.t) result

(** Parses a {!Payload.t} byte slice into {!t} via [cdd-c].
    @param options Optional parser profile (defaults to {!Parse_options.strict}).
    @param source Optional source label for diagnostic spans.
    @param payload Input byte slice.
    @return [Ok value] or structured [Error]. *)
val of_payload :
  ?options:Parse_options.t ->
  ?source:string ->
  Payload.t ->
  (t, Error.t) result

(** Parses a UTF-8 JSON / JSONC string into {!t}.
    @param options Optional parser profile (defaults to {!Parse_options.strict}).
    @param source Optional source label.
    @param s Input JSON text.
    @return [Ok value] or structured [Error]. *)
val of_string :
  ?options:Parse_options.t -> ?source:string -> string -> (t, Error.t) result

(** Parses a JSON file directly from disk into {!t}.
    @param options Optional parser profile.
    @param path Filesystem path.
    @return [Ok value] or [Error Io] / [Error Parse]. *)
val of_file : ?options:Parse_options.t -> string -> (t, Error.t) result

(** Serializes {!t} to a UTF-8 JSON string (compact, pretty, or RFC 8785 JCS canonical).
    @param pretty Pretty-print when [true] (defaults to [false]).
    @param canonical Emit RFC 8785 JCS canonical JSON when [true] (defaults to [false]).
    @param v JSON value.
    @return [Ok json_text] or [Error]. *)
val to_string : ?pretty:bool -> ?canonical:bool -> t -> (string, Error.t) result

(** Tests structural equality of two {!t} trees.
    @param a First JSON value.
    @param b Second JSON value.
    @return [true] if structurally equal. *)
val equal : t -> t -> bool

(** Pretty-prints a {!t} tree onto a [Format.formatter].
    @param fmt Destination formatter.
    @param v JSON value.
    @return [()]. *)
val pp : Format.formatter -> t -> unit

(** Internal raw C FFI bridge helpers for {!Dom}. *)
module Internal : sig
  (** Materializes a live raw C DOM node into {!t} without closing [node].
      @param node Live raw FFI node handle.
      @return [Ok value] or [Error]. *)
  val of_raw_node : Raw_ffi.ocaml_serde_node -> (t, Error.t) result

  (** Allocates a fresh owned raw C DOM node from {!t}.
      @param v Source JSON value.
      @return [Ok raw_node] or [Error]. *)
  val to_raw_node : t -> (Raw_ffi.ocaml_serde_node, Error.t) result
end
