import Foundation
import SlateDomain

struct MockAssistant: AssistantRunning {
    func ask(_ message: String) async throws -> String {
        "- The login screen keeps the last used email.\n- Two questions wait for the backend team."
    }
}
