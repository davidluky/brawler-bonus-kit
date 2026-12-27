extends "res://kit/piece.gd"
## HAMMOCK WAR, a party game for two, under the market awnings of Salvador.
## Two striped Bahia hammocks hang from the same three posts. Each fighter lies on the belly with a pillow, head to the middle.
## KICK (or JUMP) = pump: kick the legs. PUNCH = swing the pillow over the head and down.
## Storyboard
##  0.0 s  two hammocks at rest, the fighters on their bellies, pillows in front. Under each hammock a stripe on the floor in
##         the fighter's colour shows the arc of the swing; its middle lights up while the hammock passes the bottom.
##  0.8 s  bell. A kick while the middle is lit throws the hammock higher (legs whip, cloth sags, ropes creak). Each swing is a
##         pendulum with its own rhythm, about 1.6 s; the light on the floor always follows that swing, never a clock.
##         A kick out of time makes the hammock wobble on its long axis: the cloth rocks, sweat flies. That is the warning.
##  2-6 s  the shared middle post sways: a big swing pulls the other hammock into motion. The ropes tighten on one side,
##         go slack and hang in a loop on the other.
##  Hit    a pillow lands only when both hammocks are high on the inside at the same moment: the swing of the pillow takes
##         10 ticks, so it must be thrown before the top. Then 4 ticks of stillness, a white flash, the head snaps back,
##         feathers burst and float down for five to eight seconds, and stay on the floor. A swing at the air throws the
##         thrower off balance (more wobble).
##  Turn   a hit on a wobbling hammock, or one kick too many out of time: the hammock rolls over its ropes in one full turn
##         and closes around the fighter like a sweet in its paper, the ends twisted, two feet kicking outside. 300.
##         One and a half seconds later it unrolls and the fighter sees stars.
##  26 s   bell. The loser is wrapped like a sweet; the winner kneels up in the hammock, lifts the pillow and it bursts in a
##         cloud of feathers that snows over the square. On a draw both kneel up and burst their pillows.
## Points: 100 for each pillow that lands, 300 when it turns the other hammock over. Alone, the right hammock is the
## piece's own rival (s.rival).
const READY := 50
const PLAY := 1560
const ENDING := 170
const SMASH := 26
const TURN := 36
const WRAPPED := 96
const UNWRAP := 24
const RIGHT_UP := 8            # whoever wins in the middle of a turn rolls back in this time
const PIVOT_Y := 250.0
const R := 150.0
const Z := 1.3             # the hammocks and the fighters are drawn this much larger than the game's fighters
const HX := [235.0, 725.0]
const POSTS := [52.0, 480.0, 908.0]
const BASE := 490.0
const TOP := 112.0
const W2 := 0.0043         # the swing's own rhythm: g / length, about 1.6 s for a full swing
const OMEGA := 0.06557
const DAMP := 0.0035
const PULL := 0.0008       # what the shared post passes from one swing to the other
const SYNC := 0.008        # and how it brings the two swings into step, a few seconds after they part
const PUMP := 0.0138
const AMAX := 1.3
const HALF := 80.0         # half the length of the cloth
const HEAD := Vector2(54, 50)
const CHEST := Vector2(18, 10)
const STRIKE := Vector2(130, 14)
const REST := Vector2(106, 20)
const RAISED := Vector2(34, 110)
const SKIN := Color("c98a5e")
const WOOD := Color("8a5a3a")
const ROPE := Color("d8b878")
const LIME := Color("efe7d6")
const BLUE := Color("2f6fb5")
# the hammocks are woven against the colour of their fighter, so the body never melts into the cloth
const STRIPES := [[Color("d8322c"), Color("fff1d6"), Color("ffc93c"), Color("9c1f2a"), Color("2f6fb5"), Color("fff1d6")],
	[Color("2f6fb5"), Color("fff1d6"), Color("4cb84a"), Color("1d3f86"), Color("ffc93c"), Color("fff1d6")]]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Hammock war", "city": "salvador", "seconds": 27, "versus": true}

func start() -> void:
	s.phase = "ready"
	s.pt = 0
	s.hold = 0
	s.shake = 0.0
	s.post = 0.0
	s.postv = 0.0
	s.rival = 0
	s.winner = -2
	s.luck = rand_int(0, 99999)
	s.puffs = []
	s.pops = []
	s.ai = {"jit": 3, "lead": 10}
	s.ham = []
	for i in 2:
		s.ham.append({"th": 0.0, "w": 0.0, "wob": 0.0, "st": "ok", "st_t": 0, "back": 0.0, "smash": -1, "hit_done": false, "last": 0,
			"in_win": true, "used": false, "win_t": 0, "nwin": 0, "kick": 99, "bad": 99, "hurt": 99, "dizzy": 0, "flash": 0,
			"full": 1.0, "tw_o": 0.0, "tw_i": 0.0, "taut_o": true, "taut_i": true, "win": false})
	s.rest = [[_rope_len(0, false), _rope_len(0, true)], [_rope_len(1, false), _rope_len(1, true)]]

func points(i: int) -> int:
	if i == 1 and s.players == 1:
		return s.rival
	return s.score[i]

func _add(i: int, n: int) -> void:
	if i == 1 and s.players == 1:
		s.rival += n
	else:
		s.score[i] += n

# ---------------------------------------------------------------- where things are (all from the state, for rules and for drawing)

static func _side(i: int) -> float:
	return 1.0 if i == 0 else -1.0

## The bottom of the cloth, and how the hammock leans: the inner end rises on the way in.
func _xf(i: int, th: float) -> Transform2D:
	var d := _side(i)
	var hx: float = HX[i]
	var out := 1.0 if th >= 0.0 else 0.55     # the outer rope holds it back: it travels less away from the middle
	return Transform2D(-d * th * 0.18, Vector2(hx + d * R * sin(th) * out, PIVOT_Y + R * cos(th))).scaled_local(Vector2(Z, Z))

## A point of the hammock (x toward the middle, y up) on the screen.
func _world(i: int, th: float, p: Vector2) -> Vector2:
	return _xf(i, th) * Vector2(p.x * _side(i), -p.y)

func _hook(i: int, inner: bool) -> Vector2:
	if inner:
		var lean: float = s.post
		return Vector2(POSTS[1] + lean, TOP + 10.0)
	return Vector2(POSTS[0] if i == 0 else POSTS[2], TOP + 10.0)

func _knot(i: int, inner: bool) -> Vector2:
	var th: float = s.ham[i].th
	return _world(i, th, Vector2(HALF + 24.0 if inner else -HALF - 24.0, 46.0))

func _rope_len(i: int, inner: bool) -> float:
	return _hook(i, inner).distance_to(_knot(i, inner))

## Does the pillow of i, swung down at its lowest, reach the other one? Only from above or level: the higher swing wins.
func _reaches(i: int, th: float, other: float, near: float) -> bool:
	var tip := _world(i, th, STRIKE)
	var head := _world(1 - i, other, HEAD)
	if tip.y > head.y + 26.0 * Z:
		return false
	return tip.distance_to(head) < near or tip.distance_to(_world(1 - i, other, CHEST)) < near - 4.0

## How big the swing is now, in radians: the height it would reach.
func _amp(h: Dictionary) -> float:
	var th: float = h.th
	var w: float = h.w
	return sqrt(th * th + (w / OMEGA) * (w / OMEGA))

# ---------------------------------------------------------------- the rules

func tick(inputs: Array) -> void:
	s.shake = float(s.shake) * 0.84
	for h in s.ham:
		h.flash = maxi(int(h.flash) - 1, 0)
		h.tw_o = float(h.tw_o) * 0.9
		h.tw_i = float(h.tw_i) * 0.9
	s.pops = s.pops.filter(func(p): return s.t - int(p.t) < 70)
	if s.hold > 0:
		s.hold -= 1
		return
	s.pt += 1
	var keys := [int(inputs[0]), 0]
	keys[1] = int(inputs[1]) if s.players > 1 else _rival()
	match s.phase:
		"ready":
			keys = [0, 0]
			if s.pt >= READY:
				s.phase = "play"
				s.pt = 0
				play("bell")
		"play":
			if s.pt >= PLAY:
				_finish()
		"end":
			keys = [0, 0]
			_ending()
	for i in 2:
		_state(i)
		_hands(i, keys[i])
	_swing()
	if s.phase == "play":
		_hits()
	_ropes()

func _state(i: int) -> void:
	var h: Dictionary = s.ham[i]
	h.kick += 1
	h.bad += 1
	h.hurt += 1
	h.dizzy = maxi(int(h.dizzy) - 1, 0)
	h.st_t += 1
	match h.st:
		"turn":
			if h.st_t >= TURN:
				h.st = "wrapped"
				h.st_t = 0
				play("mmf")
		"wrapped":
			if h.st_t % 40 == 20:
				play("mmf")
			if h.st_t >= WRAPPED and s.phase == "play":
				h.st = "unwrap"
				h.st_t = 0
				play("spin")
		"unwrap":
			if h.st_t >= UNWRAP:
				h.st = "ok"
				h.st_t = 0
				h.wob = 0.0
				h.dizzy = 70
		"back":
			if h.st_t >= RIGHT_UP:
				h.st = "ok"
				h.st_t = 0
				h.wob = 0.0
		"ok":
			h.wob = maxf(float(h.wob) - 0.0022, 0.0)
			if h.smash >= 0:
				h.smash += 1
				if h.smash == 15 and not h.hit_done and s.phase == "play":
					h.wob += 0.2            # a pillow swung at the air throws the body off balance
					h.bad = 0
					if h.wob >= 1.0:
						_turn(i)
				if h.smash >= SMASH:
					h.smash = -1

func _hands(i: int, key: int) -> void:
	var h: Dictionary = s.ham[i]
	var pressed: int = key & ~int(h.last)
	h.last = key
	if s.phase != "play" or h.st != "ok":
		return
	if pressed & Kit.PUNCH and h.smash < 0:
		h.smash = 0
		h.hit_done = false
		play("swish")
	if pressed & (Kit.KICK | Kit.JUMP):
		if h.in_win:
			if not h.used:              # in time: a kick while passing the bottom throws the swing higher
				h.used = true
				h.kick = 0
				var w: float = h.w
				var dir := signf(w) if absf(w) > 0.003 else 1.0
				var a := _amp(h)
				h.w = w + dir * PUMP * maxf(1.0 - (a / AMAX) * (a / AMAX), 0.0)
				play("pump")
		else:                           # out of time: the hammock rocks on its long axis
			h.wob += 0.34
			h.bad = 0
			play("wobble")
			if h.wob >= 1.0:
				_turn(i)

func _swing() -> void:
	var acc := [0.0, 0.0]
	for i in 2:
		var h: Dictionary = s.ham[i]
		var th: float = h.th
		var w: float = h.w
		var other: float = s.ham[1 - i].th
		var other_w: float = s.ham[1 - i].w
		var damp := DAMP if h.st == "ok" and s.phase != "end" else 0.04
		acc[i] = -W2 * sin(th) - damp * w + PULL * (other - th) + SYNC * (other_w - w)
	for i in 2:
		var h: Dictionary = s.ham[i]
		h.w = float(h.w) + float(acc[i])
		h.th = clampf(float(h.th) + float(h.w), -1.4, 1.4)
		var a := _amp(h)
		var th: float = h.th
		var inside := a < 0.14 or absf(th) < 0.5 * a
		if inside and not h.in_win:
			h.nwin += 1
			h.win_t = 0
			h.used = false
		elif inside:
			h.win_t += 1
		h.in_win = inside
	var target: float = 10.0 * (sin(float(s.ham[0].th)) - sin(float(s.ham[1].th)))
	s.postv = float(s.postv) * 0.8 + (target - float(s.post)) * 0.09
	s.post = float(s.post) + float(s.postv)

## Every pillow that hits on this tick is found first, and only then they land: neither side is first.
func _hits() -> void:
	var landed := []
	for i in 2:
		var h: Dictionary = s.ham[i]
		var o: Dictionary = s.ham[1 - i]
		var sm: int = h.smash
		if h.st != "ok" or o.st != "ok" or sm < 10 or sm > 13 or h.hit_done:
			continue
		if _reaches(i, float(h.th), float(o.th), 48.0 * Z):
			landed.append(i)
	for i in landed:
		_land(i)

func _land(i: int) -> void:
	var h: Dictionary = s.ham[i]
	var j := 1 - i
	var o: Dictionary = s.ham[j]
	h.hit_done = true
	var at := _world(i, float(h.th), STRIKE)
	o.wob = float(o.wob) + 0.55
	o.w = float(o.w) - 0.026
	h.w = float(h.w) - 0.01
	o.flash = 6
	h.full = maxf(float(h.full) - 0.06, 0.4)
	var n := 100
	if o.wob >= 1.0:
		n = 300
		_turn(j)
		s.hold = 6
		s.shake = 9.0
	else:
		o.hurt = 0
		s.hold = 4
		s.shake = 5.0
	_add(i, n)
	s.pops.append({"x": at.x, "y": at.y - 40.0, "t": s.t, "n": n, "i": i})
	_puff(at, 18, 1.0, _side(i) * 1.2)
	play("whump" if n == 100 else "whump_big")

func _turn(i: int) -> void:
	var h: Dictionary = s.ham[i]
	h.st = "turn"
	h.st_t = 0
	h.smash = -1
	h.wob = 0.0
	_puff(_world(i, float(h.th), REST), 10, 0.8, 0.0)
	play("spin")

func _puff(at: Vector2, n: int, power: float, vx: float) -> void:
	s.puffs.append({"x": at.x, "y": BASE + rand_float(-6.0, 10.0), "z": BASE - at.y, "t0": s.t, "n": n, "seed": rand_int(0, 99999),
		"pow": power, "vx": vx})
	if s.puffs.size() > 30:
		s.puffs.remove_at(0)

func _ropes() -> void:
	for i in 2:
		var h: Dictionary = s.ham[i]
		for inner in [false, true]:
			var rest: float = s.rest[i][1 if inner else 0]
			var taut := _rope_len(i, inner) >= rest
			var key := "taut_i" if inner else "taut_o"
			if taut and not h[key]:
				h["tw_i" if inner else "tw_o"] = 1.0
				if absf(float(h.w)) > 0.03:
					play("creak")
			h[key] = taut

func _finish() -> void:
	s.phase = "end"
	s.pt = 0
	var a := points(0)
	var b := points(1)
	s.winner = 0 if a > b else 1 if b > a else -1
	for i in 2:
		var h: Dictionary = s.ham[i]
		h.smash = -1
		if s.winner == i or s.winner == -1:   # on a draw both of them cheer
			h.win = true
			if h.st != "ok":
				h.back = _roll(h)
				h.st = "unwrap" if h.st == "wrapped" else "back"
				h.st_t = 0
		elif h.st in ["ok", "unwrap"]:
			_turn(i)
	play("bell")

func _ending() -> void:
	if s.pt == 18:
		play("cheer")
	if s.pt == 46:
		if s.winner >= 0:
			var h: Dictionary = s.ham[s.winner]
			h.full = 0.0
			_puff(_world(s.winner, float(h.th), Vector2(-2, 152)), 44, 2.4, 0.0)
			_puff(_world(s.winner, float(h.th), Vector2(-2, 160)), 30, 1.3, 0.0)
			play("burst")
		else:
			for i in 2:
				var h: Dictionary = s.ham[i]
				h.full = 0.0
				_puff(_world(i, float(h.th), Vector2(-2, 152)), 30, 1.8, 0.0)
				_puff(_world(i, float(h.th), Vector2(-2, 160)), 20, 1.1, 0.0)
			play("burst")

func finished() -> bool:
	return s.phase == "end" and s.pt >= ENDING

# ---------------------------------------------------------------- players without hands

## Kick in the lit middle after `wait` ticks; throw the pillow when, `lead` ticks from now, it would meet the other head.
func _choose(i: int, wait: int, lead: int) -> int:
	var h: Dictionary = s.ham[i]
	var o: Dictionary = s.ham[1 - i]
	var out := 0
	if h.in_win and not h.used and int(h.win_t) >= wait:
		out |= Kit.KICK
	if int(h.smash) < 0 and float(h.wob) < 0.6 and o.st == "ok":
		var th: float = float(h.th) + float(h.w) * lead
		var other: float = float(o.th) + float(o.w) * lead
		if _reaches(i, th, other, 38.0 * Z):
			out |= Kit.PUNCH
	return out

func _rival() -> int:
	var h: Dictionary = s.ham[1]
	if s.phase != "play" or h.st != "ok":
		return 0
	if h.in_win and h.win_t == 0:
		s.ai.jit = rand_int(0, 6) if rand_int(0, 6) > 0 else 99
	if s.pt % 30 == 0:
		s.ai.lead = rand_int(6, 14)
	var out := _choose(1, int(s.ai.jit), int(s.ai.lead))
	if rand_int(0, 300) == 0:
		out |= Kit.KICK
	if rand_int(0, 500) == 0:
		out |= Kit.PUNCH
	return out

func bot(p: int) -> int:
	var h: Dictionary = s.ham[p]
	if s.phase != "play" or h.st != "ok":
		return 0
	var own: int = p * 7919 + int(s.luck)
	var nwin: int = h.nwin
	var wait := int(Kit.noise(nwin * 13 + own) * 7.0)
	if Kit.noise(nwin * 29 + own + 5) < 0.12:
		wait = 99                                   # looked away and missed this one
	var lead := 7 + int(Kit.noise(int(s.pt / 30) * 17 + own) * 7.0)
	var out := _choose(p, wait, lead)
	if s.pt % 47 == 11 and Kit.noise(int(s.pt / 47) * 31 + own) < 0.15:
		out |= Kit.KICK                             # a kick out of time
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	_floor(c)
	_post(c, POSTS[0], 0.0)
	_post(c, POSTS[2], 0.0)
	_post(c, POSTS[1], float(s.post))
	for i in 2:
		_rope(c, i, false)
		_rope(c, i, true)
	var jolt := Vector2(sin(s.t * 2.1), cos(s.t * 2.9)) * float(s.shake)
	for i in 2:
		_hammock(c, i, jolt)
	_feathers(c, false)
	_pops(c)

func _floor(c: CanvasItem) -> void:
	for x in POSTS:
		Kit.shadow(c, Vector2(x, BASE), 64)
	for i in 2:
		var h: Dictionary = s.ham[i]
		var d := _side(i)
		var hx: float = HX[i]
		var mid := _world(i, float(h.th), Vector2(0, 0))
		Kit.shadow(c, Vector2(mid.x, BASE + 4.0), 240, BASE - mid.y)
		# the arc of the swing on the floor, its middle lit while a kick would be in time
		var a := clampf(_amp(h), 0.18, 1.3)
		var y := BASE + 20.0
		var col: Color = Hero.CLOTH[i]
		var x0 := hx - d * R * sin(a) * 0.55
		var x1 := hx + d * R * sin(a)
		for k in 12:
			var u0 := float(k) / 12.0
			var u1 := (k + 0.55) / 12.0
			c.draw_line(Vector2(lerpf(x0, x1, u0), y), Vector2(lerpf(x0, x1, u1), y), Color(col, 0.35), 4.0)
		var w0 := hx - d * R * sin(0.5 * a) * 0.55
		var w1 := hx + d * R * sin(0.5 * a)
		var lit: bool = h.in_win and h.st == "ok" and s.phase != "end"
		var pulse := 0.5 + 0.5 * sin(s.t * 0.5)
		c.draw_line(Vector2(w0, y), Vector2(w1, y), Kit.INK, 11.0)
		c.draw_line(Vector2(w0, y), Vector2(w1, y), col.lightened(0.45) if lit else col.darkened(0.35), 7.0)
		if lit:
			c.draw_line(Vector2(w0 + 4 * d, y - 1), Vector2(w1 - 4 * d, y - 1), Color(1, 1, 0.9, 0.5 + 0.4 * pulse), 2.5)
		# where the hammock is now, over its arc
		var now := clampf(float(h.th), -1.3, 1.3)
		var at := Vector2(hx + d * R * sin(now) * (1.0 if now >= 0.0 else 0.55), y)
		Kit.disc(c, at, 6.0, col.lightened(0.3) if lit else col, 2.0)
	_feathers(c, true)

func _post(c: CanvasItem, x: float, lean: float) -> void:
	var top := Vector2(x + lean, TOP)
	var pts := PackedVector2Array()
	for k in 7:
		var u := k / 6.0
		pts.append(Vector2(x + lean * u * u - 15.0 + 3.0 * u, lerpf(BASE, TOP, u)))
	for k in 7:
		var u := (6 - k) / 6.0
		pts.append(Vector2(x + lean * u * u + 15.0 - 3.5 * u, lerpf(BASE, TOP, u)))
	Kit.shape(c, pts, WOOD, 3.0)
	# whitewashed foot and a band of colonial blue, as the posts and trees of the old town
	var limewash := PackedVector2Array([Vector2(x - 15, BASE), Vector2(x - 14.4, BASE - 44), Vector2(x + 14.4, BASE - 44), Vector2(x + 15, BASE)])
	c.draw_colored_polygon(limewash, LIME)
	c.draw_line(Vector2(x - 14.4, BASE - 44), Vector2(x + 14.4, BASE - 44), Kit.INK, 2.0)
	var by := BASE - 196.0
	var bu := (BASE - by) / (BASE - TOP)
	var bx := x + lean * bu * bu
	c.draw_rect(Rect2(bx - 14, by - 10, 28, 12), BLUE)
	c.draw_line(Vector2(bx - 14, by - 10), Vector2(bx + 14, by - 10), Kit.INK, 2.0)
	c.draw_line(Vector2(bx - 14, by + 2), Vector2(bx + 14, by + 2), Kit.INK, 2.0)
	for k in 5:
		var gx := x - 9.0 + k * 4.5
		var y0 := TOP + 30.0 + 40.0 * Kit.noise(int(x) + k)
		var y1 := y0 + 50.0 + 60.0 * Kit.noise(int(x) + k + 9)
		var b0 := lean * pow((BASE - y0) / (BASE - TOP), 2)
		var b1 := lean * pow((BASE - y1) / (BASE - TOP), 2)
		c.draw_line(Vector2(gx + b0, y0), Vector2(gx + b1, y1), WOOD.darkened(0.35), 1.5)
	c.draw_line(Vector2(x - 8 + lean * 0.8, TOP + 20), Vector2(x - 9, BASE - 50), WOOD.lightened(0.22), 3.0)
	Kit.disc(c, top + Vector2(0, -2), 13.0, WOOD.lightened(0.1), 3.0)
	for k in 3:
		c.draw_line(top + Vector2(-13, 14 + k * 5), top + Vector2(13, 10 + k * 5), ROPE.darkened(0.3), 3.0)
	c.draw_arc(top + Vector2(0, 10), 6.0, 0.0, TAU, 12, Kit.INK, 4.0)
	c.draw_arc(top + Vector2(0, 10), 6.0, 0.0, TAU, 12, Color("6b6f7a"), 2.0)

func _rope(c: CanvasItem, i: int, inner: bool) -> void:
	var h: Dictionary = s.ham[i]
	var a := _hook(i, inner)
	var b := _knot(i, inner)
	var rest: float = s.rest[i][1 if inner else 0]
	var dist := a.distance_to(b)
	var pts := PackedVector2Array()
	var width := 4.0
	if dist < rest:
		var sag := sqrt(rest * rest - dist * dist) * 0.55
		var ctrl := (a + b) * 0.5 + Vector2(0, 2.0 * sag)
		for k in 13:
			var u := k / 12.0
			pts.append(a * (1 - u) * (1 - u) + ctrl * 2.0 * (1 - u) * u + b * u * u)
	else:
		width = clampf(4.0 * rest / dist, 2.6, 4.0)
		var tw: float = h.tw_i if inner else h.tw_o
		var n := (b - a).orthogonal().normalized()
		for k in 13:
			var u := k / 12.0
			pts.append(a.lerp(b, u) + n * sin(s.t * 1.7) * tw * 7.0 * sin(PI * u))
	c.draw_polyline(pts, Kit.INK, width + 3.5)
	c.draw_polyline(pts, ROPE if dist < rest else ROPE.lightened(0.15), width)
	for k in range(1, 12, 2):
		c.draw_line(pts[k], pts[k].lerp(pts[k + 1], 0.5), ROPE.darkened(0.35), width * 0.6)

## The cloth: its bottom carries the weight, deeper under the hips and at the bottom of the swing.
func _bottom(x: float, weight: float) -> float:
	var u := x / HALF
	return 40.0 - 70.0 * (1.0 - u * u) - 12.0 * weight * exp(-pow((x + 26.0) / 26.0, 2))

func _front(x: float, weight: float) -> float:
	var u := x / HALF
	return _bottom(x, weight) + 30.0 * (1.0 - u * u * u * u) + 6.0 * exp(-pow((x + 26.0) / 30.0, 2))

func _back(x: float, weight: float) -> float:
	var u := x / HALF
	return _bottom(x, weight) + 58.0 * (1.0 - u * u * u * u)

## How far the hammock has turned over: 0 is upright, a whole turn is wrapped.
func _roll(h: Dictionary) -> float:
	var st_t: int = h.st_t
	match h.st:
		"turn":
			return TAU * Kit.ease_io(Kit.span(st_t, 0, TURN))
		"unwrap":
			return TAU * (1.0 - Kit.ease_io(Kit.span(st_t, 0, UNWRAP)))
		"wrapped":
			return TAU
		"back":
			return float(h.back) * (1.0 - Kit.ease_io(Kit.span(st_t, 0, RIGHT_UP)))
	return 0.0

func _hammock(c: CanvasItem, i: int, jolt: Vector2) -> void:
	var h: Dictionary = s.ham[i]
	var d := _side(i)
	var th: float = h.th
	var w: float = h.w
	var st: String = h.st
	var st_t: int = h.st_t
	var wob: float = h.wob
	var roll := _roll(h)
	var rock := wob * 0.2 * sin(s.t * 0.33) + (0.12 * sin(int(h.bad) * 0.9) * (1.0 - Kit.span(int(h.bad), 0, 24)))
	var sy := cos(roll)
	if absf(sy) < 0.1:
		sy = 0.1 if sy >= 0.0 else -0.1
	var xf := _xf(i, th)
	xf = Transform2D(xf.get_rotation() + rock * 0.4, xf.origin + jolt * (1.0 if int(h.flash) > 0 else 0.3)).scaled_local(Vector2(Z, Z))
	xf = xf.translated_local(Vector2(0, -38)).scaled_local(Vector2(d, sy * (1.0 - wob * 0.12 * absf(sin(s.t * 0.33))))).translated_local(Vector2(0, 38))
	var weight := clampf(cos(th) + w * w / W2, 0.4, 2.4)
	c.draw_set_transform_matrix(xf)
	if roll > 1.5 * PI:
		_cocoon(c, i)
	else:
		_open(c, i, weight)
	c.draw_set_transform_matrix(Transform2D())
	if roll > 0.15 and roll < TAU - 0.15:
		var mid := _world(i, th, Vector2(0, 20))
		for k in 3:
			var a0 := roll * 1.3 + k * 2.1
			c.draw_set_transform(mid, 0.0, Vector2(1.0, 0.45))
			c.draw_arc(Vector2.ZERO, 70.0 + k * 9, a0, a0 + 1.4, 12, Color(1, 1, 1, 0.55), 3.0)
			c.draw_set_transform_matrix(Transform2D())
	if st == "ok" and roll == 0.0:
		_fringe(c, i, weight)
	if int(h.flash) > 0:
		Kit.burst(c, _world(i, th, HEAD), 6 - int(h.flash), 56.0, Color("fff3c4"), i * 31 + s.t)
	if int(h.dizzy) > 0:
		var top := _world(i, th, HEAD) + Vector2(0, -36)
		for k in 3:
			var a: float = s.t * 0.15 + k * TAU / 3.0
			_star(c, top + Vector2(cos(a) * 26.0, sin(a) * 8.0), 7.0, Color("ffd23c"))
	if wob > 0.4 and st == "ok":
		var head := _world(i, th, HEAD)
		for k in 2:
			var age := float((s.t + k * 17) % 34) / 34.0
			var at := head + Vector2(-d * (14 + 26 * age) * (1 if k == 0 else -0.3), -22 - 20 * age + 40 * age * age)
			c.draw_circle(at, 4.5 * (1.0 - age * 0.5), Kit.INK)
			c.draw_circle(at, 3.0 * (1.0 - age * 0.5), Color("9df0ff"))

func _open(c: CanvasItem, i: int, weight: float) -> void:
	var colors: Array = STRIPES[i]
	var n := 15
	var back_pts := PackedVector2Array()
	for k in n:
		var x := lerpf(-HALF, HALF, float(k) / (n - 1))
		back_pts.append(Vector2(x, -_back(x, weight)))
	for k in n:
		var x := lerpf(HALF, -HALF, float(k) / (n - 1))
		back_pts.append(Vector2(x, -_bottom(x, weight)))
	Kit.shape(c, back_pts, Color(colors[3]).darkened(0.35), 3.0)
	_body(c, i)
	# the near wall, woven in stripes along its length
	var bands := 5
	for b in bands:
		var poly := PackedVector2Array()
		for k in n:
			var x := lerpf(-HALF, HALF, float(k) / (n - 1))
			poly.append(Vector2(x, -lerpf(_bottom(x, weight), _front(x, weight), float(b) / bands)))
		for k in n:
			var x := lerpf(HALF, -HALF, float(k) / (n - 1))
			poly.append(Vector2(x, -lerpf(_bottom(x, weight), _front(x, weight), float(b + 1) / bands)))
		c.draw_colored_polygon(poly, colors[b])
	var rim := PackedVector2Array()
	for k in n:
		var x := lerpf(-HALF, HALF, float(k) / (n - 1))
		rim.append(Vector2(x, -_front(x, weight)))
	for k in n:
		var x := lerpf(HALF, -HALF, float(k) / (n - 1))
		rim.append(Vector2(x, -_bottom(x, weight)))
	rim.append(rim[0])
	c.draw_polyline(rim, Kit.INK, 3.0)
	# a fold of light where the body presses the cloth
	var fold := PackedVector2Array()
	for k in range(3, 11):
		var x := lerpf(-HALF, HALF, float(k) / (n - 1))
		fold.append(Vector2(x, -_bottom(x, weight) - 7.0))
	c.draw_polyline(fold, Color(1, 1, 1, 0.3), 3.0)
	_cords(c, i)
	_held(c, i)

func _cords(c: CanvasItem, i: int) -> void:
	for e in [-1.0, 1.0]:
		var knot := Vector2(e * (HALF + 24.0), -46.0)
		for k in 5:
			c.draw_line(Vector2(e * (HALF - 3.0), -(26.0 + k * 4.5)), knot, Kit.INK, 3.0)
		for k in 5:
			c.draw_line(Vector2(e * (HALF - 3.0), -(26.0 + k * 4.5)), knot, ROPE.lightened(0.2), 1.4)
		Kit.disc(c, knot, 5.0, ROPE.darkened(0.15), 2.5)
	var cloth: Color = STRIPES[i][0]
	c.draw_line(Vector2(-HALF + 2, -24), Vector2(-HALF + 2, -48), cloth.darkened(0.3), 3.0)
	c.draw_line(Vector2(HALF - 2, -24), Vector2(HALF - 2, -48), cloth.darkened(0.3), 3.0)

## The crochet edge (the varanda) hangs from the rim and arrives late after every swing.
func _fringe(c: CanvasItem, i: int, weight: float) -> void:
	var h: Dictionary = s.ham[i]
	var th: float = h.th
	var w: float = h.w
	var d := _side(i)
	var lag := clampf(-w * d * 9.0, -0.7, 0.7)
	for k in 12:
		var x := -60.0 + k * 11.0
		var top := _world(i, th, Vector2(x, _bottom(x, weight) + 1.0))
		var sway := lag + 0.12 * sin(s.t * 0.11 + k * 0.7)
		var length := 15.0 + 6.0 * Kit.noise(k + i * 20)
		var tip := top + Vector2(sin(sway), cos(sway)) * length
		c.draw_line(top, tip, Kit.INK, 3.5)
		c.draw_line(top, tip, Color("fff6e4"), 1.6)
		c.draw_circle(tip, 2.6, Color("fff6e4"))

## The pose of the fighter, in the frame of the hammock (x toward the middle, y up).
func _pose(i: int) -> Dictionary:
	var h: Dictionary = s.ham[i]
	var t: int = s.t
	var sm: int = h.smash
	var p := {"hip": Vector2(-30, -4), "chest": CHEST, "head": HEAD, "knee": Vector2(-62, 4), "pillow": REST, "pang": 0.0,
		"face": "calm", "kick": 0.0, "lazy": sin(t * 0.11 + i * 1.7)}
	var kick := Kit.swell(Kit.span(int(h.kick), 0, 16)) if int(h.kick) < 16 else 0.0
	p.kick = kick
	p.chest += Vector2(5, 3) * kick
	p.head += Vector2(4, 4) * kick
	p.pillow += Vector2(0, 6) * kick
	if sm >= 0:
		p.pillow = _pillow_at(sm)
		var wind := Kit.swell(Kit.span(sm, 0, 10))
		var go := Kit.ease_out(Kit.span(sm, 8, 11)) * (1.0 - Kit.ease_io(Kit.span(sm, 15, SMASH)))
		p.chest += Vector2(-6, 8) * wind + Vector2(14, -2) * go
		p.head += Vector2(-6, 12) * wind + Vector2(16, -8) * go
		p.pang = -1.1 * wind + 0.45 * go
		p.face = "shout" if sm < 16 else "calm"
	if int(h.hurt) < 22:
		var hurt := Kit.swell(Kit.span(int(h.hurt), 0, 22))
		p.head += Vector2(-24, 16) * hurt
		p.chest += Vector2(-10, 8) * hurt
		p.pillow += Vector2(-26, 22) * hurt
		p.pang += 0.9 * hurt
		p.face = "ouch"
	if int(h.bad) < 26:
		var bad := 1.0 - Kit.span(int(h.bad), 0, 26)
		p.pillow = p.pillow.lerp(Vector2(40, 86 + 12 * sin(t * 0.8)), bad * 0.8)
		p.pang += 0.5 * sin(t * 0.7) * bad
		p.face = "scared"
	elif float(h.wob) > 0.4 and p.face == "calm":
		p.face = "scared"
	if int(h.dizzy) > 0:
		p.face = "dizzy"
	if h.win and s.phase == "end":
		var k := Kit.overshoot(Kit.span(s.pt, 0, 22))
		p.hip = p.hip.lerp(Vector2(-14, 8), k)
		p.chest = p.chest.lerp(Vector2(-8, 50), k)
		p.head = p.head.lerp(Vector2(-1, 90), k)
		p.knee = p.knee.lerp(Vector2(-36, -10), k)
		p.pillow = p.pillow.lerp(Vector2(-2, 172 + 6 * sin(s.pt * 0.3)), k)
		p.pang = sin(s.pt * 0.3) * 0.15
		p.face = "shout"
	return p

func _pillow_at(sm: int) -> Vector2:
	if sm < 7:
		return REST.lerp(RAISED, Kit.ease_out(sm / 7.0))
	if sm < 10:
		return RAISED.lerp(STRIKE, Kit.ease_in(Kit.span(sm, 7, 10)))
	if sm < 15:
		return STRIKE
	return STRIKE.lerp(REST, Kit.ease_io(Kit.span(sm, 15, SMASH)))

static func _v(p: Vector2) -> Vector2:
	return Vector2(p.x, -p.y)

func _body(c: CanvasItem, i: int) -> void:
	var p := _pose(i)
	var cloth: Color = Hero.CLOTH[i]
	var trim: Color = Hero.TRIM[i]
	var dark := cloth.darkened(0.35)
	var hip := _v(p.hip)
	var chest := _v(p.chest)
	var head := _v(p.head)
	var knee := _v(p.knee)
	var lazy: float = p.lazy
	var kick: float = p.kick
	# shins up in the air, the bare feet swinging; a kick whips them down and back up
	for k in 2:
		var side := -1.0 if k == 0 else 1.0
		var ang := 0.3 + 0.3 * lazy * side - 1.55 * kick + 0.15 * side * kick
		var kn := knee + Vector2(8 * k, 0)
		var foot := kn + Vector2(sin(ang) * 40.0, -cos(ang) * 40.0)
		var col := dark.darkened(0.25) if k == 0 else dark
		Kit.limb(c, hip + Vector2(4 * k, 2), kn, 13, 10, col)
		Kit.limb(c, kn, foot, 10, 7, col)
		var sole := foot + Vector2(sin(ang - 1.5) * 13.0, -cos(ang - 1.5) * 13.0)
		Kit.limb(c, foot, sole, 7, 6, SKIN.darkened(0.2) if k == 0 else SKIN)
		c.draw_line(foot + Vector2(sin(ang - 1.5), -cos(ang - 1.5)) * 3.0, sole, trim, 3.0)
	Kit.limb(c, hip, chest, 19, 22, cloth)
	c.draw_line(chest + Vector2(-14, -10), chest + Vector2(6, -20), cloth.lightened(0.3), 4)
	_head(c, i, head, chest, str(p.face))

func _head(c: CanvasItem, i: int, head: Vector2, chest: Vector2, face: String) -> void:
	var h: Dictionary = s.ham[i]
	var trim: Color = Hero.TRIM[i]
	var w: float = h.w
	var wave := sin(s.t * 0.17 + i) * 4.0
	for k in 2:
		var tail := PackedVector2Array([head + Vector2(-16, -8), head + Vector2(-30, -4 + k * 7 - wave * 0.4 - 60.0 * absf(w)),
			head + Vector2(-44 - 140.0 * w, 2 + k * 9 - wave - 120.0 * absf(w))])
		c.draw_polyline(tail, Kit.INK, 8)
		c.draw_polyline(tail, trim, 4)
	Kit.limb(c, chest + Vector2(10, -12), head, 8, 8, SKIN)
	Kit.disc(c, head, 19, SKIN)
	c.draw_line(head + Vector2(-19, -8), head + Vector2(17, -11), trim, 8)
	var eye := head + Vector2(9, -2)
	match face:
		"ouch":
			c.draw_line(eye + Vector2(-4, -4), eye + Vector2(4, 4), Kit.INK, 3.0)
			c.draw_line(eye + Vector2(-4, 4), eye + Vector2(4, -4), Kit.INK, 3.0)
			c.draw_circle(head + Vector2(11, 9), 4.5, Kit.INK)
		"dizzy":
			c.draw_arc(eye, 4.5, 0.0, TAU * 0.8, 8, Kit.INK, 2.5)
			c.draw_line(head + Vector2(5, 10), head + Vector2(15, 8), Kit.INK, 2.5)
		_:
			c.draw_circle(eye, 5.6 if face == "scared" else 5.0, Color.WHITE)
			c.draw_circle(eye + Vector2(1.8, 0.4), 2.6, Kit.INK)
			var brow := -2.5 if face == "scared" else 2.5
			c.draw_line(eye + Vector2(-6, -7 - brow), eye + Vector2(6, -7 + brow), Kit.INK, 3.0)
			if face == "shout":
				c.draw_circle(head + Vector2(12, 9), 5.5, Kit.INK)
				c.draw_circle(head + Vector2(12, 10.5), 2.8, Color("d84b5a"))
			elif face == "scared":
				c.draw_arc(head + Vector2(11, 11), 4.5, PI, TAU, 6, Kit.INK, 2.5)
			else:
				c.draw_line(head + Vector2(6, 9), head + Vector2(15, 8), Kit.INK, 2.5)

## The pillow and the two arms that hold it: elbows on the rim, hands at the back of the pillow.
func _held(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.ham[i]
	var p := _pose(i)
	var at := _v(p.pillow)
	var chest := _v(p.chest)
	var pang: float = p.pang
	var sm: int = h.smash
	var squash: bool = h.hit_done and sm >= 10 and sm < 17
	var back := Vector2(-cos(pang), sin(pang)) * 30.0
	var across := Vector2(sin(pang), cos(pang)) * 8.0
	var hand_far := at + back - across
	var hand_near := at + back + across
	if h.win and s.phase == "end":           # held high over the head by both corners
		var k := Kit.ease_out(Kit.span(s.pt, 0, 16))
		hand_far = hand_far.lerp(at + Vector2(-38, 12), k)     # wide, so the shouting face shows between the arms
		hand_near = hand_near.lerp(at + Vector2(38, 12), k)
	var shoulder_far := chest + Vector2(6, -8)
	var shoulder_near := chest + Vector2(14, -4)
	var elbow := Kit.joint(shoulder_far, hand_far, 30, 30, 1)
	Kit.limb(c, shoulder_far, elbow, 7, 6, SKIN.darkened(0.18))
	Kit.limb(c, elbow, hand_far, 6, 5, SKIN.darkened(0.18))
	_pillow(c, at, -pang, float(h.full), squash)
	elbow = Kit.joint(shoulder_near, hand_near, 30, 30, 1)
	Kit.limb(c, shoulder_near, elbow, 7, 6, SKIN)
	Kit.limb(c, elbow, hand_near, 6, 5, SKIN)
	Kit.disc(c, hand_near, 7, SKIN)
	Kit.disc(c, hand_far, 6, SKIN.darkened(0.18))
	if h.win and s.phase == "end" and s.pt >= 8:   # the arms go up behind the head: the shout stays in view
		_head(c, i, _v(p.head), chest, "shout")

func _pillow(c: CanvasItem, at: Vector2, ang: float, full: float, squash: bool) -> void:
	var sx := 1.18 if squash else 1.0
	var sy2 := 0.72 if squash else 1.0
	var hw := 34.0 * sx
	var hh := (7.0 + 14.0 * full) * sy2
	var puff := 3.0 + 6.0 * full
	var pts := PackedVector2Array()
	var corners := [Vector2(-hw, -hh), Vector2(hw, -hh), Vector2(hw, hh), Vector2(-hw, hh)]
	for k in 4:
		var a: Vector2 = corners[k]
		var b: Vector2 = corners[(k + 1) % 4]
		var out := (b - a).orthogonal().normalized() * -puff
		if k % 2 == 1:
			out *= 0.6
		for j in 5:
			var u := j / 5.0
			pts.append((a.lerp(b, u) + out * 4.0 * u * (1.0 - u)).rotated(ang) + at)
	Kit.shape(c, pts, Color("fbf3e4") if full > 0.0 else Color("efe4d2"), 3.0)
	var inner := PackedVector2Array()
	for q in pts:
		inner.append(at + (q - at) * 0.8)
	inner.append(inner[0])
	c.draw_polyline(inner, Color("3d7cc9"), 2.0)
	c.draw_line(at + Vector2(-hw * 0.5, -hh * 0.5).rotated(ang), at + Vector2(hw * 0.4, -hh * 0.62).rotated(ang), Color(1, 1, 1, 0.8), 3.0)
	for k in 3:
		c.draw_circle(at + Vector2(-12 + k * 12, (3 - (k % 2) * 6) * sy2).rotated(ang), 2.2, Color("e2352f"))

## Rolled once over its ropes: the cloth wraps the fighter like the paper of a sweet, pinched and twisted at both ends,
## tight over the head, the shoulders and the hips, with two bare feet kicking outside.
func _cocoon(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.ham[i]
	var colors: Array = STRIPES[i]
	var st_t: int = h.st_t
	var t: int = s.t
	var squirm := sin(t * 0.42) * (1.0 if h.st == "wrapped" else 0.3)
	var tops := PackedVector2Array()
	var bots := PackedVector2Array()
	var n := 23
	for k in n:
		var x := lerpf(-66.0, 66.0, float(k) / (n - 1))
		var mid := 24.0 * pow(x / 70.0, 2) - 4.0         # the weight sags the middle
		var hx := 42.0 + 3.0 * squirm
		var thick := 15.0 + 17.0 * exp(-pow((x - hx) / 12.0, 2)) - 4.0 * exp(-pow((x - hx + 15.0) / 5.0, 2)) \
			+ 12.0 * exp(-pow((x - 14.0 - squirm) / 13.0, 2)) + 11.0 * exp(-pow((x + 22.0 - 2.0 * squirm) / 15.0, 2)) \
			+ 5.0 * exp(-pow((x + 46.0) / 8.0, 2))
		thick *= 1.0 - 0.8 * pow(absf(x) / 66.0, 5)
		tops.append(Vector2(x, -(mid + thick)))
		bots.append(Vector2(x, -(mid - thick * 0.7)))
	# the paper ends: pinched, twisted, flared toward the ropes
	for e in [-1.0, 1.0]:
		var pinch_t: Vector2 = tops[0] if e < 0.0 else tops[n - 1]
		var pinch_b: Vector2 = bots[0] if e < 0.0 else bots[n - 1]
		var pinch := (pinch_t + pinch_b) * 0.5
		var knot := Vector2(e * (HALF + 24.0), -46.0)
		var neck := pinch.lerp(knot, 0.35)
		var flare_a := knot + Vector2(-e * 4.0, -20.0 - 3.0 * squirm)
		var flare_b := knot + Vector2(-e * 1.0, 17.0)
		var fan := PackedVector2Array([pinch_t, neck + Vector2(0, -3.0), flare_a, knot + Vector2(e * 5.0, -6.0), knot + Vector2(e * 6.0, 6.0), flare_b,
			neck + Vector2(0, 3.0), pinch_b])
		Kit.shape(c, fan, Color(colors[0]).lightened(0.1), 3.0)
		for k in 4:
			var edge: Vector2 = flare_a.lerp(flare_b, 0.12 + 0.25 * k)
			c.draw_line(neck, edge, Color(colors[3]), 2.0)
		# the twist: three short turns of the paper at the neck
		for k in 3:
			var at := pinch.lerp(neck, 0.25 + 0.3 * k)
			c.draw_line(at + Vector2(-e * 3.0, -6.0), at + Vector2(e * 3.0, 6.0), Kit.INK, 2.5)
		Kit.disc(c, knot, 5.0, ROPE.darkened(0.15), 2.5)
	var body := PackedVector2Array(tops)
	for k in n:
		body.append(bots[n - 1 - k])
	c.draw_colored_polygon(body, colors[1])
	var scroll := fmod(t * (1.6 if h.st != "wrapped" else 0.25), 22.0)
	for b in 8:
		var x0 := -66.0 + b * 22.0 + scroll - 22.0
		var x1 := x0 + 10.0
		if x0 < -64.0 or x1 + 8.0 > 64.0:
			continue
		var poly := PackedVector2Array([_at(bots, x0, -66.0, 66.0), _at(bots, x1, -66.0, 66.0), _at(tops, x1 + 8.0, -66.0, 66.0), _at(tops, x0 + 8.0, -66.0, 66.0)])
		c.draw_colored_polygon(poly, colors[[0, 2, 4, 3][b % 4]])
	# light from above: the underside of the roll in shade
	var shade := PackedVector2Array()
	for k in n:
		shade.append(bots[k].lerp(tops[k], 0.38))
	for k in n:
		shade.append(bots[n - 1 - k])
	c.draw_colored_polygon(shade, Color(0.1, 0.03, 0.08, 0.28))
	var line := PackedVector2Array(body)
	line.append(body[0])
	c.draw_polyline(line, Kit.INK, 3.0)
	# the cloth pulled tight: a shine over the head and the hips, creases running from the bumps to the pinched ends
	for x in [42.0 + 3.0 * squirm, -22.0 + 2.0 * squirm]:
		var top := _at(tops, x, -66.0, 66.0)
		c.draw_arc(top + Vector2(0, 9), 9.0, PI * 1.15, PI * 1.85, 6, Color(1, 1, 1, 0.55), 3.0)
	for k in 4:
		var x: float = [27.0, 0.0, -38.0, 56.0][k]
		var a := _at(tops, x, -66.0, 66.0).lerp(_at(bots, x, -66.0, 66.0), 0.25)
		var b := _at(tops, x + (-9.0 if k < 3 else 6.0), -66.0, 66.0).lerp(_at(bots, x, -66.0, 66.0), 0.7)
		c.draw_line(a, b, Color(Kit.INK, 0.6), 2.0)
	# the two bare feet, kicking out of the seam near the outer end
	var cloth: Color = Hero.CLOTH[i]
	for k in 2:
		var x := -44.0 + k * 12.0
		var root := _at(tops, x, -66.0, 66.0) + Vector2(0, 5)
		var ang := 0.4 * sin(t * 0.5 + k * 2.2) - 0.3 + 0.15 * k
		var dir := Vector2(sin(ang), -cos(ang))
		var ankle := root + dir * 20.0
		var col := cloth.darkened(0.45 + 0.15 * (1 - k))
		Kit.limb(c, root, ankle, 6, 5, col)
		_foot(c, ankle, dir, k == 0)
	if h.st == "wrapped" and st_t % 40 < 14:
		var top := _at(tops, 42.0, -66.0, 66.0)
		var u := float(st_t % 40) / 14.0
		for k in 3:
			var a := -0.6 + k * 0.6
			c.draw_line(top + Vector2(sin(a), -cos(a)) * (14 + 10 * u), top + Vector2(sin(a), -cos(a)) * (24 + 10 * u), Kit.INK, 3.0)

## A bare foot seen from behind and below: heel at the ankle, the pale sole, five toes at the far end.
func _foot(c: CanvasItem, ankle: Vector2, dir: Vector2, far: bool) -> void:
	var side := dir.orthogonal()
	var skin := SKIN.darkened(0.15) if far else SKIN
	var heel := ankle + dir * 2.0 - side * 4.0
	var ball := ankle + dir * 14.0 + side * 3.0
	var pts := PackedVector2Array()
	for k in 12:
		var a := TAU * k / 12.0
		var along := (cos(a) * 0.5 + 0.5)
		var width := lerpf(5.5, 7.5, along)
		pts.append(heel.lerp(ball, along) + side * sin(a) * width + dir * cos(a) * 3.0)
	Kit.shape(c, pts, skin, 2.5)
	var sole := PackedVector2Array()
	for q in pts:
		sole.append(q.lerp(heel.lerp(ball, 0.5) - side * 1.5, 0.45))
	c.draw_colored_polygon(sole, skin.lightened(0.35))
	for k in 5:
		var u := (k - 2.0) / 2.0
		var toe := ball + dir * (6.5 - 1.2 * absf(u) - (0.8 if k == 0 else 0.0)) + side * u * 5.2
		Kit.disc(c, toe, 2.8 if k == 0 or k == 4 else 2.3, skin, 1.5)

static func _at(pts: PackedVector2Array, x: float, x0: float, x1: float) -> Vector2:
	var f := clampf((x - x0) / (x1 - x0), 0.0, 1.0) * (pts.size() - 1)
	var k := mini(int(f), pts.size() - 2)
	return pts[k].lerp(pts[k + 1], f - k)

func _star(c: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for k in 10:
		var a := -PI / 2.0 + k * PI / 5.0
		pts.append(at + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.45))
	Kit.shape(c, pts, col, 2.0)

## Feathers: each puff is one record, every feather of it follows from its number. They fall slowly, rock like leaves,
## and stay where they land.
func _feathers(c: CanvasItem, landed: bool) -> void:
	for p in s.puffs:
		var age := float(s.t - int(p.t0))
		if age < 0.0:
			continue
		var n: int = p.n
		var seed_n: int = p.seed
		var power: float = p.pow
		var x0: float = p.x
		var y0: float = p.y
		var z0: float = p.z
		var vx: float = p.vx
		for k in n:
			var sd := seed_n + k * 13
			var a := TAU * Kit.noise(sd)
			var sp := (1.5 + 4.5 * Kit.noise(sd + 1)) * power
			var vx0 := cos(a) * sp + vx
			var vz0 := sin(a) * sp * 0.8 + 1.4
			var vt := 0.38 + 0.3 * Kit.noise(sd + 3)
			var tau := 9.0
			var t_land := (z0 + (vz0 + vt) * tau) / vt
			var down := age >= t_land
			if down != landed:
				continue
			var tt := minf(age, t_land)
			var e := tau * (1.0 - exp(-tt / tau))
			var ws := 0.045 + 0.04 * Kit.noise(sd + 5)
			var ph := TAU * Kit.noise(sd + 6)
			var grow := 1.0 - exp(-tt / 20.0)
			var x := x0 + vx0 * e + (9.0 + 9.0 * Kit.noise(sd + 4)) * sin(ws * tt + ph) * grow
			var z := maxf(z0 - vt * tt + (vz0 + vt) * e, 0.0)
			var y := y0 + (Kit.noise(sd + 2) - 0.5) * 0.3 * tt
			var ang := a + cos(ws * tt + ph) * 0.9 * grow
			if down:
				_feather(c, Vector2(x, y), ang * 0.3, 0.9, true)
			else:
				_feather(c, Vector2(x, y - z), ang, 1.0 + 0.3 * Kit.noise(sd + 7), false)

func _feather(c: CanvasItem, at: Vector2, ang: float, size: float, flat: bool) -> void:
	var dir := Vector2(cos(ang), sin(ang)) * size
	var nor := dir.orthogonal()
	var pts := PackedVector2Array([at - dir * 7.0, at - dir * 2.0 + nor * 3.0, at + dir * 4.0 + nor * 2.6, at + dir * 7.5,
		at + dir * 3.0 - nor * 2.2, at - dir * 3.0 - nor * 1.6])
	if flat:
		c.draw_colored_polygon(pts, Color(0.95, 0.92, 0.86, 0.9))
		return
	c.draw_colored_polygon(pts, Color("fffaf0"))
	var line := PackedVector2Array(pts)
	line.append(pts[0])
	c.draw_polyline(line, Color(0.42, 0.36, 0.34), 1.0)
	c.draw_line(at - dir * 9.0, at + dir * 6.0, Color("bba98e"), 1.0)

func _pops(c: CanvasItem) -> void:
	for p in s.pops:
		var age := float(s.t - int(p.t))
		var n: int = p.n
		var rise := Kit.ease_out(Kit.span(age, 0, 30)) * 34.0
		var col: Color = Hero.CLOTH[int(p.i)].lightened(0.3)
		if age > 50.0:
			col.a = 1.0 - Kit.span(age, 50, 70)
		Kit.text(c, "+%d" % n, Vector2(float(p.x), float(p.y) - rise), 30 if n == 100 else 46, col)

func make_sounds() -> Dictionary:
	return {
		"bell": Synth.mix([Synth.tone(659, 657, 0.9, 0.3), Synth.tone(1318, 1316, 0.5, 0.15)]),
		"pump": Synth.mix([Synth.hiss(0.22, 0.18, 0.55), Synth.tone(180, 260, 0.16, 0.18, "triangle", 0.03)]),
		"creak": Synth.mix([Synth.tone(300, 410, 0.18, 0.1, "square", 0.03), Synth.after(Synth.hiss(0.02, 0.15, 0.1), Synth.tone(420, 330, 0.12, 0.08, "square"), 0.12)]),
		"wobble": Synth.mix([Synth.tone(240, 150, 0.32, 0.25, "triangle"), Synth.tone(254, 160, 0.32, 0.18, "triangle")]),
		"swish": Synth.hiss(0.16, 0.22, 0.2),
		"whump": Synth.mix([Synth.tone(130, 60, 0.2, 0.6), Synth.hiss(0.35, 0.35, 0.65)]),
		"whump_big": Synth.mix([Synth.tone(120, 45, 0.32, 0.7), Synth.hiss(0.6, 0.45, 0.7)]),
		"spin": Synth.tone(200, 900, 0.5, 0.18, "saw", 0.05),
		"mmf": Synth.after(Synth.tone(170, 150, 0.22, 0.25, "square", 0.02), Synth.tone(190, 140, 0.25, 0.22, "square", 0.02), 0.2),
		"burst": Synth.after(Synth.mix([Synth.tone(160, 50, 0.4, 0.6), Synth.hiss(0.5, 0.55, 0.5)]), Synth.hiss(1.2, 0.25, 0.85), 0.15),
		"cheer": Synth.mix([Synth.hiss(1.5, 0.22, 0.6), Synth.tone(392, 392, 0.3, 0.2, "square"), Synth.after(Synth.tone(494, 494, 0.25, 0.2, "square"), Synth.tone(784, 784, 0.7, 0.22, "square"), 0.2)]),
	}
