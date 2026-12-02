#!/bin/bash
# Compila ConvUnid para Apple Silicon como build/ConvUnid.app.
set -euo pipefail
cd "$(dirname "$0")"

APP="build/ConvUnid.app"
BIN="$APP/Contents/MacOS/ConvUnid"
SOURCES=(Sources/ConvUnid/*.swift)
MIN_OS="13.0"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

build_arch() {
    local arch="$1"
    local output="$2"
    swiftc -O -target "${arch}-apple-macos${MIN_OS}" \
        "${SOURCES[@]}" -framework AppKit -o "$output"
}

build_arch arm64 "$BIN"
echo "Binario ARM64 creado para Apple Silicon."

cp Info.plist "$APP/Contents/Info.plist"
cp Resources/ConvUnid.icns "$APP/Contents/Resources/ConvUnid.icns"
cp Resources/ns21r.png "$APP/Contents/Resources/ns21r.png"
cp Resources/github-mark.svg "$APP/Contents/Resources/github-mark.svg"

# Firma ad-hoc para que macOS permita abrir la app descargada localmente.
codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true

echo "Creado: $APP"
echo "Abrir con: open \"$APP\""
