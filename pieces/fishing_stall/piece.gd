extends "res://kit/piece.gd"
## THE FISHING STALL, a party game for one to four friends at a June party in Fortaleza.
## Storyboard
##   0 s     A wooden basin full of sand; paper fish stand in it, each with a ring in its mouth. An arrow over every friend.
##   Rod     The pad moves the tip of the rod. The hook hangs on a line and comes after it, late and heavy, like a pendulum.
##           Hold still, and it comes to rest. A small cross on the sand shows where it hangs.
##   Hook    Any button lowers the line. Through the ring: the fish comes up. Not through it: the hook only pokes the sand.
##   Carry   To the own bucket. Swing it too much and it slips off. Small blue ones are easy, big red ones heavy. An old boot is an old boot.
##   Hit     Any button beside a line that carries a fish: it swings.
##   Tug     Two hooks in one fish: it gets longer and longer like chewing gum, tears off, and slaps the loser in the face.
##   20 s    The sand moves. A very large fish rises out of it, with a ring as big as a wheel. All hooks in! Hold a button to pull;
##           when it shakes, let go, or the hook jumps out. Whoever has pulled longest is carried away over the street, waving.
const PLAY := 1200
const RISE := 80
const LAST := PLAY + 420
const ENDING := 170
const HIGH := 165.0             # the tip of the rod over the sand
const HANG := 104.0             # how high the hook hangs
const KINDS := [
	{"name": "blue", "points": 10, "ring": 14.0, "size": 34.0, "lift": 24, "speed": 4.2, "slip": 54.0},
	{"name": "yellow", "points": 20, "ring": 11.0, "size": 46.0, "lift": 32, "speed": 3.2, "slip": 45.0},
	{"name": "red", "points": 50, "ring": 9.0, "size": 60.0, "lift": 42, "speed": 2.4, "slip": 30.0},
	{"name": "boot", "points": 0, "ring": 16.0, "size": 40.0, "lift": 30, "speed": 3.0, "slip": 60.0},
	{"name": "gold", "points": 60, "ring": 21.0, "size": 66.0, "lift": 62, "speed": 2.4, "slip": 34.0}]
const BIG := Vector2(480.0, 392.0)

func info() -> Dictionary:
	return {"kind": "bonus", "title": "The fishing stall", "city": "fortaleza", "seconds": 30, "versus": true, "players": 4}

func start() -> void:
	s.luck = rand_int(0, 9999)
	if s.players == 1:
		s.rival = 0
		s.heroes.append(Hero.make(1, 860.0, 474.0, -1))
	var n: int = s.heroes.size()
	s.me = []
	for i in n:
		var place: int = (i + int(s.luck)) % n
		var at := Vector2(92.0 if place == 0 else 868.0, 474.0)
		var pail := Vector2(176.0 if place == 0 else 784.0, 462.0)
		if place >= 2:                                      # behind the basin
			at = Vector2(480.0 if n == 3 else 340.0 if place == 2 else 620.0, 374.0)
			pail = Vector2(at.x + (62.0 if at.x < 500.0 else -62.0), 345.0)
		s.heroes[i].x = at.x
		s.heroes[i].y = at.y
		s.heroes[i].dir = 1 if at.x < 481.0 else -1
		var tip := Vector2(lerpf(at.x, 480.0, 0.32), 400.0 if place < 2 else 366.0)
		if n == 3 and place == 2:
			tip.x = 480.0
		s.me.append({"place": place, "pail": pail, "x": tip.x, "y": tip.y, "vx": 0.0, "vy": 0.0, "ox": 0.0, "oy": 0.0, "ux": 0.0, "uy": 0.0,
			"st": "", "t": 0, "old": 0, "kind": -1, "tone": 0, "points": 0, "slap": 0, "stop": 0, "glad": 0, "pull": 0, "count": 0, "tangle": -1, "loose": 0, "wait": 0})
	s.fish = []
	for q in 12:
		s.fish.append(_new_fish(q))
	s.tugs = []
	s.bits = []
	s.pops = []
	s.best = []
	s.ride = -1
	s.shake = {"on": false, "t": 0, "next": 90}
	s.hold = 0
	_count()

func _new_fish(q: int) -> Dictionary:
	var luck := rand_int(0, 99)
	var kind := 0 if luck < 42 else 1 if luck < 74 else 2 if luck < 90 else 3
	return {"q": q, "x": 268.0 + 84.8 * (q % 6) + rand_float(-15, 15) + (22.0 if q > 5 else -22.0) * 0.5, "y": (363.0 if q < 6 else 410.0) + rand_float(-9, 9),
		"kind": kind, "t": -rand_int(0, 20), "gone": false, "poke": 0, "dir": 1 if rand_int(0, 1) == 0 else -1}

func _count() -> void:
	for i in s.heroes.size():
		if i < s.players:
			s.score[i] = s.me[i].points
		else:
			s.rival = s.me[i].points

func _pop(at: Vector2, n: int, who: int) -> void:
	s.pops.append({"x": at.x, "y": at.y, "t": 0, "n": n, "who": who})

func _sand(at: Vector2, n: int) -> void:
	for q in n:
		s.bits.append({"x": at.x + rand_float(-8, 8), "y": at.y, "vx": rand_float(-2, 2), "vy": rand_float(-4.5, -1.5), "t": rand_int(0, 8), "c": 0})

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 56)
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.vy += 0.24
		b.y += b.vy
	s.bits = s.bits.filter(func(b): return b.t < 34)
	if s.hold > 0:
		s.hold -= 1
		s.t -= 1
		return
	var hands := []
	for i in s.heroes.size():
		hands.append(inputs[i] if i < s.players else _think(i))
	if s.t < LAST:
		for i in s.heroes.size():
			_rod(i, hands[i])
		_tangles(hands)
		_pulls(hands)
	for i in s.heroes.size():
		s.me[i].old = hands[i]
	if s.t < PLAY:
		if s.t in [400, 820]:                               # a golden one, in the middle, with a wide ring: everybody wants it
			s.fish.append({"q": 12, "x": 480.0 + rand_float(-30, 30), "y": 388.0, "kind": 4, "t": 0, "gone": false, "poke": 0, "dir": 1})
			_sand(Vector2(480, 390), 14)
			play("golden")
		s.fish = s.fish.filter(func(f): return f.kind != 4 or not f.gone)
		for q in s.fish.size():
			var f: Dictionary = s.fish[q]
			f.t += 1
			f.poke = maxi(int(f.poke) - 1, 0)
			if f.gone and f.t > 80 and f.kind != 4:
				s.fish[q] = _new_fish(q)
				_sand(Vector2(s.fish[q].x, s.fish[q].y), 5)
	else:
		_finale(hands)
	_count()

func finished() -> bool:
	return s.t >= LAST + ENDING

func _tip_of(m: Dictionary) -> Vector2:
	return Vector2(m.x, m.y)

func _hook(m: Dictionary) -> Vector2:
	return Vector2(m.x + m.ox, m.y + m.oy)

## How high the hook is over the sand.
func _height(m: Dictionary) -> float:
	if m.st == "down":
		return HANG * (1.0 - Kit.ease_in(Kit.span(m.t, 0, 15)))
	if m.st == "miss":
		return HANG * Kit.ease_io(Kit.span(m.t, 20, 54))
	if m.st == "tug":
		return 46.0
	if m.st == "big":
		return 0.0
	if m.st == "up":
		return HANG * Kit.ease_io(Kit.span(m.t, 4, KINDS[m.kind].lift))
	return HANG

func _rod(i: int, input: int) -> void:
	var m: Dictionary = s.me[i]
	var pressed: bool = (input & ~int(m.old)) & (Kit.PUNCH | Kit.KICK | Kit.JUMP | Kit.GUARD) != 0
	m.t += 1
	for k in ["slap", "stop", "glad", "loose", "wait"]:
		m[k] = maxi(int(m[k]) - 1, 0)
	var dx := int(input & Kit.RIGHT != 0) - int(input & Kit.LEFT != 0)
	var dy := int(input & Kit.DOWN != 0) - int(input & Kit.UP != 0)
	var fast := 5.0
	if m.kind >= 0:
		fast = KINDS[m.kind].speed
	if m.st in ["down", "miss", "up", "big", "tug"] or m.slap > 0 or s.t < 30:
		fast = 0.0
	if m.tangle >= 0:
		fast *= 0.3
	var wx: float = m.vx
	var wy: float = m.vy
	m.vx = lerpf(m.vx, dx * fast, 0.16)
	m.vy = lerpf(m.vy, dy * fast * 0.62, 0.16)
	m.x = clampf(m.x + m.vx, 160.0, 800.0)
	m.y = clampf(m.y + m.vy, 340.0, 464.0)
	# the hook comes after it
	m.ux += -0.015 * m.ox - 0.042 * m.ux - (m.vx - wx)
	m.uy += -0.015 * m.oy - 0.042 * m.uy - (m.vy - wy)
	m.ox += m.ux
	m.oy += m.uy
	if m.st in ["big", "tug"]:
		m.ox *= 0.9
		m.oy *= 0.9
	match m.st:
		"":
			if pressed and m.slap == 0 and s.t > 40:
				_press(i)
		"down":
			if m.t >= 15:
				_landed(i)
		"miss":
			if m.t >= 54:
				m.st = ""
		"up":
			if m.t >= KINDS[m.kind].lift:
				m.st = "carry"
				m.t = 0
	if m.st == "carry" or m.st == "up" and m.t > 12:
		if Vector2(m.ox, m.oy * 1.5).length() > KINDS[m.kind].slip:       # it slips off
			_sand(_hook(m) - Vector2(0, 20), 6)
			s.bits.append({"x": _hook(m).x, "y": _hook(m).y - HANG + 20.0, "vx": m.ux * 0.7, "vy": -1.0, "t": 0, "c": 10 + m.kind})
			m.st = ""
			m.kind = -1
			m.wait = 20
			play("slip")
	if m.st == "carry":
		if absf(_hook(m).x - m.pail.x) < 26.0 and absf(m.y - m.pail.y) < 26.0:
			var n: int = KINDS[m.kind].points
			m.points += n
			m.glad = 30
			m.count += 1
			_pop(m.pail + Vector2(0, -96), n, i)
			s.bits.append({"x": m.pail.x, "y": m.pail.y - 56.0, "vx": 0.0, "vy": 2.0, "t": 14, "c": 10 + m.kind})
			play("boot" if n == 0 else "bucket_%d" % m.kind)
			m.st = ""
			m.kind = -1

func _press(i: int) -> void:
	var m: Dictionary = s.me[i]
	for j in s.heroes.size():                               # hit the line of the neighbour
		var o: Dictionary = s.me[j]
		var gap: Vector2 = _hook(o) - _hook(m)
		if j != i and (o.st == "up" and o.t > 6 or o.st == "carry" and o.t < 22) and absf(gap.x) < 66.0 and absf(gap.y) < 44.0 and m.wait == 0:
			_tug(j, i)                                      # his own hook goes through the same ring
			return
		if j != i and o.st == "carry" and absf(gap.x) < 58.0 and absf(gap.y) < 40.0 and m.wait == 0:
			o.ux += 3.4 * (signf(gap.x) if gap.x != 0.0 else 1.0)
			m.ux -= 1.6 * (signf(gap.x) if gap.x != 0.0 else 1.0)
			m.wait = 50
			s.bits.append({"x": (_hook(o).x + _hook(m).x) * 0.5, "y": m.y - HANG, "vx": 0.0, "vy": -0.3, "t": 0, "c": 20})
			play("clack")
			return
	m.st = "down"
	m.t = 0
	play("down")

func _tug(j: int, i: int) -> void:
	var o: Dictionary = s.me[j]
	var m: Dictionary = s.me[i]
	s.tugs.append({"a": j, "b": i, "kind": o.kind, "t": 0, "pa": 0.0, "pb": 0.0, "x": _hook(o).x, "y": _hook(o).y, "way": 1 if o.x < m.x or o.x == m.x and o.place < m.place else -1})
	for k in [i, j]:
		s.me[k].st = "tug"
		s.me[k].t = 0
	play("gum")

func _landed(i: int) -> void:
	var m: Dictionary = s.me[i]
	var at := _hook(m)
	m.t = 0
	if s.t >= PLAY:
		if s.t > PLAY + RISE and Vector2(at.x - BIG.x, (at.y - BIG.y) * 1.4).length() < 135.0:
			m.st = "big"
			play("ring")
			return
		m.st = "miss"
		return
	for j in s.heroes.size():                               # one that is just coming up on another hook
		var o: Dictionary = s.me[j]
		if j != i and o.st == "up" and o.t < 58 and o.kind >= 0 and absf(_hook(o).x - at.x) < 34.0 and absf(_hook(o).y - at.y) < 26.0:
			_tug(j, i)
			return
	var who := -1
	var least := 1.0
	for q in s.fish.size():
		var f: Dictionary = s.fish[q]
		if f.gone or f.t < 16:
			continue
		var ring: float = KINDS[f.kind].ring
		var far := Vector2((at.x - f.x) / ring, (at.y - f.y) / (ring + 3.0)).length()
		if far < least and absf(m.ux) + absf(m.uy) < 1.25:  # a hook that flies does not go through a ring
			least = far
			who = q
		elif far < 2.2:
			f.poke = 16
	if who < 0:
		m.st = "miss"
		_sand(at, 4)
		play("sand")
		return
	var f: Dictionary = s.fish[who]
	f.gone = true
	f.t = 0
	m.kind = f.kind
	m.st = "up"
	m.x += (f.x - at.x) * 0.5
	m.ux *= 0.4
	m.uy *= 0.4
	_sand(Vector2(f.x, f.y), 7)
	play("ring")

## Two lines that touch are one knot. Both pull apart, and it opens.
func _tangles(hands: Array) -> void:
	if s.heroes.size() < 4 or s.t >= PLAY:
		return
	for i in 4:
		var m: Dictionary = s.me[i]
		if m.tangle > i:
			var o: Dictionary = s.me[m.tangle]
			var dx_a: int = int(hands[i] & Kit.RIGHT != 0) - int(hands[i] & Kit.LEFT != 0)
			var dx_b: int = int(hands[m.tangle] & Kit.RIGHT != 0) - int(hands[m.tangle] & Kit.LEFT != 0)
			m.stop += 1
			if dx_a * dx_b < 0:
				m.knot = m.get("knot", 0) + 1
			m.long = m.get("long", 0) + 1
			if m.get("knot", 0) > 16 or m.long > 100 or m.st == "tug" or o.st == "tug":
				m.knot = 0
				m.long = 0
				o.tangle = -1
				m.tangle = -1
				for k in [m, o]:
					k.loose = 280
					k.vx = 0.0
				play("twang")
			continue
		for j in i:
			var o: Dictionary = s.me[j]
			if m.tangle < 0 and o.tangle < 0 and m.loose == 0 and o.loose == 0 and m.st in ["", "carry"] and o.st in ["", "carry"] and s.t > 60:
				var speed := absf(m.vx - o.vx) + absf(m.vy - o.vy)
				if absf(_hook(m).x - _hook(o).x) < 11.0 and absf(_hook(m).y - _hook(o).y) < 9.0 and speed > 2.0:
					m.tangle = j
					o.tangle = i
					o.long = 0
					o.knot = 0
					play("knot")

## One fish, two hooks. Pull away from the other one; every new press helps too.
func _pulls(hands: Array) -> void:
	for t in s.tugs:
		t.t += 1
		var a: Dictionary = s.me[t.a]
		var b: Dictionary = s.me[t.b]
		for k in 2:
			var i: int = t.a if k == 0 else t.b
			var out: int = -t.way if k == 0 else t.way
			var dx: int = int(hands[i] & Kit.RIGHT != 0) - int(hands[i] & Kit.LEFT != 0)
			var fresh: int = hands[i] & ~int(s.me[i].old) & 0x170
			t["pa" if k == 0 else "pb"] += (0.5 if dx == out else 0.0) + (3.0 if fresh != 0 else 0.0)
		var wide := 14.0 + 62.0 * Kit.ease_io(Kit.span(t.t, 0, 74))
		var lead: float = clampf((t.pb - t.pa) * 0.5, -26.0, 26.0) * t.way
		a.x = lerpf(a.x, clampf(t.x - t.way * wide + lead, 160.0, 800.0), 0.2)
		b.x = lerpf(b.x, clampf(t.x + t.way * wide + lead, 160.0, 800.0), 0.2)
		a.y = lerpf(a.y, t.y, 0.2)
		b.y = lerpf(b.y, t.y, 0.2)
		if t.t == 84 or s.t == PLAY - 1:
			var first: bool = t.pa > t.pb or t.pa == t.pb and rand_int(0, 1) == 0
			var win: Dictionary = a if first else b
			var lose: Dictionary = b if first else a
			win.st = "up"
			win.t = 4
			win.kind = t.kind
			win.glad = 40
			lose.st = "miss"
			lose.t = 0
			lose.kind = -1
			lose.slap = 62
			t.t = 1000
			s.hold = 4
			var who: int = t.b if first else t.a
			_slapped(who)
			play("slap")
	s.tugs = s.tugs.filter(func(t): return t.t < 1000)

func _slapped(who: int) -> void:
	var h: Dictionary = s.heroes[who]
	s.bits.append({"x": h.x + 14.0 * h.dir, "y": h.y - 160.0, "vx": 0.0, "vy": -0.3, "t": 0, "c": 20})

# ---------------------------------------------------------------- the very large fish

func _finale(hands: Array) -> void:
	var u: int = s.t - PLAY
	if u == 0:
		play("rumble")
		for m in s.me:
			if m.kind >= 0:                                 # what hangs on a hook now falls off
				m.kind = -1
				m.st = ""
			m.tangle = -1
	if u < RISE:
		if u % 4 == 0:
			_sand(BIG + Vector2(rand_float(-120, 120), rand_float(-20, 20)), 3)
		return
	if u == RISE:
		play("big")
	if s.t < LAST:
		var k: Dictionary = s.shake
		k.t += 1
		if not k.on and k.t >= k.next:                      # it shakes
			k.on = true
			k.t = 0
			play("shake")
		elif k.on and k.t >= 46:
			k.on = false
			k.t = 0
			k.next = rand_int(46, 84)
		for i in s.heroes.size():
			var m: Dictionary = s.me[i]
			if m.st != "big":
				continue
			m.x = lerpf(m.x, BIG.x + (m.place - (s.heroes.size() - 1) * 0.5) * 44.0, 0.1)
			m.y = lerpf(m.y, BIG.y, 0.1)
			if hands[i] & 0x170 == 0:
				continue
			if k.on and k.t > 20:                           # held too long: the hook jumps out
				m.st = "miss"
				m.t = 0
				m.slap = 26
				m.ux = rand_float(3.0, 5.0) * (-1.0 if m.x < BIG.x else 1.0)
				_sand(_hook(m), 5)
				play("slip")
			else:
				m.pull += 1
				if m.pull % 9 == 0:
					m.points += 3
					if m.pull % 27 == 0:
						_pop(Vector2(m.x, 205.0), 9, i)
						play("creak")
		return
	if s.t == LAST:
		var most := 0
		for q in s.heroes.size():
			var i: int = (q + int(s.luck)) % s.heroes.size()
			if s.me[i].pull > most:
				most = s.me[i].pull
				s.ride = i
		if s.ride >= 0:
			s.me[s.ride].points += 20
			_pop(Vector2(s.heroes[s.ride].x, s.heroes[s.ride].y - 210.0), 20, s.ride)
		var top := -1
		for m in s.me:
			top = maxi(top, m.points)
		for i in s.me.size():
			s.me[i].st = ""
			if s.me[i].points == top:
				s.best.append(i)
		_sand(BIG, 30)
		play("fly")
	if s.t == LAST + 40:
		play("cheer")

# ---------------------------------------------------------------- the automatic players

func bot(p: int) -> int:
	return _think(p)

func _think(i: int) -> int:
	var m: Dictionary = s.me[i]
	var own: int = i * 97 + int(s.luck)
	var press: int = Kit.PUNCH if s.t % 2 == 0 else 0
	if s.t < 42 or m.slap > 0 or s.t >= LAST:
		return 0
	if s.t >= PLAY:
		if m.st == "big":
			if s.shake.on and s.shake.t > 5 + int(17.0 * Kit.noise(own + int(s.t / 90))):
				return 0
			if not s.shake.on and s.shake.t < 6 + int(12.0 * Kit.noise(own + int(s.t / 90) + 5)):
				return 0
			return Kit.PUNCH
		if m.st != "":
			return 0
		var out := _go(m, BIG + Vector2(26.0 * (m.place - 1.5), 6.0), 26.0)
		if out == 0 and s.t > PLAY + RISE + int(26.0 * Kit.noise(own + 6)):
			return press
		return out
	if m.st == "tug":
		for t in s.tugs:
			if t.a == i or t.b == i:
				var out: int = -t.way if t.a == i else t.way
				return (Kit.RIGHT if out > 0 else Kit.LEFT) | (Kit.PUNCH if s.t % (9 + int(7.0 * Kit.noise(own + 7))) == 0 else 0)
	if m.tangle >= 0:
		return Kit.RIGHT if m.x > s.me[m.tangle].x or m.x == s.me[m.tangle].x and m.place > s.me[m.tangle].place else Kit.LEFT
	var calm := 3.5 + 4.5 * Kit.noise(own + 1)
	if s.players == 1 and i == 1:
		calm = 6.0
	if m.st == "carry":
		var limit: float = KINDS[m.kind].slip
		if absf(m.ox) > limit * (0.72 + 0.34 * Kit.noise(own + int(s.t / 50))) and m.ox * (m.pail.x - m.x) < 0.0:
			return 0                                        # it swings too much: wait
		return _go(m, m.pail, 5.0)
	if m.st != "":
		return 0
	for j in s.heroes.size():                               # somebody passes with a big one
		var o: Dictionary = s.me[j]
		if j != i and o.st in ["carry", "up"] and o.t > 8 and o.kind in [0, 1, 2, 4] and m.wait == 0 and absf(o.x + o.ox - m.x - m.ox) < 60.0 and absf(o.y - m.y) < 40.0 and Kit.noise(own + int(s.t / 30)) < 0.75:
			return press
	var goal := Vector2(480, 390)
	var least := 1e9
	for f in s.fish:
		if f.gone or f.t < 0:
			continue
		var far: float = absf(f.x - m.x) + 1.6 * absf(f.y - m.y) + 0.55 * absf(f.x - m.pail.x) - [40.0, 110.0, 190.0 + 150.0 * (Kit.noise(own + 3) - 0.5), 15.0, 420.0][f.kind]
		far += 60.0 * Kit.noise(own + f.q * 7 + int(s.t / 240))
		for j in s.heroes.size():
			if j != i and Vector2(s.me[j].x - f.x, s.me[j].y - f.y).length() < 60.0 and s.me[j].st in ["", "down"]:
				far += 40.0 if Kit.noise(own + int(s.t / 150)) < 0.5 else -170.0     # some like best what another one wants
		if far < least:
			least = far
			goal = Vector2(f.x, f.y)
	goal += Vector2(6.0 * (Kit.noise(own + int(s.t / 70)) - 0.5), 0)
	var out := _go(m, goal, 5.0)
	var eager: bool = Kit.noise(own + int(s.t / 80) * 3) < 0.08 + 0.12 * Kit.noise(own + 4)      # he does not want to wait
	if out == 0 and (eager or absf(m.ox) + absf(m.oy) < calm and absf(m.ux) + absf(m.uy) < 0.9):
		return press
	return out

func _go(m: Dictionary, to: Vector2, near: float) -> int:
	var out := 0
	if absf(to.x - m.x - m.vx * 5.0) > near:
		out |= Kit.RIGHT if to.x > m.x + m.vx * 5.0 else Kit.LEFT
	if absf(to.y - m.y - m.vy * 5.0) > near:
		out |= Kit.DOWN if to.y > m.y + m.vy * 5.0 else Kit.UP
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	_stall(c)
	for i in s.heroes.size():
		if s.me[i].place >= 2 and not _rides(i):
			_friend(c, i)
	for i in s.heroes.size():
		if s.me[i].place >= 2:
			_pail(c, i)
	_basin(c)
	var up := _big_up()
	if up > 0.0 and s.t < LAST:
		_big_fish(c, BIG + Vector2(3.0 * sin(s.t * 1.7) if s.shake.on else 0.0, 0.0), up, 0.0)
	for row in 2:
		for f in s.fish:
			if f.gone or (0 if f.q < 6 or f.q == 12 else 1) != row or s.t >= PLAY + 40:
				continue
			var out := Kit.overshoot(Kit.span(f.t, 0, 16)) * (1.0 - Kit.ease_in(Kit.span(s.t, PLAY + 4, PLAY + 38)))
			_fish(c, Vector2(f.x, f.y), f.kind, out, 0.05 * sin(s.t * 0.05 + f.q) + 0.3 * sin(f.poke * 0.9) * f.poke / 16.0, f.dir)
	c.draw_colored_polygon(PackedVector2Array([Vector2(196, 438), Vector2(764, 438), Vector2(764, 446), Vector2(196, 446)]), Color("d9a45e"))
	_front(c)
	for i in s.heroes.size():
		if s.me[i].place < 2 and not _rides(i):
			_friend(c, i)
	for i in s.heroes.size():
		if s.me[i].place < 2:
			_pail(c, i)
	if s.t < LAST:
		for i in s.heroes.size():
			_line(c, i)
		for t in s.tugs:
			_gum(c, t)
	else:
		_flight(c)
	for b in s.bits:
		_bit(c, b)
	for p in s.pops:
		var rise := Kit.ease_out(Kit.span(p.t, 0, 22))
		Kit.text(c, "+%d" % p.n, Vector2(p.x, p.y - 18.0 * rise), 24 + int(p.n / 4.0), Color(Hero.CLOTH[p.who].lightened(0.4), 1.0 - Kit.span(p.t, 40, 56)))
	if s.t < 100:
		for i in s.heroes.size():
			var h: Dictionary = s.heroes[i]
			var tip := Vector2(h.x, h.y - 192.0 - 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[i])
	if s.t > LAST + 40:
		for i in s.best:
			if i != s.ride:
				Kit.burst(c, Vector2(s.heroes[i].x + 60.0 * s.heroes[i].dir, s.heroes[i].y - 190.0), (s.t + i * 5) % 28, 44.0, Hero.CLOTH[i].lightened(0.15), i)

func _rides(i: int) -> bool:
	return s.t >= LAST + 16 and i == s.ride

func _bit(c: CanvasItem, b: Dictionary) -> void:
	var at := Vector2(b.x, b.y)
	if b.c == 20:
		Kit.burst(c, at, b.t, 48.0, Color("fff3c4"), int(b.x))
	elif b.c >= 10:                                         # a fish that has slipped off
		c.draw_set_transform(at, b.t * 0.12, Vector2.ONE)
		_paper(c, b.c - 10, KINDS[b.c - 10].size * (1.0 - Kit.span(b.t, 24, 34) * 0.6), 1)
		c.draw_set_transform(Vector2.ZERO)
	else:
		c.draw_circle(at, 4.2 * (1.0 - b.t / 40.0), Color("c98f4a"))
		c.draw_circle(at, 2.8 * (1.0 - b.t / 40.0), Color("f6d596"))

func _stall(c: CanvasItem) -> void:
	for side in [170.0, 790.0]:                             # two posts and the striped roof
		c.draw_line(Vector2(side, 420), Vector2(side, 62), Kit.INK, 16.0)
		c.draw_line(Vector2(side, 420), Vector2(side, 62), Color("a8643a"), 10.0)
		c.draw_line(Vector2(side - 2, 420), Vector2(side - 2, 62), Color("c98050"), 3.0)
	for q in 14:
		var x := 130.0 + 50.0 * q
		var tone := Color("e8484f") if q % 2 == 0 else Color("fff4de")
		Kit.shape(c, PackedVector2Array([Vector2(x + 14.0 * (7 - q) / 7.0, 26), Vector2(x + 50.0 + 14.0 * (6 - q) / 7.0, 26), Vector2(x + 50, 66), Vector2(x + 44, 76), Vector2(x + 25, 82), Vector2(x + 6, 76), Vector2(x, 66)]), tone, 3.0)
	for q in 13:                                            # small flags and lamps between the posts
		var u := (q + 0.5) / 13.0
		var at := Vector2(lerpf(176.0, 784.0, u), 92.0 + 34.0 * sin(u * PI))
		if q > 0:
			var w := (q - 0.5) / 13.0
			c.draw_line(Vector2(lerpf(176.0, 784.0, w), 92.0 + 34.0 * sin(w * PI)), at, Kit.INK, 2.5)
		if q % 2 == 0:
			var tone: Color = [Color("ffd23f"), Color("35a7e8"), Color("58b947"), Color("e85fb0")][int(q / 2.0) % 4]
			var sway := 2.5 * sin(s.t * 0.06 + q)
			Kit.shape(c, PackedVector2Array([at + Vector2(-11, 0), at + Vector2(11, 0), at + Vector2(11 + sway, 26), at + Vector2(sway, 18), at + Vector2(-11 + sway, 26)]), tone, 2.6)
		else:
			var on := 0.6 + 0.4 * sin(s.t * 0.09 + q * 2.0)
			c.draw_circle(at + Vector2(0, 9), 15.0, Color(1.0, 0.85, 0.4, 0.28 * on))
			Kit.disc(c, at + Vector2(0, 9), 6.5, Color("ffe08a").lerp(Color.WHITE, on * 0.5), 2.4)

func _basin(c: CanvasItem) -> void:
	Kit.shadow(c, Vector2(480, 492), 620.0)
	Kit.shape(c, PackedVector2Array([Vector2(226, 326), Vector2(734, 326), Vector2(770, 446), Vector2(190, 446)]), Color("9b5c34"), 4.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(238, 336), Vector2(722, 336), Vector2(754, 440), Vector2(206, 440)]), Color("eec27c"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(238, 336), Vector2(722, 336), Vector2(726, 347), Vector2(234, 347)]), Color("c9975a"))
	for q in 46:                                            # the sand: small waves and grains
		var y := 352.0 + 80.0 * Kit.noise(q)
		var x := lerpf(234.0, 726.0, Kit.noise(q + 60))
		var tone := Color("dba964") if q % 3 != 0 else Color("fbe0a8")
		if q % 2 == 0:
			c.draw_arc(Vector2(x, y), 9.0 + 6.0 * Kit.noise(q + 9), PI * 1.15, PI * 1.85, 6, tone, 2.4)
		else:
			c.draw_circle(Vector2(x, y), 1.8, tone)
	if s.t >= PLAY and s.t < LAST + 60:                     # something is under it
		var up := Kit.span(s.t, PLAY, PLAY + RISE)
		var r := 1.0 + 0.05 * sin(s.t * 1.1)
		c.draw_set_transform(BIG, 0.0, Vector2(150.0 * up * r, 40.0 * up * r))
		c.draw_circle(Vector2.ZERO, 1.0, Color("d09a55"))
		c.draw_circle(Vector2(0, -0.12), 0.86, Color("f8d894"))
		c.draw_set_transform(Vector2.ZERO)

func _front(c: CanvasItem) -> void:
	Kit.shape(c, PackedVector2Array([Vector2(188, 444), Vector2(772, 444), Vector2(766, 492), Vector2(194, 492)]), Color("b9713f"), 4.0)
	c.draw_line(Vector2(192, 449), Vector2(768, 449), Color("dd9a5e"), 5.0)
	c.draw_line(Vector2(192, 469), Vector2(768, 469), Color("8a4e2a"), 3.0)
	for q in 9:                                             # a row of painted diamonds
		var at := Vector2(240.0 + 60.0 * q, 470)
		var tone: Color = [Color("ffd23f"), Color("e8484f"), Color("58b947")][q % 3]
		Kit.shape(c, PackedVector2Array([at + Vector2(-13, 0), at + Vector2(0, -12), at + Vector2(13, 0), at + Vector2(0, 12)]), tone, 2.6)

func _pail(c: CanvasItem, i: int) -> void:
	var m: Dictionary = s.me[i]
	var at: Vector2 = m.pail
	var hop := 5.0 * Kit.swell(m.glad / 30.0) if m.glad > 0 and m.kind < 0 else 0.0
	var n: int = mini(int(m.count), 6)
	if m.place < 2:
		Kit.shadow(c, at + Vector2(0, 2), 56.0)
	for q in n:                                             # tails look out of it
		var x := -13.0 + 26.0 * (q + 0.5) / n
		var tone: Color = [Color("4aa8f0"), Color("ffd23f"), Color("f0524c")][q % 3]
		Kit.shape(c, PackedVector2Array([at + Vector2(x, -38), at + Vector2(x - 8, -58 - 4 * (q % 2)), at + Vector2(x, -53), at + Vector2(x + 8, -58 - 4 * (q % 2))]), tone, 2.4)
	c.draw_arc(at + Vector2(0, -40 - hop), 21.0, PI, TAU, 14, Kit.INK, 3.0)
	Kit.shape(c, PackedVector2Array([at + Vector2(-22, -42 - hop), at + Vector2(22, -42 - hop), at + Vector2(16, 0), at + Vector2(-16, 0)]), Hero.CLOTH[i], 3.4)
	c.draw_line(at + Vector2(-20, -31 - hop * 0.7), at + Vector2(20, -31 - hop * 0.7), Hero.TRIM[i], 6.0)
	if s.me[i].st == "carry":                               # bring it here
		var tip := at + Vector2(0, -66.0 - 6.0 * absf(sin(s.t * 0.15)))
		Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-9, -13), tip + Vector2(9, -13)]), Hero.CLOTH[i], 2.6)

## A fish of folded paper: flat, a fold, a pattern, a button for an eye. Its mouth is at 0, the body hangs down.
func _paper(c: CanvasItem, kind: int, size: float, dir: int, long := 1.0) -> void:
	var k := size / 60.0
	if kind == 3:                                           # the old boot
		Kit.shape(c, PackedVector2Array([Vector2(-10, 4), Vector2(12, 4), Vector2(12, 24), Vector2(27 * dir if dir > 0 else 12, 30), Vector2(29 * dir if dir > 0 else 12, 42), Vector2(-12, 42)]), Color("8a5a3c"), 3.0)
		c.draw_line(Vector2(-13, 43), Vector2(29 if dir > 0 else 13, 43), Kit.INK, 5.0)
		for q in 3:
			c.draw_line(Vector2(2, 10 + 7 * q), Vector2(12, 8 + 7 * q), Color("f0e0c0"), 2.6)
		return
	var tone: Color = [Color("4aa8f0"), Color("ffd23f"), Color("f0524c"), Color.WHITE, Color("ffd21f").lerp(Color("fff3a0"), 0.35 + 0.35 * sin(s.t * 0.2))][kind]
	var dark := tone.darkened(0.2)
	var wide := 21.0 * k * (1.0 / sqrt(long))
	var h := size * long
	Kit.shape(c, PackedVector2Array([Vector2(-6 * k, 0), Vector2(6 * k, 0), Vector2(wide, h * 0.36), Vector2(7 * k, h * 0.76), Vector2(18 * k, h), Vector2(0, h * 0.92), Vector2(-18 * k, h), Vector2(-7 * k, h * 0.76), Vector2(-wide, h * 0.36)]), tone, 3.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, 2), Vector2(5 * k, 2), Vector2(wide - 2.0, h * 0.36), Vector2(6 * k, h * 0.74), Vector2(0, h * 0.86)]), dark)     # the fold
	for q in 3:
		var y := h * (0.36 + 0.13 * q)
		var w := wide * (0.8 - 0.2 * q)
		if kind == 0:
			c.draw_circle(Vector2(-w * 0.45, y + 3 * k), 2.8 * k, Color("e6f6ff"))
			c.draw_circle(Vector2(w * 0.45, y + 3 * k), 2.8 * k, Color("e6f6ff"))
		elif kind == 1:
			c.draw_line(Vector2(-w * 0.8, y), Vector2(w * 0.8, y), Color("f08a2c"), 3.6 * k)
		else:
			c.draw_polyline(PackedVector2Array([Vector2(-w * 0.8, y), Vector2(-w * 0.4, y + 5 * k), Vector2(0, y), Vector2(w * 0.4, y + 5 * k), Vector2(w * 0.8, y)]), Color("ffe08a") if kind == 2 else Color("e8781c"), 3.2 * k)
	var eye := Vector2(-7.0 * k * dir, h * 0.22)
	c.draw_circle(eye, 6.0 * k + 1.2, Kit.INK)
	c.draw_circle(eye, 5.0 * k, Color.WHITE)
	for q in [-1.0, 1.0]:
		c.draw_circle(eye + Vector2(1.6 * q * k, 0), 1.3 * k, Kit.INK)

## A fish in the sand: the mouth with the ring looks up.
func _fish(c: CanvasItem, at: Vector2, kind: int, out: float, turn: float, dir: int) -> void:
	if out < 0.05:
		return
	var size: float = KINDS[kind].size
	var ring: float = KINDS[kind].ring
	if kind == 4:                                           # it shines
		for q in 8:
			var a: float = TAU * q / 8.0 + s.t * 0.03
			var far: float = 48.0 + 5.0 * sin(s.t * 0.15 + q * PI)
			c.draw_line(at + Vector2(0, -30) + Vector2(cos(a), sin(a)) * (far - 10.0), at + Vector2(0, -30) + Vector2(cos(a), sin(a)) * far, Color("fff6b8"), 4.0)
	c.draw_set_transform(at + Vector2(0, 5), 0.0, Vector2(size * 0.42, 6.0))
	c.draw_circle(Vector2.ZERO, 1.0, Color("c48f4c"))
	c.draw_set_transform(at, turn, Vector2(1, out))
	c.draw_set_transform(at + Vector2(0, -size * 0.74 * out).rotated(turn), turn, Vector2(1, out))
	_paper(c, kind, size * 0.86, dir)
	c.draw_set_transform(at + Vector2(0, (-size * 0.74 - ring * 0.42) * out).rotated(turn), turn, Vector2(1.0, 0.5 * out))
	c.draw_arc(Vector2.ZERO, ring * 0.82, 0, TAU, 20, Kit.INK, 8.0)
	c.draw_arc(Vector2.ZERO, ring * 0.82, 0, TAU, 20, Color("fff2c0"), 4.0)
	c.draw_set_transform(at + Vector2(0, 5), 0.0, Vector2(size * 0.4, 6.0))
	c.draw_arc(Vector2.ZERO, 0.9, 0.0, PI, 10, Color("f8d894"), 0.5)
	c.draw_set_transform(Vector2.ZERO)

func _hands_of(i: int) -> Vector2:
	var h: Dictionary = s.heroes[i]
	return Vector2(h.x + 36.0 * h.dir, h.y - 104.0)

func _line(c: CanvasItem, i: int) -> void:
	var m: Dictionary = s.me[i]
	var tone: Color = Hero.CLOTH[i]
	var hand := _hands_of(i)
	var bend: float = 0.0
	if m.kind >= 0:
		bend = 5.0 + 7.0 * mini(int(m.kind), 3)
	if m.st in ["big", "tug"]:
		bend = 16.0 + (4.0 * sin(s.t * 0.9) if s.shake.on else 0.0)
	var tip := Vector2(m.x, m.y - HIGH + bend)
	var top := hand.lerp(tip, 0.55) + Vector2(0, -34.0 - bend)
	var rod := PackedVector2Array()
	for q in 11:
		var u := q / 10.0
		rod.append(hand.lerp(top, u).lerp(top.lerp(tip, u), u))
	var hook := _hook(m) - Vector2(0, _height(m))
	if m.st == "big":
		hook = Vector2(m.x, BIG.y - 168.0)
	var ground := _hook(m)
	if m.st in ["", "down", "carry"] and s.t < LAST:         # where it hangs, on the sand
		c.draw_set_transform(ground, 0.0, Vector2(1.0, 0.5))
		c.draw_arc(Vector2.ZERO, 10.0, 0, TAU, 16, Color(Kit.INK, 0.65), 5.0)
		c.draw_arc(Vector2.ZERO, 10.0, 0, TAU, 16, tone.lightened(0.25), 2.6)
		c.draw_set_transform(Vector2.ZERO)
		c.draw_line(ground + Vector2(-4, 0), ground + Vector2(4, 0), tone, 2.0)
	var line := PackedVector2Array()                        # the string: straight, a little late
	for q in 7:
		var u := q / 6.0
		line.append(tip.lerp(hook, u) + Vector2(-m.ux * 1.6 * sin(u * PI), 0))
	c.draw_polyline(line, Kit.INK, 3.6)
	c.draw_polyline(line, Color("fff8e6"), 1.6)
	for q in 10:
		c.draw_line(rod[q], rod[q + 1], Kit.INK, 11.0 - 0.6 * q)
	for q in 10:
		c.draw_line(rod[q], rod[q + 1], tone if q % 3 != 2 else Hero.TRIM[i], 6.5 - 0.45 * q)
	Kit.disc(c, tip, 4.5, Hero.TRIM[i], 2.4)
	if m.kind >= 0 and m.st in ["up", "carry"]:
		var a := clampf(-m.ox * 0.012 - m.ux * 0.05, -0.9, 0.9)
		c.draw_set_transform(hook + Vector2(0, 9), a, Vector2.ONE)
		c.draw_arc(Vector2(0, 2), 7.0, 0, TAU, 14, Kit.INK, 5.5)
		c.draw_arc(Vector2(0, 2), 7.0, 0, TAU, 14, Color("fff2c0"), 2.6)
		c.draw_set_transform(hook + Vector2(0, 17).rotated(a), a, Vector2.ONE)
		_paper(c, m.kind, KINDS[m.kind].size, 1)
		c.draw_set_transform(Vector2.ZERO)
		var worry: float = Vector2(m.ox, m.oy * 1.5).length() / KINDS[m.kind].slip
		if worry > 0.7 and s.t % 8 < 5:
			c.draw_arc(hook + Vector2(0, 10), 18.0, PI * 1.15, PI * 1.85, 8, Color("ff5a4a"), 4.0)
	c.draw_line(hook + Vector2(0, -4), hook + Vector2(0, 6), Kit.INK, 6.0)      # the hook
	c.draw_arc(hook + Vector2(-5, 6), 5.5, -0.1, PI, 9, Kit.INK, 6.0)
	c.draw_line(hook + Vector2(0, -4), hook + Vector2(0, 6), Color("dfe8ee"), 2.6)
	c.draw_arc(hook + Vector2(-5, 6), 5.5, -0.1, PI, 9, Color("dfe8ee"), 2.6)
	if m.tangle > i:                                        # the knot
		var o: Dictionary = s.me[m.tangle]
		var at := (hook + _hook(o) - Vector2(0, HANG)) * 0.5 + Vector2(sin(s.t * 0.8) * 2.0, -20)
		for q in 4:
			c.draw_arc(at, 6.0 + 3.0 * q, q * 1.3, q * 1.3 + 4.4, 12, Kit.INK, 4.6)
			c.draw_arc(at, 6.0 + 3.0 * q, q * 1.3, q * 1.3 + 4.4, 12, tone if q % 2 == 0 else Hero.CLOTH[m.tangle], 2.4)

func _gum(c: CanvasItem, t: Dictionary) -> void:
	var a: Dictionary = s.me[t.a]
	var b: Dictionary = s.me[t.b]
	var from := Vector2(a.x, a.y - 46.0)
	var to := Vector2(b.x, b.y - 46.0)
	var far := from.distance_to(to)
	var size: float = KINDS[t.kind].size
	c.draw_line(Vector2(a.x, a.y), from, Color(1, 1, 1, 0), 1.0)
	c.draw_set_transform(from, (to - from).angle() - PI * 0.5, Vector2.ONE)
	_paper(c, t.kind, size, 1, maxf(far / size, 0.4))
	c.draw_set_transform(Vector2.ZERO)
	for at in [from, to]:
		c.draw_arc(at, 7.0, 0, TAU, 14, Kit.INK, 5.5)
		c.draw_arc(at, 7.0, 0, TAU, 14, Color("fff2c0"), 2.6)
	for q in 3:                                             # it hurts to look at
		var x := lerpf(from.x, to.x, 0.3 + 0.2 * q)
		var y := from.y - 26.0 - 4.0 * sin(s.t * 0.7 + q)
		c.draw_line(Vector2(x, y), Vector2(x, y - 9), Kit.INK, 3.4)

func _big_up() -> float:
	return Kit.overshoot(Kit.span(s.t, PLAY + RISE - 26, PLAY + RISE + 14))

## The very large fish, half in the sand, with a ring like a wheel.
func _big_fish(c: CanvasItem, at: Vector2, up: float, turn: float, whole := false) -> void:
	var scale_y := minf(up, 1.12)
	var angry: bool = s.shake.on and s.t < LAST
	c.draw_set_transform(at, turn + (0.05 * sin(s.t * 1.5) if angry else 0.015 * sin(s.t * 0.08)), Vector2(1.0, scale_y))
	var tone := Color("f08a2c")
	var body := PackedVector2Array([Vector2(-26, -132), Vector2(26, -132), Vector2(74, -74), Vector2(86, -26), Vector2(66, 6), Vector2(-66, 6), Vector2(-86, -26), Vector2(-74, -74)])
	if whole:
		body = PackedVector2Array([Vector2(-26, -132), Vector2(26, -132), Vector2(74, -74), Vector2(84, -26), Vector2(26, 46), Vector2(70, 104), Vector2(0, 82), Vector2(-70, 104), Vector2(-26, 46), Vector2(-84, -26), Vector2(-74, -74)])
	for side in [-1.0, 1.0]:
		Kit.shape(c, PackedVector2Array([Vector2(74 * side, -60), Vector2(122 * side, -78 - 8 * sin(s.t * 0.2)), Vector2(112 * side, -30), Vector2(80 * side, -20)]), Color("e8484f"), 4.0)
	Kit.shape(c, body, tone, 5.0)
	var half := PackedVector2Array([Vector2(0, -128), Vector2(23, -128), Vector2(70, -73), Vector2(81, -26), Vector2(62, 3), Vector2(0, 3)])
	if whole:
		half = PackedVector2Array([Vector2(0, -128), Vector2(23, -128), Vector2(70, -73), Vector2(79, -26), Vector2(22, 46), Vector2(0, 78)])
	c.draw_colored_polygon(half, tone.darkened(0.12))
	for q in 3:
		var y := -56.0 + 19.0 * q
		for w in 4:
			var x := -48.0 + 32.0 * w + 8.0 * (q % 2)
			c.draw_arc(Vector2(x, y), 12.0, 0.2, PI - 0.2, 8, Color("ffd76a"), 4.5)
	for side in [-1.0, 1.0]:
		var eye := Vector2(30.0 * side, -84.0)
		Kit.disc(c, eye, 16.0, Color.WHITE, 4.0)
		if angry:                                           # it squeezes its eyes shut
			c.draw_line(eye + Vector2(-9, -5 * side), eye + Vector2(9, 5 * side), Kit.INK, 5.0)
			c.draw_line(eye + Vector2(-9, 5 * side), eye + Vector2(9, -5 * side), Kit.INK, 5.0)
		else:
			for q in 4:
				c.draw_circle(eye + Vector2(4.0 * (-1 if q % 2 == 0 else 1), 4.0 * (-1 if q < 2 else 1)), 2.4, Kit.INK)
	c.draw_arc(Vector2(0, -154), 30.0, 0, TAU, 30, Kit.INK, 15.0)
	c.draw_arc(Vector2(0, -154), 30.0, 0, TAU, 30, Color("ffd23f"), 8.0)
	c.draw_arc(Vector2(0, -154), 32.0, PI * 1.1, PI * 1.6, 10, Color("fff4b8"), 3.0)
	c.draw_circle(Vector2(0, -124), 9.0, Kit.INK)
	if angry:
		for side in [-1.0, 1.0]:
			for q in 3:
				var a := -0.5 + 0.35 * q
				c.draw_line(Vector2(side * 104.0, -100.0 + 26.0 * q), Vector2(side * 104.0, -100.0 + 26.0 * q) + Vector2(cos(a) * side, sin(a)) * 18.0, Color("ff5a4a"), 5.0)
	c.draw_set_transform(Vector2.ZERO)
	if not whole:                                           # sand around it
		c.draw_set_transform(at + Vector2(0, 4), 0.0, Vector2(1.0, 0.24))
		c.draw_arc(Vector2.ZERO, 88.0, -0.1, PI + 0.1, 24, Color("f8d894"), 46.0)
		c.draw_set_transform(Vector2.ZERO)

## It flies away over the street; somebody hangs on the line and waves.
func _flight(c: CanvasItem) -> void:
	var u := Kit.span(s.t, LAST, LAST + 150)
	var way := 1.0 if s.ride < 0 or s.heroes[s.ride].x < 480.0 else -1.0
	var at := BIG + Vector2(way * (620.0 * Kit.ease_in(Kit.span(u, 0.24, 1.0))), -150.0 * Kit.ease_out(Kit.span(u, 0.0, 0.3)) + 14.0 * sin(u * 16.0))
	if s.ride >= 0:
		var i: int = s.ride
		var h: Dictionary = s.heroes[i]
		var feet := at + Vector2(-way * 128.0, 190.0 + 16.0 * sin(u * 16.0 - 0.8))
		var on := Kit.ease_io(Kit.span(s.t, LAST + 16, LAST + 44))
		feet = Vector2(h.x, h.y).lerp(feet, on)
		if s.t >= LAST + 16:
			var swing := 0.35 * sin(u * 14.0) * on
			var up := Vector2(sin(swing), -cos(swing))
			var hand := feet + up * 196.0
			c.draw_line(hand, at + Vector2(0, -150), Kit.INK, 4.0)
			c.draw_line(hand, at + Vector2(0, -150), Color("fff8e6"), 1.8)
			var p := {"hip": Vector2(0, 84), "chest": Vector2(0, 130), "head": Vector2(5, 160), "hand_a": Vector2(-4, 196), "hand_b": Vector2(-44, 170 + 14 * sin(s.t * 0.4)), "foot_a": Vector2(18 + 14 * sin(s.t * 0.3), 6), "foot_b": Vector2(-14 - 14 * sin(s.t * 0.3), 8)}
			_man(c, feet, int(way), p, "glad", i, swing)
	_big_fish(c, at, 1.0, way * (0.2 + 0.9 * Kit.span(u, 0.0, 0.35)) + 0.14 * sin(u * 30.0), true)

func _friend(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var p := {"hip": Vector2(0, 84), "chest": Vector2(3, 131), "head": Vector2(8, 162), "hand_a": Vector2(38, 104), "hand_b": Vector2(24, 92), "foot_a": Vector2(17, 6), "foot_b": Vector2(-17, 6)}
	var mood := "look"
	p.chest.y += sin(s.t * 0.09 + i) * 1.5
	p.head.y += sin(s.t * 0.09 + i) * 2.0
	if m.st in ["tug", "big"]:                              # he leans back
		p.hip += Vector2(-8, -4)
		p.chest += Vector2(-18, -6)
		p.head += Vector2(-24, -8)
		p.hand_a.x -= 4
		mood = "pull"
	elif m.slap > 0:
		var w: float = Kit.swell((62 - m.slap) / 62.0)
		p.head += Vector2(-16 * w, 2 * sin(m.slap * 0.8))
		p.chest.x -= 8 * w
		mood = "ooh"
	elif m.glad > 0:
		mood = "glad"
	elif m.kind == 3:
		mood = "sad"
	elif m.kind >= 0 and Vector2(m.ox, m.oy).length() > KINDS[m.kind].slip * 0.7:
		mood = "ooh"
	if s.t >= LAST:
		var u: float = s.t * 0.16 + i * 1.3
		if i in s.best:
			mood = "glad"
			p.hand_a = Vector2(26, 200 + 8 * sin(u))
			p.hand_b = Vector2(-22, 196 - 8 * sin(u))
			h = h.duplicate()
			h.y -= 14.0 * absf(sin(u))
		else:                                               # they wave after it
			mood = "look"
			p.hand_a = Vector2(26 + 14 * sin(u), 196)
			p.hand_b = Vector2(-20, 84)
	if m.place < 2:
		Kit.shadow(c, Vector2(s.heroes[i].x, s.heroes[i].y), 78.0)
	_man(c, Vector2(h.x, h.y), h.dir, p, mood, i, 0.0)

func _man(c: CanvasItem, at: Vector2, dir: int, p: Dictionary, mood: String, i: int, turn: float) -> void:
	var cloth: Color = Hero.CLOTH[i]
	var trim: Color = Hero.TRIM[i]
	var skin := Color("d9a074")
	var dark := cloth.darkened(0.35)
	var v := {}
	for key in p:
		v[key] = Vector2(p[key].x, -p[key].y)
	c.draw_set_transform(at, turn, Vector2(dir, 1))
	var root_b: Vector2 = v.chest + Vector2(-9, 3)
	var elbow_b := Kit.joint(root_b, v.hand_b, 35, 35, -1)
	Kit.limb(c, root_b, elbow_b, 9, 8, skin.darkened(0.18))
	Kit.limb(c, elbow_b, v.hand_b, 8, 7, skin.darkened(0.18))
	Kit.disc(c, v.hand_b, 10, trim.darkened(0.2))
	for f in 2:
		var hip: Vector2 = v.hip + (Vector2(-7, 0) if f == 0 else Vector2(6, 0))
		var foot: Vector2 = v.foot_b if f == 0 else v.foot_a
		var tone := dark.darkened(0.2) if f == 0 else dark
		var knee := Kit.joint(hip, foot, 43, 43, 1)
		Kit.limb(c, hip, knee, 14, 11, tone)
		Kit.limb(c, knee, foot, 11, 8, tone)
		Kit.limb(c, foot, foot + Vector2(13, 1), 8, 6, trim.darkened(0.25) if f == 0 else trim)
	Kit.limb(c, v.hip, v.chest, 16, 21, cloth)
	var along: Vector2 = (v.chest - v.hip).normalized().orthogonal() * 15.0
	c.draw_line(v.hip - along, v.hip + along, trim, 6)
	var wave := sin(s.t * 0.17) * 6
	for q in 2:
		var tail := PackedVector2Array([v.head + Vector2(-15, -5), v.head + Vector2(-29, 1 + q * 7 - wave * 0.4), v.head + Vector2(-43, 7 + q * 9 - wave)])
		c.draw_polyline(tail, Kit.INK, 8)
		c.draw_polyline(tail, trim, 4)
	Kit.limb(c, v.chest + (v.head - v.chest) * 0.4, v.head, 7, 7, skin)
	Kit.disc(c, v.head, 17, skin)
	c.draw_line(v.head + Vector2(-17, -5), v.head + Vector2(17, -7), trim, 7)
	for q in 2:
		var e: Vector2 = v.head + Vector2(3.0 + 10.0 * q, 1.0)
		if mood == "glad":
			c.draw_arc(e + Vector2(0, 2), 4.2, PI, TAU, 8, Kit.INK, 2.8)
			continue
		if mood == "pull":
			c.draw_line(e + Vector2(-4, -3 + 4 * q), e + Vector2(4, 1 - 4 * q), Kit.INK, 3.0)
			continue
		var r := 5.6 if mood == "ooh" else 4.0
		c.draw_circle(e, r + 1.6, Kit.INK)
		c.draw_circle(e, r, Color.WHITE)
		c.draw_circle(e + Vector2(1.6, 1.2 if mood == "sad" else 0.0), 1.9, Kit.INK)
	var mouth: Vector2 = v.head + Vector2(9.0, 9.0)
	if mood == "glad":
		c.draw_arc(mouth + Vector2(-1, -3), 5.0, 0.2, PI - 0.2, 8, Kit.INK, 2.6)
	elif mood == "sad":
		c.draw_arc(mouth + Vector2(-1, 3), 4.0, PI, TAU, 8, Kit.INK, 2.4)
	elif mood == "ooh":
		c.draw_circle(mouth, 3.6, Kit.INK)
	elif mood == "pull":
		c.draw_line(mouth + Vector2(-5, 0), mouth + Vector2(4, 0), Kit.INK, 4.0)
	else:                                                   # the tip of the tongue: he concentrates
		c.draw_line(mouth + Vector2(-4, 0), mouth + Vector2(3, -1), Kit.INK, 2.4)
		c.draw_circle(mouth + Vector2(3, 1), 2.4, Color("e8707a"))
	var root_a: Vector2 = v.chest + Vector2(7, 3)
	var elbow_a := Kit.joint(root_a, v.hand_a, 35, 35, -1)
	Kit.limb(c, root_a, elbow_a, 10, 9, skin)
	Kit.limb(c, elbow_a, v.hand_a, 9, 8, skin)
	Kit.disc(c, v.hand_a, 11, trim)
	c.draw_set_transform(Vector2.ZERO)

func make_sounds() -> Dictionary:
	return {
		"down": Synth.tone(620, 300, 0.2, 0.14),
		"sand": Synth.hiss(0.12, 0.25, 0.4),
		"ring": Synth.mix([Synth.tone(1568, 1568, 0.22, 0.2, "triangle"), Synth.tone(2349, 2349, 0.16, 0.1, "triangle")]),
		"slip": Synth.mix([Synth.tone(700, 200, 0.22, 0.25), Synth.hiss(0.08, 0.15, 0.4)]),
		"bucket_0": Synth.mix([Synth.tone(180, 90, 0.08, 0.4), Synth.tone(659, 659, 0.12, 0.22, "square")]),
		"bucket_1": Synth.mix([Synth.tone(170, 85, 0.09, 0.45), Synth.after(Synth.tone(659, 659, 0.08, 0.22, "square"), Synth.tone(880, 880, 0.14, 0.22, "square"), 0.08)]),
		"bucket_2": Synth.mix([Synth.tone(150, 70, 0.12, 0.5), Synth.after(Synth.tone(659, 659, 0.08, 0.22, "square"), Synth.after(Synth.tone(880, 880, 0.08, 0.22, "square"), Synth.tone(1319, 1319, 0.3, 0.22, "square"), 0.08), 0.08)]),
		"bucket_4": Synth.after(Synth.tone(784, 784, 0.08, 0.24, "square"), Synth.after(Synth.tone(988, 988, 0.08, 0.24, "square"), Synth.tone(1568, 1568, 0.45, 0.24, "square"), 0.08), 0.08),
		"golden": Synth.after(Synth.tone(1319, 1319, 0.09, 0.2, "triangle"), Synth.after(Synth.tone(1568, 1568, 0.09, 0.2, "triangle"), Synth.tone(2093, 2093, 0.3, 0.2, "triangle"), 0.09), 0.09),
		"boot": Synth.mix([Synth.tone(120, 60, 0.2, 0.5), Synth.after(Synth.tone(300, 280, 0.16, 0.2, "saw"), Synth.tone(220, 160, 0.35, 0.2, "saw"), 0.18)]),
		"clack": Synth.mix([Synth.tone(900, 500, 0.05, 0.35, "triangle"), Synth.hiss(0.03, 0.3, 0.2)]),
		"knot": Synth.after(Synth.tone(400, 600, 0.06, 0.2, "triangle"), Synth.tone(500, 350, 0.1, 0.2, "triangle"), 0.06),
		"twang": Synth.tone(240, 700, 0.18, 0.25, "triangle"),
		"gum": Synth.tone(140, 620, 1.3, 0.2, "saw", 0.05),
		"slap": Synth.mix([Synth.hiss(0.09, 0.7, 0.1), Synth.tone(320, 110, 0.12, 0.5)]),
		"rumble": Synth.mix([Synth.hiss(1.3, 0.3, 0.85), Synth.tone(48, 70, 1.3, 0.5)]),
		"big": Synth.mix([Synth.tone(110, 220, 0.6, 0.35, "saw", 0.04), Synth.tone(165, 330, 0.6, 0.25, "square", 0.04)]),
		"shake": Synth.tone(230, 170, 0.7, 0.3, "saw", 0.09),
		"creak": Synth.tone(330, 390, 0.1, 0.12, "saw"),
		"fly": Synth.mix([Synth.hiss(0.7, 0.35, 0.5), Synth.tone(160, 900, 0.8, 0.3)]),
		"cheer": Synth.after(Synth.mix([Synth.tone(523, 523, 0.2, 0.24, "square"), Synth.tone(659, 659, 0.2, 0.2, "square")]), Synth.mix([Synth.tone(784, 784, 0.8, 0.24, "square"), Synth.tone(1047, 1047, 0.8, 0.18, "square"), Synth.hiss(0.8, 0.12, 0.4)]), 0.2),
	}
