#!/usr/bin/env bash

set -e -o pipefail

MIRROR="${1%/}"
GCC_161="${2}"
INSTALL_DIR="${3}"

export CC="gcc"
export CFLAGS=
export PATH="${INSTALL_DIR}/bin:${PATH}"

if [ -z "${MIRROR}" ] || [ -z "${GCC_161}" ]; then
    echo "USAGE: $0 MIRROR GCC_161_VERSION [INSTALL_DIR]" >&2
    exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "*** Downloading gcc (${GCC_161}) ***"
(
    set -e
    cd "${TMP_DIR}"
    curl -fsSL "${MIRROR}/${GCC_161}.tar.gz" | tar -xz
)

echo '*** Building gcc ***'
if ! (
    set -e
    find "${TMP_DIR}/${GCC_161}" -name '*.info' -exec touch {} +
    touch "${TMP_DIR}/${GCC_161}/intl/plural.c"
    mkdir -p "${TMP_DIR}/buildgcc"
    cd "${TMP_DIR}/buildgcc"
    "${TMP_DIR}/${GCC_161}/configure" \
        --enable-languages=c,lto \
        --nfp \
        --disable-shared \
        --disable-threads \
        --disable-libmudflap \
        --disable-libssp \
        --disable-libstdcxx \
        --disable-nls \
        --target=mips-harvard-os161 \
        --prefix="${INSTALL_DIR}/" 2>&1
    make -j"$(nproc)" 2>&1
    make install 2>&1
) > /var/log/gcc.log; then
    tail /var/log/gcc.log
    exit 1
fi
