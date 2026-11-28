(** Zero-copy [JSON_Value *] pointer handoff for [c-rest-framework] and C89 FFI interop. *)

open Result_syntax

(** Takes ownership of a raw C [JSON_Value *] pointer ([nativeint]) without copying.
    @param ptr Non-zero [JSON_Value *] address allocated on the [cdd-c] heap.
    @return [Ok owned_dom] (freed on {!Dom.close} or GC finalization) or [Error Invalid_argument] if [0n]. *)
let take_json_value (ptr : nativeint) :
    ((Dom.owned, Dom.rw) Dom.t, Error.t) result =
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_node_take_ptr ptr) in
  Dom.Internal.wrap_owned_rw raw

(** Borrows an external C [JSON_Value *] pointer as a read-only DOM handle without taking ownership.
    @param ptr Non-zero [JSON_Value *] address owned by the C caller.
    @return [Ok borrowed_ro_dom] (never frees underlying [JSON_Value *]) or [Error Invalid_argument] if [0n]. *)
let borrow_json_value_ro (ptr : nativeint) :
    ((Dom.borrowed, Dom.ro) Dom.t, Error.t) result =
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_node_borrow_ptr ptr 0l) in
  Dom.Internal.wrap_borrowed_ro raw

(** Borrows an external C [JSON_Value *] pointer as a mutable DOM handle without taking ownership.
    @param ptr Non-zero mutable [JSON_Value *] address owned by the C caller.
    @return [Ok borrowed_rw_dom] (never frees underlying [JSON_Value *]) or [Error Invalid_argument] if [0n]. *)
let borrow_json_value_rw (ptr : nativeint) :
    ((Dom.borrowed, Dom.rw) Dom.t, Error.t) result =
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_node_borrow_ptr ptr 1l) in
  Dom.Internal.wrap_borrowed_rw raw

(** Transfers ownership of an owned root [JSON_Value *] out to C, invalidating [dom] and its child views.
    @param dom Owned root DOM handle.
    @return [Ok raw_ptr] (caller now owns [JSON_Value *]) or [Error] if borrowed/non-root/closed. *)
let into_json_value_ptr (dom : (Dom.owned, 'perm) Dom.t) :
    (nativeint, Error.t) result =
  Error.lift_ffi
    (Raw_ffi.ocaml_serde_node_into_ptr (Dom.Internal.raw_node dom))

(** Inspects the underlying [JSON_Value *] address of [dom] without transferring ownership.
    @param dom Live DOM handle.
    @return [Ok raw_ptr] or [Error Closed_handle] / [Invalidated_handle]. *)
let as_json_value_ptr (dom : ('own, 'perm) Dom.t) : (nativeint, Error.t) result
    =
  Error.lift_ffi (Raw_ffi.ocaml_serde_node_as_ptr (Dom.Internal.raw_node dom))
