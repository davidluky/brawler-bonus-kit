# Full moon (weather_fortaleza_moon)

A warm night on the same beach as `weather_fortaleza`. A blue veil (never black) lies over the whole picture behind the fighters, darker at the top of the sky. One big yellow moon stands low over the sea, in a fixed place of the screen (492, 126): the street scrolls, she does not. She has soft seas on her face, one bright young crater and a pale halo. The painted sun and its glitter are covered with the colours beside them.

Under the moon a road of light runs over the water to the sand: a soft column and 72 short strokes that swell and shrink at their own speeds and then come back somewhere else, narrow at the horizon and wide near the sand. The road is cut by hand-measured spans of open water, so it passes behind the boat, the sails, the rocks, the fishermen, the umbrellas, the bike and the palm trunks, and it never lies on the sand.

Every 5 to 8 seconds a larger wave is born at the horizon and runs in, faster as it comes. A dark face and a pale crest cross the whole sea; where the crest crosses the road it shines and arches, the road bends to one side, and behind it the road is broken in scattered dim pieces. At the sand the foam spreads in overlapping scallops, brightest in front of the moon, and the wave sounds. The road closes again from far to near, about a second behind the crest, and the foam thins and draws back.

Now and then a thin cloud slides across the moon: puffs on a long low body, its edge lit near the moon; the road and the halo dim while it covers the moon and come back. Once in a while a fish jumps, golden inside the road and pale outside it (dark body, lit back, a splash at each end) and leaves two rings that open and fade. Stars in the open sky only (not over the palm leaves), small warm windows in the far towers that go out or come on slowly, the street lamp lit with a faint cone, a soft warm pool on the promenade and three moths on paths that do not repeat (the turned lamp has its own).

Light version: the veil, the moon (two seas on its face, a smaller halo), the column and 16 strokes, the waves and foam with fewer pieces, the cloud, one ring of lamp glow. No fish, no moths, no stars, no windows.

Sounds, made by numbers and not listened to: `breath`, a slow filtered noise that opens and closes every four or five seconds; `wave`, a low swell and a longer crash on the tick the crest reaches the sand; `plop`, a small drop when the fish falls back (full version only).

## Third round of repairs (cards/repairs_3.md)

- **Two moons.** The moon, her halo, her cloud and the road of light now have one fixed place on the screen. A table of open sky (`SKY_ROWS`,
  measured from the painting like the table of open water) lets palm leaves, trunks, sails, the hut, the lamp posts and the towers
  pass in front of her. She is higher than before, because on the horizon the tall towers hid her for seconds.
  Proof: 24 pictures along two panels and more (`view_x` 0 to 2000, so parts of four panels), one moon in every one.
  The kit's own film only walks to 480; I made the long walk with a small script outside the piece.
- **The foam** has its own clock (`s.foam`): in 154 waves the next one never took its place before 302 ticks, and it needs 190.
- The weather now repeats for any `view_x`, not only for two panels.
- `check` GREEN: about 2.2 ms full and 1.4 ms light to draw, dearer than before (1.03 and 0.28), because the moon is drawn line by line.
- Weak: thin ropes and the fishing rod vanish in front of the moon, and the edge of a palm leaf against her is stepped, 2 px high.

## Films (of the first version)

Filmed six times and judged on the contact sheets, on full-size still frames, and on crops that follow the moon while the camera moves, 24 frames in a row for the large wave. I also filmed `weather_fortaleza` once and put a frame of each side by side: pink sunset with blowing sand against a blue night with a moon; they read as two different days at once.

What the films changed:
- First film: the night read at once, but the veil was purple (the pink sky showed through), the large wave was almost invisible, the road was narrow, the halo was a set of visible rings and the seas of the moon looked like clouds with a square crater.
- The veil is now bluer and thicker in the sky; the halo has nine faint rings; the seas are smaller and softer; the road is wider near the sand.
- The wave got a darker face, a stronger crest broken in pieces of different strength, and a clearly darker broken stretch behind it; its crest now sinks into the foam instead of vanishing.
- The foam was a flat bright bar: now overlapping scallops at slightly different heights.
- The cloud was a chain of flat dark beads: now a long low body with puffs on top, a darker belly and a lit edge.
- The pool of the lamp was too faint to see; it is stronger in the full version and weaker in the light one, where it looked like a plate.
- The first cloud, fish and wave were moved earlier so the film shows each of them while the moon is still on screen.

## Weak points and what I would do next

- The strokes are flat dashes, two or three pixels tall. Up close they read as pixel glints; a softer, more varied glitter would be more beautiful.
- The crest of the wave is a straight line across the sea with only a small wave in it; real swells curve and break unevenly.
- The open-water spans were measured by eye from the painting in bands of 2 px. Thin things (fishing rods, ropes) are crossed by the light, and the crest may touch an edge by a pixel.
- No thin line of moonlight beside the fighters' feet: in the film the kit draws its sample fighters at fixed places, not from `s.heroes`, so I could not place it where they really stand.
- I judged the motion on still frames and crops, not by playing it by hand, and the sounds were not listened to.
- Next: a fisherman's lantern on the boat, and a moonlit edge on the palm leaves.
