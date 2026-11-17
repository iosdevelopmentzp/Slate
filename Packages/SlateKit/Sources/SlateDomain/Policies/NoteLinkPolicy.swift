import Foundation

package enum NoteLinkPolicy {
    package static func openLink(for id: NoteID) -> URL? {
        var components = URLComponents()
        components.scheme = URLCommandParser.scheme
        components.host = "open"
        components.queryItems = [URLQueryItem(name: "id", value: id.rawValue)]
        return components.url
    }

    package static func openLink(for folder: FolderPath) -> URL? {
        var components = URLComponents()
        components.scheme = URLCommandParser.scheme
        components.host = "folder"
        components.queryItems = [URLQueryItem(name: "path", value: folder.rawValue)]
        return components.url
    }
}
