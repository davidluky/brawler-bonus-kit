extends "res://kit/piece.gd"
## TUG OF WAR over a tub of okra stew. A party game for two, best of three pulls.
## Any of punch, kick, jump on the drum beat: a heave, the rope gives ground. Off the beat: the feet slide toward the tub.
## Guard, pressed early and held through the beat: the rope goes slack, and whoever heaves on that beat sits down hard.
## The sign of the slack: the body tips forward, arms out, and the rope sags at least 14 ticks before the beat.
## If nobody heaves into the slack, the trickster stumbles and loses ground. After a trick the arms need three beats of rest.
##
## Storyboard
##  0.0 s  two fighters lean on a rope, the tub steams between them, a pot floats in it. The drummer lifts the mallet.
##  0.8 s  first pull, ten beats of 48 ticks. The ring closes on the drum skin; ring closed = heave.
##         Each heave jolts the rope toward the puller: the red ribbon over the white mark on the crate swings and settles.
##  9 s    last beat: both mallets go up. The winner heaves, the loser is plucked off the floor, turns over and dives
##         into the winner's half of the tub (clear of the drum). 5 ticks of stillness, a crown of stew, bubbles,
##         then up he comes with the pot on his head. CLONK. His end of the rope hangs over the rim into the stew.
##  12 s   second pull, nine beats of 40. If one side has both pulls, it ends here (about 21 s).
##  20 s   third pull, ten beats of 32. The last dive is twice as wet; winner jumps, loser salutes with the pot.
const BEAT := [48, 40, 32]
const BEATS := [10, 9, 10]
const READY := 50
const FALL := 150
const ENDING := 190
const DIVE := 12      # tick of the fall when the loser leaves the floor
const SPLASH := 44
const RISE := 64
const FLOOR := 436.0
const TUB := 480.0
const STEW := Color("8fa32f")
const OIL := Color("f0a02c")
const CLAY := Color("b5522f")
const ROPE := Color("d9b273")
const SHIFT := 140.0   # px the bodies and the ribbon move for the whole ground
const EDGE := 100.0    # no further: the front foot is on the rim of the tub
# points: hip chest head hand_a hand_b foot_a foot_b   (x toward the tub, y up)
const HOLD := [Vector2(-16, 72), Vector2(-34, 116), Vector2(-33, 146), Vector2(26, 106), Vector2(4, 104), Vector2(30, 7), Vector2(-20, 7)]
const HEAVE := [Vector2(-42, 54), Vector2(-78, 84), Vector2(-88, 111), Vector2(-14, 98), Vector2(-34, 96), Vector2(28, 7), Vector2(-8, 7)]
const LOOSE := [Vector2(-10, 80), Vector2(20, 119), Vector2(35, 145), Vector2(74, 92), Vector2(58, 88), Vector2(26, 7), Vector2(-28, 7)]
const SLIP := [Vector2(-12, 46), Vector2(-42, 82), Vector2(-40, 112), Vector2(22, 104), Vector2(2, 100), Vector2(66, 8), Vector2(34, 7)]
const SEAT := [Vector2(-62, 17), Vector2(-94, 50), Vector2(-100, 80), Vector2(-36, 88), Vector2(-62, 100), Vector2(8, 34), Vector2(-4, 12)]
const FLY := [Vector2(0, 86), Vector2(10, 130), Vector2(16, 160), Vector2(62, 172), Vector2(-40, 160), Vector2(26, 34), Vector2(-46, 26)]
const SOAKED := [Vector2(0, 86), Vector2(0, 132), Vector2(3, 161), Vector2(38, 96), Vector2(-36, 98), Vector2(14, 7), Vector2(-14, 7)]
const SALUTE := [Vector2(0, 86), Vector2(0, 132), Vector2(3, 161), Vector2(27, 186), Vector2(-36, 92), Vector2(14, 7), Vector2(-14, 7)]
const LAUGH := [Vector2(-8, 80), Vector2(14, 114), Vector2(30, 132), Vector2(26, 58), Vector2(8, 54), Vector2(24, 7), Vector2(-24, 7)]   # bent over, hands on the knees
const CHEER := [Vector2(-2, 90), Vector2(0, 138), Vector2(4, 168), Vector2(36, 200), Vector2(-34, 198), Vector2(18, 7), Vector2(-20, 7)]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Tug of war", "city": "salvador", "seconds": 28, "players": 4}

func start() -> void:
	s.ph = "ready"
	s.pt = 0
	s.round = 0
	s.g = 0.0          # ground: -1 the left side has it all, 1 the right side
	s.vis = 0.0        # where the rope really is: follows g with weight
	s.vv = 0.0
	s.tail = 0.0       # the ribbon arrives later
	s.sag = 0.0
	s.tight = 0.0
	s.wins = [0, 0]
	s.rival = 0
	s.loser = -1
	s.spot = TUB
	s.keen = -1        # who heaved well last in this pull: decides a dead heat (-1: nobody heaved)
	s.hold = 0
	s.shake = 0
	s.wave = 0.0
	s.skin = 0.0
	s.drops = []
	s.pops = []
	s.mood = rand_int(0, 9999)
	s.men = []
	for i in 2:
		s.men.append({"slot": i, "who": i, "back": 0, "x": 250.0 + 460.0 * i, "y": FLOOR, "z": 0.0, "rot": 0.0, "st": "hold", "t": 0, "done": 0,
			"slack": 0, "rest": 0, "last": 0, "pot": false, "wet": 0, "p": HOLD.duplicate(), "v": [Vector2.ZERO, Vector2.ZERO,
			Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]})

	s.luck = 0
	s.drum = -1            # three friends: who strikes the drum in this pull
	s.early = []           # three friends: how many ticks each beat comes late (or early, below zero)
	s.flags = []           # three friends: who won each pull
	s.swap = {}            # and who changes places now
	s.best = []
	if s.players > 2:
		s.luck = rand_int(0, 9999)
		if s.players == 3:
			s.wins = [0, 0, 0]
			s.men[0].who = _trio(0)
			s.men[1].who = _trio(1)
			s.drum = _trio(2)
			_quiet()
		else:
			for i in 4:            # men: front left, front right, back left, back right
				if i > 1:
					s.men.append(s.men[i - 2].duplicate(true))
					s.men[i].back = 1
				s.men[i].who = (i + int(s.luck)) % 4

func _trio(n: int) -> int:
	return (n + int(s.luck)) % 3 if int(s.luck / 3) % 2 == 0 else (2 * 3 - n + int(s.luck)) % 3

func _quiet() -> void:
	s.early = []
	for k in 14:
		s.early.append(0)

func _home(m: Dictionary) -> float:
	return 250.0 + 460.0 * m.slot + (98.0 * m.back if m.slot == 1 else -98.0 * m.back)

## The tick of beat k: with three the drummer moves it.
func _beat(k: int) -> int:
	return int(BEAT[s.round]) * k + (int(s.early[k]) if s.players == 3 and k < s.early.size() else 0)

func _on(side: int) -> Array:
	return s.men.filter(func(m): return m.slot == side)

func finished() -> bool:
	return s.ph == "end" and s.pt >= ENDING

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 34)
	s.shake = maxi(s.shake - 1, 0)
	if s.hold > 0:
		s.hold -= 1
		return
	s.pt += 1
	s.skin *= 0.86
	s.wave *= 0.965
	var play_now := []
	for i in maxi(s.players, 2):
		play_now.append(inputs[i] if i < s.players else _brain(i, 17.0))
	if s.ph == "ready":
		if s.pt == 14 or s.pt == 34:
			play("click")
		for m in s.men:
			m.last = play_now[m.who]
		if s.pt >= READY:
			_phase("pull")
	elif s.ph == "pull":
		_pull(play_now)
	elif s.ph == "laugh" or s.loser < 0:
		_laugh()
	else:
		_dive()
	_rope()
	for m in s.men:
		_move(m)
	for d in s.drops:
		d.t += 1
		d.x += d.vx
		d.z += d.vz
		d.vz -= 0.5
		if d.z < 0.0:
			d.z = 0.0
			d.vx = 0.0
			d.vz = 0.0
	s.drops = s.drops.filter(func(d): return d.t < 80)

func _phase(name: String) -> void:
	s.ph = name
	s.pt = 0

func _state(m: Dictionary, name: String) -> void:
	m.st = name
	m.t = 0

func _points(i: int, n: int) -> void:
	if s.players == 4:             # partners share their points
		for m in s.men:
			if m.slot == s.men[_man_of(i)].slot:
				s.score[m.who] += n
	elif i < s.players:
		s.score[i] += n
	else:
		s.rival += n

func _man_of(p: int) -> int:
	for i in s.men.size():
		if s.men[i].who == p:
			return i
	return -1

func _pop(x: float, y: float, size: float) -> void:
	s.pops.append({"x": x, "y": y, "t": 0, "size": size})

# ---------------------------------------------------------------- the pull

func _pull(buttons: Array) -> void:
	var beat: int = BEAT[s.round]
	var k := int(round(float(s.pt) / beat))
	var off: int = s.pt - _beat(k)
	if s.players == 3:
		_drum(buttons[s.drum], beat)
	var last: bool = k == BEATS[s.round]
	if off == 0 and k > 0:
		play("boom" if not last else "bigboom")
		s.skin = 1.0
	elif s.pt % beat == beat / 2:
		play("click")
	var part := 1.0 if s.players < 4 else 0.5      # with four the pull of one end is the average of its two friends
	for n in s.men.size():
		var i: int = n if s.players < 3 else (n + int(s.pt)) % s.men.size()
		var m: Dictionary = s.men[i]
		var way := -1.0 if m.slot == 0 else 1.0
		var other: Dictionary = s.men[1 - int(m.slot)]
		if s.players == 4 and other.slack != k:
			other = s.men[3 - int(m.slot)]
		var b: int = buttons[m.who]
		var pressed: int = b & ~int(m.last)
		m.last = b
		if m.st == "seat":
			continue
		# the slack rope: taken early, held through the beat
		if pressed & Kit.GUARD and m.slack == 0 and m.rest == 0 and m.done != k + int(off > 0) and (off <= -14 or off > 7) and not (last and off > 7):
			m.slack = k + int(off > 0)
			_state(m, "loose")
			play("creak")
		if m.slack > 0:
			if off == 8 and k == m.slack:      # nobody fell for it
				m.slack = 0
				m.rest = 3
				s.g -= way * 0.13 * part
				_state(m, "slip")
				play("skid")
			elif not b & Kit.GUARD and off < 0 and k == m.slack:   # let go too soon: a wobble, no trick
				m.slack = 0
				m.rest = 2
				_state(m, "hold")
			continue
		if off == 8 and m.rest > 0:
			m.rest -= 1
		if pressed & (Kit.PUNCH | Kit.KICK | Kit.JUMP) == 0:
			continue
		if absi(off) <= 7 and k > 0:
			if m.done == k:
				continue
			m.done = k
			if other.slack == k:
				_trick(m, other, way)
				continue
			var exact := absi(off) <= 3
			var gain := (0.115 if exact else 0.075) * (1.8 if last else 1.0)
			s.g += way * gain * part
			s.keen = m.slot
			_points(m.who, 20 if exact else 10)
			_state(m, "heave")
			s.vv += way * (0.07 if exact else 0.045) * part
			play("heave" if m.slot == 0 else "heave2")
			if exact:
				play("snap")
				_pop(m.x + way * 14.0, FLOOR - 100.0, 24.0)
			_dust(m.x - way * 28.0, way, 3)
		elif not (m.st == "slip" and m.t < 10):
			s.g -= way * 0.06 * part
			s.vv -= way * 0.035 * part
			if s.players == 3 and s.early[clampi(k, 0, 13)] != 0:      # fooled by the drum: that is worth something to the drummer
				_points(s.drum, 20)
			_state(m, "slip")
			play("skid")
			_dust(m.x - way * 50.0, -way, 5)
	s.g = clampf(s.g, -0.95, 0.95)
	if last and off >= 10:
		if absf(s.g) < 0.015 and s.keen < 0 and (s.round < 2 or s.players == 3 or s.wins[0] == s.wins[1]):   # nobody pulled: nobody wins, both laugh
			_phase("end" if s.round == 2 else "laugh")
			if s.round == 2:
				_find_best()
			return
		if absf(s.g) < 0.015:
			s.loser = 1 - s.keen if s.keen >= 0 else (0 if s.wins[0] < s.wins[1] else 1)
		else:
			s.loser = 1 if s.g < 0.0 else 0
		var w: int = 1 - s.loser
		if s.players == 3:
			s.wins[s.men[w].who] += 1
			s.flags.append(s.men[w].who)
		else:
			s.wins[w] += 1
		_points(s.men[w].who, 1000)
		for m in s.men:
			_state(m, "heave" if m.slot == w else "slip")
		play("heave" if w == 0 else "heave2")
		play("snap")
		_phase("end" if s.players != 3 and s.wins[w] == 2 or s.round == 2 else "fall")
		if s.ph == "end":
			_find_best()

func _find_best() -> void:
	for i in s.players if s.players > 2 else 0:
		if s.score[i] == s.score.max():
			s.best.append(i)

## Three friends: a punch of the drummer brings the next beat forward, any other button holds it back. Never two beats in a row,
## and only in the first half of the wait, so the ring that closes shows it in time.
func _drum(b: int, beat: int) -> void:
	var press: int = b & ~int(s.get("drum_last", 0))
	s.drum_last = b
	var next := int(s.pt / beat) + 1
	if press & (Kit.PUNCH | Kit.KICK | Kit.JUMP | Kit.GUARD) == 0 or s.pt % beat > beat / 2 or s.pt < 6 or next > BEATS[s.round]:
		return
	if s.early[next] == 0 and s.early[next - 1] == 0:
		s.early[next] = -beat / 6 if press & Kit.PUNCH else beat / 6
		play("click")

## Three friends: who goes to the drum and who comes to the rope, in 28 ticks.
func _change(t: int) -> void:
	if s.players != 3 or t < 0:
		return
	if t == 0:
		var side: int = s.round           # after the first pull the left end changes, after the second the right one
		var m: Dictionary = s.men[side]
		s.swap = {"side": side, "out": m.who, "in": s.drum, "x": m.x, "z": maxf(m.z, 0.0), "t": 0}
		play("whee")
	if s.swap.is_empty():
		return
	s.swap.t = t
	if t == 28:
		var m: Dictionary = s.men[s.swap.side]
		m.who = s.swap.in
		s.drum = s.swap.out
		m.pot = false
		m.wet = 0
		m.z = 0.0
		m.rot = 0.0
		_state(m, "hold")
		s.swap = {}
		play("thud")

## Nobody pulled in this pull: no winner, both laugh at it, then the next pull (or, after the third, the end).
func _laugh() -> void:
	if s.pt == 1:
		play("laugh")
		for m in s.men:
			_state(m, "laugh")
	if s.ph != "end":
		_change(s.pt - 81)
	if s.ph == "end" or s.pt < 110:
		return
	if s.players == 3:
		_quiet()
	s.round += 1
	s.g = 0.0
	s.keen = -1
	for m in s.men:
		m.slack = 0
		m.rest = 0
		m.done = 0
		_state(m, "hold")
	_phase("ready")

func _trick(m: Dictionary, sly: Dictionary, way: float) -> void:
	s.g -= way * 0.2 * (1.0 if s.players < 4 else 0.6)
	_points(sly.who, 60)
	sly.slack = 0
	sly.rest = 3
	_state(sly, "hold")
	_state(m, "seat")
	m.slack = 0
	play("boing")

func _dust(x: float, way: float, n: int) -> void:
	for i in n:
		s.drops.append({"x": x + rand_float(-8, 8), "y": FLOOR + rand_float(-3, 8), "z": 2.0, "vx": way * rand_float(0.3, 2.2),
			"vz": rand_float(1.0, 3.2), "t": 48, "k": 0, "r": rand_float(5, 11)})

func _crown(n: int, power: float) -> void:
	for i in n:
		var a := rand_float(-1.0, 1.0)
		s.drops.append({"x": lerpf(TUB, s.spot, 0.6) + a * 64.0, "y": FLOOR + rand_float(-14, 34), "z": 48.0, "vx": a * rand_float(2.0, 5.5) * power,
			"vz": rand_float(5, 11) * power, "t": rand_int(0, 20), "k": 2 if i % 6 == 0 else 1, "r": rand_float(4, 11)})

# ---------------------------------------------------------------- the dive

func _dive() -> void:
	var t: int = s.pt
	var closing: bool = s.ph == "end"
	for m in _on(s.loser):               # with four both friends of the end fly, one after the other
		_fall_of(m, t - 9 * int(m.back), closing)
	if closing:
		if t == RISE + 34:
			for m in s.men:
				if m.slot == s.loser:
					_state(m, "salute")
				elif s.players > 2 and not m.who in s.best:      # won this pull, but not the day
					m.z = 0.0
					_state(m, "laugh")
			play("cheer")
		if t % 24 == 0 and t > RISE and t < ENDING - 40:
			play("boom")
			s.skin = 1.0
			_crown(5, 0.8)
		return
	if s.players == 3:
		_change(t - 112)
	if t >= 112:    # out he hops, back to his end of the rope
		for m in _on(s.loser):
			_climb(m, t - 6 * int(m.back))
	if t >= FALL:
		s.round += 1
		s.loser = -1
		s.keen = -1
		s.g = 0.0
		for one in s.men:
			one.slack = 0
			one.rest = 0
			one.done = 0
			one.wet = mini(one.wet, 240)
		if s.players == 3:
			_quiet()
		_phase("ready")

## The flight into the tub, one man.
func _fall_of(m: Dictionary, t: int, closing: bool) -> void:
	if m.back == 0 and t == 1:
		s.spot = TUB + (66.0 if m.slot == 0 else -66.0)
	var spot: float = s.spot - (s.spot - TUB) * 1.15 * m.back
	if t == DIVE:
		_state(m, "fly")
		play("whee")
	if t > DIVE and t <= SPLASH:
		var u := Kit.span(t, DIVE, SPLASH)
		m.x = lerpf(m.x, spot, 0.02 + u * u)
		m.z = 150.0 * 4.0 * u * (1.0 - u) * (1.0 - 0.3 * u) - 60.0 * u
		m.rot = u * 2.9
	if t == SPLASH:
		m.x = spot
		m.rot = 0.0
		m.z = -190.0
		_state(m, "under")
		play("splash")
		s.hold = 5
		s.shake = 16 if closing else 10
		s.wave = 1.0
		_crown(46 if closing else 28, 1.35 if closing else 1.0)
		for w in _on(1 - int(s.loser)):
			_state(w, "cheer")
	if t == RISE:
		_state(m, "soaked")
		m.pot = true
		m.wet = 400
	if t > RISE and t <= RISE + 18:
		m.z = lerpf(-190.0, -34.0, Kit.overshoot(Kit.span(t, RISE, RISE + 16)))
	if t == RISE + 11:
		play("clonk")
		_crown(8, 0.6)

func _climb(m: Dictionary, t: int) -> void:
	if t < 112 or not s.swap.is_empty() and s.swap.side == m.slot:
		return
	var home := _home(m)
	var spot: float = s.spot - (s.spot - TUB) * 1.15 * m.back
	var u := Kit.span(t, 112, 140)
	if t == 112:
		_state(m, "fly")
		play("whee")
	m.x = lerpf(spot, home, u)
	m.z = lerpf(-34.0, 0.0, u) + 190.0 * u * (1.0 - u) * 2.0
	if t == 140:
		m.z = 0.0
		_state(m, "hold")
		m.pot = false
		play("thud")
		_dust(home, 1.0, 4)
		_crown(3, 0.4)
	if t >= 126:
		s.g = 0.0
		for w in _on(1 - int(s.loser)):
			if w.st == "cheer":
				_state(w, "hold")

func _shift() -> float:
	if s.players == 4:           # two on each end: less room behind them
		return clampf(s.vis * SHIFT * 0.8, -70.0, 70.0)
	return clampf(s.vis * SHIFT, -EDGE, EDGE)

func _rope() -> void:
	s.vv = (s.vv + (s.g - s.vis) * 0.10) * 0.72
	s.vis += s.vv
	s.tail = lerpf(s.tail, s.vv * 900.0, 0.12)
	var loose: bool = s.men.any(func(q): return q.st in ["loose", "seat"]) or s.ph != "pull" and s.ph != "ready"
	s.sag = lerpf(s.sag, 1.0 if loose else 0.0, 0.16)
	s.tight = lerpf(s.tight, 1.0 if s.men.any(func(q): return q.st == "heave") else 0.25, 0.2)

func _move(m: Dictionary) -> void:
	m.t += 1
	m.wet = maxi(m.wet - 1, 0)
	var away: bool = m.st in ["fly", "under", "soaked", "salute"]
	if not away:
		m.x = _home(m) + _shift()
	var goal: Array = HOLD
	match m.st:
		"heave":
			goal = HEAVE
			if m.t > 15:
				_state(m, "hold")
		"loose":
			goal = LOOSE
		"slip":
			goal = SLIP
			if m.t > 20 and s.ph == "pull":
				_state(m, "hold")
		"seat":
			goal = SEAT
			if m.t == 9:
				play("thud")
				s.hold = 3
				s.shake = 7
				_dust(m.x + (-62.0 if m.slot == 0 else 62.0), -1.0 if m.slot == 0 else 1.0, 6)
			if m.t > int(BEAT[s.round]) + 10:
				_state(m, "hold")
		"fly", "under":
			goal = FLY
		"soaked":
			goal = SOAKED
		"salute":
			goal = SALUTE
		"cheer":
			goal = CHEER
			m.z = 34.0 * absf(sin(m.t * 0.125))
		"laugh":
			goal = LAUGH
			m.z = 5.0 * absf(sin(m.t * 0.42))
	if m.st == "hold" and s.ph != "fall":
		m.z = 0.0
	if s.ph == "end" and m.st in ["slip", "hold"] and s.pt < DIVE:
		goal = SLIP
	var stiff := 0.24 if m.st in ["heave", "slip", "seat"] else 0.13
	for i in 7:
		var late := 1.0 if i != 2 else 0.75      # the head comes after
		var v: Vector2 = m.v[i]
		var p: Vector2 = m.p[i]
		v = (v + (goal[i] - p) * stiff * late) * 0.66
		m.v[i] = v
		m.p[i] = p + v

# ---------------------------------------------------------------- the simple player: `loose_hand` is how far from the beat he may land

func _brain(p: int, loose_hand: float) -> int:
	if s.ph != "pull":
		return 0
	var beat: int = BEAT[s.round]
	var k := int(round(float(s.pt) / beat))
	var off: int = s.pt - _beat(k)
	if p == s.drum:              # the drummer: every third beat or so he plays with them
		return (Kit.PUNCH if Kit.noise(s.mood + k * 7) < 0.5 else Kit.KICK) if s.pt % beat == 5 and Kit.noise(s.mood + k * 13 + s.round * 91) < 0.6 else 0
	var key: int = s.mood + k * 31 + s.round * 577 + p * 1213
	var n := Kit.noise(key)
	var trick := Kit.noise(key + 5000) < 0.17 and k > 1
	var m: Dictionary = s.men[p if s.players < 3 else _man_of(p)]
	if s.players == 3 and s.early[k] != 0 and Kit.noise(key + 40) < 0.3:       # did not see that the drum changed
		off = s.pt - k * beat
	if trick and (m.slack == k or m.slack == 0 and m.rest == 0 and m.done != k):
		return Kit.GUARD if off >= -16 else 0
	if _on(1 - int(m.slot)).any(func(q): return q.slack == k) and Kit.noise(key + 900) < 0.45:   # he saw it
		return 0
	return Kit.PUNCH if off == int(round((n - 0.5) * loose_hand)) and k > 0 else 0

func bot(p: int) -> int:
	return _brain(p, 15.0)

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var jolt: float = sin(s.t * 2.6) * s.shake * 0.5
	_flags(c)
	if s.players == 3 and not s.swap.is_empty():
		_drum_alone(c)
	else:
		_drummer(c)
	var inside := -1
	for m in s.men:
		if m.st in ["under", "soaked", "salute"]:
			inside = m.slot
	c.draw_set_transform(Vector2.ZERO)
	_tub_back(c, jolt)
	for m in s.men:
		if m.st in ["under", "soaked", "salute"] and (s.swap.is_empty() or s.swap.side != m.slot):
			_man(c, m)
	_tub_front(c, jolt)
	if inside < 0:
		_floating_pot(c)
	_rope_line(c)
	for n in s.men.size():
		var m: Dictionary = s.men[s.men.size() - 1 - n if s.players == 4 else n]
		if not m.st in ["under", "soaked", "salute"] and (s.swap.is_empty() or s.swap.side != m.slot):
			_man(c, m)
	if s.players > 2:
		_signs(c)
	for d in s.drops:
		_drop(c, d)
	for p in s.pops:
		Kit.burst(c, Vector2(p.x, p.y), p.t, p.size, Color("ffe36b"), int(p.x))

func _flags(c: CanvasItem) -> void:    # one little flag on the ground for each pull won
	for k in s.flags.size():          # three friends: the flags of the pulls, in the colours of who won them
		_flag(c, 60.0 + k * 40.0, 1.0, k, s.flags[k])
	for i in 2 if s.players != 3 else 0:
		for k in s.wins[i]:
			var x: float = 60.0 + k * 40.0 if i == 0 else 900.0 - k * 40.0
			var way := 1.0 if i == 0 else -1.0
			_flag(c, x, way, k, i if s.players < 4 else int(s.men[i].who))

func _flag(c: CanvasItem, x: float, way: float, k: int, who: int) -> void:
	var wind := sin(s.t * 0.12 + k) * 4.0
	Kit.shadow(c, Vector2(x, 402), 26)
	Kit.limb(c, Vector2(x, 402), Vector2(x, 318), 3, 2.5, Color("a9713c"), 2.0)
	Kit.shape(c, PackedVector2Array([Vector2(x, 318), Vector2(x + 34 * way, 326 + wind), Vector2(x + 26 * way, 334 + wind),
		Vector2(x + 34 * way, 345 + wind), Vector2(x, 346)]), Hero.CLOTH[who])

## Three and four: an arrow in his colour over each head at the start (with three before every pull), and at the end over the best.
func _signs(c: CanvasItem) -> void:
	if not s.swap.is_empty():         # the two who change places, in the air
		var u := Kit.span(s.swap.t, 0, 28)
		var home: float = 250.0 + 460.0 * s.swap.side
		for k in 2:
			var from := Vector2(480, 344) if k == 0 else Vector2(s.swap.x, FLOOR - s.swap.z)
			var to := Vector2(home, FLOOR) if k == 0 else Vector2(480, 344)
			var at := from.lerp(to, u)
			var side: int = s.swap.side if k == 0 else 1 - int(s.swap.side)
			_man(c, {"slot": 1 - side if k == 0 else side, "who": s.swap.in if k == 0 else s.swap.out, "back": 0, "x": at.x, "y": at.y, "z": 90.0 * sin(u * PI), "rot": 0.0,
				"st": "fly", "t": s.swap.t, "pot": false, "wet": 0, "p": FLY, "v": [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]})
		return
	var start: bool = s.ph == "ready" and (s.players == 3 or s.round == 0) or s.ph == "pull" and s.pt < 60 and (s.players == 3 or s.round == 0)
	var over: bool = s.ph == "end" and s.pt > RISE + 34
	if not start and not over:
		return
	for p in s.players:
		if over and not p in s.best:
			continue
		var tip := Vector2(480, 128)
		var i := _man_of(p)
		if i >= 0:
			var m: Dictionary = s.men[i]
			tip = Vector2(m.x + (m.p[2].x if m.slot == 0 else -m.p[2].x), m.y - m.z - m.p[2].y - (28.0 if not m.pot else 62.0))
		if over:
			tip.y -= 34.0
			Kit.burst(c, tip + Vector2(0, -8), (s.t + p * 9) % 26, 44.0, Hero.CLOTH[p], p)
		else:
			tip.y -= 6.0 * absf(sin(s.t * 0.12))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[p])

func _drum_alone(c: CanvasItem) -> void:
	_drummer(c, true)

func _drummer(c: CanvasItem, alone := false) -> void:
	var beat: int = BEAT[s.round]
	var f := 0.0
	var both := false
	if s.ph == "pull":
		f = float(s.pt % beat) / beat
		if s.players == 3:            # the beats are not all as long: the ring and the mallet follow the real one
			var k := int(s.pt / beat)
			if s.pt < _beat(k):
				k -= 1
			elif s.pt >= _beat(k + 1):
				k += 1
			f = clampf(float(s.pt - _beat(k)) / (_beat(k + 1) - _beat(k)), 0.0, 1.0)
		both = s.pt > beat * (BEATS[s.round] - 1)
	elif s.ph == "ready":
		f = 0.55 * Kit.span(s.pt, 0, READY)
	else:
		f = float(s.pt % 24) / 24.0
	var lift := Kit.ease_io(Kit.span(f, 0.08, 0.6)) * (1.0 - Kit.ease_in(Kit.span(f, 0.78, 1.0)))
	var other := lift if both or s.ph == "end" else 0.25 + 0.2 * Kit.swell(f)
	var dip: float = s.skin * 5.0
	var at := Vector2(480, 376)
	Kit.shadow(c, at, 120)
	# a crate to stand on, half hidden by the tub
	Kit.box(c, Rect2(438, 344, 84, 34), Color("9a6234"))
	c.draw_line(Vector2(438, 349), Vector2(522, 349), Color("c08a52"), 3)
	c.draw_line(Vector2(438, 361), Vector2(522, 361), Color("6d4021"), 3)
	for x in [446.0, 514.0]:     # the end boards and their nails
		c.draw_line(Vector2(x, 344), Vector2(x, 378), Color("6d4021"), 3)
		c.draw_circle(Vector2(x, 352), 1.8, Kit.INK)
		c.draw_circle(Vector2(x, 370), 1.8, Kit.INK)
	# the middle, painted in white clay on the crate: the ribbon starts here
	Kit.shape(c, PackedVector2Array([Vector2(470, 364), Vector2(490, 364), Vector2(480, 377)]), Color("fbe9cf"), 2.0)
	var skirt := Color("fdf3dc")
	var top := Color("f7f0e2")
	var skin := Color("8a5230")
	var wrap := Color("e8383f")
	var knot := Color("ffcf3f")
	var ball := Color("fdf3dc")
	if s.players == 3:          # one of the three strikes the drum
		top = Hero.CLOTH[s.drum]
		skirt = top.darkened(0.35)
		skin = Color("d9a074")
		wrap = top
		knot = Hero.TRIM[s.drum]
		ball = Hero.TRIM[s.drum]
	var jump := 0.0
	if s.ph == "end" and s.players == 3 and s.drum in s.best and s.pt > RISE + 34:
		jump = 20.0 * absf(sin(s.pt * 0.14))
		dip -= jump
		lift = 1.0
		other = 1.0
	if not alone:
		_drummer_body(c, dip, skirt, top, skin, wrap, knot)
	# the drum, face to us
	var d := Vector2(480, 272 + dip * 0.4)
	Kit.disc(c, d, 45, Color("2f63b8"))
	for i in 12:
		var a := TAU * i / 12.0
		c.draw_line(d + Vector2(cos(a), sin(a)) * 37, d + Vector2(cos(a), sin(a)) * 45, Color("ffe36b"), 4)
	var hit: float = s.skin
	c.draw_circle(d, 36, Kit.INK)
	c.draw_circle(d, 34, Color("f5e6c4").lerp(Color("fffbe0"), hit))
	c.draw_arc(d, 24 * (1.0 - 0.35 * hit), 0, TAU, 28, Color("d8b984"), 2 + 3 * hit)
	c.draw_circle(d, 9 + 8 * hit, Color("e8383f").lerp(Color("ffe36b"), hit))
	if s.ph == "pull":     # the ring closes on the skin: closed is now
		var hot := Color("ffe36b") if not both else Color("ff4d5e")
		var r := 36.0 + 62.0 * (1.0 - f)
		c.draw_arc(d, r, 0, TAU, 40, Color(Kit.INK, 0.6 * f), 9)
		c.draw_arc(d, r, 0, TAU, 40, Color(hot, 0.25 + 0.75 * f), 5)
	for i in 2 if not alone else 0:
		var side := -1.0 if i == 0 else 1.0
		var up := lift if i == 1 else other
		var hand := Vector2(480 + side * 42, 250).lerp(Vector2(480 + side * 58, 150), up)
		var tip := Vector2(480 + side * 9, 270).lerp(Vector2(480 + side * 34, 106), up)
		var root := Vector2(480 + side * 20, 218 + dip)
		var elbow := Kit.joint(root, hand, 36, 36, side)
		Kit.limb(c, root, elbow, 9, 7, skin)
		Kit.limb(c, elbow, hand, 7, 6, skin)
		Kit.limb(c, hand, tip, 3, 3, Color("d9a35c"), 2.0)
		Kit.disc(c, tip, 10, ball)

func _drummer_body(c: CanvasItem, dip: float, skirt: Color, top: Color, skin: Color, wrap: Color, knot: Color) -> void:
	Kit.shape(c, PackedVector2Array([Vector2(462, 262 + dip), Vector2(498, 262 + dip), Vector2(526, 344), Vector2(434, 344)]), skirt)
	Kit.limb(c, Vector2(480, 262 + dip), Vector2(480, 222 + dip), 17, 21, top)
	var head := Vector2(480, 182 + dip * 1.6)
	# head wrap with a knot whose ends come late
	Kit.disc(c, head, 17, skin)
	var sway := sin(s.t * 0.13) * 4.0
	Kit.shape(c, PackedVector2Array([head + Vector2(-20, -4), head + Vector2(-18, -20), head + Vector2(-6, -31), head + Vector2(12, -29), head + Vector2(20, -17), head + Vector2(20, -4), head + Vector2(0, -9)]), wrap)
	Kit.limb(c, head + Vector2(8, -29), head + Vector2(24 + sway, -39 + dip), 5, 3, knot, 2.0)
	c.draw_circle(head + Vector2(-6, 0), 2.4, Kit.INK)
	c.draw_circle(head + Vector2(6, 0), 2.4, Kit.INK)
	c.draw_arc(head + Vector2(0, 4), 7, 0.3, PI - 0.3, 8, Color.WHITE, 3)
	for i in 5:   # bead necklace
		c.draw_circle(Vector2(466 + i * 7, 212 + dip + 5 * sin(i * PI / 4.0)), 3, OIL)

func _oval(at: Vector2, rx: float, ry: float, from := 0.0, to := TAU, n := 28) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var a := lerpf(from, to, float(i) / (n if to - from > 6.0 else n - 1))
		out.append(at + Vector2(cos(a) * rx, sin(a) * ry))
	return out

func _tub_back(c: CanvasItem, jolt: float) -> void:
	c.draw_set_transform(Vector2(TUB, 474), 0.0, Vector2(1, 0.2))
	c.draw_circle(Vector2.ZERO, 128, Color(0.08, 0.03, 0.12, 0.42))
	c.draw_set_transform(Vector2(jolt, 0))
	Kit.shape(c, _oval(Vector2(TUB, 412), 122, 27), CLAY.darkened(0.45))
	c.draw_colored_polygon(_oval(Vector2(TUB, 417), 108, 20), STEW)
	c.draw_colored_polygon(_oval(Vector2(TUB - 8, 414), 84, 12), STEW.lightened(0.14))
	c.draw_set_transform(Vector2.ZERO)

func _tub_front(c: CanvasItem, jolt: float) -> void:
	# the shared drawing of the tub, in front of whoever stands in it, as wide and as tall as the old clay wall;
	# the stew that moves, the oil, the okra, the shrimp and the steam are painted by code over it
	c.draw_set_transform(Vector2(TUB + jolt, 488), 0.0, Vector2(244.0 / 220.0, 98.0 / 118.0))
	Kit.Art.put(c, "party", "okra_tub", Vector2.ZERO)
	c.draw_set_transform(Vector2(jolt, 0))
	var top := PackedVector2Array()
	for i in 21:
		var u := i / 20.0
		top.append(Vector2(TUB - 100 + 200 * u, 418 + sin(u * 11.0 + s.t * 0.09) * (1.5 + 9.0 * s.wave) * Kit.swell(u)))
	for i in 11:
		var a := PI * i / 10.0
		top.append(Vector2(TUB + cos(a) * 100, 419 + sin(a) * 12))
	c.draw_colored_polygon(top, Color(STEW, 0.85))
	for i in 9:     # palm oil, okra stars and shrimp
		var x := TUB - 84 + i * 21 + sin(s.t * 0.03 + i * 2.0) * 5
		var y: float = 424.0 + 4.0 * Kit.noise(i + 3) + sin(s.t * 0.07 + i) * (1.0 + 4.0 * s.wave)
		if i % 3 == 0:
			c.draw_colored_polygon(_oval(Vector2(x, y), 11, 3, 0, TAU, 10), OIL)
		elif i % 3 == 1:
			_okra(c, Vector2(x, y), 6.5, i)
		else:
			c.draw_arc(Vector2(x, y), 5, PI, TAU + 0.8, 8, Color("ff8b5e"), 4)
	c.draw_set_transform(Vector2.ZERO)
	for i in 4:     # steam
		var u := fposmod(s.t / 110.0 + i * 0.25, 1.0)
		var x := TUB - 66 + i * 44 + sin(u * 5.0 + i) * 10
		c.draw_circle(Vector2(x, 408 - 74 * u), 6 + 13 * u, Color(1, 1, 0.92, 0.2 * Kit.swell(u)))

func _okra(c: CanvasItem, at: Vector2, r: float, turn: float) -> void:
	var star := PackedVector2Array()
	for i in 10:
		var a := TAU * i / 10.0 + turn
		star.append(at + Vector2(cos(a), sin(a) * 0.75) * (r if i % 2 == 0 else r * 0.72))
	c.draw_colored_polygon(star, Color("4f7d27"))
	c.draw_circle(at, r * 0.45, Color("e4ecb0"))

func _pot(c: CanvasItem, at: Vector2, tilt: float, k: float) -> void:   # upside down, the mouth at `at`: the shared drawing
	c.draw_set_transform(at, tilt, Vector2(k, k))
	Kit.Art.put(c, "party", "pot_hat", Vector2(0, 2), Color.WHITE, 0.86)
	c.draw_set_transform(Vector2.ZERO)

func _floating_pot(c: CanvasItem) -> void:
	for m in s.men:
		if m.pot:
			return
	if s.players == 4:
		_pot(c, Vector2(TUB - 42, 423 + sin(s.t * 0.07 + 2.0) * 2.5), -0.2, 0.75)
	_pot(c, Vector2(TUB + 34, 421 + sin(s.t * 0.07) * 2.5), 0.25 + sin(s.t * 0.05) * 0.1, 0.8)

func _world(m: Dictionary, p: Vector2) -> Vector2:
	var way := 1.0 if m.slot == 0 else -1.0
	return Vector2(m.x + p.x * way, m.y - m.z - p.y)

func _rope_line(c: CanvasItem) -> void:
	var a := _world(s.men[0], s.men[0].p[3])
	var b := _world(s.men[1], s.men[1].p[3])
	var gone := -1     # whoever dives or cheers has let go
	for m in s.men.slice(0, 2):
		if m.st in ["fly", "under", "soaked", "salute", "cheer"] or not s.swap.is_empty():
			gone = m.slot
			var side := -1.0 if m.slot == 0 else 1.0
			# the diver's end hangs over the rim into the stew; the winner's end drops by his feet
			var end := Vector2(s.spot + side * 38.0, 422) if m.st != "cheer" else Vector2(m.x - side * 34.0, FLOOR + 10.0)
			if m.slot == 0:
				a = end
			else:
				b = end
	var line := PackedVector2Array()
	var tremble: float = s.tight * 2.6 * (1.0 - s.sag)
	for i in 25:
		var u := i / 24.0
		var y: float = lerpf(a.y, b.y, u) + Kit.swell(u) * (5.0 + 46.0 * s.sag * (1.0 if gone < 0 else 0.5))
		y += sin(u * 22.0 + s.t * 1.9) * tremble * Kit.swell(u)
		line.append(Vector2(lerpf(a.x, b.x, u), y))
	if gone < 0:       # the free ends behind the hands
		for n in 2:
			var m: Dictionary = s.men[n]
			if s.players == 4:           # from the friend in front to the one behind, and the free end behind him
				var last: Dictionary = s.men[n + 2]
				var link := PackedVector2Array([_world(m, m.p[3]), _world(m, m.p[4]), _world(last, last.p[3])])
				c.draw_polyline(link, Kit.INK, 14)
				c.draw_polyline(link, ROPE, 9)
				m = last
			var hand := _world(m, m.p[4])
			var way := -1.0 if m.slot == 0 else 1.0
			var end := PackedVector2Array([_world(m, m.p[3]), hand, hand + Vector2(way * 24, 34), Vector2(hand.x + way * 34, m.y - 6), Vector2(hand.x + way * 70, m.y + 2)])
			c.draw_polyline(end, Kit.INK, 13)
			c.draw_polyline(end, ROPE.darkened(0.12), 8)
	c.draw_polyline(line, Kit.INK, 15)
	c.draw_polyline(line, ROPE, 10)
	for i in 24:       # the twist of the strands
		var mid := (line[i] + line[i + 1]) * 0.5
		c.draw_line(mid + Vector2(-3, 4), mid + Vector2(3, -4), ROPE.darkened(0.38), 2.5)
	if gone >= 0:
		return
	var x: float = TUB + _shift()
	var j := clampi(int((x - a.x) / maxf(b.x - a.x, 1.0) * 24.0), 0, 23)
	var at := line[j].lerp(line[j + 1], clampf((x - line[j].x) / maxf(line[j + 1].x - line[j].x, 1.0), 0, 1))
	var lag: float = clampf(s.tail, -26, 26)
	for i in 2:
		var side := -9.0 if i == 0 else 9.0
		var tip := at + Vector2(side * 1.6 - lag, 54 - absf(lag) * 0.4 + sin(s.t * 0.15 + i) * 3)
		Kit.shape(c, PackedVector2Array([at + Vector2(side - 8, 0), at + Vector2(side + 8, 0), tip + Vector2(10, 0), tip + Vector2(0, -9), tip + Vector2(-10, 0)]), Color("ff3f5a"))
	Kit.limb(c, at + Vector2(-8, -1), at + Vector2(8, -1), 11, 11, Color("ff3f5a"))

func _man(c: CanvasItem, m: Dictionary) -> void:
	var way := 1.0 if m.slot == 0 else -1.0
	var foot := Vector2(m.x, m.y)
	var inside: bool = m.st in ["under", "soaked", "salute"]
	if m.st == "under":
		return
	if not inside:
		Kit.shadow(c, foot + Vector2(-20 * way, 0), 96, maxf(m.z, 0.0))
	# turn about the middle of the body
	var pivot := Vector2(m.x, m.y - m.z - 86.0)
	c.draw_set_transform(pivot, m.rot * way, Vector2(way, 1))
	var q := []
	for p: Vector2 in m.p:
		q.append(Vector2(p.x, 86.0 - p.y))
	if inside:     # what is under the stew is pressed up behind the clay wall, never below the tub
		var cut: float = 460.0 - pivot.y
		for i in 7:
			var v: Vector2 = q[i]
			q[i] = Vector2(v.x, minf(v.y, cut))
	var hip: Vector2 = q[0]
	var chest: Vector2 = q[1]
	var head: Vector2 = q[2]
	var cloth: Color = Hero.CLOTH[m.who]
	var trim: Color = Hero.TRIM[m.who]
	var skin := Color("d9a074")
	if m.wet > 0:
		var g := 0.4 * Kit.span(m.wet, 0, 200)
		cloth = cloth.lerp(STEW, g)
		skin = skin.lerp(STEW, g)
	var dark := cloth.darkened(0.35)
	_arm(c, chest + Vector2(-9, 3), q[4], skin.darkened(0.18), trim.darkened(0.2))
	if not inside:
		_leg(c, hip + Vector2(-7, 0), q[6], dark.darkened(0.2), trim.darkened(0.25))
		_leg(c, hip + Vector2(6, 0), q[5], dark, trim)
	Kit.limb(c, hip, chest, 16, 21, cloth)
	c.draw_line(hip + Vector2(-15, -4), hip + Vector2(15, -4), trim, 6)
	var lag: Vector2 = m.v[2] * -2.4
	for i in 2:
		var tail := PackedVector2Array([head + Vector2(-15, -5), head + Vector2(-29, 1 + i * 7) + lag * 0.5, head + Vector2(-43, 6 + i * 9 + 4 * sin(s.t * 0.17 + i)) + lag])
		c.draw_polyline(tail, Kit.INK, 8)
		c.draw_polyline(tail, trim, 4)
	Kit.limb(c, chest + (head - chest) * 0.4, head, 7, 7, skin)
	Kit.disc(c, head, 17, skin)
	c.draw_line(head + Vector2(-17, -6), head + Vector2(17, -8), trim, 7)
	_face(c, m, head)
	_arm(c, chest + Vector2(7, 3), q[3], skin, trim)
	if m.st == "seat" and m.t > 8:
		for i in 3:     # stars go round
			var a: float = m.t * 0.16 + i * TAU / 3.0
			Kit.disc(c, head + Vector2(cos(a) * 27, -25 + sin(a) * 8), 4, Color("ffe36b"), 2.0)
	c.draw_set_transform(Vector2.ZERO)
	if m.pot:
		var drop := 1.0 - Kit.ease_in(Kit.span(m.t, 0, 11)) if m.st == "soaked" else 0.0
		var up := 10.0 * Kit.swell(Kit.span(m.t, 6, 60)) if m.st == "salute" else 0.0
		var hat := pivot + Vector2(head.x * way, head.y - 5 - up - 44 * drop).rotated(m.rot * way)
		_pot(c, hat, m.rot * way + 0.12 * way + 0.25 * sin(m.t * 0.6) * exp(-m.t * 0.05), 1.15)
	if m.wet > 260 and not inside or inside:
		for i in 3:
			var u := fposmod(s.t / 34.0 + i * 0.37, 1.0)
			c.draw_circle(pivot + Vector2(-26 + i * 24, -20 + 66 * u * u), 4.0 * (1.0 - 0.5 * u), STEW.lightened(0.1))

func _face(c: CanvasItem, m: Dictionary, head: Vector2) -> void:
	var strain: bool = m.st == "heave" or m.st == "slip"
	if strain:
		c.draw_line(head + Vector2(1, -1), head + Vector2(6, 1), Kit.INK, 2.5)
		c.draw_line(head + Vector2(10, 1), head + Vector2(14, -1), Kit.INK, 2.5)
		c.draw_rect(Rect2(head + Vector2(2, 6), Vector2(12, 6)), Kit.INK)
		c.draw_rect(Rect2(head + Vector2(3, 7), Vector2(10, 3)), Color.WHITE)
		return
	var wide := 5.0 if m.st in ["seat", "fly", "soaked", "salute"] else 3.6
	for x in [3.0, 12.0]:
		c.draw_circle(head + Vector2(x, 0), wide, Color.WHITE)
		c.draw_circle(head + Vector2(x + 1, 0), 2.0, Kit.INK)
	if m.st in ["fly", "seat"]:
		c.draw_circle(head + Vector2(8, 10), 5, Kit.INK)
	elif m.st in ["cheer", "loose", "salute", "laugh"]:
		c.draw_arc(head + Vector2(7, 5), 6, 0.1, PI - 0.1, 8, Kit.INK, 3)
	else:
		c.draw_line(head + Vector2(3, 9), head + Vector2(12, 9), Kit.INK, 2.5)

func _arm(c: CanvasItem, root: Vector2, hand: Vector2, skin: Color, glove: Color) -> void:
	var elbow := Kit.joint(root, hand, 35, 35, -1)
	Kit.limb(c, root, elbow, 10, 9, skin)
	Kit.limb(c, elbow, hand, 9, 8, skin)
	Kit.disc(c, hand, 11, glove)

func _leg(c: CanvasItem, hip: Vector2, foot: Vector2, col: Color, shoe: Color) -> void:
	var knee := Kit.joint(hip, foot, 43, 43, 1)
	Kit.limb(c, hip, knee, 15, 12, col)
	Kit.limb(c, knee, foot, 12, 8, col)
	Kit.limb(c, foot, foot + Vector2(14, 1), 8, 6, shoe)

func _drop(c: CanvasItem, d: Dictionary) -> void:
	var at := Vector2(d.x, d.y - d.z)
	var fade := 1.0 - Kit.span(d.t, 60, 80)
	if d.k == 0:
		c.draw_circle(at, d.r * (1.3 - 0.5 * fade), Color(0.95, 0.82, 0.68, 0.6 * fade))
	elif d.z <= 0.0:     # a splat on the stones
		c.draw_set_transform(at, 0.0, Vector2(1, 0.35))
		c.draw_circle(Vector2.ZERO, d.r * 1.5, Color(STEW.darkened(0.12), fade))
		c.draw_set_transform(Vector2.ZERO)
	elif d.k == 2:
		_okra(c, at, 10, d.t * 0.2)
	else:
		var r: float = d.r
		c.draw_circle(at, r + 2.5, Color(Kit.INK, fade))
		c.draw_circle(at, r, Color(STEW.lightened(0.08), fade))
		c.draw_circle(at - Vector2(r, r) * 0.3, r * 0.35, Color(1, 1, 0.8, fade))

func make_sounds() -> Dictionary:
	var hum := Synth.mix([Synth.tone(392, 392, 0.9, 0.16, "saw", 0.05), Synth.tone(494, 494, 0.9, 0.16, "saw", 0.05), Synth.tone(587, 587, 0.9, 0.16, "saw", 0.05), Synth.hiss(1.1, 0.25, 0.3)])
	return {
		"boom": Synth.mix([Synth.tone(96, 50, 0.4, 0.8), Synth.tone(180, 70, 0.07, 0.35), Synth.hiss(0.03, 0.2, 0.4)]),
		"bigboom": Synth.mix([Synth.tone(82, 36, 0.8, 0.9), Synth.tone(200, 60, 0.1, 0.4), Synth.hiss(0.2, 0.35, 0.6)]),
		"click": Synth.tone(1150, 1120, 0.07, 0.16, "triangle"),
		"heave": Synth.mix([Synth.tone(170, 118, 0.17, 0.32, "saw", 0.03), Synth.hiss(0.1, 0.16, 0.5)]),
		"heave2": Synth.mix([Synth.tone(215, 150, 0.17, 0.32, "saw", 0.03), Synth.hiss(0.1, 0.16, 0.5)]),
		"snap": Synth.mix([Synth.tone(620, 240, 0.08, 0.3, "triangle"), Synth.hiss(0.03, 0.4, 0.1)]),
		"skid": Synth.mix([Synth.hiss(0.24, 0.35, 0.25), Synth.tone(760, 420, 0.2, 0.12, "saw")]),
		"creak": Synth.after(Synth.tone(300, 390, 0.1, 0.25, "saw"), Synth.tone(260, 420, 0.13, 0.2, "saw"), 0.09),
		"boing": Synth.mix([Synth.tone(170, 640, 0.3, 0.4, "triangle"), Synth.tone(85, 320, 0.3, 0.2, "square")]),
		"thud": Synth.mix([Synth.tone(130, 42, 0.2, 0.7), Synth.hiss(0.1, 0.4, 0.75)]),
		"whee": Synth.tone(420, 1350, 0.45, 0.24, "sine", 0.03),
		"splash": Synth.after(Synth.mix([Synth.hiss(0.75, 0.8, 0.55), Synth.tone(150, 38, 0.35, 0.7)]), Synth.mix([Synth.hiss(0.4, 0.3, 0.2), Synth.tone(240, 520, 0.12, 0.25)]), 0.2),
		"clonk": Synth.mix([Synth.tone(520, 500, 0.5, 0.4, "triangle"), Synth.tone(1387, 1370, 0.35, 0.22), Synth.hiss(0.02, 0.4, 0.1)]),
		"cheer": Synth.after(hum, hum, 0.28),
		"laugh": Synth.after(Synth.after(Synth.tone(330, 290, 0.1, 0.3, "triangle"), Synth.tone(300, 262, 0.1, 0.3, "triangle"), 0.16), Synth.tone(270, 230, 0.14, 0.3, "triangle"), 0.32),
	}
