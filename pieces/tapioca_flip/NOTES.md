# Tapioca flip (party game for two, Fortaleza)

Made by Claude (AI).

Two painted tapioca carts on the beach walk of Fortaleza at sunset, teal boards with cream trim, the maroon diamonds of
the walk along the bottom, bobbin lace hanging from the counter and a cashew painted on the front. Each cook holds an
iron pan over a long clay trough of coals. The back hand shakes a sieve and white starch rains into the pan; it becomes a
grainy white disc, sets (the grains melt into smooth cream, a ring of light and a soft hiss say "now"), then takes golden
spots and steams more and more.

Hold any button: the cook crouches and shakes the pan, harder the longer they hold (2.2 s for a full shake), and the disc
slides behind the pan. Let go: the pan flicks and tilts, the disc flies. The longer the shake, the higher it goes, the
more it turns forward and the longer it is away. It bends in the air (edges hang while it rises, flap up as it falls).
A ring of the cook's colour on the counter marks where it will land and a shadow tightens under it, so the landing is
read from the start; walk the pan under it. A full shake leaves the top of the screen for a moment (a marker of the
cook's colour waits at the top edge) and the cook follows it with a hand over the eyes and a round mouth; the other cook
leans back and watches it too.

- Caught: it slaps flat with a white flash, the pan dips, the edges flap and settle, steam puffs, coconut rains on it,
  it folds in half and slides onto the plate. **1 point, plus 1 per full turn in the air** (2 to 5). Three turns or more:
  the whole stage holds 4 ticks and a gold burst shines.
- Too soon (let go before it has set): it falls apart in the air and rains crumbs on the counter.
- Too long: brown, grey smoke, then black and crackling. A burnt one is worth nothing and **has to be eaten**: the cook
  chews it from the back hand with green puffed cheeks and smoke out of the head for 1.4 s, then starts again.
- Under the head instead of the pan: **it lands on the head, still hot**, steam bursts, the cook pats it and shakes their
  hand, and it stays on as a floppy hat until the end. More hats stack.
- Under nothing: it slaps flat on the counter, wasted.

The last seven seconds the coals get hotter (everything cooks faster, flames higher) and a tock counts the last five.
At 26 s the bell and a shout of TIME!; what is in the air still comes down. The winner lifts their plate of folded
tapiocas over their head among sparks of their colour; the other slumps over the cart, eyes shut, under a small rain
cloud. A draw: both cheer. Alone, the second cart is worked by a rival of the piece whose choices for each tapioca (how
much to shake, which mistake, how far off, how slow) are drawn with `rand_int` in `tick`; its points are in `s.rival`.

`bash kit.sh check tapioca_flip`: GREEN, frame time under 1 ms. Coconuts and slippers on the walk come from
`Kit.Art` (beach); everything else is drawn by code.

## Numbers, from my own runs (10 seeds each, alone against the rival)

| way of playing | points | rival |
|---|---|---|
| the bot (`bot(0)`) | 18.9 | about 15 |
| perfect: full shake every time, walks under the ring | 25 | about 18 |
| a child: small toss as soon as it sets, never walks | about 10 to 12 | about 15 |
| a full shake every time, never walks | 0.5 | |
| mashing a button, holding it down, doing nothing | 0 | |

Mashing only makes the disc hop (less than 0.08 of a shake), so it never leaves the pan and burns. The bot against
itself on 24 seeds: 12 wins each side.

## Against BAR.md, honestly (seconds of the two-player film)

1. Readable: mostly. From 0 s a pan on coals with a white disc reads as cooking, and the chevrons find each cook. That
   holding the button shakes and letting go tosses is learnt by trying once; nothing shows it before the first press.
2. Announced: yes. The set moment has a ring of light (about 1.6 s); burning goes grey then black smoke before it is
   lost (9.0 to 9.6 s, right); the landing ring is on the counter for the whole flight.
3. One thing at a time: partly. The disc in the air is the brightest thing and moves; but the cooks are small and
   hidden from the waist down, and the teal fronts of the carts take a lot of the screen.
4. Weight: medium. A catch has a white flash, the pan dips, the edges flap, steam, a flop on that tick; only catches of
   three turns or more hold the stage (4 ticks). The hat lands with a squash, a steam burst and a bonk (12.7 s).
5. Motion: the pan flicks, tilts and comes back; the disc arcs, turns and bends; the cook crouches into the shake.
   Walking is still the kit's walk, though the legs are hidden.
6. Contact: the disc has a shadow on the counter while it flies; catches and splats squash and puff steam or crumbs.
7. Late parts: the disc slides behind the shaking pan, the head band tails trail, steam and smoke drift.
8. Silhouettes: carts, pans and the disc yes. The face is one eye and a mouth drawn on the kit's head, small at this size.
9. City: the beach walk of Fortaleza behind, with its diamond pattern repeated on the carts, bobbin lace, a cashew,
   green coconuts and slippers on the walk, tapioca with grated coconut folded the way it is sold there.
10. No plain shapes: the carts have boards, wheels with spokes, lace and paint; the bowl of starch and the trough are
    still simple trapezoids.
11. The end is bigger: hotter coals and a tock in the last seconds, then the plate held high against the rain cloud.
    The rush before the bell could be louder.
12. The moment to show a friend: 12.4 to 13.2 s, the left cook shades their eyes to follow a high toss, it comes down
    turning straight onto their head and stays there, steaming, until the end.

## Weak points

- The cooks are the kit's size and stand behind the carts, so the faces (the watching-too-high look, the burnt cheeks)
  are small. A closer layout or bigger carts with lower counters would show more of the body.
- Nothing teaches the hold-and-release before the first press.
- With one player, the rival's score depends on its luck: in the one-player film it burns twice and ends far behind.
- The hat reads as a floppy straw hat as much as a tapioca; its golden spots are small.
- I looked at five films (two players four times, one player once) and the contact sheets and closeups; I did not play
  it with a keyboard.

## Next

A lower counter so the cook's chest and arms show, a short wind-up hint on the first tapioca (the pan trembles by itself
once), a louder last five seconds, and a drawn hat with clearer browning when it lands on a head.

## Third round of repairs (cards/repairs_3.md)

1. The bell rings once at `s.t >= PLAY` (`s.rung`) and the tocks are counted (`s.tock`). *Proof:* 30 games with a freeze of 4 ticks forced over every second: 30 bells and 150 tocks, 5 for each game.
2. Both sides start on the same tick.
3. A burnt one is eaten wherever it falls, on the counter or on the head. *Proof:* 10 on the head and 10 on the counter, 20 eaten.

Weak point: a burnt one that falls on the counter goes straight to his mouth; there is no drawing of him picking it up. A burnt one no longer becomes a hat.
`check` GREEN, film looked at (one picture per second). Not played by hand, sounds not listened to.
