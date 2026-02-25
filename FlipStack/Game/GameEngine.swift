import Foundation

struct Move {
    let splitIndex: Int
    let flippedChunk: [Tile]
    let placedOnTop: Bool
    let previousTiles: [Tile]
}

class GameEngine: ObservableObject {
    @Published private(set) var stack: GameStack
    @Published private(set) var moveCount: Int = 0
    @Published private(set) var isSolved: Bool = false

    let puzzle: Puzzle
    private var undoStack: [Move] = []

    init(puzzle: Puzzle) {
        self.puzzle = puzzle
        self.stack = puzzle.generateStack()
    }

    init(puzzle: Puzzle, stack: GameStack) {
        self.puzzle = puzzle
        self.stack = stack
    }

    /// Checks whether placing `chunk` on the stack is legal.
    /// The tile at the join point of the chunk must match the color of the tile it touches.
    func isValidMove(chunk: [Tile], onTop: Bool) -> Bool {
        guard !stack.tiles.isEmpty, !chunk.isEmpty else { return true }

        if onTop {
            let stackTop = stack.tiles.last!
            let chunkBottom = chunk.first!
            return stackTop.color == chunkBottom.color
        } else {
            let stackBottom = stack.tiles.first!
            let chunkTop = chunk.last!
            return stackBottom.color == chunkTop.color
        }
    }

    /// Performs a split-flip-place move.
    /// Returns true if the move was executed, false if invalid.
    @discardableResult
    func performMove(splitAt index: Int, placeOnTop: Bool) -> Bool {
        let (bottom, top) = stack.split(at: index)
        let flipped = GameStack.flip(top)

        // Temporarily set stack to bottom portion to check validity
        let previousTiles = stack.tiles
        stack.setTiles(bottom)

        guard isValidMove(chunk: flipped, onTop: placeOnTop) else {
            // Restore original state
            stack.setTiles(previousTiles)
            return false
        }

        stack.place(flipped, onTop: placeOnTop)
        moveCount += 1

        undoStack.append(Move(
            splitIndex: index,
            flippedChunk: flipped,
            placedOnTop: placeOnTop,
            previousTiles: previousTiles
        ))

        isSolved = checkWinCondition()
        return true
    }

    /// Undoes the last move. Undone moves don't count toward final score.
    func undo() {
        guard let lastMove = undoStack.popLast() else { return }
        stack.setTiles(lastMove.previousTiles)
        moveCount -= 1
        isSolved = false
    }

    /// Checks if all tiles of each color are in contiguous groups.
    func checkWinCondition() -> Bool {
        let tiles = stack.tiles
        guard tiles.count > 1 else { return true }

        var seenColors: Set<TileColor> = []
        var currentColor = tiles[0].color
        seenColors.insert(currentColor)

        for i in 1..<tiles.count {
            if tiles[i].color != currentColor {
                // Starting a new color group
                if seenColors.contains(tiles[i].color) {
                    // We've already seen this color — it's not contiguous
                    return false
                }
                currentColor = tiles[i].color
                seenColors.insert(currentColor)
            }
        }
        return true
    }

    var stars: Int {
        puzzle.stars(forMoves: moveCount)
    }

    var canUndo: Bool {
        !undoStack.isEmpty
    }
}
