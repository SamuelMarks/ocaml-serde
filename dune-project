(lang dune 3.17)

(name ocaml-serde)

(version 0.1.0)

(formatting
 (enabled_for dune))

(generate_opam_files true)

(authors "Samuel Marks")

(maintainers "Samuel Marks")

(license "Apache-2.0 OR MIT")

(homepage "https://github.com/SamuelMarks/ocaml-serde")

(bug_reports "https://github.com/SamuelMarks/ocaml-serde/issues")

(package
 (name ocaml-serde)
 (allow_empty)
 (synopsis
  "Strongly-typed OCaml 5.5+ bidirectional JSON, Record/Class/C-Struct, Enum, and SQL serde SDK & CLI over cdd-c")
 (description
  "Zero-runtime-dependency OCaml 5.5+ bidirectional serialization and deserialization across RFC 8259/JSONC/JCS DOM, C89 structs, OCaml classes and records, Enum <-> String wire codecs, and multi-dialect SQL DDL/DML/hydration, backed by cdd-c.")
 (depends
  (ocaml (>= 5.5.0))
  (dune (>= 3.17))
  (odoc :with-doc)
  (bisect_ppx_ng :with-test)))

(package
 (name ocaml-serde-ctypes)
 (allow_empty)
 (synopsis "Optional OCaml Ctypes bindings for ocaml-serde")
 (description
  "Optional Ctypes and Ctypes.Foreign dynamic bindings for the ocaml-serde ISO C89 FFI facade generated via cdd-c and integrated with Ocaml_serde.Error.t.")
 (depends
  (ocaml (>= 5.5.0))
  (dune (>= 3.17))
  (ocaml-serde (= :version))
  (ctypes (>= 0.21.0))
  (ctypes-foreign (>= 0.21.0))
  (odoc :with-doc)
  (bisect_ppx_ng :with-test)))
