extends "res://kit/piece.gd"
## CRAB RACE. Two giant crabs, one blue (guaiamum) and one red, run sideways along the sand: there, back, and there again.
## A crab never turns round, so only the rider does.
##
## Controls: PUNCH and KICK in turn, one for each claw. The claw that is up is the one to tap, and the ring round it closes on the
## right moment. A steady beat runs; mashing ties the legs in a knot. UP and DOWN change lane.
##
## Storyboard
##   0.0  3, 2, 1: the crabs click their claws, the riders hold the reins.
##   1.2  off. Each tap is a step: legs swing in turn, sand flies, the eyes on their stalks arrive late.
##   3.5  the water draws back, then a wave climbs the low lane: whoever stays there is lifted and carried backwards. It leaves
##        shells behind. A shell is a burst: jets of sand, the rider lies flat in the wind.
##   ~9   on the way back a seagull lands in front of each crab. The crab stops, stands tall and threatens it. The rider begs.
##        Four good taps snap the claws and the gull leaves.
##   ~14  last leg: whoever is behind feels the wind in the back, the two come together at the ribbon.
##   end  the winner's crab dances with its claws up. The loser's crab walks off with its rider held by the seat of the shorts.
const Rider := preload("res://pieces/crab_race/rider.gd")
const LEFT_X := 180.0
const LEG := 724.0             # one length of the course, in steps
const SPAN := 600.0            # and how wide it is on the screen
const SLANT := 1.3            # the lanes are staggered, like on a running track: the far crab stands further to the right
const GOAL := LEG * 3.0
const START := 72
const PLAY := 28 * 60
const ENDING := 160
const BEST := 12.0             # ticks between two taps for full speed
const TRIP := 52
const GULL_AT := LEG * 1.42
const HIGH := 392.0
const LOW := 482.0
const SHELL := [Color("3f7fd6"), Color("e4502f"), Color("3f9e58")]
const BELLY := [Color("bfe0f2"), Color("ffcf9a"), Color("d9efb4")]
const SAND := Color("f0c78d")
const GOLD := Color("ffd23f")
const GULL := 1.25   # the shared gull is 68 x 52; at this size it stands as tall as the flying one

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Crab race", "city": "fortaleza", "seconds": 26, "players": 4}

func start() -> void:
	s.r = []
	s.best = []
	s.luck = 0
	if s.players > 2:
		s.luck = rand_int(0, 9999)
	for i in _crabs():
		s.r.append({"d": 0.0, "v": 0.0, "x": LEFT_X, "y": 394.0 if i == 0 else 480.0, "ly": 0.0, "last": 0, "next": 0, "since": 40, "knot": 0.0, "trip": 0,
			"burst": 0, "wash": 0.0, "gull": 0, "gt": 0, "snaps": 0, "ex": 0.0, "ev": 0.0, "bob": 0.0, "bv": 0.0, "hit": [99, 99], "done": -1,
			"face": 1.0, "gap": 13, "want": 440.0, "good": 0, "roll": 0.0,
			"who": [i], "lane": i, "rank": 0, "blame": -1, "bt": 0})
	if s.players == 3:            # three smaller crabs, three lanes; who has which lane changes with each game
		for i in 3:
			s.r[i].lane = (i + int(s.luck)) % 3
			s.r[i].y = [HIGH, 437.0, LOW][s.r[i].lane]
	elif s.players == 4:          # two crabs with two riders: the first one has the left claw, the second one the right one
		for k in 4:
			if k % 2 == 0:
				s.r[k / 2].who = []
			s.r[k / 2].who.append((k + int(s.luck)) % 4)
	for r in s.r:
		r.ly = r.y
		r.x = _lane_x(0.0, r.y)
	s.rival = 0
	s.wave = 0            # ticks of the wave: 0 none, 1..50 it draws back, ..86 climbs, ..150 slides back
	s.wave_in = 190
	s.shells = [{"x": 480.0 + (437.0 - HIGH) * _slant(), "y": HIGH + 4.0, "t": 0, "on": true}, {"x": 480.0 + (437.0 - LOW) * _slant(), "y": LOW - 4.0, "t": 0, "on": true}]      # one for each lane
	if s.players == 3:
		s.shells.append({"x": 480.0, "y": 437.0, "t": 0, "on": true})
		for k in s.shells:
			k.x = 480.0 + (437.0 - k.y) * _slant()
	s.bits = []
	s.pops = []
	s.first = -1
	s.over = 0
	s.hold = 0
	s.torn = 99            # ticks since the ribbon broke
	s.torn_y = 440.0
	s.posts = [0.0, 0.0]
	s.prints = []

func _crabs() -> int:
	return 3 if s.players == 3 else 2

func _slant() -> float:            # smaller crabs, further apart from side to side
	return 2.0 if s.players == 3 else SLANT

func _size() -> float:
	return 0.74 if s.players == 3 else 1.0

func _crab_of(p: int) -> int:
	return p if s.players < 4 else 0 if p in s.r[0].who else 1

## What the riders of one crab do together. With two on it any button of the first one is the left claw, of the second one the right one.
func _hands(i: int, inputs: Array) -> int:
	if s.players < 4:
		return inputs[i]
	var out := 0
	var lane := 0
	for k in 2:
		var b: int = inputs[s.r[i].who[k]]
		if b & (Kit.PUNCH | Kit.KICK | Kit.JUMP | Kit.GUARD):
			out |= Kit.PUNCH if k == 0 else Kit.KICK
		lane += int(b & Kit.DOWN != 0) - int(b & Kit.UP != 0)
	return out | (Kit.DOWN if lane > 0 else Kit.UP if lane < 0 else 0)

func tick(inputs: Array) -> void:
	if s.hold > 0:         # a knot, a wave, the ribbon: everything stands still for a moment
		s.hold -= 1
		return
	_small_things()
	for r in s.r:
		r.x += (r.y - r.ly) * -_slant() if s.over == 0 and r.done < 0 else 0.0
		r.ly = r.y
	if s.t < START:
		if s.t % 24 == 1:
			play("count")
			for r in s.r:
				r.bv = 2.0
				r.hit = [0, 0]
		for r in s.r:
			_springs(r)
		return
	if s.t == START:
		play("go")
	if s.over > 0:
		s.over += 1
		_ending()
		for r in s.r:
			_springs(r)
		return
	_sea()
	for i in _crabs():
		_race(i, _hands(i, inputs) if i < s.players else _think(i))
	var room := 42.0 if s.wave > 0 and s.wave < 110 else 82.0      # two crabs do not fit in one lane; from the wave both may flee
	if s.players == 3:
		room = 29.0 if s.wave > 0 and s.wave < 110 else 43.0
	for j in _crabs():
		for i in j:
			var a: Dictionary = s.r[i]
			var b: Dictionary = s.r[j]
			if absf(a.x - b.x) < 200.0 * _size() and absf(a.y - b.y) < room:
				var push := 1.6 if a.y > b.y else -1.6
				a.y = clampf(a.y + push, HIGH, LOW)
				b.y = clampf(b.y - push, HIGH, LOW)
	for i in _crabs():
		var points := int(s.r[i].d / 10.0) + (0 if s.r[i].done < 0 else 200 if _won(i) else 100 if s.r[i].rank < 2 else 50)
		for p: int in s.r[i].who:
			if p < s.players:
				s.score[p] = points
			else:
				s.rival = points
	var a: Dictionary = s.r[0]
	var b: Dictionary = s.r[1]
	if s.players == 3:
		if s.t >= PLAY or s.r.all(func(q): return q.done >= 0):
			if s.first < 0:              # nobody arrived: who is furthest
				for i in 3:
					if s.r[i].d == maxf(a.d, maxf(b.d, s.r[2].d)):
						s.best.append(i)
				s.first = s.best[0]
			s.over = 1
		return
	if (a.done >= 0 and b.done >= 0) or s.t >= PLAY:
		if s.first < 0:
			s.first = 0 if a.d > b.d else 1 if b.d > a.d else 2   # 2: a dead heat, both won
		s.over = 1

func _race(i: int, input: int) -> void:
	var r: Dictionary = s.r[i]
	var o: Dictionary = s.r[1 - i] if s.players != 3 else s.r[(i + 1) % 3]
	if s.players == 3 and s.r[(i + 2) % 3].d > o.d:       # the best one of the two others
		o = s.r[(i + 2) % 3]
	r.bt = maxi(r.bt - 1, 0)
	var pressed := input & ~int(r.last)
	r.last = input
	r.since += 1
	r.trip = maxi(r.trip - 1, 0)
	r.burst = maxi(r.burst - 1, 0)
	r.knot = maxf(r.knot - 0.018, 0.0)
	_springs(r)
	if r.done >= 0:
		r.v *= 0.9
		r.x = minf(r.x + r.v, 868.0)
		return
	var way := _way(r)
	r.face = lerpf(r.face, way, 0.16)
	if r.trip > 0:
		r.v *= 0.86
	elif pressed & (Kit.PUNCH | Kit.KICK):
		_tap(i, r, pressed)
	if r.since > 26:
		r.v *= 0.94
	if r.gull == 1:
		r.v *= 0.7
		r.gt += 1
		if r.gt > 200:
			_shoo(i, r)
	elif r.gull == 0 and r.d > GULL_AT - 150.0:
		r.gull = 1
		r.gt = 0
		play("gull")
	if r.trip == 0 and r.gull != 1:
		var dy := float(int(input & Kit.DOWN != 0) - int(input & Kit.UP != 0))
		r.y = clampf(r.y + dy * 1.5, HIGH, LOW)
	var speed: float = r.v
	if r.burst > 0:
		speed = maxf(speed, 2.2) * 1.45
		if s.t % 2 == 0:
			_spray(r.x - way * 50.0, r.y, 2, -way * 5.0)
	if r.d > LEG * 1.9:   # the last stretch pulls the two together
		var lead: float = r.d - o.d
		speed *= 1.0 + clampf(-lead / 500.0, 0.0, 0.32) - clampf(lead / 900.0, 0.0, 0.16)
	if r.wash > 0.0:
		speed = -2.6 * r.wash
		r.wash = maxf(r.wash - 0.03, 0.0)
	var before := int(r.d / LEG)
	r.d = clampf(r.d + speed, LEG * before if speed < 0.0 else 0.0, GOAL)
	r.x = _lane_x(r.d, r.y)
	if int(r.d / LEG) > before and r.d < GOAL:   # a post: slap it and run the other way
		s.posts[before % 2] = 1.0
		play("post")
		r.bv = 3.0
		_spray(r.x + way * 40.0, r.y, 8, way * 2.0)
	for k in s.shells:
		if k.on and absf(k.x - r.x) < 52.0 and absf(k.y - r.y) < 22.0 and r.trip == 0:
			k.on = false
			r.burst = 55
			r.bv = 3.5
			play("shell")
			s.pops.append({"x": k.x, "y": k.y - 12.0, "t": 0, "big": 40.0, "gold": true})
	if r.d >= GOAL:
		r.done = s.t
		r.rank = s.r.filter(func(q): return q.done >= 0 and q.done < s.t).size()
		if s.players == 3 and s.first >= 0:
			if s.r[s.first].done == s.t:
				s.best.append(i)
			play("post")
		elif s.players != 3 and s.first == 1 - i and int(o.done) == s.t:   # both over the line on the same tick: a dead heat
			s.first = 2
		elif s.first < 0:
			s.first = i
			s.best = [i]
			s.hold = 9
			s.torn = 0
			s.torn_y = r.y
			r.bv = 7.0
			play("ribbon")
			for n in 3:
				s.pops.append({"x": r.x + 40.0, "y": r.y - 40.0 - n * 34.0, "t": -4 * n, "big": 90.0, "gold": true})
		else:
			play("post")

func _tap(i: int, r: Dictionary, pressed: int) -> void:
	var button := 0 if pressed & Kit.PUNCH else 1
	var gap: int = r.since
	r.hit[button] = 0
	r.gap = _next_gap(gap)
	if pressed & Kit.PUNCH and pressed & Kit.KICK or button != r.next:   # the wrong leg
		r.knot += 0.9
		_blame(r, 1 - int(r.next))
		r.v *= 0.8
		play("scrape")
	else:
		r.next = 1 - button
		play("tick" if button == 0 else "tock")
		if gap < 9:
			r.knot += 1.0
			_blame(r, button)
			r.v *= 0.82
		elif r.gull == 1:
			r.snaps += 1
			r.bv = 2.2
			play("snap")
			if r.snaps >= 4 and r.gt > 46:
				_shoo(i, r)
		else:
			r.good += 1
			var aim := 2.55 * clampf(BEST / maxf(gap, BEST), 0.3, 1.0)
			r.v = lerpf(r.v, aim, 0.34)
			r.bv += 1.1
			if r.v > 1.6:
				_spray(r.x - _way(r) * 30.0, r.y, 1, -_way(r) * 2.0)
	r.since = 0
	if r.knot >= 2.6:
		r.knot = 0.0
		r.trip = TRIP
		s.hold = 6
		r.good = 0
		play("trip")
		_spray(r.x, r.y, 14, _way(r) * 3.0)
		s.pops.append({"x": r.x + _way(r) * 40.0, "y": r.y - 20.0, "t": 0, "big": 34.0, "gold": false})

## Two on one crab: everybody sees whose hand it was.
func _blame(r: Dictionary, k: int) -> void:
	if s.players == 4:
		r.blame = k
		r.bt = 46

func _shoo(_i: int, r: Dictionary) -> void:
	r.gull = 2
	r.gt = 0
	r.v = 1.2
	r.bv = 4.0
	play("gull")
	play("snap")

func _next_gap(_gap: int) -> int:   # how long the automatic player waits before his next tap: human, sometimes too eager
	var dice := rand_int(1, 100)
	return rand_int(4, 7) if dice <= 9 else rand_int(18, 24) if dice <= 16 else rand_int(11, 15)

func _way(r: Dictionary) -> float:
	return -1.0 if int(r.d / LEG) == 1 else 1.0

func _x_of(d: float) -> float:
	var u := fposmod(d, LEG * 2.0)
	return LEFT_X + (u if u <= LEG else LEG * 2.0 - u) * SPAN / LEG

func _lane_x(d: float, y: float) -> float:
	return _x_of(d) + (437.0 - y) * _slant()

func _springs(r: Dictionary) -> void:
	r.ev += (-r.ex * 0.12) - r.ev * 0.14 - clampf(r.v * _way(r) - r.roll, -1.0, 1.0) * 1.2
	r.roll = lerpf(r.roll, r.v * _way(r), 0.2)
	r.ex = clampf(r.ex + r.ev, -26.0, 26.0)
	r.bv += -r.bob * 0.2 - r.bv * 0.16
	r.bob = clampf(r.bob + r.bv, -9.0, 14.0)
	for k in 2:
		r.hit[k] = mini(r.hit[k] + 1, 99)

func _sea() -> void:
	if s.wave == 0:
		s.wave_in -= 1
		if s.wave_in <= 0:
			s.wave = 1
			play("draw_back")
		return
	s.wave += 1
	if s.wave == 50:
		play("wave")
	if s.wave >= 50 and s.wave < 100:
		var edge := _water()
		for r in s.r:
			if r.done < 0 and r.y > edge + 14.0 and r.y > 434.0 and r.wash <= 0.0 and s.wave < 92:
				r.wash = 1.0
				r.v *= 0.3
				r.bv = 7.0
				s.hold = 4
				_spray(r.x, r.y, 18, 0.0)
				play("splash")
	if s.wave == 96:   # it leaves shells
		s.shells = s.shells.filter(func(k): return k.on)
		var x := rand_float(250.0, 710.0)      # one for each lane, side by side: nobody gets more than the other
		for y: float in [HIGH + 6.0, LOW - 6.0] if s.players != 3 else [HIGH + 4.0, 437.0, LOW - 4.0]:
			if s.shells.size() < 3 * _crabs():
				s.shells.append({"x": x + (437.0 - y) * _slant(), "y": y, "t": 0, "on": true})
	if s.wave >= 165:
		s.wave = 0
		s.wave_in = rand_int(80, 130)

## The y of the water's edge: at rest it is at the bottom of the screen.
func _water() -> float:
	var t: float = s.wave
	if t == 0:
		return 512.0 + 3.0 * sin(s.t * 0.05)
	if t < 50.0:
		return 512.0 + 26.0 * Kit.ease_io(Kit.span(t, 0, 40))
	if t < 86.0:
		return lerpf(538.0, 440.0, Kit.ease_io(Kit.span(t, 46, 88)))      # slowly first: one sees it come
	return lerpf(440.0, 512.0, Kit.ease_io(Kit.span(t, 90, 165)))

func _spray(x: float, y: float, n: int, vx: float) -> void:
	for i in n:
		if s.bits.size() > 46:
			s.bits.pop_front()
		s.bits.append({"x": x + rand_float(-14, 14), "y": y + rand_float(-5, 5), "z": 3.0, "vx": vx + rand_float(-2, 2), "vz": rand_float(1.5, 6.0), "r": rand_float(2, 5)})

func _small_things() -> void:
	for b in s.bits:
		b.x += b.vx
		b.z += b.vz
		b.vz -= 0.4
	s.bits = s.bits.filter(func(b): return b.z > 0.0)
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 20)
	for k in s.shells:
		k.t += 1
	s.torn = mini(int(s.torn) + 1, 99)
	for i in 2:
		s.posts[i] *= 0.94
	for r in s.r:
		if r.gull == 2:
			r.gt += 1

func _ending() -> void:
	if s.over == 2:
		play("fanfare")
		for r in s.r:
			r.trip = 0
	if s.players == 3:
		_ending_of_three()
		return
	for i in 2:   # a dead heat: both dance, each in its own lane
		if not _won(i):
			continue
		var w: Dictionary = s.r[i]
		w.x = lerpf(w.x, 640.0 if s.first < 2 else 450.0 + 230.0 * i, 0.05)
		w.y = lerpf(w.y, 466.0 if s.first < 2 else 414.0 + 52.0 * i, 0.06)
		w.v = 1.6 * sin(s.over * 0.16)
		if s.over % 46 == 24 or s.over % 46 == 22:
			w.bv = 7.0
			if i == 0 or s.first < 2:
				play("snap")
	if s.first < 2:   # the loser's crab walks off with its rider
		var l: Dictionary = s.r[1 - int(s.first)]
		if s.over < 30:
			l.x = lerpf(l.x, minf(l.x, 440.0), 0.05)
			l.v = -1.0
			l.y = lerpf(l.y, 420.0, 0.05)
		else:
			l.x -= 2.3
			l.v = -2.3
		if s.over == 26:
			play("trip")
			l.bv = 5.0
	if s.over == 52 or s.over == 96:
		play("snap")
	if s.over % 9 == 0:
		s.pops.append({"x": rand_float(480, 860), "y": rand_float(120, 250), "t": 0, "big": rand_float(24, 44), "gold": rand_int(0, 1) == 1})

func _ending_of_three() -> void:
	var gone := 0
	for i in 3:
		var w: Dictionary = s.r[i]
		if _won(i):
			w.x = lerpf(w.x, 640.0 + 190.0 * (s.best.find(i) - (s.best.size() - 1) * 0.5), 0.05)
			w.y = lerpf(w.y, 462.0, 0.06)
			w.v = 1.6 * sin(s.over * 0.16)
			if s.over % 46 == 24 or s.over % 46 == 22:
				w.bv = 7.0
				play("snap")
			continue
		var from := 440.0 - 190.0 * gone          # the others walk off, one behind the other
		gone += 1
		if s.over < 30:
			w.x = lerpf(w.x, minf(w.x, from), 0.07)
			w.v = -1.0
			w.y = lerpf(w.y, 420.0, 0.05)
		else:
			w.x -= 1.9
			w.v = -1.9
		if s.over == 26:
			play("trip")
			w.bv = 5.0
	if s.over % 9 == 0:
		s.pops.append({"x": rand_float(480, 860), "y": rand_float(120, 250), "t": 0, "big": rand_float(24, 44), "gold": rand_int(0, 1) == 1})

func finished() -> bool:
	return s.over >= ENDING

func _won(i: int) -> bool:   # first over the line, or a dead heat (2)
	if s.players == 3:
		return i in s.best
	return s.first == i or s.first == 2

## Gold on the ring: a tap on the next tick comes after since + 1 ticks, and 9 to BEST (12) ticks is full speed without a knot.
func _gold(since: int) -> bool:
	return since + 1 >= 9 and since + 1 <= int(BEST)

func _think(p: int) -> int:
	var i := _crab_of(p)
	var r: Dictionary = s.r[i]
	if s.t < START + 4 or r.done >= 0 or s.over > 0:
		return 0
	var out := 0
	if r.since >= r.gap and r.trip == 0:
		out |= Kit.PUNCH if r.next == 0 else Kit.KICK
	if s.players == 4:          # one claw for each: he waits for his own turn; the first one steers
		var mine: int = r.who.find(p)
		if r.next != mine:
			out = Kit.JUMP if s.t % 97 == p * 11 and (int(s.luck) + int(s.t / 97) * 7 + p * 3) % 5 == 0 else 0
		if mine == 1:
			return out
	var want := 412.0 if i == 0 else 462.0
	if s.players == 3:
		want = [HIGH + 2.0, 437.0, LOW - 2.0][r.lane]
	for k in s.shells:
		if k.on and (k.x - r.x) * _way(r) > 0.0 and absf(k.x - r.x) < 330.0 and (s.players != 3 or absf(k.y - r.y) < 24.0):
			want = k.y
	if s.players == 3:
		if s.wave > 34 and s.wave < 100:
			want = [HIGH, 420.0, 450.0][r.lane]
	elif s.wave > (24 if i == 0 else 40) and s.wave < 100:
		want = HIGH if i == 0 else 420.0
	if absf(want - r.y) > 4.0:
		out |= Kit.DOWN if want > r.y else Kit.UP
	return out

func bot(p: int) -> int:
	return _think(p)

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	_beach(c)
	_post(c, 0)
	_post(c, 1)
	_ribbon(c, true)
	var order := []
	for i in _crabs():
		order.append([s.r[i].y, i])
	for k in s.shells:
		if k.on:
			order.append([k.y - 8.0, k])
	order.sort_custom(func(m, n): return m[0] < n[0])
	for one in order:
		if one[1] is int:
			_gull(c, one[1])
			_crab(c, one[1])
		else:
			_shell(c, one[1])
	_ribbon(c, false)
	for b in s.bits:
		var at := Vector2(b.x, b.y - b.z)
		c.draw_circle(at, b.r + 1.2, Color("8a5a3c"))
		c.draw_circle(at, b.r, SAND.lightened(0.2))
	for p in s.pops:
		Kit.burst(c, Vector2(p.x, p.y), p.t, p.big, GOLD if p.gold else Color.WHITE, int(p.x))
	if s.players > 2 and s.t < 100:
		_arrows(c)
	if s.t < START + 24:
		var n: int = 3 - s.t / 24
		var u := Kit.overshoot(Kit.span(s.t % 24, 0, 10))
		c.draw_set_transform(Vector2(480, 220), 0.0, Vector2(u, u) * (1.0 if n > 0 else 1.3))
		Kit.text(c, str(n) if n > 0 else "GO!", Vector2(0, 0), 96, GOLD)
		c.draw_set_transform(Vector2.ZERO)

## Whose is it? An arrow in his colour over each rider.
func _arrows(c: CanvasItem) -> void:
	for r in s.r:
		for n in r.who.size():
			var side := 0.0 if r.who.size() == 1 else -36.0 if n == 0 else 36.0
			var tip := Vector2(r.x + side + 8.0, r.y - (228.0 if s.players == 4 else 190.0 * _size() + 26.0) - 5.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-12, -18), tip + Vector2(12, -18)]), Hero.CLOTH[r.who[n]])

func _beach(c: CanvasItem) -> void:
	var edge := PackedVector2Array()
	for i in 25:
		edge.append(Vector2(i * 40, 368 + 6 * sin(i * 1.7) + 4 * Kit.noise(i + 31)))
	var land := edge.duplicate()
	land.append_array([Vector2(960, 540), Vector2(0, 540)])
	c.draw_colored_polygon(land, Color("edbf86"))
	c.draw_polyline(edge, Color("8a4f4a"), 5)
	c.draw_polyline(edge, Color("ffe4b0"), 2.5)
	for i in 22:
		var y := 384.0 + 60.0 * Kit.noise(i + 90)
		var x := 960.0 * Kit.noise(i * 5 + 2)
		c.draw_polyline(PackedVector2Array([Vector2(x - 40, y), Vector2(x - 10, y - 3), Vector2(x + 34, y)]), Color("cc9264"), 2)
	# wet sand, then the water with its foam: a crest when it climbs, long torn laces when it slides back
	c.draw_colored_polygon(_shore(440.0, 0.5, 14.0), Color("d99a72"))
	c.draw_polyline(_edge_line(446.0, 0.5, 14.0), Color("f6d3a2"), 2)
	var w := _water()
	var climbs: bool = s.wave >= 50 and s.wave < 90
	c.draw_colored_polygon(_shore(w, 1.0, 9.0), Color("2fb5b0"))
	c.draw_colored_polygon(_shore(w + 26.0, 1.4, 7.0), Color("1f8f9c"))
	for k in 3:
		var y := w + 14.0 + k * 17.0
		if y < 540.0:
			c.draw_polyline(_edge_line(y, 2.0 + k, 5.0), Color(1, 0.94, 0.86, 0.7 - 0.18 * k), 3)
	var line := _edge_line(w, 1.0, 9.0)
	if climbs:
		c.draw_polyline(line, Kit.INK, 20)
		c.draw_polyline(line, Color.WHITE, 14)
		for i in 24:
			var at: Vector2 = line[i + 1] + Vector2(0, -4 - 7 * Kit.noise(i + s.t / 4))
			c.draw_circle(at, 6 + 5 * Kit.noise(i * 7 + s.t / 5), Color.WHITE)
	else:
		c.draw_polyline(line, Color("8fd8cf"), 11)
		c.draw_polyline(line, Color.WHITE, 6)
	if s.wave >= 90:
		for i in 14:
			var x := 40.0 + i * 68.0
			var from := w - (w - 440.0) * Kit.noise(i + 12)
			c.draw_polyline(PackedVector2Array([Vector2(x, from), Vector2(x + 14, lerpf(from, w, 0.5)), Vector2(x + 4, w)]), Color(1, 1, 1, 0.6 * (1.0 - Kit.span(s.wave, 120, 165))), 3)

func _edge_line(y: float, k: float, high: float) -> PackedVector2Array:
	var line := PackedVector2Array()
	for i in 26:
		line.append(Vector2(-10 + i * 40, y + high * sin(i * 0.9 * k + s.t * 0.02) * 0.6 + high * 0.5 * sin(i * 2.1)))
	return line

func _shore(y: float, k: float, high: float) -> PackedVector2Array:
	var area := _edge_line(minf(y, 560.0), k, high)
	area.append_array([Vector2(990, 600), Vector2(-10, 600)])
	return area

## The two posts of the turn: a parasol pole with a buoy that swings when it is slapped.
func _post(c: CanvasItem, i: int) -> void:
	var x := LEFT_X - 138.0 if i == 1 else LEFT_X + SPAN + 142.0
	var lean: float = s.posts[i] * sin(s.t * 0.5) * 0.25
	var foot := Vector2(x, 392)
	Kit.shadow(c, foot, 90)
	c.draw_set_transform(foot, lean, Vector2.ONE)
	Kit.limb(c, Vector2.ZERO, Vector2(0, -150), 5, 4, Color("b9733f"))
	var colors := [Color("ffd84a"), Color("fff6e2")]
	var tip := Vector2(0, -172)
	for k in 6:
		var a := Vector2(-72 + k * 24, -128 + 8 * absf(k - 2.5) * 0.6)
		var b := Vector2(-48 + k * 24, -128 + 8 * absf(k - 1.5) * 0.6)
		c.draw_colored_polygon(PackedVector2Array([tip, a, (a + b) * 0.5 + Vector2(0, 9), b]), colors[k % 2])
		c.draw_polyline(PackedVector2Array([a, (a + b) * 0.5 + Vector2(0, 9), b]), Kit.INK, 3)
	c.draw_polyline(PackedVector2Array([Vector2(-72, -116), Vector2(-36, -152), tip, Vector2(36, -152), Vector2(72, -116)]), Kit.INK, 3)
	Kit.disc(c, tip, 5, Color("e4502f"))
	c.draw_set_transform(Vector2.ZERO)
	var glow := false
	for r in s.r:
		var leg := int(r.d / LEG)
		glow = glow or (r.done < 0 and leg < 2 and leg == i)
	if glow and s.t >= START and s.over == 0:   # arrow on the sand: this way
		var m := 1.0 if i == 0 else -1.0
		for k in 3:
			var ax := x - m * (150 - k * 30) + m * 5 * sin(s.t * 0.2)
			var tone := Color(1, 1, 1, 0.35 + 0.5 * float((s.t / 8) % 3 == k))
			c.draw_polyline(PackedVector2Array([Vector2(ax, 436), Vector2(ax + m * 14, 443), Vector2(ax, 450)]), tone, 6)

func _ribbon(c: CanvasItem, back: bool) -> void:
	var last := false
	for r in s.r:
		last = last or r.d > LEG * 2.0
	if not last:
		return
	var a := Vector2(LEFT_X + SPAN + 142, 382)
	var b := Vector2(LEFT_X + SPAN - 6, 496)
	if back:
		_flag(c, a)
		return
	_flag(c, b)
	if s.first < 0:
		var line := PackedVector2Array()
		for i in 9:
			line.append(a.lerp(b, i / 8.0) + Vector2(5 * sin(s.t * 0.15 + i), -62 + 10 * Kit.swell(i / 8.0)))
		c.draw_polyline(line, Kit.INK, 13)
		c.draw_polyline(line, Color("ff5f8a"), 8)
	elif s.torn < 60:                          # torn: the two halves whip away and fall
		var t: float = s.torn
		var cut := clampf((float(s.torn_y) - a.y) / (b.y - a.y), 0.15, 0.85)
		for half in 2:
			var root := a if half == 0 else b
			var end := a.lerp(b, cut)
			var line := PackedVector2Array()
			for i in 8:
				var u := i / 7.0
				var fly := Vector2(120.0 * Kit.ease_out(t / 26.0) * u, 34 * u * sin(u * 5.0 - t * 0.35) - 40 * u * Kit.swell(clampf(t / 26.0, 0, 1)) + 58 * u * Kit.ease_in(Kit.span(t, 16, 50)))
				line.append(root.lerp(end, u * (1.0 - 0.5 * Kit.span(t, 10, 40))) + Vector2(0, -62) + fly)
			c.draw_polyline(line, Kit.INK, 13)
			c.draw_polyline(line, Color("ff5f8a"), 8)

func _flag(c: CanvasItem, at: Vector2) -> void:
	Kit.shadow(c, at, 30)
	Kit.limb(c, at, at + Vector2(0, -124), 4, 3, Color("fff1d6"))
	var cloth := PackedVector2Array()
	for i in 6:
		cloth.append(at + Vector2(3 + i * 9, -122 + 3 * sin(s.t * 0.2 + i)))
	for i in 6:
		cloth.append(at + Vector2(48 - i * 9, -92 + 3 * sin(s.t * 0.2 + 5 - i)))
	Kit.shape(c, cloth, Color("ff5f8a"), 3)
	for i in 3:
		c.draw_circle(at + Vector2(12 + i * 14, -108 + (5 if i % 2 == 0 else -4)), 4, GOLD)

func _shell(c: CanvasItem, k: Dictionary) -> void:
	var hop := 5.0 * absf(sin(k.t * 0.09))
	var u := Kit.overshoot(Kit.span(k.t, 0, 16))
	Kit.shadow(c, Vector2(k.x, k.y), 38, hop)
	var at := Vector2(k.x, k.y - 3 - hop)
	c.draw_set_transform(at, 0.12 * sin(k.t * 0.09), Vector2(u, u))
	c.draw_arc(Vector2(0, -13), 24 + 3 * sin(k.t * 0.2), 0, TAU, 20, Color(1, 0.9, 0.4, 0.55), 4)
	Kit.Art.put(c, "beach", "shell", Vector2.ZERO)   # the shared shell; the ring that calls the crabs stays by code
	c.draw_set_transform(Vector2.ZERO)

func _gull(c: CanvasItem, i: int) -> void:
	var r: Dictionary = s.r[i]
	if r.gull == 0 or r.gull == 2 and r.gt > 70:
		return
	var way := -1.0
	var spot := Vector2(_lane_x(GULL_AT, r.y), r.y - 2.0)
	var t: float = r.gt
	var lift := 0.0
	var flap := 0.0
	if r.gull == 1:
		lift = 230.0 * pow(1.0 - Kit.span(t, 0, 24), 2.0)
		flap = 1.0 - Kit.span(t, 22, 30)
		spot.x -= lift * 0.7
	else:
		lift = 5.2 * t
		flap = 1.0
		spot.x += way * t * 3.0
	Kit.shadow(c, spot, 46, lift)
	var at := spot - Vector2(0, lift)
	if r.gull == 1 and flap < 0.5:   # on the sand: the shared gull, turned to look at the crab; an angry peck is a lunge forward
		var lunge := 0.1 * absf(sin(t * 0.5)) if t > 30 else 0.0
		c.draw_set_transform(at, lunge, Vector2(-GULL, GULL))
		Kit.Art.put(c, "beach", "gull", Vector2.ZERO)
		c.draw_set_transform(Vector2.ZERO)
		return
	# flying in and away there is no drawing: this one is by code, in the colours of the drawing
	var ink := Kit.INK
	var white := Color("f6eade")
	var bob := 3.0 * sin(t * 0.25)
	if flap < 0.5:
		c.draw_line(at + Vector2(-5, -14), at + Vector2(-6, 0), Color("ee9f0a"), 4)
		c.draw_line(at + Vector2(6, -14), at + Vector2(5, 0), Color("ee9f0a"), 4)
	Kit.limb(c, at + Vector2(-19, -21), at + Vector2(9, -25), 7, 14, white)
	Kit.limb(c, at + Vector2(12, -34), at + Vector2(16, -50 + bob), 7, 9, white)
	var head := at + Vector2(17, -52 + bob)
	var angry := 4.0 * absf(sin(t * 0.5)) if r.gull == 1 and t > 30 else 0.0
	Kit.shape(c, PackedVector2Array([head + Vector2(7, -5), head + Vector2(27, -2 - angry), head + Vector2(7, 1)]), Color("ee9f0a"), 2)
	Kit.shape(c, PackedVector2Array([head + Vector2(7, 1), head + Vector2(22, 4 + angry), head + Vector2(6, 6)]), Color("d0860a"), 2)
	c.draw_circle(head + Vector2(3, -2), 2.8, ink)
	c.draw_line(head + Vector2(-2, -8), head + Vector2(8, -5), ink, 3)
	var beat := sin(t * 0.7) * flap
	var tip := at + Vector2(-34, -24 - 44 * beat) if flap > 0.05 else at + Vector2(-27, -18)
	Kit.limb(c, at + Vector2(2, -28), tip, 9, 3, Color("9b8fa2"))
	if flap > 0.05:
		Kit.limb(c, at + Vector2(4, -30), at + Vector2(34, -34 - 40 * beat), 8, 3, Color("8a7f96"))

func _crab(c: CanvasItem, i: int) -> void:
	var r: Dictionary = s.r[i]
	var way := _way(r)
	var trip: float = TRIP - r.trip if r.trip > 0 else 99.0
	var down := Kit.ease_out(Kit.span(trip, 0, 6)) * (1.0 - Kit.ease_io(Kit.span(trip, 34, 50))) if r.trip > 0 else 0.0
	var tall := 0.0      # it stands on the tips of its legs to threaten
	if r.gull == 1:
		tall = Kit.overshoot(Kit.span(r.gt, 14, 30))
	var wins: bool = s.over > 0 and _won(i)
	var loses: bool = s.over > 0 and not _won(i)
	var wash: float = r.wash
	var body := Vector2(r.x, r.y - 46.0 - r.bob - 16.0 * tall + 26.0 * down - 10.0 * wash)
	var tilt: float = clampf(r.v * way, -3, 3) * 0.03 + 0.22 * down * way + 0.14 * wash * sin(s.t * 0.3)
	if r.burst > 0:
		tilt -= 0.1 * way
	Kit.shadow(c, Vector2(r.x, r.y + 2), 178 * _size())
	var z := Transform2D(0.0, Vector2(_size(), _size()), 0.0, Vector2(r.x, r.y) * (1.0 - _size()))      # the whole crab, smaller round its feet
	c.draw_set_transform_matrix(z)
	var col: Color = SHELL[i]
	# eight legs: four on each side, each foot stands still on the sand while the body passes, then swings over
	for side in [-1.0, 1.0]:
		for k in 4:
			var u := fposmod(r.d / 62.0 + k * 0.5 + (0.25 if side > 0.0 else 0.0) + (s.over * 0.03 if s.over > 0 else 0.0), 1.0)
			var go := 0.0
			var lift := 0.0
			var amount := clampf(absf(r.v) * 0.7, 0.15, 1.0)
			if u < 0.62:
				go = lerpf(1.0, -1.0, u / 0.62)
			else:
				var w := (u - 0.62) / 0.38
				go = lerpf(-1.0, 1.0, Kit.ease_io(w))
				lift = 17.0 * sin(w * PI)
			var root := body + Vector2(side * (30 + k * 7), 6 + k * 2).rotated(tilt)
			var foot := Vector2(r.x + side * (52 + k * 14) + way * go * 17.0 * amount, r.y - 9 + k * 5 - lift * amount)
			if r.trip > 0:   # the knot
				foot = foot.lerp(Vector2(r.x + side * (76 - k * 22) + 8 * sin(s.t * 0.7 + k), r.y - 4 - 13 * k), down)
			if wash > 0.0:
				foot += Vector2(9 * sin(s.t * 0.5 + k * 2), -12 - 8 * cos(s.t * 0.45 + k)) * minf(wash * 2.0, 1.0)
			var knee := (root + foot) * 0.5 + Vector2(side * 15, -24 - 3 * k - 0.3 * lift)
			var tone := col.darkened(0.34 - 0.09 * k)
			_leg(c, root, knee, foot, tone)
	_shell_of(c, body, tilt, col, i, down, z)
	if loses and s.over > 26:
		_claws(c, r, i, body, tilt, tall, wins, loses, z)
		for n in r.who.size():
			_dangling(c, r, i, body, n, z)
	else:
		for n in r.who.size():
			var k: int = n if _way(r) > 0.0 else r.who.size() - 1 - n        # who sits behind first
			_rider(c, r, i, body, tilt, trip, wins, k, z)
		_claws(c, r, i, body, tilt, tall, wins, loses, z)
	_eyes(c, r, i, body, tilt, down)
	if r.trip > 8:
		for k in 4:
			var a: float = s.t * 0.16 + TAU * k / 4.0
			var at := body + Vector2(cos(a) * 62, -44 + sin(a) * 12)
			c.draw_circle(at, 6, Kit.INK)
			c.draw_circle(at, 4, GOLD)
	c.draw_set_transform(Vector2.ZERO)

func _leg(c: CanvasItem, root: Vector2, knee: Vector2, foot: Vector2, col: Color) -> void:
	var a := (knee - root).normalized()
	var b := (foot - knee).normalized()
	var n := a.orthogonal()
	var m := b.orthogonal()
	foot += b * 3.0
	c.draw_colored_polygon(PackedVector2Array([root + n * 11, knee + n * 10, knee - n * 10, root - n * 11]), Kit.INK)
	c.draw_colored_polygon(PackedVector2Array([knee + m * 10, foot + m * 4 + b * 3, foot - m * 4 + b * 3, knee - m * 10]), Kit.INK)
	c.draw_circle(knee, 10, Kit.INK)
	c.draw_colored_polygon(PackedVector2Array([root + n * 8, knee + n * 7, knee - n * 7, root - n * 8]), col)
	c.draw_colored_polygon(PackedVector2Array([knee + m * 7, foot + m * 1.5, foot - m * 1.5, knee - m * 7]), col)
	c.draw_circle(knee, 7, col)
	c.draw_line(root - n * signf(n.y) * 3.0, knee - n * signf(n.y) * 3.0, col.lightened(0.3), 3)

func _shell_of(c: CanvasItem, body: Vector2, tilt: float, col: Color, i: int, down: float, z: Transform2D) -> void:
	c.draw_set_transform_matrix(z * Transform2D(tilt, Vector2(1.0 + 0.12 * down, 1.0 - 0.16 * down), 0.0, body))
	var hull := PackedVector2Array([Vector2(-70, -12), Vector2(-58, -25), Vector2(-34, -34), Vector2(0, -37), Vector2(34, -34), Vector2(58, -25), Vector2(70, -12),
		Vector2(58, 8), Vector2(38, 23), Vector2(0, 29), Vector2(-38, 23), Vector2(-58, 8)])
	Kit.shape(c, hull, col, 4)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-54, 7), Vector2(54, 7), Vector2(37, 21), Vector2(0, 27), Vector2(-37, 21)]), BELLY[i])
	c.draw_colored_polygon(PackedVector2Array([Vector2(-60, -14), Vector2(-34, -31), Vector2(0, -34), Vector2(34, -31), Vector2(20, -24), Vector2(-24, -22)]), col.lightened(0.3))
	for k in 5:
		c.draw_circle(Vector2(-44 + k * 22, -11 + 3 * absf(k - 2)), 4, col.darkened(0.25))
	for side in [-1.0, 1.0]:
		c.draw_line(Vector2(side * 70, -12), Vector2(side * 79, -19), Kit.INK, 6)
	c.draw_line(Vector2(-54, 7), Vector2(54, 7), Kit.INK, 2.5)
	if down > 0.3:
		c.draw_arc(Vector2(0, 21), 9, PI, TAU, 8, Kit.INK, 3)
	else:
		c.draw_arc(Vector2(0, 10), 10, 0.2, PI - 0.2, 8, Kit.INK, 3)
	c.draw_set_transform_matrix(z)

func _eyes(c: CanvasItem, r: Dictionary, i: int, body: Vector2, tilt: float, down: float) -> void:
	var way := _way(r)
	for side in [-1.0, 1.0]:
		var root := body + Vector2(side * 25, -20).rotated(tilt)
		var top := root + Vector2(side * 5 + r.ex * (1.0 + 0.2 * side), -36 + absf(r.ex) * 0.5 + 22 * down - r.bv)
		var mid := (root + top) * 0.5 + Vector2(-r.ex * 0.35, 0)
		Kit.limb(c, root, mid, 6, 5, SHELL[i], 2.5)
		Kit.limb(c, mid, top, 5, 5, SHELL[i], 2.5)
		Kit.disc(c, top, 11, Color("fffaf0"))
		var look := Vector2(way * 4, 1.0)
		if r.trip > 0:
			look = Vector2.from_angle(s.t * 0.4 * side) * 4.0
		c.draw_circle(top + look, 5, Kit.INK)
		if r.gull == 1:   # the frown
			c.draw_line(top + Vector2(-side * 11, -3), top + Vector2(side * 10, -12), Kit.INK, 6)

## The claw that is up is the next one to tap; the ring round it closes on the right tick.
func _claws(c: CanvasItem, r: Dictionary, i: int, body: Vector2, tilt: float, tall: float, wins: bool, loses: bool, z: Transform2D) -> void:
	var racing: bool = s.over == 0 and r.done < 0 and s.t >= START - 20
	for k in 2:
		var side := -1.0 if k == 0 else 1.0
		var root := body + Vector2(side * 58, 4).rotated(tilt)
		var next: bool = racing and r.next == k and r.trip == 0
		var snap := 1.0 - Kit.span(r.hit[k], 0, 9)
		var up := 1.0 if next else 0.25
		up = clampf(up + tall * 0.7, 0.0, 1.8)
		if wins:
			up = 1.6 + 0.3 * sin(s.over * 0.32 + k * PI)
		var hand := root + Vector2(side * (34 + 6 * up) + 3 * sin(s.t * 0.1 + k), 6 - 48 * up + 20 * snap)
		if loses and s.over > 26 and k < r.who.size():
			hand = root + Vector2(side * 44, -92)
			up = 1.6
		var elbow := (root + hand) * 0.5 + Vector2(side * 14, 9)
		Kit.limb(c, root, elbow, 9, 10, SHELL[i].darkened(0.12))
		Kit.limb(c, elbow, hand, 10, 12, SHELL[i])
		var open := 0.62 * (1.0 - snap) * (0.55 + 0.45 * up)
		if loses and k < r.who.size():
			open = 0.12
		var aim := -PI / 2 + side * (0.75 - 0.4 * minf(up, 1.0))
		for jaw in [-1.0, 1.0]:
			c.draw_set_transform_matrix(z * Transform2D(aim + jaw * open * 0.5, Vector2(1, jaw), 0.0, hand))
			Kit.shape(c, PackedVector2Array([Vector2(-7, 0), Vector2(2, 15), Vector2(20, 18), Vector2(43, 4), Vector2(28, 4), Vector2(17, 0)]), SHELL[i].lightened(0.12), 3)
			c.draw_line(Vector2(8, 11), Vector2(22, 13), SHELL[i].lightened(0.45), 3)
		c.draw_set_transform_matrix(z)
		if next and r.gull != 1 or next and r.gt > 30:
			var u := Kit.span(r.since, 0, BEST)
			var at := hand + Vector2(side * 6, -18)
			var ready := _gold(r.since)
			var tone: Color = GOLD if ready else Hero.CLOTH[r.who[mini(k, r.who.size() - 1)]]
			c.draw_arc(at, 42 - 17 * u, 0, TAU, 26, Kit.INK, 10)
			c.draw_arc(at, 42 - 17 * u, 0, TAU, 26, tone, 6)

func _rider(c: CanvasItem, r: Dictionary, i: int, body: Vector2, tilt: float, trip: float, wins: bool, n: int, z: Transform2D) -> void:
	var p := Rider.seat(1.5 * sin(s.t * 0.09 + i))
	var look := {"slot": r.who[n], "face": "calm", "eye": Vector2(1, 0), "clock": s.t, "drag": clampf(absf(r.v) * 5.0, 0.0, 16.0)}
	var pair: bool = r.who.size() > 1
	var seat := 0.0 if not pair else -36.0 if n == 0 else 36.0
	var behind: bool = pair and seat * _way(r) < 0.0
	var at := body + Vector2(seat, -34 - 0.5 * r.bob + 3.0 * float(pair)).rotated(tilt)
	var turn := 0.0
	var beat := sin(r.d * TAU / 62.0)
	p.chest += Vector2(3 * absf(r.v) + 2 * beat, 2 * beat)
	p.head += Vector2(5 * absf(r.v) + 3 * beat, -1.0 * absf(r.v))
	if r.trip > 0:
		var fly := Kit.ease_out(Kit.span(trip, 2, 10)) * (1.0 - Kit.ease_io(Kit.span(trip, 34, 50)))
		p.chest = p.chest.lerp(Vector2(38, 34), fly)
		p.head = p.head.lerp(Vector2(66, 22), fly)
		p.hand_a = p.hand_a.lerp(Vector2(74, 4), fly)
		p.hand_b = p.hand_b.lerp(Vector2(60, -2), fly)
		look.face = "ouch"
		look.drag = -14.0
	elif r.gull == 1 and r.gt > 34:   # please, please, go on
		var beg := absf(sin(r.gt * 0.22))
		p.hand_a = Vector2(40, 64 + 13 * beg)
		p.hand_b = Vector2(38, 66 + 13 * beg)
		p.head += Vector2(4, -6 * beg)
		p.chest += Vector2(6 * beg, 0)
		look.face = "shock"
		look.eye = Vector2(0.4, 1)
	elif r.burst > 0:
		p.chest = Vector2(26, 44)
		p.head = Vector2(50, 66)
		p.hand_a = Vector2(74, 40)
		p.hand_b = Vector2(66, 44)
		look.face = "joy"
		look.drag = 2.0
	elif r.wash > 0.0:
		p.hand_a = Vector2(30, 112)
		p.hand_b = Vector2(-24, 110)
		look.face = "shock"
	elif wins or r.done >= 0 and _won(i):
		var hop := absf(sin(s.t * 0.16))
		p.hand_a = Vector2(36, 122 + 10 * hop)
		p.hand_b = Vector2(-28, 118 + 10 * hop)
		look.face = "joy"
		look.drag = 8 * cos(s.t * 0.16)
	elif s.over > 0:
		look.face = "shock"
	elif r.knot > 1.3:
		look.face = "strain"
	elif behind:                   # he holds on to the friend in front
		p.hand_a = Vector2(58, 62)
		p.hand_b = Vector2(54, 70)
	if pair and r.bt > 0 and r.blame == n and r.gull != 1:      # it was him
		look.face = "ouch"
		p.head += Vector2(-4, -8)
		p.hand_a = Vector2(20, 104)
	if wins and s.over > 24:                       # hop! the crab throws its rider, and catches him again
		var u := fposmod((s.over - 24) / 46.0 + 0.5 * n, 1.0)
		at.y -= 150.0 * 4.0 * u * (1.0 - u)
		turn = TAU * Kit.ease_io(Kit.span(u, 0.12, 0.88))
		p.foot_a = p.foot_a.lerp(Vector2(24, -34), 0.6 * Kit.swell(u))
		p.foot_b = p.foot_b.lerp(Vector2(-24, -34), 0.6 * Kit.swell(u))
	Rider.paint(c, at, signf(r.face + 0.001), p, look, turn, Vector2(clampf(absf(r.face), 0.3, 1.0), 1.0) * (0.9 if pair else 1.0), z)
	if pair and r.bt > 0 and r.blame == n:      # and an arrow that shakes, red
		var tip := at + Vector2(10.0 * r.face + 3.0 * sin(s.t * 1.3), -128)
		Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Color("ff3344"))
	if behind:
		return
	if r.trip == 0 and r.burst == 0 and s.over == 0 and r.wash <= 0.0 and r.gull != 1:   # the reins go from the hands to the front of the shell
		var hand := at + Vector2(p.hand_a.x * r.face, -p.hand_a.y)
		var line := PackedVector2Array([hand, hand + Vector2(8 * r.face, 20), body + Vector2(54 * signf(r.face), -22)])
		c.draw_polyline(line, Kit.INK, 6)
		c.draw_polyline(line, Color("e9d29a"), 3)

## Held by the seat of the shorts, on the way out.
func _dangling(c: CanvasItem, r: Dictionary, i: int, body: Vector2, n: int, z: Transform2D) -> void:
	var side := 1.0 if n == 0 else -1.0
	var t: float = s.over - 26
	var up := Kit.overshoot(Kit.span(t, 0, 14))
	var hold := body + Vector2(-112 * side, -112)
	var at := (body + Vector2(0, -40)).lerp(hold, up)
	var run := sin(s.t * 0.5)
	var p := {"hip": Vector2(0, 0), "chest": Vector2(34, -22), "head": Vector2(62, -30 + 3 * run), "hand_a": Vector2(66 + 9 * run, -70), "hand_b": Vector2(50 - 9 * run, -74),
		"foot_a": Vector2(-34 + 20 * run, -62 - 6 * run), "foot_b": Vector2(-34 - 20 * run, -62 + 6 * run), "toe": -0.6}
	Rider.paint(c, at, side, p, {"slot": r.who[n], "face": "shock", "eye": Vector2(-0.5, 1), "clock": s.t, "drag": 10.0 * run}, 0.1 * sin(t * 0.16), Vector2.ONE, z)
	Kit.limb(c, at + Vector2(-7 * side, -12), at + Vector2(-2 * side, 4), 6, 5, SHELL[i].lightened(0.12))   # the tip of the claw, in front of the cloth

func make_sounds() -> Dictionary:
	return {
		"tick": Synth.mix([Synth.tone(900, 700, 0.05, 0.3, "square"), Synth.hiss(0.03, 0.3, 0.1)]),
		"tock": Synth.mix([Synth.tone(620, 480, 0.06, 0.3, "square"), Synth.hiss(0.03, 0.3, 0.2)]),
		"scrape": Synth.mix([Synth.hiss(0.1, 0.35, 0.3), Synth.tone(180, 140, 0.1, 0.2, "saw")]),
		"snap": Synth.mix([Synth.hiss(0.03, 0.8, 0.0), Synth.tone(1500, 500, 0.05, 0.5, "square")]),
		"trip": Synth.after(Synth.after(Synth.tone(420, 160, 0.16, 0.45, "triangle"), Synth.mix([Synth.tone(110, 45, 0.2, 0.7), Synth.hiss(0.2, 0.4, 0.6)]), 0.12), Synth.tone(300, 520, 0.18, 0.2, "triangle"), 0.36),
		"shell": Synth.after(Synth.tone(700, 1500, 0.2, 0.3, "triangle"), Synth.hiss(0.35, 0.35, 0.4), 0.05),
		"post": Synth.mix([Synth.tone(340, 220, 0.2, 0.5, "triangle"), Synth.hiss(0.06, 0.3, 0.3)]),
		"gull": Synth.after(Synth.tone(1100, 760, 0.22, 0.28, "saw", 0.03), Synth.after(Synth.tone(1200, 740, 0.2, 0.28, "saw", 0.03), Synth.tone(1150, 720, 0.18, 0.25, "saw", 0.03), 0.2), 0.25),
		"draw_back": Synth.hiss(0.9, 0.3, 0.8),
		"wave": Synth.mix([Synth.hiss(1.3, 0.6, 0.6), Synth.tone(80, 50, 0.8, 0.3)]),
		"splash": Synth.mix([Synth.hiss(0.35, 0.6, 0.25), Synth.tone(260, 90, 0.2, 0.3)]),
		"count": Synth.mix([Synth.tone(523, 523, 0.14, 0.4, "square"), Synth.hiss(0.03, 0.6, 0.0)]),
		"go": Synth.tone(1047, 1047, 0.5, 0.4, "square"),
		"ribbon": Synth.mix([Synth.hiss(0.5, 0.4, 0.2), Synth.tone(784, 1568, 0.4, 0.35, "triangle")]),
		"fanfare": Synth.after(Synth.after(Synth.tone(659, 659, 0.16, 0.3, "square"), Synth.tone(784, 784, 0.16, 0.3, "square"), 0.12), Synth.after(Synth.tone(659, 659, 0.12, 0.3, "square"), Synth.mix([Synth.tone(988, 988, 0.7, 0.3, "square"), Synth.tone(494, 494, 0.7, 0.25, "triangle")]), 0.12), 0.24),
	}
