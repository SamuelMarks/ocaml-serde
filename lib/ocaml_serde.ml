(** Public umbrella facade for [ocaml-serde] across JSON/DOM, Struct/Class/Record, Enum-String, and 5-Dialect SQL serde. *)

(** Source file, line, column, and byte-offset diagnostic spans. *)
module Span = Span

(** Single closed algebraic error sum type across all four serde axes. *)
module Error = Error

(** Monadic and applicative binding operators over [('a, Error.t) result]. *)
module Result_syntax = Result_syntax

(** Exact 64-bit unsigned and 128-bit signed/unsigned fixed-width integers. *)
module Int128 = Int128

(** Exact 38-digit base-[10^9] fixed-point decimals compatible with [ocaml-orm]. *)
module Decimal = Decimal

(** Multi-representation lossless RFC 8259 JSON numbers rejecting [NaN]/[Infinity]. *)
module Number = Number

(** Binary-safe string, bytes, and zero-copy [Bigstring] slices. *)
module Payload = Payload

(** Configurable strict RFC 8259 and JSONC parser profiles. *)
module Parse_options = Parse_options

(** Pure immutable algebraic JSON syntax tree ([Json_value.t]). *)
module Json_value = Json_value

(** Alias for {!Json_value} providing [Ocaml_serde.Json] access. *)
module Json = Json_value

(** Phantom-typed, ref-counted, epoch-checked zero-copy C89 [JSON_Value *] DOM handles. *)
module Dom = Dom

(** Zero-copy [nativeint] [JSON_Value *] pointer handoff for [c-rest-framework]. *)
module Raw_ptr = Raw_ptr

(** RFC 6901 JSON Pointer resolution and mutation. *)
module Pointer = Pointer

(** RFC 9535 JSONPath selector evaluation. *)
module Jsonpath = Jsonpath

(** RFC 7396 JSON Merge Patch and RFC 6902 JSON Patch diff and application. *)
module Patch = Patch

(** Draft 2020-12 and OpenAPI 3.2 JSON Schema validation. *)
module Json_schema = Json_schema

(** Newline-Delimited JSON (NDJSON / JSON Lines) batch and streaming codecs. *)
module Ndjson = Ndjson

(** Non-blocking incremental chunk-by-chunk JSON push parser. *)
module Push_parser = Push_parser

(** Deterministic [@serde] identifier case transformation rules. *)
module Case_rule = Case_rule

(** Bijective, alias-aware [Enum <-> String] (and C int, JSON, SQL) serde. *)
module Enum = Enum

(** [@serde] container and field metadata with validation constraints. *)
module Field_attr = Field_attr

(** Unified GADT scalar witness across JSON, form-urlencoded, and SQL. *)
module Scalar = Scalar

(** Zero-PPX GADT OCaml record and tagged-union serde. *)
module Record = Record

(** OCaml 5.5 OOP class ([object ... end]) serde and atomic in-place patching. *)
module Class_serde = Class_serde

(** Reflected ISO C89 [struct] ([cdd_type_info]) serde and OCaml Record/Class bridges. *)
module C_struct = C_struct

(** Drop-in [Json_runtime] module for [cdd-ocaml] [Codec_gen]. *)
module Runtime = Runtime

(** 5-dialect SQL identifiers, quoting, and bind parameter placeholders. *)
module Sql_dialect = Sql_dialect

(** Typed SQL cell, row, and rowset structures and C buffer bridges. *)
module Sql_value = Sql_value

(** PostgreSQL text-array, [ARRAY], JSON array, and 1-column rowset scalar-array codecs. *)
module Sql_array = Sql_array

(** 5-dialect [CREATE TABLE] DDL synthesis and parser. *)
module Sql_ddl = Sql_ddl

(** Parameterized 5-dialect [SELECT]/[INSERT]/[UPDATE]/[UPSERT]/[IN] DML synthesis. *)
module Sql_dml = Sql_dml

(** Unified GADT [Sql.Shape] hydration/dehydration engine and [Make_driver] functor. *)
module Sql = Sql

(** Unified OCaml 5.5 OOP class wrappers across DOM, Enum, Record, and SQL shapes. *)
module Classes = Classes

(** OCaml 5.5 Multicore [Domain] parallel batch JSON, Record, and SQL serde. *)
module Domains = Domains

(** OCaml 5.5 Algebraic Effects ([Effect.Deep]) for streaming, SQL execution, and telemetry. *)
module Effects = Effects

(** Low-level generated OCaml 5.5 [external] C89 FFI bindings ([cdd-c]). *)
module Raw_ffi = Raw_ffi

(** Queries the semantic version string of the linked C89 [ocaml_serde_c] library.
    @param () Unit argument.
    @return [Ok version_str] or [Error e]. *)
let version () = Error.lift_ffi (Raw_ffi.ocaml_serde_version ())
