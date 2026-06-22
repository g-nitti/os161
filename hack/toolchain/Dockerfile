
ARG MIRROR="http://www.os161.org/download/"

ARG BINUTILS_161="binutils-2.24+os161-2.1"
ARG GCC_161="gcc-4.8.3+os161-2.1"
ARG GDB_161="gdb-7.8+os161-2.1"

ARG SYS_161="sys161-2.0.8"

ARG INSTALL_DIR="/usr/local/os161"

# ------------------------------------------------------
# OS/161 base and toolchain build container
# ------------------------------------------------------

FROM ubuntu:20.04

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG MIRROR
ARG BINUTILS_161
ARG GCC_161
ARG GDB_161
ARG SYS_161
ARG INSTALL_DIR

ENV PATH="${INSTALL_DIR}/bin:${PATH}"

WORKDIR /build

# Install dependencies and clean up
RUN apt-get --yes update && \
    apt-get install --yes --no-install-recommends \
        bmake \
        build-essential \
        curl \
        libgmp-dev \
        libmpc-dev \
        libmpfr-dev \
        libncurses-dev \
        sudo && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Build toolchain
COPY build-*.sh ./
COPY patches ./patches

RUN ./build-binutils.sh "${MIRROR}" "${BINUTILS_161}" "${INSTALL_DIR}" && \
    ./build-gcc.sh "${MIRROR}" "${GCC_161}" "${INSTALL_DIR}" && \
    ./build-gdb.sh "${MIRROR}" "${GDB_161}" "${INSTALL_DIR}" && \
    ./build-sys161.sh "${MIRROR}" "${SYS_161}" "${INSTALL_DIR}"

CMD ["/bin/bash"]
