extends "res://kit/piece.gd"
## THE POPCORN CART. A pot that is much too hot, a lid that jumps, and people with paper bags on both sides.
## 0.0 s   the cart stands in the middle, one person already holds up an empty striped bag. The lid sits still.
## 0.5 s   the sign: the lid rises, trembles faster and faster, steam whistles out, the pot glows. 44 ticks.
## 1.3 s   the lid JUMPS, popcorn shows under it: now! A punch sends the burst high, a kick sends it low, the way the fighter
##         looks. Hit: 4 ticks of stillness, the lid flies off spinning, the popcorn goes in an arc into the bag.
##         In the middle of the jump the whole burst goes in and fills a bag at once: double.
##         Too early: the lid slams shut, black smoke, the pot has to warm up again. Too late: it bursts all over the street.
## 8 s     bags on both sides, low (a child) and high (a grown-up with long arms). A hard corn shoots out now and then: dark,
##         with a red glow; kick it back into the pot, or guard. Whoever is hit falls into the popcorn: two feet, then a head
##         with popcorn on it and a dove that sits down and eats.
## 17 s    the pot does not rest any more: short bursts one after the other. The popcorn reaches the knees along the wall.
## 24.5 s  the pot swells, everybody covers his ears. 27 s: one second of silence, the lid slides off.
## 28 s    one single popcorn as large as the cart opens slowly out of it, lump after lump. The fighter takes a bite. Cheer.
const CART := Vector2(480, 392)
const LID := 118.0                 # height of the rim of the pot
const STEP2 := 480
const STEP3 := 1010
const PLAY := 1470                 # the last burst
const HUSH := 1600                 # silence
const OPEN := 1660                 # the giant opens
const BITE := 1765
const END := 1890
const WARN: Array[int] = [46, 40, 28]
const WINDOW: Array[int] = [20, 18, 16]
const FULL := 20                   # popcorn in a full bag
const BURST := 22
const FLY := 40                    # ticks from the pot to a bag
const HIGH := 204.0                # the mouth of a high bag, and of a low one
const LOW := 84.0
const CREAM := Color("fff3cf")
const BUTTER := Color("f6cf6a")
const RED := Color("d8323c")
const GOLD := Color("ffcf3f")
## Three popcorns, one px large: three or four soft lumps. The last point is the first one again.
const FORMS: Array[PackedVector2Array] = [
	[Vector2(1.03, 0.00), Vector2(1.06, 0.39), Vector2(0.86, 0.72), Vector2(0.50, 0.86), Vector2(0.14, 0.77), Vector2(-0.15, 0.87), Vector2(-0.48, 0.83), Vector2(-0.69, 0.58), Vector2(-0.67, 0.24), Vector2(-0.30, 0.00), Vector2(-0.54, -0.20), Vector2(-0.64, -0.54), Vector2(-0.50, -0.86), Vector2(-0.18, -1.02), Vector2(0.17, -0.94), Vector2(0.38, -0.66), Vector2(0.45, -0.38), Vector2(0.79, -0.29), Vector2(1.03, 0.00)],
	[Vector2(1.00, 0.00), Vector2(0.94, 0.34), Vector2(0.67, 0.57), Vector2(0.32, 0.55), Vector2(0.14, 0.80), Vector2(-0.16, 0.90), Vector2(-0.44, 0.76), Vector2(-0.62, 0.52), Vector2(-0.94, 0.34), Vector2(-1.08, 0.00), Vector2(-0.98, -0.36), Vector2(-0.68, -0.57), Vector2(-0.32, -0.56), Vector2(-0.14, -0.77), Vector2(0.16, -0.88), Vector2(0.43, -0.74), Vector2(0.51, -0.43), Vector2(0.82, -0.30), Vector2(1.00, 0.00)],
	[Vector2(0.92, 0.00), Vector2(0.87, 0.32), Vector2(0.60, 0.50), Vector2(0.49, 0.85), Vector2(0.19, 1.09), Vector2(-0.19, 1.09), Vector2(-0.50, 0.86), Vector2(-0.61, 0.51), Vector2(-0.77, 0.28), Vector2(-0.92, 0.00), Vector2(-0.82, -0.30), Vector2(-0.52, -0.44), Vector2(-0.31, -0.54), Vector2(-0.15, -0.85), Vector2(0.17, -0.97), Vector2(0.49, -0.85), Vector2(0.64, -0.54), Vector2(0.73, -0.27), Vector2(0.92, 0.00)]]
const SHIRTS: Array[Color] = [Color("2f7fd0"), Color("f2a33a"), Color("3fa35c"), Color("c2488f"), Color("f4ead8"), Color("7b57c2")]
const SKINS: Array[Color] = [Color("8a5232"), Color("c98a5c"), Color("5e3622"), Color("e0ab7c"), Color("a86a42")]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Popcorn cart", "city": "rio", "seconds": 31}

func start() -> void:
	s.pot = "rest"           # rest, warn, open, away (the lid is in the air), burnt
	s.pt = 0                 # ticks of that
	s.rest = 22
	s.lid_dir = 1
	s.bursts = []            # clouds on their way
	s.corns = []             # hard corns
	s.next_corn = 560
	s.bags = []
	s.last_side = 1
	s.next_bag = 0
	s.fallen = 0.0           # popcorn on the street
	s.pops = []
	s.puffs = []
	s.hold = 0
	s.shake = 0
	s.down = [0, 0]          # ticks since the fall into the popcorn, 0 = standing
	s.dove = [0, 0]          # ticks that the dove has been sitting there
	s.bow = [0, 0]           # seen by the bot: how badly this player judges the next burst
	s.fair = 0
	for i in s.players:
		s.heroes[i].x = 372.0 if i == 0 else 588.0
		s.heroes[i].y = 418.0
		s.bow[i] = rand_int(-3, 3)
	_person(1, false)
	s.bags[0].x = 826.0
	s.bags[0].st = "wait"

func _stage() -> int:
	return 0 if s.t < STEP2 else 1 if s.t < STEP3 else 2

# ---------------------------------------------------------------- the people

func _person(side: int, high: bool) -> void:
	s.bags.append({"side": side, "high": high, "st": "come", "t": 0, "x": 480.0 + side * 560.0, "n": 0, "look": rand_int(0, 9999), "hop": 0, "one": false})

func _spot(b: Dictionary) -> float:
	return 480.0 + int(b.side) * (392.0 if b.high else 338.0)

func _people() -> void:
	for b in s.bags:
		b.t += 1
		b.hop = maxi(int(b.hop) - 1, 0)
		if b.st == "come":
			var to := _spot(b)
			b.x = move_toward(float(b.x), to, 4.2)
			if b.x == to:
				b.st = "wait"
				b.t = 0
		elif b.st == "full" and b.t > 34:
			b.st = "go"
			b.t = 0
		elif b.st == "go":
			b.x += int(b.side) * 3.2
	s.bags = s.bags.filter(func(b): return absf(float(b.x) - 480.0) < 580.0)
	if s.t >= PLAY - 60 or s.t < s.next_bag:
		return
	var here: Array = s.bags.filter(func(b): return b.st in ["come", "wait"])
	var most: int = [1, 3, 4][_stage()]
	if s.players > 1 and _stage() == 0:
		most = 2
	if here.size() >= most:
		return
	var side: int = -int(s.last_side)
	if _stage() == 0 and s.players == 1:
		side = int(s.last_side) if rand_int(0, 2) > 0 else side
	var high: bool = _stage() > 0 and rand_int(0, 1) == 1
	for k in 4:                 # a free place, beginning with the chosen one
		var sd := side if k < 2 else -side
		var hi := high if k % 2 == 0 else not high
		if hi and _stage() == 0:
			continue
		if here.all(func(b): return b.side != sd or b.high != hi):
			s.last_side = sd
			_person(sd, hi)
			s.next_bag = s.t + 24
			return

# ---------------------------------------------------------------- one tick

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	for p in s.puffs:
		p.t += 1
	s.puffs = s.puffs.filter(func(p): return p.t < 40)
	s.shake = maxi(int(s.shake) - 1, 0)
	if s.hold > 0:
		s.hold -= 1
		return
	for i in s.players:
		_hero(i, inputs[i])
	_people()
	if s.t < PLAY or s.pot in ["open", "away"]:
		_pot()
	elif s.fair == 0:
		_last()
	_clouds()
	_hard()
	_finale()

func _hero(i: int, input: int) -> void:
	var h: Dictionary = s.heroes[i]
	if s.dove[i] > 0:
		s.dove[i] += 1
		if s.dove[i] > 200:
			s.dove[i] = 0
	if s.down[i] > 0:           # under the popcorn: first the feet, then the head
		s.down[i] += 1
		if s.down[i] == 60:
			play("coo")
		if s.down[i] > 92:
			s.down[i] = 0
			s.dove[i] = 1
			h.st = "idle"
			h.t = 0
			h.blink = 50
		return
	if s.fair > 0:
		if h.st == "cheer":
			h.t += 1
			return
		input = 0
		var to := 480.0 + (-160.0 if i == 0 else 160.0)
		if s.t < HUSH and absf(float(h.x) - to) > 4.0:
			input = Kit.RIGHT if h.x < to else Kit.LEFT
		elif h.st in ["idle", "walk"]:
			h.dir = 1 if i == 0 else -1
	Hero.step(h, input)
	# the cart is solid: one walks round it on the near side
	if absf(float(h.x) - CART.x) < 74.0 and h.y < 412.0:
		h.y = minf(float(h.y) + 5.0, 412.0)

func _go(state: String) -> void:
	s.pot = state
	s.pt = 0

func _pot() -> void:
	s.pt += 1
	var k := _stage()
	match s.pot:
		"rest":
			_blows(false)
			if s.pot == "rest" and s.pt >= s.rest:
				_go("warn")
				play("whistle")
		"warn":
			if s.pt % 8 == 1:
				play("tick")
			_blows(false)
			if s.pot == "warn" and s.pt >= WARN[k]:
				_go("open")
				play("jump")
		"open":
			_blows(true)
			if s.pot == "open" and s.pt >= WINDOW[k]:       # nobody struck: it bursts over the street
				s.lid_dir = 1 if rand_int(0, 1) == 1 else -1
				for d in [-1, 1]:
					s.bursts.append({"x": CART.x, "z": LID + 40.0, "x0": CART.x, "z0": LID + 40.0, "t": 0, "dir": d, "far": rand_float(110.0, 250.0), "high": false, "n": BURST / 2,
						"by": -1, "worth": 1, "sure": 0.0, "wild": true, "seed": rand_int(0, 9999)})
				play("burst")
				s.shake = 5
				_away()
		"away":
			if s.pt >= 34:
				s.rest = [rand_int(18, 34), rand_int(12, 24), rand_int(3, 8)][k]
				_go("rest")
				play("clank")
		"burnt":
			if s.pt >= 40:
				s.rest = 14
				_go("rest")

func _away() -> void:
	_go("away")
	for i in s.players:
		s.bow[i] = rand_int(-4, 4)

## A blow on the lid. All blows of this tick are seen first; the one nearest to the pot sends the burst.
func _blows(ripe: bool) -> void:
	var who := -1
	var how := ""
	var near := 999.0
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		if s.down[i] > 0 or s.fair > 0:
			continue
		var blow := Hero.touches(h, h, CART.x, CART.y, 34.0, LID - 6.0, LID + 52.0)
		var dist := absf(float(h.x) - CART.x) + (0.5 if i == s.t % 2 else 0.0)
		if blow != "" and dist < near:
			who = i
			how = blow
			near = dist
	if who < 0:
		return
	var h: Dictionary = s.heroes[who]
	if not ripe:
		s.hold = 2
		s.shake = 4
		play("slam")
		_go("burnt")
		s.pops.append({"x": CART.x - int(h.dir) * 26, "y": CART.y - LID - 14, "t": 0, "n": 0})
		return
	var window: int = WINDOW[_stage()]
	var off := absf(float(s.pt) - window * 0.5) / (window * 0.5)
	s.lid_dir = h.dir
	s.bursts.append({"x": CART.x, "z": LID + 30.0, "x0": CART.x, "z0": LID + 30.0, "t": 0, "dir": h.dir, "far": 0.0, "high": how != "kick", "n": BURST, "by": who, "worth": 1,
		"sure": 1.0 if off < 0.45 else 0.75 - 0.35 * off, "wild": false, "seed": rand_int(0, 9999)})
	s.hold = 4
	s.shake = 8
	play("burst")
	play("bang")
	s.pops.append({"x": CART.x, "y": CART.y - LID - 30, "t": 0, "n": 0})
	_away()

func _place(b: Dictionary, u: float) -> Vector2:          # x and height of a cloud on its way
	var to := 392.0 if b.high else 338.0
	var end := HIGH + 6.0 if b.high else LOW + 6.0
	if b.wild:
		to = b.far
		end = 0.0
	var x: float = lerpf(b.x0, 480.0 + int(b.dir) * to, u)
	return Vector2(x, lerpf(b.z0, end, u) + (92.0 if b.high else 66.0) * 4.0 * u * (1.0 - u))

func _clouds() -> void:
	for b in s.bursts:
		b.t += 1
		var at := _place(b, float(b.t) / FLY)
		b.x = at.x
		b.z = at.y
		if b.t > 6 and b.t < FLY - 3 and b.by >= 0 and s.fair == 0:       # the friend sends it back through the air
			for i in s.players:
				var h: Dictionary = s.heroes[i]
				if i == b.by or s.down[i] > 0 or h.dir == b.dir:
					continue
				var how := Hero.touches(h, b, b.x, h.y, 34.0, b.z - 50.0, b.z + 40.0)
				if how == "":
					continue
				b.by = i
				b.dir = h.dir
				b.high = how != "kick"
				b.x0 = b.x
				b.z0 = b.z
				b.t = 0
				b.worth = 2
				b.sure = 1.0
				s.hold = 4
				play("bang")
				play("ding")
				s.pops.append({"x": b.x, "y": h.y - float(b.z), "t": 0, "n": 0})
				break
	for b in s.bursts:
		if b.t >= FLY:
			_arrive(b)
	s.bursts = s.bursts.filter(func(b): return b.t < FLY)

func _arrive(b: Dictionary) -> void:
	var into := {}
	if not b.wild:
		for g in s.bags:
			if g.st == "wait" and g.side == b.dir and g.high == b.high:
				into = g
	var lost: int = b.n
	if not into.is_empty():
		var n := mini(int(round(float(b.n) * float(b.sure))), FULL - int(into.n))
		var at_once: bool = into.n == 0 and n >= FULL
		into.n += n
		into.hop = 10
		lost -= n
		var points: int = n * 10 * int(b.worth)
		if at_once:
			points *= 2
		if into.n >= FULL:
			into.st = "full"
			into.t = 0
			into.one = at_once
			points += 50
			play("yes")
		play("rustle")
		s.score[b.by] += points
		s.pops.append({"x": into.x, "y": 372.0 - (HIGH if b.high else LOW) - 34.0, "t": 0, "n": points})
	else:
		play("patter")
	if lost > 0:
		s.fallen += lost
		s.puffs.append({"x": b.x, "y": 384.0, "t": 0, "k": "corn", "n": mini(lost, 9), "seed": b.seed})

# ---------------------------------------------------------------- the hard corn

func _hard() -> void:
	if s.t >= s.next_corn and s.t < PLAY - 80 and s.pot in ["rest", "warn"]:
		var i := rand_int(0, int(s.players) - 1)
		if s.down[i] == 0:
			var h: Dictionary = s.heroes[i]
			var d := 1 if h.x >= CART.x else -1
			s.corns.append({"x": CART.x + d * 20, "y": h.y, "z": LID + 16.0, "vx": d * 1.6, "vz": 7.4, "t": 0, "st": "out", "to": i})
			play("ping")
		s.next_corn = s.t + rand_int(190, 270) - 40 * _stage()
	for c in s.corns:
		c.t += 1
		if c.st == "back":            # home into the pot
			c.x = lerpf(float(c.x), CART.x, 0.13)
			c.z = lerpf(float(c.z), LID + 30.0, 0.13) + 3.0
			if absf(float(c.x) - CART.x) < 14.0:
				c.st = "gone"
				play("clank")
			continue
		if c.st == "off":             # it bounces away over the street
			c.vz -= 0.5
			c.z += c.vz
			c.x += c.vx
			if c.z < 4.0:
				c.z = 4.0
				c.vz = absf(float(c.vz)) * 0.5
			if c.t > 60:
				c.st = "gone"
			continue
		# up slowly with its glow, hangs for a moment, then straight at the chest of the fighter
		var h: Dictionary = s.heroes[c.to]
		if c.t < 34:
			c.vz -= 0.23
			c.z += c.vz
			c.x += c.vx
			c.y = lerpf(float(c.y), float(h.y), 0.1)
			if c.t == 33:
				c.vx = clampf((float(h.x) - float(c.x)) / 24.0, -9.0, 9.0)
				c.vz = (112.0 - float(c.z)) / 24.0
				play("zip")
			continue
		c.x += c.vx
		c.z += c.vz
		for i in s.players:
			var g: Dictionary = s.heroes[i]
			if s.down[i] > 0 or absf(float(g.y) - float(c.y)) > Kit.LANE:
				continue
			if Hero.touches(g, c, c.x, c.y, 24.0, c.z - 34.0, c.z + 34.0) != "":
				c.st = "back"
				s.score[i] += 100
				s.hold = 4
				play("bang")
				s.pops.append({"x": c.x, "y": float(c.y) - float(c.z), "t": 0, "n": 100})
				break
			if absf(float(g.x) - float(c.x)) < 24.0 and c.z > float(g.z) - 10.0 and c.z < float(g.z) + 175.0:
				var got := Hero.hurt(g, 0, float(c.x) - signf(float(c.vx)) * 20.0)
				if got == "":
					continue
				c.st = "off"
				c.t = 0
				c.vx = -signf(float(c.vx)) * 3.0
				c.vz = 5.0
				if got == "guard":
					s.score[i] += 20
					play("tock")
				else:
					s.down[i] = 1
					s.dove[i] = 0
					g.z = 0.0
					s.fallen += 6
					s.hold = 4
					s.shake = 6
					play("flop")
				break
		if c.x < 10.0 or c.x > 950.0 or c.z < 2.0:
			c.st = "off"
			c.t = 30
			c.vz = 3.0
	s.corns = s.corns.filter(func(c): return c.st != "gone")

# ---------------------------------------------------------------- the end

func _last() -> void:
	s.fair = 1
	_go("swell")
	play("rumble")
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		if s.down[i] == 0 and h.st in ["punch", "kick", "hurt", "guard"]:
			h.st = "idle"
			h.t = 0

func _finale() -> void:
	if s.fair == 0:
		return
	s.pt += 1
	if s.fair == 1 and s.t >= HUSH:
		s.fair = 2
	if s.fair == 2 and s.t >= OPEN:
		s.fair = 3
		s.shake = 10
		play("pop")
	if s.fair == 3 and s.t >= BITE:
		s.fair = 4
		play("crunch")
		play("cheer")
		for i in s.players:
			if s.down[i] == 0:
				Hero.cheer(s.heroes[i])

func finished() -> bool:
	return s.t >= END

# ---------------------------------------------------------------- the simple player

func bot(p: int) -> int:
	if s.down[p] > 0 or s.fair > 0:
		return 0
	var h: Dictionary = s.heroes[p]
	for c in s.corns:            # the hard corn: guard, or a kick now and then
		if c.st == "out" and c.to == p and c.t > 26:
			var gap := absf(float(c.x) - float(h.x))
			if int(c.y) % 3 == 0 and c.t < 60:
				return 0          # not seen in time
			if gap < 150.0:
				return Kit.GUARD
	for b in s.bursts:           # now and then the friend's burst comes near enough to send it back
		if b.by == 1 - p and b.dir != h.dir and b.t < 8 and int(b.seed) % 3 == 0 and h.st == "idle":
			return Kit.PUNCH if int(b.seed) % 2 == 0 else Kit.KICK
	# with a friend each one keeps his side and serves the bags across the cart
	var dir := 1 if p == 0 else -1
	var want := {}
	for b in s.bags:
		if b.st in ["wait", "come"] and (want.is_empty() or (b.st == "wait" and int(b.n) >= int(want.n)) and b.t > 0):
			if s.players > 1 and b.side != dir:
				continue
			if not want.is_empty() and want.st == "wait" and want.side == h.dir and b.side != h.dir:
				continue
			want = b
	if want.is_empty():
		return 0
	var side: int = want.side
	var dx: float = CART.x - side * 96.0 - h.x
	var dy: float = 418.0 - h.y
	var out := 0
	if absf(dx) > 7.0:
		out |= Kit.RIGHT if dx > 0.0 else Kit.LEFT
	if absf(dy) > 5.0:
		out |= Kit.DOWN if dy > 0.0 else Kit.UP
	if out != 0:
		return out
	if h.dir != side:
		return Kit.RIGHT if side > 0 else Kit.LEFT
	if h.st != "idle" or not s.pot in ["warn", "open"]:
		return 0
	if s.players > 1 and _other_is_better(p, want):
		return 0
	var k := _stage()
	var left: int = (WARN[k] - int(s.pt) if s.pot == "warn" else -int(s.pt)) + WINDOW[k] / 2
	var need := 6 if want.high else 11
	if left <= need + int(s.bow[p]):
		return Kit.PUNCH if want.high else Kit.KICK
	return 0

## Two players do not strike the same burst: the one with the fuller bag goes first.
func _other_is_better(p: int, mine: Dictionary) -> bool:
	for b in s.bags:
		if b.st == "wait" and b.side != mine.side and (int(b.n) > int(mine.n) or (int(b.n) == int(mine.n) and (int(s.bursts.size()) + s.score[0] / 10) % 2 != p)):
			return true
	return false

# ---------------------------------------------------------------- drawing

func _swelling() -> float:
	if s.fair == 0:
		return 0.0
	return Kit.ease_io(Kit.span(s.t, PLAY, HUSH - 10)) * (1.0 - 0.5 * Kit.ease_out(Kit.span(s.t, OPEN, OPEN + 14)))

func draw(c: CanvasItem) -> void:
	var level := clampf(float(s.fallen) / 170.0, 0.0, 1.0)
	_drift(c, level)
	if s.fair == 4:
		var u: float = s.t - BITE
		for k in 6:
			var fall := fposmod(u * (1.6 + 0.4 * Kit.noise(k)) + 90.0 * k, 420.0)
			Kit.Art.put(c, "party", "confetti", Vector2(90 + 156 * k + 12 * sin(u * 0.05 + k), fall), Color(1, 1, 1, Kit.span(u, 0, 14)))
	var order := []
	for b in s.bags:
		order.append([374.0 if b.high else 380.0, 0, b])
	order.append([CART.y, 1, {}])
	for i in s.players:
		order.append([s.heroes[i].y, 2, i])
	for k in s.corns:
		order.append([float(k.y) + 0.5, 3, k])
	for i in mini(int(float(s.fallen) * 0.5), 96):       # the popcorn that lies about, everywhere on the street
		var at := Vector2(20 + 920 * Kit.noise(i * 7 + 3), 362 + 134 * Kit.noise(i * 7 + 4))
		order.append([at.y, 4, [at, i]])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for one in order:
		match one[1]:
			0: _draw_person(c, one[2])
			1: _cart(c)
			2: _fighter(c, one[2])
			3: _corn(c, one[2])
			4:
				var at: Vector2 = one[2][0]
				for h in s.heroes:        # feet push it aside
					var gap := at.x - float(h.x)
					if absf(gap) < 30.0 and absf(at.y - float(h.y)) < 14.0:
						at.x += (30.0 - absf(gap)) * (1.0 if gap >= 0.0 else -1.0)
				_popcorn(c, at, 6.0 + 2.5 * (at.y - 356.0) / 130.0, 6.0 * Kit.noise(one[2][1]), one[2][1])
	for b in s.bursts:
		_cloud(c, b)
	for p in s.puffs:
		_puff(c, p)
	if s.fair >= 3:
		_giant(c)
		for i in s.players:       # they stand in front of it
			_fighter(c, i)
	_near(c, level)
	for p in s.pops:
		if p.n == 0 or p.t < 18:
			Kit.burst(c, Vector2(p.x, p.y), p.t, 34.0 if p.n == 0 else 46.0, GOLD, int(p.x))
		if p.n > 0:
			var up := Kit.ease_out(Kit.span(p.t, 0, 14))
			Kit.text(c, str(p.n), Vector2(p.x, float(p.y) - 12 - 34 * up), 22 if p.n < 250 else 34, Color(1, 1, 1, 1.0 - Kit.span(p.t, 36, 50)) if p.n < 250 else Color(GOLD, 1.0 - Kit.span(p.t, 36, 50)))

## One popcorn: soft lumps of different size, a brown spot where the shell was, a shade below.
## `base` is the transform to go back to, for popcorn that is drawn inside something turned.
func _popcorn(c: CanvasItem, at: Vector2, r: float, turn: float, n: int, alpha := 1.0, base := Transform2D.IDENTITY) -> void:
	var form := FORMS[n % 3]
	c.draw_set_transform_matrix(base * Transform2D(turn, Vector2(r, r), 0.0, at))
	c.draw_colored_polygon(form, Color(CREAM if n % 5 != 0 else BUTTER.lightened(0.35), alpha))
	c.draw_line(Vector2(-0.45, 0.55), Vector2(0.5, 0.5), Color(0.89, 0.72, 0.44, 0.75 * alpha), 0.36)
	c.draw_polyline(form, Color(0.29, 0.16, 0.14, alpha), 1.7 / r if r < 14.0 else 3.0 / r)
	c.draw_line(Vector2(0.1, -0.2), Vector2(0.42, -0.04), Color(0.55, 0.3, 0.12, alpha), 0.26)
	c.draw_set_transform_matrix(base)

## The heap along the kerb behind everybody: it grows up to the knees.
func _heap_top(x: float, level: float) -> float:
	return level * (30.0 + 13.0 * sin(x * 0.017 + 1.0) + 8.0 * sin(x * 0.047) + 12.0 * Kit.span(absf(x - 480.0), 120, 460))

func _drift(c: CanvasItem, level: float) -> void:
	if level < 0.04:
		return
	var pts := PackedVector2Array([Vector2(-4, 366)])
	for k in 33:
		var x := k * 30.0
		pts.append(Vector2(x, 362 - _heap_top(x, level)))
	pts.append(Vector2(964, 366))
	c.draw_colored_polygon(pts, Color("dcb678"))
	for row in 3:                     # loose on top, thrown together, never a row of stones
		for k in 40:
			var n := k + row * 60
			var x := (k + 0.9 * Kit.noise(n)) * 24.6
			var top := _heap_top(x, level)
			_popcorn(c, Vector2(x, 364 - top * (1.02 - 0.42 * row) + 7.0 * (Kit.noise(n + 7) - 0.5)), 8.0 + 4.5 * Kit.noise(n + 3), 6.0 * Kit.noise(n + 5), n)

## A low bank at the very bottom of the screen, below the feet of everybody.
func _near(c: CanvasItem, level: float) -> void:
	var up := Kit.span(level, 0.25, 1.0) * 26.0
	if up < 2.0:
		return
	for k in 44:
		var x := k * 22.4 + 8.0 * Kit.noise(k + 300)
		_popcorn(c, Vector2(x, 549 - up * (0.7 + 0.4 * sin(x * 0.02) * sin(x * 0.02))), 12.0 + 3.0 * Kit.noise(k + 310), 6.0 * Kit.noise(k + 320), k + 11)

func _cloud(c: CanvasItem, b: Dictionary) -> void:
	var u := float(b.t) / FLY
	var close := 1.0 - 0.75 * Kit.ease_in(u) if not b.wild else 1.0
	for k in int(b.n):
		var n: int = int(b.seed) + k * 13
		var late := clampf(u - 0.1 * Kit.noise(n), 0.0, 1.0)       # some arrive after the others
		var at := _place(b, late)
		var wide := (16.0 + 44.0 * Kit.swell(u * 0.9 + 0.1)) * close
		if b.wild:
			at = Vector2(480 + int(b.dir) * float(b.far) * u * (0.35 + 1.1 * Kit.noise(n + 3)), at.y)
			wide = 30.0 * u
		var off := Vector2(Kit.noise(n + 1) - 0.5, Kit.noise(n + 2) - 0.5) * 2.0 * wide
		var y := 392.0 - at.y
		_popcorn(c, Vector2(at.x, y) + off, 7.0 + 3.0 * Kit.noise(n + 5), b.t * 0.2 * (1.0 if k % 2 == 0 else -1.0) + k, k)
	if b.worth > 1:                  # sent back through the air: it shines
		for k in 4:
			var a: float = b.t * 0.3 + k * TAU / 4
			var mid := Vector2(b.x, 392.0 - float(b.z))
			c.draw_line(mid + Vector2(cos(a), sin(a)) * 34, mid + Vector2(cos(a), sin(a)) * 50, GOLD, 4.0)

func _puff(c: CanvasItem, p: Dictionary) -> void:
	for k in int(p.n):               # what missed the bag bounces on the stone
		var n: int = int(p.seed) + k * 17
		var u := Kit.span(p.t, 0, 22 + 14 * Kit.noise(n))
		var x: float = p.x + (Kit.noise(n + 1) - 0.5) * 130.0 * Kit.ease_out(u)
		var z := (18.0 + 24.0 * Kit.noise(n + 2)) * absf(sin(u * PI * 2.0)) * (1.0 - u)
		_popcorn(c, Vector2(x, float(p.y) + 20.0 * Kit.noise(n + 3) - z), 8.0, k + u * 3.0, n, 1.0 - Kit.span(p.t, 32, 40))

func _cart(c: CanvasItem) -> void:
	var jolt := Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * float(s.shake) * 0.5
	var boil := 0.0
	if s.pot == "warn":
		boil = Kit.span(s.pt, 0, WARN[_stage()])
	elif s.pot == "open":
		boil = 1.0
	elif s.pot in ["away", "burnt"]:              # it cools down again, not in one frame
		boil = 0.9 * (1.0 - Kit.span(s.pt, 0, 26))
	var swell := _swelling()
	if s.fair == 2:
		boil = 0.0
	elif s.fair == 1:
		boil = swell
	jolt += Vector2(sin(s.t * 1.9), 0) * boil * 1.6
	Kit.shadow(c, CART + Vector2(0, 2), 190, 0)
	var o := CART + jolt
	# the posts and the striped roof with its lights
	for x in [-66.0, 66.0]:
		Kit.limb(c, o + Vector2(x, -76), o + Vector2(x, -232), 3.5, 3.5, GOLD, 2.5)
	for k in 8:
		var x0 := -88.0 + 22.0 * k
		var col := RED if k % 2 == 0 else Color("fff1dc")
		var sag := 5.0 * sin(s.t * 0.05 + k * 0.7) * (0.3 + boil)
		c.draw_colored_polygon(PackedVector2Array([o + Vector2(x0 * 0.72, -266), o + Vector2((x0 + 22) * 0.72, -266), o + Vector2(x0 + 22, -232), o + Vector2(x0, -232)]), col)
		c.draw_colored_polygon(PackedVector2Array([o + Vector2(x0, -233), o + Vector2(x0 + 22, -233), o + Vector2(x0 + 20, -219 + sag), o + Vector2(x0 + 11, -214 + sag), o + Vector2(x0 + 2, -219 + sag)]), col.darkened(0.14))
	c.draw_polyline(PackedVector2Array([o + Vector2(-88, -232), o + Vector2(-63, -266), o + Vector2(63, -266), o + Vector2(88, -232), o + Vector2(-88, -232)]), Kit.INK, 3)
	_popcorn(c, o + Vector2(0, -278), 17.0, 0.3, 3)          # the sign of the trade
	# the box: red wood, gold edge, a little fire behind a grate
	Kit.box(c, Rect2(o + Vector2(-78, -80), Vector2(156, 54)), RED, 3)
	c.draw_rect(Rect2(o + Vector2(-78, -40), Vector2(156, 14)), RED.darkened(0.3))
	c.draw_rect(Rect2(o + Vector2(-78, -80), Vector2(156, 7)), GOLD)
	c.draw_rect(Rect2(o + Vector2(-70, -68), Vector2(38, 24)), RED.darkened(0.2))
	c.draw_rect(Rect2(o + Vector2(32, -68), Vector2(38, 24)), RED.darkened(0.2))
	for sd in [-51.0, 51.0]:
		var d := PackedVector2Array([o + Vector2(sd, -66), o + Vector2(sd + 10, -56), o + Vector2(sd, -46), o + Vector2(sd - 10, -56)])
		c.draw_colored_polygon(d, GOLD)
	Kit.box(c, Rect2(o + Vector2(-24, -70), Vector2(48, 30)), Color("2b1420"), 2.5)
	for k in 5:
		var tall := (12.0 + 9.0 * boil + 14.0 * swell) * (0.6 + 0.4 * absf(sin(s.t * 0.21 + k * 1.9)))
		var fx := -18.0 + 9.0 * k
		c.draw_colored_polygon(PackedVector2Array([o + Vector2(fx - 5, -41), o + Vector2(fx + 5, -41), o + Vector2(fx + 2 * sin(s.t * 0.3 + k), -41 - tall)]), Color("ff8a2a") if k % 2 == 0 else GOLD)
	for k in 4:
		c.draw_line(o + Vector2(-15 + 10 * k, -69), o + Vector2(-15 + 10 * k, -41), Kit.INK, 2)
	Kit.limb(c, o + Vector2(78, -70), o + Vector2(108, -84), 4, 4, Color("8c5a36"), 2.5)
	for sd in [-50.0, 50.0]:
		Kit.Art.put(c, "party", "wheel", CART + Vector2(sd, 2), Color.WHITE, 0.74)
	_kettle(c, o, boil, swell)

func _kettle(c: CanvasItem, o: Vector2, boil: float, swell: float) -> void:
	var base := o + Vector2(0, -80)
	var wide := 40.0 * (1.0 + 0.04 * boil * sin(s.t * 0.9)) + 26.0 * swell
	var tall := 38.0 + 22.0 * swell
	var hot := Color("b9c0cf").lerp(Color("ff7a3a"), 0.55 * boil + 0.25 * swell)
	if s.fair < 3:
		var pts := PackedVector2Array()
		for k in 13:                 # a round copper belly
			var a := PI * k / 12.0
			pts.append(base + Vector2(cos(a) * wide * (0.86 + 0.2 * sin(a)), -tall * (0.5 - 0.5 * cos(a * 2.0) * 0.0) + sin(a) * tall * 0.5))
		pts[0] = base + Vector2(wide, -tall)
		pts[12] = base + Vector2(-wide, -tall)
		Kit.shape(c, pts, hot, 3)
		c.draw_line(base + Vector2(-wide * 0.7, -tall * 0.75), base + Vector2(-wide * 0.55, -tall * 0.25), hot.lightened(0.45), 5)
		c.draw_line(base + Vector2(wide * 0.75, -tall * 0.7), base + Vector2(wide * 0.5, -tall * 0.1), hot.darkened(0.25), 6)
		for sd in [-1.0, 1.0]:
			c.draw_arc(base + Vector2(sd * (wide + 3), -tall * 0.62), 8, -PI * 0.5 if sd > 0 else PI * 0.5, PI * 0.5 if sd > 0 else PI * 1.5, 8, Kit.INK, 6)
			c.draw_arc(base + Vector2(sd * (wide + 3), -tall * 0.62), 8, -PI * 0.5 if sd > 0 else PI * 0.5, PI * 0.5 if sd > 0 else PI * 1.5, 8, GOLD, 3)
	var rim := base + Vector2(0, -tall)
	# popcorn pushing up under the lid
	var peep := 0.0
	if s.pot == "open":
		peep = Kit.ease_out(Kit.span(s.pt, 0, 6))
	elif s.pot == "warn":
		peep = 0.25 * boil
	for k in 7:
		if peep > 0.05:
			_popcorn(c, rim + Vector2(-30 + 10 * k, 4 - peep * (16.0 + 14.0 * Kit.swell((k + 0.5) / 7.0)) + 2.0 * sin(s.t * 0.8 + k * 2)), 10.0, k + s.t * 0.05, k + 4)
	# the lid
	var at := rim
	var turn := 0.0
	var pt: float = s.pt
	match s.pot:
		"warn":
			at.y -= 2.0 + 9.0 * boil * boil + 3.5 * boil * absf(sin(pt * (0.5 + 0.4 * boil)))
			turn = 0.13 * boil * sin(pt * (0.7 + 0.5 * boil))
		"open":
			var u := pt / WINDOW[_stage()]
			at.y -= 14.0 + 44.0 * Kit.ease_out(minf(u * 2.6, 1.0)) - 10.0 * Kit.ease_in(u)
			turn = 0.18 * sin(pt * 0.5)
		"away":                       # it goes up spinning and comes down again on its pot
			var u := pt / 34.0
			at += Vector2(int(s.lid_dir) * 46.0 * sin(u * PI), -50.0 * (1.0 - u) - 130.0 * 4.0 * u * (1.0 - u))
			turn = int(s.lid_dir) * TAU * 2.0 * Kit.ease_io(u)
		"burnt":
			at.y += 3.0 * (1.0 - Kit.span(pt, 0, 8))
		"swell":
			at.y -= 6.0 * swell * absf(sin(s.t * 0.9)) if s.fair == 1 else 0.0
			turn = 0.08 * swell * sin(s.t * 1.1) if s.fair == 1 else 0.0
			if s.fair == 2:            # the lid slides off in the silence
				var u := Kit.ease_in(Kit.span(s.t, HUSH + 26, OPEN))
				at += Vector2(70.0 * u, 16.0 * u)
				turn = 0.7 * u
	if s.fair < 3:
		_lid(c, at, turn, wide)
	if s.pot in ["warn", "open"] or s.fair == 1:         # steam from under it, stronger and stronger
		for k in 6:
			var age := fposmod(s.t * (0.7 + boil) + k * 7.0, 28.0) / 28.0
			var sd := 1.0 if k % 2 == 0 else -1.0
			c.draw_circle(rim + Vector2(sd * (wide + 6 + 46 * age * (0.4 + boil)), -4 - 26 * age), 3.0 + 9.0 * age, Color(1, 1, 1, 0.6 * boil * (1.0 - age)))
	if s.pot == "open" and s.fair == 0:                                      # now!
		var u := pt / WINDOW[_stage()]
		c.draw_arc(at + Vector2(0, 14), 58.0 - 16.0 * u, 0, TAU, 28, Color(GOLD, 0.95), 5.0)
		for k in 8:
			var a := TAU * k / 8.0 + 0.2
			c.draw_line(at + Vector2(0, 14) + Vector2(cos(a), sin(a)) * 66, at + Vector2(0, 14) + Vector2(cos(a), sin(a)) * 80, Color(1, 1, 0.8, 0.9), 4.0)
	if s.pot == "burnt":
		for k in 6:
			var u := Kit.span(pt, k * 2, 26 + k * 2)
			c.draw_circle(rim + Vector2((k - 2.5) * 13, -10 - 60 * u), 6.0 + 10.0 * u, Color(0.16, 0.12, 0.16, 0.65 * (1.0 - u)))

func _lid(c: CanvasItem, at: Vector2, turn: float, wide: float) -> void:
	c.draw_set_transform(at, turn, Vector2(wide / 40.0, 1.0))
	var dome := PackedVector2Array()
	for k in 11:
		var a := PI + PI * k / 10.0
		dome.append(Vector2(cos(a) * 41, sin(a) * 20))
	Kit.shape(c, dome, Color("e2e6ee"), 3)
	c.draw_polyline(PackedVector2Array([Vector2(-30, -8), Vector2(-20, -13), Vector2(-6, -16)]), Color.WHITE, 4)
	Kit.box(c, Rect2(-44, -3, 88, 7), Color("c3c9d6"), 2.5)
	Kit.disc(c, Vector2(0, -24), 6, RED, 2.5)
	c.draw_set_transform(Vector2.ZERO)

func _draw_person(c: CanvasItem, b: Dictionary) -> void:
	var side: int = b.side
	var n: int = b.look
	var high: bool = b.high
	var walk: bool = b.st in ["come", "go"]
	var sway: float = sin(s.t * 0.24 + n) if walk else 0.0
	var hop := Kit.swell(float(b.hop) / 10.0) * 7.0
	if b.st == "full":
		hop = absf(sin(float(b.t) * 0.28)) * 13.0
	var size := 1.0 if high else 0.66
	var y := 374.0 if high else 380.0
	var foot := Vector2(b.x, y)
	Kit.shadow(c, foot, 70.0 * size, hop)
	var face := -side if b.st != "go" else side           # they look at the cart
	var base := Transform2D(0.0, Vector2(size * face, size), 0.0, foot - Vector2(0, hop))
	c.draw_set_transform_matrix(base)
	var skin: Color = SKINS[n % SKINS.size()]
	var shirt: Color = SHIRTS[(n / 7) % SHIRTS.size()]
	var legs := Color("39446b") if n % 3 > 0 else Color("7a5238")
	for q in [-1.0, 1.0]:
		var step: float = sway * q
		Kit.limb(c, Vector2(q * 9, -72), Vector2(q * 10 + step * 13, -6 - maxf(step, 0.0) * 7), 10, 7, legs.darkened(0.15 if q < 0 else 0.0), 2.5)
		Kit.limb(c, Vector2(q * 10 + step * 13, -5 - maxf(step, 0.0) * 7), Vector2(q * 10 + step * 13 + 10, -4 - maxf(step, 0.0) * 7), 6, 5, Color("f2f2f2") if n % 2 == 0 else Color("a5522c"), 2.5)
	var lean: float = 3.0 * sin(s.t * 0.05 + n)
	Kit.limb(c, Vector2(0, -78), Vector2(lean, -122), 19, 22, shirt, 2.5)
	if n % 2 == 0:
		for k in 3:
			c.draw_line(Vector2(-18, -86 - 14 * k), Vector2(18 + lean, -86 - 14 * k), shirt.darkened(0.28), 4)
	var head := Vector2(lean + 3, -158)
	var hair := Color("241813") if n % 4 > 0 else Color("7a4a26")
	Kit.disc(c, head + Vector2(-4, -4), 20, hair, 2.5)
	if n % 3 == 1:                    # a full round head of hair
		for k in 6:
			c.draw_circle(head + Vector2(-4, -4) + Vector2(cos(k * 1.05), sin(k * 1.05)) * 15, 11, hair)
	Kit.disc(c, head, 17, skin, 2.0)
	c.draw_circle(head + Vector2(7, -3), 2.4, Kit.INK)
	c.draw_circle(head + Vector2(-4, -3), 2.4, Kit.INK)
	if b.st in ["full", "go"] or b.hop > 0:
		c.draw_colored_polygon(PackedVector2Array([head + Vector2(-5, 4), head + Vector2(9, 4), head + Vector2(6, 11), head + Vector2(-1, 11)]), Color("6a1420"))
		c.draw_line(head + Vector2(-4, 5), head + Vector2(8, 5), Color.WHITE, 2.5)
	else:
		c.draw_arc(head + Vector2(2, 5), 4, 0.2, PI - 0.2, 6, Kit.INK, 2)
	if n % 5 == 0:
		c.draw_colored_polygon(PackedVector2Array([head + Vector2(-19, -8), head + Vector2(-13, -22), head + Vector2(8, -23), head + Vector2(18, -9), head + Vector2(29, -6), head + Vector2(18, -4)]), RED if n % 2 == 1 else GOLD)
	# the bag: held up with both hands, at the height of its mouth
	var mouth := (HIGH / size if high else LOW / size) - (y - 392.0) / size * -1.0
	var deep := 46.0 if high else 56.0
	var bag := Vector2((36.0 if high else 28.0), -mouth)
	if b.st == "go":
		bag = Vector2(26, -104)
	if b.st == "come":
		bag.y = lerpf(-104.0, bag.y, Kit.span(absf(float(b.x) - _spot(b)), 90, 0))
	for q in [0.0, 1.0]:
		var hand := bag + Vector2(-14 + 28 * q, deep * 0.7)
		var shoulder := Vector2(-10 + 22 * q + lean, -128)
		var elbow := Kit.joint(shoulder, hand, 34, 34, 1.0 if high or q == 0.0 else -1.0)
		Kit.limb(c, shoulder, elbow, 8, 7, shirt.darkened(0.12), 2.5)
		Kit.limb(c, elbow, hand, 7, 6, skin, 2.5)
	_bag(c, bag, deep, int(b.n), b.st in ["full", "go"], n, bool(b.one), base)
	c.draw_set_transform(Vector2.ZERO)

func _bag(c: CanvasItem, at: Vector2, deep: float, n: int, shut: bool, grain: int, one: bool, base: Transform2D) -> void:
	var w := 25.0
	var u := float(n) / FULL
	if not shut:                       # the dark inside, then what is in it
		c.draw_colored_polygon(PackedVector2Array([at + Vector2(-w, 0), at + Vector2(-w + 6, -7), at + Vector2(w - 6, -7), at + Vector2(w, 0), at + Vector2(w - 3, 12), at + Vector2(-w + 3, 12)]), Color("5a2a2a"))
		for k in int(u * 9.0 + 0.5):
			_popcorn(c, at + Vector2(-16 + 11 * (k % 4), 12 - 16 * u - 6 * (k / 4)), 9.0, k * 1.3, k + grain, 1.0, base)
	var col := Color("fff4e2")
	var paper := PackedVector2Array([at + Vector2(-w, 1)])
	for k in 5:                        # the cut edge
		paper.append(at + Vector2(-w + (k * 2 + 1) * w / 5.0, 7))
		paper.append(at + Vector2(-w + (k * 2 + 2) * w / 5.0, 1))
	paper.append(at + Vector2(w - 5, deep))
	paper.append(at + Vector2(-w + 5, deep))
	c.draw_colored_polygon(paper, col)
	for k in 3:
		var x := -w + 6 + 16.0 * k
		c.draw_colored_polygon(PackedVector2Array([at + Vector2(x, 6), at + Vector2(x + 7, 6), at + Vector2(x * 0.82 + 6, deep - 1), at + Vector2(x * 0.82, deep - 1)]), RED)
	c.draw_colored_polygon(PackedVector2Array([at + Vector2(w - 8, 6), at + Vector2(w - 1, 3), at + Vector2(w - 5, deep), at + Vector2(w - 11, deep)]), Color(0.3, 0.1, 0.2, 0.22))
	paper.append(paper[0])
	c.draw_polyline(paper, Kit.INK, 2.5)
	if shut:                           # folded over, with a clip
		Kit.box(c, Rect2(at + Vector2(-w + 1, -5), Vector2(w * 2 - 2, 11)), GOLD if one else col, 2.5)

func _corn(c: CanvasItem, k: Dictionary) -> void:
	var at := Vector2(k.x, float(k.y) - float(k.z))
	Kit.shadow(c, Vector2(k.x, k.y), 26, k.z)
	if k.st == "out":                  # its red glow: this one is not popcorn
		var beat := 0.5 + 0.5 * sin(float(k.t) * 0.5)
		c.draw_circle(at, 24 + 6 * beat, Color(1.0, 0.25, 0.1, 0.35))
		c.draw_arc(at, 24 + 6 * beat, 0, TAU, 20, Color(1.0, 0.35, 0.15, 0.9), 3)
		if k.t > 34:
			for j in 3:
				c.draw_line(at - Vector2(k.vx, -float(k.vz)) * (2.5 + j) + Vector2(0, j * 6 - 6), at - Vector2(k.vx, -float(k.vz)) * (5.0 + j) + Vector2(0, j * 6 - 6), Color(1, 0.6, 0.3, 0.7), 3)
	c.draw_set_transform(at, float(k.t) * 0.4, Vector2.ONE)
	var drop := PackedVector2Array([Vector2(0, -13), Vector2(8, -5), Vector2(10, 5), Vector2(4, 12), Vector2(-4, 12), Vector2(-10, 5), Vector2(-8, -5)])
	Kit.shape(c, drop, Color("6b3a14"), 3)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-3, 12), Vector2(3, 12), Vector2(2, 5), Vector2(-2, 5)]), Color("e8c88a"))
	c.draw_line(Vector2(-4, -5), Vector2(-6, 3), Color("d08a3c"), 3)
	c.draw_set_transform(Vector2.ZERO)

func _fighter(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var d: int = s.down[i]
	var foot := Vector2(h.x, h.y)
	if d > 0:
		_buried(c, i, foot, d)
		return
	var ears: bool = s.fair in [1, 2] and s.t > PLAY + 40 and h.st in ["idle", "walk"]
	if ears:
		var g: Dictionary = h.duplicate()
		g.st = "guard"
		Hero.draw(c, g, s.t)
		var head := foot + Vector2(int(h.dir) * 3, -152)
		var skin := Color("d9a074")
		for q in [-1.0, 1.0]:            # both hands on the ears, elbows out
			var hand := head + Vector2(q * 17, 2)
			var elbow := head + Vector2(q * 44, 20 + 2 * sin(s.t * 0.3))
			Kit.limb(c, foot + Vector2(q * 13, -126), elbow, 9, 8, skin)
			Kit.limb(c, elbow, hand, 8, 7, skin)
			Kit.disc(c, hand, 10, Hero.TRIM[i])
		return
	Hero.draw(c, h, s.t)
	if s.dove[i] > 0 and h.st != "hurt":
		var bob := absf(sin(float(h.t) * 0.24)) * 4.0 if h.st == "walk" else 0.0
		_on_head(c, foot + Vector2(int(h.dir) * (9 if h.st != "punch" else 18), -176 - float(h.z) - bob), i, int(s.dove[i]) + 40)

func _buried(c: CanvasItem, i: int, foot: Vector2, d: int) -> void:
	var gone := Kit.ease_out(Kit.span(d, 0, 12))
	var back := Kit.ease_io(Kit.span(d, 50, 66))
	if d < 8:                             # over he goes
		var g: Dictionary = s.heroes[i].duplicate()
		g.st = "down"
		g.t = d * 2
		g.blink = 0
		Hero.draw(c, g, s.t)
	Kit.shadow(c, foot, 130, 0)
	if back > 0.05:                       # the head comes up with popcorn on it
		var head := foot + Vector2(0, -20 - 26 * back)
		Kit.limb(c, foot + Vector2(0, -22), head + Vector2(0, 16), 19, 17, Hero.CLOTH[i])
		Kit.disc(c, head, 17, Color("d9a074"))
		c.draw_line(head + Vector2(-17, -6), head + Vector2(17, -6), Hero.TRIM[i], 7)
		var shut := d % 34 < 5
		for q in [-6.0, 6.0]:
			if shut:
				c.draw_line(head + Vector2(q - 3, 2), head + Vector2(q + 3, 2), Kit.INK, 2)
			else:
				c.draw_circle(head + Vector2(q, 2), 2.8, Kit.INK)
		_on_head(c, head + Vector2(0, -14), i, d - 50)
	elif d >= 6:                          # two feet, and nothing else
		for q in [-1.0, 1.0]:
			var kick: float = 6.0 * sin(d * 0.55 + q) * (1.0 - Kit.span(d, 26, 44))
			var top: Vector2 = foot + Vector2(q * 13 + kick, -46 * gone + 60 * back)
			Kit.limb(c, foot + Vector2(q * 10, -2), top, 11, 8, Hero.CLOTH[i].darkened(0.35))
			Kit.limb(c, top, top + Vector2(q * 13, -4), 8, 6, Hero.TRIM[i])
	var splash := Kit.span(d, 2, 24)
	for k in 26:
		var a := TAU * k / 26.0
		var at := foot + Vector2(cos(a) * (28 + 40 * Kit.noise(k + 5)), sin(a) * 9 + 3 - 16.0 * (1.0 - absf(cos(a))) * gone)
		if splash < 1.0:
			at += Vector2(cos(a) * 34.0, -70.0 * Kit.noise(k + 9)) * Kit.swell(splash)
		_popcorn(c, at, 9.0 + 3.0 * Kit.noise(k), a * 3.0, k)

func _on_head(c: CanvasItem, at: Vector2, i: int, age: int) -> void:
	for k in 5:
		_popcorn(c, at + Vector2(-14 + 7 * k, 1 - 6 * Kit.swell((k + 0.5) / 5.0)), 7.5, k * 2.1 + i, k + 2)
	var come := Kit.ease_out(Kit.span(age, 4, 26))
	var leave := Kit.ease_in(Kit.span(age, 196, 236))
	var bird := at + Vector2(90.0 * (1.0 - come) - 220.0 * leave, -14 - 100.0 * (1.0 - come) - 190.0 * leave)
	_dove(c, bird, come < 1.0 or leave > 0.0, age)

func _dove(c: CanvasItem, at: Vector2, fly: bool, age: int) -> void:
	var peck := 0.0 if fly else Kit.swell(Kit.span(age % 26, 0, 12))
	var grey := Color("aeb6cc")
	c.draw_line(at + Vector2(-2, 4), at + Vector2(-3, 11), Color("e0525a"), 2.5)
	c.draw_line(at + Vector2(3, 4), at + Vector2(3, 11), Color("e0525a"), 2.5)
	Kit.shape(c, PackedVector2Array([at + Vector2(10, -5), at + Vector2(27, 0), at + Vector2(25, 6), at + Vector2(6, 6)]), grey.darkened(0.25), 2)
	var body := PackedVector2Array()
	for k in 12:
		var a := TAU * k / 12.0
		body.append(at + Vector2(cos(a) * 14, sin(a) * 9 - 2))
	Kit.shape(c, body, grey, 2.5)
	var head := at + Vector2(-13 - 5 * peck, -13 + 17 * peck)
	Kit.limb(c, at + Vector2(-8, -5), head, 6, 6, grey.lerp(Color("5fa08a"), 0.35), 2.5)
	c.draw_colored_polygon(PackedVector2Array([head + Vector2(-5, -1), head + Vector2(-12, 2 + 3 * peck), head + Vector2(-5, 4)]), Color("f0a040"))
	c.draw_circle(head + Vector2(-2, -1), 1.9, Color("ff5a2a"))
	c.draw_circle(head + Vector2(-2, -1), 0.9, Kit.INK)
	if fly:
		var flap := sin(age * 0.9) * 20.0
		Kit.shape(c, PackedVector2Array([at + Vector2(-5, -5), at + Vector2(7, -5), at + Vector2(16, -12 - flap)]), grey.lightened(0.15), 2)
	else:
		c.draw_polyline(PackedVector2Array([at + Vector2(-5, -5), at + Vector2(4, 1), at + Vector2(15, 0)]), grey.darkened(0.35), 2.5)

## The last popcorn: as large as the cart, it opens lump after lump, and then somebody bites.
func _giant(c: CanvasItem) -> void:
	var t: float = s.t - OPEN
	var o := CART + Vector2(0, -150)
	var lumps := [Vector3(0, 30, 62), Vector3(-66, 34, 52), Vector3(66, 30, 54), Vector3(-46, -34, 56), Vector3(44, -40, 58), Vector3(0, -78, 50), Vector3(-2, -8, 60)]
	var grown: Array[Vector3] = []
	for k in lumps.size():
		var u := Kit.span(t, k * 9, k * 9 + 30)
		var g := Kit.overshoot(u) if u > 0.0 else 0.0
		var breath := 1.0 + 0.015 * sin(t * 0.13 + k)
		var l: Vector3 = lumps[k]
		if s.fair == 4 and (k == 1 or (k == 2 and s.players > 1)):      # bitten off
			l = Vector3(l.x * 0.5, l.y, l.z * 0.72)
		if g > 0.02:
			grown.append(Vector3(o.x + l.x * g, o.y + 40.0 * (1.0 - g) + l.y * g, l.z * g * breath))
	var bites: Array[Vector3] = []
	if s.fair == 4:
		for i in s.players:
			var sd := -1.0 if i == 0 else 1.0
			for k in 3:
				bites.append(Vector3(o.x + sd * (62 - 6 * (k % 2)), o.y + 12 + 20 * k, 13))
	for g in grown:
		c.draw_circle(Vector2(g.x, g.y), g.z + 4.0, Kit.INK)
	for g in grown:
		c.draw_circle(Vector2(g.x, g.y), g.z, Color("e6bd76"))
	for g in grown:
		c.draw_circle(Vector2(g.x, g.y) + Vector2(-0.07, -0.1) * g.z, g.z * 0.9, CREAM)
	for g in grown:
		c.draw_circle(Vector2(g.x, g.y) + Vector2(-0.25, -0.3) * g.z, g.z * 0.5, Color("fffbea"))
		c.draw_arc(Vector2(g.x, g.y), g.z * 0.8, 0.3, 1.5, 9, Color("d29c50"), 4)
	if grown.size() > 5:              # the brown shell in the middle
		c.draw_colored_polygon(PackedVector2Array([o + Vector2(-20, 8), o + Vector2(2, -10), o + Vector2(24, 4), o + Vector2(12, 20), o + Vector2(-10, 22)]), Color("a05a22"))
		c.draw_polyline(PackedVector2Array([o + Vector2(-20, 8), o + Vector2(2, -10), o + Vector2(24, 4)]), Color("6b3510"), 4)
	for b in bites:
		c.draw_circle(Vector2(b.x, b.y), b.z + 3.0, Kit.INK)
	for b in bites:
		c.draw_circle(Vector2(b.x, b.y), b.z, Color("ffdf8e"))
	if s.fair == 4:
		var u := Kit.span(s.t, BITE, BITE + 34)
		if u < 1.0:
			for i in s.players:
				for k in 9:
					var sd := -1.0 if i == 0 else 1.0
					_popcorn(c, o + Vector2(sd * (112 + 60 * Kit.noise(k) * u), 20 - 40 * Kit.noise(k + 4) + 170 * u * u), 6.0, k + u * 5, k, 1.0 - Kit.span(u, 0.7, 1.0))
	if t < 16:
		Kit.burst(c, o + Vector2(0, 30), t, 130, GOLD, 5)

func make_sounds() -> Dictionary:
	var pops := Synth.hiss(0.03, 0.5, 0.1)
	for k in 14:
		pops = Synth.after(pops, Synth.mix([Synth.tone(500 + (k * 173) % 420, 180, 0.05, 0.35, "triangle"), Synth.hiss(0.03, 0.3, 0.1)]), 0.012 + 0.021 * k)
	var patter := Synth.hiss(0.02, 0.2, 0.3)
	for k in 7:
		patter = Synth.after(patter, Synth.tone(260 + (k * 97) % 180, 120, 0.05, 0.18, "triangle"), 0.03 * k)
	var coo := Synth.after(Synth.tone(420, 520, 0.16, 0.25), Synth.tone(500, 380, 0.34, 0.28), 0.17)
	return {
		"whistle": Synth.mix([Synth.tone(900, 2300, 0.6, 0.12), Synth.hiss(0.6, 0.12, 0.1)]),
		"tick": Synth.tone(1500, 900, 0.03, 0.22, "square"),
		"jump": Synth.mix([Synth.tone(380, 1200, 0.16, 0.4, "triangle"), Synth.tone(1900, 1900, 0.14, 0.12)]),
		"burst": pops,
		"bang": Synth.mix([Synth.tone(260, 80, 0.13, 0.6, "triangle"), Synth.tone(1250, 1180, 0.3, 0.22), Synth.hiss(0.05, 0.4, 0.2)]),
		"slam": Synth.mix([Synth.tone(180, 60, 0.2, 0.6, "square"), Synth.hiss(0.35, 0.35, 0.6)]),
		"clank": Synth.mix([Synth.tone(1100, 1060, 0.22, 0.25), Synth.tone(1730, 1700, 0.14, 0.15), Synth.tone(240, 120, 0.06, 0.3)]),
		"rustle": Synth.mix([Synth.hiss(0.16, 0.3, 0.15), patter]),
		"patter": patter,
		"yes": Synth.after(Synth.tone(660, 660, 0.1, 0.25, "square"), Synth.tone(990, 990, 0.25, 0.25, "square"), 0.09),
		"ding": Synth.tone(1760, 1750, 0.5, 0.3),
		"ping": Synth.tone(700, 2600, 0.18, 0.3, "triangle"),
		"zip": Synth.tone(1800, 500, 0.22, 0.25, "saw"),
		"tock": Synth.tone(520, 300, 0.09, 0.45, "triangle"),
		"flop": Synth.mix([Synth.tone(170, 50, 0.25, 0.6), Synth.hiss(0.35, 0.4, 0.3), patter]),
		"coo": coo,
		"rumble": Synth.mix([Synth.hiss(2.1, 0.5, 0.94), Synth.tone(48, 90, 2.1, 0.4, "saw", 1.2)]),
		"pop": Synth.mix([Synth.tone(130, 620, 0.3, 0.7), Synth.after(Synth.tone(200, 90, 0.5, 0.5), Synth.hiss(0.5, 0.3, 0.6), 0.1)]),
		"crunch": Synth.after(Synth.after(Synth.hiss(0.09, 0.7, 0.2), Synth.hiss(0.08, 0.6, 0.3), 0.1), Synth.hiss(0.12, 0.5, 0.4), 0.2),
		"cheer": Synth.mix([Synth.hiss(1.6, 0.35, 0.55), Synth.tone(523, 523, 0.5, 0.2, "square"), Synth.after(Synth.tone(659, 659, 0.4, 0.2, "square"), Synth.tone(784, 784, 0.9, 0.22, "square"), 0.16)]),
	}
