# CLAUDE.md — FlipStack

## What This Is

FlipStack is a single-player iOS puzzle game. Split a stack of colored tiles, flip the chunk, place it back so matching colors join. Sort all colors into contiguous groups in fewest moves. See DESIGN.md for full game design.

## Build

Xcode project, no SPM dependencies. Swift 6 strict concurrency, iOS 17+ deployment target.

```bash
# If xcode-select points to CommandLineTools, prefix with:
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer

# Build for simulator (no signing needed):
xcodebuild -project FlipStack.xcodeproj -scheme FlipStack \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build

# Type-check only (fast, no Xcode needed):
swiftc -sdk $(xcrun --show-sdk-path --sdk iphonesimulator) \
  -target arm64-apple-ios17.0-simulator -typecheck -swift-version 6 \
  FlipStack/**/*.swift
```

No tests yet. Build success = verification.

## Architecture

```
FlipStack/
  App/            → Entry point (FlipStackApp.swift)
  Models/         → Pure data: Tile, GameStack, Puzzle
  Game/           → Engine + SpriteKit scene + coordination
  Views/          → SwiftUI (ContentView, GameView)
  Utilities/      → Entropy calculation
```

### Key Pattern: Coordinator

`GameCoordinator` owns both `GameEngine` and `GameScene`, created once in `init`. This prevents SwiftUI from recreating the SpriteKit scene on every render. GameView uses `@StateObject GameCoordinator` and references `coordinator.scene` directly in `SpriteView`.

### Key Pattern: State Machine

`GameScene` uses an `InteractionPhase` enum (`idle → splitting → dragging → animating → idle`, with `rejected` branch). All touch handlers gate on the current phase to prevent re-entrant input.

### Key Pattern: Persistent Nodes

Tile nodes are stored in `tileNodeMap: [UUID: SKShapeNode]` keyed by `Tile.id`. Nodes are reused across moves, not recreated. `tileOrder: [Tile]` tracks current ordering.

## Conventions

- **Swift 6 strict concurrency**: `GameCoordinator` and `HapticManager` are `@MainActor`. Protocols used by `@MainActor` types must also be `@MainActor`.
- **SKScene.delegate conflict**: The scene delegate property is named `gameSceneDelegate` (not `delegate`) to avoid shadowing `SKScene.delegate`.
- **File organization**: New game logic files go in `Game/`. Models are pure value types in `Models/`.
- **Xcode project**: When adding new Swift files, update `project.pbxproj` manually — add PBXFileReference, PBXBuildFile, add to the appropriate PBXGroup, and add to the Sources PBXSourcesBuildPhase. Use 24-char hex IDs.
- **No SPM/CocoaPods**: All dependencies are system frameworks.

## Game Logic

- `GameEngine.performMove(splitAt:placeOnTop:)` → validates and executes a move, returns Bool
- `GameEngine.isValidMove(chunk:onTop:)` → tile at join point must match color
- `GameEngine.checkWinCondition()` → all same-color tiles contiguous
- `GameStack.split(at:)` → returns (bottom, top) tuple; index is first tile of top portion
- Undo is full-state restoration from a move stack, not reverse animation

## What's Implemented (MVP)

- Core game loop: swipe to split, drag to place, flip animation, ghost preview
- Haptic feedback (Core Haptics): split tap, flip sequence, land thud, rejection buzz
- Idle breathing animation on tiles
- Move counter, undo, star rating HUD
- Single puzzle type: 3 colors × 2 tiles

## What's Not Implemented

See NEXT_STEPS.md. Key gaps: puzzle solver/generator, game modes, persistence, sound effects, tests, animated undo, color group completion shimmer.
