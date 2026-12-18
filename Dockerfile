FROM ubuntu:24.04 AS build
ENV DEBIAN_FRONTEND=noninteractive

# Install stuff needed by vcpkg and builder
RUN apt-get update && apt-get install -y git build-essential curl zip unzip tar wget cmake

# Install vcpkg
ENV VCPKG_INSTALLATION_ROOT=/vcpkg
ARG VCPKG_COMMIT=383f2d8161f32597e5f61ee3685283cefd5d48cd
RUN git clone https://github.com/microsoft/vcpkg.git /vcpkg && git -C $VCPKG_INSTALLATION_ROOT checkout $VCPKG_COMMIT && $VCPKG_INSTALLATION_ROOT/bootstrap-vcpkg.sh -disableMetrics

ENV VCPKG_TARGET_TRIPLET=x64-linux-release

WORKDIR /src

# Build vcpkg stuff before
COPY deps.cmake ./
RUN VCPKG_TARGET_TRIPLET=x64-linux-release cmake -P deps.cmake || true

# Cleanup for docker image
RUN rm -rf /var/lib/apt/lists/* /vcpkg/buildtrees /vcpkg/downloads /vcpkg/packages

RUN echo test

COPY . .

RUN VCPKG_TARGET_TRIPLET=$VCPKG_TARGET_TRIPLET bash ./resource/builder.sh

FROM scratch AS artifacts
COPY --from=build /src/build/Comic_Reader-x86_64.AppImage /
COPY --from=build /src/build/Comic_Reader-x86_64.AppImage.zsync /
