(** JSON Schema Draft 2020-12 and OpenAPI 3.2 compiled validator. *)

open Result_syntax

(** Opaque handle to a validated, immutable JSON Schema DOM document. *)
type t = {
  dom : (Dom.owned, Dom.ro) Dom.t;  (** Owned read-only C DOM root handle. *)
}

(** Compiles a JSON Schema from a live {!Dom.t} node (deep-copying into an owned read-only handle).
    @param dom JSON object or boolean schema DOM node.
    @return [Ok schema] or [Error Type_mismatch] if neither object nor boolean. *)
let of_dom (dom : ('own, 'perm) Dom.t) : (t, Error.t) result =
  let* k = Dom.get_kind dom in
  match k with
  | Dom.Object | Dom.Bool ->
      let+ copied = Dom.deep_copy dom in
      { dom = Dom.read_only copied }
  | Dom.Null | Dom.Number | Dom.String | Dom.Array ->
      Error
        (Error.make Error.Type_mismatch
           "JSON Schema root must be a JSON object or boolean")

(** Compiles a JSON Schema from a pure {!Json_value.t} AST.
    @param jv JSON object or boolean schema AST.
    @return [Ok schema] or [Error Type_mismatch] / [Error e]. *)
let of_json_value (jv : Json_value.t) : (t, Error.t) result =
  match jv with
  | Json_value.Object _ | Json_value.Bool _ ->
      let+ rw_dom = Dom.of_json_value jv in
      { dom = Dom.read_only rw_dom }
  | Json_value.Null | Json_value.Number _ | Json_value.String _
  | Json_value.Array _ ->
      Error
        (Error.make Error.Type_mismatch
           "JSON Schema root must be a JSON object or boolean")

(** Parses and compiles a JSON Schema from a UTF-8 JSON / JSONC string.
    @param options Optional parser configuration.
    @param schema_json JSON Schema text.
    @return [Ok schema] or [Error Parse] / [Error Type_mismatch]. *)
let of_string ?(options : Parse_options.t = Parse_options.strict)
    (schema_json : string) : (t, Error.t) result =
  let* parsed = Dom.parse_string ~options schema_json in
  let* k = Dom.get_kind parsed in
  match k with
  | Dom.Object | Dom.Bool -> Ok { dom = Dom.read_only parsed }
  | Dom.Null | Dom.Number | Dom.String | Dom.Array ->
      let _ = Dom.close parsed in
      Error
        (Error.make Error.Type_mismatch
           "JSON Schema root must be a JSON object or boolean")

(** Explicitly releases the underlying C DOM handle of [schema].
    @param schema Compiled schema handle.
    @return [Ok ()] or [Error e]. *)
let close (schema : t) : (unit, Error.t) result = Dom.close schema.dom

(** Checks whether [schema] still wraps an open C handle.
    @param schema Compiled schema handle.
    @return [true] when live, [false] after {!close}. *)
let is_valid (schema : t) : bool = Dom.is_valid schema.dom

(** Exposes a read-only {!Dom.t} view of the compiled schema document.
    @param schema Compiled schema handle.
    @return Read-only owned DOM handle. *)
let as_dom (schema : t) : (Dom.owned, Dom.ro) Dom.t = schema.dom

(** Validates a live JSON instance {!Dom.t} against [schema] via `cdd_json_validate`.
    @param schema Compiled JSON Schema handle.
    @param instance Candidate JSON instance DOM node.
    @return [Ok ()] if valid, or [Error Schema_validation] / [Error Closed_handle]. *)
let validate_dom (schema : t) (instance : ('own, 'perm) Dom.t) :
    (unit, Error.t) result =
  Error.lift_ffi ~detail:"JSON Schema validation failed"
    (Raw_ffi.ocaml_serde_schema_validate
       (Dom.Internal.raw_node schema.dom)
       (Dom.Internal.raw_node instance))

(** Validates a pure {!Json_value.t} against [schema].
    @param schema Compiled JSON Schema handle.
    @param instance Candidate JSON value.
    @return [Ok ()] if valid, or [Error Schema_validation] / [Error e]. *)
let validate_value (schema : t) (instance : Json_value.t) :
    (unit, Error.t) result =
  let* dom = Dom.of_json_value instance in
  protect
    ~finally:(fun () -> Dom.close dom)
    (fun () -> validate_dom schema dom)

(** Parses and validates a UTF-8 JSON string against [schema].
    @param options Optional parser configuration.
    @param schema Compiled JSON Schema handle.
    @param json_text Candidate JSON string.
    @return [Ok ()] if valid, or [Error Parse] / [Error Schema_validation]. *)
let validate_string ?(options : Parse_options.t = Parse_options.strict)
    (schema : t) (json_text : string) : (unit, Error.t) result =
  let* dom = Dom.parse_string ~options json_text in
  protect
    ~finally:(fun () -> Dom.close dom)
    (fun () -> validate_dom schema dom)
