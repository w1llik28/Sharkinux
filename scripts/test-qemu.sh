#!/bin/bash
set -euo pipefail
log(){ printf '[qemu] %s\n' "$*"; }
iso="${1:-build/sharkinux-amd64.iso}"
[[ -f "$iso" ]] || { log "ISO not found: $iso"; exit 2; }
command -v qemu-system-x86_64 >/dev/null 2>&1 || { log 'qemu-system-x86_64 required'; exit 127; }
args=(-m 4096 -smp 4 -cdrom "$iso" -boot d -serial stdio)
if [[ -e /dev/kvm && -r /dev/kvm && -w /dev/kvm ]]; then args+=(-enable-kvm); log 'KVM acceleration enabled.'; else log 'KVM unavailable; software emulation selected.'; fi
ovmf_code=''; for f in /usr/share/OVMF/OVMF_CODE_4M.fd /usr/share/OVMF/OVMF_CODE.fd /usr/share/edk2/ovmf/OVMF_CODE.fd; do [[ -r "$f" ]] && { ovmf_code="$f"; break; }; done
if [[ -n "$ovmf_code" ]]; then args+=(-bios "$ovmf_code"); log "UEFI enabled with $ovmf_code"; else log 'OVMF missing; testing legacy BIOS only. Install ovmf for UEFI test.'; fi
exec qemu-system-x86_64 "${args[@]}"
