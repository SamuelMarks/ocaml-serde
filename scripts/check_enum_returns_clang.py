#!/usr/bin/env python3
"""
@file check_enum_returns_clang.py
@module ocaml_serde_quality
@brief libclang AST verifier enforcing that every C facade function in include/
and src/c/ returns an enum (ocaml_serde_error_t), carries OCAML_SERDE_NO_DISCARD
on declarations, and contains zero `(void)` discards of function return values.
"""

import argparse
import fnmatch
import glob
import os
import re
import subprocess
import sys
from pathlib import Path

import clang.cindex
from clang.cindex import (
    CompilationDatabase,
    CompilationDatabaseError,
    CursorKind,
    TypeKind,
)


def init_libclang(explicit_path=None):
    """Initialize libclang shared library across macOS, Linux, and Windows."""
    if explicit_path:
        if os.path.isdir(explicit_path):
            clang.cindex.Config.set_library_path(explicit_path)
        else:
            clang.cindex.Config.set_library_file(explicit_path)
        return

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


def is_allocator_callback_hook(name):
    """Check if static C function is a malloc/free callback matching JSON_Malloc_Function / JSON_Free_Function."""
    return name in (
        "serde_cdd_malloc_cb",
        "serde_cdd_free_cb",
        "ocaml_serde_raw_malloc",
        "ocaml_serde_raw_free",
    )


def gather_files(paths, exclude_patterns=None):
    """Gather .c and .h files excluding build/test directories."""
    exclude_patterns = exclude_patterns or []
    found = []
    for p_str in paths:
        p = Path(p_str)
        if p.is_file():
            found.append(str(p))
        elif p.is_dir():
            found.extend(str(x) for x in p.rglob("*.c"))
            found.extend(str(x) for x in p.rglob("*.h"))

    result = []
    for f in sorted(set(found)):
        parts = Path(f).parts
        if any(
            part.startswith("build")
            or part in (".git", "test", "tests", "_deps", "generated")
            for part in parts
        ):
            continue
        if any(
            fnmatch.fnmatch(f, pat) or fnmatch.fnmatch(Path(f).name, pat)
            for pat in exclude_patterns
        ):
            continue
        result.append(f)
    return result


def check_file(filename, base_args, comp_db=None):
    """Parse C file and enforce enum return types, NO_DISCARD, and zero (void) call discards."""
    index = clang.cindex.Index.create()
    args = list(base_args)

    if comp_db:
        cmds = comp_db.getCompileCommands(os.path.abspath(filename))
        if cmds:
            for cmd in cmds:
                filtered = ["-x", "c", "-std=c90"]
                raw_args = list(cmd.arguments)[1:]
                idx_a = 0
                while idx_a < len(raw_args):
                    a = raw_args[idx_a]
                    if a in ("-I", "-isystem", "-D", "-U", "-isysroot"):
                        if idx_a + 1 < len(raw_args):
                            filtered.extend([a, raw_args[idx_a + 1]])
                        idx_a += 2
                        continue
                    if a.startswith(("-I", "-D", "-U", "-std=")):
                        filtered.append(a)
                    idx_a += 1
                args = filtered
                break

    if sys.platform == "darwin" and "-isysroot" not in args:
        try:
            sdk = subprocess.check_output(
                ["xcrun", "--show-sdk-path"], text=True
            ).strip()
            if sdk and os.path.isdir(sdk):
                args.extend(["-isysroot", sdk])
        except (OSError, subprocess.SubprocessError):
            pass

    for inc in (
        "-Iinclude",
        "-Isrc/c",
        "-I../cdd-c/include",
        "-I../cdd-c/src",
    ):
        if inc not in args:
            args.append(inc)
    if filename.endswith(".h") and "-x" not in args:
        args = ["-x", "c", "-std=c90"] + args

    tu = index.parse(filename, args=args)
    with open(filename, "r", encoding="utf-8") as fh:
        lines = fh.readlines()

    errors = 0
    abs_target = os.path.abspath(filename)

    for cur in tu.cursor.walk_preorder():
        if not cur.location or not cur.location.file:
            continue
        if os.path.abspath(cur.location.file.name) != abs_target:
            continue

        if cur.kind == CursorKind.FUNCTION_DECL:
            name = cur.spelling
            if is_allocator_callback_hook(name):
                continue
            canon_ret = cur.result_type.get_canonical()
            if canon_ret.kind != TypeKind.ENUM:
                sys.stderr.write(
                    f"{filename}:{cur.location.line}:{cur.location.column}: "
                    f"error: Function '{name}' must return ocaml_serde_error_t enum (got '{cur.result_type.spelling}').\n"
                )
                errors += 1

            if filename.endswith(".h") and not cur.is_definition():
                start_ln = max(0, cur.extent.start.line - 2)
                end_ln = min(len(lines), cur.extent.end.line)
                snippet = "".join(lines[start_ln:end_ln])
                if "OCAML_SERDE_NO_DISCARD" not in snippet:
                    sys.stderr.write(
                        f"{filename}:{cur.location.line}: error: Public prototype '{name}' missing OCAML_SERDE_NO_DISCARD.\n"
                    )
                    errors += 1

        elif cur.kind == CursorKind.CSTYLE_CAST_EXPR:
            if cur.type.get_canonical().kind == TypeKind.VOID:
                children = list(cur.get_children())
                if any(
                    ch.kind == CursorKind.CALL_EXPR
                    or any(
                        sub.kind == CursorKind.CALL_EXPR
                        for sub in ch.walk_preorder()
                    )
                    for ch in children
                ):
                    sys.stderr.write(
                        f"{filename}:{cur.location.line}:{cur.location.column}: "
                        "error: Forbidden '(void)fn(...)' error-code discard.\n"
                    )
                    errors += 1

    # Also check textually for `(void)some_call(` in case macros hide AST nodes
    full_text = "".join(lines)
    stripped = re.sub(r"/\*[\s\S]*?\*/", "", full_text)
    for m in re.finditer(r"\(\s*void\s*\)\s*[A-Za-z_][A-Za-z0-9_]*\s*\(", stripped):
        ln = stripped[: m.start()].count("\n") + 1
        sys.stderr.write(
            f"{filename}:{ln}: error: Textual '(void)call(...)' return discard is forbidden.\n"
        )
        errors += 1

    return errors


def main():
    """CLI entrypoint for check_enum_returns_clang.py."""
    parser = argparse.ArgumentParser(
        description="Enforce enum return types, NO_DISCARD, and zero (void) call discards."
    )
    parser.add_argument("paths", nargs="+", help="Files or directories to check")
    parser.add_argument("-p", "--build-dir", help="Build dir with compile_commands.json")
    parser.add_argument("--libclang-path", help="Optional libclang path")
    parser.add_argument("--exclude-files", action="append", help="Exclude glob")
    args = parser.parse_args()

    init_libclang(args.libclang_path)

    comp_db = None
    if args.build_dir and os.path.isfile(
        os.path.join(args.build_dir, "compile_commands.json")
    ):
        try:
            comp_db = CompilationDatabase.fromDirectory(args.build_dir)
        except CompilationDatabaseError:
            comp_db = None

    files = gather_files(args.paths, args.exclude_files)
    total_errors = 0
    for f in files:
        total_errors += check_file(f, ["-x", "c", "-std=c90"], comp_db=comp_db)

    if total_errors > 0:
        return 1
    print(f"[ENUM-RETURNS PASS] {len(files)} C89 file(s) verified.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
