extends "res://kit/boss.gd"
## IARA, on the beach of Fortaleza. STORYBOARD
## 0.0-2.5 s  A still pool spreads on the sand. Bubbles, hair on the surface, then she shoots up, lands to the waist and flicks her tail.
## Fight      She drifts in her pool. Every attack shows in her body first:
##   tail     the fish tail stands high behind her, then slaps down beside the pool (jump it, or step away)
##   needles  one hand up, three blades of water grow over it, then fly in a fan (guard, or step between)
##   wave     she scoops with both arms and the water stands up at one end of the street (another lane, or jump)
##   song     she rises out to the waist, head back, arms open; rings roll over the sand and pull you in (jump the rings)
##   whirl    she stirs a finger; a spiral opens under each hero (walk out)
##   tide     phase 3: both arms high, two waves in different lanes, one from each end
## Weakness   Hit her WHILE SHE SINGS: the song cracks, the pool splashes away and she sits stranded, taking double.
## Defeat     The pool dries, she turns to foam that floats off, and one shell is left, which shines.
## Drawings   Her body, the running wave and the needles are the shared drawings of art/bosses/iara (Kit.Art.boss, see _art).
##            She stands IN her pool: the pool first, then her, then the front half of the water over her tail (_lip).
##            By code: the pool, the lip, the song rings and the golden beat, the whirlpool, drops, stars, foam and the shell.
const WATER := Color("1fa7b8")
const DEEP := Color("0d5f86")
const FOAM := Color("e9fbf4")
const FIN := Color("ff8f6b")
const GOLD := Color("ffd25e")

func info() -> Dictionary:
	return {"kind": "boss", "title": "Iara", "city": "fortaleza", "seconds": 99, "intro": 150, "outro": 200}

func start() -> void:
	s.boss = {"x": 700.0, "y": 420.0, "half": 46.0, "tall": 170.0, "hp": 520 if s.players == 1 else 1100, "z": 0.0}
	s.rest = 46
	s.turn = 0
	s.since = 0
	s.to_x = 700.0
	s.to_y = 420.0
	s.hit_at = -100

func moves() -> Dictionary:
	return {
		"tail": {"warn": 34, "live": 8, "wide": 250, "deep": 76, "damage": 20, "guard": false, "jump": true},
		"needles": {"warn": 34, "live": 70, "wide": 54, "deep": 28, "damage": 14, "guard": true, "jump": false},
		"wave": {"warn": 46, "live": 112, "wide": 84, "deep": 46, "damage": 22, "guard": false, "jump": true},
		"song": {"warn": 54, "live": 80, "wide": 56, "deep": 130, "damage": 18, "guard": true, "jump": true},
		"whirl": {"warn": 46, "live": 30, "wide": 170, "deep": 68, "damage": 18, "guard": false, "jump": false},
	}

func poses() -> Array:
	return [["intro", "bubbles and hair on a still pool, she shoots up and flicks her tail, 150 ticks"], ["idle", "waist deep, hair floating, tail tip curling behind, loop"],
		["dive", "arches over and goes under head first, tail last, 24 ticks"], ["rise", "bursts up, water falls from her, hair arrives late, 24 ticks"],
		["tail", "tail stands high for 34 ticks, slaps flat, recoils"], ["needles", "one hand up, three blades grow, arm snaps forward"],
		["wave", "both arms scoop low then throw forward"], ["song", "rises to the waist, head back, arms open, mouth open, sways"],
		["whirl", "leans out and stirs the air with one finger"], ["tide", "both arms high, then down hard"],
		["stranded", "sits on the wet sand, tail flopping, dazed, 150 ticks"], ["hurt", "leans away for 7 ticks"], ["phase", "hair flares, she shouts"],
		["defeat", "pool shrinks, she breaks into foam from the tail up, a shell remains"]]

# ---------------------------------------------------------------- behaviour

func boss_tick() -> void:
	var b: Dictionary = s.boss
	var h := nearest_hero()
	match b.st:
		"idle":
			b.dir = 1 if h.x > b.x else -1
			b.x = move_toward(b.x, clampf(h.x - b.dir * 130.0, 110.0, 850.0), 0.9)
			b.y = move_toward(b.y, h.y, 0.8)
			if b.t >= s.rest:
				_choose(h)
		"tail":
			if b.t == 34:
				play("slap")
			if b.t >= 74:
				_rest()
		"needles":
			if b.t == 34:
				play("needle")
			if b.t >= 70:
				_rest()
		"wave", "tide":
			if b.t == 46:
				play("wave")
			if b.t >= 96:
				_rest()
		"whirl":
			if b.t == 46:
				play("splash")
			if b.t >= 92:
				_rest()
		"song":
			if b.t == 1 or b.t == 40 or b.t == 80:
				play("song")
			if b.t == 76:
				strike("song", b.x + b.dir * 70.0, b.y, b.dir * 6.5)
			if b.t > 24:
				for one in s.heroes:
					if one.st != "down" and one.st != "hurt":
						one.x = move_toward(one.x, b.x, 0.8)
			if b.t >= 170:
				_rest()
		"stranded":
			if b.t >= 150:
				_dive()
		"dive":
			if b.t == 16:
				play("splash")
			if b.t >= 30:
				b.x = s.to_x
				b.y = s.to_y
				go("rise")
		"rise":
			if b.t == 4:
				play("splash")
			if b.t >= 26:
				b.dir = 1 if h.x > b.x else -1
				_rest()
		"phase":
			if b.t >= 66:
				_rest()

func _rest() -> void:
	go("idle")
	s.rest = [44, 34, 24][s.phase - 1]

func _dive() -> void:
	var h := nearest_hero()
	s.to_x = float(rand_int(590, 830)) if h.x < 480.0 else float(rand_int(130, 370))
	s.to_y = float(rand_int(382, 462))
	s.since = 0
	go("dive")

func _choose(h: Dictionary) -> void:
	var b: Dictionary = s.boss
	s.turn += 1
	s.since += 1
	if s.since > 3:
		_dive()
		return
	var list := ["tail", "needles", "song", "wave"]
	if s.phase == 2:
		list = ["whirl", "song", "needles", "wave", "tail"]
	if s.phase == 3:
		list = ["tide", "needles", "song", "whirl", "tail"]
	var pick: String = list[(s.turn + rand_int(0, 1)) % list.size()]
	if pick == "tail" and absf(h.x - b.x) > 200.0:
		pick = "needles"
	go(pick)
	b.dir = 1 if h.x > b.x else -1
	match pick:
		"tail":
			strike("tail", b.x + b.dir * 90.0, b.y)
		"needles":
			for i in [-1, 0, 1]:
				strike("needles", b.x + b.dir * 66.0, b.y + i * 26.0, b.dir * 9.0, i * 1.1)
		"wave":
			var from_left: bool = h.x > 480.0
			strike("wave", 44.0 if from_left else 916.0, h.y, 8.6 if from_left else -8.6)
		"tide":
			var far: float = 382.0 if h.y > 420.0 else 462.0
			strike("wave", 44.0, h.y, 8.2)
			strike("wave", 916.0, far, -8.2)
		"song":
			strike("song", b.x + b.dir * 70.0, b.y, b.dir * 6.5)
		"whirl":
			for one in s.heroes:
				if one.st != "down":
					strike("whirl", one.x, one.y)

func boss_hurt(_kind: String, damage: int, _hero: Dictionary) -> int:
	var b: Dictionary = s.boss
	if b.st in ["dive", "rise", "phase"]:
		return 0
	s.hit_at = s.t
	if b.st == "song":
		s.strikes = s.strikes.filter(func(k): return k.name != "song")
		go("stranded")
		play("crack")
		return damage * 2
	return damage * 2 if b.st == "stranded" else damage

func phase_changed(_phase: int) -> void:
	s.strikes.clear()
	go("phase")
	play("roar")

func bot_goal(_p: int) -> Dictionary:
	return {"x": s.boss.x, "y": s.boss.y, "attack": not s.boss.st in ["dive", "rise", "phase"]}

func make_sounds() -> Dictionary:
	return {
		"splash": Synth.mix([Synth.hiss(0.45, 0.45, 0.6), Synth.tone(300, 80, 0.25, 0.3)]),
		"slap": Synth.mix([Synth.tone(130, 45, 0.3, 0.7), Synth.hiss(0.25, 0.6, 0.4)]),
		"needle": Synth.mix([Synth.tone(1400, 500, 0.18, 0.25), Synth.hiss(0.15, 0.3, 0.2)]),
		"wave": Synth.hiss(0.9, 0.4, 0.9),
		"song": Synth.after(Synth.tone(523, 530, 0.3, 0.25, "sine", 0.06), Synth.after(Synth.tone(659, 665, 0.3, 0.25, "sine", 0.06), Synth.tone(587, 575, 0.45, 0.22, "sine", 0.08), 0.24), 0.24),
		"crack": Synth.mix([Synth.tone(900, 120, 0.35, 0.4, "saw"), Synth.hiss(0.4, 0.5, 0.5)]),
		"roar": Synth.mix([Synth.tone(500, 900, 0.7, 0.3, "saw", 0.1), Synth.hiss(0.8, 0.35, 0.8)]),
	}

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	draw_warnings(c)
	var b: Dictionary = s.boss
	_pool(c, b)
	var order := []
	for h in s.heroes:
		order.append([h.y, 0, h])
	order.append([b.y, 1, b])
	for k in s.strikes:
		order.append([k.y + 1.0, 2, k])
	order.sort_custom(func(p, q): return p[0] < q[0])
	for one in order:
		if one[1] == 0:
			Hero.draw(c, one[2], s.t)
		elif one[1] == 1:
			_iara(c, b)
		else:
			_strike(c, one[2])
	var age: int = s.t - s.hit_at
	var spot := Vector2(b.x, b.y - 70.0) if b.st == "stranded" and b.t >= 30 else Vector2(b.x + b.dir * 26.0, b.y - 120.0)   # on her body, also lying
	Kit.burst(c, spot, age, 40.0, GOLD if b.st == "stranded" else FOAM, s.hit_at)

func _oval(at: Vector2, rx: float, ry: float, wob := 0.0) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 36:
		var a := TAU * i / 36.0
		var r := 1.0 + wob * sin(a * 5.0 + s.t * 0.09) + wob * 0.6 * sin(a * 3.0 - s.t * 0.13)
		p.append(at + Vector2(cos(a) * rx * r, sin(a) * ry * r))
	return p

func _pool_size(b: Dictionary) -> float:
	var t: float = b.t
	if b.st == "intro":
		return Kit.overshoot(Kit.span(s.t, 4, 56))
	if b.st == "defeat":
		return 1.0 - Kit.ease_io(Kit.span(t, 20, 130))
	if b.st == "stranded":
		return 1.0 + 0.35 * Kit.ease_out(Kit.span(t, 0, 14)) - 0.55 * Kit.ease_io(Kit.span(t, 14, 60))
	return 1.0

func _pool(c: CanvasItem, b: Dictionary) -> void:
	var k := _pool_size(b)
	if k <= 0.03:
		return
	var at := Vector2(b.x, b.y)
	c.draw_colored_polygon(_oval(at + Vector2(0, 7), 112 * k, 33 * k, 0.04), Color(0.45, 0.28, 0.2, 0.55))   # wet sand
	Kit.shape(c, _oval(at, 100 * k, 27 * k, 0.035), DEEP, 3)
	c.draw_colored_polygon(_oval(at + Vector2(0, -3), 86 * k, 20 * k, 0.04), WATER)
	for i in 3:
		var u := fmod(s.t * 0.012 + i / 3.0, 1.0)
		var ring := _oval(at + Vector2(0, -3), (24 + 66 * u) * k, (6 + 15 * u) * k, 0.02)
		ring.append(ring[0])
		c.draw_polyline(ring, Color(FOAM, 0.6 * (1.0 - u)), 2)
	for i in 14:
		var a := TAU * i / 14.0 + sin(s.t * 0.02 + i) * 0.1
		c.draw_circle(at + Vector2(cos(a) * 98 * k, sin(a) * 26 * k), (2.5 + 3.0 * Kit.noise(i)) * k, FOAM)

func _drops(c: CanvasItem, at: Vector2, age: float, size: float, n: int) -> void:
	if age < 0.0 or age > 34.0:
		return
	for i in n:
		var vx := (Kit.noise(i + 3) - 0.5) * size * 0.16
		var vy := -(0.35 + Kit.noise(i + 61)) * size * 0.11
		var p := at + Vector2(vx * age, vy * age + 0.26 * age * age)
		if p.y < at.y + 8.0:
			var r := (6.0 - 4.0 * age / 34.0) * (0.6 + Kit.noise(i))
			Kit.disc(c, p, r, FOAM if i % 3 == 0 else WATER.lightened(0.2), 1.5)

## How deep the drawing stands in the pool: the foam in front covers her down from here.
const SINK := 8.0
## Size of the drawn wave (art/bosses/iara/fx_wave), and the height of the flying needles: only for the picture.
const WAVE := 0.72
const NEEDLE_UP := 70.0

func _iara(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	if b.st == "defeat" and t > 130:
		_foam_and_shell(c, b)
		return
	var art := _art(b)
	var wet := _in_water(b)
	if art[0] != "":
		var recoil: float = maxf(b.flash - 2, 0.0) * 3.0
		var at := Vector2(b.x + b.dir * (_onto_box(b) - recoil), b.y + SINK * wet)
		var tint := Color(3, 3, 3) if b.flash > 4 else Color.WHITE
		if b.st == "defeat":
			tint.a = 1.0 - Kit.span(t, 100, 130)
		Kit.Art.boss(c, "iara", art[0], art[1], at, 1 if b.dir > 0 else -1, tint)
	if wet > 0.0 and _pool_size(b) > 0.5:
		_lip(c, b, wet)
	if b.st == "defeat":                  # the foam rises over her lying body, in front of it
		_foam_and_shell(c, b)
	match b.st:
		"intro":
			for i in 9:
				var u := fmod(s.t * 0.03 + Kit.noise(i), 1.0)
				if s.t > 20 and s.t < 66:
					Kit.disc(c, Vector2(b.x + (Kit.noise(i + 9) - 0.5) * 130, b.y - u * 40), 3 + 4 * Kit.noise(i), FOAM, 1.5)
			_drops(c, Vector2(b.x, b.y), s.t - 62, 90, 26)
		"dive":
			_drops(c, Vector2(b.x, b.y), t - 14, 80, 22)
		"rise":
			_drops(c, Vector2(b.x, b.y), t - 2, 80, 22)
		"stranded":
			_drops(c, Vector2(b.x, b.y), t, 100, 28)
			if t >= 35:                     # stars over her head once she is down: hit her now
				var head := _stranded_head(int(t) - 15)
				head = Vector2(b.x + b.dir * (_onto_box(b) - head.x), b.y + head.y - 34.0)
				for i in 4:
					var a: float = t * 0.12 + i * TAU / 4
					Kit.disc(c, head + Vector2(cos(a) * 40, sin(a) * 11), 6, GOLD, 2)
		"tail":
			_drops(c, Vector2(b.x + b.dir * 140, b.y), t - 35, 110, 34)
			var age := t - 35.0
			if age >= 0.0 and age < 22.0:
				for i in 9:
					var x: float = b.x + b.dir * 110.0 + (i - 4) * (18.0 + age * 2.2)
					c.draw_circle(Vector2(x, b.y - 6 - age * Kit.noise(i)), 13.0 * (1.0 - age / 22.0) + 3, Color(0.95, 0.82, 0.6, 1.0 - age / 22.0))
		"needles":
			if t < 34:                      # three needles grow over the raised spear, pointing at the heroes
				var g := Kit.ease_out(Kit.span(t, 4, 26))
				var tip: Vector2 = _spear_tip(art[1])
				for i in [-1, 0, 1]:
					var p := Vector2(b.x + b.dir * (tip.x + i * 4.0), b.y + SINK + tip.y - 18.0 + absf(i) * 14.0)
					_needle(c, p, Vector2(b.dir, -0.9 + i * 0.45).normalized(), g * 0.8)
		"song":
			if t > 24 and t < 150:
				var beat := fmod(t, 24.0) / 24.0
				var heart := Vector2(b.x + b.dir * HEART.x, b.y + SINK + HEART.y)
				c.draw_arc(heart, 16 + 40 * beat, 0, TAU, 32, Color(Kit.INK, 0.8 * (1.0 - beat)), 10)
				c.draw_arc(heart, 16 + 40 * beat, 0, TAU, 32, Color(GOLD, 1.0 - beat), 6)
				for i in 6:
					var d := Vector2.from_angle(i * TAU / 6 + t * 0.04)
					c.draw_line(heart + d * 51, heart + d * 67, Color(Kit.INK, 0.8), 8)
					c.draw_line(heart + d * 52, heart + d * 66, Color(GOLD, 0.9), 4)
			for i in 7:
				var u := fmod(t * 0.014 + i / 7.0, 1.0)
				if t > 54 and t < 160:      # the notes leave the open mouth
					var p := Vector2(b.x + b.dir * (40 + u * 150), b.y - 200 - sin(u * 7 + i) * 24 - u * 40)
					var col := Color(GOLD if i % 2 == 0 else FIN, 1.0 - u)
					c.draw_circle(p, 7, col)
					c.draw_line(p + Vector2(6, 0), p + Vector2(6, -24), col, 4)
					c.draw_line(p + Vector2(6, -24), p + Vector2(16, -18), col, 4)

## The drawings of the fall and of the lying body lie far behind their point, but the box that takes the blows is on it.
## So the picture alone comes forward while she falls, until her face and chest are on the box. The rules never read this.
func _onto_box(b: Dictionary) -> float:
	return LYING * Kit.ease_io(Kit.span(b.t, 14, 35)) if b.st == "stranded" else 0.0

## Her face in the stranded drawing, as far behind the point under her as it is, and up (measured on the frames).
func _stranded_head(tick: int) -> Vector2:
	if tick < 44 or (tick >= 84 and tick < 94):
		return Vector2(148, -76)            # lying back
	return Vector2(93, -122)                # sitting up on her hands
## How far forward the lying drawing goes: her face is then 38 px behind the middle of the box lying, 17 in front sitting.
const LYING := 110.0
## The hand on her chest in the song drawing, looking right, from the point under her.
const HEART := Vector2(52, -150)

## 1 while she is in her pool, 0 out of it. Only the picture reads this.
func _in_water(b: Dictionary) -> float:
	match b.st:
		"stranded":
			return 1.0 - Kit.span(b.t, 10, 22)
		"defeat":
			return 1.0 - Kit.span(b.t, 10, 22)
	return 1.0

## The front half of the pool, over her: she stands in the water, not on it. It also hides the cut of dive and rise.
func _lip(c: CanvasItem, b: Dictionary, wet: float) -> void:
	var k := _pool_size(b)
	var p := PackedVector2Array()
	var top := PackedVector2Array()
	for i in 15:                                        # the wavy surface, from the back to the front of the pool
		var x := -1.0 + 2.0 * i / 14.0
		top.append(Vector2(b.x + x * 98.0 * k, b.y - 10.0 * wet - 3.0 + sin(s.t * 0.12 + i * 1.3) * 2.5))
	p.append_array(top)
	for i in range(1, 18):                              # and back along the near edge of the pool
		var a := PI * i / 18.0
		p.append(Vector2(b.x + cos(a) * 99.0 * k, b.y + sin(a) * 29.0 * k))
	c.draw_colored_polygon(p, Color(WATER, 0.93))
	c.draw_polyline(top, FOAM, 4)
	for i in 7:
		var x := (Kit.noise(i + 40) - 0.5) * 170.0 * k
		c.draw_circle(Vector2(b.x + x, b.y - 10.0 * wet - 2.0 + sin(s.t * 0.1 + i) * 2.0), 3.0 + 3.0 * Kit.noise(i + 50), FOAM)

## Up to the end of the warning the drawing runs faster or slower, so that its blow lands on the first dangerous tick.
func _beat(t: int, hit: int, warn: int) -> int:
	return hit * t / warn if t < warn else hit + t - warn

## The same, and after the blow the rest of the drawing fills the ticks left until the state ends.
func _beat_to(t: int, hit: int, warn: int, end: int, total: int) -> int:
	return _beat(t, hit, warn) if t < warn else hit + (t - warn) * (total - hit) / (end - warn)

## Which move of art/bosses/iara, and how far into it. The rules never read this.
func _art(b: Dictionary) -> Array:
	var t: int = b.t
	match b.st:
		"intro":
			if s.t < 62:
				return ["", 0]
			if s.t < 87:
				return ["rise", s.t - 62]
		"idle":
			if _gliding(b):
				return ["glide", s.t]
		"tail":
			return ["tail", _beat(t, 46, 34)]
		"wave", "tide":
			return ["wave", _beat(t, 42, 46)]
		"needles":
			return ["wave", _beat_to(t, 42, 34, 70, 93)]
		"song":
			return ["song", t + 1]
		"whirl":
			return ["whirl", _beat_to(t, 52, 46, 92, 121)]
		"stranded":
			return ["fall", t] if t < 35 else ["stranded", t - 15]
		"dive":
			return ["dive", t * 38 / 30]
		"rise":
			return ["rise", t]
		"phase":
			if t < 39:
				return ["hurt", t]
		"defeat":
			return ["fall", t]
	return ["idle", s.t]

## She glides while her pool travels after the hero: the same sum as boss_tick, only read.
func _gliding(b: Dictionary) -> bool:
	if s.over != "" or s.t < intro_ticks():
		return false
	var h := nearest_hero()
	var to := clampf(h.x - b.dir * 130.0, 110.0, 850.0)
	return absf(b.x - to) > 8.0 or absf(b.y - h.y) > 8.0

## The tip of the raised spear in the wave drawing, looking right, from the point under her (measured on the frames).
func _spear_tip(tick: int) -> Vector2:
	if tick < 18:
		return Vector2(126, -240)
	if tick < 26:
		return Vector2(109, -247)
	if tick < 38:
		return Vector2(102, -242)
	return Vector2(135, -153)

## One drawn needle of water, its middle on at, turned to way.
func _needle(c: CanvasItem, at: Vector2, way: Vector2, size: float) -> void:
	if size <= 0.05:
		return
	c.draw_set_transform(at, way.angle(), Vector2(size, size))
	Kit.Art.boss(c, "iara", "fx_needle", 0, Vector2.ZERO)
	c.draw_set_transform(Vector2.ZERO)

func _foam_and_shell(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var mid: float = b.x - b.dir * 70.0       # the middle of her body as the drawn fall leaves it, lying back
	for i in 60:
		var from := 40.0 + Kit.noise(i + 5) * 90.0
		var u := Kit.span(t, from, from + 60.0)
		if u > 0.0 and u < 1.0:
			var p := Vector2(mid + (Kit.noise(i) - 0.5) * 240 + sin(t * 0.05 + i) * 10, b.y - 8 - Kit.noise(i + 70) * 70 * (1.0 - Kit.span(t, 40, 130)) - u * 110)
			var r := (6 + 10 * Kit.noise(i + 2)) * (1.0 - u * 0.6)
			c.draw_circle(p, r + 2.0, Color(DEEP, 0.8 * (1.0 - u)))
			c.draw_circle(p, r, Color(FOAM, 1.0 - u * u))
	var k := Kit.overshoot(Kit.span(t, 126, 146))
	if k > 0.2:
		var at := Vector2(mid, b.y - 4 - Kit.swell(Kit.span(t, 146, 162)) * 26)
		k *= 1.5
		Kit.shadow(c, Vector2(mid, b.y), 90, b.y - at.y)
		var p := PackedVector2Array([at + Vector2(-8, 4) * k])
		for i in 9:
			var a := PI + PI * i / 8.0
			p.append(at + Vector2(cos(a) * 30, sin(a) * (30 + (i % 2) * 4)) * k)
		p.append(at + Vector2(8, 4) * k)
		Kit.shape(c, p, FIN.lightened(0.25), 3)
		for i in range(1, 8):
			c.draw_line(at + Vector2(0, 2), at + (p[i + 1] - at) * 0.85, FIN.darkened(0.15), 2)
		var glint := Kit.swell(Kit.span(fmod(t, 40.0), 0, 20))
		for d in [Vector2(1, 0), Vector2(0, 1)]:
			c.draw_line(at + Vector2(12, -22) - d * 14 * glint, at + Vector2(12, -22) + d * 14 * glint, Color.WHITE, 3)

func _strike(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table()[k.name]
	var live: bool = k.t > m.warn
	var u: float = 1.0 if live else float(k.t) / m.warn
	var at := Vector2(k.x, k.y)
	var way := 1.0 if k.vx >= 0 else -1.0
	match k.name:
		"needles":
			if live:                        # the drawn needle, turned to where it flies, at the height of the thrust spear
				Kit.shadow(c, at, 40, NEEDLE_UP)
				_needle(c, at - Vector2(0, NEEDLE_UP), Vector2(k.vx, k.vy), 1.2)
				for i in 3:
					c.draw_circle(at - Vector2(way * (50 + i * 16), NEEDLE_UP), 4.0 - i, Color(FOAM, 0.8 - i * 0.2))
		"wave", "song":
			var song: bool = k.name == "song"
			if not live and song:
				return
			if song:
				for i in 3:
					var p := PackedVector2Array()
					for j in 13:
						var a := -PI * 0.5 + PI * j / 12.0
						p.append(at + Vector2(way * (cos(a) * 30 - i * 22), sin(a) * 66 - 12 - sin(a * 6 + s.t * 0.3) * 3))
					c.draw_polyline(p, Color(Kit.INK, 0.8 - i * 0.22), 9 - i * 2)
					c.draw_polyline(p, Color(GOLD if i != 1 else FIN, 1.0 - i * 0.25), 5 - i)
			else:                           # the drawn wave, its crest curling to where it runs
				var sy: float = WAVE * (1.0 if live else Kit.ease_in(u))
				if sy > 0.08:
					var sx: float = WAVE * (1.0 if live else 0.55 + 0.45 * u)
					c.draw_set_transform(at, 0.0, Vector2(sx, sy))
					Kit.Art.boss(c, "iara", "fx_wave", int(k.t), Vector2.ZERO, 1 if way > 0.0 else -1)
					c.draw_set_transform(Vector2.ZERO)
				if live:
					for i in 6:                 # foam left behind on the sand
						var q := at + Vector2(-way * (70 + i * 18 + 6 * sin(s.t * 0.3 + i)), 6 - 4 * Kit.noise(i))
						c.draw_circle(q, 7.0 - i, Color(FOAM, 0.85 - i * 0.12))
		"whirl":
			var r := Kit.ease_out(u)
			for arm in 4:
				var p := PackedVector2Array()
				for j in 14:
					var x := j / 13.0
					var a: float = arm * TAU / 4 + x * 3.6 + k.t * 0.2
					p.append(at + Vector2(cos(a) * 82 * x, sin(a) * 32 * x) * r)
				c.draw_polyline(p, DEEP, 9)
				c.draw_polyline(p, FOAM if live else WATER, 4)
			if live:
				var h := Kit.swell(Kit.span(k.t - m.warn, 0, m.live))
				for i in 3:
					var p := PackedVector2Array()
					for j in 22:
						var a: float = j * 0.42 + i * 2.1 + k.t * 0.34
						p.append(at + Vector2(cos(a) * (20 + j * 2.4), sin(a) * (7 + j * 0.6) - j * 5.6 * h))
					c.draw_polyline(p, Kit.INK, 9)
					c.draw_polyline(p, FOAM if i == 0 else WATER, 5)
