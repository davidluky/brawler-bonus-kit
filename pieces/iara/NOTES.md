# Iara (boss, Fortaleza)

Made by Claude (AI).

A river siren fighting from a moving pool. Attacks: tail slap, water needles, wave, song, whirlpool, and two waves at once
in phase 3. Weakness: hit her while she sings; the song breaks, she is thrown out of her pool and takes double.
`bash kit.sh check iara`: GREEN, the bot wins 18 of 24 with one and with two players, the same as before the drawings.

## The shared drawings (card boss_art_iara)

Her body, the running wave and the flying needles are now the frame-by-frame drawings of `art/bosses/iara`, through
`Kit.Art.boss`. The code-drawn body is gone. No rule moved: `moves()`, strike times, life, weakness, states, places and
the bot are as they were. `_art()` in `piece.gd` says which drawing and which tick each state shows:

- idle: `idle`, or `glide` while the pool is travelling after a hero (the same sum as `boss_tick`, only read).
- tail `_beat(t, 46, 34)`, wave and tide `_beat(t, 42, 46)`, song `t + 1` (the arm goes out and the mouth opens on the
  first dangerous ring).
- needles: `wave` with the blow on 34; after it the rest of the drawing fills the ticks left, so she ends in idle.
- whirl: the spear is in the floor on 46, the first whirlpool tick; the rest is played 1.5 times faster for the same reason.
- stranded: `fall` up to 35, then `stranded` from its tick 20. dive `t * 38 / 30`, rise straight, phase `hurt` then idle,
  defeat `fall`, intro `rise` when she jumps out of the new pool.
- `fx_wave` for each running wave, its crest turned to where it goes, growing at the end of the street while it warns.
- `fx_needle` turned to where each needle flies, at the height of the thrust spear. Three small ones grow over the raised
  spear during the warning, so needles and wave do not look the same before the blow.

She stands in the water: the pool is drawn first, then her 8 px deep, then the front half of the pool (`_lip`) over her
tail, which also hides the cut of `dive` and `rise`. The lip fades as she is thrown onto the sand. The hit flash is the
tint `Color(3, 3, 3)`. Still by code: pool, lip and foam, song rings and the golden beat on her chest, whirlpool,
drops, the stars over her head while stranded (placed from her face in the frames), the defeat foam and the shell.

## Third round of repairs (cards/repairs_3.md)

- The punch that misses her face: fixed in the picture only. The lying drawings reach from 205 px behind her point to 36
  in front of it, and the box is 46 to each side. `_onto_box` brings the picture 110 px forward while she falls (ticks 14
  to 35), so her face is 38 px behind the middle of the box when she lies and 17 in front of it when she sits up. The stars and
  the burst of a hit follow. No rule, box or number of the fight changed. Film: seconds 5 to 7.5.
- Paper thin when turning (the item of `cuca`): not here. She has no turning state and her width is never scaled.

## Weak points, honestly

- Not played by hand, only by the bot in the films and the check.
- From stranded to dive there is a jump: she sits on the sand, then the dive drawing starts upright in the pool.
  A `get_up` that ends in the pool would fix it; the card asked for `stranded` until the dive, so it stays.
- The end of `rise` and the start of `idle` are different poses: a small pop.
- In the leap of `rise` and the lunges of `wave` and `tail` her tail leaves the water and lies on the sand beyond the pool.
  It reads as a leap or a slap, but the pool is smaller than her drawing.
- The drawn tail of the slap reaches about 280 px, a little past the red area (250 wide, centred 90 px in front).
- Lying, her tail now covers the feet of a hero who stands right in front of her.
- The drawn wave is about 150 px wide, wider than its danger (84).
- The hit flash is a pale wash on these drawings, not pure white.
- The bot often breaks the song before the rings start, so the golden beat is seldom seen for long in the films.
- The defeat foam sits where the drawn fall leaves her body (70 px behind the point), placed by eye.
- She turns from one side to the other in one frame (Iara has no turning state, and none was added).

## Missing in the art

Nothing needed was missing. There is no drawing for the phase shout (hair flaring, arms up): `hurt` then `idle` is used.

## Poses for the artist

intro, idle, dive, rise, tail, needles, wave, song, whirl, tide, stranded, hurt, phase, defeat.
`poses()` in `piece.gd` says what the body does in each.
