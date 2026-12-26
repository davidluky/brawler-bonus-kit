# The night of the lanterns (weather_salvador_lanterns)

The same market as `weather_salvador`, but in the evening. A violet veil lies over the street, deepest in the sky, with a little pink low behind the hill; it deepens a little over the first ten seconds and a few stars come out. The painted street lamp warms up with one small dip and then holds, with a cone and a pool of pale light.
Under the painted flags hangs a line of twelve paper lanterns of our own, from the pole to the tree, and on the turned painting the same line (the four lanterns of it that the camera can reach). They hang dark and already sway a little. From 0.8 s a long pole with a small flame rises from behind the counters, touches the first lantern (a match), the paper fills with light from inside, trembles and holds; its orange or pink falls on the awning under it and makes a pool on the stones. The pole dips and walks to the next one, from the left to the right, about every 0.6 s, slower across the tree. Meanwhile five windows of the church on the hill light up one by one, softly, and small paper sky lanterns rise far away behind the hill, three or four at a time.
When all twelve burn (7.6 s in the film) the pole sinks away and a breath of wind comes from the left with a paper rustle. Each lantern swings a moment after the one before it, each at its own pace, with a short lean in the wind; the pool under it swings the other way, smoothly, and the tassels follow late. It settles in about four seconds. At 10.5 s one lantern gutters out with a soft puff, smokes, and about three seconds later the pole comes back and lights it again. After that a breath every 7 to 10 s from either side, never two at once, and now and then another lantern goes out.
Light version: five lanterns (orange and pink in turns), already lit, with their pools and the halo, no folds drawn when lit, no sky lanterns, no stars, no awning colour. Everything is in `draw()`, behind the fighters; `draw_front()` is empty, so the fighters keep their own brightness.

## How the films changed it

`bash kit.sh check weather_salvador_lanterns`: GREEN (frame 0.33 ms, light 0.18 ms). Filmed four times, looked at the contact sheets, single frames, crops of the lantern line every tenth of a second, and closeups of a lighting and of the lantern going out.
- Film 1: the dusk was far too weak, it still read as day with a purple filter; the lit lanterns were nearly white; the pools on the stones could not be seen; in the light version the pole came to light a lantern that the light version does not draw. The veil is now much darker and bluer on the ground, the paper stays saturated with a smaller yellow core, the pools and the awning colour are about twice as strong, and the pole and smoke only show in the light version for one of its five.
- Film 2: the swing was hard to see on 22 px lanterns and the wind took over two seconds to cross the line. Lanterns are 25 % bigger, the first breath is stronger, the wave is faster (about 0.13 s from one lantern to the next), the pools sit a little lower on the stones.
- Film 3: all five lanterns of the light version were pink. Each lantern now has its own paper, tied by hand not quite in turns, and the five of the light version alternate. The smoke of a lantern that went out was too faint and is now thicker and lighter.

## Weak points and what next

- The pools of light are soft ellipses on the curb line; on a busy pixel floor they read as a warm glow more than a clear round pool. Blending is plain alpha, so the light tints rather than lights.
- The swing of one lantern is a few pixels; it reads in the film as a running wave of tilts, but a single still frame shows little.
- The lighter's pole comes up from behind the counters with nobody holding it; nobody is drawn.
- The sky lanterns are tiny far dots; at the size of the game they could pass for sparks.
- The four lanterns of the turned line are the only ones there: the rest of that line is never on screen in the film (the camera goes up to 480 px), so it carries no lanterns.
- Next: a vendor's hand at the bottom of the pole, a second short line between the stalls, the lanterns lighting the flags just above them.
- The sounds (a match, a soft puff, paper in the wind) were made by numbers and were not listened to.

## Third round of repairs (cards/repairs_3.md)

In the light version, where the lanterns are lit from the start, no match is heard and no lantern shivers. *Proof:* 700 ticks, 0 matches and no shiver (before 12 matches and a shiver of 0.055 radians); the normal version still has both. The one lantern that goes out later is still lit again with its match.

Weak point: in the light version the first seconds now have almost no sound.
`check` GREEN, film looked at (one picture every 2 seconds). Not played by hand, sounds not listened to.
