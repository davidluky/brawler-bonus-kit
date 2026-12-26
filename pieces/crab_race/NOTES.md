# Crab race (party game for two, Fortaleza)

Made by Claude (AI).

Two giant crabs, one blue (a guaiamum) and one red, run sideways along the beach of Fortaleza: there, back, and there again,
three lengths of the screen. A crab never turns round, only its rider does. PUNCH and KICK in turn, one for each claw: the claw
that is up is the one to tap, and a ring round it closes on the right moment. A steady beat of about five taps a second runs
fastest; mashing ties the legs in a knot and the crab trips. UP and DOWN change lane.

Every few seconds the water draws back and a wave climbs the low lane: whoever stays there is lifted and carried backwards,
and the wave leaves shells. A shell is a short burst: jets of sand, the rider flat in the wind. On the way back a seagull
lands in front of each crab; the crab stops, stands tall and threatens it while the rider begs, and four good taps snap the
claws and send the gull off (it leaves by itself after a while too). In the last length the one behind feels the wind in the
back, so the two come together at the ribbon. At the end the winner's crab dances with its claws up, and the loser's crab
walks off with its rider held up by the seat of the shorts.

Points: one per 10 px run, 200 for the first over the line, 100 for the second. Alone, the second crab is a rival of the
piece (same body, a human rhythm that is sometimes too eager), with its points in `s.rival`.

`bash kit.sh check crab_race`: GREEN. Frame time about 1.1 to 1.3 ms.

## This pass

- The two crabs used to run almost on top of each other for most of the race: the automatic players wanted lanes only 26 px
  apart and the "two crabs do not fit in one lane" push was weak. The bots now keep to their own lanes (high and low) and the
  push is stronger and starts sooner. They still overlap where they meet, see below.

## Against BAR.md, honestly

1. Readable: yes from the count: two crabs, two riders, a ribbon post. The rings on the claws say which button.
2. Announced: the water draws back for almost a second before the wave climbs; the gull flies in before it lands.
3. One thing at a time: not always. Two crabs with their rings, the shells, the wave and the gull can all be on screen at once.
4. Weight: a trip folds the legs and drops the rider; a wave lifts the whole crab. The snap that sends the gull off is small.
5. Motion: eight legs take turns, the eyes on their stalks arrive late, the rider bobs on springs.
6. Shadows: crabs, gulls and posts have them.
7. Late parts: eye stalks and the rider's head trail the body.
8. Silhouettes: blue against red reads; where the crabs overlap, the back rider is half hidden.
9. City: the beach front of Fortaleza at sunset, a jangada sail, the promenade rail and its tiles, the towers behind.
10. No plain shapes: the shells on the sand are small and simple.
11. The end is bigger than the beginning: the pull together makes the last length close; the dance and the dangling rider.
12. The moment to show a friend: the crab standing tall to threaten the gull while its rider begs, about second 9.

## Weak points

- The screen has room for two lanes 70 px apart and a crab is taller than that, so when the two are side by side the one in
  front covers the rider of the one behind. Less than before this pass, still there.
- The rings round the claws are needed to learn the beat but they cover the claws they point at.
- The pull together in the last length means a big lead counts for less near the end. That is what the card asks; a player
  who led all the way may find it unfair.
- I looked at the films and contact sheets; I did not play it with a keyboard and did not listen to the sounds.

## Next

A closer camera or smaller crabs so two lanes really fit, a bigger burst of sand and a hit stop on the gull's snap, and a few
kinds of shell.

## Shared drawings (props_beach)

- `_shell`: the shells on the sand are now `shell` from `art/props/beach`, at its own size, still popping in, hopping and rocking
  with the transform. The glow ring that calls the crabs to them stays by code.
- `_gull`: while it stands on the sand in front of the crab, the gull is now `gull` from `art/props/beach`, turned with a negative
  x scale to look at the crab, at 1.25 of its size; its angry pecks are a small lunge forward. Flying in and flying away there is
  no drawing, so that gull stays by code, in the colours of the drawing.
- `_crab` stays by code. I tried `crab_red` and `crab_blue` (one front drawing with the saddle), with a hop and a rock to the
  side of the tapped claw on every beat and the ring on the claw to tap. The rhythm read much less clearly: the drawn claws
  cannot go up, so the claw that is up (the button to press) was lost and only the ring was left; with the legs fixed the crab
  slid like a sticker even with the hop; the rider sat over the face of the drawing; and the loser's crab could not hold its
  rider up by the shorts. So the crab, its eight legs, its claws and its eyes stay by code.
- Check after the change: GREEN, the bot scores 317 (317 before), frame time about 1.0 to 1.3 ms.

## Repairs (nice to have)

- A dead heat went to player 1 (`piece.gd` 90, 155): `s.first` is 2 when both cross the line on the same tick, or when the time runs out with both at the same distance; then both get the 200 of the winner, both crabs dance, each in its own lane, and nobody is carried off (`_won`, `_ending`). Proof, one forced dead heat (both 3 px before the ribbon at the same speed): before `first` 0, scores 417 and 317, one crab dancing; now `first` 2, 417 and 417, two dancing. The same at the time limit with both level: before `first` 0, now 2.
- The ring was gold from 10 to 16 ticks, but full speed is 9 to 12 (`piece.gd` 677 with 175, 186): the ring is now gold exactly on the frames where a tap gives full speed (`_gold`: a tap on the next tick comes after since + 1 ticks). Proof, by gap between taps: full speed 9 to 12; gold on the frame before the tap, before 11 to 17, now 9 to 12.

## Second pass

A player would say: **"I cannot see which crab is mine, or which claw to tap."**

| line | before | after |
|---|---|---|
| 1 clear | 0 (0-2 s, one creature with many legs) | 1 (0-2 s) |
| 2 announced | 1 (2.2 s, white rings over each other) | 1 (2.5 s, 8 s) |
| 4 weight | 1 (4.0 s) | 1 (4.2 s) |
| 10 real things | 1 (3 s, silhouettes merge) | 2 (1 s) |
| 11 the end | 1 (19.5-21 s) | 2 (19-21 s) |
| **total** | **4** | **7** |

Three changes:

1. **Two lanes that are really two.** They lie 90 px apart instead of 52, and are staggered like a running track, so the far crab stands further to the right and both riders can be seen. Each lane gets its own shell.
2. **The ring has the colour of its rider** and turns gold on the right moment; it is smaller, so it no longer covers the claw.
3. **A finish.** The game stops for a moment, the ribbon tears into two halves that whip away, and the crab of the winner throws its rider up in a somersault and catches him, again and again. Trips and waves got a short stop too, and the wave climbs slowly at first.

The marks were given by a fresh agent (Claude) that had not worked on the piece. It got the old and the new film under neutral letters, without being told which was which. It saw pictures only: nobody has listened to the sound or played with a keyboard.

In 60 games of two automatic players the far lane now wins 21, the near lane 36, with 3 dead heats. It was 6 to 54.

Tried and thrown away: the stagger without shells for both lanes (the far lane won 51 of 60), and letting both crabs flee into the high lane (the near lane won 59 of 60).

Still weak: when the crabs run level, the claw and ring of one still cross the rider of the other (10 s, 18.5 s). The rings do not say which button to press. The near lane is still a little better.

## Three and four

**Three: three smaller crabs, three lanes**, a green one is new. The lanes are staggered more than with two, so the three can be told apart.
The wave reaches only the lowest lane, and there is one shell for each. **Four: two crabs with two riders each.** One has the left claw, the
other the right one, and for each of them any button is his claw. The one behind holds on to the friend in front. To change lane it is
enough that one of them pushes; if they push against each other nothing happens.

- **Whose hand was it?** A tap at the wrong moment ties the legs, as with two, and now the guilty one gets a red arrow over his head,
  throws up his arm and squints. The ring round a claw has the colour of its rider.
- **The end.** Three: the best crab throws its rider up and catches him, the two others walk off one behind the other with theirs held by the
  seat of the shorts. Four: both riders of the winners fly in turn, and the losers hang one in each claw. 200 points for the first, 100 for
  the second, 50 for the third; partners share.
- **Fair.** Lanes and pairs turn with each game. **Wins by place**, games of the bot: three 9, 13, 5 in `check` and 30, 30, 26 in 80
  others; four 12, 12, 12, 12 in `check` and 39, 43, 44, 40 in 80 others.
- **Length.** About 21.5 s for both.
- **One and two did not change.** Twelve games each with one and with two, compared tick by tick with the piece of the second pass:
  identical.

This branch stands on `piece/crab_race-second-pass` (the lanes and the finish). If that one is merged first, only the part for three and four
is left here.

Weak points: with four the race is a crowd when both crabs are side by side; the rider in the back of the far crab is then half hidden.
With three the last stretch pulls everybody together, so the leader is never safe. Watched on film, not played by hand.
