#!/usr/bin/env bash

set -e -o pipefail

MIRROR="${1%/}"
SYS_161="${2}"
INSTALL_DIR="${3}"

if [ -z "${MIRROR}" ] || [ -z "${SYS_161}" ]; then
    echo "USAGE: $0 MIRROR SYS_161_VERSION [INSTALL_DIR]" >&2
    exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "*** Downloading System/161 (${SYS_161}) ***"
(
    set -e
    cd "${TMP_DIR}"
    curl -fsSL "${MIRROR}/${SYS_161}.tar.gz" | tar -xz
)

echo '*** Building System/161 ***'
if ! (
    set -e
    cd "${TMP_DIR}/${SYS_161}"
    ./configure \
        --prefix="${INSTALL_DIR}" mipseb
    make -j"$(nproc)" 2>&1
    make install 2>&1
) > /var/log/sys161.log; then
    tail /var/log/sys161.log
    exit 1
fi
