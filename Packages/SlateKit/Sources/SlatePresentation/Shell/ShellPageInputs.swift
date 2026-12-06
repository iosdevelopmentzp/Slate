import CoreGraphics

enum ShellPageInputs {
    static func text(in inputs: [ShellPageInput]) -> Int? {
        inputs.indices
            .filter { inputs[$0].isTextView }
            .max { area(inputs[$0]) < area(inputs[$1]) }
    }

    static func title(in inputs: [ShellPageInput]) -> Int? {
        let text = text(in: inputs)
        let top = text.map { inputs[$0].frame.maxY } ?? -.infinity
        return inputs.indices
            .filter { $0 != text && inputs[$0].frame.maxY > top }
            .max { inputs[$0].frame.maxY < inputs[$1].frame.maxY }
    }

    private static func area(_ input: ShellPageInput) -> CGFloat {
        input.frame.width * input.frame.height
    }
}
