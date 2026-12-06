import Testing
@testable import SlateUI

@Suite struct TokenMotionTests {
    @Test func pressAndHoverInShowAtOnce() {
        #expect(TokenMotion.spec(.press, reduceMotion: false) == nil)
        #expect(TokenMotion.spec(.hoverIn, reduceMotion: false) == nil)
        #expect(TokenMotion.hover(isHovered: true) == nil)
    }

    @Test func hoverOutEasesOutIn120Milliseconds() {
        #expect(TokenMotion.spec(.hoverOut, reduceMotion: false) == MotionSpec(curve: .easeOut, milliseconds: 120))
        #expect(TokenMotion.hover(isHovered: false) != nil)
    }

    @Test func revealAndLayoutTakeTheirDurations() {
        #expect(TokenMotion.spec(.reveal, reduceMotion: false) == MotionSpec(curve: .smooth, milliseconds: 180))
        #expect(TokenMotion.spec(.layout, reduceMotion: false) == MotionSpec(curve: .smooth, milliseconds: 260))
    }

    @Test func reduceMotionTurnsRevealAndLayoutIntoAShortFade() {
        let fade = MotionSpec(curve: .fade, milliseconds: 120)

        #expect(TokenMotion.spec(.reveal, reduceMotion: true) == fade)
        #expect(TokenMotion.spec(.layout, reduceMotion: true) == fade)
    }

    @Test func reduceMotionLeavesPressAndHoverAsTheyAre() {
        for kind in [MotionKind.press, .hoverIn, .hoverOut] {
            #expect(TokenMotion.spec(kind, reduceMotion: true) == TokenMotion.spec(kind, reduceMotion: false))
        }
    }

    @Test func noMotionIsLongerThan260Milliseconds() {
        let specs = MotionKind.allCases.flatMap { [TokenMotion.spec($0, reduceMotion: false), TokenMotion.spec($0, reduceMotion: true)] }

        #expect(specs.compactMap { $0?.milliseconds }.allSatisfy { $0 <= 260 })
    }
}
