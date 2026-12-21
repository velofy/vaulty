# Limitations and security notes

What Vaulty does not protect against: an overlay rather than a system lock, plain text password, sleep, user switching, kill and more.

Vaulty is a convenience lock for keeping people from typing into a screen you left visible. It is not a substitute for the macOS lock screen. Everything below comes from reading `Sources/main.swift` at v1.0.1.

## It is an overlay, not a system lock

Vaulty draws windows over your session. Your user session stays logged in and unlocked in the eyes of macOS. Other processes, including anything that can already run as you (SSH sessions, scripts, remote access tools), are unaffected and can read your files and settings.

## The password is stored in plain text

- The password is saved unhashed and unencrypted in `~/Library/Application Support/com.anishfyi.vaulty/settings.json`. Vaulty does not set special permissions on the file, and it does not use the Keychain.
- Anyone or anything able to read your home folder can read the password.
- The comparison is plain string equality.
- There is no rate limiting, delay or lockout after wrong attempts.
- The default password `anishisagentic` is public. If `settings.json` is missing or invalid, the default is used again.

## Accessibility permission is optional, and matters

Shortcut blocking and click blocking depend on an event tap that macOS only allows with Accessibility permission. Without it, only the overlay window and the focus guard stand in the way, and shortcuts such as Command + Tab are not intercepted. Only a fixed list of shortcuts is blocked even with permission (see [How the lock works](how-it-works.md)). Other key combinations, media keys and system-level actions are not covered by the tap.

## Sleep and wake

The code has no handling for system sleep, display sleep or wake. If macOS itself is set to require a password after sleep or screen saver, that is macOS behavior, separate from Vaulty. Do not rely on Vaulty to lock the Mac when it sleeps, and do not assume the overlay state after wake without testing on your setup.

## Fast user switching and other sessions

Vaulty does not detect or block fast user switching or the login window. The overlay exists only in the session that started Vaulty. It does not protect a session that another person can switch into, and it does not stop the user-switch or system lock features that macOS provides outside the intercepted shortcuts.

## Killing or crashing the app removes the lock

The lock is held by the Vaulty process. If it is force quit, killed, or crashes, the overlay disappears and nothing restores it. Vaulty does not restart itself and has no launch-at-login. The only in-app blocks are the menu (removed while locked), Command + Q, and Command + Option + Escape. Someone with another way to run commands as you (for example a remote shell) can stop it with a normal kill.

## Physical access

Vaulty does nothing against a reboot, the power button, booting to recovery, external boot media, or removing the disk. It does not encrypt anything. Use FileVault for that.

## Displays

Every screen present at lock time is covered, and screen changes while locked are handled. This handling was added in v1.0.1. The password field is focused on one display at a time; clicking another display's overlay moves focus there.

## Software behind the overlay keeps running

That is the design, but note the consequences: the overlay does not pause anything, does not hide sensitive text (the dim is at most 85%), and does not stop anything from being read remotely or logged. Content shown behind a 5% to 85% dim is visible to anyone who looks.

## Other limits

- Notarization: releases are not notarized, so Gatekeeper blocks the first launch. See [Installation](installation.md).
- The bundle version in `Info.plist` is `1.0.0` even in the v1.0.1 release.
- No automated tests exist in the repository.
- Global hotkey Command + Shift + L is fixed in code and cannot be changed in the Control Panel. If another app already owns it, locking by shortcut may not work; use the menu instead.
