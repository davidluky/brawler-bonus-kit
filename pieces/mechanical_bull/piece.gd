extends "res://kit/piece.gd"
## MECHANICAL BULL on the riverside of Porto Alegre, at sunset. A party game for two, best of three rounds.
## Two iron bulls stand on two mattresses and share one old motor between them, with a brick chimney and a dial.
## LEFT / RIGHT = lean. PUNCH = raise the hat in the free hand (twice the points, and the bull throws harder). GUARD = both hands.
## The rule: before every turn the bull's head swings to one side and steam comes out of the nose (22 to 38 ticks of warning).
## Lean toward the head when the turn comes: your bull calms down, a yellow spark runs along the shaft and the other bull goes mad.
## Lean the wrong way, or not at all, and the rider is thrown toward the other side. Lean too long and you slide your own way.
##
## Storyboard
##  0.0 s  Both riders sit on calm bulls, a triangle over each head. The motor coughs, the round number pops, the bell rings.
##  1.0 s  First turn: the neck bends, the eye turns, steam from the nostrils. 3 ticks of stillness with a white flash on the head,
##         then the whip: the body swings toward the head, bucks up, and the rider's body follows as a chain,
##         hip at once, back later, neck later still, the free arm last, with the hat.
##  3-7 s  The motor gets stronger every second. A good lean sends the dial needle and a spark to the other side.
##         Past half balance the rider starts the slow slide: chin up, eyes closed, smiling, perfectly dignified,
##         while the whole body tilts further and further and the slide whistle goes down. Leaning back saves him, slowly.
##  Fall   At full tilt the grip lets go: 4 ticks frozen with a flash, then he flies off in an arc and lands on his back on the
##         mattress. The mattress sinks, bulges and throws him up again twice; air puffs out, the hat lands last.
##         Last one on wins the round. At the bell (6.3 s) the one with fewer points slides off anyway, very slowly.
##  Next   The fallen rider hops back on, his hat follows him home. Round 2, round 3 (it ends at 2 wins).
##  End    The champion stands up on the back of his bull, both arms up, hat waving, confetti in his colour.
##         The other one lies on the mattress, legs in the air, and his own bull turns its head to look down at him and snorts.
## Points: 1000 for each round; on the bull, 1 point every 4 ticks, 2 with the hat up. The time on the bull breaks a tie.
## Each round won tips the motor a little toward the leader's bull, so the one behind gets a calmer ride next time.
const MOUNT := 60
const RIDE := 380
const EXTRA := 28        # level at the bell: the bulls go wild and they ride on this long
const AFTER := 120
const ENDING := 150
const LAST := 1230       # the ending lasts at least until this tick
const BX := [250.0, 710.0]
const FY := 452.0        # the middle of each mattress, on the floor
const PIVOT := 64.0      # the top of the pole, over the floor
const SEAT := 70.0       # from the pole to the seat
const SLIDE := 0.52      # past this the rider slides by himself
const WARN_MAX := 38
const WARN_MIN := 22
const LAND := 24         # ticks of flight from the bull to the mattress
const CLIMB := 40
const LIE_X := 72.0
const LIE_Y := 16.0
const HIDE := Color("4a2b20")
const HIDE_LIT := Color("7d4a31")
const MUZZLE := Color("c48f78")
const HORN := Color("efe3c4")
const IRON := Color("565f78")
const CHROME := Color("aab3c4")
const BRASS := Color("d9a441")
const BRICK := Color("b5543a")
const VINYL := Color("2f4f86")
const PIPING := Color("f2d6a2")
const LEATHER := Color("7a2e2a")
const PANTS := Color("5d5049")
const SKIN := Color("d9a074")
const HAT := Color("2b2028")
const BOOT := Color("3a2620")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Mechanical bull", "city": "porto_alegre", "seconds": 30, "versus": true}

func start() -> void:
	s.phase = "mount"
	s.pt = 0
	s.round = 1
	s.hold = 0
	s.wins = [0, 0]
	s.pts = [0, 0]          # points of riding, all rounds
	s.rpts = [0, 0]         # points of riding, this round
	s.good = [0, 0]         # turns answered with the right lean, this round
	s.rival = 0
	s.share = 0.5           # the part of the motor that goes to bull 1
	s.power = 0.0
	s.spin = 0.0
	s.winner = -1
	s.champ = -1
	s.wild = 0.0            # 0 to 1: level at the bell, so the bulls go wild until one falls
	s.ring = 99             # ticks since the bell rang
	s.luck = rand_int(0, 9999)
	s.char = [rand_int(0, 99999), rand_int(0, 99999)]   # who is quick and who is careless: by chance, never by seat
	s.ai = {"seen": -1, "delay": 10, "miss": false, "wrong": false, "hand": false}
	s.puffs = []
	s.bolts = []
	s.pops = []
	s.b = []
	s.r = []
	s.m = []
	for i in 2:
		s.b.append({"roll": 0.0, "vroll": 0.0, "shift": 0.0, "vshift": 0.0, "lift": 0.0, "vlift": 0.0, "neck": 0.0, "vneck": 0.0,
			"ph": rand_float(0.0, 6.0), "warn": 0, "wlen": 30, "dir": 1, "next": rand_int(44, 70), "stop": 0, "count": 0,
			"fury": 0.0, "flash": 0, "mad": 0, "look": 0.0})
		s.r.append({"on": true, "bal": 0.0, "vbal": 0.0, "lean": 0.0, "hand": false, "up": 0.0, "last": 0,
			"hip": 0.0, "back": 0.0, "vback": 0.0, "nk": 0.0, "vnk": 0.0, "arm": 0.0, "varm": 0.0,
			"ft": 0, "side": 1.0, "fx": 0.0, "fy": 0.0, "climb": -1, "push": false, "sliding": false,
			"grin": 0, "jolt": 0, "flash": 0, "stand": 0.0, "lie_x": BX[i], "tilt": 0.0,
			"hat": {"on": true, "x": 0.0, "y": 0.0, "z": 0.0, "vx": 0.0, "vz": 0.0, "a": 0.0, "va": 0.0, "rest": false}})
		s.m.append({"dent": 0.0, "vdent": 0.0, "at": BX[i]})

func points(i: int) -> int:
	if i == 1 and s.players == 1:
		return s.rival
	return s.score[i]

func tick(inputs: Array) -> void:
	_particles()
	if s.hold > 0:
		s.hold -= 1
		return
	s.pt += 1
	s.ring += 1
	var keys := [int(inputs[0]), 0]
	keys[1] = int(inputs[1]) if s.players > 1 else _rival()
	match s.phase:
		"mount":
			_mount()
			if s.pt == 12:
				play("chug")
			if s.pt >= MOUNT:
				_phase("ride")
				_bell()
		"ride":
			_ride(keys)
		"after":
			_after()
		"end":
			_finale()
	s.spin += 0.04 + 0.16 * s.power
	for i in 2:
		_bull_body(i)
		_rider_body(i)
		s.r[i].last = keys[i]
	_sync()

func _phase(to: String) -> void:
	s.phase = to
	s.pt = 0

func _bell() -> void:
	s.ring = 0
	play("bell")

func _sync() -> void:
	for i in 2:
		var n: int = int(s.wins[i]) * 1000 + int(s.pts[i]) / 4
		if i == 1 and s.players == 1:
			s.rival = n
		else:
			s.score[i] = n

# ---------------------------------------------------------------- the round

func _mount() -> void:
	s.power = move_toward(s.power, 0.0, 0.02)
	for i in 2:
		var r: Dictionary = s.r[i]
		var b: Dictionary = s.b[i]
		b.fury = move_toward(b.fury, 0.0, 0.05)
		if r.on:
			r.bal = lerpf(r.bal, 0.0, 0.12)
			r.vbal = 0.0
		_climb(i)

func _climb(i: int) -> void:
	var r: Dictionary = s.r[i]
	if r.climb < 0:
		return
	r.climb += 1
	if r.climb == 1:
		var m: Dictionary = s.m[i]
		m.at = r.lie_x
		m.vdent += 0.18
		play("hop")
	if r.climb >= CLIMB:
		r.climb = -1
		r.on = true
		r.bal = 0.0
		r.vbal = 0.0
		r.hat.on = true
		r.hat.rest = false
		play("seat")

func _ride(keys: Array) -> void:
	var u: float = float(s.pt) / RIDE
	var total: float = 0.85 + 2.2 * u * u
	s.power = total
	var level: bool = s.pt >= RIDE and s.r[0].on and s.r[1].on and s.rpts[0] == s.rpts[1]
	if level and s.wild == 0.0:
		_bell()
		for b in s.b:
			b.mad = 30
			b.next = mini(b.next, 1)      # one more turn comes for each, at once
	s.wild = move_toward(s.wild, 1.0 if level else 0.0, 0.1)
	s.power += s.wild
	s.share = move_toward(s.share, 0.5 + 0.13 * (s.wins[1] - s.wins[0]), 0.0006)
	for i in 2:
		var b: Dictionary = s.b[i]
		b.fury = total * 2.0 * (s.share if i == 1 else 1.0 - s.share)
	var hits := []
	for i in 2:
		var b: Dictionary = s.b[i]
		var r: Dictionary = s.r[i]
		var k: int = keys[i]
		if r.on:
			var want := float(int(k & Kit.RIGHT != 0) - int(k & Kit.LEFT != 0))
			r.lean = move_toward(r.lean, want, 0.17)
			var pressed: int = k & ~int(r.last)
			if pressed & Kit.PUNCH:
				r.hand = not r.hand
				play("hat")
			if k & Kit.GUARD:
				r.hand = false
			s.rpts[i] += 2 if r.hand else 1
			s.pts[i] += 2 if r.hand else 1
		var fc := _calm(b)
		if b.stop > 0:
			b.stop -= 1
			if b.stop == 0:
				hits.append(i)
		elif b.warn > 0:
			b.warn -= 1
			if b.warn == 0:
				b.stop = 3
				b.flash = 7
				play("snort%d" % i)
		else:
			b.next -= 1
			if b.next <= 0:
				b.dir = 1 if rand_int(0, 1) == 1 else -1
				b.wlen = int(round(lerpf(WARN_MAX, WARN_MIN, fc))) if s.wild == 0.0 else 20
				b.warn = b.wlen
				b.count += 1
				play("creak")
	# every turn of this tick is judged first, and only then they land: neither bull goes first
	var grades := []
	for i in hits:
		var b: Dictionary = s.b[i]
		var r: Dictionary = s.r[i]
		var d: float = b.dir
		grades.append(0 if not r.on else 1 if r.lean * d > 0.45 else -1 if r.lean * d < -0.3 else 0)
	for n in hits.size():
		var i: int = hits[n]
		var b: Dictionary = s.b[i]
		var r: Dictionary = s.r[i]
		var d: float = b.dir
		var fc := _calm(b)
		var imp: float = (0.3 + 0.6 * fc) * rand_float(0.75, 1.35)
		if r.hand:
			imp *= 1.35
		var g: int = grades[n]
		if g != 1:      # the wild part is hard on whoever does not answer the turn
			imp *= 1.0 + 2.5 * s.wild
		if g == 1:
			imp *= 0.25
			s.good[i] += 1
			s.share += 0.065 if i == 0 else -0.065
			s.bolts.append({"to": 1 - i, "t": 0})
			r.grin = 30
			play("hup")
		elif g == -1:
			imp *= 1.6
			s.share += -0.05 if i == 0 else 0.05
			r.jolt = 26
			play("oof")
		else:
			r.jolt = 16
		if r.on:
			r.vbal += -d * imp * 0.07
		b.vroll += d * 0.05 * (0.6 + fc)
		b.vshift += d * 4.5 * (0.6 + fc)
		b.vlift -= 3.5 * (0.6 + fc)
		b.next = int(rand_int(int(lerpf(66, 24, fc)), int(lerpf(96, 44, fc))) * (1.0 - 0.6 * s.wild))
		play("whip")
		s.puffs.append({"x": BX[i] + d * 30.0, "y": FY - 6.0, "t": 0, "vx": d * 1.4, "size": 14.0, "col": 0})
	s.share = clampf(s.share, 0.25, 0.75)
	for i in 2:
		_balance(i, false)
	var off := []
	for i in 2:
		if not s.r[i].on:
			off.append(i)
	if off.size() == 2:
		var w := _more_points()
		_close(w if w >= 0 else _better(), true)
	elif off.size() == 1:
		_close(1 - int(off[0]), true)
	elif s.pt >= RIDE:
		var w := _more_points()
		if w < 0 and s.pt >= RIDE + EXTRA:     # still level after the wild part: the worse rider slides off
			w = _better()
		if w >= 0:
			_close(w, false)

func _calm(b: Dictionary) -> float:
	return clampf(float(b.fury) / 2.2, 0.0, 1.0)

func _more_points() -> int:
	if s.rpts[0] == s.rpts[1]:
		return -1
	return 0 if s.rpts[0] > s.rpts[1] else 1

## Level in points: whoever answered more turns, then whoever sits straighter, then a coin.
func _better() -> int:
	if s.good[0] != s.good[1]:
		return 0 if s.good[0] > s.good[1] else 1
	var d: float = absf(s.r[0].bal) - absf(s.r[1].bal)
	return 1 if d > 0.0 else 0 if d < 0.0 else rand_int(0, 1)

func _balance(i: int, forced: bool) -> void:
	var r: Dictionary = s.r[i]
	if not r.on:
		return
	var bal: float = r.bal
	var f: float = r.lean * 0.0009
	if forced:   # quick to the edge, then the long dignified slide
		f = signf(r.side) * (0.0018 if absf(bal) < SLIDE - 0.05 else 0.0004)
	elif absf(bal) < SLIDE:
		f -= bal * 0.0012
	else:
		f += signf(bal) * 0.0006
	r.vbal = (r.vbal + f) * 0.93
	r.bal += r.vbal
	var now: bool = absf(r.bal) > SLIDE and r.vbal * signf(r.bal) > 0.0
	if now and not r.sliding:
		play("slide")
	r.sliding = absf(r.bal) > SLIDE - 0.08 and (r.sliding or now)
	if absf(r.bal) >= 1.0:
		_throw(i)

## After the round only the one who lost at the bell keeps sliding; the others find their seat again.
func _settle(i: int) -> void:
	var r: Dictionary = s.r[i]
	if r.push:
		_balance(i, true)
	elif r.on:
		r.vbal = float(r.vbal) * 0.85
		r.bal = lerpf(r.bal, 0.0, 0.05)
		r.sliding = false

func _throw(i: int) -> void:
	var r: Dictionary = s.r[i]
	var b: Dictionary = s.b[i]
	r.on = false
	r.side = signf(r.bal)
	r.ft = 0
	r.flash = 6
	r.sliding = false
	r.tilt = r.back
	var seat := _seat(i)
	r.fx = seat.x
	r.fy = seat.y
	r.lie_x = BX[i] + r.side * LIE_X
	var head: Vector2 = seat + _dirv(float(r.back)) * 50.0 + _dirv(float(r.nk)) * 30.0
	if r.up > 0.5:
		head = seat + Vector2(r.side * 60.0, -150.0)
	var hat: Dictionary = r.hat
	hat.on = false
	hat.rest = false
	hat.x = head.x
	hat.y = FY + LIE_Y
	hat.z = FY + LIE_Y - head.y + 14.0
	hat.vx = r.side * rand_float(1.2, 2.2)
	hat.vz = rand_float(4.0, 5.5)
	hat.a = 0.0
	hat.va = rand_float(0.12, 0.25) * r.side
	r.hand = false
	b.warn = 0
	b.stop = 0
	s.hold = 4
	play("throw")

func _close(w: int, by_fall: bool) -> void:
	s.winner = w
	if w >= 0:
		s.wins[w] += 1
		s.pops.append({"x": BX[w], "y": 150.0, "t": 0, "n": 1000, "slot": w})
		var loser: Dictionary = s.r[1 - w]
		if loser.on:     # at the bell the one behind slides off anyway, with dignity
			loser.push = true
			loser.side = 1.0 if loser.bal > 0.0 or loser.bal == 0.0 and s.luck % 2 == 0 else -1.0
	if not by_fall:
		_bell()
	else:
		play("cheer")
	for b in s.b:
		b.warn = 0
		b.stop = 0
	_phase("after")

func _after() -> void:
	s.power = move_toward(s.power, 0.0, 0.03)
	for i in 2:
		var r: Dictionary = s.r[i]
		var b: Dictionary = s.b[i]
		b.fury = move_toward(b.fury, 0.0, 0.04)
		r.lean = move_toward(r.lean, 0.0, 0.1)
		if r.on and i == s.winner:
			r.hand = true
		_settle(i)
	var busy := false
	for r in s.r:
		busy = busy or r.push and r.on or not r.on and r.climb < 0 and r.ft < LAND + 30
	if s.pt >= AFTER + 20 or s.pt >= AFTER and not busy:
		var done: bool = s.round == 3 or s.wins[0] == 2 or s.wins[1] == 2
		if done:
			_phase("end")
			for r in s.r:      # nobody carries the slide of the last round into the end: the champion stays up
				r.push = false
				r.sliding = false
			s.champ = -1 if points(0) == points(1) else 0 if points(0) > points(1) else 1
			if s.champ >= 0:
				var loser: Dictionary = s.r[1 - s.champ]
				if loser.on:
					loser.push = true
					loser.side = 1.0 if loser.bal >= 0.0 else -1.0
			play("cheer")
			_bell()
		else:
			s.round += 1
			_phase("mount")
			_reset_round()

func _reset_round() -> void:
	s.share = 0.5 + 0.13 * (s.wins[1] - s.wins[0])   # the motor leans toward whoever leads: the round behind is easier
	s.rpts = [0, 0]
	s.good = [0, 0]
	s.wild = 0.0
	s.winner = -1
	for i in 2:
		var r: Dictionary = s.r[i]
		var b: Dictionary = s.b[i]
		r.push = false
		r.hand = false
		r.lean = 0.0
		r.sliding = false
		if not r.on:
			r.climb = 0
		b.warn = 0
		b.stop = 0
		b.next = rand_int(44, 70)

func _finale() -> void:
	s.power = move_toward(s.power, 0.25, 0.02)
	for i in 2:
		var r: Dictionary = s.r[i]
		var b: Dictionary = s.b[i]
		r.lean = move_toward(r.lean, 0.0, 0.1)
		b.fury = move_toward(b.fury, 0.5 if i == s.champ else 0.0, 0.03)
		_settle(i)
		if i == s.champ or s.champ < 0:
			if not r.on and r.climb < 0 and r.ft > 70:
				r.climb = 0
			_climb(i)
			if r.on:
				r.stand = move_toward(r.stand, 1.0, 0.04)
				r.hand = true
	if s.pt % 50 == 20 and s.champ >= 0:
		play("snort%d" % (1 - s.champ))

func finished() -> bool:
	return s.phase == "end" and s.pt >= ENDING and s.t >= LAST

# ---------------------------------------------------------------- bodies (state that follows the rules, for the eye)

func _spring(d: Dictionary, key: String, vkey: String, target: float, k: float, damp: float) -> void:
	var v: float = (float(d[vkey]) + (target - float(d[key])) * k) * damp
	d[vkey] = v
	d[key] = float(d[key]) + v

func _bull_body(i: int) -> void:
	var b: Dictionary = s.b[i]
	var r: Dictionary = s.r[i]
	var fc := _calm(b)
	var live: bool = s.phase == "ride" or s.phase == "end" and i == s.champ
	b.flash = maxi(b.flash - 1, 0)
	b.mad = maxi(b.mad - 1, 0)
	var neck_to := 0.0
	var roll_to := 0.0
	if b.warn > 0 or b.stop > 0:
		neck_to = float(b.dir)
		roll_to = -float(b.dir) * 0.05      # the wind-up: the body leans away before the whip
	if s.phase == "end" and s.champ >= 0 and i != s.champ:
		neck_to = 0.6 * float(r.side)        # it turns its head to look at the rider on the mattress
	b.look = move_toward(b.look, 1.0 if r.sliding else 0.0, 0.08)
	_spring(b, "neck", "vneck", neck_to, 0.13, 0.74)
	if b.stop > 0:
		return
	if live:
		b.ph += 0.07 + 0.1 * fc
		roll_to += sin(b.ph) * 0.05 * (0.3 + fc)
	_spring(b, "roll", "vroll", roll_to, 0.16, 0.82)
	_spring(b, "shift", "vshift", 0.0, 0.14, 0.8)
	var buck: float = -(3.0 + 10.0 * fc) * maxf(sin(b.ph * 2.0), 0.0) if live else 0.0
	_spring(b, "lift", "vlift", buck, 0.2, 0.75)

func _rider_body(i: int) -> void:
	var r: Dictionary = s.r[i]
	var b: Dictionary = s.b[i]
	r.grin = maxi(r.grin - 1, 0)
	r.jolt = maxi(r.jolt - 1, 0)
	r.flash = maxi(r.flash - 1, 0)
	r.up = move_toward(r.up, 1.0 if r.hand else 0.0, 0.12)
	if r.on:
		var over: float = maxf(absf(float(r.bal)) - SLIDE, 0.0) * signf(r.bal)
		r.hip = float(b.roll) + float(r.bal) * 0.95 + over * 0.8   # past the edge the tilt grows faster: nearly flat before he lets go
		var chin: float = -0.25 * signf(r.bal) if r.sliding else 0.0   # the dignified chin goes up the hill
		_spring(r, "back", "vback", r.hip + r.lean * 0.3, 0.2, 0.7)
		_spring(r, "nk", "vnk", r.back + r.lean * 0.14 + chin, 0.14, 0.76)
		_spring(r, "arm", "varm", r.nk, 0.09, 0.82)
	else:
		r.ft += 1
		if r.ft == LAND:
			var m: Dictionary = s.m[i]
			m.at = r.lie_x
			m.vdent += 0.5
			s.hold = 5
			play("boing")
			play("pff")
			for k in 8:
				var a := TAU * k / 8.0
				s.puffs.append({"x": r.lie_x + cos(a) * 44.0, "y": FY + LIE_Y + sin(a) * 10.0, "t": -(k % 3), "vx": cos(a) * 2.4,
					"size": 11.0 + 3.0 * (k % 2), "col": 1})
	var hat: Dictionary = r.hat
	if not hat.on and not hat.rest:
		hat.x += hat.vx
		hat.z += hat.vz
		hat.vz -= 0.2
		hat.vx *= 0.99
		hat.a += hat.va
		if hat.z <= 14.0 and hat.vz < 0.0:
			hat.z = 14.0
			hat.vz *= -0.3
			hat.vx *= 0.4
			hat.va *= 0.3
			if absf(hat.vz) < 0.9:
				hat.rest = true
				hat.vz = 0.0
				play("flap")
	var m: Dictionary = s.m[i]
	_spring(m, "dent", "vdent", 0.0, 0.11, 0.87)

func _particles() -> void:
	for list in [s.puffs, s.bolts, s.pops]:
		for p in list:
			p.t += 1
	for p in s.puffs:
		p.x += p.vx
		p.vx *= 0.93
	s.puffs = s.puffs.filter(func(p): return p.t < 34)
	for bolt in s.bolts:
		if bolt.t == 16:
			var b: Dictionary = s.b[bolt.to]
			b.mad = 30
			play("zap")
	s.bolts = s.bolts.filter(func(p): return p.t < 18)
	s.pops = s.pops.filter(func(p): return p.t < 70)

## The point where the rider sits, in screen pixels.
func _seat(i: int) -> Vector2:
	var b: Dictionary = s.b[i]
	return _pivot(i) + Vector2(0, -SEAT).rotated(float(b.roll))

func _pivot(i: int) -> Vector2:
	var b: Dictionary = s.b[i]
	return Vector2(BX[i] + float(b.shift), FY - PIVOT + float(b.lift))

func _dirv(a: float) -> Vector2:
	return Vector2(sin(a), -cos(a))

# ---------------------------------------------------------------- players without hands

## What a rider does: leans toward the head when he has seen the neck long enough, leans back when he slides.
func _think(i: int, delay: int, miss: bool, wrong: bool, late: float, want_hand: bool) -> int:
	if s.phase != "ride":
		return 0
	var r: Dictionary = s.r[i]
	var b: Dictionary = s.b[i]
	if not r.on:
		return 0
	var out := 0
	var seen: int = int(b.wlen) - int(b.warn)
	if (b.warn > 0 and seen >= delay or b.stop > 0) and not miss:
		var d: int = b.dir if not wrong else -int(b.dir)
		out = Kit.RIGHT if d > 0 else Kit.LEFT
	elif absf(r.bal) > 0.36 + late and b.warn == 0:
		out = Kit.LEFT if r.bal > 0.0 else Kit.RIGHT
	if want_hand != bool(r.hand) and absf(r.bal) < 0.3:
		out |= Kit.PUNCH
	return out

func _rival() -> int:
	var b: Dictionary = s.b[1]
	if s.phase != "ride":
		return 0
	if b.warn > 0 and s.ai.seen != b.count:
		s.ai.seen = b.count
		s.ai.delay = rand_int(7, 24)
		s.ai.miss = rand_int(0, 99) < 22
		s.ai.wrong = rand_int(0, 99) < 8
		if rand_int(0, 4) == 0:
			s.ai.hand = not s.ai.hand
	return _think(1, s.ai.delay, s.ai.miss, s.ai.wrong, 0.1, s.ai.hand)

func bot(p: int) -> int:
	var b: Dictionary = s.b[p]
	var own: int = s.char[p]
	var turn: int = b.count
	var delay: int = 5 + int(10.0 * Kit.noise(own)) + int(8.0 * Kit.noise(turn * 13 + own))
	var miss: bool = Kit.noise(turn * 7 + own + 3) < 0.18
	var wrong: bool = Kit.noise(turn * 11 + own + 5) < 0.06
	var late: float = 0.2 * Kit.noise(own + 9)
	var want_hand: bool = Kit.noise(int(s.t / 150) * 5 + own) > 0.4 and _calm(b) < 0.6   # both hands when the bull goes mad
	return _think(p, delay, miss, wrong, late, want_hand)

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	_motor(c)
	_shafts(c)
	for i in 2:
		_mattress(c, i)
	for i in 2:
		_pedestal(c, i)
		_bull_back(c, i)
		var r: Dictionary = s.r[i]
		if r.on:
			if r.stand > 0.0:
				_standing(c, i)
			else:
				_seated(c, i)
		_bull_head(c, i)
	for i in 2:
		var r: Dictionary = s.r[i]
		if not r.on and r.climb < 0:
			if r.ft >= LAND:
				_lying(c, i)
			else:
				_flying(c, i)
		if r.climb >= 0:
			_climbing(c, i)
		_hat_loose(c, i)
	for p in s.puffs:
		if p.t < 0:
			continue
		var u: float = Kit.span(p.t, 0, 34)
		var col: Color = Color(1.0, 0.96, 0.9, 0.4 * (1.0 - u)) if p.col == 1 else Color(0.75, 0.68, 0.62, 0.5 * (1.0 - u))
		c.draw_circle(Vector2(p.x, p.y - 10.0 * u), p.size * (0.5 + 0.9 * Kit.ease_out(u)), col)
	for p in s.pops:
		var up: float = Kit.ease_out(Kit.span(p.t, 0, 20))
		Kit.burst(c, Vector2(p.x, p.y + 20), p.t, 60, Hero.CLOTH[p.slot], 5)
		Kit.text(c, str(p.n), Vector2(p.x, p.y - 30.0 * up), 34, Hero.CLOTH[p.slot].lightened(0.3))
	if s.phase == "mount" and s.pt < 50:
		var pop: float = Kit.overshoot(Kit.span(s.pt, 0, 12)) * (1.0 - Kit.ease_in(Kit.span(s.pt, 38, 50)))
		if pop > 0.05:
			Kit.text(c, str(s.round), Vector2(480, 150), int(20 + 50 * pop), Color("ffe36b"))
	if s.round == 1 and (s.phase == "mount" or s.phase == "ride" and s.pt < 40):
		for i in 2:
			var tip: Vector2 = _seat(i) + Vector2(0, -150 - 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[i])
	if s.phase == "end":
		_confetti(c)

# ---------------------------------------------------------------- the motor, the shafts, the mattresses

func _motor(c: CanvasItem) -> void:
	var shake: Vector2 = Vector2(sin(s.t * 1.7), cos(s.t * 2.3)) * (0.6 + 0.9 * s.power)
	var o := Vector2(480, 394) + shake
	Kit.shadow(c, Vector2(480, 396), 120)
	# the brick chimney, like the old power station across the road
	var ch := o + Vector2(26, -66)
	Kit.box(c, Rect2(ch.x - 9, ch.y - 64, 18, 64), BRICK)
	for k in 8:
		var y := ch.y - 6.0 - k * 8.0
		c.draw_line(Vector2(ch.x - 9, y), Vector2(ch.x + 9, y), BRICK.darkened(0.3), 1.5)
		var x := ch.x - 4.0 + 8.0 * (k % 2)
		c.draw_line(Vector2(x, y), Vector2(x, y - 8), BRICK.darkened(0.3), 1.5)
	Kit.box(c, Rect2(ch.x - 12, ch.y - 70, 24, 7), BRICK.darkened(0.25))
	for k in 6:   # smoke: darker and faster with more power
		var u: float = fposmod(s.t * (0.008 + 0.006 * s.power) + k / 6.0, 1.0)
		var at := ch + Vector2(10.0 * u + 18.0 * u * u + 4.0 * sin(u * 9.0 + k), -74.0 - 90.0 * u)
		var grey: float = lerpf(0.75, 0.35, clampf(s.power / 2.3, 0.0, 1.0))
		c.draw_circle(at, 6.0 + 16.0 * u, Color(grey, grey * 0.95, grey * 1.05, 0.55 * (1.0 - u)))
	# the box
	var body := PackedVector2Array([o + Vector2(-44, 0), o + Vector2(-44, -60), o + Vector2(-38, -68), o + Vector2(38, -68), o + Vector2(44, -60), o + Vector2(44, 0)])
	Kit.shape(c, body, IRON)
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(-38, -64), o + Vector2(38, -64), o + Vector2(40, -58), o + Vector2(-40, -58)]), IRON.lightened(0.3))
	for k in 5:
		c.draw_circle(o + Vector2(-36 + k * 18, -6), 2.2, IRON.lightened(0.45))
	# the dial: which bull gets more of the motor
	var dial := o + Vector2(2, -42)
	c.draw_circle(dial, 17, Kit.INK)
	c.draw_circle(dial, 14.5, Color("f4ecd8"))
	c.draw_arc(dial, 11, PI, PI * 1.45, 8, Hero.CLOTH[0], 4)
	c.draw_arc(dial, 11, PI * 1.55, TAU, 8, Hero.CLOTH[1], 4)
	var needle: float = -PI * 0.5 + (s.share - 0.5) * 2.4 + sin(s.t * 0.9) * 0.03 * s.power
	c.draw_line(dial, dial + Vector2(cos(needle), sin(needle)) * 13.0, Color("c0302a"), 3)
	c.draw_circle(dial, 3, Kit.INK)
	# the flywheel
	var fly := o + Vector2(26, -22)
	c.draw_circle(fly, 18, Kit.INK)
	c.draw_circle(fly, 15, IRON.darkened(0.25))
	for k in 4:
		var a: float = s.spin + k * PI * 0.5
		c.draw_line(fly, fly + Vector2(cos(a), sin(a)) * 14.0, CHROME, 3)
	c.draw_arc(fly, 15, 0, TAU, 20, CHROME.darkened(0.2), 2)
	Kit.disc(c, fly, 4, BRASS, 1.5)
	# the round bell, on the side of the box
	var swing: float = sin(s.ring * 0.9) * 0.4 * (1.0 - Kit.span(s.ring, 0, 40))
	c.draw_set_transform(o + Vector2(-30, -60), swing, Vector2(0.8, 0.8))
	Kit.Art.put(c, "south", "bell", Vector2(0, 44))
	c.draw_set_transform(Vector2.ZERO)
	# a gourd of mate on the warm lid, for whoever runs the motor
	var cuia := o + Vector2(-10, -68) + Vector2(0, -absf(shake.y) * 0.6)
	Kit.shape(c, PackedVector2Array([cuia + Vector2(-8, 0), cuia + Vector2(-11, -9), cuia + Vector2(-9, -17), cuia + Vector2(9, -17), cuia + Vector2(11, -9), cuia + Vector2(8, 0)]), Color("7a5a2e"), 2.0)
	c.draw_line(cuia + Vector2(-9, -16), cuia + Vector2(9, -16), Color("5f8f3a"), 4)
	c.draw_line(cuia + Vector2(2, -15), cuia + Vector2(7, -30), Kit.INK, 4)
	c.draw_line(cuia + Vector2(2, -15), cuia + Vector2(7, -30), CHROME, 2)

func _shaft_ends(i: int) -> Array:
	var d := -1.0 if i == 0 else 1.0
	return [Vector2(480 + d * 40, 388), Vector2(BX[i] + d * -160.0, 422)]

func _shafts(c: CanvasItem) -> void:
	for i in 2:
		var ends := _shaft_ends(i)
		var a: Vector2 = ends[0]
		var b: Vector2 = ends[1]
		c.draw_line(a, b, Kit.INK, 10)
		c.draw_line(a, b, IRON.darkened(0.1), 6)
		var bull: Dictionary = s.b[i]
		var speed: float = 0.05 + 0.05 * float(bull.fury)
		for k in 5:
			var u: float = fposmod(k / 5.0 + s.spin * speed * 2.0, 1.0)
			var at := a.lerp(b, u)
			c.draw_line(at, at + (b - a).normalized() * 6.0, CHROME, 4)
	for bolt in s.bolts:   # the spark that carries the fury to the other bull
		var ends := _shaft_ends(bolt.to)
		var u: float = Kit.ease_in(Kit.span(bolt.t, 0, 16))
		var at: Vector2 = (ends[0] as Vector2).lerp(ends[1], u)
		c.draw_circle(at, 12, Color(1, 0.95, 0.5, 0.45))
		Kit.burst(c, at, fposmod(bolt.t * 3, 12), 18, Color("ffe36b"), bolt.t)
		c.draw_circle(at, 5, Color("fff6c0"))

func _sink(m: Dictionary, x: float) -> float:
	return float(m.extra) * 16.0 * exp(-pow((x - float(m.at)) / 70.0, 2.0))

func _mattress(c: CanvasItem, i: int) -> void:
	var m: Dictionary = (s.m[i] as Dictionary).duplicate()
	m.extra = float(m.dent) + _bounce(i).y
	var cx: float = BX[i]
	var rx := 172.0
	var ry := 42.0
	var top := PackedVector2Array()
	var front := PackedVector2Array()
	for k in 40:
		var a := TAU * k / 40.0
		var p := Vector2(cx + cos(a) * rx, FY + sin(a) * ry)
		p.y += _sink(m, p.x)
		top.append(p)
	for k in 21:
		var a := PI * k / 20.0
		var p := Vector2(cx + cos(a) * rx, FY + sin(a) * ry)
		p.y += _sink(m, p.x)
		front.append(p)
	var side := front.duplicate()
	for k in 21:
		var q: Vector2 = front[20 - k]
		side.append(q + Vector2(0, 18))
	Kit.shadow(c, Vector2(cx, FY + 18), rx * 2.1)
	Kit.shape(c, side, VINYL.darkened(0.35))
	Kit.shape(c, top, VINYL)
	# quilted seams, and the lit rim
	for k in 6:
		var a := TAU * k / 6.0 + 0.3
		var p := Vector2(cx + cos(a) * rx * 0.62, FY + sin(a) * ry * 0.62)
		p.y += _sink(m, p.x)
		c.draw_line(p + Vector2(-6, 0), p + Vector2(6, 0), VINYL.darkened(0.3), 3)
		c.draw_line(p + Vector2(0, -2), p + Vector2(0, 2), VINYL.darkened(0.3), 3)
	var rim := PackedVector2Array()
	for k in 25:
		var a := PI + PI * k / 24.0
		rim.append(Vector2(cx + cos(a) * rx * 0.86, FY + sin(a) * ry * 0.8))
	c.draw_polyline(rim, VINYL.lightened(0.25), 3)
	c.draw_polyline(front, PIPING, 3)
	var dent: float = m.extra
	if dent > 0.05:    # the crater under the body
		c.draw_set_transform(Vector2(m.at, FY + LIE_Y + 2.0), 0.0, Vector2(1.0, 0.26))
		c.draw_circle(Vector2.ZERO, 30.0 + 50.0 * dent, Color(0.05, 0.08, 0.2, 0.45 * minf(dent, 1.0)))
		c.draw_arc(Vector2.ZERO, 32.0 + 52.0 * dent, PI * 0.1, PI * 0.9, 12, VINYL.lightened(0.35), 6)
		c.draw_set_transform(Vector2.ZERO)
	if dent < -0.03:   # the bulge throws back a gloss
		c.draw_set_transform(Vector2(m.at, FY + LIE_Y - 4.0), 0.0, Vector2(1.0, 0.35))
		c.draw_circle(Vector2.ZERO, 30.0 - dent * 110.0, Color(1, 1, 1, 0.2))
		c.draw_set_transform(Vector2.ZERO)
	# horseshoes stitched on the front: the rounds won
	for k in int(s.wins[i]):
		var at: Vector2 = Vector2(cx - 26.0 * (s.wins[i] - 1) * 0.5 + k * 26.0, FY + ry + 10)
		c.draw_arc(at, 8, -PI * 0.5 + 0.6, -PI * 0.5 - 0.6 + TAU, 12, Kit.INK, 7)
		c.draw_arc(at, 8, -PI * 0.5 + 0.6, -PI * 0.5 - 0.6 + TAU, 12, Color("ffd34a"), 4)

func _pedestal(c: CanvasItem, i: int) -> void:
	var x: float = BX[i]
	var b: Dictionary = s.b[i]
	var top := FY - 22.0
	Kit.shadow(c, Vector2(x, FY + 2), 90)
	Kit.box(c, Rect2(x - 30, top, 60, 22), IRON)
	c.draw_set_transform(Vector2(x, top), 0.0, Vector2(1.0, 0.28))
	c.draw_circle(Vector2.ZERO, 33, Kit.INK)
	c.draw_circle(Vector2.ZERO, 30, IRON.lightened(0.3))
	c.draw_set_transform(Vector2.ZERO)
	for k in 4:
		c.draw_circle(Vector2(x - 22 + k * 14.7, top + 13), 2.2, IRON.lightened(0.5))
	var piv := _pivot(i)
	var foot: Vector2 = Vector2(x + float(b.shift) * 0.3, top)
	Kit.limb(c, foot, piv, 8, 7, CHROME)
	for k in 4:   # the rubber bellows round the piston
		var at := foot.lerp(piv, 0.15 + 0.17 * k)
		Kit.limb(c, at + Vector2(-13, 0), at + Vector2(13, 0), 5, 5, Color("2a2630"), 2.0)

# ---------------------------------------------------------------- the bull (seen from the front)

func _bull_frame(c: CanvasItem, i: int) -> void:
	var b: Dictionary = s.b[i]
	c.draw_set_transform(_pivot(i), float(b.roll), Vector2.ONE)

func _bull_back(c: CanvasItem, i: int) -> void:
	var b: Dictionary = s.b[i]
	var fc := _calm(b)
	_bull_frame(c, i)
	var body := PackedVector2Array()
	for k in 28:
		var a := TAU * k / 28.0
		var ca := cos(a)
		var sa := sin(a)
		var x := 66.0 * signf(ca) * pow(absf(ca), 0.8)
		var y := -24.0 + 42.0 * signf(sa) * pow(absf(sa), 0.9)
		if sa < 0.0:
			y -= 6.0 * pow(absf(ca), 4.0)    # the hump of the shoulders
		body.append(Vector2(x, y))
	Kit.shape(c, body, HIDE, 4)
	c.draw_circle(Vector2(-22, -46), 22, HIDE_LIT)
	c.draw_circle(Vector2(-30, -50), 10, HIDE_LIT.lightened(0.15))
	c.draw_line(Vector2(0, -62), Vector2(0, 14), HIDE.darkened(0.35), 2.5)   # the seam of the iron hide
	for k in 5:
		c.draw_circle(Vector2(5, -54 + k * 14), 1.8, CHROME.darkened(0.2))
	# the leather pad and its fringe
	var pad := PackedVector2Array([Vector2(-34, -66), Vector2(34, -66), Vector2(52, -44), Vector2(56, -20), Vector2(40, -22), Vector2(24, -40), Vector2(-24, -40), Vector2(-40, -22), Vector2(-56, -20), Vector2(-52, -44)])
	Kit.shape(c, pad, LEATHER, 3)
	for k in 7:
		var u := k / 6.0
		for sd in [-1.0, 1.0]:
			var at := Vector2(sd * lerpf(39, 55, u), lerpf(-23, -19, u))
			var sway: float = sin(s.t * 0.3 + k) * 2.0 - float(b.vroll) * 40.0
			c.draw_line(at, at + Vector2(sway, 9), LEATHER.darkened(0.3), 2.5)
	for sd in [-1.0, 1.0]:
		c.draw_polyline(PackedVector2Array([Vector2(sd * 32, -62), Vector2(sd * 48, -43), Vector2(sd * 51, -25)]), Color("e0b070"), 1.5)
	# the rope: a braid round the chest, the handle on top
	var rope := PackedVector2Array([Vector2(-63, -14), Vector2(-46, -36), Vector2(-22, -54), Vector2(0, -58), Vector2(22, -54), Vector2(46, -36), Vector2(63, -14)])
	c.draw_polyline(rope, Kit.INK, 9)
	c.draw_polyline(rope, Color("e8c060"), 5)
	for k in 6:
		var at: Vector2 = rope[k].lerp(rope[k + 1], 0.5)
		c.draw_line(at + Vector2(-2, -2), at + Vector2(2, 2), Color("a07a30"), 2)
	if b.mad > 0 or fc > 0.75:   # the mad one smokes from the back
		var heat: float = maxf(float(b.mad) / 30.0, (fc - 0.75) * 3.0)
		for k in 3:
			var u: float = fposmod(s.t * 0.05 + k / 3.0, 1.0)
			c.draw_circle(Vector2(-30 + 30 * k + 6 * sin(u * 7.0), -70 - 40 * u), 5 + 9 * u, Color(0.95, 0.9, 0.9, 0.4 * (1.0 - u) * clampf(heat, 0.0, 1.0)))
	c.draw_set_transform(Vector2.ZERO)

func _bull_head(c: CanvasItem, i: int) -> void:
	var b: Dictionary = s.b[i]
	var r: Dictionary = s.r[i]
	var fc := _calm(b)
	var neck: float = b.neck
	var roll: float = b.roll
	var piv := _pivot(i)
	var turn := neck * 0.38
	_bull_frame(c, i)
	var hc := Vector2(neck * 26.0, 8.0 + absf(neck) * 6.0)
	var root := Vector2(neck * 6.0, -18)
	# the neck, with folds on the side it turns to
	Kit.limb(c, root, hc + Vector2(0, -24), 30, 25, HIDE.darkened(0.12))
	if absf(neck) > 0.15:
		var sd := signf(neck)
		for k in 3:
			var at := root.lerp(hc, 0.3 + 0.17 * k) + Vector2(sd * (20.0 - 2.0 * k), -10)
			c.draw_arc(at, 9, PI * 0.5 - sd * 1.2, PI * 0.5 + sd * 0.2, 6, Kit.INK, 2.5)
	# the iron collar where the head is bolted on
	var col_at := root.lerp(hc + Vector2(0, -24), 0.55)
	c.draw_set_transform(piv + col_at.rotated(roll), roll + neck * 0.2, Vector2(1.0, 0.32))
	c.draw_circle(Vector2.ZERO, 31, Kit.INK)
	c.draw_circle(Vector2.ZERO, 28, IRON)
	c.draw_set_transform(piv, roll, Vector2.ONE)
	for k in 5:
		c.draw_circle(col_at + Vector2(-20 + k * 10, 6 - absf(k - 2) * 1.5), 2, CHROME)
	var head_at := piv + hc.rotated(roll)
	c.draw_set_transform(head_at, roll + turn, Vector2.ONE)
	var white: Color = Color(3, 3, 3) if b.flash > 3 else Color.WHITE
	# horns first, behind the ears
	for sd in [-1.0, 1.0]:
		var pts := [Vector2(sd * 24, -26), Vector2(sd * 44, -34), Vector2(sd * 60, -48), Vector2(sd * 64, -66)]
		var rad := [9.0, 7.0, 5.0, 2.5]
		for k in 3:
			Kit.limb(c, pts[k], pts[k + 1], rad[k], rad[k + 1], HORN.lerp(Color("5a4236"), 0.75 if k == 2 else 0.0) * white)
		var ear := PackedVector2Array([Vector2(sd * 26, -14), Vector2(sd * 46, -16), Vector2(sd * 52, -8), Vector2(sd * 30, -4)])
		Kit.shape(c, ear, HIDE * white, 2.5)
		c.draw_line(Vector2(sd * 32, -10), Vector2(sd * 46, -11), Color("c98080"), 3)
	var head := PackedVector2Array([Vector2(-30, -30), Vector2(30, -30), Vector2(28, -6), Vector2(24, 14), Vector2(23, 30), Vector2(12, 38), Vector2(-12, 38), Vector2(-23, 30), Vector2(-24, 14), Vector2(-28, -6)])
	Kit.shape(c, head, HIDE * white, 4)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-6, -28), Vector2(6, -28), Vector2(3, 10), Vector2(-3, 10)]), Color("e8dccb") * white)   # the white blaze
	var muz := PackedVector2Array([Vector2(-22, 14), Vector2(22, 14), Vector2(24, 26), Vector2(16, 38), Vector2(-16, 38), Vector2(-24, 26)])
	Kit.shape(c, muz, MUZZLE * white, 3)
	var flare: float = 1.0 + 0.5 * float(b.mad) / 30.0 + (0.4 if b.warn > 0 else 0.0)
	for sd in [-1.0, 1.0]:
		c.draw_set_transform(head_at + Vector2(sd * 9, 26).rotated(roll + turn), roll + turn + sd * 0.5, Vector2(1.0, 0.6))
		c.draw_circle(Vector2.ZERO, 4.5 * flare, Kit.INK)
	c.draw_set_transform(head_at, roll + turn, Vector2.ONE)
	c.draw_arc(Vector2(0, 36), 7, 0.2, PI - 0.2, 8, Kit.INK, 5)    # the nose ring
	c.draw_arc(Vector2(0, 36), 7, 0.2, PI - 0.2, 8, BRASS, 2.5)
	# eyes: calm and sleepy, or red and wide; they look up at a rider who slides
	var red: float = clampf(maxf((fc - 0.45) * 2.0, float(b.mad) / 30.0), 0.0, 1.0)
	for sd in [-1.0, 1.0]:
		var e := Vector2(sd * 18, -8)
		c.draw_circle(e, 7.5, Kit.INK)
		c.draw_circle(e, 6, Color.WHITE.lerp(Color("ff6b4a"), red * 0.7))
		var look: Vector2 = Vector2(neck * 2.5 + float(r.bal) * 2.0 * b.look, -3.0 * b.look)
		c.draw_circle(e + look, 3, Kit.INK)
		var lid := 1.0 - red - absf(neck) * 0.6
		if lid > 0.2 and b.look < 0.5:   # heavy lids when calm
			c.draw_arc(e, 6.5, PI + 0.2, TAU - 0.2, 8, HIDE.darkened(0.2), 6.0 * lid)
		c.draw_line(e + Vector2(-sd * 2, -9), e + Vector2(sd * 9, -7 - 5 * red), Kit.INK, 4)
	# the forelock: curls that follow late
	for k in 3:
		var at := Vector2(-8 + k * 8, -30)
		var sway: float = -float(b.vneck) * 30.0 + sin(s.t * 0.2 + k) * 1.5
		Kit.limb(c, at, at + Vector2(sway + (k - 1) * 3, -10), 5, 3, HIDE_LIT, 2.0)
	c.draw_set_transform(Vector2.ZERO)
	# steam: the warning comes out of the nose toward the side of the turn
	var nose: Vector2 = head_at + Vector2(0, 30).rotated(roll + turn)
	if b.warn > 0 or b.stop > 0 or b.mad > 0:
		var age: int = int(b.wlen) - int(b.warn) if b.warn > 0 else 30
		var d: float = float(b.dir) if b.warn > 0 or b.stop > 0 else 0.0
		for k in 4:
			var u := fposmod(age * 0.05 + k * 0.25, 1.0)
			var at := nose + Vector2(d * (10.0 + 50.0 * u) + (k - 1.5) * 6.0 * (1.0 - absf(d)), 6.0 + 14.0 * u - 18.0 * u * u)
			c.draw_circle(at, 4.0 + 9.0 * u, Color(1, 1, 1, 0.75 * (1.0 - u)))

# ---------------------------------------------------------------- riders (seen from the front)

## The parts of a seated rider, relative to the hip: chest, head, the grip hand and the free hand, knees and boots.
func _seated_rel(i: int) -> Dictionary:
	var r: Dictionary = s.r[i]
	var b: Dictionary = s.b[i]
	var roll: float = b.roll
	var outs := -1.0 if i == 0 else 1.0
	var p := {}
	p.chest = _dirv(float(r.back)) * 44.0
	p.head = p.chest + _dirv(float(r.nk)) * 30.0
	p.nk = r.nk
	var squeeze: float = 1.0 - 0.25 * absf(float(r.lean))
	p.knee_l = Vector2(-50 * squeeze, 24).rotated(roll)
	p.foot_l = Vector2(-60, 66).rotated(roll)
	p.knee_r = Vector2(50 * squeeze, 24).rotated(roll)
	p.foot_r = Vector2(60, 66).rotated(roll)
	var high: float = signf(float(r.bal))   # on the high side the leg lifts off the flank
	var key_k: String = "knee_l" if high > 0.0 else "knee_r"
	var key_f: String = "foot_l" if high > 0.0 else "foot_r"
	var lift: float = clampf(absf(float(r.bal)) - 0.3, 0.0, 0.7)
	p[key_k] = p[key_k] + Vector2(high * 14.0, -30.0) * lift
	p[key_f] = p[key_f] + Vector2(high * 34.0, -46.0) * lift
	p.grip = Vector2(-outs * 6.0, 14.0).rotated(roll)
	var down := Vector2(outs * 34.0, 10.0).rotated(roll)
	var wave: float = sin(s.t * 0.28) * 0.35
	var arm_a: float = float(r.arm) + outs * 0.45 + wave * float(r.up)
	var up: Vector2 = p.chest + Vector2(outs * 18, 0).rotated(float(r.back)) + _dirv(arm_a) * 62.0
	if r.sliding and r.up < 0.5:   # a hand on the hip: perfectly dignified
		down = (p.chest as Vector2) * 0.35 + Vector2(outs * 26.0, 0).rotated(float(r.back))
	elif s.phase == "ride" and r.jolt > 0 and r.up < 0.5:   # the free hand flails out when jolted
		down += Vector2(outs * 16.0, -30.0) * Kit.swell(float(r.jolt) / 26.0)
	p.loose = down.lerp(up, Kit.ease_io(float(r.up)))
	p.hat_in_hand = r.up > 0.5
	return p

func _seated(c: CanvasItem, i: int) -> void:
	var r: Dictionary = s.r[i]
	var face := "focus"
	if r.grin > 0 or (s.phase != "ride" and i == s.winner):
		face = "grin"
	if r.jolt > 0 and r.grin == 0:
		face = "jolt"
	if r.sliding:
		face = "proud"
	_rider(c, i, _seat(i), _seated_rel(i), 0.0, face, r.flash > 0)

func _standing(c: CanvasItem, i: int) -> void:
	var r: Dictionary = s.r[i]
	var b: Dictionary = s.b[i]
	var seated := _seated_rel(i)
	var k: float = Kit.ease_io(float(r.stand))
	var hop: float = absf(sin(s.pt * 0.13)) * 8.0 * k
	var roll: float = b.roll
	var outs := -1.0 if i == 0 else 1.0
	var p := {}
	var hip_up := Vector2(0, -50 - hop).rotated(roll) * k
	p.chest = (seated.chest as Vector2).lerp(Vector2(0, -44), k)
	p.head = (seated.head as Vector2).lerp(Vector2(sin(s.pt * 0.1) * 4.0, -75), k)
	p.nk = lerpf(float(seated.nk), 0.0, k)
	p.knee_l = (seated.knee_l as Vector2).lerp(Vector2(-16, 26 + hop * 0.5).rotated(roll) - hip_up, k)
	p.foot_l = (seated.foot_l as Vector2).lerp(Vector2(-18, 4).rotated(roll) - hip_up, k)
	p.knee_r = (seated.knee_r as Vector2).lerp(Vector2(16, 26 + hop * 0.5).rotated(roll) - hip_up, k)
	p.foot_r = (seated.foot_r as Vector2).lerp(Vector2(18, 4).rotated(roll) - hip_up, k)
	var wave: float = sin(s.pt * 0.3) * 10.0
	p.grip = (seated.grip as Vector2).lerp(Vector2(-outs * 34.0 + wave * 0.3, -104), k)
	p.loose = (seated.loose as Vector2).lerp(Vector2(outs * 36.0 + wave, -110), k)
	p.hat_in_hand = true
	_rider(c, i, _seat(i) + hip_up, p, 0.0, "grin", false)

func _flying(c: CanvasItem, i: int) -> void:
	var r: Dictionary = s.r[i]
	var u: float = float(r.ft) / LAND
	var from: Vector2 = Vector2(r.fx, r.fy)
	var to: Vector2 = Vector2(r.lie_x, FY + LIE_Y)
	var at := from.lerp(to, Kit.ease_io(u)) + Vector2(0, -60.0 * Kit.swell(u))
	var p := _seated_rel(i)
	p.chest = _dirv(float(r.tilt)) * 44.0
	p.head = p.chest + _dirv(float(r.tilt)) * 30.0
	p.nk = r.tilt
	var flail: float = sin(r.ft * 0.6) * 0.5
	p.loose = Vector2(r.side * 40.0, -70.0 + 20.0 * flail)
	p.grip = Vector2(-r.side * 30.0, -60.0 - 20.0 * flail)
	p.hat_in_hand = false
	var spin: float = (r.side * 1.57 - float(r.tilt)) * Kit.ease_io(u)
	var ground: float = lerpf(r.fy + SEAT + PIVOT, FY + LIE_Y, u)
	Kit.shadow(c, Vector2(at.x, ground), 110, ground - at.y)
	_rider(c, i, at, p, spin, "fly", r.flash > 0, true)

func _lie_rel(i: int) -> Dictionary:
	var r: Dictionary = s.r[i]
	var sd: float = r.side
	var kick: float = sin(s.t * 0.4 + i) * 10.0 * (1.0 if s.phase != "mount" else 0.0)
	var p := {}
	p.chest = Vector2(sd * 38.0, -12)
	p.head = Vector2(sd * 62.0, -22)
	p.nk = sd * 1.2
	p.knee_l = Vector2(sd * 2.0, -44 + kick)
	p.foot_l = Vector2(sd * 12.0 + kick, -88)
	p.knee_r = Vector2(sd * 18.0, -38 - kick)
	p.foot_r = Vector2(sd * 30.0 - kick, -80)
	p.grip = Vector2(sd * 30.0, -46)
	p.loose = Vector2(sd * 58.0, 4)
	p.hat_in_hand = false
	return p

## The answer of the mattress: x = how high it throws the rider, y = how deep it sinks under him (below 0: it bulges).
func _bounce(i: int) -> Vector2:
	var r: Dictionary = s.r[i]
	var t: float = float(r.ft) - LAND
	if r.on or r.climb >= 0 or t < 0.0:
		return Vector2.ZERO
	if t < 10.0:
		return Vector2(0, Kit.swell(t / 10.0))
	if t < 30.0:
		var u := (t - 10.0) / 20.0
		return Vector2(48.0 * 4.0 * u * (1.0 - u), -0.3 * Kit.swell(u * 2.0))
	if t < 36.0:
		return Vector2(0, 0.5 * Kit.swell((t - 30.0) / 6.0))
	if t < 48.0:
		var u := (t - 36.0) / 12.0
		return Vector2(16.0 * 4.0 * u * (1.0 - u), -0.12 * Kit.swell(u * 2.0))
	if t < 53.0:
		return Vector2(0, 0.22 * Kit.swell((t - 48.0) / 5.0))
	return Vector2.ZERO

func _lying(c: CanvasItem, i: int) -> void:
	var r: Dictionary = s.r[i]
	var bounce := _bounce(i)
	var z := bounce.x
	var at: Vector2 = Vector2(r.lie_x, FY + LIE_Y + maxf(bounce.y, 0.0) * 16.0 - z)
	Kit.shadow(c, Vector2(r.lie_x + r.side * 30.0, FY + LIE_Y + 4), 130, z)
	var p := _lie_rel(i)
	if r.ft < LAND + 8:   # the legs swing up after the back lands
		var fly := _seated_rel(i)
		var k: float = Kit.span(r.ft, LAND, LAND + 8)
		for key in ["knee_l", "foot_l", "knee_r", "foot_r"]:
			var rotd: Vector2 = (fly[key] as Vector2).rotated(r.side * 1.57 - float(r.tilt))
			p[key] = rotd.lerp(p[key], k)
	_rider(c, i, at, p, 0.0, "dizzy", false)
	if r.ft > LAND + 20:
		for k in 3:
			var a: float = s.t * 0.09 + TAU * k / 3.0
			_star(c, at + (p.head as Vector2) + Vector2(cos(a) * 26, -22 + sin(a) * 7), 6.0 + 1.5 * sin(a))

func _star(c: CanvasItem, at: Vector2, rr: float) -> void:
	var pts := PackedVector2Array()
	for k in 10:
		var a := TAU * k / 10.0 - PI / 2
		pts.append(at + Vector2(cos(a), sin(a)) * (rr if k % 2 == 0 else rr * 0.45))
	Kit.shape(c, pts, Color("ffe36b"), 2.0)

func _climbing(c: CanvasItem, i: int) -> void:
	var r: Dictionary = s.r[i]
	var u: float = float(r.climb) / CLIMB
	var lie: Vector2 = Vector2(r.lie_x, FY + LIE_Y)
	var seat := _seat(i)
	var at := lie.lerp(seat, Kit.ease_io(u)) + Vector2(0, -80.0 * Kit.swell(u))
	var a := _lie_rel(i)
	var b := _seated_rel(i)
	var p := {}
	var k := Kit.ease_io(Kit.span(u, 0.1, 0.9))
	for key in ["chest", "head", "knee_l", "foot_l", "knee_r", "foot_r", "grip", "loose"]:
		p[key] = (a[key] as Vector2).lerp(b[key], k)
	p.nk = lerpf(float(a.nk), float(b.nk), k)
	p.hat_in_hand = false
	Kit.shadow(c, Vector2(at.x, FY + LIE_Y), 70, FY + LIE_Y - at.y)
	_rider(c, i, at, p, 0.0, "focus", false)

func _hat_loose(c: CanvasItem, i: int) -> void:
	var r: Dictionary = s.r[i]
	var hat: Dictionary = r.hat
	if hat.on:
		return
	var at: Vector2 = Vector2(hat.x, hat.y - hat.z)
	var ang: float = hat.a
	if r.climb >= 0:   # it follows him home, a little late
		var u: float = Kit.ease_io(Kit.span(r.climb, 6, CLIMB))
		var seat := _seat(i)
		at = at.lerp(seat + Vector2(0, -88), u) + Vector2(0, -50.0 * Kit.swell(u))
		ang = lerpf(ang, 0.0, u)
	Kit.shadow(c, Vector2(at.x, FY + LIE_Y + 4), 40, maxf(FY + LIE_Y - at.y, 0.0))
	_hat(c, at, ang, Hero.TRIM[i], 1.0)

func _hat(c: CanvasItem, at: Vector2, ang: float, band: Color, size: float) -> void:
	c.draw_set_transform(at, ang, Vector2(size, size))
	var brim := PackedVector2Array()
	for k in 16:
		var a := TAU * k / 16.0
		brim.append(Vector2(cos(a) * 28, sin(a) * 6))
	Kit.shape(c, brim, HAT, 3)
	var crown := PackedVector2Array([Vector2(-15, -2), Vector2(-13, -17), Vector2(13, -17), Vector2(15, -2)])
	Kit.shape(c, crown, HAT, 3)
	c.draw_line(Vector2(-14, -5), Vector2(14, -5), band, 4)
	c.draw_line(Vector2(-22, -2), Vector2(-6, -3), HAT.lightened(0.3), 2)
	c.draw_set_transform(Vector2.ZERO)

## One rider: `at` is the hip on screen, `p` the parts relative to it, turned by `spin`.
func _rider(c: CanvasItem, i: int, at: Vector2, p: Dictionary, spin: float, face: String, flash: bool, flying := false) -> void:
	var r: Dictionary = s.r[i]
	var tint: Color = Color(3, 3, 3) if flash else Color.WHITE
	var cloth: Color = Hero.CLOTH[i] * tint
	var trim: Color = Hero.TRIM[i]
	var pants: Color = PANTS * tint
	var skin: Color = SKIN * tint
	var outs := -1.0 if i == 0 else 1.0
	var q := {}
	for key in ["chest", "head", "knee_l", "foot_l", "knee_r", "foot_r", "grip", "loose"]:
		q[key] = at + (p[key] as Vector2).rotated(spin)
	var nk: float = float(p.nk) + spin
	var chest: Vector2 = q.chest
	var head: Vector2 = q.head
	var across: Vector2 = (chest - at).normalized().orthogonal()
	if across.x < 0.0:
		across = -across
	# legs: wide trousers gathered at the boot, boots with a little spur
	for side in [["knee_l", "foot_l", -1.0], ["knee_r", "foot_r", 1.0]]:
		var sd: float = side[2]
		var root: Vector2 = at + across * 12.0 * sd
		var knee: Vector2 = q[side[0]]
		var foot: Vector2 = q[side[1]]
		var along: Vector2 = (foot - knee).normalized()
		Kit.limb(c, root, knee, 14, 13, pants)
		Kit.limb(c, knee, foot.lerp(knee, 0.25), 13, 10, pants)
		Kit.limb(c, foot.lerp(knee, 0.3), foot, 9, 9, BOOT * tint)
		Kit.limb(c, foot, foot + along * 6.0 + along.orthogonal() * sd * -8.0, 8, 6, BOOT * tint)
		c.draw_line(foot - along * 3.0, foot - along * 3.0 + Vector2(sd * 10.0, -3), CHROME, 2)
	# grip arm (behind the chest)
	var shoulder_g: Vector2 = chest - across * outs * 18.0
	var grip: Vector2 = q.grip
	var elbow_g := Kit.joint(shoulder_g, grip, 30, 30, outs)
	Kit.limb(c, shoulder_g, elbow_g, 9, 8, cloth.darkened(0.15))
	Kit.limb(c, elbow_g, grip, 8, 7, skin.darkened(0.1))
	Kit.disc(c, grip, 8, skin.darkened(0.1), 2.5)
	# trunk: shirt, belt with a wide sash
	Kit.limb(c, at, chest, 18, 22, cloth)
	var belt := at + (chest - at) * 0.12
	c.draw_line(belt + across * 17.0, belt - across * 17.0, Kit.INK, 9)
	c.draw_line(belt + across * 16.0, belt - across * 16.0, BOOT * tint, 6)
	c.draw_circle(belt, 4, CHROME)
	# the scarf at the neck, its two ends fly late
	var neck_pt: Vector2 = chest.lerp(head, 0.3)
	var tail_dir: Vector2 = Vector2(-float(r.varm) * 60.0 - outs * 4.0 + (r.side * 10.0 if flying else 0.0), 14).normalized()
	for k in 2:
		var tip: Vector2 = neck_pt + tail_dir * (22.0 + 6.0 * k) + Vector2(sin(s.t * 0.25 + k) * 3.0, 0)
		Kit.shape(c, PackedVector2Array([neck_pt + Vector2(-4, 0), neck_pt + Vector2(4, 0), tip]), trim, 2.0)
	Kit.limb(c, chest, neck_pt, 8, 8, skin.darkened(0.1))
	c.draw_line(neck_pt - across * 10.0, neck_pt + across * 10.0, Kit.INK, 8)
	c.draw_line(neck_pt - across * 9.0, neck_pt + across * 9.0, trim, 5)
	# head and face
	Kit.disc(c, head, 17, skin)
	var x := Vector2(cos(nk), sin(nk))
	var y := Vector2(-sin(nk), cos(nk))
	_face(c, head, x, y, face)
	# hat with its chin strap
	if r.hat.on and not bool(p.hat_in_hand) and not flying:
		c.draw_line(head - x * 15.0 - y * 8.0, head + y * 16.0, Kit.INK, 2)
		c.draw_line(head + x * 15.0 - y * 8.0, head + y * 16.0, Kit.INK, 2)
		_hat(c, head - y * 12.0, nk, trim, 1.0)
	# free arm on top, holding the hat when raised
	var shoulder_f: Vector2 = chest + across * outs * 18.0
	var hand_f: Vector2 = q.loose
	var elbow_f := Kit.joint(shoulder_f, hand_f, 30, 30, -outs if hand_f.y < shoulder_f.y else outs)
	Kit.limb(c, shoulder_f, elbow_f, 9, 8, cloth.darkened(0.05))
	Kit.limb(c, elbow_f, hand_f, 8, 7, skin)
	if bool(p.hat_in_hand) and r.hat.on:
		_hat(c, hand_f + Vector2(0, -6), sin(s.t * 0.28) * 0.6 + outs * 0.3, trim, 0.95)
	Kit.disc(c, hand_f, 8, skin, 2.5)

func _face(c: CanvasItem, head: Vector2, x: Vector2, y: Vector2, face: String) -> void:
	var ea := head - x * 6.5 - y * 1.0
	var eb := head + x * 6.5 - y * 1.0
	var mouth := head + y * 9.0
	var base := atan2(x.y, x.x)
	match face:
		"proud":   # eyes shut with pleasure, chin up: he has no idea
			for e in [ea, eb]:
				c.draw_arc(e - y * 1.0, 3.5, base + 0.3, base + PI - 0.3, 6, Kit.INK, 2.5)
		"jolt", "fly":
			for e in [ea, eb]:
				c.draw_circle(e, 4.5, Kit.INK)
				c.draw_circle(e, 3.2, Color.WHITE)
				c.draw_circle(e, 1.5, Kit.INK)
		"dizzy":
			for e in [ea, eb]:
				c.draw_line(e - x * 3 - y * 3, e + x * 3 + y * 3, Kit.INK, 2.5)
				c.draw_line(e - x * 3 + y * 3, e + x * 3 - y * 3, Kit.INK, 2.5)
		"grin":
			for e in [ea, eb]:
				c.draw_arc(e + y * 2.0, 3.5, base + PI + 0.2, base + TAU - 0.2, 6, Kit.INK, 3)
		_:
			for e in [ea, eb]:
				c.draw_circle(e, 2.6, Kit.INK)
			c.draw_line(ea - x * 4 - y * 5, ea + x * 3 - y * 3.5, Kit.INK, 2.5)
			c.draw_line(eb + x * 4 - y * 5, eb - x * 3 - y * 3.5, Kit.INK, 2.5)
	# the big moustache
	var stache := PackedVector2Array([head + y * 4.0, head - x * 7 + y * 4.0, head - x * 13 + y * 8.0, head - x * 6 + y * 7.0, head + y * 6.0, head + x * 6 + y * 7.0, head + x * 13 + y * 8.0, head + x * 7 + y * 4.0])
	c.draw_colored_polygon(stache, BOOT)
	match face:
		"proud":
			c.draw_arc(mouth, 5, base + 0.4, base + PI - 0.4, 6, Kit.INK, 2.5)
		"jolt", "fly":
			c.draw_circle(mouth + y * 2.0, 4.5, Kit.INK)
			c.draw_circle(mouth + y * 2.0, 3.0, Color("8c2438"))
		"grin":
			c.draw_line(mouth - x * 7, mouth + x * 7, Kit.INK, 6)
			c.draw_line(mouth - x * 6, mouth + x * 6, Color.WHITE, 3)
		"dizzy":
			c.draw_arc(mouth + y * 2.0, 4, base + PI + 0.5, base + TAU - 0.5, 6, Kit.INK, 2.5)
		_:
			c.draw_line(mouth - x * 4, mouth + x * 4, Kit.INK, 2.5)

func _confetti(c: CanvasItem) -> void:
	if s.champ < 0:
		return
	var col: Color = Hero.CLOTH[s.champ]
	var cx: float = BX[s.champ]
	for k in 30:
		var u: float = fposmod(s.pt * 0.012 + Kit.noise(k), 1.0)
		var at := Vector2(cx + (Kit.noise(k + 50) - 0.5) * 360.0 + sin(u * 9.0 + k) * 16.0, 60.0 + 380.0 * u)
		var bit := col.lightened(0.3) if k % 3 == 0 else Color("ffe36b") if k % 3 == 1 else Color.WHITE
		var spin: float = s.pt * 0.2 + k
		c.draw_line(at + Vector2(cos(spin), sin(spin)) * 5.0, at - Vector2(cos(spin), sin(spin)) * 5.0, bit, 4)
	if s.pt < 60:
		Kit.burst(c, _seat(s.champ) + Vector2(0, -150), s.pt % 30, 60, col, 3)

func make_sounds() -> Dictionary:
	return {
		"bell": Synth.mix([Synth.tone(1320, 1316, 0.6, 0.25), Synth.tone(2640, 2630, 0.3, 0.12), Synth.after(Synth.hiss(0.01, 0.1, 0.1), Synth.tone(1320, 1316, 0.5, 0.2), 0.12)]),
		"chug": Synth.after(Synth.tone(70, 60, 0.12, 0.5, "square"), Synth.after(Synth.tone(70, 60, 0.1, 0.4, "square"), Synth.tone(80, 70, 0.2, 0.4, "square"), 0.16), 0.18),
		"creak": Synth.mix([Synth.tone(240, 330, 0.18, 0.12, "square", 0.03), Synth.hiss(0.15, 0.08, 0.2)]),
		"snort0": Synth.mix([Synth.hiss(0.25, 0.4, 0.15), Synth.tone(110, 70, 0.25, 0.3, "saw")]),
		"snort1": Synth.mix([Synth.hiss(0.25, 0.4, 0.2), Synth.tone(96, 60, 0.25, 0.3, "saw")]),
		"whip": Synth.mix([Synth.tone(150, 60, 0.2, 0.5), Synth.hiss(0.12, 0.35, 0.4)]),
		"hup": Synth.after(Synth.tone(520, 700, 0.07, 0.25, "triangle"), Synth.tone(780, 980, 0.12, 0.25, "triangle"), 0.06),
		"oof": Synth.mix([Synth.tone(260, 140, 0.2, 0.3, "triangle"), Synth.hiss(0.08, 0.2, 0.3)]),
		"zap": Synth.mix([Synth.tone(900, 300, 0.15, 0.18, "square"), Synth.hiss(0.1, 0.2, 0.05)]),
		"slide": Synth.tone(1400, 500, 1.1, 0.16, "sine", 0.05),
		"throw": Synth.mix([Synth.tone(500, 900, 0.25, 0.2, "triangle"), Synth.hiss(0.2, 0.2, 0.6)]),
		"boing": Synth.mix([Synth.tone(90, 220, 0.35, 0.5, "sine"), Synth.after(Synth.hiss(0.01, 0.1, 0.1), Synth.tone(180, 120, 0.3, 0.3), 0.2)]),
		"pff": Synth.hiss(0.5, 0.3, 0.85),
		"flap": Synth.hiss(0.1, 0.18, 0.5),
		"hat": Synth.tone(660, 880, 0.08, 0.15, "triangle"),
		"hop": Synth.tone(200, 420, 0.15, 0.2, "triangle"),
		"seat": Synth.tone(160, 110, 0.12, 0.3),
		"cheer": Synth.mix([Synth.hiss(1.4, 0.22, 0.6), Synth.tone(392, 392, 0.25, 0.18, "square"), Synth.after(Synth.tone(523, 523, 0.25, 0.18, "square"), Synth.tone(784, 784, 0.6, 0.2, "square"), 0.2)]),
	}
