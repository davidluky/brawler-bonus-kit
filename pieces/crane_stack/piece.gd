extends "res://kit/piece.gd"
## CRANE STACK, a party game for two. Port of Santos, a storm coming in from the sea.
## Storyboard
##   0 s     Two climbing cranes, a container already swinging on each hook, one on the quay. Any button lets go.
##   A drop  The hook opens, the container falls stretched, lands: everything holds 2 ticks, it flashes white, squashes,
##           dust at both ends, a deep boom, and the whole tower nods as one body. Dead centre: 4 still ticks, the clamps
##           shut green down the tower, a chime.
##   Miss    It tips over the edge, tumbles and crashes on the quay. A crooked tower creaks and sways for more than a second, then folds.
##   6, 13, 20 s  The wind: the sock fills and whistles first, then streaks of rain push towers and hooks.
##   11, 19 s     A pelican comes for the higher tower, sits on the edge and will not move: each new container, it flaps up,
##           complains and sits again. Its weight leans the tower; a crooked one groans, bends and folds under it.
##   From 10 s the camera pulls back as the towers climb, so the hooks stay on screen.
##   21 s    Golden containers, faster hooks. 26 s: a rope of light climbs both towers and stops at the lower one.
##           The winner's tower lights up in their colour from the quay to the roof, the winner jumps, the horn blows;
##           the loser folds up and gets the pelican on the head.
const PLAY := 26 * 60
const ENDING := 170
const FLOOR := 440.0
const BASE := [322.0, 638.0]
const MAST := [168.0, 792.0]
const WIDE := 92.0
const TALL := 27.0
const PULL := 0.62
const GOLD_AT := 21 * 60
const WINDS := [360, 780, 1200]
const PAINT := [Color("d8452f"), Color("2f7fc4"), Color("e8a22e"), Color("2fa37c"), Color("8a55b8"), Color("e6dccb")]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Crane stack", "city": "santos", "seconds": 26, "players": 4}

func start() -> void:
	s.luck = 0
	s.best = []         # three and four: the cranes that won
	if s.players > 2:
		s.luck = rand_int(0, 9999)
	s.cranes = []
	for i in _cranes():
		s.cranes.append({"boxes": [{"to": 0.0, "off": 0.0, "col": i, "lock": 0, "gold": false, "squash": 0.0, "flash": 0}], "phase": 0.0 if i == 0 else PI if i == 1 else PI * 0.5,
			"a": 0.0, "va": 0.0, "jib": FLOOR - 205.0, "load": 0, "col": 2 + i, "gold": false, "fall": {}, "wait": 0, "teeter": 0, "joint": 0, "err": 9.0 - 23.0 * i if i < 2 else 12.0,
			"perfect": 0, "calm": 0, "press": 0, "last": 0, "button": 0, "open": 0, "think": 40 + 34 * i if i < 2 else 57, "turn": 0})
	s.bits = []      # tumbling containers
	s.dust = []
	s.pops = []
	s.zoom = 1.0     # the camera pulls back as the towers climb
	s.wind = 0.0
	s.gust = 1.0
	s.hold = 0
	s.shake = 0
	s.rival = 0
	s.bird = {"st": "away", "t": 0, "who": 0, "x": -80.0, "y": 90.0, "side": 1.0, "fx": 0.0, "fy": 0.0, "hop": 0, "next": 660}
	s.win = -1
	if s.players > 2:
		for i in _cranes():
			for p: int in _crew(i):
				var place := _place_of(p)
				s.heroes[p].x = place.x
				s.heroes[p].y = 446.0
				s.heroes[p].dir = int(place.y)
		return
	s.heroes[0].x = 72.0
	s.heroes[0].y = 446.0
	if s.players > 1:
		s.heroes[1].x = 888.0
		s.heroes[1].y = 446.0
	else:
		s.other = Hero.make(1, 888.0, 446.0, -1)

## Three: three cranes, three towers. Four: two cranes, two friends on each, one container each in turn.
func _cranes() -> int:
	return 3 if s.players == 3 else 2

func _base(i: int) -> float:
	return 186.0 + 294.0 * i if s.players == 3 else BASE[i]

func _mast_x(i: int) -> float:
	return [36.0, 634.0, 924.0][i] if s.players == 3 else MAST[i]

func _crew(i: int) -> Array:
	if s.players < 3:
		return [i]
	return range(s.players).filter(func(p): return _crane_of(p) == i)

func _crane_of(p: int) -> int:
	if s.players < 3:
		return p
	return (p + int(s.luck)) % 3 if s.players == 3 else ((p + int(s.luck)) % 4) / 2

## Who lets go of the container that hangs there now.
func _who(i: int) -> int:
	var crew := _crew(i)
	return crew[int(s.cranes[i].turn) % crew.size()]

## Where somebody stands, and which way he looks.
func _place_of(p: int) -> Vector2:
	var i := _crane_of(p)
	if s.players == 3:
		return [Vector2(48, 1), Vector2(612, -1), Vector2(916, -1)][i]
	var second: bool = _crew(i).find(p) == 1
	return [Vector2(186 if second else 60, -1 if second else 1), Vector2(774 if second else 900, 1 if second else -1)][i]

func _desk_x(i: int) -> float:
	if s.players == 3:
		return [102.0, 453.0 + 147.0 * s.zoom, 862.0][i]
	return (128.0 if i == 0 else 832.0) - (5.0 - 10.0 * i if s.players == 4 else 0.0)

func _wins(i: int) -> bool:
	return i in s.best if s.players > 2 else s.win == 2 or s.win == i

func _hero(i: int) -> Dictionary:
	return s.heroes[i] if i < s.players else s.other

# ---------------------------------------------------------------- the rules of the tower, kept simple on purpose

## Where the middle of container n is, sideways from the middle of the quay stack: its own place plus the bend of the whole body.
func _side(k: Dictionary, n: int) -> float:
	var x := 0.0
	for i in n + 1:
		x += k.boxes[i].off
	return x + _bend(k, n)

func _bend(k: Dictionary, n: int) -> float:
	return k.a * pow(n / 9.0, 1.6)

func _roof(k: Dictionary) -> float:
	return FLOOR - TALL * k.boxes.size()

func _hook(i: int) -> Vector2:
	var k: Dictionary = s.cranes[i]
	var rope := 62.0
	var angle: float = sin(k.phase) * 0.98 + s.wind * 0.12
	return Vector2(_base(i) + sin(angle) * 104.0, k.jib + rope + cos(angle) * 34.0 - 10.0)

func tick(inputs: Array) -> void:
	for d in s.dust:
		d.t += 1
		d.x += d.vx
		d.vx *= 0.93
	s.dust = s.dust.filter(func(d): return d.t < 34)
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 46)
	s.shake = maxi(s.shake - 1, 0)
	var top := minf(s.cranes[0].jib, s.cranes[1].jib)
	if s.players == 3:
		top = minf(top, s.cranes[2].jib)
		_hero(_who(1)).x = 505.0 + 147.0 * s.zoom      # he stays in the gap between two towers when the camera pulls back
	s.zoom = lerpf(s.zoom, minf(1.0, (FLOOR - 62.0) / (FLOOR - top + 36.0)), 0.035)
	if s.hold > 0:
		s.hold -= 1
		s.t -= 1     # the clock waits too, so no event written as s.t == n is skipped by a freeze
		return
	_weather()
	for i in _cranes():
		var pressed := false
		var who := _who(i)
		if s.t < PLAY:
			if i < s.players:
				var now: int = inputs[_who(i)] & (Kit.PUNCH | Kit.KICK | Kit.JUMP)
				pressed = now & ~int(s.cranes[i].last) != 0
				s.cranes[i].last = now
			else:
				pressed = _wants(i)
		_crane(i, pressed)
		if s.t < PLAY or s.win < 0:
			for p: int in _crew(i):
				Hero.step(_hero(p), Kit.PUNCH if pressed and p == who else 0)
		else:
			for p: int in _crew(i):
				_hero(p).t += 1
	_bird()
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.y += b.vy
		b.vy += 0.5
		b.a += b.va
		if b.y > b.floor and b.vy > 0.0:
			b.y = b.floor
			if b.vy > 4.0:
				play("crash")
				s.shake = 7
				_puff(b.x, b.floor + 8.0, 6)
			b.vy *= -0.32
			b.vx *= 0.6
			b.va *= 0.45
	s.bits = s.bits.filter(func(b): return b.t < 100)
	if s.t < PLAY + 40:
		_count()
	if s.t == PLAY + 74:
		_decide()

func _count() -> void:
	for i in _cranes():
		var k: Dictionary = s.cranes[i]
		var points: int = (k.boxes.size() - 1) * 100 + k.perfect * 50
		for b in k.boxes:
			points += 100 if b.gold else 0
		if i < s.players:
			for p: int in _crew(i):
				s.score[p] = points
		else:
			s.rival = points

func _decide() -> void:
	if s.players > 2:
		var low := 0
		var points := []
		for i in _cranes():
			points.append(s.score[_who(i)])
		for i in _cranes():
			if points[i] == points.max():
				s.best.append(i)
				for p: int in _crew(i):
					Hero.cheer(_hero(p))
			if points[i] < points[low]:
				low = i
		s.win = 0
		play("horn")
		if s.best.size() < _cranes():
			s.bird = {"st": "land", "t": 0, "who": low, "x": 480.0, "y": 60.0, "side": 1.0, "fx": 480.0, "fy": 60.0, "hop": 0, "next": 99999}
		return
	var a: int = s.score[0]
	var b: int = s.score[1] if s.players > 1 else s.rival
	s.win = 2 if a == b else (0 if a > b else 1)
	play("horn")
	for i in _cranes():
		if s.win == 2 or s.win == i:
			Hero.cheer(_hero(i))
	if s.win < 2:
		s.bird = {"st": "land", "t": 0, "who": 1 - s.win, "x": 480.0, "y": 60.0, "side": 1.0, "fx": 480.0, "fy": 60.0, "hop": 0, "next": 99999}

func _weather() -> void:
	var blow := 0.0
	for i in 3:
		var at: int = WINDS[i]
		if s.t == at:
			s.gust = 1.0 if rand_int(0, 1) == 0 else -1.0
			play("whistle")
		if s.t == at + 55:
			play("wind")
		blow += Kit.span(s.t, at + 50, at + 75) * (1.0 - Kit.span(s.t, at + 130, at + 165))
	s.wind = blow * s.gust

func _crane(i: int, pressed: bool) -> void:
	var k: Dictionary = s.cranes[i]
	k.button = maxi(k.button - 1, 0)
	k.open = maxi(k.open - 1, 0)
	k.phase += 0.043 if s.t < GOLD_AT else 0.053
	k.jib = lerpf(k.jib, _roof(k) - 178.0, 0.05)
	for b in k.boxes:
		b.off = lerpf(b.off, b.to, 0.16)
		b.squash *= 0.8
		b.flash = maxi(b.flash - 1, 0)
		b.lock = maxi(b.lock - 1, 1) if b.lock > 0 else 0
	# the tower is one springy rod: its lean pulls it over, the spring pulls it back
	var n: int = k.boxes.size()
	var lean := _side(k, n - 1) - _bend(k, n - 1)
	var rest: float = lean * 0.22 + s.wind * (4.0 + n * 1.3)
	if s.bird.st == "sit" and s.bird.who == i:
		rest += s.bird.side * (12.0 + 1.4 * n)
	k.va += (rest - k.a) * 0.016
	k.va *= 0.972
	if k.teeter > 0:
		k.va += sin(k.teeter * 0.19) * 0.16
	k.a = clampf(k.a + k.va, -70.0, 70.0)
	_balance(i, k)
	if k.fall.is_empty():
		if k.wait > 0:
			k.wait -= 1
			if k.wait == 0 and s.t < PLAY:
				k.load = 0
				k.col = rand_int(0, 5)
				k.gold = s.t > GOLD_AT
				k.err = rand_float(-15, 15) if rand_int(0, 4) > 0 else rand_float(-40, 40)
				k.think = rand_int(24, 60)
		else:
			k.load += 1
			if pressed and k.load > 14:
				var at := _hook(i)
				k.fall = {"x": at.x, "y": at.y, "vx": cos(k.phase) * 0.9, "vy": 0.0, "t": 0}
				k.button = 10
				k.open = 18
				play("clank")
	else:
		var f: Dictionary = k.fall
		f.t += 1
		f.vy += PULL
		f.y += f.vy
		f.x += f.vx
		if f.y >= _roof(k):
			_land(i, k, f)

func _land(i: int, k: Dictionary, f: Dictionary) -> void:
	var n: int = k.boxes.size()
	var top: float = _base(i) + _side(k, n - 1)
	var d: float = f.x - top
	k.fall = {}
	k.wait = 16
	if s.players == 4:          # the next one is for his friend, who must let go of the button first
		k.turn = 1 - int(k.turn)
		k.last = -1
	if s.bird.st == "sit" and s.bird.who == i:   # it will not leave: it hops onto the new roof and complains
		s.bird.hop = 16
		play("squawk")
	if absf(d) > WIDE * 0.56:   # over the edge
		var dir := signf(d)
		play("knock")
		s.bits.append({"x": f.x, "y": _roof(k) + 4.0, "vx": dir * 1.7, "vy": -2.0, "a": 0.0, "va": dir * 0.085, "col": k.col, "gold": k.gold, "t": 0,
			"floor": FLOOR + rand_float(6, 24)})
		k.va += dir * 0.5
		return
	var good := absf(d) < 6.5
	var box := {"to": 0.0 if good else d, "off": d, "col": k.col, "lock": 0, "gold": k.gold, "squash": 0.34, "flash": 6}
	# the place is measured on the bent tower: keep it where the eye saw it
	k.boxes.append(box)
	box.off -= _bend(k, n) - _bend(k, n - 1)
	k.va += clampf(d * 0.028, -1.1, 1.1)
	k.boxes[n - 1].squash = 0.16
	play("boom")
	s.shake = maxi(s.shake, 4)
	s.hold = maxi(s.hold, 2)
	_puff(f.x - 46.0, _roof(k) + TALL, 3)
	_puff(f.x + 46.0, _roof(k) + TALL, 3)
	if good:
		k.perfect += 1
		k.teeter = 0
		s.hold = 4
		for j in k.boxes.size():
			var b: Dictionary = k.boxes[j]
			b.lock = 16 + (k.boxes.size() - j) * 3
			b.to *= 0.55
		k.va *= 0.3
		play("lock")
		s.pops.append({"x": f.x, "y": _roof(k) + 12.0, "t": 0, "points": 150 if not k.gold else 250})

## Everything above each joint must have its middle over the container below, or the tower starts to go.
func _balance(i: int, k: Dictionary) -> void:
	var n: int = k.boxes.size()
	var worst := 0.0
	var joint := 0
	var sum := 0.0
	for j in range(n - 2, -1, -1):
		sum += _side(k, j + 1)
		if k.boxes[j + 1].lock > 0 and k.boxes[j].lock > 0:   # clamped together
			continue
		var over := absf(sum / (n - 1 - j) - _side(k, j))
		if over > worst:
			worst = over
			joint = j
	k.calm = maxi(k.calm - 1, 0)
	var limit := 39.0 if k.calm == 0 else 70.0   # what is left of a folded tower gets a moment to settle
	if s.bird.st == "sit" and s.bird.who == i:   # the weight of a pelican on the roof is the last straw
		limit = 27.0
	if s.t >= PLAY:   # the count is done: the towers only sway now
		limit = 999.0
	if worst > limit:
		if k.teeter == 0:
			play("groan")
		k.joint = joint
		k.teeter += 1
		if k.teeter % 32 == 0:
			play("groan")
		if k.teeter >= 85:
			_collapse(i, k)
	else:
		k.teeter = maxi(k.teeter - 2, 0)

func _collapse(i: int, k: Dictionary) -> void:
	var from: int = k.joint + 1
	var dir := signf(_side(k, k.boxes.size() - 1) - _side(k, k.joint))
	if s.bird.st == "sit" and s.bird.who == i:
		_scare()
	for j in range(from, k.boxes.size()):
		var b: Dictionary = k.boxes[j]
		if b.lock > 0:
			k.perfect = maxi(k.perfect - 1, 0)
		s.bits.append({"x": _base(i) + _side(k, j), "y": FLOOR - TALL * (j + 1), "vx": dir * (0.8 + 0.5 * (j - from)), "vy": -0.6, "a": 0.0, "va": dir * rand_float(0.03, 0.08),
			"col": b.col, "gold": b.gold, "t": 0, "floor": FLOOR + rand_float(4, 26)})
	k.boxes.resize(from)
	for b in k.boxes:   # freed of the weight, what is left straightens up a little
		b.to *= 0.6
	k.teeter = 0
	k.calm = 100
	k.va = -dir * 0.9
	s.shake = 10
	play("groan")

func _puff(x: float, y: float, n: int) -> void:
	for j in n:
		s.dust.append({"x": x, "y": y, "vx": rand_float(-3.2, 3.2), "t": 0, "r": rand_float(6, 13)})

# ---------------------------------------------------------------- the pelican

func _perch() -> Vector2:
	var i: int = s.bird.who
	if s.win >= 0:
		var h := _hero(_who(i))
		return Vector2(h.x + h.dir * 4.0, h.y - 160.0)
	var k: Dictionary = s.cranes[i]
	return Vector2(_base(i) + _side(k, k.boxes.size() - 1) + s.bird.side * 24.0, _roof(k))

func _bird() -> void:
	var b: Dictionary = s.bird
	b.t += 1
	b.hop = maxi(b.hop - 1, 0)
	match b.st:
		"away":
			if s.t >= b.next and s.t < PLAY - 200:
				b.next = 1140 if s.t < 1140 else 99999
				var a: int = s.cranes[0].boxes.size()
				var z: int = s.cranes[1].boxes.size()
				b.who = 0 if a > z else (1 if z > a else rand_int(0, 1))
				if s.players == 3 and s.cranes[2].boxes.size() + rand_int(0, 1) > s.cranes[b.who].boxes.size():
					b.who = 2
				b.side = -1.0 if _side(s.cranes[b.who], s.cranes[b.who].boxes.size() - 1) < 0.0 else 1.0
				b.st = "land"
				b.t = 0
				b.fx = -90.0 if b.who == 1 else 1050.0
				b.fy = 70.0
				play("squawk")
		"land":
			var u := Kit.span(b.t, 0, 66 if s.win < 0 else 46)
			var to := _perch()
			b.x = lerpf(b.fx, to.x, Kit.ease_io(u))
			b.y = lerpf(b.fy, to.y, Kit.ease_io(u)) - 34.0 * Kit.swell(u)
			if u >= 1.0:
				b.st = "sit"
				b.t = 0
				play("plop")
				if s.win < 0:
					s.cranes[b.who].va += b.side * 0.9
		"sit":
			var to := _perch()
			b.x = to.x
			b.y = to.y
			if s.win < 0 and (b.t > 300 or s.t >= PLAY):
				_scare()
		"flee":
			b.x += b.side * (2.0 + b.t * 0.12)
			b.y -= 1.0 + b.t * 0.09
			if b.t > 90:
				b.st = "away"

func _scare() -> void:
	s.bird.st = "flee"
	s.bird.t = 0
	play("squawk")

# ---------------------------------------------------------------- the automatic players

## Where would it land if I let go now?
func _aim(i: int) -> float:
	var k: Dictionary = s.cranes[i]
	var at := _hook(i)
	var time := sqrt(2.0 * maxf(_roof(k) - at.y, 1.0) / PULL)
	return at.x + cos(k.phase) * 0.9 * time - _base(i) - _side(k, k.boxes.size() - 1)

func _wants(i: int) -> bool:
	var k: Dictionary = s.cranes[i]
	if k.wait > 0 or not k.fall.is_empty() or k.load < k.think:
		return false
	if absf(k.va) > 0.7 and k.load < k.think + 90:   # waits a little for a swaying tower to calm down
		return false
	# a crooked tower is answered on the other side
	var tip: float = -clampf(_side(k, k.boxes.size() - 1) * 0.35, -20.0, 20.0)
	return absf(_aim(i) - k.err - tip) < 4.5

func bot(p: int) -> int:
	var i := _crane_of(p)
	return Kit.PUNCH if s.t < PLAY and _who(i) == p and s.cranes[i].last == 0 and _wants(i) else 0

func finished() -> bool:
	return s.t >= PLAY + ENDING

# ---------------------------------------------------------------- drawing

## The cranes, towers and what falls from them are drawn through this camera: it pulls back as the towers climb,
## around the middle of the quay, so the hook stays on screen. The people, desks and wind sock are not scaled.
func _cam() -> Transform2D:
	var z: float = s.zoom
	return Transform2D(0.0, Vector2(z, z), 0.0, Vector2(480.0 * (1.0 - z), FLOOR * (1.0 - z)))

## Kit.shadow, but through the camera.
func _shade(c: CanvasItem, pos: Vector2, width: float, above := 0.0) -> void:
	var k := clampf(1.0 - above / 420.0, 0.25, 1.0)
	var cam := _cam()
	c.draw_set_transform_matrix(cam * Transform2D(0.0, Vector2(1.0, 0.24), 0.0, pos))
	c.draw_circle(Vector2.ZERO, width * 0.5 * k, Color(0.08, 0.03, 0.12, 0.42 * k))
	c.draw_set_transform_matrix(cam)

func draw(c: CanvasItem) -> void:
	var jolt: Vector2 = Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * s.shake * 0.35
	_sock(c)
	c.draw_set_transform_matrix(_cam())
	for i in _cranes():
		_mast(c, i)
	for i in _cranes():
		_tower(c, i, jolt)
	for i in _cranes():
		_jib(c, i)
	_line(c)
	for b in s.bits:
		var fade := 1.0 - Kit.span(b.t, 82, 100)
		if fade > 0.0:
			_shade(c, Vector2(b.x, b.floor + 12.0), 96.0 * fade, b.floor - b.y)
			_box(c, Transform2D(b.a, Vector2(fade, fade), 0.0, Vector2(b.x, b.y - 2.0)), b.col, b.gold, 0)
	for d in s.dust:
		var u: float = d.t / 34.0
		c.draw_circle(Vector2(d.x, d.y - 10.0 * u), d.r * (0.6 + u), Color(0.85, 0.78, 0.8, 0.55 * (1.0 - u)))
	for p in s.pops:
		Kit.burst(c, Vector2(p.x, p.y), p.t, 54.0, Color("8dffb0"), int(p.x))
		var up := Kit.overshoot(Kit.span(p.t, 0, 12))
		Kit.text(c, "+%d" % p.points, Vector2(p.x, p.y - 34.0 * up), int(24.0 / maxf(s.zoom, 0.6)), Color(0.75, 1.0, 0.8, 1.0 - Kit.span(p.t, 32, 46)))
	c.draw_set_transform(Vector2.ZERO)
	for i in _cranes():
		if s.players < 4:
			_desk(c, i)
		for p: int in _crew(i):
			_person(c, i, p)
		if s.players == 4:
			_desk(c, i)
	if s.players > 2:
		_arrows(c)
	if s.bird.st != "away":
		_pelican(c)
	_rain(c)
	c.draw_set_transform(Vector2.ZERO)

## At the start an arrow over each head; with four, all the time over the one of the two who has the button now.
func _arrows(c: CanvasItem) -> void:
	for p in s.players:
		var i := _crane_of(p)
		if s.t < 100 or s.players == 4 and s.t < PLAY and _who(i) == p:
			var h := _hero(p)
			var tip := Vector2(h.x + 4.0 * h.dir, h.y - 194.0 - 6.0 * absf(sin(s.t * 0.14)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[p])

## The two colours that have a shared drawing: name, width and height in list.json.
const BOX_ART := {0: ["container_red", 180.0, 83.0], 1: ["container_blue", 180.0, 84.0]}
## How wide the spreader drawing is on the hook, in game px.
const SPREAD := 52.0
## The pelican is drawn at this size of its shared drawing, sitting or flying.
const BIRD := 1.1

func _box(c: CanvasItem, form: Transform2D, col: int, gold: bool, lock: int, flash := 0, tint := Color(0, 0, 0, 0)) -> void:
	c.draw_set_transform_matrix(_cam() * form)
	var paint: Color = PAINT[col] if not gold else Color("ffd23f")
	var half := WIDE * 0.5
	var art: Array = [] if gold else BOX_ART.get(col, [])
	if not art.is_empty():   # red and blue: the shared drawing, squeezed to the same 92 x 27 as the boxes made by code
		c.draw_set_transform_matrix(_cam() * form * Transform2D(0.0, Vector2((WIDE + 2.0) / art[1], (TALL + 2.0) / art[2]), 0.0, Vector2(0, 1)))
		Kit.Art.put(c, "harbour", art[0], Vector2.ZERO)
		c.draw_set_transform_matrix(_cam() * form)
	else:
		_painted_box(c, paint)
	if gold:
		var shine := fmod(s.t * 2.2, 190.0) - 46.0
		if shine < 34.0:
			c.draw_line(Vector2(shine, -TALL + 3), Vector2(shine - 8, -3), Color(1, 1, 0.9, 0.85), 6.0)
	if lock > 0:   # twist locks at the feet
		var lit := lock > 1
		for x in [-half + 5, half - 5]:
			c.draw_rect(Rect2(x - 5, -4, 10, 8), Kit.INK)
			c.draw_rect(Rect2(x - 3, -2, 6, 4), Color("8dffb0") if lit else Color("3fbf74"))
		if lit:
			c.draw_rect(Rect2(-half, -TALL, WIDE, TALL), Color(0.7, 1.0, 0.8, 0.5 * Kit.span(lock, 1, 16)))
	if tint.a > 0.0:
		c.draw_rect(Rect2(-half, -TALL, WIDE, TALL), tint)
	if flash > 0:   # the tick it lands, it flashes white
		c.draw_rect(Rect2(-half, -TALL, WIDE, TALL), Color(1, 1, 0.95, 0.16 * flash))
	c.draw_set_transform_matrix(_cam())

## A container made by code: four of the six colours and the golden ones.
func _painted_box(c: CanvasItem, paint: Color) -> void:
	var half := WIDE * 0.5
	c.draw_rect(Rect2(-half - 1, -TALL - 1, WIDE + 2, TALL + 2), Kit.INK)
	c.draw_rect(Rect2(-half + 2, -TALL + 2, WIDE - 4, TALL - 4), paint.darkened(0.12))
	for j in 11:   # the folds of the steel
		c.draw_line(Vector2(-half + 9 + j * 5.6, -TALL + 5), Vector2(-half + 9 + j * 5.6, -5), paint.darkened(0.38), 2.2)
		c.draw_line(Vector2(-half + 11.2 + j * 5.6, -TALL + 5), Vector2(-half + 11.2 + j * 5.6, -5), paint.lightened(0.18), 1.4)
	c.draw_rect(Rect2(half - 21, -TALL + 4, 16, TALL - 8), paint.darkened(0.05))   # the doors and their bars
	for j in 3:
		c.draw_line(Vector2(half - 18 + j * 5, -TALL + 4), Vector2(half - 18 + j * 5, -4), Color("efe6e2") if j != 1 else Kit.INK, 1.6)
	c.draw_line(Vector2(-half + 2, -TALL + 3), Vector2(half - 2, -TALL + 3), paint.lightened(0.42), 3.0)
	c.draw_line(Vector2(-half + 2, -3), Vector2(half - 2, -3), paint.darkened(0.42), 3.0)
	c.draw_line(Vector2(-half + 14, -7), Vector2(-half + 17, -13), Color("7a3a22"), 2.5)
	for x in [-half + 3.5, half - 3.5]:
		for y in [-TALL + 3.5, -3.5]:
			c.draw_rect(Rect2(x - 3.5, y - 3.5, 7, 7), Kit.INK)
			c.draw_rect(Rect2(x - 2, y - 2, 4, 4), Color("cfc6d2"))

func _tower(c: CanvasItem, i: int, jolt: Vector2) -> void:
	var k: Dictionary = s.cranes[i]
	_shade(c, Vector2(_base(i), FLOOR + 1.0), 128.0)
	c.draw_rect(Rect2(_base(i) - 56, FLOOR, 112, 6), Kit.INK)
	c.draw_rect(Rect2(_base(i) - 54, FLOOR + 1, 108, 3), Color("ffd23f"))
	var n: int = k.boxes.size()
	for j in n:
		var b: Dictionary = k.boxes[j]
		var turn: float = (_bend(k, j + 1) - _bend(k, j)) / TALL
		if k.teeter > 0 and j > k.joint:
			turn += sin(k.teeter * 0.45 + j) * 0.03
		var at := Vector2(_base(i) + _side(k, j), FLOOR - TALL * j)
		if j > 0:
			at += jolt * (float(j) / n)
		var tint := Color(0, 0, 0, 0)
		if s.win >= 0 and _wins(i):   # the winner's tower lights up in their colour, from the quay to the roof
			var wave: float = (s.t - PLAY - 74) * 0.45 - j
			if wave > 0.0:
				tint = Hero.CLOTH[_crew(i)[j % _crew(i).size()]].lightened(0.45)
				tint.a = 0.85 if wave < 2.0 else 0.42 + 0.16 * sin(s.t * 0.25 - j * 0.7)
		_box(c, Transform2D(turn, Vector2(1.0 + b.squash * 0.35, 1.0 - b.squash), 0.0, at), b.col, b.gold, b.lock, b.flash, tint)
	if k.teeter > 0:   # it is about to go: rust falls from the bad joint
		var at := Vector2(_base(i) + _side(k, k.joint), FLOOR - TALL * (k.joint + 1))
		for j in 6:
			var u := fmod(k.teeter * 0.05 + j * 0.17, 1.0)
			c.draw_circle(at + Vector2(-44 + j * 17, 40 * u * u), 2.8 * (1.0 - u * 0.5), Color("ffb35c"))

func _mast(c: CanvasItem, i: int) -> void:
	var k: Dictionary = s.cranes[i]
	var x: float = _mast_x(i)
	var top: float = k.jib
	var col := Color("ef7d2d")
	_shade(c, Vector2(x, FLOOR + 2.0), 80.0)
	for side in [-11.0, 11.0]:
		c.draw_line(Vector2(x + side, FLOOR), Vector2(x + side, top), Kit.INK, 9.0)
	var y := FLOOR
	var turn := 1.0
	while y - 24.0 > top:
		c.draw_line(Vector2(x - 11 * turn, y), Vector2(x + 11 * turn, y - 24), Kit.INK, 6.0)
		c.draw_line(Vector2(x - 11 * turn, y), Vector2(x + 11 * turn, y - 24), col.darkened(0.25), 2.8)
		y -= 24.0
		turn = -turn
	for side in [-11.0, 11.0]:
		c.draw_line(Vector2(x + side, FLOOR), Vector2(x + side, top), col if side < 0 else col.darkened(0.2), 4.5)
	Kit.box(c, Rect2(x - 26, FLOOR - 8, 52, 14), Color("6b6278"))

func _jib(c: CanvasItem, i: int) -> void:
	var k: Dictionary = s.cranes[i]
	var dir := 1.0 if i == 0 else -1.0
	var x: float = _mast_x(i)
	var y: float = k.jib
	var col := Color("ef7d2d")
	var tip := x + dir * 212.0
	for pair in [[Vector2(x - dir * 48, y), Vector2(tip, y)], [Vector2(x, y - 20), Vector2(tip, y - 3)], [Vector2(x - dir * 48, y), Vector2(x, y - 20)]]:
		c.draw_line(pair[0], pair[1], Kit.INK, 9.0)
	for j in 9:
		var u := j / 9.0
		c.draw_line(Vector2(x + dir * 212 * u, y), Vector2(x + dir * 212 * (u + 0.055), y - 20 + 17 * (u + 0.055)), Kit.INK, 4.5)
		c.draw_line(Vector2(x + dir * 212 * u, y), Vector2(x + dir * 212 * (u + 0.055), y - 20 + 17 * (u + 0.055)), col.lightened(0.1), 2.0)
	for pair in [[Vector2(x - dir * 48, y), Vector2(tip, y)], [Vector2(x, y - 20), Vector2(tip, y - 3)], [Vector2(x - dir * 48, y), Vector2(x, y - 20)]]:
		c.draw_line(pair[0], pair[1], col, 4.5)
	Kit.box(c, Rect2(x - dir * 48 - 13, y - 2, 26, 20), Color("6b6278"))
	Kit.shape(c, PackedVector2Array([Vector2(x - 15, y + 2), Vector2(x + 15, y + 2), Vector2(x + 12, y + 28), Vector2(x - 12, y + 28)]), Hero.CLOTH[_who(i)], 3.0)
	c.draw_rect(Rect2(x - 9, y + 8, 18, 10), Color("bff1ff"))
	# trolley, ropes, spreader and what hangs from it
	var pivot := Vector2(_base(i), y + 5.0)
	Kit.box(c, Rect2(pivot.x - 15, pivot.y - 7, 30, 10), Color("ffd23f"))
	var held: bool = k.fall.is_empty() and k.wait == 0 and s.t < PLAY
	var hook := _hook(i)
	var lean := (hook.x - pivot.x) / 260.0
	# the spreader is the shared drawing, made small; its claws rest on the roof of the container and the two ropes
	# of the trolley meet its own rope
	var turn := -lean * 0.6
	var feet := hook + Vector2(0, -TALL + 1.0).rotated(turn)
	if k.open > 0:
		feet.y -= 9.0 * Kit.swell(k.open / 18.0)
	var top := feet + Vector2(0, -SPREAD * 131.0 / 180.0 * 0.85).rotated(turn)   # a little lower than drawn: the ropes are short
	for side in [-1.0, 1.0]:
		c.draw_line(pivot + Vector2(9 * side, 2), top, Kit.INK, 4.5)
		c.draw_line(pivot + Vector2(9 * side, 2), top, Color("cfc6d2"), 1.6)
	c.draw_set_transform_matrix(_cam() * Transform2D(turn, Vector2(1.0, 0.85), 0.0, feet))
	Kit.Art.put(c, "harbour", "spreader", Vector2.ZERO, Color.WHITE, SPREAD / 180.0)
	c.draw_set_transform_matrix(_cam())
	if held:
		var grow := Kit.overshoot(Kit.span(k.load, 0, 12))
		_box(c, Transform2D(-lean * 0.6, Vector2(maxf(grow, 0.1), maxf(grow, 0.1)), 0.0, hook), k.col, k.gold, 0)
	if not k.fall.is_empty():
		var f: Dictionary = k.fall
		var stretch: float = minf(f.vy * 0.012, 0.14)
		for j in 3:
			c.draw_line(Vector2(f.x - 30 + j * 30, f.y - TALL - 6), Vector2(f.x - 30 + j * 30, f.y - TALL - 8 - f.vy * 3.5), Color(1, 1, 1, 0.5), 3.0)
		_box(c, Transform2D(f.vx * 0.03, Vector2(1.0 - stretch * 0.5, 1.0 + stretch), 0.0, Vector2(f.x, f.y)), k.col, k.gold, 0)

func _desk(c: CanvasItem, i: int) -> void:
	var k: Dictionary = s.cranes[i]
	var x := _desk_x(i)
	var y := 452.0
	Kit.shadow(c, Vector2(x, y), 62.0)
	Kit.shape(c, PackedVector2Array([Vector2(x - 20, y), Vector2(x - 15, y - 72), Vector2(x + 15, y - 72), Vector2(x + 20, y)]), Color("6b6278"), 3.0)
	for j in 4:
		c.draw_line(Vector2(x - 14 + j * 9, y - 6), Vector2(x - 8 + j * 9, y - 16), Color("ffd23f"), 5.0)
	var down := 9.0 * Kit.swell(k.button / 10.0)
	var ready: bool = k.fall.is_empty() and k.wait == 0 and s.t < PLAY
	var lamp := Color("ff4a3d") if ready else Color("8f2f3c")
	Kit.box(c, Rect2(x - 21, y - 80, 42, 9), Color("cfc6d2"))
	Kit.limb(c, Vector2(x - 9, y - 86 + down), Vector2(x + 9, y - 86 + down), 8.0, 8.0, lamp)
	if ready and int(s.t) % 40 < 14 and s.t < 240:
		c.draw_arc(Vector2(x, y - 88), 24.0, PI, TAU, 16, Color("ffe08a"), 4.0)

func _person(c: CanvasItem, i: int, p: int) -> void:
	var h := _hero(p)
	if s.win >= 0 and not _wins(i):   # he folds up, hands on his knees, and carries a pelican
		var sad := h.duplicate()
		sad.st = "guard"
		var u := Kit.ease_io(Kit.span(s.t, PLAY + 80, PLAY + 105))
		sad.z = 0.0
		c.draw_set_transform(Vector2.ZERO)
		Hero.draw(c, sad, s.t)
		for j in 3:   # a drop of sweat now and then
			var v := fmod(s.t * 0.022 + j * 0.33, 1.0)
			c.draw_circle(Vector2(h.x + (-26 + j * 26) * (1.0 + v), h.y - 176.0 + 46.0 * v * v), 4.5 * u, Kit.INK)
			c.draw_circle(Vector2(h.x + (-26 + j * 26) * (1.0 + v), h.y - 176.0 + 46.0 * v * v), 3.0 * u, Color("a8ecff"))
		return
	Hero.draw(c, h, s.t)

## The end without words: a rope of light climbs from the quay and stops at the lower roof; then the higher one shines.
func _line(c: CanvasItem) -> void:
	if s.t < PLAY + 10:
		return
	var roofs := []
	for k in s.cranes:
		roofs.append(_roof(k))
	var u := Kit.ease_io(Kit.span(s.t, PLAY + 10, PLAY + 72))
	for i in _cranes():
		var y := maxf(lerpf(FLOOR, roofs.min(), u), roofs[i])
		var x: float = _base(i)
		c.draw_line(Vector2(x - 84, y), Vector2(x + 84, y), Kit.INK, 8.0)
		for j in 9:
			c.draw_circle(Vector2(x - 80 + j * 20, y), 5.0, Color("fff1a8") if (j + s.t / 5) % 3 != 0 else Color("ff8a3c"))
	if s.win < 0:
		return
	for i in _cranes():
		if _wins(i):
			var at := Vector2(_base(i) + _side(s.cranes[i], s.cranes[i].boxes.size() - 1), roofs[i])
			for j in 26:
				var age := fmod(s.t * 0.017 + Kit.noise(j) , 1.0)
				var p := at + Vector2((Kit.noise(j + 60) - 0.5) * 260.0 * age, -110.0 * Kit.swell(age * 0.75) + 60.0 * age * age)
				var turn: float = s.t * 0.2 + j
				var d := Vector2(cos(turn), sin(turn * 0.7)) * 6.0
				c.draw_line(p - d * 1.3, p + d * 1.3, Kit.INK, 8.0)
				c.draw_line(p - d, p + d, PAINT[j % 6].lightened(0.15), 5.0)

func _pelican(c: CanvasItem) -> void:
	var b: Dictionary = s.bird
	var fly: bool = b.st != "sit" or b.hop > 4   # a container lands under it: it flaps up and sits again
	var dir := 1.0
	if b.st == "land":
		dir = 1.0 if _perch().x > b.fx else -1.0
	elif b.st == "flee":
		dir = b.side
	else:
		dir = -1.0 if b.who == 0 else 1.0
		if s.win >= 0:
			dir = -dir
	var plop := Kit.swell(Kit.span(b.t, 0, 12)) * 0.22 if not fly else 0.0
	var base := _cam() if s.win < 0 else Transform2D()   # on a tower it lives in the camera, on a head it does not
	var lift := 16.0 * Kit.swell(1.0 - b.hop / 16.0) if b.hop > 0 else 0.0
	c.draw_set_transform_matrix(base * Transform2D(0.0, Vector2(dir * BIRD * (1.0 + plop), BIRD * (1.0 - plop)), 0.0, Vector2(b.x, b.y - lift)))
	if not fly:   # sitting, it is the shared drawing; it looks to +x like the one made by code
		Kit.Art.put(c, "harbour", "pelican", Vector2.ZERO)
		c.draw_set_transform(Vector2.ZERO)
		return
	# Flying there is no drawing: the same bird by code, in the colours and the size of the drawing (77 x 74, feet at 0)
	var cream := Color("fdf4e3")
	var brown := Color("954629")
	var dark := Color("522a23")
	var light := Color("b46d4e")
	var bill := Color("e57b2c")
	for x in [-6.0, 5.0]:   # the feet tucked back
		c.draw_line(Vector2(x, -14), Vector2(x - 15, -9), Kit.INK, 6.5)
		c.draw_line(Vector2(x, -14), Vector2(x - 15, -9), bill, 3.0)
	Kit.shape(c, PackedVector2Array([Vector2(-37, -14), Vector2(-28, -24), Vector2(-10, -31), Vector2(10, -32), Vector2(19, -24), Vector2(15, -14), Vector2(-4, -10), Vector2(-24, -11)]), cream, 3.0)
	Kit.shape(c, PackedVector2Array([Vector2(-38, -14), Vector2(-28, -24), Vector2(-20, -18), Vector2(-26, -11)]), dark, 2.5)   # the brown tail
	c.draw_line(Vector2(-18, -13), Vector2(12, -14), Color("fae1b5"), 4.0)
	var head := Vector2(8, -61)
	Kit.limb(c, Vector2(13, -26), Vector2(16, -44), 7.5, 6.0, cream)
	Kit.limb(c, Vector2(16, -44), head, 6.0, 6.0, cream)
	Kit.disc(c, head, 8.5, cream)
	c.draw_line(head + Vector2(-6, -6), head + Vector2(-12, -11), Color("fae1b5"), 4.0)   # the tuft
	# the long bill and its pouch, as in the drawing
	var gape := 2.0 + 4.0 * Kit.swell(Kit.span(int(b.t) % 80, 20, 46))
	Kit.shape(c, PackedVector2Array([head + Vector2(4, 2), head + Vector2(30, 15), head + Vector2(22, 15 + gape), head + Vector2(10, 11 + gape), head + Vector2(3, 7)]), Color("edb76c"), 2.5)
	Kit.shape(c, PackedVector2Array([head + Vector2(3, -4), head + Vector2(18, 2), head + Vector2(30, 13), head + Vector2(27, 16), head + Vector2(4, 4)]), bill, 2.5)
	c.draw_circle(head + Vector2(1, -3), 3.2, Kit.INK)
	c.draw_circle(head + Vector2(1, -3), 2.2, Color("ffd23f"))
	c.draw_circle(head + Vector2(1.5, -3), 1.0, Kit.INK)
	var beat := sin(b.t * 0.42)
	if absf(beat) < 0.35:
		beat = 0.35 if beat >= 0.0 else -0.35
	for f: Vector4 in [Vector4(-12, 47, -23, 68), Vector4(-16, 45, -31, 61), Vector4(-20, 41, -38, 50)]:   # three dark fingers
		Kit.limb(c, _up(f.x, -31.0, f.y, beat), _up(f.z, -31.0, f.w, beat), 4.5, 2.5, dark, 2.0)
	var wing := PackedVector2Array([_up(9, -28, 0, beat), _up(4, -31, 30, beat), _up(-8, -31, 50, beat), _up(-20, -31, 46, beat),
			_up(-27, -30, 32, beat), _up(-29, -29, 20, beat), _up(-22, -28, 10, beat), _up(-14, -28, 0, beat)])   # the brown arm
	Kit.shape(c, wing, brown, 2.5)
	c.draw_line(_up(5, -30, 8, beat), _up(-5, -31, 44, beat), light, 4.5)   # the pale edge in front, as on the drawing
	for j in 3:
		c.draw_line(_up(-12 - j * 5, -30, 38 - j * 4, beat), _up(-20 - j * 3, -29, 18 - j * 3, beat), dark, 2.0)
	c.draw_set_transform(Vector2.ZERO)

## A point of the flying wing: z is how far it goes up (beat 1) or down (beat -1).
func _up(x: float, y: float, z: float, beat: float) -> Vector2:
	return Vector2(x, y - z * beat)

## The wind sock between the towers says it before the wind comes.
func _sock(c: CanvasItem) -> void:
	var foot := 480.0 if s.players != 3 else 334.0
	var pole := Vector2(foot, 262)
	c.draw_line(Vector2(foot, 440), pole, Kit.INK, 8.0)
	c.draw_line(Vector2(foot, 440), pole, Color("cfc6d2"), 3.5)
	Kit.shadow(c, Vector2(foot, 441), 34.0)
	var full := absf(s.wind)
	for at: int in WINDS:
		full = maxf(full, 0.75 * Kit.span(s.t, at, at + 30) * (1.0 - Kit.span(s.t, at + 130, at + 165)))
	var dir: float = s.gust
	var a := pole + Vector2(0, 5)
	for j in 5:
		var droop := lerpf(1.45, 0.05, full) + sin(s.t * (0.08 + 0.3 * full) - j * 0.9) * (0.08 + 0.16 * full)
		var z := a + Vector2(cos(droop) * dir, sin(droop)) * 14.0
		Kit.limb(c, a, z, 12.0 - j * 1.6, 10.6 - j * 1.6, Color("ff6a3c") if j % 2 == 0 else Color("fff1e0"), 2.5)
		a = z
	Kit.disc(c, pole, 4.5, Color("ffd23f"))

func _rain(c: CanvasItem) -> void:
	var w: float = s.wind
	if absf(w) < 0.05:
		return
	for j in 34:
		var speed := 13.0 + 9.0 * Kit.noise(j)
		var x := fposmod(Kit.noise(j + 100) * 1100.0 + s.t * speed * signf(w), 1100.0) - 70.0
		var y := fposmod(Kit.noise(j + 200) * 520.0 + s.t * 2.4, 520.0)
		c.draw_line(Vector2(x, y), Vector2(x - signf(w) * (26.0 + 36.0 * Kit.noise(j + 7)), y - 5.0), Color(0.82, 0.9, 1.0, 0.42 * absf(w)), 2.2)

func make_sounds() -> Dictionary:
	return {
		"clank": Synth.mix([Synth.tone(900, 760, 0.09, 0.25, "square"), Synth.hiss(0.05, 0.4, 0.1)]),
		"boom": Synth.mix([Synth.tone(82, 34, 0.5, 0.8), Synth.tone(196, 150, 0.22, 0.22, "square"), Synth.hiss(0.25, 0.3, 0.8)]),
		"lock": Synth.after(Synth.tone(1175, 1175, 0.12, 0.22, "square"), Synth.mix([Synth.tone(1760, 1760, 0.45, 0.28), Synth.tone(2637, 2637, 0.3, 0.14)]), 0.07),
		"knock": Synth.mix([Synth.tone(240, 120, 0.15, 0.5, "triangle"), Synth.hiss(0.07, 0.3, 0.3)]),
		"crash": Synth.mix([Synth.hiss(0.5, 0.5, 0.4), Synth.tone(130, 40, 0.35, 0.6), Synth.tone(523, 480, 0.3, 0.12, "square")]),
		"groan": Synth.mix([Synth.tone(95, 150, 0.45, 0.28, "saw", 0.12), Synth.tone(143, 118, 0.45, 0.2, "saw", 0.1)]),
		"whistle": Synth.mix([Synth.tone(620, 1150, 0.8, 0.14, "sine", 0.3), Synth.hiss(0.8, 0.1, 0.3)]),
		"wind": Synth.mix([Synth.hiss(1.5, 0.4, 0.9), Synth.tone(300, 210, 1.3, 0.08, "sine", 0.3)]),
		"squawk": Synth.after(Synth.tone(520, 300, 0.16, 0.3, "saw"), Synth.tone(430, 230, 0.24, 0.3, "saw"), 0.15),
		"plop": Synth.mix([Synth.tone(330, 95, 0.16, 0.45), Synth.hiss(0.06, 0.15, 0.6)]),
		"horn": Synth.mix([Synth.tone(147, 147, 1.5, 0.3, "saw", 0.05), Synth.tone(185, 185, 1.5, 0.24, "saw", 0.05), Synth.tone(220, 220, 1.5, 0.2, "square", 0.05)]),
	}
