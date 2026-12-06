import Foundation
import Observation

@MainActor
@Observable
final class EditorPageState {
    var showsHistory = false
    var historySince: Date?
    var showsLinks = false
    var asksQuestion = false
    var showsFileHeader = false

    func showHistory(since: Date? = nil) {
        historySince = since
        showsHistory = true
    }

    func noteChanged() {
        showsHistory = false
        historySince = nil
        showsLinks = false
        asksQuestion = false
        showsFileHeader = false
    }
}
