(** OCaml 5.5 Algebraic Effects ([Effect.Deep]) for non-blocking streaming JSON/NDJSON serde, ambient SQL execution, schema [$ref] resolution, and telemetry. *)

open Result_syntax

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

(** Safely emits a {!Serde_telemetry} event, ignoring [Effect.Unhandled] when no telemetry collector is active.
    @param ev Telemetry event record.
    @return [()]. *)
let emit_telemetry ev =
  try Effect.perform (Serde_telemetry ev) with Effect.Unhandled _ -> ()

(** Incrementally parses a JSON document by performing {!Read_chunk} until EOF and emitting {!Serde_telemetry}.
    @param () Unit argument.
    @return [Ok root_dom] or [Error e]. *)
let stream_parse_json () =
  let* ps = Push_parser.create () in
  let bytes_fed = ref 0 in
  let rec pump () =
    match Effect.perform Read_chunk with
    | None -> Push_parser.finish_dom ps
    | Some chunk ->
        bytes_fed := !bytes_fed + Payload.length chunk;
        let* () = Push_parser.feed_payload ps chunk in
        pump ()
  in
  let res = pump () in
  let _ = Push_parser.close ps in
  emit_telemetry
    {
      axis = "json";
      op = "stream_parse_json";
      items = !bytes_fed;
      elapsed_ns = 0L;
    };
  res

(** Encodes a sequence of ['r] records as NDJSON lines by performing {!Write_chunk} for each line.
    @param schema Record or union schema.
    @param items Lazy sequence of records to stream.
    @return [Ok count_written] or first [Error e]. *)
let stream_encode_ndjson schema items =
  let rec loop seq count =
    match seq () with
    | Seq.Nil ->
        emit_telemetry
          {
            axis = "record";
            op = "stream_encode_ndjson";
            items = count;
            elapsed_ns = 0L;
          };
        Ok count
    | Seq.Cons (item, rest) ->
        let* line = Record.to_json_string schema item in
        let* () = Effect.perform (Write_chunk (line ^ "\n")) in
        loop rest (count + 1)
  in
  loop items 0

(** Performs {!Exec_sql_query} in the ambient effect context and hydrates the resulting rowset via [shape].
    @param params Optional positional bind parameters (defaults to [[||]]).
    @param shape Target SQL hydration shape.
    @param sql Parameterized SQL query string.
    @return [Ok hydrated] or [Error e]. *)
let query_ambient ?(params = [||]) shape sql =
  let* rs = Effect.perform (Exec_sql_query { sql; params }) in
  let n_rows = Array.length rs.Sql_value.Rowset.rows in
  emit_telemetry
    { axis = "sql"; op = "query_ambient"; items = n_rows; elapsed_ns = 0L };
  Sql.hydrate shape rs

(** Synthesizes a single-row [INSERT] for [v] and performs {!Exec_sql_query} in the ambient effect context.
    @param table_name Optional table name override.
    @param dialect Target SQL dialect.
    @param schema Object record schema.
    @param v Record instance to insert.
    @return [Ok returned_rowset] or [Error e]. *)
let exec_insert_ambient ?table_name ~dialect schema v =
  let* q = Sql_dml.insert_one_sql ?table_name ~dialect schema v in
  let* rs =
    Effect.perform
      (Exec_sql_query { sql = q.Sql_dml.sql; params = q.Sql_dml.params })
  in
  emit_telemetry
    { axis = "sql"; op = "exec_insert_ambient"; items = 1; elapsed_ns = 0L };
  Ok rs

(** Resolves an external JSON Schema [$ref] URI via {!Resolve_schema_ref} and parses the returned JSON document.
    @param uri Target [$ref] URI string.
    @return [Ok schema_ast] or [Error e]. *)
let resolve_ref_ambient uri =
  let* raw = Effect.perform (Resolve_schema_ref uri) in
  Json_value.of_string ~source:uri raw

(** Installs an [Effect.Deep] handler serving {!Read_chunk} from an ordered list of string chunks.
    @param chunks Ordered list of UTF-8 input chunks.
    @param body Effectful computation to execute.
    @return Result of [body ()]. *)
let with_string_stream chunks body =
  let cursor = ref chunks in
  Effect.Deep.try_with body ()
    {
      Effect.Deep.effc =
        (fun (type a) (eff : a Effect.t) ->
          match eff with
          | Read_chunk ->
              Some
                (fun (k : (a, _) Effect.Deep.continuation) ->
                  match !cursor with
                  | [] -> Effect.Deep.continue k None
                  | hd :: tl ->
                      cursor := tl;
                      Effect.Deep.continue k (Some (Payload.of_string hd)))
          | _ -> None);
    }

(** Installs an [Effect.Deep] handler capturing all {!Write_chunk} emissions into an in-memory [Buffer.t] and returning [(result, concatenated_output)].
    @param body Effectful computation to execute.
    @return Pair [(body_result, accumulated_string)]. *)
let with_buffer_sink body =
  let buf = Buffer.create 128 in
  let res =
    Effect.Deep.try_with body ()
      {
        Effect.Deep.effc =
          (fun (type a) (eff : a Effect.t) ->
            match eff with
            | Write_chunk s ->
                Some
                  (fun (k : (a, _) Effect.Deep.continuation) ->
                    Buffer.add_string buf s;
                    Effect.Deep.continue k (Ok ()))
            | _ -> None);
      }
  in
  (res, Buffer.contents buf)

(** Installs an [Effect.Deep] handler delegating {!Exec_sql_query} to [exec_fn].
    @param exec_fn Callback executing a {!sql_request}.
    @param body Effectful computation to execute.
    @return Result of [body ()]. *)
let with_sql_executor
    (exec_fn : sql_request -> (Sql_value.rowset, Error.t) result) body =
  Effect.Deep.try_with body ()
    {
      Effect.Deep.effc =
        (fun (type a) (eff : a Effect.t) ->
          match eff with
          | Exec_sql_query req ->
              Some
                (fun (k : (a, _) Effect.Deep.continuation) ->
                  Effect.Deep.continue k (exec_fn req))
          | _ -> None);
    }

(** Installs an [Effect.Deep] mock SQL handler returning [mock_rowset] and recording all executed {!sql_request}s.
    @param mock_rowset Canned SQL rowset returned for each query.
    @param body Effectful computation to execute.
    @return Pair [(body_result, recorded_requests)]. *)
let with_mock_sql_rows mock_rowset body =
  let log = ref [] in
  let res =
    with_sql_executor
      (fun req ->
        log := req :: !log;
        Ok mock_rowset)
      body
  in
  (res, List.rev !log)

(** Installs an [Effect.Deep] handler resolving {!Resolve_schema_ref} against an in-memory [(uri * json_str) list] catalog.
    @param catalog Association list of [(uri, schema_json_text)].
    @param body Effectful computation to execute.
    @return Result of [body ()]. *)
let with_ref_resolver catalog body =
  Effect.Deep.try_with body ()
    {
      Effect.Deep.effc =
        (fun (type a) (eff : a Effect.t) ->
          match eff with
          | Resolve_schema_ref uri ->
              Some
                (fun (k : (a, _) Effect.Deep.continuation) ->
                  let reply =
                    match List.assoc_opt uri catalog with
                    | Some doc -> Ok doc
                    | None ->
                        Error
                          (Error.make Error.Not_found
                             (Printf.sprintf "Schema $ref '%s' not found" uri))
                  in
                  Effect.Deep.continue k reply)
          | _ -> None);
    }

(** Installs an [Effect.Deep] handler collecting all {!Serde_telemetry} events emitted during [body ()].
    @param body Effectful computation to execute.
    @return Pair [(body_result, collected_events)]. *)
let with_telemetry body =
  let events = ref [] in
  let res =
    Effect.Deep.try_with body ()
      {
        Effect.Deep.effc =
          (fun (type a) (eff : a Effect.t) ->
            match eff with
            | Serde_telemetry ev ->
                Some
                  (fun (k : (a, _) Effect.Deep.continuation) ->
                    events := ev :: !events;
                    Effect.Deep.continue k ())
            | _ -> None);
      }
  in
  (res, List.rev !events)
