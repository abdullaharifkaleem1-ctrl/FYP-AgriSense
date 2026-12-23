#!/usr/bin/env bash
# Run once after `flutter create --platforms=ios .` (needs macOS).
set -e
P=ios/Runner/Info.plist
/usr/libexec/PlistBuddy -c "Add :CADisableMinimumFrameDurationOnPhone bool true" "$P" 2>/dev/null \
  || /usr/libexec/PlistBuddy -c "Set :CADisableMinimumFrameDurationOnPhone true" "$P"
echo "ProMotion 120 Hz enabled in $P"
