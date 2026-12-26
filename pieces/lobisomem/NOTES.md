# Lobisomem (boss, Porto Alegre)

Made by Claude (AI).

A thin, tired man in a striped poncho stands on the lagoon front of Porto Alegre at night, under a full moon hidden by a
cloud. The cloud slides off, the moonlight sweeps over the stones and reaches him, and he changes joint by joint: the
hands drop to the floor first, then the back bends, the legs fold, the face grows long, the ears and the tail come last.
The poncho rips off and lands on the street. He sits and howls at the moon.

**The rule.** Big clouds come in over the gasworks chimney and cross the moon. Their shadow sweeps over the street from
right to left, a little ahead of and behind the moment the moon is hidden (the shadow on each point of the floor is the
moon's cover shifted by at most about half a second). Where the shadow reaches him, he shrinks back to a man (tail and
face first, hands last), cannot attack, hugs himself and goes to fetch his poncho, and every blow counts double. When the
light comes back he clutches his head and grows again, ripping the poncho off once more if he managed to put it on.
Before a shadow reaches him the wolf looks up at the moon, ears back, and slinks away from it; he starts no attack then.
All clouds are in `s`, so the light is part of the rules and the same on both computers.

**Attacks** (each with a body warning of 26 to 44 ticks, and an answer):

| attack | body warning | answer |
|---|---|---|
| pounce | crouches flat, hind end wiggles, then a long leap; too close, he springs back first | step out of the landing spot |
| run | forequarters low, claws scrape the stones with sparks, back arched high, then a rotary gallop down the lane | leave the lane |
| bite | rears half up, head pulled back, jaws open; snaps and shakes the head | guard, or step back |
| dig | turns his back, butt up, front paws dig; earth and cobbles fly behind in a fan | guard, or a lane between clods |
| howl (phase 2) | sits, chest swells, muzzle to the moon; rings roll over the floor | guard, or jump the rings |
| twin (phase 3) | the pounce lands squashed and bounces at once into a low quick leap | step away again |

**Phases.** 1: slow clouds and long nights, one attack and a rest. 2: more clouds, faster; he circles in and out of the
hero's lane and often howls right after he grows back. 3: the moon turns red, the clouds race, the nights are short, he
barely rests and every pounce is followed by the twin.

**Entrance** (about 2.3 s): the man, the moonlight arriving, the change, the poncho flying off, the howl.
**Defeat**: the sky goes pale and the sun comes up over the lagoon, the fur falls off him in tufts, he is a kneeling man
again and stands up; the morning wind blows his poncho closer, he wraps himself in it, sips a chimarrao, bows to the
heroes and walks home with small polite steps. If the heroes lose, he sits and howls at the (red) moon instead, or, if
he was caught as a man, waves shyly.

No blood (the mouth is dark inside, the teeth are white, a hit is a white flash and a burst).

`bash kit.sh check lobisomem`: GREEN. The bot wins 62 % alone (55 s on average) and 71 % in pairs (61 s). Frame time
about 0.8 to 0.9 ms. Every attack has an answer in the corners too (90 situations).

## Against BAR.md, honestly (seconds of the two player film)

1. Readable: mostly. The entrance (0-2.3 s) shows the whole rule once: moonlight on him = wolf. The first night (12.3 s)
   shows the other half. Whether a first-time player links the floor shadow to the change without words is the thing I
   am least sure of.
2. Announced: every attack has its pose before the red area matters: crouch and wiggle (8.6 s), the scraping run windup
   (3.0 s), the sit and swelling chest of the howl (33.4 s), the turn and dig (26.1 s).
3. One main thing: the wolf is the biggest, darkest shape with yellow eyes; the moon and the shadow on the floor are the
   second thing. When both heroes stand on top of him the eye has to search.
4. Weight: a hit freezes him for 3 ticks when he is not in an attack, flashes him white, leans him away, with a burst
   (gold when he is a man). Landings squash the front legs and raise dust (8.6 s, 58.4 s).
5. Motion: poses are blended with ease curves; the gallop bends and stretches the back. Turning round squashes him to
   45 % width for a few ticks, which still looks a little thin.
6. Shadows: contact shadow under everything, a long moon shadow on the lit floor, dust on landings and skids.
7. Late parts: the tail lags the body, the poncho fringe flutters, the poncho flies and settles.
8. Silhouettes: the wolf is drawn as one shape (all the ink first, then the colour) with fur tufts on its edge, so no
   joint shows; the head is one outline that slides from a man's head to a wolf's. The man is thinner and plainer.
9. City: the kit's Porto Alegre background turned to night (the gasworks windows lit), a gaucho poncho (pala) and a
   chimarrao. The sunrise is the background itself appearing again.
10. No plain shapes: the moon has seas and a rim, the clods are earth with a cobble, the poncho has stripes, folds and a
   fringe. The small lit windows of the gasworks at night are plain rectangles.
11. The end is bigger than the beginning: the red moon of phase 3 (from 47.4 s), then the sunrise (69 s).
12. The moment to show a friend: the sunrise, the fur falling, and the man in his poncho sipping and bowing (69-76 s).
   Second: the red moon howl with the rings on the floor (49.6 s).

## What I would do next

- Play it by hand: everything above comes from the bot and from the film; I could not play it with a keyboard here.
- The win rate moves a lot with small changes (24 fights per side); it sits inside 40-80 % but not in the middle for pairs.
- The man could have more personality (a hat, a moustache, a proper face), and the far legs of the wolf are simple.
- A sound of the morning (birds) under the rooster.

## Poses for the artist

There is no shared drawing for the lobisomem; everything is drawn by code. The body is one skeleton (hip, middle of the
back, shoulder, head, four feet) with a man pose and a wolf pose for each moment, blended part by part, so the change can
be drawn as a series of in-betweens.

| name | what the body does, ticks |
|---|---|
| intro_man | thin man in a poncho looks up at the cloudy moon, shoulders down, 46 ticks |
| grow | hands drop to the floor, back bends, legs fold, face grows long, ears and tail last, poncho rips at the middle, 32 to 46 ticks |
| shrink | the same backwards: tail and face first, hands come up last, he ends hugging himself, 26 to 40 ticks |
| intro_howl | sits on the haunches, chest swells, muzzle to the moon, howls, 50 ticks |
| trot | four legs in diagonal pairs, back level, head low, tail swinging late, loop of about 60 px |
| uneasy | stops, ears back, looks up at the moon over the shoulder, tail low, loop |
| pounce | crouches flat 22 ticks, hind end wiggles 14, leaps 12 ticks stretched long, lands on the front paws, shakes, 76 ticks |
| twin | lands squashed, bounces into a low quick leap at once: 12 crouch, 14 in the air, lands, 60 ticks |
| run_windup | forequarters low, front claws scrape the stones in turn, back arched high, tail stiff, 42 ticks |
| gallop | rotary gallop, the back bends and stretches, all four feet off the ground once, loop of 16 ticks |
| skid | front legs stiff far ahead, hips low, slides, then turns round, 32 ticks |
| bite | rears half up 26 ticks, head pulled back, jaws open; snaps forward in 4, shakes the head 24, settles 12 |
| dig | turns his back, butt up, front paws dig fast 36 ticks, hind legs kick back once, settles, 72 ticks |
| howl | sits, chest swells 44 ticks, muzzle up, howls 48 ticks with the head trembling, gets up 12 |
| phase | rears on the hind legs, front paws up, howls at the moon (red in phase 3), 80 ticks |
| man_walk | stooped thin man, arms hugging himself, small shy steps toward the poncho, looks around, loop |
| man_cower | in the poncho, edges away from the heroes, peeks at the moon, loop |
| dress | bends for the poncho 14 ticks, throws it over the head 16, smooths it 14 |
| hurt_wolf | freezes 3 ticks, white, leans away, ears flat, 7 ticks |
| hurt_man | yelps, leans away, 7 ticks |
| defeat | staggers, sits, the fur falls in tufts, shrinks into a kneeling man who stands up, 140 ticks |
| walk_home | fetches the poncho and wraps it, sips a chimarrao, bows deeply, walks home with small polite steps |

## Third round of repairs (cards/repairs_3.md)

1. The shadow breaks every attack, whenever it comes: the danger goes away and he shrinks. If he is in the air he ends the leap first and lands as a frightened man, without hurting. Only earth already thrown flies on.
2. He takes double from the first tick of the shrinking.

*Proof:* 24 bot fights, 19,600 ticks in the shadow: ticks of an attack there 1368 before, now 65; ticks that hurt 251 before, now 14 (the shadow moves after the rules, so each is the one tick when it arrives); plain blows 33 before, now 1.

The bot wins 17 and 16 of 24 (before 15 and 17). Weak point: in the air over the shadow he still takes plain damage until he lands.
`check` GREEN, film looked at (one picture every 3 seconds). Not played by hand, sounds not listened to.
