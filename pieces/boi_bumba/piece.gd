extends "res://kit/boss.gd"
## THE DANCING OX (boi-bumba), on the beach avenue of Fortaleza at sunset. STORYBOARD
## A wooden frame dressed in blue velvet, gold braid, round mirrors and a skirt of ribbons. Two dancers carry it, and
## you see their four legs in white trousers: the back pair is always half a step late. The ox dies and comes back to
## life in every show, and it takes this very seriously.
## 0.0-2.2 s  Drums. The ox dances in from the right, stops, and the back half bumps into the front. The head turns,
##            glares at its own rump, shakes, turns to you, lifts its chin so that every mirror flashes, and scrapes.
## Fight      It never stands still: it dances to your lane, stepping to the beat, the ribbons swinging after the body.
##   charge   head down, horns forward, the front foot scrapes the stones three times and the rump rises; then it runs
##            the whole lane (leave the lane). At the end of the street it skids and the back half keeps going.
##   spin     it rises on its toes and the skirt starts to open; then it whirls and the ribbons open in a wide circle
##            (jump, or step away)
##   mirror   it lifts its chin high and the mirror on its crown gathers the sunset; then a sheet of light runs along
##            the street (guard)
##   kick     someone stands behind it: the head glances back, the rump sinks, the back dancer folds; then kicks
##            straight back (guard, or step away)
##   drums    phase 2: it stamps and tosses its head to one side; three small drummers march in at that edge and cross
##            your lane (step out of the lane, or jump them). In phase 3 a second row comes the other way.
##   rise     phase 3, the false death. It staggers, the front collapses, the back collapses after it, it lies still
##            while the drum roll speeds up; then the front springs up, and the back springs up a beat later: two
##            landings, two rings of dust (jump each one, or step away)
## Weakness   After a charge it stands at the end of the street with its back to you, trying to turn round: the front
##            wants to, the back does not, and the big mirror on the rump flashes. Hit the back half then: the two
##            dancers pull different ways, the cloth stretches, the legs run in opposite directions, and for almost
##            three seconds every hit counts double ("x2").
## Phases     1: one dance figure at a time, calm. 2 (two thirds): it rears and whirls, the drummers join, and the
##            attacks come in pairs with a long breath after. 3 (one third): it dies for the first time and rises out of
##            step; from then on the back half lags further, the rests are short and the false death comes back.
## Defeat     The dancers pull apart, the cloth slides off and falls in a heap, the head drops on the stones. Two
##            exhausted dancers pant with their hands on their knees, bow to the audience (the back one late, of course),
##            then turn to each other and argue about whose fault it was, until they turn their backs on each other.
## Hits       3 ticks of stop and a white flash, the body leans away, the ribbons and the fringe swing after it.
const VELVET := Color("33247a")
const VELVET_LIT := Color("5a49b8")
const VELVET_DEEP := Color("1d1450")
const GOLD := Color("ffc94a")
const GOLD_DARK := Color("b8741c")
const MOSAIC := Color("9a2540")
const MIRROR := Color("e6eef7")
const SKY := Color("ff8fc0")
const GLINT := Color("fffbe2")
const HEAD := Color("2a1d2e")
const HEAD_LIT := Color("4a3546")
const HORN := Color("f2e4c2")
const MUZZLE := Color("d6aaa0")
const TROUSER := Color("f2ede2")
const TROUSER_FAR := Color("c4bbb0")
const SKIN := Color("b97a50")
const SKIN_B := Color("8a5536")
const STRAW := Color("e9c46a")
const DUST := Color("e9b9b0")
const RIBBONS := [Color("e8344e"), Color("ffd23f"), Color("2fbf71"), Color("3aa0e8"), Color("ff6fb0"), Color("ffffff")]
const SPEED := 10.0
const ROLL := [0, 12, 22, 30, 37, 43, 48, 52, 56, 59, 62, 64, 66, 68, 70, 72, 74, 76, 78, 80, 82, 84, 86, 88]

func info() -> Dictionary:
	return {"kind": "boss", "title": "The Dancing Ox", "city": "fortaleza", "seconds": 99, "intro": 132, "outro": 370}

func start() -> void:
	s.boss = {"x": 1080.0, "y": 420.0, "half": 92.0, "tall": 168.0, "hp": 620 if s.players == 1 else 1220, "z": 0.0}
	s.rest = 50
	s.turn = 0
	s.gait = 0.0
	s.pace = 0.0
	s.face = -1.0
	s.head_w = -1.0
	s.lag = 0.0
	s.lag_v = 0.0
	s.sway = 0.0
	s.pair = 0
	s.hit_at = -100
	s.hit_x = 0.0
	s.hit_z = 100.0
	s.hit_double = false
	s.jolt = -100
	s.drum_from = 0.0
	s.last_fall = 0

func moves() -> Dictionary:
	var k := 1.0 if s.get("players", 1) == 1 else 1.3      # two heroes share its attention: each blow costs more
	return {
		"charge": {"warn": 44, "live": 90, "wide": 150, "deep": 50, "damage": roundi(18 * k), "guard": false, "jump": false},
		"spin": {"warn": 36, "live": 24, "wide": 300, "deep": 110, "damage": roundi(14 * k), "guard": false, "jump": true},
		"mirror": {"warn": 40, "live": 70, "wide": 46, "deep": 140, "damage": roundi(12 * k), "guard": true, "jump": false},
		"kick": {"warn": 30, "live": 8, "wide": 150, "deep": 60, "damage": roundi(14 * k), "guard": true, "jump": false},
		"drums": {"warn": 40, "live": 200, "wide": 80, "deep": 44, "damage": roundi(11 * k), "guard": false, "jump": true},
		"rise": {"warn": 50, "live": 8, "wide": 180, "deep": 100, "damage": roundi(15 * k), "guard": false, "jump": true},
	}

func poses() -> Array:
	return [["intro", "dances in from the side, stops, the back bumps the front, the head glares back at the rump, shakes, lifts the chin, scrapes, 132 ticks"],
		["dance", "steps in place to the beat, front legs then back legs half a step late, head nodding, fringe swinging, loop of 40 ticks (32 and 26 in later phases)"],
		["walk", "the same step travelling, the back half stretches behind and bumps in when it stops"],
		["scrape", "head down, horns forward, rump high, the front foot drags back three times, 44 ticks"],
		["run", "long strides, head low, the back half trailing, fringe flying back, loop of 14 ticks"],
		["skid", "front feet planted, the back half slides into the front, the head comes up, 24 ticks"],
		["turn", "back to the street: the head looks back over the shoulder, the back legs stamp the other way, the rump mirror flashes, 110 ticks (92, 76)"],
		["tangle", "front runs forward, back runs backward, the cloth stretches thin, the head glares back, then it snaps together, 172 ticks"],
		["spin", "rises on the toes, the skirt opens, two whole turns with the ribbons in a wide circle, wobbles, 92 ticks"],
		["mirror", "chin up for 40 ticks while the crown mirror gathers light, then snaps forward and flashes, 84 ticks"],
		["kick", "glances back, rump sinks 30 ticks, a back leg shoots straight back, settles, 60 ticks"],
		["call", "stamps high, tosses the head to one side to call the drummers, 64 ticks"],
		["fall", "staggers, front collapses, back collapses after, lies still, twitches, front springs up, back springs up a beat later, proud, 136 ticks"],
		["phase", "the front rears with the head high, all mirrors flash, one whirl, the back follows late, 72 ticks"],
		["hurt", "white, leans away, fringe and ribbons swing after, 7 ticks"],
		["proud", "the heroes lost: prances in place, chin high, mirrors flashing"],
		["defeat", "pulls apart, the cloth slides off into a heap, the head drops; two dancers pant, bow (the back one late), argue and turn their backs, 370 ticks"],
		["drummer", "small drummer in a straw hat marching with a drum at the hip, sticks up and down, loop of 25 ticks"]]

# ---------------------------------------------------------------- behaviour

## The kit does not call boss_tick in the entrance and after the end: the body keeps moving here.
func step(inputs: Array) -> void:
	super(inputs)
	var b: Dictionary = s.boss
	if s.t < intro_ticks():
		_intro_tick()
	elif s.over == "win":
		var ot: int = s.over_t
		_body(0.0, 1.0 / 14.0 if ot < 30 else 0.0, -42.0 if ot < 30 else 0.0)
		_outro_sounds(ot)
	elif s.over != "":
		if b.st != "cheer":
			go("cheer")
			play("moo")
		_body(0.0, 1.0 / 22.0)

func _intro_tick() -> void:
	var b: Dictionary = s.boss
	var t: int = s.t
	var x := 720.0 + 360.0 * (1.0 - Kit.ease_out(Kit.span(t, 0, 70)))
	var v: float = x - b.x
	b.x = x
	_body(v, 1.0 / 24.0 if t < 70 else 1.0 / 44.0, 0.0, t >= 76 and t < 96)
	if t < 72 and t % 15 == 1:
		play("drum")
	if t == 74:
		play("bump")
	if t == 84:
		play("huff")
	if t == 100:
		play("moo")
	if t == 104:
		play("ting")
	if t == 118:
		play("scrape")

func _outro_sounds(ot: int) -> void:
	match ot:
		6: play("strain")
		30: play("rip")
		44: play("flop")
		50: play("clang")
		64: play("sigh")
		126: play("clap")
		140: play("clap")
		336: play("huff")
	if ot >= 176 and ot < 330 and ot % 16 == 0:
		play("yap_a" if int((ot - 176) / 32) % 2 == 0 else "yap_b")

## One tick of the body: velocity in px, steps per tick, how hard the back is pulled, whether the head looks back.
func _body(vel: float, beat: float, pull := 0.0, back := false) -> void:
	var b: Dictionary = s.boss
	var fwd: float = vel * b.dir
	s.sway = lerpf(s.sway, fwd, 0.12)
	s.pace = lerpf(s.pace, absf(vel), 0.2)
	var target: float = clampf(-fwd * 3.6, -46.0, 34.0) + pull
	var k := 0.07 if s.phase < 3 else 0.04
	s.lag_v = (s.lag_v + (target - s.lag) * k) * 0.84
	s.lag = clampf(s.lag + s.lag_v, -82.0, 40.0)
	s.face = move_toward(s.face, float(b.dir), 0.13)
	s.head_w = move_toward(s.head_w, float(-b.dir if back else b.dir), 0.2)
	s.gait = fposmod(s.gait + beat + absf(vel) * 0.006, 1.0)

func _face_to(d: int) -> void:
	var b: Dictionary = s.boss
	if d != b.dir:
		b.dir = d
		s.lag_v += 4.0

func _beat() -> float:
	return [1.0 / 40.0, 1.0 / 32.0, 1.0 / 26.0][s.phase - 1]

func boss_tick() -> void:
	var b: Dictionary = s.boss
	if b.flash > 3 and b.st in ["idle", "turn", "tangle", "skid"]:   # hit stop
		b.t -= 1
		return
	var h := nearest_hero()
	var t: int = b.t
	match b.st:
		"idle":
			_prowl(b, h)
		"charge":
			_charge(b)
		"skid":
			var v: float = b.dir * SPEED * 0.5 * (1.0 - t / 24.0)
			b.x += v
			_body(v, 0.02)
			if t % 4 == 0:
				play("scrape")
			if t >= 24:
				go("turn")
				play("huff")
		"turn":
			var flip := _flip()
			var long := flip + 26
			_body(0.0, 1.0 / 26.0, 12.0 * sin(t * 0.32), t < flip)
			if t == flip:
				if not _behind().is_empty():      # someone waited behind without hitting: the back dancer kicks
					go("kick")
					strike("kick", b.x - b.dir * 150.0, b.y)
					return
				_face_to(-b.dir)
			if t % 26 == 6 and t < flip:
				play("ting")
			if t >= long:
				_rest()
		"tangle":
			var pull := -62.0 + 9.0 * sin(t * 0.55) if t < 150 else 0.0
			_body(0.0, 1.0 / 10.0, pull, t < 150)
			if t < 150 and t % 16 == 0:
				play("strain")
			if t == 150:
				play("snap")
			if t >= 172:
				_rest()
		"spin":
			_body(0.0, 1.0 / 30.0)
			if t == 8 or t == 36:
				play("whoosh")
			if t >= 92:
				_rest()
		"mirror":
			_body(0.0, 1.0 / 44.0)
			if t == 12 or t == 28:
				play("ting")
			if t == 40:
				play("flash")
			if t >= 84:
				_rest()
		"kick":
			_body(0.0, 1.0 / 40.0, 0.0, t < 40)
			if t == 30:
				play("kick")
			if t >= 60:
				_rest()
		"drums":
			_body(0.0, 1.0 / 20.0, 0.0, (s.drum_from - b.x) * b.dir < 0.0 and t < 50)
			if t % 10 == 0 and t <= 40:
				play("drum")
			if t == 4:
				play("whistle")
			if t == 30 and s.phase == 3:
				var x0 := 926.0 if s.drum_from < 480.0 else 34.0
				var y0: float = clampf(h.y + (64.0 if h.y < 420.0 else -64.0), 372.0, 470.0)
				strike("drums", x0, y0, 5.0 if x0 < 480.0 else -5.0)
			if t >= 64:
				_rest()
		"fall":
			_fall(b, t)
		"phase":
			_body(0.0, 1.0 / 24.0)
			if t == 30:
				play("whoosh")
			if t >= 72:
				_rest()

## Dances into the lane of the hero, at a distance it likes, always stepping to the beat.
func _prowl(b: Dictionary, h: Dictionary) -> void:
	if (h.x - b.x) * b.dir < -40.0:
		_face_to(-b.dir)
	var want: float = clampf(h.x - b.dir * 240.0, 130.0, 830.0)
	var old: float = b.x
	b.x = move_toward(b.x, want, 1.3 + 0.3 * s.phase)
	b.y = move_toward(b.y, h.y, 1.2)
	_body(b.x - old, _beat())
	if int(b.t) % int(round(0.5 / _beat())) == 0:
		play("tap")
	if b.t >= s.rest and (absf(h.y - b.y) < 22.0 or b.t >= s.rest + 40):
		_choose(h)

func _charge(b: Dictionary) -> void:
	var m: Dictionary = table().charge
	var t: int = b.t
	if t <= m.warn:
		_body(0.0, 1.0 / 44.0)
		if t in [10, 22, 34]:
			play("scrape")
		if t == m.warn:
			play("moo")
		return
	b.x += b.dir * SPEED
	_body(b.dir * SPEED, 1.0 / 14.0)
	if (t - m.warn) % 7 == 0:
		play("step")
	if (b.dir > 0 and b.x >= 730.0) or (b.dir < 0 and b.x <= 230.0):
		s.strikes = s.strikes.filter(func(k): return k.name != "charge")
		go("skid")
		play("skid")

func _fall(b: Dictionary, t: int) -> void:
	_body(0.0, 1.0 / 30.0 if t < 24 else 0.0)
	if t == 2:
		play("moo_sad")
	if t == 30 or t == 40:
		play("thud")
	if t == 40:
		strike("rise", b.x + b.dir * 55.0, b.y)
	if t == 56:
		strike("rise", b.x - b.dir * 55.0, b.y)
	if t >= 40 and (t - 40) in ROLL:
		play("drum")
	if t == 91 or t == 107:
		play("boom")
	if t == 112:
		play("whistle")
	if t >= 136:
		_rest()

## The tick of the turn where the front comes round to the other side.
func _flip() -> int:
	return [84, 66, 58][s.phase - 1]

func _behind() -> Dictionary:
	var b: Dictionary = s.boss
	for h in s.heroes:
		if h.st != "down" and (h.x - b.x) * b.dir < -60.0 and absf(h.x - b.x) < 260.0 and absf(h.y - b.y) < 46.0:
			return h
	return {}

func _rest() -> void:
	go("idle")
	s.pace = 0.0
	if s.phase == 1:
		s.rest = 46
	elif s.phase == 2:
		s.pair = 1 - s.pair
		s.rest = 10 if s.pair == 1 else 64
	else:
		s.rest = 22
	if s.players > 1:          # two heroes: it has less time to breathe
		s.rest = int(s.rest * 0.7)

func _choose(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	s.turn += 1
	var lists := [["charge", "mirror", "spin", "charge", "spin", "mirror"],
		["drums", "charge", "mirror", "spin", "charge", "drums", "spin"],
		["charge", "spin", "drums", "mirror", "fall", "charge", "spin", "drums"]]
	var list: Array = lists[s.phase - 1]
	var pick: String = list[(s.turn + rand_int(0, 1)) % list.size()]
	var gap: float = absf(h.x - b.x)
	if pick == "spin" and gap > 215.0:
		pick = "mirror" if rand_int(0, 1) == 0 else "charge"
	if pick == "drums" and striking("drums"):
		pick = "mirror"
	if pick == "fall" and s.t - s.last_fall < 720:
		pick = "charge" if gap >= 140.0 else "spin"
	if not _behind().is_empty() and pick != "fall" and rand_int(0, 2) > 0:
		pick = "kick"
	if pick != "kick":
		_face_to(1 if h.x > b.x else -1)
	if pick == "charge" and ((730.0 - b.x) if b.dir > 0 else (b.x - 230.0)) < 150.0:   # no room to run
		pick = "spin" if gap <= 215.0 else "mirror"
	go(pick)
	match pick:
		"charge":
			strike("charge", b.x + b.dir * 70.0, b.y, b.dir * SPEED)
		"spin":
			strike("spin", b.x, b.y)
		"mirror":
			strike("mirror", b.x + b.dir * 100.0, 420.0, b.dir * 9.0)
		"kick":
			strike("kick", b.x - b.dir * 150.0, b.y)
		"drums":
			s.drum_from = 34.0 if h.x < b.x else 926.0
			strike("drums", s.drum_from, clampf(h.y, 372.0, 470.0), 5.0 if s.drum_from < 480.0 else -5.0)
		"fall":
			s.last_fall = s.t

## While it makes its entrance the simple bot waits where it is, so the entrance can be seen.
func bot_goal(p: int) -> Dictionary:
	if s.t < intro_ticks():
		return {"x": s.heroes[p].x, "y": s.heroes[p].y, "attack": false}
	return {"x": s.boss.x, "y": s.boss.y, "attack": true}

func boss_hurt(kind: String, damage: int, hero: Dictionary) -> int:
	var b: Dictionary = s.boss
	if b.st == "phase":
		return 0
	var behind: bool = (hero.x - b.x) * b.dir < 0.0
	s.hit_at = s.t
	s.hit_x = b.x + (70.0 if hero.x > b.x else -70.0)
	s.hit_z = {"punch": 122.0, "kick": 96.0, "air": 112.0}[kind]
	s.hit_double = false
	if b.st == "turn" and behind and b.t < _flip():
		go("tangle")
		play("rip")
		play("boing")
		s.hit_double = true
		return damage * 2
	if b.st == "tangle":
		s.hit_double = true
		play("clang")
		return damage * 2
	if behind:
		s.jolt = s.t
	return damage

func phase_changed(phase: int) -> void:
	s.strikes.clear()
	s.boss.z = 0.0
	play("whistle")
	if phase == 2:
		go("phase")
		play("moo")
	else:
		go("fall")
		s.last_fall = s.t

func make_sounds() -> Dictionary:
	return {
		"drum": Synth.mix([Synth.tone(120, 55, 0.25, 0.7), Synth.hiss(0.06, 0.35, 0.4)]),
		"tap": Synth.mix([Synth.tone(330, 200, 0.07, 0.3, "triangle"), Synth.hiss(0.04, 0.2, 0.3)]),
		"whistle": Synth.after(Synth.tone(2400, 2400, 0.1, 0.22, "square"), Synth.tone(2700, 2650, 0.22, 0.22, "square"), 0.13),
		"moo": Synth.mix([Synth.tone(190, 120, 1.0, 0.35, "saw", 0.12), Synth.tone(95, 62, 1.0, 0.3, "triangle", 0.12)]),
		"moo_sad": Synth.mix([Synth.tone(170, 70, 1.3, 0.35, "saw", 0.1), Synth.tone(85, 40, 1.3, 0.25, "triangle", 0.1)]),
		"scrape": Synth.mix([Synth.hiss(0.18, 0.35, 0.3), Synth.tone(1700, 1100, 0.14, 0.07, "saw")]),
		"step": Synth.mix([Synth.tone(160, 70, 0.08, 0.45), Synth.hiss(0.04, 0.3, 0.3)]),
		"skid": Synth.mix([Synth.hiss(0.45, 0.4, 0.25), Synth.tone(2100, 800, 0.4, 0.08, "saw")]),
		"bump": Synth.after(Synth.tone(240, 90, 0.1, 0.5), Synth.tone(500, 900, 0.15, 0.2, "triangle"), 0.1),
		"huff": Synth.hiss(0.35, 0.3, 0.75),
		"whoosh": Synth.hiss(0.5, 0.35, 0.8),
		"ting": Synth.mix([Synth.tone(2637, 2637, 0.35, 0.16), Synth.tone(3951, 3951, 0.25, 0.1)]),
		"flash": Synth.mix([Synth.tone(1568, 2093, 0.5, 0.2), Synth.tone(2637, 3136, 0.5, 0.14), Synth.hiss(0.4, 0.25, 0.1)]),
		"kick": Synth.mix([Synth.tone(260, 60, 0.18, 0.6), Synth.hiss(0.2, 0.45, 0.45)]),
		"thud": Synth.mix([Synth.tone(90, 35, 0.5, 0.8), Synth.hiss(0.4, 0.4, 0.7)]),
		"boom": Synth.mix([Synth.tone(110, 34, 0.5, 0.8), Synth.hiss(0.35, 0.5, 0.5)]),
		"rip": Synth.mix([Synth.tone(300, 900, 0.3, 0.2, "saw"), Synth.hiss(0.3, 0.35, 0.15)]),
		"boing": Synth.after(Synth.tone(220, 660, 0.18, 0.4, "triangle"), Synth.tone(660, 330, 0.25, 0.3, "triangle"), 0.17),
		"clang": Synth.mix([Synth.tone(1240, 1230, 0.35, 0.22), Synth.tone(1860, 1850, 0.3, 0.15)]),
		"strain": Synth.tone(180, 240, 0.25, 0.18, "saw", 0.05),
		"snap": Synth.mix([Synth.tone(900, 200, 0.12, 0.4, "square"), Synth.hiss(0.1, 0.4, 0.2)]),
		"flop": Synth.hiss(0.6, 0.35, 0.85),
		"sigh": Synth.mix([Synth.hiss(1.0, 0.4, 0.8), Synth.tone(420, 150, 0.9, 0.12)]),
		"clap": Synth.mix([Synth.hiss(0.06, 0.4, 0.1), Synth.hiss(0.5, 0.25, 0.3)]),
		"yap_a": Synth.after(Synth.tone(520, 640, 0.08, 0.25, "square"), Synth.tone(700, 460, 0.12, 0.25, "square"), 0.09),
		"yap_b": Synth.after(Synth.tone(380, 300, 0.1, 0.25, "square"), Synth.tone(440, 620, 0.12, 0.25, "square"), 0.11),
	}

# ---------------------------------------------------------------- pose: everything the body does, as numbers

## Every state moves the same few numbers: where the two dancers are, how high each end of the cloth is, the head.
func _pose(b: Dictionary) -> Dictionary:
	var st: String = b.st
	var t: float = b.t
	var g: float = s.gait
	var late := 0.25 if s.phase < 3 else 0.4
	var fx := 50.0
	var bx: float = -50.0 + s.lag
	var fg := g
	var bg := g - late
	var fs: float = clampf(s.pace * 5.0, 3.0, 32.0)
	var bs := fs
	var lift := 14.0
	var head := 0.07 * sin(g * TAU * 2.0)
	var z := 0.0
	var flare := 0.0
	var theta := 0.0
	var kick := 0.0
	var scrape := -1.0
	var stretch := 0.0
	var eye := 0          # 0 open, 1 angry, 2 closed, 3 dizzy
	var fall_f := 0.0
	var fall_b := 0.0
	var run_b := 1.0      # -1: the back legs run backwards
	var glow := 0.0       # the crown mirror gathers light
	var rump := 0.0       # the rump mirror calls
	var fh := 0.0
	var bh := 0.0
	var plant := 0.0
	if s.t - s.jolt < 16 and st != "tangle":
		bh += 9.0 * Kit.swell(Kit.span(s.t - s.jolt, 0, 16))
	match st:
		"intro":
			t = s.t
			fs = 16.0 if t < 70 else 3.0
			lift = 18.0
			head += 0.18 * sin(t * 0.9) * Kit.swell(Kit.span(t, 80, 96))
			head += 0.9 * Kit.ease_out(Kit.span(t, 98, 106)) * (1.0 - Kit.ease_io(Kit.span(t, 110, 118)))
			head -= 0.7 * Kit.ease_io(Kit.span(t, 114, 124))
			glow = Kit.swell(Kit.span(t, 98, 116))
			if t >= 116 and t < 130:
				scrape = Kit.span(t, 116, 130)
			if (t >= 76 and t < 98) or t >= 112:
				eye = 1
		"charge":
			var warn: float = table().charge.warn
			eye = 1
			if t <= warn:
				var down := Kit.ease_io(Kit.span(t, 0, 14))
				head = -0.95 * down
				bh += 12.0 * down
				fh -= 6.0 * down
				fs = 3.0
				if t >= 6:
					scrape = fmod(t - 6.0, 12.0) / 12.0
			else:
				head = -0.8
				fs = 30.0
				bs = 30.0
				lift = 24.0
				fh -= 4.0
		"skid":
			head = lerpf(-0.8, 0.25, Kit.ease_out(Kit.span(t, 0, 20)))
			plant = 1.0 - Kit.span(t, 18, 24)
			eye = 2 if t > 14 else 1
		"turn":
			var long: float = [110, 92, 84][s.phase - 1]
			if t < long - 26.0:
				rump = 0.5 + 0.5 * sin(t * 0.4)
				run_b = -1.0
				eye = 1
			fs = 6.0
			bs = 7.0
			head = 0.65 if t < long - 26.0 else 0.12 + 0.53 * (1.0 - Kit.ease_io(Kit.span(t, long - 26.0, long - 10.0)))
		"tangle":
			stretch = Kit.ease_out(Kit.span(t, 0, 8)) * (1.0 - Kit.ease_in(Kit.span(t, 146, 152)))
			fs = 22.0 * stretch + 3.0
			bs = fs
			run_b = -1.0
			fh -= 10.0 * stretch
			bh += 6.0 * stretch
			head = 0.2 + 0.08 * sin(t * 0.7)
			eye = 1 if t < 150 else 3
		"spin":
			z = 10.0 * Kit.ease_out(Kit.span(t, 4, 24)) * (1.0 - Kit.span(t, 70, 86))
			flare = Kit.ease_io(Kit.span(t, 8, 36)) * (1.0 - Kit.ease_io(Kit.span(t, 62, 84)))
			theta = 2.0 * TAU * Kit.ease_io(Kit.span(t, 14, 76))
			fs = 4.0
			bs = 4.0
			lift = 8.0
			head = 0.3 * flare + 0.22 * sin(t * 0.6) * Kit.swell(Kit.span(t, 74, 92))
			eye = 3 if t > 74 else 0
		"mirror":
			var up := Kit.ease_out(Kit.span(t, 0, 22)) * (1.0 - Kit.ease_io(Kit.span(t, 40, 46)))
			head = 0.95 * up + 0.35 * Kit.ease_out(Kit.span(t, 40, 44)) * (1.0 - Kit.span(t, 56, 76))
			fh += 12.0 * up
			bh -= 4.0 * up
			glow = Kit.span(t, 8, 40) if t < 40 else 1.6 * (1.0 - Kit.span(t, 40, 52))
			eye = 2 if t < 40 else 0
			fs = 3.0
		"kick":
			var crouch := Kit.ease_io(Kit.span(t, 0, 22)) * (1.0 - Kit.span(t, 30, 33))
			var out := Kit.ease_out(Kit.span(t, 29, 33)) * (1.0 - Kit.ease_io(Kit.span(t, 40, 56)))
			bh += 10.0 * out - 16.0 * crouch
			fh += 4.0 * crouch
			kick = out
			head = 0.15
			eye = 1
		"drums":
			fs = 4.0
			lift = 26.0
			head = 0.45 * absf(sin(t * 0.26)) * (1.0 - Kit.span(t, 44, 60))
		"fall":
			var lie_f := Kit.ease_in(Kit.span(t, 24, 32))
			var lie_b := Kit.ease_in(Kit.span(t, 30, 40))
			fall_f = lie_f * (1.0 - Kit.ease_out(Kit.span(t, 82, 87)))
			fall_b = lie_b * (1.0 - Kit.ease_out(Kit.span(t, 98, 103)))
			fh += 34.0 * Kit.swell(Kit.span(t, 82, 91))
			bh += 34.0 * Kit.swell(Kit.span(t, 98, 107))
			fh -= 9.0 * Kit.swell(Kit.span(t, 91, 99))      # each half squashes as it lands
			bh -= 9.0 * Kit.swell(Kit.span(t, 107, 115))
			if t > 66 and t < 82 and int(t) % 7 < 2:
				fh += 4.0                     # twitch
			head = lerpf(-0.3 + 0.35 * sin(t * 0.5), -1.5, lie_f) * (1.0 - Kit.ease_out(Kit.span(t, 84, 92)))
			head += 0.7 * Kit.swell(Kit.span(t, 108, 134))
			fg += 0.06 * sin(t * 0.7)
			lift = 9.0
			eye = 3 if t < 24 else (2 if t < 84 else 0)
			glow = Kit.swell(Kit.span(t, 108, 128))
		"phase":
			fh += 40.0 * Kit.overshoot(Kit.span(t, 0, 16)) * (1.0 - Kit.ease_io(Kit.span(t, 46, 62)))
			bh += 10.0 * Kit.swell(Kit.span(t, 10, 44))
			head = 0.9 * Kit.ease_out(Kit.span(t, 0, 14)) * (1.0 - Kit.ease_io(Kit.span(t, 50, 66)))
			theta = TAU * Kit.ease_io(Kit.span(t, 26, 58))
			flare = Kit.swell(Kit.span(t, 24, 62)) * 0.8
			glow = Kit.swell(Kit.span(t, 12, 50))
			eye = 1
		"cheer":
			lift = 24.0
			fs = 4.0
			head = 0.5 + 0.2 * sin(t * 0.3)
			glow = 0.5 + 0.5 * sin(t * 0.2)
			eye = 2
		"defeat":
			stretch = Kit.ease_out(Kit.span(t, 0, 12))
			fs = 10.0
			run_b = -1.0
			head = -0.5 + 0.1 * sin(t * 0.8)
			eye = 3
	fh += z + 3.0 * sin(fg * TAU * 2.0) * (1.0 - fall_f)
	bh += z + 3.0 * sin(bg * TAU * 2.0) * (1.0 - fall_b)
	return {"fx": fx, "bx": bx, "fg": fg, "bg": bg, "fs": fs, "bs": bs, "lift": lift, "head": head, "flare": flare,
		"theta": theta, "kick": kick, "scrape": scrape, "stretch": stretch, "eye": eye, "fall_f": fall_f, "fall_b": fall_b,
		"run_b": run_b, "glow": glow, "rump": rump, "fh": fh, "bh": bh, "plant": plant}

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var b: Dictionary = s.boss
	draw_warnings(c)
	_floor_light(c)
	var order := []
	for h in s.heroes:
		order.append([h.y, 0, h])
	order.append([b.y if b.st != "defeat" else 600.0, 1, b])
	for k in s.strikes:
		if k.name == "drums":
			order.append([k.y, 2, k])
	order.sort_custom(func(p, q): return p[0] < q[0])
	for one in order:
		if one[1] == 0:
			Hero.draw(c, one[2], s.t)
		elif one[1] == 1:
			if b.st == "defeat" and b.t >= 30:
				_defeat(c, b)
			else:
				_ox(c, b)
		else:
			_drummers(c, one[2])
	_air_light(c, b)
	var age: int = s.t - s.hit_at
	var dbl: bool = s.hit_double
	Kit.burst(c, Vector2(s.hit_x, b.y - s.hit_z), age, 52.0 if dbl else 34.0, GOLD if dbl else GLINT, s.hit_at)
	if dbl and age < 32:
		var pop := Kit.overshoot(Kit.span(age, 0, 6))
		Kit.text(c, "x2", Vector2(s.hit_x, b.y - s.hit_z - 34.0 - age * 1.3), int(20 + 12 * pop), GOLD)

## The ox is drawn in its own frame: x forward, y down, origin on the floor under the middle of the body.
func _ox(c: CanvasItem, b: Dictionary) -> void:
	var p := _pose(b)
	var t: float = b.t
	var white: bool = b.flash > 4
	var hurt: float = maxf(b.flash - 1.0, 0.0) / 6.0
	var at := Vector2(b.x, b.y)
	if b.st == "defeat":
		at.x = lerpf(b.x, _stage_x(b), Kit.ease_io(Kit.span(t, 0, 28)))
		at.x += sin(t * 1.3) * 3.0
	at.x += 9.0 * hurt * (1.0 if b.x > s.hit_x else -1.0)
	var theta: float = p.theta
	var face: float = s.face * cos(theta)
	if absf(face) < 0.5:          # never thinner than half
		face = 0.5 * (1.0 if face >= 0.0 else -1.0)
	var look: float = s.head_w * (1.0 if s.face >= 0.0 else -1.0)
	var flare: float = p.flare
	var fh: float = p.fh
	var bh: float = p.bh
	Kit.shadow(c, at, 250, maxf(minf(fh, bh), 0.0) * 2.0)
	_dust_of(c, b, p, at)
	if flare > 0.02:
		_ring(c, at, flare, theta, s.face, true)
	c.draw_set_transform(at, 0.0, Vector2(face, 1.0))
	var fx: float = p.fx
	var bx: float = p.bx
	var fall_f: float = p.fall_f
	var fall_b: float = p.fall_b
	var flat := maxf(fall_f, fall_b)
	var f_hip := Vector2(fx, -80.0 - fh + 64.0 * fall_f)
	var b_hip := Vector2(bx, -80.0 - bh + 64.0 * fall_b)
	var feet := _feet(p)
	_leg(c, f_hip + Vector2(-6, 0), feet[1], TROUSER_FAR, RIBBONS[0].darkened(0.3), white)
	_leg(c, b_hip + Vector2(-6, 0), feet[3], TROUSER_FAR, RIBBONS[2].darkened(0.3), white)
	var hem_b := -72.0 - bh + 62.0 * fall_b
	var hem_f := -72.0 - fh + 62.0 * fall_f
	var top_b := -124.0 - bh + 78.0 * fall_b
	var top_f := -128.0 - fh + 78.0 * fall_f
	var rx := bx - 48.0
	var fr := fx + 48.0
	var stretch: float = p.stretch
	var hump := 32.0 * (1.0 - 0.45 * stretch) * (1.0 - 0.6 * flat)
	_tail(c, Vector2(rx + 4, top_b + 14), white, flat)
	_leg(c, f_hip + Vector2(6, 0), feet[0], TROUSER, RIBBONS[0], white)
	_leg(c, b_hip + Vector2(6, 0), feet[2], TROUSER, RIBBONS[2], white)
	_cloth(c, [rx, fr, hem_b, hem_f, top_b, top_f, hump], stretch, p.glow, p.rump, white)
	_fringe(c, rx, fr, hem_b, hem_f, flare, flat, white, hurt)
	# neck and head
	var head: float = p.head
	var root := Vector2(fr - 18.0, top_f - 7.0)
	var na := clampf(-1.0 - 0.55 * head, -1.7, 0.1)
	var hpos := root + Vector2.from_angle(na) * 44.0
	if fall_f > 0.0:
		hpos = hpos.lerp(Vector2(fr + 40.0, -26.0), fall_f)
	var ha := clampf(0.45 - 0.75 * head, -0.5, 1.6)
	Kit.limb(c, root, hpos, 18, 14, Color.WHITE if white else VELVET)
	for i in 4:
		var q := root.lerp(hpos, 0.15 + i * 0.25) + (hpos - root).orthogonal().normalized() * 13.0
		Kit.disc(c, q, 5.0, Color.WHITE if white else RIBBONS[(i + 1) % 6], 2.5)
	_head(c, hpos, ha, look, p.eye, p.glow, white, hurt)
	c.draw_set_transform(Vector2.ZERO)
	if flare > 0.02:
		_ring(c, at, flare, theta, s.face, false)
	if b.st == "tangle" and t < 150:
		for i in 3:
			var a: float = t * 0.13 + i * TAU / 3.0
			_sparkle(c, Vector2(at.x + cos(a) * 46.0, at.y - 196.0 + sin(a) * 10.0), 7.0, GOLD)

## The four feet: front near, front far, back near, back far (in the frame of the ox).
func _feet(p: Dictionary) -> Array:
	var fx: float = p.fx
	var bx: float = p.bx
	var fs: float = p.fs
	var bs: float = p.bs
	var lift: float = p.lift
	var fg: float = p.fg
	var bg: float = p.bg
	var run_b: float = p.run_b
	var a := Vector2(fx + 8, 0) + _step(fg, fs, lift)
	var b := Vector2(fx - 8, 0) + _step(fg + 0.5, fs, lift)
	var sb := _step(bg, bs, lift)
	var sb2 := _step(bg + 0.5, bs, lift)
	var c := Vector2(bx + 6, 0) + Vector2(sb.x * run_b, sb.y)
	var d := Vector2(bx - 10, 0) + Vector2(sb2.x * run_b, sb2.y)
	var scrape: float = p.scrape
	if scrape >= 0.0:
		if scrape < 0.6:
			a = Vector2(fx + 34.0 - 60.0 * Kit.ease_io(scrape / 0.6), -2.0)
		else:
			var v := (scrape - 0.6) / 0.4
			a = Vector2(fx - 26.0 + 60.0 * Kit.ease_io(v), -16.0 * sin(v * PI))
	var plant: float = p.plant
	if plant > 0.0:
		a = a.lerp(Vector2(fx + 40, 0), plant)
		b = b.lerp(Vector2(fx + 26, 0), plant)
		c = c.lerp(Vector2(bx + 16, 0), plant)
		d = d.lerp(Vector2(bx + 2, 0), plant)
	var kick: float = p.kick
	if kick > 0.0:
		c = c.lerp(Vector2(bx - 124, -62), kick)
	var ff: float = p.fall_f
	var fb: float = p.fall_b
	if ff > 0.0:
		a = a.lerp(Vector2(fx + 66, -4), ff)
		b = b.lerp(Vector2(fx + 50, -12), ff)
	if fb > 0.0:
		c = c.lerp(Vector2(bx - 64, -4), fb)
		d = d.lerp(Vector2(bx - 50, -12), fb)
	return [a, b, c, d]

func _step(phase: float, stride: float, lift: float) -> Vector2:
	var u := fposmod(phase, 1.0)
	if u < 0.5:
		return Vector2(lerpf(stride, -stride, u * 2.0), 0.0)
	var v := (u - 0.5) * 2.0
	return Vector2(lerpf(-stride, stride, Kit.ease_io(v)), -lift * sin(v * PI))

## A dancer's leg in white trousers, a ribbon at the ankle and a sandal.
func _leg(c: CanvasItem, hip: Vector2, foot: Vector2, col: Color, band: Color, white: bool) -> void:
	var paint := Color.WHITE if white else col
	var ankle := foot + Vector2(-2, -9)
	var knee := Kit.joint(hip, ankle, 40, 40, 1)
	Kit.limb(c, hip, knee, 12, 10, paint)
	Kit.limb(c, knee, ankle, 10, 7, paint)
	var band_at := ankle.lerp(knee, 0.22)
	c.draw_line(band_at + Vector2(-9, 0), band_at + Vector2(9, 0), Color.WHITE if white else band, 5)
	var skin := Color.WHITE if white else SKIN.darkened(0.1 if col == TROUSER else 0.3)
	Kit.shape(c, PackedVector2Array([ankle + Vector2(-7, -2), ankle + Vector2(8, 1), foot + Vector2(17, 1), foot + Vector2(-8, 1)]), skin, 2.5)
	c.draw_line(foot + Vector2(-9, 2), foot + Vector2(18, 2), Kit.INK, 3)

## A point on the flank: u from rump (0) to chest (1), v from the braid (0) to the top (1).
func _flank(geo: Array, u: float, v: float) -> Vector2:
	var rx: float = geo[0]
	var fr: float = geo[1]
	var hem := lerpf(geo[2], geo[3], u) - 18.0
	var tp := lerpf(geo[4], geo[5], u) - float(geo[6]) * sin(u * PI)
	return Vector2(lerpf(rx, fr, u), lerpf(hem, tp, v))

## The velvet: a dome from rump to chest, a gold braid with the red diamonds of the beach sidewalk, mirrors, a star.
## geo: rump x, chest x, hem at the back, hem at the front, top at the back, top at the front, hump.
func _cloth(c: CanvasItem, geo: Array, stretch: float, glow: float, rump: float, white: bool) -> void:
	var rx: float = geo[0]
	var fr: float = geo[1]
	var hem_b: float = geo[2]
	var hem_f: float = geo[3]
	var top_b: float = geo[4]
	var top_f: float = geo[5]
	var hump: float = geo[6]
	var pts := PackedVector2Array([Vector2(rx + 6, hem_b), Vector2(rx - 7, lerpf(hem_b, top_b, 0.55))])
	var top := PackedVector2Array()
	for i in 11:
		var u := i / 10.0
		var q := Vector2(lerpf(rx + 2, fr - 2, u), lerpf(top_b, top_f, u) - hump * sin(u * PI) + stretch * 9.0 * sin(u * PI))
		pts.append(q)
		top.append(q)
	pts.append(Vector2(fr + 8, lerpf(hem_f, top_f, 0.55)))
	pts.append(Vector2(fr - 4, hem_f))
	Kit.shape(c, pts, Color.WHITE if white else VELVET, 4)
	if not white:
		var lit := PackedVector2Array()
		var lit2 := PackedVector2Array()
		for i in range(1, 10):
			lit.append(top[i] + Vector2(0, 9))
			lit2.append(top[i] + Vector2(0, 6))
		c.draw_polyline(lit, VELVET_LIT, 9)
		c.draw_polyline(lit2, VELVET_LIT.lightened(0.25), 3)
		c.draw_colored_polygon(PackedVector2Array([Vector2(rx + 8, hem_b - 1), Vector2(fr - 6, hem_f - 1), Vector2(fr - 8, hem_f - 22), Vector2(rx + 10, hem_b - 22)]), VELVET_DEEP)
	# gold braid along the hem
	var a := Vector2(rx + 4, hem_b - 11)
	var z := Vector2(fr - 4, hem_f - 11)
	c.draw_line(a, z, Kit.INK, 17)
	c.draw_line(a, z, Color.WHITE if white else GOLD, 12)
	if not white:
		var n := int((z.x - a.x) / 19.0)
		for i in n:
			var q := a.lerp(z, (i + 0.5) / n)
			c.draw_colored_polygon(PackedVector2Array([q + Vector2(-6, 0), q + Vector2(0, -4.5), q + Vector2(6, 0), q + Vector2(0, 4.5)]), MOSAIC)
	if stretch > 0.05 and not white:      # the seam between the two dancers, pulled tight
		for i in 3:
			var x := lerpf(rx, fr, 0.44 + i * 0.06)
			var y0 := lerpf(top_b, top_f, 0.5) - hump + 14.0
			c.draw_polyline(PackedVector2Array([Vector2(x - 3, y0), Vector2(x + 3, y0 + 10), Vector2(x - 3, y0 + 20), Vector2(x + 3, y0 + 30)]), Color(GLINT, 0.7 * stretch), 2.5)
	# embroidered star in the middle of the flank
	var sc := _flank(geo, 0.52, 0.5)
	var star := PackedVector2Array()
	for i in 10:
		var r := 17.0 if i % 2 == 0 else 7.0
		star.append(sc + Vector2.from_angle(-PI / 2.0 + i * PI / 5.0) * r)
	Kit.shape(c, star, Color.WHITE if white else GOLD, 2.5)
	if not white:
		for i in 8:
			c.draw_circle(sc + Vector2.from_angle(i * TAU / 8.0 + 0.2) * 25.0, 2.0, GOLD)
	# mirrors: the big one on the rump is the target, and when it may be hit it calls with rings of light
	var target := _flank(geo, 0.1, 0.48)
	if rump > 0.0 and not white:
		for i in 2:
			var u := fposmod(s.t / 24.0 + i * 0.5, 1.0)
			c.draw_arc(target, 16.0 + 26.0 * u, 0, TAU, 20, Color(GLINT, 0.9 * (1.0 - u)), 4.0 * (1.0 - u) + 1.0)
	_mirror(c, target, 12.0, maxf(glow, rump), 0, white)
	_mirror(c, _flank(geo, 0.3, 0.52), 8.0, glow, 1, white)
	_mirror(c, _flank(geo, 0.74, 0.52), 8.0, glow, 2, white)
	_mirror(c, _flank(geo, 0.41, 0.84), 6.0, glow, 3, white)
	_mirror(c, _flank(geo, 0.63, 0.84), 6.0, glow, 4, white)

func _mirror(c: CanvasItem, at: Vector2, r: float, glow: float, n: int, white: bool) -> void:
	c.draw_circle(at, r + 6.0, Kit.INK)
	c.draw_circle(at, r + 3.5, Color.WHITE if white else GOLD)
	c.draw_circle(at, r, Color.WHITE if white else MIRROR)
	if not white:
		c.draw_arc(at, r * 0.62, 0.3, 2.3, 8, SKY, r * 0.45)
		for i in 6:
			c.draw_circle(at + Vector2.from_angle(i * TAU / 6.0) * (r + 7.5), 1.6, GOLD)
	var tw := Kit.span(fposmod(s.t + n * 37, 90.0), 0, 10)
	var shine := maxf(Kit.swell(tw) * 0.8, glow)
	if shine > 0.05:
		_sparkle(c, at + Vector2(-r * 0.3, -r * 0.3), r * (0.8 + 1.6 * shine), GLINT)

func _sparkle(c: CanvasItem, at: Vector2, size: float, col: Color) -> void:
	c.draw_line(at + Vector2(-size, 0), at + Vector2(size, 0), col, maxf(size * 0.22, 1.5))
	c.draw_line(at + Vector2(0, -size), at + Vector2(0, size), col, maxf(size * 0.22, 1.5))
	c.draw_line(at + Vector2(-size, -size) * 0.4, at + Vector2(size, size) * 0.4, col, maxf(size * 0.12, 1.0))
	c.draw_line(at + Vector2(size, -size) * 0.4, at + Vector2(-size, size) * 0.4, col, maxf(size * 0.12, 1.0))
	c.draw_circle(at, size * 0.22, Color.WHITE)

## The skirt of ribbons hangs from the hem and swings after the body; in the spin it opens; on the floor it lies flat.
func _fringe(c: CanvasItem, rx: float, fr: float, hem_b: float, hem_f: float, flare: float, flat: float, white: bool, hurt: float) -> void:
	var sway: float = s.sway
	for pass_n in 2:
		for i in 16:
			var u := (i + 0.5) / 16.0
			var root := Vector2(lerpf(rx + 6, fr - 6, u), lerpf(hem_b, hem_f, u) - 3.0)
			var a := PI / 2.0 + clampf(sway * 0.07, -0.9, 0.9) + 0.1 * sin(s.t * 0.17 + i * 1.3) + hurt * 0.5
			a += flare * PI * 0.42 * (1.0 - 2.0 * u)
			a = lerpf(a, PI / 2.0 + (1.0 - 2.0 * u) * 1.2, flat)
			var long := (26.0 + 9.0 * Kit.noise(i + 5)) * (1.0 + 0.35 * flare)
			var mid := root + Vector2.from_angle(a) * long * 0.55
			var a2 := a + 0.18 * sin(s.t * 0.17 - 0.9 + i * 1.3) + clampf(sway * 0.05, -0.5, 0.5)
			var tip := mid + Vector2.from_angle(a2) * long * 0.45
			var col: Color = Kit.INK if pass_n == 0 else (Color.WHITE if white else RIBBONS[i % 6])
			c.draw_polyline(PackedVector2Array([root, mid, tip]), col, 8.0 if pass_n == 0 else 4.5)

func _tail(c: CanvasItem, root: Vector2, white: bool, flat: float) -> void:
	var sway: float = s.sway
	var pts := PackedVector2Array([root])
	var q := root
	for j in 5:
		var d := Vector2(-0.5, 1.0).normalized().rotated(clampf(sway * 0.06, -0.8, 0.8) + 0.25 * sin(s.t * 0.14 - j * 0.7) - flat * 0.9)
		q += d * 10.0
		pts.append(q)
	c.draw_polyline(pts, Kit.INK, 9)
	c.draw_polyline(pts, Color.WHITE if white else GOLD_DARK, 5)
	for i in 5:
		var a := PI / 2.0 + (i - 2) * 0.28 + 0.2 * sin(s.t * 0.2 + i)
		var tip := q + Vector2.from_angle(a) * (16.0 + 3.0 * i)
		c.draw_line(q, tip, Kit.INK, 7)
		c.draw_line(q, tip, Color.WHITE if white else RIBBONS[i], 4)

## A point of the carved head: x forward along the face, y down. look -1 turns the head to face backwards.
func _hp(at: Vector2, ha: float, look: float, v: Vector2) -> Vector2:
	return at + Vector2(v.x * look, v.y).rotated(ha * look) * 1.3

func _head(c: CanvasItem, at: Vector2, ha: float, look: float, eye: int, glow: float, white: bool, hurt: float) -> void:
	var sway: float = s.sway
	# ribbons from the horns, late
	for i in 3:
		var q := _hp(at, ha, look, Vector2(-2, -16))
		var pts := PackedVector2Array([q])
		for j in 4:
			var d := Vector2(-look, 0.55 + i * 0.25).normalized().rotated(look * (0.22 * sin(s.t * 0.15 - j * 0.8 + i) + clampf(sway * 0.05, -0.5, 0.5) + hurt * 0.6))
			q += d * 11.0
			pts.append(q)
		c.draw_polyline(pts, Kit.INK, 7)
		c.draw_polyline(pts, Color.WHITE if white else RIBBONS[(i * 2 + 1) % 6], 4)
	_horn(c, at, ha, look, [Vector2(-3, -14), Vector2(-14, -27), Vector2(-9, -44), Vector2(6, -53)], HORN.darkened(0.25), white)
	var ear := PackedVector2Array()
	for v in [Vector2(-4, -5), Vector2(-19, -11), Vector2(-21, -3), Vector2(-6, 3)]:
		ear.append(_hp(at, ha, look, v))
	Kit.shape(c, ear, Color.WHITE if white else HEAD, 3)
	var skull := PackedVector2Array()
	for v in [Vector2(-12, -10), Vector2(6, -17), Vector2(26, -13), Vector2(44, -3), Vector2(54, 8), Vector2(50, 19), Vector2(34, 21), Vector2(12, 19), Vector2(-7, 12)]:
		skull.append(_hp(at, ha, look, v))
	Kit.shape(c, skull, Color.WHITE if white else HEAD, 3.5)
	if not white:
		c.draw_polyline(PackedVector2Array([_hp(at, ha, look, Vector2(0, -12)), _hp(at, ha, look, Vector2(24, -9)), _hp(at, ha, look, Vector2(42, 0))]), HEAD_LIT, 5)
	Kit.disc(c, _hp(at, ha, look, Vector2(46, 10)), 14.0, Color.WHITE if white else MUZZLE, 3)
	c.draw_circle(_hp(at, ha, look, Vector2(53, 7)), 3.0, Kit.INK)
	# the white star on the forehead
	var sc := _hp(at, ha, look, Vector2(24, -6))
	var star := PackedVector2Array()
	for i in 8:
		star.append(sc + Vector2.from_angle(i * PI / 4.0 + ha * look) * (8.0 if i % 2 == 0 else 3.0))
	c.draw_colored_polygon(star, Color.WHITE)
	# the eye, with lashes
	var e := _hp(at, ha, look, Vector2(13, 1))
	if eye == 2:
		c.draw_arc(e, 6.0, 0.2, PI - 0.2, 8, Kit.INK, 3)
	elif eye == 3:
		c.draw_arc(e, 5.0, 0.0, TAU * 0.8, 10, Kit.INK, 2.5)
		c.draw_arc(e, 2.2, 0.0, TAU * 0.8, 6, Kit.INK, 2)
	else:
		c.draw_circle(e, 9.5, Kit.INK)
		c.draw_circle(e, 7.5, Color("fff4ea"))
		c.draw_circle(e + Vector2(2.5 * look, 0.5), 4.2, Kit.INK)
		c.draw_circle(e + Vector2(1.2 * look, -1.4), 1.4, Color.WHITE)
	for i in 3:
		var base := _hp(at, ha, look, Vector2(9 + i * 4, -5))
		c.draw_line(base, base + Vector2(-look * 3.0, -5.0), Kit.INK, 2)
	if eye == 1:
		c.draw_line(_hp(at, ha, look, Vector2(5, -9)), _hp(at, ha, look, Vector2(22, -4)), Kit.INK, 4)
	_horn(c, at, ha, look, [Vector2(5, -14), Vector2(-4, -30), Vector2(3, -47), Vector2(20, -56)], HORN, white)
	var m := _hp(at, ha, look, Vector2(6, -21))
	_mirror(c, m, 7.0, glow, 7, white)
	if glow > 0.6:
		c.draw_circle(m, 10.0 + 14.0 * glow, Color(1.0, 0.95, 0.7, 0.25 * (glow - 0.6)))

func _horn(c: CanvasItem, at: Vector2, ha: float, look: float, pts: Array, col: Color, white: bool) -> void:
	var paint := Color.WHITE if white else col
	var widths := [8.0, 6.4, 4.4, 2.0]
	for i in 3:
		Kit.limb(c, _hp(at, ha, look, pts[i]), _hp(at, ha, look, pts[i + 1]), widths[i], widths[i + 1], paint, 2.5)
	if not white:
		for i in 2:
			var mid: Vector2 = pts[i].lerp(pts[i + 1], 0.5)
			c.draw_circle(_hp(at, ha, look, mid), 3.5, RIBBONS[i * 3])

## The skirt open in a circle on the floor: the far half is drawn behind the body, the near half in front.
func _ring(c: CanvasItem, at: Vector2, flare: float, theta: float, face: float, far: bool) -> void:
	var rx := 160.0 * flare
	var ry := 54.0 * flare
	var mid := at + Vector2(0, -36)
	for i in 18:
		var a := theta * (1.0 if face >= 0.0 else -1.0) + i * TAU / 18.0
		if (sin(a) < 0.0) != far:
			continue
		var p0 := mid + Vector2(cos(a) * rx * 0.42, sin(a) * ry * 0.42)
		var p1 := mid + Vector2(cos(a - 0.12) * rx, sin(a - 0.12) * ry + 8.0)
		c.draw_line(p0, p1, Kit.INK, 8)
		c.draw_line(p0, p1, RIBBONS[i % 6], 4.5)

## Dust: puffs where feet push, slide and land.
func _dust_of(c: CanvasItem, b: Dictionary, p: Dictionary, at: Vector2) -> void:
	var t: int = b.t
	var d: float = b.dir
	match b.st:
		"charge":
			var warn: int = table().charge.warn
			if t > warn:
				for k in 3:
					var age := (t - warn) % 7 + k * 7
					if age < t - warn:
						_puff(c, Vector2(at.x - d * (SPEED * age + 30.0), at.y), age, 30.0)
			else:
				var scrape: float = p.scrape
				if scrape >= 0.0 and scrape < 0.6:
					_puff(c, at + Vector2(d * (float(p.fx) + 34.0 - 60.0 * scrape / 0.6), 0), scrape * 18.0, 18.0)
		"skid":
			for k in 4:
				var age := t % 4 + k * 4
				if age <= t:
					_puff(c, Vector2(at.x + d * (90.0 - age * 3.0), at.y + 2), age, 26.0)
		"tangle":
			for k in 2:
				var age := t % 9 + k * 9
				_puff(c, at + Vector2(d * 60.0, 0), age, 20.0)
				_puff(c, at + Vector2(d * (-60.0 + float(s.lag)), 0), age, 20.0)
		"fall":
			_puff(c, at + Vector2(d * 60.0, 0), t - 30, 44.0)
			_puff(c, at + Vector2(d * -60.0, 0), t - 40, 44.0)
			_land(c, at + Vector2(d * 55.0, 0), t - 91)
			_land(c, at + Vector2(d * -55.0, 0), t - 107)

func _puff(c: CanvasItem, at: Vector2, age: float, size: float) -> void:
	if age < 0.0 or age >= 22.0:
		return
	var u := age / 22.0
	for i in 3:
		var q := at + Vector2((i - 1) * size * 0.55 * (0.5 + u), -size * 0.35 * u - i * 2.0)
		c.draw_circle(q, size * (0.22 + 0.3 * Kit.ease_out(u)), Color(DUST, 0.65 * (1.0 - u)))

func _land(c: CanvasItem, at: Vector2, age: float) -> void:
	if age < 0.0 or age >= 24.0:
		return
	var u := Kit.ease_out(age / 24.0)
	c.draw_set_transform(at, 0.0, Vector2(1.0, 0.3))
	c.draw_arc(Vector2.ZERO, 40.0 + 90.0 * u, 0, TAU, 32, Color(DUST, 0.8 * (1.0 - u)), 10.0 * (1.0 - u) + 2.0)
	c.draw_set_transform(Vector2.ZERO)
	for i in 5:
		_puff(c, at + Vector2((i - 2) * 40.0 * u, 0), age, 26.0)

## The sheet of light of the mirror: a bright band across the street that runs along it.
func _floor_light(c: CanvasItem) -> void:
	var warn: int = table().mirror.warn
	for k in s.strikes:
		if k.name != "mirror" or k.t <= warn:
			continue
		var x: float = k.x
		var fade := 1.0 - Kit.span(k.t - warn, 52, 70)
		c.draw_colored_polygon(PackedVector2Array([Vector2(x + 2, 350), Vector2(x + 34, 350), Vector2(x - 2, 492), Vector2(x - 34, 492)]), Color(1.0, 0.97, 0.78, 0.75 * fade))
		c.draw_colored_polygon(PackedVector2Array([Vector2(x + 12, 350), Vector2(x + 24, 350), Vector2(x - 12, 492), Vector2(x - 24, 492)]), Color(1, 1, 1, 0.9 * fade))

func _air_light(c: CanvasItem, b: Dictionary) -> void:
	var warn: int = table().mirror.warn
	for k in s.strikes:
		if k.name != "mirror" or k.t <= warn:
			continue
		var x: float = k.x
		var age: int = k.t - warn
		var fade := 1.0 - Kit.span(age, 52, 70)
		var src := Vector2(b.x + b.dir * 150.0, b.y - 214.0)
		c.draw_colored_polygon(PackedVector2Array([src, Vector2(x + 34, 350), Vector2(x - 34, 492)]), Color(1.0, 0.95, 0.75, 0.16 * fade))
		for i in 4:
			var h := 40.0 + i * 50.0
			c.draw_colored_polygon(PackedVector2Array([Vector2(x + 18, 350 - h), Vector2(x + 30, 350 - h), Vector2(x - 6, 492 - h * 0.3), Vector2(x - 18, 492 - h * 0.3)]), Color(1.0, 0.97, 0.8, 0.12 * fade))
		for i in 5:
			var q := Vector2(x + (Kit.noise(i + age / 3) - 0.5) * 50.0, 360.0 + i * 28.0)
			_sparkle(c, q, 5.0 + 4.0 * Kit.noise(i * 3 + age), Color(1, 1, 0.9, fade))

## Three small drummers in single file. While they warn they march on the spot at the edge.
func _drummers(c: CanvasItem, k: Dictionary) -> void:
	var d := 1.0 if k.vx > 0.0 else -1.0
	var m: Dictionary = table().drums
	var go_on: bool = k.t > m.warn
	for i in [0, 2, 1]:
		var at := Vector2(k.x + (1 - i) * 28.0 * d, k.y + (i - 1) * 5.0)
		var phase: float = s.t * 0.25 + i * 2.1
		var stride := 9.0 if go_on else 4.0
		var fa := Vector2(sin(phase) * stride, -maxf(cos(phase), 0.0) * 9.0)
		var fb := Vector2(-sin(phase) * stride, -maxf(-cos(phase), 0.0) * 9.0)
		var bob := absf(sin(phase)) * 3.0
		var shirt: Color = [Color("e8344e"), Color("3aa0e8"), Color("2fbf71")][i]
		var skin := SKIN_B if i == 1 else SKIN
		Kit.shadow(c, at, 56)
		c.draw_set_transform(at, 0.0, Vector2(d, 1.0))
		var hip := Vector2(0, -40 - bob)
		var chest := Vector2(3, -64 - bob)
		var head := Vector2(6, -80 - bob)
		for n in 2:
			var f := fb if n == 0 else fa
			var col := TROUSER_FAR if n == 0 else TROUSER
			var knee := Kit.joint(hip, f + Vector2(0, -5), 21, 21, 1)
			Kit.limb(c, hip, knee, 6, 5, col)
			Kit.limb(c, knee, f + Vector2(0, -5), 5, 4, col)
			Kit.limb(c, f + Vector2(-3, -2), f + Vector2(8, -1), 4, 3, Color("4a2a22"), 2)
		Kit.limb(c, hip, chest, 9, 11, shirt)
		c.draw_line(hip + Vector2(-9, -12), chest + Vector2(9, 2), GOLD, 4)     # the strap of the drum
		Kit.disc(c, head, 10, skin)
		c.draw_set_transform(Vector2(at.x + d * 6.0, at.y - 86 - bob), 0.0, Vector2(1.0, 0.32))
		c.draw_circle(Vector2.ZERO, 21, Kit.INK)
		c.draw_circle(Vector2.ZERO, 18, STRAW)
		c.draw_set_transform(Vector2.ZERO)
		var hx: float = at.x + d * 6.0
		var hy: float = at.y - 87.0 - bob
		Kit.shape(c, PackedVector2Array([Vector2(hx - 9, hy), Vector2(hx - 7, hy - 12), Vector2(hx + 7, hy - 12), Vector2(hx + 9, hy)]), STRAW, 2.5)
		c.draw_line(Vector2(hx - 9, hy - 3), Vector2(hx + 9, hy - 3), shirt, 3)
		var hit: bool = int(s.t + i * 4) % 12 < 3
		Kit.Art.put(c, "party", "drum_struck" if hit else "drum", Vector2(at.x + d * 13.0, at.y - 22.0 - bob), Color.WHITE, 0.42)
		c.draw_set_transform(at, 0.0, Vector2(d, 1.0))
		for j in 2:
			var up := absf(sin(s.t * 0.26 + i * 2.1 + j * PI * 0.5))
			var hand := Vector2(10 + j * 8, -62 - bob - up * 14.0)
			Kit.limb(c, chest + Vector2(0, 6), hand, 4, 4, skin, 2)
			c.draw_line(hand, hand + Vector2(9, 14 - up * 8.0), Kit.INK, 4)
			c.draw_line(hand, hand + Vector2(9, 14 - up * 8.0), Color("e8d3a8"), 2)
		c.draw_set_transform(Vector2.ZERO)

# ---------------------------------------------------------------- the end: two dancers come out

## Where the two dancers take their bow: inside the screen, and a little away from the heroes, who stand still now.
func _stage_x(b: Dictionary) -> float:
	var best: float = clampf(b.x, 270.0, 690.0)
	var best_score := -INF
	for i in 15:
		var x := 270.0 + i * 30.0
		var near := 220.0
		for h in s.heroes:
			near = minf(near, absf(x - h.x))
		var score: float = near - 0.5 * absf(x - b.x)
		if score > best_score:
			best_score = score
			best = x
	return best

func _defeat(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var d: float = b.dir
	var x0 := _stage_x(b)
	var y0: float = b.y
	var drop := Kit.ease_in(Kit.span(t, 30, 46))
	var out := Kit.ease_io(Kit.span(t, 54, 78))
	var lag: float = s.lag
	var fa := Vector2(x0 + d * (50.0 + 66.0 * out), y0 + 4)
	var fb := Vector2(x0 + d * (-50.0 + lag - 62.0 * out), y0 - 4)
	Kit.shadow(c, Vector2(x0, y0), 260)
	if t >= 60:
		_heap(c, x0, y0, d, 1.0)
	_dancer_at(c, fb, d, t, 1)
	_dancer_at(c, fa, d, t, 0)
	if t < 60:
		_heap(c, x0, y0, d, drop)
	# the head falls on the stones, nose first, and rolls on its side
	var fall := Kit.ease_in(Kit.span(t, 30, 47))
	var bounce := Kit.swell(Kit.span(t, 47, 56)) * 12.0
	var hpos := Vector2(x0 + d * lerpf(118.0, 150.0, fall), y0 - lerpf(156.0, 16.0, fall) - bounce)
	c.draw_set_transform(hpos, 0.0, Vector2(d, 1.0))
	_head(c, Vector2.ZERO, lerpf(0.4, -1.4, fall) + 0.3 * bounce / 12.0, 1.0, 2, 0.0, false, 0.0)
	c.draw_set_transform(Vector2.ZERO)
	_puff(c, Vector2(hpos.x, y0), t - 47, 30.0)
	_puff(c, Vector2(x0 - 60, y0), t - 45, 40.0)
	_puff(c, Vector2(x0 + 60, y0), t - 45, 40.0)
	# loose ribbons arrive after the cloth
	for i in 5:
		var u := Kit.span(t, 36 + i * 5, 74 + i * 6)
		if u >= 1.0:
			continue
		var q := Vector2(x0 + (i - 2) * 44.0 + sin(t * 0.12 + i) * 18.0, y0 - 190.0 + 180.0 * u)
		var a := 0.9 * sin(t * 0.2 + i * 2.0)
		c.draw_line(q, q + Vector2.from_angle(PI / 2.0 + a) * 22.0, Kit.INK, 7)
		c.draw_line(q, q + Vector2.from_angle(PI / 2.0 + a) * 22.0, RIBBONS[i], 4)

## k 0: the cloth still up on the frame; k 1: a heap on the floor.
func _heap(c: CanvasItem, x0: float, y0: float, d: float, k: float) -> void:
	c.draw_set_transform(Vector2(x0, y0), 0.0, Vector2(d, 1.0))
	var rx := lerpf(-98.0, -116.0, k)
	var fr := lerpf(98.0, 112.0, k)
	var hem := lerpf(-72.0, -6.0, k)
	var top := lerpf(-120.0, -40.0, k)
	_cloth(c, [rx, fr, hem, hem + 2.0 * k, top, top - 4.0 * k, lerpf(26.0, 10.0, k)], 0.0, 0.0, 0.0, false)
	_fringe(c, rx, fr, hem, hem, 0.0, k, false, 0.0)
	c.draw_set_transform(Vector2.ZERO)

## One of the dancers, all through the end. who 0: the front dancer, straw hat; 1: the back one, a headband.
func _dancer_at(c: CanvasItem, at: Vector2, d: float, t: float, who: int) -> void:
	var late := 12.0 * who
	var view := Kit.ease_io(Kit.span(t, 118 + late, 126 + late)) - Kit.ease_io(Kit.span(t, 160 + late, 168 + late))
	var facing := d
	if t >= 160 + late:
		facing = -d if who == 0 else d          # they face each other
	if t >= 330:
		facing *= cos(PI * Kit.ease_io(Kit.span(t, 330, 340)))   # and then turn their backs
	if view >= 0.5:
		var bow := Kit.ease_io(Kit.span(t, 126 + late, 138 + late)) * (1.0 - Kit.ease_io(Kit.span(t, 146 + late, 158 + late)))
		_dancer_front(c, at, maxf(2.0 * view - 1.0, 0.15), bow, who)
		return
	var sx := facing * maxf(1.0 - 2.0 * view, 0.15)
	if absf(sx) < 0.15:
		sx = 0.15 * (1.0 if sx >= 0.0 else -1.0)
	var p := _dancer_pose(t, who)
	_dancer(c, at, sx, p, who)
	var head: Vector2 = p.head
	if t >= 176 and t < 330:
		var n := int((t - 176) / 32)
		var k := fmod(t - 176, 32)
		var talks := (n % 2 == 0) == (who == 0) or n == 4
		if talks and k < 24:
			var pop := Kit.overshoot(Kit.span(k, 0, 6))
			var q := at + Vector2(head.x * facing + facing * 16.0, -head.y - 50.0)
			c.draw_set_transform(q, 0.0, Vector2(pop, pop))
			c.draw_colored_polygon(PackedVector2Array([Vector2(-6, 14), Vector2(-facing * 16, 30), Vector2(6, 14)]), Kit.INK)
			c.draw_set_transform(q, 0.0, Vector2(pop * 1.3, pop))
			c.draw_circle(Vector2.ZERO, 21, Kit.INK)
			c.draw_circle(Vector2.ZERO, 18, Color.WHITE)
			c.draw_set_transform(Vector2.ZERO)
			Kit.text(c, "!" if who == 0 else "?!", q + Vector2(0, 9), maxi(int(26 * pop), 6), Color("e8344e"))
	if t >= 60 and t < 118:
		for i in 2:                               # sweat
			var age := fmod(t + i * 13 + who * 7, 26.0)
			var q := at + Vector2((head.x + (8.0 if i == 0 else -10.0)) * facing, -head.y - 12.0) + Vector2((i * 2 - 1) * age * 0.9, -10.0 * Kit.swell(age / 26.0) + age * 0.6)
			c.draw_circle(q, 3.0, Color("bfe6ff"))

## Side view of a dancer: a pose of points like the fighters', x forward and y up.
func _dancer_pose(t: float, who: int) -> Dictionary:
	var breath := sin(t * (0.3 if t < 120 else 0.12) + who) * (3.0 if t < 120 else 1.2)
	var stand := {"hip": Vector2(-2, 84), "chest": Vector2(4, 132 + breath), "head": Vector2(9, 160 + breath),
		"hand_a": Vector2(30, 104), "hand_b": Vector2(-14, 100), "foot_a": Vector2(16, 6), "foot_b": Vector2(-20, 6)}
	var carry := {"hip": Vector2(-4, 80), "chest": Vector2(26, 118), "head": Vector2(44, 130),
		"hand_a": Vector2(46, 150), "hand_b": Vector2(36, 146), "foot_a": Vector2(18, 6), "foot_b": Vector2(-22, 6)}
	var pant := {"hip": Vector2(-6, 78), "chest": Vector2(20, 112 + breath), "head": Vector2(38, 120 + breath),
		"hand_a": Vector2(24, 54), "hand_b": Vector2(14, 52), "foot_a": Vector2(16, 6), "foot_b": Vector2(-24, 6)}
	var out := _blend(carry, pant, Kit.ease_io(Kit.span(t, 58, 70)))
	out = _blend(out, stand, Kit.ease_io(Kit.span(t, 100, 112)))
	if t >= 100 and t < 122:           # wipes the brow, or fans the face
		var w := Kit.swell(Kit.span(t, 100, 122))
		var to := Vector2(20 + 6.0 * sin(t * 0.9), 166) if who == 0 else Vector2(26, 150 + 10.0 * sin(t * 1.1))
		out.hand_a = out.hand_a.lerp(to, w)
	if t >= 176 and t < 330:
		var n := int((t - 176) / 32)
		var k := Kit.swell(Kit.span(fmod(t - 176, 32), 0, 30))
		var talks := (n % 2 == 0) == (who == 0) or n == 4
		if n == 4:                     # both at once, stamping
			var hop := absf(sin(t * 0.5))
			out.hip.y += 6.0 * hop
			out.chest.y += 6.0 * hop
			out.head.y += 6.0 * hop
			out.foot_a = Vector2(18, 6 + 14.0 * hop)
			out.hand_a = Vector2(30, 190)
			out.hand_b = Vector2(-6, 186)
		elif talks:
			out.chest.x += 10.0 * k
			out.head.x += 14.0 * k
			out.hand_a = out.hand_a.lerp(Vector2(76, 136) if who == 0 else Vector2(66, 66), k)    # points: at the other dancer, or at the head on the floor
		else:
			out.chest.x -= 8.0 * k
			out.head.x -= 12.0 * k
			out.hand_a = out.hand_a.lerp(Vector2(28, 184), k)
			out.hand_b = out.hand_b.lerp(Vector2(-12, 180), k)
	if t >= 330:
		var cross := Kit.ease_io(Kit.span(t, 330, 344))
		out.hand_a = out.hand_a.lerp(Vector2(18, 122), cross)
		out.hand_b = out.hand_b.lerp(Vector2(12, 116), cross)
		out.head.y += 4.0 * cross
	return out

func _blend(p: Dictionary, q: Dictionary, u: float) -> Dictionary:
	var out := {}
	for key in p:
		out[key] = lerp(p[key], q[key], u)
	return out

func _dancer(c: CanvasItem, at: Vector2, sx: float, p: Dictionary, who: int) -> void:
	var shirt := Color("d93a4b") if who == 0 else Color("f2b83a")
	var trim := Color("fff1d6") if who == 0 else Color("2fbf71")
	var skin := SKIN if who == 0 else SKIN_B
	Kit.shadow(c, at, 80)
	c.draw_set_transform(at, 0.0, Vector2(sx, 1.0))
	var hip := Vector2(p.hip.x, -p.hip.y)
	var chest := Vector2(p.chest.x, -p.chest.y)
	var head := Vector2(p.head.x, -p.head.y)
	var ha := Vector2(p.hand_a.x, -p.hand_a.y)
	var hb := Vector2(p.hand_b.x, -p.hand_b.y)
	var fa := Vector2(p.foot_a.x, -p.foot_a.y)
	var fb := Vector2(p.foot_b.x, -p.foot_b.y)
	var eb := Kit.joint(chest + Vector2(-8, 4), hb, 34, 34, -1)
	Kit.limb(c, chest + Vector2(-8, 4), eb, 8, 7, skin.darkened(0.2))
	Kit.limb(c, eb, hb, 7, 6, skin.darkened(0.2))
	for n in 2:
		var f := fb if n == 0 else fa
		var col := TROUSER_FAR if n == 0 else TROUSER
		var knee := Kit.joint(hip, f + Vector2(0, -6), 42, 42, 1)
		Kit.limb(c, hip, knee, 13, 10, col)
		Kit.limb(c, knee, f + Vector2(0, -6), 10, 7, col)
		Kit.shape(c, PackedVector2Array([f + Vector2(-8, -8), f + Vector2(8, -6), f + Vector2(15, 0), f + Vector2(-8, 0)]), skin.darkened(0.1), 2.5)
	Kit.limb(c, hip, chest, 16, 19, shirt)
	c.draw_line(hip + Vector2(-15, -4), hip + Vector2(15, -4), trim, 6)
	for i in 3:
		c.draw_circle(hip.lerp(chest, 0.25 + i * 0.25) + Vector2(10, 0), 2.5, trim)
	Kit.limb(c, chest + Vector2(2, -12), head, 7, 7, skin)
	Kit.disc(c, head, 16, skin)
	c.draw_circle(head + Vector2(8, -2), 2.2, Kit.INK)
	if who == 0:
		c.draw_set_transform(at + Vector2(head.x * sx, head.y - 12), 0.0, Vector2(absf(sx), 0.3))
		c.draw_circle(Vector2.ZERO, 32, Kit.INK)
		c.draw_circle(Vector2.ZERO, 29, STRAW)
		c.draw_set_transform(at, 0.0, Vector2(sx, 1.0))
		Kit.shape(c, PackedVector2Array([head + Vector2(-14, -11), head + Vector2(-11, -27), head + Vector2(11, -27), head + Vector2(14, -11)]), STRAW, 3)
		c.draw_line(head + Vector2(-14, -15), head + Vector2(14, -15), Color("e8344e"), 4)
	else:
		c.draw_line(head + Vector2(-16, -6), head + Vector2(16, -8), Color("ff6fb0"), 6)
		for i in 2:
			var tail := PackedVector2Array([head + Vector2(-15, -6), head + Vector2(-28, 0 + i * 6 + sin(s.t * 0.2) * 3.0), head + Vector2(-40, 6 + i * 8)])
			c.draw_polyline(tail, Kit.INK, 7)
			c.draw_polyline(tail, Color("ff6fb0"), 3.5)
	var ea := Kit.joint(chest + Vector2(6, 4), ha, 34, 34, -1)
	Kit.limb(c, chest + Vector2(6, 4), ea, 9, 8, skin)
	Kit.limb(c, ea, ha, 8, 7, skin)
	Kit.disc(c, ha, 7, skin)
	c.draw_set_transform(Vector2.ZERO)

## Facing the audience, for the bow: the chest comes toward us, the head drops. The front dancer sweeps the hat off.
func _dancer_front(c: CanvasItem, at: Vector2, sx: float, bow: float, who: int) -> void:
	var shirt := Color("d93a4b") if who == 0 else Color("f2b83a")
	var trim := Color("fff1d6") if who == 0 else Color("2fbf71")
	var skin := SKIN if who == 0 else SKIN_B
	Kit.shadow(c, at, 80)
	c.draw_set_transform(at, 0.0, Vector2(sx, 1.0))
	var hip := Vector2(0, -84)
	var chest := Vector2(0, lerpf(-134.0, -104.0, bow))
	var head := Vector2(0, lerpf(-164.0, -110.0, bow))
	for side in [-1.0, 1.0]:
		var foot := Vector2(side * 18.0, -6)
		Kit.limb(c, hip + Vector2(side * 9.0, 0), foot, 12, 8, TROUSER)
		Kit.shape(c, PackedVector2Array([foot + Vector2(-7, -4), foot + Vector2(7, -4), foot + Vector2(8, 4), foot + Vector2(-8, 4)]), skin.darkened(0.1), 2.5)
	Kit.limb(c, hip, chest, 18, 21, shirt)
	c.draw_line(hip + Vector2(-17, -4), hip + Vector2(17, -4), trim, 6)
	# one hand on the belly, the other sweeps out wide
	var sweep := Vector2(lerpf(-40.0, -58.0, bow), lerpf(-110.0, -70.0, bow))
	Kit.limb(c, chest + Vector2(-16, 2), sweep, 8, 7, skin)
	Kit.limb(c, chest + Vector2(16, 2), Vector2(8, lerpf(-104.0, -92.0, bow)), 8, 7, skin)
	Kit.disc(c, head, 16.0 + 3.0 * bow, skin)
	if bow < 0.5:
		c.draw_circle(head + Vector2(-6, 0), 2.2, Kit.INK)
		c.draw_circle(head + Vector2(6, 0), 2.2, Kit.INK)
	if who == 0:
		var hat := sweep + Vector2(-6, -10) if bow > 0.05 else head + Vector2(0, -14)
		Kit.shape(c, PackedVector2Array([hat + Vector2(-28, 2), hat + Vector2(-12, -4), hat + Vector2(-10, -18), hat + Vector2(10, -18), hat + Vector2(12, -4), hat + Vector2(28, 2)]), STRAW, 3)
	else:
		c.draw_line(head + Vector2(-16, -7), head + Vector2(16, -7), Color("ff6fb0"), 6)
	c.draw_set_transform(Vector2.ZERO)
