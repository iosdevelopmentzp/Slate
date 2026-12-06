import Foundation
import SlateDomain

extension MCPToolRunner {
    func runGuideTool(_ name: String, _ arguments: MCPArguments) async throws -> String? {
        switch name {
        case "slate_guide": try arguments.string("topic").map { try SlateGuide.topic($0).page } ?? SlateGuide.index
        default: nil
        }
    }
}
