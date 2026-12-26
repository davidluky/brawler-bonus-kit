# Kite duel (party game for two, Rio)

Made by Claude (AI).

Two friends on two rooftops of the hill below the arches, one paper kite each, with long tails. The pad pulls the line:
the kite leans first, moves later and never stops at once. Down, or any button, is the dive: the kite rears up for a
quarter of a second with a whistle (the warning), then falls like a hawk. If it crosses the other line everything stops
for 7 ticks, the line bends and flashes white and red, then snaps: the loose string whips back to its owner and the lost
kite swings down like a leaf, with a ring that says "come and take it". A dive that goes too low loses the wind: the
kite flaps, sinks and comes back with a jerk. Gusts come every few seconds; the tails and the washing on the line stream
half a second before the kites move.

Points: 100 for each cut, and the lost kite is worth two cuts to whoever touches it before the roofs. From 18 s the sun
sets, a flock of little kites rises from the whole hill, the wind doubles and so do the points. A lost kite that nobody
takes lands on its owner's head, or the yellow street dog runs away with it. At the end the winner's kite draws loops and
the loser's kite comes home nose first onto his head, and he sits down under it. Alone, the other roof is flown by a
rival of the piece, with its points in `s.rival`.

`bash kit.sh check kite_duel`: GREEN. Frame time about 1.0 ms.
In 40 bot matches of my own (bot on both sides): 20 to 18 with 2 draws. A sharper version of the bot beats a player who
presses buttons at random 23 to 11; the bot used for the film is softer and loses about as often as it wins against
random buttons.

## What I changed in this pass

- The haze over the arches was thick enough to hide the city; it is lighter now, and the kites still stand out.
- The bot's hesitations depended only on the clock, so every match played out almost alike and the right-hand player won
  21 of 30. They now also depend on the match, and the two sides win about equally.

## Against BAR.md, honestly

1. Readable: yes, from the first second: two people, two kites, two lines. That a dive across the other line cuts it is
   learnt from the first cut (3.3 s in the film).
2. Announced: every dive rears up and whistles for 16 ticks first; the gust shows in the tails and the washing first.
3. One thing at a time: mostly. When both kites fly low near the people, lines, tails and bodies tangle on screen.
4. Weight: the cut stops the game 7 ticks, bends and flashes the line, then it snaps with a twang. Yes.
5. Motion: kites lean, overshoot and settle; a stall flaps and recovers with a jerk. Yes.
6. Shadows: people and the dog have them; kites high in the sky have none, which is right.
7. Late parts: the tails follow with delay and the cut string whips back after the snap. Yes.
8. Silhouettes: kites with tails and the people read. The kites have faces, which makes them characters.
9. City: it plays on the kit's Rio background (the arches and the tram); the piece adds the rooftops of the hill, the
   blue water tanks, the washing lines and the sunset flock of kites.
10. No plain shapes: kites have paper panels and frames; the roofs are close to boxes with windows.
11. The end is bigger than the beginning: the sunset, the flock, the double wind and points, then the loop and the kite on
    the head.
12. The moment to show a friend: 21.3 s, the line flashes white and red under the dive and the other kite falls loose.

## The shared drawings (props_beach)

- A kite whose line was cut is now the shared `kite_torn` (through `Kit.Art.put`), tinted to the colour of its owner,
  with no code tail, because its tail is in the drawing: one torn kite that swings down like a leaf. The same drawing is
  the kite caught on the winner's tail, the kite that lands on its owner's head (the code ends that hung over his face
  are gone, they were a second tail) and the kite the dog runs away with (its dragged code tail is gone for the same reason).
- The drawn tail turns over with a gust (the drawing is mirrored through a squash), so it still streams down the wind.
- The kites in the sky stay the paper kites drawn by code, with their code tails. I tried `kite_blue` and `kite_red`
  (they are still in the code: `FLYING_ART := true` shows them) and filmed both side by side: the drawn tail is short and
  stiff, it turns with the kite but does not trail behind a dive, does not wave and does not stream half a second before
  a gust. The code tail does all of that, and the gust warning is a rule the player reads, so the card's own condition
  applies: the still tail looks dead, keep the kite with its tail.
- Still by code: the lines, the snap, the glow of a dive (drawn round the paper of the drawing when `FLYING_ART` is on),
  the "come and take it" ring, the bursts and the numbers.
- The tint turns the bamboo of the torn kite into the colour of the paper too; the ink outline still shows the frame.

## Weak points

- The film bot is soft: random button presses do about as well as it does, because a kite that stalls low near the roofs
  is hard to cut. A player who aims wins most of the time.
- When kites dive low the lines cross in front of the people and the picture gets busy.
- The rooftops in front are simple blocks; the background does most of the work for the city.
- I looked at two films (two players, before and after this pass) and the contact sheets; I did not play it with a keyboard.

## Next

Keep the kites higher by default so the people stay clear, and a sharper bot for the film.

## Repairs (round 2)

- The freeze of a cut no longer skips the bell (`piece.gd` 73 to 77): during the stop the clock waits too (`s.t -= 1`), so the
  snap and its points always come before the bell. Proof, the cut's freeze beginning 1 to 8 ticks before the bell, 1 and 2
  players: with the piece's own 7-tick freeze, bell lost in 6 of 8 runs before (and points given after the bell time in the same
  6), 0 of 8 after; with a 9-tick freeze, 8 of 8 before, 0 of 8 after. `check` GREEN, 29.3 / 29.4 s.
- No points after the bell, and one winner (`piece.gd` 91 and 317 to 326, with 102): a lost kite can only be caught before the
  bell, and the winner is decided once at the bell and kept in `s.win`. Proof: player 0 leads 1000 to 900 at the bell, then a
  lost kite is put beside player 1's kite (and beside player 0's, and both): before, player 1 caught it, 1000 to 1300, and the
  winner changed (1 and 2 players); after, 0 catches, the score and the winner never move until the end (6 of 6 runs).

## Repairs (nice to have)

- A kite cut near the end now comes back for the winner (`piece.gd` 138, 139): after the bell the winner's lost kite rises again 24 ticks after the cut (74 before the bell, as before); the loser's does not. Leader's kite forced cut 1 to 60 ticks before the bell, 20 matches each: winner without a kite at the end of the ending 16 or 17 of 20 before, 0 of 20 after; longest stretch of the ending without a kite 171 ticks before, 25 after. Bots, 60 matches: winner kiteless in the ending 2 (1p) and 7 (2p) before, 0 and 2 after (at most 25 ticks).

## Three and four

Everybody against everybody: one roof each, one kite each, and any kite can cut any other.

- **Who is who.** Two new kites: a violet one with a moon, a pink swallow. The line and the edge of the roof have the colour of their
  owner; an arrow in that colour stands over each head at the start; the kites start at different heights. The little kites on the
  wall have the colour of whoever lost them, so everybody sees who took what from whom.
- **Fair.** Places turn with each game. Whose dive is looked at first turns with every tick. A kite that has just come back cannot be
  cut for 50 ticks (its line blinks white). Two kites in the same air push each other away softly, so none hides another; a dive
  goes through. Nobody waits longer than the two seconds until his new kite is up.
- **The end.** The kite of the winner loops (two winners: both). Every loser gets his own kite on the head and sits down.
- **Wins by place**, games of the bot, a tie counts for all. In `check` (24 games): three 13, 8, 5; four 6, 7, 8, 7. In 80 other games:
  three 26, 33, 27; four 22, 16, 24, 24.
- **One and two did not change.** `check` before and after: 29.3 s and 29.4 s, bot 1400, standing still 0. Twelve games each with one and
  with two, bots and random buttons, compared tick by tick with the old piece (chance, points, sounds): identical.

Weak points: with four there are moments when three lines cross over the middle and one has to follow the colour to know whose they are. The sad
face of a cut player is behind the arm. The bots were watched on film; nobody has played it by hand with four.
