# The old wall

Bonus stage for Curitiba, one or two players, 27 seconds of play (the bot finishes all three walls in about 17) and a cheer
of up to 3. Made by Claude (AI). Seconds below are from `bash kit.sh film brick_wall` (two players).

- Three old brick walls stand one behind the other across the street: a low one, a higher one with a barred window, and a
  tall one, with the roof of an old house at the back.
- Hitting a wall anywhere only cracks a brick, flashes it and raises dust; it counts as a wrong hit for that wall.
- Each wall has a brick that carries the others. It trembles, its mortar is a dark gap and a thin stream of dust runs out
  under it onto a little pale heap. Low ones need a kick, chest-high ones a punch, high ones a jump kick.
- Hit it: the stage stops 4 to 6 ticks, a white burst, the brick is punched through and tumbles away. A short silence
  (20 ticks) while grit trickles, then the cone of bricks that rested on it, lowest first, then the rest of the wall from
  the hole outwards. Every brick tumbles, bounces, raises dust and stays on the floor in heaps.
- Falling bricks hurt a fighter who stands under them; guard or two steps back and they do not.
- Step 1: the low wall, one weak brick. Step 2: the window wall in two parts; the brick over the window starts to tremble
  only after the left part is down. Step 3: the tall wall leans forward a little more every second and creaks; its weak
  brick sits behind a loose one that sticks out and wobbles, which must be knocked out first.
- Two players: on the tall wall two weak bricks, far apart, tremble together and must both be hit within half a second,
  or the first slides back out with a creak.
- Behind the first wall a man is having lunch at a little table. Every time a wall comes down he lifts his plate high out
  of the dust, looks, lowers it and goes on eating.
- The end: the tall wall comes down in one long wave, left to right, falling forward, and shows a big painting on the house:
  blue sky, sun, araucaria trees, blue jays, a yellow ipe and flowers, no letters. The fighters turn white with dust,
  except the eyes, which blink. Everybody cheers.
- Points: 10 a brick that falls (loose ones too), 200 a section brought down by one blow (500 the tall wall), 300 for a
  wall that falls with no wrong hit (shout CLEAN!).

## The three scores (one player, from `check`)

- the bot: 2850
- standing still: 0
- a player who hits a random brick every time (walks to a random place along the wall, random blow): 890, less than a third
  of the bot. It brings the first wall down by luck now and then; the tall wall never.

## The bar

1. Readable: yes. At 0 s one brick of the low wall shakes and leaks dust; the first fighter is on it at 2 s.
2. Announced: the weak brick trembles and leaks dust from the moment it is live; the tall wall's lean and creak run for
   the whole of step 3. Falling bricks are only announced by the hole and the silence before them.
3. One thing at a time: one live brick at a time (two in step 3 with two players). The dust heap under it helps the eye.
   Weak spot: the window bars and the trembling brick over the window are both small and close together.
4. Weight: 4 to 6 ticks still on every hit, flash, shake of the whole wall, the sound on the same tick (2.3 s, 12.7 s).
5. Nothing slides: bricks fall with gravity, spin and settle flat; the wave of the tall wall runs over 2 seconds.
   The lean of the tall wall is slow and steady by design.
6. Floor: bricks bounce, puff dust and lie in heaps that grow; the leaning wall throws a growing shadow.
7. Loose parts: grit trickles after the brick goes; dust clouds drift after the fall (13 to 15 s).
8. Silhouettes: bricks have an ink outline and three tones; the man, his cap, plate and checked cloth read in black.
9. City: Curitiba's old red brick, araucarias and blue jays in the painting, a yellow ipe, barreado in a clay pot on the
   man's table, the pink evening sky of the background.
10. No plain shapes: bricks have cracks and moss; the painting has trees, birds and flowers, not blocks.
11. The end is bigger than the beginning: one brick at the start, a whole tall wall and a painting at the end.
12. The moment to show a friend: 13.0 to 14.5 s, the tall wall falling in one wave and the painting appearing behind it,
    with the man holding his plate up at the right.

## Weak points

- With one bot that never misses, the three walls are down at about 17 s; the stage then waits on the painting and the
  cheer. A human player who misses will use more of the 27 seconds.
- The man at the table is often hidden behind the fighter on the right.
- Bricks lie as flat sprites; the heaps are wide rather than high.
- The sounds were made by numbers and nobody has listened to them yet. Nobody played it with a keyboard.

## Next

A bit more room for the man (move him or have the bot stand away from him), taller heaps, and a dust cloud that hangs
longer before the painting shows.

## Third round of repairs (cards/repairs_3.md)

1. All blows are seen first; both on the same weak brick share the section and the 300. A falling brick hits everybody under it. *Proof:* 20 of 20 shared, 20 of 20 on both heads.
2. When the time runs out with a wall standing, nobody cheers: they cough three times into their hands, with puffs, and a "?" comes up. *Proof:* stills; no cheer in that game.
3. The fighters are drawn with `Hero.draw`; the dust is a pale veil and loose puffs over them. `Hero._pose` is not used any more.

Weak points: the shrug is only the "?", because the fighters have no such pose. The veil follows the standing body, not the arms, so raised arms stay clean, and the clean blinking eyes are gone.
`check` GREEN, film looked at. Not played by hand, sounds not listened to.
