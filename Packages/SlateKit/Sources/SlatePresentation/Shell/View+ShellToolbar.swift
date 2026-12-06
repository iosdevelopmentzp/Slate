import AppKit
import SwiftUI

extension View {

    func zoomsWindowOnDoubleClick() -> some View {
        onTapGesture(count: 2) {
            NSApp.keyWindow?.performZoom(nil)
        }
    }
}
