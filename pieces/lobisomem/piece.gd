extends "res://kit/boss.gd"
## LOBISOMEM, on the lagoon front of Porto Alegre, at night. STORYBOARD
## 0.0-2.3 s  Night. A cloud sits on the full moon. A thin, tired man in a striped poncho stands on the street and looks up.
##            The cloud slides off, the moonlight sweeps across the stones from the right and reaches his feet: his hands
##            drop to the floor first, then the back bends, the legs fold, the face grows long, the ears and the tail come
##            last. The poncho rips off and flies. He sits and howls at the moon, rings on the stones.
## The rule   Big clouds come in from the right over the chimney, slide across the moon, and their shadow sweeps over the
##            street in the same direction. Where the shadow reaches HIM, he shrinks back to a man (tail and face first,
##            hands last): he cannot attack, he hugs himself and goes to fetch his poncho, and every blow counts double.
##            When the light comes back he clutches his head and grows again, ripping the poncho off once more.
##            Before a shadow reaches him the wolf looks up at the moon and will not start an attack.
## Fight      As a wolf he trots on four legs and keeps at pouncing distance. Every attack shows in the body first:
##   pounce   crouches flat, hind end wiggles, then a long leap; his shadow on the floor marks the landing (step away)
##   run      forequarters low, claws scrape the stones, back arched high; then he gallops the whole lane (leave the lane)
##   bite     rears half up, head pulled back, jaws open; snaps forward and shakes his head (guard, or step back)
##   dig      turns his back, butt up, front paws dig fast; the hind legs kick earth and cobbles behind (guard, change lane)
##   howl     phase 2: sits, chest swells, muzzle up; the howl rolls rings over the floor (guard, or jump the rings)
##   twin     phase 3, the red moon: the pounce lands and bounces at once into a second, low, quick leap (step away again)
## Pace       phase 1: slow clouds, long nights, one attack and a rest. Phase 2: more clouds, he circles the heroes and chains a
##            howl after the change. Phase 3: the moon turns red, the clouds race, he barely rests and pounces twice.
## Hits       3 ticks of freeze, white, he leans away; as a man he yelps and the burst is gold.
## Defeat     The sky goes pale and the sun comes up over the lagoon. The fur falls off him in tufts, joint by joint he is a
##            man again. The morning wind brings his poncho, he wraps himself in it, sips a chimarrao, bows to the heroes and
##            walks home with small polite steps.
const MOON := Vector2(300, 96)
const MOON_R := 40.0
const SOFT := 46.0          # px of the soft edge of a cloud shadow on the floor
const DARK_FORM := 0.2      # the form of the man in the dark: little pointed ears and a stub of tail are left
const FUR := Color("463b4f")
const FUR_DARK := Color("2a2232")
const FUR_LIGHT := Color("8a80a0")
const BELLY := Color("857580")
const RIM := Color("cddcff")
const SKIN := Color("dcb596")
const HAIR := Color("3d2b28")
const PANTS := Color("4b4763")
const EYE := Color("ffd84a")
const RED_MOON := Color("ff6a45")
const PALE_MOON := Color("f6f1d6")
const STRIPE_A := Color("9a2d2a")
const STRIPE_B := Color("ecdcb4")
const STRIPE_C := Color("4b2b22")
const EARTH := Color("6b4a35")
const STONE := Color("8c8794")
## per phase: speed of the clouds, width, ticks between two, how far the shadow sweeps, ticks to shrink and to grow
const SKY := [
	{"v": 2.0, "w": 330.0, "gap": 600, "k": 10.0, "shrink": 40, "grow": 46, "rest": 56, "trot": 2.3},
	{"v": 2.6, "w": 300.0, "gap": 440, "k": 10.0, "shrink": 32, "grow": 38, "rest": 40, "trot": 2.9},
	{"v": 3.3, "w": 280.0, "gap": 320, "k": 10.0, "shrink": 26, "grow": 32, "rest": 22, "trot": 3.3},
]

func info() -> Dictionary:
	return {"kind": "boss", "title": "Lobisomem", "city": "porto_alegre", "seconds": 99, "intro": 136, "outro": 900}

func start() -> void:
	s.boss = {"x": 800.0, "y": 410.0, "half": 32.0, "tall": 172.0, "hp": 390 if s.players == 1 else 830, "z": 0.0, "dir": -1}
	s.rest = 40
	s.turn = 0
	s.gait = 0.0
	s.pace = 0.0
	s.face = -1.0
	s.form = 0.0
	s.clouds = [{"x": MOON.x - 45.0, "w": 330.0, "v": 2.0, "k": 10.0, "n": 0}]
	s.cloud_n = 1
	s.next_cloud = 300
	s.wearing = true
	s.cloth = Vector2(560, 440)
	s.cloth_from = Vector2(700, 300)
	s.cloth_t = -1000
	s.hit_at = -100
	s.hit_y = 100.0
	s.fx = []
	s.red = 0.0
	s.combo = ""
	s.from = Vector2(700, 410)
	s.to = Vector2(700, 410)
	s.shrink_n = 40
	s.grow_n = 46
	s.end_form = 1.0
	s.ep = "change"
	s.ep_t = 0

func moves() -> Dictionary:
	return {
		"pounce": {"warn": 40, "live": 8, "wide": 150, "deep": 64, "damage": 22, "guard": false, "jump": false},
		"run": {"warn": 42, "live": 84, "wide": 150, "deep": 50, "damage": 19, "guard": false, "jump": false},
		"bite": {"warn": 30, "live": 8, "wide": 140, "deep": 56, "damage": 17, "guard": true, "jump": false},
		"dig": {"warn": 36, "live": 56, "wide": 52, "deep": 26, "damage": 12, "guard": true, "jump": false},
		"howl": {"warn": 44, "live": 24, "wide": 360, "deep": 140, "damage": 14, "guard": true, "jump": true},
		"twin": {"warn": 26, "live": 8, "wide": 140, "deep": 60, "damage": 18, "guard": false, "jump": false},
	}

func poses() -> Array:
	return [["intro_man", "thin man in a poncho looks up at the cloudy moon, shoulders down, 46 ticks"],
		["grow", "hands drop to the floor, back bends, legs fold, face grows long, ears and tail last, poncho rips at the middle, 32 to 46 ticks"],
		["shrink", "the same backwards: tail and face first, hands come up last, he ends hugging himself, 26 to 40 ticks"],
		["intro_howl", "sits on the haunches, chest swells, muzzle to the moon, howls, 50 ticks"],
		["trot", "four legs in diagonal pairs, back level, head low, tail swinging late, loop of about 60 px"],
		["uneasy", "stops, ears back, looks up at the moon over the shoulder, tail low, loop"],
		["pounce", "crouches flat 22 ticks, hind end wiggles 14, leaps 12 ticks stretched long, lands on the front paws, shakes, 76 ticks"],
		["twin", "lands squashed, bounces into a low quick leap at once: 12 crouch, 14 in the air, lands, 60 ticks"],
		["run_windup", "forequarters low, front claws scrape the stones in turn, back arched high, tail stiff, 42 ticks"],
		["gallop", "rotary gallop, the back bends and stretches, all four feet off the ground once, loop of 16 ticks"],
		["skid", "front legs stiff far ahead, hips low, slides, then turns round, 32 ticks"],
		["bite", "rears half up 26 ticks, head pulled back, jaws open; snaps forward in 4, shakes the head 24, settles 12"],
		["dig", "turns his back, butt up, front paws dig fast 36 ticks, hind legs kick back once, settles, 72 ticks"],
		["howl", "sits, chest swells 44 ticks, muzzle up, howls 48 ticks with the head trembling, gets up 12"],
		["phase", "rears on the hind legs, front paws up, howls at the moon (red in phase 3), 80 ticks"],
		["man_walk", "stooped thin man, arms hugging himself, small shy steps toward the poncho, looks around, loop"],
		["man_cower", "in the poncho, edges away from the heroes, peeks at the moon, loop"],
		["dress", "bends for the poncho 14 ticks, throws it over the head 16, smooths it 14"],
		["hurt_wolf", "freezes 3 ticks, white, leans away, ears flat, 7 ticks"], ["hurt_man", "yelps, leans away, 7 ticks"],
		["defeat", "staggers, sits, the fur falls in tufts, shrinks into a kneeling man who stands up, 140 ticks"],
		["walk_home", "fetches the poncho and wraps it, sips a chimarrao, bows deeply, walks home with small polite steps"]]

# ---------------------------------------------------------------- the sky: all clouds are in s, so the light is part of the rules

## How dark the floor is at x, from 0 (moonlight) to 1 (cloud shadow), `ahead` ticks from now.
func _shade_at(x: float, ahead := 0) -> float:
	var dark := 0.0
	for cl in s.clouds:
		var k: float = cl.k
		var cx: float = cl.x - float(cl.v) * ahead
		var fx := 480.0 + (cx - MOON.x) * k
		var half: float = cl.w * 0.5 * k
		dark = maxf(dark, clampf((half - absf(x - fx)) / SOFT + 0.5, 0.0, 1.0))
	return dark

## How much of the moon the clouds hide, 0 to 1.
func _cover() -> float:
	var most := 0.0
	for cl in s.clouds:
		var cx: float = cl.x
		var w: float = cl.w
		most = maxf(most, clampf((w * 0.5 + MOON_R - absf(cx - MOON.x)) / (2.0 * MOON_R), 0.0, 1.0))
	return most

func _sky() -> void:
	for cl in s.clouds:
		cl.x -= cl.v
	s.clouds = s.clouds.filter(func(cl): return cl.x > -cl.w)
	s.red = move_toward(s.red, 1.0 if s.phase == 3 and s.over != "win" else 0.0, 0.012)
	if s.over != "" or s.t < 40:
		return
	s.next_cloud -= 1
	if s.next_cloud <= 0:
		var p: Dictionary = SKY[s.phase - 1]
		var w: float = p.w
		s.clouds.append({"x": Kit.W + w * 0.5 + 20.0, "w": w + rand_float(-20.0, 20.0), "v": p.v, "k": p.k, "n": s.cloud_n})
		s.cloud_n += 1
		var gap: int = p.gap
		s.next_cloud = gap + rand_int(0, 70)
		play("gust")

# ---------------------------------------------------------------- behaviour

## The kit does not call boss_tick in the entrance and after the defeat: the sky, the entrance and the walk home live here.
func step(inputs: Array) -> void:
	super(inputs)
	_sky()
	var b: Dictionary = s.boss
	if s.over == "win":
		_epilogue(b)
	elif s.over != "":
		if s.over_t == 0:          # the heroes lost: he howls at the moon, or, caught as a man, shrugs
			s.end_form = s.form
			b.z = 0.0
			go("gloat")
		if b.t == 20 and s.end_form > 0.6:
			play("howl")
	elif s.over == "" and s.t < intro_ticks():
		_intro(b)
	s.face = move_toward(s.face, float(b.dir), 0.16)
	s.fx = s.fx.filter(func(e): return s.t - int(e[3]) < 40)

func _intro(b: Dictionary) -> void:
	match int(s.t):
		4: play("gust")
		38: play("whimper")
		52: play("growl")
		70: _toss(b)
		90: play("howl")
	if s.t == 104:
		s.fx.append(["dust", b.x, b.y, s.t])

func boss_tick() -> void:
	var b: Dictionary = s.boss
	if b.flash > 3 and b.st in ["idle", "man", "dress"]:      # hit stop
		b.t -= 1
		return
	var h := nearest_hero()
	var shade := _shade_at(b.x)
	var t: int = b.t
	match b.st:
		"idle":
			if shade > 0.55:
				_shrink(b)
			else:
				_prowl(b, h)
				if b.t >= s.rest and _shade_at(b.x, 35) < 0.3:
					_choose(b, h)
		"pounce":
			_leap(b, t, 28, 40, 74.0)
			if t == 48 and s.combo == "twin":
				s.combo = ""
				var o := nearest_hero()
				s.from = Vector2(b.x, b.y)
				s.to = _target(o)
				b.dir = 1 if s.to.x > b.x else -1
				go("twin")
				strike("twin", s.to.x, s.to.y)
				play("growl")
			elif t >= 76:
				_rest(b)
		"back":
			if t <= 16:
				var u := t / 16.0
				var q: Vector2 = s.from.lerp(s.to, Kit.ease_out(u))
				b.x = q.x
				b.z = 34.0 * 4.0 * u * (1.0 - u)
			if t == 16:
				b.z = 0.0
				play("pad")
				s.fx.append(["dust", b.x, b.y, s.t])
			if t >= 20:
				if shade > 0.55:
					_shrink(b)
				else:
					_attack(b, h, "pounce")
		"twin":
			_leap(b, t, 12, 26, 46.0)
			if t >= 60:
				_rest(b)
		"run":
			if t < 42:
				if t % 9 == 3:
					play("scratch")
					s.fx.append(["spark", b.x + b.dir * 80.0, b.y, s.t])
			else:
				b.x += b.dir * 11.0
				s.gait += 11.0 / 176.0
				if t % 8 == 0:
					play("pad")
				if (b.dir > 0 and b.x >= 770.0) or (b.dir < 0 and b.x <= 190.0):
					go("skid")
					play("skid")
					s.strikes = s.strikes.filter(func(k): return k.name != "run")      # the danger stops with him
		"skid":
			if t < 26:
				b.x += b.dir * 4.5 * (1.0 - t / 26.0)
				if t % 5 == 0:
					s.fx.append(["dust", b.x + b.dir * 90.0, b.y, s.t])
			if t >= 32:
				b.dir = -b.dir
				_rest(b)
		"bite":
			if t == 31:
				play("snap")
			elif t >= 70:
				_rest(b)
		"dig":
			if t > 6 and t < 36 and t % 6 == 0:
				play("scratch")
			if t == 36:
				play("dig")
			if t >= 72:
				_rest(b)
		"howl":
			if t == 44:
				play("howl")
			elif t >= 104:
				_rest(b)
		"phase":
			if t == 20:
				play("howl")
			if t >= 80:
				_rest(b)
		"shrink":
			if t % 7 == 3:
				s.fx.append(["tuft", b.x + (Kit.noise(t) - 0.5) * 120.0, b.y, s.t])
			if t >= s.shrink_n:
				go("man")
		"man":
			if shade < 0.35:
				_grow(b)
			else:
				_wander(b, h)
		"dress":
			if shade < 0.35:
				if t >= 26:
					s.wearing = true
				_grow(b)
			elif t >= 44:
				s.wearing = true
				go("man")
		"grow":
			if t == int(s.grow_n * 0.55) and s.wearing:
				_toss(b)
			if t >= s.grow_n:
				_rest(b)
				if s.phase >= 2 and s.turn % 2 == 0 and nearest_hero().st != "down":
					_attack(b, nearest_hero(), "howl")
	# the shadow breaks every attack, whenever it comes; a leap ends first, and he lands as a frightened man
	if b.z <= 0.0 and b.st in ["pounce", "twin", "run", "bite", "dig", "howl", "skid"] and _shade_at(b.x) > 0.55:
		_shrink(b)
	s.form = _form(b)
	var f: float = s.form
	b.half = lerpf(30.0, 72.0, f)
	b.tall = lerpf(170.0, 124.0, f)

## Pounce and twin: crouch until `up`, fly until `down`, land on the marked spot.
func _leap(b: Dictionary, t: int, up: int, down: int, high: float) -> void:
	if t > up and t <= down:
		var u := float(t - up) / float(down - up)
		var p: Vector2 = s.from.lerp(s.to, Kit.ease_io(u) * 0.7 + u * 0.3)
		b.x = p.x
		b.y = p.y
		b.z = high * 4.0 * u * (1.0 - u)
	if t == up + 1:
		play("whoosh")
	if t == down:
		b.z = 0.0
		play("thud")
		s.fx.append(["dust", b.x, b.y, s.t])

func _target(h: Dictionary) -> Vector2:
	return Vector2(clampf(h.x, 90.0, 870.0), clampf(h.y, 372.0, 470.0))

func _prowl(b: Dictionary, h: Dictionary) -> void:
	var p: Dictionary = SKY[s.phase - 1]
	var speed: float = p.trot
	b.dir = 1 if h.x > b.x else -1
	var want_x := clampf(h.x - b.dir * 230.0, 140.0, 820.0)
	if _shade_at(b.x, 35) >= 0.3:        # uneasy: the shadow comes from the right, he slinks away from it, looking at the moon
		want_x = 140.0
		speed *= 0.8
		b.dir = -1
	var want_y: float = h.y
	if s.phase >= 2:                     # phase 2 and 3: he circles, in and out of the hero's lane
		want_y = clampf(h.y + sin(s.t * 0.035) * 46.0, 372.0, 470.0)
	var dx := clampf(want_x - b.x, -speed, speed)
	if absf(want_x - b.x) < 14.0:
		dx = 0.0
	var dy := clampf(want_y - b.y, -speed * 0.6, speed * 0.6)
	b.x += dx
	b.y += dy
	s.pace = lerpf(s.pace, absf(dx) + absf(dy), 0.2)
	s.gait += s.pace / 64.0

## The man in the dark: to his poncho if he lost it, else away from the heroes, shyly.
func _wander(b: Dictionary, h: Dictionary) -> void:
	var dx := 0.0
	var dy := 0.0
	if not s.wearing and s.t - s.cloth_t > 40:
		var to: Vector2 = s.cloth
		if Vector2(b.x, b.y).distance_to(to) < 20.0:
			go("dress")
			return
		var d := (to - Vector2(b.x, b.y)).limit_length(1.4)
		dx = d.x
		dy = d.y
	else:
		var away := -1.0 if h.x > b.x else 1.0
		if absf(h.x - b.x) < 260.0 and b.x + away * 40.0 > 70.0 and b.x + away * 40.0 < 890.0:
			dx = away * 0.9
	b.x += dx
	b.y += dy
	if absf(dx) > 0.05:
		b.dir = 1 if dx > 0.0 else -1
	s.pace = lerpf(s.pace, absf(dx) + absf(dy), 0.2)
	s.gait += s.pace / 46.0

func _rest(b: Dictionary) -> void:
	go("idle")
	b.z = 0.0
	var p: Dictionary = SKY[s.phase - 1]
	var rest: int = p.rest
	s.rest = rest if s.players == 1 else int(rest * 0.7)      # two heroes: he rests less

func _shrink(b: Dictionary) -> void:
	s.strikes = s.strikes.filter(func(k): return k.name == "dig" and k.t > table()["dig"].warn)   # only earth already in the air flies on
	s.combo = ""
	b.z = 0.0
	var p: Dictionary = SKY[s.phase - 1]
	s.shrink_n = p.shrink
	go("shrink")
	play("whimper")

func _grow(_b: Dictionary) -> void:
	var p: Dictionary = SKY[s.phase - 1]
	s.grow_n = p.grow
	go("grow")
	play("growl")

func _toss(b: Dictionary) -> void:
	s.wearing = false
	s.cloth_from = Vector2(b.x, b.y - 120.0)
	var side := 1.0 if rand_int(0, 1) == 0 else -1.0
	if b.x + side * 150.0 < 90.0 or b.x + side * 150.0 > 870.0:
		side = -side
	s.cloth = Vector2(clampf(b.x + side * rand_float(130.0, 230.0), 90.0, 870.0), clampf(b.y + rand_float(-40.0, 40.0), 374.0, 468.0))
	s.cloth_t = s.t
	play("rip")

func _choose(b: Dictionary, h: Dictionary) -> void:
	s.turn += 1
	var list := ["pounce", "bite", "run", "pounce", "dig"]
	if s.phase == 2:
		list = ["howl", "pounce", "run", "bite", "dig"]
	if s.phase == 3:
		list = ["pounce", "howl", "run", "bite", "dig", "pounce"]
	var pick: String = list[(s.turn + rand_int(0, 1)) % list.size()]
	var gap: float = absf(h.x - b.x)
	if gap > 240.0 and pick == "bite":
		pick = "pounce"
	if pick == "run":
		var room: float = 770.0 - b.x if h.x > b.x else b.x - 190.0
		if room < 240.0 or absf(h.y - b.y) > 30.0:
			pick = "pounce"
	if pick == "pounce" and gap < 190.0:      # too close to leap: he springs back first, then crouches
		var away := -1.0 if h.x > b.x else 1.0
		if b.x + away * 120.0 >= 130.0 and b.x + away * 120.0 <= 830.0:
			b.dir = -int(away)
			s.from = Vector2(b.x, b.y)
			s.to = Vector2(b.x + away * 120.0, b.y)
			go("back")
			play("whoosh")
			return
	_attack(b, h, pick)

func _attack(b: Dictionary, h: Dictionary, pick: String) -> void:
	go(pick)
	b.dir = 1 if h.x > b.x else -1
	match pick:
		"pounce":
			s.from = Vector2(b.x, b.y)
			s.to = _target(h)
			strike("pounce", s.to.x, s.to.y)
			s.combo = "twin" if s.phase == 3 else ""
			play("growl")
		"run":
			strike("run", b.x + b.dir * 70.0, b.y, b.dir * 11.0)
		"bite":
			strike("bite", b.x + b.dir * 105.0, b.y)
		"dig":
			b.dir = -b.dir                     # his back to the hero: the earth flies that way
			for i in [-1, 0, 1]:
				strike("dig", b.x - b.dir * 84.0, b.y + i * 30.0, -b.dir * 8.0, i * 0.9)
		"howl":
			strike("howl", b.x, b.y)

func _form(b: Dictionary) -> float:
	match b.st:
		"intro":
			return Kit.ease_io(Kit.span(s.t, 46, 86))
		"shrink":
			return lerpf(1.0, DARK_FORM, Kit.ease_io(Kit.span(b.t, 0, s.shrink_n)))
		"man", "dress":
			return DARK_FORM
		"grow":
			return lerpf(DARK_FORM, 1.0, Kit.ease_io(Kit.span(b.t, 0, s.grow_n)))
		"defeat":
			return lerpf(s.end_form, 0.0, Kit.ease_io(Kit.span(s.over_t, 30, 130)))
		"gloat":
			return s.end_form
	return 1.0

func boss_hurt(_kind: String, damage: int, _hero: Dictionary) -> int:
	var b: Dictionary = s.boss
	if b.st == "phase":
		return 0
	s.hit_at = s.t
	s.hit_y = lerpf(110.0, 70.0, s.form) + b.z
	if s.form < 0.6 or b.st == "shrink":
		play("yelp")
		return damage * 2
	return damage

func phase_changed(_phase: int) -> void:
	var b: Dictionary = s.boss
	s.strikes.clear()
	s.combo = ""
	var p: Dictionary = SKY[s.phase - 1]
	var gap: int = p.gap
	s.next_cloud = mini(s.next_cloud, int(gap * 0.5))
	if not b.st in ["shrink", "man", "dress", "grow"]:
		b.z = 0.0
		go("phase")

func bot_goal(p: int) -> Dictionary:
	if s.t < intro_ticks():             # the heroes watch the change
		return {"x": s.heroes[p].x, "y": s.heroes[p].y, "attack": false}
	return {"x": s.boss.x, "y": s.boss.y, "attack": s.boss.st != "phase"}

## After the last blow: sunrise, the change back, the poncho, a sip, a bow, home.
func _epilogue(b: Dictionary) -> void:
	if s.over_t == 0:
		s.end_form = s.form
		s.ep = "change"
		s.ep_t = 0
		play("yelp")
	b.z = move_toward(b.z, 0.0, 9.0)
	s.ep_t += 1
	var ot: int = s.over_t
	if ot == 70:
		play("rooster")
	if ot > 30 and ot < 130 and ot % 9 == 0:
		play("puff")
	match s.ep:
		"change":
			if not s.wearing and s.t - s.cloth_t > 40:     # the morning wind brings his poncho closer
				var at := Vector2(b.x, b.y)
				var cloth: Vector2 = s.cloth
				if at.distance_to(cloth) > 200.0:
					var goal := Vector2(clampf(b.x + (140.0 if cloth.x > b.x else -140.0), 90.0, 870.0), clampf(b.y + 18.0, 374.0, 468.0))
					s.cloth = cloth.move_toward(goal, 6.0)
			if ot >= 140:
				s.ep = "sip" if s.wearing else "walk"
				s.ep_t = 0
		"walk":
			var to: Vector2 = s.cloth
			var d := to - Vector2(b.x, b.y)
			if d.length() < 8.0:
				s.ep = "wrap"
				s.ep_t = 0
			else:
				d = d.limit_length(1.8)
				b.x += d.x
				b.y += d.y
				if absf(d.x) > 0.1:
					b.dir = 1 if d.x > 0.0 else -1
				s.gait += 1.8 / 40.0
				if s.ep_t % 12 == 0:
					play("step")
		"wrap":
			if s.ep_t == 24:
				play("rip")
			if s.ep_t >= 46:
				s.wearing = true
				s.ep = "sip"
				s.ep_t = 0
		"sip":
			if s.ep_t == 20:
				play("sip")
			if s.ep_t >= 56:
				s.ep = "bow"
				s.ep_t = 0
				b.dir = 1 if nearest_hero().x > b.x else -1
		"bow":
			if s.ep_t >= 46:
				s.ep = "home"
				s.ep_t = 0
				b.dir = -1 if b.x < 480.0 else 1
		"home":
			b.x += b.dir * 2.3
			s.gait += 2.3 / 34.0
			if s.ep_t % 9 == 0:
				play("step")
			if b.x < -90.0 or b.x > Kit.W + 90.0:
				s.ep = "gone"
				s.ep_t = 0

func finished() -> bool:
	if s.over == "win":
		return (s.ep == "gone" and s.ep_t > 20) or s.over_t > 1100
	return s.over_t >= 180

func make_sounds() -> Dictionary:
	return {
		"howl": Synth.mix([Synth.after(Synth.tone(230, 440, 0.5, 0.3, "saw", 0.12), Synth.tone(440, 300, 1.1, 0.3, "saw", 0.05), 0.42),
			Synth.after(Synth.tone(460, 880, 0.5, 0.08, "sine", 0.12), Synth.tone(880, 600, 1.1, 0.08, "sine", 0.05), 0.42), Synth.hiss(1.4, 0.06, 0.9)]),
		"growl": Synth.mix([Synth.tone(82, 70, 0.6, 0.45, "saw", 0.06), Synth.hiss(0.6, 0.25, 0.92)]),
		"snap": Synth.mix([Synth.tone(900, 200, 0.08, 0.4, "square"), Synth.hiss(0.08, 0.4, 0.2)]),
		"thud": Synth.mix([Synth.tone(110, 40, 0.25, 0.7), Synth.hiss(0.22, 0.4, 0.85)]),
		"whoosh": Synth.hiss(0.3, 0.3, 0.7),
		"scratch": Synth.mix([Synth.hiss(0.12, 0.3, 0.05), Synth.tone(2400, 1800, 0.08, 0.06, "saw")]),
		"dig": Synth.mix([Synth.hiss(0.35, 0.5, 0.6), Synth.tone(160, 60, 0.22, 0.4)]),
		"skid": Synth.hiss(0.5, 0.35, 0.3),
		"pad": Synth.tone(140, 90, 0.05, 0.3),
		"whimper": Synth.after(Synth.tone(720, 520, 0.2, 0.22, "sine", 0.02), Synth.tone(640, 420, 0.32, 0.2, "sine", 0.02), 0.16),
		"yelp": Synth.tone(980, 620, 0.14, 0.3, "triangle"),
		"rip": Synth.mix([Synth.hiss(0.28, 0.45, 0.04), Synth.tone(1300, 300, 0.16, 0.12, "saw")]),
		"gust": Synth.hiss(1.2, 0.18, 0.93),
		"rooster": Synth.after(Synth.tone(520, 790, 0.16, 0.25, "saw", 0.02), Synth.after(Synth.tone(790, 830, 0.36, 0.25, "saw", 0.02), Synth.tone(830, 480, 0.34, 0.2, "saw", 0.02), 0.32), 0.14),
		"puff": Synth.hiss(0.14, 0.12, 0.6),
		"sip": Synth.mix([Synth.hiss(0.32, 0.14, 0.45), Synth.tone(300, 360, 0.3, 0.05)]),
		"step": Synth.tone(210, 130, 0.06, 0.18),
	}

# ---------------------------------------------------------------- poses: x forward, y up is negative, feet at 0

func _hoof(u: float, ground: float, reach: float, lift: float) -> Vector2:
	var p := fposmod(u, 1.0)
	if p < ground:
		return Vector2(lerpf(reach, -reach, p / ground), 0)
	var v := (p - ground) / (1.0 - ground)
	return Vector2(lerpf(-reach, reach, Kit.ease_io(v)), -lift * sin(v * PI))

func _man_stand() -> Dictionary:
	return {"hip": Vector2(0, -90), "mid": Vector2(1, -118), "sh": Vector2(3, -146), "head": Vector2(8, -170),
		"hf": Vector2(9, 0), "hn": Vector2(-9, 0), "pf": Vector2(14, -86), "pn": Vector2(-8, -84),
		"look": 0.0, "jaw": 0.0, "tail": 2.3, "swell": 0.0, "ears": 0.0}

func _wolf_stand() -> Dictionary:
	return {"hip": Vector2(-56, -92), "mid": Vector2(-4, -100), "sh": Vector2(48, -98), "head": Vector2(90, -124),
		"hf": Vector2(-50, 0), "hn": Vector2(-68, 0), "pf": Vector2(60, 0), "pn": Vector2(44, 0),
		"look": 0.15, "jaw": 0.08, "tail": 2.35, "swell": 0.0, "ears": 0.0}

func _blend(p: Dictionary, q: Dictionary, u: float) -> Dictionary:
	var out := {}
	for key in p:
		out[key] = lerp(p[key], q[key], u)
	return out

func _walking(p: Dictionary, g: float, k: float, stride: float) -> void:
	var a := g * TAU
	p.hf = p.hf + Vector2(cos(a) * stride * k, -maxf(-sin(a), 0.0) * 12.0 * k)
	p.hn = p.hn + Vector2(-cos(a) * stride * k, -maxf(sin(a), 0.0) * 12.0 * k)
	var bob := absf(sin(a)) * 3.0 * k
	for key in ["hip", "mid", "sh", "head"]:
		p[key] = p[key] + Vector2(0, -bob)

func _sit(p: Dictionary, u: float) -> Dictionary:
	var q := p.duplicate()
	q.hip = Vector2(-36, -34)
	q.mid = Vector2(-10, -76)
	q.sh = Vector2(20, -118)
	q.head = Vector2(36, -150)
	q.pf = Vector2(34, 0)
	q.pn = Vector2(22, 0)
	q.hf = Vector2(-4, 0)
	q.hn = Vector2(-18, 0)
	q.look = -1.1
	q.tail = PI - 0.15
	return _blend(p, q, u)

func _man_pose(b: Dictionary) -> Dictionary:
	var p := _man_stand()
	var t: float = b.t
	var breath := sin(s.t * 0.07) * 1.5
	p.sh.y += breath
	p.head.y += breath
	var hug := {"sh": Vector2(12, -138), "head": Vector2(24, -160), "pf": Vector2(22, -118), "pn": Vector2(14, -112), "hip": Vector2(-4, -88), "mid": Vector2(2, -114)}
	match b.st:
		"intro":
			p.look = -0.55 + 0.08 * sin(s.t * 0.05)
			p.pf = Vector2(18, -124)
			p.pn = Vector2(10, -120)
			if s.t > 38:
				p = _blend(p, _man_clutch(p, s.t - 38.0), Kit.ease_out(Kit.span(s.t, 38, 46)))
		"man", "shrink":
			for key in hug:
				p[key] = hug[key]
			p.look = 0.2 + sin(s.t * 0.05) * 0.3
			if _shade_at(b.x, 50) < 0.4 and b.st == "man":      # the light is coming back: he looks up
				p.look = -0.7
			_walking(p, s.gait, clampf(s.pace / 1.2, 0.0, 1.0), 12.0)
		"dress":
			var down := Kit.ease_io(Kit.span(t, 0, 14)) * (1.0 - Kit.ease_io(Kit.span(t, 14, 26)))
			var over := Kit.ease_out(Kit.span(t, 16, 30)) * (1.0 - Kit.ease_io(Kit.span(t, 32, 44)))
			p.sh = p.sh.lerp(Vector2(34, -104), down)
			p.mid = p.mid.lerp(Vector2(14, -96), down)
			p.head = p.head.lerp(Vector2(58, -110), down)
			p.hip.x -= 10 * down
			p.pf = p.pf.lerp(Vector2(50, -14), down).lerp(Vector2(12, -206), over)
			p.pn = p.pn.lerp(Vector2(40, -12), down).lerp(Vector2(-8, -204), over)
			p.look = 0.6 * down - 0.4 * over
		"grow":
			p = _man_clutch(p, t)
		"gloat":                   # a shy shrug and a little wave
			for key in hug:
				p[key] = hug[key]
			var wave := Kit.swell(Kit.span(t, 20, 110))
			p.pn = p.pn.lerp(Vector2(-6, -190 + sin(t * 0.5) * 6), wave)
			p.look = -0.2
		"defeat":
			p = _man_end(p)
	return p

func _man_clutch(p: Dictionary, t: float) -> Dictionary:
	var q := p.duplicate()
	var shake := sin(t * 1.7) * 3.0
	q.pf = Vector2(18 + shake, -168)
	q.pn = Vector2(-2 - shake, -164)
	q.sh = Vector2(10, -140)
	q.head = Vector2(20 + shake, -160)
	q.hf = Vector2(16, 0)
	q.hn = Vector2(-16, 0)
	q.hip = Vector2(-2, -84)
	q.look = 0.5
	return q

## The man after sunrise: kneels, stands, walks, wraps, sips, bows, goes home.
func _man_end(p: Dictionary) -> Dictionary:
	var ot: float = s.over_t
	var e: String = s.ep
	var t: float = s.ep_t
	if e == "change":
		var kneel := 1.0 - Kit.ease_io(Kit.span(ot, 112, 136))
		var q := p.duplicate()
		q.hip = Vector2(-10, -48)
		q.mid = Vector2(4, -76)
		q.sh = Vector2(16, -102)
		q.head = Vector2(30, -124)
		q.hf = Vector2(30, 0)
		q.hn = Vector2(-26, 0)
		q.pf = Vector2(36, -46)
		q.pn = Vector2(26, -44)
		q.look = 0.5 - 0.9 * Kit.swell(Kit.span(ot, 90, 120))          # looks at the sun
		return _blend(p, q, kneel)
	if e == "walk" or e == "home" or e == "gone":
		_walking(p, s.gait, 1.0, 11.0 if e != "walk" else 13.0)
		if e == "walk":
			p.pf = Vector2(22, -118)
			p.pn = Vector2(14, -112)
			p.sh = Vector2(10, -140)
			p.head = Vector2(20, -162)
		else:
			var wave := Kit.swell(Kit.span(t, 0, 50))
			p.pn = p.pn.lerp(Vector2(-10, -196 + sin(t * 0.5) * 6), wave)
			p.look = -0.15
		return p
	if e == "wrap":
		var down := Kit.ease_io(Kit.span(t, 0, 14)) * (1.0 - Kit.ease_io(Kit.span(t, 14, 26)))
		var over := Kit.ease_out(Kit.span(t, 16, 32)) * (1.0 - Kit.ease_io(Kit.span(t, 34, 46)))
		p.sh = p.sh.lerp(Vector2(34, -104), down)
		p.mid = p.mid.lerp(Vector2(14, -96), down)
		p.head = p.head.lerp(Vector2(58, -110), down)
		p.pf = p.pf.lerp(Vector2(50, -14), down).lerp(Vector2(12, -206), over)
		p.pn = p.pn.lerp(Vector2(40, -12), down).lerp(Vector2(-8, -204), over)
		return p
	if e == "sip":
		var up := Kit.ease_io(Kit.span(t, 4, 16)) * (1.0 - Kit.ease_io(Kit.span(t, 44, 56)))
		p.pf = p.pf.lerp(Vector2(22, -150), up)
		p.look = -0.25 * up
		return p
	if e == "bow":
		var bow := Kit.ease_io(Kit.span(t, 4, 18)) * (1.0 - Kit.ease_io(Kit.span(t, 30, 44)))
		p.sh = p.sh.lerp(Vector2(34, -122), bow)
		p.mid = p.mid.lerp(Vector2(14, -110), bow)
		p.head = p.head.lerp(Vector2(56, -124), bow)
		p.hip.x -= 8 * bow
		p.pf = p.pf.lerp(Vector2(24, -132), bow)
		p.look = 0.6 * bow
		return p
	return p

func _wolf_pose(b: Dictionary) -> Dictionary:
	var p := _wolf_stand()
	var t: float = b.t
	var sway := sin(s.t * 0.06)
	p.head.y += sway * 2.0
	p.tail += sin(s.t * 0.09) * 0.18
	match b.st:
		"idle":
			var k := clampf(s.pace / 2.0, 0.0, 1.0)
			var g: float = s.gait
			var q := {"hf": 0.0, "hn": 0.5, "pf": 0.5, "pn": 0.0}
			for key in q:
				p[key] = p[key] + _hoof(g + q[key], 0.55, 20.0 * k, 16.0 * k)
			var bob := 3.0 * k * absf(sin(g * TAU))
			for key in ["hip", "mid", "sh"]:
				p[key] = p[key] + Vector2(0, -bob)
			p.head += Vector2(4 * k, 8 * k - bob)
			p.look = 0.15 + 0.15 * k
			if _shade_at(b.x, 35) >= 0.3:            # uneasy: looks up at the moon, ears back, tail low
				p.head = Vector2(78, -138)
				p.look = -0.75 + 0.06 * sin(s.t * 0.2)
				p.ears = 1.0
				p.tail = 2.0
		"intro":
			p = _sit(p, Kit.ease_io(Kit.span(s.t, 84, 96)) * (1.0 - Kit.ease_io(Kit.span(s.t, 124, 136))))
			p.jaw = 0.9 * Kit.ease_out(Kit.span(s.t, 88, 94)) * (1.0 - Kit.span(s.t, 118, 126)) + 0.05 * sin(s.t * 0.9)
			p.swell = Kit.swell(Kit.span(s.t, 80, 124))
		"pounce", "twin":
			var up := 28.0 if b.st == "pounce" else 12.0
			var down := 40.0 if b.st == "pounce" else 26.0
			var low := Kit.ease_io(Kit.span(t, 0, up - 6.0)) if b.st == "pounce" else 1.0 - Kit.ease_io(Kit.span(t, up, up + 2.0))
			var crouch := {"hip": Vector2(-54, -60), "mid": Vector2(-4, -58), "sh": Vector2(46, -54), "head": Vector2(94, -62),
				"pf": Vector2(68, 0), "pn": Vector2(54, 0), "hf": Vector2(-38, 0), "hn": Vector2(-56, 0)}
			for key in crouch:
				p[key] = p[key].lerp(crouch[key], low if t <= up else 0.0)
			p.ears = low
			p.tail = lerpf(p.tail, PI - 0.2, low)
			if b.st == "pounce" and t > 12 and t <= up:
				p.hip.x += sin(t * 1.5) * 6.0 * Kit.span(t, 12, 16)      # the hind end wiggles
				p.hip.y += absf(sin(t * 1.5)) * 3.0
			if t > up and t <= down + 1.0:
				var v := Kit.span(t, up, down)
				var land := Kit.span(v, 0.65, 1.0)
				var fly := {"hip": Vector2(-76, -86), "mid": Vector2(-6, -98), "sh": Vector2(62, -96), "head": Vector2(112, -104),
					"pf": Vector2(126, -60).lerp(Vector2(96, -8), land), "pn": Vector2(114, -48).lerp(Vector2(82, -4), land),
					"hf": Vector2(-128, -42), "hn": Vector2(-140, -30)}
				for key in fly:
					p[key] = fly[key]
				p.tail = PI + 0.1
				p.look = 0.05
				p.jaw = 0.5
				p.ears = 1.0
			elif t > down:
				var settle := Kit.ease_io(Kit.span(t, down + 2.0, down + 26.0))
				var squash := {"hip": Vector2(-52, -94), "mid": Vector2(-2, -76), "sh": Vector2(52, -62), "head": Vector2(98, -70),
					"pf": Vector2(88, 0), "pn": Vector2(74, 0), "hf": Vector2(-70, -18), "hn": Vector2(-84, -10)}
				var hind := Kit.span(t, down, down + 7.0)
				squash.hf = squash.hf.lerp(Vector2(-50, 0), hind)
				squash.hn = squash.hn.lerp(Vector2(-66, 0), hind)
				squash.hip = squash.hip.lerp(Vector2(-54, -70), hind)
				for key in squash:
					p[key] = squash[key].lerp(p[key], settle)
				p.look += sin(t * 1.3) * 0.3 * Kit.swell(Kit.span(t, down + 10.0, down + 30.0))   # shakes the head
		"run":
			if t < 42:
				var u := Kit.ease_io(Kit.span(t, 0, 16))
				var scrape := sin(t * 0.7)
				var wind := {"hip": Vector2(-46, -92), "mid": Vector2(-6, -116), "sh": Vector2(56, -62), "head": Vector2(100, -58),
					"hf": Vector2(-22, 0), "hn": Vector2(-36, 0),
					"pf": Vector2(80 + scrape * 18, -maxf(scrape, 0.0) * 14), "pn": Vector2(70 - scrape * 18, -maxf(-scrape, 0.0) * 14)}
				for key in wind:
					p[key] = p[key].lerp(wind[key], u)
				p.tail = lerpf(p.tail, PI + 0.55, u)
				p.ears = u
				p.look = 0.05
				p.jaw = 0.25 * u
			else:
				p = _gallop(p, (t - 42.0) / 16.0)
		"back":
			var air := Kit.swell(Kit.span(t, 0, 16))
			var land := Kit.swell(Kit.span(t, 14, 20))
			p.pf = p.pf.lerp(Vector2(66, -34), air)
			p.pn = p.pn.lerp(Vector2(52, -26), air)
			p.hf = p.hf.lerp(Vector2(-40, -14), air)
			p.hn = p.hn.lerp(Vector2(-58, -10), air)
			for key in ["hip", "mid", "sh", "head"]:
				p[key] = p[key] + Vector2(0, 14.0 * land)
			p.sh.y -= 8.0 * air
			p.head.y -= 10.0 * air
			p.ears = 1.0
			p.jaw = 0.3 * air
		"skid":
			var u := 1.0 - Kit.ease_io(Kit.span(t, 22, 32))
			var brake := {"hip": Vector2(-50, -56), "mid": Vector2(-2, -70), "sh": Vector2(46, -78), "head": Vector2(86, -106),
				"pf": Vector2(112, 0), "pn": Vector2(98, 0), "hf": Vector2(-30, 0), "hn": Vector2(-46, 0)}
			for key in brake:
				p[key] = p[key].lerp(brake[key], u)
			p.look = -0.2 * u
			p.tail = lerpf(p.tail, PI + 0.6, u)
		"bite":
			var rise := Kit.ease_io(Kit.span(t, 0, 26))
			var snap := Kit.ease_out(Kit.span(t, 29, 33))
			var home := Kit.ease_io(Kit.span(t, 58, 70))
			var up := {"hip": Vector2(-54, -78), "mid": Vector2(-16, -108), "sh": Vector2(32, -128), "head": Vector2(54, -160),
				"pf": Vector2(60, -60), "pn": Vector2(46, -48), "hf": Vector2(-40, 0), "hn": Vector2(-58, 0)}
			var out := {"hip": Vector2(-44, -80), "mid": Vector2(10, -88), "sh": Vector2(80, -94), "head": Vector2(146, -100),
				"pf": Vector2(94, 0), "pn": Vector2(80, 0), "hf": Vector2(-36, 0), "hn": Vector2(-54, 0)}
			for key in up:
				p[key] = p[key].lerp(up[key], rise).lerp(out[key], snap).lerp(p[key], home)
			p.look = lerpf(lerpf(-0.75 * rise, 0.2, snap), 0.15, home) + sin(t * 1.6) * 0.35 * Kit.swell(Kit.span(t, 34, 58))
			p.head.y += sin(t * 1.6) * 5.0 * Kit.swell(Kit.span(t, 34, 58))
			p.jaw = Kit.span(t, 8, 26) * (1.0 - snap) + 0.12
			p.ears = rise * (1.0 - home)
			p.tail = lerpf(p.tail, PI + 0.4, rise * (1.0 - home))
		"dig":
			var u := Kit.ease_io(Kit.span(t, 0, 10)) * (1.0 - Kit.ease_io(Kit.span(t, 50, 70)))
			var a := t * 1.15
			var kick := Kit.swell(Kit.span(t, 34, 46))
			var dig := {"hip": Vector2(-56, -96), "mid": Vector2(-6, -80), "sh": Vector2(44, -60), "head": Vector2(92, -48),
				"pf": Vector2(72 + cos(a) * 22, -maxf(sin(a), 0.0) * 22), "pn": Vector2(58 + cos(a + PI) * 22, -maxf(sin(a + PI), 0.0) * 22),
				"hf": Vector2(-52, 0).lerp(Vector2(-116, -36), kick), "hn": Vector2(-70, 0).lerp(Vector2(-128, -24), kick)}
			for key in dig:
				p[key] = p[key].lerp(dig[key], u)
			p.look = lerpf(p.look, 0.6, u)
			p.tail = lerpf(p.tail, PI + 0.7 + sin(t * 0.8) * 0.3, u)
		"howl":
			var sit := Kit.ease_io(Kit.span(t, 0, 24)) * (1.0 - Kit.ease_io(Kit.span(t, 92, 104)))
			p = _sit(p, sit)
			p.swell = Kit.ease_io(Kit.span(t, 10, 44)) * (1.0 - Kit.span(t, 70, 100))
			p.jaw = (0.9 + 0.08 * sin(t * 0.9)) * Kit.ease_out(Kit.span(t, 30, 44)) * (1.0 - Kit.span(t, 88, 96))
			p.look += sin(t * 0.9) * 0.05 * Kit.span(t, 44, 88)
		"phase":
			var rear := Kit.ease_out(Kit.span(t, 0, 20)) * (1.0 - Kit.ease_io(Kit.span(t, 66, 80)))
			p = _sit(p, rear)
			p.sh += Vector2(-6, -26) * rear
			p.head += Vector2(-6, -30) * rear
			p.pf = p.pf.lerp(Vector2(40, -116 + sin(t * 0.3) * 8), rear)
			p.pn = p.pn.lerp(Vector2(26, -104 - sin(t * 0.3) * 8), rear)
			p.hip.y -= 10 * rear
			p.jaw = 0.9 * Kit.span(t, 16, 22) * (1.0 - Kit.span(t, 60, 70))
			p.swell = rear
		"defeat":
			var hit := Kit.swell(Kit.span(s.over_t, 0, 18))
			p.sh += Vector2(-16, 6) * hit
			p.head += Vector2(-24, 10) * hit
			p = _sit(p, Kit.ease_io(Kit.span(s.over_t, 14, 36)))
			p.look = lerpf(p.look, 0.7, Kit.span(s.over_t, 30, 60))
			p.head.y += 20 * Kit.span(s.over_t, 30, 60)
		"gloat":
			p = _sit(p, Kit.ease_io(Kit.span(t, 0, 18)))
			p.jaw = 0.9 * Kit.ease_out(Kit.span(t, 18, 26)) * (1.0 - Kit.span(t, 110, 130))
			p.swell = Kit.ease_io(Kit.span(t, 4, 24))
			p.look += sin(t * 0.9) * 0.05
		"grow":
			var shout := Kit.swell(Kit.span(t, s.grow_n * 0.6, s.grow_n))
			p.jaw = 0.8 * shout
			p.look -= 0.5 * shout
	return p

## Rotary gallop: the back bends while the legs gather under, and stretches while they reach out.
func _gallop(p: Dictionary, g: float) -> Dictionary:
	var a := g * TAU
	var stretch := cos(a)
	var q := p.duplicate()
	q.hip = Vector2(-58 - 14 * stretch, -88 - 4 * absf(sin(a)))
	q.sh = Vector2(52 + 12 * stretch, -92)
	q.mid = Vector2(-4, -100 - 14 * maxf(-stretch, 0.0) + 4 * maxf(stretch, 0.0))
	q.head = q.sh + Vector2(46, -12 + 6 * sin(a))
	q.hf = Vector2(-44, 0) + _hoof(g, 0.33, 42, 30) + Vector2(8, 0)
	q.hn = Vector2(-52, 0) + _hoof(g - 0.1, 0.33, 42, 32) + Vector2(8, 0)
	q.pf = Vector2(56, 0) + _hoof(g - 0.5, 0.33, 46, 34)
	q.pn = Vector2(48, 0) + _hoof(g - 0.6, 0.33, 46, 36)
	var air := 10.0 * pow(maxf(cos(a - 0.4), 0.0), 3.0)
	for key in ["hf", "hn", "pf", "pn"]:
		q[key] = q[key] + Vector2(0, -air)
	q.look = 0.2
	q.ears = 1.0
	q.tail = PI + 0.1 + 0.15 * sin(a - 1.0)
	q.jaw = 0.3
	return q

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var b: Dictionary = s.boss
	var day := 0.0 if s.over != "win" else Kit.ease_io(Kit.span(s.over_t, 10, 120))
	_night(c, day)
	_moon(c, day)
	_clouds(c, day)
	_floor_light(c, day)
	_long_shadows(c, b, day)
	draw_warnings(c)
	if not s.wearing:
		_poncho_free(c)
	var order := []
	for h in s.heroes:
		order.append([h.y, 0, h])
	order.append([b.y + 0.5, 1, b])
	for k in s.strikes:
		if k.name == "dig" and k.t > table()["dig"].warn:
			order.append([k.y + 1.0, 2, k])
	order.sort_custom(func(p, q): return p[0] < q[0])
	for one in order:
		if one[1] == 0:
			Hero.draw(c, one[2], s.t)
		elif one[1] == 1:
			_beast(c, b)
		else:
			_clod(c, one[2])
	_rings(c, b)
	_effects(c, b)
	var age: int = s.t - s.hit_at
	Kit.burst(c, Vector2(b.x + s.face * 10.0, b.y - s.hit_y), age, 42.0, EYE if s.form < 0.6 else RIM, s.hit_at)
	if day > 0.0:
		_sunrise(c, day)

func _night(c: CanvasItem, day: float) -> void:
	var n := 1.0 - day
	var red: float = s.red
	var top := Color(0.03, 0.04, 0.15).lerp(Color(0.16, 0.03, 0.07), red * 0.7)
	var low := Color(0.12, 0.08, 0.26).lerp(Color(0.32, 0.07, 0.12), red * 0.6)
	var ground := Color(0.05, 0.05, 0.16).lerp(Color(0.12, 0.03, 0.08), red * 0.5)
	top.a = 0.88 * n
	low.a = 0.74 * n
	ground.a = 0.48 * n
	c.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(Kit.W, 0), Vector2(Kit.W, 300), Vector2(0, 300)]), PackedColorArray([top, top, low, low]))
	c.draw_polygon(PackedVector2Array([Vector2(0, 300), Vector2(Kit.W, 300), Vector2(Kit.W, Kit.H), Vector2(0, Kit.H)]), PackedColorArray([low, low, ground, ground]))
	# the windows of the gasworks and a few lamps along the rail stay lit at night
	for i in 7:
		var p := Vector2(420 + i * 44 + (i % 2) * 6, 214 + (i % 3) * 12)
		c.draw_rect(Rect2(p, Vector2(5, 8)), Color(1.0, 0.78, 0.4, 0.55 * n))
	for i in 5:
		var x := 60.0 + i * 205.0
		c.draw_circle(Vector2(x, 292), 9, Color(1.0, 0.82, 0.45, 0.16 * n))
		c.draw_circle(Vector2(x, 292), 3, Color(1.0, 0.9, 0.6, 0.8 * n))

func _moon_col() -> Color:
	var red: float = s.red
	return PALE_MOON.lerp(RED_MOON, red)

func _moon(c: CanvasItem, day: float) -> void:
	var n := 1.0 - day
	if n <= 0.01:
		return
	var col := _moon_col()
	var bright := (1.0 - _cover() * 0.8) * n
	for i in 14:
		c.draw_circle(MOON, MOON_R + 6.0 + i * 6.5, Color(col, 0.032 * bright))
	c.draw_circle(MOON, MOON_R + 2.0, Color(col.darkened(0.3), n))
	c.draw_circle(MOON, MOON_R, Color(col, n))
	var sea := col.darkened(0.22)
	for m in [[Vector2(-12, -10), 13.0], [Vector2(10, 4), 9.0], [Vector2(-4, 16), 8.0], [Vector2(16, -16), 6.0], [Vector2(-20, 8), 5.0]]:
		c.draw_circle(MOON + m[0], m[1], Color(sea, 0.55 * n))
	c.draw_arc(MOON, MOON_R - 3.0, 0.5, 2.4, 16, Color(col.lightened(0.5), 0.6 * n), 3)

func _clouds(c: CanvasItem, day: float) -> void:
	var n := 1.0 - day
	var moon := _moon_col()
	# far wisps, above and below the moon: they never cover it
	for i in 4:
		var x := fposmod(140.0 + i * 310.0 - s.t * (0.12 + i * 0.03), 1240.0) - 140.0
		var y := 34.0 if i % 2 == 0 else 188.0 + i * 6
		for j in 4:
			c.draw_set_transform(Vector2(x + j * 34.0, y + sin(j + i) * 4.0), 0.0, Vector2(1.0, 0.32))
			c.draw_circle(Vector2.ZERO, 30.0 - j * 3.0, Color(0.22, 0.22, 0.38, 0.4 * n))
			c.draw_set_transform(Vector2.ZERO)
	for cl in s.clouds:
		var cx: float = cl.x
		var w: float = cl.w
		var id: int = cl.n
		var lit := clampf(1.0 - absf(cx - MOON.x) / (w * 0.5 + 160.0), 0.0, 1.0)
		var toward := Vector2(signf(MOON.x - cx), -0.4).normalized() * 6.0
		var puffs := []
		for i in 9:
			var u := i / 8.0
			var px := cx + (u - 0.5) * w * 0.86
			var py := MOON.y + 8.0 + (Kit.noise(id * 31 + i) - 0.5) * 26.0 - Kit.swell(u) * 22.0
			var r := w * (0.12 + 0.07 * Kit.noise(id * 17 + i)) * (0.75 + 0.35 * Kit.swell(u))
			puffs.append([Vector2(px, py), r])
		for q in puffs:
			c.draw_circle(q[0], q[1] + 3.0, Color(0.06, 0.05, 0.14, 0.95 * n))
		for q in puffs:
			c.draw_circle(q[0] + toward, q[1], Color(moon.lerp(Color(0.5, 0.55, 0.75), 0.4), (0.25 + 0.65 * lit) * n))
		for q in puffs:
			c.draw_circle(q[0] - toward * 0.4, q[1] - 2.0, Color(0.2, 0.2, 0.36, 0.97 * n))
		for q in puffs:
			c.draw_circle(q[0] + Vector2(0, q[1] * 0.35), q[1] * 0.6, Color(0.13, 0.12, 0.26, 0.9 * n))

## The moonlight on the stones, column by column, with the cloud shadows sweeping over it.
func _floor_light(c: CanvasItem, day: float) -> void:
	var n := 1.0 - day
	if n <= 0.01:
		return
	var moon := _moon_col()
	var lit_col := Color(moon.lerp(Color(0.7, 0.8, 1.0), 0.5), 0.2 * n)
	var dark_col := Color(0.01, 0.01, 0.06, 0.32 * n)
	var width := 32.0
	var x := 0.0
	var last := dark_col.lerp(lit_col, 1.0 - _shade_at(0.0))
	while x < Kit.W:
		var nx := x + width
		var now := dark_col.lerp(lit_col, 1.0 - _shade_at(nx))
		c.draw_polygon(PackedVector2Array([Vector2(x, 326), Vector2(nx, 326), Vector2(nx + 30, Kit.H), Vector2(x + 30, Kit.H)]),
			PackedColorArray([Color(last, last.a * 0.6), Color(now, now.a * 0.6), now, last]))
		last = now
		x = nx

func _long_shadows(c: CanvasItem, b: Dictionary, day: float) -> void:
	var n := 1.0 - day
	if n <= 0.01:
		return
	var list := []
	for h in s.heroes:
		list.append([h.x, h.y, 150.0, h.z])
	list.append([b.x, b.y, lerpf(160.0, 120.0, s.form), b.z])
	for one in list:
		var x: float = one[0]
		var lit := 1.0 - _shade_at(x)
		if lit < 0.05:
			continue
		var side := 1.0 if x >= MOON.x else -1.0
		var d := Vector2(side * (40.0 + minf(absf(x - MOON.x) * 0.3, 140.0)), 10.0)
		var long: float = one[2] * 0.5 + d.length() * 0.3
		var foot := Vector2(x, one[1])
		c.draw_set_transform(foot + d.normalized() * long * 0.5, d.angle(), Vector2(long * 0.55, 11.0))
		c.draw_circle(Vector2.ZERO, 1.0, Color(0.02, 0.01, 0.08, 0.32 * lit * n * clampf(1.0 - one[3] / 200.0, 0.3, 1.0)))
		c.draw_set_transform(Vector2.ZERO)

func _beast(c: CanvasItem, b: Dictionary) -> void:
	var f := _form(b)
	var man := _man_pose(b)
	var wolf := _wolf_pose(b)
	var ua := Kit.span(f, 0.0, 0.6)      # hands to paws come first
	var ub := Kit.span(f, 0.1, 0.65)     # the back bends
	var ul := Kit.span(f, 0.15, 0.7)     # the legs fold
	var uface := Kit.span(f, 0.3, 0.85)  # the face grows long
	var ue := Kit.span(f, 0.05, 0.6)
	var ut := Kit.span(f, 0.08, 0.9)
	var uf := Kit.span(f, 0.12, 1.0)
	var p := {}
	for key in ["hip", "mid", "sh", "head"]:
		p[key] = man[key].lerp(wolf[key], ub)
	p.pf = man.pf.lerp(wolf.pf, ua)
	p.pn = man.pn.lerp(wolf.pn, ua)
	p.hf = man.hf.lerp(wolf.hf, ul)
	p.hn = man.hn.lerp(wolf.hn, ul)
	var look: float = lerpf(man.look, wolf.look, ub)
	var jaw: float = lerpf(man.jaw, wolf.jaw, uface)
	var tail_a: float = lerpf(man.tail, wolf.tail, ub)
	var swell: float = wolf.swell * ub
	var ears: float = wolf.ears * ue
	var size := lerpf(1.0, 1.12, Kit.span(f, 0.2, 0.8))
	var at := Vector2(b.x, b.y)
	var changing: bool = b.st in ["shrink", "grow"] or (b.st == "intro" and s.t > 44 and s.t < 90) or (b.st == "defeat" and s.over_t > 30 and s.over_t < 130)
	if changing:
		at.x += (Kit.noise(s.t) - 0.5) * 5.0
	var face: float = s.face
	if absf(face) < 0.5:
		face = 0.5 * (1.0 if face >= 0.0 else -1.0)
	var hurt: float = maxf(b.flash - 1.0, 0.0) / 6.0
	var lean := -0.14 * signf(face) * hurt
	Kit.shadow(c, at, lerpf(80.0, 190.0, ub), b.z)
	c.draw_set_transform(at - Vector2(0, b.z), lean, Vector2(face * size, size))
	var white: bool = b.flash > 4
	var lit := 1.0 - _shade_at(b.x)
	if s.over == "win":
		lit = 0.0
	var fur := SKIN.lerp(FUR, uf)
	var skin_far := SKIN.darkened(0.25).lerp(FUR_DARK, ua)
	var skin_near := SKIN.lerp(FUR, ua)
	var leg_far := PANTS.darkened(0.3).lerp(FUR_DARK, ul)
	var leg_near := PANTS.lerp(FUR, ul)
	if white:
		fur = Color.WHITE
		skin_far = Color.WHITE
		skin_near = Color.WHITE
		leg_far = Color.WHITE
		leg_near = Color.WHITE
	var hip: Vector2 = p.hip
	var mid: Vector2 = p.mid
	var sh: Vector2 = p.sh
	var head: Vector2 = p.head
	var d := Vector2(cos(look), sin(look))
	# far side first, darker
	_leg(c, _hind(hip + Vector2(6, 2), p.hf, ul, uf, leg_far, skin_far), white)
	_leg(c, _front(sh + Vector2(8, 6 * ub), p.pf, ua, uf, skin_far), white)
	var near_hind := _hind(hip + Vector2(-4, 4), p.hn, ul, uf, leg_near, skin_near)
	var near_front := _front(sh + Vector2(-4, 10 * ub), p.pn, ua, uf, skin_near)
	_tail(c, hip + Vector2(-14, -6) * ub, tail_a, ut, uf, fur, white, b)
	# the trunk and the neck, one shape with the fur on its edge
	var r_hip := lerpf(15.0, 25.0, ub)
	var r_mid := lerpf(14.0, 27.0, ub)
	var r_sh := lerpf(18.0, 31.0, ub) + 4.0 * swell
	var neck := head - d * lerpf(6.0, 10.0, ub) + Vector2(0, lerpf(14.0, 6.0, ub))
	var r_neck := lerpf(7.0, 17.0, ub)
	var chain := [hip, mid, sh, neck]
	var radii := [r_hip, r_mid, r_sh, r_neck]
	var spikes := []
	if uf > 0.05:
		spikes.append_array(_spikes(chain, radii, 1.0, 16, 13.0 * uf, -0.7))
		spikes.append_array(_spikes([mid, sh], [r_mid, r_sh], -1.0, 4, 9.0 * uf, -0.6))
		spikes.append_array(_spikes([sh, neck], [r_sh, r_neck], -1.0, 4, 14.0 * uf, 0.3))      # the ruff under the throat
	var caps := []
	for i in 3:
		caps.append([chain[i], chain[i + 1], radii[i], radii[i + 1]])
	_leg_ink(c, near_hind)
	_leg_ink(c, near_front)
	_mass(c, caps, spikes, fur)
	_leg_fill(c, near_hind, white)
	_leg_fill(c, near_front, white)
	if not white:
		var top := (sh - hip).orthogonal().normalized()
		if top.y > 0.0:
			top = -top
		if uf > 0.2:      # second tone: a lighter ruff on the throat and chest
			_fill(c, [], _spikes([sh, neck], [r_sh - 5.0, r_neck - 5.0], -1.0, 4, 11.0 * uf, 0.3), BELLY.lerp(fur, 0.4))
		if uf > 0.05:     # the moon catches the fur on the back
			var tips := _spikes(chain, radii, 1.0, 16, 13.0 * uf, -0.7)
			_fill(c, [], tips, fur.lerp(RIM, 0.12 + 0.22 * lit))
			for i in range(1, tips.size(), 2):
				var t: PackedVector2Array = tips[i]
				c.draw_line(t[0].lerp(t[2], 0.5).lerp(t[1], 0.3), t[1], Color(RIM, 0.35 * lit * uf + 0.05), 2.5)
		if ub < 0.5:      # the thin man: ribs and the trousers
			for i in 3:
				c.draw_arc(mid + Vector2(4, -8 + i * 7), 9, -0.5, 0.9, 6, fur.darkened(0.25), 2)
			_mass(c, [[hip + Vector2(0, -4), hip + Vector2(3, 8), r_hip * 0.9, r_hip * 0.85]], [], PANTS.lerp(FUR, ul))
	if s.wearing and f < 0.6:
		_poncho_worn(c, hip, sh, white)
	_head(c, head, look, uf, uface, ue, jaw, ears, white, lit)
	if s.wearing and f < 0.6 and b.st == "defeat" and s.ep == "sip":
		_cuia(c, p.pf)
	c.draw_set_transform(Vector2.ZERO)

func _cone(a: Vector2, e: Vector2, ra: float, rb: float) -> PackedVector2Array:
	var n := (e - a).orthogonal().normalized()
	return PackedVector2Array([a + n * ra, e + n * rb, e - n * rb, a - n * ra])

## Capsules [a, b, ra, rb] and tufts [p, q, r] painted as one shape: all the ink first, then all the colour, so no joint shows.
func _mass(c: CanvasItem, caps: Array, spikes: Array, col: Color, line := 3.0) -> void:
	if line > 0.0:
		_ink(c, caps, spikes, line)
	_fill(c, caps, spikes, col)

func _ink(c: CanvasItem, caps: Array, spikes: Array, line := 3.0) -> void:
	for k in caps:
		var a: Vector2 = k[0]
		var e: Vector2 = k[1]
		c.draw_circle(a, k[2] + line, Kit.INK)
		c.draw_circle(e, k[3] + line, Kit.INK)
		if a.distance_squared_to(e) > 0.25:
			c.draw_colored_polygon(_cone(a, e, k[2] + line, k[3] + line), Kit.INK)
	for t: PackedVector2Array in spikes:
		c.draw_colored_polygon(t, Kit.INK)
		c.draw_polyline(PackedVector2Array([t[0], t[1], t[2], t[0]]), Kit.INK, line * 2.0)

func _fill(c: CanvasItem, caps: Array, spikes: Array, col: Color) -> void:
	for k in caps:
		var a: Vector2 = k[0]
		var e: Vector2 = k[1]
		c.draw_circle(a, k[2], col)
		c.draw_circle(e, k[3], col)
		if a.distance_squared_to(e) > 0.25:
			c.draw_colored_polygon(_cone(a, e, k[2], k[3]), col)
	for t: PackedVector2Array in spikes:
		c.draw_colored_polygon(t, col)

## Tufts of fur along one side of a chain of points: side 1 or -1, lean < 0 bends them toward the start of the chain.
func _spikes(chain: Array, radii: Array, side: float, n: int, long: float, lean: float) -> Array:
	var out := []
	var segs := chain.size() - 1
	for i in n:
		var u := (i + 0.5) / n * segs
		var j := mini(int(u), segs - 1)
		var v := u - j
		var a: Vector2 = chain[j]
		var e: Vector2 = chain[j + 1]
		var along := (e - a).normalized()
		var nrm := along.orthogonal() * side
		var r: float = lerpf(radii[j], radii[j + 1], v)
		var base := a.lerp(e, v) + nrm * (r - 4.0)
		var l := long * (0.75 + 0.5 * Kit.noise(i * 13 + n))
		var tip := base + (nrm + along * lean).normalized() * (l + 4.0)
		if along.length_squared() > 0.5:
			out.append(PackedVector2Array([base - along * 6.5, tip, base + along * 6.5]))
	return out

## A leg is a list of shapes [caps, spikes, colour], so that the near legs can melt into the body: their ink goes under it.
func _hind(hip: Vector2, foot: Vector2, ul: float, uf: float, col: Color, foot_col: Color) -> Dictionary:
	var hock := foot + Vector2(-4, -10).lerp(Vector2(-12, -30), ul)
	var knee := Kit.joint(hip, hock, lerpf(44.0, 40.0, ul), lerpf(42.0, 30.0, ul), 1)
	var toe := foot + Vector2(lerpf(7.0, 6.0, ul), -4)
	var thigh := lerpf(9.0, 20.0, ul)
	var caps := [[hip, knee, thigh, lerpf(7.0, 10.0, ul)], [knee, hock, lerpf(7.0, 8.0, ul), lerpf(5.0, 6.0, ul)]]
	var spikes := []
	if uf > 0.1:
		spikes.append_array(_spikes([hip, knee], [thigh, 10.0], -1.0, 3, 10.0 * uf, 0.5))
		spikes.append_array(_spikes([knee, hock], [8.0, 6.0], -1.0, 2, 8.0 * uf, 0.4))
	var parts := []
	if ul > 0.5:
		caps.append([hock, toe, 6.0, 7.0])
		parts.append([caps, spikes, col])
	else:
		parts.append([caps, spikes, col])
		parts.append([[[hock, toe, 4.0, 5.0]], [], foot_col])
	return {"parts": parts, "toe": toe, "ul": ul, "tear": [knee, hock] if ul < 0.6 else [], "col": col, "shade": [hip, knee, thigh]}

func _front(sh: Vector2, paw: Vector2, ua: float, uf: float, col: Color) -> Dictionary:
	var wrist := paw + Vector2(lerpf(-2.0, 2.0, ua), lerpf(-8.0, -14.0, ua))
	var elbow := Kit.joint(sh, wrist, lerpf(30.0, 38.0, ua), lerpf(28.0, 33.0, ua), -1)
	var toe := paw + Vector2(lerpf(2.0, 7.0, ua), -5)
	var top := lerpf(7.0, 13.0, ua)
	var caps := [[sh, elbow, top, lerpf(6.0, 8.0, ua)], [elbow, wrist, lerpf(6.0, 8.0, ua), lerpf(5.0, 6.0, ua)], [wrist, toe, lerpf(5.0, 6.0, ua), lerpf(6.0, 7.0, ua)]]
	var spikes := []
	if uf > 0.1:
		spikes.append_array(_spikes([sh, elbow], [12.0, 9.0], 1.0, 2, 9.0 * uf, 0.6))
		spikes.append_array(_spikes([elbow, wrist], [8.0, 6.0], 1.0, 2, 8.0 * uf, 0.3))
	return {"parts": [[caps, spikes, col]], "toe": toe, "ul": ua, "tear": [], "col": col, "shade": [sh, elbow, top]}

func _leg_ink(c: CanvasItem, leg: Dictionary) -> void:
	for part in leg.parts:
		_ink(c, part[0], part[1])

func _leg_fill(c: CanvasItem, leg: Dictionary, white: bool) -> void:
	for part in leg.parts:
		_fill(c, part[0], part[1], part[2])
	var col: Color = leg.col
	if not white:
		var sh: Array = leg.shade       # a darker stroke on the front of the thigh, so the leg still reads inside the body
		var a: Vector2 = sh[0]
		var e: Vector2 = sh[1]
		var r: float = sh[2]
		var n := (e - a).orthogonal().normalized()
		if n.x < 0.0:
			n = -n
		c.draw_line(a + n * r * 0.75 + (e - a) * 0.2, e + n * 4.0, col.darkened(0.3), 3)
	if leg.tear.size() == 2 and not white:      # torn trouser ends
		var q0: Vector2 = leg.tear[0]
		var q1: Vector2 = leg.tear[1]
		for i in 3:
			var q := q0.lerp(q1, 0.7) + Vector2(-6 + i * 6, 0)
			c.draw_line(q, q + Vector2(-2 + i * 2, 8), col.darkened(0.35), 3)
	_claws(c, leg.toe, leg.ul)

func _leg(c: CanvasItem, leg: Dictionary, white: bool) -> void:
	_leg_ink(c, leg)
	_leg_fill(c, leg, white)

func _claws(c: CanvasItem, toe: Vector2, u: float) -> void:
	if u < 0.4:
		return
	for i in 3:
		var q := toe + Vector2(4 + i * 1.5, 3 - i * 3)
		c.draw_line(q, q + Vector2(5, 2), Kit.INK, 3.5)
		c.draw_line(q, q + Vector2(5, 2), Color("eee4d0"), 1.8)

func _tail(c: CanvasItem, root: Vector2, a: float, ut: float, uf: float, col: Color, white: bool, b: Dictionary) -> void:
	var long := 80.0 * ut
	if long < 3.0:
		return
	var lag := sin(s.t * 0.11 - 0.8) * 0.22
	if b.st == "run" and b.t > 42:
		lag *= 0.4
	var mid := root + Vector2(cos(a), sin(a)) * long * 0.5
	var a2 := a + lag - 0.25
	var tip := mid + Vector2(cos(a2), sin(a2)) * long * 0.55
	var fat := 5.0 + 10.0 * ut * uf
	var chain := [root, mid, tip]
	var radii := [4.0 + 3.0 * ut, fat, 3.0]
	var spikes := []
	if uf > 0.1:
		spikes.append_array(_spikes(chain, radii, 1.0, 6, 9.0 * uf, 0.8))
		spikes.append_array(_spikes(chain, radii, -1.0, 6, 9.0 * uf, 0.8))
	_mass(c, [[root, mid, radii[0], fat], [mid, tip, fat, 3.0]], spikes, col)
	if not white and ut > 0.3:
		var end := mid.lerp(tip, 0.55)
		_mass(c, [[end, tip, fat * 0.5, 2.0]], [], col.lightened(0.22), 0.0)

const HEAD_MAN := [Vector2(-15, 0), Vector2(-11, 10), Vector2(0, 15), Vector2(11, 10), Vector2(15, 3), Vector2(16, 0), Vector2(20, -4),
	Vector2(15, -6), Vector2(14, -11), Vector2(6, -15), Vector2(-4, -13), Vector2(-13, -7)]
const HEAD_WOLF := [Vector2(-18, 2), Vector2(-12, 16), Vector2(2, 19), Vector2(16, 11), Vector2(30, 6), Vector2(44, 4), Vector2(49, -1),
	Vector2(43, -6), Vector2(24, -9), Vector2(8, -17), Vector2(-5, -24), Vector2(-17, -13)]

## The head is one outline that slides from a man's head to a wolf's: x along the look, y up.
func _head(c: CanvasItem, at: Vector2, look: float, uf: float, uface: float, ue: float, jaw: float, ears: float, white: bool, lit: float) -> void:
	var d := Vector2(cos(look), sin(look))
	var up := Vector2(d.y, -d.x)
	var skin := SKIN.lerp(FUR, uf)
	if white:
		skin = Color.WHITE
	var poly := PackedVector2Array()
	for i in 12:
		var q: Vector2 = HEAD_MAN[i].lerp(HEAD_WOLF[i], uface)
		poly.append(at + d * q.x + up * q.y)
	if ue > 0.05:
		_ear(c, at + d * lerpf(-6.0, -10.0, uface) + up * lerpf(10.0, 15.0, uface), d, up, ue, ears, skin.darkened(0.3))
	if uface > 0.3 and jaw > 0.05:        # the lower jaw opens under the muzzle
		var pivot := Vector2(6, -9)
		var low := []
		for q in [Vector2(6, -7), Vector2(40, -7), Vector2(36, -13), Vector2(10, -17)]:
			var r: Vector2 = pivot + (q - pivot).rotated(-jaw * 0.6) * uface
			low.append(at + d * r.x + up * r.y)
		var lip := at + d * (42.0 * uface) + up * -5.0
		Kit.shape(c, PackedVector2Array([at + d * 6.0 + up * -8.0, lip, low[1]]), Color("3a1020") if not white else skin, 2.0)
		if not white:
			for i in 3:
				var q: Vector2 = (at + d * 6.0 + up * -6.0).lerp(lip, 0.4 + i * 0.22)
				c.draw_colored_polygon(PackedVector2Array([q - d * 2.0, q + d * 2.0, q - up * 6.0 * jaw]), Color("f4efe4"))
		Kit.shape(c, PackedVector2Array(low), skin.darkened(0.1), 2.5)
	Kit.shape(c, poly, skin, 3.0)
	if not white:
		c.draw_polyline(PackedVector2Array([poly[1].lerp(poly[2], 0.5), poly[2], poly[3]]), skin.lightened(0.2), 3)
	if uf < 0.85 and not white:            # the man's hair, messy, going into the fur
		var hair := HAIR.lerp(FUR, uf)
		var top := at + up * 11.0
		Kit.shape(c, PackedVector2Array([top - d * 18.0 - up * 4.0, top - d * 12.0 + up * 7.0, top - d * 2.0 + up * 5.0, top + d * 6.0 + up * 8.0,
			top + d * 13.0 + up * 0.0, top + d * 4.0 - up * 2.0, at - d * 14.0 - up * 5.0]), hair, 2.0)
	if uface > 0.3:
		Kit.disc(c, at + d * (45.0 * uface) + up * 1.0, 2.0 + 3.5 * uface, Kit.INK, 1.0)
	else:
		c.draw_line(at + d * 11.0 - up * 8.0, at + d * 14.0 - up * 9.0, Kit.INK, 2)
	var eye := at + d * lerpf(7.0, 10.0, uface) + up * lerpf(4.0, 8.0, uface)
	if white:
		pass
	elif uface > 0.5:
		c.draw_circle(eye, 7.0, Color(EYE, 0.08 + 0.12 * lit))
		Kit.disc(c, eye, 3.8, EYE, 2.0)
		c.draw_line(eye - up * 2.5, eye + up * 2.5, Kit.INK, 1.5)
		c.draw_line(eye + up * 5.0 - d * 6.0, eye + up * 4.0 + d * 4.0, Kit.INK, 3)
	else:
		Kit.disc(c, eye, 3.0, Color("f4f0e6"), 1.5)
		c.draw_circle(eye + d * 1.0, 1.5, Kit.INK)
		c.draw_arc(eye - up * 3.0, 4.0, 0.2, 2.6, 6, SKIN.darkened(0.35), 1.5)      # tired bags under the eye
		for i in 4:                   # stubble
			c.draw_circle(at + d * (5.0 + i * 3.0) - up * (11.0 + (i % 2) * 2.0), 1.0, HAIR)
	if ue > 0.05:
		_ear(c, at + d * lerpf(-1.0, -4.0, uface) + up * lerpf(11.0, 16.0, uface), d, up, ue, ears, skin)

func _ear(c: CanvasItem, base: Vector2, d: Vector2, up: Vector2, ue: float, flat: float, col: Color) -> void:
	var tall := lerpf(5.0, 24.0, ue)
	var tipd := (up * (1.0 - flat * 0.7) - d * (0.3 + flat * 0.8)).normalized()
	var tip := base + tipd * tall
	Kit.shape(c, PackedVector2Array([base - d * 8.0, tip, base + d * 6.0]), col, 2.5)
	if ue > 0.3:
		c.draw_colored_polygon(PackedVector2Array([base - d * 4.0, base + tipd * tall * 0.7, base + d * 2.0]), Color("8a5a62"))

## The striped poncho of the man: a pala off the shoulders, pointed in front, with a fringe.
func _poncho_worn(c: CanvasItem, hip: Vector2, sh: Vector2, white: bool) -> void:
	var down := (hip - sh).normalized()
	var side := Vector2(-down.y, down.x)
	var flap := sin(s.t * 0.09) * 3.0
	var hem := hip + down * 20.0
	var pts := PackedVector2Array([sh - side * 24.0 + down * 4.0, sh - down * 10.0 - side * 2.0, sh + side * 26.0 + down * 2.0,
		hem + side * (36.0 + flap), hem + down * 14.0 + side * 8.0, hem - side * (32.0 - flap)])
	Kit.shape(c, pts, Color.WHITE if white else STRIPE_A, 3.0)
	if white:
		return
	for i in 3:
		var k := 8.0 + i * 7.0
		var line := PackedVector2Array([pts[5] - down * k + side * 3.0, pts[4] - down * k, pts[3] - down * k - side * 3.0])
		c.draw_polyline(line, STRIPE_B if i != 1 else STRIPE_C, 4 if i != 1 else 3)
	for i in 12:
		var u := (i + 0.5) / 12.0
		var q := pts[5].lerp(pts[4], u * 2.0) if u < 0.5 else pts[4].lerp(pts[3], u * 2.0 - 1.0)
		c.draw_line(q, q + down * 8.0 + side * sin(s.t * 0.1 + i) * 2.0, STRIPE_B.darkened(0.15), 2)
	c.draw_line(pts[0].lerp(pts[1], 0.5), pts[1].lerp(pts[2], 0.5), STRIPE_C, 3)

## The poncho away from the man: flying after it rips, or dropped in a soft heap on the stones.
func _poncho_free(c: CanvasItem) -> void:
	var age: float = s.t - s.cloth_t
	var to: Vector2 = s.cloth
	var at := to
	var spin := 0.0
	var high := 0.0
	if age < 40.0:
		var u := age / 40.0
		var from: Vector2 = s.cloth_from
		at = Vector2(lerpf(from.x, to.x, Kit.ease_out(u)), lerpf(from.y + 120.0, to.y, u))
		high = 120.0 * (1.0 - u) + 60.0 * Kit.swell(u)
		spin = (1.0 - u) * 4.0
	var settle := clampf(age / 40.0, 0.0, 1.0)
	var flutter := 1.0 - settle
	Kit.shadow(c, at, 110.0, high)
	c.draw_set_transform(at - Vector2(0, high), spin * 0.6, Vector2(1.0, lerpf(1.3, 1.0, settle)))
	var heap := [Vector2(-60, 0), Vector2(-54, -10), Vector2(-36, -22), Vector2(-14, -28), Vector2(4, -22), Vector2(22, -30),
		Vector2(44, -20), Vector2(58, -8), Vector2(62, 0), Vector2(30, 5), Vector2(-28, 5)]
	var pts := PackedVector2Array()
	for i in heap.size():
		var q: Vector2 = heap[i]
		if i >= 2 and i <= 6:
			q.y += sin(s.t * 0.45 + i * 1.3) * 7.0 * flutter
		pts.append(q)
	Kit.shape(c, pts, STRIPE_A, 3.0)
	c.draw_colored_polygon(PackedVector2Array([pts[3], pts[4], pts[9], pts[10]]), STRIPE_A.darkened(0.18))      # the shaded fold
	for i in 2:          # stripes follow the heap
		var k := 0.72 - i * 0.24
		var line := PackedVector2Array()
		for j in range(1, 8):
			line.append(Vector2(pts[j].x * (0.6 + 0.4 * k), pts[j].y * k + 2.0))
		c.draw_polyline(line, STRIPE_B if i == 0 else STRIPE_C, 5 if i == 0 else 4)
	c.draw_polyline(PackedVector2Array([pts[4], pts[4] + Vector2(-6, 18)]), STRIPE_A.darkened(0.4), 3)
	c.draw_polyline(PackedVector2Array([pts[6], pts[6] + Vector2(-10, 14)]), STRIPE_A.darkened(0.4), 3)
	for i in 12:         # the fringe along the floor
		var q := Vector2(lerpf(-56.0, 58.0, i / 11.0), 4.0 - absf(i - 5.5) * 0.2)
		c.draw_line(q, q + Vector2(sin(s.t * 0.2 + i) * 2.0 * flutter, 7), STRIPE_B.darkened(0.15), 2)
	c.draw_set_transform(Vector2.ZERO)

func _cuia(c: CanvasItem, hand: Vector2) -> void:
	var at := hand + Vector2(4, -4)
	Kit.shape(c, PackedVector2Array([at + Vector2(-8, -10), at + Vector2(8, -10), at + Vector2(10, 2), at + Vector2(4, 10), at + Vector2(-4, 10), at + Vector2(-10, 2)]), Color("6e7b3a"), 2.0)
	c.draw_line(at + Vector2(-6, -8), at + Vector2(6, -8), Color("9fbf4a"), 3)
	c.draw_line(at + Vector2(2, -8), at + Vector2(-6, -24), Color("c9ccd6"), 2.5)

func _clod(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table()["dig"]
	var u := float(k.t - m.warn) / float(m.live)
	var z := 30.0 + 70.0 * sin(clampf(u * 1.6, 0.0, 1.0) * PI) * (1.0 - u * 0.4)
	Kit.shadow(c, Vector2(k.x, k.y), 34, z)
	var at := Vector2(k.x, k.y - z)
	var a: float = k.t * 0.3 + k.id
	var pts := PackedVector2Array()
	for i in 7:
		var aa := a + TAU * i / 7.0
		pts.append(at + Vector2(cos(aa), sin(aa)) * (11.0 + 5.0 * Kit.noise(k.id * 7 + i)))
	Kit.shape(c, pts, EARTH, 2.5)
	Kit.shape(c, PackedVector2Array([at + Vector2(-3, -7), at + Vector2(7, -6), at + Vector2(8, 1), at + Vector2(-2, 2)]), STONE, 2.0)
	c.draw_circle(at + Vector2(-5, 3), 2.0, EARTH.lightened(0.2))

func _rings(c: CanvasItem, b: Dictionary) -> void:
	for k in s.strikes:
		if k.name != "howl":
			continue
		var m: Dictionary = table()["howl"]
		if k.t <= m.warn:
			continue
		var u := float(k.t - m.warn) / float(m.live)
		for i in 3:
			var v := clampf(u * 1.3 - i * 0.18, 0.0, 1.0)
			if v <= 0.0 or v >= 1.0:
				continue
			c.draw_set_transform(Vector2(k.x, k.y), 0.0, Vector2(1.0, 0.36))
			c.draw_arc(Vector2.ZERO, 30.0 + v * m.wide * 0.5, 0, TAU, 40, Color(Kit.INK, 0.5 * (1.0 - v)), 9)
			c.draw_arc(Vector2.ZERO, 30.0 + v * m.wide * 0.5, 0, TAU, 40, Color(_moon_col(), 0.85 * (1.0 - v)), 5)
			c.draw_set_transform(Vector2.ZERO)
	# the howl as arcs from the muzzle to the sky
	var t: float = b.t
	var howling: bool = (b.st == "howl" and t > 44 and t < 92) or (b.st == "phase" and t > 20 and t < 66) or (b.st == "intro" and s.t > 90 and s.t < 124) or (b.st == "gloat" and t > 24 and t < 110 and float(s.end_form) > 0.6)
	if howling:
		var mouth := Vector2(b.x + s.face * 80.0, b.y - 196.0)
		for i in 3:
			var v := fposmod(t * 0.04 + i / 3.0, 1.0)
			c.draw_arc(mouth + Vector2(s.face * 10.0, -40.0 * v), 16.0 + 40.0 * v, -PI * 0.5 - 0.7, -PI * 0.5 + 0.7, 10, Color(_moon_col(), 0.8 * (1.0 - v)), 4)

func _effects(c: CanvasItem, b: Dictionary) -> void:
	for e in s.fx:
		var age: float = s.t - int(e[3])
		var at := Vector2(e[1], e[2])
		match e[0]:
			"dust":
				for i in 7:
					var a := PI + PI * i / 6.0
					var q := at + Vector2(cos(a) * (20.0 + age * 2.2), sin(a) * 5.0 - age * 0.6)
					c.draw_circle(q, (12.0 - age * 0.25) * (0.7 + 0.5 * Kit.noise(i + int(e[3]))), Color(0.6, 0.58, 0.7, 0.5 * (1.0 - age / 40.0)))
			"spark":
				if age < 10.0:
					for i in 5:
						var a := -PI * 0.5 + (Kit.noise(i + int(e[3])) - 0.5) * 2.4
						var q := at + Vector2(cos(a), sin(a)) * age * 4.0
						c.draw_line(q, q + Vector2(cos(a), sin(a)) * 6.0, Color("ffe9a0"), 2)
			"tuft":
				_tuft(c, at + Vector2(sin(age * 0.2) * 10.0, -110.0 + minf(age * 3.0, 110.0)), int(e[3]), FUR)
	# earth sprays behind him while he digs
	if b.st == "dig" and b.t > 6 and b.t < 48:
		for i in 6:
			var age := fposmod(b.t * 1.0 + i * 5.0, 18.0)
			var back := -float(b.dir)
			var q := Vector2(b.x + back * (50.0 + age * 5.0), b.y - 20.0 - age * 6.0 + age * age * 0.32)
			c.draw_circle(q, 4.0 + Kit.noise(i) * 3.0, EARTH)
	# fur in the defeat: tufts pop from the body and drift down, then the morning wind takes them
	if b.st == "defeat":
		var count := int(8 + 24 * float(s.end_form))
		for i in count:
			var born := 30.0 + i * (90.0 / count)
			var age: float = s.over_t - born
			if age < 0.0 or age > 220.0:
				continue
			var from := Vector2(b.x + (Kit.noise(i * 3) - 0.5) * 130.0, b.y - 40.0 - Kit.noise(i * 5) * 80.0)
			var fall := minf(age * 1.3, b.y - from.y + Kit.noise(i) * 20.0)
			var drift := maxf(age - 110.0, 0.0) * 2.4
			_tuft(c, from + Vector2(sin(age * 0.12 + i) * 12.0 - drift, fall), i, FUR.lerp(FUR_LIGHT, Kit.noise(i * 9)))

func _tuft(c: CanvasItem, at: Vector2, n: int, col: Color) -> void:
	for j in 3:
		var a := -1.2 + j * 0.5 + Kit.noise(n + j) * 0.4
		c.draw_line(at, at + Vector2(cos(a), sin(a)) * 10.0, Kit.INK, 5)
	for j in 3:
		var a := -1.2 + j * 0.5 + Kit.noise(n + j) * 0.4
		c.draw_line(at, at + Vector2(cos(a), sin(a)) * 9.0, col, 3)

func _sunrise(c: CanvasItem, day: float) -> void:
	var sun := Vector2(48, 206)
	for i in 6:
		c.draw_circle(sun, 40.0 + i * 46.0, Color(1.0, 0.8, 0.45, 0.07 * day))
	for i in 7:
		var a := -0.2 - i * 0.22 + sin(s.t * 0.01 + i) * 0.03
		var d := Vector2(cos(a), sin(a))
		var side := Vector2(-d.y, d.x)
		c.draw_colored_polygon(PackedVector2Array([sun, sun + d * 900.0 + side * 40.0, sun + d * 900.0 - side * 40.0]), Color(1.0, 0.86, 0.55, 0.06 * day))
