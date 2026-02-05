cmake_minimum_required(VERSION 3.16)
project(libcap VERSION 2.77 LANGUAGES C)

# 建構選項
option(BUILD_SHARED_LIBS "Build shared library" OFF)
option(BUILD_PROGS "Build utility programs" OFF)

# Linux 檢查
if(NOT CMAKE_SYSTEM_NAME STREQUAL "Linux")
    message(FATAL_ERROR "libcap only supports Linux")
endif()

# 編譯器 flags
add_compile_definitions(
    _LARGEFILE64_SOURCE
    _FILE_OFFSET_BITS=64
)
add_compile_options(-Wall -fPIC)

add_subdirectory(libcap)

if(BUILD_PROGS)
    add_subdirectory(progs)
endif()
