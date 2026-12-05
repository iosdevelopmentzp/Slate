import Foundation

package enum DraftsMigrationPolicy {
    package static func migrated(_ config: SpacesConfig) -> SpacesConfig? {
        guard config.captureSpace == SpacesConfig.legacyDefaultSpace, config.space(SpacesConfig.defaultSpace) == nil else { return nil }
        var updated = config
        updated.spaces.insert(SpacesConfig.drafts, at: 0)
        updated.captureSpace = SpacesConfig.defaultSpace
        if updated.archiveSpace == SpacesConfig.legacyDefaultSpace {
            updated.archiveSpace = SpacesConfig.defaultSpace
        }
        return updated
    }
}
