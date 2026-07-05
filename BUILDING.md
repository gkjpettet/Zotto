# Building Zotto

This document describes how to build Zotto from source with the current Xojo project layout.

## Requirements

- Xojo IDE 2025.03 or later.
- A desktop OS supported by Xojo for the target you want to build.
- Provider credentials or local model servers only if you want to test AI conversations after building.
- A running Xojo IDE only if you want to test IDE integration against an open Xojo project.

Zotto is a Xojo desktop project. There is no repository-level command-line build script or automated test suite.

## Quick Start

1. Open `src/Zotto.xojo_project` in Xojo 2025.03 or later.
2. Select the target platform in the Xojo IDE.
3. Build or run the project from the IDE.
4. Launch the built app and configure at least one provider in Settings > Providers.

The project is configured to use Xojo's builds folder.

## Project Resources

The public source release intentionally includes these runtime resources, and the build automation copies them into each platform build:

- `web/` - embedded chat UI files used by the `DesktopHTMLViewer`.
- `resources/Xojo 2025r3.docset/` - bundled Xojo documentation used by the `SearchDocs` tool.

The source tree also contains project resources such as:

- `resources/zotto-schema.sql` - SQLite schema used by the app.
- `resources/Xojo IDE Dark Theme.xojo_theme` and `resources/Xojo IDE Light Theme.xojo_theme` - bundled Xojo themes.
- `resources/Zotto.icns` and app icon image assets.

## Xojo Documentation Docset

The current project expects `resources/Xojo 2025r3.docset/` to exist and copies it into macOS, Windows, and Linux builds. The public source release includes this docset so `SearchDocs` works in source-built copies without extra setup.

## Platform Builds

### macOS

1. Open `src/Zotto.xojo_project`.
2. Select the macOS target.
3. Build from the Xojo IDE.

The current project uses bundle identifier `xyz.pettet.zotto`. The macOS build settings enable HiDPI and dark mode. The build automation includes a macOS sign step, but the checked-in configuration has no Developer ID set and notarization is disabled.

This is a source-only release. Source builders can run unsigned local builds for development.

### Windows

1. Open `src/Zotto.xojo_project`.
2. Select the Windows target.
3. Build from the Xojo IDE.

The Windows executable name is `Zotto.exe`. No public Windows installer is provided by this source release.

### Linux

1. Open `src/Zotto.xojo_project`.
2. Select the Linux target.
3. Build from the Xojo IDE.

The Linux executable name is `Zotto`. Verify required Xojo runtime libraries and distro packaging expectations for the Linux environment you plan to support.
