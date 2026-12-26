# Tanikaze

Tanikaze is a project to develop a data-parallel C++ extension toolchain for Windows.

- [nanoha](https://github.com/tanikaze-project/nanoha): the compiler, based on LLVM/Clang
- [otoha](https://github.com/tanikaze-project/otoha): the runtime and the libraries
- [aoarashi](https://github.com/tanikaze-project/aoarashi): a header-only library for floating-point arithmetic beyond the precision of `float` and `double`

The README of each component describes it in detail.

## Getting started

Download `tanikaze-VERSION-x64.zip` from the [releases](https://github.com/tanikaze-project/tanikaze/releases), extract it and add its `bin` folder to `PATH`.

```cpp
#include <amp.h>
#include <cstdio>
#include <vector>

int main() {
  constexpr int n = 512;
  std::vector<float> a(n * n, 1.0f), b(n * n, 2.0f), c(n * n);
  concurrency::array_view<const float, 2> av(n, n, a), bv(n, n, b);
  concurrency::array_view<float, 2> cv(n, n, c);
  cv.discard_data();
  concurrency::parallel_for_each(cv.extent, [=](concurrency::index<2> i) restrict(amp) {
    float sum = 0;
    for (int k = 0; k < n; ++k)
      sum += av(i[0], k) * bv(k, i[1]);
    cv[i] = sum;
  });
  cv.synchronize();
  std::printf("%g\n", c[0]); // 1024
}
```

```bat
nanoha /EHsc /O2 main.cpp
main
```

## Visual Studio

Open View > Other Windows > Property Manager, right-click the project, choose Add Existing Property Sheet and select `msbuild\nanoha.props` in the extracted folder.
The project is then compiled with nanoha, for x64 only, and the otoha runtime DLL is copied next to the program.

### Known limitations

- The editor of Visual Studio 2026 shows errors in C++ AMP code although the code builds.

## CMake

Run in an x64 developer prompt, with `C:\tanikaze` as the extracted folder:

```bat
cmake -G Ninja -S . -B build --toolchain C:\tanikaze\cmake\nanoha.cmake
cmake --build build
```

The Visual Studio generators of CMake do not work with nanoha.

## Distributing a program

Ship the otoha runtime DLL next to the program.
`otoha-VERSION-x64.zip` of the same release holds the DLL and its license.

## Building

This needs CMake 3.29 or later, Ninja, Python 3 and Git for Windows.
Run in Git Bash started from an x64 developer prompt:

```sh
git submodule update --init --recursive
./release.sh
```

This makes the two zip files in `build/release`.

## License

MIT (`LICENSE`).
nanoha is under the Apache License v2.0 with LLVM Exceptions, otoha and aoarashi are under the MIT License.
The `licenses` folder of `tanikaze-VERSION-x64.zip` holds their licenses and those of the code they took from.
