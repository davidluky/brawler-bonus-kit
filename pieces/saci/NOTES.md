# Saci (boss, Rio)

Made by Claude (AI).

The one-legged trickster with the red cap, under the arches of Rio. His body and face are now the kit's shared drawing
(`art/bosses/saci`, 17 moves): the cleverest one in the street, and he looks it, with both eyes always in sight. He arrives
inside a dust devil full of leaves and drops out of it on his one leg. He never walks: every move is a hop. Attacks: spin
kick, a wandering dust devil sent with the open hand, the cap throw (it goes out low and comes back to his hand), and from
phase 2 the fake (two devils, only the one with the red tip is him) and a slow cloud of dust and dry leaves blown from his
open hand; phase 3 adds a storm of three devils across three lanes. The rules, places, warnings, life and weakness are the
same as before the drawing; only the picture changed.
Weakness: while the cap flies his head is bare. Hit him then and the cap falls to the floor: he cannot vanish, he hops
after it holding his head and every blow counts double until he wears it again.
Defeat: the last blow knocks him clear of the heroes, he falls and lies there, and a small green bottle hops in from the
side away from the heroes, drinks him up (the drawing shrinks into its neck), corks itself and hops away.

## The drawing (December 24)

On the branch of #33, after `git merge kit/main`, as `cards/boss_art_saci.md` asks. The old face (the cap over the eyes and
the white band of a mouth) is gone with the whole old body: `_figure`, `_face`, the pipe smoke and the coded cap shapes.

- `_frame` picks the move and tick for each state; `_beat` makes the kick land its leg on tick 30, the first dangerous one.
  Cap (34), whirl (42), smoke (40) and storm (54) already agree with the drawing tick for tick.
- Hop: `hop`, with the crouch, the flight and the landing mapped onto his own hop counter; no height of his own is added.
- The kick drawing jumps 55 px by itself while the rule also moves him, so the drawing's own step is taken out.
- Cap: the drawing holds tick 50 while the cap flies (`fx_cap`), reaches up on the way back, catches it on 86 and puts it
  on in the taunt that follows. Bare: `bare_hit`, then `bare_hop` on his own hop ticks, `bare_look` by the cap, and the cap on
  the floor is `fx_cap_floor`. Wear: `bare_reach`, then the end of `cap_throw` from the tick the code puts the cap on.
- The cap is never shown twice: in the vanish the cap tip over the devil shows only once he has gone, and at the defeat the
  old flying cap is gone (the fall drawing keeps it on his head).
- Smoke: the cloud is now dust and dry leaves, same place, size and ticks; his pipe stays unlit.
- Phase: `hurt`, slid home by the 22 px it ends behind, then `idle`. Dizzy: `dizzy`. Defeat: `fall`, shrunk by the bottle.
- The white flash of a hit is the tint `Color(3, 3, 3)`; the turn uses the width of the transform.

`bash kit.sh check saci`: GREEN. The bot wins 15 of 24 alone (62 %) and 14 of 24 in pairs (58 %), the same fights and
the same average length as before the drawing, which shows no rule moved.

## Weak points

- He is shorter than the heroes, and when both heroes stand on him he is hard to see.
- The thumb-on-the-nose taunt is not in the drawings, so after a trick he simply stands (`idle`); the pause is still there.
- In the vanish and the fake the drawing spins by squashing its width, which is quick and a little flat.
- The intro drops the standing drawing out of the devil; there is no drawn landing for it.
- I filmed it with one and two players and looked at the sheets and frames around the kick; I did not play it with a keyboard.

## Poses

All drawn now, in `art/bosses/saci`. The list in `poses()` is kept from the first version, as the check asks for one.

## Third round of repairs (cards/repairs_3.md)

When he spins into the wind, the drawing never gets thinner than half and changes side in the middle (the note "paper thin" of `cuca`).

Only the picture changed: the bot wins 15 and 14 of 24, as before. Weak point: he still turns round in one tick when he is not spinning, as before.
`check` GREEN, film looked at (one picture every 3 seconds). Not played by hand, sounds not listened to.
