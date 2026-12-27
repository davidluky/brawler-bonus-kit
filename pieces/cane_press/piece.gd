extends "res://kit/piece.gd"
## THE SUGAR CANE PRESS. A rusty iron press at the street market, a big wheel with two red handles, thirsty people in a line.
## 0.0 s   the wheel stands still, a cane already waits before the rollers, an empty glass under the spout.
## 0.3 s   a blow on the red handle when it comes past pushes the wheel: 3 ticks of stillness, a spark, the wheel jerks on, heavy.
##         Punch and kick in turn push best. The wheel turns on by itself and slows down. The cane goes in green and whole and
##         comes out flat and dry; juice runs down the spout into the glass. Full to the line: ding, it slides to the first one.
## 8 s     canes with a thick knot, seen from the moment they come: leave the wheel and break it with a jump kick (chips fly).
##         The glasses have two sizes.
## 17 s    three canes together: the wheel is heavy, then almost too light. Arms get tired: change places.
##         Too fast, or blows beside the handle: the press shakes, smokes and gets STUCK. It groans, the wheel turns back twice,
##         and whoever pushed goes round with it, feet in the air, and gets up walking in a curve.
## 24 s    a cane as thick as a tree. Every push shakes the whole market.
## 28 s    the juice shoots up like a fountain and falls into twenty glasses. The first one in the line drinks, stops, lifts his glass.
const PRESS := Vector2(300, 390)   # the foot of the press, under the rollers and the axle of the wheel
const AXLE := 92.0
const RIM := 70.0
const BITE_Z := 172.0              # the height at which the canes lie
const MOUTH := 334.0               # here a cane meets the rollers
const SPOUT := 190.0               # x of the glass that is being filled
const STEP2 := 480
const STEP3 := 1000
const TREE := 1420
const GUSH := 1690
const DRINK := 1790
const END := 1910
const SLOW := 0.052                # turning slower than this gives no juice, faster than FAST gets stuck
const FAST := 0.158
const MOMENT := 0.35               # the handle is there when it can be pushed, a little above the middle
const NEAR := 0.6
const RIDE := 92
const DIZZY := 64
const RUST := Color("8a4a2e")
const IRON := Color("4a4450")
const JUICE := Color("cfe08a")
const GOLD := Color("ffcf3f")
const RED := Color("e2353c")
const SHIRTS: Array[Color] = [Color("2f7fd0"), Color("f2a33a"), Color("3fa35c"), Color("c2488f"), Color("f4ead8"), Color("7b57c2")]
const SKINS: Array[Color] = [Color("8a5232"), Color("c98a5c"), Color("5e3622"), Color("e0ab7c"), Color("a86a42")]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Sugar cane press", "city": "santos", "seconds": 31}

func start() -> void:
	s.a = 0.1              # how far the wheel has turned, against the clock; handles at a and at a + PI
	s.w = 0.0              # its speed for each tick
	s.fed = 0.0            # how much cane has gone through
	s.canes = [_cane(420.0, 1, 0.0)]
	s.next_cane = 0
	s.count = 0
	s.kind = ""            # the last blow, so that punch and kick take turns
	s.pass_n = -9          # the handle that was pushed last
	s.strain = 0.0
	s.stuck = 0            # ticks since the press got stuck, 0 = free
	s.last_by = 0
	s.tired = [0.0, 0.0]
	s.ride = [0, 0]
	s.glass = 0.0
	s.need = 58.0
	s.swap = 0             # ticks until the next glass stands under the spout
	s.row = 0              # glasses without a stop
	s.served = 0
	s.serve_t = 1000
	s.last_need = 58.0
	s.flow = 0.0           # what runs down the spout, a little later than the wheel
	s.spill = 0
	s.bits = []
	s.pops = []
	s.hold = 0
	s.shake = 0
	s.tree = 0.0           # how much of the thick one is through
	s.done = 0
	s.err = [0.0, 0.0]
	for i in s.players:
		s.heroes[i].x = 440.0 if i == 0 else 640.0
		s.heroes[i].y = 420.0
		s.heroes[i].dir = -1

func _cane(x: float, many: int, knot: float) -> Dictionary:
	return {"x": x, "long": 250.0 if many == 1 else 330.0, "many": many, "knot": knot, "whole": knot > 0.0, "tree": false}

func _step3() -> bool:
	return s.t >= STEP3

# ---------------------------------------------------------------- one tick

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.z += b.vz
		b.vz -= 0.45
		if b.z < 3.0 and b.vz < 0.0:
			b.z = 3.0
			b.vz *= -0.4
			b.vx *= 0.6
	s.bits = s.bits.filter(func(b): return b.t < 60)
	s.shake = maxi(int(s.shake) - 1, 0)
	s.serve_t += 1
	if s.hold > 0:
		s.hold -= 1
		return
	for i in s.players:
		_hero(i, inputs[i] if s.t < GUSH - 40 else 0)
	_pushes()
	_wheel()
	_feed()
	_glasses()
	_end()

func _hero(i: int, input: int) -> void:
	var h: Dictionary = s.heroes[i]
	if s.ride[i] > 0:
		s.ride[i] += 1
		var r: int = s.ride[i]
		if r == RIDE:
			h.x = 452.0
			h.y = 430.0
			h.z = 0.0
			play("flop")
			s.shake = 6
		if r > RIDE + 16:          # up again, and off in a curve
			var u := float(r - RIDE - 16) / DIZZY
			h.st = "walk"
			h.t += 1
			h.dir = 1 if u < 0.6 else -1
			h.x = clampf(float(h.x) + 2.6 * cos(u * PI * 1.3), 400.0, 900.0)
			h.y = clampf(float(h.y) + 1.5 * sin(u * TAU), 408.0, 480.0)
		if r > RIDE + 16 + DIZZY:
			s.ride[i] = 0
			h.st = "idle"
			h.t = 0
		return
	if s.t >= GUSH - 40:
		if h.st == "cheer":
			h.t += 1
			return
		if i == 1 and h.x < 560.0:         # room for both to cheer
			input = Kit.RIGHT
		elif s.t >= GUSH and h.st in ["idle", "walk"]:
			Hero.cheer(h)
			return
	Hero.step(h, input)
	# the press and the table are solid: everybody walks on the near side of them, and not behind the counter
	h.y = maxf(float(h.y), 408.0)
	h.x = maxf(float(h.x), 392.0)
	s.tired[i] = maxf(float(s.tired[i]) - 0.0016, 0.0)

## How far the nearest handle is from the place where it can be pushed, in radians. Below 0 it still has to come.
func _handle(ahead := 0.0) -> float:
	return wrapf(float(s.a) + ahead - MOMENT, -PI * 0.5, PI * 0.5)

func _pushes() -> void:
	# all blows of this tick first, then what they do
	var on_wheel := []
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		if s.ride[i] > 0:
			continue
		for k in s.canes:                 # the knot
			if not k.whole:
				continue
			var x: float = k.x + k.knot
			if x > MOUTH + 30.0 and x < 940.0 and Hero.touches(h, k, x, PRESS.y + 14.0, 20.0, BITE_Z - 6.0, BITE_Z + 26.0) == "air":
				_break(k, x, i)
		if s.stuck == 0 and h.dir == -1 and h.z < 20.0:
			var how := Hero.touches(h, h, PRESS.x + RIM - 6.0, PRESS.y + 14.0, 14.0, AXLE - 30.0, AXLE + 76.0)
			if how != "":
				on_wheel.append([i, how])
	if on_wheel.is_empty() or s.t >= GUSH - 40:
		return
	if on_wheel.size() == 2 and s.t % 2 == 0:
		on_wheel.reverse()
	for one in on_wheel:
		_push(one[0], one[1])

func _push(i: int, how: String) -> void:
	var off := _handle()
	var turn := int(floor((float(s.a) - MOMENT + PI * 0.5) / PI))
	var at := Vector2(PRESS.x + cos(off + MOMENT) * RIM, PRESS.y - AXLE - sin(off + MOMENT) * RIM)
	var strong := 1.0 - 0.45 * Kit.span(s.tired[i], 0.6, 1.0)
	s.last_by = i
	s.hold = 2
	if absf(off) < NEAR and turn != s.pass_n:
		var fresh: bool = how != s.kind
		s.pass_n = turn
		s.kind = how
		s.w += (0.046 if fresh else 0.03) * strong * (1.8 - 0.8 * Kit.span(s.w, 0.0, 0.09))      # a standing wheel takes the whole body
		s.tired[i] = minf(float(s.tired[i]) + (0.075 if s.players > 1 else 0.045), 1.0)
		s.shake = 3
		play("push" if how == "punch" else "push2")
		s.pops.append({"x": at.x, "y": at.y, "t": 0, "n": 0})
		if s.t >= TREE:
			s.score[i] += 50
			s.shake = 12
			s.hold = 4
			play("quake")
	else:                                  # beside the handle: it turns a little, but everything creaks
		s.w += 0.026 * strong
		s.strain += 0.16
		s.shake = 5
		play("clunk")
		for k in 3:
			s.bits.append({"x": at.x, "y": 400.0, "z": 400.0 - at.y, "vx": rand_float(-2.0, 3.0), "vz": rand_float(1.0, 5.0), "t": 0, "k": "spark"})

func _break(k: Dictionary, x: float, i: int) -> void:
	k.whole = false
	s.hold = 5
	s.shake = 7
	s.score[i] += 80
	play("crack")
	s.pops.append({"x": x, "y": PRESS.y - BITE_Z, "t": 0, "n": 80})
	for q in 9:
		s.bits.append({"x": x + rand_float(-12.0, 12.0), "y": 412.0, "z": BITE_Z + rand_float(-6.0, 12.0), "vx": rand_float(-4.0, 4.0), "vz": rand_float(2.0, 7.0), "t": 0, "k": "chip"})

func _load() -> int:                       # how many canes are between the rollers now
	var many := 0
	for k in s.canes:
		if k.x <= MOUTH and k.x + k.long > MOUTH:
			many += 6 if k.tree else int(k.many)
	return many

func _wheel() -> void:
	if s.stuck > 0:
		_unwind()
		return
	var many := _load()
	var drag := 0.988
	if many == 3:                          # heavy at first, then almost too light
		var front := 0.0
		for k in s.canes:
			if k.x <= MOUTH and k.x + k.long > MOUTH:
				front = (MOUTH - k.x) / k.long
		drag = lerpf(0.983, 0.993, Kit.ease_io(front))
	elif many == 6:
		drag = 0.985
	elif many == 0:
		drag = 0.99
	s.w *= drag
	if s.w < 0.0015:
		s.w = 0.0
	s.a += s.w
	if s.w > FAST:
		s.strain += (float(s.w) - FAST) * 0.42 + 0.004
	s.strain = maxf(float(s.strain) - 0.0032, 0.0)
	if s.w < 0.02 and s.row > 0:
		s.row = 0
	if s.strain >= 1.0 and s.t < TREE:
		_stick()

func _stick() -> void:
	s.stuck = 1
	s.w = 0.0
	s.strain = 0.0
	s.row = 0
	if s.swap == 0 and s.t < TREE:         # the glass jumps off the counter
		for k in 6:
			s.bits.append({"x": SPOUT, "y": 392.0, "z": 60.0, "vx": rand_float(-4.0, 3.0), "vz": rand_float(2.0, 7.0), "t": 0, "k": "juice"})
		s.glass = 0.0
		s.swap = 60
	s.hold = 6
	s.shake = 14
	play("groan")
	var i: int = s.last_by
	var h: Dictionary = s.heroes[i]
	if s.ride[i] == 0 and h.x < 520.0:
		s.ride[i] = 1
		h.st = "idle"
		h.t = 0
		h.z = 0.0

## The wheel turns back twice, slowly at first, and takes whoever holds on along.
func _back(t: float) -> float:
	return Kit.ease_io(Kit.span(t, 14, RIDE - 4)) * TAU * 2.0

func _unwind() -> void:
	s.stuck += 1
	s.a -= _back(s.stuck) - _back(int(s.stuck) - 1)
	if s.stuck % 22 == 16 and s.stuck < RIDE:
		play("whoop")
	if s.stuck >= RIDE + 6:
		s.stuck = 0
		s.pass_n = -9
		s.kind = ""
		for k in s.canes:                  # a knot that was in the rollers is crushed by now
			if k.x + k.knot < MOUTH + 40.0:
				k.whole = false

func _feed() -> void:
	var pull := 0.0 if s.stuck > 0 else float(s.w) * 21.0
	var last := -999.0
	for k in s.canes:
		if k.x > MOUTH:                    # it slides along the table until it meets the rollers, or the one before it
			k.x = maxf(k.x - 4.2, maxf(MOUTH, last + 14.0))
		else:
			k.x -= pull + (11.0 if k.tree and s.t >= GUSH else 0.0)      # at last the thick one runs through
			s.fed += pull
			if k.tree:
				s.tree = clampf((MOUTH - float(k.x)) / 200.0, 0.0, 1.0)
			if k.whole and k.x + k.knot <= MOUTH + 12.0 and s.stuck == 0:
				play("knot")
				_stick()
		last = k.x + k.long
	s.canes = s.canes.filter(func(k): return k.x + k.long > MOUTH - 130.0)
	if s.t < TREE - 60:
		var end := 0.0
		for k in s.canes:
			end = maxf(end, k.x + k.long)
		if end < 760.0 and s.t >= s.next_cane:
			s.count += 1
			var many := 3 if _step3() else 1
			var knot := 0.0
			if s.t > STEP2 - 60 and (s.count % 2 == 0 or many == 1 and rand_int(0, 2) == 0):
				knot = rand_float(120.0, 190.0)
			s.canes.append(_cane(970.0, many, knot))
			s.next_cane = s.t + 40
	elif s.t == TREE - 30 or (s.t > TREE - 30 and s.t < GUSH and s.canes.all(func(k): return not k.tree)):
		s.canes = s.canes.filter(func(k): return k.x <= MOUTH)
		var tree := _cane(970.0, 1, 0.0)
		tree.long = 900.0
		tree.tree = true
		s.canes.append(tree)
		play("rumble")

func _glasses() -> void:
	var good: bool = s.stuck == 0 and s.w > SLOW and s.w < FAST + 0.02 and _load() > 0
	var want := (0.7 + 3.0 * float(s.w)) * (1.0 + 0.12 * minf(_load(), 3.0)) if good else 0.0
	s.flow = lerpf(float(s.flow), want, 0.12)
	s.spill = maxi(int(s.spill) - 1, 0)
	if s.t >= TREE + 30:
		return
	if s.swap > 0:                         # a glass goes, the next one comes: juice falls beside it
		s.swap -= 1
		if s.flow > 0.2:
			s.spill = 12
		return
	if s.flow > 0.15:
		s.glass += s.flow
	if s.glass < s.need:
		return
	s.row = mini(int(s.row) + 1, 6)
	var points := (60 if s.need < 80.0 else 130) + 20 * (int(s.row) - 1)
	var by: int = s.last_by
	s.score[by] += points
	if s.players > 1:                      # who takes care of the canes has earned it too
		s.score[1 - by] += points
	s.pops.append({"x": SPOUT, "y": 250.0, "t": 0, "n": points})
	play("ding%d" % mini(int(s.row), 6))
	s.served += 1
	s.serve_t = 0
	s.last_need = s.need
	s.glass = 0.0
	s.swap = 14
	s.need = 58.0 if s.t < STEP2 or rand_int(0, 1) == 0 else 100.0

func _end() -> void:
	if s.done == 0 and s.t >= GUSH - 40:
		s.done = 1
		play("rumble")
		for i in s.players:
			var h: Dictionary = s.heroes[i]
			if s.ride[i] == 0 and h.st in ["punch", "kick", "guard"]:
				h.st = "idle"
				h.t = 0
	if s.done == 1:
		s.shake = 8
		s.w = lerpf(float(s.w), 0.2, 0.05)
		if s.t >= GUSH:
			s.done = 2
			s.shake = 18
			play("gush")
			play("cheer")
	elif s.done == 2 and s.t >= DRINK:
		s.done = 3
		play("gulp")
	elif s.done == 3 and s.t >= DRINK + 56:
		s.done = 4
		play("cheer")

func finished() -> bool:
	return s.t >= END

# ---------------------------------------------------------------- the simple player

func bot(p: int) -> int:
	if s.ride[p] > 0 or s.t >= GUSH - 40:
		return 0
	var h: Dictionary = s.heroes[p]
	var mine: bool = s.players == 1 or s.t >= TREE or (int(s.t) / 460) % 2 == p     # the friends change places
	var knot := {}
	for k in s.canes:
		if k.whole and k.x + k.knot < 900.0 and Kit.noise(int(float(k.knot) * 9.0)) > 0.3:      # some he does not see, like anybody
			knot = k
			break
	if h.st == "jump":
		return Kit.KICK if h.t == 9 else 0
	if not knot.is_empty():
		var x: float = knot.x + knot.knot
		if s.players == 1:
			if x < 590.0:
				if h.dir != 1:
					return Kit.RIGHT
				if x < 556.0 and h.st in ["idle", "walk"]:
					return Kit.JUMP
				return 0
		elif not mine:
			var gap: float = h.x - x
			if h.dir != -1:
				return Kit.LEFT
			if gap > 100.0:
				return Kit.LEFT
			if gap < 40.0:
				return Kit.RIGHT
			return Kit.JUMP if h.st in ["idle", "walk"] and x < 760.0 else 0
	var to := 446.0 if mine else 640.0
	if s.players > 1 and s.t >= TREE:
		to = 412.0 if p == 0 else 468.0
	if absf(float(h.x) - to) > 9.0:
		return Kit.RIGHT if h.x < to else Kit.LEFT
	if h.dir != -1:
		return Kit.LEFT
	if not mine or s.stuck > 0 or h.st != "idle" and h.st != "walk":
		return 0
	if s.w > 0.112:
		return 0
	var kick: bool = s.kind == "punch"
	var ahead: float = float(s.w) * (11.0 if kick else 6.0)
	var off := _handle(ahead) + 0.35 * (Kit.noise(int(s.pass_n) * 7 + p) - 0.5)       # a hand is never exact
	if absf(off) < 0.24 or (s.w < 0.004 and absf(_handle()) < NEAR) or s.w < 0.002:
		return Kit.KICK if kick else Kit.PUNCH
	return 0

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var jolt := Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * float(s.shake) * 0.35
	_heap(c)
	_people(c)
	_table(c)
	_press_back(c, jolt)
	for k in s.canes:
		_draw_cane(c, k, jolt)
	_press_front(c, jolt)
	_juice(c, jolt)
	_counter(c)
	_draw_wheel(c, jolt)
	var order := []
	for i in s.players:
		order.append([s.heroes[i].y, i])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for one in order:
		_fighter(c, one[1], jolt)
	for b in s.bits:
		var at := Vector2(b.x, float(b.y) - float(b.z))
		if b.k == "spark":
			c.draw_line(at, at - Vector2(b.vx, -float(b.vz)) * 1.6, GOLD, 3)
		elif b.k == "juice":
			c.draw_circle(at, 6, Color("7d9440"))
			c.draw_circle(at, 4.5, JUICE)
		else:
			c.draw_set_transform(at, float(b.t) * 0.3, Vector2.ONE)
			c.draw_rect(Rect2(-8, -4, 16, 8), Kit.INK)
			c.draw_rect(Rect2(-6, -2.5, 12, 5), Color("d9c98a"))
			c.draw_set_transform(Vector2.ZERO)
	if s.t >= TREE:
		_twenty(c)
	if s.done >= 2:
		_fountain(c)
	for p in s.pops:
		if p.t < 18:
			Kit.burst(c, Vector2(p.x, p.y), p.t, 26.0 if p.n == 0 else 40.0, GOLD, int(p.x))
		if p.n > 0:
			var up := Kit.ease_out(Kit.span(p.t, 0, 14))
			Kit.text(c, str(p.n), Vector2(p.x, float(p.y) - 34 * up), 24 if p.n < 160 else 34, Color(Color.WHITE if p.n < 160 else GOLD, 1.0 - Kit.span(p.t, 36, 50)))

## The dry cane that has gone through, behind the counter: it grows.
func _heap(c: CanvasItem) -> void:
	var high := minf(float(s.fed) / 46.0, 62.0)
	for k in int(8 + high * 0.6):
		var u := Kit.noise(k + 3)
		var at := Vector2(212 + 70 * (Kit.noise(k) - 0.5) * 1.6, 372 - high * u * (1.0 - 0.5 * absf(Kit.noise(k) - 0.5)))
		var way := Vector2(34, 0).rotated(-0.5 + 1.0 * Kit.noise(k + 9))
		c.draw_line(at - way, at + way, Kit.INK, 9)
		c.draw_line(at - way, at + way, Color("d8c48c").darkened(0.25 * Kit.noise(k + 5)), 5)

func _table(c: CanvasItem) -> void:
	var y := PRESS.y - BITE_Z + 14.0
	for x in [470.0, 660.0, 850.0]:
		Kit.shadow(c, Vector2(x + 8, PRESS.y + 2), 90, 0)
		Kit.limb(c, Vector2(x - 12, PRESS.y), Vector2(x + 8, y + 10), 6, 6, Color("7a4c2c"), 2.5)
		Kit.limb(c, Vector2(x + 28, PRESS.y), Vector2(x + 8, y + 10), 6, 6, Color("6a4026"), 2.5)
	Kit.box(c, Rect2(376, y, 600, 12), Color("a5703f"), 3)
	c.draw_line(Vector2(378, y + 3), Vector2(960, y + 3), Color("c99358"), 3)
	for k in 14:
		c.draw_line(Vector2(400 + k * 42, y + 7), Vector2(420 + k * 42, y + 7), Color("7c4f2a"), 2)
	# a striped cloth of the market hangs from the edge
	for k in 24:
		var x := 400.0 + k * 24.0
		var sway := 2.5 * sin(s.t * 0.06 + k * 0.5)
		c.draw_colored_polygon(PackedVector2Array([Vector2(x, y + 13), Vector2(x + 24, y + 13), Vector2(x + 24 + sway, y + 36), Vector2(x + 12 + sway, y + 44), Vector2(x + sway, y + 36)]), Color("2fa39a") if k % 2 == 0 else Color("fff1dc"))

func _press_back(c: CanvasItem, jolt: Vector2) -> void:
	var o := PRESS + jolt
	Kit.shadow(c, PRESS + Vector2(0, 4), 210, 0)
	for sd in [-1.0, 1.0]:                 # the frame: two bent iron legs with bolts
		var leg := PackedVector2Array([o + Vector2(sd * 30, -240), o + Vector2(sd * 46, -236), o + Vector2(sd * 48, -130), o + Vector2(sd * 74, 0), o + Vector2(sd * 48, 0), o + Vector2(sd * 30, -120)])
		Kit.shape(c, leg, RUST.darkened(0.15), 3)
		c.draw_line(o + Vector2(sd * 40, -228), o + Vector2(sd * 40, -130), RUST.lightened(0.25), 3)
		for k in 3:
			Kit.disc(c, o + Vector2(sd * 38, -222 + 40 * k), 3.5, Color("c9a27a"), 1.5)

## Two iron rollers with grooves; the lower one turns with the wheel, the upper one against it.
func _press_front(c: CanvasItem, jolt: Vector2) -> void:
	var o := PRESS + jolt
	var open := 0.0
	for k in s.canes:
		if k.x <= MOUTH and k.x + k.long > MOUTH - 20.0:
			open = 26.0 if k.tree else 4.0 + 3.0 * int(k.many)
	var y := -BITE_Z
	for up in [1.0, -1.0]:
		var mid := o + Vector2(4, y - up * (22 + open * 0.5))
		Kit.disc(c, mid, 23, IRON, 3)
		for q in 8:
			var a: float = float(s.a) * 1.6 * up + TAU * q / 8.0
			var d := Vector2(cos(a), -sin(a))
			c.draw_line(mid + d * 8, mid + d * 21, IRON.darkened(0.35), 4)
			c.draw_line(mid + d * 10 + Vector2(-1, -1), mid + d * 20 + Vector2(-1, -1), IRON.lightened(0.3), 1.5)
		Kit.disc(c, mid, 7, RUST, 2)
	# the bridge above with the big screw, and the tray below with the spout
	Kit.box(c, Rect2(o + Vector2(-50, -256), Vector2(100, 17)), RUST, 3)
	c.draw_line(o + Vector2(-46, -252), o + Vector2(46, -252), RUST.lightened(0.35), 3)
	Kit.limb(c, o + Vector2(0, -258), o + Vector2(0, -278), 6, 6, IRON, 2.5)
	Kit.limb(c, o + Vector2(-22, -281), o + Vector2(22, -281), 4, 4, RUST.lightened(0.1), 2.5)
	var tray := PackedVector2Array([o + Vector2(36, -131), o + Vector2(34, -120), o + Vector2(-40, -112), o + Vector2(-104, -98), o + Vector2(-106, -106), o + Vector2(-42, -122), o + Vector2(-36, -131)])
	Kit.shape(c, tray, Color("9aa3b5"), 3)
	c.draw_polyline(PackedVector2Array([o + Vector2(28, -126), o + Vector2(-40, -118), o + Vector2(-100, -104)]), Color("d6dde8"), 2.5)
	var hot := Kit.span(s.strain, 0.35, 1.0)
	if hot > 0.0:                          # before it gets stuck it smokes and glows
		for k in 5:
			var age := fposmod(s.t + k * 9.0, 34.0) / 34.0
			c.draw_circle(o + Vector2(-30 + 15 * k + 8 * sin(age * 5 + k), -250 - 46 * age), 5 + 9 * age, Color(0.2, 0.17, 0.2, 0.6 * hot * (1.0 - age)))
		c.draw_circle(o + Vector2(4, y), 34 + 4 * sin(s.t * 0.7), Color(1.0, 0.35, 0.1, 0.35 * hot))

func _draw_cane(c: CanvasItem, k: Dictionary, jolt: Vector2) -> void:
	var y := PRESS.y - BITE_Z + jolt.y
	var r := 34.0 if k.tree else 8.5
	var many: int = k.many
	for q in many:
		var off: float = -9.0 * (q - (many - 1) * 0.5) * 1.5 + (0.0 if many == 1 else 5.0)
		if k.tree:
			off = -20.0
		var x0 := maxf(k.x, MOUTH - 8.0)
		var x1 := minf(k.x + k.long + q * 9.0, 990.0)
		var pinch: float = 1.0 if k.x > MOUTH - 4.0 else 0.0
		if x1 > x0 + 4.0:
			var body := Color("7f9a3e") if q != 1 else Color("7d4a78")
			c.draw_line(Vector2(x0, y + off * pinch), Vector2(x0 + 40, y + off), Kit.INK, r * 2 + 6)
			c.draw_line(Vector2(x0 + 34, y + off), Vector2(x1, y + off), Kit.INK, r * 2 + 6)
			c.draw_line(Vector2(x0, y + off * pinch), Vector2(x0 + 40, y + off), body, r * 2)
			c.draw_line(Vector2(x0 + 34, y + off), Vector2(x1, y + off), body, r * 2)
			c.draw_line(Vector2(x0 + 10, y + off - r * 0.45), Vector2(x1, y + off - r * 0.45), body.lightened(0.35), r * 0.45)
			c.draw_line(Vector2(x0 + 10, y + off + r * 0.6), Vector2(x1, y + off + r * 0.6), Color("5b3560"), r * 0.6)
			var ring := 26.0 if not k.tree else 74.0
			for j in int(k.long / ring) + 1:
				var x: float = k.x + 12.0 + j * ring
				if x > x0 + 4 and x < x1:
					c.draw_line(Vector2(x, y + off - r), Vector2(x, y + off + r), Color("3c2a3a"), 3.0 if not k.tree else 6.0)
					c.draw_line(Vector2(x + 3, y + off - r), Vector2(x + 3, y + off + r), Color("e3dfa2"), 1.5 if not k.tree else 4.0)
			if k.x + k.long < 980.0:               # a few leaves at the end
				for j in 3:
					c.draw_line(Vector2(x1, y + off), Vector2(x1 + 30 + 6 * j, y + off - 12 + 11 * j), Color("4d7a35"), 4)
	if k.x < MOUTH - 12.0:                     # flat and dry on the other side, bending down behind the counter
		var from := MOUTH - 50.0
		var out := minf(MOUTH - 12.0 - k.x, 100.0)
		var tail := maxf(MOUTH - 130.0 - (k.x + k.long - 130.0 - MOUTH + 130.0), 0.0) if k.x + k.long < MOUTH else 0.0
		var pts := PackedVector2Array()
		for j in 7:
			var d := lerpf(minf(tail, out), out, j / 6.0)
			pts.append(Vector2(from - d * 0.8, y + d * d * 0.009))
		var wide := (5.0 + 3.0 * many) if not k.tree else 20.0
		c.draw_polyline(pts, Kit.INK, wide + 5)
		c.draw_polyline(pts, Color("dccb95"), wide)
		c.draw_polyline(pts, Color("a88f56"), 1.5)
	if k.whole:                                 # the knot: a thick woody lump with a red glow of danger
		var at := Vector2(k.x + k.knot, y - 4)
		if at.x < 960.0:
			var beat := 0.5 + 0.5 * sin(s.t * 0.3)
			c.draw_arc(at, 29 + 4 * beat, 0, TAU, 22, Color(RED, 0.9), 4)
			var lump := PackedVector2Array()
			for j in 11:
				var a := TAU * j / 11.0
				lump.append(at + Vector2(cos(a) * 21, sin(a) * 18) * (0.86 + 0.24 * Kit.noise(j + 2)))
			Kit.shape(c, lump, Color("6d4b2c"), 3)
			c.draw_arc(at + Vector2(-2, 0), 10, 0.3, 5.2, 10, Color("a77c49"), 3)
			c.draw_arc(at + Vector2(-2, 0), 4, 0, 4.5, 8, Color("3e2818"), 2.5)

func _juice(c: CanvasItem, jolt: Vector2) -> void:
	var flow: float = s.flow
	if s.t >= TREE + 30 and s.done < 2:
		flow = 1.2 * Kit.span(s.w, 0.02, 0.08)
	var lip := PRESS + jolt + Vector2(-105, -102)
	if flow > 0.08:
		var w := 2.0 + 5.0 * minf(flow, 1.3)
		c.draw_polyline(PackedVector2Array([PRESS + jolt + Vector2(10, -128), PRESS + jolt + Vector2(-42, -120), lip]), JUICE, w)
		var foot := 338.0 - (34.0 * Kit.span(s.glass, 0, s.need) if s.swap == 0 else -6.0)
		var mid := Vector2(SPOUT - 1, lip.y + 12)
		c.draw_polyline(PackedVector2Array([lip, mid, Vector2(SPOUT, foot)]), Color("8ba24a"), w + 3)
		c.draw_polyline(PackedVector2Array([lip, mid, Vector2(SPOUT, foot)]), JUICE, w)
		for k in 3:                             # it never runs evenly
			var u := fposmod(s.t * 0.08 + k * 0.33, 1.0)
			c.draw_circle(mid.lerp(Vector2(SPOUT, foot), u), w * 0.62, JUICE.lightened(0.35))
	elif fposmod(s.t, 40.0) < 12.0 and s.fed > 0.0:
		c.draw_circle(lip + Vector2(-4, 6 + pow(fposmod(s.t, 40.0), 2.0) * 0.6), 3, JUICE)
	if s.spill > 0:
		for k in 5:
			var u := fposmod(s.t * 0.09 + k * 0.2, 1.0)
			c.draw_circle(Vector2(SPOUT + (k - 2) * 12 * u, 340 - 16 * Kit.swell(u)), 3, JUICE)

## A tall glass with a red line; h: how high, u: how full. Foam on top.
func _glass(c: CanvasItem, foot: Vector2, size: float, u: float, tilt := 0.0) -> void:
	var w := 15.0 * size
	var h := 44.0 * size
	c.draw_set_transform(foot, tilt, Vector2.ONE)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-w, -h), Vector2(w, -h), Vector2(w * 0.76, 0), Vector2(-w * 0.76, 0)]), Color(0.85, 0.95, 1.0, 0.45))
	if u > 0.02:
		var top := -h * 0.82 * u
		var wt := lerpf(w * 0.76, w, -top / h) - 2.0
		c.draw_colored_polygon(PackedVector2Array([Vector2(-wt, top), Vector2(wt, top), Vector2(w * 0.76 - 2, -3), Vector2(-w * 0.76 + 2, -3)]), JUICE)
		c.draw_line(Vector2(-wt, top), Vector2(wt, top), Color("fbffe6"), 5.0 * size)
		for k in 3:
			c.draw_circle(Vector2(-wt * 0.6 + wt * 0.6 * k, top - 1.5), 3.2 * size, Color("fbffe6"))
	c.draw_polyline(PackedVector2Array([Vector2(-w, -h), Vector2(-w * 0.76, 0), Vector2(w * 0.76, 0), Vector2(w, -h)]), Kit.INK, 3)
	c.draw_line(Vector2(-w * 0.95, -h * 0.82), Vector2(w * 0.95, -h * 0.82), Color(RED, 0.9), 2)
	c.draw_line(Vector2(-w * 0.55, -h * 0.75), Vector2(-w * 0.45, -h * 0.25), Color(1, 1, 1, 0.8), 2.5)
	c.draw_set_transform(Vector2.ZERO)

func _counter(c: CanvasItem) -> void:
	Kit.shadow(c, Vector2(150, 398), 210, 0)
	Kit.box(c, Rect2(66, 342, 172, 54), Color("b5723c"), 3)
	for k in 4:
		c.draw_line(Vector2(68 + 43 * k, 354), Vector2(68 + 43 * k, 394), Color("7d4a26"), 3)
	c.draw_line(Vector2(70, 376), Vector2(234, 376), Color("c98a50"), 2)
	Kit.box(c, Rect2(58, 336, 188, 11), Color("e0b070"), 3)
	# limes, because no juice of the market goes without them
	for k in 3:
		Kit.disc(c, Vector2(82 + 13 * k, 331 - 7 * (k % 2)), 7, Color("6faa3a"), 2)
	var size := 0.95 if s.need < 80.0 else 1.3
	if s.t < TREE + 30:
		var come := Kit.ease_out(1.0 - minf(float(s.swap) / 14.0, 1.0))
		if s.swap < 14:
			_glass(c, Vector2(SPOUT + 52 * (1.0 - come), 337), size, float(s.glass) / float(s.need))
	if s.serve_t < 22:                     # full: it slides to the first one in the line
		var u := Kit.ease_io(float(s.serve_t) / 22.0)
		_glass(c, Vector2(lerpf(SPOUT, 116, u), 337), 0.95 if s.last_need < 80.0 else 1.3, 1.0, -0.14 * Kit.swell(u))

func _draw_wheel(c: CanvasItem, jolt: Vector2) -> void:
	var o := PRESS + jolt * 1.4 + Vector2(0, 10 - AXLE)
	var a: float = s.a
	c.draw_arc(o, RIM, 0, TAU, 44, Kit.INK, 21)
	c.draw_arc(o, RIM, 0, TAU, 44, RUST, 14)
	c.draw_arc(o, RIM + 3, PI * 1.05, PI * 1.75, 18, RUST.lightened(0.35), 4)
	for q in 6:
		var d := Vector2(cos(a + q * TAU / 6 + 0.5), -sin(a + q * TAU / 6 + 0.5))
		c.draw_line(o + d * 12, o + d * (RIM - 5), Kit.INK, 13)
		c.draw_line(o + d * 12, o + d * (RIM - 5), RUST.lightened(0.08), 7)
	for q in 12:
		var d := Vector2(cos(a + q * TAU / 12), -sin(a + q * TAU / 12))
		c.draw_circle(o + d * RIM, 2.4, Color("d0a07a"))
	Kit.disc(c, o, 15, IRON, 3)
	Kit.disc(c, o, 6, GOLD.darkened(0.2), 2)
	# the place of the push: an open bracket, bright while a handle is in it
	var there: bool = absf(_handle()) < NEAR and s.stuck == 0 and s.t < GUSH - 40
	c.draw_arc(o, RIM + 24, -MOMENT - NEAR, -MOMENT + NEAR, 12, Kit.INK, 9)
	c.draw_arc(o, RIM + 24, -MOMENT - NEAR, -MOMENT + NEAR, 12, GOLD if there else Color("fff1dc", 0.75), 5)
	for q in 2:                                # the two red handles
		var d := Vector2(cos(a + q * PI), -sin(a + q * PI))
		var at := o + d * RIM
		if s.w > 0.05:                         # a trail behind them
			c.draw_arc(o, RIM, -a - q * PI + 0.2, -a - q * PI + 0.2 + minf(float(s.w) * 6.0, 0.9), 8, Color(RED, 0.4), 12)
		Kit.limb(c, at - d * 6, at + d * 15, 8, 11, RED, 3)
		c.draw_circle(at + d * 13 + Vector2(-3, -4), 4, Color(1, 0.75, 0.7))

func _fighter(c: CanvasItem, i: int, jolt: Vector2) -> void:
	var h: Dictionary = s.heroes[i]
	var r: int = s.ride[i]
	if r > 0 and r < RIDE:
		_rider(c, i, r, jolt)
		return
	if r >= RIDE and r < RIDE + 16:            # flat on the ground for a moment
		var g: Dictionary = h.duplicate()
		g.st = "down"
		g.t = 40
		Hero.draw(c, g, s.t)
		return
	Hero.draw(c, h, s.t)
	var head := Vector2(float(h.x) + int(h.dir) * 9, float(h.y) - float(h.z) - 170)
	if r > 0:                                  # stars go round his head
		for k in 3:
			var a: float = s.t * 0.16 + k * TAU / 3
			_star(c, head + Vector2(cos(a) * 28, sin(a) * 8 - 18), 7, GOLD)
	elif s.tired[i] > 0.6:                     # sweat: time to change places
		for k in 2:
			var u := fposmod(s.t * 0.04 + k * 0.5, 1.0)
			c.draw_circle(head + Vector2((k * 2 - 1) * (14 + 16 * u), -8 - 16 * Kit.swell(u * 0.8)), 4 - 2 * u, Color("8fdcff"))

func _star(c: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for k in 10:
		var a := -PI * 0.5 + PI * k / 5.0
		pts.append(at + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.45))
	Kit.shape(c, pts, col, 2)

## He holds on to the wheel and goes round with it, twice, feet in the air.
func _rider(c: CanvasItem, i: int, r: int, jolt: Vector2) -> void:
	var o := PRESS + jolt + Vector2(0, 10 - AXLE)
	var turn := _back(r)
	var a := MOMENT - turn
	var speed := _back(r) - _back(r - 1)
	var pts: Array[Vector2] = []
	for k in 4:                                # hands, chest, hip, feet: each one later than the one before
		var late := a + speed * k * 2.6 + 0.05 * k * sin(r * 0.5)
		var far: float = [RIM + 4, RIM + 42, RIM + 82, RIM + 142][k]
		pts.append(o + Vector2(cos(late), -sin(late)) * far)
	if r < 16:                                 # first he only wonders
		pts = [o + Vector2(RIM + 4, -20), Vector2(436, 294), Vector2(440, 336), Vector2(446, 412)]
	Kit.shadow(c, Vector2(clampf(pts[2].x, 200, 460), 428), 70, 80)
	var cloth: Color = Hero.CLOTH[i]
	var side := (pts[1] - pts[2]).orthogonal().normalized()
	for q in [-1.0, 1.0]:
		var kick: Vector2 = pts[3] + side * q * (14 + 12 * sin(r * 0.6 + q))
		var knee: Vector2 = pts[2].lerp(kick, 0.5) + side * q * 9
		Kit.limb(c, pts[2] + side * q * 6, knee, 14, 11, cloth.darkened(0.35))
		Kit.limb(c, knee, kick, 11, 8, cloth.darkened(0.35))
		Kit.limb(c, kick, kick + side * 12, 8, 6, Hero.TRIM[i])
	Kit.limb(c, pts[2], pts[1], 16, 20, cloth)
	for q in [-1.0, 1.0]:
		Kit.limb(c, pts[1] + side * q * 10, pts[0] + side * q * 7, 9, 8, Color("d9a074"))
		Kit.disc(c, pts[0] + side * q * 7, 10, Hero.TRIM[i])
	var head: Vector2 = pts[1] + (pts[1] - pts[2]).normalized() * 25 + side * 9
	Kit.disc(c, head, 17, Color("d9a074"))
	c.draw_line(head - side * 16 + (pts[1] - pts[2]).normalized() * 5, head + side * 16 + (pts[1] - pts[2]).normalized() * 5, Hero.TRIM[i], 7)
	for q in [-1.0, 1.0]:
		c.draw_circle(head + side * q * 6, 4, Color.WHITE)
		c.draw_circle(head + side * q * 6, 1.8, Kit.INK)

func _people(c: CanvasItem) -> void:
	var gone: int = s.served
	var u := Kit.ease_io(Kit.span(s.serve_t, 40, 70)) if gone > 0 else 1.0
	for k in range(3, -1, -1):                 # the line moves up when somebody has got his glass
		var n := gone + k - 1
		if n < 0:
			continue
		var place: float = k + (1.0 - u)
		var x := 104.0 - (place - 1.0) * 44.0
		var wait: bool = s.t >= TREE
		if k == 0:                             # the one with the glass walks away to the left, drinking
			if s.serve_t > 130 or wait:
				continue
			var off := Kit.span(s.serve_t, 40, 130)
			_person(c, Vector2(104 - 230 * off * off, 378), n, -1 if s.serve_t > 44 else 1, 1 if s.serve_t > 20 else 0, s.serve_t > 44, s.serve_t)
		else:
			_person(c, Vector2(x, 378 - 5 * k), n, 1, 2 if wait and k == 1 and s.done >= 2 else 0, u < 1.0 and u > 0.0, s.t)

## hold: 0 nothing in the hand, 1 drinks from a glass, 2 the great moment of the first one in the line.
func _person(c: CanvasItem, foot: Vector2, n: int, face: int, hold: int, walk: bool, t: int) -> void:
	Kit.shadow(c, foot, 60, 0)
	var size := 0.94 + 0.1 * Kit.noise(n + 70)
	var base := Transform2D(0.0, Vector2(size * face, size), 0.0, foot)
	c.draw_set_transform_matrix(base)
	var skin: Color = SKINS[(n * 3 + 1) % SKINS.size()]
	var shirt: Color = SHIRTS[(n * 5 + 2) % SHIRTS.size()]
	var legs := Color("39446b") if n % 3 > 0 else Color("7a5238")
	for q in [-1.0, 1.0]:
		var step: float = sin(t * 0.26) * q if walk else 0.0
		Kit.limb(c, Vector2(q * 8, -72), Vector2(q * 9 + step * 13, -6 - maxf(step, 0.0) * 7), 10, 7, legs.darkened(0.15 if q < 0 else 0.0), 2.5)
		Kit.limb(c, Vector2(q * 9 + step * 13, -5), Vector2(q * 9 + step * 13 + 10, -4), 6, 5, Color("a5522c"), 2.5)
	var breath := 1.5 * sin(s.t * 0.07 + n)
	Kit.limb(c, Vector2(0, -78), Vector2(2, -120 + breath), 18, 20, shirt, 2.5)
	if n % 2 == 0:
		for k in 3:
			c.draw_line(Vector2(-16, -86 - 13 * k), Vector2(19, -86 - 13 * k), shirt.darkened(0.28), 4)
	var head := Vector2(5, -156 + breath)
	var hair := Color("241813") if n % 4 > 0 else Color("b9b2a8")
	Kit.disc(c, head + Vector2(-4, -4), 19, hair, 2.5)
	Kit.disc(c, head, 16, skin, 2.0)
	var drink := 0.0
	var lift := 0.0
	if hold == 1:
		drink = Kit.ease_io(Kit.span(t, 22, 36))
	elif hold == 2:
		drink = Kit.ease_io(Kit.span(s.t, DRINK - 14, DRINK)) * (1.0 - Kit.ease_io(Kit.span(s.t, DRINK + 30, DRINK + 40)))
		lift = Kit.overshoot(Kit.span(s.t, DRINK + 54, DRINK + 68)) if s.t > DRINK + 54 else 0.0
	var wide: bool = hold == 2 and s.t > DRINK + 30       # he stops, with eyes like plates
	for q in [-3.0, 8.0]:
		if drink > 0.8:
			c.draw_line(head + Vector2(q - 3, -3), head + Vector2(q + 3, -3), Kit.INK, 2)
		elif wide:
			c.draw_circle(head + Vector2(q, -3), 4.4, Color.WHITE)
			c.draw_circle(head + Vector2(q + 0.6, -3), 2.0, Kit.INK)
		else:
			c.draw_circle(head + Vector2(q, -3), 2.2, Kit.INK)
	if lift > 0.3:
		c.draw_colored_polygon(PackedVector2Array([head + Vector2(-4, 4), head + Vector2(11, 4), head + Vector2(7, 12), head + Vector2(0, 12)]), Color("6a1420"))
	elif hold == 0:                            # thirsty: the tongue
		c.draw_line(head + Vector2(0, 6), head + Vector2(8, 6), Kit.INK, 2)
		if (s.t / 40 + n) % 3 == 0:
			c.draw_line(head + Vector2(5, 7), head + Vector2(6, 12), Color("e86a7a"), 4)
	if n % 3 == 0:
		c.draw_colored_polygon(PackedVector2Array([head + Vector2(-24, -9), head + Vector2(-12, -13), head + Vector2(-9, -25), head + Vector2(9, -25), head + Vector2(12, -13), head + Vector2(26, -9)]), Color("e9cf8d"))
		c.draw_line(head + Vector2(-11, -14), head + Vector2(12, -14), RED, 4)
	if hold == 0:
		var fan := 5.0 * sin(s.t * 0.3 + n)       # fans himself with his hand
		var e := Vector2(26, -98)
		Kit.limb(c, Vector2(8, -124), e, 8, 7, shirt.darkened(0.1), 2.5)
		Kit.limb(c, e, Vector2(30, -128 + fan), 7, 6, skin, 2.5)
		c.draw_set_transform(Vector2.ZERO)
		return
	var hand := Vector2(34, -104).lerp(Vector2(27, -146), drink).lerp(Vector2(24, -206), lift)
	var elbow := Kit.joint(Vector2(8, -124), hand, 34, 34, 1.0)
	Kit.limb(c, Vector2(8, -124), elbow, 8, 7, shirt.darkened(0.1), 2.5)
	Kit.limb(c, elbow, hand, 7, 6, skin, 2.5)
	c.draw_set_transform(Vector2.ZERO)
	var left := 1.0 - 0.7 * Kit.span(t, 36, 90) if hold == 1 else 1.0 - 0.4 * Kit.span(s.t, DRINK, DRINK + 30)
	_glass(c, base * (hand + Vector2(3, 14)), 0.95, left, -0.75 * drink * face)

## Twenty glasses in a row on the ground, waiting for the fountain.
func _twenty(c: CanvasItem) -> void:
	for k in 20:
		var u := Kit.overshoot(Kit.span(s.t, TREE + 20 + k * 5, TREE + 34 + k * 5)) if s.t > TREE + 20 + k * 5 else 0.0
		if u <= 0.0:
			continue
		var x := 52.0 + k * 45.0
		Kit.shadow(c, Vector2(x, 522), 34, 0)
		var fill := Kit.span(s.t, GUSH + 34 + 26 * Kit.noise(k), GUSH + 92 + 40 * Kit.noise(k + 5))
		_glass(c, Vector2(x, 522 + 40 * (1.0 - u)), 0.95, fill)

func _fountain(c: CanvasItem) -> void:
	var t: float = s.t - GUSH
	var o := PRESS + Vector2(4, -BITE_Z - 30)
	var power := Kit.ease_out(Kit.span(t, 0, 14)) * (1.0 - Kit.ease_io(Kit.span(t, 90, 130)))
	if power > 0.02:
		var top := 128.0 * power
		var stem := PackedVector2Array([o + Vector2(-13, 0), o + Vector2(-9, -top * 0.6), o + Vector2(-9, -top), o + Vector2(9, -top), o + Vector2(9, -top * 0.6), o + Vector2(13, 0)])
		Kit.shape(c, stem, JUICE, 3)
		for grow in [3.0, 0.0]:                 # the crown boils over
			for k in 7:
				var side := (k - 3) / 3.0
				c.draw_circle(o + Vector2(side * 34, -top - 6 + 24 * side * side + 4 * sin(s.t * 0.4 + k * 2)), 13 - 4 * absf(side) + grow, Kit.INK if grow > 0.0 else JUICE)
		c.draw_line(o + Vector2(-4, -6), o + Vector2(-3, -top * 0.8), Color("fbffe6"), 5)
	for k in 90:                                # drops that fly out and fall into the glasses
		var born := k * 1.1
		var age := t - born
		if age < 0.0 or age > 46.0:
			continue
		var u := age / 46.0
		var to := Vector2(52.0 + (k * 7 % 20) * 45.0 + 6 * Kit.noise(k), 490)
		var from := o + Vector2(0, -112)
		var at := from.lerp(to, u) + Vector2(0, -70.0 * 4.0 * u * (1.0 - u) * (0.6 + 0.6 * Kit.noise(k + 3)))
		var r := 5.0 + 4.0 * Kit.noise(k + 8)
		c.draw_circle(at, r + 2.0, Color("7d9440"))
		c.draw_circle(at, r, JUICE)
		c.draw_circle(at + Vector2(-r * 0.3, -r * 0.3), r * 0.4, Color("fbffe6"))
	if s.done >= 3:
		var u: float = s.t - DRINK
		for k in 5:
			Kit.Art.put(c, "party", "confetti", Vector2(250 + 150 * k + 10 * sin(u * 0.05 + k), 40 + fposmod(u * 1.5 + 60 * k, 260)), Color(1, 1, 1, Kit.span(u, 50, 64)))

func make_sounds() -> Dictionary:
	var out := {
		"push": Synth.mix([Synth.tone(210, 90, 0.14, 0.6, "triangle"), Synth.tone(880, 860, 0.25, 0.16), Synth.hiss(0.2, 0.2, 0.6)]),
		"push2": Synth.mix([Synth.tone(160, 70, 0.18, 0.65, "triangle"), Synth.tone(660, 650, 0.25, 0.16), Synth.hiss(0.2, 0.2, 0.7)]),
		"clunk": Synth.mix([Synth.tone(300, 260, 0.08, 0.4, "square"), Synth.tone(417, 400, 0.12, 0.25, "square")]),
		"groan": Synth.mix([Synth.tone(95, 48, 1.0, 0.5, "saw", 0.08), Synth.tone(63, 40, 1.1, 0.4, "square"), Synth.hiss(0.5, 0.3, 0.8)]),
		"whoop": Synth.tone(300, 900, 0.3, 0.3, "triangle", 0.03),
		"flop": Synth.mix([Synth.tone(150, 45, 0.25, 0.7), Synth.hiss(0.2, 0.4, 0.5)]),
		"crack": Synth.mix([Synth.hiss(0.12, 0.7, 0.1), Synth.tone(500, 120, 0.12, 0.5, "square"), Synth.after(Synth.hiss(0.05, 0.3, 0.1), Synth.hiss(0.08, 0.35, 0.2), 0.09)]),
		"knot": Synth.mix([Synth.tone(140, 60, 0.3, 0.6, "square"), Synth.hiss(0.2, 0.4, 0.5)]),
		"quake": Synth.mix([Synth.tone(70, 34, 0.45, 0.8), Synth.hiss(0.4, 0.4, 0.88)]),
		"rumble": Synth.mix([Synth.hiss(1.4, 0.5, 0.94), Synth.tone(44, 80, 1.4, 0.4, "saw", 0.6)]),
		"gush": Synth.mix([Synth.hiss(2.2, 0.55, 0.35), Synth.tone(180, 520, 0.7, 0.35)]),
		"gulp": Synth.after(Synth.after(Synth.tone(180, 320, 0.12, 0.45), Synth.tone(170, 310, 0.12, 0.45), 0.2), Synth.tone(160, 300, 0.12, 0.45), 0.4),
		"cheer": Synth.mix([Synth.hiss(1.5, 0.35, 0.55), Synth.tone(523, 523, 0.5, 0.2, "square"), Synth.after(Synth.tone(659, 659, 0.4, 0.2, "square"), Synth.tone(784, 784, 0.9, 0.22, "square"), 0.16)]),
	}
	for k in range(1, 7):                       # a row of glasses climbs the scale
		var hz: float = [523.0, 587.0, 659.0, 784.0, 880.0, 1047.0][k - 1]
		out["ding%d" % k] = Synth.mix([Synth.tone(hz * 2, hz * 2, 0.5, 0.3), Synth.tone(hz * 3.01, hz * 3, 0.25, 0.12)])
	return out
