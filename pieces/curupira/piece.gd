extends "res://kit/boss.gd"
## CURUPIRA, in the park of Curitiba. STORYBOARD
## The body is the kit's shared drawing (art/bosses/curupira): hair of fire, clothes of leaves, feet turned backward, a clean face,
## no spear. The code still draws the footprints, the roots' timing, the nuts, the jays' flight, the dust and the leaves.
## 0.0-2.5 s  An empty street. Footprints walk in from the right, one by one, their toes pointing the wrong way. Leaves spin up,
##            and he is standing there.
## Fight      He never walks: he hops, leaves prints, and vaults over your head.
##   spear    (the old name) winds back, then one long open-hand blow; a gust of leaves shows how far it reaches (guard)
##   root     both hands on the ground, a push; a line of roots runs along the street (jump)
##   ambush   the false trail. He turns to leaves; prints march one way; a bush shakes at that end. He comes from the HEELS' end:
##            a second bush grows there with two eyes in it, then he slides out low, the leg along the floor (step to another lane)
##   nuts     from phase 2: winds up and throws, pine nuts and a cone fall and sprout (guard)
##   birds    from phase 2: two fingers in the mouth, a whistle; blue jays dive on the marked spots (step away)
##   wake     phase 3: arms thrown open, the forest answers: great roots break the street in turns, first here, then there, then jays
## Weakness   The prints tell the truth read from heel to toe. Hit him in the bush or while he slides out: he falls on his back,
##            rocks there with a few embers rising from his hair, and takes double until he gets up.
## Defeat     He falls, turns to leaves, and an araucaria grows where he stood. A blue jay comes to sit on it.
const LEAF := Color("2f8a4e")
const PINE := Color("1f6447")
const YOUNG := Color("8fd14f")
const WOOD := Color("8a5a38")
const ROOT := Color("a8703f")
const FIRE := [Color("d9281e"), Color("ff7a1a"), Color("ffd84a")]
const EMBER := Color("ffb347")
const JAY := Color("2f6fe0")
const CREAM := Color("f6e6c2")

func info() -> Dictionary:
	return {"kind": "boss", "title": "Curupira", "city": "curitiba", "seconds": 99, "intro": 150, "outro": 240}

func start() -> void:
	s.boss = {"x": 700.0, "y": 420.0, "half": 38.0, "tall": 160.0, "hp": 315 if s.players == 1 else 700, "z": 0.0}
	s.rest = 26
	s.turn = 0
	s.face = -1.0
	s.drag = Vector2.ZERO     # what the air does to the fire
	s.from_x = 700.0          # start and end of a hop or a vault
	s.to_x = 700.0
	s.lie = 1                 # where the toes of the false trail point
	s.trail_y = 420.0
	s.stop = 0
	s.stop_by = 0
	s.prints = []
	s.plants = []             # roots, sprouts, bushes: they grow with a push, settle, and go back
	s.fx = []

func moves() -> Dictionary:
	return {
		"spear": {"warn": 32, "live": 7, "wide": 230, "deep": 48, "damage": 12, "guard": true, "jump": false},
		"root": {"warn": 38, "live": 74, "wide": 74, "deep": 48, "damage": 11, "guard": false, "jump": true},
		"ambush": {"warn": 46, "live": 78, "wide": 92, "deep": 46, "damage": 14, "guard": false, "jump": false},
		"nuts": {"warn": 50, "live": 7, "wide": 92, "deep": 48, "damage": 10, "guard": true, "jump": false},
		"birds": {"warn": 56, "live": 9, "wide": 108, "deep": 48, "damage": 12, "guard": false, "jump": false},
		"wake": {"warn": 62, "live": 12, "wide": 146, "deep": 150, "damage": 15, "guard": false, "jump": false},
	}

func poses() -> Array:
	return [["intro", "prints walk in, a spin of leaves, he stands there, the hair catches fire, 150 ticks"], ["idle", "crouched on bent knees, weight from heel to heel, hair burning, loop"],
		["hop", "sideways hop, 24 ticks, both feet land heel first with the toes behind"], ["vault", "plants the spear, turns over the hero, 38 ticks"],
		["spear", "leans back 28 ticks, long thrust, holds 8, pulls home"], ["root", "one backward foot high for 26 ticks, stamps the heel"],
		["vanish", "arms crossed, spins into leaves, 26 ticks"], ["lurk", "two eyes and the tips of the fire in a bush, 46 ticks"],
		["dash", "flat and low behind the spear, feet trailing, up to 78 ticks"], ["nuts", "pitcher's wind up, throws high"],
		["whistle", "two fingers in the mouth, chest out, the other arm calls"], ["wake", "spear planted with both hands, body arched, hair doubled"],
		["flat", "on his back, backward feet kicking the air, embers, 130 ticks"], ["phase", "beats his chest, the fire doubles, 60 ticks"],
		["defeat", "laughs 60, bows 40, leaves; an araucaria grows and a blue jay lands on it"]]

# ---------------------------------------------------------------- behaviour

func boss_tick() -> void:
	var b: Dictionary = s.boss
	_age()
	if s.stop > 0:
		_hold()
		return
	_arrivals()
	var x0: float = b.x
	var h := nearest_hero()
	match b.st:
		"idle":
			b.dir = 1 if h.x > b.x else -1
			if b.t >= s.rest:
				_choose(h)
			elif b.t % 24 == 1:
				_plan_hop(h)
			if b.st == "idle":
				_hop(h)
		"vault":
			var u := Kit.span(b.t, 8, 34)
			b.x = lerpf(s.from_x, s.to_x, Kit.ease_io(u))
			b.z = 138.0 * Kit.swell(u)
			if b.t == 8:
				play("whoosh")
			if b.t == 34:
				b.z = 0.0
				b.dir = -b.dir
				_land()
			if b.t >= 40:
				_choose(h)
		"spear":
			if b.t == 31:
				play("thrust")
			if b.t >= 68:
				_rest()
		"root":
			if b.t == 37:
				play("stamp")
				_puff("dust", b.x + b.dir * 26.0, b.y)
			if b.t >= 72:
				_rest()
		"nuts":
			if b.t == 24:
				play("throw")
			if b.t >= 60:
				_rest()
		"birds":
			if b.t == 12:
				play("whistle")
			if b.t == 42:
				play("caw")
			if b.t >= 70:
				_rest()
		"wake":
			if b.t == 16:
				play("stamp")
			if b.t == 52:
				for i in 3:
					strike("wake", 240.0 + i * 320.0, 420.0)
			if b.t == 100:
				play("whistle")
				_call_birds()
			if b.t >= 150:
				_rest()
		"vanish":
			if b.t == 6:
				play("leaves")
				_puff("leaves", b.x, b.y - 80.0)
			if b.t >= 26:
				s.trail_y = h.y
				s.lie = 1 if rand_int(0, 1) == 0 else -1
				b.x = -200.0
				go("trail")
		"trail":
			if b.t % 8 == 1 and b.t < 56:
				var i: int = b.t / 8
				_print(480.0 + s.lie * (-255.0 + i * 85.0), s.trail_y + (9.0 if i % 2 == 0 else -9.0), s.lie, 130, true)
				play("pat")
			if b.t == 58:
				_plant("bush", 480.0 + s.lie * 400.0, s.trail_y, 70)
				play("rustle")
			if b.t >= 72:
				b.x = 480.0 - s.lie * 400.0
				b.y = s.trail_y
				b.dir = s.lie
				s.face = float(s.lie)
				x0 = b.x
				_to("ambush")
				_plant("bush", b.x, b.y + 1.0, 62)
				strike("ambush", b.x, b.y, b.dir * 9.6)
				play("rustle")
		"ambush":
			if b.t == 45:
				play("thrust")
				_puff("leaves", b.x, b.y - 50.0)
			if b.t >= 46 and b.t < 124:
				b.x = clampf(b.x + b.dir * 9.6, 60.0, 900.0)
				if b.t % 9 == 0:
					_print(b.x, b.y, -b.dir, 60, false)
			if b.t >= 138:
				_rest()
		"flat":
			b.z = 74.0 * Kit.swell(Kit.span(b.t, 0, 22)) + 30.0 * Kit.swell(Kit.span(b.t, 110, 130))
			if b.t < 22:
				b.x = clampf(b.x - b.dir * 3.0, 60.0, 900.0)
			if b.t == 22:
				play("thump")
				_puff("dust", b.x, b.y)
			if b.t >= 130:
				b.z = 0.0
				_puff("flare", b.x, b.y - 150.0)
				play("flame")
				_rest()
		"phase":
			if b.t == 14 or b.t == 24 or b.t == 34:
				play("stamp")
			if b.t >= 60:
				_rest()
	if b.st != "ambush" or b.t > 0:
		s.face = move_toward(s.face, float(b.dir), 0.2)
	var wind := Vector2(clampf((x0 - b.x) * 4.5, -44.0, 44.0), 0.0) if absf(x0 - b.x) < 60.0 else Vector2.ZERO
	s.drag = s.drag.lerp(wind, 0.16)

func _to(state: String) -> void:
	go(state)

func _rest() -> void:
	_to("idle")
	s.boss.z = 0.0
	s.rest = [46, 34, 24][s.phase - 1]
	s.from_x = s.boss.x
	s.to_x = s.boss.x

## He keeps a spear's length away, on one side or the other, always hopping.
func _plan_hop(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	s.from_x = b.x
	var want: float = clampf(h.x - b.dir * 158.0, 76.0, 884.0)
	var far: float = [46.0, 60.0, 74.0][s.phase - 1]
	s.to_x = b.x + clampf(want - b.x, -far, far)
	if absf(s.to_x - b.x) < 14.0:
		s.to_x = clampf(b.x + (26.0 if rand_int(0, 1) == 0 else -26.0), 76.0, 884.0)

func _hop(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	if b.t < 1:
		return
	var n: int = (b.t - 1) % 24
	var u := Kit.span(n, 5, 18)
	b.x = lerpf(s.from_x, s.to_x, Kit.ease_io(u))
	b.z = 22.0 * Kit.swell(u)
	if n > 4 and n < 18:
		b.y = move_toward(b.y, h.y, 1.8)
	if n == 18:
		_land()

func _land() -> void:
	var b: Dictionary = s.boss
	var way := signf(s.to_x - s.from_x)
	if way == 0.0:
		way = b.dir
	_print(b.x - 13.0, b.y - 5.0, -way, 150, false)
	_print(b.x + 13.0, b.y + 6.0, -way, 150, false)
	_puff("dust", b.x, b.y)
	play("pat")

func _print(x: float, y: float, toes: float, life: int, lit: bool) -> void:
	s.prints.append({"x": x, "y": y, "toes": toes, "t": 0, "life": life, "lit": lit})
	if s.prints.size() > 24:
		s.prints.pop_front()

func _plant(kind: String, x: float, y: float, life: int) -> void:
	s.plants.append({"kind": kind, "x": x, "y": y, "t": 0, "life": life, "n": s.t})
	if s.plants.size() > 26:
		s.plants.pop_front()

func _puff(kind: String, x: float, y: float) -> void:
	s.fx.append({"kind": kind, "x": x, "y": y, "t0": s.t})

func _choose(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	var gap: float = absf(h.x - b.x)
	b.z = 0.0
	b.dir = 1 if h.x > b.x else -1
	var over: float = h.x + b.dir * 175.0
	if b.st == "idle" and gap < 125.0 and rand_int(0, 2) == 0 and over > 70.0 and over < 890.0:
		s.from_x = b.x
		s.to_x = over
		_to("vault")
		return
	s.turn += 1
	var near: String = "spear" if gap < 250.0 else "root"
	var list := [near, "root", "vanish"]
	if s.phase == 2:
		list = ["nuts", near, "vanish", "birds", "root"]
	elif s.phase == 3:
		list = ["wake", near, "vanish", "nuts", "birds", "vanish", "root"]
	var pick: String = list[s.turn % list.size()]
	_to(pick)
	match pick:
		"spear":
			strike("spear", b.x + b.dir * 132.0, b.y)
		"root":
			strike("root", b.x + b.dir * 62.0, b.y, b.dir * 8.4)
		"nuts":
			for one in s.heroes:
				if one.st != "down":
					strike("nuts", one.x, one.y)
			for side in [-1.0, 1.0]:
				strike("nuts", clampf(h.x + side * rand_int(120, 210), 70.0, 890.0), rand_float(380, 462))
		"birds":
			_call_birds()
		"wake":
			for i in 3:
				strike("wake", 80.0 + i * 320.0, 420.0)

func _call_birds() -> void:
	var n := 0
	for one in s.heroes:
		if one.st != "down":
			strike("birds", one.x, one.y)
			n += 1
	for i in 4 - n:
		strike("birds", rand_float(90, 870), rand_float(378, 464))

func boss_hurt(_kind: String, damage: int, h: Dictionary) -> int:
	var b: Dictionary = s.boss
	if b.st in ["phase", "trail"] or b.st == "vanish" and b.t > 8 or b.st == "ambush" and b.t < 12:
		return 0
	var at_x: float = b.x - signf(b.x - h.x) * 24.0
	if s.stop == 0:
		s.stop = 3
		s.stop_by = h.slot
	if b.st == "ambush":
		s.strikes = s.strikes.filter(func(k): return k.name != "ambush")
		b.dir = 1 if h.x > b.x else -1
		_to("flat")
		s.stop = 6
		play("crack")
		_puff("big", at_x, b.y - 80.0)
		_puff("leaves", b.x, b.y - 70.0)
		return damage * 2
	_puff("gold" if b.st == "flat" else "hit", at_x, b.y - b.z - (40.0 if b.st == "flat" else 92.0))
	return damage * 2 if b.st == "flat" else damage

func phase_changed(_phase: int) -> void:
	s.strikes.clear()
	s.boss.z = 0.0
	_to("phase")
	play("flame")
	_puff("flare", s.boss.x, s.boss.y - 150.0)

func bot_goal(_p: int) -> Dictionary:
	if s.boss.st in ["trail", "vanish"]:
		return {"x": 480.0, "y": 420.0, "attack": false}      # he is gone: wait in the middle of the street
	return {"x": s.boss.x, "y": s.boss.y, "attack": s.boss.st != "phase"}

## Hit stop: his body, his warnings and the fist that hit him wait together.
func _hold() -> void:
	s.stop -= 1
	s.boss.t -= 1
	for k in s.strikes:
		if k.t > 0 and k.t < table()[k.name].warn - 1:
			k.t -= 1
	var h: Dictionary = s.heroes[s.stop_by]
	if h.st in ["punch", "kick"]:
		h.t -= 1

func _age() -> void:
	for list in [s.prints, s.plants]:
		for one in list:
			one.t += 1
	s.prints = s.prints.filter(func(p): return p.t < p.life)
	s.plants = s.plants.filter(func(p): return p.t < p.life)
	s.fx = s.fx.filter(func(f): return s.t - f.t0 < 60)
	for h in s.heroes:
		if h.st == "hurt" and h.t == 1:
			_puff("hit", h.x, h.y - h.z - 108.0)

## What a strike leaves on the floor when it arrives.
func _arrivals() -> void:
	var heard := {}
	for k in s.strikes:
		var m: Dictionary = table()[k.name]
		if k.name == "root" and k.t >= m.warn and (k.t - m.warn) % 5 == 0:
			_plant("root", k.x, k.y - 1.0, 34)
			s.plants[-1].way = signf(k.vx)                    # only for the picture: the root looks where the attack goes
			if (k.t - m.warn) % 15 == 0:
				heard["dig"] = true
		if k.t != m.warn:
			continue
		if k.name == "nuts":
			_plant("sprout", k.x, k.y, 130)
			_puff("dust", k.x, k.y)
			heard["pop"] = true
		elif k.name == "birds":
			_puff("feathers", k.x, k.y - 20.0)
			heard["swoop"] = true
		elif k.name == "wake":
			for i in 3:
				_plant("wake", k.x + [-34.0, 36.0, -8.0][i], [374.0, 420.0, 470.0][i], 54)
			_puff("dust", k.x, 420.0)
			heard["burst"] = true
	for name in heard:
		play(name)

func make_sounds() -> Dictionary:
	return {
		"pat": Synth.mix([Synth.tone(210, 120, 0.06, 0.3), Synth.hiss(0.05, 0.2, 0.7)]),
		"stamp": Synth.mix([Synth.tone(120, 48, 0.22, 0.6), Synth.hiss(0.12, 0.35, 0.8)]),
		"dig": Synth.mix([Synth.hiss(0.3, 0.45, 0.82), Synth.tone(82, 58, 0.26, 0.4, "triangle")]),
		"burst": Synth.mix([Synth.tone(70, 36, 0.55, 0.7), Synth.hiss(0.5, 0.6, 0.76), Synth.after(Synth.hiss(0.04, 0.4, 0.2), Synth.hiss(0.05, 0.4, 0.2), 0.09)]),
		"whoosh": Synth.hiss(0.3, 0.32, 0.6),
		"thrust": Synth.mix([Synth.hiss(0.2, 0.5, 0.45), Synth.tone(300, 900, 0.12, 0.18, "triangle")]),
		"throw": Synth.mix([Synth.hiss(0.2, 0.3, 0.5), Synth.tone(420, 760, 0.16, 0.15)]),
		"pop": Synth.after(Synth.mix([Synth.tone(520, 180, 0.08, 0.4), Synth.hiss(0.05, 0.3, 0.4)]), Synth.tone(500, 980, 0.12, 0.18, "triangle"), 0.1),
		"leaves": Synth.after(Synth.hiss(0.3, 0.25, 0.1), Synth.hiss(0.4, 0.2, 0.2), 0.12),
		"rustle": Synth.after(Synth.hiss(0.1, 0.3, 0.15), Synth.after(Synth.hiss(0.1, 0.24, 0.15), Synth.hiss(0.16, 0.3, 0.15), 0.12), 0.12),
		"whistle": Synth.after(Synth.tone(1250, 1900, 0.2, 0.24, "sine", 0.02), Synth.tone(1900, 1500, 0.34, 0.24, "sine", 0.02), 0.2),
		"caw": Synth.after(Synth.tone(820, 640, 0.13, 0.2, "saw", 0.01), Synth.tone(900, 660, 0.16, 0.2, "saw", 0.01), 0.17),
		"swoop": Synth.mix([Synth.hiss(0.25, 0.4, 0.5), Synth.tone(900, 560, 0.14, 0.18, "saw")]),
		"crack": Synth.mix([Synth.tone(260, 60, 0.3, 0.6), Synth.hiss(0.12, 0.6, 0.3), Synth.tone(1200, 400, 0.12, 0.2, "square")]),
		"thump": Synth.mix([Synth.tone(96, 40, 0.3, 0.7), Synth.hiss(0.16, 0.35, 0.8)]),
		"flame": Synth.mix([Synth.hiss(0.7, 0.55, 0.86), Synth.tone(90, 210, 0.4, 0.4)]),
	}

# ---------------------------------------------------------------- the drawn body

const ART := "curupira"

## Plays a drawing faster or slower up to the end of the warning, so that its blow lands on the first dangerous tick.
func _beat(t: int, hit: int, warn: int) -> int:
	return hit * t / warn if t < warn else hit + t - warn

## Which drawing paints him now: [move, tick, slide forward, alpha, angle]. Empty when only the bush shows.
## The state decides everything; the drawing only follows it.
func _frame(b: Dictionary) -> Array:
	var t: int = b.t
	var moving: bool = absf(s.to_x - s.from_x) > 1.0
	match b.st:
		"idle":
			var n: int = posmod(t - 1, 24)
			if t >= 1 and moving and n >= 5 and n < 18:
				return ["walk", _stride(b), 0.0, 1.0, 0.0]
			if t >= 1 and moving and n >= 18:
				return ["stop", (n - 18) * 16 / 6, 0.0, 1.0, 0.0]
			return ["idle", s.t, 0.0, 1.0, 0.0]
		"vault":
			if t < 8:
				return ["idle", s.t, 0.0, 1.0, 0.0]
			if t < 34:
				return ["walk", _stride(b), 0.0, 1.0, 0.0]
			return ["stop", mini((t - 34) * 16 / 6, 15), 0.0, 1.0, 0.0]
		"spear":
			var slide := 42.0 * Kit.ease_out(Kit.span(t, 28, 34)) * (1.0 - Kit.ease_io(Kit.span(t, 44, 66)))
			return ["swipe", _beat(t, 34, 32), slide, 1.0, 0.0]
		"root":
			return ["root", _beat(t, 39, 38) if t < 48 else 84 + t - 48, 0.0, 1.0, 0.0]
		"ambush":
			if t < 46:
				return []
			return ["low_sweep", 41 if t < 124 else 41 + t - 124, 0.0, 1.0, 0.0]
		"nuts":
			return ["swipe", _beat(t, 34, 24), 0.0, 1.0, 0.0]
		"birds":
			return ["whistle", t, 0.0, 1.0, 0.0]
		"wake":
			return ["wake", t, 0.0, 1.0, 0.0] if t < 84 else ["whistle", t - 84, 0.0, 1.0, 0.0]
		"vanish":
			return ["walk", t, 0.0, 1.0 - Kit.ease_in(Kit.span(t, 8, 26)), 0.0]
		"flat":
			if t >= 110:                                       # three ticks of the drawing for each of his; it ends 33 px behind, so it slides home
				var g: int = mini((t - 110) * 3, 61)
				return ["get_up", g, 33.0 * g / 61.0, 1.0, 0.0]
			var rock := deg_to_rad(3.0) * sin((t - 46) * 0.07) * Kit.span(t, 46, 60)
			return ["fall", _beat(t, 40, 22), 0.0, 1.0, rock]
		"phase":
			return ["hurt", t, 0.0, 1.0, 0.0] if t < 36 else ["idle", s.t, 0.0, 1.0, 0.0]
		"defeat":
			return ["fall", t, 0.0, 1.0 - Kit.ease_in(Kit.span(t, 104, 126)), 0.0]
		"intro":
			return ["idle", s.t, 0.0, clampf(Kit.overshoot(Kit.span(t, 84, 98)), 0.0, 1.0), 0.0]
	return ["idle", s.t, 0.0, 1.0, 0.0]

## The walk follows the ground he covers in this hop, 156 px per turn of the loop, so the feet do not slide.
func _stride(b: Dictionary) -> int:
	var way := 1.0 if s.face >= 0.0 else -1.0
	return posmod(int((b.x - s.from_x) * way * 64.0 / 156.0), 64)

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var b: Dictionary = s.boss
	for p in s.prints:
		_foot_print(c, p)
	if b.st == "intro":                                       # they come from the right, the toes look back to the right
		for i in 6:
			var age: float = b.t - 8.0 - i * 13.0
			if age > 0.0:
				_foot_print(c, {"x": 950.0 - i * 50.0, "y": 420.0 + (9.0 if i % 2 == 0 else -9.0), "toes": 1.0, "t": age, "life": 170, "lit": true})
	for k in s.strikes:
		if k.name == "wake":
			_cracks(c, k)
	draw_warnings(c)
	var order := []
	for h in s.heroes:
		order.append([h.y, 0, h])
	order.append([b.y, 1, b])
	for k in s.strikes:
		order.append([k.y + 2.0, 2, k])
	for p in s.plants:
		order.append([p.y + (1.5 if p.kind == "bush" else 0.0), 3, p])
	order.sort_custom(func(p, q): return p[0] < q[0])
	for one in order:
		match one[1]:
			0: Hero.draw(c, one[2], s.t)
			1: _boss(c, b)
			2: _strike(c, one[2])
			3: _grown(c, one[2])
	for f in s.fx:
		_effect(c, f)

## A print: the sole and four toes. In the trail it glows, so the direction of the toes is the first thing you see.
func _foot_print(c: CanvasItem, p: Dictionary) -> void:
	var t: float = p.t
	var a := minf(Kit.span(t, 0, 5), 1.0 - Kit.span(t, p.life - 30, p.life))
	var at := Vector2(p.x, p.y)
	var toes: float = p.toes
	var k := (1.35 if p.lit else 0.8) * (1.5 - 0.5 * Kit.ease_out(Kit.span(t, 0, 9)))
	var hot: float = 1.0 - Kit.span(t, 10, 90)
	var col: Color = EMBER.lerp(Color("5a2440"), 1.0 - hot) if p.lit else Color("4b2147")
	if p.lit:
		c.draw_set_transform(at, 0.0, Vector2(toes * k, 0.55 * k))
		c.draw_circle(Vector2(2, 0), 27, Color(FIRE[1], 0.26 * a * (0.4 + hot)))
	for pass_n in 2:
		var grow := 3.0 if pass_n == 0 else 0.0
		var paint := Color(Kit.INK if pass_n == 0 else col, a * (0.85 if p.lit else 0.5))
		c.draw_set_transform(at, 0.0, Vector2(toes * k, 0.55 * k))
		c.draw_circle(Vector2(-15, 0), 8 + grow, paint)                   # heel
		c.draw_line(Vector2(-14, 0), Vector2(6, 0), paint, 11 + grow * 2)
		c.draw_circle(Vector2(7, 0), 10 + grow, paint)
		for i in 4:
			c.draw_circle(Vector2(24 - absf(i - 1.2) * 2.4, -14 + i * 9.4), 5.0 - i * 0.5 + grow, paint)
	c.draw_set_transform(Vector2.ZERO)

func _leaf(c: CanvasItem, at: Vector2, ang: float, long: float, col: Color, outline := 2.0) -> void:
	if long < 4.0:
		return
	var d := Vector2.from_angle(ang)
	var n := d.orthogonal() * long * 0.24
	Kit.shape(c, PackedVector2Array([at, at + d * long * 0.4 + n, at + d * long, at + d * long * 0.4 - n]), col, outline)

## One shared drawing, turned to his side, squashed to the width of the turn, the white flash of a hit as a tint.
func _art(c: CanvasItem, move: String, tick: int, at: Vector2, face: float, tint: Color, ang := 0.0, size := 1.0) -> void:
	c.draw_set_transform(at, ang, Vector2(absf(face) * size, size))
	Kit.Art.boss(c, ART, move, tick, Vector2.ZERO, 1 if face > 0.0 else -1, tint)
	c.draw_set_transform(Vector2.ZERO)

func _boss(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	if b.st == "trail":
		return
	if b.st == "defeat" and t > 104:
		_tree(c, Vector2(b.x, b.y), t - 108.0)
	if b.st in ["intro", "vanish", "defeat"]:
		var u := 0.0
		if b.st == "intro":
			u = Kit.span(t, 66, 118)
		elif b.st == "vanish":
			u = Kit.span(t, 2, 40)
		else:
			u = Kit.span(t, 100, 146)
		if u > 0.0 and u < 1.0:
			_whirl(c, Vector2(b.x, b.y), u, t)
	var f := _frame(b)
	if f.is_empty():                                          # in the bush: the bush and its eyes are all there is
		return
	var alpha: float = f[3]
	if alpha < 0.04:
		return
	var face: float = b.dir if s.over != "" else s.face
	if b.st == "vanish" and alpha < 1.0:
		face *= cos(t * 0.7)                                  # he spins into the leaves
	if absf(face) < 0.5:                                       # never thinner than half: the side changes in the middle
		face = 0.5 if face >= 0.0 else -0.5
	var side := 1.0 if face > 0.0 else -1.0
	var down: bool = b.st == "flat" or b.st == "defeat"
	var z: float = 0.0 if down else b.z                      # the fall is inside the drawing
	var lying := Kit.span(t, 26, 40) if down else 0.0
	Kit.shadow(c, Vector2(b.x - side * 58.0 * lying, b.y), lerpf(118.0, 190.0, lying) * alpha, z)
	var recoil: float = maxf(b.flash - 2, 0.0) * 2.4
	var at := Vector2(b.x + side * (float(f[2]) - recoil), b.y - z)
	var tint := Color(3, 3, 3) if b.flash > 4 else Color(1, 1, 1, alpha)
	_art(c, f[0], f[1], at, face, tint, f[4])
	if b.st == "flat" and t > 24.0 and t < 112.0:            # embers of his fire, and leaves turning over his head
		var head := Vector2(b.x - side * 132.0, b.y - 34.0)
		for i in 5:
			var u := fposmod(s.t * 0.024 + Kit.noise(i), 1.0)
			c.draw_circle(head + Vector2((Kit.noise(i + 5) - 0.5) * 50 + sin(u * 9 + i) * 6, -10 - u * 60), 4.0 * (1.0 - u), FIRE[2] if i % 2 == 0 else FIRE[1])
		for i in 4:
			var a: float = t * 0.12 + i * TAU / 4
			_leaf(c, head + Vector2(cos(a) * 34, -40 + sin(a) * 10), a + 1.0, 17, YOUNG)
	if b.st in ["birds", "wake"]:
		var from := 10.0 if b.st == "birds" else 100.0
		var mouth := Vector2(b.x + side * 26.0, b.y - 146.0)
		for i in 3:
			var u := Kit.span(t, from + i * 7, from + 26 + i * 7)
			if u > 0.0 and u < 1.0:
				var arc := PackedVector2Array()
				for j in 9:
					arc.append(mouth + Vector2(side * cos(-0.8 + j * 0.16), sin(-0.8 + j * 0.16)) * (14 + 74 * Kit.ease_out(u)))
				c.draw_polyline(arc, Color(Kit.INK, 1.0 - u), 9)
				c.draw_polyline(arc, Color(CREAM, 1.0 - u), 5)
	if b.st == "spear" and t > 29.0 and t < 46.0:
		_gust(c, b, at, side, t)
	if b.st == "ambush" and t > 46.0 and t < 126.0:
		for i in 5:
			var y: float = b.y - 20 - i * 16
			var long: float = 40.0 + 50.0 * Kit.noise(i + int(t) / 3)
			c.draw_line(Vector2(b.x - b.dir * 70, y), Vector2(b.x - b.dir * (70 + long), y), Color(CREAM, 0.5), 4)

## The open hand reaches about 114 px; the danger reaches 247. A gust of leaves fills the rest, so the eye sees how far it goes.
func _gust(c: CanvasItem, b: Dictionary, at: Vector2, side: float, t: float) -> void:
	var hand := at + Vector2(side * 104.0, -132.0)
	var end := Vector2(b.x + b.dir * 247.0, b.y - 70.0)
	var u := Kit.span(t, 29, 46)
	for i in 3:
		var y := (i - 1) * 16.0
		c.draw_line(hand + Vector2(0, y * 0.5), end + Vector2(0, y), Color(CREAM, 0.7 * (1.0 - u)), 6.0 * (1.0 - u) + 1)
	for i in 11:
		var v := fposmod(Kit.ease_out(Kit.span(t, 29, 38)) + Kit.noise(i) * 0.9, 1.0) * minf(1.0, Kit.span(t, 29, 34) * 3.0)
		var q := hand.lerp(end, v) + Vector2(0, (Kit.noise(i + 20) - 0.5) * 44 * v)
		_leaf(c, q, t * 0.4 + i * 1.7, (20 - 7 * v) * (1.0 - Kit.span(t, 38, 46)), [YOUNG, LEAF, PINE][i % 3])

func _whirl(c: CanvasItem, at: Vector2, u: float, t: float) -> void:
	for i in 26:
		var a := t * (0.24 + 0.1 * Kit.noise(i)) + i * 2.4
		var h := fposmod(Kit.noise(i + 30) + u * 1.4, 1.0)
		var r := (24 + 44 * sin(h * PI)) * Kit.swell(u) + 90.0 * Kit.span(u, 0.7, 1.0) * Kit.noise(i + 9)
		var q := at + Vector2(cos(a) * r, -h * 165 + sin(a) * r * 0.28)
		_leaf(c, q, a * 1.7, (15 + 9 * Kit.noise(i)) * minf(1.0, (1.0 - u) * 5.0) + 2.0, [LEAF, YOUNG, FIRE[1]][i % 3])

# ---------------------------------------------------------------- the forest

## A pine nut or a cone in flight; the point is its middle, so it turns with the transform.
func _nut(c: CanvasItem, at: Vector2, ang: float, cone: bool) -> void:
	c.draw_set_transform(at, ang, Vector2.ONE)
	Kit.Art.boss(c, ART, "fx_cone" if cone else "fx_nut", 0, Vector2.ZERO)
	c.draw_set_transform(Vector2.ZERO)

## A root out of the ground: a thick hook, 0 to 1 grown.
func _root(c: CanvasItem, at: Vector2, high: float, bend: float, fat: float, n: int) -> void:
	if high < 5.0:
		return
	var pts := PackedVector2Array()
	for i in 7:
		var u := i / 6.0
		pts.append(at + Vector2(bend * (u * u * 1.1 - 0.35 * sin(u * PI)) + 3.0 * sin(u * 7.0 + n), -high * sin(u * PI * 0.56) / sin(PI * 0.56)))
	for i in 6:
		c.draw_line(pts[i], pts[i + 1], Kit.INK, fat * (1.0 - i / 7.0) * 2 + 7)
		c.draw_circle(pts[i], fat * (1.0 - i / 7.0) + 3.5, Kit.INK)
	for i in 6:
		var r := fat * (1.0 - i / 7.0)
		c.draw_line(pts[i], pts[i + 1], ROOT, r * 2)
		c.draw_circle(pts[i + 1], r * 0.86, ROOT)
	for i in 5:
		c.draw_line(pts[i] + Vector2(-fat * 0.35, 0), pts[i + 1] + Vector2(-fat * 0.3, 0), ROOT.lightened(0.3), maxf(fat * 0.3 * (1.0 - i / 7.0), 1.5))
	for i in [2, 4]:
		_leaf(c, pts[i], (-0.5 if i == 2 else -2.5), fat * 1.3 + 4, YOUNG)

func _clods(c: CanvasItem, at: Vector2, k: float, wide: float, n: int) -> void:
	for i in 6:
		var x := (i - 2.5) / 2.5
		Kit.disc(c, at + Vector2(x * wide * 0.5, 3 + 3 * Kit.noise(n + i)), (5 + 6 * Kit.noise(n + i * 3)) * k + 1.0, Color("6b3a4a"), 2.5)

## A drawn root, standing on its point, looking along the attack; sink takes it back into the street.
func _drawn_root(c: CanvasItem, move: String, tick: int, at: Vector2, way: float, size: float, sink: float) -> void:
	if sink <= 0.03 or tick < 0:
		return
	c.draw_set_transform(at, 0.0, Vector2(size, size * sink))
	Kit.Art.boss(c, ART, move, tick, Vector2.ZERO, 1 if way > 0.0 else -1)
	c.draw_set_transform(Vector2.ZERO)

func _grown(c: CanvasItem, p: Dictionary) -> void:
	var t: float = p.t
	var n: int = p.n
	var at := Vector2(p.x, p.y)
	var up := Kit.overshoot(Kit.span(t, 0, 10 if p.kind != "sprout" else 26)) * (1.0 - Kit.ease_in(Kit.span(t, p.life - 14, p.life)))
	var gone := 1.0 - Kit.ease_in(Kit.span(s.boss.t, 0, 40)) if s.boss.st == "defeat" else 1.0   # at his end the forest goes back to sleep
	up *= gone
	match p.kind:
		"root":                                                   # the drawn root grows by itself; it sinks back with the code
			var way: float = p.get("way", 1.0)
			var sink := (1.0 - Kit.ease_in(Kit.span(t, p.life - 14, p.life))) * gone
			_clods(c, at, up, 52, n)
			_drawn_root(c, "fx_root_small", 0, at - Vector2(way * 21.0, 0), way, 0.9, sink)
			_drawn_root(c, "fx_root", int(t), at, way, 0.62, sink)
		"wake":
			_clods(c, at, up, 96, n + int(at.y))
			var side := 1.0 if int(at.x) % 2 == 0 else -1.0
			var sink := (1.0 - Kit.ease_in(Kit.span(t, p.life - 14, p.life))) * gone
			_drawn_root(c, "fx_root", int(t) - 3, at + Vector2(-side * 30, 2), -side, 0.58, sink)
			_drawn_root(c, "fx_root", int(t), at, side, 1.0, sink)
		"sprout":
			_clods(c, at, minf(up, 1.0) * 0.6, 30, n)
			if up > 0.1:
				var top := at + Vector2(sin(s.t * 0.08 + n) * 2, -34 * up)
				Kit.limb(c, at, top, 3, 2, ROOT, 2.5)
				for i in 5:
					_leaf(c, top, -PI * 0.5 + (i - 2) * 0.62, 20 * up, YOUNG if i % 2 == 0 else LEAF)
		"bush":
			var shake := sin(t * 1.4) * 4.0 * Kit.swell(Kit.span(fposmod(t, 24.0), 2, 18))
			var his: bool = s.boss.st == "ambush" and absf(s.boss.x - at.x) < 4.0
			if his and s.boss.t < 46:                             # he is inside: it trembles a little more each tick
				shake = sin(t * 1.9) * (1.5 + 7.0 * Kit.span(s.boss.t, 0, 46))
			if up > 0.02:
				var lean := shake * 0.006
				c.draw_set_transform(at + Vector2(shake * 0.4, 0), lean, Vector2(up, up))
				Kit.Art.boss(c, ART, "fx_bush", 0, Vector2.ZERO)
				c.draw_set_transform(Vector2.ZERO)
			if his and t > 12.0 and t < 47.0:
				var open := 1.0 if fposmod(t, 21.0) > 3.0 else 0.2          # the eyes in the leaves
				for x: float in [-6.0, 18.0]:
					c.draw_set_transform(at + Vector2(s.boss.dir * x + shake, -92), 0.0, Vector2(1, open))
					c.draw_circle(Vector2.ZERO, 11, Kit.INK)
					c.draw_circle(Vector2.ZERO, 8, FIRE[2])
					c.draw_line(Vector2(2, -6), Vector2(2, 6), Kit.INK, 3)
				c.draw_set_transform(Vector2.ZERO)

func _cracks(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table()[k.name]
	var u := Kit.span(k.t, 0, m.warn)
	if k.t > m.warn:
		return
	for i in 7:
		var a := TAU * i / 7.0 + 0.3
		var p := PackedVector2Array([Vector2(k.x, k.y)])
		for j in 4:
			var r := (j + 1) / 4.0 * Kit.ease_out(u)
			p.append(Vector2(k.x + cos(a + (Kit.noise(i * 5 + j) - 0.5) * 0.5) * 70 * r, k.y + sin(a + (Kit.noise(i * 5 + j) - 0.5) * 0.5) * 62 * r))
		c.draw_polyline(p, Kit.INK, 7.0 * u + 1)
		c.draw_polyline(p, YOUNG, 3.0 * u)
	for i in 5:                                                             # pebbles jump before the roots come
		var hop := absf(sin(k.t * 0.5 + i)) * 12 * u
		Kit.disc(c, Vector2(k.x + (Kit.noise(i + 60) - 0.5) * 120, k.y + (Kit.noise(i + 70) - 0.5) * 100 - hop), 5, Color("6b3a4a"), 2)

## A blue jay: "fx_jay" flying, "fx_jay_dive", "fx_jay_landed". Flying and diving, the point is its middle.
func _jay(c: CanvasItem, at: Vector2, way: float, move: String, tick: int, ang := 0.0, k := 1.0) -> void:
	c.draw_set_transform(at, ang * way, Vector2(k, k))
	Kit.Art.boss(c, ART, move, tick, Vector2.ZERO, 1 if way > 0.0 else -1)
	c.draw_set_transform(Vector2.ZERO)

func _strike(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table()[k.name]
	var at := Vector2(k.x, k.y)
	var live: bool = k.t > m.warn
	match k.name:
		"nuts":
			var u := Kit.span(k.t, 25, m.warn)
			if u <= 0.0 or live:
				return
			var from := Vector2(s.boss.x + s.boss.dir * 104, s.boss.y - 134)      # the open hand of the throw
			var q := from.lerp(at + Vector2(0, -8), u) - Vector2(0, 170 * Kit.swell(u))
			Kit.shadow(c, at, 26 + 40 * u, 60 * (1.0 - u))
			_nut(c, q, k.t * 0.42 + k.id, k.id % 4 == 0)
		"birds":
			var way := 1.0 if k.id % 2 == 0 else -1.0
			var far := Vector2(at.x - way * 210, 70 + 20 * (k.id % 3))
			Kit.shadow(c, at, 30 + 50 * Kit.span(k.t, 0, m.warn), 0)
			if k.t < m.warn - 14:
				var a: float = k.t * 0.13 + k.id
				var enter := Kit.ease_out(Kit.span(k.t, 4, 30))
				_jay(c, far + Vector2(cos(a) * 26, sin(a) * 12 - 170 * (1.0 - enter)), way, "fx_jay", k.t + k.id * 5, 0.0, 1.0)
			else:
				var u := Kit.ease_in(Kit.span(k.t, m.warn - 14, m.warn + 1))
				var q := far.lerp(at - Vector2(0, 40), u)
				if live:
					var v := Kit.span(k.t, m.warn, m.warn + m.live)
					q = at + Vector2(way * 90 * v, -40 - 60 * v * v)
				for i in 3:
					c.draw_line(q - Vector2(way * (40 + i * 16), 52 - i * 12), q - Vector2(way * (90 + i * 16), 120 - i * 12), Color(CREAM, 0.6), 4)
				if live:
					_jay(c, q, way, "fx_jay", k.t, -0.2, 1.15)
				else:
					_jay(c, q, way, "fx_jay_dive", 0, 0.25, 1.15)
		"root":
			if live:
				for i in 5:
					Kit.disc(c, at + Vector2(signf(k.vx) * (14 + i * 7), 2 - absf(sin(k.t * 0.8 + i)) * 20), 5.5 - i * 0.6, Color("6b3a4a"), 2)
			else:
				var u := Kit.span(k.t, 0, m.warn)
				_clods(c, at, u * (0.9 + 0.2 * sin(k.t * 0.9)), 50, k.id)
		"wake":
			pass

func _effect(c: CanvasItem, f: Dictionary) -> void:
	var age: float = s.t - f.t0
	var at := Vector2(f.x, f.y)
	var n: int = f.t0
	match f.kind:
		"hit":
			Kit.burst(c, at, age, 36, CREAM, n)
		"gold":
			Kit.burst(c, at, age, 52, FIRE[2], n)
		"big":
			Kit.burst(c, at, age * 0.7, 88, FIRE[2], n)
			Kit.burst(c, at, age, 54, YOUNG, n + 9)
		"dust":
			if age < 20.0:
				var u := age / 20.0
				for i in 6:
					c.draw_circle(at + Vector2((i - 2.5) * (8 + 14 * u), 2 - 9 * u * Kit.noise(i)), (8 - 5 * u) * (0.6 + 0.6 * Kit.noise(i + n)), Color(0.86, 0.68, 0.72, 0.65 * (1.0 - u)))
		"flare":
			if age < 26.0:
				var u := Kit.ease_out(age / 26.0)
				for i in 13:
					var d := Vector2.from_angle(TAU * i / 13.0)
					c.draw_line(at + d * (20 + 80 * u), at + d * (36 + 104 * u), FIRE[i % 3], 10.0 * (1.0 - u) + 0.5)
		"leaves", "feathers":
			if age < 44.0:
				var u := age / 44.0
				var many := 16 if f.kind == "leaves" else 7
				for i in many:
					var d := Vector2.from_angle(TAU * i / many + Kit.noise(n + i)) * (18 + 100 * Kit.ease_out(u) * (0.5 + 0.6 * Kit.noise(n + i + 9)))
					var q := at + d + Vector2(sin(age * 0.2 + i) * 6, 60 * u * u)
					_leaf(c, q, age * 0.15 + i * 2.0, 18 * (1.0 - u) + 3, [LEAF, YOUNG, PINE][i % 3] if f.kind == "leaves" else [JAY, JAY.lightened(0.3), CREAM][i % 3], 2.0)

# ---------------------------------------------------------------- the end

func _tuft(c: CanvasItem, at: Vector2, r: float) -> void:
	if r < 3.0:
		return
	for i in 9:
		_leaf(c, at, PI + PI * i / 8.0 + sin(s.t * 0.05 + i) * 0.04, r * (1.0 + 0.16 * (i % 2)), PINE if i % 2 == 0 else LEAF, 2.5)
	c.draw_circle(at - Vector2(0, r * 0.1), r * 0.42, LEAF.lightened(0.12))

## An araucaria, the tree of the city: bare trunk, a candle-holder of branches on top.
func _tree(c: CanvasItem, at: Vector2, t: float) -> void:
	var g := Kit.overshoot(Kit.span(t, 0, 46))
	if g <= 0.02:
		return
	var sway := sin(s.t * 0.05) * 3.0 * Kit.span(t, 20, 60)
	Kit.shadow(c, at, 210 * minf(g, 1.0))
	for side in [-1.0, 1.0]:
		_root(c, at + Vector2(side * 12, 4), 20 * g, side * 48, 8, 3)
	var top := at + Vector2(sway, -286 * g)
	Kit.limb(c, at, top, 19 * minf(g, 1.0) + 1, 10 * minf(g, 1.0) + 1, ROOT, 4)
	for i in 9:
		var q := at.lerp(top, 0.05 + i * 0.09)
		c.draw_arc(q + Vector2(0, -6), 13 - i * 0.6, 0.4, 2.4, 6, WOOD.darkened(0.25), 3)
	for tier in 3:
		var open := Kit.overshoot(Kit.span(t, 22 + tier * 7, 56 + tier * 7))
		if open <= 0.03:
			continue
		var root := at.lerp(top, 0.7 + tier * 0.14)
		for side in [-1.0, 1.0]:
			var long: float = [118.0, 92.0, 56.0][tier] * open
			var elbow := root + Vector2(side * long * 0.6, 10 - tier * 6)
			var tip := root + Vector2(side * long + sway, -22 - tier * 10)
			Kit.limb(c, root, elbow, 7, 5, ROOT.darkened(0.12), 3)
			Kit.limb(c, elbow, tip, 5, 4, ROOT.darkened(0.12), 3)
			_tuft(c, elbow + Vector2(0, -6), 27 * open)
			_tuft(c, tip, 34 * open)
	_tuft(c, top + Vector2(0, -4), 40 * Kit.overshoot(Kit.span(t, 40, 66)))
	if t > 62.0:
		var u := Kit.ease_out(Kit.span(t, 62, 102))
		var perch := top + Vector2(-92, 6)
		var q := Vector2(perch.x - 330 * (1.0 - u), perch.y - 60 * Kit.swell(u) - 30 * (1.0 - u))
		if u < 0.98:
			_jay(c, q, 1.0, "fx_jay", int(t), 0.0, 0.95)
		else:
			_jay(c, perch + Vector2(0, 16), 1.0, "fx_jay_landed", 0, 0.0, 0.95)
