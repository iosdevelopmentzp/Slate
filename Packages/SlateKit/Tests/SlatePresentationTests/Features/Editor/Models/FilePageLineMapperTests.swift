import Foundation
import SlateDomain
import SlateUI
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct FilePageLineMapperTests {
    @Test func theLineHasTheSizeAndTheEditDate() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let meta = FileMeta(path: VaultPath(rawValue: "Work/crash.log"), created: now, modified: now, size: 2048)

        #expect(FilePageLineMapper.detail(for: meta, now: now) == "\(ByteFormat.text(2048)) · Edited \(ListDate.text(now, now: now, calendar: .current))")
    }

    @Test func onlyAPreviewIsPreviewOnly() {
        #expect(FilePageLineMapper.isPreviewOnly(.preview))
        #expect(FilePageLineMapper.isPreviewOnly(.text) == false)
        #expect(FilePageLineMapper.isPreviewOnly(.loading) == false)
        #expect(FilePageLineMapper.isPreviewOnly(.missing) == false)
    }
}
