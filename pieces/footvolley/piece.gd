extends "res://kit/piece.gd"
## FOOTVOLLEY. A sand court on the sea front of Fortaleza, a net, a ball, and no hands.
##
## Controls: walk; KICK drives the ball long; JUMP under it heads it short and fast; GUARD takes it on the chest and lifts it
## high; PUNCH (hands are not allowed) is a dive that reaches far and costs a mouthful of sand. The held direction aims.
##
## Storyboard
##   0.0  the ball drops at the server's feet, a ring on the sand already shows where it will fall next.
##   1.0  serve: slow and high, always at the other player. Each touch: 3 ticks of stillness, the ball flattens, sand jumps,
##        then it leaves spinning. The next arc is a little faster than the last.
##   lost point: the ball digs a crater, the loser dives too late, slides, gets up with a mask of sand and spits it out.
##        The caramel dog, which followed the ball with its nose, barks. A green coconut joins the winner's row.
##   rally of 6: the ball catches fire in gold: three coconuts.
##   19 s every ball is golden from the serve.
##   24 s the point in play is the last one, and it speeds up. If nobody drops it for 4 seconds the ball itself gives up: bang.
##   end  the winner juggles the ball under confetti; the loser is planted head down in the sand, legs waving.
const Body := preload("res://pieces/footvolley/body.gd")
const NET := 480.0
const NET_TOP := 168.0
const NET_LOW := 88.0
const SKEW := 26.0            # the net leans over the depth, so it is seen as a surface
const NEAR := 484.0
const FAR := 392.0
const PLAY := 24 * 60
const GOLDEN := 19 * 60
const LIMIT := PLAY + 240
const ENDING := 165
const DIVE := 54
const SAND := Color("f2cf94")
const GOLD := Color("ffd23f")
const BALL_SIZE := 42.0 / 33.0   # the shared ball drawing, as wide as the round ball of radius 18 with its ink
const BALL_MID := 17.0   # height of the middle of the ball above the foot of its drawing
const GOLD_TINT := Color(1.0, 0.8, 0.32)   # the shared ball has no golden one: it is tinted
const NUT_SIZE := 0.8   # the shared coconut, as wide as the score nuts were

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Footvolley", "city": "fortaleza", "seconds": 24, "players": 4}

func start() -> void:
	if s.players == 1:
		s.heroes.append(Hero.make(1, 700.0, 440.0, -1))
	s.heroes[0].x = 190.0
	s.heroes[1].x = 700.0
	for h in s.heroes:
		h.y = 440.0
		h.sand = 0.0
		h.dx = 0.0
		h.dy = 0.0
	s.rival = 0
	s.nuts = [0, 0]
	s.mode = "serve"
	s.mt = 0
	s.server = 0
	s.rally = 0
	s.hold = 0
	s.net = 0.0          # how hard the net shakes
	s.winner = -1
	s.last = 1           # who won the last point
	s.brain = [{}, {}]
	s.grains = []
	s.marks = []         # craters and slides: {x, y, t, w}
	s.pops = []
	s.trail = []
	s.dog = 0            # ticks of barking left
	s.confetti = []
	s.ball = {"x": 250.0, "y": 440.0, "z": 190.0, "vx": 0.0, "vy": 0.0, "vz": 0.0, "g": 0.4, "a": 0.0, "va": 0.0, "sq": 0.0, "to": -1,
		"left": 0, "lx": 0.0, "ly": 0.0, "gold": false, "fx": 250.0, "fz": 190.0, "fy": 440.0, "gone": false, "full": 1}

	s.luck = 0
	s.court = [0, 1]     # three friends: who plays on the left and on the right
	s.bench = -1         # and who waits
	s.sat = 0
	s.best = []
	if s.players > 2:
		s.luck = rand_int(0, 9999)          # places turn with each game
		s.nuts = []
		s.brain = []
		for i in s.players:
			s.nuts.append(0)
			s.brain.append({})
		if s.players == 3:
			s.court = [int(s.luck) % 3, (int(s.luck) + 1 + int(s.luck / 3) % 2) % 3]
			s.bench = 3 - int(s.court[0]) - int(s.court[1])
			s.server = s.court[0]
		else:
			s.server = (4 - int(s.luck) % 4) % 4             # the one whose place is the first
		for i in s.players:
			var at := _home(i)
			s.heroes[i].x = at.x
			s.heroes[i].y = at.y
			s.heroes[i].dir = int(face_of(i))

const BENCH := Vector2(404, 384)

## 0 the left half of the court, 1 the right one.
func side(i: int) -> int:
	if s.players == 3:
		return 0 if i == s.court[0] or i == s.bench else 1
	if s.players == 4:
		return ((i + int(s.luck)) % 4) / 2
	return i

func face_of(i: int) -> float:
	return 1.0 if side(i) == 0 else -1.0

## Where he waits for the ball: two partners share their half, one at the net and one at the back.
func _home(i: int) -> Vector2:
	if i == s.bench:
		return BENCH
	if s.players == 4:
		return Vector2(NET - face_of(i) * (138.0 if (i + int(s.luck)) % 2 else 312.0), 418.0 if (i + int(s.luck)) % 2 else 458.0)
	return Vector2(NET - face_of(i) * 235.0, 440.0)

## The partner of four, or himself.
func _partner(i: int) -> int:
	for k in s.players:
		if s.players == 4 and k != i and side(k) == side(i):
			return k
	return i

## Who must play the ball that i sends over: the other one; of two partners the one who did not play last.
func _receiver(i: int) -> int:
	if s.players < 3:
		return 1 - i
	if s.players == 3:
		return s.court[1] if i == s.court[0] else s.court[0]
	var a := -1
	for k in 4:
		if side(k) != side(i) and (a < 0 or int(s.heroes[k].get("touch", -99)) < int(s.heroes[a].get("touch", -99))):
			a = k
	return a

func _many() -> int:
	return maxi(s.players, 2)

func tick(inputs: Array) -> void:
	_dust()
	if s.hold > 0:
		s.hold -= 1
		return
	s.mt += 1
	s.net *= 0.93
	s.dog = maxi(s.dog - 1, 0)
	var b: Dictionary = s.ball
	b.sq *= 0.82
	for i in _many():
		var h: Dictionary = s.heroes[i]
		var input := 0
		if i < s.players:
			input = inputs[i]
		else:
			input = _think(i)
		if s.mode == "end":
			input = 0
		_move(h, i, input)
	if s.players == 4 and s.mode != "end":
		_part()
	s.sat = s.sat + 1 if s.bench >= 0 else 0
	match s.mode:
		"serve":
			_serve()
		"rally":
			_fly()
			if s.mode == "rally":
				_touch()
		"point":
			_loose()
			if s.mt >= 56:
				if s.t >= PLAY:
					_finish()
				elif s.players == 3:
					_change()
				else:
					s.mode = "serve"
					s.mt = 0
					if s.players < 3:
						s.server = 1 - int(s.last)   # who lost the point serves
					s.rally = 0
					b.fx = b.x
					b.fy = b.y
					b.fz = b.z
					b.gold = s.t >= GOLDEN
		"change":
			if s.mt >= 34:
				s.mode = "serve"
				s.mt = 0
				s.rally = 0
				b.fx = b.x
				b.fy = b.y
				b.fz = b.z
				b.gold = s.t >= GOLDEN
		"end":
			_party()

## Three friends: whoever dropped the ball leaps to the bench, and the one who waited leaps to his place and serves.
func _change() -> void:
	s.mode = "change"
	s.mt = 0
	var out: int = s.server
	var in_: int = s.bench
	s.court[side(out)] = in_
	s.bench = out
	s.server = in_
	s.sat = 0
	for i: int in [out, in_]:
		_leap(i, _home(i))
	play("whoosh")

func _leap(i: int, to: Vector2) -> void:
	var h: Dictionary = s.heroes[i]
	h.st = "leap"
	h.t = 0
	h.x0 = h.x
	h.y0 = h.y
	h.x1 = to.x
	h.y1 = to.y
	h.air = -1

## Partners never stand on the same point: they slide apart, both by the same.
func _part() -> void:
	for i in 4:
		var k := _partner(i)
		if k > i:
			var a: Dictionary = s.heroes[i]
			var b: Dictionary = s.heroes[k]
			if absf(a.x - b.x) < 56.0 and absf(a.y - b.y) < 22.0:
				var way := 1.0 if b.x > a.x or b.x == a.x and int(s.luck) % 2 == 0 else -1.0
				a.x -= way * 1.8
				b.x += way * 1.8

func _move(h: Dictionary, i: int, input: int) -> void:
	var f := face_of(i)
	h.sand = maxf(float(h.sand) - (0.012 if h.st != "dive" else 0.0), 0.0)
	if h.st == "leap":
		h.t += 1
		var u := Kit.span(h.t, 0, 30)
		h.x = lerpf(h.x0, h.x1, u)
		h.y = lerpf(h.y0, h.y1, u)
		h.z = (70.0 + 0.16 * absf(h.x1 - h.x0)) * sin(u * PI)
		h.dir = 1 if h.x1 > h.x0 else -1
		if u >= 1.0:
			h.st = "idle"
			h.t = 0
			h.z = 0.0
			_spray(h.x, h.y, 5, 0.0)
		return
	if i == s.bench and s.mode != "end":
		h.t += 1
		if input & ~int(h.last) & (Kit.PUNCH | Kit.KICK | Kit.JUMP | Kit.GUARD):   # whoever waits may shout
			h.shout = s.t
			play("chest")
		h.last = input
		return
	if s.players > 2 and h.st in ["win", "planted"]:
		h.t += 1
		var u := Kit.span(h.t, 0, 14)
		h.x = lerpf(h.from, h.x1, u)
		h.y = lerpf(h.y0, h.y1, u)
		h.z = 60.0 * sin(u * PI) if h.st == "win" and absf(h.x1 - h.from) > 30.0 else 0.0
		return
	if h.st in ["win", "planted"]:
		h.t += 1
		if h.st == "planted":   # a big leap to the middle of his own half
			h.x = lerpf(h.from, NET - f * 230.0, Kit.span(h.t, 0, 14))
		return
	if h.st == "dive":
		h.t += 1
		h.last = input
		var go := 9.0 * (1.0 - Kit.span(h.t, 12, 30)) if h.t > 2 else 0.0
		if (NET - h.x) * f < 150.0 and h.dx == f and h.t > 2:   # he stops at the net, and the net feels it
			if go > 5.0 and s.net < 0.3:
				s.net = 1.0
				play("net")
			go = 0.0
		h.x += h.dx * go
		h.y += h.dy * go * 0.6
		h.z = 34.0 * Kit.swell(Kit.span(h.t, 1, 17))
		if h.t == 17:
			play("thud")
			_spray(h.x + h.dx * 60.0, h.y, 12, h.dx * 3.0)
			h.sand = 1.0
		if h.t > 17 and h.t < 27 and h.t % 3 == 0:
			_spray(h.x + h.dx * 70.0, h.y, 3, h.dx * 3.0)
		if h.t == 44:
			play("spit")
			_spray(h.x + h.dx * 40.0, h.y, 5, h.dx * 3.0, 118.0)
		if h.t >= DIVE:
			h.st = "idle"
			h.t = 0
			h.z = 0.0
	else:
		if s.mode == "serve" and s.server == i:   # the server goes to the ball by himself; he only chooses when to kick
			var want := NET - f * 292.0
			var kick := input & Kit.KICK
			input = 0
			if absf(want - h.x) > 4.0:
				input = Kit.RIGHT if want > h.x else Kit.LEFT
			elif absf(440.0 - h.y) > 3.0:
				input = Kit.DOWN if h.y < 440.0 else Kit.UP
			if input == 0 and s.mt >= 26 and h.st != "kick" and (kick or s.mt >= 48):   # only once the server stands at the ball
				input = Kit.KICK
				h.last = 0
		if input & Kit.PUNCH and not (int(h.last) & Kit.PUNCH) and h.st in ["idle", "walk", "guard"] and s.mode == "rally":
			_dive(h, i, input)
			h.last = input
		else:
			Hero.step(h, input & ~Kit.PUNCH)
	h.dir = int(f)
	h.x = clampf(h.x, 44.0, NET - 52.0) if side(i) == 0 else clampf(h.x, NET + 52.0, 916.0)
	h.y = clampf(h.y, FAR + 8.0, NEAR - 6.0)

func _dive(h: Dictionary, i: int, input: int) -> void:
	var dx := float(int(input & Kit.RIGHT != 0) - int(input & Kit.LEFT != 0))
	var dy := float(int(input & Kit.DOWN != 0) - int(input & Kit.UP != 0))
	h.dx = dx if dx != 0.0 else face_of(i)
	h.dy = dy
	h.st = "dive"
	h.t = 0
	h.buf = 0
	play("whoosh")

# ---------------------------------------------------------------- the ball

func _serve() -> void:
	var b: Dictionary = s.ball
	var i: int = s.server
	var h: Dictionary = s.heroes[i]
	var f := face_of(i)
	var spot := NET - f * 230.0
	var u := Kit.span(s.mt, 0, 24)
	b.x = lerpf(b.fx, spot, u)
	b.y = lerpf(b.fy, 442.0, u)
	b.z = lerpf(b.fz, 0.0, u * u) + 70.0 * Kit.swell(u) + 26.0 * Kit.swell(Kit.span(s.mt, 24, 40))
	b.a += 0.12 * f * (1.0 - Kit.span(s.mt, 30, 42))
	if s.mt == 24:
		b.sq = 0.3
		play("thud")
		_spray(b.x, b.y, 5, 0.0)
	if h.st == "kick" and h.t == 9:
		_send(i, "serve", 0)
		s.mode = "rally"
		s.mt = 0

func _touch() -> void:
	var to: int = s.ball.to
	_try_touch(to)
	var help := _partner(to)          # his partner may help
	if help != to and s.mode == "rally" and s.ball.to == to:
		_try_touch(help)

func _try_touch(i: int) -> void:
	var b: Dictionary = s.ball
	var h: Dictionary = s.heroes[i]
	var f := face_of(i)
	if (b.x - NET) * f > 0.0:
		return
	var ahead: float = (b.x - h.x) * f
	var deep := absf(b.y - h.y)
	var how := ""
	if h.st == "kick" and h.t >= 3 and h.t <= 15 and ahead > -40.0 and ahead < 108.0 and deep < 48.0 and b.z < 120.0:
		how = "kick"
	elif h.st == "jump" and ahead > -46.0 and ahead < 72.0 and deep < 48.0 and b.z - h.z > 118.0 and b.z - h.z < 228.0:
		how = "head"
		h.air = 0
	elif h.st == "guard" and ahead > -42.0 and ahead < 62.0 and deep < 48.0 and b.z > 60.0 and b.z < 176.0:
		how = "chest"
	elif h.st == "dive" and h.t <= 18 and absf(b.x - h.x - h.dx * 40.0) < 88.0 and deep < 62.0 and b.z < 84.0:
		how = "dive"
	if how == "":
		return
	if s.t >= LIMIT:
		_bang()
		return
	h.touch = s.t
	_send(i, how, int(h.last))

## Sends the ball from its place to the other side. The landing is moved until the other player can get there in time.
func _send(i: int, how: String, aim: int) -> void:
	var b: Dictionary = s.ball
	var f := face_of(i)
	var to := _receiver(i)
	var o: Dictionary = s.heroes[to]
	s.rally += 1
	var quick := maxf(pow(0.965, s.rally - 1), 0.66)
	if s.players == 3:          # somebody waits: these rallies speed up sooner
		quick = maxf(pow(0.895, s.rally - 1), 0.5)
	if s.t > PLAY:
		quick *= 1.0 - 0.18 * Kit.span(s.t, PLAY, LIMIT)
	var air: float = {"serve": 82.0, "kick": 66.0, "head": 48.0, "chest": 84.0, "dive": 88.0}[how]
	var deep: float = {"serve": 235.0, "kick": 320.0, "head": 150.0, "chest": 215.0, "dive": 220.0}[how]
	var push := float(int(aim & Kit.RIGHT != 0) - int(aim & Kit.LEFT != 0)) * f
	var lift := float(int(aim & Kit.DOWN != 0) - int(aim & Kit.UP != 0))
	var time := maxf(roundf(air * quick), 30.0)
	var goal := Vector2(NET + f * clampf(deep + push * 85.0 + rand_float(-24, 24), 90.0, 420.0), clampf(438.0 + lift * 34.0 + rand_float(-16, 16), FAR + 14.0, NEAR - 10.0))
	if how == "serve":
		goal = goal.lerp(Vector2(o.x, o.y), 0.4)
		goal.x = NET + f * clampf(absf(goal.x - NET), 100.0, 400.0)
	var busy := 13.0
	if o.st == "dive":
		busy += DIVE - int(o.t)
	elif o.st in ["kick", "jump"]:
		busy += 12.0
	for n in 24:   # no ball that nobody could reach
		var need := maxf(absf(goal.x - o.x) - 45.0, 0.0) / Hero.WALK_X + maxf(absf(goal.y - o.y) - 30.0, 0.0) / Hero.WALK_Y
		if need <= time - busy:
			break
		goal = goal.lerp(Vector2(o.x, o.y), 0.12)
	b.vx = (goal.x - b.x) / time
	b.vy = (goal.y - b.y) / time
	b.g = 0.42 * pow(66.0 / time, 2.0) * (1.0 if how != "head" else 0.62)
	if how in ["chest", "dive", "serve"]:
		b.g *= 1.35
	b.vz = (0.5 * b.g * time * time - b.z) / time
	var cross: float = (NET - b.x) / b.vx
	for n in 30:   # and none that ends in the net
		if b.z + b.vz * cross - 0.5 * b.g * cross * cross > NET_TOP + 20.0:
			break
		b.g *= 1.08
		b.vz = (0.5 * b.g * time * time - b.z) / time
	var roof: float = minf(b.y, goal.y) - 48.0   # the highest the ball may go and still be all in the picture
	var clear: float = NET_TOP + 20.0 - b.z
	if b.z + b.vz * b.vz / (2.0 * b.g) > roof and clear > 0.0:
		# played close to the net a long ball would climb out of the picture: it rises only to the roof, skims the tape and
		# drops shorter, as late as the other one needs to get there. The arc over the ground is z0 + a x - k x x.
		var near := maxf(absf(NET - b.x), 2.0)
		var room: float = roof - b.z
		var k := pow((sqrt(room) - sqrt(room - clear)) / near, 2.0)
		var a := 2.0 * sqrt(k * room)
		var reach: float = (a + sqrt(a * a + 4.0 * k * b.z)) / (2.0 * k)
		if reach < absf(goal.x - b.x):
			goal.x = b.x + f * reach
			var need := maxf(absf(goal.x - o.x) - 45.0, 0.0) / Hero.WALK_X + maxf(absf(goal.y - o.y) - 30.0, 0.0) / Hero.WALK_Y
			time = maxf(time, ceilf(need + busy))
			b.vx = (goal.x - b.x) / time
			b.vy = (goal.y - b.y) / time
			b.g = 2.0 * k * b.vx * b.vx
			b.vz = a * absf(b.vx)
	b.left = int(time)
	b.full = int(time)
	b.lx = goal.x
	b.ly = goal.y
	b.to = to
	b.sq = 0.42
	b.va = f * (0.3 if how != "chest" else -0.16)
	s.hold = 4 if how == "head" else 3
	s.pops.append({"x": b.x, "y": b.y - b.z, "t": 0, "big": 1.35 if how == "head" else 1.0, "how": how})
	play({"serve": "kick", "kick": "kick", "head": "head", "chest": "chest", "dive": "kick"}[how])
	if how in ["kick", "serve", "dive"]:
		_spray(b.x - f * 20.0, b.y, 9, f * 2.0)
	if s.rally >= 6 and not b.gold:
		b.gold = true
		play("gold")
	s.brain[to] = _plan()

func _fly() -> void:
	var b: Dictionary = s.ball
	var side_before := signf(b.x - NET)
	b.x += b.vx
	b.y += b.vy
	b.z += b.vz - 0.5 * b.g
	b.vz -= b.g
	b.a += b.va
	b.left -= 1
	s.trail.append(Vector3(b.x, b.y, b.z))
	if s.trail.size() > 12:
		s.trail.pop_front()
	if signf(b.x - NET) != side_before and b.z < NET_TOP + 44.0:   # it brushes the tape on the way over
		s.net = 1.0
		b.sq = 0.2
		play("net")
	if b.left <= 0:
		b.z = 0.0
		_land()

func _land() -> void:
	var b: Dictionary = s.ball
	var loser: int = b.to
	var w := _receiver(loser) if s.players > 2 else 1 - loser
	if s.players > 2:
		s.server = loser          # who dropped it serves; with three he goes out
	var worth := 3 if b.gold else 1
	_give(w, worth)
	s.last = w
	s.mode = "point"
	s.mt = 0
	s.hold = 5
	b.sq = 0.5
	b.vz = 7.5
	b.vx *= 0.35
	b.vy *= 0.3
	s.marks.append({"x": b.x, "y": b.y, "t": 0, "w": 46.0})
	if s.marks.size() > 14:
		s.marks.pop_front()
	_spray(b.x, b.y, 22, 0.0)
	s.pops.append({"x": b.x, "y": b.y - 8.0, "t": 0, "big": 1.9 if b.gold else 1.4, "how": "land"})
	play("crater")
	play("cheer")
	s.dog = 50
	var h: Dictionary = s.heroes[loser]
	if h.st != "dive":   # too late, but he goes for it all the same
		h.st = "dive"
		h.t = 0
		h.z = 0.0
		h.air = -1
		h.dx = 1.0 if b.x > h.x else -1.0
		h.dy = clampf((b.y - h.y) / 40.0, -1.0, 1.0)
		play("whoosh")
	Hero.cheer(s.heroes[w])
	if s.players == 4:
		Hero.cheer(s.heroes[_partner(w)])

func _loose() -> void:
	var b: Dictionary = s.ball
	if b.gone:
		return
	b.x += b.vx
	b.y = clampf(b.y + b.vy, FAR, NEAR)
	b.z += b.vz
	b.vz -= 0.5
	b.a += b.va * 0.5
	if b.z < 0.0:
		b.z = 0.0
		b.sq = 0.2 if b.vz < -3.0 else 0.0
		b.vz = -b.vz * 0.5 if b.vz < -2.0 else 0.0
		b.vx *= 0.6
	if s.mt == 50:
		for h in s.heroes:
			if h.st == "cheer":
				h.st = "idle"
				h.t = 0
	s.trail = []

func _bang() -> void:
	var b: Dictionary = s.ball
	b.gone = true
	s.mode = "point"
	s.mt = 0
	s.hold = 6
	play("bang")
	s.pops.append({"x": b.x, "y": b.y - b.z, "t": 0, "big": 2.4, "how": "land"})
	for i in 10:
		s.confetti.append(_flake(b.x, b.y - b.z))

func _give(w: int, n: int) -> void:
	s.nuts[w] += n
	if s.players == 4:           # partners share their points
		s.nuts[_partner(w)] += n
		s.score[_partner(w)] += n * 100
	if w < s.players:
		s.score[w] += n * 100
	else:
		s.rival += n * 100

func _finish() -> void:
	s.mode = "end"
	s.mt = 0
	if s.players > 2:
		_finish_many()
		return
	s.winner = -1 if s.nuts[0] == s.nuts[1] else (0 if s.nuts[0] > s.nuts[1] else 1)
	play("fanfare")
	for i in 2:
		var h: Dictionary = s.heroes[i]
		h.z = 0.0
		h.st = "win" if s.winner == i or s.winner == -1 else "planted"
		h.from = h.x
		h.t = 0
	s.ball.gone = s.winner == -1

## Three and four: the best ones juggle, the others are planted; everybody has a place of his own.
func _finish_many() -> void:
	play("fanfare")
	var top: int = s.nuts.max()
	for i in s.players:
		if s.nuts[i] == top:
			s.best.append(i)
	s.winner = -1 if s.best.size() == s.players else s.best[0]
	var won := 0
	var lost := 0
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		var good: bool = i in s.best
		h.st = "win" if good else "planted"
		h.t = 0
		h.z = 0.0
		h.from = h.x
		h.y0 = h.y
		if s.players == 4:
			var back: bool = (i + int(s.luck)) % 2 == 0
			h.x1 = NET - face_of(i) * (330.0 if back else 160.0)
			h.y1 = 456.0 if back else 432.0
		else:
			h.x1 = [170.0, 350.0, 700.0][won] if good else [610.0, 780.0][lost]
			h.y1 = 440.0 if (won if good else lost) % 2 == 0 else 456.0
			h.dir = 1
		won += int(good)
		lost += int(not good)
	s.bench = -1
	s.ball.gone = s.winner == -1

func _party() -> void:
	if s.mt < 90 and s.mt % 3 == 0:
		s.confetti.append(_flake(rand_float(60, 900), -10.0))
	if s.players > 2 and s.mt == 14 and s.winner >= 0:
		for i in s.players:
			if not i in s.best:
				_spray(s.heroes[i].x, s.heroes[i].y, 12, 0.0)
		play("thud")
	elif s.mt == 14 and s.winner >= 0:
		var l: Dictionary = s.heroes[1 - int(s.winner)]
		_spray(l.x, l.y, 20, 0.0)
		play("thud")
	if s.mt % 34 == 10 and s.winner >= 0:
		play("chest")
	if s.mt % 40 == 20:
		s.dog = 24
		play("bark")

func _flake(x: float, y: float) -> Dictionary:
	return {"x": x, "y": y, "vx": rand_float(-1.6, 1.6), "vy": rand_float(-3.0, 2.0), "n": rand_int(0, 99)}

func _spray(x: float, y: float, n: int, vx: float, z := 4.0) -> void:
	for i in n:
		if s.grains.size() > 44:
			s.grains.pop_front()
		s.grains.append({"x": x + rand_float(-10, 10), "y": y + rand_float(-5, 5), "z": z, "vx": vx + rand_float(-3, 3), "vz": rand_float(1.5, 7.0) if z < 50.0 else rand_float(0.0, 2.0), "r": rand_float(2, 5.5)})

func _dust() -> void:
	for g in s.grains:
		g.x += g.vx
		g.z += g.vz
		g.vz -= 0.45
		g.vx *= 0.97
	s.grains = s.grains.filter(func(g): return g.z > 0.0)
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 30)
	for m in s.marks:
		m.t += 1
	for k in s.confetti:
		k.x += k.vx + sin((s.t + k.n) * 0.1)
		k.y += k.vy
		k.vy = minf(k.vy + 0.12, 2.6)
	s.confetti = s.confetti.filter(func(k): return k.y < 540.0)

func finished() -> bool:
	return s.mode == "end" and s.mt >= ENDING

# ---------------------------------------------------------------- the automatic player (the rival uses the same head)

## What he will do with this ball, decided once: which touch, how badly he places himself, how late he wakes up.
func _plan() -> Dictionary:
	var dice := rand_int(1, 100)
	var slip := rand_int(1, 100) <= 20 + 4 * int(s.rally)
	return {"how": "kick" if dice <= 50 else "head" if dice <= 78 else "chest", "off": rand_float(-14, 14), "wake": rand_int(40, 62) if slip else rand_int(5, 12),
		"aim": rand_int(0, 5)}

## Ticks until the falling ball is at this height.
func _when(z: float) -> float:
	var b: Dictionary = s.ball
	var d: float = b.vz * b.vz + 2.0 * b.g * (b.z - z)
	return (b.vz + sqrt(d)) / b.g if d > 0.0 else -1.0

func _think(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	var b: Dictionary = s.ball
	var f := face_of(p)
	var out := 0
	var want := _home(p)
	var brain: Dictionary = s.brain[p]
	if s.mode == "serve" and s.server == p:
		return Kit.KICK if s.mt == 34 + p * 5 else 0
	if s.mode != "rally" and (s.players < 4 or s.mode != "point"):
		return 0
	if s.mode == "rally" and b.to == p and not brain.is_empty():
		if int(b.full) - int(b.left) < int(brain.wake):
			return 0
		var height: float = {"kick": 62.0, "head": 250.0, "chest": 118.0}[brain.how]
		var w := _when(height)
		if w < 0.0:
			w = float(b.left)
		want = Vector2(b.x + b.vx * w - f * (42.0 if brain.how == "kick" else 10.0) + brain.off, b.y + b.vy * w)
		var far := absf(want.x - h.x)
		if b.left <= 11 and far > 70.0 and h.st in ["idle", "walk"]:
			return Kit.PUNCH | (Kit.RIGHT if want.x > h.x else Kit.LEFT)
		if far < 60.0:
			var a: int = [0, Kit.UP, Kit.DOWN, Kit.RIGHT, Kit.LEFT, Kit.UP][brain.aim]
			if brain.how == "kick" and w <= 8.0:
				return Kit.KICK | a
			if brain.how == "head" and w <= 13.0:
				return Kit.JUMP | (a & (Kit.UP | Kit.DOWN))
			if brain.how == "chest" and w <= 12.0:
				return Kit.GUARD | a
	if absf(want.x - h.x) > 6.0:
		out |= Kit.RIGHT if want.x > h.x else Kit.LEFT
	if absf(want.y - h.y) > 6.0:
		out |= Kit.DOWN if want.y > h.y else Kit.UP
	return out

func bot(p: int) -> int:
	return _think(p)

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	_court(c)
	var b: Dictionary = s.ball
	if s.mode == "rally":
		_ring(c, b)
	_dog(c)
	for i in _many():
		_nuts(c, i)
	if s.players == 4 and s.mode != "end":     # who belongs together: a ring on the sand, yellow on the left, white on the right
		for i in 4:
			c.draw_set_transform(Vector2(s.heroes[i].x, s.heroes[i].y + 2), 0.0, Vector2(1, 0.32))
			c.draw_arc(Vector2.ZERO, 46, 0, TAU, 28, Kit.INK, 10)
			c.draw_arc(Vector2.ZERO, 46, 0, TAU, 28, GOLD if side(i) == 0 else Color("ffffff"), 6)
		c.draw_set_transform(Vector2.ZERO)
	var order := [[437.0, 9]]
	for i in _many():
		order.append([s.heroes[i].y, i])
	if not b.gone and not (s.mode == "end"):
		order.append([b.y + 1.0, 5])
	order.sort_custom(func(m, n): return m[0] < n[0])
	_net(c, true)
	for one in order:
		if one[1] == 9:
			_net(c, false)
		elif one[1] == 5:
			_ball_in_play(c, b)
		else:
			_player(c, one[1])
	if s.players > 2:
		_marks(c)
	for g in s.grains:
		var at := Vector2(g.x, g.y - g.z)
		c.draw_circle(at, g.r + 1.2, Color("8a5a3c"))
		c.draw_circle(at, g.r, SAND.lightened(0.15))
	for p in s.pops:
		Kit.burst(c, Vector2(p.x, p.y), p.t, 34.0 * p.big, Color.WHITE if p.how != "head" else GOLD, int(p.x))
	for k in s.confetti:
		var col: Color = [GOLD, Color("21b8a6"), Color("ff6f91"), Color("fff1d6")][int(k.n) % 4]
		c.draw_set_transform(Vector2(k.x, k.y), (s.t + k.n) * 0.12, Vector2(1.0, 0.3 + 0.7 * absf(sin((s.t + k.n) * 0.09))))
		c.draw_rect(Rect2(-6, -4, 12, 8), col)
	c.draw_set_transform(Vector2.ZERO)

## Three and four: an arrow in his colour over each head at the start, and later over the one whose ball it is.
func _marks(c: CanvasItem) -> void:
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		var mine: bool = s.mode == "rally" and s.ball.to == i or s.mode == "serve" and s.server == i
		if s.t < 100 and s.mode != "end" or mine and s.mode != "end":
			var high := 206.0 if i != s.bench else 132.0
			var tip := Vector2(h.x, h.y - h.z - high - 6.0 * absf(sin(s.t * 0.15)))
			var k := 1.5 if mine else 1.0
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20) * k, tip + Vector2(13, -20) * k]), Hero.CLOTH[i])

func _court(c: CanvasItem) -> void:
	var edge := PackedVector2Array()
	for i in 33:
		edge.append(Vector2(i * 30, 366 + 5 * sin(i * 1.3) + 5 * Kit.noise(i + 70)))
	var land := edge.duplicate()
	land.append(Vector2(960, 540))
	land.append(Vector2(0, 540))
	c.draw_colored_polygon(land, Color("eec088"))
	c.draw_polyline(edge, Color("8a4f4a"), 5)
	c.draw_polyline(edge, Color("ffe4b0"), 2.5)
	c.draw_rect(Rect2(0, 480, 960, 60), Color(0.85, 0.52, 0.42, 0.22))
	c.draw_rect(Rect2(0, 512, 960, 28), Color(0.75, 0.4, 0.42, 0.22))
	for i in 28:   # ripples of the wind
		var y := 380.0 + 155.0 * (i / 28.0)
		var x := 960.0 * Kit.noise(i * 3 + 1)
		var w := 24.0 + 54.0 * Kit.noise(i + 200)
		c.draw_polyline(PackedVector2Array([Vector2(x - w, y), Vector2(x - w * 0.3, y - 3), Vector2(x + w * 0.4, y - 2), Vector2(x + w, y + 1)]), Color("c98d62"), 2)
		c.draw_line(Vector2(x - w * 0.3, y - 1), Vector2(x + w * 0.4, y), Color("ffe2ae"), 2)
	# the tape of the court
	var frame := PackedVector2Array([Vector2(48, FAR - 4), Vector2(912, FAR - 4), Vector2(944, NEAR + 12), Vector2(16, NEAR + 12), Vector2(48, FAR - 4)])
	c.draw_polyline(frame, Color("7d3b4b"), 8)
	c.draw_polyline(frame, Color("2f7fd0"), 5)
	for m in s.marks:
		var a := 0.55 * (1.0 - Kit.span(m.t, 300, 700))
		if a <= 0.0:
			continue
		c.draw_set_transform(Vector2(m.x, m.y), 0.0, Vector2(1, 0.3))
		c.draw_circle(Vector2(0, -4), m.w * 0.62, Color(1, 0.93, 0.74, a))
		c.draw_circle(Vector2.ZERO, m.w * 0.5, Color(0.55, 0.3, 0.26, a))
	c.draw_set_transform(Vector2.ZERO)

## Where the ball will fall: a ring that closes on the point, in the colour of who must play it.
func _ring(c: CanvasItem, b: Dictionary) -> void:
	var u: float = 1.0 - float(b.left) / float(b.full)
	var col: Color = Hero.CLOTH[b.to]
	var pulse := 1.0 + 0.12 * sin(s.t * 0.5)
	c.draw_set_transform(Vector2(b.lx, b.ly), 0.0, Vector2(1, 0.32))
	c.draw_circle(Vector2.ZERO, 26, Color(0.2, 0.05, 0.15, 0.25 + 0.3 * u))
	c.draw_arc(Vector2.ZERO, 30 + 74 * (1.0 - u), 0, TAU, 30, Kit.INK, 15)
	c.draw_arc(Vector2.ZERO, 30 + 74 * (1.0 - u), 0, TAU, 30, col.lightened(0.15), 9)
	c.draw_line(Vector2(-15, -15) * pulse, Vector2(15, 15) * pulse, Color.WHITE, 7)
	c.draw_line(Vector2(-15, 15) * pulse, Vector2(15, -15) * pulse, Color.WHITE, 7)
	c.draw_set_transform(Vector2.ZERO)

func _net_at(u: float, z: float) -> Vector2:
	var y := lerpf(FAR - 6.0, NEAR + 10.0, u)
	var shake: float = s.net * sin(s.t * 0.9 + u * 3.0) * 9.0 * Kit.swell(u)
	return Vector2(NET + SKEW * (1.0 - 2.0 * u) + shake + 1.5 * sin(s.t * 0.05 + u * 4.0) * Kit.swell(u), y - z)

func _net(c: CanvasItem, back: bool) -> void:
	var from := 0.0 if back else 0.5
	var pole := _net_at(0.0 if back else 1.0, 0.0)
	if back:
		Kit.shadow(c, pole, 34)
		_pole(c, pole)
	for i in 8:
		var u := from + 0.5 * i / 7.0
		c.draw_line(_net_at(u, NET_LOW), _net_at(u, NET_TOP), Color("fff4dc"), 2)
	for k in 6:
		var z := lerpf(NET_LOW, NET_TOP, k / 5.0)
		var line := PackedVector2Array()
		for i in 5:
			line.append(_net_at(from + 0.125 * i, z))
		var tape := k == 0 or k == 5
		if tape:
			c.draw_polyline(line, Kit.INK, 13)
		c.draw_polyline(line, Color("ffd84a") if tape else Color("fff4dc"), 7 if tape else 2)
	if not back:
		Kit.shadow(c, pole, 40)
		_pole(c, pole)

func _pole(c: CanvasItem, at: Vector2) -> void:
	Kit.limb(c, at, at - Vector2(0, NET_TOP + 14), 7, 6, Color("b9733f"))
	for i in 5:
		c.draw_line(at - Vector2(7, 20 + i * 34), at - Vector2(-7, 26 + i * 34), Color("7a4428"), 3)
	Kit.disc(c, at - Vector2(0, NET_TOP + 18), 9, Color("ffd84a"))
	c.draw_set_transform(at, 0.0, Vector2(1, 0.4))
	c.draw_circle(Vector2.ZERO, 17, Color("d9a266"))
	c.draw_set_transform(Vector2.ZERO)

func _ball_in_play(c: CanvasItem, b: Dictionary) -> void:
	Kit.shadow(c, Vector2(b.x, b.y), 46, b.z)
	var n: int = s.trail.size()
	for i in n:
		var v: Vector3 = s.trail[i]
		var u := float(i) / n
		var col := Color(1, 0.75, 0.15, 0.55 * u) if b.gold else Color(1, 1, 1, 0.3 * u)
		c.draw_circle(Vector2(v.x, v.y - v.z), (20.0 if b.gold else 13.0) * u, col)
	if b.gold:
		var at := Vector2(b.x, b.y - b.z - 18)
		c.draw_circle(at, 34 + 3 * sin(s.t * 0.4), Color(1, 0.85, 0.25, 0.32))
		for i in 8:
			var a: float = TAU * i / 8.0 + s.t * 0.07
			c.draw_line(at + Vector2(cos(a), sin(a)) * 27, at + Vector2(cos(a), sin(a)) * (36 + 5 * sin(s.t * 0.5 + i * 2)), Color("fff3a0"), 3)
	var way := Vector2(b.vx, -b.vz).angle() if s.mode == "rally" else PI / 2
	_ball(c, Vector2(b.x, b.y - b.z - 18), b.a, b.sq, way, b.gold)

## The shared `ball` drawing, as wide as the round ball of radius 18 with its ink. It turns by `a` around its middle and is
## flattened along its way by `sq`; the golden ball is the same drawing tinted gold.
func _ball(c: CanvasItem, at: Vector2, a: float, sq: float, way: float, gold: bool) -> void:
	var frame := Transform2D(way, at) * Transform2D(0.0, Vector2(1.0 - sq, 1.0 + sq * 0.6), 0.0, Vector2.ZERO) * Transform2D(a - way, Vector2.ZERO)
	c.draw_set_transform_matrix(frame)
	Kit.Art.put(c, "beach", "ball", Vector2(0, BALL_MID * BALL_SIZE), GOLD_TINT if gold else Color.WHITE, BALL_SIZE)
	c.draw_set_transform(Vector2.ZERO)

## Green coconuts lined up behind the court say who is ahead.
func _nuts(c: CanvasItem, i: int) -> void:
	var f := face_of(i)
	if s.players > 2:
		_nuts_of_many(c, i)
		return
	for n in mini(s.nuts[i], 11):
		var fresh: bool = i == int(s.last) and s.mode == "point" and n >= s.nuts[i] - (3 if s.ball.gold else 1)
		var drop := Kit.overshoot(Kit.span(s.mt, 6 + 5 * (n % 3), 22 + 5 * (n % 3))) if fresh else 1.0
		var at := Vector2(NET - f * (404.0 - n * 31.0), 378.0 - 120.0 * (1.0 - drop))
		if drop <= 0.02:
			continue
		Kit.shadow(c, at + Vector2(0, 3), 28)
		Kit.Art.put(c, "beach", "coconut", at + Vector2(0, 1), Color.WHITE, NUT_SIZE)
		# a ribbon in the colour of the player on the stem, as the coloured stem said before whose nuts these are
		c.draw_line(at + Vector2(-5, -28), at + Vector2(8, -31), Kit.INK, 7)
		c.draw_line(at + Vector2(-4, -28.2), at + Vector2(7, -30.8), Hero.CLOTH[i].lightened(0.2), 4)

## With three each has his own row; with four each side has one, with a ribbon for each partner.
func _nuts_of_many(c: CanvasItem, i: int) -> void:
	if s.players == 4 and _partner(i) < i:
		return
	for n in mini(s.nuts[i], 11 if s.players == 4 else 9):
		var fresh: bool = side(i) == side(s.last) and i != s.bench and s.mode == "point" and n >= s.nuts[i] - (3 if s.ball.gold else 1)
		var drop := Kit.overshoot(Kit.span(s.mt, 6 + 5 * (n % 3), 22 + 5 * (n % 3))) if fresh else 1.0
		if drop <= 0.02:
			continue
		var at := Vector2(NET - face_of(i) * (404.0 - n * 31.0), 378.0)
		if s.players == 3:
			at.x = [60.0, 214.0, 640.0][i] + n * 17.0 + (12.0 if n > 4 else 0.0)
			at.y = 376.0 + 5.0 * (n % 2)
		at.y -= 120.0 * (1.0 - drop)
		Kit.shadow(c, at + Vector2(0, 3), 28)
		Kit.Art.put(c, "beach", "coconut", at + Vector2(0, 1), Color.WHITE, NUT_SIZE)
		for k in 2 if s.players == 4 else 1:
			var col: Color = Hero.CLOTH[i if k == 0 else _partner(i)]
			var up := Vector2(0, -8.0 * k)
			c.draw_line(at + Vector2(-5, -28) + up, at + Vector2(8, -31) + up, Kit.INK, 7)
			c.draw_line(at + Vector2(-4, -28.2) + up, at + Vector2(7, -30.8) + up, col.lightened(0.2), 4)

## Whoever waits sits on the sand and counts his points on his fingers.
func _sitting(c: CanvasItem, h: Dictionary, i: int) -> void:
	var at := Vector2(h.x, h.y)
	var loud := Kit.swell(Kit.span(s.t - int(h.get("shout", -99)), 0, 22))
	var p := Body.stand()
	var b := 1.5 * sin(s.t * 0.09)
	p.hip = Vector2(-10, 20)
	p.chest = Vector2(-16, 66 + b)
	p.head = Vector2(-8, 96 + b + 7.0 * loud)
	p.foot_a = Vector2(52, 8)
	p.foot_b = Vector2(44, 8)
	p.hand_a = Vector2(26, 92 + b + 34.0 * loud)
	p.hand_b = Vector2(-46, 12).lerp(Vector2(-40, 128), loud)
	Kit.shadow(c, at + Vector2(10, 2), 120)
	var ball: Dictionary = s.ball
	var gaze := (Vector2(ball.x, ball.y - ball.z) - at + Vector2(0, 96)).normalized()
	Body.paint(c, at, 1.0, p, {"slot": i, "face": "joy" if loud > 0.0 else "calm", "eye": gaze, "clock": s.t, "drag": 0.0, "sand": h.sand}, 0.0, Vector2.ONE)
	var hand := at + Vector2(p.hand_a.x, -p.hand_a.y)
	for n in mini(s.nuts[i], 5):
		var way := Vector2.from_angle(-PI * 0.5 + (n - 2) * 0.42)
		c.draw_line(hand + way * 6, hand + way * 21, Kit.INK, 8)
		c.draw_line(hand + way * 6, hand + way * 20, Body.SKIN[i], 4.5)

## The caramel dog of every Brazilian beach: it watches the ball and gives its opinion.
func _dog(c: CanvasItem) -> void:
	var fur := Color("cf8a45")
	var bark: float = absf(sin(s.dog * 0.4)) if s.dog > 0 else 0.0
	var at := Vector2(556, 382 - 7 * bark)
	Kit.shadow(c, Vector2(556, 382), 66)
	var tail := at + Vector2(27, -20)
	Kit.limb(c, tail, tail + Vector2(13, -17 + 7 * sin(s.t * (0.5 if s.dog > 0 else 0.16))), 5, 3, fur)
	Kit.limb(c, at + Vector2(18, -13), at + Vector2(-9, -35), 14, 11, fur)
	Kit.limb(c, at + Vector2(-9, -29), at + Vector2(-12, -3), 6, 5, fur)
	Kit.limb(c, at + Vector2(16, -5), at + Vector2(2, -3), 7, 5, fur.darkened(0.12))
	c.draw_circle(at + Vector2(-8, -29), 6, Color("f3dcb4"))
	var head := at + Vector2(-13, -51)
	var b: Dictionary = s.ball
	var look: Vector2 = (Vector2(b.x, b.y - b.z) - head).normalized()
	if s.mode == "end":
		look = Vector2(-0.9, -0.3)
	var m := 1.0 if look.x >= 0.0 else -1.0
	var snout := head + Vector2(m * 15, 3 + look.y * 9)
	Kit.limb(c, head + Vector2(-m * 7, -6), head + Vector2(-m * 13, 9 - 9 * bark), 6, 4, fur.darkened(0.4))
	Kit.limb(c, head, snout, 12, 6, fur)
	if bark > 0.25:
		Kit.limb(c, head + Vector2(m * 5, 9), snout + Vector2(-m * 2, 11), 4, 3, Color("d8546a"), 2.0)
	c.draw_circle(snout + Vector2(m * 5, -2), 4, Kit.INK)
	c.draw_circle(head + Vector2(m * 4, -4), 3, Kit.INK)
	c.draw_line(head + Vector2(m * 1, 11), head + Vector2(-m * 9, 13), Color("e0405a"), 4)

func _player(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.heroes[i]
	if i == s.bench and h.st != "leap":
		_sitting(c, h, i)
		return
	var t: float = h.t
	var b: Dictionary = s.ball
	var at := Vector2(h.x, h.y - h.z)
	var f := face_of(i) if s.players < 3 or h.st != "leap" and s.mode != "end" else float(h.dir)
	var p := Body.stand(1.6 * sin(s.t * 0.09 + i * 2))
	var gaze := (Vector2(b.x, b.y - b.z) - at + Vector2(0, 160)).normalized()
	gaze.x *= f
	var look := {"slot": i, "face": "calm", "eye": gaze, "clock": s.t, "drag": 0.0, "sand": h.sand}
	var turn := 0.0
	var squash := Vector2.ONE
	match h.st:
		"walk":
			var way := f * signf(float(int(int(h.last) & Kit.RIGHT != 0) - int(int(h.last) & Kit.LEFT != 0)))
			if way == 0.0:
				way = 1.0
			var a := t * 0.27 * way
			p.foot_a = Vector2(cos(a) * 30, 5 + maxf(-sin(a) * way, 0) * 20)
			p.foot_b = Vector2(-cos(a) * 30, 5 + maxf(sin(a) * way, 0) * 20)
			var bob := absf(sin(a)) * 5
			p.hip += Vector2(0, bob)
			p.chest += Vector2(8 * way, bob)
			p.head += Vector2(10 * way, absf(sin(a - 0.5)) * 5)
			p.hand_a = Vector2(20 - cos(a) * 26, 104)
			p.hand_b = Vector2(-2 + cos(a) * 26, 102)
			look.drag = 9.0
		"kick":
			var back := Kit.swell(Kit.span(t, 0, 8))
			var up := Kit.overshoot(Kit.span(t, 4, 10)) * (1.0 - Kit.ease_io(Kit.span(t, 16, 28)))
			p.foot_a = p.foot_a.lerp(Vector2(82, 78), up) + Vector2(-52, 22) * back * (1.0 - up)
			p.toe = 0.7 * up - 0.5 * back
			p.hip += Vector2(6 * up, 3 * up)
			p.chest += Vector2(-22 * up + 8 * back, -6 * up)
			p.head += Vector2(-22 * up + 10 * back, -8 * up)
			p.hand_a = p.hand_a.lerp(Vector2(-48, 130), up)
			p.hand_b = p.hand_b.lerp(Vector2(44, 140), up)
			look.face = "strain"
			look.drag = 12.0 * up
		"jump":
			var rise := Kit.swell(t / Hero.JUMP_TICKS)
			p.foot_a = Vector2(4, 5 + 34 * rise)
			p.foot_b = Vector2(-34, 5 + 46 * rise)
			p.hand_a = Vector2(36, 116 + 34 * rise)
			p.hand_b = Vector2(-40, 116 + 30 * rise)
			p.chest += Vector2(-6 * rise, 0)
			p.head += Vector2(-12 * rise, 0)
			var hit := Kit.swell(Kit.span(h.air, 0, 12)) if h.air >= 0 else 0.0   # the neck snaps forward on the ball
			p.head += Vector2(30, -3) * hit
			p.chest += Vector2(12, -4) * hit
			look.face = "strain" if hit > 0.0 else "shock"
			look.drag = -14.0 * cos(t / Hero.JUMP_TICKS * PI)
		"guard":
			var u := Kit.ease_out(Kit.span(t, 0, 7))
			var got := Kit.swell(Kit.span(s.t - int(h.get("touch", -99)), 0, 14))
			p.hip += Vector2(8, -6) * u
			p.chest += Vector2(6 + 9 * got, -4 + 5 * got) * u
			p.head += Vector2(-10, -4) * u
			p.hand_a = p.hand_a.lerp(Vector2(-14, 82), u)
			p.hand_b = p.hand_b.lerp(Vector2(-50, 100), u)
			look.face = "strain"
		"cheer":
			var hop := absf(sin(t * 0.17))
			for k in ["hip", "chest", "head"]:
				p[k] += Vector2(0, 14 * hop)
			p.foot_a = Vector2(18, 5 + 16 * hop)
			p.foot_b = Vector2(-20, 5 + 10 * hop)
			p.hand_a = Vector2(36, 186 + 14 * hop)
			p.hand_b = Vector2(-26, 182 + 14 * hop)
			look.face = "joy"
			look.drag = 10.0 * cos(t * 0.17)
		"leap":
			var rise := sin(Kit.span(t, 0, 30) * PI)
			p.foot_a = Vector2(26, 5 + 30 * rise)
			p.foot_b = Vector2(-34, 5 + 24 * rise)
			p.hand_a = Vector2(34, 116 + 60 * rise)
			p.hand_b = Vector2(-34, 116 + 60 * rise)
			look.face = "joy" if i != s.bench else "ouch"
			look.drag = 14.0 * rise
		"dive":
			f = h.dx
			_dive_pose(p, t, look)
			turn = Kit.ease_out(Kit.span(t, 1, 11)) * 1.42 * (1.0 - Kit.ease_io(Kit.span(t, 34, 46)))
			at.y -= 30.0 * sin(turn)   # the body turns around the feet: keep it on the sand
			at.x -= h.dx * 50.0 * sin(turn)
		"win":
			if s.winner < 0:
				var hop2 := absf(sin(t * 0.13 + i))
				at.y -= 18 * hop2
				p.hand_a = Vector2(36, 190)
				p.hand_b = Vector2(-26, 186)
				look.face = "joy"
			else:
				_juggle(p, t, look)
		"planted":
			_planted(c, h, i)
			return
	Kit.shadow(c, Vector2(h.x, h.y), 76 if h.st != "dive" else lerpf(76, 150, sin(turn)), h.z)
	Body.paint(c, at, f, p, look, turn, squash)
	if h.st == "win" and s.winner >= 0:
		var u := fposmod(t, 34.0) / 34.0
		var high := 4.0 * u * (1.0 - u) * 92.0
		_ball(c, Vector2(h.x + f * 14, h.y - 197 - high), t * 0.13, 0.35 * (1.0 - Kit.span(u, 0.0, 0.14)), PI / 2, true)

func _dive_pose(p: Dictionary, t: float, look: Dictionary) -> void:
	var out := Kit.ease_out(Kit.span(t, 1, 9)) * (1.0 - Kit.ease_io(Kit.span(t, 32, 48)))
	var slap := Kit.swell(Kit.span(t, 16, 30))
	p.hip = p.hip.lerp(Vector2(-2, 82), out)
	p.chest = p.chest.lerp(Vector2(4 + 10 * slap, 132), out)
	p.head = p.head.lerp(Vector2(-4 + 22 * slap, 168), out)
	p.hand_a = p.hand_a.lerp(Vector2(22 - 40 * slap, 188), out)
	p.hand_b = p.hand_b.lerp(Vector2(-16 - 20 * slap, 184), out)
	p.foot_a = p.foot_a.lerp(Vector2(-4 - 46 * slap, 4 + 20 * slap), out)   # the legs fold over the back when the face stops
	p.foot_b = p.foot_b.lerp(Vector2(-22 - 52 * slap, 10 + 34 * slap), out)
	look.drag = 16.0 * out
	look.face = "shock" if t < 17 else "ouch"
	if t >= 40:   # up again, he spits
		var spit := Kit.swell(Kit.span(t, 40, 52))
		p.head += Vector2(12, -8) * spit
		p.chest += Vector2(8, -4) * spit
		look.face = "shock"
	look.eye = Vector2(1, 0.3)

func _juggle(p: Dictionary, t: float, look: Dictionary) -> void:
	var u := fposmod(t, 34.0) / 34.0
	var dip := 1.0 - Kit.span(u, 0.0, 0.25) + Kit.span(u, 0.8, 1.0)
	for k in ["hip", "chest", "head"]:
		p[k] += Vector2(0, -9 * dip)
	var sway := sin(t * TAU / 68.0)
	p.hip.x += 9 * sway
	p.hand_a = Vector2(56, 128 + 14 * sway)
	p.hand_b = Vector2(-52, 128 - 14 * sway)
	p.head.x = 8
	look.face = "joy"
	look.drag = 8.0 * sway

## Head down in the sand up to the shoulders; the legs ask for help.
func _planted(c: CanvasItem, h: Dictionary, i: int) -> void:
	var t: float = h.t
	var up := Kit.ease_in(Kit.span(t, 0, 14))
	var at := Vector2(h.x, h.y)
	var p := Body.stand()
	Kit.shadow(c, at, 90)
	if t < 14:
		p.hand_a = p.hand_a.lerp(Vector2(20, 190), up)
		p.hand_b = p.hand_b.lerp(Vector2(-10, 190), up)
		Body.paint(c, at - Vector2(0, 100 * sin(up * PI) + 74 * up), h.dir, p, {"slot": i, "face": "shock", "clock": s.t}, up * PI * 0.98)
		return
	var skin: Color = Body.SKIN[i]
	var cloth: Color = Hero.CLOTH[i]
	var sway := 7.0 * sin(t * 0.21) * (1.0 + Kit.swell(Kit.span(t, 14, 30)))
	var hip := at + Vector2(sway * 0.4, -66)
	for side in [-1.0, 1.0]:
		var kick := sin(t * 0.42 + side * 1.4)
		var root := hip + Vector2(side * 8, 0)
		var foot := at + Vector2(side * (30 + 12 * kick) + sway, -132 - 15 * kick)
		var knee := Kit.joint(root, foot, 42, 42, -side)
		var tone := skin if side > 0.0 else skin.darkened(0.24)
		Kit.limb(c, knee, foot, 11, 8, tone)
		Kit.limb(c, foot, foot + Vector2(side * 10, -9 + 5 * kick), 7, 5, tone)
		Kit.limb(c, root, knee, 16, 14, cloth.darkened(0.28 if side > 0.0 else 0.45))
	Kit.limb(c, at + Vector2(0, -14), hip, 20, 16, cloth)
	c.draw_line(hip + Vector2(-17, 18), hip + Vector2(17, 18), Hero.TRIM[i], 5)
	var heap := PackedVector2Array()
	for k in 13:
		var a := PI + PI * k / 12.0
		heap.append(at + Vector2(cos(a) * 52, 6 + sin(a) * (20 + 5 * Kit.noise(k + 3))))
	Kit.shape(c, heap, SAND, 3.0)
	c.draw_polyline(PackedVector2Array([at + Vector2(-32, -6), at + Vector2(-12, -11), at + Vector2(16, -9)]), Color("ffe9bd"), 4)
	for side in [-1.0, 1.0]:   # the hands push against the ground
		Kit.limb(c, at + Vector2(side * 30, -8), at + Vector2(side * (45 + 3 * sin(t * 0.4)), 3), 7, 7, skin)

func make_sounds() -> Dictionary:
	return {
		"kick": Synth.mix([Synth.tone(210, 70, 0.16, 0.7), Synth.hiss(0.05, 0.4, 0.3)]),
		"head": Synth.mix([Synth.tone(420, 150, 0.12, 0.6, "triangle"), Synth.tone(110, 60, 0.14, 0.5)]),
		"chest": Synth.mix([Synth.tone(130, 85, 0.2, 0.7), Synth.hiss(0.04, 0.2, 0.8)]),
		"net": Synth.mix([Synth.hiss(0.18, 0.3, 0.1), Synth.tone(660, 610, 0.2, 0.15, "triangle")]),
		"whoosh": Synth.hiss(0.24, 0.35, 0.7),
		"thud": Synth.mix([Synth.tone(95, 45, 0.18, 0.6), Synth.hiss(0.16, 0.35, 0.6)]),
		"crater": Synth.mix([Synth.tone(120, 38, 0.34, 0.8), Synth.hiss(0.4, 0.5, 0.55)]),
		"spit": Synth.after(Synth.hiss(0.09, 0.4, 0.05), Synth.hiss(0.07, 0.3, 0.05), 0.12),
		"gold": Synth.after(Synth.tone(880, 1320, 0.16, 0.25, "triangle"), Synth.tone(1760, 1760, 0.4, 0.25, "triangle"), 0.1),
		"bark": Synth.after(Synth.tone(520, 260, 0.09, 0.35, "saw"), Synth.tone(560, 250, 0.1, 0.35, "saw"), 0.16),
		"cheer": Synth.after(Synth.after(Synth.tone(520, 250, 0.09, 0.3, "saw"), Synth.tone(560, 250, 0.1, 0.3, "saw"), 0.2), Synth.tone(587, 587, 0.25, 0.2, "triangle"), 0.3),
		"bang": Synth.mix([Synth.hiss(0.3, 0.9, 0.1), Synth.tone(300, 40, 0.3, 0.8)]),
		"fanfare": Synth.after(Synth.after(Synth.after(Synth.tone(523, 523, 0.18, 0.3, "square"), Synth.tone(659, 659, 0.18, 0.3, "square"), 0.13), Synth.tone(784, 784, 0.18, 0.3, "square"), 0.26), Synth.mix([Synth.tone(1047, 1047, 0.8, 0.3, "square"), Synth.tone(523, 523, 0.8, 0.2, "triangle"), Synth.hiss(0.7, 0.15, 0.3)]), 0.39),
	}
