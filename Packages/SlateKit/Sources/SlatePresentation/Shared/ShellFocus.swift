import Foundation
import Observation

@MainActor
@Observable
final class ShellFocus {
    private(set) var column: ShellColumn?
    private(set) var showsRing = false
    private(set) var listRow: ListKeyRow?
    private(set) var reveal: ShellReveal?
    @ObservationIgnored var takeKeys: () -> Void = {}
    @ObservationIgnored private var revealCount = 0

    func isActive(_ column: ShellColumn) -> Bool {
        self.column == column
    }

    func ringsRows(in column: ShellColumn) -> Bool {
        showsRing && self.column == column
    }

    func focusByKeys(_ column: ShellColumn) {
        set(column, ring: true)
    }

    func focusByPointer(_ column: ShellColumn) {
        set(column, ring: false)
        if column == .list {
            setListRow(nil)
        }
        if column.holdsRows {
            takeKeys()
        }
    }

    func textInputChanged(to column: ShellColumn?) {
        guard let column else {
            if self.column?.holdsRows == false { set(nil, ring: false) }
            return
        }
        set(column, ring: false)
    }

    func start(in visible: [ShellColumn]) {
        guard column == nil, let first = [ShellColumn.list, .sidebar].first(where: visible.contains) else { return }
        set(first, ring: false)
    }

    func moveInList(to row: ListKeyRow) {
        setListRow(row.staysOnKeys ? row : nil)
        set(.list, ring: true)
        show(.row(row))
    }

    func moveInSidebar(to source: ListSource) {
        set(.sidebar, ring: true)
        show(.source(source))
    }

    private func show(_ target: ShellRevealTarget) {
        revealCount += 1
        reveal = ShellReveal(token: revealCount, target: target)
    }

    func clearListRow() {
        setListRow(nil)
    }

    private func setListRow(_ row: ListKeyRow?) {
        if listRow != row { listRow = row }
    }

    private func set(_ column: ShellColumn?, ring: Bool) {
        if self.column != column { self.column = column }
        if showsRing != ring { showsRing = ring }
    }
}
