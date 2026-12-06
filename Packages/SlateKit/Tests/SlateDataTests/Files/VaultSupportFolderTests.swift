import Foundation
import SlateDomain
import Testing
@testable import SlateData

@Suite struct VaultSupportFolderTests {
    private let vault = URL(fileURLWithPath: "/tmp/Notes", isDirectory: true)

    @Test func theInstalledAppUsesTheSlateFolder() {
        let url = VaultSupportFolder.url(for: vault)

        #expect(url.deletingLastPathComponent().lastPathComponent == "Slate")
        #expect(url.lastPathComponent == VaultIdentityPolicy.identifier(forStandardizedPath: VaultSupportFolder.standardizedPath(of: vault)))
    }

    @Test func anotherBuildUsesItsOwnFolderForTheSameNotes() {
        let installed = VaultSupportFolder.url(for: vault, build: .installed)
        let debug = VaultSupportFolder.url(for: vault, build: AppBuildPolicy(bundleIdentifier: "local.slate.app.debug"))

        #expect(debug.deletingLastPathComponent().lastPathComponent == "Slate Debug")
        #expect(debug.lastPathComponent == installed.lastPathComponent)
        #expect(debug.deletingLastPathComponent().deletingLastPathComponent() == installed.deletingLastPathComponent().deletingLastPathComponent())
    }
}
