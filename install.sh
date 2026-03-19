#!/bin/bash
# Swap Backquote (0x35) and IntlBackslash (0x64) at the HID level.
# Fixes Corsair K70 RGB MK.2 ISO keycap mismatch on macOS with GBPC layout.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/ajorpheus/corsair-gbpc-keyfix/main/install.sh | bash
#   # or
#   ./install.sh            # install
#   ./install.sh --uninstall # remove
set -e

LABEL="com.az.corsair-gbpc-keyfix"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
HIDUTIL_JSON='{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x700000035,"HIDKeyboardModifierMappingDst":0x700000064},{"HIDKeyboardModifierMappingSrc":0x700000064,"HIDKeyboardModifierMappingDst":0x700000035}]}'

uninstall() {
    echo "Uninstalling..."
    launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
    rm -f "$PLIST"
    hidutil property --set '{"UserKeyMapping":[]}'
    echo "Done. Key remap cleared, plist removed."
}

install() {
    echo "Installing Corsair GBPC key fix..."
    echo "  Swapping Backquote <-> IntlBackslash at HID level"

    mkdir -p "$HOME/Library/LaunchAgents"

    cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>$LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/hidutil</string>
    <string>property</string>
    <string>--set</string>
    <string>$HIDUTIL_JSON</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
</dict>
</plist>
EOF

    # Load agent (unload first if already present)
    launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
    launchctl bootstrap "gui/$(id -u)" "$PLIST"

    # Apply immediately
    hidutil property --set "$HIDUTIL_JSON" > /dev/null

    echo "  -> Plist installed: $PLIST"
    echo "  -> Key remap active (persists across reboots)"
    echo ""
    echo "To verify: hidutil property --get UserKeyMapping"
    echo "To remove: curl -fsSL https://raw.githubusercontent.com/ajorpheus/corsair-gbpc-keyfix/main/install.sh | bash -s -- --uninstall"
}

if [ "${1:-}" = "--uninstall" ]; then
    uninstall
else
    install
fi
