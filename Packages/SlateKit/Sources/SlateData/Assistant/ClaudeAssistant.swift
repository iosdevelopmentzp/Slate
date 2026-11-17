import Foundation
import SlateDomain

struct ClaudeAssistant: AssistantRunning {
    static let arguments = ["--output-format", "text", "--no-session-persistence", "--tools", "", "--strict-mcp-config"]
    private static let notFound: Int32 = 127

    let shell: ShellRunner

    func ask(_ message: String) async throws -> String {
        let result = try await shell.runCancellable("claude", ["-p"] + Self.arguments, input: Data(message.utf8), cwd: NSTemporaryDirectory(), environment: ["PATH": Self.searchPath()])
        guard result.exitCode != Self.notFound else { throw AssistantError.notInstalled }
        guard result.exitCode == 0 else { throw AssistantError.failed(result.failureMessage) }
        return result.stdout
    }

    static func searchPath(home: String = NSHomeDirectory(), current: String? = ProcessInfo.processInfo.environment["PATH"]) -> String {
        let own = ["\(home)/.local/bin", "\(home)/.claude/local", "/opt/homebrew/bin", "/usr/local/bin"]
        return (own + [current ?? "/usr/bin:/bin:/usr/sbin:/sbin"]).joined(separator: ":")
    }
}
