import ArgumentParser
import Foundation
@testable import SlateCLI

enum CommandText {
    static var repository: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    static var commandNames: Set<String> {
        Set(SlateCommand.configuration.subcommands.flatMap { paths($0, prefix: "slate") })
    }

    static func commands(in text: String) -> [String] {
        proseLines(text).flatMap { line in
            line.split(separator: "`", omittingEmptySubsequences: false)
                .enumerated()
                .filter { $0.offset.isMultiple(of: 2) == false }
                .map { String($0.element) }
                .filter { $0.hasPrefix("slate ") }
        }
    }

    static func words(_ command: String) -> [String] {
        var words: [String] = []
        var word = ""
        var quoted = false
        var started = false
        for character in command {
            if character == "\"" {
                quoted.toggle()
                started = true
            } else if character == " " && quoted == false {
                if started { words.append(word) }
                word = ""
                started = false
            } else {
                word.append(character)
                started = true
            }
        }
        if started { words.append(word) }
        return words
    }

    static func failures(in text: String) -> [String] {
        let names = commandNames
        return commands(in: text).filter { command in
            guard names.contains(command) == false else { return false }
            return (try? SlateCommand.parseAsRoot(Array(words(command).dropFirst()))) == nil
        }
    }

    static func topics(in text: String) -> [String] {
        commands(in: text)
            .map(words)
            .filter { $0.count > 2 && $0[1] == "docs" && $0[2].hasPrefix("-") == false }
            .map { $0[2] }
    }

    private static func proseLines(_ text: String) -> [String] {
        var fenced = false
        var lines: [String] = []
        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            if line.trimmingCharacters(in: .whitespaces).hasPrefix("```") {
                fenced.toggle()
            } else if fenced == false {
                lines.append(line.replacingOccurrences(of: "``", with: ""))
            }
        }
        return lines
    }

    private static func paths(_ command: any ParsableCommand.Type, prefix: String) -> [String] {
        let configuration = command.configuration
        guard configuration.shouldDisplay else { return [] }
        let path = "\(prefix) \(command._commandName)"
        return [path] + configuration.subcommands.flatMap { paths($0, prefix: path) }
    }
}
