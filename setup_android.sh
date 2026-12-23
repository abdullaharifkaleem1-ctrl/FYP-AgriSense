#!/usr/bin/env bash
# Run once from the project folder: bash setup_android.sh
set -e
[ -d android ] || flutter create --platforms=android .
M=android/app/src/main/AndroidManifest.xml
grep -q 'android.permission.INTERNET' "$M" || \
  sed -i '0,/<manifest[^>]*>/s//&\n    <uses-permission android:name="android.permission.INTERNET"\/>/' "$M"
grep -q usesCleartextTraffic "$M" || sed -i 's/<application/<application android:usesCleartextTraffic="true"/' "$M"
flutter pub get
echo "Done. Android manifest patched."
