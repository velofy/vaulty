# How the lock works

The exact mechanics of Vaulty from its source: overlay windows, event tap, focus guard, password check and displays.

This page describes what the code in `Sources/main.swift` does at v1.0.1. The whole app is that one file.

## Overlay windows

When you lock, Vaulty creates one `NSPanel` per screen (`NSScreen.screens`). Each panel:

- is borderless, non-opaque, and filled with black at your dim opacity;
- sits at `CGShieldingWindowLevel()`, the level used for display shielding, above normal windows and the menu bar;
- has the collection behavior `canJoinAllSpaces`, `fullScreenAuxiliary`, `stationary` and `ignoresCycle`, so it appears on every Space and over full screen apps;
- accepts mouse events (it does not click through), does not hide when the app deactivates, and has its sharing type set to none;
- can become key and main window.

Because it is a normal window, everything behind it keeps running and stays visible through the dim.

## Focus guard

A timer fires every 0.25 seconds while locked. Each tick activates Vaulty and, if the lock window on the main screen is not the key window, brings it to front, makes it key and focuses the password field.

## Event tap (needs Accessibility)

On lock, Vaulty creates a session-level event tap at the head of the event queue that can drop events. It listens for key down, key up, modifier changes, and left, right and other mouse button presses. If macOS disables the tap (timeout or user input), it is re-enabled.

While locked, the tap drops these key events (both key down and key up):

- Command + Tab, Command + Backtick, Command + Space
- Command + Q, Command + W, Command + H
- Control + Up Arrow, Control + Down Arrow
- Command + Option + Escape
- Escape on its own

All other key events pass through unchanged. They are delivered to the frontmost app, which the focus guard keeps as Vaulty.

Mouse button presses are dropped unless the click location falls inside one of the lock windows. Since the windows cover all displays, this mostly matters in the moments before a new display is covered. Mouse movement, scroll wheel, mouse up and drag events are not in the tap's mask.

If the tap cannot be created (no Accessibility permission), Vaulty prints a message and continues without it.

## Password check

Typing in the field and pressing Return compares the typed string with the stored password using plain string equality. On a match Vaulty unlocks; on a mismatch it clears the field, shows "Wrong password" and shakes the card. There is no attempt counter.

The stored password lives in `settings.json` as plain text and is also held in memory. Settings are re-read from disk when you lock. See [Limitations](limitations.md).

## Unlock

Unlock stops the focus timer, disables and removes the event tap, hides and discards all lock windows, restores the menu bar menu, and hides the app.

## Displays

Vaulty listens for `didChangeScreenParametersNotification`. While locked, on a change it keeps existing windows for displays that are still present (matched by display ID and resized to the new frame), creates windows for new displays, and closes windows for displays that went away. If no lock window is key, one is made key and focused. This was added in v1.0.1.

Click locations are converted between the event tap's top-left origin and Cocoa's bottom-left origin using the height of the main display.

## Quit and termination

The Quit menu item is not available while locked (the menu is removed) and Command + Q is dropped by the event tap. On a normal termination, the app delegate removes the overlay, the hotkey and the tap. If the process is killed, the overlay disappears with it because the overlay belongs to the process.

## What is not in the code

There is no handler for system sleep or wake, screen saver, fast user switching, session lock or unlock notifications, no launch at login, no Keychain use and no hashing. See [Limitations](limitations.md).
