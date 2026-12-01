---- MODULE Level2 ----
\* Splendor level-2 development cards (30). Gem colours: diamond=white,
\* sapphire=blue, emerald=green, ruby=red, onyx=black.
\* Source: github.com/monk-time/splendor-fastest-win cards.csv (rows 41-70), MIT licence.

Level2 == <<
  [cost |-> [diamond |-> 0, sapphire |-> 0, emerald |-> 3, ruby |-> 2, onyx |-> 2], level |-> 2, points |-> 1, bonus |-> "diamond"],
  [cost |-> [diamond |-> 0, sapphire |-> 2, emerald |-> 2, ruby |-> 3, onyx |-> 0], level |-> 2, points |-> 1, bonus |-> "sapphire"],
  [cost |-> [diamond |-> 2, sapphire |-> 3, emerald |-> 0, ruby |-> 0, onyx |-> 2], level |-> 2, points |-> 1, bonus |-> "emerald"],
  [cost |-> [diamond |-> 2, sapphire |-> 0, emerald |-> 0, ruby |-> 2, onyx |-> 3], level |-> 2, points |-> 1, bonus |-> "ruby"],
  [cost |-> [diamond |-> 3, sapphire |-> 2, emerald |-> 2, ruby |-> 0, onyx |-> 0], level |-> 2, points |-> 1, bonus |-> "onyx"],
  [cost |-> [diamond |-> 2, sapphire |-> 3, emerald |-> 0, ruby |-> 3, onyx |-> 0], level |-> 2, points |-> 1, bonus |-> "diamond"],
  [cost |-> [diamond |-> 0, sapphire |-> 2, emerald |-> 3, ruby |-> 0, onyx |-> 3], level |-> 2, points |-> 1, bonus |-> "sapphire"],
  [cost |-> [diamond |-> 3, sapphire |-> 0, emerald |-> 2, ruby |-> 3, onyx |-> 0], level |-> 2, points |-> 1, bonus |-> "emerald"],
  [cost |-> [diamond |-> 0, sapphire |-> 3, emerald |-> 0, ruby |-> 2, onyx |-> 3], level |-> 2, points |-> 1, bonus |-> "ruby"],
  [cost |-> [diamond |-> 3, sapphire |-> 0, emerald |-> 3, ruby |-> 0, onyx |-> 2], level |-> 2, points |-> 1, bonus |-> "onyx"],
  [cost |-> [diamond |-> 0, sapphire |-> 0, emerald |-> 0, ruby |-> 5, onyx |-> 0], level |-> 2, points |-> 2, bonus |-> "diamond"],
  [cost |-> [diamond |-> 0, sapphire |-> 5, emerald |-> 0, ruby |-> 0, onyx |-> 0], level |-> 2, points |-> 2, bonus |-> "sapphire"],
  [cost |-> [diamond |-> 0, sapphire |-> 0, emerald |-> 5, ruby |-> 0, onyx |-> 0], level |-> 2, points |-> 2, bonus |-> "emerald"],
  [cost |-> [diamond |-> 0, sapphire |-> 0, emerald |-> 0, ruby |-> 0, onyx |-> 5], level |-> 2, points |-> 2, bonus |-> "ruby"],
  [cost |-> [diamond |-> 5, sapphire |-> 0, emerald |-> 0, ruby |-> 0, onyx |-> 0], level |-> 2, points |-> 2, bonus |-> "onyx"],
  [cost |-> [diamond |-> 0, sapphire |-> 0, emerald |-> 1, ruby |-> 4, onyx |-> 2], level |-> 2, points |-> 2, bonus |-> "diamond"],
  [cost |-> [diamond |-> 2, sapphire |-> 0, emerald |-> 0, ruby |-> 1, onyx |-> 4], level |-> 2, points |-> 2, bonus |-> "sapphire"],
  [cost |-> [diamond |-> 4, sapphire |-> 2, emerald |-> 0, ruby |-> 0, onyx |-> 1], level |-> 2, points |-> 2, bonus |-> "emerald"],
  [cost |-> [diamond |-> 1, sapphire |-> 4, emerald |-> 2, ruby |-> 0, onyx |-> 0], level |-> 2, points |-> 2, bonus |-> "ruby"],
  [cost |-> [diamond |-> 0, sapphire |-> 1, emerald |-> 4, ruby |-> 2, onyx |-> 0], level |-> 2, points |-> 2, bonus |-> "onyx"],
  [cost |-> [diamond |-> 0, sapphire |-> 0, emerald |-> 0, ruby |-> 5, onyx |-> 3], level |-> 2, points |-> 2, bonus |-> "diamond"],
  [cost |-> [diamond |-> 5, sapphire |-> 3, emerald |-> 0, ruby |-> 0, onyx |-> 0], level |-> 2, points |-> 2, bonus |-> "sapphire"],
  [cost |-> [diamond |-> 0, sapphire |-> 5, emerald |-> 3, ruby |-> 0, onyx |-> 0], level |-> 2, points |-> 2, bonus |-> "emerald"],
  [cost |-> [diamond |-> 3, sapphire |-> 0, emerald |-> 0, ruby |-> 0, onyx |-> 5], level |-> 2, points |-> 2, bonus |-> "ruby"],
  [cost |-> [diamond |-> 0, sapphire |-> 0, emerald |-> 5, ruby |-> 3, onyx |-> 0], level |-> 2, points |-> 2, bonus |-> "onyx"],
  [cost |-> [diamond |-> 6, sapphire |-> 0, emerald |-> 0, ruby |-> 0, onyx |-> 0], level |-> 2, points |-> 3, bonus |-> "diamond"],
  [cost |-> [diamond |-> 0, sapphire |-> 6, emerald |-> 0, ruby |-> 0, onyx |-> 0], level |-> 2, points |-> 3, bonus |-> "sapphire"],
  [cost |-> [diamond |-> 0, sapphire |-> 0, emerald |-> 6, ruby |-> 0, onyx |-> 0], level |-> 2, points |-> 3, bonus |-> "emerald"],
  [cost |-> [diamond |-> 0, sapphire |-> 0, emerald |-> 0, ruby |-> 6, onyx |-> 0], level |-> 2, points |-> 3, bonus |-> "ruby"],
  [cost |-> [diamond |-> 0, sapphire |-> 0, emerald |-> 0, ruby |-> 0, onyx |-> 6], level |-> 2, points |-> 3, bonus |-> "onyx"]
>>
====
