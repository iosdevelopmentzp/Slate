import SwiftUI
import Testing
@testable import SlateUI

@Suite struct BlockRowAccessTests {
    @Test func aRowWithAnActionIsAButton() {
        #expect(BlockRowAccess.traits(hasAction: true, isSelected: false) == .isButton)
    }

    @Test func aRowWithoutAnActionIsNoButton() {
        #expect(BlockRowAccess.traits(hasAction: false, isSelected: false) == [])
    }

    @Test func aSelectedRowSaysSo() {
        #expect(BlockRowAccess.traits(hasAction: true, isSelected: true) == [.isButton, .isSelected])
        #expect(BlockRowAccess.traits(hasAction: false, isSelected: true) == .isSelected)
    }
}
