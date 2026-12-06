import Foundation
import SlateDomain
import SlateTestSupport
import Testing
@testable import SlateData

@Suite struct FileAppliedPlanLogTests {
    private let folder: TemporaryDirectory
    private let log: FileAppliedPlanLog

    init() throws {
        folder = try TemporaryDirectory()
        log = FileAppliedPlanLog(url: folder.url.appendingPathComponent("support/\(FileAppliedPlanLog.fileName)"))
    }

    private func plan(_ number: Int) -> AppliedPlan {
        AppliedPlan(
            id: "plan-\(number)",
            date: Date(timeIntervalSince1970: TimeInterval(1_800_000_000 + number)),
            done: [.folderLook(FolderPath(rawValue: "Inbox"), color: .green, icon: "star.fill")],
            reverse: [.folderLook(FolderPath(rawValue: "Inbox"), color: .blue, icon: "tray")]
        )
    }

    @Test func aMissingFileHoldsNoPlans() async throws {
        #expect(try await log.plans().isEmpty)
    }

    @Test func aPlanIsReadBackAsItWasKept() async throws {
        try await log.record(plan(1))

        #expect(try await log.plans() == [plan(1)])
    }

    @Test func theLogKeepsTheLastTwenty() async throws {
        for number in 1...23 {
            try await log.record(plan(number))
        }

        #expect(try await log.plans().map(\.id) == (4...23).map { "plan-\($0)" })
    }

    @Test func removeTakesOnePlanAway() async throws {
        try await log.record(plan(1))
        try await log.record(plan(2))

        try await log.remove("plan-1")

        #expect(try await log.plans().map(\.id) == ["plan-2"])
    }
}
