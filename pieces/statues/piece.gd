extends "res://kit/piece.gd"
## STATUES, a party game for one to four friends. The market square of Salvador, a drummer, and somebody made of stone.
## Storyboard
##   0 s     Half of the friends stand at the left bell, half at the right one, an arrow over each head. The drum begins.
##   Run     Hold the direction. Touch the bell on the other side: it swings, 100 points, and back again.
##   Stop    The drum, the light and the drummer stop. A third of a second later the statue opens one eye. Everybody hangs in
##           the air just as he was. Kick in that third of a second: he stands on one leg, and it counts double.
##   Eye     A narrow light falls out of the eye and wanders from one to the next. Who moves is caught: he jumps with fright and
##           slides back a piece. Who moves nothing gets 20.
##   Face    Punch makes a face at whoever stands near, but not while the eye is on you. He trembles, and has half a second to
##           hold guard, or he bursts out laughing and is caught.
##   Dove    She lands on the head of somebody frozen, turns round twice and sits down. Whoever keeps her still gets 30.
##   20 s    The last stop is long. An ant climbs up every leg: hold guard when it tickles.
##           Then the statue itself sneezes, falls off its base, and where it stood hangs a golden bell. The first one there
##           rings it for 150, and the whole market cheers.
const LAST := 1150              # after this tick the next stop is the long one
const GRACE := 22               # from the last beat to the open eye
const ENDING := 135
const BELLS := [62.0, 898.0]
const STONE := Vector2(480.0, 352.0)
const DRUM := Vector2(676.0, 360.0)
const RUN := 1.42
const LANES := {2: [400.0, 456.0], 3: [384.0, 430.0, 476.0], 4: [376.0, 410.0, 444.0, 480.0]}

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Statues", "city": "salvador", "seconds": 28, "versus": true, "players": 4}

func start() -> void:
	s.luck = rand_int(0, 9999)
	if s.players == 1:
		s.rival = 0
		s.heroes.append(Hero.make(1, 800.0, 420.0, -1))
	var n: int = s.heroes.size()
	s.me = []
	for i in n:
		var place: int = (i + int(s.luck)) % n
		var way := 1 if place % 2 == 0 else -1
		var h: Dictionary = s.heroes[i]
		h.x = (120.0 if way > 0 else 840.0) + (26.0 * (place / 2)) * way
		h.y = LANES[n][place]
		h.dir = way
		s.me.append({"way": way, "still": false, "leg": false, "old": 0, "out": 0, "slide": 0.0, "face": 0, "tease": 0, "by": -1, "guard": false, "held": 0, "laugh": 0,
			"points": 0, "stops": 0, "caught": 0})
	s.mode = "run"             # run, stop, sneeze, race, end
	s.clock = 0                # ticks in this mode
	s.long = rand_int(150, 210)
	s.slow = rand_int(0, 1) == 1       # does the drum grow slower before this stop?
	s.beat = 0
	s.next = 12
	s.stop_no = 0
	s.gaze = 480.0
	s.eye_on = 0
	s.ring = [99, 99]
	s.dove = {"on": -1, "t": 0, "st": "away", "x": 0.0, "y": 0.0}
	s.pops = []
	s.dust = []
	s.hold = 0
	s.gold = -1
	s.final = false
	s.best = []
	_count()

func _count() -> void:
	for i in s.players:
		s.score[i] = s.me[i].points
	if s.players == 1:
		s.rival = s.me[1].points

func _pay(i: int, n: int) -> void:
	s.me[i].points += n
	s.pops.append({"x": s.heroes[i].x, "y": s.heroes[i].y - 206.0, "t": 0, "n": n, "who": i})

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	for d in s.dust:
		d.t += 1
		d.x += d.vx
		d.vx *= 0.92
	s.dust = s.dust.filter(func(d): return d.t < 32)
	for q in 2:
		s.ring[q] = mini(int(s.ring[q]) + 1, 99)
	if s.hold > 0:
		s.hold -= 1
		return
	s.clock += 1
	match s.mode:
		"run":
			_music()
			if s.clock >= s.long:
				_mode("stop")
				s.stop_no += 1
				s.final = s.t > LAST
				s.long = 210 if s.final else rand_int(96, 132)
				s.eye_on = rand_int(0, s.heroes.size() - 1)
				for m in s.me:
					m.still = false
					m.leg = false
					m.guard = false
					m.held = 0
				play("stop")
				if s.stop_no % 2 == 0 and not s.final:
					s.dove = {"on": -1, "t": 0, "st": "wait", "x": 0.0, "y": 0.0}
		"stop":
			_stop()
			if s.clock >= s.long:
				_go_on()
		"sneeze":
			if s.clock == 34:
				play("sneeze")
				s.hold = 4
			if s.clock == 62:
				play("crash")
				for q in 12:
					s.dust.append({"x": STONE.x + rand_float(-90, 60), "y": STONE.y + 8.0, "vx": rand_float(-4, 4), "t": 0, "r": rand_float(8, 18)})
			if s.clock >= 70:
				_mode("race")
				play("gold")
		"race":
			_music()
			if s.clock > 150:
				_end()
		"end":
			pass
	var hands := []
	for i in s.heroes.size():
		hands.append(inputs[i] if i < s.players else _think(i))
	for i in s.heroes.size():
		_friend(i, hands[i])
	if s.mode == "race":
		_golden()
	if s.mode == "stop":
		_teases()
	_bird()
	_count()

func _mode(name: String) -> void:
	s.mode = name
	s.clock = 0

## The drum: a deep beat and two high ones. Before some stops it grows slower, before others not.
func _music() -> void:
	s.next -= 1
	if s.next > 0:
		return
	var left: int = int(s.long) - int(s.clock)
	var gap := 13
	if s.mode == "race":
		gap = 9
	elif s.slow and left < 80:
		gap = 13 + (80 - left) / 7
	s.next = gap
	s.beat += 1
	play("low" if s.beat % 4 == 1 else "high" if s.beat % 4 != 3 else "mid")

func _go_on() -> void:
	for i in s.me.size():
		var m: Dictionary = s.me[i]
		if m.out == 0 and m.laugh == 0:
			var quiet: bool = m.held < 40 or m.guard          # who hides behind his arms the whole time gets nothing
			if quiet:
				_pay(i, 40 if m.leg else 20)
			if s.dove.st == "sit" and s.dove.on == i:
				_pay(i, 30)
				play("coo")
		m.still = false
		m.face = 0
		m.tease = 0
		m.out = 0
		m.laugh = 0
		if s.heroes[i].st != "walk":
			s.heroes[i].st = "idle"
			s.heroes[i].t = 0
	if s.dove.st != "away":
		s.dove.st = "leave"
		s.dove.t = 0
	if s.final:
		_mode("sneeze")
	else:
		_mode("run")
		s.long = rand_int(140, 215)
		s.slow = rand_int(0, 2) > 0
		s.next = 1

func _open() -> bool:
	return s.mode == "stop" and s.clock > GRACE and s.clock < s.long

## The eye goes from one to the next and rests a little on each.
func _stop() -> void:
	if s.clock == GRACE:
		play("eye")
	if s.clock > GRACE:
		if (s.clock - GRACE) % 40 == 0:
			s.eye_on = (int(s.eye_on) + rand_int(1, maxi(s.heroes.size() - 1, 1))) % s.heroes.size()
		s.gaze = lerpf(s.gaze, s.heroes[s.eye_on].x, 0.09)
	if s.final and s.clock in [70, 130]:                 # the ant tickles everybody
		for m in s.me:
			if m.out == 0 and m.tease == 0:
				m.tease = 1
				m.by = -1
				m.guard = false

func _friend(i: int, input: int) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var pressed: int = input & ~int(m.old)
	m.old = input
	if absf(m.slide) > 0.4:                              # caught: he slides back a piece
		h.x = clampf(h.x + m.slide, 100.0, 860.0)
		m.slide *= 0.9
	if s.mode == "end":
		Hero.step(h, 0)
		return
	var dirs: int = input & (Kit.LEFT | Kit.RIGHT)
	if dirs == (Kit.LEFT | Kit.RIGHT):
		dirs = 0
	if s.mode in ["run", "race"]:
		_walk(h, dirs, RUN)
		if s.mode == "run":
			_bells(i)
		return
	if s.mode == "sneeze":                               # everybody stares; nobody starts too early
		Hero.step(h, 0)
		return
	m.face = maxi(int(m.face) - 1, 0)
	if m.laugh > 0:
		m.laugh += 1
	if m.out > 0:
		m.out += 1
		Hero.step(h, 0)
		return
	if s.clock <= GRACE:                                 # a third of a second to stop
		if dirs != 0:
			m.still = false
			m.leg = false
			_walk(h, dirs, RUN)
			_bells(i)
		else:
			if not m.still:                              # he stays just as he is, in the middle of the step
				m.still = true
				m.leg = h.st == "walk" and absf(sin(h.t * 0.24)) > 0.72
			if pressed & Kit.KICK:
				h.st = "kick"
				h.t = 12
				m.leg = true
				play("hup")
		return
	if not m.still or dirs != 0 or pressed & Kit.JUMP:
		_caught(i, 165.0)
		return
	if input & Kit.GUARD:
		m.held += 1
	if pressed & Kit.PUNCH and m.face == 0:
		m.face = 42
		play("face")
		if absf(s.gaze - h.x) < 70.0:                    # the eye was on him
			_caught(i, 165.0)
			return
		for j in s.heroes.size():
			var o: Dictionary = s.heroes[j]
			var n: Dictionary = s.me[j]
			if j != i and n.out == 0 and n.tease == 0 and absf(o.x - h.x) < 185.0:
				n.tease = 1
				n.by = i
				n.guard = false

## Holding a direction. The feet of the kit, but faster.
func _walk(h: Dictionary, dirs: int, much: float) -> void:
	if not h.st in ["idle", "walk"]:
		h.st = "idle"
	var x: float = h.x
	Hero.step(h, dirs)
	h.x = clampf(x + (h.x - x) * much, 60.0, 900.0)

## Somebody makes a face at him, or the ant arrives: guard, or he has to laugh.
func _teases() -> void:
	for i in s.me.size():
		var m: Dictionary = s.me[i]
		if m.tease == 0 or m.out > 0:
			continue
		m.tease += 1
		if m.old & Kit.GUARD:
			m.guard = true
			if m.tease > 12:
				m.tease = 0
			continue
		if m.tease > (24 if m.leg else 32):
			var by: int = m.by
			m.tease = 0
			m.laugh = 1
			if by >= 0:
				_pay(by, 30)
			play("laugh")
			_caught(i, 80.0)

func _caught(i: int, far: float) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	m.out = 1
	m.still = false
	m.leg = false
	m.tease = 0
	m.caught += 1
	m.slide = -m.way * far * 0.1
	h.st = "hurt"
	h.t = 0
	h.vx = 0.0
	s.hold = 3
	s.eye_on = i
	s.gaze = h.x
	for q in 4:
		s.dust.append({"x": h.x, "y": h.y, "vx": rand_float(-3, 3), "t": 0, "r": rand_float(6, 11)})
	if s.dove.on == i and s.dove.st != "away":
		s.dove.st = "leave"
		s.dove.t = 0
	play("caught")

func _bells(i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	if m.way > 0 and h.x > BELLS[1] - 48.0 or m.way < 0 and h.x < BELLS[0] + 48.0:
		var q := 1 if m.way > 0 else 0
		s.ring[q] = 0
		m.way = -m.way
		_pay(i, 100)
		play("bell")

## The race: the golden bell hangs where the statue stood.
func _golden() -> void:
	var first := -1
	for k in s.heroes.size():
		var i: int = (k + int(s.t)) % s.heroes.size()
		if absf(s.heroes[i].x - STONE.x) < 26.0 and (first < 0 or absf(s.heroes[i].x - STONE.x) < absf(s.heroes[first].x - STONE.x)):
			first = i
	if first >= 0:
		s.gold = first
		_pay(first, 150)
		s.hold = 5
		play("bell")
		play("gold")
		_end()

func _end() -> void:
	_mode("end")
	var top := -1
	for m in s.me:
		top = maxi(top, m.points)
	for i in s.me.size():
		if s.me[i].points == top:
			s.best.append(i)
			Hero.cheer(s.heroes[i])
	play("cheer")

func finished() -> bool:
	return s.mode == "end" and s.clock >= ENDING

func _bird() -> void:
	var d: Dictionary = s.dove
	d.t += 1
	match d.st:
		"wait":                                          # she takes somebody who stands quite still, not always the same one
			if s.clock == GRACE + 8:
				var from := rand_int(0, s.heroes.size() - 1)
				for k in s.heroes.size():
					var i: int = (k + from) % s.heroes.size()
					if d.on < 0 and s.me[i].still and s.me[i].out == 0:
						d.on = i
				d.st = "come" if d.on >= 0 else "away"
				d.t = 0
		"come":
			if d.t >= 34:
				d.st = "sit"
				d.t = 0
				play("coo")
		"leave":
			if d.t > 60:
				d.st = "away"

# ---------------------------------------------------------------- the automatic players

func bot(p: int) -> int:
	return _think(p)

func _think(i: int) -> int:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var own: int = i * 97 + int(s.luck)
	var on: int = Kit.RIGHT if m.way > 0 else Kit.LEFT
	var n: int = int(s.stop_no) * 13 + own
	match s.mode:
		"run":
			if s.t < 8 + int(14.0 * Kit.noise(own)):
				return 0
			if s.stop_no > 0 and s.clock < 5 + int(13.0 * Kit.noise(n + 4)):
				return 0
			return on
		"race":
			if s.clock < 6 + int(16.0 * Kit.noise(own + 9)) or absf(h.x - STONE.x) < 6.0:
				return 0
			return Kit.RIGHT if h.x < STONE.x else Kit.LEFT
		"stop":
			if m.out > 0:
				return 0
			var late := 6 + int(18.0 * Kit.noise(n))          # now and then too late
			if i >= s.players:                                # the rival of the piece takes one more step
				late = 12 + int(20.0 * Kit.noise(n))
			if s.clock < late:
				return on
			if s.clock < GRACE:
				return Kit.KICK if s.clock == late + 2 and Kit.noise(n + 1) < 0.4 else 0
			if m.tease > 7 + int(29.0 * Kit.noise(n + int(m.by) * 5 + 2)):
				return Kit.GUARD
			if s.clock == GRACE + 12 + int(60.0 * Kit.noise(n + 3)) and Kit.noise(n + 5) < 0.75 and absf(s.gaze - h.x) > 95.0:
				for j in s.heroes.size():
					if j != i and s.me[j].out == 0 and absf(s.heroes[j].x - h.x) < 170.0:
						return Kit.PUNCH
	return 0

# ---------------------------------------------------------------- drawing

func _dark() -> float:
	return Kit.span(s.clock, 0, 8) if s.mode == "stop" else 1.0 - Kit.span(s.clock, 0, 14) if s.mode in ["run", "sneeze"] and s.t > 20 else 0.0

func draw(c: CanvasItem) -> void:
	var dark := _dark()
	if dark > 0.0:
		c.draw_rect(Rect2(0, 0, Kit.W, Kit.H), Color(0.07, 0.04, 0.26, 0.46 * dark))
	_drummer(c)
	for q in 2:
		_bell(c, q)
	_statue(c)
	for i in s.heroes.size():                             # where he has to go
		if s.mode in ["run", "stop"]:
			_way(c, i)
	if _open():
		_beam(c)
	var order := range(s.heroes.size())
	order.sort_custom(func(a, b): return s.heroes[a].y < s.heroes[b].y)
	for i: int in order:
		_body(c, i)
	for d in s.dust:
		c.draw_circle(Vector2(d.x, d.y - 10.0 * d.t / 32.0), d.r * (0.6 + d.t / 32.0), Color(0.93, 0.78, 0.6, 0.6 * (1.0 - d.t / 32.0)))
	_draw_dove(c)
	for p in s.pops:
		var up := Kit.ease_out(Kit.span(p.t, 0, 22))
		var col: Color = Hero.CLOTH[s.heroes[p.who].slot].lightened(0.4)
		Kit.text(c, "+%d" % p.n, Vector2(p.x, p.y - 30.0 * up), 22 + int(p.n / 10.0), Color(col, 1.0 - Kit.span(p.t, 34, 50)))
	if s.t < 100:
		for h in s.heroes:
			var tip := Vector2(h.x + 4.0 * h.dir, h.y - 196.0 - 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[h.slot])
	if s.mode == "end":
		for i in s.best:
			var h: Dictionary = s.heroes[i]
			Kit.burst(c, Vector2(h.x, h.y - 238.0), (s.t + i * 5) % 28, 48.0, Hero.CLOTH[h.slot].lightened(0.15), i)
		for q in 40:                                      # paper from the windows
			var v := fmod(s.clock * 0.008 + Kit.noise(q), 1.0)
			var at := Vector2(Kit.noise(q + 90) * 960.0 + 20.0 * sin(v * 9.0 + q), v * 540.0)
			c.draw_set_transform(at, s.clock * 0.1 + q, Vector2(1.0, 0.5 + 0.5 * sin(s.clock * 0.15 + q)))
			c.draw_rect(Rect2(-6, -4, 12, 8), [Color("ffd23f"), Color("e8495f"), Color("35b6e8"), Color("8ddf5a")][q % 4])
		c.draw_set_transform(Vector2.ZERO)

## Small arrows on the stones in front of him, in his colour.
func _way(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var col: Color = Hero.CLOTH[h.slot]
	for q in 3:
		var v := fmod(s.t * 0.03 + q / 3.0, 1.0) if s.mode == "run" else q / 3.0
		var x: float = h.x + m.way * (52.0 + 66.0 * v)
		if x < 40.0 or x > 920.0:
			continue
		var fade := Kit.swell(v) * 0.85 + 0.1
		c.draw_polyline(PackedVector2Array([Vector2(x - 7.0 * m.way, h.y - 7), Vector2(x + 6.0 * m.way, h.y), Vector2(x - 7.0 * m.way, h.y + 7)]), Color(Kit.INK, fade * 0.7), 9.0)
		c.draw_polyline(PackedVector2Array([Vector2(x - 7.0 * m.way, h.y - 7), Vector2(x + 6.0 * m.way, h.y), Vector2(x - 7.0 * m.way, h.y + 7)]), Color(col.lightened(0.2), fade), 5.0)

func _body(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var show := h.duplicate()
	var frozen: bool = s.mode == "stop" and m.still and m.out == 0
	if frozen:
		if m.old & Kit.GUARD and m.held > 0:
			show.st = "guard"
		show.x += sin(s.t * 1.3 + i) * (3.0 if m.tease > 0 else 1.4 if m.leg else 0.0)
		if m.leg:                                         # a slow fight for the balance
			show.x += 3.0 * sin(s.clock * 0.13 + i)
	if m.laugh > 0:
		show.y -= 5.0 * absf(sin(s.t * 0.55))
	Hero.draw(c, show, 0 if frozen else s.t)
	var p: Dictionary = Hero._pose(show, 0 if frozen else s.t)
	var head := Vector2(show.x + p.head.x * show.dir, show.y - show.z - p.head.y)
	_face(c, head, show.dir, i, frozen)
	if m.tease > 0:                                       # quick: guard
		var v := Kit.span(m.tease, 0, 24 if m.leg else 32)
		var at := head + Vector2(0, -42)
		Kit.text(c, "!", at + Vector2(sin(s.t * 1.7) * 2.0, 0), 34 + int(10.0 * v), Color("ffe36b").lerp(Color("ff4a3d"), v))
	if frozen and s.final and m.tease > 0 and m.by < 0 or frozen and s.final and s.clock < 130:
		_ant(c, show, Kit.span(s.clock, 20, 130))

func _face(c: CanvasItem, head: Vector2, dir: float, i: int, frozen: bool) -> void:
	var m: Dictionary = s.me[i]
	if m.face > 0:                                        # eyes in two directions, and the tongue
		var r := 8.0 * Kit.overshoot(Kit.span(42 - int(m.face), 0, 6))
		for q in 2:
			var e := head + Vector2((2.0 + 13.0 * q) * dir, -3.0 + 3.0 * q)
			c.draw_circle(e, r + 2.0, Kit.INK)
			c.draw_circle(e, r, Color.WHITE)
			c.draw_circle(e + Vector2(cos(s.t * 0.4 + q * 2.6), sin(s.t * 0.4 + q * 2.6)) * 3.5, 2.8, Kit.INK)
		var a := head + Vector2(12.0 * dir, 9.0)
		var b := a + Vector2(10.0 * dir + 4.0 * sin(s.t * 0.7), 15.0)
		Kit.limb(c, a, b, 5.0, 6.0, Color("ff6f8a"), 2.5)
		for w in 2:                                       # hands at the ears
			var from := head + Vector2(-20.0 * dir + 38.0 * w * dir, -8.0)
			for f in 3:
				var tip := from + Vector2((f - 1) * 6.0, -15.0 - 3.0 * sin(s.t * 0.8 + f))
				c.draw_line(from, tip, Kit.INK, 7.0)
				c.draw_line(from, tip, Color("d9a074"), 3.6)
		return
	var wide := 1.0
	if m.out > 0 and m.laugh == 0:
		wide = 1.6
	elif frozen:
		wide = 1.25
	for q in 2:
		var e := head + Vector2((3.0 + 10.0 * q) * dir, 1.0)
		if m.laugh > 0 or i in s.best:
			c.draw_arc(e + Vector2(0, 2), 4.4, PI, TAU, 8, Kit.INK, 2.8)
			if m.laugh > 0:
				c.draw_circle(e + Vector2(-7.0 * dir + 14.0 * q * dir, 4.0 + fmod(s.t * 0.7 + q * 5, 12.0)), 3.2, Color("8fe3ff"))
			continue
		c.draw_circle(e, 3.8 * wide + 1.6, Kit.INK)
		c.draw_circle(e, 3.8 * wide, Color.WHITE)
		var see := Vector2(dir, 0)
		if frozen:                                        # only the eyes move: they look up at the statue
			see = (STONE + Vector2(0, -190) - e).normalized()
		c.draw_circle(e + see * 1.8, 1.8, Kit.INK)
	var mouth := head + Vector2(10.0 * dir, 9.0)
	if m.laugh > 0 or i in s.best:
		c.draw_circle(mouth, 6.5, Kit.INK)
		c.draw_circle(mouth + Vector2(0, 1), 4.2, Color("e8495f"))
	elif m.tease > 0:                                     # lips pressed together, cheeks full
		c.draw_circle(mouth + Vector2(-2.0 * dir, 0), 5.0 + sin(s.t * 1.1), Color("e88a6a"))
		c.draw_line(mouth + Vector2(-3, 0), mouth + Vector2(4, 0), Kit.INK, 2.6)
	elif frozen:
		c.draw_line(mouth + Vector2(-3, 0), mouth + Vector2(3, 0), Kit.INK, 2.2)

func _ant(c: CanvasItem, h: Dictionary, u: float) -> void:
	var at := Vector2(h.x + (10.0 - 12.0 * u) * h.dir + 6.0 * sin(u * 30.0), h.y - 10.0 - 110.0 * u)
	for q in 3:
		var p := at + Vector2(0, 6.0 * q)
		for w in [-1.0, 1.0]:
			c.draw_line(p, p + Vector2(w * (8.0 + 2.0 * sin(s.t * 0.9 + q)), -2.0 + 2.0 * q), Kit.INK, 2.0)
	for q in 3:
		c.draw_circle(at + Vector2(0, 6.0 * q), 4.2 if q != 1 else 3.2, Kit.INK)
		c.draw_circle(at + Vector2(-0.6, 6.0 * q - 0.6), 2.6 if q != 1 else 1.8, Color("b3402a"))
	c.draw_line(at, at + Vector2(-5, -7), Kit.INK, 1.6)
	c.draw_line(at, at + Vector2(5, -7), Kit.INK, 1.6)

## The narrow light out of the open eye: where it falls, nobody may make a face.
func _beam(c: CanvasItem) -> void:
	var u := Kit.ease_out(Kit.span(s.clock, GRACE, GRACE + 10)) * (1.0 - Kit.span(s.clock, s.long - 8, s.long))
	var eye := STONE + Vector2(_look() * 3.0 + 8.0, -205.0)
	var foot := Vector2(s.gaze, 440.0)
	c.draw_colored_polygon(PackedVector2Array([eye + Vector2(-3, 0), eye + Vector2(3, 0), foot + Vector2(70, 0), foot + Vector2(-70, 0)]), Color(1.0, 0.95, 0.62, 0.2 * u))
	c.draw_set_transform(foot, 0.0, Vector2(1.0, 0.62))
	c.draw_circle(Vector2.ZERO, 70.0, Color(1.0, 0.95, 0.62, 0.26 * u))
	c.draw_arc(Vector2.ZERO, 70.0, 0, TAU, 40, Color(1.0, 0.97, 0.75, 0.7 * u), 3.0)
	c.draw_set_transform(Vector2.ZERO)

func _look() -> float:
	return clampf((s.gaze - STONE.x) / 200.0, -1.0, 1.0)

## A very serious gentleman of stone, with a hat. Nobody known.
func _statue(c: CanvasItem) -> void:
	var stone := Color("a9a3b4")
	var dim := Color("7d778c")
	var lit := Color("d2cddb")
	var fallen: bool = s.mode in ["race", "end"] or s.mode == "sneeze" and s.clock > 46
	Kit.shadow(c, STONE + Vector2(0, 4), 170.0)
	# the base
	Kit.shape(c, PackedVector2Array([STONE + Vector2(-52, 6), STONE + Vector2(-46, -52), STONE + Vector2(46, -52), STONE + Vector2(52, 6)]), dim, 3.5)
	c.draw_colored_polygon(PackedVector2Array([STONE + Vector2(-46, 2), STONE + Vector2(-41, -48), STONE + Vector2(4, -48), STONE + Vector2(2, 2)]), stone)
	Kit.box(c, Rect2(STONE.x - 56, STONE.y - 62, 112, 12), stone)
	c.draw_line(STONE + Vector2(-54, -60), STONE + Vector2(54, -60), lit, 3.0)
	Kit.box(c, Rect2(STONE.x - 60, STONE.y - 2, 120, 12), stone)
	for q in 4:                                           # moss and cracks
		c.draw_circle(STONE + Vector2(-42 + q * 27, 4), 5.0 + 2.0 * (q % 2), Color("6f8f4e"))
	c.draw_polyline(PackedVector2Array([STONE + Vector2(16, -48), STONE + Vector2(22, -34), STONE + Vector2(14, -22), STONE + Vector2(20, -8)]), Kit.INK, 2.0)
	if s.mode in ["race", "end"]:
		_gold_bell(c)
	var at := STONE + Vector2(0, -62)
	var turn := 0.0
	if s.mode == "sneeze":                                # ah, ah: he leans back, then bows with the whole body
		var back := Kit.ease_io(Kit.span(s.clock, 4, 32))
		turn = -0.16 * back
		if s.clock > 33:
			turn = lerpf(-0.16, 0.3, Kit.ease_out(Kit.span(s.clock, 33, 38)))
	if fallen:
		var u := Kit.ease_in(Kit.span(s.clock, 46, 62)) if s.mode == "sneeze" else 1.0
		turn = lerpf(0.3, 1.5, u)
		at = at.lerp(STONE + Vector2(62, -14), u)
	c.draw_set_transform(at, turn, Vector2.ONE)
	var draw_leg := [Vector2(-13, 0), Vector2(13, 0)]
	for f: Vector2 in draw_leg:                           # trousers, shoes
		Kit.limb(c, Vector2(f.x * 0.8, -52), f + Vector2(0, -6), 12.0, 9.0, dim if f.x > 0 else stone, 3.0)
		Kit.limb(c, f + Vector2(-3, -4), f + Vector2(9, -4), 6.0, 5.0, dim, 3.0)
	Kit.shape(c, PackedVector2Array([Vector2(-27, -42), Vector2(-25, -98), Vector2(-14, -110), Vector2(14, -110), Vector2(25, -98), Vector2(27, -42), Vector2(5, -48), Vector2(0, -38), Vector2(-5, -48)]), stone, 3.5)   # the coat
	c.draw_colored_polygon(PackedVector2Array([Vector2(8, -106), Vector2(22, -96), Vector2(24, -46), Vector2(10, -50)]), dim)
	c.draw_line(Vector2(-21, -96), Vector2(-23, -48), lit, 4.0)
	c.draw_line(Vector2(0, -106), Vector2(0, -44), Kit.INK, 2.0)
	for q in 3:
		c.draw_circle(Vector2(5, -92 + q * 15), 2.4, Kit.INK)
	Kit.limb(c, Vector2(-23, -98), Vector2(-33, -68), 8.0, 7.0, stone, 3.0)       # one hand on the lapel, one on a stick
	Kit.limb(c, Vector2(-33, -68), Vector2(-10, -78), 7.0, 6.0, stone, 3.0)
	Kit.limb(c, Vector2(23, -98), Vector2(36, -70), 8.0, 7.0, dim, 3.0)
	Kit.limb(c, Vector2(36, -70), Vector2(38, -50), 7.0, 6.0, dim, 3.0)
	c.draw_line(Vector2(39, -52), Vector2(41, 0), Kit.INK, 8.0)
	c.draw_line(Vector2(39, -52), Vector2(41, 0), lit, 4.0)
	# the head
	var head := Vector2(0, -132)
	Kit.limb(c, Vector2(0, -112), head, 8.0, 8.0, dim, 3.0)
	Kit.shape(c, PackedVector2Array([head + Vector2(-18, -14), head + Vector2(18, -14), head + Vector2(20, 6), head + Vector2(12, 20), head + Vector2(-12, 20), head + Vector2(-20, 6)]), stone, 3.5)
	c.draw_line(head + Vector2(-14, -8), head + Vector2(-15, 6), lit, 4.0)
	Kit.shape(c, PackedVector2Array([head + Vector2(-31, -13), head + Vector2(31, -13), head + Vector2(26, -19), head + Vector2(-26, -19)]), dim, 3.0)     # the hat
	Kit.shape(c, PackedVector2Array([head + Vector2(-17, -19), head + Vector2(-15, -40), head + Vector2(15, -40), head + Vector2(17, -19)]), stone, 3.0)
	c.draw_line(head + Vector2(-16, -23), head + Vector2(16, -23), Kit.INK, 4.0)
	var look := _look()
	var glare := _open()
	for q in 2:
		var e := head + Vector2(-8.0 + 16.0 * q, -1.0)
		c.draw_line(e + Vector2(-6, -7 + 3 * q * 0), e + Vector2(6, -7), Kit.INK, 3.5)       # stern eyebrows
		if glare and q == 1:
			var r := 7.0 * Kit.overshoot(Kit.span(s.clock, GRACE, GRACE + 7))
			c.draw_circle(e, r + 2.5, Kit.INK)
			c.draw_circle(e, r, Color("fff7c9"))
			c.draw_circle(e + Vector2(look * 4.0, 2.0), 3.2, Color("c2331f"))
		else:
			c.draw_arc(e + Vector2(0, -2), 5.0, 0.2, PI - 0.2, 8, Kit.INK, 2.6)
	c.draw_line(head + Vector2(0, 0), head + Vector2(2, 7), Kit.INK, 2.4)
	c.draw_polyline(PackedVector2Array([head + Vector2(-13, 13), head + Vector2(-6, 8), head + Vector2(0, 10), head + Vector2(6, 8), head + Vector2(13, 13)]), Kit.INK, 5.0)      # moustache
	if s.mode == "sneeze" and s.clock > 33 and s.clock < 60:
		c.draw_circle(head + Vector2(3, 16), 5.0, Kit.INK)
	c.draw_set_transform(Vector2.ZERO)
	if s.mode == "sneeze" and s.clock > 33:
		for q in 14:
			var v := Kit.span(s.clock, 34, 60)
			var a := 0.5 + 0.9 * (Kit.noise(q) - 0.5)
			c.draw_circle(STONE + Vector2(20, -190) + Vector2(cos(a), sin(a)) * 160.0 * Kit.ease_out(v) * (0.4 + 0.6 * Kit.noise(q + 9)), 5.0, Color(1, 1, 1, 0.8 * (1.0 - v)))

func _gold_bell(c: CanvasItem) -> void:
	var at := STONE + Vector2(0, -118)
	var in_ := Kit.overshoot(Kit.span(s.clock, 0, 14)) if s.mode == "race" else 1.0
	for q in 10:
		var a: float = TAU * q / 10.0 + s.t * 0.02
		c.draw_line(at + Vector2(cos(a), sin(a)) * 40.0, at + Vector2(cos(a), sin(a)) * (62.0 + 8.0 * sin(s.t * 0.2 + q)), Color(1.0, 0.92, 0.45, 0.8), 5.0)
	var swing := sin(s.clock * 0.42) * (0.55 * (1.0 - Kit.span(s.clock, 0, 90)) if s.mode == "end" and s.gold >= 0 else 0.08)
	c.draw_set_transform(at + Vector2(0, -34), swing, Vector2(in_, in_) * 1.7)
	Kit.Art.put(c, "south", "bell", Vector2(0, 44), Color(1.35, 1.15, 0.6))
	c.draw_set_transform(Vector2.ZERO)

## The bell on its post, one at each side.
func _bell(c: CanvasItem, q: int) -> void:
	var x: float = BELLS[q]
	var side := 1.0 if q == 0 else -1.0
	Kit.shadow(c, Vector2(x - 26.0 * side, 370), 60.0)
	c.draw_line(Vector2(x - 30.0 * side, 370), Vector2(x - 30.0 * side, 206), Kit.INK, 15.0)
	c.draw_line(Vector2(x - 30.0 * side, 368), Vector2(x - 30.0 * side, 208), Color("9a5a34"), 9.0)
	c.draw_line(Vector2(x - 34.0 * side, 214), Vector2(x + 12.0 * side, 214), Kit.INK, 13.0)
	c.draw_line(Vector2(x - 32.0 * side, 214), Vector2(x + 10.0 * side, 214), Color("b5703f"), 7.0)
	c.draw_line(Vector2(x - 28.0 * side, 244), Vector2(x - 6.0 * side, 217), Kit.INK, 8.0)
	c.draw_line(Vector2(x - 28.0 * side, 244), Vector2(x - 6.0 * side, 217), Color("9a5a34"), 4.0)
	var t: int = s.ring[q]
	var swing := sin(t * 0.45) * 0.8 * (1.0 - Kit.span(t, 0, 70))
	c.draw_set_transform(Vector2(x, 218), swing, Vector2(1.35, 1.35))
	Kit.Art.put(c, "south", "bell", Vector2(0, 44), Color(1.6, 1.6, 1.4) if t < 4 else Color.WHITE)
	c.draw_set_transform(Vector2.ZERO)
	Kit.burst(c, Vector2(x, 252), t, 56.0, Color("ffe36b"), q)

## The drummer sits behind his drum. When he stops, both hands stay in the air.
func _drummer(c: CanvasItem) -> void:
	var go: bool = s.mode in ["run", "race"]
	var gone: float = Kit.span(s.next, 0, 9) if go else 1.0
	var left: bool = s.beat % 2 == 0
	var bob := 3.0 * (1.0 - gone) if go else 0.0
	var at := DRUM + Vector2(0, bob)
	var skin := Color("7a4a30")
	Kit.shadow(c, DRUM + Vector2(0, 2), 100.0)
	for side in [-1.0, 1.0]:                              # trousers left and right of the drum
		Kit.limb(c, at + Vector2(12 * side, -46), at + Vector2(38 * side, -36), 11.0, 9.0, Color("f4efe4"), 3.0)
		Kit.limb(c, at + Vector2(38 * side, -36), DRUM + Vector2(36 * side, -4), 9.0, 7.0, Color("e2dac8"), 3.0)
	Kit.limb(c, at + Vector2(0, -50), at + Vector2(0, -100), 17.0, 20.0, Color("fff8ea"), 3.0)
	c.draw_line(at + Vector2(-8, -112), at + Vector2(0, -84), Color("e8495f"), 4.0)
	c.draw_line(at + Vector2(8, -112), at + Vector2(0, -84), Color("35b6e8"), 4.0)
	Kit.disc(c, at + Vector2(0, -134), 15.0, skin)
	Kit.shape(c, PackedVector2Array([at + Vector2(-26, -140), at + Vector2(26, -140), at + Vector2(16, -146), at + Vector2(12, -160), at + Vector2(-12, -160), at + Vector2(-16, -146)]), Color("f3d27a"), 3.0)
	c.draw_line(at + Vector2(-14, -147), at + Vector2(14, -147), Color("2fa37c"), 4.0)
	for q in 2:
		var e := at + Vector2(-5.0 + 10.0 * q, -133.0)
		if go:
			c.draw_arc(e + Vector2(0, 2), 3.2, PI, TAU, 6, Kit.INK, 2.2)
		else:
			c.draw_circle(e, 3.6, Color.WHITE)
			c.draw_circle(e + Vector2(-1.4, -0.8), 1.7, Kit.INK)
	c.draw_arc(at + Vector2(0, -128), 5.0, 0.3, PI - 0.3, 8, Color.WHITE if go else Kit.INK, 2.6)
	Kit.Art.put(c, "party", "drum", DRUM + Vector2(0, 4), Color.WHITE if gone > 0.5 or not go else Color(1.25, 1.25, 1.2), 0.86)
	for q in 2:
		var side := -1.0 if q == 0 else 1.0
		var mine: bool = (q == 0) == left
		var high := 48.0 if not go else 46.0 * (1.0 - gone) if mine else 12.0 + 34.0 * gone
		var hand := DRUM + Vector2(15.0 * side, -72.0 - high)
		var elbow := Kit.joint(at + Vector2(19 * side, -104), hand, 26.0, 26.0, -side)
		Kit.limb(c, at + Vector2(19 * side, -104), elbow, 7.5, 6.5, Color("fff8ea"), 3.0)
		Kit.limb(c, elbow, hand, 6.5, 5.5, skin, 3.0)
	if go and s.next > 6:                                 # the sound can be seen
		var v: float = 1.0 - (s.next - 6.0) / 8.0
		c.draw_arc(DRUM + Vector2(0, -76), 34.0 + 44.0 * v, -PI * 0.92, -PI * 0.08, 24, Color(1.0, 0.95, 0.7, 0.75 * (1.0 - v)), 4.0)

func _draw_dove(c: CanvasItem) -> void:
	var d: Dictionary = s.dove
	if d.st in ["away", "wait"] or d.on < 0:
		return
	var h: Dictionary = s.heroes[d.on]
	var p: Dictionary = Hero._pose(h, 0)
	var top := Vector2(h.x + p.head.x * h.dir, h.y - p.head.y - 20.0)
	var at := top
	var dir := 1.0
	var fly := false
	if d.st == "come":
		var u := Kit.ease_out(Kit.span(d.t, 0, 34))
		at = (Vector2(1000.0, 60.0)).lerp(top, u) + Vector2(0, -30.0 * Kit.swell(u))
		dir = -1.0
		fly = true
	elif d.st == "leave":
		var u := Kit.ease_in(Kit.span(d.t, 0, 60))
		at = top + Vector2(-520.0 * u, -420.0 * u - 30.0 * Kit.swell(u))
		dir = -1.0
		fly = true
	elif d.t < 40:                                        # turns round twice, then sits down
		dir = cos(d.t * TAU / 20.0)
		if absf(dir) < 0.2:
			dir = 0.2 * signf(dir + 0.001)
	else:
		dir = -1.0
	var white := Color("fbf7f2")
	c.draw_set_transform(at, 0.0, Vector2(dir, 1))
	if d.st == "sit" and d.t < 40 or fly:
		for x in [-3.0, 4.0]:
			c.draw_line(Vector2(x, -7), Vector2(x + 1, 0), Color("e57b2c"), 2.6)
	var low := 5.0 if d.st == "sit" and d.t >= 40 else 0.0
	Kit.shape(c, PackedVector2Array([Vector2(-30, -10 + low), Vector2(-13, -20 + low), Vector2(6, -21 + low), Vector2(14, -14 + low), Vector2(8, -6 + low), Vector2(-10, -5 + low)]), white, 3.0)
	Kit.limb(c, Vector2(8, -17 + low), Vector2(12, -27 + low), 6.0, 5.5, white, 3.0)
	c.draw_circle(Vector2(9, -18 + low), 5.0, white)
	c.draw_circle(Vector2(14, -28 + low), 1.9, Kit.INK)
	Kit.shape(c, PackedVector2Array([Vector2(16, -28 + low), Vector2(24, -25 + low), Vector2(16, -23 + low)]), Color("e57b2c"), 2.0)
	if fly:
		var beat := sin(s.t * 0.7) * 26.0
		Kit.shape(c, PackedVector2Array([Vector2(6, -18), Vector2(-4, -20 - beat), Vector2(-18, -18 - beat * 1.2), Vector2(-14, -14)]), Color("e3dce6"), 3.0)
	else:
		Kit.shape(c, PackedVector2Array([Vector2(4, -18 + low), Vector2(-20, -11 + low), Vector2(-6, -8 + low)]), Color("e3dce6"), 2.5)
	c.draw_set_transform(Vector2.ZERO)

func make_sounds() -> Dictionary:
	return {
		"low": Synth.mix([Synth.tone(120, 62, 0.3, 0.7), Synth.hiss(0.03, 0.3, 0.4)]),
		"mid": Synth.mix([Synth.tone(190, 130, 0.18, 0.45), Synth.hiss(0.03, 0.25, 0.3)]),
		"high": Synth.mix([Synth.tone(330, 260, 0.1, 0.3, "triangle"), Synth.hiss(0.03, 0.3, 0.1)]),
		"stop": Synth.mix([Synth.tone(90, 48, 0.4, 0.7), Synth.hiss(0.1, 0.4, 0.3)]),
		"eye": Synth.mix([Synth.tone(150, 230, 0.35, 0.25, "saw", 0.05), Synth.hiss(0.3, 0.2, 0.8)]),
		"hup": Synth.tone(400, 700, 0.1, 0.2, "triangle"),
		"face": Synth.after(Synth.tone(500, 820, 0.12, 0.25, "square"), Synth.tone(760, 420, 0.2, 0.25, "square"), 0.1),
		"laugh": Synth.after(Synth.after(Synth.tone(620, 480, 0.1, 0.35, "triangle"), Synth.tone(680, 500, 0.1, 0.35, "triangle"), 0.12), Synth.tone(720, 420, 0.2, 0.35, "triangle"), 0.24),
		"caught": Synth.mix([Synth.tone(300, 90, 0.35, 0.4, "saw"), Synth.tone(1100, 700, 0.12, 0.2, "square")]),
		"bell": Synth.mix([Synth.tone(1318, 1314, 1.0, 0.32), Synth.tone(2637, 2630, 0.6, 0.18), Synth.tone(3520, 3510, 0.25, 0.1)]),
		"coo": Synth.after(Synth.tone(420, 520, 0.16, 0.2, "sine", 0.03), Synth.tone(520, 400, 0.3, 0.2, "sine", 0.03), 0.18),
		"sneeze": Synth.mix([Synth.hiss(0.4, 0.7, 0.3), Synth.tone(500, 120, 0.3, 0.5, "saw")]),
		"crash": Synth.mix([Synth.hiss(0.6, 0.6, 0.7), Synth.tone(100, 36, 0.5, 0.8)]),
		"gold": Synth.after(Synth.tone(784, 784, 0.12, 0.25, "square"), Synth.after(Synth.tone(988, 988, 0.12, 0.25, "square"), Synth.tone(1568, 1568, 0.4, 0.25, "square"), 0.1), 0.1),
		"cheer": Synth.after(Synth.hiss(1.4, 0.2, 0.5), Synth.mix([Synth.tone(659, 659, 0.7, 0.2, "square"), Synth.tone(988, 988, 0.7, 0.18, "square")]), 0.1),
	}
