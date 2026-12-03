#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/env.sh"
source "$(dirname "$0")/platform.sh"

die() { echo "error: $*" >&2; exit 1; }
info() { echo "==> $*"; }

zip="${1:-$EXTENDOS_ZIP}"
[ -f "$zip" ] || die "image not found: $zip (run 'just image' first)"
[ -x "$FLASHER" ] || die "flasher not found: $FLASHER (run 'just setup')"

if [ "$PLATFORM" = wsl ]; then
  if command -v usbipd.exe >/dev/null &&
     usbipd.exe list 2>/dev/null | tr -d '\r' | sed '/^Persisted/,$d' | grep -q '1b8e:c003.*\(Shared\|Attached\)'; then
    die "Car Thing is bound to usbipd, which breaks flashing. In an admin PowerShell run:
    usbipd unbind --hardware-id 1b8e:c003"
  fi
  target="$(wslpath -w "$(realpath "$zip")")"
else
  [ -f /etc/udev/rules.d/98-superbird.rules ] || die "udev rule missing (run 'just setup')"
  target="$(realpath "$zip")"
fi

info "plug in the Car Thing while holding buttons 1+4 (burn mode)"
info "flashing $target"

log="$(mktemp)"
trap 'rm -f "$log"' EXIT
set +e
"$FLASHER" "$target" 2>&1 | tr -d '\r' | tee "$log"
rc=${PIPESTATUS[0]}
set -e

if [ "$rc" -ne 0 ] || grep -q ERROR "$log" || ! grep -q 'done!' "$log"; then
  die "flash failed (exit $rc)"
fi
info "flash complete"
