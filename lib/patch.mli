(** RFC 7396 JSON Merge Patch and RFC 6902 JSON Patch diff and application. *)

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
val op_to_json_value : op -> Json_value.t

(** Decodes a single RFC 6902 {!op} from a {!Json_value.t} object.
    @param jv JSON object encoding an RFC 6902 operation.
    @return [Ok op] or [Error Missing_field] / [Error Type_mismatch] / [Error Invalid_argument]. *)
val op_of_json_value : Json_value.t -> (op, Error.t) result

(** Encodes a list of RFC 6902 operations into an owned JSON array {!Dom.t}.
    @param ops Ordered list of patch operations.
    @return [Ok arr_dom] or [Error e]. *)
val ops_to_dom : op list -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Decodes a list of RFC 6902 operations from a JSON array {!Dom.t}.
    @param dom JSON array DOM node of patch operations.
    @return [Ok ops] or [Error e]. *)
val ops_of_dom : ('own, 'perm) Dom.t -> (op list, Error.t) result

(** Applies an RFC 7396 JSON Merge Patch DOM node [patch] onto [target] without mutating [target].
    @param target Baseline document DOM node.
    @param patch Merge patch DOM node.
    @return [Ok patched_dom] or [Error e]. *)
val merge_patch_dom :
  ('o1, 'p1) Dom.t ->
  ('o2, 'p2) Dom.t ->
  ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Applies an RFC 7396 JSON Merge Patch on pure {!Json_value.t} trees.
    @param target Baseline JSON value.
    @param patch Merge patch JSON value.
    @return [Ok patched_value] or [Error e]. *)
val merge_patch_value :
  Json_value.t -> Json_value.t -> (Json_value.t, Error.t) result

(** Applies an RFC 7396 JSON Merge Patch over serialized JSON strings.
    @param pretty Pretty-print output when [true] (defaults to [false]).
    @param target_json Baseline JSON text.
    @param patch_json Merge patch JSON text.
    @return [Ok patched_json] or [Error e]. *)
val merge_patch_string :
  ?pretty:bool -> string -> string -> (string, Error.t) result

(** Computes an RFC 6902 JSON Patch operation list transforming [src] into [dst] on DOM handles.
    @param src Source document DOM node.
    @param dst Destination document DOM node.
    @return [Ok ops] or [Error e]. *)
val diff_dom :
  ('o1, 'p1) Dom.t -> ('o2, 'p2) Dom.t -> (op list, Error.t) result

(** Computes an RFC 6902 JSON Patch operation list transforming [src] into [dst] on {!Json_value.t}.
    @param src Source JSON value.
    @param dst Destination JSON value.
    @return [Ok ops] or [Error e]. *)
val diff_values : Json_value.t -> Json_value.t -> (op list, Error.t) result

(** Applies an RFC 6902 JSON Patch operation list onto [doc] without mutating [doc].
    @param doc Source document DOM node.
    @param ops Ordered list of RFC 6902 operations.
    @return [Ok patched_dom] or [Error Patch_test_failed] / [Error e]. *)
val apply_dom :
  ('own, 'perm) Dom.t -> op list -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Applies a raw RFC 6902 JSON Patch array DOM node onto [doc] without mutating [doc].
    @param doc Source document DOM node.
    @param patch_arr JSON array DOM node of RFC 6902 operations.
    @return [Ok patched_dom] or [Error Patch_test_failed] / [Error e]. *)
val apply_raw_dom :
  ('o1, 'p1) Dom.t ->
  ('o2, 'p2) Dom.t ->
  ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Applies an RFC 6902 JSON Patch operation list onto a pure {!Json_value.t}.
    @param doc Source JSON value.
    @param ops Ordered list of RFC 6902 operations.
    @return [Ok patched_value] or [Error Patch_test_failed] / [Error e]. *)
val apply_values : Json_value.t -> op list -> (Json_value.t, Error.t) result

(** Tests structural equality of two {!op} values.
    @param a First operation.
    @param b Second operation.
    @return [true] when identical. *)
val equal_op : op -> op -> bool

(** Pretty-prints an RFC 6902 {!op} onto a [Format.formatter].
    @param fmt Destination formatter.
    @param operation Operation to print.
    @return [()]. *)
val pp_op : Format.formatter -> op -> unit
