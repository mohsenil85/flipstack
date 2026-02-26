import SpriteKit

class GameScene: SKScene {

    // MARK: - Public

    weak var gameSceneDelegate: GameSceneDelegate?

    func loadTiles(_ newTiles: [Tile]) {
        tileOrder = newTiles

        // Remove nodes for tiles that no longer exist
        let currentIDs = Set(newTiles.map(\.id))
        for (id, node) in tileNodeMap where !currentIDs.contains(id) {
            node.removeFromParent()
            tileNodeMap.removeValue(forKey: id)
        }

        // Create nodes for new tiles, reuse existing ones
        for tile in newTiles {
            if tileNodeMap[tile.id] == nil {
                let node = makeTileNode(for: tile)
                addChild(node)
                tileNodeMap[tile.id] = node
            }
        }

        // Position all nodes
        positionAllTiles(animated: false)

        // Start breathing
        startBreathing()
    }

    // MARK: - Constants

    private let tileWidth: CGFloat = 200
    private let tileHeight: CGFloat = 40
    private let tileSpacing: CGFloat = 4
    private let splitGap: CGFloat = 24
    private let swipeThresholdX: CGFloat = 30
    private let swipeThresholdY: CGFloat = 20

    // MARK: - State

    private var phase: InteractionPhase = .idle
    private var tileNodeMap: [UUID: SKShapeNode] = [:]
    private var tileOrder: [Tile] = []

    // Gesture tracking
    private var touchStartPosition: CGPoint = .zero
    private var touchStartTime: TimeInterval = 0
    private var activeSplitIndex: Int = 0
    private var originalNodePositions: [UUID: CGPoint] = [:]
    private var placeOnTop: Bool = true

    // Ghost preview
    private var ghostNodes: [SKShapeNode] = []
    private var lastPreviewOnTop: Bool? = nil

    // Breathing
    private let breathingKey = "breathing"

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.96, green: 0.95, blue: 0.93, alpha: 1.0)
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard phase == .idle, let touch = touches.first else { return }
        touchStartPosition = touch.location(in: self)
        touchStartTime = touch.timestamp
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let current = touch.location(in: self)
        let dx = current.x - touchStartPosition.x
        let dy = current.y - touchStartPosition.y

        switch phase {
        case .idle:
            // Detect horizontal swipe to trigger split
            if abs(dx) > swipeThresholdX && abs(dy) < swipeThresholdY {
                let splitIndex = splitIndexFromTouch(touchStartPosition)
                guard splitIndex > 0, splitIndex < tileOrder.count else { return }
                activeSplitIndex = splitIndex
                stopBreathing()
                saveOriginalPositions()
                beginSplit()
            }

        case .dragging:
            updateDrag(touchPosition: current)

        default:
            break
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        switch phase {
        case .idle:
            break // No gesture recognized
        case .splitting:
            break // Split animation still running, will auto-transition
        case .dragging:
            commitMove()
        case .animating, .rejected:
            break // Ignore during animations
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        cancelInteraction()
    }

    // MARK: - Split

    private func beginSplit() {
        phase = .splitting
        HapticManager.shared.playSplit()

        let halfGap = splitGap / 2
        let group = DispatchGroup()

        for (index, tile) in tileOrder.enumerated() {
            guard let node = tileNodeMap[tile.id] else { continue }
            let offset: CGFloat = index < activeSplitIndex ? -halfGap : halfGap
            let target = CGPoint(x: node.position.x, y: node.position.y + offset)

            group.enter()
            node.run(SKAction.move(to: target, duration: 0.2).eased(.easeOut)) {
                group.leave()
            }
        }

        group.notify(queue: .main) { [weak self] in
            self?.phase = .dragging
            self?.saveOriginalPositions() // Save post-split positions for snap-back
            self?.lastPreviewOnTop = nil
        }
    }

    // MARK: - Drag

    private func updateDrag(touchPosition: CGPoint) {
        let dy = touchPosition.y - touchStartPosition.y

        // Move chunk tiles (top portion = activeSplitIndex..< count)
        for i in activeSplitIndex..<tileOrder.count {
            let tile = tileOrder[i]
            guard let node = tileNodeMap[tile.id],
                  let original = originalNodePositions[tile.id] else { continue }
            node.position = CGPoint(x: original.x, y: original.y + dy)
        }

        // Determine placement direction
        let chunkCenterY = averageY(of: Array(tileOrder[activeSplitIndex...]))
        let baseCenterY = averageY(of: Array(tileOrder[..<activeSplitIndex]))
        let newPlaceOnTop = chunkCenterY > baseCenterY
        placeOnTop = newPlaceOnTop

        // Update ghost preview only when direction changes
        if newPlaceOnTop != lastPreviewOnTop {
            lastPreviewOnTop = newPlaceOnTop
            updateGhostPreview()
        }
    }

    private func averageY(of tiles: [Tile]) -> CGFloat {
        guard !tiles.isEmpty else { return 0 }
        let sum = tiles.compactMap { tileNodeMap[$0.id]?.position.y }.reduce(0, +)
        return sum / CGFloat(tiles.count)
    }

    // MARK: - Ghost Preview

    private func updateGhostPreview() {
        clearGhosts()

        let chunkTiles = Array(tileOrder[activeSplitIndex...])
        let baseTiles = Array(tileOrder[..<activeSplitIndex])
        let flippedChunk = chunkTiles.reversed()

        // Compute where the flipped chunk would land
        let totalCount = tileOrder.count
        let targetPositions: [CGPoint]

        if placeOnTop {
            // Chunk goes above base
            targetPositions = (0..<flippedChunk.count).map { i in
                positionForTileAt(index: baseTiles.count + i, totalCount: totalCount)
            }
        } else {
            // Chunk goes below base
            targetPositions = (0..<flippedChunk.count).map { i in
                positionForTileAt(index: i, totalCount: totalCount)
            }
        }

        for (i, tile) in flippedChunk.enumerated() {
            let ghost = SKShapeNode(rectOf: CGSize(width: tileWidth, height: tileHeight), cornerRadius: 8)
            ghost.fillColor = skColor(for: tile.color)
            ghost.strokeColor = .clear
            ghost.alpha = 0.3
            ghost.zPosition = -1
            ghost.position = targetPositions[i]
            addChild(ghost)
            ghostNodes.append(ghost)
        }
    }

    private func clearGhosts() {
        ghostNodes.forEach { $0.removeFromParent() }
        ghostNodes.removeAll()
        lastPreviewOnTop = nil
    }

    // MARK: - Commit Move

    private func commitMove() {
        guard let delegate = gameSceneDelegate else {
            cancelInteraction()
            return
        }

        let success = delegate.scene(self, didRequestMove: activeSplitIndex, placeOnTop: placeOnTop)

        if success {
            clearGhosts()
            playFlipAndLandAnimation()
        } else {
            clearGhosts()
            playRejectionAnimation()
        }
    }

    // MARK: - Flip + Land Animation

    private func playFlipAndLandAnimation() {
        phase = .animating

        let chunkTiles = Array(tileOrder[activeSplitIndex...])
        let chunkNodeIDs = chunkTiles.map(\.id)

        // Container for the chunk to flip together
        let container = SKNode()
        container.position = .zero
        addChild(container)

        // Reparent chunk nodes into container
        var localPositions: [UUID: CGPoint] = [:]
        for id in chunkNodeIDs {
            guard let node = tileNodeMap[id] else { continue }
            let posInScene = node.position
            localPositions[id] = posInScene
            node.removeFromParent()
            node.position = posInScene
            container.addChild(node)
        }

        let flipDuration: TimeInterval = 0.25
        let landDuration: TimeInterval = 0.3

        HapticManager.shared.playFlip(tileCount: chunkTiles.count)

        // Phase 1: Scale Y to 0 (flip first half)
        let scaleDown = SKAction.scaleY(to: 0.0, duration: flipDuration / 2)
        scaleDown.timingMode = .easeIn

        // Phase 2: Reverse tile order visually, then scale back
        let reorder = SKAction.run { [weak self] in
            guard let self else { return }
            // Reverse positions within chunk
            let positions = chunkNodeIDs.compactMap { localPositions[$0] }
            let reversedPositions = positions.reversed()
            for (i, id) in chunkNodeIDs.enumerated() {
                if let node = self.tileNodeMap[id], i < Array(reversedPositions).count {
                    node.position = Array(reversedPositions)[i]
                }
            }
        }

        let scaleUp = SKAction.scaleY(to: 1.0, duration: flipDuration / 2)
        scaleUp.timingMode = .easeOut

        let flipSequence = SKAction.sequence([scaleDown, reorder, scaleUp])

        container.run(flipSequence) { [weak self] in
            guard let self else { return }

            // Reparent nodes back to scene
            for id in chunkNodeIDs {
                guard let node = self.tileNodeMap[id] else { continue }
                let posInContainer = node.position
                node.removeFromParent()
                node.position = posInContainer
                self.addChild(node)
            }
            container.removeFromParent()

            // Get fresh tile order from engine
            guard let delegate = self.gameSceneDelegate else { return }
            let newTiles = delegate.currentTiles(for: self)
            self.tileOrder = newTiles

            // Remove stale nodes
            let currentIDs = Set(newTiles.map(\.id))
            for (id, node) in self.tileNodeMap where !currentIDs.contains(id) {
                node.removeFromParent()
                self.tileNodeMap.removeValue(forKey: id)
            }

            HapticManager.shared.playLand(tileCount: chunkTiles.count)

            // Animate to final positions
            let group = DispatchGroup()
            for (index, tile) in newTiles.enumerated() {
                guard let node = self.tileNodeMap[tile.id] else { continue }
                let target = self.positionForTileAt(index: index, totalCount: newTiles.count)

                group.enter()
                let move = SKAction.move(to: target, duration: landDuration)
                move.timingMode = .easeOut

                // Squash-and-settle
                let squash = SKAction.scaleY(to: 0.85, duration: 0.08)
                let settle = SKAction.scaleY(to: 1.0, duration: 0.12)
                settle.timingMode = .easeOut
                let bounce = SKAction.sequence([squash, settle])

                node.run(SKAction.sequence([move, bounce])) {
                    group.leave()
                }
            }

            // Color-match pulse at join point
            self.playJoinPulse()

            group.notify(queue: .main) { [weak self] in
                self?.phase = .idle
                self?.startBreathing()
            }
        }
    }

    private func playJoinPulse() {
        // Brief brightness pulse on tiles at the join point
        guard tileOrder.count >= 2 else { return }

        // Find join indices where the chunk meets the base
        // After placement the new tile order is set, pulse the seam
        let baseTileCount = activeSplitIndex
        let joinIndices: [Int]
        if placeOnTop {
            joinIndices = [baseTileCount - 1, baseTileCount].filter { $0 >= 0 && $0 < tileOrder.count }
        } else {
            let chunkSize = tileOrder.count - baseTileCount
            joinIndices = [chunkSize - 1, chunkSize].filter { $0 >= 0 && $0 < tileOrder.count }
        }

        for index in joinIndices {
            guard let node = tileNodeMap[tileOrder[index].id] else { continue }
            let brighten = SKAction.fadeAlpha(to: 0.6, duration: 0.1)
            let restore = SKAction.fadeAlpha(to: 1.0, duration: 0.2)
            node.run(SKAction.sequence([brighten, restore]))
        }
    }

    // MARK: - Rejection Animation

    private func playRejectionAnimation() {
        phase = .rejected
        HapticManager.shared.playRejection()

        // Shake the chunk tiles horizontally
        let chunkTiles = Array(tileOrder[activeSplitIndex...])
        let shake = SKAction.sequence([
            SKAction.moveBy(x: 12, y: 0, duration: 0.05),
            SKAction.moveBy(x: -24, y: 0, duration: 0.05),
            SKAction.moveBy(x: 24, y: 0, duration: 0.05),
            SKAction.moveBy(x: -24, y: 0, duration: 0.05),
            SKAction.moveBy(x: 12, y: 0, duration: 0.05),
        ])

        let group = DispatchGroup()

        for tile in chunkTiles {
            guard let node = tileNodeMap[tile.id] else { continue }
            group.enter()
            node.run(shake) { group.leave() }
        }

        group.notify(queue: .main) { [weak self] in
            self?.snapBackAllTiles()
        }
    }

    // MARK: - Snap Back

    private func snapBackAllTiles() {
        let duration: TimeInterval = 0.25
        let group = DispatchGroup()

        for (index, tile) in tileOrder.enumerated() {
            guard let node = tileNodeMap[tile.id] else { continue }
            let target = positionForTileAt(index: index, totalCount: tileOrder.count)

            group.enter()
            let action = SKAction.move(to: target, duration: duration)
            action.timingMode = .easeOut
            node.run(action) { group.leave() }
        }

        group.notify(queue: .main) { [weak self] in
            self?.phase = .idle
            self?.startBreathing()
        }
    }

    private func cancelInteraction() {
        guard phase == .splitting || phase == .dragging else { return }
        clearGhosts()
        snapBackAllTiles()
    }

    // MARK: - Breathing Animation

    private func startBreathing() {
        for (index, tile) in tileOrder.enumerated() {
            guard let node = tileNodeMap[tile.id] else { continue }
            node.removeAction(forKey: breathingKey)

            let stagger = Double(index) * 0.08
            let wait = SKAction.wait(forDuration: stagger)
            let up = SKAction.moveBy(x: 0, y: 1.5, duration: 0.6)
            up.timingMode = .easeInEaseOut
            let down = SKAction.moveBy(x: 0, y: -1.5, duration: 0.6)
            down.timingMode = .easeInEaseOut
            let breathe = SKAction.repeatForever(SKAction.sequence([up, down]))

            node.run(SKAction.sequence([wait, breathe]), withKey: breathingKey)
        }
    }

    private func stopBreathing() {
        for tile in tileOrder {
            guard let node = tileNodeMap[tile.id] else { continue }
            node.removeAction(forKey: breathingKey)
        }
    }

    // MARK: - Helpers

    private func splitIndexFromTouch(_ point: CGPoint) -> Int {
        let totalHeight = CGFloat(tileOrder.count) * (tileHeight + tileSpacing)
        let startY = -totalHeight / 2 + tileHeight / 2

        // Find the gap closest to the touch Y
        var bestIndex = 1
        var bestDist: CGFloat = .greatestFiniteMagnitude

        for i in 1..<tileOrder.count {
            let gapY = startY + CGFloat(i) * (tileHeight + tileSpacing) - (tileHeight + tileSpacing) / 2
            let dist = abs(point.y - gapY)
            if dist < bestDist {
                bestDist = dist
                bestIndex = i
            }
        }

        return bestIndex
    }

    func positionForTileAt(index: Int, totalCount: Int) -> CGPoint {
        let totalHeight = CGFloat(totalCount) * (tileHeight + tileSpacing)
        let startY = -totalHeight / 2 + tileHeight / 2
        return CGPoint(x: 0, y: startY + CGFloat(index) * (tileHeight + tileSpacing))
    }

    private func saveOriginalPositions() {
        originalNodePositions = [:]
        for tile in tileOrder {
            if let node = tileNodeMap[tile.id] {
                originalNodePositions[tile.id] = node.position
            }
        }
    }

    private func positionAllTiles(animated: Bool) {
        for (index, tile) in tileOrder.enumerated() {
            guard let node = tileNodeMap[tile.id] else { continue }
            let target = positionForTileAt(index: index, totalCount: tileOrder.count)
            if animated {
                node.run(SKAction.move(to: target, duration: 0.25).eased(.easeOut))
            } else {
                node.position = target
            }
        }
    }

    private func makeTileNode(for tile: Tile) -> SKShapeNode {
        let node = SKShapeNode(rectOf: CGSize(width: tileWidth, height: tileHeight), cornerRadius: 8)
        node.fillColor = skColor(for: tile.color)
        node.strokeColor = SKColor(white: 0.0, alpha: 0.15)
        node.lineWidth = 1
        node.name = "tile_\(tile.id.uuidString)"
        return node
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

// MARK: - SKAction Convenience

private extension SKAction {
    func eased(_ mode: SKActionTimingMode) -> SKAction {
        self.timingMode = mode
        return self
    }
}
