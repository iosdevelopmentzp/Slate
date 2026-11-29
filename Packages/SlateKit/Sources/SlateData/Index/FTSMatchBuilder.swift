import Foundation

enum FTSMatchBuilder {
    static let shortestMatch = 3

    static func match(terms: [String], phrases: [String]) -> String {
        (terms + phrases).filter(isLong).map(quote).joined(separator: " ")
    }

    static func short(_ texts: [String]) -> [String] {
        texts.filter { hasText($0) && isLong($0) == false }
    }

    static func quote(_ text: String) -> String {
        "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    static func likePattern(_ text: String) -> String {
        var pattern = ""
        for character in text {
            if character == "%" || character == "_" || character == "\\" {
                pattern.append("\\")
            }
            pattern.append(character)
        }
        return "%" + pattern + "%"
    }

    static func isLong(_ text: String) -> Bool {
        hasText(text) && text.unicodeScalars.count >= shortestMatch
    }

    static func hasText(_ text: String) -> Bool {
        text.unicodeScalars.contains { CharacterSet.alphanumerics.contains($0) }
    }
}
