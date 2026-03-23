#!/bin/bash
# macOS Trackpad Diagnostic Script
# Run this on your Mac in Terminal

echo "===== macOS VERSION ====="
sw_vers

echo ""
echo "===== TRACKPAD HARDWARE INFO ====="
system_profiler SPUSBDataType 2>/dev/null | grep -A 10 -i "trackpad\|bluetooth\|magic\|apple multi"
system_profiler SPBluetoothDataType 2>/dev/null | grep -A 10 -i "trackpad\|magic"

echo ""
echo "===== TRACKPAD PREFERENCES (right-click setting) ====="
defaults read com.apple.AppleMultitouchTrackpad 2>/dev/null | grep -i "trackpadcornersecondaryclick\|trackpadrightclick\|trackpadtwofingerclick\|secondaryclick"
defaults read com.apple.driver.AppleBluetoothMultitouch.trackpad 2>/dev/null | grep -i "trackpadcornersecondaryclick\|trackpadrightclick\|trackpadtwofingerclick\|secondaryclick"

echo ""
echo "===== SYSTEM PREFERENCES / CONTROL CENTER PLIST ====="
defaults read com.apple.systempreferences 2>/dev/null | grep -i trackpad || echo "No systempreferences entry found"

echo ""
echo "===== RECENT KERNEL/HIDD ERRORS (last 1h, trackpad related) ====="
log show --last 1h --predicate 'process == "hidd" OR process == "bluetoothd" OR process == "kernel"' \
  --style compact 2>/dev/null | grep -i "trackpad\|multitouch\|rightclick\|secondary\|error\|fault" | tail -50

echo ""
echo "===== HIDD ERRORS (last 24h) ====="
log show --last 24h --predicate 'process == "hidd"' --style compact 2>/dev/null \
  | grep -i "error\|fail\|warning\|secondary\|right" | tail -30

echo ""
echo "===== BLUETOOTHD ERRORS (last 24h, if wireless trackpad) ====="
log show --last 24h --predicate 'process == "bluetoothd"' --style compact 2>/dev/null \
  | grep -i "error\|fail\|disconnect\|trackpad" | tail -30

echo ""
echo "===== CRASH REPORTS (trackpad/HID related) ====="
ls ~/Library/Logs/DiagnosticReports/ 2>/dev/null | grep -i "hidd\|bluetooth\|multitouch\|trackpad" | head -20

echo ""
echo "===== CURRENT LAUNCHD DAEMONS (HID) ====="
launchctl list | grep -i "hid\|bluetooth\|multitouch"

echo ""
echo "===== KERNEL EXTENSIONS (HID/Multitouch) ====="
kextstat 2>/dev/null | grep -i "multitouch\|trackpad\|hid\|bluetooth" || \
  kmutil showloaded 2>/dev/null | grep -i "multitouch\|trackpad\|hid\|bluetooth"

echo ""
echo "===== Done. Paste full output back. ====="
