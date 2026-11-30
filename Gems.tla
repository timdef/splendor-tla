---- MODULE Gems ----
EXTENDS Naturals, FiniteSets, Level1, Nobles

CONSTANT NumPlayers      \* set in Gems.cfg
Players == 1..NumPlayers
StartGemAmount ==        \* gems of each type in bank at setup
                    CASE NumPlayers = 2 -> 4
                    [] NumPlayers = 3 -> 5
                    [] NumPlayers = 4 -> 7
GemTypes == {"diamond", "sapphire", "emerald", "ruby", "onyx"}
TokenColors == GemTypes \cup {"gold"}
Deck == DOMAIN Level1    \* all 40 level-1 card ids
CONSTANT MaxMarket       \* face-up cards on offer
CONSTANT InitialMarket   \* card ids on offer at setup
CONSTANT PointsToWin
CONSTANT InitialNobles   \* noble ids dealt face up at setup

ASSUME NumPlayers \in 2..4
ASSUME MaxMarket \in Nat \ {0}
ASSUME InitialMarket \subseteq Deck /\ Cardinality(InitialMarket) <= MaxMarket
ASSUME PointsToWin \in 1..15
ASSUME InitialNobles \subseteq DOMAIN Nobles /\ Cardinality(InitialNobles) = NumPlayers + 1

VARIABLES bank_gems, player_gems, curr_player, player_cards, market, player_reserves, player_nobles
vars == <<bank_gems, player_gems, curr_player, player_cards, market, player_reserves, player_nobles>>

TotalToken(t) == IF t = "gold" THEN 5 ELSE StartGemAmount

RECURSIVE HeldBy(_, _)
HeldBy(ps, t) ==
  IF ps = {} THEN 0
  ELSE LET p == CHOOSE x \in ps : TRUE
    IN player_gems[p][t] + HeldBy(ps \ {p}, t)

Conservation ==
  \A t \in TokenColors: bank_gems[t] + HeldBy(Players, t) = TotalToken(t)

Locations == {<<"market", 0>>} \cup ({"cards", "reserves"} \X Players)
CardContents(l) ==
    CASE l[1] = "market" -> market
      [] l[1] = "cards" -> player_cards[l[2]]
      [] l[1] = "reserves" -> player_reserves[l[2]]
CardsInOneLocation == \A c \in Deck : Cardinality({l \in Locations: c \in CardContents(l)}) <= 1

TypeOK == 
  /\ bank_gems \in [TokenColors -> 0..7]
  /\ player_gems \in [Players -> [TokenColors -> 0..7]]
  /\ curr_player \in Players
  /\ player_cards \in [Players -> SUBSET Deck]
  /\ market \in SUBSET Deck
  /\ Cardinality(market) <= MaxMarket
  /\ player_reserves \in [Players -> SUBSET Deck]
  /\ player_nobles \in [Players -> SUBSET DOMAIN Nobles]

Init == 
    /\ curr_player = 1
    /\ market = InitialMarket
    /\ bank_gems = [t \in TokenColors |-> TotalToken(t)]
    /\ player_gems = [p \in Players |-> [t \in TokenColors |-> 0]]
    /\ player_cards = [p \in Players |-> {}]
    /\ player_reserves = [p \in Players |-> {}]
    /\ player_nobles = [p \in Players |-> {}]

RECURSIVE SumOver(_, _)
SumOver(f, S) ==
    IF S = {} THEN 0
    ELSE LET x == CHOOSE y \in S : TRUE
        IN f[x] + SumOver(f, S \ {x})

Sum(f) == SumOver(f, DOMAIN f)

RECURSIVE CardPoints(_)
CardPoints(cs) ==
    IF cs = {} THEN 0
    ELSE LET c == CHOOSE x \in cs : TRUE
        IN Level1[c].points + CardPoints(cs \ {c})

PlayerPoints(p) == CardPoints(player_cards[p]) + (Cardinality(player_nobles[p]) * 3)
NoWinnerYet == \A p \in Players : PlayerPoints(p) < PointsToWin

\* amounts: how many of each type move from bank to player,
\* e.g. [emerald |-> 2, ruby |-> 0, onyx |-> 0]
Transfer(amounts) ==
  /\ \A t \in TokenColors: bank_gems[t] >= amounts[t]
  /\ bank_gems'   = [t \in TokenColors |-> bank_gems[t] - amounts[t]]
  /\ player_gems' = [player_gems EXCEPT ![curr_player] =
                       [t \in TokenColors |-> @[t] + amounts[t]]]

Max(S) == CHOOSE x \in S : \A y \in S : y <= x

ColorsWithCost(cost) == {t \in GemTypes : cost[t] > 0}

ExpandGemtypesWithZeros(y) == [g \in GemTypes |-> IF g \in DOMAIN y THEN y[g] ELSE 0]

AtMost(cost) ==
    LET S == ColorsWithCost(cost)
        M == Max({cost[t] : t \in GemTypes})
    IN { ExpandGemtypesWithZeros(y) : y \in {y \in [S -> 0..M] : \A t \in S : y[t] <= cost[t]} }

\* Key is cost, val is ways that cost could be paid
GemParts(cost) ==
    {g \in [GemTypes-> 0..4] :
        \A t \in GemTypes: g[t] <= cost[t]}

GoldNeeded(cost, g) ==
    Sum(cost) - Sum(g)

FullPayment(cost, g) ==
    [t \in TokenColors |->
        IF t = "gold" THEN GoldNeeded(cost, g)
        ELSE g[t]]

Payments(cost) ==
    { FullPayment(cost, g) : g \in AtMost(cost)}

Bonuses == [g \in GemTypes |-> Cardinality({c_ids \in player_cards[curr_player]: Level1[c_ids].bonus = g})]
BonusesInPlayerCards(cards) == [g \in GemTypes |-> Cardinality({c_ids \in cards: Level1[c_ids].bonus = g})]

CostWithBonuses(c) ==
    [g \in GemTypes |-> 
        IF Level1[c].cost[g] - Bonuses[g] < 0
            THEN 0
            ELSE Level1[c].cost[g] - Bonuses[g]]

Pay(amounts) ==
    /\ \A t \in TokenColors: 
        player_gems[curr_player][t] >= amounts[t]
    /\ player_gems' = [player_gems EXCEPT ![curr_player] =
        [t \in TokenColors |-> @[t] - amounts[t]]]
    /\ bank_gems' = [t \in TokenColors |-> bank_gems[t] + amounts[t]]

AvailableNobles == InitialNobles \ (UNION {player_nobles[p] : p \in Players})

QualifyingNobles == {n \in AvailableNobles: \A g \in GemTypes : Nobles[n].requires[g] <= BonusesInPlayerCards(player_cards'[curr_player])[g]}

PlayerReceivesNoble(n) ==
    /\ player_nobles' = [player_nobles EXCEPT ![curr_player] = @ \union {n}]
 
NextTurn == 
    /\ IF QualifyingNobles # {}
        THEN \E n \in QualifyingNobles: PlayerReceivesNoble(n)
        ELSE UNCHANGED player_nobles
    /\ curr_player' = (curr_player % Cardinality(Players)) + 1

TakeThreeDifferentGems(types) ==
  /\ Cardinality(types) = 3
  /\ Sum(player_gems[curr_player]) <= 7
  /\ Transfer([t \in TokenColors |-> IF t \in types THEN 1 ELSE 0])
  /\ UNCHANGED <<player_cards, market, player_reserves>>
  /\ NextTurn

TakeTwoSameGems(g) ==
    /\ bank_gems[g] >= 4
    /\ Sum(player_gems[curr_player]) <= 8
    /\ Transfer([t \in TokenColors |-> IF t = g THEN 2 ELSE 0])
    /\ UNCHANGED <<player_cards, market, player_reserves>>
    /\ NextTurn

PlayerHeldCards == UNION {player_cards[p] \union player_reserves[p]: p \in Players}
FaceDown == Deck \ (market \union PlayerHeldCards)
RemoveFromMarket(c) ==
    IF FaceDown # {}
        THEN \E new \in FaceDown: market' = (market \ {c}) \union {new}
        ELSE market' = market \ {c}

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
    /\ NextTurn

ReserveCard(c) ==
    /\ Cardinality(player_reserves[curr_player]) < 3
    /\ c \in market \union FaceDown
    /\ IF c \in market 
        THEN RemoveFromMarket(c)
        ELSE UNCHANGED market \* Dont need to remove from Facedown bc derived
    /\ player_reserves' = [player_reserves EXCEPT ![curr_player] = @ \union {c}]
    /\ IF /\ bank_gems["gold"] > 0 /\ Sum(player_gems[curr_player]) <= 9 THEN
          /\ Transfer([t \in TokenColors |-> IF t = "gold" THEN 1 ELSE 0])
       ELSE UNCHANGED <<bank_gems, player_gems>>
    /\ UNCHANGED <<player_cards>>
    /\ NextTurn

Next == \/ \E types \in SUBSET GemTypes: TakeThreeDifferentGems(types)
        \/ \E t \in GemTypes: TakeTwoSameGems(t)
        \/ \E c \in Deck: BuyCard(c)
        \/ \E c \in Deck: ReserveCard(c)

Spec == Init /\ [][Next]_vars
====
