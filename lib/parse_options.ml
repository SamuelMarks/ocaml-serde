(** Configurable RFC 8259 / JSONC parser options and nesting limits. *)

(** Immutable JSON parser configuration record. *)
type t = {
  allow_comments : bool;  (** Permit C/C++ [//] line and [/* ... */] block comments (JSONC). *)
  allow_trailing_commas : bool;  (** Permit trailing commas in JSON arrays and objects. *)
  reject_duplicate_keys : bool;  (** Fail with {!Error.Duplicate_key} on repeated object keys. *)
  max_depth : int;  (** Maximum allowed container nesting depth ([>= 1]). *)
}

(** Strict RFC 8259 parser profile (no comments, no trailing commas, [max_depth = 512]). *)
let strict : t =
  {
    allow_comments = false;
    allow_trailing_commas = false;
    reject_duplicate_keys = false;
    max_depth = 512;
  }

(** Permissive JSONC parser profile (comments and trailing commas allowed, [max_depth = 512]). *)
let jsonc : t =
  {
    allow_comments = true;
    allow_trailing_commas = true;
    reject_duplicate_keys = false;
    max_depth = 512;
  }

(** Strict RFC 8259 profile additionally rejecting duplicate object keys ([max_depth = 512]). *)
let strict_unique_keys : t =
  {
    allow_comments = false;
    allow_trailing_commas = false;
    reject_duplicate_keys = true;
    max_depth = 512;
  }

(** Constructs a validated {!t} configuration.
    @param allow_comments Permit comments (defaults to [false]).
    @param allow_trailing_commas Permit trailing commas (defaults to [false]).
    @param reject_duplicate_keys Reject duplicate object keys (defaults to [false]).
    @param max_depth Maximum container nesting depth ([>= 1], defaults to [512]).
    @param () Trailing unit argument.
    @return [Ok opts] when [max_depth >= 1], else [Error Invalid_argument]. *)
let make ?(allow_comments : bool = false)
    ?(allow_trailing_commas : bool = false)
    ?(reject_duplicate_keys : bool = false) ?(max_depth : int = 512) () :
    (t, Error.t) result =
  if max_depth < 1 then
    Error
      (Error.make Error.Invalid_argument
         "Parse_options.max_depth must be strictly positive (>= 1)")
  else
    Ok
      {
        allow_comments;
        allow_trailing_commas;
        reject_duplicate_keys;
        max_depth;
      }

(** Marshals {!t} into a C FFI [ocaml_serde_parse_opts_pod] struct.
    @param opts Parser options record.
    @return C POD struct for [Raw_ffi] calls. *)
let to_pod (opts : t) : Raw_ffi.ocaml_serde_parse_opts_pod =
  {
    Raw_ffi.po_allow_comments = (if opts.allow_comments then 1l else 0l);
    Raw_ffi.po_allow_trailing_commas =
      (if opts.allow_trailing_commas then 1l else 0l);
    Raw_ffi.po_reject_duplicate_keys =
      (if opts.reject_duplicate_keys then 1l else 0l);
    Raw_ffi.po_max_depth = Int32.of_int opts.max_depth;
  }

(** Tests structural equality of two parser option records.
    @param a First options record.
    @param b Second options record.
    @return [true] when all fields match. *)
let equal (a : t) (b : t) : bool =
  Bool.equal a.allow_comments b.allow_comments
  && Bool.equal a.allow_trailing_commas b.allow_trailing_commas
  && Bool.equal a.reject_duplicate_keys b.reject_duplicate_keys
  && Int.equal a.max_depth b.max_depth

(** Pretty-prints {!t} onto [fmt].
    @param fmt Destination formatter.
    @param opts Parser options record.
    @return [()]. *)
let pp (fmt : Format.formatter) (opts : t) : unit =
  Format.fprintf fmt
    "{allow_comments=%b; allow_trailing_commas=%b; reject_duplicate_keys=%b; \
     max_depth=%d}"
    opts.allow_comments opts.allow_trailing_commas opts.reject_duplicate_keys
    opts.max_depth
