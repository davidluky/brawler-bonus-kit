extends "res://kit/piece.gd"
## FISH MARKET. Santos, the fish market by the quay, just after the boats came in. One stall at each end of the street,
## each with its seller, its tiled counter and its bed of crushed ice. The sellers throw the fish over the street to the
## other stall, but their throws are too short: every fish flies flat at one height and runs out of strength over the
## middle of the street. A black and white street cat sits exactly where the next fish will run out, and waits.
##
## 0-2 s   The left seller steps to a lane, lifts a sardine high over the shoulder (or low by the knee) and throws.
##         The fish flies flat, wriggling and dripping. The cat walks under the place where it will tire and looks up.
## Hit     Stand on its path facing the way it goes, let it pass and hit it on: a punch for a high fish, a kick for a
##         low one. The game stops 3 ticks, the fish flashes white, leans away, stretches and shoots on to the far stall,
##         arcs onto the ice and slaps down: chips of ice fly, the seller ducks, the fish flops once more and lies there.
##         Hit it the wrong way and it flies back to the seller who threw it, who catches it and throws it again later.
## Missed  A fish that tires wriggles hard for a moment, then drops to the cobbles and flops. The cat dashes and
##         pounces (often catching it before it lands), trots off to the side and eats it.
## 0-8 s   One fish at a time, the sellers take turns, one lane in the middle of the street.
## 8 s     Bell, "FASTER!": three lanes, faster fish, and white ice boxes shoved along the wet street. Let them pass: a
##         box knocks a fighter aside, a kick breaks it (ice cubes everywhere, the seller holds their head, -50).
##         The cat jumps on a passing box and rides it like a queen.
## 15 s    Bell again: faster still, more in the air at once.
## 20.5 s  Ship horn, "TUNA!": the left seller heaves a huge tuna overhead, legs shaking.
## 22 s    The tuna flies slowly at waist height. It needs two hits (two fighters, or one fighter twice).
## 23-26 s The second hit sends it to the right stall: the counter bounces, a cloud of ice, 1000 points, everybody cheers,
##         and the cat leaps onto the tuna on the counter and sits on it as if it caught it herself. If the tuna is
##         missed, it thuds on the street and the cat sits on that instead.
## Points  100 for each fish that reaches its stall, 300 more when three of the same kind land in a row on one stall
##         (the three little fish under its awning fill up), 100 for each hit on the tuna and 1000 when it lands.

const PLAY := 27 * 60
const ENDING := 180
const STEP2 := 8 * 60
const STEP3 := 15 * 60
const LAST_CUE := 1150
const TUNA_CALL := 1230
const TUNA_GO := 1310
const HIGH := 148.0
const LOW := 80.0
const TUNA_Z := 108.0
const DEPTHS := [398.0, 430.0, 462.0]
const SELL_X := [150.0, 810.0]
const HAND_X := [176.0, 784.0]
const EDGE := [166.0, 794.0]
const STALL := [[0.0, 122.0], [838.0, 960.0]]
const TOP_Z := 82.0
const C_FRONT := 480.0
const C_BACK := 402.0
const MIN_X := 214.0
const MAX_X := 746.0
const SPEED := [2.5, 3.1, 3.7]
const WIND := [34, 30, 26]
const GAP := [40, 76, 60]
const LAND_T := 16
const SPOTS := [[0.5, 0.25], [0.22, 0.55], [0.78, 0.6], [0.5, 0.85], [0.25, 0.15], [0.75, 0.2], [0.45, 0.5], [0.2, 0.88], [0.8, 0.9]]
const PROFILE := [0.5, 0.9, 1.0, 0.88, 0.64, 0.4, 0.2]
const KINDS := {
	"sardine": {"len": 58.0, "thick": 0.16, "back": Color("2c5c9a"), "belly": Color("e6eef3"), "mid": Color("8fb8e0"), "fin": Color("3a6aa2")},
	"snapper": {"len": 64.0, "thick": 0.26, "back": Color("cf3a4c"), "belly": Color("f8bba8"), "mid": Color("ef7d7d"), "fin": Color("b02a40")},
	"croaker": {"len": 66.0, "thick": 0.21, "back": Color("8c7840"), "belly": Color("f3e4b2"), "mid": Color("d0ad5c"), "fin": Color("6e5a2c")},
	"tuna": {"len": 176.0, "thick": 0.25, "back": Color("1f2d55"), "belly": Color("d9dee8"), "mid": Color("5b6f9e"), "fin": Color("e8b83a")},
}
const ORDER := ["sardine", "snapper", "croaker"]
const TEAL := Color("1f8c8a")
const CREAM := Color("f1e6c8")
const CORAL := Color("e86a4a")
const ICE := Color("dff1fa")
const TILE := Color("2f5fb0")
const GOLD := Color("ffd23f")
const CAT := 1.22      # the cat is drawn a little larger than life: she is the star
const AIR := 1.25      # and so are the fish in the air

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Fish market", "city": "santos", "seconds": 27}

func start() -> void:
	s.fish = []
	s.boxes = []
	s.bits = []
	s.pops = []
	s.piles = [[], []]
	s.chain = [{"kind": "", "n": 0}, {"kind": "", "n": 0}]
	s.trio = [-999, -999]
	s.bump = [-999, -999]   # tick when something landed on each counter
	s.sellers = []
	for i in 2:
		s.sellers.append({"x": SELL_X[i], "y": 430.0, "ty": 430.0, "st": "idle", "t": 0, "kind": "", "high": true, "again": "", "sorry": false})
	s.queue = [{"kind": "sardine", "left": 3}, {"kind": "snapper", "left": 3}]
	s.cue = 30
	s.turn = 0
	s.step = 0
	s.stepped = -999
	s.tuna = ""
	s.over = 0
	s.party = false
	s.lead = rand_int(0, 1)   # who gets it when both hit the same thing on the same tick; then it is the other one's turn
	s.won = false
	s.hold = 0
	s.shake = 0.0
	s.ids = 0
	s.cat = {"x": 470.0, "y": 474.0, "z": 0.0, "vx": 0.0, "vy": 0.0, "vz": 0.0, "st": "sit", "t": 0, "dir": -1,
		"aim": -1, "ride": -1, "carry": "", "puff": 0.0, "next": "", "lt": 0, "lz": 0.0, "seen": {}}
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		h.x = 330.0 if i == 0 else 620.0
		h.y = 430.0 if s.players == 1 else (420.0 if i == 0 else 444.0)
		h.dir = 1 if i == 0 else -1
	for d in 2:   # a few fish already lie on the ice: the counters are open for business
		for k in 3:
			s.piles[d].append({"kind": ORDER[(k + d) % 3], "slot": k + 4, "t": -999})

# ---------------------------------------------------------------- rules

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 54)
	s.shake *= 0.86
	if s.hold > 0:   # the whole street stands still for a moment: that is the weight of a hit
		s.hold -= 1
		return
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		Hero.step(h, inputs[i] if s.over == 0 else 0)
		h.x = clampf(h.x, MIN_X, MAX_X)
	if s.over > 0 and not s.party and s.t >= s.over + 14:   # never "==": the freeze of a blow can skip a tick
		s.party = true
		for h in s.heroes:
			Hero.cheer(h)
		for sl in s.sellers:
			_pose(sl, "cheer")
	_pace()
	_sellers()
	_fly()
	_boxes()
	_hits()
	_cat()
	_bits()
	if s.over == 0 and s.t >= PLAY:
		s.over = s.t

func finished() -> bool:
	return s.over > 0 and s.t >= s.over + ENDING

func _pose(sl: Dictionary, st: String) -> void:
	sl.st = st
	sl.t = 0

func _pace() -> void:
	var want := 0 if s.t < STEP2 else (1 if s.t < STEP3 else 2)
	if want != s.step:
		s.step = want
		s.stepped = s.t
		play("bell")
		for sl in s.sellers:
			if sl.st == "idle":
				_pose(sl, "clap")
	if s.tuna == "" and s.t >= TUNA_CALL:
		play("horn")
		s.tuna = "heave"
		var sl: Dictionary = s.sellers[0]
		sl.ty = 430.0
		_pose(sl, "heave")
	var busy := false
	for f in s.fish:
		busy = busy or f.st in ["fly", "tire"]
	if s.t < LAST_CUE and s.t >= s.cue and not (s.step == 0 and busy):   # at first, one fish at a time
		var i: int = s.turn
		var sl: Dictionary = s.sellers[i]
		if sl.st in ["idle", "catch", "clap", "stop", "call"]:
			_plan(i)
			s.turn = 1 - i
			s.cue = s.t + GAP[s.step]
		else:
			s.turn = 1 - i
			s.cue = s.t + 8

func _plan(i: int) -> void:
	var sl: Dictionary = s.sellers[i]
	var box: bool = s.step > 0 and sl.again == "" and rand_int(1, 100) <= (24 if s.step == 1 else 30)
	sl.ty = 430.0 if s.step == 0 else float(DEPTHS[rand_int(0, 2)])
	sl.high = rand_int(0, 1) == 0
	if box:
		sl.kind = "box"
	elif sl.again != "":
		sl.kind = sl.again
		sl.again = ""
	else:
		var q: Dictionary = s.queue[i]
		if q.left <= 0:
			var k: String = q.kind
			while k == q.kind:
				k = ORDER[rand_int(0, 2)]
			q.kind = k
			q.left = 3
		sl.kind = q.kind
		q.left -= 1
	_pose(sl, "step")

func _sellers() -> void:
	for i in 2:
		var sl: Dictionary = s.sellers[i]
		sl.t += 1
		var coming := false   # a fish is flying toward this stall: the seller waves for it
		for f in s.fish:
			coming = coming or f.st in ["fly", "tire", "sent"] and f.dir == (-1 if i == 0 else 1) and f.from != i
		if sl.st == "idle" and coming:
			_pose(sl, "call")
		elif sl.st == "call" and not coming:
			_pose(sl, "idle")
		match sl.st:
			"step":
				var dy: float = sl.ty - sl.y
				sl.y += clampf(dy, -2.6, 2.6)
				if absf(dy) < 0.5:
					_pose(sl, "wind")
					if sl.kind == "box":
						s.ids += 1
						s.boxes.append({"id": s.ids, "x": SELL_X[i] + (40.0 if i == 0 else -40.0), "y": sl.y + 2.0,
							"dir": 1 if i == 0 else -1, "v": 0.0, "st": "ready", "t": 0, "seen": {}})
			"wind":
				if sl.t >= WIND[s.step]:
					if sl.kind == "box":
						for bx in s.boxes:
							if bx.st == "ready" and bx.dir == (1 if i == 0 else -1):
								bx.st = "slide"
								bx.v = 4.4
								bx.t = 0
						play("scrape")
						_pose(sl, "shove")
					else:
						_throw(i, sl.kind, sl.y, HIGH if sl.high else LOW, SPEED[s.step])
						play("whoosh")
						_pose(sl, "throw")
			"throw", "shove", "clap", "stop":
				if sl.t >= 18:
					_pose(sl, "sad" if sl.sorry else "idle")   # a crate broke while this one was busy: now the sorrow
					sl.sorry = false
			"catch", "sad":
				if sl.t >= 26:
					_pose(sl, "idle")
			"heave":
				sl.y += clampf(sl.ty - sl.y, -2.6, 2.6)
				if s.t >= TUNA_GO:
					_throw(0, "tuna", 430.0, TUNA_Z, 2.0)
					s.tuna = "fly"
					play("whoosh")
					play("heave")
					_pose(sl, "throw_big")
			"throw_big":
				if sl.t >= 30:
					_pose(sl, "idle")
			"cheer":   # they come out into the street to celebrate with everybody
				var to: float = SELL_X[i] + (80.0 if i == 0 else -96.0)
				sl.x += clampf(to - sl.x, -2.2, 2.2)
				sl.y += clampf(462.0 - sl.y, -1.5, 1.5)

func _throw(i: int, kind: String, y: float, z: float, v: float) -> void:
	s.ids += 1
	var dir := 1 if i == 0 else -1
	var reach: float = 640.0 if kind == "tuna" else rand_float([480.0, 450.0, 420.0][s.step], [630.0, 610.0, 590.0][s.step])
	s.fish.append({"id": s.ids, "kind": kind, "from": i, "dir": dir, "x": HAND_X[i], "y": y, "z": z, "v": v,
		"tire": reach if dir == 1 else 960.0 - reach, "st": "fly", "t": 0, "hit": 0, "lean": 0.0, "hp": 2 if kind == "tuna" else 1,
		"by": [], "seen": {}, "vz": 0.0, "sx": 0.0, "sy": 0.0, "sz": 0.0, "lx": 0.0, "ly": 0.0, "lz": 0.0, "slot": -1})

## Where a fish lies on the ice of stall d, for the slot-th fish that landed there.
func _spot(d: int, slot: int) -> Vector3:
	var at: Array = SPOTS[slot % SPOTS.size()]
	var x0: float = STALL[d][0]
	var x1: float = STALL[d][1]
	var layer := slot / SPOTS.size()
	return Vector3(lerpf(x0 + 26.0, x1 - 26.0, at[0]), lerpf(C_BACK + 10.0, C_FRONT - 8.0, at[1]), TOP_Z + 4.0 + 5.0 * mini(layer, 4))

func _fly() -> void:
	var keep := []
	for f in s.fish:
		f.t += 1
		f.hit = maxi(f.hit - 1, 0)
		f.lean *= 0.88
		match f.st:
			"fly", "tire":
				f.x += f.dir * f.v
				if f.st == "fly" and (f.x - f.tire) * f.dir >= 0.0:
					f.st = "tire"
					f.t = 0
				elif f.st == "tire":
					f.v *= 0.985
					if f.t >= 26:
						f.st = "drop"
						f.t = 0
						f.vz = 0.0
						if f.kind != "tuna":
							s.chain[1 if f.dir > 0 else 0] = {"kind": "", "n": 0}
			"drop":
				f.x += f.dir * f.v * 0.55
				f.vz -= 0.55
				f.z += f.vz
				var low := 14.0 if f.kind == "tuna" else 6.0
				if f.z <= low:
					f.z = low
					f.st = "ground"
					f.t = 0
					play("flop")
					_spray(f.x, f.y, 2.0, 10 if f.kind == "tuna" else 5, "drop", 0.0)
					if f.kind == "tuna":
						play("boom")
						s.shake = 12.0
						s.tuna = "dropped"
						if s.over == 0:
							s.over = s.t
			"sent":   # shoots off fast and settles to a cruise
				f.x += f.dir * f.v
				f.v = maxf(f.v * 0.97, 7.0 if f.kind == "tuna" else 8.5)
				var d := 1 if f.dir > 0 else 0
				if (f.x - EDGE[d]) * f.dir >= 0.0:
					_land(f, d)
			"land":
				if f.t >= (10 if f.slot < 0 else LAND_T):
					_arrive(f)
					continue
			"ground":
				if f.t > 420 and f.kind != "tuna":
					continue
			"gone":
				continue
		keep.append(f)
	s.fish = keep

func _land(f: Dictionary, d: int) -> void:
	f.st = "land"
	f.t = 0
	f.sx = f.x
	f.sy = f.y
	f.sz = f.z
	var sl: Dictionary = s.sellers[d]
	if d == f.from:   # it came back: the seller catches it
		f.slot = -1
		f.lx = SELL_X[d] + (14.0 if d == 0 else -14.0)
		f.ly = sl.y
		f.lz = 130.0
	elif f.kind == "tuna":
		f.slot = 0
		f.lx = (STALL[d][0] + STALL[d][1]) * 0.5 + 6.0
		f.ly = 446.0
		f.lz = TOP_Z + 10.0
	else:
		f.slot = s.piles[d].size() + 4
		var p := _spot(d, f.slot)
		f.lx = p.x
		f.ly = p.y
		f.lz = p.z
	if sl.st in ["idle", "clap", "stop", "throw", "shove", "sad", "throw_big", "call"]:
		_pose(sl, "catch")

func _arrive(f: Dictionary) -> void:
	var d := 1 if f.dir > 0 else 0
	if f.slot < 0:
		if f.kind != "tuna":
			s.sellers[d].again = f.kind
		play("catch")
		return
	s.bump[d] = s.t
	var who: int = f.by[f.by.size() - 1] if not f.by.is_empty() else 0
	if f.kind == "tuna":
		s.piles[d].append({"kind": "tuna", "slot": -1, "t": s.t})
		s.won = true
		s.tuna = "done"
		s.over = s.t
		var hitters := []
		for k in f.by:
			if not k in hitters:
				hitters.append(k)
		for k in hitters:
			s.score[k] += 1000 / hitters.size()
		s.hold = 6
		s.shake = 16.0
		play("boom")
		play("slap")
		play("cheer")
		_spray(f.lx, f.ly, f.lz, 34, "ice", 0.0)
		s.pops.append({"x": f.lx - 40.0, "y": f.ly - f.lz - 70.0, "t": 0, "text": "1000", "size": 52, "gold": true})
		return
	s.piles[d].append({"kind": f.kind, "slot": f.slot, "t": s.t})
	s.score[who] += 100
	play("slap")
	s.shake = maxf(s.shake, 3.0)
	_spray(f.lx, f.ly, f.lz, 14, "ice", 0.0)
	_spray(f.lx, f.ly, f.lz, 4, "drop", 0.0)
	var ch: Dictionary = s.chain[d]
	if ch.kind == f.kind:
		ch.n += 1
	else:
		ch.kind = f.kind
		ch.n = 1
	var cx: float = (STALL[d][0] + STALL[d][1]) * 0.5
	if ch.n >= 3:
		s.score[who] += 300
		s.trio[d] = s.t
		ch.n = 0
		ch.kind = ""
		play("chime")
		s.pops.append({"x": cx, "y": 118.0, "t": 0, "text": "x3!", "size": 40, "gold": true})
		s.pops.append({"x": cx, "y": 250.0, "t": -8, "text": "400", "size": 28, "gold": true})
	else:
		s.pops.append({"x": cx, "y": f.ly - f.lz - 34.0, "t": 0, "text": "100", "size": 24, "gold": false})

func _boxes() -> void:
	var keep := []
	for bx in s.boxes:
		bx.t += 1
		match bx.st:
			"slide":
				var end: float = 770.0 if bx.dir > 0 else 190.0
				var left: float = (end - bx.x) * bx.dir
				if left < 80.0:
					bx.v = maxf(bx.v * 0.93, 1.0)
				bx.x += bx.dir * bx.v
				if left <= 0.0:
					bx.st = "stopped"
					bx.t = 0
					var sl: Dictionary = s.sellers[1 if bx.dir > 0 else 0]
					if sl.st == "idle":
						_pose(sl, "stop")
				for h in s.heroes:
					if absf(h.x - bx.x) < 40.0 and absf(h.y - bx.y) < 20.0 and h.z < 36.0:
						if Hero.hurt(h, 0, bx.x - bx.dir * 30.0) == "hit":
							play("bump")
							_spray(h.x, h.y, 4.0, 4, "drop", bx.dir)
			"stopped":
				if bx.t > 26:
					continue
			"broken":
				if bx.t > 44:
					continue
		keep.append(bx)
	s.boxes = keep

func _hits() -> void:
	var taken := []   # what was already hit on this very tick, by the one whose turn it is
	var shared := false
	for i in s.players:
		var h: Dictionary = s.heroes[(i + int(s.lead)) % int(s.players)]
		var b: Dictionary = Hero.blow(h)
		if b.is_empty() or h.get("spent", -1) == h.swing:
			continue
		var done := false
		for f in s.fish:
			var late: bool = f.id in taken and f.st == "sent"
			if not (f.st in ["fly", "tire"] or late) or not _on_fish(h, b, f):
				continue
			h.spent = h.swing
			if late:   # his friend was given it: the next one is his
				shared = true
			else:
				f.seen["swing%d" % h.slot] = h.swing
				taken.append(f.id)
				_strike(f, h)
			done = true
			break
		if done or b.kind == "punch":
			continue
		for bx in s.boxes:
			var late: bool = bx.id in taken
			if not (bx.st == "slide" or late) or absf(bx.y - h.y) > Kit.LANE:
				continue
			var ahead: float = (bx.x - h.x) * h.dir
			if ahead < -32.0 or ahead - 32.0 > b.reach - 30.0:
				continue
			h.spent = h.swing
			if late:
				shared = true
			else:
				taken.append(bx.id)
				_crack(bx, h)
			break
	if shared:
		s.lead = 1 - int(s.lead)

## Does this blow reach this fish? A punch is for the high ones, a kick for the low ones, anything for the tuna.
func _on_fish(h: Dictionary, b: Dictionary, f: Dictionary) -> bool:
	var tuna: bool = f.kind == "tuna"
	if not tuna and (b.kind == "punch" and f.z < 120.0 or b.kind == "kick" and f.z > 120.0):
		return false
	if absf(f.y - h.y) > Kit.LANE or f.seen.get("swing%d" % h.slot, -1) == h.swing:
		return false
	var half := 82.0 if tuna else 26.0
	var ahead: float = (f.x - h.x) * h.dir
	return ahead >= (-half if tuna else 18.0) and ahead - half <= b.reach - 30.0

func _strike(f: Dictionary, h: Dictionary) -> void:
	var with_it: bool = int(h.dir) == int(f.dir)
	f.hit = 7
	s.hold = 3
	s.shake = maxf(s.shake, 3.0)
	play("smack")
	_spray(f.x, f.y, f.z, 7, "drop", h.dir)
	s.pops.append({"x": f.x - h.dir * 10.0, "y": f.y - f.z, "t": 0, "text": "", "size": 0, "gold": false})
	if f.kind == "tuna":
		s.hold = 5
		s.shake = 9.0
		if not with_it:
			f.lean = -0.25
			play("bonk")
			return
		f.hp -= 1
		f.by.append(h.slot)
		f.lean = 0.35
		f.x += f.dir * 12.0
		s.score[h.slot] += 100
		s.pops.append({"x": f.x, "y": f.y - f.z - 70.0, "t": 0, "text": "100", "size": 26, "gold": false})
		if f.hp <= 0:
			f.st = "sent"
			f.v = 10.0
			f.t = 0
			play("whoosh")
		return
	f.by.append(h.slot)
	f.dir = h.dir
	f.st = "sent"
	f.v = 14.0
	f.lean = 0.55
	f.t = 0

func _crack(bx: Dictionary, h: Dictionary) -> void:
	bx.st = "broken"
	bx.t = 0
	s.score[h.slot] = maxi(s.score[h.slot] - 50, 0)
	s.hold = 3
	s.shake = 6.0
	play("crunch")
	_spray(bx.x, bx.y, 24.0, 16, "cube", h.dir)
	_spray(bx.x, bx.y, 30.0, 10, "ice", h.dir)
	s.pops.append({"x": bx.x, "y": bx.y - 80.0, "t": 0, "text": "-50", "size": 24, "gold": false})
	var sl: Dictionary = s.sellers[1 if bx.dir > 0 else 0]
	if sl.st in ["step", "wind"]:   # the throw comes first, or a fish is lost and a crate waits in the street for ever
		sl.sorry = true
	elif not sl.st in ["heave", "throw_big", "cheer"]:
		_pose(sl, "sad")

func _spray(x: float, y: float, z: float, n: int, kind: String, push: float) -> void:
	for i in n:
		var big := kind == "cube"
		s.bits.append({"x": x + rand_float(-12, 12), "y": y + rand_float(-6, 6), "z": z + rand_float(0, 14), "t": 0,
			"vx": push * rand_float(1, 4) + rand_float(-3, 3), "vy": rand_float(-0.9, 0.9), "vz": rand_float(2.5, 7.5 if big else 6.0),
			"a": rand_float(0, 6), "va": rand_float(-0.3, 0.3), "kind": kind, "life": 46 if big else 30})
	if s.bits.size() > 110:
		s.bits = s.bits.slice(s.bits.size() - 110)

func _bits() -> void:
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.y += b.vy
		b.z += b.vz
		b.vz -= 0.5
		b.a += b.va
		var on_counter: bool = (b.x < STALL[0][1] or b.x > STALL[1][0]) and b.y > C_BACK and b.y < C_FRONT
		var floor_z := TOP_Z if on_counter else 0.0
		if b.z < floor_z and b.vz < 0.0:
			b.z = floor_z
			b.vz *= -0.3
			b.vx *= 0.5
			b.vy *= 0.5
			b.va *= 0.5
	s.bits = s.bits.filter(func(b): return b.t < b.life)

# ---------------------------------------------------------------- the cat: never hurt, always busy

func _find(list: Array, id: int) -> Dictionary:
	for one in list:
		if one.id == id:
			return one
	return {}

func _leap(c: Dictionary, to: Vector3, ticks: int, next: String) -> void:
	c.st = "leap"
	c.t = 0
	c.lt = ticks
	c.vx = (to.x - c.x) / ticks
	c.vy = (to.y - c.y) / ticks
	c.vz = (to.z - c.z + 0.3 * ticks * (ticks - 1)) / ticks
	c.lz = to.z
	c.next = next
	if absf(c.vx) > 0.3:
		c.dir = 1 if c.vx > 0.0 else -1

func _walk(c: Dictionary, to: Vector2, speed: float) -> bool:
	var d := to - Vector2(c.x, c.y)
	if d.length() <= speed:
		c.x = to.x
		c.y = to.y
		return true
	var m := d.normalized() * speed
	c.x += m.x
	c.y += m.y
	if absf(m.x) > 0.2:
		c.dir = 1 if m.x > 0.0 else -1
	return false

func _cat() -> void:
	var c: Dictionary = s.cat
	c.t += 1
	c.puff = maxf(c.puff - 0.025, 0.0)
	if s.over > 0 and c.st in ["sit", "walk", "dash", "run", "eat", "startle"] and c.z <= 0.0:
		c.carry = ""
		c.st = "to_tuna"
		c.t = 0
	match c.st:
		"sit", "walk":
			_cat_think(c)
		"dash":
			var f := _find(s.fish, c.aim)
			if f.is_empty() or not f.st in ["drop", "ground"]:
				c.st = "sit"
			else:
				var fall := 0.0
				if f.st == "drop":
					fall = sqrt(maxf(f.z, 0.0) / 0.275)
				var to := Vector2(clampf(f.x + f.dir * f.v * 0.55 * fall, 190.0, 770.0), clampf(f.y + 2.0, 362.0, 482.0))
				if Vector2(c.x, c.y).distance_to(to) < 64.0:
					_leap(c, Vector3(to.x, to.y, 0.0), 12, "grab")
				else:
					_walk(c, to, 4.6)
		"leap":
			c.x += c.vx
			c.y += c.vy
			c.z += c.vz
			c.vz -= 0.6
			if c.next == "grab":
				var f := _find(s.fish, c.aim)
				if not f.is_empty() and f.st in ["drop", "ground"] and absf(f.x - c.x) < 34.0 and absf(f.y - c.y) < 24.0 and f.z < c.z + 46.0:
					_take(c, f)
					return
			if c.t >= c.lt:
				c.z = c.lz
				c.vz = 0.0
				c.st = c.next if c.next != "grab" else "sit"
				c.t = 0
				if c.st == "throne":
					play("meow")
					c.dir = 1 if c.x < 480.0 else -1   # face the street, and the crowd
		"startle":
			c.z += c.vz
			c.vz -= 0.6
			if c.z <= 0.0:
				c.z = 0.0
				c.vz = 0.0
				c.st = "sit"
				c.t = 0
		"run":
			var to := Vector2(198.0 if c.x < 480.0 else 762.0, 366.0)
			if _walk(c, to, 3.6):
				c.st = "eat"
				c.t = 0
				c.dir = 1 if c.x < 480.0 else -1
		"eat":
			if c.t >= 96:
				c.carry = ""
				c.st = "sit"
				c.t = 0
		"ride":
			var bx := _find(s.boxes, c.ride)
			if bx.is_empty() or bx.st != "slide" or ((770.0 if bx.dir > 0 else 190.0) - bx.x) * bx.dir < 150.0:
				var x: float = c.x if bx.is_empty() else bx.x
				var back: float = 1.0 if bx.is_empty() else -float(bx.dir)
				var scared: bool = not bx.is_empty() and bx.st == "broken"
				_leap(c, Vector3(clampf(x + back * 46.0, 196.0, 764.0), clampf(c.y + 10.0, 364.0, 482.0), 0.0), 16, "sit")
				c.puff = 0.8 if scared else 0.0
			else:
				c.x = bx.x
				c.y = bx.y + 1.0
				c.z = 44.0
				c.dir = bx.dir
		"to_tuna":
			_to_tuna(c)
		"throne":
			pass
	if not c.st in ["leap", "ride", "to_tuna", "throne"]:
		c.x = clampf(c.x, 190.0, 770.0)
		c.y = clampf(c.y, 362.0, 482.0)

func _take(c: Dictionary, f: Dictionary) -> void:
	f.st = "gone"
	c.carry = f.kind
	c.st = "run"
	c.t = 0
	c.z = 0.0
	c.vz = 0.0
	play("meow")

func _cat_think(c: Dictionary) -> void:
	var me := Vector2(c.x, c.y)
	var prey := {}
	for f in s.fish:
		if f.kind != "tuna" and f.st in ["drop", "ground"] and (prey.is_empty() or me.distance_to(Vector2(f.x, f.y)) < me.distance_to(Vector2(prey.x, prey.y))):
			prey = f
	if not prey.is_empty():
		c.aim = prey.id
		c.st = "dash"
		c.t = 0
		return
	for h in s.heroes:
		if absf(h.x - c.x) < 62.0 and absf(h.y - c.y) < 30.0:
			var away := 1.0 if c.x >= h.x else -1.0
			var x: float = c.x + away * 96.0
			if x < 196.0 or x > 764.0:
				x = h.x - away * 96.0   # cornered: over the fighter
			var y: float = c.y + (18.0 if c.y < 430.0 else -18.0)
			_leap(c, Vector3(x, y, 0.0), 22 if absf(x - c.x) < 120.0 else 30, "sit")
			c.puff = 1.0
			play("hiss")
			return
	for bx in s.boxes:
		if bx.st != "slide" or absf(bx.y - c.y) > 26.0:
			continue
		var ahead: float = (c.x - bx.x) * bx.dir
		if ahead > 0.0 and ahead < 120.0:
			var room: float = ((770.0 if bx.dir > 0 else 190.0) - c.x) * bx.dir
			if room > 200.0:
				_leap(c, Vector3(bx.x + bx.dir * bx.v * 12.0, bx.y + 1.0, 44.0), 12, "ride")
				c.ride = bx.id
			else:
				c.st = "startle"
				c.vz = 7.5
				c.t = 0
			return
	for h in s.heroes:
		var key := "swing%d" % h.slot
		if not Hero.blow(h).is_empty() and absf(h.x - c.x) < 150.0 and absf(h.y - c.y) < 50.0 and c.seen.get(key, -1) != h.swing:
			c.seen[key] = h.swing
			c.st = "startle"
			c.vz = 5.5
			c.t = 0
			c.puff = 1.0
			return
	# sit exactly where the next fish will tire, and look up
	var goal := Vector2(480.0, 474.0)
	var soon := 1e9
	for f in s.fish:
		if f.st in ["fly", "tire"]:
			var left: float = (f.tire - f.x) * f.dir / maxf(f.v, 0.5)
			if left < soon:
				soon = left
				goal = Vector2(f.tire + f.dir * 46.0, f.y + 14.0)
	goal.x = clampf(goal.x, 196.0, 764.0)
	goal.y = clampf(goal.y, 364.0, 480.0)
	for h in s.heroes:   # not on a fighter's feet
		if absf(h.x - goal.x) < 70.0 and absf(h.y - goal.y) < 34.0:
			goal.y = clampf(h.y + (40.0 if h.y < 440.0 else -40.0), 364.0, 480.0)
	if me.distance_to(goal) > 12.0:
		if c.st != "walk":
			c.st = "walk"
			c.t = 0
		_walk(c, goal, 1.8)
	elif c.st != "sit":
		c.st = "sit"
		c.t = 0

func _to_tuna(c: Dictionary) -> void:
	var tuna := {}
	for f in s.fish:
		if f.kind == "tuna" and f.st == "ground":
			tuna = f
	var top: Vector3
	var near: Vector2
	if not tuna.is_empty():
		top = Vector3(tuna.x - tuna.dir * 6.0, tuna.y + 1.0, 50.0)
		near = Vector2(top.x - 86.0 * (1.0 if c.x < top.x else -1.0), top.y + 4.0)
	elif s.won:
		var at := Vector2((STALL[1][0] + STALL[1][1]) * 0.5, 446.0)
		top = Vector3(at.x - 4.0, at.y + 1.0, TOP_Z + 50.0)
		near = Vector2(754.0, 452.0)
	else:
		c.st = "sit"
		return
	if c.t < 8:   # ears up, a look at the prize
		c.dir = 1 if top.x > c.x else -1
		return
	if _walk(c, near, 9.0):
		_leap(c, top, 18, "throne")

# ---------------------------------------------------------------- the bot

func _cost(h: Dictionary, f: Dictionary, shift: float) -> Array:
	var d: float = f.dir
	var v: float = maxf(f.v, 0.5)
	var stop: float = f.tire + d * v * 20.0
	var y_time: float = maxf(absf(f.y - h.y) - 22.0, 0.0) / 2.6
	var here: float = h.x
	if (here - f.x) * d > -96.0 and (stop - here) * d > -60.0 and y_time < (here - f.x) * d / v + 10.0:
		return [maxf((here - f.x) * d / v, 0.0), clampf(here, MIN_X, MAX_X)]   # already on its path: wait for it
	var sx: float = f.x + d * (60.0 + shift)
	while (stop - sx) * d > 30.0:
		var cx := clampf(sx, MIN_X, MAX_X)
		var fish_t: float = (cx - f.x) * d / v
		var hero_t: float = maxf(absf(cx - h.x) / 3.5, y_time) + 8.0
		if absf(cx - sx) < 1.0 and hero_t < fish_t:
			return [fish_t, cx]
		sx += d * 22.0
	return [1e9, 0.0]

func _choice(p: int) -> Array:
	var best := [1e9, 0.0, {}]
	for f in s.fish:
		if not f.st in ["fly", "tire"]:
			continue
		var tuna: bool = f.kind == "tuna"
		var r := _cost(s.heroes[p], f, 0.0)
		if s.players > 1 and not tuna:   # leave it to the partner who gets there sooner
			var other := _cost(s.heroes[1 - p], f, 0.0)
			if other[0] < r[0] or other[0] == r[0] and p == 1:
				continue
		if r[0] < best[0]:
			best = [r[0], r[1], f]
	return best

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	if s.over > 0 or h.st in ["hurt", "punch", "kick", "jump", "cheer"]:
		return 0
	var out := 0
	for bx in s.boxes:   # an ice box coming along the street: out of its way
		if bx.st != "slide" or absf(bx.y - h.y) > 30.0:
			continue
		var rel: float = (h.x - bx.x) * bx.dir
		if rel > 0.0 and rel < 150.0:
			if rel < 64.0:
				return Kit.JUMP
			return Kit.UP if h.y > 430.0 else Kit.DOWN
	var pick := _choice(p)
	var f: Dictionary = pick[2]
	if f.is_empty():
		var home := Vector2(360.0 if p == 0 else 600.0, 430.0)
		if absf(home.x - h.x) > 8.0:
			out |= Kit.RIGHT if home.x > h.x else Kit.LEFT
		if absf(home.y - h.y) > 8.0:
			out |= Kit.DOWN if home.y > h.y else Kit.UP
		return out
	var d: int = f.dir
	var toward := Kit.RIGHT if d > 0 else Kit.LEFT
	var ty: float = f.y + (16.0 if f.kind != "tuna" else (0.0 if s.players == 1 else (-20.0 if p == 0 else 20.0)))   # beside its path, not in it
	var dy: float = ty - h.y
	if absf(dy) > 6.0:
		out |= Kit.DOWN if dy > 0.0 else Kit.UP
	var ahead: float = (f.x - h.x) * d
	var high: bool = f.kind == "tuna" or f.z > 120.0
	var tip: float = ahead + (6.0 if high else 11.5) * f.v
	if absf(f.y - h.y) <= 26.0 and int(h.dir) == d and tip > (8.0 if f.kind == "tuna" else 34.0) and tip < 100.0:
		if s.t % 3 == p:
			return Kit.PUNCH if high else Kit.KICK
		return out
	if ahead < -30.0:
		var goal: float = pick[1]
		if f.kind == "tuna" and s.players > 1 and p == 1:   # the partner waits a step further on
			goal = clampf(s.heroes[0].x + d * 120.0, MIN_X, MAX_X)
		var dx: float = goal - h.x
		if absf(dx) > 24.0:
			out |= Kit.RIGHT if dx > 0.0 else Kit.LEFT
		elif int(h.dir) != d or dx * d > 8.0:
			out |= toward
	elif ahead > 70.0 or int(h.dir) != d:
		out |= toward
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var jolt: Vector2 = Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * s.shake * 0.5
	for d in 2:
		_stall(c, d, jolt)
	var order := []
	for h in s.heroes:
		order.append([h.y, 0, h])
	for i in 2:
		order.append([s.sellers[i].y - 0.5, 1, i])
	order.append([s.cat.y + (2.0 if s.cat.st == "ride" else 0.3), 2, s.cat])
	for f in s.fish:
		if f.st == "land" or f.st == "gone":
			continue
		order.append([f.y + (-0.5 if f.st == "ground" else 0.2), 3, f])
	for bx in s.boxes:
		order.append([bx.y + 0.1, 4, bx])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for one in order:
		match one[1]:
			0:
				Hero.draw(c, one[2], s.t)
			1:
				_seller(c, one[2])
			2:
				_cat_draw(c, one[2])
			3:
				_fish_in_air(c, one[2], jolt)
			4:
				_box(c, one[2])
	for f in s.fish:
		if f.st == "land":
			_fish_in_air(c, f, jolt)
	for b in s.bits:
		_bit(c, b)
	for p in s.pops:
		if p.t < 0:
			continue
		if p.text == "":
			Kit.burst(c, Vector2(p.x, p.y), p.t, 34.0, Color("bfe8ff"), int(p.x))
			continue
		var up := Kit.ease_out(Kit.span(p.t, 0, 14))
		var grow := Kit.overshoot(Kit.span(p.t, 0, 10))
		if p.gold:
			Kit.burst(c, Vector2(p.x, p.y), p.t, p.size * 1.4, GOLD, int(p.x) + 3)
		c.draw_set_transform(Vector2(p.x, p.y - 30.0 * up), 0.0, Vector2(grow, grow))
		var col := GOLD if p.gold else (Color("ff7a6a") if p.text.begins_with("-") else Color.WHITE)
		Kit.text(c, p.text, Vector2.ZERO, p.size, Color(col, 1.0 - Kit.span(p.t, 40, 54)))
		c.draw_set_transform(Vector2.ZERO)
	_shouts(c)

func _shouts(c: CanvasItem) -> void:
	var words := ""
	var since := 999
	if s.t - s.stepped < 60:
		words = "FASTER!"
		since = s.t - s.stepped
	if s.t >= TUNA_CALL and s.t < TUNA_CALL + 70:
		words = "TUNA!"
		since = s.t - TUNA_CALL
	if words == "":
		return
	var u := Kit.overshoot(Kit.span(since, 0, 14))
	var fade := 1.0 - Kit.span(since, 46, 60 if words != "TUNA!" else 70)
	c.draw_set_transform(Vector2(480, 132), sin(since * 0.3) * 0.04, Vector2(u, u))
	Kit.text(c, words, Vector2.ZERO, 60, Color(GOLD, fade))
	c.draw_set_transform(Vector2.ZERO)

## A seller's market stall: poles, a striped awning, a tiled counter with a bed of crushed ice and the fish on it.
func _stall(c: CanvasItem, d: int, jolt: Vector2) -> void:
	var x0: float = STALL[d][0]
	var x1: float = STALL[d][1]
	var out := 1.0 if d == 0 else -1.0
	var hop := Kit.swell(Kit.span(s.t - s.bump[d], 0, 9)) * (9.0 if s.tuna == "done" and d == 1 else 3.0)
	var top := C_BACK - TOP_Z
	var front := C_FRONT - TOP_Z
	# back poles, behind the counter
	for px in [x0 + 10.0, x1 - 10.0]:
		Kit.limb(c, Vector2(px, top + 4.0), Vector2(px, 188.0), 4, 4, Color("6b5b4b"), 2.5)
	# counter front: blue and white tiles under a steel rim
	var face := Rect2(x0 - 4.0, front, x1 - x0 + 8.0, C_FRONT - front)
	Kit.box(c, face, Color("f4f1e8"))
	var cols := 4
	var w := face.size.x / cols
	var rows := 3
	var hgt := face.size.y / rows
	for i in cols:
		for j in rows:
			var o := Vector2(face.position.x + (i + 0.5) * w, face.position.y + (j + 0.5) * hgt)
			var r := minf(w, hgt) * 0.36
			c.draw_colored_polygon(PackedVector2Array([o + Vector2(0, -r), o + Vector2(r, 0), o + Vector2(0, r), o + Vector2(-r, 0)]), TILE)
			c.draw_circle(o, r * 0.32, Color("f4f1e8"))
	for i in cols + 1:
		c.draw_line(Vector2(face.position.x + i * w, front), Vector2(face.position.x + i * w, C_FRONT), Color("9fb1c9"), 1.5)
	for j in rows + 1:
		c.draw_line(Vector2(face.position.x, front + j * hgt), Vector2(face.end.x, front + j * hgt), Color("9fb1c9"), 1.5)
	c.draw_rect(Rect2(face.position.x, C_FRONT - 7.0, face.size.x, 7.0), Color("3d4a5c"))
	# the ice bed, a low mound with chunks, jumps a little when something lands on it
	var lift := Vector2(0, -hop) + jolt * 0.3
	var mound := PackedVector2Array()
	mound.append(Vector2(x0 - 4.0, front + 2.0) + lift)
	for i in 9:
		var u := i / 8.0
		mound.append(Vector2(lerpf(x0 - 2.0, x1 + 2.0, u), top - 6.0 - 10.0 * Kit.swell(u) - 4.0 * Kit.noise(i + d * 20)) + lift)
	mound.append(Vector2(x1 + 4.0, front + 2.0) + lift)
	Kit.shape(c, mound, ICE.darkened(0.08))
	for i in 22:
		var n := i * 7 + d * 101
		var at := Vector2(lerpf(x0 + 6.0, x1 - 6.0, Kit.noise(n)), lerpf(top + 2.0, front - 4.0, Kit.noise(n + 1))) + lift
		var r := 3.0 + 4.0 * Kit.noise(n + 2)
		var a := Kit.noise(n + 3) * 3.0
		var pts := PackedVector2Array([at + Vector2(cos(a), sin(a)) * r, at + Vector2(cos(a + 2.1), sin(a + 2.1)) * r * 0.8, at + Vector2(cos(a + 4.0), sin(a + 4.0)) * r])
		c.draw_colored_polygon(pts, Color(1, 1, 1, 0.9) if i % 3 else Color("b8dcef"))
	c.draw_line(Vector2(x0 - 4.0, front + 1.0), Vector2(x1 + 4.0, front + 1.0), Color("3d4a5c"), 5.0)
	# the fish lying on the ice, newest on top
	var pile: Array = s.piles[d]
	for k in range(maxi(pile.size() - 9, 0), pile.size()):
		var e: Dictionary = pile[k]
		if e.kind == "tuna":
			continue
		var p := _spot(d, e.slot)
		var age: float = s.t - e.t
		var flop := Kit.swell(Kit.span(age, 6, 22)) * 8.0
		var sq := 0.28 * (1.0 - Kit.span(age, 0, 8))
		var side := 1 if Kit.noise(e.slot + d * 7) > 0.5 else -1
		_fish(c, e.kind, Vector2(p.x, p.y - p.z - flop) + lift, side, (Kit.noise(e.slot * 3 + d) - 0.5) * 0.5 + flop * 0.03, 2.0 + flop * 0.6, s.t * 0.05 + e.slot, sq, 0, 0.85, 3)
	for e in pile:
		if e.kind == "tuna":
			var age: float = s.t - e.t
			var sq := 0.3 * (1.0 - Kit.span(age, 0, 10))
			var flop := Kit.swell(Kit.span(age, 8, 26)) * 10.0
			var at := Vector2((x0 + x1) * 0.5 + 6.0, 446.0 - TOP_Z - 10.0 - flop) + lift
			Kit.shadow(c, Vector2(at.x, at.y + 14.0), 150.0)
			_fish(c, "tuna", at, -1, 0.04, 3.0 + flop * 0.5, s.t * 0.04, sq, 0, 0.82, 6)
	# front poles
	for px in [x0 + 8.0, x1 - 8.0]:
		Kit.limb(c, Vector2(px, C_FRONT), Vector2(px, 200.0), 4, 4, Color("7c6a56"), 2.5)
	# the awning, striped, with a scalloped edge and a string of lamps
	var ax0 := x0 - 14.0 if d == 0 else x0 - 26.0
	var ax1 := x1 + 26.0 if d == 0 else x1 + 14.0
	var flap := sin(s.t * 0.05 + d) * 2.0
	var roof := PackedVector2Array([Vector2(ax0, 150.0), Vector2(ax1 - 18.0, 150.0), Vector2(ax1, 204.0 + flap), Vector2(ax0, 204.0 + flap)])
	if d == 1:
		roof = PackedVector2Array([Vector2(ax0 + 18.0, 150.0), Vector2(ax1, 150.0), Vector2(ax1, 204.0 + flap), Vector2(ax0, 204.0 + flap)])
	Kit.shape(c, roof, CREAM)
	var stripes := 6
	for i in stripes:
		if i % 2 == 0:
			continue
		var u0 := float(i) / stripes
		var u1 := float(i + 1) / stripes
		var q := PackedVector2Array([roof[0].lerp(roof[1], u0), roof[0].lerp(roof[1], u1), roof[3].lerp(roof[2], u1), roof[3].lerp(roof[2], u0)])
		c.draw_colored_polygon(q, TEAL)
	var edge_n := 7
	for i in edge_n:
		var u := (i + 0.5) / edge_n
		var at := roof[3].lerp(roof[2], u)
		c.draw_circle(at + Vector2(0, 2), (ax1 - ax0) / edge_n * 0.5 + 2.5, Kit.INK)
		c.draw_circle(at + Vector2(0, 2), (ax1 - ax0) / edge_n * 0.5, TEAL if i % 2 else CORAL)
	c.draw_polyline(PackedVector2Array([roof[0], roof[1], roof[2], roof[3], roof[0]]), Kit.INK, 3.0)
	for i in 6:
		var at := Vector2(lerpf(ax0 + 10.0, ax1 - 10.0, i / 5.0), 214.0 + flap + 3.0 * Kit.swell(fposmod(i / 5.0 * 2.0, 1.0)))
		var lit := 0.6 + 0.4 * sin(s.t * 0.11 + i * 1.7)
		c.draw_circle(at, 4.5, Kit.INK)
		c.draw_circle(at, 3.0, Color(1.0, 0.85, 0.45).lerp(Color.WHITE, lit * 0.4))
	# a hanging scale over the ice
	var sx := x0 + 44.0 if d == 0 else x1 - 44.0
	var sw := sin(s.t * 0.04 + d * 2.0) * 0.06 + Kit.swell(Kit.span(s.t - s.bump[d], 0, 24)) * 0.12
	c.draw_set_transform(Vector2(sx, 204.0), sw, Vector2.ONE)
	c.draw_line(Vector2(0, 0), Vector2(0, 26), Kit.INK, 2.5)
	Kit.disc(c, Vector2(0, 38), 12, Color("d8d2c0"), 2.5)
	c.draw_line(Vector2(0, 38), Vector2(7, 32 - 6.0 * Kit.span(pile.size(), 3, 14)), Color("c43b2e"), 2)
	c.draw_line(Vector2(-12, 54), Vector2(0, 50), Kit.INK, 1.5)
	c.draw_line(Vector2(12, 54), Vector2(0, 50), Kit.INK, 1.5)
	c.draw_line(Vector2(0, 50), Vector2(0, 46), Kit.INK, 1.5)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-16, 54), Vector2(16, 54), Vector2(10, 61), Vector2(-10, 61)]), Color("a9b3ba"))
	c.draw_polyline(PackedVector2Array([Vector2(-16, 54), Vector2(16, 54), Vector2(10, 61), Vector2(-10, 61), Vector2(-16, 54)]), Kit.INK, 2)
	c.draw_set_transform(Vector2.ZERO)
	# three little fish under the awning count the same kind in a row
	var ch: Dictionary = s.chain[d]
	var glow := 1.0 - Kit.span(s.t - s.trio[d], 0, 40)
	for i in 3:
		var at := Vector2((x0 + x1) * 0.5 + (i - 1) * 30.0 + out * 6.0, 134.0)
		var full: bool = i < ch.n or glow > 0.0
		var col: Color = Color(0.1, 0.06, 0.14, 0.45)
		if glow > 0.0:
			col = GOLD.lerp(Color.WHITE, 0.5 * sin(s.t * 0.6) + 0.5)
			at.y -= 10.0 * Kit.swell(Kit.span(s.t - s.trio[d] - i * 3, 0, 14))
		elif full:
			col = KINDS[ch.kind].back
		_mini_fish(c, at, col, full)

func _mini_fish(c: CanvasItem, at: Vector2, col: Color, full: bool) -> void:
	c.draw_set_transform(at, 0.0, Vector2(1.0, 0.5))
	c.draw_circle(Vector2.ZERO, 12.0, Kit.INK)
	c.draw_circle(Vector2.ZERO, 9.5, col)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_colored_polygon(PackedVector2Array([at + Vector2(-9, 0), at + Vector2(-19, -7), at + Vector2(-19, 7)]), Kit.INK)
	c.draw_colored_polygon(PackedVector2Array([at + Vector2(-10, 0), at + Vector2(-17, -4.5), at + Vector2(-17, 4.5)]), col)
	if full:
		c.draw_circle(at + Vector2(6, -1), 1.8, Kit.INK)

## One fish. at: the middle of the body on the screen. dir: where the head points. lean: nose up. amp: how much it bends.
func _fish(c: CanvasItem, kind: String, at: Vector2, dir: int, lean: float, amp: float, phase: float, sq: float, flash: int, size: float, n: int) -> void:
	var k: Dictionary = KINDS[kind]
	var big: float = k.len * size
	var th: float = k.thick * big
	c.draw_set_transform(at, -lean * dir, Vector2(dir * (1.0 + sq), 1.0 - sq))
	var pts := []
	var rad := []
	for i in n + 1:
		var u := float(i) / n
		pts.append(Vector2(big * (0.5 - u), amp * sin(phase * 6.0 - u * 2.8) * (0.25 + u * u)))
		rad.append(th * float(PROFILE[mini(int(round(u * 6.0)), 6)]))
	var tail: Vector2 = pts[n]
	var back_dir: Vector2 = (tail - pts[n - 1]).normalized()
	var side := back_dir.orthogonal()
	var fin_l := th * (1.5 if kind == "tuna" else 1.1)
	var tip_a := tail + back_dir * fin_l * 0.75 + side * fin_l
	var tip_b := tail + back_dir * fin_l * 0.75 - side * fin_l
	var notch := tail + back_dir * fin_l * (0.2 if kind == "tuna" else 0.42)
	# ink first, then colour, so the body reads as one piece
	var top_fin := PackedVector2Array([pts[1] + Vector2(0, -rad[1] * 0.7), pts[2] + Vector2(-big * 0.05, -rad[2] * 1.75), pts[3] + Vector2(0, -rad[3] * 0.8)])
	_tri(c, top_fin, Kit.INK, 3.0)
	_tri(c, PackedVector2Array([tail, tip_a, notch]), Kit.INK, 3.0)
	_tri(c, PackedVector2Array([tail, notch, tip_b]), Kit.INK, 3.0)
	for i in n:
		_seg(c, pts[i], pts[i + 1], rad[i] + 3.0, rad[i + 1] + 3.0, Kit.INK)
	var pale := 1.0 if flash == 1 else (0.55 if flash == 2 else 0.0)
	var body: Color = k.back.lerp(Color.WHITE, pale)
	var belly: Color = k.belly.lerp(Color.WHITE, pale)
	var fin: Color = k.fin.lerp(Color.WHITE, pale)
	_tri(c, top_fin, fin, 0.0)
	_tri(c, PackedVector2Array([tail, tip_a, notch]), fin, 0.0)
	_tri(c, PackedVector2Array([tail, notch, tip_b]), fin, 0.0)
	for i in n:
		_seg(c, pts[i], pts[i + 1], rad[i], rad[i + 1], body)
	for i in n:
		_seg(c, pts[i] + Vector2(0, rad[i] * 0.38), pts[i + 1] + Vector2(0, rad[i + 1] * 0.38), rad[i] * 0.6, rad[i + 1] * 0.6, belly)
	if flash == 1:
		c.draw_set_transform(Vector2.ZERO)
		return
	var line := PackedVector2Array()
	for i in range(1, n):
		line.append(pts[i] + Vector2(0, -rad[i] * 0.05))
	if line.size() > 1:
		c.draw_polyline(line, k.mid, maxf(2.0, th * 0.12))
	if kind == "sardine":
		for i in 4:
			c.draw_circle(pts[1].lerp(pts[mini(3, n)], i / 3.0) + Vector2(0, -rad[1] * 0.45), 1.6, Color("15325c"))
	elif kind == "tuna":
		for i in 5:   # the yellow finlets before the tail
			var at2: Vector2 = pts[4].lerp(pts[n], i / 5.0)
			var r2: float = lerpf(rad[4], rad[n], i / 5.0)
			c.draw_colored_polygon(PackedVector2Array([at2 + Vector2(4, -r2), at2 + Vector2(-4, -r2 - 7), at2 + Vector2(-5, -r2 + 1)]), k.fin)
			c.draw_colored_polygon(PackedVector2Array([at2 + Vector2(4, r2), at2 + Vector2(-4, r2 + 7), at2 + Vector2(-5, r2 - 1)]), k.fin)
		c.draw_colored_polygon(PackedVector2Array([pts[2] + Vector2(6, rad[2] * 0.5), pts[2] + Vector2(-big * 0.14, rad[2] * 0.9), pts[2] + Vector2(-big * 0.02, rad[2] * 0.2)]), Color("9aa6bd"))
	elif kind == "croaker":
		c.draw_line(pts[0] + Vector2(big * 0.04, rad[0] * 0.8), pts[0] + Vector2(big * 0.02, rad[0] * 1.4), Kit.INK, 1.5)
	# gill, eye, the wet shine on the back
	var head: Vector2 = pts[0]
	c.draw_arc(head + Vector2(-big * 0.1, 0), rad[0] * 1.05, -1.0, 1.0, 6, Kit.INK.lerp(k.back, 0.4), 2.0)
	var eye := head + Vector2(big * 0.03, -rad[0] * 0.25)
	var er: float = maxf(th * (0.22 if kind == "snapper" else 0.17), 2.5)
	c.draw_circle(eye, er + 1.2, Kit.INK)
	c.draw_circle(eye, er, Color("f7f3dc"))
	c.draw_circle(eye + Vector2(er * 0.2, 0), er * 0.55, Kit.INK)
	c.draw_circle(eye + Vector2(-er * 0.15, -er * 0.3), er * 0.25, Color.WHITE)
	c.draw_line(pts[1] + Vector2(0, -rad[1] * 0.62), pts[2] + Vector2(0, -rad[2] * 0.7), Color(1, 1, 1, 0.75), 2.0)
	c.draw_set_transform(Vector2.ZERO)

func _seg(c: CanvasItem, a: Vector2, b: Vector2, ra: float, rb: float, col: Color) -> void:
	c.draw_circle(a, ra, col)
	c.draw_circle(b, rb, col)
	if a.distance_squared_to(b) > 0.5:
		var nrm := (b - a).orthogonal().normalized()
		c.draw_colored_polygon(PackedVector2Array([a + nrm * ra, b + nrm * rb, b - nrm * rb, a - nrm * ra]), col)

func _tri(c: CanvasItem, p: PackedVector2Array, col: Color, grow: float) -> void:
	if grow > 0.0:
		var m := (p[0] + p[1] + p[2]) / 3.0
		var q := PackedVector2Array()
		for one in p:
			q.append(one + (one - m).normalized() * grow)
		c.draw_colored_polygon(q, col)
	else:
		c.draw_colored_polygon(p, col)

func _fish_in_air(c: CanvasItem, f: Dictionary, jolt: Vector2) -> void:
	var tuna: bool = f.kind == "tuna"
	var x: float = f.x
	var y: float = f.y
	var z: float = f.z
	var amp := 5.0
	var lean: float = f.lean
	var sq := 0.0
	var phase: float = s.t * 0.06 + f.id
	var dir: int = f.dir
	var size := 1.0 if tuna else AIR
	match f.st:
		"fly":
			amp = 9.0 if tuna else 5.0
			lean += sin(s.t * 0.09 + f.id) * 0.05
		"tire":
			amp = 14.0 if tuna else 10.0
			phase = s.t * 0.11 + f.id
			lean += sin(s.t * 0.4 + f.id) * 0.12
		"sent":
			amp = 2.0
			phase = s.t * 0.2
			sq = -0.18 * (1.0 - Kit.span(f.t, 0, 10))
		"drop":
			amp = 12.0
			lean = -0.5 - 0.04 * f.t
		"ground":
			var flop := absf(sin(f.t * 0.25)) * 18.0 * (1.0 - Kit.span(f.t, 0, 70))
			z = f.z + flop
			amp = 3.0 + flop * 0.5
			lean = 0.0 if tuna else sin(f.t * 0.25) * 0.4
			sq = 0.25 * (1.0 - Kit.span(f.t, 0, 6))
		"land":
			var u := Kit.span(f.t, 0, LAND_T if f.slot >= 0 else 10)
			x = lerpf(f.sx, f.lx, Kit.ease_out(u))
			y = lerpf(f.sy, f.ly, u)
			z = lerpf(f.sz, f.lz, u * u) + (30.0 if f.slot >= 0 else 6.0) * Kit.swell(u)
			lean = -0.6 * u if f.slot >= 0 else 0.0
			amp = 6.0
			if f.slot >= 0 and not tuna:
				size = lerpf(AIR, 0.85, u)
	if f.hit > 0:
		x += jolt.x
		lean += 0.35
	Kit.shadow(c, Vector2(x, y), (130.0 if tuna else 50.0) * size, z)
	var at := Vector2(x, y - z)
	if f.st in ["fly", "tire", "sent"]:   # drips falling from the wet fish
		for j in 4:
			var a := float((s.t + j * 6 + f.id * 3) % 24)
			var dp := at + Vector2(-dir * (14.0 + 10.0 * Kit.noise(j + f.id) + a * 0.6), 4.0 + a * a * 0.09 + 6.0 * Kit.noise(j * 3 + f.id))
			c.draw_line(dp, dp + Vector2(0, 4), Color(0.75, 0.9, 1.0, 0.85 * (1.0 - a / 24.0)), 2.0)
	if f.st == "sent":   # speed streaks
		for j in 3:
			var off := Vector2(-dir * (30.0 + j * 16.0), -8.0 + j * 8.0)
			c.draw_line(at + off, at + off - Vector2(dir * 26.0, 0), Color(1, 1, 1, 0.5), 2.0)
	var flash := 0
	if f.hit > 3:
		flash = 2 if tuna else 1   # the tuna only pales: a white tuna would hide both fighters
	_fish(c, f.kind, at, dir, lean, amp, phase, sq, flash, size, 6)
	if tuna and f.st in ["fly", "tire"]:   # two marks over the tuna: one for each hit it needs
		for i in 2:
			var p := at + Vector2((i - 0.5) * 30.0, -66.0)
			c.draw_circle(p, 10.0, Kit.INK)
			c.draw_circle(p, 7.0, GOLD if i >= f.hp else Color(1, 1, 1, 0.35))

func _box(c: CanvasItem, bx: Dictionary) -> void:
	var t: float = bx.t
	if bx.st == "broken":
		var u := Kit.span(t, 0, 44)
		for side in [-1.0, 1.0]:
			var at := Vector2(bx.x + side * (10.0 + 50.0 * Kit.ease_out(u)), bx.y - 30.0 * Kit.swell(u * 1.3))
			c.draw_set_transform(at, side * 1.2 * u, Vector2.ONE)
			Kit.shape(c, PackedVector2Array([Vector2(-14, -40), Vector2(14, -40), Vector2(14, 0), Vector2(-14, 0)]), Color(0.95, 0.97, 1.0, 1.0 - u))
			c.draw_set_transform(Vector2.ZERO)
		return
	var wob := sin(t * 0.5) * 0.03 if bx.st == "slide" else 0.0
	Kit.shadow(c, Vector2(bx.x, bx.y), 74.0)
	if bx.st == "slide":   # spray from the wet cobbles
		for j in 5:
			var a := float((bx.t + j * 4) % 20)
			var p := Vector2(bx.x - bx.dir * (30.0 + a * 1.8), bx.y - 4.0 - a * 1.4 + a * a * 0.06)
			c.draw_circle(p, 2.2, Color(0.8, 0.92, 1.0, 0.8 * (1.0 - a / 20.0)))
	c.draw_set_transform(Vector2(bx.x, bx.y), wob, Vector2.ONE)
	Kit.shape(c, PackedVector2Array([Vector2(-30, -40), Vector2(30, -40), Vector2(32, -2), Vector2(-32, -2)]), Color("eef4f8"))
	c.draw_rect(Rect2(-31, -24, 62, 7), Color("4a8fd0"))
	c.draw_line(Vector2(-28, -32), Vector2(28, -32), Color("c4d6e2"), 2.0)
	Kit.shape(c, PackedVector2Array([Vector2(-33, -48), Vector2(33, -48), Vector2(31, -40), Vector2(-31, -40)]), Color("ffffff"))
	for i in 4:   # ice heaped over the rim
		var at := Vector2(-20.0 + i * 13.0, -50.0 - 3.0 * Kit.noise(i + bx.id))
		c.draw_colored_polygon(PackedVector2Array([at + Vector2(-5, 2), at + Vector2(0, -6), at + Vector2(6, 1)]), Color("cfe9f7"))
	c.draw_line(Vector2(-24, -12), Vector2(-14, -12), Color("b9cbd8"), 2)
	c.draw_set_transform(Vector2.ZERO)

func _bit(c: CanvasItem, b: Dictionary) -> void:
	var at := Vector2(b.x, b.y - b.z)
	var fade := 1.0 - Kit.span(b.t, b.life - 10, b.life)
	match b.kind:
		"drop":
			c.draw_line(at, at - Vector2(b.vx, -b.vz) * 1.5, Color(0.7, 0.88, 1.0, fade), 3.0)
		"ice":
			var r := 3.5
			c.draw_set_transform(at, b.a, Vector2.ONE)
			c.draw_colored_polygon(PackedVector2Array([Vector2(-r, -r * 0.6), Vector2(r, -r), Vector2(r * 0.7, r), Vector2(-r, r * 0.8)]), Color(0.92, 0.98, 1.0, fade))
			c.draw_set_transform(Vector2.ZERO)
		"cube":
			Kit.shadow(c, Vector2(b.x, b.y), 12.0, b.z)
			c.draw_set_transform(at, b.a, Vector2.ONE)
			c.draw_rect(Rect2(-7, -7, 14, 14), Color(Kit.INK, fade))
			c.draw_rect(Rect2(-5, -5, 10, 10), Color(0.85, 0.95, 1.0, fade))
			c.draw_line(Vector2(-3, -3), Vector2(2, -3), Color(1, 1, 1, fade), 2)
			c.draw_set_transform(Vector2.ZERO)

static func _up(p: Vector2) -> Vector2:
	return Vector2(p.x, -p.y)

## A seller in rubber boots and apron. x forward (toward the street), y up, feet at 0.
func _seller(c: CanvasItem, i: int) -> void:
	var sl: Dictionary = s.sellers[i]
	var dir := 1 if i == 0 else -1
	var x: float = sl.x
	var y: float = sl.y
	var t: float = sl.t
	var breath := sin(s.t * 0.08 + i * 2.0) * 1.5
	var hip := Vector2(0, 78)
	var chest := Vector2(2, 124 + breath)
	var head := Vector2(6, 152 + breath)
	var ha := Vector2(16, 96)
	var hb := Vector2(10, 92)
	var fa := Vector2(12, 4)
	var fb := Vector2(-12, 4)
	var hold := ""   # what is in the hand: a fish kind, or "tuna"
	var wind: float = WIND[s.step]
	match sl.st:
		"idle":
			var w: int = int(s.t + i * 150) % 300
			if w < 40:   # wipes the forehead
				ha = ha.lerp(Vector2(14, 156), Kit.swell(w / 40.0))
		"step":
			var a := t * 0.3
			fa.y += maxf(sin(a), 0.0) * 8.0
			fb.y += maxf(-sin(a), 0.0) * 8.0
			hip.y += absf(sin(a)) * 2.0
			hold = sl.kind
		"wind":
			var u := Kit.ease_io(Kit.span(t, 0, wind - 6.0))
			var pull := Kit.swell(Kit.span(t, wind - 8.0, wind)) * 6.0
			hold = sl.kind
			if sl.kind == "box":
				hip.y -= 22.0 * u
				chest += Vector2(16, -30) * u
				head += Vector2(20, -34) * u
				ha = ha.lerp(Vector2(40, 34), u)
				hb = hb.lerp(Vector2(32, 30), u)
				fb.x -= 14.0 * u
			elif sl.high:
				chest.x -= 8.0 * u + pull
				head.x -= 10.0 * u + pull
				ha = ha.lerp(Vector2(-24 - pull, 196), u)
				hb = hb.lerp(Vector2(30, 140), u)
				fa.x += 8.0 * u
			else:
				hip.y -= 14.0 * u
				chest += Vector2(10, -16) * u
				head += Vector2(12, -18) * u
				ha = ha.lerp(Vector2(-40 - pull, 44), u)
				hb = hb.lerp(Vector2(26, 84), u)
				fa.x += 12.0 * u
		"throw":
			var go := Kit.ease_out(Kit.span(t, 0, 5))
			var back := Kit.ease_io(Kit.span(t, 8, 18))
			var to := Vector2(52, 150) if sl.high else Vector2(52, 74)
			var from := Vector2(-24, 196) if sl.high else Vector2(-40, 44)
			ha = from.lerp(to, go).lerp(Vector2(16, 96), back)
			chest.x += 12.0 * go * (1.0 - back)
			head.x += 14.0 * go * (1.0 - back)
			fa.x += 14.0 * (1.0 - back)
		"shove":
			var go := Kit.ease_out(Kit.span(t, 0, 5)) * (1.0 - Kit.ease_io(Kit.span(t, 8, 18)))
			hip.y -= 18.0 * go
			chest += Vector2(26, -24) * go
			head += Vector2(30, -28) * go
			ha = ha.lerp(Vector2(64, 36), go)
			hb = hb.lerp(Vector2(56, 32), go)
			fb.x -= 22.0 * go
		"catch":
			var u := Kit.swell(Kit.span(t, 0, 26))
			chest += Vector2(-6, -10) * u
			head += Vector2(-10, -16) * u
			ha = ha.lerp(Vector2(26, 178), u)
			hb = hb.lerp(Vector2(-4, 172), u)
		"call":   # both arms up, waving: here, here!
			var u := Kit.ease_out(Kit.span(t, 0, 8))
			var wave := sin(t * 0.32)
			ha = ha.lerp(Vector2(34 + 12.0 * wave, 186), u)
			hb = hb.lerp(Vector2(8 - 12.0 * wave, 180), u)
			chest.x += 3.0 * wave * u
			head.x += 4.0 * wave * u
		"clap":
			var u := Kit.swell(Kit.span(t, 0, 18))
			ha = ha.lerp(Vector2(10 + 6.0 * sin(t * 1.2), 192), u)
			hb = hb.lerp(Vector2(6 - 6.0 * sin(t * 1.2), 190), u)
		"stop":
			var u := Kit.swell(Kit.span(t, 0, 18))
			fa = fa.lerp(Vector2(36, 18), u)
			chest.x -= 6.0 * u
		"sad":
			var u := Kit.ease_out(Kit.span(t, 0, 6))
			ha = ha.lerp(Vector2(8, 170), u)
			hb = hb.lerp(Vector2(-2, 168), u)
			head.y -= 6.0 * u
			chest.y -= 4.0 * u
		"heave":
			var u := Kit.ease_io(Kit.span(t, 6, 50))
			var shake := sin(s.t * 1.9) * 2.5 * Kit.span(t, 40, 60)
			hold = "tuna"
			hip.y -= 22.0 * u
			chest += Vector2(-4 + shake, -12) * u
			head += Vector2(-6 + shake, -12) * u
			ha = ha.lerp(Vector2(14 + shake, 192), u)
			hb = hb.lerp(Vector2(-6 + shake, 188), u)
			fa.x += 16.0 * u
			fb.x -= 14.0 * u
		"throw_big":
			var go := Kit.ease_out(Kit.span(t, 0, 6)) * (1.0 - Kit.ease_io(Kit.span(t, 12, 30)))
			chest.x += 16.0 * go
			head.x += 18.0 * go
			ha = Vector2(16, 96).lerp(Vector2(60, 150), go)
			hb = Vector2(10, 92).lerp(Vector2(52, 140), go)
		"cheer":
			var hop := absf(sin(t * 0.14))
			hip.y += 10.0 * hop
			chest.y += 10.0 * hop
			head.y += 10.0 * hop
			fa.y += 8.0 * hop
			fb.y += 8.0 * hop
			ha = Vector2(26 + 5.0 * sin(t * 0.3), 196 + 10.0 * hop)
			hb = Vector2(-12, 190 + 10.0 * hop)
	var skin: Color = Color("b87a52") if i == 0 else Color("8a5a3c")
	var apron: Color = Color("f0c02e") if i == 0 else Color("4f9a62")
	var shirt: Color = Color("e9e1cf") if i == 0 else Color("d9654c")
	var boot := Color("eef1f2")
	var pants := Color("3b4660") if i == 0 else Color("4a3a36")
	Kit.shadow(c, Vector2(x, y), 66.0)
	c.draw_set_transform(Vector2(x, y), 0.0, Vector2(dir, 1))
	var knee_b := Kit.joint(_up(hip + Vector2(-6, 0)), _up(fb), 40, 40, 1)
	Kit.limb(c, _up(hip + Vector2(-6, 0)), knee_b, 12, 10, pants.darkened(0.2))
	Kit.limb(c, knee_b, _up(fb), 10, 9, boot.darkened(0.15))
	Kit.limb(c, _up(fb), _up(fb + Vector2(13, 0)), 8, 6, boot.darkened(0.2))
	var knee_a := Kit.joint(_up(hip + Vector2(5, 0)), _up(fa), 40, 40, 1)
	Kit.limb(c, _up(hip + Vector2(5, 0)), knee_a, 13, 10, pants)
	Kit.limb(c, knee_a, _up(fa), 10, 9, boot)
	Kit.limb(c, _up(fa), _up(fa + Vector2(14, 0)), 8, 6, boot.darkened(0.05))
	var eb := Kit.joint(_up(chest + Vector2(-8, 2)), _up(hb), 32, 32, -1)
	Kit.limb(c, _up(chest + Vector2(-8, 2)), eb, 8, 7, shirt.darkened(0.2))
	Kit.limb(c, eb, _up(hb), 7, 6, skin.darkened(0.15))
	Kit.limb(c, _up(hip), _up(chest), 17, 20, shirt)
	# the rubber apron, with its shine
	Kit.shape(c, PackedVector2Array([_up(chest + Vector2(-4, 8)), _up(chest + Vector2(14, 6)), _up(hip + Vector2(18, -26)), _up(hip + Vector2(-8, -26))]), apron)
	c.draw_line(_up(chest + Vector2(6, 2)), _up(hip + Vector2(10, -20)), apron.lightened(0.35), 3.0)
	Kit.limb(c, _up(chest + Vector2(2, -10)), _up(head), 6, 6, skin)
	Kit.disc(c, _up(head), 16, skin)
	c.draw_circle(_up(head + Vector2(8, 3)), 2.2, Kit.INK)
	if i == 0:   # a cap with a brim and a grey moustache
		Kit.shape(c, PackedVector2Array([_up(head + Vector2(-15, 4)), _up(head + Vector2(12, 4)), _up(head + Vector2(10, 18)), _up(head + Vector2(-12, 17))]), Color("2a5c9c"))
		c.draw_line(_up(head + Vector2(8, 5)), _up(head + Vector2(26, 3)), Kit.INK, 6.0)
		c.draw_line(_up(head + Vector2(9, 5)), _up(head + Vector2(24, 3)), Color("2a5c9c"), 3.0)
		c.draw_line(_up(head + Vector2(8, -6)), _up(head + Vector2(16, -6)), Color("c9c4bb"), 4.0)
	else:   # a head scarf with a knot behind
		Kit.shape(c, PackedVector2Array([_up(head + Vector2(-16, 0)), _up(head + Vector2(12, 6)), _up(head + Vector2(8, 17)), _up(head + Vector2(-12, 16))]), Color("e3b23c"))
		var knot := _up(head + Vector2(-18, 4))
		c.draw_line(knot, knot + Vector2(-10, 10 + sin(s.t * 0.15) * 3.0), Kit.INK, 6.0)
		c.draw_line(knot, knot + Vector2(-10, 10 + sin(s.t * 0.15) * 3.0), Color("e3b23c"), 3.0)
	var ea := Kit.joint(_up(chest + Vector2(6, 2)), _up(ha), 32, 32, -1)
	Kit.limb(c, _up(chest + Vector2(6, 2)), ea, 9, 8, shirt)
	Kit.limb(c, ea, _up(ha), 8, 7, skin)
	Kit.disc(c, _up(ha), 8, skin)
	c.draw_set_transform(Vector2.ZERO)
	var hand := Vector2(x + ha.x * dir, y - ha.y)
	if hold in KINDS and hold != "tuna":   # held by the tail, head down, still wriggling
		var hang := -1.35 + sin(s.t * 0.2) * 0.2
		if sl.st == "wind" and not sl.high:
			hang = lerpf(hang, 0.1, Kit.ease_io(Kit.span(t, 0, wind - 6.0)))
		var half: float = KINDS[hold].len * 0.5 * 1.15
		var at := hand + Vector2(dir * cos(hang), -sin(hang)) * half * 0.85   # the tail in the hand
		_fish(c, hold, at, dir, hang, 4.0, s.t * 0.08, 0.0, 0, 1.15, 5)
	elif hold == "tuna":
		var mid := Vector2(x + (ha.x + hb.x) * 0.5 * dir, y - (ha.y + hb.y) * 0.5 - 22.0)
		_fish(c, "tuna", mid, dir, 0.05 + sin(s.t * 1.9) * 0.02 * Kit.span(t, 40, 60), 3.0, s.t * 0.05, 0.0, 0, 1.0, 6)
		c.draw_set_transform(Vector2(x, y), 0.0, Vector2(dir, 1))
		Kit.disc(c, _up(hb), 8, skin)
		Kit.disc(c, _up(ha), 8, skin)
		c.draw_set_transform(Vector2.ZERO)

## The cat. A black and white street cat with green eyes. x forward, y up, feet at 0.
func _cat_draw(c: CanvasItem, k: Dictionary) -> void:
	var st: String = k.st
	var t: float = k.t
	var z: float = k.z
	var black := Color("1d1a24")
	var white := Color("f3efe6")
	var ink := Kit.INK
	Kit.shadow(c, Vector2(k.x, k.y), 46.0, z)
	# where to look: the nearest fish, in the air or on the street
	var look := Vector2(1, -0.1)
	var best := 1e9
	for f in s.fish:
		if f.st in ["fly", "tire", "drop", "sent", "ground"]:
			var dd := Vector2(f.x - k.x, (f.y - f.z) - (k.y - z - 40.0))
			if dd.length() < best:
				best = dd.length()
				look = dd.normalized()
	var face: int = k.dir
	if st in ["sit", "eat"] and best < 1e8 and absf(look.x) > 0.15:
		face = 1 if look.x > 0.0 else -1
	var puff: float = k.puff
	c.draw_set_transform(Vector2(k.x, k.y - z), 0.0, Vector2(face, 1) * CAT)
	var lk := Vector2(look.x * face, look.y)
	var body_a := Vector2(-14, -14)
	var body_b := Vector2(12, -16)
	var head := Vector2(24, -26)
	var legs := []   # pairs: from, to
	var tail := []
	var sway := sin(s.t * 0.12)
	var happy := false
	match st:
		"sit", "throne", "ride":
			body_a = Vector2(-8, -12)
			body_b = Vector2(2, -30)
			head = Vector2(6 + lk.x * 4.0, -44 + lk.y * 4.0)
			legs = [[Vector2(6, -24), Vector2(8, -1)], [Vector2(0, -22), Vector2(1, -1)]]
			var curl := sway * 10.0
			tail = [Vector2(-16, -6), Vector2(-26, -10 + curl * 0.3), Vector2(-30, -22 + curl), Vector2(-24, -32 + curl)]
			happy = st != "sit"
			if st == "throne":   # proud, chest out, the tail hanging down the side of the prize
				head = Vector2(6, -46 + 1.5 * sin(s.t * 0.1))
				tail = [Vector2(-14, -6), Vector2(-24, -2), Vector2(-30, 10 + sway * 3.0), Vector2(-26, 22 + sway * 6.0)]
		"walk", "dash", "run", "to_tuna":
			var sp := 0.42 if st == "walk" else 0.75
			var a := t * sp
			var bob := absf(sin(a)) * 2.0
			body_a = Vector2(-16, -20 - bob)
			body_b = Vector2(12, -21 - bob)
			head = Vector2(24, -28 - bob)
			legs = [[Vector2(10, -16), Vector2(12 + 9.0 * sin(a), -1 - maxf(cos(a), 0.0) * 5.0)], [Vector2(-12, -16), Vector2(-12 - 9.0 * sin(a), -1 - maxf(-cos(a), 0.0) * 5.0)],
				[Vector2(8, -16), Vector2(8 - 9.0 * sin(a), -1)], [Vector2(-10, -16), Vector2(-10 + 9.0 * sin(a), -1)]]
			tail = [Vector2(-18, -22), Vector2(-28, -32), Vector2(-30, -44 + sway * 3.0), Vector2(-24, -50 + sway * 4.0)]
		"eat":
			var chew := sin(t * 0.6) * 2.0
			body_a = Vector2(-14, -14)
			body_b = Vector2(8, -12)
			head = Vector2(20, -8 + chew)
			legs = [[Vector2(8, -8), Vector2(12, -1)], [Vector2(-10, -8), Vector2(-12, -1)]]
			tail = [Vector2(-18, -12), Vector2(-30, -8), Vector2(-38, -14 + sway * 4.0), Vector2(-40, -24 + sway * 5.0)]
		"leap":
			var up: float = clampf(k.vz * 0.08, -0.5, 0.5)
			body_a = Vector2(-18, -14 + up * 10.0)
			body_b = Vector2(16, -18 - up * 10.0)
			head = Vector2(28, -24 - up * 14.0)
			legs = [[Vector2(14, -16), Vector2(30, -10 - up * 8.0)], [Vector2(-16, -12), Vector2(-32, -6 + up * 8.0)]]
			tail = [Vector2(-18, -14), Vector2(-32, -16), Vector2(-42, -20 + sway * 2.0), Vector2(-50, -18)]
		"startle":
			body_a = Vector2(-12, -22)
			body_b = Vector2(10, -22)
			head = Vector2(20, -26)
			legs = [[Vector2(8, -18), Vector2(12, -1)], [Vector2(-10, -18), Vector2(-12, -1)], [Vector2(4, -18), Vector2(4, -1)], [Vector2(-6, -18), Vector2(-6, -1)]]
			tail = [Vector2(-14, -24), Vector2(-20, -38), Vector2(-18, -52), Vector2(-14, -60)]
			puff = maxf(puff, 0.8)
	if puff > 0.3 and st != "startle" and st != "leap":   # arched back
		body_a.y -= 4.0 * puff
		body_b.y -= 4.0 * puff
	# tail behind the body, then legs, body, head
	var tw := 5.0 + 5.0 * puff
	var tl := PackedVector2Array(tail)
	if tl.size() > 1:
		c.draw_polyline(tl, ink, tw + 5.0)
		c.draw_polyline(tl, black, tw)
	for l in legs:
		Kit.limb(c, l[0], l[1], 4, 3.5, black, 2.5)
		c.draw_circle(l[1], 3.5, white)
	var arch: Vector2 = (body_a + body_b) * 0.5 + Vector2(0, -5.0 * puff)
	Kit.limb(c, body_a, arch, 12 + 2.0 * puff, 11, black, 3.0)
	Kit.limb(c, arch, body_b, 11, 10, black, 3.0)
	c.draw_circle(body_b + Vector2(4, 4), 7.0, white)   # white chest
	# the head: ears, white muzzle, green eyes that follow the fish
	var ear_l := PackedVector2Array([head + Vector2(-8, -6), head + Vector2(-6, -18), head + Vector2(0, -9)])
	var ear_r := PackedVector2Array([head + Vector2(2, -9), head + Vector2(8, -18), head + Vector2(10, -5)])
	var twitch := 2.0 * Kit.swell(Kit.span(fposmod(s.t, 150.0), 0, 8))
	ear_r[1] += Vector2(twitch, 0)
	_tri(c, ear_l, ink, 2.5)
	_tri(c, ear_r, ink, 2.5)
	_tri(c, ear_l, black, 0.0)
	_tri(c, ear_r, black, 0.0)
	c.draw_colored_polygon(PackedVector2Array([ear_r[0] + Vector2(1, 0), ear_r[1] + Vector2(0, 4), ear_r[2] + Vector2(-1, 0)]), Color("d98a96"))
	Kit.disc(c, head, 11.0, black, 3.0)
	c.draw_circle(head + Vector2(6, 5), 5.5, white)
	c.draw_circle(head + Vector2(10, 3), 1.8, Color("e07a8a"))
	if happy:
		c.draw_arc(head + Vector2(2, -2), 3.0, PI + 0.3, TAU - 0.3, 5, Color("9be37a"), 2.0)
		c.draw_arc(head + Vector2(8, -2), 2.5, PI + 0.3, TAU - 0.3, 5, Color("9be37a"), 2.0)
	else:
		var big := 3.4 + (1.2 if s.tuna == "fly" or puff > 0.3 else 0.0)
		for e in [Vector2(2, -2), Vector2(8, -2)]:
			c.draw_circle(head + e, big, Color("b8f06a"))
			c.draw_circle(head + e + lk * 1.3, big * 0.45 if puff < 0.3 else big * 0.25, ink)
	for wl in [-1.0, 1.0]:
		c.draw_line(head + Vector2(10, 5), head + Vector2(22, 3 + wl * 4.0), Color(1, 1, 1, 0.7), 1.0)
	if puff > 0.3:   # fur standing up
		for j in 5:
			var p: Vector2 = body_a.lerp(body_b, j / 4.0) + Vector2(0, -12.0 - 4.0 * puff)
			c.draw_line(p, p + Vector2(-2, -5.0 * puff), black, 2.5)
	c.draw_set_transform(Vector2.ZERO)
	if k.carry != "":   # the stolen fish, hanging from the mouth
		var mouth := Vector2(k.x, k.y - z) + Vector2((head.x + 12.0) * face, head.y + 9.0) * CAT
		_fish(c, k.carry, mouth, face, 1.1 if st == "eat" else 0.25, 3.0, s.t * 0.1, 0.0, 0, 0.62, 3)

func make_sounds() -> Dictionary:
	return {
		"whoosh": Synth.mix([Synth.hiss(0.2, 0.3, 0.6), Synth.tone(260, 520, 0.16, 0.08)]),
		"smack": Synth.mix([Synth.hiss(0.08, 0.6, 0.12), Synth.tone(280, 110, 0.09, 0.5, "triangle")]),
		"slap": Synth.mix([Synth.hiss(0.1, 0.55, 0.04), Synth.tone(160, 80, 0.1, 0.45), Synth.after(Synth.tone(2600, 2500, 0.05, 0.12), Synth.tone(3150, 3050, 0.07, 0.1), 0.05)]),
		"flop": Synth.mix([Synth.tone(150, 70, 0.12, 0.45), Synth.hiss(0.07, 0.35, 0.3)]),
		"crunch": Synth.mix([Synth.hiss(0.32, 0.6, 0.08), Synth.tone(2200, 1800, 0.08, 0.12), Synth.after(Synth.tone(2900, 2800, 0.05, 0.12), Synth.tone(3400, 3300, 0.06, 0.1), 0.07)]),
		"chime": Synth.after(Synth.after(Synth.tone(1047, 1047, 0.15, 0.3, "square"), Synth.tone(1319, 1319, 0.15, 0.3, "square"), 0.08), Synth.tone(1568, 1568, 0.4, 0.3, "square"), 0.16),
		"bell": Synth.after(Synth.mix([Synth.tone(880, 878, 0.8, 0.35), Synth.tone(2217, 2210, 0.5, 0.2)]), Synth.mix([Synth.tone(880, 878, 0.9, 0.3), Synth.tone(2217, 2210, 0.5, 0.15)]), 0.22),
		"horn": Synth.mix([Synth.tone(110, 108, 1.1, 0.45, "triangle"), Synth.tone(165, 163, 1.1, 0.22, "square")]),
		"heave": Synth.tone(150, 90, 0.35, 0.35, "triangle"),
		"boom": Synth.mix([Synth.tone(95, 38, 0.55, 0.7), Synth.hiss(0.5, 0.6, 0.35)]),
		"cheer": Synth.mix([Synth.hiss(1.6, 0.32, 0.75), Synth.after(Synth.hiss(0.8, 0.25, 0.6), Synth.hiss(0.9, 0.25, 0.7), 0.4), Synth.tone(520, 700, 0.5, 0.06, "triangle")]),
		"meow": Synth.after(Synth.tone(620, 1050, 0.12, 0.22, "triangle"), Synth.tone(1050, 560, 0.26, 0.22, "triangle"), 0.1),
		"hiss": Synth.hiss(0.3, 0.25, 0.02),
		"bump": Synth.mix([Synth.tone(120, 70, 0.12, 0.45), Synth.hiss(0.06, 0.3, 0.4)]),
		"bonk": Synth.tone(420, 210, 0.12, 0.35, "square"),
		"catch": Synth.mix([Synth.hiss(0.06, 0.4, 0.2), Synth.tone(200, 140, 0.06, 0.3)]),
		"scrape": Synth.mix([Synth.hiss(0.45, 0.28, 0.2), Synth.tone(90, 70, 0.3, 0.2)]),
	}
