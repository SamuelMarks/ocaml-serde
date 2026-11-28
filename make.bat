@echo off
setlocal enabledelayedexpansion

REM Hybrid CMake (ISO C89 / MSVC) + Dune 3.17+ (OCaml 5.5+) build script for Windows.
REM Remote repository publication is strictly prohibited by repository policy.

set "TARGET=%~1"
if "%TARGET%"=="" set "TARGET=all"

if /I "%TARGET%"=="help" goto :help
if /I "%TARGET%"=="deps" goto :deps
if /I "%TARGET%"=="build-c" goto :build_c
if /I "%TARGET%"=="regen" goto :regen
if /I "%TARGET%"=="regen-check" goto :regen_check
if /I "%TARGET%"=="build" goto :build
if /I "%TARGET%"=="test-c" goto :test_c
if /I "%TARGET%"=="test" goto :test
if /I "%TARGET%"=="doc" goto :doc
if /I "%TARGET%"=="doc-check" goto :doc_check
if /I "%TARGET%"=="coverage-c" goto :coverage_c
if /I "%TARGET%"=="coverage" goto :coverage
if /I "%TARGET%"=="asan" goto :asan
if /I "%TARGET%"=="lint" goto :lint
if /I "%TARGET%"=="fmt" goto :fmt
if /I "%TARGET%"=="fmt-check" goto :fmt_check
if /I "%TARGET%"=="shields" goto :shields
if /I "%TARGET%"=="clean" goto :clean
if /I "%TARGET%"=="all" goto :all

echo Unknown target: %TARGET% 1>&2
exit /b 2

:deps
ocamlc -version || exit /b 1
dune --version || exit /b 1
cmake --version || exit /b 1
goto :eof

:build_c
cmake -S . -B build -DCMAKE_BUILD_TYPE=RelWithDebInfo || exit /b 1
cmake --build build --config RelWithDebInfo --parallel || exit /b 1
goto :eof

:regen
call "%~f0" build-c || exit /b 1
sh ./scripts/generate_bindings.sh || exit /b 1
goto :eof

:regen_check
call "%~f0" build-c || exit /b 1
sh ./scripts/generate_bindings.sh --check || exit /b 1
goto :eof

:build
call "%~f0" build-c || exit /b 1
dune build @all @install || exit /b 1
goto :eof

:test_c
call "%~f0" build-c || exit /b 1
ctest --test-dir build -C RelWithDebInfo --output-on-failure || exit /b 1
goto :eof

:test
call "%~f0" build || exit /b 1
set "OCAML_SERDE_C_LIB_PATH=%CD%\build\lib\ocaml_serde_c.dll"
set "PATH=%CD%\build\lib;%CD%\build\bin;%PATH%"
dune runtest --force || exit /b 1
goto :eof

:doc
call "%~f0" build || exit /b 1
dune build @doc || exit /b 1
if exist Doxyfile.in (
  powershell -NoProfile -Command "(Get-Content Doxyfile.in) -replace '@PROJECT_SOURCE_DIR@', '%CD:\=/%' -replace '@PROJECT_BINARY_DIR@', '%CD:\=/%/build' | Set-Content build/Doxyfile" || exit /b 1
  doxygen build/Doxyfile || exit /b 1
)
goto :eof

:doc_check
call "%~f0" doc || exit /b 1
_build\default\tools\check_doc_coverage.exe lib lib_ctypes bin tools test || exit /b 1
python ./scripts/generate_undercovered.py --doc || exit /b 1
goto :eof

:coverage_c
if exist build_cov rmdir /s /q build_cov
cmake -S . -B build_cov -DOCAML_SERDE_ENABLE_COVERAGE=ON -DCMAKE_BUILD_TYPE=Debug || exit /b 1
cmake --build build_cov --config Debug --parallel || exit /b 1
ctest --test-dir build_cov -C Debug --output-on-failure || exit /b 1
python ./scripts/generate_undercovered.py --doc --cov --build-dir build_cov || exit /b 1
goto :eof

:coverage
call "%~f0" build-c || exit /b 1
for /r %%F in (bisect*.coverage) do del /q "%%F" 2>nul
set "OCAML_SERDE_C_LIB_PATH=%CD%\build\lib\ocaml_serde_c.dll"
set "PATH=%CD%\build\lib;%CD%\build\bin;%PATH%"
dune build bin/main.exe --instrument-with bisect_ppx_ng || exit /b 1
dune runtest --instrument-with bisect_ppx_ng --force || exit /b 1
bisect-ppx-report cobertura coverage.xml || exit /b 1
bisect-ppx-report summary --per-file > coverage.summary || exit /b 1
_build\default\tools\check_coverage.exe coverage.xml --summary coverage.summary --dirs lib,lib_ctypes,bin,tools || exit /b 1
goto :eof

:asan
if exist build_asan rmdir /s /q build_asan
cmake -S . -B build_asan -DOCAML_SERDE_ENABLE_ASAN=ON -DCMAKE_BUILD_TYPE=Debug || exit /b 1
cmake --build build_asan --config Debug --parallel || exit /b 1
ctest --test-dir build_asan -C Debug --output-on-failure || exit /b 1
goto :eof

:lint
call "%~f0" build || exit /b 1
sh ./scripts/check-git-policy.sh || exit /b 1
python ./scripts/check_enum_returns_clang.py -p build include src/c || exit /b 1
cppcheck --std=c89 --enable=warning,performance,portability --error-exitcode=1 --inline-suppr -q -I include -I src/c src/c || exit /b 1
_build\default\tools\check_no_unsafe.exe lib lib_ctypes bin tools test || exit /b 1
goto :eof

:fmt
clang-format -i include\*.h src\c\*.c || exit /b 1
if exist tests\c\*.c clang-format -i tests\c\*.c || exit /b 1
dune build @fmt --auto-promote || exit /b 1
goto :eof

:fmt_check
clang-format --dry-run --Werror include\*.h src\c\*.c || exit /b 1
if exist tests\c\*.c clang-format --dry-run --Werror tests\c\*.c || exit /b 1
dune build @fmt || exit /b 1
goto :eof

:shields
call "%~f0" build || exit /b 1
if exist README.md if exist coverage.summary if exist coverage.xml (
  _build\default\tools\update_shields.exe --readme README.md --doc-dirs lib,lib_ctypes,bin,tools --coverage-summary coverage.summary --coverage-xml coverage.xml || exit /b 1
)
goto :eof

:clean
dune clean 2>nul
if exist build rmdir /s /q build
if exist build_cov rmdir /s /q build_cov
if exist build_asan rmdir /s /q build_asan
if exist _build rmdir /s /q _build
if exist coverage.xml del /q coverage.xml
if exist coverage.summary del /q coverage.summary
for /r %%F in (bisect*.coverage) do del /q "%%F" 2>nul
goto :eof

:all
call "%~f0" build-c || exit /b 1
call "%~f0" regen-check || exit /b 1
call "%~f0" build || exit /b 1
call "%~f0" test-c || exit /b 1
call "%~f0" test || exit /b 1
call "%~f0" asan || exit /b 1
call "%~f0" coverage-c || exit /b 1
call "%~f0" coverage || exit /b 1
call "%~f0" doc || exit /b 1
call "%~f0" doc-check || exit /b 1
call "%~f0" lint || exit /b 1
call "%~f0" fmt-check || exit /b 1
call "%~f0" shields || exit /b 1
goto :eof

:help
echo Usage: make.bat [all^|deps^|regen^|regen-check^|build-c^|build^|test-c^|test^|doc^|doc-check^|coverage-c^|coverage^|asan^|lint^|fmt^|fmt-check^|shields^|clean^|help]
goto :eof
