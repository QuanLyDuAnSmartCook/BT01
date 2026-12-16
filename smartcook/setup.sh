#!/usr/bin/env bash
set -e
echo "=== SmartCook - Cai dat lan dau ==="
command -v flutter >/dev/null || { echo "Chua co Flutter SDK trong PATH"; exit 1; }
flutter create --platforms=android,web --project-name smartcook --org vn.edu.hutech .
flutter pub get
bash "$(dirname "$0")/tool/patch_android.sh"
echo "Xong! Mo thu muc nay bang Android Studio, chon may ao Android roi bam Run."
