import SwiftUI
import SlateEditor
import SlateUI

extension View {

    func inject(_ assembly: PresentationAssembly) -> some View {
        self
            .environment(assembly.navigator)
            .environment(assembly.agentMarks)
            .environment(assembly.activity)
            .environment(assembly.toaster)
            .environment(assembly.layout)
            .environment(assembly.focus)
            .environment(assembly.vault)
            .environment(assembly.noteList)
            .environment(assembly.files)
            .environment(assembly.fileViewer)
            .environment(assembly.editor)
            .environment(assembly.search)
            .environment(assembly.settings)
            .environment(assembly.capture)
            .environment(assembly.history)
            .environment(assembly.versions)
            .environment(assembly.backlinks)
            .environment(assembly.updates)
            .environment(assembly.assistant)
            .environment(\.editorPlaceLink, assembly.editor.placeLink)
            .environment(\.hintCenter, assembly.hints)
            .environment(\.blockPress, assembly.press)
            .environment(\.copyToPasteboard, { value, label in assembly.toaster.copy(value, label: label) })
    }
}
