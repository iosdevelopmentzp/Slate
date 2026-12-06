import Observation
import SlateDomain
import SlateUI

@MainActor
@Observable
final class Toaster {
    static let duration: Duration = .seconds(4)
    static let undoDuration: Duration = .seconds(5)

    @ObservationIgnored private let write: (String) -> Void

    private(set) var text: String?
    private(set) var role: ToastRole = .info
    private(set) var serial = 0
    @ObservationIgnored private(set) var action: ToastAction?

    @ObservationIgnored private var hideTask: Task<Void, Never>?

    init(write: @escaping (String) -> Void) {
        self.write = write
    }

    var actionTitle: String? {
        text == nil ? nil : action?.title
    }

    var countdown: Duration? {
        actionTitle == nil ? nil : Self.undoDuration
    }

    func copy(_ value: String, label: String) {
        write(value)
        show("\(label) copied", role: .success)
    }

    func show(_ message: String, action: ToastAction? = nil, role: ToastRole = .info) {
        hideTask?.cancel()
        self.action = action
        self.role = role
        serial += 1
        text = message
        let duration = Self.lifetime(hasAction: action != nil)
        hideTask = Task { [weak self] in
            try? await Task.sleep(for: duration)
            guard Task.isCancelled == false else { return }
            guard let self else { return }
            dismiss()
        }
    }

    func performAction() {
        let action = action
        dismiss()
        action?.perform()
    }

    func dismiss() {
        hideTask?.cancel()
        action = nil
        text = nil
    }

    static func lifetime(hasAction: Bool) -> Duration {
        hasAction ? undoDuration : duration
    }
}
