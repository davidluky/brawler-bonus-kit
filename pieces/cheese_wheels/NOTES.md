# Runaway cheese (bonus stage, Porto Alegre)

Made by Claude (AI).

A colonial cheese cart from the hills has broken at the top of a cobbled slope on the waterfront by the Gasometro. Its tailgate
swings open on one hinge and the wheels of cheese roll down into the street, one after the other. The giant wheel sits in the cart
from the first second, and everybody can see that it will come last. One or two players, 27 seconds of play and up to 3 of cheer
(the check measures 29.3 s alone and 28.9 s in pairs).

- 0.2 s: crack, the tailgate snaps open and swings like a pendulum; splinters and dust.
- 0.8 s: the first wheel creaks at the lip of the cart and rocks there for half a second, its shadow already on the cobbles below.
  Every wheel does this before it comes: a creak, a shadow, a rock on the lip, then the thud on the slope.
- 1 to 7 s, step 1: small yellow wheels, one at a time, slow. Kick them back up the street.
- 7 to 14 s, step 2: the cart lurches and a board cracks. Big red-waxed wheels join in, heavier and faster. Jump them; a big one
  that meets a fighter on the ground knocks the fighter back, and a kick on it only bonks.
- 14 to 18.5 s, step 3: the cart lurches again. Trains: a big one with a small one close behind, or two small ones in a row.
- 19 to 20 s: the cart creaks and shakes, the giant rocks in it.
- 20 s: the cart tips, the giant rolls over the lip and drops on the slope: boom, the street shakes, dust. It is 200 px tall, taller
  than a fighter (182), and rolls faster and faster.
- 21 to 25 s: stand in front of it and hold toward it: the body goes flat as a plank, the back leg straight, the feet scrape and
  leave skid marks. Punches and kicks take more speed off, each with a heavy thump and a hit-stop. A number above it counts what
  has been taken off.
- Stopped: it rocks on the spot, wobbles faster and faster, and falls flat on its back. BAH! Not stopped: it rolls out of the
  street with what it was worth so far.
- Then each player walks to a place of their own beside the flat wheel and cheers. It is a shared stage, not a match: everyone
  cheers.

## Play and scoring

- A small wheel kicked forward flies back up the slope and drops into the cart: plop, +100.
- A wheel kicked back up the street that meets the next one coming down: clack, TCHE!. A small one is flipped into the cart too
  (+200), a big one is knocked over and falls flat (+300).
- The giant is worth as much as it was slowed down: the speed taken off it, times 1000 (about 3300 when it is stopped). The points
  go to each player in the share they braked it.
- A wheel nobody kicks bumps the shins, hops back, wobbles like a coin and falls flat. Nothing is lost but the points; there is no
  death. Standing still scores 0.
- Two players: wheels come about a quarter more often, and each pusher pushes 0.6 of what one pusher alone does, so the giant takes
  about as long with two as with one.

## Harder in three steps

1. Small wheels only, one at a time, about every 1.5 s, at 2.2 to 2.6 px a tick.
2. From 7 s (the cart lurches, a board cracks): four in ten are big red ones, 2.5 to 3.1 px a tick, every 1.0 to 1.3 s.
3. From 14 s (the cart lurches again): trains of two, faster (2.9 to 3.4), and the knocks become likely. Then the giant.

## `bash kit.sh check cheese_wheels`

GREEN. Frame time about 1 ms alone and in pairs (95 of 100 frames, limit 4.0); saved state 5.9 KB alone, 11.0 KB in pairs.
The bot scores 6177 alone, standing still scores 0. It ends by itself and random buttons do not break it.

## Against BAR.md, honestly (seconds of the final film, two bots)

1. Readable in two seconds: yes. The tailgate cracks open at 0.2 s, the first wheel rocks at the lip at 0.8 s and rolls straight at
   the fighters; the first kick at about 3.3 s sends it back into the cart with +100. The giant is in the cart from the start, so
   the end is promised.
2. Announced: yes. Every wheel rocks on the lip of the cart for half a second with its shadow below before it rolls, and lands with
   a thud. The steps are announced by a crack and a lurch of the cart (7.0 s, 14.0 s), the giant by a second of creaks and a
   shaking cart (19 to 20 s). Nothing comes from behind: everything comes from the cart on the right, in front of the players.
3. One thing at a time: mostly. In step 3 (14 to 18 s) there are up to five wheels, the cart, numbers and crumbs at once, and two
   TCHE! numbers can sit on top of each other by the cart (10.7 to 11.0 s).
4. Weight: a kicked wheel stops 4 ticks, squashed and white on the foot, then hops back (16.6 s); knocks stop 5 ticks, blows on
   the giant 3, the giant's landing 3 and its fall 4, each with its sound on that tick and a shake. Yes.
5. Motion: rolling always matches the distance: on the ground the angle of each wheel moves by the path it rolled, longer on the
   slope; in the air it keeps its spin. A wheel going over rocks like a coin, faster and faster, before it falls flat (the giant:
   24.7 to 25.6 s). The pushers lean into the push over about 6 ticks and out of it over 14. The tailgate swings and settles.
6. Floor: every wheel and fighter has a shadow, landings raise dust, the giant squashes when it lands and when it falls, the
   pushers' feet raise dust and leave skid marks (21.3 to 24 s). Yes.
7. Late parts: the tailgate swings after the crack, crumbs and splinters fly after each hit. The fighters' cloth is the kit's.
   Partly.
8. Silhouette: a wheel reads as a wheel in black, the cart has its big spoked wheel and sideboards. The cheese is drawn by code with
   an ink outline, rind, lit paste, holes, the round stamp of the dairy and, on the giant, an old crack.
9. City: the waterfront and the Gasometro chimney of the background; the cart is painted in the red, green and yellow of the flag of
   Rio Grande do Sul, and it carries the colonial cheese of the hills above the city. The shout is TCHE!.
10. No plain shapes: the wheels have rind, holes and a stamp, the big ones a red wax coat, and a flat wheel is a thick drum with its
   top showing. But none of it is a shared drawing (see below).
11. The end is bigger than the beginning: small wheels at the start, a wheel taller than the fighters at the end, both players
   pushing it and the whole street shaking. Yes.
12. The moment to show a friend: 21.3 to 25.7 s, both fighters flat against the giant wheel with their feet scraping, the number
   climbing over it, then the wobble and the fall: BAH! (25.7 s). A close second: a wheel kicked up the street that knocks the
   next one into the cart, TCHE! +200 (15.7 s).

## Drawings that do not exist yet

Nothing in `art/props/*/list.json` fits this piece, so everything below is drawn by code. A big thing in front, the giant above
all, would look much better as a shared drawing. Sizes in pixels of the game:

- `cheese_small`: a small colonial cheese wheel, yellow rind, 42 x 42, seen from the side (it rolls).
- `cheese_big`: a big wheel in red wax, 64 x 64.
- `cheese_giant`: the giant wheel, 200 x 200, rind, holes, a stamp and a crack.
- `cheese_giant_flat`: the giant lying flat on its back, about 230 x 80, its top showing.
- `cheese_flat`: small and big wheels lying flat, about 50 x 16 and 72 x 22.
- `cheese_cart`: a colonial cart with one big spoked wheel and sideboards, open at the back, about 150 x 110, and its tailgate
  apart (about 70 x 45) so that it can swing.

## Weak points

- Nobody played it with a keyboard. Pushing is "hold toward the wheel", and blows add to it; whether that feels like effort with
  real hands is not known.
- Nobody listened to the sounds: they are made by numbers (creak, crack, thud, thump, roll, kick, plop, knock, bonk, tok, squish,
  flop, boom, strain, bell, cheer).
- The two pushers stand one behind the other in depth and overlap on screen (21 to 25 s): both read, but they make one knot.
- The flat giant can lie over a wheel that was already flat, and a late +100 can show on the giant's face for a moment (about 20 s).
- In pairs the far player often waits at home while the near one takes the wheels; the bot is simple.
- The cheese and the cart are drawn by code (see the list above). The fighters have no pushing pose: the lean is a tilt of the
  whole fighter.

## Next

The shared drawings above, a pushing pose for the fighters, and a look at whether step 3 is too busy with two players.

## What changed in the last pass

- The giant now reaches its lane (y 420) before it rolls. Before, it rolled at y 408, so the near player of a pair stood just outside
  its reach and never pushed.
- Two pushers each push 0.6 of one, so the giant lasts about as long in pairs as alone (about 3.5 s instead of 1.3 s).
- Events that a hit-stop could cover (the first crack, the two steps, the second wheel of a train, the bell of the end) use `>=`
  with a done flag instead of `==`.
- When both players kick the same wheel on the same tick, a fair draw says whose it is, instead of the first in the loop.
- At the end each player walks to a place of their own beside the flat wheel, one behind the other, before they cheer.
- In pairs the bot splits the street by depth (far lanes, near lanes) instead of standing one behind the other in x.

## Third round of repairs (cards/repairs_3.md)

1. The guard only holds his place: it slows the giant a little, never under 1 px per tick, and gives no points. *Proof:* one or two who only guard: 0 points and the giant rolls away. The bot still stops it (about 3300 points).
2. Squeezed at the left end, a fighter steps aside in 12 ticks, away from his friend. *Proof:* largest change of depth in one tick 5.0 px, and the two never came closer than 40 px.
3. The big red wheel hits everybody in its way. *Proof:* 10 of 10.
4. When the oldest skid mark leaves, both indexes move with the list. Read, not measured.
5. At the end they walk round the fallen giant on the near side. *Proof:* 10 falls near the left end: no tick inside the giant, and both cheer.
6. The creaks are counted, so a freeze cannot skip one.

Weak point: in item 2 the side step uses the walking drawing; there is no drawing of a roll.
`check` GREEN, film looked at (one picture per second). Not played by hand, sounds not listened to.
