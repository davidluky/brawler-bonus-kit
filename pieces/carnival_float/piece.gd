extends "res://kit/piece.gd"
## TAKE THE FLOAT APART. A carnival float has died in the street. Take it to pieces before the samba ends.
##
## Storyboard
##  0-1 s    the float stands there, four wheels, four sun lamps, four plumes, a paper macaw on top. The drums start. A gold ring
##           closes on the part nearest to each fighter, and closes exactly on the drum.
##  1-8 s    low things (wheels) want a kick, middle things (lamps) a punch, high things (plumes) a jump and a kick.
##           A part takes one blow on the drum alone, two in pairs (two players hit twice as often).
##  8-17 s   the drums go faster and the float starts to rock from side to side.
##           Every wheel lost lets its corner down. A lamp carried the plume above it: the plume drops on the deck.
##           A part that falls to the street bounces, squashes and throws up paper.
## 17 s      (or as soon as the twelve parts are gone, about 10 s for the bot) the wave tower folds up and the macaw lands on
##           the deck, furious.
## then      the ring jumps between its claws, its chest and its crest. Every fourth drum it lifts its wings (red floor), then beats
##           them: guard, jump, or be far. The fighters hit it from outside its wings.
## the end   paper splits, light comes out of the red paper, a white blast, a sky of confetti; the deck springs up. Cheer.
## A hit: 3 ticks still, white flash, the part leans away. On the drum: 5 ticks, twice the damage and twice the points.
const MID := 480.0
const LINE := 404.0
const DECK := 74.0
const LAST_CALL := 1020
const SAMBA_END := 1560
const SHRUG_FROM := 14      # the macaw got away: the shrug starts this long after the whistle
const SHRUG := 46           # and lasts this long, then the cheer
const KINDS := {"wheel": [0.0, 46.0, 27.0, 100], "lamp": [132.0, 164.0, 26.0, 150], "plume": [170.0, 262.0, 26.0, 250]}
const SLOTS := [-196.0, -112.0, 112.0, 196.0]
const SPOTS := [[4.0, 50.0], [120.0, 158.0], [172.0, 216.0]]
const PINK := Color("f0389a")
const BLUE := Color("2a62e0")
const TEAL := Color("17b9a6")
const GOLD := Color("ffd23a")
const RED := Color("ec3038")
const CREAM := Color("fff2d6")
const PARTY := [Color("f0389a"), Color("2a62e0"), Color("17b9a6"), Color("ffd23a"), Color("ec3038"), Color("fff2d6"), Color("8a3ad8")]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Take the float apart", "city": "rio", "seconds": 26}

func start() -> void:
	s.parts = []
	for i in 4:
		s.parts.append(_part("wheel", i, SLOTS[i]))
		s.parts.append(_part("lamp", i, SLOTS[i]))
		s.parts.append(_part("plume", i, SLOTS[i]))
	s.loose = []      # parts that came off, still tumbling
	s.paper = []      # confetti, each [x, y, z, vx, vz, angle, spin, colour, age, long]
	s.pops = []
	s.hold = 0
	s.shake = 0
	s.beat = 0        # ticks since the last drum
	s.bar = 0         # drums so far
	s.pulse = 0.0
	s.low = [0.0, 0.0]     # how far the left and the right end have come down
	s.low_v = [0.0, 0.0]
	s.rock = 0.0
	s.bird = {"st": "up", "t": 0, "z": 172.0, "vz": 0.0, "hp": 9 if s.players == 1 else 14, "full": 9 if s.players == 1 else 14, "spot": 1, "hit": 0, "push": 0.0, "wing": -1, "tried": -1, "cling": 0}
	s.over = -1
	s.heroes[0].x = 130.0
	s.heroes[0].y = 430.0
	if s.players > 1:
		s.heroes[1].x = 830.0
		s.heroes[1].y = 430.0

func _part(kind: String, slot: int, x: float) -> Dictionary:
	var full := 2 if s.players == 1 else 4      # two players: twice the blows, so the float lasts as long
	return {"kind": kind, "slot": slot, "x": x, "drop": 0.0, "vd": 0.0, "to": 0.0, "hp": full, "full": full, "hit": 0, "push": 0.0}

func _period() -> int:
	return 44 if s.t < 480 else 38 if s.t < LAST_CALL else 34

func _down(x: float) -> float:        # how much lower the deck is at this place
	return lerpf(s.low[0], s.low[1], clampf((x + 230.0) / 460.0, 0.0, 1.0))

func _on_drum() -> bool:
	return s.beat <= 6 or s.beat >= _period() - 5

# ---------------------------------------------------------------- play

func tick(inputs: Array) -> void:
	_samba()           # the drums never wait
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 45)
	s.shake = maxi(s.shake - 1, 0)
	_confetti()
	if s.hold > 0:
		s.hold -= 1
		return
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		Hero.step(h, inputs[i] if s.over < 0 else 0)
		h.y = maxf(h.y, LINE + 8.0)
	var swing := 0.0 if s.t < 480 else 15.0 if s.t < LAST_CALL else 24.0
	s.rock = lerpf(s.rock, swing * sin(s.t * 0.045), 0.1) if s.over < 0 else float(s.rock) * 0.9
	for i in 2:        # the ends come down like on tired springs
		var gone := 0
		for one in [0, 1] if i == 0 else [2, 3]:
			gone += 0 if _alive("wheel", one) else 1
		var want := 17.0 * gone
		s.low_v[i] = (float(s.low_v[i]) + (want - float(s.low[i])) * 0.09) * 0.84
		s.low[i] += s.low_v[i]
	for p in s.parts:
		p.hit = maxi(p.hit - 1, 0)
		p.push *= 0.82
		if p.drop < p.to:
			p.vd += 0.8
			p.drop += p.vd
			if p.drop >= p.to:
				p.drop = p.to
				p.vd = 0.0
				p.push = 9.0
				s.shake = 5
				play("thud")
				_burst_paper(MID + p.x, 90.0, 6, 4.0)
	for o in s.loose:
		o.t += 1
		o.x += o.vx
		o.z += o.vz
		o.vz -= 0.55
		o.a += o.va
		if o.z < 16.0 and o.vz < 0.0:
			o.z = 16.0
			if o.vz < -3.0:
				play("clack")
				o.sq = 6               # it squashes and throws up a puff of paper dust
				_burst_paper(o.x, 18.0, 3, 2.5)
			o.vz *= -0.5
			o.vx *= 0.85
		o.sq = maxi(int(o.get("sq", 0)) - 1, 0)
	s.loose = s.loose.filter(func(o): return o.t < 100)
	if s.over >= 0:
		_ending()
		return
	if s.bird.st == "up":
		_hit_parts()
		if s.parts.is_empty() or s.t >= LAST_CALL:
			_give_in()
	else:
		_bird()
	if s.t >= SAMBA_END and s.over < 0:
		s.over = 0
		s.won = false
		play("whistle")

func _alive(kind: String, slot: int) -> bool:
	for p in s.parts:
		if p.kind == kind and p.slot == slot:
			return true
	return false

func _samba() -> void:
	s.pulse *= 0.87
	s.beat += 1
	var long := _period()
	if s.beat >= long:
		s.beat = 0
		s.bar += 1
		s.pulse = 1.0
		play("surdo" if int(s.bar) % 2 == 0 else "surdo_high")
	elif s.beat == long / 4 or s.beat == long * 3 / 4:
		play("tamborim")
	elif s.beat == long / 2:
		play("shaker")
		if int(s.bar) % 4 == 3:
			play("agogo")

func _burst_paper(x: float, z: float, n: int, force: float) -> void:
	for i in n:
		if s.paper.size() >= 210:
			return
		s.paper.append([x + rand_float(-18, 18), LINE + rand_float(2, 50), z + rand_float(-12, 12), rand_float(-1, 1) * force, rand_float(0.2, 1.0) * force * 1.3,
			rand_float(0, 6), rand_float(-0.3, 0.3), rand_int(0, 6), 0, rand_int(0, 7) == 0])

func _confetti() -> void:
	for b in s.paper:
		b[8] += 1
		if b[2] > 1.0:
			b[0] += b[3] + 0.8 * sin(b[8] * 0.13 + b[7])
			b[2] += b[4]
			b[3] *= 0.95
			b[4] = maxf(b[4] - 0.35, -2.1)
			b[5] += b[6]
		else:
			b[2] = 0.0
	s.paper = s.paper.filter(func(b): return b[8] < 170)

func _hit_parts() -> void:
	for h in s.heroes:
		if h.get("spent", -1) == h.swing:
			continue
		var best := {}
		for p in s.parts:       # one swing, one part: the nearest ahead
			var k: Array = KINDS[p.kind]
			var down: float = p.drop + (_down(p.x) if p.kind != "wheel" else 0.0)
			var x: float = MID + p.x + s.rock
			var seen: int = p.get("swing%d" % h.slot, -1)
			if Hero.touches(h, p, x, LINE + 10.0, k[2], k[0] - down, k[1] - down) == "":
				continue
			p["swing%d" % h.slot] = seen
			if best.is_empty() or absf(x - h.x) < absf(MID + float(best.x) + s.rock - h.x):
				best = p
		if best.is_empty():
			continue
		h.spent = h.swing
		var drum := _on_drum()
		best.hp -= 2 if drum else 1
		best.hit = 7
		best.push = h.dir * 15.0
		s.hold = 5 if drum else 3
		s.shake = 7 if drum else 4
		play("knock")
		if best.hp <= 0:
			_take_off(best, h, drum)
		else:
			s.pops.append({"x": MID + best.x - h.dir * 10.0, "y": LINE - _middle(best), "t": 0, "points": 0, "size": 30.0, "drum": false})
			_burst_paper(MID + best.x, _middle(best), 4, 4.0)

func _middle(p: Dictionary) -> float:
	var k: Array = KINDS[p.kind]
	return (k[0] + k[1]) * 0.5 - p.drop - (_down(p.x) if p.kind != "wheel" else 0.0)

func _take_off(p: Dictionary, h: Dictionary, drum: bool) -> void:
	var k: Array = KINDS[p.kind]
	var points: int = k[3] * (2 if drum else 1)
	var z := _middle(p)
	var x: float = MID + p.x + s.rock
	s.score[h.slot] += points
	s.pops.append({"x": x, "y": LINE - z, "t": 0, "points": points, "size": 85.0 if drum else 55.0, "drum": drum})
	s.loose.append({"kind": p.kind, "slot": p.slot, "x": x, "z": z, "vx": h.dir * rand_float(3, 6), "vz": rand_float(6, 10), "a": 0.0, "va": h.dir * rand_float(0.12, 0.24), "t": 0})
	_burst_paper(x, z, 26 if drum else 16, 9.0 if drum else 6.5)
	s.parts.erase(p)
	play("gold" if drum else "crack")
	if p.kind == "wheel":
		play("groan")
	elif p.kind == "lamp":         # the plume it carried comes down to the deck
		play("glass")
		for o in s.parts:
			if o.kind == "plume" and o.slot == p.slot:
				o.to = 88.0

func _give_in() -> void:           # the tower folds, the macaw comes down
	for p in s.parts:
		s.loose.append({"kind": p.kind, "slot": p.slot, "x": MID + p.x, "z": _middle(p), "vx": signf(p.x) * rand_float(2, 5), "vz": rand_float(3, 7), "a": 0.0, "va": signf(p.x) * 0.15, "t": 0})
		_burst_paper(MID + p.x, _middle(p), 5, 5.0)
	s.parts.clear()
	s.bird.st = "falling"
	s.bird.t = 0
	play("groan")
	play("squawk")

func _bird() -> void:
	var b: Dictionary = s.bird
	b.t += 1
	b.hit = maxi(b.hit - 1, 0)
	b.cling = maxi(int(b.get("cling", 0)) - 1, 0)
	b.push *= 0.84
	if b.st == "falling":
		if b.t > 24:
			b.vz += 0.75
			b.z -= b.vz
			if b.z <= 0.0:
				b.z = 0.0
				b.st = "angry"
				b.t = 0
				s.shake = 16
				s.hold = 4
				b.tried = int(s.bar)     # the wings wait for the next fourth drum
				play("crash")
				for x in [-170.0, -60.0, 60.0, 170.0]:
					_burst_paper(MID + x, 40.0, 11, 8.0)
		return
	# every fourth drum the wings
	# the drums never wait, so a freeze can cover the drum itself: compare the number of the drum, not s.beat == 0
	if b.wing < 0 and int(s.bar) != int(b.tried) and int(s.bar) % 4 == 0:
		b.tried = int(s.bar)
		b.wing = int(s.beat)     # a late start catches up, so the beat of the wings stays on the drums
		play("squawk")
	elif b.wing >= 0:
		b.wing += 1
		if b.wing == 44:
			play("flap")
		if b.wing >= 44 and b.wing < 52:
			for h in s.heroes:
				if absf(h.x - MID) < 175.0 and h.z < 34.0:
					var got := Hero.hurt(h, 0, MID)
					if got != "":
						play("clack" if got == "guard" else "knock")
		if b.wing > 66:
			b.wing = -1
	for h in s.heroes:
		if h.get("spent", -1) == h.swing:
			continue
		var spot: Array = SPOTS[b.spot]
		if Hero.touches(h, b, MID + s.rock, LINE + 10.0, 50.0, spot[0], spot[1]) == "":
			continue
		h.spent = h.swing
		var drum := _on_drum()
		var before: int = b.hp
		b.hp -= 2 if drum else 1
		if s.t < 1090 and b.hp < 2:   # there is always time to see it angry: it holds on, and shows it
			b.hp = 2
			b.cling = 26
			play("clack")
		b.hit = 8
		b.push = h.dir * 20.0
		s.hold = 5 if drum else 3
		s.shake = 9 if drum else 5
		var points := (200 if drum else 100) if b.hp < before else 0   # a blow it held off is worth nothing
		s.score[h.slot] += points
		var at: float = (spot[0] + spot[1]) * 0.5
		s.pops.append({"x": MID + s.rock - h.dir * 30.0, "y": LINE - at, "t": 0, "points": points, "size": 70.0 if drum else 42.0, "drum": drum})
		_burst_paper(MID + s.rock, at, 13 if drum else 7, 8.0)
		play("gold" if drum else "crack")
		play("knock")
		b.spot = (int(b.spot) + rand_int(1, 2)) % 3
		if b.hp <= 0:
			s.score[h.slot] += 1000
			s.over = 0
			s.won = true
			b.st = "splitting"
			s.hold = 12
			s.shake = 20
			play("squawk")
			return

func _ending() -> void:
	s.over += 1
	s.bird.hit = maxi(int(s.bird.hit) - 1, 0)    # the white flash of the last blow fades: red paper, then light from inside
	if s.won:
		if s.over < 34 and s.over % 8 == 0:
			_burst_paper(MID + rand_float(-60, 60), rand_float(60, 220), 6, 6.0)
			play("crack")
		if s.over == 34:
			s.bird.st = "gone"
			s.hold = 5
			s.shake = 26
			s.paper = s.paper.slice(maxi(0, s.paper.size() - 40))
			s.low_v = [-7.0, -7.0]     # the weight is gone: the deck springs up and settles
			_burst_paper(MID, 150.0, 165, 20.0)
			s.pops.append({"x": MID, "y": LINE - 150, "t": 0, "points": 1000, "size": 250.0, "drum": true})
			play("boom")
		if s.over > 44 and s.over % 12 == 0:
			var x := rand_float(120, 840)
			_burst_paper(x, 300.0, 8, 6.0)
			s.pops.append({"x": x, "y": rand_float(70, 190), "t": 0, "points": 0, "size": rand_float(45, 80), "drum": false})
			play("pop")
	if s.over == (48 if s.won else SHRUG_FROM + SHRUG):   # the macaw got away: a small shrug first, then the smile
		play("cheer")
		for h in s.heroes:
			Hero.cheer(h)

func finished() -> bool:
	return s.over >= 150

# ---------------------------------------------------------------- the simple player

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	if s.over >= 0:
		return 0
	if h.st == "jump":
		return Kit.KICK if h.t > 8 and h.air < 0 and s.t % 2 == 0 else 0
	if not h.st in ["idle", "walk", "guard"]:
		return 0
	var x := MID + float(s.rock)
	var low := 0.0
	var high := 0.0
	if s.bird.st != "up":
		if s.bird.st != "angry":
			return 0
		if s.bird.wing > 26 and s.bird.wing < 54:
			return Kit.GUARD
		low = SPOTS[s.bird.spot][0]
		high = SPOTS[s.bird.spot][1]
	else:
		var best := {}
		var least := 9999.0
		for o in s.parts:
			var far: float = absf(MID + o.x - h.x) + (0.0 if s.players == 1 or (float(o.x) < 0.0) == (p == 0) else 400.0) + (o.slot * 3.0)
			if o.kind == "plume" and _alive("lamp", o.slot) and p == 1:
				far += 40.0
			if far < least:
				least = far
				best = o
		if best.is_empty():
			return 0
		x += best.x
		var k: Array = KINDS[best.kind]
		var down: float = best.drop + (_down(best.x) if best.kind != "wheel" else 0.0)
		low = k[0] - down
		high = k[1] - down
	var side := -1.0 if h.x < x else 1.0
	if s.players > 1 and s.bird.st != "up":
		side = -1.0 if p == 0 else 1.0
	var dx: float = x + side * (134.0 if s.bird.st != "up" else 78.0) - h.x     # the macaw is wide: hit it from outside its wings
	var out := 0
	if absf(dx) > 13.0:
		out |= Kit.RIGHT if dx > 0.0 else Kit.LEFT
	if absf(426.0 + 6.0 * p - h.y) > 6.0:
		out |= Kit.DOWN if h.y < 426.0 + 6.0 * p else Kit.UP
	if out != 0:
		return out
	if h.dir != -int(side):
		return Kit.RIGHT if side < 0.0 else Kit.LEFT
	var button := Kit.KICK if high < 62.0 else Kit.JUMP if low > 160.0 else Kit.PUNCH
	var need := 11 if button == Kit.KICK else 14 if button == Kit.JUMP else 6
	var left: int = _period() - int(s.beat)
	if left > need + 2 and left < need + 24:      # nearly the drum: wait for it
		return 0
	return button if s.t % 2 == 0 else 0

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var jolt := Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * float(s.shake) * 0.4
	for b in s.paper:       # what already lies on the street
		if b[2] <= 1.0:
			_scrap(c, b)
	if s.bird.wing >= 0 and s.bird.wing < 52 and s.over < 0:
		var u := Kit.span(s.bird.wing, 0, 44)
		c.draw_set_transform(Vector2(MID, 436), 0.0, Vector2(1, 0.27))
		c.draw_circle(Vector2.ZERO, 185, Color(RED, 0.3 + 0.25 * u))
		c.draw_arc(Vector2.ZERO, 185, 0, TAU, 40, RED, 7)
		c.draw_arc(Vector2.ZERO, 185 * u, 0, TAU, 40, Color(1, 0.8, 0.7, 0.9), 7)
		c.draw_set_transform(Vector2.ZERO)
	_float(c, jolt)
	for o in s.loose:
		var fade := 1.0 - Kit.span(o.t, 84, 100)
		Kit.shadow(c, Vector2(o.x, LINE + 18), 60 * fade, o.z)
		if fade > 0.3:
			_piece(c, o.kind, o.slot, Vector2(o.x, LINE + 14 - o.z), o.a, fade, false, 0.0, 0.05 * float(o.get("sq", 0)), true)
	_rings(c)
	var order: Array = s.heroes.duplicate()
	order.sort_custom(func(a, b): return a.y < b.y)
	for h in order:
		var since: int = int(s.over) - SHRUG_FROM
		if s.over >= 0 and not s.won and since >= 0 and since < SHRUG:
			_shrug(c, h, s.t, Kit.swell(float(since) / SHRUG))
		else:
			Hero.draw(c, h, s.t)
	for b in s.paper:
		if b[2] > 1.0:
			_scrap(c, b)
	for p in s.pops:
		Kit.burst(c, Vector2(p.x, p.y), p.t, p.size, GOLD if p.drum else CREAM, int(p.x))
		if p.points > 0:
			var up := Kit.ease_out(Kit.span(p.t, 0, 14))
			var col := GOLD if p.drum else Color.WHITE
			Kit.text(c, str(p.points), Vector2(p.x, maxf(p.y - 22 - 36 * up, 64)), 36 if p.drum else 23, Color(col, 1.0 - Kit.span(p.t, 34, 45)))

func _scrap(c: CanvasItem, b: Array) -> void:
	var col: Color = PARTY[b[7]]
	col.a = 1.0 - Kit.span(b[8], 140, 170)
	var at := Vector2(b[0], b[1] - b[2])
	if b[9]:                 # a paper streamer
		var pts := PackedVector2Array()
		for i in 7:
			pts.append(at + Vector2(sin(b[8] * 0.2 + i * 1.1) * 5.0, i * (-6.0 if b[2] > 1.0 else 0.0)) + Vector2(i * 4.0 if b[2] <= 1.0 else 0.0, 0))
		c.draw_polyline(pts, col, 4)
		return
	var turn: float = b[5]
	var wide := Vector2.from_angle(turn) * 6.0
	var tall := Vector2(-wide.y, wide.x) * (0.25 + 0.55 * absf(cos(b[8] * 0.2 + b[7])))
	if b[2] <= 1.0:
		wide.y *= 0.4
		tall.y = 2.5
		tall.x = 1.0
	if absf(wide.cross(tall)) < 1.0:
		return
	c.draw_colored_polygon(PackedVector2Array([at - wide - tall, at + wide - tall, at + wide + tall, at - wide + tall]), col)

## The gold ring closes on the drum, only on the thing each fighter should hit now.
func _rings(c: CanvasItem) -> void:
	if s.over >= 0:
		return
	var u := float(s.beat) / _period()
	var spots := []
	if s.bird.st == "angry":
		var k: Array = SPOTS[s.bird.spot]
		spots.append(Vector2(MID + s.rock, LINE - (k[0] + k[1]) * 0.5))
	elif s.bird.st == "up":
		for h in s.heroes:
			var best := {}
			for p in s.parts:
				if best.is_empty() or absf(MID + p.x - h.x - h.dir * 50.0) + p.slot < absf(MID + best.x - h.x - h.dir * 50.0) + best.slot:
					best = p
			if not best.is_empty():
				spots.append(Vector2(MID + best.x + s.rock, LINE - _middle(best)))
	for at in spots:
		var r := 34.0 + 46.0 * (1.0 - u)
		var hot := u > 0.86 or u < 0.14
		c.draw_arc(at, 34, 0, TAU, 26, Kit.INK, 9)
		c.draw_arc(at, 34, 0, TAU, 26, Color.WHITE if hot else GOLD, 5)
		c.draw_arc(at, r, 0, TAU, 30, Color(GOLD, 0.25 + 0.75 * u), 4 + 3 * u)

func _float(c: CanvasItem, jolt: Vector2) -> void:
	var b: Dictionary = s.bird
	var bounce := 5.0 * float(s.pulse)
	var x0: float = MID + s.rock
	var tilt := atan2(float(s.low[1]) - float(s.low[0]), 460.0)
	var mid_low: float = (float(s.low[0]) + float(s.low[1])) * 0.5
	Kit.shadow(c, Vector2(x0, LINE + 8), 560)
	for p in s.parts:
		if p.kind == "wheel":
			_piece(c, "wheel", p.slot, Vector2(x0 + p.x + p.push * 0.3, LINE + 12 - 27), p.push * 0.03 + s.rock * 0.03, 1.0, p.hit > 3, p.full - p.hp)
	var deck := Vector2(x0, LINE + 12 - DECK + mid_low + bounce * 0.4) + jolt
	c.draw_set_transform(deck, tilt, Vector2.ONE)
	# the hull: the shared drawing of the deck, made as wide as the old one (about 500 px); mirrors and fringe stay on top
	Kit.Art.put(c, "party", "float_deck", Vector2(0, 40), Color.WHITE, 1.19)
	for i in 23:         # mirror tiles that take turns to shine
		var p := Vector2(-220 + i * 20, -6)
		var shine := 0.5 + 0.5 * sin(s.t * 0.14 + i * 1.9)
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -9), p + Vector2(8, 0), p + Vector2(0, 9), p + Vector2(-8, 0)]), GOLD.lerp(Color.WHITE, shine))
	for i in 24:         # fringe, one step behind the hull
		var x := -222.0 + i * 19.3
		var lag := sin(s.t * 0.09 + i * 0.5) * 3.0 - float(s.rock) * 0.25
		c.draw_line(Vector2(x, 22), Vector2(x + lag, 42 - bounce), Kit.INK, 11)
		c.draw_line(Vector2(x, 22), Vector2(x + lag, 40 - bounce), TEAL if i % 2 == 0 else GOLD, 7)
	# posts carry lamps, lamps carry plumes
	if b.st == "up":
		for i in 4:
			var lamp := _alive("lamp", i)
			var top := -82.0 if lamp else -40.0
			Kit.limb(c, Vector2(SLOTS[i], -22), Vector2(SLOTS[i] + (0.0 if lamp else 9.0), top), 6, 5, GOLD.darkened(0.12), 3)
	# the tower with the black and white waves of the promenade
	var fold := 0.0
	if b.st == "falling":
		fold = Kit.ease_in(Kit.span(b.t, 8, 38))
	elif b.st != "up":
		fold = 1.0
	if fold < 0.95:
		var tall := 100.0 * (1.0 - fold)
		var wide := 74.0 + 16 * fold
		var shiver := sin(s.t * 1.7) * 5.0 * float(b.st == "falling")
		Kit.shape(c, PackedVector2Array([Vector2(-wide, -22), Vector2(-wide + 12 + shiver, -22 - tall), Vector2(wide - 12 + shiver, -22 - tall), Vector2(wide, -22)]), CREAM, 4)
		for row in 4:
			var pts := PackedVector2Array()
			for j in 13:
				var w := (wide - 6 - row * 2.6) * (j / 6.0 - 1.0)
				pts.append(Vector2(w, -22 - tall * (0.16 + row * 0.23) + sin(j * 1.05 + row * 0.0) * 6.0 * (1.0 - fold)))
			c.draw_polyline(pts, Kit.INK, 9 * (1.0 - fold) + 1)
	else:                # what is left of it: broken boards of the deck
		Kit.Art.put(c, "party", "deck_broken", Vector2(-58, -16), Color.WHITE, 0.8)
		c.draw_set_transform(deck, tilt, Vector2(-1, 1))
		Kit.Art.put(c, "party", "deck_broken", Vector2(-52, -16), Color.WHITE, 0.7)
	c.draw_set_transform(Vector2.ZERO)
	for p in s.parts:
		if p.kind != "wheel":
			var z := _middle(p) + bounce * (0.8 if p.kind == "plume" else 0.3)
			if p.kind == "plume":
				z -= 38.0
			_piece(c, p.kind, p.slot, Vector2(x0 + p.x + p.push, LINE + 10 - z) + jolt, tilt + p.push * 0.02 + (0.05 * sin(s.t * 0.08 + p.slot) - float(s.rock) * 0.006 if p.kind == "plume" else 0.0), 1.0, p.hit > 3, p.full - p.hp)
	if b.st != "gone":
		var ground := LINE - 4.0 - DECK * 0.0
		var foot := Vector2(x0 + b.push, ground - b.z + (mid_low - 0.0 if b.st == "up" else 0.0) - bounce)
		_macaw(c, foot + jolt, tilt * 0.6 + b.push * 0.008)

func _piece(c: CanvasItem, kind: String, slot: int, at: Vector2, turn: float, fade: float, flash: bool, hurt: float, squash := 0.0, loose := false) -> void:
	c.draw_set_transform(at + Vector2(0, 30.0 * squash), turn, Vector2(1.0 + squash, 1.0 - squash) * (0.55 + 0.45 * fade))
	match kind:
		"wheel":          # the shared drawings: whole and cracked on the float, in two halves once it has fallen
			var tint := Color(3, 3, 3) if flash else Color(1, 1, 1, fade)
			if loose:
				Kit.Art.put(c, "party", "wheel_half_1", Vector2(-20, 31), tint, 0.75)
				Kit.Art.put(c, "party", "wheel_half_2", Vector2(24, 31), tint, 0.75)
			else:
				Kit.Art.put(c, "party", "wheel", Vector2(0, 31.5), tint, 0.75)
			if hurt >= 1.0:
				c.draw_polyline(PackedVector2Array([Vector2(-24, -10), Vector2(-10, -6), Vector2(-14, 6), Vector2(2, 14), Vector2(4, 26)]), Kit.INK, 4)
			if hurt >= 2.0:
				c.draw_polyline(PackedVector2Array([Vector2(22, -14), Vector2(10, -4), Vector2(16, 8)]), Kit.INK, 4)
		"lamp":           # a sun with a face of glass
			var glow := 0.5 + 0.5 * sin(s.t * 0.2 + slot * 1.7)
			if fade == 1.0 and s.over < 0:
				c.draw_circle(Vector2.ZERO, 40 + 5 * float(s.pulse), Color(1, 0.85, 0.3, 0.16 + 0.12 * glow))
			for i in 10:
				var d := Vector2.from_angle(i * TAU / 10.0 + 0.1)
				var n := d.orthogonal() * 8.0
				var far := 30.0 + 4.0 * float(i % 2) + 4.0 * float(s.pulse)
				c.draw_colored_polygon(PackedVector2Array([d * 15 + n * 1.3, d * (far + 4), d * 15 - n * 1.3]), Kit.INK)
				c.draw_colored_polygon(PackedVector2Array([d * 15 + n * 0.8, d * (far - 1), d * 15 - n * 0.8]), Color.WHITE if flash else Color("ff8a1e"))
			Kit.disc(c, Vector2.ZERO, 18, Color.WHITE if flash else GOLD.lerp(Color("fffbd0"), glow * 0.7), 3)
			c.draw_circle(Vector2(-6, -2), 2.5, Kit.INK)
			c.draw_circle(Vector2(6, -2), 2.5, Kit.INK)
			c.draw_arc(Vector2(0, 2), 7, 0.4, PI - 0.4, 7, Kit.INK, 3)
			if hurt >= 1.0:
				c.draw_polyline(PackedVector2Array([Vector2(-15, -9), Vector2(-3, -12), Vector2(-7, 2), Vector2(9, 4), Vector2(6, 16)]), Kit.INK, 3)
			if hurt >= 2.0:
				c.draw_polyline(PackedVector2Array([Vector2(14, -10), Vector2(4, -6), Vector2(8, 6)]), Kit.INK, 3)
		"plume":          # ostrich feathers, `at` is the root: three shared drawings, the fourth colour by tint
			var name: String = ["feather_1", "feather_2", "feather_3", "feather_2"][slot]
			var tint: Color = Color(3, 3, 3) if flash else [Color(0.85, 0.7, 1.25), Color.WHITE, Color(1.05, 0.8, 0.6), Color(0.55, 0.75, 1.45)][slot]
			for i in [0, 4, 1, 3, 2]:
				var a: float = -PI * 0.5 + (i - 2) * 0.27
				var wave := sin(s.t * 0.1 + i * 0.8 + slot) * 0.06
				var far := 84.0 - 8.0 * absf(i - 2.0)
				var k := far / 70.0 * (0.55 + 0.45 * fade)
				# the drawn feather leans 38 degrees to the right: turn it back, then along its own line
				c.draw_set_transform(at + Vector2(0, 30.0 * squash), turn + a + PI * 0.5 - 0.66 + wave, Vector2(k, k) * Vector2(1.0 + squash, 1.0 - squash))
				Kit.Art.put(c, "party", name, Vector2(14, 4), tint)
			c.draw_set_transform(at + Vector2(0, 30.0 * squash), turn, Vector2(1.0 + squash, 1.0 - squash) * (0.55 + 0.45 * fade))
			Kit.disc(c, Vector2(0, -2), 10, GOLD if hurt < 1.0 else RED, 3)
	c.draw_set_transform(Vector2.ZERO)

## The papier-mache macaw. `at` is between its claws; 215 px tall on the deck, smaller while it sits on the tower.
func _macaw(c: CanvasItem, at: Vector2, turn: float) -> void:
	var b: Dictionary = s.bird
	var big := 0.72 if b.st == "up" else 0.72 + 0.28 * Kit.span(b.t, 0, 40) if b.st == "falling" else 1.0
	var squash := 0.0
	if b.st == "angry":
		squash = 0.28 * Kit.swell(Kit.span(b.t, 0, 14)) + 0.03 * sin(s.t * 0.2)
	if b.st == "splitting":
		big += 0.2 * Kit.ease_in(Kit.span(s.over, 0, 34))
		turn += sin(s.t * 2.7) * 0.05
	var cling := float(b.get("cling", 0)) / 26.0   # it holds on: shakes its head, digs in its claws, a gold ring instead of the white flash
	turn += sin(s.t * 1.4) * 0.06 * cling
	var lift := 0.15          # wings: 0 folded, 1 high
	if b.wing >= 0:
		lift = Kit.ease_out(Kit.span(b.wing, 0, 26)) * 1.0 - 1.35 * Kit.ease_out(Kit.span(b.wing, 43, 49)) + 0.5 * Kit.ease_io(Kit.span(b.wing, 52, 66))
	elif b.st == "falling":
		lift = 0.7 + 0.3 * sin(s.t * 0.7)
	else:
		lift = 0.12 + 0.12 * float(s.pulse)
	var flash: bool = b.hit > 4 and cling == 0.0   # holding on shows the gold ring, not the white flash
	# the shared drawing, with open wings, is the whole bird: folded is narrow and low, raised is wide and high,
	# the beat throws it down and wide. It looks at the nearest fighter by turning round.
	var look := 1.0 if s.heroes[0].x > MID else -1.0
	if s.players > 1 and s.t % 240 > 120:
		look = 1.0 if s.heroes[1].x > MID else -1.0
	var wide := lerpf(0.62, 1.0, clampf(lift, 0.0, 1.0)) + 0.3 * clampf(-lift, 0.0, 1.0)
	var up := 1.0 + 0.16 * clampf(lift, 0.0, 1.0) - 0.18 * clampf(-lift, 0.0, 1.0)
	var rise := 26.0 * clampf(lift, 0.0, 1.0) - 14.0 * clampf(-lift, 0.0, 1.0)
	c.draw_set_transform(at + Vector2(0, -rise * big).rotated(turn), turn, Vector2(big * (1 + squash) * wide * look, big * (1 - squash) * up) * 1.25)
	Kit.Art.put(c, "party", "macaw", Vector2.ZERO, Color(3, 3, 3) if flash else Color.WHITE)
	if b.st != "up":          # an iron brow when it is angry, over the drawn eye
		c.draw_line(Vector2(76, -122), Vector2(102, -108), Kit.INK, 6)
	c.draw_set_transform(at, turn, Vector2(big * (1 + squash), big * (1 - squash)))
	if cling > 0.0:           # it holds on: a gold ring around it, and splinters of the deck where the claws dig in
		c.draw_arc(Vector2(0, -100), 112 + 26 * (1.0 - cling), 0, TAU, 40, Color(GOLD, cling), 7)
		for e in [-1.0, 1.0]:
			for k in 3:
				c.draw_line(Vector2(e * (30 + k * 12), 0), Vector2(e * (40 + k * 16), -10 - 8 * k * cling), Color("c9a46a"), 3)
	# the paper gives way: newspaper shows, then light
	var worn: float = 1.0 - float(b.hp) / b.full
	for i in int(worn * 9.0):   # on the belly and the wings only: the face of the drawing stays clean
		var p := Vector2(-26 + 52 * Kit.noise(i * 3 + 5), -104 + 68 * Kit.noise(i * 5 + 2))
		if i % 2 == 1:
			p = Vector2((1.0 if i % 4 == 1 else -1.0) * (62.0 + 46.0 * Kit.noise(i * 7 + 1)) * wide, -112 + 40 * Kit.noise(i * 11 + 3))
		var r := 11.0 + 5.0 * Kit.noise(i)
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(-r, -r * 0.5), p + Vector2(r * 0.2, -r), p + Vector2(r, 0), p + Vector2(r * 0.3, r), p + Vector2(-r * 0.7, r * 0.6)]), Color("e9e2cf"))
		for k in 3:
			c.draw_line(p + Vector2(-r * 0.5, -4 + k * 4), p + Vector2(r * 0.5, -5 + k * 4), Color("8d8794"), 1.5)
	if b.st == "splitting":
		var u := Kit.span(s.over, 0, 34)
		for i in 9:
			var d := Vector2.from_angle(i * TAU / 9.0 + 0.3)
			var n := d.orthogonal() * (4 + 13 * u)
			c.draw_colored_polygon(PackedVector2Array([Vector2(0, -100) + d * 12, Vector2(0, -100) + d * (70 + 170 * u) + n, Vector2(0, -100) + d * (70 + 170 * u) - n]), Color(1, 0.95, 0.6, 0.85))
		c.draw_circle(Vector2(0, -100), 20 + 40 * u, Color(1, 1, 0.9, 0.9))
	c.draw_set_transform(Vector2.ZERO)

## A small shrug, for the ending when the big last thing got away: the kit's fighter, drawn as Hero.draw draws it,
## with the shoulders up, the head a little sunk and both hands out, palms up. k goes 0 -> 1 -> 0.
func _shrug(c: CanvasItem, h: Dictionary, clock: int, k: float) -> void:
	Kit.shadow(c, Vector2(h.x, h.y), 78, h.z)
	var breath := sin(clock * 0.09 + h.slot) * 1.5
	var hip := Vector2(-2, 86)
	var chest := Vector2(3, 134 + breath + 4.0 * k)
	var head := Vector2(9 + 3.0 * k, 163 + breath - 3.0 * k)
	var hand_a := Vector2(34, 128).lerp(Vector2(52, 146), k)
	var hand_b := Vector2(24, 116).lerp(Vector2(-34, 144), k)
	var foot_a := Vector2(20, 7)
	var foot_b := Vector2(-22, 7)
	var cloth: Color = Hero.CLOTH[h.slot]
	var trim: Color = Hero.TRIM[h.slot]
	var skin := Color("d9a074")
	var dark := cloth.darkened(0.35)
	c.draw_set_transform(Vector2(h.x, h.y - h.z), 0.0, Vector2(h.dir, 1))
	hip = Vector2(hip.x, -hip.y)
	chest = Vector2(chest.x, -chest.y)
	head = Vector2(head.x, -head.y)
	hand_a = Vector2(hand_a.x, -hand_a.y)
	hand_b = Vector2(hand_b.x, -hand_b.y)
	foot_a = Vector2(foot_a.x, -foot_a.y)
	foot_b = Vector2(foot_b.x, -foot_b.y)
	var elbow_b := Kit.joint(chest + Vector2(-9, 3), hand_b, 35, 35, -1)
	Kit.limb(c, chest + Vector2(-9, 3), elbow_b, 9, 8, skin.darkened(0.18))
	Kit.limb(c, elbow_b, hand_b, 8, 7, skin.darkened(0.18))
	Kit.disc(c, hand_b, 10, trim.darkened(0.2))
	var knee_b := Kit.joint(hip + Vector2(-7, 0), foot_b, 43, 43, 1)
	Kit.limb(c, hip + Vector2(-7, 0), knee_b, 14, 11, dark.darkened(0.2))
	Kit.limb(c, knee_b, foot_b, 11, 8, dark.darkened(0.2))
	Kit.limb(c, foot_b, foot_b + Vector2(13, 1), 8, 6, trim.darkened(0.25))
	var knee_a := Kit.joint(hip + Vector2(6, 0), foot_a, 43, 43, 1)
	Kit.limb(c, hip + Vector2(6, 0), knee_a, 15, 12, dark)
	Kit.limb(c, knee_a, foot_a, 12, 8, dark)
	Kit.limb(c, foot_a, foot_a + Vector2(14, 1), 8, 6, trim)
	Kit.limb(c, hip, chest, 16, 21, cloth)
	c.draw_line(hip + Vector2(-15, -5), hip + Vector2(15, -5), trim, 6)
	var wave := sin(clock * 0.17) * 6
	for i in 2:
		var tail := PackedVector2Array([head + Vector2(-15, -5), head + Vector2(-29, 1 + i * 7 - wave * 0.4), head + Vector2(-43, 7 + i * 9 - wave)])
		c.draw_polyline(tail, Kit.INK, 8)
		c.draw_polyline(tail, trim, 4)
	Kit.limb(c, chest + Vector2(2, -12), head, 7, 7, skin)
	Kit.disc(c, head, 17, skin)
	c.draw_line(head + Vector2(-17, -5), head + Vector2(17, -7), trim, 7)
	var elbow_a := Kit.joint(chest + Vector2(7, 3), hand_a, 35, 35, -1)
	Kit.limb(c, chest + Vector2(7, 3), elbow_a, 10, 9, skin)
	Kit.limb(c, elbow_a, hand_a, 9, 8, skin)
	Kit.disc(c, hand_a, 11, trim)
	c.draw_set_transform(Vector2.ZERO)

func make_sounds() -> Dictionary:
	return {
		"surdo": Synth.mix([Synth.tone(92, 58, 0.42, 0.75), Synth.hiss(0.03, 0.2, 0.6)]),
		"surdo_high": Synth.mix([Synth.tone(128, 84, 0.3, 0.6), Synth.hiss(0.03, 0.2, 0.6)]),
		"tamborim": Synth.mix([Synth.tone(760, 610, 0.06, 0.22, "triangle"), Synth.hiss(0.03, 0.22, 0.05)]),
		"shaker": Synth.after(Synth.hiss(0.07, 0.16, 0.0), Synth.hiss(0.05, 0.1, 0.0), 0.07),
		"agogo": Synth.after(Synth.tone(1175, 1170, 0.14, 0.16, "triangle"), Synth.tone(880, 876, 0.2, 0.16, "triangle"), 0.13),
		"knock": Synth.mix([Synth.tone(240, 95, 0.12, 0.55, "triangle"), Synth.hiss(0.05, 0.4, 0.25)]),
		"crack": Synth.mix([Synth.hiss(0.22, 0.5, 0.15), Synth.after(Synth.tone(420, 160, 0.08, 0.35, "saw"), Synth.tone(310, 110, 0.1, 0.3, "saw"), 0.06)]),
		"gold": Synth.mix([Synth.hiss(0.24, 0.45, 0.15), Synth.after(Synth.tone(1047, 1047, 0.12, 0.26, "triangle"), Synth.tone(1568, 1568, 0.4, 0.28, "triangle"), 0.07)]),
		"glass": Synth.after(Synth.after(Synth.tone(2600, 2300, 0.1, 0.16), Synth.tone(3200, 2900, 0.1, 0.13), 0.05), Synth.tone(2100, 1900, 0.16, 0.12), 0.11),
		"groan": Synth.mix([Synth.tone(190, 72, 0.5, 0.28, "saw", 0.08), Synth.tone(97, 60, 0.4, 0.4)]),
		"thud": Synth.mix([Synth.tone(105, 46, 0.2, 0.6), Synth.hiss(0.1, 0.3, 0.7)]),
		"clack": Synth.mix([Synth.tone(520, 300, 0.05, 0.25, "triangle"), Synth.hiss(0.03, 0.2, 0.2)]),
		"crash": Synth.mix([Synth.hiss(0.6, 0.6, 0.55), Synth.tone(100, 34, 0.45, 0.8), Synth.after(Synth.hiss(0.1, 0.4, 0.1), Synth.hiss(0.16, 0.35, 0.2), 0.15)]),
		"squawk": Synth.after(Synth.mix([Synth.tone(620, 1150, 0.16, 0.28, "saw"), Synth.hiss(0.14, 0.2, 0.2)]), Synth.mix([Synth.tone(1200, 520, 0.28, 0.32, "saw"), Synth.hiss(0.2, 0.2, 0.2)]), 0.15),
		"flap": Synth.mix([Synth.hiss(0.3, 0.55, 0.75), Synth.tone(240, 70, 0.22, 0.4)]),
		"whistle": Synth.after(Synth.tone(2350, 2300, 0.18, 0.2, "square"), Synth.tone(2350, 2250, 0.6, 0.2, "square"), 0.22),
		"boom": Synth.mix([Synth.tone(140, 28, 0.8, 0.85), Synth.hiss(0.8, 0.6, 0.5), Synth.tone(1047, 1047, 0.7, 0.15, "triangle")]),
		"pop": Synth.mix([Synth.tone(500, 900, 0.05, 0.3), Synth.hiss(0.2, 0.2, 0.1)]),
		"cheer": Synth.after(Synth.after(Synth.mix([Synth.tone(440, 440, 0.16, 0.22, "square"), Synth.tone(554, 554, 0.16, 0.2, "square")]), Synth.mix([Synth.tone(494, 494, 0.24, 0.22, "square"), Synth.tone(622, 622, 0.24, 0.2, "square")]), 0.2), Synth.mix([Synth.tone(659, 659, 1.0, 0.26, "square"), Synth.tone(831, 831, 1.0, 0.2, "square"), Synth.tone(330, 330, 1.0, 0.3, "triangle")]), 0.42),
	}
