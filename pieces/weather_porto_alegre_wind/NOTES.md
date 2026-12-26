# The cold south wind (weather_porto_alegre_wind)

The winter wind that comes over the plains: cold, dry and straight. A thin blue veil turns the sunset of the painting into a cold evening, the sun becomes a hard white coin, and long thin clouds are pulled across the sky from left to right (drawn only where the painting shows sky, so the chimney stands in front of them). The smoke of the chimney lies flat in a long band.
The wind has a pulse drawn in `tick`: strong, stronger, a second of rest. Thin lines of dust and dry grass run low over the street, all one way, faster and slower with it. The river has short white caps that come and go. Three birds beat into the wind and do not move forward at all; a gust pushes them back a little and they fight their way back. The dry grass of the lawn leans.

Travellers come along the back of the street, behind the fighters, one every few seconds, from a shuffled bag of the five kinds, so all five come in turn and never the same kind twice in a row:
- a black gaucho hat with a flat crown and a band, rolling on the edge of its brim, leaning and wobbling, the light running round the crown; in the air it turns over;
- a newspaper with no letters (grey blocks and bars only) that opens and folds, slides flat on the floor and flutters when it flies;
- a ball of dry grass that hops, squashes a little when it lands and raises a puff of dust;
- an umbrella blown inside out, one rib broken, skidding and rocking on its side; in a gust it rises like a cup and tumbles;
- a red scarf with a fringe that swims head first, its body waving behind it like an eel.

Every 7 to 10 seconds a gust comes from far to near: a dark ruffle with white flecks runs over the water from the horizon to the railing, then leaves tear off the palms and the round trees and three fronds of each tall palm stream out flat, then a sheet of dust runs over the street from the back to the front and whatever lies on the floor takes off. A whistle rises in the wind with it. When the gust finds the scarf over the railing, the scarf is caught: its head goes to the top rail, its body swings up over the rail and then streams and beats to the right with a knot around the rail, for about two seconds; then it comes loose, the end that was beating leads, and it swims on.
In front of the fighters there is only low dust near the floor and, now and then, one dry leaf. Nothing large crosses a body or a face. No purple flowers, no lamps, nothing flashes.

The light version keeps the veil, the sun, three clouds, the smoke band without puffs, the waves, the birds, fewer dust lines and fewer leaves, and draws only one traveller at a time (the oldest one).
Sounds: a long wind made of overlapping soft swells, a whistle on the "stronger" beat, a gust with a rising whistle, paper, the umbrella, and a flap when the scarf is caught and freed.

## Looks

Filmed six times, looking at the contact sheets and at full-size stills and enlarged crops of the gust (water, trees, street), the scarf on the railing and each traveller (`bash kit.sh check weather_porto_alegre_wind`: GREEN). One still of the film was put beside the preview of `weather_porto_alegre`: that one is a warm violet dusk with lamps and purple flowers, this one a cold blue evening with a white sun, long white clouds and things blowing along the street.
What the films changed:
- First film: the veil was far too weak, the picture stayed pink. It is now a stronger blue gradient that runs without a seam from the sky to the street. The clouds were thin white lines; they are thicker, brighter and have a shaded underside. The smoke was a row of dashes; it is now a flat band that thins out, with puffs on top.
- The hat first read as a black ball with a fuse, then as a loudspeaker; it is now drawn as a profile gaucho hat, leaning on the edge of its brim as it rolls.
- The scarf, when caught, crumpled into a red knot. Now its body swings up over the rail and then streams to the right, and on release the beating end leads, so there is no jump. It was caught where the camera then carried it behind a fighter for two seconds; it now starts nearer, can be caught on the bend of the railing too, and holds for 1.6 to 2 seconds, so the film shows the whole catch between the fighters.
- The leaves were round green balls, then too many thin zigzags; they are leaf shapes now, fewer. The streaming palm fronds were dark green combs that looked pasted on; they are now filled blades in the colours of the painted palm, drawn under the veil.
- The lawn grass was a bright hatch; it is now a few olive tufts. The dust on the street and the sheet of the gust were invisible at first; both are brighter now.
- The same kind of traveller came back too soon (scarf, hat, scarf) and the ball of grass never came; the shuffled bag fixes both. The umbrella flew off the top of the screen and the ball of grass hopped too high; both are capped.

## Weak points and what I would do next

- The travellers are small, because they pass at the back of the street, behind the fighters. The scarf on the railing is the clearest; the others are best seen in a gust.
- The streaming fronds are drawn on top of the painted palms; the painted fronds themselves do not move, only three extra fronds per tall palm do.
- The clouds are made of columns (5 px, 12 px in the light version), so their ends are stepped, in the pixel style of the painting but a little stiff.
- In a game the scarf can be caught behind a fighter, since the camera follows the fight.
- The leaves torn off in a gust are many small flakes; at full size they can read as confetti for a moment.
- The sounds were made by numbers and were not listened to; nothing was played by hand.
- Next: let a gust lift the lying paper over the railing into the river, and give the birds a moment where one gives up and is blown away backwards.

## Third round of repairs (cards/repairs_3.md)

1. The long clouds pass behind the chimney along its real outline, without a gap, and have round backs, a body and a shaded belly. Two of them were cut by the roof of the factory: they now pass above it.
2. The light version shows all travellers, so a new one is never missing while an old one is out of the screen.

Weak point: near the big palm the clouds still stop at a straight height instead of passing behind the leaves.
`check` GREEN, film looked at (one picture every 2 seconds). Not played by hand, sounds not listened to.
