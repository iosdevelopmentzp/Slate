import Foundation
import SlateDomain

extension EditorStore {
    var diagramFileName: String {
        "\(document?.title ?? StemPolicy.untitled) diagram"
    }

    func openDiagram(_ pdf: Data, quickLook: Bool) async {
        do {
            let url = try await exporter.temporaryFile(pdf, fileName: diagramFileName + ".pdf")
            if quickLook {
                await workspace.quickLook(url)
            } else {
                await workspace.open(url)
            }
        } catch {
            toaster.show("Cannot open the diagram")
            activity.log("Cannot open the diagram", detail: error.localizedDescription, outcome: .failure)
        }
    }

    func saveDiagram(_ png: Data) async {
        do {
            let url = try await exporter.saveToDownloads(png, fileName: diagramFileName + ".png")
            toaster.show("Saved \(url.lastPathComponent) to Downloads")
        } catch {
            toaster.show("Cannot save the diagram to Downloads")
            activity.log("Cannot save the diagram to Downloads", detail: error.localizedDescription, outcome: .failure)
        }
    }
}
