import Foundation

struct Puzzle {
    let colorCount: Int
    let tilesPerColor: Int
    let optimalMoves: Int

    var totalTiles: Int { colorCount * tilesPerColor }

    /// Star thresholds based on move count relative to optimal.
    func stars(forMoves moves: Int) -> Int {
        if moves <= optimalMoves {
            return 3
        } else if moves <= optimalMoves + 2 {
            return 2
        } else {
            return 1
        }
    }

    /// Generates a shuffled starting stack for this puzzle.
    func generateStack() -> GameStack {
        let colors = Array(TileColor.allCases.prefix(colorCount))
        var tiles: [Tile] = []
        for color in colors {
            for _ in 0..<tilesPerColor {
                tiles.append(Tile(color: color))
            }
        }
        tiles.shuffle()
        return GameStack(tiles: tiles)
    }
}
