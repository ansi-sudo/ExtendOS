REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
EXTENDOS_REPO="$REPO"

abspath() {
  local p="${1/#\~/$HOME}"
  [[ "$p" == /* ]] || p="$REPO/$p"
  realpath -m "$p"
}

if [ -f "$REPO/.env" ]; then
  while IFS= read -r line || [ -n "$line" ]; do
    line="$(sed 's/^[[:space:]]*//; s/^export[[:space:]]\+//' <<<"$line")"
    case "$line" in ''|'#'*) continue ;; esac
    key="${line%%=*}"
    val="${line#*=}"
    if [[ "$line" != *=* || ! "$key" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
      echo "warning: .env: bad line: $line" >&2
      continue
    fi
    if [[ "$val" =~ ^\"(.*)\"[[:space:]]*(#.*)?$ || "$val" =~ ^\'(.*)\'[[:space:]]*(#.*)?$ ]]; then
      val="${BASH_REMATCH[1]}"
    else
      val="$(sed 's/[[:space:]]\+#.*$//; s/[[:space:]]*$//' <<<"$val")"
    fi
    [ -z "${!key+x}" ] && export "$key=$val"
  done < "$REPO/.env"
  unset line key val
fi

export EXTENDOS_IMAGE="${EXTENDOS_IMAGE:-extendos-dev-image}"
export EXTENDOS_KAS_FILE="${EXTENDOS_KAS_FILE:-kas/extendos.yml}"
export FLASHTHING_VERSION="${FLASHTHING_VERSION:-v0.6.0}"
export EXTENDOS_ROOT_PASSWORD="${EXTENDOS_ROOT_PASSWORD:-}"

export EXTENDOS_BUILD_DIR="$(abspath "${EXTENDOS_BUILD_DIR:-build}")"
export EXTENDOS_CCACHE_DIR="$(abspath "${EXTENDOS_CCACHE_DIR:-ccache}")"
export EXTENDOS_OUT_DIR="$(abspath "${EXTENDOS_OUT_DIR:-out}")"
export EXTENDOSD_DIR="$(abspath "${EXTENDOSD_DIR:-../extendosd}")"
export EXTENDOSD_TARGET_DIR="$(abspath "${EXTENDOSD_TARGET_DIR:-$EXTENDOSD_DIR/target}")"
[ -n "${DL_DIR:-}" ] && export DL_DIR="$(abspath "$DL_DIR")"
[ -n "${SSTATE_DIR:-}" ] && export SSTATE_DIR="$(abspath "$SSTATE_DIR")"

export EXTENDOSD_BIN="$EXTENDOSD_TARGET_DIR/aarch64-unknown-linux-musl/release/extendosd"
export EXTENDOS_DEPLOY_ZIP="$EXTENDOS_BUILD_DIR/tmp/deploy/images/superbird/$EXTENDOS_IMAGE-superbird-flashthing.zip"
export EXTENDOS_ZIP="$EXTENDOS_OUT_DIR/$EXTENDOS_IMAGE.zip"

container_path() {
  case "$1/" in
    "$REPO"/*) echo "/work${1#"$REPO"}" ;;
    *) echo "$2" ;;
  esac
}
