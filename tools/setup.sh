#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
source tools/platform.sh

missing=0
info() { echo "==> $*"; }
warn() { echo "warning: $*" >&2; missing=1; }

info "platform: $PLATFORM"

if command -v podman >/dev/null || command -v docker >/dev/null; then
  info "container engine: $(command -v podman || command -v docker)"
else
  warn "docker or podman is required for tools/kas-container"
fi

if command -v rustup >/dev/null; then
  rustup target add aarch64-unknown-linux-musl
else
  warn "rustup not found (https://rustup.rs)"
fi

if ! command -v aarch64-linux-gnu-gcc >/dev/null; then
  warn "aarch64-linux-gnu-gcc not found. Install it:
    Debian/Ubuntu: sudo apt install gcc-aarch64-linux-gnu
    Fedora:        sudo dnf install gcc-aarch64-linux-gnu
    Arch:          sudo pacman -S aarch64-linux-gnu-gcc"
fi

mkdir -p "$TOOLS_BIN"
if [ ! -f "$FLASHER" ]; then
  info "downloading $FLASHER_ASSET ($FLASHTHING_VERSION)"
  curl -fL -o "$FLASHER" \
    "https://github.com/JoeyEamigh/flashthing/releases/download/$FLASHTHING_VERSION/$FLASHER_ASSET"
fi
chmod +x "$FLASHER"
info "flasher: $FLASHER"

if [ "$PLATFORM" = linux ]; then
  if ! cmp -s tools/udev/98-superbird.rules /etc/udev/rules.d/98-superbird.rules; then
    info "installing udev rule (needs sudo)"
    sudo install -m 0644 tools/udev/98-superbird.rules /etc/udev/rules.d/
    sudo udevadm control --reload-rules
    sudo udevadm trigger
  fi
  info "udev rule installed"
fi

if [ "$missing" -ne 0 ]; then
  echo "setup finished with missing dependencies (see warnings above)" >&2
  exit 1
fi
info "setup complete"
