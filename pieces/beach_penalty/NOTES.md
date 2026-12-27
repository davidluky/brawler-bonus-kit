# Beach penalty (party game for two, Rio)

Made by Claude (AI).

Sand on the street below the arches, two slippers for a goal, one ball, and the drummers sitting along the wall. One
kicks, the other keeps, then they change: four kicks each, about three seconds a kick. The kicker holds a direction and a
button: the longer, the harder, and a ring round the ball grows from white to red while he crouches and shakes. After
1.3 s he goes anyway. Five running steps; only in the last 13 ticks do the shoulders and the far arm tip to the side of the
shot. Planted foot, sand jumps, the ball is squeezed on the foot for a few ticks and goes; a direction held now bends it
in the air. The keeper shuffles with the pad and dives with a button (no side: a jump), long in the air, and lands on
his belly in a furrow of sand.

Points: 100 for a goal or a save; the last kick of each player is with the golden ball and counts 200. Too much power
and the slipper leaves the foot and flies beautifully while the ball only trickles; the keeper catches the slipper and
hugs it while the ball rolls in behind him. At the end the winner keeps the ball up with his head and the slipper comes
back from the sky onto the loser; a draw has both juggling. Alone, the other side is a rival of the piece, with its points
in `s.rival`.

`bash kit.sh check beach_penalty`: GREEN. Frame time about 0.5 ms.

## What I changed in this pass

The card asks that a keeper who reads well saves about half. Measured with the bot keeper, he saved only 15% of the kicks:
he went on the shoulders, but too early and too low, so he was already lying in the sand when a soft ball arrived, and
under a hard one. Two changes:

- A keeper who dives before the kick now dives higher for a harder shot (the charge ring showed how hard).
- The bot keeper times his dive from the ring, waiting longer for a soft ball, with a few ticks of human error, and still
  only guesses one kick in five.

In 40 bot matches after the change the keeper saves 117 of 282 kicks on target (41%); without his guesses he would be
close to half. A player who presses buttons at random still wins 5 of 40 against the bot, with 2 draws.

## Against BAR.md, honestly

1. Readable: yes in the first second: a ball, a kicker behind it, a keeper between two slippers.
2. Announced: the ring shows the power, the shoulders show the side 13 ticks before the kick, the golden ball shows the
   double kick.
3. One thing at a time: the ball and the kicker, then the keeper. Yes.
4. Weight: the ball is squeezed on the foot for a few ticks, sand jumps, then it goes. The save holds the ball in the
   gloves; a goal thumps the wall or a drum.
5. Motion: the run-up has five steps, the planted foot and a follow-through; the keeper crouches, flies and ploughs.
6. Shadows: the fighters, the ball and the flying slipper have them; dives leave furrows.
7. Late parts: the slipper flies after the foot. Hair is the kit's.
8. Silhouettes: kicker, keeper, ball and slippers read.
9. City: it plays on the kit's Rio background (the arches, the tram, the drummers); the piece adds the sand street and
   the slippers for a goal.
10. No plain shapes: the ball has panels and spins, the slippers have straps.
11. The end is bigger than the beginning: the golden ball for the last two kicks, then the juggling winner and the slipper
    from the sky.
12. The moment to show a friend: 23.3 to 24.7 s, the slipper flies higher than the ball and the keeper hugs it.

## The shared drawings (props_beach)

Now drawn with the kit's beach drawings through `Kit.Art.put`; only drawing code changed, no rule, size or time:

- `_leather` (used by `_ball`, the save in the gloves and the juggling at the end): `ball`, as wide as the old ball with
  its ink, turned by the ball's own angle so it is seen to spin; the squash on the foot stays in screen axes. The golden
  ball is the same drawing tinted gold.
- The goal posts in `draw`: `slipper_1` (left) and `slipper_2` (right), standing in the sand on the goal line.
- `_slipper`: `slipper_flying`, turned around its middle: a post knocked up by the ball while it is in the air, the
  slipper that leaves the kicker's foot (its ghosts are the same drawing, see-through), the one the keeper hugs and the
  one that falls on the loser at the end.
- Still by code: the power ring, the shadows, the white trail of a hard ball, the furrows, the dust and the hearts.
- A post that lands after the ball knocked it stands straight back in its sand at once (the state keeps no landing time,
  so there is no wobble). The kicker's flying slipper was green, now it has the same colours as the posts.

## Weak points

- In the film the bot match ends in a draw (500 to 500), so the ending shows both players juggling instead of a winner and
  a loser. Draws are common: between 2 and 8 in each run of 30 to 40 bot matches.
- The keeper is drawn smaller (he is further away), so his dive is less clear than the kick.
- The kicker who goes first wins a little more often in bot matches (22 to 16 in 40).
- I looked at two films (two players, before and after the change) and the contact sheets; I did not play it with a keyboard.

## Next

A tie-break kick when the score is level, and a bigger, clearer keeper.

## Repairs (nice to have)

- The slowest match is now under 30 s (`piece.gd` 18 and 21, storyboard line 5): `AUTO` 78 to 74 (the kick goes by itself after 1.2 s) and `RESULT` 48 to 36 (0.6 s to see the goal or save before the change). Whistle of the end, every kicker holding the button to the end (slipper kick, the slowest): 32.0 s before, 29.87 s after; tapping nothing: 29.07 to 26.93 s; the piece's bots, 30 matches: 24.4 to 27.5 s before, 22.8 to 25.7 s after. Slipper kicks of the bots unchanged (29 of 240).

## Repairs (round 2)

- The slipper goal (held past full power, the keeper hugs the slipper while the ball trickles in) now counts half: 50, or
  100 with the golden ball (`piece.gd` `_add`, lines 65 and 66). The keeper is unchanged: making him dive for it does not
  help, a dive takes him away from the slow middle ball (with him always diving, 720 of 800 such kicks still went in).
  200 solo matches each, player 0 kicking by one rule and the piece's bot keeping for him, the rival as before:
  always holds to the end, before 136,600 points (96,900 from his own kicks, 775 goals of 800), after 88,150 (48,450 from his
  kicks); lets go near full power (held 52 of 56), 111,100 (74,400 from his kicks, 598 goals of 800) before and after.
  Honestly: the holder still wins about as often (149 of 200 against 135), because his trickles are never saved and so
  give the rival no points; his lead over the rival is now about the same as the other kicker's (41,600 against 40,700).
- Side effect in the film: the bot's last kick is a slipper goal, so the match now ends 500 to 400 and shows a winner and
  the slipper falling on the loser, instead of a draw.

## Second pass

A player would say: **"The kicker stands in front of the goal just when I must look."**

| line | before | after |
|---|---|---|
| 1 clear | 1 (0-1.5 s) | 2 (0 s) |
| 2 announced | 1 (1.0 s, kicker covers the keeper) | 1 (1.0 s) |
| 4 weight | 1 (1.9 s, 14.3 s, nothing to hit) | 1, then 2 (1.3 s, 8.3 s) |
| 10 real things | 1 (0 s, knotted legs) | 2 (0 s) |
| 11 the end | 1 (27-28.5 s) | 2 (27.5-29.4 s) |
| **total** | **5** | **8, then 9** |

Three changes:

1. **The goal moved to the right.** The kicker comes from the left and no longer covers the keeper or the ball. The knees of the keeper bend outwards now, instead of crossing.
2. **Something to hit.** A fishing net on two bamboo poles. A goal stops the game for a moment, pulls the net and drops into it, and the keeper sits down with his gloves on his head. A miss close to the goal hits the pole and comes back.
3. **A bigger end.** After the first flip-flop on his head, 22 more bury the loser.

The marks were given by a fresh agent (Claude) that had not worked on the piece. It got the old and the new film under neutral letters, without being told which was which. It saw pictures only: nobody has listened to the sound or played with a keyboard. After the first look (8) the kick got its own flash and stop, and misses that hit the pole; the same judge, who now knew the older films, gave 9. It also saw the ball go through the gloves of a diving keeper and still count as a goal. That is repaired: close to the line, a touch is a save. Nobody has marked the piece again since.

Checked in 60 games of two automatic players: 204 goals, 225 saves, 51 misses. Before: 240, 176 and 64. So the keeper is a little stronger now; `13.0` in `_flight` and `20.0` in `_arrive` are the two numbers to turn.

Tried and thrown away: a straight path of the ball. From the new spot it crossed the belly of the keeper without touching him, so it now swings wide first and passes low.

Still weak: the body of the kicker gives only a small hint of the side. The net adds some lines behind the keeper.

## Three and four

**Three: 6 kicks. Four: 8 kicks.** Everybody kicks twice and keeps twice, and the last kick of each one is with the golden ball. Whoever
has kicked goes to the goal, the keeper runs to the end of the line at the left, and the next one is already on his way to the ball.
In the line any button is a cheer, only for fun.

- **Whose turn is it?** An arrow in his colour over the kicker and the keeper at the start of each kick, and over everybody at the very
  beginning. Each one has gloves in his own colour.
- **The end.** The winner keeps the ball in the air with his head. The slipper comes home to each of the others, and all the slippers after it.
- **Fair.** The first to kick is another one in each game. **Wins by place**, games of the bot, a tie counts for all: three 9, 13, 9 in
  `check` and 39, 32, 26 in 80 others; four 7, 10, 10, 5 in `check` and 29, 29, 24, 18 in 80 others.
- **Length.** 22 s with three, 29.3 s with four. The longest wait in the line, with four, is two kicks, about 6 s.
- **One and two did not change.** Twelve games each with one and with two, compared tick by tick with the piece of the second pass:
  identical.

This branch stands on `piece/beach_penalty-second-pass` (the net and the poles). If that one is merged first, only the part for three and
four is left here.

Weak points: at the left edge the line of two is close together, and the last one is half behind the next. With four the heaps of slippers
touch. With so few kicks a tie for the first place is common. Watched on film, not played by hand.
