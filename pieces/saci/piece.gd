extends "res://kit/boss.gd"
## SACI, under the arches of Rio. STORYBOARD
## The body and the face are the kit's shared drawing (art/bosses/saci): the cleverest one in the street, both eyes always
## in sight. The code still draws the dust devils, the blown dust, the leaves, the bottle and every trick of his.
## 0.0-0.9 s  A dust devil full of leaves zigzags in from the right, with the tip of his red cap showing over it.
## 0.9-2.1 s  It stops, its ribbons open and fly off, and he drops out of it onto his one leg.
## Fight      He never walks: every move is a hop. Every trick shows in his body first:
##   kick     coils low, then spins in the air with the leg out (guard, or step away)
##   whirl    a finger turns in the air, then the open hand sends a dust devil off (another lane)
##   cap      winds the cap behind his head; it flies low, turns and comes back to his hand (guard or jump, twice)
##   fake     phase 2: he turns into a devil that splits in two around you; the one with the red tip is him (another lane)
##   smoke    phase 2: dry leaves on the open hand, chest full, he blows a slow cloud of dust and leaves (another lane, and wait)
##   storm    phase 3: holds the cap high; three devils cross in three lanes (the edges of the street, or weave)
##   After a trick there is a pause. That is the moment to hit him.
## Weakness   While the cap flies his head is bare. Hit him then: the cap falls to the floor, he cannot vanish, he hops after
##            it holding his head, and every blow counts double until he wears it again.
## A hit      white flash, he leans away from the blow, a star burst; out of a trick he also freezes.
## Defeat     He falls and lies there; a small bottle hops in, drinks him up, corks itself and hops away.
const CAP := Color("e2322f")
const ROPE := Color("ffd25e")
const DUST := Color("e3b98c")
const DUST_LIT := Color("fff0cf")
const DUST_DARK := Color("8d5a6b")
const LEAF := Color("7cc242")
const CAP_LIVE := 104

func info() -> Dictionary:
	return {"kind": "boss", "title": "Saci", "city": "rio", "seconds": 99, "intro": 126, "outro": 215}

func start() -> void:
	s.boss = {"x": 690.0, "y": 420.0, "half": 36.0, "tall": 165.0, "hp": 344 if s.players == 1 else 660, "z": 0.0}
	s.rest = 40
	s.turn = 0
	s.since = 0
	s.last_pick = ""
	s.from = Vector2(690, 420)
	s.to = Vector2(690, 420)
	s.fake_x = 0.0
	s.hit_at = -100
	s.hit_dir = 1.0
	s.stop = 0
	s.hop = 0
	s.land = [-100, 0.0, 0.0]
	s.lag = 0.0
	s.old_x = 690.0
	s.cap = {"on": "head", "x": 0.0, "y": 0.0, "z": 0.0}
	s.aim = 690.0
	s.away = 1.0

func moves() -> Dictionary:
	return {
		"kick": {"warn": 30, "live": 12, "wide": 170, "deep": 62, "damage": 14, "guard": true, "jump": false},
		"whirl": {"warn": 42, "live": 120, "wide": 88, "deep": 48, "damage": 15, "guard": false, "jump": false},
		"cap": {"warn": 34, "live": CAP_LIVE, "wide": 62, "deep": 42, "damage": 12, "guard": true, "jump": true},
		"fake": {"warn": 46, "live": 62, "wide": 88, "deep": 48, "damage": 16, "guard": false, "jump": false},
		"smoke": {"warn": 40, "live": 130, "wide": 130, "deep": 58, "damage": 11, "guard": false, "jump": false},
		"storm": {"warn": 54, "live": 112, "wide": 84, "deep": 34, "damage": 15, "guard": false, "jump": false},
	}

func poses() -> Array:
	return [["intro", "dust devil comes in, opens, he drops on one leg, tips the cap, blows a smoke ring, 126 ticks"],
		["idle", "stands on one leg, knee giving, arms balancing, cap tip swinging, loop"],
		["hop", "crouch 7 ticks, fly with the leg folded 15, land and squash 4"],
		["kick", "coils low 30 ticks, spins in the air with the leg straight out 12, lands"],
		["whirl", "finger high, stirring, 42 ticks, then sends it off with an open hand"],
		["cap", "cap in hand, wound far behind 34 ticks, throws, then both hands over the hair until it returns, 104"],
		["bare", "panic: hops after the cap on the floor, hands on the head"], ["wear", "scoops the cap up and pulls it down hard, 18 ticks"],
		["smoke", "chest swells, cheeks round, ember bright 40 ticks, blows leaning forward"],
		["vanish", "spins thin inside the ribbons, 18 ticks; the same backwards to come out"],
		["fake", "only the red tip shows over one of two devils"], ["dizzy", "thrown out of the devil, sits swaying, 80 ticks"],
		["storm", "cap spinning on a finger high over the head, 54 ticks"], ["taunt", "thumb on the nose, fingers waving, shoulders laughing"],
		["phase", "stamps, laughs with the head back, leaves burst out"], ["hurt", "leans away from the blow, 7 ticks"],
		["defeat", "cap flies off, sits with crossed arms, stretches into the bottle; cork; the bottle hops away, 215 ticks"]]

# ---------------------------------------------------------------- behaviour

func boss_tick() -> void:
	var b: Dictionary = s.boss
	if s.t == intro_ticks():
		play("laugh")
	if s.stop > 0:                 # a short freeze on a hit, only when no attack is running
		s.stop -= 1
		if s.strikes.is_empty():
			b.t -= 1
			return
	s.lag = lerpf(s.lag, clampf((b.x - s.old_x) * b.dir, -9.0, 9.0), 0.16)
	s.old_x = b.x
	var h := nearest_hero()
	_steer()
	match b.st:
		"idle":
			_hop(h.x - b.dir * 128.0, h.y)
			if s.hop == 0:
				b.dir = 1 if h.x > b.x else -1
				if b.t >= s.rest:
					_choose(h)
		"kick":
			b.z = 34.0 * Kit.swell(Kit.span(b.t, 24, 48))
			if b.t == 30:
				play("whoosh")
			if b.t >= 30 and b.t < 42:
				b.x = clampf(b.x + b.dir * 5.0, 50.0, 910.0)
			if b.t == 48:
				_landed()
			if b.t >= 58:
				_taunt()
		"whirl":
			if b.t == 10 or b.t == 42:
				play("wind")
			if b.t >= 66:
				_taunt()
		"smoke":
			if b.t == 40:
				play("puff")
			if b.t >= 72:
				_taunt()
		"cap":
			if b.t == 34:
				play("cap")
				s.cap.on = "fly"
			if b.t >= 34 + CAP_LIVE:
				s.cap.on = "head"
				play("catch")
				_taunt()
		"bare":
			_hop(s.cap.x, s.cap.y)
			if s.hop == 0:
				b.dir = 1 if s.cap.x > b.x else -1
				if absf(b.x - s.cap.x) < 22.0 and b.t >= 80 or b.t >= 210:
					go("wear")
		"wear":
			if b.t == 9:
				s.cap.on = "head"
				play("catch")
			if b.t >= 22:
				_vanish(h)
		"vanish":
			if b.t == 2:
				play("wind")
			if b.t >= 18:
				go("ride")
		"ride":
			var u := Kit.ease_io(Kit.span(b.t, 0, 28))
			var way: Vector2 = s.from.lerp(s.to, u)
			b.x = way.x
			b.y = clampf(way.y + 26.0 * sin(u * TAU), 366.0, 476.0)
			if b.t >= 28:
				b.dir = 1 if h.x > b.x else -1
				go("pop")
		"pop":
			if b.t == 12:
				_landed()
			if b.t >= 20:
				_rest()
		"fake":
			if b.t == 2:
				play("wind")
			if b.t == 20:
				var left := clampf(h.x - 290.0, 70.0, 890.0)
				var right := clampf(h.x + 290.0, 70.0, 890.0)
				var side := rand_int(0, 1)
				b.x = left if side == 0 else right
				s.fake_x = right if side == 0 else left
				b.y = h.y
				b.dir = 1 if side == 0 else -1
				strike("fake", b.x, b.y, b.dir * 8.6)
				play("laugh")
			if b.t == 66:
				play("wind")
			if b.t > 66:
				b.x = clampf(b.x + b.dir * 8.6, 60.0, 900.0)
				s.fake_x -= b.dir * 8.6
			if b.t >= 128:
				b.dir = 1 if h.x > b.x else -1
				go("pop")
		"dizzy":
			if b.t >= 80:
				_rest()
		"storm":
			if b.t == 6 or b.t == 54:
				play("wind")
			if b.t >= 120:
				_taunt()
		"taunt":
			if b.t == 4:
				play("laugh")
			if b.t >= [52, 44, 34][s.phase - 1]:
				_rest()
		"phase":
			if b.t == 8 or b.t == 24:
				_landed()
			if b.t >= 58:
				_vanish(h)

## Whirlwinds wander, and the cap slows, turns and comes home.
func _steer() -> void:
	for k in s.strikes:
		var live: int = k.t - int(table()[k.name].warn)
		if live < 0:
			continue
		if k.name == "whirl":
			k.vy = 0.8 * sin(live * 0.07)
		elif k.name == "cap":
			k.vx = s.boss.dir * 13.0 * (1.0 - 2.0 * (live + 0.5) / CAP_LIVE)
			s.cap.x = k.x
			s.cap.y = k.y
			s.cap.z = 58.0

func _landed() -> void:
	s.land = [s.t, s.boss.x, s.boss.y]
	play("hop")

## One hop at a time; each phase has its own rhythm: easy, then quick and short, then long and high.
func _hop(x: float, y: float) -> void:
	var b: Dictionary = s.boss
	var scared: bool = b.st == "bare"
	var air: int = 11 if scared else [15, 10, 20][s.phase - 1]
	if s.hop == 0 and not scared and absf(x - b.x) < 16.0 and absf(y - b.y) < 9.0 and s.t % 60 > 8:
		return
	s.hop += 1
	if s.hop > 7 and s.hop <= 7 + air:
		b.z = [30.0, 20.0, 54.0][s.phase - 1] * Kit.swell(Kit.span(s.hop, 7, 7 + air))
		b.x = clampf(move_toward(b.x, x, 3.4 if scared else 4.6), 60.0, 900.0)
		b.y = clampf(move_toward(b.y, y, 2.4), 366.0, 476.0)
	if s.hop == 7 + air:
		b.z = 0.0
		_landed()
	if s.hop >= 12 + air:
		s.hop = 0

func _rest() -> void:
	s.boss.z = 0.0
	s.hop = 0
	s.rest = [42, 30, 30][s.phase - 1]
	go("idle")

func _taunt() -> void:
	s.boss.z = 0.0
	go("taunt")

func _vanish(h: Dictionary) -> void:
	s.since = 0
	s.hop = 0
	s.boss.z = 0.0
	s.from = Vector2(s.boss.x, s.boss.y)
	s.to = Vector2(rand_int(620, 830) if h.x < 480.0 else rand_int(130, 340), rand_int(380, 462))
	go("vanish")

func _choose(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	s.since += 1
	if s.since > 3:
		_vanish(h)
		return
	s.turn += 1
	var list: Array = [["cap", "kick", "whirl", "kick"], ["fake", "cap", "smoke", "kick", "whirl"], ["storm", "cap", "fake", "kick", "smoke"]][s.phase - 1]
	var pick: String = list[(s.turn + rand_int(0, 1)) % list.size()]
	if pick == "kick" and absf(h.x - b.x) > 230.0:
		pick = "cap"
	if pick == s.last_pick:
		pick = list[(list.find(pick) + 1) % list.size()]
	s.last_pick = pick
	go(pick)
	b.z = 0.0
	match pick:
		"kick":
			strike("kick", b.x + b.dir * 70.0, b.y, b.dir * 5.0)
		"whirl":
			strike("whirl", clampf(b.x + b.dir * 84.0, 40.0, 920.0), b.y, b.dir * 6.0)
		"cap":
			strike("cap", b.x + b.dir * 50.0, b.y, b.dir * 13.0)
		"smoke":
			strike("smoke", b.x + b.dir * 96.0, b.y, b.dir * 3.0)
		"storm":
			var side := 1.0 if rand_int(0, 1) == 0 else -1.0
			for i in 3:
				var way := side if i != 1 else -side
				strike("storm", 480.0 - way * [340.0, 430.0, 340.0][i], [389.0, 421.0, 453.0][i], way * [7.4, 6.4, 7.4][i])

func boss_hurt(_kind: String, damage: int, hero: Dictionary) -> int:
	var b: Dictionary = s.boss
	if b.st in ["vanish", "ride", "phase"] or b.st == "fake" and (b.t < 20 or b.t > 66):
		return 0
	s.hit_at = s.t
	s.hit_dir = 1.0 if b.x >= hero.x else -1.0
	s.stop = 4
	var real := damage
	if b.st == "fake":               # you found him: he is thrown out
		s.strikes = s.strikes.filter(func(k): return k.name != "fake")
		go("dizzy")
		play("crack")
	elif s.cap.on != "head":
		real = damage * 2
		if b.st == "cap":
			s.strikes = s.strikes.filter(func(k): return k.name != "cap")
			s.cap = {"on": "floor", "x": clampf(s.cap.x, 70.0, 890.0), "y": s.cap.y, "z": 0.0}
			s.hop = 0
			go("bare")
			play("crack")
	if b.hp <= real:
		s.cap = {"on": "head", "x": b.x, "y": b.y, "z": 0.0}
		play("bottle")
		# the last blow knocks him clear of the heroes and the edges, so the sulk and the bottle are seen
		var aim := clampf(b.x + 150.0 * s.hit_dir, 190.0, 770.0)
		for h in s.heroes:
			var hx: float = h.x
			if absf(hx - aim) < 140.0:
				aim = hx + (140.0 if aim >= hx else -140.0)
				if aim < 170.0 or aim > 790.0:
					aim = hx + (-140.0 if aim > hx else 140.0)
		s.aim = clampf(aim, 150.0, 810.0)
		var mean := 0.0
		for h in s.heroes:
			mean += float(h.x) / s.heroes.size()
		s.away = 1.0 if s.aim >= mean else -1.0       # the bottle comes and goes on the side away from the heroes
	return real

func phase_changed(_phase: int) -> void:
	s.strikes.clear()
	s.cap.on = "head"
	s.boss.z = 0.0
	s.hop = 0
	s.turn = 1 if s.phase == 2 else 2
	go("phase")
	play("roar")

func bot_goal(_p: int) -> Dictionary:
	return {"x": s.boss.x, "y": s.boss.y, "attack": not s.boss.st in ["vanish", "ride", "fake", "phase"]}

func make_sounds() -> Dictionary:
	var ha := Synth.tone(620, 430, 0.1, 0.3, "triangle", 0.01)
	var hop := Synth.mix([Synth.tone(210, 80, 0.1, 0.35), Synth.hiss(0.07, 0.2, 0.5)])
	var clink := Synth.mix([Synth.tone(1900, 1850, 0.12, 0.16), Synth.tone(2850, 2800, 0.08, 0.08)])
	# the whole defeat in one sound: the cap goes, the bottle hops in, drinks, corks, hops away
	var end := Synth.after(Synth.tone(900, 200, 0.4, 0.35, "triangle"), clink, 1.0)
	end = Synth.after(end, clink, 1.25)
	end = Synth.after(end, Synth.mix([Synth.tone(180, 1500, 0.6, 0.35, "triangle", 0.2), Synth.hiss(0.6, 0.3, 0.6)]), 1.75)
	end = Synth.after(end, Synth.tone(300, 900, 0.09, 0.6), 2.25)
	for i in 3:
		end = Synth.after(end, clink, 2.72 + i * 0.3)
	return {
		"hop": hop,
		"laugh": Synth.after(ha, Synth.after(ha, Synth.after(Synth.tone(700, 480, 0.1, 0.3, "triangle", 0.01), Synth.tone(560, 300, 0.22, 0.3, "triangle", 0.01), 0.12), 0.12), 0.12),
		"whoosh": Synth.mix([Synth.hiss(0.24, 0.4, 0.6), Synth.tone(260, 620, 0.16, 0.2)]),
		"wind": Synth.mix([Synth.hiss(0.8, 0.4, 0.88), Synth.tone(240, 420, 0.7, 0.1, "triangle", 0.2)]),
		"puff": Synth.hiss(0.6, 0.45, 0.8),
		"cap": Synth.after(Synth.hiss(0.12, 0.35, 0.3), Synth.after(Synth.hiss(0.12, 0.28, 0.3), Synth.hiss(0.12, 0.2, 0.3), 0.13), 0.13),
		"catch": Synth.mix([Synth.tone(300, 520, 0.09, 0.35), Synth.hiss(0.05, 0.3, 0.2)]),
		"crack": Synth.mix([Synth.tone(1100, 160, 0.3, 0.35, "triangle"), Synth.hiss(0.2, 0.4, 0.4)]),
		"roar": Synth.mix([Synth.tone(300, 760, 0.6, 0.28, "saw", 0.1), Synth.hiss(0.8, 0.45, 0.85)]),
		"bottle": end,
	}

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var b: Dictionary = s.boss
	draw_warnings(c)
	if b.st == "fake" and b.t >= 20 and b.t < 66:     # the false one threatens in the same way: only the red tip tells
		c.draw_set_transform(Vector2(s.fake_x, b.y), 0.0, Vector2(44, 24))
		c.draw_circle(Vector2.ZERO, 1.0, Color(1.0, 0.25, 0.2, 0.16))
		c.draw_circle(Vector2.ZERO, (b.t - 20) / 46.0, Color(1.0, 0.25, 0.2, 0.16))
		c.draw_set_transform(Vector2.ZERO)
	var order := [[b.y, 1, b]]
	for h in s.heroes:
		order.append([h.y, 0, h])
	for k in s.strikes:
		order.append([k.y + 1.0, 2, k])
	if s.cap.on == "floor":
		order.append([s.cap.y - 1.0, 3, s.cap])
	order.sort_custom(func(p, q): return p[0] < q[0])
	for one in order:
		match one[1]:
			0:
				Hero.draw(c, one[2], s.t)
			1:
				_boss_all(c, b)
			2:
				_strike(c, one[2])
			3:
				Kit.shadow(c, Vector2(s.cap.x, s.cap.y), 54)
				Kit.Art.boss(c, "saci", "fx_cap_floor", 0, Vector2(s.cap.x, s.cap.y + 2))
	_dust(c, s.t - int(s.land[0]), Vector2(s.land[1], s.land[2]))
	Kit.burst(c, Vector2(b.x - s.hit_dir * 20.0, b.y - b.z - 96.0), s.t - s.hit_at, 46.0 if s.cap.on != "head" else 34.0, ROPE if s.cap.on != "head" else DUST_LIT, s.hit_at)

func _dust(c: CanvasItem, age: float, at: Vector2) -> void:
	if age < 0.0 or age >= 16.0:
		return
	var u := age / 16.0
	for i in 6:
		var side := -1.0 if i % 2 == 0 else 1.0
		var p := at + Vector2(side * (10 + (14 + 9 * i) * Kit.ease_out(u)), 2 - (4 + 3 * i) * u)
		c.draw_circle(p, (4 + 4 * Kit.noise(i)) * (1.0 - u) + 1.0, Color(DUST_LIT if i < 3 else DUST, 0.8 * (1.0 - u)))

## A whirlwind: separate ribbons, each a band that winds part of the way round, the far halves first and darker.
## open: 0 tight, 1 the ribbons have flown apart. tip: how much of a red cap shows over it.
func _devil(c: CanvasItem, at: Vector2, high: float, wide: float, n: int, size: float, open := 0.0, tip := 0.0) -> void:
	if size <= 0.14 or open >= 0.92:
		return
	Kit.shadow(c, at, wide * 0.8 * size)
	var clock: float = s.t
	var rows := 9
	for front in 2:
		if front == 1 and tip > 0.0:
			var top := at + Vector2(_sway(clock, 1.0, n), -high * size - 4)
			c.draw_set_transform(top + Vector2(0, 14 - 20 * tip), sin(clock * 0.3) * 0.12, Vector2.ONE)   # only the tip of his cap shows over it
			Kit.Art.boss(c, "saci", "fx_cap", 0, Vector2.ZERO)
			c.draw_set_transform(Vector2.ZERO)
		for i in rows:
			var u := (i + 0.5) / rows
			var r := (13.0 + (wide * 0.5 - 13.0) * pow(u, 0.75)) * size * (1.0 + 1.3 * open) * (0.86 + 0.28 * Kit.noise(i * 5 + n))
			var mid := at + Vector2(_sway(clock, u, n) * size, -high * u * size * (1.0 + 0.3 * open))
			var turn := clock * (0.34 - 0.13 * u) + i * 2.1 + n
			var from := PI if front == 0 else 0.0           # back half, then front half
			var thick := (7.0 + 9.0 * u) * size * (1.0 - open)
			var a0 := from + 0.5 + 0.5 * sin(turn)
			var a1 := from + PI - 0.5 + 0.5 * sin(turn * 0.7 + 1.0)
			var up := PackedVector2Array()
			var low := PackedVector2Array()
			for j in 9:
				var q := j / 8.0
				var a := lerpf(a0, a1, q)
				var p := mid + Vector2(cos(a) * r, sin(a) * r * 0.27 - (q - 0.5) * 13.0 * size)
				var w := thick * (0.08 + 0.92 * sin(PI * clampf(q, 0.02, 0.98)))
				up.append(p - Vector2(0, w * 0.5))
				low.append(p + Vector2(0, w * 0.5))
			low.reverse()
			var band := up.duplicate()
			band.append_array(low)
			var col := DUST_DARK if front == 0 else (DUST_LIT if i % 3 == 0 else DUST)
			c.draw_colored_polygon(band, Color(col, (0.75 if front == 0 else 0.92) * (1.0 - open)))
			if front == 1:
				c.draw_polyline(low, Color(Kit.INK, 0.75 * (1.0 - open)), 2.0)
	for i in 7:
		var u := fposmod(Kit.noise(i + n) + clock * 0.011, 1.0)
		var a := clock * 0.21 + i * 2.4
		var p := at + Vector2(cos(a) * wide * (0.3 + 0.36 * u) * size * (1.0 + 2.0 * open), -high * u * size + sin(a) * 9)
		_leaf(c, p, a * 1.7, 7.0 * size, LEAF if i % 3 != 0 else Color("e055b8"))
	for i in 5:
		var a := clock * 0.3 + i * TAU / 5.0
		c.draw_circle(at + Vector2(cos(a) * wide * 0.36 * size, sin(a) * 6 - 2), (5 + 4 * Kit.noise(i + n)) * size, Color(DUST_LIT, 0.6 * (1.0 - open)))

func _sway(clock: float, u: float, n: int) -> float:
	return sin(clock * 0.11 + n + u * 3.4) * 13.0 * u

func _leaf(c: CanvasItem, p: Vector2, a: float, r: float, col: Color) -> void:
	var d := Vector2(cos(a), sin(a)) * r
	var o := d.orthogonal() * 0.45
	c.draw_colored_polygon(PackedVector2Array([p - d * 1.35, p + o * 1.7, p + d * 1.35, p - o * 1.7]), Kit.INK)
	c.draw_colored_polygon(PackedVector2Array([p - d, p + o, p + d, p - o]), col)

func _strike(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table()[k.name]
	var live: float = k.t - m.warn
	var at := Vector2(k.x, k.y)
	var out: float = Kit.ease_io(Kit.span(live, m.live - 14, m.live))
	match k.name:
		"whirl":
			_devil(c, at, 158, 104, k.id, Kit.ease_io(Kit.span(k.t, 4, 40)) * (1.0 + 0.08 * Kit.swell(Kit.span(live, 0, 12))), out)
		"storm":
			_devil(c, at, 176, 100, k.id * 3, Kit.ease_io(Kit.span(k.t, 2, 46)), out)
		"cap":
			if live > 0.0:
				Kit.shadow(c, at, 56, 58)
				for i in 3:
					var a: float = s.t * 0.7 - i * 0.9
					c.draw_arc(at + Vector2(-k.vx * i * 1.2, -58), 30 - i * 4, a, a + 1.9, 10, Color(DUST_LIT, 0.55 - 0.15 * i), 4)
				c.draw_set_transform(at + Vector2(0, -58), s.t * 0.55, Vector2.ONE * 1.05)
				Kit.Art.boss(c, "saci", "fx_cap", 0, Vector2.ZERO)
				c.draw_set_transform(Vector2.ZERO)
		"smoke":
			if live > 0.0:
				_cloud(c, at, Kit.ease_out(Kit.span(live, 0, 22)), out, k.id)

## Dust and dry leaves blown from his open hand: the old cloud's place, size and ticks.
func _cloud(c: CanvasItem, at: Vector2, grown: float, gone: float, n: int) -> void:
	Kit.shadow(c, at, 124 * grown * (1.0 - gone))
	var a := 0.9 * (1.0 - gone)
	var lobes := []
	for i in 10:
		var u := i / 10.0
		var p := at + Vector2(sin(i * 2.4 + s.t * 0.03) * 44 * grown, -14 - 112 * u * grown + sin(s.t * 0.06 + i) * 5)
		lobes.append([p, (20 + 15 * Kit.noise(i + n)) * grown * (1.0 + 0.5 * gone)])
	for tone in 4:
		for l in lobes:
			var p: Vector2 = l[0]
			var r: float = l[1]
			if tone == 0:
				c.draw_circle(p, r + 3, Color(Kit.INK, a * 0.8))
			elif tone == 1:
				c.draw_circle(p, r, Color(DUST_DARK, a))
			elif tone == 2:
				c.draw_circle(p + Vector2(-3, -5), r * 0.78, Color(DUST, a))
			else:
				c.draw_circle(p + Vector2(-6, -10), r * 0.36, Color(DUST_LIT, a))
	for i in 12:                                             # dry leaves turning in the dust
		var u: float = fposmod(Kit.noise(i + n) + s.t * 0.013, 1.0)
		var ang: float = s.t * 0.17 + i * 2.1
		var p := at + Vector2(cos(ang) * 58 * grown, -10 - 120 * u * grown + sin(ang) * 10)
		_leaf(c, p, ang * 1.6, 7.0 * grown, Color(Color("c98a4b") if i % 3 == 0 else Color("a8743a") if i % 3 == 1 else Color("8fae4a"), minf(1.0, a * 1.2)))

func _boss_all(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var at := Vector2(b.x, b.y)
	match b.st:
		"intro":
			var u := Kit.ease_io(Kit.span(s.t, 0, 54))
			var p := at + Vector2(330.0 * (1.0 - u), sin(u * TAU * 1.5) * 34.0 * (1.0 - u))
			if s.t >= 60:
				_saci(c, b, 1.0)
			_devil(c, p, 180, 124, 5, 1.0, Kit.ease_io(Kit.span(s.t, 54, 78)), 1.0 - Kit.span(s.t, 54, 60))
		"vanish":
			var u := Kit.ease_io(Kit.span(t, 0, 16))
			_saci(c, b, 1.0 - u)
			_devil(c, at, 170, 112, 5, u, 0.0, Kit.span(u, 0.9, 1.0))     # never two caps: the tip shows once he is gone
		"ride":
			_devil(c, at, 170, 112 - 26 * Kit.swell(t / 28.0), 5, 1.0, 0.0, 1.0)
		"pop":
			_saci(c, b, Kit.ease_out(Kit.span(t, 0, 10)))
			_devil(c, at, 170, 112, 5, 1.0, Kit.ease_out(Kit.span(t, 0, 18)))
		"fake":
			if t < 20:
				var u := Kit.ease_io(Kit.span(t, 0, 16))
				_saci(c, b, 1.0 - u)
				_devil(c, at, 170, 112, 5, u * (1.0 - 0.7 * Kit.ease_in(Kit.span(t, 15, 20))))
			else:
				var u := Kit.overshoot(Kit.span(t, 20, 36))
				var peek := Kit.ease_io(Kit.span(t, 28, 40)) * (0.8 + 0.2 * sin(t * 0.4))
				var spent := Kit.ease_io(Kit.span(t, 76, 98))
				_devil(c, Vector2(s.fake_x, b.y - 1), 170, 112, 9, u, spent)
				_devil(c, at, 170, 112, 5, u, 0.0, peek)
		"defeat":
			_defeat(c, b)
		_:
			_saci(c, b, 1.0)

## Plays a drawing faster or slower up to the end of the warning, so that its blow lands on the first dangerous tick.
func _beat(t: int, hit: int, warn: int) -> int:
	return hit * t / warn if t < warn else hit + t - warn

## Which drawing paints him now: [move, tick, slide forward]. The state decides everything; the drawing only follows it,
## and everything about the cap agrees with s.cap.
func _frame(b: Dictionary) -> Array:
	var t: int = b.t
	match b.st:
		"idle":
			return _hop_frame(false)
		"bare":
			if t < 7:
				return ["bare_hit", t, 0.0]
			if absf(b.x - s.cap.x) < 22.0 and s.hop == 0:
				return ["bare_look", 0, 0.0]                         # he waits by the cap
			var n: int = s.hop
			return ["bare_hop", n - 7 if n >= 7 else n + 17, 0.0]
		"wear":
			return ["bare_reach", t, 0.0] if t < 9 else ["cap_throw", 86 + t - 9, 0.0]
		"kick":                                                      # the drawing jumps 55 px by itself; the rule moves him, so the drawing's own step comes out
			var k := _beat(t, 42, 30)
			return ["spin_kick", k, -54.0 * Kit.ease_io(Kit.span(k, 38, 56))]
		"cap":
			var back: int = 34 + CAP_LIVE
			if t < 50:
				return ["cap_throw", t, 0.0]
			return ["cap_throw", 50 if t < back - 36 else 50 + t - (back - 36), 0.0]
		"whirl":
			return ["send_whirl", t, 0.0]
		"smoke":
			return ["blow", t, 0.0]
		"storm":
			return ["storm", t, 0.0]
		"taunt":
			if s.last_pick == "cap" and t < 29:                      # the cap caught on 86 goes back on the head
				return ["cap_throw", 86 + t, 0.0]
			return ["idle", s.t, 0.0]
		"dizzy":
			return ["dizzy", t, 0.0]
		"phase":                                                     # the hurt ends 22 px behind: it slides home
			return ["hurt", t, 22.0 * Kit.ease_io(Kit.span(t, 14, 26))] if t < 35 else ["idle", s.t, 0.0]
	return ["idle", s.t, 0.0]

## One hop of his: crouch 7 ticks, fly, land, then stand. The jump is inside the drawing, the rule only moves x.
func _hop_frame(scared: bool) -> Array:
	var n: int = s.hop
	if n == 0:
		return ["idle", s.t, 0.0]
	var air: int = 11 if scared else [15, 10, 20][s.phase - 1]
	if n <= 7:
		return ["hop", 31 + n, 0.0]
	if n <= 7 + air:
		return ["hop", (n - 8) * 17 / air, 0.0]
	return ["hop", mini(17 + n - 7 - air, 22), 0.0]

## One shared drawing at a point of the floor, squashed to the width of the turn, the white flash of a hit as a tint.
func _art(c: CanvasItem, move: String, tick: int, at: Vector2, face: float, tint: Color, ang := 0.0, size := Vector2.ONE) -> void:
	c.draw_set_transform(at, ang, Vector2(absf(face) * size.x, size.y))
	Kit.Art.boss(c, "saci", move, tick, Vector2.ZERO, 1 if face > 0.0 else -1, tint)
	c.draw_set_transform(Vector2.ZERO)

## body: 1 solid, 0 spun thin into the wind.
func _saci(c: CanvasItem, b: Dictionary, body: float) -> void:
	if body <= 0.04:
		return
	var t: float = b.t
	var f := _frame(b)
	var z := 0.0
	if b.st == "intro":                                          # he drops out of the devil
		f = ["idle", s.t, 0.0]
		z = 74.0 * (1.0 - Kit.ease_in(Kit.span(s.t, 58, 74)))
	var face: float = b.dir
	if body < 1.0:
		face = cos(s.t * 0.9) * (0.35 + 0.65 * body)              # he spins thin into the wind
	if absf(face) < 0.5:                                         # never thinner than half: the side changes in the middle
		face = 0.5 if face >= 0.0 else -0.5
	var side := 1.0 if face > 0.0 else -1.0
	var recoil: float = 0.0
	if b.flash > 0:
		recoil = 5.0 * b.flash / 7.0 * s.hit_dir                   # he leans away from the blow
	Kit.shadow(c, Vector2(b.x, b.y), 64 * body, z)
	var at := Vector2(b.x + side * float(f[2]) + recoil, b.y - z)
	var tint := Color(3, 3, 3) if b.flash > 3 else Color(1, 1, 1, body)
	_art(c, f[0], f[1], at, face, tint)
	if b.st == "phase":
		for i in 14:
			var a := i * TAU / 14.0 + Kit.noise(i)
			var u := Kit.ease_out(Kit.span(t, 6, 50))
			if u > 0.0 and u < 1.0:
				_leaf(c, Vector2(b.x, b.y - 100) + Vector2(cos(a) * 150, sin(a) * 90 + 40 * u) * u, a + t * 0.2, 10 * (1.0 - u * 0.6), LEAF if i % 3 else CAP)
	if b.st == "dizzy" and t < 70:
		for i in 3:
			var a := t * 0.13 + i * TAU / 3.0
			_leaf(c, Vector2(b.x + b.dir * 12 + cos(a) * 36, b.y - 204 + sin(a) * 9), a, 6, ROPE)
	if s.cap.on != "head" and (b.st == "bare" or b.st == "cap" and t > 40):
		for i in 3:                                              # drops of worry over the bare head
			var u := fposmod(t * 0.045 + i / 3.0, 1.0)
			var from := Vector2(b.x + (i - 1) * 22, b.y - 214)
			var p := from + Vector2((i - 1) * 20 * u, -18 * u + 30 * u * u)
			Kit.disc(c, p, 4.0 * (1.0 - u * 0.5), Color("9fe3ff"), 1.5)

# ---------------------------------------------------------------- the end: sulk, bottle, gone

func _defeat(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var aim: float = s.aim                   # set by the last blow: clear of the heroes and the edges
	var knock := Kit.ease_out(Kit.span(t, 0, 16))
	var ground := Vector2(lerpf(b.x, aim, knock), b.y)
	var side: float = s.away                               # the bottle comes from the side away from the heroes and leaves by it
	var spot := ground + Vector2(side * 74, 6)
	# he falls, lies there, and is drunk up: the drawing gets smaller with the transform
	var drunk := Kit.ease_in(Kit.span(t, 104, 136))
	if drunk < 0.97:
		var neck := spot + Vector2(0, -58)
		var pull := Kit.ease_io(Kit.span(t, 92, 106)) * 0.16
		var at := ground.lerp(neck, drunk) + Vector2(0, -20 * Kit.swell(drunk))
		Kit.shadow(c, ground - Vector2(b.dir * 40.0 * Kit.span(t, 20, 36), 0), 120 * (1.0 - drunk))
		var tint := Color(3, 3, 3) if t < 5 else Color.WHITE
		_art(c, "fall", int(t), at, b.dir * (1.0 - drunk) * (1.0 - pull), tint, (pull * side + drunk * side * 1.5) + sin(t * 1.4) * pull * 0.2,
			Vector2(1.0, (1.0 - drunk) * (1.0 + pull + 0.7 * Kit.swell(drunk))))
		if t > 92:
			for i in 9:                                     # the air runs into the neck
				var u := fposmod(t * 0.05 + i / 9.0, 1.0)
				var a := i * 2.4 + u * 4.0
				var p := neck.lerp(ground + Vector2(cos(a) * 70, -60 + sin(a) * 60), 1.0 - u)
				c.draw_line(p, p.lerp(neck, 0.22), Color(DUST_LIT, 0.9 * u), 2 + 4 * (1.0 - u))
	if t < 46:
		return
	# the bottle: three hops in, a gulp, the cork, and hops away with two eyes inside
	var x := spot.x
	var lift := 0.0
	var fat := 0.0
	if t < 88:
		var u := (t - 46) / 14.0
		x += side * 60.0 * (3.0 - minf(floorf(u) + Kit.ease_io(fposmod(u, 1.0)), 3.0))
		lift = 30.0 * Kit.swell(fposmod(u, 1.0))
		fat = 0.18 * (1.0 - Kit.span(fposmod(u, 1.0), 0.0, 0.2))
	elif t < 164:
		fat = 0.1 * sin(t * 0.9) * Kit.span(t, 104, 116) * (1.0 - Kit.span(t, 134, 138)) + 0.3 * Kit.swell(Kit.span(t, 134, 146))
	else:
		var u := (t - 164) / 17.0
		x += side * 92.0 * (floorf(u) + Kit.ease_io(fposmod(u, 1.0)))
		lift = 44.0 * Kit.swell(fposmod(u, 1.0))
		fat = 0.22 * (1.0 - Kit.span(fposmod(u, 1.0), 0.0, 0.2))
	Kit.shadow(c, Vector2(x, spot.y), 48, lift)
	c.draw_set_transform(Vector2(x, spot.y - lift), side * 0.12 * sin(lift * 0.05), Vector2(1.0 + fat, 1.0 - fat))
	var glass := PackedVector2Array([Vector2(-19, 0), Vector2(-23, -5), Vector2(-23, -28), Vector2(-17, -38), Vector2(-8, -43), Vector2(-7, -56),
		Vector2(-10, -58), Vector2(-10, -62), Vector2(10, -62), Vector2(10, -58), Vector2(7, -56), Vector2(8, -43), Vector2(17, -38), Vector2(23, -28), Vector2(23, -5), Vector2(19, 0)])
	Kit.shape(c, glass, Color("3fae8c"), 3.5)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-15, -4), Vector2(-18, -8), Vector2(-18, -26), Vector2(-12, -34), Vector2(12, -34), Vector2(18, -26), Vector2(18, -8), Vector2(15, -4)]), Color("1f6a63"))
	if t > 132:
		for i in 5:
			var a := t * 0.35 + i * TAU / 5.0
			c.draw_circle(Vector2(cos(a) * 11, -18 + sin(a) * 8), 4.5, Color(DUST, 0.7))
		for i in 2:
			var e := Vector2(-6 + i * 12, -20)
			c.draw_circle(e, 5.0, Color("fff6e0"))
			c.draw_circle(e + Vector2(side * 1.6, 0.5), 2.3, Kit.INK)
			c.draw_line(e + Vector2(-5, -8 + i * 5), e + Vector2(5, -3 - i * 5), Kit.INK, 3)
	c.draw_line(Vector2(-14, -28), Vector2(-14, -11), Color("d6fff0"), 4)
	c.draw_line(Vector2(-3, -53), Vector2(-3, -45), Color("d6fff0"), 3)
	var cork := Kit.ease_in(Kit.span(t, 124, 138))
	if t > 122:
		Kit.shape(c, PackedVector2Array([Vector2(-6, -56), Vector2(-8, -72), Vector2(8, -72), Vector2(6, -56)]) if cork >= 1.0 else
			PackedVector2Array([Vector2(-6, -56 - 90 * (1.0 - cork)), Vector2(-8, -72 - 90 * (1.0 - cork)), Vector2(8, -72 - 90 * (1.0 - cork)), Vector2(6, -56 - 90 * (1.0 - cork))]), Color("c98a4b"), 3)
	c.draw_set_transform(Vector2.ZERO)
	Kit.burst(c, Vector2(x, spot.y - 62), t - 138, 30, ROPE, 3)
