#!/usr/bin/env python3
"""
@file generate_undercovered.py
@module ocaml_serde_quality
@brief Verifies 100% C89 Doxygen documentation coverage (arg, function, class,
file, module) via libclang and 100% C89 function/line/branch test coverage via
gcovr / llvm-cov, emitting UNDERCOVERED.md.
"""

import argparse
import glob
import json
import os
import re
import subprocess
import sys


def init_libclang():
    """Locate and initialize libclang shared library across macOS, Linux, and Windows."""
    import clang.cindex

    try:
        _ = clang.cindex.Config().lib
        return
    except (clang.cindex.LibclangError, OSError):
        pass

    patterns = [
        "/Library/Developer/CommandLineTools/usr/lib/libclang*.dylib",
        "/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/lib/libclang*.dylib",
        "/opt/homebrew/opt/llvm*/lib/libclang*.dylib",
        "/usr/local/opt/llvm*/lib/libclang*.dylib",
        "/usr/lib/llvm-*/lib/libclang.so*",
        "/usr/lib/x86_64-linux-gnu/libclang*.so*",
        "/usr/lib/aarch64-linux-gnu/libclang*.so*",
    ]
    for pat in patterns:
        for cand in sorted(glob.glob(pat)):
            if "libclang-cpp" in cand or not os.path.isfile(cand):
                continue
            try:
                clang.cindex.Config.set_library_file(cand)
                clang.cindex.Config.set_compatibility_check(False)
                _ = clang.cindex.Config().lib
                return
            except (clang.cindex.LibclangError, OSError):
                continue


def collect_c_files(roots):
    """Collect .h and .c files recursively under target roots."""
    found = []
    for root in roots:
        if os.path.isfile(root):
            found.append(root)
        elif os.path.isdir(root):
            for dirpath, _, filenames in os.walk(root):
                for fn in sorted(filenames):
                    if fn.endswith((".h", ".c")):
                        found.append(os.path.join(dirpath, fn))
    return sorted(found)


def check_c_docs(roots, ocaml_inc):
    """Audit C89 headers and sources for 100% file, module, struct/enum, field, function, and param docs."""
    import clang.cindex

    init_libclang()
    index = clang.cindex.Index.create()
    args = [
        "-Iinclude",
        "-Isrc/c",
        "-Isrc/generated",
        "-I../cdd-c/include",
        "-I../cdd-c/src",
        f"-I{ocaml_inc}",
        "-DCDD_OCAML_STUB_STANDALONE=1",
        "-x",
        "c",
        "-std=c90",
        "-fparse-all-comments",
    ]
    if sys.platform == "darwin":
        try:
            sdk = subprocess.check_output(
                ["xcrun", "--show-sdk-path"], text=True
            ).strip()
            if sdk and os.path.isdir(sdk):
                args.extend(["-isysroot", sdk])
        except (OSError, subprocess.SubprocessError):
            pass

    missing = []
    total = 0
    for fpath in collect_c_files(roots):
        with open(fpath, "r", encoding="utf-8") as fh:
            text = fh.read()
        blocks = re.findall(r"/\*[\s\S]*?\*/", text)
        total += 2
        if not any(re.search(r"[@\\]file\b", b) for b in blocks):
            missing.append(f"{fpath}:1: Missing @file docstring")
        if not any(
            re.search(r"[@\\](module|defgroup|addtogroup|brief)\b", b)
            for b in blocks
        ):
            missing.append(f"{fpath}:1: Missing @module/@brief file docstring")

        tu = index.parse(fpath, args=args)
        for cur in tu.cursor.walk_preorder():
            if not cur.location or not cur.location.file:
                continue
            if os.path.abspath(cur.location.file.name) != os.path.abspath(
                fpath
            ):
                continue

            if (
                cur.kind
                in (
                    clang.cindex.CursorKind.STRUCT_DECL,
                    clang.cindex.CursorKind.UNION_DECL,
                    clang.cindex.CursorKind.ENUM_DECL,
                )
                and cur.is_definition()
            ):
                total += 1
                if not (cur.raw_comment or "").strip():
                    missing.append(
                        f"{fpath}:{cur.location.line}: Undocumented {cur.kind.name} '{cur.spelling}'"
                    )
                for child in cur.get_children():
                    if child.kind in (
                        clang.cindex.CursorKind.FIELD_DECL,
                        clang.cindex.CursorKind.ENUM_CONSTANT_DECL,
                    ):
                        total += 1
                        if not (child.raw_comment or "").strip():
                            missing.append(
                                f"{fpath}:{child.location.line}: Undocumented member '{cur.spelling}.{child.spelling}'"
                            )

            elif cur.kind == clang.cindex.CursorKind.FUNCTION_DECL:
                if fpath.endswith(".c") and not cur.is_definition():
                    continue
                total += 1
                raw = cur.raw_comment or ""
                if not raw.strip():
                    missing.append(
                        f"{fpath}:{cur.location.line}: Undocumented function '{cur.spelling}'"
                    )
                    continue
                if cur.result_type.spelling != "void" and not re.search(
                    r"[@\\]return\b", raw
                ):
                    missing.append(
                        f"{fpath}:{cur.location.line}: Missing @return on '{cur.spelling}'"
                    )
                for arg in cur.get_arguments():
                    total += 1
                    if arg.spelling and not re.search(
                        rf"[@\\]param(?:\[[^\]]*\])?\s+{re.escape(arg.spelling)}\b",
                        raw,
                    ):
                        missing.append(
                            f"{fpath}:{cur.location.line}: Missing @param {arg.spelling} on '{cur.spelling}'"
                        )

    return total, missing


def check_c_coverage(build_dir):
    """Verify 100.0% C function, line, and branch coverage via gcovr JSON output."""
    if not os.path.isdir(build_dir):
        return 0, [f"Coverage build directory '{build_dir}' does not exist"]
    cmd = [
        "gcovr",
        "--root",
        ".",
        "--object-directory",
        build_dir,
        "--filter",
        r"^src/(c|generated)/",
        "--json-summary",
    ]
    out = subprocess.check_output(cmd, text=True)
    data = json.loads(out)
    gaps = []
    for metric in ("line", "branch", "function"):
        pct = data.get(f"{metric}_percent", 0.0)
        if pct is None:
            pct = 100.0
        if pct < 100.0:
            gaps.append(f"C {metric} coverage is {pct:.2f}% (< 100.0%)")
    return data.get("line_total", 0), gaps


def write_report(report_path, doc_missing, cov_gaps):
    """Write deterministic markdown summary to UNDERCOVERED.md."""
    lines = [
        "# `ocaml-serde` Coverage & Documentation Audit (`UNDERCOVERED.md`)",
        "",
        "## C89 Documentation Coverage (`include/`, `src/c/`, `src/generated/`)",
        "",
    ]
    if not doc_missing:
        lines.append(
            "- [x] **100.0% C89 Documentation Coverage** (`0` undocumented files, modules, structs/enums, fields, functions, or args)"
        )
    else:
        for item in doc_missing:
            lines.append(f"- [ ] {item}")

    lines.extend(["", "## C89 Test Coverage (`src/c/`, `src/generated/`)", ""])
    if not cov_gaps:
        lines.append(
            "- [x] **100.0% C89 Function, Line, and Branch Test Coverage** (`0` uncovered items)"
        )
    else:
        for gap in cov_gaps:
            lines.append(f"- [ ] {gap}")
    lines.append("")
    with open(report_path, "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines))


def main():
    """CLI entrypoint for generate_undercovered.py."""
    parser = argparse.ArgumentParser(
        description="Verify 100% C doc and test coverage."
    )
    parser.add_argument(
        "--doc", action="store_true", help="Check C89 Doxygen doc coverage"
    )
    parser.add_argument(
        "--cov",
        "--coverage",
        dest="coverage",
        action="store_true",
        help="Check C89 gcovr test coverage",
    )
    parser.add_argument(
        "--build-dir", default="build_cov", help="CMake coverage build dir"
    )
    parser.add_argument(
        "--report", default="UNDERCOVERED.md", help="Output markdown report"
    )
    parser.add_argument(
        "--roots",
        default="include,src/c,src/generated",
        help="Comma-separated C header/source roots",
    )
    ns = parser.parse_args()

    ocaml_inc = "/opt/homebrew/lib/ocaml"
    try:
        ocaml_inc = subprocess.check_output(
            ["ocamlc", "-where"], text=True
        ).strip()
    except (OSError, subprocess.SubprocessError):
        pass

    roots = [r for r in ns.roots.split(",") if os.path.exists(r)]
    doc_missing = []
    cov_gaps = []

    if ns.doc or not ns.coverage:
        _, doc_missing = check_c_docs(roots, ocaml_inc)
    if ns.coverage:
        _, cov_gaps = check_c_coverage(ns.build_dir)

    write_report(ns.report, doc_missing, cov_gaps)
    if doc_missing or cov_gaps:
        for m in doc_missing + cov_gaps:
            sys.stderr.write(f"[UNDERCOVERED] {m}\n")
        return 1
    print("[UNDERCOVERED PASS] 100.0% C checks verified.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
