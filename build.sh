#!/bin/sh
# Builds SoloCast.app next to this script, then runs the self-check against the mic.
set -e
cd "$(dirname "$0")"
# Package.swift sets macOS 13 as the deployment target, so the app also launches on older systems than the build Mac.
swift build -c release --product SoloCast
mkdir -p SoloCast.app/Contents/MacOS SoloCast.app/Contents/Resources
cp AppIcon.icns SoloCast.app/Contents/Resources/
BIN="$(swift build -c release --show-bin-path)"
cp "$BIN/SoloCast" SoloCast.app/Contents/MacOS/SoloCast
# Packages' resource bundles (KeyboardShortcuts' localized strings); the app crashes on opening the panel without them.
for bundle in "$BIN"/*.bundle; do
    [ -e "$bundle" ] || continue
    rm -rf "SoloCast.app/Contents/Resources/$(basename "$bundle")"
    cp -R "$bundle" SoloCast.app/Contents/Resources/
done
cat > SoloCast.app/Contents/Info.plist <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>SoloCast</string>
<key>CFBundleIdentifier</key><string>local.solocast</string>
<key>CFBundleName</key><string>SoloCast</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundleShortVersionString</key><string>1.1</string>
<key>LSUIElement</key><true/>
<key>NSMicrophoneUsageDescription</key><string>SoloCast reads the microphone to show levels and apply the gate, EQ and compressor.</string>
</dict></plist>
EOF
# Signed so macOS can remember the microphone permission for this build.
codesign --force --sign - SoloCast.app
SoloCast.app/Contents/MacOS/SoloCast --check
