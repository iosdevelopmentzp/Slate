import Foundation
import SlateDomain
import SlateMocks
import SlateTestSupport
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct PresentationAssemblyTests {
    private let ports: Ports
    private let spies: PortSpies
    private let debug = AppBuildPolicy(bundleIdentifier: "local.slate.app.debug")

    init() {
        (ports, spies) = Ports.spies(keyValues: InMemoryKeyValueStore())
    }

    private func makeAssembly() -> PresentationAssembly {
        spies.updater.build = InstalledBuild(commit: "a1b2c3d4e5f6", branch: "main", source: "/s/source")
        return PresentationAssembly(ports: ports, useCases: UseCases(ports: ports), activity: ActivityLog(), vaultRoot: URL(fileURLWithPath: "/tmp/Notes"))
    }

    @Test func theInstalledAppChecksForUpdates() async throws {
        let assembly = makeAssembly()

        assembly.start(build: .installed)

        try await waitUntil { spies.updater.checks == 1 }
        assembly.stop()
    }

    @Test func anotherBuildNeverChecksForUpdates() async throws {
        let assembly = makeAssembly()

        assembly.start(build: debug)

        try await waitUntil { spies.config.calls.contains(.spaces) }
        for _ in 0..<20 {
            await Task.yield()
        }
        #expect(spies.updater.checks == 0)
        #expect(assembly.updates.state == .idle)
        assembly.stop()
    }
}
