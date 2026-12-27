# Mapinguari (boss, Curitiba)

Made by Claude (AI).

The forest giant of the old stories, on the street by the lake in Curitiba. Drawn from the stories alone, not from any
known picture: red shaggy fur all over, a hump of shoulders, one big eye in a small head sunk between them, long arms with
three claws, feet round and flat like wooden mortars, and a mouth in his belly with its own ideas. The head is slow and a
little sleepy; the belly is always hungry. Everything is drawn by code. The only shared drawing used is the araucaria cone
(`south/cone`); there is no tree or boss drawing for him in `art/`, so the araucaria, the fallen tree and the hill are code.

Attacks, each warned in the body for 38 to 84 ticks:

- **stomp**: one mortar foot rises in front of the belly, arms out for balance, lands; a ring of dust and cracks (jump).
- **sweep**: the front arm goes far back and low, the body turns away, holds, then the claws rake along the lane and leave
  scratches (jump, or change lane).
- **tree**: he reaches behind, tears a young araucaria out of the verge with its roots, lifts it and slams it along the
  lane (leave the lane). It lies there for a few seconds and one or two cones roll off it.
- **pull**: the belly yawns open while the head looks the other way, bored; wind streaks pull heroes and cones towards
  the mouth for about a second, then the belly bites (walk away against the wind, or guard).
- **stink** (phase 2): the head roars at the sky, the belly swells and burps green clouds onto the heroes (walk out). The
  clouds stay on the street for four seconds; inside them the feet are slow and the hero coughs. They hurt only on landing.
- **hunger** (phase 3): the belly leans out and opens, the heels dig in and the arms wheel back, then the belly drags him
  across the street mouth first while the legs scramble (leave the lane).

**Weakness.** While the belly is open (pull, hunger), hit a pine cone on the floor: the wind takes it into the mouth,
whichever way you hit it. A jump kick into the open mouth does the same. He chokes (6 ticks of hit stop, gold burst), his
eye bulges, he holds his belly, sits down hard with a thud and takes double for about 1.5 s with stars round his head;
then the belly coughs the cone back onto the street so it can be used again. Cones on the floor tremble and glow while
the belly is open, which is the hint. Outside those moments a cone hit at him only bonks off his fur.

**Phases.** At two thirds the brow comes down, stink joins and a stomp is followed at once by a sweep. At one third the
belly takes over: he walks in lurches (still, then a big pull forward), hunger joins, the eye turns orange, the belly
drools and the rests are short.

**Entrance** (2.2 s): the cones on the street hop, three heavy steps come in from the right with dust, he stops and
blinks, the belly licks its lips at the heroes, the head looks down at it, cross, and the belly snaps shut.
**Defeat** (about 4.8 s): the belly yawns a long yawn, he scratches it, sits, lies down; the red fur turns to grass, a
small hill that breathes, flowers come out and a young araucaria grows on its top.

`bash kit.sh check mapinguari`: GREEN. The simple bot wins 14 of 24 alone (58 %) and 17 of 24 in pairs (71 %). Every
attack has an answer from the four corners. Frame time about 0.8 to 1.3 ms here.

## Against BAR.md, honestly

1. Readable: yes for the big things. The open belly and the wind say "danger, come closer" at once; the red areas match.
   The cone trick is hinted (the cones tremble with a ring) but not obvious to someone who never saw it happen.
2. Announced: every attack starts in the body: foot up, arm back, hand behind the back, belly yawning, head back, heels
   digging in.
3. One thing at a time: mostly. With two heroes standing at his belly the three bodies make one knot, and the heroes
   often hide the mouth.
4. Weight: 3 ticks of hit stop on a blow, 6 on a choke; a short pale flash and a lean away; the fur swings after on a
   spring. Every step lands with a thud, a small squash, dust, and the cones hop.
5. Motion: states blend over 9 ticks, so no pose jumps; stomp and slam ease in, the recovery eases out.
6. Shadows: him, the cones, the clouds and the fallen tree have shadows; dust at each step; cracks after the stomp.
7. Late parts: fur tufts on the body, the arms, the knees and the crest hang down and follow the body late.
8. Silhouette: a shaggy hump with a small head and long arms reads in black. The arms are still smooth tubes under
   their tufts.
9. City: the araucaria and its cones are the Parana pine of the park behind him; the purple dust matches the street.
10. No plain shapes: the cone is the shared drawing; mouth with lips, two rows of teeth and a tongue; mortar feet.
11. The end is bigger than the beginning: phase 3 drags him across the street; the defeat turns him into a hill.
12. The moment to show a friend: the hunger rush with the belly wide open (from about 37 s in the film), or the hill
    growing its tree (from about 52 s).

## Weak points

- In pairs, a hero who punches all the time keeps him pale with hit flashes, most of all while he sits choking.
- The bots find the cone trick seldom (4 chokes in 24 fights alone): the film shows one choke only, near the end (46.7 s).
- The arms are tubes with tufts; a drawn arm with real fur and a hand would be much better.
- The clouds of stink look a little like a row of green balls.
- The tree held overhead is partly cut by the top of the screen in some places.
- The sounds were made by numbers and nobody has listened to them yet.
- I looked at the films, contact sheets and closeups; I did not play it with a keyboard.

## Next

Arms drawn with real fur, a clearer cone hint (a short dotted path from the cone to the mouth while the belly is open),
a softer flash, and a dust cloud that hides the change from fur to grass.

## Poses for the artist

- **intro**: three heavy steps in from the right, stops, the eye blinks, the belly licks its lips and the head scolds it, 130 ticks
- **idle**: hunched, breathing, knuckles near the knees, the eye follows a hero, the belly sniffs now and then, loop
- **walk**: heavy, the body drops on each landing, arms swing against the legs, fur bounces late, 37 ticks a step
- **stomp**: front foot rises to the belly in 30 ticks, arms out, lands in 8, squash and dust ring
- **sweep**: front arm far back and low with the body turned away, 32 ticks, holds 8, rakes forward in 7
- **tree**: reaches behind 16 ticks, tears a tree out 12, lifts it high 18, slams it forward 6, lets go
- **pull**: the belly yawns open in 18 ticks and inhales 58 while the head looks away bored, then the belly bites
- **chew**: the belly chews after a bite while the head turns back, 24 ticks
- **stink**: the head roars at the sky, the belly swells 24 ticks, then burps
- **hunger**: the belly leans out and opens, heels dig in, arms wheel back, 46 ticks; dragged mouth first, legs scrambling, 72; skids
- **choke**: cone in the belly, eye bulging, hands on the belly, coughs 26 ticks; sits down hard; dazed with stars, 80; coughs the cone out; stands, 148 ticks
- **hurt**: leans away from the blow, the fur swings after, 7 ticks
- **phase**: head and belly roar together, arms wide, fur bristles, 72 ticks
- **defeat**: the belly yawns, he scratches it, sits, lies down, the fur turns to grass and a young araucaria grows on the hill, 290 ticks

Also wanted from the artist: an araucaria held in two hands (with roots), the same tree lying on the street, and the hill.

## Third round of repairs (cards/repairs_3.md)

1. If the choking blow also takes the last of a third, the choking ends first and then he roars. *Proof:* pull, choke, phase (before: pull, phase).
2. A flying kick chokes him only from the side of the mouth. *Proof:* from behind it takes 13 and he does not choke (before: 26 and he choked).
3. During a freeze the other player's punch still finds the cone. Read, not measured.
4. He coughs up a cone only if he swallowed one. *Proof:* 2 cones before and after a kick (before: 3); never more than 2 in 20 bot fights.
5. When he turns he never gets thinner than half (the note of `cuca`).

The bot wins 14 and 16 of 24 (before 14 and 17). Weak point: after a kick he coughs with nothing coming out; a puff of breath would be good.
`check` GREEN, film looked at (one picture every 3 seconds). Not played by hand, sounds not listened to.
