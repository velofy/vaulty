# Installation

Install Vaulty from a release zip or build it from source with make, and get past the macOS first-launch prompt.

## Requirements

- macOS 13.0 or later (`LSMinimumSystemVersion` in `Info.plist`).
- To build from source: the Swift compiler (`swiftc`) from Xcode or the Command Line Tools, plus `make`.

## Option 1: release download

1. Open the [latest release](https://github.com/velofy/vaulty/releases/latest) and download `Vaulty-x.y.z-macos.zip`.
2. Unzip it and drag `Vaulty.app` to `/Applications` or `~/Applications`.
3. Open `Vaulty.app`. It has no Dock icon; look for `◐` in the menu bar.

The latest release is v1.0.1. The zip is signed but not notarized, because notarization needs a paid Apple Developer account. macOS therefore blocks the first launch.

### First launch blocked by Gatekeeper

macOS says "Apple could not verify Vaulty is free of malware". Click Done (never "Move to Bin"), then do one of the following.

- Open System Settings, then Privacy & Security, scroll down to the "Vaulty was blocked" line and click Open Anyway.
- Or clear the download quarantine flag yourself:

```sh
xattr -dr com.apple.quarantine ~/Applications/Vaulty.app
# or, if you installed it system wide:
xattr -dr com.apple.quarantine /Applications/Vaulty.app
```

Then open the app normally. On macOS 15 (Sequoia) and later, right-click then Open no longer bypasses this prompt.

### If macOS says the app is "damaged"

The v1.0.1 release zip was built with an ad-hoc, linker-only signature. Older release notes suggest this fix:

```sh
xattr -cr ~/Applications/Vaulty.app
```

## Option 2: build from source

```sh
git clone https://github.com/velofy/vaulty.git
cd vaulty
make run
```

`make run` builds the app, ad-hoc signs it, copies it to `~/Applications/Vaulty.app`, and opens it. It also stops a running `Vaulty` (or the old `Veil`) process and removes `~/Applications/Veil.app` if present.

Other targets from the `Makefile`:

- `make` or `make all`: build and sign `build/Vaulty.app` only.
- `make install`: build, sign and copy to `~/Applications/Vaulty.app` without launching. It clears extended attributes on the copy, so no quarantine prompt appears.
- `make package`: build and zip to `dist/Vaulty-VERSION-macos.zip` and print its SHA-256. Set the version with `make package VERSION=1.2.3` (the default is `1.0.0`).
- `make clean`: remove `build/` and `dist/`.
- `make notarize`: for maintainers with a Developer ID. Needs `APPLE_SIGNING_IDENTITY`, `APPLE_ID`, `APPLE_PASSWORD` (an app-specific password) and `APPLE_TEAM_ID`. It refuses to run for ad-hoc builds.

The build is a single `swiftc` call over `Sources/main.swift`, linking the AppKit, Carbon and ApplicationServices frameworks. There are no package dependencies.

## Homebrew

There is no Homebrew cask for Vaulty. The `velofy/homebrew-tap` repository does not contain one.

## Uninstall

Quit Vaulty from the menu bar (this is disabled while locked), delete `Vaulty.app`, and optionally delete the settings folder `~/Library/Application Support/com.anishfyi.vaulty/`. If you granted Accessibility, you can remove Vaulty from System Settings, Privacy & Security, Accessibility.
