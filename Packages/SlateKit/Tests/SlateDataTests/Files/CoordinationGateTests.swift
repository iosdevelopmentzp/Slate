import Foundation
import Testing
@testable import SlateData

@Suite struct CoordinationGateTests {
    private final class Now: @unchecked Sendable {
        var date = Date(timeIntervalSince1970: 1_000)
    }

    @Test func aClosedGateOpensAgainAfterThePause() {
        let now = Now()
        let gate = CoordinationGate(pause: 60, now: { now.date })

        gate.close()
        #expect(gate.isOpen == false)

        now.date = now.date.addingTimeInterval(59)
        #expect(gate.isOpen == false)

        now.date = now.date.addingTimeInterval(1)
        #expect(gate.isOpen)
    }
}
