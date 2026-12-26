# Snow day (party game for two, Curitiba)

Made by Claude (AI).

It snowed in Curitiba, which almost never happens, and the park by the lake went mad. A snowball fight for two: hold
punch or kick to crouch knee deep and roll a ball between the hands (it grows, squeaks, and shivers with a yellow ring
when it is full), let go to throw it in an arc. The longer you hold, the bigger and farther the ball. A ball bursts in
irregular lumps that bounce and roll, never in a circle. Each side has its own cover, a bench on the left and a snowman
with a pine twig for hair on the right; crouching behind it lowers you, so a ball that would have hit you meets the
cover instead. Cover breaks in steps: the bench loses its back, the snowman loses its head (it lies in the snow beside
him, carrot up), and the last blow comes with a flash and a heap of rubble. The bots knock the other side's wall down
before they aim at the person behind it, so there is no safe corner for long. A ball that meets the snowy pine branches
at the top corners brings their snow down on whoever stands below, and the branch springs back bare.

Points: 1 for a hit, 2 in the face (the ball crosses the body at head height), 3 from the far end (more than 520 px).
A friend who is hit goes white, shivers, laughs with a short HA and cannot be hit again for a second. From 20.5 s the
ground shakes and small stones of snow jump; at 22 s a giant snowball rolls in, both put their arms up, it takes the
first, then the second, and their arms and boots go round with it. It runs up the far side, rolls back to the middle and
settles. The winner climbs out of the top with arms up; the loser's laughing face and one boot stick out in front.
When equal, both climb out. Alone, the second friend is a rival of the piece (same brain as the bot, but it stops now
and then to look at the snow), with its points in `s.rival`.

`bash kit.sh check snow_day`: GREEN. Frame time about 1.6 ms here, on a machine where the example bonus takes 0.5 ms.
In my own runs (the bots do not depend on the seed, so I varied the rival only) a match ends around 11 to 20 points a
side (12 to 17 in the film); alone, over six seeds the bot player won four, the rival one, one was a tie.

## Against BAR.md, honestly

1. Readable: yes, from 0 to 2 s: two people in a white park, one crouches and a ball grows in their hands, it flies at the
   other. The hold-to-grow rule is learnt by trying; the squeaks help.
2. Announced: a ball is in the air for more than a second with a trail and a shadow on the floor. The giant ball has two
   seconds of shaking ground and jumping snow (20.5 to 22 s), and both people turn and raise their arms before it hits.
   A pine dump is not announced; it is a surprise, like the real thing.
3. One thing at a time: mostly. Usually one ball is in the air, and the hit has a torn white star. With the white coats,
   the HA and the falling flakes the screen gets busy around 10 to 15 s.
4. Weight: a hit holds the whole game 4 to 6 ticks (more points, longer), flashes a star, shakes the screen and bursts
   the ball in 14 lumps; the person leans back and shivers. A cover hit holds 2 ticks and leans the cover; the last blow
   holds 4 with a flash (16.2 s). The throw itself is the kit's punch, with the ball over the head for a few ticks.
5. Motion: balls arc and spin, lumps bounce and slow down, branches spring back with a damped bounce, the giant ball
   eases in, overshoots up the far side and settles with a squash (25.2 s), the winner rises with an overshoot. Two
   cuts in one frame remain: the tumbling arms and boots disappear at 25.5 s when the winner starts to climb, and a
   cover piece falls off without an in-between.
6. Shadows: people, balls, lumps, cover, rubble, the fallen head and the giant ball have them. Lumps raise more lumps;
   footprints stay in the snow behind every walk (visible in the low part of every sheet).
7. Late parts: the head band tails of the kit, the snow trail behind a ball, the snow off a branch, which falls slowly
   and then fast after the branch has sprung up.
8. Silhouettes: the snowman, the bench, the giant ball with limbs, and the winner on top read in black. The white coat on
   a hit person blurs their outline on purpose.
9. City: an araucaria branch at each top corner like the ones of the background, the snowman's hair is a pine twig, the
   violet shadows and pink lights are taken from the background's sunset over the lake. The joke itself (snow in
   Curitiba) is the most local thing.
10. No plain shapes: every snow thing is an irregular polygon pushed in and out by noise, the giant ball carries twigs
    and dents that turn with it. The bench planks are still plain boxes.
11. The end is bigger than the beginning: the giant ball takes the whole floor, both friends inside it, a fanfare, and
    the winner high over the park.
12. The moment to show a friend: 22.9 to 23.5 s, the giant ball swallows the first friend, then the second, arms and boots
    turning with it; and 25.5 to 26.3 s, the winner climbing out of the top, arms up, over the loser's laughing face.

## Weak points

- Most hits score 1 (13 of 20 in the film, 5 in the face, 2 from the far end). Face or body is worked out from where the
  arc would cross the body, not from where the ball first touches it; it reads right in the film but is a guess.
- The bots never charged a ball to full in the film, so the full ball, its shiver and its yellow ring are not seen there.
- The bots read the clock, not the seed: every seed gives the same two-player match. Changing a tiny offset in the bot
  shifts the winner, so whether the two sides are equal in the long run I only judged by swapping offsets, not by many
  matches.
- The bench never broke all the way by balls in the film (the giant ball breaks it at 23.0 s); the snowman did.
- Cover is one-sided: you hide behind your own, and it only helps if you stand right behind it and crouch.
- I looked at five films (two players four times, one player once, before the last two drawing changes), contact sheets and close-ups of a hit, a pine
  dump, the snowman's last blow, the catch and the ending; I did not play it with a keyboard.

## Next

A real throwing pose instead of the kit's punch, a short slide when someone is hit in the face, the bench boards as
drawn planks with snow on each, and a bot that sometimes charges a full ball on purpose.

## The shared drawings (props_south)

- Every ball is `snowball`, turned and sized to the old ball. A thin dark ring behind it keeps it apart from the white
  ground; the white trail of a thrown ball stays by code.
- The covers are `snowman` and `bench_snow`, at the height the rule reads (128 and 86 px), then squashed to the low height
  after two blows (74 and 48 px), with one crack drawn by code for every blow taken and a white flash on the hit. The drawing
  cannot lose its head or its back, so the squash and the cracks say how much is left; the fallen head of the snowman stays
  by code beside it. A cover that is gone is `snow_burst`, with the plank or the carrot by code.
- The giant ball is `snowball_big`, turned as it rolls and squashed as it settles; the twigs and dents it picked up stay by
  code on top, so the turning still reads.
- Rules untouched: the bot scores 17, as before the change.
## Repairs (nice to have)

- Start closer (`piece.gd` 50 to 53): the two now start 500 px apart, under `FAR` (520), so a ball thrown from where you stand is never worth 3. Proof, 40 matches with a script outside the repository: two players who never walk and only throw, first hit worth 3 in 58 of 80 before, 0 of 80 after (all hits worth 3: 96 % before, 62 % after; the rest comes from being pushed back by each hit). Two bots: 13.7 % before, 13.9 % after.
## Repairs (round 2)

- The freeze of a blow no longer skips an event (`piece.gd` 65 to 68): during the hit-stop the clock of the stage waits too
  (`s.t -= 1`). A freeze begun on each of the 8 ticks before the event, one run each (1 and 2 players, seeds 1 and 7):
  the sound of the avalanche (tick 1320) and both turned to it half a second later now happen in 8 of 8, and so does the
  tada when the giant ball settles (tick 1530); before, with a freeze long enough to cover the event they failed in 8 of 8,
  with the freeze of a blow (4 ticks) in 3 of 8. The stage now lasts 30.2 s with one player and 30.5 s with two in `check`.
  Measured with a probe kept outside the repository.

## Three and four

**Three: everybody against everybody**, with a third cover (a second snowman) in the middle at the back. **Four: two against two**, one
half of the park for each pair, one cover for each half; both friends get every point. Rings in the snow say who belongs together:
yellow and red. A ball never hurts your own friend.

- **Nobody is hit by two at once.** Whoever has just been hit laughs for a second and cannot be hit in that time, as with two.
- **The end.** The best ones climb out of the giant ball (two friends, or several after a tie), and the laughing faces and the boots of all
  the others stick out of it, each with the band of his colour.
- **Length.** With four every hit stops the picture for 3 ticks only, so it stays at 31.5 s at most (24 games).
- **Fair.** Places turn with each game; two fighters on the same point slide apart. **Wins by place**, games of the bot, a tie counts for
  all. In `check` (24 games): three 10, 10, 8; four 13, 13, 12, 12. In 80 others: three 29, 30, 29; four 39, 44, 43, 38.
- **One and two did not change.** `check` before and after: 30.5 s and 30.3 s, bot 17, standing still 0. Twelve games each with one and with
  two, bots and random buttons, compared tick by tick with the old piece (places, chance, points, sounds): identical.

Weak points: with four, two friends who are both white from snow stand close and their HA HA overlap. The two snowmen with three look the
same; a drawing of a small snow wall would be better there. The bots were watched on film; nobody has played it by hand.
