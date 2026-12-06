import Foundation
import Observation
import SlateDomain

@MainActor
@Observable
final class EditorCalm {
    static let typingTime: TimeInterval = 2
    static let typingPause: TimeInterval = 1

    let isOn: Bool
    private(set) var isFolded = false
    private(set) var isQuiet = false

    @ObservationIgnored private var runStart: Date?
    @ObservationIgnored private var lastKey: Date?

    init(store: any KeyValueStore) {
        isOn = Self.isOn(stored: store.string(forKey: Keys.calmPage))
    }

    static func isOn(stored: String?) -> Bool {
        guard let stored else { return true }
        return ["0", "false", "no"].contains(stored.lowercased()) == false
    }

    func typed(at now: Date) {
        guard isOn else { return }
        if let lastKey, runStart != nil, now.timeIntervalSince(lastKey) <= Self.typingPause {
            self.lastKey = now
        } else {
            runStart = now
            lastKey = now
        }
        guard isQuiet == false, let runStart, now.timeIntervalSince(runStart) >= Self.typingTime else { return }
        isQuiet = true
    }

    func wake() {
        runStart = nil
        lastKey = nil
        guard isQuiet else { return }
        isQuiet = false
    }

    func fold(_ isPast: Bool) {
        let folded = isOn && isPast
        guard folded != isFolded else { return }
        isFolded = folded
    }

    private enum Keys {
        static let calmPage = "editor.calmPage"
    }
}
