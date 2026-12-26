extends "res://kit/piece.gd"
## barbecue: a churrasco duel on the shore of the Guaiba at sunset, Porto Alegre. A party game for two.
##
## Storyboard
## 0-3 s   Two brick grills, the coals glowing. Each cook stands behind one. Their four skewers drop in one by one
##         and land with a clack, raw and pink. The skewer in front of a cook has a ring of that cook's colour.
## 3-10 s  The side over the coals goes from pink to golden brown, fat drips, every drop makes the coals spit.
##         Punch: the fork turns the skewer over (a half turn, a hop, a burst of sizzle). Both sides golden: it shines
##         and crackles. Kick: pull it off, it flies in an arc to your plate. Number over the plate.
## any     Fat gathers under a skewer: the drops thicken and the coals under it glow white for 0.7 s, then the fire
##         jumps for 1 s and cooks that skewer three times faster. Guard lifts it to the high rack (slow, safe);
##         guard again puts it back on the coals.
## any     Left too long it smokes grey, then black. Served black, it flies to the other cook, who eats it, puffs
##         their cheeks and smokes from the head for a second, unable to cook.
## 16-26 s The coals get hotter and hotter: more drops, more flames, more smoke. Four on a plate: the plate shines
##         and goes away, +150, the whole stage holds for a moment.
## 26 s    Bell. The winner lifts a full plate over their head and cheers among sparks; the other stands with the
##         head thrown back. 2.5 s of ending.
##
## One player: the second grill is worked by a rival of the piece, the same body, slower and more distracted.
const PLAY := 26 * 60
const ENDING := 150
const CENTRE := [236.0, 724.0]
const OFFS := [-138.0, -46.0, 46.0, 138.0]
const HALF := 190.0
const GRILL_Y := 448.0     # feet of the grill, front wall
const TOP_Y := 386.0       # top of the front wall
const BACK_Y := 364.0      # back edge of the coal bed
const COAL_Y := 376.0
const SK_Y := 356.0        # a skewer on the coals; the high rack is 30 px above
const COOK_Y := 386.0      # where the cooks stand, behind the grills
const PLATE_X := [446.0, 514.0]
const PLATE_Y := 462.0
const RATE := 0.005        # one side from raw to ready (1.0) in about 3.3 s on the coals
const SPEED := [0.9, 1.0, 1.18]   # picanha, sausage, chicken hearts
const TURN := 14
const BURNT := 1.45
const FLARE := 50
const EAT := 48

const TOP_HALF := [Vector2(-1.0, 0.0), Vector2(-0.954, -0.562), Vector2(-0.812, -0.812), Vector2(-0.562, -0.954), Vector2(0.0, -1.0), Vector2(0.562, -0.954), Vector2(0.812, -0.812), Vector2(0.954, -0.562), Vector2(1.0, 0.0)]
const BOT_HALF := [Vector2(1.0, 0.0), Vector2(0.954, 0.562), Vector2(0.812, 0.812), Vector2(0.562, 0.954), Vector2(0.0, 1.0), Vector2(-0.562, 0.954), Vector2(-0.812, 0.812), Vector2(-0.954, 0.562), Vector2(-1.0, 0.0)]
const FULL_SHAPE := [Vector2(-1.0, 0.0), Vector2(-0.954, -0.562), Vector2(-0.812, -0.812), Vector2(-0.562, -0.954), Vector2(0.0, -1.0), Vector2(0.562, -0.954), Vector2(0.812, -0.812), Vector2(0.954, -0.562), Vector2(1.0, 0.0), Vector2(0.954, 0.562), Vector2(0.812, 0.812), Vector2(0.562, 0.954), Vector2(0.0, 1.0), Vector2(-0.562, 0.954), Vector2(-0.812, 0.812), Vector2(-0.954, 0.562)]

const BRICK := Color("a5492f")
const MORTAR := Color("6a2b20")
const STONE := Color("c8a688")
const COAL := Color("2b1511")
const STEEL := Color("c9ccd6")
const WOOD := Color("8a5631")
const FAT := Color("f6e6c4")
const GOLD := Color("ffcf3f")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Barbecue", "city": "porto_alegre", "seconds": 28, "players": 4}

func start() -> void:
	s.luck = 0
	s.best = []            # three and four: the cooks who won
	if s.players > 2:
		s.luck = rand_int(0, 9999)
	s.slots = [[], []]
	if s.players == 3:
		s.slots.append([])
	for side in _grills():
		for i in _offs().size():
			s.slots[side].append({"on": false, "wait": 8 + i * 34 + side * 5, "kind": 0, "a": 0.0, "b": 0.0, "down": 0,
				"turn": 0, "high": false, "lift": 0.0, "ready": false, "z": 0.0, "vz": 0.0, "squash": 0.0, "flash": 0,
				"warn": 0, "flare": 0, "grain": 0})
	s.fat = [0.2, 0.0] if s.players != 3 else [0.1, 0.1, 0.1]   # fat gathered in the coals of each grill: when it is full, the fire jumps under one skewer
	s.fly = []
	s.pops = []
	s.plate = [[], []] if s.players != 3 else [[], [], []]
	s.shine = []
	s.eat = []
	for p in _cooks():
		s.eat.append(0)
	s.rival = 0
	s.after = 0
	s.win = -2       # -2 not yet, -1 a draw, 0 or 1 the side that won
	s.hold = 0
	s.bump = [0, 0] if s.players != 3 else [0, 0, 0]  # a plate that has just been hit by a skewer
	if s.players > 2:
		for p in s.players:
			var h: Dictionary = s.heroes[p]
			h.x = _centre(_side_of(p))
			h.y = COOK_Y
			h.dir = 1 if _side_of(p) == 0 or _side_of(p) == 1 and s.players == 3 and s.luck % 2 == 0 else -1
			if s.players == 4:       # one at each end of the grill
				h.x += -92.0 if _end_of(p) == 0 else 92.0
				h.dir = 1 if _end_of(p) == 0 else -1
		return
	s.heroes[0].x = CENTRE[0]
	s.heroes[0].y = COOK_Y
	if s.players > 1:
		s.heroes[1].x = CENTRE[1]
		s.heroes[1].y = COOK_Y
	else:
		s.rival_h = Hero.make(1, CENTRE[1], COOK_Y, -1)

## One or two: two grills of four skewers. Three: three grills of three. Four: two grills of four, two cooks on each.
func _cooks() -> int:
	return maxi(s.players, 2)

func _grills() -> int:
	return 3 if s.players == 3 else 2

func _centre(side: int) -> float:
	return 161.0 + 319.0 * side if s.players == 3 else CENTRE[side]

func _offs() -> Array:
	return [-92.0, 0.0, 92.0] if s.players == 3 else OFFS

func _half() -> float:
	return 146.0 if s.players == 3 else HALF

func _plate_x(side: int) -> float:
	return 412.0 + 68.0 * side if s.players == 3 else PLATE_X[side]

func _side_of(p: int) -> int:
	if s.players < 3:
		return p
	return (p + int(s.luck)) % 3 if s.players == 3 else ((p + int(s.luck)) % 4) / 2

func _end_of(p: int) -> int:
	return (p + int(s.luck)) % 2

func _at_grill(side: int) -> Array:
	return range(_cooks()).filter(func(p): return _side_of(p) == side)

func _won(p: int) -> bool:
	return s.win == p or s.win == -1 if s.players < 3 else p in s.best

## A cook: a player, or in a game alone the rival of the piece.
func _cook(p: int) -> Dictionary:
	return s.heroes[p] if p < s.players else s.rival_h

func _add(side: int, points: int) -> void:
	if side == 1 and s.players == 1:
		s.rival += points
	elif s.players < 3:
		s.score[side] += points
	else:
		for p in _at_grill(side):
			s.score[p] += points

func _fire() -> float:
	return 1.0 + 0.45 * Kit.ease_in(Kit.span(s.t, PLAY - 600, PLAY))

# ---------------------------------------------------------------- play

func tick(inputs: Array) -> void:
	for list in [s.pops, s.shine]:
		for p in list:
			p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	s.shine = s.shine.filter(func(p): return p.t < 60)
	if s.hold > 0:   # a full plate holds the whole stage for a moment
		s.hold -= 1
		return
	for side in _grills():
		s.bump[side] = maxi(int(s.bump[side]) - 1, 0)
	for p in _cooks():
		var side := _side_of(p)
		var h: Dictionary = _cook(p)
		var input := 0
		if s.t < PLAY:
			input = inputs[p] if p < s.players else _brain(1, 0.36, 0.09)
		if s.eat[p] > 0:
			s.eat[p] -= 1
			continue
		var was: float = h.x
		Hero.step(h, input)
		if h.st == "walk":   # a cook at the grill shuffles along it twice as fast as a fighter walks
			h.x += h.x - was
		var wide := 172.0 if s.players != 3 else 128.0
		h.x = clampf(h.x, _centre(side) - wide, _centre(side) + wide)
		h.y = clampf(h.y, 368.0, 404.0)
		if s.t < PLAY:
			_act(side, h)
	if s.players == 4:
		_elbows()
	if s.t < PLAY:
		_cook_all(_fire())
	else:
		_settle()
	_flights()
	if s.t >= PLAY and s.win == -2 and s.fly.is_empty():
		_final()
	if s.t == PLAY:
		play("bell")
	if s.win >= -1:
		s.after += 1
		if s.after % 44 == 2:                # the fire of the winner jumps for joy
			for side in _grills():
				for sl in s.slots[side]:
					if _at_grill(side).any(_won):
						sl.flare = FLARE
			play("flare")
		if s.after == 26 and s.players > 2:                 # the last black ones go to everybody else
			for p in s.players:
				if not _won(p):
					var side := _side_of(s.best[0])
					s.fly.append({"side": side, "to": p, "kind": 0, "a": 1.6, "b": 1.6, "q": -1, "grain": 7 + p, "t": 0, "dur": 40, "x0": _centre(side), "y0": SK_Y, "spin": 0.2})
			play("whoosh")
		elif s.after == 26 and s.win >= 0:                    # and the last black one goes where it belongs
			s.fly.append({"side": s.win, "to": 1 - int(s.win), "kind": 0, "a": 1.6, "b": 1.6, "q": -1, "grain": 7, "t": 0, "dur": 40, "x0": _cook(s.win).x, "y0": SK_Y, "spin": 0.2})
			play("whoosh")

## Two cooks at one grill: they push each other aside, both by the same.
func _elbows() -> void:
	for side in 2:
		var pair := _at_grill(side)
		var a: Dictionary = _cook(pair[0])
		var b: Dictionary = _cook(pair[1])
		var near: float = 66.0 - absf(a.x - b.x)
		if near > 0.0:
			var way := 1.0 if b.x > a.x or b.x == a.x and _end_of(pair[1]) == 1 else -1.0
			a.x = clampf(a.x - way * minf(near * 0.5, 4.0), _centre(side) - 172.0, _centre(side) + 172.0)
			b.x = clampf(b.x + way * minf(near * 0.5, 4.0), _centre(side) - 172.0, _centre(side) + 172.0)

## Who has to eat the burnt one: the other cook; with three whoever leads, with four one of the other two.
func _eater(side: int) -> int:
	if s.players < 3:
		return 1 - side
	var best := -1
	for k in s.players:
		var p: int = (k + int(s.t)) % int(s.players)
		if _side_of(p) == side:
			continue
		if best < 0 or s.eat[p] < s.eat[best] or s.eat[p] == s.eat[best] and s.score[p] > s.score[best]:
			best = p
	return best

func _picked(side: int, h: Dictionary) -> int:
	var best := 0
	for i in _offs().size():
		if absf(_centre(side) + _offs()[i] - h.x) < absf(_centre(side) + _offs()[best] - h.x):
			best = i
	return best

func _act(side: int, h: Dictionary) -> void:
	var i := _picked(side, h)
	var sl: Dictionary = s.slots[side][i]
	if not sl.on or sl.z > 0.0:
		return
	if h.st == "punch" and h.t == 5 and sl.turn == 0:
		sl.turn = TURN
		sl.flash = 6
		play("turn")
	elif h.st == "kick" and h.t == 10 and sl.turn == 0:
		_serve(side, i)
	elif h.st == "guard" and h.t == 0:
		sl.high = not sl.high
		play("rack")

func _arrive(sl: Dictionary) -> void:
	sl.on = true
	sl.kind = rand_int(0, 2)
	# the first four are half done when they come: something to do after two seconds, points after four
	sl.a = 0.0 if s.t > 160 else 0.45 - 0.002 * int(s.t)
	sl.b = 0.0 if s.t > 160 else 0.4 - 0.002 * int(s.t)
	sl.down = 0
	sl.turn = 0
	sl.high = false
	sl.lift = 0.0
	sl.ready = false
	sl.z = 190.0
	sl.vz = 0.0
	sl.grain = rand_int(0, 9999)

func _cook_all(heat: float) -> void:
	for side in _grills():
		var dripping := 0.0
		var fattest := -1
		var most := 0.0
		for i in _offs().size():
			var sl: Dictionary = s.slots[side][i]
			if sl.flare > 0:
				sl.flare -= 1
			elif sl.warn > 0:
				sl.warn -= 1
				if sl.warn == 0:
					sl.flare = FLARE
					play("flare")
			sl.flash = maxi(sl.flash - 1, 0)
			sl.squash *= 0.82
			if not sl.on:
				if sl.wait > 0:
					sl.wait -= 1
					if sl.wait == 0 and s.t < PLAY - 330:   # no new meat in the last 5 s: the rush is to clear the grill
						_arrive(sl)
				continue
			if _drop(sl):
				continue
			sl.lift = move_toward(sl.lift, 1.0 if sl.high else 0.0, 0.07)
			if sl.turn > 0:
				sl.turn -= 1
				if sl.turn == TURN / 2:
					sl.down = 1 - sl.down
				if sl.turn == 0:
					sl.squash = 0.18
				continue
			var low: bool = sl.lift < 0.5
			var k: float = heat * SPEED[sl.kind] * (1.0 if low else 0.28)
			if sl.flare > 0 and low:
				k *= 2.1
			var key := "a" if sl.down == 0 else "b"
			sl[key] += RATE * k
			var d: float = sl[key]
			if low and d > 0.25 and d < 1.5 and sl.warn == 0 and sl.flare == 0:
				dripping += 0.4 + d
				if d > most:
					most = d
					fattest = i
				if rand_int(0, 80) == 0:
					play("drip")
			var good := _perfect(sl.a, sl.b)
			if good and not sl.ready:
				sl.ready = true
				sl.flash = 12
				play("ready")
			if maxf(sl.a, sl.b) > 1.2 and (s.t + i * 11 + side * 5) % 34 == 0:
				play("pop")
		s.fat[side] += 0.0011 * heat * heat * dripping
		if s.fat[side] >= 1.0 and fattest >= 0:
			s.fat[side] = 0.0
			s.slots[side][fattest].warn = 42
			play("spit")

## A skewer falling onto the grill. True while it is still in the air.
func _drop(sl: Dictionary) -> bool:
	if sl.z <= 0.0 and sl.vz == 0.0:
		return false
	sl.vz -= 0.95
	sl.z += sl.vz
	if sl.z <= 0.0:
		sl.z = 0.0
		sl.squash = minf(-sl.vz * 0.02, 0.3)
		if sl.vz < -5.0:
			sl.vz = -sl.vz * 0.28
			play("clack")
		else:
			sl.vz = 0.0
	return sl.z > 0.0

## After the bell: nothing cooks, skewers in the air still land, the fire calms.
func _settle() -> void:
	for side in _grills():
		for sl in s.slots[side]:
			sl.flare = maxi(sl.flare - 1, 0)
			sl.warn = 0
			sl.squash *= 0.82
			if sl.on:
				_drop(sl)
				sl.turn = maxi(sl.turn - 1, 0)

static func _perfect(a: float, b: float) -> bool:
	return a >= 0.75 and a <= 1.2 and b >= 0.75 and b <= 1.2

## 3 at the point, 2 a little off, 1 raw, 0 almost raw, -1 burnt.
static func _quality(a: float, b: float) -> int:
	if a > BURNT or b > BURNT:
		return -1
	if _perfect(a, b):
		return 3
	if a >= 0.55 and b >= 0.55:
		return 2
	if a >= 0.25 and b >= 0.25:
		return 1
	return 0

func _serve(side: int, i: int) -> void:
	var sl: Dictionary = s.slots[side][i]
	sl.on = false
	sl.wait = 44
	var q := _quality(sl.a, sl.b)
	s.fly.append({"side": side, "to": _eater(side), "kind": sl.kind, "a": sl.a, "b": sl.b, "q": q, "grain": sl.grain, "t": 0,
		"dur": 46 if q < 0 else 30, "x0": _centre(side) + _offs()[i], "y0": SK_Y - 30.0 * sl.lift, "spin": rand_float(-0.25, 0.25)})
	play("whoosh")

func _flights() -> void:
	for f in s.fly:
		f.t += 1
	var landed: Array = s.fly.filter(func(f): return f.t >= f.dur)
	s.fly = s.fly.filter(func(f): return f.t < f.dur)
	for f in landed:
		_land(f)

func _land(f: Dictionary) -> void:
	var side: int = f.side
	if f.q < 0:   # the burnt one goes to the other cook, who eats it
		var other: int = f.to
		s.eat[other] = EAT if s.t < PLAY else ENDING
		s.hold = 5
		var h: Dictionary = _cook(other)
		s.pops.append({"x": h.x - 20.0 * h.dir, "y": h.y - 160.0, "t": 0, "points": -1})
		play("bleh")
		return
	var points: int = [0, 10, 50, 100][f.q]
	_add(side, points)
	s.plate[side].append({"kind": f.kind, "a": f.a, "b": f.b, "grain": f.grain})
	s.pops.append({"x": _plate_x(side), "y": PLATE_Y - 18.0, "t": 0, "points": points})
	s.bump[side] = 12
	play("plate")
	if f.q == 3:
		s.hold = 3
		play("coin")
	if s.plate[side].size() >= 4:
		_add(side, 150)
		s.shine.append({"side": side, "t": 0, "items": s.plate[side].duplicate(true)})
		s.plate[side] = []
		s.pops.append({"x": _plate_x(side) + (-62.0 if side == 0 else 62.0 if side == _grills() - 1 else 0.0), "y": PLATE_Y - 70.0, "t": 0, "points": 150})
		s.hold = 4
		play("bonus")

func _final() -> void:
	var mine: int = s.score[0]
	var theirs: int = s.score[1] if s.players > 1 else s.rival
	s.win = 0 if mine > theirs else (1 if theirs > mine else -1)
	if s.players > 2:
		s.win = 0
		for p in s.players:
			if s.score[p] == s.score.max():
				s.best.append(p)
	for p in _cooks():
		s.eat[p] = 0
		if _won(p):
			Hero.cheer(_cook(p))
	play("cheer")

func finished() -> bool:
	return s.t >= PLAY + ENDING

func bot(p: int) -> int:
	return _brain(p, 0.12, 0.0)

## How a cook thinks: serve what is ready, turn what is done underneath, lift away from a jumping fire.
## `slack` is how often they look away, `late` how much later than right they react. Never changes `s`.
func _brain(p_: int, slack: float, late: float) -> int:
	var side := _side_of(p_)
	var h: Dictionary = _cook(p_)
	if s.t >= PLAY or s.eat[p_] > 0 or h.st in ["guard", "punch", "kick"]:
		return 0
	var best := -1
	var top := 0.0
	var act := 0
	for i in _offs().size():
		var sl: Dictionary = s.slots[side][i]
		if not sl.on or sl.turn > 0 or sl.z > 0.0:
			continue
		var j := Kit.noise(sl.grain + p_ * 31 + int(s.luck))   # each cook has a feeling for each skewer
		var down: float = sl.a if sl.down == 0 else sl.b
		var up: float = sl.b if sl.down == 0 else sl.a
		var p := 0.0
		var a := 0
		if down > BURNT or up > BURNT:
			p = 3.0
			a = Kit.KICK
		elif up >= 0.74 + 0.12 * j + late and down >= 0.78 + 0.1 * j + late:
			p = 4.0 + 3.0 * (maxf(up, down) - 0.8)
			a = Kit.KICK
		elif down >= 0.8 + 0.14 * j + late and up < 0.74:
			p = 4.0 + 3.0 * (down - 0.8)
			a = Kit.PUNCH
		elif (sl.warn > 0 or sl.flare > 0) and not sl.high and down < 1.3 and j > late * 3.0:
			p = 4.6
			a = Kit.GUARD
		elif sl.high and sl.warn == 0 and sl.flare == 0:
			p = 2.0
			a = Kit.GUARD
		if p <= 0.0:
			continue
		if s.players == 4 and i / 2 != _end_of(p_):       # the skewers at the other end belong to his friend first
			p -= 1.2
		p -= absf(_centre(side) + _offs()[i] - h.x) / 700.0
		if p > top:
			top = p
			best = i
			act = a
	if best < 0:
		return 0
	if Kit.noise(int(s.t / 20.0) * 13 + p_ * 977 + 5 + int(s.luck)) < slack:   # a human moment: they look away
		return 0
	var out := 0
	var dx: float = _centre(side) + _offs()[best] - h.x
	var dy: float = COOK_Y - h.y
	if absf(dx) > 6.0:
		out |= Kit.RIGHT if dx > 0.0 else Kit.LEFT
	if absf(dy) > 6.0:
		out |= Kit.DOWN if dy > 0.0 else Kit.UP
	if out != 0:
		return out
	if act == Kit.GUARD:
		return Kit.GUARD
	return act if s.t % 3 == 0 else 0

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var heat := _fire() if s.t < PLAY else 1.0 - 0.4 * Kit.span(s.t, PLAY, PLAY + 60)
	_things_on_floor(c)
	for p in _cooks():
		_cook_body(c, p)
	for side in _grills():
		_grill(c, side, heat)
	for p in _cooks():
		_fork(c, p)
	_table(c)
	for f in s.fly:
		_flying(c, f)
	for p in _cooks():
		if s.eat[p] > 0:
			_face(c, p)
	for p in s.pops:
		_pop(c, p)
	if s.players > 2:
		for p in s.players:
			if s.win >= 0 and _won(p):
				_trophy(c, p)
			if s.t < 110:                 # which one am I?
				var h: Dictionary = _cook(p)
				var tip := Vector2(h.x + 4.0 * h.dir, h.y - 196.0 - 5.0 * absf(sin(s.t * 0.12)))
				Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[p])
	elif s.win >= 0:
		_trophy(c, s.win)
	elif s.win == -1:
		_trophy(c, 0)
		_trophy(c, 1)
	if s.t >= PLAY:
		var u := Kit.overshoot(Kit.span(s.t, PLAY, PLAY + 16)) * (1.0 - Kit.ease_in(Kit.span(s.t, PLAY + 40, PLAY + 52)))
		c.draw_set_transform(Vector2(480, 150), 0.0, Vector2(u, u))
		Kit.text(c, "TIME!", Vector2(0, 0), 70, GOLD)
		c.draw_set_transform(Vector2.ZERO)

## A gourd of mate with its straw and a thermos next to the left grill: the cook's companions.
func _things_on_floor(c: CanvasItem) -> void:
	Kit.shadow(c, Vector2(50, 522), 70)
	# thermos
	Kit.shape(c, PackedVector2Array([Vector2(26, 522), Vector2(26, 466), Vector2(30, 458), Vector2(46, 458), Vector2(50, 466), Vector2(50, 522)]), Color("3d6b58"))
	c.draw_rect(Rect2(28, 450, 20, 9), Color("23382f"))
	c.draw_rect(Rect2(28, 450, 20, 9), Kit.INK, false, 2.0)
	c.draw_line(Vector2(31, 470), Vector2(31, 514), Color("6f9c86"), 3.0)
	# gourd with yerba and the metal straw
	Kit.shape(c, PackedVector2Array([Vector2(58, 496), Vector2(86, 496), Vector2(90, 508), Vector2(84, 520), Vector2(72, 525), Vector2(60, 520), Vector2(54, 508)]), Color("7a4a2a"))
	c.draw_line(Vector2(57, 502), Vector2(87, 502), Color("caa067"), 3.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(60, 496), Vector2(84, 496), Vector2(80, 492), Vector2(64, 492)]), Color("6e8f3a"))
	c.draw_line(Vector2(76, 494), Vector2(84, 470), Kit.INK, 5.0)
	c.draw_line(Vector2(76, 494), Vector2(84, 470), Color("d9d4c4"), 2.5)

func _cook_body(c: CanvasItem, cook: int) -> void:
	var side := _side_of(cook)
	var h: Dictionary = _cook(cook)
	if s.eat[cook] > 0 or (s.win >= 0 and not _won(cook)):
		var d: Dictionary = h.duplicate()
		d.st = "hurt"
		d.t = 7 if s.eat[cook] == 0 else mini(EAT - s.eat[cook], 7)
		d.blink = 0
		Hero.draw(c, d, s.t)
	else:
		Hero.draw(c, h, s.t)

## The meat fork in the cook's front hand: it reaches the skewer when they turn it or pull it off.
func _fork(c: CanvasItem, cook: int) -> void:
	var side := _side_of(cook)
	var h: Dictionary = _cook(cook)
	if s.eat[cook] > 0 or h.st == "cheer" or s.win >= 0:
		return
	var p: Dictionary = Hero._pose(h, s.t)
	var hand := Vector2(h.x + p.hand_a.x * h.dir, h.y - h.z - p.hand_a.y)
	var i := _picked(side, h)
	var sl: Dictionary = s.slots[side][i]
	var aim := Vector2(_centre(side) + _offs()[i] + 24.0 * h.dir, SK_Y - 30.0 * sl.lift - 4.0)
	var reach := 0.0
	if h.st == "punch":
		reach = Kit.ease_out(Kit.span(h.t, 1, 5)) * (1.0 - Kit.ease_io(Kit.span(h.t, 8, 15)))
	elif h.st == "kick":
		reach = Kit.ease_out(Kit.span(h.t, 3, 10)) * (1.0 - Kit.ease_io(Kit.span(h.t, 12, 24)))
	elif h.st == "guard":
		reach = 0.7
	var rest := hand + Vector2(22.0 * h.dir, 30.0)
	var tip := rest.lerp(aim, reach)
	if h.st == "kick" and h.t > 10:   # pulling it up and away
		tip.y -= 40.0 * Kit.swell(Kit.span(h.t, 10, 20))
	var dir := (tip - hand).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2(0, 1)
	var grip := tip - dir * 22.0
	c.draw_line(hand, grip, Kit.INK, 8.0)
	c.draw_line(hand, grip, WOOD, 4.5)
	c.draw_line(grip, tip - dir * 8.0, Kit.INK, 5.0)
	c.draw_line(grip, tip - dir * 8.0, STEEL, 2.5)
	var n := dir.orthogonal() * 4.0
	for side_k in [-1.0, 1.0]:
		c.draw_line(tip - dir * 9.0, tip + n * side_k, Kit.INK, 4.0)
		c.draw_line(tip - dir * 9.0, tip + n * side_k, STEEL, 2.0)

func _grill(c: CanvasItem, side: int, heat: float) -> void:
	var cx: float = _centre(side)
	var x0 := cx - _half()
	var x1 := cx + _half()
	Kit.shadow(c, Vector2(cx, GRILL_Y), 2.0 * _half() + 30.0)
	# the coal bed seen from above
	Kit.shape(c, PackedVector2Array([Vector2(x0, TOP_Y), Vector2(x0 + 12, BACK_Y - 4), Vector2(x1 - 12, BACK_Y - 4), Vector2(x1, TOP_Y)]), BRICK.darkened(0.25))
	c.draw_colored_polygon(PackedVector2Array([Vector2(x0 + 10, TOP_Y - 2), Vector2(x0 + 18, BACK_Y), Vector2(x1 - 18, BACK_Y), Vector2(x1 - 10, TOP_Y - 2)]), COAL)
	for i in _offs().size():
		_coals(c, side, i, cx + _offs()[i], heat)
	# the iron posts that hold the skewers, two notches each: on the coals and the high rack
	for i in _offs().size():
		for k in [-1.0, 1.0]:
			var px: float = cx + _offs()[i] + k * 42.0
			c.draw_line(Vector2(px, TOP_Y - 4), Vector2(px, SK_Y - 40), Kit.INK, 6.0)
			c.draw_line(Vector2(px, TOP_Y - 4), Vector2(px, SK_Y - 40), Color("4b4650"), 3.0)
			for y in [SK_Y + 4.0, SK_Y - 26.0]:
				c.draw_polyline(PackedVector2Array([Vector2(px - 5, y - 5), Vector2(px, y), Vector2(px + 5, y - 5)]), Color("4b4650"), 2.5)
	for p in _at_grill(side):
		_pick_ring(c, p)
	for i in _offs().size():
		_skewer_on_grill(c, side, i, cx + _offs()[i])
	# the brick wall in front, with its stone top and the ash door
	Kit.box(c, Rect2(x0, TOP_Y, x1 - x0, GRILL_Y - TOP_Y), BRICK)
	for row in 4:
		var y := TOP_Y + 6.0 + row * 14.0
		c.draw_line(Vector2(x0, y), Vector2(x1, y), MORTAR, 2.0)
		var off := 0.0 if row % 2 == 0 else 14.0
		var bx := x0 + off
		c.draw_line(Vector2(x0 + 2, y + 4), Vector2(x1 - 2, y + 4), BRICK.lightened(0.12), 3.0)
		var joints := PackedVector2Array()
		while bx < x1 - 4.0:
			if bx > x0 + 2.0:
				joints.append(Vector2(bx, y))
				joints.append(Vector2(bx, y + 14.0))
			bx += 28.0
		c.draw_multiline(joints, MORTAR, 2.0)
	var door := Rect2(cx - 26, GRILL_Y - 30, 52, 30)
	c.draw_rect(door.grow(3), Kit.INK)
	c.draw_rect(door, Color("1a0d0b"))
	for k in 5:
		var e := Kit.noise(k + side * 9 + int(s.t / 6.0) * 3)
		c.draw_circle(Vector2(cx - 18 + k * 9, GRILL_Y - 4 - 3 * e), 4.0 + 2.0 * e, Color(1.0, 0.35 + 0.3 * e, 0.1, 0.55 + 0.3 * e))
	Kit.box(c, Rect2(x0 - 6, TOP_Y - 6, x1 - x0 + 12, 9), STONE)
	c.draw_line(Vector2(x0 - 4, TOP_Y - 4), Vector2(x1 + 4, TOP_Y - 4), STONE.lightened(0.3), 2.0)

func _coals(c: CanvasItem, side: int, i: int, x: float, heat: float) -> void:
	var sl: Dictionary = s.slots[side][i]
	var warn := 0.0
	if sl.warn > 0:
		warn = 0.5 + 0.5 * sin(s.t * 0.9)
	for k in 6:
		var seed_n: int = side * 400 + i * 40 + k
		var px := x - 44.0 + 88.0 * Kit.noise(seed_n)
		var py := BACK_Y + 3.0 + 16.0 * Kit.noise(seed_n + 7)
		var glow := clampf(Kit.noise(seed_n + int(s.t / 7.0) * 17) * 0.8 * heat + warn * 0.8, 0.0, 1.0)
		var col := Color("5a1a10").lerp(Color("ff6a1f"), glow)
		if glow > 0.75:
			col = col.lerp(Color("fff2b0"), (glow - 0.75) * 3.0)
		c.draw_circle(Vector2(px, py), 7.0 + 3.0 * Kit.noise(seed_n + 3), col)
	if warn > 0.0:   # the fire is about to jump: white heat and sparks
		c.draw_circle(Vector2(x, COAL_Y), 26.0 + 6.0 * warn, Color(1.0, 0.95, 0.7, 0.25 + 0.25 * warn))
		for k in 4:
			var u := fposmod(s.t * 0.05 + Kit.noise(k + i * 5), 1.0)
			c.draw_circle(Vector2(x - 24 + 48 * Kit.noise(k * 3 + i), COAL_Y - 50.0 * u), 2.0, Color(1.0, 0.8, 0.3, 1.0 - u))
	if sl.flare > 0:
		var u := Kit.span(FLARE - sl.flare, 0, 6) * (1.0 - Kit.span(FLARE - sl.flare, FLARE - 12, FLARE))
		for k in 6:
			var fx := x - 30.0 + 12.0 * k
			var tall := (36.0 + 34.0 * Kit.noise(k + i * 7 + int(s.t / 3.0) * 11)) * u
			_flame(c, Vector2(fx, COAL_Y + 2), tall, 9.0, s.t * 0.4 + k)

func _flame(c: CanvasItem, at: Vector2, tall: float, wide: float, phase: float) -> void:
	if tall < 3.0:
		return
	var sway := sin(phase) * wide * 0.5
	var outer := PackedVector2Array([at + Vector2(-wide, 0), at + Vector2(-wide * 0.6, -tall * 0.5), at + Vector2(sway, -tall),
		at + Vector2(wide * 0.6, -tall * 0.5), at + Vector2(wide, 0)])
	c.draw_colored_polygon(outer, Color(1.0, 0.42, 0.1, 0.85))
	var inner := PackedVector2Array([at + Vector2(-wide * 0.55, 0), at + Vector2(sway * 0.7, -tall * 0.65), at + Vector2(wide * 0.55, 0)])
	c.draw_colored_polygon(inner, Color(1.0, 0.85, 0.3, 0.9))
	c.draw_circle(at + Vector2(0, -2), wide * 0.35, Color(1, 1, 0.85, 0.9))

## The ring under the skewer in front of each cook, in that cook's colour.
func _pick_ring(c: CanvasItem, cook: int) -> void:
	var side := _side_of(cook)
	var h: Dictionary = _cook(cook)
	if s.t >= PLAY or s.eat[cook] > 0:
		return
	var x: float = _centre(side) + _offs()[_picked(side, h)]
	var col: Color = Hero.CLOTH[cook]
	var pulse := 0.5 + 0.5 * sin(s.t * 0.2)
	c.draw_set_transform(Vector2(x, COAL_Y), 0.0, Vector2(1.0, 0.3))
	c.draw_arc(Vector2.ZERO, 46.0, 0.0, TAU, 32, Kit.INK, 7.0)
	c.draw_arc(Vector2.ZERO, 46.0, 0.0, TAU, 32, Color(col, 0.7 + 0.3 * pulse), 4.0)
	c.draw_set_transform(Vector2.ZERO)
	var y := SK_Y - 62.0 - 4.0 * pulse
	Kit.shape(c, PackedVector2Array([Vector2(x - 9, y - 9), Vector2(x + 9, y - 9), Vector2(x, y + 2)]), col, 2.5)

func _skewer_on_grill(c: CanvasItem, side: int, i: int, x: float) -> void:
	var sl: Dictionary = s.slots[side][i]
	if not sl.on:
		return
	var y: float = SK_Y - 30.0 * sl.lift - sl.z
	var spin := 0.0
	if sl.turn > 0:
		var u := 1.0 - float(sl.turn) / TURN
		y -= 8.0 * Kit.swell(u)
		spin = u * PI
	var low: bool = sl.lift < 0.5 and sl.z <= 0.0
	var down: float = sl.a if sl.down == 0 else sl.b
	if low and sl.turn == 0:
		_drips(c, sl, x, y, down)
	_smoke(c, sl, x, y)
	var ready := _perfect(sl.a, sl.b)
	if ready:                                 # ready: it shines
		for k in 2:
			c.draw_set_transform(Vector2(x, y), 0.0, Vector2(1.0, 0.62))
			c.draw_circle(Vector2.ZERO, 52.0 - 12.0 * k + 3.0 * sin(s.t * 0.25), Color(1.0, 0.85, 0.35, 0.3))
			c.draw_set_transform(Vector2.ZERO)
	_skewer(c, sl.kind, sl.a, sl.b, sl.down, Vector2(x, y), 0.0, spin, sl.squash, sl.grain, 1.0, 1.5)
	if s.t < PLAY and sl.z <= 0.0 and sl.turn == 0:
		var up: float = sl.b if sl.down == 0 else sl.a
		if maxf(sl.a, sl.b) <= BURNT and (ready or down >= 0.75 and up < 0.75):
			_sign(c, Vector2(x, y - 46.0), ready, _at_grill(side).any(func(p): return _picked(side, _cook(p)) == i))
	if sl.flash > 0:
		c.draw_circle(Vector2(x, y), 34.0 * Kit.ease_out(1.0 - sl.flash / 12.0), Color(1, 0.9, 0.5, 0.25 * sl.flash / 12.0))

## What this skewer asks for: a round arrow, turn me; a golden arrow up, take me off.
func _sign(c: CanvasItem, at: Vector2, ready: bool, mine: bool) -> void:
	var size := (1.15 if mine else 0.85) + 0.1 * sin(s.t * 0.3)
	c.draw_set_transform(at, 0.0, Vector2(size, size))
	if ready:
		var arrow := PackedVector2Array([Vector2(0, -20), Vector2(17, -2), Vector2(7, -2), Vector2(7, 13), Vector2(-7, 13), Vector2(-7, -2), Vector2(-17, -2)])
		Kit.shape(c, arrow, GOLD, 3.5)
		c.draw_line(Vector2(-3, 9), Vector2(-3, -5), Color("fff3c0"), 3)
	else:
		var turn: float = s.t * 0.09
		for k in 2:
			for q in 2:
				var a := turn + q * PI
				var tone := Kit.INK if k == 0 else Color.WHITE
				c.draw_arc(Vector2.ZERO, 13, a, a + 2.2, 10, tone, 10.0 if k == 0 else 4.5)
				var tip := Vector2(cos(a + 2.75), sin(a + 2.75)) * 13.0
				var out := Vector2(cos(a + 2.2), sin(a + 2.2))
				var wide := 11.0 if k == 0 else 7.0
				c.draw_colored_polygon(PackedVector2Array([tip, out * (13.0 + wide), out * (13.0 - wide)]), tone)
	c.draw_set_transform(Vector2.ZERO)

## Fat drops falling from the meat into the coals, each one making the coals flare a little.
func _drips(c: CanvasItem, sl: Dictionary, x: float, y: float, down: float) -> void:
	if down < 0.25 or down > 1.6:
		return
	var n := 1 + int(down * 2.2) + (3 if sl.warn > 0 else 0)
	for k in n:
		var period := 22.0 + 10.0 * Kit.noise(sl.grain + k)
		var clock: float = s.t + period * Kit.noise(sl.grain + k * 5)
		var round_n := int(clock / period)
		var u := fposmod(clock, period) / period
		var dx := x - 26.0 + 52.0 * Kit.noise(sl.grain + k * 3 + round_n * 7)
		var from := y + 12.0
		var dy := from + (COAL_Y - from) * Kit.ease_in(u)
		if u < 0.82:
			c.draw_circle(Vector2(dx, dy), 2.6, Kit.INK)
			c.draw_circle(Vector2(dx, dy), 1.8, Color(1.0, 0.93, 0.6))
		else:
			var v := (u - 0.82) / 0.18
			_flame(c, Vector2(dx, COAL_Y + 3), 18.0 * Kit.swell(v), 5.0, k)

## Smoke over the meat: thin and white while it cooks, grey when it is past the point, black when it burns.
func _smoke(c: CanvasItem, sl: Dictionary, x: float, y: float) -> void:
	var worst := maxf(sl.a, sl.b)
	if worst < 0.3:
		return
	var dark := Kit.span(worst, 1.05, BURNT)
	var n := 2 + int(dark * 4.0)
	for k in n:
		var u := fposmod(s.t / 80.0 + Kit.noise(sl.grain + k * 11), 1.0)
		var px := x - 14.0 + 28.0 * Kit.noise(sl.grain + k) + 30.0 * u + 6.0 * sin(u * 9.0 + k)
		var py := y - 12.0 - 90.0 * u
		var col := Color(0.92, 0.9, 0.88).lerp(Color(0.12, 0.08, 0.08), dark)
		c.draw_circle(Vector2(px, py), 6.0 + 14.0 * u, Color(col, (0.22 + 0.35 * dark) * (1.0 - u)))

# ---------------------------------------------------------------- the meat

static func _done_col(d: float) -> Color:
	# three colours that nobody can mix up: pink is raw, gold is ready, black is burnt
	if d < 0.72:
		return Color("ef4f74").lerp(Color("d98a86"), Kit.span(d, 0.1, 0.72))
	if d < 0.78:
		return Color("d98a86").lerp(Color("ffb52e"), Kit.span(d, 0.72, 0.78))
	if d <= 1.15:
		return Color("ffb52e").lerp(Color("e08a1c"), Kit.span(d, 0.78, 1.15))
	return Color("9a5220").lerp(Color("2a1814"), Kit.span(d, 1.15, BURNT))

## One skewer: rod, handle and pieces. The upper half of each piece shows the side that faces up, the lower half
## the side over the coals. spin goes from 0 to PI during a turn.
func _skewer(c: CanvasItem, kind: int, a: float, b: float, down: int, at: Vector2, angle: float, spin: float, squash: float, grain: int, size: float, tall := 1.0) -> void:
	var base := Transform2D(angle, Vector2(size * 1.1 * (1.0 + squash * 0.5), size * 1.1 * tall * (1.0 - squash)), 0.0, at)
	c.draw_set_transform_matrix(base)
	c.draw_line(Vector2(-37, 0), Vector2(31, 0), Kit.INK, 6.0)
	c.draw_line(Vector2(-37, 0), Vector2(31, 0), STEEL, 3.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-37, -3), Vector2(-43, 0), Vector2(-37, 3)]), STEEL)
	Kit.limb(c, Vector2(30, 0), Vector2(39, 0), 4.5, 5.0, WOOD, 2.5)
	var flip := absf(cos(spin))
	var up_d: float = b if down == 0 else a
	var down_d: float = a if down == 0 else b
	if spin > PI * 0.5:   # halfway through a turn the two sides trade places on screen
		var keep := up_d
		up_d = down_d
		down_d = keep
	var top_col := _done_col(up_d)
	var bot_col := _done_col(down_d)
	var full := PackedVector2Array(FULL_SHAPE)
	var top := PackedVector2Array(TOP_HALF)
	var bot := PackedVector2Array(BOT_HALF)
	var count := 3
	var gap := 20.0
	var w := 9.5
	var h := 13.0
	if kind == 1:
		w = 9.0
		h = 10.5
	elif kind == 2:
		count = 5
		gap = 12.0
		w = 5.2
		h = 7.5
	for k in count:
		var px := (k - (count - 1) * 0.5) * gap - 3.0
		var wob := Kit.noise(grain + k) * 2.0 - 1.0
		var hh := h * maxf(flip, 0.18) * (1.0 + 0.08 * wob)
		var o := Vector2(px, wob)
		c.draw_set_transform_matrix(base * Transform2D(0.0, Vector2(w + 2.5, hh + 2.5), 0.0, o))
		c.draw_colored_polygon(full, Kit.INK)
		c.draw_set_transform_matrix(base * Transform2D(0.0, Vector2(w, hh), 0.0, o))
		c.draw_colored_polygon(top, top_col)
		c.draw_colored_polygon(bot, bot_col)
		c.draw_set_transform_matrix(base)
		if kind == 0:   # picanha: the white cap of fat on its left edge, browning a little too
			var fat_col := FAT.lerp(Color("c98a4a"), Kit.span(maxf(up_d, down_d), 0.5, 1.4))
			c.draw_line(o + Vector2(-w + 2.0, -hh + 3.0), o + Vector2(-w + 2.0, hh - 3.0), fat_col, 4.0)
		elif kind == 1:   # sausage: a twine knot between links
			c.draw_line(o + Vector2(w + 1.0, -3), o + Vector2(w + 1.0, 3), Color("e8dcc0"), 2.0)
		if hh < 4.0:
			continue
		# grill marks on a side that is browned, embers in one that is black
		for half_k in 2:
			var d: float = up_d if half_k == 0 else down_d
			var sgn := -1.0 if half_k == 0 else 1.0
			if d > 0.6:
				var mark := Color(0.16, 0.07, 0.04, clampf((d - 0.6) * 2.0, 0.0, 0.8))
				c.draw_line(o + Vector2(-w * 0.4, sgn * hh * 0.2), o + Vector2(-w * 0.4 + 3.0, sgn * hh * 0.75), mark, 2.0)
				c.draw_line(o + Vector2(w * 0.3, sgn * hh * 0.2), o + Vector2(w * 0.3 + 3.0, sgn * hh * 0.75), mark, 2.0)
			if d > 1.3:
				var ember := 0.5 + 0.5 * sin(s.t * 0.3 + k + half_k)
				c.draw_circle(o + Vector2(-w * 0.3 + w * 0.6 * Kit.noise(grain + k * 3 + half_k), sgn * hh * 0.5), 1.8, Color(1.0, 0.4, 0.1, ember))
		if up_d < 1.2:
			c.draw_line(o + Vector2(-w * 0.4, -hh * 0.62), o + Vector2(w * 0.2, -hh * 0.72), top_col.lightened(0.35), 2.0)
	c.draw_set_transform(Vector2.ZERO)

# ---------------------------------------------------------------- table, plates, flights, faces

func _table(c: CanvasItem) -> void:
	var wide := 80.0 if s.players != 3 else 112.0
	Kit.shadow(c, Vector2(480, 506), wide * 2.0 + 10.0)
	for lx in [480.0 - wide + 14.0, 480.0 + wide - 22.0]:
		Kit.box(c, Rect2(lx, 470, 8, 34), WOOD.darkened(0.3), 2.5)
	Kit.box(c, Rect2(480.0 - wide, 462, wide * 2.0, 10), WOOD, 3.0)
	c.draw_line(Vector2(484.0 - wide, 464), Vector2(476.0 + wide, 464), WOOD.lightened(0.25), 2.0)
	for side in _grills():
		if s.win >= -1 and _at_grill(side).any(_won):       # it is up in the air by now
			continue
		var jolt := Kit.swell(float(s.bump[side]) / 12.0)
		_plate(c, Vector2(_plate_x(side), PLATE_Y + 5.0 * jolt), s.plate[side], 1.0 + 0.18 * jolt)
	for sh in s.shine:   # a full plate shines and goes up and away
		var u := Kit.span(sh.t, 10, 60)
		var at := Vector2(_plate_x(sh.side), PLATE_Y - 70.0 * Kit.ease_in(u))
		c.draw_circle(at + Vector2(0, -6), 40.0 * (1.0 - u), Color(1, 0.9, 0.5, 0.35 * (1.0 - u)))
		_plate(c, at, sh.items, 1.0 + 0.2 * Kit.swell(Kit.span(sh.t, 0, 14)))

func _plate(c: CanvasItem, at: Vector2, items: Array, size: float) -> void:
	c.draw_set_transform(at, 0.0, Vector2(size, size * 0.36))
	c.draw_circle(Vector2.ZERO, 31.0, Kit.INK)
	c.draw_circle(Vector2.ZERO, 28.5, Color("f3efe6"))
	c.draw_circle(Vector2.ZERO, 19.0, Color("dcd6ca"))
	c.draw_set_transform(Vector2.ZERO)
	for k in items.size():
		var it: Dictionary = items[k]
		var o := Vector2(-15.0 + 10.0 * k, -4.0 - 3.0 * (k % 2)) * size
		_skewer(c, it.kind, it.a, it.b, 0, at + o, -0.5 + 0.3 * k, 0.0, 0.0, it.grain, 0.42 * size)

func _flying(c: CanvasItem, f: Dictionary) -> void:
	var u: float = float(f.t) / f.dur
	var to := Vector2(_plate_x(f.side), PLATE_Y - 8.0)
	var arc := 110.0
	if f.q < 0:
		var h: Dictionary = _cook(f.to)
		to = Vector2(h.x + 12.0 * h.dir, h.y - 150.0)
		arc = 170.0
	var from := Vector2(f.x0, f.y0)
	var at := from.lerp(to, Kit.ease_io(u))
	at.y -= arc * 4.0 * u * (1.0 - u)
	var size := lerpf(1.0, 0.5 if f.q >= 0 else 0.8, u)
	_skewer(c, f.kind, f.a, f.b, 0, at, f.spin * f.t * (3.0 if f.q < 0 else 1.0), 0.0, 0.0, f.grain, size)
	if f.q < 0:   # trailing black smoke
		for k in 4:
			var back := from.lerp(to, Kit.ease_io(maxf(u - 0.05 * (k + 1), 0.0)))
			back.y -= arc * 4.0 * maxf(u - 0.05 * (k + 1), 0.0) * (1.0 - maxf(u - 0.05 * (k + 1), 0.0))
			c.draw_circle(back, 6.0 + 3.0 * k, Color(0.12, 0.08, 0.08, 0.4 - 0.08 * k))

## The cook who got the burnt one: chewing, cheeks puffed and green, eyes shut tight, smoke out of the head.
func _face(c: CanvasItem, cook: int) -> void:
	var h: Dictionary = _cook(cook)
	var t := EAT - int(s.eat[cook])
	var d: Dictionary = h.duplicate()
	d.st = "hurt"
	d.t = mini(t, 7)
	var p: Dictionary = Hero._pose(d, s.t)
	var shake := sin(t * 1.3) * 2.0 * (1.0 - Kit.span(t, 30, 60))
	var head := Vector2(h.x + p.head.x * h.dir + shake, h.y - p.head.y)
	var chew := absf(sin(t * 0.6))
	for k in [-1.0, 1.0]:
		c.draw_circle(head + Vector2(k * 12.0, 6.0), 6.0 + 2.5 * chew, Color(0.55, 0.75, 0.35, 0.85))
	for k in [-1.0, 1.0]:   # eyes squeezed shut
		var e := head + Vector2(k * 6.0 + 4.0 * h.dir, -3.0)
		c.draw_line(e + Vector2(-3, -3), e + Vector2(3, 0), Kit.INK, 2.5)
		c.draw_line(e + Vector2(-3, 3), e + Vector2(3, 0), Kit.INK, 2.5)
	var mouth := head + Vector2(5.0 * h.dir, 9.0)
	if t < 22:
		c.draw_circle(mouth, 5.0 - 2.0 * chew, Color("1c1210"))
	else:
		c.draw_circle(mouth + Vector2(0, 2), 4.0, Color("e8707a"))
		c.draw_circle(mouth, 3.0, Kit.INK)
	for k in 4:
		var u := fposmod(t / 34.0 + k * 0.25, 1.0)
		var at := head + Vector2((k - 1.5) * 8.0 + 10.0 * sin(u * 6.0 + k), -18.0 - 48.0 * u)
		c.draw_circle(at, 4.0 + 8.0 * u, Color(0.25, 0.22, 0.24, 0.6 * (1.0 - u)))
	for k in 2:   # wavy lines of disgust
		var x: float = head.x + (k * 2 - 1) * 26.0
		var wave := PackedVector2Array()
		for m in 5:
			wave.append(Vector2(x + sin(t * 0.4 + m) * 3.0, head.y - 8.0 + m * 6.0))
		c.draw_polyline(wave, Color(0.5, 0.7, 0.3), 2.5)

func _pop(c: CanvasItem, p: Dictionary) -> void:
	if p.points < 0:
		Kit.burst(c, Vector2(p.x, p.y), p.t, 46.0, Color("6d6a5a"), int(p.x))
		return
	var big: bool = p.points >= 150
	Kit.burst(c, Vector2(p.x, p.y), p.t, 64.0 if big else 30.0, GOLD, int(p.x) + p.points)
	var up := Kit.ease_out(Kit.span(p.t, 0, 14))
	var col := GOLD if p.points >= 100 else (Color.WHITE if p.points > 0 else Color("9a9a9a"))
	Kit.text(c, ("+%d" % p.points) if big else str(p.points), Vector2(p.x, p.y - 16 - 34 * up), 40 if big else 24, Color(col, 1.0 - Kit.span(p.t, 36, 50)))

## The winner holds a full plate high, sparks rising from their grill.
func _trophy(c: CanvasItem, cook: int) -> void:
	var side := _side_of(cook)
	var h: Dictionary = _cook(cook)
	if h.st != "cheer":
		return
	var p: Dictionary = Hero._pose(h, s.t)
	var hand := Vector2(h.x + p.hand_a.x * h.dir, h.y - h.z - p.hand_a.y)
	var u := Kit.ease_out(Kit.span(h.t, 0, 20))
	var at: Vector2 = Vector2(_plate_x(side), PLATE_Y).lerp(hand + Vector2(0, -8), u)
	c.draw_circle(at, 46.0, Color(1, 0.9, 0.5, 0.2 + 0.1 * sin(s.t * 0.3)))
	_plate(c, at, [], 1.0 + 0.9 * u)
	for k in 13:                              # a mountain of meat falls onto it, one after the other
		var fall := Kit.span(h.t, 16 + k * 4, 26 + k * 4)
		if fall <= 0.0:
			continue
		var row := 0 if k < 5 else 1 if k < 9 else 2 if k < 12 else 3
		var first: int = [0, 5, 9, 12][row]
		var many: int = [5, 4, 3, 1][row]
		var o := Vector2((k - first - (many - 1) * 0.5) * 17.0, -8.0 - 19.0 * row - 130.0 * (1.0 - Kit.ease_in(fall)))
		_skewer(c, k % 3, 0.95, 0.9, 0, at + o, -0.2 + 0.4 * Kit.noise(k + 3), 0.0, 0.25 * (1.0 - Kit.span(h.t, 26 + k * 4, 34 + k * 4)) if fall >= 1.0 else 0.0, k * 31 + side, 0.85, 1.3)
	for k in 14:
		var v := fposmod(s.t / 70.0 + Kit.noise(k + side * 50), 1.0)
		var x: float = _centre(side) - 150.0 + 300.0 * Kit.noise(k * 7 + side) + 20.0 * sin(v * 8.0 + k)
		c.draw_circle(Vector2(x, COAL_Y - 220.0 * v), 2.5 * (1.0 - v) + 1.0, Color(1.0, 0.7 + 0.3 * v, 0.3, 1.0 - v))

func make_sounds() -> Dictionary:
	return {
		"clack": Synth.mix([Synth.tone(520, 300, 0.07, 0.4, "triangle"), Synth.hiss(0.04, 0.3, 0.1)]),
		"turn": Synth.mix([Synth.tone(900, 700, 0.05, 0.25, "triangle"), Synth.after(Synth.hiss(0.02, 0.1, 0.0), Synth.hiss(0.45, 0.45, 0.05), 0.03)]),
		"rack": Synth.mix([Synth.tone(640, 380, 0.09, 0.35, "square"), Synth.hiss(0.05, 0.2, 0.2)]),
		"drip": Synth.mix([Synth.hiss(0.09, 0.3, 0.0), Synth.tone(1400, 900, 0.03, 0.12)]),
		"spit": Synth.after(Synth.hiss(0.08, 0.35, 0.0), Synth.after(Synth.hiss(0.06, 0.3, 0.0), Synth.hiss(0.1, 0.35, 0.0), 0.1), 0.12),
		"pop": Synth.mix([Synth.hiss(0.05, 0.5, 0.0), Synth.tone(700, 300, 0.04, 0.3)]),
		"flare": Synth.mix([Synth.hiss(0.6, 0.6, 0.88), Synth.tone(90, 40, 0.5, 0.5), Synth.hiss(0.4, 0.25, 0.2)]),
		"ready": Synth.after(Synth.hiss(0.06, 0.3, 0.0), Synth.tone(1320, 1320, 0.25, 0.2), 0.03),
		"whoosh": Synth.mix([Synth.tone(260, 820, 0.2, 0.18), Synth.hiss(0.2, 0.25, 0.6)]),
		"plate": Synth.mix([Synth.tone(2350, 2340, 0.25, 0.18), Synth.tone(3520, 3500, 0.15, 0.1)]),
		"coin": Synth.after(Synth.tone(988, 988, 0.1, 0.25, "square"), Synth.tone(1319, 1319, 0.3, 0.25, "square"), 0.07),
		"bonus": Synth.after(Synth.after(Synth.tone(784, 784, 0.12, 0.3, "square"), Synth.tone(988, 988, 0.12, 0.3, "square"), 0.1), Synth.tone(1568, 1568, 0.45, 0.3, "square"), 0.2),
		"bleh": Synth.after(Synth.tone(240, 150, 0.25, 0.4, "saw"), Synth.tone(170, 90, 0.5, 0.4, "saw"), 0.22),
		"bell": Synth.mix([Synth.tone(880, 878, 1.2, 0.35), Synth.tone(2217, 2210, 0.7, 0.2), Synth.tone(3520, 3500, 0.3, 0.1)]),
		"cheer": Synth.after(Synth.tone(523, 523, 0.15, 0.3, "square"), Synth.after(Synth.tone(659, 659, 0.15, 0.3, "square"), Synth.tone(1047, 1047, 0.6, 0.3, "square"), 0.15), 0.15),
	}
