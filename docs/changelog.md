# Changelog and status

Vaulty release history, what is on the main branch but unreleased, and how releases are built.

## Status

Vaulty is small and stable: one source file, no dependencies. The latest release is v1.0.1.

## Unreleased on main

- Signing and notarization pipeline: hardened runtime, ad-hoc signing by default, and optional Developer ID signing plus notarization when the repository has Apple secrets configured. `make notarize` added.
- Updated Gatekeeper instructions in the README.

## v1.0.1 (2026-08-25)

- Fix: every display stays covered when displays are connected, disconnected or rearranged while locked.

## v1.0.0 (2026-07-16)

- First release: transparent overlay lock, password unlock with no Escape route, Command + Shift + L shortcut, Control Panel for password, message and dim opacity, menu bar app.

## How releases are made

Pushing a tag that starts with `v` runs the `Release` GitHub Actions workflow on a macOS runner. It runs `make package` with the version taken from the tag, notarizes if Apple secrets are set, and attaches `Vaulty-x.y.z-macos.zip` to a GitHub Release with generated notes.

See the [releases page](https://github.com/velofy/vaulty/releases) for downloads.
