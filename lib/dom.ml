(** Phantom-typed, ref-counted, epoch-checked zero-copy C89 `JSON_Value *` DOM handles. *)

open Result_syntax

(** Phantom marker denoting exclusive/ref-counted root ownership. *)
type owned = |

(** Phantom marker denoting borrowed lifetime tied to a parent handle or C caller. *)
type borrowed = |

(** Phantom marker denoting read-only access. *)
type ro = |

(** Phantom marker denoting read-write mutable access. *)
type rw = |

(** Runtime JSON value classification on a live DOM node. *)
type kind =
  | Null  (** JSON [null]. *)
  | Bool  (** JSON boolean. *)
  | Number  (** JSON number. *)
  | String  (** JSON UTF-8 / binary-safe string. *)
  | Array  (** JSON array. *)
  | Object  (** JSON object. *)

(** Phantom-typed handle to a C89 `JSON_Value` DOM node (`('own, 'perm) t`). *)
type ('own, 'perm) t = {
  raw : Raw_ffi.ocaml_serde_node;  (** Underlying ref-counted C node handle. *)
}

(** Explicitly closes a DOM node handle (idempotent; GC also finalizes automatically).
    @param node DOM node handle.
    @return [Ok ()] or [Error e]. *)
let close (node : ('own, 'perm) t) : (unit, Error.t) result =
  Error.lift_ffi (Raw_ffi.ocaml_serde_node_close node.raw)

(** Checks whether [node] still wraps a non-closed C handle.
    @param node DOM node handle.
    @return [true] when live, [false] after {!close}. *)
let is_valid (node : ('own, 'perm) t) : bool =
  Raw_ffi.ocaml_serde_node_is_valid node.raw

(** Coerces any DOM handle to a read-only view without copying.
    @param node Source DOM handle.
    @return Read-only view sharing the same underlying handle. *)
let read_only (node : ('own, 'perm) t) : ('own, ro) t = { raw = node.raw }

(** Allocates an owned mutable [null] DOM node.
    @param () Unit argument.
    @return [Ok node] or [Error Memory]. *)
let null () : ((owned, rw) t, Error.t) result =
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_null ()) in
  { raw }

(** Allocates an owned mutable boolean DOM node.
    @param b Boolean value.
    @return [Ok node] or [Error Memory]. *)
let bool (b : bool) : ((owned, rw) t, Error.t) result =
  let+ raw =
    Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_bool (if b then 1l else 0l))
  in
  { raw }

(** Allocates an owned mutable signed 64-bit integer DOM node.
    @param n Signed 64-bit integer.
    @return [Ok node] or [Error Memory]. *)
let int64 (n : int64) : ((owned, rw) t, Error.t) result =
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_i64 n) in
  { raw }

(** Allocates an owned mutable integer DOM node from an OCaml [int].
    @param n Signed integer.
    @return [Ok node] or [Error Memory]. *)
let int (n : int) : ((owned, rw) t, Error.t) result = int64 (Int64.of_int n)

(** Allocates an owned mutable unsigned 64-bit integer DOM node.
    @param u Unsigned 64-bit integer.
    @return [Ok node] or [Error Memory]. *)
let uint64 (u : Int128.Uint64.t) : ((owned, rw) t, Error.t) result =
  let+ raw =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_node_new_u64 (Int128.Uint64.to_bits u))
  in
  { raw }

(** Allocates an owned mutable signed 128-bit integer DOM node.
    @param v Signed 128-bit integer.
    @return [Ok node] or [Error Memory]. *)
let int128 (v : Int128.t) : ((owned, rw) t, Error.t) result =
  let+ raw =
    Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_i128 (Int128.to_pod v))
  in
  { raw }

(** Allocates an owned mutable unsigned 128-bit integer DOM node.
    @param u Unsigned 128-bit integer.
    @return [Ok node] or [Error Memory]. *)
let uint128 (u : Int128.Uint128.t) : ((owned, rw) t, Error.t) result =
  let+ raw =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_node_new_u128 (Int128.Uint128.to_pod u))
  in
  { raw }

(** Allocates an owned mutable finite [float] DOM node (rejecting [NaN]/[Infinity]).
    @param f Finite floating-point value.
    @return [Ok node] or [Error Numeric_overflow] / [Error Memory]. *)
let float (f : float) : ((owned, rw) t, Error.t) result =
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_float f) in
  { raw }

(** Allocates an owned mutable raw numeric lexeme DOM node.
    @param lexeme Valid RFC 8259 numeric literal.
    @return [Ok node] or [Error Parse] / [Error Memory]. *)
let raw_number (lexeme : string) : ((owned, rw) t, Error.t) result =
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_raw_number lexeme) in
  { raw }

(** Allocates an owned mutable 38-digit decimal DOM node.
    @param d Decimal value.
    @return [Ok node] or [Error Numeric_overflow] / [Error Memory]. *)
let decimal (d : Decimal.t) : ((owned, rw) t, Error.t) result =
  let* num = Number.of_decimal d in
  let* lex = Number.to_lexeme num in
  raw_number lex

(** Allocates an owned mutable binary-safe byte-buffer DOM node.
    @param b Bytes buffer.
    @return [Ok node] or [Error Memory]. *)
let bytes (b : bytes) : ((owned, rw) t, Error.t) result =
  let+ raw =
    Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_bytes b (Bytes.length b))
  in
  { raw }

(** Allocates an owned mutable binary-safe string DOM node (preserving embedded NULs).
    @param s String value.
    @return [Ok node] or [Error Memory]. *)
let string (s : string) : ((owned, rw) t, Error.t) result =
  bytes (Bytes.of_string s)

(** Allocates an owned mutable empty JSON object DOM node.
    @param () Unit argument.
    @return [Ok node] or [Error Memory]. *)
let empty_object () : ((owned, rw) t, Error.t) result =
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_object ()) in
  { raw }

(** Allocates an owned mutable empty JSON array DOM node.
    @param () Unit argument.
    @return [Ok node] or [Error Memory]. *)
let empty_array () : ((owned, rw) t, Error.t) result =
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_node_new_array ()) in
  { raw }

(** Deep-copies any live DOM node into an independent owned mutable root.
    @param node Source DOM node.
    @return [Ok copy] or [Error e]. *)
let deep_copy (node : ('own, 'perm) t) : ((owned, rw) t, Error.t) result =
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_node_deep_copy node.raw) in
  { raw }

(** Tests structural equality of two live DOM nodes in C without OCaml allocation.
    @param a First DOM node.
    @param b Second DOM node.
    @return [Ok true] if equal, [Ok false] if distinct, or [Error e] on invalid handle. *)
let equals (a : ('o1, 'p1) t) (b : ('o2, 'p2) t) : (bool, Error.t) result =
  let+ eq_flag = Error.lift_ffi (Raw_ffi.ocaml_serde_node_equals a.raw b.raw) in
  not (Int32.equal eq_flag 0l)

(** Queries the runtime {!kind} of [node].
    @param node DOM node handle.
    @return [Ok k] or [Error e]. *)
let get_kind (node : ('own, 'perm) t) : (kind, Error.t) result =
  let module JK = Raw_ffi.Ocaml_serde_json_kind in
  let+ k_i32 = Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_kind node.raw) in
  let k = Int32.to_int k_i32 in
  if Int.equal k JK.ocaml_serde_json_null then Null
  else if Int.equal k JK.ocaml_serde_json_bool then Bool
  else if Int.equal k JK.ocaml_serde_json_number then Number
  else if Int.equal k JK.ocaml_serde_json_string then String
  else if Int.equal k JK.ocaml_serde_json_array then Array
  else Object

(** Reads a boolean from [node].
    @param node Boolean DOM node.
    @return [Ok b] or [Error Type_mismatch]. *)
let get_bool (node : ('own, 'perm) t) : (bool, Error.t) result =
  let+ b = Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_bool node.raw) in
  not (Int32.equal b 0l)

(** Reads a signed [int64] from [node].
    @param node Number DOM node.
    @return [Ok i64] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
let get_int64 (node : ('own, 'perm) t) : (int64, Error.t) result =
  Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_i64 node.raw)

(** Reads an OCaml [int] from [node].
    @param node Number DOM node.
    @return [Ok n] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
let get_int (node : ('own, 'perm) t) : (int, Error.t) result =
  let* i64 = get_int64 node in
  Number.to_int (Number.Int64 i64)

(** Reads an IEEE-754 [float] from [node].
    @param node Number DOM node.
    @return [Ok f] or [Error Type_mismatch]. *)
let get_float (node : ('own, 'perm) t) : (float, Error.t) result =
  Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_float node.raw)

(** Reads an unsigned 64-bit integer from [node].
    @param node Number DOM node.
    @return [Ok u64] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
let get_uint64 (node : ('own, 'perm) t) : (Int128.Uint64.t, Error.t) result =
  let+ bits = Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_u64 node.raw) in
  Int128.Uint64.of_bits bits

(** Reads a signed 128-bit integer from [node].
    @param node Number DOM node.
    @return [Ok i128] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
let get_int128 (node : ('own, 'perm) t) : (Int128.t, Error.t) result =
  let+ pod = Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_i128 node.raw) in
  Int128.of_pod pod

(** Reads an unsigned 128-bit integer from [node].
    @param node Number DOM node.
    @return [Ok u128] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
let get_uint128 (node : ('own, 'perm) t) : (Int128.Uint128.t, Error.t) result =
  let+ pod = Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_u128 node.raw) in
  Int128.Uint128.of_pod pod

(** Reads an exact 38-digit {!Decimal.t} from [node].
    @param node Number DOM node.
    @return [Ok dec] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
let get_decimal (node : ('own, 'perm) t) : (Decimal.t, Error.t) result =
  let* lex =
    Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_raw_number node.raw)
  in
  Decimal.of_string lex

(** Reads a lossless {!Number.t} from [node] preserving exact numeric storage subtype.
    @param node Number DOM node.
    @return [Ok num] or [Error Type_mismatch]. *)
let get_number (node : ('own, 'perm) t) : (Number.t, Error.t) result =
  let* jv = Json_value.Internal.of_raw_node node.raw in
  Json_value.as_number jv

(** Reads binary-safe [bytes] from a JSON string DOM node.
    @param node String DOM node.
    @return [Ok bytes] or [Error Type_mismatch]. *)
let get_bytes (node : ('own, 'perm) t) : (bytes, Error.t) result =
  Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_bytes node.raw)

(** Reads a binary-safe OCaml [string] from a JSON string DOM node.
    @param node String DOM node.
    @return [Ok str] or [Error Type_mismatch]. *)
let get_string (node : ('own, 'perm) t) : (string, Error.t) result =
  let+ bs = get_bytes node in
  String.of_bytes bs

(** Queries source location coordinates attached to a parsed DOM node.
    @param source Optional source label.
    @param node DOM node handle.
    @return [Ok span] or [Error e]. *)
let get_span ?(source : string = "<json>") (node : ('own, 'perm) t) :
    (Span.t, Error.t) result =
  let+ pod = Error.lift_ffi (Raw_ffi.ocaml_serde_node_get_location node.raw) in
  Span.of_loc_pod ~source pod

(** Materializes a C DOM tree into a pure OCaml {!Json_value.t} AST.
    @param node Source DOM node.
    @return [Ok jv] or [Error e]. *)
let to_json_value (node : ('own, 'perm) t) : (Json_value.t, Error.t) result =
  Json_value.Internal.of_raw_node node.raw

(** Allocates a C DOM tree from a pure OCaml {!Json_value.t} AST.
    @param jv Source JSON AST.
    @return [Ok node] or [Error e]. *)
let of_json_value (jv : Json_value.t) : ((owned, rw) t, Error.t) result =
  let+ raw = Json_value.Internal.to_raw_node jv in
  { raw }

(** Parses a {!Payload.t} slice into an owned mutable DOM tree (releasing domain lock on [Bigstring_slice]).
    @param options Optional parser configuration (defaults to {!Parse_options.strict}).
    @param source Optional source label for error spans.
    @param payload Input byte/string/bigstring slice.
    @return [Ok node] or structured [Error e] with line/column/offset {!Span.t}. *)
let parse ?(options : Parse_options.t = Parse_options.strict)
    ?(source : string = "<input>") (payload : Payload.t) :
    ((owned, rw) t, Error.t) result =
  let pod = Parse_options.to_pod options in
  let raw_res =
    match payload with
    | Payload.Bigstring_slice { buf; pos; len } ->
        Raw_ffi.ocaml_serde_json_parse_bigstring buf pos len pod
    | Payload.String_slice _ | Payload.Bytes_slice _ ->
        let bs = Payload.to_bytes payload in
        Raw_ffi.ocaml_serde_json_parse_slice bs (Bytes.length bs) pod
  in
  let+ raw, err_pod = Error.lift_ffi raw_res in
  let _ = Span.of_parse_err_pod ~source err_pod in
  { raw }

(** Parses an UTF-8 JSON / JSONC [string] into an owned mutable DOM tree.
    @param options Optional parser configuration (defaults to {!Parse_options.strict}).
    @param source Optional source label.
    @param s Input JSON text.
    @return [Ok node] or [Error e]. *)
let parse_string ?(options : Parse_options.t = Parse_options.strict)
    ?(source : string = "<string>") (s : string) :
    ((owned, rw) t, Error.t) result =
  parse ~options ~source (Payload.of_string s)

(** Parses a JSON file directly from disk while releasing the OCaml 5 domain lock.
    @param options Optional parser configuration.
    @param path Filesystem path.
    @return [Ok node] or [Error Io] / [Error Parse]. *)
let parse_file ?(options : Parse_options.t = Parse_options.strict)
    (path : string) : ((owned, rw) t, Error.t) result =
  let pod = Parse_options.to_pod options in
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_json_parse_file path pod) in
  { raw }

(** Serializes [node] to a UTF-8 JSON string (compact, pretty, or RFC 8785 JCS canonical).
    @param pretty Pretty-print with indentation when [true] (defaults to [false]).
    @param canonical Emit RFC 8785 JCS canonical form when [true] (overrides [pretty]; defaults to [false]).
    @param node DOM node handle.
    @return [Ok json_str] or [Error e]. *)
let to_string ?(pretty : bool = false) ?(canonical : bool = false)
    (node : ('own, 'perm) t) : (string, Error.t) result =
  let mode = if canonical then 2l else if pretty then 1l else 0l in
  Error.lift_ffi (Raw_ffi.ocaml_serde_json_serialize node.raw mode)

(** Serializes [node] directly into a caller-provided {!Payload.bigstring} slice while releasing the domain lock.
    @param pretty Pretty-print when [true].
    @param canonical RFC 8785 JCS canonical when [true].
    @param offset Starting byte offset in [bs] (defaults to [0]).
    @param len Optional capacity limit (defaults to remaining [bs] length).
    @param node DOM node handle.
    @param bs Destination bigstring.
    @return [Ok bytes_written] or [Error Buffer_too_small] / [Error Out_of_bounds]. *)
let serialize_to_bigstring ?(pretty : bool = false) ?(canonical : bool = false)
    ?(offset : int = 0) ?(len : int option) (node : ('own, 'perm) t)
    (bs : Payload.bigstring) : (int, Error.t) result =
  let dim = Bigarray.Array1.dim bs in
  let actual_cap = match len with Some c -> c | None -> dim - offset in
  if offset < 0 || actual_cap < 0 || offset > dim - actual_cap then
    Error
      (Error.make Error.Out_of_bounds
         "Bigstring serialization slice out of bounds")
  else
    let mode = if canonical then 2l else if pretty then 1l else 0l in
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_json_serialize_bigstring node.raw mode bs offset
         actual_cap)

(** Writes [node] directly to a filesystem path while releasing the OCaml 5 domain lock.
    @param pretty Pretty-print when [true] (defaults to [false]).
    @param path Destination file path.
    @param node DOM node handle.
    @return [Ok ()] or [Error Io]. *)
let write_file ?(pretty : bool = false) (path : string)
    (node : ('own, 'perm) t) : (unit, Error.t) result =
  Error.lift_ffi
    (Raw_ffi.ocaml_serde_json_write_file node.raw path
       (if pretty then 1l else 0l))

(** Ref-counted, epoch-checked view over a `JSON_Object` node. *)
module Obj = struct
  (** Phantom-typed JSON object handle. *)
  type ('own, 'perm) obj = {
    raw_obj : Raw_ffi.ocaml_serde_obj;  (** Underlying C object handle. *)
  }

  (** Obtains a JSON object handle from an object DOM node.
      @param node JSON object DOM node.
      @return [Ok obj] or [Error Type_mismatch]. *)
  let of_dom (node : ('own, 'perm) t) : (('own, 'perm) obj, Error.t) result =
    let+ raw_obj =
      Error.lift_ffi (Raw_ffi.ocaml_serde_node_as_object node.raw)
    in
    { raw_obj }

  (** Converts a JSON object handle back into a ref-counted DOM node handle.
      @param o JSON object handle.
      @return [Ok node] or [Error e]. *)
  let to_dom (o : ('own, 'perm) obj) : (('own, 'perm) t, Error.t) result =
    let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_obj_to_node o.raw_obj) in
    { raw }

  (** Releases a JSON object handle.
      @param o JSON object handle.
      @return [Ok ()] or [Error e]. *)
  let close (o : ('own, 'perm) obj) : (unit, Error.t) result =
    Error.lift_ffi (Raw_ffi.ocaml_serde_obj_close o.raw_obj)

  (** Queries the number of properties in [o].
      @param o JSON object handle.
      @return [Ok count] or [Error e]. *)
  let length (o : ('own, 'perm) obj) : (int, Error.t) result =
    Error.lift_ffi (Raw_ffi.ocaml_serde_obj_count o.raw_obj)

  (** Retrieves the [(key, borrowed_child)] entry at 0-based insertion index [idx].
      @param o JSON object handle.
      @param idx Zero-based index.
      @return [Ok (key, child)] or [Error Out_of_bounds]. *)
  let entry_at (o : ('own, 'perm) obj) (idx : int) :
      (string * (borrowed, 'perm) t, Error.t) result =
    let+ k, raw =
      Error.lift_ffi (Raw_ffi.ocaml_serde_obj_entry_at o.raw_obj idx)
    in
    (k, { raw })

  (** Checks whether exact property [key] exists in [o].
      @param o JSON object handle.
      @param key Property key.
      @return [Ok exists] or [Error e]. *)
  let has (o : ('own, 'perm) obj) (key : string) : (bool, Error.t) result =
    let+ flag = Error.lift_ffi (Raw_ffi.ocaml_serde_obj_has o.raw_obj key 0l) in
    not (Int32.equal flag 0l)

  (** Checks whether dot-separated path [dot_path] exists in [o].
      @param o JSON object handle.
      @param dot_path Dot-separated key path.
      @return [Ok exists] or [Error e]. *)
  let dothas (o : ('own, 'perm) obj) (dot_path : string) :
      (bool, Error.t) result =
    let+ flag =
      Error.lift_ffi (Raw_ffi.ocaml_serde_obj_has o.raw_obj dot_path 1l)
    in
    not (Int32.equal flag 0l)

  (** Looks up exact property [key] in [o].
      @param o JSON object handle.
      @param key Property key.
      @return [Ok child] or [Error Not_found]. *)
  let get (o : ('own, 'perm) obj) (key : string) :
      ((borrowed, 'perm) t, Error.t) result =
    let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_obj_get o.raw_obj key 0l) in
    { raw }

  (** Looks up optional exact property [key] in [o].
      @param o JSON object handle.
      @param key Property key.
      @return [Ok (Some child)], [Ok None], or [Error e] on invalid handle. *)
  let get_opt (o : ('own, 'perm) obj) (key : string) :
      ((borrowed, 'perm) t option, Error.t) result =
    match get o key with
    | Ok ch -> Ok (Some ch)
    | Error e ->
        if Error.code_equal e.Error.code Error.Not_found then Ok None
        else Error e

  (** Looks up dot-separated path [dot_path] in [o].
      @param o JSON object handle.
      @param dot_path Dot-separated key path.
      @return [Ok child] or [Error Not_found]. *)
  let dotget (o : ('own, 'perm) obj) (dot_path : string) :
      ((borrowed, 'perm) t, Error.t) result =
    let+ raw =
      Error.lift_ffi (Raw_ffi.ocaml_serde_obj_get o.raw_obj dot_path 1l)
    in
    { raw }

  (** Sets or replaces property [key] on mutable [o] with a deep copy of [v].
      @param o Mutable JSON object handle.
      @param key Property key.
      @param v Value DOM node to copy into [o].
      @return [Ok ()] or [Error Borrowed_immutable] / [Error e]. *)
  let set (o : ('own, rw) obj) (key : string) (v : ('o2, 'p2) t) :
      (unit, Error.t) result =
    Error.lift_ffi (Raw_ffi.ocaml_serde_obj_set o.raw_obj key 0l v.raw)

  (** Sets or replaces dot-separated path [dot_path] on mutable [o] with a deep copy of [v].
      @param o Mutable JSON object handle.
      @param dot_path Dot-separated key path.
      @param v Value DOM node to copy into [o].
      @return [Ok ()] or [Error e]. *)
  let dotset (o : ('own, rw) obj) (dot_path : string) (v : ('o2, 'p2) t) :
      (unit, Error.t) result =
    Error.lift_ffi (Raw_ffi.ocaml_serde_obj_set o.raw_obj dot_path 1l v.raw)

  (** Removes exact property [key] from mutable [o], bumping mutation epoch.
      @param o Mutable JSON object handle.
      @param key Property key.
      @return [Ok ()] or [Error Not_found] / [Error Borrowed_immutable]. *)
  let remove (o : ('own, rw) obj) (key : string) : (unit, Error.t) result =
    Error.lift_ffi (Raw_ffi.ocaml_serde_obj_remove o.raw_obj key 0l)

  (** Removes dot-separated path [dot_path] from mutable [o], bumping mutation epoch.
      @param o Mutable JSON object handle.
      @param dot_path Dot-separated key path.
      @return [Ok ()] or [Error Not_found] / [Error Borrowed_immutable]. *)
  let dotremove (o : ('own, rw) obj) (dot_path : string) :
      (unit, Error.t) result =
    Error.lift_ffi (Raw_ffi.ocaml_serde_obj_remove o.raw_obj dot_path 1l)

  (** Clears all entries from mutable [o], bumping mutation epoch.
      @param o Mutable JSON object handle.
      @return [Ok ()] or [Error Borrowed_immutable]. *)
  let clear (o : ('own, rw) obj) : (unit, Error.t) result =
    Error.lift_ffi (Raw_ffi.ocaml_serde_obj_clear o.raw_obj)

  (** Collects all entries of [o] in insertion order.
      @param o JSON object handle.
      @return [Ok [(k, child); ...]] or [Error e]. *)
  let to_list (o : ('own, 'perm) obj) :
      ((string * (borrowed, 'perm) t) list, Error.t) result =
    let* cnt = length o in
    let rec loop idx acc =
      if idx >= cnt then Ok (List.rev acc)
      else
        let* kv = entry_at o idx in
        loop (idx + 1) (kv :: acc)
    in
    loop 0 []

  (** Lists all property keys in insertion order.
      @param o JSON object handle.
      @return [Ok keys] or [Error e]. *)
  let keys (o : ('own, 'perm) obj) : (string list, Error.t) result =
    let* cnt = length o in
    let rec loop idx acc =
      if idx >= cnt then Ok (List.rev acc)
      else
        let* k, ch = entry_at o idx in
        let* () = Error.lift_ffi (Raw_ffi.ocaml_serde_node_close ch.raw) in
        loop (idx + 1) (k :: acc)
    in
    loop 0 []

  (** Streams [(key, child)] entries lazily as an OCaml 5.5 {!Seq.t}.
      @param o JSON object handle.
      @return Lazy sequence of entry results. *)
  let to_seq (o : ('own, 'perm) obj) :
      (string * (borrowed, 'perm) t, Error.t) result Seq.t =
    let seq () =
      match length o with
      | Error e -> Seq.Cons (Error e, Seq.empty)
      | Ok cnt ->
          let rec step idx () =
            if idx >= cnt then Seq.Nil
            else Seq.Cons (entry_at o idx, step (idx + 1))
          in
          step 0 ()
    in
    seq
end

(** Ref-counted, epoch-checked view over a `JSON_Array` node. *)
module Arr = struct
  (** Phantom-typed JSON array handle. *)
  type ('own, 'perm) arr = {
    raw_arr : Raw_ffi.ocaml_serde_arr;  (** Underlying C array handle. *)
  }

  (** Obtains a JSON array handle from an array DOM node.
      @param node JSON array DOM node.
      @return [Ok arr] or [Error Type_mismatch]. *)
  let of_dom (node : ('own, 'perm) t) : (('own, 'perm) arr, Error.t) result =
    let+ raw_arr =
      Error.lift_ffi (Raw_ffi.ocaml_serde_node_as_array node.raw)
    in
    { raw_arr }

  (** Converts a JSON array handle back into a ref-counted DOM node handle.
      @param a JSON array handle.
      @return [Ok node] or [Error e]. *)
  let to_dom (a : ('own, 'perm) arr) : (('own, 'perm) t, Error.t) result =
    let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_arr_to_node a.raw_arr) in
    { raw }

  (** Releases a JSON array handle.
      @param a JSON array handle.
      @return [Ok ()] or [Error e]. *)
  let close (a : ('own, 'perm) arr) : (unit, Error.t) result =
    Error.lift_ffi (Raw_ffi.ocaml_serde_arr_close a.raw_arr)

  (** Queries the element count of [a].
      @param a JSON array handle.
      @return [Ok len] or [Error e]. *)
  let length (a : ('own, 'perm) arr) : (int, Error.t) result =
    Error.lift_ffi (Raw_ffi.ocaml_serde_arr_count a.raw_arr)

  (** Retrieves a ref-counted child handle at 0-based index [idx].
      @param a JSON array handle.
      @param idx Zero-based index.
      @return [Ok child] or [Error Out_of_bounds]. *)
  let get (a : ('own, 'perm) arr) (idx : int) :
      ((borrowed, 'perm) t, Error.t) result =
    let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_arr_get a.raw_arr idx) in
    { raw }

  (** Appends a deep copy of [v] to mutable [a].
      @param a Mutable JSON array handle.
      @param v Element node to append.
      @return [Ok ()] or [Error Borrowed_immutable] / [Error e]. *)
  let append (a : ('own, rw) arr) (v : ('o2, 'p2) t) : (unit, Error.t) result =
    Error.lift_ffi (Raw_ffi.ocaml_serde_arr_append a.raw_arr v.raw)

  (** Inserts a deep copy of [v] at index [idx] in mutable [a].
      @param a Mutable JSON array handle.
      @param idx Insertion index ([0 <= idx <= length]).
      @param v Element node to insert.
      @return [Ok ()] or [Error Out_of_bounds] / [Error Borrowed_immutable]. *)
  let insert (a : ('own, rw) arr) (idx : int) (v : ('o2, 'p2) t) :
      (unit, Error.t) result =
    Error.lift_ffi (Raw_ffi.ocaml_serde_arr_insert a.raw_arr idx v.raw)

  (** Replaces element [idx] in mutable [a] with a deep copy of [v], bumping mutation epoch.
      @param a Mutable JSON array handle.
      @param idx Element index to replace.
      @param v Replacement node.
      @return [Ok ()] or [Error Out_of_bounds] / [Error Borrowed_immutable]. *)
  let replace (a : ('own, rw) arr) (idx : int) (v : ('o2, 'p2) t) :
      (unit, Error.t) result =
    Error.lift_ffi (Raw_ffi.ocaml_serde_arr_replace a.raw_arr idx v.raw)

  (** Removes element [idx] from mutable [a], bumping mutation epoch.
      @param a Mutable JSON array handle.
      @param idx Element index to remove.
      @return [Ok ()] or [Error Out_of_bounds] / [Error Borrowed_immutable]. *)
  let remove (a : ('own, rw) arr) (idx : int) : (unit, Error.t) result =
    Error.lift_ffi (Raw_ffi.ocaml_serde_arr_remove a.raw_arr idx)

  (** Clears all elements from mutable [a], bumping mutation epoch.
      @param a Mutable JSON array handle.
      @return [Ok ()] or [Error Borrowed_immutable]. *)
  let clear (a : ('own, rw) arr) : (unit, Error.t) result =
    Error.lift_ffi (Raw_ffi.ocaml_serde_arr_clear a.raw_arr)

  (** Collects all elements of [a] into a list of borrowed child handles.
      @param a JSON array handle.
      @return [Ok children] or [Error e]. *)
  let to_list (a : ('own, 'perm) arr) :
      ((borrowed, 'perm) t list, Error.t) result =
    let* cnt = length a in
    let rec loop idx acc =
      if idx >= cnt then Ok (List.rev acc)
      else
        let* item = get a idx in
        loop (idx + 1) (item :: acc)
    in
    loop 0 []

  (** Collects all elements of [a] into an array of borrowed child handles.
      @param a JSON array handle.
      @return [Ok children_arr] or [Error e]. *)
  let to_array (a : ('own, 'perm) arr) :
      ((borrowed, 'perm) t array, Error.t) result =
    let+ xs = to_list a in
    Array.of_list xs

  (** Streams array elements lazily as an OCaml 5.5 [Seq.t].
      @param a JSON array handle.
      @return Lazy sequence of element results. *)
  let to_seq (a : ('own, 'perm) arr) :
      ((borrowed, 'perm) t, Error.t) result Seq.t =
    let seq () =
      match length a with
      | Error e -> Seq.Cons (Error e, Seq.empty)
      | Ok cnt ->
          let rec step idx () =
            if idx >= cnt then Seq.Nil
            else Seq.Cons (get a idx, step (idx + 1))
          in
          step 0 ()
    in
    seq
end

(** Internal SDK FFI accessors for sibling `Ocaml_serde` modules. *)
module Internal = struct
  (** Unwraps the raw {!Raw_ffi.ocaml_serde_node} handle.
      @param node DOM handle.
      @return Underlying raw FFI node handle. *)
  let raw_node (node : ('own, 'perm) t) : Raw_ffi.ocaml_serde_node = node.raw

  (** Wraps a newly allocated raw node as [(owned, rw) t].
      @param raw Raw FFI node handle.
      @return Phantom-typed owned mutable DOM handle. *)
  let wrap_owned_rw (raw : Raw_ffi.ocaml_serde_node) : (owned, rw) t = { raw }

  (** Wraps a borrowed read-only raw node.
      @param raw Raw FFI node handle.
      @return Borrowed read-only DOM handle. *)
  let wrap_borrowed_ro (raw : Raw_ffi.ocaml_serde_node) : (borrowed, ro) t =
    { raw }

  (** Wraps a borrowed mutable raw node.
      @param raw Raw FFI node handle.
      @return Borrowed mutable DOM handle. *)
  let wrap_borrowed_rw (raw : Raw_ffi.ocaml_serde_node) : (borrowed, rw) t =
    { raw }

  (** Wraps a child/borrowed raw node with inherited permission.
      @param raw Raw FFI node handle.
      @return Borrowed DOM handle. *)
  let wrap_borrowed (raw : Raw_ffi.ocaml_serde_node) : (borrowed, 'perm) t =
    { raw }
end
