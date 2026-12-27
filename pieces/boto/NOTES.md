# The Boto (boss, Santos)

Made by Claude (AI).

The pink river dolphin who comes out of the water as a charming man, on the wet quay of Santos at night. He wears a white
linen suit with tails, a red flower, a bow tie, two-tone shoes and a straw hat with a red band, and carries a bamboo cane.
His head stays the head of the river dolphin: a round pink melon, a long thin beak, a small eye under a lazy lid and a polite
smile. He is drawn entirely by code (there is no shared boss drawing for him in `art/bosses`), from the folklore alone.

He fights as he dances and keeps one polite step away. Attacks, each told by the body first:

- **cane** (jump): he crouches and draws the cane far behind him, low, for 24 ticks; it sweeps a half circle at the ankles.
- **bow** (guard): hand on the heart, up on his toes, leaning back for 30 ticks; then a deep bow that is a head butt. He stays bent
  for a second with the hat sliding loose on his head.
- **hat** (guard, or punch the hat): his free hand claps on top of his head (he is hiding something), the other throws the hat in a
  flat curve that comes back to his hand.
- **dance** (guard): a dip, then he glides past you with one full turn, lands with his back to you and kicks backward with the heel.
- **splash** (phase 2, step away): he dives head first into a puddle; his hat sails over the street like a fin to the puddle under
  you, it bubbles, and he bursts out of it spinning.
- **river** (phase 3, step away): he leaps and turns into the dolphin in the same arc, jumps across the street from puddle to puddle
  in four arcs wearing the hat (each landing is marked 34 ticks before), then leaps out a man again.

**Weakness: the hat.** It comes off with an air kick to the head, with any blow while he is bent in his bow, or with a blow on the
thrown hat. It flies away and bounces; he slaps both hands on top of his head, looks down, blushes, puffs of mist leak through his
fingers, and he shuffles knees together to the hat, bends and plops it on. Until it is back every blow counts double. A kick sends
the hat on the floor further away.

**Phases.** At two thirds a thunder flash over the port, rain starts and new puddles keep appearing; he spins, taps the cane and
snaps his fingers: the waltz becomes a samba, he chains two attacks in a row, and the splash arrives. At one third thunder again,
a spin with open arms, the river, and a smooth gliding step.

**Entrance** (0 to 2.3 s): a dolphin leaps over the quay wall from the sea wearing the hat, and becomes the man in the same arc;
he lands in a puddle, the hat spins down a moment later onto his head, he settles it and bows.
**Defeat**: he staggers, the suit falls empty in a heap and the hat lands on top; something wriggles under the jacket, a small pink
dolphin slides out over the wet ground leaving a shine, stops, lifts and waves its tail, and slides off.

`bash kit.sh check boto`: GREEN. The simple bot wins 15 of 24 alone (62 %) and 15 of 24 in pairs (62 %). Frame time about 0.7 ms.
Six films were made, looked at in contact sheets, closeups and full-size frames, and fixed between them.

## Against BAR.md, honestly (seconds of the final film, two bots)

1. Readable: yes. The entrance shows a dolphin becoming a man in a hat (0.5 to 1.0 s); the first hat knocked off (4.1 s) shows the
   weakness without a word: hat on the floor, hands on the head, he walks to get it.
2. Announced: every attack begins in the body 30 to 52 ticks before the blow (bow at 3.1 s, dance 8.2 s, cane 10.4 s, hat 12.6 s,
   splash 21.4 s, river 35.3 s) and has its red area.
3. One thing at a time: mostly. In two players both heroes stand on him, and the three bodies make one knot.
4. Weight: every hit freezes him, his warnings and the fist for 3 ticks (5 when the hat goes), flashes him white and leans him
   away; the kit plays the hit sound on that tick. Yes.
5. Motion: poses blend over 9 ticks, wind-ups ease in and blows ease out with overshoot. Weak spot: when he turns round he is
   squashed thin for a few frames (the facing passes through zero).
6. Shadows and splashes: he, the hat, the thrown hat and the dolphin have shadows; his steps raise splash rings on the wet
   quay; dives, landings and the hat's bounces splash. Yes.
7. Late parts: the coat tails and the hat's tilt are two springs that follow the body; in the entrance the hat lands about
   0.4 s after him (1.4 s). Yes, but the hat's lag is small on screen.
8. Silhouette: the hat, the long beak and the tails read in black. The limbs are rounded tubes, like the kit's stand-in fighters.
9. City: the wet quay of Santos at night; the puddles take the teal of the water, the purple of the storm and the orange of the
   lamps, and phase 2 brings the rain and thunder of the background's sky.
10. No plain shapes: the hat has a woven crown, a band and frayed straws, the cane has nodes, the puddles a lit rim and
   reflections. The puddles are still ellipses.
11. The end is bigger than the beginning: phase 3 turns him into the dolphin over the whole street; the defeat is an empty suit and
   a dolphin waving goodbye.
12. The moment to show a friend: 3.9 to 4.3 s, the punch on his bowed head, the hat flying off and both hands slapping on top of
   his head. A close second: the dolphin waving its tail beside the empty suit, 62 to 63 s.

## Weak points

- The in-between frames of the change (about 10 ticks) show him stretched like a diver: a white body with the beak, a flower and one
  arm. A ring of spray covers it, but it is crude next to the dolphin and the man.
- The simple bot nearly always punishes the bow, so in the film the hat comes off often (five times); a real player would have to
  learn it. The bow may be too generous; it could be rarer in phase 3.
- When he turns round he gets thin for a few frames.
- The blowhole is tiny and mostly hidden by his hands; the mist puffs say more than the hole.
- Rain lines are faint and the thunder flash (16 ticks) is easy to miss at 3 pictures a second.
- The sounds were made by numbers and nobody has listened to them yet. Nobody played it with a keyboard.

## Next

A turn that rotates the body instead of squashing it, a better middle drawing for the change, a bigger mist cloud from the
blowhole, and a rarer bow in phase 3.

## Poses for the artist

- **intro**: a dolphin leaps over the quay wall and becomes the man in the same arc, lands, the hat spins down late, he settles it and bows, 138 ticks
- **idle**: dances on the spot, weight from foot to foot, cane tapping; waltz in phase 1, samba (a bounce on every step, hand up) in 2, glide in 3, loop
- **walk**: the same dance step travelling, about 30 ticks a step; he backs away politely when too close
- **cane**: crouches 24 ticks with the cane drawn far behind, low; sweeps a half circle at the ankles in 8; recovers 26
- **bow**: hand on the heart, up on the toes, leaning back 30 ticks; a deep bow forward in 6; stays bent 60 with the hat sliding; straightens 20
- **hat**: free hand claps on top of the head; the other lifts the hat, winds it back 16 and throws; waits with a hand on the head; catches it at 100, puts it on, 118
- **dance**: dips 8, glides past with one full turn in 22, lands with his back to you, heel kick backward at 34 to 40, 70 ticks
- **splash**: hops, dives head first into a puddle (12 ticks), gone 28 while the hat sails like a fin; bursts up spinning at 52, lands at 82, 96
- **river**: crouches, leaps and becomes the dolphin in one arc (26 ticks); four arcs of 30 ticks across the street; leaps out a man, 196
- **bare**: hat knocked off: both hands slap on top of the head, looks down, blushes, mist puffs through the fingers; shuffles knees together to the hat
- **pick**: bends for the hat 14 ticks, plops it on with a little tilt, 36
- **phase**: one spin, cane tap, finger snap, arms open in a flourish, 64 ticks
- **hurt**: freezes 3 ticks, leans away, the coat tails and the hat swing late
- **dolphin**: pink river dolphin: big round melon, long beak, wide flipper, low ridge, flukes; wears the straw hat
- **defeat**: staggers 24, the suit falls empty in a heap with the hat on top, a dolphin wriggles out, slides away, waves its tail, slides off, 250

## Third round of repairs (cards/repairs_3.md)

1. Knocking the hat off during the dance also ends its blow. *Proof:* 20 of 20 (before, the blow stayed alive 20 of 20 times).
2. With no room behind the hero he now glides there backwards, so that his heel points at the hero and at the red floor. *Proof:* 99 dances of the bot fights, 0 kicks to the wrong side (before 17).
3. After 5 seconds without his hat, a trickle of water brings it to his feet and it can no longer be kicked away. *Proof:* a hat always kept out of his reach: he has it back after 316 ticks (before: never in 3000).
4. When he turns he never gets thinner than half (the note of `cuca`).

The bot wins 15 and 15 of 24, as before. Weak point: the trickle is made of the small step ripples only; it could be a real little wave.
`check` GREEN, film looked at (one picture every 3 seconds). Not played by hand, sounds not listened to.
