#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/env.sh"

usage() { echo "error: usage: kas.sh build <local|github> | shell" >&2; exit 1; }
die() { echo "error: $*" >&2; exit 1; }

cmd="${1:-}"
mode="${2:-}"
[ "$cmd" = build ] || [ "$cmd" = shell ] || usage

build="$EXTENDOS_BUILD_DIR"
build_c="$(container_path "$build" /build)"
ccache_c="$(container_path "$EXTENDOS_CCACHE_DIR" /ccache)"
mkdir -p "$build/conf" "$EXTENDOS_CCACHE_DIR"

export KAS_WORK_DIR="$REPO"
export KAS_BUILD_DIR="$build"
runtime_args=""
[ "$ccache_c" = /ccache ] && runtime_args="-v $EXTENDOS_CCACHE_DIR:/ccache:rw"

host_conf="$build/conf/extendos-host.conf"
echo "CCACHE_TOP_DIR:forcevariable = \"$ccache_c\"" > "$host_conf"

if [ -n "$EXTENDOS_ROOT_PASSWORD" ]; then
  command -v openssl >/dev/null || die "openssl is needed to hash EXTENDOS_ROOT_PASSWORD"
  salt="$(printf '%s' "$EXTENDOS_ROOT_PASSWORD" | sha256sum | cut -c1-16)"
  hash="$(printf '%s' "$EXTENDOS_ROOT_PASSWORD" | openssl passwd -6 -salt "$salt" -stdin)"
  cat >> "$host_conf" <<EOF
EXTRA_IMAGE_FEATURES:remove = "empty-root-password allow-empty-password"
IMAGE_CLASSES += "extrausers"
EXTRA_USERS_PARAMS:append = " usermod -p '${hash//\$/\\\$}' root;"
EOF
  chmod 600 "$host_conf"
fi

if [ "$cmd" = build ]; then
  case "$mode" in
    local)
      [ -f "$EXTENDOSD_BIN" ] || die "extendosd binary not found: $EXTENDOSD_BIN (run 'just app')"
      mkdir -p "$build/extendosd-local"
      cp -L "$EXTENDOSD_BIN" "$build/extendosd-local/extendosd"
      echo "EXTENDOSD_LOCAL_PATH = \"$build_c/extendosd-local/extendosd\"" > "$build/conf/extendosd-local.conf"
      ;;
    github)
      rm -f "$build/conf/extendosd-local.conf"
      ;;
    *) usage ;;
  esac
fi

cd "$REPO"
if [ -n "$runtime_args" ]; then
  tools/kas-container --runtime-args "$runtime_args" "$cmd" "$EXTENDOS_KAS_FILE"
else
  tools/kas-container "$cmd" "$EXTENDOS_KAS_FILE"
fi

if [ "$cmd" = build ]; then
  [ -f "$EXTENDOS_DEPLOY_ZIP" ] || die "build finished but no image at $EXTENDOS_DEPLOY_ZIP"
  mkdir -p "$EXTENDOS_OUT_DIR"
  cp -L "$EXTENDOS_DEPLOY_ZIP" "$EXTENDOS_ZIP.tmp"
  mv -f "$EXTENDOS_ZIP.tmp" "$EXTENDOS_ZIP"
  echo "==> image: $EXTENDOS_ZIP"
fi
