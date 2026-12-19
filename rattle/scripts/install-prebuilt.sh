#!/usr/bin/env bash
# Copyright 2026 Aleix Bertran Andreu
# SPDX-License-Identifier: Apache-2.0
#
# Downloads the prebuilt x86-64 Linux Rattle compiler binary from the fork's GitHub Release
# and verifies its SHA-256 checksum, avoiding the 4-6 hour from-source bootstrap.

set -euo pipefail
cd "$(dirname "$0")/.."

REPO="${RATTLE_RELEASE_REPO:-aleixbertranandreu/rattle}"
TAG="${RATTLE_RELEASE_TAG:-v0.1.0-x86_64-linux}"
EXPECTED_SHA256="f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0"

if [ "$(uname -s)" != "Linux" ] || [ "$(uname -m)" != "x86_64" ]; then
  echo "error: Rattle currently supports x86-64 Linux only." >&2
  exit 1
fi

url="https://github.com/${REPO}/releases/download/${TAG}/rattle-x86_64-linux.tar.gz"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "==> Downloading ${url}..."
curl -fL --progress-bar "$url" -o "$tmp/rattle.tar.gz"
tar -xzf "$tmp/rattle.tar.gz" -C "$tmp"

mkdir -p build
install -m 755 "$tmp/rattle" build/rattle

actual="$(sha256sum build/rattle | awk '{print $1}')"
if [ "$actual" != "$EXPECTED_SHA256" ]; then
  echo "error: SHA-256 mismatch!" >&2
  echo "  expected: $EXPECTED_SHA256" >&2
  echo "  actual:   $actual" >&2
  rm -f build/rattle
  exit 1
fi

echo "==> Verified SHA-256: $actual"
echo "==> Installed: $(pwd)/build/rattle"
