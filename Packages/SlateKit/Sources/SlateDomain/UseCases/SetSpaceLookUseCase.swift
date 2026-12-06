import Foundation

package struct SetSpaceLookUseCase: Sendable {
    let config: any VaultConfigRepository

    package func execute(_ space: SpaceName, color: SpaceColor? = nil, icon: String? = nil) async throws -> SpacesConfig {
        var spaces = try await config.spaces()
        guard let index = spaces.spaces.firstIndex(where: { $0.folder == space }) else { throw VaultEditError.noFolder(space.rawValue) }
        if let color { spaces.spaces[index].color = color }
        if let icon { spaces.spaces[index].icon = icon }
        try await config.saveSpaces(spaces)
        return spaces
    }
}
