# splendor-tla

A TLA+ specification of the board game Splendor, written while learning TLA+.

Questions it's meant to answer: what's the fastest possible win, how long can a
game go, and is a true draw possible?

## What's modelled

- Gem tokens and the bank (take 3 different / 2 of the same, 10-gem hand limit as a ban)
- Level-1 development cards: buying with bonuses and gold, reserving (market or face-down pile), market refill
- Nobles (visit at end of turn, player chooses if several qualify)
- A points win condition (`NoWinnerYet` invariant; its first counterexample is a shortest win)

Not yet: levels 2 and 3, the end-of-round finish and tiebreak, discarding to 10,
taking fewer than 3 gems, random setup.

## Files

- `Gems.tla` — the spec
- `Gems.cfg` — default config; `GemsDev.cfg` — small, fast config for iterating
- `Level1.tla` — level-1 card data; `Nobles.tla` — noble tile data

## Running

Needs Java (pinned via [mise](https://mise.jdx.dev) in `mise.toml`). `tla2tools.jar` is downloaded on first run.

```sh
./run.sh                        # exhaustive check with Gems.cfg
CFG=GemsDev.cfg ./run.sh        # quick iteration
./run.sh -simulate -depth 300   # random simulation (finds examples, proves nothing)
```

Exhaustive checks only finish on small configs; the full game is explored with `-simulate`.
