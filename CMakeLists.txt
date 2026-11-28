cmake_minimum_required(VERSION 3.15...4.0)

foreach(_pol CMP0069 CMP0077 CMP0091 CMP0092 CMP0135 CMP0141)
  if(POLICY ${_pol})
    cmake_policy(SET ${_pol} NEW)
  endif()
endforeach()

project(ocaml_serde_c VERSION 0.1.0 LANGUAGES C)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib")
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib")

option(OCAML_SERDE_BUILD_TESTS "Build C89 unit, ABI, stub, and OOM test suites" ON)
option(OCAML_SERDE_ENABLE_COVERAGE "Enable gcov/llvm-cov instrumentation on ocaml-serde C89 sources" OFF)
option(OCAML_SERDE_ENABLE_ASAN "Enable AddressSanitizer + UndefinedBehaviorSanitizer" OFF)

# Prefer local sibling checkouts in ../ for zero-network offline builds
set(_SIBLING_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/..")
foreach(_pair
    "C_STR_SPAN:c-str-span"
    "C89STRINGUTILS:c89stringutils"
    "CFS:c-fs"
    "GREATEST:greatest"
    "CDD_C:cdd-c")
  string(REPLACE ":" ";" _parts "${_pair}")
  list(GET _parts 0 _fc_key)
  list(GET _parts 1 _dir_name)
  if(EXISTS "${_SIBLING_ROOT}/${_dir_name}" AND NOT DEFINED FETCHCONTENT_SOURCE_DIR_${_fc_key})
    get_filename_component(_real_dep "${_SIBLING_ROOT}/${_dir_name}" REALPATH)
    set(FETCHCONTENT_SOURCE_DIR_${_fc_key} "${_real_dep}" CACHE PATH "Local ${_dir_name} source" FORCE)
  endif()
endforeach()

set(_SAVED_BUILD_TESTING "${BUILD_TESTING}")
set(BUILD_TESTING OFF CACHE BOOL "" FORCE)
set(C_CDD_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(C_CDD_INSTALL OFF CACHE BOOL "" FORCE)

if(DEFINED OCAML_SERDE_CDD_C_DIR AND EXISTS "${OCAML_SERDE_CDD_C_DIR}/CMakeLists.txt")
  get_filename_component(_CDD_C_REAL "${OCAML_SERDE_CDD_C_DIR}" REALPATH)
  add_subdirectory("${_CDD_C_REAL}" "${CMAKE_BINARY_DIR}/cdd_c_build" EXCLUDE_FROM_ALL)
elseif(EXISTS "${_SIBLING_ROOT}/cdd-c/CMakeLists.txt")
  get_filename_component(_CDD_C_REAL "${_SIBLING_ROOT}/cdd-c" REALPATH)
  add_subdirectory("${_CDD_C_REAL}" "${CMAKE_BINARY_DIR}/cdd_c_build" EXCLUDE_FROM_ALL)
else()
  include(FetchContent)
  FetchContent_Declare(
    cdd_c_upstream
    GIT_REPOSITORY https://github.com/SamuelMarks/cdd-c.git
    GIT_TAG master
  )
  FetchContent_MakeAvailable(cdd_c_upstream)
  get_filename_component(_CDD_C_REAL "${cdd_c_upstream_SOURCE_DIR}" REALPATH)
endif()

set(BUILD_TESTING "${_SAVED_BUILD_TESTING}" CACHE BOOL "" FORCE)

# Guarantee zero legacy parson targets exist in our CMake graph
if(TARGET parson)
  message(FATAL_ERROR "Forbidden parson target detected; ocaml-serde must use cdd-c natively")
endif()

# Strict ISO C89 compiler flags for all ocaml-serde C sources
if(MSVC)
  set(OCAML_SERDE_C89_FLAGS /W4 /WX)
else()
  set(OCAML_SERDE_C89_FLAGS
    -std=c90
    -pedantic
    -Wall
    -Wextra
    -Werror
    -Wdeclaration-after-statement
    -Wmissing-prototypes
    -Wstrict-prototypes
    -Wold-style-definition
    -Wwrite-strings
    -Wcast-qual
    -Wshadow
    -Wconversion
    -Wpointer-arith
    -Wnested-externs
  )
endif()

set(OCAML_SERDE_COV_COMPILE_FLAGS "")
set(OCAML_SERDE_COV_LINK_FLAGS "")
if(OCAML_SERDE_ENABLE_COVERAGE AND NOT MSVC)
  set(OCAML_SERDE_COV_COMPILE_FLAGS --coverage -O0 -g)
  set(OCAML_SERDE_COV_LINK_FLAGS --coverage)
endif()

if(OCAML_SERDE_ENABLE_ASAN AND NOT MSVC)
  add_compile_options(-fsanitize=address,undefined -fno-omit-frame-pointer -g)
  add_link_options(-fsanitize=address,undefined)
endif()

set(OCAML_SERDE_FACADE_SOURCES
  src/c/ocaml_serde_alloc.c
  src/c/ocaml_serde_dom_value.c
  src/c/ocaml_serde_dom_object.c
  src/c/ocaml_serde_dom_array.c
  src/c/ocaml_serde_json_parse_ser.c
  src/c/ocaml_serde_json_query_patch.c
  src/c/ocaml_serde_json_schema_stream.c
  src/c/ocaml_serde_case_enum.c
  src/c/ocaml_serde_reflect_struct.c
  src/c/ocaml_serde_sql.c
)

add_library(ocaml_serde_c_obj OBJECT ${OCAML_SERDE_FACADE_SOURCES})
target_include_directories(ocaml_serde_c_obj
  PUBLIC
    "${CMAKE_CURRENT_SOURCE_DIR}/include"
  PRIVATE
    "${CMAKE_CURRENT_SOURCE_DIR}/src/c"
    "${_CDD_C_REAL}/include"
    "${_CDD_C_REAL}/src"
)
target_compile_definitions(ocaml_serde_c_obj PRIVATE OCAML_SERDE_BUILDING_DLL)
target_compile_options(ocaml_serde_c_obj PRIVATE ${OCAML_SERDE_C89_FLAGS} ${OCAML_SERDE_COV_COMPILE_FLAGS})
target_link_libraries(ocaml_serde_c_obj PUBLIC c_cdd)

# 1. Static archive for Dune zero-dependency <caml/*.h> linking
add_library(ocaml_serde_c_static STATIC $<TARGET_OBJECTS:ocaml_serde_c_obj>)
set_target_properties(ocaml_serde_c_static PROPERTIES OUTPUT_NAME "ocaml_serde_c")
target_include_directories(ocaml_serde_c_static PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/include")
target_link_libraries(ocaml_serde_c_static PUBLIC c_cdd ${OCAML_SERDE_COV_LINK_FLAGS})

# 2. Shared library (.dylib / .so / .dll) for Dune bytecode & ocaml-serde-ctypes dlopen
add_library(ocaml_serde_c_shared SHARED $<TARGET_OBJECTS:ocaml_serde_c_obj>)
set_target_properties(ocaml_serde_c_shared PROPERTIES OUTPUT_NAME "ocaml_serde_c")
target_compile_definitions(ocaml_serde_c_shared PUBLIC OCAML_SERDE_SHARED)
target_include_directories(ocaml_serde_c_shared PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/include")
target_link_libraries(ocaml_serde_c_shared PUBLIC c_cdd ${OCAML_SERDE_COV_LINK_FLAGS})

# Emit dllocaml_serde_c.so symlink/copy in ${CMAKE_BINARY_DIR}/lib for OCaml bytecode & ctypes
add_custom_command(TARGET ocaml_serde_c_shared POST_BUILD
  COMMAND "${CMAKE_COMMAND}" -E copy_if_different
    "$<TARGET_FILE:ocaml_serde_c_shared>"
    "${CMAKE_BINARY_DIR}/lib/dllocaml_serde_c.so"
  COMMENT "Staging dllocaml_serde_c.so for OCaml bytecode & ctypes"
)

# Emit all static archives into ${CMAKE_BINARY_DIR}/lib so Dune links from a single -L dir
foreach(_dep_tgt c_cdd cfs c89stringutils c_str_span)
  if(TARGET ${_dep_tgt})
    set_target_properties(${_dep_tgt} PROPERTIES
      ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib"
      LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib"
    )
  endif()
endforeach()

# Emit c_library_flags.sexp establishing ocaml-serde as canonical owner of libc_cdd.a
set(_EXTRA_SYS_LIBS "")
if(UNIX AND NOT APPLE)
  set(_EXTRA_SYS_LIBS " -lpthread -lm")
endif()
file(WRITE "${CMAKE_BINARY_DIR}/lib/c_library_flags.sexp"
  "(-L${CMAKE_BINARY_DIR}/lib -locaml_serde_c -lc_cdd -lcfs -lc89stringutils -lc_str_span${_EXTRA_SYS_LIBS})\n"
)

# Verify generated C89 stubs compile cleanly both:
# (a) in strict ISO C89 (-std=c90 -pedantic -Werror) via CDD_OCAML_STUB_STANDALONE
# (b) against OCaml 5.5's C11 <caml/*.h> runtime headers (-std=c11 -Werror)
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/src/generated/ocaml_serde_c_stubs.c")
  add_library(ocaml_serde_c_stubs_c89_check OBJECT src/generated/ocaml_serde_c_stubs.c)
  target_include_directories(ocaml_serde_c_stubs_c89_check PRIVATE
    "${CMAKE_CURRENT_SOURCE_DIR}/include"
  )
  target_compile_definitions(ocaml_serde_c_stubs_c89_check PRIVATE CDD_OCAML_STUB_STANDALONE)
  target_compile_options(ocaml_serde_c_stubs_c89_check PRIVATE ${OCAML_SERDE_C89_FLAGS})
endif()

execute_process(
  COMMAND ocamlc -where
  OUTPUT_VARIABLE OCAML_STDLIB_DIR
  OUTPUT_STRIP_TRAILING_WHITESPACE
  ERROR_QUIET
)
if(OCAML_STDLIB_DIR AND EXISTS "${OCAML_STDLIB_DIR}/caml/mlvalues.h"
   AND EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/src/generated/ocaml_serde_c_stubs.c")
  add_library(ocaml_serde_c_stubs_check OBJECT src/generated/ocaml_serde_c_stubs.c)
  target_include_directories(ocaml_serde_c_stubs_check PRIVATE
    "${CMAKE_CURRENT_SOURCE_DIR}/include"
  )
  target_include_directories(ocaml_serde_c_stubs_check SYSTEM PRIVATE
    "${OCAML_STDLIB_DIR}"
  )
  if(MSVC)
    target_compile_options(ocaml_serde_c_stubs_check PRIVATE /W4 /WX)
  else()
    target_compile_options(ocaml_serde_c_stubs_check PRIVATE
      -std=c11
      -Wall
      -Wextra
      -Werror
      -Wdeclaration-after-statement
      -Wmissing-prototypes
      -Wstrict-prototypes
      -Wold-style-definition
      -Wwrite-strings
      -Wcast-qual
      -Wshadow
    )
  endif()
endif()

# CTest C89 test suites (Phase 12)
if(OCAML_SERDE_BUILD_TESTS)
  enable_testing()
  set(OCAML_SERDE_C_TESTS
    test_c_abi_and_errors
    test_c_dom_parse_patch_schema
    test_c_case_enum_and_reflect
    test_c_sql_serde
    test_c_stubs_standalone
    test_c_oom_sweep
  )
  foreach(_t ${OCAML_SERDE_C_TESTS})
    if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/tests/c/${_t}.c")
      add_executable(${_t} "tests/c/${_t}.c")
      target_include_directories(${_t} PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/include"
        "${CMAKE_CURRENT_SOURCE_DIR}/src/c"
        "${CMAKE_CURRENT_SOURCE_DIR}/src/generated"
        "${_CDD_C_REAL}/include"
        "${_CDD_C_REAL}/src"
      )
      if(EXISTS "${_SIBLING_ROOT}/greatest")
        target_include_directories(${_t} SYSTEM PRIVATE "${_SIBLING_ROOT}/greatest")
      endif()
      target_compile_options(${_t} PRIVATE ${OCAML_SERDE_C89_FLAGS} ${OCAML_SERDE_COV_COMPILE_FLAGS})
      target_link_libraries(${_t} PRIVATE ocaml_serde_c_static ${OCAML_SERDE_COV_LINK_FLAGS})
      add_test(NAME ${_t} COMMAND ${_t})
    endif()
  endforeach()
endif()
