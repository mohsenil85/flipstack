import Foundation

struct GameStack {
    private(set) var tiles: [Tile]

    init(tiles: [Tile]) {
        self.tiles = tiles
    }

    /// Splits the stack at the given index.
    /// Returns a tuple of (bottom portion, top portion).
    /// The split point is inclusive for the bottom: tiles[0..<index] stay, tiles[index...] are removed.
    func split(at index: Int) -> (bottom: [Tile], top: [Tile]) {
        guard index > 0, index < tiles.count else {
            return (tiles, [])
        }
        let bottom = Array(tiles[0..<index])
        let top = Array(tiles[index...])
        return (bottom, top)
    }

    /// Returns the given chunk reversed (flipped).
    static func flip(_ chunk: [Tile]) -> [Tile] {
        chunk.reversed()
    }

    /// Places a chunk on top of or below the remaining stack.
    /// `onTop: true` places the chunk above the base; `false` places it below.
    mutating func place(_ chunk: [Tile], onTop: Bool) {
        if onTop {
            tiles.append(contentsOf: chunk)
        } else {
            tiles.insert(contentsOf: chunk, at: 0)
        }
    }

    /// Replaces the entire tile array (used after a split).
    mutating func setTiles(_ newTiles: [Tile]) {
        tiles = newTiles
    }

    var count: Int { tiles.count }
    var isEmpty: Bool { tiles.isEmpty }

    subscript(index: Int) -> Tile {
        tiles[index]
    }
}
