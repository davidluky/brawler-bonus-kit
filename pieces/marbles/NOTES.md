# Marbles (party game for two, Curitiba)

Made by Claude (AI).

A ring scratched in the red earth of a park in Curitiba, seen from close, with an araucaria cone, pine nuts and a jay at
the edge. Two kids in wool caps and scarves kneel at the line. Each one has a shooter in their own colour; thirteen
glass marbles stand in an X, with a big milky one in the middle.

**How it plays.** A big 3, 2, 1 counts over the ring. The dotted arrow in front of each shooter swings left and right by
itself. Press PUNCH (or KICK) and the arrow stops and starts to grow; hold to load (the kid pulls the thumb back, sticks the
tongue out and trembles more and more); let go to keep that strength. On the beat both thumbs snap on the same tick, with a
puff of dust at each hand, so the two shots are always in the ring together and can meet. Nobody ever waits for the other.

**What scores.** A marble that crosses the groove hops over it, gives +100 to the kid whose shot set it moving (a marble
takes the name of whatever faster marble hit it), and flies to that kid's heap beside the knee. The big one weighs four and a
half times more and gives +300. A shooter that stops inside the ring is shot from where it lies next round, 20 % stronger
(a gold arrow and a glitter; up to 40 %), and the kid crawls on the knees to it. A shooter that leaves the ring flies back to
the line. The last round has gold numbers, a drum, and every marble counts double.

**Physics.** Every marble is a circle on the ground with a mass; touches are plain elastic impulses along the line between
the centres (restitution 0.97), four steps a tick, and every touch of a step is seen first and only then they all land, so
the order in the list never decides anything. The earth slows everything by the same amount each tick. Pebbles (placed with
`rand_float` in `start`) lift a rolling marble a little; they never change its way. No chance at all during a roll.

**The laugh.** Two full shots at the big one arrive on the same tick from both sides: the big one does not move and both
shooters bounce back out of the ring. Two shooters that hit head on swap their speeds and do the same. Either way: 7 ticks of
stillness, a big flash, the jay flies off, half speed while the shooters roll out, and when both have crossed the groove both
kids scream with the hands up beside the head. After one laugh the kids (bot and rival) go for the big one less often, so it
does not repeat round after round.

**The end.** The kids go back to their heaps. The winner stands and jumps with a bag of marbles over the head; the other sits
in the dirt with the head down, a tear and the pompom hanging. A tie: both jump.

**Alone.** The second kid belongs to the piece. At the start of each round it draws, with `rand_int`/`rand_float`, how wide
it aims, how wrong its strength is, how late it presses and whether it goes for the big one. Its points are in `s.rival`.

**The bot** (`bot(p)`, both sides) picks the marble in reach with the best worth against distance and room to the groove,
presses when the swing passes it (with a small error, sometimes a big one), and holds for the strength it thinks it needs
(with an error too, sometimes late, so some shots fall short). In 30 games of two bots in my own runs: 13 wins each, 5 ties,
about 4 to 5 marbles out per kid, and the laugh with both kids out about once in two games.

`bash kit.sh check marbles`: GREEN. Frame time about 1.1 ms in 95 of 100 frames. A match lasts 27 to 31 s with the ending
(six or seven rounds; a laugh's half speed makes the round longer).

## Against BAR.md, honestly

1. Readable: the ring, the marbles and the swinging arrow are clear from 1 s; that the button stops the arrow and the hold
   makes it longer is learnt on the first try. The 3, 2, 1 says when.
2. Announced: every shot is shown by the locked, growing arrow for up to a second and a half before it goes.
3. One thing at a time: during the count the two arrows, during the roll the marbles. When both shooters stay inside, the two
   kids crawl into the ring and their bodies can hide marbles behind them (see weak points).
4. Weight: glass on glass stops 2 or 3 ticks, both marbles flash white, a burst and a clack; the meet stops 7 ticks with a
   shake. The flick has a pull back and a snap with a puff.
5. Motion: the kids crawl with an ease and a bob, the hand pulls back before the snap and overshoots after it. Marbles slow down
   evenly, which is how marbles on earth move.
6. Shadows: every marble, kid and heap; a marble in the air (pebble, groove, the rain of the start, the flight to the heap) has
   a shadow that shrinks with height, and lands with a small puff.
7. Late parts: the end of the scarf follows the lean of the body; the pompom sways.
8. Silhouettes: marbles are round with an ink line, a darker rim, a swirl and a fixed highlight; kids read as kneeling kids in
   caps. The standing winner is thin and tall next to the round shapes.
9. City: red earth of Paraná, araucaria cone and pine nuts, the blue jay, wool caps and scarves for a cold morning, colours of
   the glass taken from the lake, the ipê and the hydrangeas of the background.
10. No plain shapes: the swirl inside each marble rolls with the distance it travels while the highlight stays still; pebbles
    are lit stones; the ring is a groove with a lit lip. The heaps are simple stacked discs.
11. The end is bigger than the beginning: the last round is gold, drummed and double; then the winner jumps with the bag.
12. The moment to show a friend: two full shots meet in the middle and both shooters roll out while both kids scream. In the
    two-player film of this pull request it happens in the first round, at about 2.5 to 4 s.

## Weak points

- When both shooters stay inside, the kids kneel in the ring; their bodies are big next to the marbles and can hide a
  marble behind them. They are kept apart from each other, but not from the marbles.
- The kids are drawn by code and always in profile; a kid inside the ring that aims up or down the screen still kneels
  sideways.
- The laugh depends on both players pressing early enough to load a full shot at the big one. With the bot it happens in
  about half the games, often already in the first round, when it would be funnier later.
- Scores are low (100 a marble, a match ends around 300 to 900 each), so ties happen (5 of 30 bot games); a tie ends with both
  kids jumping.
- The winner's standing pose is long and thin; the bag of marbles is a simple shape.
- I looked at seven films (five with two players, two alone), their contact sheets and closeups; I did not play it with a
  keyboard and did not listen to the sounds.

## Next

Drawn kids from the artist, one pose kneeling from behind for shots aimed up the ring; the camera pushing in a little at the
meet; a little scratch sound as the shooter rolls; the heaps glittering at the end as the winner's bag fills.

## Third round of repairs (cards/repairs_3.md)

1. A marble that is out and reaches the grass stops there; nothing bounces back into the ring. *Proof:* 40 games, no marble that was out seen inside again.
2. When both shooters push the same marble in the same step they take turns (`s.lead`, drawn by lot at the start). *Proof:* 10 such steps, shared 5 and 5.
3. Falling marbles go on falling while they aim. *Proof:* 40 games, none in the air after 60 ticks of aiming.
4. The double round is decided once: the first round that would end after `PLAY_END` is double, and the game ends after it. *Proof:* 40 games, exactly one each time (before: two in 6 of 40).

The length hardly changed: 25.8 to 30.4 s with the ending, middle 29.0 (before 26.9 to 30.3, middle 29.1).
`check` GREEN, film looked at (one picture per second). Not played by hand, sounds not listened to.
