extends "res://kit/piece.gd"
## THE DOMINO TABLE, a party game for one to four friends on the quay of Santos.
## Storyboard
##   0 s     The camera is close: an old table, cups, a cat. One stone lies in the middle, three before everybody. An arrow over each head.
##   Look    One of yours has as many dots as one end of the row. Left, middle, right: punch, kick, jump. None fits: guard gives a new one.
##   Slam    The arm goes up. The stone. The table. The cups. The cat. In this order, one after the other.
##           The stones of the others turn over: new ones. The first right one gets 30, the second 10.
##   Wrong   The stone jumps back into the hand, and everybody looks at him for a second.
##   Double  One stone that fits both ends: 60, and the table jumps really high.
##   Cat     When the row is full, it walks along it and throws it down, piece by piece.
##   19 s    The last stone. Knock, knock, knock, and everybody slams at the same time. The nearer to the beat, the more: up to 40.
##           A crack runs through the table, slowly. Everybody lifts the cup. It falls apart. The cat sits on what is left.
const PLAY := 1130
const RAISE := 9                # so long the arm goes up
const HIT := 13                 # and here the stone meets the wood
const BEAT := 42
const ROW_Y := 392.0
const SEATS := [Vector2(96, 424), Vector2(864, 424), Vector2(480, 322), Vector2(480, 560)]
const HANDS := [Vector2(234, 452), Vector2(726, 452), Vector2(480, 335), Vector2(480, 456)]
const SPOTS := [Vector2(304, 372), Vector2(660, 372), Vector2(604, 338), Vector2(360, 338)]
const CUPS := [Vector2(196, 402), Vector2(766, 402), Vector2(560, 334), Vector2(398, 484)]
const NUMBERS := [Vector2(236, 366), Vector2(724, 366), Vector2(604, 262), Vector2(612, 446)]
const KEYS := [16, 32, 64]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "The domino table", "city": "santos", "seconds": 28, "versus": true, "players": 4}

func start() -> void:
	s.luck = rand_int(0, 9999)
	if s.players == 1:
		s.rival = 0
		s.heroes.append(Hero.make(1, 860.0, 440.0, -1))
	var n: int = s.heroes.size()
	s.me = []
	for i in n:
		var place: int = (i + int(s.luck)) % n
		s.heroes[i].x = SEATS[place].x
		s.heroes[i].y = 440.0
		s.me.append({"place": place, "stones": [[0, 0], [0, 0], [0, 0]], "turn": [0, 0, 0], "st": "", "t": 0, "key": 0, "right": false, "old": 0, "points": 0, "stun": 0, "glad": 0, "done": false, "off": 99, "at": 0})
	s.row = [[rand_int(0, 6), 0]]
	s.row[0][1] = (int(s.row[0][0]) + rand_int(1, 6)) % 7
	s.mode = "look"             # look, late, turn, sweep, last, end
	s.clock = 0
	s.round = 0
	s.quake = {"t": 99, "a": 0.0}
	s.cat = {"spot": 0, "from": 0, "t": 99, "walk": -1}
	s.bits = []
	s.pops = []
	s.best = []
	s.blame = -1
	_deal()
	_count()

func _count() -> void:
	for i in s.heroes.size():
		if i < s.players:
			s.score[i] = s.me[i].points
		else:
			s.rival = s.me[i].points

func _ends() -> Array:
	return [s.row[0][0], s.row[-1][1]]

func _fits(stone: Array) -> bool:
	var e := _ends()
	return stone[0] in e or stone[1] in e

func _both(stone: Array) -> bool:
	var e := _ends()
	return e[0] != e[1] and (stone[0] == e[0] and stone[1] == e[1] or stone[0] == e[1] and stone[1] == e[0])

func _stone(fits: bool, double := false) -> Array:
	var e := _ends()
	var other := []
	for q in 7:
		if not q in e:
			other.append(q)
	var a: int = other[rand_int(0, other.size() - 1)]
	var b: int = other[rand_int(0, other.size() - 1)]
	if fits:
		b = e[rand_int(0, 1)]
		if double and e[0] != e[1]:
			a = e[0]
			b = e[1]
	return [a, b] if rand_int(0, 1) == 0 else [b, a]

## New stones for all. Somebody always has the right one; who has none asks for a new stone.
func _deal() -> void:
	var some := false
	for i in s.me.size():
		var m: Dictionary = s.me[i]
		var at := rand_int(0, 2)
		var has: bool = rand_int(0, 99) < 80
		if i == s.me.size() - 1 and not some:
			has = true
		some = some or has
		var double: bool = rand_int(0, 99) < 14
		m.stones = []
		for q in 3:
			var one := _stone(has and q == at, double)
			for w in 6:                                     # no stone two times in one hand
				if m.stones.any(func(o): return o[0] == one[0] and o[1] == one[1] or o[0] == one[1] and o[1] == one[0]):
					one = _stone(has and q == at, double)
			m.stones.append(one)
			m.turn[q] = 16 + 4 * q
		m.done = false
	s.clock = 0
	s.round += 1

func _pop(at: Vector2, n: int, who: int) -> void:
	s.pops.append({"x": at.x, "y": at.y, "t": 0, "n": n, "who": who})

func _slam(a: float) -> void:
	s.quake = {"t": 0, "a": a}
	var cat: Dictionary = s.cat
	if cat.walk < 0 and (a > 15.0 or rand_int(0, 2) > 0):
		cat.from = cat.spot
		cat.spot = (int(cat.spot) + rand_int(1, 3)) % 4
		cat.t = -9

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 56)
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.vy += 0.42
		b.y += b.vy
	s.bits = s.bits.filter(func(b): return b.t < b.long)
	s.quake.t += 1
	s.cat.t += 1
	s.clock += 1
	var hands := []
	for i in s.heroes.size():
		hands.append(inputs[i] if i < s.players else _think(i))
	var first := []
	for i in s.heroes.size():
		var m: Dictionary = s.me[i]
		var pressed: int = hands[i] & ~int(m.old)
		m.old = hands[i]
		m.stun = maxi(int(m.stun) - 1, 0)
		m.glad = maxi(int(m.glad) - 1, 0)
		for q in 3:
			m.turn[q] = maxi(int(m.turn[q]) - 1, 0)
		if m.st != "":
			_arm(i)
		elif s.mode in ["look", "late"] and m.stun == 0 and not m.done and s.clock > 20:
			var key := -1
			for q in 3:
				if pressed & KEYS[q] and key < 0:
					key = q
			if key >= 0:
				m.st = "slam"
				m.t = 0
				m.key = key
				m.right = _fits(m.stones[key]) if s.mode == "look" else m.stones[key][0] in s.was or m.stones[key][1] in s.was
				if m.right:
					m.done = true
					if s.mode == "look":
						first.append(i)
					else:
						m.at = 2
				play("up")
			elif pressed & Kit.GUARD:                       # none of mine: a new one, please
				var q := 0
				for w in 3:
					if _fits(m.stones[w]):
						q = (w + 1) % 3                     # he has overlooked it: it stays
				var had: bool = m.stones.any(func(o): return _fits(o))
				m.stones[q] = _stone(not had)
				m.turn[q] = 24
				m.stun = 26
				play("draw")
		elif s.mode == "last" and not m.done and s.clock > BEAT * 3 + 4 and pressed & 0x170:
			m.st = "last"
			m.t = 0
			m.done = true
			m.off = absi(int(s.clock) - BEAT * 4)
	if not first.is_empty():                                # on the same tick both are first
		s.was = _ends()
		s.mode = "late"
		s.clock = 0
		for i in first:
			s.me[i].at = 1
	_game()
	_count()

func _arm(i: int) -> void:
	var m: Dictionary = s.me[i]
	m.t += 1
	if m.t == HIT:
		if m.st == "last":
			_slam(14.0)
			play("slam")
		elif m.right:
			_lands(i)
		else:                                               # the wrong one jumps back
			_slam(6.0)
			m.st = "wrong"
			m.stun = 104
			s.blame = i
			play("wrong")
	if m.t >= 34:
		m.st = ""

func _lands(i: int) -> void:
	var m: Dictionary = s.me[i]
	var stone: Array = m.stones[m.key].duplicate()
	var double: bool = m.at == 1 and s.was[0] != s.was[1] and stone[0] in s.was and stone[1] in s.was and stone[0] != stone[1]
	var n := 60 if double else 30 if m.at == 1 else 10
	m.points += n
	m.glad = 46
	_pop(_place(m, NUMBERS), n, i)
	_slam(24.0 if double else 13.0 if m.at == 1 else 8.0)
	play("double" if double else "slam")
	if n > 10:
		play("point")
	var e := _ends()
	var from: Vector2 = _place(m, HANDS) + Vector2(-38.0 + 38.0 * m.key, -30)
	if stone[1] == e[0] or stone[0] == e[0]:
		s.row.push_front(stone if stone[1] == e[0] else [stone[1], stone[0]])
		s.slide = {"end": 0, "x": from.x, "y": from.y, "t": 0}
	elif stone[0] == e[1] or stone[1] == e[1]:
		s.row.push_back(stone if stone[0] == e[1] else [stone[1], stone[0]])
		s.slide = {"end": 1, "x": from.x, "y": from.y, "t": 0}
	else:                                                   # too late: no end is open for it
		s.bits.append({"x": from.x, "y": from.y, "vx": rand_float(-3, 3), "vy": -7.0, "t": 0, "long": 60, "c": stone})
	m.stones[m.key] = [-1, -1]

func _place(m: Dictionary, list: Array) -> Vector2:
	return list[m.place]

func _game() -> void:
	if s.has("slide"):
		s.slide.t += 1
	match s.mode:
		"look":
			if s.clock > 300:                               # everybody sleeps: new stones
				s.mode = "turn"
				s.clock = 14
		"late":
			if s.clock >= 52 and s.me.all(func(m): return m.st == ""):
				s.mode = "turn"
				s.clock = 0
				if s.row.size() >= 5:
					s.mode = "sweep"
					s.cat.walk = 0
					play("cat")
		"sweep":
			s.cat.walk += 1
			var x := _cat_x()
			for q in range(s.row.size() - 1, -1, -1):
				var at := _stone_x(q)
				if absf(x - at) < 6.0 and s.row[q][0] >= 0:
					s.bits.append({"x": at, "y": ROW_Y, "vx": rand_float(-1.5, 1.5), "vy": -6.5, "t": 0, "long": 70, "c": s.row[q].duplicate()})
					s.row[q] = [-1, -1]
					play("tick")
			if s.cat.walk >= 46:
				s.cat.walk = -1
				s.cat.spot = 0
				s.cat.from = 0
				s.cat.t = 99
				s.row = [[rand_int(0, 6), 0]]
				s.row[0][1] = (int(s.row[0][0]) + rand_int(1, 6)) % 7
				s.erase("slide")
				s.mode = "turn"
				s.clock = 10
		"turn":
			if s.clock >= 16:
				if s.t >= PLAY:
					s.mode = "last"
					s.clock = 0
					s.row = [[6, 6]]
					s.erase("slide")
					s.blame = -1
					for m in s.me:
						m.done = false
						m.stun = 0
						m.stones = [[-1, -1], [-1, -1], [-1, -1]]
					return
				_deal()
				s.mode = "look"
				play("turn")
		"last":
			if s.clock in [BEAT, BEAT * 2, BEAT * 3]:
				play("knock")
				s.quake = {"t": 0, "a": 4.0}
			if s.clock == BEAT * 4 + 30:
				for i in s.me.size():
					var m: Dictionary = s.me[i]
					var n: int = 40 if m.off <= 4 else 25 if m.off <= 9 else 10 if m.off <= 18 else 0
					m.points += n
					if n > 0:
						_pop(_place(m, NUMBERS), n, i)
				_finish()
		"end":
			if s.clock == 6:
				play("crack")
			if s.clock == 78:
				play("break")
				s.quake = {"t": 0, "a": 10.0}
				for q in 16:
					s.bits.append({"x": 480.0 + rand_float(-190, 190), "y": 400.0 + rand_float(-40, 40), "vx": rand_float(-4, 4), "vy": rand_float(-9, -4), "t": 0, "long": 70, "c": q % 3})
			if s.clock == 96:
				play("cheer")
			if s.clock == 108:
				play("meow")

func _finish() -> void:
	s.mode = "end"
	s.clock = 0
	var top := -1
	for m in s.me:
		top = maxi(top, m.points)
	for i in s.me.size():
		if s.me[i].points == top:
			s.best.append(i)

func finished() -> bool:
	return s.mode == "end" and s.clock >= 230

func _stone_x(q: int) -> float:
	return 480.0 + (q - (s.row.size() - 1) * 0.5) * 66.0

func _cat_x() -> float:
	return lerpf(690.0, 290.0, Kit.span(s.cat.walk, 0, 46))

# ---------------------------------------------------------------- the automatic players

func bot(p: int) -> int:
	return _think(p)

func _think(i: int) -> int:
	var m: Dictionary = s.me[i]
	var own: int = i * 97 + int(s.luck)
	var old: bool = s.players == 1 and i == 1               # the old man: slow, and right
	if s.mode == "last":
		var off := int(17.0 * (Kit.noise(own + 5) - 0.5) + 6.0 * (Kit.noise(own + 6) - 0.5))
		return Kit.PUNCH if s.clock == BEAT * 4 + off else 0
	if not s.mode in ["look", "late"] or m.st != "" or m.stun > 0 or m.done:
		return 0
	var n: int = own + int(s.round) * 13
	var think := 62.0 + 66.0 * Kit.noise(n) + 12.0 * Kit.noise(own + 1)      # as long as a human looks
	if old:
		think = 86.0 + 50.0 * Kit.noise(n)
	if s.mode == "late":
		return Kit.PUNCH << _find(m) if _find(m) >= 0 and s.clock == 6 + int(60.0 * Kit.noise(n + 2)) else 0
	if s.clock < int(think):
		return 0
	if s.clock == int(think) and Kit.noise(n + 3) < (0.04 if old else 0.06 + 0.08 * Kit.noise(own + 4)):
		return Kit.PUNCH << int(2.99 * Kit.noise(n + 4))    # a mistake
	var at := _find(m)
	if (int(s.clock) - int(think)) % 34 != 1:
		return 0
	return Kit.GUARD if at < 0 else Kit.PUNCH << at

func _find(m: Dictionary) -> int:
	for q in 3:
		if s.mode == "late":
			if m.stones[q][0] in s.was or m.stones[q][1] in s.was:
				return q
		elif _fits(m.stones[q]):
			return q
	return -1

# ---------------------------------------------------------------- drawing

## How far something on the table is in the air, so and so many ticks after the blow.
func _hop(after: int, much := 1.0) -> float:
	var u := Kit.span(s.quake.t, after, after + 15.0)
	return -s.quake.a * much * Kit.swell(u) if s.quake.t >= after else 0.0

func draw(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, 960, 540), Color(0.10, 0.05, 0.16, 0.22))
	for i in s.me.size():
		if s.me[i].place == 2:
			_friend(c, i)
	for i in s.me.size():
		if s.me[i].place < 2:
			_friend(c, i)
	if s.mode == "end" and s.clock >= 78:
		_ruin(c)
	else:
		_table(c)
		for i in s.me.size():
			if s.me[i].place == 2 and s.me[i].st == "":
				_arms(c, i)                                 # behind his own stones
		for i in s.me.size():
			_stones(c, i)
		_row(c)
		for q in 4:
			if (q < s.me.size()) and not (s.mode == "end" and s.clock > 26):
				_cup(c, CUPS[q] + Vector2(0, _hop(3 + q, 1.6)), _who(q), 0.0)
		_draw_cat(c)
	for i in s.me.size():
		if s.me[i].place == 3:
			_friend(c, i)
	for i in s.me.size():
		if s.me[i].place != 2 or s.me[i].st != "" or s.mode == "end":
			_arms(c, i)
	for b in s.bits:
		if b.c is Array:
			c.draw_set_transform(Vector2(b.x, b.y), b.t * 0.16 * signf(b.vx + 0.01), Vector2.ONE)
			_domino(c, Vector2.ZERO, b.c, false, 1.0)
			c.draw_set_transform(Vector2.ZERO)
		else:
			c.draw_set_transform(Vector2(b.x, b.y), b.t * 0.2 + b.x, Vector2.ONE)
			if b.c == 0:
				_domino(c, Vector2.ZERO, [int(b.x) % 7, int(b.y) % 7], false, 0.8)
			else:
				Kit.box(c, Rect2(-14, -4, 28, 8), Color("b9713f") if b.c == 1 else Color("8a4e2a"), 2.6)
			c.draw_set_transform(Vector2.ZERO)
	for p in s.pops:
		var up := Kit.ease_out(Kit.span(p.t, 0, 22))
		Kit.text(c, "+%d" % p.n, Vector2(p.x, p.y - 26.0 * up), 28 + int(p.n / 3.0), Color(Hero.CLOTH[p.who].lightened(0.4), 1.0 - Kit.span(p.t, 40, 56)))
	if s.t < 100:
		for i in s.me.size():
			var at := _head(i)
			var tip := at + Vector2(0, -38.0 - 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-14, -21), tip + Vector2(14, -21)]), Hero.CLOTH[i])
	if s.mode == "end" and s.clock > 96:
		for i in s.best:
			Kit.burst(c, _head(i) + Vector2(64 if i % 2 == 0 else -64, -30), (s.clock + i * 5) % 28, 48.0, Hero.CLOTH[i].lightened(0.15), i)

func _who(place: int) -> int:
	for i in s.me.size():
		if s.me[i].place == place:
			return i
	return 0

func _table(c: CanvasItem) -> void:
	var y := _hop(1, 0.55)
	var top := PackedVector2Array([Vector2(272, 300 + y), Vector2(688, 300 + y), Vector2(836, 506 + y), Vector2(124, 506 + y)])
	c.draw_colored_polygon(PackedVector2Array([Vector2(150, 520), Vector2(810, 520), Vector2(840, 540), Vector2(120, 540)]), Color(0, 0, 0, 0.35))
	Kit.shape(c, PackedVector2Array([Vector2(122, 504 + y), Vector2(838, 504 + y), Vector2(834, 530 + y), Vector2(126, 530 + y)]), Color("7c4526"), 4.0)
	Kit.shape(c, top, Color("b8713d"), 4.5)
	for q in 5:                                             # the boards
		var u := (q + 1) / 6.0
		c.draw_line(Vector2(lerpf(272.0, 688.0, u), 302 + y), Vector2(lerpf(124.0, 836.0, u), 504 + y), Color("8f522b"), 3.5)
	for q in 26:                                            # scratches and rings of old cups
		var v := Kit.noise(q + 40)
		var x := lerpf(lerpf(285.0, 140.0, v), lerpf(675.0, 820.0, v), Kit.noise(q))
		var at := Vector2(x, 308.0 + 190.0 * v + y)
		if q % 6 == 0:
			c.draw_set_transform(at, 0.0, Vector2(1.0, 0.6))
			c.draw_arc(Vector2.ZERO, 15.0, 0.3, 5.6, 18, Color("9a5a30"), 3.0)
			c.draw_set_transform(Vector2.ZERO)
		else:
			c.draw_line(at, at + Vector2(10.0 + 16.0 * Kit.noise(q + 9), 1.5), Color("cf8b52") if q % 2 == 0 else Color("9a5a30"), 2.2)
	if s.mode == "end":                                     # the crack
		var u := Kit.ease_io(Kit.span(s.clock, 4, 70))
		var line := PackedVector2Array([Vector2(480, 300)])
		for q in 12:
			if (q + 1) / 12.0 <= u + 0.04:
				line.append(Vector2(480.0 + (13.0 if q % 2 == 0 else -11.0) + 8.0 * (Kit.noise(q) - 0.5), 300.0 + 206.0 * (q + 1) / 12.0))
		if line.size() > 1:
			c.draw_polyline(line, Kit.INK, 4.0 + 6.0 * u)
			c.draw_polyline(line, Color("4a2612"), 2.0 + 2.0 * u)
	if s.quake.t > 0 and s.quake.t < 12 and s.quake.a > 7.0:      # dust from the joints
		var u: float = s.quake.t / 12.0
		for q in 8:
			c.draw_circle(Vector2(150.0 + 95.0 * q, 514.0 + 12.0 * u), 5.0 + 6.0 * u, Color(0.95, 0.85, 0.7, 0.5 * (1.0 - u)))

## The halves lie against each other; in the middle sits the cat.
func _ruin(c: CanvasItem) -> void:
	var u := Kit.ease_in(Kit.span(s.clock, 78, 94))
	var back := 6.0 * Kit.swell(Kit.span(s.clock, 94, 106))
	c.draw_colored_polygon(PackedVector2Array([Vector2(100, 512), Vector2(860, 512), Vector2(900, 540), Vector2(60, 540)]), Color(0, 0, 0, 0.35))
	for side in [-1.0, 1.0]:
		var away := Vector2(480.0 + side * 208.0, 300.0 + 40.0 * u)
		var near := Vector2(480.0 + side * (356.0 + 10.0 * u), 506.0 - 16.0 * u)
		var mid := Vector2(480.0 + side * 5.0, 300.0 + 118.0 * u - back)
		var low := Vector2(480.0 + side * 12.0, 506.0 + 34.0 * u - back)
		var tear := PackedVector2Array([away, mid])
		for q in 5:
			tear.append(mid.lerp(low, (q + 0.5) / 5.0) + Vector2(side * (9.0 if q % 2 == 0 else -2.0), 0))
		tear.append(low)
		tear.append(near)
		Kit.shape(c, tear, Color("b8713d") if side < 0.0 else Color("a7633a"), 4.5)
		for q in 2:
			var w := (q + 1) / 3.0
			c.draw_line(away.lerp(mid, w), near.lerp(low, w), Color("8f522b"), 3.5)
		c.draw_line(near + Vector2(0, 6), low + Vector2(0, 6), Color("7c4526"), 12.0)
		c.draw_line(near + Vector2(0, 13), low + Vector2(0, 13), Kit.INK, 3.5)
	for q in 9:
		var x := 480.0 + (q - 4) * 27.0
		c.draw_set_transform(Vector2(x, 500.0 - absf(q - 4.0) * 11.0 + 6.0 * Kit.noise(q)), q * 1.3, Vector2.ONE)
		_domino(c, Vector2.ZERO, [q % 7, (q * 3) % 7], false, 0.8)
		c.draw_set_transform(Vector2.ZERO)
	var fall := Kit.ease_in(Kit.span(s.clock, 78, 96))
	_cat_body(c, Vector2(480, lerpf(380.0, 470.0, fall)), 1.0, true, 1.25)

## A stone with dots as on a real one. Upright, or lying in the row.
func _domino(c: CanvasItem, at: Vector2, stone: Array, upright: bool, size: float, back := false) -> void:
	var half := (Vector2(17, 32) if upright else Vector2(32, 17)) * size
	Kit.box(c, Rect2(at - half + Vector2(0, 5 * size), half * 2.0), Color("c9b58f"), 3.4 * size)
	Kit.box(c, Rect2(at - half, half * 2.0), Color("3a4a6a") if back else Color("fff9ea"), 3.4 * size)
	if back:
		Kit.shape(c, PackedVector2Array([at + Vector2(-8, 0) * size, at + Vector2(0, -11) * size, at + Vector2(8, 0) * size, at + Vector2(0, 11) * size]), Color("ffd23f"), 2.4)
		return
	if upright:
		c.draw_line(at + Vector2(-12, 0) * size, at + Vector2(12, 0) * size, Kit.INK, 2.4 * size)
	else:
		c.draw_line(at + Vector2(0, -12) * size, at + Vector2(0, 12) * size, Kit.INK, 2.4 * size)
	var step := (Vector2(0, 15.5) if upright else Vector2(15.5, 0)) * size
	_dots(c, at - step, stone[0], size, upright)
	_dots(c, at + step, stone[1], size, upright)

func _dots(c: CanvasItem, at: Vector2, n: int, size: float, upright: bool) -> void:
	var k := 8.0 * size
	var list := []
	if n % 2 == 1:
		list.append(Vector2.ZERO)
	if n >= 2:
		list.append_array([Vector2(-k, -k), Vector2(k, k)])
	if n >= 4:
		list.append_array([Vector2(k, -k), Vector2(-k, k)])
	if n == 6:
		list.append_array([Vector2(-k, 0), Vector2(k, 0)] if upright else [Vector2(0, -k), Vector2(0, k)])
	var tone: Color = [Kit.INK, Color("2a7fd0"), Color("2f9a4a"), Color("d8393f"), Color("8a4fc0"), Color("e07a1c"), Color("20242e")][n]
	for p in list:
		c.draw_circle(at + p, 3.7 * size, tone)

func _stones(c: CanvasItem, i: int) -> void:
	var m: Dictionary = s.me[i]
	if s.mode in ["last", "end"]:
		return
	var base: Vector2 = _place(m, HANDS)
	c.draw_set_transform(base + Vector2(0, 30 + _hop(1, 0.55)), 0.0, Vector2(1.0, 0.35))
	c.draw_arc(Vector2.ZERO, 62.0, 0, TAU, 36, Color(Hero.CLOTH[i], 0.8), 9.0)      # whose they are
	c.draw_set_transform(Vector2.ZERO)
	for q in 3:
		if m.stones[q][0] < 0 or m.st in ["slam", "wrong"] and m.key == q and m.t < 26:
			continue
		var at := base + Vector2(-38.0 + 38.0 * q, _hop(5 + q, 1.0))
		var turn: float = m.turn[q] / 14.0
		if turn > 0.0 and turn <= 1.0:                      # it turns over
			c.draw_set_transform(at + Vector2(0, -22.0 * Kit.swell(turn)), 0.0, Vector2(maxf(absf(cos(turn * PI)), 0.08), 1.0))
			_domino(c, Vector2.ZERO, m.stones[q], true, 1.0, turn > 0.5)
			c.draw_set_transform(Vector2.ZERO)
			continue
		_domino(c, at, m.stones[q], true, 1.0, turn > 1.0)

func _row(c: CanvasItem) -> void:
	var n: int = s.row.size()
	if s.mode == "last":
		_last_stone(c)
		return
	if s.mode == "end":
		_domino(c, Vector2(480, ROW_Y + _hop(2, 1.0)), [6, 6], false, 1.5)
		return
	if s.mode in ["look", "late"]:                          # look at the two ends
		for k in 2:
			var glow := 0.5 + 0.3 * sin(s.t * 0.12)
			var at := Vector2(_stone_x(0) - 16.0 if k == 0 else _stone_x(n - 1) + 16.0, ROW_Y + _hop(2, 0.8))
			Kit.box(c, Rect2(at - Vector2(24, 25), Vector2(48, 53)), Color(1.0, 0.85, 0.25, glow), 0.0)
			var tip := at + Vector2(-34 if k == 0 else 34, 2)
			var way := -1.0 if k == 0 else 1.0
			Kit.shape(c, PackedVector2Array([tip + Vector2(8 * way, 0), tip + Vector2(-3 * way, -8), tip + Vector2(-3 * way, 8)]), Color("ffd23f"), 2.6)
	for q in n:
		if s.row[q][0] < 0:
			continue
		var at := Vector2(_stone_x(q), ROW_Y + _hop(2, 0.8))
		if s.has("slide") and s.slide.t < 12 and q == (0 if s.slide.end == 0 else n - 1):
			at = Vector2(s.slide.x, s.slide.y).lerp(at, Kit.ease_out(s.slide.t / 12.0))
		_domino(c, at, s.row[q], false, 1.0)

## The ring closes, and on the fourth beat everybody slams.
func _last_stone(c: CanvasItem) -> void:
	var in_it := Kit.overshoot(Kit.span(s.clock, 0, 16))
	var at := Vector2(480, ROW_Y + _hop(2, 1.0))
	var left: float = BEAT * 4 - s.clock
	c.draw_set_transform(at, 0.0, Vector2(1.0, 0.62))
	c.draw_arc(Vector2.ZERO, 72.0, 0, TAU, 40, Color("ffd23f"), 6.0)
	if left > 0.0:
		c.draw_arc(Vector2.ZERO, 72.0 + 1.15 * left, 0, TAU, 48, Color(1.0, 0.96, 0.75, 0.9), 8.0)
	else:
		c.draw_arc(Vector2.ZERO, 72.0 - left * 4.0, 0, TAU, 48, Color(1.0, 0.96, 0.75, maxf(0.0, 0.8 + left * 0.04)), 10.0)
	c.draw_set_transform(Vector2.ZERO)
	_domino(c, at, [6, 6], false, 1.5 * in_it + 0.01)
	for q in 4:
		var on: bool = s.clock >= BEAT * (q + 1)
		Kit.disc(c, Vector2(420.0 + 40.0 * q, 132), 11.0 if q == 3 else 8.0, Color("ffd23f") if on else Color("6a5a70"), 3.0)

func _cup(c: CanvasItem, at: Vector2, i: int, turn: float) -> void:
	c.draw_set_transform(at, turn, Vector2.ONE)
	Kit.shape(c, PackedVector2Array([Vector2(-13, -15), Vector2(13, -15), Vector2(10, 14), Vector2(-10, 14)]), Hero.CLOTH[i], 3.2)
	c.draw_arc(Vector2(14, -1), 7.0, -PI * 0.5, PI * 0.5, 9, Kit.INK, 6.5)
	c.draw_arc(Vector2(14, -1), 7.0, -PI * 0.5, PI * 0.5, 9, Hero.CLOTH[i], 2.6)
	c.draw_set_transform(at + Vector2(0, -15).rotated(turn), turn, Vector2(1.0, 0.4))
	Kit.disc(c, Vector2.ZERO, 13.0, Color("5a3018"), 5.0)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_line(at + Vector2(-10, -3).rotated(turn), at + Vector2(10, -3).rotated(turn), Hero.TRIM[i], 4.0)
	if turn == 0.0 and s.quake.t < 14 and s.quake.a > 10.0:  # a drop
		for q in 2:
			c.draw_circle(at + Vector2(-6 + 12 * q, -24.0 - 14.0 * Kit.swell(s.quake.t / 14.0)), 3.2, Color("7a4a2a"))

# ---------------------------------------------------------------- the people

func _seat(i: int) -> Vector2:
	return _place(s.me[i], SEATS)

func _head(i: int) -> Vector2:
	var m: Dictionary = s.me[i]
	var seat := _seat(i)
	if m.place == 3:
		return Vector2(480, 506)
	var side := _side(i)
	var lean := _lean(i)
	return seat + Vector2(side * (6.0 + 30.0 * lean), -106.0 + 10.0 * lean + sin(s.t * 0.07 + i) * 1.5)

func _side(i: int) -> float:
	return [1.0, -1.0, 0.0, 0.0][s.me[i].place]

func _lean(i: int) -> float:
	var m: Dictionary = s.me[i]
	if m.st in ["slam", "last", "wrong"]:
		if m.t < RAISE:
			return -0.5 * Kit.ease_out(m.t / float(RAISE))
		return lerpf(-0.5, 1.0, Kit.span(m.t, RAISE, HIT)) * (1.0 - Kit.span(m.t, 20, 34))
	return 0.0

func _friend(c: CanvasItem, i: int) -> void:
	var m: Dictionary = s.me[i]
	var seat := _seat(i)
	var head := _head(i)
	var side := _side(i)
	var cloth: Color = Hero.CLOTH[i]
	var trim: Color = Hero.TRIM[i]
	var skin := Color("d9a074")
	var old: bool = s.players == 1 and i == 1
	if m.place == 3:                                        # we look over the shoulder of this one
		Kit.limb(c, Vector2(436, 556), Vector2(524, 556), 24, 24, cloth, 4.0)
		for q in 2:
			var wave := sin(s.t * 0.17 + q) * 4.0
			var tail := PackedVector2Array([head + Vector2(3, 0), head + Vector2(22 + 6 * q, 12 + wave), head + Vector2(34 + 9 * q, 26 + wave * 1.5)])
			c.draw_polyline(tail, Kit.INK, 10)
			c.draw_polyline(tail, trim, 5.5)
		Kit.disc(c, head, 23, skin, 4.0)
		c.draw_line(head + Vector2(-23, -7), head + Vector2(23, -7), trim, 9)
		Kit.disc(c, head + Vector2(2, -6), 5.5, trim, 2.6)
		return
	# the chair
	if side != 0.0:
		var x := seat.x - side * 40.0
		c.draw_line(Vector2(x, seat.y + 60), Vector2(x - side * 6.0, seat.y - 66), Kit.INK, 15.0)
		c.draw_line(Vector2(x, seat.y + 60), Vector2(x - side * 6.0, seat.y - 66), Color("4f8f8a"), 8.5)
		Kit.limb(c, Vector2(seat.x - side * 34.0, seat.y + 26), Vector2(seat.x + side * 34.0, seat.y + 26), 9, 9, Color("4f8f8a"), 3.6)
		Kit.limb(c, seat + Vector2(0, 8), seat + Vector2(side * 62.0, 12), 20, 16, cloth.darkened(0.35), 4.0)      # the thigh, then the shin
		Kit.limb(c, seat + Vector2(side * 62.0, 12), seat + Vector2(side * 58.0, 96), 15, 11, cloth.darkened(0.42), 4.0)
	else:
		for q in [-1.0, 1.0]:
			c.draw_line(Vector2(seat.x + q * 46.0, seat.y), Vector2(seat.x + q * 44.0, seat.y - 92), Kit.INK, 13.0)
			c.draw_line(Vector2(seat.x + q * 46.0, seat.y), Vector2(seat.x + q * 44.0, seat.y - 92), Color("4f8f8a"), 7.0)
		c.draw_line(Vector2(seat.x - 44, seat.y - 84), Vector2(seat.x + 44, seat.y - 84), Kit.INK, 15.0)
		c.draw_line(Vector2(seat.x - 44, seat.y - 84), Vector2(seat.x + 44, seat.y - 84), Color("4f8f8a"), 9.0)
	if side == 0.0:                                         # seen only when the table is gone
		Kit.limb(c, seat + Vector2(-40, 14), seat + Vector2(40, 14), 9, 9, Color("4f8f8a"), 3.6)
		for q in [-1.0, 1.0]:
			Kit.limb(c, seat + Vector2(12 * q, 6), seat + Vector2(26 * q, 44), 19, 16, cloth.darkened(0.35), 4.0)
			Kit.limb(c, seat + Vector2(26 * q, 44), seat + Vector2(26 * q, 118), 15, 11, cloth.darkened(0.42), 4.0)
	var chest := seat.lerp(head, 0.56)
	Kit.limb(c, seat, chest, 23, 29, cloth, 4.0)
	c.draw_line(seat + Vector2(-21, -4), seat + Vector2(21, -4), trim, 8)
	Kit.limb(c, chest.lerp(head, 0.45), head, 10, 10, skin, 4.0)
	var wave := sin(s.t * 0.17) * 6.0
	if not old:
		for q in 2:
			var back := -1.0 if side == 0.0 else -side
			var tail := PackedVector2Array([head + Vector2(18 * back, -7), head + Vector2(37 * back, 1 + q * 9 - wave * 0.4), head + Vector2(56 * back, 9 + q * 12 - wave)])
			c.draw_polyline(tail, Kit.INK, 10)
			c.draw_polyline(tail, trim, 5.5)
	Kit.disc(c, head, 23, skin, 4.0)
	_face(c, i, head, side, old)

func _face(c: CanvasItem, i: int, head: Vector2, side: float, old: bool) -> void:
	var m: Dictionary = s.me[i]
	var trim: Color = Hero.TRIM[i]
	var look := Vector2(480, ROW_Y) - head                  # where he looks: at the row, or at the one who was wrong
	var blamed: bool = s.blame >= 0 and s.blame < s.me.size() and s.me[s.blame].stun > 34
	var mood := "look"
	if blamed and s.blame == i:
		mood = "sad"
		look = Vector2(0, 1)
	elif blamed:
		look = _head(s.blame) - head
		mood = "stare"
	elif m.st in ["slam", "last"]:
		mood = "roar"
	elif m.glad > 0:
		mood = "glad"
	elif s.quake.t < 16 and s.quake.a > 20.0:
		mood = "ooh"
	if s.mode == "end" and s.clock > 78:
		mood = "ooh" if s.clock < 98 else "glad" if i in s.best else "look"
		look = Vector2(480, 460) - head
	look = look.normalized() * 2.6
	var mid := head + Vector2(side * 7.0, 0)
	if old:                                                 # a hat, a white moustache, eyes shut
		c.draw_line(head + Vector2(-32, -13), head + Vector2(32, -13), Kit.INK, 11.0)
		c.draw_line(head + Vector2(-30, -13), head + Vector2(30, -13), Color("f3e3c0"), 5.5)
		Kit.box(c, Rect2(head + Vector2(-20, -33), Vector2(40, 19)), Color("f3e3c0"), 3.6)
		c.draw_line(head + Vector2(-19, -18), head + Vector2(19, -18), Hero.CLOTH[i], 5.0)
	else:
		c.draw_line(head + Vector2(-23, -9), head + Vector2(23, -9), trim, 9)
	for q in [-1.0, 1.0]:
		var e := mid + Vector2(8.5 * q, 3.0)
		if old and mood in ["look", "stare"] and s.mode != "end":
			c.draw_arc(e + Vector2(0, -3), 5.0, 0.2, PI - 0.2, 8, Kit.INK, 3.0)
			continue
		if mood == "glad":
			c.draw_arc(e + Vector2(0, 2), 5.4, PI, TAU, 8, Kit.INK, 3.4)
			continue
		var r := 7.4 if mood in ["ooh", "stare"] else 5.6
		c.draw_circle(e, r + 2.0, Kit.INK)
		c.draw_circle(e, r, Color.WHITE)
		c.draw_circle(e + look, 2.6, Kit.INK)
		if mood == "roar":
			c.draw_line(e + Vector2(-7, -8 + 3 * -q), e + Vector2(7, -8 + 3 * q), Kit.INK, 3.6)
	var mouth := mid + Vector2(0, 14)
	if old:
		for q in [-1.0, 1.0]:
			Kit.limb(c, mouth + Vector2(1 * q, -2), mouth + Vector2(14 * q, 2), 5.0, 2.5, Color.WHITE, 2.6)
		if mood == "look" and s.mode in ["look", "turn"]:
			for q in 2:                                     # he sleeps
				var u := fmod(s.t * 0.012 + q * 0.5, 1.0)
				c.draw_arc(head + Vector2(-side * 20.0 - side * 26.0 * u, -34.0 - 34.0 * u), 4.0 + 5.0 * u, 0, TAU, 14, Color(1, 1, 1, 0.8 * (1.0 - u)), 3.0)
		return
	if mood == "glad":
		c.draw_arc(mouth + Vector2(0, -4), 7.0, 0.2, PI - 0.2, 9, Kit.INK, 3.2)
	elif mood == "sad":
		c.draw_arc(mouth + Vector2(0, 4), 6.0, PI, TAU, 9, Kit.INK, 3.2)
		c.draw_circle(head + Vector2(-20, -18.0 + fmod(s.t * 0.6, 20.0)), 4.0, Color("8fd8ff"))
	elif mood in ["roar", "ooh"]:
		c.draw_circle(mouth, 6.5 if mood == "roar" else 4.6, Kit.INK)
		if mood == "roar":
			c.draw_line(mouth + Vector2(-4, -3), mouth + Vector2(4, -3), Color.WHITE, 2.6)
	else:
		c.draw_line(mouth + Vector2(-5, 0), mouth + Vector2(5, 0), Kit.INK, 3.0)

func _arms(c: CanvasItem, i: int) -> void:
	var m: Dictionary = s.me[i]
	var head := _head(i)
	var side := _side(i)
	var skin := Color("d9a074")
	var trim: Color = Hero.TRIM[i]
	var base: Vector2 = _place(m, HANDS)
	var root_a := head + Vector2(24, 40)
	var root_b := head + Vector2(-24, 40)
	var rest_a := base + Vector2(66, 36)
	var rest_b := base + Vector2(-66, 36)
	if side != 0.0:
		root_a = head + Vector2(side * 14.0, 42)
		root_b = head + Vector2(-side * 6.0, 44)
		rest_a = base + Vector2(-side * 66.0, 30)
		rest_b = base + Vector2(-side * 78.0, 2)
	elif m.place == 2:
		rest_a = base + Vector2(86, 10)
		rest_b = base + Vector2(-86, 10)
	else:
		root_a = Vector2(530, 548)
		root_b = Vector2(430, 548)
		rest_a = base + Vector2(68, 34)
		rest_b = base + Vector2(-68, 34)
	var hand_a := rest_a
	var hand_b := rest_b
	var stone := []
	var t: int = m.t
	if m.st in ["slam", "last", "wrong"]:                   # up, and down
		var from := base + Vector2(-38.0 + 38.0 * m.key, -6)
		var high := head + Vector2(side * 14.0 + (52.0 if side == 0.0 else 0.0), -66.0)
		var down := base + Vector2(-38.0 + 38.0 * m.key, -14) if m.st != "last" else Vector2(480, ROW_Y).lerp(base, 0.42)
		if t < RAISE:
			hand_a = from.lerp(high, Kit.ease_out(t / float(RAISE)))
		elif t < HIT:
			hand_a = high.lerp(down, Kit.ease_in(Kit.span(t, RAISE, HIT)))
		else:
			hand_a = down.lerp(rest_a, Kit.ease_io(Kit.span(t, 20, 34)))
		if m.st != "last" and m.stones[m.key][0] >= 0 and t < (HIT if m.st == "slam" else 26):
			stone = m.stones[m.key]
		if m.st == "wrong":                                 # it jumps back into his hand
			hand_a.y -= 34.0 * Kit.swell(Kit.span(t, HIT, 26))
	elif m.stun > 0 and s.blame == i:
		hand_a = head + Vector2(20 if side == 0.0 else side * 22.0, 8)      # a hand on the cheek
	elif m.glad > 0:
		hand_a = hand_a.lerp(head + Vector2(40 if side == 0.0 else side * 30.0, -50.0 + 6.0 * sin(m.glad * 0.6)), Kit.span(m.glad, 0, 10))
	if s.mode == "end":                                     # everybody saves the cup
		var u := Kit.ease_io(Kit.span(s.clock, 26, 44))
		hand_b = rest_b.lerp(CUPS[m.place], Kit.span(s.clock, 14, 26)).lerp(head + Vector2(-48 if side == 0.0 else side * 34.0, -34.0), u)
		if s.clock > 96 and i in s.best:
			hand_a = head + Vector2(46 if side == 0.0 else -side * 10.0, -62.0 + 9.0 * sin(s.clock * 0.3))
			hand_b.y -= 12.0 + 8.0 * sin(s.clock * 0.3 + 1.0)
	var long_b := maxf(46.0, root_b.distance_to(hand_b) * 0.53)
	var elbow_b := Kit.joint(root_b, hand_b, long_b, long_b, 1.0 if side >= 0.0 else -1.0)
	Kit.limb(c, root_b, elbow_b, 12, 10, skin.darkened(0.16), 3.6)
	Kit.limb(c, elbow_b, hand_b, 10, 9, skin.darkened(0.16), 3.6)
	Kit.disc(c, hand_b, 13, trim.darkened(0.15), 3.6)
	if s.mode == "end" and s.clock > 26:
		_cup(c, hand_b + Vector2(0, -16), i, 0.06 * sin(s.clock * 0.2))
	var long_a := maxf(46.0, root_a.distance_to(hand_a) * 0.53)
	var elbow_a := Kit.joint(root_a, hand_a, long_a, long_a, 1.0 if side < 0.0 else -1.0)
	Kit.limb(c, root_a, elbow_a, 13, 11, skin, 3.6)
	Kit.limb(c, elbow_a, hand_a, 11, 10, skin, 3.6)
	if not stone.is_empty():
		_domino(c, hand_a + Vector2(0, -16), stone, true, 1.0)
	Kit.disc(c, hand_a, 14, trim, 3.6)
	if m.st != "" and t >= HIT and t < HIT + 9:             # the blow itself
		Kit.burst(c, hand_a, t - HIT, 62.0 if m.right or m.st == "last" else 34.0, Color("fff3c4"), i)

# ---------------------------------------------------------------- the cat

func _draw_cat(c: CanvasItem) -> void:
	var cat: Dictionary = s.cat
	if cat.walk >= 0:
		var x := _cat_x()
		_cat_body(c, Vector2(x, ROW_Y + 10.0 - 4.0 * absf(sin(cat.walk * 0.5))), -1.0, false, 1.0)
		return
	var at: Vector2 = SPOTS[cat.spot]
	var u := Kit.span(cat.t, 0, 20)
	if cat.t < 0:
		at = SPOTS[cat.from]
	elif u < 1.0:                                           # all four legs in the air
		at = SPOTS[cat.from].lerp(SPOTS[cat.spot], Kit.ease_io(u)) + Vector2(0, -74.0 * Kit.swell(u))
	_cat_body(c, at, 1.0 if at.x < 480.0 else -1.0, not (u > 0.0 and u < 1.0) or cat.t < 0, 1.0, u > 0.0 and u < 1.0)

func _cat_body(c: CanvasItem, at: Vector2, dir: float, sits: bool, size: float, air := false) -> void:
	var fur := Color("4a4458")
	var pale := Color("f3e6d8")
	var k := Vector2(dir * size, size)
	c.draw_set_transform(at, 0.0, k)
	var wag := sin(s.t * 0.08) * 6.0
	if air:
		for q in 4:
			var x := -17.0 + 11.0 * q
			Kit.limb(c, Vector2(x, -12), Vector2(x + (q - 1.5) * 7.0, 6), 5.0, 4.0, fur, 2.8)
		c.draw_polyline(PackedVector2Array([Vector2(-20, -18), Vector2(-34, -30), Vector2(-36, -50)]), Kit.INK, 12.0)
		c.draw_polyline(PackedVector2Array([Vector2(-20, -18), Vector2(-34, -30), Vector2(-36, -50)]), fur, 7.0)
		Kit.limb(c, Vector2(-14, -17), Vector2(14, -19), 12.0, 11.0, fur, 3.2)
	elif sits:
		c.draw_polyline(PackedVector2Array([Vector2(-10, -4), Vector2(-26, -2), Vector2(-33, -10 + wag * 0.4), Vector2(-30, -20 + wag)]), Kit.INK, 11.0)
		c.draw_polyline(PackedVector2Array([Vector2(-10, -4), Vector2(-26, -2), Vector2(-33, -10 + wag * 0.4), Vector2(-30, -20 + wag)]), fur, 6.0)
		Kit.limb(c, Vector2(-4, -12), Vector2(5, -30), 15.0, 10.0, fur, 3.2)
		Kit.limb(c, Vector2(9, -24), Vector2(10, -4), 5.5, 5.0, fur, 2.8)
		c.draw_circle(Vector2(11, -3), 4.5, pale)
		c.draw_circle(Vector2(8, -25), 6.0, pale)
	else:
		for q in 4:
			var x := -15.0 + 10.0 * q
			Kit.limb(c, Vector2(x, -12), Vector2(x + 6.0 * sin(s.t * 0.5 + q * PI * 0.5), 0), 5.0, 4.0, fur, 2.8)
		c.draw_polyline(PackedVector2Array([Vector2(-18, -20), Vector2(-30, -36), Vector2(-27, -52 + wag)]), Kit.INK, 11.0)
		c.draw_polyline(PackedVector2Array([Vector2(-18, -20), Vector2(-30, -36), Vector2(-27, -52 + wag)]), fur, 6.0)
		Kit.limb(c, Vector2(-13, -18), Vector2(13, -19), 11.0, 10.0, fur, 3.2)
	var head := Vector2(10, -44) if sits and not air else Vector2(25, -29)
	for q in [-1.0, 1.0]:
		Kit.shape(c, PackedVector2Array([head + Vector2(3 * q, -10), head + Vector2(12 * q, -22), head + Vector2(13 * q, -5)]), fur, 2.8)
	Kit.disc(c, head, 13.0, fur, 3.2)
	c.draw_circle(head + Vector2(2, 5), 6.0, pale)
	c.draw_circle(head + Vector2(2, 2), 2.0, Color("e8707a"))
	var shut: bool = sits and not air and s.mode != "end" and s.quake.t > 40       # it was not there, it saw nothing
	for q in [-1.0, 1.0]:
		var e := head + Vector2(2.0 + 6.0 * q, -3.0)
		if shut:
			c.draw_line(e + Vector2(-3, 0), e + Vector2(3, 0), Color("ffe36b"), 2.6)
		else:
			c.draw_circle(e, 4.4 if air else 3.4, Color("ffe36b"))
			c.draw_line(e + Vector2(0, -3), e + Vector2(0, 3), Kit.INK, 1.8)
	c.draw_set_transform(Vector2.ZERO)

func make_sounds() -> Dictionary:
	return {
		"up": Synth.hiss(0.09, 0.14, 0.5),
		"slam": Synth.mix([Synth.hiss(0.05, 0.8, 0.2), Synth.tone(170, 60, 0.18, 0.8), Synth.after(Synth.hiss(0.03, 0.05, 0.1), Synth.tone(1900, 1700, 0.05, 0.14, "triangle"), 0.09)]),
		"double": Synth.mix([Synth.hiss(0.09, 0.9, 0.3), Synth.tone(130, 38, 0.4, 0.95), Synth.after(Synth.hiss(0.03, 0.05, 0.1), Synth.tone(2100, 1500, 0.12, 0.18, "triangle"), 0.12)]),
		"point": Synth.after(Synth.hiss(0.02, 0.02), Synth.after(Synth.tone(784, 784, 0.07, 0.2, "square"), Synth.tone(1047, 1047, 0.16, 0.2, "square"), 0.07), 0.12),
		"wrong": Synth.mix([Synth.tone(150, 80, 0.1, 0.5), Synth.after(Synth.tone(330, 300, 0.12, 0.2, "saw"), Synth.tone(240, 190, 0.3, 0.2, "saw"), 0.14)]),
		"draw": Synth.mix([Synth.hiss(0.06, 0.25, 0.2), Synth.tone(700, 900, 0.06, 0.12, "triangle")]),
		"turn": Synth.after(Synth.hiss(0.03, 0.3, 0.1), Synth.after(Synth.hiss(0.03, 0.3, 0.1), Synth.hiss(0.03, 0.3, 0.1), 0.06), 0.06),
		"tick": Synth.mix([Synth.hiss(0.03, 0.35, 0.1), Synth.tone(1300, 900, 0.05, 0.2, "triangle")]),
		"knock": Synth.mix([Synth.tone(200, 90, 0.12, 0.7), Synth.hiss(0.03, 0.4, 0.2)]),
		"cat": Synth.tone(620, 760, 0.25, 0.14, "saw", 0.03),
		"meow": Synth.after(Synth.tone(600, 860, 0.16, 0.16, "saw", 0.02), Synth.tone(860, 520, 0.34, 0.16, "saw", 0.03), 0.15),
		"crack": Synth.mix([Synth.tone(90, 260, 1.0, 0.25, "saw", 0.12), Synth.hiss(1.0, 0.2, 0.3)]),
		"break": Synth.mix([Synth.hiss(0.5, 0.8, 0.5), Synth.tone(120, 34, 0.6, 0.9), Synth.after(Synth.hiss(0.05, 0.4, 0.2), Synth.hiss(0.08, 0.4, 0.2), 0.3)]),
		"cheer": Synth.after(Synth.mix([Synth.tone(523, 523, 0.2, 0.24, "square"), Synth.tone(659, 659, 0.2, 0.2, "square")]), Synth.mix([Synth.tone(784, 784, 0.8, 0.24, "square"), Synth.tone(1047, 1047, 0.8, 0.18, "square"), Synth.hiss(0.8, 0.12, 0.4)]), 0.2),
	}
