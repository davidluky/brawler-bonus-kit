# Footvolley (party game for two, Fortaleza)

Made by Claude (AI).

A sand court on the sea front of Fortaleza at sunset: a net, a ball and no hands. Kick drives the ball long, jump heads
it short and fast, guard takes it on the chest and lifts it high; punch is a dive (the hands are not allowed) that
reaches far and ends with a mouthful of sand. The held direction aims. A ring on the sand always shows where the ball
will fall, in the colour of the side it is coming to. Each touch holds the ball still for a few ticks, flattens it and
throws sand, and every arc is a little faster than the last.

Points: one coconut for each ball that lands on the other side (100 on the stage), three after a rally of six touches,
when the ball catches fire in gold (300). From 19 s every ball is golden. At 24 s the last point speeds up, and if
nobody drops it for four seconds the ball gives up by itself with a bang. The loser of a point digs a crater with a late
dive, gets up with a mask of sand and spits it out, and the caramel dog barks. At the end the winner juggles the ball
under confetti and the loser is planted head down in the sand, legs waving. Alone, the other side is a rival of the
piece with its points in `s.rival`.

`bash kit.sh check footvolley`: GREEN. Frame time about 0.7 ms.
In 30 bot matches of my own (bot on both sides): 13 to 15 with 2 draws, about four points a side per match. Alone, the
rival plays the same and wins about half.

## Against BAR.md, honestly

1. Readable: yes, from 0.7 s: a ball, a net, a ring on the sand where it will land. What each button does is learnt by
   trying.
2. Announced: the landing ring is there for every ball; the golden ball glows before it is worth three.
3. One thing at a time: the ball is the brightest thing, with its ring. Yes.
4. Weight: yes. Each touch holds the ball about 4 ticks with a flash and a flattened ball, then it leaves spinning
   (closeup at 0.6 s).
5. Motion: the dive winds up, flies, slides and settles (7.0 to 7.4 s). The kit's kick and jump poses are used as they are.
6. Shadows: ball, fighters and dog have them; sand jumps on each touch and each landing.
7. Late parts: hair ends and the sand mask trail the body; the net shakes after a touch.
8. Silhouettes: ball, net, palms and dog read; the fighters are the kit's.
9. City: it plays on the kit's Fortaleza sea front; what the piece adds is the sand court, green coconuts as the score
   and the caramel street dog, in the sunset colours of the background.
10. No plain shapes: the ball (shared drawing) spins, the coconuts are the shared drawing. The court lines are plain lines.
11. The end is bigger than the beginning: golden balls from 19 s, the last point speeds up, confetti and a juggling winner.
12. The moment to show a friend: 7.0 s, the late dive that ends face down in the sand with the golden ball beside it.

## Shared drawings

From `art/props/beach/`, through `Kit.Art.put`; only the drawing changed, no rule, time or size:

- `ball`: the ball in play and the one the winner juggles (`_ball`). It keeps the spin, the flattening of each touch along its
  way, the trail, the glow and the shadow drawn by code. There is no golden ball drawing: the golden ball is the same drawing
  tinted gold.
- `coconut`: the coconuts of the score behind the court (`_nuts`). They used to have a stem in the colour of the player; the
  drawing has its own stem, so a small ribbon in that colour is tied on it by code.
- The net stays by code.

## Weak points

- A player who presses buttons at random almost never returns the ball: in 30 matches against the bot it never won
  (about 40 points against 790). A real child walks to the ring and does better, but the game asks for that first step.
- Matches are short in points: about four a side in 24 s, because rallies are long. The score can stay close until the end.
- With one player, the rival uses the same brain as the bot, so the solo film looks like the two-player film.
- The court lines are plain lines; the far half of the court is quite empty.
- I looked at two films (two players and one player), the contact sheets and closeups; I did not play it with a keyboard.

## Next

A little help for new players (a short pull of the fighter toward the ring), and a few more points per match.

## Repairs (nice to have)

- The server kicks only once he stands at his spot behind the ball (`piece.gd` 154): the serve waits until the walk there is over (the 26 and 48 tick rules stay). Distance of the server from his spot when the serve leaves, 30 matches: bots, more than 20 px in 55 of 114 serves (farthest 51 px) before, 0 of 111 (farthest 5 px) after; a point lost at the net, the player then pressing KICK at once, farthest 148 px before, 4 px after. Longest serve wait 48 ticks before, 67 (bots) and 88 (from the net) after.

## Repairs (round 2)

- A ball played close to the net no longer climbs out of the picture (`piece.gd` `_send`, after the "none that ends in the net"
  loop, lines 265 to 282). When that loop would send it higher than the top of the picture, the arc is drawn again so it
  rises only to the roof (all of the ball in the picture), skims the tape and drops shorter, as late as the other player
  needs to get there. Highest point, ball played from 100 px high, before / after:
  kick 3 px before the net 2351 / 392, 8 px 965 / 392, 15 px 584 / 392, 30 px 363 / 363;
  chest 3 px 1604 / 392, 8 px 668 / 392, 15 px 440 / 392, 30 px 361 / 361. The top of the ball on the screen is now at
  y = 10 or lower in all eight (worst of 50 seeds: 5), before it was as high as y = -1949.
- Why shorter and not deeper, as the card also offers: with a straight flight over the ground, the height of the arc is set
  by how far the ball is from the net compared with how far it lands, so a deeper landing only makes it climb higher. Later
  it does land, when the other player needs the time. In 100 bot matches the case never comes up (25 touches closer than
  40 px, the highest of them 318 px, before and after), so the bot's play and film are unchanged.

## Three and four

**Three: the winner stays.** Whoever drops the ball leaps out, the third one leaps in and serves. The one who waits sits on the sand behind
the net, follows the ball with his eyes and counts his points on his fingers; any button makes him jump up and shout. With somebody
waiting the rallies speed up sooner (each touch 10 % faster, with two 3.5 %), so in 60 games nobody waited longer than 9.8 s
(median of the longest wait of a game: 7.9 s), with 3 to 6 changes.

**Four: two against two.** One partner near the net, one at the back. The ball goes to the partner who did not play last, so
everybody plays: the ring where it falls has his colour and a big arrow stands over his head. His partner may help. Both get the
points. The rings under the feet say who belongs together: yellow and white. One row of coconuts for each side, with two ribbons.

- **The end.** The best ones juggle (two winners: both), the others are planted head down, each in a place of his own.
- **Wins by place**, games of the bot, a tie counts for all. In `check` (24 games): three 10, 10, 7; four 17, 14, 9, 12 (partners win
  together). In other games: three, 320 games, 120, 130, 117; four, 80 games, 47, 50, 41, 38.
- **One and two did not change.** `check` before and after: 29.3 s, bot 300, standing still 0. Twelve games each with one and with two,
  bots and random buttons, compared tick by tick with the old piece (places, chance, points, sounds): identical.

Weak points: with three, whoever starts on the sand wins less often (82 of 320, the other two about 115 and 157 with ties): he has one turn less. Who
that is changes with each game. With four, a partner at the net can stand in front of the other for a moment. The bots were watched
on film; nobody has played it by hand.
