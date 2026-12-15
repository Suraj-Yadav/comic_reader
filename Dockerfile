FROM ubuntu:24.04 AS build
ENV DEBIAN_FRONTEND=noninteractive
ENV VCPKG_INSTALLATION_ROOT=/vcpkg
ARG VCPKG_COMMIT=d07e37a8b507a250a09696253b41e1a82df0240e

RUN apt-get update && apt-get install -y build-essential wget cmake git curl zip pkg-config

# Install vcpkg
RUN git clone https://github.com/microsoft/vcpkg.git /vcpkg \
  && git -C /vcpkg checkout $VCPKG_COMMIT \
  && /vcpkg/bootstrap-vcpkg.sh -disableMetrics

# Install stuff needed by vcpkg
RUN apt-get install -y x11-xserver-utils libxi-dev libltdl-dev 
RUN apt-get install -y libxtst-dev python3-jinja2 libxrandr-dev 
RUN apt-get install -y autoconf-archive bison python3-venv
RUN apt-get install -y libdbus-1-3

# Cleanup 
RUN rm -rf /var/lib/apt/lists/*

# Release-only triplet: CI ships Release, don't build debug of every dep
RUN printf 'set(VCPKG_TARGET_ARCHITECTURE x64)\nset(VCPKG_CRT_LINKAGE dynamic)\nset(VCPKG_LIBRARY_LINKAGE static)\nset(VCPKG_CMAKE_SYSTEM_NAME Linux)\nset(VCPKG_BUILD_TYPE release)\n' \
  > /vcpkg/triplets/community/x64-linux-release.cmake

WORKDIR /src
# Build vcpkg stuff before
COPY vcpkg.json ./
RUN /vcpkg/vcpkg install \
  && rm -rf /vcpkg/buildtrees /vcpkg/downloads /vcpkg/packages

COPY . .

RUN VCPKG_TARGET_TRIPLET=x64-linux-release bash ./resource/builder.sh

FROM scratch AS artifacts
COPY --from=build /src/build/Comic_Reader-x86_64.AppImage /
COPY --from=build /src/build/Comic_Reader-x86_64.AppImage.zsync /
