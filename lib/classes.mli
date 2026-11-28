(** Unified OCaml 5.5 OOP class types and classes wrapping JSON DOM, streaming, schema validation, Enum, Record, and SQL Shape serde. *)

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

(** OOP wrapper around an owned mutable JSON {!Dom.t} handle. *)
class json_document : (Dom.owned, Dom.rw) Dom.t -> json_document_ops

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

(** OOP wrapper around a mutable {!Dom.Obj.obj} handle. *)
class json_object_view : (Dom.owned, Dom.rw) Dom.Obj.obj -> json_object_ops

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

(** OOP wrapper around a mutable {!Dom.Arr.arr} handle. *)
class json_array_view : (Dom.owned, Dom.rw) Dom.Arr.arr -> json_array_ops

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

(** OOP wrapper around an incremental {!Push_parser.t} handle. *)
class push_parser_obj : Push_parser.t -> push_parser_ops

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

(** OOP wrapper holding a compiled Draft 2020-12 / OpenAPI 3.2 {!Json_schema.t} handle. *)
class schema_validator_obj : Json_schema.t -> schema_validator_ops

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

(** OOP wrapper over a sealed ['e Enum.t] codec. *)
class ['e] enum_codec_obj : 'e Enum.t -> ['e] enum_codec_ops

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

(** OOP wrapper over a ['r Record.schema] codec. *)
class ['r] record_codec_obj : 'r Record.schema -> ['r] record_codec_ops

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

(** OOP wrapper over a [('a, 'card) Sql.Shape.t] witness. *)
class ['a, 'card] sql_shape_obj :
  ('a, 'card) Sql.Shape.t -> ['a, 'card] sql_shape_ops
