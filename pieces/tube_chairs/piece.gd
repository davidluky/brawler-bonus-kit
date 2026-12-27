extends "res://kit/piece.gd"
## THE LAST SEAT, a party game for one to four friends. The glass tube of the bus stop in Curitiba has one seat too few.
## Storyboard
##   0 s     The horn under the roof plays, notes float out of it. Everybody walks round the seats, an arrow over each head.
##           The pad makes you a little faster or slower. Who presses a button now sits down on the floor.
##   Stop    The music breaks off, the last notes fall down and roll away, the light goes cold. A look. The rush.
##   Sit     Run to a seat and press any button. The first one gets 120, the others 100. A button far from a seat is a shove.
##   Two on one seat, within a tenth of a second: it creaks, they look at each other, and it folds up with both inside.
##   After   Whoever has no seat may push the whole row along its rail with the pad: he decides where it stands next.
##   20 s    The red bus arrives behind the glass, the doors open, wind. A golden seat rolls out on the rail and drives through
##           the tube, to and fro. Everybody runs. Press in the moment when it passes: 200, and he rides out as a king.
const ENDING := 140
const MID := Vector2(480.0, 420.0)
const WIDE := 290.0
const DEEP := 48.0
const RUN := 1.36
const SEATS := {2: [1, 1, 1, 1], 3: [2, 1, 2, 1], 4: [3, 2, 1, 3]}
const SHELL := Color("e2503c")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "The last seat", "city": "curitiba", "seconds": 28, "versus": true, "players": 4}

func start() -> void:
	s.luck = rand_int(0, 9999)
	if s.players == 1:                 # alone: three passengers of the piece
		s.rival = 0
		for i in 3:
			s.heroes.append(Hero.make(i + 1, 480.0, 420.0, 1))
	var n: int = s.heroes.size()
	s.me = []
	s.phase = rand_float(0.0, TAU) + TAU * Kit.noise(int(s.luck) * 3 + 1)
	s.way = 1 if rand_int(0, 1) == 0 else -1
	for i in n:
		var place: int = (i + int(s.luck)) % n
		s.me.append({"place": place, "off": 0.0, "old": 0, "seat": -1, "since": 0, "bum": 0, "points": 0, "lost": false, "wait": 0, "far": 0})
		var at := _spot(i)
		s.heroes[i].x = at.x
		s.heroes[i].y = at.y
	s.mode = "walk"                    # walk, rush, after, gold, ride, end
	s.clock = 0
	s.round = 0
	s.long = rand_int(150, 220)
	s.shift = 0.0                      # how far the row has been pushed along the rail
	s.seats = []
	_place_seats()
	s.notes = []
	s.pops = []
	s.dust = []
	s.hold = 0
	s.beat = 0
	s.car = {"x": 480.0, "v": 0.0, "on": -1, "turn": 0}
	s.best = []
	_count()

func _count() -> void:
	for i in s.players:
		s.score[i] = s.me[i].points
	if s.players == 1:
		s.rival = maxi(int(s.me[1].points), maxi(int(s.me[2].points), int(s.me[3].points)))

func _pay(i: int, n: int) -> void:
	s.me[i].points += n
	s.pops.append({"x": s.heroes[i].x, "y": s.heroes[i].y - 190.0, "t": 0, "n": n, "who": i})

func _place_seats() -> void:
	s.seats = []
	var many: int = SEATS[s.heroes.size()][s.round]
	for k in many:
		s.seats.append({"home": (k - (many - 1) * 0.5) * 124.0, "who": [], "t": 0, "fold": 0})

func _seat_x(k: int) -> float:
	return MID.x + s.shift + s.seats[k].home

## Where somebody walks while the music plays: all of them evenly round the row.
func _spot(i: int) -> Vector2:
	var a: float = s.phase + TAU * s.me[i].place / s.heroes.size() + s.me[i].off
	return MID + Vector2(cos(a) * WIDE, sin(a) * DEEP)

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	for d in s.dust:
		d.t += 1
		d.x += d.vx
		d.vx *= 0.92
	s.dust = s.dust.filter(func(d): return d.t < 30)
	for q in s.notes:
		q.t += 1
		if q.fall > 0:
			q.fall += 1
			q.vy = minf(q.vy + 0.5, 11.0)
			q.y = minf(q.y + q.vy, q.floor)
			if q.y >= q.floor:
				q.x += q.vx
				q.vx *= 0.95
		else:
			q.x += q.vx
			q.y -= 0.9
	s.notes = s.notes.filter(func(q): return q.t < 90 and q.fall < 70)
	if s.hold > 0:
		s.hold -= 1
		return
	s.clock += 1
	for k in s.seats:
		k.t += 1
		if k.fold > 0:
			k.fold += 1
			if k.fold == 34:
				play("fold")
				s.hold = 3
	var hands := []
	for i in s.heroes.size():
		hands.append(inputs[i] if i < s.players else _think(i))
	match s.mode:
		"walk":
			_music()
			s.phase += 0.0128 * s.way
			for i in s.heroes.size():
				_stroll(i, hands[i])
			if s.clock >= s.long:
				_stop()
		"rush":
			for i in s.heroes.size():
				_rush(i, hands[i])
			_blows()
			_land()
			_part()
			if s.seats.all(func(k): return k.who.size() > 0) and s.seats.all(func(k): return k.t > 6) or s.clock > 130:
				_mode("after")
				for i in s.heroes.size():
					s.me[i].lost = s.me[i].seat < 0
				if s.me.any(func(m): return m.lost):
					play("sad")
		"after":
			_push(hands)
			for h in s.heroes:
				Hero.step(h, 0)
			if s.clock >= 74:
				_next()
		"gold":
			_golden(hands)
		"ride", "end":
			_ride()
	_count()

func _mode(name: String) -> void:
	s.mode = name
	s.clock = 0

func _music() -> void:
	if s.clock % 11 == 1:
		s.beat += 1
		var tune := [0, 2, 4, 2, 5, 4, 2, 1, 0, 2, 4, 5, 6, 4, 2, 4]
		play("note_%d" % tune[int(s.beat) % 16])
		if s.beat % 2 == 0:
			s.notes.append({"x": 480.0 + rand_float(-20, 20), "y": 150.0, "vx": rand_float(-1.6, 1.6), "vy": 0.0, "t": 0, "fall": 0, "floor": rand_float(372, 480), "kind": rand_int(0, 2)})

func _stop() -> void:
	_mode("rush")
	play("scratch")
	for q in s.notes:
		q.fall = 1
		q.t = 0
	for m in s.me:
		m.seat = -1
		m.wait = 0
	for i in s.heroes.size():
		var least := 1e9
		for k in s.seats.size():
			least = minf(least, absf(s.heroes[i].x - _seat_x(k)))
		s.me[i].far += int(least)
	for h in s.heroes:
		if h.st == "walk":
			h.st = "idle"

func _next() -> void:
	s.round += 1
	for m in s.me:
		m.seat = -1
		m.lost = false
		m.off = 0.0
	if s.round >= SEATS[s.heroes.size()].size():
		_mode("gold")
		s.seats = []
		s.shift = 0.0
		s.car.v = 1.0 if rand_int(0, 1) == 0 else -1.0
		s.car.x = -90.0 if s.car.v > 0.0 else 1050.0
		play("bus")
		return
	_mode("walk")
	s.long = rand_int(110, 200)
	s.way = -s.way
	_place_seats()

## While the music plays the feet walk by themselves; the pad only makes them a little faster or slower.
func _stroll(i: int, input: int) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var pressed: int = input & ~int(m.old)
	m.old = input
	if m.bum > 0:
		m.bum -= 1
		h.st = "idle"
		return
	if pressed & (Kit.PUNCH | Kit.KICK | Kit.JUMP) and s.clock > 8:   # too early: down on the floor
		m.bum = 46
		play("bump")
		s.dust.append({"x": h.x, "y": h.y, "vx": -2.0, "t": 0, "r": 9.0})
		s.dust.append({"x": h.x, "y": h.y, "vx": 2.0, "t": 0, "r": 9.0})
		return
	var to := _spot(i)
	var ahead: float = cos(s.phase + TAU * m.place / s.heroes.size() + m.off + PI * 0.5 * s.way)      # which side is forward for him now
	var dx := int(input & Kit.RIGHT != 0) - int(input & Kit.LEFT != 0)
	if absf(ahead) > 0.25:
		m.off = clampf(m.off + 0.006 * dx * signf(ahead) * s.way, -0.42, 0.42)
	var d := Vector2(to.x - h.x, to.y - h.y)
	var step := d.limit_length(6.5)
	h.x += step.x
	h.y += step.y
	if absf(step.x) > 0.4:
		h.dir = 1 if step.x > 0.0 else -1
	h.st = "walk"
	h.t += 1
	h.z = 0.0

func _rush(i: int, input: int) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var pressed: int = input & ~int(m.old)
	m.old = input
	m.wait += 1
	if m.bum > 0:
		m.bum -= 1
		return
	if m.seat >= 0:
		m.since += 1
		return
	if pressed & (Kit.PUNCH | Kit.KICK | Kit.JUMP) and h.st in ["idle", "walk"]:
		for k in s.seats.size():
			var seat: Dictionary = s.seats[k]
			if absf(h.x - _seat_x(k)) > 44.0 or absf(h.y - MID.y) > 24.0:
				continue
			if seat.who.size() == 0 or seat.who.size() == 1 and seat.t < 7 and seat.fold == 0:
				m.wait = -1000 - k                      # wants this one; all of them are looked at together
				return
	var x: float = h.x
	Hero.step(h, input & ~(Kit.GUARD | Kit.JUMP))
	if h.st == "walk":
		h.x = clampf(x + (h.x - x) * RUN, 40.0, 920.0)

## Everybody who pressed on this tick: one sits, two on the same seat are one too many.
func _land() -> void:
	var first: bool = s.seats.all(func(k): return k.who.size() == 0)
	for k in s.seats.size():
		var seat: Dictionary = s.seats[k]
		for i in s.heroes.size():
			if s.me[i].wait != -1000 - k:
				continue
			s.me[i].wait = 0
			if seat.who.size() >= 2:
				continue
			seat.who.append(i)
			s.me[i].seat = k
			s.me[i].since = 0
			var h: Dictionary = s.heroes[i]
			h.x = _seat_x(k)
			h.y = MID.y
			h.st = "idle"
			h.t = 0
			h.blink = 0
			if seat.who.size() == 1:
				seat.t = 0
				_pay(i, 120 if first else 100)
				play("sit")
				s.hold = 2
				for q in [-1.0, 1.0]:
					s.dust.append({"x": h.x + 20.0 * q, "y": h.y + 4.0, "vx": 2.0 * q, "t": 0, "r": 8.0})
			else:                                       # the seat is not made for that: both get half
				seat.fold = 1
				play("creak")
				_pay(i, 50)
				s.me[seat.who[0]].points -= 50
				s.heroes[seat.who[0]].x = h.x - 17.0
				h.x += 17.0
				s.heroes[seat.who[0]].dir = 1
				h.dir = -1

func _blows() -> void:
	var blows := []
	for n in s.heroes.size():
		var i: int = (n + int(s.t)) % s.heroes.size()
		for j in s.heroes.size():
			if i == j or s.me[j].seat >= 0 or s.me[i].seat >= 0:
				continue
			var o: Dictionary = s.heroes[j]
			if Hero.touches(s.heroes[i], o, o.x, o.y, 22.0, 0.0, 170.0) != "":
				blows.append([i, j])
	for b in blows:
		var a: Dictionary = s.heroes[b[0]]
		if Hero.hurt(s.heroes[b[1]], 0, a.x, false) == "hit":
			s.heroes[b[1]].vx *= 1.7
			s.heroes[b[1]].blink = 20
			a.x = clampf(a.x - a.dir * 26.0, 40.0, 920.0)          # it costs him a step as well
			play("shove")
			s.pops.append({"x": (a.x + s.heroes[b[1]].x) * 0.5, "y": a.y - 130.0, "t": 0, "n": 0, "who": b[0]})
			s.hold = 2

func _part() -> void:
	for i in s.heroes.size():
		for j in i:
			if s.me[i].seat >= 0 or s.me[j].seat >= 0:
				continue
			var a: Dictionary = s.heroes[j]
			var b: Dictionary = s.heroes[i]
			if absf(a.x - b.x) < 40.0 and absf(a.y - b.y) < 16.0:
				var way := 1.0 if b.x > a.x or b.x == a.x and int(s.luck) % 2 == 0 else -1.0
				a.x -= way * 1.5
				b.x += way * 1.5

## Who has no seat pushes the row along the rail: he decides where it stands in the next round.
func _push(hands: Array) -> void:
	var sum := 0
	for i in s.heroes.size():
		if s.me[i].lost:
			sum += int(hands[i] & Kit.RIGHT != 0) - int(hands[i] & Kit.LEFT != 0)
	if sum != 0 and s.clock > 16:
		s.shift = clampf(s.shift + 3.4 * signi(sum), -150.0, 150.0)
		if s.clock % 8 == 0:
			play("rail")
	for i in s.heroes.size():
		if s.me[i].seat >= 0:
			var k: int = s.me[i].seat
			s.heroes[i].x = _seat_x(k) + (0.0 if s.seats[k].who.size() < 2 else -17.0 if s.seats[k].who[0] == i else 17.0)

# ---------------------------------------------------------------- the golden seat

func _golden(hands: Array) -> void:
	for i in s.heroes.size():
		var h: Dictionary = s.heroes[i]
		var m: Dictionary = s.me[i]
		var input: int = hands[i]
		var pressed: int = input & ~int(m.old)
		m.old = input
		if m.bum > 0:
			m.bum -= 1
			continue
		if pressed & (Kit.PUNCH | Kit.KICK | Kit.JUMP) and s.clock > 80:
			m.wait = -2000
			continue
		var x: float = h.x
		Hero.step(h, input & (Kit.LEFT | Kit.RIGHT | Kit.UP | Kit.DOWN))
		h.x = clampf(x + (h.x - x) * RUN, 40.0, 920.0)
	_part()
	if s.clock < 92:                                    # first the bus and its doors
		return
	var car: Dictionary = s.car
	car.x += car.v * (7.4 - 0.8 * minf(car.turn, 4.0))
	if s.clock % 9 == 0:
		play("rail")
	if car.v > 0.0 and car.x > 1010.0 or car.v < 0.0 and car.x < -50.0:
		car.v = -car.v
		car.turn += 1
	var near := -1
	for q in s.heroes.size():
		var i: int = (q + int(s.t)) % s.heroes.size()
		var far := absf(s.heroes[i].x - car.x)
		if s.me[i].wait != -2000:
			continue
		s.me[i].wait = 0
		s.me[i].bum = 44                            # missed: down on the floor
		if far < 40.0 and (near < 0 or far < absf(s.heroes[near].x - car.x)):
			near = i
	if near >= 0:
		car.on = near
		s.me[near].bum = 0
		s.heroes[near].x = car.x
		s.heroes[near].y = MID.y
		s.heroes[near].st = "idle"
		_pay(near, 200)
		s.hold = 5
		play("gold")
		_mode("ride")
	elif s.clock > 330:
		_mode("ride")

func _ride() -> void:
	var car: Dictionary = s.car
	if car.on >= 0:                                     # the others make room for the king, each on his own place
		var rest := range(s.heroes.size()).filter(func(i): return i != car.on)
		rest.sort_custom(func(a, b): return s.heroes[a].x < s.heroes[b].x)
		var places: Array = {1: [260.0], 2: [250.0, 710.0], 3: [170.0, 320.0, 700.0]}[rest.size()]
		for q in rest.size():
			var h: Dictionary = s.heroes[rest[q]]
			h.y = lerpf(h.y, 380.0, 0.07)
			h.x += clampf((places[q] - h.x) * 0.12, -6.5, 6.5)
			h.dir = 1 if h.x < 480.0 else -1
	if s.mode == "ride":
		if car.on >= 0:
			car.x = lerpf(car.x, 480.0, 0.09)           # it stops with its king in the middle of the tube
			s.heroes[car.on].x = car.x
		for i in s.heroes.size():
			s.me[i].bum = 0
			if i != car.on:
				Hero.step(s.heroes[i], 0)
		if s.clock == 34:
			_mode("end")
			var top := -1
			for m in s.me:
				top = maxi(top, m.points)
			for i in s.me.size():
				if s.me[i].points == top:
					s.best.append(i)
					if i != car.on:
						Hero.cheer(s.heroes[i])
			play("cheer")
		return
	for i in s.heroes.size():
		s.heroes[i].t += 1

func finished() -> bool:
	return s.mode == "end" and s.clock >= ENDING

# ---------------------------------------------------------------- the automatic players

func bot(p: int) -> int:
	return _think(p)

func _think(i: int) -> int:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var own: int = i * 97 + int(s.luck)
	var n: int = int(s.round) * 17 + own
	match s.mode:
		"walk":
			if s.clock == 60 + int(90.0 * Kit.noise(n + 8)) and Kit.noise(n + 9) < 0.12:
				return Kit.PUNCH
			return 0
		"rush":
			if m.seat >= 0 or m.bum > 0 or s.clock < 9 + int(18.0 * Kit.noise(n)):
				return 0
			var to := -1
			var least := 1e9
			for k in s.seats.size():
				if s.seats[k].who.size() > 0:
					continue
				var far := absf(_seat_x(k) - h.x) + 40.0 * Kit.noise(n + k)
				if far < least:
					least = far
					to = k
			if to < 0:
				return 0
			var x := _seat_x(to)
			if absf(x - h.x) < 14.0 + 26.0 * Kit.noise(n + 3) and absf(h.y - MID.y) < 20.0:
				return Kit.PUNCH if s.t % 2 == 0 else 0
			for j in s.heroes.size():
				var o: Dictionary = s.heroes[j]
				var ahead: float = (o.x - h.x) * h.dir
				if j != i and s.me[j].seat < 0 and ahead > 8.0 and ahead < 90.0 and absf(o.y - h.y) < 26.0 and o.blink == 0 and Kit.noise(n + int(s.clock / 14)) < 0.25:
					return Kit.PUNCH if s.t % 3 == 0 else 0
			return _go(h, Vector2(x, MID.y))
		"after":
			if m.lost and s.clock > 20:
				return Kit.LEFT if Kit.noise(n + 5) < 0.4 else Kit.RIGHT if Kit.noise(n + 5) > 0.6 else 0
		"gold":
			if s.clock < 86:
				return _go(h, Vector2(200.0 + 560.0 * Kit.noise(own + 40), MID.y + 26.0 * (Kit.noise(own + 41) - 0.5)))
			var turn: int = int(s.car.turn) * 7 + own
			var gap: float = (h.x - s.car.x) * s.car.v
			var early := 34.0 * (Kit.noise(turn + 2) + Kit.noise(turn + 6) - 1.0) * 2.0 + 14.0      # px before or behind the right moment
			if gap < early and gap > early - 9.0:
				return Kit.PUNCH
			if gap > 0.0 and gap < 300.0:
				return 0
			return _go(h, Vector2(s.car.x, MID.y)) if gap < -40.0 else 0
	return 0

func _go(h: Dictionary, to: Vector2) -> int:
	var out := 0
	if absf(to.x - h.x) > 6.0:
		out |= Kit.RIGHT if to.x > h.x else Kit.LEFT
	if absf(to.y - h.y) > 5.0:
		out |= Kit.DOWN if to.y > h.y else Kit.UP
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	_tube(c)
	_horn(c)
	_rail(c)
	var cold := Kit.span(s.clock, 0, 6) if s.mode == "rush" else 1.0 - Kit.span(s.clock, 0, 20) if s.mode == "after" else 0.0
	if cold > 0.0:
		c.draw_rect(Rect2(0, 0, Kit.W, Kit.H), Color(0.06, 0.08, 0.3, 0.34 * cold))
	var order := []
	for i in s.heroes.size():
		if s.me[i].seat < 0 and s.car.on != i:
			order.append([s.heroes[i].y, 0, i])
	for k in s.seats.size():
		order.append([MID.y + 1.0, 1, k])
	if s.mode in ["gold", "ride", "end"] and s.clock > (90 if s.mode == "gold" else -1):
		order.append([MID.y + 1.0, 2, 0])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for o in order:
		if o[1] == 0:
			_body(c, o[2])
		elif o[1] == 1:
			_seat(c, o[2])
		else:
			_gold_seat(c)
	for q in s.notes:
		_note(c, q)
	for d in s.dust:
		c.draw_circle(Vector2(d.x, d.y - 8.0 * d.t / 30.0), d.r * (0.6 + d.t / 30.0), Color(0.92, 0.95, 1.0, 0.55 * (1.0 - d.t / 30.0)))
	for p in s.pops:
		if p.n == 0:
			Kit.burst(c, Vector2(p.x, p.y), p.t, 56.0, Color("fff3c4"), int(p.x))
			continue
		var up := Kit.ease_out(Kit.span(p.t, 0, 22))
		Kit.text(c, "+%d" % p.n, Vector2(p.x, p.y - 30.0 * up), 24 + int(p.n / 14.0), Color(Hero.CLOTH[s.heroes[p.who].slot].lightened(0.4), 1.0 - Kit.span(p.t, 34, 50)))
	_front(c)
	if s.t < 100:
		for h in s.heroes:
			var tip := Vector2(h.x + 4.0 * h.dir, h.y - 200.0 - 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[h.slot])
	if s.mode == "after":                               # whoever has no seat may push: arrows in his colour
		for i in s.heroes.size():
			if s.me[i].lost and s.round < SEATS[s.heroes.size()].size() - 1:
				var col: Color = Hero.CLOTH[s.heroes[i].slot].lightened(0.2)
				var slide := 5.0 * sin(s.t * 0.25)
				for side in [-1.0, 1.0]:
					var at := Vector2(s.heroes[i].x + (46.0 + slide) * side, s.heroes[i].y - 206.0)
					Kit.shape(c, PackedVector2Array([at + Vector2(14 * side, 0), at + Vector2(-6 * side, -12), at + Vector2(-6 * side, 12)]), col)
	if s.mode == "end":
		for i in s.best:
			var h: Dictionary = s.heroes[i]
			Kit.burst(c, Vector2(h.x, h.y - 232.0), (s.t + i * 5) % 28, 48.0, Hero.CLOTH[h.slot].lightened(0.15), i)

## The tube seen from inside: rounded glass, white ribs, a line of light. The park shines through.
func _tube(c: CanvasItem) -> void:
	if s.mode in ["gold", "ride", "end"]:
		_bus(c)
	c.draw_rect(Rect2(0, 92, 960, 250), Color(0.72, 0.93, 1.0, 0.15))
	c.draw_rect(Rect2(0, 92, 960, 46), Color(0.85, 0.97, 1.0, 0.24))
	for q in 5:                                          # reflections
		var x := 40.0 + 210.0 * q
		c.draw_colored_polygon(PackedVector2Array([Vector2(x, 332), Vector2(x + 60, 118), Vector2(x + 92, 118), Vector2(x + 32, 332)]), Color(1, 1, 1, 0.09))
	for q in 7:                                          # the ribs
		var x := 0.0 + 160.0 * q
		var bend := (x - 480.0) * 0.05
		var line := PackedVector2Array([Vector2(x, 342), Vector2(x + bend, 250), Vector2(x + bend * 1.4, 170), Vector2(x + bend, 96)])
		c.draw_polyline(line, Kit.INK, 13.0)
		c.draw_polyline(line, Color("e9eef2"), 7.5)
		c.draw_polyline(PackedVector2Array([line[0] + Vector2(-2, 0), line[1] + Vector2(-2, 0), line[2] + Vector2(-2, 0), line[3] + Vector2(-2, 0)]), Color.WHITE, 2.5)
	c.draw_rect(Rect2(0, 82, 960, 18), Kit.INK)          # the roof with its light
	c.draw_rect(Rect2(0, 85, 960, 11), Color("cfd8de"))
	c.draw_rect(Rect2(0, 96, 960, 5), Color("fff7c9"))
	c.draw_rect(Rect2(0, 338, 960, 8), Kit.INK)
	c.draw_rect(Rect2(0, 340, 960, 4), Color("cfd8de"))
	# the floor: rubber with raised dots, a yellow edge at the back
	c.draw_rect(Rect2(0, 346, 960, 160), Color("5b6472"))
	c.draw_rect(Rect2(0, 346, 960, 9), Color("ffcf3a"))
	c.draw_rect(Rect2(0, 355, 960, 3), Kit.INK)
	for y in 7:
		for x in 25:
			var at := Vector2(18.0 + 40.0 * x + 20.0 * (y % 2), 370.0 + 20.0 * y)
			c.draw_rect(Rect2(at, Vector2(11, 4)), Color("6e7888"))
			c.draw_rect(Rect2(at + Vector2(0, 4), Vector2(11, 2)), Color("464e5c"))

## Only a narrow frame stands before the fighters: the glass never hides them.
func _front(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 504, 960, 36), Kit.INK)
	c.draw_rect(Rect2(0, 507, 960, 9), Color("e9eef2"))
	c.draw_rect(Rect2(0, 516, 960, 20), Color("8d98a6"))
	for q in 7:
		c.draw_circle(Vector2(0.0 + 160.0 * q, 526), 4.0, Kit.INK)
	for x in [2.0, 958.0]:                               # the two round ends
		c.draw_arc(Vector2(x + (150.0 if x < 480.0 else -150.0), 300), 268.0, PI * 0.72 if x < 480.0 else -PI * 0.28, PI * 1.28 if x < 480.0 else PI * 0.28, 30, Color(1, 1, 1, 0.22), 10.0)

func _horn(c: CanvasItem) -> void:
	var on: bool = s.mode == "walk"
	var puff := 1.0 + 0.12 * (1.0 - Kit.span(s.clock % 11, 0, 7)) if on else 0.92
	c.draw_line(Vector2(480, 98), Vector2(480, 118), Kit.INK, 9.0)
	for side in [-1.0, 1.0]:
		c.draw_set_transform(Vector2(480, 126), 0.42 * side, Vector2(side, 1) * puff)
		Kit.shape(c, PackedVector2Array([Vector2(2, -7), Vector2(24, -15), Vector2(24, 15), Vector2(2, 7)]), Color("c9d2d8"), 3.0)
		Kit.shape(c, PackedVector2Array([Vector2(24, -17), Vector2(30, -15), Vector2(30, 15), Vector2(24, 17)]), Color("8d98a6"), 3.0)
	c.draw_set_transform(Vector2.ZERO)
	Kit.disc(c, Vector2(480, 124), 8.0, SHELL)

func _note(c: CanvasItem, q: Dictionary) -> void:
	var col: Color = [Color("ffd23f"), Color("ff7a9c"), Color("7fe3ff")][q.kind]
	var fade: float = 1.0 - Kit.span(q.t, 66, 90) if q.fall == 0 else 1.0 - Kit.span(q.fall, 50, 70)
	var turn: float = 0.2 * sin(q.t * 0.12) if q.fall == 0 else minf(q.fall * 0.13, 1.5)
	c.draw_set_transform(Vector2(q.x, q.y - 8.0), turn, Vector2.ONE)
	for layer in 2:
		var ink := Color(Kit.INK, fade) if layer == 0 else Color(col, fade)
		var grow := 3.0 if layer == 0 else 0.0
		c.draw_circle(Vector2(-6, 6), 6.0 + grow, ink)
		c.draw_line(Vector2(-1, 6), Vector2(-1, -18), ink, 3.5 + grow * 1.6)
		c.draw_line(Vector2(-1, -17), Vector2(11, -11), ink, 4.5 + grow * 1.6)
	c.draw_set_transform(Vector2.ZERO)

func _rail(c: CanvasItem) -> void:
	var y := MID.y + 9.0
	c.draw_rect(Rect2(0, y, 960, 9), Kit.INK)
	c.draw_rect(Rect2(0, y + 2, 960, 3), Color("cfd8de"))
	for q in 16:
		c.draw_rect(Rect2(20.0 + 62.0 * q, y + 2, 7, 5), Color("39404c"))

## A folding seat on one leg, the colour of the buses. fold: 0 open, 1 shut.
func _chair(c: CanvasItem, x: float, col: Color, fold: float, dip: float) -> void:
	var y := MID.y + 8.0
	Kit.shadow(c, Vector2(x, y + 2.0), 66.0)
	Kit.box(c, Rect2(x - 17, y - 6, 34, 9), Color("8d98a6"))
	c.draw_line(Vector2(x, y - 5), Vector2(x, y - 40 + dip), Kit.INK, 13.0)
	c.draw_line(Vector2(x, y - 5), Vector2(x, y - 40 + dip), Color("cfd8de"), 7.0)
	c.draw_set_transform(Vector2(x, y - 44.0 + dip), 0.0, Vector2.ONE)
	Kit.shape(c, PackedVector2Array([Vector2(-27, 1), Vector2(-24, -52), Vector2(-14, -58), Vector2(14, -58), Vector2(24, -52), Vector2(27, 1)]), col, 3.5)
	c.draw_line(Vector2(-20, -47), Vector2(-22, -8), col.lightened(0.35), 4.0)
	c.draw_line(Vector2(-10, -44), Vector2(10, -44), col.darkened(0.35), 6.0)      # the slit for the hand
	var lip := lerpf(1.0, -0.9, fold)
	Kit.shape(c, PackedVector2Array([Vector2(-28, -3), Vector2(28, -3), Vector2(32, 13.0 * lip + 2.0), Vector2(-32, 13.0 * lip + 2.0)]), col.lightened(0.1), 3.5)
	c.draw_line(Vector2(-26, 2.0 * lip), Vector2(26, 2.0 * lip), col.lightened(0.4), 3.0)
	c.draw_set_transform(Vector2.ZERO)

func _seat(c: CanvasItem, k: int) -> void:
	var seat: Dictionary = s.seats[k]
	var x := _seat_x(k)
	var pop := 1.0
	if s.mode == "walk" and s.clock < 14 and s.round > 0:
		pop = Kit.overshoot(Kit.span(s.clock, 0, 14))
	var shut := Kit.overshoot(Kit.span(seat.fold, 34, 42)) if seat.fold > 0 else 0.0
	var dip := 7.0 * Kit.swell(Kit.span(seat.t, 0, 9)) if seat.who.size() > 0 else 40.0 * (1.0 - pop)
	if seat.fold > 0 and seat.fold < 34:
		x += sin(seat.fold * 1.6) * 2.2
		dip += 5.0
	_chair(c, x, SHELL, shut, dip)
	if seat.who.size() == 0 and s.mode == "rush":        # it is empty: it calls
		var glow := 0.5 + 0.5 * sin(s.t * 0.3)
		c.draw_set_transform(Vector2(x, MID.y + 8.0), 0.0, Vector2(1.0, 0.36))
		c.draw_arc(Vector2.ZERO, 44.0 + 5.0 * glow, 0, TAU, 32, Color("ffe36b"), 5.0)
		c.draw_set_transform(Vector2.ZERO)
	for i: int in seat.who:
		var h: Dictionary = s.heroes[i]
		if seat.fold < 34:
			var land := Kit.span(s.me[i].since, 0, 8)
			_sits(c, h, Vector2(h.x, MID.y + 8.0 - 47.0 + dip - 10.0 * Kit.swell(land)), 34.0, i, "stare" if seat.fold > 0 else "glad")
	if seat.fold >= 34:                                  # only the legs and the hands look out
		for q in 2:
			var h: Dictionary = s.heroes[seat.who[q]]
			var side := -1.0 if q == 0 else 1.0
			var kick := sin(s.t * 0.5 + q * 2.0) * 8.0
			var dark: Color = Hero.CLOTH[h.slot].darkened(0.35)
			for f in 2:
				var hip := Vector2(x + 14.0 * side, MID.y - 62.0)
				var foot := hip + Vector2((34.0 + 16.0 * f) * side, -52.0 + 22.0 * f + kick * (1.0 if f == 0 else -1.0))
				Kit.limb(c, hip, foot, 12.0, 8.0, dark)
				Kit.limb(c, foot, foot + Vector2(3.0 * side, -13), 8.0, 6.0, Hero.TRIM[h.slot])
			var hand := Vector2(x + 26.0 * side, MID.y - 24.0 + 3.0 * sin(s.t * 0.4))
			Kit.limb(c, Vector2(x + 12.0 * side, MID.y - 44.0), hand, 8.0, 7.0, Color("d9a074"))
			Kit.disc(c, hand, 10.0, Hero.TRIM[h.slot])
		_chair_front(c, x)

## The shut seat before the two of them.
func _chair_front(c: CanvasItem, x: float) -> void:
	var y := MID.y - 36.0
	Kit.shape(c, PackedVector2Array([Vector2(x - 27, y), Vector2(x - 25, y - 44), Vector2(x - 14, y - 50), Vector2(x + 14, y - 50), Vector2(x + 25, y - 44), Vector2(x + 27, y)]), SHELL.lightened(0.1), 3.5)
	c.draw_line(Vector2(x - 19, y - 40), Vector2(x - 21, y - 6), SHELL.lightened(0.45), 4.0)

## A fighter who sits: hip on the seat, knees bent, seen from the side. down: how far the feet are under the hip.
func _sits(c: CanvasItem, h: Dictionary, hip: Vector2, down: float, i: int, mood: String) -> void:
	var cloth: Color = Hero.CLOTH[h.slot]
	var trim: Color = Hero.TRIM[h.slot]
	var skin := Color("d9a074")
	var dark := cloth.darkened(0.35)
	var breath := 1.5 * sin(s.t * 0.09 + i)
	var glad: bool = i in s.best and s.mode == "end"
	c.draw_set_transform(hip, 0.0, Vector2(h.dir, 1))
	var chest := Vector2(-4, -48 + breath)
	var head := Vector2(3, -78 + breath)
	var swing := 5.0 * sin(s.t * 0.12 + i) if mood == "glad" else 0.0
	for f in 2:
		var knee := Vector2(36.0 + 6.0 * f, -4.0 + 4.0 * f)
		var foot := Vector2(36.0 + 7.0 * f + (swing if f == 1 else -swing), down)
		var tone := dark if f == 1 else dark.darkened(0.2)
		Kit.limb(c, Vector2(0, -4), knee, 14.0, 12.0, tone)
		Kit.limb(c, knee, foot, 11.0, 8.0, tone)
		Kit.limb(c, foot, foot + Vector2(14, 1), 8.0, 6.0, trim if f == 1 else trim.darkened(0.25))
	Kit.limb(c, Vector2(0, -4), chest, 16.0, 21.0, cloth)
	c.draw_line(Vector2(-15, -9), Vector2(15, -9), trim, 6.0)
	for q in 2:
		var wave := sin(s.t * 0.17) * 5.0
		var tail := PackedVector2Array([head + Vector2(-15, -5), head + Vector2(-29, 3 + q * 7 - wave * 0.4), head + Vector2(-41, 12 + q * 8 - wave)])
		c.draw_polyline(tail, Kit.INK, 8.0)
		c.draw_polyline(tail, trim, 4.0)
	Kit.limb(c, chest + Vector2(2, -12), head, 7.0, 7.0, skin)
	Kit.disc(c, head, 17.0, skin)
	c.draw_line(head + Vector2(-17, -5), head + Vector2(17, -7), trim, 7.0)
	var hand := Vector2(26, -22)
	if glad:
		hand = Vector2(24, -112 + 6.0 * sin(s.t * 0.26))
		var other := Vector2(-24, -110 - 6.0 * sin(s.t * 0.26))
		Kit.limb(c, chest + Vector2(-9, 0), other, 9.0, 8.0, skin.darkened(0.12))
		Kit.disc(c, other, 11.0, trim)
	elif mood == "floor":
		hand = Vector2(-24, -4)
	Kit.limb(c, chest + Vector2(6, 2), Kit.joint(chest + Vector2(6, 2), hand, 30.0, 30.0, -1.0), 10.0, 9.0, skin)
	Kit.limb(c, Kit.joint(chest + Vector2(6, 2), hand, 30.0, 30.0, -1.0), hand, 9.0, 8.0, skin)
	Kit.disc(c, hand, 11.0, trim)
	c.draw_set_transform(Vector2.ZERO)
	_eyes(c, hip + Vector2(head.x * h.dir, head.y), h.dir, i, "glad" if glad else mood)
	if s.players == 1 and i > 0:
		_things(c, h, hip + Vector2(head.x * h.dir, head.y), hip + Vector2(hand.x * h.dir, hand.y), i)

func _eyes(c: CanvasItem, head: Vector2, dir: float, i: int, mood: String) -> void:
	if s.players == 1 and i == 3:                        # he sleeps, always
		for q in 2:
			var e := head + Vector2((3.0 + 10.0 * q) * dir, 1.0)
			c.draw_arc(e + Vector2(0, -2), 4.0, 0.2, PI - 0.2, 8, Kit.INK, 2.6)
		for q in 2:
			var v := fmod(s.t * 0.012 + q * 0.5, 1.0)
			Kit.text(c, "z", head + Vector2((16.0 + 22.0 * v) * dir, -18.0 - 40.0 * v), 16 + int(14.0 * v), Color(1, 1, 1, 1.0 - v))
		return
	for q in 2:
		var e := head + Vector2((3.0 + 10.0 * q) * dir, 1.0)
		if mood == "glad":
			c.draw_arc(e + Vector2(0, 2), 4.2, PI, TAU, 8, Kit.INK, 2.8)
			continue
		var r := 5.0 if mood in ["stare", "hunt"] else 3.8
		c.draw_circle(e, r + 1.6, Kit.INK)
		c.draw_circle(e, r, Color.WHITE)
		c.draw_circle(e + Vector2((2.2 if mood != "sad" else 0.6) * dir, 0.0 if mood != "sad" else 1.6), 1.9, Kit.INK)
	var mouth := head + Vector2(10.0 * dir, 9.0)
	if mood == "glad":
		c.draw_arc(mouth + Vector2(-2.0 * dir, -3), 5.0, 0.2, PI - 0.2, 8, Kit.INK, 2.6)
	elif mood == "sad":
		c.draw_arc(mouth + Vector2(-2.0 * dir, 3), 4.0, PI, TAU, 8, Kit.INK, 2.4)
	elif mood == "stare":
		c.draw_circle(mouth, 2.6, Kit.INK)

func _body(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	if m.bum > 0:                                        # on the floor, with stars
		Kit.shadow(c, Vector2(h.x, h.y), 96.0)
		var hop := 12.0 * Kit.swell(Kit.span(46 - int(m.bum), 0, 9))
		_sits(c, h, Vector2(h.x, h.y - 14.0 - hop), 6.0, i, "floor")
		for q in 3:
			var a: float = s.t * 0.13 + TAU * q / 3.0
			var at := Vector2(h.x + cos(a) * 26.0, h.y - 122.0 + sin(a) * 8.0)
			c.draw_circle(at, 5.5, Kit.INK)
			c.draw_circle(at, 3.5, Color("ffe36b"))
		return
	var show := h.duplicate()
	Hero.draw(c, show, s.t)
	var p: Dictionary = Hero._pose(show, s.t)
	var head := Vector2(show.x + p.head.x * show.dir, show.y - show.z - p.head.y)
	var mood := "calm"
	if s.mode == "rush" or s.mode == "gold":
		mood = "hunt"
	elif m.lost or s.mode in ["ride", "end"] and not i in s.best:
		mood = "sad"
	elif i in s.best:
		mood = "glad"
	if h.blink == 0 or (h.blink / 3) % 2 == 0:
		_eyes(c, head, show.dir, i, mood)
		if s.players == 1 and i > 0:
			_things(c, h, head, Vector2(show.x + p.hand_a.x * show.dir, show.y - show.z - p.hand_a.y), i)

## The three passengers of the piece: shopping bags, headphones, and a hat over the eyes of the one who sleeps.
func _things(c: CanvasItem, h: Dictionary, head: Vector2, hand: Vector2, i: int) -> void:
	var dir: float = h.dir
	if i == 1:
		Kit.disc(c, head + Vector2(-9.0 * dir, -17), 11.0, Color("b9b2c2"))         # her bun
		for q in 2:
			var swing := 4.0 * sin(s.t * 0.2 + q)
			var at := hand + Vector2(-10.0 * dir + 16.0 * q * dir + swing, 12.0)
			c.draw_arc(at, 9.0, PI, TAU, 8, Kit.INK, 3.0)
			Kit.shape(c, PackedVector2Array([at + Vector2(-14, 0), at + Vector2(14, 0), at + Vector2(16, 36), at + Vector2(-16, 36)]), [Color("f3d27a"), Color("7fd6b0")][q], 3.0)
			if q == 1:                                   # a loaf looks out
				Kit.limb(c, at + Vector2(3, 0), at + Vector2(9, -18), 5.0, 5.0, Color("d8964a"), 2.5)
	elif i == 2:
		c.draw_arc(head, 21.0, PI * 1.06, PI * 1.94, 16, Kit.INK, 8.0)
		c.draw_arc(head, 21.0, PI * 1.06, PI * 1.94, 16, Color("ff5f8f"), 4.0)
		Kit.limb(c, head + Vector2(-4.0 * dir, -3), head + Vector2(-4.0 * dir, 6), 8.0, 8.0, Color("ff5f8f"), 3.0)
	else:
		Kit.shape(c, PackedVector2Array([head + Vector2(-26, -7), head + Vector2(26, -7), head + Vector2(15, -13), head + Vector2(13, -27), head + Vector2(-13, -27), head + Vector2(-15, -13)]), Color("6b5a8c"), 3.0)
		c.draw_line(head + Vector2(-14, -14), head + Vector2(14, -14), Color("ffd23f"), 4.0)

func _gold_seat(c: CanvasItem) -> void:
	var car: Dictionary = s.car
	if car.x < -80.0 or car.x > 1040.0:
		return
	var glow := 0.5 + 0.5 * sin(s.t * 0.25)
	for q in 9:
		var a: float = TAU * q / 9.0 + s.t * 0.03
		var at := Vector2(car.x, MID.y - 66.0)
		c.draw_line(at + Vector2(cos(a), sin(a)) * 50.0, at + Vector2(cos(a), sin(a)) * (76.0 + 9.0 * glow), Color(1.0, 0.92, 0.45, 0.6), 6.0)
	if s.mode == "gold":                                 # wind behind it
		for q in 5:
			var y := MID.y - 20.0 - 24.0 * q
			c.draw_line(Vector2(car.x - car.v * 44.0, y), Vector2(car.x - car.v * (90.0 + 40.0 * Kit.noise(q + int(s.t / 4))), y), Color(1, 1, 1, 0.6), 4.0)
	_chair(c, car.x, Color("ffc928"), 0.0, 0.0)
	for q in 3:                                          # a small crown on the back
		Kit.disc(c, Vector2(car.x - 14.0 + 14.0 * q, MID.y - 97.0), 4.5, Color("ff5f8f") if q == 1 else Color("7fe3ff"), 2.5)
	for side in [-1.0, 1.0]:
		var w := Vector2(car.x + 13.0 * side, MID.y + 10.0)
		Kit.disc(c, w, 7.0, Color("39404c"), 2.5)
		c.draw_line(w, w + Vector2(cos(car.x * 0.14), sin(car.x * 0.14)) * 6.0, Color("cfd8de"), 2.5)
	if car.on >= 0:
		var h: Dictionary = s.heroes[car.on]
		_sits(c, h, Vector2(car.x, MID.y - 39.0), 34.0, car.on, "glad")

## The long red bus behind the glass. No numbers, no names.
func _bus(c: CanvasItem) -> void:
	var u := Kit.ease_out(Kit.span(s.clock, 0, 56)) if s.mode == "gold" else 1.0
	var x := lerpf(1000.0, -40.0, u)
	var jolt := 2.0 * sin(s.clock * 0.9) * (1.0 - Kit.span(s.clock, 50, 74)) if s.mode == "gold" else 0.0
	var red := Color("d5362f")
	c.draw_rect(Rect2(x - 4, 142 + jolt, 1060, 192), Kit.INK)
	c.draw_rect(Rect2(x, 146 + jolt, 1052, 184), red)
	c.draw_rect(Rect2(x, 146 + jolt, 1052, 12), red.lightened(0.3))
	c.draw_rect(Rect2(x, 290 + jolt, 1052, 40), red.darkened(0.22))
	c.draw_rect(Rect2(x, 284 + jolt, 1052, 7), Color("fff4e0"))
	var open := Kit.ease_io(Kit.span(s.clock, 60, 82)) if s.mode == "gold" else 1.0
	for q in 9:
		var wx := x + 18.0 + 116.0 * q
		if q in [2, 6]:                                  # the doors slide apart
			c.draw_rect(Rect2(wx, 164 + jolt, 100, 166), Kit.INK)
			c.draw_rect(Rect2(wx + 4, 168 + jolt, 92, 162), Color("fff0b8"))
			for side in 2:
				var dx: float = wx + 4.0 + 46.0 * side + (-40.0 if side == 0 else 40.0) * open
				c.draw_rect(Rect2(dx, 168 + jolt, 46, 162), Kit.INK)
				c.draw_rect(Rect2(dx + 3, 171 + jolt, 40, 156), Color("9adcf0"))
				c.draw_line(Vector2(dx + 10, 300 + jolt), Vector2(dx + 34, 190 + jolt), Color(1, 1, 1, 0.5), 5.0)
			continue
		c.draw_rect(Rect2(wx, 170 + jolt, 100, 96), Kit.INK)
		c.draw_rect(Rect2(wx + 4, 174 + jolt, 92, 88), Color("7cc4de"))
		c.draw_line(Vector2(wx + 14, 254 + jolt), Vector2(wx + 48, 182 + jolt), Color(1, 1, 1, 0.45), 9.0)
		if q % 2 == 1:                                   # somebody looks out and claps
			var hop := 3.0 * absf(sin(s.t * 0.2 + q))
			Kit.disc(c, Vector2(wx + 62, 226 + jolt - hop), 15.0, [Color("d9a074"), Color("7a4a30")][q % 4 / 2])
			Kit.limb(c, Vector2(wx + 62, 252 + jolt - hop), Vector2(wx + 62, 256 + jolt), 15.0, 17.0, [Color("ffd23f"), Color("35b6e8")][q % 4 / 2])
			c.draw_circle(Vector2(wx + 57, 225 + jolt - hop), 2.0, Kit.INK)
			c.draw_circle(Vector2(wx + 66, 225 + jolt - hop), 2.0, Kit.INK)
	for q in 3:                                          # the bellows between the wagons
		c.draw_line(Vector2(x + 700.0 + 8.0 * q, 146 + jolt), Vector2(x + 700.0 + 8.0 * q, 330 + jolt), Color("39404c"), 4.0)

func make_sounds() -> Dictionary:
	var out := {
		"scratch": Synth.mix([Synth.tone(900, 120, 0.22, 0.4, "saw"), Synth.hiss(0.12, 0.4, 0.2)]),
		"bump": Synth.mix([Synth.tone(160, 60, 0.2, 0.6), Synth.hiss(0.1, 0.3, 0.5)]),
		"sit": Synth.mix([Synth.tone(240, 180, 0.1, 0.4, "triangle"), Synth.hiss(0.14, 0.3, 0.6)]),
		"creak": Synth.mix([Synth.tone(300, 420, 0.5, 0.2, "saw", 0.1), Synth.tone(212, 310, 0.5, 0.15, "saw", 0.1)]),
		"fold": Synth.mix([Synth.tone(500, 160, 0.12, 0.5, "square"), Synth.hiss(0.1, 0.6, 0.2), Synth.tone(110, 60, 0.2, 0.5)]),
		"shove": Synth.mix([Synth.tone(210, 80, 0.12, 0.5), Synth.hiss(0.06, 0.4, 0.3)]),
		"sad": Synth.after(Synth.tone(392, 370, 0.2, 0.2, "triangle"), Synth.tone(311, 280, 0.4, 0.2, "triangle"), 0.18),
		"rail": Synth.tone(620, 560, 0.05, 0.12, "square"),
		"bus": Synth.mix([Synth.tone(70, 48, 1.3, 0.4, "saw", 0.1), Synth.hiss(1.4, 0.3, 0.8), Synth.after(Synth.hiss(0.01, 0.01, 0.1), Synth.hiss(0.5, 0.5, 0.1), 1.0)]),
		"gold": Synth.after(Synth.tone(784, 784, 0.12, 0.28, "square"), Synth.after(Synth.tone(1047, 1047, 0.12, 0.28, "square"), Synth.tone(1568, 1568, 0.5, 0.28, "square"), 0.1), 0.1),
		"cheer": Synth.after(Synth.hiss(1.2, 0.18, 0.5), Synth.mix([Synth.tone(523, 523, 0.7, 0.2, "square"), Synth.tone(784, 784, 0.7, 0.18, "square")]), 0.1),
	}
	var tones := [392.0, 440.0, 494.0, 523.0, 587.0, 659.0, 784.0]
	for q in 7:
		out["note_%d" % q] = Synth.mix([Synth.tone(tones[q], tones[q], 0.2, 0.22, "square", 0.01), Synth.tone(tones[q] * 0.25, tones[q] * 0.25, 0.14, 0.25, "triangle")])
	return out
