if(${TARGET_CPU} STREQUAL "aarch64")
    # 1. Force generic C on Windows ARM64 (avoid ELF-only arm64/*.S directives on COFF PE)
    # 2. Guard out x86 SSE/AVX2 init block in uavs3d.c (upstream defines ENABLE_FUNCTION_X86 under _WIN32)
    # 3. Drop uavs3dec test executable block (from add_executable to EOF) so only libuavs3d.a is built
    set(uavs3d_patch_cmd PATCH_COMMAND bash -c "sed -i 's/set(UAVS3D_TARGET_CPU \"arm64\")/set(UAVS3D_TARGET_CPU \"generic\")/g' <SOURCE_DIR>/source/CMakeLists.txt && sed -i 's/#elif defined(ENABLE_FUNCTION_X86)/#elif 0/g' <SOURCE_DIR>/source/decoder/uavs3d.c && sed -i '/add_executable(uavs3dec/,\$d' <SOURCE_DIR>/CMakeLists.txt")
endif()

ExternalProject_Add(uavs3d
    GIT_REPOSITORY https://github.com/uavs3/uavs3d.git
    SOURCE_DIR ${SOURCE_LOCATION}
    GIT_CLONE_FLAGS "--filter=tree:0"
    UPDATE_COMMAND ""
    ${uavs3d_patch_cmd}
    CONFIGURE_COMMAND ${EXEC} CONF=1 cmake -H<SOURCE_DIR> -B<BINARY_DIR>
        -G Ninja
        -DCMAKE_BUILD_TYPE=Release
        -DCMAKE_TOOLCHAIN_FILE=${TOOLCHAIN_FILE}
        -DCMAKE_INSTALL_PREFIX=${MINGW_INSTALL_PREFIX}
        -DCMAKE_FIND_ROOT_PATH=${MINGW_INSTALL_PREFIX}
        -DBUILD_SHARED_LIBS=OFF
        -DCOMPILE_10BIT=ON
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5
    BUILD_COMMAND ${EXEC} ninja -C <BINARY_DIR> uavs3d
    INSTALL_COMMAND ${EXEC} cmake --install <BINARY_DIR>
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_INSTALL 1
)

force_rebuild_git(uavs3d)
cleanup(uavs3d install)