# The options of the released nanoha: cmake -C cmake/caches/nanoha.cmake -S nanoha/llvm (release.sh).
set(CMAKE_BUILD_TYPE Release CACHE STRING "")
set(CMAKE_MSVC_RUNTIME_LIBRARY MultiThreaded CACHE STRING "")
set(LLVM_HOST_TRIPLE x86_64-pc-windows-msvc CACHE STRING "")
set(LLVM_ENABLE_PROJECTS clang clang-tools-extra CACHE STRING "")
set(LLVM_TARGETS_TO_BUILD X86 CACHE STRING "")
set(LLVM_ENABLE_ASSERTIONS OFF CACHE BOOL "")
set(CLANG_ENABLE_STATIC_ANALYZER OFF CACHE BOOL "")
set(CLANG_TIDY_ENABLE_STATIC_ANALYZER OFF CACHE BOOL "")

# Nothing that depends on what the machine has installed.
set(LLVM_ENABLE_LIBXML2 OFF CACHE STRING "")
set(LLVM_ENABLE_ZLIB OFF CACHE STRING "")
set(LLVM_ENABLE_ZSTD OFF CACHE STRING "")

# Without these nanoha.exe has the paths of the sources and of the git remote (release.sh gives it
# the commit).
set(LLVM_USE_RELATIVE_PATHS_IN_FILES ON CACHE BOOL "")
set(LLVM_FORCE_VC_REPOSITORY https://github.com/tanikaze-project/nanoha CACHE STRING "")

set(BUG_REPORT_URL https://github.com/tanikaze-project/tanikaze/issues CACHE STRING "")

foreach(p LLVM CLANG)
  set(${p}_INCLUDE_TESTS OFF CACHE BOOL "")
  set(${p}_INCLUDE_DOCS OFF CACHE BOOL "")
endforeach()
set(LLVM_INCLUDE_BENCHMARKS OFF CACHE BOOL "")
set(LLVM_INCLUDE_EXAMPLES OFF CACHE BOOL "")
