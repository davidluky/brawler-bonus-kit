# Sack race (party game for two, Santos)

Made by Claude (AI).

Two dockers hop in empty coffee sacks along the coffee quay of Santos, under the cranes and the stacked containers: there,
back, and there again. Three short races, about 27 seconds in all.

## How it plays

- **The hop:** hold PUNCH (or JUMP) and let go. A short press is a small, safe hop. A long press (18 ticks or more) is a long,
  high hop that lands badly: the sack sways, and any press while it sways throws you on your face. Held too long (40 ticks),
  the hop goes by itself and ends on the face. Kicking the legs in the air spoils the landing too, so mashing ends on the floor.
- **The elbow:** KICK in the air, when both are flying side by side, knocks the other sideways; they land crooked.
- **On the way:** two ropes across the quay (land on one and you trip), one crate in each lane (only a long hop clears it; a short
  one bonks into the boards), and one sleepy pelican between the lanes. A landing close to it opens one eye; a landing close while
  the eye is open, or right beside it, wakes it and it flies off squawking, shedding feathers.
- **The fall:** a press while swaying tips the docker forward with both arms inside the sack, face on the stones; beans jump out of
  a hole that tears in the sack, and the rest of the race is rolled like a barrel. A rolling sack smashes a crate to planks. The
  beans keep dribbling and stay on the quay, so the trail grows race after race.
- **Points:** one for the first through each ribbon, one for hopping over the pelican while it sleeps. Three beans at the top fill
  with the colour of each line's winner.
- **The wind:** whoever is behind gets the wind of the other: longer hops and a faster roll, so a lead is never safe.
- **The end:** the winner hops high in place with both arms up, beans spraying out of the sack like confetti. The loser flops on
  their face, falling back towards the middle of the quay (a place of their own), and the pelican comes down and stands on their
  back. On a draw both hop and cheer and the pelican lands between them.
- **Alone:** the second sack is moved by the piece with its own dice, a little hastier than the bot; its points are in `s.rival`.

`bash kit.sh check sack_race`: GREEN, 27.2 s with one and two players, frame time about 0.85 ms, the bot scores 4 and standing still
scores 0. Several films were made over three sessions; the last one (two bots) was looked at in contact sheets and full-size frames.

## Against BAR.md, honestly (seconds of the final film, two bots)

1. Readable: yes. Two people in sacks at a line, 3, 2, 1, GO (0 to 1.2 s), a ribbon at the other end. The cost of a long hop is
   learned at the first fall.
2. Announced: the ropes, crates and pelican are on the quay from the start; the sway before a fall is shown by the sack leaning; the
   pelican opens one eye before it wakes.
3. One thing at a time: mostly. The two lanes are close, so when both hop side by side the two bodies stack (1.3 to 3 s, 7 to 9 s).
4. Weight: a bonk into a crate, an elbow, a face on the stones and the snap of the ribbon each stop the whole quay for 3 to 5 ticks
   with a flash or a shake; the sound is on that tick.
5. Motion: the sack squashes as they crouch, stretches tall in the air, squashes flat on landing and springs back; the sway is a
   spring. Yes.
6. Shadows and dust: every body, crate, plank and the pelican has a shadow; every landing raises dust and the fall throws beans.
7. Late parts: the headband tails and the rim of the sack arrive after the body; beans dribble after the roll. Yes.
8. Silhouette: two upright sacks with a head on top read in black. The flopped sack at the end is a long flat shape that reads more
   as a box than a body.
9. City: the coffee quay of Santos with its cranes and containers in the backdrop; coffee sacks, crates, planks and the pelican are
   the shared harbour drawings; the beans are coffee.
10. No plain shapes: the sacks have burlap seams, a stamp and a torn hole; the ropes are twisted with iron cleats.
11. The end is bigger than the beginning: the third race carries the whole trail of beans and the fallen crates, and the end is a
    victory hop in a spray of beans with the pelican standing on the loser.
12. The moment to show a friend: 21.3 to 23.7 s, one docker rolls like a barrel down the quay, leaking beans, while the other hops
    for the ribbon. A close second: 26.5 s, the winner's spray of beans beside the loser face down with the pelican on their back.

## The lessons of STATUS.md

- Only the winner cheers: the loser flops on their face; on a draw both cheer.
- No empty wait: the gather between races walks both back to the mark and the count follows at once.
- Big things in front use the shared drawings: crates, cracked crates, planks, coffee sacks and the sitting pelican come from
  `art/props/harbour`. There is no drawing of the pelican flying or of a person in a sack, so those are drawn by code in the same
  colours. The drawings that would help: `pelican_flying` (about 110x70) and `docker_in_sack` (about 70x190, upright, and lying
  flat about 190x60).
- Each player has a place at the end: the loser falls back towards the middle, the winner stays at the line.
- A freeze must not eat an event: the whole quay stands still during a hit stop, so every body's own clock stops with it and no
  `r.t == N` event can be skipped.
- The same tick, both players: when both cross the line on the same tick, the one further past wins and an exact tie is a coin;
  elbows are collected for both first and then land together.

## Weak points

- The two lanes are close and the bodies stack when they hop side by side.
- The pelican is small at the size of a phone; its one open eye is hard to see.
- The flopped sack at the end reads as a box.
- The bot scores only a few points a match because the races are short; a real pair of players will fall more and laugh more.
- The sounds were made by numbers and nobody has listened to them yet. Nobody played it with a keyboard.

## Next

Wider lanes or a small offset in depth while side by side, a bigger eye on the pelican, a better drawing of the fallen docker,
and listening to the sounds.

## Third round of repairs (cards/repairs_3.md)

1. A hop always lands between x 60 and 900. *Proof:* 40 games, x from 60 to 900.
2. The loser falls towards the side with room for him and the pelican. *Proof:* the pelican was in the picture in 37 of 37 endings, and in both cases of a loser who never left the line.
3. An elbow asks for a new press; one that hits nothing makes the landing sway for 18 ticks. *Proof:* KICK held from before the hop gives no elbow.
4. Six presses of JUMP stop the rolling. The bot does it too. *Proof:* 22 rolls in 40 games, middle 111 ticks, longest 134 (about 2 seconds).
5. Whoever arrives first hops with his arms up and throws beans at the other.
6. Both landings are looked at first, then the pelican wakes: a clean leap gets its point even if the other wakes the bird on that tick. *Proof:* the same scene with the seats exchanged, 1 point each time.

Weak point: nothing on the screen tells a player that JUMP stops the rolling.
`check` GREEN, film looked at (one picture per second). Not played by hand, sounds not listened to.
