#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXTENSION_NAME="plt2inkscape"
PLOTCONVERT_REPO="rhafaelcm/plotconvert"
PLOTCONVERT_LATEST_API="https://api.github.com/repos/${PLOTCONVERT_REPO}/releases/latest"
PLOTCONVERT_LATEST_DOWNLOAD="https://github.com/${PLOTCONVERT_REPO}/releases/latest/download"

detect_extensions_dir() {
    local flatpak_dir="${HOME}/.var/app/org.inkscape.Inkscape/config/inkscape/extensions"
    local native_dir="${HOME}/.config/inkscape/extensions"

    if flatpak info org.inkscape.Inkscape &>/dev/null; then
        echo "${flatpak_dir}/${EXTENSION_NAME}"
        return
    fi

    echo "${native_dir}/${EXTENSION_NAME}"
}

binary_name() {
    case "$(uname -s)" in
        Linux)
            echo "plotconvert-linux-x86_64"
            ;;
        MINGW*|MSYS*|CYGWIN*)
            echo "plotconvert-windows-x86_64.exe"
            ;;
        *)
            echo "Unsupported operating system: $(uname -s)" >&2
            exit 1
            ;;
    esac
}

fetch_latest_tag() {
    local response tag

    if ! response="$(curl -fsSL "${PLOTCONVERT_LATEST_API}" 2>/dev/null)"; then
        return 1
    fi

    tag="$(printf '%s' "${response}" | grep -m1 '"tag_name"' | sed -E 's/.*"tag_name"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/')"
    if [[ -z "${tag}" ]]; then
        return 1
    fi

    echo "${tag}"
}

normalize_version() {
    local version="${1#v}"
    echo "${version}"
}

installed_version() {
    local binary="$1"

    if [[ ! -f "${binary}" ]]; then
        return
    fi

    if [[ "${binary}" == *.exe ]]; then
        return
    fi

    if [[ ! -x "${binary}" ]]; then
        return
    fi

    "${binary}" --version 2>/dev/null | sed -nE 's/^plotconvert ([0-9.]+).*/\1/p'
}

version_is_newer() {
    local candidate="$1"
    local current="$2"

    [[ "$(printf '%s\n' "${current}" "${candidate}" | sort -V | tail -1)" == "${candidate}" && "${current}" != "${candidate}" ]]
}

is_extension_installed() {
    [[ -f "${EXTENSIONS_DIR}/plt2inkscape.py" ]]
}

EXTENSIONS_DIR="$(detect_extensions_dir)"
BIN_DIR="${EXTENSIONS_DIR}/bin"
BINARY_NAME="$(binary_name)"
BINARY_PATH="${BIN_DIR}/${BINARY_NAME}"
VERSION_FILE="${BIN_DIR}/.plotconvert-version"
WAS_INSTALLED=0

if is_extension_installed; then
    WAS_INSTALLED=1
    echo "==> Extension already installed at: ${EXTENSIONS_DIR}"
    echo "==> Checking for updates..."
else
    echo "==> Installing plt2inkscape at: ${EXTENSIONS_DIR}"
fi

mkdir -p "${BIN_DIR}"

echo "==> Syncing extension files..."
rsync -a --delete \
    --exclude 'bin/' \
    --exclude '.git/' \
    --exclude 'install.sh' \
    --exclude 'install-and-update.sh' \
    "${SCRIPT_DIR}/" "${EXTENSIONS_DIR}/"

CURRENT_VERSION="$(installed_version "${BINARY_PATH}")"
if [[ -z "${CURRENT_VERSION}" && -f "${VERSION_FILE}" ]]; then
    CURRENT_VERSION="$(cat "${VERSION_FILE}")"
fi

TARGET_TAG=""
TARGET_VERSION=""
DOWNLOAD_URL=""
SHOULD_DOWNLOAD=0
DOWNLOAD_REASON=""

if [[ -n "${PLOTCONVERT_VERSION:-}" ]]; then
    TARGET_TAG="${PLOTCONVERT_VERSION}"
    TARGET_VERSION="$(normalize_version "${TARGET_TAG}")"
    DOWNLOAD_URL="https://github.com/${PLOTCONVERT_REPO}/releases/download/${TARGET_TAG}/${BINARY_NAME}"
    if [[ -z "${CURRENT_VERSION}" || "${CURRENT_VERSION}" != "${TARGET_VERSION}" ]]; then
        SHOULD_DOWNLOAD=1
        DOWNLOAD_REASON="version pinned via PLOTCONVERT_VERSION"
    fi
else
    if ! TARGET_TAG="$(fetch_latest_tag)"; then
        if [[ ! -f "${BINARY_PATH}" ]]; then
            TARGET_TAG="latest"
            TARGET_VERSION="unknown"
            DOWNLOAD_URL="${PLOTCONVERT_LATEST_DOWNLOAD}/${BINARY_NAME}"
            SHOULD_DOWNLOAD=1
            DOWNLOAD_REASON="binary missing (API unavailable; using /releases/latest/download/)"
        else
            echo "==> plotconvert ${CURRENT_VERSION:-installed}; API unavailable, keeping current binary."
        fi
    else
        TARGET_VERSION="$(normalize_version "${TARGET_TAG}")"
        DOWNLOAD_URL="${PLOTCONVERT_LATEST_DOWNLOAD}/${BINARY_NAME}"

        if [[ ! -f "${BINARY_PATH}" ]]; then
            SHOULD_DOWNLOAD=1
            DOWNLOAD_REASON="binary missing"
        elif [[ -z "${CURRENT_VERSION}" ]]; then
            SHOULD_DOWNLOAD=1
            DOWNLOAD_REASON="local version unknown"
        elif version_is_newer "${TARGET_VERSION}" "${CURRENT_VERSION}"; then
            SHOULD_DOWNLOAD=1
            DOWNLOAD_REASON="newer version available (${CURRENT_VERSION} -> ${TARGET_VERSION})"
        fi
    fi
fi

if [[ "${SHOULD_DOWNLOAD}" -eq 1 ]]; then
    echo "==> Updating plotconvert: ${DOWNLOAD_REASON}"
    echo "==> Target version: ${TARGET_TAG}"
    echo "==> Downloading ${BINARY_NAME}..."
    curl -fsSL "${DOWNLOAD_URL}" -o "${BINARY_PATH}"

    if [[ "${BINARY_NAME}" != *.exe ]]; then
        chmod +x "${BINARY_PATH}"
    fi

    CURRENT_VERSION="$(installed_version "${BINARY_PATH}")"
    if [[ -n "${CURRENT_VERSION}" ]]; then
        printf '%s\n' "${CURRENT_VERSION}" > "${VERSION_FILE}"
    elif [[ -n "${TARGET_VERSION}" && "${TARGET_VERSION}" != "unknown" ]]; then
        printf '%s\n' "${TARGET_VERSION}" > "${VERSION_FILE}"
    fi

    echo "==> Binary updated at: ${BINARY_PATH}"
    if [[ -n "${CURRENT_VERSION}" ]]; then
        echo "==> plotconvert ${CURRENT_VERSION} installed."
    fi
else
    echo "==> plotconvert is already up to date (${CURRENT_VERSION})."
    echo "==> No download required."
fi

echo ""
if [[ "${WAS_INSTALLED}" -eq 1 ]]; then
    echo "Update complete."
else
    echo "Installation complete."
fi
echo "Restart Inkscape and open a .plt or .hpgl file via File -> Open."
