#!/usr/bin/env bash

set -e -o pipefail

MIRROR="${1%/}"
GDB_161="${2}"
INSTALL_DIR="${3}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PATCH_FILE="${4:-${SCRIPT_DIR}/patches/110-no_extern_inline.patch}"

export CC="gcc"
export CFLAGS=
export PATH="${INSTALL_DIR}/bin:${PATH}"

if [ -z "${MIRROR}" ] || [ -z "${GDB_161}" ]; then
    echo "USAGE: $0 MIRROR GDB_161_VERSION [INSTALL_DIR] [PATCH_FILE]" >&2
    exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "*** Downloading gdb (${GDB_161}) ***"
(
    set -e
    cd "${TMP_DIR}"
    curl -fsSL "${MIRROR}/${GDB_161}.tar.gz" | tar -xz
)

echo '*** Building gdb ***'
if ! (
    set -e
    cd "${TMP_DIR}/${GDB_161}"
    patch --strip=1 < "${PATCH_FILE}"
    find . -name '*.info' -exec touch {} +
    touch "intl/plural.c"
    ./configure \
        --disable-werror \
        --target=mips-harvard-os161 \
        --prefix="${INSTALL_DIR}" 2>&1
    make -j"$(nproc)" 2>&1
    make install 2>&1
) > /var/log/gdb.log; then
    tail /var/log/gdb.log
    exit 1
fi
