# CMake toolchain for building for iOS on a host without Xcode. It names the tools
# that scripts/setup-ios-cross created and leaves the rest to vcpkg's own iOS
# toolchain, which is what a build on macOS uses. Tools that build systems only
# look up in the PATH, such as xcrun, are in shims.

get_filename_component(_ios_cross_repo "${CMAKE_CURRENT_LIST_DIR}/../.." ABSOLUTE)
set(_ios_cross_root "${_ios_cross_repo}/.ios-cross")

set(CMAKE_C_COMPILER "${_ios_cross_root}/bin/clang")
set(CMAKE_CXX_COMPILER "${_ios_cross_root}/bin/clang++")
set(CMAKE_OBJC_COMPILER "${CMAKE_C_COMPILER}")
set(CMAKE_OBJCXX_COMPILER "${CMAKE_CXX_COMPILER}")
set(CMAKE_ASM_COMPILER "${CMAKE_C_COMPILER}")

foreach(_tool IN ITEMS AR INSTALL_NAME_TOOL LIBTOOL LINKER NM OTOOL RANLIB STRIP)
    string(TOLOWER "${_tool}" _name)
    if(_name STREQUAL "linker")
        set(_name ld)
    endif()
    set(CMAKE_${_tool} "${_ios_cross_root}/bin/${_name}" CACHE FILEPATH "" FORCE)
endforeach()

if(NOT CMAKE_OSX_SYSROOT)
    get_filename_component(_ios_cross_sdk "${_ios_cross_root}/iPhoneOS.sdk" REALPATH)
    set(CMAKE_OSX_SYSROOT "${_ios_cross_sdk}" CACHE PATH "")
endif()

# Qt asks Xcode for its version otherwise
set(QT_NO_XCODE_MIN_VERSION_CHECK ON)

if(DEFINED ENV{VCPKG_ROOT})
    include("$ENV{VCPKG_ROOT}/scripts/toolchains/ios.cmake")
else()
    include("${_ios_cross_repo}/vcpkg/scripts/toolchains/ios.cmake")
endif()
