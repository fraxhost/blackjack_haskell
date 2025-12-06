# Haskell Blackjack - Final Project

## Overview

This is a robust implementation of Blackjack in Haskell. It features a **"Functional Core, Imperative Shell"** architecture. The game logic is pure and mathematically verifiable, while the IO shell handles user interaction.

It includes a custom-built **Linear Congruential Generator (LCG)** for randomness, ensuring the project has **zero external library dependencies** beyond the standard Prelude and System modules.

## Build Instructions

### 1\. Automated Build (Recommended)

Run the provided shell script. This cleans artifacts, compiles source code, compiles the test suite, and executes all verification checks.

```bash
sh scripts/build_and_run.sh
```

### 2\. Manual Build

**To compile the game executable:**

```bash
ghc -isrc src/Main.hs -o blackjack_game
```

**To compile the unit test suite:**

```bash
ghc -isrc tests/TestRunner.hs -o unit_tests
```

## Run Process

### 1\. Random Mode

Run the executable without arguments to play with a random shuffle (seeded by CPU time).

```bash
./blackjack_game
```

### 2\. Deterministic Mode

Run the executable with an integer argument to use a fixed seed. This allows for replayable scenarios.

```bash
./blackjack_game 12345
```

## Testing Strategy

The project employs a two-layer testing strategy to ensure robustness.

### PART A: ROBUST UNIT TESTS (50 Cases)

The file `tests/TestRunner.hs` executes 50 assertions against `BlackjackLogic.hs`.

1. **Card Rank Verification (Tests 1-13)**

      * Verifies that every Rank type (Two..Ace) maps to the correct integer value.
      * Ensures Face cards (J, Q, K) are valued at 10.
      * Ensures Ace defaults to 11.

2. **String Representation (Tests 14-17)**

      * Verifies the `Show` instance produces the required format (e.g., "10H", "AS").

3. **Hand Calculation & Ace Logic (Tests 18-29)**

      * Verifies simple addition for non-Ace hands.
      * Verifies "Soft Hand" logic (e.g., Ace + 5 = 16).
      * Verifies "Hard Hand" logic (e.g., Ace + King + 5 = 16).
      * Verifies recursive reduction for multiple Aces:
          * 2 Aces → 12
          * 3 Aces → 13
          * 4 Aces → 14
      * Verifies Bust calculations (3 Kings = 30).
      * Verifies Edge cases (Empty hand = 0).

4. **Dealer AI Decision Boundaries (Tests 30-34)**

      * Verifies Dealer Hits on 15 and 16.
      * Verifies Dealer Stands on 17 and 18.
      * Verifies Dealer Stands on "Soft 17" (Design choice).

5. **Game Outcome Matrix (Tests 35-44)**

      * Player Bust → Loss (`PlayerBusted`).
      * Dealer Bust → Win (`DealerBusted`).
      * Equal Scores (20 vs 20, 21 vs 21) → Tie (`Push`).
      * Player Higher Score → Win (`PlayerWin`).
      * Dealer Higher Score → Loss (`DealerWin`).
      * Verifies "Bust vs Bust" edge case (If Player busts, they lose immediately).

6. **Invariants & Deck Integrity (Tests 45-50)**

      * Verifies the Deck always initializes with 52 cards.
      * Verifies the Shuffle function preserves deck size (no lost cards).
      * Verifies Determinism: Same seed produces identical deck order.
      * Verifies Entropy: Different seeds produce different deck orders.

### PART B: INTEGRATION SCENARIOS (5 Cases)

The build script runs the full game executable against pre-defined input files located in `tests/inputs/`.

1. **Immediate Stand:** Ensures the game loop completes successfully if the player does nothing.
2. **Hit then Stand:** Verifies state transition from hitting to standing.
3. **Forced Bust:** Uses a specific seed (999) and forced Hits to prove Bust logic works.
4. **Case Sensitivity:** Proves the game accepts 'H', 'h', 'S', and 's'.
5. **Input Resilience:** Feeds garbage text ("garbage", "123") into the game loop to prove it does not crash and reprompts the user correctly.

## Files Contained

* **src/BlackjackLogic.hs:** The pure functional core logic.
* **src/Main.hs:** The IO entry point and game loop.
* **tests/TestRunner.hs:** The robust test suite (50 cases).
* **tests/inputs/\*.txt:** Input files for integration scenarios.
* **scripts/build\_and\_run.sh:** Shell script for building and testing.
* **test\_output.txt:** Log file containing the results of the build and test execution.
* **README.txt:** This documentation file.
