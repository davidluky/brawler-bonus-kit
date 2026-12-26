# The conveyor (bonus, Santos)

Made by Claude (AI).

Two belts run out of two sheds on the quay of Santos and meet at a pallet in the middle. Before each thing comes out, the
lamp on its shed turns red (a crate with a big red cross: break it) or green (a coffee sack: let it pass). Sacks that ride
to the end tip over and pile up on the pallet; eight make a full pallet and a crane lifts it away. A crate nobody broke
falls on the pallet and crushes a sack that was already safe. Punching a sack tears it and the beans pour out. The belts
speed up twice (sirens at 7 and 14 s, and some crates get steel straps that take two punches or one kick). At 20 s the
belts die down and a forklift leaves a double load of giant crates; when both burst, a huge cup of hot coffee stands there.

Points: 100 a crate, 50 a whole sack, 200 a full pallet, 500 for ten clean in a row, 20 a hit on the double load and 300
each time one of its crates bursts, plus 50 for every second left. A torn sack costs 50.

`bash kit.sh check conveyor`: GREEN. The bot scores 2940; standing still scores 450 (the whole sacks still arrive).
Frame time in check: 0.99 ms alone and 1.25 ms for two with the shared drawings (1.20 ms for two before, same machine).

## Shared drawings (props_harbour)

Used through `Kit.Art`, from `art/props/harbour/`: `crate_target` (whole crate), `crate_split` (a strap crate after one
punch, and the giant load once it cracks), `coffee_sack` (on the belt and in the pile), `coffee_sack_torn`, `belt`,
`spreader` (only the part that holds the pallet), `plank_1`, `plank_2`, `plank_3`.

Stayed code, because it tells the player something or moves:
- the rubber of the belt and its seams that ride along, and the bolts that turn on the rollers (the drawing stands still);
- the red target painted back over `crate_split`, at the same place as on `crate_target`, so a cracked crate still says
  "break it"; the steel straps; the extra cracks that count the hits on the giant load;
- the white flash of a hit (now a bright tint of the drawing, so the red target shows through it);
- the sag and lean of a sack on the rollers (a squash and a skew of the drawing), the squash of a sack that lands,
  the flattening of a torn sack, the red bits of target on the flying planks, every shadow, bean, straw and dust;
- the pallet, the slings and the cable of the crane, the sheds and their lamps, the forklift, the cup.
- The green bean stencil of the old sacks is gone: the drawing has none, and it told the player nothing that the
  sack shape does not.
- The belt drawing is 290 wide; it is scaled to 302 so that it fills the visible belt from the shed to the pallet.
- In the film the bot kicks the strap crates, so the split crate with its painted target shows on the giant load only;
  on the belt it shows when a strap crate takes one punch.

## Against BAR.md, honestly (seconds from the two-player film)

1. Readable: yes, 0-2 s: the red lamp and the red cross on pale wood say "break it", the green lamp and the sack say
   "leave it".
2. Announced: each thing is announced by its shed lamp before it comes out; the two speed-ups by a siren; the forklift by
   beeps (about 20 s).
3. One thing at a time: not quite. Two belts run at once, one on each side, so the eye goes left and right. With two
   players each takes a side, which helps.
4. Weight: a crate stops for 4 ticks, flashes, leans away, then throws planks and straw. A torn sack folds and spills beans.
   I softened the white flash on the giant double load (it hid the red cross for most of the last seconds, 22-26 s).
5. Motion: rollers and belt turn, sacks sag and wobble, things tip over the end of the belt in an arc.
6. Shadows: fighters, the forklift and the double load have them; falling sacks squash on the pallet and beans bounce.
7. Late parts: beans, straw and the empty sack cloth arrive after the hit.
8. Silhouettes: crates and sacks read well; the coffee leaf printed on the sacks is small.
9. City: the port of Santos with its cranes and stacked containers, coffee sacks on the quay, the colours of the background.
10. No plain shapes: crates have planks, a lid and straps; the cup is simple, close to an oval and a handle.
11. The end is bigger than the beginning: the forklift, the giant double load, the bursts and the cup with its rays.
12. The moment to show a friend: about 26.7 to 27.3 s, the last crate bursts and the huge steaming cup stands there.

## Weak points

- Standing still still scores 450, because whole sacks reach the pallet on their own. It never finishes the stage, but
  it is not zero.
- The fighters stand in front of the belt, so now and then a crate is half hidden behind a body for a moment.
- The bean drawn on the cup is a plain mark; it is not a brand, but it could be read as a logo.
- I looked at three films (two players twice, one player once) and the contact sheets; I did not play it with a keyboard.

## Next

A clearer coffee print on the sacks, a little more room between the two belts' things so the eye can rest, and a cup
with a real saucer pattern and steam that curls.

## Repairs (round 2)

- The freeze of a blow no longer skips an event (`piece.gd` 70 to 73): during the hit-stop the clock of the stage waits too
  (`s.t -= 1`). A freeze begun on each of the 8 ticks before the event, one run each (1 and 2 players, seeds 1 and 7):
  the double load becoming solid (tick 1330) and the motor of the forklift (tick 1235) now happen in 8 of 8, and the bots
  then break both crates in 8 of 8; before, with a freeze long enough to cover the event they failed in 8 of 8, with the
  freeze of a blow (4 ticks) in 3 of 8. The belts no longer leave a crate halfway: with a blow every 12 ticks between the
  last thing out (1130) and the stop of the belts (1235), something stayed on the belts in 50 of 100 games before (55
  things), 0 of 100 after (plain bot games: 0 of 100 before and after). The stage now lasts 29.3 s with one player and
  31.1 s with two in `check`. Measured with a probe kept outside the repository.

## Repairs (nice to have)

- Standing still made about 450 points from whole sacks (`piece.gd` 191): a whole sack now pays its 50 only to a side that worked, that is, broke a crate on its belt and let no crate fall on the pallet since (`s.worked`, set at the crash, cleared at `_crush`; alone there is one flag, as there is one score). Proof, 30 seeds: standing still 1p 350 to 550 (median 450), now 0; 2p 800 to 1050, now 0. Bots 1p median 2940, now 2890; 2p median 5430, the same.

## Third round of repairs (cards/repairs_3.md)

The sack leans to the side of its wobble again: one sign in `look.gd`.

Weak point: the sign comes from the card and from reading the code; in the film, at one picture every 3 seconds, the lean is too small to judge.
`check` GREEN, film looked at (one picture every 3 seconds). Not played by hand, sounds not listened to.
