extends "res://kit/boss.gd"
## THE BOTO, on the wet quay of Santos. STORYBOARD
## A pink river dolphin who comes out of the water as a charming man: white linen suit with tails, a red flower,
## two-tone shoes, a bamboo cane and a straw hat he never takes off, because it hides the hole he breathes through.
## His head stays the head of the river dolphin: a round pink melon, a long thin beak, small eyes, a polite smile.
## 0.0-2.3 s  A pink dolphin leaps over the quay wall from the sea, and in the same arc becomes the man in white;
##            he lands in a puddle, the hat spins down a moment later onto his head, he tips it and bows.
## Fight      He dances: the weight passes from foot to foot in time (a waltz, then a samba, then a glide).
##   cane     he crouches and draws the cane far behind him, low; it sweeps a half circle at the ankles (jump)
##   bow      hand on the heart, up on his toes, leaning back; then a deep bow that is a head butt (guard).
##            He stays bent for a second, the hat sliding on his head: hit him then and the hat falls off.
##   hat      his free hand claps on top of his head (he hides it!), the other throws the hat in a flat curve
##            that comes back to his hand (guard; or punch the hat in the air and it falls)
##   dance    he glides past you with a spin, lands behind you and kicks backward with his heel (guard)
##   splash   phase 2: he dives head first into a puddle; his hat sails over the street like a fin to the puddle
##            under you, it bubbles, and he bursts out of it spinning (step away)
##   river    phase 3: he leaps and turns into the dolphin in the air, and jumps across the street from puddle to
##            puddle in arcs, wearing the hat; every landing is marked first (step away), then he leaps out a man
## Weakness   Hat off: an air kick to the head, a blow while he is bent in his bow, or a blow on the thrown hat.
##            The hat falls, he covers the hole with both hands, blushing, puffs of mist leaking through his fingers,
##            and shuffles knees together to get it back. Until it is on his head again every blow counts double.
##            A kick sends the hat on the floor further away.
## Phases     2/3: thunder over the port, rain starts, he snaps his fingers: samba, two attacks in a row, splash.
##            1/3: thunder again, he spins and opens his arms: the river, and a smooth gliding step.
## Hits       He freezes for 3 ticks (5 when the hat goes), flashes white, leans away; the hat and the coat tails lag.
## Defeat     He staggers, the suit falls empty in a heap, the hat on top; something wriggles under the jacket and a
##            small pink dolphin slides out over the wet ground, stops, looks back and waves its tail, and slides off.
const SUIT := Color("f6f0e6")
const SHADE := Color("c7bcd9")
const PINK := Color("f19ab4")
const PINK_DARK := Color("cf6f90")
const PINK_LIGHT := Color("ffd3de")
const STRAW := Color("ebc56b")
const STRAW_DARK := Color("b68838")
const BAND := Color("c8324a")
const FLOWER := Color("ef4a5e")
const SHOE := Color("7a4a2a")
const CANE := Color("cfa95e")
const WATER := Color("23596f")
const WATER_LIGHT := Color("74d4d6")
const GLOW := Color("ffb44f")
const LONG := 300         # ticks without the hat, then it comes back to him by itself
const MIST := Color(0.92, 0.95, 1.0)

func info() -> Dictionary:
	return {"kind": "boss", "title": "The Boto", "city": "santos", "seconds": 99, "intro": 138, "outro": 250}

func start() -> void:
	s.boss = {"x": 700.0, "y": 420.0, "half": 40.0, "tall": 210.0, "hp": 540 if s.players == 1 else 1320, "z": 0.0}
	s.rest = 40
	s.turn = 0
	s.face = -1.0
	s.pace = 0.0
	s.foot = 0.0
	s.stop = 0
	s.stop_by = 0
	s.fx = []
	s.puddles = []
	s.hat = {"st": "on", "x": 0.0, "y": 0.0, "z": 0.0, "vx": 0.0, "vz": 0.0, "spin": 0.0, "t": 0}
	s.coat = 0.0
	s.coat_v = 0.0
	s.hl = 0.0
	s.hl_v = 0.0
	s.prev_x = 700.0
	s.last = {}
	s.from = {}
	s.chain = 0
	s.bare = 0          # ticks without his hat
	s.wait_phase = 0
	s.move = {}
	s.river = []
	s.sky = -999
	s.pick = ""
	for i in 4:
		_puddle(rand_float(110, 850), rand_float(372, 472), rand_float(38, 60))
	_puddle(700.0, 422.0, 56.0)

func moves() -> Dictionary:
	return {
		"cane": {"warn": 30, "live": 8, "wide": 250, "deep": 80, "damage": 15, "guard": false, "jump": true},
		"bow": {"warn": 34, "live": 8, "wide": 150, "deep": 54, "damage": 17, "guard": true, "jump": false},
		"hat": {"warn": 30, "live": 36, "wide": 74, "deep": 46, "damage": 12, "guard": true, "jump": false},
		"dance": {"warn": 40, "live": 8, "wide": 170, "deep": 62, "damage": 15, "guard": true, "jump": false},
		"splash": {"warn": 52, "live": 10, "wide": 140, "deep": 64, "damage": 17, "guard": false, "jump": false},
		"river": {"warn": 34, "live": 8, "wide": 130, "deep": 70, "damage": 15, "guard": false, "jump": false},
	}

func poses() -> Array:
	return [["intro", "a dolphin leaps over the quay wall and becomes the man in the same arc, lands, the hat spins down late, he tips it and bows, 138 ticks"],
		["idle", "dances on the spot, weight from foot to foot, cane tapping; waltz in phase 1, samba in 2, glide in 3, loop"],
		["cane", "crouches 24 ticks with the cane drawn far behind, low; sweeps a half circle at the ankles in 8; recovers 26"],
		["bow", "hand on the heart, up on the toes, leaning back 30 ticks; a deep bow forward in 6; stays bent 60 with the hat sliding; straightens 20"],
		["hat", "free hand claps on top of the head; the other lifts the hat, winds it back 16 and throws; waits with a hand on the head; catches it at 100, puts it on"],
		["dance", "dips 8, glides past with one full turn in 22, lands with his back to you, heel kick backward at 34-40, 70 ticks"],
		["splash", "hops, dives head first into a puddle (12 ticks), gone 28 while the hat sails like a fin; bursts up spinning at 52, lands at 82"],
		["river", "crouches, leaps and becomes the dolphin in one arc (26 ticks); four arcs of 30 ticks across the street; leaps out a man, 196"],
		["bare", "hat knocked off: both hands slap on top of the head, blushes, mist puffs through the fingers; shuffles knees together"],
		["pick", "bends for the hat 14 ticks, plops it on with a little tilt, 36"],
		["phase", "one spin, cane tap, finger snap, arms open in a flourish, 64 ticks"],
		["hurt", "freezes 3 ticks, leans away, the coat tails and the hat swing late"],
		["dolphin", "pink river dolphin: big round melon, long beak, wide flippers, low ridge, flukes; wears the straw hat"],
		["defeat", "staggers 24, the suit falls empty in a heap with the hat on top, a dolphin wriggles out and slides away, waves its tail, 250"]]

# ---------------------------------------------------------------- behaviour

func boss_tick() -> void:
	var b: Dictionary = s.boss
	_world()
	if s.stop > 0:
		_hold()
		return
	s.face = move_toward(s.face, float(b.dir), 0.16)
	var h := nearest_hero()
	var walking := false
	match b.st:
		"idle":
			b.dir = 1 if h.x > b.x else -1
			var gap: float = absf(h.x - b.x)
			var speed: float = [1.5, 2.1, 1.9][s.phase - 1]
			var push: float = 0.3 + 1.1 * absf(sin(s.foot))
			if gap > 165.0:
				walking = true
				b.x += b.dir * speed * push
			elif gap < 105.0:
				walking = true
				b.x -= b.dir * speed * 0.7 * push        # always one polite step away
			b.x = clampf(b.x, 70.0, 890.0)
			if absf(h.y - b.y) > 8.0:
				walking = true
				b.y = move_toward(b.y, h.y, 1.0 * push)
			_feet(0.1 + 0.035 * float(s.phase == 2) + 0.015 * float(s.phase == 3))
			if b.t >= s.rest:
				_choose(h)
		"cane":
			if b.t == 29:
				play("swish")
			if b.t >= 64:
				_rest()
		"bow":
			if b.t == 2:
				play("hum")
			if b.t >= 33 and b.t < 39:
				b.x = clampf(b.x + b.dir * 5.0, 70.0, 890.0)
			if b.t == 34:
				play("bow")
			if b.t >= 122:
				_rest()
		"hat":
			if b.t == 2:
				play("clap")
			if b.t == 30:
				play("whirr")
			if b.t == 35:
				var k: Dictionary = {}
				for one in s.strikes:
					if one.name == "hat":
						k = one
				if not k.is_empty():
					var far: float = k.x + k.vx * 36.0
					strike("hat", far, k.y, -k.vx, 0.0)
					s.strikes[-1]["leg"] = 1
			if b.t >= 34 and b.t < 100:
				_feet(0.09)
			if b.t == 101:
				play("catch")
			if b.t >= 118:
				_rest()
		"dance":
			var m: Dictionary = s.move
			if b.t == 8:
				play("whoosh")
			if b.t >= 8 and b.t <= 30:
				var u := Kit.ease_io(Kit.span(b.t, 8, 30))
				b.x = lerpf(m.x0, m.x1, u)
				b.y = lerpf(m.y0, m.y1, u)
			if b.t == 31:
				_fx("step", b.x, b.y)
				play("tap")
			if b.t == 36:
				play("swish")
			if b.t >= 70:
				_rest()
		"splash":
			var m: Dictionary = s.move
			if b.t == 12:
				play("dive")
				_fx("splash", m.x0, m.y0)
			if b.t >= 24 and b.t < 52:
				b.z = -400.0
				var u := Kit.ease_io(Kit.span(b.t, 24, 46))
				b.x = lerpf(m.x0, m.x1, u)
				b.y = lerpf(m.y0, m.y1, u)
			if b.t == 40:
				play("bubble")
			if b.t == 52:
				play("splash")
				_fx("splash", b.x, b.y)
				b.dir = 1 if h.x > b.x else -1
			if b.t >= 52:
				b.z = 130.0 * Kit.swell(Kit.span(b.t, 52, 82))
			if b.t == 82:
				b.z = 0.0
				_fx("step", b.x, b.y)
				play("tap")
			if b.t >= 96:
				_rest()
		"river":
			_river(h)
		"bare":
			var hat: Dictionary = s.hat
			if b.t == 1:
				play("oops")
			if b.t % 40 == 20:
				play("puff")
				_fx("mist", b.x + b.dir * 6.0, b.y - 218.0)
			if s.bare >= LONG and hat.st == "floor":        # long enough: a trickle of water brings it to his feet
				hat.vx = 0.0
				hat.x = move_toward(hat.x, b.x + b.dir * 20.0, 12.0)
				hat.y = move_toward(hat.y, b.y, 4.0)
				if s.bare % 5 == 0:
					_fx("step", hat.x, hat.y)
			if b.t > 24 and hat.st == "floor":
				var gap: float = hat.x - b.x
				b.dir = 1 if gap > 0.0 else -1
				if absf(gap) > 26.0:
					walking = true
					b.x += signf(gap) * 1.8 * (0.4 + absf(sin(s.foot)))
					b.y = move_toward(b.y, hat.y, 1.2)
					_feet(0.2)
				elif absf(hat.y - b.y) > 6.0:
					walking = true
					b.y = move_toward(b.y, hat.y, 1.4)
					_feet(0.2)
				else:
					_to("pick")
					play("tap")
		"pick":
			if b.t == 14:
				s.hat.st = "hand"
			if b.t == 30:
				s.hat.st = "on"
				play("plop")
				_fx("star", b.x + b.dir * 4.0, b.y - 214.0)
			if b.t >= 36:
				_rest()
		"phase":
			if b.t == 26:
				play("tap")
			if b.t == 36:
				play("snap")
			if b.t >= 64:
				if s.phase == 3:
					_start_river(h)
				else:
					_rest()
	s.pace = move_toward(s.pace, 1.0 if walking else 0.0, 0.08)
	_lag(b)
	s.last = _pose(b)

## The feet keep time, even standing.
func _feet(speed: float) -> void:
	var before: int = int(s.foot / PI)
	s.foot += speed
	if int(s.foot / PI) != before and s.pace > 0.5:
		var b: Dictionary = s.boss
		_fx("step", b.x + b.dir * 14.0, b.y + 2.0)

## The coat tails and the hat follow the body late: two springs.
func _lag(b: Dictionary) -> void:
	var moved: float = (b.x - s.prev_x) * b.dir
	s.prev_x = b.x
	var lean_now: float = _pose(b).lean
	var lean_was: float = s.last.get("lean", lean_now)
	var aim: float = clampf(moved * 7.0 + (lean_now - lean_was) * 2.5, -40.0, 50.0)
	s.coat_v = (s.coat_v + (aim - s.coat) * 0.18) * 0.78
	s.coat += s.coat_v
	var tip: float = clampf(-(lean_now - lean_was) * 0.09 - moved * 0.045, -0.5, 0.5)
	s.hl_v = (s.hl_v + (tip - s.hl) * 0.2) * 0.8
	s.hl += s.hl_v

## A state change that remembers the pose it starts from, so no pose changes in one frame.
func _to(state: String) -> void:
	s.from = s.last
	go(state)

func _rest() -> void:
	var b: Dictionary = s.boss
	b.z = 0.0
	b.tall = 210.0
	if s.wait_phase > 0 and s.hat.st == "on":
		s.wait_phase = 0
		s.strikes.clear()
		_to("phase")
		play("thunder")
		s.sky = s.t
		return
	_to("idle")
	if s.chain > 0:
		s.chain -= 1
		s.rest = 8
	else:
		s.rest = [48, 30, 26][s.phase - 1]
		if s.phase == 2:
			s.chain = 1        # samba: two attacks in a row

func _choose(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	s.turn += 1
	var gap: float = absf(h.x - b.x)
	var list := ["cane", "hat", "bow", "dance"]
	if s.phase == 2:
		list = ["splash", "dance", "cane", "splash", "bow", "hat"]
	elif s.phase == 3:
		list = ["river", "bow", "dance", "river", "cane", "splash", "hat"]
	var at: int = s.turn + rand_int(0, 1)
	var pick: String = list[at % list.size()]
	if pick == s.pick:
		pick = list[(at + 1) % list.size()]       # never the same dance step twice in a row
	if pick in ["cane", "bow"] and gap > 200.0:
		pick = "dance" if rand_int(0, 1) == 0 else "hat"
	b.dir = 1 if h.x > b.x else -1
	if pick == "hat" and _room() < 130.0:
		pick = "dance"
	s.pick = pick
	match pick:
		"cane":
			_to("cane")
			strike("cane", b.x + b.dir * 96.0, b.y)
		"bow":
			_to("bow")
			strike("bow", b.x + b.dir * 100.0, b.y)
		"hat":
			_to("hat")
			var x0: float = b.x + b.dir * 60.0
			var v: float = minf(8.0, (_room() - 60.0) / 36.0)
			strike("hat", x0, b.y, b.dir * v, 0.0)
			s.strikes[-1]["leg"] = 0
		"dance":
			_to("dance")
			var tx: float = clampf(h.x, 60.0, 900.0)
			var land: float = tx + b.dir * 82.0
			if land < 70.0 or land > 890.0:
				land = tx - b.dir * 92.0
				b.dir = -b.dir                    # no room behind the hero: he glides there backwards, his heel towards the hero
			s.move = {"x0": b.x, "y0": b.y, "x1": land, "y1": h.y}
			strike("dance", tx, h.y)
		"splash":
			_to("splash")
			var to := Vector2(clampf(h.x, 70.0, 890.0), h.y)
			s.move = {"x0": b.x, "y0": b.y, "x1": to.x, "y1": to.y}
			_puddle(b.x, b.y, 54.0)
			_puddle(to.x, to.y, 62.0)
			strike("splash", to.x, to.y)
		"river":
			_start_river(h)

## Free floor in front of him, in px, for the hat.
func _room() -> float:
	var b: Dictionary = s.boss
	return (900.0 - b.x) if b.dir > 0 else (b.x - 60.0)

func _start_river(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	b.dir = 1 if h.x > b.x else -1
	if (b.dir > 0 and b.x > 700.0) or (b.dir < 0 and b.x < 260.0):
		b.dir = -b.dir
	_to("river")
	var x0: float = clampf(b.x + b.dir * 100.0, 70.0, 890.0)
	s.river = [Vector2(x0, b.y)]
	s.move = {"x0": b.x, "y0": b.y, "dir": b.dir}
	_puddle(x0, b.y, 50.0)

## River: one dive, four arcs that each warn before they land, one leap out.
func _river(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	var t: int = b.t
	if t == 12:
		play("leap")
	if t in [22, 52, 82, 112]:
		var last: Vector2 = s.river[-1]
		var d: int = s.move.dir
		var x: float = last.x + d * 175.0
		if x < 70.0 or x > 890.0:
			d = -d
			s.move.dir = d
			x = last.x + d * 175.0
		var y: float = clampf(h.y + rand_float(-14, 14), 368.0, 474.0)
		s.river.append(Vector2(x, y))
		_puddle(x, y, 54.0)
		strike("river", x, y)
	b.tall = 110.0
	if t < 12:
		b.z = 0.0
	elif t < 26:
		var u := Kit.span(t, 12, 26)
		var a: Vector2 = Vector2(s.move.x0, s.move.y0)
		var p: Vector2 = a.lerp(s.river[0], u)
		b.x = p.x
		b.y = p.y
		b.z = 70.0 * Kit.swell(u)
		if t == 25:
			_fx("splash", b.x, b.y)
			play("splash")
	elif t < 146:
		var i := (t - 26) / 30
		var u := float((t - 26) % 30) / 30.0
		if s.river.size() > i + 1:
			var p: Vector2 = s.river[i].lerp(s.river[i + 1], u)
			b.x = p.x
			b.y = p.y
			b.dir = 1 if s.river[i + 1].x > s.river[i].x else -1
		b.z = 120.0 * Kit.swell(u)
		if t % 30 == 25:
			play("splash")
			_fx("splash", b.x, b.y)
	elif t < 176:
		var u := Kit.span(t, 146, 176)
		var last: Vector2 = s.river[-1]
		b.x = clampf(last.x + b.dir * 60.0 * u, 70.0, 890.0)
		b.y = last.y
		b.z = 140.0 * Kit.swell(u)
		if t == 146:
			play("leap")
	else:
		b.z = 0.0
		b.tall = 210.0
	if t == 176:
		_fx("step", b.x, b.y)
		play("tap")
	if t >= 196:
		_rest()

func _puddle(x: float, y: float, r: float) -> void:
	for p in s.puddles:
		if absf(p.x - x) < r * 0.8 and absf(p.y - y) < 22.0:
			p.r = maxf(p.r, r)
			return
	s.puddles.append({"x": x, "y": y, "r": r, "t": 0 if s.t > 0 else 18, "n": s.puddles.size() * 7 + s.t})
	while s.puddles.size() > 9:
		s.puddles.pop_front()

func _fx(kind: String, x: float, y: float) -> void:
	s.fx.append({"kind": kind, "x": x, "y": y, "t0": s.t})

## Hit stop: his body, his warnings and the fist that hit him all wait together.
func _hold() -> void:
	s.stop -= 1
	s.boss.t -= 1
	for k in s.strikes:
		if k.t > 0 and k.t < table()[k.name].warn - 1:
			k.t -= 1
	var h: Dictionary = s.heroes[s.stop_by]
	if h.st in ["punch", "kick"]:
		h.t -= 1

## The hat, the puddles, the rain.
func _world() -> void:
	var b: Dictionary = s.boss
	s.fx = s.fx.filter(func(f): return s.t - f.t0 < 60)
	for p in s.puddles:
		p.t += 1
	if s.phase >= 2 and s.t % 150 == 0:
		_puddle(rand_float(90, 870), rand_float(370, 474), rand_float(36, 52))
	var hat: Dictionary = s.hat
	s.bare = s.bare + 1 if b.st == "bare" else 0
	hat.t += 1
	if hat.st == "fly":
		hat.x = clampf(hat.x + hat.vx, 34.0, 926.0)
		hat.z += hat.vz
		hat.vz -= 0.5
		hat.spin += hat.vx * 0.06
		if hat.z <= 0.0:
			hat.z = 0.0
			if hat.vz < -3.0:
				hat.vz = -hat.vz * 0.35
				hat.vx *= 0.6
				play("plop")
				_fx("step", hat.x, hat.y)
			else:
				hat.st = "floor"
				hat.vx = 0.0
				hat.spin = 0.0
	elif hat.st == "floor":
		hat.x = clampf(hat.x + hat.vx, 34.0, 926.0)
		hat.vx *= 0.9
		for h in s.heroes:
			if s.bare < LONG and Hero.touches(h, hat, hat.x, hat.y, 26.0, 0.0, 40.0) != "":
				hat.vx = h.dir * 7.0
				play("plop")
				_fx("hit", hat.x, hat.y - 14.0)
	# the thrown hat can be punched out of the air
	var flying := _hat_flying()
	if not flying.is_empty():
		for h in s.heroes:
			if Hero.touches(h, hat, flying.x, flying.y, 30.0, 80.0, 140.0) != "":
				s.strikes = s.strikes.filter(func(k): return k.name != "hat")
				_knock(h, Vector2(flying.x, flying.y), 110.0)
				break
	if b.st != "hat":
		s.strikes = s.strikes.filter(func(k): return k.name != "hat")

## Where the thrown hat is: {} when it is not in the air.
func _hat_flying() -> Dictionary:
	var out := {}
	var outbound := false
	for k in s.strikes:
		if k.name != "hat":
			continue
		if k.get("leg", 0) == 0:
			outbound = true
			if k.t > table().hat.warn:
				return {"x": k.x, "y": k.y, "k": k}
		else:
			out = {"x": k.x, "y": k.y, "k": k}
	return {} if outbound else out

## The hat comes off: it flies away from the blow, and he goes bare.
func _knock(h: Dictionary, at: Vector2, z: float) -> void:
	var hat: Dictionary = s.hat
	var away := 1.0 if at.x >= h.x else -1.0
	hat.st = "fly"
	hat.x = at.x
	hat.y = clampf(at.y + 4.0, Kit.Y_BACK + 4.0, Kit.Y_FRONT - 4.0)
	hat.z = z
	hat.vx = away * 3.4
	hat.vz = 5.0
	hat.spin = 0.0
	hat.t = 0
	s.stop = 5
	s.stop_by = h.slot
	s.chain = 0
	play("pop")
	_fx("hit", at.x, at.y - z)
	var b: Dictionary = s.boss
	if b.st in ["idle", "cane", "bow", "hat", "dance", "phase"]:
		s.strikes = s.strikes.filter(func(k): return not k.name in ["bow", "cane", "dance"])   # no blow without its body
		_to("bare")
		b.z = 0.0

func boss_hurt(kind: String, damage: int, h: Dictionary) -> int:
	var b: Dictionary = s.boss
	if b.st == "phase" or b.z < -100.0:
		return 0
	var bare: bool = s.hat.st != "on"
	_fx("hit", b.x - signf(b.x - h.x) * 30.0, b.y - b.z - (150.0 if b.st != "bow" else 100.0))
	var head_free: bool = b.st in ["idle", "cane", "bow", "dance"]
	var bent: bool = b.st == "bow" and b.t >= 38 and b.t < 104
	if not bare and head_free and (bent or kind == "air") and damage * 2 < b.hp:
		_knock(h, Vector2(b.x, b.y), 110.0 if bent else 196.0)
		return damage * 2
	if s.stop == 0:
		s.stop = 3
		s.stop_by = h.slot
	return damage * 2 if bare else damage

func phase_changed(_phase: int) -> void:
	var b: Dictionary = s.boss
	if b.st == "hat":
		var flying := _hat_flying()
		s.strikes = s.strikes.filter(func(k): return k.name != "hat")
		if b.t >= 30 and b.t < 102:
			var at: Vector2 = Vector2(flying.x, flying.y) if not flying.is_empty() else Vector2(b.x + b.dir * 80.0, b.y)
			_knock(s.heroes[0], at, 110.0)
			s.wait_phase = 1
			return
	if b.st in ["splash", "river", "bare", "pick"] or s.hat.st != "on":
		s.wait_phase = 1
		return
	s.strikes.clear()
	s.chain = 0
	b.z = 0.0
	b.tall = 210.0
	_to("phase")
	play("thunder")
	s.sky = s.t

func bot_goal(_p: int) -> Dictionary:
	var b: Dictionary = s.boss
	return {"x": b.x, "y": b.y, "attack": b.st != "phase" and b.z > -100.0}

func make_sounds() -> Dictionary:
	return {
		"tap": Synth.mix([Synth.tone(900, 700, 0.05, 0.25, "triangle"), Synth.hiss(0.06, 0.2, 0.3)]),
		"swish": Synth.mix([Synth.hiss(0.24, 0.45, 0.45), Synth.tone(300, 140, 0.18, 0.2, "triangle")]),
		"whoosh": Synth.hiss(0.32, 0.35, 0.75),
		"hum": Synth.after(Synth.tone(330, 392, 0.16, 0.22, "triangle", 0.03), Synth.tone(392, 494, 0.22, 0.22, "triangle", 0.03), 0.15),
		"bow": Synth.mix([Synth.tone(160, 60, 0.3, 0.6), Synth.hiss(0.12, 0.3, 0.5)]),
		"clap": Synth.mix([Synth.hiss(0.05, 0.6, 0.1), Synth.tone(500, 300, 0.05, 0.2)]),
		"whirr": Synth.mix([Synth.tone(520, 380, 0.45, 0.18, "square"), Synth.hiss(0.4, 0.2, 0.6)]),
		"catch": Synth.after(Synth.tone(600, 600, 0.06, 0.25, "triangle"), Synth.tone(900, 900, 0.1, 0.25, "triangle"), 0.06),
		"dive": Synth.mix([Synth.hiss(0.4, 0.55, 0.6), Synth.tone(400, 90, 0.3, 0.4)]),
		"bubble": Synth.after(Synth.tone(200, 420, 0.08, 0.3), Synth.after(Synth.tone(240, 500, 0.08, 0.3), Synth.tone(280, 600, 0.1, 0.3), 0.09), 0.09),
		"splash": Synth.mix([Synth.hiss(0.36, 0.55, 0.55), Synth.tone(240, 70, 0.22, 0.4)]),
		"leap": Synth.mix([Synth.tone(1400, 2200, 0.08, 0.18, "triangle"), Synth.after(Synth.tone(1500, 2400, 0.08, 0.18, "triangle"), Synth.hiss(0.3, 0.3, 0.5), 0.07)]),
		"pop": Synth.mix([Synth.tone(700, 1200, 0.08, 0.35, "triangle"), Synth.hiss(0.08, 0.4, 0.2)]),
		"oops": Synth.after(Synth.tone(700, 520, 0.14, 0.3, "triangle"), Synth.tone(560, 330, 0.3, 0.3, "triangle"), 0.13),
		"puff": Synth.hiss(0.22, 0.3, 0.2),
		"plop": Synth.mix([Synth.tone(240, 160, 0.1, 0.3), Synth.hiss(0.06, 0.25, 0.5)]),
		"snap": Synth.mix([Synth.hiss(0.04, 0.7, 0.05), Synth.tone(1800, 1200, 0.04, 0.2)]),
		"thunder": Synth.mix([Synth.hiss(1.2, 0.6, 0.93), Synth.tone(60, 34, 1.0, 0.5)]),
	}

# ---------------------------------------------------------------- the poses. x forward, y up is negative, feet at 0

func _pose(b: Dictionary) -> Dictionary:
	var t: float = b.t
	var st: String = b.st
	var w: float = s.foot
	var pace: float = s.pace
	var br := sin(s.t * 0.06)
	var p := {"lean": 3.0, "low": 0.0, "nod": Vector2(0, br * 1.5), "ha": 0.0, "a": Vector2(30, -110 + br * 2), "b": Vector2(24, -90),
		"fa": Vector2(16, 0), "fb": Vector2(-18, 0), "cane": 1.46, "tilt": 0.0, "slide": 0.0, "spin": 1.0, "inhand": 0.0}
	var g: float = maxf(pace, 0.45) if st == "idle" else pace
	var step := sin(w)
	p.fa += Vector2(cos(w) * 18, minf(step, 0.0) * 14) * g
	p.fb += Vector2(-cos(w) * 18, minf(-step, 0.0) * 14) * g
	p.lean += 5.0 * cos(w) * g       # the weight passes from foot to foot
	p.nod.x += 3.0 * cos(w - 0.7) * g
	match int(s.phase):
		1:
			p.low += (0.05 - 0.08 * absf(step)) * g        # waltz: down on the step, up between
		2:
			p.low += 0.1 * absf(step) * g                  # samba: a bounce on every step
			p.lean += 4.0 * sin(w * 2.0) * g
			if st == "idle":
				p.a = Vector2(42, -152 + 8 * absf(step))
		3:
			p.low += 0.03 * sin(w * 2.0) * g
	if st == "idle":
		p.cane = 1.46 + 0.14 * sin(w)
		p.b.y += 4.0 * absf(step) * g
	match st:
		"intro":
			var land := 1.0 - Kit.ease_out(Kit.span(t, 60, 82))
			var fix := Kit.swell(Kit.span(t, 82, 106))
			var bow := Kit.swell(Kit.span(t, 108, 138))
			p.low += 0.42 * land
			p.a = p.a.lerp(Vector2(64, -136), land).lerp(Vector2(30, -214), fix).lerp(Vector2(18, -136), bow)
			p.b = p.b.lerp(Vector2(-50, -128), land).lerp(Vector2(-46, -120), bow)
			p.cane = lerpf(1.46, 2.2, land)
			p.lean += 30.0 * bow - 6.0 * land
			p.nod += Vector2(10, 12) * bow
			p.ha += 0.3 * bow
			p.tilt = -0.2 * fix
		"cane":
			var back := Kit.ease_io(Kit.span(t, 0, 24))
			var sweep := Kit.ease_out(Kit.span(t, 29, 37))
			var home := Kit.ease_io(Kit.span(t, 44, 62))
			p.low += 0.34 * back * (1.0 - home)
			p.lean += (-14.0 * back + 32.0 * sweep) * (1.0 - home)
			p.b = p.b.lerp(Vector2(-64, -62), back).lerp(Vector2(76, -56), sweep).lerp(Vector2(24, -90), home)
			p.cane = lerpf(lerpf(lerpf(1.46, 2.75, back), 0.3, sweep), 1.46, home)
			p.a = p.a.lerp(Vector2(56, -128), back * (1.0 - home))
			p.fa.x += 26.0 * sweep * (1.0 - home)
			p.ha -= 0.15 * back * (1.0 - sweep)
		"bow":
			var up := Kit.ease_io(Kit.span(t, 0, 30))
			var hit := Kit.ease_out(Kit.span(t, 32, 38))
			var home := Kit.ease_io(Kit.span(t, 100, 120))
			var stuck := Kit.span(t, 38, 44) * (1.0 - home)
			p.lean += (-18.0 * up * (1.0 - hit) + 64.0 * hit) * (1.0 - home) + sin(t * 0.21) * 4.0 * stuck
			p.low += 0.26 * hit * (1.0 - home) - 0.07 * up * (1.0 - hit)
			p.nod += Vector2(22, 46) * hit * (1.0 - home)
			p.ha += (0.75 * hit - 0.25 * up * (1.0 - hit)) * (1.0 - home)
			p.a = p.a.lerp(Vector2(16, -138), up).lerp(Vector2(40, -60), hit * (1.0 - home))
			p.b = p.b.lerp(Vector2(-58, -132), up * (1.0 - home))
			p.fb.y -= 8.0 * up * (1.0 - hit)
			p.fa.x += 24.0 * hit * (1.0 - home)
			p.tilt = (0.35 * hit + 0.12 * sin(t * 0.33) * stuck) * (1.0 - home)
			p.slide = 8.0 * stuck + 3.0 * sin(t * 0.33) * stuck
			p.cane = lerpf(1.46, 2.5, up * (1.0 - home))
		"hat":
			var lift := Kit.ease_io(Kit.span(t, 0, 12))
			var wind := Kit.ease_io(Kit.span(t, 12, 28))
			var throw_ := Kit.ease_out(Kit.span(t, 28, 34))
			var catch_ := Kit.ease_out(Kit.span(t, 96, 102))
			var on := Kit.ease_io(Kit.span(t, 104, 116))
			p.a = p.a.lerp(Vector2(30, -212), lift).lerp(Vector2(-36, -150), wind).lerp(Vector2(92, -130), throw_)
			p.a = p.a.lerp(Vector2(74, -140), catch_).lerp(Vector2(30, -212), on * (1.0 - Kit.span(t, 112, 118)))
			p.b = p.b.lerp(Vector2(6, -218), lift * (1.0 - on))
			p.cane = lerpf(1.46, 1.95, lift * (1.0 - on))
			p.inhand = lift if t < 30 else (catch_ * (1.0 - on) if t >= 96 else 0.0)
			p.lean += (-12.0 * wind + 18.0 * throw_) * (1.0 - catch_) + 3.0 * sin(t * 0.15) * Kit.span(t, 34, 40)
			p.fa.y -= 6.0 * absf(sin(t * 0.25)) * Kit.span(t, 36, 44) * (1.0 - catch_)
		"dance":
			var gather := Kit.ease_io(Kit.span(t, 0, 8))
			var glide := Kit.span(t, 8, 30)
			var kick := Kit.ease_out(Kit.span(t, 34, 40))
			var home := Kit.ease_io(Kit.span(t, 48, 68))
			var open := Kit.swell(glide)
			p.spin = cos(TAU * Kit.ease_io(glide))
			p.low += 0.2 * gather * (1.0 - glide) + 0.12 * kick * (1.0 - home)
			p.lean += 8.0 * open + 36.0 * kick * (1.0 - home)
			p.a = p.a.lerp(Vector2(60, -156), open)
			p.b = p.b.lerp(Vector2(-54, -150), open)
			p.fa.x += 12.0 * open
			p.fb.x -= 12.0 * open
			p.fb = p.fb.lerp(Vector2(-122, -84), kick * (1.0 - home))
			p.ha += 0.2 * kick * (1.0 - home)
		"splash":
			var up := Kit.ease_io(Kit.span(t, 2, 12))
			p.low += 0.3 * Kit.swell(Kit.span(t, 0, 12))
			p.a = p.a.lerp(Vector2(40, -232), up)
			p.b = p.b.lerp(Vector2(26, -226), up)
			if t >= 52:
				var fly := Kit.span(t, 52, 80)
				var land := Kit.swell(Kit.span(t, 76, 92))
				p.spin = cos(TAU * 2.0 * Kit.ease_out(fly))
				p.a = Vector2(36, -236).lerp(Vector2(30, -110), Kit.span(t, 70, 90))
				p.b = Vector2(-26, -228).lerp(Vector2(24, -90), Kit.span(t, 70, 90))
				p.low = 0.36 * land
				p.fa = Vector2(8, -10 * Kit.swell(fly))
				p.fb = Vector2(-6, -16 * Kit.swell(fly))
		"river":
			var crouch := Kit.ease_io(Kit.span(t, 0, 12))
			var land := 1.0 - Kit.ease_out(Kit.span(t, 176, 194))
			if t < 100:
				p.low += 0.36 * crouch
				p.a = p.a.lerp(Vector2(-30, -92), crouch)
				p.b = p.b.lerp(Vector2(-42, -98), crouch)
				p.lean += 18.0 * crouch
			else:
				p.low += 0.4 * land
				p.a = p.a.lerp(Vector2(66, -150), land)
				p.b = p.b.lerp(Vector2(-56, -140), land)
		"bare":
			var slap := Kit.overshoot(Kit.span(t, 0, 8))
			p.a = p.a.lerp(Vector2(16, -218), slap)
			p.b = p.b.lerp(Vector2(2, -216), slap)
			p.low = 0.06 + 0.04 * absf(step) * pace
			p.fa = Vector2(8 + cos(w) * 8 * pace, minf(step, 0.0) * 8 * pace)
			p.fb = Vector2(-8 - cos(w) * 8 * pace, minf(-step, 0.0) * 8 * pace)
			p.ha = 0.32
			p.nod = Vector2(4, 8)
			p.cane = 1.95
			p.lean = -4.0 + sin(t * 0.9) * 3.0 * (1.0 - Kit.span(t, 0, 24)) + 4.0 * pace
		"pick":
			var crouch := Kit.swell(Kit.span(t, 0, 30))
			var reach := Kit.ease_io(Kit.span(t, 0, 14))
			var put := Kit.ease_io(Kit.span(t, 14, 28))
			var home := Kit.ease_io(Kit.span(t, 28, 36))
			p.low += 0.44 * crouch
			p.lean += 30.0 * crouch
			p.a = Vector2(16, -218).lerp(Vector2(66, -26), reach).lerp(Vector2(30, -212), put).lerp(p.a, home)
			p.b = Vector2(2, -216).lerp(p.b, Kit.span(t, 8, 20))
			p.inhand = 1.0 if t >= 14 and t < 30 else 0.0
			p.tilt = 0.3 * Kit.swell(Kit.span(t, 26, 36))
		"phase":
			var turn := Kit.ease_io(Kit.span(t, 0, 24))
			var tap := Kit.swell(Kit.span(t, 22, 30))
			var snap := Kit.ease_out(Kit.span(t, 30, 38))
			var open := Kit.overshoot(Kit.span(t, 40, 54)) * (1.0 - Kit.ease_io(Kit.span(t, 56, 64)))
			p.spin = cos(TAU * turn)
			p.low += 0.12 * tap + 0.1 * open
			p.a = p.a.lerp(Vector2(40, -176), snap).lerp(Vector2(76, -186), open)
			p.b = p.b.lerp(Vector2(-60, -170), open)
			p.cane = lerpf(1.46, 1.3, tap)
			p.lean += -10.0 * open
			p.ha -= 0.2 * open
		"defeat":
			var hit := Kit.ease_out(Kit.span(t, 0, 10))
			p.lean += -26.0 * hit + sin(t * 0.8) * 6.0 * hit
			p.a = p.a.lerp(Vector2(52, -200), hit)
			p.b = p.b.lerp(Vector2(-44, -192), hit)
			p.ha -= 0.3 * hit
			p.cane = lerpf(1.46, 2.6, hit)
	return p

func _now(b: Dictionary) -> Dictionary:
	var p := _pose(b)
	var old: Dictionary = s.last if b.st == "defeat" else s.from
	var u := Kit.ease_io(Kit.span(b.t, 0, 9))
	if u < 1.0 and not old.is_empty():
		for key in p:
			p[key] = lerp(old[key], p[key], u)
	return p

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var b: Dictionary = s.boss
	for p in s.puddles:
		_puddle_draw(c, p)
	draw_warnings(c)
	var order := []
	for h in s.heroes:
		order.append([h.y, 0, h])
	order.append([b.y, 1, b])
	var hat: Dictionary = s.hat
	if hat.st == "floor" or (hat.st == "fly" and b.st != "defeat"):
		order.append([hat.y, 2, hat])
	var flying := _hat_flying()
	if not flying.is_empty():
		order.append([flying.y + 1.0, 3, flying])
	order.sort_custom(func(p, q): return p[0] < q[0])
	for one in order:
		match one[1]:
			0: Hero.draw(c, one[2], s.t)
			1: _boss(c, b)
			2: _floor_hat(c, one[2])
			3: _thrown_hat(c, one[2])
	for f in s.fx:
		_effect(c, f)
	_weather(c)

func _col(col: Color) -> Color:
	return Color.WHITE if s.boss.flash > 3 else col

func _boss(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var st: String = b.st
	if st == "intro":
		_intro(c, b)
		return
	if st == "defeat":
		_defeat(c, b)
		return
	if st == "river" and t >= 12 and t < 170:
		_river_draw(c, b)
		return
	if st == "splash" and t >= 12 and t < 52:
		_splash_draw(c, b)
		return
	var p := _now(b)
	var at := Vector2(b.x, b.y)
	Kit.shadow(c, at, 130, maxf(b.z, 0.0))
	p.lean -= maxf(b.flash - 1, 0.0) * 2.6
	var face: float = (b.dir if s.over != "" else s.face) * p.spin
	if absf(face) < 0.5:              # never thinner than half
		face = 0.5 if face >= 0.0 else -0.5
	c.draw_set_transform(at - Vector2(0, maxf(b.z, 0.0)), 0.0, Vector2(face, 1.0))
	_man(c, b, p, _hat_on_body(b), true)
	c.draw_set_transform(Vector2.ZERO)

## Is the hat drawn on his head (or in his hand) now?
func _hat_on_body(b: Dictionary) -> bool:
	if s.hat.st == "hand":
		return true
	if s.hat.st != "on":
		return false
	if b.st == "hat" and b.t >= 30 and b.t < 102:
		return false
	if b.st == "intro" and b.t < 84:
		return false
	return true

## The man in white. Local: x forward, feet at 0.
func _man(c: CanvasItem, b: Dictionary, p: Dictionary, hat: bool, alive: bool) -> void:
	var low: float = p.low
	var lean: float = p.lean
	var hip := Vector2(lean * 0.2, -88 + low * 44)
	var chest := Vector2(4 + lean * 0.75, -146 + low * 58)
	var head: Vector2 = chest + Vector2(10 + lean * 0.22, -40) + p.nod
	var suit := _col(SUIT)
	var shade := _col(SHADE)
	var pink := _col(PINK)
	var hb: Vector2 = p.b
	var ha_: Vector2 = p.a
	var dir := Vector2.from_angle(p.cane)
	if alive:
		_cane(c, hb - dir * 10.0, hb + dir * 86.0)
	_arm(c, chest + Vector2(-12, -8), hb, shade, pink.darkened(0.12), alive)
	_tails(c, hip, suit, shade)
	_leg(c, hip + Vector2(-8, 4), p.fb, shade)
	_leg(c, hip + Vector2(8, 4), p.fa, suit)
	# the jacket
	var body := PackedVector2Array([chest + Vector2(-22, -14), chest + Vector2(20, -15), hip + Vector2(22, -6), hip + Vector2(27, 18),
		hip + Vector2(-23, 16), hip + Vector2(-20, -6)])
	Kit.shape(c, body, suit, 3.5)
	c.draw_colored_polygon(PackedVector2Array([chest + Vector2(-20, -12), chest + Vector2(-6, -12), hip + Vector2(-8, 14), hip + Vector2(-21, 14)]), shade)
	c.draw_line(chest + Vector2(-18, -13), chest + Vector2(16, -14), suit.lightened(0.5), 3)
	if alive:
		# shirt, bow tie, lapels, flower
		c.draw_colored_polygon(PackedVector2Array([chest + Vector2(2, -14), chest + Vector2(17, -15), chest + Vector2(10, 10)]), _col(PINK_LIGHT))
		c.draw_polyline(PackedVector2Array([chest + Vector2(0, -15), chest + Vector2(9, 12), hip + Vector2(14, -8)]), Kit.INK, 2.5)
		c.draw_polyline(PackedVector2Array([chest + Vector2(19, -15), chest + Vector2(11, 12)]), Kit.INK, 2.5)
		Kit.shape(c, PackedVector2Array([chest + Vector2(4, -13), chest + Vector2(16, -9), chest + Vector2(16, -17)]), _col(BAND), 2)
		Kit.shape(c, PackedVector2Array([chest + Vector2(4, -13), chest + Vector2(-6, -9), chest + Vector2(-6, -17)]), _col(BAND), 2)
		for i in 5:
			var a: float = TAU * i / 5.0 + s.t * 0.01
			Kit.disc(c, chest + Vector2(-2, 2) + Vector2.from_angle(a) * 4.5, 3.5, _col(FLOWER), 1.5)
		c.draw_circle(chest + Vector2(-2, 2), 2.2, _col(STRAW))
		for i in 2:
			Kit.disc(c, chest.lerp(hip, 0.62 + i * 0.2) + Vector2(15, 0), 2.4, shade, 1.5)
	else:
		c.draw_colored_polygon(PackedVector2Array([chest + Vector2(-4, -15), chest + Vector2(18, -15), chest + Vector2(8, -2)]), Kit.INK)
	if alive:
		Kit.limb(c, chest + Vector2(6, -16), head + Vector2(-6, 12), 10, 9, pink, 3)
		_head(c, head, p.ha, pink, s.hat.st != "on" and b.st in ["bare", "pick"])
		if hat:
			var top: Vector2 = head + Vector2(-3 + p.slide, -18).rotated(p.ha)
			var ang: float = p.ha * 0.6 + p.tilt + s.hl - 0.08
			var u: float = p.inhand
			if b.st == "pick":
				u = 1.0 if s.hat.st == "hand" else 0.0
			_hat(c, top.lerp(ha_ + Vector2(6, -12), u), lerpf(ang, -0.5, u), 1.0)
	_arm(c, chest + Vector2(10, -8), ha_, suit, pink, alive)

func _arm(c: CanvasItem, from: Vector2, hand: Vector2, sleeve: Color, skin: Color, alive: bool) -> void:
	var elbow := Kit.joint(from, hand, 40, 40, -1)
	Kit.limb(c, from, elbow, 11, 10, sleeve, 3)
	Kit.limb(c, elbow, hand, 10, 9, sleeve, 3)
	if alive:
		Kit.disc(c, hand, 8, skin, 2.5)
	else:
		c.draw_circle(hand, 6, Kit.INK)

func _leg(c: CanvasItem, from: Vector2, foot: Vector2, col: Color) -> void:
	var ankle := foot + Vector2(0, -8)
	var knee := Kit.joint(from, ankle, 46, 46, 1)
	Kit.limb(c, from, knee, 13, 11, col, 3)
	Kit.limb(c, knee, ankle, 11, 9, col, 3)
	Kit.limb(c, foot + Vector2(-5, -5), foot + Vector2(13, -4), 8, 6, _col(SHOE), 3)
	c.draw_circle(foot + Vector2(13, -4), 5, _col(SUIT))

func _tails(c: CanvasItem, hip: Vector2, suit: Color, shade: Color) -> void:
	var lag: float = clampf(s.coat, -10.0, 46.0)
	var flutter := sin(s.t * 0.35) * clampf(absf(lag) * 0.12, 0.0, 4.0)
	var tip := hip + Vector2(-26 - lag * 1.1, 54 - absf(lag) * 0.35 + flutter)
	Kit.shape(c, PackedVector2Array([hip + Vector2(4, 4), hip + Vector2(-22, 0), tip + Vector2(-6, 0), tip + Vector2(8, 6), hip + Vector2(6, 24)]), shade, 3)
	c.draw_line(hip + Vector2(-6, 12), tip + Vector2(2, 2), Kit.INK, 2)
	c.draw_line(hip + Vector2(-14, 4), tip + Vector2(-4, 0), suit, 2)

func _cane(c: CanvasItem, a: Vector2, b: Vector2) -> void:
	Kit.limb(c, a, b, 3.5, 3.5, _col(CANE), 2.5)
	for i in 3:
		var m := a.lerp(b, 0.25 + i * 0.25)
		var n := (b - a).normalized().orthogonal() * 4.5
		c.draw_line(m - n, m + n, STRAW_DARK, 2)
	Kit.disc(c, a, 5, _col(STRAW_DARK), 2)

## The head of the river dolphin: melon, long beak, small eye, a polite smile. at = middle of the melon.
func _head(c: CanvasItem, at: Vector2, ang: float, pink: Color, bare: bool) -> void:
	var b1 := at + Vector2(14, 5).rotated(ang)
	var b2 := at + Vector2(34, 9).rotated(ang)
	var b3 := at + Vector2(54, 14).rotated(ang)
	Kit.limb(c, b1, b2, 9, 6, pink, 3)
	Kit.limb(c, b2, b3, 6, 4, pink, 3)
	Kit.disc(c, at, 20, pink, 3)
	c.draw_polyline(PackedVector2Array([b3 + Vector2(-3, 3).rotated(ang), b2 + Vector2(0, 4).rotated(ang), b1 + Vector2(0, 4).rotated(ang),
		at + Vector2(9, 6).rotated(ang), at + Vector2(6, 2).rotated(ang)]), Kit.INK, 2)
	for i in 3:
		c.draw_circle(at + Vector2(22 + i * 9, 4 + i * 1.5).rotated(ang), 1.2, PINK_DARK)
	var eye := at + Vector2(9, -3).rotated(ang)
	var cheek := at + Vector2(3, 8).rotated(ang)
	if bare:
		c.draw_polyline(PackedVector2Array([eye + Vector2(-4, 1), eye + Vector2(0, -3), eye + Vector2(4, 1)]), Kit.INK, 2.5)
		c.draw_circle(cheek, 7, Color(1.0, 0.3, 0.45, 0.75))
		for i in 3:
			c.draw_line(cheek + Vector2(-5 + i * 4, 3), cheek + Vector2(-2 + i * 4, -3), Color(0.8, 0.15, 0.3), 1.5)
		var hole := at + Vector2(-4, -18).rotated(ang)
		c.draw_circle(hole, 3.5, Kit.INK)
	else:
		c.draw_circle(eye, 3.2, Kit.INK)
		c.draw_circle(eye + Vector2(-1, -1), 1.1, Color.WHITE)
		c.draw_arc(eye, 5.0, PI + 0.4, TAU - 0.4, 6, Kit.INK, 2)
		c.draw_circle(cheek, 5, Color(PINK_DARK, 0.55))

## A straw hat: brim, crown, red band, the weave. at = the middle of the brim.
func _hat(c: CanvasItem, at: Vector2, ang: float, k: float) -> void:
	var brim := PackedVector2Array()
	var top := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		brim.append(at + (Vector2(cos(a) * 40, sin(a) * 8 + 1) * k).rotated(ang))
		top.append(at + (Vector2(cos(a) * 37, sin(a) * 5 - 1) * k).rotated(ang))
	Kit.shape(c, brim, _col(STRAW_DARK), 3)
	c.draw_colored_polygon(top, _col(STRAW))
	for i in 10:
		var a := TAU * (i + 0.5) / 10.0
		var o := Vector2(cos(a) * 36, sin(a) * 5.5)
		c.draw_line(at + (o * 0.75 * k).rotated(ang), at + (o * k).rotated(ang), STRAW_DARK, 1.5)
	var crown := PackedVector2Array()
	for v in [Vector2(-19, -2), Vector2(-17, -19), Vector2(-9, -25), Vector2(9, -25), Vector2(17, -19), Vector2(19, -2)]:
		crown.append(at + (v * k).rotated(ang))
	Kit.shape(c, crown, _col(STRAW), 3)
	var band := PackedVector2Array()
	for v in [Vector2(-19, -2), Vector2(19, -2), Vector2(18.3, -9), Vector2(-18.3, -9)]:
		band.append(at + (v * k).rotated(ang))
	c.draw_colored_polygon(band, _col(BAND))
	for i in 4:
		c.draw_line(at + (Vector2(-14 + i * 9, -11) * k).rotated(ang), at + (Vector2(-10 + i * 9, -23) * k).rotated(ang), STRAW_DARK, 1.5)
		c.draw_line(at + (Vector2(-10 + i * 9, -11) * k).rotated(ang), at + (Vector2(-15 + i * 9, -22) * k).rotated(ang), STRAW_DARK.lightened(0.2), 1.2)
	c.draw_line(at + (Vector2(-14, -23) * k).rotated(ang), at + (Vector2(8, -24) * k).rotated(ang), STRAW.lightened(0.4), 2)
	for i in 3:
		var root := at + (Vector2(-38 + i * 3, 2 + i) * k).rotated(ang)
		c.draw_line(root, root + (Vector2(-7, 2 + i * 2) * k).rotated(ang), STRAW_DARK, 1.5)

func _floor_hat(c: CanvasItem, hat: Dictionary) -> void:
	Kit.shadow(c, Vector2(hat.x, hat.y), 80, hat.z)
	_hat(c, Vector2(hat.x, hat.y - hat.z - 6.0), hat.spin, 1.0)

func _thrown_hat(c: CanvasItem, f: Dictionary) -> void:
	var z := 112.0 + 6.0 * sin(s.t * 0.4)
	var at := Vector2(f.x, f.y - z)
	var k: Dictionary = f.k
	var back := -signf(k.vx) if k.vx != 0.0 else 1.0
	Kit.shadow(c, Vector2(f.x, f.y), 70, z)
	for i in 3:
		var y := -6.0 + i * 8.0
		c.draw_line(at + Vector2(back * 40, y), at + Vector2(back * (70 + i * 14), y + 2), Color(1, 1, 1, 0.5), 3)
	_hat(c, at, 0.28 * sin(s.t * 0.6), 1.0)
	c.draw_arc(at + Vector2(0, -8), 46, -0.6 + s.t * 0.7, 0.6 + s.t * 0.7, 6, Color(1, 1, 1, 0.55), 2)

# ---------------------------------------------------------------- the dolphin and the change

## A body along +x from tail to beak, at the size of the game. m 0 = the man stretched out as a diver, m 1 = the dolphin.
func _morph(c: CanvasItem, pos: Vector2, ang: float, flip: float, m: float, k: float, hat: bool, wave := 0.0) -> void:
	if k < 0.05:
		return
	c.draw_set_transform(pos, ang, Vector2(k, flip * k))
	var man := [Vector2(66, 10), Vector2(38, -2), Vector2(8, 0), Vector2(-28, 0), Vector2(-60, 0), Vector2(-90, 0)]
	var fish := [Vector2(64, 6), Vector2(36, -4), Vector2(8, 0), Vector2(-24, 2), Vector2(-54, -2 - 26 * wave), Vector2(-70, -6 - 44 * wave)]
	var rm := [4.0, 19.0, 24.0, 20.0, 12.0, 10.0]
	var rf := [4.0, 20.0, 25.0, 21.0, 10.0, 6.0]
	var pts := []
	var rad := []
	for i in 6:
		pts.append(man[i].lerp(fish[i], m))
		rad.append(lerpf(rm[i], rf[i], m))
	var pink := _col(PINK)
	var cols := [pink, pink, _col(SUIT).lerp(pink, m), _col(SUIT).lerp(pink, m), _col(SHADE).lerp(pink, m), _col(SHOE).lerp(pink, m)]
	# the flipper behind, then the flukes
	if m > 0.5:
		var fk := (m - 0.4) / 0.6
		Kit.limb(c, Vector2(4, 12), Vector2(4, 12) + Vector2(-18, 24) * fk, 9 * fk, 4 * fk, _col(PINK_DARK), 3)
		var tail: Vector2 = pts[5]
		var swing := sin(s.t * 0.5) * 0.5 * wave
		var fl := PackedVector2Array()
		for v in [Vector2(4, 0), Vector2(-14, -20), Vector2(-22, -18), Vector2(-12, 0), Vector2(-22, 18), Vector2(-14, 20)]:
			fl.append(tail + (v * fk).rotated(-wave * 1.2 + swing))
		Kit.shape(c, fl, _col(PINK_DARK), 3)
	if m < 0.6:
		var mk := 1.0 - m / 0.6
		Kit.shape(c, PackedVector2Array([pts[3] + Vector2(8, 10), pts[3] + Vector2(-30, 14 + 10 * mk), pts[3] + Vector2(-6, 4)]), _col(SHADE), 3)
	for i in 5:
		var a: Vector2 = pts[i]
		var bb: Vector2 = pts[i + 1]
		c.draw_circle(a, rad[i] + 3.0, Kit.INK)
		c.draw_circle(bb, rad[i + 1] + 3.0, Kit.INK)
		c.draw_colored_polygon(Kit._cone(a, bb, rad[i] + 3.0, rad[i + 1] + 3.0), Kit.INK)
	for i in 5:
		Kit.limb(c, pts[i], pts[i + 1], rad[i], rad[i + 1], cols[i].lerp(cols[i + 1], 0.5), 0.0)
	var head: Vector2 = pts[1]
	if m < 0.6:
		var mk := 1.0 - m / 0.6
		var sh: Vector2 = pts[2] + Vector2(4, 6)
		var hand: Vector2 = pts[3] + Vector2(-6, 12 + 6 * mk)
		Kit.limb(c, sh, hand, 9 * mk + 2, 8 * mk + 2, _col(SUIT), 3)
		Kit.disc(c, hand, 7 * mk + 1, pink, 2)
		for i in 5:
			Kit.disc(c, pts[2] + Vector2(10, -10) + Vector2.from_angle(TAU * i / 5.0) * 4.0 * mk, 3.0 * mk + 0.5, _col(FLOWER), 1.5)
	if m > 0.5:
		var fk := (m - 0.5) / 0.5
		c.draw_colored_polygon(PackedVector2Array([pts[2] + Vector2(10, 10), pts[3] + Vector2(0, 12), pts[4] + Vector2(0, 5), pts[3] + Vector2(-4, 20), pts[2] + Vector2(6, 20)]), Color(PINK_LIGHT, fk))
		Kit.shape(c, PackedVector2Array([pts[3] + Vector2(10, -19), pts[3] + Vector2(-4, -26 * fk - 18), pts[3] + Vector2(-16, -18)]), pink, 2.5)
		c.draw_circle(head + Vector2(8, -2), 3.0, Kit.INK)
		c.draw_circle(head + Vector2(7, -3), 1.0, Color.WHITE)
		c.draw_polyline(PackedVector2Array([pts[0] + Vector2(-4, 1), head + Vector2(16, 8), head + Vector2(8, 6)]), Kit.INK, 2)
	else:
		c.draw_circle(head + Vector2(8, -2), 3.0, Kit.INK)
		c.draw_polyline(PackedVector2Array([pts[0] + Vector2(-4, 1), head + Vector2(16, 8), head + Vector2(8, 6)]), Kit.INK, 2)
	if hat:
		_hat(c, head + Vector2(-4, -rad[1] + 2), -0.15, 0.9)
	if m > 0.1 and m < 0.9:
		var w := Kit.swell((m - 0.1) / 0.8)
		for i in 12:
			var a := TAU * i / 12.0 + m * 3.0
			var q := Vector2(cos(a) * (60.0 + 40.0 * m), sin(a) * 40.0)
			Kit.disc(c, q, 3.0 + 4.0 * w * Kit.noise(i + 5), WATER_LIGHT.lightened(0.4), 1.5)
		c.draw_arc(Vector2.ZERO, 70.0 + 30.0 * m, 0, TAU, 24, Color(1, 1, 1, 0.5 * w), 3)
	c.draw_set_transform(Vector2.ZERO)

func _intro(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var land := Vector2(b.x, b.y)
	var from := Vector2(930, 352)
	if t < 10:
		for i in 2:
			var r := 10.0 + (t + i * 6) * 3.0
			c.draw_arc(from + Vector2(0, -6), r, PI + 0.4, TAU - 0.4, 10, Color(1, 1, 1, 0.6), 2)
		return
	if t < 60:
		var u := Kit.span(t, 10, 60)
		var m := 1.0 - Kit.ease_io(Kit.span(t, 42, 60))
		var g := from.lerp(land, u)
		var z := 150.0 * Kit.swell(u)
		var vel := Vector2(land.x - from.x, land.y - from.y - 150.0 * PI * cos(u * PI))
		var ang := lerp_angle(-PI * 0.5, vel.angle(), m)
		var up := 1.0 - m
		Kit.shadow(c, g, 120, z)
		_morph(c, Vector2(g.x, g.y - z - 88.0 * up), ang, -1.0, m, 1.0, t < 40)
		if t >= 40:
			var hu := Kit.span(t, 40, 84)
			var hat_at := Vector2(lerpf(g.x - 30.0, land.x - 4.0, hu), lerpf(g.y - z - 140.0, land.y - 232.0, hu) - 70.0 * Kit.swell(hu))
			_hat(c, hat_at, t * 0.3, 1.0)
		return
	if t < 84:
		var hu := Kit.span(t, 40, 84)
		var hat_at := Vector2(lerpf(land.x + 60.0, land.x - 4.0, hu), lerpf(land.y - 260.0, land.y - 216.0, hu) - 70.0 * Kit.swell(hu))
		var p := _pose(b)
		Kit.shadow(c, land, 130)
		c.draw_set_transform(land, 0.0, Vector2(-1, 1))
		_man(c, b, p, false, true)
		c.draw_set_transform(Vector2.ZERO)
		_splash(c, land, t - 60.0, 1.2, 5)
		_hat(c, hat_at, (84.0 - t) * 0.35, 1.0)
		return
	var p := _pose(b)
	Kit.shadow(c, land, 130)
	c.draw_set_transform(land, 0.0, Vector2(-1, 1))
	_man(c, b, p, true, true)
	c.draw_set_transform(Vector2.ZERO)
	if t < 100:
		_star(c, land + Vector2(4, -230), t - 84.0)

func _river_draw(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var g := Vector2(b.x, b.y)
	var z: float = b.z
	var ang := 0.0
	var m := 1.0
	var k := 1.0
	var flip := 1.0 if b.dir > 0 else -1.0
	if t < 26:
		var u := Kit.span(t, 12, 26)
		var a := Vector2(s.move.x0, s.move.y0)
		var bb: Vector2 = s.river[0]
		m = Kit.ease_io(Kit.span(t, 12, 20))
		var vel := Vector2(bb.x - a.x, bb.y - a.y - 70.0 * PI * cos(u * PI))
		ang = lerp_angle(-PI * 0.5, vel.angle(), Kit.ease_out(Kit.span(t, 12, 18)))
		flip = 1.0 if bb.x >= a.x else -1.0
		k = 1.0 - Kit.ease_in(Kit.span(t, 21, 26)) * 0.9
		g.y -= 88.0 * (1.0 - Kit.ease_out(Kit.span(t, 12, 18)))
	elif t < 146:
		var i := int(t - 26) / 30
		var u := fposmod(t - 26.0, 30.0) / 30.0
		if s.river.size() > i + 1:
			var a: Vector2 = s.river[i]
			var bb: Vector2 = s.river[i + 1]
			var vel := Vector2(bb.x - a.x, bb.y - a.y - 120.0 * PI * cos(u * PI))
			ang = vel.angle()
			flip = 1.0 if bb.x >= a.x else -1.0
		k = clampf(z / 34.0, 0.1, 1.0)
	else:
		var u := Kit.span(t, 146, 176)
		m = 1.0 - Kit.ease_io(Kit.span(t, 152, 168))
		var vel := Vector2(b.dir * 60.0, -140.0 * PI * cos(u * PI))
		ang = lerp_angle(-PI * 0.5, vel.angle(), m)
		k = clampf(0.1 + (t - 146.0) / 6.0, 0.1, 1.0)
		g.y -= 88.0 * (1.0 - m)
	Kit.shadow(c, Vector2(b.x, b.y), 110 * k, z)
	_morph(c, Vector2(g.x, g.y - z), ang, flip, m, k, true, 0.0)
	if t < 24.0:
		_star(c, Vector2(g.x, g.y - z), t - 14.0)
	elif t >= 150.0:
		_star(c, Vector2(g.x, g.y - z), t - 158.0)

func _splash_draw(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var m: Dictionary = s.move
	if t < 24:
		var surface := Vector2(m.x0, m.y0)
		var k := 1.0 - Kit.ease_in(Kit.span(t, 12, 24))
		var p := _now(b)
		var face: float = maxf(absf(s.face), 0.5) * (1.0 if s.face >= 0.0 else -1.0)
		c.draw_set_transform(surface - Vector2(0, 236.0 * k), 0.0, Vector2(face, -k))
		_man(c, b, p, true, true)
		c.draw_set_transform(Vector2.ZERO)
		return
	# under the street: the hat sails like a fin, then bubbles at the far puddle
	var at := Vector2(b.x, b.y)
	var bob := sin(t * 0.6) * 2.0
	var dx: float = signf(m.x1 - m.x0)
	if t < 46:
		for i in 3:
			var back := Vector2(-dx * (20 + i * 16), 0)
			c.draw_line(at + back + Vector2(0, -2), at + back + Vector2(-dx * 18, -8 - i * 3), Color(1, 1, 1, 0.6 - i * 0.15), 3)
			c.draw_line(at + back + Vector2(0, 2), at + back + Vector2(-dx * 18, 8 + i * 3), Color(1, 1, 1, 0.6 - i * 0.15), 3)
	for i in 3:
		var u := fposmod(t * 0.05 + i / 3.0, 1.0)
		c.draw_arc(at, 20.0 + 40.0 * u, 0, TAU, 16, Color(WATER_LIGHT, 0.7 * (1.0 - u)), 2)
	if t >= 40:
		for i in 6:
			var u := fposmod(t * 0.08 + Kit.noise(i), 1.0)
			var q := at + Vector2((Kit.noise(i + 9) - 0.5) * 70, (Kit.noise(i + 20) - 0.5) * 16 - u * 22)
			Kit.disc(c, q, 2.0 + 5.0 * u, WATER_LIGHT.lightened(0.3), 1.5)
	_hat(c, at + Vector2(0, -2 + bob), 0.1 * sin(t * 0.4), 1.0)

func _defeat(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var at := Vector2(b.x, b.y)
	var face: float = b.dir
	var hat_was: bool = s.hat.st in ["on", "hand", "fly"]
	if t < 24:
		var p := _now(b)
		Kit.shadow(c, at, 130)
		c.draw_set_transform(at, 0.0, Vector2(face, 1.0))
		_man(c, b, p, false, true)
		c.draw_set_transform(Vector2.ZERO)
	else:
		var f := Kit.ease_in(Kit.span(t, 24, 44))
		var settle := Kit.swell(Kit.span(t, 44, 54)) * 0.08
		var wriggle := sin(t * 0.9) * 0.05 * Kit.swell(Kit.span(t, 54, 84))
		var p := _pose(b)
		p.a = Vector2(30, -70)
		p.b = Vector2(-26, -70)
		p.lean = 0.0
		p.low = 0.0
		p.fa = Vector2(22, 0)
		p.fb = Vector2(-22, 0)
		Kit.shadow(c, at, 150)
		c.draw_set_transform(at, 0.0, Vector2(face * (1.0 + 0.5 * f + wriggle), 1.0 - 0.8 * f + settle - wriggle))
		_man(c, b, p, false, false)
		c.draw_set_transform(Vector2.ZERO)
	if hat_was:
		var hu := Kit.span(t, 6, 50)
		var top := Vector2(at.x - face * 6.0, lerpf(at.y - 212.0, at.y - 52.0, Kit.ease_in(hu)) - 90.0 * Kit.swell(hu))
		if t >= 50:
			top = Vector2(at.x - face * 6.0, at.y - 52.0 + 30.0 * Kit.span(t, 50, 56))
		_hat(c, top, t * 0.25 * (1.0 - Kit.span(t, 6, 50)) + 0.2, 1.0)
	if t < 84:
		return
	# the dolphin slides out over the wet ground, stops, waves, slides off
	var side := -1.0 if at.x > 480.0 else 1.0
	var go := 230.0 * Kit.ease_out(Kit.span(t, 84, 150)) + 760.0 * Kit.ease_in(Kit.span(t, 206, 250))
	var d := at + Vector2(side * (40.0 + go), 6.0)
	var shine := PackedVector2Array([at + Vector2(side * 30, 6), d])
	c.draw_polyline(shine, Color(WATER_LIGHT, 0.5), 10)
	c.draw_polyline(shine, Color(1, 1, 1, 0.5), 3)
	var wave := Kit.ease_io(Kit.span(t, 150, 166)) * (1.0 - Kit.ease_io(Kit.span(t, 196, 208)))
	var look := wave
	Kit.shadow(c, d, 140)
	var lift := 4.0 * Kit.swell(Kit.span(t, 84, 96))
	_morph(c, d + Vector2(0, -24 - lift), (-0.12 - 0.2 * look) if side > 0 else (PI + 0.12 + 0.2 * look), 1.0 if side > 0 else -1.0, 1.0, 0.8, false, wave)
	if t < 150:
		for i in 3:
			var q := d + Vector2(-side * (60 + i * 18), -4 - i * 3)
			c.draw_circle(q, 6.0 - i * 1.5, Color(1, 1, 1, 0.6))

# ---------------------------------------------------------------- floor, water, weather

func _puddle_draw(c: CanvasItem, p: Dictionary) -> void:
	var k := Kit.overshoot(Kit.span(p.t, 0, 18))
	var r: float = p.r * k
	if r < 4.0:
		return
	var at := Vector2(p.x, p.y)
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		var wob := 1.0 + 0.08 * sin(a * 3.0 + p.n)
		outer.append(at + Vector2(cos(a) * r * wob, sin(a) * r * 0.3 * wob))
		inner.append(at + Vector2(cos(a) * r * 0.85 * wob, sin(a) * r * 0.22 * wob - 1.5))
	c.draw_colored_polygon(outer, Color(0.1, 0.12, 0.24, 0.5))
	c.draw_colored_polygon(inner, Color(WATER.lerp(Color("5b3f8a"), 0.35), 0.8))
	var rim := PackedVector2Array()
	for i in 9:
		var a := 0.25 + (PI - 0.5) * i / 8.0
		rim.append(at + Vector2(cos(a) * r * 0.97, sin(a) * r * 0.29))
	c.draw_polyline(rim, Color(WATER_LIGHT, 0.55), 2.5)
	c.draw_line(at + Vector2(-r * 0.5, -1), at + Vector2(r * 0.1, -1), Color(GLOW, 0.75), 3)
	c.draw_line(at + Vector2(-r * 0.2, 3), at + Vector2(r * 0.45, 3), Color(GLOW, 0.5), 2)
	c.draw_line(at + Vector2(r * 0.2, -4), at + Vector2(r * 0.55, -4), Color(WATER_LIGHT, 0.6), 2)
	if s.phase >= 2:
		var u := fposmod(s.t * 0.03 + Kit.noise(int(p.n)), 1.0)
		var q := at + Vector2((Kit.noise(int(p.n) + 3) - 0.5) * r, 0)
		c.draw_set_transform(q, 0.0, Vector2(1.0, 0.3))
		c.draw_arc(Vector2.ZERO, 4.0 + 18.0 * u, 0, TAU, 14, Color(1, 1, 1, 0.5 * (1.0 - u)), 3)
		c.draw_set_transform(Vector2.ZERO)

func _splash(c: CanvasItem, at: Vector2, age: float, size: float, seed_n: int) -> void:
	if age < 0.0 or age > 36.0:
		return
	var u := age / 36.0
	c.draw_set_transform(at, 0.0, Vector2(1.0, 0.3))
	c.draw_arc(Vector2.ZERO, (20.0 + 70.0 * Kit.ease_out(u)) * size, 0, TAU, 20, Color(1, 1, 1, 0.7 * (1.0 - u)), 4)
	c.draw_set_transform(Vector2.ZERO)
	for i in 12:
		var a := PI + PI * (i + 0.5) / 12.0
		var v := 3.0 + 3.5 * Kit.noise(seed_n + i)
		var q := at + Vector2(cos(a) * (10 + age * 2.6) * size, -(v * age - 0.2 * age * age) * size + 4)
		if q.y > at.y + 2:
			continue
		Kit.disc(c, q, (5.0 - 3.0 * u) * size, WATER_LIGHT.lightened(0.35), 1.5)

func _star(c: CanvasItem, at: Vector2, age: float) -> void:
	if age < 0.0 or age > 18.0:
		return
	var u := age / 18.0
	for i in 6:
		var a := TAU * i / 6.0 + 0.3
		var d := Vector2.from_angle(a)
		c.draw_line(at + d * (8 + 26 * u), at + d * (16 + 30 * u), Color(1, 0.95, 0.6, 1.0 - u), 3)

func _effect(c: CanvasItem, f: Dictionary) -> void:
	var age: float = s.t - f.t0
	var at := Vector2(f.x, f.y)
	match f.kind:
		"hit":
			Kit.burst(c, at, age, 56, Color("ffe36b"), f.t0)
		"splash":
			_splash(c, at, age, 1.0, f.t0)
		"step":
			if age < 18.0:
				var u := age / 18.0
				c.draw_set_transform(at, 0.0, Vector2(1.0, 0.3))
				c.draw_arc(Vector2.ZERO, 10.0 + 30.0 * u, 0, TAU, 14, Color(1, 1, 1, 0.55 * (1.0 - u)), 3)
				c.draw_set_transform(Vector2.ZERO)
				for i in 4:
					var a := PI + PI * (i + 0.5) / 4.0
					c.draw_circle(at + Vector2(cos(a) * (8 + age * 1.6), -(2.6 * age - 0.15 * age * age)), 2.5 * (1.0 - u) + 0.5, WATER_LIGHT.lightened(0.4))
		"mist":
			for i in 3:
				var u := clampf((age - i * 5.0) / 34.0, 0.0, 1.0)
				if u > 0.0 and u < 1.0:
					c.draw_circle(at + Vector2(sin(u * 5.0 + i) * 8, -u * 46), 5.0 + 12.0 * u, Color(MIST, 0.75 * (1.0 - u)))
		"star":
			_star(c, at, age)

func _weather(c: CanvasItem) -> void:
	if s.phase >= 2:
		for i in 44:
			var x := fposmod(Kit.noise(i) * 1100.0 - s.t * 3.0, 1000.0) - 20.0
			var y := fposmod(Kit.noise(i + 70) * 620.0 + s.t * 15.0, 620.0) - 60.0
			c.draw_line(Vector2(x, y), Vector2(x - 4, y + 16), Color(0.85, 0.9, 1.0, 0.26), 1.5)
	var age: float = s.t - s.sky
	if age >= 0.0 and age < 16.0:
		var a := 0.32 * (1.0 - age / 16.0) * (1.0 if int(age) % 4 < 2 else 0.4)
		c.draw_rect(Rect2(0, 0, Kit.W, Kit.H), Color(0.92, 0.88, 1.0, a))
