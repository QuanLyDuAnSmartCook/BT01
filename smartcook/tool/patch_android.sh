#!/usr/bin/env bash
# Thêm quyền INTERNET, <queries> mở liên kết video (url_launcher) và cho phép HTTP (chỉ để dev) vào AndroidManifest.xml.
set -e
M="$(dirname "$0")/../android/app/src/main/AndroidManifest.xml"
[ -f "$M" ] || { echo "Chua co $M (hay chay flutter create truoc)."; exit 1; }
python3 - "$M" <<'PY'
import sys
p = sys.argv[1]
t = open(p, encoding="utf-8").read()
if "android.permission.INTERNET" not in t:
    t = t.replace("<application", '<uses-permission android:name="android.permission.INTERNET"/>\n    <application', 1)
if "usesCleartextTraffic" not in t:
    t = t.replace("<application", '<application android:usesCleartextTraffic="true"', 1)
if "android.intent.action.VIEW" not in t:
    q = '<queries><intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent></queries>\n    '
    t = t.replace("<application", q + "<application", 1)
open(p, "w", encoding="utf-8").write(t)
print("Da cap nhat AndroidManifest.xml")
PY
