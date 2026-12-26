extends "res://kit/piece.gd"
## BONFIRE JUMP. A June party on the sea front of Fortaleza: paper flags over the street, an accordion, a zabumba and a
## triangle playing baiao, couples dancing on the promenade, and a big bonfire of stacked logs at the end of the street.
## On the beat the big bonfire breathes out a row of little bonfires, bundles of burning sticks that roll across the street.
## Jump each row on the beat. Every clean jump lights one more paper flag of your string; one burn and the string goes dark.
##
## Storyboard (ticks of 1/60 s; the music sets everything, so nothing ever stops the clock)
##  0-0.5 s   the stick counts in: tak, tak, tak. Dusk, flags dark, the big bonfire breathing with the music.
##  0.5 s     the band starts (112 beats a minute). The couples sway "two to this side, two to that".
##  1.2 s     the big bonfire swells for one beat and spits the first row out of its base: five little fires that
##            roll left, sticks spinning, their light running over the street. It reaches you two beats later:
##            jump on the beat and it passes under your feet at the top of the jump.
##  0-8 s     step 1: a row every three or four beats, flames to the knee.
##  8-16 s    step 2: an accordion run, the band plays faster (128), a row every two or three beats, taller flames.
##  16-25 s   step 3: faster again (150), a row every two beats, flames to the thigh. The last row is the big one.
##  25-28 s   final chord, rockets over the sea, the couples throw their hats, the fighters cheer: VIVA!
##
## A clean jump: the fire passes under the feet, +100, +100 more when the jump left on the beat, +20 for each lit flag,
## a ding and the next flag of your string lights up with a pop. Twelve in a row: the whole string blazes, +500.
## A burn: the fighter freezes 4 ticks with the shoe on fire, then hops twice in panic, flailing, the shoe smoking for
## two seconds. -100 and the flags of that string go out one by one, from the last.
## Fair by construction: a row travels two beats between the two fighters, so both meet it on a beat; rows are at least
## two beats apart (48 ticks or more, a jump lasts 38); the reach of a fire is the width and height that is drawn.
const T0 := 30                     # the band starts here
const SEGS := [[32, 14, 44.0], [28, 18, 52.0], [24, 22, 58.0]]   # ticks per beat, beats, height of the flames
const END_MUSIC := 1510
const PLAY := 1530
const ENDING := 170
const LIFT := 19                   # ticks from takeoff to the top of a jump: the fire is under you then
const HALF := 19.0                 # half the width of a little bonfire at its base
const FOOT := 16.0                 # half the width of the feet of a fighter
const GAP := 300.0                 # px between the two fighters: two beats of travel
const X_OUT := 846.0               # where the rows leave the big bonfire
const HOMES := [260.0, 560.0]
const HOME_ALONE := 470.0
const X_MAX := 780.0
const DEPTHS := [368.0, 397.0, 426.0, 455.0, 484.0]
const SLANT := 0.45                # a row runs at a slant across the street: the near fires trail behind
const FLAGS := 12
const OUCH := 28
const BIG := Vector2(902, 434)
const BIG_FINAL := 66.0

const INK := Color("1b1020")
const FIRE_OUT := Color("d8402a")
const FIRE_MID := Color("ff8c1a")
const FIRE_IN := Color("ffd23c")
const FIRE_HEART := Color("fff6cf")
const GOLD := Color("ffcf3f")
const WOOD := Color("6b3a24")
const WOOD_END := Color("c98442")
const PAPER := [Color("e8383f"), Color("ffcf3f"), Color("49a35a"), Color("2f8fd0"), Color("e85fa0"), Color("f2a02c")]
const SKY_FIRE := [Color("ffd23c"), Color("ff5a4f"), Color("5fe0d0"), Color("e85fa0"), Color("b8f060"), Color("fff6cf")]
# a flame: around from the bottom left, three tongues, the middle one the tallest (y = -1 is its full height)
const FLAME := [Vector2(-0.42, 0.04), Vector2(-0.2, 0.09), Vector2(0.0, 0.1), Vector2(0.2, 0.09), Vector2(0.42, 0.04),
	Vector2(0.5, -0.12), Vector2(0.47, -0.3), Vector2(0.36, -0.44), Vector2(0.4, -0.64), Vector2(0.24, -0.5), Vector2(0.16, -0.7),
	Vector2(0.03, -1.0), Vector2(-0.08, -0.74), Vector2(-0.2, -0.58), Vector2(-0.38, -0.8), Vector2(-0.34, -0.52),
	Vector2(-0.47, -0.32), Vector2(-0.5, -0.12)]
# the accordion: an eighth note each, -1 rests. Notes 0..9: D F G A B C D E F G (G mixolydian, the sound of baiao)
const TUNE := [[2, 4, 6, -1, 6, 5, 4, 3, 5, -1, 7, 6, 8, 6, 4, -1], [6, 8, 9, -1, 9, 8, 7, 6, 5, 7, 6, 4, 3, 4, 2, -1]]
const CHORDS := [0, 0, 1, 2]
const NOTES := [293.7, 349.2, 392.0, 440.0, 493.9, 523.3, 587.3, 659.3, 698.5, 784.0]
const COUPLE_X := [112.0, 404.0, 668.0]
const DRESS := [Color("e85fa0"), Color("ffcf3f"), Color("3f9fe0")]
const DOTS := [Color("ffe36b"), Color("e8383f"), Color("fff1d6")]
const SHIRT := [Color("c8322a"), Color("2f6fb0"), Color("3f8f4a")]
const SKIN := [Color("8a5230"), Color("c98a5a"), Color("6f4127")]

func info() -> Dictionary:
	return {"kind": "bonus", "title": "Bonfire jump", "city": "fortaleza", "seconds": 26}

func start() -> void:
	s.ref = HOMES[1] if s.players > 1 else HOME_ALONE
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		h.x = HOMES[i] if s.players > 1 else HOME_ALONE
		h.y = 412.0 + 28.0 * i if s.players > 1 else 426.0
		h.dir = 1
	s.plan = []        # every row of the stage, written now: {id, due, v, h, big, hit, done}
	s.first = 0        # rows before this one are gone
	s.next = 0         # rows from this one on are still inside the big bonfire
	var at := T0
	for i in SEGS.size():
		var b: int = SEGS[i][0]
		var n: int = SEGS[i][1]
		var tall: float = SEGS[i][2]
		var gaps: Array = [[4, 3], [3, 2], [2, 2, 3]][i]
		var k := 3 if i == 0 else 1
		var final := i == SEGS.size() - 1
		while k <= n - (5 if final else 3):      # the far fighter meets it two beats later, still in the same tempo
			_row(at + k * b, b, tall, false)
			k += int(gaps[rand_int(0, gaps.size() - 1)])
		if final:      # the big one, as late as the music allows: alone, on the second to last beat; in two, two beats sooner
			_row(at + (n - 1 if s.players == 1 else n - 3) * b, b, BIG_FINAL, true)
		at += b * n
	s.ouch = [0, 0]
	s.burnt = [-999, -999]
	s.land = [-999, -999]      # when each fighter last came down: a puff of dust
	s.off = [99, 99]           # how far from a beat the last jump left
	s.lit = [0, 0]
	s.lit_at = [-99, -99]
	s.lost_at = [-999, -999]
	s.lost_n = [0, 0]
	s.full_at = [-999, -999]
	s.pops = []
	s.rockets = []

func _row(due: int, b: int, tall: float, big: bool) -> void:
	s.plan.append({"id": s.plan.size(), "due": due, "v": GAP / (2.0 * b), "h": tall, "big": big, "hit": [false, false], "done": [false, false]})

func finished() -> bool:
	return s.t >= PLAY + ENDING

# ---------------------------------------------------------------- time and music

## [step, beat in the step, ticks into the beat, ticks per beat]; step -1 before the band starts.
func _beat(t: int) -> Array:
	var at := T0
	for i in SEGS.size():
		var b: int = SEGS[i][0]
		var n: int = SEGS[i][1]
		if t < at:
			return [-1, 0, 0, b]
		if t < at + b * n or i == SEGS.size() - 1:
			return [i, (t - at) / b, (t - at) % b, b]
		at += b * n
	return [-1, 0, 0, 32]

## 1 on the beat, 0.6 between two beats: the flames breathe with the music.
func _pulse(t: int) -> float:
	if t < T0 or t >= END_MUSIC:
		return 0.9
	var bi := _beat(t)
	var into: int = bi[2]
	var b: int = bi[3]
	return 0.8 + 0.2 * cos(TAU * into / b)

func _off(t: int) -> int:
	if t < T0 or t >= END_MUSIC:
		return 99
	var bi := _beat(t)
	var into: int = bi[2]
	var b: int = bi[3]
	return mini(into, b - into)

func _x(w: Dictionary, t: int) -> float:
	var v: float = w.v
	var due: int = w.due
	var ref: float = s.ref
	return ref + v * (due + LIFT - t)

## Where the row is at the depth y of the street: its fires stand on a slanted line.
func _xy(w: Dictionary, t: int, y: float) -> float:
	return _x(w, t) + SLANT * (y - 426.0)

func _h(w: Dictionary, t: int) -> float:
	var tall: float = w.h
	return tall * _pulse(t)

func _music() -> void:
	var t: int = s.t
	if t == 6 or t == 14 or t == 22:
		play("tak")
	if t == END_MUSIC:
		play("fin")
		play("zab")
		return
	if t < T0 or t > END_MUSIC:
		return
	var bi := _beat(t)
	var step: int = bi[0]
	var b: int = bi[3]
	var q := b / 4
	var into: int = bi[2]
	if into % q != 0:
		return
	var n: int = bi[1] * 4 + into / q      # the sixteenth in this step
	var pos := n % 8                       # a bar of baiao is two beats, eight sixteenths
	if n == 0 and step > 0:
		play("run")
	if pos == 0 or pos == 4:
		play("zab")
	elif pos == 3:
		play("zab2")
	elif pos == 2 or pos == 6:          # the offbeat: open triangle and the bellows of the accordion
		play("tin")
		play("c%d" % CHORDS[(n / 8) % 4])
	else:
		play("tic")
	if n % 2 == 0:
		var line: Array = TUNE[(n / 32 + step) % 2]
		var note: int = line[(n / 2) % 16]
		if note >= 0:
			play("n%d" % note)

# ---------------------------------------------------------------- one tick

func tick(inputs: Array) -> void:
	_music()
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	# a row leaves the inside of the big bonfire one beat before it comes out: the bonfire swells meanwhile
	while s.next < s.plan.size() and _x(s.plan[s.next], s.t) <= X_OUT + GAP * 0.5:
		s.next += 1
	while s.first < s.next and _x(s.plan[s.first], s.t) < -80.0:
		s.first += 1
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		var input: int = inputs[i] if s.t < PLAY else 0
		if s.ouch[i] > 0:
			_panic(h, i, input)
		else:
			var was: String = h.st
			Hero.step(h, input)
			h.x = minf(h.x, X_MAX)
			if was == "jump" and h.st != "jump":
				s.land[i] = s.t
			if h.st == "jump" and h.t == 0:
				s.off[i] = _off(s.t)
	_fires()
	if s.t == PLAY:
		play("viva")
		for i in s.players:
			var h: Dictionary = s.heroes[i]
			s.ouch[i] = 0
			h.st = "idle"
			h.z = 0.0
			Hero.cheer(h)
	_rockets()

func _fires() -> void:
	for k in range(s.first, s.next):
		var w: Dictionary = s.plan[k]
		var x0 := _x(w, s.t)
		var v: float = w.v
		if x0 > X_OUT:
			continue
		if x0 + v > X_OUT:
			play("fire")
			if w.big:
				play("boom")
		var top := _h(w, s.t)
		for i in s.players:
			if w.done[i]:
				continue
			var h: Dictionary = s.heroes[i]
			var hx: float = h.x
			var hz: float = h.z
			var hy: float = h.y
			var x := _xy(w, s.t, hy)       # the fire at the depth of this fighter
			if x + HALF < hx - FOOT:
				w.done[i] = true
				if not w.hit[i] and s.t < PLAY:
					_clean(i)
			elif absf(x - hx) < HALF + FOOT and hz < top and s.t < PLAY and not w.hit[i]:
				w.hit[i] = true       # still hopping from the last burn: this one scores nothing, and burns nothing
				if s.ouch[i] == 0:
					_burn(i)

func _clean(i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var off: int = s.off[i]
	var beat := off <= 5
	var lit: int = s.lit[i]
	var n := 100 + (100 if beat else 0) + 20 * lit
	s.score[i] += n
	if lit < FLAGS:
		s.lit[i] = lit + 1
		s.lit_at[i] = s.t
		play("ding")
		if lit + 1 == FLAGS:
			s.score[i] += 500
			s.full_at[i] = s.t
			play("full")
	if beat:
		play("clap")
	var hz: float = h.z
	s.pops.append({"x": h.x, "y": h.y - 205.0 - hz, "t": 0, "n": n, "beat": beat})
	s.off[i] = 99

func _burn(i: int) -> void:
	var h: Dictionary = s.heroes[i]
	s.ouch[i] = OUCH
	s.burnt[i] = s.t
	s.score[i] = maxi(s.score[i] - 100, 0)
	var lit: int = s.lit[i]
	if lit > 0:
		s.lost_at[i] = s.t
		s.lost_n[i] = lit
		s.lit[i] = 0
	h.buf = 0
	h.buf_t = 0
	h.air = -1
	play("sizzle")
	play("ouch")
	s.pops.append({"x": h.x, "y": h.y - 215.0, "t": 0, "n": -100, "beat": false})

## The little hop of panic: 4 ticks frozen with the shoe on fire, a high hop leaning back, a low hop on quick feet.
## A jump pressed during the last hop is kept, so the next row can be met on time.
func _panic(h: Dictionary, i: int, input: int) -> void:
	var k: int = OUCH - s.ouch[i]
	s.ouch[i] -= 1
	h.blink = 0
	var pressed: int = input & ~int(h.last)
	h.last = input
	h.buf_t = maxi(h.buf_t - 1, 0)
	if pressed & Kit.JUMP:
		h.buf = Kit.JUMP
		h.buf_t = 11      # long enough for the whole of the last hop
	if k < 4:
		h.st = "hurt"
		h.t = 0
	elif k < 18:
		h.st = "hurt"
		h.t = mini(k - 4, 14)
		h.z = 32.0 * sin(PI * (k - 4) / 14.0)
	else:
		h.st = "walk"
		h.t = k * 3
		h.z = 13.0 * sin(PI * minf((k - 18) / 10.0, 1.0))
	if s.ouch[i] == 0:
		h.st = "idle"
		h.t = 0
		h.z = 0.0

func _rockets() -> void:
	for r in s.rockets:
		r.t += 1
		if r.t == 30:
			play("boom")
	s.rockets = s.rockets.filter(func(r): return r.t < 84)
	var full := false
	for i in s.players:
		full = full or s.lit[i] == FLAGS
	var every := 5 if full else 7
	var salvo: bool = s.t == END_MUSIC - 30 or s.t == END_MUSIC - 27 or s.t == END_MUSIC - 24     # bursts on the final chord
	if salvo or s.t >= END_MUSIC and s.t < PLAY + ENDING - 60 and (s.t - END_MUSIC) % every == 0:
		var c := rand_int(0, SKY_FIRE.size() - 1)
		var who := rand_int(0, s.players - 1)
		if s.lit[who] == FLAGS and rand_int(0, 1) == 0:
			c = 10 + who      # the colour of whoever lit the whole string
		s.rockets.append({"x": rand_float(80, 860), "top": rand_float(60, 200), "t": 0, "c": c, "size": rand_float(1.4, 2.2)})
		play("rocket")

# ---------------------------------------------------------------- the simple player

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	if s.ouch[p] > 0 or s.t >= PLAY:
		return 0
	var st: String = h.st
	if st != "idle" and st != "walk":
		return 0
	var hx: float = h.x
	var hy: float = h.y
	var now: int = s.t
	for k in range(s.first, s.next):
		var w: Dictionary = s.plan[k]
		if w.done[p]:
			continue
		var v: float = w.v
		var id: int = w.id
		var cross := (_xy(w, now, hy) - hx) / v + now    # the tick the fire is under this fighter
		var err := int(round((Kit.noise(id * 13 + p * 71 + 5) - 0.5) * 6.0))
		if Kit.noise(id * 29 + p * 5 + 469) < 0.09:      # about one row in eleven
			err = -12 if Kit.noise(id * 7 + p) < 0.5 else 13   # far too late, or far too early
		var leave := int(round(cross)) - LIFT - err
		if now + 1 == leave:     # the jump leaves on the next tick
			return Kit.JUMP
		if now + 1 < leave:
			break
	var home: float = HOMES[p] if s.players > 1 else HOME_ALONE
	if absf(hx - home) > 6.0:
		return Kit.LEFT if hx > home else Kit.RIGHT
	return 0

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var t: int = s.t
	c.draw_rect(Rect2(0, 0, 960, 540), Color(0.16, 0.05, 0.26, 0.30))     # dusk: the fires and the lit flags glow
	c.draw_rect(Rect2(0, 352, 960, 188), Color(0.12, 0.03, 0.16, 0.18))
	for r in s.rockets:
		_rocket(c, r)
	for row in s.players:
		_flags(c, row)
	for i in 3:
		_couple(c, COUPLE_X[i], 344.0, i)
	for k in range(s.first, s.next):
		_trail(c, s.plan[k])
	_bonfire(c)
	for i in s.players:
		_cue(c, i)
	var order := []
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		order.append([float(h.y) + 0.5, -1 - i])
	for k in range(s.first, s.next):
		if _x(s.plan[k], t) <= X_OUT + 20.0:
			for d in DEPTHS.size():
				order.append([DEPTHS[d], k * 8 + d])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for one in order:
		var key: int = one[1]
		if key < 0:
			_hero(c, -1 - key)
		else:
			_little(c, s.plan[key / 8], key % 8)
	for k in range(s.first, s.next):
		_glow_row(c, s.plan[k])
	_big_glow(c)
	for i in s.players:
		_smoke(c, i)
	for p in s.pops:
		var pt: int = p.t
		var up := Kit.ease_out(Kit.span(pt, 0, 16))
		var fade := 1.0 - Kit.span(pt, 36, 50)
		var n: int = p.n
		var beat: bool = p.beat
		var px: float = p.x
		var py: float = p.y
		var col := Color("ff6b5a") if n < 0 else (GOLD if beat else Color("fff1d6"))
		if beat and pt < 18:
			c.draw_arc(Vector2(px, py - 8), 14.0 + 40.0 * Kit.ease_out(pt / 18.0), 0, TAU, 24, Color(GOLD, 0.8 * (1.0 - pt / 18.0)), 4)
		Kit.text(c, ("+%d" % n) if n > 0 else str(n), Vector2(px, py - 34.0 * up), 30 if beat else 24, Color(col, fade))
	if t >= PLAY:
		var u := Kit.overshoot(Kit.span(t, PLAY, PLAY + 16))
		c.draw_set_transform(Vector2(480, 226), 0.04 * sin(t * 0.2), Vector2(u, u))
		Kit.text(c, "VIVA!", Vector2(0, 0), 84, GOLD)
		c.draw_set_transform(Vector2.ZERO)

## On the floor under each fighter: a ring of their colour that beats with the music, and a gold ring that closes in
## on the feet during the beat before the jump is due, and flashes when it is.
func _cue(c: CanvasItem, i: int) -> void:
	var t: int = s.t
	if t >= PLAY:
		return
	var h: Dictionary = s.heroes[i]
	var hx: float = h.x
	var hy: float = h.y
	var bi := _beat(t)
	var b: int = bi[3]
	var beat := 0.0 if bi[0] < 0 else 1.0 - Kit.ease_out(float(bi[2]) / b)
	c.draw_set_transform(Vector2(hx, hy), 0.0, Vector2(1, 0.28))
	c.draw_arc(Vector2.ZERO, 46.0 + 6.0 * beat, 0, TAU, 28, Color(Hero.CLOTH[i], 0.35 + 0.4 * beat), 5.0 + 3.0 * beat)
	for k in range(s.first, s.next):
		var w: Dictionary = s.plan[k]
		if w.done[i]:
			continue
		var v: float = w.v
		var leave := (_xy(w, t, hy) - hx) / v - LIFT       # ticks until the jump should leave
		if leave <= b and leave > -12.0:
			if leave > 0.0:
				var u := 1.0 - leave / b
				c.draw_arc(Vector2.ZERO, 46.0 + leave * 3.2, 0, TAU, 32, Color(GOLD, 0.25 + 0.65 * u), 6.0)
			else:
				var u := -leave / 12.0
				c.draw_arc(Vector2.ZERO, 46.0 + 40.0 * Kit.ease_out(u), 0, TAU, 32, Color(1, 0.95, 0.6, 1.0 - u), 10.0 * (1.0 - u) + 2.0)
		break
	c.draw_set_transform(Vector2.ZERO)

## A soft round light: a fan of triangles from a warm middle to nothing at the rim.
func _light(c: CanvasItem, at: Vector2, rx: float, ry: float, col: Color) -> void:
	var clear := Color(col, 0.0)
	var n := 10
	var last := at + Vector2(rx, 0)
	for i in n:
		var a := TAU * (i + 1) / n
		var p := at + Vector2(cos(a) * rx, sin(a) * ry)
		c.draw_polygon(PackedVector2Array([at, last, p]), PackedColorArray([col, clear, clear]))
		last = p

## One flame on the floor point `at`: w wide at its base, h tall at its highest tongue. lean < 0 bends the tips left.
func _flame(c: CanvasItem, at: Vector2, w: float, h: float, lean: float, seed_n: int, t: int, outline := 2.5, hot := false) -> void:
	var layers := [[1.0, 1.0, FIRE_OUT], [0.74, 0.8, FIRE_MID], [0.48, 0.56, FIRE_IN], [0.24, 0.3, FIRE_HEART]]
	if hot:      # the last row burns white at the heart
		layers = [[1.0, 1.0, Color("ff5a2a")], [0.78, 0.84, Color("ffb43a")], [0.56, 0.66, Color("fff07a")], [0.34, 0.42, Color("ffffff")]]
	for li in layers.size():
		var sw: float = layers[li][0]
		var sh: float = layers[li][1]
		if w * sw < 3.0 or h * sh < 3.0:
			return
		var pts := PackedVector2Array()
		for i in FLAME.size():
			var f: Vector2 = FLAME[i]
			var up := -f.y
			var q := Vector2(f.x * w * sw, f.y * h * sh)
			if f.y < -0.3:
				q.x += sin(t * 0.37 + i * 1.9 + seed_n) * w * sw * 0.05 * up
			if f.y < -0.5:
				q.y *= 0.93 + 0.07 * sin(t * 0.53 + i * 2.3 + seed_n * 0.7)
			q.x += lean * w * up * up
			pts.append(at + q)
		if li == 0 and outline > 0.0:
			Kit.shape(c, pts, layers[li][2], outline)
		else:
			c.draw_colored_polygon(pts, layers[li][2])

## Sparks that rise off a fire and fall behind it: drawn from numbers, they live nowhere.
func _sparks(c: CanvasItem, at: Vector2, w: float, h: float, drift: float, many: int, seed_n: int, t: int) -> void:
	for i in many:
		var life := 22 + int(Kit.noise(seed_n + i * 3) * 14.0)
		var age := (t + i * 7 + seed_n * 3) % life
		var u := float(age) / life
		var p := at + Vector2((Kit.noise(seed_n + i * 11) - 0.5) * w + drift * age + sin(age * 0.3 + i) * 4.0, -h * 0.75 - age * 2.1)
		var col := FIRE_IN.lerp(FIRE_OUT, u)
		c.draw_line(p, p + Vector2(drift * 1.5 + 1.0, 3.0), Color(col, 1.0 - u), 2.5)

func _little(c: CanvasItem, w: Dictionary, d: int) -> void:
	var t: int = s.t
	var y: float = DEPTHS[d]
	var x := _xy(w, t, y)
	var id: int = w.id
	var born := Kit.ease_out(Kit.span(X_OUT + 20.0 - _x(w, t), 0, 26))   # it grows as it comes out of the base
	if born <= 0.0:
		return
	var top := _h(w, t) * born
	var at := Vector2(x, y)
	# the bed of coals and the bundle of sticks, rolling left
	c.draw_set_transform(at, 0.0, Vector2(1, 0.32))
	c.draw_circle(Vector2.ZERO, 22.0 * born, Color(0.98, 0.42, 0.1, 0.35))
	c.draw_set_transform(Vector2.ZERO)
	var a := -(X_OUT - x) / 14.0 + d * 0.9
	var hub := at + Vector2(0, -8)
	for k in 3:      # the bundle of sticks rolls under its flame, the glowing ends poke out on both sides
		var dir := Vector2(cos(a + k * 1.05), sin(a + k * 0.9 + 0.3) * 0.45) * 27.0 * born
		c.draw_line(hub - dir, hub + dir, INK, 10.0)
		c.draw_line(hub - dir, hub + dir, WOOD, 6.0)
		c.draw_circle(hub + dir, 3.2, Color("ffb347"))
		c.draw_circle(hub - dir, 2.6, Color("ff7a2a"))
	var big: bool = w.big
	_flame(c, at + Vector2(0, -2), HALF * 2.0, top, -0.16, id * 5 + d, t, 3.0 if big else 2.5, big)

func _trail(c: CanvasItem, w: Dictionary) -> void:
	var t: int = s.t
	var x := _x(w, t)
	if x > X_OUT + 10.0:
		return
	var v: float = w.v
	var warm := Color(1.0, 0.45, 0.12, 0.42)
	var clear := Color(1.0, 0.45, 0.12, 0.0)
	var behind := minf(X_OUT - x, 150.0)
	var sb := SLANT * (356.0 - 426.0)
	var sf := SLANT * (492.0 - 426.0)
	if behind > 2.0:
		c.draw_polygon(PackedVector2Array([Vector2(x + sb, 356), Vector2(x + sb + behind, 356), Vector2(x + sf + behind, 492), Vector2(x + sf, 492)]),
			PackedColorArray([warm, clear, clear, warm]))
	c.draw_polygon(PackedVector2Array([Vector2(x + sb - 90, 356), Vector2(x + sb, 356), Vector2(x + sf, 492), Vector2(x + sf - 90, 492)]),
		PackedColorArray([Color(1, 0.7, 0.3, 0.0), Color(1, 0.7, 0.3, 0.22), Color(1, 0.7, 0.3, 0.22), Color(1, 0.7, 0.3, 0.0)]))
	c.draw_line(Vector2(x + sb + 4, 358), Vector2(x + sf + 4, 490), Color(1, 0.55, 0.15, 0.55), 7)     # the line of coals it rolls on
	c.draw_line(Vector2(x + sb + 4, 358), Vector2(x + sf + 4, 490), Color(1, 0.85, 0.4, 0.6), 2.5)
	var id: int = w.id
	for i in 7:     # embers left on the stones and thin smoke behind
		var ey := 362.0 + Kit.noise(id * 17 + i * 5) * 122.0
		var e := Vector2(x + SLANT * (ey - 426.0) + 18.0 + Kit.noise(id * 31 + i) * behind, ey)
		var glow := 1.0 - (e.x - x - SLANT * (ey - 426.0)) / 160.0
		c.draw_circle(e, 2.5, Color(1, 0.6, 0.2, 0.8 * glow))
		var age := (t + i * 9) % 46
		var sm := Vector2(e.x + age * 0.6, DEPTHS[i % 5] - 30.0 - age * 1.6)
		c.draw_circle(sm, 6.0 + age * 0.3, Color(0.25, 0.2, 0.3, 0.22 * (1.0 - age / 46.0) * glow))
	var big: bool = w.big
	_sparks(c, Vector2(x, 420), HALF * 2.0 + (60.0 if big else 0.0), _h(w, t) + 40.0, v * 0.7, 22 if big else 9, id * 7, t)

func _glow_row(c: CanvasItem, w: Dictionary) -> void:
	var x := _x(w, s.t)
	if x > X_OUT + 10.0:
		return
	var k := _h(w, s.t) / 50.0
	_light(c, Vector2(x, 404), 150.0 + 40.0 * k, 128.0, Color(1.0, 0.55, 0.16, 0.16 + 0.1 * k))

## How much the big bonfire swells now: it fills during the beat before a row comes out, and sinks after.
func _swell() -> float:
	var most := 0.0
	for k in range(s.first, mini(s.next + 1, s.plan.size())):
		var w: Dictionary = s.plan[k]
		var v: float = w.v
		var ahead := (_x(w, s.t) - X_OUT) / v       # ticks before it comes out (negative: after)
		var b := GAP / (2.0 * v)
		if ahead <= b and ahead > -24.0:
			var fill := Kit.ease_in(1.0 - ahead / b) if ahead > 0.0 else 1.0 + ahead / 24.0
			most = maxf(most, fill * (1.8 if w.big else 1.0))
	return most

func _bonfire(c: CanvasItem) -> void:
	var t: int = s.t
	var swell := _swell()
	var end := Kit.ease_out(Kit.span(t, END_MUSIC, END_MUSIC + 30))
	var big := _pulse(t) * 100.0 + swell * 44.0 + end * 50.0
	Kit.shadow(c, BIG + Vector2(0, 4), 150)
	c.draw_set_transform(BIG, 0.0, Vector2(1, 0.3))
	c.draw_circle(Vector2.ZERO, 80, Color(1, 0.5, 0.12, 0.35))
	c.draw_set_transform(Vector2.ZERO)
	Kit.shape(c, PackedVector2Array([BIG + Vector2(-48, -4), BIG + Vector2(-22, -92), BIG + Vector2(22, -92), BIG + Vector2(48, -4)]), Color("2a1410"), 0.0)
	_flame(c, BIG + Vector2(0, -6), 70.0, big * 0.6 + 60.0, 0.06 * sin(t * 0.05), 3, t, 0.0)    # the fire inside the tower
	for j in 5:      # logs, crossed in square layers
		var y: float = BIG.y - 10.0 - j * 17.0
		var half := 46.0 - j * 6.5
		if j % 2 == 0:
			Kit.limb(c, Vector2(BIG.x - half, y), Vector2(BIG.x + half, y + 2), 7.5, 7.5, WOOD)
			for side in [-1.0, 1.0]:
				var end_at := Vector2(BIG.x + side * half, y + (1.0 if side > 0.0 else 0.0))
				c.draw_circle(end_at, 6.0, WOOD_END)
				c.draw_arc(end_at, 3.0, 0, TAU, 10, WOOD, 1.5)
		else:
			for side in [-1.0, 1.0]:
				var end_at := Vector2(BIG.x + side * (half - 4.0), y)
				Kit.disc(c, end_at, 8.0, WOOD_END, 2.5)
				c.draw_arc(end_at, 4.0, 0, TAU, 10, WOOD, 1.5)
				c.draw_circle(end_at, 1.5, WOOD)
			c.draw_circle(Vector2(BIG.x, y), 10.0, Color(1, 0.6, 0.15, 0.6 + 0.3 * _pulse(t)))
	_flame(c, BIG + Vector2(0, -84), 84.0, big * 1.05, 0.05 * sin(t * 0.07 + 1.0), 9, t, 3.0)
	_sparks(c, BIG + Vector2(0, -60), 70.0, big + 40.0, -0.3, 14 + int(swell * 8.0), 77, t)

func _big_glow(c: CanvasItem) -> void:
	var k := _pulse(s.t) + _swell() * 0.5 + Kit.span(s.t, END_MUSIC, END_MUSIC + 30) * 0.5
	_light(c, BIG + Vector2(0, -110), 260.0, 210.0, Color(1.0, 0.5, 0.15, 0.16 * k))

func _hero(c: CanvasItem, i: int) -> void:
	var h: Dictionary = s.heroes[i]
	var t: int = s.t
	Hero.draw(c, h, t)
	var since: int = t - s.burnt[i]
	var hx: float = h.x
	var hy: float = h.y
	var hz: float = h.z
	var dir: float = h.dir
	var shoe := Vector2(hx + dir * 26.0, hy - hz - 9.0)
	if since >= 0 and since < 150:
		c.draw_circle(shoe, 7.0, Color(0.1, 0.06, 0.06, 0.85 * (1.0 - Kit.span(since, 110, 150))))   # a black, burnt toe
	if since >= 0 and since < 18:
		Kit.burst(c, shoe, since, 34.0, FIRE_IN, since)
		_flame(c, shoe + Vector2(0, 2), 18.0, 26.0 * (1.0 - since / 18.0), 0.1, 4, t, 2.0)
	if s.ouch[i] > 0:     # drops of fright fly off the head
		var k: int = OUCH - s.ouch[i]
		for j in 2:
			var side := -1.0 if j == 0 else 1.0
			var u := Kit.span(k, 3 + j * 6, 20 + j * 6)
			if u > 0.0 and u < 1.0:
				var p := Vector2(hx + side * (20.0 + 26.0 * u), hy - hz - 186.0 - 26.0 * Kit.swell(u) + 30.0 * u * u)
				c.draw_circle(p, 6.0, INK)
				c.draw_circle(p, 4.0, Color("bff4ff"))

func _smoke(c: CanvasItem, i: int) -> void:
	var t: int = s.t
	var down: int = t - s.land[i]
	if down >= 0 and down < 16:      # dust kicked up by the landing, both sides of the feet
		var hd: Dictionary = s.heroes[i]
		var u := down / 16.0
		for j in 4:
			var side := -1.0 if j % 2 == 0 else 1.0
			var p := Vector2(float(hd.x) + side * (18.0 + 26.0 * Kit.ease_out(u) * (1.0 + j / 2)), float(hd.y) - 4.0 - 10.0 * u * (1 + j / 2))
			c.draw_circle(p, 5.0 + 6.0 * u, Color(0.78, 0.66, 0.62, 0.55 * (1.0 - u)))
	var since: int = t - s.burnt[i]
	if since < 0 or since > 150:
		return
	var h: Dictionary = s.heroes[i]
	var hx: float = h.x
	var hy: float = h.y
	var hz: float = h.z
	var dir: float = h.dir
	var shoe := Vector2(hx + dir * 26.0, hy - hz - 12.0)
	for j in 14:      # puffs born one after the other at the shoe, each rising and spreading on its own
		var age := since - j * 6
		if age < 0 or age >= 54:
			continue
		var u := age / 54.0
		var p := shoe + Vector2(-dir * age * 0.35 + sin(age * 0.16 + j) * 6.0, -age * 1.4)
		var r := 4.0 + age * 0.26
		c.draw_circle(p, r + 2.0, Color(0.12, 0.08, 0.14, 0.5 * (1.0 - u)))
		c.draw_circle(p, r, Color(0.66, 0.62, 0.66, 0.8 * (1.0 - u)))
		c.draw_circle(p + Vector2(-r * 0.3, -r * 0.3), r * 0.45, Color(0.85, 0.82, 0.85, 0.6 * (1.0 - u)))

# ---------------------------------------------------------------- the flags, the dancers, the rockets

func _cord(row: int, u: float) -> Vector2:
	var a := Vector2(-20, 74 + 64 * row)
	var b := Vector2(980, 60 + 64 * row)
	return a.lerp(b, u) + Vector2(0, 52.0 * 4.0 * u * (1.0 - u))

func _flags(c: CanvasItem, row: int) -> void:
	var t: int = s.t
	var line := PackedVector2Array()
	for i in 25:
		line.append(_cord(row, i / 24.0))
	c.draw_polyline(line, INK, 4.5)
	c.draw_polyline(line, Hero.CLOTH[row].darkened(0.1), 2.0)
	var lit: int = s.lit[row]
	var lost: int = t - s.lost_at[row]
	var lost_n: int = s.lost_n[row]
	var full: int = t - s.full_at[row]
	for i in FLAGS:
		var u := (i + 0.75) / (FLAGS + 0.5)
		var top := _cord(row, u)
		var on := i < lit
		var fading := 0.0
		if not on and i < lost_n and lost < 60:     # the string goes dark from the last flag back to the first
			var goes := (lost_n - 1 - i) * 3
			if lost < goes:
				on = true
			elif lost < goes + 12:
				fading = 1.0 - (lost - goes) / 12.0
		var sway := 0.12 * sin(t * 0.06 + i * 0.9 + row) + 0.05 * sin(t * 0.17 + i * 2.1)
		var size := 1.0
		if on and i == lit - 1:
			size = 0.4 + 0.6 * Kit.overshoot(Kit.span(t - s.lit_at[row], 0, 14))
		var paper: Color = PAPER[(i + row * 3) % PAPER.size()]
		if on:
			var shine := 1.0
			if lit == FLAGS and full < 90:
				shine = 1.0 + 0.6 * Kit.swell(Kit.span(full - i * 3, 0, 20))
			c.draw_circle(top + Vector2(0, 22), 26.0 * shine, Color(1, 0.86, 0.45, 0.22 * shine))
			paper = paper.lightened(0.18 * shine)
		else:
			paper = paper.darkened(0.66).lerp(paper.lightened(0.18), fading)
		c.draw_set_transform(top, sway, Vector2(size, size))
		Kit.shape(c, PackedVector2Array([Vector2(-15, 0), Vector2(15, 0), Vector2(15, 38), Vector2(0, 28), Vector2(-15, 38)]), paper, 2.0)
		c.draw_line(Vector2(-15, 2), Vector2(15, 2), paper.darkened(0.25), 3)
		if on:
			c.draw_line(Vector2(-10, 9), Vector2(-10, 30), Color(1, 1, 1, 0.45), 3)
		c.draw_set_transform(Vector2.ZERO)
		if on and i == lit - 1 and t - s.lit_at[row] < 18:
			Kit.burst(c, top + Vector2(0, 18), t - s.lit_at[row], 34.0, GOLD, i + row * 20)
	var tag := _cord(row, 0.015)       # whose string: a rosette of the colour of the fighter
	Kit.disc(c, tag + Vector2(14, 6), 9.0, Hero.CLOTH[row], 2.5)
	Kit.disc(c, tag + Vector2(14, 6), 4.0, Hero.TRIM[row], 0.0)

## A couple of the quadrilha: he in a checked shirt, patched trousers and a straw hat, she in a flowered dress with braids.
func _couple(c: CanvasItem, x: float, y: float, i: int) -> void:
	var t: int = s.t
	var bi := _beat(t)
	var n: int = bi[1] + bi[0] * 40
	var ph := float(bi[2]) / float(bi[3])
	if bi[0] < 0 or t >= END_MUSIC:
		ph = 0.0
		n = 0
	var step := sin(PI * ph)
	var bob := -absf(step) * 5.0
	var sx := sin(PI * (n + ph) + i) * 8.0
	var party := Kit.span(t, END_MUSIC, END_MUSIC + 10)
	var hop := 0.0
	if t >= END_MUSIC:
		hop = 26.0 * absf(sin((t - END_MUSIC) * 0.16 + i))
	var spin := 0.0
	var m := (n + i * 3) % 8
	if m >= 6 and party == 0.0:
		spin = Kit.ease_io(((m - 6) + ph) / 2.0)
	Kit.shadow(c, Vector2(x + sx, y), 70, hop)
	var dim := 0.18
	var skin_a: Color = SKIN[i].darkened(dim)
	var skin_b: Color = SKIN[(i + 1) % 3].darkened(dim)
	c.draw_set_transform(Vector2(x + sx, y - hop), 0.0, Vector2(0.56, 0.56))
	var lift := maxf(step, 0.0) * 10.0
	var hands := Vector2(0, -112 + bob).lerp(Vector2(0, -176), Kit.swell(spin)).lerp(Vector2(0, -190), party)
	# he
	var hip := Vector2(-28, -78 + bob)
	var chest := Vector2(-26, -122 + bob)
	var head := Vector2(-23, -152 + bob)
	var trousers := Color("34436e").darkened(dim)
	Kit.limb(c, hip + Vector2(-4, 0), Vector2(-40, -4 - (lift if n % 2 == 0 else 0.0)), 9, 7, trousers, 3)
	Kit.limb(c, hip + Vector2(5, 0), Vector2(-14, -4 - (lift if n % 2 == 1 else 0.0)), 9, 7, trousers, 3)
	c.draw_rect(Rect2(-24, -46 + bob * 0.5, 10, 10), Color("d8a040").darkened(dim))       # the patch on the knee
	var shirt: Color = SHIRT[i].darkened(dim)
	Kit.limb(c, hip, chest, 13, 16, shirt, 3)
	for k in 3:      # checks
		c.draw_line(Vector2(-40, -88 - k * 11 + bob), Vector2(-12, -88 - k * 11 + bob), shirt.darkened(0.35), 2.5)
		c.draw_line(Vector2(-36 + k * 10, -132 + bob), Vector2(-36 + k * 10, -72 + bob), shirt.lightened(0.3), 2.0)
	Kit.shape(c, PackedVector2Array([chest + Vector2(-10, -6), chest + Vector2(12, -6), chest + Vector2(2, 10)]), Color("e8383f").darkened(dim), 2.0)
	var party_arm := Vector2(-52, -196 + bob)
	var hand_back := Vector2(-44, -84 + bob).lerp(party_arm, party)
	Kit.limb(c, chest + Vector2(-8, 0), hand_back, 6, 5, skin_a, 3)
	Kit.limb(c, chest + Vector2(6, 0), hands, 6, 5, skin_a, 3)
	Kit.disc(c, head, 14, skin_a, 3)
	c.draw_line(head + Vector2(2, 6), head + Vector2(12, 6), INK, 3.5)       # a painted moustache
	c.draw_circle(head + Vector2(6, -2), 1.8, INK)
	var hat := head + Vector2(0, -8) + Vector2(-8, -60) * party + Vector2(0, -30) * Kit.swell(party)
	_hat(c, hat, party * 2.0 * (1.0 if i % 2 == 0 else -1.0))
	# she
	var wx := 28.0
	var sk := cos(TAU * spin)
	var w_hip := Vector2(wx, -84 + bob)
	var w_chest := Vector2(wx, -120 + bob)
	var w_head := Vector2(wx - 2, -148 + bob)
	Kit.limb(c, Vector2(wx - 7, -40), Vector2(wx - 12, -4 - (lift if n % 2 == 1 else 0.0)), 5, 5, skin_b, 3)
	Kit.limb(c, Vector2(wx + 7, -40), Vector2(wx + 12, -4 - (lift if n % 2 == 0 else 0.0)), 5, 5, skin_b, 3)
	var flare := 34.0 + 14.0 * Kit.swell(spin) + 4.0 * absf(step)
	var dress: Color = DRESS[i].darkened(dim)
	var hem := -30.0 + 6.0 * Kit.swell(spin)
	var wide := maxf(absf(sk), 0.12) * (1.0 if sk >= 0.0 else -1.0)
	var skirt := PackedVector2Array([w_hip + Vector2(-12 * wide, 0), w_hip + Vector2(12 * wide, 0), Vector2(wx + flare * wide, hem), Vector2(wx, hem + 5), Vector2(wx - flare * wide, hem)])
	if wide < 0.0:
		skirt.reverse()
	Kit.shape(c, skirt, dress, 3)
	for k in 5:      # the ruffle
		var u := (k + 0.5) / 5.0
		c.draw_circle(Vector2(wx + lerpf(-flare, flare, u) * wide, hem + 2.0), 5.0, Color("fff1d6").darkened(dim))
	for k in 7:      # little flowers of the chita cloth
		var u := Kit.noise(i * 40 + k)
		var v := Kit.noise(i * 40 + k + 9)
		c.draw_circle(Vector2(wx + (u - 0.5) * flare * 1.4 * wide * v, -76 + bob + v * 38.0), 2.8, DOTS[i].darkened(dim))
	Kit.limb(c, w_hip, w_chest, 11, 13, dress, 3)
	Kit.limb(c, w_chest + Vector2(-6, 0), hands, 5, 5, skin_b, 3)
	var w_back := Vector2(wx + 18, -86 + bob).lerp(Vector2(wx + 44, -194 + bob), party)
	Kit.limb(c, w_chest + Vector2(6, 0), w_back, 5, 5, skin_b, 3)
	Kit.disc(c, hands, 6, skin_a, 2)
	var hair := Color("3a2214")
	for side in [-1.0, 1.0]:     # braids with ribbons
		var braid := PackedVector2Array([w_head + Vector2(side * 11, -2), w_head + Vector2(side * 15, 12), w_head + Vector2(side * 13 + sx * 0.3, 26)])
		c.draw_polyline(braid, INK, 9)
		c.draw_polyline(braid, hair, 5)
		c.draw_circle(braid[2], 4.0, Color("e8383f").darkened(dim))
	Kit.disc(c, w_head, 13, skin_b, 3)
	c.draw_arc(w_head + Vector2(0, -3), 13.0, PI, TAU, 10, hair, 7)
	c.draw_circle(w_head + Vector2(-5, 0), 1.8, INK)
	c.draw_circle(w_head + Vector2(-8, 6), 3.0, Color(0.95, 0.4, 0.4, 0.5))
	for k in 3:
		c.draw_circle(w_head + Vector2(-2 + k * 3, 5 - (k % 2) * 2), 1.0, INK)    # painted freckles
	c.draw_set_transform(Vector2.ZERO)

func _hat(c: CanvasItem, at: Vector2, turn: float) -> void:
	var straw := Color("e6c46a").darkened(0.12)
	var brim := PackedVector2Array()
	for k in 12:
		var a := TAU * k / 12.0 + turn
		brim.append(at + Vector2(cos(a) * 24.0, sin(a) * 6.0))
	Kit.shape(c, brim, straw, 2.5)
	Kit.shape(c, PackedVector2Array([at + Vector2(-13, -1), at + Vector2(-10, -20), at + Vector2(10, -20), at + Vector2(13, -1)]), straw.lightened(0.1), 2.5)
	c.draw_line(at + Vector2(-12, -5), at + Vector2(12, -5), Color("c8322a"), 4)

func _rocket(c: CanvasItem, r: Dictionary) -> void:
	var t: int = r.t
	var x: float = r.x
	var top: float = r.top
	var ci: int = r.c
	var col: Color = Hero.CLOTH[ci - 10].lightened(0.25) if ci >= 10 else SKY_FIRE[ci]
	if t < 30:
		var u := Kit.ease_out(t / 30.0)
		var p := Vector2(x + 10.0 * u, lerpf(470.0, top, u))
		c.draw_line(p, p + Vector2(-4, 26), Color(1, 0.8, 0.5, 0.6), 3)
		c.draw_circle(p, 3.0, Color(1, 0.95, 0.8))
		return
	var a: int = t - 30
	var size: float = r.size
	var u := Kit.ease_out(Kit.span(a, 0, 34))
	var fade := 1.0 - Kit.span(a, 24, 54)
	var at := Vector2(x + 10.0, top)
	if a < 4:
		c.draw_circle(at, (14.0 - a * 3.0) * size, Color(1, 1, 0.9, 0.9))
	c.draw_circle(at, 95.0 * size * u, Color(col, 0.06 * fade))
	c.draw_circle(at, 60.0 * size * u, Color(col, 0.08 * fade))
	for i in 16:
		var ang := TAU * (i + 0.4 * Kit.noise(i + ci * 7)) / 16.0
		var far := 70.0 * size * u * (0.8 + 0.3 * Kit.noise(i + int(x)))
		var p := at + Vector2(cos(ang), sin(ang)) * far + Vector2(0, a * a * 0.016)
		var q := at + Vector2(cos(ang), sin(ang)) * far * 0.62 + Vector2(0, a * a * 0.012)
		c.draw_line(q, p, Color(col, 0.95 * fade), 4)
		if (a / 3 + i) % 3 == 0:
			c.draw_circle(p, 3.5, Color(1, 1, 0.9, fade))

# ---------------------------------------------------------------- sounds

func _reed(hz: float, seconds: float, volume: float) -> PackedFloat32Array:
	return Synth.mix([Synth.tone(hz, hz, seconds, volume, "saw", 0.015), Synth.tone(hz * 1.007, hz * 1.007, seconds, volume * 0.7, "saw", 0.015),
		Synth.tone(hz * 0.5, hz * 0.5, seconds, volume * 0.35, "square", 0.015)])

func make_sounds() -> Dictionary:
	var out := {
		"zab": Synth.mix([Synth.tone(96, 46, 0.3, 0.7), Synth.hiss(0.05, 0.25, 0.6)]),
		"zab2": Synth.tone(112, 58, 0.16, 0.38),
		"tak": Synth.mix([Synth.hiss(0.035, 0.32, 0.1), Synth.tone(950, 620, 0.03, 0.16, "square")]),
		"tic": Synth.mix([Synth.tone(4200, 4200, 0.05, 0.08), Synth.tone(6150, 6150, 0.04, 0.04)]),
		"tin": Synth.mix([Synth.tone(4200, 4180, 0.35, 0.12), Synth.tone(6150, 6100, 0.25, 0.06), Synth.tone(2950, 2940, 0.3, 0.05)]),
		"c0": Synth.mix([_reed(392.0, 0.16, 0.06), _reed(493.9, 0.16, 0.05), _reed(587.3, 0.16, 0.05), _reed(698.5, 0.16, 0.04)]),
		"c1": Synth.mix([_reed(523.3, 0.16, 0.06), _reed(659.3, 0.16, 0.05), _reed(392.0, 0.16, 0.05)]),
		"c2": Synth.mix([_reed(587.3, 0.16, 0.06), _reed(740.0, 0.16, 0.05), _reed(440.0, 0.16, 0.05), _reed(523.3, 0.16, 0.04)]),
		"fin": Synth.mix([_reed(392.0, 1.4, 0.12), _reed(493.9, 1.4, 0.1), _reed(587.3, 1.4, 0.1), _reed(784.0, 1.4, 0.08), Synth.tone(98, 49, 0.8, 0.5)]),
		"fire": Synth.mix([Synth.hiss(0.5, 0.3, 0.8), Synth.tone(70, 150, 0.4, 0.25)]),
		"sizzle": Synth.mix([Synth.hiss(0.45, 0.4, 0.02), Synth.tone(160, 60, 0.15, 0.4)]),
		"ouch": Synth.after(Synth.tone(760, 1350, 0.12, 0.3, "square"), Synth.tone(1300, 980, 0.18, 0.25, "square"), 0.1),
		"ding": Synth.mix([Synth.tone(1568, 1568, 0.3, 0.18, "triangle"), Synth.tone(2349, 2349, 0.18, 0.08)]),
		"clap": Synth.after(Synth.hiss(0.06, 0.4, 0.15), Synth.hiss(0.08, 0.35, 0.2), 0.05),
		"full": Synth.after(Synth.after(Synth.tone(1047, 1047, 0.14, 0.2, "square"), Synth.tone(1319, 1319, 0.14, 0.2, "square"), 0.09),
			Synth.tone(1568, 1568, 0.5, 0.22, "square"), 0.18),
		"rocket": Synth.mix([Synth.tone(500, 2300, 0.45, 0.07), Synth.hiss(0.45, 0.08, 0.2)]),
		"boom": Synth.mix([Synth.hiss(0.7, 0.45, 0.85), Synth.tone(80, 38, 0.45, 0.45), Synth.after(Synth.hiss(0.05, 0.15, 0.0), Synth.hiss(0.05, 0.12, 0.0), 0.2)]),
		"viva": Synth.mix([Synth.hiss(1.4, 0.25, 0.45), Synth.after(Synth.tone(1700, 2600, 0.25, 0.14), Synth.tone(2600, 1500, 0.4, 0.12), 0.25)]),
	}
	var run := PackedFloat32Array()
	for k in 6:
		run = Synth.after(run, _reed(NOTES[k + 2], 0.12, 0.12), k * 0.055)
	out["run"] = run
	for k in NOTES.size():
		out["n%d" % k] = _reed(NOTES[k], 0.3, 0.13)
	return out
