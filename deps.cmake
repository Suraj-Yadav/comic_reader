option(DEPS_INSTALL_SYSTEM "Install system packages from deps.cmake" ON)

set(FEDORA_PACKAGES
    autoconf
    autoconf-archive
    automake
    bison
    libtool
    libX11-devel
    libXext-devel
    libXi-devel
    libXrandr-devel
    libXrender-devel
    perl-FindBin
    perl-IPC-Cmd
    perl-open
    perl-Time-Piece
)

set(UBUNTU_PACKAGES
    autoconf
    autoconf-archive
    automake
    bison
    libdbus-1-3
    libtool
    libx11-dev
    libxext-dev
    libxft-dev
    libxi-dev
    libxrandr-dev
    libxtst-dev
    pkg-config
    python3
    python3-venv
)

set(VCPKG_PACKAGES
    cpr
    "libarchive[core]"
    nlohmann-json
    tweeny
    "libvips[cplusplus,jpeg,png,webp]"
    benchmark
    gtest
    "wxwidgets[core]"
)

# Stamp: delete .deps-done in the build dir to force re-install.
if(CMAKE_BINARY_DIR)
    set(_deps_stamp ${CMAKE_BINARY_DIR}/.deps-done)
else() # script mode: cmake -P deps.cmake
    set(_deps_stamp ${CMAKE_CURRENT_BINARY_DIR}/.deps-done)
endif()
if(EXISTS ${_deps_stamp})
    return()
endif()
if(EXISTS ${_deps_stamp})
    return()
endif()

# --- system packages ---
if(DEPS_INSTALL_SYSTEM AND CMAKE_HOST_SYSTEM_NAME STREQUAL "Linux")
    file(READ /etc/os-release _os_release)
    if(_os_release MATCHES "ID=fedora")
        set(_sys_cmd dnf install -y ${FEDORA_PACKAGES})
    elseif(_os_release MATCHES "ID=(ubuntu|debian)")
        set(_sys_cmd apt-get install -y ${UBUNTU_PACKAGES})
    endif()

    if(_sys_cmd)
        execute_process(COMMAND ${_sys_cmd} RESULT_VARIABLE _r)
        if(NOT _r EQUAL 0)
            string(REPLACE ";" " " _sys_cmd_str "${_sys_cmd}")
            message(
                WARNING
                "System package install failed (not root?). "
                "Run manually, then re-run cmake:\n  sudo ${_sys_cmd_str}"
            )
        endif()
    endif()
endif()

# --- vcpkg packages ---
set(_vcpkg_args install ${VCPKG_PACKAGES} --keep-going)
if(DEFINED ENV{VCPKG_TARGET_TRIPLET})
    list(
        APPEND _vcpkg_args
        --triplet=$ENV{VCPKG_TARGET_TRIPLET}
        --host-triplet=$ENV{VCPKG_TARGET_TRIPLET}
    )
endif()
execute_process(
    COMMAND $ENV{VCPKG_INSTALLATION_ROOT}/vcpkg ${_vcpkg_args}
    RESULT_VARIABLE _r
)
if(NOT _r EQUAL 0)
    message(FATAL_ERROR "vcpkg install failed")
endif()

file(TOUCH ${_deps_stamp})
