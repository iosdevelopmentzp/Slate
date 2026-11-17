import Foundation
import SlateTestSupport
import Testing
@testable import SlateData

@Suite struct FileCoordinationTests {
    private let folder: TemporaryDirectory
    private let url: URL

    init() throws {
        folder = try TemporaryDirectory()
        url = try folder.write("text", to: "note.md")
    }

    private func holdClaim(on url: URL) -> DispatchSemaphore {
        let held = DispatchSemaphore(value: 0)
        let release = DispatchSemaphore(value: 0)
        DispatchQueue.global().async {
            var error: NSError?
            NSFileCoordinator(filePresenter: nil).coordinate(writingItemAt: url, options: .forReplacing, error: &error) { _ in
                held.signal()
                release.wait()
            }
        }
        held.wait()
        return release
    }

    @Test func aFreeFileIsReadCoordinatedAndTheGateStaysOpen() throws {
        let gate = CoordinationGate(wait: .seconds(5))

        let data = try FileCoordination.reading(url, gate: gate) { try Data(contentsOf: $0) }

        #expect(String(decoding: data, as: UTF8.self) == "text")
        #expect(gate.isOpen)
    }

    @Test func aClaimThatIsNotGrantedInTimeFallsBackToAPlainReadAndClosesTheGate() throws {
        let gate = CoordinationGate(wait: .milliseconds(200))
        let release = holdClaim(on: url)
        defer { release.signal() }

        let data = try FileCoordination.reading(url, gate: gate) { try Data(contentsOf: $0) }

        #expect(String(decoding: data, as: UTF8.self) == "text")
        #expect(gate.isOpen == false)
    }

    @Test func aClosedGateWritesWithoutWaitingForTheClaim() throws {
        let gate = CoordinationGate(wait: .seconds(30))
        gate.close()
        let release = holdClaim(on: url)
        defer { release.signal() }

        try FileCoordination.writing(url, gate: gate) { try FileCoordination.replace($0, with: Data("new".utf8)) }

        #expect(try String(contentsOf: url, encoding: .utf8) == "new")
    }

    @Test func moveWorksWithAndWithoutCoordination() throws {
        let target = folder.url.appendingPathComponent("moved.md")
        let closed = CoordinationGate()
        closed.close()

        try FileCoordination.moving(from: url, to: target, gate: CoordinationGate())
        try FileCoordination.moving(from: target, to: url, gate: closed)

        #expect(FileManager.default.fileExists(atPath: url.path))
        #expect(FileManager.default.fileExists(atPath: target.path) == false)
    }
}
