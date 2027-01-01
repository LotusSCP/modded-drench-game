OLDFART MAPS - Playground
=========================

This folder has a map made with Oldfart Studio. It works in any
sm64coopdx mod or modpack. You do not need Oldfart's Mod Menu.

HOW TO USE IT

1. Copy everything in this folder into your mod's folder (the folder
   in sm64coopdx's mods folder that has a main.lua in it). Keep the
   levels, actors and sound folders as they are - merge them with the
   ones your mod already has.
   Your mod's own main.lua was left alone.
2. Start the game and turn the mod on.
3. In the chat, type /ofmap to see the maps, and /ofmap 1 to go to the
   first one.

CHAT COMMANDS

  /ofmap              the list of maps
  /ofmap 1            go to map 1 (or type its name: /ofmap playground)
  /ofmap 1 all        the host takes everybody there
  /ofmap home         back to the start of the game
  /ofmap lock         the host only: now only the host can travel
  /ofmap unlock       the host only: everybody can travel again
  /ofmap music        the songs you can put on (the game's and the maps')
  /ofmap music 3      the host only: song 3 for everybody, in every level
  /ofmap music off    the host only: each level's own music again
  /ofmap music me 3   song 3 just for you (/ofmap music me off: stop)

Anybody can visit a map until the host types /ofmap lock.

MORE THAN ONE MAP

Export as many maps as you like into the same folder, or into
different mods. Every map brings a copy of oldfart_maps.lua; that is
fine. The newest copy does the work and the others wait quietly.
If two maps have the same short name (playground), the newer one is used.

WHAT THE MAP BRINGS

Everything in it: its level, sky, music, weather and light, every
object (enemies, coins and coin rings, red coins, pipes, springs,
boxes, lifts...), moving platforms, buttons and targets, the ON/OFF
switch and its blocks, sound spots, triangular blocks, balls to
ride, speedrun tracks (walk into the start ring - the clock runs
until the flag), and all its stars: its bonus stars with a star
picker before you travel there, the 100-coin star and the red coins'
star.
Stars are the room's: the host's computer remembers them.

WHAT STAYS BEHIND

Only game modes - those are part of Oldfart's Mod Menu. A Shell
Racer track in the map is a game mode's, so it is not shown.

WITH OLDFART'S MOD MENU

If Oldfart's Mod Menu is on too, it plays the map as one of its own
worlds - the same map, the same things - and /ofmap still takes you
there. Its own Music page plays the music then.

THE FILES

  oldfart_maps.lua          the map runtime (the same in every export)
  oldfart_map_playground.lua    the map itself
  levels/level_ofmap_playground_entry.lvl   the level
  actors/ofmap_mv_*         moving platforms (only if the map has any)
  actors/of_*               the star picker's wall, triangular blocks,
                            balls (only what the map uses)
  sound/                    the map's music (only if it brings its own)
