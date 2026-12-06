import Foundation
import MCP
import SlateData
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlateCLI

@Suite(.serialized) struct MCPGuideToolTests {
    private let vault: TemporaryDirectory
    private let support: TemporaryDirectory
    private let runner: MCPToolRunner

    init() throws {
        vault = try TemporaryDirectory()
        support = try TemporaryDirectory()
        try FileManager.default.createDirectory(at: vault.url.appendingPathComponent("Drafts"), withIntermediateDirectories: true)
        let keyValues = SpyKeyValueStore()
        HistorySettings(isEnabled: false).save(to: keyValues)
        let ports = try Ports.live(root: vault.url, support: support.url, keyValues: keyValues, recorder: NoopRecorder())
        runner = MCPToolRunner(root: vault.url, ports: ports, useCases: UseCases(ports: ports)) { _ in }
    }

    private func call(_ arguments: [String: Value] = [:]) async -> (text: String, isError: Bool) {
        let result = await runner.call("slate_guide", arguments: arguments)
        let text = result.content.compactMap { content -> String? in
            guard case .text(let text, _, _) = content else { return nil }
            return text
        }.joined()
        return (text, result.isError ?? false)
    }

    @Test func withoutATopicItGivesTheIndex() async {
        let answer = await call()

        #expect(answer.isError == false)
        #expect(answer.text == SlateGuide.index)
    }

    @Test func aTopicGivesItsPage() async throws {
        let answer = await call(["topic": "look"])

        #expect(answer.isError == false)
        #expect(answer.text == (try SlateGuide.topic("look").page))
    }

    @Test func anUnknownTopicIsAnErrorThatNamesTheTopics() async {
        let answer = await call(["topic": "colours"])

        #expect(answer.isError)
        #expect(answer.text.contains("keys"))
    }
}
