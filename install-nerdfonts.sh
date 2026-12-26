#!/usr/bin/env bash
set -euo pipefail

FONT_NAME="${1:-NerdFontsSymbolsOnly}"  # Default: icons only, as fallback for the system font
INSTALL_USER_DIR="${HOME}/.local/share/fonts"  # Linux default
MAC_DIR="${HOME}/Library/Fonts"
TMPDIR="$(mktemp -d)"
GH_API="https://api.github.com/repos/ryanoasis/nerd-fonts/releases/latest"

cleanup() {
  rm -rf "$TMPDIR"
}
trap cleanup EXIT

echo "Looking up latest Nerd Fonts release..."
release_json="$(curl -fsSL "$GH_API")"

if [[ -z "$release_json" ]]; then
  echo "Failed to fetch release info." >&2
  exit 1
fi

# Find asset download URL matching the font name (zip archives are named like Hack.zip or Hack.zip)
asset_url="$(echo "$release_json" | grep -Eo "https://[^\"]+/${FONT_NAME}\.zip" | head -n1 || true)"

if [[ -z "$asset_url" ]]; then
  echo "Could not find a release asset for font '${FONT_NAME}'. Available example fonts: Hack, JetBrainsMono, FiraCode, DejaVuSansMono, SourceCodePro" >&2
  exit 1
fi

echo "Found asset: $asset_url"
cd "$TMPDIR"
echo "Downloading..."
curl -fSL -o "${FONT_NAME}.zip" "$asset_url"

echo "Extracting..."
unzip -q "${FONT_NAME}.zip" -d "${TMPDIR}/${FONT_NAME}"

# Choose install dir
if [[ "$(uname)" == "Darwin" ]]; then
  DEST="${MAC_DIR}"
else
  DEST="${INSTALL_USER_DIR}"
fi

mkdir -p "${DEST}"
echo "Installing font files to ${DEST} ..."

shopt -s nullglob
installed=0
for f in "${TMPDIR}/${FONT_NAME}"/*.{ttf,otf}; do
  cp -v "$f" "${DEST}/"
  installed=$((installed + 1))
done
shopt -u nullglob

if [[ $installed -eq 0 ]]; then
  echo "No .ttf or .otf files found in the archive. Listing contents:"
  ls -la "${TMPDIR}/${FONT_NAME}"
  exit 1
fi

# Update font cache on Linux
if [[ "$(uname)" != "Darwin" ]]; then
  if command -v fc-cache >/dev/null 2>&1; then
    echo "Updating font cache..."
    fc-cache -f "${DEST}" >/dev/null 2>&1 || fc-cache -f >/dev/null 2>&1
  fi
fi

# Let fontconfig take missing icons from the symbols font, not from e.g. FontAwesome
if [[ "$(uname)" != "Darwin" && "$FONT_NAME" == "NerdFontsSymbolsOnly" ]]; then
  CONF="${HOME}/.config/fontconfig/conf.d/50-nerd-symbols.conf"
  mkdir -p "$(dirname "$CONF")"
  cat > "$CONF" <<'XML'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<fontconfig>
  <!-- Take icons missing from the monospace font from the Nerd Fonts symbols font -->
  <alias binding="same">
    <family>DejaVu Sans Mono</family>
    <accept><family>Symbols Nerd Font Mono</family></accept>
  </alias>
</fontconfig>
XML
  echo "Wrote fallback rule to ${CONF}"
fi

echo "Installed ${installed} font files for '${FONT_NAME}'."
echo "Done."
