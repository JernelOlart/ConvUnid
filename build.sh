#!/bin/bash
# Compila ConvUnid como una aplicación nativa de macOS en build/ConvUnid.app.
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

# Intentar un binario universal (Apple Silicon + Intel). Si el SDK no
# permite compilar para las dos arquitecturas, se usa la nativa.
if build_arch arm64 "build/ConvUnid-arm64" 2>/dev/null \
   && build_arch x86_64 "build/ConvUnid-x86_64" 2>/dev/null; then
    lipo -create "build/ConvUnid-arm64" "build/ConvUnid-x86_64" -output "$BIN"
    rm -f "build/ConvUnid-arm64" "build/ConvUnid-x86_64"
    echo "Binario universal creado."
else
    rm -f "build/ConvUnid-arm64" "build/ConvUnid-x86_64"
    ARCH="$(uname -m)"
    echo "Compilando para la arquitectura nativa (${ARCH})..."
    swiftc -O -target "${ARCH}-apple-macos${MIN_OS}" \
        "${SOURCES[@]}" -framework AppKit -o "$BIN"
fi

cp Info.plist "$APP/Contents/Info.plist"
cp Resources/ConvUnid.icns "$APP/Contents/Resources/ConvUnid.icns"
cp Resources/ns21r.png "$APP/Contents/Resources/ns21r.png"
cp Resources/github-mark.svg "$APP/Contents/Resources/github-mark.svg"

# Firma ad-hoc para que macOS permita abrir la app descargada localmente.
codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true

echo "Creado: $APP"
echo "Abrir con: open \"$APP\""
