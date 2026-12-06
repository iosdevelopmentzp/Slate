import Foundation

package struct ReorderSpaceUseCase: Sendable {
    let config: any VaultConfigRepository

    package func execute(_ space: SpaceName, to place: SpacePlace) async throws -> SpacesConfig {
        var spaces = try await config.spaces()
        spaces.spaces = try SpaceOrderPolicy.reordered(spaces.spaces, moving: space, to: place)
        try await config.saveSpaces(spaces)
        return spaces
    }

    package func execute(_ space: SpaceName, by offset: Int) async throws -> SpacesConfig {
        let spaces = try await config.spaces()
        guard let place = SpaceOrderPolicy.place(of: space, by: offset, in: spaces.spaces) else { return spaces }
        return try await execute(space, to: place)
    }
}
