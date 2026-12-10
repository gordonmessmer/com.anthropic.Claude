#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

missing=()
command -v flatpak >/dev/null || missing+=(flatpak)
command -v flatpak-builder >/dev/null || missing+=(flatpak-builder)
if (( ${#missing[@]} )); then
    echo "Missing required tools: ${missing[*]}"
    echo "On Fedora:  sudo dnf install ${missing[*]}"
    exit 1
fi

if ! flatpak info org.freedesktop.Sdk//26.08 &>/dev/null || \
   ! flatpak info org.freedesktop.Platform//26.08 &>/dev/null; then
    echo "Installing required Flatpak runtimes..."
    flatpak install -y flathub org.freedesktop.Sdk//26.08 org.freedesktop.Platform//26.08
fi

if ! flatpak info org.electronjs.Electron2.BaseApp//26.08 &>/dev/null; then
    echo "Installing Electron base app..."
    flatpak install -y flathub org.electronjs.Electron2.BaseApp//26.08
fi

echo "Building Claude Desktop Flatpak..."
flatpak-builder --force-clean --repo=repo build-dir com.anthropic.Claude.yaml

echo "Creating single-file bundle..."
flatpak build-bundle repo claude-desktop.flatpak com.anthropic.Claude

echo "Installing..."
flatpak install -y --user claude-desktop.flatpak

echo "Done. Launch with: flatpak run com.anthropic.Claude"
