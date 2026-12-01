import CoreGraphics
import Foundation

@main
struct VaultyTestRunner {
    static var passed = 0
    static var failed = 0

    static func expect(_ cond: Bool, _ msg: String, file: String = #file, line: Int = #line) {
        if cond {
            passed += 1
        } else {
            failed += 1
            fputs("FAIL \(file):\(line): \(msg)\n", stderr)
        }
    }

    static func main() {
        // 1. SettingsStore writes directory with 0700 and settings.json with 0600 permissions.
        do {
            let tmpDir = FileManager.default.temporaryDirectory
                .appendingPathComponent("vaulty-test-\(UUID().uuidString)", isDirectory: true)
            defer {
                SettingsStore.directoryOverride = nil
                try? FileManager.default.removeItem(at: tmpDir)
            }

            SettingsStore.directoryOverride = tmpDir
            let s = Settings(password: "top-secret-pw", message: "Locked", dimOpacity: 0.42)
            SettingsStore.save(s)

            let loaded = SettingsStore.load()
            expect(loaded == s, "SettingsStore roundtrip failed: \(loaded)")

            let dirAttrs = try FileManager.default.attributesOfItem(atPath: tmpDir.path)
            let dirMode = (dirAttrs[.posixPermissions] as? NSNumber)?.intValue ?? 0
            expect((dirMode & 0o777) == 0o700, "Expected dir mode 0700, got \(String(dirMode & 0o777, radix: 8))")

            let fileAttrs = try FileManager.default.attributesOfItem(atPath: SettingsStore.fileURL.path)
            let fileMode = (fileAttrs[.posixPermissions] as? NSNumber)?.intValue ?? 0
            expect((fileMode & 0o777) == 0o600, "Expected file mode 0600, got \(String(fileMode & 0o777, radix: 8))")

            let leftover = try FileManager.default.contentsOfDirectory(atPath: tmpDir.path)
                .filter { $0.hasSuffix(".tmp") }
            expect(leftover.isEmpty, "Leftover temp files: \(leftover)")
        } catch {
            expect(false, "SettingsStore test threw: \(error)")
        }

        // 2. ControlPanel save validation rejects bad password edits so Lock Now will not proceed.
        do {
            let cur = Settings(password: "oldpass", message: "WIP", dimOpacity: 0.28)
            let wrongCur = validateControlPanelSave(
                currentSettings: cur,
                message: "WIP",
                dimOpacity: 0.28,
                currentPasswordInput: "wrong",
                newPasswordInput: "newpass",
                confirmPasswordInput: "newpass"
            )
            expect(wrongCur == .error("Current password is wrong"), "Expected wrong current password error, got \(wrongCur)")

            let mismatch = validateControlPanelSave(
                currentSettings: cur,
                message: "WIP",
                dimOpacity: 0.28,
                currentPasswordInput: "oldpass",
                newPasswordInput: "newpass",
                confirmPasswordInput: "different"
            )
            expect(mismatch == .error("New passwords do not match"), "Expected mismatch error, got \(mismatch)")

            let emptyNew = validateControlPanelSave(
                currentSettings: cur,
                message: "WIP",
                dimOpacity: 0.28,
                currentPasswordInput: "oldpass",
                newPasswordInput: "",
                confirmPasswordInput: ""
            )
            expect(emptyNew == .error("Enter a new password"), "Expected empty new password error, got \(emptyNew)")

            let ok = validateControlPanelSave(
                currentSettings: cur,
                message: "  Busy  ",
                dimOpacity: 0.5,
                currentPasswordInput: "oldpass",
                newPasswordInput: "newpass",
                confirmPasswordInput: "newpass"
            )
            expect(
                ok == .valid(Settings(password: "newpass", message: "Busy", dimOpacity: 0.5)),
                "Expected valid updated settings, got \(ok)"
            )
        }

        // 3. centeredCardOrigin always computes deterministic center regardless of prior shake offset.
        do {
            let origin = centeredCardOrigin(
                containerSize: CGSize(width: 1440, height: 900),
                cardSize: CGSize(width: 400, height: 220)
            )
            expect(origin == CGPoint(x: 520, y: 340), "Unexpected centered origin: \(origin)")
        }

        // 4. shouldBlockKeyEvent blocks Spaces switching (Ctrl+Left/Right), Mission Control, Cmd+M, etc.
        do {
            expect(shouldBlockKeyEvent(flags: .maskControl, keyCode: 123), "Ctrl+Left (Spaces) should be blocked")
            expect(shouldBlockKeyEvent(flags: .maskControl, keyCode: 124), "Ctrl+Right (Spaces) should be blocked")
            expect(shouldBlockKeyEvent(flags: .maskControl, keyCode: 125), "Ctrl+Down should be blocked")
            expect(shouldBlockKeyEvent(flags: .maskControl, keyCode: 126), "Ctrl+Up should be blocked")
            expect(shouldBlockKeyEvent(flags: .maskCommand, keyCode: 46), "Cmd+M (minimize) should be blocked")
            expect(shouldBlockKeyEvent(flags: .maskCommand, keyCode: 48), "Cmd+Tab should be blocked")
            expect(shouldBlockKeyEvent(flags: [], keyCode: 160), "Mission Control key should be blocked")
            expect(shouldBlockKeyEvent(flags: [], keyCode: 131), "Launchpad key should be blocked")
            expect(!shouldBlockKeyEvent(flags: [], keyCode: 0), "Plain 'a' key should NOT be blocked")
            expect(!shouldBlockKeyEvent(flags: .maskShift, keyCode: 0), "Shift+'A' key should NOT be blocked")
            expect(!shouldBlockKeyEvent(flags: [], keyCode: 36), "Return key should NOT be blocked")
        }

        print("VaultyTests: \(passed) passed, \(failed) failed")
        if failed > 0 {
            exit(1)
        }
    }
}
