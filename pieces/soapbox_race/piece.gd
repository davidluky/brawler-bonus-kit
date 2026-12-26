extends "res://kit/piece.gd"
## SOAPBOX RACE: a bathtub against a wine barrel, down a steep street of Porto Alegre, to the lake.
## UP / DOWN change lane, GUARD or RIGHT crouch (faster, but slow to steer and no hop), JUMP hops, LEFT brakes.
## Storyboard
##  0-1 s   both carts already roll, side by side; houses, jacarandas and the crowd run past at different paces.
##  1-20 s  the street throws speed bumps (hop), crates of tangerines and holes (change lane), rows of paper coins (take).
##          Crash: the cart alone stops 4 ticks and flashes, the nose dips, a part flies off and bounces away behind.
##          The next part to go rattles harder and harder. Bump the other from behind: he spins twice on himself, +300.
##  20 s    the finish is on its way; the houses end and the lake and the tall chimney open up.
##  ~22 s   the last ramp is as wide as the street: both carts fly over the line and everything left comes off in the air.
##  ending  each lands on a plank with one wheel, throwing sparks. The winner stands and jumps; the loser sits down and a
##          lost wheel comes hopping back and drops over his head.
const PLAY := 20 * 60
const TILT := 0.13
const ANGLE := 0.1293
const LANES := [374.0, 418.0, 462.0]
const FOUR_LANES := [368.0, 401.0, 434.0, 467.0]
const HOP := 27
const PARTS := [Vector2(-50, -84), Vector2(-42, -100), Vector2(66, -48), Vector2(27, -52), Vector2(-27, -52), Vector2(46, -16)]
const WOOD := Color("c98b4e")
const GOLD := Color("ffd34a")
const SKIN := Color("d9a074")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Soapbox race", "city": "porto_alegre", "seconds": 26, "players": 4}

## As many lanes as carts, three at least.
func _lanes() -> int:
	return maxi(s.players, 3)

func _many() -> int:
	return maxi(s.players, 2)

func lane_y(l: int) -> float:
	return FOUR_LANES[l] if s.players == 4 else LANES[l]

func start() -> void:
	s.carts = []
	s.luck = rand_int(0, 9999) if s.players > 2 else 0
	var luck: int = s.luck       # lanes turn with each race
	for i in range(3, 3 + s.players) if s.players > 2 else []:
		var l: int = (i + luck) % int(s.players)
		s.carts.append({"d": 0.0 if l % 2 == 0 else -165.0, "lane": l, "y": lane_y(l), "v": 6.0, "z": 0.0, "hop": 0, "vz": 0.0,
			"spin": 0, "safe": 0, "hold": 0, "flash": 0, "gone": 0, "loose": 0, "tuck": 0.0, "lean": 0.0, "sq": 0.0, "nod": 0.0,
			"stand": 0.0, "last": 0, "brake": false, "place": 0, "stop": 0.0, "steer": 0, "end": 0, "off": -1, "paid": false})
	for i in 2 if s.players < 3 else 0:
		s.carts.append({"d": 0.0, "lane": 0 if i == 0 else 2, "y": lane_y(0 if i == 0 else 2), "v": 6.0, "z": 0.0, "hop": 0, "vz": 0.0,
			"spin": 0, "safe": 0, "hold": 0, "flash": 0, "gone": 0, "loose": 0, "tuck": 0.0, "lean": 0.0, "sq": 0.0, "nod": 0.0,
			"stand": 0.0, "last": 0, "brake": false, "place": 0, "stop": 0.0, "steer": 0, "end": 0, "off": -1, "paid": false})
	s.cam = -330.0
	s.rival = 0
	s.things = []   # what lies on the street
	s.coins = []
	s.bits = []     # what flies
	s.pops = []
	s.next_d = 620.0
	s.id = 0
	s.last_kind = -1
	s.line = -1.0
	s.over = 0
	s.shake = 0
	s.lamp = 0

## The place of the first cart, or of the first one among the others.
func _lead(but := -1) -> float:
	var far := -99999.0
	for i in _many():
		if i != but:
			far = maxf(far, s.carts[i].d)
	return far

# ---------------------------------------------------------------- the street

func _lay() -> void:
	var lead := _lead()
	while s.next_d < lead + 1500.0 and s.line < 0.0:
		var kind := rand_int(0, 3)
		if kind == s.last_kind:
			kind = (kind + 1) % 4
		s.last_kind = kind
		var at: float = s.next_d
		var open := rand_int(0, 2) if s.players < 4 else rand_int(0, 3)
		match kind:
			0:   # a speed bump, coins above it for who hops
				_thing("bump", at, 1)
				for i in 5:
					s.coins.append({"d": at - 80.0 + i * 40.0, "lane": open, "z": 40.0 + 34.0 * sin(i * PI / 4.0)})
				s.next_d += rand_int(520, 600)
			1:   # two lanes closed, coins show the open one
				var also := rand_int(0, 3) if s.players == 4 else -1      # with four lanes one or two are open
				for l in _lanes():
					if l != open and l != also:
						_thing("crate" if rand_int(0, 2) > 0 else "hole", at + rand_int(-30, 30), l)
				for i in 4:
					s.coins.append({"d": at - 60.0 + i * 46.0, "lane": open, "z": 8.0})
				s.next_d += rand_int(540, 640)
			2:   # coins that change lane, a hole in the middle of them
				var to := (open + 1) % 3 if open != 1 else 0
				if s.players == 4:
					to = open + 1 if open < 3 else 2
				for i in 6:
					s.coins.append({"d": at + i * 48.0, "lane": open if i < 3 else to, "z": 8.0})
				_thing("hole", at + 210.0, open)
				s.next_d += rand_int(640, 720)
			3:   # one crate after another
				_thing("crate", at, open)
				_thing("crate", at + 230.0, (open + 1) % _lanes())
				if s.players > 2:
					_thing("crate", at + 60.0, (open + 2) % _lanes())
				for i in 3:
					s.coins.append({"d": at + 190.0 + i * 44.0, "lane": open, "z": 8.0})
				s.next_d += rand_int(660, 740)

func _thing(kind: String, d: float, lane: int) -> void:
	s.id += 1
	# "fool": the automatic players do not see this one in time
	s.things.append({"kind": kind, "d": d, "lane": lane, "n": s.id, "hit": [false, false], "broken": false,
		"fool": [rand_int(0, 99) < 24, rand_int(0, 99) < 26]})
	if s.players > 2:
		s.things[-1].hit = []
		s.things[-1].fool = []
		for i in s.players:
			s.things[-1].hit.append(false)
			s.things[-1].fool.append(rand_int(0, 99) < 25)

# ---------------------------------------------------------------- one tick

func tick(inputs: Array) -> void:
	s.shake = maxi(s.shake - 1, 0)
	_lay()
	if s.t == PLAY:
		var lead := _lead()
		s.line = lead + 1250.0
		var keep: float = lead + 760.0
		s.things = s.things.filter(func(o): return o.d < keep)
		s.coins = s.coins.filter(func(o): return o.d < keep)
		play("horn")
	var leads := []          # three or four: seen before anybody moves, or the last number would be pulled a little more
	for i in s.players if s.players > 2 else 0:
		leads.append(_lead(i))
	for n in _many():
		var i: int = (n + int(s.luck)) % _many()     # whose turn it is first changes with each race
		_drive(i, int(inputs[i]) if i < s.players else _brain(i), leads[i] if s.players > 2 else _lead(i))
	if s.players > 2:
		_order()
		if s.line < 0.0:
			_elbows()
	if s.over == 0:
		_bump()
	_camera()
	_fly()
	if s.t % 9 == 0 and s.over == 0:
		play("rattle")
	if s.over == 0 and s.carts.all(func(q): return q.end > 0):
		s.over = s.t
		play("cheer")
	if s.over > 0 and s.t == s.over + 46 and not s.carts.all(func(q): return q.place == 1):   # no lost wheel to drop after a dead heat
		play("bonk")

func _points(i: int, n: int, c: Dictionary) -> void:
	if i < s.players:
		s.score[i] += n
	else:
		s.rival += n
	s.pops.append({"d": c.d, "y": c.y, "z": 128.0 + c.z, "t": 0, "n": n, "who": i})

func _total(i: int) -> int:
	return s.score[i] if i < s.players else s.rival

## The first cart over the line wins, always; after a dead heat both are first and both cheer.
func _won(i: int) -> bool:
	return s.carts[i].place == 1

## The prize at the line settles it: the first over the line ends with more points than the other.
## Three or four carts side by side want air: the one in front rolls away a little, the one behind falls back a little.
func _elbows() -> void:
	for i in s.players:
		for o in s.players:
			var gap: float = s.carts[o].d - s.carts[i].d
			if i != o and gap >= 0.0 and gap < 170.0 and s.carts[i].lane != s.carts[o].lane:
				s.carts[i].v = maxf(s.carts[i].v - 0.07, 4.0)
				s.carts[o].v += 0.035 if gap > 0.0 else 0.0

func _prize(i: int, c: Dictionary) -> int:
	if s.players > 2:
		return _prize_of_many(i, c)
	var o: Dictionary = s.carts[1 - i]
	var gap: int = _total(1 - i) - _total(i)
	if c.place == 1:
		if o.place == 1:
			return 500
		var need: int = gap + (0 if o.paid else 200) + 50
		return maxi(500, ceili(need / 50.0) * 50)
	if not o.paid:
		return 200
	return clampi(floori((gap - 50) / 50.0) * 50, 0, 200)

## Three or four: 500, 200, 100 and 50; the first gets what is missing to be ahead, and nobody else may pass him.
func _prize_of_many(i: int, c: Dictionary) -> int:
	var first := 0
	var others := 0
	for q in s.players:
		var k: Dictionary = s.carts[q]
		if k.place == 1:
			first = _total(q) if k.paid else 0
		elif q != i:
			others = maxi(others, _total(q))
	if c.place == 1:
		for q in s.players:          # a dead heat pays the same end to both
			if q != i and s.carts[q].place == 1:
				others = maxi(others, _total(q))
				if s.carts[q].paid:
					return maxi(_total(q) - _total(i), 0)
		return maxi(500, ceili((others - _total(i) + 50) / 50.0) * 50)
	var prize: int = [0, 0, 200, 100, 50][c.place]
	return clampi(floori((first - 50 - _total(i)) / 50.0) * 50, 0, prize) if first > 0 else 0

## Who left the ramp on this tick gets his place now, the one further ahead first; each place has its own spot behind the line.
func _order() -> void:
	var before := 0
	var now := []
	for k in s.carts:
		if k.place > 0 and k.off != s.t:
			before += 1
		elif k.off == s.t:
			now.append(k)
	for k in now:
		k.place = before + 1
		for q in now:
			if q.d > k.d:
				k.place += 1
		k.stop = s.line + [0.0, 590.0, 440.0, 290.0, 140.0][k.place]

func _drive(i: int, input: int, first: float) -> void:
	var c: Dictionary = s.carts[i]
	var pressed: int = input & ~int(c.last)
	c.last = input
	c.safe = maxi(c.safe - 1, 0)
	c.flash = maxi(c.flash - 1, 0)
	c.sq *= 0.82
	c.nod *= 0.88
	if c.hold > 0:
		c.hold -= 1
		return
	c.stand = move_toward(c.stand, 1.0 if c.gone >= 5 else 0.0, 0.06)
	if c.place > 0:
		_arrive(i, c)
		return
	var busy: bool = c.spin > 0
	c.spin = maxi(c.spin - 1, 0)
	var tuck: bool = input & (Kit.GUARD | Kit.RIGHT) != 0 and not busy and c.z == 0.0
	c.brake = input & Kit.LEFT != 0 and not busy and c.z == 0.0
	c.tuck = move_toward(c.tuck, 1.0 if tuck else 0.0, 0.11)
	var goal := 8.6 + 1.9 * float(c.tuck)
	if c.brake:
		goal = 5.0
	if busy:
		goal = 4.2
	goal += clampf((first - float(c.d) - (150.0 if s.players < 3 else 230.0)) * 0.012, 0.0, 2.6)   # the one behind is pulled along
	if c.v < goal:
		c.v = minf(c.v + 0.09, goal)
	else:
		c.v = maxf(c.v - (0.16 if c.brake else 0.05), goal)
	c.d = maxf(c.d + c.v, first - (330.0 if s.players < 3 else 470.0))
	# steering: a crouched driver sees little and turns late
	var turn := -1 if pressed & Kit.UP else 1 if pressed & Kit.DOWN else 0
	if busy:
		c.queue = 0
	elif turn != 0 and c.steer > 0:   # pressed during a change of lane: kept until the cart is free
		c.queue = turn
	if not busy and c.steer == 0 and (s.line < 0.0 or s.line > c.d + 420.0):
		var to: int = c.lane + (turn if turn != 0 else int(c.get("queue", 0)))
		c.queue = 0
		if to != c.lane and to >= 0 and to < _lanes():
			c.lane = to
			c.steer = 9
			play("creak")
	c.steer = maxi(c.steer - 1, 0)
	var want: float = lane_y(c.lane)
	var was: float = c.y
	c.y = lerpf(c.y, want, 0.2 - 0.11 * float(c.tuck))
	c.lean = lerpf(c.lean, clampf((want - was) * 0.03, -1.0, 1.0), 0.25)
	# hop
	if pressed & Kit.JUMP and c.hop == 0 and not busy and c.tuck < 0.6:
		c.hop = 1
		c.sq = 0.2
		play("hop")
	elif c.hop > 0:
		c.hop += 1
		var u := float(c.hop) / HOP
		c.z = 64.0 * 4.0 * u * (1.0 - u)
		if c.hop >= HOP:
			c.hop = 0
			_land(c, 0.24)
	# sparks from the brake, and from the plank when the front wheel is gone
	if (c.brake or c.gone >= 6) and c.z == 0.0 and s.t % 2 == 0:
		_spark(c, -44.0 if c.brake else 52.0)
		if s.t % 12 == 0:
			play("scrape")
	# the next part to go shakes loose with time
	c.loose += 1
	if c.loose > 330 and c.gone < 5:
		_drop(i, c, 0.6)
	for t in s.things:
		if not t.hit[i] and not t.broken:
			_meet(i, c, t)
	for k in s.coins:
		if absf(k.d - c.d - 10.0) < 46.0 and absf(lane_y(k.lane) - float(c.y)) < (20.0 if s.players < 4 else 15.0) and absf(float(k.z) - 8.0 - c.z) < 44.0:
			k.lane = -1
			_points(i, 50, c)
			play("coin")
	s.coins = s.coins.filter(func(k): return k.lane >= 0)
	if s.line > 0.0 and c.d > s.line - 250.0:
		_launch(i, c)

func _land(c: Dictionary, squash: float) -> void:
	c.z = 0.0
	c.sq = squash
	play("land")
	for n in 4:
		_bit("dust", c.d - 50.0 + n * 34.0, c.y, 4.0, c.v * 0.5 + rand_float(-2, 1), rand_float(0.4, 1.6), 0, 0)

func _meet(i: int, c: Dictionary, t: Dictionary) -> void:
	var dx: float = t.d - c.d
	if dx > 62.0 or dx < -40.0:
		return
	if t.kind == "bump":
		if c.z < 10.0 and dx < 50.0:
			t.hit[i] = true
			_crash(i, c, 0.72)
			c.hop = 9
		return
	if absf(lane_y(t.lane) - float(c.y)) > (24.0 if s.players < 4 else 18.0):
		return
	if t.kind == "hole":
		if c.z < 12.0 and dx < 46.0:
			t.hit[i] = true
			_crash(i, c, 0.6)
	elif c.z < 40.0:
		t.hit[i] = true
		t.broken = true
		_crash(i, c, 0.45)
		for n in 9:
			_bit("fruit", t.d + rand_float(-20, 20), lane_y(t.lane) + rand_float(-8, 8), rand_float(10, 40), c.v + rand_float(1, 7), rand_float(3, 9), 0, 0)
		for n in 5:
			_bit("slat", t.d + rand_float(-20, 20), lane_y(t.lane) + rand_float(-6, 6), rand_float(10, 40), c.v + rand_float(-2, 5), rand_float(4, 10), 0, 0)

func _crash(i: int, c: Dictionary, keep: float) -> void:
	c.v *= keep
	c.hold = 4
	c.flash = 6
	c.nod = 1.0
	c.sq = 0.3
	c.tuck = 0.0
	s.shake = 9
	s.pops.append({"d": c.d + 60.0, "y": c.y, "z": 26.0, "t": 0, "n": 0, "who": i})
	play("crash")
	_drop(i, c, 1.0)

## One part comes off and stays behind.
func _drop(i: int, c: Dictionary, force: float) -> void:
	c.loose = 0
	if c.gone >= 6:
		return
	var at: Vector2 = PARTS[c.gone]
	_bit("part", c.d + at.x, c.y + (5.0 if c.gone == 5 else 0.0), c.z - at.y, c.v * 0.55 + rand_float(-1, 2) * force, rand_float(6, 9) * (0.5 + 0.5 * force), i, c.gone)
	c.gone += 1
	play("twang")

func _bump() -> void:
	if s.players > 2:                # all bumps are seen first, and only then they land
		var seen := []
		for i in s.players:
			for o in s.players:
				if i != o and _touches(i, o):
					seen.append([i, o])
		for one in seen:
			if s.carts[one[1]].spin == 0:
				_ram(one[0], one[1])
		return
	for i in 2:
		if _touches(i, 1 - i):
			_ram(i, 1 - i)

func _touches(i: int, o: int) -> bool:
	var a: Dictionary = s.carts[i]
	var b: Dictionary = s.carts[o]
	var gap: float = b.d - a.d
	if a.place > 0 or b.place > 0 or b.safe > 0 or a.spin > 0 or b.spin > 0 or gap < 20.0 or gap > 136.0:
		return false
	if absf(float(a.y) - float(b.y)) > (18.0 if s.players < 4 else 15.0) or absf(float(a.z) - float(b.z)) > 24.0:
		return false
	return a.v > b.v + 0.1

func _ram(i: int, o: int) -> void:
	var a: Dictionary = s.carts[i]
	var b: Dictionary = s.carts[o]
	b.spin = 54
	b.safe = 200
	b.flash = 5
	b.hold = 3
	b.v += 2.0
	a.hold = 5
	a.v *= 0.86
	a.nod = 0.7
	a.sq = 0.2
	s.shake = 10
	_points(i, 300, a)
	s.pops.append({"d": a.d + 72.0, "y": a.y, "z": 40.0, "t": 0, "n": 0, "who": i})
	play("bump")
	play("whirl")

func _climb(d: float) -> float:
	return 40.0 * Kit.span(d, s.line - 380.0, s.line - 220.0)

func _launch(i: int, c: Dictionary) -> void:
	var o: Dictionary = s.carts[1 - i if s.players < 3 else i]
	c.off = s.t
	c.place = 1 if o.place == 0 else 2          # with three and four _order() puts it right
	if s.players < 3 and o.place > 0 and o.off == s.t:   # both left the ramp on this tick: the one further ahead is first
		c.place = 1 if c.d >= o.d else 2
		if c.d > o.d:
			o.place = 2
			o.stop = s.line + 185.0
	c.hop = 0
	c.spin = 0
	c.tuck = 0.0
	c.vz = 11.6
	c.z = _climb(c.d)
	c.sq = 0.3
	c.v = clampf(c.v, 9.0, 10.5)
	c.stop = s.line + (430.0 if c.place == 1 else 185.0)
	s.shake = 12
	play("boom")

## Over the ramp, over the line, onto one wheel.
func _arrive(i: int, c: Dictionary) -> void:
	c.lean *= 0.9
	if c.vz != 0.0 or c.z > 0.0:
		c.d += c.v
		c.z += c.vz
		c.vz -= 0.62
		if c.gone < 6 and s.t % 5 == 0:
			_drop(i, c, 1.6)
		if c.z <= 0.0:
			while c.gone < 6:
				_drop(i, c, 1.6)
			c.vz = 0.0
			c.hold = 4
			c.flash = 4
			s.shake = 14
			_land(c, 0.42)
			play("crash")
			_points(i, _prize(i, c), c)
			c.paid = true
			for n in 10:
				_spark(c, rand_float(-60, 60))
		return
	var left: float = c.stop - c.d
	if left > 3.0 and c.end == 0:
		c.v = clampf(left * 0.05, 1.0, 10.0)
		c.d += c.v
		if s.t % 2 == 0 and c.v > 1.6:
			_spark(c, 56.0)
		if s.t % 10 == 0 and c.v > 2.0:
			play("scrape")
	elif c.end == 0:
		c.v = 0.0
		c.end = s.t

func _spark(c: Dictionary, dx: float) -> void:
	_bit("spark", c.d + dx, c.y, 3.0, c.v * 0.4 - rand_float(0, 3), rand_float(1.5, 5.5), 0, 0)

func _bit(kind: String, d: float, y: float, z: float, vx: float, vz: float, who: int, k: int) -> void:
	if s.bits.size() > (70 if s.players < 3 else 100):
		return
	s.bits.append({"kind": kind, "d": d, "y": y, "z": z, "vx": vx, "vz": vz, "a": 0.0, "va": rand_float(-0.32, -0.08), "t": 0, "who": who, "k": k, "r": rand_int(0, 99)})

func _fly() -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 46)
	for b in s.bits:
		b.t += 1
		b.d += b.vx
		if b.kind == "dust":
			b.z += b.vz
			b.vx *= 0.92
			continue
		b.vz -= 0.55
		b.z += b.vz
		b.a += b.va
		if b.z < 6.0 and b.vz < 0.0:
			b.z = 6.0
			if b.vz < -4.0 and b.kind == "part":
				play("clank")
			b.vz *= -0.5 if b.kind != "slat" else -0.25
			b.vx *= 0.8
			b.va = clampf(float(b.vx) * 0.05, -0.3, 0.3)
	var live := {"dust": 26, "spark": 20, "fruit": 120, "slat": 80, "part": 170}
	var back: float = s.cam - 140.0
	s.bits = s.bits.filter(func(b): return b.t < live[b.kind] and b.d > back)
	s.things = s.things.filter(func(o): return o.d > back - 60.0)
	s.coins = s.coins.filter(func(o): return o.d > back)

func _camera() -> void:
	var a: float = s.carts[0].d
	var b: float = s.carts[1].d
	if s.players > 2:
		b = _lead()
		for k in s.carts:
			a = minf(a, k.d)
	var goal := (a + b) * 0.5 - 285.0
	goal = maxf(goal, maxf(a, b) - (440.0 if s.players < 3 else 600.0))
	if s.line > 0.0:
		goal = minf(goal, s.line - (330.0 if s.players < 3 else 200.0))
	s.cam = maxf(s.cam, lerpf(s.cam, goal, 0.16))

func finished() -> bool:
	return s.over > 0 and s.t > s.over + 170

# ---------------------------------------------------------------- automatic players

func bot(p: int) -> int:
	return _brain(p)

## The nearest one ahead of p, or the first of the others.
func _next(p: int) -> int:
	var best := (p + 1) % int(s.players)
	var near := 9999.0
	for q in s.players:
		var gap: float = s.carts[q].d - s.carts[p].d
		if q != p and gap > 60.0 and gap < near and s.carts[q].safe == 0:
			near = gap
			best = q
	return best

func _closed(lane: int, from: float, to: float, p: int) -> float:
	var near := 9999.0
	for o in s.things:
		if o.kind != "bump" and not o.broken and o.lane == lane and o.d > from - 40.0 and o.d < to and not o.fool[p]:
			near = minf(near, o.d - from)
	return near

func _brain(p: int) -> int:
	var c: Dictionary = s.carts[p]
	var o: Dictionary = s.carts[1 - p if s.players < 3 else _next(p)]
	var d: float = c.d
	var out := 0
	var beat := p if s.players < 3 else int(Kit.noise(p * 17 + int(s.luck)) * 997.0)      # his own rhythm, new in each race
	if c.place > 0 or c.spin > 0:
		return 0
	for t in s.things:   # hop the bumps
		if t.kind == "bump" and t.d > d and t.d - d < float(c.v) * 15.0 and t.d - d > float(c.v) * 6.0 and not t.fool[p]:
			return 0 if c.last & Kit.JUMP or c.tuck > 0.55 else Kit.JUMP
		if t.kind == "bump" and t.d > d and t.d - d < 230.0 and not t.fool[p]:
			return 0   # sit up in time
	var best: int = c.lane
	var top := -9999.0
	for l in _lanes():
		var block := _closed(l, d, d + 380.0, p)
		var worth := -absf(l - int(c.lane)) * 26.0
		if block < 380.0:
			worth -= 400.0 - block * 0.5
		if absi(l - int(c.lane)) >= 2 and _closed(1 if s.players < 4 else int(c.lane) + signi(l - int(c.lane)), d, d + 170.0, p) < 170.0:
			worth -= 300.0
		for k in s.coins:
			if k.lane == l and k.d > d + 60.0 and k.d < d + 420.0:
				worth += 16.0
		if o.lane == l and o.d > d + 90.0 and o.d < d + 330.0 and o.safe == 0 and (s.t / 200 + beat) % 2 == 0:
			worth += 90.0   # go for the other one
		if worth > top:
			top = worth
			best = l
	if best != c.lane and s.t % 7 == beat * 3 % 7:
		out |= Kit.UP if best < c.lane else Kit.DOWN
	var ahead := _closed(c.lane, d, d + 300.0, p)
	if ahead < 130.0 and ahead > 0.0 and best != c.lane:
		out |= Kit.LEFT
	elif ahead > 300.0 and (s.t / 50 + beat * 3) % 5 != 0:
		out |= Kit.GUARD
	return out

# ---------------------------------------------------------------- drawing: the street

static func _g(x: float, y: float) -> Vector2:
	return Vector2(x, y + (x - 480.0) * TILT)

func _band(c: CanvasItem, top: float, bottom: float, col: Color) -> void:
	c.draw_colored_polygon(PackedVector2Array([_g(-10, top), _g(970, top), _g(970, bottom), _g(-10, bottom)]), col)

func _shade(c: CanvasItem, at: Vector2, width: float, z: float) -> void:
	var k := clampf(1.0 - z / 300.0, 0.35, 1.0)
	c.draw_set_transform(at, ANGLE, Vector2(1.0, 0.2))
	c.draw_circle(Vector2.ZERO, width * 0.5 * k, Color(0.1, 0.03, 0.14, 0.45 * k))
	c.draw_set_transform(Vector2.ZERO)

func draw(c: CanvasItem) -> void:
	var jolt := sin(s.t * 2.4) * float(s.shake) * 0.35
	var cam: float = s.cam + jolt
	_far(c, cam)
	_houses(c, cam)
	_road(c, cam)
	var edge := cam + 1040.0   # what is not yet on the screen costs nothing
	for t in s.things:
		if t.d > edge + 240.0 or t.d > edge and t.kind != "bump":
			continue
		if t.kind == "bump":
			_speed_bump(c, t.d - cam)
		elif t.kind == "hole":
			_hole(c, _g(t.d - cam, lane_y(t.lane)), t.n)
	if s.line > 0.0:
		_ramp(c, s.line - 250.0 - cam)
		_finish_back(c, s.line - cam)
	var order := []
	for t in s.things:
		if t.kind == "crate" and not t.broken and t.d < edge:
			order.append([lane_y(t.lane), 0, t])
	for k in s.coins:
		if k.d < edge:
			order.append([lane_y(k.lane) - 1.0, 1, k])
	for b in s.bits:
		order.append([float(b.y) + 1.0, 2, b])
	for i in _many():
		order.append([float(s.carts[i].y) + 0.5, 3, i])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for o in order:
		match o[1]:
			0: _crate(c, _g(o[2].d - cam, lane_y(o[2].lane)), o[2].n)
			1: _coin(c, _g(o[2].d - cam, lane_y(o[2].lane)), o[2])
			2: _bit_draw(c, o[2], cam)
			3: _cart(c, o[2], cam)
	if s.line > 0.0:
		_finish_front(c, s.line - cam)
	_crowd(c, cam)
	for p in s.pops:
		var at := _g(p.d - cam, p.y) - Vector2(0, p.z)
		if p.n == 0:
			Kit.burst(c, at, p.t, 58.0, GOLD, int(p.y))
		else:
			var u := Kit.ease_out(Kit.span(p.t, 0, 12))
			var size := 22 if p.n < 100 else 38
			Kit.text(c, str(p.n), at - Vector2(0, 34 * u), size, Color(Hero.CLOTH[p.who].lightened(0.45), 1.0 - Kit.span(p.t, 32, 46)))

	if s.players > 2 and s.t < 100:          # everybody finds his own cart first
		for k in s.carts.size():
			var at := _g(s.carts[k].d - cam, s.carts[k].y) - Vector2(0, 150.0 + 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([at, at + Vector2(-13, -20), at + Vector2(13, -20)]), Hero.CLOTH[k])

## Hills and roofs of the lower town, far away: they hardly move.
func _far(c: CanvasItem, cam: float) -> void:
	var off := cam * 0.14
	var first := int(off / 74.0) - 1
	var stop := 2000.0
	if s.line > 0.0:
		stop = s.line - cam - 70.0
	for i in 16:
		var n := first + i
		var x := n * 74.0 - off
		if x > stop:
			break
		var tall := 34.0 + 70.0 * Kit.noise(n * 3 + 5)
		var foot := _g(x, 330.0).y
		var col := Color("a5557f").lerp(Color("7b4684"), Kit.noise(n + 70))
		c.draw_rect(Rect2(x, foot - tall - 60, 70, tall + 100), col)
		if n % 3 == 0:
			c.draw_colored_polygon(PackedVector2Array([Vector2(x - 5, foot - tall - 59), Vector2(x + 35, foot - tall - 84), Vector2(x + 75, foot - tall - 59)]), Color("8c3f62"))
		else:
			c.draw_rect(Rect2(x + 14, foot - tall - 72, 20, 14), col.darkened(0.12))
		for w in 3:
			if Kit.noise(n * 11 + w) > 0.35:
				c.draw_rect(Rect2(x + 10 + w * 20, foot - tall - 44, 9, 13), Color("ffc26e"))

func _houses(c: CanvasItem, cam: float) -> void:
	var off := cam * 0.62
	var stop := 3000.0
	if s.line > 0.0:
		stop = s.line - cam - 40.0
	var first := int(floorf(off / 196.0)) - 1
	const PAINT := [Color("f0b85a"), Color("e0785a"), Color("6fb3a4"), Color("e8d3a4"), Color("c86b86"), Color("7fa0cf")]
	for i in 8:
		var n := first + i
		var x := n * 196.0 - off
		if x > stop or x > 970.0 or x < -200.0:
			continue
		var foot := _g(x + 85, 352.0).y
		var tall := 104.0 + 44.0 * Kit.noise(n * 5 + 2)
		var col: Color = PAINT[posmod(n * 5 + int(Kit.noise(n) * 3.0), 6)]
		if n % 4 == 3:
			_jacaranda(c, Vector2(x + 85, foot + 14), n)
			continue
		var top := foot - tall
		c.draw_rect(Rect2(x - 3, top - 3, 170, tall + 46), Kit.INK)
		c.draw_rect(Rect2(x, top, 164, tall + 40), col)
		c.draw_rect(Rect2(x + 134, top, 30, tall + 40), col.darkened(0.16))
		c.draw_rect(Rect2(x, foot - 8, 164, 48), col.darkened(0.35))
		# clay roof with its tiles
		var roof := PackedVector2Array([Vector2(x - 12, top + 4), Vector2(x + 12, top - 30), Vector2(x + 152, top - 30), Vector2(x + 176, top + 4)])
		Kit.shape(c, roof, Color("b4492f"))
		var tiles := PackedVector2Array()
		for k in 9:
			tiles.append(Vector2(x + 18 + k * 16, top - 27))
			tiles.append(Vector2(x + 2 + k * 20, top + 2))
		c.draw_multiline(tiles, Color("7d2c2b"), 3.0)
		c.draw_line(Vector2(x + 14, top - 28), Vector2(x + 150, top - 28), Color("e98a56"), 4.0)
		for w in 3:
			var wx := x + 14 + w * 50.0
			if w == n % 3:
				c.draw_rect(Rect2(wx - 2, foot - 74, 34, 100), Kit.INK)
				c.draw_rect(Rect2(wx + 1, foot - 71, 28, 97), Color("5a3140"))
				c.draw_arc(Vector2(wx + 15, foot - 72), 15, PI, TAU, 8, Color("ffe0a0"), 5.0)
			else:
				var sh := Color("3d6f72") if n % 2 == 0 else Color("7a3f4e")
				c.draw_rect(Rect2(wx - 9, foot - 76, 48, 44), Kit.INK)
				c.draw_rect(Rect2(wx - 6, foot - 73, 42, 38), sh)
				c.draw_rect(Rect2(wx + 3, foot - 73, 24, 38), Color("ffd98a") if Kit.noise(n * 7 + w) > 0.3 else Color("563457"))
				c.draw_line(Vector2(wx + 15, foot - 73), Vector2(wx + 15, foot - 35), Kit.INK, 2.0)
				c.draw_rect(Rect2(wx - 9, foot - 34, 48, 5), Color("fff0cc"))
		# paper flags of the feast, from this roof to the next
		var last := Vector2(x + 82, top - 8)
		for k in range(1, 7):
			var u := k / 6.0
			var at := Vector2(x + 82 + 196 * u, lerpf(top - 8, top + 18, u) + 36.0 * sin(u * PI))
			c.draw_line(last, at, Color("fff0cc"), 2.0)
			var sway := sin(s.t * 0.13 + k + n) * 4.0
			c.draw_colored_polygon(PackedVector2Array([at + Vector2(-8, 0), at + Vector2(8, 1), at + Vector2(sway, 17)]), [Color("ffd34a"), Color("21b8a6"), Color("ff5d6c")][k % 3])
			last = at

func _jacaranda(c: CanvasItem, at: Vector2, n: int) -> void:
	Kit.limb(c, at + Vector2(0, 20), at + Vector2(-6, -70), 10, 6, Color("5e3b47"))
	Kit.limb(c, at + Vector2(-5, -58), at + Vector2(30, -98), 6, 4, Color("5e3b47"))
	Kit.limb(c, at + Vector2(-5, -64), at + Vector2(-38, -100), 5, 3, Color("5e3b47"))
	for pass_n in 3:
		for k in 8:
			var a := TAU * k / 8.0
			var r := 20.0 + 9.0 * Kit.noise(n * 9 + k)
			var p := at + Vector2(cos(a) * 52, -122 + sin(a) * 24 + sin(s.t * 0.06 + k) * 1.5)
			if pass_n == 0:
				c.draw_circle(p, r + 3, Kit.INK)
			elif pass_n == 1:
				c.draw_circle(p, r, Color("7d4bb0"))
			else:
				c.draw_circle(p + Vector2(-5, -8), r * 0.62, Color("b07ae0"))
	c.draw_circle(at + Vector2(-4, -126), 34, Color("a56bd8"))
	for k in 9:
		c.draw_circle(at + Vector2(-56 + 13 * k, -150 + 44 * Kit.noise(n + k * 4)), 5, Color("e0b4ff"))

func _road(c: CanvasItem, cam: float) -> void:
	_band(c, 336, 354, Color("cfa58c"))
	_band(c, 334, 338, Color("f2cfa6"))
	_band(c, 352, 357, Color("5b3b52"))
	_band(c, 356, 488, Color("76566f"))
	_band(c, 356, 366, Color("5f4260"))
	_band(c, 486, 494, Color("f2cfa6"))
	_band(c, 493, 502, Color("a87a72"))
	c.draw_colored_polygon(PackedVector2Array([_g(-10, 502), _g(970, 502), Vector2(970, 620), Vector2(-10, 620)]), Color("6d8a4a"))
	# joints of the pavement, and the stones of the street
	var joints := PackedVector2Array()
	var stones := PackedVector2Array()
	var lit := PackedVector2Array()
	var a := fposmod(-cam, 64.0) - 64.0
	for k in 17:
		var x := a + k * 64.0
		joints.append(_g(x, 338))
		joints.append(_g(x - 9, 353))
		joints.append(_g(x + 20, 487))
		joints.append(_g(x + 14, 501))
	var first := int(floorf(cam / 46.0))
	for k in 22:
		var n := first + k
		var x := n * 46.0 - cam
		for r in 6:
			var y := 368.0 + r * 21.0
			var ox := x + 23.0 * (r % 2)
			var pick := posmod(n * n * 3 + n * 5 + r * 7, 13)   # which stones show their edge
			var base := y + (ox - 480.0) * TILT
			if pick < 6:
				stones.append_array([Vector2(ox, base), Vector2(ox + 20, base + 2.6), Vector2(ox + 20, base + 2.6), Vector2(ox + 24, base + 12)])
			elif pick == 9:
				lit.append_array([Vector2(ox, base), Vector2(ox + 18, base + 2.3)])
	c.draw_multiline(joints, Color("8a5e62"), 2.0)
	c.draw_multiline(stones, Color("5f4260"), 3.0)
	c.draw_multiline(lit, Color("a37c8a"), 4.0)
	# lane marks
	var m := fposmod(-cam, 120.0) - 120.0
	for k in 10:
		for y: float in ([396.0, 440.0] if s.players < 4 else [385.0, 418.0, 451.0]):
			var x := m + k * 120.0
			c.draw_colored_polygon(PackedVector2Array([_g(x, y - 2), _g(x + 58, y - 2), _g(x + 56, y + 3), _g(x - 2, y + 3)]), Color(1.0, 0.88, 0.62, 0.75))
	# low sun on the street: long streaks that run with the speed
	for k in 6:
		var x := fposmod(k * 211.0 - cam * 1.12, 1150.0) - 130.0
		var y := 364.0 + 118.0 * Kit.noise(k + 3)
		c.draw_line(_g(x, y), _g(x + 90, y), Color(1, 0.86, 0.66, 0.3), 2.0)

func _speed_bump(c: CanvasItem, x: float) -> void:
	# painted arrows on the ground come first
	for k in 3:
		for l in _lanes() if x - 250.0 + k * 44.0 < 970.0 else 0:
			var ax := x - 250.0 + k * 44.0
			var y: float = lane_y(l)
			c.draw_polyline(PackedVector2Array([_g(ax, y - 11), _g(ax + 20, y), _g(ax, y + 11)]), Color(1, 0.84, 0.3, 0.45 + 0.4 * absf(sin(s.t * 0.15 - k * 0.7))), 6.0)
	if x > 1010.0:
		return
	c.draw_colored_polygon(PackedVector2Array([_g(x - 26, 357), _g(x + 22, 357), _g(x + 34, 488), _g(x - 14, 488)]), Kit.INK)
	for k in 7:
		var y := 358.0 + k * 18.4
		var sx := x + k * 1.7
		var col := GOLD if k % 2 == 0 else Color("3a2438")
		c.draw_colored_polygon(PackedVector2Array([_g(sx - 21, y + 5), _g(sx - 4, y - 8), _g(sx + 5, y - 8), _g(sx + 17, y + 5), _g(sx + 18, y + 17), _g(sx - 19, y + 17)]), col)
		c.draw_line(_g(sx - 5, y - 6), _g(sx - 4, y + 9), col.lightened(0.45), 5.0)

func _hole(c: CanvasItem, at: Vector2, n: int) -> void:
	c.draw_set_transform(at, ANGLE, Vector2.ONE)
	var rim := PackedVector2Array()
	var inner := PackedVector2Array()
	for k in 12:
		var a := TAU * k / 12.0
		var r := 0.85 + 0.3 * Kit.noise(n * 3 + k)
		rim.append(Vector2(cos(a) * 44 * r, sin(a) * 15 * r))
		inner.append(Vector2(cos(a) * 37 * r, 3 + sin(a) * 11 * r))
	Kit.shape(c, rim, Color("b08a8c"))
	c.draw_colored_polygon(inner, Color("2a1730"))
	c.draw_line(Vector2(-18, 6), Vector2(12, 7), Color("f59a6a"), 3.0)   # the sky in the puddle
	c.draw_line(Vector2(-4, 10), Vector2(18, 10), Color("b45a7c"), 2.0)
	c.draw_set_transform(Vector2.ZERO)

func _crate(c: CanvasItem, at: Vector2, n: int) -> void:
	_shade(c, at, 92, 0)
	c.draw_set_transform(at, ANGLE, Vector2.ONE)
	for k in 7:   # the fruit first, the box in front of it
		var p := Vector2(-28 + (k % 4) * 18 + (9 if k > 3 else 0), -42 - (12 if k > 3 else 0))
		Kit.disc(c, p, 10, Color("ff8f2e"))
		c.draw_line(p + Vector2(0, -9), p + Vector2(5, -13), Color("4f8a3a"), 4.0)
	Kit.box(c, Rect2(-38, -40, 76, 40), Color("8a5534"))
	for k in 3:
		c.draw_rect(Rect2(-38, -39 + k * 13, 76, 10), WOOD.lightened(0.1 - 0.1 * Kit.noise(n + k)))
	c.draw_rect(Rect2(-38, -40, 9, 40), Color("e4ae6c"))
	c.draw_rect(Rect2(29, -40, 9, 40), Color("a86c3c"))
	for k in 3:
		c.draw_circle(Vector2(-33, -33 + k * 13), 1.8, Kit.INK)
		c.draw_circle(Vector2(33, -33 + k * 13), 1.8, Kit.INK)
	c.draw_set_transform(Vector2.ZERO)

func _coin(c: CanvasItem, at: Vector2, k: Dictionary) -> void:
	_shade(c, at, 26, k.z)
	var turn := cos(s.t * 0.12 + float(k.d) * 0.01)
	c.draw_set_transform(at - Vector2(0, float(k.z) + 16.0 + sin(s.t * 0.1 + float(k.d) * 0.02) * 3.0), 0.15, Vector2(maxf(absf(turn), 0.2), 1.0))
	# a coin cut out of gold paper: eight sides, a fold, a star
	var p := PackedVector2Array()
	for i in 8:
		p.append(Vector2.from_angle(TAU * i / 8.0 + 0.39) * 15.0)
	Kit.shape(c, p, GOLD, 5.0)
	c.draw_colored_polygon(PackedVector2Array([p[5], p[6], p[7], p[0], p[1]]), Color("e89a2c"))
	c.draw_line(Vector2(0, -8), Vector2(0, 8), Color("fff6cf"), 4.0)
	c.draw_line(Vector2(-6, 0), Vector2(6, 0), Color("fff6cf"), 4.0)
	c.draw_set_transform(Vector2.ZERO)

func _ramp(c: CanvasItem, x: float) -> void:
	if x > 1100.0 or x < -200.0:
		return
	c.draw_colored_polygon(PackedVector2Array([_g(x - 130, 357), _g(x + 30, 357) - Vector2(0, 40), _g(x + 46, 488) - Vector2(0, 40), _g(x - 114, 488)]), Color("e4ae6c"))
	Kit.shape(c, PackedVector2Array([_g(x - 114, 488), _g(x + 46, 488) - Vector2(0, 40), _g(x + 46, 490)]), Color("8a5534"))
	for k in 7:
		var u := k / 6.0
		c.draw_line(_g(x - 130 + 160 * u, 357) - Vector2(0, 40 * u), _g(x - 114 + 160 * u, 488) - Vector2(0, 40 * u), Color("8a5534"), 3.0)
	for l in _lanes():
		var y: float = lane_y(l)
		for k in 2:
			var ax := x - 86.0 + k * 40.0 + (y - 357) * 0.12
			var up := Vector2(0, 13.0 + k * 10.0)
			c.draw_polyline(PackedVector2Array([_g(ax, y - 12) - up, _g(ax + 24, y) - up - Vector2(0, 6), _g(ax, y + 12) - up]), Color("ff4d5e"), 7.0)

func _finish_back(c: CanvasItem, x: float) -> void:
	if x > 1050.0:
		return
	c.draw_colored_polygon(PackedVector2Array([_g(x, 357), _g(x + 39, 357), _g(x + 54, 488), _g(x + 15, 488)]), Color("fff4dc"))
	for r in 11:   # chequered line across the stones
		for k in range((r + 1) % 2, 3, 2):
			var y := 357.0 + r * 11.9
			var sx := x + k * 13.0 + r * 1.4
			c.draw_colored_polygon(PackedVector2Array([_g(sx, y), _g(sx + 13, y), _g(sx + 14, y + 12), _g(sx + 1, y + 12)]), Kit.INK)
	Kit.limb(c, _g(x + 16, 354), _g(x + 16, 354) - Vector2(0, 236), 6, 5, Color("fff0cc"))

func _finish_front(c: CanvasItem, x: float) -> void:
	if x > 1050.0:
		return
	var a := _g(x + 16, 354) - Vector2(0, 232)
	var b := _g(x + 36, 494) - Vector2(0, 262)
	# a chequered cloth hangs between the two posts and beats in the wind
	for k in 7:
		for r in 3:
			var u0 := k / 7.0
			var u1 := (k + 1) / 7.0
			var p := a.lerp(b, u0) + Vector2(sin(s.t * 0.2 - k * 0.8) * 3.0, r * 15.0)
			var q := a.lerp(b, u1) + Vector2(sin(s.t * 0.2 - k * 0.8 - 0.8) * 3.0, r * 15.0)
			p.x += (k - 3.5) * 9.0
			q.x += (k - 2.5) * 9.0
			c.draw_colored_polygon(PackedVector2Array([p, q, q + Vector2(0, 15), p + Vector2(0, 15)]), Color("fff4dc") if (r + k) % 2 == 0 else Color("e2434f"))
	Kit.limb(c, _g(x + 36, 497), b + Vector2(0, 0), 7, 5, Color("fff0cc"))

## People on the near side: big, dark, fast. They only touch the lower edge.
func _crowd(c: CanvasItem, cam: float) -> void:
	var off := cam * 1.3
	var first := int(floorf(off / 118.0)) - 1
	for i in 10:
		var n := first + i
		var x := n * 118.0 - off + 40.0 * Kit.noise(n)
		if x < -60.0 or x > 1010.0:
			continue
		var y := _g(x, 545.0).y + 14.0 * Kit.noise(n * 3) - 10.0 * absf(sin(s.t * 0.16 + n * 1.7))
		if y > 590.0:
			continue
		var skin := Color("8a4f4a").lerp(Color("4d2a3a"), Kit.noise(n * 7))
		var wear: Color = [Color("8f2f4b"), Color("27626b"), Color("b0693a"), Color("5b3f86")][posmod(n, 4)]
		var hand := Vector2(x + 26, y - 44 + 8 * sin(s.t * 0.3 + n))
		Kit.limb(c, Vector2(x + 14, y + 12), hand, 7, 6, skin)
		Kit.limb(c, Vector2(x - 8, y + 34), Vector2(x + 8, y + 34), 24, 24, wear)
		Kit.disc(c, Vector2(x, y - 6), 17, skin)
		c.draw_arc(Vector2(x, y - 9), 15, PI * 0.95, TAU * 1.02, 10, Color("2a1730"), 9.0)
		if n % 2 == 0:
			var w := sin(s.t * 0.34 + n) * 8.0
			c.draw_line(hand + Vector2(0, 6), hand + Vector2(4, -34), Color("e4ae6c"), 4.0)
			Kit.shape(c, PackedVector2Array([hand + Vector2(4, -36), hand + Vector2(36, -30 + w), hand + Vector2(4, -15)]), Hero.CLOTH[posmod(n / 2, _many())])

# ---------------------------------------------------------------- drawing: the carts

func _bit_draw(c: CanvasItem, b: Dictionary, cam: float) -> void:
	var foot := _g(b.d - cam, b.y)
	var at := foot - Vector2(0, b.z)
	var t: float = b.t
	match b.kind:
		"dust":
			var r := 5.0 + 0.6 * t
			c.draw_circle(at, r, Color(0.86, 0.68, 0.62, 0.5 * (1.0 - t / 26.0)))
			c.draw_circle(at + Vector2(-r * 0.5, 3), r * 0.7, Color(0.95, 0.8, 0.7, 0.4 * (1.0 - t / 26.0)))
		"spark":
			var tail := Vector2(-float(b.vx) - 7.0, float(b.vz) * 1.5 - 1.0)
			c.draw_line(at, at + tail * 1.3, Color("ff8a2e"), 5.0)
			c.draw_line(at, at + tail * 0.8, Color("fff3b0"), 2.5)
		"fruit":
			_shade(c, foot, 22, b.z)
			Kit.disc(c, at - Vector2(0, 5), 9, Color("ff8f2e"), 2.5)
			c.draw_line(at - Vector2(0, 5) + Vector2.from_angle(b.a) * 6.0, at - Vector2(0, 5) + Vector2.from_angle(b.a) * 12.0, Color("4f8a3a"), 4.0)
		"slat":
			c.draw_set_transform(at, float(b.a) * 1.5, Vector2.ONE)
			Kit.box(c, Rect2(-20, -4, 40, 8), WOOD, 2.5)
			c.draw_set_transform(Vector2.ZERO)
		"part":
			_shade(c, foot, 46, b.z)
			c.draw_set_transform(at - Vector2(0, 12), b.a, Vector2.ONE)
			_part(c, b.who, b.k, -PARTS[b.k])
			c.draw_set_transform(Vector2.ZERO)

## Part k of cart `who`, in cart coordinates moved by `o`. 0 passenger, 1 mast, 2 nose, 3 front shell, 4 back shell, 5 front wheel.
func _part(c: CanvasItem, who: int, k: int, o: Vector2) -> void:
	if who == 2 and k < 5:
		_part_fridge(c, k, o)
		return
	if who == 3 and k < 5:
		_part_boat(c, k, o)
		return
	match k:
		0:
			if who == 0:   # a rubber duck on the rim
				Kit.shape(c, PackedVector2Array([o + Vector2(-68, -84), o + Vector2(-58, -77), o + Vector2(-38, -80), o + Vector2(-36, -72), o + Vector2(-44, -64), o + Vector2(-60, -65)]), GOLD)
				Kit.disc(c, o + Vector2(-42, -90), 10, GOLD)
				Kit.shape(c, PackedVector2Array([o + Vector2(-33, -94), o + Vector2(-20, -89), o + Vector2(-33, -85)]), Color("ff7a2e"), 2.5)
				c.draw_circle(o + Vector2(-39, -93), 2.2, Kit.INK)
			else:          # a brass horn
				Kit.limb(c, o + Vector2(-44, -72), o + Vector2(-60, -88), 4, 5, Color("e2a53a"))
				Kit.shape(c, PackedVector2Array([o + Vector2(-54, -90), o + Vector2(-72, -108), o + Vector2(-82, -94), o + Vector2(-62, -82)]), GOLD)
				c.draw_line(o + Vector2(-73, -105), o + Vector2(-80, -95), Color("7d4a22"), 5.0)
		1:
			if who == 0:   # the shower
				c.draw_polyline(PackedVector2Array([o + Vector2(-46, -60), o + Vector2(-48, -132), o + Vector2(-38, -142), o + Vector2(-26, -138)]), Kit.INK, 11.0)
				c.draw_polyline(PackedVector2Array([o + Vector2(-46, -60), o + Vector2(-48, -132), o + Vector2(-38, -142), o + Vector2(-26, -138)]), Color("cfd8e6"), 5.0)
				Kit.shape(c, PackedVector2Array([o + Vector2(-30, -140), o + Vector2(-20, -140), o + Vector2(-10, -126), o + Vector2(-38, -126)]), Color("eef4ff"))
			else:          # a gourd of mate with its metal straw, on a pole
				Kit.limb(c, o + Vector2(-46, -62), o + Vector2(-46, -112), 3, 3, WOOD)
				c.draw_line(o + Vector2(-44, -140), o + Vector2(-28, -166), Kit.INK, 9.0)
				c.draw_line(o + Vector2(-44, -140), o + Vector2(-28, -166), Color("eef4ff"), 4.0)
				Kit.disc(c, o + Vector2(-46, -122), 15, Color("8a4a2c"))
				Kit.box(c, Rect2(o + Vector2(-57, -141), Vector2(22, 8)), Color("cfd8e6"), 2.5)
				c.draw_line(o + Vector2(-54, -143), o + Vector2(-38, -143), Color("6fae3e"), 5.0)
		2:
			if who == 0:   # the tap
				Kit.limb(c, o + Vector2(50, -54), o + Vector2(70, -56), 6, 6, GOLD)
				Kit.limb(c, o + Vector2(71, -55), o + Vector2(75, -44), 6, 5, GOLD)
				c.draw_line(o + Vector2(61, -62), o + Vector2(61, -70), Kit.INK, 8.0)
				Kit.limb(c, o + Vector2(53, -72), o + Vector2(69, -72), 3.5, 3.5, Color("ff5d6c"))
			else:          # a cooking pot
				Kit.shape(c, PackedVector2Array([o + Vector2(52, -64), o + Vector2(74, -61), o + Vector2(83, -50), o + Vector2(82, -38), o + Vector2(72, -31), o + Vector2(52, -31)]), Color("71809a"))
				c.draw_line(o + Vector2(56, -59), o + Vector2(74, -56), Color("c9d6ea"), 5.0)
				Kit.disc(c, o + Vector2(86, -46), 4, Color("2a1730"), 2.0)
		3, 4:
			var f := 1.0 if k == 3 else -1.0
			if who == 0:
				var w := PackedVector2Array([o + Vector2(0, -68), o + Vector2(52 * f, -72), o + Vector2(57 * f, -64), o + Vector2(49 * f, -44), o + Vector2(34 * f, -31), o + Vector2(0, -31)])
				Kit.shape(c, w, Color("f4f1ff"))
				c.draw_colored_polygon(PackedVector2Array([o + Vector2(0, -44), o + Vector2(47 * f, -44), o + Vector2(34 * f, -33), o + Vector2(0, -33)]), Color("b9b4dc"))
				c.draw_line(o + Vector2(0, -50), o + Vector2(50 * f, -51), Hero.CLOTH[0], 6.0)
				Kit.limb(c, o + Vector2(0, -69), o + Vector2(54 * f, -72), 4, 4, Color.WHITE, 2.5)
			else:
				var w := PackedVector2Array([o + Vector2(0, -73), o + Vector2(28 * f, -72), o + Vector2(54 * f, -65), o + Vector2(56 * f, -48), o + Vector2(52 * f, -33), o + Vector2(0, -29)])
				Kit.shape(c, w, Color("b5622f"))
				for r in 3:
					c.draw_line(o + Vector2(0, -64 + r * 11), o + Vector2(53 * f, -59 + r * 9), Color("7d3a24"), 2.5)
				c.draw_line(o + Vector2(0, -70), o + Vector2(28 * f, -69), Color("ec9a55"), 5.0)
				for hx: float in [16.0, 43.0]:
					c.draw_line(o + Vector2(hx * f, -72 + hx * 0.09), o + Vector2(hx * f, -30 - hx * 0.05), Kit.INK, 10.0)
					c.draw_line(o + Vector2(hx * f, -70 + hx * 0.09), o + Vector2(hx * f, -32 - hx * 0.05), Color("8b97ab"), 5.0)
		5:
			_wheel(c, o + PARTS[5], 16.0, 0.4, 0.0, who)

## The third cart: the door of an old fridge, laid on its side, with what stood in it.
func _part_fridge(c: CanvasItem, k: int, o: Vector2) -> void:
	match k:
		0:    # a penguin of plaster, as they stand on every old fridge
			Kit.shape(c, PackedVector2Array([o + Vector2(-66, -70), o + Vector2(-68, -92), o + Vector2(-60, -108), o + Vector2(-46, -108), o + Vector2(-38, -92), o + Vector2(-40, -70)]), Color("26304a"))
			c.draw_colored_polygon(PackedVector2Array([o + Vector2(-58, -72), o + Vector2(-58, -92), o + Vector2(-50, -99), o + Vector2(-43, -90), o + Vector2(-44, -72)]), Color("fff6e4"))
			Kit.shape(c, PackedVector2Array([o + Vector2(-44, -103), o + Vector2(-31, -99), o + Vector2(-44, -95)]), Color("ff9a2e"), 2.5)
			c.draw_circle(o + Vector2(-49, -103), 2.4, Color.WHITE)
		1:    # a shelf of wire with a carton of milk on it
			for x: float in [-58.0, -48.0, -38.0]:
				c.draw_line(o + Vector2(x, -62), o + Vector2(x, -122), Kit.INK, 7.0)
				c.draw_line(o + Vector2(x, -62), o + Vector2(x, -122), Color("dfe8f2"), 3.0)
			Kit.box(c, Rect2(o + Vector2(-64, -126), Vector2(32, 6)), Color("dfe8f2"), 2.5)
			Kit.shape(c, PackedVector2Array([o + Vector2(-60, -126), o + Vector2(-60, -148), o + Vector2(-54, -158), o + Vector2(-42, -158), o + Vector2(-36, -148), o + Vector2(-36, -126)]), Color.WHITE)
			c.draw_rect(Rect2(o + Vector2(-58, -143), Vector2(20, 9)), Color("4f9be8"))
		2:    # the lamp of the fridge, still on
			Kit.limb(c, o + Vector2(50, -52), o + Vector2(62, -52), 7, 7, Color("8b97ab"))
			c.draw_circle(o + Vector2(74, -52), 19, Color(1.0, 0.95, 0.6, 0.35))
			Kit.disc(c, o + Vector2(73, -52), 11, Color("fff3a6"))
			c.draw_circle(o + Vector2(70, -56), 3.5, Color.WHITE)
		3, 4:
			var f := 1.0 if k == 3 else -1.0
			var w := PackedVector2Array([o + Vector2(0, -74), o + Vector2(46 * f, -74), o + Vector2(57 * f, -66), o + Vector2(57 * f, -40), o + Vector2(47 * f, -31), o + Vector2(0, -31)])
			Kit.shape(c, w, Color("9fe0cf"))
			c.draw_colored_polygon(PackedVector2Array([o + Vector2(0, -43), o + Vector2(55 * f, -43), o + Vector2(47 * f, -33), o + Vector2(0, -33)]), Color("6db7a8"))
			c.draw_line(o + Vector2(2 * f, -70), o + Vector2(44 * f, -70), Color("e3fff5"), 4.0)
			if k == 3:    # the long handle
				c.draw_line(o + Vector2(14, -55), o + Vector2(46, -55), Kit.INK, 11.0)
				c.draw_line(o + Vector2(14, -55), o + Vector2(46, -55), Color("e8eef6"), 5.0)
			else:         # and the magnets
				Kit.disc(c, o + Vector2(-18, -57), 6, Color("ff5d6c"), 2.0)
				Kit.disc(c, o + Vector2(-34, -61), 5, GOLD, 2.0)
				Kit.box(c, Rect2(o + Vector2(-50, -57), Vector2(10, 9)), Hero.CLOTH[2], 2.0)

## The fourth: half a boat, with its sail.
func _part_boat(c: CanvasItem, k: int, o: Vector2) -> void:
	match k:
		0:    # a gull that does not want to get off
			Kit.shape(c, PackedVector2Array([o + Vector2(-76, -84), o + Vector2(-58, -94), o + Vector2(-42, -92), o + Vector2(-38, -80), o + Vector2(-52, -72), o + Vector2(-64, -75)]), Color("f7f4ff"))
			c.draw_line(o + Vector2(-72, -84), o + Vector2(-50, -82), Color("8e93b8"), 6.0)
			Kit.disc(c, o + Vector2(-42, -98), 9, Color("f7f4ff"))
			Kit.shape(c, PackedVector2Array([o + Vector2(-35, -101), o + Vector2(-20, -96), o + Vector2(-35, -93)]), Color("ffb02e"), 2.5)
			c.draw_circle(o + Vector2(-39, -100), 2.2, Kit.INK)
		1:    # the mast and a sail that beats
			var beat := sin(s.t * 0.4) * 4.0
			Kit.limb(c, o + Vector2(-46, -60), o + Vector2(-46, -164), 4, 3, WOOD)
			Kit.shape(c, PackedVector2Array([o + Vector2(-50, -160), o + Vector2(-52, -98), o + Vector2(-92 + beat, -102), o + Vector2(-72 + beat * 1.5, -128)]), Color("fff4dc"))
			c.draw_line(o + Vector2(-54, -114), o + Vector2(-84 + beat, -114), Hero.CLOTH[3], 7.0)
		2:    # the bow post and its lantern
			Kit.shape(c, PackedVector2Array([o + Vector2(48, -66), o + Vector2(84, -78), o + Vector2(74, -54), o + Vector2(58, -36), o + Vector2(48, -34)]), Color("e8508f"))
			c.draw_line(o + Vector2(52, -62), o + Vector2(80, -73), Color("fff4dc"), 5.0)
			Kit.disc(c, o + Vector2(66, -52), 4.5, Color("fff4dc"), 2.0)
		3, 4:
			var f := 1.0 if k == 3 else -1.0
			var w := PackedVector2Array([o + Vector2(0, -68), o + Vector2(56 * f, -72), o + Vector2(54 * f, -54), o + Vector2(42 * f, -34), o + Vector2(0, -29)])
			Kit.shape(c, w, Color("c23b77"))
			c.draw_line(o + Vector2(0, -52), o + Vector2(51 * f, -55), Color("8a2656"), 3.0)
			c.draw_line(o + Vector2(0, -41), o + Vector2(44 * f, -43), Color("8a2656"), 3.0)
			c.draw_line(o + Vector2(0, -66), o + Vector2(55 * f, -70), Kit.INK, 11.0)
			c.draw_line(o + Vector2(0, -66), o + Vector2(54 * f, -70), Color("fff4dc"), 6.0)

const HUB := [Color("4b3144"), Color("7d4a2c"), Color("3f5a63"), Color("5a2742")]
const RIM := [Color("c9d6ea"), Color("e2a35a"), Color("b8f0de"), Color("ffb3d3")]
const INSIDE := [Color("8d87b8"), Color("5a2c22"), Color("e6f7f0"), Color("6e2247")]

func _wheel(c: CanvasItem, at: Vector2, r: float, turn: float, wobble: float, who: int) -> void:
	var tilt := Vector2(cos(wobble), sin(wobble) * 0.4)
	var rim := PackedVector2Array()
	for k in 13:
		var a := TAU * k / 12.0
		rim.append(at + Vector2(cos(a) * r * tilt.x + sin(a) * r * tilt.y * 0.3, sin(a) * r))
	c.draw_colored_polygon(rim.slice(0, 12), HUB[who])
	c.draw_polyline(rim, Kit.INK, 10.0)
	c.draw_polyline(rim, RIM[who], 4.0)
	for k in 3:
		var d := Vector2.from_angle(turn + PI * k / 3.0) * (r - 3)
		d.x *= tilt.x
		c.draw_line(at - d, at + d, Color("fff0cc"), 2.5)
	Kit.disc(c, at, 4.5, Hero.CLOTH[who], 2.0)

func _cart(c: CanvasItem, i: int, cam: float) -> void:
	var k: Dictionary = s.carts[i]
	var foot := _g(k.d - cam, k.y)
	_shade(c, foot, 158, k.z)
	var rough := 0.0 if k.z > 0.0 or k.v < 1.0 else (sin(s.t * 0.9 + i * 2) * 1.3 + sin(s.t * 1.7 + i) * 0.8)
	var pitch := ANGLE + rough * 0.008 + float(k.nod) * 0.16
	if k.z > 0.0:
		pitch += (-0.2 + 0.4 * float(k.hop) / HOP) if k.place == 0 else -0.035 * float(k.vz)
	if s.line > 0.0 and k.place == 0 and k.d > s.line - 380.0:   # up the planks of the ramp
		foot.y -= _climb(k.d)
		pitch -= 0.24 * Kit.span(k.d, s.line - 380.0, s.line - 340.0)
	var landed: bool = k.place > 0 and k.z == 0.0 and k.vz == 0.0
	var plank_only: bool = k.gone >= 6
	if plank_only and k.z == 0.0:
		pitch += 0.17   # the front lies on the ground
	var flip := 1.0
	if k.spin > 0:
		var u := 1.0 - float(k.spin) / 54.0
		flip = cos(Kit.ease_out(u) * TAU * 2.0)
		flip = signf(flip if flip != 0.0 else 1.0) * maxf(absf(flip), 0.22)
		pitch += sin(u * 20.0) * 0.1
	if k.flash > 0:
		foot.x += sin(s.t * 3.0) * 4.0
	var size := 0.96 + (float(k.y) - 374.0) * 0.0008
	var sq: float = k.sq
	c.draw_set_transform(foot - Vector2(0, float(k.z) + rough), pitch, Vector2(flip * size * (1.0 + sq * 0.5), size * (1.0 - sq * 0.6)))
	var turn: float = float(k.d) * 0.055
	var wob := 0.25 + 0.5 * sin(s.t * 0.31 + i) * (0.4 + 0.25 * float(k.gone))
	# the far wheels
	if not plank_only:
		_wheel(c, Vector2(56, -21), 14, turn, wob, i)
	if k.gone < 5:
		_wheel(c, Vector2(-38, -23), 17, turn, -wob, i)
	for n in [1]:
		if k.gone <= n:
			_part(c, i, n, _rattle(k, n))
	if k.gone <= 4:
		_shell_inside(c, i, k.gone)
	Kit.shape(c, PackedVector2Array([Vector2(-76, -31), Vector2(68, -33), Vector2(74, -26), Vector2(66, -20), Vector2(-74, -20)]), WOOD)
	c.draw_line(Vector2(-70, -29), Vector2(64, -30), WOOD.lightened(0.35), 3.0)
	c.draw_line(Vector2(-52, -24), Vector2(-10, -24), WOOD.darkened(0.3), 2.0)
	c.draw_line(Vector2(6, -25), Vector2(44, -24), WOOD.darkened(0.3), 2.0)
	_driver(c, i, k, landed)
	for n in [4, 3, 0, 2]:
		if k.gone <= n:
			_part(c, i, n, _rattle(k, n))
	if k.gone <= 5:
		_wheel(c, PARTS[5] + _rattle(k, 5), 16, turn, wob, i)
	_wheel(c, Vector2(-48, -19), 19, turn * 0.85, -wob * 1.2, i)
	if k.flash > 2:
		c.draw_colored_polygon(PackedVector2Array([Vector2(-78, -34), Vector2(-54, -76), Vector2(-20, -112), Vector2(22, -112), Vector2(56, -74), Vector2(80, -34), Vector2(60, -4), Vector2(-60, -4)]), Color(1, 1, 0.95, 0.72))
	c.draw_set_transform(Vector2.ZERO)

func _shell_inside(c: CanvasItem, who: int, _gone: int) -> void:
	c.draw_colored_polygon(PackedVector2Array([Vector2(-50, -78), Vector2(48, -78), Vector2(50, -60), Vector2(-52, -60)]), INSIDE[who])

## How much part n shakes: the next one to fall shakes more and more.
func _rattle(k: Dictionary, n: int) -> Vector2:
	if n != k.gone or k.place > 0 and k.z == 0.0:
		return Vector2.ZERO
	var u: float = Kit.span(k.loose, 90, 330)
	return Vector2(sin(s.t * 1.9) * 3.5, -absf(sin(s.t * 1.3)) * 7.0) * u

func _driver(c: CanvasItem, i: int, k: Dictionary, landed: bool) -> void:
	var cloth: Color = Hero.CLOTH[i]
	var trim: Color = Hero.TRIM[i]
	var dark := cloth.darkened(0.35)
	var tuck := Kit.ease_io(k.tuck)
	var up := Kit.ease_io(k.stand)
	var t: float = s.t
	var lean: float = k.lean
	var hip := Vector2(-20, -42)
	var chest := Vector2(-12 + lean * 6, -86).lerp(Vector2(12, -68), tuck)
	var head := Vector2(-2 + lean * 12, -115).lerp(Vector2(38, -86), tuck)
	var hand_a := Vector2(36, -72).lerp(Vector2(46, -70), tuck)
	var hand_b := Vector2(28, -76).lerp(Vector2(40, -74), tuck)
	var foot_a := Vector2(38, -40)
	var foot_b := Vector2(30, -42)
	# without a shell he rides standing, arms out
	var sway := sin(t * 0.17 + i * 2)
	hip = hip.lerp(Vector2(-6 + sway * 4, -76 + 12 * tuck), up)
	chest = chest.lerp(Vector2(2 + sway * 9 + 12 * tuck, -118 + 22 * tuck), up)
	head = head.lerp(Vector2(8 + sway * 12 + 20 * tuck, -148 + 26 * tuck), up)
	hand_a = hand_a.lerp(Vector2(58 + sway * 6, -118 - sway * 20), up)
	hand_b = hand_b.lerp(Vector2(-50 + sway * 4, -114 + sway * 22), up)
	foot_a = foot_a.lerp(Vector2(24, -38), up)
	foot_b = foot_b.lerp(Vector2(-30, -38), up)
	if k.z > 14.0 and k.hop > 0 or k.place > 0 and not landed:   # hands up in the air
		var fly := Kit.ease_out(clampf(float(k.z) / 45.0, 0.0, 1.0))
		hand_a = hand_a.lerp(head + Vector2(30, -34 + sin(t * 0.8) * 8), fly)
		hand_b = hand_b.lerp(head + Vector2(-28, -30 - sin(t * 0.8) * 8), fly)
	if k.spin > 0:
		head += Vector2(sin(t * 0.7) * 9, 0)
		hand_a = head + Vector2(34, -10 + sin(t * 0.9) * 14)
		hand_b = head + Vector2(-34, -8 - sin(t * 0.9) * 14)
	if k.flash > 0 or k.nod > 0.15:
		head += Vector2(22, 10) * float(k.nod)
		chest += Vector2(12, 3) * float(k.nod)
	var sad := 0.0
	if s.over > 0:
		var u := Kit.ease_io(Kit.span(t, s.over, s.over + 22))
		if _won(i):
			var hop := absf(sin((t - s.over) * 0.14)) * u
			var rise := Vector2(0, -20 * hop)
			hip = hip.lerp(Vector2(-2, -94), u) + rise   # he stands up straight on his plank
			chest = chest.lerp(Vector2(4, -136), u) + rise * 1.2
			head = head.lerp(Vector2(8, -166), u) + rise * 1.3
			foot_a += rise * 0.9
			foot_b += rise * 0.9
			hand_a = hand_a.lerp(head + Vector2(30 + 6 * sin(t * 0.3), -42), u)
			hand_b = hand_b.lerp(head + Vector2(-28 - 6 * sin(t * 0.3), -40), u)
		else:
			sad = u
			hip = hip.lerp(Vector2(-16, -42), u)
			chest = chest.lerp(Vector2(-6, -82), u)
			head = head.lerp(Vector2(8, -106 + 2 * sin(t * 0.08)), u)
			foot_a = foot_a.lerp(Vector2(50, -36), u)
			foot_b = foot_b.lerp(Vector2(38, -36), u)
			hand_a = hand_a.lerp(Vector2(26, -58), u)
			hand_b = hand_b.lerp(Vector2(20, -52), u)
	# far arm, legs, body, head, near arm
	var elbow_b := Kit.joint(chest + Vector2(-7, 2), hand_b, 30, 30, -1.0 if hand_b.x > chest.x else 1.0)
	Kit.limb(c, chest + Vector2(-7, 2), elbow_b, 8, 7, SKIN.darkened(0.18))
	Kit.limb(c, elbow_b, hand_b, 7, 6, SKIN.darkened(0.18))
	Kit.disc(c, hand_b, 9, trim.darkened(0.2))
	for leg in [[foot_b, dark.darkened(0.2), -5.0], [foot_a, dark, 5.0]]:
		var f: Vector2 = leg[0]
		var from := hip + Vector2(leg[2], 0)
		var knee := Kit.joint(from, f, 34, 34, 1.0)
		Kit.limb(c, from, knee, 12, 10, leg[1])
		Kit.limb(c, knee, f, 10, 7, leg[1])
		Kit.limb(c, f, f + Vector2(12, 1), 7, 6, trim)
	Kit.limb(c, hip, chest, 14, 18, cloth)
	var wind: float = 18.0 + float(k.v) * 2.2
	for n in 2:   # the band streams behind him with the speed
		var w := sin(t * 0.45 + n * 1.3) * 6.0
		var tail := PackedVector2Array([head + Vector2(-14, -4), head + Vector2(-14 - wind * 0.5, -4 + n * 6 + w * 0.5), head + Vector2(-16 - wind, -2 + n * 10 - w)])
		c.draw_polyline(tail, Kit.INK, 8)
		c.draw_polyline(tail, trim, 4)
	Kit.limb(c, chest + Vector2(2, -10), head, 7, 7, SKIN)
	Kit.disc(c, head, 17, SKIN)
	c.draw_line(head + Vector2(-17, -5), head + Vector2(17, -7), trim, 7)
	if sad > 0.0:
		_ring_of_shame(c, i, head, t - s.over)
		c.draw_line(head + Vector2(4, 3), head + Vector2(10, 5), Kit.INK, 2.5)
		c.draw_arc(head + Vector2(8, 13), 5, PI, TAU, 6, Kit.INK, 2.5)
	else:
		var scared: bool = k.spin > 0 or k.z > 60.0 or k.flash > 0
		c.draw_circle(head + Vector2(8, 1), 4.0 if scared else 2.4, Color.WHITE if scared else Kit.INK)
		if scared:
			c.draw_circle(head + Vector2(9, 1), 1.8, Kit.INK)
			c.draw_circle(head + Vector2(8, 10), 4.5, Color("5a1f33"))
		else:
			c.draw_arc(head + Vector2(8, 6), 5, 0.2, PI - 0.3, 6, Kit.INK, 2.5)
	var elbow_a := Kit.joint(chest + Vector2(6, 2), hand_a, 30, 30, -1)
	Kit.limb(c, chest + Vector2(6, 2), elbow_a, 9, 8, SKIN)
	Kit.limb(c, elbow_a, hand_a, 8, 7, SKIN)
	Kit.disc(c, hand_a, 10, trim)

## His own lost wheel comes down on him: falls, bounces once on the head, slips to the neck.
func _ring_of_shame(c: CanvasItem, who: int, head: Vector2, t: float) -> void:
	var at := head + Vector2(0, -340.0 + 318.0 * Kit.ease_in(Kit.span(t, 18, 46)))
	if t > 46.0:
		at = head + Vector2(0, -22.0 - 34.0 * Kit.swell(Kit.span(t, 46, 66)))
	var slip := Kit.ease_io(Kit.span(t, 66, 76))
	at += Vector2(0, 40.0 * slip)
	var flat := 1.0 - 0.62 * Kit.span(t, 46, 70)
	var ring := PackedVector2Array()
	for n in 17:
		var a := TAU * n / 16.0
		if slip > 0.5 and sin(a) < -0.25:
			continue
		ring.append(at + Vector2(cos(a) * 27, sin(a) * 27 * flat + 3.0 * sin(t * 0.5) * (1.0 - Kit.span(t, 76, 110)) * cos(a)))
	if slip > 0.5:   # the front half only: it hangs on his neck
		ring = ring.slice(0, 10) if ring.size() > 10 else ring
	c.draw_polyline(ring, Kit.INK, 13.0)
	c.draw_polyline(ring, RIM[who], 6.0)

func make_sounds() -> Dictionary:
	return {
		"rattle": Synth.after(Synth.hiss(0.03, 0.14, 0.75), Synth.tone(170, 120, 0.03, 0.08, "triangle"), 0.045),
		"creak": Synth.mix([Synth.tone(420, 640, 0.09, 0.12, "saw"), Synth.hiss(0.08, 0.12, 0.3)]),
		"hop": Synth.tone(180, 520, 0.16, 0.3, "triangle"),
		"land": Synth.mix([Synth.tone(120, 48, 0.16, 0.5), Synth.after(Synth.hiss(0.04, 0.3, 0.3), Synth.hiss(0.06, 0.2, 0.3), 0.06)]),
		"crash": Synth.mix([Synth.hiss(0.32, 0.55, 0.4), Synth.tone(150, 40, 0.24, 0.6), Synth.after(Synth.tone(610, 560, 0.09, 0.2, "square"), Synth.tone(430, 400, 0.12, 0.2, "square"), 0.07)]),
		"twang": Synth.mix([Synth.tone(310, 140, 0.35, 0.22, "saw"), Synth.tone(620, 300, 0.2, 0.15, "triangle")]),
		"clank": Synth.mix([Synth.tone(1240, 1180, 0.13, 0.13), Synth.tone(2010, 1950, 0.08, 0.1), Synth.hiss(0.03, 0.2, 0.1)]),
		"coin": Synth.after(Synth.hiss(0.04, 0.2, 0.0), Synth.tone(1180, 1570, 0.13, 0.22, "triangle"), 0.02),
		"bump": Synth.mix([Synth.tone(95, 38, 0.3, 0.7), Synth.hiss(0.12, 0.6, 0.5), Synth.tone(880, 860, 0.25, 0.2)]),
		"whirl": Synth.after(Synth.tone(900, 420, 0.3, 0.18), Synth.tone(800, 330, 0.4, 0.18), 0.28),
		"scrape": Synth.mix([Synth.hiss(0.2, 0.22, 0.05), Synth.tone(2600, 2100, 0.18, 0.05, "saw")]),
		"horn": Synth.after(Synth.tone(392, 392, 0.22, 0.25, "square"), Synth.tone(523, 523, 0.6, 0.28, "square"), 0.2),
		"boom": Synth.mix([Synth.tone(100, 420, 0.45, 0.4, "triangle"), Synth.hiss(0.5, 0.4, 0.6)]),
		"bonk": Synth.mix([Synth.tone(520, 300, 0.16, 0.5, "triangle"), Synth.tone(1400, 1390, 0.4, 0.12)]),
		"cheer": Synth.mix([Synth.hiss(1.5, 0.35, 0.35), Synth.tone(520, 780, 0.8, 0.1, "saw", 0.2), Synth.after(Synth.tone(784, 784, 0.2, 0.25, "square"), Synth.tone(1046, 1046, 0.7, 0.25, "square"), 0.18)]),
	}
