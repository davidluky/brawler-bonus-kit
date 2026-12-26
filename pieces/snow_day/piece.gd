extends "res://kit/piece.gd"
## SNOW DAY: it snowed in Curitiba and everybody lost their minds. A snowball fight for two.
## One button: hold it (punch or kick) to crouch in the snow and roll a ball, bigger and farther the longer you hold; let go to throw.
## Storyboard
##  0-1 s    The park is white. Two friends face each other, breath in the cold air, a bench and a snowman between them.
##  1-22 s   Balls in high arcs. A hit: 3 ticks still, the ball breaks into lumps that roll, the friend goes white, shivers and laughs.
##           One point, two in the face, three from the far end. The snowman loses his head, then everything; the bench its back, then all.
##           A high ball that meets the pine branches brings their snow down on whoever stands below.
##  20.5 s   The ground shakes, small stones of snow jump: something is coming.
##           Each one crouches behind their own cover; the other knocks it down first (a flash, the head falls in the snow).
##  22 s     A giant ball rolls in. Both turn and put their arms up; it takes the first friend, then the second:
##           arms and boots go round and round.
##  25 s     It stops and settles. The winner climbs out on top, arms up. The loser's laughing face and boots stick out in front.
const PLAY := 22 * 60
const CATCH := PLAY + 190
const ENDING := PLAY + 390
const FULL := 45
const GRAVITY := 0.22
const LIFT := 7.0
const FAR := 520.0
const SNOW := Color("f4f7ff")
const SHADE := Color("b9c4ec")
const DEEP := Color("8d95cf")
const WOOD := Color("b5633a")
const PINES := [[205.0, 176.0], [765.0, 170.0]]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Snow day", "city": "curitiba", "seconds": 28, "players": 4}

func start() -> void:
	s.rival = 0
	s.balls = []
	s.lumps = []
	s.steps = []     # footprints: [x, y, dir]
	s.pops = []
	s.hold = 0
	s.shake = 0
	s.charge = [0, 0]
	s.ready = [0.0, 0.0]   # the ball that leaves the hand a few ticks after the button
	s.white = [0, 0]
	s.walked = [0.0, 0.0]
	s.points = [0, 0]
	s.mess = [0, 0]        # how long each one has been without a new plan (bots)
	s.cover = [{"kind": "bench", "x": 300.0, "y": 420.0, "hp": 4, "hit": 0}, {"kind": "man", "x": 662.0, "y": 436.0, "hp": 5, "hit": 0}]
	s.pine = [0, 0]        # ticks until the branch is white again
	s.giant = {"x": -190.0, "a": 0.0, "r": 78.0, "in": [0, 0]}
	s.wait = 0
	s.foe = {}
	if s.players == 1:
		s.foe = Hero.make(1, 730.0, 440.0, -1)
	else:
		s.heroes[1].x = 730.0
	s.luck = 0
	s.best = []
	if s.players > 2:
		s.luck = rand_int(0, 9999)      # places turn with each game
		for list in [s.charge, s.ready, s.white, s.walked, s.points, s.mess, s.giant.in]:
			while list.size() < s.players:
				list.append(list[0] * 1)
		if s.players == 3:              # a third cover, in the middle, at the back
			s.cover[0].x = 262.0
			s.cover[1].x = 700.0
			s.cover.insert(1, {"kind": "man", "x": 480.0, "y": 388.0, "hp": 5, "hit": 0})
		for i in s.players:
			var at: Vector2 = [Vector2(190, 446), Vector2(480, 370), Vector2(770, 446)][_place(i)] if s.players == 3 else [Vector2(170, 398), Vector2(240, 460), Vector2(790, 398), Vector2(720, 460)][_place(i)]
			s.heroes[i].x = at.x
			s.heroes[i].y = at.y
			s.heroes[i].dir = 1 if at.x < 480.0 or at.x == 480.0 and int(s.luck) % 2 == 0 else -1
		return
	s.heroes[0].x = 230.0   # 500 px apart, under FAR: a three is earned by walking to the far end

func _many() -> int:
	return maxi(s.players, 2)

func _place(i: int) -> int:
	return i if s.players < 3 else (i + int(s.luck)) % int(s.players)

## With four: 0 the friends on the left, 1 the friends on the right. Otherwise everybody is alone.
func _team(i: int) -> int:
	return _place(i) / 2 if s.players == 4 else i

func _cover_of(i: int) -> int:
	return _place(i) / 2 if s.players == 4 else _place(i)

## Who can be hit by a ball of `by`: the other one; with three both others, with four the two of the other side.
func _foes(by: int) -> Array:
	var out := []
	for i in _many():
		if _team(i) != _team(by):
			out.append(i)
	return out

func _folk() -> Array:
	return s.heroes if s.players > 1 else [s.heroes[0], s.foe]

# ---------------------------------------------------------------- one tick

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 46)
	s.shake = maxi(s.shake - 1, 0)
	if s.hold > 0:
		s.hold -= 1
		s.t -= 1      # the clock of the stage waits too, so the avalanche is always heard and seen coming
		return
	var folk := _folk()
	if s.t < PLAY:
		for i in _many():
			var hand: int = inputs[i] if i < s.players else _rival_hand()
			_person_tick(folk[i], i, hand)
		if s.players > 2:
			_part()
	else:
		_roll(folk)
	_balls_tick(folk)
	_lumps_tick()
	for i in range(2, s.players):
		s.white[i] = maxi(s.white[i] - 1, 0)
	for i in 2:
		s.white[i] = maxi(s.white[i] - 1, 0)
		s.pine[i] = maxi(s.pine[i] - 1, 0)
	for k in s.cover:
		k.hit = maxi(k.hit - 1, 0)
	if s.t > PLAY - 90 and s.t < PLAY and s.t % 9 == 0:   # the ground knows first
		s.shake = 3
		if s.t % 18 == 0:
			play("rumble")
		_lump(rand_float(30, 300), rand_float(370, 480), 2.0, rand_float(-1, 1), rand_float(2, 4), rand_float(4, 7))
	s.score[0] = s.points[0]
	if s.players > 2:
		for i in s.players:
			s.score[i] = s.points[i]
	elif s.players > 1:
		s.score[1] = s.points[1]
	else:
		s.rival = s.points[1]

## Three or four never stand on the same point: they slide apart, both by the same.
func _part() -> void:
	for i in s.players:
		for j in i:
			var a: Dictionary = s.heroes[j]
			var b: Dictionary = s.heroes[i]
			if absf(a.x - b.x) < 50.0 and absf(a.y - b.y) < 20.0:
				var way := 1.0 if b.x > a.x or b.x == a.x and int(s.luck) % 2 == 0 else -1.0
				a.x = clampf(a.x - way * 1.6, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
				b.x = clampf(b.x + way * 1.6, Kit.X_EDGE, Kit.W - Kit.X_EDGE)

func _rival_hand() -> int:
	if s.wait == 0 and rand_int(1, 110) == 1:   # now and then the rival looks at the snow and forgets the war
		s.wait = rand_int(30, 70)
	s.wait = maxi(s.wait - 1, 0)
	return 0 if s.wait > 0 else bot(1)

func _person_tick(h: Dictionary, i: int, hand: int) -> void:
	var button := hand & (Kit.PUNCH | Kit.KICK) != 0
	var able: bool = h.st in ["idle", "walk", "guard"]
	var walk := hand & ~(Kit.PUNCH | Kit.KICK | Kit.GUARD)
	var x0: float = h.x
	var y0: float = h.y
	if h.st == "hurt":
		s.charge[i] = 0
		s.ready[i] = 0.0
	if button and able:
		s.charge[i] += 1
		if s.charge[i] in [1, 15, 30]:
			play("squeak")
		if s.charge[i] == FULL:
			play("full")
		if hand & Kit.LEFT:
			h.dir = -1
		elif hand & Kit.RIGHT:
			h.dir = 1
		walk = Kit.GUARD | (hand & (Kit.UP | Kit.DOWN))
		h.y = clampf(h.y + (float(hand & Kit.DOWN != 0) - float(hand & Kit.UP != 0)) * 1.0, Kit.Y_BACK, Kit.Y_FRONT)
	elif s.charge[i] > 0:
		s.ready[i] = clampf(float(s.charge[i]) / FULL, 0.12, 1.0)
		s.charge[i] = 0
		walk = Kit.PUNCH
	Hero.step(h, walk)
	if s.ready[i] > 0.0 and h.st == "punch" and h.t >= 5:
		var u: float = s.ready[i]
		s.balls.append({"x": h.x + h.dir * 50.0, "y": h.y, "z": 142.0, "vx": h.dir * (3.0 + 7.5 * u), "vz": LIFT, "r": 9.0 + 15.0 * u,
			"by": i, "from": h.x, "a": 0.0, "n": rand_int(0, 900)})
		s.ready[i] = 0.0
		play("throw")
	if h.z < 1.0:
		s.walked[i] += absf(h.x - x0) + absf(h.y - y0)
		if s.walked[i] > 24.0:
			s.walked[i] = 0.0
			s.steps.append([h.x, h.y + (3.0 if s.steps.size() % 2 == 0 else -4.0), h.dir])
			if s.steps.size() > 70:
				s.steps.pop_front()

func _lump(x: float, y: float, z: float, vx: float, vz: float, r: float) -> void:
	s.lumps.append({"x": x, "y": y, "z": z, "vx": vx, "vz": vz, "r": r, "a": rand_float(0, 6), "t": 0, "n": rand_int(0, 900)})

func _splat(b: Dictionary, many: int) -> void:
	for k in many:
		_lump(b.x + rand_float(-8, 8), b.y + rand_float(-8, 8), b.z + rand_float(-12, 12), -b.vx * rand_float(-0.25, 0.45) + rand_float(-2.4, 2.4),
			rand_float(-0.5, 5.5), rand_float(0.22, 0.62) * b.r)

func _whiten(h: Dictionary, i: int, by: int, points: int, from_x: float) -> bool:
	if Hero.hurt(h, 0, from_x, false) == "":
		return false
	h.vx *= 0.35   # snow pushes, it does not throw you across the park
	s.white[i] = 170
	for k in _many():            # two friends share their points
		if _team(k) == _team(by):
			s.points[k] += points
	s.hold = 3 + points if s.players < 4 else 3      # four throw twice as much: shorter stops keep the length
	s.shake = 4 + points * 2
	play("splat")
	play("giggle%d" % i)
	return true

func _balls_tick(folk: Array) -> void:
	for b in s.balls:
		b.x += b.vx
		b.vz -= GRAVITY
		b.z += b.vz
		b.a += b.vx * 0.04
		for k in s.cover:
			var tall: float = (128.0 if k.hp > 2 else 74.0) if k.kind == "man" else (86.0 if k.hp > 2 else 48.0)
			if k.hp > 0 and b.r > 0.0 and absf(b.x - k.x) < 30.0 + b.r and absf(b.y - k.y) < 30.0 and b.z < tall:
				k.hp -= 2 if b.r > 19.0 else 1
				k.hit = 9
				_splat(b, 7)
				if k.hp == 2 or k.hp == 1 or k.hp <= 0:
					play("crack")
					if k.hp <= 0:   # the last blow: a flash and the whole thing comes apart
						s.pops.append({"x": k.x, "y": k.y - tall * 0.6, "t": 0, "points": 0, "n": b.n})
						s.shake = 8
						s.hold = 4
					for q in (14 if k.hp <= 0 else 7):
						_lump(k.x + rand_float(-26, 26), k.y + rand_float(-8, 8), rand_float(20, tall), rand_float(-4, 4), rand_float(1, 6), rand_float(5, 15))
				else:
					play("puff")
				s.hold = maxi(s.hold, 2)
				b.r = 0.0
		for o: int in _foes(b.by):
			var other: Dictionary = folk[o]
			if b.r > 0.0 and s.t < PLAY and other.blink == 0 and absf(b.x - other.x) < 24.0 + b.r and absf(b.y - other.y) < 34.0 and b.z > other.z - 6.0 and b.z < other.z + (150.0 if s.charge[o] > 6 else 184.0):
				var far: bool = absf(other.x - float(b.from)) > FAR
				var face: float = 112.0 if s.charge[o] > 6 else 140.0
				var k: float = (float(other.x) - float(b.x)) / float(b.vx) if absf(b.vx) > 0.5 else 0.0
				var mid: float = float(b.z) + float(b.vz) * k - GRAVITY * 0.5 * k * k - float(other.z)   # how high it crosses the body
				var points := 3 if far else 2 if mid > face else 1
				var at := Vector2(b.x, b.y - b.z)
				if _whiten(other, o, b.by, points, b.x - b.vx * 4.0):
					s.pops.append({"x": at.x, "y": at.y, "t": 0, "points": points, "n": b.n})
					_splat(b, 14)
					b.r = 0.0
		for i in 2:   # the branches of the pines
			if b.r > 0.0 and s.pine[i] == 0 and b.vz < 3.5 and absf(b.x - PINES[i][0]) < 62.0 and absf(b.y - b.z - PINES[i][1] - 12.0) < 34.0:
				s.pine[i] = 330
				play("whump")
				_splat(b, 6)
				b.r = 0.0
				for q in 20:
					var y := rand_float(385, 470)
					_lump(PINES[i][0] + rand_float(-60, 60), y, y - PINES[i][1] - rand_float(0, 26), rand_float(-0.6, 0.6), rand_float(-2, 1), rand_float(6, 15))
				s.pops.append({"x": PINES[i][0], "y": PINES[i][1], "t": 0, "points": 0, "n": b.n})
				for o: int in _foes(b.by):
					var other: Dictionary = folk[o]
					if absf(other.x - PINES[i][0]) < 66.0 and _whiten(other, o, b.by, 1, other.x + 1.0):
						s.pops.append({"x": other.x, "y": other.y - 190.0, "t": 0, "points": 1, "n": b.n})
		if b.r > 0.0 and b.z <= 4.0:
			_splat(b, 8)
			play("puff")
			b.r = 0.0
	s.balls = s.balls.filter(func(b): return b.r > 0.0 and b.x > -40.0 and b.x < 1000.0)

func _lumps_tick() -> void:
	for l in s.lumps:
		l.t += 1
		l.x += l.vx
		l.z += l.vz
		l.vz -= 0.32
		l.a += l.vx * 0.09
		if l.z < l.r * 0.5:
			l.z = l.r * 0.5
			l.vz *= -0.25
			l.vx *= 0.72
	s.lumps = s.lumps.filter(func(l): return l.t < 85)

func _roll(folk: Array) -> void:
	var g: Dictionary = s.giant
	if s.t == PLAY:
		play("avalanche")
		for i in s.players if s.players > 2 else 0:
			if s.points[i] == s.points.max():
				s.best.append(i)
		for i in _many():
			s.charge[i] = 0
			folk[i].z = 0.0
			folk[i].st = "idle"
			folk[i].dir = -1   # both turn to the noise
	var u := Kit.span(s.t, PLAY, CATCH)
	# it comes in fast, crosses, runs a little up the far side and rolls back to the middle
	var x := lerpf(-190.0, 850.0, Kit.ease_io(Kit.span(u, 0.0, 0.7)))
	if u > 0.7:
		x = lerpf(850.0, 480.0, Kit.overshoot(Kit.span(u, 0.7, 1.0)))
	var gone: float = x - g.x
	g.x = x
	g.a += gone / float(g.r)
	g.r = lerpf(78.0, 132.0, Kit.span(u, 0.0, 0.8))
	if absf(gone) > 2.0 and s.t % 3 == 0:
		s.shake = 5
		_lump(g.x - signf(gone) * g.r * 0.6, 470.0, 6.0, -signf(gone) * rand_float(0, 3), rand_float(2, 6), rand_float(5, 12))
	for i in _many():
		var h: Dictionary = folk[i]
		if g.in[i] == 0:
			h.t += 1
			if absf(h.x - x) < 280.0 and h.st != "guard":   # it sees it coming: arms up
				h.st = "guard"
				h.t = 0
			if absf(h.x - x) < g.r * 0.8:
				g.in[i] = 1
				s.hold = 4
				s.shake = 14
				play("gulp")
				play("giggle%d" % i)
				for q in 12:
					_lump(h.x, 460.0, rand_float(20, 150), rand_float(-5, 5), rand_float(2, 7), rand_float(5, 13))
	for k in s.cover:
		if k.hp > 0 and absf(k.x - x) < g.r * 0.8:
			k.hp = 0
			play("crack")
			for q in 12:
				_lump(k.x, k.y, rand_float(20, 90), rand_float(-4, 6), rand_float(2, 7), rand_float(6, 14))
	if s.t == CATCH + 20:
		play("tada")
		s.shake = 8
		for q in 22:
			_lump(480.0 + rand_float(-60, 60), 440.0, 250.0, rand_float(-6, 6), rand_float(2, 7), rand_float(5, 13))
	if s.t > CATCH + 20 and s.t % 50 == 0:
		play("giggle%d" % (int(s.t / 50) % _many()))

func finished() -> bool:
	return s.t >= ENDING

# ---------------------------------------------------------------- the simple player

func bot(p: int) -> int:
	if Kit.noise(int(s.t) / 45 + p * 13 + 2 + int(s.luck)) < 0.12:
		return 0
	return _brain(p)

func _brain(p: int) -> int:
	var h: Dictionary = _folk()[p]
	var plan := int(s.t) / 100 + p * 19 + int(s.luck)
	var foe := 1 - p if s.players < 3 else _prey(p, plan)
	var o: Dictionary = _folk()[foe]
	var dx: float = o.x - h.x
	for b in s.balls:   # sees a ball coming: jumps, not always and not always in time
		if _team(b.by) != _team(p) and b.vz < -1.0 and absf(b.x - h.x) < 130.0 and absf(b.y - h.y) < 34.0 and Kit.noise(b.n + p) < 0.4 and s.charge[p] == 0:
			return Kit.UP if h.y > 410.0 else Kit.DOWN
	var side := Kit.RIGHT if dx > 0.0 else Kit.LEFT
	if s.charge[p] > 0:
		var aim := absf(dx)
		var wall: Dictionary = s.cover[_cover_of(foe)]
		if wall.hp > 0 and absf(float(wall.x) - float(o.x)) < 60.0 and Kit.noise(plan * 3 + 5) < 0.6:
			aim = absf(float(wall.x) - h.x) - 10.0   # knock the wall down first
		var want := (aim / 76.0 - 3.0) / 7.5 + (Kit.noise(plan * 7) - 0.45) * 0.3
		var out := Kit.PUNCH | side
		if absf(o.y - h.y) > 10.0:
			out |= Kit.DOWN if o.y > h.y else Kit.UP
		return out if s.charge[p] < clampf(want, 0.1, 1.1) * FULL else side
	if h.st == "punch" or h.st == "hurt":
		return 0
	# between two throws it walks to a new place on its own half
	var goal := Vector2(110.0 + 290.0 * Kit.noise(plan), 370.0 + 105.0 * Kit.noise(plan + 500))
	var right: bool = p == 1 if s.players < 3 else _place(p) >= 2
	if s.players == 3 and _place(p) == 1:
		goal.x = 360.0 + 240.0 * Kit.noise(plan)
	if s.players == 4:                   # two friends share their half: one keeps to the back, one to the front
		goal.y = (366.0 if _place(p) % 2 == 0 else 428.0) + 48.0 * Kit.noise(plan + 500)
	if right:
		goal.x = 960.0 - goal.x
	var mine: Dictionary = s.cover[_cover_of(p)]
	if mine.hp > 0 and Kit.noise(plan + 900) < 0.4:   # crouch right behind your own cover
		goal = Vector2(float(mine.x) + (18.0 if right else -18.0), float(mine.y) - 14.0)
	if int(s.t + p * 31 + int(s.luck)) % 100 < 46:
		var out := 0
		if absf(goal.x - h.x) > 8.0:
			out |= Kit.RIGHT if goal.x > h.x else Kit.LEFT
		if absf(goal.y - h.y) > 8.0:
			out |= Kit.DOWN if goal.y > h.y else Kit.UP
		return out
	if absf(o.y - h.y) > 24.0:
		return Kit.DOWN if o.y > h.y else Kit.UP
	if h.dir != (1 if dx > 0.0 else -1):
		return side
	return Kit.PUNCH | side

## Whom he throws at, one plan long: mostly somebody who can be hit now and stands in his own depth.
func _prey(p: int, plan: int) -> int:
	var best := -1
	var cost := 9999.0
	for o: int in _foes(p):
		var q: Dictionary = s.heroes[o]
		var far := absf(q.y - s.heroes[p].y) + 0.12 * absf(q.x - s.heroes[p].x) + 110.0 * Kit.noise(plan * 5 + o * 31)
		if q.blink > 20:
			far += 150.0
		if far < cost:
			cost = far
			best = o
	return best

# ---------------------------------------------------------------- drawing

## A lump of snow is never round: seven to twenty corners pushed in and out by the noise.
func _blob(at: Vector2, r: float, a: float, n: int, corners: int, rough := 0.3) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in corners:
		var b := a + TAU * i / corners
		out.append(at + Vector2(cos(b), sin(b)) * r * (1.0 - rough * Kit.noise(n + i * 7)))
	return out

func _snowball(c: CanvasItem, at: Vector2, r: float, a: float, n: int, _corners := 9) -> void:
	# the shared drawing, turned and sized to the old ball with its outline; a thin dark ring keeps it apart from the snow
	var k := (r + 3.5) * 2.0 / 24.0
	c.draw_circle(at, r + 2.5, Color(Kit.INK, 0.55))
	c.draw_set_transform(at, a + n * 0.7, Vector2(k, k))
	Kit.Art.put(c, "south", "snowball", Vector2(0, 12))
	c.draw_set_transform(Vector2.ZERO)

func draw(c: CanvasItem) -> void:
	var jolt := Vector2(0, sin(s.t * 2.6)) * float(s.shake) * 0.4
	_park(c)
	for f in s.steps:
		var at := Vector2(f[0], f[1])
		c.draw_set_transform(at, 0.0, Vector2(1.0, 0.42))
		c.draw_circle(Vector2(0, 0), 8.5, DEEP)
		c.draw_circle(Vector2(f[2] * 9.0, 0), 6.0, DEEP)
		c.draw_circle(Vector2(0, 5), 6.0, Color(1, 1, 1, 0.75))
		c.draw_set_transform(Vector2.ZERO)
	var folk := _folk()
	var g: Dictionary = s.giant
	var order := []
	for i in _many():
		if g.in[i] == 0:
			order.append([float(folk[i].y), 0, i])
	for k in s.cover:
		order.append([float(k.y), 1, k])
	for b in s.balls:
		order.append([float(b.y) + 1.0, 2, b])
	for l in s.lumps:
		order.append([float(l.y) + 2.0, 3, l])
	if s.t >= PLAY:
		order.append([452.0, 4, 0])
	order.sort_custom(func(a, b): return a[0] < b[0])
	if s.players == 4 and s.t < PLAY:        # who belongs together: a ring in the snow
		for i in 4:
			c.draw_set_transform(Vector2(folk[i].x, folk[i].y + 3), 0.0, Vector2(1, 0.34))
			c.draw_arc(Vector2.ZERO, 46, 0, TAU, 28, Kit.INK, 10)
			c.draw_arc(Vector2.ZERO, 46, 0, TAU, 28, Color("ffd23f") if _team(i) == 0 else Color("ff4d5e"), 6)
		c.draw_set_transform(Vector2.ZERO)
	for one in order:
		match one[1]:
			0:
				_person(c, folk[one[2]], one[2])
			1:
				_cover(c, one[2])
			2:
				var b: Dictionary = one[2]
				Kit.shadow(c, Vector2(b.x, b.y), b.r * 2.4, b.z)
				var at := Vector2(b.x, b.y - b.z)
				for i in 4:
					var back := at - Vector2(b.vx, -b.vz) * (2.0 + i * 1.9)
					c.draw_circle(back + Vector2(0, 3.0 * sin(b.n + i * 2.0)), b.r * (0.55 - 0.1 * i), Color(1, 1, 1, 0.5 - 0.1 * i))
				_snowball(c, at, b.r, b.a, b.n)
			3:
				var l: Dictionary = one[2]
				var r: float = l.r * (1.0 - Kit.span(l.t, 60, 85))
				if r > 1.0:
					Kit.shadow(c, Vector2(l.x, l.y), r * 2.2, l.z)
					c.draw_colored_polygon(_blob(Vector2(l.x, l.y - l.z), r + 2.5, l.a, l.n, 6, 0.45), Kit.INK)
					c.draw_colored_polygon(_blob(Vector2(l.x, l.y - l.z), r, l.a, l.n, 6, 0.45), SNOW)
			4:
				_giant(c, folk, jolt)
	_pines(c, jolt)
	if s.players > 2 and s.t < 100:          # everybody finds his own fighter first
		for i in s.players:
			var tip := Vector2(folk[i].x, folk[i].y - folk[i].z - 206.0 - 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[i])
	for p in s.pops:
		_pop(c, p)
	_flakes(c)

func _park(c: CanvasItem) -> void:
	# the same park, under snow: colours of the pink sky in the light, violet in the shade
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, 322), Vector2(130, 312), Vector2(300, 322), Vector2(520, 330), Vector2(760, 322), Vector2(960, 314), Vector2(960, 364), Vector2(0, 364)]), Color("dfe3fb"))
	c.draw_rect(Rect2(0, 356, 960, 184), Color("e6e9fb"))
	c.draw_rect(Rect2(0, 356, 960, 7), SNOW)
	c.draw_rect(Rect2(0, 366, 960, 9), Color("aab1e0"))
	for i in 26:   # soft waves of the ground, longer when near
		var y := 386.0 + i * 5.8
		var x := Kit.noise(i * 3) * 900.0
		var long := 60.0 + 120.0 * Kit.noise(i * 5) * (0.5 + i / 26.0)
		c.draw_line(Vector2(x, y), Vector2(x + long, y + 2), Color("c6ccf1") if i % 3 != 0 else Color("ffe3f0"), 3.0 + i * 0.12)
	# caps on what was there: bench, bin, lamp, railing, flowers
	for r in [[452, 568, 281], [576, 616, 280], [18, 362, 243], [404, 428, 170], [626, 746, 266]]:
		var x0: float = r[0]
		var x1: float = r[1]
		var y: float = r[2]
		c.draw_line(Vector2(x0, y), Vector2(x1, y), SHADE, 9)
		c.draw_line(Vector2(x0 + 1, y - 2), Vector2(x1 - 1, y - 2), SNOW, 7)
		for i in 4:
			c.draw_circle(Vector2(lerpf(x0, x1, (i + 0.5) / 4.0), y - 2), 5.0 + 3.0 * Kit.noise(int(x0) + i), SNOW)

func _pines(c: CanvasItem, jolt: Vector2) -> void:
	for i in 2:
		var at := Vector2(PINES[i][0], PINES[i][1])
		var side := -1.0 if i == 0 else 1.0
		var since := 330 - int(s.pine[i])
		var bounce := 0.0
		if s.pine[i] > 0:
			bounce = -16.0 * exp(-since * 0.05) * cos(since * 0.3)
		at.y += bounce
		var line := PackedVector2Array([Vector2(480 + side * 500, at.y - 60), at + Vector2(side * 110, -8), at + Vector2(side * 40, 6), at + Vector2(-side * 30, 8)])
		c.draw_polyline(line, Kit.INK, 16)
		c.draw_polyline(line, Color("7a4530"), 10)
		var laden: float = 0.0 if s.pine[i] > 60 else 1.0 - s.pine[i] / 60.0
		for k in 3:
			var m := at + Vector2((k - 1) * 46.0, absf(k - 1.0) * 5.0)
			for pass_n in 2:
				for q in 11:
					var a := PI * 1.02 + PI * 0.96 * q / 10.0 + sin(s.t * 0.03 + k) * 0.04
					var tip := m + Vector2(cos(a) * 34.0, sin(a) * 24.0 + 6.0)
					c.draw_line(m + Vector2(0, 6), tip, Kit.INK if pass_n == 0 else Color("2f5f45").lightened(0.12 * (q % 2)), 10.0 if pass_n == 0 else 5.0)
			if laden > 0.05:
				var cap := PackedVector2Array([m + Vector2(-33, -6), m + Vector2(-22, -20 - 6 * laden), m + Vector2(-4, -26 - 8 * laden), m + Vector2(18, -22 - 6 * laden), m + Vector2(33, -5), m + Vector2(12, -10), m + Vector2(-10, -7)])
				Kit.shape(c, cap, SNOW, 2.5)

func _cover(c: CanvasItem, k: Dictionary) -> void:
	# the shared drawings, as tall as the rule says (the old shapes were as tall): the full height, then the low one
	# after two blows (no head, no back), cracks for every blow taken, and the snow burst when it is gone
	var lean: float = sin(k.hit * 1.4) * k.hit * 0.9
	var at := Vector2(k.x + lean, k.y)
	var man: bool = k.kind == "man"
	var flash := Color(3, 3, 3) if k.hit > 6 else Color.WHITE
	if k.hp <= 0:
		Kit.shadow(c, at, 90)
		Kit.Art.put(c, "south", "snow_burst", at + Vector2(0, 6), Color.WHITE, 1.1)
		if not man:
			c.draw_line(at + Vector2(-34, 2), at + Vector2(18, -14), Kit.INK, 13)
			c.draw_line(at + Vector2(-34, 2), at + Vector2(18, -14), WOOD, 7)
		else:
			Kit.shape(c, PackedVector2Array([at + Vector2(24, -4), at + Vector2(46, 0), at + Vector2(24, 5)]), Color("ff8a2c"), 2.5)
		return
	var full := 5.0 if man else 4.0
	var tall := (128.0 if k.hp > 2 else 74.0) if man else (86.0 if k.hp > 2 else 48.0)
	var size := Vector2(127.0, 130.0) if man else Vector2(160.0, 98.0)
	var wide := 1.0 if man else 116.0 / 160.0
	Kit.shadow(c, at, 96 if man else 124)
	c.draw_set_transform(at, 0.0, Vector2(wide, tall / size.y))
	Kit.Art.put(c, "south", "snowman" if man else "bench_snow", Vector2.ZERO, flash)
	c.draw_set_transform(Vector2.ZERO)
	# cracks: one for each blow taken, on the body of the drawing
	for i in int(full) - k.hp:
		var m := at + Vector2((Kit.noise(i * 13 + int(k.x)) - 0.5) * size.x * wide * 0.55, -tall * (0.25 + 0.45 * Kit.noise(i * 7 + 3)))
		var d := Vector2(cos(i * 2.1 + 0.4), sin(i * 2.1 + 0.4))
		c.draw_polyline(PackedVector2Array([m - d * 12.0, m + d.orthogonal() * 4.0, m + d * 11.0 + d.orthogonal() * -3.0, m + d * 18.0]), DEEP.darkened(0.35), 3.0)
	if man and k.hp <= 2:   # the head lies in the snow beside it
		var fell := at + Vector2(-48 if k.x > 480.0 else 48, 4)
		Kit.shadow(c, fell + Vector2(0, 10), 50)
		_snowball(c, fell + Vector2(0, -12), 21, 0.6, 47, 12)
		for x in [-8.0, 6.0]:
			c.draw_circle(fell + Vector2(x, -16), 3.2, Kit.INK)
		Kit.shape(c, PackedVector2Array([fell + Vector2(-2, -10), fell + Vector2(12, -32), fell + Vector2(4, -8)]), Color("ff8a2c"), 2.5)

func _person(c: CanvasItem, h: Dictionary, i: int) -> void:
	var body := h.duplicate()
	var white: int = s.white[i]
	if white > 0:
		body.x += sin(s.t * 1.7) * 2.6 * minf(white / 60.0, 1.0)
	body.blink = 0   # the snow on the body says it already
	var u := clampf(float(s.charge[i]) / FULL, 0.0, 1.0)
	var low := 0.0
	if s.charge[i] > 0:
		low = 30.0 * Kit.ease_out(Kit.span(s.charge[i], 0, 7))
		body.z = -low
	Hero.draw(c, body, s.t)
	var x: float = body.x
	var y: float = body.y - body.z
	var d: float = h.dir
	if s.charge[i] > 0:   # knee deep, a heap in front, and the ball grows between the hands
		Kit.shape(c, PackedVector2Array([Vector2(x - 46, h.y + 12), Vector2(x - 38, h.y - 6), Vector2(x - 16, h.y - 15), Vector2(x + 14, h.y - 11), Vector2(x + 37, h.y - 8), Vector2(x + 48, h.y + 12), Vector2(x, h.y + 18)]), SNOW, 2.5)
		c.draw_rect(Rect2(x - 40, h.y + 10, 80, h.y - h.y + 24.0), Color("e6e9fb"))
		var shiver := Vector2(sin(s.t * 1.9), cos(s.t * 1.3)) * (2.4 if u >= 1.0 else 0.0)
		_snowball(c, Vector2(x + d * 38, y - 118) + shiver, 9.0 + 15.0 * u, s.charge[i] * 0.16, 77 + i)
		if u >= 1.0:
			for k in 4:
				var a: float = s.t * 0.12 + k * TAU / 4.0
				var m := Vector2(x + d * 38, y - 118)
				c.draw_line(m + Vector2(cos(a), sin(a)) * 31, m + Vector2(cos(a), sin(a)) * 40, Color("ffe36b"), 4)
	elif s.ready[i] > 0.0:
		_snowball(c, Vector2(x - d * 6, y - 150), 9.0 + 15.0 * s.ready[i], 0.0, 77 + i)
	var lean := -26.0 * Kit.swell(Kit.span(h.t, 0, Hero.HURT_TICKS)) if h.st == "hurt" else 0.0
	var head := Vector2(x + d * (10.0 + lean), y - 164)
	if white > 0:
		_white_coat(c, head, Vector2(x + d * (4.0 + lean * 0.6), y - 132), d, white, i)
	else:   # breath
		var b := float((int(s.t) + i * 47) % 84)
		if b < 46.0:
			var v := b / 46.0
			for k in 3:
				c.draw_circle(head + Vector2(d * (24 + 26 * v + k * 7), 4 - 9 * v - (k % 2) * 6), 4.0 + 6.0 * v + k, Color(1, 1, 1, 0.62 * (1.0 - v)))

func _white_coat(c: CanvasItem, head: Vector2, chest: Vector2, d: float, white: int, i: int) -> void:
	var k := clampf(white / 40.0, 0.0, 1.0)
	_snowball(c, head + Vector2(-d * 3, -15 + 3 * (1.0 - k)), 17.0 * k + 2.0, 0.3, 201 + i, 10)
	_snowball(c, chest + Vector2(-d * 15, 0), 12.0 * k + 1.0, 1.0, 221 + i, 8)
	_snowball(c, chest + Vector2(d * 13, 7), 13.0 * k + 1.0, 2.0, 241 + i, 8)
	_snowball(c, chest + Vector2(-d * 2, 34), 9.0 * k + 1.0, 0.0, 261 + i, 7)
	_laugh(c, head + Vector2(d * 5, 5), d)
	if white > 40 and white < 160:
		var u := float(white % 24) / 24.0
		Kit.text(c, "HA", head + Vector2(d * 42 + 8 * u, -8 - 16 * (1.0 - u)), 20 + int(6 * u), Color.WHITE)

func _laugh(c: CanvasItem, at: Vector2, d: float) -> void:
	var open := 4.0 + 2.5 * sin(s.t * 0.7)
	c.draw_circle(at + Vector2(d * 2, 3), open + 2.5, Kit.INK)
	c.draw_circle(at + Vector2(d * 2, 4), open, Color("c23a4b"))
	for x in [-6.0, 7.0]:
		c.draw_polyline(PackedVector2Array([at + Vector2(x - 4, -5), at + Vector2(x, -9), at + Vector2(x + 4, -5)]), Kit.INK, 3)

func _boot(c: CanvasItem, from: Vector2, dir: Vector2, col: Color, trim: Color) -> void:
	var foot := from + dir * 50.0
	Kit.limb(c, from, foot, 14, 11, col)
	Kit.limb(c, foot, foot + dir.orthogonal() * 17.0, 10, 8, trim)

func _giant(c: CanvasItem, folk: Array, jolt: Vector2) -> void:
	var g: Dictionary = s.giant
	var r: float = g.r
	var set_t: float = s.t - CATCH
	var squash := 0.10 * Kit.swell(Kit.span(set_t, 0, 14)) - 0.05 * Kit.swell(Kit.span(set_t, 14, 26))
	var at := Vector2(g.x, 484.0 - r * (1.0 - squash) + 6.0) + jolt
	Kit.shadow(c, Vector2(g.x, 484), r * 2.3)
	var out := set_t >= 20.0
	var win: int = 0 if s.points[0] >= s.points[1] else 1
	var tie: bool = s.points[0] == s.points[1]
	if not out:
		for i in _many():   # arms and boots go round
			if g.in[i] == 1:
				var a: float = g.a + i * TAU / _many()
				var d := Vector2(cos(a), sin(a))
				_boot(c, at + d * (r - 14.0), d, Hero.CLOTH[i].darkened(0.35), Hero.TRIM[i])
				var e := Vector2(cos(a + 0.5), sin(a + 0.5))
				_boot(c, at + e * (r - 18.0), e, Hero.CLOTH[i].darkened(0.35), Hero.TRIM[i])
				var f := Vector2(cos(a + 1.5), sin(a + 1.5))
				Kit.limb(c, at + f * (r - 10.0), at + f * (r + 32.0), 9, 8, Color("d9a074"))
				Kit.disc(c, at + f * (r + 36.0), 11, Hero.TRIM[i])
	if s.players > 2:
		_giant_of_many(c, folk, at, r, squash, set_t)
		return
	if out and set_t < 30.0:   # still climbing: the ball hides the legs
		_winner(c, folk, at, r, squash, set_t, win, tie, false)
	_giant_ball(c, at, r, squash, g)
	if out and set_t >= 30.0:
		_winner(c, folk, at, r, squash, set_t, win, tie, true)
	if out and not tie:
		var lose := 1 - win
		var pop := Kit.overshoot(Kit.span(set_t, 28, 42))
		for k in 2:
			var a := 0.25 + k * 0.45 + 0.2 * sin(s.t * 0.3 + k * PI)
			var d := Vector2(cos(a), sin(a) * 0.7)
			_boot(c, at + Vector2(r * 0.52, r * 0.15) + d * 40.0 * pop - d * 20.0, d, Hero.CLOTH[lose].darkened(0.35), Hero.TRIM[lose])
		var face := at + Vector2(-r * 0.36, r * 0.22 + sin(s.t * 0.5) * 2.0)
		c.draw_colored_polygon(_blob(face, 40.0 * pop + 1.0, 0.0, 420, 12, 0.2), DEEP)
		Kit.disc(c, face, 27.0 * pop + 1.0, Color("d9a074"))
		c.draw_line(face + Vector2(-26, -11) * pop, face + Vector2(26, -11) * pop, Hero.TRIM[lose], 9)
		_laugh(c, face + Vector2(0, 7) * pop, 1.0)
		_snowball(c, face + Vector2(0, -29) * pop, 16.0 * pop + 1.0, 0.2, 431, 9)
	elif out:
		for k in 2:
			var d := Vector2(-0.8 + 1.6 * k, 0.5 + 0.15 * sin(s.t * 0.3 + k * 2))
			_boot(c, at + d * r * 0.55, d.normalized(), Hero.CLOTH[k].darkened(0.35), Hero.TRIM[k])

func _giant_ball(c: CanvasItem, at: Vector2, r: float, squash: float, g: Dictionary) -> void:
	c.draw_set_transform(at, 0.0, Vector2(1.0 + squash, 1.0 - squash))
	var big := (r + 5.0) * 2.0 / 60.0
	c.draw_set_transform(at, g.a, Vector2((1.0 + squash) * big, (1.0 - squash) * big))
	Kit.Art.put(c, "south", "snowball_big", Vector2(0, 30))
	c.draw_set_transform(at, 0.0, Vector2(1.0 + squash, 1.0 - squash))
	for i in 12:   # dents, twigs and leaves that it picked up on the way turn with it
		var a: float = g.a + i * 2.4
		var m := Vector2(cos(a), sin(a)) * r * (0.25 + 0.58 * Kit.noise(i + 60))
		if i % 3 == 0:
			c.draw_line(m, m + Vector2(cos(a * 1.0 + i), sin(a + i)) * 20.0, Color("6b3f30"), 5)
		else:
			c.draw_arc(m, 9.0 + 9.0 * Kit.noise(i), a, a + 2.0, 6, DEEP.lightened(0.2), 4)
	c.draw_set_transform(Vector2.ZERO)

## Three or four: the best ones climb out on top, the faces and the boots of the others stick out below.
func _giant_of_many(c: CanvasItem, folk: Array, at: Vector2, r: float, squash: float, set_t: float) -> void:
	if set_t >= 20.0 and set_t < 30.0:
		_winners(c, folk, at, r, squash, set_t, false)
	_giant_ball(c, at, r, squash, s.giant)
	if set_t < 20.0:
		return
	if set_t >= 30.0:
		_winners(c, folk, at, r, squash, set_t, true)
	var spots := [Vector2(-0.5, 0.12), Vector2(0.46, 0.34), Vector2(-0.16, 0.62)]
	var n := 0
	for i in s.players:
		if i in s.best:
			continue
		var pop := Kit.overshoot(Kit.span(set_t, 28 + n * 7, 42 + n * 7))
		var side := -1.0 if n == 0 else 1.0
		for k in 2:                          # the boots, on the edge of the ball
			var a := (0.12 + k * 0.4 + 0.18 * sin(s.t * 0.3 + k * PI + n)) - n * 0.75
			var d := Vector2(side * cos(a), sin(a) * 0.8)
			_boot(c, at + d * (r * 0.72 + 22.0 * pop), d, Hero.CLOTH[i].darkened(0.35), Hero.TRIM[i])
		var spot: Vector2 = spots[n]
		var face := at + spot * r + Vector2(0, sin(s.t * 0.5 + n * 2) * 2.0)
		c.draw_colored_polygon(_blob(face, 38.0 * pop + 1.0, 0.0, 420 + n, 12, 0.2), DEEP)
		Kit.disc(c, face, 26.0 * pop + 1.0, Color("d9a074"))
		c.draw_line(face + Vector2(-25, -11) * pop, face + Vector2(25, -11) * pop, Hero.CLOTH[i], 10)
		_laugh(c, face + Vector2(0, 7) * pop, 1.0)
		_snowball(c, face + Vector2(0, -28) * pop, 15.0 * pop + 1.0, 0.2, 431 + n, 9)
		n += 1

func _winners(c: CanvasItem, folk: Array, at: Vector2, r: float, squash: float, set_t: float, front: bool) -> void:
	var up := Kit.overshoot(Kit.span(set_t, 20, 36))
	var many: int = s.best.size()
	for n in many:
		var i: int = s.best[n]
		var off := (n - (many - 1) * 0.5) * (84.0 if many < 3 else 66.0)
		var h: Dictionary = folk[i].duplicate()
		h.st = "cheer"
		h.t = maxi(int(set_t) - 20, 0) + n * 9
		h.blink = 0
		h.z = 0.0
		h.dir = 1 if off <= 0.0 else -1
		h.x = at.x + off
		var top := at.y - r * (1.0 - squash) + absf(off) * absf(off) * 0.0042
		h.y = top + 190.0 * (1.0 - up) + 26.0
		if front:
			Kit.shadow(c, Vector2(h.x, top + 16.0), 70)
		Hero.draw(c, h, s.t)
		if front:
			for q in 7:
				var a := PI * 1.15 + PI * 0.7 * q / 6.0
				var m := Vector2(h.x, top + 2.0) + Vector2(cos(a) * 44.0, sin(a) * 14.0 + 20.0)
				_snowball(c, m, 12.0 + 4.0 * Kit.noise(q + 70), 0.5 * q, 500 + q * 13, 8)

## The winner climbing out of the top of the giant ball, arms up; when equal, both do.
func _winner(c: CanvasItem, folk: Array, at: Vector2, r: float, squash: float, set_t: float, win: int, tie: bool, front: bool) -> void:
	var up := Kit.overshoot(Kit.span(set_t, 20, 36))
	for i in 2:
		if i != win and not tie:
			continue
		var h: Dictionary = folk[i].duplicate()
		h.st = "cheer"
		h.t = maxi(int(set_t) - 20, 0)
		h.blink = 0
		h.z = 0.0
		h.dir = 1 if i == 0 else -1
		h.x = at.x + ((-40.0 if i == 0 else 40.0) if tie else 0.0)
		var top := at.y - r * (1.0 - squash) + (14.0 if tie else 0.0)
		h.y = top + 190.0 * (1.0 - up) + 26.0
		if front:
			Kit.shadow(c, Vector2(h.x, top + 16.0), 70)
		Hero.draw(c, h, s.t)
		if front:   # the snow still round the boots: a collar of lumps on the top of the ball
			for q in 7:
				var a := PI * 1.15 + PI * 0.7 * q / 6.0
				var m := Vector2(h.x, top + 2.0) + Vector2(cos(a) * 44.0, sin(a) * 14.0 + 20.0)
				_snowball(c, m, 12.0 + 4.0 * Kit.noise(q + 70), 0.5 * q, 500 + q * 13, 8)

func _pop(c: CanvasItem, p: Dictionary) -> void:
	var at := Vector2(p.x, p.y)
	var age: float = p.t
	if age < 5.0:   # the flash is a torn star, not a disc
		var star := PackedVector2Array()
		for i in 18:
			var a := TAU * i / 18.0
			star.append(at + Vector2(cos(a), sin(a)) * (58.0 + age * 5.0) * (1.0 if i % 2 == 0 else 0.5) * (0.8 + 0.4 * Kit.noise(p.n + i)))
		c.draw_colored_polygon(star, Color(1, 1, 1, 0.95 - age * 0.12))
	for i in 10:
		var a := TAU * (i + 0.7 * Kit.noise(p.n + i)) / 10.0
		var far := 24.0 + 66.0 * Kit.ease_out(Kit.span(age, 0, 16)) * (0.6 + 0.6 * Kit.noise(p.n + i + 30))
		var r := 7.0 * (1.0 - Kit.span(age, 5, 18))
		if r > 0.5:
			c.draw_circle(at + Vector2(cos(a), sin(a)) * far, r, SNOW)
	if p.points > 0:
		var u := Kit.overshoot(Kit.span(age, 0, 12))
		var col := Color.WHITE if p.points == 1 else Color("ffe36b") if p.points == 2 else Color("ff8a3c")
		c.draw_set_transform(Vector2(clampf(at.x, 60, 900), at.y - 52.0 - 18.0 * u), 0.0, Vector2(u, u))
		Kit.text(c, "+%d" % p.points, Vector2.ZERO, 26 + p.points * 10, Color(col, 1.0 - Kit.span(age, 36, 46)))
		c.draw_set_transform(Vector2.ZERO)

func _flakes(c: CanvasItem) -> void:
	for i in 64:
		var near := 0.5 + Kit.noise(i * 11)
		var y := fposmod(Kit.noise(i) * 560.0 + s.t * near * 1.3, 560.0) - 10.0
		var x := fposmod(Kit.noise(i + 200) * 980.0 + sin(s.t * 0.02 * near + i) * 26.0 - s.t * 0.35 * near, 980.0) - 10.0
		var r := 1.4 + 2.0 * near
		c.draw_line(Vector2(x - r, y), Vector2(x + r, y), Color(1, 1, 1, 0.85), r * 1.1)
		if near > 1.0:
			c.draw_line(Vector2(x, y - r), Vector2(x, y + r), Color(1, 1, 1, 0.85), r * 0.9)

func make_sounds() -> Dictionary:
	var out := {
		"squeak": Synth.mix([Synth.hiss(0.12, 0.22, 0.2), Synth.tone(620, 780, 0.1, 0.08, "triangle")]),
		"full": Synth.tone(880, 1320, 0.12, 0.2, "triangle"),
		"throw": Synth.mix([Synth.hiss(0.2, 0.25, 0.75), Synth.tone(300, 620, 0.16, 0.14)]),
		"splat": Synth.mix([Synth.hiss(0.16, 0.8, 0.35), Synth.tone(210, 60, 0.16, 0.6), Synth.after(Synth.hiss(0.05, 0.1, 0.1), Synth.hiss(0.3, 0.2, 0.15), 0.1)]),
		"puff": Synth.hiss(0.2, 0.4, 0.75),
		"crack": Synth.mix([Synth.hiss(0.28, 0.6, 0.5), Synth.tone(160, 50, 0.2, 0.5, "triangle")]),
		"whump": Synth.mix([Synth.hiss(0.7, 0.6, 0.88), Synth.tone(90, 40, 0.4, 0.5)]),
		"rumble": Synth.mix([Synth.hiss(0.4, 0.5, 0.95), Synth.tone(48, 40, 0.4, 0.5)]),
		"avalanche": Synth.mix([Synth.hiss(3.2, 0.7, 0.93), Synth.tone(38, 70, 3.0, 0.4, "triangle", 0.4)]),
		"gulp": Synth.mix([Synth.tone(140, 420, 0.14, 0.5), Synth.hiss(0.3, 0.5, 0.6)]),
	}
	for i in 4:   # a laugh is a row of short falling notes
		var hz: float = [520.0, 400.0, 610.0, 460.0][i]
		var ha := Synth.tone(hz, hz * 0.7, 0.08, 0.25, "triangle")
		for k in 4:
			ha = Synth.after(ha, Synth.tone(hz * (1.12 - k * 0.07), hz * (0.75 - k * 0.04), 0.09, 0.25, "triangle"), 0.11 * (k + 1))
		out["giggle%d" % i] = ha
	var song := Synth.tone(392, 392, 0.12, 0.22, "square")
	for i in 5:
		var hz: float = [523.0, 659.0, 784.0, 659.0, 1047.0][i]
		song = Synth.after(song, Synth.mix([Synth.tone(hz, hz, 0.13 if i < 4 else 0.8, 0.22, "square"), Synth.tone(hz * 3.0, hz * 3.0, 0.2, 0.08)]), 0.12 * (i + 1))
	out["tada"] = song
	return out
