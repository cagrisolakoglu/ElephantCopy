import AppKit
import ElephantCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let history = History(fileURL: History.defaultURL)
    private var statusItem: NSStatusItem!
    private var hotKey: HotKey?
    private var shortcut = Shortcut.load(from: .standard)
    private let showItem = NSMenuItem(title: "", action: #selector(showPicker), keyEquivalent: "")
    private var previousApp: NSRunningApplication?
    private lazy var picker = PickerPanel(history: history) { [weak self] in self?.pick($0) }
    private lazy var watcher = ClipboardWatcher(
        onText: { [weak self] in self?.history.add($0) },
        onImage: { [weak self] in self?.history.addImage($0) }
    )

    func applicationDidFinishLaunching(_ notification: Notification) {
        let me = NSRunningApplication.current
        if NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "").contains(where: { $0 != me }) {
            NSApp.terminate(nil)
            return
        }
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = MenuIcon.elephant()
        statusItem.button?.setAccessibilityLabel("ElephantCopy")
        let menu = NSMenu()
        menu.addItem(showItem)
        menu.addItem(withTitle: "Geçmişi Temizle", action: #selector(clearHistory), keyEquivalent: "")
        menu.addItem(withTitle: "Kısayolu Değiştir…", action: #selector(changeShortcut), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Çıkış", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem.menu = menu
        watcher.start()
        if !register(shortcut) {
            _ = ask("\(shortcut.display) kısayolu kaydedilemedi", "Başka bir uygulama bu kısayolu kullanıyor olabilir. Menüden \"Kısayolu Değiştir…\" ile başka bir kısayol seçebilirsin.", buttons: ["Tamam"])
        }
    }

    private func register(_ new: Shortcut) -> Bool {
        hotKey?.unregister()
        hotKey = HotKey(keyCode: new.keyCode, modifiers: new.modifiers) { [weak self] in self?.showPicker() }
        showItem.title = "Geçmişi Göster  \(new.display)"
        return hotKey?.registered == true
    }

    @objc func changeShortcut() {
        hotKey?.unregister()
        guard let new = ShortcutRecorder.record(current: shortcut) else {
            _ = register(shortcut)
            return
        }
        if register(new) {
            shortcut = new
            new.save(to: .standard)
        } else {
            _ = register(shortcut)
            _ = ask("\(new.display) kısayolu kaydedilemedi", "Başka bir uygulama bu kısayolu kullanıyor olabilir. \(shortcut.display) kısayolu kullanılmaya devam ediyor.", buttons: ["Tamam"])
        }
    }

    @objc func showPicker() {
        let front = NSWorkspace.shared.frontmostApplication
        if front?.processIdentifier != ProcessInfo.processInfo.processIdentifier { previousApp = front }
        NSApp.activate(ignoringOtherApps: true)
        picker.show(at: NSEvent.mouseLocation)
    }

    private func pick(_ clip: Clip) {
        let object: NSPasteboardWriting
        switch clip {
        case .text(let text): object = text as NSString
        case .image(let name):
            guard let image = NSImage(contentsOf: history.imageURL(name)) else { return }
            object = image
        }
        picker.orderOut(nil)
        watcher.poll()
        watcher.ignoreNextChange = true
        history.move(clip)
        Paster.paste(object, into: previousApp)
    }

    @objc func clearHistory() {
        guard ask("Geçmiş temizlensin mi?", "Kayıtlı tüm metinler ve resimler silinecek. Bu geri alınamaz.", buttons: ["Temizle", "Vazgeç"]) else { return }
        history.clear()
    }

    private func ask(_ title: String, _ text: String, buttons: [String]) -> Bool {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = text
        buttons.forEach { alert.addButton(withTitle: $0) }
        NSApp.activate(ignoringOtherApps: true)
        return alert.runModal() == .alertFirstButtonReturn
    }
}
