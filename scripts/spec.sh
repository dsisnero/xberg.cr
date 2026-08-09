#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
[ -d .lib ] || ./scripts/download_ffi.sh
FLAGS="-L$(pwd)/.lib -Wl,-rpath,$(pwd)/.lib"
export LD_LIBRARY_PATH="$(pwd)/.lib"
# xberg's FFI links ONNX Runtime; the release archive bundles it in lib/.
if [ "$(uname -s)" = "Linux" ]; then
  ORT_LIB="$(pwd)/.lib/xberg-ffi-linux-$(uname -m)/lib"
  [ -d "$ORT_LIB" ] && FLAGS="$FLAGS -L$ORT_LIB -Wl,-rpath,$ORT_LIB -l:libonnxruntime.so.1" && LD_LIBRARY_PATH="$LD_LIBRARY_PATH:$ORT_LIB"
fi
crystal spec --no-debug --link-flags="$FLAGS"
