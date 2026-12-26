cmake_minimum_required(VERSION 3.29)
project(tanikaze VERSION 0.0.1 LANGUAGES C CXX)

set(OTOHA_PRODUCT_VERSION ${PROJECT_VERSION})
execute_process(COMMAND git rev-parse --verify --short=12 HEAD
                WORKING_DIRECTORY ${PROJECT_SOURCE_DIR}/otoha
                OUTPUT_VARIABLE OTOHA_COMMIT OUTPUT_STRIP_TRAILING_WHITESPACE ERROR_QUIET)
add_subdirectory(otoha)
get_target_property(OTOHA_NAME otoha RUNTIME_OUTPUT_NAME)

# Two packages: sdk, to develop with, and runtime, the DLL to ship with a program.
include(nanoha/cmake/Modules/LLVMVersion.cmake)
set(_clang lib/clang/${LLVM_VERSION_MAJOR})
set(_nanoha ${PROJECT_SOURCE_DIR}/build/nanoha)
install(PROGRAMS ${_nanoha}/bin/clang.exe DESTINATION bin RENAME nanoha.exe COMPONENT sdk)
install(PROGRAMS ${_nanoha}/bin/clang-tidy.exe DESTINATION bin RENAME nanoha-tidy.exe COMPONENT sdk)
# nanoha finds the headers and otoha.lib here without options, and before the <amp.h> of Visual Studio 2022.
install(DIRECTORY ${_nanoha}/${_clang}/include/ otoha/include/ otoha/aoarashi/include/
        DESTINATION ${_clang}/include COMPONENT sdk)
install(TARGETS otoha
        RUNTIME DESTINATION bin COMPONENT sdk
        ARCHIVE DESTINATION ${_clang}/lib/windows COMPONENT sdk)
configure_file(msbuild/nanoha.props.in nanoha.props @ONLY NEWLINE_STYLE CRLF)
install(FILES ${PROJECT_BINARY_DIR}/nanoha.props DESTINATION msbuild COMPONENT sdk)
configure_file(cmake/nanoha.cmake.in nanoha.cmake @ONLY)
install(FILES ${PROJECT_BINARY_DIR}/nanoha.cmake DESTINATION cmake COMPONENT sdk)
install(FILES LICENSE DESTINATION . COMPONENT sdk)
foreach(_license
    "nanoha/LICENSE.TXT nanoha.txt"
    "nanoha/clang-tools-extra/clang-tidy/cert/LICENSE.TXT nanoha-tidy-cert.txt"
    "nanoha/llvm/lib/Support/COPYRIGHT.regex nanoha-regex.txt"
    "nanoha/llvm/lib/Support/BLAKE3/LICENSE nanoha-BLAKE3.txt"
    "nanoha/llvm/lib/DXBC/ThirdParty/LICENSE.DirectX-Headers nanoha-DirectX-Headers.txt"
    "otoha/LICENSE otoha.txt"
    "otoha/LICENSES/musl.LICENSE otoha-musl.txt"
    "otoha/aoarashi/LICENSE aoarashi.txt"
    "otoha/aoarashi/LICENSES/MultiFloats.jl.LICENSE aoarashi-MultiFloats.jl.txt")
  separate_arguments(_license)
  list(GET _license 0 _from)
  list(GET _license 1 _to)
  install(FILES ${_from} DESTINATION licenses RENAME ${_to} COMPONENT sdk)
endforeach()

install(TARGETS otoha RUNTIME DESTINATION . COMPONENT runtime)
install(FILES otoha/LICENSE DESTINATION . COMPONENT runtime)

set(CPACK_GENERATOR ZIP)
set(CPACK_ARCHIVE_COMPONENT_INSTALL ON)
set(CPACK_COMPONENTS_ALL sdk runtime)
set(CPACK_COMPONENTS_GROUPING IGNORE)
set(CPACK_ARCHIVE_SDK_FILE_NAME tanikaze-${PROJECT_VERSION}-x64)
set(CPACK_ARCHIVE_RUNTIME_FILE_NAME otoha-${PROJECT_VERSION}-x64)
set(CPACK_PACKAGE_CHECKSUM SHA256)
include(CPack)
