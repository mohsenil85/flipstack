import SpriteKit

@MainActor
protocol GameSceneDelegate: AnyObject {
    /// Called when the scene wants to commit a move.
    /// Returns true if the move was valid and executed.
    func scene(_ scene: GameScene, didRequestMove splitIndex: Int, placeOnTop: Bool) -> Bool

    /// Returns the current tiles for the given stack after a move completes.
    func currentTiles(for scene: GameScene) -> [Tile]
}
