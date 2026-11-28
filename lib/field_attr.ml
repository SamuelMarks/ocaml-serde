(** `@serde` container and field attribute metadata with wire-name resolution and validation bounds. *)

open Result_syntax

(** Container-level `@serde` configuration governing wire-name rewriting and unknown-field policy. *)
type container = {
  rename_all : Case_rule.t;  (** Default case rule applied to all fields unless overridden. *)
  rename_all_ser : Case_rule.t option;  (** Optional serialization-specific case rule override. *)
  rename_all_de : Case_rule.t option;  (** Optional deserialization-specific case rule override. *)
  prefix : string option;  (** Optional string prepended to derived wire field names. *)
  suffix : string option;  (** Optional string appended to derived wire field names. *)
  deny_unknown_fields : bool;  (** Reject unrecognized object keys with {!Error.Unknown_field} when [true]. *)
  tag_field : string option;  (** Optional discriminator property key for internally/adjacently tagged unions. *)
}

(** Default container metadata (no case transform, unknown fields ignored, no prefix/suffix/tag). *)
let default_container =
  {
    rename_all = Case_rule.None_;
    rename_all_ser = None;
    rename_all_de = None;
    prefix = None;
    suffix = None;
    deny_unknown_fields = false;
    tag_field = None;
  }

(** Constructs container-level `@serde` metadata.
    @param rename_all Base case rule for both directions (defaults to {!Case_rule.None_}).
    @param rename_all_ser Optional serialization-only case rule override.
    @param rename_all_de Optional deserialization-only case rule override.
    @param prefix Optional prefix prepended to derived field wire names.
    @param suffix Optional suffix appended to derived field wire names.
    @param deny_unknown_fields Reject extra object keys when [true] (defaults to [false]).
    @param tag_field Optional union discriminator property name.
    @param () Trailing unit argument.
    @return Configured {!type-container} record. *)
let container ?(rename_all = Case_rule.None_) ?rename_all_ser ?rename_all_de
    ?prefix ?suffix ?(deny_unknown_fields = false) ?tag_field () =
  {
    rename_all;
    rename_all_ser;
    rename_all_de;
    prefix;
    suffix;
    deny_unknown_fields;
    tag_field;
  }

(** Field-level `@serde` and Draft 2020-12 / OpenAPI 3.2 validation metadata for a field of type ['a]. *)
type 'a t = {
  rename : string option;  (** Explicit wire name override for both serialization and deserialization. *)
  rename_ser : string option;  (** Explicit wire name override used during serialization only. *)
  rename_de : string option;  (** Explicit wire name override used during deserialization only. *)
  aliases : string list;  (** Additional wire property names accepted during deserialization. *)
  skip : bool;  (** Omit field from both serialization and deserialization when [true]. *)
  skip_serializing : bool;  (** Omit field unconditionally during serialization when [true]. *)
  skip_serializing_if : ('a -> bool) option;  (** Dynamic predicate omitting field during serialization when returning [true]. *)
  skip_deserializing : bool;  (** Ignore wire input for this field during deserialization when [true]. *)
  flatten : bool;  (** Inline nested record properties directly into enclosing object when [true]. *)
  read_only : bool;  (** Mark JSON Schema property [readOnly: true] when [true]. *)
  write_only : bool;  (** Mark JSON Schema property [writeOnly: true] when [true]. *)
  doc : string option;  (** Optional human-readable [description] emitted in JSON Schema and DDL comments. *)
  min : float option;  (** Optional lower numeric bound ([minimum] / [exclusiveMinimum]). *)
  max : float option;  (** Optional upper numeric bound ([maximum] / [exclusiveMaximum]). *)
  exclusive_min : bool;  (** Treat [min] as strictly exclusive ([>]) when [true]. *)
  exclusive_max : bool;  (** Treat [max] as strictly exclusive ([<]) when [true]. *)
  min_len : int option;  (** Optional minimum string byte/char or array element length. *)
  max_len : int option;  (** Optional maximum string byte/char or array element length. *)
  unique_items : bool;  (** Require array elements to be pairwise distinct when [true]. *)
}

(** Default field metadata with all overrides disabled and zero validation constraints.
    @param () Unit argument.
    @return Default polymorphic field attribute record. *)
let default () =
  {
    rename = None;
    rename_ser = None;
    rename_de = None;
    aliases = [];
    skip = false;
    skip_serializing = false;
    skip_serializing_if = None;
    skip_deserializing = false;
    flatten = false;
    read_only = false;
    write_only = false;
    doc = None;
    min = None;
    max = None;
    exclusive_min = false;
    exclusive_max = false;
    min_len = None;
    max_len = None;
    unique_items = false;
  }

(** Constructs field-level `@serde` and constraint metadata.
    @param rename Explicit bidirectional wire property name.
    @param rename_ser Explicit serialization-only wire property name.
    @param rename_de Explicit deserialization-only wire property name.
    @param aliases Extra deserialization wire property aliases (defaults to [[]]).
    @param skip Skip both serialization and deserialization (defaults to [false]).
    @param skip_serializing Skip serialization unconditionally (defaults to [false]).
    @param skip_serializing_if Predicate dynamically skipping serialization.
    @param skip_deserializing Skip deserialization from wire input (defaults to [false]).
    @param flatten Inline nested object fields into parent object (defaults to [false]).
    @param read_only Emit [readOnly] in JSON Schema (defaults to [false]).
    @param write_only Emit [writeOnly] in JSON Schema (defaults to [false]).
    @param doc Optional field documentation string.
    @param min Optional minimum numeric value.
    @param max Optional maximum numeric value.
    @param exclusive_min Make [min] strictly exclusive (defaults to [false]).
    @param exclusive_max Make [max] strictly exclusive (defaults to [false]).
    @param min_len Optional minimum string or array length.
    @param max_len Optional maximum string or array length.
    @param unique_items Enforce pairwise unique array elements (defaults to [false]).
    @param () Trailing unit argument.
    @return Configured {!t} record. *)
let make ?rename ?rename_ser ?rename_de ?(aliases = []) ?(skip = false)
    ?(skip_serializing = false) ?skip_serializing_if
    ?(skip_deserializing = false) ?(flatten = false) ?(read_only = false)
    ?(write_only = false) ?doc ?min ?max ?(exclusive_min = false)
    ?(exclusive_max = false) ?min_len ?max_len ?(unique_items = false) () =
  {
    rename;
    rename_ser;
    rename_de;
    aliases;
    skip;
    skip_serializing;
    skip_serializing_if;
    skip_deserializing;
    flatten;
    read_only;
    write_only;
    doc;
    min;
    max;
    exclusive_min;
    exclusive_max;
    min_len;
    max_len;
    unique_items;
  }

(** Applies container [prefix], [rule], and [suffix] to derive a wire name when not explicitly overridden.
    @param cnt Container metadata.
    @param rule Effective case transformation rule.
    @param field_name Source field identifier.
    @return [Ok derived_wire] or [Error e]. *)
let derive_with_rule cnt rule field_name =
  if String.equal field_name "" then
    fail Error.Invalid_argument "Field identifier must be non-empty"
  else
    let+ cased = Case_rule.apply rule field_name in
    let pre = Option.value ~default:"" cnt.prefix in
    let suf = Option.value ~default:"" cnt.suffix in
    pre ^ cased ^ suf

(** Resolves the canonical serialized wire property name for a field.
    @param container Enclosing container attributes.
    @param attr Field attributes.
    @param field_name Source OCaml/C field identifier.
    @return [Ok ser_wire_name] or [Error e]. *)
let resolve_ser_name container attr field_name =
  match attr.rename_ser with
  | Some explicit ->
      if String.equal explicit "" then
        fail Error.Invalid_argument "rename_ser override must be non-empty"
      else Ok explicit
  | None -> (
      match attr.rename with
      | Some explicit ->
          if String.equal explicit "" then
            fail Error.Invalid_argument "rename override must be non-empty"
          else Ok explicit
      | None ->
          let rule =
            Option.value ~default:container.rename_all container.rename_all_ser
          in
          derive_with_rule container rule field_name)

(** Resolves the primary deserialization wire property name for a field.
    @param container Enclosing container attributes.
    @param attr Field attributes.
    @param field_name Source OCaml/C field identifier.
    @return [Ok de_wire_name] or [Error e]. *)
let resolve_de_name container attr field_name =
  match attr.rename_de with
  | Some explicit ->
      if String.equal explicit "" then
        fail Error.Invalid_argument "rename_de override must be non-empty"
      else Ok explicit
  | None -> (
      match attr.rename with
      | Some explicit ->
          if String.equal explicit "" then
            fail Error.Invalid_argument "rename override must be non-empty"
          else Ok explicit
      | None ->
          let rule =
            Option.value ~default:container.rename_all container.rename_all_de
          in
          derive_with_rule container rule field_name)

(** Computes all accepted deserialization wire names (primary [de_name] followed by deduplicated [aliases]).
    @param container Enclosing container attributes.
    @param attr Field attributes.
    @param field_name Source OCaml/C field identifier.
    @return [Ok accepted_names] or [Error e]. *)
let accepted_de_names container attr field_name =
  let* primary = resolve_de_name container attr field_name in
  let rec collect xs seen_rev =
    match xs with
    | [] -> Ok (List.rev seen_rev)
    | alias :: rest ->
        if String.equal alias "" then
          fail Error.Invalid_argument "Field alias must be non-empty"
        else if List.exists (String.equal alias) seen_rev then
          collect rest seen_rev
        else collect rest (alias :: seen_rev)
  in
  collect attr.aliases [ primary ]

(** Determines whether serialization of [value] should be skipped under [attr].
    @param attr Field attributes.
    @param value Current field value.
    @return [true] when [skip], [skip_serializing], or [skip_serializing_if value] holds. *)
let should_skip_ser attr value =
  if attr.skip || attr.skip_serializing then true
  else
    match attr.skip_serializing_if with
    | None -> false
    | Some pred -> pred value

(** Determines whether wire deserialization is skipped under [attr].
    @param attr Field attributes.
    @return [true] when [skip] or [skip_deserializing] holds. *)
let should_skip_de attr = attr.skip || attr.skip_deserializing

(** Validates a numeric value [v] against [min], [max], [exclusive_min], and [exclusive_max] on [attr].
    @param field Field name attached to any {!Error.Constraint_violation}.
    @param attr Field attributes containing optional numeric bounds.
    @param v Numeric value as [float].
    @return [Ok ()] or [Error Constraint_violation]. *)
let check_numeric_bounds ~field attr v =
  let* () =
    match attr.min with
    | None -> Ok ()
    | Some lo ->
        let violated = if attr.exclusive_min then v <= lo else v < lo in
        if violated then
          let op = if attr.exclusive_min then ">" else ">=" in
          Error
            (Error.make ~path:[ field ] ~column_or_field:field
               Error.Constraint_violation
               (Printf.sprintf "Field '%s' value %g violates bound %s %g" field
                  v op lo))
        else Ok ()
  in
  match attr.max with
  | None -> Ok ()
  | Some hi ->
      let violated = if attr.exclusive_max then v >= hi else v > hi in
      if violated then
        let op = if attr.exclusive_max then "<" else "<=" in
        Error
          (Error.make ~path:[ field ] ~column_or_field:field
             Error.Constraint_violation
             (Printf.sprintf "Field '%s' value %g violates bound %s %g" field v
                op hi))
      else Ok ()

(** Validates a string or array length [len] against [min_len] and [max_len] on [attr].
    @param field Field name attached to any {!Error.Constraint_violation}.
    @param attr Field attributes containing optional length bounds.
    @param len Observed byte or element count.
    @return [Ok ()] or [Error Constraint_violation]. *)
let check_length_bounds ~field attr len =
  let* () =
    match attr.min_len with
    | None -> Ok ()
    | Some lo ->
        if len < lo then
          Error
            (Error.make ~path:[ field ] ~column_or_field:field
               Error.Constraint_violation
               (Printf.sprintf
                  "Field '%s' length %d is below minimum length %d" field len lo))
        else Ok ()
  in
  match attr.max_len with
  | None -> Ok ()
  | Some hi ->
      if len > hi then
        Error
          (Error.make ~path:[ field ] ~column_or_field:field
             Error.Constraint_violation
             (Printf.sprintf "Field '%s' length %d exceeds maximum length %d"
                field len hi))
      else Ok ()

(** Projects constraint and `@serde` flags from [attr] into a C FFI [ocaml_serde_field_spec_pod].
    @param required Whether the field is required on wire decode.
    @param nullable Whether JSON [null] is accepted for this field.
    @param attr Field attributes to lower.
    @return Populated {!Raw_ffi.ocaml_serde_field_spec_pod} struct. *)
let to_c_spec_pod ~required ~nullable attr =
  let b flag = if flag then 1l else 0l in
  {
    Raw_ffi.fs_min_val = Option.value ~default:0.0 attr.min;
    fs_max_val = Option.value ~default:0.0 attr.max;
    fs_min_len = Int64.of_int (Option.value ~default:0 attr.min_len);
    fs_max_len = Int64.of_int (Option.value ~default:0 attr.max_len);
    fs_has_min = b (Option.is_some attr.min);
    fs_has_max = b (Option.is_some attr.max);
    fs_has_min_len = b (Option.is_some attr.min_len);
    fs_has_max_len = b (Option.is_some attr.max_len);
    fs_required = b required;
    fs_nullable = b nullable;
    fs_flatten = b attr.flatten;
    fs_skip_ser = b (attr.skip || attr.skip_serializing);
    fs_skip_de = b (attr.skip || attr.skip_deserializing);
    fs_exclusive_min = b attr.exclusive_min;
    fs_exclusive_max = b attr.exclusive_max;
    fs_unique_items = b attr.unique_items;
  }
