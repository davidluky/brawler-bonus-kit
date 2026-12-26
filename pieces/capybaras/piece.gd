extends "res://kit/piece.gd"
## LET THE CAPYBARAS PASS. A family crosses the park road in single file and goes for a swim. Keep the path free.
## Storyboard
##   0-8 s   The mother (an orange on her head) and the first group walk in from the left, calm. Araucaria branches drop on
##           their path: a shadow and falling needles first, then the thump. A blow: 3 still ticks, white flash, it leans, needles fly.
##   8-16 s  Bicycles without a rider roll in from the right, bell ringing. Nobody stops them? They brake before the family,
##           wobble and lie across the path.
##   16 s-   Geese land and hiss. A blow never touches a goose: it takes fright, loses feathers and flies off.
##   Always  A blocked capybara stops, turns its face to you and waits. Touch one and it sits down. Whoever arrives climbs the kerb,
##           jumps into the lake and swims. The little one is far behind and watches a butterfly until 16 s, then trots after them.
##   Last    When it is alone on the road (about 18 s) a flock lands in front of it. Once they are gone, its great leap: it seems to
##           grow in the air, everything holds its breath for 10 ticks at the top, then a column of water far too big for it,
##           rings, a jolt, and the party: the family hops in the lake, the heroes cheer, petals of the pink tree tumble down.
##   The game ends by itself at 27 s if the little one has not made it; it is usually in the water by 24 to 25 s.
const PLAY := 27 * 60
const ENDING := 165
const PATH := 438.0
const GOAL := 872.0
const WALK := 1.45
const FUR := [Color("a8683a"), Color("b87a45"), Color("94592f"), Color("ad7040"), Color("cc8f52")]
const FIRST_X := [150.0, -10.0, -420.0, -580.0, -1150.0]
const DAWDLE := 960      # the little one watches the butterfly until 16 s
const NEEDLE := Color("3f7d3a")
const BODY := [Vector2(-62, -40), Vector2(-60, -60), Vector2(-44, -79), Vector2(-14, -87), Vector2(20, -84), Vector2(44, -74),
	Vector2(48, -50), Vector2(36, -30), Vector2(6, -21), Vector2(-28, -21), Vector2(-52, -26)]
const HEAD := [Vector2(-22, -4), Vector2(-15, -21), Vector2(4, -27), Vector2(27, -23), Vector2(43, -16), Vector2(48, -3),
	Vector2(44, 11), Vector2(28, 17), Vector2(4, 18), Vector2(-14, 14)]
const FACE := [Vector2(-21, -12), Vector2(-13, -25), Vector2(0, -28), Vector2(13, -25), Vector2(21, -12), Vector2(22, 8),
	Vector2(16, 22), Vector2(0, 26), Vector2(-16, 22), Vector2(-22, 8)]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Let the capybaras pass", "city": "curitiba", "seconds": 27}

func start() -> void:
	s.capys = []
	for i in 5:
		s.capys.append({"i": i, "x": FIRST_X[i], "y": PATH, "st": "walk", "t": 0, "step": i * 1.7, "size": 0.52 if i == 4 else 1.0 - 0.05 * (i % 3),
			"look": 0.0, "sit": 0.0, "go": 1.0, "stopped": false, "rest": 0, "swim": 0.0})
	s.things = []    # what lies, rolls or stands on the path
	s.bits = []      # needles, feathers, dust, drops
	s.gone = []      # things on their way out
	s.pops = []
	s.next = 45
	s.count = 0
	s.hold = 0
	s.shake = 0
	s.end = 0
	s.flock = false
	s.helper = 0
	s.dawdle = 0
	s.splash = 0     # ticks since the little one's splash, 0 before it
	s.heroes[0].x = 330.0
	s.heroes[0].y = 404.0
	if s.players > 1:
		s.heroes[1].x = 600.0
		s.heroes[1].y = 472.0

func _level() -> int:
	return 0 if s.t < 480 else (1 if s.t < 960 else 2)

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	s.shake = maxi(s.shake - 1, 0)
	if s.splash > 0:
		s.splash += 1
	if s.hold > 0:
		s.hold -= 1
		return
	for i in s.players:
		Hero.step(s.heroes[i], inputs[i] if s.end == 0 else 0)
	_family()
	if s.end == 0:
		_spawn()
	_things()
	if s.end == 0:
		_blows()
	_loose()
	if s.end > 0:
		s.end += 1
	elif s.t >= PLAY:
		_finish()

func _finish() -> void:
	s.end = 1
	play("cheer")
	for h in s.heroes:
		Hero.cheer(h)
	for o in s.things:   # whatever is left makes room by itself
		_send(o, 1.0)
	s.things = []

# ---------------------------------------------------------------- the family

func _family() -> void:
	for i in 5:
		var k: Dictionary = s.capys[i]
		k.t += 1
		match k.st:
			"walk":
				_walk(k)
			"sit":
				k.sit = minf(k.sit + 0.09, 1.0)
				k.look = minf(k.look + 0.1, 1.0)
				k.go = 0.0
				if k.t > 75:
					k.st = "walk"
					k.t = 0
					k.rest = 50
			"climb":
				k.look = maxf(k.look - 0.1, 0.0)
				k.sit = maxf(k.sit - 0.06, 0.0)
				k.y -= 1.75
				k.x += 0.55
				k.step += 0.2
				if k.y <= 352.0:
					k.st = "leap"
					k.t = 0
					play("squeak")
			"leap":
				if i == 4 and k.t == 34:   # everybody holds their breath at the top
					s.hold = 10
					play("squeak")
				if k.t >= (48 if i < 4 else 60):
					k.st = "swim"
					k.t = 0
					k.x = 868.0
					var big: bool = i == 4
					play("splash")
					s.shake = 12 if big else 3
					if big:
						s.splash = 1
					for n in (26 if big else 12):
						_bit("drop", 868.0, 272.0, rand_float(0, 8), rand_float(-3, 3) * (1.5 if big else 1.0), rand_float(2, 6) * (1.5 if big else 1.0))
					if big and s.end == 0:
						_finish()
			"swim":
				var goal := 575.0 if i == 0 else 790.0 - 62.0 * (i - 1) if i < 3 else 905.0 - 45.0 * (i - 3)
				if i == 2:
					goal = 520.0
				k.x = move_toward(k.x, goal, 0.9)

func _walk(k: Dictionary) -> void:
	var i: int = k.i
	var size: float = k.size
	var nose: float = k.x + 72.0 * size
	var held := false      # by the road: this is a stop that counts
	var wait := false      # by the one ahead
	k.rest = maxi(k.rest - 1, 0)
	k.sit = maxf(k.sit - 0.06, 0.0)
	for o in s.things:
		var gap: float = o.x - _half(o) - nose
		if o.x > k.x and gap < 14.0 and o.z < 90.0:
			held = true
	for h in s.heroes:
		var dx: float = h.x - k.x
		var dy: float = absf(h.y - k.y)
		if h.z > 45.0 or s.end > 0:
			continue
		if absf(dx) < 62.0 * size and dy < 15.0 and k.rest == 0:
			k.st = "sit"
			k.t = 0
			k.stopped = true
			play("squeak")
			return
		if dx > 0.0 and dx < 72.0 * size + 40.0 and dy < 20.0:
			held = true
	if i > 0:
		var a: Dictionary = s.capys[i - 1]
		if a.st in ["walk", "sit"] and a.x - k.x < 78.0 + 76.0 * size:
			wait = true
	if i == 4 and k.x > 190.0 and s.t < DAWDLE:   # the butterfly
		s.dawdle += 1
		wait = true
	if held and k.x > -40.0:
		if not k.stopped:
			play("squeak")
		k.stopped = true
	var still := held or wait
	k.go = move_toward(k.go, 0.0 if still else 1.0, 0.08)
	k.look = move_toward(k.look, 1.0 if held else 0.0, 0.07)
	var speed := WALK if i < 4 else 2.1
	k.x += speed * k.go
	k.step += speed * k.go * 0.105 / size
	if k.x >= GOAL:
		k.st = "climb"
		k.t = 0
		var points := 1000 if i == 4 else (100 if k.stopped else 200)
		s.score[s.helper] += points
		s.pops.append({"x": k.x - 10.0, "y": k.y - 120.0 * size, "t": 0, "points": points})
		play("arrive")

func _front() -> Dictionary:
	for k in s.capys:
		if k.st in ["walk", "sit"]:
			return k
	return {}

# ---------------------------------------------------------------- what gets in the way

func _half(o: Dictionary) -> float:
	return 46.0 if o.kind == "branch" else (44.0 if o.kind == "bike" else 24.0)

func _spawn() -> void:
	var little: Dictionary = s.capys[4]
	if not s.flock and little.st == "walk" and little.x > 330.0:
		var clear := true
		for k in s.capys:
			if k.i < 4 and k.st in ["walk", "sit"] and k.x < little.x + 520.0:
				clear = false
		if clear or little.x > 400.0:
			s.flock = true
			s.next = 9999
			var n := 0
			var x: float = little.x + 135.0
			while x < 845.0 and n < 6:
				var fine := true
				for k in s.capys:   # never on a back: behind the ones still walking, or far enough ahead of them
					if k.i < 4 and k.st in ["walk", "sit"] and x - k.x > -60.0 and x - k.x < 150.0:
						fine = false
				for o in s.things:
					if absf(o.x - x) < 60.0:
						fine = false
				if fine:
					_add("goose", x, 230.0 + 40.0 * n)
					n += 1
				x += 66.0
			play("honk")
			return
	s.next -= 1
	if s.next > 0 or s.things.size() >= 3 + _level():
		return
	var kinds := ["branch"]
	if _level() == 1:
		kinds = ["bike", "branch", "bike"]
	elif _level() == 2:
		kinds = ["goose", "bike", "goose", "branch"]
	var kind: String = kinds[s.count % kinds.size()]
	s.next = 12
	var x := 1010.0
	if kind == "bike":
		for k in s.capys:
			if k.st in ["walk", "sit", "climb"] and k.x > 700.0:
				return
	else:
		x = _free_place()
		if x < 0.0:
			return
	_add(kind, x, 330.0 if kind == "branch" else (240.0 if kind == "goose" else 0.0))
	s.count += 1
	s.next = [90, 72, 56][_level()] - 16 * (s.players - 1)
	play("creak" if kind == "branch" else ("ring" if kind == "bike" else "honk"))

## Somewhere on the path ahead of a capybara, with nobody under it.
func _free_place() -> float:
	for n in 6:
		var k: Dictionary = s.capys[rand_int(0, 4)]
		if k.st != "walk" or k.x < -200.0:
			continue
		var x: float = k.x + rand_float(230, 420)
		var fine := x > 130.0 and x < 815.0
		for other in s.capys:
			if other.st in ["walk", "sit"] and x - other.x > -140.0 and x - other.x < 230.0:   # ahead far enough that it lands before the nose of one that walks on
				fine = false
		for o in s.things:
			if absf(o.x - x) < 105.0:
				fine = false
		if fine:
			return x
	return -1.0

func _add(kind: String, x: float, z: float) -> void:
	s.things.append({"kind": kind, "x": x, "y": PATH + (3.0 if kind != "goose" else 0.0), "z": z, "vz": 0.0, "t": 0, "hp": 2 if kind != "goose" else 1, "hit": 0, "push": 0.0,
		"squash": 0.0, "fall": 0.0, "grain": rand_int(0, 999), "top": z})

func _things() -> void:
	for o in s.things:
		o.t += 1
		o.hit = maxi(o.hit - 1, 0)
		o.push *= 0.82
		o.squash *= 0.85
		match o.kind:
			"branch":
				if o.t > 34 and o.z > 0.0:
					o.vz -= 0.75
					o.z += o.vz
					if o.z <= 0.0:
						o.z = 0.0
						o.squash = 0.35
						s.shake = 5
						play("thump")
						for n in 10:
							_bit("needle", o.x + rand_float(-50, 50), o.y, 6.0, rand_float(-3, 3), rand_float(1, 5))
				elif o.t % 8 == 0 and o.z > 0.0:
					_bit("needle", o.x + rand_float(-40, 40), o.y, o.z * 0.9, rand_float(-0.5, 0.5), 0.0)
			"goose":
				if o.z > 0.0:
					var was: float = o.z
					o.z = maxf(o.z - (1.4 + o.z * 0.022), 0.0)
					if o.z == 0.0 and was > 0.0:
						o.squash = 0.25
						play("honk")
			"bike":
				if o.fall == 0.0:
					var near := false
					for k in s.capys:
						if k.st in ["walk", "sit"] and k.x < o.x and o.x - k.x < 200.0:
							near = true
					for other in s.things:
						if other.t > o.t and other.x < o.x and o.x - other.x < 120.0:
							near = true
					if near or o.x < 160.0:
						o.fall = 0.01
						play("brake")
					else:
						o.x -= 3.4
						if o.t % 50 == 0:
							play("ring")
				elif o.fall < 1.0:
					o.x -= 1.6 * (1.0 - o.fall)
					o.fall = minf(o.fall + 0.03, 1.0)
					if o.fall == 1.0:
						o.squash = 0.2
						play("clang")

func _blows() -> void:
	for h in s.heroes:
		if h.get("spent", -1) == h.swing:
			continue
		var hit: Dictionary = {}   # one swing, one thing: the nearest one it reaches
		for o in s.things:
			if o.z > 70.0:
				continue
			var high := 95.0 if o.kind == "bike" else 70.0
			if (hit.is_empty() or absf(o.x - h.x) < absf(hit.x - h.x)) and Hero.touches(h, o, o.x, o.y, _half(o) * 0.8, o.z, o.z + high) != "":
				hit = o
		if hit.is_empty():
			continue
		h.spent = h.swing
		var b: Dictionary = Hero.blow(h)
		var goose: bool = hit.kind == "goose"
		hit.hp -= 1 if b.kind == "punch" else 2
		if hit.kind == "bike" and hit.fall < 1.0:
			hit.hp = 0      # still rolling: one good blow is enough
		if not goose:   # a goose is not beaten: no flash, no push, no freeze, it only takes fright
			hit.hit = 7
			hit.push = h.dir * 13.0
			s.hold = 3
			s.shake = 4
		s.helper = h.slot
		play("honk" if goose else ("clang" if hit.kind == "bike" else "crack"))
		if not goose:
			s.pops.append({"x": hit.x - h.dir * 25.0, "y": hit.y - 40.0 - hit.z, "t": 0, "points": 0})
		for n in (10 if goose else 6):
			_bit("feather" if goose else "needle", hit.x + rand_float(-20, 20), hit.y + 2.0, 30.0 + hit.z, h.dir * rand_float(0, 4), rand_float(2, 6))
		if hit.hp <= 0 or goose:   # the goose flies at once
			s.score[h.slot] += 20
			if not goose:
				s.hold = 4
			s.things.erase(hit)
			_send(hit, h.dir)

func _send(o: Dictionary, dir: float) -> void:
	o.t = 0
	o.dir = dir
	if o.kind != "goose":
		play("whoosh")
	s.gone.append(o)

func _loose() -> void:
	for o in s.gone:
		o.t += 1
		o.hit = maxi(o.hit - 1, 0)
	s.gone = s.gone.filter(func(o): return o.t < 80)
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.z += b.vz
		var light: bool = b.kind in ["feather", "needle"]
		b.vz -= 0.16 if light else 0.32
		if light:
			b.vz = maxf(b.vz, -1.7)
			b.vx *= 0.95
		if b.z < 0.0:
			b.z = 0.0
			b.vx *= 0.5
			if b.kind == "drop":
				b.t = 99
	s.bits = s.bits.filter(func(b): return b.t < 75)

func _bit(kind: String, x: float, y: float, z: float, vx: float, vz: float) -> void:
	if s.bits.size() < 90:
		s.bits.append({"kind": kind, "x": x, "y": y, "z": z, "vx": vx, "vz": vz, "t": 0, "n": rand_int(0, 999)})

func finished() -> bool:
	return s.end >= ENDING

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	var lane := 413.0 if p == 0 else 466.0
	var best := {}
	var cost := 99999.0
	for o in s.things:
		var far: float = o.x + 0.3 * absf(o.x - h.x) + (150.0 if o.z > 60.0 else 0.0) + (260.0 if s.players > 1 and (o.grain % 2) != p else 0.0)
		if far < cost:
			cost = far
			best = o
	var out := 0
	if absf(lane - h.y) > 5.0:
		out |= Kit.DOWN if lane > h.y else Kit.UP
	if best.is_empty():    # nothing to clear: wait in the middle, away from the kerb where they climb out
		var home := 560.0 if p == 0 else 400.0
		if absf(home - h.x) > 12.0:
			return out | (Kit.RIGHT if home > h.x else Kit.LEFT)
		return out
	var side := -1.0 if h.x < best.x else 1.0
	if s.players > 1:    # two friends: one works from the left, the other from the right
		side = -1.0 if p == 0 else 1.0
		if best.x + side * 80.0 < 40.0 or best.x + side * 80.0 > 920.0:
			side = -side
	var gap: float = (h.x - best.x) * side    # how far, on my own side
	var toward := Kit.LEFT if side > 0.0 else Kit.RIGHT
	var away := Kit.RIGHT if side > 0.0 else Kit.LEFT
	var near := 56.0 if s.players == 1 or p == 0 else 86.0    # two friends do not stand on each other
	if gap > near + (48.0 if s.players == 1 else 24.0):
		return out | toward
	if h.dir != -int(side):    # turning is one step toward it: make room first
		return out | (away if gap < near + 7.0 else toward)
	if gap < near:
		return out | away
	if out == 0 and h.st in ["idle", "walk"] and best.z < 50.0 and (s.t + p * 9) % 14 == 0:
		return Kit.KICK if best.grain % 3 == 0 else Kit.PUNCH
	return out

# ---------------------------------------------------------------- drawing

## A soft closed line through the points.
func _round(points: Array, fine := 4) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := points.size()
	for i in n:
		var a: Vector2 = points[(i + n - 1) % n]
		var b: Vector2 = points[i]
		var d: Vector2 = points[(i + 1) % n]
		var e: Vector2 = points[(i + 2) % n]
		for j in fine:
			out.append(b.cubic_interpolate(d, a, e, float(j) / fine))
	return out

func _at(x: float, y: float, turn: float, sx: float, sy: float) -> Transform2D:
	return Transform2D(turn, Vector2(sx, sy), 0.0, Vector2(x, y))

func draw(c: CanvasItem) -> void:
	for k in s.capys:
		if k.st == "swim":
			_swimmer(c, k)
	for b in s.bits:
		if b.y < 300.0:
			_draw_bit(c, b)
	_trail(c)
	var order := []
	for k in s.capys:
		if k.st != "swim" and k.x > -110.0:
			order.append([k.y, 0, k])
	for o in s.things:
		order.append([o.y, 1, o])
	for h in s.heroes:
		order.append([h.y, 2, h])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for one in order:
		if one[1] == 0:
			_capybara(c, one[2])
		elif one[1] == 1:
			_thing(c, one[2])
		else:
			Hero.draw(c, one[2], s.t)
	for o in s.gone:
		_leaving(c, o)
	for b in s.bits:
		if b.y >= 300.0:
			_draw_bit(c, b)
	_butterfly(c)
	for p in s.pops:
		if p.points == 0:
			Kit.burst(c, Vector2(p.x, p.y), p.t, 34.0, Color("ffe08a"), int(p.x))
		else:
			var u := Kit.overshoot(Kit.span(p.t, 0, 14))
			Kit.text(c, str(p.points), Vector2(p.x, p.y - 26.0 * u), 40 if p.points > 500 else 26, Color(1.0, 0.93, 0.6, 1.0 - Kit.span(p.t, 38, 50)))
	_column(c)
	if s.end > 0 and s.capys[4].st == "swim":
		for i in 22:   # petals of the pink tree for the party: they tumble as they fall
			var fall := float((s.end * 2 + i * 41) % 360) + 40.0 * Kit.noise(i)
			var at := Vector2(30.0 + i * 42.0 + sin(s.end * 0.05 + i) * 22.0, 30.0 + fall)
			var spin: float = s.end * 0.11 + i * 1.3
			c.draw_set_transform(at, spin, Vector2(1.0, 0.35 + 0.65 * absf(sin(spin * 1.7))))
			c.draw_colored_polygon(PackedVector2Array([Vector2(-9, 0), Vector2(0, -5), Vector2(9, 0), Vector2(0, 5)]), Color("7a2a5c"))
			c.draw_colored_polygon(PackedVector2Array([Vector2(-6.5, 0), Vector2(0, -3.2), Vector2(6.5, 0), Vector2(0, 3.2)]), Color("ff9fd0") if i % 3 > 0 else Color("ffd3ea"))
		c.draw_set_transform(Vector2.ZERO)

## Paw prints: they show the way before the first step.
func _trail(c: CanvasItem) -> void:
	for i in 23:
		var at := Vector2(30.0 + i * 37.0, PATH + (5.0 if i % 2 == 0 else -5.0))
		var glow := 0.30 + 0.25 * maxf(sin(s.t * 0.09 - i * 0.5), 0.0)
		var col := Color(1.0, 0.86, 0.72, glow)
		c.draw_circle(at, 4.0, col)
		for j in 3:
			c.draw_circle(at + Vector2(6.0, -4.0 + j * 4.0), 1.7, col)

func _capybara(c: CanvasItem, k: Dictionary) -> void:
	var i: int = k.i
	var size: float = k.size
	var step: float = k.step
	var go: float = k.go
	var sit := Kit.ease_io(k.sit)
	var fur: Color = FUR[i]
	var dark := fur.darkened(0.32)
	var x: float = k.x
	var y: float = k.y
	var turn := 0.0
	var up := 0.0
	if k.st == "climb":
		go = 1.0
		size *= lerpf(1.0, 0.86, Kit.span(PATH - k.y, 0, 86))
	elif k.st == "leap":
		var u := Kit.span(k.t, 8, 48 if i < 4 else 60)
		go = 0.0
		up = Kit.swell(u) * (62.0 if i < 4 else 170.0)
		x = lerpf(k.x, 868.0, u)
		y = lerpf(352.0, 280.0, u)
		size *= lerpf(0.86, 0.5 if i < 4 else 0.72, u) * (1.0 if i < 4 else 1.0 + 0.55 * Kit.swell(u))
		turn = lerpf(-0.45, 0.7, u) * Kit.span(k.t, 6, 14)
		if i == 4:
			turn += TAU * Kit.ease_io(u)
	y += sin(s.t * 2.3) * s.shake * 0.5    # the ground jolts
	if k.st != "leap":
		Kit.shadow(c, Vector2(x, y), 138.0 * size)
	elif i == 4:
		Kit.shadow(c, Vector2(x, y), 120.0 * size, up)
	var crouch := Kit.swell(Kit.span(k.t, 0, 12)) * 0.2 if k.st == "leap" else 0.0
	var base := _at(x, y - up, turn, size * (1.0 + crouch * 0.5), size * (1.0 - crouch))
	c.draw_set_transform_matrix(base)
	# the shared drawings: it walks with a small step up and down and a rock, it sits as capybara_sitting,
	# the little one is capybara_pup; the orange, the tuft and the face it turns to you when blocked stay by code
	var bob := absf(sin(step)) * 4.0 * go
	var sway := sin(step * 2.0) * 0.03 * go
	var seated := sit > 0.5 and i < 4
	c.draw_set_transform_matrix(base * _at(0, -bob, sway, 1.0, 1.0))
	var head := Vector2(48, -56)
	var top := Vector2(40, -74)
	if i == 4:
		Kit.Art.put(c, "south", "capybara_pup", Vector2(2, 0), Color.WHITE, 130.0 / 66.0)
		head = Vector2(42, -52)
		top = Vector2(38, -78)
	elif seated:
		Kit.Art.put(c, "south", "capybara_sitting", Vector2(4, 0))
		head = Vector2(24, -58)
		top = Vector2(20, -78)
	else:
		Kit.Art.put(c, "south", "capybara", Vector2(0, 0))
	var look: float = k.look
	if look > 0.5:   # blocked: it turns its face to you and waits
		var wide := Kit.ease_out(Kit.span(look, 0.5, 1.0))
		c.draw_set_transform_matrix(base * _at(0, -bob, sway, 1.0, 1.0) * _at(head.x - 4.0, head.y + 4.0, sin(s.t * 0.05 + i) * 0.05, 0.8 * (0.55 + 0.45 * wide), 0.8))
		_face(c, i, fur, dark)
	else:
		c.draw_set_transform_matrix(base * _at(0, -bob, sway, 1.0, 1.0))
		_hat(c, i, top)
	c.draw_set_transform(Vector2.ZERO)

func _profile(c: CanvasItem, i: int, fur: Color, dark: Color) -> void:
	Kit.disc(c, Vector2(-9, -23), 7.0, dark)
	Kit.shape(c, _round(HEAD), fur, 4.0)
	c.draw_colored_polygon(_round([Vector2(27, -18), Vector2(41, -13), Vector2(45, -2), Vector2(41, 9), Vector2(29, 13), Vector2(23, -2)], 3), dark)
	c.draw_polyline(PackedVector2Array([Vector2(-11, -17), Vector2(6, -22), Vector2(25, -18)]), fur.lightened(0.3), 4.0)
	Kit.disc(c, Vector2(-7, -21), 5.5, fur.darkened(0.12), 2.5)
	c.draw_line(Vector2(38, -9), Vector2(43, -6), Kit.INK, 4.0)
	c.draw_polyline(PackedVector2Array([Vector2(44, 6), Vector2(33, 8), Vector2(24, 5)]), Kit.INK, 2.5)
	_eye(c, Vector2(11, -11), i)
	_hat(c, i, Vector2(4, -26))

func _face(c: CanvasItem, i: int, fur: Color, dark: Color) -> void:
	for side in [-1.0, 1.0]:
		Kit.disc(c, Vector2(16 * side, -25), 6.5, fur.darkened(0.12))
	Kit.shape(c, _round(FACE), fur, 4.0)
	c.draw_colored_polygon(_round([Vector2(-13, -2), Vector2(0, -6), Vector2(13, -2), Vector2(16, 12), Vector2(9, 21), Vector2(-9, 21), Vector2(-16, 12)], 3), dark)
	for side in [-1.0, 1.0]:
		_eye(c, Vector2(13 * side, -11), i)
		c.draw_line(Vector2(5 * side, 3), Vector2(8 * side, 7), Kit.INK, 4.0)
	c.draw_polyline(PackedVector2Array([Vector2(-7, 15), Vector2(0, 12), Vector2(7, 15)]), Kit.INK, 2.5)
	_hat(c, i, Vector2(0, -27))

## Calm: the lid is always half down, and it blinks slowly.
func _eye(c: CanvasItem, at: Vector2, i: int) -> void:
	var blink := (int(s.t) + i * 47) % 170 < 9
	if blink:
		c.draw_line(at + Vector2(-5, 1), at + Vector2(5, 1), Kit.INK, 3.0)
		return
	var r := 4.6 if i < 4 else 6.2
	c.draw_circle(at, r, Kit.INK)
	c.draw_circle(at + Vector2(1.4, 0.2), 1.6, Color.WHITE)
	c.draw_line(at + Vector2(-r - 1, -2.4), at + Vector2(r + 1, -2.4), Color("5e3820"), 3.0)

func _hat(c: CanvasItem, i: int, at: Vector2) -> void:
	var k: Dictionary = s.capys[i]
	var go: float = k.go
	var step: float = k.step
	var lag := sin(step * 2.0 - 1.9) * go    # a beat behind the nod of the head
	if i == 0:     # an orange, perfectly balanced, rolling a little on the head
		var o := at + Vector2(lag * 2.5, -10.0 - absf(lag) * 1.5)
		Kit.disc(c, o, 10.0, Color("ff9a2e"))
		var leaf := Vector2(lag * 3.0, absf(lag) * 1.5)
		c.draw_line(o + Vector2(0, -9), o + Vector2(3, -14) + leaf * 0.5, Color("5b3b1c"), 3.0)
		Kit.shape(c, PackedVector2Array([o + Vector2(3, -12), o + Vector2(11, -18) + leaf, o + Vector2(16, -12) + leaf, o + Vector2(9, -9)]), Color("58a83f"), 2.0)
	elif i == 4:   # a tuft that will not lie down, and swings after the head
		for n in 3:
			var tip := at + Vector2(-9 + n * 7 - lag * 4.0, -10 - 3 * (n % 2) + absf(lag) * 2.0)
			c.draw_line(at + Vector2(-3 + n * 3, 2), tip, Kit.INK, 5.0)
			c.draw_line(at + Vector2(-3 + n * 3, 2), tip, Color("e0a865"), 2.5)

## The little one's splash: a column of water far too big for it, that rises, hangs and falls back in rings.
func _column(c: CanvasItem) -> void:
	if s.splash <= 0 or s.splash > 70:
		return
	var age: float = s.splash
	var at := Vector2(868.0, 278.0)
	for n in 3:   # rings
		var r := 20.0 + Kit.ease_out(Kit.span(age, n * 6.0, 50.0 + n * 6.0)) * (70.0 + 30.0 * n)
		var fade := 1.0 - Kit.span(age, 30.0 + n * 6.0, 70.0)
		c.draw_set_transform(at, 0.0, Vector2(1.0, 0.22))
		c.draw_arc(Vector2.ZERO, r, 0.0, TAU, 36, Color(Kit.INK, 0.6 * fade), 6.0)
		c.draw_arc(Vector2.ZERO, r, 0.0, TAU, 36, Color(0.86, 1.0, 1.0, 0.9 * fade), 3.0)
	c.draw_set_transform(Vector2.ZERO)
	var rise := Kit.overshoot(Kit.span(age, 0.0, 12.0)) * (1.0 - Kit.ease_in(Kit.span(age, 26.0, 48.0)))
	if rise <= 0.02:
		return
	var tall := 150.0 * rise
	var wide := 26.0 + 14.0 * Kit.span(age, 20.0, 48.0)
	var wob := sin(age * 0.6) * 4.0
	var pts := PackedVector2Array([at + Vector2(-wide - 12.0, 0), at + Vector2(-wide * 0.55 + wob, -tall * 0.55), at + Vector2(-wide * 0.9, -tall),
		at + Vector2(-wide * 0.3, -tall * 0.86), at + Vector2(wob, -tall * 1.08), at + Vector2(wide * 0.35, -tall * 0.88), at + Vector2(wide * 0.95, -tall * 0.98),
		at + Vector2(wide * 0.55 + wob, -tall * 0.5), at + Vector2(wide + 12.0, 0)])
	Kit.shape(c, pts, Color("7fd6e6"), 4.0)
	var core := PackedVector2Array([at + Vector2(-wide * 0.45, 0), at + Vector2(-wide * 0.2 + wob, -tall * 0.8), at + Vector2(wide * 0.15, -tall * 0.92), at + Vector2(wide * 0.4, 0)])
	c.draw_colored_polygon(core, Color("e9fdff"))

func _swimmer(c: CanvasItem, k: Dictionary) -> void:
	var i: int = k.i
	var size := 0.44 if i < 4 else 0.36
	var hop := absf(sin(s.end * 0.12 + i)) * 15.0 if s.end > 0 and s.capys[4].st == "swim" else 0.0
	var y := 274.0 + sin(s.t * 0.05 + i * 2.0) * 1.6 - hop
	var fur: Color = FUR[i]
	for n in 2:   # rings on the water
		var r := fmod(s.t * 0.4 + n * 22.0 + i * 9.0, 44.0)
		c.draw_set_transform(Vector2(k.x, 277.0), 0.0, Vector2(1.0, 0.22))
		c.draw_arc(Vector2.ZERO, 14.0 + r, 0.0, TAU, 24, Color(0.85, 1.0, 1.0, 0.55 * (1.0 - r / 44.0)), 3.0)
	c.draw_set_transform_matrix(_at(k.x, y, 0.0, -size, size))
	Kit.shape(c, _round([Vector2(-52, 6), Vector2(-42, -13), Vector2(-14, -20), Vector2(14, -12), Vector2(20, 6)], 3), fur.darkened(0.15), 4.0)
	c.draw_set_transform_matrix(_at(k.x - 34.0 * size, y - 16.0 * size, 0.0, -size, size))
	_profile(c, i, fur, fur.darkened(0.32))
	c.draw_set_transform(Vector2.ZERO)
	c.draw_line(Vector2(k.x - 80.0 * size, 278), Vector2(k.x + 56.0 * size, 278), Color("bff4f2"), 2.5)

func _butterfly(c: CanvasItem) -> void:
	var k: Dictionary = s.capys[4]
	if k.x < 20.0 or s.t >= DAWDLE + 130 or k.st != "walk":
		return
	var away := Kit.span(k.x, 192.0, 330.0)
	var near := Vector2(250.0 + sin(s.t * 0.07) * 12.0, PATH - 66.0 + cos(s.t * 0.11) * 9.0)
	var at := near + Vector2(140.0, -330.0) * away
	var flap := 0.25 + absf(sin(s.t * 0.4))
	for side in [-1.0, 1.0]:
		c.draw_set_transform(at, 0.25, Vector2(side * flap, 1.0))
		Kit.shape(c, PackedVector2Array([Vector2(0, 0), Vector2(6, -13), Vector2(17, -14), Vector2(15, -3), Vector2(12, 9), Vector2(4, 9)]), Color("4cc3ff"), 2.5)
		c.draw_circle(Vector2(11, -8), 2.5, Color("fff1a8"))
	c.draw_set_transform(at, 0.25)
	c.draw_line(Vector2(0, -8), Vector2(0, 9), Kit.INK, 4.0)
	c.draw_set_transform(Vector2.ZERO)

func _thing(c: CanvasItem, o: Dictionary) -> void:
	var x: float = o.x + o.push
	var z: float = o.z
	Kit.shadow(c, Vector2(o.x, o.y), _half(o) * 2.3, z)
	if z > 60.0 and o.kind == "branch":   # it is coming down here
		var beat := 0.5 + 0.5 * sin(s.t * 0.35)
		c.draw_set_transform(Vector2(o.x, o.y), 0.0, Vector2(1.0, 0.24))
		c.draw_arc(Vector2.ZERO, 62.0 - 8.0 * beat, 0, TAU, 28, Color(1.0, 0.9, 0.5, 0.85), 5.0)
	if o.hit > 0:
		x += sin(s.t * 2.4 + s.hold * 2.0) * 4.0
	var jolt: float = sin(s.t * 2.3) * s.shake * 0.5 if z == 0.0 else 0.0
	var form := _at(x, o.y - z + jolt, o.push * 0.012, 1.0 + o.squash, 1.0 - o.squash)
	match o.kind:
		"branch":
			if z > 0.0:
				form = form * _at(0, 0, sin(o.t * 0.3) * 0.12, 1.0, 1.0)
			_branch(c, form, o.grain, o.hit > 3)
		"bike":
			_bike(c, form, o.fall, o.t * 0.16, o.hit > 3)
		"goose":
			_goose(c, form, o.t, z > 0.0, o.hit > 3, o.grain % 2 == 0)
	c.draw_set_transform(Vector2.ZERO)

func _leaving(c: CanvasItem, o: Dictionary) -> void:
	var u: float = o.t
	var dir: float = o.dir
	if o.kind == "goose":
		var form := _at(o.x + dir * u * 3.6, o.y - 20.0 - o.z - u * 2.2 - u * u * 0.05, -0.25 * dir, 1.0, 1.0)
		_goose(c, form, o.t, true, false, dir > 0.0)
	else:
		var z := 20.0 + u * 12.5 - u * u * 0.21
		var form := _at(o.x + dir * (20.0 + u * 7.5), o.y - z, dir * u * 0.17, 1.0, 1.0)
		if o.kind == "branch":
			_branch(c, form, o.grain, o.hit > 3)
		else:
			_bike(c, form * _at(0, 35, 0, 1, 1), 0.0, u * 0.5, o.hit > 3)
	c.draw_set_transform(Vector2.ZERO)

## A branch of the araucaria: a bare curved arm, with the needles in round tufts at the ends.
func _branch(c: CanvasItem, form: Transform2D, grain: int, flash: bool) -> void:
	c.draw_set_transform_matrix(form)
	var bark := Color("8b4d2b") if not flash else Color.WHITE
	var green := NEEDLE if not flash else Color.WHITE
	Kit.limb(c, Vector2(-46, -9), Vector2(-6, -15), 10.0, 8.0, bark)
	Kit.limb(c, Vector2(-6, -15), Vector2(26, -30), 8.0, 5.0, bark)
	Kit.limb(c, Vector2(-8, -15), Vector2(30, -10), 7.0, 4.0, bark)
	Kit.limb(c, Vector2(-22, -13), Vector2(-12, -42), 5.0, 3.0, bark)
	Kit.disc(c, Vector2(-47, -9), 8.0, Color("e0a76a"), 3.0)
	c.draw_arc(Vector2(-47, -9), 4.0, 0, TAU, 12, Color("a86a3a"), 1.5)
	var tufts := [Vector2(32, -36), Vector2(37, -11), Vector2(-10, -48)]
	for n in 3:
		var at: Vector2 = tufts[n]
		for pass_n in 2:
			for j in 13:
				var a := TAU * j / 13.0 + Kit.noise(grain + n) * 2.0
				var tip := at + Vector2(cos(a) * 21.0, sin(a) * 15.0) * (0.85 + 0.3 * Kit.noise(grain + j))
				if pass_n == 0:
					c.draw_line(at, tip, Kit.INK, 8.0)
				else:
					c.draw_line(at, tip, green.lightened(0.28) if sin(a) < -0.3 else green.darkened(0.12 * (j % 2)), 4.5)

func _bike(c: CanvasItem, form: Transform2D, fall: float, spin: float, flash: bool) -> void:
	var lie := Kit.ease_in(fall)
	var wobble := sin(fall * 22.0) * 0.12 * (1.0 - fall) if fall > 0.0 else 0.0
	c.draw_set_transform_matrix(form * _at(0, 0, wobble, 1.0, lerpf(1.0, 0.48, lie)))
	# the shared drawing looks right and the bikes roll to the left: turned round; the spokes turn on top of its wheels
	c.draw_set_transform_matrix(form * _at(0, 0, wobble, -0.72, 0.72 * lerpf(1.0, 0.48, lie)))
	Kit.Art.put(c, "south", "bicycle", Vector2.ZERO, Color(3, 3, 3) if flash else Color.WHITE)
	c.draw_set_transform_matrix(form * _at(0, 0, wobble, 1.0, lerpf(1.0, 0.48, lie)))
	for w in [Vector2(37, -23), Vector2(-39, -23)]:
		for j in 5:
			var a := -spin + TAU * j / 5.0
			c.draw_line(w, w + Vector2(cos(a), sin(a)) * 17.0, Color("2b2533"), 2.5)
		Kit.disc(c, w, 3.5, Color("e6e0ee"))

func _goose(c: CanvasItem, form: Transform2D, t: int, fly: bool, flash: bool, right: bool) -> void:
	# goose_angry on the same ticks as the old hiss (head down, wings up), and in the air; goose when it only stands
	var hiss := maxf(sin(t * 0.13), 0.0) if not fly else 0.0
	var angry := fly or hiss > 0.2
	var beat := sin(t * 0.55) * 0.08 if fly else 0.0
	c.draw_set_transform_matrix(form * _at(0, 0, 0, (1.0 if right else -1.0) * (1.0 - beat * 0.5), 1.0 + beat))
	var tint := Color(3, 3, 3) if flash else Color.WHITE
	if angry:
		Kit.Art.put(c, "south", "goose_angry", Vector2(-6, 0), tint, 0.8)
	else:
		Kit.Art.put(c, "south", "goose", Vector2(-2, 0), tint)

func _draw_bit(c: CanvasItem, b: Dictionary) -> void:
	var fade := 1.0 - Kit.span(b.t, 55, 75)
	var at := Vector2(b.x, b.y - b.z)
	var turn: float = b.t * 0.12 + b.n
	var d := Vector2(cos(turn), sin(turn))
	match b.kind:
		"drop":
			c.draw_circle(at, 4.0, Color("2a7f98"))
			c.draw_circle(at, 2.8, Color("d5fbff"))
		"feather":
			at.x += sin(b.t * 0.15 + b.n) * 6.0
			c.draw_line(at - d * 8.0, at + d * 8.0, Color(Kit.INK, fade), 7.0)
			c.draw_line(at - d * 6.5, at + d * 6.5, Color(1, 1, 1, fade), 4.0)
		_:
			c.draw_line(at - d * 7.0, at + d * 7.0, Color(Kit.INK, fade), 4.5)
			c.draw_line(at - d * 6.0, at + d * 6.0, Color(NEEDLE.lightened(0.2), fade), 2.5)

func make_sounds() -> Dictionary:
	var tune := Synth.tone(523, 523, 0.3, 0.3, "triangle")
	var notes := [659, 784, 1047, 784, 1047]
	for i in notes.size():
		tune = Synth.after(tune, Synth.tone(notes[i], notes[i], 0.7 if i == 4 else 0.3, 0.3, "triangle"), 0.13 * (i + 1))
	return {
		"squeak": Synth.after(Synth.tone(900, 1500, 0.1, 0.2), Synth.tone(1500, 1150, 0.13, 0.2), 0.08),
		"creak": Synth.mix([Synth.tone(170, 320, 0.4, 0.18, "saw", 0.1), Synth.hiss(0.4, 0.08, 0.2)]),
		"thump": Synth.mix([Synth.tone(100, 42, 0.26, 0.6), Synth.hiss(0.22, 0.35, 0.4)]),
		"crack": Synth.mix([Synth.hiss(0.09, 0.7, 0.1), Synth.tone(340, 110, 0.12, 0.5, "triangle")]),
		"whoosh": Synth.mix([Synth.hiss(0.35, 0.3, 0.75), Synth.tone(300, 700, 0.3, 0.08)]),
		"ring": Synth.after(Synth.tone(2093, 2090, 0.25, 0.18), Synth.tone(2637, 2630, 0.4, 0.18), 0.1),
		"brake": Synth.tone(1700, 1250, 0.3, 0.12, "saw", 0.05),
		"clang": Synth.mix([Synth.tone(640, 610, 0.35, 0.3, "square"), Synth.tone(1730, 1690, 0.25, 0.2), Synth.hiss(0.06, 0.4, 0.1)]),
		"honk": Synth.after(Synth.tone(420, 330, 0.14, 0.28, "saw"), Synth.tone(460, 300, 0.2, 0.28, "saw"), 0.13),
		"arrive": Synth.after(Synth.tone(784, 784, 0.18, 0.28, "triangle"), Synth.tone(1175, 1175, 0.35, 0.28, "triangle"), 0.1),
		"splash": Synth.mix([Synth.hiss(0.55, 0.5, 0.35), Synth.tone(260, 80, 0.2, 0.4)]),
		"cheer": tune,
	}
