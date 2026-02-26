import SwiftUI
import SpriteKit
import Combine

@MainActor
final class GameCoordinator: ObservableObject {
    let engine: GameEngine
    let scene: GameScene
    private var cancellables = Set<AnyCancellable>()

    init(puzzle: Puzzle = Puzzle(colorCount: 3, tilesPerColor: 2, optimalMoves: 3)) {
        let engine = GameEngine(puzzle: puzzle)
        let scene = GameScene(size: CGSize(width: 400, height: 600))
        scene.scaleMode = .aspectFill
        scene.anchorPoint = CGPoint(x: 0.5, y: 0.5)

        self.engine = engine
        self.scene = scene

        scene.gameSceneDelegate = self
        scene.loadTiles(engine.stack.tiles)

        // Forward engine's objectWillChange so SwiftUI redraws HUD
        engine.objectWillChange
            .sink { [weak self] in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }

    func undo() {
        engine.undo()
        scene.loadTiles(engine.stack.tiles)
    }
}

// MARK: - GameSceneDelegate

extension GameCoordinator: GameSceneDelegate {
    func scene(_ scene: GameScene, didRequestMove splitIndex: Int, placeOnTop: Bool) -> Bool {
        let success = engine.performMove(splitAt: splitIndex, placeOnTop: placeOnTop)
        return success
    }

    func currentTiles(for scene: GameScene) -> [Tile] {
        engine.stack.tiles
    }
}
