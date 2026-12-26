# The Dancing Ox (boss, Fortaleza)

Made by Claude (AI).

The ox of the street festival, drawn by code: a frame dressed in blue velvet with a gold braid, round mirrors, an
embroidered star and a skirt of ribbons, carried by two dancers whose four legs in white trousers show under the hem.
The back pair of legs is always half a step late (a quarter of a step cycle; more in phase 3), and the back half of the
cloth is a spring that trails behind when the ox runs and bumps into the front when it stops. The carved head has a white
star on the forehead, ribbons on the horns and a mirror on the crown. It looks back over its shoulder when someone is
behind it.

Attacks (6): charge after scraping the floor three times (leave the lane), ribbon spin with the skirt open in a circle
(jump, or step away), mirror flash: a sheet of light that runs along the whole street (guard), kick from the back
dancer, only at someone standing behind it (guard, or step away), drum call in phase 2: three small drummers march across
your lane, a second row the other way in phase 3 (leave the lane, or jump them), and in phase 3 the false death: it
collapses front first, back after, lies still while the drum roll speeds up, and rises out of step: two landings, front
then back (jump each, or step away).

Weakness: after a charge it skids at the end of the street and stands with its back to you, trying to turn round. The
head looks back, the back legs stamp the other way and the big mirror on the rump sends out rings of light. A hit on the
back half then starts the tangle: the two dancers pull different ways, the cloth stretches, the legs run in opposite
directions, dizzy stars turn over it, and for 150 ticks every hit counts double, with a gold "x2" over each hit. If you
stand behind it without hitting until it turns, the back dancer kicks you instead.

Phases: 1 is calm, one dance figure at a time. 2 starts with the ox rearing and whirling (no damage then), adds the
drummers, and the attacks come in pairs with a long breath after. 3 starts with the first false death; from then on the
back half lags further behind the front, the rests are short, and the false death can come back (at most every 12 s).

Entrance (132 ticks): it dances in from the right to the drums, stops, the back half bumps into the front, the head turns
to glare at its own rump and shakes, then lifts its chin so that every mirror flashes, and scrapes. The simple bot waits
during the entrance (bot_goal), so that it can be seen.

Defeat (370 ticks): the two halves pull apart, the ox staggers to a free spot of the street, the cloth slides off into a
heap and the head drops on the stones nose first, the loose ribbons arrive after. Two exhausted dancers stand bent over,
then pant with their hands on their knees, wipe their brows, turn to the audience and bow (the front one sweeps off the
straw hat; the back one bows late, of course), then turn to each other and argue with "!" and "?!", pointing at each
other and at the head on the floor, until they turn their backs on each other with crossed arms.

`bash kit.sh check boi_bumba`: GREEN. The simple bot wins 17 of 24 alone (71 %, 53 s on average) and 14 of 24 in pairs
(58 %, 51 s). Frame time under 1 ms. With two heroes the rests are 30 % shorter and each blow costs 30 % more.

## Against BAR.md (seconds of the film made by `bash kit.sh film boi_bumba`, two players)

1. Readable in two seconds: yes. A costume with two pairs of legs, a head and horns; the red areas and the body say
   where and when (0 to 3 s).
2. Every danger announces itself: yes. Scrape and lowered head before the charge (11.4 s), toes and opening skirt before
   the spin (5.1 s), chin up and a growing glint before the light (3.1 s), the glance back and the sinking rump before the
   kick, the stamping call and the drummers marching on the spot at the edge before they cross (18.9 s), the collapse and
   the drum roll before the rise (31.5 s). All warnings are 30 to 50 ticks.
3. Where to look: mostly yes. The rump mirror calls with rings of light in the turn (13.5 s). Weak: the heroes like to
   stand on the head or on the rump, so in the tangle the legs running opposite ways are often hidden by a hero (14.5 s).
4. Hits: yes in rest, turn, tangle and skid: 4 ticks of stop, white flash, lean away, burst, fringe swinging after
   (14.4 s). In the middle of an attack there is a flash and a lean but no stop, so that the timing of the warnings stays
   true.
5. No constant sliding: mostly. The back half is a spring (overshoots on every stop), the turn and the head turn are eased.
   Weak: the turn of the body is a squash of the side view through a thin shape, not a real front view.
6. Floor: shadow under everything, dust on the scrape, the run, the skid, both halves of the fall and two rings on the
   rise; each half squashes as it lands (33 s).
7. Loose parts late: the fringe, the horn ribbons, the tail and the neck pompons follow a smoothed speed of the body.
8. Silhouette: yes, a long dome on four legs with a horned head; ink outline, two tones of velvet, light from above.
9. Its city: the braid carries the red diamonds of the Fortaleza sidewalk in the background, the mirrors reflect the pink
   sky, the drummers and the front dancer wear straw hats like the fishermen on the rocks.
10. No plain shapes: mirrors have gold rims, sequins and a sky reflection; the drums are the kit's drawings of the party
   set; the star is embroidered. Weak: the dancers of the ending are simple limbs like the stand-in fighters.
11. The end is bigger than the beginning: yes. The beginning is one ox; the end is a heap of velvet, a head on the
   stones and two people bowing and arguing (44 to 50 s).
12. The moment to show a friend: the bow with the back dancer late and the argument after (about 46 to 49 s). Second
   best: the first tangle with the "x2" (14.4 s).

Honest limits: I looked at the films, the contact sheets and close-ups; I did not play it with a keyboard. The sounds are
made by numbers and nobody has listened to them. The bot wins 71 % alone, near the top of the allowed range. The ribbon
circle of the spin is busy. When the heroes stand at the screen edge, the charge stops 230 px from it and skids, so a hero
pressed to the edge is safe from the run itself.

## What I would do next

A real three-quarter view for the turn and the spin, a drawn head by an artist, the legs of the tangle shown in front of
the heroes (or the heroes pushed back by the stretching cloth), and a crowd on the promenade that claps the bow.

## Poses for the artist

- **intro**: dances in from the side, stops, the back bumps the front, the head glares back at the rump, shakes, lifts the chin, scrapes, 132 ticks
- **dance**: steps in place to the beat, front legs then back legs half a step late, head nodding, fringe swinging, loop of 40 ticks (32 and 26 in later phases)
- **walk**: the same step travelling, the back half stretches behind and bumps in when it stops
- **scrape**: head down, horns forward, rump high, the front foot drags back three times, 44 ticks
- **run**: long strides, head low, the back half trailing, fringe flying back, loop of 14 ticks
- **skid**: front feet planted, the back half slides into the front, the head comes up, 24 ticks
- **turn**: back to the street: the head looks back over the shoulder, the back legs stamp the other way, the rump mirror flashes, 110 ticks (92, 84)
- **tangle**: front runs forward, back runs backward, the cloth stretches thin, the head glares back, then it snaps together, 172 ticks
- **spin**: rises on the toes, the skirt opens, two whole turns with the ribbons in a wide circle, wobbles, 92 ticks
- **mirror**: chin up for 40 ticks while the crown mirror gathers light, then snaps forward and flashes, 84 ticks
- **kick**: glances back, rump sinks 30 ticks, a back leg shoots straight back, settles, 60 ticks
- **call**: stamps high, tosses the head to one side to call the drummers, 64 ticks
- **fall**: staggers, front collapses, back collapses after, lies still, twitches, front springs up, back springs up a beat later, proud, 136 ticks
- **phase**: the front rears with the head high, all mirrors flash, one whirl, the back follows late, 72 ticks
- **hurt**: white, leans away, fringe and ribbons swing after, 7 ticks
- **proud**: the heroes lost: prances in place, chin high, mirrors flashing
- **defeat**: pulls apart, the cloth slides off into a heap, the head drops; two dancers pant, bow (the back one late), argue and turn their backs, 370 ticks
- **drummer**: small drummer in a straw hat marching with a drum at the hip, sticks up and down, loop of 25 ticks

There is no drawing of this boss in `art/bosses/`; everything is made by code. Only the drums of the drummers come from
`art/props/party` (`drum`, `drum_struck`).

## Third round of repairs (cards/repairs_3.md)

1. After he turns round, a blow on the old front does not open the tangle. *Proof:* 0 of 12 (before 12 of 12).
2. With less than 150 px to run he does not charge; he spins if the hero is near, or else flashes the mirror. *Proof:* placed at x 800 facing right, 0 charges in 60 choices (before 19).
3. In the spin he never gets thinner than half (the note of `cuca`).

The bot wins 17 and 14 of 24, as before: the bot never met these two cases by itself. Weak point: the spin now looks a little flatter, because the side changes sooner.
`check` GREEN, film looked at (one picture every 3 seconds). Not played by hand, sounds not listened to.
