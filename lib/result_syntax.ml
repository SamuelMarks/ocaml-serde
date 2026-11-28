(** Monadic and applicative binding combinators over [('a, Error.t) result]. *)

(** Monadic bind operator sequencing fallible operations.
    @param res Upstream result value.
    @param f Continuation applied on [Ok].
    @return [f v] when [res = Ok v], or propagated [Error e]. *)
let ( let* ) res f = Result.bind res f

(** Functorial map operator transforming an [Ok] value.
    @param res Upstream result value.
    @param f Pure mapping function.
    @return [Ok (f v)] when [res = Ok v], or propagated [Error e]. *)
let ( let+ ) res f = Result.map f res

(** Applicative product operator pairing two fallible computations.
    @param ra First result value.
    @param rb Second result value.
    @return [Ok (a, b)] when both succeed, else the first [Error]. *)
let ( and+ ) ra rb =
  match ra with
  | Error e -> Error e
  | Ok a -> (
      match rb with
      | Error e -> Error e
      | Ok b -> Ok (a, b))

(** Wraps a pure value in [Ok].
    @param v Value to lift.
    @return [Ok v]. *)
let return v = Ok v

(** Constructs an [Error] result with [code] and [msg].
    @param code Error classification tag.
    @param msg Diagnostic message.
    @return [Error (Error.make code msg)]. *)
let fail code msg = Error (Error.make code msg)

(** Asserts boolean [cond], returning [Ok ()] or [Error err] when [false].
    @param cond Boolean condition to verify.
    @param err Lazy error producer invoked only on failure.
    @return [Ok ()] if [cond] holds, else [Error (err ())]. *)
let guard cond err = if cond then Ok () else Error (err ())

(** Maps a fallible function left-to-right over a list, short-circuiting on error.
    @param f Element mapper returning a result.
    @param xs Input list.
    @return [Ok ys] in order, or the first [Error]. *)
let map_list f xs =
  let rec loop rem acc =
    match rem with
    | [] -> Ok (List.rev acc)
    | x :: rest -> (
        match f x with
        | Ok y -> loop rest (y :: acc)
        | Error e -> Error e)
  in
  loop xs []

(** Maps an index-aware fallible function over an array.
    @param f Index and element mapper returning a result.
    @param arr Input array.
    @return [Ok out_arr], or [Error] enriched via {!Error.with_index}. *)
let mapi_array f arr =
  let len = Array.length arr in
  if Int.equal len 0 then Ok [||]
  else
    match f 0 arr.(0) with
    | Error e -> Error (Error.with_index 0 e)
    | Ok first ->
        let out = Array.make len first in
        let rec loop i =
          if i >= len then Ok out
          else
            match f i arr.(i) with
            | Error e -> Error (Error.with_index i e)
            | Ok v ->
                out.(i) <- v;
                loop (i + 1)
        in
        loop 1

(** Maps a fallible function left-to-right over an array, enriching errors with index.
    @param f Element mapper returning a result.
    @param arr Input array.
    @return [Ok out_arr], or [Error] enriched via {!Error.with_index}. *)
let map_array f arr = mapi_array (fun _idx x -> f x) arr

(** Iterates a fallible side-effecting function over an array, enriching errors with index.
    @param f Element consumer returning [(unit, Error.t) result].
    @param arr Input array.
    @return [Ok ()] or first [Error]. *)
let iter_array f arr =
  let len = Array.length arr in
  let rec loop i =
    if i >= len then Ok ()
    else
      match f arr.(i) with
      | Ok () -> loop (i + 1)
      | Error e -> Error (Error.with_index i e)
  in
  loop 0

(** Folds a fallible accumulator step left-to-right over a list.
    @param f Step function taking accumulator and element.
    @param init Initial accumulator.
    @param xs Input list.
    @return Final [Ok acc] or first [Error]. *)
let rec fold_left_m f init xs =
  match xs with
  | [] -> Ok init
  | x :: rest -> (
      match f init x with
      | Ok next -> fold_left_m f next rest
      | Error e -> Error e)

(** Runs [body ()] and guarantees [finally ()] executes regardless of [Ok]/[Error] outcome.
    @param finally Cleanup thunk returning [(unit, Error.t) result].
    @param body Primary computation thunk.
    @return Result of [body ()] (preserving primary error if both fail). *)
let protect ~finally body =
  let res = body () in
  let fin = finally () in
  match (res, fin) with
  | Error e, _ -> Error e
  | Ok _, Error fe -> Error fe
  | Ok v, Ok () -> Ok v
