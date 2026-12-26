# Crane stack (party game for two, Santos)

Made by Claude (AI).

A tower duel on the container quay of Santos, with a storm coming in from the sea. Each player has a climbing crane
whose hook swings a container from side to side, slow at the ends and fast in the middle. Any button lets it go: the
hook springs up, the container falls, lands with a boom and dust at both ends, and the whole tower nods as one body.
Where it lands is where it stays, so a crooked drop leaves a crooked tower. A drop over the edge tips off and crashes
on the quay. When the weight above a joint hangs too far out, the tower groans, rust rains from the bad joint and it
sways for about 1.4 s; then everything above that joint folds and tumbles. A drop dead centre holds the game 4 ticks,
the twist locks shut green down the tower and a chime rings: locked containers no longer count as a weak joint.

The wind comes three times (6, 13 and 20 s): the sock in the middle fills and a whistle sounds half a second before
the rain streaks push the towers and hooks. At 11 and 19 s a pelican comes for the higher tower and sits on its edge
for five seconds. It will not leave: each new container, it flaps up, complains and sits again. Its weight leans the
tower and makes a crooked one fold sooner. From 21 s the containers are golden and the hooks swing faster. As the towers
climb, the camera pulls back around the middle of the quay so the hooks stay on screen; the people stay their size.

Points: 100 for each container standing at the end, 50 more for each dead-centre drop (lost again if it falls), 100
more for each golden one. At the end a rope of lights climbs both towers and stops at the lower roof, the winner's tower
lights up in their colour from the quay to the roof, the winner jumps with an arm up while the horn blows, and the
pelican lands on the loser's head while the loser stands folded over, hands on knees, sweating. Alone, the second crane
is worked by a rival of the piece (the same rules and the same aim as the bot, with its own mistakes), with its points
in `s.rival`.

`bash kit.sh check crane_stack`: GREEN. Frame time 0.9 to 1.5 ms here (95 of 100 frames, over several runs), on a busy machine where the
example bonus takes 0.3 to 0.7 ms. In the film one bot reaches 12 containers before its tower folds under the pelican, the other ends with 14.

## Shared drawings (props_harbour)

- `container_red` and `container_blue` (`_box`): the red and the blue containers are the shared drawings, squeezed to the
  same 92 x 27 (plus the 1 px outline) as the boxes made by code, so no box changes size or place. Beside the other four
  colours they read as the same family, a little rustier, so I kept them. Orange, green, purple, cream and the golden
  ones stay by code (there is no drawing in those colours), and so do the gold shine, the twist locks that light up
  green, the white flash of a landing, the winner's light and the squash.
- `spreader` (`_jib`): the drawing is the whole hanging part, rope, hook block, hook and beam, and a picture cannot be cut,
  so it hangs whole: 52 px wide and 15 % lower than drawn, because the ropes of this crane are short (30 to 54 px from
  the trolley to the roof of the container). Its claws rest on the container; the two ropes of the trolley meet its own
  rope. It is smaller than the old bar (80 px).
- `pelican` (`_pelican`): sitting it is the drawing, at 1.1 times its size, with the same squash when it lands. Flying
  there is no drawing, so the code bird was redrawn in the drawing's colours (cream body, brown wings with dark fingers,
  orange bill and pouch, yellow eye, brown tail) and at the same size, so it does not change into another bird.
- The drawing of the sitting pelican says less than the old code one: it no longer turns its head or opens its bill
  while it sits. The flying one still opens its bill.

## Against BAR.md, honestly

1. Readable: yes. At 0 s both containers already swing over their quay stack and the red button on each desk blinks
   under an arc; the first drops land at about 1.3 s. Height is the score, which needs no words.
2. Announced: the wind fills the sock and whistles about 0.8 s before it pushes (6.0, 13.0, 20.0 s). A fold is
   announced by a groan, rust falling from the bad joint and 1.4 s of bending (20.2 to 21.6 s). The pelican squawks as
   it comes in from the side (11.0 and 19.0 s). A drop over the edge has no warning beyond the swing itself.
3. One thing at a time: mostly. Two towers and two hooks move at once, which is the game; the falling container is
   the brightest moving thing. In the last seconds the towers are small (the camera is pulled back to about 0.65).
4. Weight: every landing holds the game 2 ticks with a white flash, a squash, a deep boom and shake (look at 2.65 s);
   a dead-centre drop holds 4 ticks with a green burst and a chime. A fold has a big shake and a crash for each
   container that hits the quay. The tower nod is a spring, not a hit stop.
5. Motion: the swing is a pendulum with slow ends; the falling container stretches, the hook springs up when freed,
   the tower bends and settles past its rest. The camera eases back, it never jumps. The containers held on the hook
   tilt with the swing but do not lag behind it.
6. Shadows: towers, masts, the sock, tumbling containers and the fighters have them; landings and crashes raise dust.
   The dust is small, about the size of a fist next to a container.
7. Late parts: the wind sock follows the wind late; the pelican's wings beat after the body when it lifts. The ropes
   of the hook are straight lines, nothing else loose.
8. Silhouettes: containers (corrugation, doors and bars, corner castings), lattice masts and jibs, and the pelican
   with its bill and pouch read in black. At the end, with the camera pulled back, a container is about 55 px wide.
9. City: Santos is the biggest container port of the country: climbing cranes, the colours of the stacks in the
   background, a storm off the sea. The pelican is the card's joke more than a bird of Santos.
10. No plain shapes: containers and pelican are drawn properly; the desks are a trapezoid with a hazard stripe and the
    rope of lights is a line of dots.
11. The end is bigger than the beginning: golden containers and faster hooks from 21 s, the tallest towers, the rope
    of lights, the winner's tower lighting up, the horn, the jump and the pelican on the loser's head (26 to 28.8 s; horn at 27.2 s, pelican on the head at 28.0 s).
12. The moment to show a friend: 20.2 to 22.3 s. The pelican lands on the leading tower, which groans and bends like a
    banana under it; one more container lands, the pelican flaps up, and the top three containers fold onto the quay.
    The other player takes the lead and wins, and at 28.0 s the same pelican sits on the loser's head.

## Weak points

- The bend is exaggerated on purpose (the top of a 13-container tower moves more than a container width) and drawn by
  rotating each container a little; it reads as one body in motion but is not how steel behaves.
- With the camera pulled back, the last seconds are smaller than the first ones. The towers are taller and the ending
  is louder, but the containers shrink to about 60 % of their size.
- The rival and the bot use the same aim, so with one player the film looks the same as with two. The rival misses
  and folds like the bot does, so a careful player can beat it; I did not measure how often.
- The pelican always picks the higher tower, so it helps the player who is behind. That is the joke, but it can feel
  unfair to the leader.
- The HUD numbers at the top corners can touch the jib of the left crane late in the match.
- The drop of a container over the edge has no warning; that is the player's own mistake, but a child may not see why.
- I looked at five films (two players four times, one player once), the contact sheets and close-ups of a landing, the
  fold and the ending. I did not play it with a keyboard.

## Next

A second, bigger dust cloud on a fold, ropes that sway behind the hook, a drawn desk with levers, a short drum roll in
the last five seconds, and a tighter camera that follows the higher roof instead of fitting both towers.

## Repairs (round 2)

- The freeze of a drop no longer skips the wind (`piece.gd` 92 to 95): during the hold the clock waits too (`s.t -= 1`).
  Proof, a freeze beginning 1 to 8 ticks before each of the three winds (6, 13, 20 s), 24 runs, whistle and choice of its
  side (they are in the same `if`) counted: with a 9-tick freeze, lost in 24 of 24 before, 0 of 24 after; with the piece's own
  4-tick freeze, lost in 9 of 24 before (offsets 1 to 3 of each wind), 0 of 24 after. `check` GREEN, it lasts 30.1 s.

## Three and four

**Three: three cranes and three towers**, 294 px apart instead of 316. The middle crane stands to the right of its tower like the right one. The
hooks of the middle and the right crane start out of step. The wind sock moves into the wide gap on the left. **Four: two towers with two
friends each**, one on each side of the red button. They drop one container each, in turn: the arrow over a head and the colour of the cab say
who is next. A button that is still held from the last time does nothing.

- **The pelican** goes to the highest tower, whichever of the three it is. At the end it sits down on the head of whoever has the lowest one.
- **The end.** The rope of light stops at the lowest roof, then the best tower lights up: with four, in the two colours of its friends.
- **A falling tower** never touches the next one: what tumbles off only falls through the picture, as with two.
- **Fair.** Cranes and pairs turn with each game. **Wins by place**, games of the bot: three 9, 9, 13 in `check` and 30, 31, 29 in 80
  others; four 18, 17, 10, 11 in `check` and 39, 42, 44, 41 in 80 others (a draw counts for all who share it).
- **Length.** About 30 s, as with two.
- **One and two did not change.** Twelve games each with one and with two, compared tick by tick with the piece before: identical.

Weak points: with three, the hook of the middle crane swings close to its neighbour on the right, and the middle fighter stands in front of his
own mast; he shifts a little with the camera so that he never hides a tower. With four, each friend waits for the other one's container, two
or three seconds. Watched on film, not played by hand.
