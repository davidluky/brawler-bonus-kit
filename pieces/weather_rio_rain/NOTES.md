# Summer rain (weather_rio_rain)

The rain that everybody in Rio knows. The sky stays blue. One fat white cloud slides in high from one side, standing behind the tram, the railing and the flowers (it is painted only where the painting shows sky). A few big drops come first, far apart: a thick gold streak, a crown on the stone, a ring and a dark spot that grows in a few ticks and dries slowly.
Then it pours for five and a half to six and a half seconds, coming in over about a second: golden streaks, because the sun is still out, each landing at its own depth on the street with a crown and a ring, faint threads over the hills behind the arches, warm sun beams slanting through it. Glints of water run down the curve of each arch to its crown, and the crown hangs thin threads down to the balustrade, with spray at the foot. Pink flowers of the big plant come down with the rain, turning, and lie on the street. The street darkens and holds the white piers as wobbling reflections.
It stops within a second: the pour sound is cut, the drops thin out and fall slower, the threads break into beads and then single drips. Steam rises from the wet street in the sun and leans away to the right, a few glints wink on the wet stone, and the rainbow comes out behind the arches: above the deck, through the openings and the round holes, sliding slower than the arches when the camera walks. It stays three to four seconds and fades. Then the next cloud, after a time drawn in `tick` (the first time sooner, so that the film shows a second rain in the light version).

The musicians at the left stay dry: under the plant and the bunting no rain is drawn, from y 185 to y 362. Nothing flashes, the sky never darkens, there is no lightning and no thunder. The fighters get a dozen short thin streaks in front, with the splash at the front of the street; the light version has a third of the drops, no steam, and its own rainbow.

## Looks

Filmed five times, looking at the contact sheets, still frames at full size and a closeup of the end of the rain each time (`bash kit.sh check weather_rio_rain`: GREEN).
What the films changed:
- First film: the pour was far too thin and pale, it read as a drizzle. The drops are now more, longer and a deeper gold, the far threads are doubled, the warm veil and the beams are stronger.
- The cloud was first drawn as round puffs, high up: in the film it was a white sliver at the top edge, and when it was lowered it covered the tram, which looked wrong. It is now drawn in 4 px columns only where the painting shows sky, so the tram, the railing and the flowers stand in front of it, with a sunny rim on top and a lavender belly.
- The arch threads kept running for two seconds after the rain had stopped; now they break into beads within the second and only a few drips follow.
- The flowers were tiny dark dots; they are bigger and pinker now. The steam was invisible, then hard round bubbles; it is now a few soft leaning wisps.
- The rainbow came down too low and hid behind the hills; it is a little taller now, so its feet show in the openings.

## Weak points and what I would do next

- The cloud is made of square 4 px columns; its edges are stepped, in the pixel style of the painting, but a little stiff when it slides.
- The rain is a sunshower, not a wall of water: at the size of the contact sheet the streaks are thin. I kept it so, to leave the fighters easy to read.
- Where the big plant hangs over the right arches the rainbow's foot is hidden, so at some camera places only the top of the bow and one foot show.
- The water on the arches is glints along the inner curve and threads from the crown only; it does not run along the top of the deck.
- The shelter over the musicians is only "no rain there"; I did not draw an awning, to keep the painted bunting free.
- The sounds were made by numbers and were not listened to; nothing was played by hand.
- Next: puddles that keep the rainbow in them, and a gust that bends the threads for a moment.

## Third round of repairs (cards/repairs_3.md)

1. The cloud passes behind the tram, the wires and the posts: the list of open sky is now twice as fine (2 px). It is half as large, made of round lumps, with a lit edge, a white body, a lilac shade and a blue belly.
2. The drops in front of the fighters end on the near edge of the floor (y 474 to 485), not below it.
3. `_sky()` was never called: it is gone.

Frame time 2.75 ms while other films were running. Weak point: the cloud also stays behind parts of the small painted clouds, because their pink edges do not count as sky.
`check` GREEN, film looked at (one picture every 2 seconds). Not played by hand, sounds not listened to.
