(** Strongly-typed bidirectional `Enum <-> String` (and C int, JSON, SQL) serde backed by `cdd_enum_info`. *)

open Result_syntax

(** Descriptor for a single variant in an OCaml algebraic or polymorphic enum type ['e]. *)
type 'e variant = {
  v_ident : string;  (** Source OCaml variant identifier. *)
  v_val : 'e;  (** Runtime OCaml variant value. *)
  v_wire_override : string option;  (** Explicit wire string override if any. *)
  v_int_override : int option;  (** Explicit C integer enumerator tag if any. *)
  v_aliases : string list;  (** Accepted deserialization wire aliases. *)
  v_skip : bool;  (** Whether variant is skipped on wire serde. *)
}

(** Open-enum unknown-wire fallback specification (`@serde(other)`). *)
type 'e fallback_spec = {
  to_other : string -> 'e;  (** Maps unknown wire string to fallback variant. *)
  of_other : 'e -> string option;  (** Extracts raw wire string from fallback variant if matched. *)
}

(** Resolved runtime entry pairing integer tag with OCaml value and skip flag. *)
type 'e entry = {
  e_tag : int32;  (** Resolved 32-bit C enumerator tag. *)
  e_val : 'e;  (** Associated OCaml value. *)
  e_wire : string;  (** Resolved canonical wire string. *)
  e_skip : bool;  (** Whether skipped on wire serialization. *)
}

(** Sealed, bijective, alias-aware enum codec backed by C89 `ocaml_serde_enum_meta_t`. *)
type 'e t = {
  enum_name : string;  (** Enum type identifier. *)
  meta : Raw_ffi.ocaml_serde_enum_meta;  (** Sealed C `cdd_enum_info` handle. *)
  case_insensitive : bool;  (** ASCII case-insensitive decode flag. *)
  other : 'e fallback_spec option;  (** Optional open-enum fallback spec. *)
  equal_fn : 'e -> 'e -> bool;  (** Value equality predicate. *)
  entries : 'e entry array;  (** Known non-other variant entries. *)
  c_extract_i32 : ('e -> int32) option;  (** Direct `int32` extractor for `of_c_enum_meta`. *)
}

(** Declares a single enum variant mapping between OCaml value [v] and its wire/integer representation.
    @param wire_name Optional explicit wire string override (bypasses [rename_all]).
    @param value Optional explicit C integer tag (defaults to sequential index).
    @param aliases Optional list of extra wire strings accepted during deserialization.
    @param skip When [true], rejects wire serde with {!Error.Skipped_variant} (defaults to [false]).
    @param ident Source OCaml constructor identifier (e.g. ["InProgress"]).
    @param v Corresponding OCaml variant value.
    @param () Trailing unit argument.
    @return Variant descriptor for {!make}. *)
let variant ?(wire_name : string option) ?(value : int option)
    ?(aliases : string list = []) ?(skip : bool = false) (ident : string)
    (v : 'e) () : 'e variant =
  {
    v_ident = ident;
    v_val = v;
    v_wire_override = wire_name;
    v_int_override = value;
    v_aliases = aliases;
    v_skip = skip;
  }

(** Constructs an open-enum `@serde(other)` fallback specification for forward-compatible wire strings.
    @param to_other Constructs an OCaml fallback variant from an unrecognized wire string.
    @param of_other Extracts [Some raw_wire] when an OCaml value is the fallback constructor, else [None].
    @return Fallback specification for {!make}. *)
let fallback ~(to_other : string -> 'e) ~(of_other : 'e -> string option) :
    'e fallback_spec =
  { to_other; of_other }

(** Assigns sequential or explicit 32-bit integer tags to [variants], rejecting duplicate tags.
    @param variants Input variant descriptors.
    @return [Ok [(desc, tag_i32); ...]] or [Error Duplicate_key] / [Error Invalid_argument]. *)
let assign_tags (variants : 'e variant list) :
    (('e variant * int32) list, Error.t) result =
  let rec loop rem next_auto seen_tags acc =
    match rem with
    | [] -> Ok (List.rev acc)
    | desc :: rest ->
        if Int.equal (String.length desc.v_ident) 0 then
          Error
            (Error.make Error.Invalid_argument
               "Enum variant identifier must be non-empty")
        else
          let chosen =
            match desc.v_int_override with
            | Some explicit -> explicit
            | None -> next_auto
          in
          let tag = Int32.of_int chosen in
          if List.exists (Int32.equal tag) seen_tags then
            Error
              (Error.make Error.Duplicate_key
                 ("Duplicate enum integer value: " ^ Int.to_string chosen))
          else
            loop rest (chosen + 1) (tag :: seen_tags) ((desc, tag) :: acc)
  in
  loop variants 0 [] []

(** Computes a non-colliding sentinel `int32` tag for the synthetic `@serde(other)` C entry.
    @param used_tags Already assigned variant integer tags.
    @return Unused `int32` tag. *)
let pick_other_tag (used_tags : int32 list) : int32 =
  let rec probe cand =
    if List.exists (Int32.equal cand) used_tags then
      probe (Int32.sub cand 1l)
    else cand
  in
  probe Int32.min_int

(** Compiles and seals a bidirectional enum codec backed by C89 `cdd_enum_info`.
    @param name Non-empty enum type name.
    @param rename_all Container-wide case transformation rule (defaults to {!Case_rule.None_}).
    @param case_insensitive Enable ASCII case-insensitive wire matching on decode (defaults to [false]).
    @param other Optional `@serde(other)` open-enum fallback specification.
    @param register_c Register in global `cdd_reflect` C registry when [true] (defaults to [false]).
    @param equal Equality predicate over ['e] values.
    @param variants Non-empty list of {!type-variant} descriptors.
    @return [Ok enum_codec] or [Error Invalid_argument] / [Error Duplicate_key]. *)
let make ~(name : string) ?(rename_all : Case_rule.t = Case_rule.None_)
    ?(case_insensitive : bool = false) ?(other : 'e fallback_spec option)
    ?(register_c : bool = false) ~(equal : 'e -> 'e -> bool)
    (variants : 'e variant list) : ('e t, Error.t) result =
  if Int.equal (String.length name) 0 || String.contains name '\x00' then
    Error
      (Error.make Error.Invalid_argument
         "Enum.make requires a non-empty NUL-free `name`")
  else
    match variants with
    | [] ->
        Error
          (Error.make Error.Invalid_argument
             "Enum.make requires at least one variant")
    | _ :: _ -> (
        let* tagged = assign_tags variants in
        let* meta =
          Error.lift_ffi
            (Raw_ffi.ocaml_serde_enum_meta_new name
               (Case_rule.to_c_tag rename_all))
        in
        let build_res =
          let rec add_all idx rem seen_wires =
            match rem with
            | [] -> Ok seen_wires
            | (desc, tag) :: rest ->
                let wire_ovr =
                  match desc.v_wire_override with
                  | Some w -> w
                  | None -> ""
                in
                let* eff_wire =
                  if Int.equal (String.length wire_ovr) 0 then
                    Case_rule.apply rename_all desc.v_ident
                  else Ok wire_ovr
                in
                let norm_wire =
                  if case_insensitive then String.lowercase_ascii eff_wire
                  else eff_wire
                in
                if
                  (not desc.v_skip)
                  && List.exists (String.equal norm_wire) seen_wires
                then
                  Error
                    (Error.make Error.Duplicate_key
                       ("Duplicate enum wire name `" ^ eff_wire ^ "` in " ^ name))
                else
                  let* () =
                    Error.lift_ffi
                      (Raw_ffi.ocaml_serde_enum_meta_add_variant meta
                         desc.v_ident wire_ovr tag
                         (if desc.v_skip then 1l else 0l)
                         0l)
                  in
                  let* () =
                    fold_left_m
                      (fun () al ->
                        Error.lift_ffi
                          (Raw_ffi.ocaml_serde_enum_meta_add_alias meta idx al))
                      () desc.v_aliases
                  in
                  let next_wires =
                    if desc.v_skip then seen_wires else norm_wire :: seen_wires
                  in
                  add_all (idx + 1) rest next_wires
          in
          let* _wires = add_all 0 tagged [] in
          let* () =
            match other with
            | None -> Ok ()
            | Some _ ->
                let other_tag = pick_other_tag (List.map snd tagged) in
                Error.lift_ffi
                  (Raw_ffi.ocaml_serde_enum_meta_add_variant meta "__other__"
                     "__other__" other_tag 1l 1l)
          in
          let* () =
            Error.lift_ffi
              (Raw_ffi.ocaml_serde_enum_meta_seal meta
                 (if register_c then 1l else 0l))
          in
          let n_known = List.length tagged in
          let tagged_arr = Array.of_list tagged in
          mapi_array
            (fun idx (desc, _tag) ->
              let+ _cnt, wire, c_tag, is_skip =
                Error.lift_ffi
                  (Raw_ffi.ocaml_serde_enum_variant_info meta idx)
              in
              let _ = n_known in
              {
                e_tag = c_tag;
                e_val = desc.v_val;
                e_wire = wire;
                e_skip = not (Int32.equal is_skip 0l);
              })
            tagged_arr
        in
        match build_res with
        | Error e ->
            let _ = Raw_ffi.ocaml_serde_enum_meta_close meta in
            Error e
        | Ok entries ->
            Ok
              {
                enum_name = name;
                meta;
                case_insensitive;
                other;
                equal_fn = equal;
                entries;
                c_extract_i32 = None;
              })

(** Wraps an existing C `const struct cdd_enum_info *` pointer (or registered C enum name when [0n])
    as an [int32 t] enum codec.
    @param case_insensitive Enable ASCII case-insensitive wire matching (defaults to [false]).
    @param lookup_name Registered C enum name when [ptr = 0n] (defaults to [""]).
    @param ptr Raw `struct cdd_enum_info *` address or [0n].
    @return [Ok int32_enum_codec] or [Error Not_found] / [Error Invalid_argument]. *)
let of_c_enum_meta ?(case_insensitive : bool = false)
    ?(lookup_name : string = "") (ptr : nativeint) : (int32 t, Error.t) result =
  let resolved_name =
    if Int.equal (String.length lookup_name) 0 then "c_enum" else lookup_name
  in
  let* meta =
    Error.lift_ffi (Raw_ffi.ocaml_serde_enum_meta_from_c ptr lookup_name)
  in
  let* cnt, _, _, _ =
    Error.lift_ffi (Raw_ffi.ocaml_serde_enum_variant_info meta 0)
  in
  let+ entries =
    mapi_array
      (fun idx () ->
        let+ _c, w, v, sk =
          Error.lift_ffi (Raw_ffi.ocaml_serde_enum_variant_info meta idx)
        in
        {
          e_tag = v;
          e_val = v;
          e_wire = w;
          e_skip = not (Int32.equal sk 0l);
        })
      (Array.make cnt ())
  in
  {
    enum_name = resolved_name;
    meta;
    case_insensitive;
    other = None;
    equal_fn = Int32.equal;
    entries;
    c_extract_i32 = Some (fun x -> x);
  }

(** Explicitly releases the underlying C `ocaml_serde_enum_meta_t` handle.
    @param codec Enum codec handle.
    @return [Ok ()] or [Error e]. *)
let close (codec : 'e t) : (unit, Error.t) result =
  Error.lift_ffi (Raw_ffi.ocaml_serde_enum_meta_close codec.meta)

(** Checks whether [codec] still wraps an open C handle.
    @param codec Enum codec handle.
    @return [true] when live, [false] after {!close}. *)
let is_valid (codec : 'e t) : bool =
  Raw_ffi.ocaml_serde_enum_meta_is_valid codec.meta

(** Returns the declared enum type name.
    @param codec Enum codec handle.
    @return Enum name string. *)
let name (codec : 'e t) : string = codec.enum_name

(** Returns the ordered list of non-skipped canonical wire strings for [codec].
    @param codec Enum codec handle.
    @return Canonical wire string list. *)
let wire_names (codec : 'e t) : string list =
  let acc = ref [] in
  for i = Array.length codec.entries - 1 downto 0 do
    let e = codec.entries.(i) in
    if not e.e_skip then acc := e.e_wire :: !acc
  done;
  !acc

(** Looks up the entry matching OCaml value [v] in [codec.entries].
    @param codec Enum codec handle.
    @param v Target value.
    @return [Some entry] or [None]. *)
let find_entry_by_val (codec : 'e t) (v : 'e) : 'e entry option =
  let len = Array.length codec.entries in
  let rec loop i =
    if i >= len then None
    else if codec.equal_fn codec.entries.(i).e_val v then
      Some codec.entries.(i)
    else loop (i + 1)
  in
  loop 0

(** Looks up the entry matching 32-bit tag [tag] in [codec.entries].
    @param codec Enum codec handle.
    @param tag Target 32-bit tag.
    @return [Some entry] or [None]. *)
let find_entry_by_tag (codec : 'e t) (tag : int32) : 'e entry option =
  let len = Array.length codec.entries in
  let rec loop i =
    if i >= len then None
    else if Int32.equal codec.entries.(i).e_tag tag then Some codec.entries.(i)
    else loop (i + 1)
  in
  loop 0

(** Serializes an enum value [v] to its canonical wire string (`Enum -> String`).
    @param codec Enum codec handle.
    @param v Enum value to encode.
    @return [Ok wire_str], [Error Skipped_variant], or [Error Unknown_variant]. *)
let to_string (codec : 'e t) (v : 'e) : (string, Error.t) result =
  match codec.other with
  | Some fb -> (
      match fb.of_other v with
      | Some raw_wire -> Ok raw_wire
      | None -> (
          match find_entry_by_val codec v with
          | Some ent ->
              Error.lift_ffi
                (Raw_ffi.ocaml_serde_enum_to_wire codec.meta ent.e_tag)
          | None ->
              Error
                (Error.make Error.Unknown_variant
                   ("Unregistered variant value in enum `" ^ codec.enum_name
                  ^ "`"))))
  | None -> (
      match find_entry_by_val codec v with
      | Some ent ->
          Error.lift_ffi (Raw_ffi.ocaml_serde_enum_to_wire codec.meta ent.e_tag)
      | None -> (
          match codec.c_extract_i32 with
          | Some ext ->
              Error.lift_ffi
                (Raw_ffi.ocaml_serde_enum_to_wire codec.meta (ext v))
          | None ->
              Error
                (Error.make Error.Unknown_variant
                   ("Unregistered variant value in enum `" ^ codec.enum_name
                  ^ "`"))))

(** Formats the expected wire names list for diagnostic error messages.
    @param codec Enum codec handle.
    @return Comma-separated quoted wire names. *)
let format_expected_wires (codec : 'e t) : string =
  let ws = List.map (fun w -> "`" ^ w ^ "`") (wire_names codec) in
  match ws with [] -> "<none>" | _ :: _ -> String.concat ", " ws

(** Deserializes a wire string [s] into an enum value (`String -> Enum`), matching canonical wire names,
    aliases, optional [case_insensitive] folding, and `@serde(other)` fallback.
    @param codec Enum codec handle.
    @param s Input wire string.
    @return [Ok v], [Error Skipped_variant], or [Error Unknown_variant] listing valid wire names. *)
let of_string (codec : 'e t) (s : string) : ('e, Error.t) result =
  if String.contains s '\x00' then
    Error
      (Error.make Error.Unknown_variant
         ("Invalid NUL byte in enum `" ^ codec.enum_name ^ "` wire string"))
  else
    let ci = if codec.case_insensitive then 1l else 0l in
    match Raw_ffi.ocaml_serde_enum_of_wire codec.meta s ci with
    | Ok (tag, matched_other) -> (
        if not (Int32.equal matched_other 0l) then
          match codec.other with
          | Some fb -> Ok (fb.to_other s)
          | None ->
              Error
                (Error.make Error.Unknown_variant
                   ("Unknown variant `" ^ s ^ "` for enum `" ^ codec.enum_name
                  ^ "`"))
        else
          Option.fold
            ~none:
              (Error
                 (Error.make Error.Unknown_variant
                    ("Unmapped C enum tag for `" ^ s ^ "`")))
            ~some:(fun ent -> Ok ent.e_val)
            (find_entry_by_tag codec tag))
    | Error c_code ->
        let base = Error.of_c_code c_code in
        if Error.code_equal base.Error.code Error.Unknown_variant then
          Error
            (Error.make Error.Unknown_variant
               ("Unknown variant `" ^ s ^ "` for enum `" ^ codec.enum_name
              ^ "`; expected one of: " ^ format_expected_wires codec))
        else Error base

(** Resolves an enum value [v] to its C integer enumerator tag (`Enum -> Int`).
    @param codec Enum codec handle.
    @param v Enum value.
    @return [Ok int_tag] or [Error Unknown_variant]. *)
let to_int (codec : 'e t) (v : 'e) : (int, Error.t) result =
  match find_entry_by_val codec v with
  | Some ent -> Ok (Int32.to_int ent.e_tag)
  | None ->
      Error
        (Error.make Error.Unknown_variant
           ("Enum `" ^ codec.enum_name ^ "` value has no integer tag"))

(** Resolves a C integer enumerator tag [tag] into its OCaml enum value (`Int -> Enum`).
    @param codec Enum codec handle.
    @param tag C integer tag.
    @return [Ok v] or [Error Unknown_variant]. *)
let of_int (codec : 'e t) (tag : int) : ('e, Error.t) result =
  let t32 = Int32.of_int tag in
  match find_entry_by_tag codec t32 with
  | Some ent -> Ok ent.e_val
  | None ->
      Error
        (Error.make Error.Unknown_variant
           ("Unknown integer tag " ^ Int.to_string tag ^ " for enum `"
          ^ codec.enum_name ^ "`"))

(** Encodes an enum value [v] into a {!Json_value.t} string (or integer when [as_int = true]).
    @param as_int Emit integer tag instead of wire string when [true] (defaults to [false]).
    @param codec Enum codec handle.
    @param v Enum value.
    @return [Ok json_val] or [Error Skipped_variant] / [Error Unknown_variant]. *)
let to_json_value ?(as_int : bool = false) (codec : 'e t) (v : 'e) :
    (Json_value.t, Error.t) result =
  if as_int then
    let+ n = to_int codec v in
    Json_value.int n
  else
    let+ s = to_string codec v in
    Json_value.String s

(** Decodes an enum value from a {!Json_value.t} string (or integer when [allow_int = true]).
    @param allow_int Accept JSON integer tags in addition to strings when [true] (defaults to [false]).
    @param codec Enum codec handle.
    @param jv JSON value.
    @return [Ok v] or [Error Type_mismatch] / [Error Unknown_variant]. *)
let of_json_value ?(allow_int : bool = false) (codec : 'e t)
    (jv : Json_value.t) : ('e, Error.t) result =
  match jv with
  | Json_value.String s -> of_string codec s
  | Json_value.Number num when allow_int ->
      let* n = Number.to_int num in
      of_int codec n
  | Json_value.Null | Json_value.Bool _ | Json_value.Number _
  | Json_value.Array _ | Json_value.Object _ ->
      Error
        (Error.make Error.Type_mismatch
           ("Expected JSON string"
           ^ (if allow_int then " or integer" else "")
           ^ " for enum `" ^ codec.enum_name ^ "`"))

(** Encodes an enum value [v] directly into an owned mutable C {!Dom.t} node.
    @param as_int Emit integer tag instead of wire string when [true] (defaults to [false]).
    @param codec Enum codec handle.
    @param v Enum value.
    @return [Ok dom_node] or [Error e]. *)
let to_dom ?(as_int : bool = false) (codec : 'e t) (v : 'e) :
    ((Dom.owned, Dom.rw) Dom.t, Error.t) result =
  if as_int then
    let* n = to_int codec v in
    Dom.int n
  else
    let* s = to_string codec v in
    Dom.string s

(** Decodes an enum value directly from a live C {!Dom.t} node.
    @param allow_int Accept JSON integer tags in addition to strings when [true] (defaults to [false]).
    @param codec Enum codec handle.
    @param dom JSON DOM node.
    @return [Ok v] or [Error Type_mismatch] / [Error Unknown_variant]. *)
let of_dom ?(allow_int : bool = false) (codec : 'e t)
    (dom : ('own, 'perm) Dom.t) : ('e, Error.t) result =
  let* k = Dom.get_kind dom in
  match k with
  | Dom.String ->
      let* s = Dom.get_string dom in
      of_string codec s
  | Dom.Number when allow_int ->
      let* n = Dom.get_int dom in
      of_int codec n
  | Dom.Null | Dom.Bool | Dom.Number | Dom.Array | Dom.Object ->
      Error
        (Error.make Error.Type_mismatch
           ("Expected JSON string"
           ^ (if allow_int then " or integer" else "")
           ^ " for enum `" ^ codec.enum_name ^ "`"))

(** Serializes an enum value [v] to a UTF-8 JSON literal string.
    @param as_int Emit JSON integer literal when [true] (defaults to [false]).
    @param codec Enum codec handle.
    @param v Enum value.
    @return [Ok json_str] or [Error e]. *)
let to_json_string ?(as_int : bool = false) (codec : 'e t) (v : 'e) :
    (string, Error.t) result =
  let* d = to_dom ~as_int codec v in
  protect ~finally:(fun () -> Dom.close d) (fun () -> Dom.to_string d)

(** Parses a UTF-8 JSON literal string into an enum value.
    @param allow_int Accept JSON integer literals when [true] (defaults to [false]).
    @param options Optional JSON parser profile.
    @param codec Enum codec handle.
    @param json_str JSON literal string.
    @return [Ok v] or [Error Parse] / [Error Unknown_variant]. *)
let of_json_string ?(allow_int : bool = false)
    ?(options : Parse_options.t = Parse_options.strict) (codec : 'e t)
    (json_str : string) : ('e, Error.t) result =
  let* d = Dom.parse_string ~options json_str in
  protect ~finally:(fun () -> Dom.close d) (fun () -> of_dom ~allow_int codec d)

(** Emits a Draft 2020-12 JSON Schema for [codec] with [type = "string"] and [enum] wire array.
    @param codec Enum codec handle.
    @return JSON Schema AST. *)
let to_json_schema (codec : 'e t) : Json_value.t =
  let enum_vals = List.map (fun s -> Json_value.String s) (wire_names codec) in
  Json_value.Object
    [
      ("type", Json_value.String "string");
      ("enum", Json_value.Array enum_vals);
    ]

(** Escapes single quotes inside a SQL string literal (`'` -> `''`).
    @param s Raw string.
    @return Single-quoted SQL string literal. *)
let sql_quote_string (s : string) : string =
  "'" ^ String.replace_all ~sub:"'" ~by:"''" s ^ "'"

(** Emits a SQL `CHECK` predicate (`<column> IN ('w1', 'w2', ...)`) for [codec].
    @param column Unquoted or quoted SQL column expression.
    @param codec Enum codec handle.
    @return [Ok check_sql] or [Error Invalid_argument] if no wire names exist. *)
let to_sql_check_expr ~(column : string) (codec : 'e t) :
    (string, Error.t) result =
  if Int.equal (String.length column) 0 then
    Error
      (Error.make Error.Invalid_argument
         "Enum.to_sql_check_expr requires a non-empty `column`")
  else
    match wire_names codec with
    | [] ->
        Error
          (Error.make Error.Invalid_argument
             ("Enum `" ^ codec.enum_name ^ "` has no serializable wire variants"))
    | ws ->
        let lits = String.concat ", " (List.map sql_quote_string ws) in
        Ok (column ^ " IN (" ^ lits ^ ")")

(** Emits a PostgreSQL `CREATE TYPE <type_name> AS ENUM ('w1', ...);` DDL statement.
    @param type_name Optional PostgreSQL enum type identifier (defaults to [name codec]).
    @param codec Enum codec handle.
    @return [Ok ddl_sql] or [Error Invalid_argument]. *)
let to_postgres_create_enum_sql ?(type_name : string option) (codec : 'e t) :
    (string, Error.t) result =
  let tname =
    match type_name with Some tn -> tn | None -> codec.enum_name
  in
  let* quoted_type =
    Error.lift_ffi
      (Raw_ffi.ocaml_serde_sql_quote_ident
         (Int32.of_int
            Raw_ffi.Ocaml_serde_sql_dialect.ocaml_serde_sql_postgres)
         tname)
  in
  match wire_names codec with
  | [] ->
      Error
        (Error.make Error.Invalid_argument
           ("Enum `" ^ codec.enum_name ^ "` has no serializable wire variants"))
  | ws ->
      let lits = String.concat ", " (List.map sql_quote_string ws) in
      Ok ("CREATE TYPE " ^ quoted_type ^ " AS ENUM (" ^ lits ^ ");")

(** Internal FFI accessors for sibling `Ocaml_serde` reflection and SQL modules. *)
module Internal = struct
  (** Exposes the underlying sealed {!Raw_ffi.ocaml_serde_enum_meta} handle.
      @param codec Enum codec handle.
      @return Raw FFI enum metadata handle. *)
  let raw_meta (codec : 'e t) : Raw_ffi.ocaml_serde_enum_meta = codec.meta

  (** Tests equality of two ['e] values using [codec]'s equality predicate.
      @param codec Enum codec handle.
      @param a First value.
      @param b Second value.
      @return [true] when equal. *)
  let equal_val (codec : 'e t) (a : 'e) (b : 'e) : bool = codec.equal_fn a b
end
