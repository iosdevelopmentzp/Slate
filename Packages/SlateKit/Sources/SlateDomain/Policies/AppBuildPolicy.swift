import Foundation

package struct AppBuildPolicy: Equatable, Sendable {
    package static let installedBundleIdentifier = "local.slate.app"
    package static let installed = AppBuildPolicy(bundleIdentifier: installedBundleIdentifier)

    package let isInstalledApp: Bool

    package init(bundleIdentifier: String?) {
        isInstalledApp = bundleIdentifier == Self.installedBundleIdentifier
    }

    package var supportFolderName: String {
        isInstalledApp ? "Slate" : "Slate Debug"
    }

    package func defaultVaultFolder(home: URL, documents: URL) -> URL {
        guard isInstalledApp else { return home.appendingPathComponent("Slate Debug", isDirectory: true) }
        return documents.appendingPathComponent("Slate", isDirectory: true)
    }

    package static func commandURL(_ url: URL) -> URL? {
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let scheme = components.scheme?.lowercased() else { return nil }
        guard scheme == URLCommandParser.scheme || scheme.hasPrefix(URLCommandParser.scheme + "-") else { return nil }
        components.scheme = URLCommandParser.scheme
        return components.url
    }
}
