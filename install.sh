#!/bin/sh
# hyfetch-live installer — downloads the right prebuilt binary and installs it
# to ~/.local/bin/hyfetch-live. Linux and macOS only (Windows: download the
# .exe from the releases page manually).
#
# Override the source repo with:  HYFETCH_LIVE_REPO=you/hyfetch-live sh install.sh
set -eu

REPO="${HYFETCH_LIVE_REPO:-its-diht/hyfetch-live}"
DEST="${HYFETCH_LIVE_DEST:-$HOME/.local/bin/hyfetch-live}"

os="$(uname -s)"
arch="$(uname -m)"

case "$os" in
    Linux)
        case "$arch" in
            x86_64|amd64)  target="x86_64-unknown-linux-musl" ;;
            aarch64|arm64) target="aarch64-unknown-linux-musl" ;;
            *) echo "Unsupported Linux architecture: $arch" >&2; exit 1 ;;
        esac ;;
    Darwin)
        case "$arch" in
            arm64) target="aarch64-apple-darwin" ;;
            x86_64) target="x86_64-apple-darwin" ;;
            *) echo "Unsupported macOS architecture: $arch" >&2; exit 1 ;;
        esac ;;
    *)
        echo "Unsupported OS: $os. On Windows, download the .exe from:" >&2
        echo "  https://github.com/$REPO/releases/latest" >&2
        exit 1 ;;
esac

url="https://github.com/$REPO/releases/latest/download/hyfetch-live-$target"
echo "Downloading $url"

mkdir -p "$(dirname "$DEST")"
tmp="$(mktemp)"
if command -v curl >/dev/null 2>&1; then
    curl -fSL "$url" -o "$tmp"
elif command -v wget >/dev/null 2>&1; then
    wget -O "$tmp" "$url"
else
    echo "Need curl or wget to download." >&2; exit 1
fi

chmod +x "$tmp"
mv "$tmp" "$DEST"
echo "Installed hyfetch-live to $DEST"

# Friendly checks
case ":$PATH:" in
    *":$(dirname "$DEST"):"*) ;;
    *) echo "NOTE: $(dirname "$DEST") is not on your PATH. Add it to use 'hyfetch-live' directly." ;;
esac
command -v fastfetch >/dev/null 2>&1 || \
    echo "NOTE: fastfetch is not installed. hyfetch-live needs it — install it from your package manager."

echo "Try it:  hyfetch-live --live"
