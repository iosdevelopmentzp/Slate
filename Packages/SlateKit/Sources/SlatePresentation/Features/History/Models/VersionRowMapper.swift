import Foundation
import SlateDomain
import SlateUI

enum VersionRowMapper {
    static let agentBadge = TagModel("Agent", tint: .purple, systemImage: "wand.and.stars")
    static let shownFiles = 6

    static func model(for snapshot: Snapshot, now: Date) -> VersionRowModel {
        let date = snapshot.date.formatted(date: .abbreviated, time: .shortened)
        if let name = snapshot.versionName {
            return VersionRowModel(id: snapshot.hash, title: name, detail: date, isNamed: true, badge: nil)
        }
        return VersionRowModel(
            id: snapshot.hash,
            title: snapshot.date.relativeDescription(to: now),
            detail: date,
            isNamed: false,
            badge: snapshot.isByAgent ? agentBadge : nil
        )
    }

    static func models(for snapshots: [Snapshot], now: Date) -> [VersionRowModel] {
        snapshots.map { model(for: $0, now: now) }
    }

    static func changes(_ changes: [SnapshotChange], in folder: FolderPath, now: Date) -> [VersionChangeModel] {
        changes.map { change($0, in: folder, now: now) }
    }

    static func change(_ change: SnapshotChange, in folder: FolderPath, now: Date) -> VersionChangeModel {
        let row = model(for: change.snapshot, now: now)
        let hidden = change.files.count - shownFiles
        return VersionChangeModel(
            id: change.id,
            summary: summary(of: change),
            isNamed: row.isNamed,
            badge: row.badge,
            date: change.snapshot.date.relativeDescription(to: now),
            files: change.files.prefix(shownFiles).map { file($0, in: folder) },
            more: hidden > 0 ? "and \(hidden) more" : nil
        )
    }

    static func file(_ file: ChangedFile, in folder: FolderPath) -> VersionChangeFile {
        let prefix = folder.rawValue + "/"
        let raw = file.path.rawValue
        let name = raw.hasPrefix(prefix) ? String(raw.dropFirst(prefix.count)) : raw
        return VersionChangeFile(path: file.path, name: name, systemImage: icon(file.kind), isRemoved: file.kind == .removed)
    }

    static func icon(_ kind: ChangedFile.Kind) -> String {
        switch kind {
        case .added: "plus.circle"
        case .changed: "pencil.circle"
        case .removed: "minus.circle"
        }
    }

    static func summary(of change: SnapshotChange) -> String {
        if let name = change.snapshot.versionName { return name }
        let message = change.snapshot.message
        if change.snapshot.isByAgent {
            let rest = message.dropFirst(Snapshot.agentPrefix.count)
            let parts = rest.split(separator: " ", maxSplits: 1).map(String.init)
            return parts.count == 2 ? "\(tool(parts[0])) \(parts[1])" : "Changed by an agent"
        }
        if message.hasPrefix("before restore") { return "Before a restore" }
        if message.hasPrefix("history") { return "History cleared" }
        return "Saved by Slate"
    }

    private static func tool(_ name: String) -> String {
        switch name {
        case "create_note", "start_task": "Created"
        case "log_progress": "Logged progress in"
        case "set_task_status": "Changed the status of"
        case "add_file": "Added"
        case "attach_image": "Added an image to"
        case "move_note": "Moved"
        case "trash_note": "Moved to the Trash:"
        default: "Changed"
        }
    }

    static func version(before date: Date, in snapshots: [Snapshot]) -> Snapshot? {
        snapshots.filter { $0.date <= date }.max { $0.date < $1.date }
    }
}
