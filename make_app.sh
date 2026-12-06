#!/bin/sh

# This script builds a macOS app bundle (Steam Metadata Editor.app) with
# PyInstaller. Requires a Python 3 with Tk support.

set -e

if [ "$(uname)" != "Darwin" ]; then
    echo "This script only works on macOS." >&2
    exit 1
fi

PYTHON="${PYTHON:-python3}"

if ! "$PYTHON" -c "import tkinter" 2>/dev/null; then
    echo "Your Python has no Tk support. Install it with:" >&2
    echo "    brew install python-tk" >&2
    exit 1
fi

# Build in a virtual environment so PyInstaller isn't installed globally
"$PYTHON" -m venv build/venv
build/venv/bin/pip install --quiet --upgrade pyinstaller

# Create the .icns icon from the PNG
iconset=build/steam-metadata-editor.iconset
rm -rf "$iconset"
mkdir -p "$iconset"
for size in 16 32 64 128 256; do
    sips -z $size $size steam-metadata-editor.png --out "$iconset/icon_${size}x${size}.png" >/dev/null
done
for size in 16 32 64 128; do
    double=$((size * 2))
    sips -z $double $double steam-metadata-editor.png --out "$iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$iconset" -o build/steam-metadata-editor.icns

build/venv/bin/pyinstaller \
    --noconfirm \
    --windowed \
    --name "Steam Metadata Editor" \
    --osx-bundle-identifier io.github.tralph3.Steam_Metadata_Editor \
    --icon build/steam-metadata-editor.icns \
    --add-data "src/gui/img:gui/img" \
    --paths src \
    src/main.py

echo
echo "Built: dist/Steam Metadata Editor.app"
echo "Copy it to /Applications. As the app isn't signed, right-click it and"
echo "choose Open the first time you launch it."
