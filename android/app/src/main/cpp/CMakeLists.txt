cmake_minimum_required(VERSION 3.22)
project(zstify_engine C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Build the official zstd 1.6.0 sources as a static library.
set(ZSTD_BUILD_STATIC ON CACHE BOOL "" FORCE)
set(ZSTD_BUILD_SHARED OFF CACHE BOOL "" FORCE)
set(ZSTD_BUILD_PROGRAMS OFF CACHE BOOL "" FORCE)
set(ZSTD_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(ZSTD_BUILD_CONTRIB OFF CACHE BOOL "" FORCE)
set(ZSTD_BUILD_DICTBUILDER OFF CACHE BOOL "" FORCE)
set(ZSTD_BUILD_DEPRECATED OFF CACHE BOOL "" FORCE)
set(ZSTD_LEGACY_SUPPORT OFF CACHE BOOL "" FORCE)
set(ZSTD_MULTITHREAD_SUPPORT ON CACHE BOOL "" FORCE)

add_subdirectory(zstd/build/cmake EXCLUDE_FROM_ALL)

add_library(zstify_engine SHARED zstify_engine.cpp)
target_include_directories(zstify_engine PRIVATE zstd/lib)
target_compile_options(zstify_engine PRIVATE -O3 -fvisibility=hidden -Wall -Wextra -Wno-unused-parameter)
# Enable ARMv8 CRC32 instructions on arm64 so zstd uses hardware checksums
# (zstd only turns this on when __ARM_FEATURE_CRC32 is defined by the compiler).
if(ANDROID_ABI STREQUAL "arm64-v8a")
    target_compile_options(libzstd_static PRIVATE -march=armv8-a+crc)
    target_compile_options(zstify_engine PRIVATE -march=armv8-a+crc)
endif()
target_link_libraries(zstify_engine PRIVATE libzstd_static)
if(ANDROID)
    target_link_libraries(zstify_engine PRIVATE log)
else()
    find_package(JNI REQUIRED)
    target_include_directories(zstify_engine PRIVATE ${JNI_INCLUDE_DIRS})
endif()
