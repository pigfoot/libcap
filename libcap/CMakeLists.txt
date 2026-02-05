# libcap 靜態庫建構

# =============================================================================
# 步驟 1: 生成 cap_names.list.h
# 從 include/uapi/linux/capability.h 提取 CAP_* 定義
# =============================================================================
set(CAP_NAMES_LIST_H ${CMAKE_CURRENT_BINARY_DIR}/cap_names.list.h)
set(CAPABILITY_H ${CMAKE_CURRENT_SOURCE_DIR}/include/uapi/linux/capability.h)

add_custom_command(
    OUTPUT ${CAP_NAMES_LIST_H}
    COMMAND ${CMAKE_COMMAND}
        -DINPUT_FILE=${CAPABILITY_H}
        -DOUTPUT_FILE=${CAP_NAMES_LIST_H}
        -P ${CMAKE_CURRENT_SOURCE_DIR}/../cmake/gen_cap_names_list.cmake
    DEPENDS ${CAPABILITY_H}
            ${CMAKE_CURRENT_SOURCE_DIR}/../cmake/gen_cap_names_list.cmake
    COMMENT "Generating cap_names.list.h"
)

# =============================================================================
# 步驟 2: 建構 _makenames 工具
# =============================================================================
add_executable(_makenames _makenames.c)
target_include_directories(_makenames PRIVATE
    ${CMAKE_CURRENT_BINARY_DIR}
    ${CMAKE_CURRENT_SOURCE_DIR}/include/uapi
)

# 確保 cap_names.list.h 在編譯 _makenames.c 之前生成
add_custom_target(cap_names_list_h DEPENDS ${CAP_NAMES_LIST_H})
add_dependencies(_makenames cap_names_list_h)

# =============================================================================
# 步驟 3: 生成 cap_names.h
# 執行 _makenames 工具生成最終的 cap_names.h
# =============================================================================
set(CAP_NAMES_H ${CMAKE_CURRENT_BINARY_DIR}/cap_names.h)

add_custom_command(
    OUTPUT ${CAP_NAMES_H}
    COMMAND $<TARGET_FILE:_makenames> > ${CAP_NAMES_H}
    DEPENDS _makenames
    COMMENT "Generating cap_names.h"
)

# =============================================================================
# 步驟 4: 建構 libcap 靜態庫
# =============================================================================
set(LIBCAP_SOURCES
    cap_alloc.c
    cap_proc.c
    cap_extint.c
    cap_flag.c
    cap_text.c
    cap_file.c
    cap_syscalls.c
)

add_library(cap STATIC ${LIBCAP_SOURCES})

# 設定 include 路徑
target_include_directories(cap
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
        $<INSTALL_INTERFACE:include>
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}
        ${CMAKE_CURRENT_SOURCE_DIR}/include/uapi
        ${CMAKE_CURRENT_BINARY_DIR}
)

# 確保 cap_names.h 在編譯 libcap 之前生成
add_custom_target(cap_names_h DEPENDS ${CAP_NAMES_H})
add_dependencies(cap cap_names_h)

# 設定輸出名稱
set_target_properties(cap PROPERTIES
    OUTPUT_NAME cap
    ARCHIVE_OUTPUT_NAME cap
)

# =============================================================================
# 步驟 5: 安裝規則
# =============================================================================
include(GNUInstallDirs)

# 安裝靜態庫
install(TARGETS cap
    EXPORT libcap-targets
    ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
)

# 安裝標頭檔
install(FILES
    ${CMAKE_CURRENT_SOURCE_DIR}/include/sys/capability.h
    DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/sys
)

# 安裝 CMake config 檔案
install(EXPORT libcap-targets
    FILE libcap-targets.cmake
    NAMESPACE libcap::
    DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/libcap
)

# 建立 libcap-config.cmake
include(CMakePackageConfigHelpers)
configure_package_config_file(
    ${CMAKE_CURRENT_SOURCE_DIR}/../cmake/libcap-config.cmake.in
    ${CMAKE_CURRENT_BINARY_DIR}/libcap-config.cmake
    INSTALL_DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/libcap
)

write_basic_package_version_file(
    ${CMAKE_CURRENT_BINARY_DIR}/libcap-config-version.cmake
    VERSION ${PROJECT_VERSION}
    COMPATIBILITY SameMajorVersion
)

install(FILES
    ${CMAKE_CURRENT_BINARY_DIR}/libcap-config.cmake
    ${CMAKE_CURRENT_BINARY_DIR}/libcap-config-version.cmake
    DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/libcap
)
