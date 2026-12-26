# Mula sem Cabeca (boss, Salvador)

Made by Claude (AI).

A headless mule with a black coat, silver hooves, an iron collar with a broken chain, and fire where the head should be.
Since the card `boss_art_mula`, her body is the shared frame-by-frame drawings of `art/bosses/mula`, through `Kit.Art.boss`.

Attacks: gallop along a lane, rear kick (she turns her back first), stomp with a ring of sparks, fire breath, burning hoof
marks (phase 2), and a gallop there and back (phase 3).

Weakness: a gallop that hits nobody ends in a long skid. The fire goes low, the iron bridle hangs in the open and shines,
and for 170 ticks every hit counts double. A gallop that hits somebody gives no such rest.

Defeat: the bridle cracks and falls, the fire goes out in one breath, and behind the smoke is a calm mule with a head.

`bash kit.sh check mula`: GREEN. The simple bot wins 14 of 24 alone (58 %) and 12 of 24 in pairs (50 %), about 70 s.

## The shared drawings (card boss_art_mula)

Only the pictures changed: `moves()`, the strikes, the life, the weakness, the states and the positions are as before, and
`check` gives the same bot numbers as before the change (14 of 24 alone, 12 of 24 in pairs).

How each state is drawn (`_drawing` in `piece.gd`):

- idle, proud: `idle`; while she trots, `walk`, with its tick taken from her x (111 px per loop), so the hooves follow the stones.
- charge: `paw` slowed to end with the warning (`_beat(t, 48, 46)`), then `gallop` at `(t - 46) * 11 / 8`, the speed of the street.
- double: `stomp` straight with the warning, then `gallop` the same way. spin: `stomp` held on tick 30.
- brake: `brake`. winded: `winded` (the small fire), with the collar shining by code: this is "hit now".
- stomp: `stomp` straight, the hooves land on 40 with the ring. The drawing ends 21 px ahead: that step back is put in the blow.
- breath: `breath` with `_beat(t, 39, 42)` and `fx_breath` from tick 39 of the drawing, so the fire leaves the neck on the first
  dangerous tick (the card says 37 for the body; with 37 the fire left 2 ticks late, so the body and the fire both use 39).
  The drawn fire reaches the end of the 250 px danger, so the code fire was dropped; the embers sucked in before it stay.
- kick: `kick` with `_beat(t, 38, 32)`; she shows her back to the player as before. A gust of dust and sparks by code carries
  the blow from the hooves to the end of the 210 px danger.
- trail: three drawn `fx_flame` in each hoof mark, with different ticks, sides and sizes; the glowing horseshoe stays by code.
- phase: `hurt`, then `idle`. A hit: the drawing flashes white (`Color(3, 3, 3)`) and leans away, as before.
- intro: `gallop`, `brake`, then `stomp` rearing at the moment the fire bursts open.
- defeat: `fall` (she lands on 31) and lies; on tick 58 a thick breath of smoke rises, and behind it, on tick 70, the code mule with a
  real head stands, shakes and walks away, as before. The collar lies on the stones. Her code colours now match the drawn coat.
- The heroes lose: the rules stop where they were, so she is shown in `idle` instead of a frozen middle of an attack.

Still by code: the light of the fire on the stones, the shadow, the dust, the ring of the stomp, the hoof marks, the embers before
a gallop, sparks from the fire (many when angry, few when calm, since the drawn fire does not change size).

## Weak points, honestly

- I looked at both films, their sheets and one closeup per attack; I did not play it with a keyboard.
- The drawn fire is always full; her mood shows only in the sparks and the light on the floor, and the fire is small only in `winded`.
- `get_up` and `walk` for the way out are not used: the ending keeps the code mule with a real head (the card says to keep it),
  so the drawn body gives way to it behind the smoke. The change is hidden, not drawn.
- A turn from one side to the other squeezes the drawing for a few ticks (no front view in the art).
- Near the sides, the gallop and the kick go partly out of the picture, as before.
- `dizzy` is not used: no state of hers fits it.
- She likes to stand close, so the fighters often cover her chest, as before.

## Poses for the artist

- **intro**: gallops in with one ember, skids, rears, the fire bursts open, 145 ticks
- **trot**: diagonal pairs of legs, neck nodding, loop of 40 ticks
- **paw**: neck low and forward, rump high, near front hoof scrapes three times, 46 ticks
- **gallop**: gather, push with the hind legs, fly, land on the front legs, loop of 22 ticks
- **brake**: sits on the hind legs, front legs stiff and far ahead, long skid, 26 ticks
- **winded**: legs apart, neck hanging, ribs heaving, fire like a candle, bridle in the open, 170 ticks
- **proud**: head flame high, tosses the neck, 34 ticks
- **kick**: back to the enemy, hind legs gather 32 ticks, lash straight back, settle
- **stomp**: rears for 34 ticks, front hooves fold, drops in 6
- **breath**: neck high, fire sucked in 42 ticks, then thrown forward 34 ticks
- **spin**: turns on the hind legs at the edge, front legs in the air, 38 ticks
- **hurt**: leans away, fire blown back, 7 ticks
- **phase**: rears and stands, the fire doubles, 64 ticks
- **defeat**: bridle falls, fire goes out in smoke, a real head, she shakes it and walks away, 250 ticks

## Repairs (round 2): the safe corner

- The gallop now hurts until she has stopped: through the 26 ticks of the skid the danger moves with her (`piece.gd`, "brake"),
  and in the gallop there and back she spins only once the corner is in reach (`_gallop`, margin 122 px instead of 178).
  Proof, by a script kept outside the repository (36 runs: single gallop and gallop there and back, both corners, three
  starting places, three lanes): a hero standing still at x 28 or x 932 is hit in 18 of 18 runs (before: 0 of 18, the danger
  reached only x 69 to 891; now it reaches x 19 or less and x 941 or more), and a hero who changes lane is hit in 0 of 18.
  `check` stays GREEN: the bot wins 50 % alone and 71 % in pairs.

## Repairs (nice to have)

- On the way back of the double gallop she crosses over to the new lane while she spins (`piece.gd` 202, with 176 to 177 and 204): `_turn_back` keeps where she was and the new lane; during the 38 ticks of warning she moves from one to the other in ticks 2 to 24 (eased). The danger is warned in the new lane from the first tick, as before. Largest change of lane in one tick during the turn, 24 fights: bots 18.0 px before, 1.2 px after; every hero leaving the lane of the gallop (100 px away): 106.3 px before, 7.2 px after. Closeup of the turn, before and after, with that change forced for the film only.

## Third round of repairs (cards/repairs_3.md)

1. The breath of fire fades between ticks 34 and 44 of its drawing, and then it is gone.
2. The hooves follow the way she walks, across and in depth. *Proof:* 1565 ticks of walking only in depth in 20 bot fights; the longest time with still hooves was 37 ticks, now 2.
3. When she turns she never gets thinner than half (the note of `cuca`).

Only the pictures changed: the bot wins 12 and 17 of 24, as before. Weak point: in depth she still shows the side view of the walk.
`check` GREEN, film looked at (one picture every 3 seconds). Not played by hand, sounds not listened to.
