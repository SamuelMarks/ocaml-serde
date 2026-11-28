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

(** Returns the lowercase runtime tag name of [v] for error diagnostics.
    @param v Runtime JSON value.
    @return Kind label string. *)
let json_kind_name v =
  match v with
  | Null -> "null"
  | Bool _ -> "boolean"
  | Int _ -> "integer"
  | Float _ -> "number"
  | String _ -> "string"
  | Array _ -> "array"
  | Object _ -> "object"

(** Formats a {!decode_error} into a human-readable diagnostic message.
    @param err Decode error value.
    @return Formatted diagnostic string. *)
let decode_error_to_string err =
  let fmt_path p = "/" ^ String.concat "/" p in
  match err with
  | Type_mismatch { path; expected; actual } ->
      Printf.sprintf "Type mismatch at %s: expected %s, got %s" (fmt_path path)
        expected actual
  | Missing_field { path; field } ->
      Printf.sprintf "Missing required field '%s' at %s" field (fmt_path path)
  | Invalid_json { line; col; message } ->
      Printf.sprintf "Invalid JSON at %d:%d: %s" line col message

(** Converts a {!decode_error} into the unified SDK {!Error.t}.
    @param err Runtime decode error.
    @return Equivalent {!Error.t} value. *)
let to_serde_error err =
  match err with
  | Type_mismatch { path; _ } ->
      Error.make ~path Error.Type_mismatch (decode_error_to_string err)
  | Missing_field { path; field } ->
      Error.make ~path:(path @ [ field ]) ~column_or_field:field
        Error.Missing_field (decode_error_to_string err)
  | Invalid_json { line; col; message } ->
      let sp =
        { Span.source = "<json>"; line; column = col; byte_offset = 0 }
      in
      Error.make ~span:sp Error.Parse message

(** Converts a {!json} AST into the lossless SDK {!Json_value.t} AST.
    @param j Runtime JSON value.
    @return Equivalent {!Json_value.t} (mapping non-finite floats to [0.0]). *)
let rec to_json_value j =
  match j with
  | Null -> Json_value.Null
  | Bool b -> Json_value.Bool b
  | Int n -> Json_value.int n
  | Float f -> (
      match Json_value.float f with
      | Ok jv -> jv
      | Error _ -> Json_value.int 0)
  | String s -> Json_value.String s
  | Array xs -> Json_value.Array (List.map to_json_value xs)
  | Object kvs ->
      Json_value.Object (List.map (fun (k, v) -> (k, to_json_value v)) kvs)

(** Converts a lossless {!Json_value.t} AST into a `cdd-ocaml` {!json} AST.
    @param jv SDK JSON value.
    @return Equivalent {!json} AST. *)
let rec of_json_value jv =
  match jv with
  | Json_value.Null -> Null
  | Json_value.Bool b -> Bool b
  | Json_value.Number num -> (
      match Number.to_int num with
      | Ok n -> Int n
      | Error _ ->
          let f =
            match Number.to_float num with Ok fl -> fl | Error _ -> 0.0
          in
          Float f)
  | Json_value.String s -> String s
  | Json_value.Array xs -> Array (List.map of_json_value xs)
  | Json_value.Object kvs ->
      Object (List.map (fun (k, v) -> (k, of_json_value v)) kvs)

(** Parses an RFC 8259 JSON string into a {!json} AST via `cdd-c` FFI.
    @param input Raw UTF-8 JSON string.
    @return [Ok json] or [Error (Invalid_json _)]. *)
let parse_string input =
  match Json_value.of_string input with
  | Ok jv -> Ok (of_json_value jv)
  | Error e ->
      let line, col =
        match e.Error.span with
        | Some sp -> (sp.Span.line, sp.Span.column)
        | None -> (1, 1)
      in
      Error (Invalid_json { line; col; message = e.Error.message })

(** Serializes a {!json} AST into compact or pretty-printed RFC 8259 text via `cdd-c` FFI.
    @param pretty Whether to indent nested arrays and objects (defaults to [false]).
    @param value JSON value to serialize.
    @return Valid RFC 8259 JSON string. *)
let to_string ?(pretty = false) value =
  Result.value ~default:"null"
    (Json_value.to_string ~pretty (to_json_value value))

(** Extracts the association list from a JSON [Object] or returns [Type_mismatch].
    @param rev_path Reversed JSON path breadcrumbs.
    @param value Candidate JSON value.
    @return [Ok fields] or [Error (Type_mismatch _)]. *)
let expect_object rev_path value =
  match value with
  | Object kvs -> Ok kvs
  | Null | Bool _ | Int _ | Float _ | String _ | Array _ ->
      Error
        (Type_mismatch
           {
             path = List.rev rev_path;
             expected = "object";
             actual = json_kind_name value;
           })

(** Looks up a named property inside a JSON object association list.
    @param key Exact JSON property name.
    @param fields Association list of object properties.
    @return [Some field_json] if present, else [None]. *)
let find_field key fields = List.assoc_opt key fields

(** Decodes a JSON boolean value.
    @param rev_path Reversed JSON path breadcrumbs.
    @param value Candidate JSON value.
    @return [Ok b] or [Error (Type_mismatch _)]. *)
let decode_bool rev_path value =
  match value with
  | Bool b -> Ok b
  | Null | Int _ | Float _ | String _ | Array _ | Object _ ->
      Error
        (Type_mismatch
           {
             path = List.rev rev_path;
             expected = "boolean";
             actual = json_kind_name value;
           })

(** Decodes a JSON integer value.
    @param rev_path Reversed JSON path breadcrumbs.
    @param value Candidate JSON value.
    @return [Ok n] or [Error (Type_mismatch _)]. *)
let decode_int rev_path value =
  match value with
  | Int n -> Ok n
  | Float f
    when Float.is_integer f
         && f >= Float.of_int Int.min_int
         && f <= Float.of_int Int.max_int ->
      Ok (Int.of_float f)
  | Null | Bool _ | Float _ | String _ | Array _ | Object _ ->
      Error
        (Type_mismatch
           {
             path = List.rev rev_path;
             expected = "integer";
             actual = json_kind_name value;
           })

(** Decodes a JSON number ([Float] or [Int]) as an OCaml [float].
    @param rev_path Reversed JSON path breadcrumbs.
    @param value Candidate JSON value.
    @return [Ok f] or [Error (Type_mismatch _)]. *)
let decode_float rev_path value =
  match value with
  | Float f -> Ok f
  | Int n -> Ok (Float.of_int n)
  | Null | Bool _ | String _ | Array _ | Object _ ->
      Error
        (Type_mismatch
           {
             path = List.rev rev_path;
             expected = "number";
             actual = json_kind_name value;
           })

(** Decodes a JSON string value.
    @param rev_path Reversed JSON path breadcrumbs.
    @param value Candidate JSON value.
    @return [Ok s] or [Error (Type_mismatch _)]. *)
let decode_string rev_path value =
  match value with
  | String s -> Ok s
  | Null | Bool _ | Int _ | Float _ | Array _ | Object _ ->
      Error
        (Type_mismatch
           {
             path = List.rev rev_path;
             expected = "string";
             actual = json_kind_name value;
           })

(** Decodes a nullable JSON value using [item_dec] when non-[Null].
    @param item_dec Element decoder invoked on non-null values.
    @param rev_path Reversed JSON path breadcrumbs.
    @param value Candidate JSON value.
    @return [Ok None] on [Null], [Ok (Some v)] on success, or [Error e]. *)
let decode_nullable item_dec rev_path value =
  match value with
  | Null -> Ok None
  | Bool _ | Int _ | Float _ | String _ | Array _ | Object _ ->
      Result.map (fun x -> Some x) (item_dec rev_path value)

(** Decodes a JSON [Array] by applying [item_dec] with indexed path breadcrumbs.
    @param item_dec Element decoder.
    @param rev_path Reversed JSON path breadcrumbs.
    @param value Candidate JSON value.
    @return [Ok list] or [Error e]. *)
let decode_list item_dec rev_path value =
  match value with
  | Array items ->
      let rec loop idx xs acc =
        match xs with
        | [] -> Ok (List.rev acc)
        | x :: rest -> (
            let step_path = Printf.sprintf "[%d]" idx :: rev_path in
            match item_dec step_path x with
            | Error e -> Error e
            | Ok decoded -> loop (idx + 1) rest (decoded :: acc))
      in
      loop 0 items []
  | Null | Bool _ | Int _ | Float _ | String _ | Object _ ->
      Error
        (Type_mismatch
           {
             path = List.rev rev_path;
             expected = "array";
             actual = json_kind_name value;
           })
