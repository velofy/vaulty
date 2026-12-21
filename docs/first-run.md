# First run and permissions

What Vaulty asks for on first launch: the Accessibility permission, why it needs it, and the public default password.

## What you see

Vaulty is a menu bar app (`LSUIElement` is set, so there is no Dock icon and no app menu). On launch it adds a `◐` item to the menu bar, registers the Command + Shift + L hotkey, and asks for the Accessibility permission. While the screen is locked the icon changes to `●`.

## Accessibility permission

At launch Vaulty calls the system Accessibility trust check with the prompt option turned on, so macOS shows its standard dialog. The usage string in `Info.plist` reads: "Vaulty needs Accessibility to block Cmd+Tab and other shortcuts while the screen is locked."

Vaulty uses the permission for exactly one thing: a keyboard and mouse event tap created each time you lock. Without it, macOS refuses to create the tap.

To grant it manually, open System Settings, Privacy & Security, Accessibility, and enable Vaulty. If you rebuild the app from source, macOS may treat the new binary as a different app and ask again.

### With and without the permission

- With it: while locked, the tap intercepts the shortcuts listed in [How the lock works](how-it-works.md) and blocks mouse clicks outside the overlay windows.
- Without it: the overlay, the password field and the focus guard still work, but the shortcut and click blocking do not. The app prints `vaulty: grant Accessibility for full shortcut blocking` to standard output. Treat the lock as weaker in this state.

Vaulty does not request Screen Recording, Full Disk Access, network access or any other permission. The Command + Shift + L hotkey uses the Carbon hotkey API, which needs no permission.

## Default password

On first launch, before you save any settings, the password is:

```
anishisagentic
```

This value is in the public README and source code, so anyone can look it up. Change it before you rely on the lock: menu bar, Control Panel, fill in Current password, New password and Confirm new password, then click Save. See [Using Vaulty](using-vaulty.md).

The default is also used again if `settings.json` is missing or cannot be decoded, and an empty stored password is replaced by it.
