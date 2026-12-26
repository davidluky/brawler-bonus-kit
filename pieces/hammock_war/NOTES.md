# hammock_war: hammock war, a party game for two in Salvador

## What I made
Two striped Bahia hammocks hang from the same three posts under the market awnings. Each fighter lies on the belly with a
pillow, head to the middle. Kick (or jump) pumps the legs; punch swings the pillow.

- Each hammock is a pendulum with its own rhythm (about 1.6 s). A stripe on the floor in the fighter's colour shows the
  arc, and its middle lights while the hammock passes the bottom: a kick then throws it higher. The light follows the
  swing, never a clock.
- The middle post is shared: a big swing pulls the other hammock, ropes tighten on one side and hang slack on the other.
- A kick out of time makes the hammock wobble on its long axis (the warning). One kick too many out of time, or a hit while
  wobbling, rolls it over in a full turn: it closes round the fighter like a sweet in its paper, two feet kicking outside.
- A pillow lands only when both hammocks are high on the inside together; the pillow takes 10 ticks, so it is thrown before
  the top. No luck in any hit. 4 ticks of stillness, a flash, feathers burst and float down for seconds and stay.
- Points: 100 per pillow that lands, 300 if it turns the other over. Alone, the right hammock is the piece's own rival,
  points in `s.rival`.
- The end: the loser is wrapped like a sweet, the winner kneels up and bursts the pillow in a snow of feathers. On a draw both
  kneel up and burst their pillows (only the winner cheers; on a draw both do).

## The bar
1. Readable: the lit stripe under each hammock shows when to pump.
2. The wobble warns before a turn; a pillow is wound up over the head before it lands.
3. One thing at a time: the two hammocks meet in the middle and the eye goes there.
4. Hits: 4 ticks still, white flash, head snaps back, feathers.
5-7. Pendulum swings, the cloth sags under the body, ropes tighten and go slack, feathers fall slowly.
8. The weakest line: the fighters on their bellies are drawn by code and are small next to the hammocks, so faces read
   poorly.
9. Salvador: the market awnings and the colours of the background, Bahia stripes on the cloth.
10. The hammocks have stripes and a fringe, the pillows have corners and stitching.
11. The end (the burst pillow snowing over the square) is bigger than the start.
12. The moment: a full turn wrapping a fighter like a sweet.

## What I would do next
Play it by hand with two people; draw the fighters bigger; listen to the sounds.

## Shared drawings that would help (lesson 3 of STATUS)
The hammocks and posts are large shapes drawn by code in front of the backdrop. Drawings that would lift it:
`hammock` (striped Bahia hammock with fringe, about 170 x 60 px, one empty and one sagging with a body), `hammock_post`
(wooden post with an iron ring, about 24 x 380 px), `pillow` (about 40 x 26 px).

## Third round of repairs (cards/repairs_3.md)

Whoever wins in the middle of a turn, or of the unwrapping, rolls back upright in 8 ticks. *Proof:* bell at ticks 6, 18 and 30 of a turn: upright on the 8th tick after it each time.

Weak point: from an almost full turn, 8 ticks are fast; it reads as a snap.
`check` GREEN, film looked at (one picture every 3 seconds). Not played by hand, sounds not listened to.
