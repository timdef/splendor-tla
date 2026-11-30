---- MODULE Nobles ----
\* Splendor noble tiles (10). Each is worth 3 points; requires is in bonuses
\* (owned cards), not gems. Gem colours: diamond=white, sapphire=blue,
\* emerald=green, ruby=red, onyx=black.

Nobles == <<
  [requires |-> [diamond |-> 4, sapphire |-> 4, emerald |-> 0, ruby |-> 0, onyx |-> 0]],
  [requires |-> [diamond |-> 0, sapphire |-> 4, emerald |-> 4, ruby |-> 0, onyx |-> 0]],
  [requires |-> [diamond |-> 0, sapphire |-> 0, emerald |-> 4, ruby |-> 4, onyx |-> 0]],
  [requires |-> [diamond |-> 0, sapphire |-> 0, emerald |-> 0, ruby |-> 4, onyx |-> 4]],
  [requires |-> [diamond |-> 4, sapphire |-> 0, emerald |-> 0, ruby |-> 0, onyx |-> 4]],
  [requires |-> [diamond |-> 3, sapphire |-> 3, emerald |-> 3, ruby |-> 0, onyx |-> 0]],
  [requires |-> [diamond |-> 0, sapphire |-> 3, emerald |-> 3, ruby |-> 3, onyx |-> 0]],
  [requires |-> [diamond |-> 0, sapphire |-> 0, emerald |-> 3, ruby |-> 3, onyx |-> 3]],
  [requires |-> [diamond |-> 3, sapphire |-> 0, emerald |-> 0, ruby |-> 3, onyx |-> 3]],
  [requires |-> [diamond |-> 3, sapphire |-> 3, emerald |-> 0, ruby |-> 0, onyx |-> 3]]
>>
====
