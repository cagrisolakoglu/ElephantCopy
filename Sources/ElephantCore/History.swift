import CryptoKit
import Foundation

public enum Clip: Codable, Equatable, ExpressibleByStringLiteral {
    case text(String)
    case image(String)

    public init(stringLiteral value: String) { self = .text(value) }
}

public final class History {
    public private(set) var items: [Clip]
    public let imagesDir: URL
    private let fileURL: URL
    private let limit: Int
    private let maxBytes = 1_000_000
    private let maxImageBytes = 20_000_000

    public static var defaultURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ElephantCopy")
        return dir.appendingPathComponent("history.json")
    }

    public init(fileURL: URL, limit: Int = 500) {
        self.fileURL = fileURL
        self.limit = limit
        imagesDir = fileURL.deletingLastPathComponent().appendingPathComponent("images")
        guard let data = try? Data(contentsOf: fileURL) else { items = []; return }
        if let decoded = try? JSONDecoder().decode([Clip].self, from: data) {
            items = decoded
        } else if let old = try? JSONDecoder().decode([String].self, from: data) {
            items = old.map(Clip.text)
        } else {
            items = []
            let stamp = Int(Date().timeIntervalSince1970)
            let backup = fileURL.deletingLastPathComponent().appendingPathComponent("history.corrupt-\(stamp).json")
            try? FileManager.default.moveItem(at: fileURL, to: backup)
        }
    }

    public func add(_ text: String) {
        guard text.utf8.count <= maxBytes, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        push(.text(text))
    }

    public func addImage(_ png: Data) {
        guard !png.isEmpty, png.count <= maxImageBytes else { return }
        let name = SHA256.hash(data: png).map { String(format: "%02x", $0) }.joined() + ".png"
        let url = imageURL(name)
        if !FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.createDirectory(at: imagesDir, withIntermediateDirectories: true)
            guard (try? png.write(to: url, options: .atomic)) != nil else { return }
        }
        push(.image(name))
    }

    public func move(_ clip: Clip) {
        push(clip)
    }

    public func imageURL(_ name: String) -> URL {
        imagesDir.appendingPathComponent(name)
    }

    public func remove(at index: Int) {
        guard items.indices.contains(index) else { return }
        deleteFile(of: items.remove(at: index))
        save()
    }

    public func clear() {
        items.forEach(deleteFile)
        items.removeAll()
        save()
    }

    public func filtered(_ query: String) -> [Clip] {
        guard !query.isEmpty else { return items }
        let q = searchKey(query)
        return items.filter {
            if case .text(let t) = $0 { return searchKey(t).contains(q) }
            return false
        }
    }

    private func push(_ clip: Clip) {
        items.removeAll { $0 == clip }
        items.insert(clip, at: 0)
        while items.count > limit { deleteFile(of: items.removeLast()) }
        save()
    }

    private func deleteFile(of clip: Clip) {
        if case .image(let name) = clip { try? FileManager.default.removeItem(at: imageURL(name)) }
    }

    private func searchKey(_ s: String) -> String {
        let tr = Locale(identifier: "tr_TR")
        return s.lowercased(with: tr)
            .replacingOccurrences(of: "ı", with: "i")
            .folding(options: .diacriticInsensitive, locale: tr)
    }

    private func save() {
        try? FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? JSONEncoder().encode(items).write(to: fileURL, options: .atomic)
    }
}

public func preview(_ text: String) -> String {
    let flat = text.prefix(201).split(whereSeparator: \.isNewline).joined(separator: " ")
    return flat.count > 200 ? String(flat.prefix(200)) + "…" : flat
}
