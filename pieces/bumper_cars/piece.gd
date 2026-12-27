extends "res://kit/piece.gd"
## BUMPER CARS, a party game for one to four friends. The old cars of the fair stand by the river again.
## Storyboard
##   0 s     Horn, the net above gives power, sparks at every pole. The cars look at each other, an arrow over each driver.
##   Drive   The pad turns the car, a held button lets it run. Let go and press again: a short burst.
##   Hit     The front into the side: 50. Into the back: 100. More for a harder one. Rubber is pressed in, a stop, apart, and
##           the head of the driver comes after it. Nose against nose: both bounce off, nothing. The third time on the same: nothing.
##   Back    Who is hit from behind jumps out of the seat, hangs in the air, and lands the wrong way round. For two seconds
##           his car drives backwards.
##   Plate   A bright plate on the floor: one very strong burst for whoever drives over it.
##   15 s    With four the lights go out, softly, and each car has two headlights.
##   25 s    The power fails. All cars roll out in silence, last sparks. The one that looks best at somebody rolls on and on,
##           and touches him, very softly: clink. This one counts five times.
const PLAY := 1500
const ROLL := 130               # how long the cars roll out
const ENDING := 150
const LONG := 880.0             # the floor, in its own measure: 880 long, 340 deep
const DEEP := 340.0
const FLAT := 0.46              # depth on the screen
const R := 50.0                 # a car is round where it hits
const NET := 262.0
const EMPTY := Color("b9b2c2")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Bumper cars", "city": "porto_alegre", "seconds": 30, "versus": true, "players": 4}

func start() -> void:
	s.luck = rand_int(0, 9999)
	if s.players == 1:
		s.rival = 0
		s.heroes.append(Hero.make(1, 700.0, 420.0, -1))
	var n: int = s.heroes.size()
	s.cars = []
	var many: int = n + maxi(4 - n, 0)
	for i in many:
		var place: int = (i + int(s.luck)) % n if i < n else i
		var a: float = TAU * (place + 0.5) / many
		var at := Vector2(LONG * 0.5 + cos(a) * 400.0, DEEP * 0.5 + sin(a) * 150.0)
		at.x = clampf(at.x, 90.0, LONG - 90.0)
		at.y = clampf(at.y, 60.0, DEEP - 60.0)
		s.cars.append({"p": at, "v": Vector2.ZERO, "h": 0.0 if at.x < LONG * 0.5 else PI, "old": 0, "gas": false, "burst": 0, "cool": 0, "turbo": 0,
			"safe": 0, "back": 0, "hop": 0, "last": -1, "row": 0, "sq": 0.0, "from": Vector2.RIGHT, "head": Vector2.ZERO, "hv": Vector2.ZERO,
			"points": 0, "gave": 0, "took": 0, "spark": 0, "joy": 0})
	s.plate = {"p": Vector2(LONG * 0.5, DEEP * 0.5), "t": 0, "on": true}
	s.pops = []
	s.bits = []
	s.hold = 0
	s.clock = 0
	s.kiss = []                 # who rolls on, and to whom
	s.done = -1
	s.best = []
	_count()

func _count() -> void:
	for i in s.heroes.size():
		var at := _screen(s.cars[i].p)
		s.heroes[i].x = at.x
		s.heroes[i].y = at.y
		if i < s.players:
			s.score[i] = s.cars[i].points
		else:
			s.rival = s.cars[i].points

static func _screen(p: Vector2, z := 0.0) -> Vector2:
	return Vector2(40.0 + p.x, 342.0 + p.y * FLAT - z)

static func _look(h: float) -> Vector2:
	return Vector2(cos(h), sin(h))

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 54)
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.y += b.vy
		b.vy += 0.35
	s.bits = s.bits.filter(func(b): return b.t < 26)
	if s.hold > 0:
		s.hold -= 1
		if s.clock < PLAY - 2:                              # the time of the game runs on
			s.clock += 1
		return
	s.clock += 1
	var hands := []
	for i in s.heroes.size():
		hands.append(inputs[i] if i < s.players else _think(i))
	for i in s.cars.size():
		if s.clock <= PLAY:
			_drive(i, hands[i] if i < s.heroes.size() else 0)
		else:
			_roll(i)
		_body_tick(s.cars[i])
	_meet()
	_the_plate()
	if s.clock == 1:
		play("horn")
	if s.clock % 26 == 0 and s.clock < PLAY:
		play("hum")
	if s.clock == PLAY:
		_dark()
	if s.clock == PLAY + ROLL:
		_finish()
	_count()

func finished() -> bool:
	return s.clock >= PLAY + ROLL + ENDING

func _drive(i: int, input: int) -> void:
	var c: Dictionary = s.cars[i]
	var pressed: int = input & ~int(c.old)
	c.old = input
	if s.clock < 40:
		return
	if i >= s.heroes.size():                                # an empty car rolls where it was pushed
		c.v *= 0.985
		if c.v.length() < 0.5:
			var a := rand_float(0.0, TAU)
			c.v = Vector2(cos(a), sin(a)) * 2.6
		c.h = lerp_angle(c.h, c.v.angle(), 0.03)
		_walls(c)
		return
	var pad := Vector2(int(input & Kit.RIGHT != 0) - int(input & Kit.LEFT != 0), int(input & Kit.DOWN != 0) - int(input & Kit.UP != 0))
	if c.hop > 0:                                           # in the air: nobody drives
		c.v *= 0.95
		_walls(c)
		return
	if pad != Vector2.ZERO:
		var turn := angle_difference(c.h, pad.angle())
		c.h += clampf(turn, -0.085, 0.085)
	var buttons := Kit.PUNCH | Kit.KICK | Kit.JUMP | Kit.GUARD
	c.gas = input & buttons != 0
	if pressed & buttons and c.cool == 0:
		c.burst = 14
		c.cool = 52
		play("burst")
	var way := -1.0 if c.back > 0 else 1.0
	var ahead: Vector2 = _look(c.h) * way
	var fast := 4.3
	if c.burst > 0:
		fast = 6.6
	if c.turbo > 0:
		fast = 9.0
	var goal: Vector2 = ahead * fast if c.gas or c.turbo > 0 else Vector2.ZERO
	var along: float = c.v.dot(ahead)
	var side: Vector2 = c.v - ahead * along
	along = lerpf(along, goal.dot(ahead), (0.16 if c.turbo > 0 or c.burst > 0 else 0.07) if goal != Vector2.ZERO else 0.035)
	c.v = ahead * along + side * 0.88                       # rubber wheels: it hardly slides
	_walls(c)

func _walls(c: Dictionary) -> void:
	c.p += c.v
	var hit := 0.0
	for axis in 2:
		var far: float = (LONG if axis == 0 else DEEP) - R
		if c.p[axis] < R or c.p[axis] > far:
			var n := Vector2.ZERO
			n[axis] = -1.0 if c.p[axis] < R else 1.0
			hit = maxf(hit, absf(c.v[axis]))
			c.p[axis] = clampf(c.p[axis], R, far)
			c.v[axis] = -c.v[axis] * 0.55
			if absf(c.v[axis]) > 1.2:
				c.sq = 1.0
				c.from = n
				c.hv += n * 2.4
	if hit > 2.2:
		play("wall")

func _body_tick(c: Dictionary) -> void:
	for k in ["burst", "cool", "turbo", "safe", "back", "joy"]:
		c[k] = maxi(int(c[k]) - 1, 0)
	if c.hop > 0:
		c.hop -= 1
		if c.hop == 0:
			play("seat")
			c.hv += Vector2(0, 3)
	c.sq *= 0.86
	c.hv += -c.head * 0.13                                  # the head comes after the car
	c.hv *= 0.84
	c.head = (c.head + c.hv).limit_length(17.0)
	c.spark = maxi(int(c.spark) - 1, 0)
	if s.clock < PLAY and c.v.length() > 2.0 and rand_int(0, 34) == 0:
		c.spark = 9

## All the pairs are looked at first; only then the hits count, so nobody is served before the others.
func _meet() -> void:
	var hits := []
	for i in s.cars.size():
		for j in i:
			var a: Dictionary = s.cars[i]
			var b: Dictionary = s.cars[j]
			var d: Vector2 = b.p - a.p
			var gap := d.length()
			if gap >= R * 2.0:
				continue
			var n := d / gap if gap > 0.1 else Vector2.RIGHT
			var push := (R * 2.0 - gap) * 0.5
			a.p -= n * push
			b.p += n * push
			var va: float = a.v.dot(n)
			var vb: float = -b.v.dot(n)
			var hard := va + vb
			if hard <= 0.0:
				continue
			if s.clock > PLAY:
				_clink(i, j, n)
				continue
			a.v -= n * hard * 1.0
			b.v += n * hard * 1.0
			if hard < 1.6:
				continue
			a.sq = 1.0
			b.sq = 1.0
			a.from = n
			b.from = -n
			a.hv += n * minf(hard, 7.0) * 0.8
			b.hv -= n * minf(hard, 7.0) * 0.8
			hits.append([i, j, n, va, vb, hard])
	for h in hits:
		var n: Vector2 = h[2]
		var nose_i: bool = _way(h[0]).dot(n) > 0.7
		var nose_j: bool = _way(h[1]).dot(-n) > 0.7
		var mid: Vector2 = _screen((s.cars[h[0]].p + s.cars[h[1]].p) * 0.5, 26.0)
		s.hold = maxi(int(s.hold), 3 if h[5] < 5.0 else 6)
		for q in 6:
			s.bits.append({"x": mid.x, "y": mid.y, "vx": rand_float(-5, 5), "vy": rand_float(-6, -1), "t": 0, "c": q % 3})
		if nose_i and nose_j or not nose_i and not nose_j:
			play("bounce")
			if nose_i and nose_j:                           # nose against nose: well apart
				s.cars[h[0]].v -= n * 2.6
				s.cars[h[1]].v += n * 2.6
			continue
		if nose_i and h[3] > 0.8:
			_score(h[0], h[1], n, h[5], mid)
		elif nose_j and h[4] > 0.8:
			_score(h[1], h[0], -n, h[5], mid)
		else:
			play("bounce")

func _way(i: int) -> Vector2:
	return _look(s.cars[i].h) * (-1.0 if s.cars[i].back > 0 else 1.0)

func _score(i: int, j: int, n: Vector2, hard: float, mid: Vector2) -> void:
	var a: Dictionary = s.cars[i]
	var b: Dictionary = s.cars[j]
	play("crash" if hard > 5.0 else "bump")
	if i >= s.heroes.size() or j >= s.heroes.size():        # an empty car is only in the way
		return
	if b.safe > 0:
		return
	var behind: bool = _look(b.h).dot(n) > 0.6 and b.back == 0
	var worth := 100 if behind else 50
	worth += 10 * int(clampf((hard - 3.5) * 1.1, 0.0, 5.0))
	a.row = a.row + 1 if a.last == j else 1
	a.last = j
	if a.row >= 3 and s.heroes.size() > 2:                                          # always the same one: change over
		worth = 0
	a.points += worth
	a.gave += 1
	b.took += 1
	b.safe = 95
	b.v += n * 1.6
	a.joy = 50
	s.pops.append({"x": mid.x, "y": mid.y - 110.0, "t": 0, "n": worth, "who": i, "at": mid})
	if behind:
		b.hop = 38
		b.back = 38 + 120
		b.v += n * 1.4
		play("jump")

func _the_plate() -> void:
	var p: Dictionary = s.plate
	p.t += 1
	if s.clock >= PLAY - 60:
		p.on = false
		return
	if not p.on:
		if p.t > 150:
			var at := Vector2(rand_float(140, LONG - 140), rand_float(80, DEEP - 80))
			var room := true
			for c in s.cars:
				room = room and c.p.distance_to(at) > 130.0
			if room:
				p.p = at
				p.on = true
				p.t = 0
				play("plate")
		return
	if p.t < 30 or s.clock < 90:
		return
	for q in s.heroes.size():
		var i: int = (q + int(s.t)) % s.heroes.size()
		if s.cars[i].hop == 0 and s.cars[i].p.distance_to(p.p) < 44.0:
			s.cars[i].turbo = 42
			p.on = false
			p.t = 0
			play("turbo")
			return

# ---------------------------------------------------------------- the power fails

## Who looks best at somebody rolls on until he touches him.
func _dark() -> void:
	play("down")
	var least := 1e9
	for q in s.heroes.size():
		var i: int = (q + int(s.luck)) % s.heroes.size()
		s.cars[i].back = 0
		s.cars[i].hop = 0
		for j in s.heroes.size():
			if i == j:
				continue
			var d: Vector2 = s.cars[j].p - s.cars[i].p
			var off := absf(angle_difference(s.cars[i].h, d.angle())) + d.length() * 0.0006
			if off < least and s.cars[i].v.length() > 0.8:
				least = off
				s.kiss = [i, j]
	for c in s.cars:
		c.v = c.v.limit_length(3.0)

func _roll(i: int) -> void:
	var c: Dictionary = s.cars[i]
	c.gas = false
	if s.kiss.size() == 2 and s.done < 0 and i == s.kiss[0]:
		var to: Dictionary = s.cars[s.kiss[1]]
		var d: Vector2 = to.p - c.p
		var left := maxf(d.length() - R * 2.0, 0.0) + 3.0
		c.h += clampf(angle_difference(c.h, d.angle()), -0.03, 0.03)
		var time := maxf(104.0 - (s.clock - PLAY), 1.0)
		c.v = c.v.lerp(d.normalized() * minf(2.0 * left / time * 0.62 + 0.12, 6.0), 0.2)
		if s.clock - PLAY > 100:
			c.v = d.normalized() * minf(left, 4.0)
	else:
		c.v *= 0.955
	_walls(c)

func _clink(i: int, j: int, n: Vector2) -> void:
	var a: int = i
	var b: int = j
	if s.kiss.size() == 2 and s.done < 0 and (s.kiss[0] == i and s.kiss[1] == j or s.kiss[0] == j and s.kiss[1] == i):
		if s.clock - PLAY < 40:                             # they stand close already: first a little apart
			s.cars[i].v = -n * 0.9
			s.cars[j].v = n * 0.9
			return
		a = s.kiss[0]
		b = s.kiss[1]
		s.done = s.clock
		s.cars[a].points += 250
		s.cars[a].joy = 60
		s.cars[a].v = Vector2.ZERO
		s.cars[b].v *= 0.2
		var mid := _screen((s.cars[a].p + s.cars[b].p) * 0.5, 26.0)
		s.pops.append({"x": mid.x, "y": mid.y - 110.0, "t": 0, "n": 250, "who": a, "at": mid})
		play("clink")
		return
	s.cars[i].v *= 0.5
	s.cars[j].v *= 0.5

func _finish() -> void:
	var top := -1
	for i in s.heroes.size():
		top = maxi(top, s.cars[i].points)
	for i in s.heroes.size():
		if s.cars[i].points == top:
			s.best.append(i)
	for c in s.cars:
		c.v = Vector2.ZERO
	play("cheer")

# ---------------------------------------------------------------- the automatic players

func bot(p: int) -> int:
	return _think(p)

func _think(i: int) -> int:
	var c: Dictionary = s.cars[i]
	var own: int = i * 97 + int(s.luck)
	var mood := int(s.clock / 70) * 5 + own
	if s.clock < 44 + int(24.0 * Kit.noise(own)) or c.hop > 0:
		return 0
	var to := -1
	var least := 1e9
	for j in s.heroes.size():
		var o: Dictionary = s.cars[j]
		if j == i:
			continue
		var far: float = c.p.distance_to(o.p) + 260.0 * Kit.noise(mood + j * 3) + 1.5 * o.safe
		if c.last == j and c.row >= 2 and s.heroes.size() > 2:
			far += 600.0
		if far < least:
			least = far
			to = j
	var o: Dictionary = s.cars[to]
	var ahead := _look(o.h)
	var d: Vector2 = o.p - c.p
	var goal: Vector2 = o.p + o.v * 9.0
	var front: bool = ahead.dot(d.normalized()) < -0.35     # he would meet the nose: a way round
	var patient := 0.2 + 0.4 * Kit.noise(own + 7)
	if s.players == 1 and i == 1:
		patient = 1.0
	var aimed: bool = ahead.dot(d.normalized()) < -0.6 and d.length() < 360.0 and Kit.noise(mood + 11) < 0.55
	if aimed:                                               # he comes straight at him: show him the nose
		goal = o.p
	elif front and (Kit.noise(mood + 2) < patient or d.length() < 130.0 and s.t % 200 < 120):
		var side := 1.0 if ahead.cross(-d) > 0.0 else -1.0
		goal = o.p + ahead.orthogonal() * -side * 120.0 - ahead * 40.0
	if not aimed and s.plate.on and c.p.distance_to(s.plate.p) < 230.0 and Kit.noise(mood + 4) < 0.5:
		goal = s.plate.p
	if not aimed and s.cars[to].safe > 24 and d.length() < 270.0:         # it would not count now: some room first
		goal = c.p * 2.0 - o.p + Vector2(0, 90.0 * (Kit.noise(mood + 6) - 0.5))
	goal = goal.clamp(Vector2(R, R), Vector2(LONG - R, DEEP - R))
	var way: Vector2 = goal - c.p
	if c.back > 0 and Kit.noise(mood + 9) < 0.45:           # some of them understand it
		way = -way
	var out := 0
	if absf(way.x) > absf(way.y) * 0.4:
		out |= Kit.RIGHT if way.x > 0.0 else Kit.LEFT
	if absf(way.y) > absf(way.x) * 0.4:
		out |= Kit.DOWN if way.y > 0.0 else Kit.UP
	var straight := absf(angle_difference(c.h, d.angle())) < 0.35
	if straight and d.length() < 210.0 and c.cool == 0 and not front:
		return out | (Kit.PUNCH if s.t % 2 == 0 else 0)
	if absf(angle_difference(c.h, way.angle())) > 1.5 and c.back == 0:
		return out
	if d.length() < 112.0 and c.v.length() < 1.0 and s.t % 60 < 24 and not aimed:      # stuck: around it
		return Kit.UP if c.p.y > DEEP * 0.5 else Kit.DOWN
	return out | Kit.PUNCH

# ---------------------------------------------------------------- drawing

func _night() -> float:
	var four := Kit.ease_io(Kit.span(s.clock, 860, 960)) if s.heroes.size() == 4 else 0.0
	var fail := Kit.ease_io(Kit.span(s.clock, PLAY, PLAY + 40)) * 0.75
	var again := Kit.ease_io(Kit.span(s.clock, PLAY + ROLL, PLAY + ROLL + 25))
	return maxf(four, fail) * (1.0 - again)

func draw(c: CanvasItem) -> void:
	var night := _night()
	_hall(c, night)
	if night > 0.0:
		c.draw_rect(Rect2(0, 0, Kit.W, Kit.H), Color(0.05, 0.04, 0.2, 0.66 * night))
	_net(c, night)
	var lamp := night if s.clock < PLAY else night * (1.0 - Kit.span(s.clock, PLAY + 20, PLAY + 110))
	if lamp > 0.0 and s.heroes.size() == 4:
		for car in s.cars:
			_beam(c, car, lamp)
	var order := range(s.cars.size())
	order.sort_custom(func(a, b): return s.cars[a].p.y < s.cars[b].p.y)
	for i: int in order:
		_car(c, i, night)
	_front(c, night)
	for b in s.bits:
		c.draw_circle(Vector2(b.x, b.y), 5.0 * (1.0 - b.t / 26.0) + 1.0, [Color("fff3c4"), Color("ffcf3a"), Color.WHITE][b.c])
	for p in s.pops:
		Kit.burst(c, p.at, p.t, 34.0 + 0.3 * p.n, Color("fff3c4"), int(p.x))
		var up := Kit.ease_out(Kit.span(p.t, 0, 22))
		var col: Color = Color(0.8, 0.8, 0.85) if p.n == 0 else Hero.CLOTH[p.who].lightened(0.4)
		Kit.text(c, "+%d" % p.n if p.n > 0 else "0", Vector2(p.x, p.y - 26.0 * up), 24 + int(minf(p.n, 170) / 9.0), Color(col, 1.0 - Kit.span(p.t, 38, 54)))
	if s.t < 110:
		for i in s.heroes.size():
			var tip := _screen(s.cars[i].p, 146.0 + 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[i])
	if s.clock > PLAY + ROLL:
		for i in s.best:
			Kit.burst(c, _screen(s.cars[i].p, 168.0), (s.t + i * 5) % 28, 46.0, Hero.CLOTH[i].lightened(0.15), i)

## The floor of the fair: steel plates, a rubber edge, a rail with lamps. The river stays behind it.
func _hall(c: CanvasItem, night: float) -> void:
	for x in [14.0, 946.0]:                                 # posts that carry the net
		c.draw_rect(Rect2(x - 8, 66, 16, 280), Kit.INK)
		c.draw_rect(Rect2(x - 5, 66, 10, 280), Color("e8574a"))
		for q in 7:
			c.draw_rect(Rect2(x - 5, 76 + q * 40, 10, 18), Color("fff4e0"))
	c.draw_rect(Rect2(0, 298, 960, 44), Kit.INK)            # the back rail
	for q in 24:
		c.draw_rect(Rect2(q * 40, 302, 40, 24), Color("e8574a") if q % 2 == 0 else Color("fff4e0"))
	c.draw_rect(Rect2(0, 302, 960, 5), Color(1, 1, 1, 0.35))
	c.draw_rect(Rect2(0, 326, 960, 12), Color("2f2a3c"))
	c.draw_rect(Rect2(0, 340, 960, 166), Color("7a8496"))
	for y in 5:                                             # plates in perspective, with rivets and scratches
		var y0 := 342.0 + 160.0 * y / 5.0
		for x in 9:
			var x0 := 110.0 * x - 40.0 + 55.0 * (y % 2)
			var tone := 0.09 * Kit.noise(x + y * 11)
			c.draw_rect(Rect2(x0 + 1, y0 + 1, 108, 30), Color("7f8a9d").lightened(tone))
			c.draw_line(Vector2(x0 + 2, y0 + 2), Vector2(x0 + 107, y0 + 2), Color(1, 1, 1, 0.22), 2.0)
			for k in 2:
				c.draw_circle(Vector2(x0 + 8 + 92 * k, y0 + 8), 2.2, Color("566074"))
				c.draw_circle(Vector2(x0 + 8 + 92 * k, y0 + 24), 2.2, Color("566074"))
			if Kit.noise(x * 3 + y) > 0.5:
				var sx := x0 + 20.0 + 50.0 * Kit.noise(x + y * 5)
				c.draw_line(Vector2(sx, y0 + 12), Vector2(sx + 34, y0 + 19), Color(1, 1, 1, 0.16), 2.0)
	var p: Dictionary = s.plate                             # the bright plate
	if p.on:
		var at := _screen(p.p)
		var glow := 0.5 + 0.5 * sin(s.t * 0.16)
		var big := Kit.overshoot(Kit.span(p.t, 0, 16))
		c.draw_set_transform(at, 0.0, Vector2(big, big * FLAT))
		c.draw_circle(Vector2.ZERO, 58.0 + 6.0 * glow, Color(1.0, 0.93, 0.45, 0.35))
		Kit.box(c, Rect2(-42, -42, 84, 84), Color("ffd23f").lightened(0.3 * glow))
		c.draw_colored_polygon(PackedVector2Array([Vector2(6, -34), Vector2(-20, 6), Vector2(-2, 6), Vector2(-8, 34), Vector2(20, -8), Vector2(2, -8)]), Kit.INK)
		c.draw_set_transform(Vector2.ZERO)
	for q in 17:                                            # lamps on the rail, they go on and off slowly
		var on := (0.6 + 0.4 * sin(s.t * 0.07 + q * 1.3)) * (1.0 - night)
		var tone: Color = [Color("ffd23f"), Color("7fe3ff"), Color("ff7a9c")][q % 3]
		c.draw_circle(Vector2(20.0 + 57.5 * q, 298), 13.0, Color(tone, 0.3 * on))
		Kit.disc(c, Vector2(20.0 + 57.5 * q, 298), 6.5, tone.darkened(0.6).lerp(tone.lightened(0.3), on), 2.5)

func _net(c: CanvasItem, night: float) -> void:
	var col := Color(Kit.INK.lerp(Color("aab4d8"), night), 0.42)
	for q in 6:
		var y := _screen(Vector2(0, DEEP * q / 5.0), NET).y
		c.draw_line(Vector2(0, y), Vector2(960, y), col, 1.6 + 0.3 * q)
	for q in 13:
		var x := 80.0 * q
		var a := _screen(Vector2.ZERO, NET).y
		var b := _screen(Vector2(0, DEEP), NET).y
		c.draw_line(Vector2(480 + (x - 480) * 0.93, a), Vector2(480 + (x - 480) * 1.08, b), col, 1.6)

func _front(c: CanvasItem, night: float) -> void:
	var dim := 1.0 - 0.55 * night
	c.draw_rect(Rect2(0, 500, 960, 40), Kit.INK)
	for q in 24:
		var tone := Color("e8574a") if q % 2 == 0 else Color("fff4e0")
		c.draw_rect(Rect2(q * 40, 512, 40, 28), Color(tone.r * dim, tone.g * dim, tone.b * dim))
	c.draw_rect(Rect2(0, 503, 960, 9), Color("3a3448"))
	c.draw_rect(Rect2(0, 503, 960, 3), Color("6a6280"))

## A place on a car: ahead, to its right, up.
func _at(car: Dictionary, x: float, y: float, z: float, h: float) -> Vector2:
	var p: Vector2 = car.p + Vector2(cos(h) * x - sin(h) * y, sin(h) * x + cos(h) * y)
	return _screen(p, z)

func _beam(c: CanvasItem, car: Dictionary, lamp: float) -> void:
	var h: float = car.h
	for side in [-1.0, 1.0]:
		for layer in 3:
			var far := 250.0 - 50.0 * layer
			var wide := 62.0 - 12.0 * layer
			var a := _at(car, 50, 22 * side - 5, 14, h)
			var b := _at(car, 50, 22 * side + 5, 14, h)
			var d := _at(car, 50 + far, 30 * side + wide, 0, h)
			var e := _at(car, 50 + far, 30 * side - wide, 0, h)
			c.draw_colored_polygon(PackedVector2Array([a, b, d, e]), Color(1.0, 0.93, 0.6, 0.13 * lamp))

## The shape of a car from above, pressed in where the blow came from.
func _shape(car: Dictionary, size: float, z: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var h: float = car.h
	var dent: Vector2 = car.from.rotated(-h)
	for q in 16:
		var a := TAU * q / 16.0
		var x := signf(cos(a)) * pow(absf(cos(a)), 0.62) * 54.0 * size
		var y := signf(sin(a)) * pow(absf(sin(a)), 0.62) * 37.0 * size
		if x > 0.0:                                         # a rounder nose
			y *= 1.0 - 0.14 * x / 54.0
		var hit := maxf(Vector2(x, y).normalized().dot(dent), 0.0)
		var p: Vector2 = Vector2(x, y) - dent * 17.0 * car.sq * hit * hit
		out.append(_at(car, p.x, p.y, z, h))
	return out

func _stack(c: CanvasItem, car: Dictionary, size: float, from: float, to: float, col: Color) -> void:
	var z := from
	while z < to:
		c.draw_colored_polygon(_shape(car, size, z), col)
		z += 4.5
	c.draw_colored_polygon(_shape(car, size, to), col)

func _car(c: CanvasItem, i: int, night: float) -> void:
	var car: Dictionary = s.cars[i]
	var empty: bool = i >= s.heroes.size()
	var col: Color = EMPTY if empty else Hero.CLOTH[i]
	var trim: Color = Color("8d86a0") if empty else Hero.TRIM[i]
	if night > 0.0:
		col = col.darkened(0.18 * night)
	var h: float = car.h
	var away := sin(h) < 0.0                                # its nose looks to the back of the picture
	Kit.shadow(c, _screen(car.p) + Vector2(0, 4), 130.0)
	if car.safe > 0 and s.clock < PLAY:                     # he cannot be hit now: a pale ring
		c.draw_set_transform(_screen(car.p), 0.0, Vector2(1.0, FLAT))
		c.draw_arc(Vector2.ZERO, 74.0, 0, TAU, 36, Color(1, 1, 1, 0.5 * Kit.span(car.safe, 0, 20)), 5.0)
		c.draw_set_transform(Vector2.ZERO)
	if away:
		_lights(c, car, night)
	else:
		_pole(c, car, trim)
	_stack(c, car, 1.17, 3, 17, Kit.INK)                    # rubber
	_stack(c, car, 1.11, 6, 15, Color("4a4458"))
	c.draw_polyline(_shape(car, 1.11, 16), Color("7a7390"), 2.5)
	_stack(c, car, 1.03, 16, 36, Kit.INK)
	_stack(c, car, 0.97, 18, 34, col.darkened(0.22))
	c.draw_colored_polygon(_shape(car, 0.97, 35), col)
	var stripe := PackedVector2Array([_at(car, 50, -9, 35.5, h), _at(car, 50, 9, 35.5, h), _at(car, 14, 11, 35.5, h), _at(car, 14, -11, 35.5, h)])
	c.draw_colored_polygon(stripe, trim)
	# the hole with the seat
	var hole := PackedVector2Array()
	for q in 12:
		var a := TAU * q / 12.0
		hole.append(_at(car, -14 + cos(a) * 27.0, sin(a) * 24.0, 35.5, h))
	Kit.shape(c, hole, Color("2f2a3c"), 3.0)
	if not away:
		_lights(c, car, night)
	var rest := [_at(car, -36, -18, 34, h), _at(car, -36, 18, 34, h), _at(car, -40, 16, 66, h), _at(car, -40, -16, 66, h)]
	if not away:                                            # the back of the seat is behind him
		Kit.shape(c, PackedVector2Array(rest), trim.darkened(0.15), 3.0)
	if not empty:
		_driver(c, i, h)
	elif true:
		c.draw_polyline(PackedVector2Array([_at(car, 4, -11, 46, h), _at(car, 8, 0, 49, h), _at(car, 4, 11, 46, h)]), Kit.INK, 7.0)
	if away:
		Kit.shape(c, PackedVector2Array(rest), trim.darkened(0.15), 3.0)
		_pole(c, car, trim)
	if car.turbo > 0 or car.burst > 6:                      # wind behind it
		for q in 4:
			var y := -30.0 + 20.0 * q
			var way := -1.0 if car.back > 0 else 1.0
			c.draw_line(_at(car, -66 * way, y, 14, h), _at(car, (-100 - 40 * Kit.noise(q + int(s.t / 3))) * way, y, 14, h), Color(1, 1, 1, 0.75) if car.turbo == 0 else Color("ffe36b"), 4.5)

func _lights(c: CanvasItem, car: Dictionary, night: float) -> void:
	var h: float = car.h
	for side in [-1.0, 1.0]:
		var at := _at(car, 50, 22 * side, 25, h)
		Kit.disc(c, at, 7.5, Color("fff6c8") if s.clock < PLAY + 60 or s.clock > PLAY + ROLL else Color("b8b090"), 3.0)
		if side > 0.0:                                      # this one squints
			c.draw_line(at + Vector2(-7, -3), at + Vector2(7, -1), Kit.INK, 5.0)
		if night > 0.3 and s.clock < PLAY:
			c.draw_circle(at, 15.0, Color(1.0, 0.95, 0.6, 0.3))

func _pole(c: CanvasItem, car: Dictionary, trim: Color) -> void:
	var h: float = car.h
	var low := _at(car, -47, 0, 34, h)
	var lean: Vector2 = car.v * -2.0
	var top := _screen(car.p + _look(h) * -47.0 + lean, NET)
	c.draw_line(low, top, Kit.INK, 6.5)
	c.draw_line(low, top, Color("cfd8de"), 3.0)
	Kit.disc(c, top, 5.0, trim, 2.5)
	if car.spark > 0 or s.clock > PLAY and s.clock < PLAY + 90 and int(s.clock) % 30 < 5:
		var big := 1.0 if s.clock < PLAY else 0.6
		for q in 5:
			var a := TAU * Kit.noise(q + int(s.t / 3) * 7)
			var out := top + Vector2(cos(a), sin(a) * 0.7) * (12.0 + 12.0 * Kit.noise(q * 3 + int(s.t))) * big
			c.draw_line(top, out, Color("fff6b0"), 3.0)
			c.draw_circle(out, 2.6 * big, Color("ffcf3a"))
		c.draw_circle(top, 6.0 * big, Color.WHITE)

func _driver(c: CanvasItem, i: int, car_h: float) -> void:
	var car: Dictionary = s.cars[i]
	var cloth: Color = Hero.CLOTH[i]
	var trim: Color = Hero.TRIM[i]
	var skin := Color("d9a074")
	var h := car_h
	var up := 0.0
	var air := 0.0
	if car.back > 0:                                        # out of the seat, a moment in the air, the wrong way round
		var u: float = 1.0 - car.hop / 38.0
		air = 1.0 if car.hop > 0 else 0.0
		up = 78.0 * pow(sin(minf(u, 1.0) * PI), 0.55) if car.hop > 0 else 0.0
		h += PI * Kit.ease_io(Kit.span(u, 0.25, 0.8))
	elif s.clock < PLAY and car.gas:
		up = 1.5 * absf(sin(s.t * 0.4 + i))
	var win: bool = s.clock > PLAY + ROLL and i in s.best
	var lost: bool = s.clock > PLAY + ROLL and not win
	if win:
		up = 7.0 * absf(sin(s.t * 0.16))
	var body := {"p": car.p + _look(car_h) * -16.0}
	var hip := _at(body, 0, 0, 34 + up, h)
	var chest: Vector2 = _at(body, 2, 0, 66 + up, h) + car.head * Vector2(0.4, 0.2)
	var head: Vector2 = _at(body, 5, 0, 97 + up, h) + car.head * Vector2(1.0, 0.5)
	if air > 0.0:                                           # legs in the air
		for f in [-1.0, 1.0]:
			var knee := _at(body, 14, 13 * f, 26 + up, h)
			var foot := _at(body, 20, 17 * f, 6 + up + 5.0 * sin(s.t * 0.6 + f), h)
			Kit.limb(c, hip, knee, 12.0, 10.0, cloth.darkened(0.35))
			Kit.limb(c, knee, foot, 9.0, 8.0, trim)
	var hands := []
	for f in [-1.0, 1.0]:
		var grip := _at(body, 27, 9 * f, 51 + up, h)
		if win:
			grip = head + Vector2((26.0 + 4.0 * sin(s.t * 0.2)) * f, -34.0 + 7.0 * sin(s.t * 0.26 + f))
		elif air > 0.0:
			grip = chest + Vector2(40.0 * f, -22.0 + 8.0 * sin(s.t * 0.7 + f))
		elif car.joy > 0 and f > 0.0:
			grip = head + Vector2(20.0, -32.0 + 6.0 * sin(s.t * 0.4))
		elif lost:
			grip = _at(body, 12, 24 * f, 40, h)
		hands.append([_at(body, 0, 15 * f, 74 + up, h) + car.head * Vector2(0.4, 0.2), grip])
	hands.sort_custom(func(a, b): return a[0].y < b[0].y)
	_arm(c, hands[0], skin.darkened(0.12), trim.darkened(0.15))
	if not win and air == 0.0 and sin(h) < 0.0:
		_wheel(c, body, h)
	Kit.limb(c, hip, chest, 17.0, 20.0, cloth)
	Kit.limb(c, chest + Vector2(0, -8), head, 7.0, 7.0, skin)
	var wind := sin(s.t * 0.17 + i) * 4.0
	var behind := -_look(h)
	for q in 2:
		var root := head + Vector2(behind.x * 14.0, behind.y * 5.0 - 5.0)
		var tail := PackedVector2Array([root, root + Vector2(behind.x * 14.0 + 3.0 * q, 6 + 5 * q - wind * 0.3), root + Vector2(behind.x * 27.0 + 5.0 * q, 13 + 8 * q - wind)])
		if sin(h) >= 0.0:
			c.draw_polyline(tail, Kit.INK, 8.0)
			c.draw_polyline(tail, trim, 4.0)
	Kit.disc(c, head, 18.0, skin)
	c.draw_line(head + Vector2(-17, -6), head + Vector2(17, -6), trim, 7.0)
	if sin(h) < 0.0:
		for q in 2:
			var root := head + Vector2(behind.x * 12.0, -4.0)
			var tail := PackedVector2Array([root, root + Vector2(behind.x * 14.0 + 5.0 * q - 2.0, 8 + 4 * q - wind * 0.3), root + Vector2(behind.x * 22.0 + 10.0 * q - 5.0, 19 + 5 * q - wind)])
			c.draw_polyline(tail, Kit.INK, 8.0)
			c.draw_polyline(tail, trim, 4.0)
	_face(c, head, h, "win" if win or car.joy > 0 else "sad" if lost else "ooh" if car.back > 0 or car.sq > 0.3 else "hunt")
	if not win and air == 0.0 and sin(h) >= 0.0:
		_wheel(c, body, h)
	_arm(c, hands[1], skin, trim)

func _wheel(c: CanvasItem, body: Dictionary, h: float) -> void:
	var ring := PackedVector2Array()
	for q in 13:
		var a := TAU * q / 12.0
		ring.append(_at(body, 25 + 4.0 * sin(a), 13.0 * cos(a), 47 + 9.0 * sin(a), h))
	c.draw_polyline(ring, Kit.INK, 6.0)

func _arm(c: CanvasItem, a: Array, skin: Color, trim: Color) -> void:
	var elbow: Vector2 = (a[0] + a[1]) * 0.5 + Vector2(0, 8)
	Kit.limb(c, a[0], elbow, 9.0, 8.0, skin)
	Kit.limb(c, elbow, a[1], 8.0, 7.0, skin)
	Kit.disc(c, a[1], 10.0, trim)

## Eyes on a round head: they go round with it, and from behind there is nothing to see.
func _face(c: CanvasItem, head: Vector2, h: float, mood: String) -> void:
	for q in [-1.0, 1.0]:
		var a: float = h + q * 0.5
		if sin(a) < -0.42:
			continue
		var e := head + Vector2(cos(a) * 13.0, 2.0 + sin(a) * 2.0)
		if mood == "win":
			c.draw_arc(e + Vector2(0, 2), 4.2, PI, TAU, 8, Kit.INK, 2.8)
			continue
		var r := 5.4 if mood == "ooh" else 4.2
		c.draw_circle(e, r + 1.5, Kit.INK)
		c.draw_circle(e, r, Color.WHITE)
		c.draw_circle(e + Vector2(cos(h) * 1.8, 1.4 if mood == "sad" else 0.4), 1.9, Kit.INK)
		if mood == "hunt":
			c.draw_line(e + Vector2(-5, -5.0 - 1.5 * q), e + Vector2(5, -5.0 + 1.5 * q), Kit.INK, 2.6)
	if sin(h) < -0.3:
		return
	var mouth := head + Vector2(cos(h) * 11.0, 10.0)
	if mood == "ooh":
		c.draw_circle(mouth, 3.6, Kit.INK)
	elif mood == "win":
		c.draw_circle(mouth, 4.8, Kit.INK)
		c.draw_circle(mouth + Vector2(0, 1), 2.8, Color("e8495f"))
	elif mood == "sad":
		c.draw_arc(mouth + Vector2(0, 3), 4.0, PI, TAU, 8, Kit.INK, 2.4)
	else:
		c.draw_line(mouth + Vector2(-4, 0), mouth + Vector2(4, -1), Kit.INK, 2.6)

func make_sounds() -> Dictionary:
	return {
		"horn": Synth.mix([Synth.tone(330, 330, 0.6, 0.25, "square", 0.02), Synth.tone(415, 415, 0.6, 0.2, "square", 0.02)]),
		"hum": Synth.tone(72, 70, 0.44, 0.09, "saw", 0.12),
		"burst": Synth.mix([Synth.tone(120, 260, 0.2, 0.22, "saw"), Synth.hiss(0.12, 0.15, 0.3)]),
		"turbo": Synth.mix([Synth.tone(180, 900, 0.5, 0.25, "saw"), Synth.hiss(0.4, 0.25, 0.2)]),
		"plate": Synth.after(Synth.tone(880, 880, 0.08, 0.16, "square"), Synth.tone(1320, 1320, 0.14, 0.16, "square"), 0.08),
		"wall": Synth.tone(110, 60, 0.12, 0.35),
		"bump": Synth.mix([Synth.tone(170, 60, 0.2, 0.55), Synth.hiss(0.06, 0.3, 0.4)]),
		"crash": Synth.mix([Synth.tone(150, 45, 0.3, 0.7), Synth.hiss(0.16, 0.5, 0.25), Synth.tone(620, 500, 0.12, 0.14, "square")]),
		"bounce": Synth.mix([Synth.tone(90, 210, 0.16, 0.45), Synth.tone(210, 120, 0.1, 0.2)]),
		"jump": Synth.after(Synth.tone(300, 1100, 0.32, 0.22), Synth.tone(1000, 420, 0.3, 0.16), 0.32),
		"seat": Synth.mix([Synth.tone(200, 80, 0.14, 0.45), Synth.tone(700, 560, 0.08, 0.14, "triangle")]),
		"down": Synth.mix([Synth.tone(220, 34, 1.4, 0.35, "saw", 0.02), Synth.hiss(0.2, 0.2, 0.4)]),
		"clink": Synth.mix([Synth.tone(2093, 2093, 0.5, 0.26, "triangle"), Synth.tone(3136, 3136, 0.4, 0.16)]),
		"cheer": Synth.after(Synth.mix([Synth.tone(523, 523, 0.2, 0.24, "square"), Synth.tone(659, 659, 0.2, 0.2, "square")]), Synth.mix([Synth.tone(784, 784, 0.8, 0.24, "square"), Synth.tone(1047, 1047, 0.8, 0.18, "square"), Synth.hiss(0.8, 0.12, 0.4)]), 0.2),
	}
