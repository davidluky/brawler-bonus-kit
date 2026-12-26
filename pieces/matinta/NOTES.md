# matinta: the Matinta, boss of Salvador

## What I made
An old woman of the market street who is also a dark bird. She is small, bent and quick, in a plum shawl with a feathered
fringe, a blue skirt with white dots, a red head cloth and a straw broom she leans on. The shawl is her wings: every change
from woman to bird is a blend of the same body (`s.bird`, `s.wing`), never a cut. She is drawn fully by code; there is no
shared drawing for her in `art/bosses/`.

- Entrance (132 ticks): a two-note whistle, a bird glides in, grips the awning edge, folds the wings into a shawl and nods.
- Six attacks, each warning 28 to 54 ticks in the body: whistle (guard or change lane), dive (step away), feathers (stand
  between them or guard), broom hops (jump or step away), shawl thrown over a lane (phase 2, change lane), night skim
  (phase 3, jump or change lane).
- Phases: 1 she lives on the roofs and comes down to hop; 2 she stays on the street and throws the shawl; 3 the street goes
  dark, only her yellow eyes and the whistle show, and she is a bird most of the time.
- Weakness: shutters open and a steaming cup appears on a sill. She flies to it too. Reach it first and she comes down,
  bows with both hands out and waits, off guard, taking double. If she reaches it first she drinks and gets some life back.
- Defeat (400 ticks): she takes a cup at last, sits on the curb, drinks with closed eyes, nods, and flies away slowly. The
  empty cup stays.

## Poses for the artist
| name | what the body does | ticks |
|---|---|---|
| intro | bird glides in, flaps, grips the awning, wings fold into a shawl, she stands and nods | 132 |
| perch | stands bent on the awning edge, leaning on the broom, fringe lifting | loop 90 |
| walk | small quick steps, broom taps every 20 ticks | loop 40 |
| fly | shawl spread as two wings, skirt folded into a tail, broom in the feet, flap every 18 | loop |
| land | feet first, wings back to brake, squash, wings fold into the shawl | 16 |
| whistle | two fingers to the lips, leans back, cheeks fill 30 ticks, forward snap | 74 |
| dive | crouch on the edge, wings open 24 ticks, drop head first in 12, squash | 58 |
| feathers | shakes like a wet hen 28 ticks, five feathers come off | 64 |
| broom | sits sideways on the broom, three hops of 30 ticks, knees tucked | 112 |
| shawl | hands over the head, shawl whirls 30 ticks, thrown, yanked back | 100 |
| night | climbs out of the picture in 30, eyes only, skims the street low | 146 |
| ask | bows before the one with the cup, both hands out, patient eyes | 150 |
| snatch | hand darts out, a wink, drinks in one go | 32 |
| sip | both hands round the cup, eyes closed, small sips | 80 |
| hurt | white 4 ticks, leans away, shawl swings after | 4+ |
| phase | rises on her toes, shawl opens into wings, one long whistle | 70 |
| defeat | takes the cup, sits on the curb, drinks, nods, flies away | 400 |

## The bar
1. Readable: yes, the cup on the sill and her flying to it say "race her" without words; the whistle says where she is.
2. Warnings: every blow starts in the body 28+ ticks before (check proves 24+ and an answer in the corners).
3. One thing at a time: the weakest line. When both heroes crowd her on the street the three bodies overlap.
4. Weight: 4 ticks of stillness and a white flash on each hit, the shawl swings after.
5-7. Wind-ups on every move, squash on landings, the fringe and shawl arrive after the body.
8. Silhouette: a bent body, round shawl and broom read as an old woman; the bird shape reads in flight.
9. Salvador: market awnings, the window sills of the background, coffee, colours of the street.
10. The cup has a saucer, a rim and steam; the broom has straw.
11. The end (the cup at last and the slow flight away) is quieter but bigger than the start.
12. The moment to show a friend: the defeat, the last seconds of the film.

## What I would do next
Play it by hand; separate the bodies better when two heroes stand close to her; listen to the sounds.

## Shared drawings
There is no `art/bosses/matinta/` yet, so she is drawn by code. The poses above are the list for her drawing; a
`coffee_cup` on a saucer with steam (about 22 x 18 px) and an open `shutter` would help the weakness read too.

## Third round of repairs (cards/repairs_3.md)

1. When her mood changes while she drinks, the cup is over and the next one comes. *Proof:* 2 of 2 (before 0 of 2).
2. Facing left, her nose now points down in the dive, and every other pose that leans is right too.
3. In the night flight the blow and the bird start from the same place. *Proof:* 26 flights, never more than 12 px apart, one step (before 92).
4. When both reach the cup together they take turns. *Proof:* 19 to 21 in 40 (before 40 to 0).
5. The three little houses have a side wall, a cornice that goes round the corner, and a shadow on the pavement.

With more cups the bot won too easily, so her life is now 385 alone and 890 for two (was 372 and 860). Weak point: the houses are still narrow, like doors; windows of the painted street would be better.
`check` GREEN, film looked at (one picture every 3 seconds). Not played by hand, sounds not listened to.
