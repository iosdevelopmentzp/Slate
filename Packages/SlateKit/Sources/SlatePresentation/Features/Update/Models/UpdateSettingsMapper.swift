import Foundation
import SlateDomain

enum UpdateSettingsMapper {
    static func model(state: UpdateStore.State, build: InstalledBuild?, isChecking: Bool, checkError: String?) -> UpdateSettingsModel {
        guard let build else {
            return UpdateSettingsModel(
                version: "Not installed",
                status: "This copy does not check for updates. Updates work in the copy installed with Scripts/install.sh.",
                canCheck: false,
                canUpdate: false
            )
        }
        return UpdateSettingsModel(
            version: "Version \(build.shortCommit)",
            status: status(state: state, isChecking: isChecking, checkError: checkError),
            canCheck: isChecking == false && isRunning(state) == false,
            canUpdate: isChecking == false && isAvailable(state)
        )
    }

    static func status(state: UpdateStore.State, isChecking: Bool, checkError: String?) -> String {
        guard isChecking == false else { return "Checking for updates…" }
        switch state {
        case .idle:
            guard let checkError else { return "Slate is up to date." }
            return "Slate could not check for updates: \(checkError)"
        case .available(let commits):
            return commits.count == 1 ? "An update is ready: 1 change." : "An update is ready: \(commits.count) changes."
        case .running(let phase, _):
            return "\(UpdateBadgeMapper.phaseTitle(phase))…"
        case .failed(let message):
            return "The last update failed: \(message)"
        }
    }

    private static func isRunning(_ state: UpdateStore.State) -> Bool {
        guard case .running = state else { return false }
        return true
    }

    private static func isAvailable(_ state: UpdateStore.State) -> Bool {
        guard case .available = state else { return false }
        return true
    }
}
