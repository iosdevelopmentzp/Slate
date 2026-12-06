import CoreGraphics
import SlateUI

enum FormatBarFold: Int, CaseIterable, Comparable {
    case none
    case more
    case inserts
    case lists
    case text

    static let styleMenuWidth: CGFloat = TokenLayout.controlRegular * 4
    static let textGroup = 4
    static let listGroup = 5
    static let insertGroup = 4
    static let moreGroup = 3

    static func < (lhs: FormatBarFold, rhs: FormatBarFold) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    static func fold(width: CGFloat) -> FormatBarFold {
        allCases.first { $0.requiredWidth <= width } ?? .text
    }

    var showsText: Bool { self < .text }
    var showsLists: Bool { self < .lists }
    var showsInserts: Bool { self < .inserts }
    var showsMore: Bool { self < .more }
    var hasMenu: Bool { self != .none }

    var requiredWidth: CGFloat {
        var groups: [Int] = []
        if showsText { groups.append(Self.textGroup) }
        if showsLists { groups.append(Self.listGroup) }
        if showsInserts { groups.append(Self.insertGroup) }
        if showsMore { groups.append(Self.moreGroup) }
        if hasMenu {
            if groups.isEmpty {
                groups.append(1)
            } else {
                groups[groups.count - 1] += 1
            }
        }
        let buttons = groups.reduce(0) { $0 + Self.groupWidth($1) }
        return Self.styleMenuWidth + CGFloat(groups.count) * TokenSpacing.l + buttons
    }

    private static func groupWidth(_ buttons: Int) -> CGFloat {
        CGFloat(buttons) * TokenLayout.controlRegular + CGFloat(max(0, buttons - 1)) * TokenSpacing.xs
    }
}
