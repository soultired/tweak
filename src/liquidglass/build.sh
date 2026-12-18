#!/usr/bin/env bash
# Build Liquid Glass (rootless + rootful) bằng Theos. Cần THEOS có SDK iPhoneOS16.5 và toolchain.
# Kết quả: build/*.deb ở thư mục gốc dự án. Sau đó chạy scripts/update_repo.py --packages build
set -euo pipefail
: "${THEOS:?Chưa đặt THEOS}"
cd "$(dirname "$0")"
out="$(cd ../.. && pwd)/build"; mkdir -p "$out"
cp control control.bak; trap 'mv control.bak control' EXIT
for scheme in rootless rootful; do
  cp control.bak control
  if [ "$scheme" = rootful ]; then
    sed -i 's/^Package: .*/Package: aleoo.liquidglass-rootful/;s/^Architecture: .*/Architecture: iphoneos-arm/;s/^Conflicts: .*/Conflicts: aleoo.liquidglass-rootless, dylv.liquidass, dylv.blurless/' control
  fi
  [ "$scheme" = rootless ] && theos_scheme=rootless || theos_scheme=
  make clean package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME="$theos_scheme"
  cp packages/*.deb "$out/"; rm -rf packages .theos obj
done
