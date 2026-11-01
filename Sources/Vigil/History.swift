import Foundation

/// Results of past checks, so you can see warnings go away over time. Kept in Vigil's own folder in Application Support.
struct HistoryEntry: Codable, Identifiable {
    let date: Date
    /// IDs of the checks that needed attention, not counting those marked as intended.
    let warnings: [String]
    let scored: Int

    var id: Date { date }
}

enum History {
    static let limit = 200
    /// A result that didn't change is saved again only after this long, so the chart still shows quiet days.
    static let quietInterval: TimeInterval = 12 * 60 * 60

    static var file: URL {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Vigil")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("history.json")
    }

    static func load() -> [HistoryEntry] {
        guard let data = try? Data(contentsOf: file) else { return [] }
        return (try? JSONDecoder().decode([HistoryEntry].self, from: data)) ?? []
    }

    /// Adds a result when it differs from the last one, or the last one is old. Returns the updated history.
    static func record(_ entry: HistoryEntry, to entries: [HistoryEntry]) -> [HistoryEntry] {
        if let last = entries.last, Set(last.warnings) == Set(entry.warnings),
           entry.date.timeIntervalSince(last.date) < quietInterval {
            return entries
        }
        let updated = Array((entries + [entry]).suffix(limit))
        if let data = try? JSONEncoder().encode(updated) { try? data.write(to: file, options: .atomic) }
        return updated
    }

    static func clear() {
        try? FileManager.default.removeItem(at: file)
    }
}

/// Warnings you decided are fine, such as Screen Sharing you use on purpose.
/// A mark covers the check as it was; if what Vigil finds changes, for example a new background program, the warning comes back.
enum Intended {
    static let key = "intended"

    static var marks: [String: String] {
        get { UserDefaults.standard.dictionary(forKey: key) as? [String: String] ?? [:] }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }

    /// What a mark is tied to: the check and what it found, in a form that doesn't depend on the language.
    static func fingerprint(_ check: Check) -> String {
        ([check.id] + check.items.map { $0.path ?? $0.name }.sorted()).joined(separator: "\n")
    }
}
