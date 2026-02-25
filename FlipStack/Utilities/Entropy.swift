import Foundation

struct Entropy {
    /// Counts the number of color transitions in the stack
    /// (adjacent pairs with different colors).
    static func transitions(in tiles: [Tile]) -> Int {
        guard tiles.count > 1 else { return 0 }
        var count = 0
        for i in 1..<tiles.count {
            if tiles[i].color != tiles[i - 1].color {
                count += 1
            }
        }
        return count
    }

    /// Computes the normalized disorder score (0 = fully sorted, 1 = max disorder).
    ///
    /// Formula from DESIGN.md Section 4.2:
    ///   disorder = (transitions - (C - 1)) / (maxTransitions - (C - 1))
    ///
    /// where C is the number of distinct colors and maxTransitions = N - 1.
    static func disorderScore(tiles: [Tile], colorCount: Int) -> Double {
        let n = tiles.count
        guard n > 1, colorCount > 1 else { return 0 }

        let t = Double(transitions(in: tiles))
        let minTransitions = Double(colorCount - 1)
        let maxTransitions = Double(n - 1)

        let denominator = maxTransitions - minTransitions
        guard denominator > 0 else { return 0 }

        return max(0, min(1, (t - minTransitions) / denominator))
    }
}
