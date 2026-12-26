extends "res://kit/piece.gd"
## MARBLES in a ring scratched in the red earth of Curitiba, under the araucarias, seen from close. A party game for two.
## PUNCH (or KICK): press to stop the swing of the aim, hold to charge, let go to keep that strength. Both shots go on the beat.
## Storyboard
##  0.0 s  the marbles rain into the ring and bounce; the big one lands last, in the middle. The two kids kneel at the line.
##  0.9 s  a big 3, 2, 1 over the ring; the dotted arrow in front of each shooter swings left and right by itself.
##         Press: the arrow stops and grows; the kid pulls the thumb back, tongue out, trembling more the more it loads.
##  2.4 s  on the beat both thumbs snap at once: a puff of dust at each hand, the two shooters roll at the same time.
##  Hit    glass on glass: 2 or 3 ticks of stillness, both marbles flash white, a spark and a clack, then they part:
##         angle in, angle out, nothing random. A marble that crosses the groove hops over it, +100 in the colour of
##         the one who pushed it, and flies to that kid's heap. The big one weighs four and a half times more: +300.
##  Pebble a rolling marble that passes a pebble jumps a little and lands with a puff; its way does not change.
##  Stay   a shooter that stops inside the ring is shot from where it lies next round, stronger (a gold arrow), and the
##         kid crawls on the knees to it. A shooter that leaves the ring flies back to the line.
##  Laugh  two full shots meet in the middle on the same tick: 7 ticks of stillness, a big flash, the jay flies off, half
##         speed while both shooters roll back out of the ring, and both kids scream with the hands on the cheeks.
##  24 s   the last round: gold numbers, a drum, every marble counts double.
##  End    the kids go back to their heaps. The winner stands and jumps with the bag of marbles over the head;
##         the other sits in the dirt, head down, the pompom of the cap hanging.
const SX := 1.7           # ground to screen: the ring is a circle on the ground, seen from above and in front
const SY := 0.55
const CX := 480.0
const CY := 444.0
const R := 170.0          # the ring, in ground px
const V := 9.0            # the fastest shot, ground px per tick
const DECEL := 0.046      # the earth slows everything by this much per tick
const E := 0.97           # glass gives back almost everything
const SUB := 4
const FILL := 40          # ticks of holding from the weakest to the strongest shot
const AIM := 90           # 3, 2, 1: thirty ticks each
const SPD := TAU / 72.0   # the swing of the aim
const SETTLE := 30
const INTRO := 58
const ROLL_MAX := 175
const FLY := 24
const PLAY_END := 1440    # about here the last round ends
const ENDING := 168
const LAST := 250         # a round takes about this long: one that would end after PLAY_END is the last, and counts double
const SMALL := 9.0
const BIG := 16.0
const SHOOT := 11.0
const M_BIG := 4.5
const HOME := [Vector2(-184, 0), Vector2(184, 0)]
const KID_HOME := [Vector2(-218, 4), Vector2(218, 4)]
const HEAP := [Vector2(-205, 118), Vector2(205, 118)]
const KID := 1.0          # the size the kids are drawn at, against the numbers of the pose
const EARTH := Color("9c5638")
const EARTH_LIT := Color("b56a43")
const EARTH_DARK := Color("6e3a2c")
const GLASS := [Color("38c6c0"), Color("ff6fa8"), Color("9a6cff"), Color("ffb347"), Color("5fbf4a"), Color("6fb6ff")]
const SWIRL := [Color("fff07a"), Color("ffffff"), Color("ffd0f0"), Color("e8482f"), Color("ffffff"), Color("ff8a3c")]
const SKIN := [Color("d9a074"), Color("b47650")]
const DENIM := Color("3b3f6b")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Marbles", "city": "curitiba", "seconds": 27, "versus": true}

func start() -> void:
	s.phase = "intro"
	s.pt = 0
	s.round = 0
	s.final = false
	s.lead = rand_int(0, 1)   # whose turn it is when both shooters push the same marble in the same step
	s.rival = 0
	s.luck = rand_int(0, 9999)
	s.hold = 0
	s.shake = 0.0
	s.slow = 0
	s.meet = -1
	s.scream = false
	s.laughs = 0
	s.jay = -1
	s.win = -1
	s.next_id = 0
	s.fx = []
	s.heap = [[], []]
	s.touch = [[-1, -99], [-1, -99]]
	s.ai = {"err": 0.0, "pow": 0.0, "late": 0, "big": true}
	s.pebbles = []
	for i in 6:
		var a := rand_float(0.0, TAU)
		var d := rand_float(90.0, 155.0)
		s.pebbles.append(Vector2(cos(a) * d, sin(a) * d))
	s.balls = []
	s.sh = []
	s.kids = []
	for i in 2:
		var b := _ball(2, HOME[i].x, HOME[i].y, i)
		b.slot = i
		b.by = i
		s.balls.append(b)
		s.sh.append({"base": 0.0 if i == 0 else PI, "sw": 0.5, "ph": 0.0, "ang": 0.0 if i == 0 else PI, "press": -1, "holding": false,
			"charge": 0.0, "boost": 0, "shot": false, "last": 0, "went_in": false})
		var from: Vector2 = KID_HOME[i] + Vector2(-120.0 if i == 0 else 120.0, 0.0)
		s.kids.append({"x": from.x, "y": from.y, "fx": from.x, "fy": from.y, "tx": KID_HOME[i].x, "ty": KID_HOME[i].y, "mv": 0,
			"f": 1 if i == 0 else -1, "tf": 1 if i == 0 else -1, "mood": "", "mt": 0, "flick": 99, "lean": 0.0})
	_rack()

func _ball(kind: int, x: float, y: float, col: int) -> Dictionary:
	s.next_id += 1
	var r: float = [SMALL, BIG, SHOOT][kind]
	return {"id": s.next_id, "k": kind, "x": x, "y": y, "vx": 0.0, "vy": 0.0, "z": 0.0, "vz": 0.0, "r": r, "m": M_BIG if kind == 1 else 1.0,
		"slot": -1, "col": col, "by": -1, "out": false, "fly": -1, "fx": 0.0, "fy": 0.0, "tx": 0.0, "ty": 0.0,
		"ax": rand_float(0.0, TAU), "ay": rand_float(0.0, TAU), "fl": 0, "peb": -1, "ink": false}

## Thirteen marbles in an X, the big one in the middle, raining in from above.
func _rack() -> void:
	var spots := []
	for arm in 4:
		var a := PI * 0.25 + arm * PI * 0.5
		for d in [40.0, 68.0, 96.0]:
			spots.append(Vector2(cos(a), sin(a)) * d)
	var n := 0
	for p in spots:
		var open_spot := true
		for i in 2:
			if Vector2(s.balls[i].x, s.balls[i].y).distance_to(p) < SHOOT + SMALL + 6.0:
				open_spot = false
		if open_spot:
			var b := _ball(0, p.x, p.y, rand_int(0, GLASS.size() - 1))
			b.z = 150.0 + n * 11.0
			s.balls.append(b)
			n += 1
	if Vector2(s.balls[0].x, s.balls[0].y).length() < 34.0 or Vector2(s.balls[1].x, s.balls[1].y).length() < 34.0:
		return
	var big := _ball(1, 0.0, 0.0, -1)
	big.z = 170.0 + n * 11.0
	s.balls.append(big)

func tick(inputs: Array) -> void:
	for f in s.fx:
		f.t += 1
	s.fx = s.fx.filter(func(f): return f.t < 50)
	for b in s.balls:
		b.fl = maxi(b.fl - 1, 0)
	s.shake *= 0.85
	if s.hold > 0:   # the whole ring stands still for a moment: that is what makes glass on glass heavy
		s.hold -= 1
		return
	s.pt += 1
	var keys := [int(inputs[0]), int(inputs[1]) if s.players > 1 else _rival()]
	for k in s.kids:
		k.mt += 1
		k.flick += 1
	if s.jay >= 0:
		s.jay += 1
		if s.jay > 240:
			s.jay = -1
	match s.phase:
		"intro":
			_air_all()
			if s.pt >= INTRO:
				_begin_aim()
		"aim":
			_air_all()      # a new heap may still be falling
			_aim(keys)
		"roll":
			_roll()
		"settle":
			_air_all()
			_fly()
			_settle()
		"end":
			_air_all()
			_fly()
			_ending()
	for i in 2:
		s.sh[i].last = keys[i]
	_kids()

# ---------------------------------------------------------------- aiming

func _inside(b: Dictionary) -> bool:
	return Vector2(b.x, b.y).length() < R

func _live(b: Dictionary) -> bool:
	return b.k != 2 and not b.out and b.fly < 0

## Where the swing of a shooter is centred: at the line, the middle; inside, the big one or the heart of what is left.
func _base_angle(i: int, at: Vector2) -> float:
	if at.length() >= R:
		return atan2(-at.y, -at.x)
	var aim := Vector2.ZERO
	var big := false
	var sum := Vector2.ZERO
	var n := 0
	for b in s.balls:
		if _live(b):
			if b.k == 1:
				aim = Vector2(b.x, b.y)
				big = true
			sum += Vector2(b.x, b.y)
			n += 1
	if not big and n > 0:
		aim = sum / n
	var d := aim - at
	if d.length() < 12.0:
		return 0.0 if i == 0 else PI
	return atan2(d.y, d.x)

func _begin_aim() -> void:
	s.phase = "aim"
	s.pt = 0
	s.round += 1
	s.final = s.t + LAST >= PLAY_END   # decided once: after the double round it ends, see _settle
	for i in 2:
		var b: Dictionary = s.balls[i]
		var sh: Dictionary = s.sh[i]
		var at := Vector2(b.x, b.y)
		sh.base = _base_angle(i, at)
		sh.sw = 0.55 if at.length() >= R else 0.85
		sh.ph = rand_float(0.0, TAU)
		sh.press = -1
		sh.holding = false
		sh.charge = 0.0
		sh.ang = sh.base + sh.sw * sin(sh.ph)
		if s.kids[i].mood in ["horror", "uh", "oh"]:
			s.kids[i].mood = ""
	s.ai = {"err": rand_float(-0.07, 0.07) + (rand_float(-0.32, 0.32) if rand_int(0, 4) == 0 else 0.0),
		"pow": rand_float(-0.2, 0.12), "late": rand_int(0, 34), "big": rand_int(0, 9) < (7 if s.laughs == 0 else 3)}

func _aim(keys: Array) -> void:
	for i in 2:
		var sh: Dictionary = s.sh[i]
		var pressed: int = int(keys[i]) & ~int(sh.last) & (Kit.PUNCH | Kit.KICK)
		var held: int = int(keys[i]) & (Kit.PUNCH | Kit.KICK)
		if sh.press < 0:
			sh.ang = sh.base + sh.sw * sin(sh.ph + s.pt * SPD)
			if pressed != 0 and s.pt >= 4:
				sh.press = s.pt
				sh.holding = true
				sh.charge = 0.3
				play("cock")
		elif sh.holding:
			if held != 0:
				sh.charge = minf(sh.charge + 0.7 / FILL, 1.0)
			else:
				sh.holding = false
	if s.pt == 1 or s.pt == 31 or s.pt == 61:
		play("drum" if s.final else "beat")
	if s.pt >= AIM:
		_fire()

func _fire() -> void:
	s.phase = "roll"
	s.pt = 0
	s.meet = -1
	s.scream = false
	s.touch = [[-1, -99], [-1, -99]]
	for i in 2:
		var b: Dictionary = s.balls[i]
		var sh: Dictionary = s.sh[i]
		sh.shot = sh.press >= 0
		sh.holding = false
		sh.went_in = _inside(b)
		var power: float = sh.charge if sh.shot else 0.1
		var v: float = V * power * (1.0 + 0.2 * sh.boost)
		b.vx = cos(sh.ang) * v
		b.vy = sin(sh.ang) * v
		b.by = i
		s.kids[i].flick = 0
		s.fx.append({"k": "puff", "x": b.x - cos(sh.ang) * 12.0, "y": b.y - sin(sh.ang) * 12.0, "t": 0, "n": 3 + int(power * 6.0), "c": i})
	play("flick")

# ---------------------------------------------------------------- rolling

func _roll() -> void:
	if s.slow > 0:
		s.slow -= 1
		if s.t % 2 == 1:   # half speed while two kids watch their shooters roll away
			return
	for n in SUB:
		_sub()
	var top := 0.0
	for b in s.balls:
		if b.fly < 0:
			top = maxf(top, Vector2(b.vx, b.vy).length())
	for b in s.balls:
		if b.fly >= 0:
			continue
		var v := Vector2(b.vx, b.vy)
		var sp := v.length()
		if sp > 0.0:
			b.ax += b.vx / b.r
			b.ay += b.vy / b.r
			var ns := maxf(sp * 0.996 - DECEL, 0.0)
			if top < 0.7:
				ns *= 0.86
			if ns < 0.03:
				ns = 0.0
			v = v * (ns / sp)
			b.vx = v.x
			b.vy = v.y
		_pebble(b, sp)
		_bounds(b)
		_cross(b)
	_air_all()
	_fly()
	if s.meet >= 0 and not s.scream and not _inside(s.balls[0]) and not _inside(s.balls[1]) and s.sh[0].went_in and s.sh[1].went_in:
		s.scream = true
		s.laughs += 1
		play("scream")
		for k in s.kids:
			_mood(k, "horror")
	var still := true
	for b in s.balls:
		if b.fly < 0 and (b.vx != 0.0 or b.vy != 0.0 or b.z > 0.0):
			still = false
	if still or s.pt >= ROLL_MAX:
		for b in s.balls:
			b.vx = 0.0
			b.vy = 0.0
		s.phase = "settle"
		s.pt = 0

## One quarter of a tick. Every touch is seen first and only then they all land, so nobody wins by being first in the list.
func _sub() -> void:
	var live := []
	for b in s.balls:
		if b.fly >= 0:
			continue
		b.x += b.vx / SUB
		b.y += b.vy / SUB
		if b.k == 2 and _inside(b):
			s.sh[b.slot].went_in = true
		if b.k == 2 or not b.out:
			live.append(b)
	var n := live.size()
	var dv := []
	var dp := []
	var speed := []
	for b in live:
		dv.append(Vector2.ZERO)
		dp.append(Vector2.ZERO)
		speed.append(Vector2(b.vx, b.vy).length())
	var hits := []
	for a in n:
		var ba: Dictionary = live[a]
		for c in range(a + 1, n):
			var bb: Dictionary = live[c]
			var d := Vector2(bb.x - ba.x, bb.y - ba.y)
			var reach: float = ba.r + bb.r
			if d.length_squared() >= reach * reach:
				continue
			var dist := d.length()
			var nrm := d / dist if dist > 0.001 else Vector2.RIGHT
			var ma: float = ba.m
			var mb: float = bb.m
			var over := reach - dist
			dp[a] -= nrm * over * mb / (ma + mb)
			dp[c] += nrm * over * ma / (ma + mb)
			var vrel := Vector2(ba.vx - bb.vx, ba.vy - bb.vy).dot(nrm)
			if vrel <= 0.0:
				continue
			var j := (1.0 + E) * vrel / (1.0 / ma + 1.0 / mb)
			dv[a] -= nrm * j / ma
			dv[c] += nrm * j / mb
			hits.append([a, c, vrel])
	for i in n:
		live[i].vx += dv[i].x
		live[i].vy += dv[i].y
		live[i].x += dp[i].x
		live[i].y += dp[i].y
	var claims := {}       # marble: who pushed it in this very step
	for h in hits:
		var ba: Dictionary = live[h[0]]
		var bb: Dictionary = live[h[1]]
		var vrel: float = h[2]
		# who pushed it: the slower one takes the name of the faster one
		if ba.k != 2 and speed[h[0]] < speed[h[1]]:
			ba.by = bb.by
			claims[h[0]] = claims.get(h[0], []) + [bb.by]
		if bb.k != 2 and speed[h[1]] < speed[h[0]]:
			bb.by = ba.by
			claims[h[1]] = claims.get(h[1], []) + [ba.by]
		var mid := Vector2((ba.x + bb.x) * 0.5, (ba.y + bb.y) * 0.5)
		if ba.k == 2:
			s.touch[ba.slot] = [bb.id, s.pt]
		if bb.k == 2:
			s.touch[bb.slot] = [ba.id, s.pt]
		var meet: bool = ba.k == 2 and bb.k == 2 and vrel > 3.0
		if not meet and s.touch[0][0] == s.touch[1][0] and s.touch[0][0] >= 0 and absi(s.touch[0][1] - s.touch[1][1]) <= 2 and vrel > 3.0:
			meet = true
		if meet and s.meet < 0:
			s.meet = s.pt
			s.hold = 7
			s.shake = 11.0
			s.slow = 48
			s.jay = 0
			ba.fl = 9
			bb.fl = 9
			s.fx.append({"k": "clack", "x": mid.x, "y": mid.y, "t": 0, "n": 70, "c": -1})
			play("meet")
			for k in s.kids:
				_mood(k, "uh")
		elif vrel > 1.2:
			ba.fl = 5
			bb.fl = 5
			if vrel > 3.2:
				s.hold = maxi(s.hold, 2 if vrel < 6.0 else 3)
				s.shake = maxf(s.shake, vrel * 0.5)
			s.fx.append({"k": "clack", "x": mid.x, "y": mid.y, "t": 0, "n": int(18.0 + vrel * 5.0), "c": -1})
			if not sounds.has("clack"):
				play("clack" if vrel > 3.0 else "clink")
	for a: int in claims:
		if claims[a].has(0) and claims[a].has(1):   # both at once: they take turns
			live[a].by = s.lead
			s.lead = 1 - int(s.lead)

## A pebble lifts a rolling marble a little; it keeps its way.
func _pebble(b: Dictionary, sp: float) -> void:
	if b.peb >= 0 and Vector2(b.x, b.y).distance_to(s.pebbles[b.peb]) > b.r + 6.0:
		b.peb = -1
	if sp < 1.0 or b.z > 0.0:
		return
	for k in s.pebbles.size():
		if k != b.peb and Vector2(b.x, b.y).distance_to(s.pebbles[k]) < b.r * 0.8 + 3.0:
			b.peb = k
			b.vz = 1.0 + sp * 0.32
			b.vx *= 0.95
			b.vy *= 0.95
			s.fx.append({"k": "hop", "x": b.x, "y": b.y, "t": 0, "n": 2, "c": -1})
			play("pebble")
			return

## The grass at the edge of the patch stops what rolls too far. Nothing comes back into the ring from there.
func _bounds(b: Dictionary) -> void:
	if b.out and (absf(b.x) > 246.0 or absf(b.y) > 172.0):
		b.vx = 0.0
		b.vy = 0.0
	if absf(b.x) > 246.0:
		b.x = signf(b.x) * 246.0
		b.vx *= -0.3
	if absf(b.y) > 172.0:
		b.y = signf(b.y) * 172.0
		b.vy = 0.0
		b.vx *= 0.6

func _cross(b: Dictionary) -> void:
	if b.k == 2:
		if not _inside(b) and s.sh[b.slot].went_in and not b.ink:
			b.ink = true   # over the groove once
			b.vz = maxf(b.vz, 1.6)
			if s.meet >= 0:
				_mood(s.kids[b.slot], "horror")
		elif _inside(b):
			b.ink = false
		return
	if b.out or _inside(b):
		if b.out and b.fly < 0 and Vector2(b.vx, b.vy).length() < 0.6 and b.z == 0.0:
			_send(b)
		return
	b.out = true
	b.vz = maxf(b.vz, 1.8)
	var worth: int = (300 if b.k == 1 else 100) * (2 if s.final else 1)
	if b.by >= 0:
		_add(b.by, worth)
		_mood(s.kids[b.by], "yay")
	s.fx.append({"k": "pop", "x": b.x, "y": b.y, "t": 0, "n": worth, "c": b.by})
	play("outbig" if b.k == 1 else "out")

## A marble out of the ring flies to the heap of the one who pushed it.
func _send(b: Dictionary) -> void:
	b.fly = 0
	b.fx = b.x
	b.fy = b.y
	var to: Vector2 = HEAP[b.by] if b.by >= 0 else Vector2(signf(b.x) * 260.0, b.y)
	b.tx = to.x
	b.ty = to.y
	b.vx = 0.0
	b.vy = 0.0

func _add(i: int, n: int) -> void:
	if i == 1 and s.players == 1:
		s.rival += n
	else:
		s.score[i] += n

func _fly() -> void:
	var keep := []
	for b in s.balls:
		if b.fly >= 0:
			b.fly += 1
			var u := Kit.ease_io(float(b.fly) / FLY)
			b.x = lerpf(b.fx, b.tx, u)
			b.y = lerpf(b.fy, b.ty, u)
			b.z = 70.0 * Kit.swell(float(b.fly) / FLY)
			if b.fly >= FLY:
				b.fly = -1
				b.z = 0.0
				if b.k == 2:
					b.out = false
					b.ink = false
				else:
					if b.by >= 0:
						s.heap[b.by].append(b.col)
					play("plink")
					continue
		keep.append(b)
	s.balls = keep

func _air_all() -> void:
	for b in s.balls:
		if b.fly >= 0 or (b.z <= 0.0 and b.vz == 0.0):
			continue
		b.vz -= 0.5
		b.z += b.vz
		if b.z <= 0.0:
			b.z = 0.0
			if b.vz < -2.2:
				b.vz = -b.vz * 0.4
				s.fx.append({"k": "hop", "x": b.x, "y": b.y, "t": 0, "n": 2, "c": -1})
				if not sounds.has("plink"):
					play("plink")
			else:
				b.vz = 0.0

# ---------------------------------------------------------------- between rounds and the end

func _settle() -> void:
	if s.pt == 1:
		var left := 0
		for b in s.balls:
			if _live(b):
				left += 1
		for i in 2:
			var b: Dictionary = s.balls[i]
			var sh: Dictionary = s.sh[i]
			if _inside(b):
				sh.boost = mini(sh.boost + 1, 2) if sh.shot else sh.boost
			else:
				sh.boost = 0
				b.fly = 0
				b.fx = b.x
				b.fy = b.y
				b.tx = HOME[i].x
				b.ty = HOME[i].y
				if s.kids[i].mood == "":
					_mood(s.kids[i], "oh")
		if left == 0:
			_rack()
			play("rain")
		for i in 2:
			var b: Dictionary = s.balls[i]
			var at := Vector2(b.tx, b.ty) if b.fly >= 0 else Vector2(b.x, b.y)
			if at.length() >= R:
				_walk(i, KID_HOME[i], 1 if i == 0 else -1)
			else:
				var a := _base_angle(i, at)
				var f := 1 if cos(a) > 0.0 else -1
				if absf(cos(a)) < 0.3:
					f = 1 if i == 0 else -1
				_walk(i, at + Vector2(-f * 40.0, 2.0), f)
		var k0: Dictionary = s.kids[0]
		var k1: Dictionary = s.kids[1]
		if absf(k0.tx - k1.tx) < 70.0 and absf(k0.ty - k1.ty) < 44.0:   # two kids never kneel on the same spot
			var way := 1.0 if k1.ty >= k0.ty else -1.0
			k0.ty = clampf(k0.ty - way * 26.0, -150.0, 150.0)
			k1.ty = clampf(k1.ty + way * 26.0, -150.0, 150.0)
	if s.pt >= SETTLE:
		if s.final:
			_begin_end()
		else:
			_begin_aim()

func _begin_end() -> void:
	s.phase = "end"
	s.pt = 0
	var a: int = s.score[0]
	var b: int = s.score[1] if s.players > 1 else s.rival
	s.win = 0 if a > b else 1 if b > a else 2
	for i in 2:
		_walk(i, KID_HOME[i], 1 if i == 0 else -1)
	play("bell")

func _ending() -> void:
	if s.pt == 28:
		for i in 2:
			_mood(s.kids[i], "win" if s.win == i or s.win == 2 else "lose")
		play("cheer")

func finished() -> bool:
	return s.phase == "end" and s.pt >= ENDING

# ---------------------------------------------------------------- the kids

func _mood(k: Dictionary, m: String) -> void:
	if k.mood == "horror" and m != "horror" and k.mt < 80:
		return
	if k.mood == m and m == "horror":
		return
	k.mood = m
	k.mt = 0

func _walk(i: int, to: Vector2, f: int) -> void:
	var k: Dictionary = s.kids[i]
	k.fx = k.x
	k.fy = k.y
	k.tx = to.x
	k.ty = to.y
	k.tf = f
	k.mv = 0

func _kids() -> void:
	for i in 2:
		var k: Dictionary = s.kids[i]
		var steps := 34 if s.phase == "intro" else 26
		if k.mv < steps:
			k.mv += 1
			var u := Kit.ease_io(float(k.mv) / steps)
			k.x = lerpf(k.fx, k.tx, u)
			k.y = lerpf(k.fy, k.ty, u)
			if u > 0.5:
				k.f = k.tf
		var limit: int = {"yay": 40, "oh": 44, "uh": 60, "horror": 96}.get(k.mood, 9999)
		if k.mt > limit:
			k.mood = ""
		var b: Dictionary = s.balls[i]
		var lean := 0.0
		if s.phase == "roll":
			lean = clampf(b.vx * k.f * 0.12, -0.6, 1.0)
		k.lean = lerpf(k.lean, lean, 0.12)

# ---------------------------------------------------------------- players without hands

## The marble a kid would go for, the angle to it and the strength it needs.
func _plan(p: int, go_big: bool) -> Array:
	var me: Dictionary = s.balls[p]
	var sh: Dictionary = s.sh[p]
	var at := Vector2(me.x, me.y)
	var best := -1.0
	var plan := [sh.base + sh.sw * (0.55 if p == 0 else -0.55), 0.6, false]   # nothing in reach: away from the other shot
	for b in s.balls:
		if not _live(b) or (b.k == 1 and not go_big and s.laughs > 0):   # once burnt, a kid leaves the big one alone for a while
			continue
		var d := Vector2(b.x, b.y) - at
		var a := atan2(d.y, d.x)
		if absf(wrapf(a - sh.base, -PI, PI)) > sh.sw * 0.93:
			continue
		var u := d.normalized()
		var pos := Vector2(b.x, b.y)
		var pu := pos.dot(u)
		var push := -pu + sqrt(maxf(pu * pu - pos.length_squared() + R * R, 0.0))
		var gap: float = maxf(d.length() - b.r - me.r, 0.0)
		var worth := 1.0 if b.k == 0 else (6.0 if go_big else 2.0)
		var score := worth / (gap * 0.5 + push * (2.0 if b.k == 1 else 1.0) + 60.0)
		if score > best:
			best = score
			var give := 1.0 if b.k == 0 else 2.0 / (1.0 + M_BIG)
			var need := sqrt(2.0 * DECEL * (push + 14.0)) / give
			var launch := sqrt(need * need + 2.0 * DECEL * gap) * 1.15
			plan = [a, launch / (V * (1.0 + 0.2 * sh.boost)), true]
	return plan

## Presses when the swing passes the marble it wants, holds until the strength feels right. Late, wide or too strong at times.
func _think(p: int, err: float, pow_err: float, late: int, go_big: bool) -> int:
	if s.phase != "aim":
		return 0
	var sh: Dictionary = s.sh[p]
	var plan := _plan(p, go_big)
	if sh.press >= 0:
		if not sh.holding:
			return 0
		return Kit.PUNCH if sh.charge < clampf(plan[1] + pow_err, 0.32, 1.0) else 0
	if s.pt < 8 + late:
		return 0
	var now: float = sh.base + sh.sw * sin(sh.ph + (s.pt + 1) * SPD)
	if absf(wrapf(now - plan[0] - err, -PI, PI)) < 0.05 or s.pt > 52 + late / 2:
		return Kit.PUNCH
	return 0

func _rival() -> int:
	return _think(1, s.ai.err, s.ai.pow, s.ai.late, s.ai.big)

func bot(p: int) -> int:
	var own: int = s.round * 53 + p * 17 + s.luck
	var err := (Kit.noise(own) - 0.5) * 0.1
	if Kit.noise(own + 5) < 0.16:
		err += (Kit.noise(own + 6) - 0.5) * 0.55
	return _think(p, err, (Kit.noise(own + 9) - 0.55) * 0.32, int(Kit.noise(own + 11) * 16.0), Kit.noise(own + 13) < (0.8 if s.laughs == 0 else 0.3))

# ---------------------------------------------------------------- drawing

func _at(x: float, y: float) -> Vector2:
	return Vector2(CX + x * SX, CY + y * SY)

func draw(c: CanvasItem) -> void:
	var jolt: Vector2 = Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * s.shake * 0.5
	_ground(c, jolt)
	_aims(c, jolt)
	for b in s.balls:
		var r: float = b.r * SX
		Kit.shadow(c, _at(b.x, b.y) + jolt + Vector2(3, 2), r * 2.3, b.z * 2.0)
	var order := []
	for b in s.balls:
		order.append([b.y + (300.0 if b.fly >= 0 else 0.0), "b", b])
	for i in 2:
		order.append([s.kids[i].y, "k", i])
		order.append([HEAP[i].y - 1.0, "h", i])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for one in order:
		if one[1] == "b":
			_marble(c, one[2], jolt)
		elif one[1] == "k":
			_kid(c, one[2])
		else:
			_heap(c, one[2])
	_effects(c, jolt)
	_count(c)

func _ground(c: CanvasItem, jolt: Vector2) -> void:
	var patch := PackedVector2Array()
	for i in 40:
		var a := TAU * i / 40.0
		var w := 1.0 + 0.04 * (Kit.noise(i * 3 + 1) - 0.5)
		patch.append(Vector2(480.0 + cos(a) * 600.0 * w, 452.0 + sin(a) * 118.0 * w))
	c.draw_colored_polygon(patch, EARTH)
	c.draw_set_transform(Vector2(480, 446), 0.0, Vector2(1.0, 0.24))
	c.draw_circle(Vector2.ZERO, 440.0, EARTH_LIT.lerp(EARTH, 0.45))
	c.draw_circle(Vector2(-30, -20), 300.0, EARTH_LIT.lerp(EARTH, 0.15))
	c.draw_set_transform(Vector2.ZERO)
	c.draw_rect(Rect2(0, 500, 960, 40), Color(0.28, 0.06, 0.3, 0.16))
	for i in 90:
		var p := Vector2(960.0 * Kit.noise(i * 7 + 2), 345.0 + 195.0 * Kit.noise(i * 7 + 3))
		var r := 1.0 + 2.2 * Kit.noise(i * 7 + 4)
		c.draw_circle(p, r, EARTH_DARK if i % 3 == 0 else EARTH_LIT.lightened(0.12))
	for i in 34:   # grass of the park over the top edge of the patch
		var x := 960.0 * i / 33.0 + 10.0 * Kit.noise(i)
		var y := 339.0 + 6.0 * Kit.noise(i + 50)
		var sway := sin(s.t * 0.05 + i) * 1.5
		c.draw_polyline(PackedVector2Array([Vector2(x - 6, y + 4), Vector2(x - 3 + sway, y - 8), Vector2(x, y + 3), Vector2(x + 4 + sway, y - 10), Vector2(x + 7, y + 4)]), Color("3f7a2c"), 2.5)
	# the araucaria cone and its pine nuts, the jay of Paraná watching
	Kit.Art.put(c, "south", "cone", Vector2(262, 356), Color.WHITE, 0.5)
	Kit.Art.put(c, "south", "pine_nut_heap", Vector2(836, 366), Color.WHITE, 0.75)
	Kit.Art.put(c, "south", "pine_nut", Vector2(322, 354), Color.WHITE, 0.8)
	Kit.Art.put(c, "south", "pine_nut", Vector2(652, 350), Color.WHITE, 0.8)
	_jay(c)
	# the ring: a groove scratched with a stick, a dark furrow and a lit lip
	var groove := PackedVector2Array()
	var lip := PackedVector2Array()
	for i in 73:
		var a := TAU * i / 72.0
		var w := R + 2.5 * (Kit.noise(i % 72) - 0.5)
		groove.append(_at(cos(a) * w, sin(a) * w) + jolt)
		lip.append(_at(cos(a) * w, sin(a) * w) + jolt + Vector2(0, 2.6))
	c.draw_polyline(lip, EARTH_LIT.lightened(0.25), 3.0)
	c.draw_polyline(groove, Color(0.2, 0.06, 0.1, 0.75), 4.0)
	for k in s.pebbles.size():
		var p: Vector2 = s.pebbles[k]
		var q := _at(p.x, p.y) + jolt
		c.draw_circle(q + Vector2(1, 2), 5.0, Color(0.15, 0.05, 0.12, 0.4))
		c.draw_set_transform(q, 0.3 * k, Vector2(1.0, 0.7))
		c.draw_circle(Vector2.ZERO, 5.4, Kit.INK)
		c.draw_circle(Vector2.ZERO, 4.0, Color("8d8579"))
		c.draw_circle(Vector2(-1.3, -1.3), 1.6, Color("c9c1b2"))
		c.draw_set_transform(Vector2.ZERO)

func _jay(c: CanvasItem) -> void:
	if s.jay < 0:
		var hop := absf(sin(s.t * 0.21)) * 3.0 if (s.t / 70) % 3 == 0 else 0.0
		c.draw_set_transform(Vector2(742, 356 - hop), 0.0, Vector2(-0.85, 0.85))
		Kit.Art.put(c, "south", "jay", Vector2.ZERO)
		c.draw_set_transform(Vector2.ZERO)
	elif s.jay < 150:
		var u: float = s.jay
		c.draw_set_transform(Vector2(742 + 3.2 * u, 340 - 2.4 * u - 8.0 * sin(u * 0.4)), 0.0, Vector2(0.85, 0.85))
		Kit.Art.put(c, "south", "jay_flying", Vector2.ZERO)
		c.draw_set_transform(Vector2.ZERO)

func _aims(c: CanvasItem, jolt: Vector2) -> void:
	if s.phase != "aim":
		return
	for i in 2:
		var sh: Dictionary = s.sh[i]
		var b: Dictionary = s.balls[i]
		var col: Color = Color("ffd34a") if sh.boost > 0 else Hero.CLOTH[i]
		var at := Vector2(b.x, b.y)
		var arc := PackedVector2Array()
		for k in 13:
			var a: float = sh.base - sh.sw + 2.0 * sh.sw * k / 12.0
			arc.append(_at(at.x + cos(a) * 52.0, at.y + sin(a) * 52.0) + jolt)
		c.draw_polyline(arc, Color(col, 0.35), 3.0)
		var long: float = 46.0 + (160.0 * sh.charge if sh.press >= 0 else 0.0)
		var dir := Vector2(cos(sh.ang), sin(sh.ang))
		var dots := int(long / 13.0)
		var beat := 1.0 + 0.25 * Kit.swell(float(s.pt % 30) / 10.0) if s.pt >= 60 else 1.0
		for k in dots:
			var p := _at(at.x + dir.x * (18.0 + k * 13.0), at.y + dir.y * (18.0 + k * 13.0)) + jolt
			var r := (3.4 if sh.press >= 0 else 2.6) * beat
			c.draw_circle(p, r + 1.6, Kit.INK)
			c.draw_circle(p, r, col)
		var tip := _at(at.x + dir.x * (24.0 + long), at.y + dir.y * (24.0 + long)) + jolt
		var back := _at(at.x + dir.x * (10.0 + long), at.y + dir.y * (10.0 + long)) + jolt
		var side := (tip - back).orthogonal().normalized() * 8.0
		Kit.shape(c, PackedVector2Array([tip, back + side, back - side]), col, 2.0)

func _marble(c: CanvasItem, b: Dictionary, jolt: Vector2) -> void:
	var p := _at(b.x, b.y) + jolt - Vector2(0, b.z * 1.0 + b.r * SX * 0.82)
	var r: float = b.r * SX
	var body: Color
	var swirl: Color
	if b.k == 2:
		body = Hero.CLOTH[b.slot].lightened(0.1)
		swirl = Hero.TRIM[b.slot]
	elif b.k == 1:
		body = Color("e9f3ff")
		swirl = Color("2f6fe0")
	else:
		body = GLASS[b.col]
		swirl = SWIRL[b.col]
	if b.k == 2 and s.sh[b.slot].boost > 0 and s.phase == "aim":
		for k in 5:   # a stronger shooter glitters
			var a: float = s.t * 0.09 + k * TAU / 5.0
			c.draw_circle(p + Vector2(cos(a), sin(a) * 0.6) * (r + 7.0), 2.2, Color("ffe36b"))
	c.draw_circle(p, r + 2.6, Kit.INK)
	c.draw_circle(p, r, body.darkened(0.32))
	c.draw_circle(p + Vector2(0, -r * 0.12), r * 0.84, body)
	# the colour inside rolls with the marble; the light on the glass stays where it is
	var off := Vector2(sin(b.ax), sin(b.ay)) * r * 0.48
	var face := cos(b.ax) * cos(b.ay)
	for side in [-1.0, 1.0]:
		var depth: float = face * side
		var q: Vector2 = p + off * side
		var tone := swirl if depth > 0.0 else swirl.lerp(body.darkened(0.25), 0.55)
		var spin: float = atan2(off.y, off.x) * side + b.ax * 0.3
		c.draw_set_transform(q, spin, Vector2(r * 0.2 * (0.6 + 0.4 * absf(depth)), r * 0.5 * (0.5 + 0.5 * absf(depth))))
		c.draw_circle(Vector2.ZERO, 1.0, tone)
		c.draw_set_transform(Vector2.ZERO)
	if b.k == 1:   # the big one has a second ribbon of gold
		var q2: Vector2 = p - Vector2(off.y, -off.x) * 0.8
		c.draw_set_transform(q2, b.ay * 0.3, Vector2(r * 0.16, r * 0.42))
		c.draw_circle(Vector2.ZERO, 1.0, Color("ffc93c") if face > -0.3 else Color("c9a24a"))
		c.draw_set_transform(Vector2.ZERO)
	c.draw_arc(p, r * 0.86, 0.25, PI - 0.25, 14, body.darkened(0.45), 2.0)
	c.draw_circle(p + Vector2(-0.36, -0.4) * r, r * 0.27, Color(1, 1, 1, 0.92))
	c.draw_circle(p + Vector2(-0.1, -0.58) * r, r * 0.1, Color(1, 1, 1, 0.8))
	c.draw_circle(p + Vector2(0.34, 0.36) * r, r * 0.12, Color(1, 1, 1, 0.35))
	if b.fl > 0:
		c.draw_circle(p, r + 1.0, Color(1, 1, 1, 0.13 * b.fl))

func _heap(c: CanvasItem, i: int) -> void:
	var list: Array = s.heap[i]
	var base := _at(HEAP[i].x, HEAP[i].y)
	if list.is_empty():
		return
	Kit.shadow(c, base + Vector2(0, 4), 30.0 + 4.0 * mini(list.size(), 7))
	var n := 0
	var row := 0
	var per := 6
	var most := mini(list.size(), 21)
	while n < most:
		var count := mini(per, most - n)
		for k in count:
			var col: int = list[n]
			var big := col < 0
			var r := 12.0 if big else 8.5
			var p := base + Vector2((k - (count - 1) * 0.5) * 16.0, -8.0 - row * 12.5)
			var body: Color = Color("e9f3ff") if big else GLASS[col]
			c.draw_circle(p, r + 2.0, Kit.INK)
			c.draw_circle(p, r, body)
			c.draw_circle(p + Vector2(1, 1) * r * 0.2, r * 0.35, Color("2f6fe0") if big else SWIRL[col])
			c.draw_circle(p + Vector2(-0.35, -0.4) * r, r * 0.3, Color(1, 1, 1, 0.9))
			n += 1
		row += 1
		per = maxi(per - 1, 1)

func _effects(c: CanvasItem, jolt: Vector2) -> void:
	for f in s.fx:
		var at := _at(f.x, f.y) + jolt
		var t: float = f.t
		match f.k:
			"puff", "hop":
				var n: int = f.n
				for k in n:
					var a := PI + PI * (k + 0.5) / n
					var dir := Vector2(cos(a) * 1.6, sin(a) * 0.7)
					var u := Kit.ease_out(Kit.span(t, 0, 26))
					var size: float = (5.0 + 0.8 * n) * (0.5 + u) * (0.7 + 0.6 * Kit.noise(k + int(f.x)))
					var p: Vector2 = at + dir * (6.0 + 22.0 * u * (0.6 + 0.5 * Kit.noise(k * 3 + int(f.y)))) - Vector2(0, 10.0 * u)
					c.draw_circle(p, size, Color(EARTH_LIT.lightened(0.3), 0.7 * (1.0 - Kit.span(t, 8, 30))))
			"clack":
				var size: float = f.n
				Kit.burst(c, at - Vector2(0, 12), t, size * 0.6, Color("fff7c2"), int(f.x * 3.0))
			"pop":
				if t < 46:
					var up := Kit.ease_out(Kit.span(t, 0, 16))
					var col: Color = Hero.CLOTH[f.c] if f.c >= 0 else Color.WHITE
					var big: bool = f.n >= 300
					Kit.text(c, "+%d" % f.n, at - Vector2(0, 30.0 + 40.0 * up), 34 if big else 24, Color(col.lightened(0.2), 1.0 - Kit.span(t, 34, 46)))
					if t < 18:
						Kit.burst(c, at - Vector2(0, 10), t, 44.0 if big else 28.0, col.lightened(0.4), int(f.y))

func _count(c: CanvasItem) -> void:
	if s.phase != "aim":
		return
	var n: int = 3 - int(s.pt / 30)
	var u := Kit.overshoot(Kit.span(s.pt % 30, 0, 9))
	var col: Color = Color("ffd34a") if s.final else Color("fff3e0")
	c.draw_set_transform(Vector2(480, 232), 0.0, Vector2(u, u) * (1.25 if s.final else 1.0))
	Kit.text(c, str(n), Vector2(0, 0), 64, col)
	if s.final:
		Kit.text(c, "x2", Vector2(0, 36), 30, col)
	c.draw_set_transform(Vector2.ZERO)

# ---------------------------------------------------------------- a kid on the knees, drawn by code

func _kid(c: CanvasItem, i: int) -> void:
	var k: Dictionary = s.kids[i]
	var kp := _at(k.x, k.y)
	var f: float = k.f
	var sh: Dictionary = s.sh[i]
	var b: Dictionary = s.balls[i]
	var cloth: Color = Hero.CLOTH[i]
	var trim: Color = Hero.TRIM[i]
	var skin: Color = SKIN[i]
	var mood: String = k.mood
	var mt: float = k.mt
	var crawl: float = 0.0 if k.mv >= 26 else Kit.swell(float(k.mv) / 26.0)
	var lean: float = k.lean
	var charge: float = sh.charge if s.phase == "aim" and sh.press >= 0 else 0.0
	var shake := sin(s.t * 1.7 + i) * 1.6 * charge * charge
	var bob := absf(sin(k.mv * 0.5)) * 5.0 * crawl
	# local points: x forward, y up, knees on 0; drawn KID times the size of the numbers
	var knee := Vector2(14, 8)
	var foot := Vector2(-30, 6)
	var hip := Vector2(-14, 38 + bob)
	var chest := Vector2(12 + 10 * lean + shake, 66 + bob)
	var head := Vector2(32 + 14 * lean + shake, 88 + bob)
	var bs := _at(b.x, b.y)
	var ball_local := Vector2((bs.x - kp.x) * f, -(bs.y - kp.y)) / KID
	var hand_a := ball_local + Vector2(-13, 10)
	if b.fly >= 0 or b.vx != 0.0 or b.vy != 0.0 or ball_local.length() > 100.0:
		hand_a = Vector2(44 + 30 * lean, 10)
	var hand_b := Vector2(30, 4)
	if charge > 0.0:
		hand_a += Vector2(-12.0 * charge, 2.0 * charge)
	if k.flick < 12:
		hand_a += Vector2(22.0 * Kit.swell(k.flick / 12.0), 0)
	if crawl > 0.0:
		hand_a = Vector2(40 + 10 * sin(k.mv * 0.5), 6)
		hand_b = Vector2(30 - 10 * sin(k.mv * 0.5), 6)
	var standing := false
	var sitting := false
	var bag := false
	match mood:
		"uh":
			chest = Vector2(0, 84)
			head = Vector2(10, 110)
			hand_a = Vector2(34, 100)
			hand_b = Vector2(22, 96)
		"horror":
			var tremble := sin(s.t * 2.1) * 1.5
			chest = Vector2(-4 + tremble, 90)
			head = Vector2(0 + tremble, 118)
			hand_a = head + Vector2(20, 12 + tremble)
			hand_b = head + Vector2(-17, 14 - tremble)
		"oh":
			head = Vector2(24, 92)
			hand_a = Vector2(34, 104)
		"yay":
			var hop := Kit.swell(Kit.span(mt, 0, 16)) * 10.0
			hip.y += hop
			chest = Vector2(4, 86 + hop)
			head = Vector2(14, 112 + hop)
			hand_b = Vector2(-16, 140 + hop + 6.0 * sin(mt * 0.5))
		"win":
			standing = true
			bag = true
			var hop := absf(sin(mt * 0.14)) * 18.0
			knee = Vector2(12, 34 + hop)
			foot = Vector2(14, 0 + hop)
			hip = Vector2(0, 62 + hop)
			chest = Vector2(2, 100 + hop)
			head = Vector2(8, 130 + hop)
			hand_a = Vector2(30, 168 + hop)
			hand_b = Vector2(-26, 150 + hop + 8.0 * sin(mt * 0.3))
		"lose":
			sitting = true
			var sob := sin(mt * 0.2) * 1.5
			knee = Vector2(26, 30)
			foot = Vector2(52, 6)
			hip = Vector2(-12, 14)
			chest = Vector2(6, 52 + sob)
			head = Vector2(22, 62 + sob)
			hand_a = Vector2(30, 30)
			hand_b = Vector2(22, 26)
	var shoulder := chest + Vector2(2, 2)
	Kit.shadow(c, kp + Vector2(f * -6, 2), (96.0 if not standing else 70.0) * KID, foot.y)
	c.draw_set_transform(kp, 0.0, Vector2(f * KID, KID))
	# back leg and back arm, darker
	var knee_b: Vector2 = knee + Vector2(-8, 2)
	var foot_b: Vector2 = foot + Vector2(-6, 2)
	if standing:
		knee_b = knee + Vector2(-16, 4)
		foot_b = foot + Vector2(-26, 0)
	var toe := Vector2(-20, 4) if not standing and not sitting else Vector2(8, 2)
	Kit.limb(c, _up(hip + Vector2(-5, 0)), _up(knee_b), 12, 10, DENIM.darkened(0.25))
	Kit.limb(c, _up(knee_b), _up(foot_b), 10, 8, DENIM.darkened(0.25))
	Kit.limb(c, _up(foot_b), _up(foot_b + toe), 7, 6, trim.darkened(0.3))
	var elbow_b := Kit.joint(_up(shoulder + Vector2(-6, 0)), _up(hand_b), 32, 32, -1)
	Kit.limb(c, _up(shoulder + Vector2(-6, 0)), elbow_b, 8, 7, cloth.darkened(0.3))
	Kit.limb(c, elbow_b, _up(hand_b), 7, 6, cloth.darkened(0.3))
	Kit.disc(c, _up(hand_b), 7.5, skin.darkened(0.15))
	# front leg and the body
	var toe_a := Vector2(-16, 2) if not standing and not sitting else Vector2(14, 1)
	Kit.limb(c, _up(hip + Vector2(4, 0)), _up(knee), 14, 12, DENIM)
	Kit.limb(c, _up(knee), _up(foot), 12, 8, DENIM)
	Kit.limb(c, _up(foot), _up(foot + toe_a), 8, 6, trim.darkened(0.15))
	Kit.limb(c, _up(hip), _up(chest), 14, 17, cloth)
	c.draw_line(_up(hip + Vector2(-14, 8)), _up(hip + Vector2(14, 8)), cloth.darkened(0.3), 4)
	c.draw_line(_up(chest + Vector2(-4, -26)), _up(chest + Vector2(6, 4)), cloth.darkened(0.25), 2.5)   # the zip of the jacket
	# the scarf, its end late behind the body
	var wave := sin(s.t * 0.15 + i * 2.0) * 4.0 - 14.0 * lean - 10.0 * crawl
	var neck := chest + Vector2(4, 10)
	var tail := PackedVector2Array([_up(neck + Vector2(-6, 0)), _up(neck + Vector2(-22, -6 + wave * 0.4)), _up(neck + Vector2(-34, -16 + wave))])
	c.draw_polyline(tail, Kit.INK, 11)
	c.draw_polyline(tail, trim, 7)
	c.draw_line(tail[1], tail[2], cloth, 2.0)
	Kit.limb(c, _up(neck + Vector2(-9, 0)), _up(neck + Vector2(9, 1)), 8, 8, trim)
	if not standing:
		_face(c, _up(head), skin, trim, mood, mt, charge, i)
	# the front arm: on the shooter, or wherever the feelings put it
	var elbow_a := Kit.joint(_up(shoulder + Vector2(6, 0)), _up(hand_a), 33, 33, -1)
	Kit.limb(c, _up(shoulder + Vector2(6, 0)), elbow_a, 9, 8, cloth)
	Kit.limb(c, elbow_a, _up(hand_a), 8, 7, cloth)
	Kit.disc(c, _up(hand_a), 8.5, skin)
	if charge > 0.0:   # the thumb pulled back, ready to snap
		Kit.disc(c, _up(hand_a + Vector2(-6.0 - 5.0 * charge, 6)), 4.0, skin, 2.0)
	if standing:
		_face(c, _up(head), skin, trim, mood, mt, charge, i)
	if bag:
		var top: Vector2 = _up(hand_a + Vector2(0, 6))
		var turn := sin(mt * 0.14) * 0.15
		var pts := PackedVector2Array()
		for q in [Vector2(-10, 6), Vector2(10, 6), Vector2(24, -18), Vector2(18, -38), Vector2(0, -44), Vector2(-18, -38), Vector2(-24, -18)]:
			pts.append(top + q.rotated(turn))
		Kit.shape(c, pts, Color("c98442"), 3.0)
		c.draw_line(top + Vector2(-11, 6).rotated(turn), top + Vector2(11, 6).rotated(turn), Color("6e3a2c"), 4)
		for g in 4:
			var q := top + Vector2(-12 + g * 8, 2 - 4.0 * (g % 2)).rotated(turn)
			c.draw_circle(q, 5.0, Kit.INK)
			c.draw_circle(q, 3.6, GLASS[(g + i) % GLASS.size()])
			c.draw_circle(q + Vector2(-1.2, -1.2), 1.3, Color.WHITE)
		if int(mt) % 30 < 12:   # glints
			var gl := top + Vector2(18 * sin(mt * 0.3), -52)
			c.draw_line(gl + Vector2(-7, 0), gl + Vector2(7, 0), Color(1, 1, 0.8), 3)
			c.draw_line(gl + Vector2(0, -7), gl + Vector2(0, 7), Color(1, 1, 0.8), 3)
	c.draw_set_transform(Vector2.ZERO)

func _up(p: Vector2) -> Vector2:
	return Vector2(p.x, -p.y)

func _oval(c: CanvasItem, at: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for k in 12:
		var a := TAU * k / 12.0
		pts.append(at + Vector2(cos(a) * rx, sin(a) * ry))
	c.draw_colored_polygon(pts, col)

## Drawn inside the transform of the kid: x is always forward.
func _face(c: CanvasItem, h: Vector2, skin: Color, trim: Color, mood: String, mt: float, charge: float, i: int) -> void:
	Kit.disc(c, h, 21, skin)
	var wide := mood in ["uh", "horror"]
	var er := 6.8 if wide else 4.8
	for p in [Vector2(2, 1), Vector2(14, 0)]:
		var at: Vector2 = h + p
		if mood == "lose":
			c.draw_line(at + Vector2(-3, 1), at + Vector2(3, 1), Kit.INK, 2.5)
			continue
		if charge > 0.6 and not wide:
			c.draw_line(at + Vector2(-3.5, 0), at + Vector2(3.5, -0.5), Kit.INK, 2.5)   # squinting to aim
			continue
		c.draw_circle(at, er + 1.2, Kit.INK)
		c.draw_circle(at, er, Color.WHITE)
		c.draw_circle(at + Vector2(1.2, 0.2), er * 0.5, Kit.INK)
		c.draw_circle(at + Vector2(0.2, -1.2), er * 0.18, Color.WHITE)
	var mouth: Vector2 = h + Vector2(11, 11)
	if wide:
		var open := 1.0 if mood == "horror" else 0.6
		_oval(c, mouth + Vector2(0, 2), 6.0, 8.5 * open, Kit.INK)
		_oval(c, mouth + Vector2(0, 4), 3.6, 4.5 * open, Color("b8323a"))
	elif mood in ["yay", "win"]:
		c.draw_arc(mouth + Vector2(0, -3), 6.0, 0.2, PI - 0.2, 8, Kit.INK, 3.0)
	elif mood in ["lose", "oh"]:
		c.draw_arc(mouth + Vector2(0, 4), 5.0, PI + 0.4, TAU - 0.4, 8, Kit.INK, 2.5)
		if mood == "lose" and int(mt) % 50 < 34:
			c.draw_circle(h + Vector2(14, 4 + (int(mt) % 50) * 0.5), 3.0, Color("8fd8ff"))
	else:
		if charge > 0.0:
			c.draw_line(mouth + Vector2(-4, 0), mouth + Vector2(4, 0), Kit.INK, 2.5)
			c.draw_circle(mouth + Vector2(4, 2), 3.2, Color("e86a7a"))   # tongue out
		else:
			c.draw_arc(mouth + Vector2(0, -4), 5.0, 0.5, PI - 0.5, 6, Kit.INK, 2.5)
	c.draw_circle(h + Vector2(17, 6), 3.6, Color(1.0, 0.45, 0.45, 0.35))
	c.draw_circle(h + Vector2(21, 3), 3.4, skin.darkened(0.12))   # the nose
	# the wool cap of a cold morning in Curitiba, the pompom late
	var lift := 7.0 if mood == "horror" else 0.0
	var cap := PackedVector2Array()
	for k in 11:
		var a := PI + PI * k / 10.0
		cap.append(h + Vector2(cos(a) * 22.5, sin(a) * 19.0 - 7.0 - lift))
	Kit.shape(c, cap, trim.darkened(0.12), 3.0)
	c.draw_line(h + Vector2(-22.5, -8 - lift), h + Vector2(22.5, -8 - lift), trim.darkened(0.35), 6)
	var droop := 1.0 if mood == "lose" else 0.0
	var pom := h + Vector2(-(6.0 + 12.0 * droop) - sin(s.t * 0.12 + i) * 2.0, -29.0 - lift + 24.0 * droop)
	c.draw_line(h + Vector2(-2.0, -23 - lift), pom, trim.darkened(0.12), 3)
	Kit.disc(c, pom, 6.5, Color.WHITE if i == 0 else Color("ffe36b"), 2.5)

func make_sounds() -> Dictionary:
	var clack := Synth.mix([Synth.tone(2600, 2500, 0.09, 0.35), Synth.tone(3900, 3800, 0.05, 0.2), Synth.tone(1700, 1650, 0.12, 0.15, "triangle")])
	return {
		"beat": Synth.mix([Synth.tone(520, 500, 0.08, 0.35, "triangle"), Synth.hiss(0.02, 0.2, 0.1)]),
		"drum": Synth.mix([Synth.tone(170, 80, 0.2, 0.6), Synth.hiss(0.08, 0.35, 0.6)]),
		"cock": Synth.tone(300, 420, 0.06, 0.2, "square"),
		"flick": Synth.mix([Synth.hiss(0.07, 0.35, 0.2), Synth.tone(950, 600, 0.04, 0.25)]),
		"clack": clack,
		"clink": Synth.tone(3300, 3200, 0.05, 0.18),
		"meet": Synth.mix([clack, Synth.tone(3100, 3000, 0.3, 0.4), Synth.after(Synth.hiss(0.05, 0.1, 0.1), Synth.tone(520, 300, 0.4, 0.3, "triangle"), 0.15)]),
		"pebble": Synth.mix([Synth.tone(1400, 900, 0.03, 0.18), Synth.hiss(0.03, 0.15, 0.3)]),
		"plink": Synth.tone(1900, 1800, 0.05, 0.16),
		"out": Synth.tone(660, 990, 0.13, 0.25, "triangle"),
		"outbig": Synth.after(Synth.tone(523, 523, 0.12, 0.3, "triangle"), Synth.tone(784, 784, 0.3, 0.3, "triangle"), 0.1),
		"rain": Synth.mix([Synth.tone(2400, 2300, 0.05, 0.15), Synth.after(Synth.tone(2900, 2800, 0.05, 0.15), Synth.tone(2100, 2000, 0.05, 0.15), 0.07)]),
		"scream": Synth.mix([Synth.tone(950, 380, 0.8, 0.22, "saw"), Synth.tone(720, 300, 0.8, 0.18, "saw")]),
		"bell": Synth.mix([Synth.tone(880, 878, 1.2, 0.35), Synth.tone(2217, 2210, 0.7, 0.2)]),
		"cheer": Synth.mix([Synth.hiss(0.9, 0.25, 0.4), Synth.after(Synth.tone(523, 523, 0.15, 0.25, "square"), Synth.tone(784, 784, 0.4, 0.25, "square"), 0.12)]),
	}
