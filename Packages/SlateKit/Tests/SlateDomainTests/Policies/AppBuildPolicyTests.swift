import Foundation
import Testing
@testable import SlateDomain

@Suite struct AppBuildPolicyTests {
    private let home = URL(fileURLWithPath: "/Users/someone", isDirectory: true)
    private let documents = URL(fileURLWithPath: "/Users/someone/Documents", isDirectory: true)

    @Test func onlyTheInstalledBundleIdentifierIsTheInstalledApp() {
        #expect(AppBuildPolicy(bundleIdentifier: "local.slate.app").isInstalledApp)
        #expect(AppBuildPolicy(bundleIdentifier: "local.slate.app.debug").isInstalledApp == false)
        #expect(AppBuildPolicy(bundleIdentifier: "local.slate.app.shots").isInstalledApp == false)
        #expect(AppBuildPolicy(bundleIdentifier: nil).isInstalledApp == false)
    }

    @Test func otherBuildsKeepTheirDataInTheirOwnSupportFolder() {
        #expect(AppBuildPolicy.installed.supportFolderName == "Slate")
        #expect(AppBuildPolicy(bundleIdentifier: "local.slate.app.debug").supportFolderName == "Slate Debug")
    }

    @Test func otherBuildsProposeAFolderOutsideDocuments() {
        #expect(AppBuildPolicy.installed.defaultVaultFolder(home: home, documents: documents).path == "/Users/someone/Documents/Slate")
        #expect(AppBuildPolicy(bundleIdentifier: "local.slate.app.debug").defaultVaultFolder(home: home, documents: documents).path == "/Users/someone/Slate Debug")
    }

    @Test func theSchemeOfABuildBecomesTheCommandScheme() throws {
        let debug = try #require(URL(string: "slate-debug://open?id=A"))
        let installed = try #require(URL(string: "slate://capture"))

        #expect(AppBuildPolicy.commandURL(debug)?.absoluteString == "slate://open?id=A")
        #expect(AppBuildPolicy.commandURL(installed)?.absoluteString == "slate://capture")
    }

    @Test func otherSchemesAreNotCommands() throws {
        #expect(AppBuildPolicy.commandURL(try #require(URL(string: "https://example.com"))) == nil)
        #expect(AppBuildPolicy.commandURL(try #require(URL(string: "slatex://open"))) == nil)
    }
}
