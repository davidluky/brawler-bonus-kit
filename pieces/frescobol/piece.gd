extends "res://kit/piece.gd"
## DO NOT DROP IT, a party game for one to four friends. Frescobol under the arches of Rio: two rackets, one ball, no net.
## Storyboard
##   0 s     A patch of beach in the middle of the street, two towels, a parasol. An arrow over each head. The first ball goes up.
##   Strike  A ring closes round the place where the ball will be. Any button strikes: exactly on time the ball flies flat and
##           fast with a crack of wood, worth 2. A little early or late: a high, easy one, worth 1.
##   Series  The number over the sand grows, the flights get shorter, the ball glows, then smokes, then burns.
##   Drop    It bounces past him, everybody else laughs, he runs after it, comes back and serves. It costs three points.
##   7 s     The ball flies into the parasol, the parasol shakes, and the ball comes out on the other side with a sun hat on.
##   Three   In a triangle. A gust of wind turns the round the other way, arrows on the sand show it.
##   Four    Two pairs, two balls. Now and then the balls meet in the air, crack, and change places.
##   19 s    The last strike goes straight up, burning like a comet, out of the picture. Everybody looks up. One, two, three:
##           it comes down again, and the one who meets it best has won the last points.
const PLAY := 1140              # from here on the next strike is the last one
const ENDING := 150
const UP := 170                 # how long the last ball is in the air
const HIT := Vector2(112.0, 150.0)
const SHADE := Vector2(604.0, 364.0)     # the parasol
const HAT_AT := 400
const WINDS := [430, 800]
const SWAPS := [330, 560, 760, 960]
const PLACES := {2: [Vector2(236, 424), Vector2(724, 424)], 3: [Vector2(180, 440), Vector2(452, 374), Vector2(790, 440)],
		4: [Vector2(286, 380), Vector2(724, 380), Vector2(122, 470), Vector2(838, 470)]}
const TEAM := [Color("ffd23f"), Color("6fe3ff")]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Do not drop it", "city": "rio", "seconds": 26, "versus": true, "players": 4}

func start() -> void:
	s.luck = rand_int(0, 9999)
	if s.players == 1:
		s.rival = 0
		s.heroes.append(Hero.make(1, 700.0, 424.0, -1))
	var n: int = s.heroes.size()
	s.me = []
	for i in n:
		var place: int = (i + int(s.luck)) % n
		var at: Vector2 = PLACES[n][place]
		var h: Dictionary = s.heroes[i]
		h.x = at.x
		h.y = at.y
		h.dir = 1 if at.x < 460.0 else -1
		s.me.append({"place": place, "x": at.x, "go": at.x, "old": 0, "lock": 0, "points": 0, "laugh": 0, "sad": 0, "err": 99, "run": 0})
	s.balls = []
	for b in (2 if n == 4 else 1):
		var crew := []
		for q in n:
			for i in n:
				if s.me[i].place == q and (n < 4 or q / 2 == b):
					crew.append(i)
		if rand_int(0, 1) == 1 and n < 4:
			crew.reverse()
		s.balls.append({"st": "serve", "t": -70 - 16 * b, "long": 60, "crew": crew, "from": crew[0], "to": crew[1], "way": 1, "x0": 0.0, "y0": 0.0, "z0": 0.0, "x1": 0.0, "y1": 0.0,
			"high": 0.0, "fast": false, "rally": 0, "hat": 0, "best": 0, "id": b * 500, "look": b, "worth": 0})
	s.hats = 0
	s.swap = 0
	s.gust = 0
	s.pops = []
	s.dust = []
	s.hold = 0
	s.over = -1
	s.best = []
	s.longest = 0
	_count()

func _count() -> void:
	for i in s.players:
		s.score[i] = s.me[i].points
	if s.players == 1:
		s.rival = s.me[1].points

func tick(inputs: Array) -> void:
	if s.hold > 0:
		s.hold -= 1
		s.t -= 1
		return
	s.gust = maxi(int(s.gust) - 1, 0)
	if s.heroes.size() == 3 and s.t in WINDS:
		s.gust = 80
		for b in s.balls:
			b.way = -b.way
		play("wind")
	if s.balls.size() == 2 and s.t in SWAPS:
		s.swap = 1
	for i in s.heroes.size():
		var hand: int = inputs[i] if i < s.players else _think(i)
		_player(i, hand & (Kit.PUNCH | Kit.KICK | Kit.JUMP | Kit.GUARD))
	for b in s.balls:
		_ball(b)
	if s.swap > 0:
		_meet()
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 46)
	for d in s.dust:
		d.t += 1
		d.x += d.vx
		d.vx *= 0.92
	s.dust = s.dust.filter(func(d): return d.t < 30)
	if s.over < 0 and s.balls.all(func(b): return b.st == "done"):
		s.over = s.t
	if s.over >= 0 and s.t - s.over == 34:
		_decide()
	_count()

func _decide() -> void:
	var top := -1
	for m in s.me:
		top = maxi(top, m.points)
	for i in s.heroes.size():
		if s.me[i].points == top:
			s.best.append(i)
			Hero.cheer(s.heroes[i])
	play("cheer")

func finished() -> bool:
	return s.over >= 0 and s.t - s.over >= ENDING

# ---------------------------------------------------------------- the players

func _player(i: int, hand: int) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var pressed: bool = hand & ~int(m.old) != 0
	m.old = hand
	m.lock = maxi(int(m.lock) - 1, 0)
	m.laugh = maxi(int(m.laugh) - 1, 0)
	m.sad = maxi(int(m.sad) - 1, 0)
	var walk := 0
	var goal: float = m.go
	if absf(goal - h.x) > 4.0 and h.st in ["idle", "walk"]:
		walk = Kit.RIGHT if goal > h.x else Kit.LEFT
	var x: float = h.x
	Hero.step(h, walk)
	if walk != 0:                                    # he runs, twice as fast as a fighter walks, and stops on the spot
		h.x += h.x - x
		if (goal - h.x) * (goal - x) < 0.0:
			h.x = goal
	elif h.st in ["idle", "walk"] and m.run == 0:
		h.dir = _look(i)
	if not pressed or m.lock > 0 or s.over >= 0 or m.run > 0:
		return
	var ball: Dictionary = _ball_of(i)
	if ball.st == "up":
		if m.err == 99 and ball.long - ball.t < 40:  # each may strike once at the last ball
			m.err = ball.t - ball.long
			_swing(i)
		return
	_swing(i)
	m.lock = 13
	if ball.st != "fly" or ball.to != i:
		return
	var err: int = int(ball.t) - int(ball.long)
	if absi(err) <= _wide(ball):
		_strike(ball, i, err)

## Which way he looks: to where the ball comes from.
func _look(i: int) -> int:
	var b: Dictionary = _ball_of(i)
	var other: int = b.from if b.to == i else b.to
	if other == i:
		return 1 if s.heroes[i].x < 470.0 else -1
	return 1 if s.me[other].x > s.me[i].x else -1

func _swing(i: int) -> void:
	var h: Dictionary = s.heroes[i]
	h.st = "punch"
	h.t = 3
	h.swing += 2                                     # always the hand with the racket
	play("swish")

func _ball_of(i: int) -> Dictionary:
	for b in s.balls:
		if i in b.crew:
			return b
	return s.balls[0]

## Ticks early or late that still reach the ball. A fast one forgives less.
func _wide(b: Dictionary) -> int:
	return 7 if b.fast else 10

# ---------------------------------------------------------------- the ball

func _strike(b: Dictionary, i: int, err: int) -> void:
	var h: Dictionary = s.heroes[i]
	var fast := absi(err) <= 2
	var worth := 2 if fast else 1
	b.rally += 1
	b.best = maxi(int(b.best), int(b.rally))
	s.longest = maxi(int(s.longest), int(b.rally))
	for j in s.heroes.size():
		if j == i or s.heroes.size() == 4 and j in b.crew:
			s.me[j].points += worth
	s.pops.append({"x": h.x + HIT.x * h.dir, "y": h.y - HIT.y, "t": 0, "n": worth, "who": i})
	s.hold = 3 if fast else 1
	play("crack" if fast else "tock")
	if s.t >= PLAY:
		b.st = "up"
		b.t = 0
		b.long = UP
		b.from = i
		b.x0 = h.x + HIT.x * h.dir
		b.y0 = h.y
		b.z0 = HIT.y
		var mid := Vector2.ZERO
		for j: int in b.crew:
			mid += Vector2(s.me[j].x, s.heroes[j].y) / b.crew.size()
		if s.heroes.size() == 4:                     # each pair on its own half
			mid.x = 290.0 if s.balls.find(b) == 0 else 670.0
		b.x1 = mid.x
		b.y1 = mid.y
		b.z1 = 215.0
		for j: int in b.crew:                        # everybody runs under it
			var k: int = b.crew.find(j)
			s.me[j].go = mid.x + (k - (b.crew.size() - 1) * 0.5) * 150.0
			s.me[j].err = 99
		play("rocket")
		return
	_send(b, i, _next(b, i), fast)

func _next(b: Dictionary, i: int) -> int:
	var n: int = b.crew.size()
	return b.crew[(b.crew.find(i) + int(b.way) + n) % n]

func _send(b: Dictionary, from: int, to: int, fast: bool) -> void:
	var h: Dictionary = s.heroes[from]
	var o: Dictionary = s.me[to]
	var quick := maxf(0.7, 1.0 - 0.022 * b.rally)    # the longer the series, the shorter the flights
	b.st = "fly"
	b.id += 1
	b.from = from
	b.to = to
	b.fast = fast
	b.t = 0
	b.long = int((44.0 if fast else 66.0) * quick)
	b.high = 26.0 if fast else 118.0
	b.x0 = h.x + HIT.x * h.dir
	b.y0 = h.y
	b.z0 = HIT.y
	b.hat = 0
	var way := 1.0 if h.x > o.x else -1.0
	o.go = clampf(o.x + rand_float(-26, 26), 70.0, 890.0)
	b.x1 = o.go + HIT.x * way
	b.y1 = s.heroes[to].y
	s.me[from].go = s.me[from].x
	var side: float = (b.x0 - SHADE.x) * (b.x1 - SHADE.x)
	if s.hats == 0 and s.t > HAT_AT and side < 0.0 and (s.balls.size() == 1 or b.y0 < 400.0):
		s.hats = 1
		b.hat = 1
		b.long += 62
		b.fast = false

## Where the ball is now: x, y on the floor and z over it.
func _at(b: Dictionary) -> Vector3:
	var u: float = float(b.t) / float(b.long)
	if b.st == "up":
		var z: float = lerpf(b.z0, 215.0, u) + 2600.0 * u * (1.0 - u)
		return Vector3(lerpf(b.x0, b.x1, u), lerpf(b.y0, b.y1, u), z)
	if b.hat == 1:                                   # into the parasol, a rest, and out again
		var a := Kit.span(b.t, 0, b.long * 0.32)
		if b.t < b.long * 0.54:
			return Vector3(lerpf(b.x0, SHADE.x, a), lerpf(b.y0, SHADE.y, a), lerpf(b.z0, 196.0, a) + 40.0 * Kit.swell(a))
		u = (b.t - b.long * 0.54) / (b.long * 0.46)
		return Vector3(lerpf(SHADE.x, b.x1, u), lerpf(SHADE.y, b.y1, u), lerpf(196.0, HIT.y, u) + 200.0 * u * (1.0 - u))
	return Vector3(lerpf(b.x0, b.x1, u), lerpf(b.y0, b.y1, u), lerpf(b.z0, HIT.y, u) + b.high * 4.0 * u * (1.0 - u))

func _hidden(b: Dictionary) -> bool:
	return b.st == "fly" and b.hat == 1 and b.t > b.long * 0.3 and b.t < b.long * 0.54

func _ball(b: Dictionary) -> void:
	b.t += 1
	match b.st:
		"serve":                                     # he has it on the racket, throws it up and strikes
			if b.t == 0:
				_swing(b.from)
				play("tock")
				_send(b, b.from, _next(b, b.from), false)
				b.long += 14
				b.high += 40.0
		"fly":
			if b.hat == 1 and b.t == int(b.long * 0.32):
				play("cloth")
			if b.hat == 1 and b.t == int(b.long * 0.54):
				play("plop")
			if b.t - b.long > _wide(b):
				_drop(b)
		"roll":                                      # bounces away behind him; he fetches it
			var i: int = b.to
			var h: Dictionary = s.heroes[i]
			var m: Dictionary = s.me[i]
			if b.t == 12:
				m.go = clampf(b.x1, 50.0, 910.0)
				m.run = 1
			if m.run == 1 and b.t > 14 and absf(h.x - m.go) < 6.0:
				m.run = 2
				m.go = m.x
				play("pick")
			elif m.run == 2 and absf(h.x - m.go) < 6.0 or b.t > 150:
				m.run = 0
				b.st = "serve"
				b.t = -26
				b.from = i
				b.to = _next(b, i)
				b.hat = 0
		"up":
			if b.t == b.long - 40:
				play("fall")
			if b.t > b.long + 12:
				_catch(b)

func _drop(b: Dictionary) -> void:
	var i: int = b.to
	var p := _at(b)
	for j in s.heroes.size():
		if j == i or s.heroes.size() == 4 and j in b.crew:
			s.me[j].points = maxi(int(s.me[j].points) - 3, 0)
		if j in b.crew and j != i:
			s.me[j].laugh = 70
	s.me[i].sad = 60
	s.pops.append({"x": s.heroes[i].x, "y": s.heroes[i].y - 212.0, "t": 0, "n": -3, "who": i})
	b.rally = 0
	b.st = "roll"
	b.t = 0
	b.x0 = p.x
	b.y0 = p.y
	b.z0 = p.z
	b.x1 = clampf(s.heroes[i].x - 105.0 * s.heroes[i].dir, 40.0, 920.0)
	play("sand")

## The last ball comes down: whoever met it best has it. Pairs strike for both.
func _catch(b: Dictionary) -> void:
	b.st = "done"
	var least := 9
	for i: int in b.crew:
		least = mini(least, absi(int(s.me[i].err)))
	b.worth = 0
	if least > 8:
		play("sand")
		return
	for i: int in b.crew:
		if absi(int(s.me[i].err)) == least:
			b.worth = 10 if s.heroes.size() < 4 else maxi(int(b.best), 6)
			s.pops.append({"x": s.heroes[i].x, "y": s.heroes[i].y - 230.0, "t": 0, "n": b.worth, "who": i})
			b.from = i
			if s.heroes.size() < 4:
				s.me[i].points += b.worth
	if s.heroes.size() == 4:
		for i: int in b.crew:
			s.me[i].points += b.worth
	play("crack")
	s.hold = 4

## Four friends: the two balls meet in the air and change places.
func _meet() -> void:
	var a: Dictionary = s.balls[0]
	var b: Dictionary = s.balls[1]
	for q in [a, b]:
		if q.st != "fly" or q.hat == 1 or q.t < 8 or q.long - q.t < 20:
			return
	var p := _at(a)
	var o := _at(b)
	if absf(p.x - o.x) > 70.0:
		return
	s.swap = 0
	var look: int = a.look
	a.look = b.look
	b.look = look
	for q in [[a, o], [b, p]]:
		var one: Dictionary = q[0]
		one.x0 = q[1].x
		one.y0 = q[1].y
		one.z0 = q[1].z
		one.long = int(one.long) - int(one.t) + 6
		one.t = 0
		one.high = 40.0
	s.pops.append({"x": (p.x + o.x) * 0.5, "y": (p.y - p.z + o.y - o.z) * 0.5, "t": 0, "n": 0, "who": 0})
	s.hold = 4
	play("clack")

# ---------------------------------------------------------------- the automatic players

func bot(p: int) -> int:
	return _think(p)

## Strikes with a human mistake: more on a fast ball. The friend of the piece gets tired.
func _think(i: int) -> int:
	var b := _ball_of(i)
	var own: int = i * 97 + int(s.luck)
	if b.st == "up":
		var e := int(roundf((Kit.noise(own + 7) + Kit.noise(own + 11) - 1.0) * 10.0))
		return Kit.PUNCH if b.t == b.long + e else 0
	if b.st != "fly" or b.to != i:
		return 0
	var wild := 13.0 if b.fast else 11.5
	if i >= s.players:
		wild += 2.5 * Kit.span(s.t, 500, 1100)
	var e := int(roundf((Kit.noise(int(b.id) * 7 + own) + Kit.noise(int(b.id) * 11 + own + 3) - 1.0) * wild))
	return Kit.PUNCH if b.t == b.long + e else 0

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	_sand(c)
	if s.heroes.size() == 3:
		_round(c)
	if s.heroes.size() == 4:
		for i in 4:                                  # who belongs together
			var h: Dictionary = s.heroes[i]
			c.draw_set_transform(Vector2(h.x, h.y + 2.0), 0.0, Vector2(1.0, 0.34))
			c.draw_arc(Vector2.ZERO, 46.0, 0, TAU, 36, Kit.INK, 9.0)
			c.draw_arc(Vector2.ZERO, 46.0, 0, TAU, 36, TEAM[int(s.me[i].place) / 2], 5.5)
		c.draw_set_transform(Vector2.ZERO)
	for b in s.balls:
		_number(c, b)
	var order := [[SHADE.y, 2, 0]]
	for i in s.heroes.size():
		order.append([s.heroes[i].y, 0, i])
	for k in s.balls.size():
		order.append([_floor_of(s.balls[k]) + 2.0, 1, k])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for o in order:
		if o[1] == 0:
			_body(c, o[2])
		elif o[1] == 1:
			_draw_ball(c, s.balls[o[2]])
		else:
			_parasol(c)
	for d in s.dust:
		c.draw_circle(Vector2(d.x, d.y - 8.0 * d.t / 30.0), d.r * (0.6 + d.t / 30.0), Color(1.0, 0.92, 0.7, 0.6 * (1.0 - d.t / 30.0)))
	for b in s.balls:
		_ring(c, b)
	for p in s.pops:
		_pop(c, p)
	if s.gust > 0:
		var u: float = Kit.swell(1.0 - s.gust / 80.0)
		for q in 22:
			var y := 60.0 + 440.0 * Kit.noise(q + 5)
			var x := fposmod(Kit.noise(q) * 1200.0 + s.t * (15.0 + 8.0 * Kit.noise(q + 9)) * float(s.balls[0].way), 1200.0) - 120.0
			c.draw_line(Vector2(x, y), Vector2(x + 70.0, y - 4.0), Color(1, 0.97, 0.86, 0.55 * u), 3.0)
	if s.t < 100:
		for h in s.heroes:
			var tip := Vector2(h.x + 4.0 * h.dir, h.y - 200.0 - 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[h.slot])
	if s.best.size() > 0:
		for i in s.best:
			var h: Dictionary = s.heroes[i]
			Kit.burst(c, Vector2(h.x - 30.0 * h.dir, h.y - 235.0), (s.t + i * 5) % 28, 46.0, Hero.CLOTH[h.slot].lightened(0.15), i)

func _floor_of(b: Dictionary) -> float:
	if b.st in ["serve", "done"]:
		return s.heroes[b.from].y
	return _at(b).y if b.st != "roll" else b.y0

## The beach they brought along: a patch of sand with a wet edge, foot marks and two towels.
func _sand(c: CanvasItem) -> void:
	var line := PackedVector2Array()
	for q in 25:
		line.append(Vector2(14.0 + 932.0 * q / 24.0, 352.0 + 7.0 * Kit.noise(q + 3)))
	for q in 25:
		line.append(Vector2(946.0 - 932.0 * q / 24.0, 512.0 + 12.0 * Kit.noise(q + 40)))
	var under := PackedVector2Array()
	for p in line:
		under.append(p + Vector2(0, 7))
	c.draw_colored_polygon(under, Color("8a5a3c"))
	Kit.shape(c, line, Color("f0cf8e"), 3.0)
	for q in 60:
		var at := Vector2(40.0 + 880.0 * Kit.noise(q * 2 + 100), 364.0 + 138.0 * Kit.noise(q * 2 + 101))
		c.draw_line(at, at + Vector2(12.0 + 22.0 * Kit.noise(q), 1.0), Color("d9ad68") if q % 3 != 0 else Color("fff0c4"), 3.0)
	for q in 2:                                      # towels
		var x := 372.0 + 170.0 * q
		var y := 494.0
		var cloth: Color = [Color("e8495f"), Color("2f9fd0")][q]
		Kit.shape(c, PackedVector2Array([Vector2(x - 40, y), Vector2(x + 44, y - 3), Vector2(x + 56, y + 14), Vector2(x - 32, y + 17)]), cloth, 3.0)
		for w in 3:
			c.draw_line(Vector2(x - 24 + 22 * w, y + 1), Vector2(x - 14 + 22 * w, y + 14), Color("fff4e0"), 6.0)

## Three friends: the arrows on the sand show which way the ball goes round.
func _round(c: CanvasItem) -> void:
	var way: float = s.balls[0].way
	var glow := 0.35 + 0.5 * Kit.span(s.gust, 0, 30)
	for q in 3:
		var a: float = s.t * 0.02 * way + TAU * q / 3.0
		c.draw_set_transform(Vector2(480, 446), 0.0, Vector2(1.0, 0.3))
		c.draw_arc(Vector2.ZERO, 84.0, a, a + 1.3 * way, 16, Color(0.72, 0.42, 0.2, glow), 13.0)
		var e := a + 1.3 * way
		var tip := Vector2(cos(e + 0.42 * way), sin(e + 0.42 * way)) * 84.0
		c.draw_colored_polygon(PackedVector2Array([tip, Vector2(cos(e), sin(e)) * 104.0, Vector2(cos(e), sin(e)) * 64.0]), Color(0.72, 0.42, 0.2, glow))
	c.draw_set_transform(Vector2.ZERO)

## The series, counted for everybody to see.
func _number(c: CanvasItem, b: Dictionary) -> void:
	if b.rally < 2 or b.st == "done":
		return
	var k: int = s.balls.find(b)
	var at := Vector2(480.0, 150.0) if s.balls.size() == 1 else Vector2(400.0 + 160.0 * k, 150.0)
	var hot := Kit.span(b.rally, 6, 16)
	var pump := 1.0 + 0.35 * (1.0 - Kit.span(b.t, 0, 10)) if b.st == "fly" else 1.0
	var col: Color = Color("fff7dc").lerp(Color("ff7a2e"), hot) if s.balls.size() == 1 else TEAM[k]
	Kit.text(c, str(int(b.rally)), at, int((46.0 + minf(b.rally, 20.0) * 1.6) * pump), col)

func _parasol(c: CanvasItem) -> void:
	var shake := 0.0
	for b in s.balls:
		if b.hat == 1 and b.st == "fly" and b.t > b.long * 0.3 and b.t < b.long * 0.7:
			shake = sin(b.t * 1.4) * 0.1 * (1.0 - Kit.span(b.t, b.long * 0.5, b.long * 0.7))
	Kit.shadow(c, SHADE + Vector2(6, 2), 150.0)
	c.draw_set_transform(SHADE, 0.09 + shake + 0.012 * sin(s.t * 0.05), Vector2.ONE)
	c.draw_line(Vector2.ZERO, Vector2(0, -196), Kit.INK, 11.0)
	c.draw_line(Vector2.ZERO, Vector2(0, -196), Color("e8d8c0"), 5.5)
	var cols := [Color("e8495f"), Color("fff4e0")]
	for q in 6:
		var x0 := -84.0 + 28.0 * q
		var top := Vector2(0, -238)
		var piece := PackedVector2Array([top, Vector2(x0 * 0.62, -214), Vector2(x0, -172), Vector2(x0 + 14.0, -164), Vector2(x0 + 28.0, -172), Vector2((x0 + 28.0) * 0.62, -214)])
		c.draw_colored_polygon(piece, cols[q % 2] if q != 5 else cols[1].darkened(0.12))
		c.draw_polyline(PackedVector2Array([top, Vector2(x0 * 0.62, -214), Vector2(x0, -172), Vector2(x0 + 14.0, -164), Vector2(x0 + 28.0, -172)]), Kit.INK, 3.0)
	c.draw_polyline(PackedVector2Array([Vector2(0, -238), Vector2(84 * 0.62, -214), Vector2(84, -172)]), Kit.INK, 3.5)
	c.draw_line(Vector2(-20, -231), Vector2(-52, -206), Color(1, 1, 1, 0.5), 5.0)
	Kit.disc(c, Vector2(0, -241), 5.0, Color("ffd23f"))
	c.draw_set_transform(Vector2.ZERO)

func _body(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var show := h.duplicate()
	if m.laugh > 0 and h.st == "idle":               # he shakes with laughter
		show.y += -3.0 * absf(sin(s.t * 0.5))
	Hero.draw(c, show, s.t)
	var p: Dictionary = Hero._pose(show, s.t)
	var hand := Vector2(show.x + p.hand_a.x * show.dir, show.y - show.z - p.hand_a.y)
	var turn := 0.75
	if h.st == "punch":
		turn = lerpf(-1.0, 0.75, Kit.ease_out(Kit.span(h.t, 2, 7)))
	elif h.st == "cheer":
		turn = 0.3 + 0.3 * sin(h.t * 0.26)
	elif m.sad > 0:
		turn = 1.6
	_racket(c, hand, turn * show.dir, show.dir, Hero.CLOTH[h.slot])
	Kit.disc(c, hand, 10.0, Hero.TRIM[h.slot])
	_face(c, show, p, i)

## Wood with a grain, a round blade and a handle with tape.
func _racket(c: CanvasItem, at: Vector2, turn: float, dir: float, tape: Color) -> void:
	c.draw_set_transform(at, turn, Vector2(dir, 1))
	c.draw_line(Vector2(0, 9), Vector2(0, -14), Kit.INK, 11.0)
	c.draw_line(Vector2(0, 8), Vector2(0, -13), tape, 6.5)
	for q in 3:
		c.draw_line(Vector2(-3, 4 - q * 6), Vector2(3, 2 - q * 6), Color(1, 1, 1, 0.55), 1.6)
	c.draw_set_transform(at + Vector2(0, -33).rotated(turn), turn, Vector2(dir * 0.84, 1))
	c.draw_circle(Vector2.ZERO, 24.0, Kit.INK)
	c.draw_circle(Vector2.ZERO, 20.5, Color("c98a4b"))
	c.draw_circle(Vector2(-3, -4), 15.0, Color("dca566"))
	for q in 4:
		c.draw_arc(Vector2(-30, 6), 18.0 + 9.0 * q, -0.55, 0.45, 8, Color("a96b34"), 1.8)
	c.draw_arc(Vector2.ZERO, 18.0, PI * 1.05, PI * 1.5, 8, Color("f5cf96"), 3.0)
	c.draw_set_transform(Vector2.ZERO)

func _face(c: CanvasItem, h: Dictionary, p: Dictionary, i: int) -> void:
	var m: Dictionary = s.me[i]
	var at := Vector2(h.x + (p.head.x + 1.0) * h.dir, h.y - h.z - p.head.y + 2.0)
	var b := _ball_of(i)
	var see := Vector2(h.dir, 0)
	if b.st in ["fly", "roll", "up"]:
		var q := _at(b) if b.st != "roll" else Vector3(b.x1, b.y0, 0)
		see = (Vector2(q.x, q.y - q.z) - at).normalized()
	for q in 2:
		var e := at + Vector2((2.0 + 10.0 * q) * h.dir, 0.0)
		if m.laugh > 0 or i in s.best:
			c.draw_arc(e + Vector2(0, 2), 4.2, PI, TAU, 8, Kit.INK, 2.8)
			continue
		c.draw_circle(e, 5.4, Kit.INK)
		c.draw_circle(e, 3.9, Color.WHITE)
		c.draw_circle(e + see * 1.9, 1.9, Kit.INK)
	var mouth := at + Vector2(9.0 * h.dir, 9.0)
	if m.laugh > 0 or i in s.best:
		c.draw_circle(mouth, 5.5, Kit.INK)
		c.draw_circle(mouth + Vector2(0, 1), 3.4, Color("e8495f"))
	elif m.sad > 0:
		c.draw_arc(mouth + Vector2(0, 4), 4.0, PI, TAU, 6, Kit.INK, 2.4)

## The ring round the place where the racket will meet the ball.
func _ring(c: CanvasItem, b: Dictionary) -> void:
	if b.st == "up" and b.t > b.long - 60:
		var left: float = b.long - b.t
		var at := Vector2(b.x1, b.y1 - 215.0)
		var good := absf(left) <= 3.0
		c.draw_arc(at, 27.0, 0, TAU, 32, Kit.INK, 9.0)
		c.draw_arc(at, 27.0, 0, TAU, 32, Color("8dffb0") if good else Color("ffd23f"), 5.0)
		c.draw_arc(at, 27.0 + 3.0 * maxf(left, 0.0), 0, TAU, 40, Color(1, 1, 0.9, 0.9), 4.0)
		return
	if b.st != "fly" or b.hat == 1 and b.t < b.long * 0.54:
		return
	var left: float = b.long - b.t
	var h: Dictionary = s.heroes[b.to]
	var col: Color = Hero.CLOTH[h.slot].lightened(0.3)
	var at := Vector2(b.x1, b.y1 - HIT.y)
	var show := Kit.span(b.t, 2, 10)
	var good := absf(left) <= 2.0
	c.draw_arc(at, 25.0, 0, TAU, 32, Color(Kit.INK, show), 8.0)
	c.draw_arc(at, 25.0, 0, TAU, 32, Color(Color("8dffb0") if good else col, show), 4.5)
	if left > 0.0:
		show *= 1.0 - 0.85 * Kit.span(left, 16, 44)
		c.draw_arc(at, 25.0 + 2.2 * left, 0, TAU, 44, Color(Kit.INK, 0.5 * show), 7.0)
		c.draw_arc(at, 25.0 + 2.2 * left, 0, TAU, 44, Color(col.lightened(0.4), 0.95 * show), 4.0)

func _draw_ball(c: CanvasItem, b: Dictionary) -> void:
	var h: Dictionary = s.heroes[b.from]
	var paint: Color = Color("fff3a6") if b.look == 0 else Color("ff9ad0")
	if b.st == "serve":
		var p: Dictionary = Hero._pose(h, s.t)
		var up := 0.0 if b.t < -22 else 70.0 * Kit.swell((b.t + 22) / 22.0)
		_dot(c, Vector2(h.x + (p.hand_a.x + 16.0) * h.dir, h.y - p.hand_a.y - 44.0 - up), 9.0, paint, 0.0)
		return
	if b.st == "done":
		if b.worth > 0:                              # the winner of the last ball keeps it on the racket
			var p: Dictionary = Hero._pose(h, s.t)
			_dot(c, Vector2(h.x + (p.hand_a.x + 20.0) * h.dir, h.y - p.hand_a.y - 58.0 - 5.0 * absf(sin(s.t * 0.2))), 9.0, paint, 0.6)
		else:
			Kit.shadow(c, Vector2(b.x1, b.y1 + 8.0), 22.0)
			_dot(c, Vector2(b.x1, b.y1), 9.0, paint.darkened(0.2), 0.0)
		return
	if b.st == "roll":
		if s.me[b.to].run == 2:                      # he brings it back
			var o: Dictionary = s.heroes[b.to]
			_dot(c, Vector2(o.x + 30.0 * o.dir, o.y - 96.0), 9.0, paint, 0.0)
			return
		var u := Kit.span(b.t, 0, 34)
		var x := lerpf(b.x0, b.x1, Kit.ease_out(u))
		var z: float = b.z0 * (1.0 - Kit.span(b.t, 0, 10)) + 40.0 * Kit.swell(Kit.span(b.t, 10, 24)) + 12.0 * Kit.swell(Kit.span(b.t, 24, 34))
		Kit.shadow(c, Vector2(x, b.y0 + 6.0), 22.0, z)
		_dot(c, Vector2(x, b.y0 - 6.0 - z), 9.0, paint, 0.0)
		return
	if _hidden(b):
		return
	var p := _at(b)
	var heat := Kit.span(b.rally, 5, 14) if b.st == "fly" else 1.0
	Kit.shadow(c, Vector2(p.x, p.y + 4.0), 24.0, p.z)
	var past := b.duplicate()
	for q in 9:                                      # the tail, so that nobody loses it before the arches
		past.t = b.t - (9 - q) * (0.8 if b.fast else 0.6)
		if past.t < 0.0 or b.hat == 1 and past.t > b.long * 0.3 and past.t < b.long * 0.54:
			continue
		var o := _at(past)
		var at := Vector2(o.x, o.y - o.z)
		var r := 2.0 + 0.85 * q
		if heat > 0.05:
			var flick := Vector2(Kit.noise(s.t * 3 + q) - 0.5, Kit.noise(s.t * 5 + q) - 0.5) * 7.0 * heat
			c.draw_circle(at + flick, r * (1.0 + 0.9 * heat), Color(1.0, 0.36, 0.12, 0.5 * heat))
			c.draw_circle(at + flick * 0.5, r * (0.8 + 0.4 * heat), Color(1.0, 0.8, 0.25, 0.6 * heat))
		c.draw_circle(at, r + 2.0, Color(Kit.INK, 0.12 + 0.02 * q))
		c.draw_circle(at, r, Color(paint, 0.2 + 0.06 * q))
	_dot(c, Vector2(p.x, p.y - p.z), 9.5, paint, heat)
	if b.hat == 1:
		_hat(c, Vector2(p.x, p.y - p.z - 6.0), sin(b.t * 0.2) * 0.25)

func _dot(c: CanvasItem, at: Vector2, r: float, paint: Color, heat: float) -> void:
	c.draw_circle(at, r + 3.5, Kit.INK)
	c.draw_circle(at, r, paint.lerp(Color("ffb02e"), heat))
	c.draw_arc(at + Vector2(-r * 0.9, 0), r * 0.95, -0.9, 0.9, 8, Color(1, 1, 1, 0.9), 2.0)
	c.draw_circle(at + Vector2(-0.3, -0.4) * r, r * 0.34, Color(1, 1, 1, 0.9))

func _hat(c: CanvasItem, at: Vector2, turn: float) -> void:
	c.draw_set_transform(at, turn, Vector2.ONE)
	Kit.shape(c, PackedVector2Array([Vector2(-23, 0), Vector2(-14, -5), Vector2(14, -5), Vector2(23, 0), Vector2(12, 5), Vector2(-12, 5)]), Color("f3d27a"), 3.0)
	Kit.shape(c, PackedVector2Array([Vector2(-12, -3), Vector2(-9, -16), Vector2(9, -16), Vector2(12, -3)]), Color("ffe39a"), 3.0)
	c.draw_line(Vector2(-11, -6), Vector2(11, -6), Color("e8495f"), 4.5)
	c.draw_set_transform(Vector2.ZERO)

func _pop(c: CanvasItem, p: Dictionary) -> void:
	var up := Kit.ease_out(Kit.span(p.t, 0, 22))
	var fade := 1.0 - Kit.span(p.t, 30, 46)
	if p.n >= 0:
		Kit.burst(c, Vector2(p.x, p.y), p.t, 62.0 if p.n != 1 else 34.0, Color("fff3c4") if p.n != 0 else Color("ff9ad0"), int(p.x))
	if p.n != 0:
		var col: Color = Color("ff6a5c") if p.n < 0 else Color("8dffb0") if p.n >= 2 else Color("fff7dc")
		Kit.text(c, ("+%d" if p.n > 0 else "%d") % p.n, Vector2(p.x, p.y - 30.0 - 26.0 * up), 24 + 4 * mini(absi(p.n), 4), Color(col, fade))

func make_sounds() -> Dictionary:
	return {
		"tock": Synth.mix([Synth.tone(430, 330, 0.09, 0.4, "triangle"), Synth.hiss(0.03, 0.3, 0.2)]),
		"crack": Synth.mix([Synth.tone(720, 420, 0.1, 0.5, "triangle"), Synth.tone(1440, 1100, 0.06, 0.25, "square"), Synth.hiss(0.05, 0.5, 0.1)]),
		"swish": Synth.hiss(0.12, 0.16, 0.2),
		"sand": Synth.mix([Synth.hiss(0.2, 0.35, 0.6), Synth.tone(150, 80, 0.12, 0.3)]),
		"pick": Synth.tone(330, 520, 0.09, 0.2, "triangle"),
		"cloth": Synth.mix([Synth.hiss(0.35, 0.3, 0.5), Synth.tone(200, 120, 0.2, 0.2)]),
		"plop": Synth.after(Synth.tone(260, 640, 0.12, 0.35), Synth.tone(880, 1175, 0.15, 0.18), 0.08),
		"wind": Synth.mix([Synth.hiss(1.2, 0.3, 0.85), Synth.tone(500, 900, 0.8, 0.07, "sine", 0.3)]),
		"clack": Synth.mix([Synth.tone(980, 700, 0.08, 0.4, "square"), Synth.hiss(0.08, 0.4, 0.2)]),
		"rocket": Synth.mix([Synth.tone(260, 1500, 0.9, 0.22, "sine", 0.02), Synth.hiss(0.7, 0.25, 0.3)]),
		"fall": Synth.tone(1700, 380, 0.66, 0.2, "sine", 0.05),
		"cheer": Synth.after(Synth.mix([Synth.tone(587, 587, 0.22, 0.24, "square"), Synth.tone(740, 740, 0.22, 0.2, "square")]), Synth.mix([Synth.tone(880, 880, 0.7, 0.24, "square"), Synth.tone(1175, 1175, 0.7, 0.2, "square")]), 0.18),
	}
