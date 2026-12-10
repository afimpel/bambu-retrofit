# Toolchain para compilar Bambu Studio. Sólo herramientas y -dev: el código
# y los resultados viven en el host (bind mount en /work).
# Base Debian 13 (trixie) = misma base que Parrot 7, para que el binario
# enlace contra las mismas versiones de GTK/WebKit/GStreamer del host.
ARG BASE=debian:trixie
FROM ${BASE}

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      autoconf automake build-essential ca-certificates ccache cmake curl \
      eglexternalplatform-dev extra-cmake-modules file gettext git libtool \
      locales m4 nasm ninja-build pkgconf texinfo wget yasm patchelf \
      libbz2-dev libcairo2-dev libcurl4-openssl-dev libdbus-1-dev \
      libfuse2t64 libgl1-mesa-dev libglew-dev libglu1-mesa-dev \
      libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev \
      libgtk-3-dev libmspack-dev \
      libosmesa6-dev libsecret-1-dev libssl-dev libudev-dev libunwind-dev \
      libwayland-dev libwebkit2gtk-4.1-dev libx264-dev libxkbcommon-dev \
      wayland-protocols \
 && sed -i 's/^# *en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen && locale-gen \
 && rm -rf /var/lib/apt/lists/*

ENV LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
WORKDIR /work
