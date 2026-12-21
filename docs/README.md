# Vaulty overview

What Vaulty is, who it is for, how to lock and unlock, and what it does and does not protect against on macOS.

Vaulty is a small macOS menu bar app that puts a transparent, dimmed overlay over every screen and asks for a password before you can interact with anything underneath. Your terminals, builds and logs stay visible and keep running while the overlay is up.

It is a "work in progress" lock: a way to step away from a desk without hiding what is on screen, and without letting someone type into it.

## Read this first

Vaulty is an overlay window, not a macOS system lock. It does not use the login window, does not replace the macOS lock screen, and does not encrypt anything. The password is stored in plain text in a JSON file. Treat it as a deterrent against casual interference, not as a security boundary. The full list is on the [Limitations](limitations.md) page.

## Who it is for

- People who want a long build, deploy or log tail to stay visible on screen while they are away.
- Shared spaces where the goal is to stop accidental or casual keystrokes, not to resist a determined attacker.

If you need protection against someone with physical access to the Mac, use the macOS lock screen (and FileVault) instead.

## Quick start

1. Download `Vaulty-x.y.z-macos.zip` from the [releases page](https://github.com/velofy/vaulty/releases/latest), unzip it, and move `Vaulty.app` to `/Applications` or `~/Applications`.
2. Open it. A `◐` icon appears in the menu bar. See [Installation](installation.md) if macOS blocks the first launch.
3. Grant Accessibility when prompted (see [First run and permissions](first-run.md)).
4. Open the menu bar icon, choose Control Panel, and change the default password.
5. Press Command + Shift + L to lock. Type the password and press Return to unlock.

## What it does

- Covers every connected display with a borderless, non-opaque window at a very high window level, on all Spaces.
- Dims the desktop by a configurable amount (5% to 85%, default 28%) and shows a message card with a password field.
- Unlocks only when the typed text equals the stored password. There is no Escape route out.
- With Accessibility permission, intercepts a fixed list of keyboard shortcuts and blocks mouse clicks that land outside the overlay.
- Re-covers displays when they are connected, disconnected or rearranged while locked.

## What it does not do

- It does not lock the macOS user session.
- It does not hash or encrypt the password.
- It does not limit or slow down wrong password attempts.
- It does not react to sleep, wake, fast user switching or screen saver.
- It does not survive being killed: if the process ends, the overlay is gone.

## Where to go next

- [Installation](installation.md): release download, Gatekeeper prompt, building from source.
- [First run and permissions](first-run.md): the Accessibility permission and the default password.
- [Using Vaulty](using-vaulty.md): locking, unlocking, the Control Panel, settings file.
- [How the lock works](how-it-works.md): the exact mechanics, from the source.
- [Limitations and security notes](limitations.md): what it does not protect against.
- [Troubleshooting](troubleshooting.md)
- [Changelog and status](changelog.md)

## Pages

- [Installation](installation.md) — Install Vaulty from a release zip or build it from source with make, and get past the macOS first-launch prompt.
- [First run and permissions](first-run.md) — What Vaulty asks for on first launch: the Accessibility permission, why it needs it, and the public default password.
- [Using Vaulty](using-vaulty.md) — Lock and unlock, the menu bar menu, the Control Panel options, and where the settings file lives.
- [How the lock works](how-it-works.md) — The exact mechanics of Vaulty from its source: overlay windows, event tap, focus guard, password check and displays.
- [Limitations and security notes](limitations.md) — What Vaulty does not protect against: an overlay rather than a system lock, plain text password, sleep, user switching, kill and more.
- [Troubleshooting](troubleshooting.md) — Fixes for Vaulty problems: Gatekeeper prompts, shortcuts not blocked, hotkey not working, a forgotten password, and rebuild issues.
- [Changelog and status](changelog.md) — Vaulty release history, what is on the main branch but unreleased, and how releases are built.
