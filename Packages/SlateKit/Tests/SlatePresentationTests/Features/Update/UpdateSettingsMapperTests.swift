import Foundation
import SlateDomain
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct UpdateSettingsMapperTests {
    private let build = InstalledBuild(commit: "a1b2c3d4e5f6", branch: "main", source: "/s/source")
    private let commits = [UpdateCommit(hash: "b2c3d4e", subject: "feat: new")]

    @Test func aCopyThatIsNotInstalledCannotCheck() {
        let model = UpdateSettingsMapper.model(state: .idle, build: nil, isChecking: false, checkError: nil)

        #expect(model.version == "Not installed")
        #expect(model.canCheck == false)
        #expect(model.canUpdate == false)
    }

    @Test func theInstalledCopyShowsItsVersionAndIsUpToDate() {
        let model = UpdateSettingsMapper.model(state: .idle, build: build, isChecking: false, checkError: nil)

        #expect(model.version == "Version a1b2c3d")
        #expect(model.status == "Slate is up to date.")
        #expect(model.canCheck)
        #expect(model.canUpdate == false)
    }

    @Test func aCheckThatRunsCannotStartAgain() {
        let model = UpdateSettingsMapper.model(state: .available(commits), build: build, isChecking: true, checkError: nil)

        #expect(model.status == "Checking for updates…")
        #expect(model.canCheck == false)
        #expect(model.canUpdate == false)
    }

    @Test func anUpdateThatIsReadyCanBeInstalled() {
        let model = UpdateSettingsMapper.model(state: .available(commits), build: build, isChecking: false, checkError: nil)

        #expect(model.status == "An update is ready: 1 change.")
        #expect(model.canUpdate)
    }

    @Test func anUpdateThatRunsShowsItsStep() {
        let model = UpdateSettingsMapper.model(state: .running(.building, startedAt: .distantPast), build: build, isChecking: false, checkError: nil)

        #expect(model.status == "Building…")
        #expect(model.canCheck == false)
    }

    @Test func aFailedCheckSaysWhy() {
        let model = UpdateSettingsMapper.model(state: .idle, build: build, isChecking: false, checkError: "no network")

        #expect(model.status == "Slate could not check for updates: no network")
    }
}
