# Troubleshooting

Fixes for Vaulty problems: Gatekeeper prompts, shortcuts not blocked, hotkey not working, a forgotten password, and rebuild issues.

## macOS says Vaulty cannot be verified, or is damaged

See [Installation](installation.md). Use Open Anyway in System Settings, Privacy & Security, or run `xattr -dr com.apple.quarantine` on the app. For the "damaged" message the release notes suggest `xattr -cr ~/Applications/Vaulty.app`.

## Command + Tab and other shortcuts still work while locked

Grant Accessibility: System Settings, Privacy & Security, Accessibility, enable Vaulty, then lock again (the event tap is created at lock time). If you rebuilt the app, macOS may need the permission granted again for the new binary. The blocked shortcuts are a fixed list; see [How the lock works](how-it-works.md).

## Command + Shift + L does nothing

The shortcut is registered when the app starts. Confirm Vaulty is running (`◐` in the menu bar) and use the menu item Lock Screen as a fallback. The key combination is fixed in the source and another app that has claimed it may prevent registration.

## Wrong password every time

The password comes from `settings.json`, and the default is `anishisagentic` if the file is missing or unreadable. The password is case sensitive and compared exactly, including spaces. Settings are re-read each time you lock.

## The menu bar icon has no menu

While locked, the menu is removed on purpose. Unlock first.

## Building from source fails

You need `swiftc` (Xcode or the Command Line Tools). Run `xcode-select --install` if it is missing. The build uses only `Sources/main.swift` and the frameworks AppKit, Carbon and ApplicationServices.

## Vaulty is still running after an old version

`make install` stops any running `Vaulty` (and the legacy `Veil`) process before replacing the app. If you installed manually, quit Vaulty from the menu bar first.
