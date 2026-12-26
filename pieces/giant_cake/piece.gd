extends "res://kit/piece.gd"
## THE GIANT CAKE. A birthday cake on wheels, with candles that do not want to go out. Only the wind of a fist may touch them.
## 0.0 s   the cake rolls into the square and stops with a wobble. The children light up: so do the ten candles below.
## 1.2 s   a blow that ends a hand before the flame puts it out: white air curls from the fist, the flame lies down flat, a
##         thread of smoke. Too far away: the flame leans back, shivers and stands up again. Too near: 3 ticks of stillness, a
##         hole in the cake, cream on the fist, then a lump that flies to the face. Two eyes look out of it.
##         Short candles want a kick, long ones a punch. When a side is dark the cake turns on by one candle.
## 8 s     all of it lights up again, the second floor too, and turns slowly. The floor above wants a jump. Striped candles are
##         tricks: a spark climbs up the wick, and a second later they burn again.
## 16.5 s  the top floor leans to one side and the other with one huge candle that sparkles like a firework. Jump when it comes.
## 26 s    dark. Only the huge candle, and it burns down. Everybody holds his breath.
## 28 s    the top opens: a tiny old lady jumps out, dances two steps and blows out the last flame. Puff. Lights, confetti.
const MID := Vector2(480, 396)
const R: Array[float] = [178.0, 118.0, 70.0]          # half the width of each floor
const LOW: Array[float] = [32.0, 70.0, 112.0]
const HIGH: Array[float] = [70.0, 112.0, 146.0]
const RING: Array[float] = [166.0, 106.0]             # where the candles stand
const COUNT: Array[int] = [10, 8]
const LIGHT := 70
const STEP2 := 480
const STEP3 := 990
const DARK := 1560
const OPEN := 1665
const PUFF := 1790
const END := 1900
const GAP := 202.0                                    # a body cannot go nearer to the middle than this
const TIP := {"punch": Vector2(105, 139), "kick": Vector2(126, 104), "air": Vector2(104, 60)}
const COLS: Array[Color] = [Color("ff8fb4"), Color("8fe0c8"), Color("ffd873")]
const CREAM := Color("fff6e4")
const GOLD := Color("ffcf3f")
const SPONGE := Color("b5713c")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Giant cake", "city": "salvador", "seconds": 31}

func start() -> void:
	s.candles = []
	for r in 2:
		for k in COUNT[r]:
			s.candles.append({"r": r, "k": k, "tall": r == 0 and (k * 3 + k / 5) % 2 == 1, "st": "off", "trick": false, "w": 0.0, "lean": 0.0, "v": 0.0, "t": 99, "swing": [-1, -1]})
	s.rot = [0.0, 0.0]
	s.base = 0.0              # the cake rolls to and fro: every distance must be judged again
	s.base_to = 0.0
	s.to = 0.0                # the lowest floor turns on to this angle
	s.rest = 0
	s.huge = {"hp": 6, "st": "off", "lean": 0.0, "v": 0.0, "t": 0, "swing": [-1, -1]}
	s.sway = 0.0
	s.holes = [[], [], []]
	s.points = [[0, 0], [0, 0]]
	s.done = [-1, -1]         # the last swing of each that already did something
	s.last_out = [-99, -99]
	s.cream = [0, 0]          # ticks since the blow into the cake
	s.count = [0, 0]
	s.where = ["hand_a", "hand_a"]
	s.pool = []
	s.slide = [0.0, 0.0]
	s.puffs = []
	s.pops = []
	s.bits = []
	s.phase = 0
	s.hold = 0
	s.shake = 0
	s.shy = rand_int(0, 999)
	for i in s.players:
		s.heroes[i].x = 96.0 if i == 0 else 864.0
		s.heroes[i].y = 410.0

# ---------------------------------------------------------------- where things are

func _mx() -> float:                             # the middle of the cake: it rolls a little on its wheels
	return MID.x + s.base


func _angle(k: Dictionary) -> float:
	return TAU * int(k.k) / COUNT[k.r] + float(s.rot[k.r])

func _spot(k: Dictionary) -> Vector2:           # the flame: x on the screen, height above the floor
	var tall := 57.0 if k.tall else 24.0 if k.r == 1 else 22.0
	return Vector2(_mx() + RING[k.r] * cos(_angle(k)), HIGH[k.r] + tall + (14.0 if k.r == 1 else 12.0))

func _near_side(k: Dictionary, d: int) -> bool: # d 1: the left side of the cake, where one looks right
	return cos(_angle(k)) * -d > 0.9

func _huge_spot() -> Vector2:
	return Vector2(_mx() + s.sway, 196.0)

# ---------------------------------------------------------------- one tick

func tick(inputs: Array) -> void:
	for list in [s.pops, s.puffs, s.bits]:
		for p in list:
			p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	s.puffs = s.puffs.filter(func(p): return p.t < 16)
	s.bits = s.bits.filter(func(p): return p.t < 44)
	s.shake = maxi(int(s.shake) - 1, 0)
	if s.hold > 0:
		s.hold -= 1
		return
	_cake()
	for i in s.players:
		_hero(i, inputs[i])
	if s.t < DARK and s.t >= LIGHT:
		_winds()
	_flames()
	_end()

func _hero(i: int, input: int) -> void:
	var h: Dictionary = s.heroes[i]
	if s.t >= DARK:
		input = 0
	var from: float = h.x
	var side := -1.0 if h.x < _mx() else 1.0
	Hero.step(h, input)
	var wet: bool = s.pool.any(func(p): return absf(float(p.x) - float(h.x)) < 38.0 and absf(float(p.y) - float(h.y)) < 15.0)
	if wet and h.st in ["idle", "walk"]:         # cream is slippery: the feet go on
		s.slide[i] = lerpf(float(s.slide[i]), (float(h.x) - from) * 1.25, 0.06)
		h.x = from + float(s.slide[i])
		if absf(float(s.slide[i])) > 1.0 and s.t % 16 == 0:
			play("slip")
	else:
		s.slide[i] = float(h.x) - from
	h.y = maxf(float(h.y), 392.0)
	if h.y < 444.0 and absf(float(h.x) - _mx()) < GAP:      # the cake is solid; round the front there is room
		h.x = _mx() + side * (GAP)
	if s.cream[i] > 0:
		s.cream[i] += 1
		if s.cream[i] == 3:
			h.blink = 0
			Hero.hurt(h, 0, _mx(), false)
			h.blink = 0
		if s.cream[i] == 13:
			play("splat")
		if s.cream[i] > 96:
			s.cream[i] = 0

func _light(k: Dictionary, trick: bool) -> void:
	k.st = "on"
	k.trick = trick
	k.t = 0
	k.w = 0.0

func _cake() -> void:
	var t: int = s.t
	if t == 2:
		play("roll")
	if t == LIGHT:
		play("lit")
		for k in s.candles:
			if k.r == 0:
				_light(k, false)
	if t < STEP2:
		s.base = lerpf(float(s.base), float(s.base_to), 0.1)
		s.rest += 1
		s.rot[0] = lerpf(float(s.rot[0]), float(s.to), 0.16)
		if t > LIGHT and s.rest > 24:            # no flame left where somebody stands: turn on by one candle
			var some := false
			for i in s.players:
				var d := 1 if s.heroes[i].x < _mx() else -1
				some = some or s.candles.any(func(k): return k.st == "on" and k.r == 0 and _near_side(k, d))
			if not some or s.rest > 170:
				s.to -= TAU / COUNT[0]
				var way := 1.0 if s.base_to < 0.0 else -1.0
				s.base_to = way * rand_float(14.0, 40.0)
				s.rest = 0
				play("turn")
		return
	if s.phase == 0:
		s.phase = 1
		play("lit")
		s.shake = 6
		for k in s.candles:
			_light(k, int(k.k) % 3 == 1)
	s.base = lerpf(float(s.base), 38.0 * sin((t - STEP2) * 0.021) if t < DARK else 0.0, 0.08)
	s.rot[0] -= 0.0105
	s.rot[1] += 0.0085
	if t >= STEP3 and s.phase == 1:
		s.phase = 2
		s.huge.st = "on"
		play("fuse")
		s.shake = 8
	if t >= STEP3:
		s.sway = 66.0 * sin((t - STEP3) * 0.047) * Kit.span(t, STEP3, STEP3 + 60) * (1.0 - Kit.ease_io(Kit.span(t, DARK - 20, DARK + 20)))
		if t < DARK and (t - STEP3) % 67 == 30:
			play("creak")
		if t < DARK and t % 90 == 0:
			play("fuse")

## The fist stops in the air. What stands within a hand of it feels the wind; what is behind it is cake.
func _winds() -> void:
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		var b := Hero.blow(h)
		if b.is_empty() or s.done[i] == h.swing or absf(float(h.y) - MID.y) > Kit.LANE:
			continue
		var d: int = h.dir
		var tip: Vector2 = TIP[b.kind] * Vector2(d, 1) + Vector2(h.x, h.z)
		if (_mx() - tip.x) * d < 0.0:            # he looks away from the cake
			continue
		if s.puffs.is_empty() or s.puffs[-1].id != h.swing * 2 + i:
			s.puffs.append({"x": tip.x, "y": float(h.y) - tip.y, "d": d, "t": 0, "id": h.swing * 2 + i})
			play("whiff")
		# 1. the wall of the floor at this height
		var floor_k := 0 if tip.y < HIGH[0] else 1 if tip.y < HIGH[1] else 2
		if (tip.x - (_mx() - d * R[floor_k])) * d > 0.0:
			_hole(i, floor_k, tip, b.kind)
			continue
		# 2. the huge one
		if s.huge.st == "on" and b.kind == "air":
			var gap := (_huge_spot().x - d * 12.0 - tip.x) * d
			if gap < -6.0:
				_hole(i, 2, tip, b.kind)
				continue
			var force := clampf(1.4 - gap / 40.0, 0.0, 1.0)
			if tip.y > 124.0 and gap < 110.0:
				s.huge.v = d * (0.06 + 0.16 * force)
				if force >= 0.6:
					_blow_huge(i)
					continue
		# 3. the candles
		var best := {}
		var power := 0.0
		var broke := false
		for k in s.candles:
			var at := _spot(k)
			if not _near_side(k, d) or absf(at.y - tip.y) > (30.0 if b.kind == "air" else 17.0) or b.kind == "air" and k.r == 0:      # the foot flies over the low ones
				continue
			var gap := (at.x - tip.x) * d
			if gap < -5.0 and b.kind == "air" and tip.y > at.y - 16.0:      # over it, through the flame: that is wind enough
				if k.st == "on" and gap > -44.0:
					power = 1.0
					best = k
			elif gap < -5.0:
				broke = true
			elif k.st == "on" and clampf(1.3 - gap / 40.0, 0.0, 1.0) > power:
				power = clampf(1.3 - gap / 40.0, 0.0, 1.0)
				best = k
			elif k.st == "on" and gap < 90.0:    # a breath only: it answers, too
				k.v = d * 0.05
		if broke:
			_hole(i, floor_k - 1 if floor_k > 0 else 0, tip, b.kind)
			continue
		if best.is_empty():
			continue
		best.v = d * (0.08 + 0.2 * power)
		if best.swing[i] != h.swing:
			best.swing[i] = h.swing
			best.w += power
		if best.w >= 0.6:
			s.done[i] = h.swing
			_out(i, best, true)

func _out(i: int, k: Dictionary, first: bool) -> void:
	var points := 60 if k.r == 0 else 90
	k.w = 0.0
	if k.trick:
		k.st = "spark"
		k.trick = false
		k.t = 0
		points = 30
		play("puff")
		play("spark")
	else:
		k.st = "off"
		if k.t < 80 and s.t > STEP2 + 80:        # it had just come back: quick is worth more
			points += 60
		k.t = 0
		play("puff")
	s.score[i] += points
	s.points[k.r][i] += points
	var at := _spot(k)
	s.pops.append({"x": at.x, "y": MID.y - at.y - 34.0, "t": 0, "n": points})
	if not first:
		return
	s.last_out[i] = s.t
	if s.players > 1 and absi(int(s.last_out[0]) - int(s.last_out[1])) < 14:     # both winds at once run round the cake
		play("both")
		s.shake = 4
		for o in s.candles:
			if o.st == "on" and o.r == k.r and absi(int(o.k) - int(k.k)) in [1, COUNT[k.r] - 1]:
				o.v = 0.3
				_out(i, o, false)

func _blow_huge(i: int) -> void:
	s.done[i] = s.heroes[i].swing
	s.huge.hp -= 1
	s.huge.t = 0
	s.hold = 2
	s.score[i] += 80
	var at := _huge_spot()
	s.pops.append({"x": at.x, "y": MID.y - at.y - 60.0, "t": 0, "n": 80})
	play("big_puff")
	if s.huge.hp <= 0:                            # almost! one spark is left, and it comes back
		s.huge.hp = 4
		s.score[i] += 200
		s.pops.append({"x": at.x, "y": MID.y - at.y - 90.0, "t": 0, "n": 200})
		s.shake = 8
		play("both")
		play("spark")

func _hole(i: int, f: int, tip: Vector2, kind: String) -> void:
	var h: Dictionary = s.heroes[i]
	var d: int = h.dir
	s.done[i] = h.swing
	s.hold = 7                                    # the blow stays in the cake, long enough to be seen
	s.shake = 5
	s.score[i] = maxi(int(s.score[i]) - 140, 0)
	var turn: float = s.rot[mini(f, 1)] if f < 2 else 0.0
	s.holes[f].append({"a": (PI if d > 0 else 0.0) - turn, "z": clampf(tip.y, LOW[f] + 14.0, HIGH[f] - 10.0), "n": rand_int(0, 99)})
	if s.holes[f].size() > 7:
		s.holes[f].pop_front()
	s.cream[i] = 1
	s.where[i] = "foot_a" if kind != "punch" else "hand_a" if int(h.swing) % 2 == 0 else "hand_b"
	s.count[i] += 1
	var edge := _mx() - d * R[f]
	for q in 9:
		s.bits.append({"x": edge, "y": MID.y - tip.y, "vx": -d * rand_float(0.5, 4.5), "vy": rand_float(-5.0, -0.5), "t": 0, "r": rand_float(3.0, 8.0)})
	s.pool.append({"x": edge - d * rand_float(24.0, 70.0), "y": rand_float(402.0, 420.0), "n": rand_int(0, 99), "t": s.t})
	if s.pool.size() > 5:
		s.pool.pop_front()
	play("squash")

func _flames() -> void:
	var all: Array = s.candles.duplicate()
	all.append(s.huge)
	for k in all:                                 # a flame on a spring: it leans away, shivers, stands up again
		k.t += 1
		k.v += -float(k.lean) * 0.05 - float(k.v) * 0.11
		k.lean = clampf(float(k.lean) + float(k.v), -1.4, 1.4)
		if k.has("w"):
			k.w = maxf(float(k.w) - 0.012, 0.0)
			if k.st == "spark" and k.t >= 62 and s.t < DARK:
				k.st = "on"
				k.t = 0
				play("pop")

func _end() -> void:
	if s.t < DARK:
		return
	if s.phase < 5:
		s.phase = 5
		play("dark")
		for k in s.candles:
			k.st = "off"
			k.t = 0
		s.huge.st = "last"
		s.huge.t = 0
		for r in 2:                               # a whole floor without a hole counts double
			if s.holes[r].is_empty():
				for i in s.players:
					if s.points[r][i] > 0:
						s.score[i] += s.points[r][i]
						s.pops.append({"x": _mx() + (-1 if i == 0 else 1) * (R[r] + 60.0), "y": MID.y - HIGH[r], "t": 0, "n": s.points[r][i]})
				play("both")
	elif s.phase == 5 and s.t >= OPEN - 40:
		s.phase = 6
		play("breath")
	elif s.phase == 6 and s.t >= OPEN:
		s.phase = 7
		s.shake = 6
		play("jump_out")
		for q in 14:
			s.bits.append({"x": _mx(), "y": MID.y - 150.0, "vx": rand_float(-4.0, 4.0), "vy": rand_float(-7.0, -2.0), "t": 0, "r": rand_float(3.0, 8.0)})
	elif s.phase == 7 and s.t >= PUFF:
		s.phase = 8
		s.huge.st = "off"
		s.huge.t = 0
		play("puff")
	elif s.phase == 8 and s.t >= PUFF + 22:
		s.phase = 9
		play("cheer")
		for h in s.heroes:
			Hero.cheer(h)

func finished() -> bool:
	return s.t >= END

# ---------------------------------------------------------------- the simple player

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	if s.t < LIGHT - 20 or s.t >= DARK:
		return 0
	var d := 1 if p == 0 else -1
	var n: int = int(h.swing) * 7 + p * 31 + int(s.shy)
	var miss := 18.0 * Kit.noise(n) - (24.0 if Kit.noise(n + 3) > 0.84 else 0.0)      # sometimes his eye is wrong
	var goal := _mx() - d * (RING[0] + 126.0 + 8.0)
	var press := 0
	if s.huge.st == "on" and s.t % 400 > 60:
		goal = _mx() - d * (GAP)
		var soon: float = 66.0 * sin((s.t + 17 - STEP3) * 0.047)
		if h.st == "jump":
			return Kit.KICK if h.t == 11 else 0
		if soon * d < -56.0:
			press = Kit.JUMP
	else:
		var best := {}
		for k in s.candles:
			if k.st == "on" and _near_side(k, d) and (best.is_empty() or cos(_angle(k)) * -d > cos(_angle(best)) * -d):
				best = k
		if h.st == "jump":
			return Kit.KICK if h.t == 11 else 0
		if not best.is_empty():
			var reach := 105.0 if best.tall else 126.0 if best.r == 0 else 104.0
			goal = minf((_spot(best).x - _mx()) * d + _mx() - reach - 7.0 - miss, _mx() - GAP)      # as if he always stood on the left
			goal = _mx() + (goal - _mx()) * d
			press = Kit.PUNCH if best.tall else Kit.KICK if best.r == 0 else Kit.JUMP
	var dx := goal - float(h.x)
	if absf(dx) > 5.0:
		return Kit.RIGHT if dx > 0.0 else Kit.LEFT
	if h.dir != d:
		return Kit.RIGHT if d > 0 else Kit.LEFT
	if h.y > 414.0:
		return Kit.UP
	if h.st != "idle" or press == 0 or s.t % 12 != (int(s.shy) + p * 5) % 12:
		return 0
	return press

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	for k in 6:
		_child(c, Vector2([54.0, 128.0, 214.0, 742.0, 826.0, 902.0][k], 366.0), k)
	for p in s.pool:                              # cream on the ground
		var u := Kit.ease_out(Kit.span(s.t - int(p.t), 8, 26))
		for q in 5:
			var at := Vector2(p.x, p.y) + Vector2((q - 2) * 15.0, 5.0 * (Kit.noise(int(p.n) + q) - 0.5))
			c.draw_set_transform(at, 0.0, Vector2(u, 0.36 * u))
			c.draw_circle(Vector2(0, 4), 19 + 6 * Kit.noise(int(p.n) + q * 3), Color("c9a27e"))
		for q in 5:
			var at := Vector2(p.x, p.y) + Vector2((q - 2) * 15.0, 5.0 * (Kit.noise(int(p.n) + q) - 0.5))
			c.draw_set_transform(at, 0.0, Vector2(u, 0.36 * u))
			c.draw_circle(Vector2.ZERO, 17 + 6 * Kit.noise(int(p.n) + q * 3), CREAM)
		c.draw_set_transform(Vector2.ZERO)
	_draw_cake(c)
	var order: Array = range(s.players)
	order.sort_custom(func(a, b): return float(s.heroes[a].y) < float(s.heroes[b].y))
	for i in order:
		_fighter(c, i)
	for b in s.bits:
		var at := Vector2(float(b.x) + float(b.vx) * int(b.t), float(b.y) + float(b.vy) * int(b.t) + 0.17 * int(b.t) * int(b.t))
		var r: float = float(b.r) * (1.0 - Kit.span(b.t, 30, 44))
		c.draw_circle(at, r + 2, Color("8c5a3c"))
		c.draw_circle(at, r, CREAM)
	for p in s.puffs:                             # the wind of the fist: three curls that run ahead
		var u := Kit.ease_out(float(p.t) / 16.0)
		for q in 3:
			var at := Vector2(float(p.x) + int(p.d) * (8 + 30 * u), float(p.y) + (q - 1) * 11)
			var tone := Color(1, 1, 1, 0.95 * (1.0 - u))
			c.draw_line(at - Vector2(int(p.d) * 20, 0), at, tone, 4 - 2 * u)
			c.draw_arc(at + Vector2(0, -5), 5, PI * 0.5 - int(p.d) * PI * 0.9 * u, PI * 0.5, 8, tone, 4 - 2 * u)
	if s.t >= DARK:
		_night(c)
	for p in s.pops:
		var up := Kit.ease_out(Kit.span(p.t, 0, 14))
		var big: bool = p.n >= 100
		if big:
			Kit.burst(c, Vector2(p.x, p.y), p.t, 34.0, GOLD, int(p.x))
		Kit.text(c, str(p.n), Vector2(p.x, float(p.y) - 22 * up), maxi(1, int((32 if big else 21) * (1.0 - Kit.ease_in(Kit.span(p.t, 38, 50))))), GOLD if big else Color.WHITE)

func _roll() -> Vector2:                          # it comes from the right and stops with a wobble
	var u := Kit.ease_out(Kit.span(s.t, 0, 50))
	return Vector2(760.0 * (1.0 - u), 0) + Vector2(sin(s.t * 2.4), 0) * float(s.shake) * 0.5

## One floor of the cake: wall, icing that drips, pearls below. What sits on it goes round with it.
func _floor(c: CanvasItem, at: Vector2, f: int, rot: float) -> void:
	var r := R[f]
	var flat := 0.13
	var top := at - Vector2(0, HIGH[f])
	var low := at - Vector2(0, LOW[f])
	var col := COLS[f]
	c.draw_set_transform(low, 0.0, Vector2(1, flat))
	c.draw_circle(Vector2.ZERO, r + 3, Kit.INK)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_rect(Rect2(top.x - r - 3, top.y, r * 2 + 6, HIGH[f] - LOW[f]), Kit.INK)
	c.draw_set_transform(low, 0.0, Vector2(1, flat))
	c.draw_circle(Vector2.ZERO, r, col)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_rect(Rect2(top.x - r, top.y, r * 2, HIGH[f] - LOW[f]), col)
	c.draw_rect(Rect2(top.x - r, top.y, r * 0.22, HIGH[f] - LOW[f]), col.lightened(0.25))
	c.draw_rect(Rect2(top.x + r * 0.72, top.y, r * 0.28, HIGH[f] - LOW[f]), col.darkened(0.14))
	var many := [22, 16, 10][f] as int
	for k in many:                                # pearls of cream at the foot, a coloured sweet between
		var a := TAU * k / many + rot
		if sin(a) > -0.05:
			var p := low + Vector2(r * cos(a), r * flat * sin(a) - 4)
			c.draw_circle(p, 9, Color(0.5, 0.25, 0.3))
			c.draw_circle(p, 7, CREAM)
			if k % 2 == 0 and absf(cos(a)) < 0.93:
				var q := p - Vector2(0, (HIGH[f] - LOW[f]) * 0.42)
				c.draw_circle(q, 5.5, Color(0.4, 0.15, 0.25))
				c.draw_circle(q, 3.8, [Color("e2353c"), Color("5a6fe0"), Color("ff9a2e")][k / 2 % 3])
	# the icing: a lid of cream, and drops of different length on its front
	for pass_k in 2:
		var grow := 2.5 if pass_k == 0 else 0.0
		var tone := Color(0.45, 0.2, 0.3) if pass_k == 0 else CREAM
		for k in many:
			var a := TAU * (k + 0.5) / many + rot
			if sin(a) > -0.08:
				var p := top + Vector2((r - 3) * cos(a), r * flat * sin(a))
				var deep: float = [7.0, 5.0, 4.0][f] + [13.0, 9.0, 7.0][f] * Kit.noise(k * 5 + f * 40)
				var w := (r * TAU / many * 0.36) * (0.45 + 0.55 * absf(sin(a))) + grow
				c.draw_line(p, p + Vector2(0, deep), tone, w * 1.7)
				c.draw_circle(p + Vector2(0, deep), w * 0.85, tone)
	c.draw_set_transform(top, 0.0, Vector2(1, flat))
	c.draw_circle(Vector2.ZERO, r + 2.5, Color(0.45, 0.2, 0.3))
	c.draw_circle(Vector2.ZERO, r, CREAM)
	c.draw_arc(Vector2.ZERO, r * 0.86, 0, TAU, 40, Color("f0d6bd"), 5)
	c.draw_set_transform(Vector2.ZERO)
	for h in s.holes[f]:                          # the bites, through the icing
		var a: float = float(h.a) + rot
		if sin(a) > -0.2:
			var p := at + Vector2(r * cos(a) * 0.93, r * flat * sin(a) - float(h.z))
			var wide := 0.7 + 0.3 * maxf(sin(a), 0.0)
			c.draw_set_transform(p, 0.0, Vector2(wide, 1.0) * 1.15)
			c.draw_circle(Vector2.ZERO, 20, Kit.INK)
			c.draw_circle(Vector2.ZERO, 18, CREAM)
			c.draw_circle(Vector2(0, 1), 13, SPONGE)
			c.draw_circle(Vector2(-3, -3), 7, SPONGE.darkened(0.3))
			for q in 3:
				c.draw_circle(Vector2(-7 + 7 * q, 6), 1.8, SPONGE.lightened(0.35))
			c.draw_set_transform(Vector2.ZERO)

func _draw_cake(c: CanvasItem) -> void:
	var o := Vector2(_mx(), MID.y) + _roll()
	c.draw_set_transform(o + Vector2(0, 9), 0.0, Vector2(1, 0.1))
	c.draw_circle(Vector2.ZERO, 222, Color(0.1, 0.05, 0.15, 0.42))
	c.draw_set_transform(Vector2.ZERO)
	# the board on wheels
	Kit.box(c, Rect2(o + Vector2(-206, -20), Vector2(412, 13)), Color("a5703f"), 3)
	c.draw_rect(Rect2(o + Vector2(-203, -18), Vector2(406, 3)), Color("d09a62"))
	var spin: float = (_roll().x + float(s.base)) / 13.0
	for q in [-168.0, -58.0, 58.0, 168.0]:
		var w := o + Vector2(q, 2)
		Kit.disc(c, w, 13, Color("7a4c2c"), 3)
		for k in 2:
			var a := spin + k * PI * 0.5
			c.draw_line(w - Vector2(cos(a), sin(a)) * 10, w + Vector2(cos(a), sin(a)) * 10, Color("d8a878"), 3)
		c.draw_circle(w, 4, GOLD)
	var r0: float = s.rot[0]
	var r1: float = s.rot[1]
	_floor(c, o, 0, r0)
	_ring(c, o, 0, false)
	_floor(c, o, 1, r1)
	_ring(c, o, 1, false)
	# the top floor leans
	var lean: float = s.sway
	c.draw_set_transform(Vector2.ZERO)
	_floor(c, o + Vector2(lean * 0.3, 0), 2, lean * 0.01)
	if s.t < DARK and s.phase >= 2:
		_huge(c, o)
	elif s.phase < 2 and s.t < DARK:             # a promise: the big one stands there from the beginning
		_huge(c, o)
	_ring(c, o, 1, true)
	_ring(c, o, 0, true)

func _ring(c: CanvasItem, o: Vector2, r: int, front: bool) -> void:
	for k in s.candles:
		if k.r != r:
			continue
		var a := _angle(k)
		if (sin(a) >= 0.0) != front:
			continue
		var tall := 57.0 if k.tall else 24.0 if r == 1 else 22.0
		var foot := o + Vector2(RING[r] * cos(a), RING[r] * 0.13 * sin(a) - HIGH[r])
		var near: bool = absf(cos(a)) > 0.9 and k.st == "on"
		_candle(c, foot, tall, k, near)

const FLAME := [Vector2(0, -21), Vector2(4, -13), Vector2(8, -5), Vector2(7.5, 2), Vector2(4, 7), Vector2(0, 8.5), Vector2(-4, 7), Vector2(-7.5, 2), Vector2(-8, -5), Vector2(-3, -12)]

func _fire(c: CanvasItem, at: Vector2, lean: float, size: float, n: float) -> void:
	var shape := PackedVector2Array(FLAME)
	var high := 1.0 + 0.12 * sin(s.t * 0.5 + n) - 0.35 * absf(lean)
	c.draw_circle(at + Vector2(0, -4 * size), 21 * size, Color(1.0, 0.75, 0.25, 0.2))
	c.draw_set_transform(at, lean, Vector2(size * 1.25, size * high * 1.2))
	c.draw_colored_polygon(shape, Color("7a2210"))
	c.draw_set_transform(at, lean, Vector2(size, size * high))
	c.draw_colored_polygon(shape, Color("ff8a1e"))
	c.draw_set_transform(at + Vector2(0, 2 * size), lean, Vector2(size, size * high) * 0.6)
	c.draw_colored_polygon(shape, Color("fff09a"))
	c.draw_set_transform(Vector2.ZERO)

func _candle(c: CanvasItem, foot: Vector2, tall: float, k: Dictionary, near: bool) -> void:
	var tip := foot - Vector2(0, tall)
	var striped: bool = k.trick or k.st == "spark"
	var col := Color("ff5a5a") if striped else Color("6fa8ff") if k.tall else Color("fff0b8") if k.r == 1 else Color("b98cff")
	c.draw_rect(Rect2(tip.x - 6.5, tip.y - 2, 13, tall + 4), Kit.INK)
	c.draw_rect(Rect2(tip.x - 4.5, tip.y, 9, tall), col)
	c.draw_rect(Rect2(tip.x - 4.5, tip.y, 3, tall), col.lightened(0.45))
	for q in int(tall / 10.0):
		c.draw_line(tip + Vector2(-4.5, 8 + 10 * q), tip + Vector2(4.5, 4 + 10 * q), Color.WHITE if striped else col.darkened(0.2), 4 if striped else 2)
	c.draw_line(tip, tip + Vector2(0, -5), Kit.INK, 2.5)
	var fire := tip - Vector2(0, 12)
	var t: float = k.t
	if k.st == "on":
		_fire(c, fire, k.lean, (1.05 if near else 0.82) * Kit.overshoot(Kit.span(t, 0, 10)) * (1.0 - 0.3 * minf(float(k.w), 1.0)), int(k.k) * 1.7)
	elif k.st == "spark":                         # a spark climbs up the wick: this one is not finished
		var up := Kit.span(t, 12, 60)
		var at := foot.lerp(tip - Vector2(0, 6), up)
		for q in 5:
			var a := q * TAU / 5 + t * 0.4
			c.draw_line(at, at + Vector2(cos(a), sin(a)) * (7 + 5 * Kit.noise(int(t) + q)), GOLD if q % 2 == 0 else Color.WHITE, 2.5)
		c.draw_circle(at, 4, Color.WHITE)
	if k.st != "on" and t < 40 and s.t > LIGHT:     # the flame lies flat for two ticks, then smoke
		if t < 5:
			_fire(c, fire + Vector2(signf(float(k.lean)) * t * 5, 0), signf(float(k.lean)) * 1.4, 0.8 - 0.13 * t, 0)
		for q in 4:
			var u := (t - q * 4) / 28.0
			if u > 0.0 and u < 1.0:
				c.draw_circle(fire + Vector2(6 * sin(u * 6 + q), -34 * u), 3 + 6 * u, Color(0.92, 0.92, 0.96, 0.65 * (1.0 - u)))

func _huge(c: CanvasItem, o: Vector2) -> void:
	var x := float(s.sway)
	var foot := o + Vector2(x * 0.3, -HIGH[2] + 2)
	var tip := o + Vector2(x, -HIGH[2] - 30)
	Kit.limb(c, foot, tip, 14, 12, Color("ff4f8b"), 3)
	for q in 3:
		var p := foot.lerp(tip, 0.15 + 0.33 * q)
		c.draw_line(p + Vector2(-11, 3), p + Vector2(11, -4), Color.WHITE, 5)
	c.draw_line(tip, tip + Vector2(0, -9), Kit.INK, 4)
	var g: Dictionary = s.huge
	if g.st != "on":
		return
	var size := 1.1 + 0.17 * float(g.hp) - (0.5 if int(g.t) < 8 else 0.0)
	var fire := tip + Vector2(0, -20)
	_fire(c, fire, g.lean, size, 0.0)
	for q in 10:                                  # it sparkles like a firework
		var u := fposmod(s.t * 0.045 + Kit.noise(q) , 1.0)
		var a := TAU * Kit.noise(q * 7 + int(s.t * 0.045 + Kit.noise(q)) * 3)
		var p := fire + Vector2(cos(a), sin(a) - 0.4) * 58.0 * u + Vector2(0, 26 * u * u)
		c.draw_line(p, p + Vector2(cos(a), sin(a)) * 7 * (1.0 - u), GOLD if q % 2 == 0 else Color.WHITE, 3)

func _on(h: Dictionary, p: Vector2) -> Vector2:
	return Vector2(float(h.x) + int(h.dir) * p.x, float(h.y) - float(h.z) - p.y)

func _fighter(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.heroes[i]
	Hero.draw(c, h, s.t)
	var pose := Hero._pose(h, s.t)
	var head := _on(h, pose.head)
	var t: int = s.cream[i]
	var d: int = h.dir
	if t > 0:
		var hand := _on(h, pose[s.where[i]])
		if t < 60:                                # first on the fist
			for q in 3:
				Kit.disc(c, hand + Vector2(-8 + 8 * q, -3 * (q % 2)), 9, CREAM, 2.5)
		if t > 3 and t < 13:                      # then through the air
			var u := (t - 3) / 10.0
			var at := hand.lerp(head, u) + Vector2(0, -26.0 * Kit.swell(u))
			Kit.disc(c, at, 13, CREAM, 2.5)
			Kit.disc(c, at - Vector2(d * 14, -6) * (1.0 - u), 7, CREAM, 2.5)
		if t >= 13:                               # then on the face, with two eyes that look out
			var gone := Kit.ease_in(Kit.span(t, 78, 96))
			var wide := 1.0 + 0.35 * (1.0 - Kit.span(t, 13, 22))
			for pass_k in 2:
				for q in 7:
					var a := TAU * q / 7.0
					var r := (11.0 + 3.0 * Kit.noise(q)) * (1.0 - gone) + (2.5 if pass_k == 0 else 0.0)
					c.draw_circle(head + Vector2(d * 3 + cos(a) * 12 * wide, sin(a) * 13 + 14 * gone * (1 + q % 2)), r, Kit.INK if pass_k == 0 else CREAM)
			c.draw_circle(head + Vector2(d * 3, 0), 15 * (1.0 - gone), CREAM)
			var shut: bool = t % 34 in [22, 23, 24]
			for q in [-1.0, 1.0]:
				var eye := head + Vector2(d * 5 + q * 7, -3)
				if shut:
					c.draw_line(eye - Vector2(4, 0), eye + Vector2(4, 0), Kit.INK, 2.5)
				else:
					c.draw_circle(eye, 5, Kit.INK)
					c.draw_circle(eye, 3.6, Color.WHITE)
					c.draw_circle(eye + Vector2(d * 1.2, 0.5), 1.8, Kit.INK)
	if s.count[i] >= 3 and (t == 0 or t > 16):    # after the third time: a cherry, and it stays
		var nose := head + Vector2(d * 15, 4)
		c.draw_arc(nose + Vector2(d * 5, -8), 8, PI if d > 0 else -PI * 0.5, PI * 1.5 if d > 0 else 0.0, 6, Color("2f6a2c"), 2.5)
		Kit.disc(c, nose, 7, Color("e01f36"), 2.5)
		c.draw_circle(nose + Vector2(-2, -2), 2, Color(1, 0.8, 0.8))
	if s.phase == 6 or s.phase == 5 and s.t > OPEN - 60:      # he holds his breath
		for q in [-1.0, 1.0]:
			Kit.disc(c, head + Vector2(d * 6 + q * 9, 6), 7.5 + 0.6 * sin(s.t * 0.8), Color("e59a7c"), 2)

func _child(c: CanvasItem, foot: Vector2, n: int) -> void:
	var t: int = s.t
	var glad: bool = s.phase == 9 or t < 60 or (t > STEP2 and t < STEP2 + 50)
	var hop := absf(sin(t * 0.17 + n * 1.3)) * 11.0 if glad else 0.0
	Kit.shadow(c, foot, 36, hop)
	var skin: Color = [Color("8a5636"), Color("c98a5c"), Color("5f3a26"), Color("e0ab7c"), Color("7a4a30"), Color("b5794c")][n]
	var shirt: Color = [Color("ff8a3c"), Color("4aa8e8"), Color("ffd34d"), Color("e85a8c"), Color("6fcf5a"), Color("9a78e8")][n]
	var o := foot - Vector2(0, hop)
	var d := 1.0 if n < 3 else -1.0
	for q in [-1.0, 1.0]:
		Kit.limb(c, o + Vector2(q * 6, -32), o + Vector2(q * 7, -4), 6, 5, Color("4a5a86"), 2.5)
		Kit.limb(c, o + Vector2(q * 7, -3), o + Vector2(q * 7 + d * 6, -3), 4, 4, Color.WHITE, 2.5)
	Kit.limb(c, o + Vector2(0, -36), o + Vector2(0, -56), 12, 11, shirt, 2.5)
	var clap := sin(t * 0.3 + n)
	for q in [-1.0, 1.0]:
		var hand := o + (Vector2(q * 19, -88 + 4 * clap) if glad else Vector2(d * 15, -50 + q * 3 * maxf(clap, 0)))
		var elbow := Kit.joint(o + Vector2(q * 9, -56), hand, 16, 16, q if glad else -d)
		Kit.limb(c, o + Vector2(q * 9, -56), elbow, 4.5, 4, skin, 2.5)
		Kit.limb(c, elbow, hand, 4, 5, skin, 2.5)
	var head := o + Vector2(d * 2, -78)
	Kit.disc(c, head, 14, skin, 2.5)
	c.draw_arc(head, 12, PI * 1.02, PI * 1.98, 12, Color("22161a"), 6)
	for q in [-1.0, 1.0]:
		c.draw_circle(head + Vector2(d * 4 + q * 5, 0), 2, Kit.INK)
	if s.phase in [5, 6] and t > OPEN - 60:
		Kit.disc(c, head + Vector2(d * 5 - 6, 6), 5, skin.lightened(0.15), 1.5)
		Kit.disc(c, head + Vector2(d * 5 + 6, 6), 5, skin.lightened(0.15), 1.5)
	elif glad:
		c.draw_circle(head + Vector2(d * 4, 7), 4, Color("7a1420"))
	else:
		c.draw_line(head + Vector2(d * 4 - 4, 6), head + Vector2(d * 4 + 4, 6), Kit.INK, 2)
	var hat := head + Vector2(-d * 1, -11)          # paper hats
	Kit.shape(c, PackedVector2Array([hat + Vector2(-10, 0), hat + Vector2(10, 0), hat + Vector2(d * 2, -25)]), shirt.lightened(0.3), 2.5)
	c.draw_line(hat + Vector2(-5, -8), hat + Vector2(7, -6), Color.WHITE, 3)
	c.draw_circle(hat + Vector2(d * 2, -26), 4, Color.WHITE)

# ---------------------------------------------------------------- the end

func _night(c: CanvasItem) -> void:
	var t: float = s.t
	var back := Kit.ease_io(Kit.span(t, PUFF + 16, PUFF + 34))
	var dark := Kit.ease_out(Kit.span(t, DARK, DARK + 12)) * (1.0 - back)
	c.draw_rect(Rect2(-40, -40, 1040, 620), Color(0.05, 0.03, 0.14, 0.7 * dark + (0.12 if t >= PUFF and t < PUFF + 20 else 0.0)))
	var top := Vector2(_mx(), MID.y - HIGH[2])
	var tall := lerpf(34.0, 9.0, Kit.ease_io(Kit.span(t, DARK + 10, OPEN - 20)))
	var stub := top + Vector2(38.0 * Kit.ease_io(Kit.span(t, OPEN - 26, OPEN - 6)), 3)
	var lit: bool = s.huge.st == "last"
	if lit:                                       # only this light is left
		for q in 4:
			c.draw_circle(stub - Vector2(0, tall + 14), 150 - 34 * q + 4 * sin(t * 0.4), Color(1.0, 0.7, 0.3, 0.07))
	c.draw_set_transform(top, 0.0, Vector2(1, 0.13))
	c.draw_circle(Vector2.ZERO, R[2], CREAM.lerp(Color(0.75, 0.55, 0.45), 0.5 * dark))
	if t >= OPEN:
		c.draw_circle(Vector2(-14, 0), 30, Kit.INK)
		c.draw_circle(Vector2(-14, 0), 26, SPONGE.darkened(0.5))
	c.draw_set_transform(Vector2.ZERO)
	c.draw_rect(Rect2(stub.x - 13, stub.y - tall - 2, 26, tall + 4), Kit.INK)
	c.draw_rect(Rect2(stub.x - 11, stub.y - tall, 22, tall), Color("ff4f8b"))
	c.draw_line(stub + Vector2(-11, -tall * 0.4), stub + Vector2(11, -tall * 0.6), Color.WHITE, 4)
	c.draw_line(stub - Vector2(0, tall), stub - Vector2(0, tall + 7), Kit.INK, 3)
	var fire := stub - Vector2(0, tall + 17)
	if lit:
		_fire(c, fire, 0.5 * Kit.span(t, PUFF - 8, PUFF), 1.5 - 0.5 * Kit.span(t, DARK, OPEN - 20), 0)
	else:
		for q in 5:
			var u := (t - PUFF - q * 4) / 34.0
			if u > 0.0 and u < 1.0:
				c.draw_circle(fire + Vector2(18 * u + 6 * sin(u * 6 + q), -46 * u), 4 + 8 * u, Color(0.95, 0.95, 1, 0.7 * (1.0 - u)))
	if t >= OPEN:
		_lady(c, top)
	if t >= PUFF + 22:
		var u := t - PUFF - 22
		Kit.Art.put(c, "party", "lights", Vector2(480, 108 - 90 * (1.0 - Kit.overshoot(Kit.span(u, 0, 16)))))
		for q in 2:
			c.draw_set_transform(Vector2(256 + 448 * q, 212), 0.12 * sin(u * 0.1 + q), Vector2.ONE * Kit.overshoot(Kit.span(u, 4, 18)))
			Kit.Art.put(c, "party", "star", Vector2.ZERO)
			c.draw_set_transform(Vector2.ZERO)
		for q in 6:
			Kit.Art.put(c, "party", "confetti", Vector2(90 + 156 * q + 12 * sin(u * 0.07 + q), -10 + u * 2.6 + 70 * Kit.noise(q)))

## Tiny, round, with a bun, a shawl and very good shoes.
func _lady(c: CanvasItem, top: Vector2) -> void:
	var t: float = s.t - OPEN
	var up := Kit.span(t, 0, 24)
	var fly := 74.0 * 4.0 * up * (1.0 - up) if up < 1.0 else 0.0
	var x := -14.0
	var turn := 1.0
	var bob := 0.0
	var kick := 0.0
	if t >= 30 and t < 100:                       # two steps: one to the left, one to the right
		var u := (t - 30) / 35.0
		x += -26.0 * Kit.swell(clampf(u, 0, 1)) + 14.0 * Kit.swell(clampf(u - 1.0, 0, 1))
		bob = 9.0 * absf(sin(u * TAU))
		turn = -1.0 if u < 1.0 else 1.0
		kick = sin(u * TAU)
	var blow := Kit.span(t, 104, 118) * (1.0 - Kit.span(t, 134, 142))
	var o := top + Vector2(x, 2.0 - fly - bob - (6.0 * absf(sin(t * 0.2)) if t > 150 else 0.0))
	if up < 0.3:
		return
	c.draw_set_transform(o, 0.12 * blow, Vector2(turn * 1.15, 1.15))
	for q in [-1.0, 1.0]:
		var foot := Vector2(q * 7 + 9 * maxf(kick * q, 0.0), -2 - 9 * maxf(kick * q, 0.0))
		Kit.limb(c, Vector2(q * 5, -14), foot, 3.5, 3, Color("f0d2b4"), 2.5)
		Kit.limb(c, foot, foot + Vector2(6, 0), 3.5, 3, Color("d8243c"), 2.5)
	Kit.shape(c, PackedVector2Array([Vector2(-17, -10), Vector2(17, -10), Vector2(9, -34), Vector2(-9, -34)]), Color("7a4fc0"), 2.5)
	for q in 4:
		c.draw_circle(Vector2(-10 + 7 * q, -15 - 3 * (q % 2)), 2, GOLD)
	Kit.limb(c, Vector2(-8, -33), Vector2(8, -33), 6, 6, Color("ff9ac0"), 2.5)      # the shawl
	var arm := sin(t * 0.18) * 6.0
	for q in [-1.0, 1.0]:
		var hand := Vector2(q * 19, -42 + arm * q) if t < 100 or t > 150 else Vector2(q * 11, -20)
		Kit.limb(c, Vector2(q * 9, -31), hand, 3.5, 3.5, Color("f0d2b4"), 2.5)
	var head := Vector2(2, -48)
	Kit.disc(c, head + Vector2(-6, -12), 7, Color("e8e6ee"), 2.5)
	Kit.disc(c, head + Vector2(-1, -2), 12, Color("e8e6ee"), 2.5)
	c.draw_circle(head + Vector2(1.5, 1), 9.5, Color("f0d2b4"))
	for q in [-1.0, 1.0]:
		c.draw_circle(head + Vector2(3 + q * 4, 0), 4, Kit.INK)
		c.draw_circle(head + Vector2(3 + q * 4, 0), 2.8, Color("dff4ff"))
		c.draw_circle(head + Vector2(3.6 + q * 4, 0.4), 1.3, Kit.INK)
	if blow > 0.1:
		Kit.disc(c, head + Vector2(8, 6), 3 + 3 * blow, Color("e8a890"), 1.5)
	else:
		c.draw_arc(head + Vector2(3, 4), 3, 0.2, PI - 0.2, 6, Kit.INK, 1.8)
	c.draw_set_transform(Vector2.ZERO)
	if t >= 122 and t < 134:                      # one small puff
		for q in 3:
			var at := o + Vector2(20 + (t - 122) * 1.8, -50 + 4 * q)
			c.draw_line(at, at + Vector2(9, 1), Color(1, 1, 1, 0.9), 2.5)

func make_sounds() -> Dictionary:
	var out := {
		"roll": Synth.mix([Synth.hiss(0.9, 0.4, 0.9), Synth.tone(70, 55, 0.9, 0.3, "saw", 0.1)]),
		"lit": Synth.hiss(0.2, 0.2, 0.3),
		"turn": Synth.mix([Synth.tone(180, 260, 0.2, 0.2, "triangle"), Synth.hiss(0.25, 0.2, 0.7)]),
		"whiff": Synth.hiss(0.14, 0.35, 0.65),
		"puff": Synth.mix([Synth.hiss(0.3, 0.4, 0.6), Synth.tone(620, 300, 0.16, 0.25)]),
		"big_puff": Synth.mix([Synth.hiss(0.5, 0.55, 0.75), Synth.tone(300, 120, 0.3, 0.35)]),
		"spark": Synth.mix([Synth.hiss(0.9, 0.16, 0.05), Synth.tone(900, 1700, 0.9, 0.06, "square", 0.2)]),
		"pop": Synth.mix([Synth.tone(500, 1200, 0.1, 0.35), Synth.hiss(0.08, 0.3, 0.1)]),
		"fuse": Synth.hiss(1.3, 0.13, 0.02),
		"creak": Synth.tone(150, 210, 0.4, 0.13, "saw", 0.1),
		"squash": Synth.mix([Synth.tone(240, 60, 0.22, 0.6), Synth.hiss(0.2, 0.45, 0.85)]),
		"splat": Synth.mix([Synth.tone(420, 130, 0.12, 0.4), Synth.hiss(0.16, 0.5, 0.6)]),
		"slip": Synth.tone(500, 900, 0.14, 0.12),
		"dark": Synth.tone(500, 90, 0.7, 0.3, "triangle"),
		"breath": Synth.hiss(0.6, 0.3, 0.7),
		"jump_out": Synth.after(Synth.tone(300, 1100, 0.2, 0.4), Synth.after(Synth.tone(784, 784, 0.12, 0.25, "square"), Synth.tone(988, 988, 0.2, 0.25, "square"), 0.16), 0.45),
		"both": Synth.after(Synth.after(Synth.tone(523, 523, 0.1, 0.25, "square"), Synth.tone(659, 659, 0.1, 0.25, "square"), 0.08), Synth.tone(1047, 1047, 0.35, 0.25, "square"), 0.16),
		"cheer": Synth.mix([Synth.hiss(1.4, 0.35, 0.55), Synth.tone(523, 523, 0.5, 0.2, "square"), Synth.after(Synth.tone(659, 659, 0.4, 0.2, "square"), Synth.tone(784, 784, 0.9, 0.22, "square"), 0.16)]),
	}
	for k in 5:
		out.lit = Synth.after(out.lit, Synth.tone(600 + 120 * k, 660 + 120 * k, 0.09, 0.2, "triangle"), 0.06 * k)
	return out
