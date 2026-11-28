(** Configurable RFC 8259 / JSONC parser options and nesting limits. *)

(** Immutable JSON parser configuration record. *)
type t = {
  allow_comments : bool;  (** Permit C/C++ [//] line and [/* ... */] block comments (JSONC). *)
  allow_trailing_commas : bool;  (** Permit trailing commas in JSON arrays and objects. *)
  reject_duplicate_keys : bool;  (** Fail with {!Error.Duplicate_key} on repeated object keys. *)
  max_depth : int;  (** Maximum allowed container nesting depth ([>= 1]). *)
}

(** Strict RFC 8259 parser profile (no comments, no trailing commas, [max_depth = 512]). *)
val strict : t

(** Permissive JSONC parser profile (comments and trailing commas allowed, [max_depth = 512]). *)
val jsonc : t

(** Strict RFC 8259 profile additionally rejecting duplicate object keys ([max_depth = 512]). *)
val strict_unique_keys : t

(** Constructs a validated {!t} configuration.
    @param allow_comments Permit comments (defaults to [false]).
    @param allow_trailing_commas Permit trailing commas (defaults to [false]).
    @param reject_duplicate_keys Reject duplicate object keys (defaults to [false]).
    @param max_depth Maximum container nesting depth ([>= 1], defaults to [512]).
    @param () Trailing unit argument.
    @return [Ok opts] when [max_depth >= 1], else [Error Invalid_argument]. *)
val make :
  ?allow_comments:bool ->
  ?allow_trailing_commas:bool ->
  ?reject_duplicate_keys:bool ->
  ?max_depth:int ->
  unit ->
  (t, Error.t) result

(** Marshals {!t} into a C FFI [ocaml_serde_parse_opts_pod] struct.
    @param opts Parser options record.
    @return C POD struct for [Raw_ffi] calls. *)
val to_pod : t -> Raw_ffi.ocaml_serde_parse_opts_pod

(** Tests structural equality of two parser option records.
    @param a First options record.
    @param b Second options record.
    @return [true] when all fields match. *)
val equal : t -> t -> bool

(** Pretty-prints {!t} onto [fmt].
    @param fmt Destination formatter.
    @param opts Parser options record.
    @return [()]. *)
val pp : Format.formatter -> t -> unit
