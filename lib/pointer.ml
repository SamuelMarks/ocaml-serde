(** Validated RFC 6901 JSON Pointer compilation, escaping, lookup, and mutation. *)

open Result_syntax

(** Validated RFC 6901 JSON Pointer ([""] for root or ["/seg1/seg2"]). *)
type t = {
  raw : string;  (** Normalized RFC 6901 pointer string without leading ['#']. *)
}

(** Empty RFC 6901 pointer ([""]) referencing the document root. *)
let root : t = { raw = "" }

(** Escapes a single reference token per RFC 6901 (['~' -> "~0"], ['/' -> "~1"]).
    @param token Unescaped property name or array index token.
    @return [Ok escaped_token] or [Error]. *)
let escape_token (token : string) : (string, Error.t) result =
  Error.lift_ffi (Raw_ffi.ocaml_serde_pointer_escape token)

(** Unescapes a single RFC 6901 reference token (["~1" -> "/"], ["~0" -> "~"]).
    @param escaped Escaped reference token.
    @return [Ok raw_token] or [Error Parse] on malformed ['~'] escape. *)
let unescape_token (escaped : string) : (string, Error.t) result =
  Error.lift_ffi (Raw_ffi.ocaml_serde_pointer_unescape escaped)

(** Validates and compiles an RFC 6901 JSON Pointer string ([""], ["/a/0"], or ["#/a/0"]).
    @param s JSON Pointer string.
    @return [Ok ptr] or [Error Parse] / [Invalid_argument]. *)
let of_string (s : string) : (t, Error.t) result =
  let body =
    if String.starts_with ~prefix:"#" s then
      String.sub s 1 (String.length s - 1)
    else s
  in
  if String.equal body "" then Ok root
  else if not (Char.equal body.[0] '/') then
    Error
      (Error.make Error.Invalid_argument
         ("RFC 6901 JSON Pointer must be empty or start with `/`: " ^ s))
  else
    let rest = String.sub body 1 (String.length body - 1) in
    let raw_segs = String.split_on_char '/' rest in
    let* _validated = map_list unescape_token raw_segs in
    Ok { raw = body }

(** Constructs a {!t} by escaping and joining unescaped reference [tokens].
    @param tokens Ordered unescaped path segments.
    @return [Ok ptr] or [Error]. *)
let of_tokens (tokens : string list) : (t, Error.t) result =
  match tokens with
  | [] -> Ok root
  | _ :: _ ->
      let+ esc = map_list escape_token tokens in
      { raw = "/" ^ String.concat "/" esc }

(** Decodes {!t} into its ordered list of unescaped reference tokens.
    @param ptr Validated JSON Pointer.
    @return [Ok tokens] ([] for {!root}) or [Error]. *)
let to_tokens (ptr : t) : (string list, Error.t) result =
  if String.equal ptr.raw "" then Ok []
  else
    let rest = String.sub ptr.raw 1 (String.length ptr.raw - 1) in
    map_list unescape_token (String.split_on_char '/' rest)

(** Returns the canonical RFC 6901 string form ([""] or ["/a/b"]).
    @param ptr Validated JSON Pointer.
    @return Canonical pointer string. *)
let to_string (ptr : t) : string = ptr.raw

(** Evaluates [ptr] against [dom], returning a ref-counted borrowed child handle.
    @param dom Root DOM handle.
    @param ptr JSON Pointer.
    @return [Ok matched_dom] or [Error Not_found]. *)
let get_dom (dom : ('own, 'perm) Dom.t) (ptr : t) :
    ((Dom.borrowed, 'perm) Dom.t, Error.t) result =
  let+ child_raw =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_pointer_get (Dom.Internal.raw_node dom) ptr.raw)
  in
  Dom.Internal.wrap_borrowed child_raw

(** Evaluates [ptr] against [dom], returning [Ok None] when absent.
    @param dom Root DOM handle.
    @param ptr JSON Pointer.
    @return [Ok (Some matched_dom)], [Ok None], or [Error]. *)
let get_dom_opt (dom : ('own, 'perm) Dom.t) (ptr : t) :
    ((Dom.borrowed, 'perm) Dom.t option, Error.t) result =
  match get_dom dom ptr with
  | Ok ch -> Ok (Some ch)
  | Error e ->
      if Error.code_equal e.Error.code Error.Not_found then Ok None else Error e

(** Sets or inserts a deep copy of [value] at non-root [ptr] inside mutable [dom].
    @param dom Mutable [rw] root DOM handle.
    @param ptr Non-empty JSON Pointer.
    @param value Value DOM node to copy and store.
    @return [Ok ()] or [Error]. *)
let set_dom (dom : ('own, Dom.rw) Dom.t) (ptr : t) (value : ('o2, 'p2) Dom.t) :
    (unit, Error.t) result =
  Error.lift_ffi
    (Raw_ffi.ocaml_serde_pointer_set
       (Dom.Internal.raw_node dom)
       ptr.raw
       (Dom.Internal.raw_node value))

(** Removes the target of non-root [ptr] from mutable [dom].
    @param dom Mutable [rw] root DOM handle.
    @param ptr Non-empty JSON Pointer.
    @return [Ok ()] or [Error Not_found]. *)
let remove_dom (dom : ('own, Dom.rw) Dom.t) (ptr : t) : (unit, Error.t) result =
  Error.lift_ffi
    (Raw_ffi.ocaml_serde_pointer_remove (Dom.Internal.raw_node dom) ptr.raw)

(** Evaluates [ptr] against a pure {!Json_value.t}.
    @param doc Source JSON value.
    @param ptr JSON Pointer.
    @return [Ok matched_value] or [Error Not_found]. *)
let get_value (doc : Json_value.t) (ptr : t) : (Json_value.t, Error.t) result =
  let* root_dom = Dom.of_json_value doc in
  protect
    ~finally:(fun () -> Dom.close root_dom)
    (fun () ->
      let* ch = get_dom root_dom ptr in
      protect
        ~finally:(fun () -> Dom.close ch)
        (fun () -> Dom.to_json_value ch))

(** Returns a new {!Json_value.t} with [value] set at [ptr] (replacing root when [ptr = root]).
    @param doc Source JSON value.
    @param ptr JSON Pointer.
    @param value Value to store.
    @return [Ok updated_doc] or [Error]. *)
let set_value (doc : Json_value.t) (ptr : t) (value : Json_value.t) :
    (Json_value.t, Error.t) result =
  if String.equal ptr.raw "" then Ok value
  else
    let* root_dom = Dom.of_json_value doc in
    protect
      ~finally:(fun () -> Dom.close root_dom)
      (fun () ->
        let* val_dom = Dom.of_json_value value in
        let* () =
          protect
            ~finally:(fun () -> Dom.close val_dom)
            (fun () -> set_dom root_dom ptr val_dom)
        in
        Dom.to_json_value root_dom)

(** Returns a new {!Json_value.t} with the target at non-root [ptr] removed.
    @param doc Source JSON value.
    @param ptr Non-empty JSON Pointer.
    @return [Ok updated_doc] or [Error Not_found]. *)
let remove_value (doc : Json_value.t) (ptr : t) : (Json_value.t, Error.t) result
    =
  let* root_dom = Dom.of_json_value doc in
  protect
    ~finally:(fun () -> Dom.close root_dom)
    (fun () ->
      let* () = remove_dom root_dom ptr in
      Dom.to_json_value root_dom)

(** Tests equality of two JSON Pointers.
    @param a First pointer.
    @param b Second pointer.
    @return [true] when canonical strings match. *)
let equal (a : t) (b : t) : bool = String.equal a.raw b.raw

(** Pretty-prints {!t} onto [fmt].
    @param fmt Destination formatter.
    @param ptr JSON Pointer.
    @return [()]. *)
let pp (fmt : Format.formatter) (ptr : t) : unit =
  Format.pp_print_string fmt ptr.raw
