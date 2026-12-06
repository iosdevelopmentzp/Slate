import SwiftUI
import SlateDomain
import SlateUI

struct SearchMatchText: View {
    let text: String
    let words: [String]

    var body: some View {
        Text(marked)
    }

    private var marked: AttributedString {
        let ns = text as NSString
        var result = AttributedString()
        var cursor = 0
        for range in SearchResultMapper.marks(in: text, words: words) {
            if range.location > cursor {
                result += AttributedString(ns.substring(with: NSRange(location: cursor, length: range.location - cursor)))
            }
            var match = AttributedString(ns.substring(with: range))
            match.backgroundColor = TokenColor.matchFill
            result += match
            cursor = range.upperBound
        }
        if cursor < ns.length {
            result += AttributedString(ns.substring(from: cursor))
        }
        return result
    }
}

#Preview("Light") {
    SearchMatchText(text: "Book the room near the coast", words: ["coast"])
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SearchMatchText(text: "Book the room near the coast", words: ["coast"])
        .padding()
        .preferredColorScheme(.dark)
}
