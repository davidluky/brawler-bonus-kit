# The Blonde in the Mirror (boss, Rio)

Made by Claude (AI).

The ghost every Brazilian child was told about, under the arches of Lapa. A tall pale girl in an old pale school dress with a
navy sailor collar and tie, white socks and black shoes, very long platinum hair with a navy bow, cotton in her nose and a comb
she never puts down. She floats a hand above the street and is very offended to be woken. Standing mirrors with cream frames,
blue tile dots and a sprig of bougainvillea (taken from the arches and the flowers of the backdrop) line the street, and she
walks from one to another. She is drawn entirely by code, from the folklore alone: there is no shared drawing for her.

Attacks, each told by the body first (the red area comes with it, never alone):

- **slam** (step away): one arm up high for 38 ticks while a green school stall door rises out of the street and wobbles; the arm
  chops down and the door falls flat along its length.
- **puddle** (step away): she wrings her hair like a towel for 40 ticks, water runs along the street to you; she flips the hair
  back and the puddle surges. It stays a while and you skate on it.
- **reach** (guard, or leave the lane): from inside the glass the arm pulls back and trembles 34 ticks, the glass darkens, then the
  arm shoots out of the real mirror along its lane, long and rubbery. The false ones only press a palm on the glass.
- **swap** (jump, or stand aside): she and one reflection press both palms on the glass for 30 ticks, both glasses glow, then they
  change places, gliding low across the street like divers.
- **paper** (phase 2, jump or change lane): both arms up wide, two rolls of toilet paper peek in at both ends of the street; she
  claps and they race towards each other at knee height, unrolling.
- **corridor** (phase 3, stay between the rows or guard): every image pulls both arms back and the hair stands out for 44 ticks,
  then arms come out of every mirror of the back and the front row.

**Weakness: the hair.** In the glass every mirror shows her, exact. Only the real one moves her hair the right way round: it
hangs and follows her comb. In every false reflection the hair floats up like a fan. Hit the real mirror: it cracks, she is
thrown out of it solid, lands on her bottom with a squash and sits dazed with the two cotton balls from her nose circling her
head, taking double. Hit a false one: it goes "tink" and the reflection giggles at you behind its hand.

**Phases.** 1, the stroll: she floats along the street, two attacks, then a long slow spell in the glass. 2, hide and seek (at two
thirds): she stamps, the mirrors hop to new places and a fifth one rises; short visits to the street, quick hops from glass to
glass, and the paper storm. 3, the corridor (at one third): six mirrors line up in a back and a front row; bursts of three fast
moves, then a long calm combing pause (the moment to read the hair), and the corridor.

**Entrance** (0 to 2.2 s): four mirrors rise out of the street and wobble to a stop, three knocks on the middle one, the glass
ripples and clears on her combing her hair, she steps out (the hair arrives late), floats down, yawns with both arms up and puts
her hands on her hips, nose up: "Hmph!".
**Defeat**: her books pop out and the school bell rings on top of the last mirror. The other mirrors sink. She sighs, picks up her
books, hugs them, nose up, and floats to the last mirror; she climbs in and walks away, it closes like a door, and her hand waves
once in the glass. If she wins, she laughs behind her hand.

`bash kit.sh check loira`: GREEN. The simple bot wins 15 of 24 alone (62 %) and 17 of 24 in pairs (71 %), about 84 s per fight.
Frame time 1.5 to 2.7 ms. Several films were made over three sessions; the last one (two bots, 71 s) was looked at in contact
sheets and full-size frames.

## Against BAR.md, honestly (seconds of the final film, two bots)

1. Readable: yes for who she is (the entrance at 0 to 2.2 s shows a girl coming out of a mirror). The hair tell is readable at full
   size: at 64.0 s five reflections have their hair fanned up and only one hangs straight. At the size of a phone it is small.
2. Announced: every attack begins in the body 30 to 44 ticks before the blow and has its red area; the check finds an answer for
   every warning in all four corners.
3. One thing at a time: mostly. In two players both heroes stand on her and the three bodies make one knot (1.5 to 5 s, 37 to 42 s).
4. Weight: every hit freezes her and her warnings for 3 ticks (5 when the real mirror cracks) and the kit plays the hit sound on that
   tick; the crack, the throw and the squash on her bottom read well at 64.0 to 64.7 s.
5. Motion: poses blend, the arm winds up before the slam and the chop overshoots. Floating makes her glide by nature; the dress and
   hair keep that from reading as sliding, but not always.
6. Shadows and splashes: she, the mirrors, the doors and the paper rolls have shadows; the puddle splashes and spreads (40 to 42 s).
7. Late parts: the hair and the dress trail the body and arrive late when she steps out of a mirror (1.2 to 1.6 s). Yes.
8. Silhouette: the long hair, the bow and the floating dress read in black. The limbs are rounded tubes like the kit's stand-in
   fighters.
9. City: Lapa's arches; the mirror frames take the cream of the arches, the blue of the tiles and the pink of the bougainvillea.
10. No plain shapes: the mirrors have frames, tile dots, flowers, glass with a sheen and cracks; the door has panels and a latch.
    The mirrors are big things in front of the backdrop, drawn by code (see the lessons below).
11. The end is bigger than the beginning: phase 3 fills the street with six mirrors and a corridor of arms; the defeat is the bell,
    the books and a mirror that closes like a door (66.7 to 70.5 s).
12. The moment to show a friend: 64.0 to 64.7 s, a kick on the one mirror whose hair hangs down, the glass cracks and she tumbles
    out onto her bottom with the cotton balls circling her head. A close second: the mirror door closing at about 70 s.

## The lessons of STATUS.md

- Only the winner cheers: in a boss fight the heroes cheer together after her defeat; if she wins she laughs behind her hand.
- No empty wait: the long combing pause of phase 3 is the moment to read the hair, not a stop.
- Big things in front: no shared drawing fits. A standing mirror is the largest thing drawn by code here. The drawings that would
  help: `mirror_stand` (about 110x190, cream frame, tile dots, a sprig of bougainvillea, empty glass), `mirror_cracked` (the same,
  cracked) and `stall_door` (about 190x60 lying flat, school green).
- A freeze must not eat an event: the hit freeze holds `s.boss.t` still, so every `b.t == N` event still happens once.

## Weak points

- In two players the heroes stand on her and the bodies make one knot.
- The hair tell is clear at full size and small on a phone; a second sign (the reflection's comb in the wrong hand, or a slight
  shimmer) could help.
- She floats, so on some turns she reads as gliding.
- The paper rolls and the corridor arms are plain next to the backdrop.
- The sounds were made by numbers and nobody has listened to them yet. Nobody played it with a keyboard.

## Next

Shared drawings for the mirrors and the door, a second sign for the real mirror, a better spread of the two heroes around her, and
listening to the sounds.

## Poses for the artist

- **intro**: seen in the glass combing, steps out of the mirror, floats down, a big yawn with both arms up, hands on hips, nose up: Hmph!, 130 ticks
- **idle**: floats a hand above the floor, combing her long hair from the crown down, the other hand on the hip, loop of 96 ticks
- **walk**: the same, leaning forward, gliding; dress and hair trail behind
- **step_in**: glides into a mirror, shrinking into the glass, 22 ticks; step_out is the same backwards
- **glass**: half figure inside a mirror, combing; the real one's hair hangs, a reflection's hair floats up
- **slam**: one arm up high for 38 ticks, leaning back; chops down in 5, recovers 30
- **puddle**: gathers the hair in front and wrings it like a towel for 40 ticks, then flips it back over the shoulder
- **reach**: in the glass, arm pulled back trembling 34 ticks, shoots out of the mirror long and rubbery, 12, back in 24
- **swap**: in the glass, both palms on the glass 30 ticks; then glides low across the street like a diver, hair streaming, 26
- **paper**: both arms up wide 36 ticks, then a clap in front
- **corridor**: in the glass, both arms back, head back, hair standing out 44 ticks; then both arms out sideways
- **thrown**: flies out of the cracked mirror tumbling, arms and legs flailing, lands on her bottom with a squash, 36 ticks
- **dazed**: sits on the street, legs out, hair in a puddle around her, eyes in spirals, two cotton balls circle her head; gets up and stuffs them back in her nose, 122 ticks
- **giggle**: a reflection hit by mistake, hand over the mouth, shoulders shaking, eyes shut, 54 ticks
- **phase**: stamps one foot, fists down, shoulders up, hair flares out: Hmph!, 72 ticks
- **laugh**: she won, hand over the mouth, shoulders shaking
- **defeat**: books pop out, the school bell rings, she sighs, picks up three books in two bends, hugs them nose up, floats to the last mirror, climbs in and walks away; it closes like a door, her hand waves in the glass, 252 ticks

## Third round of repairs (cards/repairs_3.md)

1. If both strike the mirror on the same tick, both blows count double. *Proof:* 24 life (before 12), then she is thrown out once.
2. If that blow takes the last of a third, she is thrown out and lies dazed first, and only then her mood changes. *Proof:* thrown, dazed, new mood (before, the throw was lost).
3. The slamming door keeps the side it warned on.
4. The door, her arm and the sound now arrive together with the danger, on tick 41 of their drawing.
5. After the last blow the picture stops shaking.

The dazed time that is no longer lost made her easier for two: the bot won 22 of 24. Her life for two players is now 790 (was 700) and the check is GREEN again. Weak point: a fight of two lasts almost a minute and a half; that is long.
`check` GREEN, film looked at (one picture every 3 seconds). Not played by hand, sounds not listened to.
