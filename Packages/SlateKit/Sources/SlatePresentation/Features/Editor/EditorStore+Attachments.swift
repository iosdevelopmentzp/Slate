import Foundation
import SlateDomain

extension EditorStore {
    func resolveLink(_ link: String) -> URL? {
        if let url = URL(string: link), url.isFileURL {
            return url
        }
        guard let document, let path = AttachmentPolicy.vaultPath(ofLink: link, from: document.path) else { return nil }
        return vaultRoot.appendingPathComponent(path, isDirectory: false)
    }

    func pasteImage(_ data: Data, fileExtension: String) async {
        guard let note = document else { return }
        do {
            let markdown = try await importAttachment.execute(data: data, fileExtension: fileExtension, for: note.path)
            await place(markdown, in: note)
        } catch {
            report("Cannot add the image", error)
        }
    }

    func pasteFiles(_ urls: [URL]) async {
        guard let note = document, urls.isEmpty == false else { return }
        let links = urls.compactMap(noteLink(for:))
        let files = urls.filter { noteLink(for: $0) == nil }
        guard files.isEmpty == false else {
            insert(links.joined(separator: "\n"))
            return
        }
        do {
            let result = try await importAttachment.execute(files: files, for: note.path)
            await place((links + [result.text]).joined(separator: "\n"), in: note)
            if result.linkedInPlace.isEmpty == false {
                toaster.show("Large files are linked, not copied")
                activity.log("Linked large files in place", detail: result.linkedInPlace.joined(separator: ", "), outcome: .success)
            }
        } catch {
            report("Cannot add the file", error)
        }
    }

    func noteLink(for url: URL) -> String? {
        guard let relative = url.relativePath(inside: vaultRoot) else { return nil }
        let path = VaultPath(rawValue: relative)
        return path.isNote ? "[[\(path.stem)]]" : nil
    }

    func screenshot(_ mode: CaptureMode) async {
        guard let note = document, isCapturing == false else { return }
        isCapturing = true
        let hides = mode != .simulator
        if hides { panel.hideForCapture() }
        defer {
            if hides { panel.showAfterCapture() }
            isCapturing = false
        }
        do {
            guard let markdown = try await attachScreenshot.execute(mode, for: note.path) else { return }
            await place(markdown, in: note)
        } catch where mode == .simulator {
            toaster.show("No Simulator is running. Start one in Xcode, then try again.")
            activity.log("Simulator screenshot failed", detail: error.localizedDescription, outcome: .failure)
        } catch {
            toaster.show("Screenshot failed")
            activity.log("Screenshot failed. Allow Slate in System Settings → Privacy & Security → Screen Recording.", detail: error.localizedDescription, outcome: .failure)
        }
    }

    func openURL(_ target: String) async {
        if let url = URL(string: target), let scheme = url.scheme?.lowercased(), scheme != "file" {
            await workspace.open(url)
            return
        }
        guard let document, let relative = AttachmentPolicy.vaultPath(ofLink: target, from: document.path) else { return }
        let path = VaultPath(rawValue: relative)
        if path.isNote, let summary = try? await index.summaries(space: nil).first(where: { $0.path == path }) {
            navigator.select(summary.id)
            return
        }
        await workspace.open(vaultRoot.appendingPathComponent(relative, isDirectory: false))
    }

    func linkTargets() async -> [String] {
        let summaries = (try? await index.summaries(space: nil)) ?? []
        var seen = Set<String>()
        return summaries
            .map(\.path.stem)
            .filter { seen.insert($0.lowercased()).inserted }
            .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    func openWikilink(_ target: String) async {
        let parsed = WikilinkPolicy.parse(target)
        let heading = parsed.heading.flatMap { $0.isEmpty ? nil : $0 }
        guard parsed.stem.isEmpty == false else {
            if let heading { revealHeading(heading) }
            return
        }
        do {
            let candidates = try await index.notes(named: parsed.stem)
            let name = parsed.space.map { "\($0)/\(parsed.stem)" } ?? parsed.stem
            if let found = WikilinkPolicy.resolve(name, candidates: candidates, from: document?.path) {
                if let heading, found.id == document?.id {
                    revealHeading(heading)
                    return
                }
                if let heading { pendingHeading = (found.id, heading) }
                navigator.select(found.id)
                return
            }
            let space = parsed.space.map(SpaceName.init(rawValue:)) ?? document?.path.space
            let created = try await create.execute(NoteDraft(title: parsed.stem, space: space))
            events.post(.indexUpdated)
            events.post(.noteCreated(created.document.id, caret: created.caret))
            navigator.select(created.document.id)
            toaster.show("Made the note \(created.document.title)")
        } catch {
            report("Cannot open the linked note", error)
        }
    }

    func markUp(_ link: String) async {
        guard let url = resolveLink(link) else { return }
        await workspace.markUp(url)
        toaster.show("Save in Preview, and the note shows the new image.")
    }

    func attachment(_ link: String, quickLook: Bool) async {
        guard let url = resolveLink(link) else { return }
        if quickLook {
            await workspace.quickLook(url)
        } else {
            await workspace.open(url)
        }
    }

    func saveToDownloads(_ link: String) async {
        guard let url = resolveLink(link) else { return }
        do {
            let saved = try await exporter.copyToDownloads(url)
            toaster.show("Saved \(saved.lastPathComponent) to Downloads")
        } catch {
            report("Cannot save the image to Downloads", error)
        }
    }

    func reveal(_ link: String) async {
        guard let url = resolveLink(link) else { return }
        await workspace.reveal(url)
    }

    func insert(_ markdown: String) {
        guard markdown.isEmpty == false else { return }
        insertionCounter += 1
        insertion = MarkdownInsertion(token: insertionCounter, markdown: markdown)
    }

    private func place(_ markdown: String, in note: NoteDocument) async {
        if let document, document.id == note.id || document.path == note.path {
            insert(markdown)
            return
        }
        do {
            let target: AppendTarget = note.header.id.map { .id($0) } ?? .path(note.path)
            let saved = try await append.execute(markdown, to: target, section: nil)
            events.post(.indexUpdated)
            events.post(.vaultChanged([saved.path]))
            toaster.show("Added to the end of \(saved.title)")
        } catch {
            report("Cannot add the file to \(note.title)", error)
        }
    }

    private func report(_ title: String, _ error: any Error) {
        toaster.show(title)
        activity.log(title, detail: error.localizedDescription, outcome: .failure)
    }
}
