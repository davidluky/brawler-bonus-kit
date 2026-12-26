extends "res://kit/piece.gd"
## KITE DUEL. Two friends on two rooftops of the hill, one kite each.
##
## 0-3 s    The kites are already up. The pad pulls the line: the kite leans first, moves later and never stops at once.
## 3-20 s   DOWN or any button is the dive: the kite rears up for a quarter of a second with a whistle (the warning), then
##          falls like a hawk. If it crosses the other line, everything stops for 6 ticks, the line flashes white and
##          snaps: the loose string whips back to its owner and the lost kite swings down like a leaf.
##          Whoever touches the lost kite before the roofs takes it: worth two cuts.
##          A dive that goes too low loses the wind: the kite flaps, sinks and is slow to come back.
## gusts    Every few seconds. The tails (and the washing on the line) stream first, half a second before the kites move.
## missed   A lost kite that nobody took lands on the head of its owner, or the yellow street dog runs away with it.
## 18-26 s  Sunset, a flock of little kites rises from the whole hill, the wind doubles, and so do the points.
## 26-29 s  The winner's kite loops. The loser's kite comes home, nose first, on his head.
const Figure := preload("res://pieces/kite_duel/figure.gd")

const PLAY := 26 * 60
const ENDING := 170
const GOLDEN := 18 * 60
const FEET := [Vector2(150, 452), Vector2(810, 452)]
const HAND := [Vector2(186, 296), Vector2(774, 296)]
const LOW := 292.0        # below this the wind is gone
const ROOFS := 418.0
const LINKS := 13         # points of a tail
const LINK := 10.5
const REAR := 16          # ticks of warning before a dive
const DIVE := 30
const PAPER := [Color("14b8a2"), Color("ff7a2c"), Color("7a5cff"), Color("f0479a")]
const SIGN := [Color("ffe14d"), Color("fff4dc"), Color("9df0ff"), Color("47306e")]
const FLYING_ART := false               # true: the shared kite_blue / kite_red in the sky instead of the paper kites
const KITE_ART := ["kite_blue", "kite_red"]
const KITE_CORNERS := [Vector2(-2, -23), Vector2(33, -1), Vector2(7, 39), Vector2(-30, 5)]   # its paper, round the cross
const KITE_AT := Vector2(32.3, 43.4)   # puts the cross of the shared kite on the point of the kite
const KITE_TURN := 0.148               # its spine leans a little in the drawing
const TORN_AT := Vector2(29.0, 47.0)
const TORN_TURN := 0.076
const TORN_TINT := [Color(0.18, 1.11, 3.5), Color(2.3, 0.73, 0.96), Color(1.1, 0.55, 5.4), Color(2.1, 0.4, 3.1)]   # the green torn kite in the colours of its owner

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Kite duel", "city": "rio", "seconds": 26, "players": 4}

func start() -> void:
	s.rival = 0
	s.luck = 0
	s.best = []           # with three and four: who won
	s.loot = []           # and whose kites hang on each wall
	if s.players > 2:
		s.luck = rand_int(0, 9999)          # places turn with each game
		s.k = []
		for p in s.players:
			s.loot.append([])
			var at := Vector2(_middle(p), [140.0, 205.0, 165.0, 228.0][_place(p)])   # each one at a height of his own
			s.k.append(_kite(p, at))
	else:
		s.k = [_kite(0, Vector2(330, 170)), _kite(1, Vector2(630, 170))]
	s.wind = 0.0          # what pushes the kites
	s.feel = 0.0          # what the tails already feel
	s.gust = {"t": 0, "at": 170, "dir": 1.0, "long": 90}
	s.lost = []           # kites with a cut line
	s.whips = []          # strings falling
	s.pops = []
	s.stop = 0
	s.misses = 0
	s.dog = {"on": false, "x": -80.0, "dir": 1.0, "bite": false, "t": 0, "lag": []}
	s.mood = 60
	s.spin = 0.0
	s.salt = int(s.rng) % 9973   # so the bot hesitates differently in every match
	s.win = -2            # the winner, decided once at the bell (-1: a draw, -2: not yet)

func _kite(p: int, at: Vector2) -> Dictionary:
	var tail := []
	for i in LINKS:
		tail.append(at + Vector2(0, 30 + i * LINK))
	return {"p": p, "at": at, "v": Vector2.ZERO, "steer": Vector2.ZERO, "a": 0.0, "st": "fly", "t": 0, "aim": Vector2.DOWN,
		"slack": 12.0, "tail": tail, "held": 0, "hat": 0, "safe": 0, "won": 0, "tug": 0.0}

# ---------------------------------------------------------------- the places: two roofs, or one for each of three or four

func _many() -> int:
	return maxi(s.players, 2)

func _place(p: int) -> int:
	return p if s.players < 3 else (p + int(s.luck)) % int(s.players)

func feet(p: int) -> Vector2:
	if s.players < 3:
		return FEET[p]
	return Vector2((_place(p) + 0.5) * Kit.W / s.players, 452)

func _dir(p: int) -> float:
	return 1.0 if feet(p).x <= 480.0 else -1.0

func hand(p: int) -> Vector2:
	if s.players < 3:
		return HAND[p]
	return feet(p) + Vector2(36.0 * _dir(p), -156)

## Where the kite of p likes to stand: a little nearer to the middle than its owner.
func _middle(p: int) -> float:
	if s.players < 3:
		return hand(p).x + (150 if p == 0 else -150)
	return lerpf(hand(p).x, 480.0, 0.28)

## Who has lost, once the bell rang.
func _lost_it(p: int) -> bool:
	if s.players < 3:
		return winner() == 1 - p
	return s.t >= PLAY and not p in s.best

func points(p: int) -> int:
	return s.rival if p == 1 and s.players == 1 else s.score[p]

func _add(p: int, n: int) -> void:
	if s.t >= GOLDEN:
		n *= 2
	if p == 1 and s.players == 1:
		s.rival += n
	else:
		s.score[p] += n

# ---------------------------------------------------------------- one step

func tick(inputs: Array) -> void:
	for pop: Dictionary in s.pops:
		pop.t += 1
	s.pops = s.pops.filter(func(q): return q.t < 46)
	if s.stop > 0:        # the moment of the cut
		s.stop -= 1
		s.t -= 1          # the clock waits too, so the freeze never skips the bell
		if s.stop == 0:
			_snap()
		return
	if s.t % 40 == 0:
		s.mood = rand_int(0, 99)
	_blow()
	for p in _many():
		var pad := 0
		if s.t < PLAY:
			if p < s.players:
				pad = int(inputs[p])
			elif s.mood > 22:
				pad = _brain(1, 0.35)
		_fly(s.k[p], pad)
	if s.players > 2:
		_spread()
	if s.t < PLAY:
		_crossings()
	_lost()
	_strings()
	_dog()
	if s.t == PLAY:
		s.win = _lead()   # decided once: nothing after the bell can change it
		play("bell")
		if s.players > 2:
			for p in s.players:
				if s.score[p] == s.score.max():
					s.best.append(p)
	if s.players > 2 and s.t == PLAY + 58:
		for p in s.players:
			if _lost_it(p):
				s.k[p].hat = 400
		play("bonk")
	elif s.t == PLAY + 58 and winner() >= 0:
		s.k[1 - winner()].hat = 400
		play("bonk")
	elif s.t == PLAY + 64:
		play("cheer")

## Three or four kites in one sky: two that stand in the same air push each other away, so none hides another. A dive goes through.
func _spread() -> void:
	for i in s.players:
		for j in i:
			var a: Dictionary = s.k[j]
			var b: Dictionary = s.k[i]
			if a.st in ["fly", "rear", "pull"] and b.st in ["fly", "rear", "pull"]:
				var gap: Vector2 = b.at - a.at
				var near := 92.0 - gap.length()
				if near > 0.0:
					var push := (gap.normalized() if gap.length() > 1.0 else Vector2.RIGHT) * near * 0.011
					b.v += push
					a.v -= push

func winner() -> int:
	return int(s.win) if s.win > -2 else _lead()

func _lead() -> int:
	return -1 if points(0) == points(1) else 0 if points(0) > points(1) else 1

func _blow() -> void:
	var g: Dictionary = s.gust
	var strong := 1.0 if s.t < GOLDEN else 1.7
	if s.t == g.at:
		play("gust")
	if s.t > g.at + g.long + 40:
		g.at = s.t + rand_int(100, 190) / (1 if s.t < GOLDEN else 2)
		g.dir = -g.dir if rand_int(0, 9) < 7 else g.dir
		g.long = rand_int(60, 110)
	var early: float = Kit.swell(Kit.span(s.t, g.at, g.at + g.long)) * g.dir * strong
	var late: float = Kit.swell(Kit.span(s.t, g.at + 34, g.at + g.long + 34)) * g.dir * strong
	s.feel = lerpf(s.feel, early, 0.15)
	s.wind = lerpf(s.wind, late, 0.15)

func _go(k: Dictionary, state: String) -> void:
	k.st = state
	k.t = 0

func _fly(k: Dictionary, pad: int) -> void:
	k.t += 1
	k.hat = maxi(k.hat - 1, 0)
	k.safe = maxi(k.safe - 1, 0)
	var want := Vector2(float(pad & Kit.RIGHT != 0) - float(pad & Kit.LEFT != 0), float(pad & Kit.DOWN != 0) - float(pad & Kit.UP != 0))
	if k.hat > 0:         # with a kite on his head he pulls half blind
		want *= 0.45
	var steer: Vector2 = k.steer
	steer = steer.lerp(want, 0.09)
	k.steer = steer
	var at: Vector2 = k.at
	var v: Vector2 = k.v
	var home: Vector2 = hand(k.p)
	var lean := 0.0
	k.held = k.held + 1 if pad & Kit.DOWN else 0
	match k.st:
		"gone":           # after the bell only the winner's kite comes back, sooner, so the winner never loops without one
			if (k.t > 74 and s.t < PLAY) or (k.t > 24 and s.t >= PLAY and not _lost_it(k.p)):
				_go(k, "rise")
				k.at = home + Vector2(0, -10)
				k.v = Vector2(0, -1)
				for i in LINKS:
					k.tail[i] = home + Vector2(0, 8 + i * 4)
				play("up")
			return
		"rise":           # a new kite goes up, and nobody can cut it yet
			var top := Vector2(home.x + (70 if k.p == 0 else -70), 150) if s.players < 3 else Vector2(_middle(k.p), 150)
			v = v.lerp((top - at) * 0.05, 0.1)
			v.x += sin(k.t * 0.3) * 0.25
			lean = v.x * 0.07 + sin(k.t * 0.3) * 0.2
			if k.t > 52:
				_go(k, "fly")
				k.safe = 50 if s.players > 2 else 0      # with many hunters: a moment to look around
		"fly":
			v += steer * 0.27 + Vector2(s.wind * 0.12, 0)
			v += Vector2((_middle(k.p) - at.x) * 0.0004, (150.0 - at.y) * 0.0009)
			v.y += sin(s.t * 0.05 + k.p * 2.0) * 0.02
			v *= 0.953
			lean = v.x * 0.1 + steer.x * 0.22 + s.wind * 0.12
			var button: bool = pad & (Kit.PUNCH | Kit.KICK | Kit.JUMP) != 0 or k.held > 5
			if button and at.y < 235 and k.t > 14 and s.t > 100:
				_go(k, "rear")
				play("rear")
			if at.y > LOW:
				_go(k, "stall")
				play("flap")
		"rear":           # the warning: it stops, climbs a little and shows its edge
			v = v * 0.86 + Vector2(0, -0.62 * (1.0 - Kit.span(k.t, 6, REAR)))
			lean = -steer.x * 0.7
			if k.t >= REAR:
				var x := signf(steer.x) if absf(steer.x) > 0.25 else 0.0
				k.aim = Vector2(x * 0.95, 1.0).normalized()
				_go(k, "dive")
				play("dive")
		"dive":
			var aim: Vector2 = k.aim
			aim.x += steer.x * 0.02
			aim = aim.normalized()
			k.aim = aim
			v = v.lerp(aim * 10.5, 0.2)
			lean = aim.angle_to(Vector2.DOWN) * -1.0 + PI
			if at.y > LOW:
				_go(k, "stall")
				play("flap")
			elif k.t >= DIVE or (pad & Kit.UP and k.t > 12):
				_go(k, "pull")
		"pull":           # the nose comes up in a wide curve
			v = v.lerp(Vector2(v.x * 0.9, -4.2), 0.1)
			lean = v.x * 0.08
			if k.t > 22:
				_go(k, "fly")
		"stall":          # no wind: it flaps, sinks, then the wind takes it again with a jerk
			v = v * 0.9 + Vector2(sin(k.t * 0.21) * 0.35, 0.05)
			lean = sin(k.t * 0.42) * 0.55 * (1.0 - Kit.span(k.t, 40, 62))
			if k.t > 58:
				v = Vector2(steer.x * 2.0, -6.5)
				k.tug = 1.0
				_go(k, "pull")
				play("up")
	if s.t >= PLAY and k.st != "gone":
		if not _lost_it(k.p):   # the winner draws a loop
			var a: float = (s.t - PLAY) * 0.085
			var centre := Vector2(480 + (home.x - 480) * 0.55, 160)
			v = v.lerp((centre + Vector2(sin(a), -cos(a)) * 74 - at) * 0.16, 0.4)
			lean = a + PI * 0.5
		else:                          # the loser's kite comes home
			var u := Kit.span(s.t, PLAY + 10, PLAY + 58)
			if s.t < PLAY + 58:
				v = v.lerp((Vector2(feet(k.p).x, 262) - at) * (0.02 + 0.3 * u * u), 0.3) + Vector2(sin(s.t * 0.3), 0) * (1.0 - u)
				lean = PI * u
			else:
				_go(k, "gone")
				k.t = -999
				return
	at += v
	# the line is only so long, and the sky ends
	if at.x < 52.0 or at.x > 908.0:
		at.x = clampf(at.x, 52.0, 908.0)
		v.x *= -0.3
	if at.y < 62.0:
		at.y = 62.0
		v.y = maxf(v.y, 0.0)
	at.y = minf(at.y, 334.0) if s.t < PLAY else at.y
	k.at = at
	k.v = v
	k.a = lerp_angle(k.a, lean, 0.3 if k.st == "dive" else 0.13)
	k.tug = maxf(k.tug - 0.04, 0.0)
	# slack: a line pulled away is straight, a kite that comes back leaves a belly
	var away: float = v.dot((at - home).normalized())
	var belly := clampf(26.0 - away * 14.0, 3.0, 90.0)
	if k.st == "stall":
		belly = 95.0
	k.slack = lerpf(k.slack, belly, 0.08 if belly > k.slack else 0.16)
	_tail(k.tail, at + Vector2(0, 30).rotated(k.a), v)

## The tail: every point follows the one before, late, and the wind shows in it first.
func _tail(tail: Array, root: Vector2, _v: Vector2) -> void:
	var before := root
	for i in LINKS:
		var q: Vector2 = tail[i]
		var wave := sin(s.t * 0.16 - i * 0.7) * 0.35 * (1.0 + absf(s.feel))
		q += Vector2(s.feel * 3.4 + wave, 2.1 - absf(s.feel) * 1.0)
		var d := q - before
		if d.length() > LINK:
			q = before + d.normalized() * LINK
		tail[i] = q
		before = q

## The line as it is drawn and as it is cut: a real curve from the hand to the kite.
func line(k: Dictionary) -> PackedVector2Array:
	var from: Vector2 = hand(k.p)
	var to: Vector2 = k.at
	var mid := (from + to) * 0.5 + Vector2(s.wind * 16.0, k.slack)
	var out := PackedVector2Array()
	for i in 17:
		var u := i / 16.0
		out.append(from.lerp(mid, u).lerp(mid.lerp(to, u), u))
	return out

func _crossings() -> void:
	if s.players > 2:
		for n in s.players * s.players:          # any kite can cut any other; who is looked at first turns with every tick
			var p: int = (n + int(s.t)) % int(s.players)
			var o: int = n / int(s.players)
			if p != o and s.k[o].safe == 0 and _cuts(p, o):
				return
		return
	for p in 2:
		if _cuts(p, 1 - p):
			return

## Does the dive of p cross the line of o now?
func _cuts(p: int, o: int) -> bool:
	var me: Dictionary = s.k[p]
	var other: Dictionary = s.k[o]
	if me.st != "dive" or me.t < 3 or not other.st in ["fly", "rear", "dive", "pull", "stall"]:
		return false
	var at: Vector2 = me.at
	var v: Vector2 = me.v
	var l := line(other)
	for i in range(2, 15):
		var hit: Variant = _cross(at - v * 1.2, at + v * 0.6, l[i], l[i + 1])
		if hit != null:
			s.stop = 7
			s.cut = {"by": p, "at": hit, "i": i, "of": o}
			s.pops.append({"at": hit, "t": 0, "n": 0, "p": p})
			play("twang")
			return true
	return false

func _cross(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> Variant:
	var r := b - a
	var q := d - c
	var den := r.cross(q)
	if absf(den) < 0.001:
		return null
	var u := (c - a).cross(q) / den
	var w := (c - a).cross(r) / den
	return a + r * u if u >= 0.0 and u <= 1.0 and w >= 0.0 and w <= 1.0 else null

func _snap() -> void:
	var by: int = s.cut.by
	var of: int = s.cut.of
	var other: Dictionary = s.k[of]
	var pts := []
	var l := line(other)
	for i in int(s.cut.i) + 1:
		pts.append(l[i])
	s.whips.append({"p": of, "pts": pts, "t": 0})
	s.lost.append({"p": of, "at": other.at, "a": other.a, "tail": other.tail.duplicate(), "t": 0, "st": "fall", "from": other.at,
		"v": Vector2(s.k[by].v) * 0.25})
	_go(other, "gone")
	_go(s.k[by], "pull")
	_add(by, 100)
	_hang(by, of, 1)
	s.pops.append({"at": s.cut.at, "t": 0, "n": 100 if s.t < GOLDEN else 200, "p": by})
	s.k[by].won = s.t
	play("snap")

## With three and four the kites on the wall have the colour of those who lost them.
func _hang(by: int, of: int, n: int) -> void:
	if s.players > 2:
		for i in n * (2 if s.t >= GOLDEN else 1):
			s.loot[by].append(of)

func _lost() -> void:
	for l: Dictionary in s.lost:
		l.t += 1
		var at: Vector2 = l.at
		if l.st == "fall":        # like a leaf: it slides to a side, stops, slides back
			var v: Vector2 = l.v
			var swing := cos(l.t * 0.062)
			v = v.lerp(Vector2(swing * 2.9 + s.wind * 0.9, 0.35 + 1.45 * absf(swing)), 0.09)
			l.v = v
			at += v
			at.x = clampf(at.x, 60, 900)
			l.a = lerp_angle(l.a, sin(l.t * 0.062) * 0.8, 0.1)
			for q in _many():
				var p: int = q if s.players < 3 else (q + int(s.t)) % int(s.players)
				var k: Dictionary = s.k[p]
				if s.t < PLAY and l.t > 24 and k.st in ["fly", "pull", "dive", "rear", "rise"] and at.distance_to(k.at) < 50.0:
					l.st = "caught"
					l.by = p
					l.t = 0
					_add(p, 200)
					_hang(p, l.p, 2)
					s.pops.append({"at": at, "t": 0, "n": 200 if s.t < GOLDEN else 400, "p": p})
					k.won = s.t
					play("take")
					break
			if at.y > 330.0 and l.st == "fall":
				l.t = 0
				l.from = at
				if s.misses % 2 == 0 or s.dog.on:
					l.st = "home"
				else:
					l.st = "bait"
					s.dog = {"on": true, "x": -90.0 if at.x < 480 else 1050.0, "dir": 1.0 if at.x < 480 else -1.0, "bite": false, "t": 0, "lag": []}
					play("bark")
				s.misses += 1
		elif l.st == "home":      # straight to the head of its owner
			var u := Kit.span(l.t, 0, 44)
			var from: Vector2 = l.from
			var head := Vector2(feet(l.p).x + 6, 280)
			at = from.lerp(head, Kit.ease_io(u)) + Vector2(0, -95 * sin(u * PI))
			l.a = lerpf(l.a, PI, 0.08)
			if u >= 1.0:
				l.st = "over"
				s.k[l.p].hat = 110
				s.pops.append({"at": head, "t": 0, "n": 0, "p": l.p})
				play("bonk")
		elif l.st == "bait":      # the dog is coming
			at.y = minf(at.y + 1.1, ROOFS)
			at.x += cos(l.t * 0.09) * 0.8
			if s.dog.bite:
				l.st = "over"
		elif l.st == "caught":    # hangs from the tail of the winner
			var k: Dictionary = s.k[l.by]
			at = at.lerp(k.tail[LINKS - 1] + Vector2(0, 16), 0.3)
			l.a = lerp_angle(l.a, sin(l.t * 0.2) * 0.5, 0.2)
			if l.t > 130 or k.st == "gone":
				l.st = "over"
		l.at = at
		_tail(l.tail, at + Vector2(0, 28).rotated(l.a), Vector2.ZERO)
	s.lost = s.lost.filter(func(q): return q.st != "over")

func _strings() -> void:
	for w: Dictionary in s.whips:
		w.t += 1
		var n: int = w.pts.size()
		for i in range(1, n):
			var q: Vector2 = w.pts[i]
			var u := float(i) / n
			q += Vector2((hand(w.p).x - q.x) * 0.035 * u, 1.0 + w.t * 0.14 * u + sin(w.t * 0.5 + i) * 1.4 * u)
			q.y = minf(q.y, 448.0)
			w.pts[i] = q
	s.whips = s.whips.filter(func(q): return q.t < 60)

func _dog() -> void:
	var d: Dictionary = s.dog
	if not d.on:
		return
	d.t += 1
	d.x += d.dir * (7.5 if not d.bite else 6.4)
	for l: Dictionary in s.lost:
		if l.st == "bait" and absf(l.at.x - d.x - d.dir * 34) < 12.0:
			d.bite = true
			d.p = l.p
			for i in LINKS:
				d.lag.append(l.tail[i])
			play("bark")
	if d.bite:
		_tail(d.lag, Vector2(d.x + d.dir * 40, ROOFS + 20), Vector2.ZERO)
	if d.x < -260 or d.x > 1220:
		d.on = false

func finished() -> bool:
	return s.t >= PLAY + ENDING

# ---------------------------------------------------------------- who plays by itself

func bot(p: int) -> int:
	return _brain(p, 0.6) if s.t < PLAY else 0

## Comes above the other line, waits for a good moment, dives. Hesitates and misses like a person.
func _brain(p: int, sharp: float) -> int:
	var me: Dictionary = s.k[p]
	var aim := 1 - p if s.players < 3 else _prey(p)
	var other: Dictionary = s.k[aim]
	var at: Vector2 = me.at
	var beat := int(s.t / 34) * 7 + p * 131 + int(s.salt)
	if me.st in ["gone", "rise"]:
		return 0
	if me.st == "dive":
		return Kit.UP if at.y > 262 and Kit.noise(beat) < 0.8 else 0
	for l: Dictionary in s.lost:
		if l.st == "fall" and l.t > 22 and Kit.noise(beat) < sharp + 0.25:
			return _toward(at, Vector2(l.at) + Vector2(l.v) * 8.0, 10.0, false)
	var q := hand(aim) as Vector2
	q = q.lerp(other.at, 0.62)
	if s.players > 2:                      # with more hunters he looks at the nearest one that dives
		for o in s.players:
			var foe: Dictionary = s.k[o]
			if o != p and foe.st in ["rear", "dive"] and absf(foe.at.x - at.x) < 210.0 and Kit.noise(beat + 3) < sharp * 0.8:
				return (Kit.RIGHT if foe.at.x < at.x else Kit.LEFT) | Kit.UP
	elif other.st in ["rear", "dive"] and Kit.noise(beat + 3) < sharp:      # get the line out of the way
		return (Kit.RIGHT if other.at.x < at.x else Kit.LEFT) | Kit.UP
	var side := -1.0 if at.x < q.x else 1.0
	if q.x < 230:
		side = 1.0
	elif q.x > 730:
		side = -1.0
	var spot := q + Vector2(side * 128.0, -122.0)
	spot.y = clampf(spot.y, 80, 200)
	spot += Vector2(Kit.noise(beat + 5) - 0.5, Kit.noise(beat + 6) - 0.5) * 60.0
	if other.st in ["gone", "rise"]:
		return _toward(at, Vector2(480 + side * 120, 110), 30.0, false)
	if me.st == "rear" or (at.distance_to(spot) < 52.0 and Kit.noise(beat + 9) < sharp):
		return (Kit.RIGHT if side < 0.0 else Kit.LEFT) | Kit.PUNCH
	return _toward(at, spot, 22.0, false)

## Whose line he goes for: mostly the nearest one that can be cut, at times the one who leads.
func _prey(p: int) -> int:
	var best := -1
	var cost := 99999.0
	for o in s.players:
		if o == p:
			continue
		var far := absf((hand(o).x + s.k[o].at.x) * 0.5 - s.k[p].at.x) + 260.0 * Kit.noise(int(s.t / 110) * 17 + o * 5 + p * 31 + int(s.salt))
		if s.k[o].st in ["gone", "rise"] or s.k[o].safe > 20:
			far += 900.0
		far -= s.score[o] * 0.1
		if far < cost:
			cost = far
			best = o
	return best

func _toward(at: Vector2, to: Vector2, near: float, _x: bool) -> int:
	var out := 0
	if absf(to.x - at.x) > near:
		out |= Kit.RIGHT if to.x > at.x else Kit.LEFT
	if to.y < at.y - near:
		out |= Kit.UP
	elif to.y > at.y + near and s.t % 6 < 4:   # short pulls: holding DOWN is the dive
		out |= Kit.DOWN
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var late := Kit.ease_io(Kit.span(s.t, GOLDEN - 60, GOLDEN + 90))
	_sky(c, late)
	_hill(c, late)
	_flock(c, late)
	_washing(c)
	for p in _many():
		_roof(c, p)
	if s.players < 3:
		_dog_draw(c)
	for w: Dictionary in s.whips:
		var pts := PackedVector2Array(w.pts)
		if pts.size() > 1:
			c.draw_polyline(pts, Color(Kit.INK, 1.0 - Kit.span(w.t, 40, 60)), 4)
			c.draw_polyline(pts, Color(1, 1, 1, 1.0 - Kit.span(w.t, 40, 60)), 2)
	for p in _many():
		_person(c, p)
	if s.players > 2:
		_dog_draw(c)              # it runs along the edge, in front of everybody
	for p in _many():
		var k: Dictionary = s.k[p]
		if k.st == "gone":
			continue
		var l := line(k)
		if s.stop > 0 and s.cut.of == p:      # the line bends under the blow and shines
			for i in l.size():
				var near := 1.0 - minf(absf(i - s.cut.i) / 5.0, 1.0)
				l[i] += Vector2(s.k[s.cut.by].v) * near * (7 - s.stop) * 0.22
			c.draw_polyline(l, Color("ff3b52"), 9)
			c.draw_polyline(l, Color.WHITE, 5)
		else:
			c.draw_polyline(l, Kit.INK, 6.5)
			c.draw_polyline(l, PAPER[p].lightened(0.45) if s.players < 3 else PAPER[p].lightened(0.12), 3.2)
			if k.safe > 0 and (s.t / 5) % 2 == 0:      # just back: nobody can cut it yet
				c.draw_polyline(l, Color.WHITE, 4)
	for l: Dictionary in s.lost:
		_kite_draw(c, l.at, l.a, l.p, 0.96 if l.st != "caught" else lerpf(0.96, 0.5, Kit.ease_io(Kit.span(l.t, 6, 30))), 0.0, true)
		if l.st == "fall" and l.t > 20:          # come and take it
			var r: float = 44.0 + 5.0 * sin(l.t * 0.25)
			for i in 6:
				c.draw_arc(l.at, r, i * TAU / 6 + l.t * 0.04, i * TAU / 6 + l.t * 0.04 + 0.55, 5, Color("ffe14d"), 4)
	for p in _many():
		var k: Dictionary = s.k[p]
		if k.st == "gone":
			continue
		var glow := 0.0
		if k.st == "rear":
			glow = Kit.span(k.t, 0, 8)
		elif k.st == "dive":
			glow = 1.0
			var v: Vector2 = k.v
			for i in 4:                            # the air it leaves behind
				var o := v.orthogonal().normalized() * (i * 14 - 21)
				c.draw_line(k.at + o - v * 3.0, k.at + o - v * (6.0 + 3.0 * Kit.noise(i + int(s.t / 3))), Color(1, 1, 1, 0.65), 3)
		if not FLYING_ART:
			_tail_draw(c, k.tail, p, k.at + Vector2(0, 30).rotated(k.a))
		var beat: float = 1.0 + 0.16 * Kit.swell(Kit.span(s.t, k.won, k.won + 14)) if k.won > 0 else 1.0
		_kite_draw(c, k.at, k.a, p, beat, glow)
	for q: Dictionary in s.pops:
		Kit.burst(c, q.at, q.t, 74.0 if q.n > 0 else 44.0, SIGN[0] if q.p == 0 else Color("ffb35c") if q.p == 1 else PAPER[q.p].lightened(0.3), int(q.at.x))
		if q.n > 0:
			Kit.text(c, str(q.n), Vector2(q.at.x, q.at.y - 24 - 38 * Kit.ease_out(Kit.span(q.t, 0, 14))), 26 if q.n < 200 else 38, Color(PAPER[q.p].lightened(0.5), 1.0 - Kit.span(q.t, 34, 45)))

	if s.players > 2 and s.t < 100:                # everybody finds his own place first
		for p in s.players:
			var tip := feet(p) + Vector2(0, -192.0 - 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-14, -21), tip + Vector2(14, -21)]), PAPER[p])

func _sky(c: CanvasItem, late: float) -> void:
	# a haze over the arches: the kites are the bright thing
	var top := Color("9fdcf5").lerp(Color("ff8f5a"), late)
	var low := Color("e8f6ee").lerp(Color("ffd27a"), late)
	c.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(960, 0), Vector2(960, 400), Vector2(0, 400)]),
		PackedColorArray([Color(top, 0.38), Color(top, 0.38), Color(low, 0.5), Color(low, 0.5)]))
	var f: float = absf(s.feel)
	if f > 0.08:                                   # the gust itself, before it reaches the kites
		for i in 9:
			var x := fposmod(Kit.noise(i) * 1200 + s.t * (13 + 6 * Kit.noise(i + 20)) * signf(s.feel), 1200.0) - 120
			var y := 60 + 28.0 * i
			var line_ := PackedVector2Array()
			for j in 7:
				line_.append(Vector2(x + j * 17, y + sin(j * 0.8 + s.t * 0.12 + i) * 5))
			c.draw_polyline(line_, Color(1, 1, 1, minf(f, 1.0) * 0.6), 3)

func _hill(c: CanvasItem, late: float) -> void:
	var walls := [Color("e8745a"), Color("f0b04a"), Color("57a6b8"), Color("d98aa8"), Color("8cbf6a"), Color("c98456"), Color("efe0c2")]
	c.draw_rect(Rect2(0, 384, 960, 156), Color("7d4a4a"))
	for row in 2:
		for i in 9:
			var n := row * 20 + i
			var w := 104.0 + 26.0 * Kit.noise(n + 3)
			var x := i * 112.0 - 24.0 + row * 50.0
			var mid := absf(x + w * 0.5 - 480) / 480.0
			var y := 372.0 + row * 40.0 - 42.0 * mid - 26.0 * Kit.noise(n)
			var col: Color = walls[(n * 5 + row) % 7]
			col = col.lerp(Color("ffb066"), 0.22 + 0.1 * late).darkened(0.06 + 0.12 * row)
			c.draw_rect(Rect2(x - 2, y - 2, w + 4, 170), Kit.INK)
			c.draw_rect(Rect2(x, y, w, 168), col)
			c.draw_rect(Rect2(x, y, w, 7), col.lightened(0.3))
			c.draw_rect(Rect2(x + w - 14, y + 7, 14, 160), col.darkened(0.2))
			for j in 2:
				var wx := x + 16 + j * 42
				c.draw_rect(Rect2(wx - 2, y + 18, 24, 24), Kit.INK)
				c.draw_rect(Rect2(wx, y + 20, 20, 20), Color("ffe08a") if Kit.noise(n + j * 7) < 0.25 + late * 0.6 else Color("35506e"))
				c.draw_line(Vector2(wx + 10, y + 20), Vector2(wx + 10, y + 40), Kit.INK, 2)
			if Kit.noise(n + 50) > 0.55:           # the blue water tank of every roof
				var tx := x + 30 + 30 * Kit.noise(n + 51)
				_tank(c, Vector2(tx, y - 2), 0.62)
			elif Kit.noise(n + 50) < 0.3:
				var ax := x + w * 0.7
				c.draw_line(Vector2(ax, y), Vector2(ax, y - 28), Kit.INK, 3)
				for j in 3:
					c.draw_line(Vector2(ax - 11 + j * 2, y - 26 + j * 6), Vector2(ax + 11 - j * 2, y - 26 + j * 6), Kit.INK, 2)
	# clay tiles in front, where the dog runs
	for i in 16:
		var x := 300 + i * 24.0
		c.draw_rect(Rect2(x, 462, 24, 78), Color("b9502f").lerp(Color("d76a3a"), Kit.noise(i)))
		c.draw_circle(Vector2(x + 12, 464), 12, Kit.INK)
		c.draw_circle(Vector2(x + 12, 465), 9.5, Color("e58450"))
		c.draw_line(Vector2(x, 470), Vector2(x, 540), Color("7a2f22"), 3)
	c.draw_line(Vector2(300, 500), Vector2(684, 500), Color("7a2f22"), 3)

func _tank(c: CanvasItem, at: Vector2, k: float) -> void:
	var pts := PackedVector2Array([at + Vector2(-26, -34) * k, at + Vector2(26, -34) * k, at + Vector2(20, 0) * k, at + Vector2(-20, 0) * k])
	Kit.shape(c, pts, Color("2f7fd0"), 3)
	c.draw_line(at + Vector2(-24, -24) * k, at + Vector2(24, -24) * k, Color("1d5aa0"), 3)
	c.draw_line(at + Vector2(-15, -31) * k, at + Vector2(-12, -4) * k, Color("8cc4f5"), 4 * k)
	Kit.shape(c, PackedVector2Array([at + Vector2(-29, -34) * k, at + Vector2(-16, -43) * k, at + Vector2(16, -43) * k, at + Vector2(29, -34) * k]), Color("4a98e4"), 3)

func _flock(c: CanvasItem, late: float) -> void:
	if late <= 0.0:
		return
	for i in 11:
		var born := GOLDEN - 30 + i * 9
		var u := Kit.ease_out(Kit.span(s.t, born, born + 150))
		if u <= 0.0:
			continue
		var x := 60 + 84.0 * i + 30 * Kit.noise(i)
		var y := lerpf(350, 60 + 150 * Kit.noise(i + 9), u) + sin(s.t * 0.05 + i) * 6
		var at := Vector2(x + s.wind * 14 + sin(s.t * 0.04 + i * 2) * 8, y)
		var col := Color.from_hsv(Kit.noise(i + 70), 0.6, 0.95)
		c.draw_line(Vector2(x, 360), at, Color(1, 1, 1, 0.35), 1.5)
		c.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -12), at + Vector2(9, 0), at + Vector2(0, 12), at + Vector2(-9, 0)]), Color(col, 0.85))
		c.draw_polyline(PackedVector2Array([at + Vector2(0, 12), at + Vector2(-s.feel * -8, 22), at + Vector2(s.feel * 18, 32)]), Color(col, 0.8), 3)

## Washing on a line between the roofs: it feels the gust with the tails.
func _washing(c: CanvasItem) -> void:
	var a := Vector2(290, 372)
	var b := Vector2(670, 372)
	var rope := PackedVector2Array()
	for i in 13:
		var u := i / 12.0
		rope.append(a.lerp(b, u) + Vector2(0, 26 * sin(u * PI)))
	c.draw_polyline(rope, Kit.INK, 3)
	var cols := [Color("ffffff"), Color("f7d04a"), Color("4aa3df"), Color("ee6a8a"), Color("7ecb83"), Color("ffffff")]
	for i in 6:
		var top := rope[1 + i * 2]
		var w := 17.0
		var push: float = s.feel * 20.0 + sin(s.t * 0.11 + i) * 2.0
		var h := 32.0 - absf(s.feel) * 7.0
		var col: Color = cols[i]
		if i % 2 == 0:     # a shirt
			Kit.shape(c, PackedVector2Array([top + Vector2(-w, 0), top + Vector2(w, 0), top + Vector2(w + 9 + push * 0.3, 11), top + Vector2(w - 2 + push * 0.4, 15),
				top + Vector2(w - 2 + push, h), top + Vector2(-w + 2 + push, h), top + Vector2(-w + 2 + push * 0.4, 15), top + Vector2(-w - 9 + push * 0.3, 11)]), col, 2.5)
		else:
			Kit.shape(c, PackedVector2Array([top + Vector2(-w, 0), top + Vector2(w, 0), top + Vector2(w + push, h + 6), top + Vector2(push * 1.1, h + 2), top + Vector2(-w + push, h + 6)]), col, 2.5)

## One roof of three or four: as wide as its share of the street, with a low wall to the next one.
func _roof_of_many(c: CanvasItem, p: int) -> void:
	var w := Kit.W / float(s.players)
	var x := w * _place(p)
	var wall: Color = [Color("c8674a"), Color("4f98a6"), Color("c99a3f"), Color("7f9a58")][_place(p)]
	c.draw_rect(Rect2(x, 432, w, 120), Kit.INK)
	c.draw_rect(Rect2(x + 2, 435, w - 4, 40), Color("cbb9a4"))
	for i in 4:
		c.draw_line(Vector2(x + 24 + i * w * 0.24, 436), Vector2(x + 14 + i * w * 0.25, 474), Color("a8947f"), 2)
	c.draw_rect(Rect2(x + 2, 474, w - 4, 70), wall)
	c.draw_rect(Rect2(x + 2, 474, w - 4, 6), PAPER[p])           # the edge of the roof has the colour of its owner
	for i in 18:
		if Kit.noise(i + _place(p) * 50) > 0.45:
			var bx := x + 6 + (i % 6) * (w - 44.0) / 5.4 + (i / 6 % 2) * 12
			c.draw_rect(Rect2(bx, 487 + (i / 6) * 17, 30, 13), wall.darkened(0.16 + 0.1 * Kit.noise(i)))
	if _place(p) > 0:
		c.draw_rect(Rect2(x - 7, 422, 14, 56), Kit.INK)
		c.draw_rect(Rect2(x - 4, 425, 8, 50), Color("b7a48e"))
	if _place(p) == 0 or _place(p) == s.players - 1:
		_tank(c, Vector2(30 if _place(p) == 0 else 930, 446), 1.1)
	var row := int((w - 30.0) / 30.0)
	for i in mini(s.loot[p].size(), row * 2):
		var at := Vector2(x + 26 + i % row * 30, 494 + i / row * 28)
		var of: int = s.loot[p][i]
		Kit.shape(c, PackedVector2Array([at + Vector2(0, -13), at + Vector2(12, -2), at + Vector2(0, 13), at + Vector2(-12, -2)]), PAPER[of], 3)
		c.draw_line(at + Vector2(0, -11), at + Vector2(0, 11), SIGN[of], 3)

func _roof(c: CanvasItem, p: int) -> void:
	if s.players > 2:
		_roof_of_many(c, p)
		return
	var x := -10.0 if p == 0 else 650.0
	var wall := Color("c8674a") if p == 0 else Color("4f98a6")
	c.draw_rect(Rect2(x - 3, 432, 326, 120), Kit.INK)
	c.draw_rect(Rect2(x, 435, 320, 40), Color("cbb9a4"))
	for i in 5:
		c.draw_line(Vector2(x + 20 + i * 64, 436), Vector2(x + 8 + i * 68, 474), Color("a8947f"), 2)
	c.draw_rect(Rect2(x, 474, 320, 70), wall)
	c.draw_rect(Rect2(x, 474, 320, 6), wall.lightened(0.35))
	for i in 24:           # bare brick where the plaster fell
		if Kit.noise(i + p * 50) > 0.45:
			var bx := x + 6 + (i % 8) * 39 + (i / 8 % 2) * 14
			c.draw_rect(Rect2(bx, 487 + (i / 8) * 17, 32, 13), wall.darkened(0.16 + 0.1 * Kit.noise(i)))
	_tank(c, Vector2(40 if p == 0 else 920, 446), 1.25)
	# the taken kites are pinned along the wall: who has more is ahead
	var n := mini(int(points(p) / 100.0), 16)
	for i in n:
		var at := Vector2(x + 28 + i % 8 * 36, 494 + i / 8 * 28)
		var col: Color = PAPER[1 - p]
		Kit.shape(c, PackedVector2Array([at + Vector2(0, -13), at + Vector2(12, -2), at + Vector2(0, 13), at + Vector2(-12, -2)]), col, 3)
		c.draw_line(at + Vector2(0, -11), at + Vector2(0, 11), SIGN[1 - p], 3)

func _person(c: CanvasItem, p: int) -> void:
	var k: Dictionary = s.k[p]
	var at: Vector2 = feet(p)
	var dir := _dir(p)
	var steer: Vector2 = k.steer
	var pose := Figure.stand(s.t, p)
	var mood := "calm"
	var tilt := 0.0
	var hold := Vector2((hand(p).x - at.x) * dir, at.y - hand(p).y)   # the hand that has the line
	var back := -steer.x * dir
	pose.hip += Vector2(-7 * absf(steer.y) + 5 * back, -5 * absf(steer.x) - 5 * absf(steer.y))
	pose.chest += Vector2(-9 + 12 * back - 7 * k.tug, -4 * absf(steer.y))
	pose.head += Vector2(-10 + 13 * back - 8 * k.tug, -3)
	pose.hand_a = hold + Vector2(4 * back, -8.0 * steer.y)
	pose.hand_b = Vector2(26 + 8 * back, 112 + 9 * sin(s.t * 0.3) * minf(steer.length() * 1.5, 1.0))
	pose.foot_a.x += 9
	pose.foot_b.x -= 9
	if k.st in ["rear", "dive"]:
		var u := Kit.ease_out(Kit.span(k.t, 0, 10)) if k.st == "rear" else 1.0
		pose.hand_a.y += 16.0 * u if k.st == "rear" else 16.0 - 34.0 * Kit.ease_out(Kit.span(k.t, 0, 8))
		pose.chest.y -= 4 * u
	if k.st == "gone" and s.t < PLAY:      # no kite: the arm falls, he cannot believe it
		var u := Kit.overshoot(Kit.span(k.t, 0, 14)) * (1.0 - Kit.span(k.t, 58, 74))
		var sad := Figure.stand(s.t, p)
		sad.hand_a = Vector2(20, 176)
		sad.hand_b = Vector2(-8, 178)
		sad.head += Vector2(-6, -2)
		pose = Figure.between(pose, sad, u)
		mood = "shock"
	if k.won > 0 and s.t - k.won < 50:
		mood = "happy"
		pose.hand_b = pose.hand_b.lerp(Vector2(-20, 176 + 8 * sin(s.t * 0.4)), Kit.swell(Kit.span(s.t - k.won, 0, 50)))
	if s.t >= PLAY:
		var u := Kit.ease_io(Kit.span(s.t, PLAY, PLAY + 16))
		if not _lost_it(p):
			var hop := absf(sin((s.t - PLAY) * 0.13)) * u
			at.y -= 16 * hop
			var joy := Figure.stand(s.t, p)
			joy.hand_b = Vector2(-26, 188 + 8 * hop)
			joy.hand_a = hold + Vector2(0, 14)
			joy.foot_a += Vector2(4, 8 * hop)
			joy.foot_b += Vector2(-4, 12 * hop)
			pose = Figure.between(pose, joy, u)
			mood = "happy"
		elif s.t < PLAY + 58:
			mood = "shock"
	if k.hat > 0:
		mood = "dizzy"
		var hit := Kit.span(s.t, PLAY + 58, PLAY + 86) if s.t >= PLAY else Kit.span(110 - k.hat, 0, 22)
		tilt = sin(s.t * 0.2) * 0.06
		pose.chest.y -= 22 * Kit.swell(hit)
		pose.head.y -= 28 * Kit.swell(hit)
		pose.hip.y -= 18 * Kit.swell(hit)
		if s.t >= PLAY:                    # and sits down
			var down := Kit.ease_in(Kit.span(s.t, PLAY + 80, PLAY + 104))
			var bounce := 9.0 * Kit.swell(Kit.span(s.t, PLAY + 104, PLAY + 118))
			var sit := {"hip": Vector2(-14, 19 + bounce), "chest": Vector2(-19, 68 + bounce), "head": Vector2(-15, 97 + bounce),
				"hand_a": Vector2(20, 60), "hand_b": Vector2(-46, 14), "foot_a": Vector2(62, 9), "foot_b": Vector2(50, 9)}
			pose = Figure.between(pose, sit, down)
	Kit.shadow(c, Vector2(feet(p)) + Vector2(0, 4), 84, feet(p).y - at.y)
	Figure.person(c, at, dir, pose, p, mood, s.t, tilt, s.feel * dir)
	# the reel
	var r := at + Vector2(pose.hand_b.x * dir, -pose.hand_b.y).rotated(tilt)
	if k.hat == 0 and k.st != "gone":
		c.draw_line(r + Vector2(-13, 0), r + Vector2(13, 0), Kit.INK, 11)
		c.draw_line(r + Vector2(-13, 0), r + Vector2(13, 0), Color("a8693a"), 6)
		c.draw_rect(Rect2(r + Vector2(-7, -7), Vector2(14, 14)), Kit.INK)
		c.draw_rect(Rect2(r + Vector2(-5, -5), Vector2(10, 10)), SIGN[p])
	if k.hat > 0:                          # the kite worn as a hat, torn by the head
		var head := at + Vector2(pose.head.x * dir, -pose.head.y).rotated(tilt)
		_kite_draw(c, head + Vector2(0, -14), PI + 0.25 * dir + tilt * 2.0, p, 1.0, 0.0, true)   # its tail is in the drawing
		for i in 3:
			var a: float = s.t * 0.11 + i * TAU / 3
			var star := head + Vector2(cos(a) * 44, -34 + sin(a) * 10)
			c.draw_circle(star, 6, Kit.INK)
			c.draw_circle(star, 4, Color("ffe14d"))

func _tail_draw(c: CanvasItem, tail: Array, p: int, root: Vector2) -> void:
	var pts := PackedVector2Array([root])
	pts.append_array(PackedVector2Array(tail))
	c.draw_polyline(pts, Kit.INK, 5)
	for i in range(1, pts.size()):
		var d := pts[i] - pts[i - 1]
		if d.length() < 0.5:
			continue
		var n := d.orthogonal().normalized() * (9.5 - i * 0.35)
		var hang := d.normalized() * 6.0
		var col: Color = SIGN[p] if i % 2 == 0 else PAPER[p]
		c.draw_polyline(PackedVector2Array([pts[i] + n + hang, pts[i], pts[i] - n + hang]), Kit.INK, 7)
		c.draw_polyline(PackedVector2Array([pts[i] + n + hang, pts[i], pts[i] - n + hang]), col, 4)

## A kite in the sky: the paper kite drawn by code, with its code tail (see NOTES.md, "The shared drawings"), or, with
## FLYING_ART, the shared kite_blue / kite_red, whose tail is in the drawing. A kite whose line was cut is always the
## shared kite_torn, with no code tail: one torn kite.
func _kite_draw(c: CanvasItem, at: Vector2, a: float, p: int, size: float, glow: float, torn := false) -> void:
	if not torn and not FLYING_ART:
		_paper_kite(c, at, a, p, size, glow)
		return
	var turn: float = TORN_TURN if torn else KITE_TURN
	var side := cos(PI * clampf(-s.feel / 0.3, 0.0, 1.0))   # the drawn tail streams down the wind: it turns over with a gust
	c.draw_set_transform_matrix(Transform2D(a, at) * Transform2D(0.0, Vector2(side * size, size), 0.0, Vector2.ZERO) * Transform2D(turn, Vector2.ZERO))
	if glow > 0.0:               # the warning of a dive stays by code: a pale glow round the paper of the drawing
		var big := PackedVector2Array()
		for q: Vector2 in KITE_CORNERS:
			big.append(q * (1.0 + 0.3 * glow))
		c.draw_colored_polygon(big, Color("fff6b0", 0.9 * glow))
	Kit.Art.put(c, "beach", "kite_torn" if torn else KITE_ART[p], TORN_AT if torn else KITE_AT, TORN_TINT[p] if torn else Color.WHITE)
	c.draw_set_transform(Vector2.ZERO)

## Two papers over bamboo: player one's has six sides and a sun, player two's is a ray with a stripe and two eyes.
func _paper_kite(c: CanvasItem, at: Vector2, a: float, p: int, size: float, glow: float) -> void:
	c.draw_set_transform(at, a, Vector2(size, size))
	var col: Color = PAPER[p]
	var out: PackedVector2Array
	if p == 0:
		out = PackedVector2Array([Vector2(-18, -34), Vector2(18, -34), Vector2(33, -12), Vector2(0, 34), Vector2(-33, -12)])
	elif p == 2:      # the third: six sides and a moon
		out = PackedVector2Array([Vector2(-20, -33), Vector2(20, -33), Vector2(36, 0), Vector2(20, 32), Vector2(-20, 32), Vector2(-36, 0)])
	elif p == 3:      # the fourth: a swallow with bent wings
		out = PackedVector2Array([Vector2(0, -36), Vector2(40, -20), Vector2(24, 4), Vector2(0, 34), Vector2(-24, 4), Vector2(-40, -20)])
	else:
		out = PackedVector2Array([Vector2(0, -38), Vector2(37, -4), Vector2(0, 33), Vector2(-37, -4)])
	if glow > 0.0:
		var big := PackedVector2Array()
		for q in out:
			big.append(q * (1.0 + 0.3 * glow))
		c.draw_colored_polygon(big, Color("fff6b0", 0.9 * glow))
	Kit.shape(c, out, col, 7)
	if p == 0:
		c.draw_colored_polygon(PackedVector2Array([Vector2(0, -34), Vector2(18, -34), Vector2(33, -12), Vector2(0, 34)]), col.darkened(0.16))
		c.draw_circle(Vector2(0, -11), 13, Color("ffe14d"))
		for i in 8:
			var d := Vector2.from_angle(i * TAU / 8 + 0.2)
			c.draw_line(Vector2(0, -11) + d * 15, Vector2(0, -11) + d * 20, Color("ffe14d"), 3)
	elif p == 2:
		c.draw_colored_polygon(PackedVector2Array([Vector2(0, -33), Vector2(20, -33), Vector2(36, 0), Vector2(20, 32), Vector2(0, 32)]), col.darkened(0.18))
		c.draw_circle(Vector2(0, -2), 17, Color("fff4c8"))
		c.draw_circle(Vector2(8, -7), 13.5, col.darkened(0.1))
	elif p == 3:
		c.draw_colored_polygon(PackedVector2Array([Vector2(0, -36), Vector2(40, -20), Vector2(24, 4), Vector2(0, 34)]), col.darkened(0.16))
		for i in 2:
			var y := -14.0 + i * 15.0
			c.draw_polyline(PackedVector2Array([Vector2(-26 + i * 9, y - 6), Vector2(0, y + 5), Vector2(26 - i * 9, y - 6)]), Color("fff4dc"), 6)
	else:
		c.draw_colored_polygon(PackedVector2Array([Vector2(0, -38), Vector2(37, -4), Vector2(0, 33)]), col.darkened(0.14))
		c.draw_colored_polygon(PackedVector2Array([Vector2(-37, -4), Vector2(-25, -15), Vector2(25, -15), Vector2(37, -4), Vector2(26, 7), Vector2(-26, 7)]), Color("fff4dc"))
		for x in [-11.0, 11.0]:
			c.draw_circle(Vector2(x, -5), 6, Kit.INK)
			c.draw_circle(Vector2(x - 1.5, -7), 2, Color.WHITE)
	c.draw_line(Vector2(0, -33), Vector2(0, 32), Color("6b4326"), 2.5)          # bamboo
	c.draw_arc(Vector2(0, 26), 46, PI + 0.72, TAU - 0.72, 9, Color("6b4326"), 2.5)
	c.draw_line(out[out.size() - 1] * 0.86, out[0] * 0.86, Color(1, 1, 1, 0.65), 3)
	c.draw_set_transform(Vector2.ZERO)

## The caramel street dog of every Brazilian corner.
func _dog_draw(c: CanvasItem) -> void:
	var d: Dictionary = s.dog
	if not d.on:
		return
	var run: float = d.t * 0.45
	var fur := Color("d9923f")
	var at := Vector2(d.x, 466 - absf(sin(run * 0.5)) * 13)
	if d.x > 300 and d.x < 680:
		Kit.shadow(c, Vector2(d.x, 468), 84, 466 - at.y)
	c.draw_set_transform(at, sin(run * 0.5) * 0.12 * d.dir, Vector2(d.dir, 1))
	for i in 4:
		var hipx := -26.0 if i < 2 else 22.0
		var foot := Vector2(hipx + cos(run * 0.5 + (i % 2) * 0.7 + (PI if i < 2 else 0.0)) * 26, -2 - 8 * maxf(sin(run * 0.5 + i), 0.0))
		Kit.limb(c, Vector2(hipx, -30), foot, 7, 4, fur.darkened(0.25 if i % 2 == 0 else 0.0), 2.5)
	Kit.limb(c, Vector2(-34, -38), Vector2(-56, -56 + 6 * sin(run)), 5, 3, fur, 2.5)
	Kit.limb(c, Vector2(-26, -33), Vector2(24, -36), 13, 15, fur)
	Kit.limb(c, Vector2(26, -40), Vector2(38, -54), 9, 11, fur)
	Kit.limb(c, Vector2(42, -54), Vector2(58, -50), 9, 6, fur.lightened(0.15))
	c.draw_circle(Vector2(63, -52), 4, Kit.INK)
	c.draw_circle(Vector2(45, -59), 2.6, Kit.INK)
	Kit.shape(c, PackedVector2Array([Vector2(28, -62), Vector2(38, -65), Vector2(24 - 5 * sin(run), -46)]), fur.darkened(0.35), 2.5)
	c.draw_set_transform(Vector2.ZERO)
	if d.bite:
		_kite_draw(c, at + Vector2(d.dir * 66, -36), 1.2 * d.dir + sin(run) * 0.2, d.p, 0.95, 0.0, true)

func make_sounds() -> Dictionary:
	return {
		"rear": Synth.tone(520, 1250, 0.27, 0.2, "triangle", 0.05),
		"dive": Synth.mix([Synth.tone(1500, 380, 0.5, 0.22, "triangle"), Synth.hiss(0.5, 0.3, 0.3)]),
		"twang": Synth.mix([Synth.tone(300, 620, 0.12, 0.45, "saw"), Synth.tone(1240, 1500, 0.1, 0.2, "square")]),
		"snap": Synth.mix([Synth.hiss(0.05, 0.9, 0.0), Synth.tone(900, 110, 0.22, 0.5, "saw"), Synth.after(Synth.hiss(0.02, 0.1, 0.1), Synth.hiss(0.3, 0.25, 0.4), 0.06)]),
		"take": Synth.after(Synth.after(Synth.tone(659, 659, 0.12, 0.3, "triangle"), Synth.tone(880, 880, 0.12, 0.3, "triangle"), 0.07), Synth.tone(1319, 1319, 0.45, 0.35, "triangle"), 0.14),
		"flap": Synth.after(Synth.after(Synth.hiss(0.07, 0.5, 0.6), Synth.hiss(0.07, 0.45, 0.6), 0.11), Synth.hiss(0.08, 0.4, 0.6), 0.22),
		"up": Synth.mix([Synth.hiss(0.35, 0.3, 0.7), Synth.tone(240, 560, 0.3, 0.18)]),
		"gust": Synth.mix([Synth.hiss(1.3, 0.42, 0.93), Synth.hiss(0.9, 0.08, 0.4)]),
		"bonk": Synth.mix([Synth.tone(330, 120, 0.2, 0.6), Synth.hiss(0.12, 0.35, 0.3), Synth.after(Synth.hiss(0.01, 0.1, 0.1), Synth.tone(880, 300, 0.35, 0.2, "triangle"), 0.12)]),
		"bark": Synth.after(Synth.mix([Synth.tone(520, 240, 0.12, 0.45, "saw"), Synth.hiss(0.08, 0.2, 0.4)]), Synth.tone(560, 230, 0.14, 0.45, "saw"), 0.2),
		"bell": Synth.mix([Synth.tone(784, 782, 0.9, 0.3), Synth.tone(1976, 1970, 0.5, 0.15)]),
		"cheer": Synth.mix([Synth.hiss(1.4, 0.3, 0.75), Synth.tone(392, 523, 0.9, 0.12, "saw"), Synth.after(Synth.tone(523, 659, 0.3, 0.15, "square"), Synth.tone(784, 1046, 0.7, 0.18, "square"), 0.25)]),
	}
