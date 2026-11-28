(** RFC 9535 JSONPath query compilation and evaluation over DOM and pure JSON ASTs. *)

open Result_syntax

(** Validated RFC 9535 JSONPath expression starting with ['$']. *)
type t = {
  expr : string;  (** Validated RFC 9535 query string. *)
}

(** Validates an RFC 9535 JSONPath query expression string.
    @param expr Query string starting with ['$'] (e.g. ["$.store.book[*].author"]).
    @return [Ok query] or [Error Parse] / [Not_supported]. *)
let compile (expr : string) : (t, Error.t) result =
  if Int.equal (String.length expr) 0 || not (Char.equal expr.[0] '$') then
    Error
      (Error.make Error.Parse
         ("RFC 9535 JSONPath expression must start with `$`: " ^ expr))
  else
    let* probe = Dom.null () in
    let* arr =
      protect
        ~finally:(fun () -> Dom.close probe)
        (fun () ->
          Error.lift_ffi
            (Raw_ffi.ocaml_serde_jsonpath_query
               (Dom.Internal.raw_node probe)
               expr))
    in
    let+ () = Error.lift_ffi (Raw_ffi.ocaml_serde_node_close arr) in
    { expr }

(** Returns the raw JSONPath expression string.
    @param q Compiled JSONPath query.
    @return Expression string. *)
let to_string (q : t) : string = q.expr

(** Evaluates [q] against [dom], returning a newly allocated owned JSON array DOM node of matches.
    @param dom Root DOM handle.
    @param q Compiled JSONPath query.
    @return [Ok nodelist_array_dom] or [Error]. *)
let query_dom (dom : ('own, 'perm) Dom.t) (q : t) :
    ((Dom.owned, Dom.rw) Dom.t, Error.t) result =
  let+ raw_arr =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_jsonpath_query (Dom.Internal.raw_node dom) q.expr)
  in
  Dom.Internal.wrap_owned_rw raw_arr

(** Evaluates [q] against a pure {!Json_value.t}, returning the ordered list of matched values.
    @param doc Root JSON value.
    @param q Compiled JSONPath query.
    @return [Ok matches] or [Error]. *)
let query_values (doc : Json_value.t) (q : t) :
    (Json_value.t list, Error.t) result =
  let* root_dom = Dom.of_json_value doc in
  protect
    ~finally:(fun () -> Dom.close root_dom)
    (fun () ->
      let* res_dom = query_dom root_dom q in
      let* res_jv =
        protect
          ~finally:(fun () -> Dom.close res_dom)
          (fun () -> Dom.to_json_value res_dom)
      in
      Json_value.as_list res_jv)

(** Parses [json_str] and evaluates [expr_str] in one step.
    @param options Optional parser profile (defaults to {!Parse_options.strict}).
    @param expr_str RFC 9535 JSONPath expression string.
    @param json_str Input JSON text.
    @return [Ok matches] or [Error]. *)
let eval_string ?(options : Parse_options.t = Parse_options.strict)
    (expr_str : string) (json_str : string) :
    (Json_value.t list, Error.t) result =
  let* q = compile expr_str in
  let* dom = Dom.parse_string ~options json_str in
  protect
    ~finally:(fun () -> Dom.close dom)
    (fun () ->
      let* res_dom = query_dom dom q in
      let* res_jv =
        protect
          ~finally:(fun () -> Dom.close res_dom)
          (fun () -> Dom.to_json_value res_dom)
      in
      Json_value.as_list res_jv)

(** Tests equality of two compiled JSONPath expressions.
    @param a First query.
    @param b Second query.
    @return [true] when expression strings match. *)
let equal (a : t) (b : t) : bool = String.equal a.expr b.expr

(** Pretty-prints {!t} onto [fmt].
    @param fmt Destination formatter.
    @param q JSONPath query.
    @return [()]. *)
let pp (fmt : Format.formatter) (q : t) : unit =
  Format.pp_print_string fmt q.expr
