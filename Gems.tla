---- MODULE Gems ----
EXTENDS Naturals, FiniteSets, Sequences, Level1, Level2, Level3, Nobles

\* ---- Setup ----
CONSTANT NumPlayers
Players == 1..NumPlayers
StartGemAmount ==        \* gems of each type in bank at setup
                    CASE NumPlayers = 2 -> 4
                    [] NumPlayers = 3 -> 5
                    [] NumPlayers = 4 -> 7
GemTypes == {"diamond", "sapphire", "emerald", "ruby", "onyx"}
TokenColors == GemTypes \cup {"gold"}
Cards == Level1 \o Level2 \o Level3
Deck == DOMAIN Cards
CONSTANT MarketPerLevel  \* face-up cards on offer per level
CONSTANT InitialMarket   \* card ids on offer at setup
CONSTANT PointsToWin
CONSTANT InitialNobles   \* noble ids dealt face up at setup

ASSUME NumPlayers \in 2..4
ASSUME MarketPerLevel \in Nat \ {0}
ASSUME InitialMarket \subseteq Deck
ASSUME PointsToWin \in 1..15
ASSUME InitialNobles \subseteq DOMAIN Nobles /\ Cardinality(InitialNobles) = NumPlayers + 1

Levels == 1..3
TokenSupply(t) == IF t = "gold" THEN 5 ELSE StartGemAmount

\* ---- State ----
VARIABLES bank_gems, player_gems, curr_player, player_cards, market, player_reserves, player_nobles
vars == <<bank_gems, player_gems, curr_player, player_cards, market, player_reserves, player_nobles>>

TypeOK == 
  /\ bank_gems \in [TokenColors -> 0..7]
  /\ player_gems \in [Players -> [TokenColors -> 0..7]]
  /\ curr_player \in Players
  /\ player_cards \in [Players -> SUBSET Deck]
  /\ market \in SUBSET Deck
  /\ player_reserves \in [Players -> SUBSET Deck]
  /\ player_nobles \in [Players -> SUBSET DOMAIN Nobles]

Init == 
    /\ curr_player = 1
    /\ market = InitialMarket
    /\ bank_gems = [t \in TokenColors |-> TokenSupply(t)]
    /\ player_gems = [p \in Players |-> [t \in TokenColors |-> 0]]
    /\ player_cards = [p \in Players |-> {}]
    /\ player_reserves = [p \in Players |-> {}]
    /\ player_nobles = [p \in Players |-> {}]

\* ---- Helpers ----
RECURSIVE SumOver(_, _)
SumOver(f, S) ==
    IF S = {} THEN 0
    ELSE LET x == CHOOSE y \in S : TRUE
        IN f[x] + SumOver(f, S \ {x})

Sum(f) == SumOver(f, DOMAIN f)

Max(S) == CHOOSE x \in S : \A y \in S : y <= x
MaxBy(S, F(_)) == {x \in S: \A y \in S: F(x) >= F(y)}
MinBy(S, F(_)) == {x \in S: \A y \in S: F(x) <= F(y)}

RECURSIVE CardPoints(_)
CardPoints(cs) ==
    IF cs = {} THEN 0
    ELSE LET c == CHOOSE x \in cs : TRUE
        IN Cards[c].points + CardPoints(cs \ {c})

\* ---- Derived state ----
PlayerHeldCards == UNION {player_cards[p] \union player_reserves[p]: p \in Players}
FaceDown == Deck \ (market \union PlayerHeldCards)
FaceDownOfLevel(l) == {f \in FaceDown: Cards[f].level = l}
MarketOfLevel(l) == {c \in market : Cards[c].level = l}
AvailableNobles == InitialNobles \ (UNION {player_nobles[p] : p \in Players})
AvailableGemTypes == {g \in GemTypes: bank_gems[g] > 0}
BonusesInPlayerCards(cards) == [g \in GemTypes |-> Cardinality({c \in cards: Cards[c].bonus = g})]
CardCount(p) == Cardinality(player_cards[p])
PlayerPoints(p) == CardPoints(player_cards[p]) + (Cardinality(player_nobles[p]) * 3)
NoOneAtPointsToWin == \A p \in Players : PlayerPoints(p) < PointsToWin
GameOver == ~NoOneAtPointsToWin /\ curr_player = 1

\* ---- Moving tokens and cards ----
TransferWithDiscard(take) ==
  LET after  == [t \in TokenColors |-> player_gems[curr_player][t] + take[t]]
      excess == Max({0, Sum(after) - 10})
      Discards == {d \in [TokenColors -> 0..excess] :
                     /\ \A t \in TokenColors : d[t] <= after[t]
                     /\ Sum(d) = excess}
  IN
  /\ \A t \in TokenColors : bank_gems[t] >= take[t]
  /\ \E d \in Discards :
       /\ player_gems' = [player_gems EXCEPT ![curr_player] =
                            [t \in TokenColors |-> after[t] - d[t]]]
       /\ bank_gems'   = [t \in TokenColors |-> bank_gems[t] - take[t] + d[t]]

ColorsWithCost(cost) == {t \in GemTypes : cost[t] > 0}

PadToAllGems(y) == [g \in GemTypes |-> IF g \in DOMAIN y THEN y[g] ELSE 0]

GemPaymentsUpTo(cost) ==
    LET S == ColorsWithCost(cost)
        M == Max({cost[t] : t \in GemTypes})
    IN { PadToAllGems(y) : y \in {y \in [S -> 0..M] : \A t \in S : y[t] <= cost[t]} }

GoldNeeded(cost, g) ==
    Sum(cost) - Sum(g)

FullPayment(cost, g) ==
    [t \in TokenColors |->
        IF t = "gold" THEN GoldNeeded(cost, g)
        ELSE g[t]]

Payments(cost) ==
    { FullPayment(cost, g) : g \in GemPaymentsUpTo(cost)}

CostWithBonuses(c) ==
    [g \in GemTypes |-> 
        IF Cards[c].cost[g] - BonusesInPlayerCards(player_cards[curr_player])[g] < 0
            THEN 0
            ELSE Cards[c].cost[g] - BonusesInPlayerCards(player_cards[curr_player])[g]]

Pay(amounts) ==
    /\ \A t \in TokenColors: 
        player_gems[curr_player][t] >= amounts[t]
    /\ player_gems' = [player_gems EXCEPT ![curr_player] =
        [t \in TokenColors |-> @[t] - amounts[t]]]
    /\ bank_gems' = [t \in TokenColors |-> bank_gems[t] + amounts[t]]

RemoveFromMarket(c) ==
    LET l == Cards[c].level IN
    IF FaceDownOfLevel(l) # {}
        THEN \E new \in FaceDownOfLevel(l):
            market' = (market \ {c}) \union {new}
        ELSE market' = market \ {c}

QualifyingNobles == {n \in AvailableNobles: \A g \in GemTypes : Nobles[n].requires[g] <= BonusesInPlayerCards(player_cards'[curr_player])[g]}

PlayerReceivesNoble(n) ==
    /\ player_nobles' = [player_nobles EXCEPT ![curr_player] = @ \union {n}]

EndTurn == 
    /\ ~GameOver
    /\ IF QualifyingNobles # {}
        THEN \E n \in QualifyingNobles: PlayerReceivesNoble(n)
        ELSE UNCHANGED player_nobles
    /\ curr_player' = (curr_player % Cardinality(Players)) + 1

\* ---- Actions ----
TakeDifferentGems(types) ==
  /\ \/ Cardinality(types) = 3
     \/ /\ Cardinality(AvailableGemTypes) < 3
        /\ types = AvailableGemTypes
        /\ AvailableGemTypes # {}
  /\ TransferWithDiscard([t \in TokenColors |-> IF t \in types THEN 1 ELSE 0])
  /\ UNCHANGED <<player_cards, market, player_reserves>>
  /\ EndTurn

TakeTwoSameGems(g) ==
    /\ bank_gems[g] >= 4
    /\ TransferWithDiscard([t \in TokenColors |-> IF t = g THEN 2 ELSE 0])
    /\ UNCHANGED <<player_cards, market, player_reserves>>
    /\ EndTurn

BuyCard(c) ==
    /\ c \in market \union player_reserves[curr_player]
    /\ \E pay \in Payments(CostWithBonuses(c)) : Pay(pay)
    /\ IF c \in market 
        THEN /\ RemoveFromMarket(c)
             /\ UNCHANGED player_reserves
        ELSE 
             /\ player_reserves' = [player_reserves EXCEPT ![curr_player] = @ \ {c}]
             /\ UNCHANGED market
    /\ player_cards' = [player_cards EXCEPT ![curr_player] = @ \union {c}]
    /\ EndTurn

ReserveCard(c) ==
    /\ Cardinality(player_reserves[curr_player]) < 3
    /\ c \in market \union FaceDown
    /\ IF c \in market 
        THEN RemoveFromMarket(c)
        ELSE UNCHANGED market \* Dont need to remove from Facedown bc derived
    /\ player_reserves' = [player_reserves EXCEPT ![curr_player] = @ \union {c}]
    /\ IF bank_gems["gold"] > 0 THEN
          /\ TransferWithDiscard([t \in TokenColors |-> IF t = "gold" THEN 1 ELSE 0])
       ELSE UNCHANGED <<bank_gems, player_gems>>
    /\ UNCHANGED <<player_cards>>
    /\ EndTurn

Next == \/ \E types \in SUBSET GemTypes: TakeDifferentGems(types)
        \/ \E t \in GemTypes: TakeTwoSameGems(t)
        \/ \E c \in Deck: BuyCard(c)
        \/ \E c \in Deck: ReserveCard(c)

Spec == Init /\ [][Next]_vars

\* ---- Invariants: correctness ----
RECURSIVE TokensHeldBy(_, _)
TokensHeldBy(ps, t) ==
  IF ps = {} THEN 0
  ELSE LET p == CHOOSE x \in ps : TRUE
    IN player_gems[p][t] + TokensHeldBy(ps \ {p}, t)

Conservation ==
  \A t \in TokenColors: bank_gems[t] + TokensHeldBy(Players, t) = TokenSupply(t)

Locations == {<<"market", 0>>} \cup ({"cards", "reserves"} \X Players)
CardContents(l) ==
    CASE l[1] = "market" -> market
      [] l[1] = "cards" -> player_cards[l[2]]
      [] l[1] = "reserves" -> player_reserves[l[2]]
CardsInOneLocation == \A c \in Deck : Cardinality({l \in Locations: c \in CardContents(l)}) <= 1

MarketFull ==       \* each level shows MarketPerLevel cards unless its pile is empty
  \A l \in Levels :
    \/ Cardinality(MarketOfLevel(l)) = MarketPerLevel
    \/ /\ FaceDownOfLevel(l) = {}
       /\ Cardinality(MarketOfLevel(l)) < MarketPerLevel

NoHandOverLimit == \A p \in Players: Sum(player_gems[p]) <= 10

\* ---- Invariants: questions ----
Tiebreaker(contenders) == MinBy(contenders, CardCount)
Winners ==
    LET TopScorers == MaxBy(Players, PlayerPoints)
    IN Tiebreaker(TopScorers)

NoTrueDraw == GameOver => Cardinality(Winners) <= 1

NotStuck == ~GameOver => ENABLED Next
====
