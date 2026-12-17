# deps.cmake — all dependencies for comic_reader, in one place. Include from
# CMakeLists.txt before find_package calls:
# include(${CMAKE_CURRENT_SOURCE_DIR}/deps.cmake) Downstream projects get these
# automatically via add_subdirectory/FetchContent.
#
# System packages: installed without sudo (root in distrobox/Docker). On a plain
# host the install fails and a warning prints the manual command. Set
# -DDEPS_INSTALL_SYSTEM=OFF to skip system packages entirely (CI/Dockerfile).
# vcpkg is assumed available at $VCPKG_INSTALLATION_ROOT (classic mode).

option(DEPS_INSTALL_SYSTEM "Install system packages from deps.cmake" ON)

set(FEDORA_PACKAGES
    # gcc-c++
    # cmake
    # ninja-build
    # pkgconf-pkg-config
    # git
    # curl
    # unzip
    # gtk3-devel
    # glib2-devel
    # pango-devel
    # cairo-devel
    # gdk-pixbuf2-devel
    # atk-devel
    # mesa-libGL-devel
    # libX11-devel
    # wayland-devel
    # libxkbcommon-devel
    # expat-devel
    # zlib-devel
    # libpng-devel
    # libjpeg-turbo-devel
    # fontconfig-devel
    # freetype-devel
    # perl-FindBin
    # perl-IPC-Cmd
    # perl-open
    # perl-Time-Piece
    # perl-Digest-SHA
    # autoconf
    # automake
    # autoconf-archive
    # libtool
    # gettext
    # bison
    # nasm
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
      message(WARNING "System package install failed (not root?). "
                      "Run manually, then re-run cmake:\n  sudo ${_sys_cmd_str}"
      )
    endif()
  endif()
endif()

# --- vcpkg packages ---
set(_vcpkg_args install ${VCPKG_PACKAGES})
if(DEFINED ENV{VCPKG_TARGET_TRIPLET})
  list(APPEND _vcpkg_args --triplet=$ENV{VCPKG_TARGET_TRIPLET}
       --host-triplet=$ENV{VCPKG_TARGET_TRIPLET}
  )
endif()
execute_process(
  COMMAND $ENV{VCPKG_INSTALLATION_ROOT}/vcpkg ${_vcpkg_args} RESULT_VARIABLE _r
)
if(NOT _r EQUAL 0)
  message(FATAL_ERROR "vcpkg install failed")
endif()

file(TOUCH ${_deps_stamp})
