# Let the capybaras pass (bonus stage, Curitiba)

Made by Claude (AI).

A family of five capybaras crosses the park road in single file, in no hurry at all, and goes for a swim in the lake
behind. The mother walks first with an orange balanced on her head; the smallest one, with a tuft that will not lie down,
is far behind and stops to watch a butterfly. Araucaria branches drop on the path (a pulsing ring and falling needles show
where, then the thump), riderless bicycles with a bread basket roll in ringing their bell and lie down across the road,
and geese land and hiss. Punch or kick them off the path, without ever touching a capybara. A blocked capybara stops,
turns its face to you and waits; touch one and it sits down for over a second. Whoever reaches the kerb climbs it,
jumps into the lake and swims.

Points: 200 for a capybara that crossed without stopping, 100 if it had to stop, 1000 for the little one, 20 for each
thing cleared. It gets harder in three steps: branches (0-8 s), bikes too (8-16 s), geese too (16 s on). When the little
one is alone on the road (about 18 s) a whole flock lands in front of it; once they are gone it trots to the kerb and makes
its great leap: it seems to grow in the air, everything holds its breath 10 ticks at the top, then a column of water far
too big for it, rings, a jolt, and the party (the family hops in the lake, the heroes cheer, petals of the pink tree tumble).
No death: a mistake costs time and points. If the little one has not made it by 27 s, the game ends by itself.

`bash kit.sh check capybaras`: GREEN. Frame time 1.7 ms (one player) and 2.0 ms (two players) in 95 of 100 frames in the
last run, on a 4-processor machine shared with two other films; an earlier run on a quieter moment gave 1.0 and 1.2 ms.
Length 26.4 s alone and 27.0 s in pairs, ending included. In my own runs of the bot on the final code (seven seeds, one and two players) the
little one was always in the water between 23.7 and 24.9 s.

## Against BAR.md, honestly (seconds of the two-player film)

1. Readable: yes. At 0-2 s the family walks in on glowing paw prints, a ring pulses on the road where a branch is about to
   fall (0.7 s), the first blow clears it (2.0 s). A blocked capybara turning to look at you says the rest.
2. Announced: yes. Branches: a pulsing ring, needles drifting down and a creak about a second before the thump (0.7 s).
   Bikes ring their bell as they roll in from the right (about 11 s). Geese honk and come down from the sky with a shadow (17.7 s).
3. One thing at a time: partly. In pairs the two heroes and five capybaras share one strip of road; at 7-10 s and 12-16 s
   the heroes, who stand on the near and far lanes, cover parts of the family. The little one's finale (20-25 s) is clear.
4. Weight: mostly. A blow holds the game 3 ticks (4 when the thing breaks), the thing flashes white, is pushed and shakes,
   a burst and needles fly, the sound is on that tick, then it spins away (closeup at 10.0 s). A goose is mostly white
   already, so its flash shows only on the wing.
5. Motion: mostly. Capybaras ease into a stop and out of it, the head turns to face you by squashing the profile, bikes
   brake, wobble and lie down, branches sway as they fall, the leap crouches first. Two things still move at a constant
   speed: the capybara climbing the kerb and the swimmers in the lake.
6. Floor: partly. Everything has a shadow; a branch squashes, jolts the ground and throws needles when it lands (1.6 s),
   geese squash when they land, a bike squashes when it falls. Capybara feet raise no dust.
7. Late parts: partly. The head nods a beat after the body, the mother's orange rolls and the little one's tuft swings a
   beat after the head, needles and feathers drift down after the blow. Capybaras have no tail and no cloth.
8. Silhouettes: yes for the capybaras (barrel body, blunt head, short legs), branches, bikes and geese; ink outline, two
   or three tones, a lit back. The swimmers in the lake are small (about 40 px) and read as brown shapes with a head.
9. City: araucaria branches with their round needle tufts, the lake and the pink tree of the park behind, capybaras as
   people of Curitiba meet them in its parks, bread in the bike basket on its way to breakfast. Petals use the pink tree's colour.
10. No plain shapes: the capybara body is a smoothed outline with coarse hair strokes, the branch has a cut end with rings,
    the bike has spokes and a basket. The paw prints and water drops are still plain circles.
11. The end is bigger than the beginning: yes. The flock at 17.7-20.5 s is the busiest moment, then the leap with its held
    breath and the column of water (23.3-24.7 s), the party until 27 s. The splash is at the right edge, which keeps it small.
12. The moment to show a friend: 23.3 to 24.7 s, the little one leaps from the kerb, grows in the air, hangs at the top for
    a breath, and lands with a splash far too big for it. Close behind: 4.3-5.0 s, the mother with her orange stopped by a
    branch, turning her calm face to you.

## Weak points

- In the middle of the round (about 12-16 s in the two-player film) the family walks bunched up and there is no room for a
  branch to fall between them, so little happens for three or four seconds. It shows the walk, but it is a lull.
- The heroes stand on the lanes in front of and behind the path and can hide a capybara; nothing makes them step aside.
- The two-player bot is clumsy on purpose and also by accident: in the film it lets a branch block the mother for about
  five seconds (5-10 s), so most arrivals score 100 instead of 200.
- The splash, the column and the swimmers are at the right side of the screen and small; a closer finale would be stronger.
- If a player lets the little one be late, it never gets its leap: the game ends at 27 s with the cheer only. I did not
  see this happen with the bot.
- I looked at six films (five with two players, the last one of the final code, and one with one player), their contact
  sheets and closeups; I did not play it with a keyboard, and I could not listen to the sounds.

## Next

Dust under the capybaras' feet, a slower ease on the kerb and in the water, a reason for the heroes to step out of the way
of the family, something small to do in the mid-round lull (a goose landing ahead of the lead group, a bike from the left),
and a finale drawn closer to the middle of the screen.

## The shared drawings (props_south)

- The capybaras are `capybara`, with a step up and down and a small rock on the beat of the old legs (they walk 1.45 px a
  tick, so the step reads); `capybara_sitting` once a touched one has sat down; the little one is `capybara_pup`. The orange
  of the mother, the tuft of the little one, and the face that a blocked capybara turns to you stay by code, on the head of
  the drawing. The swimmers stay by code: there is no swimming drawing.
- The bicycle is `bicycle`, turned round because the bikes roll to the left; the spokes turn by code on top of its wheels, and
  it still lies down when it brakes.
- The goose is `goose` when it stands, and `goose_angry` on the same ticks as the old hiss (head down, wings up) and in the air.
- Rules untouched: the bot scores 1780, as before the change.

## Repairs (nice to have)

- A blow took the first thing of the list (`piece.gd` 333 to 339): now it takes the nearest one it reaches, as in `conveyor`. Proof, two things side by side 50 px apart in reach of one punch (branch and branch, branch and bike, goose and branch): with the far one first in the list the punch took the far one 3 times of 3, now the near one 3 of 3; with the near one first, the near one before and after.
- A branch could land through the nose of a capybara that walked on under it (`piece.gd` 264): a new branch or goose now keeps 230 px ahead of every capybara (was 185). Proof, every branch landing in 30 seeds with bots: smallest distance from the nose of the nearest capybara behind it to its near edge, 1p -15 px (15 of 168 landed over a nose), now +22 px (0 of 161); 2p -22 px (20 of 181), now +18 px (0 of 178). Geese land in front of the nose in both (+0.6 px).

## Repairs (round 2)

- A goose is only startled now (`piece.gd` `_blows`, lines 347 to 351 and 358 to 361): the blow still honks, drops ten
  feathers and gives the 20 points, and the goose flies off on that same tick, but it gets no white flash, no push, no
  freeze and no shake of the ground. Forced punch on a goose, before: hold 4 ticks, shake 4, flash 6, push 13; after: hold 0,
  shake 0, flash 0, push 0, honk and +10 feathers, the goose in the air from the next frame. The branch and the bicycle keep
  their weight: forced punch on a branch, before and after, hold 3, shake 4, flash 7, push 13; when one leaves, hold 4 and
  shake 4. In the film the first goose leaves at 18.85 s: in a closeup cut round it, before, four frames stood still; after,
  it rises in every frame.
