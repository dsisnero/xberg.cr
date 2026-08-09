#!/usr/bin/env bash
# Fetch the prebuilt xberg-ffi shared library from the upstream GitHub release
# and stage it into .lib/ for crystal linking. Mirrors the Go download_ffi tool.
set -euo pipefail

VERSION="${XBERG_FFI_VERSION:-1.0.14}"
REPO="${XBERG_FFI_REPO:-xberg-io/xberg}"
LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/.lib"
mkdir -p "$LIB_DIR"

detect_asset() {
  case "$(uname -s)-$(uname -m)" in
    Linux-x86_64)  echo "xberg-ffi-linux-x86_64.tar.gz" ;;
    Linux-aarch64) echo "xberg-ffi-linux-aarch64.tar.gz" ;;
    Darwin-arm64)  echo "xberg-ffi-macos-arm64.tar.gz" ;;
    Darwin-x86_64) echo "xberg-ffi-macos-x86_64.tar.gz" ;;
    MINGW*|MSYS*|CYGWIN*) echo "xberg-ffi-windows-x86_64.tar.gz" ;;
    *) echo "unsupported platform: $(uname -s)-$(uname -m)" >&2; exit 1 ;;
  esac
}

ASSET="$(detect_asset)"
URL="https://github.com/${REPO}/releases/download/v${VERSION}/${ASSET}"
echo "Downloading ${ASSET} from ${REPO}..."
curl -fL --retry 3 -o "${LIB_DIR}/${ASSET}" "$URL"
tar -xzf "${LIB_DIR}/${ASSET}" -C "${LIB_DIR}"
rm -f "${LIB_DIR}/${ASSET}"
find "${LIB_DIR}" -type f \( -name "libxberg_ffi.so" -o -name "libxberg_ffi.dylib" -o -name "xberg_ffi.dll" \) -exec cp {} "${LIB_DIR}/" \;
echo "xberg-ffi staged at ${LIB_DIR}"

# xberg's FFI links ONNX Runtime (for embedding backends). Fetch a matching
# build so the shard is self-contained on linux x86_64.
ORT_VERSION="${XBERG_ORT_VERSION:-1.24.2}"
if [ "$(uname -s)" = "Linux" ] && [ "$(uname -m)" = "x86_64" ]; then
  ORT_ASSET="onnxruntime-linux-x64-${ORT_VERSION}.tgz"
  ORT_URL="https://github.com/microsoft/onnxruntime/releases/download/v${ORT_VERSION}/${ORT_ASSET}"
  echo "Downloading ${ORT_ASSET} from onnxruntime..."
  curl -fL --retry 3 -o "${LIB_DIR}/${ORT_ASSET}" "$ORT_URL" || { echo "onnxruntime download failed (optional dep)"; rm -f "${LIB_DIR}/${ORT_ASSET}"; }
  tar -xzf "${LIB_DIR}/${ORT_ASSET}" -C "${LIB_DIR}" 2>/dev/null || true
  rm -f "${LIB_DIR}/${ORT_ASSET}"
fi
