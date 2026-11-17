import Foundation

package protocol AssistantRunning: Sendable {
    func ask(_ message: String) async throws -> String
}
