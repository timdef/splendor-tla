# splendor-tla

A TLA+ specification of the board game Splendor, written while learning TLA+.

Questions it's meant to answer: what's the fastest possible win, how long can a
game go, and is a true draw possible?

## What's modelled

- Gem tokens and the bank (take 3 different / 2 of the same, 10-gem hand limit as a ban)
- All three levels of development cards (90), with a market of 4 face-up cards per level
- Buying with bonuses and gold; reserving from the market or a face-down pile; refilling the market from the same level's pile
- Nobles (visit at the end of a turn; the player chooses if several qualify)
- The real ending: when someone reaches the target, the round finishes; most points wins, ties go to fewer development cards, otherwise it's a true draw

Invariants used as questions: `NoWinningPoints` (first counterexample = shortest path to the target)
and `NoTrueDraw` (a counterexample is a game ending in a true draw).

**Findings so far:** a true draw is possible in the model. Simulation found a 2-player game
ending 15–15 with 20 cards each.

## What's left to model

- **Discard down to 10.** Players may take gems past 10 and then return any they choose; the model currently bans moves that would go over 10.
- **Taking fewer than 3 gems** when fewer than 3 colours are left in the bank.
- **Random setup.** The starting market and nobles are fixed constants; the real game deals them at random.
- **No legal move.** Rare and barely covered by the rules; currently shows up as deadlock (deadlock checking is off).

Known issue: runs with level-2 and level-3 cards in the market are much slower per state, probably
because of payment enumeration for expensive cards (not yet measured).

## Files

- `Gems.tla` — the spec
- `Gems.cfg` — default config; `GemsDev.cfg` — small, fast config for iterating
- `GemsDraw.cfg` — searches for a true draw (use with `-simulate`)
- `Level1.tla`, `Level2.tla`, `Level3.tla` — card data; `Nobles.tla` — noble tile data

## Running

Needs Java (pinned via [mise](https://mise.jdx.dev) in `mise.toml`). `tla2tools.jar` is downloaded on first run.

```sh
./run.sh                        # exhaustive check with Gems.cfg
CFG=GemsDev.cfg ./run.sh        # quick iteration
./run.sh -simulate -depth 300   # random simulation (finds examples, proves nothing)
```

Exhaustive checks only finish on small configs; the full game is explored with `-simulate`.
