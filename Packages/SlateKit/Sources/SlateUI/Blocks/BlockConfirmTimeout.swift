import Foundation

package struct BlockConfirmTimeout: Sendable {
    package static let delay: Duration = .seconds(5)

    private let sleep: @Sendable (Duration) async throws -> Void

    package init(sleep: @escaping @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) }) {
        self.sleep = sleep
    }

    package func run(onExpire: () -> Void) async {
        do {
            try await sleep(Self.delay)
        } catch {
            return
        }
        guard Task.isCancelled == false else { return }
        onExpire()
    }
}
