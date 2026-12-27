# Break the pot

Bonus stage for the street market of Salvador, one or two players, 27 seconds and a cheer of almost 3. Seconds below are from
`bash kit.sh film clay_pot` (two players, seed 7).

- A wire runs over the street from the lamp post, with the party lights of the kit hanging from it. Each clay pot comes down on
  a rope from a pulley on that wire, pulled aside as it comes, bounces once on the rope, waits at the top of its arc and is let go.
- It swings like a real pendulum and nothing else: the swing only changes when a fist, a foot or a head touches it. A longer rope
  swings slower and wider.
- After about two seconds of swing the blindfold comes down: a red band slides over the eyes and the night closes in a circle
  around each fighter. The pot keeps swinging in the dark; the player has to remember the rope and the rhythm. The drums stop
  and a heart beats. Breaking the pot pulls the blindfold off.
- A hit: 4 ticks still, white flash, the pot leans away on its knot and bounces off the fist. First hit: the cracked drawing.
  The last hit: 7 ticks still on the flashing cracked pot, then the breaking drawing, a little larger, for 12 ticks, then nothing.
  Shards and sweets burst out with the swing. The rope, suddenly light, whips on, keeps swinging, and is reeled up.
- Sweets have three weights: light ones fly higher, flutter, fall slowly and bounce high; heavy ones are a little bigger, drop
  fast, hardly bounce and puff dust. A sweet caught before it lands pays. Shards bounce once and lie on the cobbles.
- Harder in three steps, one per pot: rope 140, 162, 184 px and longer, swing 0.42, 0.58, 0.72 rad, darkness 70, 100, 130 ticks.
- At 20.3 s the lights blink and a drum roll comes: the golden pot comes down on two ropes and swings like a swing seat, without
  turning. No blindfold for it: it is the feast. Three hits, its own cracks by code, the breaking drawing tinted gold,
  confetti bursts, 24 sweets worth double.
- Walking into the path of a swinging pot knocks the fighter back (no damage, it costs time), with stars round the head.
- Points: 50 a hit, 300 a pot, double at the top of its swing (shout TOP!), 50 a sweet, 1500 the golden pot, 100 its sweets.
  Standing still scores nothing.

## The bar

1. Readable: yes. At 0 s the pot is already swinging on its rope and the fighters walk to it; the first pot breaks at 1.9 s.
2. Announced: the blindfold slides down and the night closes over 16 ticks before it is dark (5.5 s, 9.2 s, 13.8 s, 18.3 s);
   the golden pot by blinking lights and a drum roll (20.3 s). The bump on the head (5.0 s) has only the visible swing as warning.
3. One thing at a time: one pot, one rope. In the dark only the circles around the fighters and the faint bulbs remain.
4. Weight: yes, 4 ticks of stillness on a hit and 7 on a break, flash, lean, cracks, the sound on the same tick (1.6 s, 1.9 s).
5. No sliding: the pendulum speeds up and slows down by itself; the pot comes down with an overshoot on the rope and settles;
   shards and sweets spin and slow down. The pot pulled away when the golden one comes (20.3 s) only eases out.
6. Floor: shadows under the pot, every sweet and every shard; heavy sweets and shards raise dust; sweets lie flatter once still.
   Sweets do not squash when they land.
7. Loose parts: the rope is a chain of twelve points and arrives after the pot; after the break it whips on alone (2.0 to 3.5 s).
   The tails of the blindfold wave.
8. Silhouettes: the pots, sweets, lights and confetti are the shared drawings; the rope, the wire and the shards are code with
   an ink outline and a light edge.
9. Salvador: the market of the background already has the June flags; the pot of sweets broken blindfolded is a June party
   game of the Northeast; the drum pattern is a slow surdo with a high answer. The shards carry the white zigzag of the pot.
10. No plain shapes for real things: shards are irregular five-sided pieces with a lit edge and a bit of the zigzag. The bulb
    glows in the dark are circles, as glows are.
11. The end is bigger: two ropes, gold, three hits, confetti bursts and a double rain (22.7 s), then the cheer with confetti
    falling and the lights blinking (27 s).
12. The moment to show a friend: 22.4 to 23.3 s, the golden pot cracking, flashing white, bursting in gold, confetti and sweets.

## Weak points

- Sweets (22 px drawings, shown 29 to 40 px) and shards are small against the busy stalls; a light streak and a soft glow behind
  each sweet in the air help, but on a contact sheet a rain is still a sprinkle of colour.
- The edge of the night is drawn in columns of 4 px, so it is stepped, not round.
- The bot knows where the pot is in the dark; it plays like someone who remembers perfectly. It stands at the end of the swing
  to hit at the top, so the film shows TOP! often and the bump on the head rarely.
- With two players the bots break pots quickly, so some pots are broken before their darkness comes.
- Two fighters who meet shoulder each other aside a little each tick, so they never stand on the same point.
- The sounds were made by numbers and not judged by ear. Nobody has played it with a keyboard yet.

## Drawings

- `clay_pot_gold` has no cracked or breaking drawing: the golden pot counts its hits with cracks by code, and breaks with
  `clay_pot_breaking` tinted gold, which reads more orange than gold.
- The two ropes of `clay_pot_gold` meet towards the top of the drawing, while two ropes from two pulleys would part; the ropes by
  code start at the ends of the drawn ones and go straight up, so there is a small bend at the joint.
- `rope` and `rope_bow` are not used: the rope has to bend, whip and be reeled up, so it stays code.

## Next

A swing that people on the balconies pull up and down, a blindfolded fighter who turns round on the spot before the pot,
and a squash for the sweets when they land.

## Third round of repairs (cards/repairs_3.md)

1. The bell, the cheer and the confetti ask for `s.t >= PLAY` once (`s.party`), so a freeze cannot skip them. *Proof:* 12 of 12 games with a freeze forced on the last two ticks had their party.
2. The pot knocks a head only when it moves towards it, and not for 30 ticks after his own blow. *Proof:* 40 bot games, 38 knocks, none within 30 ticks of the fighter's own blow.
3. Both blows are seen first, then they land; whose comes first is drawn by lot and changes after every tie (`s.lead`). The sweets use the same turn. *Proof:* 10 last blows on the same tick, shared 5 and 5. The turn of the sweets was read, not measured.

`check` GREEN, film looked at (one picture per second). Not played by hand, sounds not listened to.
