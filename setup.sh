#!/usr/bin/env bash
# Downloads a free Hebrew font for the Watch Siddur app.
# Run this once before building with the Connect IQ SDK.
#
# Usage: bash setup.sh

set -euo pipefail

FONT_DIR="resources/fonts"
FONT_FILE="$FONT_DIR/hebrew.ttf"

if [ -f "$FONT_FILE" ]; then
    echo "Font already present: $FONT_FILE"
    exit 0
fi

echo "Downloading Alef Hebrew font (OFL 1.1)..."

# Alef is a clean Hebrew sans-serif by Hagilda, available on Google Fonts.
# The regular weight works well at the small sizes used on a watch face.
ALEF_URL="https://fonts.gstatic.com/s/alef/v21/FeVQS0BTqb2e.ttf"

if command -v curl &>/dev/null; then
    curl -fsSL "$ALEF_URL" -o "$FONT_FILE"
elif command -v wget &>/dev/null; then
    wget -q "$ALEF_URL" -O "$FONT_FILE"
else
    echo "Error: install curl or wget, then re-run this script."
    exit 1
fi

echo "Font saved to $FONT_FILE"
echo ""
echo "Next steps:"
echo "  1. Open the project in Eclipse with the Connect IQ SDK plugin, OR"
echo "  2. Use the CLI: connectiq build monkey.jungle"
echo "  3. Load the resulting .prg onto your watch via Garmin Express."
