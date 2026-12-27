# roof_leaks: the roof leaks, bonus stage of Curitiba

## What I made
Rain over the lake of a Curitiba park, and the old bandstand with its turquoise ceiling and white wooden lace is full of
holes. Walk into a zinc bucket to push it, kick it to send it sliding, so every drip falls into one.

- Before every leak a brown stain grows on the ceiling and a wet circle on the boards under it (about 2 s of warning).
- The drop swells under the stain, hangs on a neck, lets go, stretches as it falls, and breaks into a crown on the boards.
- Each drop caught plays the next note of one tune; eight in a row finish a line with a chord and +200. A miss sends the
  tune back to the start of its line.
- A bucket fills after a few drops and one more sloshes over. Kick a full bucket out past a pillar: it tips in the rain, the
  water flies out in an arc, it slides back empty. 30 a drop, 500 for a full bucket out in one kick.
- Thunder opens new holes and dries the oldest; harder in three steps (two leaks, three leaks faster, then faster), never
  more than three leaks at once, then a great leak in the middle. The rain stops at 26 s, a rainbow and a cheer.
- One or two players share the four buckets.

## The bar
1. Readable: the stains and wet circles say where to put a bucket before the first drop falls.
2. Every leak is announced by a stain growing first.
3. One thing at a time: the weakest line. Two fighters and four buckets crowd the middle of the boards, and the drops are
   small, so the eye can miss which drip comes next.
4. Kick: 3 ticks still, the tin flashes and rings, then it slides.
5-7. Water swings inside a sliding bucket and settles; the handle swings after the body.
8. Zinc buckets with rims and handles; the bandstand lace and pillars read in black.
9. Curitiba: the park lake, the bandstand, grey rain, the evening light after it.
10. Drops have a neck and a crown; buckets have a rim, a handle and water inside.
11. The end: the rain stops, light comes back, a rainbow and a chord.
12. The moment: a full bucket kicked out into the rain, tipping and throwing its water in an arc.

## What I would do next
Play it by hand; make the next drip easier to spot when the stage is busy; listen to the tune.

## Shared drawings that would help (lesson 3 of STATUS)
The bandstand and the buckets are drawn by code. Drawings that would lift it: `zinc_bucket` (about 40 x 44 px, empty and
full), `bandstand_ceiling` (turquoise boards with white wooden lace, about 860 x 120 px), `bandstand_pillar` (about 16 x 260 px).

## Third round of repairs (cards/repairs_3.md)

1. The thunders come in order from a counter (`s.storm`), so a freeze can delay one but never skip it. *Proof:* 12 games with a freeze forced over each: 96 of 96 thunders, the great leak 12 of 12.
2. The end asks for `s.t >= PLAY` once. *Proof:* bravo in 12 of 12 of those games.
3. Both kicks are seen first; on the same bucket they take turns (*proof:* 10 times, 5 and 5). A bucket nobody has touched pays both alike (a drop: 25 and 25).
4. With no drop caught there is no BRAVO and no cheer: they stand in a puddle and the roof drips on their heads. *Proof:* stills, and no cheer in that game.

Weak point: they do not look up, because the fighters of the kit have no such pose.
`check` GREEN, film looked at. Not played by hand, sounds not listened to.
