#!/usr/bin/env bash

set -e -o pipefail

MIRROR="${1%/}"
BINUTILS_161="${2}"
INSTALL_DIR="${3}"

export CC="gcc"
export CFLAGS=

if [ -z "${MIRROR}" ] || [ -z "${BINUTILS_161}" ]; then
    echo "USAGE: $0 MIRROR BINUTILS_161_VERSION [INSTALL_DIR]" >&2
    exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "*** Downloading binutils (${BINUTILS_161}) ***"
(
    set -e
    cd "${TMP_DIR}"
    curl -fsSL "${MIRROR}/${BINUTILS_161}.tar.gz" | tar -xz
)

echo '*** Building binutils ***'
if ! (
    set -e
    cd "${TMP_DIR}/${BINUTILS_161}"
    find . -name '*.info' -exec touch {} +
    touch "intl/plural.c"
    ./configure \
        --nfp \
        --disable-werror \
        --target=mips-harvard-os161 \
        --prefix="${INSTALL_DIR}" 2>&1
    make -j"$(nproc)" 2>&1
    make install 2>&1
) > /var/log/binutils.log; then
    tail /var/log/binutils.log
    exit 1
fi
