(** RFC 9535 JSONPath query compilation and evaluation over DOM and pure JSON ASTs. *)

(** Validated RFC 9535 JSONPath expression starting with ['$']. *)
type t

(** Validates an RFC 9535 JSONPath query expression string.
    @param expr Query string starting with ['$'] (e.g. ["$.store.book[*].author"]).
    @return [Ok query] or [Error Parse] / [Not_supported]. *)
val compile : string -> (t, Error.t) result

(** Returns the raw JSONPath expression string.
    @param q Compiled JSONPath query.
    @return Expression string. *)
val to_string : t -> string

(** Evaluates [q] against [dom], returning a newly allocated owned JSON array DOM node of matches.
    @param dom Root DOM handle.
    @param q Compiled JSONPath query.
    @return [Ok nodelist_array_dom] or [Error]. *)
val query_dom :
  ('own, 'perm) Dom.t -> t -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Evaluates [q] against a pure {!Json_value.t}, returning the ordered list of matched values.
    @param doc Root JSON value.
    @param q Compiled JSONPath query.
    @return [Ok matches] or [Error]. *)
val query_values : Json_value.t -> t -> (Json_value.t list, Error.t) result

(** Parses [json_str] and evaluates [expr_str] in one step.
    @param options Optional parser profile (defaults to {!Parse_options.strict}).
    @param expr_str RFC 9535 JSONPath expression string.
    @param json_str Input JSON text.
    @return [Ok matches] or [Error]. *)
val eval_string :
  ?options:Parse_options.t ->
  string ->
  string ->
  (Json_value.t list, Error.t) result

(** Tests equality of two compiled JSONPath expressions.
    @param a First query.
    @param b Second query.
    @return [true] when expression strings match. *)
val equal : t -> t -> bool

(** Pretty-prints {!t} onto [fmt].
    @param fmt Destination formatter.
    @param q JSONPath query.
    @return [()]. *)
val pp : Format.formatter -> t -> unit
