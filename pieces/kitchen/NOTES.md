# Flying pans (bonus stage, Salvador)

Made by Claude (AI).

A blue enamel stove gone mad stands at one end of the market and throws its kitchen across the square. Black iron pans
come spinning with a dark mark ringed in ink and cream teeth on the floor where they will land: punch them and they ring,
fly home and dent the stove, which goes white, shows crossed eyes and leans back. White trays come with tall steam and
food you can see from afar (acaraje with shrimp, moqueca in its little clay pot, tapioca rolls): stand on the green and
cream cloth that marks their landing and hold guard, and the tray lands on your head, on the rolled cloth the baianas
carry their trays on. The food floats off on the way down and lands back a moment after the tray. Trays stack, the stack
sways late behind your steps, and too much sway throws the top one off. Walk the stack to the lace table at the back
to serve it: 50, 200, 450, 800 for one to four trays. A pan that hits a hero who neither punches it nor guards knocks them
back and spills the whole stack.

It gets harder in three steps (0-8 s, 8-16 s, from 16 s): the stove throws faster and leaps to the other side of
the market after every few throws; with two players it throws two at once from the second step. At about 21.5 s it turns red, swells and
squeezes out a great clay pot of stew, which flies out of the picture. A gold ring of dashes closes in on the middle of
the square, beating faster, with a growing shadow and a falling whistle. Whoever stands in it with guard up when the pot
lands holds it over their head: +1000 each, the stew jumps, sparks, the cheer, and the stove falls asleep with its
tongue out. One or two players work together on one score.

`bash kit.sh check kitchen`: GREEN. Frame time 0.64 ms with one player and 0.93 ms with two (95 of 100 frames), on a
machine where the example bonus takes about 0.5 ms. The stage lasts 27.5 to 27.9 s; the hit stops hold the clock too,
so the pot always gets its full time. In my own runs of the bots with two players, they catch 8 to 10 trays and send
back 4 to 9 pans a match, and score between 4500 and 5200 with the pot.

## Against BAR.md, honestly

Seconds are of the last film with two players (`bash kit.sh film kitchen`, about 28 s).

1. Readable: mostly. The first pan flies at 1 s with its mark, the first tray at 3.7 s with its cloth; full and empty
   never look alike (white, steam and food against black iron). What punch and guard do is learnt by trying: nothing
   on screen says "guard" for a tray, and the first thing thrown is always an empty pan.
2. Announced: yes. Every throw has its landing mark for about 1.5 s before it lands; the stove crouches for 14 ticks
   before each leap (7.3 s); the pot is announced by the red, swelling stove (22.7-23.3 s), then the ring, the shadow
   and the whistle (23.7-25.2 s).
3. One thing at a time: in the first step yes. From about 16 s, with two players, up to four things are in the air and
   pans lie rolling on the stones; the marks keep it playable, but the eye wanders.
4. Weight: a struck pan stops for 4 ticks, goes white, rings in arcs of light and flies home (2.3 s); when it hits, the
   stove flashes white, crosses its eyes, leans back and keeps a dent, with a 2 tick stop. A catch stops 2 ticks, the
   stack dips, the top tray hops and dust rises at the feet. The pot stops the stage for 5 ticks with a flash, shake
   and gong (25.3 s). Weak: the hero's own body does not react to a tray landing on the head (the kit's poses only).
5. Motion: the stove crouches, leaps on an arc and lands squashed with dust; the stack sways like a spring; served trays
   ease to the table; the pot falls faster and faster. The struck pan flies home at a constant speed along its arc.
6. Shadows: everything in the air has a shadow that shrinks with height; the stove, the pans on the stones and every
   catch raise dust; dropped food leaves a stain that fades.
7. Late parts: the stack sways behind the body, food lifts off the tray and lands back late, steam bends, the chimney
   smokes, the head band trails.
8. Silhouettes: pan (round with its handle), tray with tall steam, stove with crooked chimney and claw feet, pot with
   handles all read filled black. The pieces of food are small (12 to 20 px), and at the pot the two heroes overlap.
9. City: acaraje, moqueca in clay, tapioca, the lace table with its scalloped hem, the rolled cloth on the head, the
   blue enamel and terracotta taken from the houses and the street behind.
10. No plain shapes: mostly. The oven door that is the stove's mouth is still a rectangle with teeth, the trays served
    on the table are small, and the stains are rough circles.
11. The end is bigger than the beginning: yes, the pot is the biggest thing in the piece and it lands on the hands of
    both players.
12. The moment to show a friend: 25.1 to 25.8 s, the great clay pot drops out of the sky onto the raised hands, flashes
    white, the stew jumps and 2000 rises.

## Weak points

- From 21.5 s to 25.2 s there is nothing to do but walk under the ring and hold guard: almost four seconds of waiting.
  It is suspense with the swelling stove and the whistle, but it is long.
- Guard is the only way to catch, and nothing teaches it except the cloth on the floor. A child will punch the first
  trays and see them splat.
- A tray that falls on a hero without guard just lands on the floor; only empty pans hurt.
- Two players share one score, as a cooperative bonus stage; it is not a versus game.
- At the end the two heroes stand 104 px apart under the pot and partly overlap.
- I looked at six films with two players and one with one player, their contact sheets and close-ups of strikes,
  catches, the stove's leap, the pot's launch and its landing; I did not play it with a keyboard.

## Next

A first tray that comes slowly toward a standing hero to teach guard, a shorter wait before the pot (or pans still
coming while the ring closes in), a squash of the hero's own body under a full stack, and drawn dishes on the table in
place of the small trays.

## The shared drawings (props_party)

- A tray is `tray`, as wide as the old one; the three dishes stay by code on top of it, floating off and landing as before.
- The great pot is `big_pot`, standing on its underside like the old one, as wide with its handles, turned when it leans
  and flashing when it lands on the hands. It has a lid, so the stew can no longer be seen: the food only shows when the stew
  jumps, leaping above the lid, and the steam rises from the lid. The old pot was a clay pot of stew; the drawing is a metal
  stock pot.
- A pan is `pan` only when it has stopped on the floor and fades away; every pan that spins in the air or flies home stays
  by code, seen from above, as the card asks.
- Rules untouched: the bot scores 2500, as before the change.
## Repairs (nice to have)

- The last throws later (`piece.gd` 135, with 167): the stove keeps throwing until half a second before it swells, and the throws of its last two seconds are always pans, so nothing new sits on a head after the stacks are served. Proof, 30 seeds with the bots, script outside the repository: from the last thing coming down to the pot landing, 3.0 to 3.6 s before, 1.7 to 2.1 s after with one player (3.3 to 3.8 s, now 2.0 s, with two); every hero still gets under the pot in time (30 of 30, 60 of 60).
- The pot that got away (`piece.gd` 390 to 393): when nobody holds it, both make a small shrug (shoulders up, palms out, drawn by `_shrug`) for 46 ticks, then cheer. When it is held, the ending is as before. Proof: two films, the usual one (held) and one with a bot told for this film only to stay away from the pot; I looked at the shrug at full size.

## Small repair

- The shrug when the pot gets away: both elbows bent the wrong way, so an arm crossed the face. They now bend as in the kit's own fighter and in `coconuts` (`_shrug`, the last number of the two arm joints, 1 to -1). Only the drawing changed. Proof: the same ticks of the shrug side by side, before and after.
