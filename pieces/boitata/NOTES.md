# Boitata (boss, Porto Alegre)

Made by Claude (AI).

The giant snake of fire comes in from the lagoon front of Porto Alegre at sunset: it runs in along the far side, turns at
the edge and comes back in front, drawing a ring round the street, then rears up, opens all the eyes along its body and
roars. The head never stops, and every one of the 44 joints passes exactly where the head has passed. Attacks: lunge of
the head down one lane, the sweep (it runs out of the picture and crosses the street as a wall to be jumped), embers
coughed at the sky that fall on marked spots, and from phase 2 the ring (it circles a hero and a column of fire goes up)
and the glare (every eye shuts but the great one, which turns white and fires a beam); phase 3 adds a burning figure of
eight over the whole floor. The fire turns blue joint by joint at each phase.
Weakness: only the head can be hurt, and after a lunge it lies chin on the floor, blinking, with the flames low. Blows
there count double; anywhere else they count half.
Defeat: the fire goes out from the tail to the head and every joint leaves fireflies that wind up into the sky.

`bash kit.sh check boitata`: GREEN. The bot wins 58 % alone and 67 % in pairs. Frame time 1.2 to 1.3 ms.

## Against BAR.md, honestly (seconds of the two player film)

1. Readable: yes, from the entrance (0-3 s): a snake of fire, a big head, and the head lying still after a lunge (4-6 s).
2. Announced: the neck pulls back in an S before a lunge, the head throws back before the embers, the great eye swells
   white before the glare (19-21 s).
3. One thing at a time: mostly. When the body coils round a hero, the coil and the hero overlap and the eye has to search.
4. Weight: a hit whips the head back, flashes it white and throws sparks; I added a 3 tick freeze of the head when no attack
   is running. On the floor the head bounces and the eyes squeeze shut, and the stun keeps its full length.
5. Motion: the body follows the head joint after joint and the flames lick backward. When the head stays put (stun, the
   start of the defeat) the joints bunch up and the seams between them show.
6. Shadows and light: the head has a shadow and the fire lights the floor under it; the joints have no shadows of their own.
7. Late parts: the flames trail the body.
8. Silhouettes: head, jaw and the row of eyes read well; the body is a tube of capsules and loses shape when it coils tight.
9. City: the gasworks chimney and the sunset over the Guaiba are the kit's background; orange to blue fire sits well on it.
10. No plain shapes: the joints are close to plain capsules with an eye each.
11. The end is bigger than the beginning: the blue fire of phase 3, then the whole snake going dark into a sky of fireflies.
12. The moment to show a friend: the fireflies rising off the dead snake joint by joint (45-48 s).

## Weak points

- Heroes standing inside a coil are partly hidden by the body.
- When the body bunches up, the seams between capsule joints are visible and it looks like a stack of sausages.
- The hit freeze made the fight longer and the bot win less, so I lowered its life (350 to 320 alone, 640 to 570 in pairs).
  The win rate moves a lot with small changes of life, so it is tuned to sit in the middle, not to a precise number.
- I looked at three two player films (one with the life lowered to see the defeat early; the final film shows the heroes winning);
  I did not film one player alone and did not play it with a keyboard.

## Repairs (round 2): the long absence

- The head now counts while it runs out for the sweep and while it crosses as a wall, whenever it is in reach (at half
  damage, as anywhere outside the stun); only the roar of a new phase still refuses blows (`boss_hurt`). Proof, by a script kept outside the repository (48 bot fights, 1 and 2 players):
  the longest time in which no blow can count (refused, out of the picture or flown up) is 65 ticks, 1.1 s, the roar of a phase
  (before: 299 ticks, 5.0 s, during the sweep). The head is out of reach for at most 57 ticks (0.95 s), while it runs outside the picture.

## Next

Joints that overlap with shared outlines instead of capsule ends, a body that keeps its spacing when the head stops,
shadows under the joints, and a ring that leaves the hero inside visible.

## Poses for the artist

intro, roam, lunge, stun, out, sweep, embers, ring, glare, eight, hurt, phase, defeat.
`poses()` in `piece.gd` says what the body does in each and for how many ticks.

## Repairs (round 2): the jump of the danger

- In the figure of eight the head now arrives on the warned place before the danger begins: in the last ticks of the warning
  it is drawn in, never faster than the 13 px of a lunge (`_eight`). Proof, by a script kept outside the repository (phase 3,
  head put at x 62 and x 898, three depths, still or swimming away): distance from the head to the warned place on the tick the
  eight begins to hurt, at most 0 px (before: up to 36 px, the danger leaping there in one tick); largest step of the danger in
  one tick 13.7 px (before 35.8). In 66 eights of 48 bot fights: 0 px (before up to 8 px). `check` GREEN: the bot wins 62 % alone, 67 % in pairs.

## Repairs (nice to have)

- The fire of the body behind the neck burns low while the body cannot hurt, and in full only in the sweep, the one attack where the body itself is the danger (new `_harm()` next to `_light`, used once in `_body` for the licks of joints 6 and after): flames 60 % as long outside the sweep, rising to 100 % in the first 20 ticks of the wall and falling back in the 20 ticks after its danger ends (tick 165). Head, neck, skin, eyes and the glow on the floor are unchanged, so the stun (skin grey, eyes blinking, chin down) still reads as the weak moment. Proof: one picture, roaming and the wall side by side, before and after (sweep forced as the first attack for that film only).

## The shared drawings (boss_art_boitata)

Only the pictures changed: `moves()`, the strikes and their ticks, life, weakness, states, positions and the bot are as before.
`check` GREEN, and the simple bot wins 16 of 24 alone and 16 of 24 in pairs, the same numbers as `kit/main` before the change.
Frame time about 1.0 ms.

Two bodies, never both at once (`_is_chain`, kept in `s.chain` by `_keep`, which the rules never read):

- **The drawings** of `art/bosses/boitata`, through `Kit.Art.boss`, while it roams, lunges, lies stunned, coughs embers,
  glares, roars at a phase and falls.
  - roam: `slither` while it slides (its tick taken from the ground covered, 178 px per loop, backward when it backs off),
    `coil` when it stops, `idle` once rolled up; it uncoils fast when it leaves again.
  - lunge: `lunge` drawn from the rolled-up point (`s.mid`), 1.12 times wider, with the card's timing: `_beat(t, 38, 42)`,
    then `38 + (t - 42) * 12 / 28`.
  - stun after a lunge: `stuck`, then `recover` on its last 16 ticks; after the figure of eight: `dizzy`, with the stars.
  - embers: `embers` with `_beat(t, 38, 54)`; the three coughed balls rise from the drawn mouth as `fx_ember` turned
    upside down, fall as `fx_ember` on the marks, and land as `fx_ember_floor` during the live ticks.
  - glare (no drawing of its own yet): `embers` held on 24, head high, then played to the end after the beam. The beam
    leaves the drawn mouth and bends down to the height of a chest.
  - phase: `hurt`, then roaming. Defeat: `fall`, then it darkens and fades while the fireflies leave it, tail first.
  - Hit: tint `Color(3, 3, 3)` and a 10 px lean away. A turn squeezes the width for about 5 ticks (`s.face`).
- **The joints**, as before, in the entrance, the run out and the sweep, the ring and the figure of eight: a drawing from the
  side cannot go up and down the street. They now wear the colours of the drawings: blue scales with a row of scale marks,
  an orange belly, orange and yellow fire on the back, a blue head with an orange jaw and a mane of fire. The eaten eyes along
  the body are gone (the drawing has none), and so are the small eyes of the head.

The change between the two bodies:

- Into the joints (sweep, ring, eight): the path behind the head is laid as a coil where the drawing was, so the chain is born
  rolled up and unwinds as the head leaves.
- Back into the drawing: at the end of the entrance (tick 164), when the ring closes (tick 74, inside the pillar) and when the
  eight ends, the chain first draws itself in along its own path into the head (12 to 14 ticks), then changes. After the
  sweep the chain is up in the sky and out of the picture, so the drawing comes back in from the side.
- Each change sits inside a burst of fire (`_flare`, 15 ticks, full on the tick of the change), drawn in the body's layer,
  so it never covers a hero standing in front.

Still by code: the joints in those attacks, the beam, the pillar, the light on the floor, the hit sparks, the fireflies.

### Weak points, honestly

- The lunge follows the card's timing, but the drawing leaps out about 250 px in two frames (ticks 40 to 44 of `lunge`),
  while the danger moves 13 px a tick. So for ticks 47 to about 66 the drawn teeth are up to 200 px ahead of the red floor,
  and they meet it only at the end of the lunge. The red floor is always under the drawn neck, never apart from the body.
- After a lunge, `stuck` and `recover` keep the teeth on the head (the head is where blows count), so the rolled-up part
  slides forward while the body pulls in, and it leaps the last 180 px when `idle` begins. The second lunge of phase 3 does
  the same in its first 16 ticks.
- The chain bunches up when it is born from the coil, a pile of capsules for a few ticks under the burst.
- When a phase interrupts the ring or the eight, the chain has no time to draw itself in: it burns away where it lay, under
  small licks and the burst.
- The drawings do not change colour at each phase; only the beam, the pillar and the light on the floor still turn blue.
- The rising embers are the falling drawing turned upside down.
- `get_up` is not used: no state of the stun ends on the floor.
- Judged from one film with one player, one with two, their sheets and frame-by-frame closeups of each attack and each change;
  not played by hand.

### Attacks without a drawing of their own (for the artist)

- glare: for now `embers` held on tick 24.
- sweep, ring, eight: the joints, as the card asks.

## Third round of repairs (cards/repairs_3.md)

1. After a lunge the body pulls itself up to the head in 28 ticks, and slithers the last 110 px home in 20 more.
2. The teeth travel with the danger: each picture of the lunge is shown when the danger gets there, and stretched to it (0.6 to 1.12 of its width). Looked at in single pictures.
3. The head of the chain has the narrow white eye under a burning brow, an orange lip, and plates on the skin like those of the drawings.
4. The chain comes out of the fire joint by joint, only as much of it as the head has travelled.

Only the pictures changed: the bot wins 16 and 16 of 24, as before.
Weak points: for the 20 ticks of the way home the head you see is up to 110 px behind the box that takes the blows. In the sweep the plates sit in a line down the middle. The chain is still simpler than the drawings.
`check` GREEN, film looked at (one picture every 3 seconds). Not played by hand, sounds not listened to.
