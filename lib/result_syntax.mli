(** Monadic and applicative binding combinators over [('a, Error.t) result]. *)

(** Monadic bind operator sequencing fallible operations.
    @param res Upstream result value.
    @param f Continuation applied on [Ok].
    @return [f v] when [res = Ok v], or propagated [Error e]. *)
val ( let* ) : ('a, Error.t) result -> ('a -> ('b, Error.t) result) -> ('b, Error.t) result

(** Functorial map operator transforming an [Ok] value.
    @param res Upstream result value.
    @param f Pure mapping function.
    @return [Ok (f v)] when [res = Ok v], or propagated [Error e]. *)
val ( let+ ) : ('a, Error.t) result -> ('a -> 'b) -> ('b, Error.t) result

(** Applicative product operator pairing two fallible computations.
    @param ra First result value.
    @param rb Second result value.
    @return [Ok (a, b)] when both succeed, else the first [Error]. *)
val ( and+ ) : ('a, Error.t) result -> ('b, Error.t) result -> ('a * 'b, Error.t) result

(** Wraps a pure value in [Ok].
    @param v Value to lift.
    @return [Ok v]. *)
val return : 'a -> ('a, Error.t) result

(** Constructs an [Error] result with [code] and [msg].
    @param code Error classification tag.
    @param msg Diagnostic message.
    @return [Error (Error.make code msg)]. *)
val fail : Error.code -> string -> ('a, Error.t) result

(** Asserts boolean [cond], returning [Ok ()] or [Error err] when [false].
    @param cond Boolean condition to verify.
    @param err Lazy error producer invoked only on failure.
    @return [Ok ()] if [cond] holds, else [Error (err ())]. *)
val guard : bool -> (unit -> Error.t) -> (unit, Error.t) result

(** Maps a fallible function left-to-right over a list, short-circuiting on error.
    @param f Element mapper returning a result.
    @param xs Input list.
    @return [Ok ys] in order, or the first [Error]. *)
val map_list : ('a -> ('b, Error.t) result) -> 'a list -> ('b list, Error.t) result

(** Maps a fallible function left-to-right over an array, enriching errors with index.
    @param f Element mapper returning a result.
    @param arr Input array.
    @return [Ok out_arr], or [Error] enriched via {!Error.with_index}. *)
val map_array : ('a -> ('b, Error.t) result) -> 'a array -> ('b array, Error.t) result

(** Maps an index-aware fallible function over an array.
    @param f Index and element mapper returning a result.
    @param arr Input array.
    @return [Ok out_arr], or [Error] enriched via {!Error.with_index}. *)
val mapi_array : (int -> 'a -> ('b, Error.t) result) -> 'a array -> ('b array, Error.t) result

(** Iterates a fallible side-effecting function over an array, enriching errors with index.
    @param f Element consumer returning [(unit, Error.t) result].
    @param arr Input array.
    @return [Ok ()] or first [Error]. *)
val iter_array : ('a -> (unit, Error.t) result) -> 'a array -> (unit, Error.t) result

(** Folds a fallible accumulator step left-to-right over a list.
    @param f Step function taking accumulator and element.
    @param init Initial accumulator.
    @param xs Input list.
    @return Final [Ok acc] or first [Error]. *)
val fold_left_m : ('acc -> 'a -> ('acc, Error.t) result) -> 'acc -> 'a list -> ('acc, Error.t) result

(** Runs [body ()] and guarantees [finally ()] executes regardless of [Ok]/[Error] outcome.
    @param finally Cleanup thunk returning [(unit, Error.t) result].
    @param body Primary computation thunk.
    @return Result of [body ()] (preserving primary error if both fail). *)
val protect : finally:(unit -> (unit, Error.t) result) -> (unit -> ('a, Error.t) result) -> ('a, Error.t) result
