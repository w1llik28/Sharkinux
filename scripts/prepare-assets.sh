#!/bin/bash
set -euo pipefail
log(){ printf '[assets] %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INC="$ROOT/config/includes.chroot"
LOGO="$ROOT/assets/logo-shark.png"
WALL="$ROOT/assets/wallpaper-dark.jpg"
[[ -s "$LOGO" && -s "$WALL" ]] || { log 'Required logo-shark.png and wallpaper-dark.jpg missing'; exit 1; }
install -D -m 0644 "$WALL" "$INC/usr/share/sharkinux/wallpapers/wallpaper-dark.jpg"
install -D -m 0644 "$LOGO" "$INC/usr/share/sharkinux/logo-shark.png"
for n in 16 24 32 48 64 128 256 512; do
  install -d "$INC/usr/share/icons/hicolor/${n}x${n}/apps"
  if command -v magick >/dev/null 2>&1; then magick "$LOGO" -thumbnail "${n}x${n}" "$INC/usr/share/icons/hicolor/${n}x${n}/apps/sharkinux.png"
  elif command -v convert >/dev/null 2>&1; then convert "$LOGO" -thumbnail "${n}x${n}" "$INC/usr/share/icons/hicolor/${n}x${n}/apps/sharkinux.png"
  else install -m 0644 "$LOGO" "$INC/usr/share/icons/hicolor/${n}x${n}/apps/sharkinux.png"; fi
done
install -D -m 0644 "$LOGO" "$INC/usr/share/plymouth/themes/sharkinux/logo.png"
install -D -m 0644 "$LOGO" "$INC/usr/share/grub/themes/sharkinux/logo.png"
install -D -m 0644 "$LOGO" "$INC/usr/share/syslinux/splash.png"
log 'Sharkinux logo, wallpaper, icon sizes, and boot artwork prepared.'
