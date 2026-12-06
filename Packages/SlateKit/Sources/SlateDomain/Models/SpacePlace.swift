import Foundation

package enum SpacePlace: Hashable, Sendable {
    case before(SpaceName)
    case after(SpaceName)
    case first
    case last
}
