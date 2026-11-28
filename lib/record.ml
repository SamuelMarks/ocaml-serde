(** Zero-PPX, GADT-typed bidirectional OCaml record and tagged-union serde across C DOM, JSON, form-urlencoded, RFC 7396/6902 patch, and Draft 2020-12 JSON Schema. *)

open Result_syntax

(** Monotonically increasing schema identity counter for cycle-safe `fix` traversal. *)
let next_schema_id =
  let counter = Atomic.make 1 in
  fun () -> Atomic.fetch_and_add counter 1

(** Internal GADT representation of collection/map element codecs. *)
type _ elem_codec =
  | Elem_scalar : 'a Scalar.t -> 'a elem_codec  (** Scalar element codec. *)
  | Elem_schema : 'a schema -> 'a elem_codec  (** Nested schema element codec. *)
  | Elem_raw_json : Json_value.t elem_codec  (** Raw JSON element codec. *)

(** Field wire representation GADT covering every supported record field shape. *)
and _ field_kind =
  | F_scalar : 'a Scalar.t -> 'a field_kind  (** Required scalar field. *)
  | F_opt_scalar : {
      witness : 'a Scalar.t;  (** Inner scalar witness. *)
      emit_null : bool;  (** Emit JSON [null] when [None]. *)
    } -> 'a option field_kind  (** Optional/nullable scalar field. *)
  | F_default_scalar : {
      witness : 'a Scalar.t;  (** Scalar witness. *)
      default : 'a;  (** Fallback value when omitted or [null]. *)
      omit_default : bool;  (** Omit on serialize when equal to [default]. *)
    } -> 'a field_kind  (** Defaulted scalar field. *)
  | F_nested : {
      sub : 'sub schema;  (** Nested record or union schema. *)
      default : 'sub option;  (** Optional fallback when [skip_deserializing]. *)
    } -> 'sub field_kind  (** Required nested schema field. *)
  | F_opt_nested : {
      sub : 'sub schema;  (** Nested record or union schema. *)
      emit_null : bool;  (** Emit JSON [null] when [None]. *)
    } -> 'sub option field_kind  (** Optional/nullable nested schema field. *)
  | F_array : {
      elem : 'a elem_codec;  (** Element codec. *)
      default : 'a array option;  (** Optional fallback array when omitted. *)
    } -> 'a array field_kind  (** Array collection field. *)
  | F_list : {
      elem : 'a elem_codec;  (** Element codec. *)
      default : 'a list option;  (** Optional fallback list when omitted. *)
    } -> 'a list field_kind  (** List collection field. *)
  | F_map : {
      elem : 'v elem_codec;  (** Map value codec. *)
      default : (string * 'v) list option;  (** Optional fallback map when omitted. *)
    } -> (string * 'v) list field_kind  (** String-keyed JSON object map field. *)
  | F_flatten : 'sub schema -> 'sub field_kind  (** Flattened sub-record field. *)
  | F_raw_json : {
      default : Json_value.t option;  (** Optional fallback JSON value when omitted. *)
    } -> Json_value.t field_kind  (** Pass-through JSON AST field. *)

(** Single typed field descriptor inside an applicative record schema. *)
and ('r, 'a) field_spec = {
  fs_name : string;  (** Source OCaml field identifier (empty for flatten). *)
  fs_attr : 'a Field_attr.t;  (** Field `@serde` and constraint metadata. *)
  fs_get : 'r -> 'a;  (** Projection function from ['r] to ['a]. *)
  fs_kind : 'a field_kind;  (** Field codec shape. *)
}

(** Free-applicative GADT accumulating record fields in declaration order. *)
and ('r, _) fields_ast =
  | Pure : 'ctor -> ('r, 'ctor) fields_ast  (** Base curried constructor. *)
  | Ap :
      ('r, 'a -> 'rest) fields_ast * ('r, 'a) field_spec
      -> ('r, 'rest) fields_ast  (** Applicative step appending one field. *)

(** Wire tagging representation convention for algebraic sum types. *)
and union_tagging =
  | Tag_external  (** Externally tagged. *)
  | Tag_internal of {
      tag : string;  (** Discriminator key. *)
    }  (** Internally tagged. *)
  | Tag_adjacent of {
      tag : string;  (** Discriminator key. *)
      content : string;  (** Payload key. *)
    }  (** Adjacently tagged. *)
  | Tag_untagged  (** Untagged `oneOf`. *)

(** Single variant constructor branch inside a union schema. *)
and _ union_case =
  | Case_unit : {
      cu_name : string;  (** Source constructor name. *)
      cu_wire_override : string option;  (** Explicit wire name override. *)
      cu_aliases : string list;  (** Accepted wire aliases. *)
      cu_inject : 'u;  (** Constant variant value. *)
      cu_match : 'u -> bool;  (** Variant predicate. *)
    } -> 'u union_case  (** Unit constructor branch. *)
  | Case_scalar : {
      cs_name : string;  (** Source constructor name. *)
      cs_wire_override : string option;  (** Explicit wire name override. *)
      cs_aliases : string list;  (** Accepted wire aliases. *)
      cs_witness : 'a Scalar.t;  (** Payload scalar witness. *)
      cs_inject : 'a -> 'u;  (** Constructor injection. *)
      cs_project : 'u -> 'a option;  (** Constructor projection. *)
    } -> 'u union_case  (** Scalar-payload constructor branch. *)
  | Case_record : {
      cr_name : string;  (** Source constructor name. *)
      cr_wire_override : string option;  (** Explicit wire name override. *)
      cr_aliases : string list;  (** Accepted wire aliases. *)
      cr_sub : 'sub schema;  (** Nested record/union payload schema. *)
      cr_inject : 'sub -> 'u;  (** Constructor injection. *)
      cr_project : 'u -> 'sub option;  (** Constructor projection. *)
    } -> 'u union_case  (** Record-payload constructor branch. *)

(** Sealed bidirectional schema for an OCaml record, union, or recursive type ['r]. *)
and 'r schema =
  | S_object : {
      so_id : int;  (** Unique schema identity. *)
      so_name : string;  (** Record/table name. *)
      so_doc : string option;  (** Optional schema description. *)
      so_container : Field_attr.container;  (** Container `@serde` metadata. *)
      so_fields : ('r, 'r) fields_ast;  (** Saturated field AST. *)
    } -> 'r schema  (** Object record schema. *)
  | S_union : {
      su_id : int;  (** Unique schema identity. *)
      su_name : string;  (** Union type name. *)
      su_doc : string option;  (** Optional union description. *)
      su_tagging : union_tagging;  (** Wire tagging strategy. *)
      su_rename_all : Case_rule.t;  (** Case rule for variant tags. *)
      su_cases : 'r union_case list;  (** Ordered variant cases. *)
    } -> 'r schema  (** Algebraic union schema. *)
  | S_fix : {
      sf_id : int;  (** Unique fixed-point knot identity. *)
      sf_force : unit -> 'r schema;  (** Thunk forcing the tied schema. *)
    } -> 'r schema  (** Recursive fixed-point schema. *)

(** Applicative + getter field-pipeline builder constructing a ['r schema] via curried constructor ['ctor]. *)
type ('r, 'ctor) builder = {
  b_name : string;  (** Logical record name. *)
  b_doc : string option;  (** Optional description. *)
  b_container : Field_attr.container;  (** Container `@serde` attributes. *)
  b_fields : ('r, 'ctor) fields_ast;  (** Accumulated free-applicative fields. *)
}

(** Existentially packed field descriptor for uniform traversal over ['r]. *)
type 'r packed_field =
  | Pack_field : ('r, 'a) field_spec -> 'r packed_field  (** Existential field wrapper. *)

(** Combinators constructing {!elem_codec} witnesses for collection and map fields. *)
module Elem = struct
  (** Lifts a {!Scalar.t} witness into a collection/map element codec.
      @param witness Scalar witness.
      @return Element codec for ['a]. *)
  let scalar witness = Elem_scalar witness

  (** Lifts a nested {!type-schema} into a collection/map element codec.
      @param sub Nested record or union schema.
      @return Element codec for ['a]. *)
  let schema sub = Elem_schema sub

  (** Element codec preserving arbitrary {!Json_value.t} values verbatim. *)
  let raw_json = Elem_raw_json
end

(** Unrolled concrete schema view guaranteed free of top-level {!S_fix} thunks. *)
type 'r concrete_schema =
  | C_object of {
      so_id : int;  (** Unique schema identity. *)
      so_name : string;  (** Record/table name. *)
      so_doc : string option;  (** Optional schema description. *)
      so_container : Field_attr.container;  (** Container `@serde` metadata. *)
      so_fields : ('r, 'r) fields_ast;  (** Saturated field AST. *)
    }  (** Concrete object record schema. *)
  | C_union of {
      su_id : int;  (** Unique schema identity. *)
      su_name : string;  (** Union type name. *)
      su_doc : string option;  (** Optional union description. *)
      su_tagging : union_tagging;  (** Wire tagging strategy. *)
      su_rename_all : Case_rule.t;  (** Case rule for variant tags. *)
      su_cases : 'r union_case list;  (** Ordered variant cases. *)
    }  (** Concrete algebraic union schema. *)

(** Unrolls any top-level {!S_fix} wrappers to reach the concrete {!C_object} or {!C_union} node.
    @param s Schema to unroll.
    @return Concrete underlying schema node. *)
let rec unroll : type r. r schema -> r concrete_schema =
 fun s ->
  match s with
  | S_fix { sf_force; _ } -> unroll (sf_force ())
  | S_object { so_id; so_name; so_doc; so_container; so_fields } ->
      C_object { so_id; so_name; so_doc; so_container; so_fields }
  | S_union { su_id; su_name; su_doc; su_tagging; su_rename_all; su_cases } ->
      C_union { su_id; su_name; su_doc; su_tagging; su_rename_all; su_cases }

(** Starts an applicative record schema builder for type ['r].
    @param attr Optional container-wide `@serde` attributes (defaults to {!Field_attr.default_container}).
    @param doc Optional schema-level documentation emitted as JSON Schema [description].
    @param name Logical record/table type name.
    @param ctor Curried constructor function receiving decoded fields in declaration order.
    @return Unsealed builder of type [('r, 'ctor) builder]. *)
let object_ ?(attr = Field_attr.default_container) ?doc name ctor =
  { b_name = name; b_doc = doc; b_container = attr; b_fields = Pure ctor }

(** Appends a typed field specification onto [b].
    @param spec Field specification.
    @param b Upstream builder.
    @return Updated builder. *)
let push_field spec b = { b with b_fields = Ap (b.b_fields, spec) }

(** Unwraps optional field attributes or constructs {!Field_attr.default}.
    @param attr Optional field attributes.
    @return Concrete field attributes. *)
let unwrap_attr attr =
  match attr with Some a -> a | None -> Field_attr.default ()

(** Appends a required scalar field to a record builder.
    @param attr Optional `@serde` field and validation attributes.
    @param name Source OCaml field name.
    @param witness Scalar witness for field type ['a].
    @param get Field projection function extracting ['a] from ['r].
    @param b Upstream record builder expecting ['a -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
let field ?attr name witness get b =
  push_field
    {
      fs_name = name;
      fs_attr = unwrap_attr attr;
      fs_get = get;
      fs_kind = F_scalar witness;
    }
    b

(** Appends an optional/nullable scalar field (`'a option`) to a record builder.
    @param emit_null Emit explicit JSON [null] when [None] instead of omitting property (defaults to [false]).
    @param attr Optional `@serde` field and validation attributes.
    @param name Source OCaml field name.
    @param witness Underlying scalar witness for ['a].
    @param get Field projection function extracting ['a option] from ['r].
    @param b Upstream record builder expecting ['a option -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
let field_opt ?(emit_null = false) ?attr name witness get b =
  push_field
    {
      fs_name = name;
      fs_attr = unwrap_attr attr;
      fs_get = get;
      fs_kind = F_opt_scalar { witness; emit_null };
    }
    b

(** Appends a scalar field that falls back to [default] when omitted or [null] on decode.
    @param omit_default Omit property during serialization when equal to [default] (defaults to [false]).
    @param attr Optional `@serde` field and validation attributes.
    @param default Fallback value used when omitted, [null], or [skip_deserializing].
    @param name Source OCaml field name.
    @param witness Scalar witness for ['a].
    @param get Field projection function extracting ['a] from ['r].
    @param b Upstream record builder expecting ['a -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
let field_default ?(omit_default = false) ?attr ~default name witness get b =
  push_field
    {
      fs_name = name;
      fs_attr = unwrap_attr attr;
      fs_get = get;
      fs_kind = F_default_scalar { witness; default; omit_default };
    }
    b

(** Appends a required nested record/union field to a record builder.
    @param default Optional fallback value used when [skip_deserializing = true].
    @param attr Optional `@serde` field attributes.
    @param name Source OCaml field name.
    @param sub Nested record or union schema.
    @param get Field projection function extracting ['sub] from ['r].
    @param b Upstream record builder expecting ['sub -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
let field_nested ?default ?attr name sub get b =
  push_field
    {
      fs_name = name;
      fs_attr = unwrap_attr attr;
      fs_get = get;
      fs_kind = F_nested { sub; default };
    }
    b

(** Appends an optional/nullable nested record/union field (`'sub option`) to a record builder.
    @param emit_null Emit explicit JSON [null] when [None] (defaults to [false]).
    @param attr Optional `@serde` field attributes.
    @param name Source OCaml field name.
    @param sub Nested record or union schema.
    @param get Field projection function extracting ['sub option] from ['r].
    @param b Upstream record builder expecting ['sub option -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
let field_nested_opt ?(emit_null = false) ?attr name sub get b =
  push_field
    {
      fs_name = name;
      fs_attr = unwrap_attr attr;
      fs_get = get;
      fs_kind = F_opt_nested { sub; emit_null };
    }
    b

(** Appends an ['a array] collection field to a record builder.
    @param default Optional fallback array when omitted (if set, field becomes optional on wire).
    @param attr Optional `@serde` field and `min_len`/`max_len`/`unique_items` attributes.
    @param name Source OCaml field name.
    @param elem Element codec witness.
    @param get Field projection function extracting ['a array] from ['r].
    @param b Upstream record builder expecting ['a array -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
let field_array ?default ?attr name elem get b =
  push_field
    {
      fs_name = name;
      fs_attr = unwrap_attr attr;
      fs_get = get;
      fs_kind = F_array { elem; default };
    }
    b

(** Appends an ['a list] collection field to a record builder.
    @param default Optional fallback list when omitted (if set, field becomes optional on wire).
    @param attr Optional `@serde` field and `min_len`/`max_len`/`unique_items` attributes.
    @param name Source OCaml field name.
    @param elem Element codec witness.
    @param get Field projection function extracting ['a list] from ['r].
    @param b Upstream record builder expecting ['a list -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
let field_list ?default ?attr name elem get b =
  push_field
    {
      fs_name = name;
      fs_attr = unwrap_attr attr;
      fs_get = get;
      fs_kind = F_list { elem; default };
    }
    b

(** Appends a JSON object map field (`(string * 'v) list`) to a record builder.
    @param default Optional fallback association list when omitted.
    @param attr Optional `@serde` field and `min_len`/`max_len` attributes.
    @param name Source OCaml field name.
    @param elem Map value codec witness.
    @param get Field projection function extracting [(string * 'v) list] from ['r].
    @param b Upstream record builder expecting [(string * 'v) list -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
let field_map ?default ?attr name elem get b =
  push_field
    {
      fs_name = name;
      fs_attr = unwrap_attr attr;
      fs_get = get;
      fs_kind = F_map { elem; default };
    }
    b

(** Inlines (`@serde(flatten)`) all properties of nested object schema [sub] directly into the enclosing JSON object.
    @param attr Optional `@serde` field attributes.
    @param sub Flattened sub-record schema.
    @param get Projection function extracting ['sub] from ['r].
    @param b Upstream record builder expecting ['sub -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
let field_flatten ?attr sub get b =
  let base_attr = unwrap_attr attr in
  push_field
    {
      fs_name = "";
      fs_attr = { base_attr with Field_attr.flatten = true };
      fs_get = get;
      fs_kind = F_flatten sub;
    }
    b

(** Appends an untyped pass-through {!Json_value.t} field to a record builder.
    @param default Optional fallback JSON value when omitted.
    @param attr Optional `@serde` field attributes.
    @param name Source OCaml field name.
    @param get Projection function extracting {!Json_value.t} from ['r].
    @param b Upstream record builder expecting [Json_value.t -> 'rest].
    @return Advanced record builder expecting ['rest]. *)
let field_raw_json ?default ?attr name get b =
  push_field
    {
      fs_name = name;
      fs_attr = unwrap_attr attr;
      fs_get = get;
      fs_kind = F_raw_json { default };
    }
    b

(** Finalizes a fully saturated [('r, 'r) builder] into a reusable {!type-schema}.
    @param b Saturated record builder.
    @return Sealed {!type-schema}. *)
let seal b =
  S_object
    {
      so_id = next_schema_id ();
      so_name = b.b_name;
      so_doc = b.b_doc;
      so_container = b.b_container;
      so_fields = b.b_fields;
    }

(** Tagged and untagged algebraic sum-type (`variant`) schemas. *)
module Union = struct
  (** Wire tagging representation convention for algebraic sum types. *)
  type tagging =
    | External  (** Externally tagged ([{"Variant": payload}] or ["UnitVariant"]). *)
    | Internal of {
        tag : string;  (** Discriminator property injected into record payload object. *)
      }  (** Internally tagged ([{"type": "Variant", ...fields}]). *)
    | Adjacent of {
        tag : string;  (** Discriminator property key. *)
        content : string;  (** Payload property key for non-unit cases. *)
      }  (** Adjacently tagged ([{"tag": "Variant", "content": payload}]). *)
    | Untagged  (** Untagged ([oneOf]): attempts each variant decoder in declaration order. *)

  (** Single variant constructor branch inside a {!make} schema. *)
  type 'u case = 'u union_case

  (** Declares a payload-less constant constructor case.
      @param wire_name Optional explicit wire tag override.
      @param aliases Optional extra wire tags accepted on decode.
      @param name Source constructor identifier.
      @param inject Constant OCaml variant value.
      @param match_ Predicate returning [true] when a ['u] value matches this case.
      @return Variant {!case} descriptor. *)
  let case_unit ?wire_name ?(aliases = []) name ~inject ~match_ =
    Case_unit
      {
        cu_name = name;
        cu_wire_override = wire_name;
        cu_aliases = aliases;
        cu_inject = inject;
        cu_match = match_;
      }

  (** Declares a single-scalar payload constructor case.
      @param wire_name Optional explicit wire tag override.
      @param aliases Optional extra wire tags accepted on decode.
      @param name Source constructor identifier.
      @param witness Payload scalar witness.
      @param inject Constructor injecting ['a] into ['u].
      @param project Partial projector returning [Some a] when ['u] matches this case.
      @return Variant {!case} descriptor. *)
  let case_scalar ?wire_name ?(aliases = []) name witness ~inject ~project =
    Case_scalar
      {
        cs_name = name;
        cs_wire_override = wire_name;
        cs_aliases = aliases;
        cs_witness = witness;
        cs_inject = inject;
        cs_project = project;
      }

  (** Declares a nested-record/schema payload constructor case.
      @param wire_name Optional explicit wire tag override.
      @param aliases Optional extra wire tags accepted on decode.
      @param name Source constructor identifier.
      @param sub Payload record/nested schema.
      @param inject Constructor injecting ['sub] into ['u].
      @param project Partial projector returning [Some s] when ['u] matches this case.
      @return Variant {!case} descriptor. *)
  let case_record ?wire_name ?(aliases = []) name sub ~inject ~project =
    Case_record
      {
        cr_name = name;
        cr_wire_override = wire_name;
        cr_aliases = aliases;
        cr_sub = sub;
        cr_inject = inject;
        cr_project = project;
      }

  (** Compiles an algebraic sum-type schema over [cases].
      @param doc Optional schema description.
      @param tagging Wire tagging layout (defaults to {!External}).
      @param rename_all Case rule applied to constructor names (defaults to {!Case_rule.None_}).
      @param name Logical union type name.
      @param cases Non-empty list of variant {!case} descriptors.
      @return Sealed ['u schema]. *)
  let make ?doc ?(tagging = External) ?(rename_all = Case_rule.None_) ~name
      cases =
    let internal_tagging =
      match tagging with
      | External -> Tag_external
      | Internal { tag } -> Tag_internal { tag }
      | Adjacent { tag; content } -> Tag_adjacent { tag; content }
      | Untagged -> Tag_untagged
    in
    S_union
      {
        su_id = next_schema_id ();
        su_name = name;
        su_doc = doc;
        su_tagging = internal_tagging;
        su_rename_all = rename_all;
        su_cases = cases;
      }
end

(** Constructs a recursive schema via lazy fixed-point tying (`$defs`/`$ref`-aware in JSON Schema).
    @param f Recursive schema combinator receiving its own knot-tied schema handle.
    @return Recursive ['a schema]. *)
let fix f =
  let id = next_schema_id () in
  let slot : _ schema option ref = ref None in
  let rec self =
    S_fix
      {
        sf_id = id;
        sf_force =
          (fun () ->
            match !slot with
            | Some resolved -> resolved
            | None ->
                let computed = f self in
                slot := Some computed;
                computed);
      }
  in
  self

(** Returns the logical type/table name of [schema].
    @param s Record or union schema.
    @return Schema name string. *)
let schema_name s =
  match unroll s with
  | C_object { so_name; _ } -> so_name
  | C_union { su_name; _ } -> su_name

(** Collects all fields of an applicative AST in declaration order.
    @param ast Applicative field AST.
    @return Ordered list of existentially packed fields. *)
let collect_fields : type r f. (r, f) fields_ast -> r packed_field list =
 fun ast ->
  let rec go : type x. (r, x) fields_ast -> r packed_field list -> r packed_field list
      =
   fun node acc ->
    match node with
    | Pure _ -> acc
    | Ap (prev, spec) -> go prev (Pack_field spec :: acc)
  in
  go ast []

(** Resolves the canonical wire tag and accepted aliases of a union case.
    @param rename_all Union-wide case rule.
    @param name Constructor identifier.
    @param override Optional explicit wire tag override.
    @param aliases Extra wire tag aliases.
    @return [Ok (wire_tag, all_accepted)] or [Error Invalid_argument]. *)
let resolve_case_wires rename_all name override aliases =
  let* primary =
    match override with
    | Some w ->
        if String.equal w "" then
          fail Error.Invalid_argument "Union case wire_name must be non-empty"
        else Ok w
    | None ->
        if String.equal name "" then
          fail Error.Invalid_argument "Union case name must be non-empty"
        else Case_rule.apply rename_all name
  in
  let rec dedup xs acc =
    match xs with
    | [] -> Ok (List.rev acc)
    | a :: rest ->
        if String.equal a "" then
          fail Error.Invalid_argument "Union case alias must be non-empty"
        else if List.exists (String.equal a) acc then dedup rest acc
        else dedup rest (a :: acc)
  in
  let+ all = dedup aliases [ primary ] in
  (primary, all)

(** Validates structural well-formedness of [s] (non-empty names, non-duplicate wire keys, valid union layout).
    @param s Schema to audit.
    @return [Ok ()] or [Error Invalid_argument] / [Error Duplicate_key]. *)
let validate_schema s =
  let visited = ref [] in
  let rec check : type r. r schema -> (unit, Error.t) result =
   fun sc ->
    match sc with
    | S_fix { sf_id; sf_force } ->
        if List.exists (Int.equal sf_id) !visited then Ok ()
        else (
          visited := sf_id :: !visited;
          check (sf_force ()))
    | S_object { so_id; so_name; so_container; so_fields; _ } ->
        if List.exists (Int.equal so_id) !visited then Ok ()
        else (
          visited := so_id :: !visited;
          if String.equal so_name "" then
            fail Error.Invalid_argument "Record schema name must be non-empty"
          else
            let fields = collect_fields so_fields in
            let ser_seen = ref [] in
            let add_ser k =
              if List.exists (String.equal k) !ser_seen then
                fail Error.Duplicate_key
                  (Printf.sprintf "Duplicate serialized wire key '%s' in '%s'" k
                     so_name)
              else (
                ser_seen := k :: !ser_seen;
                Ok ())
            in
            let check_named_wire spec =
              let* ser =
                Field_attr.resolve_ser_name so_container spec.fs_attr
                  spec.fs_name
              in
              let* _ =
                Field_attr.accepted_de_names so_container spec.fs_attr
                  spec.fs_name
              in
              if
                spec.fs_attr.Field_attr.skip
                || spec.fs_attr.Field_attr.skip_serializing
              then Ok ()
              else add_ser ser
            in
            let check_elem : type a. a elem_codec -> (unit, Error.t) result =
             fun ec ->
              match ec with
              | Elem_schema sub -> check sub
              | Elem_scalar _ | Elem_raw_json -> Ok ()
            in
            let rec check_fields fs =
              match fs with
              | [] -> Ok ()
              | Pack_field spec :: rest ->
                  let* () =
                    match spec.fs_kind with
                    | F_flatten sub -> (
                        match unroll sub with
                        | C_object _ -> check sub
                        | C_union _ ->
                            fail Error.Invalid_argument
                              "field_flatten requires an object record schema")
                    | F_nested { sub; _ } ->
                        let* () = check_named_wire spec in
                        check sub
                    | F_opt_nested { sub; _ } ->
                        let* () = check_named_wire spec in
                        check sub
                    | F_array { elem; _ } ->
                        let* () = check_named_wire spec in
                        check_elem elem
                    | F_list { elem; _ } ->
                        let* () = check_named_wire spec in
                        check_elem elem
                    | F_map { elem; _ } ->
                        let* () = check_named_wire spec in
                        check_elem elem
                    | F_scalar _ | F_opt_scalar _ | F_default_scalar _
                    | F_raw_json _ ->
                        check_named_wire spec
                  in
                  check_fields rest
            in
            check_fields fields)
    | S_union { su_id; su_name; su_tagging; su_rename_all; su_cases; _ } ->
        if List.exists (Int.equal su_id) !visited then Ok ()
        else (
          visited := su_id :: !visited;
          if String.equal su_name "" then
            fail Error.Invalid_argument "Union schema name must be non-empty"
          else
            let* () =
              match su_cases with
              | [] ->
                  fail Error.Invalid_argument
                    "Union schema must have at least one case"
              | _ :: _ -> Ok ()
            in
            let* () =
              match su_tagging with
              | Tag_internal { tag } ->
                  if String.equal tag "" then
                    fail Error.Invalid_argument
                      "Internally tagged union tag key must be non-empty"
                  else Ok ()
              | Tag_adjacent { tag; content } ->
                  if
                    String.equal tag "" || String.equal content ""
                    || String.equal tag content
                  then
                    fail Error.Invalid_argument
                      "Adjacently tagged union requires distinct non-empty tag and content keys"
                  else Ok ()
              | Tag_external | Tag_untagged -> Ok ()
            in
            let tags_seen = ref [] in
            let rec check_cases cs =
              match cs with
              | [] -> Ok ()
              | c :: rest ->
                  let* primary, _ =
                    match c with
                    | Case_unit u ->
                        resolve_case_wires su_rename_all u.cu_name
                          u.cu_wire_override u.cu_aliases
                    | Case_scalar sc_case -> (
                        match su_tagging with
                        | Tag_internal _ ->
                            fail Error.Invalid_argument
                              "Internally tagged union cannot wrap scalar payload cases"
                        | Tag_external | Tag_adjacent _ | Tag_untagged ->
                            resolve_case_wires su_rename_all sc_case.cs_name
                              sc_case.cs_wire_override sc_case.cs_aliases)
                    | Case_record rc_case ->
                        let* () =
                          match su_tagging with
                          | Tag_internal _ -> (
                              match unroll rc_case.cr_sub with
                              | C_union _ ->
                                  fail Error.Invalid_argument
                                    "Internally tagged union case requires an object schema"
                              | C_object _ -> check rc_case.cr_sub)
                          | Tag_external | Tag_adjacent _ | Tag_untagged ->
                              check rc_case.cr_sub
                        in
                        resolve_case_wires su_rename_all rc_case.cr_name
                          rc_case.cr_wire_override rc_case.cr_aliases
                  in
                  if List.exists (String.equal primary) !tags_seen then
                    fail Error.Duplicate_key
                      (Printf.sprintf "Duplicate union case wire tag '%s'"
                         primary)
                  else (
                    tags_seen := primary :: !tags_seen;
                    check_cases rest)
            in
            check_cases su_cases)
  in
  check s

(** Tests equality of two elements using an {!elem_codec}.
    @param ec Element codec.
    @param a First element.
    @param b Second element.
    @return [true] if equal. *)
let rec elem_equal : type a. a elem_codec -> a -> a -> bool =
 fun ec a b ->
  match ec with
  | Elem_scalar w -> Scalar.equal w a b
  | Elem_schema sub -> equal sub a b
  | Elem_raw_json -> Json_value.equal a b

(** Tests structural equality of two ['r] values according to [s].
    @param s Record or union schema.
    @param a First value.
    @param b Second value.
    @return [true] when all fields/cases compare equal. *)
and equal : type r. r schema -> r -> r -> bool =
 fun s a b ->
  match unroll s with
  | C_object { so_fields; _ } ->
      let fields = collect_fields so_fields in
      List.for_all
        (fun (Pack_field spec) ->
          let va = spec.fs_get a in
          let vb = spec.fs_get b in
          match spec.fs_kind with
          | F_scalar w -> Scalar.equal w va vb
          | F_opt_scalar { witness; _ } -> Option.equal (Scalar.equal witness) va vb
          | F_default_scalar { witness; _ } -> Scalar.equal witness va vb
          | F_nested { sub; _ } -> equal sub va vb
          | F_opt_nested { sub; _ } -> Option.equal (equal sub) va vb
          | F_array { elem; _ } ->
              Int.equal (Array.length va) (Array.length vb)
              &&
              let rec loop i =
                if i >= Array.length va then true
                else elem_equal elem va.(i) vb.(i) && loop (i + 1)
              in
              loop 0
          | F_list { elem; _ } -> List.equal (elem_equal elem) va vb
          | F_map { elem; _ } ->
              List.equal
                (fun (ka, xa) (kb, xb) ->
                  String.equal ka kb && elem_equal elem xa xb)
                va vb
          | F_flatten sub -> equal sub va vb
          | F_raw_json _ -> Json_value.equal va vb)
        fields
  | C_union { su_cases; _ } ->
      let rec check_cases cs =
        match cs with
        | [] -> false
        | Case_unit u :: rest ->
            if u.cu_match a then u.cu_match b
            else if u.cu_match b then false
            else check_cases rest
        | Case_scalar sc :: rest -> (
            match (sc.cs_project a, sc.cs_project b) with
            | Some xa, Some xb -> Scalar.equal sc.cs_witness xa xb
            | Some _, None | None, Some _ -> false
            | None, None -> check_cases rest)
        | Case_record rc :: rest -> (
            match (rc.cr_project a, rc.cr_project b) with
            | Some xa, Some xb -> equal rc.cr_sub xa xb
            | Some _, None | None, Some _ -> false
            | None, None -> check_cases rest)
      in
      check_cases su_cases

(** Checks pairwise uniqueness of array elements when `unique_items = true`.
    @param field Field identifier for error reporting.
    @param ec Element codec.
    @param arr Array to inspect.
    @return [Ok ()] or [Error Constraint_violation]. *)
let check_unique_array ~field ec arr =
  let n = Array.length arr in
  let rec outer i =
    if i >= n then Ok ()
    else
      let rec inner j =
        if j >= n then outer (i + 1)
        else if elem_equal ec arr.(i) arr.(j) then
          Error
            (Error.make ~path:[ field ] ~column_or_field:field
               Error.Constraint_violation
               (Printf.sprintf
                  "Duplicate array items at indices %d and %d in field '%s'" i j
                  field))
        else inner (j + 1)
      in
      inner (i + 1)
  in
  outer 0

(** Validates a single scalar value against [attr] numeric and length bounds.
    @param field Field name.
    @param attr Field attributes.
    @param w Scalar witness.
    @param v Scalar value.
    @return [Ok ()] or [Error Constraint_violation]. *)
let validate_scalar_bounds ~field attr w v =
  let* () =
    match Scalar.numeric_value w v with
    | None -> Ok ()
    | Some num -> Field_attr.check_numeric_bounds ~field attr num
  in
  match Scalar.length_value w v with
  | None -> Ok ()
  | Some len -> Field_attr.check_length_bounds ~field attr len

(** Validates an element using [ec].
    @param ec Element codec.
    @param v Element value.
    @return [Ok ()] or [Error e]. *)
let rec validate_elem : type a. a elem_codec -> a -> (unit, Error.t) result =
 fun ec v ->
  match ec with
  | Elem_scalar _ | Elem_raw_json -> Ok ()
  | Elem_schema sub -> validate sub v

(** Validates a single field value against its own constraints and any nested schemas.
    @param spec Field specification.
    @param v Current field value.
    @return [Ok ()] or [Error Constraint_violation]. *)
and validate_field_value : type r a.
    (r, a) field_spec -> a -> (unit, Error.t) result =
 fun spec v ->
  let fname = spec.fs_name in
  let attr = spec.fs_attr in
  match spec.fs_kind with
  | F_scalar w -> validate_scalar_bounds ~field:fname attr w v
  | F_opt_scalar { witness; _ } -> (
      match v with
      | None -> Ok ()
      | Some inner ->
          let inner_attr =
            Field_attr.make ?min:attr.Field_attr.min ?max:attr.Field_attr.max
              ~exclusive_min:attr.Field_attr.exclusive_min
              ~exclusive_max:attr.Field_attr.exclusive_max
              ?min_len:attr.Field_attr.min_len
              ?max_len:attr.Field_attr.max_len ()
          in
          validate_scalar_bounds ~field:fname inner_attr witness inner)
  | F_default_scalar { witness; _ } ->
      validate_scalar_bounds ~field:fname attr witness v
  | F_nested { sub; _ } ->
      Result.map_error (Error.with_field fname) (validate sub v)
  | F_opt_nested { sub; _ } -> (
      match v with
      | None -> Ok ()
      | Some inner ->
          Result.map_error (Error.with_field fname) (validate sub inner))
  | F_array { elem; _ } ->
      let* () = Field_attr.check_length_bounds ~field:fname attr (Array.length v) in
      let* () =
        if attr.Field_attr.unique_items then
          check_unique_array ~field:fname elem v
        else Ok ()
      in
      Result.map_error (Error.with_field fname)
        (Result_syntax.iter_array (validate_elem elem) v)
  | F_list { elem; _ } ->
      let arr = Array.of_list v in
      let* () = Field_attr.check_length_bounds ~field:fname attr (Array.length arr) in
      let* () =
        if attr.Field_attr.unique_items then
          check_unique_array ~field:fname elem arr
        else Ok ()
      in
      Result.map_error (Error.with_field fname)
        (Result_syntax.iter_array (validate_elem elem) arr)
  | F_map { elem; _ } ->
      let* () = Field_attr.check_length_bounds ~field:fname attr (List.length v) in
      let rec check_entries xs =
        match xs with
        | [] -> Ok ()
        | (k, mv) :: rest ->
            let* () =
              Result.map_error
                (fun e -> Error.with_field fname (Error.with_field k e))
                (validate_elem elem mv)
            in
            check_entries rest
      in
      check_entries v
  | F_flatten sub -> validate sub v
  | F_raw_json _ -> Ok ()

(** Validates all field and nested constraints (`min`, `max`, `min_len`, `max_len`, `unique_items`) on [v].
    @param s Record or union schema.
    @param v Value to validate.
    @return [Ok ()] or [Error Constraint_violation]. *)
and validate : type r. r schema -> r -> (unit, Error.t) result =
 fun s v ->
  match unroll s with
  | C_object { so_fields; _ } ->
      let fields = collect_fields so_fields in
      let rec loop fs =
        match fs with
        | [] -> Ok ()
        | Pack_field spec :: rest ->
            let* () = validate_field_value spec (spec.fs_get v) in
            loop rest
      in
      loop fields
  | C_union { su_name; su_cases; _ } ->
      let rec check_cases cs =
        match cs with
        | [] ->
            fail Error.Unknown_variant
              (Printf.sprintf "No union case matched value of '%s'" su_name)
        | Case_unit u :: rest ->
            if u.cu_match v then Ok () else check_cases rest
        | Case_scalar sc :: rest -> (
            match sc.cs_project v with
            | Some _ -> Ok ()
            | None -> check_cases rest)
        | Case_record rc :: rest -> (
            match rc.cr_project v with
            | Some sub_v -> validate rc.cr_sub sub_v
            | None -> check_cases rest)
      in
      check_cases su_cases

(** Encodes a single element into an owned {!Dom.t} using [ec].
    @param ec Element codec.
    @param v Element value.
    @return [Ok dom_node] or [Error e]. *)
let rec elem_to_dom : type a.
    a elem_codec -> a -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result =
 fun ec v ->
  match ec with
  | Elem_scalar w -> Scalar.to_dom w v
  | Elem_schema sub -> to_dom sub v
  | Elem_raw_json -> Dom.of_json_value v

(** Encodes an array of elements into an owned JSON array {!Dom.t}.
    @param ec Element codec.
    @param items Element array.
    @return [Ok arr_dom] or [Error e]. *)
and encode_array_dom : type a.
    a elem_codec -> a array -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result =
 fun ec items ->
  let* arr_node = Dom.empty_array () in
  let* arr = Dom.Arr.of_dom arr_node in
  let* () =
    Result_syntax.iter_array
      (fun item ->
        let* child = elem_to_dom ec item in
        let res = Dom.Arr.append arr child in
        let _ = Dom.close child in
        res)
      items
  in
  let _ = Dom.Arr.close arr in
  Ok arr_node

(** Writes all serialized properties of an object record [v] into an existing mutable {!Dom.Obj.obj}.
    @param s Object schema.
    @param target_obj Destination mutable C JSON object handle.
    @param v Source record value.
    @return [Ok ()] or [Error e]. *)
and write_object_fields_to_dom : type r.
    r schema -> (Dom.owned, Dom.rw) Dom.Obj.obj -> r -> (unit, Error.t) result =
 fun s target_obj v ->
  match unroll s with
  | C_union _ ->
      fail Error.Invalid_argument
        "Expected object record schema for inline object serialization"
  | C_object { so_container; so_fields; _ } ->
      let fields = collect_fields so_fields in
      let set_prop key child_node =
        let res = Dom.Obj.set target_obj key child_node in
        let _ = Dom.close child_node in
        res
      in
      let rec loop fs =
        match fs with
        | [] -> Ok ()
        | Pack_field spec :: rest ->
            let fv = spec.fs_get v in
            let* () =
              if Field_attr.should_skip_ser spec.fs_attr fv then Ok ()
              else
                let* () = validate_field_value spec fv in
                match spec.fs_kind with
                | F_flatten sub -> write_object_fields_to_dom sub target_obj fv
                | F_scalar w ->
                    let* key =
                      Field_attr.resolve_ser_name so_container spec.fs_attr
                        spec.fs_name
                    in
                    let* node =
                      Result.map_error (Error.with_field key) (Scalar.to_dom w fv)
                    in
                    set_prop key node
                | F_opt_scalar { witness; emit_null } -> (
                    let* key =
                      Field_attr.resolve_ser_name so_container spec.fs_attr
                        spec.fs_name
                    in
                    match fv with
                    | None ->
                        if emit_null then
                          let* n = Dom.null () in
                          set_prop key n
                        else Ok ()
                    | Some inner ->
                        let* node =
                          Result.map_error (Error.with_field key)
                            (Scalar.to_dom witness inner)
                        in
                        set_prop key node)
                | F_default_scalar { witness; default; omit_default } ->
                    if omit_default && Scalar.equal witness fv default then Ok ()
                    else
                      let* key =
                        Field_attr.resolve_ser_name so_container spec.fs_attr
                          spec.fs_name
                      in
                      let* node =
                        Result.map_error (Error.with_field key)
                          (Scalar.to_dom witness fv)
                      in
                      set_prop key node
                | F_nested { sub; _ } ->
                    let* key =
                      Field_attr.resolve_ser_name so_container spec.fs_attr
                        spec.fs_name
                    in
                    let* node =
                      Result.map_error (Error.with_field key) (to_dom sub fv)
                    in
                    set_prop key node
                | F_opt_nested { sub; emit_null } -> (
                    let* key =
                      Field_attr.resolve_ser_name so_container spec.fs_attr
                        spec.fs_name
                    in
                    match fv with
                    | None ->
                        if emit_null then
                          let* n = Dom.null () in
                          set_prop key n
                        else Ok ()
                    | Some inner ->
                        let* node =
                          Result.map_error (Error.with_field key)
                            (to_dom sub inner)
                        in
                        set_prop key node)
                | F_array { elem; _ } ->
                    let* key =
                      Field_attr.resolve_ser_name so_container spec.fs_attr
                        spec.fs_name
                    in
                    let* node =
                      Result.map_error (Error.with_field key)
                        (encode_array_dom elem fv)
                    in
                    set_prop key node
                | F_list { elem; _ } ->
                    let* key =
                      Field_attr.resolve_ser_name so_container spec.fs_attr
                        spec.fs_name
                    in
                    let* node =
                      Result.map_error (Error.with_field key)
                        (encode_array_dom elem (Array.of_list fv))
                    in
                    set_prop key node
                | F_map { elem; _ } ->
                    let* key =
                      Field_attr.resolve_ser_name so_container spec.fs_attr
                        spec.fs_name
                    in
                    let* map_node = Dom.empty_object () in
                    let* map_obj = Dom.Obj.of_dom map_node in
                    let rec write_kvs kvs =
                      match kvs with
                      | [] -> Ok ()
                      | (mk, mv) :: krest ->
                          let* child =
                            Result.map_error
                              (fun e ->
                                Error.with_field key (Error.with_field mk e))
                              (elem_to_dom elem mv)
                          in
                          let* () = Dom.Obj.set map_obj mk child in
                          let _ = Dom.close child in
                          write_kvs krest
                    in
                    let res = write_kvs fv in
                    let _ = Dom.Obj.close map_obj in
                    let* () =
                      match res with
                      | Ok () -> Ok ()
                      | Error e ->
                          let _ = Dom.close map_node in
                          Error e
                    in
                    set_prop key map_node
                | F_raw_json _ ->
                    let* key =
                      Field_attr.resolve_ser_name so_container spec.fs_attr
                        spec.fs_name
                    in
                    let* node =
                      Result.map_error (Error.with_field key)
                        (Dom.of_json_value fv)
                    in
                    set_prop key node
            in
            loop rest
      in
      loop fields

(** Serializes [v] directly into an owned mutable C {!Dom.t} node without intermediate {!Json_value.t} allocation.
    @param s Record or union schema.
    @param v Value to encode.
    @return [Ok dom_node] or [Error e]. *)
and to_dom : type r. r schema -> r -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result
    =
 fun s v ->
  match unroll s with
  | C_object _ ->
      let* root = Dom.empty_object () in
      let* obj = Dom.Obj.of_dom root in
      let res = write_object_fields_to_dom s obj v in
      let _ = Dom.Obj.close obj in
      let* () =
        match res with
        | Ok () -> Ok ()
        | Error e ->
            let _ = Dom.close root in
            Error e
      in
      Ok root
  | C_union { su_name; su_tagging; su_rename_all; su_cases; _ } ->
      let encode_matched wire_tag payload_kind =
        match (su_tagging, payload_kind) with
        | Tag_external, `Unit -> Dom.string wire_tag
        | Tag_external, `Node mk_node ->
            let* payload = mk_node () in
            let* wrapper = Dom.empty_object () in
            let* obj = Dom.Obj.of_dom wrapper in
            let res = Dom.Obj.set obj wire_tag payload in
            let _ = Dom.Obj.close obj in
            let _ = Dom.close payload in
            let* () = res in
            Ok wrapper
        | Tag_internal { tag }, `Unit ->
            let* wrapper = Dom.empty_object () in
            let* obj = Dom.Obj.of_dom wrapper in
            let* tnode = Dom.string wire_tag in
            let res = Dom.Obj.set obj tag tnode in
            let _ = Dom.close tnode in
            let _ = Dom.Obj.close obj in
            let* () = res in
            Ok wrapper
        | Tag_internal { tag }, `Record write_rec ->
            let* wrapper = Dom.empty_object () in
            let* obj = Dom.Obj.of_dom wrapper in
            let* tnode = Dom.string wire_tag in
            let* () = Dom.Obj.set obj tag tnode in
            let _ = Dom.close tnode in
            let res = write_rec obj in
            let _ = Dom.Obj.close obj in
            let* () = res in
            Ok wrapper
        | Tag_internal _, `Node _ ->
            fail Error.Invalid_argument
              "Internally tagged union cannot serialize non-object scalar case"
        | Tag_adjacent { tag; _ }, `Unit ->
            let* wrapper = Dom.empty_object () in
            let* obj = Dom.Obj.of_dom wrapper in
            let* tnode = Dom.string wire_tag in
            let res = Dom.Obj.set obj tag tnode in
            let _ = Dom.close tnode in
            let _ = Dom.Obj.close obj in
            let* () = res in
            Ok wrapper
        | Tag_adjacent { tag; content }, `Node mk_node ->
            let* payload = mk_node () in
            let* wrapper = Dom.empty_object () in
            let* obj = Dom.Obj.of_dom wrapper in
            let* tnode = Dom.string wire_tag in
            let* () = Dom.Obj.set obj tag tnode in
            let _ = Dom.close tnode in
            let res = Dom.Obj.set obj content payload in
            let _ = Dom.close payload in
            let _ = Dom.Obj.close obj in
            let* () = res in
            Ok wrapper
        | Tag_adjacent { tag; content }, `Record write_rec ->
            let* payload = Dom.empty_object () in
            let* pobj = Dom.Obj.of_dom payload in
            let* () = write_rec pobj in
            let _ = Dom.Obj.close pobj in
            let* wrapper = Dom.empty_object () in
            let* obj = Dom.Obj.of_dom wrapper in
            let* tnode = Dom.string wire_tag in
            let* () = Dom.Obj.set obj tag tnode in
            let _ = Dom.close tnode in
            let res = Dom.Obj.set obj content payload in
            let _ = Dom.close payload in
            let _ = Dom.Obj.close obj in
            let* () = res in
            Ok wrapper
        | Tag_untagged, `Unit -> Dom.string wire_tag
        | Tag_untagged, `Node mk_node -> mk_node ()
        | Tag_untagged, `Record write_rec ->
            let* wrapper = Dom.empty_object () in
            let* obj = Dom.Obj.of_dom wrapper in
            let res = write_rec obj in
            let _ = Dom.Obj.close obj in
            let* () = res in
            Ok wrapper
        | Tag_external, `Record write_rec ->
            let* payload = Dom.empty_object () in
            let* pobj = Dom.Obj.of_dom payload in
            let* () = write_rec pobj in
            let _ = Dom.Obj.close pobj in
            let* wrapper = Dom.empty_object () in
            let* obj = Dom.Obj.of_dom wrapper in
            let res = Dom.Obj.set obj wire_tag payload in
            let _ = Dom.close payload in
            let _ = Dom.Obj.close obj in
            let* () = res in
            Ok wrapper
      in
      let rec find_case cs =
        match cs with
        | [] ->
            fail Error.Unknown_variant
              (Printf.sprintf "No union case matched value of '%s'" su_name)
        | Case_unit u :: rest ->
            if u.cu_match v then
              let* wire, _ =
                resolve_case_wires su_rename_all u.cu_name u.cu_wire_override
                  u.cu_aliases
              in
              encode_matched wire `Unit
            else find_case rest
        | Case_scalar sc :: rest -> (
            match sc.cs_project v with
            | None -> find_case rest
            | Some sv ->
                let* wire, _ =
                  resolve_case_wires su_rename_all sc.cs_name
                    sc.cs_wire_override sc.cs_aliases
                in
                encode_matched wire (`Node (fun () -> Scalar.to_dom sc.cs_witness sv)))
        | Case_record rc :: rest -> (
            match rc.cr_project v with
            | None -> find_case rest
            | Some rv -> (
                let* wire, _ =
                  resolve_case_wires su_rename_all rc.cr_name
                    rc.cr_wire_override rc.cr_aliases
                in
                match unroll rc.cr_sub with
                | C_object _ ->
                    encode_matched wire
                      (`Record
                         (fun pobj ->
                           write_object_fields_to_dom rc.cr_sub pobj rv))
                | C_union _ ->
                    encode_matched wire (`Node (fun () -> to_dom rc.cr_sub rv))))
      in
      find_case su_cases

(** Looks up the first matching wire property from [accepted_keys] on [obj], recording consumed keys in [used_keys].
    @param used_keys Mutable list of consumed object keys (for `deny_unknown_fields` & flatten exclusion).
    @param obj Live C JSON object handle.
    @param accepted_keys Ordered list of accepted wire keys.
    @return [Ok (Some (matched_key, child_dom))] or [Ok None]. *)
let lookup_accepted_dom ~used_keys obj accepted_keys =
  let rec try_keys ks =
    match ks with
    | [] -> Ok None
    | k :: rest -> (
        let* found = Dom.Obj.get_opt obj k in
        match found with
        | Some child ->
            if not (List.exists (String.equal k) !used_keys) then
              used_keys := k :: !used_keys
            else ();
            Ok (Some (k, child))
        | None -> try_keys rest)
  in
  try_keys accepted_keys

(** Checks whether [node] has JSON kind [Dom.Null].
    @param node DOM node to inspect.
    @return [Ok true] when [Null], [Ok false] otherwise. *)
let is_dom_null node =
  let+ k = Dom.get_kind node in
  match k with
  | Dom.Null -> true
  | Dom.Bool | Dom.Number | Dom.String | Dom.Array | Dom.Object -> false

(** Decodes a single collection/map element from a C {!Dom.t} node.
    @param ec Element codec.
    @param dom Source DOM node.
    @return [Ok elem] or [Error e]. *)
let rec elem_of_dom : type a own perm.
    a elem_codec -> (own, perm) Dom.t -> (a, Error.t) result =
 fun ec dom ->
  match ec with
  | Elem_scalar w -> Scalar.of_dom w dom
  | Elem_schema sub -> of_dom sub dom
  | Elem_raw_json -> Dom.to_json_value dom

(** Decodes a JSON array {!Dom.t} into an OCaml ['a array].
    @param ec Element codec.
    @param dom Source JSON array DOM node.
    @return [Ok decoded_arr] or [Error e]. *)
and decode_array_dom : type a own perm.
    a elem_codec -> (own, perm) Dom.t -> (a array, Error.t) result =
 fun ec dom ->
  let* arr = Dom.Arr.of_dom dom in
  let* children = Dom.Arr.to_array arr in
  let _ = Dom.Arr.close arr in
  Result_syntax.map_array (elem_of_dom ec) children

(** Extracts the primary deserialization wire name from [accepted].
    @param fallback Fallback field identifier.
    @param accepted Non-empty accepted wire names list.
    @return Primary wire name. *)
and primary_de_name fallback accepted =
  Option.value ~default:fallback (List.nth_opt accepted 0)

(** Decodes a single field from [obj] given container configuration.
    @param used_keys Mutable list of consumed wire keys.
    @param container Container `@serde` attributes.
    @param obj Source JSON object handle.
    @param spec Field specification.
    @return [Ok field_val] or structured [Error e]. *)
and decode_field_from_obj : type r a own perm.
    used_keys:string list ref ->
    Field_attr.container ->
    (own, perm) Dom.Obj.obj ->
    (r, a) field_spec ->
    (a, Error.t) result =
 fun ~used_keys container obj spec ->
  match spec.fs_kind with
  | F_flatten sub -> decode_object_from_obj ~used_keys ~check_unknown:false sub obj
  | F_scalar w ->
      if Field_attr.should_skip_de spec.fs_attr then
        Error
          (Error.make ~path:[ spec.fs_name ] ~column_or_field:spec.fs_name
             Error.Missing_field
             (Printf.sprintf
                "Skipped field '%s' requires field_default or field_opt"
                spec.fs_name))
      else
        let* accepted =
          Field_attr.accepted_de_names container spec.fs_attr spec.fs_name
        in
        let primary = primary_de_name spec.fs_name accepted in
        let* found = lookup_accepted_dom ~used_keys obj accepted in
        (match found with
        | None ->
            Error
              (Error.make ~path:[ primary ] ~column_or_field:primary
                 Error.Missing_field
                 (Printf.sprintf "Missing required field '%s'" primary))
        | Some (k, child) ->
            let* v =
              Result.map_error (Error.with_field k) (Scalar.of_dom w child)
            in
            let+ () = validate_field_value spec v in
            v)
  | F_opt_scalar { witness; _ } ->
      if Field_attr.should_skip_de spec.fs_attr then Ok None
      else
        let* accepted =
          Field_attr.accepted_de_names container spec.fs_attr spec.fs_name
        in
        let* found = lookup_accepted_dom ~used_keys obj accepted in
        (match found with
        | None -> Ok None
        | Some (k, child) ->
            let* is_null = is_dom_null child in
            if is_null then Ok None
            else
              let* inner =
                Result.map_error (Error.with_field k)
                  (Scalar.of_dom witness child)
              in
              let+ () = validate_field_value spec (Some inner) in
              Some inner)
  | F_default_scalar { witness; default; _ } ->
      if Field_attr.should_skip_de spec.fs_attr then
        let+ () = validate_field_value spec default in
        default
      else
        let* accepted =
          Field_attr.accepted_de_names container spec.fs_attr spec.fs_name
        in
        let* found = lookup_accepted_dom ~used_keys obj accepted in
        (match found with
        | None ->
            let+ () = validate_field_value spec default in
            default
        | Some (k, child) ->
            let* is_null = is_dom_null child in
            if is_null then
              let+ () = validate_field_value spec default in
              default
            else
              let* v =
                Result.map_error (Error.with_field k)
                  (Scalar.of_dom witness child)
              in
              let+ () = validate_field_value spec v in
              v)
  | F_nested { sub; default } -> (
      if Field_attr.should_skip_de spec.fs_attr then
        match default with
        | Some d ->
            let+ () = validate_field_value spec d in
            d
        | None ->
            Error
              (Error.make ~path:[ spec.fs_name ] ~column_or_field:spec.fs_name
                 Error.Missing_field
                 (Printf.sprintf
                    "Skipped nested field '%s' has no default value"
                    spec.fs_name))
      else
        let* accepted =
          Field_attr.accepted_de_names container spec.fs_attr spec.fs_name
        in
        let primary = primary_de_name spec.fs_name accepted in
        let* found = lookup_accepted_dom ~used_keys obj accepted in
        match found with
        | None -> (
            match default with
            | Some d ->
                let+ () = validate_field_value spec d in
                d
            | None ->
                Error
                  (Error.make ~path:[ primary ] ~column_or_field:primary
                     Error.Missing_field
                     (Printf.sprintf "Missing required object field '%s'"
                        primary)))
        | Some (k, child) ->
            Result.map_error (Error.with_field k) (of_dom sub child))
  | F_opt_nested { sub; _ } ->
      if Field_attr.should_skip_de spec.fs_attr then Ok None
      else
        let* accepted =
          Field_attr.accepted_de_names container spec.fs_attr spec.fs_name
        in
        let* found = lookup_accepted_dom ~used_keys obj accepted in
        (match found with
        | None -> Ok None
        | Some (k, child) ->
            let* is_null = is_dom_null child in
            if is_null then Ok None
            else
              let+ v =
                Result.map_error (Error.with_field k) (of_dom sub child)
              in
              Some v)
  | F_array { elem; default } -> (
      if Field_attr.should_skip_de spec.fs_attr then
        let v = Option.value ~default:[||] default in
        let+ () = validate_field_value spec v in
        v
      else
        let* accepted =
          Field_attr.accepted_de_names container spec.fs_attr spec.fs_name
        in
        let primary = primary_de_name spec.fs_name accepted in
        let* found = lookup_accepted_dom ~used_keys obj accepted in
        match found with
        | None -> (
            match default with
            | Some d ->
                let+ () = validate_field_value spec d in
                d
            | None ->
                Error
                  (Error.make ~path:[ primary ] ~column_or_field:primary
                     Error.Missing_field
                     (Printf.sprintf "Missing required array field '%s'" primary)))
        | Some (k, child) ->
            let* arr =
              Result.map_error (Error.with_field k) (decode_array_dom elem child)
            in
            let+ () = validate_field_value spec arr in
            arr)
  | F_list { elem; default } -> (
      if Field_attr.should_skip_de spec.fs_attr then
        let v = Option.value ~default:[] default in
        let+ () = validate_field_value spec v in
        v
      else
        let* accepted =
          Field_attr.accepted_de_names container spec.fs_attr spec.fs_name
        in
        let primary = primary_de_name spec.fs_name accepted in
        let* found = lookup_accepted_dom ~used_keys obj accepted in
        match found with
        | None -> (
            match default with
            | Some d ->
                let+ () = validate_field_value spec d in
                d
            | None ->
                Error
                  (Error.make ~path:[ primary ] ~column_or_field:primary
                     Error.Missing_field
                     (Printf.sprintf "Missing required list field '%s'" primary)))
        | Some (k, child) ->
            let* arr =
              Result.map_error (Error.with_field k) (decode_array_dom elem child)
            in
            let xs = Array.to_list arr in
            let+ () = validate_field_value spec xs in
            xs)
  | F_map { elem; default } -> (
      if Field_attr.should_skip_de spec.fs_attr then
        let v = Option.value ~default:[] default in
        let+ () = validate_field_value spec v in
        v
      else
        let* accepted =
          Field_attr.accepted_de_names container spec.fs_attr spec.fs_name
        in
        let primary = primary_de_name spec.fs_name accepted in
        let* found = lookup_accepted_dom ~used_keys obj accepted in
        match found with
        | None -> (
            match default with
            | Some d ->
                let+ () = validate_field_value spec d in
                d
            | None ->
                Error
                  (Error.make ~path:[ primary ] ~column_or_field:primary
                     Error.Missing_field
                     (Printf.sprintf "Missing required map field '%s'" primary)))
        | Some (k, child) ->
            let* mobj =
              Result.map_error (Error.with_field k) (Dom.Obj.of_dom child)
            in
            let* entries = Dom.Obj.to_list mobj in
            let _ = Dom.Obj.close mobj in
            let* pairs =
              Result_syntax.map_list
                (fun (mk, mchild) ->
                  let+ mv =
                    Result.map_error
                      (fun e -> Error.with_field k (Error.with_field mk e))
                      (elem_of_dom elem mchild)
                  in
                  (mk, mv))
                entries
            in
            let+ () = validate_field_value spec pairs in
            pairs)
  | F_raw_json { default } -> (
      if Field_attr.should_skip_de spec.fs_attr then
        Ok (Option.value ~default:Json_value.Null default)
      else
        let* accepted =
          Field_attr.accepted_de_names container spec.fs_attr spec.fs_name
        in
        let primary = primary_de_name spec.fs_name accepted in
        let* found = lookup_accepted_dom ~used_keys obj accepted in
        match found with
        | None -> (
            match default with
            | Some d -> Ok d
            | None ->
                Error
                  (Error.make ~path:[ primary ] ~column_or_field:primary
                     Error.Missing_field
                     (Printf.sprintf "Missing required JSON field '%s'" primary)))
        | Some (k, child) ->
            Result.map_error (Error.with_field k) (Dom.to_json_value child))

(** Evaluates an object record schema directly from a live {!Dom.Obj.obj}.
    @param used_keys Consumed property tracker (pre-populated with discriminator keys when internally tagged).
    @param check_unknown Whether to enforce container `deny_unknown_fields`.
    @param s Object schema.
    @param obj Live C JSON object handle.
    @return [Ok record] or [Error e]. *)
and decode_object_from_obj : type r own perm.
    used_keys:string list ref ->
    check_unknown:bool ->
    r schema ->
    (own, perm) Dom.Obj.obj ->
    (r, Error.t) result =
 fun ~used_keys ~check_unknown s obj ->
  match unroll s with
  | C_union _ ->
      fail Error.Invalid_argument
        "Expected object record schema for object decoding"
  | C_object { so_name; so_container; so_fields; _ } ->
      let rec eval_ast : type f. (r, f) fields_ast -> (f, Error.t) result =
       fun node ->
        match node with
        | Pure ctor -> Ok ctor
        | Ap (prev, spec) ->
            let* fn = eval_ast prev in
            let+ v = decode_field_from_obj ~used_keys so_container obj spec in
            fn v
      in
      let* constructed = eval_ast so_fields in
      if check_unknown && so_container.Field_attr.deny_unknown_fields then
        let* present_keys = Dom.Obj.keys obj in
        let unknown =
          List.find_opt
            (fun pk -> not (List.exists (String.equal pk) !used_keys))
            present_keys
        in
        match unknown with
        | None -> Ok constructed
        | Some bad_key ->
            Error
              (Error.make ~path:[ bad_key ] ~column_or_field:bad_key
                 Error.Unknown_field
                 (Printf.sprintf "Unknown field '%s' in strict record '%s'"
                    bad_key so_name))
      else Ok constructed

(** Deserializes and validates a ['r] value directly from a live C {!Dom.t} node.
    @param s Record or union schema.
    @param dom Source DOM node.
    @return [Ok record] or structured [Error e] with field path breadcrumbs. *)
and of_dom : type r own perm.
    r schema -> (own, perm) Dom.t -> (r, Error.t) result =
 fun s dom ->
  match unroll s with
  | C_object _ ->
      let* obj = Dom.Obj.of_dom dom in
      let used_keys = ref [] in
      let res =
        decode_object_from_obj ~used_keys ~check_unknown:true s obj
      in
      let _ = Dom.Obj.close obj in
      res
  | C_union { su_name; su_tagging; su_rename_all; su_cases; _ } -> (
      let match_case_by_tag tag_val cs =
        let rec loop xs =
          match xs with
          | [] -> Ok None
          | c :: rest ->
              let* _, accepted =
                match c with
                | Case_unit u ->
                    resolve_case_wires su_rename_all u.cu_name u.cu_wire_override
                      u.cu_aliases
                | Case_scalar sc ->
                    resolve_case_wires su_rename_all sc.cs_name
                      sc.cs_wire_override sc.cs_aliases
                | Case_record rc ->
                    resolve_case_wires su_rename_all rc.cr_name
                      rc.cr_wire_override rc.cr_aliases
              in
              if List.exists (String.equal tag_val) accepted then Ok (Some c)
              else loop rest
        in
        loop cs
      in
      match su_tagging with
      | Tag_external -> (
          let* k = Dom.get_kind dom in
          match k with
          | Dom.String -> (
              let* s_tag = Dom.get_string dom in
              let* matched = match_case_by_tag s_tag su_cases in
              match matched with
              | Some (Case_unit u) -> Ok u.cu_inject
              | Some (Case_scalar _ | Case_record _) ->
                  fail Error.Type_mismatch
                    (Printf.sprintf
                       "Union case '%s' requires payload object, got string"
                       s_tag)
              | None ->
                  fail Error.Unknown_variant
                    (Printf.sprintf "Unknown union variant '%s' for '%s'" s_tag
                       su_name))
          | Dom.Object -> (
              let* obj = Dom.Obj.of_dom dom in
              let* entries = Dom.Obj.to_list obj in
              let _ = Dom.Obj.close obj in
              match entries with
              | [ (tag_key, payload_dom) ] -> (
                  let* matched = match_case_by_tag tag_key su_cases in
                  match matched with
                  | Some (Case_unit u) ->
                      let* is_null = is_dom_null payload_dom in
                      if is_null then Ok u.cu_inject
                      else
                        fail Error.Type_mismatch
                          (Printf.sprintf
                             "Unit variant '%s' does not accept payload" tag_key)
                  | Some (Case_scalar sc) ->
                      let+ sv =
                        Result.map_error (Error.with_field tag_key)
                          (Scalar.of_dom sc.cs_witness payload_dom)
                      in
                      sc.cs_inject sv
                  | Some (Case_record rc) ->
                      let+ rv =
                        Result.map_error (Error.with_field tag_key)
                          (of_dom rc.cr_sub payload_dom)
                      in
                      rc.cr_inject rv
                  | None ->
                      fail Error.Unknown_variant
                        (Printf.sprintf "Unknown union variant '%s' for '%s'"
                           tag_key su_name))
              | _ ->
                  fail Error.Type_mismatch
                    "Externally tagged union object must have exactly 1 property")
          | Dom.Null | Dom.Bool | Dom.Number | Dom.Array ->
              fail Error.Type_mismatch
                "Externally tagged union expects JSON string or single-key object")
      | Tag_internal { tag } -> (
          let* obj = Dom.Obj.of_dom dom in
          let* tag_opt = Dom.Obj.get_opt obj tag in
          match tag_opt with
          | None ->
              let _ = Dom.Obj.close obj in
              Error
                (Error.make ~path:[ tag ] ~column_or_field:tag
                   Error.Missing_field
                   (Printf.sprintf "Missing union discriminator '%s'" tag))
          | Some tag_node -> (
              let* tag_val =
                let res = Dom.get_string tag_node in
                match res with
                | Ok s -> Ok s
                | Error e ->
                    let _ = Dom.Obj.close obj in
                    Error (Error.with_field tag e)
              in
              let* matched =
                let res = match_case_by_tag tag_val su_cases in
                match res with
                | Ok m -> Ok m
                | Error e ->
                    let _ = Dom.Obj.close obj in
                    Error e
              in
              match matched with
              | None ->
                  let _ = Dom.Obj.close obj in
                  fail Error.Unknown_variant
                    (Printf.sprintf "Unknown union variant '%s' for '%s'"
                       tag_val su_name)
              | Some (Case_unit u) ->
                  let _ = Dom.Obj.close obj in
                  Ok u.cu_inject
              | Some (Case_scalar _) ->
                  let _ = Dom.Obj.close obj in
                  fail Error.Invalid_argument
                    "Internally tagged union cannot decode scalar case"
              | Some (Case_record rc) ->
                  let used_keys = ref [ tag ] in
                  let res =
                    decode_object_from_obj ~used_keys ~check_unknown:true
                      rc.cr_sub obj
                  in
                  let _ = Dom.Obj.close obj in
                  let+ rv = res in
                  rc.cr_inject rv))
      | Tag_adjacent { tag; content } -> (
          let* obj = Dom.Obj.of_dom dom in
          let* tag_opt = Dom.Obj.get_opt obj tag in
          let* content_opt = Dom.Obj.get_opt obj content in
          let _ = Dom.Obj.close obj in
          match tag_opt with
          | None ->
              Error
                (Error.make ~path:[ tag ] ~column_or_field:tag
                   Error.Missing_field
                   (Printf.sprintf "Missing union tag field '%s'" tag))
          | Some tag_node -> (
              let* tag_val =
                Result.map_error (Error.with_field tag) (Dom.get_string tag_node)
              in
              let* matched = match_case_by_tag tag_val su_cases in
              match matched with
              | None ->
                  fail Error.Unknown_variant
                    (Printf.sprintf "Unknown union variant '%s' for '%s'"
                       tag_val su_name)
              | Some (Case_unit u) -> Ok u.cu_inject
              | Some (Case_scalar sc) -> (
                  match content_opt with
                  | None ->
                      Error
                        (Error.make ~path:[ content ] ~column_or_field:content
                           Error.Missing_field
                           (Printf.sprintf "Missing union content field '%s'"
                              content))
                  | Some cnode ->
                      let+ sv =
                        Result.map_error (Error.with_field content)
                          (Scalar.of_dom sc.cs_witness cnode)
                      in
                      sc.cs_inject sv)
              | Some (Case_record rc) -> (
                  match content_opt with
                  | None ->
                      Error
                        (Error.make ~path:[ content ] ~column_or_field:content
                           Error.Missing_field
                           (Printf.sprintf "Missing union content field '%s'"
                              content))
                  | Some cnode ->
                      let+ rv =
                        Result.map_error (Error.with_field content)
                          (of_dom rc.cr_sub cnode)
                      in
                      rc.cr_inject rv)))
      | Tag_untagged ->
          let rec try_cases cs =
            match cs with
            | [] ->
                fail Error.Type_mismatch
                  (Printf.sprintf "Input did not match any case of untagged union '%s'"
                     su_name)
            | Case_unit u :: rest -> (
                let* _, accepted =
                  resolve_case_wires su_rename_all u.cu_name u.cu_wire_override
                    u.cu_aliases
                in
                match Dom.get_string dom with
                | Ok s_val when List.exists (String.equal s_val) accepted ->
                    Ok u.cu_inject
                | Ok _ | Error _ -> try_cases rest)
            | Case_scalar sc :: rest -> (
                match Scalar.of_dom sc.cs_witness dom with
                | Ok sv -> Ok (sc.cs_inject sv)
                | Error _ -> try_cases rest)
            | Case_record rc :: rest -> (
                match of_dom rc.cr_sub dom with
                | Ok rv -> Ok (rc.cr_inject rv)
                | Error _ -> try_cases rest)
          in
          try_cases su_cases)

(** Serializes [v] into a pure {!Json_value.t} AST.
    @param s Record or union schema.
    @param v Value to encode.
    @return [Ok json_val] or [Error e]. *)
let to_json_value s v =
  let* dom = to_dom s v in
  let res = Dom.to_json_value dom in
  let _ = Dom.close dom in
  res

(** Deserializes and validates a ['r] value from a pure {!Json_value.t} AST.
    @param s Record or union schema.
    @param jv Source JSON value.
    @return [Ok record] or structured [Error e]. *)
let of_json_value s jv =
  let* dom = Dom.of_json_value jv in
  let res = of_dom s dom in
  let _ = Dom.close dom in
  res

(** Serializes [v] to a UTF-8 JSON string (compact, pretty, or RFC 8785 JCS canonical).
    @param pretty Pretty-print with indentation when [true] (defaults to [false]).
    @param canonical Emit RFC 8785 JCS canonical JSON when [true] (defaults to [false]).
    @param s Record or union schema.
    @param v Value to serialize.
    @return [Ok json_str] or [Error e]. *)
let to_json_string ?pretty ?canonical s v =
  let* dom = to_dom s v in
  let res = Dom.to_string ?pretty ?canonical dom in
  let _ = Dom.close dom in
  res

(** Parses and deserializes a UTF-8 JSON / JSONC string into ['r].
    @param options Optional parser profile (defaults to {!Parse_options.strict}).
    @param s Record or union schema.
    @param json_str Input JSON text.
    @return [Ok record] or structured [Error e]. *)
let of_json_string ?options s json_str =
  let* dom = Dom.parse_string ?options json_str in
  let res = of_dom s dom in
  let _ = Dom.close dom in
  res

(** Computes an RFC 7396 JSON Merge Patch AST transforming [src_jv] into [dst_jv].
    @param src_jv Baseline JSON AST.
    @param dst_jv Target JSON AST.
    @return Minimal RFC 7396 Merge Patch {!Json_value.t}. *)
let rec compute_merge_diff src_jv dst_jv =
  match dst_jv with
  | Json_value.Null | Json_value.Bool _ | Json_value.Number _
  | Json_value.String _ | Json_value.Array _ ->
      dst_jv
  | Json_value.Object dst_kv ->
      let src_kv = Result.value ~default:[] (Json_value.as_assoc src_jv) in
      let changed = ref [] in
      List.iter
        (fun (dk, dv) ->
          match List.assoc_opt dk src_kv with
          | None ->
              changed := (dk, compute_merge_diff Json_value.Null dv) :: !changed
          | Some sv ->
              if Json_value.equal sv dv then ()
              else changed := (dk, compute_merge_diff sv dv) :: !changed)
        dst_kv;
      List.iter
        (fun (sk, _) ->
          if Option.is_none (List.assoc_opt sk dst_kv) then
            changed := (sk, Json_value.Null) :: !changed
          else ())
        src_kv;
      Json_value.Object (List.rev !changed)

(** Computes an RFC 7396 JSON Merge Patch string transforming [src] into [dst].
    @param s Record or union schema.
    @param src Baseline value.
    @param dst Target value.
    @return [Ok merge_patch_json] or [Error e]. *)
let diff_merge_patch s ~src ~dst =
  let* src_jv = to_json_value s src in
  let* dst_jv = to_json_value s dst in
  let patch_jv = compute_merge_diff src_jv dst_jv in
  Json_value.to_string patch_jv

(** Applies an RFC 7396 JSON Merge Patch string onto [v] and decodes the updated ['r].
    @param s Record or union schema.
    @param v Baseline value.
    @param patch_json RFC 7396 Merge Patch JSON text.
    @return [Ok updated_record] or [Error e]. *)
let apply_merge_patch s v patch_json =
  let* base_dom = to_dom s v in
  let* patch_dom =
    let res = Dom.parse_string patch_json in
    match res with
    | Ok p -> Ok p
    | Error e ->
        let _ = Dom.close base_dom in
        Error e
  in
  let patched_res = Patch.merge_patch_dom base_dom patch_dom in
  let _ = Dom.close base_dom in
  let _ = Dom.close patch_dom in
  let* patched_dom = patched_res in
  let res = of_dom s patched_dom in
  let _ = Dom.close patched_dom in
  res

(** Applies an RFC 6902 JSON Patch operation list onto [v] and decodes the updated ['r].
    @param s Record or union schema.
    @param v Baseline value.
    @param ops Ordered list of RFC 6902 patch operations.
    @return [Ok updated_record] or [Error Patch_test_failed] / [Error e]. *)
let apply_json_patch s v ops =
  let* base_dom = to_dom s v in
  let patched_res = Patch.apply_dom base_dom ops in
  let _ = Dom.close base_dom in
  let* patched_dom = patched_res in
  let res = of_dom s patched_dom in
  let _ = Dom.close patched_dom in
  res

(** Uppercase hex table for RFC 3986 percent-encoding. *)
let upper_hex = "0123456789ABCDEF"

(** Percent-encodes [s] for `application/x-www-form-urlencoded` keys and values.
    @param s Raw UTF-8 string.
    @return URL-encoded ASCII string. *)
let url_encode s =
  let buf = Buffer.create (String.length s + 8) in
  String.iter
    (fun c ->
      if
        (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')
        || (c >= '0' && c <= '9') || Char.equal c '-' || Char.equal c '_'
        || Char.equal c '.' || Char.equal c '~'
      then Buffer.add_char buf c
      else if Char.equal c ' ' then Buffer.add_char buf '+'
      else (
        let code = Char.code c in
        Buffer.add_char buf '%';
        Buffer.add_char buf upper_hex.[(code lsr 4) land 0x0F];
        Buffer.add_char buf upper_hex.[code land 0x0F]))
    s;
  Buffer.contents buf

(** Converts a single hex character into `0..15` or `-1`.
    @param c Candidate hex digit.
    @return Hex digit value or `-1`. *)
let url_hex_val c =
  if c >= '0' && c <= '9' then Char.code c - Char.code '0'
  else if c >= 'a' && c <= 'f' then Char.code c - Char.code 'a' + 10
  else if c >= 'A' && c <= 'F' then Char.code c - Char.code 'A' + 10
  else -1

(** Decodes an `application/x-www-form-urlencoded` component (`+` -> space, `%XX` -> byte).
    @param s URL-encoded component string.
    @return [Ok decoded] or [Error Parse]. *)
let url_decode s =
  let n = String.length s in
  let buf = Buffer.create n in
  let rec loop i =
    if i >= n then Ok (Buffer.contents buf)
    else
      let c = s.[i] in
      if Char.equal c '+' then (
        Buffer.add_char buf ' ';
        loop (i + 1))
      else if Char.equal c '%' then
        if i + 2 >= n then fail Error.Parse "Truncated %XX escape in form string"
        else
          let hi = url_hex_val s.[i + 1] in
          let lo = url_hex_val s.[i + 2] in
          if hi < 0 || lo < 0 then
            fail Error.Parse "Invalid %XX hex digits in form string"
          else (
            Buffer.add_char buf (Char.chr ((hi lsl 4) lor lo));
            loop (i + 3))
      else (
        Buffer.add_char buf c;
        loop (i + 1))
  in
  loop 0

(** Formats an element value as a flat form string (scalar wire string or compact JSON for nested objects).
    @param ec Element codec.
    @param v Element value.
    @return [Ok form_val] or [Error e]. *)
let elem_to_form_val : type a. a elem_codec -> a -> (string, Error.t) result =
 fun ec v ->
  match ec with
  | Elem_scalar w -> Scalar.to_wire_string w v
  | Elem_schema sub -> to_json_string sub v
  | Elem_raw_json -> Json_value.to_string v

(** Parses an element value from a flat form string.
    @param ec Element codec.
    @param raw Raw decoded form value string.
    @return [Ok elem] or [Error e]. *)
let elem_of_form_val : type a. a elem_codec -> string -> (a, Error.t) result =
 fun ec raw ->
  match ec with
  | Elem_scalar w -> Scalar.of_wire_string w raw
  | Elem_schema sub -> of_json_string sub raw
  | Elem_raw_json -> Json_value.of_string raw

(** Collects `(key, value)` form pairs for an object record [v].
    @param s Object schema.
    @param v Record value.
    @return [Ok pairs] or [Error e]. *)
let rec collect_form_pairs : type r.
    r schema -> r -> ((string * string) list, Error.t) result =
 fun s v ->
  match unroll s with
  | C_union _ ->
      fail Error.Invalid_argument
        "Form-urlencoded serialization requires an object record schema"
  | C_object { so_container; so_fields; _ } ->
      let fields = collect_fields so_fields in
      let rec loop fs acc_rev =
        match fs with
        | [] -> Ok (List.rev acc_rev)
        | Pack_field spec :: rest ->
            let fv = spec.fs_get v in
            if Field_attr.should_skip_ser spec.fs_attr fv then loop rest acc_rev
            else
              let* () = validate_field_value spec fv in
              let* pairs =
                match spec.fs_kind with
                | F_flatten sub -> collect_form_pairs sub fv
                | F_scalar w ->
                    let* k =
                      Field_attr.resolve_ser_name so_container spec.fs_attr
                        spec.fs_name
                    in
                    let+ ws = Scalar.to_wire_string w fv in
                    [ (k, ws) ]
                | F_opt_scalar { witness; _ } -> (
                    match fv with
                    | None -> Ok []
                    | Some inner ->
                        let* k =
                          Field_attr.resolve_ser_name so_container spec.fs_attr
                            spec.fs_name
                        in
                        let+ ws = Scalar.to_wire_string witness inner in
                        [ (k, ws) ])
                | F_default_scalar { witness; default; omit_default } ->
                    if omit_default && Scalar.equal witness fv default then Ok []
                    else
                      let* k =
                        Field_attr.resolve_ser_name so_container spec.fs_attr
                          spec.fs_name
                      in
                      let+ ws = Scalar.to_wire_string witness fv in
                      [ (k, ws) ]
                | F_nested { sub; _ } ->
                    let* k =
                      Field_attr.resolve_ser_name so_container spec.fs_attr
                        spec.fs_name
                    in
                    let+ js = to_json_string sub fv in
                    [ (k, js) ]
                | F_opt_nested { sub; _ } -> (
                    match fv with
                    | None -> Ok []
                    | Some inner ->
                        let* k =
                          Field_attr.resolve_ser_name so_container spec.fs_attr
                            spec.fs_name
                        in
                        let+ js = to_json_string sub inner in
                        [ (k, js) ])
                | F_array { elem; _ } ->
                    let* k =
                      Field_attr.resolve_ser_name so_container spec.fs_attr
                        spec.fs_name
                    in
                    let+ vs =
                      Result_syntax.map_list (elem_to_form_val elem)
                        (Array.to_list fv)
                    in
                    List.map (fun s_item -> (k, s_item)) vs
                | F_list { elem; _ } ->
                    let* k =
                      Field_attr.resolve_ser_name so_container spec.fs_attr
                        spec.fs_name
                    in
                    let+ vs =
                      Result_syntax.map_list (elem_to_form_val elem) fv
                    in
                    List.map (fun s_item -> (k, s_item)) vs
                | F_map _ ->
                    let* k =
                      Field_attr.resolve_ser_name so_container spec.fs_attr
                        spec.fs_name
                    in
                    let* jv = to_json_value s v in
                    let* m_jv = Json_value.find k jv in
                    let+ js = Json_value.to_string m_jv in
                    [ (k, js) ]
                | F_raw_json _ ->
                    let* k =
                      Field_attr.resolve_ser_name so_container spec.fs_attr
                        spec.fs_name
                    in
                    let+ js = Json_value.to_string fv in
                    [ (k, js) ]
              in
              loop rest (List.rev_append pairs acc_rev)
      in
      loop fields []

(** Serializes an object record [v] to `application/x-www-form-urlencoded` wire text.
    @param s Object record schema.
    @param v Record value to encode.
    @return [Ok form_str] or [Error e]. *)
let to_form_urlencoded s v =
  let+ pairs = collect_form_pairs s v in
  String.concat "&"
    (List.map (fun (k, vl) -> url_encode k ^ "=" ^ url_encode vl) pairs)

(** Parses `application/x-www-form-urlencoded` text into decoded `(key, value)` pairs.
    @param form_str Input query/form string.
    @return [Ok pairs] or [Error Parse]. *)
let parse_form_pairs form_str =
  let stripped =
    if String.starts_with ~prefix:"?" form_str then
      String.sub form_str 1 (String.length form_str - 1)
    else form_str
  in
  if String.equal stripped "" then Ok []
  else
    let segments = String.split_on_char '&' stripped in
    let non_empty = List.filter (fun seg -> not (String.equal seg "")) segments in
    Result_syntax.map_list
      (fun seg ->
        match String.index_opt seg '=' with
        | None ->
            fail Error.Parse
              (Printf.sprintf "Missing '=' in form parameter '%s'" seg)
        | Some eq_idx ->
            let raw_k = String.sub seg 0 eq_idx in
            let raw_v =
              String.sub seg (eq_idx + 1) (String.length seg - eq_idx - 1)
            in
            let* k = url_decode raw_k in
            let+ v = url_decode raw_v in
            (k, v))
      non_empty

(** Decodes an object record from pre-parsed form `(key, value)` pairs.
    @param used_keys Consumed key tracker.
    @param check_unknown Enforce `deny_unknown_fields` when [true].
    @param s Object schema.
    @param pairs Decoded form `(key, value)` pairs.
    @return [Ok record] or [Error e]. *)
let rec decode_form_object : type r.
    used_keys:string list ref ->
    check_unknown:bool ->
    r schema ->
    (string * string) list ->
    (r, Error.t) result =
 fun ~used_keys ~check_unknown s pairs ->
  match unroll s with
  | C_union _ ->
      fail Error.Invalid_argument
        "Form-urlencoded deserialization requires an object record schema"
  | C_object { so_name; so_container; so_fields; _ } ->
      let find_all accepted =
        List.filter_map
          (fun (pk, pv) ->
            if List.exists (String.equal pk) accepted then (
              if not (List.exists (String.equal pk) !used_keys) then
                used_keys := pk :: !used_keys
              else ();
              Some (pk, pv))
            else None)
          pairs
      in
      let find_last accepted =
        let matches = find_all accepted in
        let rec last xs =
          match xs with [] -> None | [ x ] -> Some x | _ :: tl -> last tl
        in
        last matches
      in
      let decode_one : type a. (r, a) field_spec -> (a, Error.t) result =
       fun spec ->
        match spec.fs_kind with
        | F_flatten sub ->
            decode_form_object ~used_keys ~check_unknown:false sub pairs
        | F_scalar w ->
            if Field_attr.should_skip_de spec.fs_attr then
              fail Error.Missing_field
                (Printf.sprintf "Skipped form field '%s' has no default"
                   spec.fs_name)
            else
              let* accepted =
                Field_attr.accepted_de_names so_container spec.fs_attr
                  spec.fs_name
              in
              let primary = primary_de_name spec.fs_name accepted in
              (match find_last accepted with
              | None ->
                  Error
                    (Error.make ~path:[ primary ] ~column_or_field:primary
                       Error.Missing_field
                       (Printf.sprintf "Missing required form field '%s'"
                          primary))
              | Some (k, raw_v) ->
                  let* v =
                    Result.map_error (Error.with_field k)
                      (Scalar.of_wire_string w raw_v)
                  in
                  let+ () = validate_field_value spec v in
                  v)
        | F_opt_scalar { witness; _ } ->
            if Field_attr.should_skip_de spec.fs_attr then Ok None
            else
              let* accepted =
                Field_attr.accepted_de_names so_container spec.fs_attr
                  spec.fs_name
              in
              (match find_last accepted with
              | None -> Ok None
              | Some (k, raw_v) ->
                  let* v =
                    Result.map_error (Error.with_field k)
                      (Scalar.of_wire_string witness raw_v)
                  in
                  let+ () = validate_field_value spec (Some v) in
                  Some v)
        | F_default_scalar { witness; default; _ } ->
            if Field_attr.should_skip_de spec.fs_attr then
              let+ () = validate_field_value spec default in
              default
            else
              let* accepted =
                Field_attr.accepted_de_names so_container spec.fs_attr
                  spec.fs_name
              in
              (match find_last accepted with
              | None ->
                  let+ () = validate_field_value spec default in
                  default
              | Some (k, raw_v) ->
                  let* v =
                    Result.map_error (Error.with_field k)
                      (Scalar.of_wire_string witness raw_v)
                  in
                  let+ () = validate_field_value spec v in
                  v)
        | F_nested { sub; default } -> (
            if Field_attr.should_skip_de spec.fs_attr then
              match default with
              | Some d ->
                  let+ () = validate_field_value spec d in
                  d
              | None ->
                  fail Error.Missing_field "Skipped nested form field has no default"
            else
              let* accepted =
                Field_attr.accepted_de_names so_container spec.fs_attr
                  spec.fs_name
              in
              let primary = primary_de_name spec.fs_name accepted in
              match find_last accepted with
              | None -> (
                  match default with
                  | Some d ->
                      let+ () = validate_field_value spec d in
                      d
                  | None ->
                      Error
                        (Error.make ~path:[ primary ] ~column_or_field:primary
                           Error.Missing_field
                           (Printf.sprintf "Missing required form field '%s'"
                              primary)))
              | Some (k, raw_v) ->
                  Result.map_error (Error.with_field k)
                    (of_json_string sub raw_v))
        | F_opt_nested { sub; _ } ->
            if Field_attr.should_skip_de spec.fs_attr then Ok None
            else
              let* accepted =
                Field_attr.accepted_de_names so_container spec.fs_attr
                  spec.fs_name
              in
              (match find_last accepted with
              | None -> Ok None
              | Some (k, raw_v) ->
                  let+ v =
                    Result.map_error (Error.with_field k)
                      (of_json_string sub raw_v)
                  in
                  Some v)
        | F_array { elem; default } ->
            if Field_attr.should_skip_de spec.fs_attr then
              let d = Option.value ~default:[||] default in
              let+ () = validate_field_value spec d in
              d
            else
              let* accepted =
                Field_attr.accepted_de_names so_container spec.fs_attr
                  spec.fs_name
              in
              let matches = find_all accepted in
              let* xs =
                match (matches, default) with
                | [], Some d -> Ok (Array.to_list d)
                | _, _ ->
                    Result_syntax.map_list
                      (fun (k, rv) ->
                        Result.map_error (Error.with_field k)
                          (elem_of_form_val elem rv))
                      matches
              in
              let arr = Array.of_list xs in
              let+ () = validate_field_value spec arr in
              arr
        | F_list { elem; default } ->
            if Field_attr.should_skip_de spec.fs_attr then
              let d = Option.value ~default:[] default in
              let+ () = validate_field_value spec d in
              d
            else
              let* accepted =
                Field_attr.accepted_de_names so_container spec.fs_attr
                  spec.fs_name
              in
              let matches = find_all accepted in
              let* xs =
                match (matches, default) with
                | [], Some d -> Ok d
                | _, _ ->
                    Result_syntax.map_list
                      (fun (k, rv) ->
                        Result.map_error (Error.with_field k)
                          (elem_of_form_val elem rv))
                      matches
              in
              let+ () = validate_field_value spec xs in
              xs
        | F_map { elem; default } -> (
            if Field_attr.should_skip_de spec.fs_attr then
              let d = Option.value ~default:[] default in
              let+ () = validate_field_value spec d in
              d
            else
              let* accepted =
                Field_attr.accepted_de_names so_container spec.fs_attr
                  spec.fs_name
              in
              let primary = primary_de_name spec.fs_name accepted in
              match find_last accepted with
              | None -> (
                  match default with
                  | Some d ->
                      let+ () = validate_field_value spec d in
                      d
                  | None ->
                      Error
                        (Error.make ~path:[ primary ] ~column_or_field:primary
                           Error.Missing_field
                           (Printf.sprintf "Missing required map field '%s'"
                              primary)))
              | Some (k, raw_v) ->
                  let* jv =
                    Result.map_error (Error.with_field k)
                      (Json_value.of_string raw_v)
                  in
                  let* kv =
                    Result.map_error (Error.with_field k)
                      (Json_value.as_assoc jv)
                  in
                  let* decoded =
                    Result_syntax.map_list
                      (fun (mk, mjv) ->
                        let* mdom = Dom.of_json_value mjv in
                        let res = elem_of_dom elem mdom in
                        let _ = Dom.close mdom in
                        let+ mv = res in
                        (mk, mv))
                      kv
                  in
                  let+ () = validate_field_value spec decoded in
                  decoded)
        | F_raw_json { default } -> (
            if Field_attr.should_skip_de spec.fs_attr then
              Ok (Option.value ~default:Json_value.Null default)
            else
              let* accepted =
                Field_attr.accepted_de_names so_container spec.fs_attr
                  spec.fs_name
              in
              let primary = primary_de_name spec.fs_name accepted in
              match find_last accepted with
              | None -> (
                  match default with
                  | Some d -> Ok d
                  | None ->
                      Error
                        (Error.make ~path:[ primary ] ~column_or_field:primary
                           Error.Missing_field
                           (Printf.sprintf "Missing required JSON field '%s'"
                              primary)))
              | Some (k, raw_v) ->
                  Result.map_error (Error.with_field k)
                    (Json_value.of_string raw_v))
      in
      let rec eval_ast : type f. (r, f) fields_ast -> (f, Error.t) result =
       fun node ->
        match node with
        | Pure ctor -> Ok ctor
        | Ap (prev, spec) ->
            let* fn = eval_ast prev in
            let+ v = decode_one spec in
            fn v
      in
      let* res = eval_ast so_fields in
      if check_unknown && so_container.Field_attr.deny_unknown_fields then
        let bad =
          List.find_opt
            (fun (pk, _) -> not (List.exists (String.equal pk) !used_keys))
            pairs
        in
        match bad with
        | None -> Ok res
        | Some (uk, _) ->
            Error
              (Error.make ~path:[ uk ] ~column_or_field:uk Error.Unknown_field
                 (Printf.sprintf "Unknown form parameter '%s' in '%s'" uk
                    so_name))
      else Ok res

(** Deserializes and validates an object record from `application/x-www-form-urlencoded` wire text.
    @param s Object record schema.
    @param form_str URL-encoded query/form string (optional leading ['?']).
    @return [Ok record] or [Error e]. *)
let of_form_urlencoded s form_str =
  let* pairs = parse_form_pairs form_str in
  let used_keys = ref [] in
  decode_form_object ~used_keys ~check_unknown:true s pairs

(** Attaches Draft 2020-12 constraint keywords from [attr] onto a property schema association list.
    @param is_array Whether [min_len]/[max_len] map to [minItems]/[maxItems] instead of [minLength]/[maxLength].
    @param attr Field attributes.
    @param base_props Base property schema keyword list.
    @return Enriched {!Json_value.t} schema node. *)
let enrich_schema_attr ~is_array attr base_props =
  let jstr = Json_value.string in
  let jbool = Json_value.bool in
  let jint = Json_value.int in
  let extras = ref [] in
  (match attr.Field_attr.doc with
  | Some d -> extras := ("description", jstr d) :: !extras
  | None -> ());
  if attr.Field_attr.read_only then
    extras := ("readOnly", jbool true) :: !extras
  else ();
  if attr.Field_attr.write_only then
    extras := ("writeOnly", jbool true) :: !extras
  else ();
  (match
     Option.bind attr.Field_attr.min (fun m ->
         Result.to_option (Json_value.float m))
   with
  | Some fn ->
      let kw =
        if attr.Field_attr.exclusive_min then "exclusiveMinimum" else "minimum"
      in
      extras := (kw, fn) :: !extras
  | None -> ());
  (match
     Option.bind attr.Field_attr.max (fun m ->
         Result.to_option (Json_value.float m))
   with
  | Some fn ->
      let kw =
        if attr.Field_attr.exclusive_max then "exclusiveMaximum" else "maximum"
      in
      extras := (kw, fn) :: !extras
  | None -> ());
  (match attr.Field_attr.min_len with
  | Some n ->
      let kw = if is_array then "minItems" else "minLength" in
      extras := (kw, jint n) :: !extras
  | None -> ());
  (match attr.Field_attr.max_len with
  | Some n ->
      let kw = if is_array then "maxItems" else "maxLength" in
      extras := (kw, jint n) :: !extras
  | None -> ());
  if is_array && attr.Field_attr.unique_items then
    extras := ("uniqueItems", jbool true) :: !extras
  else ();
  Json_value.Object (base_props @ List.rev !extras)

(** Wraps a non-null JSON Schema node to permit JSON [null] ([anyOf: [schema, {"type": "null"}]]).
    @param jv Inner schema AST.
    @return Nullable JSON Schema keyword list. *)
let make_nullable_schema_props jv =
  [
    ( "anyOf",
      Json_value.array
        [ jv; Json_value.object_ [ ("type", Json_value.string "null") ] ] );
  ]

(** Extracts object association pairs from a schema {!Json_value.t}.
    @param jv Schema JSON object node.
    @return Association list of schema keywords. *)
let schema_jv_props jv = Result.value ~default:[] (Json_value.as_assoc jv)

(** Emits a canonical Draft 2020-12 / OpenAPI 3.2 JSON Schema AST for [root_schema] (with `$defs` for recursive schemas).
    @param root_schema Record or union schema.
    @return Draft 2020-12 JSON Schema {!Json_value.t}. *)
let to_json_schema root_schema =
  let jstr = Json_value.string in
  let jbool = Json_value.bool in
  let jarr = Json_value.array in
  let jobj = Json_value.object_ in
  let defs : (string * Json_value.t) list ref = ref [] in
  let active_ids : (int * string) list ref = ref [] in
  let rec emit_elem : type a. a elem_codec -> Json_value.t =
   fun ec ->
    match ec with
    | Elem_scalar w -> Scalar.to_json_schema w
    | Elem_schema sub -> jobj (emit_node_props false sub)
    | Elem_raw_json -> jobj []
  and collect_obj_props : type r.
      r schema -> (string * Json_value.t) list * string list =
   fun sc ->
    match unroll sc with
    | C_union _ -> ([], [])
    | C_object { so_container; so_fields; _ } ->
        let fields = collect_fields so_fields in
        let props = ref [] in
        let reqs = ref [] in
        let emit_named spec prop_props is_req is_arr =
          let wire =
            Result.value ~default:spec.fs_name
              (Field_attr.resolve_ser_name so_container spec.fs_attr
                 spec.fs_name)
          in
          let enriched =
            enrich_schema_attr ~is_array:is_arr spec.fs_attr prop_props
          in
          props := (wire, enriched) :: !props;
          if is_req && not spec.fs_attr.Field_attr.skip_deserializing then
            reqs := wire :: !reqs
          else ()
        in
        List.iter
          (fun (Pack_field spec) ->
            if
              spec.fs_attr.Field_attr.skip
              || spec.fs_attr.Field_attr.skip_serializing
            then ()
            else
              match spec.fs_kind with
              | F_flatten sub ->
                  let sub_p, sub_r = collect_obj_props sub in
                  props := List.rev_append sub_p !props;
                  reqs := List.rev_append sub_r !reqs
              | F_scalar w ->
                  emit_named spec
                    (schema_jv_props (Scalar.to_json_schema w))
                    true false
              | F_opt_scalar { witness; _ } ->
                  emit_named spec
                    (make_nullable_schema_props (Scalar.to_json_schema witness))
                    false false
              | F_default_scalar { witness; _ } ->
                  emit_named spec
                    (schema_jv_props (Scalar.to_json_schema witness))
                    false false
              | F_nested { sub; default } ->
                  emit_named spec (emit_node_props false sub)
                    (Option.is_none default) false
              | F_opt_nested { sub; _ } ->
                  emit_named spec
                    (make_nullable_schema_props
                       (jobj (emit_node_props false sub)))
                    false false
              | F_array { elem; default } ->
                  emit_named spec
                    [ ("type", jstr "array"); ("items", emit_elem elem) ]
                    (Option.is_none default) true
              | F_list { elem; default } ->
                  emit_named spec
                    [ ("type", jstr "array"); ("items", emit_elem elem) ]
                    (Option.is_none default) true
              | F_map { elem; default } ->
                  emit_named spec
                    [
                      ("type", jstr "object");
                      ("additionalProperties", emit_elem elem);
                    ]
                    (Option.is_none default) false
              | F_raw_json { default } ->
                  emit_named spec [] (Option.is_none default) false)
          fields;
        (List.rev !props, List.rev !reqs)
  and emit_node_props : type r.
      bool -> r schema -> (string * Json_value.t) list =
   fun is_root sc ->
    match sc with
    | S_fix { sf_id; sf_force } -> (
        match List.assoc_opt sf_id !active_ids with
        | Some def_name -> [ ("$ref", jstr ("#/$defs/" ^ def_name)) ]
        | None ->
            let inner = sf_force () in
            let dname = schema_name inner in
            active_ids := (sf_id, dname) :: !active_ids;
            let body_props = emit_node_props false inner in
            if is_root then body_props
            else (
              if Option.is_none (List.assoc_opt dname !defs) then
                defs := (dname, jobj body_props) :: !defs
              else ();
              [ ("$ref", jstr ("#/$defs/" ^ dname)) ]))
    | S_object { so_name; so_doc; so_container; _ } ->
        let props, reqs = collect_obj_props sc in
        let kv = ref [ ("title", jstr so_name); ("type", jstr "object") ] in
        (match so_doc with
        | Some d -> kv := !kv @ [ ("description", jstr d) ]
        | None -> ());
        kv := !kv @ [ ("properties", jobj props) ];
        if not (Int.equal (List.length reqs) 0) then
          kv := !kv @ [ ("required", jarr (List.map jstr reqs)) ]
        else ();
        if so_container.Field_attr.deny_unknown_fields then
          kv := !kv @ [ ("additionalProperties", jbool false) ]
        else ();
        !kv
    | S_union { su_name; su_doc; su_tagging; su_rename_all; su_cases; _ } ->
        let branches =
          List.map
            (fun c ->
              let resolve nm ov al =
                Result.value ~default:nm
                  (Result.map fst (resolve_case_wires su_rename_all nm ov al))
              in
              match (su_tagging, c) with
              | Tag_external, Case_unit u ->
                  let w = resolve u.cu_name u.cu_wire_override u.cu_aliases in
                  jobj [ ("type", jstr "string"); ("const", jstr w) ]
              | Tag_external, Case_scalar sc_c ->
                  let w =
                    resolve sc_c.cs_name sc_c.cs_wire_override sc_c.cs_aliases
                  in
                  jobj
                    [
                      ("type", jstr "object");
                      ( "properties",
                        jobj [ (w, Scalar.to_json_schema sc_c.cs_witness) ] );
                      ("required", jarr [ jstr w ]);
                      ("additionalProperties", jbool false);
                    ]
              | Tag_external, Case_record rc_c ->
                  let w =
                    resolve rc_c.cr_name rc_c.cr_wire_override rc_c.cr_aliases
                  in
                  jobj
                    [
                      ("type", jstr "object");
                      ( "properties",
                        jobj [ (w, jobj (emit_node_props false rc_c.cr_sub)) ]
                      );
                      ("required", jarr [ jstr w ]);
                      ("additionalProperties", jbool false);
                    ]
              | Tag_internal { tag }, Case_unit u ->
                  let w = resolve u.cu_name u.cu_wire_override u.cu_aliases in
                  jobj
                    [
                      ("type", jstr "object");
                      ("properties", jobj [ (tag, jobj [ ("const", jstr w) ]) ]);
                      ("required", jarr [ jstr tag ]);
                    ]
              | Tag_internal { tag }, Case_record rc_c ->
                  let w =
                    resolve rc_c.cr_name rc_c.cr_wire_override rc_c.cr_aliases
                  in
                  let sub_p, sub_r = collect_obj_props rc_c.cr_sub in
                  jobj
                    [
                      ("type", jstr "object");
                      ( "properties",
                        jobj ((tag, jobj [ ("const", jstr w) ]) :: sub_p) );
                      ("required", jarr (List.map jstr (tag :: sub_r)));
                    ]
              | Tag_internal _, Case_scalar sc_c ->
                  Scalar.to_json_schema sc_c.cs_witness
              | Tag_adjacent { tag; _ }, Case_unit u ->
                  let w = resolve u.cu_name u.cu_wire_override u.cu_aliases in
                  jobj
                    [
                      ("type", jstr "object");
                      ("properties", jobj [ (tag, jobj [ ("const", jstr w) ]) ]);
                      ("required", jarr [ jstr tag ]);
                    ]
              | Tag_adjacent { tag; content }, Case_scalar sc_c ->
                  let w =
                    resolve sc_c.cs_name sc_c.cs_wire_override sc_c.cs_aliases
                  in
                  jobj
                    [
                      ("type", jstr "object");
                      ( "properties",
                        jobj
                          [
                            (tag, jobj [ ("const", jstr w) ]);
                            (content, Scalar.to_json_schema sc_c.cs_witness);
                          ] );
                      ("required", jarr [ jstr tag; jstr content ]);
                    ]
              | Tag_adjacent { tag; content }, Case_record rc_c ->
                  let w =
                    resolve rc_c.cr_name rc_c.cr_wire_override rc_c.cr_aliases
                  in
                  jobj
                    [
                      ("type", jstr "object");
                      ( "properties",
                        jobj
                          [
                            (tag, jobj [ ("const", jstr w) ]);
                            (content, jobj (emit_node_props false rc_c.cr_sub));
                          ] );
                      ("required", jarr [ jstr tag; jstr content ]);
                    ]
              | Tag_untagged, Case_unit u ->
                  let w = resolve u.cu_name u.cu_wire_override u.cu_aliases in
                  jobj [ ("type", jstr "string"); ("const", jstr w) ]
              | Tag_untagged, Case_scalar sc_c ->
                  Scalar.to_json_schema sc_c.cs_witness
              | Tag_untagged, Case_record rc_c ->
                  jobj (emit_node_props false rc_c.cr_sub))
            su_cases
        in
        let kv = ref [ ("title", jstr su_name) ] in
        (match su_doc with
        | Some d -> kv := !kv @ [ ("description", jstr d) ]
        | None -> ());
        kv := !kv @ [ ("oneOf", jarr branches) ];
        !kv
  in
  let body_props = emit_node_props true root_schema in
  let schema_uri = "https://json-schema.org/draft/2020-12/schema" in
  let defs_kv =
    if Int.equal (List.length !defs) 0 then []
    else [ ("$defs", jobj (List.rev !defs)) ]
  in
  Json_value.Object (("$schema", jstr schema_uri) :: (body_props @ defs_kv))

(** Input specification for {!Make}. *)
module type SCHEMA = sig
  (** Target OCaml record or variant type. *)
  type t

  (** Sealed schema describing {!t}. *)
  val schema : t schema
end

(** Output signature produced by {!Make}. *)
module type S = sig
  (** Target OCaml record or variant type. *)
  type t

  (** Underlying schema value. *)
  val schema : t schema

  (** Tests equality of two {!t} values.
      @param a First value.
      @param b Second value.
      @return [true] when equal. *)
  val equal : t -> t -> bool

  (** Validates field constraints on [v].
      @param v Value to validate.
      @return [Ok ()] or [Error Constraint_violation]. *)
  val validate : t -> (unit, Error.t) result

  (** Encodes [v] into an owned mutable C {!Dom.t}.
      @param v Value to encode.
      @return [Ok dom_node] or [Error e]. *)
  val to_dom : t -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

  (** Decodes {!t} from a live C {!Dom.t}.
      @param dom Source DOM node.
      @return [Ok v] or [Error e]. *)
  val of_dom : ('own, 'perm) Dom.t -> (t, Error.t) result

  (** Encodes [v] into {!Json_value.t}.
      @param v Value to encode.
      @return [Ok jv] or [Error e]. *)
  val to_json_value : t -> (Json_value.t, Error.t) result

  (** Decodes {!t} from {!Json_value.t}.
      @param jv Source JSON value.
      @return [Ok v] or [Error e]. *)
  val of_json_value : Json_value.t -> (t, Error.t) result

  (** Serializes [v] to a UTF-8 JSON string.
      @param pretty Pretty-print when [true].
      @param canonical RFC 8785 JCS canonical when [true].
      @param v Value to serialize.
      @return [Ok json_str] or [Error e]. *)
  val to_json_string :
    ?pretty:bool -> ?canonical:bool -> t -> (string, Error.t) result

  (** Parses a UTF-8 JSON string into {!t}.
      @param options Optional parser profile.
      @param s Input JSON text.
      @return [Ok v] or [Error e]. *)
  val of_json_string : ?options:Parse_options.t -> string -> (t, Error.t) result

  (** Computes an RFC 7396 Merge Patch transforming [src] into [dst].
      @param src Baseline value.
      @param dst Target value.
      @return [Ok patch_json] or [Error e]. *)
  val diff_merge_patch : src:t -> dst:t -> (string, Error.t) result

  (** Applies an RFC 7396 Merge Patch JSON string onto [v].
      @param v Baseline value.
      @param patch_json Merge patch JSON string.
      @return [Ok updated] or [Error e]. *)
  val apply_merge_patch : t -> string -> (t, Error.t) result

  (** Applies RFC 6902 JSON Patch operations onto [v].
      @param v Baseline value.
      @param ops RFC 6902 operations.
      @return [Ok updated] or [Error e]. *)
  val apply_json_patch : t -> Patch.op list -> (t, Error.t) result

  (** Encodes [v] as `application/x-www-form-urlencoded`.
      @param v Value to encode.
      @return [Ok form_str] or [Error e]. *)
  val to_form_urlencoded : t -> (string, Error.t) result

  (** Decodes {!t} from `application/x-www-form-urlencoded`.
      @param form_str Input query/form string.
      @return [Ok v] or [Error e]. *)
  val of_form_urlencoded : string -> (t, Error.t) result

  (** Returns the Draft 2020-12 JSON Schema for {!t}.
      @param () Unit argument.
      @return JSON Schema AST. *)
  val json_schema : unit -> Json_value.t
end

(** Generates a complete typed serde module from a {!SCHEMA} specification.
    @param Spec Record or union schema module.
    @return Complete serde operations module {!S}. *)
module Make (Spec : SCHEMA) : S with type t = Spec.t = struct
  (** Target OCaml record or variant type. *)
  type t = Spec.t

  (** Underlying schema value. *)
  let schema = Spec.schema

  (** Tests equality of two {!t} values.
      @param a First value.
      @param b Second value.
      @return [true] when equal. *)
  let equal a b = equal schema a b

  (** Validates field constraints on [v].
      @param v Value to validate.
      @return [Ok ()] or [Error Constraint_violation]. *)
  let validate v = validate schema v

  (** Encodes [v] into an owned mutable C {!Dom.t}.
      @param v Value to encode.
      @return [Ok dom_node] or [Error e]. *)
  let to_dom v = to_dom schema v

  (** Decodes {!t} from a live C {!Dom.t}.
      @param dom Source DOM node.
      @return [Ok v] or [Error e]. *)
  let of_dom dom = of_dom schema dom

  (** Encodes [v] into {!Json_value.t}.
      @param v Value to encode.
      @return [Ok jv] or [Error e]. *)
  let to_json_value v = to_json_value schema v

  (** Decodes {!t} from {!Json_value.t}.
      @param jv Source JSON value.
      @return [Ok v] or [Error e]. *)
  let of_json_value jv = of_json_value schema jv

  (** Serializes [v] to a UTF-8 JSON string.
      @param pretty Pretty-print when [true].
      @param canonical RFC 8785 JCS canonical when [true].
      @param v Value to serialize.
      @return [Ok json_str] or [Error e]. *)
  let to_json_string ?pretty ?canonical v =
    to_json_string ?pretty ?canonical schema v

  (** Parses a UTF-8 JSON string into {!t}.
      @param options Optional parser profile.
      @param s Input JSON text.
      @return [Ok v] or [Error e]. *)
  let of_json_string ?options s = of_json_string ?options schema s

  (** Computes an RFC 7396 Merge Patch transforming [src] into [dst].
      @param src Baseline value.
      @param dst Target value.
      @return [Ok patch_json] or [Error e]. *)
  let diff_merge_patch ~src ~dst = diff_merge_patch schema ~src ~dst

  (** Applies an RFC 7396 Merge Patch JSON string onto [v].
      @param v Baseline value.
      @param patch_json Merge patch JSON string.
      @return [Ok updated] or [Error e]. *)
  let apply_merge_patch v patch_json = apply_merge_patch schema v patch_json

  (** Applies RFC 6902 JSON Patch operations onto [v].
      @param v Baseline value.
      @param ops RFC 6902 operations.
      @return [Ok updated] or [Error e]. *)
  let apply_json_patch v ops = apply_json_patch schema v ops

  (** Encodes [v] as `application/x-www-form-urlencoded`.
      @param v Value to encode.
      @return [Ok form_str] or [Error e]. *)
  let to_form_urlencoded v = to_form_urlencoded schema v

  (** Decodes {!t} from `application/x-www-form-urlencoded`.
      @param form_str Input query/form string.
      @return [Ok v] or [Error e]. *)
  let of_form_urlencoded form_str = of_form_urlencoded schema form_str

  (** Returns the Draft 2020-12 JSON Schema for {!t}.
      @param () Unit argument.
      @return JSON Schema AST. *)
  let json_schema () = to_json_schema schema
end

(** Internal structural reflection hooks shared with `Class_serde`, `C_struct`, and `Sql`. *)
module Internal = struct
  (** Logical SQL/DDL classification of a flattened or leaf record column. *)
  type sql_col_kind =
    | Col_bool  (** Boolean column. *)
    | Col_int32  (** 32-bit integer column. *)
    | Col_int64  (** 64-bit / platform integer column. *)
    | Col_uint64  (** Unsigned 64-bit integer column. *)
    | Col_int128  (** 128-bit integer column. *)
    | Col_float  (** Double-precision floating-point column. *)
    | Col_decimal  (** Fixed-point `DECIMAL(38, s)` column. *)
    | Col_text of {
        max_len : int option;  (** Optional `VARCHAR(n)` bound. *)
        enum_wires : string list option;  (** Optional `ENUM` / `CHECK` wire values. *)
      }  (** UTF-8 text or enum column. *)
    | Col_blob  (** Binary `BLOB` / `BYTEA` column. *)
    | Col_scalar_array of sql_col_kind  (** Homogeneous scalar array column. *)
    | Col_json  (** JSON / JSONB column (nested objects, maps, raw JSON). *)

  (** Reflected SQL/C column metadata extracted from a record schema. *)
  type col_desc = {
    col_ocaml_name : string;  (** Source OCaml field identifier. *)
    col_wire_name : string;  (** Canonical wire / SQL column name. *)
    col_aliases : string list;  (** Accepted column/wire aliases (including `de_name`). *)
    col_nullable : bool;  (** Whether SQL `NULL` is permitted. *)
    col_has_default : bool;  (** Whether field carries a default value. *)
    col_kind : sql_col_kind;  (** Logical SQL column type classification. *)
    col_doc : string option;  (** Optional documentation comment. *)
  }

  (** Classifies a {!Scalar.t} witness into its corresponding {!sql_col_kind}.
      @param max_len Optional `VARCHAR(max_len)` constraint.
      @param witness Scalar witness.
      @return SQL column kind. *)
  let rec scalar_to_col_kind : type a. max_len:int option -> a Scalar.t -> sql_col_kind
      =
   fun ~max_len witness ->
    match witness with
    | Scalar.Bool -> Col_bool
    | Scalar.Int32 -> Col_int32
    | Scalar.Int | Scalar.Int64 -> Col_int64
    | Scalar.Uint64 -> Col_uint64
    | Scalar.Int128 | Scalar.Uint128 -> Col_int128
    | Scalar.Float -> Col_float
    | Scalar.Decimal -> Col_decimal
    | Scalar.String -> Col_text { max_len; enum_wires = None }
    | Scalar.Bytes_base64 | Scalar.Bytes_hex -> Col_blob
    | Scalar.Enum ec ->
        Col_text { max_len; enum_wires = Some (Enum.wire_names ec) }
    | Scalar.Custom { base; _ } -> scalar_to_col_kind ~max_len base

  (** Extracts ordered SQL/C column descriptors from an object record schema (expanding flattened sub-records with `prefix__col` or inline).
      @param join_prefix Optional prefix prepended to nested record columns (`""` for top-level).
      @param s Object record schema.
      @return [Ok columns] or [Error Invalid_argument] if [s] is not an object schema. *)
  let rec extract_columns : type r.
      ?join_prefix:string -> r schema -> (col_desc list, Error.t) result =
   fun ?(join_prefix = "") s ->
    match unroll s with
    | C_union _ ->
        fail Error.Invalid_argument
          "SQL column extraction requires an object record schema"
    | C_object { so_container; so_fields; _ } ->
        let fields = collect_fields so_fields in
        let apply_prefix w =
          if String.equal join_prefix "" then w else join_prefix ^ w
        in
        let make_col spec kind nullable has_def =
          let* ser =
            Field_attr.resolve_ser_name so_container spec.fs_attr spec.fs_name
          in
          let+ accepted =
            Field_attr.accepted_de_names so_container spec.fs_attr spec.fs_name
          in
          [
            {
              col_ocaml_name = spec.fs_name;
              col_wire_name = apply_prefix ser;
              col_aliases = List.map apply_prefix accepted;
              col_nullable = nullable;
              col_has_default = has_def;
              col_kind = kind;
              col_doc = spec.fs_attr.Field_attr.doc;
            };
          ]
        in
        let elem_col_kind : type a. a elem_codec -> sql_col_kind =
         fun ec ->
          match ec with
          | Elem_scalar w ->
              Col_scalar_array (scalar_to_col_kind ~max_len:None w)
          | Elem_schema _ | Elem_raw_json -> Col_json
        in
        let rec loop fs acc_rev =
          match fs with
          | [] -> Ok (List.rev acc_rev)
          | Pack_field spec :: rest ->
              if spec.fs_attr.Field_attr.skip then loop rest acc_rev
              else
                let max_len = spec.fs_attr.Field_attr.max_len in
                let* cols =
                  match spec.fs_kind with
                  | F_flatten sub -> extract_columns ~join_prefix sub
                  | F_scalar w ->
                      make_col spec (scalar_to_col_kind ~max_len w) false false
                  | F_opt_scalar { witness; _ } ->
                      make_col spec
                        (scalar_to_col_kind ~max_len witness)
                        true false
                  | F_default_scalar { witness; _ } ->
                      make_col spec
                        (scalar_to_col_kind ~max_len witness)
                        false true
                  | F_array { elem; default } ->
                      make_col spec (elem_col_kind elem) false
                        (Option.is_some default)
                  | F_list { elem; default } ->
                      make_col spec (elem_col_kind elem) false
                        (Option.is_some default)
                  | F_opt_nested _ -> make_col spec Col_json true false
                  | F_nested { default; _ } ->
                      make_col spec Col_json false (Option.is_some default)
                  | F_map { default; _ } ->
                      make_col spec Col_json false (Option.is_some default)
                  | F_raw_json { default } ->
                      make_col spec Col_json true (Option.is_some default)
                in
                loop rest (List.rev_append cols acc_rev)
        in
        loop fields []
end
