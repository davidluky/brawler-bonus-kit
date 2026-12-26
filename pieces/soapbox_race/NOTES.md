# Soapbox race

Made by Claude (AI).

A bathtub against a wine barrel down a steep street, to the lake. UP and DOWN change lane, GUARD or RIGHT crouch (faster, but slow to
steer and no hop), JUMP hops, LEFT brakes. Coins 50, bumping the other from behind 300, first over the line 500 (more if needed to stay in front), second 200.

Two choices about the card:
- Distance gives no points of its own. It pays through the 500 for the first over the line, so the stage score stays easy to read.
- The cart behind is pulled along a little, and never falls out of the picture. The start cannot decide the race.

## Measured

- 60 matches with the bots: 30 to 30 with two players; alone, the bot wins 26 and the rival 34. Standing still never won (0 of 30).
- Films were watched as contact sheets and one closeup. The sounds were never listened to, and nobody has played it by hand.

## Against BAR.md, honestly

- Good: far roofs, houses, street and crowd run at four paces; the next part to fall rattles first; every bump has arrows before it.
- Good: the moment to show a friend is the last ramp, about second 21, both in the air over the line with the carts coming apart.
- Weak: when both carts share a lane they cover each other, and the one behind is hard to read for a moment.
- Weak: a driver who crouches is mostly hidden by the tub or the barrel.
- Weak: the crowd is one figure in four colours, and the grass under it is flat.

## Repairs (round 2)

- The first cart over the line wins, always (`_won`, from `place`). The prize at the line settles the points: the first gets 500, or more if
  that is what it takes to end in front; the second gets 200, or less if the first already landed and 200 would pass him. Both leaving the
  ramp on the same tick: the one further ahead is first; level, both are first and both cheer, and no wheel drops on anyone.
- Proof (script outside the repository): 60 matches of two bots, seeds 1 to 60: place 1 stands and jumps and has the higher score in 60 of 60
  (before: 46 of 60, the worst a first cart 1950 points behind). Alone against the rival, seeds 1 to 60: 60 of 60 (before: 43). Smallest lead
  of place 1 after the repair: 50. One forced dead heat (both level at the same speed in lanes 0 and 2): both leave on tick 1327, places 1 and 1,
  two cheering drivers, no bonk (before: places 1 and 2 by the order of the loop, and the one placed second won on points).

## Next

Different people in the crowd, a second kind of house, a dog that runs beside the carts, and a street that bends before the lake.

## Three and four

Everybody against everybody, as many lanes as carts: three lanes with three (as before), four with four.

- **Two new carts.** The door of an old fridge (a plaster penguin, a shelf with a carton of milk, the lamp still on, magnets) and
  half a boat (a gull, a sail, a bow with a lantern). They fall to pieces in the same six steps as the bathtub and the barrel.
- **Room.** Carts side by side push each other apart along the street, so four of them make a row and not a heap. The camera and the pull of
  the one behind allow 470 px between first and last (330 with two). The carts keep their size.
- **Street.** With four lanes one or two are open where two lanes used to be closed; one more crate where crates follow each other.
- **The line.** 500, 200, 100, 50. The first over the line always ends with the most points, as with two; if several leave the ramp on one
  tick, the one further ahead is first. Each place stops at a spot of its own; one stands and cheers, the others get their lost wheel.
- **Fair.** Lanes turn with each race; all bumps of a tick are seen first and then land; the bot has a new rhythm in each race.
- **Wins by place**, races of the bot. In `check` (24): three 8, 9, 7; four 5, 4, 10, 5. In 80 others: three 35, 26, 19; four 19, 20, 23, 18.
- **One and two did not change.** `check` before and after: 26.5 s and 26.4 s, bot 3950, standing still 500. Twelve races each with one and
  with two, bots and random buttons, compared tick by tick with the old piece (chance, points, sounds): identical.

Weak points: after a bump two carts can still overlap for about a second. With three, the first place won more often in the 80 races (35 of 80).
The bots were watched on film; nobody has played it by hand with four.
