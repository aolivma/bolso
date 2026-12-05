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

# Regenera o ícone quando o desenho ou o próprio gerador mudarem.
ICON_SCRIPT="$ROOT/scripts/generate-app-icon.sh"
if [[ ! -f "$ROOT/Resources/AppIcon.icns" \
    || "$ROOT/Sources/Bolso/UI/PocketIcon.swift" -nt "$ROOT/Resources/AppIcon.icns" \
    || "$ICON_SCRIPT" -nt "$ROOT/Resources/AppIcon.icns" ]]; then
    "$ICON_SCRIPT"
fi
cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"

# Assinatura ad-hoc para uso local. Para distribuição, use Developer ID + notarização.
codesign --force --sign - --timestamp=none "$APP" >/dev/null 2>&1 || true

echo "App gerado em: $APP"
echo "Abra com: open \"$APP\""
