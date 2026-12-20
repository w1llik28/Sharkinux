#!/bin/bash
set -euo pipefail
# Build only in WSL2/Linux; do not run from native PowerShell.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
command -v lb >/dev/null 2>&1 || { echo '[build] ERROR: live-build (lb) required; run inside WSL2/Linux.' >&2; exit 127; }
for tool in xorriso mksquashfs; do command -v "$tool" >/dev/null 2>&1 || { echo "[build] ERROR: required tool missing: $tool" >&2; exit 127; }; done
mkdir -p build
exec > >(tee -a build/build.log) 2>&1
log(){ printf '[build] %s\n' "$*"; }
log 'Building in WSL2/Linux. The official Debian netinst ISO is never used or modified.'
log 'SHARKINUX_DESKTOP_STACK=xfce-x11'
grep -E '^(live-task-xfce|xfce4-session|xfce4-panel|xfwm4|xfdesktop4|lightdm|plasma|kde|sddm|ibus)$' config/package-lists/sharkinux.list.chroot | tee -a build/build.log
./scripts/prepare-assets.sh
lb clean
bash ./auto/config
lb build
if [[ -f chroot/live/filesystem.manifest ]]; then
  grep -Ei '^(xfce4-session|xfce4-panel|xfwm4|xfdesktop4|lightdm|plasma-desktop|plasma-workspace|sddm|ibus)(:|[[:space:]])' chroot/live/filesystem.manifest | tee -a build/build.log || true
fi
grep -q SHARKINUX_AUTO_CONFIG_RAN build/build.log || { log 'ERROR: auto/config did not run'; exit 1; }
while IFS= read -r hook; do
  grep -Fq "SHARKINUX_HOOK_RAN: $(basename "$hook")" build/build.log || { log "ERROR: hook did not run: $hook"; exit 1; }
done < <(git ls-files 'config/hooks/normal/*.hook.chroot')
# Isolate discovered live-build artifacts from unrelated ISO files, notably netinst.
artifact=''
for candidate in sharkinux*.iso live-image-amd64.hybrid.iso; do
  [[ -f "$candidate" ]] || continue
  [[ "$candidate" == debian-13.8.0-amd64-netinst.iso ]] && continue
  artifact="$candidate"; break
done
[[ -n "$artifact" ]] || { log 'ERROR: live-build produced no expected ISO artifact.'; exit 1; }
install -m 0644 -- "$artifact" build/sharkinux-amd64.iso
size=$(stat -c '%s' build/sharkinux-amd64.iso)
(( size > 100000000 && size < 12000000000 )) || { log "ERROR: implausible ISO size $size"; exit 1; }
report=$(xorriso -indev build/sharkinux-amd64.iso -report_el_torito plain 2>&1) || { log 'ERROR: xorriso could not read ISO boot catalog.'; exit 1; }
printf '%s\n' "$report"
printf '%s\n' "$report" | grep -Eqi 'UEFI|EFI' || { log 'ERROR: EFI boot entry not found.'; exit 1; }
printf '%s\n' "$report" | grep -Eqi 'BIOS|ISOLINUX|GRUB' || { log 'ERROR: BIOS boot entry not found.'; exit 1; }
log "Verified build/sharkinux-amd64.iso ($size bytes)."
