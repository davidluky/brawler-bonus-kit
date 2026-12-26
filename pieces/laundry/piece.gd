extends "res://kit/piece.gd"
## RUNAWAY LAUNDRY: a gust takes the washing of the whole hill across the street. Catch it in the basket on your head.
## Storyboard
##  0-1 s    Two clotheslines hang across the street, full of colour; an enormous pair of trousers swings in the middle.
##           Each fighter carries an empty wicker basket on a cloth ring on the head. A light breeze rocks the washing.
##  0.7 s    First warning: the palm on the upwind side starts to thrash, wind streaks and pink petals come in, the clothes on
##           the lines fill with air. 2 s: the front crosses the street and tears off a pair of socks; more pieces come
##           sailing in from the rest of the hill. Cloth flaps, bellies out, falls slowly with a shadow under it.
##  Catch    Walk under a piece: everything holds 2 ticks, it flashes white, then folds itself in two and lands in the basket
##           with a squash. The pile wobbles. Every start, stop and gust makes it lean; a tall pile leans more; too far and
##           it falls on the street (the points stay, the pile starts again).
##  Sheets   A big sheet must be grabbed: press punch to reach up, or jump into it. Whoever stays under it without reaching
##           becomes a walking ghost: blind, stumbling, no catching, until the sheet is shaken off (mash a button).
##  Socks    Two socks of the same colour make a pair: they roll into a ball in the pile, PAIR!
##  8, 14 s  Second gust from the other side, then a third: more pieces, faster, sheets. Three steps harder.
##  20.5 s   The last gust, the strongest: everything left on the lines goes, and last the enormous trousers, legs blown up
##           like balloons, sail slowly over the street. Reach for them: 1000.
##  26 s     Bell. The wind dies, everybody cheers, and the pile on each head is counted from the bottom up, 100 a piece.
const PLAY := 26 * 60
const ENDING := 168
const LINE_Y := 362.0
const POLE_TOP := 262.0
const POLES := [34.0, 480.0, 926.0]
const FRONT_SPEED := 15.0
const BONUS := 100
const PAIR := 250
const LEAN_FALL := 0.5
## kind: w, h (cloth size), points, fall (slowest fall speed), drag (how fast it takes the wind), fw, th (folded on the pile)
const KINDS := {
	"shirt": {"w": 50.0, "h": 48.0, "pts": 100, "fall": 0.8, "drag": 0.032, "fw": 50.0, "th": 10.0},
	"sock": {"w": 15.0, "h": 36.0, "pts": 50, "fall": 1.2, "drag": 0.045, "fw": 26.0, "th": 8.0},
	"towel": {"w": 50.0, "h": 62.0, "pts": 100, "fall": 0.9, "drag": 0.03, "fw": 48.0, "th": 11.0},
	"shorts": {"w": 44.0, "h": 36.0, "pts": 100, "fall": 0.95, "drag": 0.035, "fw": 42.0, "th": 9.0},
	"sheet": {"w": 124.0, "h": 92.0, "pts": 200, "fall": 0.55, "drag": 0.026, "fw": 66.0, "th": 13.0},
	"pants": {"w": 128.0, "h": 166.0, "pts": 1000, "fall": 0.42, "drag": 0.016, "fw": 92.0, "th": 18.0},
}
## warns 80 ticks before "at"; the front then crosses the street at FRONT_SPEED
const GUSTS := [
	{"at": 58, "dir": 1, "pow": 3.0, "come": ["shirt", "shorts", "shirt"]},
	{"at": 465, "dir": -1, "pow": 3.8, "come": ["shirt", "sock", "towel", "sheet", "shorts", "shirt"]},
	{"at": 825, "dir": 1, "pow": 4.6, "come": ["shirt", "sock", "sheet", "towel", "shorts", "shirt", "sheet", "shirt"]},
	{"at": 1185, "dir": -1, "pow": 5.4, "come": ["shirt", "sock", "sheet", "shirt", "towel", "shorts", "shorts", "shirt", "sock", "shirt"]},
]
## the washing on the lines: kind, x, which gust takes it, sock mate
const HUNG := [["towel", 84.0, 2, 0], ["sock", 128.0, 0, 1], ["sock", 150.0, 0, 1], ["sheet", 236.0, 2, 0], ["shirt", 338.0, 3, 0],
	["shorts", 395.0, 2, 0], ["shirt", 446.0, 3, 0], ["shirt", 528.0, 1, 0], ["sock", 573.0, 3, 2], ["sock", 593.0, 3, 2],
	["pants", 712.0, 3, 0], ["towel", 822.0, 1, 0], ["shirt", 880.0, 1, 0]]
## Rio: bougainvillea pink, tram yellow, sea blue, leaf green, terracotta, white, sky, purple
const CLOTH := [Color("ff5c9d"), Color("ffd23f"), Color("3c8ee6"), Color("37b56a"), Color("ff7a3a"), Color("f5f0e6"), Color("8fdcf0"), Color("b453d6")]
const SHEETS := [Color("fbf7ee"), Color("e2f1ff"), Color("fff0f5")]
const DENIM := Color("4a74c9")
const WICKER := Color("d8a65a")
const WOOD := Color("8a5532")
const LEAF := Color("3f8f3a")
const LEAF_DARK := Color("1f4f2e")
const LEAF_LIT := Color("a5d65a")
const GOLD := Color("ffe36b")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Runaway laundry", "city": "rio", "seconds": 29}

func start() -> void:
	s.hang = []
	s.air = []
	s.fold = []
	s.floor = []
	s.pops = []
	s.hold = 0
	s.shake = 0
	s.queue = []
	s.mates = 10
	s.pile = []
	s.ghost = [0, 0]
	s.cover = [{}, {}]   # the sheet (or the trousers) over the head of a ghost
	s.drift = [0, 0]
	s.reach = [0, 0]
	s.last = [0, 0]
	s.px = [0.0, 0.0]
	s.pvx = [0.0, 0.0]
	s.cheered = false
	s.bonus = [0, 0]
	for k in HUNG:
		var d := _piece(k[0])
		d.x = k[1]
		d.gust = k[2]
		d.mate = k[3]
		d.delay = rand_int(0, 26) if k[0] != "pants" else 140
		if k[0] == "sock":
			d.c = 0 if k[3] == 1 else 1
		s.hang.append(d)
	for g in GUSTS.size():
		var gust: Dictionary = GUSTS[g]
		var at: int = gust.at + 6
		for kind in gust.come:
			var list: Array = [kind] if kind != "sock" else ["sock", "sock"]
			s.mates += 1
			var sock_c := rand_int(2, CLOTH.size() - 1)
			for one in list:
				var d := _piece(one)
				d.spawn = at
				d.dir = gust.dir
				d.z = rand_float(205, 300) if g > 0 else rand_float(150, 195)
				d.ty = rand_float(372, 478)
				d.y = d.ty
				if one == "sock":
					d.mate = s.mates
					d.c = sock_c
					at += rand_int(5, 9)
				else:
					at += rand_int(10, 22)
				s.queue.append(d)
	s.rung = false
	s.gusts = 0        # how many gusts have been heard
	s.lead = rand_int(0, 1)
	if s.players == 1:
		s.heroes[0].x = 480.0
	for i in s.players:
		s.pile.append({"items": [], "lean": 0.0, "v": 0.0})
		s.px[i] = s.heroes[i].x

func _piece(kind: String) -> Dictionary:
	var k: Dictionary = KINDS[kind]
	var c := rand_int(0, CLOTH.size() - 1)
	if kind == "sheet":
		c = rand_int(0, SHEETS.size() - 1)
	return {"k": kind, "x": 0.0, "y": LINE_Y, "z": 0.0, "vx": 0.0, "vz": 0.0, "ty": rand_float(380, 470), "a": 0.0,
		"ph": rand_float(0, 6), "c": c, "pat": rand_int(0, 2), "n": rand_int(0, 9999), "mate": 0, "gust": 0, "delay": 0,
		"skip": -1, "fl": 0, "wait": 0, "hem": rand_int(0, CLOTH.size() - 1), "w": k.w, "h": k.h}

# ---------------------------------------------------------------- the wind

## For gust g at x, now: x of 0 means the wind has not come, 1 the full gust. y is the warning (shown, not felt).
func _gust(g: int, x: float, t: int) -> Vector2:
	var gust: Dictionary = GUSTS[g]
	var dist: float = x + 40.0 if gust.dir > 0 else 1000.0 - x
	var lt: float = t - gust.at - dist / FRONT_SPEED
	if lt < -80.0 or lt > 340.0:
		return Vector2.ZERO
	if lt < 0.0:
		return Vector2(0.0, Kit.ease_in(Kit.span(lt, -80.0, 0.0)))
	var on := Kit.ease_out(Kit.span(lt, 0.0, 22.0)) * (1.0 - Kit.ease_io(Kit.span(lt, 190.0, 340.0)))
	return Vector2(maxf(on, 0.001), 1.0 - Kit.span(lt, 0.0, 30.0))

## the wind pushing at x, in px per tick, signed
func _wind(x: float, t: int) -> float:
	var w := 0.35
	for g in GUSTS.size():
		var gust: Dictionary = GUSTS[g]
		if t >= gust.at - 200:
			w = 0.35 * gust.dir
	for g in GUSTS.size():
		var v := _gust(g, x, t)
		w += v.x * GUSTS[g].pow * GUSTS[g].dir
	if t > PLAY:
		w *= 1.0 - Kit.span(t, PLAY, PLAY + 60)
	return w

## how much things shake at x: the warning comes first, the gust after
func _stir(x: float, t: int) -> float:
	var most := 0.0
	for g in GUSTS.size():
		var v := _gust(g, x, t)
		most = maxf(most, maxf(v.x, v.y * 0.55) * GUSTS[g].pow / 5.4)
	return most

func _line_z(x: float) -> float:
	var a: float = POLES[0] if x < POLES[1] else POLES[1]
	var b: float = POLES[1] if x < POLES[1] else POLES[2]
	var u := (x - a) / (b - a)
	return POLE_TOP - 36.0 * 4.0 * u * (1.0 - u)

# ---------------------------------------------------------------- one tick

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	s.shake = maxi(s.shake - 1, 0)
	if s.hold > 0:
		s.hold -= 1
		return
	if s.gusts < GUSTS.size() and s.t >= maxi(GUSTS[s.gusts].at - 80, 1):
		s.gusts += 1
		play("whoosh")
	var bell: bool = s.t >= PLAY and not s.rung   # never "==": the freeze of a catch can skip a tick
	if bell:
		s.rung = true
		play("bell")
		for i in s.players:
			if s.ghost[i] > 0:
				s.ghost[i] = 1
	for i in s.players:
		_person(i, inputs[i] if s.t < PLAY else 0)
		if bell:
			Hero.cheer(s.heroes[i])
	_release()
	_fly()
	_catch()
	_folding()
	_floor_tick()
	for i in s.players:
		_balance(i)
	if s.t >= PLAY:
		_count()

func _person(i: int, inp: int) -> void:
	var h: Dictionary = s.heroes[i]
	var pressed: int = inp & ~int(s.last[i])
	s.last[i] = inp
	var walk := inp & (Kit.LEFT | Kit.RIGHT | Kit.UP | Kit.DOWN | Kit.JUMP)
	if s.ghost[i] > 0:   # blind under a sheet: stumbles, cannot jump, shakes it off by mashing
		s.ghost[i] -= 1
		if pressed & (Kit.PUNCH | Kit.KICK | Kit.JUMP):
			s.ghost[i] = maxi(s.ghost[i] - 12, 0)
			play("flap")
		if s.t % 22 == 0:
			s.drift[i] = rand_int(-1, 1)
		walk &= ~Kit.JUMP
		if h.st in ["idle", "walk"]:
			h.x = clampf(h.x + s.drift[i] * 1.5, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
		Hero.step(h, walk)
		if s.ghost[i] == 0:
			_unghost(i)
		return
	if s.reach[i] > 0:
		s.reach[i] -= 1
		Hero.step(h, 0)
		if s.reach[i] == 0 and s.t < PLAY:
			if inp & (Kit.PUNCH | Kit.KICK):
				s.reach[i] = 16
			elif h.st == "cheer":
				h.st = "idle"
				h.t = 0
		return
	if inp & (Kit.PUNCH | Kit.KICK) and h.st in ["idle", "walk"] and s.t < PLAY:
		s.reach[i] = 16
		h.st = "cheer"
		h.t = 0
		return
	Hero.step(h, walk)
	if h.st == "jump" and h.t == Hero.JUMP_TICKS - 1:   # landing shakes the pile
		var pile: Dictionary = s.pile[i]
		pile.v += rand_float(-1.0, 1.0) * 0.003 * _height(i) / 10.0

func _unghost(i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var d: Dictionary = s.cover[i]
	s.cover[i] = {}
	d.x = h.x
	d.y = h.y
	d.ty = h.y
	d.z = 200.0 + _height(i)
	d.vz = 3.2
	d.vx = rand_float(-2.5, 2.5)
	d.skip = i
	d.fl = 40
	d.wait = 0
	s.air.append(d)
	play("flap")

func _release() -> void:
	var keep := []
	for d in s.hang:
		var gust: Dictionary = GUSTS[d.gust]
		var dist: float = d.x + 40.0 if gust.dir > 0 else 1000.0 - d.x
		if s.t - gust.at - dist / FRONT_SPEED >= d.delay:
			var k: Dictionary = KINDS[d.k]
			d.z = _line_z(d.x) - k.h * 0.5
			d.y = LINE_Y + 4.0
			d.vz = 3.0 if d.k != "pants" else 3.4
			d.wait = 40 if d.k != "pants" else 60
			d.vx = GUSTS[d.gust].dir * 1.0
			d.a = -GUSTS[d.gust].dir * 0.2
			d.ty = rand_float(382, 470) if d.k != "pants" else 430.0
			s.air.append(d)
			play("flap")
		else:
			keep.append(d)
	s.hang = keep
	while not s.queue.is_empty() and s.queue[0].spawn <= s.t:
		var d: Dictionary = s.queue.pop_front()
		d.x = -40.0 if d.dir > 0 else 1000.0
		d.vx = d.dir * (3.0 if d.spawn > 200 else 4.2)
		d.vz = rand_float(-0.2, 0.6)
		d.wait = 0
		s.air.append(d)

func _fly() -> void:
	var keep := []
	for d in s.air:
		var k: Dictionary = KINDS[d.k]
		var w := _wind(d.x, s.t)
		d.vx += (w - d.vx) * k.drag + sin(d.ph * 0.5) * 0.04
		# cloth falls like cloth: slow, and the wind fills it and lifts it now and then
		d.vz += (-k.fall - d.vz) * 0.05 + absf(w) * (0.011 * sin(d.ph * 0.29 + d.n) + (0.005 if d.k != "pants" else 0.0))
		d.wait = maxi(d.wait - 1, 0)
		if d.k == "pants":
			d.vz += 0.004 * sin(d.ph * 0.17)
			d.vx = clampf(d.vx, -1.7, 1.7)
		d.x += d.vx
		d.z += d.vz
		d.y += (d.ty - d.y) * 0.025
		d.ph += 0.16 + absf(d.vx) * 0.035
		d.a += (clampf(d.vx * 0.12, -0.8, 0.8) + 0.25 * sin(d.ph * 0.21 + d.n) - d.a) * 0.05
		d.fl = maxi(d.fl - 1, 0)
		if d.fl == 0:
			d.skip = -1
		if d.z <= k.h * 0.3:
			_to_floor(d, true)
			continue
		if d.x < -170.0 or d.x > 1130.0:
			continue
		keep.append(d)
	s.air = keep

func _to_floor(d: Dictionary, crumple: bool) -> void:
	s.floor.append({"k": d.k, "x": d.x, "y": d.y, "z": 0.0 if crumple else d.z, "vx": d.vx * 0.3 if crumple else d.vx,
		"vz": 0.0 if crumple else d.vz, "a": d.a, "va": 0.0 if crumple else rand_float(-0.25, 0.25), "c": d.c, "pat": d.pat,
		"n": d.n, "t": 0, "hem": d.hem, "pair": d.get("pair", false)})
	if crumple:
		play("land")
	while s.floor.size() > 26:
		s.floor.pop_front()

## How high the pile on the head is, px
func _height(i: int) -> float:
	var sum := 0.0
	for it in s.pile[i].items:
		sum += KINDS[it.k].th
	return sum

func _catch() -> void:
	if s.t >= PLAY:
		return
	var keep := []
	for d in s.air:
		var k: Dictionary = KINDS[d.k]
		var near := -1       # the nearest one takes it
		var gap := 0.0
		var tie := false
		var grabs := [false, false]
		for i in s.players:
			if s.ghost[i] > 0 or d.skip == i or d.wait > 0:
				continue
			var h: Dictionary = s.heroes[i]
			var top: float = maxf(205.0, 196.0 + _height(i) + 14.0)
			var grab: bool = s.reach[i] > 0 or h.st == "jump"
			if grab:
				top += 52.0
			if absf(d.y - h.y) > 22.0 or absf(d.x - h.x) > 28.0 + k.w * 0.25:
				continue
			if d.z < h.z + 85.0 or d.z > h.z + top:
				continue
			grabs[i] = grab
			var far := Vector2(d.x - h.x, d.y - h.y).length()
			if near >= 0 and absf(far - gap) < 0.5:
				tie = true
			elif near < 0 or far < gap:
				near = i
				gap = far
		if near < 0:
			keep.append(d)
			continue
		if tie:
			near = s.lead
			s.lead = 1 - near
		if (d.k == "sheet" or d.k == "pants") and not grabs[near]:
			_drape(near, d)
		else:
			_take(near, d)
	s.air = keep

func _drape(i: int, d: Dictionary) -> void:
	s.ghost[i] = 150
	s.cover[i] = d
	s.reach[i] = 0
	s.hold = 3
	s.shake = 5
	play("ghost")
	var h: Dictionary = s.heroes[i]
	if h.st == "cheer":
		h.st = "idle"
		h.t = 0
	s.pops.append({"x": h.x, "y": h.y - 230.0 - _height(i), "t": 0, "txt": "?!", "big": false})

func _take(i: int, d: Dictionary) -> void:
	var k: Dictionary = KINDS[d.k]
	var points: int = k.pts
	s.score[i] += points
	var to := -1
	if d.k == "sock":
		var items: Array = s.pile[i].items
		for j in items.size():
			if items[j].k == "sock" and not items[j].pair and items[j].mate == d.mate:
				to = j
				break
	d.who = i
	d.t = 0
	d.to = to
	d.x0 = d.x
	d.z0 = d.z
	s.fold.append(d)
	s.hold = 2 if d.k != "pants" else 6
	if d.k == "pants":
		s.shake = 10
		play("pants")
	else:
		play("catch" if d.k != "sheet" else "flump")
	s.pops.append({"x": d.x, "y": d.y - d.z - 30.0, "t": 0, "txt": str(points), "big": d.k == "pants"})

func _folding() -> void:
	var keep := []
	for f in s.fold:
		f.t += 1
		if f.t < 16:
			keep.append(f)
			continue
		var i: int = f.who
		var pile: Dictionary = s.pile[i]
		var items: Array = pile.items
		var to := -1
		if f.k == "sock":      # its mate may have landed while this one was still in the air
			for j in items.size():
				if items[j].k == "sock" and items[j].mate == f.mate and not items[j].pair:
					to = j
					break
		var it := {"k": f.k, "c": f.c, "pat": f.pat, "n": f.n, "mate": f.mate, "hem": f.hem, "pair": false, "sq": 0.4, "fl": 0}
		if to >= 0:
			items[to].pair = true
			items[to].sq = 0.6
			items[to].fl = 6
			s.score[i] += PAIR
			play("pair")
			var h: Dictionary = s.heroes[i]
			s.pops.append({"x": h.x, "y": h.y - 250.0 - _height(i), "t": 0, "txt": "PAIR!", "big": true})
		else:
			items.append(it)
		pile.v += f.vx * (0.004 if f.k != "sheet" else 0.007)
		play("plop")
	s.fold = keep

func _balance(i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var vx: float = h.x - s.px[i]
	var acc: float = vx - s.pvx[i]
	s.px[i] = h.x
	s.pvx[i] = vx
	var pile: Dictionary = s.pile[i]
	for it in pile.items:
		it.sq *= 0.82
		it.fl = maxi(it.fl - 1, 0)
	if pile.items.is_empty():
		pile.lean *= 0.8
		pile.v = 0.0
		return
	var tall := _height(i) / 10.0
	if s.t >= PLAY:   # the cheer: the pile settles and stays
		pile.v += -pile.lean * 0.03 - pile.v * 0.12
		pile.lean += pile.v
		return
	pile.v += -acc * 0.0105
	pile.v += pile.lean * (0.0007 * tall - 0.024) - pile.v * 0.07
	pile.v += _wind(h.x, s.t) * 0.00005 * tall
	if h.st == "walk":
		pile.v += sin(h.t * 0.48) * 0.0005 * tall
	pile.lean += pile.v
	if absf(pile.lean) > LEAN_FALL:
		_topple(i)

func _topple(i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var pile: Dictionary = s.pile[i]
	var side := signf(pile.lean)
	var z := 196.0
	for it in pile.items:
		var th: float = KINDS[it.k].th
		z += th
		s.floor.append({"k": it.k, "x": h.x + side * (z - 196.0) * 0.4, "y": h.y + rand_float(-8, 8), "z": z, "vx": side * rand_float(1.5, 4.0) + rand_float(-0.8, 0.8),
			"vz": rand_float(0.5, 3.5), "a": side * 0.3, "va": side * rand_float(0.05, 0.25), "c": it.c, "pat": it.pat, "n": it.n, "t": 0,
			"hem": it.hem, "pair": it.pair})
	while s.floor.size() > 26:
		s.floor.pop_front()
	pile.items = []
	pile.lean = 0.0
	pile.v = 0.0
	s.shake = 6
	play("topple")
	s.pops.append({"x": h.x + side * 40.0, "y": h.y - 250.0, "t": 0, "txt": "OOPS!", "big": false})

func _floor_tick() -> void:
	for f in s.floor:
		if f.z > 0.0:
			f.vz -= 0.32
			f.x += f.vx
			f.z += f.vz
			f.a += f.va
			if f.z <= 0.0:
				f.z = 0.0
				f.t = 0
				play("land")
		else:
			f.t += 1
			f.x += f.vx
			f.vx *= 0.85
	s.floor = s.floor.filter(func(f): return f.t < 300 or f.z > 0.0)

func _count() -> void:
	var k: int = (s.t - PLAY - 24) / 6
	if k < 0 or (s.t - PLAY - 24) % 6 != 0:
		return
	var any := false
	for i in s.players:
		var items: Array = s.pile[i].items
		if k < items.size():
			any = true
			items[k].fl = 8
			items[k].sq = 0.3
			var points: int = BONUS * (2 if items[k].pair else 1)
			s.score[i] += points
			s.bonus[i] += points
			var z := 0.0
			for q in k + 1:
				z += KINDS[items[q].k].th
			var h: Dictionary = s.heroes[i]
			s.pops = s.pops.filter(func(p): return p.get("pile", -1) != i)
			s.pops.append({"x": h.x + 86.0 * (1.0 if h.x < 480.0 else -1.0), "y": h.y - 200.0 - z, "t": 8, "txt": str(s.bonus[i]),
				"big": k == items.size() - 1, "pile": i})
	if any:
		play("count")
	elif not s.cheered:
		s.cheered = true
		play("cheer")

func finished() -> bool:
	return s.t >= PLAY + ENDING

# ---------------------------------------------------------------- the automatic player

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	if s.t >= PLAY:
		return 0
	if s.ghost[p] > 0:
		return Kit.PUNCH if s.t % 8 < 4 else 0
	var pile: Dictionary = s.pile[p]
	var tall := _height(p)
	var best := {}
	var best_v := 0.0
	var aim := Vector2.ZERO
	for d in s.air:
		if d.skip == p:
			continue
		var k: Dictionary = KINDS[d.k]
		var zc := 150.0 if d.k != "sheet" and d.k != "pants" else 215.0
		var t := clampf((d.z - zc) / maxf(-d.vz, 0.35), 0.0, 260.0)
		var px: float = d.x + d.vx * t * 0.8
		if px < 40.0 or px > 920.0 or d.z < 60.0:
			continue
		var need := absf(px - h.x) / 3.5
		if need > t + 25.0:
			continue
		var v: float = float(k.pts) / (40.0 + need)
		if s.players > 1 and (px > 540.0 if p == 0 else px < 420.0):
			continue
		if v > best_v:
			best_v = v
			best = d
			aim = Vector2(px, d.ty)
	if best.is_empty():
		if s.players > 1:
			var home := 290.0 if p == 0 else 670.0
			if absf(home - h.x) > 20.0:
				return Kit.RIGHT if home > h.x else Kit.LEFT
		return 0
	for d in s.air:
		if (d.k == "sheet" or d.k == "pants") and absf(d.x - h.x) < 66.0 and absf(d.y - h.y) < 34.0 and d.z < h.z + 260.0 and d.z > 100.0:
			if d.k == "pants" or d.n % 4 != 0 or d.wait > 0:   # now and then it forgets to reach: a walking ghost
				return Kit.PUNCH
	var out := 0
	var dx: float = aim.x - h.x
	var dy: float = aim.y - h.y
	if absf(dx) > 10.0:
		out |= Kit.RIGHT if dx > 0.0 else Kit.LEFT
	if absf(dy) > 7.0:
		out |= Kit.DOWN if dy > 0.0 else Kit.UP
	# a careful carrier: with a tall pile leaning one way, it does not start a run that pushes it further
	var moving: float = signf(s.pvx[p]) if absf(s.pvx[p]) > 0.5 else 0.0
	if tall > 40.0 and out & (Kit.LEFT | Kit.RIGHT):
		var go := 1.0 if out & Kit.RIGHT else -1.0
		if moving == 0.0 and absf(pile.lean) > 0.14 and signf(pile.lean) == -go:
			return out & (Kit.UP | Kit.DOWN)   # starting now would push it further
		if moving != 0.0 and absf(pile.lean) > 0.3 and signf(pile.lean) == -moving:
			return out & (Kit.UP | Kit.DOWN)   # stopping now pulls it back
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var jolt: Vector2 = Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * s.shake * 0.5
	c.draw_set_transform(jolt)
	_poles(c, false)
	_lines(c)
	for d in s.hang:
		_hanging(c, d, jolt)
	_poles(c, true)
	c.draw_set_transform(Vector2.ZERO)
	for f in s.floor:
		if f.z <= 0.0:
			_crumpled(c, f)
	for d in s.air:
		var k: Dictionary = KINDS[d.k]
		Kit.shadow(c, Vector2(d.x, d.y), k.w * 0.9, d.z)
	var order := []
	for d in s.air:
		order.append([d.y, 0, d])
	for f in s.floor:
		if f.z > 0.0:
			order.append([f.y, 1, f])
	for i in s.players:
		order.append([s.heroes[i].y, 2, i])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for one in order:
		if one[1] == 0:
			_flying(c, one[2])
		elif one[1] == 1:
			_tumbling(c, one[2])
		else:
			_carrier(c, one[2])
	for f in s.fold:
		_folding_draw(c, f)
	c.draw_set_transform(Vector2.ZERO)
	_streaks(c)
	_petals(c)
	_palm(c, 0)
	_palm(c, 1)
	_pops(c)
	if s.t >= PLAY:
		var u := Kit.overshoot(Kit.span(s.t, PLAY, PLAY + 16)) * (1.0 - Kit.ease_in(Kit.span(s.t, PLAY + 50, PLAY + 62)))
		if u > 0.01:
			c.draw_set_transform(Vector2(480, 96), 0.0, Vector2(u, u))
			Kit.text(c, "TIME!", Vector2(0, 0), 60, GOLD)
			c.draw_set_transform(Vector2.ZERO)
		_confetti(c)

## The cloth. Top edge at y = 0 (the pegs or the edge that leads), it hangs toward +y. f is its form: w, h, ph (phase),
## amp (how hard it flaps), puff (air inside), lean (the wind pushes the loose end sideways). Each part is a small grid:
## a wave runs down it, ripples run across it, and every cell is lit or shaded by its slope, so folds come and go.
func _cloth(c: CanvasItem, kind: String, f: Dictionary, col: Color, trim: Color, pat: int, white := false, alpha := 1.0) -> void:
	var w: float = f.w
	var hh: float = f.h
	var amp: float = f.amp
	var ph: float = f.ph
	var puff: float = f.puff
	var lean: float = f.lean
	var edge: float = f.edge
	var ink := Color(Kit.INK, alpha)
	var grids := []
	for part in _parts(kind):
		var x0: float = part[0] * w
		var x1: float = part[1] * w
		var y0: float = part[2] * hh
		var y1: float = part[3] * hh
		var nx: int = clampi(int((x1 - x0) / 21.0), 1 if x1 - x0 < 20.0 else 2, 5)
		var ny: int = clampi(int((y1 - y0) / 14.0), 2, 6)
		var grid := []
		for j in ny + 1:
			var y := lerpf(y0, y1, float(j) / ny)
			var u := clampf(y / hh, 0.0, 1.0)
			# the same as _bend, written out: this is the hot loop
			var widen := 1.0 + puff * 0.3 * sin(PI * u)
			var shift := amp * sin(ph - u * 3.4) * u + lean * hh * pow(u, 1.3)
			var lift := y * (1.0 - puff * 0.14 - 0.3 * absf(lean) * u)
			var loose := edge * (1.0 - u)
			var row := PackedVector2Array()
			row.resize(nx + 1)
			for i in nx + 1:
				var x := lerpf(x0, x1, float(i) / nx)
				var v := x / w
				row[i] = Vector2(x * widen + shift + amp * 0.25 * sin(ph * 1.7 + v * 5.0) * u, lift + amp * 0.7 * sin(ph * 1.2 + v * 6.5) * u
					+ loose * (amp * 0.5 * sin(ph * 1.1 + v * 5.0) - puff * 0.16 * hh * (1.0 - 4.0 * v * v)))
			grid.append(row)
		var outline := PackedVector2Array()
		outline.append_array(grid[0])
		for j in range(1, ny + 1):
			outline.append(grid[j][nx])
		for i in range(nx - 1, -1, -1):
			outline.append(grid[ny][i])
		for j in range(ny - 1, -1, -1):
			outline.append(grid[j][0])
		outline.append(grid[0][1])
		c.draw_polyline(outline, ink, 6.0)
		grids.append([grid, nx, ny, part])
	var none := PackedVector2Array()
	var snow := Color(1, 1, 0.95, alpha)
	for g in grids:
		var grid: Array = g[0]
		var nx: int = g[1]
		var ny: int = g[2]
		var part: Array = g[3]
		var light := []
		for j in ny + 1:
			var row: PackedVector2Array = grid[j]
			var nxt: PackedVector2Array = grid[mini(j + 1, ny)]
			var prv: PackedVector2Array = grid[maxi(j - 1, 0)]
			var shades := PackedFloat32Array()
			shades.resize(nx + 1)
			for i in nx + 1:
				var a: Vector2 = row[maxi(i - 1, 0)]
				var b: Vector2 = row[mini(i + 1, nx)]
				var across := (b.y - a.y) / maxf(absf(b.x - a.x), 2.0)
				var down := (nxt[i].x - prv[i].x) / maxf(absf(nxt[i].y - prv[i].y), 2.0)
				shades[i] = clampf(-across * 1.1 + down * 0.6 + puff * 0.3 * (0.5 - absf(float(i) / nx - 0.5) * 2.0) + 0.1, -1.0, 1.0)
			light.append(shades)
		for j in ny:
			var base := col
			if pat == 1 and part[4] and j % 2 == 1:
				base = trim
			elif not part[4] and pat != 1:
				base = col.darkened(0.06)
			var lit := base.lightened(0.2)
			var dim := base.darkened(0.3)
			lit.a = alpha
			dim.a = alpha
			base.a = alpha
			var top: PackedVector2Array = grid[j]
			var low: PackedVector2Array = grid[j + 1]
			var lt: PackedFloat32Array = light[j]
			var ll: PackedFloat32Array = light[j + 1]
			var tones := PackedColorArray()
			var lows := PackedColorArray()
			tones.resize(nx + 1)
			lows.resize(nx + 1)
			for i in nx + 1:
				if white:
					tones[i] = snow
					lows[i] = snow
				else:
					tones[i] = base.lerp(lit, lt[i]) if lt[i] > 0.0 else base.lerp(dim, -lt[i])
					lows[i] = base.lerp(lit, ll[i]) if ll[i] > 0.0 else base.lerp(dim, -ll[i])
			for i in nx:
				c.draw_primitive(PackedVector2Array([top[i], top[i + 1], low[i + 1], low[i]]), PackedColorArray([tones[i], tones[i + 1], lows[i + 1], lows[i]]), none)
		if not white:
			c.draw_polyline(grid[0], Color(col.lightened(0.45), alpha), 2.5)
	if white:
		return
	# the details that say what it is
	match kind:
		"shirt":
			c.draw_polyline(PackedVector2Array([_bend(-0.13 * w, 0.0, f), _bend(0.0, 0.18 * hh, f), _bend(0.13 * w, 0.0, f)]), ink, 4.0)
			if pat == 2:
				for q in 3:
					c.draw_circle(_bend(0.03 * w, (0.32 + 0.2 * q) * hh, f), 2.4, ink)
		"sock":
			c.draw_line(_bend(-0.5 * w, 0.12 * hh, f), _bend(0.5 * w, 0.12 * hh, f), Color(trim, alpha), 4.0)
			c.draw_circle(_bend(0.85 * w, 0.84 * hh, f), 4.0, Color(trim, alpha))
		"sheet":
			var hem := PackedVector2Array()
			for q in 9:
				hem.append(_bend((-0.5 + q / 8.0) * w, 0.88 * hh, f))
			c.draw_polyline(hem, Color(trim, alpha * 0.9), 5.0)
			if pat == 2:
				for q in 5:
					var at := _bend((-0.38 + 0.19 * q) * w, (0.3 + 0.28 * (q % 2)) * hh, f)
					for e in 4:
						c.draw_circle(at + Vector2(cos(e * 1.57), sin(e * 1.57)) * 4.0, 3.0, Color(trim, alpha * 0.8))
		"pants":
			c.draw_polyline(PackedVector2Array([_bend(-0.5 * w, 0.1 * hh, f), _bend(0.0, 0.1 * hh, f), _bend(0.5 * w, 0.1 * hh, f)]), ink, 3.0)
			for q in 5:
				var lx := (-0.4 + 0.2 * q) * w
				c.draw_line(_bend(lx, 0.0, f), _bend(lx, 0.1 * hh, f), ink, 3.0)
			for side in [-1.0, 1.0]:   # turn-ups at the bottom of each leg
				var cuff := PackedVector2Array()
				for q in 4:
					cuff.append(_bend(side * lerpf(0.08, 0.5, q / 3.0) * w, 0.93 * hh, f))
				c.draw_polyline(cuff, Color(col.lightened(0.35), alpha), 5.0)
				c.draw_polyline(PackedVector2Array([_bend(side * 0.14 * w, 0.14 * hh, f), _bend(side * 0.38 * w, 0.16 * hh, f), _bend(side * 0.4 * w, 0.28 * hh, f)]), ink, 2.5)
			var patch := _bend(0.26 * w, 0.62 * hh, f)
			c.draw_rect(Rect2(patch - Vector2(11, 11), Vector2(22, 22)), Color(CLOTH[4], alpha))
			c.draw_rect(Rect2(patch - Vector2(11, 11), Vector2(22, 22)), ink, false, 2.0)
			c.draw_line(_bend(0.0, 0.12 * hh, f), _bend(0.0, 0.3 * hh, f), Color(col.lightened(0.4), alpha), 2.5)
		"shorts":
			c.draw_line(_bend(-0.5 * w, 0.12 * hh, f), _bend(0.5 * w, 0.12 * hh, f), Color(trim, alpha), 3.0)

## parts of each kind: [x0, x1, y0, y1, carries the pattern], in parts of w and h
func _parts(kind: String) -> Array:
	match kind:
		"shirt":
			return [[-0.5, -0.27, 0.02, 0.4, false], [0.27, 0.5, 0.02, 0.4, false], [-0.3, 0.3, 0.0, 1.0, true]]
		"sock":
			return [[-0.5, 0.5, 0.0, 0.8, true], [-0.5, 1.05, 0.64, 1.0, true]]
		"shorts":
			return [[-0.5, -0.05, 0.3, 1.0, true], [0.05, 0.5, 0.3, 1.0, true], [-0.5, 0.5, 0.0, 0.36, true]]
		"pants":
			return [[-0.5, -0.07, 0.28, 1.0, false], [0.07, 0.5, 0.28, 1.0, false], [-0.5, 0.5, 0.0, 0.32, false]]
	return [[-0.5, 0.5, 0.0, 1.0, true]]

## edge 1: nothing holds the top edge (in the air), so it ripples too and the air domes the middle
static func _form(w: float, hh: float, ph: float, amp: float, puff: float, lean: float, edge := 0.0) -> Dictionary:
	return {"w": w, "h": hh, "ph": ph, "amp": amp, "puff": puff, "lean": lean, "edge": edge}

func _bend(x: float, y: float, f: Dictionary) -> Vector2:
	var hh: float = f.h
	var w: float = f.w
	var amp: float = f.amp
	var ph: float = f.ph
	var puff: float = f.puff
	var lean: float = f.lean
	var u := clampf(y / hh, 0.0, 1.0)
	var v := x / w
	var tail := pow(u, 1.3)
	var px := x * (1.0 + puff * 0.3 * sin(PI * u)) + amp * sin(ph - u * 3.4) * u + lean * hh * tail
	px += amp * 0.25 * sin(ph * 1.7 + v * 5.0) * u
	var py := y * (1.0 - puff * 0.14 - 0.3 * absf(lean) * u) + amp * 0.7 * sin(ph * 1.2 + v * 6.5) * u
	var edge: float = f.edge
	py += edge * (1.0 - u) * (amp * 0.5 * sin(ph * 1.1 + v * 5.0) - puff * 0.16 * hh * (1.0 - 4.0 * v * v))
	return Vector2(px, py)

func _colour(d: Dictionary) -> Color:
	if d.k == "sheet":
		return SHEETS[d.c]
	if d.k == "pants":
		return DENIM
	return CLOTH[d.c]

func _trim(d: Dictionary) -> Color:
	var t: Color = CLOTH[d.hem]
	if d.k != "sheet" and d.hem == d.c:
		t = CLOTH[(d.hem + 3) % CLOTH.size()]
	if d.k == "sock":
		t = Color("fbf7ee") if d.c != 5 else CLOTH[2]
	return t

func _poles(c: CanvasItem, front: bool) -> void:
	for i in POLES.size():
		var x: float = POLES[i]
		if front != (i == 1):
			continue
		var foot := Vector2(x, LINE_Y)
		Kit.shadow(c, foot, 30)
		Kit.limb(c, foot, foot - Vector2(0, POLE_TOP + 10.0), 5, 4, WOOD)
		Kit.limb(c, foot - Vector2(16, POLE_TOP - 2.0), foot - Vector2(-16, POLE_TOP - 2.0), 3, 3, WOOD.darkened(0.15))

func _line_lift(x: float) -> float:
	var a: float = POLES[0] if x < POLES[1] else POLES[1]
	var u := (x - a) / 446.0
	return _stir(x, s.t) * 9.0 * sin(PI * u) * (1.0 + sin(s.t * 0.4 + (0.0 if x < POLES[1] else 1.0)))

func _lines(c: CanvasItem) -> void:
	for span in 2:
		var a: float = POLES[span]
		var b: float = POLES[span + 1]
		var pts := PackedVector2Array()
		for q in 17:
			var x := lerpf(a, b, q / 16.0)
			pts.append(Vector2(x, LINE_Y - _line_z(x) + _line_lift(x)))
		c.draw_polyline(pts, Kit.INK, 4.0)
		c.draw_polyline(pts, Color("efe6d2"), 1.8)

func _hanging(c: CanvasItem, d: Dictionary, jolt: Vector2) -> void:
	var k: Dictionary = KINDS[d.k]
	var stir := _stir(d.x, s.t)
	var dir := 1.0
	for g in GUSTS.size():
		if s.t >= GUSTS[g].at - 90:
			dir = GUSTS[g].dir
	var ph: float = s.t * (0.11 + 0.2 * stir) + d.ph
	var top := Vector2(d.x, LINE_Y - _line_z(d.x) + _line_lift(d.x)) + jolt
	var amp: float = (1.5 + stir * 0.2 * k.w) * (1.0 if d.k != "pants" else 0.6)
	var puff: float = stir * (0.55 + 0.45 * sin(s.t * 0.21 + d.n))
	var lean: float = dir * stir * (0.75 + 0.25 * sin(s.t * 0.33 + d.n)) * (1.0 if d.k != "pants" else 0.45) + 0.04 * sin(s.t * 0.05 + d.n)
	if d.k == "pants":
		puff = 0.15 + puff
	c.draw_set_transform(top, 0.0, Vector2.ONE)
	_cloth(c, d.k, _form(k.w, k.h, ph, amp, puff, lean), _colour(d), _trim(d), d.pat)
	for side in [-1.0, 1.0]:   # pegs
		var px: float = side * k.w * (0.4 if d.k != "shirt" else 0.32)
		Kit.box(c, Rect2(px - 2.5, -7, 5, 12), Color("c99a62"), 2.0)
	c.draw_set_transform(Vector2.ZERO)

func _flying(c: CanvasItem, d: Dictionary) -> void:
	var k: Dictionary = KINDS[d.k]
	var w: float = k.w
	var hh: float = k.h
	var amp: float = minf(4.0 + absf(d.vx) * 2.0, 12.0) * (0.6 + w / 125.0)
	var puff: float = 0.5 + 0.5 * sin(d.ph * 0.23 + d.n)
	var lean: float = clampf(-d.vx * 0.06, -0.3, 0.3) + 0.22 * sin(d.ph * 0.37 + d.n)
	if d.k == "pants":
		puff = 0.8 + 0.2 * sin(d.ph * 0.15)   # the legs blow up like balloons
		amp = 9.0
		lean *= 0.5
	var centre := Vector2(d.x, d.y - d.z)
	var a: float = d.a
	c.draw_set_transform(centre + Vector2(0, -hh * 0.5).rotated(a), a, Vector2.ONE)
	_cloth(c, d.k, _form(w, hh, d.ph, amp, puff, lean, 1.0), _colour(d), _trim(d), d.pat, d.fl > 34)
	c.draw_set_transform(Vector2.ZERO)

## folds in two, then in two again, and lands on the pile
func _folding_draw(c: CanvasItem, f: Dictionary) -> void:
	var k: Dictionary = KINDS[f.k]
	var i: int = f.who
	var target := _pile_top(i)
	if f.to >= 0:
		target = _layer_at(i, f.to)
	var t: float = f.t
	var start := Vector2(f.x0, f.y - f.z0)
	if t < 3.0:
		c.draw_set_transform(start + Vector2(0, -k.h * 0.5).rotated(f.a), f.a, Vector2.ONE)
		_cloth(c, f.k, _form(k.w, k.h, f.ph, 6.0, 0.4, 0.0), _colour(f), _trim(f), f.pat, true)
		c.draw_set_transform(Vector2.ZERO)
		Kit.burst(c, start, t, 34.0, GOLD, f.n)
		return
	var u := Kit.ease_io(Kit.span(t, 3.0, 15.0))
	var at := start.lerp(target, u) + Vector2(0, -40.0 * Kit.swell(u))
	var w := lerpf(k.w, k.fw, u)
	var hh := lerpf(k.h, k.th, Kit.ease_out(u))
	var a: float = lerpf(f.a, 0.0, u)
	c.draw_set_transform(at + Vector2(0, -hh * 0.5).rotated(a), a, Vector2(1.0 + 0.3 * Kit.swell(u), 1.0))
	_cloth(c, f.k, _form(w, hh, f.ph + t * 0.6, 6.0 * (1.0 - u), 0.3 * (1.0 - u), 0.0), _colour(f), _trim(f), f.pat)
	c.draw_set_transform(Vector2.ZERO)
	Kit.burst(c, start, t, 34.0, GOLD, f.n)

## the foot of the basket, on the head
func _head(i: int) -> Vector2:
	var h: Dictionary = s.heroes[i]
	var p: Dictionary = Hero._pose(h, s.t)
	var head: Vector2 = p.head
	return Vector2(h.x + head.x * h.dir, h.y - h.z - head.y - 15.0)

func _layer_at(i: int, j: int) -> Vector2:
	var base := _head(i) + Vector2(0, -16)
	var items: Array = s.pile[i].items
	var z := 0.0
	for q in mini(j, items.size()):
		z += KINDS[items[q].k].th
	var lean: float = s.pile[i].lean
	return base + Vector2(_offset(lean, z), -z)

func _pile_top(i: int) -> Vector2:
	return _layer_at(i, s.pile[i].items.size())

func _offset(lean: float, z: float) -> float:
	return lean * z * (0.45 + z / 260.0)

func _carrier(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.heroes[i]
	Hero.draw(c, h, s.t)
	if h.blink > 0 and (h.blink / 3) % 2 == 1:
		return
	var base := _head(i)
	var pile: Dictionary = s.pile[i]
	var lean: float = pile.lean
	# the cloth ring and the basket
	c.draw_set_transform(base, lean * 0.15, Vector2(1.0, 0.45))
	c.draw_circle(Vector2(0, 0), 23.0, Kit.INK)
	c.draw_circle(Vector2(0, 0), 20.0, CLOTH[6] if i == 0 else CLOTH[0])
	c.draw_circle(Vector2(0, 0), 9.0, Kit.INK)
	c.draw_set_transform(base, lean * 0.15, Vector2.ONE)
	var bowl := PackedVector2Array([Vector2(-26, -4), Vector2(26, -4), Vector2(36, -26), Vector2(-36, -26)])
	Kit.shape(c, bowl, WICKER)
	for q in 4:
		var y := -7.0 - q * 5.0
		c.draw_line(Vector2(-27 - q * 2.3, y), Vector2(27 + q * 2.3, y), WICKER.darkened(0.3), 1.6)
	for q in 7:
		var x := -24.0 + q * 8.0
		c.draw_line(Vector2(x, -5), Vector2(x * 1.35, -25), WICKER.darkened(0.22), 1.6)
	c.draw_set_transform(Vector2.ZERO)
	# the pile: each layer a little crooked, the whole tower bends with the lean
	var z := 0.0
	var items: Array = pile.items
	for j in items.size():
		var it: Dictionary = items[j]
		var k: Dictionary = KINDS[it.k]
		var th: float = k.th
		var at := base + Vector2(_offset(lean, z + th * 0.5) + (Kit.noise(it.n) - 0.5) * 8.0, -16.0 - z - th * 0.5)
		_layer(c, it, at, lean * (0.25 + z / 160.0) + (Kit.noise(it.n + 7) - 0.5) * 0.12)
		z += th
	c.draw_set_transform(base, lean * 0.15, Vector2.ONE)
	Kit.shape(c, PackedVector2Array([Vector2(-36, -26), Vector2(36, -26), Vector2(34, -18), Vector2(-34, -18)]), WICKER.lightened(0.12), 2.0)
	c.draw_set_transform(Vector2.ZERO)
	if h.st == "cheer":   # the arm is up: the hand shows over the rim, holding on or grabbing
		var p: Dictionary = Hero._pose(h, s.t)
		var hand: Vector2 = p.hand_a
		Kit.disc(c, Vector2(h.x + hand.x * h.dir, h.y - h.z - hand.y), 11.0, Hero.TRIM[h.slot])
	if s.ghost[i] > 0:
		_ghost(c, i)

func _layer(c: CanvasItem, it: Dictionary, at: Vector2, a: float) -> void:
	var k: Dictionary = KINDS[it.k]
	var w: float = k.fw
	var th: float = k.th
	var sq: float = it.sq
	var col := _colour(it)
	if it.fl > 0:
		col = Color(1, 1, 0.9)
	c.draw_set_transform(at, a, Vector2(1.0 + sq, 1.0 - sq * 0.8))
	if it.k == "sock" and it.pair:
		Kit.disc(c, Vector2(0, 0), 10.0, col)
		c.draw_arc(Vector2(0, 0), 6.0, 0.4, 2.6, 6, _trim(it), 2.5)
	else:
		var r := Rect2(-w * 0.5, -th * 0.5, w, th)
		Kit.box(c, r, col, 2.5)
		c.draw_rect(Rect2(-w * 0.5, -th * 0.5, w, th * 0.35), col.lightened(0.22))
		c.draw_line(Vector2(-w * 0.5, th * 0.2), Vector2(w * 0.5, th * 0.2), col.darkened(0.3), 1.5)
		if it.pat == 1 or it.k == "sheet":
			for q in 3:
				var x := -w * 0.36 + q * w * 0.36
				c.draw_line(Vector2(x, -th * 0.5), Vector2(x, th * 0.5), _trim(it), 3.0)
		c.draw_arc(Vector2(w * 0.5, 0), th * 0.5, -1.57, 1.57, 5, Kit.INK, 2.0)
	c.draw_set_transform(Vector2.ZERO)

## blind under the sheet: a walking ghost, arms out, the hem waving at the knees, folds that swing as it stumbles
func _ghost(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var cover: Dictionary = s.cover[i]
	var dir: float = h.dir
	var top := 204.0 + _height(i)
	var x: float = h.x
	var y: float = h.y - h.z
	var sway := sin(s.t * 0.15) * 7.0
	var col := _colour(cover)
	var trim := _trim(cover)
	var mid := Vector2(x + sway * 0.5, y - 110.0)
	var pts := PackedVector2Array()
	for q in 9:   # the dome over the head (and the pile)
		var a := PI + PI * q / 8.0
		pts.append(Vector2(x + sway * 0.4 + cos(a) * 40.0, y - top + 38.0 + sin(a) * 38.0))
	pts.append(Vector2(x + 46.0 + sway * 0.8, y - 150.0))
	pts.append(Vector2(x + 60.0 + sway, y - 44.0))
	var hem := PackedVector2Array()
	for q in 9:   # the hem: scallops that run along it
		var u := q / 8.0
		var p := Vector2(x + lerpf(58.0, -58.0, u) + sway, y - 34.0 + 8.0 * sin(s.t * 0.32 + u * 9.0) - 5.0 * (q % 2))
		pts.append(p)
		hem.append(p + Vector2(0, -12))
	pts.append(Vector2(x - 46.0 + sway * 0.8, y - 150.0))
	_fan(c, mid, pts, col, 3.5)
	c.draw_polyline(hem, trim, 5.0)
	# arms stretched out under the cloth
	var arm := PackedVector2Array([Vector2(x + dir * 28.0 + sway, y - 152.0), Vector2(x + dir * 84.0 + sway * 1.2, y - 140.0 + sway * 0.5),
		Vector2(x + dir * 86.0 + sway * 1.2, y - 118.0 + sway * 0.5), Vector2(x + dir * 28.0 + sway, y - 112.0)])
	if dir < 0.0:
		arm.reverse()
	_fan(c, (arm[0] + arm[2]) * 0.5, arm, col.darkened(0.05), 3.0)
	for q in 3:   # folds hang from the head and swing late
		var fx := x + (-24.0 + q * 22.0)
		var fold := PackedVector2Array([Vector2(fx + sway * 0.4, y - top + 50.0), Vector2(fx + sway * 0.8 + 4.0, y - 100.0), Vector2(fx + sway * 1.1 + (q - 1) * 8.0, y - 50.0)])
		c.draw_polyline(fold, col.darkened(0.16), 5.0 - q)
	c.draw_line(Vector2(x - 24 + sway * 0.4, y - top + 22.0), Vector2(x + 6 + sway * 0.4, y - top + 8.0), col.lightened(0.6), 4.0)
	if cover.k == "pants":   # the trousers went on upside down: a leg in front of each eye
		c.draw_line(Vector2(x + sway * 0.6, y - top + 70.0), Vector2(x + sway, y - 38.0), Kit.INK, 4.0)
		c.draw_rect(Rect2(x + 14 + sway, y - 120, 22, 22), CLOTH[4])
		c.draw_rect(Rect2(x + 14 + sway, y - 120, 22, 22), Kit.INK, false, 2.0)

func _crumpled(c: CanvasItem, f: Dictionary) -> void:
	var k: Dictionary = KINDS[f.k]
	var fade := 1.0 - Kit.span(f.t, 260, 300)
	var col := _colour(f)
	var w: float = k.w * 0.75
	if f.t < 18:   # it lands: squash and a little dust
		for q in 5:
			var a := PI + PI * (q + 0.5) / 5.0
			var r := 10.0 + 30.0 * Kit.ease_out(f.t / 18.0)
			c.draw_circle(Vector2(f.x, f.y) + Vector2(cos(a) * r * 1.6, sin(a) * r * 0.4), 6.0 * (1.0 - f.t / 18.0), Color(0.9, 0.82, 0.8, 0.6))
	var squash := 1.0 + 0.25 * Kit.swell(Kit.span(f.t, 0, 10))
	var pts := PackedVector2Array()
	for q in 10:
		var a := TAU * q / 10.0
		var r := 0.75 + 0.3 * Kit.noise(f.n + q)
		pts.append(Vector2(f.x + cos(a) * w * 0.5 * r * squash, f.y - 6.0 + sin(a) * w * 0.16 * r))
	_fan(c, Vector2(f.x, f.y - 6.0), pts, Color(col.darkened(0.1), fade), 2.5)
	for q in 3:
		var a := Vector2(f.x + (Kit.noise(f.n + 20 + q) - 0.5) * w * 0.6, f.y - 8.0)
		c.draw_line(a, a + Vector2(10, 3 - q * 2), Color(col.darkened(0.4), fade), 2.0)
	c.draw_line(Vector2(f.x - w * 0.3, f.y - 10), Vector2(f.x + w * 0.1, f.y - 11), Color(col.lightened(0.3), fade), 2.0)

## a filled shape drawn as a fan of triangles from a point inside it (never refused), with an ink outline
func _fan(c: CanvasItem, mid: Vector2, pts: PackedVector2Array, col: Color, outline: float) -> void:
	var cols := PackedColorArray([col, col, col])
	var none := PackedVector2Array()
	for q in pts.size():
		c.draw_primitive(PackedVector2Array([mid, pts[q], pts[(q + 1) % pts.size()]]), cols, none)
	var line := pts.duplicate()
	line.append(pts[0])
	c.draw_polyline(line, Color(Kit.INK, col.a), outline)

func _tumbling(c: CanvasItem, f: Dictionary) -> void:
	Kit.shadow(c, Vector2(f.x, f.y), KINDS[f.k].fw, f.z)
	var it := {"k": f.k, "c": f.c, "pat": f.pat, "n": f.n, "hem": f.hem, "pair": f.pair, "sq": 0.0, "fl": 0}
	_layer(c, it, Vector2(f.x, f.y - f.z), f.a)

func _streaks(c: CanvasItem) -> void:
	for g in GUSTS.size():
		var gust: Dictionary = GUSTS[g]
		var dir: float = gust.dir
		var lt: float = s.t - gust.at + 80
		if lt < 0.0 or lt > 400.0:
			continue
		for q in 9:
			var age := lt - q * 11.0
			if age < 0.0:
				continue
			var x := (-160.0 + age * 19.0) if dir > 0.0 else (1120.0 - age * 19.0)
			if x < -200.0 or x > 1160.0:
				continue
			var y := 130.0 + 300.0 * Kit.noise(g * 31 + q)
			var fade := 0.8 * (1.0 - Kit.span(lt, 300.0, 400.0))
			var pts := PackedVector2Array()
			for e in 7:
				var u := e / 6.0
				pts.append(Vector2(x - dir * u * 130.0, y + sin(u * 5.0 + q) * 7.0 - u * 6.0))
			c.draw_polyline(pts, Color(0.35, 0.55, 0.9, fade * 0.5), 6.0)
			c.draw_polyline(pts, Color(1, 1, 1, fade), 3.0)

func _petals(c: CanvasItem) -> void:
	for g in GUSTS.size():
		var gust: Dictionary = GUSTS[g]
		var dir: float = gust.dir
		var lt: float = s.t - gust.at + 60
		if lt < 0.0 or lt > 360.0:
			continue
		for q in 16:
			var age := lt - q * 7.0
			if age < 0.0:
				continue
			var speed := 9.0 + 6.0 * Kit.noise(q + g * 50)
			var x := (-30.0 + age * speed) if dir > 0.0 else (990.0 - age * speed)
			if x < -40.0 or x > 1000.0:
				continue
			var y := 90.0 + 330.0 * Kit.noise(q * 3 + g * 17) + sin(age * 0.1 + q) * 20.0 + age * 0.3
			var a := age * 0.2 + q
			var col := Color("e8389a") if q % 3 != 0 else LEAF
			c.draw_set_transform(Vector2(x, y), a, Vector2(1.0, 0.4 + 0.6 * absf(sin(age * 0.15 + q))))
			c.draw_circle(Vector2.ZERO, 5.0, Kit.INK)
			c.draw_circle(Vector2.ZERO, 3.6, col)
			c.draw_set_transform(Vector2.ZERO)

## a palm leaning in from each top corner: it thrashes first, then the lines
func _palm(c: CanvasItem, side: int) -> void:
	var root := Vector2(-30.0, -40.0) if side == 0 else Vector2(990.0, -40.0)
	var out := 1.0 if side == 0 else -1.0
	var stir := _stir(60.0 if side == 0 else 900.0, s.t)
	var w := _wind(60.0 if side == 0 else 900.0, s.t)
	for f in 4:
		var base_a := deg_to_rad(-12.0 + f * 22.0)
		var a := base_a + 0.05 * sin(s.t * 0.05 + f) + stir * 0.2 * sin(s.t * (0.3 + 0.05 * f) + f)
		var dir := Vector2(cos(a) * out, sin(a))
		var long := 160.0 + 25.0 * (f % 2)
		var drag := Vector2(w * 10.0, 14.0 + stir * 10.0)
		var spine := PackedVector2Array()
		for q in 13:
			var u := q / 12.0
			spine.append(root + dir * long * u + Vector2(0, long * 0.35 * u * u) + drag * u * u)
		var ink := PackedVector2Array()
		var low := PackedVector2Array()
		var high := PackedVector2Array()
		for q in range(2, 13):
			var u := q / 12.0
			var p: Vector2 = spine[q]
			var along: Vector2 = (p - spine[q - 1]).normalized()
			var size := 58.0 * sin(PI * (0.12 + 0.78 * u)) + 6.0 * (q % 2)
			var flick := stir * 0.6 * sin(s.t * 0.5 + q * 1.3 + f)
			for side2 in [1.0, -1.0]:
				var hang := (along * 0.55 + Vector2(w * 0.07 + flick * side2 * 0.5, 1.0)).normalized() * size * (1.0 if side2 > 0.0 else 0.75)
				var mid := p + hang * 0.55 + along * size * 0.18
				var tip := p + hang + Vector2(w * 2.0, size * 0.25)
				ink.append_array([p, mid, mid, tip])
				low.append_array([p, mid, mid, tip])
				high.append_array([p, mid])
		c.draw_multiline(ink, Kit.INK, 9.0)
		c.draw_multiline(low, LEAF_DARK.lerp(LEAF, 0.55), 5.5)
		c.draw_multiline(high, LEAF.lerp(LEAF_LIT, 0.55), 3.0)
		c.draw_polyline(spine, Kit.INK, 7.0)
		c.draw_polyline(spine, LEAF_LIT.darkened(0.1), 3.0)

## when the counting ends, clothes pegs and petals burst from every pile still standing
func _confetti(c: CanvasItem) -> void:
	var most := 0
	for i in s.players:
		most = maxi(most, s.pile[i].items.size())
	var age: float = s.t - (PLAY + 24 + 6 * most)
	if age < 0.0:
		return
	for i in s.players:
		if s.pile[i].items.is_empty():
			continue
		var top := _pile_top(i)
		for q in 18:
			var a := -PI * (0.1 + 0.8 * Kit.noise(q + i * 40))
			var speed := 5.0 + 5.0 * Kit.noise(q * 7 + i)
			var at := top + Vector2(cos(a), sin(a)) * speed * age + Vector2(0, 0.12 * age * age)
			var col: Color = CLOTH[q % CLOTH.size()]
			c.draw_set_transform(at, age * 0.25 + q, Vector2.ONE)
			if q % 3 == 0:
				Kit.box(c, Rect2(-2.5, -7, 5, 14), Color("c99a62"), 2.0)
			else:
				c.draw_rect(Rect2(-6, -4, 12, 8), Kit.INK)
				c.draw_rect(Rect2(-4.5, -2.5, 9, 5), col)
			c.draw_set_transform(Vector2.ZERO)

func _pops(c: CanvasItem) -> void:
	for p in s.pops:
		var up := Kit.ease_out(Kit.span(p.t, 0, 14))
		var fade := 1.0 - Kit.span(p.t, 36, 50)
		var size := (54 if p.txt == "1000" else 40) if p.big else 22
		var col := GOLD if p.big else Color(1, 1, 1)
		if p.txt == "OOPS!" or p.txt == "?!":
			col = Color("ffb0c8")
		var pop := Kit.overshoot(Kit.span(p.t, 0, 10))
		c.draw_set_transform(Vector2(p.x, p.y - 36.0 * up), 0.0, Vector2(pop, pop))
		Kit.text(c, p.txt, Vector2(0, 0), size, Color(col, fade))
		c.draw_set_transform(Vector2.ZERO)

func make_sounds() -> Dictionary:
	var none := PackedFloat32Array()
	return {
		"whoosh": Synth.mix([Synth.hiss(1.3, 0.35, 0.92), Synth.tone(180, 420, 1.3, 0.05, "sine", 0.6)]),
		"flap": Synth.after(Synth.hiss(0.06, 0.35, 0.3), Synth.hiss(0.05, 0.3, 0.4), 0.07),
		"catch": Synth.mix([Synth.hiss(0.07, 0.3, 0.75), Synth.tone(520, 780, 0.12, 0.25, "triangle")]),
		"flump": Synth.mix([Synth.hiss(0.2, 0.45, 0.85), Synth.tone(330, 660, 0.18, 0.25, "triangle")]),
		"plop": Synth.mix([Synth.tone(240, 140, 0.08, 0.35), Synth.hiss(0.05, 0.2, 0.8)]),
		"pair": Synth.after(Synth.tone(784, 784, 0.1, 0.3, "square"), Synth.tone(1175, 1175, 0.3, 0.3, "square"), 0.09),
		"ghost": Synth.mix([Synth.tone(520, 260, 0.6, 0.3, "sine", 0.1), Synth.hiss(0.25, 0.4, 0.85)]),
		"topple": Synth.mix([Synth.hiss(0.5, 0.45, 0.8), Synth.tone(300, 90, 0.5, 0.35, "triangle")]),
		"land": Synth.hiss(0.12, 0.25, 0.88),
		"pants": Synth.mix([Synth.tone(110, 220, 0.35, 0.45, "square", 0.02), Synth.after(none, Synth.tone(330, 660, 0.4, 0.35, "triangle"), 0.25)]),
		"count": Synth.tone(880, 1320, 0.07, 0.25, "square"),
		"bell": Synth.mix([Synth.tone(880, 878, 1.2, 0.35), Synth.tone(2217, 2210, 0.7, 0.2), Synth.tone(3520, 3500, 0.3, 0.1)]),
		"cheer": Synth.mix([Synth.hiss(1.4, 0.35, 0.6), Synth.tone(523, 523, 0.18, 0.25, "square"), Synth.after(none, Synth.tone(659, 659, 0.18, 0.25, "square"), 0.18), Synth.after(none, Synth.tone(784, 784, 0.5, 0.25, "square"), 0.36)]),
	}
