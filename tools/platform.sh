FLASHTHING_VERSION="${FLASHTHING_VERSION:-v0.6.0}"
TOOLS_BIN="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/bin"

if grep -qsi microsoft /proc/sys/kernel/osrelease && command -v wslpath >/dev/null; then
  PLATFORM=wsl
  FLASHER="$TOOLS_BIN/flashthing-cli.exe"
  FLASHER_ASSET="flashthing-cli-windows-x86_64.exe"
else
  PLATFORM=linux
  FLASHER="$TOOLS_BIN/flashthing-cli"
  case "$(uname -m)" in
    x86_64) FLASHER_ASSET="flashthing-cli-linux-x86_64" ;;
    aarch64|arm64) FLASHER_ASSET="flashthing-cli-linux-aarch64" ;;
    *) echo "error: unsupported host arch $(uname -m)" >&2; return 1 ;;
  esac
fi
