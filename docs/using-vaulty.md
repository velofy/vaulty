# Using Vaulty

Lock and unlock, the menu bar menu, the Control Panel options, and where the settings file lives.

## Actions

- Lock: press Command + Shift + L, or choose Lock Screen from the `◐` menu, or click Lock now in the Control Panel.
- Unlock: type the password in the field on the overlay and press Return.
- Open the Control Panel: `◐` menu, then Control Panel.
- Quit: `◐` menu, then Quit Vaulty. This is unavailable while locked.

While locked, the menu bar icon is `●` and it has no menu attached.

## The lock screen

Each display shows the dimmed overlay and a dark card with a lock symbol, the name "Vaulty", your lock message and a password field. The default message is "WIP, enter password to unlock".

A wrong password clears the field, shows "Wrong password" and shakes the card. There is no lockout and no delay between attempts.

## Control Panel

Open it from the menu bar. It has these settings:

- Lock message: the text shown on the card. Leading and trailing whitespace is trimmed. An empty message is replaced by the default.
- Dim opacity: a slider from 5% to 85%. The default is 28%. Values outside that range are clamped.
- Change password: enter the current password, the new one and a confirmation. Errors shown are "Current password is wrong", "Enter a new password" and "New passwords do not match".
- Save: writes the settings. If you fill in any password field, the whole password change is validated first.
- Lock now: saves, then locks immediately.

The Control Panel cannot be opened while the screen is locked. Settings are re-read from disk each time you lock.

## Settings file

Settings are stored as JSON at:

```
~/Library/Application Support/com.anishfyi.vaulty/settings.json
```

The file has three keys: `password`, `message` and `dimOpacity`. The password is stored as plain text. If the file is missing or invalid, defaults are used. See [Limitations](limitations.md) for what that means.

## Forgot the password

There is no reset flow. The password is the `password` value in `settings.json`, so from another login session or a recovery boot you can read or edit that file. Do this only on a Mac you own.
