(** Strongly-typed, zero-dependency unit and property test harness for [ocaml-serde]. *)

(** Outcome of executing a single named test case. *)
type outcome =
  | Passed  (** All assertions in the test case succeeded. *)
  | Failed of string list  (** Ordered list of failure diagnostics recorded during the test case. *)

(** Mutable assertion collector passed explicitly to each test body. *)
type ctx = {
  mutable errs_rev : string list;  (** Reversed failure diagnostics accumulated so far. *)
}

(** Named test case descriptor. *)
type test_case = {
  name : string;  (** Human-readable test case identifier. *)
  fn : ctx -> unit;  (** Test execution callback recording assertions on [ctx]. *)
}

(** Deterministic 64-bit SplitMix64 pseudo-random generator state for property tests. *)
type rng = {
  mutable state : int64;  (** Current 64-bit SplitMix64 state word. *)
}

(** Creates a fresh assertion context for isolated unit testing.
    @param () Unit constructor argument.
    @return Empty [ctx] with zero failures. *)
let create_ctx () = { errs_rev = [] }

(** Returns all failure messages accumulated in [ctx] in chronological order.
    @param ctx Assertion context to inspect.
    @return Ordered list of failure strings (empty when passing). *)
let failures ctx = List.rev ctx.errs_rev

(** Records an unconditional failure message on [ctx].
    @param ctx Assertion context.
    @param msg Diagnostic failure description.
    @return [()]. *)
let fail ctx msg = ctx.errs_rev <- msg :: ctx.errs_rev

(** Asserts that [cond] is [true].
    @param ctx Assertion context.
    @param label Diagnostic label shown on failure.
    @param cond Boolean condition expected to be [true].
    @return [()]. *)
let assert_true ctx label cond =
  if cond then () else fail ctx (label ^ ": expected true, got false")

(** Asserts that [cond] is [false].
    @param ctx Assertion context.
    @param label Diagnostic label shown on failure.
    @param cond Boolean condition expected to be [false].
    @return [()]. *)
let assert_false ctx label cond =
  if cond then fail ctx (label ^ ": expected false, got true") else ()

(** Asserts equality using an explicit strongly-typed comparator and [Format] printer.
    @param eq Equality predicate for type ['a].
    @param pp Pretty-printer writing ['a] to a [Format.formatter].
    @param ctx Assertion context.
    @param label Diagnostic assertion label.
    @param expected Expected value.
    @param actual Actual value produced by code under test.
    @return [()]. *)
let assert_equal ~eq ~pp ctx label expected actual =
  if eq expected actual then ()
  else
    let msg =
      Format.asprintf "%s:\n  expected: %a\n  actual  : %a" label pp expected pp
        actual
    in
    fail ctx msg

(** Asserts equality of two [int] values.
    @param ctx Assertion context.
    @param label Diagnostic assertion label.
    @param expected Expected integer.
    @param actual Actual integer.
    @return [()]. *)
let assert_int_eq ctx label expected actual =
  assert_equal ~eq:Int.equal ~pp:Format.pp_print_int ctx label expected actual

(** Asserts equality of two [int32] values.
    @param ctx Assertion context.
    @param label Diagnostic assertion label.
    @param expected Expected 32-bit integer.
    @param actual Actual 32-bit integer.
    @return [()]. *)
let assert_int32_eq ctx label expected actual =
  assert_equal ~eq:Int32.equal
    ~pp:(fun fmt v -> Format.pp_print_string fmt (Int32.to_string v))
    ctx label expected actual

(** Asserts equality of two [int64] values.
    @param ctx Assertion context.
    @param label Diagnostic assertion label.
    @param expected Expected 64-bit integer.
    @param actual Actual 64-bit integer.
    @return [()]. *)
let assert_int64_eq ctx label expected actual =
  assert_equal ~eq:Int64.equal
    ~pp:(fun fmt v -> Format.pp_print_string fmt (Int64.to_string v))
    ctx label expected actual

(** Asserts that two finite [float] values differ by at most [eps].
    @param eps Non-negative absolute tolerance (defaults to [1e-9]).
    @param ctx Assertion context.
    @param label Diagnostic assertion label.
    @param expected Expected floating-point value.
    @param actual Actual floating-point value.
    @return [()]. *)
let assert_float_approx ?(eps = 1e-9) ctx label expected actual =
  let ok =
    if Float.is_finite expected then
      if Float.is_finite actual then
        Float.abs (expected -. actual) <= eps
      else false
    else false
  in
  if ok then ()
  else
    fail ctx
      (Printf.sprintf "%s: expected %.17g (+/- %.3g), got %.17g" label expected
         eps actual)

(** Asserts equality of two [string] values.
    @param ctx Assertion context.
    @param label Diagnostic assertion label.
    @param expected Expected string.
    @param actual Actual string.
    @return [()]. *)
let assert_string_eq ctx label expected actual =
  assert_equal ~eq:String.equal
    ~pp:(fun fmt s -> Format.fprintf fmt "%S" s)
    ctx label expected actual

(** Asserts equality of two [bytes] buffers.
    @param ctx Assertion context.
    @param label Diagnostic assertion label.
    @param expected Expected byte sequence.
    @param actual Actual byte sequence.
    @return [()]. *)
let assert_bytes_eq ctx label expected actual =
  assert_equal ~eq:Bytes.equal
    ~pp:(fun fmt b -> Format.fprintf fmt "%S" (Bytes.to_string b))
    ctx label expected actual

(** Formats an array using element formatter [pp].
    @param pp Element formatter.
    @param fmt Destination formatter.
    @param arr Array to render.
    @return [()]. *)
let pp_array pp fmt arr =
  Format.pp_print_string fmt "[|";
  Array.iteri
    (fun idx elem ->
      if idx > 0 then Format.pp_print_string fmt "; " else ();
      pp fmt elem)
    arr;
  Format.pp_print_string fmt "|]"

(** Formats a list using element formatter [pp].
    @param pp Element formatter.
    @param fmt Destination formatter.
    @param xs List to render.
    @return [()]. *)
let pp_list pp fmt xs =
  Format.pp_print_string fmt "[";
  List.iteri
    (fun idx elem ->
      if idx > 0 then Format.pp_print_string fmt "; " else ();
      pp fmt elem)
    xs;
  Format.pp_print_string fmt "]"

(** Asserts element-wise equality of two ['a array] values.
    @param eq Element equality predicate.
    @param pp Element formatter.
    @param ctx Assertion context.
    @param label Diagnostic assertion label.
    @param expected Expected array.
    @param actual Actual array.
    @return [()]. *)
let assert_array_eq ~eq ~pp ctx label expected actual =
  let eq_arr a b =
    let la = Array.length a in
    let lb = Array.length b in
    if Int.equal la lb then
      let rec loop i =
        if Int.equal i la then true
        else if eq (Array.get a i) (Array.get b i) then loop (i + 1)
        else false
      in
      loop 0
    else false
  in
  assert_equal ~eq:eq_arr ~pp:(pp_array pp) ctx label expected actual

(** Asserts element-wise equality of two ['a list] values.
    @param eq Element equality predicate.
    @param pp Element formatter.
    @param ctx Assertion context.
    @param label Diagnostic assertion label.
    @param expected Expected list.
    @param actual Actual list.
    @return [()]. *)
let assert_list_eq ~eq ~pp ctx label expected actual =
  assert_equal ~eq:(List.equal eq) ~pp:(pp_list pp) ctx label expected actual

(** Asserts that [res] is [Ok v] and invokes [on_ok v]; records a failure on [Error e].
    @param pp_err Formatter writing error ['e] to a [Format.formatter].
    @param ctx Assertion context.
    @param label Diagnostic assertion label.
    @param res Result value under test.
    @param on_ok Continuation receiving unwrapped [v] when [res] is [Ok v].
    @return [()]. *)
let assert_ok ~pp_err ctx label res on_ok =
  match res with
  | Ok v -> on_ok v
  | Error e ->
      fail ctx (Format.asprintf "%s: unexpected Error (%a)" label pp_err e)

(** Asserts that [res] is [Error e] and invokes [on_err e]; records a failure on [Ok _].
    @param ctx Assertion context.
    @param label Diagnostic assertion label.
    @param res Result value under test.
    @param on_err Continuation receiving error [e] when [res] is [Error e].
    @return [()]. *)
let assert_err ctx label res on_err =
  match res with
  | Error e -> on_err e
  | Ok _ -> fail ctx (label ^ ": expected Error, got Ok")

(** Asserts that [res] is [Error e] whose extracted error code equals [expected_code].
    @param eq_code Equality predicate on error code type ['c].
    @param pp_code Formatter for error code type ['c].
    @param get_code Accessor extracting ['c] from error ['e].
    @param ctx Assertion context.
    @param label Diagnostic assertion label.
    @param expected_code Expected error code.
    @param res Result value under test.
    @return [()]. *)
let assert_err_code ~eq_code ~pp_code ~get_code ctx label expected_code res =
  assert_err ctx label res (fun err ->
      assert_equal ~eq:eq_code ~pp:pp_code ctx (label ^ " (error code)")
        expected_code (get_code err))

(** Initializes a deterministic SplitMix64 PRNG from [seed].
    @param seed Initial 64-bit seed.
    @return Fresh [rng] state. *)
let make_rng seed = { state = seed }

(** Draws the next pseudo-random 64-bit integer from [rng].
    @param rng Mutable PRNG state.
    @return Next pseudo-random [int64]. *)
let next_int64 rng =
  let s = Int64.add rng.state 0x9e3779b97f4a7c15L in
  rng.state <- s;
  let z1 =
    Int64.mul (Int64.logxor s (Int64.shift_right_logical s 30))
      0xbf58476d1ce4e5b9L
  in
  let z2 =
    Int64.mul (Int64.logxor z1 (Int64.shift_right_logical z1 27))
      0x94d049bb133111ebL
  in
  Int64.logxor z2 (Int64.shift_right_logical z2 31)

(** Draws a non-negative bounded integer in [[0, max 1 bound - 1]] from [rng].
    @param rng Mutable PRNG state.
    @param bound Positive exclusive upper bound (clamped to [>= 1]).
    @return Pseudo-random integer in [[0, max 1 bound - 1]]. *)
let next_int rng bound =
  let b = if bound <= 1 then 1 else bound in
  let raw = Int64.logand (next_int64 rng) 0x3fffffff_ffffffffL in
  Int64.to_int (Int64.rem raw (Int64.of_int b))

(** Draws a pseudo-random boolean from [rng].
    @param rng Mutable PRNG state.
    @return Pseudo-random [bool]. *)
let next_bool rng = Int.equal (next_int rng 2) 1

(** Generates a deterministic printable ASCII string of length [len] from [rng].
    @param rng Mutable PRNG state.
    @param len Desired string byte length (clamped to [>= 0]).
    @return Printable ASCII [string]. *)
let next_ascii_string rng len =
  let n = if len <= 0 then 0 else len in
  String.init n (fun _ ->
      let code = 32 + next_int rng 95 in
      Char.chr code)

(** Executes a single [test_case] and returns its [outcome].
    @param tc Test case to run.
    @return [Passed] or [Failed reasons]. *)
let run_case tc =
  let ctx = create_ctx () in
  tc.fn ctx;
  match failures ctx with
  | [] -> Passed
  | _ :: _ as fs -> Failed fs

(** Runs a named suite of [test_case] items and returns a process exit code.
    @param suite_name Suite header printed to stdout.
    @param cases Ordered list of test cases.
    @return [0] when every case passes, [1] when any case fails. *)
let run_suite suite_name cases =
  Printf.printf "=== Suite: %s (%d case(s)) ===\n%!" suite_name
    (List.length cases);
  let failed_count = ref 0 in
  List.iter
    (fun tc ->
      match run_case tc with
      | Passed -> Printf.printf "  [PASS] %s\n%!" tc.name
      | Failed reasons ->
          incr failed_count;
          Printf.eprintf "  [FAIL] %s\n%!" tc.name;
          List.iter (fun r -> Printf.eprintf "         %s\n%!" r) reasons)
    cases;
  if Int.equal !failed_count 0 then (
    Printf.printf "=== %s: ALL PASSED ===\n%!" suite_name;
    0)
  else (
    Printf.eprintf "=== %s: %d FAILED ===\n%!" suite_name !failed_count;
    1)
