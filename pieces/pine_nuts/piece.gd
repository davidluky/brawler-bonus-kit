extends "res://kit/piece.gd"
## PINE NUTS: a party game under the araucaria trees of Curitiba.
## Storyboard
##  0-2 s   Both hold a basket. The first cone already swells above them: orange light between its scales, it shakes, it creaks.
##  2 s     It bursts: 3 ticks of stillness, white heart, scales thrown out as a ring, nuts float down like the sparks of a firework.
##  2-18 s  A new cone every second and a half, never without 55 ticks of swelling. Nuts bounce twice on the road and stay there.
##          Walk under or over a nut and it is yours: the basket dips, the pile grows, the tock goes up in pitch.
##          Azure jays come down for the nuts on the road, or sit on the pile of whoever stands still. A blow scares the jay:
##          feathers, a long complaint in the air, and it drops all it took. A blow on the friend shakes four nuts out of the basket.
##          From 20 nuts on, the pile covers the eyes: the fighter walks backwards, feeling the way. Two who bump both spill.
##  18 s    The giant cone in the middle swells for two seconds. 20 s: it opens, and it rains nuts to the end.
##  24 s    The bell. The winner throws the nuts up and jumps; the loser has the empty basket on the head, with a jay on top.
const PLAY := 24 * 60
const ENDING := 160
const GRAVITY := 0.15
const SWELL := 55
const GIANT_AT := 18 * 60
const GIANT_SWELL := 120
const BLIND := 20
const HOOKS := [[92.0, 96.0], [236.0, 122.0], [362.0, 92.0], [610.0, 98.0], [738.0, 126.0], [858.0, 90.0]]
const NUT := Color("b5522a")
const NUT_TIP := Color("ffd98a")
const CONE := Color("7f8a35")
const GLOW := Color("ffb52e")
const BLUE := Color("2f7be8")
const NIGHT := Color("191a33")
const STRAW := Color("e0a850")
const LEAF := Color("2f5a34")
const BARK := Color("8a4a2c")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Pine nuts", "city": "curitiba", "seconds": 24, "players": 4}

func start() -> void:
	s.rival = 0
	s.cones = []
	s.nuts = []
	s.jays = []
	s.bits = []     # scales, feathers, dust: {k, x, y, z, vx, vz, a, va, t, n}
	s.pops = []
	s.hold = 0
	s.shake = 0
	s.last_hook = -1
	s.lazy = 0
	s.wake = 0
	s.basket = [0, 0]
	s.dip = [0.0, 0.0]
	s.still = [0, 0]
	s.way = [1, -1]   # the way each one is going, for the blind walk
	s.bump = 0
	s.winner = -1
	s.foe = {}
	if s.players == 1:
		s.foe = Hero.make(1, 660.0, 430.0, -1)
	s.heroes[0].x = 270.0
	s.luck = 0
	s.goal = []
	s.best = []                      # with three and four: who won
	if s.players > 2:                # places turn with each game
		s.luck = rand_int(0, 9999)
		for list in [s.basket, s.dip, s.still, s.way]:
			while list.size() < s.players:
				list.append(list[0] * 1)
		for i in s.players:
			var place: int = (i + int(s.luck)) % int(s.players)
			var h: Dictionary = s.heroes[i]
			h.x = 130.0 + 700.0 * place / (s.players - 1)
			h.y = 392.0 + 56.0 * (place % 2)
			h.dir = 1 if h.x < 480.0 else -1
			s.way[i] = h.dir
	_hang(2, false)

func _folk() -> Array:
	return s.heroes if s.players > 1 else [s.heroes[0], s.foe]

## How many are in the game: two at least, because a rival comes when somebody plays alone.
func _many() -> int:
	return maxi(s.players, 2)

func _won(i: int) -> bool:
	return s.winner == i or s.winner == 2 if s.players < 3 else i in s.best

## The nearest of the others.
func _other(p: int) -> int:
	if s.players < 3:
		return 1 - p
	var best := -1
	for i in s.players:
		if i != p and (best < 0 or absf(s.heroes[i].x - s.heroes[p].x) < absf(s.heroes[best].x - s.heroes[p].x)):
			best = i
	return best

func _hang(hook: int, giant: bool) -> void:
	s.last_hook = hook
	s.cones.append({"x": 484.0 if giant else HOOKS[hook][0], "top": 74.0 if giant else HOOKS[hook][1], "y": 420.0, "t": 0,
		"n": rand_int(0, 900), "giant": giant, "long": GIANT_SWELL if giant else SWELL})
	play("creak")

# ---------------------------------------------------------------- one tick

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 40)
	s.shake = maxi(s.shake - 1, 0)
	if s.hold > 0:
		s.hold -= 1
		s.t -= 1      # the clock of the stage waits too, so the giant cone and the bell always come
		return
	var folk := _folk()
	for i in _many():
		var hand := 0
		if s.t < PLAY:
			if i < s.players:
				hand = inputs[i]
			else:
				hand = _rival_hand()
		elif s.players > 2:              # at the end everybody has a place of his own
			hand = _to_place(i) if s.t > PLAY and s.t < PLAY + 80 and not _won(i) else 0
		elif s.t > PLAY and i != s.winner and s.winner != 2:   # the loser shuffles away under the basket, so both bodies read
			var gap: float = folk[i].x - folk[1 - i].x
			var away := 1.0 if gap >= 0.0 else -1.0
			var room: float = folk[i].x + away * 40.0
			if absf(gap) < 250.0 and room > 50.0 and room < 910.0 and s.t < PLAY + 70:
				hand = Kit.RIGHT if away > 0.0 else Kit.LEFT
		_walk(folk[i], i, hand)
	if s.t < PLAY:
		_cones()
		_blows(folk)
		_bump(folk)
	elif s.t == PLAY:
		_the_end(folk)
	_nuts(folk)
	_jays(folk)
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.z += b.vz
		b.a += b.va
		if b.k == "feather":
			b.vz = maxf(b.vz - 0.1, -1.0)
			b.vx = b.vx * 0.95 + sin(b.t * 0.13 + b.n) * 0.12
		else:
			b.vz -= 0.3
			b.vx *= 0.98
		if b.z < 3.0:
			b.z = 3.0
			b.vz *= -0.3
			b.vx *= 0.6
			b.va *= 0.4
	s.bits = s.bits.filter(func(b): return b.t < 80)
	if s.players == 1:
		s.score[0] = s.basket[0] * 10
		s.rival = s.basket[1] * 10
	else:
		for i in s.players:
			s.score[i] = s.basket[i] * 10

func _to_place(i: int) -> int:
	var h: Dictionary = s.heroes[i]
	var goal: float = s.goal[i]
	return 0 if absf(goal - h.x) < 6.0 else Kit.RIGHT if goal > h.x else Kit.LEFT

## A place for each loser: the nearest one that is not taken and not beside the basket of a winner.
func _places() -> void:
	var open := []
	for k in 7:
		var x := 78.0 + 134.0 * k
		var good := true
		for i in s.best:
			var h: Dictionary = s.heroes[i]
			if absf(x - (h.x + h.dir * 37.0)) < 125.0:
				good = false
		if good:
			open.append(x)
	for i in s.players:
		var best: float = s.heroes[i].x
		var near := 9999.0
		if i not in s.best:
			for x: float in open:
				if absf(x - s.heroes[i].x) < near:
					near = absf(x - s.heroes[i].x)
					best = x
			open.erase(best)
		s.goal.append(best)

func _rank(i: int) -> int:
	var rank := 0
	for k in s.players:
		if s.heroes[k].x < s.heroes[i].x or s.heroes[k].x == s.heroes[i].x and k < i:
			rank += 1
	return rank

func _rival_hand() -> int:
	if s.wake <= 0:
		s.lazy = 1 if rand_int(1, 100) <= 30 else 0
		s.wake = rand_int(20, 48)
	s.wake -= 1
	return 0 if s.lazy == 1 else _brain(1)

func _walk(h: Dictionary, i: int, hand: int) -> void:
	var x0: float = h.x
	var y0: float = h.y
	Hero.step(h, hand)
	if s.basket[i] >= BLIND and h.st == "walk":   # heavy and blind: slower, and never quite straight
		h.x = lerpf(h.x, x0, 0.22)
		h.y = clampf(h.y + sin(s.t * 0.11 + i * 2.0) * 0.5, Kit.Y_BACK, Kit.Y_FRONT)
	if absf(h.x - x0) > 0.5:
		s.way[i] = 1 if h.x > x0 else -1
	s.still[i] = 0 if absf(h.x - x0) + absf(h.y - y0) > 1.0 else s.still[i] + 1
	s.dip[i] *= 0.82

func _cones() -> void:
	if s.t < GIANT_AT - 40 and s.t % [88, 88, 88, 60, 46][s.players] == 0:
		var hook: int = rand_int(0, 5)
		if hook == s.last_hook:
			hook = (hook + 2) % 6
		_hang(hook, false)
	if s.t == GIANT_AT:
		_hang(0, true)
	for k in s.cones:
		k.t += 1
		if k.giant and k.t % 30 == 0 and k.t < k.long:
			play("creak")
			s.shake = 4
		if k.t == k.long:
			_open(k)
	s.cones = s.cones.filter(func(k): return k.t < k.long)
	if s.t % [170, 170, 170, 130, 105][s.players] == 100 and s.jays.size() < [3, 3, 3, 4, 5][s.players]:
		_call_jay()

func _open(k: Dictionary) -> void:
	var many: int = [34, 34, 34, 46, 58][s.players] if k.giant else 9
	var from_z: float = k.y - k.top - (52.0 if k.giant else 28.0)
	play("boom" if k.giant else "pop")
	s.hold = 6 if k.giant else 3
	s.shake = 16 if k.giant else 6
	s.pops.append({"k": "cone", "x": k.x, "y": k.y - from_z, "t": 0, "big": 2.1 if k.giant else 1.0, "n": k.n})
	for i in many:
		var a := TAU * i / many + rand_float(-0.2, 0.2)
		var push := rand_float(1.6, 3.4) * (1.7 if k.giant else 1.0)
		var goal := rand_float(368.0, 480.0)
		_nut(k.x, goal, from_z + goal - k.y, cos(a) * push, sin(a) * push * 0.7 + 1.4)
	for i in (26 if k.giant else 12):
		var a := TAU * i / 12.0 + rand_float(-0.2, 0.2)
		var push := rand_float(3.0, 6.5)
		s.bits.append({"k": "scale", "x": k.x, "y": 400.0, "z": from_z - 20.0, "vx": cos(a) * push, "vz": sin(a) * push + 1.0, "a": a,
			"va": rand_float(-0.4, 0.4), "t": 0, "n": rand_int(0, 99)})

func _nut(x: float, y: float, z: float, vx: float, vz: float) -> void:
	s.nuts.append({"x": x, "y": y, "z": z, "vx": vx, "vz": vz, "a": rand_float(0, 6), "va": rand_float(-0.25, 0.25), "t": 0, "rest": 0})

func _nuts(folk: Array) -> void:
	for n in s.nuts:
		n.t += 1
		if n.rest > 0:
			n.rest += 1
		else:
			n.x += n.vx
			n.vx *= 0.988
			n.vz -= GRAVITY
			n.z += n.vz
			n.a += n.va
			if n.x < 34.0 or n.x > 926.0:
				n.vx = -n.vx
				n.x = clampf(n.x, 34.0, 926.0)
			if n.z <= 4.0:
				n.z = 4.0
				if n.vz > -1.4:
					n.rest = 1
				else:
					n.vz *= -0.52
					n.vx *= 0.7
					n.va *= -1.3
					if n.vz > 1.6:
						play("tick")
		if s.t >= PLAY or n.t < 16:
			continue
		for q in folk.size():
			var i: int = q if folk.size() < 3 else (q + int(n.t) + int(s.luck)) % folk.size()     # when two reach it together, each is first in turn
			var h: Dictionary = folk[i]
			if h.st == "hurt":
				continue
			var front: float = h.x + _face(h, i) * 32.0
			var falls: bool = n.vz < 0.0 and n.z > 70.0 and n.z < 150.0 + h.z and absf(n.x - front) < 46.0 and absf(n.y - h.y) < 46.0
			var low: bool = n.z < 40.0 and n.t > 30 and h.z < 10.0 and absf(n.x - h.x) < 38.0 and absf(n.y - h.y) < 24.0
			if falls or low:
				n.z = -999.0
				s.basket[i] += 1
				s.dip[i] = 1.0
				play("tock%d" % mini(int(s.basket[i]) / 7, 4))
				if s.basket[i] == BLIND:
					play("uhoh")
				break
	s.nuts = s.nuts.filter(func(n): return n.z > -900.0)

func _spill(h: Dictionary, i: int, many: int, away: float) -> void:
	for k in mini(many, s.basket[i]):
		s.basket[i] -= 1
		_nut(h.x + _face(h, i) * 30.0, clampf(h.y + rand_float(-26, 26), 358.0, 482.0), 130.0, away * rand_float(0.5, 3.0) + rand_float(-1, 1), rand_float(2.0, 4.5))

func _blows(folk: Array) -> void:
	var seen := []                   # with three and four all blows are seen first, and only then they land
	for i in folk.size():
		var h: Dictionary = folk[i]
		for j in s.jays:
			if j.st != "scared" and Hero.touches(h, j, j.x, j.y, 34.0, j.z - 10.0, j.z + 40.0) != "":
				_scare(j, h.dir)
		if folk.size() > 2:
			for k in folk.size():
				if k != i and folk[k].blink == 0 and Hero.touches(h, folk[k], folk[k].x, folk[k].y, 18.0, folk[k].z, folk[k].z + 170.0) != "":
					seen.append([i, k])
			continue
		var other: Dictionary = folk[1 - i]
		if other.blink == 0 and Hero.touches(h, other, other.x, other.y, 18.0, other.z, other.z + 170.0) != "":
			var got := Hero.hurt(other, 0, h.x)
			if got == "hit":
				_spill(other, 1 - i, 4, float(h.dir))
				s.hold = 4
				s.shake = 7
				play("thud")
				s.pops.append({"k": "hit", "x": other.x - h.dir * 14.0, "y": other.y - other.z - 118.0, "t": 0, "big": 1.0, "n": s.t})
			elif got == "guard":
				play("tick")
	for one in seen:
		var h: Dictionary = folk[one[0]]
		var hit: Dictionary = folk[one[1]]
		var got := Hero.hurt(hit, 0, h.x)
		if got == "hit":
			_spill(hit, one[1], 4, float(h.dir))
			s.hold = 4
			s.shake = 7
			play("thud")
			s.pops.append({"k": "hit", "x": hit.x - h.dir * 14.0, "y": hit.y - hit.z - 118.0, "t": 0, "big": 1.0, "n": s.t})
		elif got == "guard":
			play("tick")

func _bump(folk: Array) -> void:
	s.bump = maxi(s.bump - 1, 0)
	for j in range(1, folk.size()):
		for i in j:
			_bump_two(folk, i, j)
	if folk.size() > 2:
		_part(folk)

## With three and four nobody may stand on the same point as another one: they slide apart, both by the same.
func _part(folk: Array) -> void:
	for j in folk.size():
		for i in j:
			var a: Dictionary = folk[i]
			var b: Dictionary = folk[j]
			if absf(a.x - b.x) < 46.0 and absf(a.y - b.y) < 18.0:
				var way := 1.0 if b.x > a.x or b.x == a.x and s.luck % 2 == 0 else -1.0
				a.x = clampf(a.x - way * 1.5, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
				b.x = clampf(b.x + way * 1.5, Kit.X_EDGE, Kit.W - Kit.X_EDGE)

func _bump_two(folk: Array, one: int, two: int) -> void:
	var a: Dictionary = folk[one]
	var b: Dictionary = folk[two]
	if s.bump > 0 or absf(a.x - b.x) > 44.0 or absf(a.y - b.y) > 16.0 or maxf(a.z, b.z) > 30.0:
		return
	if maxi(s.basket[one], s.basket[two]) < BLIND or a.st == "hurt" or b.st == "hurt":
		return
	s.bump = 110
	s.hold = 4
	s.shake = 8
	play("thud")
	s.pops.append({"k": "hit", "x": (a.x + b.x) * 0.5, "y": minf(a.y, b.y) - 120.0, "t": 0, "big": 1.3, "n": s.t})
	for i: int in [one, two]:
		var h: Dictionary = folk[i]
		var o: Dictionary = folk[two if i == one else one]
		if Hero.hurt(h, 0, o.x, false) != "":
			_spill(h, i, 3, 1.0 if h.x > o.x else -1.0)

# ---------------------------------------------------------------- the jays

func _call_jay() -> void:
	var left := rand_int(0, 1) == 0
	s.jays.append({"st": "in", "t": 0, "x": -40.0 if left else 1000.0, "y": 420.0, "z": 330.0, "vx": 0.0, "vz": 0.0, "dir": 1 if left else -1,
		"loot": 0, "on": -1, "gx": 480.0, "gy": 420.0, "n": rand_int(0, 99)})
	play("caw")

func _scare(j: Dictionary, dir: int) -> void:
	for k in j.loot:
		_nut(j.x, clampf(j.y + rand_float(-20, 20), 358.0, 482.0), j.z + 10.0, rand_float(-1.5, 1.5), rand_float(1.0, 3.0))
	j.loot = 0
	j.st = "scared"
	j.t = 0
	j.vx = dir * 7.0
	j.vz = 4.0
	s.hold = 3
	play("squawk")
	s.pops.append({"k": "hit", "x": j.x, "y": j.y - j.z - 16.0, "t": 0, "big": 0.7, "n": s.t})
	for k in 7:
		s.bits.append({"k": "feather", "x": j.x, "y": j.y, "z": j.z + 10.0, "vx": rand_float(-4, 4), "vz": rand_float(0, 4), "a": rand_float(0, 6),
			"va": rand_float(-0.1, 0.1), "t": 0, "n": rand_int(0, 99)})

func _jays(folk: Array) -> void:
	for j in s.jays:
		j.t += 1
		var to := Vector2(j.gx, 0.0)
		var fast := 0.0
		match j.st:
			"in":
				j.on = -1
				for i in folk.size():
					if s.still[i] > 55 and s.basket[i] > 2 and s.t < PLAY:
						j.on = i
				if j.on >= 0:
					var h: Dictionary = folk[j.on]
					to = Vector2(h.x + _face(h, j.on) * 34.0, 118.0 + _pile(s.basket[j.on]))
					j.gy = h.y + 1.0
				else:
					var near := 9999.0
					for n in s.nuts:
						if n.rest > 20 and absf(n.x - j.x) < near:
							near = absf(n.x - j.x)
							to = Vector2(n.x, 0.0)
							j.gy = n.y
					if near > 9000.0:   # nothing to eat yet: it circles above, looking
						to = Vector2(480.0 + 260.0 * sin(s.t * 0.02 + j.n), 215.0)
				fast = 6.0
				if Vector2(j.x, j.z).distance_to(to) < 12.0 and to.y < 210.0:
					j.st = "peck"
					j.t = 0
				elif s.t >= PLAY:
					j.st = "out"
			"peck":
				j.vx = 0.0
				j.vz = 0.0
				if j.on >= 0:
					var h: Dictionary = folk[j.on]
					j.x = h.x + _face(h, j.on) * 34.0
					j.z = 116.0 + _pile(s.basket[j.on]) + h.z
					if j.t % 16 == 10 and s.basket[j.on] > 0 and s.t < PLAY:
						s.basket[j.on] -= 1
						j.loot += 1
						play("tick")
					if s.still[j.on] < 3:
						j.t = maxi(j.t, 60)
				elif j.t % 14 == 8:
					for n in s.nuts:
						if n.rest > 0 and absf(n.x - j.x) < 60.0 and absf(n.y - j.y) < 40.0:
							n.z = -999.0
							j.loot += 1
							play("tick")
							break
				if j.t >= 60:
					j.st = "out" if j.loot > 0 else "in"
					j.t = 0
					j.dir = 1 if j.x < 480.0 else -1
			"out":   # heavy with nuts, it flies low for a second: the moment to scare it
				to = Vector2(j.x + j.dir * 200.0, 125.0 + 10.0 * sin(j.t * 0.2) if j.t < 80 else 420.0)
				fast = 2.6 if j.t < 80 else 6.0
			"scared":
				to = Vector2(j.x + sin(j.t * 0.16) * 120.0, 200.0) if j.t < 75 else Vector2(j.x + j.dir * 200.0, 480.0)
				fast = 4.0 if j.t < 75 else 7.0
				if j.t % 24 == 0 and j.t < 75:
					play("scold")
		if j.st != "peck":
			var pull: Vector2 = to - Vector2(j.x, j.z)
			pull = pull.limit_length(fast)
			j.vx = lerpf(j.vx, pull.x, 0.09)
			j.vz = lerpf(j.vz, pull.y, 0.09)
			j.x += j.vx
			j.z = maxf(j.z + j.vz, 0.0)
			j.y = lerpf(j.y, j.gy, 0.06)
			if absf(j.vx) > 0.6:
				j.dir = 1 if j.vx > 0.0 else -1
	s.jays = s.jays.filter(func(j): return j.t < 900 and (j.z < 400.0 and j.x > -120.0 and j.x < 1080.0))

func _the_end(folk: Array) -> void:
	play("bell")
	play("cheer")
	s.cones = []
	s.winner = 0 if s.basket[0] > s.basket[1] else 1 if s.basket[1] > s.basket[0] else 2
	if s.players > 2:
		var top: int = s.basket.max()
		for i in s.players:
			if s.basket[i] == top:
				s.best.append(i)
		_places()
	for i in folk.size():
		folk[i].z = 0.0
		if _won(i):
			Hero.cheer(folk[i])
			for k in 16:
				_nut(folk[i].x, folk[i].y + rand_float(-20, 20), 180.0, rand_float(-3, 3), rand_float(3, 7))
		else:
			folk[i].st = "idle"
			folk[i].t = 0

func finished() -> bool:
	return s.t >= PLAY + ENDING

# ---------------------------------------------------------------- the simple player

func bot(p: int) -> int:
	if Kit.noise(int(s.t) / 34 + p * 71 + 5 + int(s.luck) * 3) < 0.17:   # looks up with an open mouth and forgets to walk
		return 0
	return _brain(p)

func _brain(p: int) -> int:
	var h: Dictionary = _folk()[p]
	for j in s.jays:
		if j.st in ["out", "peck"] and j.loot > 0 and absf(j.x - h.x) < 120.0 and absf(j.y - h.y) < 28.0:
			if (j.x - h.x) * h.dir > 0.0:
				return Kit.PUNCH if s.t % 20 < 2 else 0
			return Kit.RIGHT if j.x > h.x else Kit.LEFT
	var other: Dictionary = _folk()[_other(p)]
	if s.t % 200 < 40 and absf(other.x - h.x) < 100.0 and absf(other.y - h.y) < 24.0 and (other.x - h.x) * h.dir > 0.0 and other.blink == 0:
		return Kit.PUNCH if s.t % 20 < 2 else 0
	var best := 99999.0
	var goal := Vector2(h.x, h.y)
	for n in s.nuts:
		var wait := 0.0
		var x: float = n.x
		if n.rest == 0 and n.z > 100.0:
			var vz: float = n.vz
			wait = (vz + sqrt(vz * vz + 2.0 * GRAVITY * (n.z - 100.0))) / GRAVITY
			x += n.vx * wait * 0.75
		var far: float = absf(x - h.x) / 3.5 + absf(n.y - h.y) / 2.6
		var crowded := 170.0 if absf(x - other.x) < 150.0 else 0.0   # leave that one to the friend
		var cost := maxf(far, wait) + (far - wait) * 0.4 + Kit.noise(int(n.y * 7.0) + p * 13 + int(s.luck)) * 26.0 + crowded
		if cost < best:
			best = cost
			goal = Vector2(clampf(x, 40, 920), n.y)
	if best > 90000.0:
		for k in s.cones:
			goal = Vector2(k.x + (-50.0 if p == 0 else 50.0), 400.0 + p * 40.0) if s.players < 3 else Vector2(k.x - 120.0 + 240.0 * _rank(p) / (s.players - 1), 385.0 + 60.0 * (_rank(p) % 2))
	var out := 0
	if absf(goal.x - h.x) > 14.0:
		out |= Kit.RIGHT if goal.x > h.x else Kit.LEFT
	if absf(goal.y - h.y) > 9.0:
		out |= Kit.DOWN if goal.y > h.y else Kit.UP
	return out

# ---------------------------------------------------------------- drawing

## The blind one walks backwards: the body looks away from where it goes.
func _face(h: Dictionary, i: int) -> int:
	if s.basket[i] >= BLIND and h.st in ["walk", "idle"]:
		return -int(s.way[i])
	return h.dir

func _pile(n: int) -> float:
	return minf(sqrt(float(n)) * 13.0, 92.0)

func draw(c: CanvasItem) -> void:
	var jolt := Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * float(s.shake) * 0.45
	_tree(c, jolt)
	for k in s.cones:
		_cone_shadow(c, k)
	for k in s.cones:
		_cone(c, k, jolt)
	var folk := _folk()
	var order := []
	for i in folk.size():
		order.append([float(folk[i].y), 0, i])
	for n in s.nuts:
		order.append([float(n.y), 1, n])
	for j in s.jays:
		order.append([float(j.y) + 1.0, 2, j])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for one in order:
		if one[1] == 0:
			_person(c, folk[one[2]], one[2])
		elif one[1] == 1:
			_draw_nut(c, one[2])
		else:
			var j: Dictionary = one[2]
			Kit.shadow(c, Vector2(j.x, j.y), 46, j.z)
			_jay(c, Vector2(j.x, j.y - j.z), j.dir, j.st, j.t, j.loot, 1.0)
	for b in s.bits:
		_bit(c, b)
	for p in s.pops:
		if p.k == "cone":
			_firework(c, p)
		else:
			Kit.burst(c, Vector2(p.x, p.y), p.t, 46.0 * p.big, NUT_TIP, p.n)
	if s.players > 2:
		_four_signs(c)
	elif s.t >= PLAY and s.winner < 2:
		var h: Dictionary = folk[s.winner]
		var u := Kit.overshoot(Kit.span(s.t, PLAY + 6, PLAY + 24))
		c.draw_set_transform(Vector2(clampf(h.x, 90, 870), h.y - 268), 0.0, Vector2(u, u))
		Kit.text(c, str(s.basket[s.winner]), Vector2.ZERO, 58, GLOW)
		c.draw_set_transform(Vector2.ZERO)

## With three and four: an arrow in his colour over each head at the start, and over every pile that covers a face; at the end the number.
func _four_signs(c: CanvasItem) -> void:
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		var tone: Color = Hero.CLOTH[i]
		if s.t >= PLAY:
			if i in s.best:
				var u := Kit.overshoot(Kit.span(s.t, PLAY + 6, PLAY + 24))
				c.draw_set_transform(Vector2(clampf(h.x, 90, 870), h.y - 268), 0.0, Vector2(u, u))
				Kit.text(c, str(s.basket[i]), Vector2.ZERO, 58, GLOW)
				c.draw_set_transform(Vector2.ZERO)
			continue
		var blind: bool = s.basket[i] >= BLIND
		if s.t < 100 or blind:
			var high := 206.0 if not blind else 128.0 + _pile(s.basket[i])
			var tip := Vector2(h.x + (_face(h, i) * 34.0 if blind else 0.0), h.y - h.z - high - 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), tone)

func _tuft(c: CanvasItem, at: Vector2, r: float, n: int) -> void:
	var sway := sin(s.t * 0.025 + n) * 0.06
	c.draw_circle(at, r * 0.72, Kit.INK)
	for i in 15:
		var a := PI + PI * i / 14.0 * 1.0 + sway
		var tip := at + Vector2(cos(a) * r * 1.25, sin(a) * r * 0.95 + r * 0.2)
		c.draw_line(at, tip, Kit.INK, 9.0)
	for i in 15:
		var a := PI + PI * i / 14.0 + sway
		var long := 1.0 + 0.14 * Kit.noise(n * 20 + i)
		var tip := at + Vector2(cos(a) * r * 1.2 * long, sin(a) * r * 0.9 * long + r * 0.2)
		c.draw_line(at + Vector2(0, r * 0.3), tip, LEAF.lightened(0.0 if i % 2 == 0 else 0.16), 5.5)
	for i in 7:
		var a := PI + PI * (i + 0.5) / 7.0 + sway
		c.draw_line(at + Vector2(0, r * 0.2), at + Vector2(cos(a) * r * 0.8, sin(a) * r * 0.62 + r * 0.1), Color("8fa53c"), 3.0)

func _arm(c: CanvasItem, points: Array) -> void:
	var line := PackedVector2Array(points)
	c.draw_polyline(line, Kit.INK, 15)
	c.draw_polyline(line, BARK, 9)
	c.draw_polyline(line, BARK.lightened(0.3), 3)

func _tree(c: CanvasItem, jolt: Vector2) -> void:
	# the tree on the right belongs to the stage, the one on the left to the city
	Kit.shape(c, PackedVector2Array([Vector2(914, -8), Vector2(950, -8), Vector2(954, 300), Vector2(966, 346), Vector2(894, 346), Vector2(910, 300)]), BARK)
	for i in 12:
		var y := 10.0 + i * 27.0
		c.draw_line(Vector2(914 + 12 * Kit.noise(i), y), Vector2(930 + 14 * Kit.noise(i + 40), y + 9), BARK.darkened(0.4), 3.5)
	c.draw_line(Vector2(919, 0), Vector2(916, 300), BARK.lightened(0.35), 4)
	var j := jolt * 0.5
	_arm(c, [Vector2(-10, 30), Vector2(60, 66) + j, Vector2(150, 76) + j, Vector2(236, 90) + j])
	_arm(c, [Vector2(290, -10), Vector2(322, 38) + j, Vector2(362, 62) + j])
	_arm(c, [Vector2(926, 58), Vector2(840, 66) + j, Vector2(738, 94) + j])
	_arm(c, [Vector2(926, 20), Vector2(760, 24) + j, Vector2(680, 44) + j, Vector2(610, 68) + j])
	for i in HOOKS.size():
		_tuft(c, Vector2(HOOKS[i][0], HOOKS[i][1] - 30.0) + j, 34.0, i)

func _cone_shadow(c: CanvasItem, k: Dictionary) -> void:
	var u := Kit.span(k.t, 0, k.long)
	Kit.shadow(c, Vector2(k.x, 422), (150.0 if k.giant else 80.0) * u, 60)

func _cone(c: CanvasItem, k: Dictionary, jolt: Vector2) -> void:
	var u: float = Kit.span(k.t, 0, k.long)
	var r := (24.0 + 40.0 * Kit.ease_io(u)) if k.giant else (13.0 + 17.0 * Kit.ease_out(u))
	r *= 1.0 + 0.05 * sin(k.t * (0.3 + 0.5 * u))
	var tremble := Vector2(sin(k.t * 1.9), cos(k.t * 2.7)) * 3.6 * u * u
	var at := Vector2(k.x, k.top + r * 0.85) + tremble + jolt * 0.3
	c.draw_line(Vector2(k.x, k.top - 30.0 if not k.giant else -4.0), at, Kit.INK, 11)
	c.draw_line(Vector2(k.x, k.top - 30.0 if not k.giant else -4.0), at, BARK, 5)
	for i in 3:
		c.draw_circle(at, r * (1.25 + 0.28 * i) * (0.8 + 0.3 * u), Color(GLOW, 0.17 * u))
	# the shared drawing of the cone: closed, swollen, then bursting, on the ticks where the old scales opened and the heart went white
	var name := "cone" if u < 0.5 else ("cone_swollen" if u < 0.75 else "cone_bursting")
	var white := maxf(u - 0.75, 0.0) * 2.4
	var big := (2.0 * r + 8.0) / 70.0
	c.draw_set_transform(at, 0.0, Vector2(big, big))
	Kit.Art.put(c, "south", name, Vector2(0, 43), Color(1.0 + white, 1.0 + white * 0.9, 1.0 + white * 0.6))
	c.draw_set_transform(Vector2.ZERO)

func _firework(c: CanvasItem, p: Dictionary) -> void:
	var at := Vector2(p.x, p.y)
	var age: float = p.t
	var big: float = p.big
	if age < 6.0:
		c.draw_circle(at, (52.0 - age * 5.0) * big, Color(1, 1, 0.9, 0.95 - age * 0.13))
	var u := Kit.span(age, 0, 34)
	for i in 18:
		var a := TAU * (i + 0.4 * Kit.noise(p.n + i)) / 18.0
		var out := Vector2(cos(a), sin(a))
		var far := (34.0 + (88.0 + 44.0 * Kit.noise(p.n + i + 50)) * Kit.ease_out(u)) * big
		var near := lerpf(18.0 * big, far, 0.35 + 0.62 * u)
		var drop := Vector2(0, 46.0 * u * u)
		c.draw_line(at + out * near + drop * 0.6, at + out * far + drop, Color(Kit.INK, 1.0 - u), 8.0 * (1.0 - u) + 1.0)
		c.draw_line(at + out * near + drop * 0.6, at + out * far + drop, Color(GLOW if i % 2 == 0 else Color("fff3c0"), 1.0 - u * u), 5.0 * (1.0 - u) + 1.0)

func _seed(c: CanvasItem, at: Vector2, a: float, k := 1.0) -> void:
	c.draw_set_transform(at, a + PI * 0.5, Vector2(k, k))
	Kit.Art.put(c, "south", "pine_nut", Vector2(0, 13))
	c.draw_set_transform(Vector2.ZERO)

func _draw_nut(c: CanvasItem, n: Dictionary) -> void:
	Kit.shadow(c, Vector2(n.x, n.y), 24, n.z)
	var at := Vector2(n.x, n.y - n.z)
	if n.rest == 0 and n.t < 60:
		var back := Vector2(n.vx, -n.vz)
		c.draw_line(at, at - back * 7.0, Color(GLOW, 0.65 * (1.0 - n.t / 60.0)), 6.0)
	_seed(c, at, n.a, 1.0)

func _heap(c: CanvasItem, at: Vector2, n: int, wobble: float) -> void:
	# heaps of the shared drawing, one on the other, smaller as they go up: the pile is as high as before
	if n <= 0:
		return
	var high := _pile(n)
	var rows := maxi(int(ceil(high / 18.0)), 1)
	for row in rows:
		var u := float(row) / rows
		var k := lerpf(0.95, 0.5, u)
		var y := minf(row * 18.0, high - 14.0)
		Kit.Art.put(c, "south", "pine_nut_heap", at + Vector2(wobble * u + (row % 2) * 3.0 - 1.5, 4.0 - y), Color.WHITE, k)

func _basket(c: CanvasItem, at: Vector2, squash: float, turn := 0.0, full := false) -> void:
	# the point is the rim: the shared drawing stands on its bottom, so it goes down by the height of the basket
	c.draw_set_transform(at, turn, Vector2(1.0 + squash * 0.1, 1.0 - squash * 0.14))
	Kit.Art.put(c, "south", "basket_full" if full else "basket", Vector2(0, 40))
	c.draw_set_transform(Vector2.ZERO)

func _person(c: CanvasItem, h: Dictionary, i: int) -> void:
	var n: int = s.basket[i]
	if s.t >= PLAY:
		Hero.draw(c, h, s.t)
		if h.st == "cheer":
			var spot := Vector2(h.x + h.dir * 74.0, h.y + 4.0)
			Kit.shadow(c, spot, 84)
			_heap(c, spot + Vector2(0, -36), n, 0.0)
			_basket(c, spot + Vector2(0, -36), 0.0, 0.0, n > 0)
		else:   # the empty basket falls on the head, and a jay takes the seat
			var fall := Kit.span(s.t, PLAY + 4, PLAY + 22)
			var top := Vector2(h.x + h.dir * 8.0, h.y - 192.0 - 190.0 * (1.0 - Kit.ease_in(fall)) + sin(s.t * 0.09) * 1.5)
			_basket(c, top + Vector2(0, 34), -1.0 * Kit.swell(Kit.span(s.t, PLAY + 22, PLAY + 34)), PI)
			var sit := Kit.ease_io(Kit.span(s.t, PLAY + 34, PLAY + 62))
			if sit > 0.0:
				_jay(c, top + Vector2(-240.0 * h.dir * (1.0 - sit), -130.0 * (1.0 - sit) - 2.0), h.dir, "peck" if sit >= 1.0 else "in", s.t, 0, 1.0)
		return
	var face := _face(h, i)
	var body := h
	if face != h.dir:   # backwards: the same steps played from the end
		body = h.duplicate()
		body.dir = face
		body.t = 100000 - int(h.t)
	Hero.draw(c, body, s.t)
	if h.blink > 0 and h.st != "hurt" and (h.blink / 3) % 2 == 1:
		return
	var step := absf(sin(h.t * 0.24)) * 4.0 if h.st == "walk" else 0.0
	var swing := 1.0 if h.st in ["punch", "kick"] else 0.0
	var at := Vector2(h.x + face * (34.0 - 40.0 * swing), h.y - h.z - 116.0 + s.dip[i] * 7.0 - step + 12.0 * swing)
	var tilt := 0.0
	if h.st == "hurt":
		at += Vector2(-face * 14.0, 6.0)
		tilt = 0.25 * face
	var wobble: float = sin(s.t * 0.17 + i) * (2.0 + n * 0.2) - s.dip[i] * 3.0
	_heap(c, at, n, clampf(wobble, -9.0, 9.0))
	_basket(c, at, s.dip[i], tilt, n > 0)
	if s.players > 2:                # a ribbon in his colour, so the basket and its pile have an owner
		var sash := PackedVector2Array([at + Vector2(-27, 12), at + Vector2(-13, 16), at + Vector2(0, 17), at + Vector2(13, 16), at + Vector2(27, 12)])
		c.draw_polyline(sash, Kit.INK, 12)
		c.draw_polyline(sash, Hero.CLOTH[i], 7)
	# the arm in front holds the rim
	var skin := Color("d9a074")
	var shoulder := Vector2(h.x + face * 8.0, h.y - h.z - 134.0 - step)
	var hand := at + Vector2(face * 6.0, 27.0)
	if swing == 0.0:
		var elbow := Kit.joint(shoulder, hand, 30, 30, face)
		Kit.limb(c, shoulder, elbow, 9, 8, skin)
		Kit.limb(c, elbow, hand, 8, 7, skin)
		Kit.disc(c, hand, 9, Hero.TRIM[i])
	if n >= BLIND and (s.t / 22) % 3 != 0:   # nobody at the wheel: sweat flies from behind the pile
		for k in 2:
			var d := Vector2(h.x - face * (22.0 + k * 12.0), h.y - h.z - 190.0 + k * 13.0 - (int(s.t) % 22) * 0.6)
			c.draw_line(d, d + Vector2(-face * 6.0, -8.0), Kit.INK, 8)
			c.draw_line(d, d + Vector2(-face * 6.0, -8.0), Color("9be8ff"), 4)

func _jay(c: CanvasItem, at: Vector2, dir: int, st: String, t: int, loot: int, k: float) -> void:
	# the shared drawings: sitting, or the one with open wings; a small squash keeps the beat of the wings
	var fly := st != "peck"
	var flap := sin(t * (0.95 if st == "scared" else 0.5))
	var nod := maxf(sin(t * 0.42), 0.0) if st == "peck" else 0.0
	var tilt := -0.25 if fly else 0.22 * nod
	if st == "scared":
		tilt = sin(t * 0.7) * 0.35
	var squash := Vector2(1.0 - 0.06 * flap, 1.0 + 0.14 * flap) if fly else Vector2.ONE
	var angry := Color(1.25, 1.1, 1.1) if st == "scared" and t % 24 < 14 else Color.WHITE
	c.draw_set_transform(at + Vector2(0, -20 - (flap * 3.0 if fly else 0.0)), tilt * dir, Vector2(dir * k * squash.x, k * squash.y))
	if fly:
		Kit.Art.put(c, "south", "jay_flying", Vector2(0, 30), angry)
	else:
		Kit.Art.put(c, "south", "jay", Vector2(0, 21), angry)
	c.draw_set_transform(Vector2.ZERO)
	for i in mini(loot, 3):
		_seed(c, at + Vector2((-8 + i * 10) * dir, 4 + (i % 2) * 5), 1.2 + i * 0.4, 0.9)
	if st == "scared" and t < 75:   # it complains, at length
		var mouth := at + Vector2(54 * dir, -36)
		for i in 3:
			var a := -0.7 + i * 0.55
			var out := Vector2(cos(a) * dir, sin(a))
			var pulse := 3.0 * sin(t * 0.52)
			c.draw_line(mouth + out * 4, mouth + out * (17 + pulse), Kit.INK, 8)
			c.draw_line(mouth + out * 4, mouth + out * (17 + pulse), Color("ff5a4d"), 4)

func _bit(c: CanvasItem, b: Dictionary) -> void:
	var fade := 1.0 - Kit.span(b.t, 58, 80)
	var at := Vector2(b.x, b.y - b.z)
	var d := Vector2(cos(b.a), sin(b.a))
	var n := d.orthogonal()
	if b.k == "scale":
		c.draw_colored_polygon(PackedVector2Array([at - d * 10, at + n * 8, at + d * 11, at - n * 8]), Color(Kit.INK, fade))
		c.draw_colored_polygon(PackedVector2Array([at - d * 6.5, at + n * 5, at + d * 7, at - n * 5]), Color(CONE.lerp(BARK, Kit.noise(b.n)), fade))
	else:
		c.draw_colored_polygon(PackedVector2Array([at - d * 13, at + n * 5, at + d * 13, at - n * 5]), Color(Kit.INK, fade))
		c.draw_colored_polygon(PackedVector2Array([at - d * 9.5, at + n * 3, at + d * 9.5, at - n * 3]), Color(BLUE.lightened(0.3 * Kit.noise(b.n)), fade))
		c.draw_line(at - d * 9, at + d * 8, Color(1, 1, 1, fade * 0.7), 1.5)

func make_sounds() -> Dictionary:
	var out := {
		"creak": Synth.mix([Synth.tone(90, 210, 0.5, 0.2, "saw", 0.1), Synth.tone(93, 260, 0.6, 0.14, "square", 0.2)]),
		"pop": Synth.mix([Synth.hiss(0.09, 0.7, 0.1), Synth.tone(330, 70, 0.22, 0.6, "triangle"), Synth.after(Synth.hiss(0.05, 0.1, 0.0), Synth.hiss(0.7, 0.16, 0.05), 0.08)]),
		"boom": Synth.mix([Synth.hiss(0.5, 0.7, 0.7), Synth.tone(140, 32, 0.8, 0.8), Synth.after(Synth.hiss(0.1, 0.5, 0.1), Synth.hiss(1.4, 0.25, 0.03), 0.1)]),
		"tick": Synth.tone(1500, 900, 0.035, 0.16, "triangle"),
		"thud": Synth.mix([Synth.tone(170, 55, 0.18, 0.7), Synth.hiss(0.1, 0.4, 0.4)]),
		"uhoh": Synth.after(Synth.tone(520, 500, 0.16, 0.3, "triangle"), Synth.tone(390, 330, 0.3, 0.3, "triangle"), 0.17),
		"caw": Synth.after(Synth.tone(1150, 820, 0.12, 0.16, "saw"), Synth.tone(1200, 780, 0.16, 0.16, "saw"), 0.15),
		"squawk": Synth.mix([Synth.tone(1700, 520, 0.3, 0.3, "saw"), Synth.hiss(0.2, 0.3, 0.2)]),
		"scold": Synth.after(Synth.tone(900, 700, 0.07, 0.2, "square"), Synth.tone(1000, 640, 0.1, 0.2, "square"), 0.09),
		"bell": Synth.mix([Synth.tone(784, 782, 1.1, 0.35), Synth.tone(1976, 1970, 0.7, 0.18)]),
	}
	for i in 5:
		var hz := 420.0 * pow(1.122, i * 2)
		out["tock%d" % i] = Synth.mix([Synth.tone(hz, hz * 0.8, 0.08, 0.4, "triangle"), Synth.hiss(0.02, 0.2, 0.1)])
	var song := Synth.tone(523, 523, 0.14, 0.25, "square")
	for i in 5:
		var hz: float = [659.0, 784.0, 1047.0, 784.0, 1047.0][i]
		song = Synth.after(song, Synth.tone(hz, hz, 0.14 if i < 4 else 0.6, 0.25, "square"), 0.13 * (i + 1))
	out["cheer"] = song
	return out
