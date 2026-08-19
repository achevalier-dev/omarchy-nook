#!/usr/bin/env bash
# Records the bar widget and its panel to demo/widget.gif.
#
# Needs: the plugin installed and enabled in the running shell, grim, ffmpeg,
# and a `nook` on PATH. With no Raspberry Pi around, point that at the demo
# harness in the nook repository — demo/nook-shim there — and the widget shows a
# session that the CLI itself produced rather than an empty state.
#
# The captured region is cropped to the bar strip and the panel itself, both of
# which are opaque, so nothing behind them reaches the frames. Set NOOK_REGION
# if your bar sits somewhere else.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

TARGET=io.github.achevalier-dev.nook
SHELL_PATH=${OMARCHY_SHELL:-/usr/share/omarchy/shell}
REGION=${NOOK_REGION:-1612,0 344x420}
FPS=10

command -v grim >/dev/null || { echo "grim is not installed" >&2; exit 1; }
command -v ffmpeg >/dev/null || { echo "ffmpeg is not installed" >&2; exit 1; }

panel() { qs -p "$SHELL_PATH" ipc call "$TARGET" "$1" >/dev/null 2>&1 || true; }

frames=$(mktemp -d)
n=0
shot() {
  local count=${1:-1}
  for ((i = 0; i < count; i++)); do
    grim -g "$REGION" "$frames/$(printf '%05d' $n).png"
    n=$((n + 1))
  done
}

cleanup() {
  panel close
  rm -rf "$frames"
}
trap cleanup EXIT

panel close; sleep 0.4
shot 8                       # the glyph sitting in the bar
panel open;  shot 26         # opening, then the panel with the drive attached
shot 14
panel close; shot 8

# The widget reads the CLI rather than caching, so ejecting behind its back is
# enough to show it tracking state.
nook eject >/dev/null 2>&1 || true
sleep 0.3
panel open;  shot 26         # same panel, now offering Attach instead of Eject
shot 16
panel close; shot 10

palette="$frames/palette.png"
ffmpeg -y -loglevel error -framerate "$FPS" -i "$frames/%05d.png" \
  -vf "palettegen=stats_mode=diff" "$palette"
ffmpeg -y -loglevel error -framerate "$FPS" -i "$frames/%05d.png" -i "$palette" \
  -lavfi "paletteuse=dither=bayer:bayer_scale=3" demo/widget.gif
ffmpeg -y -loglevel error -framerate "$FPS" -i "$frames/%05d.png" \
  -vf "pad=ceil(iw/2)*2:ceil(ih/2)*2" \
  -c:v libx264 -pix_fmt yuv420p -crf 20 demo/widget.mp4

echo "demo/widget.gif  $(( $(stat -c%s demo/widget.gif) / 1024 ))K, $n frames at ${FPS}fps"
echo "demo/widget.mp4  $(( $(stat -c%s demo/widget.mp4) / 1024 ))K"
