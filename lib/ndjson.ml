(** Newline-Delimited JSON (NDJSON / JSON Lines) bidirectional codec and lazy sequences. *)

open Result_syntax

(** Rejects embedded NUL bytes before passing C strings to NUL-terminated NDJSON FFI entrypoints.
    @param s Input string.
    @return [Ok ()] or [Error Invalid_argument] if [s] contains ['\x00']. *)
let check_no_nul (s : string) : (unit, Error.t) result =
  if String.contains s '\x00' then
    Error
      (Error.make Error.Invalid_argument
         "NDJSON text contains embedded NUL byte; use Dom.parse per slice")
  else Ok ()

(** Parses a single NDJSON line (ignoring trailing [\r]/[\n]) into an owned mutable {!Dom.t}.
    @param line Single NDJSON record text.
    @return [Ok node] or [Error Parse] / [Error Invalid_argument]. *)
let parse_line_dom (line : string) : ((Dom.owned, Dom.rw) Dom.t, Error.t) result
    =
  let* () = check_no_nul line in
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_ndjson_parse_line line) in
  Dom.Internal.wrap_owned_rw raw

(** Parses a single NDJSON line into a pure {!Json_value.t}.
    @param line Single NDJSON record text.
    @return [Ok value] or [Error Parse] / [Error e]. *)
let parse_line_value (line : string) : (Json_value.t, Error.t) result =
  let* dom = parse_line_dom line in
  protect
    ~finally:(fun () -> Dom.close dom)
    (fun () -> Dom.to_json_value dom)

(** Parses a multi-line NDJSON payload (skipping blank lines) into an owned JSON array {!Dom.t}.
    @param ndjson_text Multi-line NDJSON payload.
    @return [Ok arr_dom] or [Error Parse] / [Error e]. *)
let parse_all_dom (ndjson_text : string) :
    ((Dom.owned, Dom.rw) Dom.t, Error.t) result =
  let* () = check_no_nul ndjson_text in
  let+ raw =
    Error.lift_ffi (Raw_ffi.ocaml_serde_ndjson_parse_all ndjson_text)
  in
  Dom.Internal.wrap_owned_rw raw

(** Parses a multi-line NDJSON payload into a list of pure {!Json_value.t} records.
    @param ndjson_text Multi-line NDJSON payload.
    @return [Ok values] or [Error Parse] / [Error e]. *)
let parse_values (ndjson_text : string) : (Json_value.t list, Error.t) result =
  let* arr_dom = parse_all_dom ndjson_text in
  protect
    ~finally:(fun () -> Dom.close arr_dom)
    (fun () ->
      let* jv = Dom.to_json_value arr_dom in
      Json_value.as_list jv)

(** Checks whether [s] contains only ASCII whitespace characters.
    @param s Line string to inspect.
    @return [true] when empty or whitespace-only. *)
let is_blank_line (s : string) : bool =
  let len = String.length s in
  let rec loop i =
    if i >= len then true
    else
      match s.[i] with
      | ' ' | '\t' | '\r' -> loop (i + 1)
      | _ -> false
  in
  loop 0

(** Lazily decodes a multi-line NDJSON string line-by-line as an OCaml 5.5 [Seq.t].
    @param options Optional per-line parser options (defaults to {!Parse_options.strict}).
    @param ndjson_text Multi-line NDJSON payload.
    @return Lazy sequence yielding [Ok value] or [Error e] for each non-blank line. *)
let to_seq ?(options : Parse_options.t = Parse_options.strict)
    (ndjson_text : string) : (Json_value.t, Error.t) result Seq.t =
  let lines = String.split_on_char '\n' ndjson_text in
  lines |> List.to_seq
  |> Seq.filter (fun line -> not (is_blank_line line))
  |> Seq.map (fun line ->
         let* dom = Dom.parse_string ~options line in
         protect
           ~finally:(fun () -> Dom.close dom)
           (fun () -> Dom.to_json_value dom))

(** Serializes a JSON array {!Dom.t} into a [\n]-delimited NDJSON string.
    @param arr_dom JSON array DOM node of records.
    @return [Ok ndjson_str] or [Error Type_mismatch] / [Error e]. *)
let serialize_dom (arr_dom : ('own, 'perm) Dom.t) : (string, Error.t) result =
  Error.lift_ffi
    (Raw_ffi.ocaml_serde_ndjson_serialize (Dom.Internal.raw_node arr_dom))

(** Serializes a list of pure {!Json_value.t} records into a [\n]-delimited NDJSON string.
    @param values Ordered list of JSON values.
    @return [Ok ndjson_str] or [Error e]. *)
let serialize_values (values : Json_value.t list) : (string, Error.t) result =
  let* arr_dom = Dom.of_json_value (Json_value.Array values) in
  protect
    ~finally:(fun () -> Dom.close arr_dom)
    (fun () -> serialize_dom arr_dom)
