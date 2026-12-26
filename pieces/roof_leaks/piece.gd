extends "res://kit/piece.gd"
## THE ROOF LEAKS: rain over Curitiba, and the old bandstand in the park is full of holes.
## Walk into a zinc bucket to push it, kick it to send it sliding, so that every drip falls into one.
## Storyboard
##  0-0.4 s  Grey rain over the lake behind the bandstand, in three layers; water runs off the back eave in threads.
##           Under the turquoise ceiling with its white wooden lace: four buckets by the pillars, the friends in the middle.
##  0.4 s    Lightning over the lake, everything goes white, the thunder rolls a moment later. Two brown stains start to
##           grow on the ceiling and a dark wet circle grows on the boards under each one: here it is going to drip.
##  2.4 s    The first drop: it swells under the stain, hangs on a thin neck, lets go, stretches as it falls, a tiny
##           second drop behind it. Into a bucket: plink, a note of the tune, a ring and a little jet in the water,
##           a music note floats up. On the boards: it breaks into a crown and a puddle grows.
##           Every drop caught plays the next note of one tune; a miss sends the tune back to the start of its line.
##           Eight in a row finish a line: a chord and +200.
##  Push     Walk into a bucket and it goes ahead of you; stop, and the water swings inside and settles.
##  Kick     3 ticks still, the tin flashes and rings, then it slides far, leaning, the water slopping from side to side,
##           the wire handle swinging after the body.
##  Full     Six drops: the water is at the rim and runs down the sides. One more and it sloshes over: no note, a puddle.
##           Kick it out from under the roof, past a pillar: it tips over in the rain, the water flies out in an arc,
##           it rights itself and slides back in, empty. 30 a drop; 500 when a full bucket went out in one kick.
##  5, 9, 13, 17.7 s  More thunder, new stains, the oldest leak dries up. 9 s: three leaks at once, faster drips.
##           17.7 s: faster again. Never more than three leaks, never more than the four buckets can answer.
##  21.5 s   The great thunder: the stage shakes, a big stain spreads in the middle, and a heavy leak pours big drops.
##  26 s     The rain stops. The evening light comes back, a rainbow over the lake, a last chord; everybody cheers.
const PLAY := 26 * 60
const ENDING := 165
const FULL := 5
const DEEP := 2.3          # a step in depth counts this much more than a step across
const REACH := 40.0        # how close the body comes to a bucket, in those units
const GRAV := 0.42
const KICK_OUT := 230.0     # a kicked full bucket slides at least this far: the bot kicks from there
const RIM := 50.0
const EAVE := 176.0          # the back edge of the ceiling on the screen
const BOARD_BACK := 345.0    # the bandstand floor, back and front edge
const BOARD_FRONT := 505.0
const THUNDER := [[24, 1], [190, 1], [390, 1], [560, 2], [760, 1], [940, 1], [1100, 2], [1290, 0]]   # tick, new holes (0: the great leak)
const CAP := [0, 2, 2, 3]
const EVERY := [0, 88, 68, 54]
const WARN := [0, 120, 110, 100]
const SWELL := 34
const HOMES := [[300.0, 400.0], [420.0, 462.0], [560.0, 400.0], [680.0, 462.0]]   # where the bot likes buckets to wait
const FREQ := [392.0, 440.0, 523.25, 587.33, 659.25, 783.99, 880.0, 1046.5]
const TUNE := [2, 4, 5, 4, 6, 5, 4, 3, 2, 4, 5, 7, 6, 5, 4, 5, 6, 7, 6, 5, 4, 5, 3, 4, 2, 3, 4, 5, 3, 1, 0, 2]
const WATER := Color("8fd0ee")
const CEIL_A := Color("5f9a95")
const CEIL_B := Color("548b89")
const STAIN := Color("7d7149")
const WOOD := Color("7f5a4e")
const BEAM := Color("6a4232")
const IRON := Color("2c3d3f")
const LACE := Color("f2e5c9")
const PAINT := [Color("aab7c5"), Color("b9c2b0"), Color("d4553f"), Color("a3b3c8")]
const NOTE_COL := [Color("ff9ac8"), Color("ffd36b"), Color("8ff0d8"), Color("ffffff"), Color("c9a8ff"), Color("ffb070"), Color("9fe3ff"), Color("ff7fa0")]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "The roof leaks", "city": "curitiba", "seconds": 26}

func start() -> void:
	s.buckets = []
	var spots := [[200.0, 392.0], [236.0, 466.0], [724.0, 392.0], [760.0, 466.0]]
	for i in spots.size():
		s.buckets.append({"x": spots[i][0], "y": spots[i][1], "vx": 0.0, "vy": 0.0, "water": 0, "slosh": 0.0, "sv": 0.0,
			"hand": 0.0, "hv": 0.0, "squash": 0.0, "hit": 0, "by": -1, "one": -1, "tip": 0, "side": 1, "paint": i, "n": rand_int(0, 999)})
	s.leaks = []
	s.drops = []
	s.bits = []
	s.fx = []
	s.pops = []
	s.puddles = []
	s.storm = 0        # the next thunder of the list
	s.over = false
	s.caught = 0       # drops caught by a bucket
	s.lead = rand_int(0, 1)   # whose turn it is when both hit the same bucket on the same tick
	s.wet = [0, 0]
	s.tune = 0
	s.streak = 0
	s.flash = 0
	s.big_flash = false
	s.boom = 0
	s.bolt = 0
	s.hold = 0
	s.shake = 0
	if s.players == 1:
		s.heroes[0].x = 480.0
		s.heroes[0].y = 432.0
	else:
		s.heroes[0].x = 380.0
		s.heroes[1].x = 580.0
		for h in s.heroes:
			h.y = 432.0

## Half the width of the roof at a depth of the floor: the pillars stand on it, in perspective.
func _edge(y: float) -> float:
	return 382.0 * lerpf(0.85, 1.0, Kit.span(y, BOARD_BACK, BOARD_FRONT))

func _inside(x: float, y: float) -> bool:
	return absf(x - 480.0) < _edge(y) + 14.0

func _ceil_y(y: float) -> float:
	return EAVE - (y - BOARD_BACK) * (EAVE - 14.0) / (BOARD_FRONT - BOARD_BACK)

func _step() -> int:
	return 1 if s.t < 540 else 2 if s.t < 1060 else 3

# ---------------------------------------------------------------- one tick

func tick(inputs: Array) -> void:
	for list in [s.fx, s.pops]:
		for f in list:
			f.t += 1
	s.fx = s.fx.filter(func(f): return f.t < 44)
	s.pops = s.pops.filter(func(p): return p.t < 50)
	s.shake = maxi(s.shake - 1, 0)
	s.flash = maxi(s.flash - 1, 0)
	if s.boom > 0:
		s.boom -= 1
		if s.boom == 0:
			play("thunder")
	if s.hold > 0:   # the whole stage stands still a moment: that is what gives a kick its weight
		s.hold -= 1
		return
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		var x0: float = h.x
		var y0: float = h.y
		Hero.step(h, inputs[i] if s.t < PLAY else 0)
		s.wet[i] = maxi(s.wet[i] - 1, 0)
		_push(h, float(h.x) - x0, float(h.y) - y0)
	if s.players == 2:   # two friends never stand in one place: they lean apart
		var a: Dictionary = s.heroes[0]
		var b: Dictionary = s.heroes[1]
		var dx: float = float(b.x) - float(a.x)
		if absf(dx) < 44.0 and absf(float(b.y) - float(a.y)) < 16.0:
			var side := 1.0 if dx > 0.0 or (dx == 0.0 and a.slot == 0) else -1.0
			var gap := (44.0 - absf(dx)) * 0.25
			a.x = clampf(float(a.x) - side * gap, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
			b.x = clampf(float(b.x) + side * gap, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
	if s.t >= PLAY and not s.over:   # never "==": the freeze of a kick can skip a tick
		s.over = true
		if s.caught > 0:
			play("bravo")
			for h in s.heroes:
				Hero.cheer(h)
	if s.over and s.caught == 0:     # nothing caught: they stand in the water, and the roof has a last word for each
		var since: int = s.t - PLAY
		for h in s.heroes:
			if since < 60 and s.t % 6 == 0:
				_puddle(h.x, float(h.y) + 3.0, 5.0)
			if since % 48 == 6 + 12 * int(h.slot):
				s.drops.append({"x": float(h.x) + 4.0 * h.dir, "y": h.y, "z": float(h.y) - _ceil_y(h.y) - 20.0, "vz": -1.2, "r": 7.5, "tiny": false})
	_blows()
	_buckets()
	_sky()
	_leaks()
	_drops()
	_bits()

## Walking into a bucket moves it: it is pushed out of the way of the body, toward where you walk.
## Depth counts more than width (the floor is seen at a slant), so the body is a flat ring around the feet.
func _push(h: Dictionary, dx: float, dy: float) -> void:
	if dx == 0.0 and dy == 0.0:
		return
	for b in s.buckets:
		if b.tip > 0:
			continue
		var d := Vector2(float(b.x) - float(h.x), (float(b.y) - float(h.y)) * DEEP)
		var gap := d.length()
		if gap >= REACH or Vector2(dx, dy * DEEP).dot(d) <= 0.0:
			continue
		var n := d / gap if gap > 0.01 else Vector2(h.dir, 0)
		var nx: float = float(h.x) + n.x * REACH
		var ny: float = clampf(float(h.y) + n.y * REACH / DEEP, Kit.Y_BACK + 4.0, Kit.Y_FRONT)
		b.vx = clampf((nx - float(b.x)) * 0.35, -1.4, 1.4)
		b.vy = clampf((ny - float(b.y)) * 0.35, -1.0, 1.0)
		b.x = nx
		b.y = ny
		b.by = h.slot
		b.one = -1
		if s.t % 16 == 0:
			play("scrape")

func _blows() -> void:
	var kicks := []          # every blow is seen first, and only then they land
	for h in s.heroes:
		if h.get("spent", -1) == h.swing:   # one swing, one bucket
			continue
		for b in s.buckets:
			if b.tip > 0:
				continue
			var kind := Hero.touches(h, b, b.x, b.y, 26.0, 0.0, 66.0)
			if kind == "":
				continue
			h.spent = h.swing
			kicks.append([h, b, kind])
			break
	if kicks.size() == 2 and kicks[0][1] == kicks[1][1]:   # both on the same bucket: they take turns
		kicks = [kicks[s.lead]]
		s.lead = 1 - int(s.lead)
	for one in kicks:
		var h: Dictionary = one[0]
		var b: Dictionary = one[1]
		var kind: String = one[2]
		var power: float = 12.5 if kind == "kick" else 9.5 if kind == "air" else 6.5
		power *= 1.0 - 0.08 * float(b.water) / FULL
		b.vx = h.dir * power
		b.vy = clampf((float(b.y) - float(h.y)) * 0.08, -1.0, 1.0)
		b.hit = 7
		b.squash = 0.22
		b.by = h.slot
		b.one = h.slot
		s.hold = 3
		s.shake = 3
		play("kick")
		s.fx.append({"k": "bang", "x": float(b.x) - h.dir * 18.0, "y": b.y, "z": 28.0, "t": 0, "n": int(b.n) + s.t})

## Points for whoever placed the bucket. One that nobody has touched belongs to both.
func _pay(by: int, points: int) -> void:
	if by >= 0 and by < s.players:
		s.score[by] += points
		return
	for i in s.players:
		s.score[i] += points / int(s.players)

func _buckets() -> void:
	var list: Array = s.buckets
	for b in list:
		b.hit = maxi(b.hit - 1, 0)
		b.squash *= 0.82
		var vx0: float = b.vx
		if b.tip > 0:
			_tipping(b)
		else:
			var fast: bool = absf(b.vx) > 2.5
			b.vx *= 0.965 if fast else 0.8
			b.vy *= 0.85
			if absf(b.vx) < 0.05:
				b.vx = 0.0
		b.x += b.vx
		b.y += b.vy
		if b.x < 34.0 or b.x > 926.0:
			b.x = clampf(b.x, 34.0, 926.0)
			b.vx = -float(b.vx) * 0.4
			b.hit = 4
			play("clank")
		if b.y < Kit.Y_BACK + 4.0 or b.y > Kit.Y_FRONT:
			b.y = clampf(b.y, Kit.Y_BACK + 4.0, Kit.Y_FRONT)
			b.vy = 0.0
		if absf(b.vx) < 0.6:
			b.one = -1
		# the water and the handle lag behind the tin: they swing on springs driven by how fast it speeds up
		var ax: float = float(b.vx) - vx0
		b.sv = (float(b.sv) - 0.075 * float(b.slosh) + 0.04 * ax) * 0.93
		b.slosh = clampf(float(b.slosh) + float(b.sv), -0.6, 0.6)
		b.hv = (float(b.hv) - 0.05 * float(b.hand) - 0.05 * ax) * 0.94
		b.hand = clampf(float(b.hand) + float(b.hv), -1.3, 1.3)
		if b.tip == 0 and b.water > 0 and not _inside(b.x, b.y):
			_out(b)
	for i in list.size():
		for j in range(i + 1, list.size()):
			_meet(list[i], list[j])

func _meet(a: Dictionary, b: Dictionary) -> void:
	if a.tip > 0 or b.tip > 0:
		return
	var dx: float = float(b.x) - float(a.x)
	if absf(dx) >= 44.0 or absf(float(b.y) - float(a.y)) >= 18.0:
		return
	var dir := 1.0 if dx >= 0.0 else -1.0
	var gap := (44.0 - absf(dx)) * 0.5
	a.x -= dir * gap
	b.x += dir * gap
	var closing: float = (float(a.vx) - float(b.vx)) * dir
	if closing <= 0.0:
		return
	var ma := 1.0 + 0.15 * float(a.water)
	var mb := 1.0 + 0.15 * float(b.water)
	var p := 2.0 * closing / (ma + mb) * 0.9
	a.vx -= dir * p * mb
	b.vx += dir * p * ma
	if closing > 1.5:
		a.hit = 4
		b.hit = 4
		play("clank")
		if a.one >= 0 and b.one < 0:   # one kick that sends another bucket out still counts as one kick
			b.one = a.one
			b.by = a.by
		elif b.one >= 0 and a.one < 0:
			a.one = b.one
			a.by = b.by

func _out(b: Dictionary) -> void:
	b.tip = 1
	b.side = -1 if b.x < 480.0 else 1
	var points: int = 500 if b.water >= FULL and b.one >= 0 else 30 * int(b.water)
	_pay(b.by, points)
	s.pops.append({"x": b.x, "y": float(b.y) - 96.0, "t": 0, "points": points})
	s.hold = 4 if points >= 500 else 2
	s.shake = 8 if points >= 500 else 3
	play("empty")
	if points >= 500:
		play("phrase")

func _tipping(b: Dictionary) -> void:
	b.tip += 1
	b.vx *= 0.8
	b.vy *= 0.8
	var t: int = b.tip
	if t >= 5 and t <= 18 and b.water > 0:
		for k in 2:
			s.bits.append({"x": float(b.x) + b.side * 30.0, "y": float(b.y) + rand_float(-5, 5), "z": rand_float(14, 34),
				"vx": b.side * rand_float(2.0, 6.5), "vy": rand_float(-0.4, 0.4), "vz": rand_float(2.0, 6.5), "r": rand_float(3.0, 6.0)})
	if t == 18:
		b.water = 0
		_puddle(float(b.x) + b.side * 70.0, b.y, 10.0)
	if t >= 56:
		b.tip = 0
		b.water = 0
		b.slosh = 0.0
		b.vx = -b.side * 5.5   # it rolls back in, empty
		b.hit = 3
		play("clank")

func _sky() -> void:
	if s.storm < THUNDER.size() and s.t >= THUNDER[s.storm][0]:   # in order, one by one: a freeze can delay one, never skip it
		var i: int = s.storm
		s.storm += 1
		var great: bool = i == THUNDER.size() - 1
		s.flash = 26 if great else 16
		s.big_flash = great
		s.boom = 4 if great else 14
		s.bolt = rand_int(0, 9999)
		if great:
			s.shake = 18
			play("crack")
			_open(true)
		else:
			for k in THUNDER[i][1]:
				_open(false, k)

func _busy() -> int:
	var n := 0
	for l in s.leaks:
		if l.left > 0:
			n += 2 if l.big else 1
	return n

## A new hole: never under a bucket, never close to another leak, and never more than the roof allows.
func _open(big: bool, opened := 0) -> void:
	var cap: int = CAP[_step()]
	var need := 2 if big else 1
	while _busy() + need > cap:
		var oldest := {}
		for l in s.leaks:
			if l.left > 0 and not l.big:
				oldest = l
				break
		if oldest.is_empty():
			break
		oldest.left = 0
	var at := Vector2(480, 420)
	var best_room := -99999.0
	for k in 60:
		var p := Vector2(rand_float(400, 560), rand_float(400, 440)) if big else Vector2(0, rand_float(372, 470))
		if not big:
			var e := _edge(p.y) - 90.0
			p.x = rand_float(480.0 - e, 480.0 + e)
		var room := 9999.0
		var near := 9999.0   # a loose bucket must be within reach: the leak asks for a push, not a march
		var march := 9999.0  # and a friend must be able to walk to it and push it there before the first drop
		for b in s.buckets:
			var d: float = Vector2(float(b.x) - p.x, (float(b.y) - p.y) * 2.0).length()
			room = minf(room, d - 70.0)
			if absf(float(b.x) - p.x) < 60.0 and absf(float(b.y) - p.y) < 40.0:   # never straight over a bucket: standing still earns nothing
				room -= 10000.0
			var loose: bool = b.tip == 0 and b.water < FULL - 1
			for l in s.leaks:
				if _live(l) and _catches(b, l):
					loose = false
			if loose:
				near = minf(near, d)
				for h in s.heroes:
					march = minf(march, d + Vector2(float(h.x) - float(b.x), (float(h.y) - float(b.y)) * 1.4).length())
		for l in s.leaks:
			if l.left > 0:
				room = minf(room, Vector2(float(l.x) - p.x, (float(l.y) - p.y) * 2.0).length() - 140.0)
		if near > 135.0:
			room = minf(room, 135.0 - near)
		var budget := 2.0 * float((120 if big else WARN[_step()]) + SWELL) / float(1 + maxi(0, opened - s.players + 1))
		if march > budget:
			room = minf(room, (budget - march) * 0.5)
		if room > best_room:
			best_room = room
			at = p
		if room > 0.0:
			break
	var step := _step()
	s.leaks.append({"x": at.x, "y": at.y, "cy": _ceil_y(at.y), "age": 0, "warn": 120 if big else WARN[step], "every": 18 if big else EVERY[step],
		"left": 99 if big else rand_int(5, 7), "next": 120 if big else WARN[step], "bead": -1, "big": big, "dry": 0, "n": rand_int(0, 999)})
	play("creak")

func _leaks() -> void:
	for l in s.leaks:
		l.age += 1
		if l.bead >= 0:
			l.bead += 1
			if l.bead >= (20 if l.big else SWELL):
				_release(l)
		elif l.left > 0 and l.age >= l.next and s.t < PLAY:
			l.bead = 0
		if l.left <= 0 and l.bead < 0:
			l.dry = mini(l.dry + 1, 999)

func _release(l: Dictionary) -> void:
	l.bead = -1
	l.left -= 1
	l.next = l.age + l.every + rand_int(-6, 6)
	var r := 10.0 if l.big else 7.5
	var high: float = float(l.y) - float(l.cy)
	s.drops.append({"x": l.x, "y": l.y, "z": high - r - 16.0, "vz": -1.2, "r": r, "tiny": false})
	s.drops.append({"x": float(l.x) + rand_float(-1.0, 1.0), "y": l.y, "z": high - 6.0, "vz": -0.2, "r": 2.2, "tiny": true})
	s.fx.append({"k": "snap", "x": l.x, "y": l.cy, "z": 0.0, "t": 0, "n": 0})
	play("drip")

func _drops() -> void:
	var keep := []
	for d in s.drops:
		var z0: float = d.z
		d.vz -= GRAV
		d.z += d.vz
		var gone := false
		if not d.tiny:
			for h in s.heroes:
				var top: float = float(h.z) + 178.0
				if absf(float(h.x) - float(d.x)) < 20.0 and absf(float(h.y) - float(d.y)) < 22.0 and z0 >= top and d.z < top:
					_miss(d, top, false)
					s.wet[h.slot] = 70
					play("plip")
					gone = true
					break
		if not gone and z0 > RIM and d.z <= RIM:
			for b in s.buckets:
				if b.tip == 0 and absf(float(b.x) - float(d.x)) < 30.0 and absf(float(b.y) - float(d.y)) < 20.0:
					if d.tiny:
						s.fx.append({"k": "plink", "x": b.x, "y": b.y, "z": RIM - 4.0, "t": 6, "n": 0})
					else:
						_catch(b, d)
					gone = true
					break
		if not gone and d.z <= 0.0:
			if not d.tiny:
				_miss(d, 0.0, true)
				play("splat")
			gone = true
		if not gone:
			keep.append(d)
	s.drops = keep

func _catch(b: Dictionary, d: Dictionary) -> void:
	if b.water >= FULL:   # over the rim: no note, the tune goes back to the start of its line
		for k in 6:
			var side := -1.0 if k % 2 == 0 else 1.0
			s.bits.append({"x": float(b.x) + side * 22.0, "y": float(b.y) + rand_float(-4, 4), "z": RIM, "vx": side * rand_float(0.8, 2.6),
				"vy": rand_float(-0.3, 0.3), "vz": rand_float(1.0, 3.5), "r": rand_float(2.5, 4.5)})
		_puddle(b.x, float(b.y) + 6.0, 6.0)
		b.sv += 0.06
		s.streak = 0
		s.tune -= s.tune % 8
		s.fx.append({"k": "plink", "x": b.x, "y": b.y, "z": RIM + 2.0, "t": 0, "n": 1})
		play("slosh")
		return
	b.water += 1
	s.caught += 1
	_pay(b.by, 50)
	var deg: int = TUNE[s.tune % TUNE.size()]
	play("n%d" % deg)
	s.fx.append({"k": "plink", "x": b.x, "y": b.y, "z": RIM - 6.0 - 5.0 * (1.0 - float(b.water) / FULL), "t": 0, "n": deg})
	s.fx.append({"k": "note", "x": float(b.x) + 8.0, "y": b.y, "z": 0.0, "t": 0, "n": deg})
	b.squash = 0.07
	b.sv += 0.05 if s.tune % 2 == 0 else -0.05
	s.tune += 1
	s.streak += 1
	if s.streak % 8 == 0:   # a line of the tune, whole
		_pay(b.by, 200)
		s.pops.append({"x": b.x, "y": float(b.y) - 110.0, "t": 0, "points": 200})
		play("phrase")

func _miss(d: Dictionary, z: float, floor_hit: bool) -> void:
	s.fx.append({"k": "crown", "x": d.x, "y": d.y, "z": z, "t": 0, "n": int(d.x) + s.t})
	for k in 4:
		s.bits.append({"x": d.x, "y": float(d.y) + rand_float(-3, 3), "z": z + 2.0, "vx": rand_float(-2.2, 2.2), "vy": rand_float(-0.3, 0.3),
			"vz": rand_float(1.5, 4.0), "r": rand_float(1.8, 3.2)})
	if floor_hit:
		_puddle(d.x, d.y, 4.0 if not d.r > 8.0 else 7.0)
	s.streak = 0
	s.tune -= s.tune % 8

func _puddle(x: float, y: float, grow: float) -> void:
	for p in s.puddles:
		if absf(float(p.x) - x) < 44.0 and absf(float(p.y) - y) < 16.0:
			p.r = minf(float(p.r) + grow, 48.0)
			return
	if s.puddles.size() < 16:
		s.puddles.append({"x": x, "y": clampf(y, Kit.Y_BACK, Kit.Y_FRONT + 10.0), "r": 10.0 + grow, "n": rand_int(0, 999)})

func _bits() -> void:
	var keep := []
	for p in s.bits:
		p.x += p.vx
		p.y += p.vy
		p.vz -= 0.4
		p.z += p.vz
		if p.z > 0.0:
			keep.append(p)
	s.bits = keep.slice(maxi(keep.size() - 110, 0))

func finished() -> bool:
	return s.t >= PLAY + ENDING

# ---------------------------------------------------------------- the bot: pure reading of the state

## A leak that still has a drop to give, even one the thunder closed while its last drop was forming.
func _live(l: Dictionary) -> bool:
	return l.left > 0 or l.bead >= 0

func _catches(b: Dictionary, l: Dictionary) -> bool:
	return absf(float(b.x) - float(l.x)) < 24.0 and absf(float(b.y) - float(l.y)) < 16.0

## How far the nearest friend has to walk to this bucket.
func _walk_to(b: Dictionary) -> float:
	var near := 99999.0
	for h in s.heroes:
		near = minf(near, absf(float(b.x) - float(h.x)))
	return near

func _jobs() -> Array:
	var jobs := []
	var used := {}
	for i in s.buckets.size():
		var b: Dictionary = s.buckets[i]
		var serving := false
		for l in s.leaks:
			if _live(l) and _catches(b, l):
				serving = true
		if b.tip == 0 and _inside(b.x, b.y) and (b.water >= FULL or (b.water >= FULL - 1 and not serving)):
			jobs.append({"out": true, "b": i, "l": -1, "wait": 0.0})
			used[i] = true
	for j in s.leaks.size():
		var l: Dictionary = s.leaks[j]
		if not _live(l):
			continue
		var served := false
		for b in s.buckets:
			if b.tip == 0 and b.water < FULL and _catches(b, l):
				served = true
		if served:
			continue
		var best := -1
		var far := 99999.0
		for i in s.buckets.size():
			var b: Dictionary = s.buckets[i]
			if used.has(i) or b.tip > 0 or b.water > FULL - 1:
				continue
			var busy := false
			for o in s.leaks:
				if _live(o) and o != l and _catches(b, o):
					busy = true
			if busy:
				continue
			var d: float = absf(float(b.x) - float(l.x)) + 2.0 * absf(float(b.y) - float(l.y)) + 0.6 * _walk_to(b) + 60.0 * float(b.water)
			if d < far:
				far = d
				best = i
		if best >= 0:
			used[best] = true
			jobs.append({"out": false, "b": best, "l": j, "wait": float(l.next) - float(l.age)})
	return jobs

func _cost(p: int, job: Dictionary) -> float:
	var h: Dictionary = s.heroes[p]
	var b: Dictionary = s.buckets[job.b]
	var goal := _goal(job)
	var cost: float = Vector2(float(b.x) - float(h.x), float(b.y) - float(h.y)).length() + Vector2(goal.x - float(b.x), goal.y - float(b.y)).length()
	if job.out:
		cost += -60.0 if b.water >= FULL else 160.0
	else:
		cost += 0.5 * maxf(float(job.wait), 0.0)   # the drop that comes first is answered first
	if s.players == 2 and (goal.x - 480.0) * (p - 0.5) < -40.0:   # two friends share the stage: each keeps to a side
		cost += 200.0
	return cost

## The job of player p. With two, both are chosen together, so that the pair walks the least.
func _choice(p: int) -> Dictionary:
	var jobs := _jobs()
	if s.players == 1 or jobs.size() == 0:
		var best := {}
		var low := 99999.0
		for job in jobs:
			var c := _cost(p, job)
			if c < low:
				low = c
				best = job
		return best
	var low := 99999.0
	var mine := {}
	for a in jobs.size():
		var ca := _cost(p, jobs[a])
		if jobs.size() == 1:
			var cb := _cost(1 - p, jobs[a])
			return jobs[a] if ca < cb or (ca == cb and p == 0) else {}
		for b in jobs.size():
			if a == b or jobs[a].b == jobs[b].b or (jobs[a].l >= 0 and jobs[a].l == jobs[b].l):
				continue
			var c := ca + _cost(1 - p, jobs[b])
			if c < low - 0.01 or (absf(c - low) <= 0.01 and p == 0):
				low = c
				mine = jobs[a]
	return mine

## A loose bucket far from the places where buckets wait, and the nearest empty place: [bucket, place], or [].
func _tidy(p: int, taken: Array) -> Array:
	var h: Dictionary = s.heroes[p]
	var best := []
	var low := 99999.0
	for spot in HOMES:
		var home := Vector2(spot[0], spot[1])
		var filled := false
		for b in s.buckets:
			if absf(float(b.x) - home.x) < 50.0 and absf(float(b.y) - home.y) < 30.0:
				filled = true
		if filled:
			continue
		for i in s.buckets.size():
			var b: Dictionary = s.buckets[i]
			if b.tip > 0 or b.water > 2 or (not taken.is_empty() and taken[0] == i):
				continue
			var placed := false
			for other in HOMES:
				if absf(float(b.x) - float(other[0])) < 50.0 and absf(float(b.y) - float(other[1])) < 30.0:
					placed = true
			for l in s.leaks:
				if _live(l) and _catches(b, l):
					placed = true
			if placed:
				continue
			var cost: float = Vector2(float(b.x) - float(h.x), float(b.y) - float(h.y)).length() + Vector2(home.x - float(b.x), home.y - float(b.y)).length()
			if cost < low:
				low = cost
				best = [i, home]
	return best

## Where the bucket of a job has to go.
func _goal(job: Dictionary) -> Vector2:
	var b: Dictionary = s.buckets[job.b]
	if job.out:
		var side := -1.0 if b.x < 480.0 else 1.0
		return Vector2(480.0 + side * (_edge(b.y) + 14.0 - KICK_OUT), b.y)
	var l: Dictionary = s.leaks[job.l]
	return Vector2(l.x, l.y)

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	if s.t >= PLAY or h.st in ["punch", "kick", "jump", "hurt"]:
		return 0
	var job := _choice(p)
	if job.is_empty():   # nothing urgent: spread the loose buckets over the middle, ready for the next thunder
		var tidy := _tidy(p, _tidy(0, []) if p == 1 else [])
		if not tidy.is_empty():
			return _steer(h, s.buckets[tidy[0]], tidy[1])
	if job.is_empty():   # nothing to do: wait near the middle, never under a drip
		var rest := Vector2(400.0 + 160.0 * p, 440.0)
		for l in s.leaks:
			if _live(l) and absf(float(l.x) - rest.x) < 60.0 and absf(float(l.y) - rest.y) < 40.0:
				rest.x += 90.0 if rest.x < float(l.x) + 1.0 and rest.x > 300.0 else -90.0
		return _walk(h, rest, {})
	var b: Dictionary = s.buckets[job.b]
	if job.out:
		var side := -1.0 if b.x < 480.0 else 1.0
		var goal := _goal(job)
		if (goal.x - float(b.x)) * side > 30.0:   # too far from the edge for one kick: push it nearer first
			return _steer(h, b, goal)
		return _blow_at(h, b, side, Kit.KICK)
	return _steer(h, b, _goal(job))

## Stand a kick away behind the bucket, face it, strike.
func _blow_at(h: Dictionary, b: Dictionary, side: float, key: int) -> int:
	var spot := Vector2(float(b.x) - side * 100.0, b.y)
	var off: float = absf(float(h.x) - spot.x)
	var deep: float = absf(float(h.y) - spot.y)
	if h.dir != int(side):
		if off < 7.0 and deep <= 5.0:
			return Kit.RIGHT if side > 0.0 else Kit.LEFT
		return _walk(h, spot, b)
	if off <= 16.0 and deep <= 5.0:
		return key if s.t % 2 == 0 else 0
	return _walk(h, spot, b)

func _keys(v: Vector2) -> int:
	var out := 0
	var len := v.length()
	if len < 0.001:
		return 0
	if v.x > 0.38 * len:
		out |= Kit.RIGHT
	elif v.x < -0.38 * len:
		out |= Kit.LEFT
	if v.y > 0.38 * len:
		out |= Kit.DOWN
	elif v.y < -0.38 * len:
		out |= Kit.UP
	return out

## Push bucket b to the goal: stand behind it, then walk. Depth first while far from the leak, so the head stays out of the drip.
func _steer(h: Dictionary, b: Dictionary, goal: Vector2) -> int:
	var at := Vector2(b.x, b.y)
	var gap := goal - at
	if absf(gap.x) < 6.0 and absf(gap.y) < 4.0:
		return 0
	var sub := goal
	if absf(gap.y) > 5.0 and absf(gap.x) > 34.0:
		sub = Vector2(at.x, goal.y)
	if sub == goal and absf(gap.y) <= 8.0 and absf(gap.x) > 120.0:   # far, and in line: send it with a blow, push the rest
		if absf(b.vx) > 0.5:
			return 0
		return _blow_at(h, b, signf(gap.x), Kit.KICK if absf(gap.x) > 290.0 else Kit.PUNCH)
	var way := Vector2(sub.x - at.x, (sub.y - at.y) * DEEP).normalized()
	var spot := at - Vector2(way.x, way.y / DEEP) * (REACH - 3.0)
	if Vector2(float(h.x) - spot.x, (float(h.y) - spot.y) * DEEP).length() > 9.0:
		return _walk(h, spot, b)
	return _keys(way)

## Walk to a spot; go round the bucket instead of through it.
func _walk(h: Dictionary, spot: Vector2, b: Dictionary) -> int:
	var me := Vector2(h.x, h.y)
	if not b.is_empty():
		var rel := Vector2(me.x - float(b.x), (me.y - float(b.y)) * DEEP)
		var to := Vector2(spot.x - float(b.x), (spot.y - float(b.y)) * DEEP)
		if rel.length() < REACH + 30.0 and rel.length() > 0.01 and rel.normalized().dot(to.normalized()) < 0.4:
			var round := rel.orthogonal().normalized()
			if round.dot(to) < 0.0:
				round = -round
			return _keys(round + rel.normalized() * 0.4)
	var d := spot - me
	if d.length() > 12.0:   # never walk through another bucket: it would be pushed away from its drip
		var way := Vector2(d.x, d.y * DEEP).normalized()
		for o in s.buckets:
			if o == b or o.tip > 0:
				continue
			var rel := Vector2(float(o.x) - me.x, (float(o.y) - me.y) * DEEP)
			if rel.length() < REACH + 14.0 and rel.dot(way) > 0.0 and rel.length() < Vector2(d.x, d.y * DEEP).length():
				var round := way.orthogonal()
				if round.dot(rel) > 0.0:
					round = -round
				return _keys(Vector2(round.x, round.y / DEEP) + Vector2(way.x, way.y / DEEP) * 0.2)
	var out := 0
	if absf(d.x) > 3.0:
		out |= Kit.RIGHT if d.x > 0.0 else Kit.LEFT
	if absf(d.y) > 2.5:
		out |= Kit.DOWN if d.y > 0.0 else Kit.UP
	return out

# ---------------------------------------------------------------- drawing

func _ellipse(at: Vector2, rx: float, ry: float, rot := 0.0, n := 16) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		out.append(at + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	return out

func _half(at: Vector2, rx: float, ry: float, lower: bool, n := 10) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n + 1:
		var a := PI * i / n if lower else PI + PI * i / n
		out.append(at + Vector2(cos(a) * rx, sin(a) * ry))
	return out

## A stain is never round: corners pushed in and out by the noise, flattened by the perspective of the ceiling.
func _blob(at: Vector2, r: float, n: int, corners: int, rough: float, flat: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in corners:
		var a := TAU * i / corners
		var k := 1.0 - rough * Kit.noise(n + i * 7)
		out.append(at + Vector2(cos(a) * r * k, sin(a) * r * k * flat))
	return out

## A drop: round below, pulled to a point above when it stretches.
func _drop(c: CanvasItem, at: Vector2, r: float, tail: float, col := WATER) -> void:
	for pass_n in 2:
		var rr := r + (2.0 if pass_n == 0 else 0.0)
		var pts := PackedVector2Array()
		pts.append(at + Vector2(0, -r - tail - (2.5 if pass_n == 0 else 0.0)))
		for i in 11:
			var a := -PI / 3.0 + (5.0 * PI / 3.0) * i / 10.0
			pts.append(at + Vector2(cos(a), sin(a)) * rr)
		c.draw_colored_polygon(pts, Kit.INK if pass_n == 0 else col)
	c.draw_circle(at + Vector2(-0.35, -0.3) * r, r * 0.32, Color(1, 1, 1, 0.9))

func draw(c: CanvasItem) -> void:
	var jolt := Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * float(s.shake) * 0.5
	var rain: float = 1.0 - Kit.span(s.t, PLAY, PLAY + 90)
	_weather(c, rain)
	_ceiling(c, jolt)
	_eave(c, rain)
	_back(c)
	_boards(c, rain)
	var order := []
	for b in s.buckets:
		order.append([float(b.y), 0, b])
	for i in s.players:
		order.append([float(s.heroes[i].y), 1, i])
	for d in s.drops:
		order.append([float(d.y) - 0.5, 2, d])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for one in order:
		match one[1]:
			0:
				_bucket(c, one[2])
			1:
				_person(c, one[2])
			2:
				_falling(c, one[2])
	for p in s.bits:
		var at := Vector2(p.x, float(p.y) - float(p.z))
		c.draw_circle(at, float(p.r) + 1.5, Kit.INK)
		c.draw_circle(at, p.r, WATER)
	for f in s.fx:
		_fx(c, f)
	_side_rain(c, rain)
	_front(c, jolt)
	if s.flash > 0:
		var k: float = float(s.flash) / (26.0 if s.big_flash else 16.0)
		c.draw_rect(Rect2(0, 0, 960, 540), Color(0.93, 0.92, 1.0, (0.62 if s.big_flash else 0.42) * k * k))
	for p in s.pops:
		var up := Kit.ease_out(Kit.span(p.t, 0, 14))
		var size := 24 if p.points < 200 else 32 if p.points < 500 else 46
		Kit.text(c, str(p.points), Vector2(p.x, float(p.y) - 34.0 * up), size, Color(1, 0.93, 0.6, 1.0 - Kit.span(p.t, 36, 50)))
	if s.over and s.caught > 0:
		var u := Kit.overshoot(Kit.span(s.t, PLAY + 10, PLAY + 28))
		c.draw_set_transform(Vector2(480, 262), 0.0, Vector2(u, u))
		Kit.text(c, "BRAVO!", Vector2.ZERO, 70, Color("ffd36b"))
		c.draw_set_transform(Vector2.ZERO)

## The park behind, darkened by the rain, with lightning, two layers of rain, rings on the lake; after the rain a rainbow.
func _weather(c: CanvasItem, rain: float) -> void:
	c.draw_rect(Rect2(0, 0, 960, 540), Color(0.13, 0.11, 0.24, 0.6 * rain + 0.06))
	if s.t >= PLAY:
		var warm := 1.0 - rain
		c.draw_rect(Rect2(0, 0, 960, 345), Color(1.0, 0.62, 0.42, 0.13 * warm))
		var a := Kit.span(s.t, PLAY + 20, PLAY + 100)
		var bands := [Color("ff6b6b"), Color("ffb36b"), Color("ffe56b"), Color("7fe08a"), Color("6bc4ff"), Color("a88bff")]
		for i in bands.size():
			c.draw_arc(Vector2(600, 430), 250.0 - i * 8.0, PI * 1.08, PI * 1.08 + PI * 0.84 * Kit.ease_out(a), 48, Color(bands[i], 0.5 * a), 8.0)
	if s.flash > 6:
		var pts := PackedVector2Array()
		var x := 300.0 + 380.0 * Kit.noise(s.bolt)
		for i in 8:
			pts.append(Vector2(x + (Kit.noise(s.bolt + i * 11) - 0.5) * 50.0, 150.0 + i * 22.0))
		c.draw_polyline(pts, Color(0.8, 0.72, 1.0, 0.7), 9.0)
		c.draw_polyline(pts, Color.WHITE, 3.0)
	if rain < 0.02:
		return
	for layer in 2:
		var pts := PackedVector2Array()
		var count := 80 if layer == 0 else 46
		var speed := 6.0 if layer == 0 else 10.5
		var long := 9.0 if layer == 0 else 18.0
		for i in count:
			var x := Kit.noise(i * 13 + layer * 1000) * 1010.0 - 30.0
			var y := fposmod(Kit.noise(i * 7 + layer * 500) * 210.0 + s.t * speed, 210.0) + 140.0
			pts.append(Vector2(x, y))
			pts.append(Vector2(x - long * 0.2, y + long))
		c.draw_multiline(pts, Color(0.8, 0.84, 1.0, (0.24 if layer == 0 else 0.4) * rain), 1.0 if layer == 0 else 1.7)
	var rings := PackedVector2Array()
	for i in 22:   # rain rings on the lake
		var phase := fposmod(s.t + Kit.noise(i * 5) * 40.0, 40.0)
		if phase < 18.0:
			var at := Vector2(Kit.noise(i * 3 + 7) * 960.0, 240.0 + Kit.noise(i * 9) * 60.0)
			var w := 3.0 + phase * 0.7
			rings.append(at - Vector2(w, 0))
			rings.append(at + Vector2(w, 0))
	if rings.size() > 0:
		c.draw_multiline(rings, Color(0.85, 0.95, 1.0, 0.35 * rain), 1.5)

## The ceiling seen from below: turquoise boards painted long ago, brown beams, the stains, the drops being born.
func _ceiling(c: CanvasItem, jolt: Vector2) -> void:
	var o := jolt * 0.6
	for k in range(-9, 9):
		var a0 := 480.0 + k * 42.4
		var a1 := 480.0 + (k + 1) * 42.4
		c.draw_colored_polygon(PackedVector2Array([Vector2(a0, -6) + o, Vector2(a1, -6) + o, Vector2(480.0 + (a1 - 480.0) * 0.85, EAVE) + o,
			Vector2(480.0 + (a0 - 480.0) * 0.85, EAVE) + o]), CEIL_A if k % 2 == 0 else CEIL_B)
	var seams := PackedVector2Array()
	for k in range(-9, 10):
		var a := 480.0 + k * 42.4
		seams.append(Vector2(a, -6) + o)
		seams.append(Vector2(480.0 + (a - 480.0) * 0.85, EAVE) + o)
	c.draw_multiline(seams, Color("2d4b4d"), 2.0)
	for i in 14:   # paint flaking off in the damp
		var at := Vector2(160.0 + Kit.noise(i * 17) * 640.0, 20.0 + Kit.noise(i * 29) * 140.0) + o
		c.draw_colored_polygon(_blob(at, 4.0 + 5.0 * Kit.noise(i), i * 3, 6, 0.5, 0.5), Color("86b8af"))
	for beam in [[14.0, 16.0], [62.0, 13.0], [104.0, 10.0], [140.0, 8.0], [166.0, 6.0]]:
		var y: float = beam[0]
		var th: float = beam[1]
		var e := 382.0 * lerpf(1.0, 0.85, y / EAVE) + 6.0
		Kit.box(c, Rect2(480.0 - e + o.x, y + o.y, e * 2.0, th), BEAM, 2.5)
		c.draw_line(Vector2(480.0 - e + 2, y + th - 2) + o, Vector2(480.0 + e - 2, y + th - 2) + o, BEAM.lightened(0.25), 2.0)
	for l in s.leaks:
		_stain(c, l, o)
	for l in s.leaks:
		if l.bead >= 0:
			_bead(c, l)
	# the back eave: a dark fascia and a row of white wooden lace, the lambrequins of the old houses of the city
	Kit.box(c, Rect2(150 + o.x, EAVE - 3 + o.y, 660, 10), Color("5a3a2e"), 2.5)
	for i in 27:
		_lace(c, Vector2(162.0 + i * 24.5, EAVE + 7.0) + o, 0.55)

func _lace(c: CanvasItem, at: Vector2, k: float) -> void:
	var pts := PackedVector2Array()
	for p in [Vector2(-21, 0), Vector2(21, 0), Vector2(21, 7), Vector2(15, 11), Vector2(11, 20), Vector2(0, 27), Vector2(-11, 20), Vector2(-15, 11), Vector2(-21, 7)]:
		pts.append(at + p * k)
	Kit.shape(c, pts, LACE, 2.0)
	c.draw_circle(at + Vector2(0, 11) * k, 4.0 * k, Color("3b3350"))

func _stain(c: CanvasItem, l: Dictionary, o: Vector2) -> void:
	var at := Vector2(l.x, l.cy) + o
	var grow := Kit.ease_out(Kit.span(l.age, 0, l.warn))
	var r: float = (50.0 if l.big else 30.0) * grow + 3.0
	var fade := 1.0 - 0.65 * Kit.span(l.dry, 0, 240)
	var n: int = l.n
	c.draw_colored_polygon(_blob(at, r * 1.18, n, 13, 0.25, 0.6), Color(0.3, 0.27, 0.17, 0.6 * fade))
	c.draw_colored_polygon(_blob(at, r, n + 50, 13, 0.3, 0.6), Color(STAIN, 0.95 * fade))
	c.draw_colored_polygon(_blob(at, r * 0.78, n + 90, 11, 0.3, 0.6), Color(STAIN.lightened(0.12), 0.9 * fade))
	c.draw_colored_polygon(_blob(at, r * 0.45, n + 130, 9, 0.3, 0.6), Color(0.24, 0.29, 0.27, fade))
	if l.left > 0:   # wet: it shines, and the board has a crack
		c.draw_line(at + Vector2(-r * 0.3, -r * 0.18), at + Vector2(r * 0.05, -r * 0.24), Color(1, 1, 1, 0.45), 2.0)
		c.draw_polyline(PackedVector2Array([at + Vector2(-r * 0.6, -2), at + Vector2(-r * 0.2, 1), at + Vector2(r * 0.1, -1), at + Vector2(r * 0.55, 2)]), Kit.INK, 2.0)
		if l.age < l.warn:   # it is still growing: a darker ring creeps outward
			c.draw_polyline(_blob(at, r * 1.02, n + 50, 13, 0.3, 0.6), Color(0.2, 0.18, 0.1, 0.7), 2.0)

## A drop being born: it swells under the stain, hangs on a neck that thins, and lets go.
func _bead(c: CanvasItem, l: Dictionary) -> void:
	var a: float = l.bead
	var sw: float = 20.0 if l.big else float(SWELL)
	var big_r: float = 10.0 if l.big else 7.5
	var top := Vector2(l.x, l.cy)
	var grow := Kit.ease_out(Kit.span(a, 0, sw - 9.0))
	var pull := Kit.ease_in(Kit.span(a, sw - 9.0, sw))
	var r := lerpf(1.5, big_r, grow)
	var centre := top + Vector2(0, r * 0.8 + pull * 16.0)
	c.draw_colored_polygon(_ellipse(top, big_r * 1.1 + 2.0, 3.5), Kit.INK)
	c.draw_colored_polygon(_ellipse(top, big_r * 1.1, 2.2), WATER.darkened(0.15))
	if pull > 0.0:
		Kit.limb(c, top, centre - Vector2(0, r * 0.7), 2.6 * (1.0 - pull) + 0.9, 1.4 * (1.0 - pull) + 0.6, WATER, 1.5)
	_drop(c, centre, r, r * 0.5 * pull + 1.0)

func _falling(c: CanvasItem, d: Dictionary) -> void:
	var r: float = d.r
	var at := Vector2(d.x, float(d.y) - float(d.z))
	if not d.tiny:
		Kit.shadow(c, Vector2(d.x, d.y), r * 3.0, d.z)
	var tail: float = clampf(-float(d.vz) * 1.3, 0.0, 22.0)
	c.draw_line(at - Vector2(0, r + tail), at - Vector2(0, r + tail + tail * 1.2), Color(1, 1, 1, 0.3), maxf(r * 0.5, 1.0))
	_drop(c, at, r, tail)

## The back of the bandstand: water running off the eave in threads, two thin iron pillars and the balustrade.
func _eave(c: CanvasItem, rain: float) -> void:
	if rain < 0.02:
		return
	var pts := PackedVector2Array()
	for i in 20:
		var x := 166.0 + i * 33.0 + 6.0 * Kit.noise(i)
		var y := fposmod(Kit.noise(i * 3) * 120.0 + s.t * 7.5, 120.0) + 196.0
		pts.append(Vector2(x, y))
		pts.append(Vector2(x, y + 14.0))
	c.draw_multiline(pts, Color(0.85, 0.92, 1.0, 0.6 * rain), 2.0)

func _back(c: CanvasItem) -> void:
	var balusters := PackedVector2Array()
	for i in 37:
		var x := 162.0 + i * 17.8
		balusters.append(Vector2(x, 310))
		balusters.append(Vector2(x, 342))
	c.draw_multiline(balusters, Kit.INK, 8.0)
	c.draw_multiline(balusters, Color("d6c6a8"), 4.0)
	for y in [306.0, 343.0]:
		c.draw_line(Vector2(150, y), Vector2(810, y), Kit.INK, 9.0)
		c.draw_line(Vector2(150, y), Vector2(810, y), LACE.darkened(0.08), 5.0)
	for x in [155.0, 805.0]:
		Kit.box(c, Rect2(x - 6, EAVE + 4, 12, 342 - EAVE), IRON, 2.5)
		c.draw_line(Vector2(x - 2, EAVE + 8), Vector2(x - 2, 340), IRON.lightened(0.3), 2.0)

## The wet floor of the bandstand: boards in perspective, puddles, and a dark circle under each leak that is coming.
func _boards(c: CanvasItem, rain: float) -> void:
	c.draw_colored_polygon(PackedVector2Array([Vector2(146, BOARD_BACK), Vector2(814, BOARD_BACK), Vector2(872, BOARD_FRONT), Vector2(88, BOARD_FRONT)]), WOOD)
	var lines := PackedVector2Array()
	var rows := [BOARD_BACK]
	for i in range(1, 9):
		var y := BOARD_BACK + 160.0 * pow(i / 8.0, 1.2)
		rows.append(y)
		var e := _edge(y) + 4.0
		lines.append(Vector2(480 - e, y))
		lines.append(Vector2(480 + e, y))
	for r in 8:
		var y0: float = rows[r]
		var y1: float = rows[r + 1]
		for k in 3:
			var x := 480.0 + (Kit.noise(r * 7 + k * 31) * 2.0 - 1.0) * _edge(y1) * 0.9
			lines.append(Vector2(x, y0))
			lines.append(Vector2(x, y1))
	c.draw_multiline(lines, WOOD.darkened(0.42), 2.0)
	var shine := PackedVector2Array()
	for i in 9:   # the wet boards catch the light of the sky
		var y := 360.0 + Kit.noise(i * 13) * 140.0
		var x := 200.0 + Kit.noise(i * 7) * 520.0
		shine.append(Vector2(x, y))
		shine.append(Vector2(x + 40.0 + 60.0 * Kit.noise(i), y))
	c.draw_multiline(shine, Color(1.0, 0.82, 0.9, 0.16), 3.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(88, BOARD_FRONT), Vector2(872, BOARD_FRONT), Vector2(876, BOARD_FRONT + 9), Vector2(84, BOARD_FRONT + 9)]), WOOD.lightened(0.18))
	c.draw_line(Vector2(84, BOARD_FRONT + 9), Vector2(876, BOARD_FRONT + 9), Kit.INK, 2.5)
	c.draw_rect(Rect2(80, BOARD_FRONT + 10, 800, 26), Color("6c6480"))
	c.draw_line(Vector2(80, BOARD_FRONT + 22), Vector2(880, BOARD_FRONT + 22), Color("4d4660"), 2.0)
	for p in s.puddles:
		var at := Vector2(p.x, p.y)
		var r: float = p.r
		c.draw_colored_polygon(_blob(at, r, p.n, 12, 0.22, 0.3), Color(0.22, 0.2, 0.36, 0.7))
		c.draw_line(at + Vector2(-r * 0.5, -r * 0.08), at + Vector2(r * 0.2, -r * 0.1), Color(1.0, 0.8, 0.9, 0.35), 2.0)
		if rain > 0.5:
			var phase := fposmod(s.t + float(p.n), 30.0)
			c.draw_set_transform(at + Vector2((Kit.noise(p.n + int(s.t / 30)) - 0.5) * r, 0), 0.0, Vector2(1, 0.3))
			c.draw_arc(Vector2.ZERO, 2.0 + phase * 0.4, 0.0, TAU, 12, Color(0.9, 0.95, 1.0, 0.5 * (1.0 - phase / 30.0)), 1.5)
			c.draw_set_transform(Vector2.ZERO)
	for l in s.leaks:   # under each live leak: a dark wet target on the boards, and a ring that closes in as the drop swells
		if l.left <= 0 and l.bead < 0:
			continue
		var u := Kit.ease_out(Kit.span(l.age, 0, l.warn))
		var big := 1.5 if l.big else 1.0
		c.draw_set_transform(Vector2(l.x, l.y), 0.0, Vector2(1, 0.3))
		c.draw_circle(Vector2.ZERO, 30.0 * u * big, Color(0.1, 0.06, 0.2, 0.45))
		c.draw_circle(Vector2.ZERO, 16.0 * u * big, Color(0.1, 0.06, 0.2, 0.4))
		c.draw_arc(Vector2.ZERO, 30.0 * u * big, 0.0, TAU, 28, Color(0.8, 0.9, 1.0, 0.35), 3.0)
		if l.bead >= 0:
			var k: float = float(l.bead) / (20.0 if l.big else float(SWELL))
			c.draw_arc(Vector2.ZERO, (48.0 - 20.0 * k) * big, 0.0, TAU, 28, Color(0.9, 0.97, 1.0, 0.85 * k), 5.0)
		c.draw_set_transform(Vector2.ZERO)

## A zinc bucket: wider at the top, two ribs, a rim, a wire handle that swings late, water you can see from above.
func _bucket(c: CanvasItem, b: Dictionary) -> void:
	var at := Vector2(b.x, b.y)
	var tip: int = b.tip
	var side: float = b.side
	var ang: float = clampf(float(b.vx) * 0.02, -0.22, 0.22)
	if b.hit > 0:
		ang += sin(float(b.hit) * 2.1) * 0.06 * float(b.hit) / 7.0
	var pivot := Vector2.ZERO
	if tip > 0:
		var t := float(tip)
		var lay := Kit.overshoot(Kit.span(t, 0, 10)) * (1.0 - Kit.ease_io(Kit.span(t, 34, 48)))
		ang = side * 1.62 * lay + sin(t * 1.1) * 0.12 * Kit.span(t, 46, 50) * (1.0 - Kit.span(t, 50, 56))
		pivot = Vector2(side * 20.0, 0)
	var full: bool = b.water >= FULL and tip == 0
	var pulse := 0.03 * sin(s.t * 0.45) if full else 0.0
	Kit.shadow(c, at, 62)
	var sq: float = b.squash
	c.draw_set_transform(at + pivot, ang, Vector2(1.0 + sq + pulse, 1.0 - sq + pulse * 0.5))
	var o := -pivot
	var col: Color = PAINT[b.paint]
	var body := PackedVector2Array([o + Vector2(-18, 0), o + Vector2(18, 0), o + Vector2(24, -50), o + Vector2(-24, -50)])
	Kit.shape(c, body, col, 3.0)
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(-18, 0), o + Vector2(-10, 0), o + Vector2(-13, -50), o + Vector2(-24, -50)]), col.lightened(0.25))
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(9, 0), o + Vector2(18, 0), o + Vector2(24, -50), o + Vector2(12, -50)]), col.darkened(0.25))
	for y in [-14.0, -33.0]:
		var w: float = lerpf(18.0, 24.0, -y / 50.0)
		var rib := PackedVector2Array([o + Vector2(-w, y), o + Vector2(-w * 0.5, y + 2.5), o + Vector2(0, y + 3.2), o + Vector2(w * 0.5, y + 2.5), o + Vector2(w, y)])
		c.draw_polyline(rib, Kit.INK, 3.0)
		c.draw_polyline(rib, col.lightened(0.35), 1.2)
	c.draw_colored_polygon(_ellipse(o + Vector2(-7 + 12 * Kit.noise(b.n), -24), 4.0, 2.5), col.darkened(0.3))   # a dent
	var top := o + Vector2(0, -50)
	c.draw_colored_polygon(_ellipse(top, 26.5, 9.0), Kit.INK)
	c.draw_colored_polygon(_ellipse(top, 23.5, 7.0), Color("29303f"))
	if b.water > 0 and tip < 6:
		var u: float = float(b.water) / FULL
		var slosh: float = b.slosh
		var surf := top + Vector2(slosh * 7.0, (1.0 - u) * 3.5)
		var rx := 21.0 * (0.72 + 0.28 * u)
		var ry := 6.2 * (0.45 + 0.55 * u)
		c.draw_colored_polygon(_ellipse(surf, rx, ry, slosh * 0.55), WATER.darkened(0.25 * (1.0 - u)))
		c.draw_colored_polygon(_ellipse(surf + Vector2(-rx * 0.3, -ry * 0.2), rx * 0.35, ry * 0.3, slosh * 0.55), Color(1, 1, 1, 0.55))
		if full:   # at the rim: it glints and runs down the sides
			c.draw_polyline(_half(top, 22.0, 6.5, false), Color(1, 1, 1, 0.5 + 0.4 * sin(s.t * 0.45)), 2.0)
			for k in 2:
				var x := -15.0 + 30.0 * k
				var run := 8.0 + 10.0 * fposmod(s.t * 0.04 + k * 0.5, 1.0)
				c.draw_line(top + Vector2(x, 6), top + Vector2(x * 0.92, 6 + run), Kit.INK, 4.5)
				c.draw_line(top + Vector2(x, 6), top + Vector2(x * 0.92, 6 + run), WATER, 2.5)
	c.draw_polyline(_half(top, 25.0, 8.0, true), col.lightened(0.4), 2.5)
	var hand: float = b.hand
	var ear_l := top + Vector2(-25, 7)
	var ear_r := top + Vector2(25, 7)
	var apex := top + Vector2(hand * 24.0 + 6.0, -16.0 * cos(hand * 0.8) - 2.0)
	var wire := PackedVector2Array()
	for i in 9:
		var u := i / 8.0
		wire.append(ear_l.lerp(apex, u).lerp(apex.lerp(ear_r, u), u))
	c.draw_polyline(wire, Kit.INK, 4.5)
	c.draw_polyline(wire, Color("dde2ea"), 2.0)
	for e in [ear_l, ear_r]:
		c.draw_circle(e, 4.0, Kit.INK)
		c.draw_circle(e, 2.4, col.lightened(0.3))
	if b.hit > 3:
		c.draw_colored_polygon(body, Color(1, 1, 1, 0.75))
	c.draw_set_transform(Vector2.ZERO)

func _person(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.heroes[i]
	Hero.draw(c, h, s.t)
	var wet: int = s.wet[i]
	if wet > 0:   # a drop on the head: water runs off it
		var head := Vector2(float(h.x) + h.dir * 9.0, float(h.y) - float(h.z) - 168.0)
		for k in 3:
			var u := fposmod(float(70 - wet) / 22.0 + k * 0.33, 1.0)
			var at := head + Vector2((k - 1) * 14.0 + sin(s.t * 0.9) * 3.0, 8.0 + u * 40.0)
			c.draw_circle(at, 3.6, Kit.INK)
			c.draw_circle(at, 2.4, WATER)

func _fx(c: CanvasItem, f: Dictionary) -> void:
	var t: float = f.t
	var at := Vector2(f.x, float(f.y) - float(f.z))
	match f.k:
		"bang":
			Kit.burst(c, at, t, 34.0, Color("e8f4ff"), f.n)
		"snap":   # what is left on the ceiling springs back
			if t < 12.0:
				var r := 4.0 * (1.0 - t / 12.0) * (1.0 + 0.5 * sin(t * 1.6))
				c.draw_circle(Vector2(f.x, float(f.y) + 2.0 + r * 0.5), r + 1.5, Kit.INK)
				c.draw_circle(Vector2(f.x, float(f.y) + 2.0 + r * 0.5), r, WATER)
		"plink":   # a ring on the water and a little jet that jumps up
			if t < 16.0:
				var u := Kit.ease_out(t / 16.0)
				c.draw_polyline(_ellipse(at, 4.0 + 16.0 * u, 1.5 + 4.5 * u), Color(1, 1, 1, 0.8 * (1.0 - u)), 2.0)
				if t < 13.0 and f.n != 1:
					var high := 20.0 * Kit.swell(t / 13.0)
					c.draw_line(at, at - Vector2(0, high), Kit.INK, 5.0)
					c.draw_line(at, at - Vector2(0, high), WATER, 2.5)
					c.draw_circle(at - Vector2(0, high + 3.0), 3.5, Kit.INK)
					c.draw_circle(at - Vector2(0, high + 3.0), 2.3, WATER.lightened(0.3))
		"crown":   # the drop breaks: a crown of little drops and a ring on the boards
			if t < 20.0:
				var u := Kit.ease_out(t / 20.0)
				c.draw_set_transform(Vector2(f.x, f.y), 0.0, Vector2(1, 0.3))
				c.draw_arc(Vector2.ZERO, 6.0 + 22.0 * u, 0.0, TAU, 18, Color(0.9, 0.96, 1.0, 0.7 * (1.0 - u)), 3.0)
				c.draw_set_transform(Vector2.ZERO)
				for i in 7:
					var a := TAU * i / 7.0 + Kit.noise(f.n + i)
					var p := at + Vector2(cos(a) * 20.0 * u, sin(a) * 6.0 * u - 16.0 * Kit.swell(u))
					c.draw_circle(p, 2.8 * (1.0 - u) + 1.0, Kit.INK)
					c.draw_circle(p, 1.8 * (1.0 - u) + 0.6, WATER)
		"note":   # each drop caught sends up its note, higher for a higher note
			if t < 44.0:
				var n: int = f.n
				var p := at + Vector2(sin(t * 0.18 + n) * 7.0, -64.0 - n * 5.0 - 42.0 * Kit.ease_out(t / 44.0))
				var col: Color = NOTE_COL[n]
				col.a = 1.0 - Kit.span(t, 28, 44)
				var ink := Color(Kit.INK, col.a)
				var flag := PackedVector2Array([p + Vector2(5.5, -23), p + Vector2(13, -17), p + Vector2(12, -10)])
				c.draw_line(p + Vector2(5.5, -1), p + Vector2(5.5, -24), ink, 5.0)
				c.draw_polyline(flag, ink, 4.5)
				c.draw_colored_polygon(_ellipse(p, 8.5, 6.8, -0.4, 10), ink)
				c.draw_colored_polygon(_ellipse(p, 6.5, 4.8, -0.4, 10), col)
				c.draw_line(p + Vector2(5.5, -1), p + Vector2(5.5, -23), col, 2.0)
				c.draw_polyline(flag, col, 2.0)

## Outside the roof, at both sides, the rain is close and heavy and jumps on the stones.
func _side_rain(c: CanvasItem, rain: float) -> void:
	if rain < 0.02:
		return
	var pts := PackedVector2Array()
	for i in 44:
		var left := i % 2 == 0
		var x := Kit.noise(i * 31 + 7) * 92.0 + (0.0 if left else 868.0)
		var y := fposmod(Kit.noise(i * 17) * 580.0 + s.t * 15.0, 580.0) - 30.0
		pts.append(Vector2(x, y))
		pts.append(Vector2(x - 4.0, y + 26.0))
	var hops := PackedVector2Array()
	for i in 24:
		var left := i % 2 == 0
		var clock: float = s.t + Kit.noise(i * 5 + 3) * 30.0
		var phase := fposmod(clock, 30.0)
		if phase < 8.0:
			var at := Vector2(Kit.noise(i * 11 + int(clock / 30.0)) * 90.0 + (0.0 if left else 870.0), 380.0 + Kit.noise(i * 23) * 155.0)
			var w := 2.0 + phase
			hops.append(at)
			hops.append(at + Vector2(-w * 0.7, -w))
			hops.append(at)
			hops.append(at + Vector2(w * 0.7, -w))
	c.draw_multiline(pts, Color(0.86, 0.9, 1.0, 0.5 * rain), 2.0)
	if hops.size() > 0:
		c.draw_multiline(hops, Color(0.9, 0.95, 1.0, 0.55 * rain), 1.5)

## In front of everything: the front pillars of cast iron with their scrolls, the front eave and its lace.
func _front(c: CanvasItem, jolt: Vector2) -> void:
	var o := jolt * 0.6
	for x in [98.0, 862.0]:
		var inward := 1.0 if x < 480.0 else -1.0
		for k in 2:   # iron scrolls between the pillar and the eave
			var start := Vector2(x, 70.0 + k * 22.0) + o
			var arc := PackedVector2Array()
			for i in 9:
				var u := i / 8.0
				arc.append(start + Vector2(inward * (52.0 - k * 14.0) * sin(u * PI * 0.5), -(58.0 - k * 22.0) * u + 10.0 * sin(u * PI)))
			c.draw_polyline(arc, Kit.INK, 7.0)
			c.draw_polyline(arc, IRON.lightened(0.15), 3.0)
		Kit.box(c, Rect2(x - 8 + o.x, 8 + o.y, 16, BOARD_FRONT - 8), IRON, 3.0)
		c.draw_line(Vector2(x - 3, 12) + o, Vector2(x - 3, BOARD_FRONT - 6) + o, IRON.lightened(0.35), 3.0)
		Kit.box(c, Rect2(x - 14 + o.x, 18 + o.y, 28, 12), IRON.lightened(0.1), 3.0)
		Kit.box(c, Rect2(x - 15 + o.x, BOARD_FRONT - 20 + o.y, 30, 22), IRON.lightened(0.1), 3.0)
		c.draw_line(Vector2(x - 2, 0) + o, Vector2(x - 2, BOARD_FRONT) + o, Color(0.8, 0.9, 1.0, 0.18), 2.0)   # a thread of rain water down it
	Kit.box(c, Rect2(60 + o.x, -6 + o.y, 840, 18), Color("5a3a2e"), 3.0)
	c.draw_line(Vector2(62, 9) + o, Vector2(898, 9) + o, Color("7a5240"), 2.0)
	for i in 17:
		_lace(c, Vector2(110.0 + i * 46.5, 12.0) + o, 1.05)

func make_sounds() -> Dictionary:
	var out := {}
	for i in FREQ.size():
		var f: float = FREQ[i]
		# a drop into a tin of water: a quick upward bloop, then the note rings, with a thin metal overtone
		out["n%d" % i] = Synth.mix([Synth.tone(f * 0.62, f, 0.045, 0.3), Synth.after(Synth.tone(f, f, 0.04, 0.0), Synth.tone(f, f * 0.996, 0.55, 0.42), 0.035),
			Synth.tone(f * 2.0, f * 2.0, 0.22, 0.07, "triangle"), Synth.tone(f * 3.01, f * 3.0, 0.12, 0.04)])
	out["drip"] = Synth.tone(1500, 2400, 0.03, 0.12)
	out["splat"] = Synth.mix([Synth.hiss(0.12, 0.3, 0.35), Synth.tone(320, 110, 0.08, 0.2)])
	out["plip"] = Synth.mix([Synth.tone(900, 480, 0.07, 0.25), Synth.hiss(0.08, 0.2, 0.3)])
	out["kick"] = Synth.mix([Synth.tone(520, 470, 0.4, 0.3, "triangle"), Synth.tone(1310, 1285, 0.3, 0.13), Synth.tone(1870, 1840, 0.18, 0.06), Synth.hiss(0.06, 0.4, 0.1)])
	out["clank"] = Synth.mix([Synth.tone(700, 680, 0.2, 0.2, "triangle"), Synth.tone(1640, 1620, 0.12, 0.06)])
	out["scrape"] = Synth.hiss(0.12, 0.1, 0.15)
	out["slosh"] = Synth.mix([Synth.hiss(0.4, 0.35, 0.82), Synth.tone(210, 90, 0.25, 0.14)])
	out["empty"] = Synth.mix([Synth.hiss(0.7, 0.45, 0.65), Synth.after(Synth.hiss(0.1, 0.0, 0.5), Synth.hiss(0.35, 0.3, 0.4), 0.25), Synth.tone(160, 70, 0.4, 0.12)])
	out["thunder"] = Synth.mix([Synth.hiss(2.4, 0.55, 0.97), Synth.after(Synth.hiss(0.2, 0.0, 0.9), Synth.hiss(1.6, 0.5, 0.94), 0.3), Synth.tone(56, 36, 1.8, 0.35)])
	out["crack"] = Synth.mix([Synth.hiss(0.3, 0.7, 0.05), Synth.tone(90, 40, 0.5, 0.4)])
	out["creak"] = Synth.tone(95, 72, 0.35, 0.12, "saw")
	var gap := Synth.tone(1, 1, 0.01, 0.0)
	out["phrase"] = Synth.mix([Synth.tone(523.25, 523.25, 0.8, 0.2, "triangle"), Synth.after(gap, Synth.tone(659.25, 659.25, 0.75, 0.18, "triangle"), 0.06),
		Synth.after(gap, Synth.tone(783.99, 783.99, 0.7, 0.16, "triangle"), 0.12), Synth.after(gap, Synth.tone(1046.5, 1046.5, 0.7, 0.14), 0.18)])
	var fan := Synth.tone(523.25, 523.25, 0.3, 0.3, "triangle")
	fan = Synth.after(fan, Synth.tone(659.25, 659.25, 0.3, 0.3, "triangle"), 0.14)
	fan = Synth.after(fan, Synth.tone(783.99, 783.99, 0.3, 0.3, "triangle"), 0.28)
	fan = Synth.after(fan, Synth.mix([Synth.tone(1046.5, 1046.5, 1.2, 0.3, "triangle"), Synth.tone(659.25, 659.25, 1.2, 0.15), Synth.tone(523.25, 523.25, 1.2, 0.15)]), 0.42)
	out["bravo"] = Synth.mix([fan, Synth.after(gap, Synth.hiss(1.4, 0.18, 0.2), 0.4)])
	return out
