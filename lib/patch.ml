(** RFC 7396 JSON Merge Patch and RFC 6902 JSON Patch diff and application. *)

open Result_syntax

(** Closed algebraic representation of an RFC 6902 JSON Patch operation. *)
type op =
  | Add of {
      path : string;  (** Target RFC 6901 JSON Pointer location. *)
      value : Json_value.t;  (** Value to insert or replace at [path]. *)
    }  (** RFC 6902 [add] operation. *)
  | Remove of {
      path : string;  (** Target RFC 6901 JSON Pointer location to remove. *)
    }  (** RFC 6902 [remove] operation. *)
  | Replace of {
      path : string;  (** Target RFC 6901 JSON Pointer location to replace. *)
      value : Json_value.t;  (** Replacement JSON value. *)
    }  (** RFC 6902 [replace] operation. *)
  | Move of {
      from : string;  (** Source RFC 6901 JSON Pointer location. *)
      path : string;  (** Destination RFC 6901 JSON Pointer location. *)
    }  (** RFC 6902 [move] operation. *)
  | Copy of {
      from : string;  (** Source RFC 6901 JSON Pointer location. *)
      path : string;  (** Destination RFC 6901 JSON Pointer location. *)
    }  (** RFC 6902 [copy] operation. *)
  | Test of {
      path : string;  (** Target RFC 6901 JSON Pointer location to assert. *)
      value : Json_value.t;  (** Expected JSON value at [path]. *)
    }  (** RFC 6902 [test] assertion operation. *)

(** Encodes a single RFC 6902 {!op} into a {!Json_value.t} object.
    @param operation Patch operation to encode.
    @return RFC 6902 JSON object representation. *)
let op_to_json_value (operation : op) : Json_value.t =
  match operation with
  | Add { path; value } ->
      Json_value.Object
        [
          ("op", Json_value.String "add");
          ("path", Json_value.String path);
          ("value", value);
        ]
  | Remove { path } ->
      Json_value.Object
        [ ("op", Json_value.String "remove"); ("path", Json_value.String path) ]
  | Replace { path; value } ->
      Json_value.Object
        [
          ("op", Json_value.String "replace");
          ("path", Json_value.String path);
          ("value", value);
        ]
  | Move { from; path } ->
      Json_value.Object
        [
          ("op", Json_value.String "move");
          ("from", Json_value.String from);
          ("path", Json_value.String path);
        ]
  | Copy { from; path } ->
      Json_value.Object
        [
          ("op", Json_value.String "copy");
          ("from", Json_value.String from);
          ("path", Json_value.String path);
        ]
  | Test { path; value } ->
      Json_value.Object
        [
          ("op", Json_value.String "test");
          ("path", Json_value.String path);
          ("value", value);
        ]

(** Extracts a required string field [key] from RFC 6902 operation object [jv].
    @param key Field name.
    @param jv JSON object value.
    @return [Ok str] or [Error Missing_field] / [Error Type_mismatch]. *)
let find_str_field (key : string) (jv : Json_value.t) : (string, Error.t) result
    =
  let* field_v = Json_value.find key jv in
  Result.map_error (Error.with_field key) (Json_value.as_string field_v)

(** Decodes a single RFC 6902 {!op} from a {!Json_value.t} object.
    @param jv JSON object encoding an RFC 6902 operation.
    @return [Ok op] or [Error Missing_field] / [Error Type_mismatch] / [Error Invalid_argument]. *)
let op_of_json_value (jv : Json_value.t) : (op, Error.t) result =
  let* op_kind = find_str_field "op" jv in
  let* path = find_str_field "path" jv in
  match op_kind with
  | "add" ->
      let+ value = Json_value.find "value" jv in
      Add { path; value }
  | "remove" -> Ok (Remove { path })
  | "replace" ->
      let+ value = Json_value.find "value" jv in
      Replace { path; value }
  | "move" ->
      let+ from = find_str_field "from" jv in
      Move { from; path }
  | "copy" ->
      let+ from = find_str_field "from" jv in
      Copy { from; path }
  | "test" ->
      let+ value = Json_value.find "value" jv in
      Test { path; value }
  | unknown ->
      Error
        (Error.make ~path:[ "op" ] Error.Invalid_argument
           ("Unknown RFC 6902 JSON Patch op: " ^ unknown))

(** Encodes a list of RFC 6902 operations into an owned JSON array {!Dom.t}.
    @param ops Ordered list of patch operations.
    @return [Ok arr_dom] or [Error e]. *)
let ops_to_dom (ops : op list) : ((Dom.owned, Dom.rw) Dom.t, Error.t) result =
  Dom.of_json_value (Json_value.Array (List.map op_to_json_value ops))

(** Decodes a list of RFC 6902 operations from a JSON array {!Dom.t}.
    @param dom JSON array DOM node of patch operations.
    @return [Ok ops] or [Error e]. *)
let ops_of_dom (dom : ('own, 'perm) Dom.t) : (op list, Error.t) result =
  let* jv = Dom.to_json_value dom in
  let* items = Json_value.as_list jv in
  let arr = Array.of_list items in
  let+ decoded =
    mapi_array (fun _idx item -> op_of_json_value item) arr
  in
  Array.to_list decoded

(** Applies an RFC 7396 JSON Merge Patch DOM node [patch] onto [target] without mutating [target].
    @param target Baseline document DOM node.
    @param patch Merge patch DOM node.
    @return [Ok patched_dom] or [Error e]. *)
let merge_patch_dom (target : ('o1, 'p1) Dom.t) (patch : ('o2, 'p2) Dom.t) :
    ((Dom.owned, Dom.rw) Dom.t, Error.t) result =
  let+ raw =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_merge_patch
         (Dom.Internal.raw_node target)
         (Dom.Internal.raw_node patch))
  in
  Dom.Internal.wrap_owned_rw raw

(** Applies an RFC 7396 JSON Merge Patch on pure {!Json_value.t} trees.
    @param target Baseline JSON value.
    @param patch Merge patch JSON value.
    @return [Ok patched_value] or [Error e]. *)
let merge_patch_value (target : Json_value.t) (patch : Json_value.t) :
    (Json_value.t, Error.t) result =
  let* t_dom = Dom.of_json_value target in
  protect
    ~finally:(fun () -> Dom.close t_dom)
    (fun () ->
      let* p_dom = Dom.of_json_value patch in
      protect
        ~finally:(fun () -> Dom.close p_dom)
        (fun () ->
          let* out_dom = merge_patch_dom t_dom p_dom in
          protect
            ~finally:(fun () -> Dom.close out_dom)
            (fun () -> Dom.to_json_value out_dom)))

(** Applies an RFC 7396 JSON Merge Patch over serialized JSON strings.
    @param pretty Pretty-print output when [true] (defaults to [false]).
    @param target_json Baseline JSON text.
    @param patch_json Merge patch JSON text.
    @return [Ok patched_json] or [Error e]. *)
let merge_patch_string ?(pretty : bool = false) (target_json : string)
    (patch_json : string) : (string, Error.t) result =
  let* t_dom = Dom.parse_string target_json in
  protect
    ~finally:(fun () -> Dom.close t_dom)
    (fun () ->
      let* p_dom = Dom.parse_string patch_json in
      protect
        ~finally:(fun () -> Dom.close p_dom)
        (fun () ->
          let* out_dom = merge_patch_dom t_dom p_dom in
          protect
            ~finally:(fun () -> Dom.close out_dom)
            (fun () -> Dom.to_string ~pretty out_dom)))

(** Computes an RFC 6902 JSON Patch operation list transforming [src] into [dst] on DOM handles.
    @param src Source document DOM node.
    @param dst Destination document DOM node.
    @return [Ok ops] or [Error e]. *)
let diff_dom (src : ('o1, 'p1) Dom.t) (dst : ('o2, 'p2) Dom.t) :
    (op list, Error.t) result =
  let* raw_arr =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_diff_json_patch
         (Dom.Internal.raw_node src)
         (Dom.Internal.raw_node dst))
  in
  let arr_dom = Dom.Internal.wrap_owned_rw raw_arr in
  protect
    ~finally:(fun () -> Dom.close arr_dom)
    (fun () -> ops_of_dom arr_dom)

(** Computes an RFC 6902 JSON Patch operation list transforming [src] into [dst] on {!Json_value.t}.
    @param src Source JSON value.
    @param dst Destination JSON value.
    @return [Ok ops] or [Error e]. *)
let diff_values (src : Json_value.t) (dst : Json_value.t) :
    (op list, Error.t) result =
  let* s_dom = Dom.of_json_value src in
  protect
    ~finally:(fun () -> Dom.close s_dom)
    (fun () ->
      let* d_dom = Dom.of_json_value dst in
      protect
        ~finally:(fun () -> Dom.close d_dom)
        (fun () -> diff_dom s_dom d_dom))

(** Applies a raw RFC 6902 JSON Patch array DOM node onto [doc] without mutating [doc].
    @param doc Source document DOM node.
    @param patch_arr JSON array DOM node of RFC 6902 operations.
    @return [Ok patched_dom] or [Error Patch_test_failed] / [Error e]. *)
let apply_raw_dom (doc : ('o1, 'p1) Dom.t) (patch_arr : ('o2, 'p2) Dom.t) :
    ((Dom.owned, Dom.rw) Dom.t, Error.t) result =
  let+ raw =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_apply_json_patch
         (Dom.Internal.raw_node doc)
         (Dom.Internal.raw_node patch_arr))
  in
  Dom.Internal.wrap_owned_rw raw

(** Applies an RFC 6902 JSON Patch operation list onto [doc] without mutating [doc].
    @param doc Source document DOM node.
    @param ops Ordered list of RFC 6902 operations.
    @return [Ok patched_dom] or [Error Patch_test_failed] / [Error e]. *)
let apply_dom (doc : ('own, 'perm) Dom.t) (ops : op list) :
    ((Dom.owned, Dom.rw) Dom.t, Error.t) result =
  let* patch_dom = ops_to_dom ops in
  protect
    ~finally:(fun () -> Dom.close patch_dom)
    (fun () -> apply_raw_dom doc patch_dom)

(** Applies an RFC 6902 JSON Patch operation list onto a pure {!Json_value.t}.
    @param doc Source JSON value.
    @param ops Ordered list of RFC 6902 operations.
    @return [Ok patched_value] or [Error Patch_test_failed] / [Error e]. *)
let apply_values (doc : Json_value.t) (ops : op list) :
    (Json_value.t, Error.t) result =
  let* doc_dom = Dom.of_json_value doc in
  protect
    ~finally:(fun () -> Dom.close doc_dom)
    (fun () ->
      let* out_dom = apply_dom doc_dom ops in
      protect
        ~finally:(fun () -> Dom.close out_dom)
        (fun () -> Dom.to_json_value out_dom))

(** Tests structural equality of two {!op} values.
    @param a First operation.
    @param b Second operation.
    @return [true] when identical. *)
let equal_op (a : op) (b : op) : bool =
  match (a, b) with
  | Add x, Add y ->
      String.equal x.path y.path && Json_value.equal x.value y.value
  | Remove x, Remove y -> String.equal x.path y.path
  | Replace x, Replace y ->
      String.equal x.path y.path && Json_value.equal x.value y.value
  | Move x, Move y -> String.equal x.from y.from && String.equal x.path y.path
  | Copy x, Copy y -> String.equal x.from y.from && String.equal x.path y.path
  | Test x, Test y ->
      String.equal x.path y.path && Json_value.equal x.value y.value
  | (Add _ | Remove _ | Replace _ | Move _ | Copy _ | Test _), _ -> false

(** Pretty-prints an RFC 6902 {!op} onto a [Format.formatter].
    @param fmt Destination formatter.
    @param operation Operation to print.
    @return [()]. *)
let pp_op (fmt : Format.formatter) (operation : op) : unit =
  Json_value.pp fmt (op_to_json_value operation)
