import Foundation
import ElephantCore

var failures = 0
var count = 0

@MainActor func check(_ ok: Bool, _ name: String) {
    count += 1
    if !ok { failures += 1; print("FAIL: \(name)") }
}

func tempURL() -> URL {
    FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString)
        .appendingPathComponent("history.json")
}

do {
    let h = History(fileURL: tempURL())
    h.add("a"); h.add("b")
    check(h.items == ["b", "a"], "addPutsNewestFirst")
}

do {
    let h = History(fileURL: tempURL())
    h.add("a"); h.add("b"); h.add("a")
    check(h.items == ["a", "b"], "duplicateMovesToTop")
}

do {
    let h = History(fileURL: tempURL())
    h.add(""); h.add("  \n")
    check(h.items.isEmpty, "ignoresBlank")
}

do {
    let h = History(fileURL: tempURL(), limit: 3)
    for i in 1...5 { h.add("\(i)") }
    check(h.items == ["5", "4", "3"], "respectsLimit")
}

do {
    let url = tempURL()
    History(fileURL: url).add("x")
    check(History(fileURL: url).items == ["x"], "persistsAcrossInstances")
}

do {
    let url = tempURL()
    try! FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try! Data("{bozuk".utf8).write(to: url)
    check(History(fileURL: url).items.isEmpty, "corruptFileStartsEmpty")
}

do {
    let h = History(fileURL: tempURL())
    h.add("İstanbul"); h.add("Ankara")
    check(h.filtered("istanbul") == ["İstanbul"], "filter istanbul")
    check(h.filtered("ISTANBUL") == ["İstanbul"], "filter ISTANBUL")
    check(h.filtered("ankara") == ["Ankara"], "filter ankara")
    check(h.filtered("") == h.items, "filter empty")
}

do {
    check(preview("a\nb") == "a b", "preview flattens")
    check(preview(String(repeating: "x", count: 1000)).count <= 201, "preview truncates")
}

do {
    let h = History(fileURL: tempURL())
    h.add("a"); h.add("b")
    h.remove(at: 0)
    check(h.items == ["a"], "remove")
    h.clear()
    check(h.items.isEmpty, "clear")
}

do {
    let url = tempURL()
    try! FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try! Data("{bozuk".utf8).write(to: url)
    History(fileURL: url).add("yeni")
    let siblings = try! FileManager.default.contentsOfDirectory(atPath: url.deletingLastPathComponent().path)
    check(siblings.contains { $0.hasPrefix("history.corrupt-") }, "corrupt file kept as backup")
}

do {
    let h = History(fileURL: tempURL())
    h.add(String(repeating: "x", count: 1_000_001))
    check(h.items.isEmpty, "skips items over 1 MB")
}

func imageFiles(_ h: History) -> [String] {
    (try? FileManager.default.contentsOfDirectory(atPath: h.imagesDir.path)) ?? []
}

do {
    let h = History(fileURL: tempURL())
    let png = Data([0x89, 0x50, 0x4E, 0x47, 1, 2, 3])
    h.add("metin")
    h.addImage(png)
    h.addImage(png)
    check(h.items.count == 2, "same image stored once")
    if case .image(let name) = h.items.first {
        check((try? Data(contentsOf: h.imageURL(name))) == png, "image file written")
    } else {
        check(false, "image is newest")
    }
    check(h.filtered("met") == ["metin"], "search skips images")
    check(h.filtered("").count == 2, "empty search shows images")
    h.clear()
    check(imageFiles(h).isEmpty, "clear deletes image files")
}

do {
    let h = History(fileURL: tempURL(), limit: 2)
    h.addImage(Data([1]))
    h.add("a"); h.add("b")
    check(h.items == ["b", "a"], "image pushed out by limit")
    check(imageFiles(h).isEmpty, "pushed out image file deleted")
}

do {
    let h = History(fileURL: tempURL())
    h.addImage(Data([1])); h.addImage(Data([2]))
    h.remove(at: 0)
    check(imageFiles(h).count == 1, "remove deletes only that image file")
}

do {
    let url = tempURL()
    try! FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try! JSONEncoder().encode(["eski1", "eski2"]).write(to: url)
    check(History(fileURL: url).items == ["eski1", "eski2"], "old text-only history loads")
}

do {
    let url = tempURL()
    let h = History(fileURL: url)
    h.addImage(Data([7])); h.add("t")
    check(History(fileURL: url).items == h.items, "mixed history persists")
}

do {
    check(Shortcut.standard.display == "⌃`", "standard shortcut is control backtick")
    let all = Shortcut(keyCode: 40, modifiers: 256 | 512 | 2048 | 4096, key: "k")
    check(all.display == "⌃⌥⇧⌘K", "display orders modifiers like macOS menus")
    check(!Shortcut(keyCode: 40, modifiers: 512, key: "k").isValid, "shift alone is not a valid shortcut")
    check(Shortcut(keyCode: 40, modifiers: 2048, key: "k").isValid, "option is a valid shortcut")
    let d = UserDefaults(suiteName: UUID().uuidString)!
    check(Shortcut.load(from: d) == .standard, "missing shortcut falls back to standard")
    all.save(to: d)
    check(Shortcut.load(from: d) == all, "shortcut persists")
    d.set(Data([1, 2]), forKey: Shortcut.defaultsKey)
    check(Shortcut.load(from: d) == .standard, "corrupt shortcut falls back to standard")
}

print(failures == 0 ? "OK \(count) checks" : "FAILED \(failures)/\(count)")
exit(failures == 0 ? 0 : 1)
