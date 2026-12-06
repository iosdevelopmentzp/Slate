import AppKit
import Testing
@testable import SlateUI

@MainActor
@Suite struct BlockPressTests {
    @Test func theMouseIsDownUntilItGoesUpOrMoves() {
        let press = BlockPress(listens: false)
        press.handle(.leftMouseDown)
        #expect(press.isMouseDown)
        press.handle(.leftMouseUp)
        #expect(press.isMouseDown == false)
        press.handle(.leftMouseDown)
        press.handle(.leftMouseDragged)
        #expect(press.isMouseDown == false)
        press.handle(.leftMouseDown)
        press.handle(.mouseMoved)
        #expect(press.isMouseDown == false)
    }

    @Test func onlyTheHoveredRowWithAnActionShowsThePress() {
        let press = BlockPress(listens: false)
        press.handle(.leftMouseDown)
        #expect(press.isPressing(hasAction: true, isHovered: true))
        #expect(press.isPressing(hasAction: true, isHovered: false) == false)
        #expect(press.isPressing(hasAction: false, isHovered: true) == false)
    }

    @Test func noPressWhileTheMouseIsUp() {
        let press = BlockPress(listens: false)
        #expect(press.isPressing(hasAction: true, isHovered: true) == false)
    }
}
