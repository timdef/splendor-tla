# Findings

What the model has shown so far. Simulation results are existence proofs only: they show that something *can* happen, not how often it happens in real play (simulation picks moves at random).

## True draws happen

A game can end with the top scorers tied on points **and** on number of cards, so the tiebreak can't separate them.

| Found | Config | How | Result |
|---|---|---|---|
| 2026-11-30 | `GemsDraw.cfg` | `-simulate -depth 300 -seed 1` | 15–15, 20 cards each |
| 2026-12-02 | `GemsDraw.cfg` | `-simulate -depth 300 -seed 42`, 16 min | tie on points, 18 cards each, game over at move 86 |

The 2026-12-02 game: 1,861 random games were tried first (mean length 52 moves). The drawn game had 36 buys, 31 three-colour takes, 17 reserves and 2 two-same takes. Player 1 had noble 6; player 2 had no noble.

## Players can get stuck (no legal move)

Found 2026-12-02 by simulating with the `NotStuck` invariant (`~GameOver => ENABLED Next`), via `CFG=GemsStuck.cfg ./run.sh -simulate -depth 300`. Three seeds each found a stuck state within 1–2 minutes.

Typical stuck state, around move 20:

- Both players hold exactly 2 of each colour (10 tokens each), so the bank has no coloured gems. Only the 5 gold remain.
- Both have 3 reserves, so neither can reserve (the only way to get gold).
- Every card in the market and in reserves needs 3–4 of a single colour, so no one can buy.

Nobody can buy, so nobody pays gems back, so the bank never refills. The rules don't cover this; the usual table rule is to pass. **Open:** model a `Pass` action enabled only when nothing else is.

## Performance

- Bounding discard choices by the excess (`[TokenColors -> 0..excess]` instead of `0..3`) took `GemsDev.cfg` from ~12K to ~750K states/min. Building and filtering 4⁶ candidate vectors on every take was the cost, even when nothing had to be returned.
- Still open: payment enumeration for expensive cards (`GemPaymentsUpTo` uses one shared range for all colours).

## Bugs the model caught

- **Taking 4–5 colours** (2026-12-02): the "bank is short" branch of `TakeDifferentGems` let a player take every available colour, even when 4–5 were available. Spotted in the stuck-state trace; fixed by requiring `Cardinality(AvailableGemTypes) < 3`.
