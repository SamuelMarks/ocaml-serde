(** Drop-in `Json_runtime` implementation for `../cdd-ocaml` `Codec_gen` (`runtime_module = "Ocaml_serde.Runtime"`), accelerated by `cdd-c` FFI. *)

(** `cdd-ocaml`-compatible RFC 8259 JSON AST representation. *)
type json =
  | Null  (** JSON [null] literal. *)
  | Bool of bool  (** JSON boolean literal. *)
  | Int of int  (** Exact platform integer JSON number. *)
  | Float of float  (** Floating-point JSON number. *)
  | String of string  (** UTF-8 JSON string. *)
  | Array of json list  (** Ordered JSON array. *)
  | Object of (string * json) list  (** Ordered JSON object association list. *)

(** `cdd-ocaml`-compatible structured JSON decoding error. *)
type decode_error =
  | Type_mismatch of {
      path : string list;  (** Forward JSON key/index breadcrumb path. *)
      expected : string;  (** Expected JSON/OCaml type description. *)
      actual : string;  (** Actual JSON value kind encountered. *)
    }  (** JSON value type did not match expected field type. *)
  | Missing_field of {
      path : string list;  (** Object breadcrumb path where field was absent. *)
      field : string;  (** Missing required JSON property key. *)
    }  (** Required JSON object property was omitted. *)
  | Invalid_json of {
      line : int;  (** 1-based line number of syntax error. *)
      col : int;  (** 1-based column number of syntax error. *)
      message : string;  (** Lexical or grammar error message. *)
    }  (** Malformed RFC 8259 JSON text. *)

(** Formats a {!decode_error} into a human-readable diagnostic message.
    @param err Decode error value.
    @return Formatted diagnostic string. *)
val decode_error_to_string : decode_error -> string

(** Converts a {!decode_error} into the unified SDK {!Error.t}.
    @param err Runtime decode error.
    @return Equivalent {!Error.t} value. *)
val to_serde_error : decode_error -> Error.t

(** Converts a {!json} AST into the lossless SDK {!Json_value.t} AST.
    @param j Runtime JSON value.
    @return Equivalent {!Json_value.t} (mapping non-finite floats to [0.0]). *)
val to_json_value : json -> Json_value.t

(** Converts a lossless {!Json_value.t} AST into a `cdd-ocaml` {!json} AST.
    @param jv SDK JSON value.
    @return Equivalent {!json} AST. *)
val of_json_value : Json_value.t -> json

(** Parses an RFC 8259 JSON string into a {!json} AST via `cdd-c` FFI.
    @param input Raw UTF-8 JSON string.
    @return [Ok json] or [Error (Invalid_json _)]. *)
val parse_string : string -> (json, decode_error) result

(** Serializes a {!json} AST into compact or pretty-printed RFC 8259 text via `cdd-c` FFI.
    @param pretty Whether to indent nested arrays and objects (defaults to [false]).
    @param value JSON value to serialize.
    @return Valid RFC 8259 JSON string. *)
val to_string : ?pretty:bool -> json -> string

(** Extracts the association list from a JSON [Object] or returns [Type_mismatch].
    @param rev_path Reversed JSON path breadcrumbs.
    @param value Candidate JSON value.
    @return [Ok fields] or [Error (Type_mismatch _)]. *)
val expect_object :
  string list -> json -> ((string * json) list, decode_error) result

(** Looks up a named property inside a JSON object association list.
    @param key Exact JSON property name.
    @param fields Association list of object properties.
    @return [Some field_json] if present, else [None]. *)
val find_field : string -> (string * json) list -> json option

(** Decodes a JSON boolean value.
    @param rev_path Reversed JSON path breadcrumbs.
    @param value Candidate JSON value.
    @return [Ok b] or [Error (Type_mismatch _)]. *)
val decode_bool : string list -> json -> (bool, decode_error) result

(** Decodes a JSON integer value.
    @param rev_path Reversed JSON path breadcrumbs.
    @param value Candidate JSON value.
    @return [Ok n] or [Error (Type_mismatch _)]. *)
val decode_int : string list -> json -> (int, decode_error) result

(** Decodes a JSON number ([Float] or [Int]) as an OCaml [float].
    @param rev_path Reversed JSON path breadcrumbs.
    @param value Candidate JSON value.
    @return [Ok f] or [Error (Type_mismatch _)]. *)
val decode_float : string list -> json -> (float, decode_error) result

(** Decodes a JSON string value.
    @param rev_path Reversed JSON path breadcrumbs.
    @param value Candidate JSON value.
    @return [Ok s] or [Error (Type_mismatch _)]. *)
val decode_string : string list -> json -> (string, decode_error) result

(** Decodes a nullable JSON value using [item_dec] when non-[Null].
    @param item_dec Element decoder invoked on non-null values.
    @param rev_path Reversed JSON path breadcrumbs.
    @param value Candidate JSON value.
    @return [Ok None] on [Null], [Ok (Some v)] on success, or [Error e]. *)
val decode_nullable :
  (string list -> json -> ('a, decode_error) result) ->
  string list ->
  json ->
  ('a option, decode_error) result

(** Decodes a JSON [Array] by applying [item_dec] with indexed path breadcrumbs.
    @param item_dec Element decoder.
    @param rev_path Reversed JSON path breadcrumbs.
    @param value Candidate JSON value.
    @return [Ok list] or [Error e]. *)
val decode_list :
  (string list -> json -> ('a, decode_error) result) ->
  string list ->
  json ->
  ('a list, decode_error) result
