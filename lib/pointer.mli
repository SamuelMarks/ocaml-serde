(** Validated RFC 6901 JSON Pointer compilation, escaping, lookup, and mutation. *)

(** Validated RFC 6901 JSON Pointer ([""] for root or ["/seg1/seg2"]). *)
type t

(** Empty RFC 6901 pointer ([""]) referencing the document root. *)
val root : t

(** Escapes a single reference token per RFC 6901 (['~' -> "~0"], ['/' -> "~1"]).
    @param token Unescaped property name or array index token.
    @return [Ok escaped_token] or [Error]. *)
val escape_token : string -> (string, Error.t) result

(** Unescapes a single RFC 6901 reference token (["~1" -> "/"], ["~0" -> "~"]).
    @param escaped Escaped reference token.
    @return [Ok raw_token] or [Error Parse] on malformed ['~'] escape. *)
val unescape_token : string -> (string, Error.t) result

(** Validates and compiles an RFC 6901 JSON Pointer string ([""], ["/a/0"], or ["#/a/0"]).
    @param s JSON Pointer string.
    @return [Ok ptr] or [Error Parse] / [Invalid_argument]. *)
val of_string : string -> (t, Error.t) result

(** Constructs a {!t} by escaping and joining unescaped reference [tokens].
    @param tokens Ordered unescaped path segments.
    @return [Ok ptr] or [Error]. *)
val of_tokens : string list -> (t, Error.t) result

(** Decodes {!t} into its ordered list of unescaped reference tokens.
    @param ptr Validated JSON Pointer.
    @return [Ok tokens] ([] for {!root}) or [Error]. *)
val to_tokens : t -> (string list, Error.t) result

(** Returns the canonical RFC 6901 string form ([""] or ["/a/b"]).
    @param ptr Validated JSON Pointer.
    @return Canonical pointer string. *)
val to_string : t -> string

(** Evaluates [ptr] against [dom], returning a ref-counted borrowed child handle.
    @param dom Root DOM handle.
    @param ptr JSON Pointer.
    @return [Ok matched_dom] or [Error Not_found]. *)
val get_dom :
  ('own, 'perm) Dom.t -> t -> ((Dom.borrowed, 'perm) Dom.t, Error.t) result

(** Evaluates [ptr] against [dom], returning [Ok None] when absent.
    @param dom Root DOM handle.
    @param ptr JSON Pointer.
    @return [Ok (Some matched_dom)], [Ok None], or [Error]. *)
val get_dom_opt :
  ('own, 'perm) Dom.t ->
  t ->
  ((Dom.borrowed, 'perm) Dom.t option, Error.t) result

(** Sets or inserts a deep copy of [value] at non-root [ptr] inside mutable [dom].
    @param dom Mutable [rw] root DOM handle.
    @param ptr Non-empty JSON Pointer.
    @param value Value DOM node to copy and store.
    @return [Ok ()] or [Error]. *)
val set_dom :
  ('own, Dom.rw) Dom.t -> t -> ('o2, 'p2) Dom.t -> (unit, Error.t) result

(** Removes the target of non-root [ptr] from mutable [dom].
    @param dom Mutable [rw] root DOM handle.
    @param ptr Non-empty JSON Pointer.
    @return [Ok ()] or [Error Not_found]. *)
val remove_dom : ('own, Dom.rw) Dom.t -> t -> (unit, Error.t) result

(** Evaluates [ptr] against a pure {!Json_value.t}.
    @param doc Source JSON value.
    @param ptr JSON Pointer.
    @return [Ok matched_value] or [Error Not_found]. *)
val get_value : Json_value.t -> t -> (Json_value.t, Error.t) result

(** Returns a new {!Json_value.t} with [value] set at [ptr] (replacing root when [ptr = root]).
    @param doc Source JSON value.
    @param ptr JSON Pointer.
    @param value Value to store.
    @return [Ok updated_doc] or [Error]. *)
val set_value :
  Json_value.t -> t -> Json_value.t -> (Json_value.t, Error.t) result

(** Returns a new {!Json_value.t} with the target at non-root [ptr] removed.
    @param doc Source JSON value.
    @param ptr Non-empty JSON Pointer.
    @return [Ok updated_doc] or [Error Not_found]. *)
val remove_value : Json_value.t -> t -> (Json_value.t, Error.t) result

(** Tests equality of two JSON Pointers.
    @param a First pointer.
    @param b Second pointer.
    @return [true] when canonical strings match. *)
val equal : t -> t -> bool

(** Pretty-prints {!t} onto [fmt].
    @param fmt Destination formatter.
    @param ptr JSON Pointer.
    @return [()]. *)
val pp : Format.formatter -> t -> unit
