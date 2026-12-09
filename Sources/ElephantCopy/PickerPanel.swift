import AppKit
import ElephantCore

final class PickerPanel: NSPanel, NSTableViewDataSource, NSTableViewDelegate, NSSearchFieldDelegate {
    private let history: History
    private let onPick: (Clip) -> Void
    private var rows: [Clip] = []
    private var lastQuery = ""
    private let search = NSSearchField()
    private let table = NSTableView()

    init(history: History, onPick: @escaping (Clip) -> Void) {
        self.history = history
        self.onPick = onPick
        let size = NSRect(x: 0, y: 0, width: 420, height: 360)
        super.init(contentRect: size, styleMask: [.borderless], backing: .buffered, defer: false)
        level = .popUpMenu
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true

        let background = NSVisualEffectView(frame: size)
        background.material = .menu
        background.state = .active
        background.wantsLayer = true
        background.layer?.cornerRadius = 10
        background.layer?.masksToBounds = true
        background.autoresizingMask = [.width, .height]
        contentView = background

        search.frame = NSRect(x: 8, y: size.height - 36, width: size.width - 16, height: 28)
        search.autoresizingMask = [.width, .minYMargin]
        search.placeholderString = "Ara…"
        search.delegate = self
        background.addSubview(search)

        let column = NSTableColumn(identifier: .init("text"))
        column.width = size.width - 16
        table.addTableColumn(column)
        table.headerView = nil
        table.rowHeight = 22
        table.dataSource = self
        table.delegate = self
        table.target = self
        table.doubleAction = #selector(pickSelected)
        table.refusesFirstResponder = true

        let scroll = NSScrollView(frame: NSRect(x: 0, y: 0, width: size.width, height: size.height - 44))
        scroll.autoresizingMask = [.width, .height]
        scroll.documentView = table
        scroll.hasVerticalScroller = true
        scroll.drawsBackground = false
        table.backgroundColor = .clear
        background.addSubview(scroll)
    }

    override var canBecomeKey: Bool { true }

    override func resignKey() {
        super.resignKey()
        orderOut(nil)
    }

    func show(at point: NSPoint) {
        search.stringValue = ""
        lastQuery = ""
        reload()
        let screen = NSScreen.screens.first { NSMouseInRect(point, $0.frame, false) } ?? NSScreen.main
        var origin = NSPoint(x: point.x, y: point.y - frame.height)
        if let visible = screen?.visibleFrame {
            origin.x = min(max(origin.x, visible.minX), visible.maxX - frame.width)
            origin.y = min(max(origin.y, visible.minY), visible.maxY - frame.height)
        }
        setFrameOrigin(origin)
        makeKeyAndOrderFront(nil)
        makeFirstResponder(search)
    }

    private func reload() {
        rows = history.filtered(search.stringValue)
        table.reloadData()
        if !rows.isEmpty { table.selectRowIndexes([0], byExtendingSelection: false) }
    }

    @objc private func pickSelected() {
        let row = table.clickedRow >= 0 ? table.clickedRow : table.selectedRow
        pick(row)
    }

    private func pick(_ row: Int) {
        guard rows.indices.contains(row) else { return }
        onPick(rows[row])
    }

    private func moveSelection(by delta: Int) {
        guard !rows.isEmpty else { return }
        let row = min(max(table.selectedRow + delta, 0), rows.count - 1)
        table.selectRowIndexes([row], byExtendingSelection: false)
        table.scrollRowToVisible(row)
    }

    func controlTextDidChange(_ obj: Notification) {
        let query = search.stringValue
        if lastQuery.isEmpty, query.count == 1, let n = Int(query), (1...9).contains(n) {
            search.stringValue = ""
            pick(n - 1)
            return
        }
        lastQuery = query
        reload()
    }

    func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
        switch selector {
        case #selector(NSResponder.moveUp(_:)): moveSelection(by: -1)
        case #selector(NSResponder.moveDown(_:)): moveSelection(by: 1)
        case #selector(NSResponder.insertNewline(_:)): pick(table.selectedRow)
        case #selector(NSResponder.cancelOperation(_:)): orderOut(nil); NSApp.hide(nil)
        default: return false
        }
        return true
    }

    func numberOfRows(in tableView: NSTableView) -> Int { rows.count }

    func tableView(_ tableView: NSTableView, heightOfRow row: Int) -> CGFloat {
        if case .image = rows[row] { return 64 }
        return 22
    }

    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let number = row < 9 ? "\(row + 1)  " : "     "
        switch rows[row] {
        case .text(let text):
            let label = NSTextField(labelWithString: number + preview(text))
            label.lineBreakMode = .byTruncatingTail
            return label
        case .image(let name):
            let imageView = NSImageView(image: NSImage(byReferencing: history.imageURL(name)))
            imageView.imageScaling = .scaleProportionallyDown
            imageView.imageAlignment = .alignLeft
            imageView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            imageView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
            imageView.heightAnchor.constraint(equalToConstant: 56).isActive = true
            imageView.widthAnchor.constraint(lessThanOrEqualToConstant: 240).isActive = true
            let stack = NSStackView(views: [NSTextField(labelWithString: number), imageView])
            stack.alignment = .centerY
            return stack
        }
    }
}
