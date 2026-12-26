# Drum circle (party game for two, Salvador)

Made by Claude (AI).

Two drummers face each other on the cobbles of a market street in Salvador, each with a tall drum and a fat drum. A
pandeiro bounces over whoever must play: each time it touches down, a beat is due. It says when, never what. The first
drummer invents two beats, the other answers them and adds one of his own, and the phrase grows by one beat at every
answer, up to seven. At about 17 s two pandeiros fly and both play the whole phrase together.

Punch is the hand on the tall drum, kick the foot on the fat drum, jump both hands and a leap off the skins. The drum
sounds on the tick of the button. The window is the card's kind one: 5 ticks to each side, more points when exact.
A right beat sinks the skin and springs it back, with sparks in the drum's colour and a clap from the crowd. A whole
phrase right makes the crowd leap and new people walk in from the sides. A wrong beat makes the drum break wind with a
green puff; the drummer looks at the sky and whistles, the other bends over laughing and points.

At the end the winner climbs on his fat drum and dances under streamers; the loser has a foot through his and hops
about with it. Alone, the other side is a rival of the piece (the same bot, a little looser), with his points in
`s.rival`.

`bash kit.sh check drum_circle`: GREEN. Frame time about 0.9 ms here. The bot scores about 790, standing still scores 0.
In the film with two bots it ends 856 to 890.

## Against BAR.md, honestly

1. Readable: the pandeiro over one drummer and the flare on the drum he hits say whose turn it is from 0.5 s. That the
   phrase must be copied is learnt from the first answer (2 to 4 s), not seen at once.
2. Announced: each beat is announced by the pandeiro coming down, and the drummer's arm rises with it before the beat.
3. One thing at a time: yes, only one drummer plays until the last turn; a warm light on the stones is under him.
4. Weight: a hit sinks the skin and springs it over the rim, flashes and sparks on the tick of the button. There is no
   hit stop: a stop would push the next beats late, and here the rhythm matters more.
5. Motion: the hand and foot strike at once and come back slowly. The wind-up is the arm rising with the pandeiro before
   the beat, not a pull back after the press, because the drum must sound on the press.
6. Shadows: drummers, drums, crowd and the pandeiro have them.
7. Late parts: little. Streamers at the end trail; clothes do not.
8. Silhouettes: drums and drummers are clear; the crowd is small and their faces are simple.
9. City: a market street of Salvador behind, white skirts and head wraps, straw hats, the pandeiro, wooden drums with
   painted zigzags.
10. No plain shapes: the drums have staves, hoops and zigzags; the crowd's bodies are simple capsules.
11. The end is bigger: the last turn has both drummers and two pandeiros, the crowd is at its largest and jumps in the
    beat, then the winner dances on his drum among streamers.
12. The moment to show a friend: a wrong beat, the rude sound and the green puff, and the drummer whistling at the sky.

## Passes

1. First film (two players): readable and in time; the crowd's hands sat folded in front of the chest and looked like blocks.
2. Hands now rest at the hips and come up to clap on each right beat, so the crowd moves with the rhythm. Filmed again;
   the elbows folded inward at the clap.
3. Elbows bend outward and the clap sits below the chin. Filmed with two players and with one.

## Weak points

- Seven beats in the last solo turns may be too many for a child; nobody has tried it with real people.
- A tie is decided by the piece's own random number, not by who played better.
- The crowd stands in one row along the back; with 14 people it becomes a wall in front of the market.
- The sounds were made by code and checked by the kit, not judged by ear. Nobody played it with a keyboard: I looked at
  films with two players and with one, the contact sheets and close crops of the hits.

## Next

A short flash on the drummer's own hand at each hit, a second row of the crowd further back, and trying the length of
the phrase with two real players.

## The shared drawings (props_party)

- The tall drum is `hand_drum`, the fat one is `drum`, and `drum_struck` while its skin is pressed. Each is fitted to the
  old width and height, with its skin where the old mouth was, and it still squashes a little on a hit.
- The light on the skin and the rings that run over it, which tell the player when to hit, stay by code on the skin of the
  drawing; the whole drum also warms a little when it is lit. The hole of the drum held upside down stays by code.
- Rules untouched: the bot scores 787, as before the change.
## Repairs (round 2)

- A draw looks like a draw (`piece.gd` 201 to 208, 222 to 224, 227 and 228, 421, 448, 521): equal points no longer go to chance;
  `s.winner` is -1 and both drummers climb on their fat drums and dance, nobody gets a foot through the skin. Proof (script
  outside the repository, scores made equal on the tick before the end, one and two players): before, winner 0 and only one on
  his drum; after, winner -1 and both on their drums. Filmed through the kit's own stage with two bots and that draw forced
  (856 to 856 at 21.5 s): both dance under the streamers. Two bots draw by themselves in 1 of 300 matches.

## Repairs (nice to have)

- Player 1 always played 2, 4, 6 beats and player 2 always 3, 5, 7 (`piece.gd` 65, 66): the phrase lengths stay, but who opens is now drawn by lot in `start()` (`s.first`, read in `_plays`), as AGENTS.md asks for an unfair starting place. In one match the work cannot be the same with turns that alternate and a phrase that grows: whoever answers always copies the longer phrase. Proof, 30 matches of two bots: beats copied by each, 450 and 570 before (15 and 19 in every match), 506 and 514 now (15/19 in 16 matches, 19/15 in 14); wins 19 and 11 before, 14 and 16 now.

## Second pass

A player would say: **"I do not know when to hit, nor what."**

| line | before | after |
|---|---|---|
| 1 clear | 0 (0-2 s) | 1 (0.3-1.5 s) |
| 2 announced | 1 (1.2 s, lost against faces and awnings) | 2 (0.5 s, 10 s) |
| 4 weight | 1 (0.9 s, 21.0 s) | 2 (0.9 s, 21.0 s) |
| 10 real things | 1 (12 s) | 1 (1 s) |
| 11 the end | 2 (22-24 s) | 2 (22-24 s) |
| **total** | **5** | **8** |

Three changes:

1. **A board over whoever plays**, one peg for each beat: a hand, a foot, or an arrow up for the jump. The tambourine hops from peg to peg and a ring closes on the one that is due. In the first three turns the pegs show what to play; from the fourth on they hang face down and turn round when struck, so it is still a game of memory. A star means: anything goes.
2. **The drums move.** They are pressed down, tip away, spring up off the ground, and dust jumps.
3. **People instead of a wall.** At most nine in small groups (it was fourteen in one row), children too. They wave, dance or stand, and the market can be seen between them.

**Note:** the first change bends a sentence of the old storyboard, "it says when, never what". The first three turns now do say what. If you want pure memory from the start, change `s.turn < 3` in `_board` to `false`.

The marks were given by a fresh agent (Claude) that had not worked on the piece. It got the old and the new film under neutral letters, without being told which was which. It saw pictures only: nobody has listened to the sound or played with a keyboard. After these marks the children were made a little taller.

Still weak: the public are still simple tube figures. In the last turn two long boards fill the upper part of the picture and cover the hands of a jumping drummer (21 s).
