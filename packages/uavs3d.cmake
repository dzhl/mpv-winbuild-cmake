if(${TARGET_CPU} STREQUAL "aarch64")
    # uavs3d arm64/*.S uses ELF-only directives (.type/.size) incompatible with Windows COFF PE;
    # patch source/CMakeLists.txt directly so toolchain CMAKE_SYSTEM_PROCESSOR cannot override it.
    set(uavs3d_patch_cmd PATCH_COMMAND sed -i "s/set(UAVS3D_TARGET_CPU \"arm64\")/set(UAVS3D_TARGET_CPU \"generic\")/g" <SOURCE_DIR>/source/CMakeLists.txt)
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
    BUILD_COMMAND ${EXEC} ninja -C <BINARY_DIR>
    INSTALL_COMMAND ${EXEC} ninja -C <BINARY_DIR> install
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
)

force_rebuild_git(uavs3d)
cleanup(uavs3d install)