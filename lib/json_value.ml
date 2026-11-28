(** Pure immutable algebraic JSON syntax tree ([Json_value.t]). *)

open Result_syntax

(** Closed algebraic JSON AST preserving exact numeric subtypes and binary-safe strings. *)
type t =
  | Null  (** JSON [null] literal. *)
  | Bool of bool  (** JSON [true] or [false] boolean. *)
  | Number of Number.t  (** Lossless 64/128-bit, decimal, float, or raw-lexeme number. *)
  | String of string  (** Binary-safe UTF-8 string (preserving embedded NULs). *)
  | Array of t list  (** Ordered JSON array. *)
  | Object of (string * t) list  (** Insertion-ordered key-value JSON object. *)

(** JSON [null] value constant. *)
let null : t = Null

(** Constructs a JSON boolean value.
    @param b Boolean payload.
    @return [Bool b]. *)
let bool (b : bool) : t = Bool b

(** Constructs a JSON integer value from an OCaml [int].
    @param n Signed integer.
    @return [Number (Number.Int n)]. *)
let int (n : int) : t = Number (Number.of_int n)

(** Constructs a JSON integer value from an [int64].
    @param n Signed 64-bit integer.
    @return [Number (Number.Int64 n)]. *)
let int64 (n : int64) : t = Number (Number.of_int64 n)

(** Constructs a JSON unsigned 64-bit integer value.
    @param u Unsigned 64-bit integer.
    @return [Number (Number.Uint64 u)]. *)
let uint64 (u : Int128.Uint64.t) : t = Number (Number.of_uint64 u)

(** Constructs a JSON signed 128-bit integer value.
    @param v Signed 128-bit integer.
    @return [Number (Number.Int128 v)]. *)
let int128 (v : Int128.t) : t = Number (Number.of_int128 v)

(** Constructs a JSON unsigned 128-bit integer value.
    @param u Unsigned 128-bit integer.
    @return [Number (Number.Uint128 u)]. *)
let uint128 (u : Int128.Uint128.t) : t = Number (Number.of_uint128 u)

(** Constructs a finite JSON floating-point value (rejecting [NaN]/[Infinity]).
    @param f Candidate float.
    @return [Ok (Number (Float f))] or [Error Numeric_overflow]. *)
let float (f : float) : (t, Error.t) result =
  let+ n = Number.of_float f in
  Number n

(** Constructs an exact 38-digit decimal JSON number (rejecting [Decimal.nan]).
    @param d Decimal value.
    @return [Ok (Number (Decimal d))] or [Error Numeric_overflow]. *)
let decimal (d : Decimal.t) : (t, Error.t) result =
  let+ n = Number.of_decimal d in
  Number n

(** Constructs a JSON string value.
    @param s String payload.
    @return [String s]. *)
let string (s : string) : t = String s

(** Constructs a JSON array value.
    @param items Element list.
    @return [Array items]. *)
let array (items : t list) : t = Array items

(** Constructs a JSON object value.
    @param fields Association list of [(key, value)] pairs.
    @return [Object fields]. *)
let object_ (fields : (string * t) list) : t = Object fields

(** Returns the lowercase JSON type name of [v] (["null"], ["boolean"], ["number"], ["string"], ["array"], ["object"]).
    @param v JSON value.
    @return Type name string. *)
let kind_name (v : t) : string =
  match v with
  | Null -> "null"
  | Bool _ -> "boolean"
  | Number _ -> "number"
  | String _ -> "string"
  | Array _ -> "array"
  | Object _ -> "object"

(** Extracts a boolean from [v].
    @param v JSON value.
    @return [Ok b] or [Error Type_mismatch]. *)
let as_bool (v : t) : (bool, Error.t) result =
  match v with
  | Bool b -> Ok b
  | Null | Number _ | String _ | Array _ | Object _ ->
      Error (Error.make Error.Type_mismatch "Expected JSON boolean")

(** Extracts a {!Number.t} from [v].
    @param v JSON value.
    @return [Ok n] or [Error Type_mismatch]. *)
let as_number (v : t) : (Number.t, Error.t) result =
  match v with
  | Number n -> Ok n
  | Null | Bool _ | String _ | Array _ | Object _ ->
      Error (Error.make Error.Type_mismatch "Expected JSON number")

(** Extracts an OCaml [int] from [v].
    @param v JSON value.
    @return [Ok n] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
let as_int (v : t) : (int, Error.t) result =
  let* n = as_number v in
  Number.to_int n

(** Extracts an [int64] from [v].
    @param v JSON value.
    @return [Ok n] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
let as_int64 (v : t) : (int64, Error.t) result =
  let* n = as_number v in
  Number.to_int64 n

(** Extracts a finite [float] from [v].
    @param v JSON value.
    @return [Ok f] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
let as_float (v : t) : (float, Error.t) result =
  let* n = as_number v in
  Number.to_float n

(** Extracts an exact {!Decimal.t} from [v].
    @param v JSON value.
    @return [Ok dec] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
let as_decimal (v : t) : (Decimal.t, Error.t) result =
  let* n = as_number v in
  Number.to_decimal n

(** Extracts a [string] from [v].
    @param v JSON value.
    @return [Ok s] or [Error Type_mismatch]. *)
let as_string (v : t) : (string, Error.t) result =
  match v with
  | String s -> Ok s
  | Null | Bool _ | Number _ | Array _ | Object _ ->
      Error (Error.make Error.Type_mismatch "Expected JSON string")

(** Extracts an array element list from [v].
    @param v JSON value.
    @return [Ok xs] or [Error Type_mismatch]. *)
let as_list (v : t) : (t list, Error.t) result =
  match v with
  | Array xs -> Ok xs
  | Null | Bool _ | Number _ | String _ | Object _ ->
      Error (Error.make Error.Type_mismatch "Expected JSON array")

(** Extracts an object association list from [v].
    @param v JSON value.
    @return [Ok pairs] or [Error Type_mismatch]. *)
let as_assoc (v : t) : ((string * t) list, Error.t) result =
  match v with
  | Object kvs -> Ok kvs
  | Null | Bool _ | Number _ | String _ | Array _ ->
      Error (Error.make Error.Type_mismatch "Expected JSON object")

(** Looks up an optional property [key] on a JSON object [v].
    @param key Property name.
    @param v JSON object value.
    @return [Ok (Some child)], [Ok None], or [Error Type_mismatch] if [v] is not an object. *)
let find_opt (key : string) (v : t) : (t option, Error.t) result =
  let+ kvs = as_assoc v in
  List.assoc_opt key kvs

(** Looks up a required property [key] on a JSON object [v].
    @param key Property name.
    @param v JSON object value.
    @return [Ok child], [Error Missing_field], or [Error Type_mismatch]. *)
let find (key : string) (v : t) : (t, Error.t) result =
  let* opt = find_opt key v in
  match opt with
  | Some child -> Ok child
  | None ->
      Error
        (Error.make ~column_or_field:key Error.Missing_field
           ("Missing required JSON field `" ^ key ^ "`"))

(** Closes a raw C node handle, lifting any error.
    @param n Raw FFI node handle.
    @return [Ok ()] or [Error]. *)
let close_raw_node (n : Raw_ffi.ocaml_serde_node) : (unit, Error.t) result =
  Error.lift_ffi (Raw_ffi.ocaml_serde_node_close n)

(** Closes a raw C array handle, lifting any error.
    @param a Raw FFI array handle.
    @return [Ok ()] or [Error]. *)
let close_raw_arr (a : Raw_ffi.ocaml_serde_arr) : (unit, Error.t) result =
  Error.lift_ffi (Raw_ffi.ocaml_serde_arr_close a)

(** Closes a raw C object handle, lifting any error.
    @param o Raw FFI object handle.
    @return [Ok ()] or [Error]. *)
let close_raw_obj (o : Raw_ffi.ocaml_serde_obj) : (unit, Error.t) result =
  Error.lift_ffi (Raw_ffi.ocaml_serde_obj_close o)

(** Extracts a lossless {!Number.t} from a numeric C DOM node.
    @param node Numeric C DOM node handle.
    @return [Ok number] or [Error]. *)
let number_of_raw_node (node : Raw_ffi.ocaml_serde_node) :
    (Number.t, Error.t) result =
  let module NK = Raw_ffi.Ocaml_serde_num_kind in
  let* nk_i32 =
    Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_num_kind node)
  in
  let nk = Int32.to_int nk_i32 in
  if Int.equal nk NK.ocaml_serde_num_int64 then
    let+ v = Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_i64 node) in
    Number.Int64 v
  else if Int.equal nk NK.ocaml_serde_num_uint64 then
    let+ u = Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_u64 node) in
    Number.Uint64 (Int128.Uint64.of_bits u)
  else if Int.equal nk NK.ocaml_serde_num_int128 then
    let+ p = Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_i128 node) in
    Number.Int128 (Int128.of_pod p)
  else if Int.equal nk NK.ocaml_serde_num_uint128 then
    let+ p = Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_u128 node) in
    Number.Uint128 (Int128.Uint128.of_pod p)
  else
    let* raw =
      Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_raw_number node)
    in
    let is_frac_or_exp =
      String.contains raw '.' || String.contains raw 'e'
      || String.contains raw 'E'
    in
    if (not is_frac_or_exp) && String.length raw > 15 then
      Number.of_lexeme raw
    else
      let* f = Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_float node) in
      if is_frac_or_exp then
        match Decimal.of_string raw with
        | Ok dec -> Number.of_decimal dec
        | Error _ -> Number.of_float f
      else Number.of_float f

(** Materializes an FFI [Raw_ffi.ocaml_serde_node] into a pure {!t} tree without closing [node].
    @param node Live C DOM node handle.
    @return [Ok json_value] or [Error]. *)
let rec of_raw_node_impl (node : Raw_ffi.ocaml_serde_node) :
    (t, Error.t) result =
  let module JK = Raw_ffi.Ocaml_serde_json_kind in
  let* k_i32 = Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_kind node) in
  let k = Int32.to_int k_i32 in
  if Int.equal k JK.ocaml_serde_json_null then Ok Null
  else if Int.equal k JK.ocaml_serde_json_bool then
    let+ b = Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_bool node) in
    Bool (not (Int32.equal b 0l))
  else if Int.equal k JK.ocaml_serde_json_number then
    let+ n = number_of_raw_node node in
    Number n
  else if Int.equal k JK.ocaml_serde_json_string then
    let+ bs = Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_bytes node) in
    String (String.of_bytes bs)
  else if Int.equal k JK.ocaml_serde_json_array then
    let* arr = Error.lift_ffi (Raw_ffi.ocaml_serde_node_as_array node) in
    protect
      ~finally:(fun () -> close_raw_arr arr)
      (fun () ->
        let* cnt = Error.lift_ffi (Raw_ffi.ocaml_serde_arr_count arr) in
        let rec loop idx acc =
          if idx >= cnt then Ok (Array (List.rev acc))
          else
            let* ch = Error.lift_ffi (Raw_ffi.ocaml_serde_arr_get arr idx) in
            let* v =
              protect
                ~finally:(fun () -> close_raw_node ch)
                (fun () -> of_raw_node_impl ch)
            in
            loop (idx + 1) (v :: acc)
        in
        loop 0 [])
  else
    let* ob = Error.lift_ffi (Raw_ffi.ocaml_serde_node_as_object node) in
    protect
      ~finally:(fun () -> close_raw_obj ob)
      (fun () ->
        let* cnt = Error.lift_ffi (Raw_ffi.ocaml_serde_obj_count ob) in
        let rec loop idx acc =
          if idx >= cnt then Ok (Object (List.rev acc))
          else
            let* key, ch =
              Error.lift_ffi (Raw_ffi.ocaml_serde_obj_entry_at ob idx)
            in
            let* v =
              protect
                ~finally:(fun () -> close_raw_node ch)
                (fun () -> of_raw_node_impl ch)
            in
            loop (idx + 1) ((key, v) :: acc)
        in
        loop 0 [])

(** Allocates a numeric C DOM node from {!Number.t}.
    @param num JSON number value.
    @return [Ok raw_node] or [Error]. *)
let number_to_raw_node (num : Number.t) :
    (Raw_ffi.ocaml_serde_node, Error.t) result =
  match num with
  | Number.Int n ->
      Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_i64 (Int64.of_int n))
  | Number.Int64 n -> Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_i64 n)
  | Number.Uint64 u ->
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_node_new_u64 (Int128.Uint64.to_bits u))
  | Number.Int128 v ->
      Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_i128 (Int128.to_pod v))
  | Number.Uint128 u ->
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_node_new_u128 (Int128.Uint128.to_pod u))
  | Number.Float f -> Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_float f)
  | Number.Decimal _ | Number.Raw_lexeme _ ->
      let* lex = Number.to_lexeme num in
      Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_raw_number lex)

(** Allocates a new owned C [Raw_ffi.ocaml_serde_node] tree from pure {!t}.
    @param v Pure JSON value.
    @return [Ok raw_node] (caller owns and must close or wrap) or [Error]. *)
let rec to_raw_node_impl (v : t) : (Raw_ffi.ocaml_serde_node, Error.t) result =
  match v with
  | Null -> Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_null ())
  | Bool b ->
      Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_bool (if b then 1l else 0l))
  | Number n -> number_to_raw_node n
  | String s ->
      let bs = Bytes.of_string s in
      Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_bytes bs (Bytes.length bs))
  | Array xs -> (
      let* root = Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_array ()) in
      let pop_res =
        let* arr = Error.lift_ffi (Raw_ffi.ocaml_serde_node_as_array root) in
        protect
          ~finally:(fun () -> close_raw_arr arr)
          (fun () ->
            fold_left_m
              (fun () item ->
                let* ch = to_raw_node_impl item in
                protect
                  ~finally:(fun () -> close_raw_node ch)
                  (fun () -> Error.lift_ffi (Raw_ffi.ocaml_serde_arr_append arr ch)))
              () xs)
      in
      match pop_res with
      | Ok () -> Ok root
      | Error e ->
          let _ = close_raw_node root in
          Error e)
  | Object kvs -> (
      let* root = Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_object ()) in
      let pop_res =
        let* ob = Error.lift_ffi (Raw_ffi.ocaml_serde_node_as_object root) in
        protect
          ~finally:(fun () -> close_raw_obj ob)
          (fun () ->
            fold_left_m
              (fun () (k, item) ->
                let* ch = to_raw_node_impl item in
                protect
                  ~finally:(fun () -> close_raw_node ch)
                  (fun () ->
                    Error.lift_ffi (Raw_ffi.ocaml_serde_obj_set ob k 0l ch)))
              () kvs)
      in
      match pop_res with
      | Ok () -> Ok root
      | Error e ->
          let _ = close_raw_node root in
          Error e)

(** Internal raw C FFI bridge helpers for {!Dom}. *)
module Internal = struct
  (** Materializes a live raw C DOM node into {!t} without closing [node].
      @param node Live raw FFI node handle.
      @return [Ok value] or [Error]. *)
  let of_raw_node (node : Raw_ffi.ocaml_serde_node) : (t, Error.t) result =
    of_raw_node_impl node

  (** Allocates a fresh owned raw C DOM node from {!t}.
      @param v Source JSON value.
      @return [Ok raw_node] or [Error]. *)
  let to_raw_node (v : t) : (Raw_ffi.ocaml_serde_node, Error.t) result =
    to_raw_node_impl v
end

(** Parses a {!Payload.t} byte slice into {!t} via [cdd-c].
    @param options Optional parser profile (defaults to {!Parse_options.strict}).
    @param source Optional source label for diagnostic spans.
    @param payload Input byte slice.
    @return [Ok value] or structured [Error]. *)
let of_payload ?(options : Parse_options.t = Parse_options.strict)
    ?(source : string = "<input>") (payload : Payload.t) : (t, Error.t) result =
  let pod = Parse_options.to_pod options in
  let raw_res =
    match payload with
    | Payload.Bigstring_slice { buf; pos; len } ->
        Raw_ffi.ocaml_serde_json_parse_bigstring buf pos len pod
    | Payload.String_slice _ | Payload.Bytes_slice _ ->
        let bs = Payload.to_bytes payload in
        Raw_ffi.ocaml_serde_json_parse_slice bs (Bytes.length bs) pod
  in
  let span_opt =
    match raw_res with
    | Error c
      when Int.equal c Raw_ffi.Ocaml_serde_error.ocaml_serde_error_parse ->
        Some (Span.make ~source ~line:1 ~column:1 ~byte_offset:0 ())
    | Ok _ | Error _ -> None
  in
  let* node, err_pod = Error.lift_ffi ?span:span_opt raw_res in
  let _ = Span.of_parse_err_pod ~source err_pod in
  protect
    ~finally:(fun () -> close_raw_node node)
    (fun () -> of_raw_node_impl node)

(** Parses a UTF-8 JSON / JSONC string into {!t}.
    @param options Optional parser profile (defaults to {!Parse_options.strict}).
    @param source Optional source label.
    @param s Input JSON text.
    @return [Ok value] or structured [Error]. *)
let of_string ?(options : Parse_options.t = Parse_options.strict)
    ?(source : string = "<string>") (s : string) : (t, Error.t) result =
  of_payload ~options ~source (Payload.of_string s)

(** Parses a JSON file directly from disk into {!t}.
    @param options Optional parser profile.
    @param path Filesystem path.
    @return [Ok value] or [Error Io] / [Error Parse]. *)
let of_file ?(options : Parse_options.t = Parse_options.strict) (path : string) :
    (t, Error.t) result =
  let pod = Parse_options.to_pod options in
  let* node = Error.lift_ffi (Raw_ffi.ocaml_serde_json_parse_file path pod) in
  protect
    ~finally:(fun () -> close_raw_node node)
    (fun () -> of_raw_node_impl node)

(** Serializes {!t} to a UTF-8 JSON string (compact, pretty, or RFC 8785 JCS canonical).
    @param pretty Pretty-print when [true] (defaults to [false]).
    @param canonical Emit RFC 8785 JCS canonical JSON when [true] (defaults to [false]).
    @param v JSON value.
    @return [Ok json_text] or [Error]. *)
let to_string ?(pretty : bool = false) ?(canonical : bool = false) (v : t) :
    (string, Error.t) result =
  let mode = if canonical then 2l else if pretty then 1l else 0l in
  let* node = to_raw_node_impl v in
  protect
    ~finally:(fun () -> close_raw_node node)
    (fun () -> Error.lift_ffi (Raw_ffi.ocaml_serde_json_serialize node mode))

(** Tests structural equality of two {!t} trees.
    @param a First JSON value.
    @param b Second JSON value.
    @return [true] if structurally equal. *)
let rec equal (a : t) (b : t) : bool =
  match (a, b) with
  | Null, Null -> true
  | Bool x, Bool y -> Bool.equal x y
  | Number x, Number y -> Number.equal x y
  | String x, String y -> String.equal x y
  | Array xs, Array ys -> List.equal equal xs ys
  | Object xs, Object ys ->
      List.equal
        (fun (k1, v1) (k2, v2) -> String.equal k1 k2 && equal v1 v2)
        xs ys
  | (Null | Bool _ | Number _ | String _ | Array _ | Object _), _ -> false

(** Pretty-prints a {!t} tree onto a [Format.formatter].
    @param fmt Destination formatter.
    @param v JSON value.
    @return [()]. *)
let pp (fmt : Format.formatter) (v : t) : unit =
  match to_string v with
  | Ok s -> Format.pp_print_string fmt s
  | Error _ -> Format.pp_print_string fmt "<invalid-json>"
