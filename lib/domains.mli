(** OCaml 5.5 Multicore [Domain] parallel JSON batch parsing, canonicalization, validation, Record serde, and SQL rowset hydration. *)

(** Parses an array of JSON {!Payload.t} slices concurrently across OCaml 5.5 multicore domains.
    @param domains Optional worker domain count (defaults to [Domain.recommended_domain_count ()]).
    @param options Optional parser profile (defaults to {!Parse_options.strict}).
    @param payloads Input array of JSON byte/string/bigstring slices.
    @return Positional array of [(Json_value.t, Error.t) result] values. *)
val parse_json_batch :
  ?domains:int ->
  ?options:Parse_options.t ->
  Payload.t array ->
  (Json_value.t, Error.t) result array

(** Validates an array of JSON {!Payload.t} slices concurrently against a Draft 2020-12 / OpenAPI 3.2 [schema].
    @param domains Optional worker domain count.
    @param schema Draft 2020-12 / OpenAPI 3.2 JSON Schema AST.
    @param payloads Input array of JSON byte slices.
    @return Positional array of [(bool, Error.t) result] outcomes ([Ok true] valid, [Ok false] schema mismatch, [Error e] malformed JSON/schema). *)
val validate_json_batch :
  ?domains:int ->
  schema:Json_value.t ->
  Payload.t array ->
  (bool, Error.t) result array

(** Canonicalizes an array of JSON {!Payload.t} slices concurrently into RFC 8785 JCS strings.
    @param domains Optional worker domain count.
    @param payloads Input array of JSON byte slices.
    @return Positional array of RFC 8785 canonical JSON string results. *)
val canonicalize_json_batch :
  ?domains:int -> Payload.t array -> (string, Error.t) result array

(** Decodes an array of JSON {!Payload.t} slices concurrently into ['r] records across multicore domains.
    @param domains Optional worker domain count.
    @param options Optional parser profile.
    @param schema Target record or union schema.
    @param payloads Input array of JSON slices.
    @return Positional array of [('r, Error.t) result] values. *)
val decode_records_parallel :
  ?domains:int ->
  ?options:Parse_options.t ->
  'r Record.schema ->
  Payload.t array ->
  ('r, Error.t) result array

(** Serializes an array of ['r] records concurrently into UTF-8 JSON strings across multicore domains.
    @param domains Optional worker domain count.
    @param pretty Pretty-print when [true] (defaults to [false]).
    @param canonical Emit RFC 8785 JCS canonical JSON when [true] (defaults to [false]).
    @param schema Source record or union schema.
    @param items Input array of records.
    @return Positional array of serialized JSON string results. *)
val encode_records_parallel :
  ?domains:int ->
  ?pretty:bool ->
  ?canonical:bool ->
  'r Record.schema ->
  'r array ->
  (string, Error.t) result array

(** Hydrates an array of SQL rowset chunks concurrently across OCaml 5.5 domains and concatenates the hydrated ['r array] in chunk order.
    @param domains Optional worker domain count.
    @param schema Target object record schema.
    @param chunks Array of SQL rowset partitions.
    @return [Ok concatenated_records] or the first [Error e]. *)
val hydrate_sql_chunks_parallel :
  ?domains:int ->
  'r Record.schema ->
  Sql_value.rowset array ->
  ('r array, Error.t) result
