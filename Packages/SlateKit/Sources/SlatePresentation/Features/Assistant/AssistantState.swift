import Foundation

enum AssistantState: Equatable {
    case idle
    case asking(String)
    case answered(String, String)
    case failed(String, String)

    var answer: String? {
        guard case .answered(_, let answer) = self else { return nil }
        return answer
    }

    var title: String? {
        switch self {
        case .idle: nil
        case .asking(let title), .answered(let title, _), .failed(let title, _): title
        }
    }
}
