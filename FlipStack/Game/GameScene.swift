import SpriteKit

class GameScene: SKScene {
    private var tileNodes: [SKShapeNode] = []
    private let tileWidth: CGFloat = 200
    private let tileHeight: CGFloat = 40
    private let tileSpacing: CGFloat = 4

    var tiles: [Tile] = [] {
        didSet { renderStack() }
    }

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.96, green: 0.95, blue: 0.93, alpha: 1.0)
        renderStack()
    }

    private func renderStack() {
        tileNodes.forEach { $0.removeFromParent() }
        tileNodes.removeAll()

        let totalHeight = CGFloat(tiles.count) * (tileHeight + tileSpacing)
        let startY = -totalHeight / 2 + tileHeight / 2

        for (index, tile) in tiles.enumerated() {
            let node = SKShapeNode(rectOf: CGSize(width: tileWidth, height: tileHeight), cornerRadius: 8)
            node.fillColor = skColor(for: tile.color)
            node.strokeColor = SKColor(white: 0.0, alpha: 0.15)
            node.lineWidth = 1
            node.position = CGPoint(x: 0, y: startY + CGFloat(index) * (tileHeight + tileSpacing))
            node.name = "tile_\(index)"
            addChild(node)
            tileNodes.append(node)
        }
    }

    private func skColor(for color: TileColor) -> SKColor {
        switch color {
        case .red:    return SKColor(red: 0.91, green: 0.30, blue: 0.24, alpha: 1.0)
        case .blue:   return SKColor(red: 0.20, green: 0.60, blue: 0.86, alpha: 1.0)
        case .green:  return SKColor(red: 0.18, green: 0.80, blue: 0.44, alpha: 1.0)
        case .yellow: return SKColor(red: 0.95, green: 0.77, blue: 0.06, alpha: 1.0)
        case .purple: return SKColor(red: 0.61, green: 0.35, blue: 0.71, alpha: 1.0)
        case .orange: return SKColor(red: 0.95, green: 0.55, blue: 0.13, alpha: 1.0)
        case .teal:   return SKColor(red: 0.10, green: 0.74, blue: 0.61, alpha: 1.0)
        }
    }
}
