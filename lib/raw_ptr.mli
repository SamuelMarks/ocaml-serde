(** Zero-copy [JSON_Value *] pointer handoff for [c-rest-framework] and C89 FFI interop. *)

(** Takes ownership of a raw C [JSON_Value *] pointer ([nativeint]) without copying.
    @param ptr Non-zero [JSON_Value *] address allocated on the [cdd-c] heap.
    @return [Ok owned_dom] (freed on {!Dom.close} or GC finalization) or [Error Invalid_argument] if [0n]. *)
val take_json_value : nativeint -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

(** Borrows an external C [JSON_Value *] pointer as a read-only DOM handle without taking ownership.
    @param ptr Non-zero [JSON_Value *] address owned by the C caller.
    @return [Ok borrowed_ro_dom] (never frees underlying [JSON_Value *]) or [Error Invalid_argument] if [0n]. *)
val borrow_json_value_ro :
  nativeint -> ((Dom.borrowed, Dom.ro) Dom.t, Error.t) result

(** Borrows an external C [JSON_Value *] pointer as a mutable DOM handle without taking ownership.
    @param ptr Non-zero mutable [JSON_Value *] address owned by the C caller.
    @return [Ok borrowed_rw_dom] (never frees underlying [JSON_Value *]) or [Error Invalid_argument] if [0n]. *)
val borrow_json_value_rw :
  nativeint -> ((Dom.borrowed, Dom.rw) Dom.t, Error.t) result

(** Transfers ownership of an owned root [JSON_Value *] out to C, invalidating [dom] and its child views.
    @param dom Owned root DOM handle.
    @return [Ok raw_ptr] (caller now owns [JSON_Value *]) or [Error] if borrowed/non-root/closed. *)
val into_json_value_ptr : (Dom.owned, 'perm) Dom.t -> (nativeint, Error.t) result

(** Inspects the underlying [JSON_Value *] address of [dom] without transferring ownership.
    @param dom Live DOM handle.
    @return [Ok raw_ptr] or [Error Closed_handle] / [Invalidated_handle]. *)
val as_json_value_ptr : ('own, 'perm) Dom.t -> (nativeint, Error.t) result
