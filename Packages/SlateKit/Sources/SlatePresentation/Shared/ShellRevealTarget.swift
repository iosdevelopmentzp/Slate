import Foundation

enum ShellRevealTarget: Equatable {
    case source(ListSource)
    case row(ListKeyRow)
}
