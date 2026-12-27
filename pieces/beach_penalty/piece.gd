extends "res://kit/piece.gd"
## BEACH PENALTY. Sand on the street, two slippers for a goal, one ball. One kicks, the other keeps, then they change.
##
## 0.0 s   The kicker stands behind the ball. He holds a direction and a button: the longer, the harder. A ring round the
##         ball grows from white to red, he crouches and shakes. After 1.2 s he goes anyway.
## 1.0 s   Five running steps. Only in the last 13 ticks the body tells the truth: shoulders and far arm tip to the side of the shot.
## 1.4 s   Planted foot, sand jumps, the ball is squeezed for 4 ticks and goes. A direction held now bends it in the air.
## 1.9 s   The keeper: pad to shuffle, button to dive to that side (no side: a jump). Three ticks of crouch, long body in the
##         air, a landing on the belly that ploughs the sand.
##         Goal: the ball hits the drums or the wall behind, the kicker runs with open arms. Save: the ball stays in the gloves.
## laugh   Too much power: the slipper leaves the foot and flies beautifully, the ball only trickles. The keeper
##         catches the slipper and hugs it while the ball rolls in behind him. That goal counts only half.
## 20 s    The last kick of each one is with the golden ball and counts double.
## end     The winner keeps the ball in the air with his head. The slipper comes back from the sky onto the loser.
const Figure := preload("res://pieces/beach_penalty/figure.gd")

const KICKS := 8
const AUTO := 74          # was 78: with RESULT, keeps the slowest match under 30 s
const RUN := 25
const TELL := 13          # ticks before the kick in which the body speaks
const RESULT := 36        # was 48
const SWAP := 24
const ENDING := 165
const MID := 610.0         # the goal stands to the right: the kicker comes from the left and never covers it
const HALF := 184.0       # half the goal
const LINE := 398.0       # the goal line
const SPOT := Vector2(334, 482)
const START := Vector2(150, 518)
const PLANT := Vector2(295, 502)
const NET_TOP := 172.0     # how high the fishing net hangs
const NET_Y := 374.0       # and where it touches the sand
const FAR := 0.86         # size of the keeper
const FULL := 56.0        # ticks to full power
const SAND := Color("f0cf8e")
const GOLD := Color("ffd84a")    # the golden ball: the shared ball, tinted
const POST_SIZE := 1.5           # the shared slippers in the sand, as tall as the old posts
const POST_FOOT := 9.0           # the sand under them sits on the goal line
const SLIP_SIZE := 1.4           # the shared flying slipper, as long as the old sole
const SLIP_TURN := 0.6

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Beach penalty", "city": "rio", "seconds": 28, "players": 4}

func start() -> void:
	s.rival = 0
	s.n = 0
	s.dust = []
	s.pops = []
	s.marks = []          # furrows in the sand
	s.slips = [{"x": MID - HALF, "z": 0.0, "vz": 0.0, "a": 0.0}, {"x": MID + HALF, "z": 0.0, "vz": 0.0, "a": 0.0}]
	s.over_at = -1
	s.hold = 0
	s.net = {"x": 0.0, "z": 90.0, "u": 0.0, "v": 0.0}      # where the ball pulls it, and how far: it swings like a spring
	s.luck = 0
	s.line = []           # three and four: everybody's place in the line, for when he waits
	s.best = []
	if s.players > 2:
		s.luck = rand_int(0, 9999)
		for p in s.players:
			s.line.append({"at": Vector2.ZERO, "t": 99, "last": 0, "run": 0.0})
		for p in s.players:
			s.line[p].at = _spot_of(p)
	_new_kick()

func _new_kick() -> void:
	s.ph = "aim"
	s.pt = 0
	s.salt = rand_int(0, 90000)
	s.k = {"held": 0, "dir": 0, "pw": 0.0, "wild": false, "go": false, "bend": 0.0, "tx": MID, "tz": 0.0, "fly": 30, "last": 0}
	s.g = {"x": MID, "st": "ready", "t": 0, "dir": 0, "lift": 60.0, "v": 0.0, "last": 0, "hug": ""}
	s.ball = {"at": SPOT, "z": 0.0, "a": 0.0, "u": 0.0, "v": Vector2.ZERO, "vz": 0.0, "hit": 0}
	s.shoe = {"on": false, "at": Vector2.ZERO, "z": 0.0, "a": 0.0, "t": 0, "end": 0.0}
	s.out = ""            # goal, save, wide

func kicker() -> int:
	return s.n % 2 if s.players < 3 else (s.n + int(s.luck)) % int(s.players)

## Three and four: who has just kicked goes to the goal, the keeper goes to the end of the line.
func keeper() -> int:
	return 1 - kicker() if s.players < 3 else (kicker() + int(s.players) - 1) % int(s.players)

func _kicks() -> int:      # each one kicks twice and keeps twice
	return KICKS if s.players < 3 else 2 * int(s.players)

func _golden() -> bool:    # the last kick of each one
	return s.n >= _kicks() - maxi(s.players, 2)

func _won(p: int) -> bool:
	return p in s.best if s.players > 2 else winner() == p or winner() < 0

func _spot_of(p: int) -> Vector2:
	var turn: int = (p - kicker() + int(s.players)) % int(s.players)       # 1: the next one
	return Vector2(74, 446) if turn <= 1 else Vector2(40, 414)

func _waits(p: int) -> bool:
	if p == kicker() or p == keeper() and s.ph != "swap":
		return false
	return s.ph != "swap" or s.n >= _kicks() - 1 or p != (kicker() + 1) % int(s.players)

func _line_up(inputs: Array) -> void:
	for p in s.players:
		var w: Dictionary = s.line[p]
		var fresh: int = int(inputs[p]) & ~int(w.last)
		w.last = int(inputs[p])
		w.t += 1
		if not _waits(p):
			continue
		if fresh & (Kit.PUNCH | Kit.KICK | Kit.JUMP | Kit.GUARD) and w.t > 40:      # a cheer, only for fun
			w.t = 0
			play("jump")
		var way: Vector2 = _spot_of(p) - Vector2(w.at)
		var step := way.limit_length(13.0)
		w.at += step
		w.run = float(w.run) + 0.5 if step.length() > 1.0 else 0.0

func points(p: int) -> int:
	return s.rival if p == 1 and s.players == 1 else s.score[p]

func _add(p: int) -> void:
	var n := 200 if _golden() else 100
	if s.k.wild and p == kicker():   # the slipper goal is a joke: it counts half
		n /= 2
	if p == 1 and s.players == 1:
		s.rival += n
	else:
		s.score[p] += n
	s.pops.append({"at": Vector2(s.ball.at.x, s.ball.at.y - s.ball.z), "t": 0, "n": n, "p": p})

func winner() -> int:
	return -1 if points(0) == points(1) else 0 if points(0) > points(1) else 1

# ---------------------------------------------------------------- one step

func tick(inputs: Array) -> void:
	for q: Dictionary in s.pops:
		q.t += 1
	s.pops = s.pops.filter(func(q): return q.t < 46)
	for d: Dictionary in s.dust:
		d.t += 1
		d.x += d.vx
		d.vx *= 0.94
		d.vz -= 0.32
		d.z = maxf(d.z + d.vz, 0.0)
	s.dust = s.dust.filter(func(q): return q.t < 30)
	for l: Dictionary in s.slips:
		l.vz -= 0.45
		l.z += l.vz
		if l.z <= 0.0:
			l.z = 0.0
			l.vz = 0.0
		else:
			l.a += 0.21
	var net: Dictionary = s.net
	net.v += -net.u * 0.09 - net.v * 0.11
	net.u += net.v
	if s.over_at >= 0:
		_end()
		return
	if s.hold > 0:             # the ball is in the net, or in the gloves: nobody moves
		s.hold -= 1
		return
	s.pt += 1
	if s.players > 2:
		_line_up(inputs)
	var k_in := _hand(inputs, kicker())
	var g_in := _hand(inputs, keeper())
	match s.ph:
		"aim":
			_aim(k_in)
			_keep(g_in)
		"run":
			_keep(g_in)
			if s.pt % 6 == 3:
				play("step")
				_puff(START.lerp(PLANT, float(s.pt) / RUN), 2, 2.0)
			if s.pt >= RUN:
				_kick()
		"fly":
			_keep(g_in)
			_flight(k_in)
		"result":
			_keep(0)
			_after()
			if s.pt >= RESULT:
				s.ph = "swap"
				s.pt = 0
				if s.players > 2:
					s.line[keeper()].at = Vector2(s.g.x, LINE)
		"swap":
			if s.pt >= SWAP:
				s.n += 1
				if s.n >= _kicks():
					s.n = _kicks() - 1
					if s.players > 2:
						s.line[kicker()].at = PLANT.lerp(Vector2(MID, LINE), 0.6)
						for p in s.players:
							if s.score[p] == s.score.max():
								s.best.append(p)
					s.over_at = s.t
					play("whistle")
				else:
					_new_kick()
					play("whistle")

func _hand(inputs: Array, p: int) -> int:
	return int(inputs[p]) if p < s.players else _brain(p, 0.8)

func _side(pad: int) -> int:
	return int(pad & Kit.RIGHT != 0) - int(pad & Kit.LEFT != 0)

func _aim(pad: int) -> void:
	var k: Dictionary = s.k
	var hold: bool = pad & (Kit.PUNCH | Kit.KICK | Kit.JUMP) != 0
	if hold and s.pt > 6:
		k.held += 1
		if k.held == 1 or k.held % 12 == 0:
			play("charge%d" % mini(k.held / 12, 4))
	if (k.held > 0 and not hold) or s.pt >= AUTO:
		k.dir = _side(pad) if _side(pad) != 0 else k.last
		k.pw = clampf(k.held / FULL, 0.12, 1.0)
		if k.held == 0:
			k.pw = 0.45
		k.wild = k.held > FULL + 5
		s.ph = "run"
		s.pt = 0
	if s.pt % 5 == 0:          # letting go of pad and button together still counts as a side
		k.last = _side(pad)

func _kick() -> void:
	var k: Dictionary = s.k
	s.ph = "fly"
	s.pt = 0
	k.tx = MID + k.dir * (96.0 + 58.0 * k.pw) + rand_float(-14, 14) * (0.4 + k.pw)
	k.tz = 10.0 if k.pw < 0.3 else lerpf(30.0, 128.0, Kit.span(k.pw, 0.3, 1.0))
	k.fly = int(lerpf(46.0, 27.0, k.pw))
	if k.wild:
		k.tx = MID + rand_float(-40, 40)
		k.tz = 0.0
		k.fly = 60
	if k.pw > 0.55:
		s.shoe = {"on": true, "at": SPOT, "z": 20.0, "a": 0.0, "t": 0, "end": 1.0 if k.wild else 0.0}
	s.ball.hit = 5
	s.hold = 3
	s.pops.append({"at": SPOT + Vector2(0, -18), "t": 0, "n": 0, "p": kicker()})
	play("kick" if not k.wild else "whiff")
	_puff(SPOT, 9 if k.pw > 0.5 else 5, 4.5)

func _flight(pad: int) -> void:
	var k: Dictionary = s.k
	var b: Dictionary = s.ball
	_shoe()
	if b.hit > 0:               # the squeeze: 4 ticks on the foot
		b.hit -= 1
		return
	if not k.wild:
		k.bend = lerpf(k.bend, _side(pad) * 1.0, 0.09)
	k.tx += k.bend * 1.7
	b.u += 1.0 / k.fly
	var u: float = b.u
	var before: Vector2 = b.at
	# it leaves straight and bends late: away first, then home
	# he kicks from the side: the ball swings wide first, so that it never crosses the keeper on its way
	var x: float = lerpf(SPOT.x, k.tx, 1.0 - pow(1.0 - u, 3.0)) - (k.dir * 34.0 + k.bend * 30.0) * sin(u * PI) * (1.0 - 0.35 * u)
	b.at = Vector2(x, lerpf(SPOT.y, LINE, u))
	b.z = k.tz * u + sin(u * PI) * (26.0 * k.pw + 8.0)
	if k.wild:
		b.z = absf(sin(u * 9.0)) * 9.0 * (1.0 - u)
	b.a += 0.42 * (1.0 + k.pw) if not k.wild else 0.14
	b.v = b.at - before
	# close to the line the body of the keeper stops it: what looks like a touch is a save
	var close: bool = u > 0.78 and not k.wild and _reach(s.g, Vector2(b.at.x - s.g.x, LINE - b.at.y + b.z + 10.0)) < 13.0
	if u >= 1.0 or close:
		_arrive(close)

func _arrive(touched := false) -> void:
	var b: Dictionary = s.ball
	var g: Dictionary = s.g
	s.ph = "result"
	s.pt = 0
	var off: float = absf(b.at.x - MID)
	if (touched or _reach(g, Vector2(b.at.x - g.x, b.z + 10.0)) < 20.0) and g.hug != "shoe":
		s.out = "save"
		g.hug = "ball"
		s.hold = 6
		play("catch")
		_add(keeper())
	elif off < HALF - 8.0:
		s.out = "goal"
		s.hold = 7
		s.net.x = b.at.x - MID
		s.net.z = b.z + 12.0
		s.net.u = 0.8
		s.net.v = 0.16 + 0.12 * s.k.pw
		b.at.y = NET_Y - 4.0
		b.v = Vector2(0, 0.35)          # the net takes all its speed: it drops down, still turning
		b.vz = 1.0
		play("goal")
		_add(kicker())
	else:
		s.out = "wide"
		b.vz = 2.5
		if off < HALF + 34.0:                  # it hits the bamboo pole, and comes back into the sand
			var out := signf(b.at.x - MID)
			b.at.x = MID + out * (HALF + 14.0)
			b.v = Vector2(out * 3.2, 2.6)
			s.hold = 4
			s.net.x = out * HALF
			s.net.z = b.z
			s.net.v = -0.12
			s.pops.append({"at": Vector2(b.at.x, b.at.y - b.z - 10.0), "t": 0, "n": 0, "p": kicker()})
			if b.z < 45.0:                     # and the slipper hops
				s.slips[0 if out < 0.0 else 1].vz = 7.0
			play("clack")
		else:
			play("oh")

## How far the ball is from the body of the keeper, in his own plane.
func _reach(g: Dictionary, q: Vector2) -> float:
	var p := _keeper_pose(g)
	var best := 999.0
	for pair in [["hip", "chest"], ["chest", "head"], ["chest", "hand_l"], ["chest", "hand_r"], ["hip", "foot_l"], ["hip", "foot_r"]]:
		var a: Vector2 = Vector2(p[pair[0]]) * FAR
		var b: Vector2 = Vector2(p[pair[1]]) * FAR
		var u := clampf((q - a).dot(b - a) / maxf((b - a).length_squared(), 1.0), 0.0, 1.0)
		best = minf(best, q.distance_to(a.lerp(b, u)))
	return best

func _after() -> void:
	var b: Dictionary = s.ball
	_shoe()
	if s.out == "save":
		b.a += 0.02
		return
	if s.k.wild and s.pt < 26 and s.out != "goal":
		b.at += Vector2(0, -0.9)
		b.a += 0.1
		return
	b.vz -= 0.4
	b.z += b.vz
	if b.z < 0.0:
		b.z = 0.0
		b.vz = -b.vz * 0.55
	var v: Vector2 = b.v
	b.at += v
	b.a += v.x * 0.05 + 0.1
	if s.out != "goal" and b.at.y < 372.0:         # the wall, or a drum
		b.at.y = 372.0
		b.v = Vector2(v.x * 0.5, 1.3)
		var drum: bool = b.at.x < 390.0
		play("drum" if drum else "thud")
		s.pops.append({"at": Vector2(b.at.x, 366 - b.z), "t": 0, "n": 0, "p": kicker()})
	elif v.y > 0.0:
		b.v = v * 0.985

func _shoe() -> void:
	var o: Dictionary = s.shoe
	if not o.on:
		return
	o.t += 1
	o.a += 0.33
	var u: float = o.t / 58.0
	if o.end == 0.0:           # an ordinary one: off to the side, over the wall
		o.at = SPOT + Vector2(250 * u, -50 * u)
		o.z = 20 + 520 * u - 330 * u * u
		if o.t > 90:
			o.on = false
	else:                      # the beautiful one: into the arms of the keeper
		var to := Vector2(s.g.x, LINE)
		o.at = SPOT.lerp(to, Kit.ease_io(minf(u, 1.0)))
		o.z = 20 + 330 * sin(minf(u, 1.0) * PI) + 80 * minf(u, 1.0)
		if u >= 0.96 and s.g.st == "ready":
			s.g.hug = "shoe"
			s.g.st = "hug"
			s.g.t = 0
			o.on = false
			play("catch")
		elif u >= 1.0:
			o.on = false

func _keep(pad: int) -> void:
	var g: Dictionary = s.g
	g.t += 1
	var fresh: int = pad & ~int(g.last)
	g.last = pad
	if g.st == "ready":
		g.v = lerpf(g.v, _side(pad) * 2.5, 0.25)
		g.x = clampf(g.x + g.v, MID - 70, MID + 70)
		if fresh & (Kit.PUNCH | Kit.KICK | Kit.JUMP) and s.pt > 6 - 6 * int(s.ph != "aim"):
			g.dir = _side(pad)
			g.lift = lerpf(50.0, 100.0, s.k.pw) if s.ph == "run" else 62.0   # the ring showed how hard: harder goes higher
			if s.ph == "fly":     # he sees the ball already: he goes for its height
				g.lift = clampf(s.k.tz - 6.0, 24.0, 104.0)
			g.st = "dive"
			g.t = 0
			play("jump")
	elif g.st == "dive":
		if g.t > 3 and g.t <= 21:
			g.x += g.dir * 6.2
		elif g.t > 21 and g.t < 36:
			g.x += g.dir * 3.4 * (1.0 - (g.t - 21) / 15.0)
		if g.t == 23:
			play("land")
			_puff(Vector2(g.x + g.dir * 40, LINE), 10, 3.6)
			if g.dir != 0:
				s.marks.append(Vector3(g.x, g.dir, s.n))
				if s.marks.size() > 8:
					s.marks.remove_at(0)
		if g.t > 54 and s.ph in ["aim", "run"]:   # too early: he gets up again
			g.st = "ready"
			g.t = 0

func _puff(at: Vector2, n: int, strong: float) -> void:
	for i in n:
		s.dust.append({"x": at.x + rand_float(-14, 14), "y": at.y + rand_float(-4, 4), "z": 2.0, "vx": rand_float(-strong, strong) * 0.6,
			"vz": rand_float(1.0, strong), "t": rand_int(0, 6), "r": rand_float(4, 10)})
	while s.dust.size() > 40:
		s.dust.pop_front()

func _end() -> void:
	var t: int = s.t - s.over_at
	if s.players > 2:
		for p in s.players:
			if t == 70 and not _won(p):
				play("slap")
				_puff(Vector2(_end_x(p), 470), 6, 3.0)
	elif t == 70 and winner() >= 0:
		play("slap")
		_puff(Vector2(650 if winner() == 0 else 310, 470), 8, 3.0)
	if t > 84 and t < 142 and t % 9 == 0:
		play("clack")
		_puff(Vector2(630 if winner() == 0 else 330, 478), 3, 2.6)
	if t == 20 or t == 100:
		play("cheer")
	if t > 20 and t % 34 == 0:
		play("header")

func _end_x(p: int) -> float:
	return (330.0 if p == 0 else 630.0) if s.players < 3 else 480.0 + (p - (s.players - 1) * 0.5) * (260.0 if s.players == 3 else 226.0)

func finished() -> bool:
	return s.over_at >= 0 and s.t - s.over_at >= ENDING

# ---------------------------------------------------------------- who plays by itself

func bot(p: int) -> int:
	return _brain(p, 1.0) if s.over_at < 0 else 0

## salt changes with every kick, so each one is a new choice.
func _brain(p: int, sharp: float) -> int:
	var salt: int = s.salt
	if p == kicker():
		var pads := [Kit.LEFT, Kit.RIGHT, Kit.RIGHT, Kit.LEFT, 0]
		var side: int = pads[int(Kit.noise(salt) * 4.99)]
		if s.ph == "aim":
			var want := 24 + 34 * Kit.noise(salt + 1)
			if Kit.noise(salt + 2) < 0.11:
				want = 70.0
			return side | (Kit.PUNCH if s.pt > 9 and s.k.held < want else 0)
		if s.ph == "fly" and Kit.noise(salt + 3) < 0.5:
			return Kit.LEFT if Kit.noise(salt + 4) < 0.5 else Kit.RIGHT
		return 0
	if p != keeper():      # in the line: a cheer after a goal or a save
		return Kit.JUMP if s.ph == "result" and s.pt == 8 + p * 4 and Kit.noise(salt + p) < 0.7 else 0
	# the keeper: looks at the shoulders, then goes, a little late; sometimes he only guesses
	var since: int = s.pt - (RUN - TELL) if s.ph == "run" else s.pt + TELL if s.ph == "fly" else -99
	if s.g.st != "ready" or since == -99:
		return (Kit.LEFT if int(s.t / 14) % 2 == 0 else Kit.RIGHT) if s.ph == "aim" and s.g.st == "ready" and s.pt < 56 else 0
	# the ring tells how hard: a soft ball comes late, so he waits for it to be near the top of his dive
	var arrive: float = TELL + 5.0 + lerpf(46.0, 27.0, s.k.pw)
	var late := arrive - 14.0 + (Kit.noise(salt + 5) - 0.5) * 14.0 / sharp
	var side: int = s.k.dir
	if Kit.noise(salt + 6) < 0.2:
		late = 2.0
		side = int(Kit.noise(salt + 7) * 2.99) - 1
	if since < late:
		return 0
	if s.k.wild and Kit.noise(salt + 8) < 0.7:   # he sees the slipper, not the ball
		return 0
	return (Kit.LEFT if side < 0 else Kit.RIGHT if side > 0 else 0) | (Kit.PUNCH if s.t % 2 == 0 else 0)

# ---------------------------------------------------------------- poses

func _keeper_pose(g: Dictionary) -> Dictionary:
	var t: float = g.t
	var hop := absf(sin(s.t * 0.17)) * 4.0
	var ready := {"hip": Vector2(g.v * 2, 72 + hop), "chest": Vector2(g.v * 3, 118 + hop), "head": Vector2(g.v * 3.5, 151 + hop * 1.2),
		"hand_l": Vector2(-52, 98 + hop * 2), "hand_r": Vector2(52, 98 + hop * 2), "foot_l": Vector2(-30, 6 + maxf(-g.v, 0) * 2), "foot_r": Vector2(30, 6 + maxf(g.v, 0) * 2)}
	if g.st == "ready":
		return ready
	if g.st == "hug":
		var u := Kit.overshoot(Kit.span(t, 0, 10))
		var sway := sin(t * 0.16) * 7.0
		return Figure.between(ready, {"hip": Vector2(sway * 0.4, 80), "chest": Vector2(sway, 126), "head": Vector2(sway * 1.6 + 5, 154), "hand_l": Vector2(sway + 14, 116),
			"hand_r": Vector2(sway - 12, 126), "foot_l": Vector2(-16, 6), "foot_r": Vector2(16, 6)}, u)
	var crouch := {"hip": Vector2(-4 * g.dir, 56), "chest": Vector2(6 * g.dir, 98), "head": Vector2(12 * g.dir, 129), "hand_l": Vector2(-40, 60), "hand_r": Vector2(40, 60),
		"foot_l": Vector2(-28, 6), "foot_r": Vector2(28, 6)}
	var d: float = g.dir
	if g.dir == 0:
		var h: float = 58.0 * sin(PI * Kit.span(t, 3, 27))
		var tall := {"hip": Vector2(0, 88 + h), "chest": Vector2(0, 135 + h), "head": Vector2(0, 166 + h), "hand_l": Vector2(-26, 206 + h), "hand_r": Vector2(26, 206 + h),
			"foot_l": Vector2(-20, 6 + h), "foot_r": Vector2(18, 16 + h)}
		if t < 4:
			return Figure.between(ready, crouch, t / 4.0)
		return Figure.between(crouch, tall, Kit.ease_out(Kit.span(t, 3, 10)) * (1.0 - Kit.ease_io(Kit.span(t, 24, 32))))
	var up := lerpf(56.0, g.lift, Kit.ease_out(Kit.span(t, 3, 12))) if t < 12 else lerpf(g.lift, 17.0, Kit.ease_in(Kit.span(t, 12, 23)))
	up += 9.0 * Kit.swell(Kit.span(t, 23, 32))
	var nose := 12.0 * (1.0 - Kit.span(t, 10, 22))
	var kick := sin(t * 0.5) * 9.0 * (1.0 - Kit.span(t, 20, 30))
	var long := {"hip": Vector2(-14 * d, up), "chest": Vector2(33 * d, up + nose), "head": Vector2(62 * d, up + nose * 1.5 + 3), "hand_l": Vector2(98 * d, up + nose * 1.9 + 14),
		"hand_r": Vector2(98 * d, up + nose * 1.9 - 9), "foot_l": Vector2(-84 * d, up - nose + 8 + kick), "foot_r": Vector2(-88 * d, up - nose - 6 - kick)}
	for key: String in long:
		long[key].y = maxf(long[key].y, 7.0)
	if t < 4:
		return Figure.between(ready, crouch, t / 4.0)
	return Figure.between(crouch, long, Kit.ease_out(Kit.span(t, 3, 11)))

func _kicker_look() -> Dictionary:
	var p := kicker()
	var k: Dictionary = s.k
	var pose := Figure.stand(s.t, p)
	var at := START
	var tilt := 0.0
	var mood := "calm"
	var pt: float = s.pt
	match s.ph:
		"aim":
			var u := Kit.span(k.held, 0, FULL)
			var shake := sin(s.t * 1.7) * 3.0 * Kit.span(k.held, 34, FULL + 5)
			pose.hip += Vector2(-10 * u + shake * 0.4, -20 * u)
			pose.chest += Vector2(-4 * u + shake, -26 * u)
			pose.head += Vector2(4 * u + shake, -28 * u)
			pose.hand_a = Vector2(24 - 34 * u, 98 - 6 * u + shake)
			pose.hand_b = Vector2(-24 - 26 * u, 98 + 6 * u - shake)
			pose.foot_b.x -= 16 * u
			if u > 0.9:
				mood = "shock"
		"run":
			var u := pt / RUN
			at = START.lerp(PLANT, Kit.ease_in(u) * 0.35 + u * 0.65)
			var a := pt * 0.52
			pose.foot_a = Vector2(cos(a) * 36, 7 + maxf(-sin(a), 0) * 30)
			pose.foot_b = Vector2(-cos(a) * 36, 7 + maxf(sin(a), 0) * 30)
			pose.hip.y -= 4
			pose.chest += Vector2(13, -4)
			pose.head += Vector2(18, -5)
			pose.hand_a = Vector2(18 - cos(a) * 34, 112)
			pose.hand_b = Vector2(8 + cos(a) * 34, 112)
			var tell := Kit.ease_out(Kit.span(pt, RUN - TELL, RUN - 3))
			tilt = k.dir * 0.3 * tell
			# the far arm opens to the other side, the kicking foot goes far back
			pose.hand_b = pose.hand_b.lerp(Vector2(-k.dir * 58.0, 150) if k.dir != 0 else Vector2(6, 186), tell)
			var back := Kit.ease_io(Kit.span(pt, RUN - 8, RUN))
			pose.foot_a = pose.foot_a.lerp(Vector2(-58, 52), back)
			pose.foot_b = pose.foot_b.lerp(Vector2(0, 7), back)
			pose.chest.x -= 10 * back
		_:
			at = PLANT
			var since := pt if s.ph == "fly" else pt + 30.0
			var swing := Kit.ease_out(Kit.span(since, 0, 4)) * 0.45 + 0.55 * Kit.ease_out(Kit.span(since, 5, 12))
			var home := Kit.ease_io(Kit.span(since, 18, 34))
			tilt = k.dir * 0.3 * (1.0 - home)
			var high := 118.0 if k.pw > 0.5 else 70.0
			var leg := Vector2(-58, 52).lerp(Vector2(40, 18), minf(swing / 0.45, 1.0)).lerp(Vector2(72, high), Kit.span(swing, 0.45, 1.0))
			var kicked := {"hip": Vector2(6, 84 + 5 * swing), "chest": Vector2(-14, 128), "head": Vector2(-14, 158), "hand_a": Vector2(-44, 128), "hand_b": Vector2(46, 142),
				"foot_a": leg, "foot_b": Vector2(0, 7)}
			pose = Figure.between(kicked, pose, home)
			if s.ph != "fly":
				if s.out == "goal":
					mood = "happy"
					var j := Kit.ease_io(Kit.span(pt, 4, 14))
					var hop := absf(sin(pt * 0.22)) * j
					var joy := Figure.stand(s.t, p)
					joy.hand_a = Vector2(48, 178 + 8 * hop)
					joy.hand_b = Vector2(-46, 178 + 8 * hop)
					joy.foot_a.y += 12 * hop
					pose = Figure.between(pose, joy, j)
					at.y -= 18 * hop
				else:
					mood = "shock"
					var sad := Figure.stand(s.t, p)
					sad.hand_a = Vector2(18, 172)
					sad.hand_b = Vector2(-2, 176)
					sad.chest.y -= 6
					pose = Figure.between(pose, sad, Kit.ease_io(Kit.span(pt, 5, 16)))
	return {"at": at, "pose": pose, "tilt": tilt, "mood": mood}

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	_sand(c)
	_net(c)
	if s.over_at >= 0:
		_end_draw(c)
		_dust_draw(c)
		_pops_draw(c)
		return
	for l: Dictionary in s.slips:
		Kit.shadow(c, Vector2(l.x, LINE + 2), 40, l.z)
		if l.z > 0.0:              # knocked up by the ball: it turns in the air
			_slipper(c, Vector2(l.x, LINE - 6 - l.z), -1.35 + l.a if l.x < MID else -1.8 - l.a, 0.95, Color.WHITE)
		else:                      # a post of the goal, standing in the sand
			Kit.Art.put(c, "beach", "slipper_1" if l.x < MID else "slipper_2", Vector2(l.x, LINE + POST_FOOT), Color.WHITE, POST_SIZE)
	if s.players > 2:
		_line_draw(c)
	if s.ph == "swap":
		_swap_draw(c)
		_dust_draw(c)
		_pops_draw(c)
		return
	var b: Dictionary = s.ball
	var behind: bool = b.at.y < LINE - 1.0 and s.out != "save"
	if behind:
		_ball(c)
	_keeper(c)
	if not behind and b.at.y < PLANT.y and s.ph != "aim":
		_ball(c)
	var look := _kicker_look()
	if s.ph == "aim":
		_ring(c)
		_ball(c)
	var at: Vector2 = look.at
	Kit.shadow(c, Vector2(at.x, maxf(at.y, PLANT.y if s.ph != "aim" and s.ph != "run" else at.y)), 84)
	Figure.person(c, at, 1.0, look.pose, kicker(), look.mood, s.t, look.tilt)
	if s.ph == "run":
		_ball(c)
	var o: Dictionary = s.shoe
	if o.on:
		var far := lerpf(1.25, 0.8, Kit.span(o.t, 0, 58))
		Kit.shadow(c, o.at, 34, o.z)
		for i in 3:
			_slipper(c, o.at - Vector2(o.at - SPOT) * 0.07 * (3 - i) - Vector2(0, o.z), o.a - 0.4 * (3 - i), far, Color(1, 1, 1, 0.16 + 0.1 * i), false)
		_slipper(c, o.at - Vector2(0, o.z), o.a, far, Color("4fd06a"))
	if s.players > 2 and s.ph == "aim" and (s.n == 0 or s.pt < 44):     # whose turn it is, in his colour
		_arrow(c, at + Vector2(6, -196), kicker())
		_arrow(c, Vector2(s.g.x, LINE - 166), keeper())
	_dust_draw(c)
	_pops_draw(c)

func _arrow(c: CanvasItem, tip: Vector2, p: int) -> void:
	tip.y -= 6.0 * absf(sin(s.t * 0.12))
	Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[p])

## Whoever waits stands in a line at the left, or runs back to its end.
func _line_draw(c: CanvasItem) -> void:
	var who := range(s.players).filter(_waits)
	who.sort_custom(func(a, b): return s.line[a].at.y < s.line[b].at.y)
	for p: int in who:
		var w: Dictionary = s.line[p]
		var at: Vector2 = w.at
		var size := lerpf(FAR, 1.0, Kit.span(at.y, LINE, START.y))
		var pose := Figure.stand(s.t, p)
		var dir := 1.0
		var mood := "calm"
		if w.run > 0.0:
			var a: float = w.run
			dir = -1.0
			pose.foot_a = Vector2(cos(a) * 34, 7 + maxf(-sin(a), 0) * 26)
			pose.foot_b = Vector2(-cos(a) * 34, 7 + maxf(sin(a), 0) * 26)
			pose.hand_a = Vector2(18 - cos(a) * 32, 110)
			pose.hand_b = Vector2(8 + cos(a) * 32, 110)
		var up := Kit.ease_io(Kit.span(w.t, 0, 8)) * (1.0 - Kit.ease_io(Kit.span(w.t, 28, 38)))
		if up > 0.0:
			mood = "happy"
			var joy := Figure.stand(s.t, p)
			joy.hand_a = Vector2(44, 184)
			joy.hand_b = Vector2(-42, 184)
			pose = Figure.between(pose, joy, up)
		var hop := 16.0 * absf(sin(w.t * 0.22)) * up
		Kit.shadow(c, at, 78, hop)
		Figure.person(c, at - Vector2(0, hop), dir, pose, p, mood, s.t)
		if s.n == 0:
			_arrow(c, at + Vector2(6, -196), p)

func _sand(c: CanvasItem) -> void:
	# a truck of sand was poured on the street for the day
	var edge := PackedVector2Array()
	for i in 25:
		edge.append(Vector2(i * 40.0, 383 + 5 * Kit.noise(i)))
	edge.append(Vector2(960, 540))
	edge.append(Vector2(0, 540))
	c.draw_colored_polygon(edge, SAND)
	c.draw_polyline(edge.slice(0, 25), SAND.lightened(0.45), 5)
	c.draw_rect(Rect2(0, 440, 960, 100), Color("e2b56c", 0.35))
	c.draw_rect(Rect2(0, 500, 960, 40), Color("c98f4e", 0.25))
	for i in 46:               # little waves of sand and old footprints
		var at := Vector2(960 * Kit.noise(i + 100), 398 + 136 * Kit.noise(i + 200))
		var k := (at.y - 360) / 180.0
		c.draw_arc(at, 15 * k + 5, 0.4, PI - 0.4, 6, Color("c9964f", 0.55), 2.5 * k + 0.6)
		c.draw_arc(at + Vector2(0, 2.5), 15 * k + 5, 0.5, PI - 0.5, 6, Color(1, 0.96, 0.8, 0.6), 1.5)
	# the line drawn with the heel
	var line_ := PackedVector2Array()
	for i in 20:
		line_.append(Vector2(MID - HALF + i * HALF / 9.5, LINE + 3 + 3 * Kit.noise(i + 7)))
	c.draw_polyline(line_, Color("a8713a", 0.8), 5)
	c.draw_polyline(line_, Color("ffe9b8", 0.8), 2)
	for m: Vector3 in s.marks:
		for j in 3:
			c.draw_line(Vector2(m.x - m.y * 70, LINE + 4 + j * 5), Vector2(m.x + m.y * 54, LINE + 3 + j * 5), Color("b9803f", 0.6), 3)

## The fishing net behind the goal, on two bamboo poles. The ball pulls it back and it swings.
func _net(c: CanvasItem) -> void:
	var net: Dictionary = s.net
	var pull: float = net.u
	var cols := 13
	var rows := 7
	var grid := []
	for j in rows:
		var row := PackedVector2Array()
		for i in cols:
			var x := (i / (cols - 1.0) - 0.5) * 2.0 * (HALF + 14.0)
			var z := NET_TOP * (1.0 - j / (rows - 1.0))
			var sag := (9.0 + 34.0 * pull) * sin(PI * i / (cols - 1.0)) * (1.0 - j / (rows - 1.0))
			var from := Vector2(x - float(net.x), z - float(net.z))
			var near := exp(-from.length_squared() / 9000.0)
			var p := Vector2(x, sag - z)
			p -= Vector2(from.x, -from.y) * near * clampf(pull, -0.7, 1.0) * 0.8        # it gathers round the ball
			p += Vector2(0, -40.0 * near * pull) + Vector2(2.0 * sin(s.t * 0.04 + i * 0.6 + j), 0) * sin(PI * j / (rows - 1.0))
			row.append(Vector2(MID, NET_Y) + p)
		grid.append(row)
	c.draw_colored_polygon(PackedVector2Array([grid[0][0], grid[0][6], grid[0][cols - 1], grid[rows - 1][cols - 1], grid[rows - 1][0]]), Color(0.08, 0.12, 0.3, 0.2))
	var threads := PackedVector2Array()
	for j in rows - 1:
		for i in cols - 1:
			var a: PackedVector2Array = grid[j]
			var b: PackedVector2Array = grid[j + 1]
			threads.append_array(PackedVector2Array([a[i], b[i + 1], a[i + 1], b[i]]))
	c.draw_multiline(threads, Color(0.12, 0.1, 0.25, 0.35), 4.0)
	c.draw_multiline(threads, Color(1, 1, 1, 0.8), 2.0)
	var top: PackedVector2Array = grid[0]
	c.draw_polyline(top, Kit.INK, 7)
	c.draw_polyline(top, Color("fff1cf"), 3.5)
	for i in range(1, cols - 1, 2):                      # the corks
		Kit.disc(c, top[i], 5, Color("e8483b") if i % 4 == 1 else Color("fff1cf"), 2.5)
	for k in [-1.0, 1.0]:
		var x: float = MID + k * (HALF + 14.0)
		var lean: float = -k * 3.0 * pull
		Kit.limb(c, Vector2(x, NET_Y + 6), Vector2(x + lean, NET_Y - NET_TOP - 14), 6, 5, Color("c9a24a"))
		for z in [40.0, 90.0, 140.0]:
			c.draw_line(Vector2(x - 5, NET_Y - z), Vector2(x + 5, NET_Y - z), Color("7d5a22"), 3)

func _ring(c: CanvasItem) -> void:
	var held: float = s.k.held
	if held <= 0:
		return
	var u := Kit.span(held, 0, FULL)
	var col := Color.WHITE.lerp(Color("ffd23a"), minf(u * 2, 1)).lerp(Color("ff3344"), Kit.span(u, 0.6, 1.0))
	var r := 24.0 + 26.0 * u + (sin(s.t * 1.9) * 4 if held > FULL else 0.0)
	c.draw_set_transform(SPOT + Vector2(0, 2), 0.0, Vector2(1, 0.4))
	c.draw_arc(Vector2.ZERO, r, 0, TAU, 28, Kit.INK, 11)
	c.draw_arc(Vector2.ZERO, r, 0, TAU, 28, col, 6)
	c.draw_set_transform(Vector2.ZERO)

func _ball(c: CanvasItem) -> void:
	var b: Dictionary = s.ball
	var at: Vector2 = b.at
	var r := lerpf(12.5, 19.0, Kit.span(at.y, LINE, SPOT.y))
	Kit.shadow(c, at, r * 2.3, b.z)
	var pos := at - Vector2(0, b.z + r)
	if s.ph == "fly" and b.hit == 0 and not s.k.wild:
		for i in range(1, 5):
			var q: Vector2 = pos - Vector2(b.v.x, b.v.y * 1.6) * i * 0.9
			c.draw_circle(q, r * (1.0 - i * 0.16), Color(1, 1, 1, 0.42 - i * 0.08))
	if s.out == "save":
		return                 # it is in the gloves: the keeper draws it
	_leather(c, pos, r, b.a, Vector2(1.28, 0.76) if b.hit > 0 else Vector2.ONE)

func _leather(c: CanvasItem, pos: Vector2, r: float, a: float, squash: Vector2) -> void:
	# the shared ball, as wide as the old one with its ink; it turns with a, squashed in the world, not with the turn
	var gold: bool = _golden()
	var k := (2.0 * r + 6.0) / 33.0
	c.draw_set_transform_matrix(Transform2D(0.0, squash * k, 0.0, pos) * Transform2D(a, Vector2.ZERO))
	Kit.Art.put(c, "beach", "ball", Vector2(0, 17), GOLD if gold else Color.WHITE)
	c.draw_set_transform(Vector2.ZERO)

func _slipper(c: CanvasItem, at: Vector2, a: float, size: float, col: Color, solid := true) -> void:
	# the shared flying slipper, turned around its middle; its toe looks up and right, so turn it by SLIP_TURN
	# to keep the old meaning of a (toe along +x). A ghost of the trail is the same drawing, see-through.
	var k := size * SLIP_SIZE
	c.draw_set_transform(at, a + SLIP_TURN, Vector2(k, k))
	Kit.Art.put(c, "beach", "slipper_flying", Vector2(0, 18.5), Color.WHITE if solid else Color(1, 1, 1, col.a))
	c.draw_set_transform(Vector2.ZERO)

func _keeper(c: CanvasItem) -> void:
	var g: Dictionary = s.g
	var pose := _keeper_pose(g)
	if s.out == "goal" and g.hug != "shoe":           # beaten: down on his bottom, gloves on his head
		var u := Kit.ease_io(Kit.span(s.pt, 6, 22))
		var sob := 3.0 * sin(s.pt * 0.5) * Kit.span(s.pt, 22, 26)
		pose = Figure.between(pose, {"hip": Vector2(0, 20), "chest": Vector2(0, 66 + sob), "head": Vector2(0, 94 + sob), "hand_l": Vector2(-15, 116 + sob), "hand_r": Vector2(15, 116 + sob),
			"foot_l": Vector2(-62, 9), "foot_r": Vector2(62, 9)}, u)
	var mood := "calm"
	var hip: Vector2 = pose.hip
	if s.ph == "result":
		if s.out == "save":
			mood = "happy"
		elif g.hug == "shoe":
			mood = "happy" if s.pt < 24 else "shock"
		else:
			mood = "shock" if s.pt < 22 else "dizzy"
	elif g.st == "hug":
		mood = "happy"
	if s.out == "save":              # the arms close round the ball
		var u := Kit.ease_out(Kit.span(s.pt, 0, 9))
		var hold: Vector2 = Vector2(pose.chest) + Vector2(24.0 * g.dir, 0 if g.dir != 0 else 6)
		if g.st == "ready" or g.dir == 0:
			hold = Vector2(pose.chest) + Vector2(0, 2)
		pose.hand_l = Vector2(pose.hand_l).lerp(hold + Vector2(-11, 2), u)
		pose.hand_r = Vector2(pose.hand_r).lerp(hold + Vector2(11, -2), u)
	Kit.shadow(c, Vector2(g.x + hip.x, LINE), 78 + 46 * int(g.st == "dive" and g.dir != 0), maxf(hip.y - 72, 0))
	Figure.front(c, Vector2(g.x, LINE), pose, keeper(), mood, FAR, s.t)
	var mid: Vector2 = (Vector2(pose.hand_l) + Vector2(pose.hand_r)) * 0.5 * FAR
	var at := Vector2(g.x + mid.x, LINE - mid.y)
	if s.out == "save":
		var from := Vector2(s.ball.at.x, s.ball.at.y - s.ball.z - 12)
		at = from.lerp(at, Kit.ease_out(Kit.span(s.pt, 0, 9)))
		_leather(c, at, 13.0, s.ball.a, Vector2.ONE)
	elif g.hug == "shoe":
		_slipper(c, at, -1.2 + sin(s.t * 0.16) * 0.15, 0.85, Color("4fd06a"))
	if g.hug != "" and s.ph == "result" and s.pt < 40 or g.hug == "shoe":
		for i in 3:                  # love
			var u := fposmod(s.t * 0.024 + i * 0.33, 1.0)
			_heart(c, at + Vector2(sin(u * 7 + i * 2) * 16 + (i - 1) * 16, -40 - 52 * u), 7.0 * Kit.swell(u) + 1.0)

func _heart(c: CanvasItem, at: Vector2, r: float) -> void:
	for pass_ in 2:
		var k := r + 2.5 * (1 - pass_)
		var col := Kit.INK if pass_ == 0 else Color("ff4f79")
		c.draw_circle(at + Vector2(-r * 0.5, 0), k * 0.62, col)
		c.draw_circle(at + Vector2(r * 0.5, 0), k * 0.62, col)
		c.draw_colored_polygon(PackedVector2Array([at + Vector2(-k * 1.08, r * 0.2), at + Vector2(k * 1.08, r * 0.2), at + Vector2(0, k * 1.35)]), col)

## Both run: the one who kicked goes to the goal, the one who kept comes for the ball.
func _swap_draw(c: CanvasItem) -> void:
	var u := Kit.ease_io(float(s.pt) / SWAP)
	var last: bool = s.n == _kicks() - 1
	if last:
		u *= 0.6
	var pair := [[1 - kicker(), Vector2(s.g.x, LINE), START, -1.0], [kicker(), PLANT, Vector2(MID, LINE), 1.0]]
	if s.players > 2:            # the keeper is in the line already; the next one comes to the ball
		pair = [pair[1]]
		if not last:
			var next: int = (kicker() + 1) % int(s.players)
			pair.append([next, s.line[next].at, START, 1.0])
	for one in pair:
		var p: int = one[0]
		var from: Vector2 = one[1]
		var to: Vector2 = one[2]
		var at := from.lerp(to, u) + Vector2(0, 16.0 * sin(u * PI) * float(one[3]) * -1.0)
		var a: float = s.pt * 0.6
		var pose := Figure.stand(s.t, p)
		pose.foot_a = Vector2(cos(a) * 34, 7 + maxf(-sin(a), 0) * 26)
		pose.foot_b = Vector2(-cos(a) * 34, 7 + maxf(sin(a), 0) * 26)
		pose.hand_a = Vector2(18 - cos(a) * 32, 110)
		pose.hand_b = Vector2(8 + cos(a) * 32, 110)
		Kit.shadow(c, at, 80)
		Figure.person(c, at, float(one[3]), pose, p, "calm", s.t)
	var ball := Vector2(s.ball.at).lerp(SPOT, u)
	if s.out == "save":
		ball = Vector2(s.g.x, LINE).lerp(SPOT, u)
	Kit.shadow(c, ball, 38, 60 * sin(u * PI))
	_leather(c, ball - Vector2(0, 16 + 60 * sin(u * PI)), 16, s.pt * 0.3, Vector2.ONE)

func _end_draw(c: CanvasItem) -> void:
	var t: float = s.t - s.over_at
	for p in maxi(s.players, 2):
		var at := Vector2(_end_x(p), 470)
		var from := START.lerp(Vector2(MID, LINE), 0.6) if p == 0 else Vector2(560, 430)
		if s.players > 2:
			from = s.line[p].at
		at = from.lerp(at, Kit.ease_io(Kit.span(t, 0, 20)))
		var pose := Figure.stand(s.t, p)
		var dir := 1.0 if at.x < 480.0 else -1.0
		var mood := "happy"
		if _won(p):          # the ball on the head, again and again
			var beat := fposmod(t - 20.0, 34.0) if t > 20 else 17.0
			var nod := Kit.swell(Kit.span(beat, 26, 34)) + Kit.swell(Kit.span(beat, 0, 7)) * 0.8
			var arms := Kit.ease_io(Kit.span(t, 6, 24))
			pose.hip.y -= 14 * nod
			pose.chest.y -= 15 * nod
			pose.head += Vector2(2, -13 * nod)
			pose.hand_a = pose.hand_a.lerp(Vector2(58, 126 + 10 * nod), arms)
			pose.hand_b = pose.hand_b.lerp(Vector2(-56, 126 + 10 * nod), arms)
			Kit.shadow(c, at, 84)
			Figure.person(c, at, dir, pose, p, mood, s.t)
			var up := 4.0 * (beat / 34.0) * (1.0 - beat / 34.0)
			var ball := at + Vector2(dir * 9, -198 - 160 * up)
			if t < 20:
				ball = Vector2(480, 440).lerp(at + Vector2(dir * 9, -316), Kit.ease_out(t / 20.0))
			_leather(c, ball, 17, t * 0.12, Vector2(1.2, 0.82) if beat < 3 and t > 22 else Vector2.ONE)
		else:                        # and the slipper comes home
			var hit := Kit.span(t, 70, 74) * (1.0 - Kit.span(t, 74, 90))
			var sit := Kit.ease_in(Kit.span(t, 80, 98))
			var bounce := 9.0 * Kit.swell(Kit.span(t, 98, 111))
			mood = "calm" if t < 40 else "shock" if t < 70 else "dizzy"
			pose.head += Vector2(-9.0 * Kit.span(t, 40, 52) * (1.0 - Kit.span(t, 70, 72)), 2)
			pose.hip.y -= 12 * hit
			pose.chest.y -= 24 * hit
			pose.head.y -= 34 * hit
			pose = Figure.between(pose, {"hip": Vector2(-14, 19 + bounce), "chest": Vector2(-20, 67 + bounce), "head": Vector2(-14, 95 + bounce), "hand_a": Vector2(24, 40),
				"hand_b": Vector2(-50, 13), "foot_a": Vector2(64, 9), "foot_b": Vector2(50, 9)}, sit)
			Kit.shadow(c, at, 84 + 50 * sit)
			Figure.person(c, at, dir, pose, p, mood, s.t)
			var head := at + Vector2(pose.head.x * dir, -pose.head.y - 21)
			if t > 34 and t < 70:
				_slipper(c, Vector2(head.x, lerpf(-40, head.y, Kit.ease_in(Kit.span(t, 34, 70)) * 0.5 + 0.5 * Kit.span(t, 34, 70))), t * 0.3, 1.1, Color("4fd06a"))
			elif t >= 70:
				_heap(c, at, t)
				_slipper(c, head + Vector2(0, -26 * Kit.swell(Kit.span(t, 72, 88))), 0.14 * sin(t * 0.1) + TAU * Kit.span(t, 72, 88), 1.1, Color("4fd06a"))
				for i in 3:
					var a := t * 0.11 + i * TAU / 3
					c.draw_circle(head + Vector2(cos(a) * 42, -8 + sin(a) * 9), 6, Kit.INK)
					c.draw_circle(head + Vector2(cos(a) * 42, -8 + sin(a) * 9), 4, Color("ffe14d"))
	for i in 26:                     # paper from the arches
		var fall := t * (1.6 + Kit.noise(i)) - 60 * Kit.noise(i + 30)
		if fall > 0:
			var at := Vector2(960 * Kit.noise(i + 60) + sin(t * 0.08 + i) * 14, fall * 1.7)
			c.draw_set_transform(at, t * 0.1 + i, Vector2(1, sin(t * 0.2 + i)))
			c.draw_rect(Rect2(-5, -4, 10, 8), Color.from_hsv(Kit.noise(i + 90), 0.65, 1.0))
	c.draw_set_transform(Vector2.ZERO)

## And after the first slipper all the others: every one that ever flew over the wall. They pile up round the loser.
func _heap(c: CanvasItem, at: Vector2, t: float) -> void:
	for i in 22:
		var land := 84.0 + i * 2.6
		var u := Kit.span(t, land - 22, land)
		if u <= 0.0:
			continue
		var row := 0 if i < 9 else 1 if i < 16 else 2
		var first: int = [0, 9, 16][row]
		var many: int = [9, 7, 6][row]
		var x := (i - first - (many - 1) * 0.5) * (26.0 - 2.0 * row) + 10.0 * Kit.noise(i * 7)
		if row == 2:
			x += 24.0 * signf(x + 0.1)            # his face stays free
		var y := 12.0 - row * 17.0 - 6.0 * Kit.noise(i + 40)
		var hop := 16.0 * Kit.swell(Kit.span(t, land, land + 9))
		_slipper(c, at + Vector2(x, lerpf(-560.0, y, Kit.ease_in(u) * 0.4 + 0.6 * u) - hop), TAU * Kit.noise(i + 5) + t * 0.3 * (1.0 - floorf(u)), 0.95, Color("4fd06a"))

func _dust_draw(c: CanvasItem) -> void:
	for d: Dictionary in s.dust:
		var u: float = d.t / 30.0
		c.draw_circle(Vector2(d.x, d.y - d.z), d.r * (0.6 + 0.9 * u), Color("c08a48", 0.45 * (1.0 - u)))
		c.draw_circle(Vector2(d.x, d.y - d.z - 1), d.r * (0.45 + 0.8 * u), Color(1.0, 0.93, 0.74, 0.9 * (1.0 - u)))

func _pops_draw(c: CanvasItem) -> void:
	for q: Dictionary in s.pops:
		Kit.burst(c, q.at, q.t, 66.0 if q.n > 0 else 42.0, Color("ffe14d"), int(q.at.x))
		if q.n > 0:
			Kit.text(c, str(q.n), Vector2(q.at.x, maxf(q.at.y - 28 - 40 * Kit.ease_out(Kit.span(q.t, 0, 14)), 90)), 40 if q.n < 200 else 56, Color(Hero.CLOTH[q.p].lightened(0.6), 1.0 - Kit.span(q.t, 34, 45)))

func make_sounds() -> Dictionary:
	var out := {
		"step": Synth.hiss(0.09, 0.35, 0.75),
		"kick": Synth.mix([Synth.tone(170, 48, 0.2, 0.75), Synth.hiss(0.05, 0.6, 0.1), Synth.hiss(0.25, 0.2, 0.7)]),
		"whiff": Synth.mix([Synth.tone(500, 1500, 0.5, 0.22, "triangle"), Synth.tone(90, 60, 0.12, 0.35)]),
		"jump": Synth.mix([Synth.hiss(0.22, 0.35, 0.6), Synth.tone(210, 330, 0.12, 0.2, "triangle")]),
		"land": Synth.mix([Synth.tone(95, 42, 0.2, 0.6), Synth.hiss(0.3, 0.45, 0.8)]),
		"catch": Synth.mix([Synth.hiss(0.06, 0.8, 0.35), Synth.tone(260, 130, 0.14, 0.5), Synth.after(Synth.hiss(0.01, 0.1, 0.1), Synth.tone(620, 830, 0.25, 0.2, "triangle"), 0.1)]),
		"goal": Synth.mix([Synth.hiss(1.0, 0.35, 0.78), Synth.tone(330, 440, 0.7, 0.12, "saw"), Synth.tone(415, 554, 0.7, 0.1, "saw")]),
		"oh": Synth.mix([Synth.hiss(0.6, 0.2, 0.8), Synth.tone(330, 190, 0.6, 0.15, "saw")]),
		"drum": Synth.mix([Synth.tone(150, 82, 0.4, 0.8), Synth.after(Synth.tone(260, 180, 0.1, 0.35), Synth.tone(300, 200, 0.12, 0.3), 0.13)]),
		"thud": Synth.mix([Synth.tone(130, 60, 0.15, 0.55), Synth.hiss(0.08, 0.35, 0.4)]),
		"clack": Synth.mix([Synth.hiss(0.05, 0.7, 0.1), Synth.tone(720, 300, 0.1, 0.4, "square")]),
		"slap": Synth.mix([Synth.hiss(0.07, 0.9, 0.05), Synth.tone(400, 130, 0.18, 0.5)]),
		"header": Synth.tone(300, 170, 0.1, 0.4),
		"whistle": Synth.mix([Synth.tone(2300, 2360, 0.3, 0.16), Synth.tone(2420, 2380, 0.3, 0.14), Synth.hiss(0.25, 0.05, 0.1)]),
		"cheer": Synth.mix([Synth.hiss(1.7, 0.35, 0.78), Synth.after(Synth.tone(523, 523, 0.16, 0.18, "square"), Synth.after(Synth.tone(659, 659, 0.16, 0.18, "square"), Synth.tone(784, 784, 0.6, 0.2, "square"), 0.15), 0.15)]),
	}
	for i in 5:
		out["charge%d" % i] = Synth.tone(170 + i * 70, 200 + i * 85, 0.16, 0.22, "triangle")
	return out
