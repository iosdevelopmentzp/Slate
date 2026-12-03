import Foundation
import SlateDomain
import SlateUI

enum NoteLocationMapper {
    static let rootTitle = "Notes folder"

    static func model(for path: VaultPath, spaces: [Space]) -> NoteLocationModel {
        guard let folder = path.folderPath else {
            let root = LocationSegment(folder: nil, title: rootTitle, hint: "Show all notes in the list")
            return NoteLocationModel(icon: "folder", tint: .secondary, segments: [root], variants: [[.folder(root)]])
        }
        let space = spaces.first { $0.folder == folder.space }
        let components = folder.components
        let segments = components.indices.map { index in
            let prefix = FolderPath(rawValue: components[...index].joined(separator: "/"))
            return LocationSegment(folder: prefix, title: prefix.name, hint: "Show \(prefix.rawValue) in the list")
        }
        return NoteLocationModel(
            icon: space.map(FolderRowMapper.icon(for:)) ?? "folder.fill",
            tint: space.map { FolderTint.tint($0.color) } ?? .secondary,
            segments: segments,
            variants: variants(of: segments)
        )
    }

    static func variants(of segments: [LocationSegment]) -> [[LocationItem]] {
        let full = segments.map(LocationItem.folder)
        guard let first = segments.first, segments.count > 2 else { return [full] }
        let shortened = (1...(segments.count - 2)).reversed().map { kept -> [LocationItem] in
            let hidden = Array(segments[1..<(segments.count - kept)])
            return [.folder(first), .more(hidden)] + segments.suffix(kept).map(LocationItem.folder)
        }
        return [full] + shortened
    }
}
