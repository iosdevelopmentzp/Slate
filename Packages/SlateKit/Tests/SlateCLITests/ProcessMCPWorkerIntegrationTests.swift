import Foundation
import SlateTestSupport
import Testing
@testable import SlateCLI

@Suite(.tags(.integration)) struct ProcessMCPWorkerIntegrationTests {
    @Test func sendsLinesToTheProcessAndReadsItsLines() async throws {
        let worker = try ProcessMCPWorker(executable: URL(fileURLWithPath: "/bin/cat"), arguments: [])
        worker.send("one")
        worker.send("two")
        var iterator = worker.lines.makeAsyncIterator()

        #expect(await iterator.next() == "one")
        #expect(await iterator.next() == "two")
        await worker.stop()
        #expect(await iterator.next() == nil)
    }
}
