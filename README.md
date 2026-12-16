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

**Shark fight:** swim close to a huge shark to start a fight in an open arena. You only move: your gun fires by itself. Survive the 20 second wave of goons, then beat the boss. Every 6 gems, pick a reward card (slow, extra shot, power or heal). It shows up on some dives ("A HUGE SHARK" event).

Every job has a boss that first shows up 3 game days after you take the job and returns 3 days after each fight: the shark under the pier (fisher), the mole in your field (farmer), a giant eagle at your pens (rancher) and the great wolf in the forest (woodcutter). `-- --boss`, `-- --boss=mole`, `-- --boss=eagle` and `-- --boss=wolf` start straight in a fight without saving.

Cheat: type SUMMER, RAIN or WINTER to change the weather.

Sprites live in `assets/sprites.png` (our own art). Edit it to reskin, or rebuild it with `godot --headless -- --sheet`.

Search the bushes and corners of town for hidden coins.

Every building can be entered: shops, the pub (food for your next dive), curios, home store, your own house (bed and furniture) and two neighbours. Day turns to night; sleep to skip ahead.

Built with Godot 4.8 (MIT). Art and music are generated in code (`main.gd`).
Check: `godot --headless -- --test`

## Careers, farm and seasons
Pick fisher, farmer, rancher or pub. The others are run by townsfolk until you buy them (they come about 10% built). The pub opens once a day: guests walk up to the counter and you pour, cook, shake and wash up. Pick the night's menu, learn new recipes by serving, and hire staff from the staff shop. Its owner also cuts firewood. Felled trees often drop saplings (60%) to replant on the stumps. The farm is up the lane beside your house. Days last 12 minutes, seasons 7 days. Three save slots under SAVE FILES.
