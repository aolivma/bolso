#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

CONFIG="${1:-release}"
swift build -c "$CONFIG" --product Bolso

BIN_PATH="$(swift build -c "$CONFIG" --show-bin-path)"
APP="$ROOT/dist/Bolso.app"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

cp "$BIN_PATH/Bolso" "$APP/Contents/MacOS/Bolso"
cp "$ROOT/Resources/Info.plist" "$APP/Contents/Info.plist"

# Assinatura ad-hoc para uso local. Para distribuição, use Developer ID + notarização.
codesign --force --sign - --timestamp=none "$APP" >/dev/null 2>&1 || true

echo "App gerado em: $APP"
echo "Abra com: open \"$APP\""
