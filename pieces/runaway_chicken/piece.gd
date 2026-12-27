extends "res://kit/piece.gd"
## THE RUNAWAY CHICKEN, a party game for one to four friends, on the market street of Salvador.
## Storyboard
##   0 s     She comes out of a basket, looks left, looks right. An arrow over each head.
##   Run     She runs in curves, faster than everybody, and turns away from walls. After a while she needs a breath.
##   Feint   She stops, scratches, looks away. Who jumps at her now: one step to the side, and there he lies. Two of them: a heap,
##           and she stands on top of it.
##   Catch   Guard opens the arms: she runs into them. Jump or kick is a dive. In the arms she gives 10 points a second.
##   Carry   Slower legs. She wriggles, feathers fly: left and right in turn calm her.
##   Shove   A punch or kick at the one who carries: she flies off, flutters, lands on an awning, on a head or far away, and looks
##           down at everybody. Who catches her in the air gets 30 more. A blow at her: she jumps and scolds, nothing else.
##   12 s    With four her sister arrives.
##   23 s    She sits down in the middle of the street. Everybody comes close. An egg. The nearest gets it, 50; it cracks, a chick
##           looks out and follows him everywhere.
const PLAY := 1380
const LAY := 1500               # the egg is there
const HATCH := 1548
const LAST := 1690
const STALLS := [150.0, 480.0, 810.0]
const TOP := 168.0              # the awnings are so high
const GRAINS := 7

func info() -> Dictionary:
	return {"kind": "bonus", "title": "The runaway chicken", "city": "salvador", "seconds": 28, "versus": true, "players": 4}

func start() -> void:
	s.luck = rand_int(0, 9999)
	if s.players == 1:
		s.rival = 0
		s.heroes.append(Hero.make(1, 700.0, 420.0, -1))
	var n: int = s.heroes.size()
	s.me = []
	for i in n:
		var place: int = (i + int(s.luck)) % n
		var a := TAU * (place + (0.5 if n == 4 else 0.0)) / n
		var h: Dictionary = s.heroes[i]
		h.x = 480.0 + cos(a) * 340.0
		h.y = 420.0 + sin(a) * 46.0
		h.dir = 1 if h.x < 480.0 else -1
		s.me.append({"old": 0, "hen": -1, "wild": 0.0, "held": 0, "side": 0, "dive": 0, "points": 0, "part": 0, "calm": 0, "miss": 0})
	s.hens = [_hen(480.0, 420.0, 0)]
	s.grains = []
	for q in GRAINS:
		s.grains.append({"x": rand_float(120, 840), "y": rand_float(372, 474), "kind": q % 3})
	s.pops = []
	s.down = []                 # feathers in the air
	s.hold = 0
	s.egg = {"on": false, "x": 480.0, "y": 424.0, "who": -1}
	s.chick = {"x": 0.0, "y": 0.0, "dir": 1, "t": 0}
	s.best = []
	_count()

func _hen(x: float, y: float, kind: int) -> Dictionary:
	return {"kind": kind, "x": x, "y": y, "z": 0.0, "vx": 0.0, "vy": 0.0, "vz": 0.0, "dir": 1, "st": "look", "t": 0, "long": 70, "breath": 130, "by": -1,
		"walk": 0.0, "lag": 0.0, "look": 1, "bend": 0.0, "on": -1, "near": 0, "mad": 0, "dream": false, "from": Vector3.ZERO, "to": Vector3.ZERO}

func _count() -> void:
	for i in s.heroes.size():
		if i < s.players:
			s.score[i] = s.me[i].points
		else:
			s.rival = s.me[i].points

func _pop(x: float, y: float, n: int, who: int) -> void:
	s.pops.append({"x": x, "y": y, "t": 0, "n": n, "who": who})

func _feathers(x: float, y: float, z: float, many: int, kind: int) -> void:
	for q in many:
		s.down.append({"x": x + rand_float(-16, 16), "y": y, "z": z + rand_float(0, 26), "vx": rand_float(-2.6, 2.6), "vz": rand_float(0.5, 4.0), "t": rand_int(0, 20), "kind": kind})

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 54)
	for f in s.down:
		f.t += 1
		f.vx *= 0.95
		f.vz = maxf(f.vz - 0.2, -0.9)
		f.x += f.vx + sin(f.t * 0.16) * 0.9
		f.z = maxf(f.z + f.vz, 0.0)
	s.down = s.down.filter(func(f): return f.t < 95)
	if s.hold > 0:
		s.hold -= 1
		s.t -= 1                                        # a stop does not eat a moment of the game
		return
	if s.t == 720 and s.heroes.size() == 4:
		var sister := _hen(-40.0 if rand_int(0, 1) == 0 else 1000.0, 420.0, 1)
		sister.st = "run"
		sister.dir = 1 if sister.x < 480.0 else -1
		sister.vx = 4.0 * sister.dir
		s.hens.append(sister)
		play("cackle")
	var hands := []
	for i in s.heroes.size():
		hands.append(inputs[i] if i < s.players else _think(i))
	for q in s.heroes.size():
		var i: int = (q + int(s.t)) % s.heroes.size()
		_player(i, hands[i])
	_part()
	_blows()
	for k in s.hens.size():
		_hen_tick(k)
	if s.t == PLAY:
		_sit_down()
	if s.t >= PLAY:
		_the_egg()
	_count()

func finished() -> bool:
	return s.t >= LAST

# ---------------------------------------------------------------- the friends

func _player(i: int, input: int) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var pressed: int = input & ~int(m.old)
	m.old = input
	m.calm = maxi(int(m.calm) - 1, 0)
	if s.t >= LAY:                                          # everybody stops and looks
		if h.st != "cheer":
			m.dive = 0
			h.z = 0.0
			Hero.step(h, 0)
		else:
			h.t += 1
		return
	if m.dive > 0:                                          # through the air, on the belly, up again
		m.dive += 1
		if m.dive < 15:
			h.x = clampf(h.x + 7.6 * h.dir, 34.0, 926.0)
			h.z = 26.0 * Kit.swell(m.dive / 15.0)
		elif m.dive == 15:
			h.z = 0.0
			play("flop")
			_dust(h)
		elif m.dive >= 56:
			m.dive = 0
			h.st = "idle"
			h.t = 0
		return
	if h.st in ["idle", "walk", "guard"] and m.hen < 0 and pressed & (Kit.JUMP | Kit.KICK) and s.t > 60:
		if not (pressed & Kit.KICK and _carrier_near(i)):   # a kick at somebody who carries her is a shove
			m.dive = 1
			h.st = "idle"
			var dx := int(input & Kit.RIGHT != 0) - int(input & Kit.LEFT != 0)
			if dx != 0:
				h.dir = dx
			play("dive")
			return
	var x: float = h.x
	var y: float = h.y
	Hero.step(h, input & ~Kit.JUMP if m.hen < 0 else input & (Kit.LEFT | Kit.RIGHT | Kit.UP | Kit.DOWN))
	if m.hen < 0:
		return
	if h.st == "hurt":
		return
	h.x = x + (h.x - x) * 0.74                              # with a chicken in the arms nobody is fast
	h.y = y + (h.y - y) * 0.74
	var side := int(input & Kit.RIGHT != 0) - int(input & Kit.LEFT != 0)
	if side != 0 and side != m.side:                        # left, right, left: that calms her
		m.side = side
		m.wild = maxf(m.wild - 0.115, 0.0)
		m.calm = 16
	m.held += 1
	m.wild += 0.0052 + 0.00003 * m.held
	m.part += 1
	if m.part >= 6:
		m.part = 0
		m.points += 1
	if m.held % 60 == 0:
		_pop(h.x, h.y - 200.0, 10, i)
		play("coin")
	if m.wild >= 1.0:
		_let_go(i, false)

func _carrier_near(i: int) -> bool:
	for j in s.heroes.size():
		if j != i and s.me[j].hen >= 0 and absf(s.heroes[j].x - s.heroes[i].x) < 180.0 and absf(s.heroes[j].y - s.heroes[i].y) < 34.0:
			return true
	return false

func _dust(h: Dictionary) -> void:
	for q in 5:
		s.down.append({"x": h.x + 40.0 * h.dir + rand_float(-40, 40), "y": h.y, "z": 2.0, "vx": rand_float(-2, 2), "vz": rand_float(0.4, 1.6), "t": 60, "kind": 2})

func _part() -> void:
	for i in s.heroes.size():
		for j in i:
			var a: Dictionary = s.heroes[j]
			var b: Dictionary = s.heroes[i]
			if absf(a.x - b.x) < 58.0 and absf(a.y - b.y) < 17.0 and s.me[i].dive == 0 and s.me[j].dive == 0:
				var way := 1.0 if b.x > a.x or b.x == a.x and int(s.luck) % 2 == 0 else -1.0
				a.x -= way * 1.8
				b.x += way * 1.8

func _blows() -> void:
	var blows := []
	for i in s.heroes.size():
		if s.me[i].hen >= 0:
			continue
		for j in s.heroes.size():
			var o: Dictionary = s.heroes[j]
			if s.me[j].hen >= 0 and s.me[j].held < 50:          # he has only just caught her: a moment of peace
				continue
			if i != j and s.me[j].dive == 0 and Hero.touches(s.heroes[i], o, o.x, o.y, 22.0, 0.0, 170.0) != "":
				blows.append([i, j])
		for hen in s.hens:
			if hen.st in ["walk", "run", "feint", "look"] and Hero.touches(s.heroes[i], hen, hen.x, hen.y, 20.0, 0.0, 60.0) != "":
				hen.st = "scold"                            # nobody ever hits her: she jumps and tells him what she thinks
				hen.t = 0
				hen.mad = 60
				hen.vx = 0.0
				hen.vy = 0.0
				hen.look = 1 if s.heroes[i].x > hen.x else -1
				_feathers(hen.x, hen.y, 40.0, 3, hen.kind)
				play("scold")
	for b in blows:
		var from: Dictionary = s.heroes[b[0]]
		if Hero.hurt(s.heroes[b[1]], 0, from.x, false) == "hit":
			s.heroes[b[1]].blink = 34
			s.hold = 3
			play("shove")
			if s.me[b[1]].hen >= 0:
				_let_go(b[1], true)

## She is out of the arms: far, onto an awning, or onto somebody's head.
func _let_go(i: int, shoved: bool) -> void:
	var m: Dictionary = s.me[i]
	var h: Dictionary = s.heroes[i]
	var hen: Dictionary = s.hens[m.hen]
	m.hen = -1
	m.wild = 0.0
	hen.by = -1
	hen.st = "fly"
	hen.t = 0
	hen.on = -1
	hen.z = 118.0
	hen.x = h.x
	hen.y = h.y
	var pick := rand_int(0, 9)
	var to := Vector2(clampf(h.x + (rand_float(260, 470)) * (1.0 if rand_int(0, 1) == 0 else -1.0), 70.0, 890.0), rand_float(372, 474))
	var up := 0.0
	hen.long = 62
	if pick < 4:                                            # an awning
		var k := rand_int(0, 2)
		to = Vector2(STALLS[k] + rand_float(-40, 40), 352.0)
		up = TOP
	elif pick < 6 and s.heroes.size() > 1:
		hen.on = (i + rand_int(1, s.heroes.size() - 1)) % s.heroes.size()
		to = Vector2(s.heroes[hen.on].x, s.heroes[hen.on].y)
		up = 178.0
	hen.from = Vector3(hen.x, hen.y, hen.z)
	hen.to = Vector3(to.x, to.y, up)
	hen.dir = 1 if to.x > hen.x else -1
	_feathers(hen.x, hen.y, 110.0, 7 if shoved else 4, hen.kind)
	play("cackle")

func _catch(i: int, k: int, air: bool) -> void:
	var m: Dictionary = s.me[i]
	var hen: Dictionary = s.hens[k]
	m.hen = k
	m.wild = 0.0
	m.held = 0
	m.part = 0
	m.side = 0
	m.dive = 0
	hen.st = "held"
	hen.by = i
	hen.t = 0
	hen.z = 0.0
	s.heroes[i].blink = 2
	s.heroes[i].z = 0.0
	s.heroes[i].st = "idle"
	s.heroes[i].t = 0
	s.hold = 4
	_feathers(s.heroes[i].x, s.heroes[i].y, 110.0, 5, hen.kind)
	if air:
		m.points += 30
		_pop(s.heroes[i].x, s.heroes[i].y - 210.0, 30, i)
		play("wow")
	else:
		play("catch")

# ---------------------------------------------------------------- the hen, who thinks

func _hen_tick(k: int) -> void:
	var hen: Dictionary = s.hens[k]
	hen.t += 1
	hen.mad = maxi(int(hen.mad) - 1, 0)
	hen.lag = lerpf(hen.lag, clampf(-hen.vx * 0.12 * hen.dir - 0.03 * hen.vz, -0.9, 0.9), 0.16)
	match hen.st:
		"held":
			var h: Dictionary = s.heroes[hen.by]
			hen.x = h.x
			hen.y = h.y
			hen.dir = h.dir
			if hen.t % 40 == 0:
				hen.look = -int(hen.look)
			if s.me[hen.by].wild > 0.6 and hen.t % 12 == 0:
				_feathers(h.x, h.y, 120.0, 1, hen.kind)
			if hen.t % 52 == 30:
				play("bok")
			return
		"fly":
			_fly(hen)
			_reach(k)
			return
		"perch":
			if hen.on >= 0:
				hen.x = s.heroes[hen.on].x
				hen.y = s.heroes[hen.on].y
				if s.me[hen.on].dive > 0 or s.heroes[hen.on].st == "hurt":
					hen.t = hen.long
			if hen.t % 22 == 0:
				hen.look = -int(hen.look)
				if rand_int(0, 2) == 0:
					play("bok")
			if hen.t >= hen.long:
				var to := Vector3(clampf(hen.x + rand_float(-260, 260), 80, 880), rand_float(380, 470), 0.0)
				hen.st = "fly"
				hen.t = 0
				hen.long = 40
				hen.on = -1
				hen.from = Vector3(hen.x, hen.y, hen.z)
				hen.to = to
				hen.dir = 1 if to.x > hen.x else -1
				play("flap")
			return
		"scold":
			hen.z = 34.0 * Kit.swell(Kit.span(hen.t % 16, 0, 14))
			if hen.t >= 32:
				_start_run(hen)
				hen.z = 0.0
			return
		"egg":
			return
		"look":
			if hen.t % 18 == 0:
				hen.look = -int(hen.look)
			if hen.long == 26 and hen.t == 14:
				_on_the_heap(hen)
			if hen.t > hen.long:
				_start_run(hen)
		"feint":
			_feint(hen)
		"side":                                             # one step to the side
			hen.x += hen.vx
			hen.y += hen.vy
			hen.z = 20.0 * Kit.swell(hen.t / 13.0)
			hen.walk += 2.0
			if hen.t >= 13:
				hen.z = 0.0
				hen.st = "look"
				hen.t = 0
				hen.long = 26
				_on_the_heap(hen)
		"run":
			_run(hen)
	hen.x = clampf(hen.x, 44.0, 916.0) if s.t > 760 or hen.kind == 0 else clampf(hen.x, -60.0, 1020.0)
	hen.y = clampf(hen.y, 364.0, 480.0)
	_reach(k)

func _start_run(hen: Dictionary) -> void:
	hen.st = "run"
	hen.t = 0
	hen.long = rand_int(70, 140)
	hen.bend = rand_float(-1.0, 1.0)

## She flees from everybody at once, more from whoever comes fast and from whoever is ahead; open arms frighten her less.
func _run(hen: Dictionary) -> void:
	var away := Vector2.ZERO
	var near := 1e9
	var top := 0
	for m in s.me:
		top = maxi(top, m.points)
	for i in s.heroes.size():
		var h: Dictionary = s.heroes[i]
		var d := Vector2(hen.x - h.x, (hen.y - h.y) * 2.0)
		var far := maxf(d.length(), 8.0)
		near = minf(near, far)
		var fear := 130.0 / far
		if h.st == "guard":
			fear *= 0.2
		if s.me[i].dive > 14:
			fear *= 0.3
		if s.me[i].points == top and top > 60 and s.heroes.size() == 2:
			fear *= 1.35
		away += d / far * fear * fear
	away.x += 2.4 * (Kit.span(120.0 - hen.x, 0, 100) - Kit.span(hen.x - 840.0, 0, 100))
	away.y += 2.0 * (Kit.span(386.0 - hen.y, 0, 26) - Kit.span(hen.y - 456.0, 0, 26))
	for g in s.grains:                                      # a sweet corn on the ground
		var d := Vector2(g.x - hen.x, (g.y - hen.y) * 2.0)
		if d.length() < 170.0 and near > 150.0:
			away += d.normalized() * 0.45
		if d.length() < 18.0:
			g.x = rand_float(120, 840)
			g.y = rand_float(372, 474)
			play("peck")
	if hen.t % 38 == 0:
		hen.bend = rand_float(-1.0, 1.0)
	var way := away.normalized() if away.length() > 0.02 else Vector2(hen.dir, 0)
	way = way.rotated(0.75 * hen.bend + 0.5 * sin(hen.t * 0.13))        # never in a straight line
	var tired: bool = hen.breath <= 0
	var fast := 2.3 if tired else 4.9 if near < 190.0 else 2.9
	hen.breath = mini(int(hen.breath) + (3 if near > 190.0 or tired else -1), 150) if not tired else int(hen.breath)
	if tired:
		hen.near += 1
		if hen.near > 46:
			hen.near = 0
			hen.breath = 150
	hen.vx = lerpf(hen.vx, way.x * fast, 0.17)
	hen.vy = lerpf(hen.vy, way.y * fast * 0.55, 0.17)
	hen.x += hen.vx
	hen.y += hen.vy
	hen.walk += Vector2(hen.vx, hen.vy).length() * 0.45
	if absf(hen.vx) > 0.5:
		hen.dir = 1 if hen.vx > 0.0 else -1
	hen.look = hen.dir
	var watch := 0                                          # she loves it when somebody looks
	for h in s.heroes:
		if absf(h.x - hen.x) < 330.0:
			watch += 1
	if hen.t >= hen.long - (50 if watch > 1 else 0) and near > 74.0:                   # a stop, a scratch, a look away
		hen.st = "feint"
		hen.t = 0
		hen.dream = rand_int(0, 5) == 0                     # now and then she really looks away
		hen.near = 0
		hen.long = rand_int(110, 150)
		hen.vx = 0.0
		hen.vy = 0.0
		play("bok")

func _feint(hen: Dictionary) -> void:
	if hen.t == 26:
		hen.look = -int(hen.dir)
	if hen.t % 17 == 9 and hen.t > 28:
		play("scratch")
	for i in s.heroes.size():
		var h: Dictionary = s.heroes[i]
		var d: int = s.me[i].dive
		var ahead: float = (hen.x - h.x) * h.dir
		if not hen.dream and d >= 3 and d <= 13 and ahead > -10.0 and ahead < 105.0 and absf(h.y - hen.y) < 34.0:
			hen.st = "side"
			hen.t = 0
			var up := 1.0 if hen.y < 420.0 else -1.0
			hen.vy = 3.4 * up
			hen.vx = -1.6 * h.dir
			hen.look = -h.dir
			play("hop")
			return
		if h.st == "walk" and d == 0 and Vector2(h.x - hen.x, (h.y - hen.y) * 2.0).length() < 38.0:       # too near
			_start_run(hen)
			return
	if hen.t >= hen.long:
		_start_run(hen)

## Two or more lie there: the best place in the street is on top of them.
func _on_the_heap(hen: Dictionary) -> void:
	var lie := []
	for i in s.heroes.size():
		var h: Dictionary = s.heroes[i]
		if s.me[i].dive > 0 and Vector2(h.x + 40.0 * h.dir - hen.x, (h.y - hen.y) * 1.5).length() < 170.0:
			lie.append(i)
	if lie.size() < 2:
		return
	var at := Vector2.ZERO
	for i in lie:
		at += Vector2(s.heroes[i].x + 30.0 * s.heroes[i].dir, s.heroes[i].y) / lie.size()
		s.me[i].dive = mini(int(s.me[i].dive), 24)          # they need a moment
	hen.st = "fly"
	hen.t = 0
	hen.on = -1
	hen.long = 20
	hen.from = Vector3(hen.x, hen.y, 0.0)
	hen.to = Vector3(at.x, at.y + 3.0, 44.0)
	play("cackle")

func _fly(hen: Dictionary) -> void:
	var u := clampf(hen.t / float(hen.long), 0.0, 1.0)
	if hen.on >= 0:
		hen.to = Vector3(s.heroes[hen.on].x, s.heroes[hen.on].y, 178.0)
	var a: Vector3 = hen.from
	var b: Vector3 = hen.to
	hen.vx = (b.x - a.x) / hen.long
	hen.x = lerpf(a.x, b.x, u)
	hen.y = lerpf(a.y, b.y, u)
	hen.z = lerpf(a.z, b.z, u) + (70.0 if hen.long > 30 else 34.0) * Kit.swell(u)
	if hen.t % 9 == 0:
		play("flap")
	if u < 1.0:
		return
	hen.vx = 0.0
	hen.t = 0
	hen.near = 0
	if b.z > 10.0:
		hen.st = "perch"
		hen.long = 34 if b.z < 60.0 else rand_int(48, 74)
		play("bok")
	else:
		hen.z = 0.0
		hen.breath = 120
		_start_run(hen)

## Whose arms are there?
func _reach(k: int) -> void:
	var hen: Dictionary = s.hens[k]
	if s.t < 60 or s.t >= PLAY or hen.st in ["side", "scold", "held", "egg", "perch"]:
		return
	for q in s.heroes.size():
		var i: int = (q + int(s.t)) % s.heroes.size()
		var h: Dictionary = s.heroes[i]
		var m: Dictionary = s.me[i]
		if m.hen >= 0 or h.st == "hurt" or absf(h.y - hen.y) > 27.0:
			continue
		var ahead: float = (hen.x - h.x) * h.dir
		var air: bool = hen.st == "fly"
		if air and (hen.t < 30 and hen.long > 30 or hen.z > 205.0):
			continue
		if h.st == "guard" and m.dive == 0 and h.t > 3 and ahead > -22.0 and ahead < 54.0:
			_catch(i, k, air)
			return
		if hen.st == "feint" and not hen.dream or hen.st == "look" and hen.long == 26:
			continue
		if m.dive >= 4 and m.dive <= 17 and ahead > 10.0 and ahead < 88.0 and hen.z < 70.0:
			_catch(i, k, air)
			return

# ---------------------------------------------------------------- the egg

func _sit_down() -> void:
	for i in s.me.size():
		s.me[i].hen = -1
	var at := Vector2(rand_float(330, 630), 424.0)
	s.egg.x = at.x
	s.egg.y = at.y
	for k in s.hens.size():
		var hen: Dictionary = s.hens[k]
		var high: float = 118.0 if hen.st == "held" else hen.z
		hen.st = "egg"
		hen.by = -1
		hen.t = 0
		hen.on = -1
		hen.from = Vector3(hen.x, hen.y, high)
		hen.to = Vector3(at.x, at.y, 0.0) if k == 0 else Vector3(STALLS[2] if at.x < 480.0 else STALLS[0], 352.0, TOP)
		hen.dir = 1 if hen.to.x > hen.x else -1
	play("cackle")

func _the_egg() -> void:
	for hen in s.hens:
		var u := clampf(hen.t / 42.0, 0.0, 1.0)
		if hen.t <= 42:
			hen.x = lerpf(hen.from.x, hen.to.x, u)
			hen.y = lerpf(hen.from.y, hen.to.y, u)
			hen.z = lerpf(hen.from.z, hen.to.z, u) + 60.0 * Kit.swell(u)
		hen.vx = 0.0
	if s.t < LAY:
		if s.t > PLAY + 50 and s.t % 20 == 0:
			play("bok")
		for h in s.heroes:                                  # a small circle stays empty round her
			var d := Vector2(h.x - s.egg.x, (h.y - s.egg.y) * 2.2)
			if d.length() < 58.0 and s.t > PLAY + 42:
				var out := d.normalized() if d.length() > 1.0 else Vector2.RIGHT
				h.x += out.x * 5.0
				h.y = clampf(h.y + out.y * 2.6, 356.0, 485.0)
		return
	if s.t == LAY:
		s.egg.on = true
		s.hold = 8
		play("egg")
		var least := 1e9
		for q in s.heroes.size():
			var i: int = (q + int(s.luck)) % s.heroes.size()
			var h: Dictionary = s.heroes[i]
			var far := Vector2(h.x - s.egg.x, (h.y - s.egg.y) * 2.2).length()
			h.dir = 1 if s.egg.x > h.x else -1
			h.z = 0.0
			if far < least:
				least = far
				s.egg.who = i
		s.me[s.egg.who].points += 50
		_pop(s.egg.x, s.egg.y - 120.0, 50, s.egg.who)
	if s.t == HATCH:
		play("crack")
		s.chick.x = s.egg.x
		s.chick.y = s.egg.y
		var top := -1
		for m in s.me:
			top = maxi(top, m.points)
		for i in s.me.size():
			if s.me[i].points == top:
				s.best.append(i)
				Hero.cheer(s.heroes[i])
		play("cheer")
	var spots := [-330.0, -220.0, 220.0, 330.0, 440.0]          # the others make room
	for i in s.heroes.size():
		if i == s.egg.who or s.heroes[i].st == "hurt":
			continue
		var h: Dictionary = s.heroes[i]
		var best := 0
		for q in spots.size():
			if absf(s.egg.x + spots[q] - h.x) < absf(s.egg.x + spots[best] - h.x):
				best = q
		var to: float = clampf(s.egg.x + spots[best], 60.0, 900.0)
		spots.remove_at(best)
		if s.t > LAY + 6:
			h.x += clampf((to - h.x) * 0.1, -3.2, 3.2)
	if s.t > HATCH + 26:                                    # and she follows him everywhere
		var h: Dictionary = s.heroes[s.egg.who]
		var c: Dictionary = s.chick
		if h.st != "cheer" or s.t > HATCH + 60:             # he tries: two steps, a turn, two steps
			var way := 1.0 if int((s.t - HATCH) / 34) % 2 == 0 else -1.0
			h.x = clampf(h.x + 2.6 * way, 60.0, 900.0)
			h.dir = int(way)
			if h.st != "cheer":
				h.st = "walk"
				h.t += 1
		var goal: float = h.x - 60.0 * h.dir
		c.t += 1
		c.dir = 1 if h.x > c.x else -1
		c.x += clampf(goal - c.x, -3.4, 3.4)
		c.y = lerpf(c.y, h.y + 3.0, 0.08)
		if c.t % 16 == 0:
			play("peep")

# ---------------------------------------------------------------- the automatic players

func bot(p: int) -> int:
	return _think(p)

func _think(i: int) -> int:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var own: int = i * 97 + int(s.luck)
	var mood := int(s.t / 45) * 7 + own
	if s.t < 62 + int(20.0 * Kit.noise(own)) or m.dive > 0:
		return 0
	if s.t >= PLAY:
		return _go(h, Vector2(s.egg.x + 66.0 * (1 if h.x > s.egg.x else -1), s.egg.y + 16.0 * (Kit.noise(own + 3) - 0.5))) if s.t > PLAY + 26 + int(26.0 * Kit.noise(own + 1)) else 0
	if m.hen >= 0:                                          # calm her, and away from the nearest one
		if m.wild > 0.35 + 0.35 * Kit.noise(own + 2):
			return Kit.LEFT if int(s.t / 9) % 2 == 0 else Kit.RIGHT
		var out := Vector2.ZERO
		for j in s.heroes.size():
			if j != i:
				var d := Vector2(h.x - s.heroes[j].x, (h.y - s.heroes[j].y) * 2.0)
				out += d.normalized() * 100.0 / maxf(d.length(), 30.0)
		out.x += 1.6 * (Kit.span(170.0 - h.x, 0, 120) - Kit.span(h.x - 790.0, 0, 120))
		return _go(h, Vector2(h.x + out.x * 90.0, h.y + out.y * 40.0))
	# who carries one? go and shove
	var hen: Dictionary = s.hens[0]
	var least := 1e9
	for k in s.hens:
		var far: float = absf(k.x - h.x) + absf(k.y - h.y) * 1.6 + 90.0 * Kit.noise(own + int(k.kind) * 5 + int(s.t / 120))
		if far < least:
			least = far
			hen = k
	var at := Vector2(hen.x, hen.y)
	var rank := 0                                           # how many are nearer than he
	var first := i
	for j in s.heroes.size():
		if j != i and j != hen.by and s.me[j].hen < 0:
			var far := absf(s.heroes[j].x - hen.x)
			if far < absf(h.x - hen.x) or far == absf(h.x - hen.x) and j < i:
				rank += 1
				first = j
	if rank >= 1 and hen.st in ["held", "run", "look"]:      # not all in one heap: the others wait on the other side, in her way
		var side := 1.0 if hen.x > s.heroes[first].x else -1.0
		var post := Vector2(hen.x + side * (120.0 + 130.0 * (rank - 1)), 384.0 + 76.0 * Kit.noise(own + int(s.t / 150)))
		if post.x < 60.0 or post.x > 900.0:
			post.x = hen.x - side * (190.0 + 80.0 * rank)
		if absf(post.x - h.x) > 34.0 or absf(post.y - h.y) > 16.0:
			return _go(h, post)
		if signf(hen.x - h.x) != h.dir:
			return Kit.RIGHT if hen.x > h.x else Kit.LEFT
		return Kit.GUARD if hen.st == "run" else 0
	if hen.st == "held":
		var o: Dictionary = s.heroes[hen.by]
		if absf(o.x - h.x) < 112.0 and absf(o.y - h.y) < 24.0 and h.st in ["idle", "walk"]:
			if signf(o.x - h.x) != h.dir:
				return Kit.RIGHT if o.x > h.x else Kit.LEFT
			return Kit.PUNCH if Kit.noise(mood) < 0.8 and s.t % 3 == 0 else 0
		return _go(h, at)
	if hen.st == "fly" and hen.to.z < 10.0:
		at = Vector2(hen.to.x, hen.to.y)
		if absf(at.x - h.x) < 34.0 and absf(at.y - h.y) < 20.0:
			return Kit.GUARD
		return _go(h, at)
	if hen.st == "perch":                                   # wait below, not all at the same place
		return _go(h, Vector2(clampf(hen.x + (90.0 + 90.0 * rank) * (1.0 if h.x > hen.x else -1.0), 60.0, 900.0), 380.0 + 80.0 * Kit.noise(own + 5)))
	if hen.st == "feint" and absf(at.y - h.y) < 24.0 and absf(at.x - h.x) < 110.0 and absf(at.x - h.x) > 22.0:
		if signf(at.x - h.x) != h.dir:
			return Kit.RIGHT if at.x > h.x else Kit.LEFT
		var falls := 0.75 if not (s.players == 1 and i == 1) else 1.0
		if Kit.noise(mood + 3) < falls:
			return Kit.JUMP if hen.t > 66 and s.t % 2 == 0 else 0
		return 0
	if hen.st == "feint" and hen.t < 100 and Kit.noise(own + int(s.t / 200)) < 0.85:       # on tiptoe, from both sides
		return _go(h, Vector2(hen.x + 78.0 * (1.0 if h.x > hen.x else -1.0), hen.y + 7.0 * (rank - 1)))
	# cut her off: to the place where she will be, and open the arms
	at += Vector2(hen.vx, hen.vy) * (26.0 + 22.0 * Kit.noise(own + 6))
	at = at.clamp(Vector2(50, 362), Vector2(910, 480))
	var ahead: float = (hen.x - h.x)
	var comes: bool = hen.vx * ahead < 0.0
	if absf(ahead) < 120.0 and absf(hen.y - h.y) < 30.0:
		if signf(ahead) != h.dir and absf(ahead) > 10.0:
			return Kit.RIGHT if ahead > 0.0 else Kit.LEFT
		if comes or absf(ahead) < 66.0:
			return Kit.GUARD
		if Kit.noise(mood + 8) < 0.12 and absf(ahead) > 60.0:
			return Kit.JUMP if s.t % 2 == 0 else 0
	return _go(h, at)

func _go(h: Dictionary, to: Vector2) -> int:
	var out := 0
	if absf(to.x - h.x) > 7.0:
		out |= Kit.RIGHT if to.x > h.x else Kit.LEFT
	if absf(to.y - h.y) > 5.0:
		out |= Kit.DOWN if to.y > h.y else Kit.UP
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	_street(c)
	for hen in s.hens:
		if hen.z > 120.0 and hen.y < 356.0:
			_draw_hen(c, hen, Vector2(hen.x, hen.y - hen.z), 1.0)
	for g in s.grains:
		var at := Vector2(g.x, g.y)
		for q in 4:
			var d := at + Vector2(-9 + 6 * q, 3 * (q % 2) - 2)
			c.draw_circle(d, 4.0, Kit.INK)
			c.draw_circle(d, 2.6, [Color("ffd23f"), Color("ffe58a"), Color("ff9f5a")][g.kind])
	var order := []
	for i in s.heroes.size():
		order.append([s.heroes[i].y - (8.0 if s.me[i].dive > 14 else 0.0), 0, i])
	for k in s.hens.size():
		var hen: Dictionary = s.hens[k]
		if hen.st != "held" and not (hen.z > 120.0 and hen.y < 356.0):
			order.append([hen.y + (30.0 if hen.st == "perch" else 0.0), 1, k])
	if s.egg.on:
		order.append([s.egg.y + 6.0, 2, 0])
	if s.t > HATCH + 26:
		order.append([s.chick.y + 30.0, 3, 0])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for o in order:
		if o[1] == 0:
			_friend(c, o[2])
		elif o[1] == 1:
			var hen: Dictionary = s.hens[o[2]]
			Kit.shadow(c, Vector2(hen.x, hen.y), 58.0, hen.z)
			_draw_hen(c, hen, Vector2(hen.x, hen.y - hen.z), 1.0)
		elif o[1] == 2:
			_draw_egg(c)
		else:
			_draw_chick(c, Vector2(s.chick.x, s.chick.y - 5.0 * absf(sin(s.chick.t * 0.3))), s.chick.dir)
	for f in s.down:
		var fade := 1.0 - Kit.span(f.t, 70, 95)
		var at := Vector2(f.x, f.y - f.z)
		if f.kind == 2:
			c.draw_circle(at, 10.0 * (1.2 - fade * 0.6), Color(0.95, 0.88, 0.75, 0.6 * fade))
			continue
		var tone := Color("fff8ea") if f.kind == 0 else Color("c9793c")
		c.draw_set_transform(at, sin(f.t * 0.13) * 0.9, Vector2.ONE)
		c.draw_line(Vector2(-8, 0), Vector2(8, 0), Color(Kit.INK, fade), 7.0)
		c.draw_line(Vector2(-6, 0), Vector2(6, 0), Color(tone, fade), 4.0)
		c.draw_set_transform(Vector2.ZERO)
	for p in s.pops:
		var up := Kit.ease_out(Kit.span(p.t, 0, 22))
		Kit.text(c, "+%d" % p.n, Vector2(p.x, p.y - 26.0 * up), 24 + int(p.n / 9.0), Color(Hero.CLOTH[p.who].lightened(0.4), 1.0 - Kit.span(p.t, 38, 54)))
	for i in s.heroes.size():
		var h: Dictionary = s.heroes[i]
		if s.t < 100:
			var tip := Vector2(h.x + 4.0 * h.dir, h.y - 200.0 - 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[i])
		if s.me[i].hen >= 0 and s.me[i].wild > 0.45:        # left, right: now
			var beat := int(s.t / 9) % 2
			for q in 2:
				var side := -1.0 if q == 0 else 1.0
				var tip := Vector2(h.x + (34.0 + (7.0 if q == beat else 0.0)) * side, h.y - 206.0)
				Kit.shape(c, PackedVector2Array([tip + Vector2(13 * side, 0), tip + Vector2(-6 * side, -11), tip + Vector2(-6 * side, 11)]), Color("ffe36b") if q == beat else Color("c9b98a"))
	if s.t > HATCH:
		for i in s.best:
			Kit.burst(c, Vector2(s.heroes[i].x, s.heroes[i].y - 232.0), (s.t + i * 5) % 28, 48.0, Hero.CLOTH[i].lightened(0.15), i)

## Market stalls under awnings, a warm stone street.
func _street(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 336, 960, 204), Color("cfa27c"))
	for y in 7:
		var y0 := 340.0 + 29.0 * y
		for x in 13:
			var x0 := 84.0 * x - 60.0 + 42.0 * (y % 2)
			var tone := Kit.noise(x + y * 17)
			c.draw_rect(Rect2(x0 + 1, y0 + 1, 82, 27), Color("d8ae88").lerp(Color("bd8d6c"), tone * 0.6))
			c.draw_line(Vector2(x0 + 3, y0 + 3), Vector2(x0 + 79, y0 + 3), Color(1, 0.95, 0.85, 0.3), 2.0)
	c.draw_rect(Rect2(0, 334, 960, 5), Kit.INK)
	for k in 3:
		_stall(c, STALLS[k], k)

func _stall(c: CanvasItem, x: float, k: int) -> void:
	var y := 352.0
	var tone: Color = [Color("e8574a"), Color("2f9ed8"), Color("4faf5a")][k]
	c.draw_colored_polygon(PackedVector2Array([Vector2(x - 96, y), Vector2(x + 96, y), Vector2(x + 110, y + 10), Vector2(x - 82, y + 10)]), Color(0.2, 0.1, 0.2, 0.25))
	for side in [-1.0, 1.0]:
		c.draw_line(Vector2(x + 88 * side, y), Vector2(x + 88 * side, y - 150), Kit.INK, 11.0)
		c.draw_line(Vector2(x + 88 * side, y), Vector2(x + 88 * side, y - 150), Color("a8713f"), 5.5)
	for q in 3:                                             # what is for sale: fruit in heaps
		var cx := x - 56.0 + 56.0 * q
		var fruit: Color = [[Color("ffb52e"), Color("8fc93a"), Color("ff6b4a")], [Color("ffd84a"), Color("c94f7c"), Color("7ac74f")], [Color("ff8a3c"), Color("ffe36b"), Color("b5484f")]][k][q]
		for row in 3:
			for w in 3 - row:
				Kit.disc(c, Vector2(cx - 13.0 * (2 - row) * 0.5 + 13.0 * w, y - 52.0 - 11.0 * row), 8.0, fruit.darkened(0.08 * row), 2.5)
	Kit.box(c, Rect2(x - 92, y - 48, 184, 48), Color("c98a52"))
	for q in 5:
		c.draw_line(Vector2(x - 90, y - 38 + 9 * q), Vector2(x + 90, y - 38 + 9 * q), Color("a86f3e"), 2.0)
	var dip := 0.0
	for hen in s.hens:
		if hen.st == "perch" and hen.y < 356.0 and absf(hen.x - x) < 90.0:
			dip = 6.0 * exp(-hen.t * 0.12) * cos(hen.t * 0.5)
	for q in 8:
		var x0 := x - 104.0 + 26.0 * q
		var col := tone if q % 2 == 0 else Color("fff4e0")
		Kit.shape(c, PackedVector2Array([Vector2(x + (x0 - x) * 0.88, y - TOP + dip), Vector2(x + (x0 + 26 - x) * 0.88, y - TOP + dip), Vector2(x0 + 26, y - 134), Vector2(x0 + 13, y - 125), Vector2(x0, y - 134)]), col, 2.5)

func _friend(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var m: Dictionary = s.me[i]
	var p: Dictionary = Hero._pose(h, s.t)
	var mood := "calm"
	if m.dive > 0:
		var out := Kit.ease_out(Kit.span(m.dive, 0, 9)) * (1.0 - Kit.ease_io(Kit.span(m.dive, 38, 56)))
		var belly := {"hip": Vector2(-8, 22), "chest": Vector2(40, 22), "head": Vector2(68, 30), "hand_a": Vector2(106, 22), "hand_b": Vector2(100, 34), "foot_a": Vector2(-88, 12), "foot_b": Vector2(-84, 26)}
		if m.dive > 15:
			belly.foot_a.y += 10.0 * maxf(sin(m.dive * 0.5), 0.0) * (1.0 - Kit.span(m.dive, 20, 36))
			belly.head.y -= 9.0 * Kit.span(m.dive, 15, 19) * (1.0 - Kit.span(m.dive, 26, 34))
		for key in belly:
			p[key] = p[key].lerp(belly[key], out)
		mood = "ooh" if m.dive < 16 else "sad"
	elif h.st == "guard":                                   # open arms
		p.hand_a = Vector2(50, 104 + 3 * sin(s.t * 0.2))
		p.hand_b = Vector2(44, 146 + 3 * sin(s.t * 0.2))
		p.chest.x += 6
		mood = "hunt"
	elif m.hen >= 0:
		var shake: float = maxf(m.wild - 0.3, 0.0) * 9.0 * sin(s.t * 0.9)
		p.hand_a = Vector2(36 + shake, 104)
		p.hand_b = Vector2(40 + shake, 122)
		p.chest.x += shake * 0.4 - 4.0
		p.head.x -= 9.0
		mood = "glad" if m.wild < 0.5 else "ooh"
	elif h.st == "hurt":
		mood = "ooh"
	elif i in s.best:
		mood = "glad"
	elif s.t > HATCH:
		mood = "glad" if s.egg.who == i else "sad"
	elif s.t >= LAY:
		mood = "ooh"
	if m.hen >= 0:                                          # behind her the arm, before her the other one
		_man(c, h, p, mood, i, s.hens[m.hen])
	else:
		_man(c, h, p, mood, i, {})

## A fighter in any pose: like the one of the kit, with a face, and with room for a hen between his arms.
func _man(c: CanvasItem, h: Dictionary, p: Dictionary, mood: String, i: int, hen: Dictionary) -> void:
	var lies: bool = s.me[i].dive > 9 and s.me[i].dive < 48
	Kit.shadow(c, Vector2(h.x + (10.0 * h.dir if lies else 0.0), h.y), 150.0 if lies else 78.0, h.z)
	if h.blink > 0 and h.st != "hurt" and (h.blink / 3) % 2 == 1:
		return
	var cloth: Color = Hero.CLOTH[h.slot]
	var trim: Color = Hero.TRIM[h.slot]
	var skin := Color("d9a074")
	var dark := cloth.darkened(0.35)
	var v := {}
	for key in p:
		v[key] = Vector2(p[key].x, -p[key].y)
	c.draw_set_transform(Vector2(h.x, h.y - h.z), 0.0, Vector2(h.dir, 1))
	var root_b: Vector2 = v.chest + Vector2(-9, 3)
	var elbow_b := Kit.joint(root_b, v.hand_b, 35, 35, -1)
	Kit.limb(c, root_b, elbow_b, 9, 8, skin.darkened(0.18))
	Kit.limb(c, elbow_b, v.hand_b, 8, 7, skin.darkened(0.18))
	Kit.disc(c, v.hand_b, 10, trim.darkened(0.2))
	for f in 2:
		var hip: Vector2 = v.hip + (Vector2(-7, 0) if f == 0 else Vector2(6, 0))
		var foot: Vector2 = v.foot_b if f == 0 else v.foot_a
		var tone := dark.darkened(0.2) if f == 0 else dark
		var knee := Kit.joint(hip, foot, 43, 43, 1)
		Kit.limb(c, hip, knee, 14, 11, tone)
		Kit.limb(c, knee, foot, 11, 8, tone)
		Kit.limb(c, foot, foot + Vector2(13, 1), 8, 6, trim.darkened(0.25) if f == 0 else trim)
	Kit.limb(c, v.hip, v.chest, 16, 21, cloth)
	var along: Vector2 = (v.chest - v.hip).normalized().orthogonal() * 15.0
	c.draw_line(v.hip - along, v.hip + along, trim, 6)
	var wave := sin(s.t * 0.17) * 6 + (10.0 if h.st == "walk" else 0.0)
	for q in 2:
		var tail := PackedVector2Array([v.head + Vector2(-15, -5), v.head + Vector2(-29, 1 + q * 7 - wave * 0.4), v.head + Vector2(-43, 7 + q * 9 - wave)])
		c.draw_polyline(tail, Kit.INK, 8)
		c.draw_polyline(tail, trim, 4)
	Kit.limb(c, v.chest + (v.head - v.chest) * 0.4, v.head, 7, 7, skin)
	Kit.disc(c, v.head, 17, skin)
	c.draw_line(v.head + Vector2(-17, -5), v.head + Vector2(17, -7), trim, 7)
	for q in 2:
		var e: Vector2 = v.head + Vector2(3.0 + 10.0 * q, 1.0)
		if mood == "glad":
			c.draw_arc(e + Vector2(0, 2), 4.2, PI, TAU, 8, Kit.INK, 2.8)
			continue
		var r := 5.4 if mood == "ooh" else 4.0
		c.draw_circle(e, r + 1.6, Kit.INK)
		c.draw_circle(e, r, Color.WHITE)
		c.draw_circle(e + Vector2(1.6, 1.4 if mood in ["sad", "hunt"] else 0.0), 1.9, Kit.INK)
	var mouth: Vector2 = v.head + Vector2(9.0, 9.0)
	if mood == "glad":
		c.draw_arc(mouth + Vector2(-1, -3), 5.0, 0.2, PI - 0.2, 8, Kit.INK, 2.6)
	elif mood == "sad":
		c.draw_arc(mouth + Vector2(-1, 3), 4.0, PI, TAU, 8, Kit.INK, 2.4)
	elif mood == "ooh":
		c.draw_circle(mouth, 3.4, Kit.INK)
	c.draw_set_transform(Vector2.ZERO)
	if not hen.is_empty():
		var shake: float = maxf(s.me[i].wild - 0.3, 0.0) * 9.0
		_draw_hen(c, hen, Vector2(h.x + (32.0 + shake * sin(s.t * 0.9)) * h.dir, h.y - 84.0 + shake * 0.6 * sin(s.t * 1.3)), 0.92)
	c.draw_set_transform(Vector2(h.x, h.y - h.z), 0.0, Vector2(h.dir, 1))
	var root_a: Vector2 = v.chest + Vector2(7, 3)
	var elbow_a := Kit.joint(root_a, v.hand_a, 35, 35, -1)
	Kit.limb(c, root_a, elbow_a, 10, 9, skin)
	Kit.limb(c, elbow_a, v.hand_a, 9, 8, skin)
	Kit.disc(c, v.hand_a, 11, trim)
	c.draw_set_transform(Vector2.ZERO)

## The star. `at` is where her feet are. The body walks, the head stays, then follows with a jerk; the comb is always late.
func _draw_hen(c: CanvasItem, hen: Dictionary, at: Vector2, size: float) -> void:
	var white := Color("fff8ea") if hen.kind == 0 else Color("c9793c")
	var shade := Color("e3cfae") if hen.kind == 0 else Color("94502a")
	var red := Color("e8323c")
	var held: bool = hen.st == "held"
	var fly: bool = hen.st in ["fly", "side"] or hen.st == "egg" and hen.t < 42
	var dir: float = hen.dir
	var walk: float = hen.walk
	var bob := absf(sin(walk * 0.5)) * 2.5 if hen.st == "run" else 0.0
	var step := fposmod(walk / TAU, 1.0)
	var jerk := lerpf(7.0, -5.0, step / 0.62) if step < 0.62 else lerpf(-5.0, 7.0, (step - 0.62) / 0.38)
	var sit := 0.0
	var peck := 0.0
	var foot := 0.0
	if hen.st == "feint":                                   # scratch, scratch, a look down
		var beat: int = hen.t % 17
		foot = 1.0 - Kit.span(beat, 0, 10) if hen.t > 14 and hen.t < 110 else 0.0
		peck = Kit.swell(Kit.span(hen.t % 34, 20, 32)) if hen.t > 14 and hen.t < 110 else 0.0
	if hen.st == "egg" and hen.t >= 42:
		sit = Kit.ease_io(Kit.span(hen.t, 42, 58)) * (1.0 if s.t < LAY else 1.0 - Kit.span(s.t, LAY, LAY + 6))
	if hen.st != "run":
		jerk = 0.0
	var push := 0.0
	if sit > 0.5 and s.t > PLAY + 76 and s.t < LAY:
		push = sin(s.t * 0.9) * 2.0
	c.draw_set_transform(at, 0.0, Vector2(dir * size * (1.0 + 0.06 * sit), size * (1.0 - 0.06 * sit)))
	var y := -34.0 - bob + 15.0 * sit
	var leg := Color("f2a03c")
	if sit < 0.5:                                           # legs
		for f in 2:
			var a := walk * 0.5 + PI * f
			var end := Vector2(cos(a) * 11.0 * (1.0 if hen.st == "run" else 0.0) + (4.0 if f == 0 else -5.0), -maxf(sin(a), 0.0) * 7.0 if hen.st == "run" else 0.0)
			if hen.st == "feint" and f == 0:
				end += Vector2(-14.0 * (1.0 - foot) + 12.0 * foot, -5.0 * foot)
			if fly or held:
				end = Vector2(-10.0 + 7.0 * f + 3.0 * sin(s.t * 0.6 + f * 2.0), 2.0)
			var hip := Vector2(1.0 - 5.0 * f, y + 14.0)
			c.draw_line(hip, end, Kit.INK, 6.5)
			c.draw_line(hip, end, leg, 3.2)
			for w in [-5.0, 2.0, 8.0]:
				c.draw_line(end, end + Vector2(w, 2.0), Kit.INK, 4.6)
			for w in [-4.0, 2.0, 7.0]:
				c.draw_line(end, end + Vector2(w, 1.6), leg, 2.2)
	var fan: float = 0.16 * sin(s.t * 0.2) + 0.5 * hen.lag        # tail
	for q in 4:
		var a := PI + 0.35 + 0.33 * q + fan
		var tip := Vector2(-18, y - 6.0) + Vector2(cos(a), sin(a)) * (30.0 - 2.0 * q)
		Kit.limb(c, Vector2(-14, y - 2.0), tip, 6.0, 5.0, shade if q % 2 == 0 else white, 2.6)
	Kit.shape(c, _egg_shape(Vector2(0, y), 25.0 + push * 0.5, 19.5 - push * 0.5, 0.12), white, 3.2)
	c.draw_colored_polygon(_egg_shape(Vector2(-1, y + 7.0), 19.0, 10.0, 0.1), shade)
	var hx := 21.0 + jerk + 8.0 * peck - 6.0 * sit          # neck and head
	var hy := y - 27.0 + bob + 40.0 * peck + push
	if fly:
		hx = 25.0
		hy = y - 22.0
	var neck := PackedVector2Array([Vector2(8, y - 13), Vector2(20, y + 1), Vector2(hx + 6, hy + 5), Vector2(hx - 7, hy + 1)])
	Kit.shape(c, neck, white, 3.0)
	var look: float = 1.0 if int(hen.look) == int(hen.dir) or hen.st == "run" else -1.0
	var lag: float = hen.lag
	for q in 3:                                             # comb
		var root := Vector2(hx - 6.0 * look + 5.5 * q * look, hy - 9.0)
		Kit.disc(c, root + Vector2(-9.0 * lag - 1.0, -4.0 - (2.5 if q == 1 else 0.0)), 4.8, red, 2.4)
	Kit.disc(c, Vector2(hx, hy), 10.5, white, 3.0)
	var beak := 3.5 * absf(sin(s.t * 0.45)) if hen.mad > 0 or fly or hen.st == "scold" else 0.0
	Kit.shape(c, PackedVector2Array([Vector2(hx + 8 * look, hy - 3), Vector2(hx + 20 * look, hy + 1 - beak), Vector2(hx + 8 * look, hy + 2)]), leg, 2.4)
	Kit.shape(c, PackedVector2Array([Vector2(hx + 8 * look, hy + 2), Vector2(hx + 16 * look, hy + 3 + beak), Vector2(hx + 7 * look, hy + 5)]), leg.darkened(0.15), 2.2)
	Kit.limb(c, Vector2(hx + 6 * look, hy + 7), Vector2(hx + 6 * look - 6.0 * lag, hy + 13), 3.4, 3.8, red, 2.2)
	var eye := Vector2(hx + 3.0 * look, hy - 2.0)
	if sit > 0.5 and s.t < LAY and s.t > PLAY + 70:
		c.draw_line(eye + Vector2(-4, -2), eye + Vector2(3, 0), Kit.INK, 2.6)
		c.draw_line(eye + Vector2(-4, 2), eye + Vector2(3, 0), Kit.INK, 2.6)
	else:
		c.draw_circle(eye, 4.4, Kit.INK)
		c.draw_circle(eye, 3.2, Color.WHITE)
		c.draw_circle(eye + Vector2(1.0 * look, 0.2), 1.7, Kit.INK)
		if hen.st in ["feint", "scold"] or hen.mad > 0:     # she knows it
			c.draw_line(eye + Vector2(-5 * look, -6), eye + Vector2(4 * look, -3), Kit.INK, 2.4)
	var flap := sin(s.t * 1.1) if fly or hen.st == "scold" or held and s.me[hen.by].wild > 0.5 else 0.0
	if flap != 0.0:
		for w in 3:
			var tip := Vector2(-22.0 - 5.0 * w, y - 4.0 - (24.0 - 6.0 * w) * flap)
			Kit.limb(c, Vector2(2, y - 5), tip, 7.0, 5.0, white if w % 2 == 0 else shade, 2.6)
	else:
		Kit.shape(c, PackedVector2Array([Vector2(6, y - 8), Vector2(9, y + 2), Vector2(-4, y + 9), Vector2(-20, y + 3), Vector2(-12, y - 5)]), shade.lightened(0.25), 2.6)
		c.draw_line(Vector2(-12, y + 2), Vector2(0, y + 3), shade.darkened(0.15), 2.2)
	c.draw_set_transform(Vector2.ZERO)

func _egg_shape(at: Vector2, rx: float, ry: float, lean: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q in 18:
		var a := TAU * q / 18.0
		out.append(at + Vector2(cos(a) * rx, sin(a) * ry * (1.0 + lean * cos(a))))
	return out

func _draw_egg(c: CanvasItem) -> void:
	var at := Vector2(s.egg.x + 34.0, s.egg.y + 6.0)
	Kit.shadow(c, at, 34.0)
	var u := Kit.overshoot(Kit.span(s.t, LAY, LAY + 10))
	var open: bool = s.t >= HATCH
	var shake := 0.18 * sin(s.t * 0.9) * Kit.span(s.t, LAY + 18, HATCH) if not open else 0.0
	if s.t < LAY + 40:
		for q in 8:
			var a: float = TAU * q / 8.0 + s.t * 0.03
			c.draw_line(at + Vector2(0, -16) + Vector2(cos(a), sin(a)) * 26.0, at + Vector2(0, -16) + Vector2(cos(a), sin(a)) * 40.0, Color("ffe36b"), 4.0)
	if open and s.t <= HATCH + 26:
		_draw_chick(c, at + Vector2(0, -8.0 - 12.0 * Kit.overshoot(Kit.span(s.t, HATCH, HATCH + 12))), -1)
	c.draw_set_transform(at, shake, Vector2(u, u))
	var shell := Color("fff1dc")
	if not open:
		var egg := PackedVector2Array()
		for q in 18:
			var a := TAU * q / 18.0
			egg.append(Vector2(cos(a) * 13.0 * (1.0 + 0.16 * sin(a)), -17.0 + sin(a) * 17.0))
		Kit.shape(c, egg, shell, 3.0)
		c.draw_circle(Vector2(-4, -23), 3.0, Color.WHITE)
		if s.t > LAY + 26:
			c.draw_polyline(PackedVector2Array([Vector2(-12, -18), Vector2(-6, -22), Vector2(-1, -16), Vector2(5, -21), Vector2(12, -17)]), Kit.INK, 2.4)
	else:
		Kit.shape(c, PackedVector2Array([Vector2(-14, -14), Vector2(-7, -19), Vector2(-1, -13), Vector2(5, -18), Vector2(13, -14), Vector2(10, -3), Vector2(0, 0), Vector2(-10, -3)]), shell, 3.0)
	c.draw_set_transform(Vector2.ZERO)

func _draw_chick(c: CanvasItem, at: Vector2, dir: int) -> void:
	var yellow := Color("ffd83f")
	c.draw_line(at + Vector2(-4, -6), at + Vector2(-5, 1), Color("e88a2c"), 3.0)
	c.draw_line(at + Vector2(4, -6), at + Vector2(4, 1), Color("e88a2c"), 3.0)
	Kit.disc(c, at + Vector2(-2 * dir, -12), 11.0, yellow, 2.8)
	Kit.disc(c, at + Vector2(5 * dir, -25), 8.5, yellow, 2.8)
	c.draw_line(at + Vector2(4 * dir, -33), at + Vector2(1 * dir, -40), Kit.INK, 3.0)
	Kit.shape(c, PackedVector2Array([at + Vector2(12 * dir, -28), at + Vector2(20 * dir, -24), at + Vector2(12 * dir, -21)]), Color("f28a2c"), 2.2)
	c.draw_circle(at + Vector2(7 * dir, -27), 2.4, Kit.INK)
	Kit.limb(c, at + Vector2(-4 * dir, -13), at + Vector2(-11 * dir, -14 - 3 * sin(s.t * 0.6)), 4.0, 3.0, Color("f2b92c"), 2.2)

func make_sounds() -> Dictionary:
	var bok := Synth.tone(420, 300, 0.07, 0.26, "saw", 0.004)
	return {
		"bok": Synth.after(bok, Synth.tone(400, 290, 0.06, 0.22, "saw", 0.004), 0.12),
		"cackle": Synth.after(bok, Synth.after(bok, Synth.after(bok, Synth.tone(520, 860, 0.3, 0.3, "saw", 0.01), 0.1), 0.1), 0.1),
		"scold": Synth.after(Synth.tone(640, 420, 0.09, 0.3, "saw"), Synth.after(Synth.tone(700, 430, 0.09, 0.3, "saw"), Synth.tone(760, 420, 0.18, 0.3, "saw"), 0.1), 0.1),
		"flap": Synth.hiss(0.08, 0.2, 0.6),
		"scratch": Synth.hiss(0.09, 0.22, 0.2),
		"peck": Synth.tone(900, 700, 0.03, 0.2, "triangle"),
		"hop": Synth.tone(380, 760, 0.12, 0.2),
		"dive": Synth.mix([Synth.tone(260, 520, 0.18, 0.2), Synth.hiss(0.2, 0.16, 0.4)]),
		"flop": Synth.mix([Synth.tone(130, 50, 0.2, 0.6), Synth.hiss(0.14, 0.35, 0.5)]),
		"shove": Synth.mix([Synth.tone(210, 80, 0.13, 0.55), Synth.hiss(0.06, 0.4, 0.3)]),
		"catch": Synth.after(Synth.hiss(0.08, 0.3, 0.5), Synth.tone(660, 880, 0.16, 0.26, "square"), 0.05),
		"wow": Synth.after(Synth.tone(660, 660, 0.09, 0.26, "square"), Synth.after(Synth.tone(880, 880, 0.09, 0.26, "square"), Synth.tone(1320, 1320, 0.3, 0.26, "square"), 0.09), 0.09),
		"coin": Synth.tone(990, 990, 0.07, 0.14, "square"),
		"egg": Synth.after(Synth.tone(300, 900, 0.12, 0.35), Synth.mix([Synth.tone(1047, 1047, 0.5, 0.24, "triangle"), Synth.tone(1568, 1568, 0.5, 0.18, "triangle")]), 0.1),
		"crack": Synth.after(Synth.hiss(0.04, 0.5, 0.1), Synth.hiss(0.07, 0.5, 0.1), 0.07),
		"peep": Synth.tone(1700, 2300, 0.07, 0.16),
		"cheer": Synth.after(Synth.mix([Synth.tone(523, 523, 0.2, 0.24, "square"), Synth.tone(659, 659, 0.2, 0.2, "square")]), Synth.mix([Synth.tone(784, 784, 0.8, 0.24, "square"), Synth.tone(1047, 1047, 0.8, 0.18, "square"), Synth.hiss(0.8, 0.12, 0.4)]), 0.2),
	}
