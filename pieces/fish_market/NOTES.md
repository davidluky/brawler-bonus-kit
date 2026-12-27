# Fish market (bonus, Santos)

Made by Claude (AI).

The fish market by the quay of Santos, just after the boats came in. One stall at each end of the street, each with
its seller in rubber boots and apron, a counter of blue and white tiles and a bed of crushed ice under a striped awning.
The sellers throw the fish over the street to each other, but every throw is too short: a fish flies flat, at one
height, and runs out of strength over the middle of the street. Before each throw the seller steps to a lane and holds
the fish by the tail, high over the shoulder or low by the knee, so the height is known before it leaves the hand; the
seller at the other end waves both arms while a fish is coming. Stand on its path facing the way it goes, let it pass
and hit it on: a punch for a high fish, a kick for a low one. The street stops for 3 ticks, the fish flashes, leans
away, stretches and shoots on, arcs onto the far stall's ice and slaps down with a spray of chips, the scale swings and
the counter jumps. Hit it the wrong way and it flies back to its own seller, who catches it and throws it again later.

A black and white street cat sits exactly where the next fish will tire, looking up at it (her eyes follow the nearest
fish). A fish nobody helped wriggles hard for half a second, drops, and the cat dashes and pounces, often catching it
before it lands, trots off to the side and eats it. She hops away when a fighter walks into her, jumps with her fur up
when a blow lands near her, and jumps onto passing ice boxes and rides them. Nothing in the piece can hurt her.

Steps: 0-8 s one fish at a time in the middle lane. At 8 s a bell and "FASTER!": three lanes, faster fish, and white
ice boxes shoved along the wet street (let them pass: a box knocks a fighter aside, a kick breaks it, -50, the seller
holds their head). At 15 s faster again and more in the air at once. At 20.5 s a ship horn and "TUNA!": the left seller
heaves a huge tuna overhead, legs shaking, and throws it at waist height, slowly. It needs two hits (two fighters, or
one fighter twice; two marks over it fill up). The second hit sends it to the right stall: the counter bounces, a cloud
of ice, 1000 points, the sellers come out into the street and everybody cheers, and the cat sprints over, leaps onto
the tuna on the counter and sits on it as if she had caught it herself. If the tuna is missed it thuds on the street
and she sits on it there.

Points: 100 for each fish that reaches its stall, 300 more when three of the same kind land in a row on one stall (three
little fish above each awning fill up with the kind's colour, then flash gold with "x3!"), 100 for each hit on the
tuna and 1000 shared by whoever hit it when it lands. A missed fish resets that stall's row. Standing still scores 0.

Fish are drawn by code: sardine (blue back, spots), red snapper (deep red body, big eye), croaker (golden, barbel) and
the tuna (navy back, silver belly, yellow finlets, sickle tail). Each body is a chain of segments that bends in a wave
from head to tail, more as it tires, with a wet shine and drips falling behind it. No shared drawings are used: the
harbour set has no market stall, seller, cat or loose fish, so all of those are code too.

`bash kit.sh check fish_market`: GREEN. The bot scores 2200, standing still scores 0. Frame time about 1.8 ms in 95 of
100 frames for one and two players on a busy machine. Lasts 26 to 29.5 s depending on when the tuna lands.

## Against BAR.md, honestly (seconds from the two-player film)

1. Readable: mostly. At 0-2 s the seller winds up with a fish and throws it at a fighter, the other seller waves, the
   cat looks up. What is not obvious without trying is that you must face the way the fish goes; the first wrong hit
   sends it home, which teaches it, but costs a fish's worth of time.
2. Announced: every throw has a visible windup of 26 to 34 ticks with the height shown by the arm; ice boxes sit at the
   seller's feet for the whole windup before the shove; the tire is announced by half a second of hard wriggling; the
   cat sits where it will happen; steps by a bell and a shout; the tuna by a horn, a shout and 1.3 s of heaving.
3. One thing at a time: up to 8 s yes. From 15 s two or three fish and a box can be in the air or on the street at once,
   which is the difficulty, but the eye has to jump.
4. Weight: hits hold 3 ticks (tuna 5, landing of the tuna 6) with a white flash on small fish, a pale flash on the
   tuna (a white tuna hid both fighters), a burst and a wet smack; landings slap with ice chips and a counter hop.
5. Motion: windups ease and pull back before the throw; a hit fish starts at 14 px a tick and settles to 8.5; the cat
   leaps on arcs. The fish themselves fly at constant speed on purpose: that is the rule that makes them fair.
6. Shadows: fighters, sellers, cat, flying fish, boxes and ice cubes; drops and slaps make splash and chips.
7. Late parts: fish tails lag the body in the bend wave; the cat's tail swishes; the right seller's scarf knot swings.
8. Silhouettes: fish read as fish in black (fins, forked tail); the cat by ears and tail; sellers by cap, scarf, boots.
9. City: Santos is the harbour of the background; the fish market by the quay, tiled counters, sardines, snapper and
   croaker of the coast, a tuna from the boats. The tiles are a generic blue and white pattern, not a real place.
10. No plain shapes: the ice box is close to a box with a band and ice on top, which is what it is.
11. The end is bigger than the beginning: the tuna, the horn, the two-hit climax, the cheer with the sellers in the
    street and the cat on the tuna.
12. The moment to show a friend: about 9.4 s, the cat jumps on a passing ice box and rides it, sitting up, past the
    fighters; or the last second, the cat enthroned on the tuna while five people cheer.

## Third round of repairs (cards/repairs_3.md)

- The freeze of a blow could skip the call of the tuna, her throw and the party. They now ask for "that tick or later, once".
  Proof: 20 games with a freeze forced on those very ticks, the tuna and the cheer came in 20.
- A crate broken while the other seller steps or winds up no longer cancels the throw: the fish or the crate goes first, then
  the seller is sad. Proof: 20 of 20 thrown, sad after it, and no crate left "ready" in the street.
- Both hit the same fish (or crate) on the same tick: they take turns, and the first turn is drawn by lot. Proof: 10 such
  ticks, 5 fish each.

## Weak points

- I did not play it with a keyboard. I looked at eight films (one and two players, plus one test film with a bot that
  kicks ice boxes on purpose to see the break), contact sheets and close-ups of a punch, a landing, the box break, the
  ride, the tuna and the ending.
- High fish pass at head height: a fighter standing exactly in the fish's lane has it fly through the head before the
  punch. The bot stands a little to the side of the lane; a person may not.
- The bot misses a few fish when two come at once or when it steps aside for an ice box, so a player can do better.
- When the tuna lands, the cat may be far away and only reaches it in the last half second of the ending.
- The sellers are simple figures of the same build as the fighters' stand-ins; the faces are a dot.
- The stall's counter is drawn flat from the front (the kit's floor has no side faces), so the ice bed looks like a
  tall white panel rather than a slanted display.

## Next

A slanted ice display with a visible side, little price flags stuck in the ice (numbers only), the cat licking her paw
after eating, gulls that dive for missed fish and get chased off by the cat, and a crowd of shoppers behind the stalls
for the final cheer.
