extends "res://kit/boss.gd"
## MATINTA, in the market street of Salvador. STORYBOARD
## She is small, bent and quick, in a dark plum shawl with a feathered fringe, a blue skirt with white dots, a red head
## cloth over a silver bun, and a straw broom she uses as a cane. At night the shawl is her wings.
## 0.0-2.2 s  A two-note whistle from nowhere. A dark bird glides in from the right, flaps, grips the edge of an awning
##            and wobbles. The wings fold down and become a shawl round an old woman's shoulders; she settles it and nods.
## Fight      The whistle always says where she is. Every attack begins in her body:
##   whistle  two fingers to her lips, she leans back, cheeks full, then a thin line of sound crosses the street at head
##            height in your lane (guard, or another lane)
##   dive     on the roof she crouches and the shawl opens into wings, then she drops onto the shadow (step away)
##   feathers she shakes like a wet hen; five feathers come off the shawl and fall slowly in a fan (between them, or guard)
##   broom    on the street she sits sideways on the broom and makes three short hops, each in a new place (jump, step away)
##   shawl    phase 2: she whirls the shawl over her head and throws it flat over a lane, then yanks it back (other lane)
##   night    phase 3: she rises into the sky and the street goes dark. Only two yellow eyes and the whistle; she skims
##            the street from one side to the other, low (jump, or another lane)
## Phases     1 she lives on the roofs and comes down only to hop. 2 she stays down among you and throws the shawl.
##            3 the light goes, she is a bird most of the time.
## Weakness   Now and then shutters open and a steaming cup of coffee appears on a window sill. She sees it too and flies
##            to it. Get there first and take it: she comes down, bows, holds out both hands and waits, off guard, and every
##            blow counts double. Then she snatches it with a wink. If she gets it first she drinks it and gets life back.
## Hits       She stops for 4 ticks, white, leans away; the shawl swings after her body.
## Defeat     She flutters down to a window, takes a cup at last, sits on the curb and drinks it with closed eyes. She puts
##            the cup down, nods to you, the shawl opens into wings and she flies away slowly. The empty cup stays.
const SHAWL := Color("33203f")
const SHAWL_LIT := Color("634077")
const FRINGE := Color("c9963c")
const SKIRT := Color("2c4c8c")
const DOT := Color("f3ead8")
const BLOUSE := Color("f2e8d6")
const SKIN := Color("8d5838")
const HAIR := Color("dcd8d4")
const SCARF := Color("c0392f")
const AMBER := Color("ffc53a")
const BEAK := Color("cbb68c")
const STRAW := Color("ddb052")
const STICK := Color("7a4a2a")
const CUP := Color("f5f2ea")
const RIM := Color("2f6fb5")
const NIGHT := Color(0.06, 0.04, 0.16)
const WALLS := [Color("4cb2a6"), Color("eab14c"), Color("e27c8c")]
const SILLS := [205.0, 452.0, 868.0]
const PERCH := [[300.0, 213.0], [548.0, 213.0], [760.0, 222.0], [84.0, 222.0], [886.0, 218.0]]
const ROOF_Y := 380.0     # the floor line under the edges of the awnings
const SILL_Y := 300.0     # where a cup stands on the screen
const WALL_TOP := 232.0
const SIZE := 1.22        # she is drawn this much larger than her joints say

func info() -> Dictionary:
	return {"kind": "boss", "title": "Matinta", "city": "salvador", "seconds": 99, "intro": 132, "outro": 400}

func start() -> void:
	s.boss = {"x": 1060.0, "y": ROOF_Y, "z": 260.0, "half": 36.0, "tall": 160.0, "hp": 385 if s.players == 1 else 890, "dir": -1}
	s.rest = 40
	s.turn = 0
	s.roof = true
	s.moves = 0
	s.from = [0.0, 0.0, 0.0]
	s.to = [0.0, 0.0, 0.0]
	s.len = 30
	s.after = "perch"
	s.cup = {"st": "none", "at": 0, "t": 0, "by": -1}
	s.cup_next = 132 + 520
	s.wing = 1.0
	s.bird = 1.0
	s.dark = 0.0
	s.dusk = 0.0
	s.hit_at = -100
	s.hit_x = 0.0
	s.hit_y = 0.0
	s.sx = 0.0          # where the thrown shawl lies
	s.sy = 0.0
	s.lane = 420.0
	s.hop_from = [0.0, 0.0]
	s.hop_to = [0.0, 0.0]
	s.end_from = [0.0, 0.0, 0.0]
	s.drank = 0
	s.lead = rand_int(0, 1)      # whose turn it is when both reach the cup together

func moves() -> Dictionary:
	return {
		"whistle": {"warn": 30, "live": 74, "wide": 70, "deep": 36, "damage": 10, "guard": true, "jump": false},
		"dive": {"warn": 36, "live": 8, "wide": 140, "deep": 70, "damage": 16, "guard": false, "jump": false},
		"feathers": {"warn": 52, "live": 8, "wide": 56, "deep": 34, "damage": 11, "guard": true, "jump": false},
		"broom": {"warn": 28, "live": 6, "wide": 124, "deep": 60, "damage": 12, "guard": false, "jump": true},
		"shawl": {"warn": 40, "live": 30, "wide": 300, "deep": 46, "damage": 13, "guard": false, "jump": false},
		"night": {"warn": 54, "live": 92, "wide": 120, "deep": 48, "damage": 16, "guard": false, "jump": true},
	}

func poses() -> Array:
	return [["intro", "a dark bird glides in, flaps, grips the awning edge and wobbles; the wings fold down into a shawl and an old woman stands and nods, 132 ticks"],
		["perch", "stands bent on the awning edge, leaning on the broom, looking down, shawl fringe lifting in the wind, loop of 90"],
		["walk", "small quick steps, the broom taps the stones every 20 ticks, she never stops, loop of 40"],
		["fly", "the shawl is spread as two wings, the skirt has folded into a tail, the broom is held in the feet, flaps every 18 ticks"],
		["land", "feet first, wings back to brake, a squash, then the wings fold down into the shawl, 16 ticks"],
		["whistle", "two fingers to the lips, head and body lean back, the cheeks fill for 30 ticks, then a sharp forward snap, 74"],
		["dive", "crouches on the edge, the shawl opens upward into wings for 24 ticks, drops head first in 12, lands with a squash, 58"],
		["feathers", "shakes from head to hem like a wet hen for 28 ticks, the shawl puffed, five feathers come off, 64"],
		["broom", "the broom swings under her and she sits on it sideways, three hops of 30 ticks, knees tucked in the air, 112"],
		["shawl", "both hands over the head, the shawl whirls for 30 ticks, she throws it, stands in her blouse, then yanks it back, 100"],
		["night", "wings wide, she climbs out of the picture in 30 ticks; in the dark only two yellow eyes, then she skims the street low, 146"],
		["ask", "lands before the one with the cup, bows, both hands out like a bowl, eyes big and patient, a cup in a thought cloud, 150"],
		["snatch", "one hand darts out, she winks, drinks it in one go with the head back, 32"],
		["sip", "at the window both hands round the cup, eyes closed, small sips, a happy shiver, 80"],
		["hurt", "white for 4 ticks, leans away, the shawl swings after the body"],
		["phase", "rises on her toes, the shawl opens into wings, head up, one long whistle, 70"],
		["defeat", "flutters down to a window, takes the cup, sits on the curb, drinks with closed eyes, sets the cup down, nods, the shawl opens and she flies away slowly, 400"]]

# ---------------------------------------------------------------- behaviour

func step(inputs: Array) -> void:
	super(inputs)
	var b: Dictionary = s.boss
	if s.t < intro_ticks():
		_intro(b)
	elif s.over == "win":
		_defeat(b)
	elif s.over != "":
		s.dark = move_toward(s.dark, 0.0, 0.03)
	if s.over == "":
		var aim := _aim(b)
		s.bird = move_toward(s.bird, aim.x, 0.065)
		s.wing = move_toward(s.wing, aim.y, 0.09)
	elif s.over == "win":
		var aim := _aim(b)
		s.bird = move_toward(s.bird, aim.x, 0.03)
		s.wing = move_toward(s.wing, aim.y, 0.05)

func _intro(b: Dictionary) -> void:
	var t: int = s.t
	if t == 4 or t == 50:
		play("whistle")
	if t < 72:
		var u := Kit.ease_io(Kit.span(t, 8, 72))
		b.x = lerpf(1080.0, 548.0, u)
		b.z = lerpf(300.0, 167.0, u) + 40.0 * sin(u * PI)
		if t % 18 == 0:
			play("flap")
	else:
		b.x = 548.0
		b.z = 167.0
	if t == 72:
		play("tap")
	b.dir = -1

## Where the body is between woman and bird: x = bird, y = wings.
func _aim(b: Dictionary) -> Vector2:
	var t: int = b.t
	match b.st:
		"intro":
			if s.t < 86:
				return Vector2(1.0, 1.0)
			return Vector2(0.0, 0.0)
		"fly", "night":
			return Vector2(1.0, 1.0)
		"dive":
			if t < 20:
				return Vector2(0.0, 1.0)
			if t < 36:
				return Vector2(1.0, 0.7)
			return Vector2(0.0, 0.0)
		"feathers":
			return Vector2(0.0, 0.55 if t < 30 else 0.0)
		"phase":
			return Vector2(0.0, 1.0 if t < 56 else 0.0)
		"broom":
			return Vector2(0.0, 0.25)
		"defeat":
			if t < 20:
				return Vector2(0.0, 0.0)
			if t < 76:
				return Vector2(0.35, 0.9)
			if t < 300:
				return Vector2(0.0, 0.0)
			return Vector2(1.0, 1.0)
	return Vector2(0.0, 0.0)

func boss_tick() -> void:
	var b: Dictionary = s.boss
	if b.flash > 3 and b.st in ["walk", "perch", "ask", "sip"]:   # hit stop
		b.t -= 1
		return
	_cup_tick(b)
	var dark_aim := 0.0
	var h := nearest_hero()
	match b.st:
		"idle":
			go("perch")
			s.roof = true
			s.rest = 30
		"perch":
			b.dir = 1 if h.x > b.x else -1
			if b.t >= s.rest:
				_roof_move(h)
		"walk":
			b.dir = 1 if h.x > b.x else -1
			var side := -1.0 if h.x > b.x else 1.0
			var spot := clampf(h.x + side * 150.0, 70.0, 890.0)
			if absf(spot - b.x) < 30.0:
				spot = b.x
			b.x = move_toward(b.x, spot, 1.7)
			b.y = move_toward(b.y, h.y, 1.0)
			if b.t % 20 == 0:
				play("tap")
			if b.t >= s.rest:
				_street_move(h)
		"fly":
			var u := Kit.ease_io(Kit.span(b.t, 0, s.len))
			b.x = lerpf(s.from[0], s.to[0], u)
			b.y = lerpf(s.from[1], s.to[1], u)
			b.z = lerpf(s.from[2], s.to[2], u) + sin(u * PI) * minf(70.0, 20.0 + absf(s.to[0] - s.from[0]) * 0.15)
			if absf(s.to[0] - s.from[0]) > 4.0:
				b.dir = 1 if s.to[0] > s.from[0] else -1
			if b.t % 18 == 1:
				play("flap")
			if b.t >= s.len:
				b.z = s.to[2]
				s.roof = s.to[2] > 1.0
				s.moves = 0
				play("tap")
				var next: String = s.after
				go(next)
				_rest_for(next)
		"whistle":
			if b.t == 30:
				play("whistle")
			if b.t >= 74:
				_settle()
		"dive":
			if b.t == 18:
				play("flap")
			if b.t > 24 and b.t <= 36:
				var u := Kit.ease_in(Kit.span(b.t, 24, 36))
				b.x = lerpf(s.from[0], s.to[0], u)
				b.y = lerpf(s.from[1], s.to[1], u)
				b.z = lerpf(s.from[2], 0.0, u)
			if b.t == 36:
				play("thud")
				s.roof = false
				s.moves = 0
			if b.t >= 58:
				go("walk")
				_rest_for("walk")
		"feathers":
			if b.t == 6 or b.t == 16:
				play("flap")
			if b.t == 26:
				play("feather")
			if b.t >= 64:
				_settle()
		"broom":
			var ht: int = b.t - 8
			if ht >= 0 and ht < 90:
				var hop: int = ht % 30
				if hop == 0:
					s.hop_from = [b.x, b.y]
					var to_x: float = clampf(b.x + clampf(h.x - b.x, -230.0, 230.0), 60.0, 900.0)
					var to_y: float = clampf(h.y, 362.0, 478.0)
					s.hop_to = [to_x, to_y]
					strike("broom", to_x, to_y)
				var u := Kit.ease_io(Kit.span(hop, 6, 28))
				b.x = lerpf(s.hop_from[0], s.hop_to[0], u)
				b.y = lerpf(s.hop_from[1], s.hop_to[1], u)
				b.z = 96.0 * sin(u * PI)
				if absf(s.hop_to[0] - s.hop_from[0]) > 2.0:
					b.dir = 1 if s.hop_to[0] > s.hop_from[0] else -1
				if hop == 28:
					b.z = 0.0
					play("tap")
				if hop == 6:
					play("flap")
			if b.t >= 112:
				b.z = 0.0
				go("walk")
				_rest_for("walk")
		"shawl":
			if b.t == 2 or b.t == 14 or b.t == 26 or b.t == 30 or b.t == 72:
				play("swish")
			if b.t >= 100:
				_settle()
		"night":
			dark_aim = 1.0
			if b.t <= 30:
				var u := Kit.ease_in(Kit.span(b.t, 0, 30))
				b.z = lerpf(s.from[2], 520.0, u)
				if b.t % 12 == 1:
					play("flap")
			if b.t >= 31 and b.t <= 54:      # the eyes glide in to the point where the blow starts
				b.x = lerpf(s.to[0], 50.0 if s.to[0] < 480.0 else 910.0, Kit.ease_out(Kit.span(b.t, 31, 52)))
			if b.t == 31:
				b.y = s.lane
				b.z = 56.0
				b.dir = 1 if s.to[0] < 480.0 else -1
			if b.t == 40:
				play("whistle")
			if b.t > 54:
				b.x += b.dir * 12.0
			if b.t == 56:
				play("swish")
			if b.t >= 146:
				var p: Array = PERCH[_far_perch()]
				_fly_to(p[0], ROOF_Y, ROOF_Y - p[1], 44, "perch")
				s.from = [clampf(b.x, -120.0, 1080.0), b.y, 220.0]
		"ask":
			var holder := _holder()
			if holder.is_empty():
				go("snatch")
			else:
				b.dir = 1 if holder.x > b.x else -1
				var side := -1.0 if holder.x > b.x else 1.0
				var spot: float = clampf(holder.x + side * 96.0, 50.0, 910.0)
				b.x = move_toward(b.x, spot, 1.4)
				b.y = move_toward(b.y, holder.y, 1.0)
				if b.t == 20 or b.t == 90:
					play("chuckle")
				if b.t >= 150:
					go("snatch")
		"snatch":
			if b.t == 8:
				var cup: Dictionary = s.cup
				if cup.st == "held":
					cup.st = "hers"
					cup.t = 0
				play("clink")
			if b.t == 14:
				play("sip")
			if b.t >= 32:
				_cup_done()
				go("walk")
				_rest_for("walk")
		"sip":
			var cup: Dictionary = s.cup
			if b.t == 1:
				if cup.st == "ready":
					cup.st = "hers"
					cup.t = 0
					play("clink")
				elif cup.st == "held":
					go("ask")
					return
				else:
					go("walk")
					_rest_for("walk")
					return
			if b.t == 24 or b.t == 50:
				play("sip")
			if b.t == 52:
				var top: int = [b.max, b.max * 2 / 3, b.max / 3][s.phase - 1]
				b.hp = mini(b.hp + 18, maxi(top, b.hp))
				s.drank += 1
				play("chuckle")
			if b.t >= 80:
				_cup_done()
				go("walk")
				_rest_for("walk")
		"phase":
			if b.t >= 70:
				_settle()
	s.dark = move_toward(s.dark, dark_aim, 0.035)
	s.dusk = move_toward(s.dusk, 1.0 if s.phase == 3 else 0.0, 0.01)

func _rest_for(state: String) -> void:
	if state == "perch":
		s.rest = [46, 30, 36][s.phase - 1]
	else:
		s.rest = [36, 22, 30][s.phase - 1]

## Ends an attack where she is: on the roof, on the street, or in the air on the way to a roof.
func _settle() -> void:
	var b: Dictionary = s.boss
	if s.roof:
		go("perch")
		_rest_for("perch")
	elif b.z > 2.0:
		var p: Array = PERCH[_near_perch()]
		_fly_to(p[0], ROOF_Y, ROOF_Y - p[1], 36, "perch")
	else:
		go("walk")
		_rest_for("walk")

func _fly_to(x: float, y: float, z: float, ticks: int, after: String) -> void:
	var b: Dictionary = s.boss
	s.from = [b.x, b.y, b.z]
	s.to = [x, y, z]
	s.len = ticks
	s.after = after
	s.roof = false
	go("fly")

func _near_perch() -> int:
	var best := 0
	for i in PERCH.size():
		if absf(PERCH[i][0] - s.boss.x) < absf(PERCH[best][0] - s.boss.x):
			best = i
	return best

func _far_perch() -> int:
	var h := nearest_hero()
	var best := 0
	for i in PERCH.size():
		if absf(PERCH[i][0] - h.x) > absf(PERCH[best][0] - h.x):
			best = i
	return best

func _holder() -> Dictionary:
	var cup: Dictionary = s.cup
	if cup.st != "held":
		return {}
	return s.heroes[cup.by]

## A cup on the sill or in a hand comes first.
func _cup_call() -> bool:
	var b: Dictionary = s.boss
	var cup: Dictionary = s.cup
	if cup.st == "held":
		var holder := _holder()
		var side := -1.0 if holder.x > b.x else 1.0
		var x: float = clampf(holder.x + side * 96.0, 50.0, 910.0)
		_fly_to(x, holder.y, 0.0, 26 + int(absf(x - b.x) / 14.0), "ask")
		return true
	if cup.st == "ready" and cup.t >= 70:
		var x: float = SILLS[cup.at] + (34.0 if b.x > SILLS[cup.at] else -34.0)
		_fly_to(x, 362.0, 0.0, 30 + int(absf(x - b.x) / 9.0), "sip")
		return true
	return false

func _roof_move(h: Dictionary) -> void:
	if _cup_call():
		return
	s.turn += 1
	s.moves += 1
	var pick := "whistle"
	match s.phase:
		1:
			pick = "dive" if s.moves > 2 else ["whistle", "feathers"][(s.turn + rand_int(0, 1)) % 2]
		2:
			pick = "dive" if s.moves > 1 else "whistle"
		3:
			pick = "dive" if s.moves > 2 else ["night", "feathers", "night"][(s.turn + rand_int(0, 1)) % 3]
	_launch(pick, h)

func _street_move(h: Dictionary) -> void:
	if _cup_call():
		return
	s.turn += 1
	s.moves += 1
	var b: Dictionary = s.boss
	var pick := "broom"
	match s.phase:
		1:
			if s.moves > 2:
				var p: Array = PERCH[_far_perch()]
				_fly_to(p[0], ROOF_Y, ROOF_Y - p[1], 40, "perch")
				return
			pick = ["broom", "whistle"][(s.turn + rand_int(0, 1)) % 2]
		2:
			if s.moves > 5:
				var p: Array = PERCH[_far_perch()]
				_fly_to(p[0], ROOF_Y, ROOF_Y - p[1], 40, "perch")
				return
			pick = ["broom", "shawl", "whistle", "shawl", "broom"][(s.turn + rand_int(0, 1)) % 5]
			if pick == "shawl" and absf(h.x - b.x) > 330.0:
				pick = "broom"
		3:
			pick = "night" if s.moves > 2 else ["shawl", "broom"][(s.turn + rand_int(0, 1)) % 2]
	_launch(pick, h)

func _launch(pick: String, h: Dictionary) -> void:
	var b: Dictionary = s.boss
	b.dir = 1 if h.x > b.x else -1
	go(pick)
	match pick:
		"whistle":
			strike("whistle", b.x + b.dir * 40.0, clampf(h.y, 362.0, 478.0), b.dir * 12.0)
		"dive":
			var x: float = clampf(h.x, 70.0, 890.0)
			var y: float = clampf(h.y, 364.0, 476.0)
			s.from = [b.x, b.y, b.z]
			s.to = [x, y, 0.0]
			b.dir = 1 if x > b.x else -1
			strike("dive", x, y)
		"feathers":
			for i in 5:
				var x: float = clampf(h.x + (i - 2) * 92.0, 40.0, 920.0)
				var y: float = clampf(h.y + (22.0 if i % 2 == 0 else -22.0), 360.0, 482.0)
				strike("feathers", x, y)
		"shawl":
			s.sx = clampf(b.x + b.dir * 210.0, 170.0, 790.0)
			s.sy = clampf(h.y, 364.0, 476.0)
			strike("shawl", s.sx, s.sy)
		"night":
			s.lane = clampf(h.y, 364.0, 476.0)
			var from_left: bool = h.x > 480.0
			s.from = [b.x, b.y, b.z]
			s.to = [-30.0 if from_left else 990.0, s.lane, 56.0]
			strike("night", 50.0 if from_left else 910.0, s.lane, 12.0 if from_left else -12.0)

func _cup_tick(b: Dictionary) -> void:
	var cup: Dictionary = s.cup
	cup.t += 1
	match cup.st:
		"none":
			if s.t >= s.cup_next and b.st != "phase":
				var far := [0, 1, 2]
				far.sort_custom(func(i, j): return absf(SILLS[i] - b.x) > absf(SILLS[j] - b.x))
				cup.at = far[rand_int(0, 1)]
				cup.st = "open"
				cup.t = 0
				play("creak")
		"open":
			if cup.t >= 34:
				cup.st = "ready"
				cup.t = 0
				play("clink")
		"ready":
			var near := []
			for h in s.heroes:
				if not h.st in ["down", "hurt", "cheer"] and absf(h.x - SILLS[cup.at]) < 42.0 and h.y < 386.0:
					near.append(h.slot)
			if not near.is_empty():
				cup.st = "held"
				cup.by = near[0]
				if near.size() > 1:
					cup.by = s.lead
					s.lead = 1 - s.lead
				cup.t = 0
				play("clink")
		"held":
			var holder: Dictionary = s.heroes[cup.by]
			if holder.st == "down":
				_cup_done()
		"gone":
			if cup.t >= 40:
				cup.st = "none"
				cup.t = 0

func _cup_done() -> void:
	var cup: Dictionary = s.cup
	cup.st = "gone"
	cup.t = 0
	cup.by = -1
	s.cup_next = s.t + rand_int(620, 820)

func boss_hurt(_kind: String, damage: int, _hero: Dictionary) -> int:
	var b: Dictionary = s.boss
	if b.st in ["intro", "phase", "fly"] or (b.st == "night" and b.t < 54):
		return 0
	s.hit_at = s.t
	s.hit_x = b.x
	s.hit_y = b.y - b.z - 80.0
	if b.st == "ask":
		return damage * 2
	return damage

func phase_changed(_phase: int) -> void:
	s.strikes.clear()
	var b: Dictionary = s.boss
	if s.cup.st == "hers":        # the change of mood ends her coffee, and the next cup will come
		_cup_done()
	if b.st == "night":
		b.x = clampf(b.x, 80.0, 880.0)
		b.y = s.lane
		b.z = 120.0
	go("phase")
	play("long")

func bot_goal(_p: int) -> Dictionary:
	var b: Dictionary = s.boss
	var cup: Dictionary = s.cup
	if cup.st == "ready" or cup.st == "open":
		return {"x": SILLS[cup.at], "y": 364.0, "attack": false}
	if s.roof or b.st in ["fly", "night", "phase", "intro"] or b.z > 30.0:
		return {"x": clampf(b.x + (170.0 if b.x < 480.0 else -170.0), 90.0, 870.0), "y": 420.0, "attack": false}
	return {"x": b.x, "y": b.y, "attack": true}

func _defeat(b: Dictionary) -> void:
	var t: int = b.t
	var cup: Dictionary = s.cup
	s.dark = move_toward(s.dark, 0.0, 0.03)
	s.dusk = move_toward(s.dusk, 0.0, 0.01)
	if t == 0:
		s.end_from = [b.x, b.y, b.z]
		# the window farthest from the cheering heroes, so that nobody stands in front of her last cup
		var best := 0
		var room := -1.0
		for i in 3:
			var seat_i: float = SILLS[i] + (46.0 if SILLS[i] < 800.0 else -46.0)
			var gap := 2000.0
			for h in s.heroes:
				gap = minf(gap, absf(h.x - seat_i))
			if gap > room:
				room = gap
				best = i
		cup.at = best
		cup.st = "open"
		cup.t = 0
		cup.by = -1
		play("creak")
	var seat: float = SILLS[cup.at] + (46.0 if SILLS[cup.at] < 800.0 else -46.0)
	if t <= 300:
		var u := Kit.ease_io(Kit.span(t, 20, 76))
		b.x = lerpf(s.end_from[0], seat, u)
		b.y = lerpf(s.end_from[1], 368.0, u)
		b.z = lerpf(s.end_from[2], 0.0, u) + sin(u * PI) * 40.0
		# she faces the window to take the cup, then turns to the street as she sits down on the curb
		var to_sill: int = -1 if SILLS[cup.at] < seat else 1
		b.dir = to_sill if t < 100 else -to_sill
	else:
		var f := Kit.ease_in(Kit.span(t, 300, 400))
		b.z = 560.0 * f + 20.0 * Kit.swell(Kit.span(t, 300, 330))
		b.x = seat + (1.0 if seat < 480.0 else -1.0) * 220.0 * f
		b.dir = 1 if seat < 480.0 else -1
	cup.t += 1
	if cup.st == "open" and cup.t >= 30:
		cup.st = "ready"
		play("clink")
	if t == 88:
		cup.st = "hers"
		cup.t = 0
	if t == 150 or t == 190 or t == 226:
		play("sip")
	if t == 240:
		play("sigh")
	if t == 268:
		cup.st = "curb"
	if t == 290:
		play("chuckle")
	if t > 300 and t % 18 == 4:
		play("flap")

func make_sounds() -> Dictionary:
	return {
		"whistle": Synth.after(Synth.tone(1700, 2500, 0.16, 0.22, "sine", 0.02), Synth.tone(2500, 1400, 0.38, 0.22, "sine", 0.02), 0.2),
		"long": Synth.mix([Synth.tone(1400, 3000, 1.0, 0.2, "sine", 0.08), Synth.tone(1420, 3050, 1.0, 0.1, "triangle", 0.1)]),
		"flap": Synth.mix([Synth.hiss(0.14, 0.32, 0.75), Synth.tone(160, 90, 0.1, 0.15)]),
		"thud": Synth.mix([Synth.tone(110, 40, 0.28, 0.7), Synth.hiss(0.22, 0.45, 0.8)]),
		"tap": Synth.mix([Synth.tone(240, 100, 0.1, 0.45, "triangle"), Synth.hiss(0.08, 0.25, 0.5)]),
		"swish": Synth.hiss(0.32, 0.32, 0.25),
		"feather": Synth.tone(900, 520, 0.4, 0.12, "sine", 0.06),
		"creak": Synth.tone(300, 390, 0.32, 0.18, "saw", 0.02),
		"clink": Synth.mix([Synth.tone(2400, 2380, 0.3, 0.22), Synth.tone(3150, 3120, 0.22, 0.13)]),
		"sip": Synth.after(Synth.tone(330, 210, 0.14, 0.2, "triangle"), Synth.tone(350, 220, 0.16, 0.2, "triangle"), 0.18),
		"chuckle": Synth.after(Synth.tone(560, 500, 0.07, 0.2, "triangle"), Synth.after(Synth.tone(600, 520, 0.07, 0.2, "triangle"), Synth.tone(640, 540, 0.09, 0.2, "triangle"), 0.11), 0.11),
		"sigh": Synth.mix([Synth.hiss(0.8, 0.18, 0.9), Synth.tone(420, 240, 0.7, 0.1)]),
	}

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var b: Dictionary = s.boss
	_houses(c)
	var dim: float = maxf(0.32 * s.dusk, 0.8 * s.dark)
	if dim > 0.01:
		c.draw_rect(Rect2(0, 0, Kit.W, Kit.H), Color(NIGHT, dim))
		_sky(c, dim)
	draw_warnings(c)
	var order := []
	for h in s.heroes:
		order.append([h.y, 0, h])
	order.append([b.y, 1, b])
	for k in s.strikes:
		if k.name in ["shawl", "broom", "dive"]:
			order.append([k.y - 40.0, 2, k])
		else:
			order.append([k.y + 1.0, 2, k])
	order.sort_custom(func(p, q): return p[0] < q[0])
	for one in order:
		if one[1] == 0:
			Hero.draw(c, one[2], s.t)
			_held_cup(c, one[2])
		elif one[1] == 1:
			_matinta(c, b)
		else:
			_strike(c, one[2])
	if b.st == "shawl" and b.t >= 70 and b.t < 92:
		var u := Kit.ease_in(Kit.span(b.t, 70, 92))
		var hand := Vector2(b.x + b.dir * 30.0, b.y - b.z - 96.0)
		_cloth(c, Vector2(s.sx, s.sy - 8.0).lerp(hand, u), 150.0 * (1.0 - u * 0.8), 22.0 * (1.0 - u * 0.5), 1.0 + u * 2.0)
	var age: int = s.t - s.hit_at
	Kit.burst(c, Vector2(s.hit_x, s.hit_y), age, 40.0, AMBER if b.st == "ask" else Color("e9d6ff"), s.hit_at)

# the little houses at the back of the street, each with a window and a sill

func _houses(c: CanvasItem) -> void:
	var cup: Dictionary = s.cup
	for i in 3:
		var x: float = SILLS[i]
		var wall: Color = WALLS[i]
		var base := 356.0
		var trim := Color("fbf3e4")
		# the shadow it throws on the pavement, away from the sun
		c.draw_colored_polygon(PackedVector2Array([Vector2(x - 36, base - 1), Vector2(x + 53, base - 1), Vector2(x + 82, base + 17), Vector2(x - 4, base + 17)]), Color(0.12, 0.05, 0.2, 0.34))
		# its side: the wall and the end of the roof go back 18 px, darker, with the shade of the cornice
		var side := PackedVector2Array([Vector2(x + 34, WALL_TOP - 12), Vector2(x + 52, WALL_TOP - 1), Vector2(x + 52, base - 9), Vector2(x + 34, base)])
		c.draw_colored_polygon(side, wall.darkened(0.42))
		c.draw_colored_polygon(PackedVector2Array([side[0], side[1], side[1] + Vector2(0, 17), side[0] + Vector2(0, 26)]), wall.darkened(0.6))
		c.draw_colored_polygon(PackedVector2Array([side[3] - Vector2(0, 13), side[2] - Vector2(0, 11), side[2], side[3]]), trim.darkened(0.5))
		c.draw_line(Vector2(x + 43, WALL_TOP + 30), Vector2(x + 43, base - 18), wall.darkened(0.52), 2)
		c.draw_polyline(side, Kit.INK, 3)
		c.draw_line(Vector2(x - 36, base + 1), Vector2(x + 36, base + 1), Color(0.1, 0.04, 0.16, 0.6), 4)
		# a narrow old house front: pilasters, a cornice, a window with a stone sill
		Kit.box(c, Rect2(x - 34, WALL_TOP, 68, base - WALL_TOP), wall, 3)
		c.draw_rect(Rect2(x - 34, WALL_TOP, 68, 5), wall.lightened(0.2))
		for j in 5:     # worn plaster
			var p := Vector2(x - 24 + Kit.noise(i * 9 + j) * 44, WALL_TOP + 76 + Kit.noise(i * 9 + j + 3) * 36)
			c.draw_rect(Rect2(p, Vector2(5 + 5 * Kit.noise(j + i), 3)), wall.darkened(0.12))
		for sd in [-1.0, 1.0]:
			Kit.box(c, Rect2(x + sd * 30 - 5, WALL_TOP, 10, base - WALL_TOP), trim, 2)
			c.draw_rect(Rect2(x + sd * 30 - 5, base - 12, 10, 12), trim.darkened(0.12))
		Kit.box(c, Rect2(x - 40, WALL_TOP - 12, 80, 12), trim, 2.5)
		c.draw_line(Vector2(x - 38, WALL_TOP - 4), Vector2(x + 38, WALL_TOP - 4), wall.darkened(0.2), 2)
		var curve := PackedVector2Array()
		for j in 9:
			var a := PI + PI * j / 8.0
			curve.append(Vector2(x + cos(a) * 26, WALL_TOP - 12 + sin(a) * 12))
		c.draw_colored_polygon(curve, trim)
		c.draw_polyline(curve, Kit.INK, 2.5)
		Kit.disc(c, Vector2(x, WALL_TOP - 16), 4, wall.darkened(0.1), 2)
		# window: white frame, round top, warm dark inside, blue shutters
		var top := SILL_Y - 46.0
		Kit.box(c, Rect2(x - 19, top, 38, 46), trim, 2.5)
		c.draw_circle(Vector2(x, top), 19 + 2.5, Kit.INK)
		c.draw_circle(Vector2(x, top), 19, trim)
		c.draw_rect(Rect2(x - 14, top, 28, 44), Color("2a1830"))
		c.draw_circle(Vector2(x, top), 14, Color("2a1830"))
		var open := 0.0
		if cup.at == i:
			match cup.st:
				"open":
					open = Kit.overshoot(Kit.span(cup.t, 0, 16))
				"ready":
					open = 1.0
				"held", "hers", "curb":
					open = 1.0 - Kit.ease_io(Kit.span(cup.t, 30, 46)) if s.over == "" else 1.0
		if open > 0.05:
			c.draw_rect(Rect2(x - 12, top - 4, 24, 46), Color("ffcf7a", clampf(open, 0.0, 1.0)))
			c.draw_circle(Vector2(x, top - 2), 11, Color("ffcf7a", clampf(open, 0.0, 1.0)))
		for sd in [-1.0, 1.0]:
			var w := 14.0 * cos(clampf(open, 0.0, 1.2) * 1.45)
			var hinge: float = x + sd * 14.0
			var q := PackedVector2Array([Vector2(hinge, top - 10), Vector2(hinge - sd * w, top - 6), Vector2(hinge - sd * w, SILL_Y - 3), Vector2(hinge, SILL_Y - 3)])
			if absf(w) > 2.0:
				_poly(c, q, RIM.darkened(0.1) if w > 0 else RIM.lightened(0.15), 2.5, (q[0] + q[2]) * 0.5)
				for k in 4:
					var yy := top - 2 + k * 11
					c.draw_line(Vector2(hinge, yy), Vector2(hinge - sd * w, yy + 2), RIM.darkened(0.35), 2)
			else:
				c.draw_line(Vector2(hinge, top - 10), Vector2(hinge, SILL_Y - 3), Kit.INK, 4)
		Kit.box(c, Rect2(x - 25, SILL_Y - 2, 50, 7), Color("e9dcc2"), 2.5)
		c.draw_line(Vector2(x - 22, SILL_Y + 8), Vector2(x + 22, SILL_Y + 8), wall.darkened(0.3), 3)
		if cup.at == i and (cup.st == "ready" or (cup.st == "open" and cup.t > 6)):
			var rise := (1.0 - Kit.ease_out(Kit.span(cup.t, 6, 22))) * 16.0 if cup.st == "open" else 0.0
			_cup(c, Vector2(x, SILL_Y - 2 + rise), 1.0, true)
			if cup.st == "ready":       # the smell of coffee drifts out: a slow ring that says look here
				var ring := fmod(cup.t * 0.02, 1.0)
				c.draw_arc(Vector2(x, SILL_Y - 20), 14 + 40 * ring, 0, TAU, 24, Color(1, 0.9, 0.6, 0.7 * (1.0 - ring)), 3)

func _sky(c: CanvasItem, dim: float) -> void:
	for i in 26:
		var p := Vector2(Kit.noise(i * 3) * Kit.W, 8 + Kit.noise(i * 3 + 1) * 150)
		var tw := 0.6 + 0.4 * sin(s.t * 0.08 + i)
		c.draw_circle(p, 1.5 + Kit.noise(i) * 1.5, Color(1, 0.95, 0.8, dim * tw))
	var moon := Vector2(120, 58)
	c.draw_circle(moon, 24, Color(1, 0.94, 0.75, dim))
	c.draw_circle(moon + Vector2(9, -5), 21, Color(NIGHT.lerp(Color("3a6ea8"), 1.0 - dim), dim))

## base: the transform the caller is drawing in (her body), so the cup sits in her hand and not at the corner of the screen.
func _cup(c: CanvasItem, at: Vector2, size: float, steam: bool, tilt := 0.0, base := Transform2D.IDENTITY) -> void:
	c.draw_set_transform_matrix(base * Transform2D(tilt, Vector2(size, size), 0.0, at))
	var body := PackedVector2Array([Vector2(-10, -18), Vector2(10, -18), Vector2(8, -2), Vector2(-8, -2)])
	c.draw_arc(Vector2(11, -11), 5, -1.6, 1.6, 8, Kit.INK, 5)
	c.draw_arc(Vector2(11, -11), 5, -1.6, 1.6, 8, CUP, 2.5)
	Kit.shape(c, body, CUP, 2.5)
	c.draw_line(Vector2(-10, -16), Vector2(10, -16), RIM, 3)
	c.draw_line(Vector2(-6, -9), Vector2(-5, -4), Color(1, 1, 1, 0.8), 2)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-14, -2), Vector2(14, -2), Vector2(10, 2), Vector2(-10, 2)]), Kit.INK)
	c.draw_line(Vector2(-12, -1), Vector2(12, -1), CUP, 2)
	c.draw_set_transform_matrix(base)
	if steam:
		for i in 3:
			var p := PackedVector2Array()
			var ph := fmod(s.t * 0.02 + i * 0.33, 1.0)
			for j in 8:
				var u := j / 7.0
				p.append(at + Vector2((i - 1) * 6 * size + sin(s.t * 0.12 + u * 5.0 + i) * 4 * size, (-22 - u * 34 - ph * 10) * size))
			c.draw_polyline(p, Color(1, 1, 1, 0.75 - ph * 0.5), 3 * size)

func _held_cup(c: CanvasItem, h: Dictionary) -> void:
	var cup: Dictionary = s.cup
	if cup.st != "held" or cup.by != h.slot:
		return
	var hand := Vector2(h.x + h.dir * 16.0, h.y - h.z - 196.0 - 4.0 * sin(s.t * 0.15))
	var u := Kit.ease_out(Kit.span(cup.t, 0, 10))
	_cup(c, Vector2(SILLS[cup.at], SILL_Y - 2).lerp(hand, u), 1.2, true)

# ---------------------------------------------------------------- the body

## Positions of a pose, in her own space: x forward, y down, feet at (0, 0).
func _pose(b: Dictionary) -> Dictionary:
	var t: float = b.t
	var st: String = b.st
	var sway := sin(s.t * 0.07)
	var p := {"lean": 3.0 * sway, "crouch": 0.0, "head": Vector2.ZERO, "tilt": 0.0, "hand_a": Vector2(42, -64), "hand_b": Vector2(30, -88),
		"step": 0.0, "ride": 0.0, "eyes": 1.0, "cheek": 0.0, "mouth": 0.0, "flap": 0.0, "shawl": 1.0, "cup": 0.0, "sit": 0.0,
		"spin": 0.0, "angle": 0.0, "sx": 1.0, "sy": 1.0, "broom": 1.0, "think": 0.0, "wink": 0.0}
	if b.z > 6.0 or st in ["fly", "night"]:
		p.flap = sin(s.t * 0.36)
	match st:
		"intro":
			if s.t < 72:
				p.flap = sin(s.t * 0.36) * (1.0 - Kit.span(s.t, 50, 66) * 0.7)
			else:
				var land := Kit.swell(Kit.span(s.t, 72, 84))
				p.sy = 1.0 - 0.22 * land
				p.sx = 1.0 + 0.16 * land
				p.flap = sin(s.t * 0.9) * (1.0 - Kit.span(s.t, 72, 92))
				p.lean = 14.0 * sin(s.t * 0.5) * (1.0 - Kit.span(s.t, 72, 100))
				if s.t > 104:
					p.head = Vector2(2, 5) * Kit.swell(Kit.span(s.t, 112, 128))
					p.hand_b = Vector2(30, -88).lerp(Vector2(22, -96), Kit.swell(Kit.span(s.t, 104, 124)))
		"walk":
			p.step = s.t * 0.3
			p.lean += 5.0
			p.hand_a.y += 3.0 * absf(sin(s.t * 0.15))
		"perch":
			p.head.y += 2.0 * sin(s.t * 0.05)
		"whistle":
			var up := Kit.ease_io(Kit.span(t, 0, 22))
			var go_ := Kit.ease_out(Kit.span(t, 28, 34)) * (1.0 - Kit.ease_io(Kit.span(t, 50, 74)))
			p.hand_b = p.hand_b.lerp(Vector2(40, -114), up * (1.0 - go_ * 0.6))
			p.lean += -14.0 * up * (1.0 - go_) + 16.0 * go_
			p.head += Vector2(-4, -4) * up * (1.0 - go_) + Vector2(6, 2) * go_
			p.tilt = -0.25 * up * (1.0 - go_) + 0.12 * go_
			p.cheek = Kit.span(t, 10, 28) * (1.0 - go_)
			p.mouth = go_
		"dive":
			var low := Kit.ease_io(Kit.span(t, 0, 20))
			p.crouch = 0.25 * low
			p.lean += 18.0 * low
			if t > 24 and t <= 36:
				p.angle = 0.7 * Kit.ease_in(Kit.span(t, 24, 30))
				p.flap = -0.6
			if t > 36:
				var land := Kit.swell(Kit.span(t, 36, 50))
				p.sy = 1.0 - 0.3 * land
				p.sx = 1.0 + 0.22 * land
				p.crouch = 0.18 * Kit.swell(Kit.span(t, 36, 58))
				p.lean += 10.0 * land
		"feathers":
			var shake := Kit.swell(Kit.span(t, 0, 28))
			p.lean += sin(t * 1.7) * 9.0 * shake
			p.head += Vector2(sin(t * 2.1) * 4.0, 0) * shake
			p.sx = 1.0 + 0.08 * shake
			p.eyes = 1.0 - 0.8 * shake
		"broom":
			p.ride = Kit.ease_io(Kit.span(t, 0, 8)) * (1.0 - Kit.ease_io(Kit.span(t, 98, 110)))
			var ht := fmod(maxf(t - 8.0, 0.0), 30.0)
			if t >= 8.0 and t < 98.0:
				p.crouch = 0.2 * (Kit.swell(Kit.span(ht, 0, 6)) + Kit.swell(Kit.span(ht, 27, 30)))
				p.lean += 10.0 * Kit.swell(Kit.span(ht, 6, 28))
		"shawl":
			var up := Kit.ease_out(Kit.span(t, 0, 10))
			var thrown := Kit.span(t, 30, 31) * (1.0 - Kit.span(t, 91, 92))
			p.shawl = 1.0 - thrown
			p.spin = t * 0.45 if t < 30 else 0.0
			p.hand_a = p.hand_a.lerp(Vector2(14, -160), up * (1.0 - Kit.ease_io(Kit.span(t, 30, 40))))
			p.hand_b = p.hand_b.lerp(Vector2(-6, -158), up * (1.0 - Kit.ease_io(Kit.span(t, 30, 40))))
			p.broom = 1.0 - up * (1.0 - Kit.span(t, 92, 100))
			if t >= 30 and t < 44:
				p.lean += 18.0 * Kit.swell(Kit.span(t, 30, 44))
				p.hand_a = Vector2(58, -100)
				p.hand_b = Vector2(52, -96)
			if t >= 70 and t < 92:
				p.lean -= 14.0 * Kit.swell(Kit.span(t, 70, 92))
				p.hand_a = Vector2(44, -96)
			p.mouth = 0.6 * Kit.span(t, 44, 70) * (1.0 - Kit.span(t, 70, 74))
		"ask":
			var bow := Kit.ease_out(Kit.span(t, 0, 16))
			p.lean += 14.0 * bow + 3.0 * sin(t * 0.09)
			p.head += Vector2(4, -2) * bow
			p.tilt = 0.18 * bow * sin(t * 0.05)
			p.hand_a = p.hand_a.lerp(Vector2(46, -78), bow)
			p.hand_b = p.hand_b.lerp(Vector2(36, -76), bow)
			p.eyes = 1.4
			p.broom = 1.0 - bow
			p.think = Kit.ease_out(Kit.span(t, 8, 24))
		"snatch":
			var dart := Kit.ease_out(Kit.span(t, 0, 7)) * (1.0 - Kit.ease_io(Kit.span(t, 8, 16)))
			p.hand_a = Vector2(46, -78).lerp(Vector2(96, -110), dart).lerp(Vector2(26, -116), Kit.ease_io(Kit.span(t, 10, 18)))
			p.hand_b = Vector2(36, -76).lerp(Vector2(26, -96), Kit.span(t, 0, 10))
			p.lean += 18.0 * dart - 12.0 * Kit.swell(Kit.span(t, 12, 30))
			p.tilt = -0.35 * Kit.swell(Kit.span(t, 12, 30))
			p.wink = Kit.swell(Kit.span(t, 6, 20))
			p.cup = 1.0 if t >= 8 else 0.0
			p.broom = Kit.span(t, 24, 32)
		"sip":
			var lift := Kit.ease_io(Kit.span(t, 0, 12))
			p.cup = 1.0
			p.hand_a = p.hand_a.lerp(Vector2(28, -112), lift)
			p.hand_b = p.hand_b.lerp(Vector2(24, -106), lift)
			p.tilt = -0.2 * (Kit.swell(Kit.span(t, 18, 34)) + Kit.swell(Kit.span(t, 44, 60)))
			p.eyes = 0.0
			p.broom = 0.0
			p.lean += sin(t * 0.9) * 2.0 * Kit.swell(Kit.span(t, 52, 70))
		"phase":
			var up := Kit.overshoot(Kit.span(t, 0, 18)) * (1.0 - Kit.ease_io(Kit.span(t, 54, 70)))
			p.sy = 1.0 + 0.1 * up
			p.head += Vector2(-2, -8) * up
			p.tilt = -0.3 * up
			p.mouth = up
			p.flap = 0.3 * sin(t * 0.6) * up
		"defeat":
			if t < 20:
				p.lean = -10.0 * Kit.swell(Kit.span(t, 0, 20))
				p.head.y += 6.0
			if t >= 76 and t < 300:
				p.cup = 1.0 if t >= 88 and t < 268 else 0.0
				p.sit = Kit.ease_io(Kit.span(t, 96, 124)) * (1.0 - Kit.ease_io(Kit.span(t, 276, 296)))
				var lift := Kit.ease_io(Kit.span(t, 130, 144)) * (1.0 - Kit.ease_io(Kit.span(t, 252, 266)))
				p.hand_a = p.hand_a.lerp(Vector2(30, -96), Kit.ease_io(Kit.span(t, 80, 92))).lerp(Vector2(28, -108), lift)
				p.hand_b = p.hand_b.lerp(Vector2(26, -100), lift)
				p.eyes = 1.0 - Kit.span(t, 130, 140) * (1.0 - Kit.span(t, 250, 256))
				p.tilt = -0.18 * (Kit.swell(Kit.span(t, 146, 170)) + Kit.swell(Kit.span(t, 186, 210)) + Kit.swell(Kit.span(t, 222, 246)))
				p.broom = 1.0 - p.sit
				if t > 270:
					p.head += Vector2(4, 6) * Kit.swell(Kit.span(t, 280, 296))
					p.wink = Kit.swell(Kit.span(t, 282, 298))
				# the hands go down with the body when she sits
				p.hand_a += Vector2(-6, 24) * p.sit
				p.hand_b += Vector2(-6, 24) * p.sit
			if t >= 300:
				p.flap = sin(s.t * 0.22)
	var hurt: float = maxf(b.flash - 2, 0)
	p.lean -= hurt * 3.0
	p.head.x -= hurt * 1.5
	return p

func _matinta(c: CanvasItem, b: Dictionary) -> void:
	if b.st == "night" or (b.st == "phase" and s.dark > 0.3):
		_eyes_in_dark(c, b)
		if b.st == "night":
			return
	var p := _pose(b)
	var bird: float = s.bird
	var wing: float = s.wing
	var white: bool = b.flash > 3
	var dir: float = b.dir
	# shadow: on the awning when she stands there, on the street when she flies over it
	if (s.roof and b.st in ["perch", "whistle", "feathers", "phase"]) or (b.st == "dive" and b.t <= 24) or (b.st == "intro" and s.t >= 72):
		c.draw_set_transform(Vector2(b.x, b.y - b.z + 2), 0.0, Vector2(1, 0.22))
		c.draw_circle(Vector2.ZERO, 34, Color(0.1, 0.03, 0.1, 0.35))
		c.draw_set_transform(Vector2.ZERO)
	elif b.st != "intro":
		Kit.shadow(c, Vector2(b.x, b.y), 84 if p.sit < 0.5 else 110, b.z)
	if b.st in ["dive", "broom"] and b.z < 3.0 and b.t > 0:
		_dust(c, b)
	var scale_x: float = p.sx * (1.0 + 0.05 * bird) * SIZE
	var scale_y: float = p.sy * (1.0 - p.crouch) * SIZE
	var base := Transform2D(p.angle, Vector2.ZERO).scaled(Vector2(dir * scale_x, scale_y))
	base.origin = Vector2(b.x, b.y - b.z)
	c.draw_set_transform_matrix(base)
	_body(c, p, bird, wing, white, base)
	c.draw_set_transform(Vector2.ZERO)
	if p.think > 0.05:
		_thought(c, Vector2(b.x - dir * 34.0, b.y - b.z - 206.0), p.think)
	if b.st == "phase":
		var ring := Kit.span(b.t, 6, 60)
		for i in 3:
			var u := fmod(ring * 2.0 + i / 3.0, 1.0)
			if ring > 0.0 and ring < 1.0:
				c.draw_arc(Vector2(b.x + dir * 30.0, b.y - b.z - 118.0), 20.0 + 90.0 * u, -0.9, 0.9, 12, Color(1, 0.95, 0.7, 1.0 - u), 4)
				c.draw_arc(Vector2(b.x + dir * 30.0, b.y - b.z - 118.0), 20.0 + 90.0 * u, PI - 0.9, PI + 0.9, 12, Color(1, 0.95, 0.7, 1.0 - u), 4)
	if s.cup.st == "curb" and b.st == "defeat":
		var seat: float = SILLS[s.cup.at] + (46.0 if SILLS[s.cup.at] < 800.0 else -46.0)
		_cup(c, Vector2(seat + 30.0 * (1.0 if SILLS[s.cup.at] < seat else -1.0), 372.0), 1.0, false)

## A filled shape that never fails: a fan of triangles round a hub inside it, then the ink line.
func _poly(c: CanvasItem, pts: PackedVector2Array, col: Color, outline: float, hub: Vector2) -> void:
	var n := pts.size()
	for i in n:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % n]
		if absf((a - hub).cross(b - hub)) > 0.3:
			c.draw_colored_polygon(PackedVector2Array([hub, a, b]), col)
	if outline > 0.0:
		var line := pts.duplicate()
		line.append(pts[0])
		line.append(pts[1])
		c.draw_polyline(line, Kit.INK, outline)

func _tint(col: Color, white: bool) -> Color:
	return Color.WHITE if white else col

func _body(c: CanvasItem, p: Dictionary, bird: float, wing: float, white: bool, base: Transform2D) -> void:
	var lean: float = p.lean
	var sit: float = p.sit
	# the joints, woman and bird, mixed
	var waist := Vector2(-2 + lean * 0.3, -58 + 26 * sit).lerp(Vector2(-6, -36), bird)
	var shoulder := Vector2(10 + lean * 0.8, -100 + 24 * sit).lerp(Vector2(10, -44), bird)
	var head: Vector2 = Vector2(25 + lean * 1.05, -117 + 24 * sit).lerp(Vector2(34, -52), bird) + p.head
	var flap: float = p.flap
	var shawl_col := _tint(SHAWL.lerp(SHAWL_LIT, 0.3), white)
	var far_col := _tint(SHAWL.darkened(0.25), white)
	# far wing first, behind everything
	var cape: bool = p.shawl > 0.5 and p.spin == 0.0
	if cape and wing >= 0.5:
		_wing(c, shoulder + Vector2(-4, 0), waist, wing, flap, false, far_col, white)
	# far arm
	var arm_out := 1.0 - maxf(bird, wing * 0.8)
	if arm_out > 0.2:
		var hb: Vector2 = shoulder.lerp(p.hand_b, arm_out)
		_arm(c, shoulder + Vector2(-2, 6), hb + Vector2(-6, 2), _tint(SKIN.darkened(0.15), white))
	# skirt into tail
	var skirt := PackedVector2Array([Vector2(-17, -64), Vector2(14, -66), Vector2(27, -4), Vector2(9, 0), Vector2(-13, 0), Vector2(-33, -5)])
	var tail := PackedVector2Array([Vector2(-18, -44), Vector2(-4, -30), Vector2(-50, -20), Vector2(-74, -24), Vector2(-80, -34), Vector2(-56, -46)])
	var sitting := PackedVector2Array([Vector2(-16, -38), Vector2(14, -38), Vector2(46, -14), Vector2(40, -2), Vector2(-6, -2), Vector2(-24, -6)])
	var hem_wave := sin(s.t * 0.11) * 3.0
	var cloth := PackedVector2Array()
	for i in 6:
		var a: Vector2 = skirt[i] + Vector2(lean * 0.3 * (1.0 if i < 2 else 0.2) + (hem_wave if i >= 2 else 0.0), 0)
		a = a.lerp(sitting[i], sit)
		cloth.append(a.lerp(tail[i], bird))
	# feet and talons
	var step: float = p.step
	var fa := Vector2(10 + 7 * sin(step), -2 - maxf(0.0, cos(step)) * 5).lerp(Vector2(4, -20), bird * 0.85)
	var fb := Vector2(-10 - 7 * sin(step), -2 - maxf(0.0, -cos(step)) * 5).lerp(Vector2(-4, -20), bird * 0.85)
	if p.ride > 0.0:
		fa = fa.lerp(Vector2(22, -26), p.ride)
		fb = fb.lerp(Vector2(10, -22), p.ride)
	if sit > 0.0:
		fa = fa.lerp(Vector2(50, -2), sit)
		fb = fb.lerp(Vector2(40, -3), sit)
	var foot_col := _tint(Kit.INK.lightened(0.15).lerp(BEAK, bird), white)
	for f in [fb, fa]:
		if bird > 0.5:
			for k in 3:
				c.draw_line(f, f + Vector2(-5 + k * 6, 9), foot_col, 3)
		else:
			Kit.limb(c, f + Vector2(-4, -2), f + Vector2(7, -1), 5, 4, foot_col, 2.5)
	_broom(c, p, bird, white)
	var skirt_col := _tint(SKIRT.lerp(SHAWL, bird), white)
	_poly(c, cloth, skirt_col, 3.0, (cloth[0] + cloth[1] + cloth[3] + cloth[4]) * 0.25)
	if bird < 0.5:
		for i in 14:
			var u := Kit.noise(i * 5)
			var v := Kit.noise(i * 5 + 2)
			var q: Vector2 = cloth[0].lerp(cloth[1], u).lerp(cloth[5].lerp(cloth[2], u), 0.15 + v * 0.75)
			c.draw_circle(q, 2.2, Color(_tint(DOT, white), 1.0 - bird * 2.0))
		c.draw_polyline(PackedVector2Array([cloth[5].lerp(cloth[0], 0.12), cloth[4].lerp(cloth[0], 0.1) + Vector2(0, -3), cloth[3].lerp(cloth[1], 0.1) + Vector2(0, -3), cloth[2].lerp(cloth[1], 0.12)]), _tint(SKIRT.lightened(0.3), white), 3)
	else:
		for k in 3:
			c.draw_line(cloth[0].lerp(cloth[1], 0.5), cloth[2 + k], _tint(SHAWL_LIT, white), 2)
	# body: blouse under the shawl
	Kit.limb(c, waist, shoulder, 14 - 3 * bird, 12, _tint(BLOUSE.lerp(SHAWL, bird), white), 3)
	if bird < 0.6:
		c.draw_line(waist + Vector2(-14, 2), waist + Vector2(15, 0), _tint(SCARF, white), 4)
	if cape and wing < 0.5:      # the half of the shawl on her bent back, over the blouse while it hangs
		_wing(c, shoulder + Vector2(-4, 0), waist, wing, flap, false, far_col, white)
	# the shawl over the shoulders and the near wing
	if p.shawl > 0.5 and p.spin == 0.0:
		Kit.limb(c, shoulder + Vector2(-10, -6), shoulder + Vector2(10, -8), 8, 7, shawl_col, 3)
		_wing(c, shoulder + Vector2(2, 0), waist, wing, flap, true, shawl_col, white)
	# neck and head over the shawl, with the white collar of the blouse showing at the throat
	if bird < 0.6:
		Kit.disc(c, shoulder + Vector2(8, -6), 7, _tint(BLOUSE, white), 2.5)
	Kit.limb(c, shoulder + Vector2(4, -4), head + Vector2(-4, 8), 7, 6, _tint(SKIN.lerp(SHAWL, bird), white), 3)
	_head(c, head, p, bird, white)
	# near arm, in front
	if arm_out > 0.2:
		var ha: Vector2 = shoulder.lerp(p.hand_a, arm_out)
		_arm(c, shoulder + Vector2(6, 6), ha, _tint(SKIN, white))
	if p.cup > 0.5:
		var hc: Vector2 = p.hand_a
		_cup(c, hc + Vector2(-2, 8), 0.95, p.tilt > -0.05, p.tilt * 2.0, base)
	if p.spin != 0.0 and p.shawl > 0.5:
		var top: Vector2 = (p.hand_a + p.hand_b) * 0.5 + Vector2(0, -10)
		_cloth(c, top, 70.0, 20.0, p.spin)

func _head(c: CanvasItem, head: Vector2, p: Dictionary, bird: float, white: bool) -> void:
	var r := 16.0 - 3.0 * bird
	var tilt: float = p.tilt
	var fwd := Vector2(cos(tilt), sin(tilt))
	var up := Vector2(sin(tilt), -cos(tilt))
	# silver bun at the back, under the head cloth
	if bird < 0.8:
		Kit.disc(c, head - fwd * 15 + up * 6, 9 * (1.0 - bird), _tint(HAIR, white), 3)
		c.draw_line(head - fwd * 22 + up * 12, head - fwd * 8 + up * 2, _tint(STICK, white), 3)
	Kit.disc(c, head, r, _tint(SKIN.lerp(SHAWL, bird), white), 3)
	if bird < 0.9:
		# the head cloth: a band over the crown with a knot at the back
		var k := 1.0 - bird
		var cap := PackedVector2Array([head - fwd * (r + 2) + up * 2, head - fwd * 10 + up * ((r + 3) * k + 2), head + fwd * 8 + up * (r + 2) * k, head + fwd * (r - 1) + up * 6 * k, head + fwd * 4 + up * 9 * k, head - fwd * 12 + up * 6 * k])
		_poly(c, cap, _tint(SCARF, white), 2.5, head + up * 6 * k)
		for i in 3:
			c.draw_circle(head + up * 12 * k + fwd * (i * 6 - 10), 1.6 * k, _tint(DOT, white))
		Kit.limb(c, head - fwd * (r + 1) + up * 4, head - fwd * (r + 12) + up * (-2 + sin(s.t * 0.12) * 2), 4 * k, 3 * k, _tint(SCARF.darkened(0.15), white), 2)
		c.draw_arc(head - fwd * 2 - up * 8, 3.5 * k, 0, TAU, 8, _tint(Color("f0c040"), white), 2)
	else:
		for i in 3:
			c.draw_line(head + up * r * 0.6 - fwd * (4 + i * 4), head + up * (r + 6) - fwd * (8 + i * 5), _tint(SHAWL, white), 3)
	# nose into beak
	var beak := 6.0 + 12.0 * bird
	var nose := head + fwd * (r - 2)
	_poly(c, PackedVector2Array([nose - up * 4, nose + fwd * beak - up * (0.5 + 1.0 * bird), nose + up * 3 + fwd * 1]), _tint(SKIN.darkened(0.12).lerp(BEAK, bird), white), 2.0, nose + fwd * 2)
	# eye: sly woman's eye, round bird's eye
	var eye := head + fwd * 6 - up * 3
	var open: float = p.eyes
	if p.wink > 0.5:
		open = 0.0
	if open < 0.15:
		c.draw_arc(eye, 4, 0.2 + tilt, PI - 0.2 + tilt, 6, Kit.INK, 2.5)
	else:
		var er := 3.0 + 2.5 * bird + 2.0 * maxf(open - 1.0, 0.0)
		c.draw_circle(eye, er + 1.5, Kit.INK)
		c.draw_circle(eye, er, _tint(AMBER, white))
		c.draw_circle(eye + fwd * 0.8, er * 0.5, Kit.INK)
		c.draw_circle(eye - up * er * 0.4, 1.0, Color.WHITE)
		if bird < 0.5:
			# a heavy lid over the top: the cunning look; and the lines of a long life
			c.draw_line(eye - fwd * 5 - up * (er - 1.5 * open), eye + fwd * 5 - up * (er - 2.5 + 1.0 * open), Kit.INK, 3)
			c.draw_line(eye - fwd * 6 - up * 9, eye + fwd * 5 - up * (7 + 2.0 * p.cheek), Kit.INK, 2.5)
			c.draw_line(eye - fwd * 7, eye - fwd * 10 + up * 2, Kit.INK.lightened(0.2), 1.5)
			c.draw_line(eye - fwd * 7 + up * 2, eye - fwd * 10 + up * 5, Kit.INK.lightened(0.2), 1.5)
	if bird < 0.5:
		var mouth := head + fwd * 9 + up * 8
		if p.cheek > 0.1:
			c.draw_circle(head + fwd * 6 + up * 7, 4 + 4 * p.cheek, _tint(SKIN.lightened(0.1), white))
			c.draw_circle(mouth + fwd * 3, 2.5, Kit.INK)
		elif p.mouth > 0.2:
			c.draw_circle(mouth + fwd * 2, 2 + 2.5 * p.mouth, Kit.INK)
		else:
			c.draw_arc(mouth - up * 4, 5, 0.3 + tilt, 1.6 + tilt, 6, Kit.INK, 2.5)
			c.draw_line(mouth + fwd * 3 - up * 1, mouth + fwd * 6 - up * 3, Kit.INK, 2)

func _arm(c: CanvasItem, from: Vector2, hand: Vector2, skin: Color) -> void:
	var elbow := Kit.joint(from, hand, 30, 30, 1)
	var other := Kit.joint(from, hand, 30, 30, -1)
	if other.y > elbow.y:
		elbow = other
	Kit.limb(c, from, elbow, 6, 5, skin, 2.5)
	Kit.limb(c, elbow, hand, 5, 4, skin, 2.5)
	Kit.disc(c, hand, 5, skin, 2.5)

## The shawl as a drape or as a wing. open 0: the near half hangs over the chest, the far half covers the bent back.
## open 1: the same two halves spread up as wings. Every point moves from one to the other, so there is never a cut.
func _wing(c: CanvasItem, root: Vector2, waist: Vector2, open: float, flap: float, near: bool, col: Color, white: bool) -> void:
	var lead_d: Vector2
	var tip_d: Vector2
	var base_d: Vector2
	if near:
		lead_d = root + Vector2(7, 12)
		tip_d = waist + Vector2(10, 8)
		base_d = waist + Vector2(-4, 10)
	else:
		lead_d = root + Vector2(-17, -2)
		tip_d = waist + Vector2(-24, 12)
		base_d = waist + Vector2(-4, 12)
	var reach := Vector2(34, -122) if near else Vector2(-40, -104)
	var tip_s := root + reach.rotated(flap * (0.9 if near else -0.8))
	var mid := root.lerp(tip_s, 0.5)
	var lead_s := mid + (tip_s - root).orthogonal().normalized() * (-10.0 if near else 10.0)
	var base_s := waist + Vector2(-12, -2)
	var e := Kit.ease_io(open)
	var lead := lead_d.lerp(lead_s, e)
	var tip := tip_d.lerp(tip_s, e)
	var base := base_d.lerp(base_s, e)
	var pts := PackedVector2Array([root + Vector2(-4, -6), lead, tip])
	var n := 6
	var across := (base - tip).orthogonal().normalized()
	if across.dot(tip.lerp(base, 0.5) - root) < 0.0:
		across = -across
	for i in range(1, n + 1):
		var u := float(i) / n
		var q := tip.lerp(base, u)
		var feather := lerpf(5.0, 22.0 * (1.0 - u * 0.5), e)
		pts.append(q + across * feather * (1.0 if i % 2 == 1 else 0.15) + Vector2(0, sin(s.t * 0.15 + i) * 1.5 * (1.0 - e)))
	var hub := (root + lead + tip + base) * 0.25
	_poly(c, pts, col, 3.0, hub)
	# a band of ochre near the edge, the fringe hanging or the feathers parted
	var band := PackedVector2Array()
	for i in range(2, pts.size()):
		band.append(pts[i].lerp(hub, 0.2))
	c.draw_polyline(band, _tint(FRINGE.darkened(0.05 if near else 0.4), white), 3)
	for i in range(3, pts.size(), 2):
		var q: Vector2 = pts[i]
		if e < 0.5:
			for k in 2:
				c.draw_line(q + Vector2(k * 4 - 2, 0), q + Vector2(k * 4 - 2 + sin(s.t * 0.1 + i + k) * 2, 9 * (1.0 - e * 2.0)), _tint(FRINGE.darkened(0.15 if near else 0.5), white), 2)
		c.draw_line(q.lerp(hub, 0.25), q.lerp(hub, 0.6), _tint(SHAWL_LIT if near else SHAWL_LIT.darkened(0.3), white), 2)
	c.draw_polyline(PackedVector2Array([root + Vector2(-2, -4), lead.lerp(root, 0.3), lead.lerp(tip, 0.4)]), _tint(SHAWL_LIT if near else SHAWL_LIT.darkened(0.15), white), 3)

func _broom(c: CanvasItem, p: Dictionary, bird: float, white: bool) -> void:
	if p.broom < 0.5 and p.ride < 0.1:
		return
	var hand: Vector2 = p.hand_a
	# cane, ride, carried in the feet
	var top := hand + Vector2(-3, -30)
	var low := hand + Vector2(4, 32)
	if p.sit > 0.1:
		top = top.lerp(Vector2(-34, -66), p.sit)
		low = low.lerp(Vector2(-58, 4), p.sit)
	top = top.lerp(Vector2(64, -34), p.ride).lerp(Vector2(40, -14), bird)
	low = low.lerp(Vector2(-40, -26), p.ride).lerp(Vector2(-36, -14), bird)
	var d := (low - top).normalized()
	Kit.limb(c, top, low, 3, 3, _tint(STICK, white), 2.5)
	var side := d.orthogonal()
	var fan := PackedVector2Array([low - d * 4 + side * 6, low + d * 34 + side * 13, low + d * 38 - side * 1, low + d * 33 - side * 14, low - d * 4 - side * 6])
	Kit.shape(c, fan, _tint(STRAW, white), 2.5)
	for i in 5:
		c.draw_line(low + side * (i - 2) * 3, low + d * 34 + side * (i - 2) * 6, _tint(STRAW.darkened(0.25), white), 1.5)
	c.draw_line(low + d * 4 + side * 7, low + d * 4 - side * 7, _tint(SCARF, white), 3)

func _cloth(c: CanvasItem, at: Vector2, wide: float, deep: float, spin: float) -> void:
	var pts := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0 + spin
		var r := 1.0 + 0.18 * sin(a * 3.0 + s.t * 0.3)
		pts.append(at + Vector2(cos(a) * wide * 0.5 * r, sin(a) * deep * 0.5 * r))
	_poly(c, pts, SHAWL, 3.0, at)
	var inner := PackedVector2Array()
	for i in 17:
		inner.append(at + (pts[i % 16] - at) * 0.78)
	c.draw_polyline(inner, FRINGE.darkened(0.1), 3)
	for i in range(0, 16, 2):
		c.draw_line(pts[i], pts[i] + Vector2(0, 7), FRINGE.darkened(0.2), 2)

func _thought(c: CanvasItem, at: Vector2, k: float) -> void:
	for i in 2:
		c.draw_circle(at + Vector2(14 - i * 8, 30 - i * 14) * k, (4 + i * 2) * k, Color(1, 1, 1, 0.9))
	Kit.disc(c, at + Vector2(-6, -6), 22 * k, Color(1, 1, 1, 0.92), 2.5)
	if k > 0.6:
		_cup(c, at + Vector2(-6, 6), 0.75, true)

func _eyes_in_dark(c: CanvasItem, b: Dictionary) -> void:
	var t: int = b.t
	var glow := 1.0
	if b.st == "night":
		glow = Kit.span(t, 30, 46)
	var at := Vector2(b.x, b.y - b.z - 40.0)
	if b.st == "night" and t > 30:
		Kit.shadow(c, Vector2(b.x, b.y), 80, b.z)
		# a dark shape against the dark, wings out
		var f := sin(s.t * 0.36)
		for sd in [-1.0, 1.0]:
			var tip: Vector2 = at + Vector2(-b.dir * 30.0 + sd * 64.0, -60.0 * f - 10.0)
			c.draw_colored_polygon(PackedVector2Array([at + Vector2(sd * 8.0, -4), tip, at + Vector2(sd * 30.0 - b.dir * 30.0, 10)]), Color(0.02, 0.01, 0.05, 0.85))
		c.draw_circle(at, 22, Color(0.02, 0.01, 0.05, 0.85))
	for sd in [-1.0, 1.0]:
		var e: Vector2 = at + Vector2(b.dir * 8.0 + sd * 9.0, -4)
		c.draw_circle(e, 12 * glow, Color(1, 0.8, 0.2, 0.25 * glow))
		c.draw_circle(e, 6 * glow, Color(1, 0.86, 0.25, glow))
		c.draw_circle(e + Vector2(b.dir * 1.5, 0), 2.5 * glow, Kit.INK)

func _dust(c: CanvasItem, b: Dictionary) -> void:
	var age := 0.0
	if b.st == "dive":
		age = b.t - 36.0
	else:
		age = fmod(maxf(b.t - 8.0, 0.0), 30.0) - 28.0
		if age < 0.0:
			age += 30.0
	if age < 0.0 or age > 20.0:
		return
	var u := age / 20.0
	for i in 8:
		var sd := 1.0 if i % 2 == 0 else -1.0
		var p := Vector2(b.x + sd * (20.0 + 70.0 * Kit.ease_out(u) * (0.6 + 0.4 * Kit.noise(i))), b.y - 4.0 - 16.0 * u * Kit.noise(i + 5))
		c.draw_circle(p, 10.0 * (1.0 - u) + 3.0, Color(0.85, 0.7, 0.55, 0.8 * (1.0 - u)))

# ---------------------------------------------------------------- what flies

func _strike(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table()[k.name]
	var live: bool = k.t > m.warn
	var u: float = 1.0 if live else float(k.t) / m.warn
	var at := Vector2(k.x, k.y)
	var way := 1.0 if k.vx >= 0 else -1.0
	match k.name:
		"whistle":
			if live:
				var p := PackedVector2Array()
				for j in 16:
					var x := j / 15.0
					p.append(at + Vector2(way * (-170 + x * 200), -150 + sin(x * 18.0 - s.t * 0.9) * 5 * x))
				c.draw_polyline(p, Color(Kit.INK, 0.85), 9)
				c.draw_polyline(p, Color(1, 0.97, 0.8), 4)
				for i in 3:
					var a0 := -0.7 if way > 0 else PI - 0.7
					c.draw_arc(at + Vector2(way * (36 + i * 10), -150), 8 + i * 6, a0, a0 + 1.4, 8, Color(1, 0.97, 0.8, 0.9 - i * 0.25), 3)
				Kit.shadow(c, at, 40, 150)
		"feathers":
			var b: Dictionary = s.boss
			if k.t < 10 and not live:
				return
			var start := Vector2(b.x + b.dir * 6.0, b.y - b.z - 90.0)
			var f := Kit.ease_io(Kit.span(k.t, 10, m.warn))
			var sway := sin(k.t * 0.16 + k.id) * 30.0 * (1.0 - f)
			var high := maxf(at.y - start.y, 120.0) * (1.0 - f)
			var pos := Vector2(lerpf(start.x, at.x, Kit.ease_out(Kit.span(k.t, 10, 30))) + sway, at.y - high - 4.0)
			if not live:
				Kit.shadow(c, at, 40.0 * u + 10.0, high)
			_feather(c, pos, sin(k.t * 0.16 + k.id) * 0.8 + (1.4 if live else 0.0), 1.0)
		"shawl":
			var b: Dictionary = s.boss
			if k.t < 30:
				return
			if k.t < 40:
				var v := Kit.ease_out(Kit.span(k.t, 30, 40))
				var from := Vector2(b.x + b.dir * 40.0, b.y - b.z - 120.0)
				var to := at + Vector2(0, -8)
				var pos := from.lerp(to, v) + Vector2(0, -60.0 * sin(v * PI))
				_cloth(c, pos, lerpf(60.0, 300.0, v), lerpf(30.0, 46.0, v), 0.0)
			else:
				var lie := PackedVector2Array()
				for i in 20:
					var a := TAU * i / 20.0
					var ripple := sin(a * 4.0 + k.t * 0.35) * 0.04
					lie.append(at + Vector2(cos(a) * 152.0 * (1.0 + ripple), sin(a) * 24.0 * (1.0 + ripple) - 6.0))
				_poly(c, lie, SHAWL_LIT.darkened(0.2), 3.0, at + Vector2(0, -6))
				for i in range(0, 20, 2):
					var q: Vector2 = lie[i]
					c.draw_line(q, q + (q - at).normalized() * 9.0, FRINGE.darkened(0.15), 2)
				var inner := PackedVector2Array()
				for i in 21:
					inner.append(at + Vector2(0, -6) + (lie[i % 20] - at - Vector2(0, -6)) * 0.8)
				c.draw_polyline(inner, FRINGE.darkened(0.1), 3)
				for i in 5:
					var bx: float = at.x + (i - 2) * 56.0 + sin(k.t * 0.2 + i) * 10.0
					c.draw_arc(Vector2(bx, at.y - 8), 12, PI, TAU, 8, SHAWL_LIT, 3)

func _feather(c: CanvasItem, at: Vector2, angle: float, size: float) -> void:
	c.draw_set_transform(at, angle, Vector2(size, size))
	var vane := PackedVector2Array([Vector2(0, -30), Vector2(8, -18), Vector2(9, 0), Vector2(4, 14), Vector2(0, 18), Vector2(-4, 14), Vector2(-9, 0), Vector2(-8, -18)])
	Kit.shape(c, vane, SHAWL_LIT, 2.5)
	c.draw_line(Vector2(0, -26), Vector2(0, 26), FRINGE, 2.5)
	for i in 4:
		c.draw_line(Vector2(0, -16 + i * 8), Vector2(7, -20 + i * 8), SHAWL, 1.5)
		c.draw_line(Vector2(0, -16 + i * 8), Vector2(-7, -20 + i * 8), SHAWL, 1.5)
	c.draw_set_transform(Vector2.ZERO)
