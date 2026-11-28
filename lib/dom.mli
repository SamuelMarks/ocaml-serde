(** Phantom-typed, ref-counted, epoch-checked zero-copy C89 `JSON_Value *` DOM handles. *)

(** Phantom marker denoting exclusive/ref-counted root ownership. *)
type owned

(** Phantom marker denoting borrowed lifetime tied to a parent handle or C caller. *)
type borrowed

(** Phantom marker denoting read-only access. *)
type ro

(** Phantom marker denoting read-write mutable access. *)
type rw

(** Runtime JSON value classification on a live DOM node. *)
type kind =
  | Null  (** JSON [null]. *)
  | Bool  (** JSON boolean. *)
  | Number  (** JSON number. *)
  | String  (** JSON UTF-8 / binary-safe string. *)
  | Array  (** JSON array. *)
  | Object  (** JSON object. *)

(** Phantom-typed handle to a C89 `JSON_Value` DOM node (`('own, 'perm) t`). *)
type ('own, 'perm) t

(** Explicitly closes a DOM node handle (idempotent; GC also finalizes automatically).
    @param node DOM node handle.
    @return [Ok ()] or [Error e]. *)
val close : ('own, 'perm) t -> (unit, Error.t) result

(** Checks whether [node] still wraps a non-closed C handle.
    @param node DOM node handle.
    @return [true] when live, [false] after {!close}. *)
val is_valid : ('own, 'perm) t -> bool

(** Coerces any DOM handle to a read-only view without copying.
    @param node Source DOM handle.
    @return Read-only view sharing the same underlying handle. *)
val read_only : ('own, 'perm) t -> ('own, ro) t

(** Allocates an owned mutable [null] DOM node.
    @param () Unit argument.
    @return [Ok node] or [Error Memory]. *)
val null : unit -> ((owned, rw) t, Error.t) result

(** Allocates an owned mutable boolean DOM node.
    @param b Boolean value.
    @return [Ok node] or [Error Memory]. *)
val bool : bool -> ((owned, rw) t, Error.t) result

(** Allocates an owned mutable integer DOM node from an OCaml [int].
    @param n Signed integer.
    @return [Ok node] or [Error Memory]. *)
val int : int -> ((owned, rw) t, Error.t) result

(** Allocates an owned mutable signed 64-bit integer DOM node.
    @param n Signed 64-bit integer.
    @return [Ok node] or [Error Memory]. *)
val int64 : int64 -> ((owned, rw) t, Error.t) result

(** Allocates an owned mutable unsigned 64-bit integer DOM node.
    @param u Unsigned 64-bit integer.
    @return [Ok node] or [Error Memory]. *)
val uint64 : Int128.Uint64.t -> ((owned, rw) t, Error.t) result

(** Allocates an owned mutable signed 128-bit integer DOM node.
    @param v Signed 128-bit integer.
    @return [Ok node] or [Error Memory]. *)
val int128 : Int128.t -> ((owned, rw) t, Error.t) result

(** Allocates an owned mutable unsigned 128-bit integer DOM node.
    @param u Unsigned 128-bit integer.
    @return [Ok node] or [Error Memory]. *)
val uint128 : Int128.Uint128.t -> ((owned, rw) t, Error.t) result

(** Allocates an owned mutable finite [float] DOM node (rejecting [NaN]/[Infinity]).
    @param f Finite floating-point value.
    @return [Ok node] or [Error Numeric_overflow] / [Error Memory]. *)
val float : float -> ((owned, rw) t, Error.t) result

(** Allocates an owned mutable 38-digit decimal DOM node.
    @param d Decimal value.
    @return [Ok node] or [Error Numeric_overflow] / [Error Memory]. *)
val decimal : Decimal.t -> ((owned, rw) t, Error.t) result

(** Allocates an owned mutable raw numeric lexeme DOM node.
    @param lexeme Valid RFC 8259 numeric literal.
    @return [Ok node] or [Error Parse] / [Error Memory]. *)
val raw_number : string -> ((owned, rw) t, Error.t) result

(** Allocates an owned mutable binary-safe string DOM node (preserving embedded NULs).
    @param s String value.
    @return [Ok node] or [Error Memory]. *)
val string : string -> ((owned, rw) t, Error.t) result

(** Allocates an owned mutable binary-safe byte-buffer DOM node.
    @param b Bytes buffer.
    @return [Ok node] or [Error Memory]. *)
val bytes : bytes -> ((owned, rw) t, Error.t) result

(** Allocates an owned mutable empty JSON object DOM node.
    @param () Unit argument.
    @return [Ok node] or [Error Memory]. *)
val empty_object : unit -> ((owned, rw) t, Error.t) result

(** Allocates an owned mutable empty JSON array DOM node.
    @param () Unit argument.
    @return [Ok node] or [Error Memory]. *)
val empty_array : unit -> ((owned, rw) t, Error.t) result

(** Deep-copies any live DOM node into an independent owned mutable root.
    @param node Source DOM node.
    @return [Ok copy] or [Error e]. *)
val deep_copy : ('own, 'perm) t -> ((owned, rw) t, Error.t) result

(** Tests structural equality of two live DOM nodes in C without OCaml allocation.
    @param a First DOM node.
    @param b Second DOM node.
    @return [Ok true] if equal, [Ok false] if distinct, or [Error e] on invalid handle. *)
val equals : ('o1, 'p1) t -> ('o2, 'p2) t -> (bool, Error.t) result

(** Queries the runtime {!kind} of [node].
    @param node DOM node handle.
    @return [Ok k] or [Error e]. *)
val get_kind : ('own, 'perm) t -> (kind, Error.t) result

(** Reads a boolean from [node].
    @param node Boolean DOM node.
    @return [Ok b] or [Error Type_mismatch]. *)
val get_bool : ('own, 'perm) t -> (bool, Error.t) result

(** Reads an OCaml [int] from [node].
    @param node Number DOM node.
    @return [Ok n] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
val get_int : ('own, 'perm) t -> (int, Error.t) result

(** Reads an IEEE-754 [float] from [node].
    @param node Number DOM node.
    @return [Ok f] or [Error Type_mismatch]. *)
val get_float : ('own, 'perm) t -> (float, Error.t) result

(** Reads a signed [int64] from [node].
    @param node Number DOM node.
    @return [Ok i64] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
val get_int64 : ('own, 'perm) t -> (int64, Error.t) result

(** Reads an unsigned 64-bit integer from [node].
    @param node Number DOM node.
    @return [Ok u64] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
val get_uint64 : ('own, 'perm) t -> (Int128.Uint64.t, Error.t) result

(** Reads a signed 128-bit integer from [node].
    @param node Number DOM node.
    @return [Ok i128] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
val get_int128 : ('own, 'perm) t -> (Int128.t, Error.t) result

(** Reads an unsigned 128-bit integer from [node].
    @param node Number DOM node.
    @return [Ok u128] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
val get_uint128 : ('own, 'perm) t -> (Int128.Uint128.t, Error.t) result

(** Reads an exact 38-digit {!Decimal.t} from [node].
    @param node Number DOM node.
    @return [Ok dec] or [Error Type_mismatch] / [Error Numeric_overflow]. *)
val get_decimal : ('own, 'perm) t -> (Decimal.t, Error.t) result

(** Reads a lossless {!Number.t} from [node] preserving exact numeric storage subtype.
    @param node Number DOM node.
    @return [Ok num] or [Error Type_mismatch]. *)
val get_number : ('own, 'perm) t -> (Number.t, Error.t) result

(** Reads binary-safe [bytes] from a JSON string DOM node.
    @param node String DOM node.
    @return [Ok bytes] or [Error Type_mismatch]. *)
val get_bytes : ('own, 'perm) t -> (bytes, Error.t) result

(** Reads a binary-safe OCaml [string] from a JSON string DOM node.
    @param node String DOM node.
    @return [Ok str] or [Error Type_mismatch]. *)
val get_string : ('own, 'perm) t -> (string, Error.t) result

(** Queries source location coordinates attached to a parsed DOM node.
    @param source Optional source label.
    @param node DOM node handle.
    @return [Ok span] or [Error e]. *)
val get_span : ?source:string -> ('own, 'perm) t -> (Span.t, Error.t) result

(** Materializes a C DOM tree into a pure OCaml {!Json_value.t} AST.
    @param node Source DOM node.
    @return [Ok jv] or [Error e]. *)
val to_json_value : ('own, 'perm) t -> (Json_value.t, Error.t) result

(** Allocates a C DOM tree from a pure OCaml {!Json_value.t} AST.
    @param jv Source JSON AST.
    @return [Ok node] or [Error e]. *)
val of_json_value : Json_value.t -> ((owned, rw) t, Error.t) result

(** Parses a {!Payload.t} slice into an owned mutable DOM tree (releasing domain lock on [Bigstring_slice]).
    @param options Optional parser configuration (defaults to {!Parse_options.strict}).
    @param source Optional source label for error spans.
    @param payload Input byte/string/bigstring slice.
    @return [Ok node] or structured [Error e] with line/column/offset {!Span.t}. *)
val parse :
  ?options:Parse_options.t ->
  ?source:string ->
  Payload.t ->
  ((owned, rw) t, Error.t) result

(** Parses an UTF-8 JSON / JSONC [string] into an owned mutable DOM tree.
    @param options Optional parser configuration (defaults to {!Parse_options.strict}).
    @param source Optional source label.
    @param s Input JSON text.
    @return [Ok node] or [Error e]. *)
val parse_string :
  ?options:Parse_options.t ->
  ?source:string ->
  string ->
  ((owned, rw) t, Error.t) result

(** Parses a JSON file directly from disk while releasing the OCaml 5 domain lock.
    @param options Optional parser configuration.
    @param path Filesystem path.
    @return [Ok node] or [Error Io] / [Error Parse]. *)
val parse_file :
  ?options:Parse_options.t -> string -> ((owned, rw) t, Error.t) result

(** Serializes [node] to a UTF-8 JSON string (compact, pretty, or RFC 8785 JCS canonical).
    @param pretty Pretty-print with indentation when [true] (defaults to [false]).
    @param canonical Emit RFC 8785 JCS canonical form when [true] (overrides [pretty]; defaults to [false]).
    @param node DOM node handle.
    @return [Ok json_str] or [Error e]. *)
val to_string :
  ?pretty:bool ->
  ?canonical:bool ->
  ('own, 'perm) t ->
  (string, Error.t) result

(** Serializes [node] directly into a caller-provided {!Payload.bigstring} slice while releasing the domain lock.
    @param pretty Pretty-print when [true].
    @param canonical RFC 8785 JCS canonical when [true].
    @param offset Starting byte offset in [bs] (defaults to [0]).
    @param len Optional capacity limit (defaults to remaining [bs] length).
    @param node DOM node handle.
    @param bs Destination bigstring.
    @return [Ok bytes_written] or [Error Buffer_too_small] / [Error Out_of_bounds]. *)
val serialize_to_bigstring :
  ?pretty:bool ->
  ?canonical:bool ->
  ?offset:int ->
  ?len:int ->
  ('own, 'perm) t ->
  Payload.bigstring ->
  (int, Error.t) result

(** Writes [node] directly to a filesystem path while releasing the OCaml 5 domain lock.
    @param pretty Pretty-print when [true] (defaults to [false]).
    @param path Destination file path.
    @param node DOM node handle.
    @return [Ok ()] or [Error Io]. *)
val write_file :
  ?pretty:bool -> string -> ('own, 'perm) t -> (unit, Error.t) result

(** Ref-counted, epoch-checked view over a `JSON_Object` node. *)
module Obj : sig
  (** Phantom-typed JSON object handle. *)
  type ('own, 'perm) obj

  (** Obtains a JSON object handle from an object DOM node.
      @param node JSON object DOM node.
      @return [Ok obj] or [Error Type_mismatch]. *)
  val of_dom : ('own, 'perm) t -> (('own, 'perm) obj, Error.t) result

  (** Converts a JSON object handle back into a ref-counted DOM node handle.
      @param o JSON object handle.
      @return [Ok node] or [Error e]. *)
  val to_dom : ('own, 'perm) obj -> (('own, 'perm) t, Error.t) result

  (** Releases a JSON object handle.
      @param o JSON object handle.
      @return [Ok ()] or [Error e]. *)
  val close : ('own, 'perm) obj -> (unit, Error.t) result

  (** Queries the number of properties in [o].
      @param o JSON object handle.
      @return [Ok count] or [Error e]. *)
  val length : ('own, 'perm) obj -> (int, Error.t) result

  (** Retrieves the [(key, borrowed_child)] entry at 0-based insertion index [idx].
      @param o JSON object handle.
      @param idx Zero-based index.
      @return [Ok (key, child)] or [Error Out_of_bounds]. *)
  val entry_at :
    ('own, 'perm) obj -> int -> (string * (borrowed, 'perm) t, Error.t) result

  (** Checks whether exact property [key] exists in [o].
      @param o JSON object handle.
      @param key Property key.
      @return [Ok exists] or [Error e]. *)
  val has : ('own, 'perm) obj -> string -> (bool, Error.t) result

  (** Checks whether dot-separated path [dot_path] exists in [o].
      @param o JSON object handle.
      @param dot_path Dot-separated key path.
      @return [Ok exists] or [Error e]. *)
  val dothas : ('own, 'perm) obj -> string -> (bool, Error.t) result

  (** Looks up exact property [key] in [o].
      @param o JSON object handle.
      @param key Property key.
      @return [Ok child] or [Error Not_found]. *)
  val get : ('own, 'perm) obj -> string -> ((borrowed, 'perm) t, Error.t) result

  (** Looks up optional exact property [key] in [o].
      @param o JSON object handle.
      @param key Property key.
      @return [Ok (Some child)], [Ok None], or [Error e] on invalid handle. *)
  val get_opt :
    ('own, 'perm) obj -> string -> ((borrowed, 'perm) t option, Error.t) result

  (** Looks up dot-separated path [dot_path] in [o].
      @param o JSON object handle.
      @param dot_path Dot-separated key path.
      @return [Ok child] or [Error Not_found]. *)
  val dotget :
    ('own, 'perm) obj -> string -> ((borrowed, 'perm) t, Error.t) result

  (** Sets or replaces property [key] on mutable [o] with a deep copy of [v].
      @param o Mutable JSON object handle.
      @param key Property key.
      @param v Value DOM node to copy into [o].
      @return [Ok ()] or [Error Borrowed_immutable] / [Error e]. *)
  val set : ('own, rw) obj -> string -> ('o2, 'p2) t -> (unit, Error.t) result

  (** Sets or replaces dot-separated path [dot_path] on mutable [o] with a deep copy of [v].
      @param o Mutable JSON object handle.
      @param dot_path Dot-separated key path.
      @param v Value DOM node to copy into [o].
      @return [Ok ()] or [Error e]. *)
  val dotset :
    ('own, rw) obj -> string -> ('o2, 'p2) t -> (unit, Error.t) result

  (** Removes exact property [key] from mutable [o], bumping mutation epoch.
      @param o Mutable JSON object handle.
      @param key Property key.
      @return [Ok ()] or [Error Not_found] / [Error Borrowed_immutable]. *)
  val remove : ('own, rw) obj -> string -> (unit, Error.t) result

  (** Removes dot-separated path [dot_path] from mutable [o], bumping mutation epoch.
      @param o Mutable JSON object handle.
      @param dot_path Dot-separated key path.
      @return [Ok ()] or [Error Not_found] / [Error Borrowed_immutable]. *)
  val dotremove : ('own, rw) obj -> string -> (unit, Error.t) result

  (** Clears all entries from mutable [o], bumping mutation epoch.
      @param o Mutable JSON object handle.
      @return [Ok ()] or [Error Borrowed_immutable]. *)
  val clear : ('own, rw) obj -> (unit, Error.t) result

  (** Collects all entries of [o] in insertion order.
      @param o JSON object handle.
      @return [Ok [(k, child); ...]] or [Error e]. *)
  val to_list :
    ('own, 'perm) obj -> ((string * (borrowed, 'perm) t) list, Error.t) result

  (** Lists all property keys in insertion order.
      @param o JSON object handle.
      @return [Ok keys] or [Error e]. *)
  val keys : ('own, 'perm) obj -> (string list, Error.t) result

  (** Streams [(key, child)] entries lazily as an OCaml 5.5 [Seq.t].
      @param o JSON object handle.
      @return Lazy sequence of entry results. *)
  val to_seq :
    ('own, 'perm) obj -> (string * (borrowed, 'perm) t, Error.t) result Seq.t
end

(** Ref-counted, epoch-checked view over a `JSON_Array` node. *)
module Arr : sig
  (** Phantom-typed JSON array handle. *)
  type ('own, 'perm) arr

  (** Obtains a JSON array handle from an array DOM node.
      @param node JSON array DOM node.
      @return [Ok arr] or [Error Type_mismatch]. *)
  val of_dom : ('own, 'perm) t -> (('own, 'perm) arr, Error.t) result

  (** Converts a JSON array handle back into a ref-counted DOM node handle.
      @param a JSON array handle.
      @return [Ok node] or [Error e]. *)
  val to_dom : ('own, 'perm) arr -> (('own, 'perm) t, Error.t) result

  (** Releases a JSON array handle.
      @param a JSON array handle.
      @return [Ok ()] or [Error e]. *)
  val close : ('own, 'perm) arr -> (unit, Error.t) result

  (** Queries the element count of [a].
      @param a JSON array handle.
      @return [Ok len] or [Error e]. *)
  val length : ('own, 'perm) arr -> (int, Error.t) result

  (** Retrieves a ref-counted child handle at 0-based index [idx].
      @param a JSON array handle.
      @param idx Zero-based index.
      @return [Ok child] or [Error Out_of_bounds]. *)
  val get : ('own, 'perm) arr -> int -> ((borrowed, 'perm) t, Error.t) result

  (** Appends a deep copy of [v] to mutable [a].
      @param a Mutable JSON array handle.
      @param v Element node to append.
      @return [Ok ()] or [Error Borrowed_immutable] / [Error e]. *)
  val append : ('own, rw) arr -> ('o2, 'p2) t -> (unit, Error.t) result

  (** Inserts a deep copy of [v] at index [idx] in mutable [a].
      @param a Mutable JSON array handle.
      @param idx Insertion index ([0 <= idx <= length]).
      @param v Element node to insert.
      @return [Ok ()] or [Error Out_of_bounds] / [Error Borrowed_immutable]. *)
  val insert : ('own, rw) arr -> int -> ('o2, 'p2) t -> (unit, Error.t) result

  (** Replaces element [idx] in mutable [a] with a deep copy of [v], bumping mutation epoch.
      @param a Mutable JSON array handle.
      @param idx Element index to replace.
      @param v Replacement node.
      @return [Ok ()] or [Error Out_of_bounds] / [Error Borrowed_immutable]. *)
  val replace : ('own, rw) arr -> int -> ('o2, 'p2) t -> (unit, Error.t) result

  (** Removes element [idx] from mutable [a], bumping mutation epoch.
      @param a Mutable JSON array handle.
      @param idx Element index to remove.
      @return [Ok ()] or [Error Out_of_bounds] / [Error Borrowed_immutable]. *)
  val remove : ('own, rw) arr -> int -> (unit, Error.t) result

  (** Clears all elements from mutable [a], bumping mutation epoch.
      @param a Mutable JSON array handle.
      @return [Ok ()] or [Error Borrowed_immutable]. *)
  val clear : ('own, rw) arr -> (unit, Error.t) result

  (** Collects all elements of [a] into a list of borrowed child handles.
      @param a JSON array handle.
      @return [Ok children] or [Error e]. *)
  val to_list :
    ('own, 'perm) arr -> ((borrowed, 'perm) t list, Error.t) result

  (** Collects all elements of [a] into an array of borrowed child handles.
      @param a JSON array handle.
      @return [Ok children_arr] or [Error e]. *)
  val to_array :
    ('own, 'perm) arr -> ((borrowed, 'perm) t array, Error.t) result

  (** Streams array elements lazily as an OCaml 5.5 [Seq.t].
      @param a JSON array handle.
      @return Lazy sequence of element results. *)
  val to_seq : ('own, 'perm) arr -> ((borrowed, 'perm) t, Error.t) result Seq.t
end

(** Internal SDK FFI accessors for sibling `Ocaml_serde` modules. *)
module Internal : sig
  (** Unwraps the raw {!Raw_ffi.ocaml_serde_node} handle.
      @param node DOM handle.
      @return Underlying raw FFI node handle. *)
  val raw_node : ('own, 'perm) t -> Raw_ffi.ocaml_serde_node

  (** Wraps a newly allocated raw node as [(owned, rw) t].
      @param raw Raw FFI node handle.
      @return Phantom-typed owned mutable DOM handle. *)
  val wrap_owned_rw : Raw_ffi.ocaml_serde_node -> (owned, rw) t

  (** Wraps a borrowed read-only raw node.
      @param raw Raw FFI node handle.
      @return Borrowed read-only DOM handle. *)
  val wrap_borrowed_ro : Raw_ffi.ocaml_serde_node -> (borrowed, ro) t

  (** Wraps a borrowed mutable raw node.
      @param raw Raw FFI node handle.
      @return Borrowed mutable DOM handle. *)
  val wrap_borrowed_rw : Raw_ffi.ocaml_serde_node -> (borrowed, rw) t

  (** Wraps a child/borrowed raw node with inherited permission.
      @param raw Raw FFI node handle.
      @return Borrowed DOM handle. *)
  val wrap_borrowed : Raw_ffi.ocaml_serde_node -> (borrowed, 'perm) t
end
