# Claude Desktop Flatpak

Flatpak manifest for [Claude Desktop](https://claude.ai) on Linux. Builds a single-file bundle from Anthropic's official `.deb` package.

Claude Desktop is proprietary software and cannot be redistributed — this repo contains only the build manifest, not the application itself.

## Prerequisites

- [Flatpak](https://flatpak.org/setup/)
- `flatpak-builder`
- Flathub configured as a remote (`flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo`)

## Build and install

```bash
./build.sh
```

This downloads the `.deb` from Anthropic's apt repository, builds the Flatpak, and installs it for the current user.

## Run

```bash
flatpak run com.anthropic.Claude
```

Or launch **Claude** from your application menu.

## Update

```bash
./build.sh --update
```

This runs [flatpak-external-data-checker](https://github.com/flathub-infra/flatpak-external-data-checker) (installed automatically on first use), which looks up the newest `claude-desktop` package in Anthropic's apt repository. When it finds one, it rewrites the `url` and `sha256` in `com.anthropic.Claude.yaml`, adds a `<release>` entry to `com.anthropic.Claude.metainfo.xml`, and then builds. Commit those two files to pin the new version.

Without `--update`, `./build.sh` builds whichever version the manifest currently pins.

## Uninstall

```bash
flatpak uninstall com.anthropic.Claude
```
