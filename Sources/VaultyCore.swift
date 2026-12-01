import CoreGraphics
import Foundation

// MARK: - Settings

struct Settings: Codable, Equatable {
    var password: String
    var message: String
    var dimOpacity: Double

    static let `default` = Settings(
        password: "anishisagentic",
        message: "WIP, enter password to unlock",
        dimOpacity: 0.28
    )

    func sanitized() -> Settings {
        var s = self
        if s.password.isEmpty { s.password = Settings.default.password }
        s.message = s.message.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.message.isEmpty { s.message = Settings.default.message }
        let opacity = s.dimOpacity.isNaN ? Settings.default.dimOpacity : s.dimOpacity
        s.dimOpacity = min(0.85, max(0.05, opacity))
        return s
    }
}

enum SettingsStore {
    static var directoryOverride: URL?

    static var directory: URL {
        let dir: URL
        if let override = directoryOverride {
            dir = override
        } else {
            let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            dir = base.appendingPathComponent("com.anishfyi.vaulty", isDirectory: true)
        }
        try? FileManager.default.createDirectory(
            at: dir,
            withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700]
        )
        try? FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: dir.path)
        return dir
    }

    static var fileURL: URL { directory.appendingPathComponent("settings.json") }

    static func load() -> Settings {
        guard let data = try? Data(contentsOf: fileURL),
              let s = try? JSONDecoder().decode(Settings.self, from: data)
        else { return .default }
        return s.sanitized()
    }

    /// Writes settings atomically with 0600 permissions from file creation so the
    /// plaintext password is never exposed with world-readable default umask bits.
    static func save(_ settings: Settings) {
        let clean = settings.sanitized()
        guard let data = try? JSONEncoder().encode(clean) else { return }
        let dest = fileURL
        let tmp = directory.appendingPathComponent("settings.\(ProcessInfo.processInfo.processIdentifier).\(UUID().uuidString).tmp")
        let fd = open(tmp.path, O_WRONLY | O_CREAT | O_EXCL, S_IRUSR | S_IWUSR)
        guard fd >= 0 else { return }
        let wroteAll = data.withUnsafeBytes { rawBuf -> Bool in
            guard let base = rawBuf.baseAddress else { return true }
            var remaining = rawBuf.count
            var offset = 0
            while remaining > 0 {
                let n = Darwin.write(fd, base.advanced(by: offset), remaining)
                if n <= 0 { return false }
                offset += n
                remaining -= n
            }
            return true
        }
        let synced = wroteAll && fsync(fd) == 0
        close(fd)
        guard synced else {
            unlink(tmp.path)
            return
        }
        if rename(tmp.path, dest.path) != 0 {
            unlink(tmp.path)
        }
    }
}

// MARK: - Lock-screen pure helpers

/// Returns the centered origin for a lock card inside its container.
/// Used both at layout time and when resetting after a wrong-password shake so
/// rapid failed attempts can never drift the card off-center.
func centeredCardOrigin(containerSize: CGSize, cardSize: CGSize) -> CGPoint {
    CGPoint(
        x: (containerSize.width - cardSize.width) / 2,
        y: (containerSize.height - cardSize.height) / 2
    )
}

/// Decides whether a key event must be swallowed while the screen is locked.
func shouldBlockKeyEvent(flags: CGEventFlags, keyCode: Int64) -> Bool {
    let cmd = flags.contains(.maskCommand)
    let ctrl = flags.contains(.maskControl)
    let opt = flags.contains(.maskAlternate)

    // Cmd+Tab (48), Cmd+` (50), Cmd+Space (49), Cmd+Q (12), Cmd+W (13), Cmd+H (4), Cmd+M (46)
    if cmd && (keyCode == 48 || keyCode == 50 || keyCode == 49
        || keyCode == 12 || keyCode == 13 || keyCode == 4 || keyCode == 46) {
        return true
    }
    // Ctrl+Left/Right (123/124: switch Spaces), Ctrl+Down/Up (125/126: App Expose / Mission Control)
    if ctrl && (keyCode == 123 || keyCode == 124 || keyCode == 125 || keyCode == 126) {
        return true
    }
    // Cmd+Opt+Esc (Force Quit) and Escape (53), Mission Control key (160), Launchpad key (131)
    if (cmd && opt && keyCode == 53) || keyCode == 53 || keyCode == 160 || keyCode == 131 {
        return true
    }
    return false
}

enum PasswordValidationResult: Equatable {
    case valid(Settings)
    case error(String)
}

/// Validates and merges control-panel edits. Returns `.error` without modifying
/// settings when any password field is invalid, so callers (including Lock Now)
/// can refuse to proceed until validation passes.
func validateControlPanelSave(
    currentSettings: Settings,
    message: String,
    dimOpacity: Double,
    currentPasswordInput: String,
    newPasswordInput: String,
    confirmPasswordInput: String
) -> PasswordValidationResult {
    var updated = currentSettings
    let trimmedMsg = message.trimmingCharacters(in: .whitespacesAndNewlines)
    if !trimmedMsg.isEmpty { updated.message = trimmedMsg }
    updated.dimOpacity = dimOpacity

    if !newPasswordInput.isEmpty || !confirmPasswordInput.isEmpty || !currentPasswordInput.isEmpty {
        if currentPasswordInput != currentSettings.password {
            return .error("Current password is wrong")
        }
        if newPasswordInput.isEmpty {
            return .error("Enter a new password")
        }
        if newPasswordInput != confirmPasswordInput {
            return .error("New passwords do not match")
        }
        updated.password = newPasswordInput
    }
    return .valid(updated.sanitized())
}
