#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

update=false
for arg in "$@"; do
    case "$arg" in
        -u|--update) update=true ;;
        -h|--help)
            echo "Usage: $0 [--update]"
            echo "  -u, --update  Point the manifest at the latest .deb before building"
            exit 0 ;;
        *) echo "Unknown option: $arg (try --help)"; exit 1 ;;
    esac
done

missing=()
command -v flatpak >/dev/null || missing+=(flatpak)
command -v flatpak-builder >/dev/null || missing+=(flatpak-builder)
if (( ${#missing[@]} )); then
    echo "Missing required tools: ${missing[*]}"
    echo "On Fedora:  sudo dnf install ${missing[*]}"
    exit 1
fi

if ! flatpak info org.freedesktop.Sdk//25.08 &>/dev/null || \
   ! flatpak info org.freedesktop.Platform//25.08 &>/dev/null; then
    echo "Installing required Flatpak runtimes..."
    flatpak install -y flathub org.freedesktop.Sdk//25.08 org.freedesktop.Platform//25.08
fi

if ! flatpak info org.electronjs.Electron2.BaseApp//25.08 &>/dev/null; then
    echo "Installing Electron base app..."
    flatpak install -y flathub org.electronjs.Electron2.BaseApp//25.08
fi

if $update; then
    checker=org.flathub.flatpak-external-data-checker
    if ! flatpak info "$checker" &>/dev/null; then
        echo "Installing flatpak-external-data-checker..."
        flatpak install -y flathub "$checker"
    fi
    echo "Checking for a newer Claude Desktop release..."
    flatpak run --filesystem="$PWD" "$checker" --edit-only com.anthropic.Claude.yaml
fi

echo "Building Claude Desktop Flatpak..."
flatpak-builder --force-clean --repo=repo build-dir com.anthropic.Claude.yaml

echo "Creating single-file bundle..."
flatpak build-bundle repo claude-desktop.flatpak com.anthropic.Claude

echo "Installing..."
flatpak install -y --user claude-desktop.flatpak

echo "Done. Launch with: flatpak run com.anthropic.Claude"
