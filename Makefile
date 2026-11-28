# Hybrid CMake (ISO C89) + Dune 3.17+ (OCaml 5.5+) build and verification Makefile.
# Remote repository publication is strictly prohibited by repository policy.

SHELL := /bin/sh

UNAME_S := $(shell uname -s 2>/dev/null || echo Unknown)
ifeq ($(UNAME_S),Darwin)
  SERDE_SHARED_EXT := dylib
else
  SERDE_SHARED_EXT := so
endif

CMAKE_GEN := $(shell if command -v ninja >/dev/null 2>&1; then printf "%s" "-G Ninja"; fi)
ENSURE_GEN = if [ -n "$(CMAKE_GEN)" ] && [ -f "$$1/CMakeCache.txt" ] && ! grep -q '^CMAKE_GENERATOR:INTERNAL=Ninja$$' "$$1/CMakeCache.txt"; then rm -rf "$$1"; fi

OPAM_ENV = if [ -d "$(CURDIR)/_opam/opam-root" ]; then export OPAMROOT="$(CURDIR)/_opam/opam-root"; eval "$$(opam env)"; fi;
LIB_ENV = OCAML_SERDE_C_LIB_PATH="$(CURDIR)/build/lib/libocaml_serde_c.$(SERDE_SHARED_EXT)" \
          DYLD_LIBRARY_PATH="$(CURDIR)/build/lib:$${DYLD_LIBRARY_PATH:-}" \
          LD_LIBRARY_PATH="$(CURDIR)/build/lib:$${LD_LIBRARY_PATH:-}"

.PHONY: all deps regen regen-check build-c build test-c test doc doc-check \
        coverage-c coverage asan lint fmt fmt-check shields clean help

all: build-c regen-check build test-c test asan coverage-c coverage doc doc-check lint fmt-check shields

deps:
	@$(OPAM_ENV) ocamlc -version && dune --version && cmake --version

build-c:
	@$(OPAM_ENV) set -- build; $(ENSURE_GEN); \
	cmake -S . -B build $(CMAKE_GEN) -DCMAKE_BUILD_TYPE=RelWithDebInfo && \
	cmake --build build --parallel

regen: build-c
	@$(OPAM_ENV) ./scripts/generate_bindings.sh

regen-check: build-c
	@$(OPAM_ENV) ./scripts/generate_bindings.sh --check

build: build-c
	@$(OPAM_ENV) dune build @all @install

test-c: build-c
	@ctest --test-dir build --output-on-failure

test: build
	@$(OPAM_ENV) $(LIB_ENV) dune runtest --force

doc: build
	@$(OPAM_ENV) dune build @doc && \
	if [ -f Doxyfile.in ]; then \
	  sed -e "s|@PROJECT_SOURCE_DIR@|$(CURDIR)|g" \
	      -e "s|@PROJECT_BINARY_DIR@|$(CURDIR)/build|g" \
	      Doxyfile.in > build/Doxyfile && \
	  doxygen build/Doxyfile; \
	fi

doc-check: doc
	@$(OPAM_ENV) ./_build/default/tools/check_doc_coverage.exe lib lib_ctypes bin tools test && \
	python3 ./scripts/generate_undercovered.py --doc

coverage-c:
	@$(OPAM_ENV) set -- build_cov; $(ENSURE_GEN); \
	if [ -d build_cov ]; then find build_cov -name '*.gcda' -delete; fi && \
	cmake -S . -B build_cov $(CMAKE_GEN) -DOCAML_SERDE_ENABLE_COVERAGE=ON -DCMAKE_BUILD_TYPE=Debug && \
	cmake --build build_cov --parallel && \
	ctest --test-dir build_cov --output-on-failure && \
	python3 ./scripts/generate_undercovered.py --doc --cov --build-dir build_cov

coverage: build-c
	@$(OPAM_ENV) find . -maxdepth 3 -name 'bisect*.coverage' -delete && \
	$(LIB_ENV) dune runtest --instrument-with bisect_ppx_ng --force && \
	bisect-ppx-report cobertura coverage.xml && \
	bisect-ppx-report summary --per-file > coverage.summary && \
	./_build/default/tools/check_coverage.exe coverage.xml --summary coverage.summary --dirs lib,lib_ctypes,bin,tools

asan:
	@$(OPAM_ENV) set -- build_asan; $(ENSURE_GEN); \
	cmake -S . -B build_asan $(CMAKE_GEN) -DOCAML_SERDE_ENABLE_ASAN=ON -DCMAKE_BUILD_TYPE=Debug && \
	cmake --build build_asan --parallel && \
	UBSAN_OPTIONS=print_stacktrace=1:halt_on_error=1 ctest --test-dir build_asan --output-on-failure

lint: build
	@./scripts/check-git-policy.sh
	@$(OPAM_ENV) python3 ./scripts/check_enum_returns_clang.py -p build include src/c
	@cppcheck --std=c89 --enable=warning,performance,portability --error-exitcode=1 --inline-suppr -q \
	  -I include -I src/c src/c
	@$(OPAM_ENV) ./_build/default/tools/check_no_unsafe.exe lib lib_ctypes bin tools test

fmt:
	@clang-format -i include/*.h src/c/*.c
	@if ls tests/c/*.c >/dev/null 2>&1; then clang-format -i tests/c/*.c; fi
	@$(OPAM_ENV) dune fmt

fmt-check:
	@clang-format --dry-run --Werror include/*.h src/c/*.c
	@if ls tests/c/*.c >/dev/null 2>&1; then clang-format --dry-run --Werror tests/c/*.c; fi
	@$(OPAM_ENV) dune build @fmt

shields: build
	@$(OPAM_ENV) if [ -f README.md ] && [ -f coverage.summary ] && [ -f coverage.xml ]; then \
	  ./_build/default/tools/update_shields.exe \
	    --readme README.md \
	    --doc-dirs lib,lib_ctypes,bin,tools \
	    --coverage-summary coverage.summary \
	    --coverage-xml coverage.xml; \
	fi

clean:
	@$(OPAM_ENV) dune clean || true
	@rm -rf build build_cov build_asan _build coverage.xml coverage.summary
	@find . -maxdepth 3 -name 'bisect*.coverage' -delete

help:
	@printf "ocaml-serde Make targets:\n"
	@printf "  make all         Run full C89 + OCaml 5.5 build, tests, ASan, 100%% coverage, docs, and lints\n"
	@printf "  make deps        Verify local OCaml 5.5+, Dune 3.17+, and CMake toolchains\n"
	@printf "  make regen       Regenerate FFI artifacts via cdd-c\n"
	@printf "  make regen-check Verify zero byte drift on generated FFI artifacts\n"
	@printf "  make build-c     Build ISO C89 static and shared libraries via CMake\n"
	@printf "  make build       Build C89 facade + OCaml 5.5 SDK, Ctypes bindings, and CLI\n"
	@printf "  make test-c      Execute CTest C89 test suites\n"
	@printf "  make test        Execute Dune OCaml 5.5 test suites\n"
	@printf "  make doc         Generate odoc and Doxygen API documentation\n"
	@printf "  make doc-check   Enforce 100%% OCaml and C89 documentation coverage\n"
	@printf "  make coverage-c  Enforce 100%% C89 function, line, and branch coverage\n"
	@printf "  make coverage    Enforce 100%% OCaml Bisect function, line, and branch coverage\n"
	@printf "  make asan        Build and run C89 tests under ASan + UBSan\n"
	@printf "  make lint        Enforce git safety, libclang enum returns, cppcheck, and safe OCaml subset\n"
	@printf "  make fmt         Format C89 headers/sources and Dune files\n"
	@printf "  make fmt-check   Check C89 and Dune formatting without modifying files\n"
	@printf "  make shields     Update README.md 100%% doc and test coverage shields\n"
	@printf "  make clean       Remove build and coverage artifacts\n"
