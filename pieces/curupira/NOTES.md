# Curupira (boss, Curitiba)

Made by Claude (AI).

The red-haired guardian of the forest. His body is now the kit's shared drawing (`art/bosses/curupira`, 20 moves): hair of
fire, clothes of leaves, feet turned backward, a clean face and no spear. He never walks: he hops sideways and leaves
prints, and vaults over your head when you crowd him. The rules, the places, the warnings, the life and the weakness are
the same as before the drawing; only the picture changed.

## The fight

- **spear** (the old name): `swipe`, winds back (32 ticks), then one long open-hand blow; a gust of leaves runs from the hand to the
  end of the danger, so you see how far it reaches. Answer: guard.
- **root**: `root`, both hands on the ground and a push; a line of roots runs along the street. Answer: jump.
- **ambush**, the false trail: he turns to leaves, prints march one way and a bush shakes at that end. He comes from the
  heels' end: a second bush grows there with two eyes in it, then he slides out low (`low_sweep`, the leg along the floor) along the lane. Answer: step to
  another lane.
- **nuts** (from phase 2): `swipe` played so the hand is in front as they leave; pine nuts (`fx_nut`, one `fx_cone`) fall on the marked spots and sprout. Answer: guard.
- **birds** (from phase 2): `whistle`, the arm points as the birds arrive; blue jays (`fx_jay`, `fx_jay_dive`) dive on the marked spots. Answer: step away.
- **wake** (phase 3): `wake`, arms thrown open as the first roots come out, then `whistle` for the jays. Roots are `fx_root`.

**What wins.** The prints tell the truth read from heel to toe. Hit him in the bush, or as he comes out, and he falls
(`fall`, landing on the tick the old fall landed), rocks on his back with embers rising, takes double damage for a while,
then gets up (`get_up`).

**Phases.** At two thirds he flinches (`hurt`); nuts and birds join and the rest between attacks
drops from 46 to 34 ticks. At one third the forest wakes and the rest drops to 24 ticks.

**Defeat.** He falls, turns to leaves, and an araucaria grows where he stood. A blue jay comes to sit on it.

## The drawing (December 24)

On the branch of #26, after `git merge kit/main`. Only what paints the body changed, as `cards/boss_art_curupira.md` asks:

- `_frame` picks the move and tick for each state; `_beat` plays a move faster or slower up to the end of a warning, so the
  drawn blow lands on the first dangerous tick (spear on 32, root on 38, nuts in front on 24, birds on 56, wake on 62).
- Hop and vault play `walk` by the ground covered (156 px per loop), so the feet do not slide; `stop` after landing.
- Vanish plays `walk`, spinning and fading. The ambush shows only `fx_bush` until 46, trembling more each tick, with the
  two eyes in the leaves; then `low_sweep` held on its tick 41 while he slides.
- The flat state plays `fall` without his height or turn, holds the last frame and rocks about 3 degrees, then `get_up`
  for the last 20 ticks, slid 33 px forward so he stands where he lay.
- The old body, face and spear code are gone (the file is about 240 lines shorter). The roots are `fx_root` (trail roots at 0.62, with
  `fx_root_small` between them; wake roots full size), and they look along the attack. At his defeat the roots sink back.
- The white flash of a hit is the tint `Color(3, 3, 3)`; the turn uses the width of the transform.
- Draw-only state that the old poses needed (`s.last`, `s.from`) is gone; one key, `way`, was added to the root plants so the
  picture knows which way the attack runs. No rule reads it.
- The cover was 628,952 bytes; the new `preview.jpg` is under 600 KB.

## Balance

`bash kit.sh check curupira`: GREEN. The simple bot wins 16 of 24 alone (67 %) and 12 of 24 in pairs (50 %), the same
fights and the same average length as before the drawing, which shows no rule moved.

Earlier history: the first version had the bot winning 1 of 24 alone and 0 of 24 in pairs; I lowered his life (460 to
315 alone, 980 to 700 in pairs) and softened the hits (spear 14 to 12, root 14 to 11, ambush 18 to 14, nuts 12 to 10,
birds 14 to 12, wake 17 to 15).

## Weak points

- A player who never learns the trail can still win by hitting him between attacks, which is how the bot wins. The
  weakness is a reward, not a must.
- The ambush dash is the hit the bot takes most often; it runs the whole street, so a slow reader loses a lot of life.
- The trail roots are many and close together; at 0.62 they read as a hedge, which is clear but busy.
- The gust of leaves on the spear blow is light; a player may still judge the reach mostly by the red area.
- In the vanish spin the drawing is squashed thin for a few ticks.
- I filmed it with one and two players and looked at the sheets and at frames around each blow; I did not play it with
  a keyboard.

## Next

Make the false trail easier to learn on the first try (a clearer heel mark at the true end), and a short stagger at the
end of the dash so a careful player can punish it.

## Poses

All drawn now, in `art/bosses/curupira`. The list in `poses()` is kept from the first version, as the check asks for one.

## Third round of repairs (cards/repairs_3.md)

When he turns, and when he spins into the leaves, the drawing never gets thinner than half and changes side in the middle (the note "paper thin" of `cuca`).

Only the picture changed: the bot wins 16 and 12 of 24, as before. Weak point: the spin into the leaves is a little less quick to the eye.
`check` GREEN, film looked at (one picture every 3 seconds). Not played by hand, sounds not listened to.
