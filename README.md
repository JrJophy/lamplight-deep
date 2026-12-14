# Lamplight Deep
A town sank under the sea. Dive with a headlamp and a rope net, bring up crusted finds, and sort them on shore.

**Play (phone or PC browser):** https://jrjophy.github.io/lamplight-deep/
On a phone, open the link, turn sideways and use "Add to Home screen".

| | Swim | Aim lamp | Net | Cut load | Pause |
|---|---|---|---|---|---|
| PC | WASD | mouse | hold click / Space (Shift: long) | C | Esc |
| Controller | left stick | right stick | hold A (RT: long) | B | Start |
| Phone | drag | follows swim | always out (LONG button) | CUT button | II |

The town is a walkable top-down map: gear, net and gun shops, an aquarium, a logbook, and the market at the pier end. Each dive a customer asks for fish (they glow yellow). All of them pays the full daily pay, half or more pays half, less pays nothing.

Sealed hoards take three cracks to open, each 100 m hides a landmark, your depth record is marked in the water, and controllers vibrate (Options: VIBE).

Sprites live in `assets/sprites.png` (our own art). Edit it to reskin, or rebuild it with `godot --headless -- --sheet`.

Search the bushes and corners of town for hidden coins.

Every building can be entered: shops, bakery (food boosts), curios, home store, your own house (bed and furniture) and two neighbours. Day turns to night; sleep to skip ahead.

Built with Godot 4.8 (MIT). Art and music are generated in code (`main.gd`).
Check: `godot --headless -- --test`

## V2: farm, ranch, bees and seasons
Play: https://jrjophy.github.io/lamplight-deep/v2/ (source in `v2/`)

Pick a path (fisher, farmer, rancher). 6 minute days, 7 days per season. Town: MY LAND (F / Y). Field: E digs, plants, waters, harvests; Q changes seed.
