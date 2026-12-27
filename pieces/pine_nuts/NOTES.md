# Pine nuts (party game for two, Curitiba)

Made by Claude (AI).

A party game for two on the lakeside road of a Curitiba park, under araucaria branches. Each fighter holds a basket.
Cones hang from the branches, swell with an orange light between their scales, shake and creak for 55 ticks, then burst
in the air like a firework: a white heart, a ring of scales, and nuts that float down and bounce twice on the road.
Walk under or over a nut and it is yours: the basket dips, the pile grows and the tock goes up in pitch.

Azure jays come down for the nuts on the road and sit on the pile of whoever stands still. A punch scares a jay: feathers,
a long complaint in the air, and it drops all it took. It is never hurt. A punch on the friend shakes four nuts out of the
basket. From 20 nuts on the pile covers the eyes and the fighter walks backwards, slower and never quite straight, with
sweat flying from behind the pile. At 18 s a giant cone swells in the middle for two seconds; at 20 s it opens and it
rains nuts to the end.

At the bell the winner throws nuts up and jumps beside the full basket; the loser shuffles away, the empty basket falls
on his head and a jay sits on top. Alone, the other side is a rival of the piece (the same bot, who sometimes stops and
stares), with his points in `s.rival`.

`bash kit.sh check pine_nuts`: GREEN. Frame time about 0.9 ms here. The bot scores about 570; standing still scores 70,
from the nuts that happen to fall on the spot.

## Against BAR.md, honestly

1. Readable: a swelling cone over two people with baskets says "catch" before the first burst at 2 s.
2. Announced: no cone bursts without 55 ticks of swelling, shaking and creaking; the giant one swells for two seconds.
3. One thing at a time: mostly. From 12 s on, with jays, nuts on the road and two high piles, the eye wanders.
4. Weight: the burst holds three ticks of stillness before the ring flies; a catch dips the basket. A scared jay has no stop.
5. Motion: nuts arc, bounce lower each time and roll; the jay flaps in and out. The blind walk is the walk played backwards.
6. Shadows: fighters, nuts on the road, jays and cones have them.
7. Late parts: feathers and scales trail; the pile wobbles after the steps.
8. Silhouettes: the jay and the basket are clear. The cones are round balls with diamond scales; the giant one reads a little
   like a pineapple.
9. City: the lake and towers of the Curitiba background, araucaria branches and their nuts, the azure jay.
10. No plain shapes: nuts have a light tip, the basket is woven, cones have scales.
11. The end is bigger: the giant cone and its rain of nuts, then the full basket against the empty one with a jay on top.
12. The moment to show a friend: a blind fighter walking backwards behind a pile taller than his head, while a jay rides on it.

## Passes

1. First film (two players): the two bots chased the same nuts and stood on top of each other for most of the match, and
   at the bell the winner and the loser overlapped in the middle.
2. Each bot now leaves to the friend the nuts close to him, and at the bell the loser shuffles away until there is room
   between them. Filmed again: the ending reads, but they still met often in the middle.
3. Stronger: a nut within 150 px of the friend is left to him. Filmed with two players and with one; they now spread
   over the whole road.

## Weak points

- Standing still still earns a few nuts (70 points in the check) from nuts that fall on the spot, though the card says the
  jays should punish it. The jays do take from a still pile, but not enough to bring it to zero.
- The basket and the pile are drawn over the kit's stand-in fighter; a drawn fighter needs its own arms-around-a-basket pose.
- The cones are simple scaled balls.
- The sounds were made by code and checked by the kit, not judged by ear. Nobody played it with a keyboard: I looked at
  films with two players and with one, the contact sheets and full-size frames.

## Next

Make jays come sooner to whoever stands still, give the cone a more pointed shape with open scales after the burst, and a
short stop with a puff of feathers when a jay is scared.

## The shared drawings (props_south)

- The cone is now `cone`, then `cone_swollen` from half of the swelling, then `cone_bursting` from three quarters, the tick
  where the old heart turned white. It also brightens toward white over the last quarter, as before. The stalk, the halo of
  orange light and the shaking stay by code; the size still follows the old radius.
- Nuts on the road, in a jay's beak and in the pile are `pine_nut`, turned to the old angle. The glowing trail of a falling
  nut stays by code.
- The pile is `pine_nut_heap`, stacked in smaller heaps as it grows, as high as before (`_pile`).
- The basket is `basket`, and `basket_full` once it holds a nut. The point is still the rim; the drawing goes down by its height.
- The jay is `jay` when it sits and `jay_flying` in the air, with a small squash on the beat of the old wings and a nod when
  it pecks. The crest that stood up when it was scared is gone with the old jay: a scared jay now flashes a little brighter,
  shakes and keeps its long complaint by code.
- Rules untouched: the bot scores 570, as before the change.
## Repairs (round 2)

- The freeze of a blow no longer skips an event (`piece.gd` 74 to 77): during the hit-stop the clock of the stage waits too
  (`s.t -= 1`). A freeze begun on each of the 8 ticks before the event, one run each (1 and 2 players, seeds 1 and 7):
  the bell with a winner (tick 1440) and the giant cone (tick 1080, hung and burst) now happen in 8 of 8; before, with a
  freeze long enough to cover the event they failed in 8 of 8, with a freeze of a blow (4 ticks) in 3 of 8. The stage now
  lasts 27.7 s in `check` (the freezes add about a second). Measured with a probe kept outside the repository.

## Three and four

Everybody against everybody, with a basket each. More friends bring more food and more thieves: a cone every 60 ticks with three and
every 46 with four (88 with two), up to 4 and 5 jays at once, and 46 and 58 nuts in the giant cone (34 with two). Everybody plays
until the bell.

- **Who is who.** An arrow in his colour over each head for the first second and a half; a ribbon of that colour on the basket; and
  from 20 nuts on, when the pile covers the eyes, the arrow comes back on top of the pile.
- **Fair.** Starting places turn with each game. All blows are seen first and then land. When two reach a nut on the same tick, the
  first one changes from tick to tick. Two fighters on the same point slide apart.
- **The end.** The winner cheers beside the full basket with the number over the head (two winners: both). Each loser walks to a place of
  his own and gets the empty basket and the jay.
- **Wins by place**, games of the bot, a tie counts for all. In `check` (24 games): three 8, 9, 8; four 6, 3, 9, 6. In 80 other games:
  three 37, 24, 19; four 21, 24, 23, 17.
- **One and two did not change.** `check` before and after: 1654 and 1663 ticks, bot 570, standing still 100. Twelve games each with one
  and with two, bots and random buttons, compared tick by tick with the old piece (places, chance, points, sounds): identical.

Weak points: with three, the first place won more often than the others in the 80 games (37 of 80), although places turn; I found no
cause in the rules and it did not show in the 24 of `check`. With four, near the end there are many arrows, birds and nuts at once.
The bots were watched on film; nobody has played it by hand with four.
