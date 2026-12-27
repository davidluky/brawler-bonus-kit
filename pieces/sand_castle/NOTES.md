# The castle and the tide (bonus, Fortaleza)

Made by Claude (AI).

A proud sand castle on the beach of Fortaleza, much too close to the water: five bucket towers on a mound, a low wall
between them, shells pressed into the sand. The tide comes in from both ends of the beach. Between two waves there is
time to build; when a wave comes, somebody has to stand in front of it.

- **Build:** facing the castle, a kick throws a clump of wet sand in an arc onto the tower that needs it most on that
  side. The tower squashes, grows by a bucket ring and settles. A tower that needs sand shows dark wet streaks running
  down from its top. The middle tower, when full, gets its red flag.
- **Hold:** about two seconds before a wave, at one end of the beach a green wall of water rises; how high it rises
  says how big it is, where it rises says the side, and a white line shows on the sea of the picture on that side.
  Then it rolls in over the sand, faster and faster. A fighter who holds guard between the water and the castle takes
  it: 4 ticks of stillness (6 for the large wave), a white burst on his arms, the water stops at his feet and only
  spray reaches the castle, which darkens. Without him, the wave reaches the castle and the towers on that side lose
  height slowly, from the top, with wet grains running off. Anyone in its path without guard is knocked back.
- **Between the waves:** a beach ball flies in from the side towards a tower; punch it back (30) or it knocks sand off.
  A gull lands on a tower and leaves when a fighter comes near; a crab crosses the far sand. Nothing alive can be hit.
- **Steps:** 1 (0 to 13 s) small waves, always from the left. 2 (13 to 22 s) waves from both sides at once, and one is
  false: its crest crumbles white while it rises, and it dies on the sand halfway. 3 (22 to 26 s) the sea at both ends
  draws back, the music stops, the gull flies off, a rumble, then one large wave.
- **Score**, at the end of every real wave: 50 for each tower still standing (44 px or more), 20 more if this wave did not
  touch it, 150 for the flag. The large wave counts double.
- **Two players:** they share the castle and its points. The large wave needs both, one beside the other: one alone
  lets 55 % of it through (30 % in one player).
- **The funny moment:** after a wave breaks on him the fighter wears seaweed on his head, and a small fish looks out of
  his trousers now and then.
- **The end:** the large wave covers everything, the picture is only foam for a moment, the water goes away; what was
  saved stands, and a small crab walks in, climbs to the window of the highest tower and waves its claw.

## The three scores (one player, six seeds)

| player | score |
|---|---|
| the bot (builds, holds, punches balls) | 1630 to 1890, about 1750 |
| only builds (kicks sand all game from the left, never holds) | 470 |
| only holds guard (in front of the left side, all game) | 450 |
| stands still | 150 |

Two bots together score about 3960: the flag goes up early and they take the large wave side by side.

`bash kit.sh check sand_castle`: GREEN, frame time about 1.1 ms.

## Against BAR.md (seconds of the two player film)

1. Readable: the castle, the kick and the clump flying onto a tower read at once (1 to 3 s); the first wave rises at the
   left edge from 2.3 s and breaks on the guard at 5.0 s.
2. Announced: every wave rises at its end of the beach for 110 ticks (124 for the large one) before it rolls; balls fly
   for about 1.5 s before they hit. The false wave crumbles white while it rises.
3. One thing at a time: mostly. In step 2 two walls of water rise at once, on purpose, and the eye has to choose.
4. Weight: a wave on the arms stops the beach for 4 ticks with a burst of spray; a ball punched back has 3. The sand
   slide has no stop: it is meant to be slow.
5. Motion: the wave rises with an ease, rolls in accelerating and goes back slowly; towers grow with a squash and slide
   down at a steady pace. The water's front line wobbles.
6. Shadows: the castle, clumps, balls, gull and fighters have shadows; clumps and kicks raise sand, waves raise spray.
7. Late parts: the flag flaps, the seaweed sways and the fish peeks after the body; the water goes back after the wave.
8. Silhouette: the wave is an inked ridge with a foam crest and a dark barrel under the lip; the towers have bucket
   rings, battlements and windows.
9. City: the promenade of Fortaleza, its sunset sea, its jangadas; sand colours taken from the beach in the picture.
10. No plain shapes: the towers are tapered buckets with rings, a lit edge and a shaded side; the shore has foam.
11. The end is bigger: the large wave is three times the first, and the whole picture turns to foam.
12. The moment to show a friend: 25.3 to 26.3 s of the two player film, the large wave breaking on the two fighters
    side by side, then the foam. A close second: the crab waving from the window at the end.

## Weak points

- The wave is drawn as ten profile humps from back to front; its back still shows a saw edge, and the curl is the same
  in every row.
- The crab of the card's drawing (`beach/crab_red`) has a saddle, so it is only used very small and far away; the crab
  of the end is drawn by code.
- In one player the bot walks round the castle a lot, so its castle stays smaller than in two players.
- The fighters can stand in front of the castle and hide part of it.
- Nobody played it with a keyboard; the sounds were made by numbers and nobody has listened to them yet.

## Drawings that would help

The wave is the big thing in front, and it is drawn by code. A shared drawing would look better next to the backdrop:
`beach/wave_crest` (about 260 x 170, a curling wall of water seen from the side, foam on the lip, to be flipped for the
other side and squashed for small waves) and `beach/wave_foam` (about 200 x 60, the foam that is left when it breaks).
The castle stays by code, as the card asks, so that it can grow and slide.

## Next

A smoother wave with a real curl that varies along its length, a footprint trail in the wet sand, and a little foam
that stays on the towers after a wave.

## Third round of repairs (cards/repairs_3.md)

1. The wave is drawn anew: one smooth, round back lit in soft bands, thin streaks of foam behind, and foam that curls over the crest. The comb of triangles is gone. *Proof:* stills of the three sizes, and the film.
2. The points of a wave are paid at `s.t >= w.score_at`, once. The bell, the cheer, the crab, the rumble and the balls are asked the same way (`_due`). *Proof:* 10 games with a freeze forced over each of those ticks: 70 of 70 waves paid, 50 of 50 balls, 10 of 10 cheers.
3. Both on the ball on the same tick: they take turns (*proof:* 10 times, 5 and 5). Everybody who holds the wave steps back and wears the seaweed.

Weak point: the wave has only a dark line on its far edge, none along the sand. At the great wave the two fighters still stand very close together.
`check` GREEN, film looked at. Not played by hand, sounds not listened to.
