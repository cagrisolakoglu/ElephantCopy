import AppKit

@MainActor
final class ClipboardWatcher {
    var ignoreNextChange = false
    private let onText: (String) -> Void
    private let onImage: (Data) -> Void
    private var lastChange = -1
    private var timer: Timer?
    private static let skipped: Set<String> = ["org.nspasteboard.ConcealedType", "org.nspasteboard.TransientType"]

    init(onText: @escaping (String) -> Void, onImage: @escaping (Data) -> Void) {
        self.onText = onText
        self.onImage = onImage
    }

    func start() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in MainActor.assumeIsolated { self?.poll() } }
    }

    func poll() {
        let pb = NSPasteboard.general
        guard pb.changeCount != lastChange else { return }
        lastChange = pb.changeCount
        if ignoreNextChange { ignoreNextChange = false; return }
        let types = Set((pb.types ?? []).map(\.rawValue))
        guard types.isDisjoint(with: Self.skipped) else { return }
        if let text = pb.string(forType: .string) {
            onText(text)
        } else if let png = pb.data(forType: .png) ?? pb.data(forType: .tiff).flatMap({ NSBitmapImageRep(data: $0)?.representation(using: .png, properties: [:]) }) {
            onImage(png)
        }
    }
}
