import Foundation

package enum AssistantPromptPolicy {
    package static let maxNoteLength = 400_000

    package static let builtIn = [
        AssistantPrompt(id: "summarize", title: "Summarize", instruction: "Summarize this note in a few short bullet points. Keep ticket keys, names and numbers."),
        AssistantPrompt(id: "open-items", title: "Open Items", instruction: "List what is still open in this note: tasks, questions and next steps. Write a checklist (- [ ] item), one line per item. Leave out what is done."),
        AssistantPrompt(id: "standup", title: "Standup Update", instruction: "Write a short standup update from this note: what was done, what is next, what blocks. Three short sections with bullet points."),
    ]

    package static func prompt(fileName: String, text: String) -> AssistantPrompt? {
        let instruction = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = (fileName as NSString).deletingPathExtension.trimmingCharacters(in: .whitespaces)
        guard instruction.isEmpty == false, title.isEmpty == false else { return nil }
        return AssistantPrompt(id: "file:\(fileName)", title: title, instruction: instruction)
    }

    package static func question(_ text: String) -> AssistantPrompt? {
        let instruction = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard instruction.isEmpty == false else { return nil }
        return AssistantPrompt(id: "question", title: instruction, instruction: instruction)
    }

    package static func message(_ prompt: AssistantPrompt, title: String, body: String) -> String {
        let note = body.count > maxNoteLength ? String(body.prefix(maxNoteLength)) + "\n\n(The note is longer; the rest is cut.)" : body
        return """
        \(prompt.instruction)

        Answer in Markdown, in the language of the note. Give only the answer, with no lead-in.

        <note title="\(title)">
        \(note)
        </note>
        """
    }
}
