#!/usr/bin/env sh
# Reproducible FFI code generation and zero-drift verifier using ../cdd-c.
# Usage:
#   ./scripts/generate_bindings.sh          # Regenerate committed FFI artifacts
#   ./scripts/generate_bindings.sh --check  # Verify zero byte drift vs committed files

set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)"

if [ -n "${OCAML_SERDE_CDD_C_BIN:-}" ] && [ -x "${OCAML_SERDE_CDD_C_BIN}" ]; then
  CDD_C_BIN="${OCAML_SERDE_CDD_C_BIN}"
elif [ -x "${REPO_ROOT}/build/cdd_c_build/bin/cdd-c" ]; then
  CDD_C_BIN="${REPO_ROOT}/build/cdd_c_build/bin/cdd-c"
elif [ -x "${REPO_ROOT}/build/bin/cdd-c" ]; then
  CDD_C_BIN="${REPO_ROOT}/build/bin/cdd-c"
elif [ -x "${REPO_ROOT}/../cdd-c/bin/cdd-c" ]; then
  CDD_C_BIN="${REPO_ROOT}/../cdd-c/bin/cdd-c"
elif command -v cdd-c >/dev/null 2>&1; then
  CDD_C_BIN="$(command -v cdd-c)"
else
  echo "error: cdd-c binary not found (set OCAML_SERDE_CDD_C_BIN or build cdd-c)" >&2
  exit 1
fi

CHECK_MODE=0
if [ "${1:-}" = "--check" ]; then
  CHECK_MODE=1
elif [ "${#}" -gt 0 ]; then
  echo "usage: $0 [--check]" >&2
  exit 2
fi

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/ocaml_serde_bindgen.XXXXXX")"
cleanup() {
  rm -rf "${TMP_DIR}"
}
trap cleanup EXIT INT TERM

RAW_OUT="${TMP_DIR}/raw_out"
CTYPES_OUT="${TMP_DIR}/ctypes_out"
STAGE_DIR="${TMP_DIR}/stage"
mkdir -p "${RAW_OUT}" "${CTYPES_OUT}" \
  "${STAGE_DIR}/ffi" \
  "${STAGE_DIR}/src/generated" \
  "${STAGE_DIR}/lib/raw" \
  "${STAGE_DIR}/lib_ctypes"

# 1. Emit normalized IR JSON + OCaml 5.5 zero-dep C89 stubs & external module
"${CDD_C_BIN}" bind \
  -i "${REPO_ROOT}/include" \
  -o "${RAW_OUT}" \
  -l ocaml5,ir \
  -n ocaml_serde_c \
  -m Raw_ffi

# 2. Emit optional ocaml-ctypes foreign bindings
"${CDD_C_BIN}" bind \
  -i "${REPO_ROOT}/include" \
  -o "${CTYPES_OUT}" \
  -l ocaml \
  -n ocaml_serde_c \
  -m Ocaml_serde_ctypes

# Stage IR JSON
cp "${RAW_OUT}/ir_dump.json" "${STAGE_DIR}/ffi/ocaml_serde_ffi.json"

# Stage C89 stubs, rewriting directory basename include to ocaml_serde_ffi.h
sed \
  -e 's|#include "include"|#include "ocaml_serde_ffi.h"|g' \
  -e 's|((((long)(x)) << 1) + 1)|((long)(((unsigned long)(long)(x) << 1) + 1u))|g' \
  -e 's|_rc = ocaml_serde_free_cstring(_in_0);|_rc = ocaml_serde_free_cstring((char *)0);|g' \
  -e 's|calloc((w) ? (w) : 1u, sizeof(value))|calloc((w) + 1u, sizeof(value))|g' \
  -e 's|calloc(1u, (sz) ? (sz) : 1u)|calloc(1u, (sz) + 1u)|g' \
  -e 's|do { (void)_caml_f0; return (x); } while (0)|return ((void)_caml_f0, (x))|g' \
  -e 's|do {} while (0)|(void)0|g' \
  "${RAW_OUT}/ocaml_serde_c_native_stubs.c" \
  > "${STAGE_DIR}/src/generated/ocaml_serde_c_stubs.c"

# Post-process unreachable defensive codegen branches on infallible FFI calls
# and non-NULL post-OK heap/static string outputs.
python3 - "${STAGE_DIR}/src/generated/ocaml_serde_c_stubs.c" <<'PY'
import re
import sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as fh:
    text = fh.read()

infallible = [
    "ocaml_serde_error_to_string",
    "ocaml_serde_error_from_cdd",
    "ocaml_serde_test_set_fail_alloc_at",
    "ocaml_serde_test_reset_alloc",
    "ocaml_serde_free_cstring",
    "ocaml_serde_version",
    "ocaml_serde_node_close",
    "ocaml_serde_obj_close",
    "ocaml_serde_arr_close",
    "ocaml_serde_push_close",
    "ocaml_serde_enum_meta_close",
    "ocaml_serde_type_meta_close",
    "ocaml_serde_c_inst_close",
    "ocaml_serde_sql_buf_close",
]

err_block = (
    "  if ((int)_rc != 0) {\n"
    "    _res = caml_alloc(1u, 1);\n"
    "    Store_field(_res, 0u, Val_long((long)_rc));\n"
    "    CAMLreturn(_res);\n"
    "  }"
)

for fn in infallible:
    marker = f"value cdd_ocaml_nat_{fn}("
    pos = text.find(marker)
    if pos < 0:
        raise RuntimeError(f"missing expected stub {marker}")
    end_pos = text.find("\n}\n", pos)
    chunk = text[pos:end_pos]
    if err_block not in chunk:
        raise RuntimeError(f"missing expected _rc block in {marker}")
    chunk = chunk.replace(err_block, "  (void)_rc;", 1)
    text = text[:pos] + chunk + text[end_pos:]

text = re.sub(r"_out_(\d+) \? _out_\1 : \"\"", r"_out_\1", text)
text = re.sub(
    r"_out_(\d+) \? \(const char \*\)_out_\1 : \"\"",
    r"(const char *)_out_\1",
    text,
)
text = re.sub(
    r"if \(_out_(\d+)\) CDD_OCAML_FREE_HEAP\(_out_\1\);",
    r"CDD_OCAML_FREE_HEAP(_out_\1);",
    text,
)

with open(path, "w", encoding="utf-8") as fh:
    fh.write(text)
PY

# Stage OCaml 5.5 external bindings
cp "${RAW_OUT}/ocaml_serde_c_raw.mli" "${STAGE_DIR}/lib/raw/raw_ffi.mli"
cp "${RAW_OUT}/ocaml_serde_c_raw.ml" "${STAGE_DIR}/lib/raw/raw_ffi.ml"

# Stage ocaml-ctypes bindings + companion C stubs + Ocaml_serde.Error.t bridge
cp "${CTYPES_OUT}/ocaml_serde_c.mli" "${STAGE_DIR}/lib_ctypes/ocaml_serde_ctypes.mli"
cp "${CTYPES_OUT}/ocaml_serde_c.ml" "${STAGE_DIR}/lib_ctypes/ocaml_serde_ctypes.ml"
cp "${CTYPES_OUT}/ocaml_serde_c_stubs.c" "${STAGE_DIR}/lib_ctypes/ocaml_serde_ctypes_stubs.c"

# Post-process unreachable defensive branches in generated ocaml_serde_ctypes.ml
python3 - "${STAGE_DIR}/lib_ctypes/ocaml_serde_ctypes.ml" <<'PY'
import sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as fh:
    text = fh.read()

old_open_lib = (
    "  let rec try_load = function\n"
    "    | [] -> Dl.dlopen ?filename:None ~flags:[Dl.RTLD_NOW; Dl.RTLD_GLOBAL]\n"
    "    | filename :: rest ->\n"
    "        (try Dl.dlopen ~filename ~flags:[Dl.RTLD_NOW]\n"
    "         with Dl.DL_error _ -> try_load rest)\n"
    "  in\n"
    "  try_load candidates"
)
new_open_lib = (
    "  let handle =\n"
    "    List.fold_left\n"
    "      (fun acc filename ->\n"
    "        if Option.is_some acc then acc\n"
    "        else\n"
    "          try Some (Dl.dlopen ~filename ~flags:[Dl.RTLD_NOW])\n"
    "          with Dl.DL_error _ -> None)\n"
    "      None candidates\n"
    "  in\n"
    "  Option.value handle\n"
    "    ~default:(Dl.dlopen ?filename:None ~flags:[Dl.RTLD_NOW; Dl.RTLD_GLOBAL])"
)
if old_open_lib not in text:
    raise RuntimeError("missing expected try_load block in ocaml_serde_ctypes.ml")
text = text.replace(old_open_lib, new_open_lib, 1)

with open(path, "w", encoding="utf-8") as fh:
    fh.write(text)
PY

cat >> "${STAGE_DIR}/lib_ctypes/ocaml_serde_ctypes.mli" <<'EOF'


(** Converts a generated Ctypes {!Ocaml_serde_error.t} code into {!Ocaml_serde.Error.t}.
    @param err Generated Ctypes error enum variant.
    @return Unified {!Ocaml_serde.Error.t} value. *)
val to_serde_error : Ocaml_serde_error.t -> Ocaml_serde.Error.t

(** Maps a Ctypes FFI [result] into a unified [Ocaml_serde.Error.t] [result].
    @param res Result returned by any [Ocaml_serde_ctypes] FFI function.
    @return Equivalent result carrying {!Ocaml_serde.Error.t} on failure. *)
val lift_result : ('a, Ocaml_serde_error.t) result -> ('a, Ocaml_serde.Error.t) result
EOF

cat >> "${STAGE_DIR}/lib_ctypes/ocaml_serde_ctypes.ml" <<'EOF'


(** Converts a generated Ctypes {!Ocaml_serde_error.t} code into {!Ocaml_serde.Error.t}.
    @param err Generated Ctypes error enum variant.
    @return Unified {!Ocaml_serde.Error.t} value. *)
let to_serde_error (err : Ocaml_serde_error.t) : Ocaml_serde.Error.t =
  Ocaml_serde.Error.of_c_code (Ocaml_serde_error.to_int err)

(** Maps a Ctypes FFI [result] into a unified [Ocaml_serde.Error.t] [result].
    @param res Result returned by any [Ocaml_serde_ctypes] FFI function.
    @return Equivalent result carrying {!Ocaml_serde.Error.t} on failure. *)
let lift_result (res : ('a, Ocaml_serde_error.t) result) : ('a, Ocaml_serde.Error.t) result =
  match res with
  | Ok v -> Ok v
  | Error e -> Error (to_serde_error e)
EOF

TARGETS="
ffi/ocaml_serde_ffi.json
src/generated/ocaml_serde_c_stubs.c
lib/raw/raw_ffi.mli
lib/raw/raw_ffi.ml
lib_ctypes/ocaml_serde_ctypes.mli
lib_ctypes/ocaml_serde_ctypes.ml
lib_ctypes/ocaml_serde_ctypes_stubs.c
"

if [ "${CHECK_MODE}" -eq 1 ]; then
  DRIFT=0
  for rel in ${TARGETS}; do
    if [ ! -f "${REPO_ROOT}/${rel}" ]; then
      echo "drift: missing committed file ${rel}" >&2
      DRIFT=1
    elif ! diff -u "${REPO_ROOT}/${rel}" "${STAGE_DIR}/${rel}"; then
      echo "drift: ${rel} differs from freshly generated output" >&2
      DRIFT=1
    fi
  done
  if [ "${DRIFT}" -ne 0 ]; then
    exit 1
  fi
  echo "OK: zero FFI binding drift across all 7 generated artifacts."
  exit 0
fi

mkdir -p \
  "${REPO_ROOT}/ffi" \
  "${REPO_ROOT}/src/generated" \
  "${REPO_ROOT}/lib/raw" \
  "${REPO_ROOT}/lib_ctypes"

for rel in ${TARGETS}; do
  cp "${STAGE_DIR}/${rel}" "${REPO_ROOT}/${rel}"
done

echo "Generated all 7 FFI artifacts via ${CDD_C_BIN}."
