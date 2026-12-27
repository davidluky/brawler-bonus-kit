extends "res://kit/piece.gd"
## THE CASTLE AND THE TIDE. A proud sand castle on the beach of Fortaleza, much too close to the water. The tide comes in
## from both ends of the beach. Between two waves there is time to build; when a wave comes, somebody stands in front of it.
##
## Storyboard
##  0-1 s     five bucket towers on a mound, a low wall between them, shells pressed into the sand. The sea laps at both
##            ends of the beach. The fighter stands beside the castle.
##  a kick    facing the castle, a kick throws a clump of wet sand in an arc onto the tower that needs it most on that side.
##            The clump lands, the tower squashes, grows by one bucket ring and settles. The middle tower, when it is full,
##            gets its flag: a star burst and a little drum roll.
##  a wave    about two seconds before, at one end of the beach a green wall of water rises: how high it rises says how big
##            the wave is, where it rises says which side. Then it rolls in over the sand, faster and faster.
##            A fighter who holds guard between the water and the castle takes it: the stage stops for 4 ticks, the wave
##            breaks on his arms in a white burst, the water stops at his feet and only spray reaches the castle, which
##            darkens. Without him, the wave reaches the castle: the towers on that side do not jump from whole to broken,
##            the wet sand slides down slowly from the top, with grains running off. Then the water goes back over the sand
##            and leaves it dark. Anyone standing in its path without guard is knocked back.
##  between   a beach ball flies in from the side towards a tower: punch it back before it hits. A gull lands on a tower and
##            leaves when a fighter comes near; a crab crosses the far sand. Nothing alive can be hit.
##  steps     1 (0-13 s): small waves, always from the left, much time. 2 (13-22 s): waves from both sides at once, and one
##            of them is false: its crest crumbles white while it rises, and it dies on the sand before it arrives.
##            3 (22-26 s): the sea draws back very far, the music stops, the gull flies off, a rumble; one large wave.
##  score     at the end of every real wave: 50 for each tower that still stands, 20 more if this wave did not touch it,
##            150 for the flag. The large wave counts double. Two players: one builds while the other holds, and the large
##            wave needs both, one beside the other.
##  funny     after a wave breaks on him the fighter wears seaweed on his head, and a small fish looks out of his trousers.
##  25.5 s    the large wave covers everything, the picture is only foam for a moment, then the water goes away: what was
##            saved still stands, and a crab climbs to the highest window and waves its claw. Everybody cheers.
const PLAY := 26 * 60
const ENDING := 170
const CX := 480.0
const CY := 432.0
const CL := 344.0                 # the castle's edges on the floor
const CR := 616.0
const DEPTH := 22.0               # half the depth of the castle
const TX := [376.0, 428.0, 480.0, 532.0, 584.0]
const TMAX := [92.0, 108.0, 136.0, 108.0, 92.0]
const TSTART := [52.0, 60.0, 70.0, 60.0, 52.0]
const STAND := 44.0               # a tower lower than this does not count
const CLUMP := 18.0               # what one kick of sand adds
const EDGE_D := 348.0             # how far a wave travels from the end of the beach to the castle
const WARN := 110
const ROLL := 50
const SIZE_K := [0.0, 1.0, 1.45, 2.7]
const HIT_K := [30.0, 22.0, 15.0, 9.0, 5.0]
const SAND := Color("e7c08a")
const SAND_DARK := Color("b98b5a")
const WET := Color("8f6a48")
const SEA := Color("2aa6a4")
const SEA_DEEP := Color("16707e")
const FOAM := Color("f4fbf6")
const FLAG := Color("e8423b")
const BACK_LIT := [0.0, 0.25, 0.75, 0.45, 1.0, 0.7, 1.25, 1.1, 1.45]   # the light on the back of a wave, from its foot to its crest: three soft bands
const STEP2 := 13 * 60
const STEP3 := 22 * 60 + 20

func info() -> Dictionary:
	return {"kind": "bonus", "title": "The castle and the tide", "city": "fortaleza", "seconds": 26}

func start() -> void:
	s.towers = []
	for i in 5:
		s.towers.append({"x": TX[i], "h": TSTART[i], "target": TSTART[i], "max": TMAX[i], "touched": false, "wet": 0,
			"squash": 0.0, "hit": 0, "flag": 0, "slide": 0})
	s.waves = _plan()
	s.clumps = []
	s.balls = []
	s.bits = []
	s.pops = []
	s.wets = []          # dark patches left by the water: {side, d, t}
	s.hold = 0
	s.shake = 0
	s.foam = -1          # tick the large wave broke
	s.calm = 0.0         # 1 when the sea has drawn back
	s.gull = {"st": "away", "x": -60.0, "z": 200.0, "tower": 2, "t": 0, "next": 200}
	s.crab = {"x": 1000.0, "t": 0, "next": 330}
	s.end = {"tower": -1, "top": 0.0}
	s.ball_at = [430, 670, 900, 1050, 1180]
	s.ball_side = [1, -1, 1, -1, 1]
	s.seaweed = [0, 0]
	s.rung = []          # what has already happened once: see _due
	s.lead = rand_int(0, 1)   # whose turn it is when both reach the ball on the same tick
	s.heroes[0].x = 170.0
	s.heroes[0].y = CY
	s.heroes[0].dir = 1
	if s.players > 1:
		s.heroes[1].x = 790.0
		s.heroes[1].y = CY
		s.heroes[1].dir = -1

func _wave(at: int, side: int, size: int, fake := false) -> Dictionary:
	var warn := WARN if size < 3 else 124
	var roll := ROLL if size < 3 else 62
	return {"at": at, "side": side, "size": size, "fake": fake, "st": "wait", "t": 0, "d": -30.0, "lift": 0.0,
		"warn_at": at - roll - warn, "roll_at": at - roll, "roll": roll, "stop": 0.0, "by": -1, "score_at": -1, "k": 1.0}

func _plan() -> Array:
	var list := []
	list.append(_wave(300, -1, 1))
	list.append(_wave(540, -1, 1))
	list.append(_wave(770, -1, 1))
	var a := 1 if rand_int(0, 1) == 0 else -1
	list.append(_wave(950, a, 2))
	var b := 1 if rand_int(0, 1) == 0 else -1
	list.append(_wave(1090, b, 2))
	list.append(_wave(1090, -b, 2, true))
	var c := 1 if rand_int(0, 1) == 0 else -1
	list.append(_wave(1225, c, 2))
	list.append(_wave(1225, -c, 1, true))
	var big := 1 if rand_int(0, 1) == 0 else -1
	list.append(_wave(PLAY - 30, big, 3))
	for w in list:
		if w.fake:
			w.stop = rand_float(150.0, 200.0)
	return list

# ---------------------------------------------------------------- play

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	s.shake = maxi(s.shake - 1, 0)
	for i in 2:
		s.seaweed[i] = maxi(s.seaweed[i] - 1, 0)
	if s.hold > 0:     # the beach stands still for a moment: that is the weight of a wave on the arms
		s.hold -= 1
		return
	for i in s.players:
		Hero.step(s.heroes[i], inputs[i] if s.t < PLAY else 0)
		_keep_out(s.heroes[i])
	if s.players > 1:
		var a: Dictionary = s.heroes[0]
		var b: Dictionary = s.heroes[1]
		if absf(a.x - b.x) < 40.0 and absf(a.y - b.y) < 18.0:
			var away := 1.6 if a.x <= b.x else -1.6
			a.x = clampf(a.x - away, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
			b.x = clampf(b.x + away, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
	var draw_back := Kit.span(s.t, STEP3, STEP3 + 70)
	s.calm = draw_back * (1.0 - Kit.span(s.t, PLAY - 40, PLAY - 25))
	if _due("rumble", STEP3):
		play("rumble")
	if _due("bell", PLAY):
		play("bell")
	if _due("cheer", PLAY + 40):
		play("cheer")
		for h in s.heroes:
			Hero.cheer(h)
	if _due("crab", PLAY + 8):
		_ending_crab()
	_music()
	_build()
	_clumps()
	_towers()
	_waves()
	_balls()
	_gull()
	_crab()
	_bits()
	for wp in s.wets:
		wp.t += 1
	s.wets = s.wets.filter(func(wp): return wp.t < 260)

## True once, on the first tick that is not frozen from `at` on: a freeze can skip an exact tick.
func _due(what: String, at: int) -> bool:
	if s.t < at or s.rung.has(what):
		return false
	s.rung.append(what)
	return true

func _keep_out(h: Dictionary) -> void:   # the castle is solid
	if h.x > CL - 10.0 and h.x < CR + 10.0 and absf(h.y - CY) < DEPTH + 6.0:
		if h.x < CX:
			h.x = CL - 10.0
		else:
			h.x = CR + 10.0

func _music() -> void:
	if s.t >= STEP3 or s.t >= PLAY:
		return
	var beat: int = s.t % 40
	if beat == 0:
		play("zab")
	elif beat == 20 or beat == 30:
		play("tic")

func _build() -> void:
	for h in s.heroes:
		var b: Dictionary = Hero.blow(h)
		if b.is_empty() or b.kind != "kick" or h.get("dug", -1) == h.swing:
			continue
		var toward := 1 if h.x < CX else -1
		if h.dir != toward or absf(h.y - CY) > 60.0:
			continue
		var gap: float = (CL - h.x) if toward > 0 else (h.x - CR)
		if gap < -12.0 or gap > 290.0:
			continue
		h.dug = h.swing
		var best := -1
		var lo := 99.0
		for i in 5:
			var t: Dictionary = s.towers[i]
			if (toward > 0 and i > 2) or (toward < 0 and i < 2):
				continue
			var need: float = t.target / t.max
			var near: float = absf(TX[i] - h.x) * 0.0004
			if need + near < lo and t.target < t.max:
				lo = need + near
				best = i
		if best < 0:
			best = 2 if s.towers[2].target < TMAX[2] else -1
		var foot := Vector2(h.x + h.dir * 56.0, h.y)
		play("scoop")
		for i in 6:
			_bit(foot.x, h.y + rand_float(-6, 6), rand_float(4, 18), h.dir * rand_float(1, 3), rand_float(1, 4), "sand", rand_float(3, 6), 26)
		if best >= 0:
			s.clumps.append({"x0": foot.x, "y0": h.y, "ti": best, "t": 0, "spin": rand_float(-0.3, 0.3)})

func _clumps() -> void:
	for k in s.clumps:
		k.t += 1
		if k.t == 22:
			var t: Dictionary = s.towers[k.ti]
			t.target = minf(t.target + CLUMP, t.max)
			t.squash = 0.22
			play("pat")
			for i in 7:
				_bit(t.x + rand_float(-12, 12), CY, t.h + rand_float(0, 10), rand_float(-2, 2), rand_float(1, 3.5), "sand", rand_float(3, 5), 30)
			if k.ti == 2 and t.target >= t.max and t.flag == 0:
				t.flag = 1
				play("flag")
				s.pops.append({"x": t.x, "y": CY - t.max - 40.0, "t": 0, "points": 0})
	s.clumps = s.clumps.filter(func(k): return k.t < 22)

func _towers() -> void:
	for i in 5:
		var t: Dictionary = s.towers[i]
		t.squash *= 0.82
		t.hit = maxi(t.hit - 1, 0)
		t.wet = maxi(t.wet - 1, 0)
		if t.h < t.target:
			t.h = minf(t.h + 2.2, t.target)
		elif t.h > t.target:
			t.h = maxf(t.h - 0.65, t.target)   # wet sand slides, slowly, from the top
			t.slide = 8
			if s.t % 5 == i % 5:
				_bit(t.x + rand_float(-16, 16), CY + rand_float(-4, 4), t.h - rand_float(0, 8), rand_float(-1.2, 1.2), rand_float(0, 1), "grain", rand_float(2.5, 4.5), 34)
		t.slide = maxi(t.slide - 1, 0)
		if t.flag > 0:
			t.flag += 1
			if t.target < t.max - 10.0:
				t.flag = 0

func _edge_x(side: int) -> float:
	return 0.0 if side < 0 else Kit.W

func _front(w: Dictionary) -> float:
	return w.d if w.side < 0 else Kit.W - w.d

func _waves() -> void:
	for w in s.waves:
		match w.st:
			"wait":
				if s.t >= w.warn_at:
					w.st = "warn"
					w.t = 0
					for t in s.towers:
						if w.size == 3 or not w.fake:
							t.touched = false
					play("swell")
			"warn":
				w.t += 1
				var full: float = w.roll_at - w.warn_at
				w.lift = Kit.ease_io(Kit.span(w.t, 0, full * 0.8)) * (0.62 if w.fake else 1.0)
				w.d = lerpf(-34.0, 8.0, Kit.span(w.t, 0, full))
				if s.t >= w.roll_at:
					w.st = "roll"
					w.t = 0
					play("roar" if w.size == 3 else "rush")
			"roll":
				w.t += 1
				var u := Kit.span(w.t, 0, w.roll)
				var nd := lerpf(8.0, EDGE_D + 18.0, u * u * 0.45 + u * 0.55)
				if w.fake:
					if nd >= w.stop:
						nd = w.stop
						w.st = "die"
						w.t = 0
						play("fizz")
					w.lift = maxf(0.62 - 0.6 * Kit.span(nd, w.stop - 80.0, w.stop), 0.04)
					w.d = nd
					continue
				var stopped := false
				var guards := []
				for h in s.heroes:
					var hd: float = h.x if w.side < 0 else Kit.W - h.x
					if hd <= w.d or hd > nd:
						continue
					if h.st == "guard" and absf(h.y - CY) < 46.0 and hd >= 170.0:
						guards.append(h)
					elif h.st != "guard":
						_soak(h, w, true)
				if not guards.is_empty():
					var first: Dictionary = guards[0]     # the one nearer to the sea
					for h in guards:
						if (h.x - first.x) * w.side > 0.0:
							first = h
					var fd: float = first.x if w.side < 0 else Kit.W - first.x
					w.d = fd - 22.0
					_break(w, first)
					stopped = true
				if not stopped:
					w.d = nd
					if nd >= EDGE_D:
						_break(w, {})
			"die":
				w.t += 1
				w.lift = maxf(w.lift - 0.01, 0.0)
				if w.t >= 30:
					w.st = "back"
					w.t = 0
			"break":
				w.t += 1
				w.lift = maxf(w.lift - 0.05, 0.0)
				if w.t >= 22:
					w.st = "back"
					w.t = 0
			"back":
				w.t += 1
				w.d = maxf(w.d - (2.0 + w.t * 0.12), -40.0)
				if w.d <= -40.0:
					w.st = "done"
		if w.score_at >= 0 and s.t >= w.score_at:
			w.score_at = -1
			_score(w)

func _soak(h: Dictionary, w: Dictionary, knock: bool) -> void:
	if knock:
		Hero.hurt(h, 0, _edge_x(w.side))   # pushed towards the castle
		play("splash")
	s.seaweed[h.slot] = 420

## The wave breaks: on a fighter who holds guard, or on the castle.
func _break(w: Dictionary, on: Dictionary) -> void:
	w.st = "break"
	w.t = 0
	w.score_at = s.t + 34
	s.wets.append({"side": w.side, "d": w.d + 30.0, "t": 0})
	var k := 1.0
	var holding := []
	if not on.is_empty():
		w.by = on.slot
		s.hold = 4 if w.size < 3 else 6
		s.shake = 6 + 3 * w.size
		play("crash")
		for h in s.heroes:      # everybody who holds it gives way a little and wears the seaweed
			if h == on or (h.st == "guard" and absf(h.y - CY) < 46.0 and absf(h.x - on.x) < 80.0):
				holding.append(h)
		for h in holding:
			s.seaweed[h.slot] = 420
			h.x = clampf(h.x - w.side * 10.0, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
		for i in 14 + 6 * w.size:
			_bit(on.x + w.side * rand_float(4, 30), on.y + rand_float(-30, 30), rand_float(30, 120 + 40 * w.size),
				-w.side * rand_float(0.5, 5.0), rand_float(2, 7), "spray", rand_float(4, 10), 44)
		k = 0.0
		if w.size == 3:   # the large wave: one alone does not hold all of it; two, one beside the other, do
			if holding.size() < 2:
				k = 0.3 if s.players == 1 else 0.55
		for t in s.towers:
			t.wet = 160
	else:
		s.shake = 8 + 3 * w.size
		play("crash")
		for i in 18 + 6 * w.size:
			_bit(_front(w), CY + rand_float(-40, 40), rand_float(20, 120 + 40 * w.size), -w.side * rand_float(0.5, 4.0), rand_float(2, 7), "spray", rand_float(4, 10), 44)
	w.k = k
	if w.size == 3:
		s.foam = s.t
	if k > 0.0:
		for i in 5:
			var n := i if w.side < 0 else 4 - i
			var t: Dictionary = s.towers[i]
			var lose: float = HIT_K[n] * SIZE_K[w.size] * k
			if lose > 0.5:
				t.target = maxf(t.target - lose, 8.0)
				t.touched = true
				t.hit = 6
				t.wet = 200
				if t.flag > 0 and t.target < t.max - 10.0:
					t.flag = 0
				if lose > 4.0:
					play("slump")

func _score(w: Dictionary) -> void:
	var dbl := 2 if w.size == 3 else 1
	var total := 0
	for i in 5:
		var t: Dictionary = s.towers[i]
		var pts := 0
		if t.target >= STAND:
			pts += 50
			if not t.touched:
				pts += 20
		if i == 2 and t.target >= t.max:
			pts += 150
		pts *= dbl
		total += pts
		if pts > 0:
			s.pops.append({"x": t.x, "y": CY - t.target - 26.0, "t": -i * 4, "points": pts})
	if total > 0:
		play("coin")
	var who: int = w.by
	if s.players == 1:
		s.score[0] += total
	elif who >= 0:      # the one who held it and the one who built share the castle: split it
		s.score[0] += total / 2
		s.score[1] += total - total / 2
	else:
		s.score[0] += total / 2
		s.score[1] += total - total / 2

func _balls() -> void:
	for i in s.ball_at.size():
		if _due("ball%d" % i, s.ball_at[i]):
			var side: int = s.ball_side[i]
			var ti := rand_int(0, 1) if side < 0 else rand_int(3, 4)
			var x0 := -20.0 if side < 0 else Kit.W + 20.0
			var tx: float = TX[ti] + side * 14.0
			var top: float = s.towers[ti].h * 0.7 + 14.0
			var fly := 96.0
			var g := 0.11
			s.balls.append({"x": x0, "y": CY + rand_float(-8, 8), "z": 70.0, "vx": (tx - x0) / fly, "vz": (top - 70.0 + 0.5 * g * fly * fly) / fly,
				"g": g, "st": "fly", "t": 0, "ti": ti, "a": 0.0, "hit": 0})
			play("boing")
	for b in s.balls:
		b.t += 1
		b.hit = maxi(b.hit - 1, 0)
		b.x += b.vx
		b.z += b.vz
		b.vz -= b.g
		b.a += b.vx * 0.06
		if b.st == "fly":
			var near := []
			for h in s.heroes:
				if Hero.touches(h, b, b.x, b.y, 22.0, b.z - 18.0, b.z + 18.0) != "":
					near.append(h)
			if not near.is_empty():
				var h: Dictionary = near[0]
				if near.size() > 1:
					h = near[s.lead]
					s.lead = 1 - int(s.lead)
				b.st = "back"
				b.vx = h.dir * 7.5
				b.vz = 5.5
				b.g = 0.16
				b.hit = 6
				s.hold = 3
				play("pok")
				s.score[h.slot] += 30
				s.pops.append({"x": b.x, "y": b.y - b.z - 30.0, "t": 0, "points": 30})
			var t: Dictionary = s.towers[b.ti]
			if b.st == "fly" and absf(b.x - t.x) < 20.0 and b.z < t.h + 10.0:
				b.st = "drop"
				b.vx = -b.vx * 0.3
				b.vz = 2.0
				t.target = maxf(t.target - 20.0, 8.0)
				t.touched = true
				t.hit = 6
				if t.flag > 0 and t.target < t.max - 10.0:
					t.flag = 0
				play("thump")
				for k in 8:
					_bit(t.x, CY, t.h - rand_float(0, 14), rand_float(-2.5, 2.5), rand_float(1, 4), "sand", rand_float(3, 5), 30)
		if b.z < 17.0 and b.vz < 0.0:
			b.z = 17.0
			b.vz = -b.vz * 0.5
			b.vx *= 0.7
			if b.st == "fly":
				b.st = "drop"
	s.balls = s.balls.filter(func(b): return b.t < 220 and b.x > -60.0 and b.x < Kit.W + 60.0)

func _gull() -> void:
	var g: Dictionary = s.gull
	g.t += 1
	var scared: bool = s.t >= STEP3 - 20 or s.t >= PLAY
	for w in s.waves:
		if w.st == "roll" or w.st == "break":
			scared = true
	match g.st:
		"away":
			if s.t >= g.next and not scared:
				g.st = "in"
				g.t = 0
				g.tower = rand_int(0, 4)
				g.x = -60.0 if rand_int(0, 1) == 0 else Kit.W + 60.0
				g.z = 230.0
		"in":
			var t: Dictionary = s.towers[g.tower]
			var tx: float = t.x
			g.x += clampf(tx - g.x, -4.0, 4.0)
			g.z += clampf(t.h + 4.0 - g.z, -2.2, 2.2)
			if absf(g.x - tx) < 2.0 and absf(g.z - t.h - 4.0) < 3.0:
				g.st = "sit"
				g.t = 0
		"sit":
			g.z = s.towers[g.tower].h + 4.0
			for h in s.heroes:
				if absf(h.x - g.x) < 120.0 and absf(h.y - CY) < 70.0:
					scared = true
			if scared or g.t > 300:
				g.st = "off"
				g.t = 0
				play("gull")
		"off":
			g.x += -5.0 if g.x < CX else 5.0
			g.z += 3.0
			if g.z > 300.0:
				g.st = "away"
				g.next = s.t + rand_int(160, 260)

func _crab() -> void:
	var c: Dictionary = s.crab
	if s.t >= c.next and c.x > 990.0 and s.t < STEP3:
		c.x = 985.0
		c.t = 0
	if c.x <= 985.0:
		c.t += 1
		c.x -= 0.9 if s.t < STEP3 else 3.0
		if c.x < -40.0:
			c.x = 1000.0
			c.next = s.t + rand_int(400, 600)

func _ending_crab() -> void:
	var best := -1
	var top := 0.0
	for i in 5:
		if s.towers[i].target >= STAND and s.towers[i].target > top:
			top = s.towers[i].target
			best = i
	if best < 0:   # nothing stands: he climbs the mound
		best = 2
		top = s.towers[2].target
	s.end = {"tower": best, "top": top}

func _bit(x: float, y: float, z: float, vx: float, vz: float, kind: String, size: float, life: int) -> void:
	s.bits.append({"x": x, "y": y, "z": z, "vx": vx, "vz": vz, "kind": kind, "size": size, "life": life, "t": 0})

func _bits() -> void:
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.z += b.vz
		b.vz -= 0.32 if b.kind != "spray" else 0.26
		if b.z < 1.0:
			b.z = 1.0
			b.vz = 0.0
			b.vx *= 0.5
	s.bits = s.bits.filter(func(b): return b.t < b.life)

func finished() -> bool:
	return s.t >= PLAY + ENDING

# ---------------------------------------------------------------- the bot

func _threat(p: int) -> Dictionary:
	var best := {}
	for w in s.waves:
		if w.fake or not (w.st == "warn" or w.st == "roll"):
			continue
		if s.players > 1 and w.size < 3 and w.side != (-1 if p == 0 else 1):
			continue
		if best.is_empty() or w.at < best.at:
			best = w
	return best

func _go(h: Dictionary, x: float, y: float, tol: float) -> int:
	var out := 0
	if absf(x - h.x) > tol:
		out |= Kit.RIGHT if x > h.x else Kit.LEFT
	if absf(y - h.y) > tol:
		out |= Kit.DOWN if y > h.y else Kit.UP
	return out

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	if s.t >= PLAY or h.st in ["hurt", "punch", "kick", "jump", "down", "cheer"]:
		return 0
	var w := _threat(p)
	var soon: bool = not w.is_empty() and w.at - s.t < 95
	var side_home := -1 if p == 0 else 1
	if s.players == 1:
		side_home = -1
		for nw in s.waves:
			if not nw.fake and nw.st == "wait":
				side_home = nw.side
				break
	if not soon:
		for b in s.balls:     # a ball in the air: stand in its way, facing it, and punch it back
			if b.st != "fly" or b.t < 6:
				continue
			var bs := -1 if b.vx > 0.0 else 1
			if s.players > 1 and bs != side_home:
				continue
			var stand_x: float = (CL - 105.0) if bs < 0 else (CR + 105.0)
			var mv := _walk_then(h, stand_x, b.y, bs)
			if mv >= 0:
				return mv
			var ahead: float = (b.x - h.x) * h.dir
			return Kit.PUNCH if ahead < 118.0 and ahead > 15.0 and b.z < 180.0 else 0
	if not w.is_empty():
		var side: int = w.side
		var gx := 300.0 if side < 0 else Kit.W - 300.0
		var gy := CY
		if w.size == 3 and s.players > 1:
			gy = CY - 18.0 if p == 0 else CY + 18.0
		var left: int = w.at - s.t
		var mv2 := _walk_then(h, gx, gy, side)
		if mv2 >= 0 and left > 16:
			return mv2
		return Kit.GUARD if left < 75 else 0
	var full := true
	for i in 5:
		if (side_home < 0 and i <= 2) or (side_home > 0 and i >= 2):
			if s.towers[i].target < TMAX[i]:
				full = false
	if full:
		side_home = -side_home
	var bx := (CL - 125.0) if side_home < 0 else (CR + 125.0)
	var mv3 := _walk_then(h, bx, CY, -side_home)
	if mv3 >= 0:
		return mv3
	return Kit.KICK if (s.t + p * 13) % 32 == 0 else 0

## The input that walks to (x, y), round the castle by its front, and turns to face `face`; -1 once there.
func _walk_then(h: Dictionary, x: float, y: float, face: int) -> int:
	if (h.x - CX) * (x - CX) < 0.0 and absf(h.x - CX) < 185.0:
		if h.y < CY + DEPTH + 18.0:
			return Kit.DOWN | (Kit.RIGHT if x > h.x else Kit.LEFT) if absf(h.x - CX) > 172.0 else Kit.DOWN
		return Kit.RIGHT if x > h.x else Kit.LEFT
	var mv := _go(h, x, y, 5.0)
	if mv != 0:
		return mv
	if h.dir != face:
		return Kit.RIGHT if face > 0 else Kit.LEFT
	return -1

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var jolt: Vector2 = Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * s.shake * 0.5
	c.draw_set_transform(jolt)
	_beach(c)
	for wp in s.wets:
		_wet_patch(c, wp)
	_shore(c)
	for w in s.waves:
		if w.st in ["back", "die"]:
			_water(c, w)
	# far to near
	var order := []
	order.append([CY, "castle"])
	for h in s.heroes:
		order.append([h.y, h])
	for b in s.balls:
		order.append([b.y + 0.5, b])
	order.sort_custom(func(a, b): return a[0] < b[0])
	_far_crab(c)
	for one in order:
		if one[1] is String:
			_castle(c)
		elif one[1].has("slot"):
			Hero.draw(c, one[1], s.t)
			_seaweed(c, one[1])
		else:
			_ball(c, one[1])
	_gull_draw(c)
	for k in s.clumps:
		_clump(c, k)
	for w in s.waves:
		if w.st in ["warn", "roll", "break"]:
			_water(c, w)
	for b in s.bits:
		_bit_draw(c, b)
	_end_crab(c)
	for p in s.pops:
		if p.t < 0:
			continue
		if p.points == 0:
			Kit.burst(c, Vector2(p.x, p.y), p.t, 50.0, Color("ffd84a"), 7)
			continue
		var up := Kit.ease_out(Kit.span(p.t, 0, 14))
		Kit.text(c, str(p.points), Vector2(p.x, p.y - 30.0 * up), 22 if p.points < 200 else 30, Color(1, 1, 0.85, 1.0 - Kit.span(p.t, 36, 50)))
	if s.foam >= 0:
		var a := Kit.span(s.t, s.foam + 6, s.foam + 16) * (1.0 - Kit.span(s.t, s.foam + 40, s.foam + 80))
		if a > 0.0:
			_foam_screen(c, a)
	c.draw_set_transform(Vector2.ZERO)

func _beach(c: CanvasItem) -> void:
	# soft sand over the promenade road, with a ragged top edge and grain
	var top := PackedVector2Array()
	for i in 25:
		var x := -10.0 + i * 41.0
		top.append(Vector2(x, 366.0 + 6.0 * Kit.noise(i + 3) + 3.0 * sin(i * 1.3)))
	var poly := top.duplicate()
	poly.append(Vector2(990, 545))
	poly.append(Vector2(-10, 545))
	c.draw_colored_polygon(poly, SAND)
	c.draw_polyline(top, SAND_DARK, 3.0)
	var band := PackedVector2Array()
	for p in top:
		band.append(p + Vector2(0, 8))
	band.append(Vector2(990, 400))
	band.append(Vector2(-10, 400))
	c.draw_colored_polygon(band, Color(SAND_DARK, 0.18))
	for i in 160:
		var x := Kit.noise(i * 7 + 1) * 960.0
		var y := 372.0 + Kit.noise(i * 7 + 2) * 168.0
		var col := SAND.darkened(0.12) if i % 3 else SAND.lightened(0.18)
		c.draw_circle(Vector2(x, y), 1.2 + Kit.noise(i * 7 + 3) * 1.6, col)
	for i in 7:   # little ripples the last tide drew
		var x := 120.0 + i * 120.0 + 30.0 * Kit.noise(i + 50)
		var y := 452.0 + 26.0 * Kit.noise(i + 60)
		c.draw_arc(Vector2(x, y), 22.0, PI * 1.1, PI * 1.9, 8, SAND_DARK, 2.0)
	for i in 5:   # shells lying about
		var x := 80.0 + i * 190.0 + 40.0 * Kit.noise(i + 80)
		var y := 470.0 + 50.0 * Kit.noise(i + 90)
		Kit.Art.put(c, "beach", "shell", Vector2(x, y), Color.WHITE, 0.5)

func _shore(c: CanvasItem) -> void:
	# the sea laps at both ends of the beach; in step 3 it draws back far
	for side in [-1, 1]:
		var calm: float = s.calm
		var reach: float = (26.0 + 10.0 * sin(s.t * 0.035 + side)) * (1.0 - calm) - 50.0 * calm
		if reach < -10.0:
			continue
		var pts := PackedVector2Array()
		var edge := _edge_x(side)
		for i in 13:
			var y := 360.0 + i * 15.0
			var x: float = edge - side * (reach + 6.0 * sin(i * 0.9 + s.t * 0.05))
			pts.append(Vector2(x, y))
		var poly := pts.duplicate()
		poly.append(Vector2(edge + side * 20.0, 545))
		poly.append(Vector2(edge + side * 20.0, 360))
		c.draw_colored_polygon(poly, Color(SEA, 0.85))
		c.draw_polyline(pts, FOAM, 5.0)
		var wet := PackedVector2Array()
		for p in pts:
			wet.append(p - Vector2(side * 18.0, 0))
		c.draw_polyline(wet, Color(WET, 0.35), 8.0)

func _wet_patch(c: CanvasItem, wp: Dictionary) -> void:
	var a := 0.4 * (1.0 - Kit.span(wp.t, 100, 260))
	var edge := _edge_x(wp.side)
	var pts := PackedVector2Array()
	for i in 13:
		var y := 368.0 + i * 15.0
		var dd: float = wp.d * (0.82 + 0.18 * Kit.noise(i + int(wp.d))) - wp.t * 0.25
		pts.append(Vector2(edge - wp.side * maxf(dd, 0.0), y))
	var poly := pts.duplicate()
	poly.append(Vector2(edge + wp.side * 10.0, 545))
	poly.append(Vector2(edge + wp.side * 10.0, 368))
	c.draw_colored_polygon(poly, Color(WET, a))
	c.draw_polyline(pts, Color(WET.darkened(0.2), a), 3.0)

## A wave: a sheet of water from the end of the beach to its front, and on the front a ridge of curling humps, back to near.
func _water(c: CanvasItem, w: Dictionary) -> void:
	var side: int = w.side
	var edge := _edge_x(side)
	var d: float = w.d
	var lift: float = w.lift
	var tall: float = [0.0, 58.0, 86.0, 160.0][w.size] * lift
	if d < -36.0 and tall < 2.0:
		return
	var fwd := float(-side)       # the way the wave runs: +1 to the right
	var front := PackedVector2Array()
	for i in 14:
		var y := 358.0 + i * 14.0
		var wob := 7.0 * sin(i * 0.8 + s.t * 0.21) + 5.0 * Kit.noise(i + w.at)
		var dd := maxf(d + wob + (y - 358.0) * 0.06, -60.0)
		front.append(Vector2(edge - side * dd, y))
	var sheet := front.duplicate()
	sheet.append(Vector2(edge + side * 90.0, 545))
	sheet.append(Vector2(edge + side * 90.0, 358))
	var sea_col := SEA if w.st != "back" else SEA.lerp(WET, 0.3)
	c.draw_colored_polygon(sheet, Color(sea_col, 0.9))
	for k in 3:   # lighter lines in the water
		var band := PackedVector2Array()
		for p in front:
			band.append(p + Vector2(side * (30.0 + 40.0 * k + 10.0 * sin(s.t * 0.1 + k)), 0))
		c.draw_polyline(band, Color(FOAM, 0.25), 3.0)
	c.draw_polyline(front, FOAM, 6.0)
	if tall < 4.0:
		if w.st == "die" or w.st == "back":
			for i in 10:
				var p: Vector2 = front[i + 2]
				c.draw_circle(p + Vector2(side * 8.0 * Kit.noise(i + s.t / 6), 0), 5.0 + 4.0 * Kit.noise(i + 11), Color(FOAM, 0.8))
		return
	# a long round back that runs out of the picture at the front: one smooth sheet, lit in soft bands
	var crumble: bool = w.fake
	var rows := 9
	var steps := BACK_LIT.size()
	var curves := []          # one curve for each row, from the foot of the back to the foot of the face
	var tints := PackedColorArray()
	for j in steps:
		tints.append(SEA_DEEP.lerp(SEA, BACK_LIT[j]) if BACK_LIT[j] <= 1.0 else SEA.lerp(FOAM, BACK_LIT[j] - 1.0))
	tints.append_array(PackedColorArray([FOAM, FOAM.darkened(0.12), SEA_DEEP.darkened(0.3), SEA_DEEP.darkened(0.1)]))
	for r in rows:
		var u := r / float(rows - 1) * 2.1       # 1 is the near edge of the beach, the rest is below the picture
		var y := lerpf(366.0, 530.0, u)
		var fx: float = edge - side * (d + 4.0 + 12.0 * u + 3.0 * sin(r * 1.3 + s.t * 0.13))
		var hgt := tall * lerpf(0.72, 1.0, minf(u, 1.0)) * (0.97 + 0.03 * sin(r * 1.1 + s.t * 0.09))
		var deep := 70.0 + hgt * 1.15             # how wide the back is
		var crest := fx - fwd * hgt * 0.16
		var line := PackedVector2Array()
		for j in steps:
			var k := j / float(steps - 1)
			line.append(Vector2(crest - fwd * deep * (1.0 - k), y - hgt * pow(sin(k * PI * 0.5), 1.15)))
		line.append(Vector2(fx + fwd * hgt * 0.06, y - hgt * 0.96))
		line.append(Vector2(fx + fwd * hgt * 0.2, y - hgt * 0.72))
		line.append(Vector2(fx + fwd * hgt * 0.07, y - hgt * 0.42))
		line.append(Vector2(fx + fwd * 5.0, y))
		curves.append(line)
	var no_uv := PackedVector2Array()
	for r in rows - 1:
		var a: PackedVector2Array = curves[r]
		var b: PackedVector2Array = curves[r + 1]
		for j in a.size() - 1:
			c.draw_primitive(PackedVector2Array([a[j], a[j + 1], b[j + 1], b[j]]), PackedColorArray([tints[j], tints[j + 1], tints[j + 1], tints[j]]), no_uv)
	c.draw_polyline(curves[0], Kit.INK, 3.0)
	# streaks of foam left behind on the back, thinner the farther they are from the crest
	for k in 3:
		var from: int = steps - 2 - k * 2
		var streak := PackedVector2Array()
		for r in rows:
			var a: PackedVector2Array = curves[r]
			streak.append(a[from].lerp(a[from + 1], 0.5 + 0.4 * sin(r * 0.8 + k * 2.0 + s.t * 0.06)))
		c.draw_polyline(streak, Color(FOAM, 0.55 - 0.16 * k), 5.0 - 1.4 * k)
	# the foam that curls over the top: soft lumps from the crest down to the lip
	var lumps := []
	for r in rows - 1:
		for q in 3:
			var a: PackedVector2Array = curves[r]
			var b: PackedVector2Array = curves[r + 1]
			var m := (q + 0.5 * Kit.noise(r * 5 + q + w.at)) / 3.0
			var top := a[steps - 1].lerp(b[steps - 1], m)
			var lip := a[steps + 1].lerp(b[steps + 1], m)
			var n := Kit.noise(r * 11 + q * 3 + w.at)
			lumps.append([top.lerp(lip, 0.05 + 0.2 * n), 4.0 + tall * (0.055 + 0.03 * n)])
			lumps.append([top.lerp(lip, 0.65 + 0.35 * n) + Vector2(0, 2.0 * sin(s.t * 0.2 + r + q)), 3.0 + tall * (0.03 + 0.035 * n)])
	for l in lumps:
		c.draw_circle(l[0], l[1] + 2.0, Kit.INK)
	for l in lumps:
		c.draw_circle(l[0], l[1], FOAM.darkened(0.1))
	for l in lumps:
		c.draw_circle(l[0] + Vector2(-0.15, -0.25) * l[1], l[1] * 0.75, FOAM)
	if crumble:
		for r in rows - 3:
			for k in 3:
				var a: PackedVector2Array = curves[r]
				var fall := fmod(s.t * 1.2 + k * 17.0 + r * 9.0, tall * 0.7)
				c.draw_circle(a[steps + 1] + Vector2(fwd * 3.0 * Kit.noise(k + r), fall), 4.0 + 3.0 * Kit.noise(k + r * 5), Color(FOAM, 0.95))
	if w.st == "warn":   # far out: a white line on the sea of the picture tells the side too
		var hx := 190.0 if side < 0 else 770.0
		var a := Kit.span(w.t, 0, 30)
		c.draw_line(Vector2(hx - 120, 236), Vector2(hx + 120, 236), Color(FOAM, 0.7 * a), 3.0 + 3.0 * w.size)
		c.draw_line(Vector2(hx - 90, 230), Vector2(hx + 80, 230), Color(SEA_DEEP, 0.5 * a), 3.0)

func _castle(c: CanvasItem) -> void:
	Kit.shadow(c, Vector2(CX, CY + 6.0), 330.0)
	# the mound
	var mound := PackedVector2Array()
	for i in 17:
		var a := PI + PI * i / 16.0
		mound.append(Vector2(CX + cos(a) * 156.0, CY + 4.0 + sin(a) * 24.0))
	mound.append(Vector2(CX + 156.0, CY + 10.0))
	mound.append(Vector2(CX - 156.0, CY + 10.0))
	var wet_all := 0.0
	for t in s.towers:
		wet_all = maxf(wet_all, t.wet / 200.0)
	Kit.shape(c, mound, SAND.lerp(WET, 0.25 * wet_all), 3.0)
	c.draw_line(Vector2(CX - 146, CY + 8), Vector2(CX + 146, CY + 8), SAND_DARK, 3.0)
	# walls between the towers
	for i in 4:
		var a: Dictionary = s.towers[i]
		var b: Dictionary = s.towers[i + 1]
		var wh: float = minf(minf(a.h, b.h) * 0.42, 34.0)
		var x0: float = a.x + 14.0
		var x1: float = b.x - 14.0
		var col := SAND_DARK.lerp(WET, 0.4 * wet_all)
		Kit.box(c, Rect2(x0, CY - 12.0 - wh, x1 - x0, wh), col, 2.5)
		for k in 3:
			var tx := lerpf(x0 + 3.0, x1 - 9.0, k / 2.0)
			c.draw_rect(Rect2(tx, CY - 18.0 - wh, 6, 7), col)
			c.draw_rect(Rect2(tx, CY - 18.0 - wh, 6, 7), Kit.INK, false, 1.5)
	for i in [0, 4, 1, 3, 2]:
		_tower(c, s.towers[i], i)
	# shells pressed into the mound
	for i in 6:
		var x := CX - 128.0 + i * 51.0
		Kit.Art.put(c, "beach", "shell", Vector2(x, CY + 13.0), Color.WHITE, 0.42)

func _tower(c: CanvasItem, t: Dictionary, i: int) -> void:
	var h: float = t.h
	var x: float = t.x
	var base := Vector2(x, CY - 6.0)
	var sq: float = t.squash
	var lean: float = 0.0
	if t.hit > 0:
		lean = sin(t.hit * 1.7) * 0.05
	c.draw_set_transform(base + Vector2(Kit.noise(s.t + i) * t.hit * 0.6, 0), lean, Vector2(1.0 + sq, 1.0 - sq))
	var wet: float = t.wet / 200.0
	var col := SAND.lerp(WET, 0.55 * wet)
	var need: float = 1.0 - t.target / t.max
	var rings := maxi(int(h / 15.0), 1)
	var w0 := 26.0
	var w1 := 20.0
	var top := -h
	var body := PackedVector2Array([Vector2(-w0, 0), Vector2(-w1, top + 6.0), Vector2(w1, top + 6.0), Vector2(w0, 0)])
	Kit.shape(c, body, col, 3.0)
	# shade on the right, light on the left: light from above and from the sun
	c.draw_colored_polygon(PackedVector2Array([Vector2(w0 * 0.45, 0), Vector2(w1 * 0.45, top + 6.0), Vector2(w1 - 1.5, top + 6.0), Vector2(w0 - 1.5, -1)]), col.darkened(0.14))
	c.draw_line(Vector2(-w0 + 5, -3), Vector2(-w1 + 4, top + 9.0), col.lightened(0.22), 3.0)
	for k in rings:   # the rings of the bucket
		var y := -float(k) * 15.0 - 4.0
		if y < top + 8.0:
			break
		var ww := lerpf(w0, w1, -y / maxf(h, 1.0))
		c.draw_line(Vector2(-ww + 2, y), Vector2(ww - 2, y), col.darkened(0.22), 2.0)
	# where it is needed the sand is dark and runs down
	if need > 0.25 or t.slide > 0:
		for k in 3:
			var sx := -10.0 + k * 9.0 + 3.0 * Kit.noise(i * 5 + k)
			var len := (10.0 + 18.0 * Kit.noise(i * 7 + k)) * clampf(need * 1.6, 0.4, 1.0)
			c.draw_line(Vector2(sx, top + 7.0), Vector2(sx + 1.0, top + 7.0 + len), WET, 3.5)
	# the top: battlements when full and proud, a slumped round top when it slid
	var full: float = h / t.max
	if full > 0.75 and t.slide == 0:
		for k in 4:
			var bx := -w1 + 1.0 + k * (2.0 * w1 - 9.0) / 3.0
			Kit.box(c, Rect2(bx, top - 2.0, 7, 9), col, 2.0)
	else:
		var cap := PackedVector2Array()
		for k in 9:
			var a := PI + PI * k / 8.0
			cap.append(Vector2(cos(a) * w1, top + 7.0 + sin(a) * (5.0 + 4.0 * (1.0 - full))))
		Kit.shape(c, cap, col.lerp(WET, 0.35), 2.5)
	if h > 52.0:   # a window
		var wy := top + 26.0
		c.draw_rect(Rect2(-5, wy, 10, 12), Kit.INK)
		c.draw_circle(Vector2(0, wy), 5.0, Kit.INK)
	if t.flag > 0:   # the flag on top of the middle tower
		var up := Kit.overshoot(Kit.span(t.flag, 0, 16))
		var pole_top := Vector2(0, top - 4.0 - 40.0 * up)
		c.draw_line(Vector2(0, top - 2.0), pole_top, Kit.INK, 4.0)
		c.draw_line(Vector2(0, top - 2.0), pole_top, Color("c9a46a"), 2.0)
		var flap := sin(s.t * 0.25) * 5.0
		var fl := PackedVector2Array([pole_top, pole_top + Vector2(30, 7 + flap), pole_top + Vector2(0, 15)])
		Kit.shape(c, fl, FLAG, 2.0)
	if t.hit > 3:
		c.draw_colored_polygon(body, Color(1, 1, 1, 0.55))
	c.draw_set_transform(Vector2.ZERO)

func _clump(c: CanvasItem, k: Dictionary) -> void:
	var t: Dictionary = s.towers[k.ti]
	var u: float = k.t / 22.0
	var x := lerpf(k.x0, t.x, u)
	var y := lerpf(k.y0, CY, u)
	var z := lerpf(18.0, t.h + 8.0, u) + 90.0 * 4.0 * u * (1.0 - u)
	Kit.shadow(c, Vector2(x, y), 24.0, z)
	var p := Vector2(x, y - z)
	c.draw_set_transform(p, k.spin * k.t, Vector2(1.15, 0.9))
	Kit.disc(c, Vector2.ZERO, 10.0, WET.lightened(0.12), 2.5)
	c.draw_circle(Vector2(4, 3), 3.0, WET.darkened(0.2))
	c.draw_set_transform(Vector2.ZERO)

func _ball(c: CanvasItem, b: Dictionary) -> void:
	Kit.shadow(c, Vector2(b.x, b.y), 34.0, b.z - 17.0)
	var p := Vector2(b.x, b.y - b.z + 17.0)
	var tint := Color(3, 3, 3) if b.hit > 3 else Color.WHITE
	c.draw_set_transform(p, b.a, Vector2.ONE)
	Kit.Art.put(c, "beach", "ball", Vector2.ZERO, tint, 1.0)
	c.draw_set_transform(Vector2.ZERO)

func _gull_draw(c: CanvasItem) -> void:
	var g: Dictionary = s.gull
	if g.st == "away":
		return
	var flap := 0.0 if g.st == "sit" else sin(g.t * 0.5) * 0.12
	var p := Vector2(g.x, CY - 6.0 - g.z)
	if g.st != "sit":
		Kit.shadow(c, Vector2(g.x, CY + 30.0), 30.0, g.z)
	var face := 1.0 if (g.st == "off" and g.x > CX) or (g.st == "in" and s.towers[g.tower].x > g.x) else -1.0
	if g.st == "sit":
		face = 1.0 if (s.t / 90) % 2 == 0 else -1.0
	c.draw_set_transform(p, flap, Vector2(face * 0.7, 0.7 + flap))
	Kit.Art.put(c, "beach", "gull", Vector2.ZERO)
	c.draw_set_transform(Vector2.ZERO)

func _far_crab(c: CanvasItem) -> void:
	var cr: Dictionary = s.crab
	if cr.x > 985.0 or s.t >= PLAY:
		return
	var bob := absf(sin(cr.t * 0.3)) * 2.0
	Kit.Art.put(c, "beach", "crab_red", Vector2(cr.x, 372.0 - bob), Color.WHITE, 0.2)

## The small crab of the end, drawn by code so that his claw can wave.
func _end_crab(c: CanvasItem) -> void:
	if s.end.tower < 0 or s.t < PLAY + 60:
		return
	var t: Dictionary = s.towers[s.end.tower]
	var k: float = s.t - PLAY - 60
	var walk := Kit.span(k, 0, 50)
	var climb := Kit.span(k, 50, 80)
	var x := lerpf(Kit.W + 30.0, t.x + 2.0, Kit.ease_out(walk))
	var y := lerpf(CY + 40.0, CY - 6.0, climb)
	var top: float = t.h + 4.0
	if t.h > 52.0:
		top = t.h - 32.0     # he sits in the window
	var z := lerpf(0.0, top, Kit.ease_io(climb))
	var p := Vector2(x, y - z)
	var bob := absf(sin(k * 0.4)) * 2.0 * (1.0 - climb)
	c.draw_set_transform(p + Vector2(0, -bob), 0.0, Vector2.ONE)
	var red := Color("e2533c")
	for side in [-1.0, 1.0]:
		for leg in 3:
			var a := Vector2(side * 8.0, -6.0 + leg * 2.0)
			c.draw_line(a, a + Vector2(side * (9.0 + leg * 2.0), 6.0 + 2.0 * sin(k * 0.6 + leg)), Kit.INK, 3.0)
	c.draw_set_transform(p + Vector2(0, -bob - 8.0), 0.0, Vector2(1.0, 0.7))
	Kit.disc(c, Vector2.ZERO, 12.0, red, 2.5)
	c.draw_set_transform(p + Vector2(0, -bob), 0.0, Vector2.ONE)
	for side in [-1.0, 1.0]:   # eyes on stalks
		c.draw_line(Vector2(side * 4.0, -14.0), Vector2(side * 5.0, -21.0), Kit.INK, 2.0)
		c.draw_circle(Vector2(side * 5.0, -22.0), 3.0, Color.WHITE)
		c.draw_circle(Vector2(side * 5.4, -22.0), 1.5, Kit.INK)
	var wave_k := Kit.span(k, 80, 90)
	var wv := sin(k * 0.35) * 0.7 * wave_k
	Kit.limb(c, Vector2(-10, -8), Vector2(-17, -15), 2.5, 2.5, red, 2.0)
	Kit.disc(c, Vector2(-19, -17), 5.0, red, 2.0)
	var arm := Vector2(10, -8)
	var hand := arm + Vector2(8, -6).rotated(-wv - 0.9 * wave_k)
	Kit.limb(c, arm, hand, 2.5, 2.5, red, 2.0)
	Kit.disc(c, hand + Vector2(2, -2).rotated(-wv), 5.0, red, 2.0)
	c.draw_set_transform(Vector2.ZERO)

func _seaweed(c: CanvasItem, h: Dictionary) -> void:
	var left: int = s.seaweed[h.slot]
	if left <= 0 or h.st == "down":
		return
	var fade := minf(left / 30.0, 1.0)
	var z: float = h.z
	var head := Vector2(h.x + h.dir * 9.0, h.y - z - 163.0)
	if h.st == "guard":
		head += Vector2(-h.dir * 6.0, 11.0)
	if h.st == "cheer":
		head.y -= 12.0 * absf(sin(h.t * 0.13))
	var green := Color(0.18, 0.55, 0.25, fade)
	for i in 4:   # seaweed hanging from the head
		var sx := -14.0 + i * 9.0
		var sway := sin(s.t * 0.12 + i) * 3.0
		var pts := PackedVector2Array([head + Vector2(sx, -14), head + Vector2(sx + sway, 2), head + Vector2(sx - sway, 14 + 5 * Kit.noise(i))])
		c.draw_polyline(pts, Color(Kit.INK, fade), 7.0)
		c.draw_polyline(pts, green, 4.0)
	# a small fish looks out of his trousers, then ducks back in
	var peek := Kit.swell(fmod(s.t * 0.012 + h.slot * 0.3, 1.0))
	if peek > 0.25:
		var belt := Vector2(h.x + h.dir * 14.0, h.y - z - 88.0)
		var fp := belt + Vector2(h.dir * 4.0, -10.0 * peek)
		c.draw_set_transform(fp, -0.4 * h.dir, Vector2(h.dir, 1))
		Kit.shape(c, PackedVector2Array([Vector2(-6, 4), Vector2(0, -10), Vector2(6, 4)]), Color(0.95, 0.6, 0.2, fade), 2.0)
		c.draw_circle(Vector2(1, -3), 2.0, Color.WHITE)
		c.draw_circle(Vector2(1.5, -3), 1.0, Kit.INK)
		c.draw_set_transform(Vector2.ZERO)

func _bit_draw(c: CanvasItem, b: Dictionary) -> void:
	var fade := 1.0 - Kit.span(b.t, b.life * 0.6, b.life)
	var p := Vector2(b.x, b.y - b.z)
	match b.kind:
		"spray":
			c.draw_circle(p, b.size + 1.5, Color(SEA_DEEP, 0.5 * fade))
			c.draw_circle(p, b.size, Color(FOAM, fade))
		"grain":
			c.draw_circle(p, b.size, Color(WET, fade))
		_:
			c.draw_circle(p, b.size + 1.0, Color(Kit.INK, 0.6 * fade))
			c.draw_circle(p, b.size, Color(SAND.darkened(0.1), fade))

func _foam_screen(c: CanvasItem, a: float) -> void:
	c.draw_rect(Rect2(-20, -20, 1000, 580), Color(0.93, 0.98, 0.96, 0.92 * a))
	for i in 60:
		var x := Kit.noise(i * 3 + 1) * 960.0
		var y := Kit.noise(i * 3 + 2) * 540.0 + sin(s.t * 0.1 + i) * 6.0
		c.draw_circle(Vector2(x, y), 14.0 + 30.0 * Kit.noise(i * 3 + 3), Color(1, 1, 1, 0.8 * a))
		c.draw_arc(Vector2(x, y), 14.0 + 30.0 * Kit.noise(i * 3 + 3), 0.0, TAU, 16, Color(SEA, 0.35 * a), 2.0)

func make_sounds() -> Dictionary:
	return {
		"zab": Synth.mix([Synth.tone(110, 70, 0.22, 0.4), Synth.hiss(0.03, 0.15, 0.5)]),
		"tic": Synth.mix([Synth.tone(900, 820, 0.04, 0.15, "triangle"), Synth.hiss(0.03, 0.12, 0.1)]),
		"scoop": Synth.mix([Synth.hiss(0.12, 0.35, 0.7), Synth.tone(180, 120, 0.1, 0.2)]),
		"pat": Synth.mix([Synth.tone(140, 90, 0.1, 0.45), Synth.hiss(0.07, 0.3, 0.8)]),
		"flag": Synth.after(Synth.tone(660, 660, 0.08, 0.25, "square"), Synth.tone(990, 990, 0.3, 0.25, "square"), 0.08),
		"swell": Synth.mix([Synth.hiss(1.2, 0.18, 0.9)]),
		"rush": Synth.mix([Synth.hiss(0.9, 0.35, 0.75), Synth.tone(90, 140, 0.9, 0.12)]),
		"roar": Synth.mix([Synth.hiss(1.4, 0.5, 0.85), Synth.tone(60, 110, 1.4, 0.25)]),
		"crash": Synth.mix([Synth.hiss(0.7, 0.6, 0.4), Synth.tone(110, 50, 0.35, 0.5), Synth.after(Synth.hiss(0.1, 0.2, 0.2), Synth.hiss(0.5, 0.3, 0.6), 0.15)]),
		"fizz": Synth.mix([Synth.hiss(0.6, 0.2, 0.2)]),
		"splash": Synth.mix([Synth.hiss(0.35, 0.45, 0.35), Synth.tone(300, 140, 0.15, 0.2)]),
		"slump": Synth.mix([Synth.hiss(0.5, 0.25, 0.85), Synth.tone(90, 60, 0.3, 0.2)]),
		"boing": Synth.mix([Synth.tone(300, 520, 0.18, 0.3, "triangle")]),
		"pok": Synth.mix([Synth.tone(520, 260, 0.1, 0.5, "triangle"), Synth.hiss(0.04, 0.3, 0.2)]),
		"thump": Synth.mix([Synth.tone(160, 70, 0.16, 0.5), Synth.hiss(0.12, 0.3, 0.8)]),
		"gull": Synth.after(Synth.tone(1400, 1000, 0.14, 0.18, "saw"), Synth.tone(1300, 950, 0.18, 0.16, "saw"), 0.16),
		"rumble": Synth.mix([Synth.hiss(2.0, 0.4, 0.95), Synth.tone(45, 35, 2.0, 0.3)]),
		"coin": Synth.after(Synth.tone(988, 988, 0.1, 0.25, "square"), Synth.tone(1319, 1319, 0.3, 0.25, "square"), 0.08),
		"bell": Synth.mix([Synth.tone(880, 878, 1.2, 0.35), Synth.tone(2217, 2210, 0.7, 0.2), Synth.tone(3520, 3500, 0.3, 0.1)]),
		"cheer": Synth.mix([Synth.hiss(1.6, 0.3, 0.6), Synth.tone(520, 700, 0.6, 0.1, "triangle")]),
	}
