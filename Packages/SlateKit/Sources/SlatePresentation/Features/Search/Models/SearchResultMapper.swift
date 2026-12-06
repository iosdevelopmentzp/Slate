import Foundation
import SlateDomain
import SlateUI

enum SearchResultMapper {
    static let rootTitle = "Notes folder"
    static let pathSeparator = " › "

    static func grouped(_ hits: [SearchHit]) -> [SearchHit] {
        var folders: [String] = []
        var byFolder: [String: [SearchHit]] = [:]
        for hit in hits {
            let folder = hit.summary.path.folder
            if byFolder[folder] == nil {
                folders.append(folder)
            }
            byFolder[folder, default: []].append(hit)
        }
        return folders.flatMap { byFolder[$0] ?? [] }
    }

    static func resultSet(notes: [SearchHit], files: [FileHit], words: [String], notesLimited: Bool, filesLimited: Bool, now: Date, calendar: Calendar) -> SearchResultSet {
        let groups = groups(for: grouped(notes), words: words, now: now, calendar: calendar)
        let fileRows = files.map { model(for: $0, words: words) }
        let order = groups.flatMap { $0.rows.map(\.resultID) } + fileRows.map(\.resultID)
        return SearchResultSet(
            groups: groups,
            files: fileRows,
            countText: CountText.count(order.count, "result"),
            limitText: limitText(notes: notesLimited ? notes.count : nil, files: filesLimited ? files.count : nil),
            order: order
        )
    }

    static func model(for hit: SearchHit, words: [String], now: Date, calendar: Calendar) -> SearchResultRowModel {
        let summary = hit.summary
        return SearchResultRowModel(
            id: summary.id,
            path: summary.path,
            title: summary.title,
            excerpt: hit.excerpt,
            date: ListDate.text(summary.updated, now: now, calendar: calendar),
            words: words
        )
    }

    static func model(for hit: FileHit, words: [String]) -> FileSearchRowModel {
        FileSearchRowModel(
            id: hit.path,
            name: hit.path.fileName,
            excerpt: hit.excerpt,
            isImage: AttachmentPolicy.isImage(hit.path.fileName),
            words: words
        )
    }

    static func groupTitle(for folder: String) -> String {
        let parts = folder.split(separator: "/").map(String.init)
        return parts.isEmpty ? rootTitle : parts.joined(separator: pathSeparator)
    }

    static func limitText(notes: Int?, files: Int?) -> String? {
        switch (notes, files) {
        case (let notes?, let files?): "First \(CountText.count(notes, "note")) and \(CountText.count(files, "file")) shown"
        case (let notes?, nil): "First \(CountText.count(notes, "note")) shown"
        case (nil, let files?): "First \(CountText.count(files, "file")) shown"
        case (nil, nil): nil
        }
    }

    static func marks(in text: String, words: [String]) -> [NSRange] {
        SearchHighlightPolicy.ranges(of: words, in: text)
    }

    private static func groups(for hits: [SearchHit], words: [String], now: Date, calendar: Calendar) -> [SearchResultGroup] {
        var groups: [SearchResultGroup] = []
        var rows: [SearchResultRowModel] = []
        var folder: String?
        for hit in hits {
            let hitFolder = hit.summary.path.folder
            if let folder, folder != hitFolder {
                groups.append(SearchResultGroup(id: folder, title: groupTitle(for: folder), rows: rows))
                rows = []
            }
            folder = hitFolder
            rows.append(model(for: hit, words: words, now: now, calendar: calendar))
        }
        if let folder {
            groups.append(SearchResultGroup(id: folder, title: groupTitle(for: folder), rows: rows))
        }
        return groups
    }
}
