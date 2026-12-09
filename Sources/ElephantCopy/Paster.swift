import AppKit

enum Paster {
    @MainActor static func paste(_ object: NSPasteboardWriting, into app: NSRunningApplication?) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.writeObjects([object])
        app?.activate()
        guard AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary) else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            let source = CGEventSource(stateID: .combinedSessionState)
            for down in [true, false] {
                let event = CGEvent(keyboardEventSource: source, virtualKey: 9, keyDown: down)
                event?.flags = .maskCommand
                event?.post(tap: .cghidEventTap)
            }
        }
    }
}
