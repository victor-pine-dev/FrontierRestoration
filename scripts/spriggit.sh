#!/usr/bin/env bash
set -euo pipefail

# Spriggit YAML <-> Starfield .esm round-trip helper for FrontierRestoration.
# Usage:
#   ./scripts/spriggit.sh serialize     # Game Data .esm -> plugin/FrontierRestoration.esm/
#   ./scripts/spriggit.sh deserialize   # plugin/FrontierRestoration.esm/ -> .tools/build/ (+ Game Data if writable)
#   ./scripts/spriggit.sh build         # alias for deserialize

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SPRIGGIT_VER="0.41.0"
PKG_NAME="Spriggit.Yaml.Starfield"
SPRIGGIT_DIR="${REPO_ROOT}/.tools/spriggit"
SPRIGGIT_BIN="${SPRIGGIT_DIR}/Spriggit.CLI"
STARFIELD_DATA="${STARFIELD_DATA:-/mnt/d/SteamLibrary/steamapps/common/Starfield/Data}"
PLUGIN_YAML="${REPO_ROOT}/plugin/FrontierRestoration.esm"
BUILD_OUT="${REPO_ROOT}/.tools/build/FrontierRestoration.esm"
GAME_ESM="${STARFIELD_DATA}/FrontierRestoration.esm"

export DOTNET_ROOT="${DOTNET_ROOT:-$HOME/.dotnet}"
export PATH="${DOTNET_ROOT}:${PATH}"

ensure_deps() {
  if ! command -v dotnet >/dev/null 2>&1; then
    echo "Installing .NET 10.0 SDK into ${DOTNET_ROOT}..."
    curl -sSL https://dot.net/v1/dotnet-install.sh | bash -s -- --channel 10.0 --install-dir "${DOTNET_ROOT}"
  fi

  if [ ! -x "${SPRIGGIT_BIN}" ]; then
    echo "Downloading Spriggit Linux CLI v${SPRIGGIT_VER}..."
    mkdir -p "${SPRIGGIT_DIR}"
    local tmpzip="${REPO_ROOT}/.tools/SpriggitLinuxCLI.zip"
    curl -sL "https://github.com/Mutagen-Modding/Spriggit/releases/download/${SPRIGGIT_VER}/SpriggitLinuxCLI.zip" -o "${tmpzip}"
    python3 -c "import zipfile; zipfile.ZipFile('${tmpzip}').extractall('${SPRIGGIT_DIR}')"
    rm -f "${tmpzip}"
    chmod +x "${SPRIGGIT_BIN}"
  fi
}

cmd="${1:-}"
case "${cmd}" in
  serialize)
    ensure_deps
    mkdir -p "${PLUGIN_YAML}"
    "${SPRIGGIT_BIN}" serialize \
      -i "${GAME_ESM}" \
      -o "${PLUGIN_YAML}" \
      -g Starfield \
      -p "${PKG_NAME}" \
      -v "${SPRIGGIT_VER}" \
      -d "${STARFIELD_DATA}" \
      -c
    echo "Serialized ${GAME_ESM} -> ${PLUGIN_YAML}"
    ;;
  deserialize|build)
    ensure_deps
    mkdir -p "$(dirname "${BUILD_OUT}")"
    "${SPRIGGIT_BIN}" deserialize \
      -i "${PLUGIN_YAML}" \
      -o "${BUILD_OUT}" \
      -d "${STARFIELD_DATA}"
    echo "Built ${BUILD_OUT}"
    if cp "${BUILD_OUT}" "${GAME_ESM}" 2>/dev/null; then
      echo "Deployed to ${GAME_ESM}"
    else
      echo "WARNING: Could not overwrite ${GAME_ESM} (close Starfield / Creation Kit and re-run)." >&2
      exit 2
    fi
    ;;
  *)
    echo "Usage: $0 {serialize|deserialize|build}" >&2
    exit 1
    ;;
esac
