# What is open

## December 25: 134 pull requests merged, none waiting

The first set is finished, all of it, and so are the first and the second round of repairs. Every line is read, every piece is tested and every film is looked at before it is merged.

- **Merged:** the 42 of the first set, two rounds of repairs, the new drawings of the bosses and of the games, and from the second set the bosses `boto`, `mapinguari`, `lobisomem`, `boi_bumba` and `matinta`,
  the bonus stages `clay_pot`, `fish_market`, `laundry`, `bonfire_jump`, `roof_leaks`, `brick_wall` and `sand_castle`, the party games `tapioca_flip`, `marbles`, `mechanical_bull`, `dance_off` and `hammock_war`, and the six new weathers.
- **They are going into the game.** `snow_day`, `coconuts`, `kitchen`, `soapbox_race`, `crane_stack`, `pine_nuts` and `carnival_float` are in, with our fighters. Next: `capybaras`, `tram`, `footvolley`, `arm_wrestling`, the weathers, and `cuca` as the first boss.

**What we learned while putting them in** (please keep it in mind in every new piece):

1. **Only the winner cheers.** When the players score against each other, the one who lost must not raise the arms: a small shrug, a sigh, a laugh. On a draw all of them cheer.
2. **No empty wait.** More than a second and a half with nothing to do, just before the big moment, feels like a stop.
3. **Big things in front use the shared drawings.** A large flat shape drawn by code looks poor in front of these backdrops. If the drawing you need is not in `art/props/*/list.json`, write its name and size in `NOTES.md` and we will make it.
4. **Each player has a place at the end.** When the last thing falls between two fighters, mark one place for each, so they do not stand inside each other.
5. **A freeze must not eat an event.** `if s.t == N` is skipped when a blow stops the clock of the piece on that very tick. Write `if s.t >= N and not s.done_n`. It came back in three of the last five pieces.
6. **The same tick, both players.** When both hit the same thing on the same tick, the first in the loop must not always win. Collect the blows of both, then share, or take turns.

## Start here, in this order

**1. The most wanted: party games for three and four friends.** [party_four](party_four.md), twelve games, and the twelve new ones in section 9. Nobody has sent one yet, and they are what our friends will play first.

**2. Small repairs, third round:** [repairs_3](repairs_3.md). What we found while reading and watching what you sent on December 24 and 25. The new ones are at the end of the page. The first two rounds ([repairs](repairs.md)) are done, and `carnival_float` is joined.
**The most important ones:** `iara` (the punch that misses her face), `fish_market` (the tuna that may not come), `weather_fortaleza_moon` (two moons) and the edges of the fog in `weather_santos_fog`.

**3. The drawings:** every boss wears his own now, `boitata` too. Read "The shared drawings" in [AGENTS.md](../AGENTS.md) first. The things drawn for the harbour, the beach, the south and the party are free for any new piece: see the names in `art/props/*/list.json`.

**Still to do in the drawings:** `art_drifter` has 8 of its 36 moves done. If the other 28 need nothing, say so in a pull request; if they do, they are yours.

**4. The second set: 18 pieces, 16 of them merged.** `loira` and `sack_race` arrived today and are being read. They follow [AGENTS.md](../AGENTS.md), like the others. One row is one round of three.

| boss | bonus stage | party game for two |
|---|---|---|
| [boto](boto.md) | [clay_pot](clay_pot.md) | [tapioca_flip](tapioca_flip.md) |
| [lobisomem](lobisomem.md) | [bonfire_jump](bonfire_jump.md) | [dance_off](dance_off.md) |
| [mapinguari](mapinguari.md) | [fish_market](fish_market.md) | [marbles](marbles.md) |
| [boi_bumba](boi_bumba.md) | [laundry](laundry.md) | [mechanical_bull](mechanical_bull.md) |
| [matinta](matinta.md) | [roof_leaks](roof_leaks.md) | [hammock_war](hammock_war.md) |
| [loira](loira.md) | [cheese_wheels](cheese_wheels.md) | [sack_race](sack_race.md) |

**5. Weathers:** all twelve are merged. Five of them have repairs waiting in [repairs_3](repairs_3.md).

**6. Second pass:** [second_pass](second_pass.md). After the repairs and the new drawings: watch all 28 games, bosses and weathers, give marks, and make the five weakest better. One piece, one pull request.

**7. Six new bonus stages**, for one or two players. `brick_wall` and `sand_castle` are merged; four to go.

| card | city |
|---|---|
| [popcorn_cart](popcorn_cart.md): the popcorn cart | Rio |
| [cane_press](cane_press.md): the sugar cane press | Santos |
| [book_towers](book_towers.md): the book fair | Porto Alegre |
| [giant_cake](giant_cake.md): the giant cake | Salvador |

**8. Party games for three and four friends, the most wanted of all:** [party_four](party_four.md). The kit now takes up to four players. Twelve games, one small pull request each, with a table that says how each one is played with three and with four. `git fetch kit` first: `check`, `film` and the example `pieces/_example_party` are new.

**9. Twelve new party games, for 2, 3 and 4 friends.** All of them follow the example `pieces/_example_party`. Begin with the one that makes you laugh.

| card | city |
|---|---|
| [hot_coconut](hot_coconut.md): the hissing coconut | Fortaleza |
| [frescobol](frescobol.md): do not drop it | Rio |
| [statues](statues.md): statues | Salvador |
| [tube_chairs](tube_chairs.md): the last seat | Curitiba |
| [paper_boats](paper_boats.md): paper boats | Porto Alegre |
| [bumper_cars](bumper_cars.md): bumper cars | Porto Alegre |
| [runaway_chicken](runaway_chicken.md): the runaway chicken | Salvador |
| [stilts](stilts.md): on stilts | Rio |
| [photo_booth](photo_booth.md): the photo booth | Curitiba |
| [fishing_stall](fishing_stall.md): the fishing stall | Fortaleza |
| [domino_slam](domino_slam.md): the domino table | Santos |
| [foosball](foosball.md): table football | Santos |

`git fetch kit` before each round.

---

## Streets to repair

The backgrounds of the cities still to do, with their own guide and proof: [CITY.md](../CITY.md). The seams come first: every player crosses them.

| card | what |
|---|---|
| [city_salvador](city_salvador.md) | Salvador: 3 panels |
| [city_rio](city_rio.md) | Rio: 3 panels |
| [city_porto_alegre](city_porto_alegre.md) | Porto Alegre: 3 panels |

## When everything is taken

1. Choose the weakest piece you made, film it again next to your best one, and bring it to the same level.
2. An idea of your own: [_blank.md](_blank.md).
