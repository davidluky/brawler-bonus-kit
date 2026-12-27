extends "res://kit/piece.gd"
## TABLE FOOTBALL, a party game for one to four friends in Santos. The fighters are the men of wood.
## Storyboard
##   0 s     An old table, seen a little from above. Fighters hang on four iron rods, legs straight. An arrow over every rod. The ball rolls in.
##   Push    Up and down: the rod slides, and all who hang on it go along.
##   Turn    A short press: a small kick. Held: the legs go back, and when you let go they come through hard. The ball rolls, hops, bangs on the wood.
##   Spin    Whoever presses like a madman gets a propeller: two seconds round and round, and dizzy.
##   Stomach A hard ball in the stomach. He says nothing. He turns once around the rod, slowly, and comes up with the ball in his teeth.
##   Shake   Jump, when the ball lies near your rod: a knock against the table. After two seconds the table tilts by itself.
##   Goal    10, from the rod at the back 20. Every new ball is faster.
##   20 s    The golden ball: 20. After a while all rods spin at once.
##   End     The table tips. Everybody slides down the field into the goal. Only the ball stays outside.
const PLAY := 1090
const SPIN_AT := 230
const ENDING := 190
const LEFT := 112.0
const RIGHT := 848.0
const TOP := 314.0
const LOW := 474.0
const MID := 394.0
const GOAL := 54.0              # half of the width of a goal
const ROD_Z := 80.0
const SIZE := 0.64
const RODS := [
	{"x": 196.0, "team": 0, "back": true, "men": [0.0], "way": 58.0},
	{"x": 388.0, "team": 1, "back": false, "men": [-41.0, 41.0], "way": 38.0},
	{"x": 572.0, "team": 0, "back": false, "men": [-41.0, 41.0], "way": 38.0},
	{"x": 764.0, "team": 1, "back": true, "men": [0.0], "way": 58.0}]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Table football", "city": "santos", "seconds": 28, "versus": true, "players": 4}

func start() -> void:
	s.luck = rand_int(0, 9999)
	if s.players == 1:
		s.rival = 0
		s.heroes.append(Hero.make(1, 760.0, 440.0, -1))
	var n: int = s.heroes.size()
	s.me = []
	for i in n:
		s.me.append({"points": 0, "old": 0, "st": "", "t": 0, "power": 0.0, "many": 0, "dizzy": 0, "shake": 0, "glad": 0})
	s.rods = []
	for r in 4:
		s.rods.append({"o": 0.0, "vo": 0.0, "a": 0.0, "last": 0.0, "hand": 0, "flip": 0})
	s.solo = (int(s.luck) + rand_int(0, 2)) % 3 if n == 3 else 0
	s.goals = [0, 0]
	s.count = 0
	s.mode = "play"             # play, goal, end
	s.clock = 0
	s.ball = {}
	s.still = 0
	s.tilt = 0.0
	s.knock = 0
	s.gag = -400
	s.golden = -1
	s.side = 1
	s.bits = []
	s.pops = []
	s.best = []
	s.hold = 0
	_places()
	_new_ball()
	_count()

## Who holds which rod.
func _places() -> void:
	var n: int = s.heroes.size()
	for r in 4:
		var who := 0
		if n == 2:
			who = (int(RODS[r].team) + int(s.luck)) % 2
		elif n == 3:                                        # one alone against two
			who = s.solo if RODS[r].team == 0 else (int(s.solo) + (1 if RODS[r].back == (int(s.count) % 2 == 0) else 2)) % 3
		else:
			who = (int(RODS[r].team) + (0 if RODS[r].back else 2) + int(s.luck)) % 4
		s.rods[r].hand = who

func _team(i: int) -> int:
	for r in 4:
		if s.rods[r].hand == i:
			return RODS[r].team
	return 0

func _count() -> void:
	for i in s.heroes.size():
		for r in 4:
			if s.rods[r].hand == i:
				s.heroes[i].x = RODS[r].x
				s.heroes[i].y = MID
		if i < s.players:
			s.score[i] = s.me[i].points
		else:
			s.rival = s.me[i].points

func _new_ball() -> void:
	var way := 1.0 if rand_int(0, 1) == 0 else -1.0
	var up := 1.0 if rand_int(0, 1) == 0 else -1.0
	s.ball = {"x": 480.0, "y": MID - up * 76.0, "z": 60.0, "vx": way * rand_float(0.8, 1.6), "vy": up * rand_float(1.6, 2.6), "vz": 0.0, "roll": 0.0, "team": -1, "back": false,
		"rod": -1, "man": 0, "t": 0, "gold": s.golden >= 0}
	s.still = 0

func _fast() -> float:
	return 1.0 + 0.07 * minf(s.count, 5.0)

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 66)
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.vy += 0.3
		b.y += b.vy
	s.bits = s.bits.filter(func(b): return b.t < 40)
	if s.hold > 0:
		s.hold -= 1
		s.t -= 1
		return
	s.clock += 1
	s.knock = maxi(int(s.knock) - 1, 0)
	var hands := []
	for i in s.heroes.size():
		hands.append(inputs[i] if i < s.players else _think(i))
	if s.mode == "end":
		return
	for i in s.heroes.size():
		_turn(i, hands[i])
	for r in 4:
		_slide(r, hands[s.rods[r].hand])
	if s.mode == "play":
		_roll()
	elif s.clock > 56:
		_places()
		s.mode = "play"
		s.clock = 0
		if s.golden < 0 and s.t >= PLAY:
			s.golden = 0
			play("golden")
		_new_ball()
	if s.mode == "play" and s.golden < 0 and s.t >= PLAY and absf(s.ball.vx) < 5.0 and s.ball.rod < 0:
		s.golden = 0                                        # this one turns to gold while it rolls
		s.ball.gold = true
		play("golden")
	if s.golden >= 0 and s.mode == "play":
		s.golden += 1
		if s.golden == SPIN_AT:
			play("spin")
	_count()

func finished() -> bool:
	return s.mode == "end" and s.clock >= ENDING

func _turn(i: int, input: int) -> void:
	var m: Dictionary = s.me[i]
	var keys: int = Kit.PUNCH | Kit.KICK | Kit.GUARD
	var pressed: bool = (input & ~int(m.old)) & keys != 0
	var held: bool = input & keys != 0
	m.t += 1
	m.many = maxi(int(m.many) - 1, 0)
	m.dizzy = maxi(int(m.dizzy) - 1, 0)
	m.shake = maxi(int(m.shake) - 1, 0)
	m.glad = maxi(int(m.glad) - 1, 0)
	if (input & ~int(m.old)) & Kit.JUMP and m.shake == 0 and s.mode == "play" and s.ball.rod < 0:
		for r in 4:                                         # a knock against the table
			if s.rods[r].hand == i and absf(s.ball.x - RODS[r].x) < 150.0 and s.knock == 0:
				m.shake = 100
				s.knock = 16
				s.ball.vx += rand_float(-1.9, 1.9)
				s.ball.vy += rand_float(-2.0, 2.0)
				s.ball.vz = 3.0
				play("knock")
				break
	m.old = input
	if m.dizzy > 0:
		m.st = ""
		return
	if pressed and s.mode == "play":
		m.many += 26
		if m.many > 96:                                     # the propeller
			m.dizzy = 120
			m.many = 0
			play("spin")
			return
	if m.st == "" and pressed:
		m.st = "wind"
		m.t = 0
	elif m.st == "wind" and (not held or m.t > 70):
		m.st = "kick"
		m.power = clampf(m.t / 26.0, 0.0, 1.0)
		m.t = 0
		play("turn")
	elif m.st == "kick" and m.t > 17:
		m.st = ""

func _slide(r: int, input: int) -> void:
	var rod: Dictionary = s.rods[r]
	var m: Dictionary = s.me[rod.hand]
	var dy := int(input & Kit.DOWN != 0) - int(input & Kit.UP != 0)
	var fast := 2.9 if m.dizzy == 0 else 1.2
	rod.vo = lerpf(rod.vo, dy * fast, 0.3)
	var was: float = rod.o
	rod.o = clampf(rod.o + rod.vo, -RODS[r].way, RODS[r].way)
	if was != rod.o and absf(rod.o) == RODS[r].way and absf(rod.vo) > 2.0:
		play("stop")
	rod.vo = rod.o - was if absf(rod.o) == RODS[r].way else rod.vo
	rod.last = rod.a
	rod.flip = maxi(int(rod.flip) - 1, 0)
	if m.dizzy > 0 or s.golden > SPIN_AT:
		rod.a += 0.42
		return
	rod.a = fposmod(rod.a + PI, TAU) - PI
	var goal := 0.0
	var how := 0.3
	if m.st == "wind":
		goal = -1.05 * clampf(m.t / 16.0, 0.25, 1.0)
	elif m.st == "kick":
		goal = 1.25 if m.t < 7 else 0.0
		how = 0.55 if m.t < 7 else 0.25
	rod.a = lerpf(rod.a, goal, how)

func _man_y(r: int, q: int) -> float:
	return MID + RODS[r].men[q] + s.rods[r].o

func _roll() -> void:
	var b: Dictionary = s.ball
	b.t += 1
	if b.rod >= 0:                                          # it is in somebody's teeth
		_teeth()
		return
	var speed := Vector2(b.vx, b.vy).length()
	var steps := 1 + int(speed / 5.0)
	for q in steps:
		b.x += b.vx / steps
		b.y += b.vy / steps
		_walls()
		if s.mode != "play":
			return
		_men()
		if b.rod >= 0:
			return
	b.vx *= 0.9945
	b.vy *= 0.9945
	b.vz -= 0.35
	b.z += b.vz
	if b.z < 0.0:
		b.z = 0.0
		b.vz = -b.vz * 0.5 if b.vz < -1.2 else 0.0
		if b.vz > 0.6:
			play("hop")
	b.roll += b.vx * 0.09
	var top := 16.0
	b.vx = clampf(b.vx, -top, top)
	b.vy = clampf(b.vy, -9.0, 9.0)
	# a dead ball: after a while the table helps
	s.still = s.still + 1 if speed < 1.1 else maxi(int(s.still) - 3, 0)
	var help: bool = s.still > 70 or b.t > 420
	s.tilt = lerpf(s.tilt, (1.0 if b.x < 480.0 else -1.0) if help else 0.0, 0.05)
	if s.golden > SPIN_AT + 70:                            # the last one has to end
		s.tilt = lerpf(s.tilt, (1.0 if b.vx > 0.0 else -1.0) * 1.6, 0.1)
		b.vy += (MID - b.y) * 0.004
	b.vx += s.tilt * 0.05
	if help:
		b.vy += (MID - b.y) * 0.0006 * absf(s.tilt)

func _walls() -> void:
	var b: Dictionary = s.ball
	if b.y < TOP or b.y > LOW:
		b.y = clampf(b.y, TOP, LOW)
		b.vy = -b.vy * 0.82
		if absf(b.vy) > 1.0:
			play("wood")
	if b.x < LEFT or b.x > RIGHT:
		if absf(b.y - MID) < GOAL:
			_goal(1 if b.x < LEFT else 0)
			return
		b.x = clampf(b.x, LEFT, RIGHT)
		b.vx = -b.vx * 0.8
		b.vy += (MID - b.y) * 0.01
		play("wood")

func _men() -> void:
	var b: Dictionary = s.ball
	for r in 4:
		var rod: Dictionary = s.rods[r]
		var dir := 1.0 if RODS[r].team == 0 else -1.0
		var far: float = (b.x - RODS[r].x) * dir            # how far it lies before him
		if absf(far) > 46.0 or b.z > 34.0:
			continue
		var m: Dictionary = s.me[rod.hand]
		var spins: bool = m.dizzy > 0 or s.golden > SPIN_AT
		for q in RODS[r].men.size():
			var off: float = b.y - _man_y(r, q)
			if absf(off) > 25.0:
				continue
			if spins:                                       # the feet come round and round
				var down := cos(rod.a)
				if down > 0.6 and absf(far) < 20.0 and absf(off) < (25.0 if s.golden > SPIN_AT else 14.0) and s.ball.get("hit", -9) < s.t - 20:
					b.vx = dir * (rand_float(3.5, 9.0) if s.golden > SPIN_AT else rand_float(-7.0, 4.0))      # anywhere, and often to his own goal
					b.vy = rand_float(-3.5, 3.5)
					b.hit = s.t
					_touched(r)
					play("kick")
				continue
			if m.st == "kick" and m.t >= 1 and m.t <= 7:
				if far > -30.0 and far < 44.0 and s.ball.get("hit", -9) < s.t - 9:
					var power: float = (5.6 + 8.0 * m.power) * _fast()
					b.vx = dir * power
					b.vy = off * 0.27 + rod.vo * 0.7 + rand_float(-0.35, 0.35)
					b.vz = 1.0 + 2.6 * m.power
					b.hit = s.t
					_touched(r)
					play("shot" if m.power > 0.5 else "kick")
					if m.power > 0.7:
						s.hold = 2
						s.bits.append({"x": b.x, "y": b.y - 14.0, "vx": 0.0, "vy": -0.3, "t": 0, "c": 20})
				continue
			if absf(rod.a) > 0.62 or absf(off) > 17.0 or absf(far) > 14.0:
				continue
			if b.team == RODS[r].team and b.vx * dir > 0.5:         # from the partner behind him: he lets it through
				continue
			if b.vx * (b.x - RODS[r].x) > 0.0:              # it already goes away
				continue
			var hard := absf(b.vx)
			if hard > 8.5 and s.t - s.gag > 420 and s.golden < 0 and rand_int(0, 1) == 0:
				s.gag = s.t
				b.rod = r
				b.man = q
				b.t = 0
				s.hold = 4
				play("belly")
				return
			if hard > 7.0 and absf(off) > 8.0:              # only touched: it goes on, to the side
				b.vx *= 0.72
				b.vy += off * 0.2
				b.vz = 3.2
				b.x = RODS[r].x + signf(b.vx) * 14.5
				play("block")
				continue
			b.vx = -b.vx * (0.38 if hard > 3.0 else 0.6)
			b.vy = b.vy * 0.6 + off * 0.09 + rod.vo * 0.4
			b.x = RODS[r].x + signf(b.x - RODS[r].x) * 14.5
			b.vz = minf(hard * 0.25, 2.4)
			if hard > 3.0:
				_touched(r)
			play("block")

func _touched(r: int) -> void:
	s.ball.team = RODS[r].team
	s.ball.back = RODS[r].back

## Once around the rod, slowly; then he lets it drop in front of him.
func _teeth() -> void:
	var b: Dictionary = s.ball
	var rod: Dictionary = s.rods[b.rod]
	var dir := 1.0 if RODS[b.rod].team == 0 else -1.0
	rod.a = TAU * Kit.ease_io(Kit.span(b.t, 8, 58)) if b.t < 58 else 0.0
	b.x = RODS[b.rod].x + dir * 16.0
	b.y = _man_y(b.rod, b.man)
	b.z = 80.0
	if b.t >= 80:
		_touched(b.rod)
		b.rod = -1
		b.x += dir * 8.0
		b.vx = dir * 1.0
		b.vy = 0.0
		b.vz = 2.0
		play("spit")

func _goal(team: int) -> void:
	var b: Dictionary = s.ball
	var n := 20 if b.gold else 20 if b.back and b.team == team else 10
	s.goals[team] += 1
	s.count += 1
	for i in s.heroes.size():
		if _team(i) == team:
			s.me[i].points += n
			s.me[i].glad = 70
	var x := 300.0 if team == 0 else 660.0
	for i in s.heroes.size():
		if _team(i) == team:
			s.pops.append({"x": x, "y": 236.0, "t": 0, "n": n, "who": i})
			x += 70.0
	s.side = 1 if team == 0 else -1
	for q in 26:
		s.bits.append({"x": (RIGHT + 14.0 if team == 0 else LEFT - 14.0) + rand_float(-10, 10), "y": MID + rand_float(-30, 10), "vx": rand_float(-4, 4), "vy": rand_float(-7, -2), "t": rand_int(0, 8), "c": q % 5})
	s.mode = "goal"
	s.clock = 0
	s.tilt = 0.0
	s.hold = 5
	play("goal_back" if n == 20 else "goal")
	if b.gold:
		s.mode = "end"
		var top := -1
		for m in s.me:
			top = maxi(top, m.points)
		for i in s.me.size():
			if s.me[i].points == top:
				s.best.append(i)
		play("tip")
	elif s.heroes.size() == 3:                              # the next one plays alone
		s.solo = (int(s.solo) + 1) % 3

# ---------------------------------------------------------------- the automatic players

func bot(p: int) -> int:
	return _think(p)

func _think(i: int) -> int:
	var m: Dictionary = s.me[i]
	var b: Dictionary = s.ball
	var own: int = i * 97 + int(s.luck)
	if s.mode != "play" or b.is_empty() or s.golden > SPIN_AT:
		return 0
	var rod := -1
	var least := 1e9
	for r in 4:                                             # which of my rods is it about
		if s.rods[r].hand != i:
			continue
		var dir := 1.0 if RODS[r].team == 0 else -1.0
		var ahead: float = (b.x + b.vx * 10.0 - RODS[r].x) * dir
		var far := absf(ahead) + (60.0 if ahead < -30.0 else 0.0)
		if far < least:
			least = far
			rod = r
	var out := 0
	var dir := 1.0 if RODS[rod].team == 0 else -1.0
	var late := 5.0 + 9.0 * Kit.noise(own + 1)
	var speed := absf(b.vx)
	var when: float = clampf((RODS[rod].x - b.x) / b.vx, 0.0, 26.0) if speed > 0.8 else 0.0
	var y: float = b.y + b.vy * maxf(when - late, 0.0)      # he sees a little late where it goes
	y += 15.0 * (Kit.noise(own + int(s.t / 45)) - 0.5)
	if absf(b.x - RODS[rod].x) > 260.0:
		y = lerpf(MID, y, 0.6)
	var near := 1e9
	var man := 0
	for q in RODS[rod].men.size():
		var at: float = MID + RODS[rod].men[q]
		if absf(y - at) > RODS[rod].way + 22.0:
			continue
		var far := absf(y - _man_y(rod, q))
		if far < near:
			near = far
			man = q
	var off: float = y - _man_y(rod, man)
	var aim: float = 7.0 * (1.0 if Kit.noise(own + int(s.t / 60)) < 0.5 else -1.0)      # a little beside the middle, so that it goes to a corner
	var blind: bool = int(s.t) - int(b.get("hit", -99)) < 9 + int(13.0 * Kit.noise(own + int(s.t / 40))) and (b.team != RODS[rod].team)      # he needs a moment to see the shot
	if absf(off - aim) > 6.0 and not blind:
		out |= Kit.DOWN if off > aim else Kit.UP
	var far: float = (b.x - RODS[rod].x) * dir
	var can: bool = far > -28.0 and far < 42.0 and absf(b.y - _man_y(rod, man)) < 23.0
	if m.st == "wind":
		var want := 4.0 + 20.0 * Kit.noise(own + int(s.t / 70) * 3)
		if can and m.t > want or m.t > 52 or can and speed > 3.0 and m.t > 3:
			return out
		return out | Kit.PUNCH
	if m.st == "" and m.many < 40:
		if can and speed < 5.0 and Kit.noise(own + int(s.t / 9)) < 0.75:
			return out | Kit.PUNCH
		if speed < 2.4 and far > -28.0 and far < 70.0 and Kit.noise(own + int(s.t / 30) + 9) < 0.25:
			return out | Kit.PUNCH                          # he lifts the legs early
	if s.still > 44 and not can and m.shake == 0 and s.t % 20 == int(19.0 * Kit.noise(own + 4)):
		return out | Kit.JUMP
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var tip := 0.0
	if s.mode == "end":
		tip = 0.2 * s.side * Kit.ease_in(Kit.span(s.clock, 16, 60)) + 0.012 * sin(s.clock * 0.6) * (1.0 - Kit.span(s.clock, 60, 90)) * Kit.span(s.clock, 50, 60)
	var shake: Vector2 = Vector2(4.0 * sin(s.knock * 1.7), 2.0 * sin(s.knock * 2.3)) * (s.knock / 16.0)
	var turn: float = tip + 0.018 * s.tilt
	var pivot := Vector2(480.0, 500.0) + shake
	Kit.shadow(c, Vector2(480, 520), 800.0)
	_lay(c, pivot, turn, Vector2.ZERO)
	_field(c)
	for r in 4:
		_rod(c, r)
	var list := []                                          # men and ball, the far ones first
	for r in 4:
		for q in RODS[r].men.size():
			list.append([_man_y(r, q), r, q])
	if not s.ball.is_empty() and s.ball.rod < 0:
		list.append([float(s.ball.y) + 0.5, -1, 0])
	list.sort_custom(func(a, b): return a[0] < b[0] or a[0] == b[0] and a[1] < b[1])
	for e in list:
		if e[1] < 0:
			_ball(c, pivot, turn)
		else:
			_man(c, pivot, turn, e[1], e[2])
	_lay(c, pivot, turn, Vector2.ZERO)
	_front(c)
	c.draw_set_transform(Vector2.ZERO)
	for b in s.bits:
		if b.c == 20:
			Kit.burst(c, Vector2(b.x, b.y), b.t, 46.0, Color("fff3c4"), int(b.x))
			continue
		var tone: Color = [Color("ff5f8f"), Color("ffd23f"), Color("35c4e8"), Color("7ad15a"), Color("ff8a3c")][b.c]
		c.draw_set_transform(Vector2(b.x, b.y), b.t * 0.2 + b.c, Vector2(1.0, 0.4 + 0.6 * absf(sin(b.t * 0.2))))
		c.draw_rect(Rect2(-5, -5, 10, 10), tone)
		c.draw_set_transform(Vector2.ZERO)
	for p in s.pops:
		var up := Kit.ease_out(Kit.span(p.t, 0, 24))
		Kit.text(c, "+%d" % p.n, Vector2(p.x, p.y - 40.0 * up), 34 + int(p.n / 2.0), Color(Hero.CLOTH[p.who].lightened(0.4), 1.0 - Kit.span(p.t, 50, 66)))
	if s.t < 110 or s.heroes.size() == 3 and s.mode == "play" and s.clock < 70:
		for r in 4:
			var i: int = s.rods[r].hand
			var at := Vector2(RODS[r].x, 168.0 - 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([at, at + Vector2(-14, -21), at + Vector2(14, -21)]), Hero.CLOTH[i])
	if s.mode == "end" and s.clock > 90:
		for q in s.best.size():
			Kit.burst(c, Vector2(480.0 + 300.0 * s.side - 90.0 * q * s.side, 170.0 + 40.0 * (q % 2)), (s.clock + q * 7) % 28, 52.0, Hero.CLOTH[s.best[q]].lightened(0.15), q)

## Everything on the table turns with it.
func _lay(c: CanvasItem, pivot: Vector2, turn: float, at: Vector2, more := 0.0, size := Vector2.ONE) -> void:
	c.draw_set_transform(pivot + ((at - Vector2(480, 500)) if at != Vector2.ZERO else Vector2(-480, -500)).rotated(turn), turn + more, size)

func _field(c: CanvasItem) -> void:
	for x in [150.0, 810.0]:                                # legs
		Kit.shape(c, PackedVector2Array([Vector2(x - 17, 500), Vector2(x + 17, 500), Vector2(x + 12, 560), Vector2(x - 12, 560)]), Color("5f3a22"), 4.0)
	Kit.shape(c, PackedVector2Array([Vector2(84, 286), Vector2(876, 286), Vector2(884, 500), Vector2(76, 500)]), Color("9b5c34"), 4.5)
	c.draw_rect(Rect2(88, 290, 784, 9), Color("c98050"))
	c.draw_rect(Rect2(LEFT - 8, TOP - 14, RIGHT - LEFT + 16, LOW - TOP + 28), Kit.INK)
	c.draw_rect(Rect2(LEFT - 4, TOP - 10, RIGHT - LEFT + 8, LOW - TOP + 20), Color("3f9a4f"))
	for q in 6:                                             # bands of grass
		if q % 2 == 0:
			c.draw_rect(Rect2(LEFT - 4 + 124.0 * q, TOP - 10, 124, LOW - TOP + 20), Color("4aa95a"))
	c.draw_rect(Rect2(LEFT - 4, TOP - 10, RIGHT - LEFT + 8, 9), Color(0, 0, 0, 0.25))
	var chalk := Color(0.95, 1.0, 0.92, 0.8)
	c.draw_line(Vector2(480, TOP - 8), Vector2(480, LOW + 8), chalk, 4.0)
	c.draw_arc(Vector2(480, MID), 46.0, 0, TAU, 40, chalk, 4.0)
	c.draw_circle(Vector2(480, MID), 6.0, chalk)
	for side in [-1.0, 1.0]:
		var x: float = 480.0 + side * 368.0
		c.draw_polyline(PackedVector2Array([Vector2(x, MID - 62), Vector2(x - side * 82.0, MID - 62), Vector2(x - side * 82.0, MID + 62), Vector2(x, MID + 62)]), chalk, 4.0)
		var hole := Rect2(Vector2(LEFT - 32.0 if side < 0.0 else RIGHT + 4.0, MID - GOAL), Vector2(28, GOAL * 2.0))
		c.draw_rect(hole.grow(4.0), Kit.INK)                # the goal, with a net in the colour of its team
		c.draw_rect(hole, Color("20182a"))
		for q in 6:
			c.draw_line(Vector2(hole.position.x, hole.position.y + 7 + 14 * q), Vector2(hole.end.x, hole.position.y + 7 + 14 * q), Color(1, 1, 1, 0.35), 2.0)
		for i in s.heroes.size():
			if _team(i) == (0 if side < 0.0 else 1):
				c.draw_line(Vector2(x - side * 1.0, MID - GOAL), Vector2(x - side * 1.0, MID + GOAL), Hero.CLOTH[i], 6.0)
	for q in 22:                                            # worn paint
		var at := Vector2(lerpf(LEFT + 10, RIGHT - 10, Kit.noise(q + 3)), lerpf(TOP, LOW, Kit.noise(q + 70)))
		c.draw_line(at, at + Vector2(12.0 + 22.0 * Kit.noise(q + 8), 3.0 * Kit.noise(q)), Color("6bbd72") if q % 3 != 0 else Color("a98a5c"), 3.0)

func _rod(c: CanvasItem, r: int) -> void:
	var x: float = RODS[r].x
	var o: float = s.rods[r].o
	var i: int = s.rods[r].hand
	for y in [288.0]:                                       # it lies on two posts
		c.draw_line(Vector2(x, y + 4), Vector2(x, y - ROD_Z), Kit.INK, 13.0)
		c.draw_line(Vector2(x, y + 4), Vector2(x, y - ROD_Z), Color("7c4526"), 7.0)
	c.draw_line(Vector2(x, 262.0 - ROD_Z + o * 0.5), Vector2(x, 494.0 - ROD_Z), Kit.INK, 11.0)
	c.draw_line(Vector2(x, 262.0 - ROD_Z + o * 0.5), Vector2(x, 494.0 - ROD_Z), Color("aebcc8"), 6.0)
	c.draw_line(Vector2(x - 1.5, 262.0 - ROD_Z + o * 0.5), Vector2(x - 1.5, 494.0 - ROD_Z), Color("eef6fb"), 2.0)
	Kit.disc(c, Vector2(x, 260.0 - ROD_Z + o * 0.5), 8.0, Hero.CLOTH[i], 3.0)

func _front(c: CanvasItem) -> void:
	Kit.shape(c, PackedVector2Array([Vector2(74, 490), Vector2(886, 490), Vector2(880, 526), Vector2(80, 526)]), Color("b36c3e"), 4.5)
	c.draw_line(Vector2(80, 495), Vector2(880, 495), Color("dd9a5e"), 5.0)
	Kit.box(c, Rect2(462, 501, 36, 19), Color("aebcc8"), 3.0)      # for the coins
	c.draw_line(Vector2(480, 505), Vector2(480, 516), Kit.INK, 4.0)
	for q in 5:                                             # the balls that have been in: beads on a wire, one side each
		for side in [-1.0, 1.0]:
			var on: bool = s.goals[0 if side < 0.0 else 1] > q
			Kit.disc(c, Vector2(480.0 + side * (330.0 - 24.0 * q), 510), 7.5, Color("fff4d8") if on else Color("7c4526"), 2.6)
	for r in 4:                                             # the handles
		var x: float = RODS[r].x
		var o: float = s.rods[r].o
		var i: int = s.rods[r].hand
		c.draw_line(Vector2(x, 492), Vector2(x, 492.0 - ROD_Z), Kit.INK, 13.0)
		c.draw_line(Vector2(x, 492), Vector2(x, 492.0 - ROD_Z), Color("7c4526"), 7.0)
		c.draw_line(Vector2(x, 492.0 - ROD_Z), Vector2(x, 510.0 - ROD_Z + o * 0.5), Kit.INK, 11.0)
		c.draw_line(Vector2(x, 492.0 - ROD_Z), Vector2(x, 510.0 - ROD_Z + o * 0.5), Color("aebcc8"), 6.0)
		var at := Vector2(x, 514.0 - ROD_Z + o * 0.5)
		Kit.limb(c, at, at + Vector2(0, 15), 6.0, 7.0, Hero.CLOTH[i], 3.4)
		var turn: float = s.rods[r].a
		for q in 3:                                         # stripes show how it turns
			var u := sin(turn + q * TAU / 3.0)
			if cos(turn + q * TAU / 3.0) > 0.0:
				c.draw_line(at + Vector2(4.5 * u, 0), at + Vector2(4.5 * u, 15), Hero.TRIM[i], 2.4)

func _ball(c: CanvasItem, pivot: Vector2, turn: float) -> void:
	var b: Dictionary = s.ball
	var at := Vector2(b.x, b.y)
	if s.mode == "goal":
		return
	if s.mode == "end":                                     # it lies on the edge and stays outside
		var u := Kit.ease_out(Kit.span(s.clock, 0, 30))
		at = Vector2(480.0 + 368.0 * s.side + 18.0 * s.side, MID).lerp(Vector2(480.0 - s.side * 80.0, 330.0), u)
		at.y -= 60.0 * Kit.swell(u)
	_lay(c, pivot, turn, at)
	c.draw_set_transform(pivot + (at - Vector2(480, 500)).rotated(turn), turn, Vector2(1.0, 0.42))
	c.draw_circle(Vector2.ZERO, 13.0 / (1.0 + b.z * 0.012), Color(0, 0, 0, 0.35))
	var mid: Vector2 = pivot + (at - Vector2(480, 500) + Vector2(0, -11.0 - b.z)).rotated(turn)
	c.draw_set_transform(Vector2.ZERO)
	_leather(c, mid, 11.5, b.roll, b.gold)
	if b.gold:
		for q in 6:
			var a: float = TAU * q / 6.0 + s.t * 0.05
			c.draw_line(mid + Vector2(cos(a), sin(a)) * 17.0, mid + Vector2(cos(a), sin(a)) * 24.0, Color("fff3b0"), 3.5)
	elif Vector2(b.vx, b.vy).length() > 7.0 and s.mode == "play":
		for q in 3:
			var off := Vector2(b.vx, b.vy).normalized() * -(15.0 + 9.0 * q)
			c.draw_circle(mid + off, 7.0 - 2.0 * q, Color(1, 1, 1, 0.4 - 0.1 * q))

func _leather(c: CanvasItem, at: Vector2, r: float, roll: float, gold: bool) -> void:
	Kit.disc(c, at, r, Color("ffcf2e") if gold else Color("fffaf0"), 3.2)
	for q in 3:                                             # spots that go round
		var a := roll + q * TAU / 3.0
		if cos(a) > -0.2:
			c.draw_circle(at + Vector2(sin(a) * r * 0.62, (q - 1) * r * 0.34), r * 0.26 * maxf(cos(a), 0.35), Color("b5781c") if gold else Kit.INK)
	c.draw_circle(at + Vector2(-r * 0.35, -r * 0.4), r * 0.2, Color.WHITE)

## One of them: he hangs with his chest on the rod, legs straight, arms stiff.
func _man(c: CanvasItem, pivot: Vector2, turn: float, r: int, q: int) -> void:
	var rod: Dictionary = s.rods[r]
	var i: int = rod.hand
	var m: Dictionary = s.me[i]
	var dir := 1.0 if RODS[r].team == 0 else -1.0
	var y := _man_y(r, q)
	var foot := Vector2(RODS[r].x, y)
	var a: float = rod.a
	var cloth: Color = Hero.CLOTH[i]
	var trim: Color = Hero.TRIM[i]
	var skin := Color("d9a074")
	var mid := foot + Vector2(0, -ROD_Z)
	var slip := 0.0
	var wins: bool = i in s.best
	if s.mode == "end":                                     # off the rods, down the field, into the goal
		var wait := 34.0 + 5.0 * ((r + q * 2) % 5)
		slip = Kit.ease_in(Kit.span(s.clock, wait, wait + 42.0))
		var pile := Vector2(480.0 + s.side * (330.0 - 30.0 * ((r * 3 + q) % 5)), MID - 30.0 + 22.0 * ((r + q) % 4) - 17.0 * ((r * 3 + q) % 3))
		mid = mid.lerp(pile + Vector2(0, -16), slip)
		a = lerpf(a, 1.5 * s.side * dir, minf(slip * 3.0, 1.0)) + 0.3 * sin(s.clock * 0.3 + r + q) * slip * (1.0 - Kit.span(s.clock, 90, 110))
		if wins and s.clock > 100:                          # he climbs out and cheers
			var up := Kit.overshoot(Kit.span(s.clock, 100.0 + 5 * q, 118.0 + 5 * q))
			a = lerpf(a, -0.2 * s.side * dir, up)
			mid += Vector2(-s.side * 46.0, -48.0) * up + Vector2(0, -12.0 * absf(sin(s.clock * 0.16 + q)) * up)
	if slip == 0.0:
		_lay(c, pivot, turn, foot, 0.0, Vector2(1.0, 0.36))
		c.draw_circle(Vector2.ZERO, 19.0, Color(0, 0, 0, 0.28))
		if s.heroes.size() > 2:                             # who belongs together
			c.draw_arc(Vector2.ZERO, 25.0, 0, TAU, 24, Color("ffffff") if RODS[r].team == 0 else Color("241a30"), 5.0)
	var k := SIZE
	_lay(c, pivot, turn, mid, -a * dir, Vector2(dir * k, k))
	var mood := "wood"
	var teeth: bool = s.ball.get("rod", -1) == r and s.ball.get("man", -1) == q
	if teeth:
		mood = "belly" if s.ball.t < 10 else "teeth"
	elif m.dizzy > 0 or s.golden > SPIN_AT and s.mode != "end":
		mood = "dizzy"
	elif m.glad > 0:
		mood = "glad"
	elif m.st == "wind" and m.t > 8:
		mood = "strain"
	elif s.mode == "goal":
		mood = "sad"
	if s.mode == "end":
		mood = "glad" if wins and s.clock > 100 else "ooh" if s.clock > 30 else mood
	var hip := Vector2(0, 38)
	var chest := Vector2(0, -2)
	var head := Vector2(3, -36)
	if teeth and s.ball.t < 10:                             # it folds him a little
		hip.x -= 9.0
		head.x += 9.0
	for f in 2:                                             # straight legs, feet together
		var tone := cloth.darkened(0.5 if f == 0 else 0.35)
		var x := -7.0 + 12.0 * f
		Kit.limb(c, hip + Vector2(x * 0.8, 0), Vector2(x, 82), 14, 11, tone, 4.2)
		Kit.limb(c, Vector2(x, 82), Vector2(x, 114), 11, 10, tone, 4.2)
		Kit.limb(c, Vector2(x, 116), Vector2(x + 17, 118), 10, 9, trim.darkened(0.2 * (1 - f)), 4.2)
	Kit.limb(c, chest + Vector2(-14, 0), chest + Vector2(-22, 36), 9, 8, skin.darkened(0.18), 4.0)      # the far arm, stiff
	Kit.disc(c, chest + Vector2(-23, 42), 10, trim.darkened(0.2), 4.0)
	Kit.limb(c, hip, chest, 18, 23, cloth, 4.2)
	c.draw_line(hip + Vector2(-16, 0), hip + Vector2(16, 0), trim, 8)
	var wave := sin(s.t * 0.17 + q) * 5.0
	for w in 2:
		var tail := PackedVector2Array([head + Vector2(-15, -5), head + Vector2(-31, 1 + w * 8 - wave * 0.4), head + Vector2(-46, 7 + w * 10 - wave)])
		c.draw_polyline(tail, Kit.INK, 10)
		c.draw_polyline(tail, trim, 5)
	Kit.disc(c, head, 20, skin, 4.2)
	c.draw_line(head + Vector2(-20, -7), head + Vector2(20, -9), trim, 9)
	_face(c, head, mood)
	if teeth:
		_leather(c, Vector2(11, 14) if s.ball.t < 10 else head + Vector2(17, 10), 17.0, 0.0, false)
	if s.mode == "end" and wins and s.clock > 100:
		var up := 6.0 * sin(s.clock * 0.3)
		Kit.limb(c, chest + Vector2(14, -2), Vector2(32, -64 - up), 10, 9, skin, 4.0)
		Kit.disc(c, Vector2(32, -70 - up), 11, trim, 4.0)
	else:
		Kit.limb(c, chest + Vector2(13, 0), chest + Vector2(19, 36), 10, 9, skin, 4.0)
		Kit.disc(c, chest + Vector2(20, 42), 11, trim, 4.0)
	if slip == 0.0:                                         # the clamp that holds him
		Kit.disc(c, Vector2(0, 0), 10, Color("aebcc8"), 4.0)
		c.draw_circle(Vector2(-2, -3), 3.0, Color.WHITE)
	c.draw_set_transform(Vector2.ZERO)

func _face(c: CanvasItem, head: Vector2, mood: String) -> void:
	for q in 2:
		var e := head + Vector2(3.0 + 11.0 * q, 2.0)
		match mood:
			"glad":
				c.draw_arc(e + Vector2(0, 2), 5.0, PI, TAU, 8, Kit.INK, 3.6)
			"strain":
				c.draw_line(e + Vector2(-4, -3 + 4 * q), e + Vector2(4, 1 - 4 * q), Kit.INK, 3.6)
			"dizzy":
				c.draw_circle(e, 6.8, Kit.INK)
				c.draw_circle(e, 5.2, Color.WHITE)
				c.draw_arc(e, 2.8, s.t * 0.5, s.t * 0.5 + 4.6, 9, Kit.INK, 2.2)
			_:
				var r := 6.4 if mood in ["ooh", "belly"] else 4.6
				c.draw_circle(e, r + 1.8, Kit.INK)
				c.draw_circle(e, r, Color.WHITE)
				c.draw_circle(e + Vector2(1.2, 1.4 if mood == "sad" else 0.0), 2.2, Kit.INK)
	var mouth := head + Vector2(9, 11)
	match mood:
		"glad":
			c.draw_arc(mouth + Vector2(-1, -3), 6.0, 0.2, PI - 0.2, 8, Kit.INK, 3.2)
		"sad":
			c.draw_arc(mouth + Vector2(-1, 3), 5.0, PI, TAU, 8, Kit.INK, 3.0)
		"ooh", "belly", "dizzy":
			c.draw_circle(mouth, 4.4, Kit.INK)
		"teeth":
			pass
		_:                                                  # a man of wood
			c.draw_line(mouth + Vector2(-6, 0), mouth + Vector2(5, 0), Kit.INK, 3.2)

func make_sounds() -> Dictionary:
	return {
		"kick": Synth.mix([Synth.tone(260, 140, 0.07, 0.45, "triangle"), Synth.hiss(0.03, 0.3, 0.2)]),
		"shot": Synth.mix([Synth.tone(210, 70, 0.13, 0.75, "triangle"), Synth.hiss(0.05, 0.6, 0.15)]),
		"block": Synth.mix([Synth.tone(330, 210, 0.06, 0.4, "triangle"), Synth.hiss(0.02, 0.25, 0.1)]),
		"wood": Synth.mix([Synth.tone(180, 120, 0.07, 0.4, "triangle"), Synth.hiss(0.02, 0.2, 0.3)]),
		"hop": Synth.tone(420, 300, 0.04, 0.16, "triangle"),
		"turn": Synth.hiss(0.09, 0.16, 0.4),
		"stop": Synth.mix([Synth.tone(900, 700, 0.03, 0.14, "triangle"), Synth.hiss(0.02, 0.12, 0.1)]),
		"spin": Synth.mix([Synth.hiss(1.4, 0.2, 0.5), Synth.tone(120, 300, 1.4, 0.2, "saw", 0.1)]),
		"knock": Synth.mix([Synth.tone(120, 60, 0.16, 0.75), Synth.hiss(0.05, 0.4, 0.3)]),
		"belly": Synth.mix([Synth.tone(170, 70, 0.22, 0.7), Synth.after(Synth.hiss(0.02, 0.05), Synth.tone(420, 260, 0.5, 0.14), 0.2)]),
		"spit": Synth.tone(300, 520, 0.09, 0.3),
		"goal": Synth.mix([Synth.tone(90, 60, 0.3, 0.7), Synth.after(Synth.tone(523, 523, 0.09, 0.24, "square"), Synth.after(Synth.tone(659, 659, 0.09, 0.24, "square"), Synth.tone(784, 784, 0.35, 0.24, "square"), 0.09), 0.09)]),
		"goal_back": Synth.mix([Synth.tone(80, 50, 0.4, 0.8), Synth.after(Synth.tone(659, 659, 0.09, 0.24, "square"), Synth.after(Synth.tone(784, 784, 0.09, 0.24, "square"), Synth.after(Synth.tone(1047, 1047, 0.09, 0.24, "square"), Synth.tone(1319, 1319, 0.45, 0.24, "square"), 0.09), 0.09), 0.09)]),
		"golden": Synth.after(Synth.tone(1319, 1319, 0.09, 0.2, "triangle"), Synth.after(Synth.tone(1568, 1568, 0.09, 0.2, "triangle"), Synth.tone(2093, 2093, 0.3, 0.2, "triangle"), 0.09), 0.09),
		"tip": Synth.mix([Synth.after(Synth.hiss(0.02, 0.05), Synth.mix([Synth.tone(70, 40, 1.0, 0.7), Synth.hiss(1.0, 0.35, 0.6)]), 0.3), Synth.after(Synth.hiss(0.02, 0.02), Synth.tone(784, 1568, 0.6, 0.2, "square", 0.02), 1.6)]),
	}
