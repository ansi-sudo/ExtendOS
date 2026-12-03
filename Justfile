set shell := ["bash", "-euo", "pipefail", "-c"]

# Paths and settings come from .env (see .env.example) via tools/env.sh.
env := "source tools/env.sh"

default:
  @just --list

# One-time host setup: checks deps, fetches flasher, installs udev rule (native Linux)
setup:
  tools/setup.sh

# Show resolved paths and settings
paths:
  @{{env}}; for v in EXTENDOS_IMAGE EXTENDOS_KAS_FILE EXTENDOS_BUILD_DIR EXTENDOS_CCACHE_DIR \
    DL_DIR SSTATE_DIR EXTENDOSD_DIR EXTENDOSD_TARGET_DIR EXTENDOS_OUT_DIR EXTENDOS_ZIP FLASHTHING_VERSION; do \
    printf '%-22s %s\n' "$v" "${!v:-(default: inside build dir)}"; done

# Build the app, build the image with it, and flash the Car Thing
ship: image flash

# Build app + image only (no device needed)
all: image

# Cross-compile extendosd for the Car Thing
app:
  {{env}}; cd "$EXTENDOSD_DIR" && CARGO_TARGET_DIR="$EXTENDOSD_TARGET_DIR" \
    cargo build --release --target aarch64-unknown-linux-musl

# Build the OS image with the locally built extendosd
image: app
  tools/kas.sh build local

# Build the OS image with extendosd from GitHub (pinned SRCREV)
image-github:
  tools/kas.sh build github

# Flash the last built image (device in burn mode: hold 1+4 while plugging in)
flash:
  tools/flash.sh

# Copy the flashable zip somewhere, e.g. just copy /mnt/c/Users/me/Downloads
copy dest:
  {{env}}; cp -L "$EXTENDOS_ZIP" "{{dest}}"/

# Shell inside the kas build container
shell:
  tools/kas.sh shell

# Delete the build dir (sstate/downloads too, unless DL_DIR/SSTATE_DIR are elsewhere)
[confirm("Delete the whole build directory?")]
clean-build:
  {{env}}; [ -f "$EXTENDOS_BUILD_DIR/conf/local.conf" ] || { echo "not a build dir: $EXTENDOS_BUILD_DIR" >&2; exit 1; }; \
    rm -rf -- "$EXTENDOS_BUILD_DIR"
