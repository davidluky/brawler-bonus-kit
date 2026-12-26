# Tug of war (party game for two, Salvador)

Made by Claude (AI).

A thick rope over a clay tub of okra stew in a market square, palm oil, okra stars and shrimp floating in it, a drummer
in a red head wrap on a crate behind the tub. A ring closes on the drum skin; when it shuts, the drum booms. Punch, kick
or jump on the boom is a heave: the body throws itself back, the rope jolts toward you and the red ribbon in the middle
swings your way, then settles a little nearer. Off the beat your feet slide toward the tub, with dust. Guard, pressed at
least 14 ticks before the beat and held through it, lets the rope go slack: the body tips forward, arms out, the rope
sags. Whoever heaves into that slack sits down hard with stars round the head; if the other one waits, the trickster
stumbles instead, and the arms need three beats of rest before the next trick.

Best of three pulls, each shorter and faster than the last: ten beats of 0.8 s, nine of 0.67 s, ten of 0.53 s. The last
beat of a pull counts 1.8 times and the winner is only decided there, so a pull is never settled in the first second.
The loser is plucked off the floor, turns over in the air and dives into the winner's half of the tub; a crown of stew,
5 ticks of stillness, then up comes the loser with the pot on the head, CLONK. After the deciding pull the winner jumps
for joy, the drummer plays with both mallets and the loser, still in the stew, salutes with the pot. Points: 20 for a
heave on the beat, 10 a little off, 60 for a slack trick that lands, 1000 for a pull. Alone, the right side is a rival
of the piece (same body, a slightly looser hand), with its points in `s.rival`. A little flag on the ground counts each
pull won.

`bash kit.sh check rope_pull`: GREEN. Frame time about 0.8 ms here, on a machine where the example bonus takes 0.3 to
0.5 ms. A match that goes to three pulls lasts 30.9 s (about 21 s when it ends 2 to 0), inside 30 plus 3 of ending.

## Against BAR.md, honestly

1. Readable: yes. From 0.8 s the ring closing on the drum and the two bodies leaning back say "pull on the beat". The
   slack trick is learnt by seeing it once (13.7 s in the film: the orange side sits down with stars).
2. Announced: the beat is shown by the closing ring and the raised mallet, the last beat of a pull by both mallets up
   and a red ring. The slack rope shows at least 14 ticks before the beat: body tipped forward, arms out, rope sagging.
3. One thing at a time: mostly. During a pull the eye goes between the drum and the ribbon, which sit on the same
   vertical line; the market behind is busy, but the ink outlines and the two cloth colours hold.
4. Weight: in part. The splash holds 5 ticks with a shake, a sit-down holds 3 with a thud and dust, an exact heave
   gives a burst and a snap. A heave itself has no hit stop on purpose: stopping the clock would break the drum's rhythm.
5. Motion: the seven points of each body chase their pose with a spring, so nothing changes pose in one frame; the rope
   follows the ground with weight and overshoots after each jolt; the pot drops onto the head with an ease and a wobble.
6. Shadows: fighters, tub, flags and drummer have them, also in the air during the dive. Slips, heaves and the hop back
   raise dust; the dive throws a crown of stew that splats on the stones.
7. Late parts: the head ribbons of the fighters and the knot of the drummer's wrap trail the body; the ribbon tails
   trail the rope.
8. Silhouettes: fighters, tub, drum and pot read in black. The upside down pot is a little small next to the drum.
9. City: the background is Salvador's market; the stew is an okra stew with palm oil like a caruru, the drummer wears a
   white skirt, a bead necklace and a head wrap, the tub has a painted white clay zigzag. Colours are the market's reds,
   yellows and greens.
10. No plain shapes: the tub has a rim, a lit side and painted zigzags, the crate has boards and nails, the drum has its
    yellow pegs. The flags on the ground are still simple.
11. The end is bigger than the beginning: the third pull is the fastest, the last dive throws more stew with a bigger
    shake, and the drummer plays on with both mallets while the winner jumps.
12. The moment to show a friend: 9.3 to 10.4 s, the green side is yanked over the tub, splashes in and comes up with
    the pot on the head; the same again, wetter, at 28.0 to 29.5 s.

## Weak points

- The ground moves 140 px for its whole range, and with two good players most beats cancel out, so the ribbon mostly
  swings around the middle and the decision often comes on the last beat. That is the drama, but it can feel like the
  first nine beats matter little; they do count, only less than the last one.
- When both players take the slack on the same beat (it happens at 2.9 s in the film), nothing happens but two
  stumbles. It is fair but not funny.
- The ribbon hangs over the white mark on the crate, so at dead centre the mark is hidden; it shows once the ribbon
  moves off it.
- The winner of the last pull cheers at the far end of the rope, away from the middle; the loser in the tub gets the
  attention, which suits the joke but leaves the winner small.
- The rival alone plays almost like the film's bot, so a child may find it hard to beat early; I did not tune it with a
  real child.
- I looked at the films (two players several times, one player once), the contact sheets and closeups of the heave,
  the dive, the splash and the pot. I did not play it with a keyboard and did not listen to the sound by ear.

## Next

A short shared hit stop on the beat itself for both bodies at once (so the rhythm stays), a winner who walks to the tub
and points at the pot, a drawn flag with a pattern, and tuning the rival to miss more in the first pull.

## The shared drawings (props_party)

- The tub is `okra_tub`, drawn in front of whoever stands in it, as wide and as tall as the old clay wall. The back of the
  tub (`_tub_back`) stays by code behind the diver. The stew that moves, the oil, the okra, the shrimp and the steam are
  painted by code over the drawing, so the wave still runs when someone falls in. The diver stays visible from the waist up.
- The pot that ends on a head, and the one floating in the stew, is `pot_hat`. The rope stays by code: it bends and trembles.
- Rules untouched: the bot scores 210, as before the change.

## Repairs (nice to have)

- If nobody played, player 1 won (`piece.gd` 61, 203, 204): `s.keen` now starts at -1 in each pull and means "nobody heaved"; a pull that ends level with nobody heaving has no winner: both bend over laughing (new pose `LAUGH`, a short "ha ha ha"), then the next pull, and after the third the end with both laughing. A pull where somebody heaved is decided as before. The third pull always ends the match now (it could not be otherwise before). Proof, 30 seeds of two idle players: before player 1 won 2-0 with 2000 points in all 30 (21.8 s); now 0-0, 0 points, three laughs, 29.2 s with the ending. Two bots: no laugh in 30 matches, the same results as before.

## Three and four

**Three: three pulls, each time another pair**, and always all three. Whoever does not pull stands on the crate and **strikes the drum**:
punch brings the next beat a sixth earlier, any other button a sixth later, never two beats in a row. The ring that closes on the skin
always shows the true beat, so a careful pair is not fooled; whoever is fooled gives the drummer 20 points. After each pull the drummer
jumps to the rope and one of the pullers jumps to the drum. **Four: two on each end.** Each friend pulls for himself on the beat, and the
pull of one end is the average of the two; one asleep makes half of it. Both get every point. The two who lose fly in one after the other.

- **Nobody waits:** with three everybody drums exactly once.
- **The end.** Three: the most points wins (a pull is worth 1000), so the best one can also be the last drummer, and then he cheers on his
  crate. Flags in the colours of the winners stand on the left, one for each pull. Four: as with two.
- **Fair.** Places turn with each game. **Wins by place**, games of the bot, a tie counts for all: three 5, 10, 9 in `check` and 22, 26, 35
  in 80 others; four 10, 14, 10, 14 and 39, 41, 39, 41.
- **One and two did not change.** Twelve games each with one and with two, compared tick by tick with the old piece: identical.
- **Length.** 30.8 s with three, 31.4 s with four.

Weak points: the change to the drum is quick (28 ticks) and the two cross in the air. The bot of the drummer plays by chance, it does not
try to fool anybody. A pair that slips together sits close and covers a part of each other. Watched on film, not played by hand.
