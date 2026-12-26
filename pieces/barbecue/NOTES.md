# Barbecue (party game for two, Porto Alegre)

Made by Claude (AI).

A churrasco duel on the shore of the Guaiba at sunset. Each cook stands behind a brick grill with four skewers: picanha
with its cap of fat, sausage, or chicken hearts. The side over the coals goes from pink to golden brown to black.
Walk along the grill to pick a skewer (a ring of your colour under it), punch to turn it, kick to pull it off and serve it,
guard to lift it to the high rack and back. Fat that drips gathers in the coals; when it is full the coals under one
skewer glow white for 0.7 s, then the fire jumps for a second and cooks that skewer twice as fast. The coals get hotter
in the last ten seconds and no new meat comes in the last five: the rush is to clear the grill.

Points: 100 at the point (both sides golden), 50 a little off, 10 raw, 0 almost raw, and a full plate of four +150.
A burnt one scores nothing and flies to the other cook, who eats it, puffs green cheeks and smokes from the head for
0.8 s, unable to cook. At the bell the winner lifts a full plate over their head among sparks; the other stands with
the head thrown back. Alone, the second grill is worked by a rival of the piece (same body, slower, more distracted),
with its points in `s.rival`.

`bash kit.sh check barbecue`: GREEN. Frame time about 2.2 ms here, on a machine where the example bonus takes 0.7 ms.
In my own runs the bots serve about 15 skewers a match between them, about half at the point, and burn two to four.

## Against BAR.md, honestly

1. Readable: yes, from the first skewers (0-3 s): pink meat on coals, a cook behind each grill. What punch, kick and
   guard do is learnt by trying; the colours carry the rest.
2. Announced: a side past the point smokes grey, then black, and crackles; the jump of the fire has 0.7 s of white
   coals, thicker drops and sparks.
3. One thing at a time: mostly. With eight skewers on screen the eye wanders; the ring and the chevron of your colour help.
4. Weight: weak. A turn is a half turn with a hop, a flash and a sizzle; a full plate holds the stage 4 ticks. A serve
   has no hit stop, only the arc, the clink and the number.
5. Motion: skewers drop, bounce and squash; the turn eases. The fork reaches with the arm, but the cook's kick is the
   kit's kick into the air, which reads as a kick more than as pulling a skewer.
6. Shadows: grills, table, floor things and fighters have them. Skewers in the air have none.
7. Late parts: smoke and drips trail the meat; nothing else loose.
8. Silhouettes: grills and skewers yes; the pieces of meat are small (about 20 px), so the picanha's fat cap and the
   sausage twine are hard to see.
9. City: brick like the old gasworks behind, a gourd of mate with its straw and a thermos by the grill, the sunset colours.
10. No plain shapes: the table is still close to two boxes; the plates are plain ovals.
11. The end is bigger than the beginning: hotter coals and more flames in the last ten seconds, a cleared grill, the
    plate held high. The final rush could be louder.
12. The moment to show a friend: a black skewer trailing smoke over the screen into the other cook's mouth.

## Weak points

- The two-tone pieces (upper half the side facing up, lower half the side on the coals) are clear in a still and in
  motion, but small. A closer camera or bigger pieces would help, at the cost of fewer skewers.
- A cook who never turns their meat can still score 10 for raw skewers; the bot never does this, a child might.
- Serving a burnt skewer on purpose costs you the skewer and the other cook 0.8 s. It is a joke, not a strategy, but a
  player could use it.
- Only the player's score shows when alone; the rival's points are only seen in the ending (who cheers).
- I looked at three films (two players twice, one player once) and the contact sheets; I did not play it with a keyboard.

## Next

Bigger meat with a clearer fat cap, a hit stop and a burst on every serve, a short drum roll in the last five seconds,
and a proper drawn table and plates.

## Second pass

A player would say: **"Nothing happens for eight seconds, and I cannot see which meat is ready."**

| line | before | after |
|---|---|---|
| 1 clear | 0 (0-4 s) | 1 (1.8 s) |
| 2 announced | 1 (8 s, tiny sparkle) | 2 (4 s, 14.7 s) |
| 4 weight | 1 (8.5 s, 11.2 s) | 1 (8.4 s, 15.3 s) |
| 10 real things | 1 (6 s, muddy brown meat) | 1 (5 s) |
| 11 the end | 1 (26.5-28.5 s, a still picture) | 2 (26.9-28.5 s) |
| **total** | **4** | **7** |

Three changes:

1. **The meat speaks.** Three colours that cannot be mixed up: pink is raw, gold is ready, black is burnt. The pieces are taller. A round arrow says "turn me", a golden arrow up says "take me off".
2. **It starts at once.** The first four skewers drop in within two seconds and are half done, so the first turn comes after about two seconds and the first points after about four (it was almost nine).
3. **Serving and the end have weight.** The plate jumps and the game stops for an instant when a good skewer lands. At the end the fire of the winner leaps up and thirteen skewers rain onto one plate; the loser gets the last black one.

The marks were given by a fresh agent (Claude) that had not worked on the piece. It got the old and the new film under neutral letters, without being told which was which. It saw pictures only: nobody has listened to the sound or played with a keyboard. After these marks the two "+150" labels, which covered each other, were moved apart, and the same judge looked again: 7.

Still weak: turning a skewer has little impact. The judge says the golden meat looks a bit like corn or bread. Around 15 s arrows, numbers and falling meat come together. A draw has no joke about the loser.

## Three and four

**Three: three grills with three skewers each**, one cook at each, and a longer table with three plates. The meat and the cooks keep their
size; a grill is one skewer shorter. **Four: two grills with two cooks each.** The grills are the ones for two, with four skewers. Two cooks
at one grill push each other aside and share the points.

- **Who eats the burnt one?** With two it is the other cook, as before. With three it flies to whoever has the most points of the other two,
  so the leader is held back. With four it goes to one of the two cooks at the other grill, the one who is not chewing already.
- **The end.** Every winner gets a plate and a heap of meat, everybody else a last black one and a green face.
- **Fair.** Grills and ends turn with each game. **Wins by place**, games of the bot: three 10, 12, 8 in `check` and 40, 32, 31 in 80
  others; four 14, 18, 17, 13 in `check` and 50, 48, 45, 47 in 80 others (a draw counts for all who share it).
- **Length.** 28.5 s, as with two. The first 1.5 s show an arrow over each head.
- **One and two did not change.** Twelve games each with one and with two, compared tick by tick with the piece of the second pass:
  identical.

This branch stands on `piece/barbecue-second-pass`. If that one is merged first, only the part for three and four is left here.

Weak points: with four, two friends often want the same skewer and stand shoulder to shoulder; the arms then overlap. With three the
outer grills reach the edge of the screen. Watched on film, not played by hand.
