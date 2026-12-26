extends "res://kit/piece.gd"
## RUNAWAY CHEESE. A colonial cheese cart from the hills has broken at the top of a cobbled slope beside the Gasometro, its
## tailgate hangs open, and the wheels of cheese roll down into the street, one after the other. Behind them, standing in the
## cart from the first second, the giant wheel waits.
##
## Storyboard (the whole world stands still during a hit-stop)
##  0.0-0.8 s  crack: the tailgate snaps open and swings on one hinge. Splinters, dust. The giant wheel is already in the cart.
##  0.8 s      the first wheel creaks at the lip of the cart and rocks there for half a second, its shadow on the cobbles below.
##             Every wheel does this before it comes: nothing arrives without its creak, its shadow and its thud.
##  1-7 s      STEP 1: small yellow wheels, one at a time, slow. A kick (low, it is a small thing) stops it 4 ticks, white and
##             squashed on the foot, then it hops back and rolls UP the street, up the slope, and drops into the cart: plop, +100.
##             A wheel nobody kicks bumps the shins, hops back, wobbles like a coin with the wobble getting faster, and falls flat.
##  7-14 s     STEP 2 (the cart lurches, a board cracks): big red-waxed wheels too, heavier. Jump them. A big one that meets a
##             fighter on the ground knocks him back. A kick on a big one only bonks.
##  14-18.5 s  STEP 3 (the cart lurches again): trains. A big one with a small one close behind it, two small ones in a row.
##             A wheel kicked back up the street meets the next one coming down: clack, TCHE!, the small one is flipped into the
##             cart too (+200), a big one is knocked over and falls flat (+300).
##  19-20 s    the cart creaks and shakes, the giant rocks in it.
##  20 s       the cart tips, the giant rolls over the lip, drops on the slope: BOOM, the street jumps, dust. It is taller than a
##             fighter and rolls down, faster and faster.
##  21-25 s    stand in front of it and push (hold toward it): body flat as a plank, back leg straight, feet scraping and leaving
##             skid marks, legs trembling. Punches and kicks take more speed off it, each with a heavy thump. A number above it
##             counts what has been taken off: the wheel is worth as much as it was slowed down.
##             Stopped: it rocks back and forth on the spot, starts to wobble, faster, and falls flat on its back. BAH!
##             Not stopped: it rolls out of the street with what it is worth so far.
##  then       a cheer of up to three seconds.
##
## Rolling always matches distance: on the ground the angle of every wheel is moved by the path it rolled (on the slope the
## path is longer than the step in x). In the air it keeps the spin it had.
const GRAV := 0.45
const PEEK := 30
const STEP2 := 420
const STEP3 := 840
const LAST_SPAWN := 1110
const CREAK_AT := 1140
const GIANT_AT := 1200
const WAY_ROUND := 482.0          # the depth at which they walk round the fallen giant
const PLAY_MAX := 1740
const ENDING := 170
const RAMP_FOOT := 700.0
const RAMP_TOP := 810.0
const RAMP_H := 70.0
const SLOPE_LEN := 1.185          # path length on the slope for one px of x
const HERO_MAX_X := 685.0
const CART_X := 882.0
const CART_Y := 400.0
const AXLE_UP := 42.0
const TILT := -0.10
const TAIL_X := 824.0
const TAIL_Z := 47.0
const SMALL_R := 21.0
const BIG_R := 32.0
const GR := 100.0                 # the giant: 200 px, taller than a fighter (182)
const GIANT_X := 868.0
const GIANT_Y := 420.0
const ASIDE := 12                 # ticks of the side step of a fighter squeezed against the end of the street
const GUARD_LEAST := 1.0          # a guard cannot slow the giant below this
const PUSH_GAP := 50.0            # a pusher stands this far before the face of the giant
const LANES := [374.0, 404.0, 436.0, 466.0]

const PASTE := Color("f4d06a")
const RIND := Color("c9862f")
const HOLE := Color("cf9d38")
const WAX := Color("c23a2b")
const WAX_DARK := Color("7d2018")
const AGED := Color("e9b54e")
const AGED_RIND := Color("a8642a")
const WOOD := Color("a0643a")
const WOOD_DARK := Color("6a3c24")
const CART_RED := Color("b83a2e")
const FLAG_GREEN := Color("2e8b4e")
const FLAG_RED := Color("c8312c")
const FLAG_YELLOW := Color("f2c230")
const STONE := Color("8a7686")
const STONE_DARK := Color("5b4b60")
const STONE_LIT := Color("c99b84")
const DUST := Color("cdb7a6")
const GOLD := Color("ffcf3f")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Runaway cheese", "city": "porto_alegre", "seconds": 27}

func start() -> void:
	s.wheels = []
	s.bits = []         # dust, crumbs, splinters: {k, x, y, z, vx, vy, vz, a, va, t, life, n}
	s.pops = []         # numbers and shouts: {x, y, t, txt, size, gold}; txt "" is a hit burst
	s.skids = []        # skid marks of the pushers: [x0, x1, y]
	s.skid_now = [-1, -1]
	s.push = [false, false]
	s.lean = [0.0, 0.0]   # how far each fighter leans into the giant, 0 to 1: the body goes into the push and comes out of it
	s.hold = 0
	s.shake = 0
	s.next_id = 0
	s.next_spawn = 50
	s.queue = []        # followers of a train: {at, k, lane, spd}
	s.in_cart = 8
	s.pile_bump = 0
	s.cart_tilt = 0.0   # extra tilt of the cart, grows at each step
	s.cart_jolt = 0
	s.gate = 0.0        # angle of the tailgate
	s.gate_v = 0.0
	s.end_t = -1
	s.end_done = false   # a hit-stop may cover the tick of an event: every event is ">=" with its own flag
	s.crack_done = false
	s.steps_done = 0
	s.creaks = 0         # creaks of the warning already heard
	s.aside = [[0, 0.0, 0.0], [0, 0.0, 0.0]]   # a side step out of the way of the giant: [ticks left, from y, to y]
	s.places = []       # where each player cheers at the end
	s.giant = {"st": "cart", "x": GIANT_X, "y": CART_Y, "z": 55.0, "vx": 0.0, "vz": 0.0, "a": 0.4, "spin": 0.0, "t": 0, "hit": 0,
		"squash": 0.0, "pts": 0.0, "slot_pts": [0.0, 0.0], "r": GR}
	s.heroes[0].x = 330.0
	s.heroes[0].y = 420.0
	s.heroes[0].dir = 1
	if s.players > 1:
		s.heroes[0].x = 250.0
		s.heroes[0].y = 400.0
		s.heroes[1].x = 470.0
		s.heroes[1].y = 445.0
		s.heroes[1].dir = 1

# ---------------------------------------------------------------- the ground

static func rh(x: float) -> float:
	return clampf((x - RAMP_FOOT) / (RAMP_TOP - RAMP_FOOT), 0.0, 1.0) * RAMP_H

static func on_slope(x: float) -> bool:
	return x > RAMP_FOOT and x < RAMP_TOP

# ---------------------------------------------------------------- tick

func tick(inputs: Array) -> void:
	for list in [s.pops, s.bits]:
		for p in list:
			p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	s.shake = maxi(s.shake - 1, 0)
	s.cart_jolt = maxi(s.cart_jolt - 1, 0)
	s.pile_bump = maxi(s.pile_bump - 1, 0)
	_bits()
	if s.hold > 0:
		s.hold -= 1
		return
	if s.end_t < 0 and s.t >= PLAY_MAX:
		s.end_t = s.t
	var over: bool = s.end_t >= 0 and s.t >= s.end_t
	if over and not s.end_done:
		s.end_done = true
		play("bell")
		play("cheer")
		_places()
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		Hero.step(h, _walk_home(i) if over else int(inputs[i]) if s.aside[i][0] == 0 else 0)
		if s.aside[i][0] > 0:
			s.aside[i][0] -= 1
			h.y = lerpf(s.aside[i][1], s.aside[i][2], Kit.ease_io(1.0 - float(s.aside[i][0]) / ASIDE))
		h.x = minf(h.x, HERO_MAX_X)
	_gate()
	_spawn()
	for w in s.wheels:
		_wheel(w)
	s.wheels = s.wheels.filter(func(w): return w.st != "gone")
	if not over:
		_kicks()
		_knocks()
		_bumps()
	_giant(inputs, over)
	for i in s.players:
		var l: float = s.lean[i]
		s.lean[i] = minf(l + 0.16, 1.0) if s.push[i] else maxf(l - 0.07, 0.0)

## Each player gets a place of their own for the cheer, so two fighters never stand inside each other:
## either side of the flat giant, or side by side along the street. They walk there, then raise the arms.
func _places() -> void:
	var g: Dictionary = s.giant
	var xs: Array = []
	for h in s.heroes:
		xs.append(float(h.x))
	if s.players == 1:
		s.places = [[clampf(xs[0], 60.0, HERO_MAX_X), float(s.heroes[0].y)]]
		if g.st in ["wobble", "flat"] and absf(xs[0] - g.x) < GR + 50.0:
			s.places[0][0] = g.x - GR - 60.0 if g.x - GR - 60.0 > 60.0 else g.x + GR + 60.0
		return
	var a: float
	var b: float
	if g.st in ["wobble", "flat"]:   # both on the near side of the flat wheel, one behind the other, never walking through it
		a = g.x - GR - 30.0
		b = g.x - GR - 100.0
		if b < 60.0:
			a = g.x + GR + 30.0
			b = g.x + GR + 100.0
	else:
		var mid := clampf((xs[0] + xs[1]) * 0.5, 140.0, HERO_MAX_X - 70.0)
		a = mid + 70.0
		b = mid - 70.0
	var back_first: bool = float(s.heroes[0].y) <= float(s.heroes[1].y)   # whoever is further back keeps the back place
	s.places = [[a if back_first else b, 392.0 if back_first else 452.0], [b if back_first else a, 452.0 if back_first else 392.0]]

func _walk_home(i: int) -> int:
	var h: Dictionary = s.heroes[i]
	if h.st == "cheer" or s.places.size() <= i:
		return 0
	var aim: Array = s.places[i]
	var out := 0
	var g: Dictionary = s.giant
	if g.st in ["wobble", "flat"] and (float(h.x) - g.x) * (float(aim[0]) - g.x) < 0.0 and absf(float(h.x) - float(aim[0])) > 8.0:
		var past: bool = (float(aim[0]) - float(h.x)) * (float(h.x) - g.x) > 0.0
		if not past and (float(h.y) >= WAY_ROUND - 4.0 or absf(float(h.x) - g.x) > GR + 60.0):   # the giant lies in between: round it, on the near side
			out = Kit.RIGHT if float(aim[0]) > float(h.x) else Kit.LEFT
		if float(h.y) < WAY_ROUND - 4.0:
			out |= Kit.DOWN
		return out
	if g.st in ["wobble", "flat"] and absf(float(h.x) - g.x) < GR + 20.0 and absf(float(aim[0]) - float(h.x)) > 4.0:   # past the middle: clear of it first, then into depth
		return Kit.RIGHT if float(aim[0]) > float(h.x) else Kit.LEFT
	if absf(float(aim[0]) - float(h.x)) > 4.0:
		out |= Kit.RIGHT if float(aim[0]) > float(h.x) else Kit.LEFT
	if absf(float(aim[1]) - float(h.y)) > 4.0:
		out |= Kit.DOWN if float(aim[1]) > float(h.y) else Kit.UP
	if h.st in ["idle", "walk"] and (out == 0 or s.t - int(s.end_t) > 110):
		Hero.cheer(h)
		return 0
	return out

func _bits() -> void:
	for b in s.bits:
		b.x += b.vx
		b.y += b.vy
		if b.k == "dust":
			b.vx *= 0.9
			b.vy *= 0.9
			b.z += b.vz
			b.vz *= 0.9
		else:
			b.vz -= 0.4
			b.z += b.vz
			b.a += b.va
			if b.z < 0.0:
				b.z = 0.0
				b.vz *= -0.3
				b.vx *= 0.5
				b.va *= 0.5
	s.bits = s.bits.filter(func(b): return b.t < b.life)

func _dust(x: float, y: float, z: float, n: int, spread: float, size: float) -> void:
	for i in n:
		if s.bits.size() > 110:
			return
		var a := rand_float(0.0, TAU)
		s.bits.append({"k": "dust", "x": x + cos(a) * spread * 0.3, "y": y + sin(a) * 4.0, "z": z, "vx": cos(a) * rand_float(0.6, 1.6) * spread * 0.1,
			"vy": sin(a) * rand_float(0.1, 0.4), "vz": rand_float(0.2, 1.0), "a": 0.0, "va": 0.0, "t": 0, "life": rand_int(22, 36),
			"n": size * rand_float(0.7, 1.3)})

func _chips(k: String, x: float, y: float, z: float, n: int, dir: float, power: float) -> void:
	for i in n:
		if s.bits.size() > 110:
			return
		s.bits.append({"k": k, "x": x, "y": y + rand_float(-6, 6), "z": z, "vx": dir * rand_float(0.5, power) + rand_float(-1.5, 1.5),
			"vy": rand_float(-0.3, 0.3), "vz": rand_float(2.0, 6.5), "a": rand_float(0, TAU), "va": rand_float(-0.4, 0.4), "t": 0,
			"life": rand_int(40, 70), "n": rand_float(3.0, 6.0) if k == "crumb" else rand_float(10.0, 20.0)})

func _pop(x: float, y: float, txt: String, size: int, gold := false) -> void:
	s.pops.append({"x": x, "y": y, "t": 0, "txt": txt, "size": size, "gold": gold})

## The tailgate swings on its hinge like a pendulum and slowly settles.
func _gate() -> void:
	if s.t >= 12 and not s.crack_done:
		s.crack_done = true
		play("crack")
		s.gate_v = 0.16
		s.cart_jolt = 8
		_chips("chip", 834.0, CART_Y, 50.0, 7, -1.0, 3.0)
		_dust(830.0, CART_Y, 0.0, 6, 40.0, 16.0)
	if (s.steps_done == 0 and s.t >= STEP2) or (s.steps_done == 1 and s.t >= STEP3):
		s.steps_done += 1
		play("crack")
		s.cart_tilt -= 0.025
		s.cart_jolt = 10
		s.gate_v += 0.09
		_chips("chip", 870.0 + rand_float(-20, 30), CART_Y, 60.0, 5, -1.0, 2.5)
	if s.t >= 12:
		s.gate_v += (1.25 - s.gate) * 0.02
		s.gate_v *= 0.93
		s.gate += s.gate_v

func _spawn() -> void:
	for q in s.queue:
		if s.t >= int(q.at):
			_new_wheel(q.k, q.lane, q.spd, 12)
	s.queue = s.queue.filter(func(q): return s.t < int(q.at))   # spawned above, even if a hit-stop covered its tick
	if s.t < s.next_spawn or s.t >= LAST_SPAWN:
		return
	var lane: float = LANES[rand_int(0, LANES.size() - 1)]
	var gap := 0
	if s.t < STEP2:
		_new_wheel("small", lane, rand_float(2.2, 2.6), PEEK)
		gap = rand_int(80, 95)
	elif s.t < STEP3:
		var big := rand_int(1, 10) <= 4
		_new_wheel("big" if big else "small", lane, rand_float(2.6, 3.1) if not big else rand_float(2.5, 2.9), PEEK)
		gap = rand_int(62, 76)
	else:
		var pattern := rand_int(0, 2)
		var spd := rand_float(2.9, 3.4)
		if pattern == 0:      # a big one, a small one behind it
			_new_wheel("big", lane, spd - 0.3, PEEK)
			s.queue.append({"at": s.t + 34, "k": "small", "lane": lane, "spd": spd - 0.3})
			gap = rand_int(82, 92)
		elif pattern == 1:    # two small ones in a row
			_new_wheel("small", lane, spd, PEEK)
			s.queue.append({"at": s.t + 32, "k": "small", "lane": lane, "spd": spd})
			gap = rand_int(76, 86)
		else:
			_new_wheel("big", lane, spd - 0.2, PEEK)
			gap = rand_int(55, 65)
	if s.players > 1:
		gap = int(gap * 0.72)
	s.next_spawn = s.t + gap

func _new_wheel(k: String, lane: float, spd: float, peek: int) -> void:
	var r: float = SMALL_R if k == "small" else BIG_R
	s.next_id += 1
	s.in_cart = maxi(s.in_cart - 1, 0)
	s.wheels.append({"id": s.next_id, "k": k, "r": r, "x": TAIL_X, "y": CART_Y, "z": TAIL_Z, "vx": 0.0, "vy": 0.0,
		"vz": 0.0, "a": rand_float(0, TAU), "spin": 0.0, "st": "peek", "t": 0, "peek": peek, "hit": 0, "squash": 0.0, "lane": lane,
		"spd": spd, "by": -1, "seed": rand_int(0, 9999), "fly": {}, "stack": 0.0})
	play("creak")

func _wheel(w: Dictionary) -> void:
	w.t += 1
	w.hit = maxi(w.hit - 1, 0)
	w.squash *= 0.8
	match w.st:
		"peek":   # it rocks on the lip of the cart before it lets go
			var u: float = float(w.t) / w.peek
			var x: float = TAIL_X - sin(w.t * 0.42) * 5.0 * u
			w.a += (x - w.x) / w.r
			w.x = x
			if w.t >= w.peek:
				w.st = "roll"
				w.t = 0
				w.vx = -1.3
				w.vz = 1.2
				w.spin = w.vx / w.r
		"fly":
			var f: Dictionary = w.fly
			var u: float = minf(float(w.t) / f.T, 1.0)
			w.a += w.spin
			w.x = lerpf(f.x0, f.x1, u)
			w.y = lerpf(f.y0, f.y1, u)
			w.z = lerpf(f.z0, f.z1, u) + f.H * 4.0 * u * (1.0 - u)   # absolute height in this state
			if u >= 1.0:
				w.st = "gone"
				s.in_cart += 1
				s.pile_bump = 10
				s.cart_jolt = maxi(s.cart_jolt, 4)
				play("plop")
				if w.by >= 0:
					s.score[w.by] += 100
					_pop(TAIL_X - 70.0, CART_Y - RAMP_H - 60.0, "+100", 26)
				_chips("crumb", w.x, CART_Y, 60.0, 4, 0.0, 1.5)
		"flat":
			pass
		_:
			_roll(w)

func _roll(w: Dictionary) -> void:
	var grounded: bool = w.z <= 0.01 and w.vz <= 0.0
	if grounded:
		if w.st == "wobble":
			w.vx *= 0.92
		elif on_slope(w.x):
			w.vx -= 0.09
		elif w.st == "roll" and w.x < RAMP_FOOT:
			w.vx += (-float(w.spd) - w.vx) * 0.03
		elif w.st == "back":
			w.vx *= 0.998
	if w.st == "back" and on_slope(w.x):
		w.vx = maxf(w.vx, 3.0)
	if w.st == "roll" and w.y != w.lane and w.x < RAMP_TOP + 4.0:   # it finds its lane on the way down
		w.vy = clampf((w.lane - w.y) * 0.05, -1.1, 1.1)
		if absf(w.lane - w.y) < 0.6:
			w.y = w.lane
			w.vy = 0.0
	else:
		w.vy = 0.0
	var was_slope := on_slope(w.x)
	w.x += w.vx
	w.y += w.vy
	if not grounded or w.vz > 0.0:
		w.vz -= GRAV
		w.z += w.vz
		w.a += w.spin
		if w.z <= 0.0:
			w.z = 0.0
			if w.vz < -2.4:
				w.vz = -w.vz * 0.35
				w.squash = minf(absf(w.vz) * 0.06, 0.3)
				play("thud" if w.k == "small" else "thump")
				_dust(w.x, w.y, rh(w.x), 3 if w.k == "small" else 6, w.r * 2.0, w.r * 0.6)
				if w.st == "roll" and w.x > RAMP_FOOT and w.vx < 0.0:
					play("roll")
			else:
				w.vz = 0.0
	else:
		var path: float = w.vx * (SLOPE_LEN if was_slope or on_slope(w.x) else 1.0)
		w.a += path / w.r
		w.spin = path / w.r
		if absf(w.vx) > 2.6 and (s.t + int(w.id) * 7) % 9 == 0 and w.x < RAMP_FOOT:
			_dust(w.x - signf(w.vx) * w.r * 0.6, w.y, 0.0, 1, w.r, w.r * 0.35)
	if w.st == "wobble" and w.t >= 46:
		w.st = "flat"
		w.t = 0
		w.vx = 0.0
		w.squash = 0.35
		w.stack = 0.0
		for o in s.wheels:   # it falls on a wheel already lying there: a pile of cheese
			if o.st == "flat" and o.id != w.id and absf(o.x - w.x) < (o.r + w.r) * 0.8 and absf(o.y - w.y) < 22.0:
				w.stack = maxf(w.stack, float(o.stack) + o.r * 0.55)
		play("flop")
		_dust(w.x, w.y, rh(w.x) + w.stack, 8, w.r * 3.0, w.r * 0.7)
	if w.st == "back":
		for h in s.heroes:   # it hops over the feet of whoever is in the way
			if w.z < 2.0 and absf(float(h.y) - w.y) < 24.0 and float(h.x) - w.x > 0.0 and float(h.x) - w.x < 44.0 and float(h.z) < 30.0:
				w.vz = 5.0
		if w.x >= TAIL_X - 14.0:
			_to_cart(w, 18, 34.0)
	if w.x < -70.0 or w.x > 1000.0:
		w.st = "gone"

func _to_cart(w: Dictionary, ticks: int, high: float) -> void:
	var z0: float = rh(w.x) + w.z
	w.fly = {"x0": w.x, "y0": w.y, "z0": z0, "x1": 868.0 + rand_float(-14, 20), "y1": CART_Y, "z1": RAMP_H + 52.0, "T": float(ticks), "H": high}
	w.spin = 0.18 * signf(w.fly.x1 - w.x)
	w.st = "fly"
	w.t = 0

# ---------------------------------------------------------------- blows, knocks, bumps

## Both players may kick the same wheel on the same tick: collect who touches it, then a fair draw says whose it is,
## so the first in the loop does not always win. Each player kicks one wheel per tick at most.
func _kicks() -> void:
	var used := [false, false]
	for w in s.wheels:
		if w.st != "roll" or w.x > RAMP_FOOT + 30.0:
			continue
		var got: Array = []
		for i in s.players:
			if used[i]:
				continue
			var hh: Dictionary = s.heroes[i]
			if Hero.touches(hh, w, w.x, w.y, w.r, w.z, w.z + w.r * 2.0) != "":
				got.append(i)
		if got.is_empty():
			continue
		var who: int = got[0] if got.size() == 1 else got[rand_int(0, got.size() - 1)]
		used[who] = true
		var h: Dictionary = s.heroes[who]
		w.hit = 6
		w.squash = 0.35
		s.hold = 4
		s.shake = 4
		var at := Vector2(w.x - h.dir * w.r * 0.7, w.y - w.z - w.r)
		s.pops.append({"x": at.x, "y": at.y, "t": 0, "txt": "", "size": 0, "gold": false})
		if w.k == "big":
			play("bonk")
			continue
		play("kick")
		_chips("crumb", w.x, w.y, w.z + w.r, 4, float(h.dir), 3.0)
		if h.dir > 0:
			w.st = "back"
			w.by = h.slot
			w.vx = 8.2
			w.vz = 5.5
			w.spin = 0.45
		else:
			w.vx = -7.0
			w.vz = 5.0
			w.spd = 7.0
		w.t = 0

func _knocks() -> void:
	for b in s.wheels:
		if b.st != "back" or b.z > 40.0:
			continue
		for w in s.wheels:
			if w.st != "roll" or w.id == b.id:
				continue
			if absf(b.y - w.y) > 26.0 or absf(b.x - w.x) > b.r + w.r - 4.0 or absf(b.z - w.z) > w.r * 2.0:
				continue
			w.hit = 6
			b.hit = 6
			s.hold = 5
			s.shake = 6
			play("knock")
			var mid := Vector2((b.x + w.x) * 0.5, (b.y + w.y) * 0.5 - rh(w.x) - w.z - w.r)
			s.pops.append({"x": mid.x, "y": mid.y, "t": 0, "txt": "", "size": 0, "gold": false})
			if w.k == "small":
				s.score[b.by] += 200
				w.by = b.by
				_to_cart(w, 40, 120.0)
				_pop(mid.x, mid.y - 30.0, "TCHE! +200", 26, true)
				b.vx *= 0.85
				b.vz = 3.0
			else:
				s.score[b.by] += 300
				w.st = "wobble"
				w.t = 0
				w.vx = 1.8
				w.vz = 3.0
				_pop(mid.x, mid.y - 30.0, "TCHE! +300", 30, true)
				b.vx = 5.5
				b.vz = 6.5
			_chips("crumb", mid.x, w.y, w.z + w.r, 6, 0.0, 2.5)
			break

func _bumps() -> void:
	for w in s.wheels:
		if w.st != "roll" or w.vx >= 0.0 or w.z > 10.0 or w.x > RAMP_FOOT:
			continue
		var bonked := false      # a big one goes through everybody in its way, and loses speed once
		for h in s.heroes:
			if h.blink > 0 or h.st in ["down", "cheer"]:
				continue
			if absf(float(h.y) - w.y) > 24.0 or absf(float(h.x) - w.x) > w.r * 0.7 + 10.0 or float(h.z) > w.r * 2.0 - 14.0:
				continue
			if w.k == "big":
				Hero.hurt(h, 0, w.x)
				play("bonk")
				if not bonked:
					w.vx *= 0.85
					w.vz = 2.5
				bonked = true
				s.hold = 3
				s.shake = 5
				s.pops.append({"x": float(h.x) + 10.0, "y": float(h.y) - 50.0, "t": 0, "txt": "", "size": 0, "gold": false})
			else:   # it hits the shins, hops back and loses its way
				play("tok")
				w.st = "wobble"
				w.t = 0
				w.vx = 2.8
				w.vz = 3.6
				break

# ---------------------------------------------------------------- the giant

func _giant(inputs: Array, over: bool) -> void:
	var g: Dictionary = s.giant
	g.t += 1
	g.hit = maxi(g.hit - 1, 0)
	g.squash *= 0.85
	s.push = [false, false]
	match g.st:
		"cart":
			if s.t >= CREAK_AT + 22 * int(s.creaks) and s.t < GIANT_AT:
				s.creaks += 1
				play("creak")
				s.cart_jolt = 6
			if s.t >= GIANT_AT:
				g.st = "drop"
				g.t = 0
				play("crack")
				s.cart_jolt = 14
				_chips("chip", 860.0, CART_Y, 60.0, 8, -1.0, 3.0)
		"drop":   # it rolls over the bed of the tipping cart, then off the lip
			var nx: float = GIANT_X - (GIANT_X - TAIL_X + 1.0) * Kit.ease_in(Kit.span(g.t, 0, 30))
			g.a += (nx - g.x) / GR
			g.vx = nx - g.x
			g.x = nx
			g.z = lerpf(55.0, TAIL_Z, Kit.span(g.t, 0, 30))
			g.y = lerpf(CART_Y, GIANT_Y, Kit.span(g.t, 0, 30))   # it must reach its lane before it rolls: the pushers and the bot aim at GIANT_Y
			if g.t >= 30:
				g.st = "roll"
				g.t = 0
				g.vx = -2.0
				g.spin = g.vx / GR
		"roll":
			_giant_roll(g, inputs, over)
		"hold":   # stopped: it rocks on the spot before it goes over
			_pushers(g, inputs, over, false)
			if g.t >= 24:
				g.st = "wobble"
				g.t = 0
		"wobble":
			if g.t >= 54:
				g.st = "flat"
				g.t = 0
				play("boom")
				s.shake = 18
				s.hold = 4
				_dust(g.x, g.y - 30.0, 0.0, 16, GR * 2.4, 34.0)
				_chips("crumb", g.x, g.y, 40.0, 10, 0.0, 4.0)
				_pop(480.0, 200.0, "BAH!", 76, true)
				_pop(480.0, 268.0, "+%d" % int(g.pts), 44, true)
				if s.end_t < 0:
					s.end_t = s.t + 26
		_:
			pass

func _giant_roll(g: Dictionary, inputs: Array, over: bool) -> void:
	var grounded: bool = g.z <= 0.01 and g.vz <= 0.0
	var sp: float = -g.vx
	if grounded:
		if on_slope(g.x):
			sp += 0.03
		else:
			sp = minf(sp + 0.002, 3.0)
	var brake := 0.0
	var who := [0.0, 0.0]
	if grounded and g.x < RAMP_FOOT + GR:
		var got: Array = _pushers(g, inputs, over, true)
		brake = got[0]
		who = got[1]
	var removed := minf(brake, sp)
	if brake > 0.0:
		for i in 2:
			var share: float = removed * who[i] / brake * 1000.0
			var before: float = g.slot_pts[i]
			g.slot_pts[i] = before + share
			g.pts += share
			s.score[i] += int(before + share) - int(before)
	sp -= removed
	g.vx = -sp
	var was_slope := on_slope(g.x)
	g.x += g.vx
	if not grounded or g.vz > 0.0:
		g.vz -= GRAV
		g.z += g.vz
		g.a += g.spin
		if g.z <= 0.0:
			g.z = 0.0
			if g.vz < -3.0:
				play("boom")
				s.shake = 16
				s.hold = 3
				g.squash = 0.12
				_dust(g.x, g.y, rh(g.x), 14, GR * 2.0, 28.0)
				g.vz = -g.vz * 0.18
			else:
				g.vz = 0.0
	else:
		var path: float = g.vx * (SLOPE_LEN if was_slope or on_slope(g.x) else 1.0)
		g.a += path / GR
		g.spin = path / GR
		if sp > 0.6 and g.t % 6 == 0:
			_dust(g.x - GR * 0.3, g.y, rh(g.x), 1, 50.0, 14.0)
		if sp > 0.4 and g.t % 40 == 0 and g.x < RAMP_FOOT:
			play("roll")
	if grounded:
		for w in s.wheels:   # a wheel lying flat in its way is flattened for good
			if w.st == "flat" and absf(w.y - g.y) < 70.0 and absf(w.x - (g.x - GR * 0.55)) < 12.0:
				w.st = "gone"
				play("squish")
				s.shake = maxi(s.shake, 4)
				_chips("crumb", w.x, w.y, 6.0, 8, -1.0, 4.0)
				_dust(w.x, w.y, 0.0, 4, 50.0, 14.0)
	if sp <= 0.001 and brake > 0.0:
		g.st = "hold"
		g.t = 0
		g.vx = 0.0
		play("strain")
	if g.x < -GR - 30.0:
		g.st = "gone"
		if s.end_t < 0:
			s.end_t = s.t + 6
			if g.pts >= 1.0:
				_pop(110.0, 240.0, "+%d" % int(g.pts), 38, true)

## Who is in front of the giant. Pushers brake it, blows take more off, the others are shoved aside.
## Returns [brake, [brake of player 0, brake of player 1]].
func _pushers(g: Dictionary, inputs: Array, over: bool, live: bool) -> Array:
	var brake := 0.0
	var who := [0.0, 0.0]
	var face: float = g.x - GR - PUSH_GAP
	var each: float = 1.0 if s.players == 1 else 0.6   # two pushers each push less, so the fight with the giant lasts as long
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		if s.aside[i][0] > 0:
			continue
		if absf(float(h.y) - g.y) > 58.0 or float(h.x) < face - 4.0 or float(h.x) > face + 40.0:
			continue
		h.x = minf(float(h.x), face)
		var input: int = 0 if over else int(inputs[i])
		var striking: bool = h.st in ["punch", "kick"]
		var pushing: bool = float(h.z) < 4.0 and int(h.dir) == 1 and h.st in ["idle", "walk", "guard", "punch", "kick"] \
			and (input & (Kit.RIGHT | Kit.GUARD) != 0 or striking)
		if pushing:
			if not striking:
				s.push[i] = true
				if live and (h.st == "guard" or input & Kit.RIGHT == 0):   # the guard only holds his place: slower, no points, and it never stops the giant
					if -float(g.vx) > GUARD_LEAST:
						brake += 0.006 * each
				elif live:
					brake += 0.016 * each
					who[i] += 0.016 * each
					if g.t % 5 == i:
						_dust(float(h.x) - 74.0, float(h.y), 0.0, 1, 24.0, 10.0)
					_skid(i, float(h.x) - 74.0, float(h.y))
			if live:
				var how := Hero.touches(h, g, g.x, float(h.y), GR * 0.9, 0.0, GR * 2.0)   # the giant is deep: a blow from either pusher lands
				if how != "":
					var take: float = (0.3 if how == "punch" else 0.6 if how == "kick" else 0.45) * each
					brake += take
					who[i] += take
					g.hit = 5
					g.squash = 0.05
					s.hold = 3
					s.shake = 6
					play("thump")
					s.pops.append({"x": face + 60.0, "y": g.y - (102.0 if how == "kick" else 138.0), "t": 0, "txt": "", "size": 0, "gold": false})
					_chips("crumb", face + 55.0, g.y, 100.0, 4, -1.0, 2.5)
		elif live and int(h.blink) == 0 and h.st in ["idle", "walk", "guard"]:
			Hero.hurt(h, 0, g.x)
			play("bonk")
		if float(h.x) < 40.0 and live:   # squeezed against the end of the street: out of the way
			var to := 362.0 if float(h.y) < g.y else 480.0
			for j in s.players:      # never on top of the friend
				if j != i and float(s.heroes[j].x) < 110.0 and absf((float(s.aside[j][2]) if s.aside[j][0] > 0 else float(s.heroes[j].y)) - to) < 30.0:
					to = 842.0 - to
			s.aside[i] = [ASIDE, float(h.y), to]
	if not s.push[0]:
		s.skid_now[0] = -1
	if not s.push[1]:
		s.skid_now[1] = -1
	return [brake, who]

func _skid(i: int, x: float, y: float) -> void:
	var k: int = s.skid_now[i]
	if k < 0 or k >= s.skids.size():
		if s.skids.size() >= 8:
			s.skids.pop_front()
			for j in 2:      # the list has moved: so do the marks being drawn
				s.skid_now[j] = maxi(int(s.skid_now[j]) - 1, -1)
		s.skids.append([x, x, y])
		s.skid_now[i] = s.skids.size() - 1
	else:
		s.skids[k][1] = x

func finished() -> bool:
	return s.end_t >= 0 and s.t >= s.end_t + ENDING

# ---------------------------------------------------------------- the simple player

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	if s.end_t >= 0 and s.t >= s.end_t:
		return 0
	var g: Dictionary = s.giant
	if g.st in ["drop", "roll", "hold"]:
		return _bot_giant(h, p, g)
	if g.st in ["wobble", "flat"]:   # it goes over: stand back and watch
		return 0
	if h.st in ["hurt", "down", "jump", "kick", "punch"]:
		return 0
	var out := 0
	# a big wheel coming in my lane: jump it, or step aside if it is too close
	for w in s.wheels:
		if w.st != "roll" or w.k != "big" or w.vx >= 0.0 or w.x > RAMP_FOOT:
			continue
		var dx: float = w.x - float(h.x)
		if absf(w.y - float(h.y)) < 30.0 and dx > 0.0 and dx < 135.0:
			if dx >= 72.0 and h.st in ["idle", "walk"]:
				return Kit.JUMP | Kit.RIGHT
			return Kit.UP if float(h.y) > 420.0 else Kit.DOWN
	var best := {}
	var best_eta := 99999.0
	for w in s.wheels:
		if w.k != "small" or not w.st in ["roll", "peek"] or w.vx > 0.0:
			continue
		if w.x < float(h.x) + 36.0:
			continue
		if Kit.noise(int(w.id) * 13 + p * 7) < 0.12:   # a human misses one now and then
			continue
		var eta: float = (w.x - float(h.x)) / maxf(-w.vx, 1.5)
		if s.players > 1 and (w.lane < 420.0) != (p == 0) and (absf(w.lane - float(h.y)) > 20.0 or w.x - float(h.x) > 170.0):
			continue   # the far lanes are one player's, the near lanes the other's, unless it is about to hit my shins
		if eta < best_eta:
			best_eta = eta
			best = w
	var home: float = 330.0 if s.players == 1 else (370.0 if p == 0 else 430.0)   # side by side in depth, both in reach
	if best.is_empty():
		var dxh: float = home - float(h.x)
		if absf(dxh) > 10.0:
			out |= Kit.RIGHT if dxh > 0.0 else Kit.LEFT
		var dyh: float = 420.0 + (0.0 if s.players == 1 else (-30.0 if p == 0 else 30.0)) - float(h.y)
		if absf(dyh) > 6.0:
			out |= Kit.DOWN if dyh > 0.0 else Kit.UP
		return out
	var lane: float = best.lane
	var dy: float = lane - float(h.y)
	if absf(dy) > 4.0:
		out |= Kit.DOWN if dy > 0.0 else Kit.UP
	if float(h.x) > home + 90.0:
		out |= Kit.LEFT
	elif float(h.x) < home - 130.0:
		out |= Kit.RIGHT
	var ahead: float = best.x - float(h.x)
	var sp: float = maxf(-float(best.vx), 2.0)
	if best.st == "roll" and absf(best.y - float(h.y)) < 14.0 and ahead >= 40.0 and ahead <= 12.0 * sp + 92.0 and h.st in ["idle", "walk"]:
		if int(h.dir) != 1:
			return Kit.RIGHT
		return Kit.KICK
	if out & (Kit.LEFT | Kit.RIGHT) == 0 and int(h.dir) != 1 and ahead > 150.0:
		out |= Kit.RIGHT
	return out

func _bot_giant(h: Dictionary, p: int, g: Dictionary) -> int:
	var wy: float = GIANT_Y + (0.0 if s.players == 1 else (-52.0 if p == 0 else 52.0))
	if g.st == "drop" or g.x > RAMP_FOOT + 60.0:
		var wx: float = 470.0 if p == 0 else 430.0
		var out := 0
		if absf(wx - float(h.x)) > 8.0:
			out |= Kit.RIGHT if wx > float(h.x) else Kit.LEFT
		if absf(wy - float(h.y)) > 4.0:
			out |= Kit.DOWN if wy > float(h.y) else Kit.UP
		if out == 0 and int(h.dir) != 1:
			out = Kit.RIGHT
		return out
	if h.st in ["hurt", "down", "jump", "kick", "punch"]:
		return Kit.RIGHT
	if float(h.x) > g.x - GR - PUSH_GAP + 10.0:   # it rolled past me: run round it along the edge of the street, then turn
		var side: float = Kit.Y_BACK + 4.0 if p == 0 or s.players == 1 else Kit.Y_FRONT - 4.0
		var go := 0 if absf(float(h.y) - g.y) <= 58.0 else Kit.LEFT   # out of its path first (the pushers reach 58), then past it
		if absf(side - float(h.y)) > 4.0:
			go |= Kit.DOWN if side > float(h.y) else Kit.UP
		return go
	var out := Kit.RIGHT
	if absf(wy - float(h.y)) > 4.0:
		out |= Kit.DOWN if wy > float(h.y) else Kit.UP
	var face: float = g.x - GR - PUSH_GAP
	if float(h.x) >= face - 4.0 and (s.t + p * 23) % 64 == 0 and g.st == "roll":
		return Kit.KICK
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var jolt: Vector2 = Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * float(s.shake) * 0.45
	_ramp(c)
	for k in s.skids:
		c.draw_line(Vector2(k[0], k[2] + 2), Vector2(k[1], k[2] + 2), Color(0.12, 0.07, 0.1, 0.45), 5)
		c.draw_line(Vector2(k[0] + 60, k[2] - 3), Vector2(k[1] + 60, k[2] - 3), Color(0.12, 0.07, 0.1, 0.3), 4)
	var g: Dictionary = s.giant
	var flats := []
	for w in s.wheels:
		if w.st == "flat":
			flats.append(w)
	flats.sort_custom(func(a, b): return float(a.stack) < float(b.stack) or (float(a.stack) == float(b.stack) and float(a.y) < float(b.y)))
	for w in flats:
		_flat(c, Vector2(w.x, w.y - rh(w.x) - float(w.stack)), w)
	if g.st == "flat":
		_flat(c, Vector2(g.x, g.y) + jolt, g)
	# shadows first, so nothing is drawn under somebody else's shadow
	for w in s.wheels:
		if w.st == "fly":
			Kit.shadow(c, Vector2(w.x, w.y - rh(w.x)), w.r * 2.0, maxf(w.z - rh(w.x), 0.0))
		elif w.st != "flat":
			Kit.shadow(c, Vector2(w.x, w.y - rh(w.x)), w.r * 2.0 * (1.0 + 0.3 * float(w.st == "wobble")), w.z)
	if g.st in ["roll", "hold", "wobble"]:
		Kit.shadow(c, Vector2(g.x, g.y - rh(g.x)), GR * 2.1, g.z)
	_cart(c, jolt)
	for w in s.wheels:
		if w.st == "peek":
			_upright(c, w, Vector2(w.x, w.y - rh(w.x) - w.z))
	var order := []
	for h in s.heroes:
		order.append([float(h.y), h])
	for w in s.wheels:
		if w.st in ["roll", "back", "wobble"]:
			order.append([float(w.y) + 0.01, w])
	if g.st in ["roll", "hold", "wobble"]:
		order.append([float(g.y) + 0.02, g])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for one in order:
		var o: Dictionary = one[1]
		if o.has("slot"):
			var lean: float = s.lean[o.slot]
			if lean > 0.0 and o.st in ["idle", "walk", "guard"]:
				_figure(c, o, s.t, _blend(Hero._pose(o, s.t), _push_pose(o, s.t), Kit.ease_io(lean)), lean > 0.5)
			elif o.st == "kick":
				_figure(c, o, s.t, _kick_pose(o, s.t), false)
			else:
				Hero.draw(c, o, s.t)
		elif o.has("pts"):
			_giant_draw(c, o, jolt)
		elif o.st == "wobble":
			_wobbling(c, o)
		else:
			_upright(c, o, Vector2(o.x, o.y - rh(o.x) - o.z))
	for w in s.wheels:
		if w.st == "fly":
			_upright(c, w, Vector2(w.x, w.y - w.z))
	for b in s.bits:
		_bit(c, b)
	if g.st in ["roll", "hold", "wobble"] and g.pts >= 1.0:   # what it is worth so far
		var top := Vector2(clampf(g.x, 70.0, 890.0), g.y - rh(g.x) - g.z - GR * 2.0 - 30.0)
		Kit.text(c, str(int(g.pts)), top, 40, GOLD)
	for p in s.pops:
		if p.txt == "":
			Kit.burst(c, Vector2(p.x, p.y), p.t, 46.0, PASTE, int(p.x))
			continue
		var up := Kit.ease_out(Kit.span(p.t, 0, 14))
		var grow := Kit.overshoot(Kit.span(p.t, 0, 12)) if p.size > 40 else 1.0
		c.draw_set_transform(Vector2(p.x, p.y - 30.0 * up), 0.0, Vector2(grow, grow))
		Kit.text(c, p.txt, Vector2.ZERO, p.size, Color(GOLD if p.gold else Color.WHITE, 1.0 - Kit.span(p.t, 38, 50)))
		c.draw_set_transform(Vector2.ZERO)

## The cobbled slope at the right, up to where the cart broke down.
func _ramp(c: CanvasItem) -> void:
	var top := PackedVector2Array([Vector2(RAMP_FOOT, 356), Vector2(RAMP_TOP, 356 - RAMP_H), Vector2(960, 356 - RAMP_H),
		Vector2(960, 485 - RAMP_H), Vector2(RAMP_TOP, 485 - RAMP_H), Vector2(RAMP_FOOT, 485)])
	c.draw_colored_polygon(top, STONE)
	# setts laid across the street: joints along the depth, short joints between the stones, a lit edge here and there
	var joints := PackedVector2Array()
	var lit := PackedVector2Array()
	var shade := PackedVector2Array()
	var col := 0
	var x := RAMP_FOOT + 3.0
	while x < 958.0:
		var w := 11.0 + 3.0 * Kit.noise(col * 7)
		var lift := rh(x)
		joints.append(Vector2(x, 356.0 - lift))
		joints.append(Vector2(x, 485.0 - lift))
		var d := 356.0 + 4.0 * Kit.noise(col * 13)
		var row := 0
		while d < 482.0:
			var hgt := 7.0 + 3.0 * Kit.noise(col * 31 + row)
			var lift2 := rh(x + w)
			joints.append(Vector2(x, d - lift))
			joints.append(Vector2(x + w, d - lift2))
			var n := Kit.noise(col * 53 + row * 7)
			if n < 0.35:
				lit.append(Vector2(x + 2.0, d + 2.0 - lift))
				lit.append(Vector2(x + w - 2.0, d + 2.0 - lift2))
			elif n > 0.8:
				shade.append(Vector2(x + 2.0, d + hgt * 0.5 - lift))
				shade.append(Vector2(x + w - 2.0, d + hgt * 0.5 - lift2))
			d += hgt
			row += 1
		x += w
		col += 1
	c.draw_multiline(shade, STONE_DARK.lerp(STONE, 0.5), 4.0)
	c.draw_multiline(joints, STONE_DARK, 1.6)
	c.draw_multiline(lit, STONE_LIT, 1.8)
	# the slope catches the warm light
	c.draw_colored_polygon(PackedVector2Array([Vector2(RAMP_FOOT, 356), Vector2(RAMP_TOP, 356 - RAMP_H), Vector2(RAMP_TOP, 485 - RAMP_H),
		Vector2(RAMP_FOOT, 485)]), Color(1.0, 0.6, 0.4, 0.12))
	# the front wall of the raised street
	var wall := PackedVector2Array([Vector2(RAMP_FOOT, 485), Vector2(RAMP_TOP, 485 - RAMP_H), Vector2(960, 485 - RAMP_H), Vector2(960, 486)])
	c.draw_colored_polygon(wall, STONE_DARK)
	for row in 4:
		var y := 485.0 - RAMP_H + 6.0 + row * 17.0
		var x0 := RAMP_FOOT + (485.0 - y) / RAMP_H * (RAMP_TOP - RAMP_FOOT)
		c.draw_line(Vector2(x0, y + 11), Vector2(960, y + 11), STONE_DARK.darkened(0.3), 2)
		var bx := x0 + 6.0 + (row % 2) * 14.0
		while bx < 955.0:
			c.draw_line(Vector2(bx, y), Vector2(bx, y + 11), STONE_DARK.darkened(0.3), 2)
			bx += 28.0
	c.draw_polyline(PackedVector2Array([Vector2(RAMP_FOOT, 485), Vector2(RAMP_TOP, 485 - RAMP_H), Vector2(960, 485 - RAMP_H)]), Kit.INK, 3)
	c.draw_polyline(PackedVector2Array([Vector2(RAMP_FOOT, 356), Vector2(RAMP_TOP, 356 - RAMP_H), Vector2(960, 356 - RAMP_H)]), Kit.INK, 2)
	c.draw_line(Vector2(RAMP_FOOT, 356), Vector2(RAMP_FOOT, 485), Color(Kit.INK, 0.6), 2)
	c.draw_polyline(PackedVector2Array([Vector2(RAMP_FOOT + 2, 482), Vector2(RAMP_TOP + 1, 482 - RAMP_H), Vector2(960, 482 - RAMP_H)]), STONE_LIT, 2)

## A cart of the colonies on two red wheels, tailgate broken open.
func _cart(c: CanvasItem, jolt: Vector2) -> void:
	var g: Dictionary = s.giant
	var tip := 0.0
	if g.st == "drop":
		tip = -0.12 * Kit.swell(Kit.span(g.t, 0, 40))
	var shake := 0.0
	if s.cart_jolt > 0:
		shake = sin(s.t * 1.9) * 0.012 * s.cart_jolt
	if g.st == "cart" and s.t >= CREAK_AT:
		shake += sin(s.t * 0.9) * 0.02
	var axle := Vector2(CART_X, CART_Y - RAMP_H - AXLE_UP)
	var turn: float = TILT + s.cart_tilt + tip + shake
	Kit.shadow(c, Vector2(CART_X - 10, CART_Y - RAMP_H), 200)
	c.draw_set_transform(axle, turn, Vector2.ONE)
	Kit.limb(c, Vector2(60, -6), Vector2(150, 8), 4, 4, WOOD_DARK)   # the shafts, with no horse
	Kit.box(c, Rect2(-70, -46, 150, 36), WOOD_DARK)                  # the far side board
	c.draw_set_transform(Vector2.ZERO)
	if g.st in ["cart", "drop"]:   # the giant, waiting
		var lean := 0.0
		if g.st == "cart" and s.t >= CREAK_AT:
			lean = sin(s.t * 0.33) * 4.0
		var at := Vector2(g.x + lean, g.y - rh(g.x) - g.z - GR)
		_face(c, at + jolt * 0.5, GR, g.a + lean * 0.01, "giant", 7, g.hit > 0, 1.0, 0.0, true)
	c.draw_set_transform(axle, turn, Vector2.ONE)
	var pile: int = mini(s.in_cart, 9)
	var spots := [Vector2(-50, -28), Vector2(-16, -28), Vector2(-34, -56), Vector2(-2, -56), Vector2(-62, -54), Vector2(-48, -84),
		Vector2(-16, -84), Vector2(-30, -110), Vector2(18, -30)]
	var bump := Kit.swell(s.pile_bump / 10.0) * 3.0
	for i in pile:
		var sp: Vector2 = spots[i]
		_face_local(c, axle, turn, sp + Vector2(0, -bump * float(i == pile - 1)), i)
	c.draw_set_transform(axle, turn, Vector2.ONE)
	# the near side board in the colours of the south
	Kit.box(c, Rect2(-72, -40, 152, 32), WOOD)
	c.draw_rect(Rect2(-72, -36, 152, 6), FLAG_GREEN)
	c.draw_rect(Rect2(-72, -30, 152, 5), FLAG_RED)
	c.draw_rect(Rect2(-72, -25, 152, 5), FLAG_YELLOW)
	for i in 5:
		c.draw_line(Vector2(-72 + i * 38, -40), Vector2(-72 + i * 38, -8), WOOD_DARK, 2)
	c.draw_line(Vector2(-72, -12), Vector2(80, -12), WOOD.lightened(0.2), 2)
	Kit.box(c, Rect2(-74, -10, 156, 8), WOOD_DARK)
	# a gourd of mate on the seat at the front
	Kit.shape(c, PackedVector2Array([Vector2(58, -40), Vector2(70, -40), Vector2(73, -50), Vector2(68, -58), Vector2(60, -58), Vector2(55, -50)]), Color("6f7a3a"), 2)
	c.draw_line(Vector2(66, -58), Vector2(70, -70), Color("d8d8e0"), 2.5)
	c.draw_circle(Vector2(64, -57), 3, Color("3f6a2a"))
	# the tailgate hangs on one hinge
	c.draw_set_transform(axle + Vector2(-72, -4).rotated(turn), turn + float(s.gate), Vector2.ONE)
	Kit.shape(c, PackedVector2Array([Vector2(-2, -2), Vector2(4, -36), Vector2(11, -36), Vector2(9, -6), Vector2(12, 2), Vector2(4, 4)]), WOOD, 2)
	c.draw_line(Vector2(5, -30), Vector2(7, -4), FLAG_RED, 3)
	c.draw_set_transform(axle, turn, Vector2.ONE)
	# the wheel: red rim, spokes, hub
	c.draw_circle(Vector2.ZERO, AXLE_UP + 3, Kit.INK)
	c.draw_circle(Vector2.ZERO, AXLE_UP, CART_RED)
	c.draw_circle(Vector2.ZERO, AXLE_UP - 7, WOOD_DARK.darkened(0.3))
	for i in 10:
		var d := Vector2.from_angle(i * TAU / 10.0)
		c.draw_line(d * 8, d * (AXLE_UP - 6), Kit.INK, 6)
		c.draw_line(d * 8, d * (AXLE_UP - 6), WOOD, 3)
	c.draw_arc(Vector2.ZERO, AXLE_UP - 2, PI * 1.05, PI * 1.6, 8, CART_RED.lightened(0.35), 3)
	Kit.disc(c, Vector2.ZERO, 9, WOOD_DARK, 2)
	c.draw_set_transform(Vector2.ZERO)

## One wheel of the pile in the cart, placed in the frame of the cart.
func _face_local(c: CanvasItem, axle: Vector2, turn: float, at: Vector2, i: int) -> void:
	_face(c, axle + at.rotated(turn), SMALL_R, Kit.noise(i * 7) * TAU, "small", i * 31, false, 1.0, turn, true)

## The colours of one kind of cheese: [rind, paste, rind seen from above, holes]
static func _tones(kind: String) -> Array:
	if kind == "big":
		return [WAX, WAX.lightened(0.12), WAX_DARK, WAX_DARK]
	if kind == "giant":
		return [AGED_RIND, AGED, AGED_RIND.lightened(0.15), Color("c48a32")]
	return [RIND, PASTE, RIND.lightened(0.1), HOLE]

## The face of a wheel seen from the front. Everything printed on the face turns with `a`; the light stays above.
## sy squashes it (a wheel falling flat), rock tilts it. band: the top of the rind that shows the thickness.
func _face(c: CanvasItem, at: Vector2, r: float, a: float, kind: String, seed_n: int, flash: bool, sy: float, rock: float, band: bool) -> void:
	var tone: Array = _tones(kind)
	var rind: Color = tone[0]
	var paste: Color = tone[1]
	var top: Color = tone[2]
	var hole: Color = tone[3]
	c.draw_set_transform(at, rock, Vector2(1.0, sy))
	var deep := r * 0.16
	if band:   # the rolling surface, seen a little from above
		c.draw_circle(Vector2(0, -deep), r + 3.0, Kit.INK)
		c.draw_circle(Vector2(0, -deep), r, top)
		c.draw_arc(Vector2(0, -deep), r - 2.0, PI * 1.15, PI * 1.85, 10, top.lightened(0.3), 3)
	c.draw_circle(Vector2.ZERO, r + 3.0, Kit.INK)
	c.draw_circle(Vector2.ZERO, r, rind)
	c.draw_circle(Vector2.ZERO, r * 0.86, paste)
	# what is printed on the face turns with the wheel
	var mark := rind.darkened(0.25)
	for i in 5:   # the weave of the cloth it was pressed in, on the rind
		var ang := a + i * TAU / 5.0 + Kit.noise(seed_n + 3) * 2.0
		c.draw_arc(Vector2.ZERO, r * 0.93, ang, ang + 0.55, 4, mark, maxf(r * 0.05, 1.5))
	if kind == "big":
		# a patch where the red wax has come off and the cheese shows
		var pa := a + Kit.noise(seed_n + 9) * TAU
		var centre := Vector2.from_angle(pa) * r * 0.42
		var patch := PackedVector2Array()
		for i in 7:
			var q := pa + i * TAU / 7.0
			patch.append(centre + Vector2.from_angle(q) * r * (0.2 + 0.1 * Kit.noise(seed_n + i)))
		Kit.shape(c, patch, PASTE, 2.0)
		c.draw_circle(centre + Vector2.from_angle(pa + 1.0) * r * 0.08, r * 0.05, HOLE)
		var sa := pa + PI
		c.draw_arc(Vector2.from_angle(sa) * r * 0.4, r * 0.2, 0.0, TAU, 12, WAX_DARK, 2.5)
		c.draw_line(Vector2.from_angle(sa) * r * 0.4 + Vector2.from_angle(a) * r * 0.12, Vector2.from_angle(sa) * r * 0.4 - Vector2.from_angle(a) * r * 0.12, WAX_DARK, 2.5)
	else:
		var holes := 6 if kind == "small" else 13
		for i in holes:
			var ang := a + Kit.noise(seed_n + i * 11) * TAU
			var p := Vector2.from_angle(ang) * r * (0.12 + 0.6 * Kit.noise(seed_n + i * 5 + 1))
			var hr := r * (0.05 + 0.05 * Kit.noise(seed_n + i * 3))
			c.draw_circle(p, hr, hole)
			c.draw_arc(p, hr, 0.2, 2.9, 5, paste.lightened(0.3), 1.2)
		# the round stamp of the dairy, with a cross in it
		var st_ang := a + 2.2 + Kit.noise(seed_n + 77)
		var sp := Vector2.from_angle(st_ang) * r * 0.48
		var sr := r * (0.2 if kind == "small" else 0.24)
		c.draw_arc(sp, sr, 0.0, TAU, 14, rind.darkened(0.15), maxf(r * 0.07, 2.0))
		c.draw_line(sp + Vector2.from_angle(a) * sr * 0.6, sp - Vector2.from_angle(a) * sr * 0.6, rind.darkened(0.15), maxf(r * 0.06, 2.0))
		c.draw_line(sp + Vector2.from_angle(a + PI * 0.5) * sr * 0.6, sp - Vector2.from_angle(a + PI * 0.5) * sr * 0.6, rind.darkened(0.15), maxf(r * 0.06, 2.0))
		if kind == "giant":   # an old crack in the rind
			var ca := a + 4.4
			var crack := PackedVector2Array([Vector2.from_angle(ca) * r, Vector2.from_angle(ca + 0.05) * r * 0.85, Vector2.from_angle(ca - 0.03) * r * 0.74, Vector2.from_angle(ca + 0.04) * r * 0.66])
			c.draw_polyline(crack, Kit.INK, 3.0)
	c.draw_arc(Vector2.ZERO, r * 0.76, PI * 1.08, PI * 1.5, 10, paste.lightened(0.35) if kind != "big" else WAX.lightened(0.4), maxf(r * 0.08, 2.0))
	c.draw_arc(Vector2.ZERO, r * 0.95, PI * 0.15, PI * 0.75, 10, rind.darkened(0.3), maxf(r * 0.06, 2.0))
	if flash:
		c.draw_circle(Vector2.ZERO, r, Color(1, 1, 1, 0.8))
	c.draw_set_transform(Vector2.ZERO)

func _upright(c: CanvasItem, w: Dictionary, foot: Vector2) -> void:
	var sq: float = w.squash
	var at := foot + Vector2(0, -w.r * (1.0 - sq))
	_face(c, at, w.r, w.a, w.k, int(w.seed), w.hit > 0, 1.0 - sq, 0.0, true)

## A wheel losing its balance: it rocks like a coin, faster and faster, and goes down on its back.
func _wobbling(c: CanvasItem, w: Dictionary) -> void:
	var t: float = w.t
	var e := Kit.ease_in(Kit.span(t, 6, 46))
	var psi := 0.2 * t + 0.009 * t * t
	var foot := Vector2(w.x, w.y - rh(w.x) - w.z)
	var r: float = w.r
	var th := r * 0.55
	var sy := lerpf(1.0, 0.34, e) + 0.12 * sin(psi) * (1.0 - e) * minf(t / 8.0, 1.0)
	var rock := sin(psi) * 0.3 * minf(t / 10.0, 1.0) * (1.0 - e * 0.8)
	var lift := lerpf(r, th, e)
	if e > 0.05:   # the side of the wheel shows as it goes over
		_side(c, foot + Vector2(0, -lift + th * e), r, th * e, sy, _tones(w.k)[0])
	_face(c, foot + Vector2(sin(psi) * r * 0.08 * (1.0 - e), -lift), r, w.a, w.k, int(w.seed), w.hit > 0, sy, rock, e < 0.5)

## The rind between the lower halves of two ellipses: the thickness of a wheel lying down.
func _side(c: CanvasItem, low: Vector2, r: float, high: float, sy: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 13:
		var ang := PI * i / 12.0
		pts.append(low + Vector2(cos(ang) * r, sin(ang) * r * sy - high))
	for i in 13:
		var ang := PI - PI * i / 12.0
		pts.append(low + Vector2(cos(ang) * r, sin(ang) * r * sy))
	c.draw_colored_polygon(pts, col.darkened(0.18))
	var ring := pts.duplicate()
	ring.append(pts[0])
	c.draw_polyline(ring, Kit.INK, 3)
	c.draw_line(low + Vector2(-r * 0.6, r * sy * 0.8 - high * 0.4), low + Vector2(-r * 0.2, r * sy - high * 0.4), col.lightened(0.15), 2)

func _flat(c: CanvasItem, ground: Vector2, w: Dictionary) -> void:
	var r: float = w.r
	var th := r * 0.55
	var sq: float = w.squash
	var wide := 1.0 + sq * 0.5
	if float(w.get("stack", 0.0)) < 1.0:
		Kit.shadow(c, ground + Vector2(0, 2), r * 2.4 * wide)
	_side(c, ground, r * wide, th * (1.0 - sq), 0.34, _tones(w.get("k", "giant"))[0])
	_face(c, ground + Vector2(0, -th * (1.0 - sq)), r * wide, w.a, w.get("k", "giant"), int(w.get("seed", 7)), false, 0.34, 0.0, false)

func _giant_draw(c: CanvasItem, g: Dictionary, jolt: Vector2) -> void:
	var foot := Vector2(g.x, g.y - rh(g.x) - g.z) + jolt
	if g.st == "wobble":
		var t: float = g.t
		var e := Kit.ease_in(Kit.span(t, 8, 54))
		var psi := 0.14 * t + 0.006 * t * t
		var th := GR * 0.55
		var sy := lerpf(1.0, 0.34, e) + 0.1 * sin(psi) * (1.0 - e) * minf(t / 8.0, 1.0)
		var rock := sin(psi) * 0.16 * minf(t / 8.0, 1.0) * (1.0 - e * 0.8)
		var lift := lerpf(GR, th, e)
		if e > 0.05:
			_side(c, foot + Vector2(0, -lift + th * e), GR, th * e, sy, AGED_RIND)
		_face(c, foot + Vector2(sin(psi) * 14.0 * (1.0 - e), -lift), GR, g.a, "giant", 7, g.hit > 0, sy, rock, e < 0.5)
		return
	var rock := 0.0
	if g.st == "hold":
		rock = sin(g.t * 0.45) * 0.05 * (1.0 - Kit.span(g.t, 0, 24))
	var sq: float = g.squash
	_face(c, foot + Vector2(0, -GR * (1.0 - sq)), GR, g.a, "giant", 7, g.hit > 0, 1.0 - sq, rock, true)

## A fighter leaning into the giant: body flat as a plank, back leg straight, front knee bent, legs shaking.
static func _push_pose(h: Dictionary, clock: int) -> Dictionary:
	var tr := sin(clock * 1.7 + h.slot * 2.0) * 1.8
	return {"hip": Vector2(-22, 70 + tr * 0.4), "chest": Vector2(12, 108 + tr * 0.2), "head": Vector2(35, 128), "hand_a": Vector2(47, 124),
		"hand_b": Vector2(45, 96), "foot_a": Vector2(4, 7), "foot_b": Vector2(-74 + tr * 0.5, 6), "knee": tr * 0.6}

## The kick of this stage is low: a scoop along the cobbles, the body leaning back, the other arm out for balance.
static func _kick_pose(h: Dictionary, clock: int) -> Dictionary:
	var t: float = h.t
	var breath := sin(clock * 0.09 + h.slot) * 1.5
	var up := Kit.ease_out(Kit.span(t, 5, 10)) * (1.0 - Kit.ease_io(Kit.span(t, 15, 27)))
	var fold := Kit.swell(Kit.span(t, 1, 11))
	var p := {"hip": Vector2(-2 + 8 * up, 86 - 8 * up - 4 * fold), "chest": Vector2(3 - 14 * up, 134 + breath - 12 * up), "head": Vector2(9 - 19 * up, 163 + breath - 14 * up),
		"hand_a": Vector2(34, 128).lerp(Vector2(30, 104), up), "hand_b": Vector2(24, 116).lerp(Vector2(-46, 120), up),
		"foot_a": Vector2(20, 7).lerp(Vector2(102, 18), up) + Vector2(-34, 26) * fold * (1.0 - up), "foot_b": Vector2(-22 + 4 * up, 7), "knee": 0.0}
	return p

## Between two poses: the body goes into the push and comes out of it over a few ticks, never in one frame.
static func _blend(a: Dictionary, b: Dictionary, u: float) -> Dictionary:
	var out := {}
	for k in b:
		if k == "knee":
			out[k] = lerpf(0.0, float(b[k]), u)
		else:
			var va: Vector2 = a.get(k, b[k])
			var vb: Vector2 = b[k]
			out[k] = va.lerp(vb, u)
	return out

static func _v(p: Vector2) -> Vector2:
	return Vector2(p.x, -p.y)

## A fighter of the kit in a pose of this stage: the same body, colours and outline as kit/hero.gd draws.
func _figure(c: CanvasItem, h: Dictionary, clock: int, p: Dictionary, effort: bool) -> void:
	Kit.shadow(c, Vector2(h.x + (-20.0 if effort else 10.0 * h.dir), h.y), 110 if effort else 92, h.z)
	if h.blink > 0 and h.st != "hurt" and (h.blink / 3) % 2 == 1:
		return
	var cloth: Color = Hero.CLOTH[h.slot]
	var trim: Color = Hero.TRIM[h.slot]
	var skin := Color("d9a074")
	var dark := cloth.darkened(0.35)
	c.draw_set_transform(Vector2(h.x, h.y - h.z), 0.0, Vector2(h.dir, 1))
	var hip := _v(p.hip)
	var chest := _v(p.chest)
	var head := _v(p.head)
	var hand_a := _v(p.hand_a)
	var hand_b := _v(p.hand_b)
	var foot_a := _v(p.foot_a)
	var foot_b := _v(p.foot_b)
	var elbow_b := Kit.joint(chest + Vector2(-9, 3), hand_b, 35, 35, -1)
	Kit.limb(c, chest + Vector2(-9, 3), elbow_b, 9, 8, skin.darkened(0.18))
	Kit.limb(c, elbow_b, hand_b, 8, 7, skin.darkened(0.18))
	Kit.disc(c, hand_b, 10, trim.darkened(0.2))
	var knee_b := Kit.joint(hip + Vector2(-7, 0), foot_b, 43, 43, 1)
	Kit.limb(c, hip + Vector2(-7, 0), knee_b, 14, 11, dark.darkened(0.2))
	Kit.limb(c, knee_b, foot_b, 11, 8, dark.darkened(0.2))
	Kit.limb(c, foot_b, foot_b + Vector2(13, 1 + 2 * float(effort)), 8, 6, trim.darkened(0.25))
	var knee_a := Kit.joint(hip + Vector2(6, 0), foot_a, 43, 43, 1) + Vector2(0, p.knee)
	Kit.limb(c, hip + Vector2(6, 0), knee_a, 15, 12, dark)
	Kit.limb(c, knee_a, foot_a, 12, 8, dark)
	Kit.limb(c, foot_a, foot_a + Vector2(14, 1), 8, 6, trim)
	Kit.limb(c, hip, chest, 16, 21, cloth)
	var belt := (chest - hip).orthogonal().normalized() * 15.0
	c.draw_line(hip + (chest - hip).normalized() * 5.0 - belt, hip + (chest - hip).normalized() * 5.0 + belt, trim, 6)
	var wave := sin(clock * (0.31 if effort else 0.17)) * 6.0
	for i in 2:   # the loose ends of the head band come after the body
		var tail := PackedVector2Array([head + Vector2(-15, -5), head + Vector2(-29, 1 + i * 7 - wave * 0.4), head + Vector2(-43, 7 + i * 9 - wave)])
		c.draw_polyline(tail, Kit.INK, 8)
		c.draw_polyline(tail, trim, 4)
	Kit.limb(c, chest + (head - chest) * 0.35, head, 7, 7, skin)
	Kit.disc(c, head, 17, skin)
	c.draw_line(head + Vector2(-17, -5), head + Vector2(17, -7), trim, 7)
	if effort:   # a clenched mouth and a drop of sweat
		c.draw_line(head + Vector2(8, 8), head + Vector2(15, 6), Kit.INK, 2)
		var drip := float((clock + h.slot * 17) % 40) / 40.0
		c.draw_circle(head + Vector2(-6, -10 + 26 * drip), 3.0 * (1.0 - drip * 0.5), Color(0.75, 0.9, 1.0, 1.0 - drip))
	var elbow_a := Kit.joint(chest + Vector2(7, 3), hand_a, 35, 35, -1)
	Kit.limb(c, chest + Vector2(7, 3), elbow_a, 10, 9, skin)
	Kit.limb(c, elbow_a, hand_a, 9, 8, skin)
	Kit.disc(c, hand_a, 11, trim)
	c.draw_set_transform(Vector2.ZERO)

func _bit(c: CanvasItem, b: Dictionary) -> void:
	var fade := 1.0 - Kit.span(b.t, b.life * 0.6, b.life)
	var at := Vector2(b.x, b.y - rh(b.x) - b.z)
	if b.k == "dust":
		var u := Kit.ease_out(Kit.span(b.t, 0, b.life))
		c.draw_circle(at, b.n * (0.5 + u), Color(DUST, 0.5 * fade))
		c.draw_circle(at + Vector2(-b.n * 0.2, -b.n * 0.25), b.n * (0.3 + 0.6 * u), Color(DUST.lightened(0.25), 0.4 * fade))
		return
	Kit.shadow(c, Vector2(b.x, b.y - rh(b.x)), b.n * 1.2, b.z)
	c.draw_set_transform(at, b.a, Vector2.ONE)
	if b.k == "crumb":
		Kit.shape(c, PackedVector2Array([Vector2(-b.n, -b.n * 0.5), Vector2(b.n * 0.8, -b.n * 0.7), Vector2(b.n * 0.5, b.n * 0.6), Vector2(-b.n * 0.6, b.n * 0.4)]), Color(PASTE, fade), 1.5)
	else:
		Kit.shape(c, PackedVector2Array([Vector2(-b.n * 0.5, -2.5), Vector2(b.n * 0.5, -3), Vector2(b.n * 0.45, 2.5), Vector2(-b.n * 0.5, 3)]), Color(WOOD, fade), 1.5)
	c.draw_set_transform(Vector2.ZERO)

func make_sounds() -> Dictionary:
	return {
		"creak": Synth.mix([Synth.tone(310, 190, 0.34, 0.22, "saw", 0.05), Synth.tone(440, 300, 0.28, 0.12, "triangle", 0.04)]),
		"crack": Synth.mix([Synth.hiss(0.14, 0.6, 0.05), Synth.tone(170, 60, 0.22, 0.5), Synth.after(Synth.hiss(0.05, 0.3, 0.1), Synth.hiss(0.1, 0.3, 0.3), 0.07)]),
		"thud": Synth.mix([Synth.tone(130, 60, 0.14, 0.5), Synth.hiss(0.07, 0.25, 0.75)]),
		"thump": Synth.mix([Synth.tone(95, 45, 0.22, 0.65), Synth.hiss(0.1, 0.35, 0.8)]),
		"roll": Synth.hiss(0.5, 0.22, 0.93),
		"kick": Synth.mix([Synth.tone(260, 130, 0.09, 0.5, "triangle"), Synth.hiss(0.04, 0.3, 0.3)]),
		"plop": Synth.mix([Synth.tone(190, 85, 0.13, 0.5), Synth.after(Synth.tone(520, 340, 0.06, 0.18), Synth.tone(400, 250, 0.06, 0.12), 0.05)]),
		"knock": Synth.mix([Synth.tone(640, 430, 0.08, 0.38, "square"), Synth.tone(320, 200, 0.14, 0.4), Synth.hiss(0.05, 0.25, 0.2)]),
		"bonk": Synth.mix([Synth.tone(160, 80, 0.2, 0.55, "triangle"), Synth.hiss(0.06, 0.25, 0.6)]),
		"tok": Synth.tone(420, 260, 0.07, 0.4, "triangle"),
		"squish": Synth.mix([Synth.tone(120, 55, 0.18, 0.45, "saw", 0.1), Synth.hiss(0.16, 0.35, 0.6)]),
		"flop": Synth.mix([Synth.hiss(0.2, 0.45, 0.86), Synth.tone(92, 50, 0.22, 0.5)]),
		"boom": Synth.mix([Synth.tone(72, 30, 0.7, 0.85), Synth.hiss(0.6, 0.6, 0.93), Synth.after(Synth.hiss(0.05, 0.2, 0.2), Synth.hiss(0.3, 0.3, 0.5), 0.08)]),
		"strain": Synth.mix([Synth.tone(70, 64, 0.45, 0.3, "saw", 0.08), Synth.hiss(0.4, 0.15, 0.85)]),
		"bell": Synth.mix([Synth.tone(880, 878, 1.2, 0.33), Synth.tone(2217, 2210, 0.7, 0.18), Synth.tone(3520, 3500, 0.3, 0.1)]),
		"cheer": Synth.mix([Synth.hiss(1.4, 0.18, 0.35), Synth.after(Synth.tone(523, 523, 0.18, 0.18, "square"), Synth.after(Synth.tone(659, 659, 0.18, 0.18, "square"), Synth.tone(784, 784, 0.5, 0.2, "square"), 0.16), 0.1)]),
	}
