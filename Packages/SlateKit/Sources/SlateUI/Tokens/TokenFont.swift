import SwiftUI

package enum TokenFont {
    package static let pageTitle = Font.system(size: 28, weight: .bold)
    package static let columnTitle = Font.system(size: 17, weight: .semibold)
    package static let body = Font.system(size: 13, weight: .regular)
    package static let rowTitle = Font.system(size: 13, weight: .semibold)
    package static let secondary = Font.system(size: 12, weight: .regular)
    package static let meta = Font.system(size: 11, weight: .regular)
    package static let sectionHeader = Font.system(size: 11, weight: .semibold)
    package static let tag = Font.system(size: 10, weight: .semibold)
    package static let mono = Font.system(size: 12, weight: .regular, design: .monospaced)

    package static let iconSmall = Font.system(size: 12, weight: .medium)
    package static let iconRegular = Font.system(size: 13, weight: .medium)
    package static let iconColumn = Font.system(size: 14, weight: .regular)
}
