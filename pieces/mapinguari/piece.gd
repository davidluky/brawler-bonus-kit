extends "res://kit/boss.gd"
## MAPINGUARI, in the park by the lake, Curitiba. STORYBOARD
## The forest giant of the old stories, drawn here from the stories alone: red fur all over, one eye in a small head sunk
## between the shoulders, long arms with three claws, feet round and flat like wooden mortars, and a mouth in his belly
## that has its own ideas. The head is slow and a little sleepy. The belly is always hungry.
## 0.0-2.2 s  The pine cones on the street hop. Three heavy steps come in from the right, dust at each, the fur bouncing
##            after. He stops; the eye blinks and finds the heroes. The belly opens by itself and licks its lips at them;
##            the head looks down at it, cross, and the belly snaps shut.
## Fight      He walks after the nearest hero. Every step lands: dust, a thud, and the cones on the floor hop.
##   stomp    one mortar foot rises high for 38 ticks, arms out for balance, then lands: a ring of dust runs out (jump it)
##   sweep    the long arm goes far back and low, the body turns away, then the claws rake along the lane (jump, or change lane)
##   tree     he reaches behind him, tears a young araucaria out of the verge with its roots, lifts it and slams it along
##            the lane (leave the lane); its cones fly off and roll on the street
##   pull     the belly yawns open while the head looks the other way, bored; wind pulls heroes and cones in; then it bites
##            (walk away against the wind, or guard)
##   stink    phase 2: the head roars at the sky, the belly swells and burps green clouds onto the heroes; they stay (walk out)
##   hunger   phase 3: the belly leans out, the heels dig in, then the belly drags him across the street mouth first,
##            faster than his legs can follow (leave the lane)
## Phases     At 2/3 he gets cross: the brow comes down, stink joins, and a stomp is followed at once by a sweep.
##            At 1/3 the belly takes over: he no longer walks, he is pulled about in lurches; hunger joins, rests are short.
## Weakness   While the belly is open (pull, hunger), hit a pine cone on the floor: the wind takes it into the mouth. A jump
##            kick into the open mouth does the same. He chokes, eye bulging, sits down hard and takes double while he sits;
##            at the end the belly coughs the cone back onto the street, so it can be used again.
## Defeat     The belly yawns a long yawn, he scratches it, sits, lies down, and the red fur turns to grass: a little hill
##            that breathes, and a young araucaria grows on its top.
## Hits       A blow on him: 3 ticks of stop, a white flash, he leans away, the fur swings after. Choking: 6 ticks of stop.
const FUR := Color("b8392c")
const FUR_DARK := Color("74201f")
const FUR_LIGHT := Color("e86b46")
const FACE := Color("8a4434")
const LIP := Color("c64a63")
const THROAT := Color("3b0d26")
const TOOTH := Color("f4e8c6")
const TONGUE := Color("ee7d96")
const CLAW := Color("3a2626")
const EYE := Color("ffcf3f")
const WHITE_EYE := Color("fff6e0")
const MORTAR := Color("6b463a")
const STINK := Color("a6d64a")
const STINK_DARK := Color("5f8f2c")
const GRASS := Color("5f9e3e")
const GRASS_DARK := Color("3b6a2c")
const BARK := Color("7b4a32")
const NEEDLE := Color("2e6a44")
const NEEDLE_LIGHT := Color("5aa564")
const DUST := Color("cdb0c4")
const BLOOM := Color("b99ae6")
const GOLD := Color("ffe36b")
const SOIL := Color("5a3b2c")
const CONE := 0.46

func info() -> Dictionary:
	return {"kind": "boss", "title": "Mapinguari", "city": "curitiba", "seconds": 99, "intro": 130, "outro": 290}

func start() -> void:
	s.boss = {"x": 720.0, "y": 420.0, "half": 70.0, "tall": 290.0, "hp": 640 if s.players == 1 else 1420, "z": 0.0}
	s.rest = 40
	s.turn = 0
	s.foot = 0.0
	s.pace = 0.0
	s.face = -1.0
	s.stop = 0
	s.stop_by = 0
	s.combo = false
	s.chokes = 0
	s.eaten = false        # a cone is in the belly: it is coughed out at the end of the choking
	s.roar = false         # a third was lost while he chokes: he roars when the choking is paid
	s.fx = []
	s.marks = []
	s.cones = []
	s.cone_n = 0
	_cone(392.0, 374.0, 0.0, 0.0)
	_cone(548.0, 472.0, 0.0, 0.0)
	s.thud = -100
	s.thud_x = 720.0
	s.thud_p = 0.0
	s.hit_at = -100
	s.hit_pos = Vector2.ZERO
	s.pose_st = "intro"
	s.last = _base()
	s.from = _base()
	s.fur_p = Vector2(1080, 205)
	s.fur_v = Vector2.ZERO
	s.lag = Vector2.ZERO
	s.clouds = []          # stink that stays on the street after it lands: slows the feet
	s.was_at = []
	for h in s.heroes:
		s.was_at.append(Vector2(h.x, h.y))

func moves() -> Dictionary:
	return {
		"stomp": {"warn": 38, "live": 8, "wide": 340, "deep": 120, "damage": 18, "guard": false, "jump": true},
		"sweep": {"warn": 40, "live": 8, "wide": 440, "deep": 60, "damage": 16, "guard": false, "jump": true},
		"tree": {"warn": 54, "live": 8, "wide": 300, "deep": 62, "damage": 20, "guard": false, "jump": false},
		"pull": {"warn": 84, "live": 6, "wide": 200, "deep": 86, "damage": 18, "guard": true, "jump": false},
		"stink": {"warn": 44, "live": 30, "wide": 150, "deep": 70, "damage": 10, "guard": false, "jump": false},
		"hunger": {"warn": 46, "live": 72, "wide": 170, "deep": 64, "damage": 20, "guard": false, "jump": false},
	}

func poses() -> Array:
	return [["intro", "three heavy steps in from the right, stops, the eye blinks, the belly licks its lips and the head scolds it, 130 ticks"],
		["idle", "hunched, breathing, knuckles near the knees, the eye follows a hero, the belly sniffs now and then, loop"],
		["walk", "heavy: body drops on each landing, arms swing against the legs, fur bounces late, 37 ticks a step"],
		["stomp", "front foot rises to the belly in 30 ticks, arms out, lands in 8, squash and dust ring"],
		["sweep", "front arm far back and low with the body turned away, 32 ticks, holds 8, rakes forward in 7"],
		["tree", "reaches behind 16 ticks, tears a tree out 12, lifts it high 18, slams it forward 6, lets go"],
		["pull", "belly yawns open in 18 ticks and inhales 58 while the head looks away bored, then the belly bites"],
		["chew", "belly chews after a bite while the head turns back, 24 ticks"],
		["stink", "head roars at the sky, belly swells 24 ticks, then burps"],
		["hunger", "belly leans out and opens, heels dig in, arms wheel back, 46 ticks; dragged mouth first, legs scrambling, 72; skids"],
		["choke", "cone in the belly, eye bulging, hands on the belly, coughs 26 ticks; sits down hard; dazed, stars, 80; coughs the cone out; stands, 148 ticks"],
		["hurt", "leans away from the blow, fur swings after, 7 ticks"],
		["phase", "head and belly roar together, arms wide, fur bristles, 72 ticks"],
		["defeat", "belly yawns, he scratches it, sits, lies down, the fur turns to grass and a young araucaria grows on the hill, 290 ticks"]]

# ---------------------------------------------------------------- behaviour

func step(inputs: Array) -> void:
	super(inputs)
	var b: Dictionary = s.boss
	if b.st == "intro":
		if s.t == 34 or s.t == 58 or s.t == 82:
			_land(0.8, b.x + float(s.last.shift) - 120.0 + (30.0 if s.t == 58 else -30.0))
		if s.t == 98:
			play("lick")
		if s.t == 118:
			play("snap")
	elif b.st == "defeat":
		if b.t == 6:
			play("yawn")
		if b.t == 72 or b.t == 92:
			play("scratch")
		if b.t == 136:
			_land(1.0, b.x)
		if b.t == 178:
			_land(0.6, b.x)
		if b.t == 210:
			play("grow")
	_cones_move()
	_stink_floor()
	s.fx = s.fx.filter(func(f): return s.t - f.t0 < 50)
	s.marks = s.marks.filter(func(m): return s.t - m.t0 < m.life)
	s.face = move_toward(s.face, float(b.dir), 0.14)
	if b.st != s.pose_st:
		s.from = s.last
		s.pose_st = b.st
	var p := _pose(b)
	s.last = p
	var target := _chest_world(b, p)
	s.fur_v = (s.fur_v + (target - s.fur_p) * 0.2) * 0.74
	s.fur_p += s.fur_v
	var lag: Vector2 = s.fur_p - target
	s.lag = Vector2(lag.x * signf(s.face if s.face != 0.0 else 1.0), lag.y).limit_length(15.0)

func _chest_world(b: Dictionary, p: Dictionary) -> Vector2:
	return Vector2(b.x + p.shift + s.face * (p.lean + 8.0), b.y - 212.0 + p.low)

func boss_tick() -> void:
	var b: Dictionary = s.boss
	_cones_hit()              # also in a hit stop: the other player's punch goes on
	if s.stop > 0:
		_hold()
		return
	var h := nearest_hero()
	var walking := false
	match b.st:
		"idle":
			b.dir = 1 if h.x > b.x else -1
			var gap: float = absf(h.x - b.x)
			if gap > 165.0 or absf(h.y - b.y) > 14.0:
				walking = true
				var speed: float = [1.25, 1.5, 2.2][s.phase - 1]
				var push: float = 0.25 + 1.3 * absf(sin(s.foot))
				if s.phase == 3:
					push = 0.1 + 2.3 * pow(absf(sin(s.foot)), 3.0)     # lurches: the belly pulls, the legs catch up
				if gap > 165.0:
					b.x = clampf(b.x + b.dir * speed * push, 150.0, 810.0)
				b.y = clampf(move_toward(b.y, h.y, 0.8 * push), 372.0, 468.0)
				var before := int(s.foot / PI)
				s.foot += 0.085 if s.phase < 3 else 0.1
				if int(s.foot / PI) != before:
					_land(0.5, b.x + b.dir * (30.0 if before % 2 == 0 else -30.0))
			if b.t >= s.rest:
				_choose(h)
		"stomp":
			if b.t == 38:
				_land(1.0, b.x + b.dir * 46.0)
				_fx("ring", b.x + b.dir * 46.0, b.y)
				s.marks.append({"kind": "crack", "x": b.x + b.dir * 46.0, "y": b.y + 4.0, "t0": s.t, "life": 300, "n": s.t})
			if b.t >= 66:
				if s.combo:
					s.combo = false
					go("sweep")
					strike("sweep", b.x + b.dir * 170.0, b.y)
				else:
					_rest()
		"sweep":
			if b.t == 40:
				play("swish")
			if b.t == 44:
				s.marks.append({"kind": "scratch", "x": b.x + b.dir * 170.0, "y": b.y + 2.0, "t0": s.t, "life": 260, "dir": b.dir, "n": s.t})
				_fx("dust", b.x + b.dir * 260.0, b.y)
			if b.t >= 82:
				_rest()
		"tree":
			if b.t == 18:
				play("rip")
				_fx("clods", b.x - b.dir * 86.0, b.y - 4.0)
			if b.t == 54:
				play("crash")
				_land(0.9, b.x + b.dir * 230.0)
				s.marks.append({"kind": "log", "x": b.x + b.dir * 104.0, "y": b.y + 6.0, "t0": s.t, "life": 240, "dir": b.dir, "n": s.t})
				_fx("dust", b.x + b.dir * 190.0, b.y)
				_fx("dust", b.x + b.dir * 300.0, b.y)
				for i in 2:
					if s.cones.size() < 2:
						_cone(clampf(b.x + b.dir * 300.0, 60.0, 900.0), b.y, b.dir * rand_float(1.0, 4.5), rand_float(6.0, 9.0))
						s.cones[-1].vy = rand_float(-1.6, 1.6)
			if b.t >= 92:
				_rest()
		"pull":
			if b.t == 6:
				play("yawn")
			if b.t >= 20 and b.t < 80:
				_wind()
				if b.t % 20 == 0:
					play("wind")
			if b.t == 81:
				play("chomp")
				_fx("chomp", b.x + b.dir * 40.0, b.y - 150.0)
			if b.t >= 112:
				_rest()
		"stink":
			if b.t == 2:
				play("roar")
			if b.t == 30:
				play("burp")
			if b.t == 44:
				play("splat")
				for k in s.strikes:
					if k.name == "stink":
						s.clouds.append({"x": k.x, "y": k.y, "t0": s.t, "n": k.id})
			if b.t >= 74:
				_rest()
		"hunger":
			if b.t == 2:
				play("growl")
			if b.t > 46 and b.t <= 118:
				for k in s.strikes:
					if k.name == "hunger":
						b.x = clampf(k.x - b.dir * 90.0, 120.0, 840.0)
				var before := int(b.t * 0.42 / PI)
				if int((b.t + 1) * 0.42 / PI) != before:
					_land(0.35, b.x + b.dir * (30.0 if before % 2 == 0 else -30.0))
			if b.t == 118:
				play("chomp")
				_fx("dust", b.x + b.dir * 30.0, b.y)
			if b.t >= 150:
				_rest()
		"choke":
			if b.t == 2 or b.t == 14:
				play("cough")
			if b.t == 40:
				_land(1.0, b.x)
			if b.t == 120:
				play("cough")
				if s.eaten:
					s.eaten = false
					var away := 1.0 if b.x < 480.0 else -1.0
					_cone(b.x + away * 40.0, b.y + 4.0, away * 7.5, 8.0)
					s.cones[-1].z = 140.0
			if b.t >= 148:
				if s.roar:
					s.roar = false
					go("phase")
					play("roar")
				else:
					_rest()
		"phase":
			if b.t == 12:
				_fx("ring", b.x, b.y)
			if b.t >= 72:
				_rest()
	s.pace = move_toward(s.pace, 1.0 if walking else 0.0, 0.08)
	_shoulder()

## He is solid: a hero who walks into his fur is pushed back out, so nobody stands inside him.
func _shoulder() -> void:
	var b: Dictionary = s.boss
	if b.st == "choke":
		return
	for h in s.heroes:
		if h.z > 30.0 or absf(h.y - b.y) > 34.0 or h.st in ["down", "cheer"]:
			continue
		var dx: float = h.x - b.x
		if absf(dx) < 104.0:
			var away := 1.0 if dx > 0.0 or (dx == 0.0 and b.dir < 0) else -1.0
			h.x = clampf(h.x + away * 2.5, Kit.X_EDGE, Kit.W - Kit.X_EDGE)

func _rest() -> void:
	go("idle")
	s.rest = [52, 38, 22][s.phase - 1]
	s.combo = false

func _choose(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	s.turn += 1
	var gap: float = absf(h.x - b.x)
	var melee: String = "stomp" if rand_int(0, 1) == 0 else "sweep"
	if gap > 240.0:
		melee = "tree" if s.turn % 2 == 0 else "pull"
	var list := ["M", "pull", "tree", "M", "pull"]
	if s.phase == 2:
		list = ["M", "stink", "pull", "tree", "M", "pull"]
	elif s.phase == 3:
		list = ["hunger", "M", "pull", "stink", "hunger", "tree", "M"]
	var pick: String = list[s.turn % list.size()]
	if pick == "M":
		pick = melee
	b.dir = 1 if h.x > b.x else -1
	go(pick)
	match pick:
		"stomp":
			strike("stomp", b.x + b.dir * 46.0, b.y)
			s.combo = s.phase >= 2
		"sweep":
			strike("sweep", b.x + b.dir * 170.0, b.y)
		"tree":
			strike("tree", b.x + b.dir * 235.0, b.y)
		"pull":
			strike("pull", b.x + b.dir * 115.0, b.y)
		"stink":
			var n := 0
			for one in s.heroes:
				if one.st != "down":
					_cloud(one.x, one.y, n)
					n += 1
			if s.phase == 3:
				_cloud(rand_float(120.0, 840.0), rand_float(380.0, 460.0), n)
		"hunger":
			var room: float = (840.0 - b.x) if b.dir > 0 else (b.x - 120.0)
			strike("hunger", b.x + b.dir * 90.0, b.y, b.dir * clampf(room / 72.0, 0.0, 6.5))

func _cloud(x: float, y: float, n: int) -> void:
	var b: Dictionary = s.boss
	strike("stink", clampf(x, 70.0, 890.0), clampf(y, 372.0, 468.0))
	s.strikes[-1]["src"] = Vector2(b.x + b.dir * 40.0, b.y - 150.0)
	s.strikes[-1]["n"] = n

## The wind of the open belly: heroes and cones drift towards the mouth. Walking beats it.
func _wind() -> void:
	var b: Dictionary = s.boss
	for h in s.heroes:
		if h.st in ["down", "hurt", "cheer"]:
			continue
		h.x = move_toward(h.x, b.x + b.dir * 150.0, 1.3)
		h.y = move_toward(h.y, b.y, 0.5)
	for cn in s.cones:
		if cn.st == "floor" and absf(cn.x - b.x) > b.half + 56.0:
			cn.x = move_toward(cn.x, b.x, 0.7)
			cn.y = move_toward(cn.y, b.y, 0.3)

## The green clouds stay for a while: feet inside them walk slowly. They do not hurt after landing.
func _stink_floor() -> void:
	s.clouds = s.clouds.filter(func(cl): return s.t - cl.t0 < 260)
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		var was: Vector2 = s.was_at[i]
		if h.st == "walk" and s.over == "" and _in_cloud(h.x, h.y):
			h.x = lerpf(was.x, h.x, 0.6)
			h.y = lerpf(was.y, h.y, 0.6)
		s.was_at[i] = Vector2(h.x, h.y)

func _in_cloud(x: float, y: float) -> bool:
	for cl in s.clouds:
		var d := Vector2((x - cl.x) / 80.0, (y - cl.y) / 32.0)
		if d.length_squared() < 1.0:
			return true
	return false

func _open() -> bool:
	var b: Dictionary = s.boss
	return (b.st == "pull" and b.t >= 14 and b.t < 81) or (b.st == "hunger" and b.t >= 12 and b.t < 118)

func _mouth_world() -> Vector3:
	var b: Dictionary = s.boss
	return Vector3(b.x + b.dir * 34.0, b.y + 2.0, 140.0)

func _land(power: float, x: float) -> void:
	play("boom" if power > 0.85 else "step")
	s.thud = s.t
	s.thud_x = x
	s.thud_p = power
	s.fur_v.y += 6.0 * power
	_fx("dust" if power < 0.85 else "bigdust", x, s.boss.y + 2.0)

func _fx(kind: String, x: float, y: float) -> void:
	s.fx.append({"kind": kind, "x": x, "y": y, "t0": s.t})

func _cone(x: float, y: float, vx: float, vz: float) -> void:
	s.cone_n += 1
	s.cones.append({"x": x, "y": clampf(y, 364.0, 480.0), "z": 0.0, "vx": vx, "vy": 0.0, "vz": vz, "st": "floor" if vz == 0.0 else "fly",
		"t": 0, "n": s.cone_n, "by": 0, "from": Vector3.ZERO})

## A hero hits a cone on the floor. With the belly open the wind takes it into the mouth; else it flies where he faces.
func _cones_hit() -> void:
	for cn in s.cones:
		if cn.st == "suck":
			continue
		for h in s.heroes:
			var kind := Hero.touches(h, cn, cn.x, cn.y, 44.0, cn.z, cn.z + 70.0)
			if kind == "":
				continue
			play("knock")
			_fx("spark", cn.x, cn.y - cn.z - 22.0)
			cn.by = h.slot
			cn.t = 0
			if _open():
				cn.st = "suck"
				cn.from = Vector3(cn.x, cn.y, cn.z)
			else:
				cn.st = "fly"
				cn.vx = h.dir * 9.0
				cn.vy = 0.0
				cn.vz = 7.0 if kind == "kick" else 5.0
			break

func _cones_move() -> void:
	var b: Dictionary = s.boss
	var fight: bool = s.over == "" and b.st != "intro"
	for cn in s.cones:
		cn.t += 1
		if cn.st == "fly":
			cn.x += cn.vx
			cn.y = clampf(cn.y + cn.vy, 364.0, 480.0)
			cn.z += cn.vz
			cn.vz -= 0.55
			if cn.x < 40.0 or cn.x > 920.0:
				cn.vx = -cn.vx * 0.5
				cn.x = clampf(cn.x, 40.0, 920.0)
			if fight and cn.t > 3 and cn.z < 260.0 and absf(cn.x - b.x) < b.half + 8.0 and absf(cn.y - b.y) < 40.0 and cn.vx * (b.x - cn.x) > 0.0:
				if _open():
					cn.st = "suck"
					cn.t = 0
					cn.from = Vector3(cn.x, cn.y, cn.z)
					continue
				b.hp = maxi(b.hp - 8, 1)
				b.flash = 7
				s.score[cn.by] += 80
				play("bonk")
				_fx("spark", cn.x, cn.y - cn.z - 20.0)
				cn.vx = -cn.vx * 0.35
				cn.vz = 4.0
			if cn.z <= 0.0 and cn.vz < 0.0:
				cn.z = 0.0
				if cn.vz < -2.5:
					cn.vz = -cn.vz * 0.45
					cn.vx *= 0.6
					cn.vy *= 0.6
				else:
					cn.st = "floor"
					cn.vz = 0.0
					cn.vx = 0.0
					cn.vy = 0.0
		elif cn.st == "suck":
			var m := _mouth_world()
			var u := Kit.ease_in(Kit.span(cn.t, 0, 16))
			var f: Vector3 = cn.from
			cn.x = lerpf(f.x, m.x, u)
			cn.y = lerpf(f.y, m.y, u)
			cn.z = lerpf(f.z, m.z, u) + 50.0 * Kit.swell(u)
			if cn.t >= 16:
				if fight and _open():
					_choke(cn.by)
					s.eaten = true
					cn.st = "gone"
				else:
					cn.st = "fly"
					cn.vx = -b.dir * 4.0
					cn.vz = 3.0
	s.cones = s.cones.filter(func(cn): return cn.st != "gone")

func _choke(slot: int) -> void:
	s.strikes.clear()
	go("choke")
	play("gulp")
	s.stop = 6
	s.stop_by = slot
	s.chokes += 1
	var m := _mouth_world()
	s.hit_at = s.t
	s.hit_pos = Vector2(m.x, m.y - m.z)

## Hit stop: his body, his warnings and the fist that hit him all wait together.
func _hold() -> void:
	s.stop -= 1
	s.boss.t -= 1
	for k in s.strikes:
		var m: Dictionary = table()[k.name]
		if k.t > 0:
			k.t -= 1
			if k.t >= m.warn:
				k.x -= k.vx
				k.y -= k.vy
	var h: Dictionary = s.heroes[s.stop_by]
	if h.st in ["punch", "kick"]:
		h.t -= 1

func boss_hurt(kind: String, damage: int, h: Dictionary) -> int:
	var b: Dictionary = s.boss
	if b.st == "phase":
		return 0
	s.hit_at = s.t
	s.hit_pos = Vector2(b.x - signf(b.x - h.x) * 58.0, b.y - 96.0 - h.z)
	if kind == "air" and _open() and (h.x - b.x) * b.dir > 0.0:      # only into the mouth, never through his back
		_choke(h.slot)
		return damage * 2
	if s.stop == 0:
		s.stop = 3
		s.stop_by = h.slot
	return damage * 2 if b.st == "choke" else damage

func phase_changed(_phase: int) -> void:
	s.strikes.clear()
	s.combo = false
	if s.boss.st == "choke":
		s.roar = true
		return
	go("phase")
	play("roar")

func bot_goal(p: int) -> Dictionary:
	var b: Dictionary = s.boss
	var h: Dictionary = s.heroes[p]
	var goal := {"x": b.x, "y": b.y, "attack": b.st != "phase"}
	var gap: float = absf(h.x - b.x)
	var facing: bool = (b.x - h.x) * h.dir > 0.0
	if gap < 162.0 and (gap > 110.0 and facing or gap > 116.0):
		goal.x = h.x + signf(b.x - h.x) * (b.half + 62.0)     # already in reach: stay and hit, do not shuffle
	if b.st == "pull" and b.t < 68:
		# a player who has seen it once goes round the nearest cone and knocks it towards him
		var best := 9999.0
		for cn in s.cones:
			if cn.st == "floor" and absf(cn.x - h.x) < 380.0 and absf(cn.x - b.x) < best:
				best = absf(cn.x - b.x)
				var away := 1.0 if cn.x >= b.x else -1.0
				if (h.x - cn.x) * away > 30.0:
					goal = {"x": cn.x - away * 32.0, "y": cn.y, "attack": true}
				else:
					goal = {"x": clampf(cn.x + away * 70.0, Kit.X_EDGE, Kit.W - Kit.X_EDGE), "y": cn.y, "attack": false}
	return goal

func make_sounds() -> Dictionary:
	return {
		"step": Synth.mix([Synth.tone(70, 34, 0.26, 0.7), Synth.hiss(0.14, 0.25, 0.88)]),
		"boom": Synth.mix([Synth.tone(90, 26, 0.6, 0.9), Synth.hiss(0.5, 0.6, 0.85), Synth.tone(160, 60, 0.2, 0.3)]),
		"swish": Synth.mix([Synth.hiss(0.32, 0.5, 0.55), Synth.tone(300, 120, 0.25, 0.2, "saw")]),
		"rip": Synth.mix([Synth.hiss(0.5, 0.55, 0.3), Synth.tone(140, 60, 0.45, 0.4, "saw"), Synth.after(Synth.tone(0, 0, 0.1, 0.0), Synth.hiss(0.2, 0.4, 0.1), 0.18)]),
		"crash": Synth.mix([Synth.tone(80, 30, 0.7, 0.8), Synth.hiss(0.7, 0.7, 0.6), Synth.after(Synth.tone(0, 0, 0.05, 0.0), Synth.hiss(0.4, 0.4, 0.2), 0.1)]),
		"yawn": Synth.mix([Synth.tone(120, 70, 0.9, 0.35, "saw", 0.15), Synth.hiss(0.9, 0.25, 0.9)]),
		"wind": Synth.hiss(0.6, 0.3, 0.75),
		"chomp": Synth.mix([Synth.tone(200, 60, 0.16, 0.6, "square"), Synth.hiss(0.12, 0.5, 0.2)]),
		"roar": Synth.mix([Synth.tone(140, 65, 0.9, 0.45, "saw", 0.08), Synth.hiss(0.9, 0.4, 0.85), Synth.tone(220, 110, 0.7, 0.2, "square", 0.08)]),
		"burp": Synth.mix([Synth.tone(110, 70, 0.45, 0.55, "saw", 0.02), Synth.hiss(0.4, 0.3, 0.9)]),
		"growl": Synth.mix([Synth.tone(70, 90, 0.8, 0.5, "saw", 0.1), Synth.tone(74, 95, 0.8, 0.3, "square", 0.1)]),
		"cough": Synth.after(Synth.mix([Synth.hiss(0.14, 0.6, 0.6), Synth.tone(180, 90, 0.12, 0.4, "saw")]), Synth.mix([Synth.hiss(0.12, 0.5, 0.6), Synth.tone(170, 80, 0.1, 0.35, "saw")]), 0.18),
		"gulp": Synth.mix([Synth.tone(260, 90, 0.22, 0.6), Synth.after(Synth.tone(0, 0, 0.05, 0.0), Synth.tone(500, 900, 0.18, 0.3, "triangle"), 0.18)]),
		"knock": Synth.mix([Synth.tone(520, 380, 0.08, 0.4, "triangle"), Synth.hiss(0.05, 0.3, 0.1)]),
		"bonk": Synth.mix([Synth.tone(300, 180, 0.15, 0.5, "triangle"), Synth.hiss(0.1, 0.3, 0.6)]),
		"lick": Synth.after(Synth.tone(330, 520, 0.18, 0.25, "triangle"), Synth.tone(300, 600, 0.22, 0.25, "triangle"), 0.2),
		"snap": Synth.mix([Synth.tone(240, 80, 0.12, 0.55, "square"), Synth.hiss(0.08, 0.4, 0.2)]),
		"splat": Synth.mix([Synth.hiss(0.35, 0.45, 0.8), Synth.tone(160, 90, 0.25, 0.3, "triangle")]),
		"scratch": Synth.after(Synth.hiss(0.12, 0.35, 0.2), Synth.hiss(0.12, 0.35, 0.2), 0.16),
		"grow": Synth.after(Synth.tone(392, 392, 0.3, 0.22, "triangle", 0.04), Synth.after(Synth.tone(494, 494, 0.3, 0.22, "triangle", 0.04), Synth.tone(587, 587, 0.6, 0.24, "triangle", 0.04), 0.22), 0.22),
	}

# ---------------------------------------------------------------- the poses: x forward, y up is negative, feet at 0

func _base() -> Dictionary:
	return {"lean": 0.0, "low": 0.0, "head": Vector2.ZERO, "look": Vector2(1.0, 0.25), "lid": 1.0, "jaw": 0.0, "mouth": 0.0,
		"tongue": 0.0, "puff": 0.0, "a": Vector2(104.0, -48.0), "b": Vector2(-70.0, -58.0), "fa": Vector2(32.0, 0.0),
		"fb": Vector2(-34.0, 0.0), "sit": 0.0, "lie": 0.0, "shift": 0.0, "bristle": 0.0, "grass": 0.0, "grow": 0.0, "brow": 0.0, "tree": 0.0}

func _pose(b: Dictionary) -> Dictionary:
	var p := _base()
	var t: float = b.t
	var st: String = b.st
	var br := sin(s.t * 0.045)
	var h := nearest_hero()
	var look := Vector2((h.x - b.x) * b.dir, h.y - 100.0 - (b.y - 255.0))
	p.look = look.normalized() if look.length() > 1.0 else Vector2(1, 0)
	p.brow = [0.0, 0.55, 1.0][s.phase - 1]
	p.bristle = 0.0 if s.phase < 3 else 0.35
	var w: float = s.foot
	var pace: float = s.pace
	if st == "intro":
		w = PI * 3.0 * Kit.span(t, 10, 82)
		pace = 1.0 - Kit.span(t, 82, 92)
		var moved := 0.0
		for i in 3:
			moved += Kit.ease_io(Kit.span(t, 10 + 24 * i, 34 + 24 * i))
		p.shift = 360.0 - 120.0 * moved
	elif st == "hunger" and t > 46 and t < 118:
		w = t * 0.42
		pace = 1.0
	p.low += 3.0 * br
	p.a.y += 3.0 * br
	p.b.y -= 2.0 * br
	var sw := sin(w)
	p.fa += Vector2(26.0 * cos(w), -24.0 * maxf(sw, 0.0)) * pace
	p.fb += Vector2(-26.0 * cos(w), -24.0 * maxf(-sw, 0.0)) * pace
	p.low += (7.0 - 12.0 * absf(sw)) * pace
	p.lean += (6.0 + 6.0 * cos(w)) * pace
	p.a.x -= 18.0 * cos(w) * pace
	p.b.x += 18.0 * cos(w) * pace
	p.head.y += 3.0 * absf(sin(w - 0.5)) * pace
	match st:
		"intro":
			var blink := Kit.swell(Kit.span(t, 88, 96))
			p.lid = 1.0 - blink
			p.look = Vector2(1.0, 0.2) if t < 100 else Vector2(0.15, 1.0)
			p.mouth = Kit.ease_out(Kit.span(t, 96, 106)) * (1.0 - Kit.ease_in(Kit.span(t, 115, 118)))
			p.tongue = Kit.swell(Kit.span(t, 99, 115))
			var cross := Kit.ease_io(Kit.span(t, 102, 110))
			p.head += Vector2(4.0, 8.0) * cross
			p.brow = cross
			p.head.x += sin(t * 1.3) * 3.0 * Kit.swell(Kit.span(t, 118, 130))
		"idle":
			var sniff := Kit.swell(Kit.span(fmod(float(s.t), 230.0), 170.0, 200.0))
			p.mouth = 0.18 * sniff
			p.puff = 0.15 * sniff
		"stomp":
			var up := Kit.ease_io(Kit.span(t, 0, 30))
			var drop := Kit.ease_in(Kit.span(t, 30, 38))
			var lift := up * (1.0 - drop)
			var squash := Kit.swell(Kit.span(t, 37, 52))
			p.fa = p.fa.lerp(Vector2(70.0, -64.0), lift).lerp(Vector2(46.0, 0.0), drop)
			p.lean += -18.0 * lift + 8.0 * squash
			p.low += -10.0 * lift + 22.0 * squash
			p.a = p.a.lerp(Vector2(112.0, -168.0), lift * 0.9 + squash * 0.1)
			p.b = p.b.lerp(Vector2(-100.0, -160.0), lift * 0.9 + squash * 0.1)
			p.head += Vector2(-6.0, -6.0) * lift
			p.look = p.look.lerp(Vector2(0.6, 0.8), lift)
			p.jaw = 0.6 * squash
			p.bristle = maxf(p.bristle, squash)
		"sweep":
			var back := Kit.ease_io(Kit.span(t, 0, 32))
			var go_ := Kit.ease_out(Kit.span(t, 40, 47))
			var home := Kit.ease_io(Kit.span(t, 54, 82))
			var shake := sin(t * 2.1) * 2.0 * Kit.span(t, 30, 40) * (1.0 - go_)
			p.a = p.a.lerp(Vector2(-126.0, -46.0), back).lerp(Vector2(190.0, -16.0), go_).lerp(Vector2(104.0, -48.0), home) + Vector2(shake, 0)
			p.lean += -26.0 * back * (1.0 - go_) + 40.0 * go_ * (1.0 - home)
			p.low += 20.0 * back * (1.0 - home)
			p.b = p.b.lerp(Vector2(30.0, -120.0), back * (1.0 - go_)).lerp(Vector2(-96.0, -178.0), go_ * (1.0 - home))
			p.fa.x += 30.0 * go_ * (1.0 - home)
			p.look = p.look.lerp(Vector2(0.7, 0.7), back)
			p.jaw = 0.4 * go_ * (1.0 - home)
		"tree":
			var reach := Kit.ease_io(Kit.span(t, 0, 16))
			var rip := Kit.ease_out(Kit.span(t, 18, 30))
			var lift := Kit.ease_io(Kit.span(t, 30, 48))
			var slam := Kit.ease_in(Kit.span(t, 49, 54))
			var home := Kit.ease_io(Kit.span(t, 62, 90))
			var hold := Vector2(-84.0, -50.0).lerp(Vector2(-66.0, -224.0), rip).lerp(Vector2(-10.0, -272.0), lift).lerp(Vector2(118.0, -64.0), slam)
			p.a = p.a.lerp(hold, reach).lerp(Vector2(104.0, -48.0), home)
			p.b = p.b.lerp(hold + Vector2(-14.0, 18.0), Kit.ease_io(Kit.span(t, 22, 34)) * (1.0 - home))
			p.lean += -22.0 * reach * (1.0 - lift) + (-8.0 * lift + 40.0 * slam) * (1.0 - home)
			p.low += 28.0 * reach * (1.0 - rip) + 16.0 * slam * (1.0 - home)
			p.look = Vector2(-0.8, 0.3).lerp(Vector2(0.5, -0.8), lift).lerp(Vector2(0.8, 0.5), slam)
			p.jaw = 0.7 * Kit.swell(Kit.span(t, 16, 34)) + 0.8 * slam * (1.0 - home)
			p.tree = 1.0 if t >= 18 and t < 54 else 0.0
		"pull":
			var opened := Kit.ease_out(Kit.span(t, 4, 22))
			var snap := Kit.ease_in(Kit.span(t, 79, 82))
			var chew := absf(sin(t * 0.55)) * 0.14 * Kit.span(t, 84, 88) * (1.0 - Kit.span(t, 100, 108))
			p.mouth = opened * (1.0 - snap) * (0.93 + 0.07 * sin(t * 0.5)) + chew
			p.puff = 0.32 * opened * (1.0 - snap)
			var away := opened * (1.0 - Kit.ease_io(Kit.span(t, 84, 104)))
			p.head += Vector2(-16.0, -4.0) * away
			p.look = p.look.lerp(Vector2(-0.85, -0.55), away)
			p.lid = 1.0 - 0.4 * away
			p.brow = lerpf(p.brow, -0.4, away)
			p.lean += -12.0 * opened * (1.0 - snap) + 10.0 * Kit.swell(Kit.span(t, 80, 92))
			p.low += 6.0 * Kit.swell(Kit.span(t, 80, 92))
			p.a = p.a.lerp(Vector2(138.0, -120.0), opened * (1.0 - snap))
			p.b = p.b.lerp(Vector2(-104.0, -120.0), opened * (1.0 - snap))
		"stink":
			var roar := Kit.ease_out(Kit.span(t, 0, 24)) * (1.0 - Kit.ease_io(Kit.span(t, 40, 62)))
			p.head += Vector2(-12.0, -14.0) * roar
			p.jaw = roar
			p.look = p.look.lerp(Vector2(0.3, -1.0), roar)
			p.lid = 1.0 - 0.5 * roar
			p.a = p.a.lerp(Vector2(74.0, -206.0), roar)
			p.b = p.b.lerp(Vector2(-72.0, -198.0), roar)
			p.puff = Kit.ease_in(Kit.span(t, 6, 30)) * (1.0 - Kit.ease_out(Kit.span(t, 30, 40)))
			p.mouth = 0.65 * Kit.swell(Kit.span(t, 29, 46))
			p.lean += -14.0 * roar
		"hunger":
			var brace := Kit.ease_io(Kit.span(t, 0, 40))
			var lurch := Kit.ease_out(Kit.span(t, 40, 47))
			var stop := Kit.ease_out(Kit.span(t, 118, 126))
			var home := Kit.ease_io(Kit.span(t, 126, 150))
			p.puff = 0.6 * brace * (1.0 - home)
			p.mouth = (0.75 * brace + 0.25 * lurch) * (1.0 - Kit.ease_in(Kit.span(t, 116, 119)))
			p.lean += (-30.0 * brace * (1.0 - lurch) - 22.0 * lurch * (1.0 - stop) + 22.0 * stop) * (1.0 - home)
			p.fa.x += 22.0 * brace * (1.0 - lurch)
			var wheel := Vector2(cos(t * 0.3), sin(t * 0.3)) * 30.0
			p.a = p.a.lerp(Vector2(-60.0, -170.0) + wheel, brace * (1.0 - home))
			p.b = p.b.lerp(Vector2(-110.0, -150.0) - wheel, brace * (1.0 - home))
			p.look = p.look.lerp(Vector2(-0.6, 0.8), brace * (1.0 - home))
			p.lid = 1.0 + 0.3 * brace * (1.0 - home)
			p.brow = lerpf(p.brow, -0.6, brace * (1.0 - home))
			p.head += Vector2(-10.0, 0.0) * brace * (1.0 - home)
			p.low += 8.0 * stop * (1.0 - home)
		"choke":
			var gag := 1.0 - Kit.ease_io(Kit.span(t, 120, 146))
			p.sit = Kit.overshoot(Kit.span(t, 26, 40)) * (1.0 - Kit.ease_io(Kit.span(t, 124, 146)))
			p.lid = 1.35 - 0.85 * Kit.span(t, 30, 50) + 0.5 * Kit.span(t, 120, 130) * gag
			p.puff = (0.5 + 0.2 * sin(t * 0.8)) * (1.0 - Kit.span(t, 30, 60)) + 0.6 * Kit.swell(Kit.span(t, 110, 126))
			p.lean += 7.0 * sin(t * 0.9) * (1.0 - Kit.span(t, 22, 30))
			p.jaw = 0.4 * (1.0 - Kit.span(t, 24, 40))
			var hands := 1.0 - Kit.ease_io(Kit.span(t, 30, 44))
			p.a = p.a.lerp(Vector2(46.0, -142.0), hands).lerp(Vector2(98.0, -12.0), (1.0 - hands) * gag)
			p.b = p.b.lerp(Vector2(14.0, -152.0), hands).lerp(Vector2(-84.0, -12.0), (1.0 - hands) * gag)
			var daze := Kit.span(t, 40, 50) * (1.0 - Kit.span(t, 110, 120))
			p.head += Vector2(sin(t * 0.08) * 8.0, 8.0) * daze
			p.look = p.look.lerp(Vector2(cos(t * 0.12), sin(t * 0.12)), daze)
			p.mouth = 0.85 * Kit.swell(Kit.span(t, 117, 128))
			p.brow = lerpf(p.brow, -0.5, daze)
		"phase":
			var up := Kit.overshoot(Kit.span(t, 4, 20)) * (1.0 - Kit.ease_io(Kit.span(t, 52, 72)))
			p.jaw = up
			p.mouth = 0.9 * up
			p.a = p.a.lerp(Vector2(116.0, -226.0), up)
			p.b = p.b.lerp(Vector2(-112.0, -214.0), up)
			p.look = p.look.lerp(Vector2(0.4, -0.9), up)
			p.bristle = maxf(p.bristle, up)
			p.lean += -10.0 * up
			p.low += -8.0 * up
			p.brow = 1.0
		"defeat":
			var yawn := Kit.ease_io(Kit.span(t, 4, 40)) * (1.0 - Kit.ease_io(Kit.span(t, 50, 70)))
			p.mouth = yawn
			p.jaw = 0.7 * yawn
			p.brow = 0.0
			p.lid = 1.0 - 0.55 * Kit.span(t, 10, 60) - 0.45 * Kit.span(t, 110, 150)
			p.look = Vector2(0.4, -0.5)
			p.b = p.b.lerp(Vector2(-86.0, -236.0), yawn)
			var scratch := Kit.ease_io(Kit.span(t, 60, 70)) * (1.0 - Kit.ease_io(Kit.span(t, 104, 114)))
			p.a = p.a.lerp(Vector2(52.0 + sin(t * 0.7) * 16.0, -146.0 + cos(t * 0.7) * 6.0), scratch)
			p.head.y += 10.0 * Kit.span(t, 60, 110)
			p.sit = Kit.overshoot(Kit.span(t, 112, 136))
			p.a = p.a.lerp(Vector2(92.0, -14.0), Kit.ease_io(Kit.span(t, 112, 130)))
			p.b = p.b.lerp(Vector2(-80.0, -14.0), Kit.ease_io(Kit.span(t, 112, 130)))
			p.lie = Kit.ease_io(Kit.span(t, 146, 182))
			p.shift = (clampf(b.x, 230.0, 730.0) - b.x) * p.lie      # the hill rolls a little into the picture
			p.grass = Kit.ease_io(Kit.span(t, 168, 214))
			p.grow = Kit.overshoot(Kit.span(t, 206, 250))
	if p.sit > 0.0:
		var k: float = p.sit
		p.low += 74.0 * k
		p.fa = p.fa.lerp(Vector2(86.0, -6.0), clampf(k, 0.0, 1.0))
		p.fb = p.fb.lerp(Vector2(52.0, -2.0), clampf(k, 0.0, 1.0))
		p.lean -= 10.0 * k
	var recoil: float = maxf(b.flash - 2, 0) * 3.0
	p.lean -= recoil
	# no pose changes in one frame: the first ticks of a state blend from where the last one ended
	var kk := Kit.ease_io(Kit.span(t, 0, 9 if st != "choke" else 5))
	if kk < 1.0:
		for key in p:
			if s.from.has(key) and key != "shift":
				p[key] = lerp(s.from[key], p[key], kk)
	return p

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var b: Dictionary = s.boss
	_marks(c)
	draw_warnings(c)
	var order := []
	for h in s.heroes:
		order.append([h.y, 0, h])
	order.append([b.y + 0.5, 1, b])
	for cn in s.cones:
		order.append([cn.y + 0.2, 2, cn])
	for cl in s.clouds:
		order.append([cl.y - 0.3, 3, cl])
	order.sort_custom(func(x, y): return x[0] < y[0])
	for one in order:
		match one[1]:
			0:
				Hero.draw(c, one[2], s.t)
			1:
				_beast(c, b, s.last)
			2:
				_pinha(c, one[2])
			3:
				_cloud_body(c, one[2])
	for k in s.strikes:
		if k.name == "stink":
			_stink_flight(c, k)
	_effects(c, b)

func _w(b: Dictionary, p: Dictionary, v: Vector2) -> Vector2:
	var face: float = s.face
	if absf(face) < 0.5:          # never thinner than half
		face = 0.5 * (1.0 if b.dir > 0 else -1.0)
	return Vector2(b.x + p.shift + v.x * face, b.y + v.y)

func _beast(c: CanvasItem, b: Dictionary, p: Dictionary) -> void:
	var face: float = s.face
	if absf(face) < 0.5:          # never thinner than half
		face = 0.5 * (1.0 if b.dir > 0 else -1.0)
	var bump := Kit.swell(Kit.span(s.t - s.thud, 0, 9)) * 0.03 * float(s.thud_p)
	var lie: float = p.lie
	var grass: float = p.grass
	Kit.shadow(c, Vector2(b.x + p.shift, b.y), 240.0 + 120.0 * lie)
	var white: bool = b.flash > 5
	var lean: float = p.lean
	var low: float = p.low
	var hip := Vector2(lean * 0.25, -100.0 + low)
	var chest := Vector2(lean + 8.0, -212.0 + low * 0.85)
	var belly := hip.lerp(chest, 0.45) + Vector2(14.0 + lean * 0.1, 0.0)
	var head: Vector2 = chest + Vector2(30.0, -32.0) + p.head
	var lag: Vector2 = s.lag
	var tree_behind: bool = p.tree > 0.5 and b.t < 30
	var fur := _tone(FUR, white, grass)
	var dark := _tone(FUR_DARK, white, grass)
	var light := _tone(FUR_LIGHT, white, grass)
	if tree_behind:
		_held_tree(c, b, p)
	c.draw_set_transform(Vector2(b.x + p.shift, b.y), 0.0, Vector2(face * (1.0 + bump), 1.0 - bump))
	# two furry masses: the hump of the shoulders and the belly. Lying down they melt into one hill.
	var puff: float = p.puff
	var back := Vector2(lean * 0.9, -200.0 + low * 0.85)
	var centre := Vector2(lean * 0.45 + 10.0, -128.0 + low)
	var rx := 90.0 + 14.0 * puff
	var ry := 76.0 + 8.0 * puff
	centre = centre.lerp(Vector2(0.0, 30.0), lie)
	back = back.lerp(Vector2(-20.0, 20.0), lie)
	rx = lerpf(rx, 182.0, lie)
	ry = lerpf(ry, 126.0 + 3.0 * sin(s.t * 0.05), lie)
	var limbs := 1.0 - Kit.span(lie, 0.3, 0.8)
	var fa_now: Vector2 = p.fa
	var front_leg: bool = float(p.sit) > 0.1 or fa_now.y < -18.0
	if limbs > 0.0:
		var shoulder_b := chest + Vector2(-46.0, 20.0)
		var pb: Vector2 = p.b
		var pfa: Vector2 = p.fa
		var pfb: Vector2 = p.fb
		_arm(c, shoulder_b.lerp(centre, lie), pb.lerp(centre, lie), dark, lag, limbs, white, grass)
		_leg(c, (hip + Vector2(-32.0, 0.0)).lerp(centre, lie), pfb.lerp(centre + Vector2(-60, -40), lie), dark, lag, limbs, white, grass)
		if not front_leg:
			_leg(c, (hip + Vector2(30.0, 0.0)).lerp(centre, lie), pfa.lerp(centre + Vector2(60, -40), lie), fur, lag, limbs, white, grass)
	var tuft := lerpf(17.0 + 14.0 * float(p.bristle), 8.0, lie)
	if lie < 0.9:
		_furry(c, back, lerpf(82.0, 120.0, lie), lerpf(54.0, 90.0, lie), fur.darkened(0.08), dark, lag * 1.2, 20, tuft * 1.15, 11, 3.0)
	_furry(c, centre, rx, ry, fur, dark, lag, 26, tuft, 3, 3.0)
	# light from above, shade below, strokes of fur
	if lie < 0.9:
		c.draw_colored_polygon(_oval(back + Vector2(-14.0, -18.0), 54.0, 24.0, 0.0), Color(light, 0.55 * (1.0 - lie)))
	c.draw_colored_polygon(_cap(centre + Vector2(-16.0, -ry * 0.3), rx * 0.6, ry * 0.42, 4.0 - lie * 30.0), Color(light, 0.5))
	c.draw_colored_polygon(_cap(centre + Vector2(8.0, ry * 0.55), rx * 0.66, ry * 0.3, 4.0 - lie * 30.0), Color(dark, 0.45))
	for i in 14:
		var big := i < 7
		var at := back if big else centre
		var q := at + Vector2((Kit.noise(i + 7) - 0.5) * (130.0 if big else rx * 1.3), (Kit.noise(i + 31) - 0.55) * (70.0 if big else ry * 1.3))
		if q.y > -6.0:
			continue
		var d := Vector2(0, 1).rotated((Kit.noise(i + 3) - 0.5) * 0.8 + lag.x * 0.02) * 16.0
		c.draw_polyline(PackedVector2Array([q - d.rotated(0.45), q, q - d.rotated(-0.45)]), Color(dark, 0.8), 3.5)
		c.draw_polyline(PackedVector2Array([q - d.rotated(0.45) + Vector2(-3, -4), q + Vector2(-3, -4)]), Color(light, 0.7), 2.0)
	if grass > 0.0:
		_hill_grass(c, centre, rx, ry, grass)
	if front_leg and limbs > 0.0:
		var pfa2: Vector2 = p.fa
		_leg(c, (hip + Vector2(30.0, 0.0)).lerp(centre, lie), pfa2.lerp(centre + Vector2(60, -40), lie), fur, lag, limbs, white, grass)
	# the belly and its mouth
	var mouth_at := centre + Vector2(22.0 + lean * 0.05, 14.0)
	mouth_at = mouth_at.lerp(centre + Vector2(40.0, -40.0), lie)
	if grass < 0.6:
		c.draw_colored_polygon(_oval(mouth_at + Vector2(-2.0, -2.0), 68.0 + 10.0 * puff, 46.0 + 6.0 * puff, 0.0), Color(light.darkened(0.14), 1.0 - grass))
	_mouth(c, mouth_at, p, white, grass)
	# the head, sunk between the shoulders
	var hs := 1.12 - 0.5 * lie
	head = head.lerp(centre + Vector2(96.0, -ry * 0.7), lie)
	_head(c, head, p, white, hs, lag, grass)
	if limbs > 0.0:
		var pa: Vector2 = p.a
		_arm(c, (chest + Vector2(52.0, 22.0)).lerp(centre, lie), pa.lerp(centre, lie), fur, lag, limbs, white, grass, 1.0)
	if lie > 0.5 and float(p.grow) > 0.0:
		var top := centre + Vector2(-24.0, -ry + 8.0)
		c.draw_set_transform(Vector2.ZERO)
		_araucaria(c, _w(b, p, top), 0.0, 1.0 * float(p.grow), 1.0, false)
		for i in 6:
			var k := Kit.span(float(p.grow), 0.2 + i * 0.1, 0.5 + i * 0.1)
			if k > 0.0:
				var q := _w(b, p, centre + Vector2((Kit.noise(i + 90) - 0.5) * rx * 1.4, -ry * (0.25 + 0.5 * Kit.noise(i + 91))))
				for j in 5:
					c.draw_circle(q + Vector2.from_angle(j * TAU / 5.0) * 4.0 * k, 3.5 * k, BLOOM if i % 2 == 0 else Color("f2b0d0"))
				c.draw_circle(q, 2.5 * k, GOLD)
	c.draw_set_transform(Vector2.ZERO)
	if p.tree > 0.5 and not tree_behind:
		_held_tree(c, b, p)

func _tone(col: Color, white: bool, grass: float) -> Color:
	if white:
		return col.lerp(Color(1.0, 0.95, 0.88), 0.55)
	return col.lerp(GRASS if col != FUR_DARK else GRASS_DARK, grass) if grass > 0.0 else col

func _oval(at: Vector2, rx: float, ry: float, tilt: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		out.append(at + Vector2(cos(a) * rx, sin(a) * ry).rotated(tilt))
	return out

## The part of an oval above the floor (y < floor_y), as one convex shape.
func _cap(at: Vector2, rx: float, ry: float, floor_y: float) -> PackedVector2Array:
	var s0 := asin(clampf((floor_y - at.y) / ry, -0.98, 1.0))
	var out := PackedVector2Array()
	for i in 21:
		var a := lerpf(PI - s0, TAU + s0, i / 20.0)
		out.append(at + Vector2(cos(a) * rx, sin(a) * ry))
	return out

## A furry body: an oval, cut by the floor, with tufts round its edge. Tufts hang down and arrive late (lag).
func _furry(c: CanvasItem, at: Vector2, rx: float, ry: float, col: Color, dark: Color, lag: Vector2, n: int, tuft: float, seed_n: int, outline: float) -> void:
	var s0 := asin(clampf((4.0 - at.y) / ry, -0.98, 1.0))
	var a0 := PI - s0
	var a1 := TAU + s0
	var full := s0 > 1.5
	var tris := []
	for i in n:
		var a := lerpf(a0, a1, (i + 0.3 + 0.4 * Kit.noise(seed_n + i)) / n) if not full else TAU * (i + 0.4 * Kit.noise(seed_n + i)) / n
		var p0 := at + Vector2(cos(a - 0.15) * rx, sin(a - 0.15) * ry) * 0.94
		var p1 := at + Vector2(cos(a + 0.15) * rx, sin(a + 0.15) * ry) * 0.94
		var mid := (p0 + p1) * 0.5
		var out := (mid - at).normalized()
		if mid.y > 0.0:
			continue
		var hang := clampf(out.y + 0.6, 0.0, 1.4)
		var sway := sin(s.t * 0.06 + i * 1.7) * 1.5
		var long := tuft * (0.7 + 0.6 * Kit.noise(seed_n + i + 50)) * (1.0 + 0.4 * maxf(-out.y, 0.0))
		var tip := mid + (out + Vector2(0.0, 0.95)).normalized() * long + lag * (0.3 + 0.7 * hang) + Vector2(sway, 0)
		tris.append([p0, tip, p1, out, i % 3 == 0])
	c.draw_colored_polygon(_cap(at, rx + outline, ry + outline, 4.0 + outline), Kit.INK)
	for q in tris:
		var o: Vector2 = q[3]
		_tri(c, q[0] - o + (q[0] - q[2]).normalized() * outline, q[1] + o * outline * 1.3, q[2] - o + (q[2] - q[0]).normalized() * outline, Kit.INK)
	c.draw_colored_polygon(_cap(at, rx, ry, 4.0), col)
	for q in tris:
		_tri(c, q[0], q[1], q[2], col.darkened(0.12) if q[4] else col)
		var m: Vector2 = (q[0] + q[2]) * 0.5
		c.draw_line(m.lerp(q[1], 0.15), m.lerp(q[1], 0.8), dark, 2.0)

func _tri(c: CanvasItem, a: Vector2, b: Vector2, d: Vector2, col: Color) -> void:
	c.draw_primitive(PackedVector2Array([a, b, d]), PackedColorArray([col]), PackedVector2Array())

func _hill_grass(c: CanvasItem, at: Vector2, rx: float, ry: float, grass: float) -> void:
	for i in 26:
		var a := PI + PI * (i + 0.5) / 26.0
		var root := at + Vector2(cos(a) * rx * 0.96, sin(a) * ry * 0.96)
		if root.y > -4.0:
			continue
		var tall := (6.0 + 8.0 * Kit.noise(i + 200)) * grass
		var bend := sin(s.t * 0.05 + i) * 2.0
		c.draw_line(root, root + Vector2(bend - 2.0, -tall), GRASS_DARK.darkened(0.2), 3.0)
		c.draw_line(root + Vector2(3, 0), root + Vector2(bend + 4.0, -tall * 0.8), GRASS.lightened(0.15), 2.0)

func _mouth(c: CanvasItem, at: Vector2, p: Dictionary, white: bool, grass: float) -> void:
	var open: float = clampf(p.mouth, 0.0, 1.1)
	var w := 52.0 + 6.0 * float(p.puff)
	var ink := Kit.INK
	if grass > 0.5:
		# the hill keeps a calm smile
		c.draw_arc(at + Vector2(0, -18), 30.0, 0.5, PI - 0.5, 12, GRASS_DARK.darkened(0.3), 4.0)
		return
	var lip := _tone(LIP, white, 0.0)
	if open < 0.06:
		var sag := 3.0 if s.phase < 3 else 6.0
		var seam := PackedVector2Array([at + Vector2(-w, -4), at + Vector2(-w * 0.5, sag), at + Vector2(0, 1), at + Vector2(w * 0.5, sag), at + Vector2(w, -6)])
		c.draw_polyline(seam, ink, 11.0)
		c.draw_polyline(seam, lip, 6.0)
		c.draw_polyline(seam, ink, 2.5)
		for x in [-22.0, 18.0]:
			_tri(c, at + Vector2(x - 6, 2), at + Vector2(x, 11), at + Vector2(x + 6, 2), TOOTH)
		if s.boss.st == "choke" and s.boss.t < 120:
			Kit.Art.put(c, "south", "cone", at + Vector2(-4, 18), Color.WHITE, 0.3)
			for x in [-w * 0.55, w * 0.55]:
				Kit.disc(c, at + Vector2(x, 0), 12.0, lip, 2.5)
		if s.phase == 3 or s.boss.st == "hunger":
			var drip := fmod(s.t * 0.02, 1.0)
			var dp := at + Vector2(w * 0.4, 6.0 + 22.0 * drip)
			c.draw_line(at + Vector2(w * 0.4, 4), dp, Color(0.85, 0.95, 1.0, 0.8), 3.0)
			c.draw_circle(dp, 3.5, Color(0.85, 0.95, 1.0, 0.9))
		return
	var hgt := 8.0 + 70.0 * open
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 13:
		var u := i / 12.0
		var x := lerpf(-w, w, u)
		outer.append(at + Vector2(x, -hgt * 0.45 * sin(PI * u) - 3.0))
		inner.append(at + Vector2(x * 0.86, -hgt * 0.45 * sin(PI * u) * 0.8 - 1.0))
	for i in range(11, 0, -1):
		var u := i / 12.0
		var x := lerpf(-w, w, u)
		outer.append(at + Vector2(x, hgt * 0.55 * sin(PI * u) + 3.0))
		inner.append(at + Vector2(x * 0.86, hgt * 0.55 * sin(PI * u) * 0.8 + 1.0))
	Kit.shape(c, outer, lip, 3.0)
	c.draw_colored_polygon(inner, THROAT)
	c.draw_colored_polygon(_oval(at + Vector2(4, 4), w * 0.45, hgt * 0.25, 0.0), THROAT.darkened(0.5))
	var tooth := _tone(TOOTH, white, 0.0)
	for i in 6:
		var x := lerpf(-w * 0.72, w * 0.72, i / 5.0)
		var top := -hgt * 0.45 * sin(PI * (x / (w * 0.86) * 0.5 + 0.5)) * 0.8
		var long := 8.0 + 8.0 * minf(open, 1.0)
		Kit.shape(c, PackedVector2Array([at + Vector2(x - 6, top), at + Vector2(x + 6, top), at + Vector2(x + 5, top + long), at + Vector2(x - 5, top + long)]), tooth, 2.0)
	for i in 5:
		var x := lerpf(-w * 0.6, w * 0.6, i / 4.0)
		var bot := hgt * 0.55 * sin(PI * (x / (w * 0.86) * 0.5 + 0.5)) * 0.8
		var long := 7.0 + 7.0 * minf(open, 1.0)
		Kit.shape(c, PackedVector2Array([at + Vector2(x - 5, bot), at + Vector2(x - 4, bot - long), at + Vector2(x + 4, bot - long), at + Vector2(x + 5, bot)]), tooth, 2.0)
	var tg: float = p.tongue
	var root := at + Vector2(4, hgt * 0.25)
	if tg > 0.02:
		var tip := at + Vector2(28.0 + 22.0 * tg, hgt * 0.45 + 30.0 * tg + sin(s.t * 0.4) * 4.0)
		Kit.limb(c, root, tip, 12.0, 9.0, TONGUE, 3.0)
	else:
		c.draw_colored_polygon(_oval(root + Vector2(0, 2), w * 0.42, maxf(hgt * 0.14, 3.0), 0.0), TONGUE)

func _head(c: CanvasItem, at: Vector2, p: Dictionary, white: bool, size: float, lag: Vector2, grass: float) -> void:
	var fur := _tone(FUR, white, grass)
	var dark := _tone(FUR_DARK, white, grass)
	_furry(c, at, 42.0 * size, 36.0 * size, fur, dark, lag * 0.6, 12, 14.0 * size, 40, 3.0)
	# a crest of fur on top that flops late
	for i in 3:
		var root := at + Vector2(-12.0 + i * 10.0, -28.0) * size
		var tip := root + (Vector2(-10.0 - i * 3.0, -16.0 - 8.0 * float(p.bristle)) + lag * 0.9) * size
		_tri(c, root + Vector2(-8, 3) * size, tip + Vector2(-2, -3), root + Vector2(8, 3) * size, Kit.INK)
		_tri(c, root + Vector2(-5, 2) * size, tip, root + Vector2(5, 2) * size, fur)
	if grass > 0.5:
		# asleep in the hill: only a closed eye remains
		c.draw_arc(at + Vector2(12, 0) * size, 12.0 * size, 0.3, PI - 0.3, 10, GRASS_DARK.darkened(0.35), 4.0)
		return
	var face_col := _tone(FACE, white, 0.0)
	c.draw_colored_polygon(_oval(at + Vector2(14.0, 4.0) * size, 24.0 * size, 22.0 * size, 0.0), face_col)
	var eye := at + Vector2(15.0, -2.0) * size
	var lid: float = p.lid
	var wide := maxf(lid - 1.0, 0.0)
	var r := (13.0 + 6.0 * wide) * size
	c.draw_circle(eye, r + 2.5, Kit.INK)
	c.draw_circle(eye, r, WHITE_EYE)
	var look: Vector2 = p.look
	var iris := eye + look.limit_length(1.0) * r * 0.38
	c.draw_circle(iris, r * 0.62, EYE if s.phase < 3 else Color("ff9a2e"))
	c.draw_circle(iris, r * (0.32 - 0.12 * wide), Kit.INK)
	c.draw_circle(iris + Vector2(-2.5, -3.0) * size, 2.2 * size, Color.WHITE)
	var shut := 1.0 - clampf(lid, 0.0, 1.0)
	if shut > 0.02:
		var cut := -r + 2.0 * r * shut
		var s0 := asin(clampf(cut / (r + 1.5), -1.0, 1.0))
		var cap := PackedVector2Array()
		for i in 13:
			var a := lerpf(PI - s0, TAU + s0, i / 12.0)
			cap.append(eye + Vector2(cos(a), sin(a)) * (r + 1.5))
		if cut > -r + 1.0:
			c.draw_colored_polygon(cap, face_col)
		var half := sqrt(maxf(r * r - cut * cut, 0.0))
		c.draw_line(eye + Vector2(-half, cut), eye + Vector2(half, cut), Kit.INK, 3.0)
	var brow: float = p.brow
	c.draw_line(at + Vector2(-2.0, -18.0 - 4.0 * brow + 6.0 * maxf(-brow, 0.0)) * size, at + Vector2(32.0, -20.0 + 6.0 * brow) * size, Kit.INK, 6.0 * size)
	var jaw: float = p.jaw
	var m := at + Vector2(17.0, 18.0) * size
	if jaw > 0.08:
		var shape := _oval(m + Vector2(0, 3.0 * jaw), (6.0 + 5.0 * jaw) * size, (2.0 + 8.0 * jaw) * size, 0.0)
		Kit.shape(c, shape, THROAT, 2.5)
		for x in [-4.0, 4.0]:
			_tri(c, m + Vector2(x - 2.5, -1.0 * jaw), m + Vector2(x, 5.0 * jaw), m + Vector2(x + 2.5, -1.0 * jaw), TOOTH)
	else:
		c.draw_line(m + Vector2(-6, 0) * size, m + Vector2(6, 1) * size, Kit.INK, 3.0)

func _arm(c: CanvasItem, from: Vector2, hand: Vector2, col: Color, lag: Vector2, k: float, white: bool, grass: float, bend := -1.0) -> void:
	var elbow := Kit.joint(from, hand, 86.0, 86.0, bend)
	var r := k
	# shaggy fur all along the arm, longer underneath, swinging late; drawn as one ink layer then one colour layer
	var tufts := []
	for seg in 2:
		var a0: Vector2 = from if seg == 0 else elbow
		var a1: Vector2 = elbow if seg == 0 else hand
		var along := (a1 - a0).normalized()
		var n := along.orthogonal()
		if n.y < 0.0:
			n = -n
		var rad := (20.0 if seg == 0 else 16.0) * r
		for j in 4:
			var u := 0.15 + j * 0.24
			var root := a0.lerp(a1, u)
			var down := root + n * rad * 0.8
			var tip_d := down + (n * (12.0 + 8.0 * Kit.noise(seg * 7 + j)) + Vector2(0, 8.0) + lag * 1.2) * r
			tufts.append([down - along * 8.0 * r, tip_d, down + along * 8.0 * r])
			var up := root - n * rad * 0.8
			var tip_u := up + (-n * (6.0 + 5.0 * Kit.noise(seg * 5 + j + 20)) - along * 6.0 + lag * 0.6) * r
			tufts.append([up - along * 7.0 * r, tip_u, up + along * 7.0 * r])
	for q in tufts:
		var mid: Vector2 = (q[0] + q[2]) * 0.5
		var o: Vector2 = (q[1] - mid).normalized()
		_tri(c, q[0] + (q[0] - q[2]).normalized() * 3.0, q[1] + o * 4.0, q[2] + (q[2] - q[0]).normalized() * 3.0, Kit.INK)
	Kit.limb(c, from, elbow, 20.0 * r, 17.0 * r, col, 3.0)
	Kit.limb(c, elbow, hand, 17.0 * r, 14.0 * r, col, 3.0)
	for q in tufts:
		_tri(c, q[0], q[1], q[2], col)
		var mid: Vector2 = (q[0] + q[2]) * 0.5
		c.draw_line(mid.lerp(q[1], 0.2), mid.lerp(q[1], 0.75), col.darkened(0.35), 2.0)
	var d := (hand - elbow).normalized()
	var side := d.orthogonal()
	var palm := _tone(FACE.lerp(GRASS_DARK, grass), white, 0.0)
	Kit.disc(c, hand, 17.0 * r, palm, 3.0)
	if grass < 0.5:
		for i in 3:
			var o := side * (i - 1) * 10.0 * r
			var base := hand + d * 10.0 * r + o
			var tip := base + (d * 26.0 + side * 6.0) * r
			var claw := _tone(CLAW, white, 0.0)
			Kit.shape(c, PackedVector2Array([base - side * 5.0 * r, tip, base + side * 5.0 * r]), claw, 2.0)

func _leg(c: CanvasItem, hip: Vector2, foot: Vector2, col: Color, lag: Vector2, k: float, white: bool, grass: float) -> void:
	var ankle := foot + Vector2(0, -26.0 * k)
	var knee := Kit.joint(hip, ankle, 48.0, 48.0, 1.0)
	Kit.limb(c, hip, knee, 30.0 * k, 26.0 * k, col, 3.0)
	Kit.limb(c, knee, ankle, 26.0 * k, 22.0 * k, col, 3.0)
	for i in 3:
		var root := knee + Vector2(-14.0 + i * 14.0, 10.0) * k
		var tip := root + (Vector2(-2.0, 18.0) + lag) * k
		_tri(c, root + Vector2(-8, 0) * k, tip + Vector2(0, 3), root + Vector2(8, 0) * k, Kit.INK)
		_tri(c, root + Vector2(-6, 0) * k, tip, root + Vector2(6, 0) * k, col)
	# the foot: round and flat like a wooden mortar
	var wood := _tone(MORTAR.lerp(GRASS_DARK, grass), white, 0.0)
	var f := foot
	var sq := k
	var body := PackedVector2Array([f + Vector2(-27, -28) * sq, f + Vector2(27, -28) * sq, f + Vector2(29, -6) * sq, f + Vector2(22, 0) * sq,
		f + Vector2(-22, 0) * sq, f + Vector2(-29, -6) * sq])
	Kit.shape(c, body, wood, 3.0)
	c.draw_line(f + Vector2(-27, -14) * sq, f + Vector2(28, -14) * sq, wood.darkened(0.35), 4.0)
	c.draw_colored_polygon(_oval(f + Vector2(0, -28) * sq, 27.0 * sq, 7.0 * sq, 0.0), wood.lightened(0.2))
	for i in 3:
		Kit.disc(c, f + Vector2(12.0 + i * 7.0, -4.0) * sq, 4.0 * sq, wood.lightened(0.35), 1.5)

## The tree in his hands, in world coordinates.
func _held_tree(c: CanvasItem, b: Dictionary, p: Dictionary) -> void:
	var t: float = b.t
	var hand := _w(b, p, p.a)
	var face := 1.0 if s.face >= 0.0 else -1.0
	var rip := Kit.ease_out(Kit.span(t, 18, 30))
	var lift := Kit.ease_io(Kit.span(t, 30, 48))
	var slam := Kit.ease_in(Kit.span(t, 49, 54))
	var angle := lerpf(lerpf(-0.35, -0.65, lift), 1.5, slam) * face
	var size := 0.55 + 0.25 * rip
	if rip < 1.0:
		size *= 0.6 + 0.4 * rip
	_araucaria(c, hand + Vector2(0, 10), angle, size, 1.0, true)

## An araucaria, the pine of Parana: a straight trunk and branches that turn up at the ends like a candelabra.
## angle 0: upright. size 1: about 190 px.
func _araucaria(c: CanvasItem, base: Vector2, angle: float, size: float, alpha: float, roots: bool) -> void:
	if size <= 0.02:
		return
	var up := Vector2(0, -1).rotated(angle)
	var side := Vector2(1, 0).rotated(angle)
	var ink := Color(Kit.INK, alpha)
	var tall := 190.0 * size
	var top := base + up * tall
	if roots:
		for i in 5:
			var d := (-up).rotated((i - 2) * 0.45)
			var mid := base + d * 14.0 * size + side * (i - 2) * 3.0
			var end := base + d * (26.0 + 10.0 * Kit.noise(i)) * size + d.orthogonal() * 6.0
			c.draw_polyline(PackedVector2Array([base, mid, end]), ink, 6.0)
			c.draw_polyline(PackedVector2Array([base, mid, end]), Color(SOIL.lightened(0.2), alpha), 3.0)
		c.draw_circle(base - up * 4.0, 10.0 * size, Color(SOIL, alpha))
	c.draw_line(base, top, ink, 14.0 * size + 4.0)
	c.draw_line(base, top, Color(BARK, alpha), 14.0 * size)
	c.draw_line(base + side * 3.0 * size, top + side * 2.0 * size, Color(BARK.lightened(0.25), alpha), 4.0 * size)
	for i in 6:
		var f := 0.58 + i * 0.07
		var sgn := -1.0 if i % 2 == 0 else 1.0
		var at := base + up * tall * f
		var spread := (1.0 - (f - 0.58) * 1.6) * (1.0 + 0.2 * Kit.noise(i))
		var elbow := at + side * sgn * 42.0 * spread * size + up * 4.0 * size
		var tip := elbow + side * sgn * 10.0 * size + up * 18.0 * size
		c.draw_polyline(PackedVector2Array([at, elbow, tip]), ink, 9.0 * size + 3.0)
		c.draw_polyline(PackedVector2Array([at, elbow, tip]), Color(BARK, alpha), 9.0 * size)
		_clump(c, tip, side, up, (26.0 + 8.0 * spread) * size, 11.0 * size, alpha)
	_clump(c, top, side, up, 30.0 * size, 13.0 * size, alpha)

func _clump(c: CanvasItem, at: Vector2, side: Vector2, up: Vector2, wide: float, high: float, alpha: float) -> void:
	var pts := PackedVector2Array()
	for i in 14:
		var a := TAU * i / 14.0
		pts.append(at + side * cos(a) * wide - up * sin(a) * high)
	c.draw_colored_polygon(pts, Color(NEEDLE, alpha))
	var line := pts.duplicate()
	line.append(pts[0])
	c.draw_polyline(line, Color(Kit.INK, alpha), 2.5)
	c.draw_line(at - side * wide * 0.6 + up * high * 0.4, at + side * wide * 0.6 + up * high * 0.4, Color(NEEDLE_LIGHT, alpha), 3.0)

func _pinha(c: CanvasItem, cn: Dictionary) -> void:
	var hop := 0.0
	var age: int = s.t - s.thud
	if cn.st == "floor" and age < 14:
		hop = 16.0 * float(s.thud_p) * Kit.swell(age / 14.0) * clampf(1.0 - absf(cn.x - float(s.thud_x)) / 700.0, 0.2, 1.0)
	var z: float = cn.z + hop
	Kit.shadow(c, Vector2(cn.x, cn.y), 40.0, z)
	var spin: float = 0.0 if cn.st == "floor" and hop == 0.0 else cn.t * 0.35 * (1.0 if cn.vx >= 0.0 else -1.0)
	c.draw_set_transform(Vector2(cn.x, cn.y - z - 22.0), spin, Vector2.ONE)
	Kit.Art.put(c, "south", "cone", Vector2(0, 22.0), Color.WHITE, CONE)
	c.draw_set_transform(Vector2.ZERO)
	if _open() and cn.st == "floor" and s.boss.st != "intro":
		var a := Kit.swell(fmod(s.t * 0.06, 1.0))
		c.draw_arc(Vector2(cn.x, cn.y - z - 22.0), 28.0 + 4.0 * a, 0, TAU, 20, Color(1, 1, 1, 0.35 + 0.3 * a), 3.0)

func _stink_flight(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table().stink
	var t: int = k.t
	if t < 30 or t >= m.warn:
		return
	var src: Vector2 = k.src
	var u := Kit.ease_out(Kit.span(t, 30, m.warn))
	var p := src.lerp(Vector2(k.x, k.y - 40.0), u) + Vector2(0, -110.0 * Kit.swell(u))
	for i in 4:
		var q := p + Vector2.from_angle(i * 1.6 + t * 0.3) * 10.0 * u
		c.draw_circle(q, 13.0 + 14.0 * u, Color(Kit.INK, 0.6))
		c.draw_circle(q, 10.0 + 14.0 * u, STINK_DARK)
		c.draw_circle(q + Vector2(-3, -4), 7.0 + 10.0 * u, STINK)

func _cloud_body(c: CanvasItem, cl: Dictionary) -> void:
	var age: int = s.t - cl.t0
	var fade := 1.0 - Kit.span(age, 220, 260)
	var grow := Kit.overshoot(Kit.span(age, 0, 12))
	var at := Vector2(cl.x, cl.y)
	var n: int = cl.n
	c.draw_set_transform(at, 0.0, Vector2(1.0, 0.36))
	c.draw_circle(Vector2.ZERO, 82.0 * grow, Color(STINK_DARK, 0.3 * fade))
	c.draw_set_transform(Vector2.ZERO)
	var lift := 1.0 - 0.35 * Kit.span(age, 30, 260)
	for pass_n in 2:
		for i in 7:
			var a := i * TAU / 7.0 + Kit.noise(n + i) * 0.6
			var q := at + Vector2(cos(a) * 42.0, (sin(a) * 18.0 - 34.0 - 26.0 * Kit.noise(i + 4)) * lift) * grow + Vector2(sin(s.t * 0.05 + i) * 4.0, sin(s.t * 0.07 + i) * 3.0)
			var r := (20.0 + 10.0 * Kit.noise(n + i + 9)) * grow * (0.75 + 0.25 * lift)
			if pass_n == 0:
				c.draw_circle(q, r + 3.0, Color(Kit.INK, 0.45 * fade))
			else:
				c.draw_circle(q, r, Color(STINK_DARK, 0.7 * fade))
				c.draw_circle(q + Vector2(-4, -5), r * 0.68, Color(STINK, 0.75 * fade))
	for i in 3:
		var u := fmod(s.t * 0.012 + i / 3.0, 1.0)
		var base := at + Vector2(-30.0 + i * 30.0, -50.0 - 60.0 * u)
		var line := PackedVector2Array()
		for j in 6:
			line.append(base + Vector2(sin(j * 1.3 + s.t * 0.15) * 6.0, -j * 7.0))
		c.draw_polyline(line, Color(STINK_DARK.darkened(0.25), (1.0 - u) * fade), 4.0)
	for i in 3:
		var a: float = s.t * 0.11 + i * 2.1
		var fly := at + Vector2(cos(a) * 46.0, -60.0 + sin(a * 1.7) * 18.0)
		c.draw_circle(fly, 3.0, Color(Kit.INK, fade))
		c.draw_line(fly + Vector2(-4, -3), fly + Vector2(4, -3), Color(1, 1, 1, 0.6 * fade), 2.0)

func _marks(c: CanvasItem) -> void:
	for mk in s.marks:
		var age: float = s.t - mk.t0
		var fade: float = 1.0 - Kit.span(age, mk.life - 40.0, mk.life)
		var at := Vector2(mk.x, mk.y)
		match mk.kind:
			"crack":
				c.draw_set_transform(at, 0.0, Vector2(1.0, 0.32))
				c.draw_circle(Vector2.ZERO, 60.0, Color(0.15, 0.06, 0.18, 0.25 * fade))
				c.draw_set_transform(Vector2.ZERO)
				for i in 8:
					var a := i * TAU / 8.0 + Kit.noise(mk.n + i) * 0.5
					var p := PackedVector2Array([at])
					for j in 3:
						var r := 22.0 + 26.0 * j + 14.0 * Kit.noise(mk.n + i * 5 + j)
						var aa := a + (Kit.noise(mk.n + i * 9 + j) - 0.5) * 0.5
						p.append(at + Vector2(cos(aa) * r, sin(aa) * r * 0.3))
					c.draw_polyline(p, Color(0.12, 0.05, 0.15, 0.7 * fade), 3.0)
			"scratch":
				var dir: float = mk.dir
				for i in 3:
					var y := (i - 1) * 9.0
					var p := PackedVector2Array()
					for j in 9:
						var u := j / 8.0
						p.append(at + Vector2(dir * (-200.0 + 400.0 * u), y + sin(u * PI) * 6.0))
					c.draw_polyline(p, Color(0.12, 0.05, 0.15, 0.5 * fade), 6.0)
					c.draw_polyline(p, Color(DUST, 0.7 * fade), 2.0)
			"log":
				_log(c, at, mk.dir, fade)

## The tree after the slam: lying along the street, roots at one end, its crown splayed flat at the other.
func _log(c: CanvasItem, at: Vector2, dir: float, alpha: float) -> void:
	var ink := Color(Kit.INK, alpha)
	var root := at + Vector2(0, -9)
	var end := at + Vector2(dir * 190.0, -9)
	c.draw_set_transform(at + Vector2(dir * 120.0, 0), 0.0, Vector2(1.0, 0.25))
	c.draw_circle(Vector2.ZERO, 150.0, Color(0.08, 0.03, 0.12, 0.3 * alpha))
	c.draw_set_transform(Vector2.ZERO)
	for i in 5:
		var d := Vector2(-dir, 0).rotated((i - 2) * 0.5)
		var tip := root + d * (16.0 + 8.0 * Kit.noise(i + 3)) + Vector2(0, -2.0 * i + 4.0)
		c.draw_line(root, tip, ink, 6.0)
		c.draw_line(root, tip, Color(SOIL.lightened(0.2), alpha), 3.0)
	c.draw_line(root, end, ink, 18.0)
	c.draw_line(root, end, Color(BARK, alpha), 13.0)
	c.draw_line(root + Vector2(0, -3), end + Vector2(0, -3), Color(BARK.lightened(0.25), alpha), 3.0)
	for i in 7:
		var u := 0.55 + 0.075 * i
		var base := root.lerp(end, u)
		var side := -1.0 if i % 2 == 0 else 1.0
		var tip := base + Vector2(dir * (16.0 + 8.0 * Kit.noise(i)), side * (12.0 + 6.0 * Kit.noise(i + 9)))
		c.draw_line(base, tip, ink, 6.0)
		c.draw_line(base, tip, Color(BARK, alpha), 3.0)
		var clump := _oval(tip + Vector2(dir * 8.0, 0), 26.0, 9.0, 0.0)
		c.draw_colored_polygon(clump, Color(NEEDLE, alpha))
		clump.append(clump[0])
		c.draw_polyline(clump, ink, 2.5)
		c.draw_line(tip + Vector2(-14, -3), tip + Vector2(20, -3), Color(NEEDLE_LIGHT, alpha), 3.0)
	var crown := _oval(end + Vector2(dir * 22.0, -2), 30.0, 11.0, 0.0)
	c.draw_colored_polygon(crown, Color(NEEDLE, alpha))
	crown.append(crown[0])
	c.draw_polyline(crown, ink, 2.5)

func _effects(c: CanvasItem, b: Dictionary) -> void:
	var p: Dictionary = s.last
	for f in s.fx:
		var age: float = s.t - f.t0
		var at := Vector2(f.x, f.y)
		match f.kind:
			"dust", "bigdust":
				var big := 1.6 if f.kind == "bigdust" else 1.0
				var u := age / 40.0
				if u < 1.0:
					for i in 7:
						var side := (i - 3) / 3.0
						var q := at + Vector2(side * (20.0 + 50.0 * Kit.ease_out(u)) * big, -6.0 - 22.0 * u * Kit.noise(i + f.t0))
						var r := (9.0 + 8.0 * Kit.noise(i + 5)) * (0.6 + u) * big
						c.draw_circle(q, r, Color(DUST, 0.7 * (1.0 - u)))
			"ring":
				var u := Kit.ease_out(age / 26.0)
				if age < 26.0:
					c.draw_set_transform(at, 0.0, Vector2(1.0, 0.33))
					c.draw_arc(Vector2.ZERO, 40.0 + 150.0 * u, 0, TAU, 40, Color(Kit.INK, 0.5 * (1.0 - u)), 12.0)
					c.draw_arc(Vector2.ZERO, 40.0 + 150.0 * u, 0, TAU, 40, Color(DUST, 0.9 * (1.0 - u)), 7.0)
					c.draw_set_transform(Vector2.ZERO)
					for i in 10:
						var a := i * TAU / 10.0
						c.draw_circle(at + Vector2(cos(a) * (40.0 + 150.0 * u), sin(a) * (13.0 + 50.0 * u) - 8.0), 10.0 * (1.0 - u) + 3.0, Color(DUST, 0.6 * (1.0 - u)))
			"clods":
				for i in 8:
					var vx := (Kit.noise(i + f.t0) - 0.5) * 8.0
					var vy := -4.0 - 5.0 * Kit.noise(i + 3)
					var q := at + Vector2(vx * age, vy * age + 0.4 * age * age)
					if q.y < at.y + 4.0:
						Kit.disc(c, q, 5.0 + 3.0 * Kit.noise(i), SOIL if i % 3 else GRASS, 2.0)
			"spark":
				Kit.burst(c, at, age, 26.0, GOLD, f.t0)
			"chomp":
				if age < 12.0:
					var u := age / 12.0
					for i in 6:
						var a := i * TAU / 6.0
						c.draw_line(at + Vector2.from_angle(a) * (50.0 + 30.0 * u), at + Vector2.from_angle(a) * (66.0 + 40.0 * u), Color(Kit.INK, 1.0 - u), 5.0)
	# the wind of the open belly
	if b.st == "pull" and b.t >= 18 and b.t < 80:
		var m := _mouth_world()
		var mouth := Vector2(m.x, m.y - m.z)
		for i in 10:
			var u := fmod(s.t * 0.035 + Kit.noise(i), 1.0)
			var from := Vector2(m.x + b.dir * (120.0 + 360.0 * Kit.noise(i + 20)), m.y - 30.0 - 200.0 * Kit.noise(i + 40))
			var q0 := from.lerp(mouth, u)
			var q1 := from.lerp(mouth, minf(u + 0.12, 1.0))
			c.draw_line(q0, q1, Color(1, 1, 1, 0.55 * Kit.swell(u)), 4.0)
		for i in 5:
			var u := fmod(s.t * 0.025 + Kit.noise(i + 70), 1.0)
			var from := Vector2(m.x + b.dir * (160.0 + 300.0 * Kit.noise(i + 80)), m.y - 10.0 - 60.0 * Kit.noise(i + 81))
			var q := from.lerp(mouth, Kit.ease_in(u))
			_tri(c, q + Vector2(-5, 0), q + Vector2(0, -7).rotated(s.t * 0.3 + i), q + Vector2(5, 0), NEEDLE_LIGHT if i % 2 else DUST)
	# stars round his head while he sits choking
	if b.st == "choke" and b.t > 40 and b.t < 118:
		var hd: Vector2 = _w(b, p, Vector2(p.lean + 38.0, -252.0 + p.low * 0.85) + p.head)
		for i in 4:
			var a: float = b.t * 0.12 + i * TAU / 4.0
			_star(c, hd + Vector2(cos(a) * 50.0, -36.0 + sin(a) * 12.0), 9.0)
	for h in s.heroes:
		if _in_cloud(h.x, h.y) and h.st != "down":
			for i in 2:
				var u := fmod(s.t * 0.03 + i * 0.5, 1.0)
				var q := Vector2(h.x - 10.0 + i * 22.0, h.y - h.z - 196.0 - 26.0 * u)
				c.draw_arc(q, 6.0, 0.0, PI * 1.5, 8, Color(STINK_DARK.darkened(0.2), 1.0 - u), 3.0)
	var age2: int = s.t - s.hit_at
	Kit.burst(c, s.hit_pos, age2, 46.0 if b.st == "choke" else 34.0, GOLD if b.st == "choke" else Color("ffd0b0"), s.hit_at)

func _star(c: CanvasItem, at: Vector2, r: float) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI * 0.5 + i * TAU / 10.0
		pts.append(at + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.45))
	c.draw_colored_polygon(pts, GOLD)
	var line := pts.duplicate()
	line.append(pts[0])
	c.draw_polyline(line, Kit.INK, 2.0)
