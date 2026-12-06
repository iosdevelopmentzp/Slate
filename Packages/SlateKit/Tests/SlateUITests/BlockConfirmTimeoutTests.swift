import Testing
@testable import SlateUI

@Suite struct BlockConfirmTimeoutTests {
    @Test func theQuestionCancelsItselfAfterFiveSeconds() async {
        let slept = SleepRecorder()
        let timeout = BlockConfirmTimeout { await slept.record($0) }
        var expired = false

        await timeout.run { expired = true }

        #expect(expired)
        #expect(await slept.durations == [.seconds(5)])
    }

    @Test func anAnswerBeforeTheTimeKeepsTheQuestionFromCancelling() async {
        let timeout = BlockConfirmTimeout { _ in throw CancellationError() }
        var expired = false

        await timeout.run { expired = true }

        #expect(expired == false)
    }
}

private actor SleepRecorder {
    private(set) var durations: [Duration] = []

    func record(_ duration: Duration) {
        durations.append(duration)
    }
}
