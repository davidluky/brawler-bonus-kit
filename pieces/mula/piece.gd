extends "res://kit/boss.gd"
## MULA SEM CABECA, in the old town of Salvador. STORYBOARD
## 0.0-2.4 s  Hooves on stone. A dark mule gallops in from the right with one ember on her neck, skids, rears: the fire bursts open.
## Fight      She never stands: she trots to your lane and picks a trick. The fire is her face: ears, muzzle, eyes, mood.
##   charge   lowers the neck, paws the stone three times, then gallops the whole lane (leave the lane)
##   kick     TURNS HER BACK, gathers the hind legs under her, and lashes out behind (guard, or step away)
##   stomp    rears high on the hind legs, drops both front hooves: a ring of sparks runs on the floor (jump)
##   breath   swallows her own fire, neck high, then blows it along the lane (guard, or leave the lane)
##   trail    phase 2: her hoof marks stay in the stone, glow, and flame up behind her (do not walk there, or jump)
##   double   phase 3: at the edge she does not brake, she spins on her hind legs and comes back in your new lane
## Weakness   A gallop that hits nobody ends in a long skid. The fire dies down to a candle, the iron bridle hangs in the
##            open and shines: 170 ticks in which every hit counts double. A gallop that hits you earns no such rest.
## Defeat     The bridle cracks and falls, the fire goes out in one breath, and behind the smoke is a mule with a head,
##            two long ears and no hurry. She shakes, and walks away.
## Hits       She freezes for 3 ticks, white, leans away.
## Drawings   The body, her fire, the breath and the flames on the floor are the shared drawings of art/bosses/mula (see
##            _drawing). By code: the light on the stones, sparks, dust, the ring, the hoof marks, and the mule with a head.
const COAT := Color("3c3d58")      # the coat of the shared drawings, for the mule with a head at the end
const FAR := Color("22222f")
const SHEEN := Color("6f7aa8")
const HOOF := Color("2b2430")
const IRON := Color("8d93a8")
const RED := Color("ff4b1f")
const ORANGE := Color("ffa02b")
const PALE := Color("fff3a8")
const EDGE := Color("5e0f1e")
const SPEED := 11.0
const STRIDE := 22.0      # ticks of one gallop cycle
const NEAR_EDGE := 118.0

func info() -> Dictionary:
	return {"kind": "boss", "title": "Mula sem Cabeca", "city": "salvador", "seconds": 99, "intro": 145, "outro": 250}

func start() -> void:
	s.boss = {"x": 720.0, "y": 420.0, "half": 66.0, "tall": 165.0, "hp": 320 if s.players == 1 else 560, "z": 0.0}
	s.rest = 40
	s.turn = 0
	s.gait = 0.0        # where in the stride she is, 0 to 1
	s.pace = 0.0        # px walked in the last tick, for the trot
	s.trod = 0.0        # the way she has walked, across and in depth: it moves the hooves
	s.was = Vector2(-1.0, -1.0)
	s.face = -1.0       # follows boss.dir, so that a turn takes some ticks
	s.fire = 1.0        # size of the flame, follows the mood
	s.legs = 1          # gallops still to do
	s.from_x = 720.0
	s.taken_before = 0
	s.hit_at = -100
	s.hit_z = 100.0

func moves() -> Dictionary:
	return {
		"charge": {"warn": 46, "live": 80, "wide": 150, "deep": 48, "damage": 15, "guard": false, "jump": false},
		"kick": {"warn": 32, "live": 7, "wide": 150, "deep": 58, "damage": 11, "guard": true, "jump": false},
		"stomp": {"warn": 40, "live": 9, "wide": 330, "deep": 112, "damage": 13, "guard": false, "jump": true},
		"breath": {"warn": 42, "live": 34, "wide": 250, "deep": 52, "damage": 11, "guard": true, "jump": false},
		"trail": {"warn": 30, "live": 52, "wide": 58, "deep": 34, "damage": 5, "guard": false, "jump": true},
		"double": {"warn": 38, "live": 80, "wide": 150, "deep": 48, "damage": 15, "guard": false, "jump": false},
	}

func poses() -> Array:
	return [["intro", "gallops in with one ember, skids, rears, the fire bursts open, 145 ticks"], ["trot", "diagonal pairs of legs, neck nodding, loop of 40 ticks"],
		["paw", "neck low and forward, rump high, near front hoof scrapes three times, 46 ticks"],
		["gallop", "gather, push with the hind legs, fly, land on the front legs, loop of 22 ticks"],
		["brake", "sits on the hind legs, front legs stiff and far ahead, long skid, 26 ticks"],
		["winded", "legs apart, neck hanging, ribs heaving, fire like a candle, bridle in the open, 170 ticks"],
		["proud", "head flame high, tosses the neck, 34 ticks"], ["kick", "back to the enemy, hind legs gather 32 ticks, lash straight back, settle"],
		["stomp", "rears for 34 ticks, front hooves fold, drops in 6"], ["breath", "neck high, fire sucked in 42 ticks, then thrown forward 34 ticks"],
		["spin", "turns on the hind legs at the edge, front legs in the air, 38 ticks"], ["hurt", "leans away, fire blown back, 7 ticks"],
		["phase", "rears and stands, the fire doubles, 64 ticks"], ["defeat", "bridle falls, fire goes out in smoke, a real head, she shakes it and walks away, 250 ticks"]]

# ---------------------------------------------------------------- behaviour

## The kit does not call boss_tick in the entrance and after the defeat: only their sounds are added here.
func step(inputs: Array) -> void:
	super(inputs)
	var t: int = s.t
	if t < 60 and t % 11 == 2:
		play("hoof")
	if t == 62:
		play("skid")
	if t == 100:
		play("roar")
	if s.over == "win":
		match int(s.over_t):
			26: play("crack")
			44: play("clang")
			66: play("sigh")
			118: play("snort")
		if s.over_t > 140 and s.over_t % 17 == 0:
			play("clop")

func boss_tick() -> void:
	var b: Dictionary = s.boss
	if b.flash > 3 and b.st in ["idle", "winded", "proud"]:   # hit stop
		b.t -= 1
		return
	s.face = move_toward(s.face, float(b.dir), 0.2)
	var here := Vector2(b.x, b.y)
	if s.was.x >= 0.0 and b.st == "idle":
		var went: Vector2 = here - s.was
		s.trod += went.length() * (-1.0 if went.x * b.dir < -0.2 else 1.0)
	s.was = here
	s.fire = lerpf(s.fire, _mood(b), 0.12)
	var h := nearest_hero()
	match b.st:
		"idle":
			_prowl(b, h)
		"charge", "double":
			_gallop(b)
		"spin":
			if b.t >= 1:
				go("double")
		"brake":
			if b.t < 26:
				var slide: float = b.dir * 5.0 * (1.0 - b.t / 26.0)
				b.x += slide
				for k in s.strikes:      # the gallop hurts until she has stopped, so it reaches the corner
					if k.name in ["charge", "double"]:
						k.vx = slide
						k.t = mini(k.t, table()[k.name].warn + table()[k.name].live - 2)
				return
			s.strikes = s.strikes.filter(func(k): return not (k.name in ["charge", "double"]))
			if s.taken > s.taken_before:
				go("proud")
			else:
				b.dir = -b.dir       # comes to rest with the bridle toward the street
				go("winded")
				play("tired")
		"winded":
			if b.t % 34 == 20:
				play("puff")
			if b.t >= 170:
				_rest()
		"proud":
			if b.t >= 34:
				_rest()
		"kick":
			if b.t == 30:
				play("kick")
			if b.t >= 62:
				_rest()
		"stomp":
			if b.t == 39:
				play("boom")
			if b.t >= 74:
				_rest()
		"breath":
			if b.t == 4:
				play("inhale")
			if b.t == 41:
				play("blow")
			if b.t >= 92:
				_rest()
		"phase":
			if b.t >= 64:
				_rest()

func _mood(b: Dictionary) -> float:
	match b.st:
		"winded":
			return 0.24
		"brake":
			return 0.6
		"proud":
			return 1.35
		"charge", "double":
			return 1.25
		"phase":
			return 1.8
		"breath":
			return 0.3 if b.t < 40 else (1.5 if b.t < 74 else 0.8)
	return 1.0 + 0.12 * (s.phase - 1)

## Trots: into the lane of the hero, and at a distance she likes.
func _prowl(b: Dictionary, h: Dictionary) -> void:
	b.dir = 1 if h.x > b.x else -1
	var want: float = clampf(h.x - b.dir * 215.0, 130.0, 830.0)
	var old := Vector2(b.x, b.y)
	b.x = move_toward(b.x, want, 1.5 + 0.35 * s.phase)
	b.y = move_toward(b.y, h.y, 1.3)
	s.pace = lerpf(s.pace, old.distance_to(Vector2(b.x, b.y)), 0.2)
	var way: float = -1.0 if (b.x - old.x) * b.dir < 0.0 else 1.0
	s.gait = fposmod(s.gait + way * (0.008 + 0.012 * s.pace), 1.0)
	if int(b.t) % 20 == 0:
		play("clop")
	if b.t >= s.rest and (absf(h.y - b.y) < 24.0 or b.t >= s.rest + 40):
		_choose(h)

func _gallop(b: Dictionary) -> void:
	var m: Dictionary = table()[b.st]
	if b.t < m.warn:
		if b.st == "double":   # she crosses over to the new lane while she spins on her hind legs
			b.y = lerpf(b.from_y, b.to_y, Kit.ease_io(Kit.span(b.t, 2, 24)))
		if b.st == "charge" and int(b.t) in [10, 22, 34]:
			play("scrape")
		return
	if b.t == m.warn:
		s.gait = 0.0
		s.from_x = b.x
		play("roar")
	b.x += b.dir * SPEED
	s.gait = fposmod(s.gait + 1.0 / STRIDE, 1.0)
	var run: int = b.t - m.warn
	if run % 11 == 0:
		play("hoof")
	if s.phase >= 2 and run % 20 == 7:
		strike("trail", b.x - b.dir * 50.0, b.y)
	var margin: float = NEAR_EDGE + (4.0 if s.legs > 1 else 60.0)    # she spins only once the corner is in reach; a brake skids into it
	if (b.dir > 0 and b.x > Kit.W - margin) or (b.dir < 0 and b.x < margin):
		var name: String = b.st
		s.legs -= 1
		play("skid")
		if s.legs > 0:
			s.strikes = s.strikes.filter(func(k): return k.name != name)
			_turn_back(b)
		else:
			go("brake")

func _turn_back(b: Dictionary) -> void:
	b.dir = -b.dir
	b.from_y = b.y
	b.to_y = clampf(nearest_hero().y, 366.0, 476.0)
	go("double")
	strike("double", b.x + b.dir * 20.0, b.to_y, b.dir * SPEED)

func _rest() -> void:
	go("idle")
	s.pace = 0.0
	s.rest = [40, 30, 20][s.phase - 1]

func _choose(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	s.turn += 1
	var list := ["charge", "stomp", "charge", "kick"]
	if s.phase == 2:
		list = ["charge", "breath", "kick", "charge", "stomp"]
	if s.phase == 3:
		list = ["double", "breath", "stomp", "double", "kick"]
	var pick: String = list[(s.turn + rand_int(0, 1)) % list.size()]
	var gap := absf(h.x - b.x)
	if pick == "kick" and gap > 235.0:
		pick = "charge"
	if pick == "stomp" and gap > 260.0:
		pick = "breath" if s.phase > 1 else "charge"
	b.dir = 1 if h.x > b.x else -1
	s.legs = 2 if pick == "double" else 1
	s.taken_before = s.taken
	match pick:
		"charge", "double":
			go("charge")
			strike("charge", b.x + b.dir * 20.0, b.y, b.dir * SPEED)
		"kick":
			b.dir = -b.dir
			go("kick")
			strike("kick", b.x - b.dir * 135.0, b.y)
		"stomp":
			go("stomp")
			strike("stomp", b.x + b.dir * 50.0, b.y)
		"breath":
			go("breath")
			strike("breath", b.x + b.dir * 205.0, b.y)

func boss_hurt(kind: String, damage: int, _hero: Dictionary) -> int:
	if s.boss.st == "phase":
		return 0
	s.hit_at = s.t
	s.hit_z = {"punch": 132.0, "kick": 100.0, "air": 124.0}[kind]
	if s.boss.st in ["winded", "brake"]:
		play("clang")
		return damage * 2
	return damage

func phase_changed(_phase: int) -> void:
	s.strikes.clear()
	go("phase")
	play("roar")
	play("bray")

func make_sounds() -> Dictionary:
	return {
		"clop": Synth.mix([Synth.tone(520, 260, 0.06, 0.25, "triangle"), Synth.hiss(0.03, 0.2, 0.2)]),
		"hoof": Synth.after(Synth.mix([Synth.tone(210, 70, 0.1, 0.5), Synth.hiss(0.05, 0.4, 0.3)]), Synth.mix([Synth.tone(260, 80, 0.1, 0.5), Synth.hiss(0.05, 0.4, 0.3)]), 0.07),
		"scrape": Synth.mix([Synth.hiss(0.16, 0.35, 0.25), Synth.tone(1900, 1200, 0.12, 0.08, "saw")]),
		"skid": Synth.mix([Synth.hiss(0.5, 0.4, 0.2), Synth.tone(2300, 900, 0.4, 0.09, "saw")]),
		"roar": Synth.mix([Synth.hiss(0.8, 0.45, 0.9), Synth.tone(90, 160, 0.5, 0.35, "saw", 0.05)]),
		"bray": Synth.after(Synth.tone(620, 880, 0.26, 0.25, "saw", 0.03), Synth.tone(380, 210, 0.42, 0.3, "saw", 0.02), 0.22),
		"tired": Synth.mix([Synth.tone(420, 90, 0.6, 0.25, "triangle"), Synth.hiss(0.7, 0.3, 0.8)]),
		"puff": Synth.hiss(0.3, 0.22, 0.7),
		"kick": Synth.mix([Synth.tone(300, 60, 0.18, 0.6), Synth.hiss(0.22, 0.45, 0.45)]),
		"boom": Synth.mix([Synth.tone(110, 34, 0.5, 0.8), Synth.hiss(0.35, 0.5, 0.5), Synth.tone(1600, 700, 0.12, 0.12, "square")]),
		"inhale": Synth.tone(140, 700, 0.6, 0.18, "saw", 0.4),
		"blow": Synth.mix([Synth.hiss(0.9, 0.5, 0.85), Synth.tone(180, 90, 0.7, 0.35, "saw", 0.03)]),
		"crack": Synth.mix([Synth.tone(2600, 1400, 0.08, 0.35, "square"), Synth.hiss(0.1, 0.5, 0.1)]),
		"clang": Synth.mix([Synth.tone(1240, 1230, 0.5, 0.22), Synth.tone(1873, 1860, 0.4, 0.16), Synth.tone(3110, 3090, 0.2, 0.1)]),
		"sigh": Synth.mix([Synth.hiss(1.1, 0.45, 0.8), Synth.tone(500, 160, 0.9, 0.15, "sine", 0.1)]),
		"snort": Synth.after(Synth.hiss(0.12, 0.35, 0.6), Synth.hiss(0.2, 0.4, 0.7), 0.13),
	}

# ---------------------------------------------------------------- pose: everything the body does, as numbers

## Hoof of a leg at `u` of its cycle: on the ground it goes back, in the air it folds and comes forward.
func _hoof(u: float, ground: float, reach: float, lift: float) -> Vector2:
	var p := fposmod(u, 1.0)
	if p < ground:
		return Vector2(lerpf(reach, -reach, p / ground), 0)
	var v := (p - ground) / (1.0 - ground)
	return Vector2(lerpf(-reach, reach, Kit.ease_io(v)), -lift * sin(v * PI))

func _blend(p: Dictionary, q: Dictionary, u: float) -> Dictionary:
	var out := {}
	for key in p:
		out[key] = lerp(p[key], q[key], u)
	return out

## Feet: a hind far, b hind near, c front far, d front near. tilt > 0 lifts the chest. up lifts the whole body.
func _stand() -> Dictionary:
	return {"a": Vector2(-46, 0), "b": Vector2(-66, 0), "c": Vector2(62, 0), "d": Vector2(46, 0), "tilt": 0.0, "up": 0.0, "neck": 0.0, "wind": 0.0, "shift": 0.0}

func _trotting(g: float, k: float) -> Dictionary:
	var p := _stand()
	var q := {"a": 0.0, "b": 0.5, "c": 0.5, "d": 0.0}
	for key in q:
		p[key] += _hoof(g + q[key], 0.55, 22.0 * k, 18.0 * k)
	p.up = 4.0 * k * absf(sin(g * TAU))
	p.neck = 0.07 * sin(g * TAU * 2.0 - 0.7)
	p.tilt = 0.02 * sin(g * TAU * 2.0)
	p.wind = 0.15 * k
	return p

func _galloping(g: float) -> Dictionary:
	var p := _stand()
	p.a = Vector2(-44, 0) + _hoof(g, 0.29, 38, 34) + Vector2(16, 0)
	p.b = Vector2(-50, 0) + _hoof(g - 0.11, 0.29, 38, 36) + Vector2(16, 0)
	p.c = Vector2(56, 0) + _hoof(g - 0.42, 0.29, 40, 40)
	p.d = Vector2(50, 0) + _hoof(g - 0.54, 0.29, 40, 42)
	p.tilt = 0.13 * cos((g - 0.08) * TAU)
	p.up = 7.0 + 11.0 * cos((g - 0.92) * TAU)
	for key in ["a", "b", "c", "d"]:       # all four in the air together, for a moment
		p[key].y -= 13.0 * pow(maxf(cos((g - 0.92) * TAU), 0.0), 3.0)
	p.neck = 0.42 + 0.14 * cos((g - 0.25) * TAU)
	p.wind = 1.0
	return p

func _rearing(paw: float) -> Dictionary:
	var p := _stand()
	p.a = Vector2(-34, 0)
	p.b = Vector2(-58, 0)
	p.c = Vector2(66, -150 + sin(paw) * 12)
	p.d = Vector2(50, -132 - sin(paw + 1.4) * 14)
	p.tilt = 0.82
	p.up = -4.0
	p.neck = 0.42
	p.shift = -6.0
	return p

func _braking() -> Dictionary:
	var p := _stand()
	p.a = Vector2(-6, 0)
	p.b = Vector2(-24, 0)
	p.c = Vector2(106, 0)
	p.d = Vector2(92, 0)
	p.tilt = 0.30
	p.up = -20.0
	p.neck = -0.45
	p.wind = -0.7
	p.shift = -8.0
	return p

func _pose(b: Dictionary) -> Dictionary:
	var t: float = b.t
	var trot := _trotting(s.gait, clampf(s.pace / 1.2, 0.25, 1.0))
	var stand := _stand()
	match b.st:
		"intro":
			var st: float = s.t
			if st < 62:
				return _galloping(st / STRIDE)
			var p := _blend(_galloping(62.0 / STRIDE), _braking(), Kit.ease_out(Kit.span(st, 62, 70)))
			p = _blend(p, _rearing(st * 0.3), Kit.ease_io(Kit.span(st, 82, 102)))
			return _blend(p, stand, Kit.ease_in(Kit.span(st, 124, 136)))
		"idle":
			return trot
		"charge", "double":
			var warn: float = table()[b.st].warn
			if t >= warn:
				return _blend(stand, _galloping(s.gait), Kit.span(t, warn, warn + 5))
			if b.st == "double":
				var q := _blend(_braking(), _rearing(t * 0.4), Kit.ease_out(Kit.span(t, 0, 16)))
				return _blend(q, stand, Kit.ease_in(Kit.span(t, 28, 38)))
			var low := _stand()
			low.tilt = -0.17
			low.up = -7.0
			low.neck = 0.62
			low.wind = 0.35
			low.shift = -14.0
			var scrape := fmod(maxf(t - 6.0, 0.0), 12.0) / 12.0
			low.d = Vector2(74, -18 * sin(minf(scrape * 2.0, 1.0) * PI)) - Vector2(56 * Kit.ease_out(Kit.span(scrape, 0.45, 0.9)), 0)
			var gone := _blend(trot, low, Kit.ease_io(Kit.span(t, 0, 12)))
			gone.shift -= 10.0 * Kit.ease_io(Kit.span(t, 36, 46))
			return gone
		"brake":
			return _blend(_galloping(s.gait), _braking(), Kit.ease_out(Kit.span(t, 0, 8)))
		"winded":
			var heave := sin(t * 0.185)
			var w := _stand()
			w.a = Vector2(-40, 0)
			w.b = Vector2(-78, 0)
			w.c = Vector2(78, 0)
			w.d = Vector2(48, 0)
			w.up = -9.0 + 3.0 * heave
			w.tilt = -0.07 + 0.02 * heave
			w.neck = 0.92 + 0.06 * heave
			return _blend(_blend(_braking(), w, Kit.ease_io(Kit.span(t, 0, 20))), stand, Kit.ease_io(Kit.span(t, 154, 170)))
		"proud":
			var up := _stand()
			up.neck = -0.3 + 0.2 * sin(t * 0.45)
			up.tilt = 0.06
			return _blend(_blend(_braking(), up, Kit.ease_out(Kit.span(t, 0, 12))), stand, Kit.ease_io(Kit.span(t, 24, 34)))
		"kick":
			var sit := _stand()
			sit.a = Vector2(-22, 0)
			sit.b = Vector2(-34, 0)
			sit.tilt = 0.10
			sit.up = -18.0
			sit.neck = -0.25
			sit.shift = 12.0 + sin(t * 1.3) * 1.5
			var out := _stand()
			out.a = Vector2(-168, -96)
			out.b = Vector2(-178, -112)
			out.tilt = -0.42
			out.up = 4.0
			out.neck = 0.55
			out.wind = 0.6
			out.shift = 6.0
			var p := _blend(stand, sit, Kit.ease_io(Kit.span(t, 2, 20)))
			p = _blend(p, out, Kit.ease_out(Kit.span(t, 28, 33)))
			return _blend(p, stand, Kit.ease_io(Kit.span(t, 40, 58)))
		"stomp":
			var p := _blend(stand, _rearing(t * 0.33), Kit.overshoot(Kit.span(t, 0, 22)))
			var land := _stand()
			land.tilt = -0.14
			land.up = -14.0
			land.neck = 0.5
			land.wind = -0.4
			land.c = Vector2(84, 0)
			land.d = Vector2(70, 0)
			p = _blend(p, land, Kit.ease_in(Kit.span(t, 33, 39)))
			return _blend(p, stand, Kit.ease_io(Kit.span(t, 48, 70)))
		"breath":
			var full := _stand()
			full.tilt = 0.16
			full.neck = -0.62
			full.shift = -12.0
			full.wind = -0.2
			var out := _stand()
			out.tilt = -0.08
			out.neck = 0.72 + 0.03 * sin(t * 1.7)
			out.shift = 8.0
			out.c = Vector2(86, 0)
			out.up = -6.0
			var p := _blend(stand, full, Kit.ease_io(Kit.span(t, 0, 30)))
			p = _blend(p, out, Kit.ease_out(Kit.span(t, 38, 45)))
			return _blend(p, stand, Kit.ease_io(Kit.span(t, 74, 90)))
		"phase":
			var p := _blend(stand, _rearing(t * 0.42), Kit.overshoot(Kit.span(t, 0, 18)))
			return _blend(p, stand, Kit.ease_in(Kit.span(t, 48, 58)))
		"defeat":
			var sad := _stand()
			sad.neck = 0.8
			sad.up = -8.0
			sad.c = Vector2(74, 0)
			var p := _blend(stand, sad, Kit.ease_io(Kit.span(t, 0, 24)))
			p = _blend(p, stand, Kit.ease_io(Kit.span(t, 74, 100)))
			p.neck += 0.22 * sin(t * 0.75) * Kit.swell(Kit.span(t, 98, 134))     # shakes the new head
			if t > 134:
				var walk := _trotting(t / 44.0, 1.0)
				walk.up *= 0.4
				walk.neck = 0.18 + 0.09 * sin(t / 44.0 * TAU * 2.0)
				p = _blend(p, walk, Kit.ease_io(Kit.span(t, 134, 148)))
			return p
	return stand

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var b: Dictionary = s.boss
	_lane(c, b)
	draw_warnings(c)
	var order := []
	for h in s.heroes:
		order.append([h.y, 0, h])
	order.append([b.y if b.st != "defeat" else 600.0, 1, b])     # at the end nobody hides her
	for k in s.strikes:
		if k.name == "trail":
			order.append([k.y - 6.0, 2, k])
	order.sort_custom(func(p, q): return p[0] < q[0])
	for one in order:
		if one[1] == 0:
			Hero.draw(c, one[2], s.t)
		elif one[1] == 1:
			_mule(c, b)
		else:
			_mark(c, one[2])
	var age: int = s.t - s.hit_at
	Kit.burst(c, Vector2(b.x + b.dir * 34.0, b.y - s.hit_z), age, 48.0 if b.st == "winded" else 34.0, PALE if b.st == "winded" else ORANGE, s.hit_at)

## Before a gallop, embers run along the lane: this is where she will pass.
func _lane(c: CanvasItem, b: Dictionary) -> void:
	if not b.st in ["charge", "double"]:
		return
	var warn: float = table()[b.st].warn
	if b.t >= warn:
		return
	var u := Kit.ease_io(Kit.span(b.t, 6, warn - 6))
	for i in 11:
		var x: float = b.x + b.dir * (120.0 + i * 74.0)
		if x < 10.0 or x > 950.0 or i > u * 13.0:
			continue
		var beat := 0.5 + 0.5 * sin(b.t * 0.5 - i * 0.9)
		var d: float = b.dir
		var y: float = b.y
		var arrow := PackedVector2Array([Vector2(x - d * 16, y - 17), Vector2(x + d * 14, y), Vector2(x - d * 16, y + 17), Vector2(x - d * 5, y)])
		c.draw_colored_polygon(arrow, Color(PALE, 0.35 + 0.6 * beat))
		arrow.append(arrow[0])
		c.draw_polyline(arrow, Color(EDGE, 0.8), 3)

## A hoof mark: a dark horseshoe that glows, then burns.
func _mark(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table().trail
	var heat := Kit.span(k.t, 0, m.warn)
	var gone := Kit.span(k.t, m.warn + m.live - 14, m.warn + m.live)
	c.draw_set_transform(Vector2(k.x, k.y), 0.0, Vector2(1.0, 0.5))
	c.draw_circle(Vector2.ZERO, 30, Color(1.0, 0.4, 0.1, 0.25 * heat * (1.0 - gone)))
	c.draw_arc(Vector2.ZERO, 17, 0.7, TAU - 0.7, 14, Color(0.16, 0.05, 0.08, 1.0 - gone), 12)
	c.draw_arc(Vector2.ZERO, 17, 0.7, TAU - 0.7, 14, Color(RED.lerp(PALE, heat), 1.0 - gone), 5)
	c.draw_set_transform(Vector2.ZERO)
	if k.t > m.warn - 8:                   # two or three drawn flames in each mark, never on the same tick
		var tall := Kit.overshoot(Kit.span(k.t, m.warn - 8, m.warn + 6)) * (1.0 - gone)
		for i in 3:
			var size := tall * (0.62 + 0.22 * float(i == 1))
			if size < 0.05:
				continue
			c.draw_set_transform(Vector2(k.x + (i - 1) * 17, k.y - 2 + float(i == 1) * 3), 0.0, Vector2(size, size))
			Kit.Art.boss(c, "mula", "fx_flame", int(s.t) + int(k.id) * 7 + i * 9, Vector2.ZERO, 1 if (i + int(k.id)) % 2 == 0 else -1)
		c.draw_set_transform(Vector2.ZERO)

## Several round masses that share one ink outline: [a, b, ra, rb].
func _mass(c: CanvasItem, parts: Array, col: Color, line := 3.5) -> void:
	for pass_ in 2:
		var g := line if pass_ == 0 else 0.0
		var paint: Color = Kit.INK if pass_ == 0 else col
		for one in parts:
			var a: Vector2 = one[0]
			var z: Vector2 = one[1]
			var ra: float = one[2] + g
			var rb: float = one[3] + g
			c.draw_circle(a, ra, paint)
			c.draw_circle(z, rb, paint)
			var n := (z - a).orthogonal().normalized()
			c.draw_colored_polygon(PackedVector2Array([a + n * ra, z + n * rb, z - n * rb, a - n * ra]), paint)

func _hind(c: CanvasItem, hip: Vector2, hoof: Vector2, col: Color, straight: float) -> void:
	var away := (hoof - hip).normalized()
	var hock := hoof + Vector2(-13, -36).lerp(-away * 36.0, straight) + Vector2(0, minf(-hoof.y, 40.0) * 0.1)
	var stifle := Kit.joint(hip, hock, 50, 50, 1)
	hock = stifle + (hock - stifle).limit_length(52.0)
	_mass(c, [[hip, stifle, 26, 15], [stifle, hock, 13, 7.5], [hock, hoof + Vector2(-3, -12), 7.5, 6]], col.darkened(0.22))
	_mass(c, [[hip + Vector2(3, -4), stifle + Vector2(3, -3), 20, 10], [stifle + Vector2(2, -1), hock + Vector2(1, 0), 8, 4]], col, 0.0)
	_foot(c, hoof, (hoof - hock).normalized(), straight)

func _front(c: CanvasItem, top: Vector2, hoof: Vector2, col: Color) -> void:
	var fold := clampf(-hoof.y / 60.0, 0.0, 1.0)
	var fet := hoof + Vector2(-3 - 8 * fold, -13)
	var knee := Kit.joint(top, fet, 54, 50, 1)
	fet = knee + (fet - knee).limit_length(52.0)
	_mass(c, [[top, knee, 17, 9], [knee, fet, 8.5, 6]], col.darkened(0.22))
	_mass(c, [[top + Vector2(3, -3), knee + Vector2(2, 0), 12, 6]], col, 0.0)
	_foot(c, fet + Vector2(3 + 8 * fold, 13), (fet - knee).normalized(), 0.0)

func _foot(c: CanvasItem, at: Vector2, d: Vector2, straight: float) -> void:
	var down := Vector2(0, 1).lerp(d, maxf(straight, 0.5 if at.y < -8.0 else 0.0)).normalized()
	var fwd := Vector2(down.y, -down.x)
	var top := at - down * 15.0
	Kit.shape(c, PackedVector2Array([top - fwd * 7, top + fwd * 8, at + fwd * 14, at - fwd * 8]), HOOF, 3)
	c.draw_line(at - fwd * 7, at + fwd * 12, ORANGE if s.fire > 0.4 else IRON, 3.5)

const AWAY := 70          # tick of the defeat where the drawn body gives way to the mule with a real head, behind the smoke

func _mule(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var at := Vector2(b.x, b.y)
	var fire: float = s.fire
	if b.st == "intro":
		var st: float = s.t
		at.x += maxf(62.0 - st, 0.0) * SPEED + 40.0 * (1.0 - Kit.ease_out(Kit.span(st, 62, 88)))
		fire = 0.16 + 1.5 * Kit.overshoot(Kit.span(st, 98, 108)) - 0.66 * Kit.ease_io(Kit.span(st, 120, 145))
	if b.st == "defeat":
		at.x -= _street(b) * 2.9 * maxf(t - 150.0, 0.0)      # out by the nearer side
		fire = lerpf(1.0, 0.5, Kit.span(t, 0, 40)) + 1.1 * Kit.swell(Kit.span(t, 44, 72))
		fire *= 1.0 - Kit.ease_in(Kit.span(t, 60, 70))
	var hurt: float = maxf(b.flash - 1.0, 0.0) / 6.0
	var push := 0.0
	if hurt > 0.0:
		push = 9.0 * hurt * (1.0 if nearest_hero().x < b.x else -1.0)
	var face: float = s.face
	if b.st == "defeat":
		face = lerpf(lerpf(b.dir, _street(b), Kit.ease_io(Kit.span(t, 2, 16))), -_street(b), Kit.ease_io(Kit.span(t, 134, 148)))
	if absf(face) < 0.5:          # never thinner than half: the side changes in the middle
		face = 0.5 * (1.0 if face >= 0.0 else -1.0)
	var coded: bool = b.st == "defeat" and t >= AWAY
	# light of the fire on the stones, shadow
	c.draw_set_transform(at + Vector2(face * 70, 4), 0.0, Vector2(1.0, 0.26))
	for i in 3:
		c.draw_circle(Vector2.ZERO, (60 + i * 38) * (0.4 + 0.6 * minf(fire, 1.5)), Color(1.0, 0.88, 0.35, 0.2 * minf(fire, 1.2)))
	c.draw_set_transform(Vector2.ZERO)
	var p := _pose(b) if coded else {}
	Kit.shadow(c, at + Vector2(-10 * face, 0), 200, maxf(p.up, 0.0) * 5.0 + 90.0 * absf(p.tilt) if coded else 0.0)
	var still: bool = s.over != "" and b.st != "defeat"     # the heroes lost: the rules stopped, she stands and burns
	if not still:
		_dust(c, b, at)
	if coded:
		_coded_body(c, b, at, p, face, push, fire, hurt)
		_bridle_falls(c, at, face, t, Vector2.ZERO)
		return
	# the body: the shared drawings of art/bosses/mula
	var pick := ["idle", int(s.over_t)] if still else _drawing(b)
	var side := 1 if face > 0.0 else -1
	var tint := Color(3, 3, 3) if b.flash > 4 else Color.WHITE
	if pick[0] == "stomp" and pick[1] >= 40:          # the drawing ends 21 px ahead: the step back is hidden in the blow
		push -= 21.0 * absf(face) * side
	c.draw_set_transform(at + Vector2(push, 0), 0.0, Vector2(absf(face), 1.0))
	Kit.Art.boss(c, "mula", pick[0], pick[1], Vector2.ZERO, side, tint)
	if b.st == "breath" and pick[1] >= 39:            # the fire that leaves her, from tick 39 of the drawing: 37 ticks, and then it fades
		var left := 1.0 - Kit.span(pick[1] - 39, 34, 44)
		if left > 0.0:
			Kit.Art.boss(c, "mula", "fx_breath", pick[1] - 39, Vector2.ZERO, side, Color(tint, left))
	c.draw_set_transform(Vector2.ZERO)
	var off: Vector2 = HEAD.get(pick[0], Vector2(95, -180))
	var head := at + Vector2(push + off.x * absf(face) * side, off.y)
	if b.st != "winded":
		_sparks(c, head, fire, 1.0 if b.st in ["charge", "double"] and b.t >= table()[b.st].warn else 0.3, side)
	if b.st == "winded":
		var beat := 0.5 + 0.5 * sin(b.t * 0.3)
		var ring := at + Vector2(push + 100.0 * absf(face) * side, -96)
		for i in 8:                        # the collar shines: hit now
			var d := Vector2.from_angle(i * TAU / 8.0 + b.t * 0.02)
			c.draw_line(ring + d * (41 + 6 * beat), ring + d * (57 + 14 * beat), Color(EDGE, 0.3 + 0.5 * beat), 9)
			c.draw_line(ring + d * (42 + 6 * beat), ring + d * (56 + 14 * beat), Color(PALE, 0.45 + 0.55 * beat), 5)
	if still:
		return
	if b.st == "breath":
		_blow_fire(c, b, head)
	if b.st == "stomp":
		_ring(c, b)
	if b.st == "kick":
		_gust(c, b, side, absf(face))
	if b.st == "defeat":
		Kit.burst(c, head, t - 26.0, 40, PALE, 3)     # the collar cracks
		_bridle_falls(c, at, face, t, head)

## Which drawing and which of its ticks, for each state. The numbers of the rules never change here.
func _drawing(b: Dictionary) -> Array:
	var t: int = b.t
	match b.st:
		"intro":
			var st: int = s.t
			if st < 62:
				return ["gallop", st * 11 / 8]
			if st < 84:
				return ["brake", st - 62]
			if st < 116:
				return ["stomp", mini(st - 84, 30)]
			return ["stomp", 30 + (st - 116) * 3 / 2]
		"idle", "proud":
			if b.st == "idle" and s.pace > 0.45:     # the hooves follow the stones: 111 px for each turn of the loop
				return ["walk", int(fposmod(s.trod, 111.0) * 56.0 / 111.0)]
			return ["idle", t]
		"charge", "double":
			var warn: int = table()[b.st].warn
			if t < warn:
				return ["paw", _beat(t, 48, warn)] if b.st == "charge" else ["stomp", t]
			return ["gallop", (t - warn) * 11 / 8]   # she runs 11 px a tick, the drawing 8
		"brake":
			return ["brake", t]
		"spin":
			return ["stomp", 30]
		"winded":
			return ["winded", t]
		"phase":
			return ["hurt", t] if t < 24 else ["idle", t - 24]
		"kick":
			return ["kick", _beat(t, 38, 32)]
		"stomp":
			return ["stomp", t]
		"breath":
			return ["breath", _beat(t, 39, 42)]   # the drawn fire leaves the neck on 39, the first tick of fx_breath
		"defeat":
			return ["fall", t]
	return ["idle", t]

## Up to the end of the warning the drawing runs faster or slower, so that its blow lands on the first dangerous tick.
func _beat(t: int, hit: int, warn: int) -> int:
	return hit * t / warn if t < warn else hit + t - warn

## Where the fire sits in each drawing, looking right, from the point on the floor (only for sparks and embers).
const HEAD := {"idle": Vector2(95, -185), "walk": Vector2(95, -185), "paw": Vector2(98, -180), "gallop": Vector2(100, -165),
	"brake": Vector2(105, -170), "stomp": Vector2(70, -200), "breath": Vector2(95, -185), "hurt": Vector2(80, -170),
	"kick": Vector2(78, -160), "fall": Vector2(130, -125), "winded": Vector2(70, -132)}

## The drawn fire is always full: her mood is told by sparks, many when she is angry, few when she is calm.
func _sparks(c: CanvasItem, head: Vector2, size: float, wind: float, side: int) -> void:
	var n := clampi(int(2.0 + 5.0 * size), 0, 10)
	for i in n:
		var u := fmod(s.t * 0.021 + Kit.noise(i + 5), 1.0)
		var q := head + Vector2((Kit.noise(i) - 0.5) * 50 - side * wind * 150 * u, -20 - 100 * u * minf(size, 1.4))
		c.draw_circle(q, 3.4 * (1.0 - u) * minf(size + 0.3, 1.3), PALE if i % 2 == 0 else ORANGE)

## The kick: the hooves reach about 140 px behind her, a gust of dust and sparks carries the blow to the end of the danger.
func _gust(c: CanvasItem, b: Dictionary, side: int, wide: float) -> void:
	var k: float = b.t - 32.0
	if k < -1.0 or k > 18.0:
		return
	var back := -float(side)
	var hoof := Vector2(b.x + back * 138.0 * wide, b.y - 62.0)
	var a := Kit.span(k, -1, 5)
	c.draw_arc(hoof + Vector2(back * 6, 0), 26 + 30 * a, (0.0 if back > 0 else PI) - 0.9, (0.0 if back > 0 else PI) + 0.9, 12, Color(PALE, 0.9 * (1.0 - Kit.span(k, 2, 9))), 6)
	for i in 12:
		var u := (k - i * 0.5) / 12.0
		if u < 0.0 or u > 1.0:
			continue
		var end := Vector2(b.x + back * (200.0 + 16.0 * Kit.noise(i)), b.y - 10.0 - 34.0 * Kit.noise(i + 9))
		var q := hoof.lerp(end, Kit.ease_out(u))
		c.draw_circle(q, 6.0 + 16.0 * u, Color(0.97, 0.80, 0.66, 0.65 * (1.0 - u)))
		if i % 2 == 0:
			var d := (end - hoof).normalized()
			c.draw_line(q, q + d * 14.0, Color(PALE if i % 4 == 0 else ORANGE, 1.0 - u), 3.5)

## The ending after the smoke: the mule drawn by code, with a real head, as before.
func _coded_body(c: CanvasItem, b: Dictionary, at: Vector2, p: Dictionary, face: float, push: float, fire: float, hurt: float) -> void:
	var t: float = b.t
	var white: bool = b.flash > 4
	var coat := Color.WHITE if white else COAT
	var far := Color.WHITE if white else FAR
	c.draw_set_transform(at + Vector2(push, 0), 0.0, Vector2(face, 1.0))
	var hips := Vector2(-52.0 + p.shift, -117.0 - p.up)
	var turn: float = -p.tilt
	var chest := hips + Vector2(98, -2).rotated(turn)
	var belly := hips + Vector2(50, 9).rotated(turn)
	var top := hips + Vector2(104, -18).rotated(turn)
	var neck_turn: float = -0.92 + p.neck + turn * 0.55
	var nd := Vector2.from_angle(neck_turn)
	var throat := top + nd * 58.0
	_tail(c, hips + Vector2(-25, -14).rotated(turn), p, white)
	_hind(c, hips + Vector2(4, 8), p.a, far, 0.0)
	_front(c, chest + Vector2(4, 12).rotated(turn), p.c, far)
	var breathe := 2.0 * sin(s.t * 0.08)
	_mass(c, [[hips, belly, 30, 28 + breathe], [belly, chest, 28 + breathe, 30], [chest, top, 28, 23], [top, throat, 23, 14]], coat.darkened(0.3) if not white else coat)
	if not white:                       # second tone: lit from above, dark under the belly
		var up := Vector2(1, -7)
		_mass(c, [[hips + up, belly + up, 22, 20 + breathe], [belly + up, chest + up, 20 + breathe, 22], [chest + up, top + up, 21, 16], [top + up * 0.6, throat + up * 0.3, 17, 11]], coat, 0.0)
		var back := (Vector2(0, -20)).rotated(turn)
		c.draw_line(hips + back + Vector2(-8, 0), belly + back * 1.25, SHEEN, 6)
		c.draw_line(belly + back * 1.25, chest + back + Vector2(-8, 0), SHEEN, 6)
		c.draw_line(top.lerp(throat, 0.25) + nd.orthogonal() * -9, throat + nd.orthogonal() * -8, SHEEN.lerp(ORANGE, clampf(fire * 0.6, 0.0, 1.0)), 5)
	_hind(c, hips + Vector2(-4, 6), p.b, coat, 0.0)
	_front(c, chest + Vector2(-6, 12).rotated(turn), p.d, coat)
	_real_head(c, throat, neck_turn, t, white)
	c.draw_set_transform(Vector2.ZERO)

## The side where there is more street: she shows her new head there, and leaves by the other.
func _street(b: Dictionary) -> float:
	return 1.0 if b.x < 480.0 else -1.0

func _tail(c: CanvasItem, root: Vector2, p: Dictionary, white: bool) -> void:
	var w: float = p.wind
	for i in 5:
		var d := Vector2(-0.55 - w * 0.9, 0.9 - w * 0.75 - i * 0.08).normalized()
		var at := root
		for j in 6:
			var k := j / 6.0
			var q := at + d.rotated(sin(s.t * 0.16 - j * 0.8 + i * 0.5) * (0.12 + 0.12 * k)) * (17.0 - i)
			c.draw_line(at, q, Kit.INK, 13.0 - 9.0 * k)
			at = q
		at = root
		for j in 6:
			var k := j / 6.0
			var q := at + d.rotated(sin(s.t * 0.16 - j * 0.8 + i * 0.5) * (0.12 + 0.12 * k)) * (17.0 - i)
			c.draw_line(at, q, Color.WHITE if white else FAR.lerp(RED, k * k * minf(s.fire, 1.0)), 8.0 - 6.0 * k)
			at = q

## Iron straps around a head that is not there.
func _bridle(c: CanvasItem, n: Vector2, nd: Vector2, glow: float) -> void:
	var side := nd.orthogonal()
	var nose := n + nd * 50.0 + side * -3.0
	var poll := n + nd * 12.0 - side * 14.0
	var jaw := n + nd * 14.0 + side * 15.0
	var iron := IRON.lerp(Color("ffd25e"), glow * (0.55 + 0.45 * sin(s.t * 0.3)))
	var swing := sin(s.t * 0.13) * 6.0
	var straps := [[poll, nose - side * 13.0], [jaw, nose + side * 13.0], [poll, jaw]]
	for w in [11.0, 5.5]:
		var col := Kit.INK if w > 6.0 else iron
		for one in straps:
			c.draw_line(one[0], one[1], col, w)
		c.draw_arc(nose, 14, 0, TAU, 18, col, w)
		c.draw_arc(nose + side * 18.0 + Vector2(swing * 0.3, 6), 7, 0, TAU, 12, col, w * 0.7)
	for i in 4:                            # the broken rein
		var q := nose + side * 18.0 + Vector2(swing * (0.4 + i * 0.5), 18 + i * 11)
		c.draw_arc(q, 5, 0, TAU, 10, Kit.INK, 6)
		c.draw_arc(q, 5, 0, TAU, 10, iron, 2.5)

## The collar is drawn on her until AWAY; behind one breath of smoke it is found on the stones, and the mule has a head.
func _bridle_falls(c: CanvasItem, at: Vector2, face: float, t: float, mouth: Vector2) -> void:
	var stay := Vector2(s.boss.x + _street(s.boss) * 104.0, s.boss.y)
	if t >= AWAY:
		Kit.shadow(c, stay, 70, 0.0)
		c.draw_set_transform(stay + Vector2(0, -12), 0.9, Vector2(face, 0.65))
		_bridle(c, Vector2.ZERO, Vector2.from_angle(-0.4), 1.0 - Kit.span(t, 60, 120))
		c.draw_set_transform(Vector2.ZERO)
		Kit.burst(c, stay, t - AWAY, 34, ORANGE, 9)
	if t >= AWAY or mouth == Vector2.ZERO:    # where the drawn head lay when the smoke began
		mouth = at + Vector2(130.0 * face, -125.0)
	for i in 34:                           # one breath of smoke, thick enough to hide the change
		var age := t - 58.0 - Kit.noise(i) * 12.0
		if age < 0.0 or age > 74.0:
			continue
		var u := age / 74.0
		var a := TAU * Kit.noise(i + 70)
		var r := (18.0 + 30.0 * Kit.noise(i + 31)) * (0.6 + Kit.ease_out(u))
		var from := mouth.lerp(at + Vector2(10.0 * face, -80.0), Kit.noise(i + 3) * 0.9)
		var pos := from + Vector2(cos(a) * 80 * Kit.ease_out(u) + 20 * face, sin(a) * 44 * Kit.ease_out(u) - 90 * u)
		c.draw_circle(pos, r, Color(0.86, 0.80, 0.86, 0.85 * (1.0 - u * u)))

## What was under the curse: a calm mule.
func _real_head(c: CanvasItem, n: Vector2, angle: float, t: float, white: bool) -> void:
	var coat := Color.WHITE if white else COAT
	var nd := Vector2.from_angle(angle)
	var poll := n + nd * 15.0
	var look := Vector2(0.82, 0.57).rotated(0.4 * (angle + 0.9))
	var nose := poll + look * 52.0
	var side := look.orthogonal()
	var flick := 0.35 * Kit.swell(Kit.span(fmod(t, 40.0), 0, 12))
	for i in 2:
		var d := Vector2(-0.15 - 0.35 * i, -1).normalized().rotated(flick * (1.0 if i == 0 else -0.6))
		var root := poll + Vector2(-2 + 9 * (1 - i), -12)
		var w := d.orthogonal()
		Kit.shape(c, PackedVector2Array([root - w * 6, root + d * 24 - w * 10, root + d * 52, root + d * 24 + w * 9, root + w * 6]), coat if i == 0 else FAR, 3)
		if i == 0:
			c.draw_line(root + d * 8, root + d * 38, Color("8a6f80"), 6)
	_mass(c, [[n, poll, 16, 21], [poll, nose, 21, 13]], coat)
	Kit.disc(c, nose, 13, Color("8c8ea6"), 0)
	c.draw_circle(nose + look * 6 + side * 4, 2.6, Kit.INK)
	c.draw_line(nose - look * 2 - side * 9, nose + look * 8 - side * 7, Kit.INK, 2.5)
	var e := poll + look * 14 + side * 7
	var lid := maxf(1.0 - Kit.span(t, 74, 86), Kit.swell(Kit.span(fmod(t, 50.0), 30, 38)))
	c.draw_circle(e, 6.5, Color("fff1d6"))
	c.draw_circle(e + look * 1.5, 4.4, Kit.INK)
	c.draw_circle(e + Vector2(1, -2), 1.5, Color.WHITE)
	if lid > 0.3:
		c.draw_circle(e, 7, coat)
		c.draw_line(e - look * 6, e + look * 6, Kit.INK, 2.5)
	c.draw_line(poll + Vector2(-6, -18), poll + look * 10 + side * 17, FAR, 9)      # forelock

## Before the breath the air and the embers go into her neck.
func _blow_fire(c: CanvasItem, b: Dictionary, mouth: Vector2) -> void:
	var t: float = b.t
	if t < 40.0:
		for i in 14:                       # the air and the embers go in
			var u := fmod(t * 0.045 + Kit.noise(i), 1.0)
			var a := TAU * Kit.noise(i + 50)
			var from := mouth + Vector2(cos(a), sin(a)) * 110.0 * (1.0 - u)
			c.draw_line(from, from + (mouth - from) * 0.25, Color(ORANGE, u * Kit.span(t, 2, 12)), 4)
		c.draw_circle(mouth, 13.0 * Kit.span(t, 8, 40) + 2.0 * sin(t), PALE)
	# from tick 39 of the drawing the fire thrown along the lane is fx_breath, painted with the body

func _ring(c: CanvasItem, b: Dictionary) -> void:
	var age: float = b.t - 39.0
	if age < 0.0 or age > 26.0:
		return
	var u := age / 26.0
	var r := 40.0 + 135.0 * Kit.ease_out(u)
	var at := Vector2(b.x + b.dir * 50.0, b.y)
	for i in 30:
		var a := TAU * i / 30.0
		var foot := at + Vector2(cos(a) * r, sin(a) * r * 0.33)
		var tall := (16.0 + 22.0 * Kit.noise(i)) * (1.0 - u)
		c.draw_line(foot, foot + Vector2(cos(a) * 8, -tall), EDGE, 9.0 * (1.0 - u) + 1)
		c.draw_line(foot, foot + Vector2(cos(a) * 8, -tall), PALE if i % 3 == 0 else ORANGE, 5.0 * (1.0 - u) + 1)
	c.draw_set_transform(at, 0.0, Vector2(1.0, 0.33))
	c.draw_arc(Vector2.ZERO, r, 0, TAU, 40, Color(PALE, 0.8 * (1.0 - u)), 9)
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		var d := Vector2(cos(a), sin(a))
		c.draw_line(d * 20, d.rotated(0.12) * 74, Color(Kit.INK, 0.7 * (1.0 - u)), 5)      # cracks in the stone
	c.draw_set_transform(Vector2.ZERO)

## Dust and sparks where the hooves touch.
func _dust(c: CanvasItem, b: Dictionary, at: Vector2) -> void:
	var run := -1.0
	var d: float = b.dir
	if b.st == "intro" and s.t < 90:
		run = float(s.t)
	elif b.st in ["charge", "double"] and b.t >= table()[b.st].warn:
		run = b.t - table()[b.st].warn
	elif b.st == "brake":
		run = 30.0 + b.t
	if b.st == "charge" and b.t < 46 and b.t > 12:       # pawing
		var u := fmod(b.t - 6.0, 12.0) / 12.0
		for i in 5:
			var q := at + Vector2(d * (30.0 - 60.0 * u * Kit.noise(i)), -20.0 * u * Kit.noise(i + 4))
			c.draw_circle(q, 7.0 * u + 2, Color(0.96, 0.80, 0.66, 0.8 * (1.0 - u)))
			c.draw_line(q, q + Vector2(-d * 12, -8 * Kit.noise(i)), Color(PALE, 1.0 - u), 3)
	if run < 0.0:
		return
	var skid: bool = b.st == "brake" or b.st == "intro" and s.t > 62
	for i in 12:
		var age := fmod(run, 5.0) + i * 5.0
		if age > run or age > 40.0:
			continue
		var u := age / 40.0
		var n := int(run / 5.0) - i
		var x := at.x - d * (SPEED * age * (0.45 if skid else 1.0)) + d * (90.0 if skid else 10.0) * (1.0 if n % 2 == 0 else 0.4)
		var q := Vector2(x, at.y + (Kit.noise(n) - 0.5) * 16.0 - 26.0 * Kit.ease_out(u))
		c.draw_circle(q, 7.0 + 20.0 * Kit.ease_out(u), Color(0.97, 0.80, 0.66, 0.6 * (1.0 - u)))
		if age < 16.0:
			for j in 4:
				var a := Kit.noise(n * 7 + j) * 2.2 - (0.3 if d > 0 else 1.1) + PI
				var far := age * (3.0 + 3.0 * Kit.noise(n + j))
				var p := Vector2(x, at.y) + Vector2(cos(a), -absf(sin(a))) * far
				c.draw_line(p, p + Vector2(cos(a), -absf(sin(a))) * 12.0, Color(PALE if j % 2 == 0 else ORANGE, 1.0 - age / 16.0), 3.5)
