(** OCaml 5.5 Multicore [Domain] parallel JSON batch parsing, canonicalization, validation, Record serde, and SQL rowset hydration. *)

open Result_syntax

(** Maps pure/FFI worker [fn] concurrently over [inputs] using up to [domains] OCaml 5.5 multicore domains.
    @param domains Optional requested domain count.
    @param fn Per-element worker function.
    @param inputs Input array.
    @return Positional output array in exact input order. *)
let parallel_map ?domains fn inputs =
  let total = Array.length inputs in
  if Int.equal total 0 then [||]
  else
    let default_doms = Int.max 1 (Domain.recommended_domain_count ()) in
    let requested = Option.value ~default:default_doms domains in
    let n_workers = Int.min total (Int.max 1 requested) in
    if Int.equal n_workers 1 then Array.map fn inputs
    else
      let next_idx = Atomic.make 0 in
      let run_worker () =
        let local_pairs = ref [] in
        let rec grab () =
          let idx = Atomic.fetch_and_add next_idx 1 in
          if idx >= total then List.rev !local_pairs
          else (
            let res = fn inputs.(idx) in
            local_pairs := (idx, res) :: !local_pairs;
            grab ())
        in
        grab ()
      in
      let spawned =
        Array.init (n_workers - 1) (fun _ -> Domain.spawn run_worker)
      in
      let main_pairs = run_worker () in
      let worker_lists =
        Array.to_list (Array.map Domain.join spawned)
      in
      let all_pairs =
        List.sort
          (fun (i, _) (j, _) -> Int.compare i j)
          (main_pairs @ List.concat worker_lists)
      in
      Array.of_list (List.map snd all_pairs)

(** Parses an array of JSON {!Payload.t} slices concurrently across OCaml 5.5 multicore domains.
    @param domains Optional worker domain count (defaults to [Domain.recommended_domain_count ()]).
    @param options Optional parser profile (defaults to {!Parse_options.strict}).
    @param payloads Input array of JSON byte/string/bigstring slices.
    @return Positional array of [(Json_value.t, Error.t) result] values. *)
let parse_json_batch ?domains ?options payloads =
  parallel_map ?domains (fun p -> Json_value.of_payload ?options p) payloads

(** Validates an array of JSON {!Payload.t} slices concurrently against a Draft 2020-12 / OpenAPI 3.2 [schema].
    @param domains Optional worker domain count.
    @param schema Draft 2020-12 / OpenAPI 3.2 JSON Schema AST.
    @param payloads Input array of JSON byte slices.
    @return Positional array of [(bool, Error.t) result] outcomes ([Ok true] valid, [Ok false] schema mismatch, [Error e] malformed JSON/schema). *)
let validate_json_batch ?domains ~schema payloads =
  parallel_map ?domains
    (fun p ->
      let* compiled = Json_schema.of_json_value schema in
      let res =
        let* inst_dom = Dom.parse p in
        let v_res = Json_schema.validate_dom compiled inst_dom in
        let _ = Dom.close inst_dom in
        Ok (Result.is_ok v_res)
      in
      let _ = Json_schema.close compiled in
      res)
    payloads

(** Canonicalizes an array of JSON {!Payload.t} slices concurrently into RFC 8785 JCS strings.
    @param domains Optional worker domain count.
    @param payloads Input array of JSON byte slices.
    @return Positional array of RFC 8785 canonical JSON string results. *)
let canonicalize_json_batch ?domains payloads =
  parallel_map ?domains
    (fun p ->
      let* dom = Dom.parse p in
      let res = Dom.to_string ~canonical:true dom in
      let _ = Dom.close dom in
      res)
    payloads

(** Decodes an array of JSON {!Payload.t} slices concurrently into ['r] records across multicore domains.
    @param domains Optional worker domain count.
    @param options Optional parser profile.
    @param schema Target record or union schema.
    @param payloads Input array of JSON slices.
    @return Positional array of [('r, Error.t) result] values. *)
let decode_records_parallel ?domains ?options schema payloads =
  parallel_map ?domains
    (fun p ->
      let* dom = Dom.parse ?options p in
      let res = Record.of_dom schema dom in
      let _ = Dom.close dom in
      res)
    payloads

(** Serializes an array of ['r] records concurrently into UTF-8 JSON strings across multicore domains.
    @param domains Optional worker domain count.
    @param pretty Pretty-print when [true] (defaults to [false]).
    @param canonical Emit RFC 8785 JCS canonical JSON when [true] (defaults to [false]).
    @param schema Source record or union schema.
    @param items Input array of records.
    @return Positional array of serialized JSON string results. *)
let encode_records_parallel ?domains ?pretty ?canonical schema items =
  parallel_map ?domains
    (fun v -> Record.to_json_string ?pretty ?canonical schema v)
    items

(** Hydrates an array of SQL rowset chunks concurrently across OCaml 5.5 domains and concatenates the hydrated ['r array] in chunk order.
    @param domains Optional worker domain count.
    @param schema Target object record schema.
    @param chunks Array of SQL rowset partitions.
    @return [Ok concatenated_records] or the first [Error e]. *)
let hydrate_sql_chunks_parallel ?domains schema chunks =
  let shape = Sql.Shape.record_array schema in
  let chunk_results =
    parallel_map ?domains (fun rs -> Sql.hydrate shape rs) chunks
  in
  let+ arrays = Result_syntax.map_array (fun r -> r) chunk_results in
  Array.concat (Array.to_list arrays)
