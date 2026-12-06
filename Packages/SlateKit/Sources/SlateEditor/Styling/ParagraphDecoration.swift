import AppKit

nonisolated enum ParagraphDecoration: Equatable {
    case none
    case bullet(level: Int)
    case number(Int)
    case checkbox(done: Bool)
    case quote
    case callout(marker: String, header: Bool)
    case block(raw: Bool)

    static func of(_ attributes: [NSAttributedString.Key: Any]) -> ParagraphDecoration {
        let block = BlockAttributes(attributes)
        switch block.kind {
        case .bullet: return .bullet(level: block.indent)
        case .numbered: return .number(attributes[.slateListNumber] as? Int ?? 1)
        case .checklist: return .checkbox(done: block.isDone)
        case .quote: return block.callout.map { .callout(marker: $0, header: block.isCalloutHeader) } ?? .quote
        case .monospaced: return .block(raw: false)
        case .raw: return .block(raw: true)
        default: return .none
        }
    }

    var calloutMarker: String? {
        guard case .callout(let marker, _) = self else { return nil }
        return marker
    }

    static func continuesCallout(_ attributes: [NSAttributedString.Key: Any]) -> Bool {
        if case .callout(_, let header) = of(attributes) { return header == false }
        return quoteFrame(of: attributes).calloutMarker != nil
    }

    static func quoteFrame(of attributes: [NSAttributedString.Key: Any]) -> ParagraphDecoration {
        let block = BlockAttributes(attributes)
        guard block.isQuoted, block.continuesList else { return .none }
        return block.callout.map { .callout(marker: $0, header: false) } ?? .quote
    }
}
