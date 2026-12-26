extends "res://kit/piece.gd"
## SACK RACE on the coffee dock of Santos. Two dockers stand in empty coffee sacks and hop along the quay: there, back, and there.
##
## Controls: hold PUNCH (or JUMP) and let go to hop. A short press is a small, safe hop. A long press is a long, high hop that
## lands badly: the sack sways, and any press while it sways throws you on your face. Kicking the legs in the air (pressing
## while flying) also spoils the landing, so mashing ends on the floor. KICK in the air, when both are flying side by side,
## is an elbow: the other lands crooked.
## On the way: two ropes across the quay (land on one and you trip), one crate in each lane (only a long hop clears it; a
## short one bonks into it), and one sleepy pelican between the lanes. A landing close to it opens one eye; a landing close
## while the eye is open, or right beside it, wakes it and it flies off squawking.
## Points: one for the first across each line, one for hopping over the pelican while it sleeps. Whoever is behind has the
## wind of the other: longer hops and a faster roll, so a lead is never safe.
##
## Storyboard
##   0.0  The two stand in their sacks at the left line, ribbon stretched across the right line, the pelican asleep with its
##        beak on its back. 3, 2, 1, whistle.
##   1.2  Hops: the sack squashes as they crouch, stretches tall in the air, squashes flat on landing and springs back. The
##        headband tails and the rim of the sack arrive late. Dust at every landing.
##   ~3   The first rope: a hop that lands on it trips the docker, who sways with the arms out.
##   ~4   The crate: a long press, a high hop over it, a crooked landing; a short hop bonks into the boards (stillness, the
##        crate flashes and leans), the body slides down the front.
##   ~5   The pelican: a landing near it, one eye opens. Wait for it to close, then one long hop over it: +1. Land beside it
##        and it jumps up, wings wide, and flies over the quay shedding feathers.
##   any  A press while swaying: the docker tips forward with both arms inside the sack, face on the stones (stillness, dust,
##        coffee beans jump out of a hole that tears in the sack), curls up, and rolls the rest of the race like a barrel.
##        A rolling sack that meets a crate smashes it to planks. Beans keep dribbling from the hole and stay on the quay.
##   ~7   The first through the ribbon snaps it: +1, the stage holds a moment.
##   7-26 Back to the left, then right again. The pelican glides back to a new place, the crane lowers a fresh crate where one
##        was smashed, the trail of beans grows. Three little beans at the top fill with the colour of each line's winner.
##   end  The winner hops high in place with both arms up, beans spraying out of the sack like confetti. The loser flops on
##        their face and the pelican comes down and stands on their back. A tie: both hop and cheer, the pelican lands between them.
##
## One player: the other sack belongs to the piece, the same body with a little less patience; its points are in s.rival.
const LINE_L := 130.0
const LINE_R := 830.0
const RUN := 680.0               # from the start mark to the line
const LANES := [404.0, 470.0]
const PEL_Y := 437.0
const ROPES := [250.0, 710.0]    # x of each rope at y = PEL_Y; it leans a little
const CRATE_X := 560.0
const CRATE_H := 49.0
const CRATE_HALF := 35.0         # half the crate and half a sack
const WAKE := 46.0
const PEEK := 120.0
const LONG := 18                 # from this hold on, the landing is bad
const MAXH := 40                 # held this long, the hop goes by itself and ends on the face
const SACK_H := 104.0
const BALL := 38.0
const ROLL := 1.2
const MASH := 6                  # presses of JUMP that stop the rolling
const GATHER_MAX := 170
const COUNT := 50
const CAP := 400
const LINE_T := 48
const ENDING := 150
const BURLAP := Color("c4803e")
const BURLAP_LIGHT := Color("efb466")
const BURLAP_DARK := Color("7a4424")
const BEAN := Color("5a2c17")
const SKIN := Color("d9a074")
const ROPE := Color("c9a36a")
const WHITE := Color("f2eee2")
const WING := Color("a85a34")
const BEAK := Color("f2a22c")
const GOLD := Color("ffd23f")
const FLAG := [Color("2f9e5b"), Color("ffd23f"), Color("2a6fd6"), Color("f2eee2")]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Sack race", "city": "santos", "seconds": 28, "versus": true}

func start() -> void:
	s.rival = 0
	s.r = []
	for i in 2:
		s.r.append({"x": LINE_L - 22.0, "y": LANES[i], "z": 0.0, "dir": 1, "st": "ready", "t": 0, "hold": 0, "hh": 0,
			"from": 0.0, "to": 0.0, "air": 1, "high": 0.0, "fid": 0, "over": false, "hit": false, "elb": false,
			"sq": 0.0, "sqv": 0.0, "flap": 0.0, "flv": 0.0, "lean": 0.0, "lv": 0.0, "wob": 0, "hole": 0, "arm": 0, "flash": 0,
			"roll": 0.0, "rv": 0.0, "zv": 0.0, "bx": 0.0, "done": -1, "pel": 0, "last": 0, "buf": false, "wind": 0.0,
			"hops": 0, "luck": [0.5, 0.5, 0.5], "rolled": -1, "face": 1.0, "mind": 0, "mash": 0, "miss": false})
	s.race = 0
	s.phase = "gather"
	s.pt = 0
	s.dir = 1
	s.from_x = LINE_L
	s.first = -1
	s.wins = []
	s.champ = -2
	s.hold = 0
	s.shake = 0
	s.snap = -1          # tick the ribbon was snapped
	s.crates = []
	for i in 2:
		s.crates.append({"x": CRATE_X, "y": LANES[i] + 3.0, "st": "ok", "z": 0.0, "vz": 0.0, "hit": 0, "lean": 0.0, "sq": 0.0, "crack": 0})
	s.pel = {"x": 380.0 + rand_int(0, 20), "st": "sleep", "t": 0, "by": -1}
	s.beans = []
	s.landed = []        # who landed near the pelican on this tick: [who, clean leap over it]
	s.bits = []
	s.pops = []
	for i in 2:
		_new_luck(i)
		s.r[i].mind = rand_int(0, 999999)   # the character of each player of the bot: a wide random number, never the seat

# ---------------------------------------------------------------- the flow of the match

func tick(inputs: Array) -> void:
	_particles()
	s.shake = maxi(s.shake - 1, 0)
	if s.hold > 0:   # the whole dock stands still for a moment: that is the weight of a blow
		s.hold -= 1
		return
	s.pt += 1
	var hands := [0, 0]
	for i in 2:
		hands[i] = inputs[i] if i < s.players else _rival(i)
	match s.phase:
		"gather":
			_gather()
		"count":
			if s.pt % 16 == 2 and s.pt < 50:
				play("count")
			if s.pt >= COUNT:
				_to_phase("race")
				play("go")
		"race":
			_race(hands)
		"line":
			if s.pt >= LINE_T:
				s.race += 1
				if s.race >= 3:
					_ending_start()
				else:
					_new_race()
		"end":
			_ending()
	for i in 2:
		_body(i, hands[i] if s.phase == "race" else 0)
	_near_pelican()
	_pelican()
	_crates()

func _to_phase(name: String) -> void:
	s.phase = name
	s.pt = 0

func progress(i: int) -> float:
	return (float(s.r[i].x) - s.from_x) * s.dir

func _new_race() -> void:
	s.dir = -1 if s.race == 1 else 1
	s.from_x = LINE_R if s.dir < 0 else LINE_L
	s.first = -1
	s.snap = -1
	for r in s.r:
		r.done = -1
		r.pel = 0
		r.wind = 0.0
	for k in s.crates:
		if k.st == "gone":
			k.st = "drop"
			k.z = 300.0 + 40.0 * k.y / 470.0
			k.vz = 0.0
	if s.pel.st == "gone":
		s.pel.x = 380.0 + rand_int(0, 20)
		s.pel.st = "come"
		s.pel.t = 0
	_to_phase("gather")

func _gather() -> void:
	var ready := true
	for r in s.r:
		var spot: float = s.from_x - s.dir * 22.0
		if not (r.st == "ready" and absf(r.x - spot) < 4.0 and r.dir == s.dir):
			ready = false
	if ready or s.pt > GATHER_MAX:
		for r in s.r:
			if r.st != "ready":   # only after a long wait: stand them on the mark
				r.st = "ready"
				r.t = 0
			r.x = s.from_x - s.dir * 22.0
			r.dir = s.dir
			r.z = 0.0
		_to_phase("count")

func _race(hands: Array) -> void:
	for i in 2:
		var r: Dictionary = s.r[i]
		var gap := progress(1 - i) - progress(i)
		r.wind = 0.0 if r.done >= 0 else clampf((gap - 20.0) / 220.0, 0.0, 0.6)
	# both lines are looked at first, then shared: on the same tick the one further past wins, and an exact tie is a coin
	var across := []
	for i in 2:
		if s.r[i].done < 0 and progress(i) >= RUN:
			s.r[i].done = s.t
			across.append(i)
	if s.first < 0 and not across.is_empty():
		var w: int = across[0]
		if across.size() == 2:
			var d := progress(0) - progress(1)
			w = 0 if d > 0.5 else 1 if d < -0.5 else rand_int(0, 1)
		s.first = w
		s.snap = s.t
		s.hold = 4
		s.shake = 6
		play("ribbon")
	_elbows(hands)
	var a: Dictionary = s.r[0]
	var b: Dictionary = s.r[1]
	if (a.done >= 0 and b.done >= 0) or s.pt >= CAP:
		var w: int = s.first
		if w < 0:
			var d := progress(0) - progress(1)
			w = 0 if d > 4.0 else 1 if d < -4.0 else -1
		s.wins.append(w)
		if w >= 0:
			_give(w, 1)
			s.pops.append({"x": s.r[w].x, "y": s.r[w].y - 200.0, "t": 0, "col": Hero.CLOTH[w]})
			play("coin")
		_to_phase("line")

func _give(i: int, n: int) -> void:
	if i < s.players:
		s.score[i] += n
	else:
		s.rival += n

func points(i: int) -> int:
	return s.score[i] if i < s.players else s.rival

func _ending_start() -> void:
	_to_phase("end")
	var a := points(0)
	var b := points(1)
	s.champ = 0 if a > b else 1 if b > a else -1
	play("bell")

func _ending() -> void:
	if s.pt == 1:
		for i in 2:
			var r: Dictionary = s.r[i]
			if s.champ == i or s.champ == -1:   # only the winner cheers; on a draw both do
				continue
			r.st = "flop"
			r.t = 0
			r.z = 0.0
			r.dir = -s.dir   # the loser falls back towards the middle of the quay: a place of its own, beside the winner
			if r.x + r.dir * 190.0 < 20.0 or r.x + r.dir * 190.0 > Kit.W - 20.0:   # no room there for him and the pelican
				r.dir = s.dir
		s.pel.st = "come"
		s.pel.t = -30
	if s.pt == 18:
		play("cheer")

func finished() -> bool:
	return s.phase == "end" and s.pt >= ENDING

# ---------------------------------------------------------------- one body in a sack

func _body(i: int, input: int) -> void:
	var r: Dictionary = s.r[i]
	r.t += 1
	r.arm = maxi(r.arm - 1, 0)
	r.flash = maxi(r.flash - 1, 0)
	var pressed: int = input & ~int(r.last)
	r.last = input
	var hop_pressed := pressed & (Kit.PUNCH | Kit.JUMP) != 0
	var hop_held := input & (Kit.PUNCH | Kit.JUMP) != 0
	# springs: the squash of the sack, the loose rim and headband, the sway
	r.sqv += (0.0 - r.sq) * 0.28
	r.sqv *= 0.72
	r.sq += r.sqv
	var zvel := 0.0
	r.lv += -r.lean * 0.12
	r.lv *= 0.9
	r.lean += r.lv
	r.face += (float(r.dir) - r.face) * 0.35
	match r.st:
		"ready":
			if s.phase == "end" and (s.champ == i or s.champ == -1) and s.pt > 6 and r.t > 8:
				_takeoff(r, 30, 0.0, true)   # the winner's hops
				_spray(r, 7)
			elif s.phase == "race" and r.done >= 0:     # already there: he hops, and throws beans at the one who is still coming
				if r.t > 12:
					_takeoff(r, 12, 0.0, true)
					var o: Dictionary = s.r[1 - i]
					var way := 1.0 if o.x > r.x else -1.0
					var far: float = absf(o.x - r.x)
					for k in 4:
						_bean(r.x + way * 26.0, r.y, 150.0, way * clampf(far / 40.0, 1.5, 8.0) * rand_float(0.8, 1.1), rand_float(3.0, 5.0))
			elif s.phase == "gather":
				var spot: float = s.from_x - s.dir * 22.0
				var d: float = spot - r.x
				if absf(d) >= 4.0:
					r.dir = 1 if d > 0.0 else -1
					_walk(r, clampf(d, -64.0, 64.0))
				elif r.dir != s.dir:
					r.dir = s.dir
					_walk(r, 0.0)
			elif r.done < 0 and (hop_pressed or (r.buf and hop_held)):
				r.st = "crouch"
				r.t = 0
				r.hold = 0
			r.buf = false
		"crouch":
			r.hold += 1
			r.sq = 0.16 * Kit.ease_out(minf(r.hold / 22.0, 1.0))   # it sinks while it gathers
			r.lean = -0.05 * minf(r.hold / 30.0, 1.0)
			if r.hold >= MAXH:
				r.lean = 0.0
				_takeoff(r, r.hold, r.wind, false)
				r.over = true
			elif not hop_held:
				_takeoff(r, r.hold, r.wind, false)
		"air", "walk":
			var u: float = minf(float(r.t) / r.air, 1.0)
			var x0: float = r.x
			r.x = lerpf(r.from, r.to, u)
			var z0: float = r.z
			r.z = r.high * 4.0 * u * (1.0 - u)
			zvel = r.z - z0
			r.sq = -clampf(absf(zvel) * 0.045, 0.0, 0.2) + 0.02   # tall and thin while it flies fast
			if r.st == "air":
				if hop_pressed:
					r.fid += 1
					r.lv += 0.02 * r.fid
				if r.hole > 0 and s.t % 7 == i * 3:
					_bean(r.x - r.dir * 24.0, r.y, r.z + 8.0, -r.dir * 0.6, 0.5)
				if s.phase != "end" and _bonks(i, x0):
					return
			if u >= 1.0:
				_land(i)
		"land":
			if hop_pressed:
				r.buf = true
			if r.t >= 5:
				r.st = "ready"
				r.t = 0
		"wobble":
			r.lv += sin(r.t * 0.42) * 0.018 * (1.0 - float(r.t) / r.wob)
			if hop_pressed and s.phase == "race" and r.t < r.wob * 0.5:   # pressed while the sack still sways hard
				_fall(i)
			elif hop_pressed:
				r.buf = true   # late in the sway a press waits for the feet
			elif r.t >= r.wob:
				r.st = "ready"
				r.t = 0
		"bonk":
			r.x += r.bx
			r.bx *= 0.82
			r.z += r.zv
			r.zv -= 0.75
			if r.z <= 0.0:
				r.z = 0.0
				r.sqv += 0.12
				_dust(r.x, r.y, 50.0)
				_wobble(r, 22)
		"fall", "flop":
			if r.t == 11:   # face on the stones
				s.hold = 4
				s.shake = 6
				r.sqv += 0.2
				play("flop")
				_dust(r.x + r.dir * 100.0, r.y, 110.0)
				r.hole = mini(r.hole + 1, 3)
				for k in 9:
					_bean(r.x + r.dir * rand_float(-10, 40), r.y, rand_float(10, 40), r.dir * rand_float(-1.5, 2.5), rand_float(2.5, 6.0))
			if r.st == "fall" and r.t >= 28:
				r.st = "roll"
				r.t = 0
				r.x = r.x + r.dir * 66.0
				r.roll = 0.0
				r.rv = ROLL * 0.6
				r.mash = 0
		"roll":
			var speed: float = ROLL * (1.0 + 0.6 * r.wind)
			if pressed & Kit.JUMP and s.phase == "race":   # quick presses: he digs his feet in and stands up sooner
				r.mash += 1
				r.zv = maxf(r.zv, 1.6)
				r.rv *= 0.7
			if r.mash >= MASH:
				speed = 0.0
			if r.done >= 0 or s.phase != "race":
				speed = 0.0
			r.rv += (speed - r.rv) * 0.05
			var x0: float = r.x
			r.x += r.rv * r.dir
			r.roll += r.rv / BALL
			r.zv -= 0.6
			r.z = maxf(r.z + r.zv, 0.0)
			if r.z == 0.0:
				r.zv = 0.0
			for rope in ROPES:
				var rx := _rope_x(rope, r.y)
				if (x0 - rx) * (r.x - rx) <= 0.0 and x0 != r.x:
					r.zv = 3.2
					play("bump")
			if r.hole > 0 and s.t % 11 == i * 5:
				_bean(r.x, r.y, BALL * 1.5, -r.dir * 0.4, 1.0)
			_roll_hits(i)
			if r.rv < 0.12 and speed == 0.0:
				r.st = "up"
				r.t = 0
				play("pop")
		"up":
			if r.t == 12:
				_dust(r.x, r.y, 80.0)
				r.sqv -= 0.25
			if r.t >= 22:
				r.st = "ready"
				r.t = 0
	r.flv += (-zvel * 0.07 - r.flap) * 0.18 - r.flv * 0.12   # the rim and the headband follow late
	r.flap += r.flv

func _walk(r: Dictionary, dx: float) -> void:
	r.st = "walk"
	r.t = 0
	r.from = r.x
	r.to = r.x + dx
	r.air = 14
	r.high = 12.0
	r.sqv += 0.06

func _takeoff(r: Dictionary, hold: int, wind: float, show: bool) -> void:
	var h := mini(hold, 36)
	r.st = "air"
	r.t = 0
	r.hh = hold
	r.from = r.x
	r.to = clampf(r.x + r.dir * _len(h) * (1.0 + wind) * (0.0 if show else 1.0), 60.0, 900.0)   # never out of the picture
	r.air = _air(h)
	r.high = _high(h) * (1.0 + 0.5 * wind)
	r.fid = 0
	r.hit = false
	r.elb = false
	r.miss = false
	r.over = false
	r.hops += 1
	r.sqv -= 0.05 + 0.006 * h
	play("hop" if h < LONG else "hop_big")

static func _len(h: int) -> float:
	return 40.0 + 4.2 * h

static func _high(h: int) -> float:
	return 22.0 + 2.4 * h

static func _air(h: int) -> int:
	return 16 + int(0.45 * h)

static func _wob(h: int) -> int:
	return 11 + int(0.9 * (h - LONG)) if h >= LONG else 0

func _rope_x(rope: float, y: float) -> float:
	return rope + (y - PEL_Y) * 0.22

func _land(i: int) -> void:
	var r: Dictionary = s.r[i]
	var was: String = r.st
	r.z = 0.0
	r.sqv += 0.05 + r.high * 0.0042
	r.lean = 0.0
	if was == "walk":
		r.st = "ready"
		r.t = 0
		return
	_dust(r.x, r.y, 40.0 + r.high * 0.6)
	if s.phase == "end" or r.done >= 0 and absf(r.to - r.from) < 1.0:
		r.st = "ready"
		r.t = 0
		play("land")
		return
	var pel: Dictionary = s.pel
	if r.pel == 0 and pel.st in ["sleep", "peek"]:
		var pp: float = (pel.x - s.from_x) * s.dir
		var a: float = (r.from - s.from_x) * s.dir
		s.landed.append([i, a < pp - WAKE and progress(i) > pp + WAKE])
	else:
		s.landed.append([i, false])
	var trip := false
	for rope in ROPES:
		if absf(r.x - _rope_x(rope, r.y)) < 16.0:
			trip = true
	var wob := _wob(r.hh)
	if r.fid >= 2:
		wob = maxi(wob, 28)
	if r.hit:
		wob = maxi(wob, 30)
	if r.miss:      # an elbow into the air: he lands crooked
		wob = maxi(wob, 18)
	if trip:
		wob = maxi(wob, 22) + 12
		play("twang")
	if r.over:
		play("thud")
		_fall(i)
		return
	if wob > 0:
		play("thud")
		if r.hole < 3 and (r.hh >= LONG + 8 or trip):
			r.hole += 1
		if r.hole > 0:
			for k in 2 + r.hole:
				_bean(r.x - r.dir * 20.0, r.y, 12.0, -r.dir * rand_float(0.5, 2.5), rand_float(1.5, 4.0))
		_wobble(r, wob)
	else:
		play("land")
		r.st = "land"
		r.t = 0

func _wobble(r: Dictionary, ticks: int) -> void:
	r.st = "wobble"
	r.t = 0
	r.wob = ticks
	r.lv += 0.06

func _fall(i: int) -> void:
	var r: Dictionary = s.r[i]
	r.st = "fall"
	r.t = 0
	r.z = 0.0
	r.lean = 0.0
	r.lv = 0.0
	play("oops")

func _bonks(i: int, x0: float) -> bool:
	var r: Dictionary = s.r[i]
	var k: Dictionary = s.crates[i]
	if k.st != "ok" or r.z >= CRATE_H:
		return false
	var before: float = (k.x - x0) * r.dir
	var now: float = (k.x - r.x) * r.dir
	if now >= CRATE_HALF or now <= -CRATE_HALF or before <= -CRATE_HALF:
		return false
	r.st = "bonk"
	r.t = 0
	r.x = k.x - r.dir * (CRATE_HALF + 1.0)
	r.bx = -r.dir * 8.5
	r.zv = 1.5
	r.flash = 5
	k.hit = 8
	k.lean = r.dir * 0.12
	s.hold = 3
	s.shake = 4
	play("bonk")
	s.pops.append({"x": k.x - r.dir * 30.0, "y": r.y - r.z - 70.0, "t": 0, "col": Color.WHITE, "burst": true})
	k.crack += 1
	if k.crack >= 2:   # the second head on the same boards breaks them: nobody stays stuck behind a crate
		_smash(k, r.dir, 4)
	return true

func _smash(k: Dictionary, dir: float, n: int) -> void:
	k.st = "gone"
	s.hold = 5
	s.shake = 9
	play("crash")
	s.pops.append({"x": k.x, "y": k.y - 30.0, "t": 0, "col": GOLD, "burst": true})
	for m in n:
		s.bits.append({"kind": "plank", "x": k.x + rand_float(-20, 20), "y": k.y + rand_float(-4, 4), "z": rand_float(10, 50), "t": 0,
			"vx": dir * rand_float(1.0, 6.0) + rand_float(-1.5, 1.5), "vz": rand_float(3, 9), "a": rand_float(0, 6), "va": rand_float(-0.35, 0.35),
			"n": rand_int(1, 3)})

func _roll_hits(i: int) -> void:
	var r: Dictionary = s.r[i]
	var k: Dictionary = s.crates[i]
	var ahead: float = (k.x - r.x) * r.dir
	if k.st == "ok" and ahead > 0.0 and ahead < BALL + 26.0:
		r.rv *= 0.4
		r.zv = 4.0
		_smash(k, r.dir, 8)
	var pel: Dictionary = s.pel
	if pel.st in ["sleep", "peek"] and absf(pel.x - r.x) < 44.0:
		_wake(i)

func _elbows(hands: Array) -> void:
	var a: Dictionary = s.r[0]
	var b: Dictionary = s.r[1]
	var hits := []
	for i in 2:
		var r: Dictionary = s.r[i]
		var o: Dictionary = s.r[1 - i]
		if hands[i] & ~int(r.last) & Kit.KICK and r.st == "air" and not r.elb:
			r.elb = true
			r.arm = 16
			r.miss = true
			if o.st == "air" and absf(r.x - o.x) < 66.0 and not o.hit:
				hits.append(i)
				r.miss = false
	for i in hits:   # both blows are seen first, then both land: the first in the loop has no advantage
		var o: Dictionary = s.r[1 - i]
		o.hit = true
		o.flash = 6
		o.lv += 0.09 * (1.0 if i == 0 else -1.0)
		var push: float = -o.dir * 16.0
		o.from = clampf(o.from + push, 60.0, 900.0)
		o.to = clampf(o.to + push, 60.0, 900.0)
		s.hold = 4
		s.shake = 5
		play("elbow")
		s.pops.append({"x": (a.x + b.x) * 0.5, "y": (a.y + b.y) * 0.5 - (a.z + b.z) * 0.5 - 118.0, "t": 0, "col": Hero.CLOTH[i], "burst": true})

# ---------------------------------------------------------------- the pelican and the crates

## Both landings of a tick are looked at first, and only then the bird wakes: the order of the players decides nothing.
func _near_pelican() -> void:
	var pel: Dictionary = s.pel
	if pel.st in ["sleep", "peek"]:
		for one in s.landed:
			var r: Dictionary = s.r[one[0]]
			var d := absf(r.x - float(pel.x))
			if one[1] and not (d < WAKE or d < PEEK and pel.st == "peek"):
				r.pel = 1
				_give(one[0], 1)
				s.pops.append({"x": pel.x, "y": PEL_Y - 90.0, "t": 0, "col": Hero.CLOTH[one[0]]})
				play("coin")
		for one in s.landed:
			_disturb(one[0], s.r[one[0]].x)
	s.landed.clear()

func _disturb(i: int, x: float) -> void:
	var pel: Dictionary = s.pel
	if not pel.st in ["sleep", "peek"]:
		return
	var d := absf(x - float(pel.x))
	if d < WAKE or (d < PEEK and pel.st == "peek"):
		_wake(i)
	elif d < PEEK:
		pel.st = "peek"
		pel.t = 0
		play("peep")

func _wake(i: int) -> void:
	var pel: Dictionary = s.pel
	pel.st = "fly"
	pel.t = 0
	pel.by = i
	s.shake = 3
	play("squawk")
	for r in s.r:
		if r.pel == 0:
			r.pel = -1
	for n in 6:
		s.bits.append({"kind": "feather", "x": pel.x + rand_float(-20, 20), "y": PEL_Y, "z": rand_float(20, 60), "t": 0,
			"vx": rand_float(-1.6, 1.6), "vz": rand_float(1.0, 3.5), "a": rand_float(0, 6), "va": rand_float(-0.2, 0.2), "n": 0})

func _pelican() -> void:
	var pel: Dictionary = s.pel
	pel.t += 1
	match pel.st:
		"peek":
			if pel.t >= 46:
				pel.st = "sleep"
				pel.t = 0
		"fly":
			if pel.t > 110:
				pel.st = "gone"
		"come":
			if pel.t == 56:
				_dust(_perch().x if s.phase == "end" else pel.x, _perch().y if s.phase == "end" else PEL_Y, 60.0)
				play("land")
			if pel.t >= 70:
				pel.st = "stand" if s.phase == "end" else "sleep"
				pel.t = 0

## Where the pelican stands at the end: on the back of the loser, or between the two after a tie.
func _perch() -> Vector2:
	if s.champ == -1:
		return Vector2((s.r[0].x + s.r[1].x) * 0.5 + 60.0 * s.dir, PEL_Y)
	var lo: Dictionary = s.r[1 - s.champ]
	return Vector2(lo.x + lo.dir * 82.0, lo.y)

func _crates() -> void:
	for k in s.crates:
		k.hit = maxi(k.hit - 1, 0)
		k.lean *= 0.85
		k.sq *= 0.82
		if k.st == "drop":
			k.vz = maxf(k.vz - 0.5, -9.0)
			k.z += k.vz
			if k.z <= 0.0:
				k.z = 0.0
				k.st = "ok"
				k.crack = 0
				k.sq = 0.25
				k.vz = 0.0
				_dust(k.x, k.y, 70.0)
				play("bonk")

# ---------------------------------------------------------------- little things that fly

func _bean(x: float, y: float, z: float, vx: float, vz: float) -> void:
	s.beans.append({"x": x, "y": y + rand_float(-5, 5), "z": z, "vx": vx, "vz": vz, "a": rand_float(0, 6), "rest": false, "t": 0})
	if s.beans.size() > 110:
		for n in s.beans.size():
			if s.beans[n].rest:
				s.beans.remove_at(n)
				break

func _spray(r: Dictionary, n: int) -> void:
	for k in n:
		_bean(r.x + rand_float(-14, 14), r.y, SACK_H + 30.0, rand_float(-3.0, 3.0), rand_float(5.0, 9.0))

func _dust(x: float, y: float, size: float) -> void:
	s.bits.append({"kind": "dust", "x": x, "y": y, "z": 0.0, "t": 0, "vx": 0.0, "vz": 0.0, "a": size, "va": 0.0, "n": rand_int(0, 99)})

func _particles() -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 46)
	for b in s.beans:
		b.t += 1
		if b.rest:
			continue
		b.x += b.vx
		b.z += b.vz
		b.vz -= 0.45
		b.a += b.vx * 0.3
		if b.z <= 0.0:
			b.z = 0.0
			if b.vz < -2.5:
				b.vz *= -0.3
				b.vx *= 0.5
			else:
				b.rest = true
	for p in s.bits:
		p.t += 1
		if p.kind == "dust":
			continue
		p.x += p.vx
		p.z += p.vz
		p.a += p.va
		if p.kind == "feather":
			p.vz = maxf(p.vz - 0.08, -0.7)
			p.vx += sin(p.t * 0.12 + p.a) * 0.08
		else:
			p.vz -= 0.55
		if p.z < 4.0 and p.vz < 0.0:
			p.z = 4.0
			p.vz *= -0.3
			p.vx *= 0.6
			p.va *= 0.5
	s.bits = s.bits.filter(func(p): return p.t < (26 if p.kind == "dust" else 90))

# ---------------------------------------------------------------- the players of the piece

func _new_luck(i: int) -> void:
	s.r[i].luck = [rand_float(0, 1), rand_float(0, 1), rand_float(0, 1)]

## Alone, the second sack is played here, with its own dice, a little hastier than the bot.
func _rival(i: int) -> int:
	var r: Dictionary = s.r[i]
	if r.rolled != r.hops:
		r.rolled = r.hops
		_new_luck(i)
	return _decide(i, r.luck, 0.1, 8.0, 11.0)

func bot(p: int) -> int:
	var r: Dictionary = s.r[p]
	var n: int = int(r.mind) + r.hops * 7 + s.race * 131
	return _decide(p, [Kit.noise(n), Kit.noise(n + 1), Kit.noise(n + 2)], 0.06, 6.0, 7.0)

## What a player who knows the game presses now. luck: three numbers from 0 to 1 for this hop.
## slip: how often the press comes while the sack still sways; err: ticks of error on the hold; slow: ticks of thinking.
func _decide(i: int, luck: Array, slip: float, err: float, slow: float) -> int:
	var r: Dictionary = s.r[i]
	if s.phase != "race" or r.done >= 0:
		return 0
	var l0: float = luck[0]
	var l1: float = luck[1]
	var l2: float = luck[2]
	match r.st:
		"ready":
			if r.t < 3 + int(l0 * slow):
				return 0
			return Kit.PUNCH if _aim(i, l1, l2, err) > 0 else 0
		"crouch":
			var h := _aim(i, l1, l2, err)
			return Kit.PUNCH if h > 0 and r.hold < h else 0
		"air":
			var o: Dictionary = s.r[1 - i]
			if o.st == "air" and absf(float(r.x) - o.x) < 60.0 and l2 < 0.3 and r.t > 4:
				return Kit.KICK
			if l0 > 0.93 and r.t == 6:   # a nervous kick of the legs now and then
				return Kit.PUNCH
		"wobble":
			if l1 < slip and r.t == 3 + int(l0 * 10.0):
				return Kit.PUNCH   # the human mistake: one press too soon
		"roll":
			if int(r.t) % (12 + int(l0 * 8.0)) == 5:
				return Kit.JUMP
	return 0

## The hold to aim for, or 0 to wait (the pelican's eye is open). Now and then the pelican and the crate are forgotten.
func _aim(i: int, l1: float, l2: float, err: float) -> int:
	var r: Dictionary = s.r[i]
	var p0 := progress(i)
	var careful := l1 > 0.1
	var values := []
	for h in range(3, 37):
		values.append(_value(i, p0, h, 1.0 + r.wind, careful))
	if values.max() < 0.0:
		if s.pel.st == "peek" and r.st == "ready":
			return 0   # wait for the eye to close
		values.clear()
		for h in range(3, 37):   # nothing is safe: forget the pelican and hope
			values.append(_value(i, p0, h, 1.0 + r.wind, false))
		if values.max() < 0.0:
			return 4
	var at: int = values.find(values.max())
	var lo := at
	var hi := at
	while lo > 0 and values[lo - 1] >= 0.0:
		lo -= 1
	while hi < values.size() - 1 and values[hi + 1] >= 0.0:
		hi += 1
	# a player who knows aims away from the edges of what is safe
	var margin := int(err * 0.5)
	var low := lo + margin if lo > 0 else lo
	var high := hi - margin if hi < values.size() - 1 else hi
	at = clampi(at, low, high) if low <= high else (lo + hi) / 2
	var best := at + 3
	return clampi(best + int(roundf((l2 - 0.5) * err)), 2, 38)

func _value(i: int, p0: float, h: int, m: float, careful: bool) -> float:
	var land := p0 + _len(h) * m
	var k: Dictionary = s.crates[i]
	if k.st == "ok":
		var pc: float = (k.x - s.from_x) * s.dir
		if not (_clears(p0, h, m, pc) and _clears(p0, h, m + 0.12, pc) and _clears(p0, h, maxf(m - 0.12, 1.0), pc)):
			return -1.0
		if careful and land < pc - CRATE_HALF and land > pc - 200.0 and not _can_clear(pc - land, m):
			return -1.0
	for rope in ROPES:
		if absf(land - (_rope_x(rope, s.r[i].y) - s.from_x) * s.dir) < 18.0:
			return -1.0
	var pel: Dictionary = s.pel
	var bonus := 0.0
	if pel.st in ["sleep", "peek"]:
		var pp: float = (pel.x - s.from_x) * s.dir
		var d := absf(land - pp)
		if careful and (d < WAKE or (pel.st == "peek" and d < PEEK)):
			return -1.0
		if pel.st == "sleep" and p0 < pp - WAKE and land > pp + WAKE and s.r[i].pel == 0:
			bonus = 1.0
	var settle: int = 5 + maxi(h - LONG + 5, 0) * 5 if h < LONG else _wob(h) + 3   # a margin before the long hops
	var v := _len(h) * m / float(h + _air(h) + settle) + bonus
	if land >= RUN:
		v += 0.6 - 0.001 * h
	return v

## Does a hop of hold h from p0 pass over a crate at pc without touching it?
func _clears(p0: float, h: int, m: float, pc: float) -> bool:
	var length := _len(h) * m
	var land := p0 + length
	var a := pc - CRATE_HALF
	var b := pc + CRATE_HALF
	if land <= a or p0 >= b:
		return true
	if land < b:
		return false
	var qa := maxf(a, p0)
	var high := _high(h) * (1.0 + 0.5 * (m - 1.0))
	var ua := (qa - p0) / length
	var ub := (b - p0) / length
	return minf(high * 4.0 * ua * (1.0 - ua), high * 4.0 * ub * (1.0 - ub)) >= CRATE_H + 2.0

func _can_clear(d: float, m: float) -> bool:
	for h in range(18, 37, 2):
		if _clears(0.0, h, m, d):
			return true
	return false

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var jolt: Vector2 = Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * s.shake * 0.6
	_decor(c)
	_lines(c)
	for rope in ROPES:
		_rope(c, rope)
	for b in s.beans:
		if b.rest:
			_bean_draw(c, b)
	# far to near
	var order := []
	for i in 2:
		order.append([s.r[i].y, "r", i])
		if s.crates[i].st != "gone":
			order.append([s.crates[i].y - 0.5, "k", i])
	var pel: Dictionary = s.pel
	if pel.st in ["sleep", "peek", "fly", "stand"] or (pel.st == "come" and pel.t > 0):
		order.append([_perch().y + 1.0 if s.phase == "end" else PEL_Y, "p", 0])
	order.append([PEL_Y - 0.4, "ribbon", 0])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for k in s.crates:
		if k.st != "gone":
			Kit.shadow(c, Vector2(k.x, k.y), 74.0, k.z)
	for one in order:
		match one[1]:
			"r":
				_racer(c, one[2])
			"k":
				_crate(c, s.crates[one[2]], jolt)
			"p":
				_pelican_draw(c)
			"ribbon":
				_ribbon(c)
	for b in s.beans:
		if not b.rest:
			_bean_draw(c, b)
	for p in s.bits:
		match p.kind:
			"dust":
				_dust_draw(c, p)
			"plank":
				_plank(c, p)
			"feather":
				_feather(c, p)
	for i in 2:
		_wind(c, i)
	for p in s.pops:
		if p.get("burst", false):
			Kit.burst(c, Vector2(p.x, p.y), p.t, 46.0, p.col, int(p.x))
		else:
			var up := Kit.ease_out(Kit.span(p.t, 0, 16))
			Kit.text(c, "+1", Vector2(p.x, p.y - 40.0 * up), 34, Color(p.col, 1.0 - Kit.span(p.t, 34, 46)))
	_pips(c)
	_countdown(c)

func _decor(c: CanvasItem) -> void:
	# coffee sacks waiting on the quay at both ends, and one torn open
	Kit.Art.put(c, "harbour", "coffee_sack", Vector2(48, 372))
	Kit.Art.put(c, "harbour", "coffee_sack", Vector2(92, 366), Color(0.92, 0.9, 0.88))
	Kit.Art.put(c, "harbour", "coffee_sack", Vector2(70, 330), Color(0.96, 0.94, 0.9))
	Kit.Art.put(c, "harbour", "coffee_sack_torn", Vector2(906, 372))
	Kit.Art.put(c, "harbour", "coffee_sack", Vector2(868, 364), Color(0.92, 0.9, 0.88))

func _lines(c: CanvasItem) -> void:
	for x in [LINE_L, LINE_R]:
		for n in 9:   # chalk dashes across the quay
			var y0 := 378.0 + n * 13.5
			var lean := (y0 - PEL_Y) * 0.22
			c.draw_line(Vector2(x + lean - 1.0, y0), Vector2(x + lean + 1.6, y0 + 8.0), Color(0.95, 0.93, 0.85, 0.75), 6.0)

func _rope(c: CanvasItem, rope: float) -> void:
	var pts := PackedVector2Array()
	var twang := 0.0
	for r in s.r:
		if r.st == "wobble" and r.t < 24 and absf(r.x - _rope_x(rope, r.y)) < 18.0:
			twang = maxf(twang, 1.0 - r.t / 24.0)
	for n in 13:
		var u := n / 12.0
		var y := 374.0 + u * 122.0
		var wig := sin(u * PI) * (1.5 + twang * 5.0 * sin(s.t * 1.3 + u * 9.0))
		pts.append(Vector2(_rope_x(rope, y) + wig, y))
	c.draw_polyline(pts, Kit.INK, 10.0)
	c.draw_polyline(pts, ROPE.darkened(0.25), 6.0)
	for n in 24:   # the twist of the rope
		var u := (n + 0.5) / 24.0
		var y := 374.0 + u * 122.0
		var x := _rope_x(rope, y) + sin(u * PI) * 1.5
		c.draw_line(Vector2(x - 3.0, y - 2.0), Vector2(x + 3.0, y + 2.0), ROPE.lightened(0.15), 2.5)
	for end in [pts[0], pts[12]]:   # iron cleats hold the ends
		_shape(c, PackedVector2Array([end + Vector2(-11, 2), end + Vector2(-8, -6), end + Vector2(8, -6), end + Vector2(11, 2)]), Color("4d4f5e"), 2.5)
		c.draw_line(end + Vector2(-6, -5), end + Vector2(5, -5), Color("8a8ea3"), 2.0)

func _crate(c: CanvasItem, k: Dictionary, jolt: Vector2) -> void:
	var foot := Vector2(k.x, k.y - k.z)
	if k.hit > 0:
		foot += jolt
	c.draw_set_transform(foot, k.lean, Vector2(1.0 + k.sq, 1.0 - k.sq))
	Kit.Art.put(c, "harbour", "crate_cracked" if k.crack > 0 else "crate", Vector2.ZERO, Color(3, 3, 3) if k.hit > 4 else Color.WHITE, 0.7)
	c.draw_set_transform(Vector2.ZERO)
	if k.st == "drop":   # the hook of the crane lowers it
		var top := foot.y - 49.0
		c.draw_line(Vector2(k.x, top - 26.0), Vector2(k.x, top - 400.0), Kit.INK, 4.0)
		c.draw_line(Vector2(k.x - 20, top), Vector2(k.x, top - 26.0), Kit.INK, 3.0)
		c.draw_line(Vector2(k.x + 20, top), Vector2(k.x, top - 26.0), Kit.INK, 3.0)

func _ribbon(c: CanvasItem) -> void:
	if s.phase == "end":
		return
	var fx: float = LINE_R if s.dir > 0 else LINE_L
	var far := Vector2(fx + (378.0 - PEL_Y) * 0.22, 378.0)
	var near := Vector2(fx + (494.0 - PEL_Y) * 0.22, 494.0)
	var top := 64.0
	for p in [far, near]:
		Kit.shadow(c, p, 20.0)
		Kit.limb(c, p, p - Vector2(0, top), 4.0, 3.0, Color("6b4a2f"), 2.5)
		Kit.disc(c, p - Vector2(0, top), 5.0, GOLD, 2.0)
	var a := far - Vector2(0, top - 4.0)
	var b := near - Vector2(0, top - 4.0)
	if s.snap < 0:
		var pts := PackedVector2Array()
		for n in 11:
			var u := n / 10.0
			pts.append(a.lerp(b, u) + Vector2(10.0 * sin(u * PI) * s.dir, 0))
		c.draw_polyline(pts, Kit.INK, 5.0)
		c.draw_polyline(pts, WHITE, 2.5)
		for n in 9:
			var p := pts[n + 1]
			_shape(c, PackedVector2Array([p + Vector2(0, -5), p + Vector2(0, 5), p + Vector2(s.dir * 11.0, 0)]), FLAG[n % 4], 1.5)
	else:
		var age: float = s.t - s.snap
		for end in [[a, 1.0], [b, -1.0]]:   # two halves fall and swing on their posts
			var base: Vector2 = end[0]
			var swing := sin(age * 0.25) * 0.5 * exp(-age * 0.03)
			var down := Kit.ease_out(Kit.span(age, 0, 14))
			var ang := lerpf(end[1] * PI * 0.5, 0.0, down) + swing
			var tip: Vector2 = base + Vector2(sin(ang) * 50.0 * s.dir, cos(ang) * 50.0)
			c.draw_line(base, tip, Kit.INK, 5.0)
			c.draw_line(base, tip, WHITE, 2.5)
			for n in 3:
				var p: Vector2 = base.lerp(tip, (n + 1) / 3.5)
				_shape(c, PackedVector2Array([p + Vector2(-5, 0), p + Vector2(5, 0), p + Vector2(0, 10)]), FLAG[n], 1.5)

func _pips(c: CanvasItem) -> void:
	for n in 3:
		var at := Vector2(440.0 + n * 40.0, 40.0)
		var col := Color(0.25, 0.15, 0.1, 0.6)
		if n < s.wins.size():
			col = Hero.CLOTH[s.wins[n]] if s.wins[n] >= 0 else Color("b9b0a0")
		var big := 1.0 + (0.18 * sin(s.t * 0.15) if n == s.race and s.phase != "end" else 0.0)
		c.draw_set_transform(at, 0.5, Vector2(big, big * 0.7))
		c.draw_circle(Vector2.ZERO, 14.0, Kit.INK)
		c.draw_circle(Vector2.ZERO, 11.0, col)
		c.draw_line(Vector2(-9, 1), Vector2(9, -1), Kit.INK, 2.5)
		c.draw_set_transform(Vector2.ZERO)

func _countdown(c: CanvasItem) -> void:
	var word := ""
	var u := 0.0
	if s.phase == "count" and s.pt >= 2 and s.pt < 50:
		word = str(3 - int((s.pt - 2) / 16))
		u = Kit.overshoot(Kit.span(float((s.pt - 2) % 16), 0, 7))
	elif s.phase == "race" and s.pt < 26:
		word = "GO!"
		u = Kit.overshoot(Kit.span(s.pt, 0, 8))
	if word == "":
		return
	c.draw_set_transform(Vector2(480, 210), 0.0, Vector2(u, u))
	Kit.text(c, word, Vector2(0, 0), 80, GOLD if word == "GO!" else WHITE)
	c.draw_set_transform(Vector2.ZERO)

# ---------------------------------------------------------------- the docker in the sack

func _racer(c: CanvasItem, i: int) -> void:
	var r: Dictionary = s.r[i]
	if r.st in ["roll", "up"] or (r.st in ["fall", "flop"] and r.t >= 11):
		_lying(c, i)
	else:
		_standing(c, i)

func _standing(c: CanvasItem, i: int) -> void:
	var r: Dictionary = s.r[i]
	Kit.shadow(c, Vector2(r.x, r.y), 74.0 * (1.0 + maxf(r.sq, 0.0)), r.z)
	var cloth: Color = Hero.CLOTH[i]
	var trim: Color = Hero.TRIM[i]
	var dir := 1.0 if r.face >= 0.0 else -1.0
	var thin := maxf(absf(r.face), 0.35)
	var tip := 0.0      # the fall forward
	var rim := SACK_H   # the sack climbs to the shoulders when the arms go in
	var arms := "grip"
	var mood := "focus"
	match r.st:
		"crouch":
			mood = "puff" if r.hold >= LONG else "focus"
		"air":
			arms = "pull"
			mood = "puff" if r.hh >= LONG else "focus"
		"wobble", "bonk":
			arms = "flail"
			mood = "oh"
		"fall", "flop":
			var u := Kit.span(r.t, 0, 11)
			tip = Kit.ease_in(u) * 1.45
			rim = lerpf(SACK_H, 150.0, Kit.ease_out(Kit.span(r.t, 0, 5)))
			arms = "in"
			mood = "oh"
	if s.phase == "end" and (s.champ == i or s.champ == -1):
		arms = "up"
		mood = "grin"
	elif s.phase == "race" and r.done >= 0 and r.st in ["ready", "land", "air"]:
		arms = "up"
		mood = "grin"
	elif s.phase == "line" and s.wins.size() > 0 and s.wins[-1] == i and r.st in ["ready", "land", "air"]:
		arms = "up"
		mood = "grin"
	if r.arm > 0 and r.st == "air":
		arms = "elbow"
	var sq: float = r.sq
	var pivot := Vector2(r.x + dir * 28.0, r.y - r.z)
	var foot := Vector2(r.x, r.y - r.z)
	var lean: float = r.lean
	# the body turns forward around the front of the sack when it falls; otherwise it sways around the feet
	if tip > 0.0:
		foot = pivot + (foot - pivot).rotated(tip * dir)
	c.draw_set_transform(foot, (tip + lean) * dir, Vector2(dir * thin, 1.0))
	var white: bool = r.flash > 0 and r.flash % 2 == 1
	_sack(c, r, sq, rim, white, i)
	var top := -rim * (1.0 - sq) + 2.0
	_torso(c, r, top, rim, cloth, trim, arms, mood, white)
	c.draw_set_transform(Vector2.ZERO)

func _sack_edge(v: float, h: float, wide: float) -> float:
	var u := v / h
	return wide * (lerpf(1.0, 0.8, Kit.ease_io(u)) + 0.07 * sin(u * PI))

func _sack(c: CanvasItem, r: Dictionary, sq: float, rim: float, white: bool, i: int) -> void:
	var sx := 1.0 + sq * 0.8
	var sy := 1.0 - sq
	var h := rim - 10.0
	var wide := 33.0 * sx
	var flap: float = clampf(r.flap, -0.6, 0.6)
	var pts := PackedVector2Array()
	pts.append(Vector2(-wide - 5.0, 3.0))           # the ears at the bottom corners
	pts.append(Vector2(-wide * 0.5, -3.0))
	pts.append(Vector2(0, -5.0 - 6.0 * maxf(-sq, 0.0)))
	pts.append(Vector2(wide * 0.5, -3.0))
	pts.append(Vector2(wide + 5.0, 3.0))
	for n in range(1, 8):
		var v := h * n / 7.0
		pts.append(Vector2(_sack_edge(v, h, wide), -v * sy))
	var neck := _sack_edge(h, h, wide) - 3.0
	var flare := 6.0 + 5.0 * flap
	pts.append(Vector2(neck + flare, -(h + 10.0 + flap * 6.0) * sy))   # the loose rim
	pts.append(Vector2(neck * 0.4, -(h + 6.0) * sy))
	pts.append(Vector2(-neck * 0.4, -(h + 7.0) * sy))
	pts.append(Vector2(-neck - flare, -(h + 11.0 - flap * 6.0) * sy))
	for n in range(7, 0, -1):
		var v := h * n / 7.0
		pts.append(Vector2(-_sack_edge(v, h, wide), -v * sy))
	_shape(c, pts, WHITE if white else BURLAP, 3.5)
	if white:
		return
	# the shade at the bottom, the weave, light from above on the left
	var shade := PackedVector2Array([Vector2(-wide - 4.0, 2.0), Vector2(wide + 4.0, 2.0), Vector2(wide * 0.95, -16.0 * sy), Vector2(-wide * 0.95, -16.0 * sy)])
	c.draw_colored_polygon(shade, Color(BURLAP_DARK, 0.55))
	for n in 6:
		var v := h * (n + 0.6) / 7.0
		var e := _sack_edge(v, h, wide) - 4.0
		c.draw_line(Vector2(-e, -v * sy), Vector2(e, -v * sy + 1.0), Color(BURLAP_DARK, 0.45), 1.5)
	for n in 5:
		var x := wide * (-0.7 + 0.35 * n)
		c.draw_line(Vector2(x, -6.0 * sy), Vector2(x * 0.82, -h * 0.93 * sy), Color(BURLAP_DARK, 0.3), 1.5)
	c.draw_line(Vector2(-wide * 0.55, -h * 0.85 * sy), Vector2(-wide * 0.7, -h * 0.25 * sy), Color(BURLAP_LIGHT, 0.6), 4.0)
	# a stencilled mark: a coffee bean in a ring
	var m := Vector2(wide * 0.12, -h * 0.5 * sy)
	c.draw_arc(m, 12.0, 0.0, TAU, 18, Color(BURLAP_DARK, 0.8), 2.0)
	c.draw_arc(m + Vector2(-2, 0), 6.0, -1.0, 1.0, 6, Color(BURLAP_DARK, 0.8), 2.0)
	c.draw_arc(m + Vector2(2, 0), 6.0, PI - 1.0, PI + 1.0, 6, Color(BURLAP_DARK, 0.8), 2.0)
	# the folded band of the rim
	c.draw_line(Vector2(-neck - 2.0, -(h + 2.0) * sy), Vector2(neck + 2.0, -(h + 2.0) * sy), BURLAP_DARK, 3.0)
	# the knees push the cloth when it crouches
	if sq > 0.06:
		for kx in [10.0, -12.0]:
			c.draw_arc(Vector2(kx + 14.0, -38.0 * sy), 9.0, -1.2, 1.2, 6, Color(BURLAP_DARK, 0.7), 2.0)
	# the hole, and the beans looking out of it
	if r.hole > 0:
		var hp := Vector2(-wide * 0.62, -18.0 * sy)
		var size: float = 5.0 + 3.0 * r.hole
		var hole := PackedVector2Array()
		for n in 8:
			var a := TAU * n / 8.0
			var k := size * (0.75 + 0.45 * Kit.noise(n + i * 17))
			hole.append(hp + Vector2(cos(a) * k, sin(a) * k * 0.8))
		_shape(c, hole, Color("2a140c"), 2.0)
		for n in mini(r.hole + 1, 3):
			c.draw_circle(hp + Vector2(-2.0 + n * 4.0, 2.0 + n * 1.5), 3.2, BEAN.lightened(0.1))

func _torso(c: CanvasItem, r: Dictionary, top: float, rim: float, cloth: Color, trim: Color, arms: String, mood: String, white: bool) -> void:
	var flap: float = r.flap
	var hidden := rim > SACK_H + 20.0
	var chest := Vector2(3.0, top - 30.0 + (rim - SACK_H) * 0.6)
	var waist := Vector2(0, top + 12.0)
	var head := chest + Vector2(5.0, -34.0)
	var skin := WHITE if white else SKIN
	var shirt := WHITE if white else cloth
	var hands := []   # [shoulder, hand, behind the body?]
	var hy := top + 4.0
	match arms:
		"grip":
			hands = [[chest + Vector2(-9, 2), Vector2(-27, hy), true], [chest + Vector2(8, 2), Vector2(26, hy), false]]
		"pull":
			hands = [[chest + Vector2(-9, 2), Vector2(-26, hy - 6.0), true], [chest + Vector2(8, 2), Vector2(25, hy - 6.0), false]]
		"flail":
			var w := sin(r.t * 0.6) * 18.0
			hands = [[chest + Vector2(-9, 2), chest + Vector2(-44, -20 + w), true], [chest + Vector2(8, 2), chest + Vector2(44, -14 - w), false]]
		"up":
			var w := sin(s.t * 0.3) * 6.0
			hands = [[chest + Vector2(-9, 2), chest + Vector2(-26, -58 + w), true], [chest + Vector2(8, 2), chest + Vector2(28, -60 - w), false]]
		"elbow":
			var k := Kit.swell(Kit.span(16 - r.arm, 0, 16))
			hands = [[chest + Vector2(-9, 2), Vector2(-26, hy), true], [chest + Vector2(8, 2), chest + Vector2(20 + 26 * k, 10 - 8 * k), false]]
	for a in hands:
		if a[2]:
			_arm(c, a[0], a[1], skin.darkened(0.15), arms == "elbow")
	if not hidden:
		Kit.limb(c, waist, chest, 15.0, 19.0, shirt)
		if not white:
			c.draw_line(chest + Vector2(-14, 4), waist + Vector2(-12, -6), shirt.lightened(0.22), 4.0)
			c.draw_line(chest + Vector2(-10, -14), chest + Vector2(14, -14), trim, 5.0)
	# the head band tails trail behind
	var wave := sin(s.t * 0.2 + r.x * 0.02) * 4.0 + flap * 30.0 + float(r.wind) * 30.0
	for n in 2:
		var tail := PackedVector2Array([head + Vector2(-15, -6), head + Vector2(-29, -3 + n * 6 + wave * 0.4), head + Vector2(-42, 1 + n * 9 + wave)])
		c.draw_polyline(tail, Kit.INK, 8.0)
		c.draw_polyline(tail, WHITE if white else trim, 4.0)
	Kit.limb(c, chest + Vector2(2, -12), head, 7.0, 7.0, skin)
	Kit.disc(c, head, 17.0, skin)
	c.draw_line(head + Vector2(-17, -6), head + Vector2(17, -8), WHITE if white else trim, 7.0)
	if not white:
		_face(c, head, mood)
	for a in hands:
		if not a[2]:
			_arm(c, a[0], a[1], skin, arms == "elbow")

func _arm(c: CanvasItem, shoulder: Vector2, hand: Vector2, col: Color, elbow: bool) -> void:
	var el := Kit.joint(shoulder, hand, 30.0, 30.0, 1.0 if hand.y > shoulder.y else -1.0)
	Kit.limb(c, shoulder, el, 8.0, 7.0, col)
	Kit.limb(c, el, hand, 7.0, 6.5, col)
	Kit.disc(c, hand, 9.0 if elbow else 8.0, col.darkened(0.08))

func _face(c: CanvasItem, head: Vector2, mood: String) -> void:
	var eye := head + Vector2(8, -3)
	match mood:
		"oh":
			c.draw_circle(eye, 4.2, Color.WHITE)
			c.draw_circle(eye + Vector2(1, 0), 2.0, Kit.INK)
			c.draw_circle(head + Vector2(10, 8), 4.5, Kit.INK)
			c.draw_line(eye + Vector2(-4, -8), eye + Vector2(4, -10), Kit.INK, 2.5)
		"puff":
			c.draw_line(eye + Vector2(-3, -1), eye + Vector2(3, 1), Kit.INK, 2.5)
			c.draw_circle(head + Vector2(12, 7), 5.0, SKIN.lightened(0.15))
			c.draw_line(head + Vector2(8, 9), head + Vector2(14, 9), Kit.INK, 2.0)
			c.draw_line(eye + Vector2(-5, -6), eye + Vector2(4, -4), Kit.INK, 2.5)
		"grin":
			c.draw_arc(eye + Vector2(0, 1), 3.0, PI, TAU, 5, Kit.INK, 2.5)
			c.draw_arc(head + Vector2(8, 5), 6.0, 0.2, PI - 0.4, 6, Kit.INK, 2.5)
		_:
			c.draw_circle(eye, 2.6, Kit.INK)
			c.draw_line(eye + Vector2(-4, -6), eye + Vector2(4, -5), Kit.INK, 2.5)
			c.draw_line(head + Vector2(7, 9), head + Vector2(13, 8), Kit.INK, 2.0)

## Fallen: a sack with a head, pulled up to the shoulders, arms inside; it curls into a ball and rolls.
func _lying(c: CanvasItem, i: int) -> void:
	var r: Dictionary = s.r[i]
	var dir: float = r.dir
	var k := 0.0         # 0 lying flat, 1 a ball
	var ang := 0.0
	var center := Vector2.ZERO
	var sq: float = r.sq
	var lift: float = r.z
	if r.st in ["fall", "flop"]:
		var kick := sin(r.t * 0.9) * 0.06 * Kit.span(r.t, 14, 20) if r.st == "flop" else 0.0
		k = Kit.ease_io(Kit.span(r.t, 17, 28)) if r.st == "fall" else 0.0
		var half0 := lerpf(75.0, 2.0, k)
		var thick0 := lerpf(31.0, BALL, k)
		center = Vector2(r.x + dir * lerpf(28.0 + 75.0 + 31.0 * 0.9, 66.0, k), r.y - thick0)
		ang = lerpf(0.0, 0.6, k) + kick
		if half0 < 0.0:
			ang = 0.0
	elif r.st == "roll":
		k = 1.0
		center = Vector2(r.x, r.y - BALL - lift)
		ang = r.roll
	else:   # up: the ball turns the head to the sky, then pops up
		if r.t >= 12:
			_standing(c, i)
			return
		k = 1.0
		center = Vector2(r.x, r.y - BALL)
		var from := fposmod(r.roll, TAU)
		var goal := -PI * 0.5 + (TAU if from > PI * 0.5 else 0.0)
		ang = lerpf(from, goal, Kit.ease_io(Kit.span(r.t, 0, 12)))
	var half := lerpf(75.0, 2.0, k)
	var thick := lerpf(31.0, BALL, k)
	Kit.shadow(c, Vector2(center.x, r.y), (half + thick) * 2.0, lift)
	c.draw_set_transform(center, ang * dir, Vector2(dir * (1.0 + sq * 0.6), 1.0 - sq))
	var pts := PackedVector2Array()
	for n in 9:   # the head end
		var a := -PI * 0.5 + PI * n / 8.0
		pts.append(Vector2(half + cos(a) * thick * 0.9, sin(a) * thick))
	for n in 9:   # the foot end, with the two corners of the sack
		var a := PI * 0.5 + PI * n / 8.0
		var ear := 6.0 if n == 2 or n == 6 else 0.0
		pts.append(Vector2(-half + cos(a) * (thick + ear), sin(a) * (thick + ear)))
	var white: bool = r.flash > 0
	_shape(c, pts, WHITE if white else BURLAP, 3.5)
	for n in 5:
		var x := -half - thick * 0.6 + (2.0 * half + thick * 1.2) * (n + 0.5) / 5.0
		var e := thick * 0.85
		c.draw_line(Vector2(x, -e), Vector2(x + 2.0, e), Color(BURLAP_DARK, 0.45), 1.5)
	c.draw_line(Vector2(-half - thick * 0.6, -thick * 0.45), Vector2(half, -thick * 0.55), Color(BURLAP_LIGHT, 0.55), 4.0)
	c.draw_arc(Vector2.ZERO, thick * 0.55, 0.0, TAU, 14, Color(BURLAP_DARK, 0.35), 2.0)
	if r.hole > 0:
		var hp := Vector2(-half - thick * 0.5, thick * 0.4)
		c.draw_circle(hp, 4.0 + 2.5 * r.hole, Color("2a140c"))
		c.draw_circle(hp + Vector2(2, 1), 3.0, BEAN.lightened(0.1))
	# the gathered rim at the neck and the head poking out
	var neck := Vector2(half + thick * 0.85, 0)
	c.draw_line(neck + Vector2(0, -thick * 0.7), neck + Vector2(0, thick * 0.7), Kit.INK, 7.0)
	c.draw_line(neck + Vector2(0, -thick * 0.66), neck + Vector2(0, thick * 0.66), BURLAP_DARK, 3.5)
	var head := neck + Vector2(15.0, 0)
	var trim: Color = Hero.TRIM[i]
	for n in 2:   # the headband tails flutter behind the head as it turns
		var tail := PackedVector2Array([head + Vector2(-8, -12), head + Vector2(-22 - n * 5, -26 - n * 3), head + Vector2(-34 - n * 6, -32 + sin(s.t * 0.4 + n) * 5.0)])
		c.draw_polyline(tail, Kit.INK, 7.0)
		c.draw_polyline(tail, trim, 3.5)
	Kit.disc(c, head, 17.0, WHITE if white else SKIN)
	c.draw_line(head + Vector2(-6, -17), head + Vector2(-8, 17), trim, 7.0)
	# the face looks at the floor when it lands; dizzy while rolling
	var e := head + Vector2(6, 6)
	if r.st == "roll":
		c.draw_line(e + Vector2(-3, -3), e + Vector2(3, 3), Kit.INK, 2.5)
		c.draw_line(e + Vector2(-3, 3), e + Vector2(3, -3), Kit.INK, 2.5)
		c.draw_circle(head + Vector2(12, -4), 3.5, Kit.INK)
	else:
		c.draw_circle(e, 3.5, Color.WHITE)
		c.draw_circle(e + Vector2(1, 1), 1.8, Kit.INK)
		c.draw_circle(head + Vector2(13, -3), 4.0, Kit.INK)
	c.draw_set_transform(Vector2.ZERO)

# ---------------------------------------------------------------- the pelican, drawn by code in the colours of the shared one

func _pelican_draw(c: CanvasItem) -> void:
	var pel: Dictionary = s.pel
	match pel.st:
		"sleep", "peek":
			_pel_sleep(c, Vector2(pel.x, PEL_Y), pel)
		"fly":
			var t: float = pel.t
			var hop := Kit.ease_out(Kit.span(t, 0, 10))
			var up := Kit.ease_in(Kit.span(t, 8, 110))
			var way := -1.0 if float(pel.x) > 480.0 else 1.0
			var at := Vector2(pel.x + way * up * 520.0, PEL_Y - 18.0 * hop - up * 420.0)
			Kit.shadow(c, Vector2(at.x, PEL_Y), 70.0, PEL_Y - at.y)
			_pel_fly(c, at, way, t, 1.0 - Kit.span(t, 8, 30))
		"come":
			var t: float = pel.t
			var goal: Vector2 = Vector2(pel.x, PEL_Y) if s.phase != "end" else _perch()
			var lift := 0.0
			if s.phase == "end" and s.champ >= 0:
				lift = 56.0
			var u := Kit.ease_out(Kit.span(t, 0, 56))
			var from := goal + Vector2(-300.0 * s.dir, -360.0)
			var at := from.lerp(goal - Vector2(0, lift), u)
			Kit.shadow(c, Vector2(at.x, goal.y), 70.0, goal.y - at.y)
			if t < 56:
				_pel_fly(c, at, float(s.dir), t * 1.4, 0.0)
			elif s.phase == "end":
				_pel_stand(c, at, t - 56.0)
			else:
				_pel_sleep(c, goal, pel)
		"stand":
			var lift := 56.0 if s.champ >= 0 else 0.0
			_pel_stand(c, _perch() - Vector2(0, lift), pel.t + 14.0)

func _pel_sleep(c: CanvasItem, at: Vector2, pel: Dictionary) -> void:
	Kit.shadow(c, at, 74.0)
	var breathe := sin(s.t * 0.06) * 1.5
	var d := -1.0 if s.dir > 0 else 1.0   # it faces whoever comes
	c.draw_set_transform(at, 0.0, Vector2(d, 1.0))
	var body := PackedVector2Array()   # feet tucked, body like a loaf
	for n in 14:
		var a := PI + PI * n / 13.0
		body.append(Vector2(cos(a) * 34.0, -12.0 + sin(a) * (24.0 + breathe)))
	body.append(Vector2(30, -4))
	body.append(Vector2(-34, -4))
	_shape(c, body, WHITE.darkened(0.06), 3.0)
	# the folded wing, brown feathers in rows
	var wing := PackedVector2Array([Vector2(-36, -14), Vector2(-20, -34 - breathe), Vector2(10, -36 - breathe), Vector2(26, -22), Vector2(8, -10), Vector2(-24, -8)])
	_shape(c, wing, WING, 2.5)
	for n in 4:
		var y := -30.0 + n * 6.0 - breathe * 0.5
		c.draw_line(Vector2(-22 + n * 3, y), Vector2(14 - n * 2, y + 3), WING.darkened(0.35), 2.0)
	# the head turned back resting on the wing, the long beak lying along the back
	var head := Vector2(18, -40 - breathe)
	var look := 0.0
	if pel.st == "peek":
		look = Kit.ease_out(Kit.span(pel.t, 0, 6)) * (1.0 - Kit.span(pel.t, 38, 46))
	head.y -= 4.0 * look
	_shape(c, PackedVector2Array([head + Vector2(-4, -6), head + Vector2(-58, -2), head + Vector2(-60, 3), head + Vector2(-8, 8)]), BEAK, 2.5)
	c.draw_line(head + Vector2(-10, 4), head + Vector2(-54, 2), BEAK.darkened(0.25), 2.0)
	Kit.disc(c, head, 12.0, WHITE)
	c.draw_arc(head + Vector2(3, -4), 9.0, -2.4, -0.6, 6, Color("f0dcc4"), 3.0)
	var eye := head + Vector2(4, -1)
	if look > 0.05:
		c.draw_circle(eye, 5.0, Kit.INK)
		c.draw_circle(eye, 4.0 * look, Color("ffe14a"))
		c.draw_circle(eye + Vector2(1, 0), 1.8 * look, Kit.INK)
		c.draw_line(eye + Vector2(-5, -4 + 3.0 * (1.0 - look)), eye + Vector2(5, -5 + 3.0 * (1.0 - look)), Kit.INK, 2.5)
	else:
		c.draw_arc(eye, 4.0, 0.2, PI - 0.2, 5, Kit.INK, 2.5)
		var bob := fposmod(s.t * 0.012, 1.0)   # breath bubbles of a sleeper
		for n in 3:
			var u := fposmod(bob + n * 0.33, 1.0)
			c.draw_arc(head + Vector2(10 + u * 20, -14 - u * 34), 2.0 + u * 4.0, 0, TAU, 8, Color(1, 1, 1, 0.8 * (1.0 - u)), 1.8)
	c.draw_set_transform(Vector2.ZERO)

func _pel_fly(c: CanvasItem, at: Vector2, way: float, t: float, startle: float) -> void:
	c.draw_set_transform(at, -0.15 * (1.0 - startle), Vector2(way, 1.0))
	var beat := sin(t * 0.55)
	var far := PackedVector2Array()
	for q in [Vector2(0, 0), Vector2(-30, -22), Vector2(-74, -18), Vector2(-26, 8)]:
		far.append(Vector2(-6, -40) + q.rotated(beat * 0.8))
	_shape(c, far, WING.darkened(0.2), 2.5)   # far wing
	var body := PackedVector2Array()
	for n in 12:
		var a := TAU * n / 12.0
		body.append(Vector2(cos(a) * 30.0, -32.0 + sin(a) * 15.0))
	_shape(c, body, WHITE, 3.0)
	c.draw_line(Vector2(-10, -20), Vector2(-20, -6 + 4.0 * startle), BEAK.darkened(0.1), 3.0)   # feet hanging
	c.draw_line(Vector2(0, -20), Vector2(-6, -4), BEAK.darkened(0.1), 3.0)
	var head := Vector2(30, -54 - 10.0 * startle)   # neck, head, beak open when startled
	Kit.limb(c, Vector2(20, -38), head, 8.0, 8.0, WHITE, 3.0)
	var gape := 0.35 * startle
	_shape(c, PackedVector2Array([head + Vector2(4, -6), head + Vector2(54, 2), head + Vector2(6, 2)]), BEAK, 2.5)
	_shape(c, PackedVector2Array([head + Vector2(6, 3), head + Vector2(52, 4 + 24 * gape), head + Vector2(8, 10 + 10 * gape)]), BEAK.darkened(0.15), 2.5)
	Kit.disc(c, head, 11.0, WHITE)
	c.draw_circle(head + Vector2(4, -2), 4.0, Kit.INK)
	c.draw_circle(head + Vector2(4, -2), 3.0, Color("ffe14a"))
	c.draw_circle(head + Vector2(5, -2), 1.4, Kit.INK)
	var near := PackedVector2Array()
	for q in [Vector2(0, 0), Vector2(-26, -26), Vector2(-72, -24), Vector2(-80, -10), Vector2(-26, 12)]:
		near.append(Vector2(4, -36) + q.rotated(beat * 0.9))
	_shape(c, near, WING, 2.5)   # near wing, rows of feathers
	for n in 3:
		var root := Vector2(4, -36) + Vector2(-20 - n * 16, 4).rotated(beat * 0.9)
		var tip := Vector2(4, -36) + Vector2(-30 - n * 18, -16).rotated(beat * 0.9)
		c.draw_line(root, tip, WING.darkened(0.35), 2.0)
	c.draw_set_transform(Vector2.ZERO)

func _pel_stand(c: CanvasItem, at: Vector2, t: float) -> void:
	var settle := Kit.overshoot(Kit.span(t, 0, 12))
	var face := 1.0
	if s.champ >= 0:
		face = 1.0 if s.r[s.champ].x > at.x else -1.0   # it looks at the winner
	c.draw_set_transform(at, 0.0, Vector2(0.66 * face, 0.66 * (2.0 - settle)))
	Kit.Art.put(c, "harbour", "pelican", Vector2.ZERO)
	c.draw_set_transform(Vector2.ZERO)

# ---------------------------------------------------------------- small things

func _bean_draw(c: CanvasItem, b: Dictionary) -> void:
	if not b.rest:
		Kit.shadow(c, Vector2(b.x, b.y), 8.0, b.z)
	c.draw_set_transform(Vector2(b.x, b.y - b.z - 2.0), b.a, Vector2(1.0, 0.72))
	c.draw_circle(Vector2.ZERO, 4.8, Kit.INK)
	c.draw_circle(Vector2.ZERO, 3.5, BEAN)
	c.draw_line(Vector2(-3, 0), Vector2(3, 0), Color("2a140c"), 1.2)
	c.draw_circle(Vector2(-1.4, -1.6), 1.1, BEAN.lightened(0.35))
	c.draw_set_transform(Vector2.ZERO)

func _dust_draw(c: CanvasItem, p: Dictionary) -> void:
	var u: float = p.t / 26.0
	for n in 5:
		var side := -1.0 if n % 2 == 0 else 1.0
		var spread: float = p.a * (0.25 + 0.6 * Kit.ease_out(u)) * (0.5 + 0.5 * Kit.noise(p.n + n))
		var at := Vector2(p.x + side * spread, p.y - 6.0 - 16.0 * u * Kit.noise(p.n + n + 7))
		c.draw_circle(at, (5.0 + p.a * 0.09) * (1.0 - u * 0.4), Color(0.85, 0.78, 0.68, 0.6 * (1.0 - u)))

func _plank(c: CanvasItem, p: Dictionary) -> void:
	var fade: float = 1.0 - Kit.span(p.t, 70, 90)
	Kit.shadow(c, Vector2(p.x, p.y), 40.0, p.z)
	c.draw_set_transform(Vector2(p.x, p.y - p.z), p.a, Vector2(0.7, 0.7))
	Kit.Art.put(c, "harbour", "plank_%d" % p.n, Vector2(0, 12), Color(1, 1, 1, fade))
	c.draw_set_transform(Vector2.ZERO)

func _feather(c: CanvasItem, p: Dictionary) -> void:
	var at := Vector2(p.x, p.y - p.z)
	var a: float = sin(p.t * 0.15 + p.a) * 0.8
	var tip := at + Vector2(cos(a), sin(a)) * 12.0
	var fade: float = 1.0 - Kit.span(p.t, 70, 90)
	c.draw_line(at, tip, Color(Kit.INK, fade), 6.0)
	c.draw_line(at, tip, Color(WHITE, fade), 3.5)

func _wind(c: CanvasItem, i: int) -> void:
	var r: Dictionary = s.r[i]
	if r.wind < 0.05 or s.phase != "race":
		return
	var strong: float = r.wind / 0.6
	var z: float = r.z if r.st != "roll" else 0.0
	for n in 3:
		var u := fposmod(s.t * 0.035 + n * 0.33, 1.0)
		var x: float = r.x + r.dir * (90.0 - 150.0 * u)
		var y: float = r.y - z - 60.0 - n * 34.0
		var a := Color(1, 1, 1, 0.55 * strong * Kit.swell(u))
		c.draw_arc(Vector2(x, y + 22.0), 26.0, -PI * 0.5 - 0.6, -PI * 0.5 + 0.6, 7, a, 3.0)

# ---------------------------------------------------------------- sounds

func make_sounds() -> Dictionary:
	return {
		"hop": Synth.mix([Synth.hiss(0.09, 0.25, 0.3), Synth.tone(300, 520, 0.08, 0.15, "triangle")]),
		"hop_big": Synth.mix([Synth.hiss(0.16, 0.35, 0.2), Synth.tone(220, 620, 0.18, 0.2, "triangle")]),
		"land": Synth.mix([Synth.tone(120, 70, 0.1, 0.4), Synth.hiss(0.08, 0.3, 0.6)]),
		"thud": Synth.mix([Synth.tone(95, 45, 0.2, 0.6), Synth.hiss(0.14, 0.4, 0.75), Synth.after(Synth.hiss(0.05, 0.1, 0.1), Synth.hiss(0.08, 0.15, 0.2), 0.07)]),
		"oops": Synth.tone(620, 260, 0.3, 0.25, "triangle"),
		"flop": Synth.mix([Synth.tone(80, 40, 0.3, 0.7), Synth.hiss(0.3, 0.5, 0.8), Synth.after(Synth.hiss(0.02, 0.2, 0.0), Synth.hiss(0.2, 0.2, 0.1), 0.05)]),
		"bump": Synth.tone(160, 90, 0.08, 0.3),
		"pop": Synth.tone(400, 800, 0.1, 0.25, "square"),
		"twang": Synth.mix([Synth.tone(180, 140, 0.35, 0.3, "saw"), Synth.tone(182, 141, 0.35, 0.2, "saw")]),
		"bonk": Synth.mix([Synth.tone(240, 110, 0.12, 0.6, "triangle"), Synth.hiss(0.06, 0.4, 0.2)]),
		"crash": Synth.mix([Synth.hiss(0.4, 0.6, 0.45), Synth.tone(120, 45, 0.25, 0.6), Synth.after(Synth.hiss(0.1, 0.3, 0.1), Synth.hiss(0.15, 0.3, 0.2), 0.12)]),
		"elbow": Synth.mix([Synth.tone(200, 70, 0.12, 0.7), Synth.hiss(0.07, 0.5, 0.25)]),
		"peep": Synth.after(Synth.tone(900, 1100, 0.06, 0.12), Synth.tone(1100, 900, 0.06, 0.12), 0.08),
		"squawk": Synth.mix([Synth.tone(700, 420, 0.32, 0.35, "saw"), Synth.tone(1040, 600, 0.3, 0.2, "square"), Synth.hiss(0.25, 0.2, 0.0)]),
		"ribbon": Synth.mix([Synth.hiss(0.05, 0.6, 0.0), Synth.tone(1500, 600, 0.12, 0.3, "triangle")]),
		"coin": Synth.after(Synth.tone(988, 988, 0.12, 0.3, "square"), Synth.tone(1319, 1319, 0.4, 0.3, "square"), 0.08),
		"count": Synth.tone(660, 660, 0.14, 0.3, "square"),
		"go": Synth.mix([Synth.tone(2100, 2000, 0.45, 0.3, "square"), Synth.tone(2140, 2050, 0.45, 0.2, "square")]),
		"bell": Synth.mix([Synth.tone(880, 878, 1.2, 0.35), Synth.tone(2217, 2210, 0.7, 0.2), Synth.tone(3520, 3500, 0.3, 0.1)]),
		"cheer": Synth.mix([Synth.hiss(1.1, 0.25, 0.3), Synth.tone(520, 780, 0.5, 0.15, "triangle")]),
	}

func _shape(c: CanvasItem, pts: PackedVector2Array, col: Color, w := 3.0) -> void:
	Kit.shape(c, pts, col, w)
