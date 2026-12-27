# Arm wrestling (party game for two, Santos)

Made by Claude (AI).

Two dockers arm wrestle on a barrel at the port of Santos, with a storm coming over the cranes and the containers. PUNCH is a
heave (each press one heave), GUARD holds, no button breathes. Strength is the colour of the arm: full red when rested, purple
when spent, with the tongue out and steam. A heave shows itself first: the shoulder dips back for 7 ticks, then the whole body
goes in and the barrel creaks and tilts. Against a hold it stops dead with sparks at the fists and the pusher pays; against a
breath the arm goes over. A spent arm gives half a second in which anything moves it. Mashing empties the arm: a heave is only as strong as the breath behind it.

After 5 seconds of a round both arms tire: every heave weighs more and the lean pulls by itself, so a tie cannot last. The
card says eight seconds; this piece uses five. A slam is 6 ticks of stillness, a white flash, a
new crack in the barrel, and the loser turns over it with the legs in the air, still kicking. At the third slam lightning
strikes and the barrel bursts into staves. The winner flexes; the loser sits with the hoop of the barrel round the neck,
seeing stars.

Points: all three rounds are always played, worth 500, 500 and 800, and 300 more for bringing your arm back from the edge.
Alone, the other docker is a rival of the piece, with its points in `s.rival`.

`bash kit.sh check arm_wrestling`: GREEN. Frame time about 0.5 ms. A match lasts about 31 s with the ending (the kit allows
20 to 30 plus 3 of ending).

## Against BAR.md, honestly

1. Readable: yes from the first frame: two bodies, one barrel, clasped hands.
2. Announced: every heave has its 7 ticks of the shoulder going back; the arm turns purple before it gives.
3. One thing at a time: yes, there is only the arm.
4. Weight: good at the slam (stillness, flash, crack, the body over the barrel). The heave itself is a lean and a creak.
5. Motion: shoulders and faces shake with effort; the loser's legs kick in the air.
6. Shadows: fighters and barrel have them; the staves at the end too.
7. Late parts: the headbands trail.
8. Silhouettes: the two bodies are distinct in colour, but at the middle of the table the arms and fists make one shape.
9. City: the cranes, the container ships and the hill of the port of Santos, a gull on the containers, a storm sky.
10. No plain shapes: the barrel is drawn with staves and hoops; the cracks are simple zigzags.
11. The end is bigger than the beginning: the third slam brings lightning and the barrel bursts.
12. The moment to show a friend: the loser upside down over the barrel, legs kicking.

## Weak points

- The faces are small at this size, so the effort reads more from the shaking bodies than from the faces.
- The three rounds look alike until the third slam; only the cracks in the barrel grow between them.
- The colour of the arm is the only strength bar. It is clear at the ends (red and purple) and harder to read in between.
- I looked at the films and contact sheets; I did not play it with a keyboard and did not listen to the sounds.

## Next

Bigger faces in a closer camera at the slam, sweat and a vein on the arm in the last seconds of a round, and a crowd of dock
workers that leans with the arm.

## Repairs (round 2)

- `champion()` reads `s.wins`: two falls out of three win. A last fall won by the one who has already lost the match pays at most 100 less
  than the champion has, so the points on the screen agree. Proof (script outside the repository): that exact match forced, 500 + 500 against
  800 + 300 from the edge: before, 1000 to 1100 and the one with one fall flexed; after, 1000 to 900, the one with two falls flexes and the
  other sits with the hoop. 60 bot matches with two players and 60 alone: champion by falls has more points in 60 of 60 (before also 60, the
  case is rare). Filmed the forced match with a temporary copy of the piece, not committed.

## Shared drawings (props_beach and props_south)

- `_barrel`: the barrel is now `barrel` from `art/props/south`, stretched 1.55 times in width only, so it keeps the width of the
  old barrel. At height 1 the middle of its lid sits at `-TOP`, so the elbows still rest on the lid. It still tilts with the arm.
- `_gull`: the gull on the bollard is now `gull` from `art/props/beach` (it looks to the left already), at 0.68 of its size; a peck
  is a small nod forward with the transform.
- Still by code: the cracks that count the slams, the chalk marks of the rounds won, the sparks and the shadows; the flying gull
  (there is no drawing of a gull in flight), now in the colours of the drawing, with a far wing and a dark tail tip; the staves
  of the burst at the third slam and the hoop round the loser's neck, now in the wood and iron colours of the drawing.
- `barrel_broken` is not used: it is a heap of staves, and the ending has the staves flying apart and the loser sitting where the
  barrel was. A heap there would cover the loser and change the moment.
- Check after the change: GREEN, the bot scores 1800 (1800 before), frame time about 0.5 ms.

## Repairs (nice to have)

- Equal and both resting, player 1 always won (`piece.gd` 187): with equal breath the first nudge of the tired lean now goes to a side drawn with `rand_int`; unequal breath decides as before. Proof, 20 matches of two idle players: rounds won 60 and 0 before (3-0 in all 20), 39 and 21 now (3-0: 7, 2-1: 6, 1-2: 6, 0-3: 1); over 200 matches 312 and 288.

## Three and four

**Three: three rounds, each time another pair**, everybody wrestles twice. **Four: a small tournament**, two first rounds and then the two
winners. The marks stay 500, 500 and 800, and 300 for who came back from the edge.

**Whoever waits has something to do.** He stands behind the barrel. Left and right choose a side, any other button is a **shout**, at most
one every three quarters of a second, and a shout gives that wrestler a small breath. Who stood on the winning side gets 100. So with four
the two who are out after their round still play in the last one.

- **The end.** The winner flexes, the loser sits in the hoop. With three the best one may not be in the last round; then he walks to the
  middle, where the barrel was, and both others sit. As with two, a last prize never passes who has won two rounds.
- **Chalk marks** on the barrel: one for each round, in the colour of its winner.
- **Shorter rounds** for three and four: the arms tire after 3.9 s in place of 5. The whole takes 29 to 30 s.
- **Fair.** Places turn with each game. **Wins by place**, games of the bot: three 6, 13, 5 in `check` and 28, 23, 29 in 80 others;
  four 1, 9, 8, 6 in `check` and 29, 16, 16, 19 in 80 others (104 games together: 30, 25, 24, 25).
- **One and two did not change.** Twelve games each with one and with two, compared tick by tick with the old piece: identical.

Weak points: with four, who loses the first round only shouts from then on, up to 20 s: that is the tournament of the card. In the middle
round of three nobody can win more than 500, so the last round weighs more. The bots shout without thinking. Watched on film, not played by
hand.
