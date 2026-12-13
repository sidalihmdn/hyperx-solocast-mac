#!/bin/sh
# Builds SoloCast.app next to this script, then runs the self-check against the mic.
set -e
cd "$(dirname "$0")"
# Swift Build, the default from Swift 6.4, makes packages look for their resource bundles in Contents/Resources.
# The native build system, the default before it, looks at the top of SoloCast.app, where codesign refuses them,
# and then in this Mac's .build, so its app crashes on opening the panel anywhere else.
# The triple sets macOS 13 as the deployment target, as Package.swift does, so the app also launches on older systems
# than the build Mac. Swift 6.2's Swift Build ignores Package.swift for this and targets the build Mac's own version.
BUILD="swift build -c release --build-system swiftbuild --triple $(uname -m)-apple-macosx13.0"
$BUILD --product SoloCast
mkdir -p SoloCast.app/Contents/MacOS SoloCast.app/Contents/Resources
cp AppIcon.icns SoloCast.app/Contents/Resources/
BIN="$($BUILD --show-bin-path)"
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
