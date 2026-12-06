import Foundation

package enum SpaceIcon: String, CaseIterable, Hashable, Sendable {
    case folder = "folder.fill"
    case star = "star.fill"
    case heart = "heart.fill"
    case idea = "lightbulb.fill"
    case book = "book.fill"
    case work = "briefcase.fill"
    case home = "house.fill"
    case shopping = "cart.fill"
    case travel = "airplane"
    case school = "graduationcap.fill"
    case nature = "leaf.fill"
    case music = "music.note"
    case photos = "camera.fill"
    case gifts = "gift.fill"
    case tools = "hammer.fill"
    case people = "person.2.fill"

    package var symbol: String {
        rawValue
    }

    package var name: String {
        String(describing: self)
    }

    package static func named(_ text: String) -> SpaceIcon? {
        let wanted = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return allCases.first { $0.name == wanted || $0.symbol == wanted }
    }
}
