import Foundation

final class DiagramMenuChoice: NSObject {
    let location: Int
    let action: AttachmentAction

    init(location: Int, action: AttachmentAction) {
        self.location = location
        self.action = action
    }
}
