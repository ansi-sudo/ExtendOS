downloads := env_var_or_default('EXTENDOS_DOWNLOADS', '/mnt/c/Users/Admin/Downloads')
image := "extendos-dev-image"
local_conf := "build/conf/extendosd-local.conf"

build mode="github":
  @if [ "{{mode}}" = "local" ]; then \
    LOCAL_BIN=""; \
    for p in \
      "/home/tom/.cache/extendosd-target/aarch64-unknown-linux-musl/release/extendosd" \
      "target/aarch64-unknown-linux-musl/release/extendosd" \
      "../target/aarch64-unknown-linux-musl/release/extendosd" \
      "/home/tom/extendosd/target/aarch64-unknown-linux-musl/release/extendosd"; do \
      if [ -f "$p" ]; then \
        LOCAL_BIN="$(realpath "$p")"; \
        break; \
      fi; \
    done; \
    if [ -z "$LOCAL_BIN" ]; then \
      echo "Error: Local binary not found at /home/tom/.cache/extendosd-target/aarch64-unknown-linux-musl/release/extendosd or other search paths."; \
      echo "Please verify the binary exists."; \
      exit 1; \
    fi; \
    echo "Using local binary directly from $LOCAL_BIN"; \
    mkdir -p "$(dirname "{{local_conf}}")"; \
    echo "EXTENDOSD_LOCAL_PATH = \"$LOCAL_BIN\"" > "{{local_conf}}"; \
    export KAS_CONTAINER_ARGS="-v /home/tom/.cache:/home/tom/.cache"; \
  elif [ "{{mode}}" = "github" ]; then \
    echo "Using GitHub source for extendosd"; \
    rm -f "{{local_conf}}"; \
  else \
    echo "Unknown mode '{{mode}}'. Choose 'github' or 'local'."; \
    exit 1; \
  fi
  kas-container build kas/extendos.yml
  just copy

build-github:
  @just build github

build-local:
  @just build local

copy:
  cp -L build/tmp/deploy/images/superbird/{{image}}-superbird-flashthing.zip {{downloads}}/
  @echo "copied to {{downloads}}"

shell:
  export KAS_CONTAINER_ARGS="-v /home/tom/.cache:/home/tom/.cache"; \
  kas-container shell kas/extendos.yml

flash:
  flashthing-cli build/tmp/deploy/images/superbird/{{image}}-superbird-flashthing.zip

clean-build:
  rm -rf build
