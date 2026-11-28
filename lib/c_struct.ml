(** Reflected ISO C89 `struct` (`cdd_type_info`) bidirectional JSON, DOM, form-urlencoded, CLI, patch, and zero-JSON-text OCaml Record/Class bridge. *)

open Result_syntax

(** Phantom-typed reflected C89 struct schema wrapping C `ocaml_serde_type_meta_t`. *)
type !'s schema = {
  cs_meta : Raw_ffi.ocaml_serde_type_meta;  (** Underlying C type metadata handle. *)
}

(** Phantom-typed live reflected C89 struct instance wrapping C `ocaml_serde_c_inst_t`. *)
type !'s inst = {
  ci_raw : Raw_ffi.ocaml_serde_c_inst;  (** Underlying C struct instance handle. *)
}

(** Logical C89 struct member kind for dynamic `cdd_type_info` layout. *)
type field_kind =
  | Integer  (** 64-bit / explicit-width signed or unsigned integer field. *)
  | Number  (** IEEE-754 `double` / `float` field. *)
  | Boolean  (** C `int` boolean (`0` or `1`) field. *)
  | String  (** Heap-allocated NUL-terminated `char *` string field. *)
  | Enum_field of string  (** Integer-backed C enum field referencing registered enum name. *)
  | Object_field of string  (** Nested reflected C struct field referencing registered struct name. *)
  | Array_field of {
      elem_kind : field_kind;  (** Element field kind (`Integer`, `Number`, `Boolean`, `String`, or `Object_field`). *)
      ref_name : string;  (** Referenced struct/enum name for `Object_field`/`Enum_field` elements (`""` for scalars). *)
    }  (** Dynamic pointer+count array field. *)

(** Declarative descriptor for a single reflected C89 struct member. *)
type field_def = {
  fd_name : string;  (** C field identifier. *)
  fd_wire_name : string;  (** Serialized wire key (`""` uses `fd_name`). *)
  fd_de_wire_name : string;  (** Deserialization wire key (`""` uses `fd_wire_name`). *)
  fd_default : string;  (** Optional C/JSON default literal (`""` if none). *)
  fd_kind : field_kind;  (** Logical C field kind. *)
  fd_required : bool;  (** Required on deserialization. *)
  fd_nullable : bool;  (** Accepts JSON `null`. *)
  fd_offset : int;  (** Explicit offset when `struct_size > 0`. *)
  fd_size : int;  (** Explicit byte width (`0` for canonical width). *)
  fd_arr_len_off : int;  (** Companion `size_t` length offset for manual arrays. *)
  fd_attr : unit Field_attr.t;  (** Aliases, skip flags, flatten, and constraints. *)
}

(** Maps {!field_kind} to `(c_kind_tag, c_elem_kind_tag, ref_name)`.
    @param k Logical field kind.
    @return Triple of `(kind_int32, elem_kind_int32, ref_name_str)`. *)
let rec lower_field_kind k =
  let open Raw_ffi.Ocaml_serde_field_kind in
  match k with
  | Integer -> (Int32.of_int ocaml_serde_field_integer, 0l, "")
  | Number -> (Int32.of_int ocaml_serde_field_number, 0l, "")
  | Boolean -> (Int32.of_int ocaml_serde_field_boolean, 0l, "")
  | String -> (Int32.of_int ocaml_serde_field_string, 0l, "")
  | Enum_field rname -> (Int32.of_int ocaml_serde_field_enum, 0l, rname)
  | Object_field rname -> (Int32.of_int ocaml_serde_field_object, 0l, rname)
  | Array_field { elem_kind; ref_name } ->
      let ek, _, inner_ref = lower_field_kind elem_kind in
      let eff_ref = if String.equal ref_name "" then inner_ref else ref_name in
      (Int32.of_int ocaml_serde_field_array, ek, eff_ref)

(** Declares a reflected C89 struct member for {!define}.
    @param wire_name Optional explicit serialized wire key override.
    @param de_wire_name Optional explicit deserialization wire key override.
    @param default_literal Optional C/JSON default literal string.
    @param required Require field on wire deserialization (defaults to [true]).
    @param nullable Permit JSON [null] on pointer/string fields (defaults to [false]).
    @param explicit_offset Optional manual byte offset (used when `struct_size > 0`).
    @param explicit_size Optional manual byte width (`0` selects canonical C width).
    @param array_len_offset Companion `size_t` length offset when using manual layout.
    @param attr Optional `@serde` aliases, skip flags, flatten, and numeric/length constraints.
    @param name C struct member identifier.
    @param kind Logical C89 field kind.
    @return Field descriptor for {!define}. *)
let field_def ?wire_name ?de_wire_name ?(default_literal = "") ?(required = true)
    ?(nullable = false) ?(explicit_offset = 0) ?(explicit_size = 0)
    ?(array_len_offset = 0) ?attr name kind =
  let fa = match attr with Some a -> a | None -> Field_attr.default () in
  let wn =
    match wire_name with
    | Some w -> w
    | None -> (
        match fa.Field_attr.rename_ser with
        | Some w -> w
        | None -> Option.value ~default:"" fa.Field_attr.rename)
  in
  let dwn =
    match de_wire_name with
    | Some w -> w
    | None -> Option.value ~default:"" fa.Field_attr.rename_de
  in
  {
    fd_name = name;
    fd_wire_name = wn;
    fd_de_wire_name = dwn;
    fd_default = default_literal;
    fd_kind = kind;
    fd_required = required;
    fd_nullable = nullable;
    fd_offset = explicit_offset;
    fd_size = explicit_size;
    fd_arr_len_off = array_len_offset;
    fd_attr = fa;
  }

(** Defines and seals a reflected C89 `cdd_type_info` schema (auto-computing aligned C offsets when [struct_size = 0]).
    @param struct_size Explicit `sizeof(struct S)` or [0] for automatic layout (defaults to [0]).
    @param is_union Non-zero union semantics when [true] (defaults to [false]).
    @param tag_offset Byte offset of union discriminator when [is_union = true] (defaults to [0]).
    @param register_c Register globally in `cdd_reflect` C registry when [true] (defaults to [false]).
    @param name Non-empty C struct tag name.
    @param fields Ordered list of {!type-field_def} member descriptors.
    @return [Ok c_schema] or [Error e]. *)
let define ?(struct_size = 0) ?(is_union = false) ?(tag_offset = 0)
    ?(register_c = false) ~name fields =
  let* meta =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_type_meta_new name struct_size
         (if is_union then 1l else 0l)
         tag_offset)
  in
  let rec add_all idx fs =
    match fs with
    | [] -> Ok ()
    | f :: rest ->
        let kind_tag, elem_tag, ref_name = lower_field_kind f.fd_kind in
        let spec =
          Field_attr.to_c_spec_pod ~required:f.fd_required
            ~nullable:f.fd_nullable f.fd_attr
        in
        let* () =
          Error.lift_ffi ~detail:f.fd_name
            (Raw_ffi.ocaml_serde_type_meta_add_field meta f.fd_name
               f.fd_wire_name f.fd_de_wire_name ref_name f.fd_default kind_tag
               elem_tag f.fd_offset f.fd_size f.fd_arr_len_off spec)
        in
        let rec add_aliases als =
          match als with
          | [] -> Ok ()
          | al :: arest ->
              let* () =
                Error.lift_ffi ~detail:al
                  (Raw_ffi.ocaml_serde_type_meta_add_alias meta idx al)
              in
              add_aliases arest
        in
        let* () = add_aliases f.fd_attr.Field_attr.aliases in
        add_all (idx + 1) rest
  in
  let setup_res =
    let* () = add_all 0 fields in
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_type_meta_seal meta (if register_c then 1l else 0l))
  in
  match setup_res with
  | Ok () -> Ok { cs_meta = meta }
  | Error e ->
      let _ = Raw_ffi.ocaml_serde_type_meta_close meta in
      Error e

(** Imports a static C `const struct cdd_type_info *` pointer exported by a C library (such as `c-rest-framework` or `c-orm`).
    @param ptr Non-zero raw `struct cdd_type_info *` address.
    @return [Ok c_schema] or [Error Invalid_argument] / [Error Not_found]. *)
let of_c_type_info_ptr ptr =
  if Nativeint.equal ptr 0n then
    fail Error.Invalid_argument "C cdd_type_info pointer must be non-null"
  else
    let+ meta = Error.lift_ffi (Raw_ffi.ocaml_serde_type_meta_from_c ptr "") in
    { cs_meta = meta }

(** Looks up a globally registered `cdd_type_info` descriptor by C struct name.
    @param name Registered C struct name.
    @return [Ok c_schema] or [Error Not_found]. *)
let lookup_registered name =
  if String.equal name "" then
    fail Error.Invalid_argument "Registered C struct name must be non-empty"
  else
    let+ meta = Error.lift_ffi (Raw_ffi.ocaml_serde_type_meta_from_c 0n name) in
    { cs_meta = meta }

(** Explicitly closes a reflected C struct schema handle.
    @param s C struct schema handle.
    @return [Ok ()] or [Error e]. *)
let close_schema s =
  Error.lift_ffi (Raw_ffi.ocaml_serde_type_meta_close s.cs_meta)

(** Checks whether [s] still wraps an open C `type_meta` handle.
    @param s C struct schema handle.
    @return [true] when live, [false] after {!close_schema}. *)
let is_schema_valid s = Raw_ffi.ocaml_serde_type_meta_is_valid s.cs_meta

(** Queries `(struct_name, byte_size, field_count)` of [s].
    @param s C struct schema handle.
    @return [Ok (name, sizeof_bytes, n_fields)] or [Error e]. *)
let info s = Error.lift_ffi (Raw_ffi.ocaml_serde_type_meta_info s.cs_meta)

(** Allocates a default-initialized C struct instance via `cdd_reflect_struct_default`.
    @param s C struct schema handle.
    @return [Ok inst] or [Error e]. *)
let default_inst s =
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_c_inst_new s.cs_meta) in
  { ci_raw = raw }

(** Explicitly releases a C struct instance (running `cdd_reflect_struct_cleanup` when owned).
    @param inst C struct instance handle.
    @return [Ok ()] or [Error e]. *)
let close_inst inst =
  Error.lift_ffi (Raw_ffi.ocaml_serde_c_inst_close inst.ci_raw)

(** Checks whether [inst] still wraps a live C struct handle.
    @param inst C struct instance handle.
    @return [true] when live, [false] after {!close_inst}. *)
let is_inst_valid inst = Raw_ffi.ocaml_serde_c_inst_is_valid inst.ci_raw

(** Takes ownership of a raw heap-allocated C struct pointer (`uintptr_t`).
    @param s C struct schema describing [ptr].
    @param ptr Non-zero C struct memory address.
    @return [Ok inst] or [Error Invalid_argument]. *)
let take_ptr s ptr =
  let+ raw =
    Error.lift_ffi (Raw_ffi.ocaml_serde_c_inst_from_ptr s.cs_meta ptr 1l 1l)
  in
  { ci_raw = raw }

(** Borrows an external C struct pointer (`uintptr_t`) without taking ownership.
    @param writable Permit in-place field/patch mutation when [true] (defaults to [false]).
    @param s C struct schema describing [ptr].
    @param ptr Non-zero C struct memory address.
    @return [Ok borrowed_inst] or [Error Invalid_argument]. *)
let borrow_ptr ?(writable = false) s ptr =
  let+ raw =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_c_inst_from_ptr s.cs_meta ptr 0l
         (if writable then 1l else 0l))
  in
  { ci_raw = raw }

(** Queries the raw C memory address (`uintptr_t`) of [inst].
    @param inst Live C struct instance handle.
    @return [Ok raw_addr] or [Error Closed_handle]. *)
let as_ptr inst = Error.lift_ffi (Raw_ffi.ocaml_serde_c_inst_as_ptr inst.ci_raw)

(** Deep-copies [inst] into a newly allocated owned C struct instance via `cdd_reflect_struct_deepcopy`.
    @param inst Source C struct instance.
    @return [Ok copy_inst] or [Error e]. *)
let deepcopy inst =
  let+ raw = Error.lift_ffi (Raw_ffi.ocaml_serde_c_inst_deepcopy inst.ci_raw) in
  { ci_raw = raw }

(** Tests structural equality of two C struct instances via `cdd_reflect_struct_eq`.
    @param a First C struct instance.
    @param b Second C struct instance.
    @return [Ok true] if equal, [Ok false] if distinct, or [Error e]. *)
let equals a b =
  let+ flag =
    Error.lift_ffi (Raw_ffi.ocaml_serde_c_inst_equals a.ci_raw b.ci_raw)
  in
  not (Int32.equal flag 0l)

(** Validates all fields of [inst] against their `cdd_field_info` constraints via `cdd_reflect_validate`.
    @param inst C struct instance to validate.
    @return [Ok ()] or [Error Constraint_violation]. *)
let validate inst =
  Error.lift_ffi (Raw_ffi.ocaml_serde_c_inst_validate inst.ci_raw)

(** Reads a signed 64-bit integer (or widened integer/enum) at field name or nested path [path].
    @param inst C struct instance.
    @param path Field name, dot/bracket path, or RFC 6901 JSON Pointer.
    @return [Ok i64] or [Error Not_found] / [Error Type_mismatch]. *)
let get_int64 inst path =
  Error.lift_ffi ~detail:path
    (Raw_ffi.ocaml_serde_c_inst_get_i64 inst.ci_raw path)

(** Writes a signed 64-bit integer at field name or nested path [path] on mutable [inst].
    @param inst Mutable C struct instance.
    @param path Field name, dot/bracket path, or JSON Pointer.
    @param v Signed 64-bit value.
    @return [Ok ()] or [Error Borrowed_immutable] / [Error e]. *)
let set_int64 inst path v =
  Error.lift_ffi ~detail:path
    (Raw_ffi.ocaml_serde_c_inst_set_i64 inst.ci_raw path v)

(** Reads an OCaml [int] at field name or nested path [path].
    @param inst C struct instance.
    @param path Field name or nested path.
    @return [Ok n] or [Error Numeric_overflow] / [Error e]. *)
let get_int inst path =
  let* i64 = get_int64 inst path in
  if
    Int64.compare i64 (Int64.of_int Int.min_int) < 0
    || Int64.compare i64 (Int64.of_int Int.max_int) > 0
  then fail Error.Numeric_overflow "C struct integer out of OCaml int range"
  else Ok (Int64.to_int i64)

(** Writes an OCaml [int] at field name or nested path [path] on mutable [inst].
    @param inst Mutable C struct instance.
    @param path Field name or nested path.
    @param n Signed integer value.
    @return [Ok ()] or [Error e]. *)
let set_int inst path n = set_int64 inst path (Int64.of_int n)

(** Reads a boolean at field name or nested path [path].
    @param inst C struct instance.
    @param path Field name or nested path.
    @return [Ok b] or [Error e]. *)
let get_bool inst path =
  let+ flag =
    Error.lift_ffi ~detail:path
      (Raw_ffi.ocaml_serde_c_inst_get_bool inst.ci_raw path)
  in
  not (Int32.equal flag 0l)

(** Writes a boolean at field name or nested path [path] on mutable [inst].
    @param inst Mutable C struct instance.
    @param path Field name or nested path.
    @param b Boolean value.
    @return [Ok ()] or [Error e]. *)
let set_bool inst path b =
  Error.lift_ffi ~detail:path
    (Raw_ffi.ocaml_serde_c_inst_set_bool inst.ci_raw path
       (if b then 1l else 0l))

(** Reads an IEEE-754 `double` at field name or nested path [path].
    @param inst C struct instance.
    @param path Field name or nested path.
    @return [Ok f] or [Error e]. *)
let get_float inst path =
  Error.lift_ffi ~detail:path
    (Raw_ffi.ocaml_serde_c_inst_get_double inst.ci_raw path)

(** Writes a finite IEEE-754 `double` at field name or nested path [path] on mutable [inst].
    @param inst Mutable C struct instance.
    @param path Field name or nested path.
    @param f Finite float value.
    @return [Ok ()] or [Error Numeric_overflow] / [Error e]. *)
let set_float inst path f =
  Error.lift_ffi ~detail:path
    (Raw_ffi.ocaml_serde_c_inst_set_double inst.ci_raw path f)

(** Reads a nullable `char *` string field (`None` when C `NULL`) at [path].
    @param inst C struct instance.
    @param path Field name or nested path.
    @return [Ok (Some str)], [Ok None], or [Error e]. *)
let get_string_opt inst path =
  let+ is_null, s =
    Error.lift_ffi ~detail:path
      (Raw_ffi.ocaml_serde_c_inst_get_string inst.ci_raw path)
  in
  if not (Int32.equal is_null 0l) then None else Some s

(** Writes a nullable `char *` string field (`None` sets C `NULL`) at [path] on mutable [inst].
    @param inst Mutable C struct instance.
    @param path Field name or nested path.
    @param opt Optional string value.
    @return [Ok ()] or [Error e]. *)
let set_string_opt inst path opt =
  match opt with
  | None ->
      Error.lift_ffi ~detail:path
        (Raw_ffi.ocaml_serde_c_inst_set_string inst.ci_raw path 1l "")
  | Some s ->
      Error.lift_ffi ~detail:path
        (Raw_ffi.ocaml_serde_c_inst_set_string inst.ci_raw path 0l s)

(** Reads a non-null `char *` string field at [path] (failing with {!Error.Missing_field} if `NULL`).
    @param inst C struct instance.
    @param path Field name or nested path.
    @return [Ok str] or [Error Missing_field] / [Error e]. *)
let get_string inst path =
  let* opt = get_string_opt inst path in
  match opt with
  | Some s -> Ok s
  | None ->
      Error
        (Error.make ~path:[ path ] ~column_or_field:path Error.Missing_field
           (Printf.sprintf "C struct string field '%s' is NULL" path))

(** Writes a non-null `char *` string field at [path] on mutable [inst].
    @param inst Mutable C struct instance.
    @param path Field name or nested path.
    @param s String value.
    @return [Ok ()] or [Error e]. *)
let set_string inst path s = set_string_opt inst path (Some s)

(** Serializes [inst] directly into an owned C {!Dom.t} object via `cdd_reflect_to_json_object` (zero JSON text!).
    @param inst Live C struct instance.
    @return [Ok dom_node] or [Error e]. *)
let to_dom inst =
  let+ raw_node =
    Error.lift_ffi (Raw_ffi.ocaml_serde_c_inst_to_dom inst.ci_raw)
  in
  Dom.Internal.wrap_owned_rw raw_node

(** Hydrates a newly allocated C struct instance directly from a C {!Dom.t} object via `cdd_reflect_from_json_object` (zero JSON text!).
    @param s C struct schema.
    @param dom Source JSON object DOM node.
    @return [Ok inst] or [Error e]. *)
let of_dom s dom =
  let+ raw_inst =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_c_inst_from_dom s.cs_meta
         (Dom.Internal.raw_node dom))
  in
  { ci_raw = raw_inst }

(** Serializes [inst] into a pure {!Json_value.t} AST.
    @param inst Live C struct instance.
    @return [Ok json_val] or [Error e]. *)
let to_json_value inst =
  let* dom = to_dom inst in
  let res = Dom.to_json_value dom in
  let _ = Dom.close dom in
  res

(** Hydrates a C struct instance from a pure {!Json_value.t} AST.
    @param s C struct schema.
    @param jv Source JSON value.
    @return [Ok inst] or [Error e]. *)
let of_json_value s jv =
  let* dom = Dom.of_json_value jv in
  let res = of_dom s dom in
  let _ = Dom.close dom in
  res

(** Serializes [inst] to a UTF-8 JSON string via `cdd_reflect_to_json` (or pretty/JCS via DOM).
    @param pretty Pretty-print when [true] (defaults to [false]).
    @param canonical Emit RFC 8785 JCS canonical JSON when [true] (defaults to [false]).
    @param inst Live C struct instance.
    @return [Ok json_str] or [Error e]. *)
let to_json_string ?(pretty = false) ?(canonical = false) inst =
  if pretty || canonical then
    let* dom = to_dom inst in
    let res = Dom.to_string ~pretty ~canonical dom in
    let _ = Dom.close dom in
    res
  else Error.lift_ffi (Raw_ffi.ocaml_serde_c_inst_serialize inst.ci_raw 0l)

(** Deserializes a UTF-8 JSON string into a C struct instance via `cdd_reflect_from_json`.
    @param s C struct schema.
    @param json_str Input JSON text.
    @return [Ok inst] or [Error e]. *)
let of_json_string s json_str =
  let+ raw_inst =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_c_inst_deserialize s.cs_meta 0l json_str)
  in
  { ci_raw = raw_inst }

(** Computes an RFC 7396 JSON Merge Patch string transforming [src] into [dst] via `cdd_reflect_merge_patch`.
    @param src Baseline C struct instance.
    @param dst Modified C struct instance.
    @return [Ok merge_patch_json] or [Error e]. *)
let merge_patch ~src ~dst =
  Error.lift_ffi (Raw_ffi.ocaml_serde_c_inst_diff_merge src.ci_raw dst.ci_raw)

(** Applies an RFC 7396 JSON Merge Patch string onto mutable [inst] in place via `cdd_reflect_apply_merge_patch`.
    @param inst Mutable C struct instance.
    @param patch_json RFC 7396 Merge Patch JSON text.
    @return [Ok ()] or [Error e]. *)
let apply_merge_patch inst patch_json =
  Error.lift_ffi
    (Raw_ffi.ocaml_serde_c_inst_apply_patch inst.ci_raw 0l patch_json)

(** Applies RFC 6902 JSON Patch operations onto mutable [inst] in place via `cdd_reflect_apply_json_patch`.
    @param inst Mutable C struct instance.
    @param ops Ordered list of RFC 6902 operations.
    @return [Ok ()] or [Error e]. *)
let apply_json_patch inst ops =
  let* ops_dom = Patch.ops_to_dom ops in
  let json_res = Dom.to_string ops_dom in
  let _ = Dom.close ops_dom in
  let* patch_json = json_res in
  Error.lift_ffi
    (Raw_ffi.ocaml_serde_c_inst_apply_patch inst.ci_raw 1l patch_json)

(** Serializes [inst] to `application/x-www-form-urlencoded` text via `cdd_reflect_to_form_urlencoded`.
    @param inst Live C struct instance.
    @return [Ok form_str] or [Error e]. *)
let to_form_urlencoded inst =
  Error.lift_ffi (Raw_ffi.ocaml_serde_c_inst_serialize inst.ci_raw 1l)

(** Hydrates a C struct instance from `application/x-www-form-urlencoded` text via `cdd_reflect_from_form_urlencoded`.
    @param s C struct schema.
    @param form_str URL-encoded query/form string.
    @return [Ok inst] or [Error e]. *)
let of_form_urlencoded s form_str =
  let+ raw_inst =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_c_inst_deserialize s.cs_meta 1l form_str)
  in
  { ci_raw = raw_inst }

(** Hydrates a C struct instance from CLI flag tokens (e.g. `["--port"; "8080"]`) via `cdd_reflect_from_cli`.
    @param s C struct schema.
    @param args CLI argument list (excluding `argv[0]`).
    @return [Ok inst] or [Error e]. *)
let of_cli_args s args =
  if
    List.exists
      (fun a -> String.contains a '\n' || String.contains a '\x00')
      args
  then
    fail Error.Invalid_argument
      "CLI argument token must not contain embedded newline or NUL"
  else
    let packed = String.concat "\n" args in
    let+ raw_inst =
      Error.lift_ffi
        (Raw_ffi.ocaml_serde_c_inst_deserialize s.cs_meta 2l packed)
    in
    { ci_raw = raw_inst }

(** Emits a Draft 2020-12 / OpenAPI 3.2 JSON Schema for [s] via `cdd_reflect_to_json_schema`.
    @param s C struct schema.
    @return [Ok schema_ast] or [Error e]. *)
let to_json_schema s =
  let* schema_str =
    Error.lift_ffi (Raw_ffi.ocaml_serde_type_meta_json_schema s.cs_meta)
  in
  Json_value.of_string schema_str

(** Bidirectional zero-JSON-text bridge between a reflected C89 struct ['s inst] and an OCaml type ['a]. *)
type ('s, 'a) bridge = {
  to_ocaml : 's inst -> ('a, Error.t) result;  (** Converts a live C struct instance directly into ['a] via C DOM. *)
  of_ocaml : 'a -> ('s inst, Error.t) result;  (** Allocates and populates a C struct instance directly from ['a] via C DOM. *)
}

(** Constructs a direct C-DOM-backed bridge between a C89 struct schema and an OCaml {!Record.type-schema}.
    @param c_schema Reflected C struct schema.
    @param rec_schema OCaml record schema.
    @return Bidirectional {!bridge} without intermediate JSON string serialization. *)
let bridge_record c_schema rec_schema =
  {
    to_ocaml =
      (fun inst ->
        let* dom = to_dom inst in
        let res = Record.of_dom rec_schema dom in
        let _ = Dom.close dom in
        res);
    of_ocaml =
      (fun rec_val ->
        let* dom = Record.to_dom rec_schema rec_val in
        let res = of_dom c_schema dom in
        let _ = Dom.close dom in
        res);
  }

(** Constructs a direct C-DOM-backed bridge between a C89 struct schema and an OCaml {!Class_serde.type-schema}.
    @param c_schema Reflected C struct schema.
    @param cls_schema OCaml class schema.
    @return Bidirectional {!bridge} without intermediate JSON string serialization. *)
let bridge_class c_schema cls_schema =
  bridge_record c_schema (Class_serde.as_record_schema cls_schema)

(** Internal FFI handle accessors shared with `Sql` and `Sql_ddl`. *)
module Internal = struct
  (** Extracts the raw {!Raw_ffi.ocaml_serde_type_meta} handle from [s].
      @param s C struct schema.
      @return Raw FFI type metadata handle. *)
  let raw_meta s = s.cs_meta

  (** Wraps a sealed {!Raw_ffi.ocaml_serde_type_meta} handle into a phantom-typed {!type-schema}.
      @param raw Raw FFI type metadata handle.
      @return Wrapped {!type-schema}. *)
  let wrap_meta raw = { cs_meta = raw }

  (** Extracts the raw {!Raw_ffi.ocaml_serde_c_inst} handle from [inst].
      @param inst C struct instance.
      @return Raw FFI struct instance handle. *)
  let raw_inst inst = inst.ci_raw

  (** Wraps a raw {!Raw_ffi.ocaml_serde_c_inst} handle into a phantom-typed {!type-inst}.
      @param raw Raw FFI struct instance handle.
      @return Wrapped {!type-inst}. *)
  let wrap_inst raw = { ci_raw = raw }
end
