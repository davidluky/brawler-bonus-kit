# repairs_3: what the reading of December 24 and 25 found

**Kind** repairs. **Guide** [AGENTS.md](../AGENTS.md). **Start** with the items marked (needed).

**The idea.** The same as [repairs](repairs.md): good pieces, small things. The first round of repairs was exactly right, with proof for every item. Do these the same way.

**How to work.** One piece, one small pull request, from a new branch of `kit/main` (`git fetch kit` first). Every piece of this page is merged now. If two changes touch the same
piece, put them in one pull request.

**These were found by reading and by watching the films.** The line numbers are those of your last version. If the code proves an item wrong, say why in
`NOTES.md` and leave it.

**Proof, for every item.** `check` GREEN, the film looked at, and one line in `NOTES.md`.

---

## Pieces already merged

(`carnival_float` was here; it is joined and merged.)

**`weather_fortaleza_moon`**
1. **Two moons** (needed). The moon is tied to the street, once per panel. When the street scrolls, two moons stand in the sky at the same time, one at each
   edge (second 9.8 of the film). The moon is far away: draw **one**, in a fixed place of the screen, and let the road of light on the sea follow it.
   *Proof:* a film that walks along three panels, one moon in every frame.
2. The foam vanishes in one frame when the next wave comes between 300 and 329 ticks (`piece.gd` 87 and 401 to 407). Let the old foam finish.

**`weather_rio_rain`**
1. **The cloud** (needed). It is one flat white shape, cut hard by the top of the screen, and it hides part of the tram and of its wires. Put it **behind** the
   tram and the wires, give it a shaded belly and soft lumps like the small clouds of the backdrop, and make it smaller.
2. The splashes in front fall at y 492 to 534 (`piece.gd` 705), below the floor where the fighters stand (356 to 485). Each splash belongs on the floor, at the depth of its drop.
3. `_sky()` (212) is never called: use it or take it away.

**`weather_salvador_lanterns`**, a small one: in the light version the lanterns are lit from the start, but the match still sounds and they still shiver (`piece.gd` 74 and 145 to 147).

**`cuca`**
1. **Paper thin** (needed, and it came from our card, sorry). When she turns round, the width goes through zero and for one frame she is a sheet of paper. Never let it
   go under half: `maxf(absf(face), 0.5)`, and change the side in the middle. **The same in `curupira`, `saci`, `mula`, `iara` and any boss with a drawing that turns.**
2. When a blow interrupts `stir`, `_nearer` (572) drops to zero at once and she jumps 40 px. Let it fade in 8 ticks.
3. The second paw lands at tick 50 but the red floor already hurts at 46. Make them the same.

**`bonfire_jump`** (#107), a small one: `_panic` (`piece.gd` 301 to 310) promises to keep the jump pressed during the scare, but a press at k = 18 to 20 is forgotten before the scare ends. Keep it 11 ticks or more.

**`weather_curitiba`**, after your repair of the nuts, which is right: the branches at the top of the screen are flat green stars. Give them needles, a dark underside and two or three tones, like the araucarias of the backdrop.

**`conveyor`**, one sign: in `look.gd` 150 the sack leans to the wrong side since the new drawing. `var lean := -wob * 34.0 / 66.0`.

---

## Merged later on December 24

**`fish_market`** (#98)
1. (needed) The freeze of a blow can skip `s.t == TUNA_CALL` (153) and `s.t == TUNA_GO` (238): then the great tuna, the best moment of the stage, never comes. The clock waits too, as you did in the others. The party at `over + 14` (122) has the same risk.
2. (needed) Breaking a crate makes the other seller sad even while he is winding up (513 to 515): the throw is lost, and a crate can stay "ready" in the street for ever.
3. When both hit the same fish on the same tick, player 1 always gets it (433 to 456). Take turns.

**`clay_pot`** (#84)
1. (needed) `s.t == PLAY` (94) can be skipped by a freeze: no bell, no confetti, no party.
2. (needed) The knock on the head (319 to 327) does not ask whether the pot is coming towards the fighter, nor whether he has just hit it. Standing close, you can be knocked by your own blow.
3. On the same tick the last blow, worth 300 to 1500, always goes to player 1 (310 to 318), and so does the candy (433). Take turns.

**`mapinguari`** (#97)
1. (needed) If the blow that chokes him also takes the last of a third, the roar cancels the choking at once (513 to 517): the double damage is lost and the swallowed cone never comes back. Let the choking end first, as in `cuca`.
2. (needed) Any flying kick on the body chokes him while the belly is open, even from behind (505 to 507). Only the mouth counts.
3. While one player is frozen, `_cones_hit` stops but the other one's punch goes on and can miss the cone (158 to 161).
4. A choking by flying kick spits a cone that was never swallowed, and does not respect the limit of two (263 to 267).

**`marbles`** (#99)
1. (needed) The wall at y 172 is outside the ring of 170 (417 to 423, 321 to 324): a marble that leaves by the top or the bottom comes back in and passes through the others.
2. (needed) When both shooters touch the same marble in the same step, player 2 always gets it, and the big one is worth 300 (366 to 369). Take turns.
3. While they aim, the marbles still falling hang in the air for 3 seconds (152, 153, with 32 and 33).
4. The double last round is guessed with `s.t + 250` (202 and 547): there can be two of them, or none. Decide it once.

**`boto`** (#83)
1. (needed) Knocking the hat off during `dance` leaves the blow alive without its body (526): it hits a player with no warning.
2. (needed) Near the edge he lands on the other side and the back kick goes the wrong way, away from the player and from the red floor (334 to 336).
3. Kicking the hat along the floor again and again can keep him from attacking for ever, while he takes double damage (476 to 480). After 5 seconds he gets it back.

**`tapioca_flip`** (#85)
1. (needed) A freeze of 4 ticks can skip `s.t == PLAY` and the tock of every second (126 to 138).
2. The left side always starts 4 ticks before the right one (74). Draw lots, or start together.
3. A burnt one dropped on the counter or on the head is not eaten, so there is no penalty (257 to 261, 285 to 292). It pays to drop it. Close that door.

**`iara`** (#94)
1. (needed, the most important of this page) When she is stranded, the drawn body lies 93 to 148 px behind her point, but the box that takes the blows stays at her point (279 to 283, 341): a punch on the face you see misses. Move **only the drawing** so that the body lies on the box.

**`mula`** (#92)
1. The breath of fire has 37 ticks of drawing and its last frame stays on the screen from 79 to 92, when it no longer hurts (616). Let it fade.
2. Walking only in depth, she slides with her hooves still: the frame of the walk depends on `x` alone (656). Count the depth too.

**`laundry`** (#104)
1. (needed) `s.t == PLAY` can be skipped by a freeze (182 to 190): no bell, no cheer, and the ghost is not cleared.
2. (needed) A pair of socks can be lost: the pair is looked for only at the moment of the catch, among those already on the pile (374 to 379, 414, 415). If the second sock is caught while the first is still flying, there is no PAIR and no 250. Look for the pair when a sock lands.
3. When both reach the same piece, player 1 always takes it (334 to 351). The nearest one takes it; on a tie, take turns.

**`lobisomem`** (#106)
1. (needed) In the dark the card says he shrinks, does not attack and takes double. Now the shadow only stops the first ticks of an attack (203, 238, 279), and later he goes on attacking in the dark and takes plain damage (483). He looks 35 ticks ahead (200) for attacks of up to 110: look as far as the attack lasts, or let the shadow break it.

**`boi_bumba`** (#103)
1. (needed) After he turns round (214), a blow on the side that was the front a moment ago still opens the tangle (391). Ask for `b.t < flip` too.
2. When the charge begins close to the edge he is going to (beyond x 730, or before 230), he warns for 44 ticks, does not run, and shows his back for free (297). Choose the other side, or another attack.

**`mechanical_bull`** (#105)
1. (needed) Two players who never lift the hat draw every round at the bell, 380 to 380, and the match ends with no winner (276 to 279). Let the bull get wilder until one falls.
2. The champion can slide down again at the end, because `push` is not cleared for him (379 to 384, 416).

**`weather_santos_fog`** (#100)
1. **The fog has edges** (needed). In the film (second 9.8) it is a pile of flat grey bands with hard, straight borders, the ship is one grey wall across the whole picture, and the towers end in a straight cut.
   Fog has no border: many wide, faint, soft lumps that overlap, each layer a little lighter and slower than the one in front of it, and the far things fading **into** it from below. Look at how the lumps of the
   clouds of the backdrop are drawn. The ship needs a shape one can read: a bow, a few lights, a funnel.
2. The sound of the wave on the quay comes at a fixed tick (520), but on the screen the wave gets there at 430 or at 657, depending on the side of the ship (47, 114, 115 and 528 to 545). Tie the sound to the wave.

**`weather_porto_alegre_wind`** (#101)
1. **The clouds stop before the chimney** (needed). Each long cloud ends in a vertical cut and leaves an empty gap on both sides of the chimney, as if someone had cut a box out of the sky. The cloud has to pass **behind** it
   without a gap: cut it with the real outline of the chimney, or keep the clouds above and below it. And give them a shaded belly: now they are flat white blades.
2. In the light version only the first traveller is drawn, and it has long left the screen when the next one takes its place, in the middle of the picture (788 to 791, with 123 to 125 and 701). Take it away as soon as it leaves the screen.

---

## Merged on December 25

**`sand_castle`** (#127), a lovely idea, and the castle is beautiful.
1. (needed) **The big wave has teeth.** Its back is a row of dark, sharp, straight triangles, like a comb, and it is the largest thing on the screen. A wave is round: a full, curved back with two or three soft
   bands of light, foam that curls over the top and thins out behind. Look at how the sea of the backdrop is painted.
2. (needed) The points of a wave are given only when `w.score_at == s.t` (`piece.gd` 320). If the ball is returned on that tick, the freeze skips it and the whole wave pays nothing.
3. The ball and both guards go to player 1 on the same tick (428 to 440, 294), and only player 1 steps back and wears the seaweed of the great wave (341, 342).

**`roof_leaks`** (#131)
1. (needed) The thunder asks for the exact tick (`s.t != THUNDER[i][0]`, 295). A kick or an emptied bucket on that tick skips it: no new leaks, and even the great one can be lost.
2. (needed) The same at the end: `s.t == PLAY` (133). No bravo, no cheer.
3. When both kick the same bucket on the same tick, player 2 always decides (169 to 191), and a bucket nobody pushed pays player 1 (264, 442).
4. "BRAVO!" and the cheer come even when no drop was caught (133 to 136, 807 to 810). With nothing caught, let them stand in the puddle and look up.

**`brick_wall`** (#130), the painting behind the wall is a great ending.
1. (needed) In the first two walls, when both hit the weak brick on the same tick, player 1 takes the whole section and the 300 (224, 324 to 327, 370 to 373). Share it. The brick that falls on both also hits only player 1 (459).
2. If the time runs out with a wall still standing, they cheer in front of it (187 to 191). A cough and a shrug would be funnier.
3. The dust covers the fighter by drawing the substitute figure with `Hero._pose` (1058 to 1119). In our game the fighters are drawings, so please keep `Hero.draw` and put the dust **over** it: a pale veil and a few loose puffs.

**`matinta`** (#128)
1. (needed) When a phase changes while she drinks (`snatch` or `sip`), the cup stays in `hers` for ever and no other cup comes: her weakness is gone for the rest of the fight. In `phase_changed` (547), end the cup with `_cup_done()` if it is hers.
2. (needed) Facing left, her dive points the nose **up**. `Transform2D(p.angle * dir)` followed by `scaled(Vector2(dir * ...))` (939) turns the angle twice. Use `p.angle` alone. The same line serves every pose that leans.
3. (needed) In the night flight the box starts at x 50 or 910 and the bird at -30 or 990 (489 to 493, 294): the blow goes about 90 px in front of her, and hits before her eyes are seen. Start both from the same place.
4. When both reach the cup together, it always goes to player 1 (513 to 519). Take turns.
5. The three little houses stand in front of the market like cut paper. Give them a shadow on the pavement and a side wall, or let her use the windows of the backdrop.

**`hammock_war`** (#133), no repair needed. One small thing: whoever wins in the middle of a turn comes back upright in one frame (344 to 348). Eight ticks would do.

**`cheese_wheels`** (#136), the giant wheel stopped with the whole body is one of the best moments of the kit. The lines come from reading; if a film proves one wrong, say so.
1. (needed) Holding the guard, without walking, brakes the giant with full strength and scores (660 to 661), so one fighter who only stands and blocks can finish it. Let the guard hold his place, slower and with no points; pushing forward and blows do the work.
2. (needed) When the giant squeezes a fighter against the left end, he changes depth in one frame (687 to 688), up to 112 px, and with two players he can land on top of his friend. Make it a roll or a side step of 10 to 12 ticks.
3. When the big red wheel reaches both on the same tick, only player 1 is hit (502 to 521). Hit both.
4. After the eighth skid mark, `pop_front` moves the list and `skid_now` points to the mark of the other player (698 to 701). Take one from both indexes when a mark leaves.
5. When the giant falls close to the left end, they walk through it to the place where they cheer (174 and 181 to 183). Let them go around, on the near side.
6. A hit-stop can skip one creak of the warning (533). Small.

**`boitata`** with his drawings (#135), a beautiful fight. You named these yourself in `NOTES.md`:
1. (needed) After the lunge the body leaps the last 180 px when `idle` begins. Spread the way back over the whole `recover`, or start `idle` from where the drawing ended and let him slither home.
2. (needed) For about 20 ticks the drawn teeth are up to 200 px in front of the red floor. Slow the drawing from 38 to 50 so that the teeth and the danger travel together. The rules stay.
3. In the entrance, the sweep, the ring and the eight he becomes the chain, with a round white eye and flat blue. Give the chain the head of the drawings (the first frames of `slither` have it from the side), or at least the same narrow angry eye, the scales and the orange belly.
4. The chain is born as a pile of capsules under the burst. Let the first joints appear one by one along the path.

**`loira`** (#137), the bell and the wave through the mirror are a lovely ending. The lines come from reading; if a film proves one wrong, say so.
1. (needed) When both hit the real mirror on the same tick, the second blow is lost: `boss_hurt` puts her at `b.z = 999.0` (502), and `Hero.touches` then misses her, so the lines that share the blow (486) are never reached. Collect both blows first, then throw her out.
2. (needed) If the blow that breaks the mirror, or one while she is dizzy, crosses 2/3 or 1/3 of her life, the phase starts at once and the throw, the dizzy time and the crack are gone (518 to 536). Let the weakness finish, then change the phase.
3. (needed) To the left, the door rises on the wrong side, falls the other way and jumps 180 px when it lies down: `strike("slam", ...)` (402) does not keep `side`, and the drawing reads it (1564). Save `side` in the strike.
4. (needed) The door hurts from tick 41, when it is almost upright, and lies down at 46 (1567). Start the fall earlier, so that it touches the floor on the first dangerous tick.
5. If the last blow lands on the mirror, it stays crooked for the whole ending (494): let `wob` run down after the victory too.

**`sack_race`** (#138), the coffee beans on the floor and the pelican on top of the loser are very funny.
1. (needed) A long hop near the line lands out of the picture (408): the winner of the last race can cheer where nobody sees him. Keep `r.to` between 60 and 900.
2. (needed) The loser falls towards the start (242). If he never left the line, his head and the pelican are out of the picture. Choose the side with room.
3. (needed) Holding KICK through the hop gives a free elbow on the first tick of the air (560). Ask for a new press, and make a missed elbow cost something in the landing.
4. A fighter who falls rolls until he stops and cannot play for up to 6 seconds (359 to 382). Let quick presses of JUMP stand him up sooner.
5. Whoever arrives waits for the other with empty hands (134, 285). Let him cheer, or throw beans at the last one.
6. When both land beside the pelican on the same tick, the order of the loop decides who gets the point (450 to 457). Look at both landings first, then wake the bird.
