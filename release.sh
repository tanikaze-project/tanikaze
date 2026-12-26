#!/bin/bash
# Builds the packages of a release in build/release: tanikaze-VERSION-x64.zip (nanoha, nanoha-tidy,
# the headers, otoha, the property sheet for Visual Studio and the toolchain file for CMake) and
# otoha-VERSION-x64.zip (the DLL to ship with a program).
#
#   release.sh [OPTION...]   OPTION: passed to both runs of cmake
#
# Run it in Git Bash from an x64 developer prompt.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

# CMake takes gcc before cl where both are in PATH.
export CC=cl CXX=cl

cmake -G Ninja -C cmake/caches/nanoha.cmake -S nanoha/llvm -B build/nanoha \
  -DLLVM_FORCE_VC_REVISION="$(git -C nanoha rev-parse HEAD)" "$@"
cmake --build build/nanoha --target clang clang-tidy

cmake -G Ninja -S . -B build/release -DCMAKE_BUILD_TYPE=Release "$@"
cmake --build build/release
(cd build/release && cpack)
