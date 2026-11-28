(** OCaml 5.5 Algebraic Effects ([Effect.Deep]) for non-blocking streaming JSON/NDJSON serde, ambient SQL execution, schema [$ref] resolution, and telemetry. *)

(** Parameterized SQL query request payload performed via {!Exec_sql_query}. *)
type sql_request = {
  sql : string;  (** Parameterized SQL statement string. *)
  params : Sql_value.cell array;  (** Positional bind parameter cells. *)
}

(** Structured telemetry observation performed via {!Serde_telemetry}. *)
type telemetry_event = {
  axis : string;  (** Serde axis identifier (["json"], ["record"], ["sql"]). *)
  op : string;  (** Operation label. *)
  items : int;  (** Number of items or bytes processed. *)
  elapsed_ns : int64;  (** Observed elapsed duration in nanoseconds. *)
}

(** Extensible OCaml 5.5 algebraic effect constructors for [Ocaml_serde]. *)
type _ Effect.t +=
  | Read_chunk : Payload.t option Effect.t  (** Pulls the next input chunk ([None] on EOF). *)
  | Write_chunk : string -> (unit, Error.t) result Effect.t  (** Pushes an encoded wire chunk downstream. *)
  | Exec_sql_query : sql_request -> (Sql_value.rowset, Error.t) result Effect.t  (** Executes a parameterized SQL query against an ambient DB handler. *)
  | Resolve_schema_ref : string -> (string, Error.t) result Effect.t  (** Resolves an external JSON Schema [$ref] URI into raw JSON text. *)
  | Serde_telemetry : telemetry_event -> unit Effect.t  (** Emits a non-intrusive telemetry event if a handler is installed. *)

(** Incrementally parses a JSON document by performing {!Read_chunk} until EOF and emitting {!Serde_telemetry}.
    @param () Unit argument.
    @return [Ok root_dom] or [Error e]. *)
val stream_parse_json :
  unit -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Encodes a sequence of ['r] records as NDJSON lines by performing {!Write_chunk} for each line.
    @param schema Record or union schema.
    @param items Lazy sequence of records to stream.
    @return [Ok count_written] or first [Error e]. *)
val stream_encode_ndjson :
  'r Record.schema -> 'r Seq.t -> (int, Error.t) result

(** Performs {!Exec_sql_query} in the ambient effect context and hydrates the resulting rowset via [shape].
    @param params Optional positional bind parameters (defaults to [[||]]).
    @param shape Target SQL hydration shape.
    @param sql Parameterized SQL query string.
    @return [Ok hydrated] or [Error e]. *)
val query_ambient :
  ?params:Sql_value.cell array ->
  ('a, 'card) Sql.Shape.t ->
  string ->
  ('a, Error.t) result

(** Synthesizes a single-row [INSERT] for [v] and performs {!Exec_sql_query} in the ambient effect context.
    @param table_name Optional table name override.
    @param dialect Target SQL dialect.
    @param schema Object record schema.
    @param v Record instance to insert.
    @return [Ok returned_rowset] or [Error e]. *)
val exec_insert_ambient :
  ?table_name:string ->
  dialect:Sql_dialect.t ->
  'r Record.schema ->
  'r ->
  (Sql_value.rowset, Error.t) result

(** Resolves an external JSON Schema [$ref] URI via {!Resolve_schema_ref} and parses the returned JSON document.
    @param uri Target [$ref] URI string.
    @return [Ok schema_ast] or [Error e]. *)
val resolve_ref_ambient : string -> (Json_value.t, Error.t) result

(** Installs an [Effect.Deep] handler serving {!Read_chunk} from an ordered list of string chunks.
    @param chunks Ordered list of UTF-8 input chunks.
    @param body Effectful computation to execute.
    @return Result of [body ()]. *)
val with_string_stream : string list -> (unit -> 'a) -> 'a

(** Installs an [Effect.Deep] handler capturing all {!Write_chunk} emissions into an in-memory [Buffer.t] and returning [(result, concatenated_output)].
    @param body Effectful computation to execute.
    @return Pair [(body_result, accumulated_string)]. *)
val with_buffer_sink : (unit -> 'a) -> 'a * string

(** Installs an [Effect.Deep] handler delegating {!Exec_sql_query} to [exec_fn].
    @param exec_fn Callback executing a {!sql_request}.
    @param body Effectful computation to execute.
    @return Result of [body ()]. *)
val with_sql_executor :
  (sql_request -> (Sql_value.rowset, Error.t) result) -> (unit -> 'a) -> 'a

(** Installs an [Effect.Deep] mock SQL handler returning [mock_rowset] and recording all executed {!sql_request}s.
    @param mock_rowset Canned SQL rowset returned for each query.
    @param body Effectful computation to execute.
    @return Pair [(body_result, recorded_requests)]. *)
val with_mock_sql_rows :
  Sql_value.rowset -> (unit -> 'a) -> 'a * sql_request list

(** Installs an [Effect.Deep] handler resolving {!Resolve_schema_ref} against an in-memory [(uri * json_str) list] catalog.
    @param catalog Association list of [(uri, schema_json_text)].
    @param body Effectful computation to execute.
    @return Result of [body ()]. *)
val with_ref_resolver : (string * string) list -> (unit -> 'a) -> 'a

(** Installs an [Effect.Deep] handler collecting all {!Serde_telemetry} events emitted during [body ()].
    @param body Effectful computation to execute.
    @return Pair [(body_result, collected_events)]. *)
val with_telemetry : (unit -> 'a) -> 'a * telemetry_event list
