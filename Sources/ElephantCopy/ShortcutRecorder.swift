import AppKit
import ElephantCore

@MainActor
enum ShortcutRecorder {
    static func record(current: Shortcut) -> Shortcut? {
        let alert = NSAlert()
        alert.messageText = "Yeni kısayola bas"
        alert.informativeText = "Şu anki kısayol: \(current.display)\n⌃, ⌥ veya ⌘ tuşlarından en az biriyle birlikte bir tuşa bas."
        alert.addButton(withTitle: "Vazgeç").keyEquivalent = "\u{1b}"
        alert.addButton(withTitle: "Varsayılana Dön (\(Shortcut.standard.display))")
        var result: Shortcut?
        let monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            let shortcut = Shortcut(keyCode: UInt32(event.keyCode), modifiers: carbon(event.modifierFlags), key: event.charactersIgnoringModifiers ?? "")
            guard shortcut.isValid, !shortcut.key.isEmpty else { return event }
            result = shortcut
            NSApp.stopModal(withCode: .OK)
            return nil
        }
        NSApp.activate(ignoringOtherApps: true)
        let response = alert.runModal()
        if let monitor { NSEvent.removeMonitor(monitor) }
        if response == .alertSecondButtonReturn { return .standard }
        return result
    }

    private static func carbon(_ flags: NSEvent.ModifierFlags) -> UInt32 {
        [(NSEvent.ModifierFlags.command, Shortcut.command), (.shift, Shortcut.shift), (.option, Shortcut.option), (.control, Shortcut.control)]
            .filter { flags.contains($0.0) }.reduce(0) { $0 | $1.1 }
    }
}
