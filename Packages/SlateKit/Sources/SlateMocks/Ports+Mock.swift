import Foundation
import SlateDomain

extension Ports {
    package static func mock(keyValues: any KeyValueStore = InMemoryKeyValueStore()) -> Ports {
        Ports(
            keyValues: keyValues,
            files: MockVaultFileStore(),
            index: MockSearchIndex(),
            builder: MockIndexedNoteBuilder(),
            watcher: MockVaultWatcher(),
            trash: MockTrashRepository(),
            templates: MockTemplateRepository(),
            config: MockVaultConfigRepository(),
            clock: MockClock(),
            attachments: MockAttachmentStore(),
            capture: MockScreenCapture(),
            workspace: MockWorkspace(),
            loginItem: MockLoginItem(),
            system: MockSystemChecks(),
            history: MockHistoryRepository(),
            journal: MockJournalStore(),
            actions: MockActionRunner(),
            exporter: MockExporter(),
            secrets: MockSecretStore(),
            tracker: MockIssueTracker(),
            agentChanges: MockAgentChangeLog(),
            repositories: MockRepositoryInspector(),
            updater: MockAppUpdater(),
            assistant: MockAssistant(),
            appliedPlans: MockAppliedPlanLog()
        )
    }
}
