# FlipStack — Next Steps

## Done

- ~~Touch interaction (split gesture, drag-to-place, ghost preview, move validation feedback)~~
- ~~Animations (split snap, Y-scale flip, squash-and-settle landing, join pulse, idle breathing)~~
- ~~Haptics (Core Haptics: split tap, flip sequence, land thud, rejection buzz)~~
- ~~GameCoordinator pattern (fixes scene recreation bug, bridges SwiftUI ↔ SpriteKit)~~
- ~~Interaction state machine (idle, splitting, dragging, animating, rejected)~~

## Up Next

### 1. Puzzle Generation & Solver

- **Solver:** Implement BFS/IDA* solver for optimal move count on small configurations (6–12 tiles). Validate solvability.
- **Generator:** Produce random stacks, run solver, tag with optimal move count and difficulty tier.
- **Pre-computed puzzle packs:** Bundle puzzle sets per difficulty tier.

### 2. Game Modes

- **Puzzle Mode:** Tiered difficulty progression, star ratings, level select screen
- **Daily Puzzle:** Seed-based deterministic generation, shared across all players
- **Shuffle Mode:** Start sorted, maximize entropy in fewest moves (unlockable)
- **Zen Shuffle Mode:** Freeform play with live entropy meter, no win/lose state

### 3. Entropy Meter UI

`Entropy.swift` computes the score but nothing displays it:
- Circular gradient meter (blue → amber → red-orange) for Zen mode
- Numeric disorder score overlay on tap

### 4. Persistence

- SwiftData for puzzle progress, star ratings, move history
- Per-puzzle best score and global statistics
- Daily puzzle completion state

### 5. UI Polish

- Level select / puzzle browser screen
- Settings screen (sound toggle, haptics toggle, colorblind mode)
- Colorblind accessibility: pattern or symbol overlays on tiles
- Animated undo (currently snaps instantly)
- Color group completion shimmer
- Puzzle solved celebration

### 6. Sound Effects

- Source or synthesize: woody snap, airy whoosh, weighted thunk, chime per color, completion harmonic
- Wire audio playback to animation events

### 7. Full 3D Flip Animation

- Replace Y-scale flip with per-tile stagger rotation for sense of mass (DESIGN.md §5.2)

### 8. Daily Puzzle Backend

- CloudKit or minimal server for daily puzzle distribution and leaderboard
- Ranked by move count, tiebroken by completion time

### 9. Testing

- Unit tests for `GameStack` (split, flip, place)
- Unit tests for `GameEngine` (move validation, win condition, undo)
- Unit tests for `Entropy` (transition count, disorder score edge cases)
- UI tests for the core gesture flow
