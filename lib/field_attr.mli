(** `@serde` container and field attribute metadata with wire-name resolution and validation bounds. *)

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
val default_container : container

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
val container :
  ?rename_all:Case_rule.t ->
  ?rename_all_ser:Case_rule.t ->
  ?rename_all_de:Case_rule.t ->
  ?prefix:string ->
  ?suffix:string ->
  ?deny_unknown_fields:bool ->
  ?tag_field:string ->
  unit ->
  container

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
val default : unit -> 'a t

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
val make :
  ?rename:string ->
  ?rename_ser:string ->
  ?rename_de:string ->
  ?aliases:string list ->
  ?skip:bool ->
  ?skip_serializing:bool ->
  ?skip_serializing_if:('a -> bool) ->
  ?skip_deserializing:bool ->
  ?flatten:bool ->
  ?read_only:bool ->
  ?write_only:bool ->
  ?doc:string ->
  ?min:float ->
  ?max:float ->
  ?exclusive_min:bool ->
  ?exclusive_max:bool ->
  ?min_len:int ->
  ?max_len:int ->
  ?unique_items:bool ->
  unit ->
  'a t

(** Resolves the canonical serialized wire property name for a field.
    @param container Enclosing container attributes.
    @param attr Field attributes.
    @param field_name Source OCaml/C field identifier.
    @return [Ok ser_wire_name] or [Error e]. *)
val resolve_ser_name :
  container -> 'a t -> string -> (string, Error.t) result

(** Resolves the primary deserialization wire property name for a field.
    @param container Enclosing container attributes.
    @param attr Field attributes.
    @param field_name Source OCaml/C field identifier.
    @return [Ok de_wire_name] or [Error e]. *)
val resolve_de_name :
  container -> 'a t -> string -> (string, Error.t) result

(** Computes all accepted deserialization wire names (primary [de_name] followed by deduplicated [aliases]).
    @param container Enclosing container attributes.
    @param attr Field attributes.
    @param field_name Source OCaml/C field identifier.
    @return [Ok accepted_names] or [Error e]. *)
val accepted_de_names :
  container -> 'a t -> string -> (string list, Error.t) result

(** Determines whether serialization of [value] should be skipped under [attr].
    @param attr Field attributes.
    @param value Current field value.
    @return [true] when [skip], [skip_serializing], or [skip_serializing_if value] holds. *)
val should_skip_ser : 'a t -> 'a -> bool

(** Determines whether wire deserialization is skipped under [attr].
    @param attr Field attributes.
    @return [true] when [skip] or [skip_deserializing] holds. *)
val should_skip_de : 'a t -> bool

(** Validates a numeric value [v] against [min], [max], [exclusive_min], and [exclusive_max] on [attr].
    @param field Field name attached to any {!Error.Constraint_violation}.
    @param attr Field attributes containing optional numeric bounds.
    @param v Numeric value as [float].
    @return [Ok ()] or [Error Constraint_violation]. *)
val check_numeric_bounds :
  field:string -> 'a t -> float -> (unit, Error.t) result

(** Validates a string or array length [len] against [min_len] and [max_len] on [attr].
    @param field Field name attached to any {!Error.Constraint_violation}.
    @param attr Field attributes containing optional length bounds.
    @param len Observed byte or element count.
    @return [Ok ()] or [Error Constraint_violation]. *)
val check_length_bounds :
  field:string -> 'a t -> int -> (unit, Error.t) result

(** Projects constraint and `@serde` flags from [attr] into a C FFI [ocaml_serde_field_spec_pod].
    @param required Whether the field is required on wire decode.
    @param nullable Whether JSON [null] is accepted for this field.
    @param attr Field attributes to lower.
    @return Populated {!Raw_ffi.ocaml_serde_field_spec_pod} struct. *)
val to_c_spec_pod :
  required:bool ->
  nullable:bool ->
  'a t ->
  Raw_ffi.ocaml_serde_field_spec_pod
