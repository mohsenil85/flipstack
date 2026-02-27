# FlipStack — Next Steps

## 1. Touch Interaction

The scaffold renders a static stack. The core gameplay loop needs gesture handling:

- **Split gesture:** Detect horizontal swipe across the stack at a tile boundary, determine split index from touch position
- **Flip & place gesture:** After splitting, drag the separated chunk up (place on top) or down (place on bottom)
- **Move validation feedback:** Reject illegal placements with a shake animation and haptic; snap back to pre-split state
- **Ghost preview:** Show a translucent preview of the result before the player commits (DESIGN.md §5.5)

## 2. Animations

The game feel depends entirely on animation quality:

- **Split:** Snap apart with a brief hover/float between the two halves
- **Flip:** Rotate the chunk along its horizontal axis with per-tile stagger for a sense of mass
- **Landing:** Squash-and-settle on contact, color-match pulse at the join point
- **Group completion:** Shimmer/saturation pulse when a color group becomes contiguous
- **Puzzle solved:** Celebration sequence
- **Idle breathing:** Subtle oscillation on tiles while the player thinks

## 3. Haptics & Sound

- Implement Core Haptics patterns for split (sharp tap), flip (rolling texture), and land (firm thud) — intensity scaling with chunk size
- Source or synthesize sound effects: woody snap, airy whoosh, weighted thunk, chime per color, completion harmonic
- Wire audio playback to move events in `GameEngine`

## 4. Puzzle Generation & Solver

- **Solver:** Implement a BFS/IDA* solver that finds the optimal move count for a given stack configuration. Start with small configurations (6–12 tiles) and validate solvability
- **Generator:** Produce random stacks, run the solver, tag each with optimal move count and difficulty tier
- **Pre-computed puzzle packs:** Generate and bundle puzzle sets per difficulty tier so gameplay doesn't depend on runtime solving

## 5. Game Modes

Currently only a single random puzzle is created. Implement the modes from DESIGN.md §3:

- **Puzzle Mode:** Tiered difficulty progression, star ratings, level select screen
- **Daily Puzzle:** Seed-based deterministic generation, shared across all players
- **Shuffle Mode:** Start sorted, maximize entropy in fewest moves (unlockable)
- **Zen Shuffle Mode:** Freeform play with live entropy meter, no win/lose state

## 6. Entropy Meter UI

`Entropy.swift` computes the score but nothing displays it yet:

- Circular gradient meter (blue → amber → red-orange) for Zen mode
- Numeric disorder score overlay on tap
- Prominent numeric display for Shuffle Mode scoring

## 7. Persistence

- Store puzzle progress, star ratings, and move history with SwiftData
- Track per-puzzle best score and global statistics (total puzzles solved, average stars, etc.)
- Daily puzzle completion state

## 8. UI Polish

- Level select / puzzle browser screen
- Settings screen (sound toggle, haptics toggle, colorblind mode)
- Colorblind accessibility: pattern or symbol overlays on tiles (DESIGN.md §9)
- Move counter and star display during gameplay
- Undo button wired to `GameEngine.undo()`

## 9. Daily Puzzle Backend

- Lightweight backend (CloudKit or a minimal server) for daily puzzle distribution and leaderboard
- Leaderboard ranked by move count, tiebroken by completion time

## 10. Testing

- Unit tests for `GameStack` (split, flip, place)
- Unit tests for `GameEngine` (move validation, win condition, undo)
- Unit tests for `Entropy` (transition count, disorder score edge cases)
- UI tests for the core gesture flow
