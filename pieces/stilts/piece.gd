extends "res://kit/piece.gd"
## ON STILTS, a party game for one to four friends, high above a street in Rio.
## Storyboard
##   0 s     They stand up, as high as the first floor, long striped trousers down to the ground. An arrow over each head.
##   Walk    Hold a side, and punch, kick, punch, kick: left stilt, right stilt. The body comes a moment after the feet.
##           Twice the same stilt: legs apart. Without a side the stilt comes back under the body.
##   Lean    The body tips over, slowly and then faster. The pad pushes it back, and so does a step to the side it falls to.
##           From a certain angle on the arms go round like a windmill: last chance.
##   Flags   Whoever comes under one pulls it from the line: 10, a golden one 30. New ones run along the line.
##   Shove   Guard: the neighbour is in trouble, and he himself a little too.
##   Fall    It takes very long. He lands sitting, in confetti, with legs across the street. Three seconds, then he is up again.
##           A butterfly loves people who have only just saved themselves.
##   20 s    The line comes down and a band of children marches below, between the stilts. One stilt on every beat: 15.
##   26 s    The best one bows. Too low.
const PLAY := 1200
const BEAT := 32
const BEATS := 11
const LAST := PLAY + BEAT * BEATS
const ENDING := 150
const HIP := 198.0              # so high is the hip over the street
const FALLS := 0.56             # the angle from which nobody comes back
const SLOTS := 13

func info() -> Dictionary:
	return {"kind": "bonus", "title": "On stilts", "city": "rio", "seconds": 28, "versus": true, "players": 4}

func start() -> void:
	s.luck = rand_int(0, 9999)
	if s.players == 1:
		s.rival = 0
		s.heroes.append(Hero.make(1, 600.0, 440.0, -1))
	var n: int = s.heroes.size()
	s.me = []
	for i in n:
		var place: int = (i + int(s.luck)) % n
		var x := 480.0 + (place - (n - 1) * 0.5) * (300.0 if n < 3 else 230.0 if n == 3 else 210.0)
		s.me.append({"place": place, "l": x - 17.0, "r": x + 17.0, "from": 0.0, "to": 0.0, "up": 0, "which": 0, "a": 0.0, "va": rand_float(-0.002, 0.002), "bx": x, "vx": 0.0,
			"old": 0, "side": 0, "fall": 0, "way": 1, "falls": 0, "points": 0, "push": 0, "near": 0, "saved": 0, "grab": 0, "beat": -1, "dir": 1, "glad": 0, "walk": 0})
		s.heroes[i].x = x
		s.heroes[i].y = _lane(i)
	s.flags = []
	for row in _rows():
		for q in SLOTS:
			s.flags.append({"row": row, "q": q, "st": 1 if rand_int(0, 9) < 6 else 0, "t": 0, "gold": rand_int(0, 7) == 0, "tone": rand_int(0, 3)})
	s.wind = {"t": -200, "dir": 1}
	s.moth = {"x": -60.0, "y": 200.0, "on": -1, "t": 0, "sit": 0}
	s.bits = []
	s.pops = []
	s.best = []
	s.hold = 0
	_count()

func _rows() -> int:
	return 2 if s.heroes.size() == 4 else 1

func _lane(i: int) -> float:
	var n: int = s.heroes.size()
	if n == 4:
		return [432.0, 446.0, 474.0, 486.0][[0, 2, 1, 3][s.me[i].place]]
	return 448.0 + 14.0 * s.me[i].place

func _row(i: int) -> int:
	return 1 if s.heroes.size() == 4 and _lane(i) > 460.0 else 0

func _flag_at(f: Dictionary) -> Vector2:
	var x: float = 60.0 + 70.0 * f.q
	return Vector2(x, (96.0 if f.row == 0 and _rows() == 2 else 118.0 if _rows() == 1 else 142.0) + 9.0 * sin(x / 960.0 * PI * 3.0))

func _count() -> void:
	for i in s.heroes.size():
		s.heroes[i].x = s.me[i].bx
		s.heroes[i].y = _lane(i)
		if i < s.players:
			s.score[i] = s.me[i].points
		else:
			s.rival = s.me[i].points

func _pop(x: float, y: float, n: int, who: int) -> void:
	s.pops.append({"x": x, "y": y, "t": 0, "n": n, "who": who})

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 54)
	for b in s.bits:
		b.t += 1
		b.x += b.vx + sin(b.t * 0.2 + b.c) * 0.8
		b.vx *= 0.96
		b.vy = minf(b.vy + 0.16, 1.7)
		b.y += b.vy
	s.bits = s.bits.filter(func(b): return b.t < 80)
	if s.hold > 0:
		s.hold -= 1
		s.t -= 1
		return
	var hands := []
	for i in s.heroes.size():
		hands.append(inputs[i] if i < s.players else _think(i))
	_weather()
	for i in s.heroes.size():
		if s.t < LAST:
			_body(i, hands[i])
		else:
			_after(i)
	if s.t < LAST:
		_shoves(hands)
	for i in s.heroes.size():
		s.me[i].old = hands[i]
	_apart()
	_butterfly()
	if s.t < PLAY:
		_flags()
	elif s.t < LAST:
		_march()
	if s.t == PLAY:
		play("whistle")
	if s.t == LAST:
		_end()
	_count()

func finished() -> bool:
	return s.t >= LAST + ENDING

func _weather() -> void:
	var w: Dictionary = s.wind
	w.t += 1
	if w.t == 0:
		w.dir = 1 if rand_int(0, 1) == 0 else -1
		play("wind")
	if w.t >= 60:
		w.t = -rand_int(190, 330)
	if s.t >= PLAY - 60:
		w.t = -400

func _mid(m: Dictionary) -> float:
	return (m.l + m.r) * 0.5

func _body(i: int, input: int) -> void:
	var m: Dictionary = s.me[i]
	var pressed: int = input & ~int(m.old)
	for k in ["walk", "push", "saved", "grab", "glad"]:
		m[k] = maxi(int(m[k]) - 1, 0)
	if m.fall > 0:
		_falling(i)
		return
	var dx := int(input & Kit.RIGHT != 0) - int(input & Kit.LEFT != 0)
	if dx != 0:
		m.dir = dx
	# the lean: it grows by itself, the pad pushes against it
	m.va += 0.00058 * m.a + (0.0009 if m.walk > 0 and m.a * dx > -0.1 and m.a * dx < 0.2 else 0.00125) * dx + rand_float(-0.0007, 0.0007)
	var wide: float = absf(m.r - m.l)
	if wide > 80.0:
		m.va += rand_float(-0.0016, 0.0016)
	if s.wind.t >= 0:
		m.va += 0.0007 * s.wind.dir
	m.va *= 0.982
	if s.t < 50:
		m.va *= 0.8
	m.a += m.va
	# one stilt in the air
	if m.up > 0:
		m.up += 1
		var u := Kit.ease_io(clampf((m.up - 1) / 10.0, 0.0, 1.0))
		m["l" if m.which == 0 else "r"] = lerpf(m.from, m.to, u)
		if m.up >= 11:
			m.up = 0
			play("tok")
			s.bits.append({"x": m.to, "y": _lane(i), "vx": -1.0, "vy": -0.6, "t": 60, "c": 9})
	elif pressed & (Kit.PUNCH | Kit.KICK) and s.t > 20:
		_step(i, 0 if pressed & Kit.PUNCH else 1, dx)
	# the body comes after the feet
	m.vx += (_mid(m) - m.bx) * 0.028
	m.vx *= 0.8
	m.bx += m.vx
	if absf(m.a) > 0.34:
		m.near += 1
	elif absf(m.a) < 0.12 and m.near > 0:
		if m.near > 7:
			m.saved = 90
			play("phew")
		m.near = 0
	if absf(m.a) > FALLS:
		m.fall = 1
		m.way = 1 if m.a > 0.0 else -1
		m.falls += 1
		m.up = 0
		play("whoa")

func _step(i: int, which: int, dx: int) -> void:
	var m: Dictionary = s.me[i]
	var me: float = m.l if which == 0 else m.r
	var other: float = m.r if which == 0 else m.l
	var to := other + (-34.0 if which == 0 else 34.0)
	if dx != 0:
		to = other + 46.0 * dx
		if (me - other) * dx > 20.0:                        # the same one again: legs apart
			to = minf(absf(me - other) + 34.0, 118.0) * dx + other
		m.va -= 0.0125 * dx
		m.walk = 24                                         # who walks may hold the pad: the steps carry him
	else:
		m.va *= 0.8
	to = clampf(to, 44.0, 916.0)
	m.which = which
	m.from = me
	m.to = to
	m.up = 1

func _falling(i: int) -> void:
	var m: Dictionary = s.me[i]
	m.fall += 1
	if m.fall == 34 and s.heroes.size() == 4:               # whoever stands too close goes along
		for j in s.heroes.size():
			var o: Dictionary = s.me[j]
			var gap: float = (o.bx - m.bx) * m.way
			if j != i and o.fall == 0 and gap > 0.0 and gap < 125.0:
				o.va += 0.016 * m.way
	if m.fall == 46:
		play("sit")
		s.hold = 3
		for q in 26:
			s.bits.append({"x": m.bx + 130.0 * m.way + rand_float(-50, 50), "y": _lane(i) - rand_float(0, 30), "vx": rand_float(-3, 3), "vy": rand_float(-6.5, -2), "t": rand_int(0, 20), "c": q % 5})
	if m.fall >= 226:
		m.fall = 0
		m.a = 0.0
		m.va = 0.0
		m.near = 0
		m.l = m.bx - 17.0
		m.r = m.bx + 17.0
		play("up")

func _shoves(hands: Array) -> void:
	var list := []
	for i in s.heroes.size():
		var m: Dictionary = s.me[i]
		var pressed: int = hands[i] & ~int(m.old)
		if not pressed & (Kit.GUARD | Kit.JUMP) or m.fall > 0 or m.push > 0 or s.t < 60:
			continue
		var to := -1
		var least := 132.0
		for j in s.heroes.size():
			var far: float = absf(s.me[j].bx - m.bx)
			if j != i and s.me[j].fall == 0 and far < least:
				least = far
				to = j
		m.push = 44
		if to >= 0:
			list.append([i, to])
	for l in list:
		var a: Dictionary = s.me[l[0]]
		var b: Dictionary = s.me[l[1]]
		var way := 1.0 if b.bx > a.bx else -1.0
		a.dir = int(way)
		b.va += 0.0125 * way
		a.va -= 0.0075 * way
		s.pops.append({"x": (a.bx + b.bx) * 0.5, "y": _lane(l[1]) - 270.0, "t": 0, "n": 0, "who": l[0]})
		play("shove")

func _apart() -> void:
	for i in s.heroes.size():
		for j in i:
			var a: Dictionary = s.me[j]
			var b: Dictionary = s.me[i]
			var gap: float = 62.0 - absf(a.bx - b.bx)
			if gap > 0.0 and a.fall == 0 and b.fall == 0:
				var way := 1.0 if b.bx > a.bx or b.bx == a.bx and b.place > a.place else -1.0
				for k in ["l", "r", "bx", "from", "to"]:
					a[k] = clampf(a[k] - way * gap * 0.05, 40.0, 920.0)
					b[k] = clampf(b[k] + way * gap * 0.05, 40.0, 920.0)

## Where his raised hand is.
func _hand(i: int) -> Vector2:
	var m: Dictionary = s.me[i]
	return Vector2(m.bx + sin(m.a) * 128.0 + 12.0 * m.dir, _lane(i) - HIP - 118.0 * cos(m.a))

func _flags() -> void:
	for f in s.flags:
		f.t += 1
		if f.st == 0:
			if f.t > 170 + 14 * f.q and rand_int(0, 90) == 0:
				f.st = 1
				f.t = 0
				f.gold = rand_int(0, 7) == 0
				f.tone = rand_int(0, 3)
			continue
		if f.t < 20 or s.t < 40:
			continue
		var at := _flag_at(f)
		var who := -1
		var least := 31.0
		for i in s.heroes.size():
			if s.me[i].fall > 0 or _rows() == 2 and _row(i) != f.row:
				continue
			var far := absf(_hand(i).x - at.x)
			if far < least:
				least = far
				who = i
		if who >= 0:
			var n := 30 if f.gold else 10
			f.st = 0
			f.t = 0
			s.me[who].points += n
			s.me[who].grab = 16
			s.me[who].glad = 24
			_pop(at.x, at.y + 26.0, n, who)
			play("gold" if f.gold else "flag")

## She comes to whoever has only just saved himself, and sits down on his head.
func _butterfly() -> void:
	var b: Dictionary = s.moth
	b.t += 1
	if b.on < 0:
		for q in s.heroes.size():
			var i: int = (q + int(s.t)) % s.heroes.size()
			if s.me[i].saved == 89 and b.t > 150 and s.t < PLAY - 120:
				b.on = i
				b.sit = 0
				b.x = -40.0 if s.me[i].bx > 480.0 else 1000.0
				b.y = 150.0
				b.t = 0
				return
		b.x += 4.0 * signf(b.x - 480.0)
		b.y -= 1.0
		return
	var m: Dictionary = s.me[b.on]
	var to := Vector2(m.bx + sin(m.a) * 96.0, _lane(b.on) - HIP - 104.0 * cos(m.a))
	if m.fall > 0 or b.t > 260:
		b.on = -1
		b.t = 0
		return
	if b.sit > 0:
		b.sit += 1
		b.x = to.x
		b.y = to.y
		if b.sit > 70:
			b.on = -1
			b.t = 0
		return
	b.x += clampf(to.x - b.x, -7.0, 7.0)
	b.y += clampf(to.y - b.y, -4.0, 4.0) + 2.5 * sin(b.t * 0.3)
	if absf(to.x - b.x) < 8.0 and absf(to.y - b.y) < 12.0:
		b.sit = 1
		m.va += 0.0115 * (1.0 if m.a > 0.0 else -1.0)
		play("moth")

# ---------------------------------------------------------------- the band below

func _march() -> void:
	var u: int = s.t - PLAY
	if u % BEAT == 0:
		play("drum")
		var tune := [0, 0, 2, 4, 4, 2, 5, 4, 2, 0, 0]
		play("horn_%d" % tune[int(u / BEAT) % 11])
	elif u % BEAT == 16:
		play("tick")
	for i in s.heroes.size():
		var m: Dictionary = s.me[i]
		if m.up != 2 or m.fall > 0:                         # this stilt has just gone up
			continue
		var off: int = (u + 8) % BEAT
		var beat := int((u + 8) / BEAT)
		if off <= 16 and beat != m.beat and m.which == (beat % 2 if m.beat < 0 else 1 - int(m.get("foot", 0))):
			m.beat = beat
			m.foot = m.which
			m.points += 15
			m.va *= 0.35
			m.a *= 0.72
			m.glad = 20
			_pop(m.bx, _lane(i) - 330.0, 15, i)
			play("yes")
		elif off <= 16 and beat != m.beat:
			m.foot = m.which
		else:
			m.va += 0.006 * (1.0 if m.a > 0.0 else -1.0)

func _end() -> void:
	var top := -1
	for i in s.me.size():
		if s.me[i].falls == 0:                              # never on the ground
			s.me[i].points += 40
			_pop(s.me[i].bx, _lane(i) - 300.0, 40, i)
		top = maxi(top, s.me[i].points)
	for i in s.me.size():
		if s.me[i].points == top:
			s.best.append(i)
	play("cheer")

func _after(i: int) -> void:
	var m: Dictionary = s.me[i]
	var u: int = s.t - LAST
	if m.up > 0:
		m.up = 0
	if m.fall > 0:
		if i in s.best or m.fall < 46:
			_falling(i)
		return
	m.a = lerpf(m.a, 0.05 * sin(s.t * 0.05 + i), 0.08)
	m.va = 0.0
	m.bx = lerpf(m.bx, _mid(m), 0.1)
	if i in s.best and u == 96:
		play("whoa")
	if i in s.best and u == 118:
		play("phew")

# ---------------------------------------------------------------- the automatic players

func bot(p: int) -> int:
	return _think(p)

func _think(i: int) -> int:
	var m: Dictionary = s.me[i]
	var own: int = i * 97 + int(s.luck)
	if m.fall > 0 or s.t < 24:
		return 0
	var out := 0
	var calm := 0.05 + 0.10 * Kit.noise(own + 1)
	if s.players == 1 and i == 1:
		calm = 0.05
	var sleepy: float = Kit.noise(own + int(s.t / 60) * 3) < 0.17 and not (s.players == 1 and i == 1)      # he looks at the flags, not at himself
	var soon: float = m.a + m.va * 16.0
	var dx := 0
	if absf(soon) > calm and not sleepy:
		dx = -1 if soon > 0.0 else 1
	var pace := 13 + int(6.0 * Kit.noise(own + 2))
	if s.t >= PLAY - 6:                                     # in time with the drum
		var u: int = s.t - PLAY
		var beat := int((u + 8) / BEAT)
		var late := int(13.0 * (Kit.noise(own + beat * 5) - 0.4)) + 8
		if (u + 8) % BEAT == clampi(late, 1, 20):
			var foot: int = beat % 2 if m.beat < 0 else 1 - int(m.get("foot", 0))
			return Kit.PUNCH if foot == 0 else Kit.KICK
		return Kit.LEFT if dx < 0 else Kit.RIGHT if dx > 0 else 0
	var goal := 480.0
	var least := 1e9
	for f in s.flags:
		if f.st == 0 or _rows() == 2 and _row(i) != f.row:
			continue
		var at := _flag_at(f)
		var far := absf(at.x - m.bx) - (90.0 if f.gold else 0.0) + 60.0 * Kit.noise(own + f.q * 3 + int(s.t / 180))
		for j in s.heroes.size():                           # another one is nearer
			if j != i and absf(s.me[j].bx - at.x) < absf(m.bx - at.x) and (_rows() == 1 or _row(j) == f.row):
				far += 160.0
		if far < least:
			least = far
			goal = at.x
	for j in s.heroes.size():
		var gap: float = absf(s.me[j].bx - m.bx)
		if j != i and s.me[j].fall == 0 and gap < 110.0 and absf(m.a) < 0.12 and m.push == 0 and s.t % 40 == int(39.0 * Kit.noise(own + 5)) and Kit.noise(own + int(s.t / 40)) < 0.45:
			return Kit.GUARD
	var way := 0
	if least < 1e8 and absf(goal - m.bx) > 24.0:
		way = 1 if goal > m.bx else -1
	if way != 0 and m.up == 0 and s.t % pace == 0 and soon * way > -calm * 1.4:
		var foot := 0 if m.l * way < m.r * way else 1           # the one behind
		return (Kit.RIGHT if way > 0 else Kit.LEFT) | (Kit.PUNCH if foot == 0 else Kit.KICK)
	if dx == 0 and way != 0 and not sleepy and soon * way < calm * 0.7:      # lean a little to where he goes
		dx = way
	if absf(m.a) > 0.3 and m.up == 0 and s.t % 11 == 0:     # a step under the falling body
		var side := 1 if m.a > 0.0 else -1
		var foot := 0 if m.l * side < m.r * side else 1
		return (Kit.RIGHT if side > 0 else Kit.LEFT) | (Kit.PUNCH if foot == 0 else Kit.KICK)
	if dx != 0:
		out |= Kit.RIGHT if dx > 0 else Kit.LEFT
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	_street(c)
	var drop := Kit.ease_in(Kit.span(s.t, PLAY, PLAY + 34)) * 460.0
	for row in _rows():
		_line(c, row, drop)
	var order := range(s.heroes.size())
	order.sort_custom(func(a, b): return _lane(a) < _lane(b))
	if s.t > PLAY - 10:
		for i: int in order:
			if _lane(i) < 458.0:
				_friend(c, i)
		_band(c)
		for i: int in order:
			if _lane(i) >= 458.0:
				_friend(c, i)
	else:
		for i: int in order:
			_friend(c, i)
	_draw_moth(c)
	if s.wind.t >= 0:
		for q in 9:
			var x := fposmod(Kit.noise(q) * 1100.0 + s.wind.t * 15.0 * s.wind.dir, 1100.0) - 70.0
			var y := 90.0 + 300.0 * Kit.noise(q + 20)
			var fade := Kit.swell(s.wind.t / 60.0)
			c.draw_line(Vector2(x, y), Vector2(x + 60.0 + 30.0 * Kit.noise(q + 9), y + 4.0 * sin(x * 0.02)), Color(1, 1, 1, 0.7 * fade), 3.5)
	for b in s.bits:
		var fade := 1.0 - Kit.span(b.t, 60, 80)
		if b.c == 9:
			c.draw_circle(Vector2(b.x, b.y), 8.0 + (b.t - 60) * 0.4, Color(0.95, 0.92, 0.85, 0.5 * fade))
			continue
		var tone: Color = [Color("ff5f8f"), Color("ffd23f"), Color("35c4e8"), Color("7ad15a"), Color("ff8a3c")][b.c]
		c.draw_set_transform(Vector2(b.x, b.y), b.t * 0.17 + b.c, Vector2(1.0, 0.35 + 0.65 * absf(sin(b.t * 0.2))))
		c.draw_rect(Rect2(-5, -5, 10, 10), Color(Kit.INK, fade))
		c.draw_rect(Rect2(-3.6, -3.6, 7.2, 7.2), Color(tone, fade))
		c.draw_set_transform(Vector2.ZERO)
	for p in s.pops:
		if p.n == 0:
			Kit.burst(c, Vector2(p.x, p.y), p.t, 50.0, Color("fff3c4"), int(p.x))
			continue
		var up := Kit.ease_out(Kit.span(p.t, 0, 22))
		Kit.text(c, "+%d" % p.n, Vector2(p.x, p.y - 12.0 * up), 24 + int(p.n / 4.0), Color(Hero.CLOTH[p.who].lightened(0.4), 1.0 - Kit.span(p.t, 38, 54)))
	if s.t < 100:
		for i in s.heroes.size():
			var m: Dictionary = s.me[i]
			var tip := Vector2(m.bx + sin(m.a) * 100.0, _lane(i) - HIP - 112.0 - 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[i])
	if s.t > LAST:
		for i in s.best:
			var m: Dictionary = s.me[i]
			if m.fall == 0:
				Kit.burst(c, Vector2(m.bx + 70.0 * (1 if i % 2 == 0 else -1), _lane(i) - 300.0), (s.t + i * 5) % 28, 46.0, Hero.CLOTH[i].lightened(0.15), i)

func _street(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 392, 960, 148), Color("cbbda9"))
	for y in 5:                                             # waves of black and white stone
		for x in 25:
			var x0 := 40.0 * x - 20.0
			var line := PackedVector2Array()
			for q in 6:
				line.append(Vector2(x0 + 8.0 * q, 408.0 + 30.0 * y + 7.0 * sin((x0 + 8.0 * q) * TAU / 80.0)))
			c.draw_polyline(line, Color("4a4350") if y % 2 == 0 else Color("e9e0d2"), 11.0)
	c.draw_rect(Rect2(0, 384, 960, 10), Color("e8dcc8"))
	c.draw_line(Vector2(0, 383), Vector2(960, 383), Kit.INK, 4.0)
	c.draw_line(Vector2(0, 395), Vector2(960, 395), Color(0, 0, 0, 0.35), 3.0)
	for i in s.heroes.size():
		var m: Dictionary = s.me[i]
		if m.fall == 0:
			Kit.shadow(c, Vector2(m.bx, _lane(i)), 96.0)

func _line(c: CanvasItem, row: int, drop: float) -> void:
	var line := PackedVector2Array()
	for q in 33:
		var x := 30.0 * q
		var y := (96.0 if row == 0 and _rows() == 2 else 118.0 if _rows() == 1 else 142.0) + 9.0 * sin(x / 960.0 * PI * 3.0) - 10.0
		line.append(Vector2(x, minf(y + drop * (1.0 + 0.25 * sin(x * 0.01)), 400.0 + 60.0 * row)))
	if s.t < PLAY + 40:
		c.draw_polyline(line, Kit.INK, 5.0)
		c.draw_polyline(line, Color("fff1d6"), 2.0)
	for f in s.flags:
		if f.row != row or f.st == 0 or s.t > PLAY + 40:
			continue
		var at := _flag_at(f) + Vector2(0, -8.0 + drop)
		if at.y > 420.0:
			continue
		var big := Kit.overshoot(Kit.span(f.t, 0, 14))
		var sway: float = 0.12 * sin(s.t * 0.07 + f.q * 1.7) + (0.4 * s.wind.dir * Kit.swell(s.wind.t / 60.0) if s.wind.t >= 0 else 0.0)
		var tone: Color = Color("ffc928") if f.gold else [Color("e8484f"), Color("35a7e8"), Color("58b947"), Color("e85fb0")][f.tone]
		c.draw_set_transform(at, sway, Vector2(big, big))
		Kit.shape(c, PackedVector2Array([Vector2(-14, 0), Vector2(14, 0), Vector2(14, 34), Vector2(0, 24), Vector2(-14, 34)]), tone, 3.0)
		c.draw_line(Vector2(-9, 6), Vector2(-9, 24), tone.lightened(0.45), 3.5)
		if f.gold:
			for w in 4:
				var a: float = TAU * w / 4.0 + s.t * 0.05
				c.draw_line(Vector2(0, 14) + Vector2(cos(a), sin(a)) * 20.0, Vector2(0, 14) + Vector2(cos(a), sin(a)) * 28.0, Color("fff3b0"), 3.0)
		c.draw_set_transform(Vector2.ZERO)

func _friend(c: CanvasItem, i: int) -> void:
	var m: Dictionary = s.me[i]
	var y := _lane(i)
	var hip := Vector2(m.bx + sin(m.a) * 26.0, y - HIP)
	var lean: float = m.a
	var legs := [Vector2(m.l, y), Vector2(m.r, y)]
	var fall: int = m.fall
	if m.up > 0:
		legs[m.which].y -= 26.0 * Kit.swell((m.up - 1) / 10.0)
	var sits := 0.0
	if fall > 0:                                            # very slowly at first
		var down := pow(Kit.span(fall, 0, 46), 2.4)
		var up := Kit.overshoot(Kit.span(fall, 204, 226))
		var u := down * (1.0 - up)
		var a: float = m.way * lerpf(FALLS * 0.2, PI * 0.5, u) * u
		hip = Vector2(m.bx, y) + Vector2(sin(a) * 150.0, -cos(a) * HIP - 20.0 * u - 9.0 * Kit.swell(Kit.span(fall, 46, 60)))
		lean = m.way * (FALLS + 0.5 * Kit.swell(down)) * (1.0 - down) * (1.0 - up)
		sits = u
		if sits > 0.9:
			Kit.shadow(c, Vector2(hip.x - 40.0 * m.way, y), 220.0)
	var bow := 0.0
	if s.t > LAST and i in s.best and fall == 0:            # an elegant bow. Lower. Too low.
		var u: float = s.t - LAST
		bow = 0.9 * Kit.ease_io(Kit.span(u, 26, 56)) + 0.75 * Kit.ease_io(Kit.span(u, 72, 96)) + 0.1 * sin(u * 0.9) * Kit.span(u, 96, 100) * (1.0 - Kit.span(u, 112, 118))
		bow *= 1.0 - Kit.overshoot(Kit.span(u, 116, 128))
		hip.x -= 20.0 * bow * m.dir
		lean = bow * m.dir
	_trousers(c, i, hip, legs, sits)
	_upper(c, i, hip, lean, bow)

## Long striped trousers from the hip to the street, a wooden foot below.
func _trousers(c: CanvasItem, i: int, hip: Vector2, legs: Array, sits: float) -> void:
	var cloth: Color = Hero.CLOTH[i].darkened(0.25)
	var trim: Color = Hero.TRIM[i]
	var m: Dictionary = s.me[i]
	var gust: float = 9.0 * s.wind.dir * Kit.swell(s.wind.t / 60.0) if s.wind.t >= 0 else 0.0
	for q in 2:
		var foot: Vector2 = legs[q]
		var top := hip + Vector2(-9.0 + 18.0 * q, 0)
		var along := foot - top
		var side := along.normalized().orthogonal()
		var end := foot - along.normalized() * 24.0
		c.draw_line(end - along.normalized() * 20.0, foot, Kit.INK, 13.0)      # the stilt
		c.draw_line(end - along.normalized() * 20.0, foot, Color("c98a4c"), 7.0)
		c.draw_line(foot - side * 8.0, foot + side * 8.0, Kit.INK, 6.0)
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for k in 9:
			var u := k / 8.0
			var at := top.lerp(end, u)
			var wave: Vector2 = side * -(sin(s.t * 0.13 - k * 0.9 + q * 2.0) * 3.0 * u + gust * u * u * -signf(side.x + 0.001) - m.vx * 2.0 * sin(u * PI) * -signf(side.x + 0.001))
			var half := lerpf(15.0, 19.0, u) + (3.0 if k == 8 else 0.0)
			left.append(at + wave + side * half)
			right.append(at + wave - side * half)
		var all := left.duplicate()
		var back := right.duplicate()
		back.reverse()
		all.append_array(back)
		var tone := cloth.darkened(0.22) if q == 0 else cloth
		Kit.shape(c, all, tone, 3.5)
		for k in 4:                                         # stripes
			var a := 2 * k + 1
			c.draw_line(left[a].lerp(right[a], 0.06), left[a].lerp(right[a], 0.94), trim.darkened(0.1 if q == 1 else 0.3), 8.0)
		c.draw_line(left[8], right[8], trim, 5.0)

func _upper(c: CanvasItem, i: int, hip: Vector2, lean: float, bow: float) -> void:
	var m: Dictionary = s.me[i]
	var cloth: Color = Hero.CLOTH[i]
	var trim: Color = Hero.TRIM[i]
	var skin := Color("d9a074")
	var dir: float = m.dir
	var fall: int = m.fall
	c.draw_set_transform(hip, lean, Vector2(dir, 1))
	var breath := sin(s.t * 0.09 + i) * 1.5
	var chest := Vector2(3, -46 - breath)
	var head := Vector2(8, -77 - breath)
	var root_a := chest + Vector2(7, -3)
	var root_b := chest + Vector2(-9, -3)
	var hand_a := Vector2(42, -34 - 4.0 * sin(s.t * 0.11 + i) - 60.0 * m.a * dir)        # out to the sides, like on a rope
	var hand_b := Vector2(-40, -36 + 4.0 * sin(s.t * 0.11 + i) + 60.0 * m.a * dir)
	var mood := "calm"
	var danger: bool = absf(m.a) > 0.3 and fall == 0 or fall > 0 and fall < 46
	if danger:                                              # a windmill
		var w: float = s.t * 0.55
		hand_a = root_a + Vector2(cos(w), sin(w)) * 54.0
		hand_b = root_b + Vector2(cos(w + 2.4), sin(w + 2.4)) * 54.0
		mood = "ooh"
	elif fall >= 46:
		hand_a = Vector2(34, -4)
		hand_b = Vector2(-34, -2)
		mood = "sad"
		if fall > 204:
			mood = "calm"
	elif m.grab > 0:
		hand_a = Vector2(12, -118 + 40.0 * (1.0 - m.grab / 16.0))
		mood = "glad"
	elif m.push > 30:
		var out := Kit.swell((44 - m.push) / 14.0)
		hand_a = hand_a.lerp(Vector2(78, -54), out)
		hand_b = hand_b.lerp(Vector2(70, -44), out)
		mood = "hunt"
	elif m.saved > 50:
		hand_a = Vector2(20, -66)                           # he wipes his brow
		hand_b = Vector2(-26, -14)
		mood = "phew"
	elif m.glad > 0:
		mood = "glad"
	if s.t > LAST:
		if i in s.best:
			mood = "glad" if bow < 1.2 else "ooh"
			hand_a = Vector2(10, -16) if bow > 0.1 else Vector2(30, -116)
			hand_b = Vector2(-52, -60 - 20.0 * bow) if bow > 0.1 else Vector2(-26, -112)
			if bow > 1.3:
				var w: float = s.t * 0.6
				hand_a = root_a + Vector2(cos(w), sin(w)) * 54.0
				hand_b = root_b + Vector2(cos(w + 2.4), sin(w + 2.4)) * 54.0
		elif fall == 0:
			mood = "sad"
	var elbow_b := Kit.joint(root_b, hand_b, 33, 33, 1)
	Kit.limb(c, root_b, elbow_b, 9, 8, skin.darkened(0.18))
	Kit.limb(c, elbow_b, hand_b, 8, 7, skin.darkened(0.18))
	Kit.disc(c, hand_b, 10, trim.darkened(0.2))
	Kit.limb(c, Vector2(0, 2), chest, 17, 21, cloth)
	c.draw_line(Vector2(-16, -4), Vector2(16, -4), trim, 6.0)
	var wave := sin(s.t * 0.17) * 6 + absf(m.vx) * 3.0
	for q in 2:
		var tail := PackedVector2Array([head + Vector2(-15, -5), head + Vector2(-29, 1 + q * 7 - wave * 0.4), head + Vector2(-43, 7 + q * 9 - wave)])
		c.draw_polyline(tail, Kit.INK, 8)
		c.draw_polyline(tail, trim, 4)
	Kit.limb(c, chest + Vector2(2, -12), head, 7, 7, skin)
	Kit.disc(c, head, 17, skin)
	c.draw_line(head + Vector2(-17, -5), head + Vector2(17, -7), trim, 7)
	for q in 2:
		var e := head + Vector2(3.0 + 10.0 * q, 1.0)
		if mood in ["glad", "phew"]:
			c.draw_arc(e + Vector2(0, 2), 4.2, PI, TAU, 8, Kit.INK, 2.8)
			continue
		var r := 5.8 if mood == "ooh" else 4.0
		c.draw_circle(e, r + 1.6, Kit.INK)
		c.draw_circle(e, r, Color.WHITE)
		c.draw_circle(e + Vector2(1.6 if mood != "calm" else 1.0, 1.6 if mood == "sad" else -1.4 if mood == "calm" else 0.0), 1.9, Kit.INK)
	var mouth := head + Vector2(9.0, 9.0)
	if mood == "glad":
		c.draw_arc(mouth + Vector2(-1, -3), 5.0, 0.2, PI - 0.2, 8, Kit.INK, 2.6)
	elif mood == "sad":
		c.draw_arc(mouth + Vector2(-1, 3), 4.0, PI, TAU, 8, Kit.INK, 2.4)
	elif mood in ["ooh", "phew"]:
		c.draw_circle(mouth, 4.0 if mood == "ooh" else 2.8, Kit.INK)
	if mood == "phew":                                      # he breathes out
		var v := fmod(s.t * 0.04, 1.0)
		c.draw_circle(mouth + Vector2(12.0 + 20.0 * v, -2.0 - 6.0 * v), 5.0 + 6.0 * v, Color(1, 1, 1, 0.7 * (1.0 - v)))
	var elbow_a := Kit.joint(root_a, hand_a, 33, 33, -1)
	Kit.limb(c, root_a, elbow_a, 10, 9, skin)
	Kit.limb(c, elbow_a, hand_a, 9, 8, skin)
	Kit.disc(c, hand_a, 11, trim)
	c.draw_set_transform(Vector2.ZERO)
	if fall >= 50 and fall < 190:                           # stars for a while
		for q in 3:
			var a: float = s.t * 0.13 + TAU * q / 3.0
			var at := hip + Vector2(8.0 * dir + cos(a) * 26.0, -104.0 + sin(a) * 8.0)
			c.draw_circle(at, 5.5, Kit.INK)
			c.draw_circle(at, 3.5, Color("ffe36b"))

func _draw_moth(c: CanvasItem) -> void:
	var b: Dictionary = s.moth
	if b.x < -50.0 or b.x > 1010.0:
		return
	var open := absf(sin(s.t * (0.5 if b.sit == 0 else 0.12)))
	for side in [-1.0, 1.0]:
		c.draw_set_transform(Vector2(b.x, b.y), 0.15 * side, Vector2(side * (0.25 + 0.75 * open), 1.0))
		Kit.shape(c, PackedVector2Array([Vector2(1, 0), Vector2(10, -15), Vector2(21, -13), Vector2(18, -1), Vector2(5, 2)]), Color("ffa52e"), 2.6)
		Kit.shape(c, PackedVector2Array([Vector2(1, 1), Vector2(15, 3), Vector2(13, 12), Vector2(5, 9)]), Color("ffd23f"), 2.4)
		c.draw_circle(Vector2(14, -9), 2.4, Color.WHITE)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_line(Vector2(b.x, b.y - 8), Vector2(b.x, b.y + 9), Kit.INK, 4.5)
	c.draw_line(Vector2(b.x, b.y - 8), Vector2(b.x - 4, b.y - 15), Kit.INK, 1.8)
	c.draw_line(Vector2(b.x, b.y - 8), Vector2(b.x + 4, b.y - 15), Kit.INK, 1.8)

## Children with drum, trumpet, tuba and a tambourine. They pass between the stilts and do not look up.
func _band(c: CanvasItem) -> void:
	var u: float = s.t - PLAY
	for q in 6:
		var x := -90.0 - 104.0 * q + u * 3.6
		if x < -80.0 or x > 1040.0:
			continue
		var step := u / BEAT * PI + q * PI
		var hop := absf(sin(step)) * 5.0
		var at := Vector2(x, 460.0)
		Kit.shadow(c, at, 52.0)
		var coat: Color = [Color("e8484f"), Color("35a7e8"), Color("ffc928"), Color("58b947"), Color("ff8a3c"), Color("b06be8")][q]
		var skin: Color = [Color("8a5636"), Color("d9a074"), Color("6b4028"), Color("e5b48c"), Color("a86f47"), Color("d9a074")][q]
		for f in 2:
			var a := step + PI * f
			var hip := at + Vector2(-4 + 8 * f, -30 - hop)
			var foot := at + Vector2(cos(a) * 14.0, -maxf(sin(a), 0.0) * 11.0)
			Kit.limb(c, hip, foot, 7.0, 6.0, Color.WHITE.darkened(0.15 * (1 - f)), 2.6)
			c.draw_line(foot, foot + Vector2(8, 0), Kit.INK, 6.0)
		Kit.limb(c, at + Vector2(0, -34 - hop), at + Vector2(1, -58 - hop), 13.0, 14.0, coat, 3.0)
		for b in 3:
			c.draw_circle(at + Vector2(6, -38 - 8 * b - hop), 1.8, Color("ffe36b"))
		var head := at + Vector2(3, -82 - hop)
		Kit.disc(c, head, 13.0, skin, 3.0)
		Kit.box(c, Rect2(head + Vector2(-12, -25), Vector2(24, 15)), coat.darkened(0.15), 3.0)
		c.draw_line(head + Vector2(-13, -10), head + Vector2(18, -10), Kit.INK, 5.0)
		Kit.limb(c, head + Vector2(0, -25), head + Vector2(-3 - 3 * sin(step), -37), 4.0, 3.0, Color.WHITE, 2.2)
		c.draw_circle(head + Vector2(5, 0), 2.0, Kit.INK)
		c.draw_circle(head + Vector2(11, 0), 1.8, Kit.INK)
		var beat := 1.0 - Kit.span(int(u) % BEAT, 0, 9)
		var brass := Color("ffcf3a")
		match q % 4:
			0:                                              # the big drum
				Kit.disc(c, at + Vector2(24, -46 - hop), 25.0, Color("fff4e0"), 3.5)
				c.draw_arc(at + Vector2(24, -46 - hop), 20.0, 0, TAU, 24, coat, 4.5)
				var stick := at + Vector2(24 + 26.0 * (1.0 - beat), -62 - 22.0 * (1.0 - beat) - hop)
				c.draw_line(at + Vector2(6, -58 - hop), stick, Kit.INK, 5.0)
				Kit.disc(c, stick, 6.0, Color("e8484f"), 2.5)
			1:                                              # a trumpet
				var tip := head + Vector2(44, 2 - 4.0 * beat)
				c.draw_line(head + Vector2(12, 6), tip, Kit.INK, 8.0)
				c.draw_line(head + Vector2(12, 6), tip, brass, 4.0)
				Kit.shape(c, PackedVector2Array([tip + Vector2(-3, -3), tip + Vector2(12, -12), tip + Vector2(12, 12), tip + Vector2(-3, 4)]), brass, 2.8)
				Kit.limb(c, at + Vector2(5, -56 - hop), head + Vector2(26, 10), 5.0, 5.0, skin, 2.4)
			2:                                              # a tuba, bigger than he is
				c.draw_arc(at + Vector2(8, -56 - hop), 21.0, 0, TAU, 24, Kit.INK, 14.0)
				c.draw_arc(at + Vector2(8, -56 - hop), 21.0, 0, TAU, 24, brass, 8.0)
				Kit.shape(c, PackedVector2Array([at + Vector2(24, -68 - hop), at + Vector2(33, -70 - hop), at + Vector2(47, -112 - hop - 5.0 * beat), at + Vector2(9, -112 - hop - 5.0 * beat)]), brass, 3.0)
			_:                                              # a tambourine
				var hand := at + Vector2(24, -88 - 14.0 * beat - hop)
				Kit.limb(c, at + Vector2(5, -56 - hop), hand, 5.0, 5.0, skin, 2.4)
				c.draw_arc(hand + Vector2(0, -8), 12.0, 0, TAU, 18, Kit.INK, 7.0)
				c.draw_arc(hand + Vector2(0, -8), 12.0, 0, TAU, 18, Color("ff8a3c"), 3.5)
				for w in 4:
					c.draw_circle(hand + Vector2(0, -8) + Vector2(cos(w * TAU / 4 + beat), sin(w * TAU / 4 + beat)) * 12.0, 2.6, Color("ffe36b"))
	if s.t < LAST:                                          # the beat, on the ground: a ring that closes
		var near := (int(u) % BEAT) / float(BEAT)
		for i in s.heroes.size():
			var m: Dictionary = s.me[i]
			if m.fall > 0:
				continue
			c.draw_set_transform(Vector2(m.bx, _lane(i)), 0.0, Vector2(1.0, 0.3))
			c.draw_arc(Vector2.ZERO, 44.0, 0, TAU, 28, Color(1, 1, 1, 0.8), 5.0)
			c.draw_arc(Vector2.ZERO, 44.0 + 60.0 * (1.0 - near), 0, TAU, 28, Color(Hero.CLOTH[i].lightened(0.3), near), 7.0)
			c.draw_set_transform(Vector2.ZERO)

func make_sounds() -> Dictionary:
	var out := {
		"tok": Synth.mix([Synth.tone(330, 210, 0.05, 0.3, "triangle"), Synth.hiss(0.02, 0.2, 0.3)]),
		"flag": Synth.mix([Synth.hiss(0.05, 0.3, 0.1), Synth.tone(740, 990, 0.12, 0.24, "square")]),
		"gold": Synth.after(Synth.tone(880, 880, 0.07, 0.25, "square"), Synth.after(Synth.tone(1109, 1109, 0.07, 0.25, "square"), Synth.tone(1760, 1760, 0.3, 0.25, "square"), 0.07), 0.07),
		"wind": Synth.hiss(1.1, 0.25, 0.75),
		"whoa": Synth.tone(520, 130, 0.75, 0.3, "sine", 0.03),
		"phew": Synth.mix([Synth.hiss(0.4, 0.2, 0.6), Synth.tone(500, 330, 0.3, 0.1)]),
		"sit": Synth.mix([Synth.tone(150, 50, 0.22, 0.6), Synth.after(Synth.hiss(0.02, 0.1, 0.4), Synth.tone(900, 1500, 0.2, 0.15), 0.05)]),
		"up": Synth.tone(280, 700, 0.25, 0.22),
		"shove": Synth.mix([Synth.tone(210, 90, 0.12, 0.5), Synth.hiss(0.05, 0.3, 0.3)]),
		"moth": Synth.after(Synth.tone(1700, 1900, 0.05, 0.12), Synth.tone(2100, 1800, 0.07, 0.12), 0.06),
		"whistle": Synth.after(Synth.tone(2300, 2350, 0.12, 0.2), Synth.tone(2300, 2400, 0.35, 0.2), 0.16),
		"drum": Synth.mix([Synth.tone(110, 50, 0.24, 0.75), Synth.hiss(0.03, 0.3, 0.5)]),
		"tick": Synth.mix([Synth.hiss(0.05, 0.25, 0.1), Synth.tone(1200, 1000, 0.03, 0.1)]),
		"yes": Synth.tone(1047, 1319, 0.1, 0.16, "square"),
		"cheer": Synth.after(Synth.mix([Synth.tone(523, 523, 0.2, 0.24, "square"), Synth.tone(659, 659, 0.2, 0.2, "square")]), Synth.mix([Synth.tone(784, 784, 0.8, 0.24, "square"), Synth.tone(1047, 1047, 0.8, 0.18, "square"), Synth.hiss(0.8, 0.12, 0.4)]), 0.2),
	}
	var tones := [392.0, 440.0, 494.0, 523.0, 587.0, 659.0]
	for q in 6:
		out["horn_%d" % q] = Synth.mix([Synth.tone(tones[q], tones[q], 0.34, 0.2, "saw", 0.03), Synth.tone(tones[q] * 0.5, tones[q] * 0.5, 0.3, 0.2, "square", 0.02)])
	return out
