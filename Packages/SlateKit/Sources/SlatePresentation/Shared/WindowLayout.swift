import AppKit
import Observation
import SlateDomain
import SlateUI

@MainActor
@Observable
final class WindowLayout {
    static let minimumSize = CGSize(width: 820, height: 520)
    static let defaultSize = CGSize(width: 1040, height: 680)
    static let sidebarWidths: ClosedRange<CGFloat> = 180...300
    static let defaultSidebarWidth: CGFloat = 220
    static let listWidths: ClosedRange<CGFloat> = 260...420
    static let defaultListWidth: CGFloat = 320
    static let windowAutosaveName = "SlateMainWindow"
    static let screenInset: CGFloat = 12

    var size: CGSize {
        didSet {
            guard size != oldValue else { return }
            store.set([Double(size.width), Double(size.height)], forKey: Keys.size)
        }
    }

    var isWindowOpen: Bool {
        didSet {
            guard isWindowOpen != oldValue else { return }
            store.set(isWindowOpen ? "open" : "hidden", forKey: Keys.windowOpen)
        }
    }

    private(set) var listWidth: CGFloat
    private(set) var sidebarWidth: CGFloat

    private(set) var prefersSidebar: Bool {
        didSet {
            guard prefersSidebar != oldValue else { return }
            store.set(prefersSidebar ? "shown" : "hidden", forKey: Keys.sidebar)
        }
    }

    private(set) var isNarrow = false
    private var showsSidebarWhenNarrow = false

    var showsSidebar: Bool {
        get {
            prefersSidebar && (isNarrow == false || showsSidebarWhenNarrow)
        }
        set {
            prefersSidebar = newValue
            showsSidebarWhenNarrow = newValue && isNarrow
        }
    }

    var showsList: Bool {
        didSet {
            guard showsList != oldValue else { return }
            store.set(showsList ? "shown" : "hidden", forKey: Keys.list)
        }
    }

    var openCount = 0

    @ObservationIgnored private let store: any KeyValueStore

    init(store: any KeyValueStore) {
        self.store = store
        let stored = store.doubles(forKey: Keys.size)
        if let stored, stored.count == 2 {
            size = Self.clamped(CGSize(width: stored[0], height: stored[1]))
        } else {
            size = Self.defaultSize
        }
        let storedWidth = store.integer(forKey: Keys.listWidth)
        listWidth = storedWidth > 0 ? Self.clampedListWidth(CGFloat(storedWidth)) : Self.defaultListWidth
        let storedSidebarWidth = store.integer(forKey: Keys.sidebarWidth)
        sidebarWidth = storedSidebarWidth > 0 ? Self.clampedSidebarWidth(CGFloat(storedSidebarWidth)) : Self.defaultSidebarWidth
        prefersSidebar = store.string(forKey: Keys.sidebar) != "hidden"
        showsList = store.string(forKey: Keys.list) != "hidden"
        isWindowOpen = store.string(forKey: Keys.windowOpen) != "hidden"
    }

    func windowWidthChanged(to width: CGFloat) {
        let narrow = width < TokenLayout.narrowWindow
        guard narrow != isNarrow else { return }
        isNarrow = narrow
        showsSidebarWhenNarrow = false
    }

    func width(of column: WindowColumn) -> CGFloat {
        switch column {
        case .sidebar: sidebarWidth
        case .list: listWidth
        }
    }

    func resize(_ column: WindowColumn, to proposed: CGFloat) {
        switch column {
        case .sidebar: sidebarWidth = Self.clampedSidebarWidth(proposed)
        case .list: listWidth = Self.clampedListWidth(proposed)
        }
    }

    func finishResize(_ column: WindowColumn) {
        switch column {
        case .sidebar: store.set(Int(sidebarWidth), forKey: Keys.sidebarWidth)
        case .list: store.set(Int(listWidth), forKey: Keys.listWidth)
        }
    }

    func resetWidth(of column: WindowColumn) {
        switch column {
        case .sidebar: resize(.sidebar, to: Self.defaultSidebarWidth)
        case .list: resize(.list, to: Self.defaultListWidth)
        }
        finishResize(column)
    }

    static func clampedListWidth(_ proposed: CGFloat) -> CGFloat {
        min(max(proposed, listWidths.lowerBound), listWidths.upperBound).rounded()
    }

    static func clampedSidebarWidth(_ proposed: CGFloat) -> CGFloat {
        min(max(proposed, sidebarWidths.lowerBound), sidebarWidths.upperBound).rounded()
    }

    static func clamped(_ proposed: CGSize) -> CGSize {
        clamped(proposed, to: usableArea(of: NSScreen.main)?.size ?? CGSize(width: 1440, height: 900))
    }

    static func usableArea(of screen: NSScreen?) -> NSRect? {
        screen?.visibleFrame.insetBy(dx: screenInset, dy: screenInset)
    }

    static func screen(containing point: CGPoint) -> NSScreen? {
        NSScreen.screens.first { $0.frame.insetBy(dx: -1, dy: -1).contains(point) }
    }

    private static func clamped(_ proposed: CGSize, to room: CGSize) -> CGSize {
        CGSize(
            width: min(max(proposed.width, minimumSize.width), room.width).rounded(.down),
            height: min(max(proposed.height, minimumSize.height), room.height).rounded(.down)
        )
    }

    private enum Keys {
        static let size = "window.size"
        static let windowOpen = "window.open"
        static let listWidth = "window.listWidth"
        static let sidebarWidth = "window.sidebarWidth"
        static let sidebar = "window.sidebar"
        static let list = "window.list"
    }
}
