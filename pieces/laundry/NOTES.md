# laundry: Runaway laundry

Bonus stage, Rio, one or two players, 26 s of play and 2.8 s of ending.

## What I made

Two clotheslines cross the street, full of shirts, socks, towels, shorts, a sheet and one enormous pair of trousers. Each fighter
carries an empty wicker basket on a cloth ring on the head, the way washerwomen carried the washing down the hill.

Four gusts, each one announced about 1.3 s before it arrives: the palm on the upwind corner thrashes, wind streaks and pink petals
come in, the clothes on the lines fill with air and the lines lift. Then the front crosses the street, tears pieces off the lines and
brings more from the rest of the hill. Gusts alternate sides and get stronger and fuller in three steps; the fourth is the climax.

- **Catch:** walk under a piece. Everything holds for 2 ticks, the piece flashes white with a burst, then folds itself in two and lands
  in the basket with a squash. Points per piece (sock 50, shirt, towel or shorts 100, sheet 200, trousers 1000).
- **Socks:** two of the same colour roll into a ball in the pile: PAIR! +250.
- **Sheets and the trousers** must be grabbed: punch or kick to reach up (the arm goes up over the basket), or jump into them.
  Stay under one without reaching and you become a walking ghost: blind, arms out, stumbling sideways, unable to catch, until you
  shake it off (mash a button) and it flies off again, catchable by the other player.
- **The pile** is a spring: every start, stop, landing and gust makes it lean, and a taller pile leans more. Too far and it falls on the
  street (OOPS!). The points stay; the pile starts again.
- **The end:** the last gust strips the lines, and last of all the trousers, legs blown up like balloons, sail over the street.
  At 26 s the bell rings, everyone cheers, and the pile on each head is counted from the bottom up, 100 a piece (200 a pair), with a
  running number beside it; then clothes pegs and paper burst from every pile still standing.

All cloth is a small grid that is bent by code: a wave runs down it, ripples run across it, air puffs the middle and gathers the length,
the wind shears the loose end sideways, and each point is lit or shaded by its slope, so folds come and go. Hanging cloth is pegged at
the top; flying cloth has a free leading edge that ripples and domes. No shared drawings are used: the kit has no laundry, basket or
clothesline drawings, so everything is made by code.

The bot chases the piece it can reach first, prefers big pieces, reaches for any sheet over its head except now and then (so the film
shows a ghost), and does not start or keep a run that would push a tall leaning pile further. With two players each bot keeps to its
half of the street.

## The bar (seconds are from the two-player film, `bash kit.sh film laundry`)

1. **Readable in two seconds?** Yes. 0 to 1 s: full lines and empty baskets on heads. About 2.3 s: the first shirt is caught, flashes,
   folds and drops into the basket, a number rises. Sheets and ghosts are learned the first time it happens, without words.
2. **Announced?** Yes. Every gust shows itself in the palm, the streaks, the petals and the filling washing for about 1.3 s before the
   front (for the second gust: 6.4 to 7.75 s). A falling sheet has a big shadow on the floor. A pile that will fall leans more and more
   first.
3. **Eye knows where to look?** Mostly. Between gusts yes; in the last gust (21 to 23 s) there is a lot of flying cloth at once and the
   eye has to choose. This is the weakest line.
4. **Each hit has weight?** A catch holds 2 ticks, flashes white with a burst, then the piece folds and the pile layer squashes; the
   sound is on that tick. The trousers hold 6 ticks with a shake (23.3 s). Being draped holds 3 ticks and shakes. A topple throws every
   layer out with its own spin and shadow (21.4 s).
5. **No constant slides, no one-frame changes?** Cloth eases into the wind and falls with drag; the fold to the pile eases along an arc
   and swells; layers overshoot when they land; the pile lean is a spring. The fighter's own walk and the reach pose are the kit's.
6. **Shadows, squash, dust?** Every flying piece has a shadow that shrinks with height; cloth that lands squashes flat and puffs dust;
   tumbling layers from a fallen pile have shadows.
7. **Loose parts arrive late?** Yes: the pile lags the body, the ghost's folds and hem swing behind its stumble, the loose ends of the
   hanging washing follow the line.
8. **Strong silhouettes?** Shirts, socks, shorts and the trousers read filled black. The sheet in the air reads as cloth but its outline
   is plainer. Ink outline, smooth two-way shading, light from above-left.
9. **Belongs to Rio?** The washing hangs across the street of the arches with the hill houses behind; cloth colours are taken from the
   background (bougainvillea pink, tram yellow, sea blue, leaf green, terracotta); palms frame the top corners; the wicker basket on a
   cloth ring is the washerwoman's way of carrying.
10. **No plain rectangles for real things?** The cloth is all bent meshes. The folded layers in the pile are the closest to plain
    rectangles: each has a lit top, a fold line, a rounded edge and stripes, but they still read a little like books.
11. **The end is bigger than the beginning?** Yes: one sock pair at 2 s, the strongest gust with the trousers at 22 to 23 s, then the
    counting with a running number and a burst of pegs and paper.
12. **The moment to show a friend:** the walking ghost (18.7 to 19.7 s), or the trousers caught overhead (23.3 s).

## What I would do next

- A carrying pose for the fighter (both hands up holding the basket) and a reaching pose: the kit's fighter has neither, so the idle
  fists show under the basket and the reach uses the cheer pose. These would be the first poses to ask an artist for.
- Shared drawings for a wicker basket, folded clothes and the trousers would help line 10; until then they stay code.
- Thin out the last gust a little, or dim pieces far from the fighters, for line 3.
- Judge the sounds by ear and play it by hand: it was tested with the bot, the check and the pictures only.
- The idle player catches what falls on them (1200 against the bot's 4200 in the check): standing still never wins, but it is not zero.

## Third round of repairs (cards/repairs_3.md)

1. The bell, the cheer and the end of the ghost ask for `s.t >= PLAY` once (`s.rung`); the sound before each gust is counted the same way. *Proof:* 10 of 10 games with a freeze forced on the last two ticks.
2. The mate of a sock is looked for when the sock lands. *Proof:* two socks caught 0 to 14 ticks apart made a pair 20 times out of 20.
3. The nearest one takes the piece; on a tie they take turns (`s.lead`). *Proof:* 6 ties and 4 pieces nearer to player 2 gave 3 and 7.

Weak point: a second sock caught while the first still flies is drawn flying to the top of the pile, not to its mate; the pair shows when it lands.
`check` GREEN, film looked at (one picture per second). Not played by hand, sounds not listened to.
