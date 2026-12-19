#!/usr/bin/env bash
set -euo pipefail
log(){ printf '[assets] %s\n' "$*"; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; LOGO="$ROOT/assets/logo-shark.png"; OUT="$ROOT/config/includes.chroot/usr/share/sharkinux"
mkdir -p "$OUT/icons" "$OUT/wallpapers" "$ROOT/config/includes.chroot/usr/share/plymouth/themes/sharkinux"
if [[ ! -s "$LOGO" ]]; then log "Missing $LOGO; writing SVG fallback assets only."; else
  if command -v convert >/dev/null 2>&1; then for n in 16 24 32 48 64 128 256 512; do convert "$LOGO" -thumbnail "${n}x${n}" "$OUT/icons/sharkinux-${n}.png" || { log "ImageMagick failed at ${n}px"; exit 1; }; done
  elif command -v magick >/dev/null 2>&1; then for n in 16 24 32 48 64 128 256 512; do magick "$LOGO" -thumbnail "${n}x${n}" "$OUT/icons/sharkinux-${n}.png" || { log "ImageMagick failed"; exit 1; }; done
  else log 'ImageMagick unavailable; preserving source logo without raster resizing.'; install -m 0644 "$LOGO" "$OUT/icons/sharkinux-source.png"; fi
fi
cat > "$OUT/wallpapers/sharkinux-dark.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080"><defs><linearGradient id="g" x2="1" y2="1"><stop stop-color="#071b35"/><stop offset="1" stop-color="#123d67"/></linearGradient></defs><rect width="1920" height="1080" fill="url(#g)"/><circle cx="1500" cy="200" r="440" fill="#168bd2" opacity=".14"/><path d="M0 820Q550 620 1100 820T2200 720V1100H0" fill="#050d19" opacity=".35"/></svg>
SVG
cat > "$OUT/wallpapers/sharkinux-light.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080"><defs><linearGradient id="g" x2="1" y2="1"><stop stop-color="#dceeff"/><stop offset="1" stop-color="#f5f9ff"/></linearGradient></defs><rect width="1920" height="1080" fill="url(#g)"/><circle cx="1500" cy="200" r="440" fill="#168bd2" opacity=".16"/><path d="M0 820Q550 620 1100 820T2200 720V1100H0" fill="#7bb5df" opacity=".22"/></svg>
SVG
install -m 0644 "$OUT/wallpapers/sharkinux-dark.svg" "$ROOT/config/includes.chroot/usr/share/plymouth/themes/sharkinux/watermark.svg"
log 'Asset pipeline complete.'
