(** JSON Schema Draft 2020-12 and OpenAPI 3.2 compiled validator. *)

(** Opaque handle to a validated, immutable JSON Schema DOM document. *)
type t

(** Compiles a JSON Schema from a live {!Dom.t} node (deep-copying into an owned read-only handle).
    @param dom JSON object or boolean schema DOM node.
    @return [Ok schema] or [Error Type_mismatch] if neither object nor boolean. *)
val of_dom : ('own, 'perm) Dom.t -> (t, Error.t) result

(** Compiles a JSON Schema from a pure {!Json_value.t} AST.
    @param jv JSON object or boolean schema AST.
    @return [Ok schema] or [Error Type_mismatch] / [Error e]. *)
val of_json_value : Json_value.t -> (t, Error.t) result

(** Parses and compiles a JSON Schema from a UTF-8 JSON / JSONC string.
    @param options Optional parser configuration.
    @param schema_json JSON Schema text.
    @return [Ok schema] or [Error Parse] / [Error Type_mismatch]. *)
val of_string : ?options:Parse_options.t -> string -> (t, Error.t) result

(** Explicitly releases the underlying C DOM handle of [schema].
    @param schema Compiled schema handle.
    @return [Ok ()] or [Error e]. *)
val close : t -> (unit, Error.t) result

(** Checks whether [schema] still wraps an open C handle.
    @param schema Compiled schema handle.
    @return [true] when live, [false] after {!close}. *)
val is_valid : t -> bool

(** Exposes a read-only {!Dom.t} view of the compiled schema document.
    @param schema Compiled schema handle.
    @return Read-only owned DOM handle. *)
val as_dom : t -> (Dom.owned, Dom.ro) Dom.t

(** Validates a live JSON instance {!Dom.t} against [schema] via `cdd_json_validate`.
    @param schema Compiled JSON Schema handle.
    @param instance Candidate JSON instance DOM node.
    @return [Ok ()] if valid, or [Error Schema_validation] / [Error Closed_handle]. *)
val validate_dom : t -> ('own, 'perm) Dom.t -> (unit, Error.t) result

(** Validates a pure {!Json_value.t} against [schema].
    @param schema Compiled JSON Schema handle.
    @param instance Candidate JSON value.
    @return [Ok ()] if valid, or [Error Schema_validation] / [Error e]. *)
val validate_value : t -> Json_value.t -> (unit, Error.t) result

(** Parses and validates a UTF-8 JSON string against [schema].
    @param options Optional parser configuration.
    @param schema Compiled JSON Schema handle.
    @param json_text Candidate JSON string.
    @return [Ok ()] if valid, or [Error Parse] / [Error Schema_validation]. *)
val validate_string :
  ?options:Parse_options.t -> t -> string -> (unit, Error.t) result
