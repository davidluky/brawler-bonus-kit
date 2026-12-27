extends "res://kit/boss.gd"
## LOIRA, the Blonde in the Mirror, on the street under the arches of Lapa, Rio. STORYBOARD
## Who she is: the ghost of the school bathroom mirror. A tall pale girl in an old pale school dress with a navy sailor collar
## and tie, white socks and black shoes, very long platinum hair with a navy bow, cotton in her nose, and a comb she never puts
## down. She floats a hand above the floor and is very offended to be woken. Standing mirrors (cream frames with blue tile dots
## and a sprig of bougainvillea, like the arches behind) line the street, and she walks from one to another.
## 0.0-0.6 s  Four mirrors rise out of the street, one after the other, and wobble to a stop.
## 0.5-1.2 s  Three knocks on the middle one: the glass ripples, fogs, and clears on her, combing her hair.
## 1.2-1.6 s  She steps out of the glass (the hair arrives late), floats down onto the street.
## 1.6-2.2 s  A huge yawn with both arms up, then hands on hips, nose up: "Hmph!"
## Fight      Every attack is told by the body first, never by the floor alone:
##   slam     one arm goes up high for 38 ticks while a green school stall door rises out of the floor and wobbles; the arm chops
##            down and the door falls flat (step out of its length)
##   puddle   she twists her long hair like a towel; water runs along the floor from her to you and spreads; then she flips
##            her hair back and the puddle surges (step out). It stays a while, and you skate on it.
##   reach    (in the glass) the arm pulls back and trembles for 30 ticks, the glass darkens; the arm shoots out of the real
##            mirror along its lane, long and rubbery (guard, or leave the lane). The false ones only press a palm on the glass.
##   swap     (in the glass) she and one reflection press their hands on the glass and both glasses glow; then they change
##            places, gliding low across the street past each other (jump, or stand aside)
##   paper    (phase 2) both arms up: two rolls of toilet paper peek in at both ends of the street; she claps and they race
##            towards each other at knee height, unrolling (jump, or change lane)
##   corridor (phase 3) every image pulls both arms back and the hair stands out; then arms come out of every mirror on both
##            sides along the back and the front rows (stay in the corridor between the rows, or guard)
## Weakness   In the glass all the mirrors show her, exact. Only the real one moves her hair the right way round: it hangs and
##            follows her comb. In every false reflection the hair floats UP. Hit the real mirror: it cracks, she is thrown
##            out of it solid, lands on her bottom with a thud, and sits dazed (the cotton balls from her nose circle her head)
##            taking double. Hit a false one: it goes "tink" and the reflection giggles at you behind its hand.
## Phases     1 (stroll): she floats along the street, two attacks, then a long, slow spell in the glass.
##            2 (hide and seek, at 2/3): she stamps, the mirrors hop to new places and a fifth rises. Short visits to the
##              street, quick hops from glass to glass; the paper storm arrives.
##            3 (the corridor, at 1/3): six mirrors line up in a back row and a front row. Bursts of three fast moves, then a
##              long calm combing pause (the moment to read the hair); the corridor arrives.
## Defeat     The school bell rings on top of the last mirror ("trrrrim"). Her books pop out and fall. The other mirrors sink. She
##            sighs, picks up her books, hugs them, nose up, and floats to the last mirror. It swings open like a door, she
##            climbs in and walks away down a school corridor, and the mirror slams shut. Her hand waves once in the glass.
## If she wins she laughs behind her hand. No blood anywhere: glass sparkles, water, paper and cotton.
const DRESS := Color("eef2f8")
const DRESS_SH := Color("aab7d4")
const NAVY := Color("2b3a78")
const SKIN := Color("e7e4f2")
const SKIN_SOLID := Color("f4dcd2")
const HAIR := Color("f7dc72")
const HAIR_SH := Color("cf9f3a")
const HAIR_HI := Color("fff3bd")
const SOCK := Color("fbfbff")
const SHOE := Color("2a2236")
const FRAME := Color("f3e7d4")
const FRAME_SH := Color("c2ab8e")
const TILE := Color("2f63b8")
const FLOWER := Color("d93596")
const LEAF := Color("3f8f4a")
const SKY := Color("9fd0f6")
const STREET := Color("8a68a8")
const WATER := Color("8fc4ee")
const DOOR := Color("8cc8a4")
const BRASS := Color("e5b143")
const COMB := Color("b8743a")
const BOOKS := [Color("d8483f"), Color("3f8a5a"), Color("3d5fb8")]
const SLOTS := [
	[Vector2(140, 372), Vector2(370, 466), Vector2(610, 368), Vector2(845, 452), Vector2(880, 378), Vector2(600, 368)],
	[Vector2(110, 372), Vector2(320, 466), Vector2(520, 372), Vector2(720, 466), Vector2(880, 378), Vector2(600, 368)],
	[Vector2(120, 368), Vector2(240, 482), Vector2(360, 368), Vector2(720, 482), Vector2(840, 368), Vector2(600, 368)]]
const COUNT := [4, 5, 6]

func info() -> Dictionary:
	return {"kind": "boss", "title": "The Blonde in the Mirror", "city": "rio", "seconds": 99, "intro": 130, "outro": 252}

func start() -> void:
	s.boss = {"x": 610.0, "y": 404.0, "half": 34.0, "tall": 190.0, "hp": 315 if s.players == 1 else 790, "z": 0.0}
	s.mirrors = []
	for i in 6:
		var p: Vector2 = SLOTS[0][i]
		s.mirrors.append({"x": p.x, "y": p.y, "fx": p.x, "fy": p.y, "up": 1.0 if i < 4 else 0.0, "crack": 0, "wob": 0, "laugh": 0, "hop": 0.0, "rip": -100})
	s.inside = false
	s.real = 2
	s.target = 2
	s.queue = []
	s.rest = 40
	s.turn = 0
	s.stop = 0
	s.broken = false      # the real mirror was hit on this tick: she is thrown out after both blows
	s.sulk = false        # a third was lost in her weakness: the change of mood waits for its end
	s.side = 1
	s.aims = []
	s.hit_at = -100
	s.hit_at_glass = false
	s.hit_x = 0.0
	s.hit_y = 0.0
	s.puddles = []
	s.doors = []
	s.from_st = "intro"
	s.from_t = 130

func moves() -> Dictionary:
	return {
		"slam": {"warn": 40, "live": 8, "wide": 190, "deep": 54, "damage": 15, "guard": false, "jump": false},
		"puddle": {"warn": 42, "live": 10, "wide": 150, "deep": 62, "damage": 12, "guard": false, "jump": false},
		"reach": {"warn": 34, "live": 12, "wide": 270, "deep": 44, "damage": 12, "guard": true, "jump": false},
		"swap": {"warn": 30, "live": 26, "wide": 80, "deep": 48, "damage": 11, "guard": false, "jump": true},
		"paper": {"warn": 40, "live": 92, "wide": 70, "deep": 40, "damage": 11, "guard": false, "jump": true},
		"corridor": {"warn": 44, "live": 12, "wide": 300, "deep": 44, "damage": 15, "guard": true, "jump": false},
	}

func poses() -> Array:
	return [["intro", "seen in the glass combing, steps out of the mirror, floats down, a big yawn with both arms up, hands on hips, nose up: Hmph!, 130 ticks"],
		["idle", "floats a hand above the floor, combing her long hair from the crown down, the other hand on the hip, loop of 96 ticks"],
		["walk", "the same, leaning forward, gliding; dress and hair trail behind"],
		["step_in", "glides into a mirror, shrinking into the glass, 22 ticks; step_out is the same backwards"],
		["glass", "half figure inside a mirror, combing; the real one's hair hangs, a reflection's hair floats up"],
		["slam", "one arm up high for 38 ticks, leaning back; chops down in 5, recovers 30"],
		["puddle", "gathers the hair in front and wrings it like a towel for 40 ticks, then flips it back over the shoulder"],
		["reach", "in the glass: arm pulled back trembling 34 ticks, shoots out of the mirror long and rubbery, 12, back in 24"],
		["swap", "in the glass: both palms on the glass 30 ticks; then glides low across the street like a diver, hair streaming, 26"],
		["paper", "both arms up wide 36 ticks, then a clap in front"],
		["corridor", "in the glass: both arms back, head back, hair standing out 44 ticks; then both arms out sideways"],
		["thrown", "flies out of the cracked mirror tumbling, arms and legs flailing, lands on her bottom with a squash, 36 ticks"],
		["dazed", "sits on the street, legs out, hair in a puddle around her, eyes in spirals, two cotton balls circle her head; gets up and stuffs them back in her nose, 122 ticks"],
		["giggle", "a reflection hit by mistake: hand over the mouth, shoulders shaking, eyes shut, 54 ticks"],
		["phase", "stamps one foot, fists down, shoulders up, hair flares out: Hmph!, 72 ticks"],
		["laugh", "she won: hand over the mouth, shoulders shaking"],
		["defeat", "books pop out; the school bell rings; she looks up, sighs, picks up three books in two bends, hugs them nose up, floats to the last mirror, climbs into it and walks away; it closes like a door, her hand waves in the glass, 252 ticks"]]

# ---------------------------------------------------------------- behaviour

func step(inputs: Array) -> void:
	super(inputs)
	if s.t < intro_ticks():
		if s.t in [28, 42, 56]:
			play("knock")
		elif s.t == 72:
			play("ripple")
		elif s.t == 98:
			play("yawn")
		elif s.t == 116:
			play("hmph")
	elif s.over == "win":
		for m in s.mirrors:            # a mirror hit by the last blow comes to rest
			m.wob = maxi(m.wob - 1, 0)
		s.inside = false
		var t: int = s.over_t
		_make_room(t)
		if t == 1:
			play("crack")
		elif t == 12:
			play("bell")
		elif t == 24 or t == 30:
			play("plop")
		elif t == 78:
			play("sigh")
		elif t == 150:
			play("creak")
		elif t == 220:
			play("slam")
	elif s.over != "" and s.over_t == 2:
		play("giggle")

## At the end each hero hops aside to a place of their own, clear of her and of the mirror she leaves by,
## so nobody stands inside her or inside another hero while she picks up her books.
func _make_room(t: int) -> void:
	if t < 4 or t > 70:
		return
	var b: Dictionary = s.boss
	var mx: float = s.mirrors[_last_mirror()].x
	var lo := minf(b.x, mx) - 150.0
	var hi := maxf(b.x, mx) + 150.0
	var mid := (lo + hi) * 0.5
	var used := {-1: 0, 1: 0}
	for h in s.heroes:
		if h.st != "cheer":
			continue
		var side := -1 if h.x < mid else 1
		if (side < 0 and lo - 110.0 < 60.0) or (side > 0 and hi + 110.0 > 900.0):
			side = -side
		var n: int = used[side]
		used[side] = n + 1
		var goal := (lo - n * 120.0) if side < 0 else (hi + n * 120.0)
		goal = clampf(goal, 60.0, 900.0)
		var hop := absf(sin(float(h.t) * 0.13))
		var gap: float = goal - h.x
		h.x += clampf(gap * 0.12, -5.0, 5.0) * hop
		h.y = clampf(h.y + (440.0 + n * 26.0 - h.y) * 0.05 * hop, 380.0, 480.0)
		h.dir = 1 if b.x > h.x else -1

func boss_tick() -> void:
	var b: Dictionary = s.boss
	if s.stop > 0:
		s.stop -= 1
		b.t -= 1
		for k in s.strikes:
			if k.t < table()[k.name].warn:
				k.t -= 1
		return
	_mirrors_tick()
	_floor_tick()
	var h := nearest_hero()
	var speed: float = [1.3, 1.8, 2.3][s.phase - 1]
	match b.st:
		"idle":
			b.dir = 1 if h.x > b.x else -1
			var want := clampf(h.x - b.dir * 150.0, 90.0, 870.0)
			b.x = move_toward(b.x, want, speed)
			b.y = move_toward(b.y, h.y, speed * 0.6)
			if b.t >= s.rest:
				_next()
		"glass":
			b.dir = 1 if h.x > b.x else -1
			if b.t >= s.rest:
				_next()
		"go_in":
			var m: Dictionary = s.mirrors[s.target]
			var to := Vector2(m.x, minf(m.y + 22.0, 490.0))
			if absf(to.x - b.x) > 4.0:
				b.dir = 1 if to.x > b.x else -1
			var at := Vector2(b.x, b.y).move_toward(to, speed * 2.2)
			b.x = at.x
			b.y = at.y
			if at.distance_to(to) < 1.0 or b.t > 110:
				_go("step_in")
				m.rip = s.t + 14
				play("ripple")
		"step_in":
			if b.t >= 22:
				var m: Dictionary = s.mirrors[s.target]
				s.inside = true
				s.real = s.target
				b.x = m.x
				b.y = m.y
				b.half = 30.0
				b.tall = 160.0
				_rest()
		"step_out":
			if b.t >= 22:
				_rest()
		"slam":
			if b.t == 4:
				play("creak")
			if b.t == 41:
				play("slam")
			if b.t == 48 and not s.aims.is_empty():
				var a: Vector2 = s.aims[0]
				s.doors.append({"x": a.x - s.side * 90.0, "y": a.y, "side": s.side, "t": 0})
			if b.t >= 76:
				_rest()
		"puddle":
			if b.t == 6:
				play("drip")
			if b.t == 42:
				play("splash")
			if b.t == 52:
				for a: Vector2 in s.aims:
					s.puddles.append({"x": a.x, "y": a.y, "t": 0})
			if b.t >= 76:
				_rest()
		"paper":
			if b.t == 38:
				play("clap")
			if b.t == 42:
				play("paper")
			if b.t >= 72:
				_rest()
		"reach":
			if b.t == 34:
				play("whoosh")
			if b.t >= 72:
				_rest()
		"corridor":
			if b.t == 44:
				play("whoosh")
			if b.t >= 86:
				_rest()
		"swap":
			if b.t == 30:
				play("whoosh")
				b.z = 999.0
			if b.t == 56:
				var m: Dictionary = s.mirrors[s.target]
				s.real = s.target
				b.x = m.x
				b.y = m.y
				b.z = 0.0
				m.rip = s.t
				play("ripple")
			if b.t >= 64:
				_rest()
		"thrown":
			if b.t == 16:
				b.z = 0.0
			if b.t == 20:
				play("thud")
			if b.t >= 36:
				_go("dazed")
		"dazed":
			if b.t == 104:
				play("hmph")
			if b.t >= 122:
				b.half = 34.0
				b.tall = 190.0
				s.queue = []
				if s.sulk:
					s.sulk = false
					_new_mood()
				else:
					_rest()
		"phase":
			var u := Kit.ease_io(Kit.span(b.t, 16, 52))
			for i in 6:
				var m: Dictionary = s.mirrors[i]
				var to: Vector2 = SLOTS[s.phase - 1][i]
				var moving: bool = absf(m.fx - to.x) + absf(m.fy - to.y) > 1.0
				m.x = lerpf(m.fx, to.x, u)
				m.y = lerpf(m.fy, to.y, u)
				m.hop = absf(sin(u * PI * 3.0)) * 14.0 if moving else 0.0
				if i < COUNT[s.phase - 1] and b.t > 20:
					m.up = move_toward(m.up, 1.0, 0.05)
			if b.t == 16:
				play("stomp")
			if b.t >= 72:
				s.queue = []
				_rest()

func _go(state: String) -> void:
	s.from_st = s.boss.st
	s.from_t = s.boss.t
	go(state)

func _rest() -> void:
	var p: int = s.phase - 1
	if s.inside:
		_go("glass")
		s.rest = [60, 34, 14][p]
	else:
		_go("idle")
		s.rest = [52, 38, 30][p]

func _intact(i: int) -> bool:
	var m: Dictionary = s.mirrors[i]
	return m.up > 0.9 and m.crack == 0

func _pick_mirror(not_i: int, nearest: bool) -> int:
	var b: Dictionary = s.boss
	var list := []
	for i in 6:
		if i != not_i and _intact(i):
			list.append(i)
	if list.is_empty():
		return -1
	if nearest:
		var best: int = list[0]
		for i: int in list:
			var m: Dictionary = s.mirrors[i]
			var n: Dictionary = s.mirrors[best]
			if absf(m.x - b.x) + absf(m.y - b.y) < absf(n.x - b.x) + absf(n.y - b.y):
				best = i
		return best
	return list[rand_int(0, list.size() - 1)]

func _refill() -> void:
	s.turn += 1
	var p: int = s.phase
	var q: Array = []
	if not s.inside:
		if p == 1:
			q = ["slam", "puddle", "enter"] if s.turn % 2 == 0 else ["puddle", "slam", "enter"]
		elif p == 2:
			q = [["paper", "enter"], ["puddle", "enter"], ["slam", "paper", "enter"]][s.turn % 3]
		else:
			q = [["paper", "puddle", "enter"], ["slam", "enter"]][s.turn % 2]
	else:
		if p == 1:
			q = ["reach", "swap", "reach", "exit"]
		elif p == 2:
			q = ["swap", "reach", "swap", "swap", "reach", "exit"]
		else:
			q = ["swap", "swap", "corridor", "calm", "reach", "swap", "corridor", "calm", "exit"]
	s.queue = q.duplicate()

func _next() -> void:
	var b: Dictionary = s.boss
	if s.queue.is_empty():
		_refill()
	var a: String = s.queue.pop_front()
	var h := nearest_hero()
	s.aims = []
	match a:
		"enter":
			s.target = _pick_mirror(-1, s.phase == 1)
			if s.target < 0:
				s.queue = []
				_rest()
				return
			_go("go_in")
		"exit":
			var m: Dictionary = s.mirrors[s.real]
			s.inside = false
			b.x = m.x
			b.y = minf(m.y + 40.0, 488.0)
			b.half = 34.0
			b.tall = 190.0
			m.rip = s.t
			_go("step_out")
			play("ripple")
		"calm":
			_go("glass")
			s.rest = 96
		"slam":
			s.side = 1 if h.x >= b.x else -1
			b.dir = s.side
			var at := Vector2(clampf(h.x + s.side * 45.0, 70.0, 890.0), h.y)
			s.aims = [at]
			strike("slam", at.x, at.y)
			s.strikes.back()["side"] = s.side
			_go("slam")
		"puddle":
			for one in s.heroes:
				if one.st != "down" and (s.phase > 1 or one == h):
					s.aims.append(Vector2(one.x, one.y))
					strike("puddle", one.x, one.y)
			_go("puddle")
		"paper":
			strike("paper", 30.0, h.y, 10.0)
			s.strikes.back()["from"] = 30.0
			strike("paper", 930.0, h.y, -10.0)
			s.strikes.back()["from"] = 930.0
			_go("paper")
		"reach":
			var m: Dictionary = s.mirrors[s.real]
			s.side = 1 if h.x >= m.x else -1
			b.dir = s.side
			strike("reach", m.x + s.side * 165.0, m.y)
			_go("reach")
		"swap":
			var j := _pick_mirror(s.real, false)
			if j < 0:
				_rest()
				return
			s.target = j
			var m: Dictionary = s.mirrors[s.real]
			var n: Dictionary = s.mirrors[j]
			var vx: float = (n.x - m.x) / 26.0
			var vy: float = (n.y - m.y) / 26.0
			b.dir = 1 if n.x > m.x else -1
			strike("swap", m.x, m.y, vx, vy)
			s.strikes.back()["real"] = true
			strike("swap", n.x, n.y, -vx, -vy)
			s.strikes.back()["real"] = false
			_go("swap")
		"corridor":
			for i in 6:
				if _intact(i):
					var m: Dictionary = s.mirrors[i]
					strike("corridor", m.x, m.y)
			_go("corridor")

func _mirrors_tick() -> void:
	for i in 6:
		var m: Dictionary = s.mirrors[i]
		m.wob = maxi(m.wob - 1, 0)
		m.laugh = maxi(m.laugh - 1, 0)
		if m.crack > 0:
			m.crack += 1
			if m.crack > 420:
				m.crack = 0
		if m.up < 0.5 or (s.inside and i == s.real):
			continue
		for h in s.heroes:
			var kind := Hero.touches(h, m, m.x, m.y, 30.0, 0.0, 160.0)
			if kind != "":
				m.wob = 26
				play("tink")
				if s.inside and m.crack == 0 and m.laugh == 0:
					m.laugh = 54
					play("giggle")

func _floor_tick() -> void:
	for p in s.puddles:
		p.t += 1
	s.puddles = s.puddles.filter(func(p): return p.t < 170)
	for d in s.doors:
		d.t += 1
	s.doors = s.doors.filter(func(d): return d.t < 44)
	for h in s.heroes:
		if h.st != "walk":
			continue
		for p in s.puddles:
			var dx: float = (h.x - p.x) / 72.0
			var dy: float = (h.y - p.y) / 24.0
			if dx * dx + dy * dy < 1.0:
				h.x = clampf(h.x + h.dir * 1.8, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
				break

func boss_hurt(_kind: String, damage: int, _hero: Dictionary) -> int:
	var b: Dictionary = s.boss
	if b.st in ["phase", "intro"] or b.z > 100.0:
		return 0
	s.hit_at = s.t
	if s.inside:
		s.broken = true              # she stays in the glass until both heroes were looked at
		return damage * 2
	s.hit_at_glass = false
	s.hit_x = b.x
	s.hit_y = b.y - (70.0 if b.st in ["thrown", "dazed"] else 130.0)
	s.stop = 3
	if b.st in ["thrown", "dazed"]:
		return damage * 2
	return damage

func _blows() -> void:
	super()
	if s.broken:
		s.broken = false
		_throw_out()

## The mirror cracks and she falls out of it.
func _throw_out() -> void:
	var b: Dictionary = s.boss
	if s.inside:
		var m: Dictionary = s.mirrors[s.real]
		m.crack = 1
		m.wob = 30
		s.hit_at_glass = true
		s.hit_x = m.x
		s.hit_y = m.y - 104.0
		s.strikes = s.strikes.filter(func(k): return not k.name in ["reach", "corridor", "swap"])
		s.inside = false
		b.x = m.x
		b.y = minf(m.y + 36.0, 488.0)
		b.z = 999.0
		b.half = 40.0
		b.tall = 112.0
		s.queue = []
		_go("thrown")
		s.stop = 5
		play("crack")

func phase_changed(_phase: int) -> void:
	if s.broken or s.boss.st in ["thrown", "dazed"]:
		s.sulk = true
		return
	_new_mood()

func _new_mood() -> void:
	var b: Dictionary = s.boss
	s.strikes.clear()
	if s.inside:
		var m: Dictionary = s.mirrors[s.real]
		s.inside = false
		b.x = m.x
		b.y = minf(m.y + 40.0, 488.0)
	b.z = 0.0
	b.half = 34.0
	b.tall = 190.0
	for m in s.mirrors:
		m.fx = m.x
		m.fy = m.y
		m.crack = 0
	s.queue = []
	_go("phase")
	play("hmph")

func bot_goal(_p: int) -> Dictionary:
	var b: Dictionary = s.boss
	var ok: bool = not b.st in ["phase", "step_in"] and b.z < 100.0
	return {"x": b.x, "y": b.y, "attack": ok}

func make_sounds() -> Dictionary:
	var bell := Synth.tone(940, 930, 0.05, 0.3, "square")
	for i in range(1, 22):
		bell = Synth.after(bell, Synth.tone(940 if i % 2 == 0 else 880, 900, 0.05, 0.3 * (1.0 - i / 26.0), "square"), i * 0.05)
	var giggle := Synth.tone(720, 860, 0.07, 0.25, "triangle")
	for i in range(1, 5):
		giggle = Synth.after(giggle, Synth.tone(760 + i * 30, 900 + i * 30, 0.07, 0.25, "triangle"), i * 0.1)
	return {
		"knock": Synth.mix([Synth.tone(1250, 1200, 0.14, 0.35), Synth.tone(2510, 2480, 0.09, 0.15)]),
		"tink": Synth.mix([Synth.tone(1900, 1850, 0.16, 0.3), Synth.tone(3100, 3050, 0.1, 0.12)]),
		"giggle": giggle,
		"ripple": Synth.mix([Synth.tone(260, 720, 0.4, 0.22), Synth.hiss(0.3, 0.12, 0.85)]),
		"crack": Synth.mix([Synth.tone(2200, 300, 0.25, 0.35, "saw"), Synth.hiss(0.4, 0.55, 0.15), Synth.after(Synth.tone(3000, 2900, 0.08, 0.15), Synth.tone(2600, 2500, 0.1, 0.12), 0.12)]),
		"thud": Synth.mix([Synth.tone(120, 45, 0.28, 0.75), Synth.hiss(0.22, 0.45, 0.75)]),
		"whoosh": Synth.mix([Synth.hiss(0.32, 0.35, 0.7), Synth.tone(200, 90, 0.3, 0.15)]),
		"creak": Synth.tone(170, 260, 0.55, 0.18, "saw", 0.08),
		"slam": Synth.mix([Synth.tone(95, 40, 0.3, 0.8, "square"), Synth.hiss(0.3, 0.5, 0.6)]),
		"drip": Synth.after(Synth.tone(900, 500, 0.08, 0.25), Synth.tone(1000, 560, 0.08, 0.22), 0.18),
		"splash": Synth.mix([Synth.hiss(0.45, 0.45, 0.55), Synth.tone(420, 120, 0.22, 0.3)]),
		"clap": Synth.hiss(0.08, 0.6, 0.1),
		"paper": Synth.hiss(0.9, 0.22, 0.35),
		"hmph": Synth.mix([Synth.tone(270, 190, 0.25, 0.35, "saw", 0.02), Synth.hiss(0.2, 0.2, 0.6)]),
		"yawn": Synth.tone(330, 170, 0.65, 0.25, "sine", 0.12),
		"sigh": Synth.mix([Synth.hiss(0.8, 0.25, 0.8), Synth.tone(240, 150, 0.7, 0.12, "sine", 0.2)]),
		"stomp": Synth.mix([Synth.tone(110, 50, 0.25, 0.7), Synth.hiss(0.2, 0.4, 0.7)]),
		"plop": Synth.tone(300, 140, 0.1, 0.4),
		"bell": bell,
	}

# ---------------------------------------------------------------- poses: x forward, y up (negative), feet at 0

func _base(clock: int) -> Dictionary:
	return {"z": 7.0 + sin(clock * 0.05) * 3.0, "lean": sin(clock * 0.031) * 2.5, "hip": Vector2(0, -96), "chest": Vector2(2, -134),
		"head": Vector2(6, -171), "tilt": 0.0, "hand_a": Vector2(18, -104), "hand_b": Vector2(-10, -98), "foot_a": Vector2(6, -2),
		"foot_b": Vector2(-7, -5), "sit": 0.0, "flare": 0.0, "comb": 0.0, "books": 0.0, "squash": 0.0, "spin": 0.0, "wring": 0.0,
		"eyes": "half", "mouth": "pout"}

func _comb(p: Dictionary, clock: int) -> void:
	var u := fmod(float(clock), 96.0) / 96.0
	var down := Kit.ease_io(Kit.span(u, 0.06, 0.58))
	var back := Kit.ease_io(Kit.span(u, 0.66, 0.98))
	var hand := Vector2(10, -194).lerp(Vector2(26, -114), down).lerp(Vector2(10, -194), back)
	hand.x += 16.0 * sin(Kit.span(u, 0.6, 1.0) * PI)
	p.hand_a = hand
	p.comb = 1.0
	p.tilt = 0.12 * down * (1.0 - back)

func _sitting(p: Dictionary, t: float) -> void:
	p.z = 0.0
	p.sit = 1.0
	p.hip = Vector2(0, -22)
	p.chest = Vector2(-8, -62)
	p.head = Vector2(-6, -98) + Vector2(sin(t * 0.16) * 4.0, cos(t * 0.16) * 2.0)
	p.lean = 0.0
	p.hand_a = Vector2(20, -30)
	p.hand_b = Vector2(-30, -8)
	p.foot_a = Vector2(52, -4)
	p.foot_b = Vector2(64, -11)
	p.tilt = sin(t * 0.16) * 0.12
	p.eyes = "swirl"
	p.mouth = "wobble"

func _pose(st: String, t: float, clock: int) -> Dictionary:
	var p := _base(clock)
	match st:
		"idle", "glass", "step_in", "step_out":
			_comb(p, clock)
		"go_in":
			_comb(p, clock)
			p.lean = 8.0
		"intro":
			_comb(p, clock)
			var up := Kit.swell(Kit.span(t, 94, 116))
			if t >= 94:
				p.comb = 0.0
				p.hand_a = Vector2(18, -104).lerp(Vector2(24, -238), up)
				p.hand_b = Vector2(-10, -98).lerp(Vector2(-16, -232), up)
				p.lean = -5.0 * up
				p.z += 5.0 * up
				p.eyes = "closed"
				p.mouth = "yawn" if up > 0.25 else "pout"
			if t >= 114:
				var k := Kit.ease_io(Kit.span(t, 114, 122))
				p.hand_a = p.hand_a.lerp(Vector2(12, -98), k)
				p.hand_b = p.hand_b.lerp(Vector2(-10, -98), k)
				p.tilt = -0.26 * k
				p.mouth = "pout"
		"reach":
			var back := Kit.ease_io(Kit.span(t, 0, 28))
			var shoot := Kit.ease_out(Kit.span(t, 34, 38))
			var home := Kit.ease_io(Kit.span(t, 48, 70))
			var shake := sin(t * 2.1) * 2.5 * Kit.span(t, 18, 34) * (1.0 - shoot)
			p.hand_a = Vector2(18, -110).lerp(Vector2(-34, -150 + shake), back).lerp(Vector2(58, -132), shoot).lerp(Vector2(18, -104), home)
			p.hand_b = Vector2(-10, -98).lerp(Vector2(22, -120), back * (1.0 - home))
			p.lean = -10.0 * back * (1.0 - shoot) + 14.0 * shoot * (1.0 - home)
			p.flare = 0.35 * back * (1.0 - home)
			p.eyes = "narrow" if back > 0.4 and home < 0.5 else "half"
			p.mouth = "grit" if back > 0.4 and shoot < 0.5 else ("shout" if shoot > 0.5 and home < 0.5 else "pout")
		"corridor":
			var back := Kit.ease_io(Kit.span(t, 0, 36))
			var shoot := Kit.ease_out(Kit.span(t, 44, 48))
			var home := Kit.ease_io(Kit.span(t, 58, 82))
			p.hand_a = Vector2(18, -110).lerp(Vector2(-22, -172), back).lerp(Vector2(60, -136), shoot).lerp(Vector2(18, -104), home)
			p.hand_b = Vector2(-10, -98).lerp(Vector2(-30, -168), back).lerp(Vector2(-58, -136), shoot).lerp(Vector2(-10, -98), home)
			p.tilt = -0.22 * back * (1.0 - home)
			p.flare = 0.9 * back * (1.0 - home)
			p.eyes = "wide" if back > 0.3 and home < 0.5 else "half"
			p.mouth = "shout" if shoot > 0.5 and home < 0.5 else ("grit" if back > 0.3 else "pout")
		"swap":
			var press := Kit.ease_out(Kit.span(t, 0, 14)) * (1.0 - Kit.ease_io(Kit.span(t, 56, 64)))
			p.hand_a = p.hand_a.lerp(Vector2(34, -146), press)
			p.hand_b = p.hand_b.lerp(Vector2(30, -124), press)
			p.lean = 8.0 * press
			p.flare = 0.3 * press
			p.eyes = "narrow"
			p.mouth = "o" if t < 30 else "grin"
		"glide":
			p.hand_a = Vector2(10, -222)
			p.hand_b = Vector2(2, -212)
			p.foot_a = Vector2(-2, 2)
			p.foot_b = Vector2(-12, -2)
			p.flare = 0.4
			p.eyes = "narrow"
			p.mouth = "grin"
		"slam":
			var up := Kit.ease_out(Kit.span(t, 2, 26))
			var chop := Kit.ease_in(Kit.span(t, 33, 41))
			var home := Kit.ease_io(Kit.span(t, 54, 76))
			p.hand_a = Vector2(18, -104).lerp(Vector2(8, -248), up).lerp(Vector2(66, -72), chop).lerp(Vector2(18, -104), home)
			p.hand_b = Vector2(-10, -98).lerp(Vector2(-26, -150), up * (1.0 - home))
			p.lean = -10.0 * up * (1.0 - chop) + 18.0 * chop * (1.0 - home)
			p.z += 10.0 * up * (1.0 - chop)
			p.eyes = "narrow" if up > 0.3 and home < 0.5 else "half"
			p.mouth = "grit" if chop < 0.5 and up > 0.3 else ("shout" if home < 0.4 and chop > 0.5 else "pout")
		"puddle":
			var w := Kit.ease_io(Kit.span(t, 0, 14)) * (1.0 - Kit.ease_io(Kit.span(t, 36, 42)))
			var twist := sin(t * 0.5)
			var flip := Kit.swell(Kit.span(t, 40, 58))
			p.hand_a = p.hand_a.lerp(Vector2(18, -128 + twist * 5), w).lerp(Vector2(-8, -200), flip)
			p.hand_b = p.hand_b.lerp(Vector2(14, -94 - twist * 5), w)
			p.wring = w
			p.flare = 0.7 * flip
			p.tilt = 0.18 * w - 0.25 * flip
			p.eyes = "closed" if flip > 0.2 else "narrow"
			p.mouth = "smirk" if flip > 0.2 or w > 0.5 else "pout"
		"paper":
			var up := Kit.ease_out(Kit.span(t, 0, 22))
			var clap := Kit.ease_in(Kit.span(t, 34, 39))
			var home := Kit.ease_io(Kit.span(t, 50, 72))
			p.hand_a = Vector2(18, -104).lerp(Vector2(36, -230), up).lerp(Vector2(30, -150), clap).lerp(Vector2(18, -104), home)
			p.hand_b = Vector2(-10, -98).lerp(Vector2(-32, -226), up).lerp(Vector2(24, -146), clap).lerp(Vector2(-10, -98), home)
			p.z += 10.0 * up * (1.0 - home)
			p.eyes = "narrow" if up > 0.3 and home < 0.5 else "half"
			p.mouth = "o" if clap > 0.5 and home < 0.5 else ("smirk" if up > 0.3 else "pout")
		"thrown":
			if t < 20:
				var u := Kit.span(t, 0, 20)
				p.hand_a = Vector2(34, -206 + sin(t * 0.9) * 14)
				p.hand_b = Vector2(-34, -198 - sin(t * 0.9) * 14)
				p.foot_a = Vector2(22, -30 + sin(t * 1.1) * 10)
				p.foot_b = Vector2(-18, -18)
				p.flare = 1.0 - u
				p.spin = -TAU * 0.85 * Kit.ease_out(u)
				p.eyes = "wide"
				p.mouth = "o"
			else:
				_sitting(p, t)
				p.squash = 0.26 * Kit.swell(Kit.span(t, 20, 30))
				p.eyes = "wide" if t < 26 else "swirl"
		"dazed":
			_sitting(p, t)
			if t >= 96:
				var rise := Kit.ease_io(Kit.span(t, 96, 118))
				var stand := _base(clock)
				stand.hand_a = Vector2(22, -166)
				p = _blend(p, stand, rise)
				p.eyes = "narrow"
				p.mouth = "pout"
		"phase":
			var lift := Kit.swell(Kit.span(t, 4, 16))
			p.foot_a = Vector2(10, -2 - 28 * lift)
			p.z *= 1.0 - Kit.span(t, 8, 16) * (1.0 - Kit.span(t, 40, 60))
			p.squash = 0.12 * Kit.swell(Kit.span(t, 16, 24))
			p.hand_a = Vector2(14, -88)
			p.hand_b = Vector2(-12, -88)
			p.chest += Vector2(0, 6)
			p.head += Vector2(0, 8)
			p.flare = Kit.swell(Kit.span(t, 10, 64))
			p.eyes = "angry"
			p.mouth = "shout" if t > 12 and t < 44 else "pout"
		"laugh":
			p.hand_a = Vector2(22, -160)
			p.hand_b = Vector2(10, -112)
			p.chest.y += sin(clock * 0.9) * 2.0
			p.head.y += sin(clock * 0.9) * 3.0
			p.tilt = -0.15
			p.eyes = "closed"
			p.mouth = "laugh"
	return p

func _blend(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	if k >= 1.0:
		return b
	var out := b.duplicate()
	for key in a:
		var v = a[key]
		if v is float or v is Vector2:
			out[key] = lerp(v, b[key], k)
	return out

## The pose of the boss now, blended over 8 ticks from the last state.
func _now(clock: int) -> Dictionary:
	var b: Dictionary = s.boss
	if s.over in ["lose", "time"]:
		return _pose("laugh", 0, clock)
	if b.st == "intro" or s.t < intro_ticks():
		return _pose("intro", s.t, clock)
	var k := Kit.ease_io(Kit.span(b.t, 0, 8))
	var now := _pose(b.st, b.t, clock)
	if k >= 1.0 or b.st in ["thrown", "swap"]:
		return now
	return _blend(_pose(s.from_st, s.from_t + b.t, clock), now, k)

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var b: Dictionary = s.boss
	_floor(c)
	draw_warnings(c)
	var order := []
	for h in s.heroes:
		order.append([h.y, 0, h])
	for i in 6:
		order.append([s.mirrors[i].y - 0.5, 1, i])
	if _figure_shown():
		order.append([b.y, 2, b])
	for k in s.strikes:
		if k.name in ["slam", "paper"] or (k.name == "swap" and k.t > table()[k.name].warn):
			order.append([k.y + 0.5, 3, k])
	for d in s.doors:
		order.append([d.y + 0.5, 4, d])
	if s.over == "win":
		for i in 3:
			var bp := _book_place(i)
			if bp.z < 0.5:
				order.append([bp.y, 5, i])
	order.sort_custom(func(p, q): return p[0] < q[0])
	var clock: int = s.t
	var pose := _now(clock)
	for one in order:
		match one[1]:
			0:
				Hero.draw(c, one[2], s.t)
			1:
				_mirror(c, one[2], pose)
			2:
				_boss(c, b, pose)
			3:
				_strike(c, one[2])
			4:
				_door_lying(c, one[2])
			5:
				_book_floor(c, one[2])
	_effects(c, b)

func _figure_shown() -> bool:
	var b: Dictionary = s.boss
	if s.t < intro_ticks():
		return s.t >= 72
	if s.over == "win":
		return b.t < 212
	return not s.inside

func _col(col: Color, o: Dictionary) -> Color:
	return Color.WHITE if o.white else col

func _r(head: Vector2, tilt: float, v: Vector2) -> Vector2:
	return head + v.rotated(tilt)

## Draw her with the pose p, in a space given by xf (x forward, feet at 0). o: up (hair floats), bust, white, solid, lag, hair, cotton.
func _figure(c: CanvasItem, p: Dictionary, xf: Transform2D, o: Dictionary) -> void:
	var clock: int = s.t
	var sq: float = p.squash
	var lift: float = p.z if not o.bust else 0.0
	var spin: float = p.spin
	var pivot := Vector2(0, -80.0 if spin != 0.0 else 0.0)
	var m := xf * Transform2D(0.0, Vector2(1.0 + sq * 0.6, 1.0 - sq), 0.0, Vector2(0, -lift)) * Transform2D(spin, Vector2.ONE, 0.0, pivot) * Transform2D(0.0, Vector2.ONE, 0.0, -pivot)
	c.draw_set_transform_matrix(m)
	var lean: float = p.lean
	var hip: Vector2 = p.hip + Vector2(lean * 0.25, 0)
	var chest: Vector2 = p.chest + Vector2(lean * 0.7, 0)
	var head: Vector2 = p.head + Vector2(lean, 0)
	var tilt: float = p.tilt
	var skin: Color = _col(SKIN_SOLID if o.solid else SKIN, o)
	var dress: Color = _col(DRESS, o)
	var navy: Color = _col(NAVY, o)
	var lag: Vector2 = o.lag
	var floor_y: float = lift - 2.0 if not o.bust else 9999.0
	if not o.solid and not o.bust:
		c.draw_circle(chest + Vector2(0, 30), 74, Color(0.85, 0.95, 1.0, 0.06))
		c.draw_circle(chest + Vector2(0, 30), 52, Color(0.85, 0.95, 1.0, 0.07))
	# hair behind
	var strands := _hair(head, tilt, p, o, lag, floor_y, clock)
	_paint_hair(c, strands.slice(0, 7), o)
	# back arm
	_arm(c, chest + Vector2(-6, -8), p.hand_b, skin.darkened(0.12), dress.darkened(0.08), 0.0)
	# legs
	var sit: float = p.sit
	if not o.bust:
		for f in [[p.foot_b, -1.0], [p.foot_a, 1.0]]:
			var foot: Vector2 = f[0]
			var knee := Vector2(f[1] * 4.0, -46).lerp(hip + Vector2(26 + f[1] * 2.0, 10), sit)
			Kit.limb(c, knee, foot, 5, 4, _col(SOCK, o).darkened(0.06 if f[1] < 0 else 0.0), 2.5)
			var toe := foot + (Vector2(8, 3) if sit < 0.5 and not o.solid else Vector2(9, -1)).rotated(-0.5 * sit)
			Kit.limb(c, foot, toe, 4.5, 4, _col(SHOE, o), 2.5)
	# skirt
	var sway := sin(clock * 0.06 + 1.0) * 4.0 - lag.x * 0.5
	var hem := PackedVector2Array()
	for j in 7:
		var u := j / 6.0
		var stand := Vector2(lerpf(34, -34, u) + sway * (0.4 + 0.6 * (1.0 - absf(u - 0.5) * 2.0)), -40 + 3.0 * sin(j * 1.3 + clock * 0.1))
		var seat := Vector2(hip.x + lerpf(50, -30, u), -4 - 4.0 * sin(u * PI))
		hem.append(stand.lerp(seat, sit))
	if o.bust:
		for j in 7:
			hem[j] = Vector2(lerpf(26, -26, j / 6.0), -74)
	var skirt := PackedVector2Array([hip + Vector2(15, 2)])
	skirt.append_array(hem)
	skirt.append(hip + Vector2(-15, 2))
	Kit.shape(c, skirt, dress, 3)
	if not o.bust:
		for j in [1, 3, 5]:
			c.draw_line(hip + Vector2(lerpf(12, -12, j / 6.0), 4), hem[j] + Vector2(0, -2), _col(DRESS_SH, o), 2)
		var band := PackedVector2Array()
		for j in 7:
			band.append(hem[j] + Vector2(0, -6))
		c.draw_polyline(band, navy, 3)
	# body, collar, tie
	Kit.limb(c, hip + Vector2(0, 2), chest, 12, 14, dress, 3)
	c.draw_line(hip + Vector2(-13, -1), hip + Vector2(13, -1), navy, 4)
	Kit.shape(c, PackedVector2Array([chest + Vector2(-16, -12), chest + Vector2(9, -14), chest + Vector2(15, -6), chest + Vector2(7, 4), chest + Vector2(1, -4), chest + Vector2(-15, 3)]), navy, 2.5)
	c.draw_polyline(PackedVector2Array([chest + Vector2(-14, 0), chest + Vector2(0, -2), chest + Vector2(6, 2), chest + Vector2(12, -5)]), _col(DRESS, o), 2)
	Kit.shape(c, PackedVector2Array([chest + Vector2(6, 2), chest + Vector2(12, 2), chest + Vector2(11, 17), chest + Vector2(8, 15)]), navy, 2)
	if p.books > 0.5:
		_books_held(c, chest + Vector2(16, 6), int(p.books), o)
	# neck and the front lock of hair
	Kit.limb(c, chest + Vector2(3, -10), head + Vector2(1, 12), 5, 5, skin, 2.5)
	_paint_hair(c, strands.slice(7, 8), o)
	_head(c, head, tilt, p, o, skin)
	# front arm and comb
	_arm(c, chest + Vector2(5, -8), p.hand_a, skin, dress, p.comb)
	c.draw_set_transform(Vector2.ZERO)

func _arm(c: CanvasItem, shoulder: Vector2, hand: Vector2, skin: Color, sleeve: Color, comb: float) -> void:
	var reach := shoulder + (hand - shoulder).limit_length(53.0)
	var elbow := Kit.joint(shoulder, reach, 27, 27, -1)
	Kit.limb(c, shoulder, elbow, 4.5, 4, skin, 2.5)
	Kit.limb(c, elbow, reach, 4, 3.5, skin, 2.5)
	Kit.disc(c, shoulder + Vector2(0, 2), 8, sleeve, 2.5)
	Kit.disc(c, reach, 5.5, skin, 2.5)
	if comb > 0.5:
		var d := (reach - elbow).normalized()
		var n := d.orthogonal()
		var at := reach + d * 4.0
		Kit.shape(c, PackedVector2Array([at - n * 9 - d * 2, at + n * 9 - d * 2, at + n * 9 + d * 3, at - n * 9 + d * 3]), COMB, 2)
		for i in 6:
			var q := at + n * (-7.5 + i * 3.0) + d * 3.0
			c.draw_line(q, q + d * 6.0, Kit.INK, 2)

func _hair(head: Vector2, tilt: float, p: Dictionary, o: Dictionary, lag: Vector2, floor_y: float, clock: int) -> Array:
	var up: float = o.up
	var flare: float = p.flare
	var grow: float = o.hair
	var angles := [168.0, 186.0, 204.0, 222.0, 240.0, 258.0, 274.0]
	var lengths := [124.0, 138.0, 146.0, 140.0, 130.0, 116.0, 100.0]
	var out := []
	var g := Vector2(0, 1) if up < 0.5 else Vector2(0, -1)
	var wring: float = p.wring
	for i in 8:
		var root: Vector2
		var dir: Vector2
		var long: float
		if i < 7:
			var a := deg_to_rad(angles[i]) + tilt
			dir = Vector2(cos(a), sin(a))
			root = head + dir * 15.0
			long = lengths[i]
		else:
			root = head + Vector2(-2, -15).rotated(tilt)
			dir = Vector2(0.75, 0.45)
			long = 96.0
		long *= grow * (0.62 if up > 0.5 else 1.0)
		var pts := PackedVector2Array([root])
		var at := root
		for j in 8:
			var u := float(j + 1) / 8.0
			var d := dir.lerp(g, minf(1.0, u * 2.4)).normalized()
			var wave := sin(clock * 0.075 + i * 0.9 - u * 3.2) * (0.1 + 0.32 * up) * u
			if i == 7:
				wave *= 1.0 - wring
			d = d.rotated(wave + flare * (i - 3.5) * 0.11 * u * (1.0 if up < 0.5 else 0.5))
			at += d * long / 8.0
			var q := at + lag * u * u * (1.0 - up * 0.5)
			if q.y > floor_y:
				q = Vector2(q.x + (q.y - floor_y) * (-0.8 if i < 7 else 0.6), floor_y)
			pts.append(q)
		if i == 7 and wring > 0.0:
			var to: Vector2 = p.hand_b + Vector2(0, 4)
			for j in 9:
				var u := j / 8.0
				pts[j] = pts[j].lerp(root.lerp(to, u), wring * Kit.span(u, 0.0, 0.4))
		out.append(pts)
	return out

func _paint_hair(c: CanvasItem, strands: Array, o: Dictionary) -> void:
	var hair: Color = _col(HAIR, o)
	var dark: Color = _col(HAIR_SH, o)
	for pts: PackedVector2Array in strands:
		c.draw_polyline(pts.slice(0, 6), Kit.INK, 17)
		c.draw_polyline(pts.slice(5, 9), Kit.INK, 12)
	for n in strands.size():
		var pts: PackedVector2Array = strands[n]
		var col: Color = dark if n < 2 and strands.size() > 1 else hair
		c.draw_polyline(pts.slice(0, 6), col, 12)
		c.draw_polyline(pts.slice(5, 9), col, 7)
		c.draw_circle(pts[8], 3.5, col)
	for n in strands.size():
		if n % 2 == 1 or strands.size() == 1:
			var pts: PackedVector2Array = strands[n]
			c.draw_polyline(pts.slice(1, 6), _col(HAIR_HI, o), 3)

func _head(c: CanvasItem, head: Vector2, tilt: float, p: Dictionary, o: Dictionary, skin: Color) -> void:
	var jaw := _r(head, tilt, Vector2(7, 9))
	c.draw_circle(head, 22, Kit.INK)
	c.draw_circle(jaw, 13, Kit.INK)
	var nose := PackedVector2Array([_r(head, tilt, Vector2(16, -3)), _r(head, tilt, Vector2(24, 4)), _r(head, tilt, Vector2(17, 7))])
	c.draw_colored_polygon(nose, skin)
	c.draw_polyline(nose, Kit.INK, 2.5)
	c.draw_circle(head, 19, skin)
	c.draw_circle(jaw, 10, skin)
	c.draw_circle(_r(head, tilt, Vector2(-5, -6)), 7, skin.lightened(0.25))
	c.draw_circle(_r(head, tilt, Vector2(9, 6)), 5, Color(0.86, 0.72, 0.92, 0.45))
	var ink := Kit.INK
	match p.eyes:
		"half", "narrow":
			var lid := 1.0 if p.eyes == "half" else 3.0
			c.draw_circle(_r(head, tilt, Vector2(10, -1 + lid * 0.4)), 2.6, ink)
			c.draw_line(_r(head, tilt, Vector2(4, -4 + lid)), _r(head, tilt, Vector2(15, -3 + lid)), ink, 3)
			c.draw_line(_r(head, tilt, Vector2(15, -3 + lid)), _r(head, tilt, Vector2(19, -7 + lid)), ink, 2)
			c.draw_line(_r(head, tilt, Vector2(5, -11)), _r(head, tilt, Vector2(15, -13 + (3.0 if p.eyes == "narrow" else 0.0))), ink, 2.5)
		"wide":
			c.draw_circle(_r(head, tilt, Vector2(10, -2)), 5.5, ink)
			c.draw_circle(_r(head, tilt, Vector2(10, -2)), 3.8, Color.WHITE)
			c.draw_circle(_r(head, tilt, Vector2(11, -2)), 2.2, ink)
			c.draw_line(_r(head, tilt, Vector2(5, -14)), _r(head, tilt, Vector2(15, -16)), ink, 2.5)
		"closed":
			c.draw_polyline(PackedVector2Array([_r(head, tilt, Vector2(4, -2)), _r(head, tilt, Vector2(10, -5)), _r(head, tilt, Vector2(16, -2))]), ink, 2.5)
			c.draw_line(_r(head, tilt, Vector2(16, -2)), _r(head, tilt, Vector2(19, -5)), ink, 2)
		"angry":
			c.draw_circle(_r(head, tilt, Vector2(10, 0)), 2.6, ink)
			c.draw_line(_r(head, tilt, Vector2(4, -3)), _r(head, tilt, Vector2(15, -2)), ink, 3)
			c.draw_line(_r(head, tilt, Vector2(4, -12)), _r(head, tilt, Vector2(16, -7)), ink, 3)
		"swirl":
			var sp := PackedVector2Array()
			for i in 12:
				var a: float = i * 0.9 + s.t * 0.3
				sp.append(_r(head, tilt, Vector2(10, -2) + Vector2(cos(a), sin(a)) * (0.5 + i * 0.42)))
			c.draw_polyline(sp, ink, 2)
	var mo := _r(head, tilt, Vector2(14, 11))
	match p.mouth:
		"pout":
			c.draw_circle(mo, 2.4, ink)
			c.draw_circle(mo, 1.2, Color("c07a9a"))
		"o":
			c.draw_circle(mo, 3.6, ink)
		"grin", "smirk":
			c.draw_polyline(PackedVector2Array([_r(head, tilt, Vector2(9, 9)), _r(head, tilt, Vector2(14, 12)), _r(head, tilt, Vector2(18, 8))]), ink, 2.5)
		"grit":
			c.draw_line(_r(head, tilt, Vector2(9, 10)), _r(head, tilt, Vector2(18, 10)), ink, 5)
			c.draw_line(_r(head, tilt, Vector2(10, 10)), _r(head, tilt, Vector2(17, 10)), Color.WHITE, 2)
		"shout", "yawn", "laugh":
			var big := 1.6 if p.mouth == "yawn" else 1.0
			var pts := PackedVector2Array()
			for i in 12:
				var a := TAU * i / 12.0
				pts.append(mo + Vector2(cos(a) * 4.0 * big, sin(a) * 5.0 * big + 1.0).rotated(tilt))
			c.draw_colored_polygon(pts, ink)
			c.draw_circle(mo + Vector2(0, 3 * big).rotated(tilt), 2.0 * big, Color("d8708f"))
		"wobble":
			var w := PackedVector2Array()
			for i in 5:
				w.append(_r(head, tilt, Vector2(9 + i * 2.2, 11 + (1.5 if i % 2 == 0 else -1.5))))
			c.draw_polyline(w, ink, 2)
	# cotton in the nose, unless it is circling her head
	if o.cotton:
		Kit.disc(c, _r(head, tilt, Vector2(16, 8)), 3.0, Color("e9e9f2"), 1.5)
		Kit.disc(c, _r(head, tilt, Vector2(20, 7)), 3.6, Color.WHITE, 1.5)
	# fringe and bow
	var fr := PackedVector2Array([Vector2(-19, 2), Vector2(-17, -12), Vector2(-6, -21), Vector2(8, -21), Vector2(17, -13), Vector2(22, -4),
		Vector2(15, -7), Vector2(12, -1), Vector2(7, -7), Vector2(2, -2), Vector2(-4, -9), Vector2(-10, -2)])
	for i in fr.size():
		fr[i] = _r(head, tilt, fr[i])
	Kit.shape(c, fr, _col(HAIR, o), 2.5)
	c.draw_polyline(PackedVector2Array([_r(head, tilt, Vector2(-12, -10)), _r(head, tilt, Vector2(0, -17)), _r(head, tilt, Vector2(12, -15))]), _col(HAIR_HI, o), 3)
	var bow := _r(head, tilt, Vector2(-15, -12))
	var navy: Color = _col(NAVY, o)
	Kit.shape(c, PackedVector2Array([bow, bow + Vector2(-11, -9).rotated(tilt), bow + Vector2(-12, 3).rotated(tilt)]), navy, 2)
	Kit.shape(c, PackedVector2Array([bow, bow + Vector2(9, -11).rotated(tilt), bow + Vector2(11, 0).rotated(tilt)]), navy, 2)
	Kit.disc(c, bow, 3.5, navy, 2)

func _books_held(c: CanvasItem, at: Vector2, n: int, o: Dictionary) -> void:
	for i in n:
		var q := at + Vector2(-2 + i * 1.5, -i * 8)
		Kit.shape(c, PackedVector2Array([q + Vector2(-14, -4), q + Vector2(14, -5), q + Vector2(14, 3), q + Vector2(-14, 4)]), _col(BOOKS[i], o), 2)
		c.draw_line(q + Vector2(-12, 0), q + Vector2(12, -1), _col(Color("f4ecd8"), o), 2)

# ---------------------------------------------------------------- the boss on the street

func _opts(up: float, bust: bool) -> Dictionary:
	var b: Dictionary = s.boss
	var solid: bool = b.st in ["thrown", "dazed"] and s.over == ""
	var cotton: bool = s.inside or not b.st in ["dazed", "thrown"] or (b.st == "dazed" and b.t > 108)
	return {"up": up, "bust": bust, "white": b.flash > 3, "solid": solid, "lag": Vector2.ZERO, "hair": 1.0, "cotton": cotton}

func _lag(clock: int) -> Vector2:
	var b: Dictionary = s.boss
	if s.t < 9 or b.st == "intro":
		return Vector2.ZERO
	var now := _now(clock)
	var then := _now(clock - 8)
	var lean_now: float = now.lean
	var lean_then: float = then.lean
	var head_now: Vector2 = now.head
	var head_then: Vector2 = then.head
	return (head_then + Vector2(lean_then, 0) - head_now - Vector2(lean_now, 0)) * 1.4

func _boss(c: CanvasItem, b: Dictionary, p: Dictionary) -> void:
	var clock: int = s.t
	var at := Vector2(b.x, b.y)
	var k := 1.0
	var dir: float = b.dir
	var o := _opts(0.0, false)
	if s.over == "win":
		_defeat(c, b)
		return
	o.lag = _lag(clock)
	if s.t < intro_ticks():
		var u := Kit.ease_out(Kit.span(s.t, 72, 92))
		var m: Dictionary = s.mirrors[2]
		at = Vector2(m.x, m.y + 30).lerp(at, u)
		k = lerpf(0.8, 1.0, u)
		o.lag = Vector2(-26, -34) * (1.0 - Kit.span(s.t, 72, 104))
	match b.st:
		"step_in":
			var m: Dictionary = s.mirrors[s.target]
			var u := Kit.ease_in(Kit.span(b.t, 0, 22))
			at = at.lerp(Vector2(m.x, m.y + 30), u)
			k = lerpf(1.0, 0.8, u)
		"step_out":
			var m: Dictionary = s.mirrors[s.real]
			var u := Kit.ease_out(Kit.span(b.t, 0, 20))
			at = Vector2(m.x, m.y + 30).lerp(at, u)
			k = lerpf(0.8, 1.0, u)
			o.lag = Vector2(-dir * 22, -30) * (1.0 - Kit.span(b.t, 0, 30))
		"thrown":
			var m: Dictionary = s.mirrors[s.real]
			var u := Kit.span(b.t, 0, 20)
			at = Vector2(m.x, m.y - 40).lerp(at, Kit.ease_in(u)) + Vector2(0, -70 * Kit.swell(u * 0.8))
			k = lerpf(0.85, 1.0, u)
			o.lag = Vector2(-dir * 30, -40) * (1.0 - u)
	var hover: float = p.z
	Kit.shadow(c, Vector2(at.x, maxf(at.y, b.y)), 92.0 * k if p.sit < 0.5 else 130.0, hover + (0.0 if o.solid else 30.0))
	if b.flash > 2:
		at.x -= dir * (b.flash - 2) * 2.0
	_figure(c, p, Transform2D(0.0, Vector2(dir * k, k), 0.0, at), o)
	if b.st == "dazed" and b.t < 108 or b.st == "thrown" and b.t >= 24:
		var hd := at + Vector2(-dir * 6, -108 + sin(b.t * 0.16) * 2)
		for i in 2:
			var a: float = b.t * 0.13 + i * PI
			Kit.disc(c, hd + Vector2(cos(a) * 30, sin(a) * 9), 4.5, Color.WHITE, 1.5)

# ---------------------------------------------------------------- mirrors

func _glass_pts() -> PackedVector2Array:
	var pts := PackedVector2Array([Vector2(-34, -30), Vector2(-34, -140)])
	for i in range(1, 10):
		var a := PI + PI * i / 10.0
		pts.append(Vector2(cos(a) * 34, -140 + sin(a) * 36))
	pts.append(Vector2(34, -140))
	pts.append(Vector2(34, -30))
	return pts

func _mirror_up(i: int) -> float:
	var m: Dictionary = s.mirrors[i]
	if s.t < intro_ticks():
		return Kit.overshoot(Kit.span(s.t, 2 + i * 5, 20 + i * 5)) if i < 4 else 0.0
	if s.over == "win" and i != _last_mirror():
		return m.up * (1.0 - Kit.ease_in(Kit.span(s.boss.t, 30 + i * 8, 56 + i * 8)))
	return m.up

func _images_on(i: int) -> bool:
	var b: Dictionary = s.boss
	var m: Dictionary = s.mirrors[i]
	if s.t < intro_ticks():
		return i == 2 and s.t >= 30 and s.t < 74
	if not s.inside or m.crack > 0 or m.up < 0.9:
		return false
	if b.st == "swap" and b.t >= 30 and b.t < 56 and (i == s.real or i == s.target):
		return false
	return true

func _mirror(c: CanvasItem, i: int, pose: Dictionary) -> void:
	var m: Dictionary = s.mirrors[i]
	var b: Dictionary = s.boss
	var up := _mirror_up(i)
	if up <= 0.02:
		return
	var hop: float = m.hop
	var wob: float = m.wob
	var ang := sin(wob * 0.55) * wob * 0.0045
	if s.t < intro_ticks() and i == 2:
		for kn in [28, 42, 56]:
			var age: int = s.t - kn
			if age >= 0 and age < 12:
				ang += sin(age * 1.2) * 0.02 * (1.0 - age / 12.0)
	Kit.shadow(c, Vector2(m.x, m.y), 96.0 * minf(up, 1.0), hop)
	var tm := Transform2D(ang, Vector2(1.0, up), 0.0, Vector2(m.x, m.y - hop))
	c.draw_set_transform_matrix(tm)
	# stand
	Kit.limb(c, Vector2(-26, -30), Vector2(-40, -3), 3.5, 3, FRAME_SH, 2.5)
	Kit.limb(c, Vector2(26, -30), Vector2(40, -3), 3.5, 3, FRAME_SH, 2.5)
	Kit.disc(c, Vector2(-40, -4), 4.5, TILE, 2)
	Kit.disc(c, Vector2(40, -4), 4.5, TILE, 2)
	var pts := _glass_pts()
	var door := _door_open(i)
	if door > 0.0:
		_doorway(c, pts)
	var cols := PackedColorArray()
	var dim := 0.0
	var on := _images_on(i)
	if on:
		dim = 0.32
		if b.st in ["reach", "corridor"] and (i == s.real or b.st == "corridor"):
			dim += 0.3 * Kit.swell(Kit.span(b.t, 0, 60))
	if s.t < intro_ticks() and i == 2:
		dim = 0.5 * Kit.span(s.t, 20, 56) * (1.0 - Kit.span(s.t, 74, 100))
	for p in pts:
		cols.append(SKY.lerp(STREET, Kit.span(p.y, -176, -30)).darkened(dim))
	# the glass swings open like a door at the end
	if door > 0.0:
		var sx := 1.0 - 0.84 * door
		for j in pts.size():
			pts[j].x = -34 + (pts[j].x + 34) * sx
	c.draw_polygon(pts, cols)
	if door < 0.9:
		c.draw_line(Vector2(-26, -48), Vector2(-10 * (1.0 - door), -150), Color(1, 1, 1, 0.22), 7)
		c.draw_line(Vector2(-14, -40), Vector2(2 * (1.0 - door), -100), Color(1, 1, 1, 0.16), 3)
	# the image
	if on:
		_image(c, i, tm, pose)
	if s.over == "win" and i == _last_mirror() and b.t > 222 and b.t < 252:
		_wave(c, tm, b.t - 222)
		c.draw_set_transform_matrix(tm)
	# glow of a swap, ripples, fog, cracks
	if b.st == "swap" and s.inside and b.t < 30 and (i == s.real or i == s.target):
		var g := Kit.ease_out(Kit.span(b.t, 0, 20))
		var ring := _glass_pts()
		ring.append(ring[0])
		c.draw_polyline(ring, Color(1, 1, 1, 0.5 * g + 0.25 * sin(b.t * 0.6)), 6)
	var rip: int = s.t - int(m.rip)
	if s.t < intro_ticks() and i == 2:
		for kn in [28, 42, 56, 72]:
			if s.t - kn >= 0 and s.t - kn < 30:
				rip = s.t - kn
	if rip >= 0 and rip < 30:
		var u := rip / 30.0
		c.draw_arc(Vector2(0, -100), 6 + 30 * u, 0, TAU, 24, Color(1, 1, 1, 0.8 * (1.0 - u)), 3)
		c.draw_arc(Vector2(0, -100), 2 + 18 * u, 0, TAU, 20, Color(1, 1, 1, 0.5 * (1.0 - u)), 2)
	if s.t < intro_ticks() and i == 2:
		var fog := 1.0 - Kit.span(s.t, 44, 70)
		if fog > 0.0 and s.t > 20:
			c.draw_colored_polygon(_glass_pts(), Color(0.95, 0.97, 1.0, 0.75 * fog * Kit.span(s.t, 20, 34)))
	if m.crack > 0:
		_crack(c, m)
	# frame
	var outline := _glass_pts()
	if door > 0.0:
		_door_panel_edge(c, pts)
	outline.append(outline[0])
	c.draw_polyline(outline, Kit.INK, 16)
	c.draw_polyline(outline, FRAME, 10)
	for j in range(1, outline.size() - 1, 2):
		c.draw_circle(outline[j], 2.4, TILE)
	c.draw_line(Vector2(-30, -26), Vector2(30, -26), FRAME_SH, 3)
	Kit.shape(c, PackedVector2Array([Vector2(-16, -178), Vector2(0, -198), Vector2(16, -178)]), FRAME, 2.5)
	for leaf in [Vector2(-15, -190), Vector2(14, -188)]:
		Kit.limb(c, leaf, leaf + Vector2(signf(leaf.x) * 9, -3), 3, 2, LEAF, 1.5)
	for fl in [Vector2(-8, -194), Vector2(1, -201), Vector2(9, -193), Vector2(-3, -187), Vector2(6, -186)]:
		Kit.disc(c, fl, 4.5, FLOWER, 1.5)
	if s.over == "win" and i == _last_mirror():
		_bell(c, s.boss.t, tm)
	# arms coming out of the glass
	if on and b.st == "reach" and i == s.real:
		_long_arm(c, b.dir, 300.0, b.t - 34.0)
	if on and b.st == "corridor":
		_long_arm(c, 1.0, 150.0, b.t - 44.0)
		_long_arm(c, -1.0, 150.0, b.t - 44.0)
	if m.laugh > 0 and on:
		for j in 3:
			var u := fmod(m.laugh * 0.03 + j / 3.0, 1.0)
			var q := Vector2(26 + 20 * u, -170 - 30 * u + sin(u * 9.0 + j) * 4)
			c.draw_circle(q, 4, Color(FLOWER, 1.0 - u))
			c.draw_line(q + Vector2(3.5, 0), q + Vector2(3.5, -14), Color(FLOWER, 1.0 - u), 2.5)
	c.draw_set_transform(Vector2.ZERO)

func _image(c: CanvasItem, i: int, tm: Transform2D, pose: Dictionary) -> void:
	var b: Dictionary = s.boss
	var m: Dictionary = s.mirrors[i]
	var real: bool = (i == s.real) if s.t >= intro_ticks() else true
	var p := pose
	if m.laugh > 0 and s.over == "":
		p = _pose("laugh", 0, s.t)
	var dir: float = b.dir if s.t >= intro_ticks() else -1.0
	var o := _opts(0.0 if real else 1.0, true)
	o.solid = false
	o.cotton = true
	o.white = o.white and real
	o.hair = 0.62
	var bob: float = sin(s.t * 0.05) * 2.0
	if b.st == "swap" and b.t >= 56 and i == s.real:
		bob += 30.0 * (1.0 - Kit.ease_out(Kit.span(b.t, 56, 64)))
	_figure(c, p, tm * Transform2D(0.0, Vector2(0.8 * dir, 0.8), 0.0, Vector2(0, 32 + bob)), o)
	c.draw_set_transform_matrix(tm)
	# the glass bottom fogs over the waist
	c.draw_colored_polygon(PackedVector2Array([Vector2(-34, -30), Vector2(-34, -44), Vector2(-12, -48), Vector2(12, -46), Vector2(34, -44), Vector2(34, -30)]), Color(0.62, 0.52, 0.72, 0.9))
	# the false ones press a palm on the glass when the real one reaches
	if b.st == "reach" and not real and b.t > 32 and b.t < 54:
		var q := Vector2(dir * 26, -104)
		Kit.disc(c, q, 7, SKIN, 2)
		for f in 4:
			var d := Vector2(dir * 4, -9 + f * 5).normalized() * 12
			c.draw_line(q, q + d, Kit.INK, 5)
			c.draw_line(q, q + d, SKIN, 3)
		var u := Kit.span(b.t, 34, 52)
		c.draw_arc(q, 4 + 16 * u, 0, TAU, 16, Color(1, 1, 1, 0.8 * (1.0 - u)), 2)

func _long_arm(c: CanvasItem, dir: float, long: float, age: float) -> void:
	if age < 0.0:
		return
	var out := Kit.overshoot(Kit.span(age, 0, 5)) * (1.0 - Kit.ease_io(Kit.span(age, 12, 30)))
	if out <= 0.02:
		return
	var from := Vector2(dir * 20, -104)
	var to := Vector2(dir * (20 + (long - 20) * out), -98)
	Kit.limb(c, from, to, 6, 5, SKIN, 3)
	Kit.disc(c, from + Vector2(dir * 10, 0), 9, DRESS, 3)
	for f in 4:
		var d := Vector2(dir, (f - 1.5) * 0.45).normalized()
		Kit.limb(c, to, to + d * 15, 3.5, 2.5, SKIN, 2.5)
	Kit.disc(c, to, 9, SKIN, 3)
	if age < 8.0:
		for j in 3:
			var y := -110.0 + j * 7.0
			c.draw_line(Vector2(to.x - dir * (30 + j * 12), y), Vector2(to.x - dir * (70 + j * 18), y), Color(1, 1, 1, 0.7), 3)

func _crack(c: CanvasItem, m: Dictionary) -> void:
	var fade: float = 1.0 - Kit.span(m.crack, 380, 420)
	var at := Vector2(0, -104)
	var seed_n: int = int(m.x)
	c.draw_colored_polygon(PackedVector2Array([at + Vector2(-5, -4), at + Vector2(4, -6), at + Vector2(6, 3), at + Vector2(-3, 6)]), Color(0.1, 0.06, 0.2, 0.8 * fade))
	for j in 8:
		var a := TAU * (j + 0.5 * Kit.noise(seed_n + j)) / 8.0
		var d := Vector2(cos(a), sin(a) * 1.3)
		var mid := at + d * (14 + 8 * Kit.noise(seed_n + j + 9)) + d.orthogonal() * 4.0
		var end := at + d * (28 + 18 * Kit.noise(seed_n + j + 20))
		end.x = clampf(end.x, -32, 32)
		var line := PackedVector2Array([at, mid, end])
		c.draw_polyline(line, Color(Kit.INK, 0.8 * fade), 3.5)
		c.draw_polyline(line, Color(1, 1, 1, 0.9 * fade), 1.5)
	c.draw_arc(at, 15, 0.3, 2.6, 10, Color(1, 1, 1, 0.8 * fade), 1.5)

# ---------------------------------------------------------------- defeat

func _last_mirror() -> int:
	var b: Dictionary = s.boss
	var best := -1
	var gap := INF
	for i in 6:
		var m: Dictionary = s.mirrors[i]
		if m.up < 0.9:
			continue
		var d: float = absf(m.x - b.x) + absf(m.y - b.y) * 2.0
		if d < gap:
			gap = d
			best = i
	return best if best >= 0 else 2

func _door_open(i: int) -> float:
	if s.over != "win" or i != _last_mirror():
		return 0.0
	var t: float = s.boss.t
	return Kit.ease_io(Kit.span(t, 150, 176)) * (1.0 - Kit.ease_in(Kit.span(t, 206, 220)))

func _doorway(c: CanvasItem, pts: PackedVector2Array) -> void:
	var cols := PackedColorArray()
	for p in pts:
		cols.append(Color("2a1f3d").lerp(Color("4c3a63"), Kit.span(p.y, -176, -30)))
	c.draw_polygon(pts, cols)
	for j in 5:
		var x := -30.0 + j * 15.0
		c.draw_line(Vector2(x, -30), Vector2(x * 0.3, -70), Color("5d8a6a"), 2)
	c.draw_line(Vector2(-30, -48), Vector2(30, -48), Color("5d8a6a"), 2)
	c.draw_circle(Vector2(0, -150), 5, Color("fff1b0"))
	c.draw_circle(Vector2(0, -150), 10, Color(1, 0.95, 0.7, 0.25))

func _door_panel_edge(c: CanvasItem, pts: PackedVector2Array) -> void:
	var edge := PackedVector2Array()
	for p in pts:
		if p.x > -33.0:
			edge.append(p)
	if edge.size() > 1:
		c.draw_polyline(edge, Kit.INK, 6)
		c.draw_polyline(edge, FRAME_SH, 3)
	Kit.disc(c, Vector2(pts[pts.size() - 1].x - 4, -90), 3.5, BRASS, 1.5)

func _bell(c: CanvasItem, t: float, tm: Transform2D) -> void:
	if t < 4:
		return
	var ring := Kit.span(t, 10, 74)
	var pop := Kit.ease_out(Kit.span(t, 4, 12))
	var shake := sin(t * 2.3) * 0.12 * (1.0 - ring) if ring > 0.0 and ring < 1.0 else 0.0
	var jig := sin(t * 3.1) * 2.0 * (1.0 - ring) if ring > 0.0 and ring < 1.0 else 0.0
	c.draw_set_transform_matrix(tm * Transform2D(shake, Vector2(jig, -194)))
	Kit.Art.put(c, "south", "bell", Vector2.ZERO, Color.WHITE, 1.5 * pop)
	c.draw_set_transform_matrix(tm)
	if ring > 0.0 and ring < 1.0:
		var gong := Vector2(0, -194 - 46)
		for j in 3:
			var u := fmod(t * 0.08 + j / 3.0, 1.0)
			for side in [-1.0, 1.0]:
				var mid: float = -PI * 0.5 + side * 1.1
				c.draw_arc(gong, 26 + 28 * u, mid - 0.45, mid + 0.45, 8, Color(1, 0.95, 0.6, 1.0 - u), 3)

func _book_place(i: int) -> Vector3:
	var b: Dictionary = s.boss
	var t: float = b.t
	var dx: Array = [-46.0, 40.0, 62.0]
	var dy: Array = [8.0, 12.0, -2.0]
	var land := Vector2(b.x + dx[i] * b.dir, b.y + dy[i])
	var u := Kit.span(t, 2 + i * 3, 24 + i * 4)
	var pos := Vector2(b.x, b.y).lerp(land, u)
	var picked := t > (113.0 if i == 0 else 136.0)
	return Vector3(pos.x, pos.y, 1.0 if picked else 0.0)

func _book_floor(c: CanvasItem, i: int) -> void:
	var b: Dictionary = s.boss
	var t: float = b.t
	var bp := _book_place(i)
	var u := Kit.span(t, 2 + i * 3, 24 + i * 4)
	var zz := 120.0 * (1.0 - u) + 70.0 * Kit.swell(u)
	if u >= 1.0:
		zz = 10.0 * Kit.swell(Kit.span(t, 24 + i * 4, 32 + i * 4))
	var at := Vector2(bp.x, bp.y)
	Kit.shadow(c, at, 40, zz)
	var rot := (1.0 - u) * 7.0 * (1.0 if i % 2 == 0 else -1.0) + (i - 1) * 0.25
	c.draw_set_transform(at + Vector2(0, -6 - zz), rot, Vector2(1, 0.75 if u >= 1.0 else 1.0))
	Kit.shape(c, PackedVector2Array([Vector2(-16, -6), Vector2(16, -6), Vector2(16, 6), Vector2(-16, 6)]), BOOKS[i], 2.5)
	c.draw_line(Vector2(-13, 2), Vector2(13, 2), Color("f4ecd8"), 3)
	c.draw_line(Vector2(-10, -6), Vector2(-10, 6), BOOKS[i].darkened(0.3), 2)
	c.draw_set_transform(Vector2.ZERO)
	var age := t - 24.0 - i * 4.0
	if u >= 1.0 and age < 16.0:
		for j in 4:
			var a := 0.4 + j * 0.8
			var r := 10.0 + age * 1.6
			c.draw_circle(at + Vector2(cos(a) * r * (j - 1.5) * 0.5, -2 - age * 0.4), maxf(4.0 - age * 0.2, 0.5), Color(0.92, 0.88, 0.95, 0.6))

func _defeat(c: CanvasItem, b: Dictionary) -> void:
	var t: float = b.t
	var clock: int = s.t
	var mi := _last_mirror()
	var m: Dictionary = s.mirrors[mi]
	var p := _base(clock)
	var at := Vector2(b.x, b.y)
	var k := 1.0
	var dir: float = b.dir
	var hit := Kit.swell(Kit.span(t, 0, 16))
	p.lean = -14.0 * hit
	p.eyes = "wide"
	p.mouth = "o"
	p.hand_a = Vector2(24, -120).lerp(Vector2(14, -94), Kit.span(t, 10, 30))
	p.hand_b = Vector2(-26, -118).lerp(Vector2(-10, -94), Kit.span(t, 10, 30))
	if t > 16:
		p.tilt = -0.28 * Kit.ease_io(Kit.span(t, 16, 28)) * (1.0 - Kit.ease_io(Kit.span(t, 60, 72)))
	if t > 60:
		var lift := Kit.swell(Kit.span(t, 60, 78))
		var drop := Kit.ease_io(Kit.span(t, 76, 96))
		p.chest += Vector2(0, -7 * lift + 5 * drop)
		p.head += Vector2(2 * drop, -8 * lift + 8 * drop)
		p.hand_a += Vector2(0, -8 * lift + 10 * drop)
		p.hand_b += Vector2(0, -8 * lift + 10 * drop)
		p.tilt = 0.16 * drop
		p.eyes = "closed"
		p.mouth = "o" if t > 76 and t < 98 else "pout"
	if t > 100:
		var bend := Kit.swell(Kit.span(t, 102, 124)) + Kit.swell(Kit.span(t, 126, 148))
		p.lean = 30.0 * bend
		p.chest += Vector2(0, 26 * bend)
		p.head += Vector2(6 * bend, 40 * bend)
		p.hand_a = p.hand_a.lerp(Vector2(50, -24), bend)
		p.hand_b = p.hand_b.lerp(Vector2(30, -40), bend * 0.6)
		p.eyes = "half"
		p.books = 1.0 if t > 113 else 0.0
		if t > 136:
			p.books = 3.0
	if t > 148:
		var hold := Kit.ease_io(Kit.span(t, 148, 156))
		p.hand_a = p.hand_a.lerp(Vector2(22, -122), hold)
		p.hand_b = p.hand_b.lerp(Vector2(18, -116), hold)
		p.tilt = -0.22 * hold
		p.eyes = "closed"
		p.mouth = "pout"
		var go_u := Kit.ease_io(Kit.span(t, 150, 186))
		var door := Vector2(m.x, minf(m.y + 16.0, 490.0))
		if absf(door.x - b.x) > 6.0:
			dir = 1.0 if door.x > b.x else -1.0
		at = at.lerp(door, go_u)
		if t > 186:
			var inn := Kit.ease_io(Kit.span(t, 186, 196))
			at = door.lerp(Vector2(m.x, m.y - 30), inn) + Vector2(0, -16 * Kit.swell(inn))
			k = lerpf(1.0, 0.62, inn) - 0.18 * Kit.ease_in(Kit.span(t, 196, 212))
			at.y -= 6.0 * Kit.span(t, 196, 212)
	var o := _opts(0.0, false)
	o.white = b.flash > 3
	o.cotton = true
	o.solid = false
	o.lag = Vector2(-dir * 10, 0) * Kit.swell(Kit.span(t, 150, 186))
	if t <= 186:
		Kit.shadow(c, at, 92, p.z + 30.0)
	_figure(c, p, Transform2D(0.0, Vector2(dir * k, k), 0.0, at), o)
	if t > 76 and t < 112:
		for j in 3:
			var u := Kit.span(t, 78 + j * 6, 106 + j * 4)
			if u > 0.0 and u < 1.0:
				var q := at + Vector2(dir * (26 + 40 * u), -160 - 20 * u)
				c.draw_circle(q, 5 + 9 * u, Color(1, 1, 1, 0.55 * (1.0 - u)))

func _wave(c: CanvasItem, tm: Transform2D, age: float) -> void:
	c.draw_set_transform_matrix(tm)
	var up := Kit.ease_out(Kit.span(age, 0, 8)) * (1.0 - Kit.ease_in(Kit.span(age, 20, 28)))
	if up <= 0.0:
		return
	var q := Vector2(6, -50 - 50 * up)
	var a := sin(age * 0.6) * 0.4
	Kit.limb(c, Vector2(6, -40), q, 4, 3.5, SKIN, 2)
	Kit.disc(c, q, 6, SKIN, 2)
	for f in 4:
		var d := Vector2.from_angle(-PI * 0.5 + a + (f - 1.5) * 0.35)
		Kit.limb(c, q, q + d * 9, 2.2, 1.8, SKIN, 1.5)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-34, -30), Vector2(-34, -44), Vector2(34, -44), Vector2(34, -30)]), Color(0.62, 0.52, 0.72, 0.95))

# ---------------------------------------------------------------- floor, strikes and effects

func _ellipse(at: Vector2, rx: float, ry: float, wob: float, phase: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		var r := 1.0 + wob * sin(a * 3.0 + phase) + wob * 0.6 * sin(a * 5.0 - phase * 0.7)
		p.append(at + Vector2(cos(a) * rx * r, sin(a) * ry * r))
	return p

func _puddle(c: CanvasItem, at: Vector2, size: float, phase: float) -> void:
	if size <= 0.03:
		return
	c.draw_colored_polygon(_ellipse(at + Vector2(0, 2), 76 * size, 25 * size, 0.06, phase), Color(0.3, 0.2, 0.45, 0.35))
	var water := _ellipse(at, 70 * size, 21 * size, 0.07, phase)
	c.draw_colored_polygon(water, Color(WATER, 0.8))
	water.append(water[0])
	c.draw_polyline(water, Color(1, 1, 1, 0.55), 2.5)
	c.draw_line(at + Vector2(-34, -6) * size, at + Vector2(10, -9) * size, Color(1, 1, 1, 0.7), 3)
	c.draw_line(at + Vector2(18, 5) * size, at + Vector2(40, 3) * size, Color(1, 1, 1, 0.45), 2)

func _floor(c: CanvasItem) -> void:
	var b: Dictionary = s.boss
	for p in s.puddles:
		_puddle(c, Vector2(p.x, p.y), 1.0 - Kit.ease_in(Kit.span(p.t, 120, 170)), p.t * 0.05)
	for k in s.strikes:
		if k.name != "puddle":
			continue
		var m: Dictionary = table()[k.name]
		var at := Vector2(k.x, k.y)
		if k.t <= m.warn:
			var from := Vector2(b.x, b.y)
			var line := PackedVector2Array()
			var reach := Kit.ease_out(Kit.span(k.t, 4, 26))
			for j in 17:
				var v := j / 16.0 * reach
				var q := from.lerp(at, v)
				line.append(q + Vector2(0, sin(v * 12.0 + k.id) * 6.0))
			c.draw_polyline(line, Color(0.3, 0.2, 0.45, 0.35), 9)
			c.draw_polyline(line, Color(WATER, 0.85), 5)
			_puddle(c, at, Kit.ease_out(Kit.span(k.t, 18, m.warn)), s.t * 0.05)
			if k.t > 18:
				var g := Kit.swell(fmod(k.t * 0.07, 1.0))
				c.draw_line(at + Vector2(-20, -4), at + Vector2(8, -6), Color(1, 1, 1, 0.8 * g), 4)
		else:
			var age: float = k.t - m.warn
			_puddle(c, at, 1.1 + 0.08 * sin(age), s.t * 0.05)
			var ring := _ellipse(at, 40 + age * 7, 12 + age * 2.2, 0.0, 0)
			ring.append(ring[0])
			c.draw_polyline(ring, Color(1, 1, 1, 0.8 * (1.0 - age / 10.0)), 3)
			for j in 10:
				var vx := (Kit.noise(j + k.id * 7) - 0.5) * 9.0
				var vy := -(2.5 + Kit.noise(j + 40) * 4.0)
				var q := Vector2(k.x + vx * age, k.y + vy * age + 0.5 * age * age)
				Kit.disc(c, q, maxf(4.0 - age * 0.25, 1.0), WATER.lightened(0.3), 1.5)

func _strike(c: CanvasItem, k: Dictionary) -> void:
	var m: Dictionary = table()[k.name]
	var live: bool = k.t > m.warn
	match k.name:
		"slam":
			var side: float = k.get("side", 1)
			var base := Vector2(k.x - side * 90.0, k.y)
			var rise := Kit.overshoot(Kit.span(k.t, 0, 14))
			var fall := Kit.ease_in(Kit.span(k.t, m.warn - 7, m.warn + 1))      # flat on the first tick that hurts
			var wob := (sin(k.t * 0.45) * 0.05 * Kit.span(k.t, 14, m.warn) - 0.07 * Kit.ease_io(Kit.span(k.t, 26, m.warn))) * (1.0 - fall)
			_door(c, base, side, fall, rise, wob)
			if k.t < 18:
				for j in 5:
					var a := float(j) / 4.0
					c.draw_circle(base + Vector2(-side * 64 * a, -4 - k.t * 0.8), maxf(7.0 - k.t * 0.3, 1.0), Color(0.9, 0.85, 0.95, 0.6))
		"paper":
			var from: float = k.get("from", k.x)
			var way := 1.0 if k.vx > 0 else -1.0
			var lane: float = k.y
			if not live:
				var peek := Kit.ease_out(Kit.span(k.t, 2, 22))
				var roll := Vector2(from - way * 30 + way * 50 * peek, lane - 26 + sin(k.t * 0.3) * 4)
				var flap := PackedVector2Array()
				for j in 5:
					flap.append(roll + Vector2(-way * 4 + sin(k.t * 0.2 + j) * 3, 6 + j * 6))
				Kit.shadow(c, Vector2(roll.x, lane), 34, 26)
				c.draw_polyline(flap, Kit.INK, 10)
				c.draw_polyline(flap, Color.WHITE, 6)
				_roll(c, roll, k.t * 0.1 * way)
			else:
				var tip := Vector2(k.x, lane - 26)
				var ribbon := PackedVector2Array()
				var from_x := from - way * 10.0
				var n := maxi(int(absf(k.x - from_x) / 20.0), 1)
				for j in n + 1:
					var x := lerpf(from_x, k.x, j / float(n))
					ribbon.append(Vector2(x, lane - 22 - sin(x * 0.045 + s.t * 0.25) * 9 * (1.0 - j / float(n) * 0.5)))
				Kit.shadow(c, Vector2((from_x + k.x) * 0.5, lane), absf(k.x - from_x), 22)
				c.draw_polyline(ribbon, Kit.INK, 15)
				c.draw_polyline(ribbon, Color.WHITE, 10)
				for j in range(1, ribbon.size(), 2):
					c.draw_line(ribbon[j] + Vector2(0, -4), ribbon[j] + Vector2(0, 4), Color("c9c3d6"), 2)
				Kit.shadow(c, Vector2(tip.x, lane), 34, 26)
				_roll(c, tip, k.t * 0.5 * way)
		"swap":
			var way := 1.0 if k.vx >= 0 else -1.0
			var p := _pose("glide", 0, s.t)
			var o := _opts(0.0 if k.get("real", true) else 1.0, false)
			o.white = false
			o.solid = false
			o.cotton = true
			o.lag = Vector2(0, 40)
			var at := Vector2(k.x - way * 70.0, k.y - 4.0)
			Kit.shadow(c, Vector2(k.x, k.y), 120, 20)
			for j in 3:
				var q := Vector2(k.x - way * (40 + j * 34), k.y - 40 - j * 2)
				c.draw_line(q, q - Vector2(way * 40, 0), Color(1, 1, 1, 0.5 - j * 0.14), 10 - j * 3)
			p.z = 0.0
			_figure(c, p, Transform2D(way * 1.2, Vector2(way, 1), 0.0, at), o)

func _roll(c: CanvasItem, at: Vector2, spin: float) -> void:
	Kit.disc(c, at, 15, Color.WHITE, 3)
	c.draw_circle(at, 6, Color("c9a06a"))
	c.draw_circle(at, 3, Kit.INK)
	var d := Vector2.from_angle(spin)
	c.draw_line(at + d * 7, at + d * 13, Color("c9c3d6"), 2)
	c.draw_line(at - d * 7, at - d * 13, Color("c9c3d6"), 2)

func _door(c: CanvasItem, base: Vector2, side: float, fall: float, rise: float, wob: float) -> void:
	if rise <= 0.02:
		return
	var w := 64.0 * lerpf(1.0, 0.26, fall)
	var hgt := 170.0 * rise
	Kit.shadow(c, base + Vector2(lerpf(-side * 32, side * 85, fall), 0), lerpf(80, 180, fall), 0)
	c.draw_set_transform(base, side * (fall * PI * 0.5) + wob * side, Vector2.ONE)
	var x0 := -side * w
	Kit.shape(c, PackedVector2Array([Vector2(x0, -4), Vector2(0, -4), Vector2(0, -hgt), Vector2(x0, -hgt)]), DOOR, 3)
	var inset := PackedVector2Array([Vector2(x0 * 0.85, -hgt * 0.12), Vector2(x0 * 0.15, -hgt * 0.12), Vector2(x0 * 0.15, -hgt * 0.88), Vector2(x0 * 0.85, -hgt * 0.88)])
	inset.append(inset[0])
	c.draw_polyline(inset, DOOR.darkened(0.25), 3)
	c.draw_line(Vector2(x0 * 0.82, -hgt * 0.5), Vector2(x0 * 0.82, -hgt * 0.5 - 8), Color("d9dde6"), 5)
	c.draw_circle(Vector2(x0 * 0.82, -hgt * 0.5 - 14), 3.5, Color("e0493d"))
	for y in [0.2, 0.8]:
		c.draw_line(Vector2(-side * 2, -hgt * y - 5), Vector2(-side * 2, -hgt * y + 5), Color("6d7480"), 4)
	c.draw_set_transform(Vector2.ZERO)

func _door_lying(c: CanvasItem, d: Dictionary) -> void:
	var t: float = d.t
	var base := Vector2(d.x, d.y)
	var side: float = d.side
	var shrink := 1.0 - Kit.ease_in(Kit.span(t, 28, 44))
	var bounce := Kit.swell(Kit.span(t, 0, 8)) * 0.06
	_door(c, base, side, 1.0 - bounce, shrink, 0.0)
	if t < 18:
		for j in 7:
			var a := j / 6.0
			var q := base + Vector2(side * 170 * a, -6 - t * (0.6 + Kit.noise(j) * 0.8))
			c.draw_circle(q + Vector2((Kit.noise(j + 3) - 0.5) * t * 3, 0), maxf(9.0 - t * 0.4, 1.0), Color(0.92, 0.88, 0.95, 0.7 * (1.0 - t / 18.0)))

func _effects(c: CanvasItem, b: Dictionary) -> void:
	var age: int = s.t - s.hit_at
	if age >= 0 and age < 18:
		Kit.burst(c, Vector2(s.hit_x, s.hit_y), age, 46.0 if s.hit_at_glass else 36.0, Color("dff4ff") if s.hit_at_glass else HAIR, s.hit_at)
	if b.st == "thrown" and s.over == "":
		var m: Dictionary = s.mirrors[s.real]
		var t: float = b.t
		for j in 10:
			var vx := (Kit.noise(j + 11) - 0.5) * 9.0
			var vy := -2.0 - Kit.noise(j + 31) * 4.0
			var q := Vector2(m.x + vx * t, m.y - 104 + vy * t + 0.35 * t * t)
			if q.y < m.y + 6:
				var d := Vector2.from_angle(t * 0.5 + j) * (4.0 + Kit.noise(j) * 4.0)
				c.draw_colored_polygon(PackedVector2Array([q + d, q + d.rotated(2.2), q + d.rotated(4.1)]), Color(0.9, 0.97, 1.0, 0.9))
		if t >= 20 and t < 38:
			for j in 6:
				var a := PI + PI * j / 5.0
				var r := 20.0 + (t - 20) * 3.0
				c.draw_circle(Vector2(b.x + cos(a) * r, b.y - 4 + sin(a) * r * 0.25), maxf(10.0 - (t - 20) * 0.45, 1.0), Color(0.92, 0.88, 0.95, 0.7))
	var shout := ""
	if s.t >= 114 and s.t < 132:
		shout = "Hmph!"
	elif b.st == "phase" and b.t > 12 and b.t < 50:
		shout = "Hmph!"
	if shout != "":
		Kit.text(c, shout, Vector2(b.x, b.y - 236), 26, Color.WHITE)
	if b.st == "phase" and b.t >= 14 and b.t < 30:
		var u := Kit.span(b.t, 14, 30)
		var ring := _ellipse(Vector2(b.x, b.y), 30 + 90 * u, 9 + 26 * u, 0.0, 0)
		ring.append(ring[0])
		c.draw_polyline(ring, Color(1, 1, 1, 0.7 * (1.0 - u)), 4)
