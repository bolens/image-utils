#!/usr/bin/env bash
# CI/container dependency build. Installs under the explicit prefix, never system paths.
set -euo pipefail
if [[ $# != 1 || $1 != /* ]]; then
  echo 'usage: build-imagemagick.sh ABSOLUTE_PREFIX' >&2
  exit 2
fi
prefix=$1
revision=66f4398441a0cdc08324962a98b0c472f7df0cee # ImageMagick 7.1.2-38
build_dir=$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/image-utils-build.XXXXXX")
trap 'rm -rf -- "$build_dir"' EXIT

git init "$build_dir/source"
git -C "$build_dir/source" remote add origin https://github.com/ImageMagick/ImageMagick.git
git -C "$build_dir/source" fetch --depth=1 origin "$revision"
git -C "$build_dir/source" checkout --detach FETCH_HEAD
cd -- "$build_dir/source"
./configure --prefix="$prefix" --without-perl --disable-docs --disable-openmp --disable-static --without-x
make -j"${IM_BUILD_JOBS:-$(nproc)}"
make install
install -Dm644 LICENSE "$prefix/share/licenses/ImageMagick/LICENSE"
LD_LIBRARY_PATH="$prefix/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" "$prefix/bin/magick" -version
