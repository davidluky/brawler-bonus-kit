extends "res://kit/piece.gd"
## THE BOOK FAIR by the river. Books in towers as high as a man, and one reader who notices nothing.
## 0.0 s   four towers stand in a row, the reader sits in the middle with his open book.
## 0.8 s   the first tower creaks, drops one book and begins to lean. Its foot goes first, the top comes later, like a whip.
##         While it leans only a little a blow would throw it over to the other side: wait. When the golden arc opens beside it,
##         push it back: a punch if it leans, a kick low down if its foot slips out. Hit: 3 ticks of stillness, dust from the
##         pages, the tower swings back, too far, less far, and stands. Three in a row: the readers throw their hats.
##         Too late: the books slide off each other, open and flutter, and the next tower gets a push from them.
##         Hold guard under a flying book: it lands on the arm, one on top of the other. Without guard: on the head.
## 8 s     two more towers pile up by themselves. The wind turns pages and pushes two at once, to different sides.
## 17 s    the first tower shakes long and hard, everybody sees it: then it falls, and the wave runs along the street.
##         Run in front of it. Whoever pushes back in time stops it, and all the towers behind him stay. A breath, and then
##         the tower at the other end begins to shake: it comes back.
## 24 s    the wind picks up every book and builds one single tower out of them, up to the edge of the sky. It leans over the
##         fighter. And leans. He holds it with everything he has. It stops. Silence.
## 29 s    the reader closes his book, looks up, and throws it on top. Hats.
const ROW := 384.0                 # the towers stand on this line
const PLACES: Array[float] = [118.0, 252.0, 386.0, 574.0, 708.0, 842.0]
const BOOKS := 15
const THICK := 11.5
const STEP2 := 470
const STEP3 := 1010                # the great shaking begins
const WAVE := 1090
const BUILD := 1420
const LEAN := 1490
const STILL := 1690
const CLOSE := 1735
const TOP := 1790
const END := 1890
const TALL := 31                   # books in the last tower
const LAST := Vector2(700, 432)
const EARLY := 0.42                # before this part of the lean a blow throws it over
const TIME: Array[float] = [132.0, 122.0, 58.0]
const COLS: Array[Color] = [Color("d8423a"), Color("2f7fc2"), Color("e9a52c"), Color("3c9a63"), Color("7d54b0"), Color("e06a9c"), Color("26857f"), Color("b5532a")]
const PAPER := Color("fbf0d8")
const GOLD := Color("ffcf3f")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Book fair", "city": "porto_alegre", "seconds": 31}

func start() -> void:
	s.towers = []
	for k in 6:
		s.towers.append(_tower(k, k > 0 and k < 5))
	s.books = []           # everything that flies or lies about
	s.next = 46
	s.gust = 700
	s.wind = -999
	s.row = 0
	s.hats = -999
	s.page = -999          # the reader turns a page
	s.arm = [0, 0]         # books on the arm
	s.arm_c = [0, 0]
	s.wave = -1            # the tower that the wave has reached
	s.stopped = false
	s.way = 1              # the wave runs to the right, and then back to the left
	s.rest_t = 0
	s.back = 0.0           # how far the last tower has been pushed back
	s.pushes = [0, 0]
	s.last_push = [-99, -99]
	s.phase = 0
	s.hold = 0
	s.shake = 0
	s.pops = []
	s.dust = []
	s.lazy = [rand_int(0, 14), rand_int(0, 14)]
	for i in s.players:
		s.heroes[i].x = 320.0 if i == 0 else 640.0
		s.heroes[i].y = 408.0

func _tower(k: int, up: bool) -> Dictionary:
	return {"k": k, "x": PLACES[k], "st": "ok" if up else "none", "t": 0, "d": 1, "u": 0.0, "slip": false, "a": 0.0, "v": 0.0, "foot": 0.0, "fv": 0.0,
		"old": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0], "seed": rand_int(0, 9999), "hit": 0}

func _stage() -> int:
	return 0 if s.t < STEP2 else 1 if s.t < STEP3 else 2

# ---------------------------------------------------------------- one tick

func tick(inputs: Array) -> void:
	for list in [s.pops, s.dust]:
		for p in list:
			p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	s.dust = s.dust.filter(func(p): return p.t < 26)
	s.shake = maxi(int(s.shake) - 1, 0)
	if s.hold > 0:
		s.hold -= 1
		return
	for i in s.players:
		_hero(i, inputs[i])
	if s.t < BUILD:
		_plan()
		_blows()
		_both()
	_sway()
	_fly()
	_finale()

func _hero(i: int, input: int) -> void:
	var h: Dictionary = s.heroes[i]
	if s.t >= BUILD:
		if h.st == "cheer":
			h.t += 1
			return
		var to := LAST.x - 104.0 - 62.0 * i
		if s.t < LEAN:
			input = 0
			if absf(float(h.x) - to) > 4.0:
				input = Kit.RIGHT if h.x < to else Kit.LEFT
			elif h.st in ["idle", "walk"]:
				h.dir = 1
			h.y = move_toward(float(h.y), LAST.y + 8.0 + 10.0 * i, 2.0)
			# nobody walks 600 px in a second: whoever is far away hurries
			h.x = move_toward(float(h.x), to, 3.5 if absf(float(h.x) - to) > 200.0 else 0.0)
		else:
			input &= Kit.PUNCH | Kit.KICK | Kit.GUARD if s.t < STILL else 0
	Hero.step(h, input)
	if s.t < BUILD:
		h.y = clampf(float(h.y), 402.0, 470.0)      # in front of the row

func _plan() -> void:
	var t: int = s.t
	var k := _stage()
	for w in s.towers:
		# before each step the people pile up again what is missing
		if w.st in ["none", "down"] and (t == STEP2 - 40 or t == STEP3 - 100):
			var seed: int = w.seed
			for key in _tower(w.k, true):
				w[key] = {"st": "grow", "x": PLACES[w.k], "k": w.k, "d": 1, "slip": false, "old": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0], "seed": seed}.get(key, 0.0)
			w.t = 0
			w.hit = 0
			play("pile")
	if k < 2:
		if t >= s.next and t < STEP3 - 150:
			_start_lean()
			if k == 1:                       # the wind: two at once, to different sides
				s.wind = t
				play("wind")
				_start_lean()
			s.next = t + (rand_int(96, 122) if k == 0 else rand_int(150, 176))
		if k == 1 and t >= s.gust and t < STEP3 - 60:      # a book out of the wind, for somebody's head
			s.gust = t + rand_int(120, 170)
			var i := rand_int(0, int(s.players) - 1)
			var h: Dictionary = s.heroes[i]
			var d := 1 if h.x < 480.0 else -1
			_book(float(h.x) + d * 330.0, float(h.y), 250.0, -d * 4.9, 1.6, true, i)
			play("flutter")
		return
	# the wave
	if s.phase == 0:
		s.phase = 1
		play("quake")
	if s.phase == 1 and t % 14 == 0:
		s.shake = 4
		play("creak")
	if s.phase == 1 and t >= WAVE:
		s.phase = 2
		_wave_from(-1)
	if s.phase == 2 and s.stopped and s.way == 1:      # it is not over: the far end shakes, and it comes back
		s.rest_t += 1
		if s.rest_t == 34:
			play("quake")
		if s.rest_t > 34 and t % 14 == 0:
			s.shake = 4
			play("creak")
		if s.rest_t > 90 and t < BUILD - 110:
			s.way = -1
			s.stopped = false
			s.wave = -1
			_wave_from(-1)

func _rank(k: int) -> int:                   # how far from the beginning of the wave
	return k if s.way > 0 else 5 - k

func _wave_from(k: int) -> void:
	for q in range(k + 1, 6):
		var w: Dictionary = s.towers[_rank(q)]
		if w.st in ["ok", "lean", "solid"]:
			if q > k + 2 and k >= 0:      # a gap that no book can jump
				break
			if w.st == "solid":
				s.stopped = true
				play("yes")
				return
			w.st = "lean"
			w.d = s.way
			w.slip = false
			w.u = 0.0
			s.wave = q
			play("creak")
			return
	s.stopped = true

func _start_lean() -> void:
	var calm: Array = s.towers.filter(func(w): return w.st == "ok" and absf(float(w.a)) < 0.03)
	if s.players == 1:                       # alone one can only be in one half of the street
		var x: float = s.heroes[0].x
		var near: Array = calm.filter(func(w): return absf(float(w.x) - x) < 330.0)
		if not near.is_empty():
			calm = near
	if calm.is_empty():
		return
	var w: Dictionary = calm[rand_int(0, calm.size() - 1)]
	var leaning: Array = s.towers.filter(func(o): return o.st == "lean")
	w.st = "lean"
	w.u = 0.0 if leaning.is_empty() else -0.35      # the second one a little later: one main thing at a time
	w.d = 1 if rand_int(0, 1) == 1 else -1
	if not leaning.is_empty():
		w.d = -int(leaning[0].d)
	w.slip = _stage() == 1 and rand_int(0, 2) == 0 or _stage() == 0 and s.t > 260 and rand_int(0, 1) == 0
	play("creak")
	_book(float(w.x) + int(w.d) * 12.0, ROW + 20.0, BOOKS * THICK, int(w.d) * rand_float(1.6, 2.6), 3.6, false, -1)

func _side(w: Dictionary) -> int:            # where one must stand
	return w.d

func _blows() -> void:
	var hits := []
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		for w in s.towers:
			if not w.st in ["ok", "lean"]:
				continue
			var how := Hero.touches(h, h, float(w.x), ROW + 14.0, 22.0, 0.0, BOOKS * THICK)
			if how != "":
				hits.append([i, w.k, how])
				break
	for one in hits:
		_strike(one[0], s.towers[one[1]], one[2])

func _strike(i: int, w: Dictionary, how: String) -> void:
	var h: Dictionary = s.heroes[i]
	var into: int = h.dir                    # the way the blow pushes
	s.hold = 3
	s.shake = 3
	w.hit = 6
	s.dust.append({"x": w.x, "y": ROW - (120.0 if how != "kick" else 40.0), "t": 0, "n": w.seed})
	play("thud")
	if w.st == "ok":
		if absf(float(w.a)) < 0.05:          # it stood well: now it does not
			w.st = "lean"
			w.d = into
			w.slip = false
			w.u = 0.3
			play("creak")
		return
	var right: bool = into == -_side(w) and (how == "kick") == bool(w.slip)
	if into == -_side(w) and w.u < EARLY:    # too early: over to the other side
		w.d = -int(w.d)
		w.slip = false
		w.u = 0.34
		play("oops")
		return
	if right:
		w.st = "ok"
		w.v = -int(w.d) * 0.036
		if w.slip:
			w.v = 0.0
		w.fv = -int(w.d) * 3.4
		s.row += 1
		var points := 100
		if s.wave >= 0:
			s.stopped = true
			points = 250
			s.hold = 6
			s.shake = 10
			play("yes")
			s.hats = s.t
		elif s.row % 3 == 0:
			points = 250
			s.hats = s.t
			play("cheer")
		else:
			play("good")
		s.score[i] += points
		s.pops.append({"x": w.x, "y": ROW - 190.0, "t": 0, "n": points})
	elif into == int(w.d):                   # with the lean instead of against it
		w.u = 1.0
	else:                                    # a punch does not help a foot that slips, but it gives time
		w.u = maxf(float(w.u) - 0.2, EARLY)

## Two friends, one on each side, both holding: this tower will never fall again.
func _both() -> void:
	if s.players < 2:
		return
	var a: Dictionary = s.heroes[0]
	var b: Dictionary = s.heroes[1]
	if a.st != "guard" or b.st != "guard" or a.t < 8 or b.t < 8:
		return
	for w in s.towers:
		var da: float = float(w.x) - float(a.x)
		var db: float = float(w.x) - float(b.x)
		if w.st in ["ok", "lean"] and da * db < 0.0 and absf(da) < 84.0 and absf(db) < 84.0 and da * int(a.dir) > 0.0 and db * int(b.dir) > 0.0:
			w.st = "solid"
			w.v = 0.0
			s.score[0] += 150
			s.score[1] += 150
			s.hold = 4
			play("yes")
			s.pops.append({"x": w.x, "y": ROW - 190.0, "t": 0, "n": 150})

func _sway() -> void:
	for w in s.towers:
		w.hit = maxi(int(w.hit) - 1, 0)
		match w.st:
			"grow":
				w.t += 1
				if int(w.t) % 4 == 0:        # the books come from the ground
					for b in s.books:
						if b.rest:
							s.books.erase(b)
							break
				if w.t >= 70:
					w.st = "ok"
			"lean":
				w.u += 1.0 / TIME[_stage()]
				var u := clampf(float(w.u), 0.0, 1.0)
				var goal := 0.5 * (0.3 * u + 0.7 * u * u) + 0.012 * sin(s.t * 0.4) * u
				if w.slip:
					w.foot = lerpf(float(w.foot), int(w.d) * 40.0 * u, 0.3)
					goal *= -0.4
				w.a = lerpf(float(w.a), int(w.d) * goal, 0.3)
				w.v = 0.0
				if int(w.t) != s.t / 22 and u > 0.1:
					w.t = s.t / 22
					play("crick")
				if w.u >= 1.0:
					_fall(w)
			"ok", "solid":                   # a spring: it swings back too far, then less, then stands
				w.v += -float(w.a) * 0.03 - float(w.v) * 0.085
				w.a += w.v
				w.fv += -float(w.foot) * 0.1 - float(w.fv) * 0.4
				w.foot += w.fv
		var old: Array = w.old               # the books above do what the foot did some ticks ago
		old.push_front(w.a)
		old.pop_back()
	if s.phase == 1 and s.towers[0].st == "ok":      # the sign of the wave
		s.towers[0].a = 0.05 * sin(s.t * 0.7) * Kit.span(s.t, STEP3, WAVE)
	if s.way == 1 and s.rest_t > 34 and s.towers[5].st == "ok":
		s.towers[5].a = 0.05 * sin(s.t * 0.7) * Kit.span(s.rest_t, 34, 90)

func _fall(w: Dictionary) -> void:
	var d: int = w.d if not w.slip else -int(w.d)
	w.st = "down"
	s.row = 0
	s.page = s.t
	s.shake = 9
	play("crash")
	for k in BOOKS:
		var z := (k + 0.5) * THICK
		_book(float(w.x) + float(w.foot) * exp(-k * 0.3) + sin(float(w.a)) * z, ROW + rand_float(-6.0, 34.0), z * cos(float(w.a)),
			d * (0.6 + k * 0.34) + rand_float(-0.9, 0.9), rand_float(0.0, 1.6) + k * 0.06, false, -1)
	for i in s.players:                      # whoever stands under it
		var h: Dictionary = s.heroes[i]
		var far: float = (float(h.x) - float(w.x)) * d
		if far > 0.0 and far < 130.0 and h.y < ROW + 50.0:
			if Hero.hurt(h, 0, w.x) == "hit":
				_drop_arm(i)
	if s.phase == 2:
		_wave_from(_rank(w.k))
		return
	for o in s.towers:                       # the next one gets a push
		if o.st == "ok" and int(o.k) == int(w.k) + d and absf(float(o.x) - float(w.x)) < 150.0:
			o.st = "lean"
			o.d = d
			o.slip = false
			o.u = 0.12
			play("creak")

func _book(x: float, y: float, z: float, vx: float, vz: float, wild: bool, to: int) -> void:
	s.books.append({"x": x, "y": y, "z": z, "vx": vx, "vz": vz, "a": rand_float(-0.4, 0.4), "va": rand_float(-0.16, 0.16), "c": rand_int(0, 63), "t": 0,
		"wild": wild, "to": to, "rest": false, "open": rand_int(0, 2) == 0})

func _fly() -> void:
	for b in s.books:
		if b.rest:
			continue
		b.t += 1
		var flat := 0.13 if b.wild else 0.3
		b.vz -= flat
		if b.vz < -2.2 and (b.open or b.wild):      # open covers brake like wings
			b.vz = lerpf(float(b.vz), -2.2 + 1.3 * sin(b.t * 0.35), 0.25)
		b.x += b.vx
		b.z += b.vz
		b.a += b.va
		if b.x < 14.0 or b.x > 946.0:
			b.x = clampf(float(b.x), 14.0, 946.0)
			b.vx *= -0.4
		if b.z <= 3.0:
			b.z = 3.0
			if absf(float(b.vz)) > 2.4:
				b.vz = -float(b.vz) * 0.28
				b.vx *= 0.5
				b.va *= 0.4
			else:
				b.rest = true
				b.a = 0.0
			continue
		if s.t >= BUILD:
			continue
		for i in s.players:
			var h: Dictionary = s.heroes[i]
			if absf(float(b.x) - float(h.x) - int(h.dir) * 16.0) > 40.0 or absf(float(b.y) - float(h.y)) > 40.0 or b.t < 12:
				continue
			if h.st == "guard" and b.z < 170.0 and b.z > 90.0 and b.vz < 0.0:
				b.to = 9                      # caught
				s.arm[i] = mini(int(s.arm[i]) + 1, 9)
				s.arm_c[i] = int(s.arm_c[i]) * 8 % 32768 + int(b.c) % 8
				s.score[i] += 40
				s.pops.append({"x": h.x, "y": float(h.y) - 200.0, "t": 0, "n": 40})
				play("catch")
				break
			if b.wild and b.z < 178.0 and b.z > 120.0 and h.st != "guard":
				if Hero.hurt(h, 0, float(b.x), false) == "hit":
					_drop_arm(i)
					b.wild = false
					b.vx *= -0.3
					b.vz = 3.0
					s.hold = 3
					play("bonk")
				break
	s.books = s.books.filter(func(b): return b.to != 9)
	if s.books.size() > 110:
		s.books = s.books.slice(s.books.size() - 110)

func _drop_arm(i: int) -> void:
	for k in int(s.arm[i]):
		_book(s.heroes[i].x, s.heroes[i].y, 130.0 + 8 * k, rand_float(-2.5, 2.5), rand_float(1.0, 4.0), false, -1)
	s.arm[i] = 0

func _finale() -> void:
	if s.t < BUILD:
		return
	if s.phase < 5:
		s.phase = 5
		s.hats = -999
		play("wind")
		play("pile")
		for w in s.towers:                   # every tower that stands
			if w.st in ["ok", "solid", "lean"]:
				w.st = "solid"
				s.pops.append({"x": w.x, "y": ROW - 190.0, "t": 0, "n": 200})
				for i in s.players:
					s.score[i] += 200
		for i in s.players:
			_drop_arm(i)
			s.heroes[i].z = 0.0
			if s.heroes[i].st != "walk":
				s.heroes[i].st = "idle"
	if s.t >= LEAN and s.t < STILL:
		if s.phase == 5:
			s.phase = 6
			play("groan")
		if s.t % 26 == 0:
			play("creak")
		s.back = maxf(float(s.back) - 0.004, 0.0)
		for i in s.players:
			var h: Dictionary = s.heroes[i]
			var b := Hero.blow(h)
			if not b.is_empty() and h.get("last_swing", -1) != h.swing:
				h["last_swing"] = h.swing
				s.back = minf(float(s.back) + 0.07, 0.3)
				s.shake = 6
				s.hold = 2
				play("thud")
				s.dust.append({"x": LAST.x - 60.0, "y": LAST.y - 110.0, "t": 0, "n": s.t})
				if s.pushes[i] < 8 and s.t - int(s.last_push[i]) > 18:      # blows one on top of the other do not count
					s.pushes[i] += 1
					s.score[i] += 30
				s.last_push[i] = s.t
	if s.phase == 6 and s.t >= STILL:
		s.phase = 7
		s.shake = 0
	if s.phase == 7 and s.t >= CLOSE:
		s.phase = 8
		play("shut")
	if s.phase == 8 and s.t >= TOP:
		s.phase = 9
		play("tock")
		play("cheer")
		s.hats = s.t
		for h in s.heroes:
			Hero.cheer(h)

func finished() -> bool:
	return s.t >= END

# ---------------------------------------------------------------- the simple player

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	if s.t >= BUILD:
		return Kit.PUNCH if s.t % 24 == 3 + p * 7 else 0
	var best := {}
	var worth := 9999.0
	for w in s.towers:
		if w.st != "lean":
			continue
		if s.players > 1 and s.wave < 0 and (w.x < 480.0) != (p == 0):
			continue
		var far := absf(float(w.x) + int(w.d) * 82.0 - float(h.x)) - 120.0 * float(w.u)
		if far < worth:
			worth = far
			best = w
	if s.phase in [1, 2]:                    # in front of the wave: go on to the one where there is still time
		best = {}
		var turned: bool = s.stopped and s.way == 1 and s.rest_t > 34
		for q in 6:
			var w: Dictionary = s.towers[5 - q if turned or s.way < 0 else q]
			if w.st in ["ok", "lean"] and q >= maxi(int(s.wave) if not turned else 0, 0) and q >= 2 + p % 2:
				var front: float = float(w.x) + (-84.0 if turned or s.way < 0 else 84.0)
				var ticks := absf(front - float(h.x)) / 3.5
				var left := (q - maxi(int(s.wave) if not turned else 0, 0)) * TIME[2] + (TIME[2] * (1.0 - float(w.u)) if w.st == "lean" else TIME[2] * 0.6)
				if s.phase == 1:
					left += WAVE - int(s.t)
				if ticks < left:
					best = w
					break
	if best.is_empty() or s.stopped and (s.way < 0 or s.rest_t <= 34):
		for b in s.books:                     # nothing leans: catch what flies
			if not b.rest and b.z > 90.0 and absf(float(b.x) - float(h.x)) < 90.0 and b.t % 200 > int(s.lazy[p]):
				return Kit.GUARD
		var to := 480.0 if s.players == 1 else 320.0 if p == 0 else 640.0
		if absf(float(h.x) - to) > 20.0:
			return Kit.RIGHT if h.x < to else Kit.LEFT
		return 0
	var d: int = best.d if best.st == "lean" else -1 if s.way < 0 or s.rest_t > 34 else 1
	var gap: float = (float(h.x) - float(best.x)) * d      # how far in front of it
	var out := 0
	if gap > 110.0:
		out |= Kit.LEFT if d > 0 else Kit.RIGHT
	elif gap < 56.0 or gap < 84.0 and h.dir == d:
		out |= Kit.RIGHT if d > 0 else Kit.LEFT
	if h.y > 412.0:
		out |= Kit.UP
	if out != 0:
		return out
	if h.dir != -d:
		return Kit.RIGHT if d < 0 else Kit.LEFT
	if h.st != "idle" or best.st != "lean":
		return 0
	var need := (11.0 if best.slip else 6.0) / TIME[_stage()]
	if float(best.u) + need > EARLY + 0.03 + 0.012 * ((int(best.seed) + int(s.t) / 60 + int(s.lazy[p])) % 13) - 0.03 * ((int(best.seed) + int(s.next)) % 4 / 2):
		return Kit.KICK if best.slip else Kit.PUNCH
	return 0

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	_people(c)
	for b in s.books:                         # what lies on the ground behind the row
		if b.rest and b.y < ROW + 6.0:
			_draw_book(c, b)
	_reader(c)
	for w in s.towers:
		_draw_tower(c, w)
	var order := []
	for b in s.books:
		if not (b.rest and b.y < ROW + 6.0):
			order.append([b.y if b.rest else float(b.y) + 6.0, 0, b])
	for i in s.players:
		order.append([s.heroes[i].y, 1, i])
	if s.t >= BUILD:
		order.append([LAST.y, 2, 0])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for one in order:
		match one[1]:
			0: _draw_book(c, one[2])
			1: _fighter(c, one[2])
			2: _last(c)
	var gale: float = s.t - s.wind
	if s.t >= BUILD and s.t < LEAN + 20:
		gale = s.t - BUILD
	if gale >= 0.0 and gale < 90.0:           # loose pages in the wind
		for k in 16:
			var u := (gale - k * 2.0) / 60.0
			if u < 0.0 or u > 1.0:
				continue
			var at := Vector2(-40 + 1040 * u, 120 + 230 * Kit.noise(k + 4) + 26 * sin(u * 9 + k))
			c.draw_set_transform(at, 0.7 * sin(u * 14 + k * 2), Vector2(1.0, 0.35 + 0.65 * absf(sin(u * 11 + k))))
			c.draw_rect(Rect2(-11, -8, 22, 16), Color(0.25, 0.18, 0.2))
			c.draw_rect(Rect2(-9.5, -6.5, 19, 13), PAPER)
			for q in 3:
				c.draw_line(Vector2(-6, -3 + 3 * q), Vector2(6, -3 + 3 * q), Color("b9ac94"), 1)
			c.draw_set_transform(Vector2.ZERO)
	for p in s.dust:
		for k in 6:
			var u := Kit.ease_out(float(p.t) / 26.0)
			var a := TAU * Kit.noise(int(p.n) + k)
			c.draw_circle(Vector2(p.x, p.y) + Vector2(cos(a), sin(a) * 0.7) * (12 + 34 * u), 5 + 8 * u, Color(0.95, 0.9, 0.78, 0.6 * (1.0 - u)))
	for p in s.pops:
		if p.n > 60:
			Kit.burst(c, Vector2(p.x, p.y), p.t, 38.0, GOLD, int(p.x))
		var up := Kit.ease_out(Kit.span(p.t, 0, 14))
		Kit.text(c, str(p.n), Vector2(p.x, float(p.y) + 8 - 30 * up), maxi(1, int((22 if p.n < 200 else 34) * (1.0 - Kit.ease_in(Kit.span(p.t, 38, 50))))), Color.WHITE if p.n < 200 else GOLD)

## One book seen from its back, lying flat: cover, back with bands, the edge of the pages.
func _spine(c: CanvasItem, at: Vector2, turn: float, n: int, white: bool, size := 1.0) -> void:
	var w := (31.0 + 9.0 * Kit.noise(n)) * size
	var h := THICK * size
	var col: Color = COLS[n % COLS.size()] if not white else Color(1.6, 1.6, 1.6)
	c.draw_set_transform(at, turn, Vector2.ONE)
	c.draw_rect(Rect2(-w - 2, -h - 1, w * 2 + 4, h + 2), Kit.INK)
	c.draw_rect(Rect2(-w, -h + 1, w * 2, h - 2), col)
	c.draw_rect(Rect2(-w, -h + 1, w * 2, 2.6), col.lightened(0.3))
	if n % 3 == 0:                            # this one shows its pages
		c.draw_rect(Rect2(-w + 2, -h + 3.4, w * 2 - 7, h - 6.4), PAPER)
		c.draw_line(Vector2(-w + 4, -h * 0.5), Vector2(w - 8, -h * 0.5), Color("cdbf9f"), 1)
	else:
		for q in [-0.62, 0.62]:
			c.draw_line(Vector2(w * q, -h + 2), Vector2(w * q, -2), GOLD if n % 2 == 0 else PAPER, 3)
	c.draw_set_transform(Vector2.ZERO)

func _draw_tower(c: CanvasItem, w: Dictionary) -> void:
	if w.st in ["none", "down"]:
		return
	var old: Array = w.old
	Kit.shadow(c, Vector2(float(w.x) + float(w.foot) * 0.6, ROW + 1), 96, 0)
	var many := BOOKS
	if w.st == "grow":
		many = mini(BOOKS, int(w.t) / 4)
	var at := Vector2(w.x, ROW)
	for k in many:
		var q: float = k * 0.7
		var a: float = lerpf(old[int(q)], old[mini(int(q) + 1, 11)], q - int(q)) * (0.55 + 0.045 * k * 2.0)
		var off: float = (Kit.noise(int(w.seed) + k * 3) - 0.5) * 9.0
		var foot: float = float(w.foot) * exp(-k * 0.45)
		var spot := at + Vector2(off + foot, 0)
		if w.st == "grow" and k == many - 1:
			spot.y -= 60.0 * (1.0 - Kit.ease_in(float(int(w.t) % 4 + 1) / 4.0))
		_spine(c, spot, a, int(w.seed) + k * 7, w.hit > 3)
		at += Vector2(sin(a), -cos(a)) * THICK
	if w.st == "solid":                       # tied with a ribbon: this one stays
		c.draw_line(Vector2(w.x, ROW - 2), at, Kit.INK, 10)
		c.draw_line(Vector2(w.x, ROW - 2), at, Color("e2353c"), 6)
		for q in [-1.0, 1.0]:
			Kit.limb(c, at, at + Vector2(q * 17, -12), 3, 7, Color("e2353c"), 2.5)
	if w.st == "lean" and s.t < BUILD:
		var u: float = w.u
		var d: int = w.d
		var ripe := u >= EARLY
		var spot := Vector2(float(w.x) + d * 52.0, ROW - (24.0 if w.slip else 120.0))
		var tone := GOLD if ripe else Color(1, 1, 1, 0.55)
		var r := 25.0 + (4.0 * sin(s.t * 0.5) if ripe else 0.0)
		var from := -1.0 if d > 0 else PI - 1.0
		if u > 0.0:                           # a thin white arc fills while it is too early, then it turns gold: now
			c.draw_arc(spot - Vector2(d * 12, 0), r, from, from + 2.0, 12, Kit.INK, 10 if ripe else 6)
			c.draw_arc(spot - Vector2(d * 12, 0), r, from, from + 2.0 * (1.0 if ripe else u / EARLY), 12, tone, 6 if ripe else 3)
		if ripe:
			for q in 3:
				var a := (-0.6 + 0.6 * q) if d > 0 else PI + 0.6 - 0.6 * q
				c.draw_line(spot - Vector2(d * 12, 0) + Vector2(cos(a), sin(a)) * (r + 9), spot - Vector2(d * 12, 0) + Vector2(cos(a), sin(a)) * (r + 20), GOLD, 4)

## A cover with a simple picture: star, fish, hat, sun, leaf, boat.
func _cover(c: CanvasItem, base: Transform2D, n: int) -> void:
	c.draw_set_transform_matrix(base)
	c.draw_rect(Rect2(-17, -22, 34, 44), Kit.INK)
	var col: Color = COLS[n % COLS.size()]
	c.draw_rect(Rect2(-15, -20, 30, 40), col)
	c.draw_rect(Rect2(-15, -20, 5, 40), col.darkened(0.3))
	c.draw_rect(Rect2(-7, -13, 19, 24), col.lightened(0.55))
	match n / 8 % 6:
		0:
			var pts := PackedVector2Array()
			for k in 10:
				var a := -PI * 0.5 + PI * k / 5.0
				pts.append(Vector2(2.5, -1) + Vector2(cos(a), sin(a)) * (8.0 if k % 2 == 0 else 3.6))
			c.draw_colored_polygon(pts, Color("a32638"))
		1:
			c.draw_colored_polygon(PackedVector2Array([Vector2(-5, -1), Vector2(1, -6), Vector2(6, -1), Vector2(11, -6), Vector2(11, 4), Vector2(6, -1), Vector2(1, 4)]), Color("1f5f8c"))
		2:
			c.draw_rect(Rect2(-5, 2, 15, 3), Color("3a2a3a"))
			c.draw_rect(Rect2(-1, -7, 7, 9), Color("3a2a3a"))
		3:
			c.draw_circle(Vector2(2.5, -1), 5, Color("e07a1c"))
			for k in 8:
				c.draw_line(Vector2(2.5, -1) + Vector2(cos(k * 0.785), sin(k * 0.785)) * 6.5, Vector2(2.5, -1) + Vector2(cos(k * 0.785), sin(k * 0.785)) * 9, Color("e07a1c"), 1.6)
		4:
			c.draw_colored_polygon(PackedVector2Array([Vector2(2, -9), Vector2(8, -1), Vector2(2, 8), Vector2(-4, -1)]), Color("2f7a3c"))
			c.draw_line(Vector2(2, -7), Vector2(2, 10), Color("1d4a26"), 1.4)
		5:
			c.draw_colored_polygon(PackedVector2Array([Vector2(-5, 3), Vector2(10, 3), Vector2(6, 8), Vector2(-1, 8)]), Color("7a3a22"))
			c.draw_colored_polygon(PackedVector2Array([Vector2(3, -9), Vector2(3, 2), Vector2(10, 2)]), Color("c2453a"))

## Open like a bird: two covers and the pages between them; flap 0 is flat.
func _open_book(c: CanvasItem, base: Transform2D, n: int, flap: float) -> void:
	c.draw_set_transform_matrix(base)
	var up := -16.0 * flap
	var col: Color = COLS[n % COLS.size()]
	for q in [-1.0, 1.0]:
		c.draw_colored_polygon(PackedVector2Array([Vector2(0, 2), Vector2(q * 27, up + 2), Vector2(q * 27, up + 9), Vector2(0, 9)]), Kit.INK)
		c.draw_colored_polygon(PackedVector2Array([Vector2(0, 3), Vector2(q * 25, up + 3), Vector2(q * 25, up + 7), Vector2(0, 7)]), col)
		c.draw_colored_polygon(PackedVector2Array([Vector2(0, -3), Vector2(q * 11, up * 0.4 - 7), Vector2(q * 24, up - 2), Vector2(q * 24, up + 3), Vector2(0, 4)]), PAPER)
		c.draw_polyline(PackedVector2Array([Vector2(0, -3), Vector2(q * 11, up * 0.4 - 7), Vector2(q * 24, up - 2)]), Kit.INK, 2)
		c.draw_line(Vector2(q * 6, up * 0.2 - 2), Vector2(q * 20, up * 0.8 - 1), Color("9a9a9a"), 1.4)

func _draw_book(c: CanvasItem, b: Dictionary) -> void:
	var n: int = b.c
	var foot := Vector2(b.x, b.y)
	if s.t >= BUILD:                          # up into the wind and onto the last tower
		var k := n % 24
		var u := Kit.ease_io(Kit.span(s.t, BUILD + k, BUILD + 30 + k))
		if u >= 1.0:
			return
		var to := Vector2(LAST.x, LAST.y - THICK * TALL * 0.8 * float(k) / 24.0)
		var at := foot.lerp(to, u) + Vector2(60 * sin(u * 7 + n), -120 * sin(u * PI))
		_open_book(c, Transform2D(u * 5.0 + n, at), n, sin(s.t * 0.8 + n))
		c.draw_set_transform(Vector2.ZERO)
		return
	if not b.rest:
		Kit.shadow(c, foot, 34, b.z)
	var at := foot - Vector2(0, b.z)
	if b.rest:
		if b.open:
			_open_book(c, Transform2D(0.0, Vector2(1, 0.8), 0.0, at - Vector2(0, 6)), n, 0.12)
		else:
			_spine(c, at + Vector2(0, 2), 0.0, n, false, 0.95)
	elif b.open or b.wild:
		if b.wild:
			c.draw_arc(at, 33, 0, TAU, 20, Color(GOLD, 0.8), 3)
		_open_book(c, Transform2D(float(b.a) * 0.6, at), n, 0.5 + 0.9 * sin(b.t * 0.55))
	else:
		_cover(c, Transform2D(b.a, Vector2(0.35 + 0.65 * absf(cos(b.t * 0.13 + n)), 1.0), 0.0, at), n)
	c.draw_set_transform(Vector2.ZERO)

func _fighter(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var foot := Vector2(h.x, float(h.y) - float(h.z))
	if s.phase in [6, 7, 8] and h.st in ["idle", "walk", "guard"]:      # both hands against the last tower
		_hold_up(c, i, Vector2(h.x, h.y))
		return
	Hero.draw(c, h, s.t)
	var n: int = s.arm[i]
	if n > 0 and h.st in ["idle", "walk", "guard", "jump"]:
		var d: int = h.dir
		var code: int = s.arm_c[i]
		var hand := foot + Vector2(d * 34, -124 if h.st != "guard" else -140)
		for k in n:
			_spine(c, hand + Vector2(d * 4 + 2.4 * k * sin(s.t * 0.1 + i), -k * 7.0), 0.02 * sin(s.t * 0.1) * k, code / int(pow(8, k % 4)) % 8 + 8 * k + 1, false, 0.62)
		Kit.disc(c, hand + Vector2(d * 2, 5), 11, Hero.TRIM[i])

func _giant_lean() -> float:
	var t: float = s.t
	var go := Kit.ease_io(Kit.span(t, LEAN, STILL - 30))
	var back: float = s.back
	if t >= STILL:
		back *= 1.0 - Kit.ease_io(Kit.span(t, STILL + 40, TOP - 6))
	var a := -0.3 * go + back * 0.55 * go
	if t < STILL:
		a += 0.01 * sin(t * 0.5) * go
	a *= 1.0 - Kit.ease_io(Kit.span(t, STILL + 40, TOP - 6))        # slowly it stands up again
	return a - 0.05 * Kit.swell(Kit.span(t, TOP, TOP + 16)) * 0.4

func _top() -> Vector2:
	var a := _giant_lean()
	var at := LAST
	for k in TALL:
		var b := a * (0.35 + 1.3 * k / TALL)
		at += Vector2(sin(b), -cos(b)) * THICK
	return at

func _last(c: CanvasItem) -> void:
	var a := _giant_lean()
	var at := LAST
	var up := int(TALL * Kit.span(s.t, BUILD + 12, LEAN - 8))
	Kit.shadow(c, LAST + Vector2(0, 2), 150, 0)
	var jolt: float = sin(s.t * 2.3) * float(s.shake) * 0.3
	for k in up:
		var late := a * (0.35 + 1.3 * k / TALL) + 0.004 * sin(s.t * 0.3 - k * 0.4) * Kit.span(s.t, LEAN, LEAN + 40) * (1.0 if s.t < STILL else 0.0)
		_spine(c, at + Vector2((Kit.noise(k * 3 + 50) - 0.5) * 12.0 + jolt * k / TALL, 0), late, k * 5 + 3, false, 1.25 - 0.35 * k / TALL)
		at += Vector2(sin(late), -cos(late)) * THICK
	if s.t >= CLOSE + 18:                      # the book of the reader
		var u := Kit.span(s.t, CLOSE + 18, TOP)
		var from := Vector2(496, ROW - 90)
		var to := at
		if u < 1.0:
			var fly := from.lerp(to, u) + Vector2(0, -120.0 * 4.0 * u * (1.0 - u) * 0.5)
			_cover(c, Transform2D(u * TAU * 1.5, fly), 24 + 2)
			c.draw_set_transform(Vector2.ZERO)
		else:
			_spine(c, at, a, 2, false, 1.0)
			Kit.burst(c, at + Vector2(0, -8), s.t - TOP, 50, GOLD, 3)

func _hold_up(c: CanvasItem, i: int, foot: Vector2) -> void:
	Kit.shadow(c, foot, 90, 0)
	var strain := Kit.span(s.t, LEAN + 40, STILL - 40) * (1.0 - Kit.ease_io(Kit.span(s.t, STILL + 40, TOP)))
	var shiver := Vector2(sin(s.t * 1.7), cos(s.t * 2.1)) * 1.6 * strain if s.t < STILL else Vector2.ZERO
	var cloth: Color = Hero.CLOTH[i]
	var skin := Color("d9a074")
	var hip := foot + Vector2(-16 - 14 * strain, -76 + 8 * strain) + shiver
	var chest := foot + Vector2(6 - 4 * strain, -120 + 12 * strain) + shiver
	var head := chest + Vector2(-2 - 6 * strain, -30 + 4 * strain)
	var reach := 52.0 if i == 0 else 96.0
	for q in 2:
		var to := foot + Vector2(-46 + 58 * q - 12 * strain * (1 - q), -6)
		var knee := Kit.joint(hip, to, 43, 43, 1)
		Kit.limb(c, hip, knee, 15, 12, cloth.darkened(0.35 + 0.15 * (1 - q)))
		Kit.limb(c, knee, to, 12, 8, cloth.darkened(0.35 + 0.15 * (1 - q)))
		Kit.limb(c, to, to + Vector2(14, 0), 8, 6, Hero.TRIM[i])
	Kit.limb(c, hip, chest, 16, 21, cloth)
	c.draw_line(hip + Vector2(-13, -8), hip + Vector2(15, -2), Hero.TRIM[i], 6)
	Kit.disc(c, head, 17, skin)
	c.draw_line(head + Vector2(-17, -5), head + Vector2(17, -7), Hero.TRIM[i], 7)
	c.draw_line(head + Vector2(4, 1), head + Vector2(12, 3 - 2 * strain), Kit.INK, 2.5)
	c.draw_line(head + Vector2(5, 9), head + Vector2(13, 8), Color.WHITE, 3.5)
	for q in 2:
		var hand := foot + Vector2(reach, -112 - 34 * q + 8 * strain) + shiver * 0.4
		if i == 1:                             # the second one pushes his friend
			hand = foot + Vector2(40, -96 - 20 * q)
		var elbow := Kit.joint(chest, hand, 35, 35, 1)
		Kit.limb(c, chest, elbow, 10, 9, skin)
		Kit.limb(c, elbow, hand, 9, 8, skin)
		Kit.disc(c, hand, 11, Hero.TRIM[i])
	if s.t < STILL:
		for k in 3:
			var u := fposmod(s.t * 0.05 + k * 0.33, 1.0)
			c.draw_circle(head + Vector2(-14 - 26 * u, -12 - 14 * Kit.swell(u) + 10 * u + k * 6), 4 - 2 * u, Color(0.6, 0.87, 1.0, strain))

# ---------------------------------------------------------------- the people

func _people(c: CanvasItem) -> void:
	for k in 5:
		var x: float = [56.0, 186.0, 322.0, 640.0, 906.0][k]
		var t: float = s.t - s.hats - k * 3
		var joy := t >= 0.0 and t < 70.0
		var hop := absf(sin(t * 0.22)) * 10.0 if joy else 0.0
		_reader_standing(c, Vector2(x, 350), k, hop, t if joy else -1.0)

func _reader_standing(c: CanvasItem, foot: Vector2, n: int, hop: float, joy: float) -> void:
	Kit.shadow(c, foot, 46, hop)
	c.draw_set_transform(foot - Vector2(0, hop), 0.0, Vector2(0.72 if n % 2 == 0 else -0.72, 0.72))
	var skin: Color = [Color("c98a5c"), Color("e8bd94"), Color("7a4a30"), Color("e0ab7c"), Color("a86a42")][n]
	var coat: Color = [Color("8c3f4a"), Color("3c5c8c"), Color("c98a2c"), Color("4a7a58"), Color("6a4a86")][n]
	for q in [-1.0, 1.0]:
		Kit.limb(c, Vector2(q * 8, -72), Vector2(q * 9, -6), 10, 7, Color("3b3548"), 2.5)
		Kit.limb(c, Vector2(q * 9, -5), Vector2(q * 9 + 9, -4), 6, 5, Color("2a2028"), 2.5)
	Kit.limb(c, Vector2(0, -74), Vector2(1, -120), 20, 20, coat, 2.5)
	c.draw_line(Vector2(-12, -132), Vector2(14, -132), coat.lightened(0.4), 8)      # a scarf: evenings by the river are cool
	var head := Vector2(4, -156)
	Kit.disc(c, head + Vector2(-4, -3), 19, [Color("2a1c18"), Color("c98a3c"), Color("1d1416"), Color("8c8880"), Color("4a2a1c")][n], 2.5)
	Kit.disc(c, head, 16, skin, 2)
	c.draw_circle(head + Vector2(8, -2), 2.2, Kit.INK)
	c.draw_circle(head + Vector2(-2, -2), 2.2, Kit.INK)
	if joy < 0.0:
		c.draw_line(head + Vector2(0, 7), head + Vector2(8, 7), Kit.INK, 2)
	else:
		c.draw_circle(head + Vector2(4, 7), 4, Color("6a1420"))
	var up := Kit.swell(Kit.span(joy, 0, 62)) if joy >= 0.0 else 0.0
	var hat := head + Vector2(0, -15 - 110 * up)
	var hand := Vector2(38, -106).lerp(Vector2(22, -196), minf(up * 2.0, 1.0))
	var elbow := Kit.joint(Vector2(8, -124), hand, 26 + 14 * minf(up, 1.0), 26 + 14 * minf(up, 1.0), -1 if joy < 0.0 else 1)
	Kit.limb(c, Vector2(8, -124), elbow, 8, 7, coat.darkened(0.15), 2.5)
	Kit.limb(c, elbow, hand, 7, 6, skin, 2.5)
	if joy < 0.0:                              # they read, too
		c.draw_rect(Rect2(28, -132, 11, 28), Kit.INK)
		c.draw_rect(Rect2(30, -130, 7, 24), COLS[(n * 3) % 8])
	if n != 1:
		c.draw_line(hat + Vector2(-20, 0), hat + Vector2(22, 0), Kit.INK, 8)
		c.draw_line(hat + Vector2(-18, 0), hat + Vector2(20, 0), Color("5a4632") if n % 2 == 0 else Color("c9b88c"), 4)
		Kit.box(c, Rect2(hat + Vector2(-11, -13), Vector2(23, 12)), Color("5a4632") if n % 2 == 0 else Color("c9b88c"), 2.5)
	c.draw_set_transform(Vector2.ZERO)

## The one in the middle. Glasses, moustache, slippers. He notices nothing at all.
func _reader(c: CanvasItem) -> void:
	var o := Vector2(480, ROW - 6)
	var t: float = s.t
	var shut := Kit.ease_io(Kit.span(t, CLOSE, CLOSE + 6))
	var throw := Kit.span(t, CLOSE + 8, CLOSE + 22)
	Kit.shadow(c, o + Vector2(0, 3), 110, 0)
	Kit.box(c, Rect2(o + Vector2(-34, -44), Vector2(68, 9)), Color("a5703f"), 3)
	for q in [-26.0, 26.0]:
		Kit.limb(c, o + Vector2(q, -34), o + Vector2(q * 1.15, -2), 4, 4, Color("7a4c2c"), 2.5)
	var skin := Color("e8bd94")
	var wool := Color("5f7a4a")
	for q in [-1.0, 1.0]:                      # legs crossed, one slipper swings
		var knee := o + Vector2(16 + 5 * q, -50 - 5 * q)
		var foot := o + Vector2(16 - 12 * q, -8 - 10 * maxf(q, 0) + (3 * sin(t * 0.09) if q > 0 else 0.0))
		Kit.limb(c, o + Vector2(-4, -50), knee, 12, 11, Color("5a4a6a"), 2.5)
		Kit.limb(c, knee, foot, 11, 8, Color("5a4a6a"), 2.5)
		Kit.limb(c, foot, foot + Vector2(13, 2), 7, 6, Color("b5423a"), 2.5)
	Kit.limb(c, o + Vector2(-4, -54), o + Vector2(-2, -94), 19, 18, wool, 2.5)
	for k in 3:
		c.draw_line(o + Vector2(-20, -60 - 12 * k), o + Vector2(16, -60 - 12 * k), wool.darkened(0.2), 2)
	var look := Kit.ease_io(Kit.span(t, CLOSE + 2, CLOSE + 10))
	var head := o + Vector2(3, -125 + 1.0 * sin(t * 0.05)) + Vector2(4, -4) * look
	Kit.disc(c, head, 18, skin, 2.5)
	c.draw_arc(head + Vector2(-3, -3), 17, PI * 0.8, PI * 1.5, 10, Color("cfcac0"), 8)       # a wreath of grey hair
	c.draw_line(head + Vector2(-3, 7), head + Vector2(13, 7), Color("cfcac0"), 7)             # and the moustache
	for q in [-1.0, 1.0]:
		var eye := head + Vector2(5 + 7 * q, -2 - 3 * look)
		c.draw_circle(eye, 6.5, Kit.INK)
		c.draw_circle(eye, 5, Color(0.86, 0.95, 1.0))
		c.draw_circle(eye + Vector2(1.4 + look, 2.4 - 4.4 * look), 1.9, Kit.INK)
		if look < 0.5:                         # half asleep over his page
			c.draw_arc(eye, 2.9, PI, TAU, 8, skin.darkened(0.12), 5)
			c.draw_line(eye + Vector2(-5, 0), eye + Vector2(5, 0), Kit.INK, 1.6)
	var book := o + Vector2(24, -86)
	var hand := o + Vector2(12, -78)
	if throw > 0.0:
		hand = hand.lerp(o + Vector2(28, -150), Kit.overshoot(throw))
	Kit.limb(c, o + Vector2(-6, -92), o + Vector2(-2, -70), 8, 7, wool.darkened(0.15), 2.5)
	Kit.limb(c, o + Vector2(-2, -70), hand, 7, 6, wool.darkened(0.15), 2.5)
	Kit.disc(c, hand, 7, skin, 2.5)
	if t < CLOSE + 18:
		if shut < 0.5:
			_open_book(c, Transform2D(-0.12, Vector2(1.0, 1.0), 0.0, book), 26, 0.3 + shut)
			var turn := Kit.span(t - s.page, 16, 40)          # he turns the page
			if turn > 0.0 and turn < 1.0:
				var a := PI * turn
				c.draw_colored_polygon(PackedVector2Array([Vector2(0, -4), Vector2(cos(a) * 23, -4 - sin(a) * 22), Vector2(cos(a) * 23, 2 - sin(a) * 22), Vector2(0, 3)]), Color.WHITE)
				c.draw_polyline(PackedVector2Array([Vector2(0, -4), Vector2(cos(a) * 23, -4 - sin(a) * 22), Vector2(cos(a) * 23, 2 - sin(a) * 22)]), Kit.INK, 2)
		else:
			_cover(c, Transform2D(0.2, hand + Vector2(4, -16)), 26)
		c.draw_set_transform(Vector2.ZERO)

func make_sounds() -> Dictionary:
	var rustle := Synth.hiss(0.05, 0.35, 0.1)
	for k in 9:
		rustle = Synth.after(rustle, Synth.hiss(0.05 + 0.01 * (k % 3), 0.3, 0.1 + 0.05 * (k % 4)), 0.05 * k)
	var crash := Synth.mix([Synth.tone(120, 45, 0.3, 0.6), rustle])
	for k in 8:
		crash = Synth.after(crash, Synth.mix([Synth.tone(190 - 9 * k, 80, 0.09, 0.4, "triangle"), Synth.hiss(0.06, 0.35, 0.3)]), 0.05 + 0.055 * k)
	var pile := Synth.tone(200, 120, 0.06, 0.3, "triangle")
	for k in 12:
		pile = Synth.after(pile, Synth.tone(200 + 16 * k, 130 + 10 * k, 0.06, 0.3, "triangle"), 0.075 * k)
	return {
		"creak": Synth.mix([Synth.tone(240, 330, 0.35, 0.22, "saw", 0.05), Synth.tone(247, 338, 0.35, 0.2, "square", 0.05)]),
		"crick": Synth.tone(520, 470, 0.05, 0.2, "square"),
		"thud": Synth.mix([Synth.tone(170, 70, 0.13, 0.6, "triangle"), Synth.hiss(0.09, 0.4, 0.4)]),
		"good": Synth.after(Synth.tone(660, 660, 0.1, 0.25), Synth.tone(880, 880, 0.25, 0.28), 0.08),
		"yes": Synth.after(Synth.after(Synth.tone(523, 523, 0.1, 0.25, "square"), Synth.tone(659, 659, 0.1, 0.25, "square"), 0.09), Synth.tone(784, 784, 0.4, 0.25, "square"), 0.18),
		"oops": Synth.tone(520, 210, 0.3, 0.3, "triangle"),
		"crash": crash, "pile": pile, "flutter": rustle,
		"catch": Synth.mix([Synth.tone(330, 260, 0.08, 0.45, "triangle"), Synth.tone(990, 990, 0.15, 0.15)]),
		"bonk": Synth.mix([Synth.tone(420, 150, 0.16, 0.55), Synth.hiss(0.05, 0.3, 0.2)]),
		"wind": Synth.mix([Synth.tone(300, 520, 1.1, 0.08, "sine", 0.4), Synth.hiss(1.2, 0.3, 0.75), rustle]),
		"quake": Synth.mix([Synth.hiss(1.2, 0.5, 0.93), Synth.tone(50, 70, 1.2, 0.4, "saw", 0.4)]),
		"groan": Synth.mix([Synth.tone(110, 70, 1.6, 0.35, "saw", 0.3), Synth.tone(112, 73, 1.6, 0.3, "square", 0.3)]),
		"shut": Synth.mix([Synth.tone(240, 110, 0.08, 0.6, "triangle"), Synth.hiss(0.07, 0.5, 0.25)]),
		"tock": Synth.mix([Synth.tone(300, 200, 0.12, 0.6, "triangle"), Synth.tone(1200, 1200, 0.4, 0.15)]),
		"cheer": Synth.mix([Synth.hiss(1.4, 0.35, 0.55), Synth.tone(523, 523, 0.5, 0.2, "square"), Synth.after(Synth.tone(659, 659, 0.4, 0.2, "square"), Synth.tone(784, 784, 0.9, 0.22, "square"), 0.16)]),
	}
