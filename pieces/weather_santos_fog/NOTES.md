# Fog in the harbour (weather_santos_fog)

Early morning in Santos, and the harbour is gone. Everything above the quay is a pale grey and gold white, opaque, so the painted purple storm sky and its bolt are gone at every camera place, in the painting and in its mirror. The fog stops exactly at the top of the quay wall, the two iron posts, the coiled ropes and the containers: their outline was measured once from the painting outside the game and is written in the code as a list of points, so the posts, the ropes and the containers stand in front of the white.
Three curtains of fog lie at three depths, each with its own drift, its own slow billows and its own parallax; the nearest stands just behind the quay and lies on the water. The cranes of the painting were traced as lines, and each crane shows as a grey shape for a few seconds now and then, on its own slow rhythm; a far chimney with a thread of smoke does the same. Long thin wisps drift high up, and a warm place in the white shows where the low sun is. The water is milk, almost flat, with a few long ripples. The street keeps its wet stone, but its orange lights are veiled one by one, and a light haze lies on the quay and the containers, so the fighters stand out more than without the weather. Thin threads of mist lie on the street, never higher than an ankle; a few pass at the very front, below everyone's feet.

Every 12 to 15 seconds (decided in `tick`) a horn sounds, far away and low. Then a light shows very high in the white: the masthead. Then a vast soft shadow condenses under it and starts to slide, and only then it becomes a cargo ship: a raked bow with a red or green light, a mast, stacks of cargo, with white water at its foot. The fog parts ahead of the stem and closes behind it in slow rolling curls. The hull passes, then the bridge with a few lit windows and a funnel with its smoke come by, high and dim, and the fog swallows it all again. Its wave runs over the milk and reaches the quay a few seconds after the stem passed, slapping the wall with a white lip and a few drops along the stone. The ship comes from the left or the right, by chance, and passes behind the containers.
Between the ships, a gull comes out of the white, glides down and sits on one of the iron posts (the shared drawing `gull`), looks left and right, calls, crouches and flies back into the white. Drops hang from the coiled ropes, swell and fall. Small waves lap against the wall every few seconds.

Nothing flashes: the only light is the masthead, which comes and goes over seconds. No words and no sign on the ship. The light version has one curtain and the pale sky, the ship with less blur and no curls, fewer threads and ripples.

## Third round of repairs (cards/repairs_3.md)

- **The edges.** The stacked flat polygons are gone. Each layer thickens from nothing at its top and thins out on the water; wide soft
  lumps overlap along it. The far layer is the lightest and the slowest. The wisps, the curls, the smoke, the sun and the
  veils over the street lights are the same soft lumps. The legs of the cranes and the chimney fade into the fog from below.
- **The ship** is 756 px long instead of endless, so it can be read as one: bow, mast, cargo, bridge, funnel, stern, lights. The port no
  longer shows through it. Behind the containers it is still cut by their outline, because they stand in front of it.
- **The slap** is on the wave: the wave now runs by the clock of the horn and touches the wall in the middle of the screen on tick 600, from
  either side and at any place of the camera. It comes a little aslant, so the edges of the screen are up to 96 ticks before or after.
- `check` GREEN: about 2.2 ms full and 0.95 light to draw, and 3.1 of the 4.0 allowed in the slowest frames (1.35 before): softness costs.
- Weak: the ship is less vast than the wall it replaces, and its cargo is plain boxes.

## Looks (of the first version)

Filmed six times, looking at every contact sheet, full-size stills, closeups of the ship and of the gull landing, and a crop of the water band each time. After each film every frame was also scanned by a small script for purple pixels where the fog should be (`bash kit.sh check weather_santos_fog`: GREEN).
What the films changed:
- First film: in some frames the left part of the sky was not covered and the purple sky and the bolt showed through (an edge case of a number exactly at the screen edge). Fixed; the scan finds no purple sky in any frame since.
- The cranes first looked like a pencil drawing (thin lines), then like glowing double lines; they are now soft solid grey silhouettes, thicker, and each one is gone most of the time.
- The floor veils were round discs that looked like spots of light; they are now flat ellipses over each orange reflection.
- The curls behind the ship were rings and read as soap bubbles; they are now soft puffs that roll around a centre.
- The hull was one flat grey; it now has a darker lower half in two soft steps, a two-tier bridge and a raked funnel, and a white foam line at the stem.
- The water first was the whitest place of the picture, so the ripples and the wave of the ship could not be seen; the curtains now stop at the waterline and the milk is a little greyer than the fog, so the wave reads as it runs to the wall.
- The orange fighter was hard to read in front of the red container; a light haze on the containers fixed it. The container tops were lowered by 2 px in the outline, because a 1 px line of veiled sky showed above them.

One picture of this film beside one of `weather_santos` (storm with the bolt and the purple sky, against the white with the grey ship) reads as two different days at once.

## Weak points and what I would do next

- The cranes are my own tracing of the painted ones, as lines; they match the places and the shapes, not every strut.
- The gull lands on one of the two posts of the painting; when the camera is far to the right, the post (and the gull) is at the left edge of the picture, partly out of it.
- The fog parting ahead of the stem is subtle: it shows mostly as the near curtain dipping where the bow is about to come.
- The first ship of the film comes from the right, so it is behind the containers for its first seconds; the light comes first, so it still reads.
- The sounds (horn, slap, lap, gull) were made by numbers and were not listened to; nothing was played by hand.
- Next: a second, shorter horn from the ship when it is closest.
