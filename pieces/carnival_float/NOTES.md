# Take the float apart (bonus stage, Rio)

Made by Claude (AI).

A carnival float has broken down in the street and the samba will not wait. The float has four wheels, four sun lamps on
posts, four plumes of feathers on top of the lamps, a tower painted with the black and white waves of the promenade, and a
big papier-mache macaw sitting on the tower. Each part wants a different height of blow: a kick for a wheel, a punch for
a lamp, a jump and a kick for a plume. A gold ring sits on the part nearest each fighter, and a second ring closes on it
in time with the surdo. A blow on the drum holds the picture 5 ticks instead of 3, does double damage and, if it takes the
part off, scores double (wheel 100, lamp 150, plume 250).

Every part comes off by itself and flies away spinning. A lost wheel lets that corner of the deck down on a spring, so the
float sags and tilts. A lost lamp drops the plume it held onto the deck with a thud. The drums speed up at 8 s and again
at 17 s, and the float rocks more at each step. When the twelve parts are gone (or at 17 s) the tower folds and the
macaw flaps once, then falls onto the deck, furious. Then the ring jumps between its claws (kick), chest (punch) and
crest (jump kick). Every fourth drum it lifts its wings for 44 ticks over a red patch of street, then beats them:
guard, jump or stand clear. A beat knocks you back and costs time, never life. Newspaper shows through its paper as it
weakens. At the last blow light comes out of the cracks, there is a white blast, the sky fills with confetti, the empty
deck springs up and the fighters cheer.

One player: a part takes 2 hp (one blow on the drum). Two players: 4 hp (two blows on the drum), so the float lasts about
as long for a pair as for one. The macaw has 9 hp alone and 14 in pairs, and it cannot fall before 18.2 s.

`bash kit.sh check carnival_float`: GREEN. Frame time 1.13 ms with one player and 1.33 ms with two, on a machine
where the example bonus takes 0.30 and 0.48 ms. Saved state 15.6 to 18.3 KB. The bot's game lasts 21.3 s.

In the final film (two players): the float comes apart from 0 to 8.5 s, the macaw comes down from 8.5 to 9.3 s, the
fight with it runs from 9.3 to 18.9 s, it splits from 18.9 to 19.4 s and the cheer runs to 21.3 s.

## Against BAR.md, honestly

1. Readable: yes. At 0.7 s both fighters kick the wheel under their ring and it flashes white. Which blow goes with
   which height is learnt by trying, but the ring sits at the right height and three tries teach it.
2. Announced: yes. The ring closes on each drum. The wing beat has 44 ticks of raised wings with a red patch whose inner
   ring grows (16.3 to 17.0 s). The macaw hovers and flaps for 24 ticks before it falls (8.7 to 9.3 s).
3. One thing at a time: on the float, yes: one ring per fighter (0 to 8.5 s). In the macaw fight, mostly: the macaw is
   the big red thing and the ring is on it, but the fighters stand in front of its wings and the score numbers pile up
   over its head (around 11 to 14 s).
4. Weight: yes. A blow holds 3 ticks (5 on the drum), the part turns white and leans away, then flies off spinning with
   paper, and the sound plays on the hit tick (closeups at 0.55 s on a wheel and 10.85 s on the macaw). The fighters
   themselves do not recoil.
5. Motion: mostly. Parts fly in arcs and bounce. The deck sinks on springs with overshoot (5.7 to 6.7 s). The tower
   folds with an ease in. The macaw lands with a squash. The empty deck springs up and settles at the end (19.4 s). The
   fighters are the kit's stand-ins.
6. Floor: yes. The float, every loose part and the fighters have shadows. A part that hits the street squashes and
   throws up paper. A plume that drops onto the deck thuds and throws paper. The macaw's landing shakes the screen and
   throws up paper at four places.
7. Loose parts: yes. The hull's fringe swings behind it, the plumes sway, and the macaw's tail and crest trail its
   pushes and the rocking.
8. Silhouettes: yes for the macaw (beak, crest, wings), the sun lamps, the spoked wheels and the plumes, all inked and
   lit from above. The hull is one long pink shape and reads only as "the float".
9. City: the black and white waves of the promenade on the tower; surdo, tamborim, agogo and shaker playing a samba;
   pink, teal and gold taken from the bougainvillea, the tram and the sky behind; and a macaw.
10. No plain shapes: wheels have spokes, a hub and a crack; lamps are suns with faces; plumes have quills and barbs. The
    tower is still a trapezoid with waves on it, and after the fold it leaves plain triangles.
11. The end is bigger than the beginning: yes. Faster drums and a rocking float, then a 215 px macaw, then the split,
    the blast and the confetti (18.9 to 21.3 s).
12. The moment to show a friend: 18.9 to 19.6 s, light bursting out of the cracked red paper of the macaw, then the
    white blast and the sky of confetti.

## Weak points

- The macaw fight is long for the bot (about 9.5 s against 8.5 s for the float) and it repeats. It cannot end before
  18.2 s, so a fast pair spends the last seconds on it.
- In that fight the fighters stand in front of the macaw's wings when they hit it. I moved the bot back to 134 px, but
  the picture is still crowded.
- With two players a part takes four blows off the drum. That rewards the drum, but a pair who ignore the drum may
  find it slow. I have not seen that played.
- When time runs out (the macaw not beaten) there is a whistle, but the macaw just stands there and the fighters still
  cheer.
- After the macaw is gone the deck is bare, with only the stumps of the tower.
- The bot clears the float at 8.5 s, so the second step of the drums (the float rocking) shows only briefly before the
  macaw. A slower player sees more of it.
- My one-player film was of the code before my changes. Nothing has changed for one player on the float since then.
  The bot's spot by the macaw, the paper puffs, the spring of the deck and the fading flash did change. The check plays
  one player (21.3 s) on the final code.
- I looked at six two-player films, one one-player film, the contact sheets and closeups. I did not play it with a
  keyboard.

## Next

Make the macaw react to where it is hit (a hop on the claws, the head thrown back on the crest), let it fall earlier
for a pair, give it a proud flap when time runs out, keep the score numbers clear of its head, and put a little
something on the bare deck at the end (streamers, a broken crown).

## The shared drawings (props_party)

- The hull is `float_deck`, made as wide as the old one (1.19 times); the mirrors that shine and the fringe that moves stay
  by code on top of it. What is left of the wave tower is two boards of `deck_broken`.
- A wheel on the float is `wheel` (62 px wide, as before), with the cracks that count the hits by code on top; a wheel that
  has fallen is `wheel_half_1` and `wheel_half_2` side by side: whole, cracked, halves on the floor.
- The plumes are five feathers of `feather_1`, `feather_2` and `feather_3`, fanned and waving as before; the fourth plume is
  `feather_2` tinted blue. The lamps stay by code, as the card asks.
- The macaw is `macaw`, the whole bird: narrow and low with the wings folded, wide and high as it raises them (the warning,
  with the red floor ring by code), thrown down and wider on the beat. It turns round to look at the nearest fighter. The
  worn paper, the iron brow and the light of the end stay by code.
- Rules untouched: the bot scores 7000, as before the change.
## Repairs (round 2)

- Wings after a freeze (`piece.gd` 264, 270 to 273): the macaw now remembers the last drum it tried (`b.tried`) and lifts its
  wings on the first tick of a fourth drum it has not tried yet, instead of only when `s.beat == 0`. A late start begins at
  `s.beat`, so the flap still falls on the drums. Proof (script outside the repository, no buttons, a 5-tick freeze begun on each
  of the 5 ticks before the drum, drums 28, 32 and 36, one and two players): wings opened 0 of 5 before, 5 of 5 after, at every drum.
  In the two-player film the bot lands drum blows right before drums 16 and 24 (11.3 s and 16.3 s): the wings open both times.

## Repairs (nice to have)

- The macaw holds on (`piece.gd` 293 and 294): before 18 s a blow that would take her last life now shows it: she shakes her head, digs her claws into the deck, a gold ring shines in place of the white flash, a clack is heard, and the blow is worth no points. Proof, 30 seeds with the bots, script outside the repository: she holds on about 7 times a match with one player and 10 with two (225 and 307 in all); before, those blows looked and scored like any other. Film of a fast pair: the score stops while the ring shows.
- The macaw that got away (`piece.gd` 338 to 341): when the samba ends first, both make a small shrug (`_shrug`) for 46 ticks, then cheer; a won ending is as before. Proof: the usual film, and one where for that film only the bot left the macaw alone.
- Joined again with main (#69 and #81): the shared drawing of the macaw, `tried` and `cling` all stay; while it holds on, the gold ring and the splinters are drawn on top of the drawing and the white flash waits. The pale paper patches now sit on the belly and the wings only, so the face of the drawing stays clean (looked at in a two-player film, 12 frames of the fight after many blows).

## Small repair

- The shrug when the macaw gets away: both elbows bent the wrong way, so an arm crossed the face. They now bend as in the kit's own fighter and in `coconuts` (`_shrug`, the last number of the two arm joints, 1 to -1). Only the drawing changed. Proof: the same ticks of the shrug side by side, before and after.
