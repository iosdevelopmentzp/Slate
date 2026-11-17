import Foundation

package enum TaskLogArchivePolicy {
    package static let keptEntries = 20
    package static let linkPrefix = "Older entries: "

    package static func title(forTask title: String, ticket: String?) -> String {
        "\(ticket ?? title) Log archive"
    }

    package static func split(_ section: String, archive title: String, keeping count: Int = keptEntries) -> (archived: [String], section: String)? {
        let (lead, entries) = entries(of: section)
        guard entries.count > count else { return nil }
        let link = linkPrefix + "[[\(title)]]"
        let others = lead.filter { $0.trimmingCharacters(in: .whitespaces).isEmpty == false && $0.hasPrefix(linkPrefix) == false }
        let kept = entries.suffix(count).joined(separator: "\n")
        let head = ([link] + others).joined(separator: "\n")
        return (Array(entries.prefix(entries.count - count)), head + "\n\n" + kept)
    }

    package static func entries(of section: String) -> (lead: [String], entries: [String]) {
        var lead: [String] = []
        var entries: [[String]] = []
        for line in section.components(separatedBy: "\n") {
            if isEntryStart(line) {
                entries.append([line])
            } else if entries.isEmpty {
                lead.append(line)
            } else {
                entries[entries.count - 1].append(line)
            }
        }
        return (lead, entries.map { $0.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines) })
    }

    package static func missing(_ entries: [String], in archive: String) -> [String] {
        let present = Set(self.entries(of: archive).entries)
        return entries.filter { present.contains($0) == false }
    }

    private static func isEntryStart(_ line: String) -> Bool {
        line.hasPrefix("- ") || line.hasPrefix("* ") || line.hasPrefix("+ ")
    }
}
