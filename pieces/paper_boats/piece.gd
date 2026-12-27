extends "res://kit/piece.gd"
## PAPER BOATS, a party game for one to four friends. It has rained in Porto Alegre and a small river runs along the kerb.
## Storyboard
##   0 s     Everybody puts his boat into the gutter, an arrow over each head, and runs along on the pavement. The street rolls by.
##   Stamp   Kick or jump: a foot comes down, a wave runs forward, lifts the boat, and a moment later it dips and shoots ahead.
##           Two dots on the water show the good place, a step behind the boat. On top of a boat it only gets it wet.
##   Turn    Punch slaps the water: the boat goes over to the other side of the river (or where up and down point).
##   Wet     Paper drinks: it gets dark from below, hangs at the edges, sits deeper and is slow. Too much, and it goes down with
##           bubbles; a new one is folded a little behind. Under a striped roof it dries.
##   Whirl   A drain with a whirl. Slowly into it: round and round. Fast into it: it throws the boat forward.
##   Duck    She swims behind the last boat, very seriously, and pushes it with her beak.
##   Three: the river opens to the whole street in the middle part. Four: two gutters that come together after half of the way.
##   22 s    The river ends over the lake. Every boat flies over the edge, in slow motion, and lands. The best one sails into the
##           sun, and a tiny captain in it salutes.
const LONG := 3900.0            # the way to the lake
const LATE := 1400              # the tick after which nobody has to wait any more
const FOLD := 64
const ENDING := 160
const BEST := 74.0              # a stamp this far behind the boat pushes most
const ROOFS := [520.0, 1330.0, 2120.0, 2900.0]
const ROOF_LONG := 300.0
const DRAINS := [900.0, 1760.0, 2560.0, 3330.0]
const PAPER := Color("fdf8ee")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Paper boats", "city": "porto_alegre", "seconds": 27, "versus": true, "players": 4}

func start() -> void:
	s.luck = rand_int(0, 9999)
	if s.players == 1:
		s.rival = 0
		s.heroes.append(Hero.make(1, 300.0, 380.0, 1))
	var n: int = s.heroes.size()
	s.cam = 0.0
	s.boats = []
	s.me = []
	for i in n:
		var place: int = (i + int(s.luck)) % n
		s.me.append({"old": 0, "off": 0.0, "stamp": 0, "slap": 0, "slip": 0, "go": 0, "extra": 0, "row": place})
		var lane := (0.45 if rand_int(0, 1) == 0 else -0.45) if n == 3 else (-0.45 if place % 2 == 0 else 0.45)
		s.boats.append({"x": 300.0 + (46.0 * int(place in [0, 3]) if n == 4 else 34.0 * place), "u": [-0.4, 0.4, 0.0][place] if n == 3 else lane, "side": 0 if n < 4 else place / 2, "v": 0.6, "uv": 0.0, "wet": 0.0, "bob": 0.0, "tilt": 0.0,
			"st": "float", "t": 0, "spin": 0.0, "place": 0, "sunk": 0, "aim": lane})
		var h: Dictionary = s.heroes[i]
		h.x = 130.0 + (96.0 if n > 2 else 150.0) * place
		h.y = _row(i)
		h.dir = 1
	s.waves = []
	s.leaves = []
	for q in 14:
		s.leaves.append({"x": 620.0 + 225.0 * q + rand_float(-60, 60), "u": rand_float(-0.8, 0.8), "side": q % 2, "v": 0.0, "kind": 0 if q % 4 != 3 else 1, "t": q * 20})
	s.drain_side = []
	for q in DRAINS.size():
		s.drain_side.append(1 if rand_int(0, 1) == 0 else -1)
	s.drops = []
	s.pops = []
	s.duck = {"x": 60.0, "u": 0.0, "side": 0, "push": 0}
	s.home = 0                 # how many have arrived
	s.over = -1
	s.best = []
	s.hold = 0
	_count()

func _row(i: int) -> float:
	return 360.0 + 11.0 * s.me[i].row

func _count() -> void:
	for i in s.heroes.size():
		var n := int(clampf(s.boats[i].x - 300.0, 0.0, LONG - 300.0) / 12.0) + int(s.me[i].extra)
		if i < s.players:
			s.score[i] = n
		else:
			s.rival = n

# ---------------------------------------------------------------- the river

## The middle of the river at x, for the boats of one side, and half its width.
func _river(x: float, side: int) -> Vector2:
	if s.heroes.size() == 4:
		var one := Kit.ease_io(Kit.span(x, 1850, 2100))
		return Vector2(lerpf(424.0 if side == 0 else 474.0, 450.0, one), lerpf(17.0, 42.0, one))
	if s.heroes.size() == 3:
		var open := Kit.ease_io(Kit.span(x, 1150, 1400)) * (1.0 - Kit.ease_io(Kit.span(x, 2850, 3100)))
		return Vector2(456.0, lerpf(30.0, 46.0, open))
	return Vector2(456.0, 32.0)

func _y_at(x: float, side: int, u: float) -> float:
	var r := _river(x, side)
	return r.x + r.y * 0.8 * u

func _roofed(x: float) -> bool:
	for r in ROOFS:
		if x > r and x < r + ROOF_LONG:
			return true
	return false

func _flow(x: float) -> float:
	return 1.45 + 0.9 * Kit.span(x, 2900, 3700)

# ---------------------------------------------------------------- one tick

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 54)
	for d in s.drops:
		d.t += 1
		d.x += d.vx
		d.z += d.vz
		d.vz -= 0.45
	s.drops = s.drops.filter(func(d): return d.t < 40 and d.z > -4.0)
	if s.hold > 0:
		s.hold -= 1
		return
	var hands := []
	for i in s.heroes.size():
		hands.append(inputs[i] if i < s.players else _think(i))
	for q in s.heroes.size():
		var i: int = (q + int(s.t)) % s.heroes.size()
		if s.t >= FOLD:
			_runner(i, hands[i])
		else:
			s.me[i].old = hands[i]
	if s.t < FOLD:                                      # everybody folds his boat, side by side
		for h in s.heroes:
			h.st = "idle"
		if s.t in [14, 30, 46]:
			play("fold")
		if s.t == FOLD - 1:
			play("wet")
		_count()
		return
	_elbow()
	for w in s.waves:
		w.t += 1
		w.x += 7.5
	s.waves = s.waves.filter(func(w): return w.t < 30)
	for q in s.boats.size():
		_boat((q + int(s.t)) % s.boats.size())
	for l in s.leaves:
		l.t += 1
		l.v = lerpf(l.v, 0.7, 0.05)
		l.x += l.v
	_the_duck()
	var lead := 0.0
	for b in s.boats:
		lead = maxf(lead, b.x)
	s.cam = clampf(maxf(s.cam, lerpf(s.cam, lead - 600.0, 0.06)), 0.0, LONG - 470.0)
	if s.over < 0 and (s.home == s.boats.size() or s.t > LATE + 260):
		s.over = s.t
	if s.over >= 0 and s.t - s.over == 6:
		_decide()
	_count()

func finished() -> bool:
	return s.over >= 0 and s.t - s.over >= ENDING

func _decide() -> void:
	_count()
	var all := []
	for i in s.heroes.size():
		all.append(s.score[i] if i < s.players else s.rival)
	for i in all.size():
		if all[i] == all.max():
			s.best.append(i)
			Hero.cheer(s.heroes[i])
	play("cheer")

func _runner(i: int, input: int) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var b: Dictionary = s.boats[i]
	var pressed: int = input & ~int(m.old)
	m.old = input
	h.y = _row(i)
	if h.st == "cheer":
		h.t += 1
		return
	if m.slip > 0:
		m.slip -= 1
		h.st = "down" if m.slip > 14 else "guard"
		h.t = 40 - m.slip if m.slip > 14 else 14 - m.slip
		return
	var dx := int(input & Kit.RIGHT != 0) - int(input & Kit.LEFT != 0)
	if dx == 0:
		m.off *= 0.94                                   # the feet find the good place by themselves
	m.off = clampf(m.off + 3.6 * dx, -150.0, 190.0)
	var goal: float = minf(b.x - BEST - 14.0 + m.off, LONG - 60.0)
	if b.st in ["fly", "land"]:
		goal = LONG - 60.0 - 74.0 * (b.place - 1)
	var step := clampf(goal - h.x, -5.0, 5.6)
	if m.stamp > 0 or m.slap > 0:
		step *= 0.45
	h.x += step
	if absf(step) > 0.8:
		h.st = "walk"
		h.t += 1
		h.dir = 1 if step > -1.5 else -1
	elif h.st != "idle":
		h.st = "idle"
		h.t = 0
	else:
		h.t += 1
		h.dir = 1
	m.stamp = maxi(int(m.stamp) - 1, 0)
	m.slap = maxi(int(m.slap) - 1, 0)
	if m.stamp == 7:
		_splash(i)
	if s.t < FOLD + 12 or b.st in ["fly", "land"]:
		return
	if m.stamp == 0 and m.slap == 0:
		if pressed & (Kit.KICK | Kit.JUMP):
			m.stamp = 16
		elif pressed & Kit.PUNCH:
			m.slap = 16
			_turn(i, input)
	if i >= s.players and rand_int(0, 230) == 0 and s.t > 200:       # the rival looks at his boat and forgets his feet
		m.slip = 46
		play("slip")

## The foot comes down: a wave runs forward, and what is right under it gets wet.
func _splash(i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var side: int = s.boats[i].side
	s.waves.append({"x": h.x + 14.0, "x0": h.x + 14.0, "t": 0, "side": side, "who": i, "hit": []})
	for q in 9:
		s.drops.append({"x": h.x + 14.0, "y": _river(h.x, side).x, "z": 4.0, "vx": rand_float(-3.4, 3.8), "vz": rand_float(2.5, 7.0), "t": 0})
	for j in s.boats.size():
		var b: Dictionary = s.boats[j]
		if b.st != "float" or not _same(b, side):
			continue
		var d: float = absf(b.x - h.x - 14.0)
		if d < 42.0:
			b.wet += 0.2
			b.bob = -5.0
			play("wet")
		elif d < 58.0:
			b.wet += 0.07
		if j == i and d < 260.0:                         # every stamp sprays his own boat a little
			b.wet += 0.034 if d < 105.0 else 0.05
	play("stamp")

func _same(b: Dictionary, side: int) -> bool:
	return b.side == side or b.x > 2000.0

func _turn(i: int, input: int) -> void:
	var h: Dictionary = s.heroes[i]
	var b: Dictionary = s.boats[i]
	h.dir = 1
	play("slap")
	if b.st != "float" or absf(b.x - h.x) > 175.0:
		return
	var way := 1.0 if input & Kit.DOWN else -1.0 if input & Kit.UP else (-1.0 if b.aim > 0.0 else 1.0)
	b.aim = 0.75 * way
	b.uv += 0.03 * way
	b.wet += 0.02
	for q in 5:
		s.drops.append({"x": b.x - 20.0, "y": _y_at(b.x, b.side, b.u), "z": 2.0, "vx": rand_float(-1.5, 2.0), "vz": rand_float(2.0, 4.5), "t": 0})

## Runners who share a place push each other aside.
func _elbow() -> void:
	for i in s.heroes.size():
		for j in i:
			var a: Dictionary = s.heroes[j]
			var b: Dictionary = s.heroes[i]
			var near: float = 40.0 - absf(a.x - b.x)
			if near > 0.0:
				var way := 1.0 if b.x > a.x or b.x == a.x and (s.me[i].row > s.me[j].row) == (int(s.luck) % 2 == 0) else -1.0
				a.x -= way * near * 0.08
				b.x += way * near * 0.08

func _boat(i: int) -> void:
	var b: Dictionary = s.boats[i]
	b.t += 1
	b.bob *= 0.9
	b.tilt = lerpf(b.tilt, 0.0, 0.12)
	match b.st:
		"sink":
			b.v *= 0.94
			b.x += b.v
			if b.t == 60:                               # folds a new one, a little behind
				b.st = "float"
				b.t = 0
				b.x = maxf(b.x - 90.0, 300.0)
				b.v = 1.0
				b.wet = 0.0
				b.bob = 10.0
				play("fold")
			return
		"spin":
			b.spin += 0.34
			b.wet += 0.0022
			if b.t >= 46:
				b.st = "float"
				b.t = 0
				b.x += 46.0
				b.v = 2.0
				b.aim = -b.aim
			return
		"fly":
			if b.t >= 96:
				b.st = "land"
				b.t = 0
				play("splash")
				for q in 14:
					s.drops.append({"x": _air(b).x + s.cam, "y": 452.0, "z": 2.0, "vx": rand_float(-4, 4), "vz": rand_float(2, 7), "t": 0})
			return
		"land":
			return
	var lead := 0.0
	for o in s.boats:
		lead = maxf(lead, o.x)
	var flow: float = _flow(b.x) * (1.0 - 0.4 * b.wet)
	flow += 0.8 * Kit.span(lead - b.x, 200, 600)          # the last one gets help from the duck
	if s.t > LATE:
		flow += 3.0
	b.v = lerpf(b.v, flow, 0.022)
	b.x += b.v
	b.uv += (b.aim - b.u) * 0.004
	b.uv *= 0.9
	b.u = clampf(b.u + b.uv, -1.0, 1.0)
	for w in s.waves:                                       # the wave passes under it: up, down, ahead
		if i in w.hit or not _same(b, w.side) or w.x < b.x or w.x0 > b.x - 20.0:
			continue
		w.hit.append(i)
		var far: float = absf(b.x - w.x0 - BEST)
		var good := 1.0 - Kit.span(far, 22, 105)
		b.v += (0.1 + 2.6 * good) * (1.0 if w.who == i else 0.4) * (1.0 - 0.45 * minf(b.wet, 1.0))
		b.bob = 6.0 + 8.0 * good
		b.tilt = -0.3 * (0.4 + good)
		if good > 0.8 and i < 9:
			s.pops.append({"x": b.x, "y": _y_at(b.x, b.side, b.u) - 34.0, "t": 0, "n": 0, "who": i})
			play("whoosh")
	if _roofed(b.x):
		b.wet = maxf(b.wet - 0.0065, 0.0)
	else:
		b.wet += 0.0004
	for l in s.leaves:
		if l.kind < 2 and absf(l.x - b.x) < 24.0 and absf(l.u - b.u) < 0.42 and _same(b, l.side):
			if l.kind == 0:                                 # a leaf hangs on and slows it down
				b.v = minf(b.v, 1.3)
				l.v = 1.4
				l.u = clampf(l.u + (0.5 if l.u > b.u else -0.5), -1.0, 1.0)
			else:                                           # the cork: both jump apart
				b.aim = -signf(l.u - b.u + 0.001) * 0.75
				b.uv += b.aim * 0.05
				b.bob = 7.0
				l.v = b.v + 2.0
			play("knock")
	for q in DRAINS.size():
		if absf(DRAINS[q] - b.x) < 8.0 + b.v and b.u * s.drain_side[q] > 0.12 and b.get("last", -1) != q:
			b.last = q
			if b.v > 3.5:                                   # fast enough: once round, and away
				b.v = 7.5
				b.bob = 12.0
				b.tilt = -0.4
				s.pops.append({"x": b.x, "y": _y_at(b.x, b.side, b.u) - 34.0, "t": 0, "n": 20, "who": i})
				s.me[i].extra += 20
				play("sling")
			else:
				b.st = "spin"
				b.t = 0
				b.x = DRAINS[q]
				play("whirl")
			return
	if b.wet >= 1.0:
		b.st = "sink"
		b.t = 0
		b.sunk += 1
		play("sink")
		return
	if b.x >= LONG:
		s.home += 1
		b.st = "fly"
		b.t = 0
		b.place = s.home
		var order: int = [150, 90, 45, 0][s.home - 1]
		var dry := int(5.0 * roundf(12.0 * (1.0 - minf(b.wet, 1.0))))
		s.me[i].extra += order + dry
		b.x = LONG
		s.pops.append({"x": LONG + 20.0, "y": 330.0 - 30.0 * (s.home - 1), "t": 0, "n": order + dry, "who": i})
		play("fly")
		if s.home == 1:
			s.hold = 3

func _the_duck() -> void:
	var d: Dictionary = s.duck
	var last := 0
	for i in s.boats.size():
		if s.boats[i].x < s.boats[last].x:
			last = i
	var b: Dictionary = s.boats[last]
	d.push = maxi(int(d.push) - 1, 0)
	if b.st in ["fly", "land"] or s.t < 160:
		d.x += 1.2
		return
	d.side = b.side
	d.u = lerpf(d.u, b.u, 0.05)
	d.x += clampf(b.x - 52.0 - d.x, -2.0, 4.2)
	if absf(d.x - b.x + 52.0) < 8.0 and s.t % 70 == 0 and b.st == "float":
		d.push = 16
		b.v += 1.1
		b.bob = 4.0
		play("quack")

## Over the edge: where a boat is on the screen while it flies and after it has landed.
func _air(b: Dictionary) -> Vector2:
	var u: float = Kit.span(b.t, 0, 96) if b.st == "fly" else 1.0
	u = u + 0.09 * sin(u * TAU)                             # slow in the middle of the flight
	var to := Vector2(900.0 - 92.0 * (b.place - 1), 452.0 + 12.0 * (b.place % 2))
	return Vector2(lerpf(LONG - s.cam, to.x, u), lerpf(440.0, to.y, u) - 260.0 * 4.0 * u * (1.0 - u) * 0.5)

# ---------------------------------------------------------------- the automatic players

func bot(p: int) -> int:
	return _think(p)

func _think(i: int) -> int:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var b: Dictionary = s.boats[i]
	var own: int = m.row * 97 + int(s.luck) * 5
	var beat := int(s.t / 24)
	if s.t < FOLD + 14 + int(16.0 * Kit.noise(own)) or b.st != "float" or m.stamp > 0 or m.slap > 0:
		return 0
	for q in DRAINS.size():                                 # a whirl ahead: over to the other side, unless he is fast
		var far: float = DRAINS[q] - b.x
		if far > 60.0 and far < 190.0 and b.aim * s.drain_side[q] > 0.0 and b.v < 3.2 and Kit.noise(q * 7 + own) < 0.7 and s.t % 9 == 0:
			return Kit.PUNCH
	var d: float = b.x - h.x - 14.0
	var brave := 0.5 + 0.3 * Kit.noise(own + 5)
	if b.wet > brave and not _roofed(b.x):
		return 0
	if absf(d - BEST - 6.0 + 30.0 * (Kit.noise(own + beat) - 0.5)) < 17.0 and Kit.noise(own + beat * 3 + 1) < 0.8:
		return Kit.KICK
	return 0

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var cam: float = s.cam
	_ground(c, cam)
	for r in ROOFS:
		_roof(c, r - cam)
	_water(c, cam)
	for q in DRAINS.size():
		for side in (2 if s.heroes.size() == 4 and DRAINS[q] < 1900.0 else 1):
			_drain(c, q, side, cam)
	for l in s.leaves:
		_leaf(c, l, cam)
	for w in s.waves:
		_wave(c, w, cam)
	var order := range(s.heroes.size())
	order.sort_custom(func(a, b): return s.heroes[a].y < s.heroes[b].y)
	for i: int in order:
		_body(c, i, cam)
	for i in s.boats.size():                                # the good place for the next stamp
		var b: Dictionary = s.boats[i]
		if b.st == "float" and s.over < 0 and s.t > FOLD:
			var x: float = b.x - BEST - cam
			var near := 1.0 - Kit.span(absf(s.heroes[i].x + 14.0 - b.x + BEST), 10, 60)
			for q in 2:
				var at := Vector2(x - 7.0 + 14.0 * q, _y_at(b.x - BEST, b.side, b.u) + 2.0)
				c.draw_circle(at, 6.0, Color(Kit.INK, 0.5))
				c.draw_circle(at, 4.0, Color(Hero.CLOTH[i].lightened(0.35), 0.45 + 0.55 * near))
	var fleet := range(s.boats.size())
	fleet.sort_custom(func(a, b): return _y_at(s.boats[a].x, s.boats[a].side, s.boats[a].u) < _y_at(s.boats[b].x, s.boats[b].side, s.boats[b].u))
	_draw_duck(c, cam)
	for i: int in fleet:
		_draw_boat(c, i, cam)
	for d in s.drops:
		var at := Vector2(d.x - cam, d.y - d.z)
		c.draw_circle(at, 4.6, Color(Kit.INK, 0.55))
		c.draw_circle(at, 3.2, Color(0.88, 0.97, 1.0))
	for p in s.pops:
		var at := Vector2(p.x - cam, p.y)
		if p.n == 0:
			var u := Kit.span(p.t, 0, 16)
			for q in 3:
				c.draw_line(at + Vector2(-34.0 - 30.0 * u, 6.0 + 9.0 * q), at + Vector2(-20.0 - 22.0 * u, 6.0 + 9.0 * q), Color(1, 1, 1, 0.9 * (1.0 - u)), 4.0)
			continue
		var up := Kit.ease_out(Kit.span(p.t, 0, 22))
		Kit.text(c, "+%d" % p.n, at + Vector2(0, -30.0 * up), 24 + int(p.n / 16.0), Color(Hero.CLOTH[p.who].lightened(0.4), 1.0 - Kit.span(p.t, 38, 54)))
	if s.t < 140:
		for i in s.heroes.size():
			var h: Dictionary = s.heroes[i]
			var tip := Vector2(h.x - cam + 4.0, h.y - 200.0 - 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[i])

## The pavement, the kerb and the street roll by; what is far behind them stands still.
func _ground(c: CanvasItem, cam: float) -> void:
	var edge := minf(LONG - cam, 960.0)
	if edge < 960.0:
		_lake(c, edge)
	c.draw_rect(Rect2(0, 334, edge, 206), Color("9a92a0"))
	c.draw_rect(Rect2(0, 334, edge, 5), Color("c9c0c8"))
	var first := int(cam / 74.0)
	for q in range(first, first + 15):                      # slabs, wet and shining
		var x := q * 74.0 - cam
		for y in 2:
			var w := x + 37.0 * y
			if w > edge - 4.0:
				continue
			var tone := 0.05 * Kit.noise(q * 2 + y)
			c.draw_rect(Rect2(w + 1, 341 + 30 * y, minf(72.0, edge - w - 2.0), 28), Color("8e8696").lightened(tone + 0.04))
			if Kit.noise(q * 5 + y) > 0.55:                 # a puddle holds a piece of the sky
				c.draw_set_transform(Vector2(minf(w + 34.0, edge - 40.0), 356 + 30 * y), 0.0, Vector2(1.0, 0.26))
				c.draw_circle(Vector2.ZERO, 26.0, Color("e59a86"))
				c.draw_circle(Vector2(-4, -6), 16.0, Color("f7bf94"))
				c.draw_set_transform(Vector2.ZERO)
	c.draw_rect(Rect2(0, 505, edge, 35), Color("5f5768"))
	first = int(cam / 120.0)
	for q in range(first, first + 10):
		var x := q * 120.0 - cam
		if x < edge - 70.0:
			c.draw_rect(Rect2(x, 520, 62, 6), Color("d8c9b0"))
			c.draw_line(Vector2(x + 80, 512), Vector2(x + 96, 513), Color("7d7488"), 3.0)

func _water(c: CanvasItem, cam: float) -> void:
	var edge := minf(LONG - cam, 960.0)
	var sides := 2 if s.heroes.size() == 4 else 1
	for side in sides:
		var top := PackedVector2Array()
		var low := PackedVector2Array()
		var x := 0.0
		while x < edge + 1.0:
			var r := _river(x + cam, side)
			top.append(Vector2(x, r.x - r.y))
			low.append(Vector2(x, r.x + r.y))
			x += 40.0
			if x > edge and x < edge + 40.0:
				x = edge
			if top.size() > 1 and top[-1].x >= edge:
				break
		if top.size() < 2:
			continue
		var kerb := PackedVector2Array()                    # stone on both sides
		for p in top:
			kerb.append(p + Vector2(0, -11))
		var back := low.duplicate()
		back.reverse()
		for p in back:
			kerb.append(p + Vector2(0, 8))
		c.draw_colored_polygon(kerb, Kit.INK)
		var stone := PackedVector2Array()
		for p in top:
			stone.append(p + Vector2(0, -9))
		var t2 := top.duplicate()
		t2.reverse()
		stone.append_array(t2)
		c.draw_colored_polygon(stone, Color("cbbfc4"))
		var bed := top.duplicate()
		bed.append_array(back)
		c.draw_colored_polygon(bed, Color("3f5f7e"))
		c.draw_polyline(low, Color("b5a8b0"), 5.0)
	for side in sides:
		for q in 26:                                        # streaks run with the flow, some carry the colour of the sky
			var v := fposmod(Kit.noise(q + 60 * side) * 1000.0 + s.t * (2.2 + 1.6 * Kit.noise(q + 7)) - cam, 1000.0) - 20.0
			if v > edge - 40.0:
				continue
			var r := _river(v + cam, side)
			var y := r.x + r.y * 0.82 * (2.0 * Kit.noise(q + 31) - 1.0)
			var tone: Color = [Color("f2a07c"), Color("6f9dba"), Color("ffd6a4")][q % 3]
			c.draw_line(Vector2(v, y), Vector2(v + 24.0 + 34.0 * Kit.noise(q + 3), y), Color(tone, 0.62), 3.0)
		for q in 34:                                        # foam at the kerb
			var fx := fposmod(q * 30.0 + s.t * 1.7 - cam, 1020.0) - 20.0
			if fx > edge - 6.0:
				continue
			var r := _river(fx + cam, side)
			c.draw_circle(Vector2(fx, r.x - r.y + 3.0 + 2.0 * sin(s.t * 0.1 + q)), 3.6 + 2.4 * Kit.noise(q), Color(1, 1, 1, 0.75))
			c.draw_circle(Vector2(fx + 13.0, r.x + r.y - 3.0), 2.6 + 2.0 * Kit.noise(q + 9), Color(1, 1, 1, 0.6))

## The lake under the sun: the street ends, the river falls over the edge.
func _lake(c: CanvasItem, edge: float) -> void:
	c.draw_rect(Rect2(edge, 334, 960 - edge, 206), Color("c9737a"))
	for q in 9:
		c.draw_rect(Rect2(edge, 334 + q * 23, 960 - edge, 23), Color("f3a071").lerp(Color("4d4a78"), q / 8.0))
	for q in 30:
		var y := 345.0 + 190.0 * Kit.noise(q)
		var x := edge + fposmod(Kit.noise(q + 40) * 600.0 + s.t * 0.3, 600.0)
		if x < 950.0:
			c.draw_line(Vector2(x, y), Vector2(minf(x + 20.0 + 40.0 * Kit.noise(q + 9), 960.0), y), Color(1.0, 0.87, 0.62, 0.6), 3.0)
	c.draw_rect(Rect2(edge - 2, 334, 8, 206), Kit.INK)
	c.draw_rect(Rect2(edge - 10, 338, 9, 202), Color("7b6f7c"))
	for q in 7:                                             # the fall
		var r := _river(LONG, 0)
		var y0 := r.x - r.y * 0.8 + q * r.y * 0.26
		var bend := PackedVector2Array([Vector2(edge - 4, y0), Vector2(edge + 16, y0 + 4), Vector2(edge + 26, y0 + 30), Vector2(edge + 28 + 2.0 * sin(s.t * 0.4 + q), y0 + 70)])
		c.draw_polyline(bend, Color("9cc4d8") if q % 2 == 0 else Color("e8f6fb"), 9.0)
	for q in 8:
		c.draw_circle(Vector2(edge + 24.0 + 9.0 * sin(q * 2.0 + s.t * 0.2), 520.0 + 6.0 * cos(q + s.t * 0.3)), 9.0, Color(1, 1, 1, 0.55))

## A striped roof over a door: under it paper dries.
func _roof(c: CanvasItem, x: float) -> void:
	if x > 980.0 or x < -ROOF_LONG - 60.0:
		return
	c.draw_colored_polygon(PackedVector2Array([Vector2(x, 340), Vector2(x + ROOF_LONG, 340), Vector2(x + ROOF_LONG + 20, 404), Vector2(x + 14, 404)]), Color(1.0, 0.9, 0.7, 0.32))      # dry stone
	c.draw_rect(Rect2(x + 8, 176, ROOF_LONG - 16, 160), Color("5a3b44"))
	c.draw_rect(Rect2(x + 14, 182, ROOF_LONG - 28, 152), Color("a8604e"))
	for y in 5:                                             # bricks, a window with light, a door
		for q in 8:
			c.draw_rect(Rect2(x + 18 + q * 34 + 17 * (y % 2), 186 + y * 30, 30, 12), Color("b9705a"))
	Kit.box(c, Rect2(x + 40, 226, 92, 70), Color("ffe3a0"))
	c.draw_line(Vector2(x + 86, 226), Vector2(x + 86, 296), Kit.INK, 4.0)
	c.draw_line(Vector2(x + 40, 260), Vector2(x + 132, 260), Kit.INK, 4.0)
	Kit.box(c, Rect2(x + 182, 214, 66, 122), Color("3f7a78"))
	c.draw_circle(Vector2(x + 236, 280), 4.0, Color("ffd23f"))
	for q in 10:
		var w := ROOF_LONG / 10.0
		var x0 := x + w * q
		var cloth: Color = Color("e8574a") if q % 2 == 0 else Color("fff4e0")
		Kit.shape(c, PackedVector2Array([Vector2(x0 + 6, 160), Vector2(x0 + w + 6 - 0.0, 160), Vector2(x0 + w, 204), Vector2(x0 + w * 0.5, 214), Vector2(x0, 204)]), cloth, 2.5)
	c.draw_line(Vector2(x + 6, 160), Vector2(x + ROOF_LONG + 6, 160), Kit.INK, 6.0)
	for q in 6:                                             # it drips at both ends
		var v := fmod(s.t * 0.03 + q * 0.17, 1.0)
		var dx := x + (2.0 if q % 2 == 0 else ROOF_LONG - 2.0)
		c.draw_line(Vector2(dx, 210 + 190 * v), Vector2(dx, 220 + 190 * v), Color(0.88, 0.97, 1.0, 0.8), 3.0)

func _drain(c: CanvasItem, q: int, side: int, cam: float) -> void:
	var x: float = DRAINS[q] - cam
	if x < -80.0 or x > 1040.0:
		return
	var r := _river(DRAINS[q], side)
	var at := Vector2(x, r.x + r.y * 0.5 * s.drain_side[q])
	c.draw_set_transform(at, 0.0, Vector2(1.0, 0.42))
	c.draw_circle(Vector2.ZERO, 36.0, Color("26384e"))
	for k in 4:
		var a: float = s.t * 0.17 + k * TAU / 4.0
		var line := PackedVector2Array()
		for w in 9:
			line.append(Vector2(cos(a + w * 0.38), sin(a + w * 0.38)) * (36.0 - 3.6 * w))
		c.draw_polyline(line, Color("cfeaf5"), 4.0)
	c.draw_circle(Vector2.ZERO, 8.0, Kit.INK)
	c.draw_set_transform(Vector2.ZERO)

func _leaf(c: CanvasItem, l: Dictionary, cam: float) -> void:
	var x: float = l.x - cam
	if x < -30.0 or x > 990.0 or l.x > LONG - 10.0:
		return
	var at := Vector2(x, _y_at(l.x, l.side if s.heroes.size() == 4 else 0, l.u) + 1.5 * sin(l.t * 0.12))
	if l.kind == 0:
		c.draw_set_transform(at, sin(l.t * 0.05) * 0.6, Vector2(1.0, 0.6))
		Kit.shape(c, PackedVector2Array([Vector2(-18, 0), Vector2(-7, -11), Vector2(8, -10), Vector2(19, 0), Vector2(8, 10), Vector2(-7, 11)]), Color("d8922f") if int(l.t) / 1000 % 2 == 0 else Color("8fae3c"), 3.0)
		c.draw_line(Vector2(-24, 0), Vector2(15, 0), Color("8a4e1e"), 2.5)
		for q in 3:
			c.draw_line(Vector2(-8 + q * 8, 0), Vector2(-3 + q * 8, -7), Color("8a4e1e"), 1.8)
			c.draw_line(Vector2(-8 + q * 8, 0), Vector2(-3 + q * 8, 7), Color("8a4e1e"), 1.8)
	else:
		c.draw_set_transform(at + Vector2(0, -5), 0.4 * sin(l.t * 0.09), Vector2.ONE)
		Kit.box(c, Rect2(-13, -8, 26, 16), Color("c99a62"))
		c.draw_rect(Rect2(-13, -8, 26, 5), Color("e6bf88"))
		for q in 5:
			c.draw_circle(Vector2(-9 + q * 5, 1 + 3 * (q % 2)), 1.6, Color("8a5f34"))
	c.draw_set_transform(Vector2.ZERO)

func _wave(c: CanvasItem, w: Dictionary, cam: float) -> void:
	var r := _river(w.x, w.side)
	var x: float = w.x - cam
	if w.x > LONG:
		return
	var fade := 1.0 - Kit.span(w.t, 14, 30)
	for q in 3:
		var back := x - 9.0 * q
		var line := PackedVector2Array([Vector2(back - 7, r.x - r.y * 0.92), Vector2(back + 5, r.x - r.y * 0.4), Vector2(back + 7, r.x + r.y * 0.3), Vector2(back - 5, r.x + r.y * 0.92)])
		if q == 0:
			c.draw_polyline(line, Color(Kit.INK, 0.35 * fade), 11.0)
		c.draw_polyline(line, Color(1, 1, 1, (0.95 - 0.28 * q) * fade), 7.0 - 1.8 * q)

func _body(c: CanvasItem, i: int, cam: float) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var show := h.duplicate()
	show.x = h.x - cam
	if m.stamp > 0:                                         # knee up, and down with the whole weight
		var u: float = 16.0 - m.stamp
		show.st = "jump" if u < 9 else "guard"
		show.t = 9 + int(u) if u < 9 else 8
		show.z = 26.0 * Kit.swell(Kit.span(u, 0, 9.5))
	elif m.slap > 0:
		show.st = "punch"
		show.t = 16 - m.slap
	Hero.draw(c, show, s.t)
	if show.st == "down":
		return
	var p: Dictionary = Hero._pose(show, s.t)
	var head := Vector2(show.x + p.head.x * show.dir, show.y - show.z - p.head.y)
	var b: Dictionary = s.boats[i]
	var sad: bool = b.st == "sink" or s.over >= 0 and not i in s.best and s.best.size() > 0
	var see := (Vector2(b.x - cam, 440.0) - head).normalized()
	for q in 2:                                             # they all look at their boat
		var e := head + Vector2((3.0 + 10.0 * q) * show.dir, 1.0)
		if i in s.best:
			c.draw_arc(e + Vector2(0, 2), 4.2, PI, TAU, 8, Kit.INK, 2.8)
			continue
		var r := 4.0 + (1.6 if b.st in ["fly", "spin", "sink"] else 0.0)
		c.draw_circle(e, r + 1.6, Kit.INK)
		c.draw_circle(e, r, Color.WHITE)
		c.draw_circle(e + see * 2.0, 1.9, Kit.INK)
	var mouth := head + Vector2(10.0 * show.dir, 9.0)
	if sad:
		c.draw_arc(mouth + Vector2(-2.0 * show.dir, 3), 4.0, PI, TAU, 8, Kit.INK, 2.4)
	elif i in s.best or b.st == "fly":
		c.draw_circle(mouth, 5.0, Kit.INK)
		c.draw_circle(mouth + Vector2(0, 1), 3.0, Color("e8495f"))

func _draw_boat(c: CanvasItem, i: int, cam: float) -> void:
	var b: Dictionary = s.boats[i]
	var col: Color = Hero.CLOTH[i]
	if s.t < FOLD:                                          # a sheet in his hands, three folds, and with a hop into the water
		var h: Dictionary = s.heroes[i]
		var hand := Vector2(h.x + 34.0, h.y - 92.0)
		if s.t < 46:
			var f := Kit.overshoot(Kit.span(s.t, 14, 22))
			var g := Kit.ease_out(Kit.span(s.t, 30, 38))
			c.draw_set_transform(hand, 0.12 * sin(s.t * 0.5), Vector2(1.0 - 0.15 * g, 1.0))
			Kit.shape(c, PackedVector2Array([Vector2(-26 + 24.0 * g, -30 + 14.0 * f), Vector2(26 - 24.0 * g, -30 + 14.0 * f), Vector2(26, 18), Vector2(-26, 18)]), PAPER, 3.0)
			c.draw_line(Vector2(0, -26 + 14.0 * f), Vector2(0, 16), Color("b9b2c2"), 2.0)
			c.draw_line(Vector2(-22, 13), Vector2(22, 13), col, 4.5)
			c.draw_set_transform(Vector2.ZERO)
		else:
			var u := Kit.span(s.t, 46, FOLD)
			var to := Vector2(b.x - cam, _y_at(b.x, b.side, b.u))
			_paper(c, hand.lerp(to, u) - Vector2(0, 60.0 * sin(u * PI)), -0.5 * sin(u * PI), 0.0, col, 1.1, false)
		return
	if b.st in ["fly", "land"]:
		var at := _air(b)
		var turn: float = 0.0
		if b.st == "fly":
			turn = lerpf(-0.5, 0.45, Kit.span(b.t, 0, 96))
			Kit.shadow(c, Vector2(at.x, 470.0), 60.0, 460.0 - at.y)
			_paper(c, at, turn, b.wet, col, 1.25, false)
			return
		var best: bool = b.place == 1
		var sail := Kit.ease_io(Kit.span(s.t - s.over, 20, 150)) if best and s.over >= 0 else 0.0
		at = at.lerp(Vector2(760.0, 368.0), sail)            # the best one sails away into the light
		at.y += 2.5 * sin(s.t * 0.09 + i)
		for q in 3:
			c.draw_line(at + Vector2(-30.0 - 16.0 * q, 4.0 + 4.0 * q), at + Vector2(-14.0 - 16.0 * q, 4.0 + 4.0 * q), Color(1, 1, 1, 0.55 - 0.15 * q), 3.0)
		_paper(c, at, 0.06 * sin(s.t * 0.07 + i) - 0.35 * (1.0 - Kit.span(b.t, 0, 12)), b.wet * 0.5, col, lerpf(1.25, 0.8, sail), best and s.over >= 0)
		return
	var x: float = b.x - cam
	var y := _y_at(b.x, b.side, b.u)
	if b.st == "sink":
		var u := Kit.span(b.t, 0, 40)
		if b.t < 40:
			c.draw_set_transform(Vector2(x, y), 0.0, Vector2(1.0, 0.4))
			c.draw_arc(Vector2.ZERO, 14.0 + 30.0 * u, 0, TAU, 24, Color(1, 1, 1, 0.8 * (1.0 - u)), 4.0)
			c.draw_set_transform(Vector2.ZERO)
			_paper(c, Vector2(x, y + 22.0 * u), -0.7 * u, 1.0, col, 1.1 - 0.45 * u, false)
			for q in 5:                                     # bubbles
				var v := fmod(b.t * 0.05 + q * 0.2, 1.0)
				c.draw_arc(Vector2(x - 14.0 + 7.0 * q, y - 14.0 * v), 2.0 + 2.5 * v, 0, TAU, 10, Color(1, 1, 1, 1.0 - v), 2.0)
		else:                                               # a sheet of paper folds itself on the pavement
			var f := Kit.span(b.t, 40, 58)
			c.draw_set_transform(Vector2(x - 90.0, y - 20.0), 0.6 * (1.0 - f), Vector2(1.0, 1.0 - 0.4 * f))
			Kit.shape(c, PackedVector2Array([Vector2(-20, -14), Vector2(20, -14), Vector2(20 - 8 * f, 14), Vector2(-20 + 8 * f, 14)]), PAPER, 2.5)
			c.draw_line(Vector2(0, -14), Vector2(0, 14), Color("b9b2c2"), 2.0)
			c.draw_set_transform(Vector2.ZERO)
		return
	if b.st == "spin":
		var a: float = b.spin
		_paper(c, Vector2(x + cos(a) * 16.0, y + sin(a) * 7.0), 0.25 * sin(a), b.wet, col, 1.0 + 0.1 * sin(a), false, cos(a) < 0.0)
		return
	var lift: float = b.bob + 1.6 * sin(s.t * 0.11 + i * 2.0)
	for q in 3:                                             # the water parts before it
		c.draw_line(Vector2(x - 24.0 - 13.0 * q, y + 5.0 + 3.0 * q), Vector2(x - 10.0 - 13.0 * q, y + 4.0 + 3.0 * q), Color(1, 1, 1, clampf(b.v * 0.22, 0.2, 0.9) - 0.15 * q), 3.0)
	_paper(c, Vector2(x, y - lift + 9.0 * b.wet), b.tilt + 0.05 * sin(s.t * 0.09 + i), b.wet, col, 1.1, false)

## A boat of folded paper: hull, sail, folds, a coloured edge. Wet: dark from below, and the ends hang.
func _paper(c: CanvasItem, at: Vector2, turn: float, wet: float, col: Color, size: float, captain: bool, back := false) -> void:
	var w := clampf(wet, 0.0, 1.0)
	var sag := 9.0 * w
	c.draw_set_transform(at, turn, Vector2(-size if back else size, size))
	Kit.shape(c, PackedVector2Array([Vector2(-15, -8), Vector2(1, -39 + 7.0 * w), Vector2(17, -8)]), PAPER.darkened(0.06), 3.0)              # the middle point
	c.draw_colored_polygon(PackedVector2Array([Vector2(2, -34 + 7.0 * w), Vector2(14, -10), Vector2(2, -10)]), PAPER.darkened(0.2))
	c.draw_line(Vector2(-9, -12), Vector2(0, -31 + 7.0 * w), col, 5.0)
	var hull := PackedVector2Array([Vector2(-33, -19 + sag), Vector2(-16, -10), Vector2(17, -10), Vector2(34, -19 + sag), Vector2(19, 7), Vector2(-18, 7)])
	Kit.shape(c, hull, PAPER, 3.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(1, -8), Vector2(16, -8), Vector2(29, -14 + sag * 0.9), Vector2(17, 5), Vector2(1, 5)]), PAPER.darkened(0.14))
	if w > 0.15:                                            # the water climbs up in the paper
		var y := lerpf(7.0, -9.0, w)
		var k := (7.0 - y) / 17.0
		c.draw_colored_polygon(PackedVector2Array([Vector2(-18 - 8.0 * k, y), Vector2(-6, y - 2.5), Vector2(6, y + 1.5), Vector2(19 + 8.0 * k, y), Vector2(19, 7.5), Vector2(-18, 7.5)]), Color(0.36, 0.5, 0.66, 0.58 + 0.3 * w))
	c.draw_line(Vector2(-30, -16 + sag), Vector2(-15, -8), col, 4.5)
	c.draw_line(Vector2(-15, -8), Vector2(17, -8), col, 4.5)
	c.draw_line(Vector2(17, -8), Vector2(31, -16 + sag), col.darkened(0.2), 4.5)
	c.draw_line(Vector2(0, -8), Vector2(0, 6), Color("b9b2c2"), 1.8)
	if captain:                                             # so small, and so proud
		var arm := Kit.ease_out(Kit.span(s.t - s.over, 30, 44))
		Kit.limb(c, Vector2(-20, -14), Vector2(-20, -23), 4.5, 5.0, Color("2f4f9a"), 2.0)
		Kit.disc(c, Vector2(-20, -32), 5.5, Color("d9a074"), 2.0)
		Kit.shape(c, PackedVector2Array([Vector2(-27, -35), Vector2(-13, -35), Vector2(-14, -41), Vector2(-26, -41)]), Color.WHITE, 2.0)
		c.draw_line(Vector2(-16, -23), Vector2(-16, -23).lerp(Vector2(-9, -27), arm), Kit.INK, 5.0)
		c.draw_line(Vector2(-9, -27), Vector2(-9, -18).lerp(Vector2(-14, -35), arm), Kit.INK, 5.0)
		c.draw_line(Vector2(-16, -23), Vector2(-16, -23).lerp(Vector2(-9, -27), arm), Color("2f4f9a"), 2.4)
		c.draw_line(Vector2(-9, -27), Vector2(-9, -18).lerp(Vector2(-14, -35), arm), Color("2f4f9a"), 2.4)
	c.draw_set_transform(Vector2.ZERO)

func _draw_duck(c: CanvasItem, cam: float) -> void:
	var d: Dictionary = s.duck
	if d.x > LONG - 30.0 or s.t < 100:
		return
	var push := Kit.swell(d.push / 16.0)
	var at := Vector2(d.x - cam + 9.0 * push, _y_at(d.x, d.side, d.u) + 1.5 * sin(s.t * 0.1))
	for q in 3:
		c.draw_line(at + Vector2(-24.0 - 12.0 * q, 3.0 + 3.0 * q), at + Vector2(-10.0 - 12.0 * q, 2.0 + 3.0 * q), Color(1, 1, 1, 0.7 - 0.2 * q), 3.0)
	c.draw_set_transform(at, 0.1 * push, Vector2(1.15, 1.15))
	Kit.shape(c, PackedVector2Array([Vector2(-26, -14), Vector2(-14, -10), Vector2(2, -13), Vector2(13, -8), Vector2(12, 3), Vector2(-14, 4), Vector2(-23, -3)]), Color("b98a5e"), 3.0)
	Kit.shape(c, PackedVector2Array([Vector2(-15, -8), Vector2(1, -9), Vector2(4, -2), Vector2(-10, 0)]), Color("8e6440"), 2.5)
	Kit.limb(c, Vector2(9, -8), Vector2(13, -23), 5.0, 5.0, Color("fdf4e3"), 3.0)
	Kit.disc(c, Vector2(14, -27), 8.0, Color("2f7a57"))
	c.draw_line(Vector2(8, -17), Vector2(16, -17), Color.WHITE, 3.5)
	Kit.shape(c, PackedVector2Array([Vector2(20, -29), Vector2(33, -26), Vector2(31, -22), Vector2(20, -23)]), Color("f2a72c"), 2.5)
	c.draw_circle(Vector2(17, -29), 2.6, Color.WHITE)
	c.draw_circle(Vector2(17.6, -28.6), 1.5, Kit.INK)
	c.draw_line(Vector2(12, -34), Vector2(20, -32), Kit.INK, 2.6)          # very serious
	c.draw_set_transform(Vector2.ZERO)

func make_sounds() -> Dictionary:
	return {
		"stamp": Synth.mix([Synth.tone(150, 60, 0.16, 0.5), Synth.hiss(0.26, 0.45, 0.35)]),
		"slap": Synth.mix([Synth.hiss(0.12, 0.45, 0.15), Synth.tone(300, 180, 0.07, 0.25)]),
		"wet": Synth.mix([Synth.hiss(0.2, 0.3, 0.5), Synth.tone(500, 220, 0.16, 0.22)]),
		"whoosh": Synth.mix([Synth.hiss(0.25, 0.18, 0.25), Synth.tone(420, 760, 0.18, 0.12)]),
		"knock": Synth.tone(520, 380, 0.07, 0.3, "triangle"),
		"whirl": Synth.mix([Synth.tone(260, 520, 0.7, 0.16, "sine", 0.1), Synth.hiss(0.7, 0.2, 0.7)]),
		"sling": Synth.mix([Synth.tone(300, 1200, 0.3, 0.25), Synth.hiss(0.25, 0.3, 0.2)]),
		"sink": Synth.after(Synth.tone(420, 120, 0.4, 0.3), Synth.after(Synth.tone(300, 520, 0.06, 0.2), Synth.tone(340, 620, 0.06, 0.2), 0.12), 0.35),
		"fold": Synth.after(Synth.hiss(0.08, 0.3, 0.1), Synth.hiss(0.08, 0.3, 0.1), 0.11),
		"slip": Synth.mix([Synth.tone(900, 240, 0.3, 0.25), Synth.hiss(0.2, 0.2, 0.3)]),
		"quack": Synth.after(Synth.tone(420, 330, 0.09, 0.3, "saw"), Synth.tone(400, 300, 0.12, 0.3, "saw"), 0.12),
		"fly": Synth.tone(500, 1300, 0.8, 0.18, "sine", 0.05),
		"splash": Synth.mix([Synth.hiss(0.5, 0.45, 0.4), Synth.tone(180, 70, 0.2, 0.3)]),
		"cheer": Synth.after(Synth.mix([Synth.tone(523, 523, 0.22, 0.24, "square"), Synth.tone(659, 659, 0.22, 0.2, "square")]), Synth.mix([Synth.tone(784, 784, 0.8, 0.24, "square"), Synth.tone(1047, 1047, 0.8, 0.2, "square")]), 0.2),
	}
