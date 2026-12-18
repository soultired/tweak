#!/usr/bin/env bash
# Build DoiTenMay (rootless + rootful) bằng Theos. Cần: THEOS trỏ tới thư mục Theos (có SDK iPhoneOS16.5 và toolchain).
# Kết quả: build/*.deb ở thư mục gốc dự án. Sau đó chạy scripts/update_repo.py --packages build
set -euo pipefail
: "${THEOS:?Chưa đặt THEOS}"
cd "$(dirname "$0")"
out="$(cd ../.. && pwd)/build"; mkdir -p "$out"
cp control control.bak; trap 'mv control.bak control' EXIT
for scheme in rootless rootful; do
  cp control.bak control
  if [ "$scheme" = rootful ]; then
    sed -i 's/^Package: .*/Package: aleoo.doitenmay-rootful/;s/^Architecture: .*/Architecture: iphoneos-arm/;s/^Conflicts: .*/Conflicts: aleoo.doitenmay-rootless, local.rajok.doitenmay-rootless, local.rajok.doitenmay-rootful, com.bo.doitenmay/' control
  fi
  # Theos: rootless dùng "rootless", rootful để trống
  [ "$scheme" = rootless ] && theos_scheme=rootless || theos_scheme=
  make clean package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME="$theos_scheme"
  cp packages/*.deb "$out/"; rm -rf packages .theos obj
done
