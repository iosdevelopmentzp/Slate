import AppKit
import Testing
@testable import SlateEditor

@Suite struct HighlightColorTests {
    private func resolved(_ color: NSColor, dark: Bool) -> NSColor {
        var result = color
        NSAppearance(named: dark ? .darkAqua : .aqua)?.performAsCurrentDrawingAppearance {
            result = NSColor(cgColor: color.cgColor)?.usingColorSpace(.sRGB) ?? color
        }
        return result
    }

    @Test func darkYellowIsAWarmDarkFill() {
        let dark = resolved(HighlightColor.yellow.displayColor, dark: true)
        let light = resolved(HighlightColor.yellow.displayColor, dark: false)

        #expect(dark.redComponent > dark.greenComponent)
        #expect(dark.greenComponent > dark.blueComponent)
        #expect(dark.brightnessComponent < light.brightnessComponent)
        #expect(dark.alphaComponent > 0.5)
    }

    @Test func otherColoursKeepTheirDarkFill() {
        let dark = resolved(HighlightColor.green.displayColor, dark: true)

        #expect(abs(dark.alphaComponent - 0.32) < 0.01)
    }
}
