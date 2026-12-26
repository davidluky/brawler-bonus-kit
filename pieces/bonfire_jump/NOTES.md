# Bonfire jump (bonus stage, Fortaleza, one or two players)

Made by Claude (AI).

A June party on the sea front at dusk. Paper flags hang over the street, a forro trio plays baiao (accordion, zabumba and
triangle, all made with `Synth`), three quadrilha couples dance on the promenade, and a tower of stacked logs burns at the
right end of the street. On the beat the big bonfire swells and spits out a row of five little bonfires, bundles of burning
sticks that roll left across the whole depth of the street on a slanted line. Jump each row; a gold ring closes in on your
feet during the beat before the jump is due and flashes on the beat.

The music sets the clock and nothing stops it. Three steps: 112, 128 and 150 beats a minute, a row every 3 to 4, then 2 to
3, then 2 beats, and flames from knee to thigh. The last row is taller and burns white at the heart, and the big bonfire
roars for it. Then the final chord, rockets over the sea, the couples throw their hats and everybody cheers VIVA!

## How it scores

- A clean jump: +100, +100 more when the jump left within 5 ticks of a beat, +20 for each lit flag of your string.
  The next paper flag of your string lights up with a pop. Twelve in a row: the whole string blazes, +500, and some of the
  rockets at the end take your colour.
- A burn: -100 (never below 0) and your string goes dark from the last flag back to the first. The fighter freezes 4 ticks
  with the shoe on fire, hops high leaning back, then hops low on quick feet; the toe stays black and smokes for two seconds.
  A jump pressed during the last hop is kept, so the next row can still be met.
- No death and no stop: standing still scores 0 (every row burns you), the bot scores about 5600 alone.

## The rules the card asked for

- **Reach matches the picture.** A little bonfire hurts within 19 px of its base on each side (the drawn base is 38 px wide)
  and up to its drawn height, which is the same number the drawing uses (`_h`): it breathes with the music, full on the
  beat and 0.6 of that between beats. The fire that touches you is the one at your depth on the slanted line (`_xy`).
- **No two jumps closer than a jump lasts.** Rows are at least two beats apart: 48 ticks or more, a jump lasts 38.
- **Fair for two.** A row travels two beats between the two fighters' places, so both meet it on a beat. Their depths
  differ by 28 px, about one tick of the slant.
- **Standing still does not finish it.** The stage ends by time, but standing still burns on every row and scores 0.
- Timing window, worked out from the jump arc and the flame heights: from about 7 ticks early to 8 late in the first two
  steps, 4 early to 8 late for the big last row. "On the beat" is 5 ticks either side.

`bash kit.sh check bonfire_jump`: GREEN. Frame time 1.5 to 1.9 ms here (2.5 to 3.5 ms while other builds were running on the
same machine). The state is 4 to 5 KB. 28.3 s with the cheer.

## Against BAR.md, honestly (seconds of the two-player film)

1. Readable: the big bonfire swells, the row rolls out and the gold ring closes on the feet (1.2 to 2 s). Without sound the
   ring carries the beat. Whether a child gets it in two seconds is not tested by hand.
2. Announced: every row is visible for two beats or more before it reaches anyone, after a beat of the bonfire swelling.
3. One thing at a time: mostly. In step 3 three rows are on the street at once (17 to 24 s), but they come one after another.
4. Weight: a burn freezes the fighter 4 ticks with a burst and a flame on the shoe (5.45 s). A clean jump has no hit stop on
   purpose (the music must not stop), only the number, a gold ring and the flag popping.
5. Motion: flames are never still (tips flicker, the whole row breathes on the beat), sticks roll, flags sway, couples step
   on the beat. The fighter's own jump is the kit's.
6. Shadows and dust: fighters, couples and the bonfire tower have shadows; little fires lay a glowing bed and a line of
   coals; landings kick a little dust (faint).
7. Late parts: sparks fall behind the rows, smoke rises behind them and from the shoe, flags lag on the cord.
8. Silhouettes: the little bonfires read as flames on sticks; the couples are small (about 100 px) and their details
   (checked shirt, patched knee, painted moustache, braids, flowered chita dress) are only visible up close.
9. City: the Fortaleza sea front at dusk from the background, baiao rhythm (zabumba on 1 and the "a" of 1, triangle open on
   the offbeat), bandeirinhas, the quadrilha costume, a fogueira of crossed logs.
10. No plain shapes: the flame has three tongues, a white heart and sparks; flags have the notched tail.
11. The end is bigger: faster, taller, the white-hot last row with a roar, then a salvo of rockets on the final chord.
12. The moment to show a friend: 12 to 14 s, a burnt fighter hopping on one smoking shoe while the other one's flags keep
    lighting up one by one.

## What I would do next

- Play it by hand with a real keyboard: the timing window and the ring were only checked by numbers and by the bot.
- A real panic pose (holding the burnt foot, hopping on the other) needs a drawn fighter; the kit's fighter only has the
  hurt and walk poses, so the hop is made from those.
- The fire light on the fighter is a warm glow drawn over the street; a real rim light would need the drawn fighter too.
- The couples could be bigger or nearer for the ending, and could do the "tunnel" of the quadrilha when a string is full.
- Sound: the stage plays 12 voices at once, so in step 3 long notes can be cut by the next ones.

## Third round of repairs (cards/repairs_3.md)

A jump pressed in the last hop of the scare is kept for 11 ticks. *Proof:* one press on each tick of the scare: before, only 21 to 28 led to a jump, now 18 to 28.

Weak point: an earlier press is still forgotten; that is meant, but an impatient child may feel it.
`check` GREEN, film looked at (one picture every 3 seconds). Not played by hand, sounds not listened to.
