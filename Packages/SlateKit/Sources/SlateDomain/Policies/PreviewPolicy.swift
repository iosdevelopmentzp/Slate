import Foundation

package enum PreviewPolicy {
    package static let maxLength = 200
    package static let separator = " · "

    package static func preview(of body: String) -> String {
        let joined = blocks(of: body, includingCode: false, upTo: maxLength).joined(separator: separator)
        guard joined.count > maxLength else { return joined }
        return String(joined.prefix(maxLength)).trimmingCharacters(in: cutEnd)
    }

    package static func searchText(of body: String) -> String {
        blocks(of: body, includingCode: true, upTo: nil).joined(separator: "\n")
    }

    static func blocks(of body: String, includingCode: Bool, upTo limit: Int?) -> [String] {
        var blocks: [String] = []
        var current: [String] = []
        var length = 0
        var inQuote = false
        func close() {
            guard current.isEmpty == false else { return }
            let block = current.joined(separator: " ")
            current = []
            blocks.append(block)
            length += block.utf16.count + separator.utf16.count
        }
        MarkdownText.walkLines(of: body) { kind, raw in
            switch kind {
            case .fence:
                close()
            case .code:
                let code = raw.trimmingCharacters(in: .whitespacesAndNewlines)
                if includingCode, code.isEmpty == false {
                    current.append(code)
                }
            case .prose:
                let line = classify(raw)
                if line.startsBlock || line.quoted != inQuote {
                    close()
                }
                if let text = line.text.map(inlineText), text.isEmpty == false {
                    current.append(text)
                }
                if line.endsBlock {
                    close()
                }
                inQuote = line.quoted
            }
            return limit.map { length <= $0 } ?? true
        }
        close()
        return blocks
    }

    static func plainText(of line: String) -> String {
        classify(line).text.map(inlineText) ?? ""
    }

    private static func inlineText(_ line: String) -> String {
        let marks = Mark.scan(line)
        guard marks != 0 else { return line }
        let escaped = marks & Mark.backslash != 0
        var text = escaped ? protectingEscapes(line) : line
        var changed = false
        for rule in rules where marks & rule.mark != 0 {
            text = rule.regex.stringByReplacingMatches(in: text, range: NSRange(location: 0, length: (text as NSString).length), withTemplate: rule.template)
            changed = true
        }
        if escaped {
            text = restoringEscapes(text)
        }
        guard changed || marks & Mark.space != 0 else { return text }
        return text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private enum Mark {
        static let bang: UInt16 = 1 << 0
        static let bracket: UInt16 = 1 << 1
        static let angle: UInt16 = 1 << 2
        static let equal: UInt16 = 1 << 3
        static let star: UInt16 = 1 << 4
        static let underscore: UInt16 = 1 << 5
        static let tilde: UInt16 = 1 << 6
        static let tick: UInt16 = 1 << 7
        static let backslash: UInt16 = 1 << 8
        static let space: UInt16 = 1 << 9

        static func scan(_ line: String) -> UInt16 {
            var mask: UInt16 = 0
            var afterSpace = false
            for byte in line.utf8 {
                switch byte {
                case UInt8(ascii: "!"): mask |= bang
                case UInt8(ascii: "["): mask |= bracket
                case UInt8(ascii: "<"): mask |= angle
                case UInt8(ascii: "="): mask |= equal
                case UInt8(ascii: "*"): mask |= star
                case UInt8(ascii: "_"): mask |= underscore
                case UInt8(ascii: "~"): mask |= tilde
                case UInt8(ascii: "`"): mask |= tick
                case UInt8(ascii: "\\"): mask |= backslash
                case UInt8(ascii: " ") where afterSpace, UInt8(ascii: "\t"), 0x0B, 0x0C, 0x0D: mask |= space
                default: break
                }
                afterSpace = byte == UInt8(ascii: " ")
            }
            return mask
        }
    }

    private struct Line {
        var text: String?
        var quoted = false
        var startsBlock = false
        var endsBlock = false
    }

    private static func classify(_ raw: String) -> Line {
        var text = Substring(raw.trimmingCharacters(in: .whitespacesAndNewlines))
        var quoted = false
        while text.first == ">" {
            text = text.dropFirst().drop { $0 == " " || $0 == "\t" }
            quoted = true
        }
        guard text.isEmpty == false else { return Line(text: nil, quoted: quoted, endsBlock: true) }
        let line = String(text)
        if quoted, line.hasPrefix("[!"), let rest = remainder(of: line, after: calloutMark) {
            return Line(text: rest, quoted: quoted, startsBlock: true, endsBlock: true)
        }
        if line.hasPrefix("#"), let rest = remainder(of: line, after: headingMark) {
            return Line(text: rest, quoted: quoted, startsBlock: true, endsBlock: true)
        }
        if let first = line.first, "-*_".contains(first), remainder(of: line, after: ruleMark) == "" {
            return Line(text: nil, quoted: quoted, startsBlock: true, endsBlock: true)
        }
        if let first = line.first, "-*+0123456789".contains(first), let rest = remainder(of: line, after: itemMark) {
            return Line(text: rest, quoted: quoted, startsBlock: true)
        }
        if line.first == "|" {
            return Line(text: tableCells(line), quoted: quoted, startsBlock: true, endsBlock: true)
        }
        return Line(text: line, quoted: quoted)
    }

    private static func remainder(of line: String, after mark: NSRegularExpression) -> String? {
        let ns = line as NSString
        guard let match = mark.firstMatch(in: line, options: .anchored, range: NSRange(location: 0, length: ns.length)) else { return nil }
        return ns.substring(from: match.range.upperBound)
    }

    private static func tableCells(_ row: String) -> String? {
        guard remainder(of: row, after: tableDivider) != "" else { return nil }
        return row.split(separator: "|").map { $0.trimmingCharacters(in: .whitespaces) }.filter { $0.isEmpty == false }.joined(separator: " ")
    }

    private static func protectingEscapes(_ line: String) -> String {
        guard line.contains("\\") else { return line }
        var result = String.UnicodeScalarView()
        var escaping = false
        for scalar in line.unicodeScalars {
            if escaping, scalar.isASCII, CharacterSet.punctuationCharacters.union(.symbols).contains(scalar), let shifted = Unicode.Scalar(escapeBase + scalar.value) {
                result.append(shifted)
                escaping = false
                continue
            }
            if escaping {
                result.append("\\")
            }
            escaping = scalar == "\\" && escaping == false
            if escaping == false {
                result.append(scalar)
            }
        }
        if escaping {
            result.append("\\")
        }
        return String(result)
    }

    private static func restoringEscapes(_ text: String) -> String {
        guard text.unicodeScalars.contains(where: { (escapeBase..<escapeBase + 128).contains($0.value) }) else { return text }
        var result = String.UnicodeScalarView()
        for scalar in text.unicodeScalars {
            if (escapeBase..<escapeBase + 128).contains(scalar.value), let original = Unicode.Scalar(scalar.value - escapeBase) {
                result.append(original)
            } else {
                result.append(scalar)
            }
        }
        return String(result)
    }

    private static let escapeBase: UInt32 = 0xE000
    private static let cutEnd = CharacterSet.whitespaces.union(CharacterSet(charactersIn: "·"))
    private static let calloutMark = try! NSRegularExpression(pattern: #"\[![A-Za-z0-9_-]+\][+-]?[ \t]*"#)
    private static let headingMark = try! NSRegularExpression(pattern: #"#{1,6}(?:[ \t]+|$)"#)
    private static let ruleMark = try! NSRegularExpression(pattern: #"(?:(?:-[ \t]*){3,}|(?:\*[ \t]*){3,}|(?:_[ \t]*){3,})$"#)
    private static let itemMark = try! NSRegularExpression(pattern: #"(?:[-*+]|\d{1,9}[.)])(?:[ \t]+|$)(?:\[[ xX]\](?:[ \t]+|$))?"#)
    private static let tableDivider = try! NSRegularExpression(pattern: #"\|?(?:[ \t]*:?-+:?[ \t]*\|)+(?:[ \t]*:?-+:?[ \t]*)?$"#)

    private struct Rule {
        let mark: UInt16
        let regex: NSRegularExpression
        let template: String

        init(_ mark: UInt16, _ pattern: String, _ template: String, options: NSRegularExpression.Options = []) {
            self.mark = mark
            self.regex = try! NSRegularExpression(pattern: pattern, options: options)
            self.template = template
        }
    }

    private static let rules: [Rule] = [
        Rule(Mark.bang, #"!\[\[[^\]]*\]\]"#, ""),
        Rule(Mark.bang, #"!\[[^\]]*\]\([^)]*\)"#, ""),
        Rule(Mark.bracket, #"\[\[([^\[\]|]+)\|([^\[\]]+)\]\]"#, "$2"),
        Rule(Mark.bracket, #"\[\[([^\[\]|]+)\|?\]\]"#, "$1"),
        Rule(Mark.bracket, #"\[\^[^\]\s]+\]"#, ""),
        Rule(Mark.bracket, #"\[([^\]]*)\]\([^)]*\)"#, "$1"),
        Rule(Mark.angle, #"<((?:https?|mailto):[^>\s]*)>"#, "$1", options: .caseInsensitive),
        Rule(Mark.angle, #"<br\s*/?>"#, " ", options: .caseInsensitive),
        Rule(Mark.angle, #"</?(?:mark|span|u|s|del|ins|sub|sup|b|i|em|strong|kbd|font|small)(?:\s[^>]*)?>"#, "", options: .caseInsensitive),
        Rule(Mark.equal, #"==(?=\S)(.+?)(?<=\S)=="#, "$1"),
        Rule(Mark.star, #"\*\*"#, ""),
        Rule(Mark.underscore, #"__"#, ""),
        Rule(Mark.tilde, #"~~"#, ""),
        Rule(Mark.tick, #"`"#, ""),
        Rule(Mark.star, #"(?<![\w*])\*(?=\S)|(?<=\S)\*(?![\w*])"#, ""),
        Rule(Mark.underscore, #"(?<![\w_])_(?=\S)|(?<=\S)_(?![\w_])"#, ""),
    ]
}
