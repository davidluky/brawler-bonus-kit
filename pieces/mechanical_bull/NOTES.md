# Mechanical bull (party game for two, Porto Alegre)

Made by Claude (AI).

Two iron bulls stand on two blue mattresses on the riverside of Porto Alegre at sunset, and one old motor between them drives
both: a little iron box with a brick chimney (like the old power station behind it), a flywheel, a dial with one colour for
each side, the round bell on its side and a gourd of mate on the warm lid. The riders are gauchos seen from the front: flat
hat with a chin strap, scarf, wide trousers, boots with spurs, a big moustache.

LEFT / RIGHT lean. PUNCH raises the hat in the free hand (twice the points while it is up, and the turns throw 35 % harder);
PUNCH again, or GUARD, puts both hands back on the rope. Before every turn the bull swings its head and neck to one side, the
eyes turn, the neck folds and steam comes out of the nose toward that side, for 38 ticks on a calm bull and 22 on a mad one.
The turn itself is 3 ticks of stillness with a white flash on the head, then the whip.

- Lean toward the head when the whip comes: almost nothing moves you, a yellow spark runs along the shaft to the other bull,
  the dial needle swings over and the other bull's eyes go red. That is the shared motor: yours calms, the other goes mad.
- No lean: you are thrown toward the other side. The wrong lean: thrown much harder, and the motor swings back to you.
- Lean too long and your own weight carries you over: past half balance a rider slides by himself.

The slide is the laugh: once past the edge the rider tilts slowly toward flat, chin up, eyes closed, smiling, one hand on the
hip, while a slide whistle goes down and his own bull rolls its eyes up at him. Leaning back saves him, slowly. At full tilt
he lets go: 4 ticks frozen with a white flash, an arc through the air, and he lands on his back on the mattress. The
mattress answers: it sinks under him (a dark crater), throws him back up about 48 px, catches him, throws him 16 px, and
puffs air out at the sides. His hat lands last, a second later.

Rounds: best of three, the last one on the bull wins the round. Each round is at most 9.7 s (1 s of mounting, 6.3 s of
riding at most, 2 to 2.3 s for the fall). At the bell, if both are still on, the one with fewer riding points (the hat in
the air counts double) slides off anyway, very slowly and with great dignity. The motor gets stronger every second of a
round, so most rounds end with a fall before the bell. Each round won tips the motor a little toward the leader's bull.
It ends at two wins or after three rounds. The end shows the result with bodies: the champion climbs back if needed, stands
up on the back of his bull with both arms up and the hat waving, confetti in his colour; the other lies on the mattress with
his legs in the air and stars over his head, and his own bull turns its head to look down at him and snorts.

Points: 1000 for each round won; on the bull 1 point every 4 ticks, 2 with the hat up, so the time on the bull breaks a tie.
Alone, the second bull is ridden by a rival of the piece (reaction time, misses and wrong leans drawn with `rand_int` inside
`tick`), with its points in `s.rival`. `bot(p)` plays either side from a character drawn at the start (`s.char`, never the
seat): it reads the neck after 5 to 23 ticks, misses about one turn in six, leans the wrong way about one in sixteen, corrects
a slide late, and raises the hat early in a round and puts it down when its bull goes mad.

Measured with the bots (100 games each, two players): bot against bot 54 to 45; a slow, careless player (reacts after 12 to
30 ticks, misses 35 %, wrong 15 %) wins 15 %; a quick player (3 to 9 ticks, misses 6 %) wins 80 %; doing nothing wins about 10 %.
Seats: 193 to 207 over 400 games of the bot against itself.

`bash kit.sh check mechanical_bull`: GREEN. Frame time about 1.1 ms. A match lasts 20.5 to 31.7 s with the ending.

## Against BAR.md, honestly (seconds of the last film, two bots)

1. Readable in two seconds: yes. 0 to 1 s: two riders on two bulls, a triangle in each colour, the round number. The first
   neck swing is at about 2 s; the rule (lean where the head goes) is guessed fastest by watching the steam. Nothing on
   screen says what PUNCH does; the hat going up is found by pressing.
2. Announced: every turn has 22 to 38 ticks of head, neck and steam, then 3 ticks of stillness (2.0 s, 5.6 s). The fall is
   announced by the slow slide (16.8 to 17.9 s).
3. One thing at a time: mostly yes; the two bulls can turn at the same time, but each rider only watches his own.
4. Weight: the turn stops 3 ticks with a flash, then whips and bucks with dust at the pedestal; the throw stops 4 ticks with
   a white flash; the landing holds 5 ticks, then the mattress sinks and bounces him. The good lean has only a spark and a grin.
5. Motion: springs everywhere (roll, sideways jerk, buck, neck); nothing changes pose in one frame except the hat going from
   the head to the hand.
6. Floor: shadows under pedestals, mattresses, the motor, the flying rider, the hat and the lying body; the mattress sinks.
7. Late parts: the rider's body is a chain (hip at once, back later, neck later still, the free arm and hat last), and the
   scarf ends, the pad fringe, the bull's forelock and the falling hat all follow late.
8. Silhouettes: the bull reads by its horns and head; the rider by hat and moustache. The legs of the rider (grey trousers)
   melt into the dark bull, and the faces are about 34 px.
9. City: the riverside of the Guaiba with the old power station, a brick chimney on the motor, mate on the lid, gaucho
   hats with chin straps, wide trousers and spurs.
10. No plain shapes: the bull has a blaze, nose ring, folds, collar, bolts and a leather pad with fringe; the motor has
    rivets, dial, flywheel and bricks. The pedestal is still a simple iron drum.
11. The end is bigger: the champion stands on his bull in confetti while the loser lies under the head of his own bull.
12. The moment to show a friend: 16.8 to 18.6 s, the teal rider's slow dignified slide to flat while his bull watches,
    the drop, and the mattress throwing him back up.

## Weak points

- The faces carry the joke of the slide (eyes shut, smile) but are small; at the size of the game the hand on the hip and
  the slow tilt carry more of it than the face.
- When the rider is off, the top of the bull (pad and rope seen from the front) reads a little like a bun.
- The rider's legs are drawn over the flanks and partly hidden by the horns: from the front the straddle is not very clear.
- A wrong lean and no lean look the same until the throw; only the jolt of the face differs.
- The motor's dial and the spark along the shaft explain the shared motor, but they are small and in the middle; a player
  watching his own bull will feel it more than see it.
- The check's single game of one player against the rival is close (the bot wins little in that seed); over 100 games the
  bot and the rival are about even.
- I looked at the films, contact sheets and frame crops; I did not play it with a keyboard and did not listen to the sounds.

## Next

A clearer straddle (boots in front of the flanks, knees gripping), a bigger face in the slide, a small crowd behind the
rail that leans with the sliding rider, and a third pose for the riderless bull's back.

## Third round of repairs (cards/repairs_3.md)

1. Level at the bell: the bell rings, both bulls go wild and give one more turn, hard on whoever does not answer it. If nobody falls within 28 ticks, the one who answered fewer turns of the round slides off. *Proof:* 40 games of two who never lift the hat: 19 and 21 champions, no draw (also no draw with the plain bot, nor with nobody pressing).
2. No slide of the last round is carried into the end. *Proof:* 120 games, the champion never slid down.

The ending is 10 ticks shorter to make room: the longest of those games lasted 32.7 s.
Weak points: the wild part is short, so it often ends with the slide and not with a throw. I first tried two seconds of it before the bell, but then a rider who presses nothing could win a level round by luck. Alone against the rival, somebody who presses nothing still wins about one round in four (36 of 149), as before.
`check` GREEN, film looked at before the last change of numbers. Not played by hand, sounds not listened to.
