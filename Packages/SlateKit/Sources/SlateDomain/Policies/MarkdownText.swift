import Foundation

package enum MarkdownText {
    package struct ProseLine: Hashable, Sendable {
        package let index: Int
        package let text: String
        package let codeSpans: [NSRange]

        package func isInCode(_ range: NSRange) -> Bool {
            codeSpans.contains { NSIntersectionRange($0, range).length > 0 }
        }
    }

    package enum LineKind: Sendable {
        case prose
        case fence
        case code
    }

    package static func proseLines(of body: String) -> [ProseLine] {
        var result: [ProseLine] = []
        var index = 0
        walkLines(of: body) { kind, line in
            if kind == .prose {
                result.append(ProseLine(index: index, text: line, codeSpans: codeSpans(in: line)))
            }
            index += 1
            return true
        }
        return result
    }

    package static func walkLines(of body: String, _ visit: (LineKind, String) -> Bool) {
        var fence: (marker: Character, count: Int)?
        for line in body.components(separatedBy: "\n") {
            let kind: LineKind
            if let delimiter = fenceDelimiter(line) {
                kind = .fence
                if let open = fence {
                    if delimiter.marker == open.marker, delimiter.count >= open.count, delimiter.hasInfo == false {
                        fence = nil
                    }
                } else {
                    fence = (delimiter.marker, delimiter.count)
                }
            } else {
                kind = fence == nil ? .prose : .code
            }
            guard visit(kind, line) else { return }
        }
    }

    package static func codeSpans(in line: String) -> [NSRange] {
        guard line.contains("`") else { return [] }
        return codeSpan.matches(in: line, range: NSRange(location: 0, length: (line as NSString).length)).map(\.range)
    }

    private static func fenceDelimiter(_ line: String) -> (marker: Character, count: Int, hasInfo: Bool)? {
        let leading = line.prefix { $0 == " " }
        guard leading.count <= 3 else { return nil }
        let rest = line.dropFirst(leading.count)
        guard let marker = rest.first, marker == "`" || marker == "~" else { return nil }
        let run = rest.prefix { $0 == marker }.count
        guard run >= 3 else { return nil }
        let info = rest.dropFirst(run).trimmingCharacters(in: .whitespaces)
        if marker == "`", info.contains("`") { return nil }
        return (marker, run, info.isEmpty == false)
    }

    private static let codeSpan = try! NSRegularExpression(pattern: #"(`+)(.+?)\1"#)
}
