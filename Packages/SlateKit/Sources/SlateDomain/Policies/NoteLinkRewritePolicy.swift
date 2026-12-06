import Foundation

package enum NoteLinkRewritePolicy {
    package static func rewrite(_ text: String, at old: VaultPath, now new: VaultPath, moves: NoteMoveMap) -> String {
        guard moves.isEmpty == false || old != new else { return text }
        guard text.contains("](") || text.contains("[[") else { return text }
        var lines = text.components(separatedBy: "\n")
        var changed = false
        for line in MarkdownText.proseLines(of: text) where line.text.contains("](") || line.text.contains("[[") {
            let rewritten = rewrite(line, at: old, now: new, moves: moves)
            guard rewritten != line.text else { continue }
            lines[line.index] = rewritten
            changed = true
        }
        return changed ? lines.joined(separator: "\n") : text
    }

    package static func relativePath(from note: VaultPath, to target: VaultPath) -> String {
        let from = Array(note.components.dropLast())
        let to = target.components
        var common = 0
        while common < from.count, common < to.count - 1, StemPolicy.isSame(from[common], to[common]) {
            common += 1
        }
        let up = Array(repeating: "..", count: from.count - common)
        return (up + to[common...]).joined(separator: "/")
    }

    private static func rewrite(_ line: MarkdownText.ProseLine, at old: VaultPath, now new: VaultPath, moves: NoteMoveMap) -> String {
        let ns = line.text as NSString
        let whole = NSRange(location: 0, length: ns.length)
        var replacements: [(range: NSRange, text: String)] = []
        for match in markdownLink.matches(in: line.text, range: whole) where line.isInCode(match.range) == false {
            let range = match.range(at: 1)
            guard let destination = destination(ns.substring(with: range), at: old, now: new, moves: moves) else { continue }
            replacements.append((range, destination))
        }
        for match in wikilink.matches(in: line.text, range: whole) where line.isInCode(match.range) == false {
            let range = match.range(at: 1)
            guard replacements.contains(where: { NSIntersectionRange($0.range, range).length > 0 }) == false,
                  let inner = wikilinkInner(ns.substring(with: range), moves: moves)
            else { continue }
            replacements.append((range, inner))
        }
        guard replacements.isEmpty == false else { return line.text }
        var result = line.text as NSString
        for replacement in replacements.sorted(by: { $0.range.location > $1.range.location }) {
            result = result.replacingCharacters(in: replacement.range, with: replacement.text) as NSString
        }
        return result as String
    }

    private static func destination(_ raw: String, at old: VaultPath, now new: VaultPath, moves: NoteMoveMap) -> String? {
        let angled = raw.hasPrefix("<") && raw.hasSuffix(">")
        let link = angled ? String(raw.dropFirst().dropLast()) : raw
        let parts = link.split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false)
        let path = String(parts[0])
        let fragment = parts.count > 1 ? "#" + parts[1] : ""
        let decoded = path.removingPercentEncoding ?? path
        guard decoded.lowercased().hasSuffix(".md"), decoded.contains(":") == false else { return nil }
        guard let resolved = AttachmentPolicy.vaultPath(ofLink: path, from: old) else { return nil }
        let target = VaultPath(rawValue: resolved)
        let wanted = moves.target(of: target) ?? target
        if let now = AttachmentPolicy.vaultPath(ofLink: path, from: new), StemPolicy.isSame(now, wanted.rawValue) { return nil }
        let relative = relativePath(from: new, to: wanted)
        return angled ? "<\(relative)\(fragment)>" : encoded(relative) + fragment
    }

    private static func wikilinkInner(_ inner: String, moves: NoteMoveMap) -> String? {
        let target = WikilinkPolicy.parse(inner)
        guard let space = target.space, let move = moves.move(space: space, stem: target.stem), let newSpace = move.new.space else { return nil }
        guard StemPolicy.isSame(newSpace.rawValue, space) == false || StemPolicy.isSame(move.new.stem, target.stem) == false else { return nil }
        let pipe = inner.firstIndex(of: "|")
        let beforeAlias = pipe.map { String(inner[..<$0]) } ?? inner
        let alias = pipe.map { String(inner[$0...]) } ?? ""
        let heading = beforeAlias.firstIndex(of: "#").map { String(beforeAlias[$0...]) } ?? ""
        return "\(newSpace.rawValue)/\(move.new.stem)" + heading + alias
    }

    private static func encoded(_ path: String) -> String {
        var result = ""
        for character in path {
            switch character {
            case "%": result += "%25"
            case " ": result += "%20"
            case "(": result += "%28"
            case ")": result += "%29"
            case "<": result += "%3C"
            case ">": result += "%3E"
            case "#": result += "%23"
            default: result.append(character)
            }
        }
        return result
    }

    private static let markdownLink = try! NSRegularExpression(pattern: #"(?<!!)\[[^\]\n]*\]\(\s*(<[^<>\n]+>|[^()<>\s]+|[^()<>\n]+?\.md(?:#[^()<>\n]*)?)(?:\s+"[^"\n]*")?\s*\)"#)
    private static let wikilink = try! NSRegularExpression(pattern: #"\[\[([^\[\]\n]+?)\]\]"#)
}
