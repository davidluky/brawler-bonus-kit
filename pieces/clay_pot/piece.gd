extends "res://kit/piece.gd"
## BREAK THE POT. A street party in Salvador: clay pots of sweets swing on a rope under the lights, and the fighter is blindfolded.
##
## Storyboard
##  0-1 s     a rope pays out of a pulley on the wire over the market; the pot comes down while somebody pulls it aside,
##            bounces once on the rope, waits at the top of its arc and is let go. It swings like a pendulum, and only like one.
##  1-3 s     the fighter walks under it. Each pot shows its swing for about two seconds, then the blindfold comes down:
##            a red band slides over his eyes and the night closes in a circle around him. Only he and what is near him
##            stay lit. The pot keeps the same swing in the dark: the player has to remember where and when it passes.
##  a hit     4 ticks still, white flash, the pot leans away on its knot and bounces off the fist; the first hit cracks
##            the clay (drawing), the next ones add cracks by code. The swing only changes when something touches it.
##  a break   7 ticks still on the cracked pot, flashing; then the breaking pot, a little larger, for 12 ticks; then nothing.
##            The blindfold comes off. Shards and sweets burst out with the swing: light sweets float and bounce high, heavy
##            ones drop and hardly bounce. A sweet caught before it lands pays. Shards lie on the cobbles and fade.
##            The rope, suddenly light, whips on and keeps swinging, then is reeled up. A new pot comes down on a longer rope.
##  pot 1     short rope, small swing, short darkness. Pot 2: longer, wider, darker for longer. Pot 3 on: the longest.
##  21 s      the wire lights blink, a drum roll, the blindfold comes off for good: the golden pot comes down on two ropes
##            and swings like a swing seat, without turning. Three hits: its own cracks by code, a white flash, the breaking
##            pot in gold, then confetti bursts, twice the sweets, the lights blink.
##  27-30 s   everybody cheers under the confetti.
## Points: 50 a hit, 300 a pot, double at the top of its swing (shout TOP!), 50 a sweet caught, 1500 the golden pot (100 a sweet).
## Walking into the path of a swinging pot costs time: it knocks the fighter on the head. Standing still scores nothing.
const PLAY := 27 * 60
const ENDING := 170
const GOLD_AT := 1220
const G := 0.45                 # gravity of the swing, px per tick per tick
const N := 12                   # points of a rope
const POT_H := 100.0            # the drawing: from the knot on top to the floor point
const GOLD_H := 104.0
const BODY := 62.0              # how tall the clay body is, from its bottom
const HALF := 30.0
const LANE_MIN := 372.0
const LANE_MAX := 478.0
const STEP_AMP := [0.42, 0.58, 0.72]
const STEP_DARK := [70, 100, 130]
const STEP_GAP := [110, 90, 75]
const GRAV := [0.2, 0.34, 0.55]     # light, middle, heavy sweets
const BOUNCE := [0.62, 0.45, 0.25]
const FALL := [2.4, 5.5, 9.0]       # the fastest a sweet falls: light ones float
const GOLD_TIES := [-14.5, 11.5]    # where the two ropes of the golden drawing end, from its middle
const CLAY := Color("b8582f")
const CLAY_LIGHT := Color("e08a4f")
const GOLD := Color("ffd23f")
const ROPE := Color("c9a46a")
const SAND := Color("d9a982")
const NIGHT := Color(0.05, 0.02, 0.11)
const BULBS := [Color("ffd84a"), Color("ff5fa8"), Color("39d6d0"), Color("ffd84a"), Color("ff5fa8"), Color("39d6d0")]
const LIGHTS_AT := [215.0, 475.0, 735.0]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Break the pot", "city": "salvador", "seconds": 27}

func start() -> void:
	s.pot = {"st": "none", "t": 0}
	s.ropes = []
	s.sweets = []
	s.shards = []
	s.bits = []
	s.pops = []
	s.hold = 0
	s.shake = 0
	s.blink = 0
	s.count = 0
	s.wait = 1
	s.last_px = 480.0
	s.gold_done = false
	s.party = false
	s.lead = rand_int(0, 1)   # who comes first when both reach the same thing on the same tick; then it is the other one's turn
	s.dark = {"st": "light", "t": 0, "k": 0.0, "from": 0.0, "next": 999999}
	s.heroes[0].x = 200.0
	s.heroes[0].y = 430.0
	if s.players > 1:
		s.heroes[1].x = 760.0
		s.heroes[1].y = 430.0

# ---------------------------------------------------------------- play

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 48)
	s.shake = maxi(s.shake - 1, 0)
	s.blink = maxi(s.blink - 1, 0)
	if s.hold > 0:     # the whole street stands still for a moment: that is the weight of a hit
		s.hold -= 1
		return
	for i in s.players:
		Hero.step(s.heroes[i], inputs[i] if s.t < PLAY else 0)
	if s.players > 1:     # two fighters never stand on the same point: they shoulder each other aside
		var a: Dictionary = s.heroes[0]
		var b: Dictionary = s.heroes[1]
		if absf(a.x - b.x) < 40.0 and absf(a.y - b.y) < 20.0:
			var away := 1.6 if a.x <= b.x else -1.6
			a.x = clampf(a.x - away, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
			b.x = clampf(b.x + away, Kit.X_EDGE, Kit.W - Kit.X_EDGE)
	if s.t >= PLAY and not s.party:   # never "==": the freeze of a blow can skip a tick
		s.party = true
		play("bell")
		play("cheer")
		for h in s.heroes:
			Hero.cheer(h)
		for i in 4:
			_bit(120.0 + 240.0 * i, rand_float(380, 470), rand_float(60, 140), rand_float(-2, 2), rand_float(5, 8), "fan", i, 1.0, 70)
		for i in 70:
			var y := rand_float(372, 480)
			_bit(rand_float(20, 940), y, y - rand_float(-40, 300), rand_float(-0.8, 0.8), rand_float(-1, 0), "conf", rand_int(0, 5), rand_float(9, 14), 175)
	_music()
	_spawn()
	_pot()
	_ropes()
	if s.pot.st == "swing":
		_hits()
	_dark()
	_sweets()
	_shards()
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.z += b.vz
		b.vz = maxf(b.vz - b.g, -b.fall)
		b.a += b.va
		if b.kind == "conf":
			b.x += sin(b.t * 0.15 + b.col) * 0.8
		if b.z < 2.0 and b.vz < 0.0:
			b.z = 2.0
			b.vz = 0.0
			b.vx *= 0.5
			b.va = 0.0
	s.bits = s.bits.filter(func(b): return b.t < b.life)

func _step() -> int:
	return clampi(s.count - 1, 0, 2)

func _line_y(x: float) -> float:
	return 26.0 + 0.00017 * (x - 60.0) * (990.0 - x)

func _music() -> void:
	if s.t >= PLAY:
		return
	if s.dark.st != "light":      # in the dark the drums stop and only a heart is heard
		if s.t % 44 == 0:
			play("heart")
		return
	var beat: int = s.t % 48
	if beat == 0 or beat == 30:
		play("surdo")
	elif beat == 12 or beat == 36 or beat == 42:
		play("tak")

func _spawn() -> void:
	var p: Dictionary = s.pot
	if p.st != "none" or s.gold_done or s.t >= PLAY - 60:
		return
	s.wait -= 1
	if s.wait > 0:
		return
	if s.t < GOLD_AT - 150 or s.t >= GOLD_AT:
		_new_pot(s.t >= GOLD_AT)

func _new_pot(gold: bool) -> void:
	s.count += 1
	var step: int = _step()
	var length: float = 150.0 if gold else minf(140.0 + 22.0 * (s.count - 1), 215.0)
	var px: float = rand_float(270, 690)
	if absf(px - s.last_px) < 150.0:      # never twice in the same place
		px = px + 220.0 if px < 480.0 else px - 220.0
	s.last_px = px
	var high: float = GOLD_H if gold else POT_H
	var foot: float = 96.0 if gold else rand_float(98, 118)
	var lane := clampf(_line_y(px) + length + high + foot, LANE_MIN, LANE_MAX)
	var hp: int = 3 if gold else 2
	s.pot = {"st": "down", "t": 0, "gold": gold, "px": px, "lane": lane, "len": length, "drop": 0.0, "a": 0.0, "w": 0.0,
		"amp": 0.66 if gold else float(STEP_AMP[step]), "side": 1 if rand_int(0, 1) == 0 else -1, "hp": hp, "hp0": hp, "hit": 0,
		"wob": 0.0, "wobv": 0.0, "seed": rand_int(0, 9999), "top": false, "by": 0, "safe": [0, 0]}
	var ly := _line_y(px)
	var ties: Array = GOLD_TIES if gold else [0.0]
	for tie: float in ties:
		var pin := Vector2(px + tie, ly)
		var pts := []
		for i in N:
			pts.append(pin)
		s.ropes.append({"pin": pin, "p": pts, "o": pts.duplicate(), "seg": 0.0, "tie": tie, "on": true, "t": 0})
	play("creak")
	if gold:
		play("roll")
		s.blink = 70
		var d: Dictionary = s.dark
		if d.st == "close" or d.st == "dark":
			d.from = d.k
			d.st = "open"
			d.t = 0

## The point under the knot, on the screen.
func _hang() -> Vector2:
	var p: Dictionary = s.pot
	var drop: float = p.drop
	var a: float = p.a
	var px: float = p.px
	return Vector2(px + drop * sin(a), _line_y(px) + drop * cos(a))

func _angle() -> float:
	var p: Dictionary = s.pot
	var wob: float = p.wob
	if p.gold:
		return wob * 0.4       # two ropes: it swings like a seat and hardly turns
	return -float(p.a) + wob

## How far it will swing, from its speed and place.
func _amp() -> float:
	var p: Dictionary = s.pot
	var w: float = p.w
	var length: float = p.len
	return acos(clampf(cos(float(p.a)) - w * w * length / (2.0 * G), -1.0, 1.0))

func _body() -> Dictionary:
	var p: Dictionary = s.pot
	var high: float = GOLD_H if p.gold else POT_H
	var foot := _hang() + Vector2(0, high).rotated(_angle())
	var lane: float = p.lane
	var z0 := lane - foot.y
	var mid := _hang() + Vector2(0, high - BODY * 0.5).rotated(_angle())
	return {"x": mid.x, "z0": z0, "z1": z0 + BODY, "mid": mid}

func _pot() -> void:
	var p: Dictionary = s.pot
	if p.st == "none":
		return
	p.t += 1
	p.hit = maxi(p.hit - 1, 0)
	for i in 2:
		p.safe[i] = maxi(p.safe[i] - 1, 0)
	p.wobv += -0.16 * p.wob - 0.1 * p.wobv
	p.wob += p.wobv
	var length: float = p.len
	match p.st:
		"down":
			p.drop = length * Kit.overshoot(Kit.span(p.t, 0, 44))
			p.a = float(p.side) * p.amp * Kit.ease_io(Kit.span(p.t, 6, 44))
			if p.t == 44:
				play("creak")
			if p.t >= 54:    # held at the top of the arc for a moment, then let go
				p.st = "swing"
				p.t = 0
				p.drop = length
				s.dark.next = s.t + (130 if s.count == 1 else STEP_GAP[_step()])
		"swing", "break":
			for k in 2:
				p.w -= G / length * sin(float(p.a)) * 0.5
				p.a += p.w * 0.5
			if p.st == "break":
				if p.t == 4:
					_burst()
				if p.t >= 12:
					for r in s.ropes:
						r.on = false
					s.pot = {"st": "none", "t": 0}
					s.wait = 50
		"away":
			p.drop = length * (1.0 - Kit.ease_in(Kit.span(p.t, 0, 40)))
			p.w *= 0.9
			p.a += p.w
			if p.t >= 40:
				s.ropes.clear()
				s.pot = {"st": "none", "t": 0}
				s.wait = 10
	if s.pot.st == "swing" and not s.pot.gold and s.t >= GOLD_AT:    # the golden pot is coming: this one is pulled away
		s.pot.st = "away"
		s.pot.t = 0
		play("creak")
	if s.pot.st == "swing" and s.pot.gold and s.t >= PLAY:
		s.pot.st = "away"
		s.pot.t = 0

func _ropes() -> void:
	var p: Dictionary = s.pot
	var hang := Vector2.ZERO
	if p.st != "none":
		hang = _hang()
	for r in s.ropes:
		var pts: Array = r.p
		var old: Array = r.o
		if r.on and p.st != "none":
			r.seg = float(p.drop) / (N - 1)
		elif not r.on:
			r.t += 1
			if r.t > 80:     # reeled up into the pulley
				r.seg *= 0.9
		for i in range(1, N):
			var v: Vector2 = pts[i] - old[i]
			old[i] = pts[i]
			pts[i] = pts[i] + v * 0.985 + Vector2(0, 0.35)
		var tie: float = r.tie
		var end := hang + Vector2(tie, 0).rotated(_angle()) if p.st != "none" else Vector2.ZERO
		for k in 8:
			if r.on and p.st != "none":
				pts[N - 1] = end
			for i in N - 1:
				var a: Vector2 = pts[i]
				var b: Vector2 = pts[i + 1]
				var d := b - a
				var dist := maxf(d.length(), 0.001)
				var fix := d * (1.0 - float(r.seg) / dist)
				if i == 0:
					pts[i + 1] = b - fix
				elif i + 1 == N - 1 and r.on:
					pts[i] = a + fix
				else:
					pts[i] = a + fix * 0.5
					pts[i + 1] = b - fix * 0.5
		pts[0] = r.pin
	s.ropes = s.ropes.filter(func(r): return r.on or r.seg > 1.0)

func _hits() -> void:
	var p: Dictionary = s.pot
	var body := _body()
	var kinds := []        # both blows are seen first, and only then they land
	for h in s.heroes:
		kinds.append(Hero.touches(h, p, body.x, p.lane, HALF, body.z0, body.z1))
	var first: int = s.lead if s.players > 1 else 0
	if s.players > 1 and kinds[0] != "" and kinds[1] != "":
		s.lead = 1 - first
	for n in s.players:
		var i: int = (first + n) % int(s.players)
		var h: Dictionary = s.heroes[i]
		if kinds[i] != "":
			p.safe[i] = 30
			_hit(h, kinds[i], body)
			if s.pot.st != "swing":
				return
			continue
		# walking blind into a swinging pot: it knocks you on the head
		var w: float = p.w
		var speed: float = w * float(p.len)
		if absf(h.y - float(p.lane)) < 24.0 and absf(float(body.x) - h.x) < 22.0 and body.z0 < h.z + 182.0 and body.z1 > h.z + 112.0 and absf(speed) > 1.2 \
				and p.safe[i] == 0 and (h.x - float(body.x)) * speed >= 0.0:      # only when it comes at him, and never from his own blow
			if Hero.hurt(h, 0, h.x - signf(speed) * 10.0, false) == "hit":
				p.w = -w * 0.6
				p.wobv += signf(speed) * 0.12
				play("bonk")
				s.pops.append({"x": h.x, "y": h.y - h.z - 190.0, "t": 0, "points": 0, "shout": "", "size": 34.0})

func _hit(h: Dictionary, kind: String, body: Dictionary) -> void:
	var p: Dictionary = s.pot
	var amp := _amp()
	var top := amp > 0.2 and absf(float(p.a)) >= amp * 0.72
	var w: float = p.w
	var length: float = p.len
	if w * h.dir < 0.0:    # it was coming at the fist: it bounces back
		w = -w * 0.8
	w += h.dir * (1.6 if kind == "punch" else 2.6) / length
	var room := cos(float(p.a)) - cos(1.0)
	if room <= 0.0:
		w = 0.0
	elif w * w > 2.0 * G / length * room:
		w = signf(w) * sqrt(2.0 * G / length * room)
	p.w = w
	p.wobv += h.dir * 0.1
	p.hit = 7
	p.hp -= 1
	s.shake = 5
	var at := Vector2(float(body.x) - h.dir * 36.0, float(p.lane) - float(body.z0) - BODY * 0.55)
	for k in 5:
		_bit(at.x, float(p.lane) + rand_float(-4, 4), float(body.z0) + rand_float(10, 50), h.dir * rand_float(0.5, 3), rand_float(0, 2), "dust", 1, rand_float(7, 13), 26)
	if p.hp > 0:
		s.score[h.slot] += 50
		s.hold = 4
		play("knock")
		play("crack")
		s.pops.append({"x": at.x, "y": at.y, "t": 0, "points": 50, "shout": "", "size": 26.0})
		return
	var points: int = (1500 if p.gold else 300) * (2 if top else 1)
	s.score[h.slot] += points
	s.hold = 7
	s.shake = 11
	p.st = "break"
	p.t = 0
	p.top = top
	p.by = h.slot
	play("smash")
	if p.gold:
		play("gold")
		s.gold_done = true
		s.blink = 90
	s.pops.append({"x": at.x, "y": at.y, "t": 0, "points": points, "shout": "TOP!" if top else "", "size": 46.0 if p.gold else 38.0})
	var d: Dictionary = s.dark
	if d.st == "close" or d.st == "dark":   # the blindfold comes off
		d.from = d.k
		d.st = "open"
		d.t = 0

func _burst() -> void:
	var p: Dictionary = s.pot
	var body := _body()
	var gold: bool = p.gold
	var w: float = p.w
	var swing_v: float = w * float(p.len) * cos(float(p.a))
	var lane: float = p.lane
	var n: int = 24 if gold else 10 + 2 * _step()
	for i in n:
		var wt := rand_int(0, 2)
		var up := rand_float(2.5, 6.5) + (2.0 if wt == 0 else 0.0) + (2.0 if gold else 0.0)
		s.sweets.append({"x": float(body.x) + rand_float(-14, 14), "y": lane + rand_float(-8, 8), "z": float(body.z0) + rand_float(12, 44),
			"vx": swing_v * 0.5 + rand_float(-3.4, 3.4) * (1.4 if gold else 1.0), "vy": rand_float(-0.9, 0.9), "vz": up,
			"kind": rand_int(1, 6), "wt": wt, "a": rand_float(0, 6), "va": rand_float(-0.3, 0.3), "land": 0, "t": 0, "gold": gold,
			"seed": rand_int(0, 9999)})
	for i in (11 if gold else 8):
		s.shards.append({"x": float(body.x) + rand_float(-20, 20), "y": lane + rand_float(-10, 10), "z": float(body.z0) + rand_float(5, 55),
			"vx": swing_v * 0.4 + rand_float(-4.5, 4.5), "vy": rand_float(-0.7, 0.7), "vz": rand_float(1, 6), "a": rand_float(0, 6),
			"va": rand_float(-0.35, 0.35), "size": rand_float(9, 17), "t": 0, "land": 0, "gold": gold, "seed": rand_int(0, 9999)})
	if gold:
		for i in 36:
			_bit(float(body.x) + rand_float(-30, 30), lane + rand_float(-20, 20), float(body.z0) + rand_float(20, 60), rand_float(-5, 5), rand_float(3, 10), "conf", rand_int(0, 5), rand_float(5, 9), 150)
		for i in 3:
			_bit(float(body.x), lane, float(body.z0) + 30.0, (i - 1) * 4.0, rand_float(6, 8), "fan", i, 1.0, 60)

func _sweets() -> void:
	for sw in s.sweets:
		sw.t += 1
		var wt: int = sw.wt
		sw.x += sw.vx
		sw.y = clampf(sw.y + sw.vy, Kit.Y_BACK, Kit.Y_FRONT)
		sw.z += sw.vz
		sw.vz = maxf(sw.vz - float(GRAV[wt]), -float(FALL[wt]))
		sw.a += sw.va
		if wt == 0 and sw.land == 0:      # a light wrapper flutters on the way down
			sw.x += sin(sw.t * 0.21 + sw.seed) * 0.9
		if sw.x < 20.0 or sw.x > 940.0:
			sw.vx = -sw.vx * 0.5
			sw.x = clampf(sw.x, 20.0, 940.0)
		if sw.z <= 0.0 and sw.vz < 0.0:
			sw.z = 0.0
			sw.land += 1
			sw.vz = -sw.vz * float(BOUNCE[wt])
			sw.vx *= 0.55
			sw.vy *= 0.4
			sw.va *= 0.5
			if sw.vz < 0.9:
				sw.vz = 0.0
				sw.vx = 0.0
				sw.va = 0.0
			if sw.land == 1:
				play("tick" if wt < 2 else "thud")
				if wt == 2:
					_bit(sw.x, sw.y, 2, 0, 0.6, "dust", 0, 9, 18)
		if sw.land == 0:
			var near := []
			for h in s.heroes:
				if h.st != "down" and h.st != "hurt" and absf(sw.x - h.x) < 46.0 and absf(sw.y - h.y) < 30.0 and sw.z > h.z + 20.0 and sw.z < h.z + 205.0:
					near.append(h)
			if not near.is_empty():
				var h: Dictionary = near[0]
				if near.size() > 1:       # both under it: they take turns
					h = near[s.lead]
					s.lead = 1 - int(s.lead)
				var points: int = 100 if sw.gold else 50
				s.score[h.slot] += points
				sw.t = 9999
				play("tink")
				s.pops.append({"x": sw.x, "y": sw.y - sw.z - 10.0, "t": 0, "points": points, "shout": "", "size": 0.0})
				for k in 4:
					_bit(sw.x, sw.y, sw.z, rand_float(-2, 2), rand_float(1, 3), "spark", sw.kind, 6, 16)
	s.sweets = s.sweets.filter(func(sw): return sw.t < 220)

func _shards() -> void:
	for b in s.shards:
		b.t += 1
		if b.land >= 2:
			continue
		b.x += b.vx
		b.y = clampf(b.y + b.vy, Kit.Y_BACK, Kit.Y_FRONT)
		b.z += b.vz
		b.vz -= 0.6
		b.a += b.va
		if b.z <= 0.0 and b.vz < 0.0:
			b.z = 0.0
			b.land += 1
			b.vz = -b.vz * 0.28 if b.land == 1 else 0.0
			b.vx *= 0.4
			b.va *= 0.3
			if b.land == 1:
				play("clink")
				_bit(b.x, b.y, 2, b.vx, 0.5, "dust", 0, rand_float(9, 15), 22)
	s.shards = s.shards.filter(func(b): return b.t < 240)

func _dark() -> void:
	var d: Dictionary = s.dark
	d.t += 1
	match d.st:
		"light":
			d.k = 0.0
			var gold: bool = s.pot.get("gold", false)    # the golden pot is the feast: everybody sees it
			if s.pot.st == "swing" and s.t >= d.next and s.t < PLAY - 100 and not gold:
				d.st = "close"
				d.t = 0
				play("hush")
		"close":
			d.k = Kit.span(d.t, 0, 16)
			if d.t >= 16:
				d.st = "dark"
				d.t = 0
		"dark":
			d.k = 1.0
			var long: int = STEP_DARK[_step()]
			if d.t >= long or s.t >= PLAY:
				d.st = "open"
				d.t = 0
				d.from = 1.0
		"open":
			d.k = float(d.from) * (1.0 - Kit.span(d.t, 0, 12))
			if d.t >= 12:
				d.st = "light"
				d.k = 0.0
				d.next = s.t + STEP_GAP[_step()] + 40

func _bit(x: float, y: float, z: float, vx: float, vz: float, kind: String, col: int, size: float, life: int) -> void:
	if s.bits.size() < 160:
		s.bits.append({"x": x, "y": y, "z": z, "vx": vx, "vz": vz, "g": 0.03 if kind == "dust" else 0.06 if kind == "conf" else 0.3,
			"fall": 1.6 if kind == "conf" else 9.0, "a": rand_float(0, 6), "va": rand_float(-0.3, 0.3), "kind": kind, "col": col,
			"size": size, "life": life, "t": 0})

func finished() -> bool:
	return s.t >= PLAY + ENDING

# ---------------------------------------------------------------- the simple player

func bot(i: int) -> int:
	var h: Dictionary = s.heroes[i]
	if s.t >= PLAY or h.st == "hurt" or h.st == "down":
		return 0
	var target := Vector2(h.x, h.y)
	var chase := false
	var best := 9999.0
	for sw in s.sweets:     # a sweet in the air that can be reached before it lands
		if sw.land > 0 or Kit.noise(int(sw.seed) + i * 31) < 0.22:
			continue
		var g: float = GRAV[int(sw.wt)]
		var vz: float = sw.vz
		var z: float = sw.z
		var t_land := (vz + sqrt(vz * vz + 2.0 * g * maxf(z - 60.0, 0.0))) / g
		var land := Vector2(float(sw.x) + float(sw.vx) * t_land, clampf(float(sw.y) + float(sw.vy) * t_land, Kit.Y_BACK, Kit.Y_FRONT))
		var need := maxf(absf(land.x - h.x) / Hero.WALK_X, absf(land.y - h.y) / Hero.WALK_Y)
		if s.players > 1:
			var o: Dictionary = s.heroes[1 - i]
			if land.distance_to(Vector2(o.x, o.y)) < land.distance_to(Vector2(h.x, h.y)):
				continue
		if need < t_land + 6.0 and need < best:
			best = need
			target = land
			chase = true
	var p: Dictionary = s.pot
	var out := 0
	if not chase and p.st in ["down", "swing"]:
		var length: float = p.len
		var amp: float = p.amp if p.st == "down" else _amp()
		var px: float = p.px
		var side := -1.0 if h.x < px else 1.0
		if s.players > 1:     # two: one on each side of the swing
			side = -1.0 if i == 0 else 1.0
		var reach := length * sin(amp)
		var spot := px + side * (reach + 62.0)
		if spot < 40.0 or spot > 920.0:
			side = -side
			spot = px + side * (reach + 62.0)
		var lane: float = p.lane
		target = Vector2(spot, lane)
		if (h.x - px) * side < reach + 40.0 and absf(h.x - spot) > 40.0:   # going round the swing, not through it
			target.y = lane + (52.0 if lane < 430.0 else -52.0)
		if p.st == "swing" and absf(target.y - h.y) < 20.0 and h.st in ["idle", "walk", "guard"]:
			var lead := 12.0 if Kit.noise(int(p.seed) + h.swing * 13 + i) < 0.12 else 6.0
			var a6: float = float(p.a) + float(p.w) * lead
			var bx: float = px + length * sin(a6)
			var ahead: float = (bx - h.x) * h.dir
			var body := _body()
			var near := 112.0 if p.gold else 84.0
			if h.dir == -int(side) and ahead > -6.0 and ahead < near and float(body.z0) < 160.0:
				return Kit.KICK if float(body.z0) < 105.0 and h.swing % 3 == 2 else Kit.PUNCH
	var dx: float = target.x - h.x
	var dy: float = target.y - h.y
	if absf(dx) > 8.0:
		out |= Kit.RIGHT if dx > 0.0 else Kit.LEFT
	if absf(dy) > 6.0:
		out |= Kit.DOWN if dy > 0.0 else Kit.UP
	if out == 0 and not chase and p.st == "swing":   # in place: look at the pot
		var want := -1 if float(p.px) < h.x else 1
		if h.dir != want:
			return Kit.RIGHT if want > 0 else Kit.LEFT
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	_wire(c)
	var p: Dictionary = s.pot
	if p.st != "none" and p.st != "break":
		var body := _body()
		Kit.shadow(c, Vector2(float(body.x), float(p.lane)), 74.0, float(body.z0))
	var order := []
	for h in s.heroes:
		order.append([h.y, h, 0])
	if p.st != "none" or not s.ropes.is_empty():
		order.append([float(p.get("lane", 420.0)) - 0.5, {}, 1])
	for b in s.shards:
		order.append([b.y - (0.2 if b.z > 0.0 else 30.0), b, 2])
	for sw in s.sweets:
		order.append([sw.y - (0.1 if sw.z > 0.0 else 30.0), sw, 3])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for one in order:
		match one[2]:
			0:
				Hero.draw(c, one[1], s.t)
			1:
				_ropes_draw(c)
				_pot_draw(c)
			2:
				_shard(c, one[1])
			3:
				_sweet(c, one[1])
	for b in s.bits:
		_bit_draw(c, b)
	var d: Dictionary = s.dark
	var k: float = d.k
	if k > 0.0:
		_night(c, k)
		_glows(c, k)
		for h in s.heroes:
			_blindfold(c, h, k)
	for q in s.pops:
		var at := Vector2(float(q.x), float(q.y))
		var size: float = q.size
		if size > 0.0:
			Kit.burst(c, at, q.t, size, GOLD, int(q.x))
		if q.points > 0:
			var up := Kit.ease_out(Kit.span(q.t, 0, 14))
			var big: int = 17 if q.size == 0.0 else 20 if q.points < 100 else 26 if q.points < 1000 else 38
			Kit.text(c, str(q.points), at + Vector2(0, -22 - 34 * up), big, Color(1, 1, 1, 1.0 - Kit.span(q.t, 36, 48)))
		if q.shout != "":
			var u := Kit.overshoot(Kit.span(q.t, 0, 12))
			c.draw_set_transform(at + Vector2(0, -78), 0.0, Vector2(u, u))
			Kit.text(c, q.shout, Vector2.ZERO, 34, Color(GOLD, 1.0 - Kit.span(q.t, 38, 48)))
			c.draw_set_transform(Vector2.ZERO)
		elif q.points == 0:   # a bump on the head: little stars turn round it
			for j in 3:
				var a: float = q.t * 0.25 + j * TAU / 3.0
				var star := at + Vector2(cos(a) * 26.0, sin(a) * 8.0)
				_star(c, star, 7.0 * (1.0 - Kit.span(q.t, 30, 48)), GOLD)

## The wire over the street, the lights hanging from it, the pulleys.
func _wire(c: CanvasItem) -> void:
	var line := PackedVector2Array()
	for i in 46:
		var x := 86.0 + i * 20.0
		line.append(Vector2(x, _line_y(x)))
	c.draw_polyline(line, Kit.INK, 4.0)
	c.draw_polyline(line, Color("5a4a52"), 2.0)
	var blink: bool = s.blink > 0 or s.t >= PLAY
	for j in LIGHTS_AT.size():
		var x: float = LIGHTS_AT[j]
		var slope := 0.00017 * (1050.0 - 2.0 * x)
		c.draw_set_transform(Vector2(x, _line_y(x) - 2.0), atan(slope), Vector2.ONE)
		var on: bool = not blink or (s.t / 6 + j) % 2 == 0
		Kit.Art.put(c, "party", "lights", Vector2(0, 46), Color(1.6, 1.5, 1.3) if blink and on else Color.WHITE)
		c.draw_set_transform(Vector2.ZERO)
	for r in s.ropes:
		var pin: Vector2 = r.pin
		Kit.disc(c, pin + Vector2(0, 3), 6.0, Color("8a8f99"), 2.0)
		c.draw_circle(pin + Vector2(0, 3), 2.0, Kit.INK)

func _ropes_draw(c: CanvasItem) -> void:
	for r in s.ropes:
		var pts := PackedVector2Array(r.p)
		if r.seg < 0.5:
			continue
		c.draw_polyline(pts, Kit.INK, 6.0)
		c.draw_polyline(pts, ROPE, 3.0)
		for i in N - 1:   # the twist of the rope
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var along := b - a
			if along.length() < 4.0:
				continue
			var n := along.orthogonal().normalized() * 1.6
			for m in 2:
				var q := a.lerp(b, 0.25 + 0.5 * m)
				c.draw_line(q - n - along.normalized() * 1.5, q + n + along.normalized() * 1.5, ROPE.darkened(0.35), 1.2)

func _pot_draw(c: CanvasItem) -> void:
	var p: Dictionary = s.pot
	if p.st == "none":
		return
	var gold: bool = p.gold
	var hang := _hang()
	var jolt := Vector2.ZERO
	if p.hit > 0:
		jolt = Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * s.shake * 0.5
	var angle := _angle()
	if p.st == "break":
		if p.t >= 12:
			return
		var grow := 1.0 + 0.14 * Kit.ease_out(Kit.span(p.t, 0, 10))
		var fade := 1.0 - Kit.span(p.t, 7, 12)
		var tint := Color(1.7, 1.45, 0.55, fade) if gold else Color(1, 1, 1, fade)
		c.draw_set_transform(hang, angle, Vector2(grow, grow))
		Kit.Art.put(c, "party", "clay_pot_breaking", Vector2(-9.75, 126), tint)
		c.draw_set_transform(Vector2.ZERO)
		return
	var flash := Color(3, 3, 3) if p.hit > 3 else Color.WHITE
	var squash := 0.06 * Kit.swell(Kit.span(p.hit, 0, 7))
	c.draw_set_transform(hang + jolt, angle, Vector2(1.0 + squash, 1.0 - squash))
	var high: float = GOLD_H if gold else POT_H
	if gold:
		Kit.Art.put(c, "party", "clay_pot_gold", Vector2(0, high), flash)
		for j in 3:    # it glints as it swings
			var g: int = (s.t + j * 23) % 70
			if g < 10:
				var at := Vector2(-22.0 + 22.0 * j, high - 50.0 + 14.0 * Kit.noise(j + int(p.seed)))
				_star(c, at, 8.0 * Kit.swell(g / 10.0), Color(1, 1, 0.85))
	else:
		Kit.Art.put(c, "party", "clay_pot" if p.hp == p.hp0 else "clay_pot_cracked", Vector2(0, high), flash)
	var lost: int = int(p.hp0) - int(p.hp) - (0 if gold else 1)
	for j in lost * 2:     # cracks by code count the hits after the first
		var seed: int = int(p.seed) + j * 7
		var a := Vector2(-22.0 + 44.0 * Kit.noise(seed), high - 58.0 + 30.0 * Kit.noise(seed + 1))
		var line := PackedVector2Array([a, a + Vector2(6, 7), a + Vector2(2, 14), a + Vector2(9, 22)])
		c.draw_polyline(line, Kit.INK, 3.0)
		c.draw_polyline(line, (GOLD if gold else CLAY).lightened(0.4), 1.0)
	c.draw_set_transform(Vector2.ZERO)

func _sweet(c: CanvasItem, sw: Dictionary) -> void:
	var fade := 1.0 - Kit.span(sw.t, 180, 220)
	var wt: int = sw.wt
	var size := 1.3 + 0.25 * wt
	var floor_at := Vector2(float(sw.x), float(sw.y))
	Kit.shadow(c, floor_at, 20.0 * size, sw.z)
	var lie: bool = sw.z <= 0.0 and sw.vz == 0.0
	if sw.land == 0:     # in the air: a light streak behind it, so it reads over the busy stalls
		var at := floor_at - Vector2(0, float(sw.z) + 6.0 * size)
		var v := Vector2(float(sw.vx), -float(sw.vz))
		c.draw_line(at, at - v * 3.5, Color(1, 1, 0.9, 0.45 * fade), 7.0 * size)
		c.draw_circle(at, 15.0 * size, Color(1, 0.98, 0.85, 0.28 * fade))
	c.draw_set_transform(floor_at - Vector2(0, float(sw.z) + 6.0 * size), 0.15 if lie else float(sw.a), Vector2(size, size * (0.8 if lie else 1.0)))
	Kit.Art.put(c, "party", "sweet_%d" % int(sw.kind), Vector2(0, 6), Color(1.3, 1.15, 0.7, fade) if sw.gold else Color(1, 1, 1, fade))
	c.draw_set_transform(Vector2.ZERO)

func _shard(c: CanvasItem, b: Dictionary) -> void:
	var fade := 1.0 - Kit.span(b.t, 200, 240)
	var size: float = b.size
	var seed: int = b.seed
	Kit.shadow(c, Vector2(float(b.x), float(b.y)), size * 1.6, b.z)
	var lie: bool = b.land >= 2
	c.draw_set_transform(Vector2(float(b.x), float(b.y) - float(b.z) - (2.0 if lie else size * 0.4)), float(b.a), Vector2(1.0, 0.45 if lie else 1.0))
	var pts := PackedVector2Array()
	for j in 5:
		var a := TAU * (j + 0.4 * Kit.noise(seed + j)) / 5.0
		pts.append(Vector2(cos(a), sin(a)) * size * (0.55 + 0.45 * Kit.noise(seed + j + 10)))
	var col: Color = GOLD.darkened(0.1) if b.gold else CLAY.darkened(0.12 * Kit.noise(seed))
	Kit.shape(c, pts, Color(col, fade), 2.5)
	c.draw_line(pts[0].lerp(pts[1], 0.3), pts[2].lerp(pts[3], 0.5), Color((GOLD if b.gold else CLAY_LIGHT).lightened(0.3), fade), 2.0)
	if Kit.noise(seed + 3) < 0.5:     # a piece of the white zigzag of the pot
		c.draw_polyline(PackedVector2Array([pts[3] * 0.5, pts[4] * 0.2, pts[0] * 0.5]), Color(1, 0.95, 0.88, fade), 2.0)
	c.draw_set_transform(Vector2.ZERO)

func _bit_draw(c: CanvasItem, b: Dictionary) -> void:
	var u := float(b.t) / float(b.life)
	var at := Vector2(float(b.x), float(b.y) - float(b.z))
	var size: float = b.size
	match b.kind:
		"dust":
			var col: Color = SAND if b.col == 0 else CLAY_LIGHT
			c.draw_circle(at, size * (0.6 + 0.8 * u), Color(col, 0.55 * (1.0 - u)))
		"spark":
			_star(c, at, size * (1.0 - u), BULBS[int(b.col) % 6].lightened(0.3))
		"conf":
			var fade := 1.0 - Kit.span(b.t, b.life - 20, b.life)
			c.draw_set_transform(at, float(b.a), Vector2(1.0, absf(sin(float(b.t) * 0.2 + b.col))))
			c.draw_rect(Rect2(-size * 0.5, -size * 0.3, size, size * 0.6), Color(BULBS[int(b.col) % 6], fade))
			c.draw_set_transform(Vector2.ZERO)
		"fan":
			var fade := 1.0 - Kit.span(b.t, 40, 60)
			var grow := 0.5 + 0.6 * Kit.ease_out(Kit.span(b.t, 0, 14))
			c.draw_set_transform(at, float(b.vx) * 0.06, Vector2(grow, grow))
			Kit.Art.put(c, "party", "confetti", Vector2(0, 38), Color(1, 1, 1, fade))
			c.draw_set_transform(Vector2.ZERO)

func _star(c: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	if r < 0.5:
		return
	var pts := PackedVector2Array()
	for j in 8:
		var a := j * TAU / 8.0 - PI * 0.5
		pts.append(at + Vector2(cos(a), sin(a)) * (r if j % 2 == 0 else r * 0.35))
	Kit.shape(c, pts, col, 1.5)

## The night of the blindfold: dark everywhere but a circle of light around each fighter.
func _night(c: CanvasItem, k: float) -> void:
	var r0 := lerpf(1100.0, 124.0, Kit.ease_io(k))
	var strength := minf(k * 1.6, 1.0)
	var holes := []
	for h in s.heroes:
		holes.append(Vector2(h.x, h.y - h.z - 92.0))
	for layer in [[r0, 0.35], [r0 + 14.0, 0.45], [r0 + 30.0, 0.86]]:
		var r: float = layer[0]
		var col := Color(NIGHT, float(layer[1]) * strength)
		var run := -1.0      # columns with no hole are painted as one rectangle
		var x := 0.0
		while x < Kit.W:
			var cuts := []
			for o: Vector2 in holes:
				var dx := absf(x + 2.0 - o.x)
				if dx < r:
					var dy := sqrt(r * r - dx * dx)
					cuts.append(Vector2(o.y - dy, o.y + dy))
			if cuts.is_empty():
				if run < 0.0:
					run = x
			else:
				if run >= 0.0:
					c.draw_rect(Rect2(run, 0, x - run, Kit.H), col)
					run = -1.0
				if cuts.size() == 2 and cuts[1].x < cuts[0].x:
					cuts.reverse()
				var y := 0.0
				for cut: Vector2 in cuts:
					if cut.x > y:
						c.draw_rect(Rect2(x, y, 4.0, cut.x - y), col)
					y = maxf(y, cut.y)
				if y < Kit.H:
					c.draw_rect(Rect2(x, y, 4.0, Kit.H - y), col)
			x += 4.0
		if run >= 0.0:
			c.draw_rect(Rect2(run, 0, Kit.W - run, Kit.H), col)

## In the dark only the bulbs on the wire still glow, faintly.
func _glows(c: CanvasItem, k: float) -> void:
	for j in LIGHTS_AT.size():
		var x: float = LIGHTS_AT[j]
		for b in 6:
			var dx := -50.0 + 20.0 * b
			var at := Vector2(x + dx, _line_y(x) + 20.0 + 9.0 * (1.0 - absf(dx) / 50.0) + dx * 0.00017 * (1050.0 - 2.0 * x))
			var col: Color = BULBS[b]
			c.draw_circle(at, 9.0, Color(col, 0.14 * k))
			c.draw_circle(at, 4.0, Color(col.lightened(0.3), 0.7 * k))

## The red band slides down over his eyes, the knot hangs behind.
func _blindfold(c: CanvasItem, h: Dictionary, k: float) -> void:
	if h.st == "down" or k < 0.15:
		return
	var head: Vector2 = Hero._pose(h, s.t).head
	head = Vector2(head.x, -head.y)
	var slide := Kit.ease_out(Kit.span(k, 0.15, 0.6))
	var y := lerpf(-26.0, 0.0, slide)
	var col := Color("d8343c")
	c.draw_set_transform(Vector2(h.x, h.y - h.z), 0.0, Vector2(h.dir, 1))
	var wave := sin(s.t * 0.19) * 4.0
	for i in 2:
		var tail := PackedVector2Array([head + Vector2(-16, y), head + Vector2(-27, y + 6 + i * 6 + wave * 0.5), head + Vector2(-36, y + 14 + i * 8 + wave)])
		c.draw_polyline(tail, Kit.INK, 7.0)
		c.draw_polyline(tail, col.darkened(0.15), 3.5)
	Kit.limb(c, head + Vector2(-17, y - 1), head + Vector2(18, y + 1), 6, 6, col, 2.5)
	c.draw_set_transform(Vector2.ZERO)

func make_sounds() -> Dictionary:
	return {
		"surdo": Synth.mix([Synth.tone(92, 58, 0.28, 0.5), Synth.hiss(0.03, 0.2, 0.5)]),
		"tak": Synth.mix([Synth.tone(620, 540, 0.05, 0.22, "triangle"), Synth.hiss(0.03, 0.18, 0.1)]),
		"heart": Synth.after(Synth.tone(70, 50, 0.12, 0.45), Synth.tone(64, 46, 0.14, 0.38), 0.16),
		"hush": Synth.mix([Synth.tone(180, 90, 0.5, 0.25), Synth.hiss(0.5, 0.12, 0.8)]),
		"creak": Synth.mix([Synth.tone(310, 420, 0.18, 0.12, "square"), Synth.tone(300, 260, 0.22, 0.08, "triangle")]),
		"roll": Synth.mix([Synth.hiss(0.9, 0.22, 0.3), Synth.tone(110, 140, 0.9, 0.25, "triangle")]),
		"knock": Synth.mix([Synth.tone(260, 120, 0.12, 0.6, "triangle"), Synth.hiss(0.05, 0.35, 0.3)]),
		"crack": Synth.mix([Synth.hiss(0.08, 0.4, 0.05), Synth.tone(1800, 900, 0.05, 0.15, "square")]),
		"smash": Synth.mix([Synth.hiss(0.45, 0.6, 0.35), Synth.tone(200, 60, 0.3, 0.55), Synth.after(Synth.hiss(0.06, 0.35, 0.1), Synth.hiss(0.2, 0.3, 0.15), 0.1)]),
		"tink": Synth.after(Synth.tone(1320, 1320, 0.06, 0.22, "square"), Synth.tone(1760, 1760, 0.12, 0.2, "square"), 0.05),
		"tick": Synth.mix([Synth.tone(1500, 1300, 0.03, 0.12, "triangle")]),
		"thud": Synth.mix([Synth.tone(160, 80, 0.08, 0.35), Synth.hiss(0.04, 0.2, 0.6)]),
		"clink": Synth.mix([Synth.tone(900, 700, 0.06, 0.2, "triangle"), Synth.hiss(0.04, 0.2, 0.1)]),
		"bonk": Synth.mix([Synth.tone(420, 180, 0.16, 0.5, "triangle"), Synth.tone(840, 380, 0.1, 0.18)]),
		"gold": Synth.after(Synth.tone(988, 988, 0.1, 0.3, "square"), Synth.after(Synth.tone(1319, 1319, 0.1, 0.3, "square"), Synth.tone(1976, 1976, 0.5, 0.28, "square"), 0.1), 0.1),
		"bell": Synth.mix([Synth.tone(880, 878, 1.2, 0.35), Synth.tone(2217, 2210, 0.7, 0.2), Synth.tone(3520, 3500, 0.3, 0.1)]),
		"cheer": Synth.mix([Synth.hiss(1.6, 0.3, 0.6), Synth.tone(520, 700, 0.6, 0.1, "triangle")]),
	}
