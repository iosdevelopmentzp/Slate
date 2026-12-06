import Foundation

package struct AppliedPlan: Hashable, Sendable {
    package static let kept = 20

    package let id: String
    package let date: Date
    package var done: [VaultEdit]
    package var reverse: [VaultEdit]

    package init(id: String, date: Date, done: [VaultEdit], reverse: [VaultEdit]) {
        self.id = id
        self.date = date
        self.done = done
        self.reverse = reverse
    }
}

extension AppliedPlan {
    package static func id(at date: Date, in timeZone: TimeZone, taken: [String]) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let fields = [parts.month, parts.day, parts.hour, parts.minute, parts.second].map { String(format: "%02d", $0 ?? 0) }
        let base = "\(parts.year ?? 0)\(fields[0])\(fields[1])-\(fields[2])\(fields[3])\(fields[4])"
        let suffixes = taken.compactMap { id -> Int? in
            if id == base { return 1 }
            guard id.hasPrefix("\(base)-") else { return nil }
            return Int(id.dropFirst(base.count + 1))
        }
        guard let highest = suffixes.max() else { return base }
        return "\(base)-\(highest + 1)"
    }
}
