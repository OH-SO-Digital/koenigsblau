#!/bin/bash
set -euo pipefail
mkdir -p "$1"
cd "$1"
fetch() {
    if [[ ! -f "$1" ]]; then curl --fail --silent --show-error --location --proto '=https' "$2" -o "$1"; fi
    printf '%s  %s\n' "$3" "$1" | shasum -a 256 -c -
}
fetch jpeg.tar.gz https://codeload.github.com/libjpeg-turbo/libjpeg-turbo/tar.gz/refs/tags/3.2.2 4472c52069c5e42ceb073ecf56cfb88c832227c7e04a6d2b53fe32cd47c7e4d9
fetch qpdf.tar.gz https://codeload.github.com/qpdf/qpdf/tar.gz/refs/tags/v12.4.4 31986cd56d18568373f89e7970d1836333c0077e1d55f8923e15181b9c3969b5
tar xzf jpeg.tar.gz
tar xzf qpdf.tar.gz
cmake -S libjpeg-turbo-3.2.2 -B jb -G Ninja -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0 -DWITH_SIMD=OFF -DENABLE_SHARED=OFF -DCMAKE_INSTALL_PREFIX="$PWD/local"
cmake --build jb --target jpeg-static -j 6
cmake -S qpdf-12.4.4 -B qb -G Ninja -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0 -DBUILD_SHARED_LIBS=OFF -DBUILD_STATIC_LIBS=ON -DREQUIRE_CRYPTO_NATIVE=ON -DUSE_IMPLICIT_CRYPTO=OFF -DDEFAULT_CRYPTO=native -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_FLAGS="-I\"$PWD/jb\" -I\"$PWD/libjpeg-turbo-3.2.2/src\""
cmake --build qb --target libqpdf -j 6

fetch Sparkle-2.11.2.tar.xz https://github.com/sparkle-project/Sparkle/releases/download/2.11.2/Sparkle-2.11.2.tar.xz 5bf1bedbee125ed4de7fa2499969976ba5bd8e2a5bd0c2e3a6ad8757178ac528
mkdir -p sparkle
tar -xf Sparkle-2.11.2.tar.xz -C sparkle Sparkle.framework LICENSE bin
codesign --verify --deep --strict sparkle/Sparkle.framework
