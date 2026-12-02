# splendor-tla

A TLA+ specification of [the board game Splendor](https://boardgamegeek.com/boardgame/148228/splendor), written in order to learn TLA+.

Questions it's may be able to answer: 
- what's the fastest possible win
- how long can a game go
- a true draw possible? (_update: it seems so!_)

## What's modelled

- Gem tokens and the bank (take 3 different / 2 of the same, 10-gem hand limit as a ban)
- All three levels of development cards (90), with a market of 4 face-up cards per level
- Buying with bonuses and gold; reserving from the market or a face-down pile; refilling the market from the same level's pile
- Nobles (visit at the end of a turn; the player chooses if several qualify)
- The real ending: when someone reaches the target, the round finishes; most points wins, ties go to fewer development cards, otherwise it's a true draw

Invariants used as questions: 
- `NoOneAtPointsToWin` (first counterexample = shortest path to the target)
- `NoTrueDraw` (a counterexample is a game ending in a true draw).

**Findings so far:** a true draw is possible in the model. Simulation found a 2-player game
ending 15–15 with 20 cards each.

## Future potential modeling items

- **Random setup.** The starting market and nobles are fixed constants; the real game deals them at random.
- **No legal move.** Rare and barely covered by the rules; currently would show up as deadlock but I haven't ran it that way yet.

Known issue: runs with level-2 and level-3 cards in the market are much slower per state, probably
because of payment enumeration for expensive cards (not yet measured).

## Questions to explore

Each one is a single line, and a counterexample answers the question:

- **Win without nobles:** can someone win with no nobles at all?
- **Comeback in the last round:** can player 2 win after player 1 reached 15 first?
- **Highest final score:** what's the highest score possible at the end? Use `PlayerPoints(p) < 20`, then raise the number.
- **Fewest cards to win:** can someone win with ≤ 5 cards? This is closer to the true speed limit than move count.
- **Level-1-only win:** can someone win using only level-1 cards?
- **Unclaimed nobles:** does every noble ever get claimed, or can a game end with all three unclaimed?

### Stuck states

- **Earliest stuck state:** BFS with `NotStuck` gives the shortest path to one.
- **Stuck at the start:** can a player be stuck on their first turn, given the market and the opening bank?

## Files

- `Gems.tla` — the spec
- `Gems.cfg` — default config; `GemsDev.cfg` — small, fast config for iterating
- `GemsDraw.cfg` — searches for a true draw (use with `-simulate`)
- `GemsStuck.cfg` — searches for a player with no legal move (use with `-simulate`)
- `FINDINGS.md` — what the model has shown so far
- `Level1.tla`, `Level2.tla`, `Level3.tla` — card data; `Nobles.tla` — noble tile data

## Running

Needs Java (pinned via [mise](https://mise.jdx.dev) in `mise.toml`). `tla2tools.jar` is downloaded on first run.

```sh
./run.sh                        # exhaustive check with Gems.cfg
CFG=GemsDev.cfg ./run.sh        # quick iteration
./run.sh -simulate -depth 300   # random simulation (finds examples, proves nothing)
```

Exhaustive checks only finish on small configs; the full game is explored with `-simulate`.
