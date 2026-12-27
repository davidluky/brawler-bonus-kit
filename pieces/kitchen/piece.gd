extends "res://kit/piece.gd"
## FLYING PANS. A mad stove leaps from one end of the market to the other and throws its kitchen at you.
##
## Storyboard
##  0-1 s    the stove stands on the left, shivers, opens its mouth. A lace table waits in the middle, at the back.
##  1-8 s    one thing at a time. Black iron pan, spinning, red ring on the floor: EMPTY, punch it. White tray, big food, tall
##           steam, checked cloth on the floor: FULL, stand on the cloth and hold guard. The tray stays on your head.
##  8-16 s   the stove leaps to the other side; things come closer together.
## 16-21 s   it leaps after every few throws and throws at a run.
## 21-22.5 s it swells, shakes, and out comes the great clay pot, up out of the picture.
## 22.5-24 s only a shadow, growing, and a whistle. Everybody underneath, guard up.
## 24-27 s   the pot sits on the raised hands, stew jumps, sparks, cheer; the stove falls asleep with its tongue out.
## A pan struck: 4 ticks still, white flash, the iron rings (shivers, rings of sound), flies home and dents the stove.
## A tray caught: the food has floated off on the way down and lands on it a moment after the tray lands on you.
## A stack carried to the table: 50, 200, 450, 800... It sways late behind your steps; too much sway and the top one goes.
const POT_OUT := 1290
const POT_UP := 1350
const POT_LAND := 1446
const SHRUG := 46           # the pot got away: the shrug lasts this long before the cheer
const ENDING := 1626
const GRAV := 0.14
const TABLE := Vector2(480, 362)
const POT_AT := Vector2(480, 432)
const STOVE_Y := 368.0
const IRON := Color("343a4c")
const ENAMEL := Color("2f9fc4")
const CREAM := Color("fff3d8")
const CLAY := Color("b4532a")
const STEW := Color("ff9a26")
const GOLD := Color("ffd84a")
const RED := Color("f0364a")
const GREEN := Color("3fae5a")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Flying pans", "city": "salvador", "seconds": 25}

func start() -> void:
	s.things = []     # everything thrown
	s.bits = []       # crumbs, dust, sparks
	s.pops = []
	s.stains = []
	s.stacks = [[], []]
	s.lean = [0.0, 0.0]
	s.lean_v = [0.0, 0.0]
	s.old_x = [0.0, 0.0]
	s.old_v = [0.0, 0.0]
	s.bump = [0, 0]
	s.served = []     # what stands on the table
	s.hold = 0
	s.shake = 0
	s.stove = {"x": 150.0, "from": 150.0, "to": 150.0, "hop": -1, "side": 1, "wind": -1, "hurt": 0, "dents": 0, "squash": 0.0, "lean": 0.0, "count": 0}
	s.next = 40
	s.kind = 0
	s.made = 0
	s.pot = {"st": "none", "z": 0.0, "t": 0, "slosh": 0.0, "under": []}
	s.heroes[0].x = 330.0
	if s.players > 1:
		s.heroes[1].x = 640.0
	for i in s.players:
		s.old_x[i] = s.heroes[i].x

# ---------------------------------------------------------------- play

func tick(inputs: Array) -> void:
	for list in [s.pops, s.stains]:
		for p in list:
			p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 45)
	s.stains = s.stains.filter(func(p): return p.t < 200)
	s.shake = maxi(s.shake - 1, 0)
	if s.hold > 0:
		s.hold -= 1
		s.t -= 1      # the clock of the stage waits too, so the pot always has its full time
		s.still = int(s.get("still", 0)) + 1
		return
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		var input: int = inputs[i]
		if s.t > POT_LAND:      # the pot has landed: who holds it keeps the guard up until the cheer, the others stand
			input = Kit.GUARD if s.pot.under.has(i) and s.t < POT_LAND + 26 else 0
		Hero.step(h, input)
		_carry(i, h)
	_stove()
	_things()
	_pot()
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.z += b.vz
		b.vz -= b.g
		b.a += b.va
		if b.z < 3.0 and b.vz < 0.0:
			b.z = 3.0
			b.vz *= -0.35
			b.vx *= 0.55
			b.va *= 0.4
	s.bits = s.bits.filter(func(b): return b.t < b.life)

func _bit(x: float, y: float, z: float, vx: float, vz: float, kind: String, col: int, size: float, life := 55) -> void:
	if s.bits.size() < 110:
		s.bits.append({"x": x, "y": y, "z": z, "vx": vx, "vz": vz, "g": 0.4 if kind != "dust" else 0.02, "a": rand_float(0, 6), "va": rand_float(-0.3, 0.3),
			"kind": kind, "col": col, "size": size, "life": life, "t": 0})

func _dust(x: float, y: float, n: int, wide: float) -> void:
	for i in n:
		var u := rand_float(-1, 1)
		_bit(x + u * wide, y, 4, u * 3.0, rand_float(0.4, 1.5), "dust", 0, rand_float(8, 17), 26)

func _pop(x: float, y: float, points: int, size := 40.0) -> void:
	s.pops.append({"x": x, "y": y, "t": 0, "points": points, "size": size})

func _step_now() -> int:
	return 0 if s.t < 480 else 1 if s.t < 940 else 2

func _stove() -> void:
	var v: Dictionary = s.stove
	v.hurt = maxi(v.hurt - 1, 0)
	v.squash *= 0.86
	v.lean *= 0.88
	if v.hop >= 0:
		v.hop += 1
		if v.hop > 14:
			v.x = lerpf(v.from, v.to, Kit.span(v.hop, 14, 50))
		if v.hop == 14:
			play("spring")
			_dust(v.x, STOVE_Y, 6, 60)
		if v.hop >= 50:
			v.hop = -1
			v.x = v.to
			v.side = 1 if v.x < 480.0 else -1
			v.squash = 0.3
			s.shake = 8
			play("thud")
			_dust(v.x, STOVE_Y + 6, 10, 80)
		return
	if s.t >= POT_OUT - 30:   # the last throws come later, so the wait for the pot is short
		return
	if v.wind >= 0:
		v.wind += 1
		if v.wind == 20:
			_throw()
			v.squash = -0.22
		if v.wind > 28:
			v.wind = -1
		return
	s.next -= 1
	if s.next > 0:
		return
	var step := _step_now()
	if v.count >= [5, 5, 4][step]:   # it leaps to the other side of the market
		v.count = 0
		v.hop = 0
		v.from = v.x
		v.to = 810.0 if v.x < 480.0 else 150.0
		s.next = 4
		return
	v.wind = 0
	v.count += 1
	s.next = [44, 21, 5][step] - (6 * step if s.players > 1 else 0)

func _throw() -> void:
	var v: Dictionary = s.stove
	s.made += 1
	var pair: bool = s.players > 1 and _step_now() > 0 and int(s.made) % 2 == 0
	for n in 2 if pair else 1:
		s.kind = 1 - int(s.kind) if rand_int(0, 3) > 0 else s.kind     # mostly by turns, never quite sure
		var full: bool = s.kind == 1
		if s.made == 1 or s.t >= POT_OUT - 70:   # the last ones are pans: nothing left on a head when the stove swells
			full = false
		var x := rand_float(150, 810)
		var y := rand_float(398, 462)
		for tries in 5:      # not on top of another landing place, not too near the stove
			var clear := absf(x - v.x) > 120.0
			for o in s.things:
				if o.st == "fly" and Vector2(o.tx - x, (o.ty - y) * 1.5).length() < 130.0:
					clear = false
			if clear:
				break
			x = rand_float(150, 810)
			y = rand_float(398, 462)
		var time: int = [92, 84, 76][_step_now()]
		var z0 := 150.0
		var z1 := 186.0 if full else 130.0
		s.things.append({"st": "fly", "full": full, "food": rand_int(0, 2), "x": v.x, "y": STOVE_Y, "z": z0, "tx": x, "ty": y, "time": time, "t": 0,
			"vx": (x - v.x) / time, "vy": (y - STOVE_Y) / time, "vz": (z1 - z0) / time + GRAV * time * 0.5, "a": 0.0, "id": int(s.made) * 2 + n, "ring": 0})
	play("whoosh")
	for i in 5:
		_bit(v.x, STOVE_Y + 2, 150, rand_float(-3, 3), rand_float(3, 7), "spark", 1, 5, 24)

func _things() -> void:
	for o in s.things:
		o.t += 1
		o.ring = maxi(o.ring - 1, 0)
		if o.st == "fly":
			o.x += o.vx
			o.y += o.vy
			o.z += o.vz
			o.vz -= GRAV
			if o.t > o.time:       # past the mark it only falls
				o.vx *= 0.8
				o.vy *= 0.5
			o.a = o.t * 0.27 if not o.full else sin(o.t * 0.12) * 0.16
			if o.vz < 0.0:
				if o.full:
					_try_catch(o)
				else:
					_try_strike(o)
			if o.st == "fly" and o.z <= 6.0:
				_floor(o)
		elif o.st == "home":       # struck: back to the stove
			var u := Kit.span(o.t, 0, 26)
			o.x = lerpf(o.tx, s.stove.x, u)
			o.y = lerpf(o.ty, STOVE_Y + 1.0, u)
			o.z = lerpf(o.z0, 95.0, u) + 70.0 * Kit.swell(u)
			o.a += 0.5
			if o.t >= 26:
				o.st = "gone"
				s.stove.hurt = 18
				s.stove.lean = -14.0 * float(s.stove.side)
				s.stove.squash = 0.12
				s.stove.dents += 1
				s.hold = 2
				play("dent")
				_pop(o.x, o.y - 95, 0, 48)
				for i in 5:
					_bit(o.x, STOVE_Y + 4, 100, rand_float(-5, 5), rand_float(2, 7), "spark", 1, 5, 28)
		elif o.st == "roll":       # lies ringing on the stones
			o.z = maxf(0.0, 26.0 * absf(cos(o.t * 0.16)) * (1.0 - Kit.span(o.t, 0, 34)))
			o.x += o.vx
			o.vx *= 0.94
			if o.t > 66:
				o.st = "gone"
	s.things = s.things.filter(func(o): return o.st != "gone")

func _try_catch(o: Dictionary) -> void:
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		var high: float = 178.0 + 19.0 * s.stacks[i].size()
		if h.st == "guard" and o.z < high + 10.0 and o.z > high - 45.0 and absf(h.x - o.x) < 48.0 and absf(h.y - o.y) < 34.0:
			s.stacks[i].append(o.food)
			s.bump[i] = 20
			s.lean_v[i] += (o.x - h.x) * 0.03
			s.score[i] += 100
			_pop(h.x + 62, h.y - high, 100, 24)
			_dust(h.x, h.y, 3 + s.stacks[i].size(), 26)     # the weight goes down to the feet
			s.hold = 2
			play("catch")
			o.st = "gone"
			return

func _try_strike(o: Dictionary) -> void:
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		if Hero.touches(h, o, o.x, o.y, 30.0, o.z - 14.0, o.z + 14.0) != "":
			o.st = "home"
			o.t = 0
			o.tx = o.x
			o.ty = o.y
			o.z0 = o.z
			o.ring = 40
			s.score[i] += 150
			s.hold = 4
			s.shake = 6
			play("clang")
			_pop(o.x, o.y - o.z, 150, 52)
			if s.stacks[i].size() > 0:
				s.lean_v[i] += h.dir * 0.9
			return
		if h.z < 40.0 and o.z < 160.0 and o.z > 20.0 and absf(h.x - o.x) < 32.0 and absf(h.y - o.y) < 24.0:
			var got := Hero.hurt(h, 0, o.x + 0.01)
			if got == "":
				continue
			play("bonk")
			_pop(o.x, o.y - o.z, 0, 34)
			o.st = "roll"
			o.t = 0
			o.vx = -h.dir * 2.0
			s.hold = 3
			if got == "hit":
				while s.stacks[i].size() > 0:
					_drop(i, h)
			return

func _floor(o: Dictionary) -> void:
	if o.full:
		o.st = "gone"
		play("splat")
		s.stains.append({"x": o.x, "y": o.y, "food": o.food, "t": 0})
		_crumbs(o.x, o.y, 8, o.food, 9)
		_bit(o.x, o.y, 10, 2, 5, "shard", 2, 16)
		_bit(o.x, o.y, 10, -2, 6, "shard", 2, 13)
	else:
		o.st = "roll"
		o.t = 0
		o.z = 0.0
		o.vx = 1.6 * signf(o.vx)
		play("drop")
		_dust(o.x, o.y, 4, 24)

func _crumbs(x: float, y: float, z: float, food: int, n: int) -> void:
	for i in n:
		_bit(x + rand_float(-14, 14), y + rand_float(-3, 3), z, rand_float(-4, 4), rand_float(2, 7), "food", food, rand_float(4, 8))

func _drop(i: int, h: Dictionary) -> void:
	var food: int = s.stacks[i].pop_back()
	var n: int = s.stacks[i].size()
	var x: float = h.x + _sway(i, n)
	_crumbs(x, h.y, 185.0 + n * 19.0, food, 6)
	_bit(x, h.y, 185.0 + n * 19.0, 3.0 * signf(s.lean[i] + 0.01), 3, "shard", 2, 20)
	play("splat")

func _sway(i: int, level: int) -> float:
	return float(s.lean[i]) * pow(level + 1.0, 1.3) * 0.36

func _carry(i: int, h: Dictionary) -> void:
	var v: float = h.x - float(s.old_x[i])
	s.old_x[i] = h.x
	s.bump[i] = maxi(int(s.bump[i]) - 1, 0)
	s.lean_v[i] -= (v - float(s.old_v[i])) * 0.42
	s.old_v[i] = v
	s.lean_v[i] -= float(s.lean[i]) * 0.035
	s.lean_v[i] *= 0.93
	s.lean[i] += s.lean_v[i]
	var n: int = s.stacks[i].size()
	if n == 0:
		return
	if absf(_sway(i, n - 1)) > 44.0:
		_drop(i, h)
		s.lean_v[i] *= 0.4
	elif absf(h.x - TABLE.x) < 105.0 and h.y < 398.0 and h.z < 5.0:
		_serve(i, h)

func _serve(i: int, h: Dictionary) -> void:
	var n: int = s.stacks[i].size()
	if n == 0:
		return
	var points := 50 * n * n
	s.score[i] += points
	for k in n:
		s.served.append({"food": s.stacks[i][k], "at": s.t + k * 5, "x": h.x + _sway(i, k), "y": h.y - 185.0 - 19.0 * k, "slot": s.served.size()})
	s.stacks[i].clear()
	_pop(TABLE.x, TABLE.y - 100, points, 40 + n * 12)
	play("serve")

func _pot() -> void:
	var p: Dictionary = s.pot
	var v: Dictionary = s.stove
	p.t += 1
	p.slosh *= 0.95
	if s.t == POT_OUT:
		p.st = "swell"
		play("rumble")
		for i in s.players:
			_serve(i, s.heroes[i])
	elif s.t == POT_UP:
		p.st = "air"
		v.squash = -0.4
		s.shake = 14
		play("boom")
		_pop(v.x, STOVE_Y - 160, 0, 130)
		_dust(v.x, STOVE_Y, 12, 90)
		for i in 14:
			_bit(v.x, STOVE_Y + 2, 150, rand_float(-7, 7), rand_float(5, 13), "spark", i % 3, 7, 60)
	elif s.t == POT_LAND - 70:
		play("whistle")
	if p.st == "swell" and s.t % 6 == 0:
		_bit(v.x + rand_float(-50, 50), STOVE_Y + 2, 150, rand_float(-2, 2), rand_float(2, 6), "spark", 1, 6, 26)
	if s.t < POT_LAND:
		return
	if s.t == POT_LAND:
		var under := []
		for i in s.players:
			var h: Dictionary = s.heroes[i]
			if h.st == "guard" and absf(h.x - POT_AT.x) < 100.0 and absf(h.y - POT_AT.y) < 42.0:
				under.append(i)
		s.hold = 5
		s.shake = 18
		p.slosh = 1.0
		p.t = 0
		p.st = "held" if under.size() > 0 else "floor"
		p.under = under
		play("gong" if p.st == "held" else "boom")
		for i in under:
			s.score[i] += 1000
			s.heroes[i].y = POT_AT.y - 4
			if under.size() > 1:
				s.heroes[i].x = POT_AT.x + (-52.0 if s.heroes[i].x <= s.heroes[1 - int(i)].x and (i == 0 or s.heroes[0].x != s.heroes[1].x) else 52.0)
		_pop(POT_AT.x, POT_AT.y - (215 if p.st == "held" else 60), 1000 * under.size(), 170)
		_dust(POT_AT.x, POT_AT.y + 8, 16, 130)
		_crumbs(POT_AT.x, POT_AT.y, 320.0 if p.st == "held" else 120.0, 1, 22)
	if s.t == (POT_LAND + 26 if p.st == "held" else POT_LAND + SHRUG + 26):   # it got away: a small shrug first, then the smile
		play("cheer")
		for h in s.heroes:
			Hero.cheer(h)
	if s.t > POT_LAND + 20 and s.t % 9 == 0 and s.t < ENDING - 40:
		for side in [-1, 1]:
			_bit(POT_AT.x + side * 60, POT_AT.y + 3, 300 if p.st == "held" else 100, side * rand_float(1, 6), rand_float(6, 12), "spark", rand_int(0, 3), 7, 70)
		if s.t % 27 == 0:
			_pop(rand_float(180, 780), rand_float(90, 190), 0, rand_float(50, 85))
			play("spark")

func finished() -> bool:
	return s.t >= ENDING - mini(int(s.get("still", 0)), 60) / 2

# ---------------------------------------------------------------- the simple player

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	if s.t > POT_OUT:
		var spot: float = POT_AT.x + (0.0 if s.players == 1 else -46.0 if p == 0 else 46.0)
		var go := _go_to(h, spot, POT_AT.y, 7.0)
		return go if go != 0 else Kit.GUARD if s.t > POT_LAND - 26 else 0
	var best := _pick(p, -1)
	if s.players > 1 and not best.is_empty() and s.stacks[1 - p].size() < 3:
		# two friends do not run for the same thing: the one who gets there sooner takes it, the other the next one
		var friend_pick := _pick(1 - p, -1)
		if not friend_pick.is_empty() and friend_pick.id == best.id:
			var mine := _cost(p, best)
			var theirs := _cost(1 - p, best)
			if theirs < mine or theirs == mine and p == 1:
				best = _pick(p, best.id)
	var n: int = s.stacks[p].size()
	if n >= 3 or n > 0 and best.is_empty():
		return _go_to(h, clampf(h.x, 400, 560) if s.players == 1 else 425.0 + 110.0 * p, 390.0, 6.0)
	if best.is_empty():
		return _go_to(h, 480.0 if s.players == 1 else 380.0 + 200.0 * p, 430.0, 20.0)
	if best.full:
		var walk := _go_to(h, best.tx, best.ty, 10.0)
		return walk if walk != 0 else Kit.GUARD if best.time - best.t < 16 else 0
	var side := -1.0 if h.x < best.tx else 1.0
	if best.tx < 160.0:
		side = 1.0
	elif best.tx > 800.0:
		side = -1.0
	var out := _go_to(h, best.tx + side * 78.0, best.ty, 9.0)
	if out == 0 and h.dir != -int(side):
		return Kit.RIGHT if side < 0.0 else Kit.LEFT
	if out == 0 and best.vz < 0.0 and best.z < 184.0 and s.t % 3 == 0:
		return Kit.PUNCH
	return out

## How soon the bot of player p would deal with o; -1 when it cannot get there.
func _cost(p: int, o: Dictionary) -> float:
	var h: Dictionary = s.heroes[p]
	if o.st != "fly" or o.z < 70.0 and o.vz < 0.0:
		return -1.0
	var left: float = o.time - o.t
	var way := maxf(absf(o.tx - h.x) / 3.5, absf(o.ty - h.y) / 2.6)
	if way > left + 24.0:
		return -1.0
	return left + way * 0.4

func _pick(p: int, skip: int) -> Dictionary:
	var best := {}
	var least := 9999.0
	for o in s.things:
		var cost := _cost(p, o)
		if cost >= 0.0 and cost < least and o.id != skip:
			least = cost
			best = o
	return best

func _go_to(h: Dictionary, x: float, y: float, near: float) -> int:
	var out := 0
	if absf(x - h.x) > near:
		out |= Kit.RIGHT if x > h.x else Kit.LEFT
	if absf(y - h.y) > near:
		out |= Kit.DOWN if y > h.y else Kit.UP
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	for m in s.stains:
		var k := Kit.ease_out(Kit.span(m.t, 0, 8))
		var col := _food_col(m.food)
		col.a = 0.75 * (1.0 - Kit.span(m.t, 130, 200))
		for i in 6:
			c.draw_set_transform(Vector2(m.x + 30 * k * cos(i * 1.05), m.y + 9 * k * sin(i * 1.05)), 0.0, Vector2(1, 0.35))
			c.draw_circle(Vector2.ZERO, (12 + 10 * Kit.noise(int(m.x) + i)) * k, col)
		c.draw_set_transform(Vector2.ZERO)
	for o in s.things:
		if o.st == "fly":
			_mark(c, o)
	if s.pot.st == "air":
		var near := Kit.span(s.t, POT_UP + 10, POT_LAND)
		Kit.shadow(c, POT_AT, 60 + 260 * near, 0)
		# a gold ring of dashes closes in on the spot and beats faster as the pot comes down
		var beat := 0.5 + 0.5 * sin(s.t * (0.3 + 0.5 * near))
		var gold := GOLD.lerp(Color.WHITE, beat)
		var rx := 215.0 - 85.0 * near
		for i in 12:
			var a: float = TAU * i / 12.0 + s.t * 0.03
			var arc := PackedVector2Array()
			for k in 5:
				var b := a + 0.32 * k / 4.0
				arc.append(POT_AT + Vector2(cos(b) * rx, sin(b) * rx * 0.28))
			c.draw_polyline(arc, Kit.INK, 13)
			c.draw_polyline(arc, gold, 7)
			if i % 3 == 0:     # and arrows point in
				var r := Vector2(cos(a + 0.16), sin(a + 0.16) * 0.28)
				var tip := POT_AT + r * (rx - 22.0 - 8.0 * beat)
				var back := POT_AT + r * (rx + 26.0 - 8.0 * beat)
				var side := Vector2(-r.y, r.x).normalized() * 13.0
				Kit.shape(c, PackedVector2Array([tip, back + side, back - side]), gold, 3)
	_table(c)
	_draw_stove(c)
	var order := []
	for o in s.things:
		order.append([o.y, 0, o])
	for h in s.heroes:
		order.append([h.y, 1, h])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for one in order:
		if one[1] == 0:
			_thing(c, one[2])
		else:
			var since: int = int(s.t) - POT_LAND - 26
			if s.pot.st == "floor" and since >= 0 and since < SHRUG:
				_shrug(c, one[2], s.t, Kit.swell(float(since) / SHRUG))
			else:
				Hero.draw(c, one[2], s.t)
			_stack(c, one[2])
	_draw_pot(c)
	for b in s.bits:
		_draw_bit(c, b)
	for p in s.pops:
		Kit.burst(c, Vector2(p.x, p.y), p.t, p.size, GOLD, int(p.x))
		if p.points > 0:
			var up := Kit.ease_out(Kit.span(p.t, 0, 14))
			Kit.text(c, str(p.points), Vector2(p.x, maxf(p.y - 16 - 34 * up, 60)), 24 if p.points < 400 else 42, Color(1, 1, 1, 1.0 - Kit.span(p.t, 34, 45)))

func _food_col(food: int) -> Color:
	return [Color("e8912f"), Color("ffb52e"), Color("fff6e4")][food]

## Where it will come down. Full: a checked cloth. Empty: red teeth closing in.
func _mark(c: CanvasItem, o: Dictionary) -> void:
	var u := Kit.span(o.t, 0, o.time)
	var grow := Kit.overshoot(Kit.span(o.t, 2, 16))
	c.draw_set_transform(Vector2(o.tx, o.ty), 0.0, Vector2(grow, 0.3 * grow))
	if o.full:
		c.draw_circle(Vector2.ZERO, 53, Kit.INK)
		c.draw_circle(Vector2.ZERO, 49, CREAM)
		for i in 8:
			if i % 2 == 0:
				var a := TAU * i / 8.0
				var fan := PackedVector2Array([Vector2.ZERO])
				for k in 5:
					fan.append(Vector2.from_angle(a + k * TAU / 32.0) * 49.0)
				c.draw_colored_polygon(fan, GREEN)
		c.draw_circle(Vector2.ZERO, 20, CREAM)
		c.draw_arc(Vector2.ZERO, 58 + 50 * (1.0 - u), 0, TAU, 28, Color(GREEN.lightened(0.3), 0.4 + 0.6 * u), 6)
	else:
		# the floor is red brick: the mark of an empty one is dark, ringed in ink, with cream teeth closing in
		c.draw_circle(Vector2.ZERO, 40, Color(Kit.INK, 0.2 + 0.3 * u))
		c.draw_arc(Vector2.ZERO, 42, 0, TAU, 28, Kit.INK, 12)
		c.draw_arc(Vector2.ZERO, 42, 0, TAU, 28, RED.lightened(0.15 + 0.4 * u), 6)
		for i in 8:
			var d := Vector2.from_angle(TAU * i / 8.0 + 0.2)
			var far := 88.0 - 34.0 * u
			var side := d.orthogonal() * 11.0
			Kit.shape(c, PackedVector2Array([d * (far - 16), d * (far + 12) + side, d * (far + 12) - side]), CREAM.lerp(RED, 0.35 * (1.0 - u)), 3)
	c.draw_set_transform(Vector2.ZERO)

func _thing(c: CanvasItem, o: Dictionary) -> void:
	var at := Vector2(o.x, o.y - o.z)
	Kit.shadow(c, Vector2(o.x, o.y), 74, o.z)
	if o.full:
		var lift := 40.0 * Kit.swell(Kit.span(o.t, o.time * 0.42, o.time * 1.04))
		_tray(c, at, o.food, o.a, lift, 1.22, true)
		return
	if o.ring > 0:       # the iron sings
		for i in 3:
			var r: float = 34.0 + (40 - o.ring) * 2.4 + i * 15
			c.draw_arc(at, r, -0.9 + i * 0.2, 0.9 - i * 0.2, 12, Color(1, 1, 0.8, o.ring / 44.0), 4)
			c.draw_arc(at, r, PI - 0.9 + i * 0.2, PI + 0.9 - i * 0.2, 12, Color(1, 1, 0.8, o.ring / 44.0), 4)
	var shiver: float = 0.22 * sin(o.ring * 2.4) * o.ring / 40.0
	var flat := 0.86 + 0.14 * sin(o.a * 0.7)
	var turn: float = o.a
	if o.st == "roll":
		flat = 0.3 + 0.3 * absf(sin(o.t * 0.5)) * (1.0 - Kit.span(o.t, 0, 50))
		turn = 0.15 * sin(o.t * 0.7) * (1.0 - Kit.span(o.t, 0, 50))
	if o.st == "fly":    # smear behind it
		for i in 3:
			c.draw_arc(at, 34 + i * 5, turn + 2.0, turn + 3.6, 10, Color(1, 1, 1, 0.42 - 0.1 * i), 3)
	var fade := 1.0 - Kit.span(o.t, 50, 66) if o.st == "roll" else 1.0
	if o.st == "roll" and o.t >= 50:   # it has stopped on the floor: the shared drawing, seen from the side, while it fades
		Kit.Art.put(c, "party", "pan", at + Vector2(10, 9), Color(1, 1, 1, fade), 1.2)
		return
	c.draw_set_transform(at, turn, Vector2(1.0 + shiver, flat - shiver))
	_pan(c, 1.12, o.st == "home" and o.t < 3, fade)
	c.draw_set_transform(Vector2.ZERO)

func _pan(c: CanvasItem, k: float, flash: bool, fade: float) -> void:
	var iron := Color.WHITE if flash else Color(IRON, fade)
	var ink := Color(Kit.INK, fade)
	c.draw_line(Vector2(22, 0) * k, Vector2(70, 0) * k, ink, 17 * k)
	c.draw_line(Vector2(24, 0) * k, Vector2(48, 0) * k, iron.lightened(0.15), 9 * k)
	c.draw_line(Vector2(46, 0) * k, Vector2(67, 0) * k, Color(RED, fade), 11 * k)
	c.draw_circle(Vector2(62, 0) * k, 3 * k, ink)
	c.draw_circle(Vector2.ZERO, 33 * k, ink)
	c.draw_arc(Vector2.ZERO, 30.5 * k, 3.6, 5.6, 10, Color(1, 0.95, 0.85, 0.7 * fade), 2.5 * k)     # lit rim: reads on dark leaves too
	c.draw_circle(Vector2.ZERO, 29 * k, iron.lightened(0.22))
	c.draw_circle(Vector2(1, 2) * k, 23 * k, iron.darkened(0.25))
	c.draw_arc(Vector2.ZERO, 17 * k, 3.4, 4.9, 8, Color(0.75, 0.85, 1, 0.8 * fade), 5 * k)
	c.draw_arc(Vector2.ZERO, 26 * k, 3.2, 5.4, 10, Color(1, 1, 1, 0.55 * fade), 3 * k)

## A white tray seen a little from above, with its food; `lift` is how far the food floats over it.
func _tray(c: CanvasItem, at: Vector2, food: int, tilt: float, lift: float, k: float, steam: bool) -> void:
	# the shared drawing of the tray, as wide as the old one; the food stays by code on top of it
	c.draw_set_transform(at, tilt, Vector2(k, k))
	Kit.Art.put(c, "party", "tray", Vector2(0, 13), Color.WHITE, 0.9)
	c.draw_set_transform(at, tilt, Vector2(k, k * 0.32))
	if lift > 3.0:
		c.draw_circle(Vector2(0, 2), 20, Color(0, 0, 0.1, 0.25))
	c.draw_set_transform(at + Vector2(0, -lift), tilt * 0.6 + lift * 0.004, Vector2(k, k))
	match food:
		0:      # acaraje: split bean cakes, shrimp on top
			for i in 3:
				var p := Vector2(-19 + i * 19, -9 - (8 if i == 1 else 0) - lift * 0.12 * i)
				Kit.disc(c, p, 12, Color("c9691f"), 2.5)
				c.draw_line(p + Vector2(-8, -3), p + Vector2(8, -4), Color("ffe08a"), 5)
				c.draw_line(p + Vector2(-5, -5), p + Vector2(5, -6), GREEN, 3)
				c.draw_arc(p + Vector2(1, -9), 5, 2.6, 6.2, 7, Kit.INK, 6)
				c.draw_arc(p + Vector2(1, -9), 5, 2.6, 6.2, 7, Color("ff6a4a"), 3.5)
		1:      # moqueca in its little clay pot
			Kit.shape(c, PackedVector2Array([Vector2(-26, -20), Vector2(26, -20), Vector2(21, -4), Vector2(12, 2), Vector2(-12, 2), Vector2(-21, -4)]), CLAY, 3)
			c.draw_line(Vector2(-19, -13), Vector2(-9, -3), CLAY.lightened(0.3), 4)
			for i in 5:
				Kit.disc(c, Vector2(-18 + i * 9, -22 - 4 * sin(i * 0.8) - lift * 0.15 * (i % 2)), 7, [STEW, RED, STEW, GREEN, STEW][i], 2)
		2:      # tapioca rolls with coconut and guava
			for i in 3:
				var p := Vector2(-16 + i * 16, -7) if i != 1 else Vector2(0, -21 - lift * 0.15)
				Kit.limb(c, p + Vector2(-9, 2), p + Vector2(9, -2), 9, 9, Color("fff4dc"), 2.5)
				Kit.disc(c, p + Vector2(11, -2), 5, Color("e0386a"), 1.5)
	if steam:
		c.draw_set_transform(at + Vector2(0, -lift), 0.0, Vector2(k, k))
		for i in 3:
			var pts := PackedVector2Array()
			for j in 6:
				pts.append(Vector2(-17 + i * 17 + sin(s.t * 0.14 + j * 0.9 + i * 2) * (2 + j * 1.5), -32 - j * 9 - (6 if i == 1 else 0)))
			c.draw_polyline(pts, Color(0.35, 0.25, 0.45, 0.45), 11)
			c.draw_polyline(pts, Color(1, 1, 1, 0.92), 6)
	c.draw_set_transform(Vector2.ZERO)

func _stack(c: CanvasItem, h: Dictionary) -> void:
	var i: int = h.slot
	var n: int = s.stacks[i].size()
	if n == 0:
		return
	var base: float = h.z + (167.0 if h.st == "guard" else 184.0)
	var x: float = h.x + (4.0 if h.st == "guard" else 11.0) * h.dir
	c.draw_line(Vector2(x - 14, h.y - base + 2), Vector2(x + 14, h.y - base + 2), Kit.INK, 11)
	c.draw_line(Vector2(x - 12, h.y - base + 2), Vector2(x + 12, h.y - base + 2), CREAM, 7)     # the rolled cloth of the baianas
	for k in n:
		var top := k == n - 1
		var bump: float = s.bump[i]
		var hop := 26.0 * absf(sin((20.0 - bump) * 0.32)) * bump / 20.0 if top else 0.0
		var dip := 5.0 * Kit.swell(bump / 20.0)
		_tray(c, Vector2(x + _sway(i, k), h.y - base - 5 - k * 19 + dip), s.stacks[i][k], clampf(float(s.lean[i]) * 0.014 * (k + 1), -0.5, 0.5), hop, 0.94, top)

func _table(c: CanvasItem) -> void:
	var y := TABLE.y
	Kit.shadow(c, Vector2(480, y + 6), 260)
	for x in [385.0, 575.0]:
		Kit.limb(c, Vector2(x, y - 50), Vector2(x, y + 2), 6, 5, Color("8a4a26"))
	var waiting := false
	for i in s.players:
		waiting = waiting or s.stacks[i].size() > 0
	var cloth := PackedVector2Array([Vector2(366, y - 58), Vector2(594, y - 58)])
	for i in 13:         # a scalloped lace hem, moved by the wind
		cloth.append(Vector2(594 - i * 19, y - 22 + (8 if i % 2 == 0 else 0) + 2.0 * sin(s.t * 0.05 + i)))
	Kit.shape(c, cloth, CREAM)
	for i in 12:
		var p := Vector2(376 + i * 19, y - 30 + 2.0 * sin(s.t * 0.05 + 11 - i))
		c.draw_circle(p, 4.5, Color("d7487c") if i % 2 == 0 else Color("2c9ec4"))
		c.draw_circle(p, 1.8, CREAM)
	# the top, seen a little from above: white cloth with a blue hem
	Kit.shape(c, PackedVector2Array([Vector2(374, y - 74), Vector2(586, y - 74), Vector2(598, y - 57), Vector2(362, y - 57)]), Color.WHITE)
	c.draw_line(Vector2(364, y - 60), Vector2(596, y - 60), Color("2c9ec4"), 3)
	c.draw_line(Vector2(380, y - 71), Vector2(580, y - 71), Color("e9eef7"), 3)
	if waiting:         # come here with it
		var hop := absf(sin(s.t * 0.11)) * 12
		var tip := Vector2(480, y - 92 - hop - (12 if s.served.size() > 6 else 0))
		Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-24, -24), tip + Vector2(-9, -24), tip + Vector2(-9, -44), tip + Vector2(9, -44), tip + Vector2(9, -24), tip + Vector2(24, -24)]), GOLD)
	for v in s.served:
		var slot: int = v.slot
		var col := slot % 6
		var row := slot / 6
		if row > 2:
			continue
		var u := Kit.ease_io(Kit.span(s.t, v.at, v.at + 18))
		var home := Vector2(392 + col * 35, y - 71 - row * 17)
		_tray(c, Vector2(v.x, v.y).lerp(home, u) + Vector2(0, -36 * Kit.swell(u)), v.food, 0.0, 10.0 * Kit.swell(Kit.span(s.t, v.at + 16, v.at + 28)), 0.6 + 0.3 * (1.0 - u), false)

func _draw_stove(c: CanvasItem) -> void:
	var v: Dictionary = s.stove
	var z := 0.0
	var sq: float = v.squash
	if v.hop >= 0:
		sq += 0.24 * Kit.swell(Kit.span(v.hop, 0, 15)) - 0.14 * Kit.swell(Kit.span(v.hop, 14, 28))
		z = 150.0 * Kit.swell(Kit.span(v.hop, 14, 50))
	if v.wind >= 0:
		sq += 0.2 * Kit.swell(Kit.span(v.wind, 0, 21))
	var asleep: bool = s.t > POT_LAND
	var swell: float = Kit.span(s.t, POT_OUT, POT_UP) if s.t < POT_UP else 0.0
	var x: float = v.x + (sin(s.t * 2.1) * (1.5 + 5 * swell) if not asleep else 0.0) + (sin(v.hurt * 1.9) * v.hurt * 0.4)
	var sag := 0.13 * Kit.ease_io(Kit.span(s.t, POT_LAND, POT_LAND + 40))
	var breath := 0.03 * sin(s.t * 0.07) if asleep else 0.02 * sin(s.t * 0.3)
	Kit.shadow(c, Vector2(v.x, STOVE_Y), 190, z)
	var side: float = v.side
	c.draw_set_transform(Vector2(x, STOVE_Y - z), float(v.lean) * 0.011 + sin(v.hop * 0.2) * 0.12 * float(v.hop >= 0) + sag * 0.5 * side, Vector2(1.0 + sq * 0.7 + swell * 0.2, 1.0 - sq + breath - sag + swell * 0.12))
	var skin := ENAMEL.lerp(Color("e8443a"), 0.75 * swell)
	if v.hurt > 13:
		skin = Color.WHITE
	# legs, claw feet
	for lx in [-62.0, 62.0]:
		Kit.limb(c, Vector2(lx, -22), Vector2(lx * 1.12, -5), 8, 6, IRON)
		Kit.limb(c, Vector2(lx * 1.12, -5), Vector2(lx * 1.12 + 9 * signf(lx), -4), 6, 4, IRON)
	# crooked chimney with smoke
	var puff := 1.0 + 0.2 * sin(s.t * 0.4)
	c.draw_polyline(PackedVector2Array([Vector2(-side * 52, -140), Vector2(-side * 54, -172), Vector2(-side * 74, -184)]), Kit.INK, 25)
	c.draw_polyline(PackedVector2Array([Vector2(-side * 52, -140), Vector2(-side * 54, -172), Vector2(-side * 72, -183)]), IRON.lightened(0.15), 18)
	for i in 4:
		var u := fposmod(s.t * 0.018 + i * 0.25, 1.0)
		c.draw_circle(Vector2(-side * (78 + 34 * u) + 5 * sin(u * 9 + i), -190 - 44 * u), (6 + 13 * u) * puff, Color(0.93, 0.9, 1.0, 0.75 * (1.0 - u)))
	var body := PackedVector2Array([Vector2(-72, -20), Vector2(-80, -30), Vector2(-84, -128), Vector2(-76, -140), Vector2(76, -140), Vector2(84, -128), Vector2(80, -30), Vector2(72, -20)])
	Kit.shape(c, body, skin, 4)
	c.draw_colored_polygon(PackedVector2Array([Vector2(52, -138), Vector2(74, -138), Vector2(82, -127), Vector2(78, -30), Vector2(70, -22), Vector2(56, -22)]), skin.darkened(0.25))
	c.draw_line(Vector2(-77, -126), Vector2(-74, -34), skin.lightened(0.45), 5)
	Kit.box(c, Rect2(-88, -148, 176, 11), CREAM)
	# burners and their flames
	for i in 3:
		var bx := -48.0 + i * 48.0
		c.draw_line(Vector2(bx - 16, -151), Vector2(bx + 16, -151), Kit.INK, 7)
		if not asleep:
			var tall: float = 17 + 9 * sin(s.t * 0.5 + i * 2) + 26 * swell + (18 if v.wind > 8 else 0)
			c.draw_colored_polygon(PackedVector2Array([Vector2(bx - 14, -152), Vector2(bx + 14, -152), Vector2(bx + 8, -152 - tall * 0.6), Vector2(bx + 3 * sin(s.t * 0.4 + i), -152 - tall), Vector2(bx - 8, -152 - tall * 0.55)]), Color("ff6a1f"))
			c.draw_colored_polygon(PackedVector2Array([Vector2(bx - 7, -152), Vector2(bx + 7, -152), Vector2(bx, -152 - tall * 0.55)]), GOLD)
	# eyes: two great knobs, brows of iron
	for e in [-1.0, 1.0]:
		var at := Vector2(e * 36, -108)
		Kit.disc(c, at, 21, CREAM, 4)
		if asleep or v.hurt > 0:
			var r := 9.0
			if asleep:
				c.draw_arc(at + Vector2(0, -3), 12, 0.3, PI - 0.3, 9, Kit.INK, 5)
			else:
				c.draw_line(at + Vector2(-r, -r), at + Vector2(r, r), Kit.INK, 6)
				c.draw_line(at + Vector2(-r, r), at + Vector2(r, -r), Kit.INK, 6)
		else:
			var look := Vector2(side * 8, -4 - 6 * float(v.wind > 6)) if s.t < POT_UP else Vector2(side * 7, -10)
			c.draw_circle(at + look, 9, Kit.INK)
			c.draw_circle(at + look + Vector2(-3, -3), 3, Color.WHITE)
			c.draw_line(at + Vector2(-e * 22, -10), at + Vector2(e * 20, -25), Kit.INK, 10)
	# the oven door is the mouth
	var open: float = 0.35 + 0.65 * Kit.swell(Kit.span(v.wind, 2, 27)) + 0.4 * swell
	if v.hop >= 0:
		open = 0.8
	if asleep:
		open = 0.5
	var h := 14.0 + 32.0 * minf(open, 1.15)
	Kit.box(c, Rect2(-56, -80, 112, h), Color("5b1020") if asleep else Color("d8361c"), 4)
	if not asleep:
		c.draw_rect(Rect2(-46, -80 + h * 0.45, 92, h * 0.55), Color("ff8a22"))
		c.draw_rect(Rect2(-32, -80 + h * 0.7, 64, h * 0.3), GOLD)
	for i in 7:
		var tx := -56.0 + i * 16.0
		c.draw_colored_polygon(PackedVector2Array([Vector2(tx, -81), Vector2(tx + 16, -81), Vector2(tx + 8, -81 + minf(13, h * 0.42))]), CREAM)
	if asleep:
		Kit.limb(c, Vector2(8 * side, -58), Vector2(20 * side, -22 + 3 * sin(s.t * 0.07)), 13, 11, Color("ff6f8e"))
	c.draw_line(Vector2(-50, -76 + h), Vector2(50, -76 + h), Kit.INK, 11)
	c.draw_line(Vector2(-47, -76 + h), Vector2(47, -76 + h), Color("e6ecf5"), 5)
	for i in mini(v.dents, 8):       # every pan sent home leaves its mark
		var d := Vector2(-66 + 132 * Kit.noise(i * 7 + 3), -124 + 92 * Kit.noise(i * 5 + 1))
		if absf(d.x) < 60.0:
			d.x = 68.0 * signf(d.x)
		c.draw_arc(d, 8, 0.4, 3.6, 8, Color(Kit.INK, 0.8), 4)
	c.draw_set_transform(Vector2.ZERO)
	if s.pot.st == "swell":          # the great pot squeezes out of the top
		var u := Kit.ease_io(swell)
		_great_pot(c, Vector2(x, STOVE_Y - 165 - 50 * u), 0.35 + 0.35 * u, sin(s.t * 1.3) * 0.12)

func _draw_pot(c: CanvasItem) -> void:
	var p: Dictionary = s.pot
	if p.st == "air":
		if s.t < POT_UP + 26:
			var u := Kit.span(s.t, POT_UP, POT_UP + 26)
			_great_pot(c, Vector2(lerpf(s.stove.x, 480, u * 0.5), STOVE_Y - 215 - 420 * u), 0.7 + 0.2 * u, u * 2.0)
		elif s.t > POT_LAND - 32:
			var u := Kit.span(s.t, POT_LAND - 32, POT_LAND)
			var y := lerpf(-190, POT_AT.y - 172, u * u)
			for i in 5:
				c.draw_line(Vector2(400 + i * 40, y - 150), Vector2(400 + i * 40, y - 250 - 40 * (i % 2)), Color(1, 1, 1, 0.6), 6)
			_great_pot(c, Vector2(480, y), 1.0, 0.0)
	elif p.st == "held" or p.st == "floor":
		var hop := 12.0 * absf(sin((s.t - POT_LAND - 26) * 0.13)) if s.t > POT_LAND + 26 else 0.0
		var rise := 40.0 * Kit.overshoot(Kit.span(s.t, POT_LAND + 14, POT_LAND + 34)) - 16.0 * Kit.swell(Kit.span(p.t, 0, 16))
		if p.st == "floor":
			hop = 0.0
			rise = 0.0
			Kit.shadow(c, POT_AT, 240)
		var y: float = POT_AT.y - (166.0 + rise + hop if p.st == "held" else -14.0)
		_great_pot(c, Vector2(480, y), 1.0, 0.07 * sin(p.t * 0.21) * (float(p.slosh) + 0.25))

## The clay pot of the feast; `at` is its underside.
func _great_pot(c: CanvasItem, at: Vector2, k: float, turn: float) -> void:
	var flash: bool = s.pot.st in ["held", "floor"] and s.pot.t < 2
	var clay := Color("ffe9c4") if flash else CLAY
	# the shared drawing, standing on its underside like the old pot, as wide (with its handles) and turned when it leans
	c.draw_set_transform(at, turn, Vector2(k, k))
	Kit.Art.put(c, "party", "big_pot", Vector2.ZERO, Color(1.6, 1.5, 1.3) if flash else Color.WHITE, 1.45)
	var jump: float = s.pot.slosh
	for i in 9:
		var up := jump * 60 * absf(sin(s.pot.t * 0.12 + i * 1.7))
		if up < 10.0:   # under the lid
			continue
		var p := Vector2(-76 + i * 19, -150 - 5 * sin(i * 0.4) - up - 3 * sin(s.t * 0.2 + i * 2))
		if i % 3 == 1:
			c.draw_arc(p, 11, 2.4, 6.6, 9, Kit.INK, 13)
			c.draw_arc(p, 11, 2.4, 6.6, 9, Color("ff6a4a"), 8)
		else:
			Kit.disc(c, p, 13, [RED, GREEN, CREAM][i % 3 if i % 2 == 0 else 1], 3)
	for i in 4:
		var pts := PackedVector2Array()
		for j in 7:
			pts.append(Vector2(-66 + i * 44 + sin(s.t * 0.12 + j * 0.8 + i * 2) * (3 + j * 2), -162 - j * 13))
		c.draw_polyline(pts, Color(0.35, 0.25, 0.45, 0.3), 17)
		c.draw_polyline(pts, Color(1, 1, 1, 0.85), 10)
	c.draw_set_transform(Vector2.ZERO)

func _draw_bit(c: CanvasItem, b: Dictionary) -> void:
	var u: float = float(b.t) / b.life
	var fade := 1.0 - Kit.span(u, 0.7, 1.0)
	var at := Vector2(b.x, b.y - b.z)
	if b.kind == "dust":
		c.draw_circle(at, b.size * (0.6 + u), Color(1.0, 0.86, 0.7, 0.6 * (1.0 - u)))
		return
	c.draw_set_transform(at, b.a, Vector2.ONE)
	var r: float = b.size
	if b.kind == "shard":
		c.draw_colored_polygon(PackedVector2Array([Vector2(-r - 3, -2), Vector2(r + 3, -7), Vector2(r * 0.5, r * 0.7 + 3)]), Color(Kit.INK, fade))
		c.draw_colored_polygon(PackedVector2Array([Vector2(-r + 2, -1), Vector2(r - 2, -4), Vector2(r * 0.4, r * 0.7 - 1)]), Color(1, 1, 1, fade))
	elif b.kind == "spark":
		var col: Color = [RED, GOLD, GREEN, Color("4ad0ff")][b.col]
		c.draw_colored_polygon(PackedVector2Array([Vector2(-r * 1.7, 0), Vector2(0, -r * 0.6), Vector2(r * 1.7, 0), Vector2(0, r * 0.6)]), Color(col, fade))
	else:
		c.draw_circle(Vector2.ZERO, r + 2.5, Color(Kit.INK, fade))
		c.draw_circle(Vector2.ZERO, r, Color(_food_col(b.col), fade))
		c.draw_circle(Vector2(-r * 0.3, -r * 0.3), r * 0.35, Color(1, 1, 1, 0.6 * fade))
	c.draw_set_transform(Vector2.ZERO)

## A small shrug, for the ending when the big last thing got away: the kit's fighter, drawn as Hero.draw draws it,
## with the shoulders up, the head a little sunk and both hands out, palms up. k goes 0 -> 1 -> 0.
func _shrug(c: CanvasItem, h: Dictionary, clock: int, k: float) -> void:
	Kit.shadow(c, Vector2(h.x, h.y), 78, h.z)
	var breath := sin(clock * 0.09 + h.slot) * 1.5
	var hip := Vector2(-2, 86)
	var chest := Vector2(3, 134 + breath + 4.0 * k)
	var head := Vector2(9 + 3.0 * k, 163 + breath - 3.0 * k)
	var hand_a := Vector2(34, 128).lerp(Vector2(52, 146), k)
	var hand_b := Vector2(24, 116).lerp(Vector2(-34, 144), k)
	var foot_a := Vector2(20, 7)
	var foot_b := Vector2(-22, 7)
	var cloth: Color = Hero.CLOTH[h.slot]
	var trim: Color = Hero.TRIM[h.slot]
	var skin := Color("d9a074")
	var dark := cloth.darkened(0.35)
	c.draw_set_transform(Vector2(h.x, h.y - h.z), 0.0, Vector2(h.dir, 1))
	hip = Vector2(hip.x, -hip.y)
	chest = Vector2(chest.x, -chest.y)
	head = Vector2(head.x, -head.y)
	hand_a = Vector2(hand_a.x, -hand_a.y)
	hand_b = Vector2(hand_b.x, -hand_b.y)
	foot_a = Vector2(foot_a.x, -foot_a.y)
	foot_b = Vector2(foot_b.x, -foot_b.y)
	var elbow_b := Kit.joint(chest + Vector2(-9, 3), hand_b, 35, 35, -1)
	Kit.limb(c, chest + Vector2(-9, 3), elbow_b, 9, 8, skin.darkened(0.18))
	Kit.limb(c, elbow_b, hand_b, 8, 7, skin.darkened(0.18))
	Kit.disc(c, hand_b, 10, trim.darkened(0.2))
	var knee_b := Kit.joint(hip + Vector2(-7, 0), foot_b, 43, 43, 1)
	Kit.limb(c, hip + Vector2(-7, 0), knee_b, 14, 11, dark.darkened(0.2))
	Kit.limb(c, knee_b, foot_b, 11, 8, dark.darkened(0.2))
	Kit.limb(c, foot_b, foot_b + Vector2(13, 1), 8, 6, trim.darkened(0.25))
	var knee_a := Kit.joint(hip + Vector2(6, 0), foot_a, 43, 43, 1)
	Kit.limb(c, hip + Vector2(6, 0), knee_a, 15, 12, dark)
	Kit.limb(c, knee_a, foot_a, 12, 8, dark)
	Kit.limb(c, foot_a, foot_a + Vector2(14, 1), 8, 6, trim)
	Kit.limb(c, hip, chest, 16, 21, cloth)
	c.draw_line(hip + Vector2(-15, -5), hip + Vector2(15, -5), trim, 6)
	var wave := sin(clock * 0.17) * 6
	for i in 2:
		var tail := PackedVector2Array([head + Vector2(-15, -5), head + Vector2(-29, 1 + i * 7 - wave * 0.4), head + Vector2(-43, 7 + i * 9 - wave)])
		c.draw_polyline(tail, Kit.INK, 8)
		c.draw_polyline(tail, trim, 4)
	Kit.limb(c, chest + Vector2(2, -12), head, 7, 7, skin)
	Kit.disc(c, head, 17, skin)
	c.draw_line(head + Vector2(-17, -5), head + Vector2(17, -7), trim, 7)
	var elbow_a := Kit.joint(chest + Vector2(7, 3), hand_a, 35, 35, -1)
	Kit.limb(c, chest + Vector2(7, 3), elbow_a, 10, 9, skin)
	Kit.limb(c, elbow_a, hand_a, 9, 8, skin)
	Kit.disc(c, hand_a, 11, trim)
	c.draw_set_transform(Vector2.ZERO)

func make_sounds() -> Dictionary:
	return {
		"clang": Synth.mix([Synth.tone(612, 606, 0.9, 0.34), Synth.tone(1487, 1480, 0.7, 0.24), Synth.tone(2391, 2380, 0.4, 0.18), Synth.hiss(0.04, 0.5, 0.1)]),
		"dent": Synth.mix([Synth.tone(180, 70, 0.22, 0.6, "triangle"), Synth.tone(910, 890, 0.3, 0.16, "square"), Synth.hiss(0.12, 0.4, 0.4)]),
		"drop": Synth.after(Synth.after(Synth.tone(820, 800, 0.2, 0.22), Synth.tone(840, 815, 0.16, 0.17), 0.13), Synth.tone(860, 850, 0.2, 0.1), 0.23),
		"bonk": Synth.mix([Synth.tone(330, 120, 0.2, 0.5, "triangle"), Synth.tone(1100, 1080, 0.35, 0.18)]),
		"catch": Synth.after(Synth.mix([Synth.tone(300, 420, 0.09, 0.4), Synth.hiss(0.04, 0.25, 0.3)]), Synth.tone(640, 760, 0.12, 0.3, "triangle"), 0.09),
		"splat": Synth.mix([Synth.hiss(0.24, 0.5, 0.75), Synth.tone(170, 60, 0.16, 0.4)]),
		"serve": Synth.after(Synth.after(Synth.tone(659, 659, 0.12, 0.28, "triangle"), Synth.tone(831, 831, 0.12, 0.28, "triangle"), 0.08), Synth.tone(988, 988, 0.35, 0.3, "triangle"), 0.16),
		"whoosh": Synth.mix([Synth.hiss(0.26, 0.35, 0.6), Synth.tone(170, 520, 0.2, 0.25)]),
		"spring": Synth.tone(140, 560, 0.35, 0.35, "triangle"),
		"thud": Synth.mix([Synth.tone(95, 38, 0.32, 0.8), Synth.hiss(0.18, 0.4, 0.8), Synth.tone(700, 690, 0.12, 0.1, "square")]),
		"rumble": Synth.mix([Synth.hiss(1.1, 0.35, 0.92), Synth.tone(60, 190, 1.1, 0.45, "saw", 0.4)]),
		"boom": Synth.mix([Synth.tone(130, 30, 0.6, 0.8), Synth.hiss(0.5, 0.6, 0.7)]),
		"whistle": Synth.tone(1900, 480, 1.15, 0.25, "sine", 0.2),
		"gong": Synth.mix([Synth.tone(98, 94, 1.4, 0.6), Synth.tone(262, 258, 1.2, 0.3), Synth.tone(417, 410, 0.9, 0.2), Synth.hiss(0.2, 0.5, 0.6)]),
		"spark": Synth.mix([Synth.hiss(0.3, 0.3, 0.3), Synth.tone(900, 300, 0.2, 0.15)]),
		"cheer": Synth.after(Synth.after(Synth.mix([Synth.tone(523, 523, 0.2, 0.25, "square"), Synth.tone(659, 659, 0.2, 0.2, "square")]), Synth.mix([Synth.tone(587, 587, 0.2, 0.25, "square"), Synth.tone(740, 740, 0.2, 0.2, "square")]), 0.16), Synth.mix([Synth.tone(784, 784, 0.9, 0.28, "square"), Synth.tone(988, 988, 0.9, 0.2, "square"), Synth.tone(392, 392, 0.9, 0.25, "triangle")]), 0.32),
	}
