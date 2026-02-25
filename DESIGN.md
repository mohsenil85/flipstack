# FlipStack — Game Design Document

**Version 1.0 | February 2026**
**Working Title — Subject to Change**
**Platform: iOS (Native Swift)**

---

## 1. Overview

FlipStack is a single-player puzzle game for iOS built around a simple but deep core mechanic: split a stack of colored tiles, flip the separated portion, and place it back so that matching colors join. The goal is to sort all tiles into contiguous color groups in as few moves as possible.

The game draws mechanical inspiration from pancake sorting problems, but the color-matching constraint on legal moves creates a unique strategic layer that is easy to learn and difficult to master.

---

## 2. Core Mechanic

### 2.1 The Stack

The player is presented with a single vertical stack of colored tiles. Each puzzle is defined by a configuration of colors (e.g., 4 colors, 3 tiles each = 12 tiles). Tiles are randomized at the start of each puzzle.

### 2.2 The Move

On each turn, the player performs a split-and-flip:

- **Split:** The player chooses a point in the stack to divide it into two portions.
- **Flip:** The separated portion is reversed (the top tile becomes the bottom tile and vice versa).
- **Place:** The flipped portion is placed on either the top or the bottom of the remaining stack.
- **Constraint:** A move is only legal if the tile at the join point of the flipped portion matches the color of the tile it is being placed against.

### 2.3 Win Condition

The puzzle is solved when all tiles of each color are in contiguous groups within the stack. The specific ordering of color groups does not matter — only that like colors are adjacent.

### 2.4 Scoring

The primary metric is move count. Each puzzle has an optimal solution (computed by a solver at generation time), and the player's performance is rated against it via a star system:

- **★★★** — Optimal move count
- **★★** — Optimal + 1–2 moves
- **★** — Completed (any move count)

---

## 3. Game Modes

### 3.1 Puzzle Mode

The primary mode. The player is given a randomized stack and must sort it in as few moves as possible. Puzzles are grouped into difficulty tiers based on the number of colors and tiles per color.

| Tier | Colors | Tiles/Color | Total Tiles |
|------|--------|-------------|-------------|
| Beginner | 3 | 2 | 6 |
| Easy | 4 | 2–3 | 8–12 |
| Medium | 4–5 | 3–4 | 12–20 |
| Hard | 5–6 | 4–5 | 20–30 |
| Expert | 6–7 | 5–7 | 30–49 |

### 3.2 Daily Puzzle

A single puzzle per day, identical for all players, with a global leaderboard ranked by move count. Ties are broken by completion time. This mode drives retention and provides a natural social sharing mechanic.

### 3.3 Shuffle Mode (Expert Unlock)

The inverse of Puzzle Mode. The player begins with a fully sorted stack and must shuffle it to achieve maximum entropy in the fewest moves. This mode rewards deep understanding of the flip mechanic and is unlocked after completing a threshold of puzzles in the standard mode.

### 3.4 Zen Shuffle Mode

A freeform, no-objective mode. The player is given a stack and can perform unlimited flips with no win or lose state. A live entropy meter provides ambient feedback on the current disorder of the stack. This mode is designed for meditative, tactile play — a fidget toy built around the core mechanic.

---

## 4. Entropy System

### 4.1 Metric Definition

Stack entropy is measured by color transitions — the number of adjacent tile pairs that are different colors. A fully sorted stack of C colors has exactly C−1 transitions (the minimum). A maximally disordered stack approaches N−1 transitions, where N is the total tile count.

### 4.2 Disorder Score

The raw transition count is normalized to a 0–1 scale for display:

```
disorder = (transitions − (C − 1)) / (max_transitions − (C − 1))
```

Where C is the number of colors and max_transitions is the theoretical maximum for the given configuration.

### 4.3 Display

In Zen Shuffle Mode, the entropy is displayed as a circular gradient meter that shifts from cool blue tones (ordered) through warm amber to vivid red-orange (chaotic). The numeric score is available on tap but is not the primary feedback mechanism — the color shift is designed to be felt rather than read.

In Shuffle Mode, the entropy meter serves as the scoring mechanism, and the numeric disorder score is prominently displayed alongside the visual meter.

---

## 5. Interaction Design

The split-and-flip is the central interaction of the game and must feel physical, satisfying, and responsive. Every animation and haptic is designed to reinforce the sensation of manipulating real, weighted objects.

### 5.1 Split

- **Gesture:** Horizontal swipe across the stack at the desired split point.
- **Animation:** A clean snap separates the two portions with a brief hover, the halves floating slightly apart to confirm the split point.
- **Haptic:** Sharp, short transient tap via Core Haptics.
- **Sound:** Soft woody click/snap.

### 5.2 Flip

- **Gesture:** Drag the separated portion upward or downward to choose placement (top or bottom).
- **Animation:** The chunk rotates along its horizontal axis with a slight arc, as if tumbling. Individual tiles within the chunk stagger very slightly during the rotation to convey mass and physicality rather than rigid-body movement.
- **Haptic:** Textured rolling pattern during the flip, with intensity and duration scaling to the number of tiles being flipped.
- **Sound:** Airy whoosh with a sense of rotation, pitch proportional to chunk size.

### 5.3 Landing

- **Animation:** Squash-and-settle on contact. A color-match pulse radiates outward from the join point.
- **Haptic:** Firm thud, heavier for larger chunks.
- **Sound:** Satisfying thunk, pitched lower for larger stacks.

### 5.4 Color Group Completion

When all tiles of a color become contiguous, the group briefly shimmers and pulses with increased saturation. If this completes the puzzle, the celebration animation triggers.

### 5.5 Ghost Preview

Before committing a flip, a translucent preview of the resulting stack state is shown, allowing the player to evaluate the move. This is essential for reducing frustration in a fewest-moves game and encouraging strategic rather than trial-and-error play.

### 5.6 Undo

A full undo stack is available. Each undo replays the flip animation in reverse. Undone moves do not count toward the final score.

### 5.7 Idle State

While the player is thinking, tiles breathe with a subtle, slow oscillation in scale and position, keeping the stack feeling alive without being distracting.

---

## 6. Visual Design

### 6.1 Tile Aesthetics

Tiles should have a tactile, material quality — matte ceramic or smooth stone rather than flat digital colors. Subtle surface texture, soft shadows between tiles in the stack, and rounded edges reinforce physicality. Each color should be distinct and accessible, with consideration for colorblind players (patterns or symbols as an accessibility option).

### 6.2 Background

Clean, minimal background that does not compete with the stack. Consider a soft gradient or subtle texture (linen, paper grain) that shifts slowly with the entropy meter in Zen mode.

### 6.3 Typography

Minimal UI chrome. Move counter, star rating, and entropy meter should be the only persistent on-screen elements during gameplay. Use a clean sans-serif typeface for counters and labels.

---

## 7. Audio Design

Sound is critical to the juice factor. The audio palette should feel organic and tactile:

- **Split:** Woody snap/click, like a mahjong tile or domino.
- **Flip:** Airy whoosh with a sense of rotation.
- **Land:** Weighted thunk. Pitch and duration scale with chunk size.
- **Group complete:** Gentle chime or crystalline tone, unique per color.
- **Puzzle complete:** Ascending harmonic resolution — satisfying without being over the top.

An optional ambient soundtrack in Zen mode: minimal, generative, responsive to entropy level.

---

## 8. Technical Architecture

### 8.1 Platform & Language

Native iOS application built in Swift. No cross-platform frameworks.

### 8.2 Rendering

SpriteKit for all gameplay rendering and animation. SpriteKit provides the right level of abstraction for a 2D tile game: sprite management, physics-lite animation, and high-performance rendering without the overhead of a full 3D engine.

### 8.3 Haptics

Core Haptics for custom haptic patterns. Each interaction phase (split, flip, land) has a bespoke haptic design that scales dynamically with the number of tiles involved.

### 8.4 Puzzle Generation & Solver

A solver computes the optimal move count for every generated puzzle. This powers the star rating system and validates that all generated configurations are solvable. The solver may be implemented in Rust (compiled as a static library linked via C headers) for performance, or in pure Swift depending on complexity requirements.

### 8.5 Persistence

Local puzzle progress, star ratings, and statistics stored via SwiftData or Core Data. Daily puzzle leaderboard requires a lightweight backend (CloudKit or a minimal server).

---

## 9. Open Questions

- **Stack Orientation:** Vertical stack (natural mental model) vs. horizontal (more screen real estate in portrait mode, more natural swipe gesture). Needs prototyping.
- **Solvability Proof:** Empirically verify that all configurations are solvable given the top-or-bottom placement rule. Build the solver first and test exhaustively on small configurations.
- **Monetization:** TBD. Options include premium (one-time purchase), free with optional hint IAP, or free with ad-supported unlock gating.
- **App Name:** "FlipStack" is a working title. Needs trademark search and App Store availability check.
- **Colorblind Accessibility:** Define pattern/symbol overlays for each tile color as an accessibility setting.
- **Maximum Entropy Computation:** For arbitrary configurations (unequal tile counts per color), the theoretical max transitions needs a formal derivation to ensure the disorder score is accurate.