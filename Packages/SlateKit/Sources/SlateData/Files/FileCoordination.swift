import Foundation
import SlateDomain

enum FileCoordination {
    static let processGate = CoordinationGate()
    private static let queue = OperationQueue()

    static func reading<T>(_ url: URL, gate: CoordinationGate = processGate, _ body: (URL) throws -> T) throws -> T {
        try coordinated([.readingIntent(with: url, options: [])], gate: gate) { urls in
            try body(urls[0])
        }
    }

    static func writing<T>(_ url: URL, gate: CoordinationGate = processGate, _ body: (URL) throws -> T) throws -> T {
        try coordinated([.writingIntent(with: url, options: .forReplacing)], gate: gate) { urls in
            try body(urls[0])
        }
    }

    static func moving(from source: URL, to target: URL, gate: CoordinationGate = processGate) throws {
        let intents: [NSFileAccessIntent] = [.writingIntent(with: source, options: .forMoving), .writingIntent(with: target, options: .forReplacing)]
        try coordinated(intents, gate: gate, afterward: { coordinator, urls in
            coordinator.item(at: urls[0], didMoveTo: urls[1])
        }) { urls in
            try FileManager.default.moveItem(at: urls[0], to: urls[1])
        }
    }

    private static func coordinated<T>(
        _ intents: [NSFileAccessIntent],
        gate: CoordinationGate,
        afterward: (@Sendable (NSFileCoordinator, [URL]) -> Void)? = nil,
        _ body: ([URL]) throws -> T
    ) throws -> T {
        let plain = intents.map(\.url)
        guard gate.isOpen else { return try body(plain) }
        nonisolated(unsafe) let coordinator = NSFileCoordinator(filePresenter: nil)
        let access = CoordinatedAccess()
        coordinator.coordinate(with: intents, queue: queue) { error in
            guard access.grant(error: error) else { return }
            afterward?(coordinator, plain)
        }
        guard access.waitForGrant(gate.wait) else {
            gate.close()
            coordinator.cancel()
            return try body(plain)
        }
        if let error = access.error { throw error }
        var succeeded = false
        defer { access.release(succeeded: succeeded) }
        let result = try body(plain)
        succeeded = true
        return result
    }

    static func replace(_ url: URL, with data: Data) throws {
        let folder = url.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let temporary = folder.appendingPathComponent(".\(url.lastPathComponent).slate-tmp")
        do {
            try data.write(to: temporary)
            if FileManager.default.fileExists(atPath: url.path) {
                _ = try FileManager.default.replaceItemAt(url, withItemAt: temporary)
            } else {
                try FileManager.default.moveItem(at: temporary, to: url)
            }
        } catch {
            try? FileManager.default.removeItem(at: temporary)
            throw error
        }
    }

    static func writeCoordinated(_ url: URL, data: Data) throws {
        try writing(url) { actual in
            try replace(actual, with: data)
        }
    }

    static func readCoordinated(_ url: URL) throws -> Data {
        try reading(url) { actual in
            try Data(contentsOf: actual)
        }
    }
}
