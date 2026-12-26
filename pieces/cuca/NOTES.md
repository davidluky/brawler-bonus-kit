# Cuca (boss, Santos)

Made by Claude (AI).

The old witch of the lullaby on the quay of Santos, among the containers. Her body and her pot are now the shared drawings
of `art/bosses/cuca` (an old alligator with yellow hair, a purple shawl, a patched red skirt and a wooden ladle). Her iron
pot waddles after her like a dog. She is slow and big, and it is the floor that beats you: her
potions leave sticky puddles that hold the feet, and if you leave her in peace there are more and more of them.

Attacks: claw (two swipes, guard), tail (she folds down and turns round once with the tail on the floor, jump), potion (a
blob in an arc that becomes a puddle, step away), lullaby (she rocks the ladle like a baby and moonlight rolls along the
street and makes you heavy, guard or leave the lane), spit (phase 2: she raps the pot, it swells, jumps and coughs three
drops, step away) and boil (phase 3: the pot runs over, two of the three lanes fill and spout, one stays dry).

Weakness: after each brew she turns her back and stirs, and the pot glows hotter with each turn. Hit her or the pot while she
stirs and it blows up in her face: all puddles dry, and she sits black with soot for 125 ticks, taking double. If she
finishes stirring, she tastes the brew and the next one is stronger.

Defeat: the pot tips over, she shrinks in the steam, and a small lizard in a very big nightcap looks round and runs away
from the pot.

`bash kit.sh check cuca`: GREEN. The simple bot wins 13 of 24 alone (54 %) and 14 of 24 in pairs (58 %), the same
numbers before and after the new drawings. Frame time about 0.9 ms.

## The shared drawings (boss_art_cuca)

Only the pictures changed: `moves()`, the strikes and their ticks, life, weakness, states, positions and the bot are as
before. `_body` and its pose code are gone; `_boss` calls `Kit.Art.boss(canvas, "cuca", move, ticks, ...)`.

- idle `idle`; walking `walk`, its ticks taken from the ground she really covers (208 px per loop), also in the entrance;
  `stop` for 34 ticks after the last step.
- claw `swipe` with `_beat(t, 40, 30)`; the drawn second scratch begins on 48 to meet the second paw.
- tail `tail` with `_beat(t, 47, 42)`; the old spin of the width is gone, `_sweep` keeps only the dust.
- potion `swipe` with `_beat(t, 40, 26)`; `fx_flask` turns along the old blob path and leaves from the drawn paw
  (an offset of 82, 84 px that fades as it flies, only in the picture). The puddle is still drawn by code.
- lullaby `lullaby` for 52 ticks, then `sing`, with the moons.
- spit `knock` with `_beat(t, 54, 31)`, looking at the pot behind her (only the drawn facing turns). Pot: `fx_pot_swell`
  until 28, `fx_pot_jump` until 31, `fx_pot_spit` until 46 (its green toward the nearest hero), then `fx_pot`.
- stir `stir`, turned to the pot; her picture comes 40 px nearer to the pot over 8 ticks so the ladle is in it, and goes
  back over the first 8 ticks of `done`. Pot `fx_pot`, then `fx_pot_swell`, then `fx_pot_hot` as it heats. Rays kept.
- done `taste` (`t * 48 / 26`), boil `boil` with `fx_pot_hot`, singed `singed` (125 ticks, with a soot tint and the smoke),
  phase `hurt` then `idle`, defeat `fall` and lying, then the lizard by code.
- The pot is drawn at size 1.0, not 1.4: the frames of `fx_pot` are already about 117 px wide in the game (the card says
  59), so 1.0 matches the old 104 px pot. It keeps its own rock, swell and hop; in the defeat it falls over by rotation
  and then shows `fx_pot_tipped` without rotation, its mouth on the side of the spill.
- Hit flash: tint `Color(3, 3, 3)` on her and on the pot. A turn is thin for about 5 ticks only (width = 2 x |face|,
  at least 0.25).
- Still by code: steam and shadow of the pot, puddles, drops of the spit, streams and spouts of the boil, moons, smoke,
  `_scratch`, dust, booms, and the lizard.

## Against BAR.md, honestly

1. Readable: yes. The pot waddling after her and the green puddles tell the story from the first seconds (0-2.4 s entrance).
2. Announced: every attack begins in her body (paw back, tail up, ladle in the pot, rocking) and has its red area for 30 to
   82 ticks. The stir is announced by her turning her back and the pot glowing.
3. One thing at a time: mostly. When both heroes stand on her, the three bodies make one knot around x 300.
4. Weight: the blow-up stops everything for 5 ticks, a normal hit for 3, and her warnings and the fist wait with her.
5. Motion: a heavy walk with the tail swinging against each step; the pot trots and lags behind.
6. Shadows and splashes: she, the pot, the drops and the lizard have shadows; puddles land, wobble and settle.
7. Late parts: the tail, the moon on the cap and the steam arrive after the body.
8. Silhouettes: long jaws, the mane of yellow hair, the shawl and the pot read in black (the drawings).
9. City: the quay with its containers is the stage; she is the only folklore in it. Nothing else of Santos is drawn by the piece.
10. No plain shapes: the pot has legs and a face, puddles have a wobbling rim and bubbles.
11. The end is bigger than the beginning: phase 3 floods two lanes at a time; the defeat is a pot tipping and a tiny lizard.
12. The moment to show a friend: the pot blowing up in her face while she stirs (about 4.3 s in the film).

## Weak points
- New drawings: a hit stop during a live claw (the bot often hits her then) pauses her picture but not the live strike,
  so the second paw can land a few ticks after its red floor is gone. Without hits it lands inside the danger.
- New drawings: the spitting pot shoots its green toward the hero, so when she stands between it and the hero the green
  crosses her shoulder.
- New drawings: the lizard at the end still wears the old nightcap, which the drawn Cuca no longer has (no lizard in the art).
- New drawings: the soot tint on `singed` is my choice; the art has no sooty version.
- New drawings: judged from two films and frame-numbered crops, not played by hand.

- She likes to stand close, so in two players the fight bunches up: heroes, her body and the pot overlap.
- I did not look closely at how well the one dry lane of the boil reads at a glance; it needs its own closeup.
- A hero slowed by the lullaby is shown only by three small moons over the head (4 to 10 px), easy to miss.
- The lizard at the end is small (about 70 px with the cap) and runs past the fighters on the floor.
- The sounds were made by numbers and nobody has listened to them yet.
- I looked at two films and their contact sheets; I did not play it with a keyboard.

## Next

A clearer dry lane in the boil, a visible weight on the feet after the lullaby (moonlight around the ankles), and a pot that
keeps more distance from her so the stir and the blow-up are easier to aim at.

## Poses for the artist

- **intro**: four heavy steps in from the right, the pot trots behind, jaws snap, 144 ticks
- **idle**: stooped, breathing, the ladle on the shoulder, loop
- **walk**: heavy, the tail swings against each step, 26 ticks a step
- **claw**: far paw back 24 ticks, swipe; near paw 16 ticks later, one step in
- **tail**: folds down 36 ticks with the tail upright, turns round once in 22
- **potion**: ladle dips behind her 16 ticks, over the head, lets go on 26
- **lullaby**: rocks the ladle like a baby, eyes shut, 52 ticks, then sings 64
- **spit**: raps the pot three times; the pot swells, jumps, coughs
- **stir**: back to the player, both paws on the ladle, round and round, 90 to 125 ticks
- **done**: tastes the brew and licks her lips, 24 ticks
- **singed**: blown on her tail, black with soot, only the eyes blink, 125 ticks
- **boil**: both arms high, stamps, 82 ticks, then throws them down
- **phase**: roars with the jaws wide open, cap standing up, 64 ticks
- **pot**: waddles; swells; jumps; tips over
- **defeat**: shrinks in steam, a small lizard in the big cap looks round and runs, 220 ticks

## Repairs (round 2)

- Potions after a freeze (`piece.gd` 347 to 349): a strike that lands is marked `landed`, and the test is `k.t >= warn` and not
  landed yet, so a blow that freezes her just as a potion arrives no longer eats its splash and puddle. Proof (script outside the
  repository, a real punch on her on each of the 8 ticks before a landing, first two potion throws, one and two players, 1 to 4
  potions in the air): one puddle for each potion in 8 of 8 runs, never two; before, 6 of 8 (a blow 1 or 2 ticks before the
  landing left no puddle at all).
- Pot blown up as she loses a third (`piece.gd` 42, 160 to 168, 292 to 296): if the third is lost while she sits in soot, the roar
  waits until the 125 dazed ticks are over, then comes in full. Proof (forced blow on the pot and on her body while she stirs, at
  both thirds, one and two players, 8 cases): before, 0 dazed ticks in all 8 (the roar took over at once); after, her dazed clock
  runs to 125 in all 8 (130 steps with the 5-tick freeze of the blast), then she roars. Filmed with both moments forced through the
  kit's stage (script outside the repository): the puddle comes 2 ticks after the frozen blow, and she sits black for the whole
  time, then roars.

## Third round of repairs (cards/repairs_3.md)

1. When she turns, her drawing never gets thinner than half, and it changes side in the middle. The small lizard at the end too.
2. When a blow interrupts the stirring, her picture goes back over 8 ticks. *Proof:* 87 of these in 20 bot fights; before, each one jumped 40 px, now none moves more than 12 px in a tick.
3. The drawing of the second paw is stretched to land on tick 46, when the red floor begins to hurt. Read from the ticks of the drawing, not measured.

Only the pictures changed: the bot wins 13 and 13 of 24, as before. Weak point: a last blow while she stirs still drops the 40 px at once (seen 1 time in 20 fights).
`check` GREEN, film looked at (one picture every 3 seconds). Not played by hand, sounds not listened to.
