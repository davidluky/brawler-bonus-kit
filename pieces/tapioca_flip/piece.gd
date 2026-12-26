extends "res://kit/piece.gd"
## tapioca_flip: two tapioca carts on the beach front of Fortaleza at sunset. A party game for two.
##
## Storyboard
## 0-1 s   Two painted carts side by side, coals glowing in a long clay trough. Each cook holds an iron pan over the
##         coals. A chevron of each cook's colour hops over their head. The back hand shakes a sieve: white starch
##         rains into the pan and becomes a grainy white disc.
## 1-3 s   The disc sets: grainy white -> smooth cream -> golden spots, more and more steam. Hold any button: the cook
##         crouches and shakes the pan, harder the longer they hold, and the disc slides behind the pan.
##         Let go: the pan flicks up and the disc flies. The longer the shake, the higher it goes, the more it turns and
##         the longer it is away. It bends in the air: edges hang while it rises, flap up while it falls.
##         A ring of the cook's colour on the counter marks where it will come down; the shadow tightens as it falls.
## catch   The pan under it: the disc slaps flat, the pan dips, a puff of steam, coconut rains on it, it folds in half
##         and slides onto the plate. One point, one more for each full turn in the air. Three turns or more: the
##         whole stage holds for four ticks and the number shines.
## miss    Under the head instead of the pan: it lands on the head, still hot, steams there, the cook pats it and
##         shakes their hand. It stays on as a hat until the end; more hats stack up.
##         Under nothing: it slaps flat on the counter, wasted.
## early   Let go before it has set: it falls apart in the air and rains crumbs.
## late    Left too long it goes brown, smokes grey, then black. A burnt one is worth nothing and has to be eaten:
##         the cook chews with puffed cheeks and smoke out of the head for 1.4 s. A tap of the button only makes it hop.
## high    A big toss leaves the top of the screen; both cooks lean back and watch it with round mouths.
## 19-26 s The coals get hotter: everything cooks faster, flames and steam rise. A tock every second for the last five.
## 26 s    Bell, TIME! What is in the air still comes down. The winner lifts their plate of tapiocas over their head among
##         sparks; the other slumps over their cart under a small rain cloud. A draw: both cheer.
##
## One player: the second cart is worked by a rival of the piece, the same body, its choices drawn with rand_int,
## less steady; its points are in s.rival.
const PLAY := 26 * 60
const ENDING := 170
const CX := [240.0, 720.0]     # middle of each cart
const COOK_Y := 404.0          # feet of the cooks, behind the carts
const PAN_DX := 70.0           # the pan is this far in front of the body
const PAN_Z := 104.0           # and this high above the feet
const HEAD_DX := 9.0
const HEAD_Z := 186.0
const COUNTER_Z := 44.0        # a missed tapioca lands on the counter, this high
const REACH := 92.0            # the pan moves this far to each side of the middle of the cart
const LAND := 86.0             # and a tapioca comes down this far at most
const CATCH := 31.0
const HEAD_W := 22.0
const G := 0.36
const RATE := 1.0 / 150.0      # from raw to 1.0 in 2.5 s
const SET := 0.42              # before this it falls apart in the air
const BURN := 1.3              # after this it is black
const EAT_AT := 1.62           # left in the pan this long, it has to be eaten
const CHARGE := 1.0 / 132.0    # a full shake takes 2.2 s
const HOP := 0.08              # less than this is only a hop in the pan
const BATTER := 30
const SERVE := 26
const WAIT := 20
const EAT := 84
const OUCH := 34
const BUTTONS := 16 | 32 | 64 | 256

const TEAL := Color("1c9c9a")
const CREAM := Color("f3e6cf")
const MAROON := Color("7b2b3b")
const WOOD := Color("9b6136")
const CLAY := Color("b4562f")
const IRON := Color("3a3540")
const GOLD := Color("ffcf3f")
const RAW := Color("f6f4ee")
const SETC := Color("fbf1d6")
const BROWN := Color("b0682e")
const BLACK := Color("2a1914")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Tapioca flip", "city": "fortaleza", "seconds": 28, "versus": true}

func start() -> void:
	s.sd = []
	for side in 2:
		s.sd.append({"st": "wait", "t": WAIT - 8, "cook": 0.0, "charge": 0.0, "held": false, "toss": 99, "hop": 0,
			"recoil": 0, "plate": 0, "hats": [], "fly": {}, "made": 0, "turns": 0, "hot": 0})
	s.crumbs = []
	s.splats = []
	s.fx = []
	s.hold = 0
	s.win = -2       # -2 not yet, -1 a draw, 0 or 1 the side that won
	s.luck = rand_int(0, 9999)
	s.rung = false
	s.tock = PLAY - 300   # the next second to be heard at the end
	s.rival = 0
	s.rplan = [0.6, 0, 0.0, 12]
	s.heroes[0].x = CX[0] - 40.0
	s.heroes[0].y = COOK_Y
	s.heroes[0].dir = 1
	if s.players == 1:   # alone: the second cart belongs to the piece
		s.heroes.append(Hero.make(1, CX[1] + 40.0, COOK_Y, -1))
	s.heroes[1].x = CX[1] + 40.0
	s.heroes[1].y = COOK_Y
	s.heroes[1].dir = -1

func _add(side: int, points: int) -> void:
	if side == 1 and s.players == 1:
		s.rival += points
	else:
		s.score[side] += points

func _heat() -> float:
	return 1.0 + 0.4 * Kit.ease_in(Kit.span(s.t, PLAY - 420, PLAY))

func _go(d: Dictionary, st: String) -> void:
	d.st = st
	d.t = 0

func _pan_x(side: int) -> float:
	var h: Dictionary = s.heroes[side]
	return h.x + PAN_DX * h.dir

# ---------------------------------------------------------------- play

func tick(inputs: Array) -> void:
	for f in s.fx:
		f.t += 1
	s.fx = s.fx.filter(func(f): return f.t < 50)
	for b in s.crumbs:
		b.t += 1
		if b.z > COUNTER_Z:
			b.vz -= G
			b.z = maxf(b.z + b.vz, COUNTER_Z)
			b.x += b.vx
	s.crumbs = s.crumbs.filter(func(b): return b.t < 130)
	for sp in s.splats:
		sp.t += 1
	s.splats = s.splats.filter(func(sp): return sp.t < 160)
	if s.hold > 0:   # a big catch holds the whole stage for a moment
		s.hold -= 1
		return
	var heat := _heat()
	for side in 2:
		var input := 0
		if s.win == -2:
			input = inputs[side] if side < s.players else _brain(side, true)
		_side(side, input, heat)
	if s.t >= PLAY and not s.rung:   # never "==": a big catch can hold the clock over that tick
		s.rung = true
		play("bell")
	elif s.tock < PLAY and s.t >= s.tock and s.t < PLAY:
		s.tock += 60
		play("tock")
	if s.t >= PLAY and s.win == -2 and (s.t >= PLAY + 95 or s.t >= PLAY + 20 and s.sd[0].fly.is_empty() and s.sd[1].fly.is_empty()):
		_final()

func _side(side: int, input: int, heat: float) -> void:
	var d: Dictionary = s.sd[side]
	var h: Dictionary = s.heroes[side]
	d.t += 1
	d.toss += 1
	d.recoil = maxi(d.recoil - 1, 0)
	d.hop = maxi(d.hop - 1, 0)
	d.hot = maxi(d.hot - 1, 0)
	var down := input & BUTTONS != 0
	var released: bool = d.held and not down
	d.held = down
	_walk(side, d, h, input)
	if not d.fly.is_empty():
		_fly(side, d, h)
	match d.st:
		"wait":
			if d.t >= WAIT and s.t < PLAY - 40:
				_go(d, "batter")
				d.cook = 0.0
				d.charge = 0.0
				d.made += 1
				if side == 1 and s.players == 1:
					_rival_plan()
				play("pour")
		"batter":
			if d.t >= BATTER:
				_go(d, "pan")
		"pan":
			if s.t >= PLAY:
				d.charge = 0.0
				return
			var was: float = d.cook
			d.cook += RATE * heat
			if was < BURN and d.cook >= BURN:
				play("burn")
			if was < SET and d.cook >= SET:   # it has set: the grains melt together, a ring of light says "now you may"
				s.fx.append({"kind": "ready", "x": _pan_x(side), "y": COOK_Y - PAN_Z - 3.0, "t": 0, "n": side})
				play("set")
			if d.cook >= EAT_AT:
				_eat(side)
				return
			if down:
				d.charge = minf(d.charge + CHARGE, 1.0)
			elif released and d.charge > 0.0:
				_release(side, d, h)
		"serve":
			if d.t >= SERVE:
				d.plate += 1
				_go(d, "wait")
		"eat":
			if d.t >= EAT:
				_go(d, "wait")
		"ouch":
			if d.t >= OUCH:
				_go(d, "wait")

func _walk(side: int, d: Dictionary, h: Dictionary, input: int) -> void:
	h.t += 1
	if s.win != -2:
		return
	var dx := float(int(input & Kit.RIGHT != 0) - int(input & Kit.LEFT != 0))
	if d.st in ["eat", "ouch"]:
		dx = 0.0
	var speed := Hero.WALK_X * (0.5 if d.st == "pan" and d.charge > 0.0 else 1.0)
	h.x += dx * speed
	var lo: float = CX[side] - REACH - PAN_DX * h.dir
	var hi: float = CX[side] + REACH - PAN_DX * h.dir
	h.x = clampf(h.x, lo, hi)
	var st := "walk" if dx != 0.0 else "idle"
	if h.st != st:
		h.st = st
		h.t = 0

func _release(side: int, d: Dictionary, h: Dictionary) -> void:
	var c: float = d.charge
	d.charge = 0.0
	if c < HOP:
		d.hop = 14
		play("hop")
		return
	var high := 50.0 + 280.0 * c
	var x0 := _pan_x(side)
	d.toss = 0
	if d.cook < SET:   # not set yet: it falls apart in the air
		for i in 9:
			s.crumbs.append({"x": x0 + rand_float(-26, 26), "z": PAN_Z + rand_float(0, 10), "vx": rand_float(-1.6, 1.6),
				"vz": rand_float(2.0, 3.2) + high * 0.012, "t": 0, "side": side, "k": rand_int(0, 999)})
		_go(d, "wait")
		play("crumble")
		return
	var vz := sqrt(2.0 * G * high)
	var air := 2.0 * vz / G
	var off := rand_float(0.08, 0.3) * high * (1.0 if rand_int(0, 1) == 0 else -1.0)
	var land := clampf(x0 + off, CX[side] - LAND, CX[side] + LAND)
	var turns := 0.35 + high / 88.0
	d.fly = {"x": x0, "z": PAN_Z, "vx": (land - x0) / air, "vz": vz, "rot": 0.0, "spin": turns / air, "cook": d.cook,
		"land": land, "high": high, "t": 0}
	_go(d, "air")
	play("whoosh")

func _fly(side: int, d: Dictionary, h: Dictionary) -> void:
	var f: Dictionary = d.fly
	var z0: float = f.z
	f.t += 1
	f.vz -= G
	f.z += f.vz
	f.x += f.vx
	f.rot += f.spin
	if f.vz >= 0.0:
		return
	var x: float = f.x
	if z0 > HEAD_Z and f.z <= HEAD_Z and absf(x - (h.x + HEAD_DX * h.dir)) < HEAD_W:
		_hat(side, d, f)
	elif z0 > PAN_Z and f.z <= PAN_Z and absf(x - _pan_x(side)) <= CATCH:
		_catch(side, d, f)
	elif f.z <= COUNTER_Z and f.cook >= BURN:   # black ones are eaten wherever they fall: dropping it is no way out
		_burnt(side, d, f, Vector2(x, COOK_Y - COUNTER_Z))
	elif f.z <= COUNTER_Z:
		s.splats.append({"x": x, "side": side, "cook": f.cook, "t": 0})
		d.fly = {}
		_go(d, "wait")
		play("splat")

func _catch(side: int, d: Dictionary, f: Dictionary) -> void:
	var turns := int(floorf(f.rot + 0.12))
	d.fly = {}
	d.recoil = 12
	d.cook = f.cook
	var at := Vector2(_pan_x(side), COOK_Y - PAN_Z - 20.0)
	s.fx.append({"kind": "steam", "x": at.x, "y": at.y + 14.0, "t": 0, "n": 0})
	play("flop")
	if f.cook >= BURN:
		_eat(side)
		return
	var points := 1 + turns
	_add(side, points)
	d.turns = turns
	_go(d, "serve")
	s.fx.append({"kind": "pop", "x": at.x, "y": at.y - 20.0, "t": 0, "n": points})
	play("coin")
	if turns >= 3:
		s.hold = 4
		s.fx.append({"kind": "shine", "x": at.x, "y": at.y, "t": 0, "n": side})
		play("big")

## A burnt one that missed the pan: he picks it up and eats it all the same.
func _burnt(side: int, d: Dictionary, f: Dictionary, at: Vector2) -> void:
	d.cook = f.cook
	d.fly = {}
	s.fx.append({"kind": "steam", "x": at.x, "y": at.y, "t": 0, "n": 1})
	play("flop")
	_eat(side)

func _hat(side: int, d: Dictionary, f: Dictionary) -> void:
	if f.cook >= BURN:
		var who: Dictionary = s.heroes[side]
		_burnt(side, d, f, Vector2(who.x + HEAD_DX * who.dir, COOK_Y - HEAD_Z - 4.0))
		return
	if d.hats.size() < 6:
		d.hats.append({"cook": f.cook, "tilt": rand_float(-0.3, 0.3)})
	d.fly = {}
	d.hot = 150
	_go(d, "ouch")
	var h: Dictionary = s.heroes[side]
	s.fx.append({"kind": "steam", "x": h.x + HEAD_DX * h.dir, "y": COOK_Y - HEAD_Z - 4.0, "t": 0, "n": 1})
	play("hat")

func _eat(side: int) -> void:
	var d: Dictionary = s.sd[side]
	d.cook = maxf(d.cook, BURN + 0.05)
	d.charge = 0.0
	_go(d, "eat")
	play("munch")

func _final() -> void:
	var mine: int = s.score[0]
	var theirs: int = s.score[1] if s.players > 1 else s.rival
	s.win = 0 if mine > theirs else (1 if theirs > mine else -1)
	for side in 2:
		var h: Dictionary = s.heroes[side]
		if s.win == side or s.win == -1:
			Hero.cheer(h)
		else:
			h.st = "slump"
			h.t = 0
	play("cheer")

func finished() -> bool:
	return s.t >= PLAY + ENDING

# ---------------------------------------------------------------- the cooks who think

func bot(p: int) -> int:
	return _brain(p, false)

## The rival's plan for each tapioca, drawn at the start of it: how much to shake, which mistake, how far off, how slow.
func _rival_plan() -> void:
	var m := rand_int(0, 99)
	var mistake := 1 if m < 15 else (2 if m < 25 else (3 if m < 32 else 0))
	s.rplan = [rand_float(0.12, 0.72), mistake, rand_float(-46, 46), rand_int(12, 34)]

## [shake, mistake, error in px, ticks before reacting]. Mistakes: 1 aims the head, 2 looks away until it burns,
## 3 lets go before it has set. A player's bot takes its plan from the luck of the game, never from its number.
func _plan(side: int, rival: bool) -> Array:
	if rival:
		return s.rplan
	var d: Dictionary = s.sd[side]
	var k: int = s.luck + side * 977 + int(d.made) * 131
	var r2 := Kit.noise(k + 2)
	var mistake := 1 if r2 < 0.12 else (2 if r2 < 0.17 else (3 if r2 < 0.21 else 0))
	return [0.3 + 0.7 * sqrt(Kit.noise(k + 1)), mistake, (Kit.noise(k + 3) - 0.5) * 30.0, 6 + int(14.0 * Kit.noise(k + 4))]

## Plays either cart. Never changes `s`.
func _brain(side: int, rival: bool) -> int:
	var d: Dictionary = s.sd[side]
	var h: Dictionary = s.heroes[side]
	if s.win != -2:
		return 0
	var plan := _plan(side, rival)
	var shake: float = plan[0]
	var mistake: int = plan[1]
	var err: float = plan[2]
	var slow: int = plan[3]
	var target: float = CX[side] - PAN_DX * h.dir
	var out := 0
	if d.st == "air":
		var f: Dictionary = d.fly
		if f.t < slow:
			return 0
		target = f.land - (HEAD_DX if mistake == 1 else PAN_DX) * h.dir + err * 0.5
		if absf(target - h.x) > 2.5:
			out = Kit.RIGHT if target > h.x else Kit.LEFT
		return out
	if absf(target - h.x) > 26.0 and d.st != "pan":
		out = Kit.RIGHT if target > h.x else Kit.LEFT
	if d.st != "pan" or s.t >= PLAY or d.t < slow:
		return out
	if mistake == 2 and d.cook < BURN + 0.04:
		return out
	if d.charge >= shake and (d.cook >= SET + 0.05 or mistake == 3):
		return 0
	return out | Kit.PUNCH

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var heat := _heat() if s.t < PLAY else 1.0 - 0.5 * Kit.span(s.t, PLAY, PLAY + 90)
	for side in 2:
		_body(c, side)
	for side in 2:
		_cart(c, side, heat)
	_beach_things(c)
	for sp in s.splats:
		_splat(c, sp)
	for side in 2:
		_marks(c, side)
	for side in 2:
		_pan(c, side)
	for side in 2:
		_hats(c, side)
	for b in s.crumbs:
		_crumb(c, b)
	for side in 2:
		var d: Dictionary = s.sd[side]
		if not d.fly.is_empty():
			_flying(c, side, d.fly)
	for f in s.fx:
		_fx(c, f)
	if s.t < 100:   # everybody finds their own cook first
		for side in 2:
			var h: Dictionary = s.heroes[side]
			var hop := 6.0 * absf(sin(s.t * 0.12))
			var tip := Vector2(h.x, COOK_Y - 222.0 - hop)
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[side])
	if s.t >= PLAY:
		_ending(c)

## The pose of a cook: the kit's pose, then the arms and the head moved for the pan, the sieve, the hat and the end.
func _pose(side: int) -> Dictionary:
	var h: Dictionary = s.heroes[side]
	var d: Dictionary = s.sd[side]
	var p: Dictionary = Hero._pose(h, s.t)
	if h.st == "cheer":
		return p
	if h.st == "slump":
		var k := Kit.ease_out(Kit.span(h.t, 0, 18))
		p.chest = p.chest.lerp(Vector2(16, 116), k)
		p.head = p.head.lerp(Vector2(34, 128), k)
		p.hand_a = p.hand_a.lerp(Vector2(40, 88), k)
		p.hand_b = p.hand_b.lerp(Vector2(30, 90), k)
		return p
	var c: float = d.charge
	var shake := Vector2(sin(s.t * 1.3) * (1.0 + 5.0 * c), cos(s.t * 2.6) * (0.5 + 3.0 * c)) if c > 0.0 else Vector2.ZERO
	p.hip.y -= 8.0 * c
	p.chest += Vector2(4.0 * c, -12.0 * c)
	p.head += Vector2(4.0 * c, -13.0 * c)
	p.hand_a = Vector2(36.0 - 4.0 * c, PAN_Z - 2.0 - 12.0 * c) + shake
	p.hand_b = Vector2(12, 98)
	var flick := Kit.swell(Kit.span(d.toss, 0, 14))
	p.hand_a += Vector2(4, 40) * flick
	p.chest.y += 8.0 * flick
	p.head.y += 10.0 * flick
	p.hand_a.y -= 8.0 * Kit.swell(Kit.span(12 - d.recoil, 0, 12))
	var look := _look(side)
	p.head += Vector2(-11, 3) * look
	p.chest.x -= 6.0 * look
	if look > 0.0 and d.st == "air":   # their own tapioca, too high: a hand over the eyes to follow it
		p.hand_b = p.hand_b.lerp(Vector2(30, 176), Kit.ease_out(look * 1.6 if look < 0.625 else 1.0))
	match d.st:
		"batter":
			p.hand_b = Vector2(56.0 + 4.0 * sin(s.t * 1.7), 150.0 + 3.0 * sin(s.t * 3.4))
		"ouch":
			var u := Kit.span(d.t, 0, OUCH)
			p.head.y -= 9.0 * Kit.swell(Kit.span(d.t, 0, 10))
			p.hand_b = Vector2(10.0 + 10.0 * sin(d.t * 1.1), 196.0 - 40.0 * Kit.span(d.t, 14, 30))
			p.chest.x -= 6.0 * Kit.swell(u)
		"eat":
			p.hand_b = Vector2(26.0, 158.0 + 3.0 * sin(d.t * 0.9))
			p.hand_a = Vector2(30, 92)
	return p

## 0..1: how far back the cook leans to watch a tapioca that went too high (their own or the other one's).
func _look(side: int) -> float:
	var top := 0.0
	for k in 2:
		var f: Dictionary = s.sd[k].fly
		if not f.is_empty():
			var z: float = f.z
			top = maxf(top, Kit.ease_io(Kit.span(z, 250.0, 400.0)) * (1.0 if k == side else 0.7))
	return top

func _look_at(side: int) -> Vector2:
	var best: Vector2 = Vector2(_pan_x(side), COOK_Y - PAN_Z)
	var top := 0.0
	for k in 2:
		var f: Dictionary = s.sd[k].fly
		if not f.is_empty():
			var z: float = f.z
			if k == side or z > 260.0:
				if z > top:
					top = z
					best = Vector2(f.x, COOK_Y - z)
	return best

static func _v(p: Vector2) -> Vector2:
	return Vector2(p.x, -p.y)

func _body(c: CanvasItem, side: int) -> void:
	var h: Dictionary = s.heroes[side]
	var d: Dictionary = s.sd[side]
	var p := _pose(side)
	var cloth: Color = Hero.CLOTH[side]
	var trim: Color = Hero.TRIM[side]
	var skin := Color("c98d62")
	var dark := cloth.darkened(0.35)
	var dir: float = h.dir
	c.draw_set_transform(Vector2(h.x, h.y - h.z), 0.0, Vector2(dir, 1))
	var hip := _v(p.hip)
	var chest := _v(p.chest)
	var head := _v(p.head)
	var hand_a := _v(p.hand_a)
	var hand_b := _v(p.hand_b)
	var elbow_b := Kit.joint(chest + Vector2(-9, 3), hand_b, 35, 35, -1)
	Kit.limb(c, chest + Vector2(-9, 3), elbow_b, 9, 8, skin.darkened(0.18))
	Kit.limb(c, elbow_b, hand_b, 8, 7, skin.darkened(0.18))
	Kit.disc(c, hand_b, 9, skin.darkened(0.18))
	if d.st == "batter":   # the sieve of starch in the back hand
		var sv := hand_b + Vector2(12, 4)
		c.draw_set_transform(Vector2(h.x, h.y - h.z) + Vector2(sv.x * dir, sv.y), 0.0, Vector2(1, 0.4))
		c.draw_circle(Vector2.ZERO, 19, Kit.INK)
		c.draw_circle(Vector2.ZERO, 16, Color("d8c08a"))
		c.draw_circle(Vector2(0, -3), 12, RAW)
		c.draw_set_transform(Vector2(h.x, h.y - h.z), 0.0, Vector2(dir, 1))
	Kit.limb(c, hip + Vector2(-7, 0), hip + Vector2(-9, 40), 14, 12, dark.darkened(0.2))
	Kit.limb(c, hip + Vector2(6, 0), hip + Vector2(8, 40), 15, 12, dark)
	Kit.limb(c, hip, chest, 16, 21, cloth)
	c.draw_line(hip + Vector2(-15, -5), hip + Vector2(15, -5), trim, 6)
	# the apron, white with a hem of lace
	var ap := PackedVector2Array([chest + Vector2(4, 8), chest + Vector2(20, 10), hip + Vector2(24, 26), hip + Vector2(-2, 26)])
	Kit.shape(c, ap, CREAM, 2.5)
	c.draw_line(chest + Vector2(4, 8), chest + Vector2(-12, -4), Kit.INK, 2.0)
	var wave := sin(s.t * 0.17) * 6.0 + (10.0 if h.st == "walk" else 0.0)
	for i in 2:   # the loose ends of the head band follow the body late
		var tail := PackedVector2Array([head + Vector2(-15, -5), head + Vector2(-29, 1 + i * 7 - wave * 0.4), head + Vector2(-43, 7 + i * 9 - wave)])
		c.draw_polyline(tail, Kit.INK, 8)
		c.draw_polyline(tail, trim, 4)
	Kit.limb(c, chest + Vector2(2, -12), head, 7, 7, skin)
	Kit.disc(c, head, 17, skin)
	c.draw_line(head + Vector2(-17, -5), head + Vector2(17, -7), trim, 7)
	_face(c, side, head, dir)
	var elbow_a := Kit.joint(chest + Vector2(7, 3), hand_a, 35, 35, -1)
	Kit.limb(c, chest + Vector2(7, 3), elbow_a, 10, 9, skin)
	Kit.limb(c, elbow_a, hand_a, 9, 8, skin)
	Kit.disc(c, hand_a, 10, skin)
	c.draw_set_transform(Vector2.ZERO)

## The face, drawn in the cook's own space (x forward): one eye that follows the tapioca, a mouth that tells the story.
func _face(c: CanvasItem, side: int, head: Vector2, dir: float) -> void:
	var h: Dictionary = s.heroes[side]
	var d: Dictionary = s.sd[side]
	var look := _look(side)
	var eye := head + Vector2(7, -3)
	var to := _look_at(side) - Vector2(h.x, h.y)
	to.x *= dir
	var pupil := eye + (to - eye).normalized() * 2.2
	var wide := 4.2 + 1.6 * look
	c.draw_circle(eye, wide + 1.2, Kit.INK)
	c.draw_circle(eye, wide, Color.WHITE)
	if d.st == "eat" or h.st == "slump":
		c.draw_line(eye + Vector2(-4, 0), eye + Vector2(4, 1), Kit.INK, 2.5)   # eye shut
	else:
		c.draw_circle(pupil, 2.2, Kit.INK)
	if look > 0.3 or d.st == "ouch":
		c.draw_line(eye + Vector2(-5, -8 - 3 * look), eye + Vector2(4, -10 - 3 * look), Kit.INK, 2.5)
	var mouth := head + Vector2(12, 8)
	if d.st == "eat":   # cheeks full of burnt tapioca
		var chew := 1.0 + 0.15 * sin(d.t * 0.8)
		c.draw_circle(head + Vector2(8, 6), 9.0 * chew + 1.5, Kit.INK)
		c.draw_circle(head + Vector2(8, 6), 9.0 * chew, Color("a9b56a"))
	elif h.st == "cheer":
		c.draw_arc(mouth + Vector2(-2, -3), 5, 0.2, PI - 0.2, 8, Kit.INK, 2.5)
	elif h.st == "slump":
		c.draw_arc(mouth + Vector2(-2, 3), 4, PI + 0.3, TAU - 0.3, 8, Kit.INK, 2.5)
	elif look > 0.4 or d.st == "ouch":
		c.draw_circle(mouth, 3.0 + 1.5 * look, Kit.INK)
		c.draw_circle(mouth, 1.5 + 1.0 * look, Color("7a2a2a"))
	else:
		c.draw_line(mouth + Vector2(-4, 0), mouth + Vector2(2, 0), Kit.INK, 2.0)

func _cart(c: CanvasItem, side: int, heat: float) -> void:
	var cx: float = CX[side]
	var dir := 1.0 if side == 0 else -1.0
	var x0 := cx - (175.0 if side == 0 else 140.0)
	var x1 := cx + (140.0 if side == 0 else 175.0)
	var top := 372.0
	var bot := 452.0
	Kit.shadow(c, Vector2(cx, bot + 4.0), x1 - x0 + 40.0)
	# wheels behind the front
	for wx in [x0 + 44.0, x1 - 44.0]:
		c.draw_circle(Vector2(wx, bot + 2.0), 27, Kit.INK)
		c.draw_circle(Vector2(wx, bot + 2.0), 23, WOOD.darkened(0.2))
		for k in 4:
			var a := k * PI / 4.0
			c.draw_line(Vector2(wx, bot + 2.0) - Vector2(cos(a), sin(a)) * 20.0, Vector2(wx, bot + 2.0) + Vector2(cos(a), sin(a)) * 20.0, WOOD.lightened(0.15), 3.0)
		c.draw_circle(Vector2(wx, bot + 2.0), 6, Kit.INK)
	# the counter top seen from above
	Kit.shape(c, PackedVector2Array([Vector2(x0 - 6, top), Vector2(x0 + 4, top - 18), Vector2(x1 - 4, top - 18), Vector2(x1 + 6, top)]), WOOD.lightened(0.1))
	c.draw_line(Vector2(x0 + 2, top - 15), Vector2(x1 - 2, top - 15), WOOD.lightened(0.3), 2.0)
	# the long clay trough of coals
	var t0 := cx - 118.0
	var t1 := cx + 118.0
	Kit.shape(c, PackedVector2Array([Vector2(t0, 362), Vector2(t0 + 6, 340), Vector2(t1 - 6, 340), Vector2(t1, 362)]), CLAY)
	c.draw_colored_polygon(PackedVector2Array([Vector2(t0 + 8, 344), Vector2(t0 + 12, 338), Vector2(t1 - 12, 338), Vector2(t1 - 8, 344)]), Color("2a1411"))
	for k in 16:
		var e := Kit.noise(k * 7 + side * 31 + int(s.t / 7.0) * 3)
		var gx := t0 + 16.0 + k * (t1 - t0 - 32.0) / 15.0
		c.draw_circle(Vector2(gx, 341.0 + 2.0 * Kit.noise(k + side * 5)), 4.0 + 2.5 * e, Color(1.0, 0.3 + 0.35 * e * heat, 0.08, 0.6 + 0.3 * e))
	for k in 6:   # flames lick up, higher when the coals are hotter
		var u := fposmod(s.t * 0.035 + Kit.noise(k + side * 13), 1.0)
		var fx := t0 + 24.0 + (t1 - t0 - 48.0) * Kit.noise(k * 3 + side * 7 + int(s.t * 0.035 + Kit.noise(k + side * 13)) * 11)
		var tall := (12.0 + 10.0 * heat * heat) * Kit.swell(u)
		Kit.shape(c, PackedVector2Array([Vector2(fx - 6, 340), Vector2(fx, 340 - tall), Vector2(fx + 6, 340)]), Color(1.0, 0.55, 0.15, 0.85), 0.0)
		c.draw_colored_polygon(PackedVector2Array([Vector2(fx - 3, 340), Vector2(fx, 340 - tall * 0.55), Vector2(fx + 3, 340)]), Color(1.0, 0.9, 0.4, 0.9))
	c.draw_line(Vector2(t0 + 2, 348), Vector2(t1 - 2, 348), CLAY.lightened(0.2), 2.0)
	c.draw_line(Vector2(t0, 362), Vector2(t1, 362), CLAY.darkened(0.3), 2.0)
	# bowl of starch at the back end, plate at the outer end
	var bx := cx + 128.0 * dir
	Kit.shape(c, PackedVector2Array([Vector2(bx - 20, 352), Vector2(bx + 20, 352), Vector2(bx + 14, 366), Vector2(bx - 14, 366)]), CLAY.lightened(0.1), 2.5)
	c.draw_set_transform(Vector2(bx, 352), 0.0, Vector2(1, 0.32))
	c.draw_circle(Vector2(0, -6), 17, RAW)
	c.draw_set_transform(Vector2.ZERO)
	_plate(c, Vector2(cx - 140.0 * dir, 362), 0 if s.heroes[side].st == "cheer" else s.sd[side].plate, 1.0)
	# the painted front: teal boards, cream trim, the diamonds of the beach walk below
	Kit.box(c, Rect2(x0, top, x1 - x0, bot - top), TEAL)
	var boards := PackedVector2Array()
	var bxx := x0 + 26.0
	while bxx < x1 - 4.0:
		boards.append(Vector2(bxx, top + 4))
		boards.append(Vector2(bxx, bot - 2))
		bxx += 26.0
	c.draw_multiline(boards, TEAL.darkened(0.22), 2.0)
	c.draw_rect(Rect2(x0, bot - 24, x1 - x0, 20), CREAM)
	var dia := x0 + 12.0
	while dia < x1 - 8.0:
		c.draw_colored_polygon(PackedVector2Array([Vector2(dia - 9, bot - 14), Vector2(dia, bot - 21), Vector2(dia + 9, bot - 14), Vector2(dia, bot - 7)]), MAROON)
		dia += 24.0
	c.draw_line(Vector2(x0, bot - 24), Vector2(x1, bot - 24), Kit.INK, 2.0)
	# a folded tapioca painted on the front, steaming
	var tp := Vector2(cx - 70.0 * dir, top + 40.0)
	_folded(c, tp, 1.3, 0.9)
	for k in 3:
		var sx := tp.x - 14.0 + k * 14.0
		c.draw_polyline(PackedVector2Array([Vector2(sx, tp.y - 16), Vector2(sx + 4, tp.y - 22), Vector2(sx, tp.y - 28), Vector2(sx + 4, tp.y - 34)]), CREAM, 3.0)
	# a cashew painted on the front: the yellow and red fruit with the nut under it
	var cj := Vector2(cx + 56.0 * dir, top + 30.0)
	Kit.shape(c, PackedVector2Array([cj + Vector2(-11, -14), cj + Vector2(11, -14), cj + Vector2(15, -2), cj + Vector2(12, 10), cj + Vector2(0, 15), cj + Vector2(-12, 10), cj + Vector2(-15, -2)]), Color("f0b02a"), 2.5)
	c.draw_colored_polygon(PackedVector2Array([cj + Vector2(-2, -13), cj + Vector2(10, -13), cj + Vector2(14, -2), cj + Vector2(11, 9), cj + Vector2(2, 13)]), Color("e4472c"))
	Kit.shape(c, PackedVector2Array([cj + Vector2(-9, 15), cj + Vector2(6, 15), cj + Vector2(10, 21), cj + Vector2(3, 27), cj + Vector2(-4, 22), cj + Vector2(-9, 26), cj + Vector2(-12, 20)]), Color("9a8466"), 2.5)
	c.draw_line(cj + Vector2(-1, -14), cj + Vector2(3, -20), Color("4f7a2a"), 3.0)
	# lace of bobbins hanging from the edge of the counter
	c.draw_rect(Rect2(x0 - 6, top - 1, x1 - x0 + 12, 6), CREAM)
	var lx := x0 - 2.0
	while lx < x1 + 2.0:
		c.draw_arc(Vector2(lx + 6, top + 5), 6, 0.0, PI, 6, CREAM, 3.0)
		c.draw_circle(Vector2(lx + 6, top + 9), 1.5, MAROON)
		lx += 12.0
	c.draw_line(Vector2(x0 - 6, top - 1), Vector2(x1 + 6, top - 1), Kit.INK, 2.0)

## Between the carts, on the walk: a bunch of green coconuts, an open one, a pair of slippers left behind.
func _beach_things(c: CanvasItem) -> void:
	Kit.shadow(c, Vector2(478, 478), 100)
	Kit.Art.put(c, "beach", "coconut_bunch", Vector2(478, 480))
	Kit.shadow(c, Vector2(428, 504), 70)
	Kit.Art.put(c, "beach", "coconut_open", Vector2(428, 506))
	Kit.Art.put(c, "beach", "slipper_1", Vector2(530, 514))
	Kit.Art.put(c, "beach", "slipper_2", Vector2(556, 508))

## A plate with the folded tapiocas served so far.
func _plate(c: CanvasItem, at: Vector2, count: int, size: float) -> void:
	c.draw_set_transform(at, 0.0, Vector2(size, size * 0.34))
	c.draw_circle(Vector2.ZERO, 31, Kit.INK)
	c.draw_circle(Vector2.ZERO, 28, Color("e9eef2"))
	c.draw_arc(Vector2.ZERO, 22, 0, TAU, 24, Color("3f7fb0"), 3.0)
	c.draw_set_transform(Vector2.ZERO)
	for i in mini(count, 9):
		var y := at.y - 3.0 * size - i * 5.0 * size
		var x := at.x + (Kit.noise(i * 5) - 0.5) * 6.0 * size
		_folded(c, Vector2(x, y), size, 0.9)

## A folded tapioca: a half moon with the white filling showing at the edge.
func _folded(c: CanvasItem, at: Vector2, size: float, cook: float) -> void:
	var pts := PackedVector2Array()
	for k in 9:
		var a := PI + PI * k / 8.0
		pts.append(at + Vector2(cos(a) * 24.0, sin(a) * 9.0 - 2.0) * size)
	pts.append(at + Vector2(20, 3) * size)
	pts.append(at + Vector2(-20, 3) * size)
	Kit.shape(c, pts, _tone(cook), 2.0)
	c.draw_line(at + Vector2(-19, 0) * size, at + Vector2(19, 0) * size, Color.WHITE, 2.5 * size)

static func _tone(k: float) -> Color:
	if k < SET:
		return RAW.lerp(SETC, k / SET)
	if k < 1.0:
		return SETC.lerp(Color("f2cf8a"), (k - SET) / (1.0 - SET))
	if k < BURN:
		return Color("f2cf8a").lerp(BROWN, (k - 1.0) / (BURN - 1.0))
	return BROWN.lerp(BLACK, Kit.span(k, BURN - 0.06, BURN + 0.04))

## Ring where it will come down and the shadow under it, both on the counter.
func _marks(c: CanvasItem, side: int) -> void:
	var f: Dictionary = s.sd[side].fly
	if f.is_empty():
		return
	var z: float = f.z
	var u := Kit.span(z, 360.0, PAN_Z)
	var col: Color = Hero.CLOTH[side]
	c.draw_set_transform(Vector2(f.land, 357), 0.0, Vector2(1, 0.3))
	var r := 46.0 - 14.0 * u
	c.draw_arc(Vector2.ZERO, r, 0, TAU, 28, Kit.INK, 9.0)
	c.draw_arc(Vector2.ZERO, r, 0, TAU, 28, col.lightened(0.2 + 0.3 * u), 5.0)
	c.draw_set_transform(Vector2.ZERO)
	var k := clampf(1.0 - maxf(z - PAN_Z, 0.0) / 330.0, 0.3, 1.0)
	c.draw_set_transform(Vector2(f.x, 357), 0.0, Vector2(1, 0.3))
	c.draw_circle(Vector2.ZERO, 30.0 * k, Color(0.08, 0.03, 0.12, 0.55 * k))
	c.draw_set_transform(Vector2.ZERO)

## The pan in the front hand and what is in it.
func _pan(c: CanvasItem, side: int) -> void:
	var h: Dictionary = s.heroes[side]
	var d: Dictionary = s.sd[side]
	var p := _pose(side)
	var dir: float = h.dir
	var hand := Vector2(h.x + p.hand_a.x * dir, h.y - h.z - p.hand_a.y)
	if h.st == "cheer":   # the winner lifts the plate instead
		_plate(c, hand + Vector2(0, -18), d.plate, 1.25)
		return
	var at := hand + Vector2(34.0 * dir, 6.0)
	if h.st == "slump":
		at = hand + Vector2(22.0 * dir, 24.0)
	var tilt := -0.32 * dir * Kit.swell(Kit.span(d.toss, 0, 12))
	c.draw_line(hand, at - Vector2(30.0 * dir, 0), Kit.INK, 8.0)
	c.draw_line(hand, at - Vector2(30.0 * dir, 0), Color("6b4a33"), 4.0)
	c.draw_set_transform(at, tilt, Vector2(1, 0.34))
	c.draw_circle(Vector2(0, 8), 39, Kit.INK)
	c.draw_circle(Vector2(0, 8), 36, IRON.darkened(0.3))
	c.draw_circle(Vector2.ZERO, 39, Kit.INK)
	c.draw_circle(Vector2.ZERO, 35, IRON)
	c.draw_circle(Vector2(-4, -4), 30, IRON.lightened(0.08))
	c.draw_set_transform(Vector2.ZERO)
	Kit.disc(c, hand, 10, Color("c98d62"))
	match d.st:
		"batter":
			var u := Kit.span(d.t, 0, BATTER)
			for k in 26:
				var a := TAU * Kit.noise(k * 3 + d.made * 7)
				var r := 30.0 * sqrt(Kit.noise(k * 5 + 1)) * (0.5 + 0.5 * u)
				if Kit.noise(k * 11) < u + 0.1:
					c.draw_circle(at + Vector2(cos(a) * r, sin(a) * r * 0.3 - 2), 2.5, RAW)
			for k in 7:   # starch falling from the sieve
				var fall := fposmod(s.t * 0.09 + k / 7.0, 1.0)
				c.draw_circle(at + Vector2((Kit.noise(k + d.t) - 0.5) * 30.0, -46.0 + 40.0 * fall), 1.8, Color(RAW, 0.9))
		"pan", "eat":
			if d.st == "eat":
				var hb := Vector2(h.x + p.hand_b.x * dir, h.y - h.z - p.hand_b.y)
				var left := 1.0 - 0.8 * Kit.span(d.t, 6, EAT - 20)
				if d.t < EAT - 20:
					_folded(c, hb + Vector2(6.0 * dir, -4), left, BURN + 0.2)
				_steam(c, hb + Vector2(0, -6), BURN + 0.2, side)
				return
			var lag := Vector2(sin((s.t - 5) * 1.3) * (1.5 + 7.0 * d.charge), 0.0) if d.charge > 0.0 else Vector2.ZERO
			var hop := 16.0 * Kit.swell(Kit.span(14 - d.hop, 0, 14))
			_flat(c, at + lag + Vector2(0, -3 - hop), d.cook, 1.0 + 0.06 * Kit.swell(Kit.span(d.recoil, 0, 12)), d.made)
			_steam(c, at + lag + Vector2(0, -8), d.cook, side)
		"serve":
			var u := float(d.t)
			if u < 14.0:   # it slaps down, the edges flap and settle
				var flap := 12.0 * cos(u * 1.1) * (1.0 - u / 14.0)
				var at2 := at + Vector2(0, -3)
				_disc3d(c, at2, 0.0, flap, d.cook, d.made, 31.0 * (1.0 + 0.1 * Kit.swell(Kit.span(u, 0, 5))), 1.0)
				if u < 3.0:
					c.draw_set_transform(at2, 0.0, Vector2(1, 0.32))
					c.draw_circle(Vector2.ZERO, 30, Color(1, 1, 1, 0.6))
					c.draw_set_transform(Vector2.ZERO)
			elif u < 16.0:
				_flat(c, at + Vector2(0, -3), d.cook, 1.0, d.made)
			if u < 16.0:
				for k in 10:   # grated coconut rains on it
					var fall := Kit.span(u, k * 0.8, k * 0.8 + 8.0)
					var px := (Kit.noise(k * 3 + d.made) - 0.5) * 40.0
					c.draw_rect(Rect2(at + Vector2(px, -40.0 + 34.0 * Kit.ease_in(fall)), Vector2(3, 2)), Color.WHITE)
				_steam(c, at + Vector2(0, -8), d.cook, side)
			else:
				var k := Kit.ease_io(Kit.span(u, 16, SERVE))
				var to := Vector2(CX[side] - 140.0 * dir, 362.0 - 3.0 - d.plate * 5.0)
				var pos := at.lerp(to, k) + Vector2(0, -40.0 * Kit.swell(k))
				_folded(c, pos, 1.0, d.cook)

## A tapioca lying in the pan, seen from above: grainy when raw, smooth when set, spotted golden, then black.
func _flat(c: CanvasItem, at: Vector2, cook: float, size: float, grain: int) -> void:
	var col := _tone(cook)
	if size > 1.04:
		col = col.lerp(Color.WHITE, 0.6)
	c.draw_set_transform(at, 0.0, Vector2(size, size * 0.32))
	c.draw_circle(Vector2.ZERO, 32, Kit.INK)
	c.draw_circle(Vector2.ZERO, 30, col.darkened(0.08 + 0.1 * Kit.span(cook, 0.6, 1.2)))
	c.draw_circle(Vector2(-3, -3), 25, col)
	c.draw_set_transform(Vector2.ZERO)
	_spots(c, at, cook, size, grain, Vector2(1.0, 0.32))

func _spots(c: CanvasItem, at: Vector2, cook: float, size: float, grain: int, squash: Vector2) -> void:
	if cook < SET:   # raw: grains of starch
		for k in 12:
			var a := TAU * Kit.noise(grain * 13 + k)
			var r := 24.0 * sqrt(Kit.noise(grain * 7 + k * 3))
			c.draw_circle(at + Vector2(cos(a) * r * squash.x, sin(a) * r * squash.y) * size, 1.6, Color("d6d0c2"))
		return
	var n := int(14.0 * Kit.span(cook, 0.55, 1.25))
	for k in n:
		var a := TAU * Kit.noise(grain * 17 + k)
		var r := 25.0 * sqrt(Kit.noise(grain * 5 + k * 7))
		var col := Color("c98a3e") if cook < 1.15 else Color("6b3a1c")
		c.draw_circle(at + Vector2(cos(a) * r * squash.x, sin(a) * r * squash.y) * size, 2.2 + 1.4 * Kit.noise(k + grain), col)

## Steam that grows as it cooks; grey smoke when it is going too far, black when it has burnt.
func _steam(c: CanvasItem, at: Vector2, cook: float, side: int) -> void:
	var n := 1 + int(4.0 * Kit.span(cook, 0.2, 1.0)) + int(2.0 * Kit.span(cook, 1.1, BURN))
	for k in n:
		var u := fposmod(s.t * 0.022 + k / float(n) + Kit.noise(k + side * 9), 1.0)
		var base := at + Vector2((Kit.noise(k * 3 + side) - 0.5) * 44.0, -60.0 * u)
		var sway := sin(s.t * 0.08 + k * 1.7) * 7.0
		var line := PackedVector2Array([base, base + Vector2(sway * 0.5, -10), base + Vector2(sway, -20)])
		var a := 0.75 * Kit.swell(u)
		if cook < 1.12:
			c.draw_polyline(line, Color(1, 1, 1, a), 5.0)
		else:
			var grey := 0.65 - 0.55 * Kit.span(cook, 1.12, BURN)
			c.draw_circle(base + Vector2(sway, -8.0 - 30.0 * u), 7.0 + 14.0 * u, Color(grey, grey, grey, a))

## A tapioca in the air: a soft disc turning forward over its depth axis, bending with the air.
func _disc3d(c: CanvasItem, at: Vector2, angle: float, bend: float, cook: float, grain: int, radius: float, up := 0.75) -> void:
	var top_col := _tone(cook * up)
	var bot_col := _tone(cook)
	var ca := cos(angle)
	var sa := sin(angle)
	var face := ca   # > 0: the side that was up is seen
	var col := top_col if face >= 0.0 else bot_col
	var ring := PackedVector2Array()
	for j in 20:
		var th := TAU * j / 20.0
		var u := cos(th) * radius
		var v := sin(th) * radius
		var w := bend * (u / radius) * (u / radius)
		ring.append(at + Vector2(u * ca - w * sa, -(u * sa + w * ca) + 0.34 * v))
	var mid := at + Vector2(-bend * 0.35 * sa, -bend * 0.35 * ca)
	var shade := col.darkened(0.12 * (1.0 - absf(face)))
	for j in 20:
		c.draw_primitive(PackedVector2Array([mid, ring[j], ring[(j + 1) % 20]]), PackedColorArray([shade, shade, shade]), PackedVector2Array())
	var line := ring.duplicate()
	line.append(ring[0])
	c.draw_polyline(line, Kit.INK, 3.0)
	if absf(face) > 0.35:
		_spots(c, mid, cook * (up if face >= 0.0 else 1.0), radius / 30.0, grain, Vector2(1.0, 0.34 * absf(face)))

func _flying(c: CanvasItem, side: int, f: Dictionary) -> void:
	var z: float = f.z
	var vz: float = f.vz
	var at := Vector2(f.x, COOK_Y - z)
	var dir := 1.0 if side == 0 else -1.0
	var bend := clampf(-vz * 0.85, -12.0, 12.0)
	_disc3d(c, at, float(f.rot) * TAU * dir, bend, f.cook, s.sd[side].made, 30.0)
	if f.cook >= 1.12:
		for k in 3:
			var u := fposmod(s.t * 0.05 + k / 3.0, 1.0)
			c.draw_circle(at + Vector2(-f.vx * 8.0 * u, 14.0 * u + 6.0), 5.0 + 6.0 * u, Color(0.3, 0.3, 0.3, 0.5 * (1.0 - u)))
	if at.y < 4.0:   # above the screen: a marker of the cook's colour at the top edge
		var tip := Vector2(f.x, 6.0)
		Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-11, 16), tip + Vector2(11, 16)]), Hero.CLOTH[side])

## Hats: every tapioca that landed on the head stays there, draped and steaming.
func _hats(c: CanvasItem, side: int) -> void:
	var d: Dictionary = s.sd[side]
	if d.hats.is_empty():
		return
	var h: Dictionary = s.heroes[side]
	var p := _pose(side)
	var dir: float = h.dir
	var head := Vector2(h.x + p.head.x * dir, h.y - h.z - p.head.y)
	var n: int = d.hats.size()
	for i in n:
		var hat: Dictionary = d.hats[i]
		var fresh := 1.0 - Kit.span(150 - d.hot, 0, 24) if i == n - 1 else 0.0
		var wob := sin(s.t * 0.21 + i) * 0.04 + sin((150 - d.hot) * 0.7) * 0.25 * fresh
		var at := head + Vector2(-2.0 * dir, -19.0 - 6.0 * i + 6.0 * fresh)
		_disc3d(c, at, float(hat.tilt) * 0.5 + wob, -19.0 + 8.0 * fresh, hat.cook, i * 41 + side, 33.0 + 6.0 * fresh, 1.0)
	if d.hot > 0 or s.t >= PLAY:   # still hot
		var top := head + Vector2(0, -24.0 - 5.0 * d.hats.size())
		for k in 3:
			var u := fposmod(s.t * 0.03 + k / 3.0, 1.0)
			var b := top + Vector2((k - 1) * 12.0, -36.0 * u)
			var sw := sin(s.t * 0.1 + k) * 5.0
			c.draw_polyline(PackedVector2Array([b, b + Vector2(sw, -9), b + Vector2(0, -18)]), Color(1, 1, 1, 0.6 * Kit.swell(u)), 3.5)
	if d.st == "eat":   # smoke from the head
		var top := head + Vector2(-6.0 * dir, -24.0 - 5.0 * d.hats.size())
		for k in 3:
			var u := fposmod(d.t * 0.04 + k / 3.0, 1.0)
			c.draw_circle(top + Vector2(sin(d.t * 0.2 + k) * 6.0, -40.0 * u), 6.0 + 7.0 * u, Color(0.25, 0.25, 0.25, 0.55 * (1.0 - u)))

func _splat(c: CanvasItem, sp: Dictionary) -> void:
	var a := 1.0 - Kit.span(sp.t, 110, 160)
	var squash := 1.0 + 0.25 * (1.0 - Kit.ease_out(Kit.span(sp.t, 0, 8)))
	var at := Vector2(sp.x, 360)
	c.draw_set_transform(at, 0.0, Vector2(squash, 0.3 / squash))
	c.draw_circle(Vector2.ZERO, 33, Color(Kit.INK, a))
	c.draw_circle(Vector2.ZERO, 30, Color(_tone(sp.cook), a))
	c.draw_set_transform(Vector2.ZERO)
	for k in 5:
		var off := Vector2((Kit.noise(k + int(sp.x)) - 0.5) * 90.0, (Kit.noise(k * 3 + int(sp.x)) - 0.5) * 10.0) * Kit.ease_out(Kit.span(sp.t, 0, 10))
		c.draw_circle(at + off, 3.0, Color(_tone(sp.cook), a))

func _crumb(c: CanvasItem, b: Dictionary) -> void:
	var a := 1.0 - Kit.span(b.t, 90, 130)
	var at := Vector2(b.x, COOK_Y - b.z)
	if b.z <= COUNTER_Z:
		at.y = 358.0 + 4.0 * Kit.noise(b.k)
	var r := 3.5 + 3.0 * Kit.noise(b.k)
	c.draw_circle(at, r + 1.5, Color(Kit.INK, a))
	c.draw_circle(at, r, Color(RAW, a))

func _fx(c: CanvasItem, f: Dictionary) -> void:
	match f.kind:
		"pop":
			var u := Kit.span(f.t, 0, 40)
			var size := 26.0 + 10.0 * Kit.swell(Kit.span(f.t, 0, 10))
			Kit.text(c, "+%d" % f.n, Vector2(f.x, f.y - 40.0 * Kit.ease_out(u)), int(size), GOLD if f.n >= 4 else Color.WHITE)
		"steam":
			var u := Kit.span(f.t, 0, 30)
			var big := 1.0 + float(f.n)
			for k in 6:
				var a := PI + PI * k / 5.0
				var at := Vector2(f.x, f.y) + Vector2(cos(a) * 30.0 * big, sin(a) * 14.0 * big) * Kit.ease_out(u)
				c.draw_circle(at, (7.0 + 5.0 * u) * big * 0.8, Color(1, 1, 1, 0.6 * (1.0 - u)))
		"ready":
			var u := Kit.span(f.t, 0, 22)
			c.draw_set_transform(Vector2(f.x, f.y), 0.0, Vector2(1, 0.32))
			c.draw_arc(Vector2.ZERO, 30.0 + 26.0 * Kit.ease_out(u), 0, TAU, 28, Color(1, 1, 0.85, 0.9 * (1.0 - u)), 4.0)
			c.draw_set_transform(Vector2.ZERO)
		"shine":
			Kit.burst(c, Vector2(f.x, f.y), f.t, 70.0, GOLD, int(f.n) * 9)

func _ending(c: CanvasItem) -> void:
	var u := Kit.overshoot(Kit.span(s.t, PLAY, PLAY + 16))
	if s.t < PLAY + 80:
		c.draw_set_transform(Vector2(480, 130), 0.0, Vector2(u, u))
		Kit.text(c, "TIME!", Vector2(0, 0), 70, GOLD)
		c.draw_set_transform(Vector2.ZERO)
	if s.win == -2:
		return
	for side in 2:
		var h: Dictionary = s.heroes[side]
		if h.st == "cheer":
			Kit.burst(c, Vector2(h.x, COOK_Y - 250.0), (s.t + side * 7) % 26, 50.0, Hero.CLOTH[side], side * 5 + int(s.t / 26.0))
		elif h.st == "slump":   # a small rain cloud over the one who lost
			var at := Vector2(h.x + 20.0 * h.dir, COOK_Y - 250.0 + 3.0 * sin(s.t * 0.1))
			var k := Kit.ease_out(Kit.span(h.t, 10, 30))
			for j in 4:
				var fall := fposmod(s.t * 0.06 + j * 0.25, 1.0)
				c.draw_line(at + Vector2(-18.0 + j * 12.0, 10.0 + 50.0 * fall), at + Vector2(-20.0 + j * 12.0, 18.0 + 50.0 * fall), Color(0.6, 0.75, 1.0, 0.8 * k), 2.5)
			for j in 4:
				c.draw_circle(at + Vector2(-24.0 + j * 16.0, -4.0 * (j % 2)) * k, 15.0 * k + 3.0, Kit.INK)
			for j in 4:
				c.draw_circle(at + Vector2(-24.0 + j * 16.0, -4.0 * (j % 2)) * k, 15.0 * k, Color("8d8a9c"))

func make_sounds() -> Dictionary:
	return {
		"pour": Synth.hiss(0.45, 0.18, 0.3),
		"set": Synth.mix([Synth.hiss(0.3, 0.2, 0.0), Synth.tone(1200, 1500, 0.08, 0.1, "triangle")]),
		"hop": Synth.tone(420, 620, 0.06, 0.2, "triangle"),
		"whoosh": Synth.mix([Synth.tone(240, 900, 0.25, 0.18), Synth.hiss(0.25, 0.25, 0.6)]),
		"flop": Synth.mix([Synth.tone(160, 70, 0.12, 0.5), Synth.after(Synth.hiss(0.04, 0.2, 0.2), Synth.hiss(0.5, 0.3, 0.0), 0.03)]),
		"coin": Synth.after(Synth.tone(988, 988, 0.1, 0.22, "square"), Synth.tone(1319, 1319, 0.25, 0.22, "square"), 0.07),
		"big": Synth.after(Synth.after(Synth.tone(784, 784, 0.1, 0.25, "square"), Synth.tone(988, 988, 0.1, 0.25, "square"), 0.08), Synth.tone(1568, 1568, 0.4, 0.25, "square"), 0.16),
		"hat": Synth.mix([Synth.tone(200, 90, 0.1, 0.5), Synth.after(Synth.hiss(0.3, 0.3, 0.0), Synth.tone(900, 1500, 0.25, 0.3, "saw"), 0.06)]),
		"splat": Synth.mix([Synth.tone(130, 60, 0.15, 0.5), Synth.hiss(0.12, 0.35, 0.4)]),
		"crumble": Synth.after(Synth.hiss(0.05, 0.3, 0.2), Synth.after(Synth.hiss(0.05, 0.25, 0.2), Synth.hiss(0.08, 0.25, 0.2), 0.07), 0.08),
		"burn": Synth.after(Synth.hiss(0.06, 0.4, 0.0), Synth.after(Synth.hiss(0.05, 0.35, 0.0), Synth.hiss(0.08, 0.4, 0.0), 0.09), 0.11),
		"munch": Synth.after(Synth.tone(180, 140, 0.1, 0.4, "saw"), Synth.after(Synth.tone(170, 130, 0.1, 0.4, "saw"), Synth.tone(240, 90, 0.4, 0.4, "saw"), 0.2), 0.2),
		"tock": Synth.tone(1100, 900, 0.05, 0.25, "triangle"),
		"bell": Synth.mix([Synth.tone(880, 878, 1.2, 0.35), Synth.tone(2217, 2210, 0.7, 0.2), Synth.tone(3520, 3500, 0.3, 0.1)]),
		"cheer": Synth.after(Synth.tone(523, 523, 0.15, 0.3, "square"), Synth.after(Synth.tone(659, 659, 0.15, 0.3, "square"), Synth.tone(1047, 1047, 0.6, 0.3, "square"), 0.15), 0.15),
	}
