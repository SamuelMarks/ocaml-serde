(** Unified OCaml 5.5 OOP class types and classes wrapping JSON DOM, streaming, schema validation, Enum, Record, and SQL Shape serde. *)

open Result_syntax

(** OOP operations on an owned mutable JSON DOM document. *)
class type json_document_ops = object
  (** Accesses the underlying mutable C {!Dom.t} handle.
      @return Live DOM handle. *)
  method root : (Dom.owned, Dom.rw) Dom.t

  (** Queries the runtime {!Dom.kind} of the root node.
      @return [Ok kind] or [Error e]. *)
  method kind : (Dom.kind, Error.t) result

  (** Serializes the document to a UTF-8 JSON string.
      @param pretty Pretty-print when [true].
      @param canonical Emit RFC 8785 JCS canonical JSON when [true].
      @param () Trailing unit argument.
      @return [Ok json_str] or [Error e]. *)
  method to_string :
    ?pretty:bool -> ?canonical:bool -> unit -> (string, Error.t) result

  (** Materializes the document into a pure {!Json_value.t} AST.
      @return [Ok jv] or [Error e]. *)
  method to_json_value : (Json_value.t, Error.t) result

  (** Resolves an RFC 6901 JSON Pointer expression against the document.
      @param ptr_str RFC 6901 pointer string (e.g. ["/a/0"]).
      @return [Ok borrowed_child] or [Error Not_found] / [Error e]. *)
  method get_pointer :
    string -> ((Dom.borrowed, Dom.rw) Dom.t, Error.t) result

  (** Evaluates an RFC 9535 JSONPath query against the document.
      @param expr RFC 9535 JSONPath selector string.
      @return [Ok matches_array_dom] or [Error e]. *)
  method query_jsonpath :
    string -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

  (** Replaces the internal root handle by applying an RFC 7396 Merge Patch JSON string.
      @param patch_json RFC 7396 Merge Patch JSON text.
      @return [Ok ()] or [Error e]. *)
  method apply_merge_patch : string -> (unit, Error.t) result

  (** Replaces the internal root handle by applying RFC 6902 JSON Patch operations.
      @param ops Ordered list of RFC 6902 operations.
      @return [Ok ()] or [Error e]. *)
  method apply_json_patch : Patch.op list -> (unit, Error.t) result

  (** Explicitly closes the underlying C DOM handle.
      @return [Ok ()] or [Error e]. *)
  method close : (unit, Error.t) result
end

(** OOP wrapper around an owned mutable JSON {!Dom.t} handle.
    @param init_node Initial owned mutable DOM root handle. *)
class json_document (init_node : (Dom.owned, Dom.rw) Dom.t) : json_document_ops
  =
  object
    (** Mutable reference to the active root DOM handle. *)
    val mutable cur_node = init_node

    (** Accesses the underlying mutable C {!Dom.t} handle.
        @return Live DOM handle. *)
    method root = cur_node

    (** Queries the runtime {!Dom.kind} of the root node.
        @return [Ok kind] or [Error e]. *)
    method kind = Dom.get_kind cur_node

    (** Serializes the document to a UTF-8 JSON string.
        @param pretty Pretty-print when [true].
        @param canonical Emit RFC 8785 JCS canonical JSON when [true].
        @param () Trailing unit argument.
        @return [Ok json_str] or [Error e]. *)
    method to_string ?pretty ?canonical () =
      Dom.to_string ?pretty ?canonical cur_node

    (** Materializes the document into a pure {!Json_value.t} AST.
        @return [Ok jv] or [Error e]. *)
    method to_json_value = Dom.to_json_value cur_node

    (** Resolves an RFC 6901 JSON Pointer expression against the document.
        @param ptr_str RFC 6901 pointer string (e.g. ["/a/0"]).
        @return [Ok borrowed_child] or [Error Not_found] / [Error e]. *)
    method get_pointer ptr_str =
      let* ptr = Pointer.of_string ptr_str in
      Pointer.get_dom cur_node ptr

    (** Evaluates an RFC 9535 JSONPath query against the document.
        @param expr RFC 9535 JSONPath selector string.
        @return [Ok matches_array_dom] or [Error e]. *)
    method query_jsonpath expr =
      let* compiled = Jsonpath.compile expr in
      Jsonpath.query_dom cur_node compiled

    (** Replaces the internal root handle by applying an RFC 7396 Merge Patch JSON string.
        @param patch_json RFC 7396 Merge Patch JSON text.
        @return [Ok ()] or [Error e]. *)
    method apply_merge_patch patch_json =
      let* patch_dom = Dom.parse_string patch_json in
      let res = Patch.merge_patch_dom cur_node patch_dom in
      let _ = Dom.close patch_dom in
      let+ next_node = res in
      let prev = cur_node in
      cur_node <- next_node;
      let _ = Dom.close prev in
      ()

    (** Replaces the internal root handle by applying RFC 6902 JSON Patch operations.
        @param ops Ordered list of RFC 6902 operations.
        @return [Ok ()] or [Error e]. *)
    method apply_json_patch ops =
      let+ next_node = Patch.apply_dom cur_node ops in
      let prev = cur_node in
      cur_node <- next_node;
      let _ = Dom.close prev in
      ()

    (** Explicitly closes the underlying C DOM handle.
        @return [Ok ()] or [Error e]. *)
    method close = Dom.close cur_node
  end

(** OOP operations on a C [JSON_Object] DOM view. *)
class type json_object_ops = object
  (** Queries property count of the JSON object.
      @return [Ok count] or [Error e]. *)
  method length : (int, Error.t) result

  (** Lists all property keys in insertion order.
      @return [Ok keys] or [Error e]. *)
  method keys : (string list, Error.t) result

  (** Checks whether property [key] exists.
      @param key Property name.
      @return [Ok exists] or [Error e]. *)
  method has : string -> (bool, Error.t) result

  (** Retrieves property [key] as a borrowed DOM handle.
      @param key Property name.
      @return [Ok child] or [Error Not_found]. *)
  method get : string -> ((Dom.borrowed, Dom.rw) Dom.t, Error.t) result

  (** Sets or replaces property [key] with a deep copy of [v].
      @param key Property name.
      @param v Value DOM node.
      @return [Ok ()] or [Error e]. *)
  method set :
    string -> (Dom.owned, Dom.rw) Dom.t -> (unit, Error.t) result

  (** Removes property [key] from the object.
      @param key Property name.
      @return [Ok ()] or [Error Not_found]. *)
  method remove : string -> (unit, Error.t) result

  (** Removes all properties from the object.
      @return [Ok ()] or [Error e]. *)
  method clear : (unit, Error.t) result

  (** Releases the underlying C object handle.
      @return [Ok ()] or [Error e]. *)
  method close : (unit, Error.t) result
end

(** OOP wrapper around a mutable {!Dom.Obj.obj} handle.
    @param handle Mutable JSON object handle. *)
class json_object_view (handle : (Dom.owned, Dom.rw) Dom.Obj.obj) :
  json_object_ops =
  object
    (** Underlying JSON object handle. *)
    val obj = handle

    (** Queries property count of the JSON object.
        @return [Ok count] or [Error e]. *)
    method length = Dom.Obj.length obj

    (** Lists all property keys in insertion order.
        @return [Ok keys] or [Error e]. *)
    method keys = Dom.Obj.keys obj

    (** Checks whether property [key] exists.
        @param key Property name.
        @return [Ok exists] or [Error e]. *)
    method has key = Dom.Obj.has obj key

    (** Retrieves property [key] as a borrowed DOM handle.
        @param key Property name.
        @return [Ok child] or [Error Not_found]. *)
    method get key = Dom.Obj.get obj key

    (** Sets or replaces property [key] with a deep copy of [v].
        @param key Property name.
        @param v Value DOM node.
        @return [Ok ()] or [Error e]. *)
    method set key v = Dom.Obj.set obj key v

    (** Removes property [key] from the object.
        @param key Property name.
        @return [Ok ()] or [Error Not_found]. *)
    method remove key = Dom.Obj.remove obj key

    (** Removes all properties from the object.
        @return [Ok ()] or [Error e]. *)
    method clear = Dom.Obj.clear obj

    (** Releases the underlying C object handle.
        @return [Ok ()] or [Error e]. *)
    method close = Dom.Obj.close obj
  end

(** OOP operations on a C [JSON_Array] DOM view. *)
class type json_array_ops = object
  (** Queries element count of the JSON array.
      @return [Ok len] or [Error e]. *)
  method length : (int, Error.t) result

  (** Retrieves element at 0-based index [idx].
      @param idx Zero-based index.
      @return [Ok child] or [Error Out_of_bounds]. *)
  method get : int -> ((Dom.borrowed, Dom.rw) Dom.t, Error.t) result

  (** Appends a deep copy of [v] to the end of the array.
      @param v Element DOM node.
      @return [Ok ()] or [Error e]. *)
  method append : (Dom.owned, Dom.rw) Dom.t -> (unit, Error.t) result

  (** Inserts a deep copy of [v] at index [idx].
      @param idx Insertion index.
      @param v Element DOM node.
      @return [Ok ()] or [Error e]. *)
  method insert : int -> (Dom.owned, Dom.rw) Dom.t -> (unit, Error.t) result

  (** Replaces element at [idx] with a deep copy of [v].
      @param idx Element index.
      @param v Replacement DOM node.
      @return [Ok ()] or [Error e]. *)
  method replace : int -> (Dom.owned, Dom.rw) Dom.t -> (unit, Error.t) result

  (** Removes element at [idx].
      @param idx Element index.
      @return [Ok ()] or [Error Out_of_bounds]. *)
  method remove : int -> (unit, Error.t) result

  (** Clears all elements from the array.
      @return [Ok ()] or [Error e]. *)
  method clear : (unit, Error.t) result

  (** Collects all array elements as borrowed DOM handles.
      @return [Ok children] or [Error e]. *)
  method to_list : ((Dom.borrowed, Dom.rw) Dom.t list, Error.t) result

  (** Releases the underlying C array handle.
      @return [Ok ()] or [Error e]. *)
  method close : (unit, Error.t) result
end

(** OOP wrapper around a mutable {!Dom.Arr.arr} handle.
    @param handle Mutable JSON array handle. *)
class json_array_view (handle : (Dom.owned, Dom.rw) Dom.Arr.arr) :
  json_array_ops =
  object
    (** Underlying JSON array handle. *)
    val arr = handle

    (** Queries element count of the JSON array.
        @return [Ok len] or [Error e]. *)
    method length = Dom.Arr.length arr

    (** Retrieves element at 0-based index [idx].
        @param idx Zero-based index.
        @return [Ok child] or [Error Out_of_bounds]. *)
    method get idx = Dom.Arr.get arr idx

    (** Appends a deep copy of [v] to the end of the array.
        @param v Element DOM node.
        @return [Ok ()] or [Error e]. *)
    method append v = Dom.Arr.append arr v

    (** Inserts a deep copy of [v] at index [idx].
        @param idx Insertion index.
        @param v Element DOM node.
        @return [Ok ()] or [Error e]. *)
    method insert idx v = Dom.Arr.insert arr idx v

    (** Replaces element at [idx] with a deep copy of [v].
        @param idx Element index.
        @param v Replacement DOM node.
        @return [Ok ()] or [Error e]. *)
    method replace idx v = Dom.Arr.replace arr idx v

    (** Removes element at [idx].
        @param idx Element index.
        @return [Ok ()] or [Error Out_of_bounds]. *)
    method remove idx = Dom.Arr.remove arr idx

    (** Clears all elements from the array.
        @return [Ok ()] or [Error e]. *)
    method clear = Dom.Arr.clear arr

    (** Collects all array elements as borrowed DOM handles.
        @return [Ok children] or [Error e]. *)
    method to_list = Dom.Arr.to_list arr

    (** Releases the underlying C array handle.
        @return [Ok ()] or [Error e]. *)
    method close = Dom.Arr.close arr
  end

(** OOP operations on an incremental non-blocking JSON push parser. *)
class type push_parser_ops = object
  (** Feeds a {!Payload.t} chunk into the incremental parser.
      @param chunk Input byte/string/bigstring slice.
      @return [Ok ()] or [Error Parse]. *)
  method feed : Payload.t -> (unit, Error.t) result

  (** Feeds a UTF-8 string chunk into the incremental parser.
      @param s Input string chunk.
      @return [Ok ()] or [Error Parse]. *)
  method feed_string : string -> (unit, Error.t) result

  (** Queries buffered bytes and nesting depth of the push parser.
      @return [Ok status] or [Error e]. *)
  method status : (Push_parser.status, Error.t) result

  (** Finalizes parsing and returns the completed root DOM node.
      @return [Ok dom_node] or [Error Parse]. *)
  method finish : ((Dom.owned, Dom.rw) Dom.t, Error.t) result

  (** Releases the underlying C push parser handle.
      @return [Ok ()] or [Error e]. *)
  method close : (unit, Error.t) result
end

(** OOP wrapper around an incremental {!Push_parser.t} handle.
    @param parser Underlying push parser handle. *)
class push_parser_obj (parser : Push_parser.t) : push_parser_ops =
  object
    (** Underlying incremental push parser handle. *)
    val ps = parser

    (** Feeds a {!Payload.t} chunk into the incremental parser.
        @param chunk Input byte/string/bigstring slice.
        @return [Ok ()] or [Error Parse]. *)
    method feed chunk = Push_parser.feed_payload ps chunk

    (** Feeds a UTF-8 string chunk into the incremental parser.
        @param s Input string chunk.
        @return [Ok ()] or [Error Parse]. *)
    method feed_string s = Push_parser.feed_string ps s

    (** Queries buffered bytes and nesting depth of the push parser.
        @return [Ok status] or [Error e]. *)
    method status = Push_parser.status ps

    (** Finalizes parsing and returns the completed root DOM node.
        @return [Ok dom_node] or [Error Parse]. *)
    method finish = Push_parser.finish_dom ps

    (** Releases the underlying C push parser handle.
        @return [Ok ()] or [Error e]. *)
    method close = Push_parser.close ps
  end

(** OOP operations for Draft 2020-12 / OpenAPI 3.2 JSON Schema validation. *)
class type schema_validator_ops = object
  (** Validates a live DOM node against the compiled schema document.
      @param instance Candidate JSON DOM node.
      @return [Ok ()] or [Error Schema_validation] / [Error e]. *)
  method validate_dom :
    (Dom.owned, Dom.rw) Dom.t -> (unit, Error.t) result

  (** Validates a pure {!Json_value.t} against the schema.
      @param value Candidate JSON AST.
      @return [Ok ()] or [Error Schema_validation] / [Error e]. *)
  method validate_value : Json_value.t -> (unit, Error.t) result

  (** Parses and validates a UTF-8 JSON string against the schema.
      @param json_str Candidate JSON text.
      @return [Ok ()] or [Error Schema_validation] / [Error e]. *)
  method validate_string : string -> (unit, Error.t) result

  (** Releases the underlying compiled schema handle.
      @return [Ok ()] or [Error e]. *)
  method close : (unit, Error.t) result
end

(** OOP wrapper holding a compiled Draft 2020-12 / OpenAPI 3.2 {!Json_schema.t} handle.
    @param compiled_schema Compiled JSON Schema validator handle. *)
class schema_validator_obj (compiled_schema : Json_schema.t) :
  schema_validator_ops =
  object
    (** Underlying compiled schema handle. *)
    val sc = compiled_schema

    (** Validates a live DOM node against the compiled schema document.
        @param instance Candidate JSON DOM node.
        @return [Ok ()] or [Error Schema_validation] / [Error e]. *)
    method validate_dom instance = Json_schema.validate_dom sc instance

    (** Validates a pure {!Json_value.t} against the schema.
        @param value Candidate JSON AST.
        @return [Ok ()] or [Error Schema_validation] / [Error e]. *)
    method validate_value value = Json_schema.validate_value sc value

    (** Parses and validates a UTF-8 JSON string against the schema.
        @param json_str Candidate JSON text.
        @return [Ok ()] or [Error Schema_validation] / [Error e]. *)
    method validate_string json_str = Json_schema.validate_string sc json_str

    (** Releases the underlying compiled schema handle.
        @return [Ok ()] or [Error e]. *)
    method close = Json_schema.close sc
  end

(** Polymorphic OOP operations over a sealed ['e Enum.t] codec. *)
class type ['e] enum_codec_ops = object
  (** Encodes [v] to its canonical wire string.
      @param v Enum value.
      @return [Ok wire_str] or [Error e]. *)
  method to_string : 'e -> (string, Error.t) result

  (** Decodes [wire] into an enum value.
      @param wire Input wire string.
      @return [Ok v] or [Error Unknown_variant]. *)
  method of_string : string -> ('e, Error.t) result

  (** Encodes [v] to its C integer tag.
      @param v Enum value.
      @return [Ok tag] or [Error e]. *)
  method to_int : 'e -> (int, Error.t) result

  (** Decodes C integer [tag] into an enum value.
      @param tag C integer tag.
      @return [Ok v] or [Error Unknown_variant]. *)
  method of_int : int -> ('e, Error.t) result

  (** Serializes [v] as a JSON string literal.
      @param v Enum value.
      @return [Ok json_str] or [Error e]. *)
  method to_json : 'e -> (string, Error.t) result

  (** Parses a JSON literal into an enum value.
      @param json_str Input JSON text.
      @return [Ok v] or [Error e]. *)
  method of_json : string -> ('e, Error.t) result

  (** Lists all non-skipped canonical wire names.
      @return Ordered wire string list. *)
  method wire_names : string list
end

(** OOP wrapper over a sealed ['e Enum.t] codec.
    @param codec Sealed enum codec handle. *)
class ['e] enum_codec_obj (codec : 'e Enum.t) : ['e] enum_codec_ops =
  object
    (** Underlying enum codec handle. *)
    val ec = codec

    (** Encodes [v] to its canonical wire string.
        @param v Enum value.
        @return [Ok wire_str] or [Error e]. *)
    method to_string v = Enum.to_string ec v

    (** Decodes [wire] into an enum value.
        @param wire Input wire string.
        @return [Ok v] or [Error Unknown_variant]. *)
    method of_string wire = Enum.of_string ec wire

    (** Encodes [v] to its C integer tag.
        @param v Enum value.
        @return [Ok tag] or [Error e]. *)
    method to_int v = Enum.to_int ec v

    (** Decodes C integer [tag] into an enum value.
        @param tag C integer tag.
        @return [Ok v] or [Error Unknown_variant]. *)
    method of_int tag = Enum.of_int ec tag

    (** Serializes [v] as a JSON string literal.
        @param v Enum value.
        @return [Ok json_str] or [Error e]. *)
    method to_json v = Enum.to_json_string ec v

    (** Parses a JSON literal into an enum value.
        @param json_str Input JSON text.
        @return [Ok v] or [Error e]. *)
    method of_json json_str = Enum.of_json_string ec json_str

    (** Lists all non-skipped canonical wire names.
        @return Ordered wire string list. *)
    method wire_names = Enum.wire_names ec
  end

(** Polymorphic OOP operations over a ['r Record.schema] across JSON, DOM, form, and SQL. *)
class type ['r] record_codec_ops = object
  (** Serializes [v] to a UTF-8 JSON string.
      @param pretty Pretty-print when [true].
      @param canonical RFC 8785 JCS canonical when [true].
      @param v Record value.
      @return [Ok json_str] or [Error e]. *)
  method to_json :
    ?pretty:bool -> ?canonical:bool -> 'r -> (string, Error.t) result

  (** Parses a UTF-8 JSON string into ['r].
      @param options Optional parser profile.
      @param json_str Input JSON text.
      @return [Ok record] or [Error e]. *)
  method of_json : ?options:Parse_options.t -> string -> ('r, Error.t) result

  (** Encodes [v] into an owned mutable C {!Dom.t}.
      @param v Record value.
      @return [Ok dom_node] or [Error e]. *)
  method to_dom : 'r -> ((Dom.owned, Dom.rw) Dom.t, Error.t) result

  (** Decodes ['r] from a live C {!Dom.t}.
      @param dom Source DOM node.
      @return [Ok record] or [Error e]. *)
  method of_dom : (Dom.owned, Dom.rw) Dom.t -> ('r, Error.t) result

  (** Encodes [v] as [application/x-www-form-urlencoded].
      @param v Record value.
      @return [Ok form_str] or [Error e]. *)
  method to_form : 'r -> (string, Error.t) result

  (** Decodes ['r] from [application/x-www-form-urlencoded].
      @param form_str Query/form string.
      @return [Ok record] or [Error e]. *)
  method of_form : string -> ('r, Error.t) result

  (** Synthesizes a [CREATE TABLE] DDL statement for [dialect].
      @param pk Optional primary-key column name.
      @param dialect Target SQL dialect.
      @return [Ok ddl_sql] or [Error e]. *)
  method to_sql_ddl :
    ?pk:string -> Sql_dialect.t -> (string, Error.t) result

  (** Hydrates a single record from a 1-row {!Sql_value.rowset}.
      @param rs Source SQL rowset.
      @return [Ok record] or [Error e]. *)
  method hydrate_one : Sql_value.rowset -> ('r, Error.t) result

  (** Hydrates an array of records from a multi-row {!Sql_value.rowset}.
      @param rs Source SQL rowset.
      @return [Ok records] or [Error e]. *)
  method hydrate_many : Sql_value.rowset -> ('r array, Error.t) result

  (** Dehydrates a single record into a 1-row {!Sql_value.rowset}.
      @param dialect Optional target SQL dialect.
      @param v Record value.
      @return [Ok rowset] or [Error e]. *)
  method dehydrate_one :
    ?dialect:Sql_dialect.t -> 'r -> (Sql_value.rowset, Error.t) result

  (** Dehydrates an array of records into a multi-row {!Sql_value.rowset}.
      @param dialect Optional target SQL dialect.
      @param vs Record array.
      @return [Ok rowset] or [Error e]. *)
  method dehydrate_many :
    ?dialect:Sql_dialect.t -> 'r array -> (Sql_value.rowset, Error.t) result
end

(** OOP wrapper over a ['r Record.schema] codec.
    @param schema Sealed record schema. *)
class ['r] record_codec_obj (schema : 'r Record.schema) : ['r] record_codec_ops
  =
  object
    (** Underlying record schema. *)
    val sc = schema

    (** Serializes [v] to a UTF-8 JSON string.
        @param pretty Pretty-print when [true].
        @param canonical RFC 8785 JCS canonical when [true].
        @param v Record value.
        @return [Ok json_str] or [Error e]. *)
    method to_json ?pretty ?canonical v =
      Record.to_json_string ?pretty ?canonical sc v

    (** Parses a UTF-8 JSON string into ['r].
        @param options Optional parser profile.
        @param json_str Input JSON text.
        @return [Ok record] or [Error e]. *)
    method of_json ?options json_str = Record.of_json_string ?options sc json_str

    (** Encodes [v] into an owned mutable C {!Dom.t}.
        @param v Record value.
        @return [Ok dom_node] or [Error e]. *)
    method to_dom v = Record.to_dom sc v

    (** Decodes ['r] from a live C {!Dom.t}.
        @param dom Source DOM node.
        @return [Ok record] or [Error e]. *)
    method of_dom dom = Record.of_dom sc dom

    (** Encodes [v] as [application/x-www-form-urlencoded].
        @param v Record value.
        @return [Ok form_str] or [Error e]. *)
    method to_form v = Record.to_form_urlencoded sc v

    (** Decodes ['r] from [application/x-www-form-urlencoded].
        @param form_str Query/form string.
        @return [Ok record] or [Error e]. *)
    method of_form form_str = Record.of_form_urlencoded sc form_str

    (** Synthesizes a [CREATE TABLE] DDL statement for [dialect].
        @param pk Optional primary-key column name.
        @param dialect Target SQL dialect.
        @return [Ok ddl_sql] or [Error e]. *)
    method to_sql_ddl ?pk dialect =
      Sql_ddl.create_table_of_record ?pk ~dialect sc

    (** Hydrates a single record from a 1-row {!Sql_value.rowset}.
        @param rs Source SQL rowset.
        @return [Ok record] or [Error e]. *)
    method hydrate_one rs = Sql.hydrate (Sql.Shape.record sc) rs

    (** Hydrates an array of records from a multi-row {!Sql_value.rowset}.
        @param rs Source SQL rowset.
        @return [Ok records] or [Error e]. *)
    method hydrate_many rs = Sql.hydrate (Sql.Shape.record_array sc) rs

    (** Dehydrates a single record into a 1-row {!Sql_value.rowset}.
        @param dialect Optional target SQL dialect.
        @param v Record value.
        @return [Ok rowset] or [Error e]. *)
    method dehydrate_one ?dialect v =
      Sql.dehydrate ?dialect (Sql.Shape.record sc) v

    (** Dehydrates an array of records into a multi-row {!Sql_value.rowset}.
        @param dialect Optional target SQL dialect.
        @param vs Record array.
        @return [Ok rowset] or [Error e]. *)
    method dehydrate_many ?dialect vs =
      Sql.dehydrate ?dialect (Sql.Shape.record_array sc) vs
  end

(** Polymorphic OOP operations over a GADT [('a, 'card) Sql.Shape.t]. *)
class type ['a, 'card] sql_shape_ops = object
  (** Hydrates a {!Sql_value.rowset} into ['a].
      @param rs Source SQL rowset.
      @return [Ok value] or [Error e]. *)
  method hydrate : Sql_value.rowset -> ('a, Error.t) result

  (** Dehydrates ['a] into a {!Sql_value.rowset}.
      @param dialect Optional target SQL dialect.
      @param v Value to dehydrate.
      @return [Ok rowset] or [Error e]. *)
  method dehydrate :
    ?dialect:Sql_dialect.t -> 'a -> (Sql_value.rowset, Error.t) result

  (** Formats ['a] as a dialect-safe SQL [VALUES (...)] literal expression.
      @param dialect Target SQL dialect.
      @param v Value to format.
      @return [Ok sql_values_literal] or [Error e]. *)
  method to_sql_literal :
    dialect:Sql_dialect.t -> 'a -> (string, Error.t) result
end

(** OOP wrapper over a [('a, 'card) Sql.Shape.t] witness.
    @param shape SQL projection shape witness. *)
class ['a, 'card] sql_shape_obj (shape : ('a, 'card) Sql.Shape.t) :
  ['a, 'card] sql_shape_ops =
  object
    (** Underlying SQL shape witness. *)
    val sh = shape

    (** Hydrates a {!Sql_value.rowset} into ['a].
        @param rs Source SQL rowset.
        @return [Ok value] or [Error e]. *)
    method hydrate rs = Sql.hydrate sh rs

    (** Dehydrates ['a] into a {!Sql_value.rowset}.
        @param dialect Optional target SQL dialect.
        @param v Value to dehydrate.
        @return [Ok rowset] or [Error e]. *)
    method dehydrate ?dialect v = Sql.dehydrate ?dialect sh v

    (** Formats ['a] as a dialect-safe SQL [VALUES (...)] literal expression.
        @param dialect Target SQL dialect.
        @param v Value to format.
        @return [Ok sql_values_literal] or [Error e]. *)
    method to_sql_literal ~dialect v = Sql.to_sql_values_literal ~dialect sh v
  end
