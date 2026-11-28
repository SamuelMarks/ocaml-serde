(** Newline-Delimited JSON (NDJSON / JSON Lines) bidirectional codec and lazy sequences. *)

(** Parses a single NDJSON line (ignoring trailing [\r]/[\n]) into an owned mutable {!Dom.t}.
    @param line Single NDJSON record text.
    @return [Ok node] or [Error Parse] / [Error Invalid_argument]. *)
val parse_line_dom : string -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Parses a single NDJSON line into a pure {!Json_value.t}.
    @param line Single NDJSON record text.
    @return [Ok value] or [Error Parse] / [Error e]. *)
val parse_line_value : string -> (Json_value.t, Error.t) result

(** Parses a multi-line NDJSON payload (skipping blank lines) into an owned JSON array {!Dom.t}.
    @param ndjson_text Multi-line NDJSON payload.
    @return [Ok arr_dom] or [Error Parse] / [Error e]. *)
val parse_all_dom : string -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Parses a multi-line NDJSON payload into a list of pure {!Json_value.t} records.
    @param ndjson_text Multi-line NDJSON payload.
    @return [Ok values] or [Error Parse] / [Error e]. *)
val parse_values : string -> (Json_value.t list, Error.t) result

(** Lazily decodes a multi-line NDJSON string line-by-line as an OCaml 5.5 [Seq.t].
    @param options Optional per-line parser options (defaults to {!Parse_options.strict}).
    @param ndjson_text Multi-line NDJSON payload.
    @return Lazy sequence yielding [Ok value] or [Error e] for each non-blank line. *)
val to_seq :
  ?options:Parse_options.t -> string -> (Json_value.t, Error.t) result Seq.t

(** Serializes a JSON array {!Dom.t} into a [\n]-delimited NDJSON string.
    @param arr_dom JSON array DOM node of records.
    @return [Ok ndjson_str] or [Error Type_mismatch] / [Error e]. *)
val serialize_dom : ('own, 'perm) Dom.t -> (string, Error.t) result

(** Serializes a list of pure {!Json_value.t} records into a [\n]-delimited NDJSON string.
    @param values Ordered list of JSON values.
    @return [Ok ndjson_str] or [Error e]. *)
val serialize_values : Json_value.t list -> (string, Error.t) result
