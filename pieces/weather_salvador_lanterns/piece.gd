extends "res://kit/piece.gd"
## THE NIGHT OF THE LANTERNS (Salvador). The same market as at noon, but the sun has gone down behind the hill.
##
## Storyboard, in seconds of the film:
##   0.0  dusk: a violet veil over the street, deepest in the sky, a little pink low behind the hill. The street lamp on
##        the pole warms up: a dim glow, one small dip, then it holds. Under the little flags hangs a line of paper
##        lanterns of our own, pole to tree, and the same line on the turned painting. They are dark and already sway.
##   0.8  a long pole with a small flame rises from behind the first stall and touches the first lantern: the scratch of
##        a match, the paper fills with light from inside, trembles, then holds. Its orange or pink falls on the awning
##        under it and makes a pool on the stones.
##   0.8-7.6  the pole dips and walks to the next lantern, about every 0.6 s, from the left to the right; the jump over
##        the tree takes longer. From 2.5 s a window of the church on the hill lights up, then another, softly.
##        From 2.3 s small paper sky lanterns rise behind the hill, far away and slowly, three or four at a time.
##   7.6  the last lantern burns; the pole sinks back behind the counter.
##   8.2  a breath of wind comes from the left, with the rustle of paper. It runs along the line: each lantern swings a
##        moment after the one before it, each at its own pace (short strings swing faster); the pool of light under it
##        swings the other way, smoothly, and everything settles in about four seconds. Tassels follow late.
##  10.6  one lantern gutters and goes out with a soft puff; a thin smoke curls up from its top. About three seconds
##        later the pole comes back and lights it again.
##  13.0  (film) the light version: five lanterns, already lit, with their pools; no sky lanterns, no stars.
##  then  a breath every 7 to 10 s, from either side, never two at once; now and then one lantern goes out again.
## Everything sits in draw(), behind the fighters; draw_front() is empty so the fighters keep their own light.
const PAPER := [Color("ff8a2b"), Color("ff6fae"), Color("ffa03a"), Color("f2558f")]       # orange, pink, by turns
const SHINE := [Color(1.0, 0.62, 0.26), Color(1.0, 0.47, 0.66), Color(1.0, 0.70, 0.30), Color(1.0, 0.42, 0.58)]
const POLE := Vector2(88.0, 132.0)         # where our line is tied to the wooden pole
const TREE := Vector2(902.0, 150.0)        # and to the tree
const SAG := 54.0
const SPOTS := [160.0, 258.0, 356.0, 454.0, 552.0, 650.0, 748.0, 846.0, 1074.0, 1172.0, 1270.0, 1368.0]
const HUE := [1, 0, 3, 1, 2, 0, 3, 1, 2, 0, 3, 2]   # which paper each lantern has: tied by hand, not quite in turns
const FEW := [1, 3, 5, 7, 9]               # the five of the light version, orange and pink in turns
const FLOOR := 372.0                       # the stones just in front of the stalls, under the line
const COUNTER := 302.0                     # the pole of the lighter comes up from behind the counters
const LAMP := Vector2(137.0, 76.0)
#                  x centre, y centre, width, height of each church window
const WINDOWS := [[634.5, 71.0, 5.0, 10.0], [707.5, 71.0, 5.0, 10.0], [673.0, 97.0, 6.0, 10.0], [634.5, 107.0, 5.0, 12.0],
	[658.0, 107.0, 6.0, 14.0], [688.0, 107.0, 6.0, 14.0], [707.5, 107.0, 5.0, 12.0], [673.0, 78.0, 5.0, 5.0]]
const STARS := [[372.0, 14.0], [455.0, 33.0], [548.0, 9.0], [602.0, 27.0], [748.0, 12.0], [1170.0, 20.0], [1262.0, 8.0], [1338.0, 31.0], [1415.0, 15.0]]
const NEVER := 999999
const BIG := 1.25                          # size of a lantern; 1 is 22 px wide

func info() -> Dictionary:
	return {"kind": "weather", "title": "The night of the lanterns", "city": "salvador", "seconds": 20}

func start() -> void:
	s.lit = []
	for k in SPOTS.size():
		s.lit.append(NEVER)
	s.lit_n = 0
	s.next_light = 48
	s.wind = -3000
	s.wind_dir = 1
	s.wind_amp = 0.0
	s.winds = 0
	s.next_wind = -1
	s.out_k = -1
	s.out_t = -3000
	s.relit = -3000
	s.next_out = -1
	s.win = []
	for k in WINDOWS.size():
		s.win.append(NEVER)
	s.win_n = 0
	s.next_win = 150
	s.sky = [[rand_float(820.0, 900.0), -420, 0.13, rand_float(0.0, 6.0), 0]]   # x, birth tick, rise per tick, phase, colour
	s.next_sky = 140

func tick(_inputs: Array) -> void:
	var t: int = s.t
	var n := SPOTS.size()
	# the lighter, from the left to the right
	if s.lit_n < n and t == s.next_light:
		s.lit[s.lit_n] = t
		s.lit_n += 1
		if not light:              # the light version has them all lit from the start
			play("match")
		if s.lit_n < n:
			var gap: float = SPOTS[s.lit_n] - SPOTS[s.lit_n - 1]
			s.next_light = t + rand_int(30, 40) + (24 if gap > 150.0 else 0)
		else:
			s.next_wind = t + rand_int(30, 42)
	# a breath of wind along the line
	if t == s.next_wind:
		s.wind = t
		if s.winds == 0:
			s.wind_dir = 1
			s.wind_amp = 0.55
		else:
			s.wind_dir = rand_int(0, 1) * 2 - 1
			s.wind_amp = rand_float(0.30, 0.50)
		s.winds += 1
		s.next_wind = t + rand_int(430, 620)
		play("paper")
		if s.next_out < 0:
			s.next_out = t + rand_int(130, 170)
	# now and then one goes out and is lit again
	if t == s.next_out:
		if s.relit < 0:
			s.out_k = rand_int(4, n - 1)
		else:
			s.out_k = rand_int(0, n - 1)
		s.out_t = t
		s.relit = t + rand_int(165, 205)
		s.next_out = s.relit + rand_int(320, 560)
		play("puff")
	if t == s.relit:
		play("match")
	# the church on the hill: a few windows, one after another
	if s.win_n < 5 and t == s.next_win:
		var j := rand_int(0, WINDOWS.size() - 1 - s.win_n)
		for k in WINDOWS.size():
			if s.win[k] == NEVER:
				if j == 0:
					s.win[k] = t
					break
				j -= 1
		s.win_n += 1
		s.next_win = t + rand_int(80, 160)
	# sky lanterns behind the hill
	if t == s.next_sky:
		s.sky.append([rand_float(260.0, 1420.0), t, rand_float(0.12, 0.16), rand_float(0.0, 6.0), rand_int(0, 3)])
		s.next_sky = t + rand_int(190, 270)
	if not s.sky.is_empty() and t - int(s.sky[0][1]) > 820:
		s.sky.pop_front()

# ---------------------------------------------------------------- the line and its lanterns

func _cord_y(x: float) -> float:
	if x > 960.0:
		x = 1920.0 - x
	var u := (x - POLE.x) / (TREE.x - POLE.x)
	return lerpf(POLE.y, TREE.y, u) + 4.0 * SAG * u * (1.0 - u)

## How far lantern k swings at time t, in radians; more than 0 puts the body to the right.
func _swing(k: int, t: float) -> float:
	var x: float = SPOTS[k]
	var a := 0.045 * sin(t * 0.029 + k * 1.7) + 0.026 * sin(t * 0.051 + k * 2.9 + 1.0)
	var dir: int = s.wind_dir
	var along: float = x - SPOTS[0]
	if dir < 0:
		along = SPOTS[SPOTS.size() - 1] - x
	var age: float = t - s.wind - along * 0.075 - 3.0 * Kit.noise(k + 31)
	if age > 0.0 and age < 420.0:
		var amp: float = s.wind_amp
		var om := 0.084 + 0.022 * Kit.noise(k + 7)
		a += dir * amp * (sin(om * age) * exp(-age / 80.0) + 0.3 * Kit.swell(Kit.span(age, 0.0, 120.0)))
	var lit_age := t - _lit_tick(k)
	var again: bool = k == s.out_k and t >= s.relit
	if lit_age >= 0.0 and lit_age < 120.0 and (again or not light):          # touched by the pole: a small tremble
		a += 0.07 * exp(-lit_age / 13.0) * sin(lit_age * 0.55)
	return a

## The tick of the last lighting of lantern k.
func _lit_tick(k: int) -> float:
	if k == s.out_k and s.t >= s.relit:
		return float(s.relit)
	return float(s.lit[k])

## Light coming up after a lighting: a small tremble, then it holds.
func _rise(age: float) -> float:
	if age <= 0.0:
		return 0.0
	return Kit.ease_out(Kit.span(age, 0.0, 22.0)) * (1.0 - 0.32 * exp(-age / 16.0) * (0.5 + 0.5 * sin(age * 0.42 - 1.2)))

## How bright lantern k burns now, 0 to about 1.
func _glow(k: int) -> float:
	var t: float = s.t
	var g := 1.0 if light else _rise(t - float(s.lit[k]))
	if k == s.out_k and t >= s.out_t:
		if t < s.relit:
			var oa: float = t - s.out_t
			g *= (1.0 - Kit.ease_in(Kit.span(oa, 0.0, 18.0))) * (1.0 - 0.3 * Kit.swell(Kit.span(oa, 0.0, 18.0)) * (0.5 + 0.5 * sin(oa * 0.9)))
		else:
			g = _rise(t - float(s.relit))
	return g * (0.93 + 0.045 * sin(t * 0.13 + k * 2.1) + 0.025 * sin(t * 0.41 + k * 0.7))

func _pivot(k: int) -> Vector2:
	var x: float = SPOTS[k]
	return Vector2(x - view_x, _cord_y(x))

func _ellipse(c: CanvasItem, centre: Vector2, rx: float, ry: float, col: Color, parts := 14) -> void:
	var pts := PackedVector2Array()
	for i in parts:
		var a := TAU * i / parts
		pts.append(centre + Vector2(cos(a) * rx, sin(a) * ry))
	c.draw_colored_polygon(pts, col)

## The light a lantern lays: a pool on the stones that swings the other way, and its colour on the awning under it.
func _pool(c: CanvasItem, k: int, g: float) -> void:
	if g < 0.02:
		return
	var p := _pivot(k)
	if p.x < -120.0 or p.x > Kit.W + 120.0:
		return
	var sw := _swing(k, s.t)
	var col: Color = SHINE[HUE[k]]
	var px := p.x - sw * 100.0
	c.draw_set_transform(Vector2(px, FLOOR + 10.0), 0.0, Vector2(1.0, 0.3))
	if light:
		c.draw_circle(Vector2.ZERO, 62.0, Color(col, 0.2 * g))
		c.draw_circle(Vector2.ZERO, 32.0, Color(col.lightened(0.3), 0.28 * g))
	else:
		c.draw_circle(Vector2.ZERO, 80.0, Color(col, 0.12 * g))
		c.draw_circle(Vector2.ZERO, 56.0, Color(col, 0.17 * g))
		c.draw_circle(Vector2.ZERO, 34.0, Color(col.lightened(0.3), 0.24 * g))
		c.draw_circle(Vector2.ZERO, 16.0, Color(col.lightened(0.5), 0.22 * g))
		c.draw_set_transform(Vector2(p.x - sw * 40.0, p.y + 62.0), 0.0, Vector2(1.0, 0.55))   # the awning under it
		c.draw_circle(Vector2.ZERO, 72.0, Color(col, 0.10 * g))
		c.draw_circle(Vector2.ZERO, 44.0, Color(col, 0.12 * g))
	c.draw_set_transform(Vector2.ZERO)

## The soft round of light around a burning lantern.
func _halo(c: CanvasItem, k: int, g: float) -> void:
	if g < 0.02:
		return
	var p := _pivot(k)
	if p.x < -60.0 or p.x > Kit.W + 60.0:
		return
	var sw := _swing(k, s.t)
	var at := p + Vector2(sin(sw), cos(sw)) * 22.0 * BIG
	var col: Color = SHINE[HUE[k]]
	if not light:
		c.draw_circle(at, 56.0, Color(col, 0.08 * g))
		c.draw_circle(at, 37.0, Color(col, 0.12 * g))
	c.draw_circle(at, 24.0, Color(col.lightened(0.2), 0.2 * g))

## One paper lantern: a round paper body with ribs, a dark rim top and bottom, a tassel that comes late.
func _lantern(c: CanvasItem, k: int, g: float) -> void:
	var p := _pivot(k)
	if p.x < -50.0 or p.x > Kit.W + 50.0:
		return
	var t: float = s.t
	var sw := _swing(k, t)
	var late := _swing(k, t - 7.0)
	var paper: Color = PAPER[HUE[k]]
	var dark := paper.lerp(Color(0.24, 0.11, 0.30), 0.6)
	var body := dark.lerp(paper.lightened(0.1), clampf(g, 0.0, 1.0))
	var rib := dark.darkened(0.25).lerp(paper.darkened(0.3), clampf(g, 0.0, 1.0))
	var size := (0.92 + 0.16 * Kit.noise(k + 50)) * BIG
	c.draw_set_transform(p, -sw, Vector2(size, size))
	c.draw_line(Vector2(0, 0), Vector2(0, 8), Kit.INK, 2.0)
	# tassel: it hangs from the bottom and follows the swing a moment later
	var tip := Vector2((late - sw) * 26.0, 46.0)
	c.draw_line(Vector2(0, 34), tip, Kit.INK, 4.0)
	c.draw_line(Vector2(0, 34), tip, rib, 2.0)
	c.draw_circle(tip, 2.6, Kit.INK)
	c.draw_circle(tip, 1.5, body)
	_ellipse(c, Vector2(0, 21), 13.5, 14.5, Kit.INK)
	_ellipse(c, Vector2(0, 21), 11.0, 12.0, body)
	if g > 0.02:                                   # the flame inside shows through the paper
		_ellipse(c, Vector2(0, 23), 7.5, 8.0, Color(1.0, 0.82, 0.42, 0.55 * g), 10)
		_ellipse(c, Vector2(0, 25), 3.0, 3.6, Color(1.0, 0.97, 0.75, 0.85 * g), 8)
	else:
		_ellipse(c, Vector2(-4, 16), 3.5, 4.0, dark.lightened(0.18), 8)
	if not light or g < 0.02:
		for j in 3:                                    # the folds of the paper
			var dy := (j - 1) * 6.0
			var w := 11.0 * sqrt(1.0 - pow(dy / 12.5, 2.0))
			c.draw_polyline(PackedVector2Array([Vector2(-w, 21 + dy), Vector2(-w * 0.5, 22.4 + dy), Vector2(w * 0.5, 22.4 + dy), Vector2(w, 21 + dy)]), rib, 1.5)
	c.draw_rect(Rect2(-6.5, 6.0, 13.0, 5.0), Kit.INK)
	c.draw_rect(Rect2(-5.0, 7.0, 10.0, 3.0), Color("6b3a2a"))
	c.draw_rect(Rect2(-5.5, 31.0, 11.0, 4.5), Kit.INK)
	c.draw_rect(Rect2(-4.0, 32.0, 8.0, 2.5), Color("6b3a2a"))
	c.draw_set_transform(Vector2.ZERO)
	var age := t - _lit_tick(k)
	if age >= 0.0 and age < 12.0 and not light:     # the touch of the flame, small
		var spark := Kit.swell(age / 12.0)
		var under := p + Vector2(sin(sw), cos(sw)) * 36.0 * size
		c.draw_circle(under, 6.0 * spark, Color(1.0, 0.9, 0.55, 0.35 * spark))
		c.draw_circle(under, 2.5 * spark, Color(1.0, 1.0, 0.9, 0.9 * spark))

func _cord(c: CanvasItem, from_x: float, to_x: float) -> void:
	if to_x - view_x < -20.0 or from_x - view_x > Kit.W + 20.0:
		return
	var rope := PackedVector2Array()
	var parts := 10 if light else 20
	for i in parts + 1:
		var x := lerpf(from_x, to_x, float(i) / parts)
		rope.append(Vector2(x - view_x, _cord_y(x) + 1.5 * sin(s.t * 0.03 + x * 0.01)))
	c.draw_polyline(rope, Kit.INK, 3.5)
	c.draw_polyline(rope, Color("5a3f4a"), 1.5)

## Where the lighter's pole has its tip now, and if it is there at all.
func _pole_tip() -> Array:
	var t: float = s.t
	var n := SPOTS.size()
	var lift := 130.0
	if s.lit_n < n:
		var k: int = s.lit_n
		var to := _pivot(k) + Vector2(0, 38.0 * BIG)
		var tn: float = s.next_light
		var tp := tn - 50.0
		var from := to + Vector2(-50, lift)
		var dip := 0.0
		if k > 0:
			tp = float(s.lit[k - 1])
			from = _pivot(k - 1) + Vector2(0, 38.0 * BIG)
			dip = 34.0
		var u := Kit.span(t, tp + 6.0, tn)
		var x := lerpf(from.x, to.x, Kit.ease_io(Kit.span(u, 0.15, 0.85)))
		var y := lerpf(from.y, to.y, Kit.ease_io(u)) + dip * Kit.swell(u)
		return [true, Vector2(x, y)]
	var last: float = s.lit[n - 1]
	if t < last + 50.0:
		var down := Kit.ease_in(Kit.span(t, last + 6.0, last + 50.0))
		return [true, _pivot(n - 1) + Vector2(-20.0 * down, 38.0 * BIG + lift * down)]
	if s.out_k >= 0 and t > s.relit - 70 and t < s.relit + 50:
		var at := _pivot(s.out_k) + Vector2(0, 38.0 * BIG)
		var up := Kit.ease_out(Kit.span(t, s.relit - 70, s.relit)) * (1.0 - Kit.ease_in(Kit.span(t, s.relit + 6, s.relit + 50)))
		return [true, at + Vector2(-40.0 * (1.0 - up), lift * (1.0 - up))]
	return [false, Vector2.ZERO]

func _pole(c: CanvasItem) -> void:
	var pt := _pole_tip()
	if not pt[0]:
		return
	if light and (s.lit_n < SPOTS.size() or s.t < int(s.lit[SPOTS.size() - 1]) + 50 or not (s.out_k in FEW)):
		return      # the light version has its lanterns lit already; the pole comes only to light one of its five again
	var tip: Vector2 = pt[1]
	if tip.y > COUNTER - 4.0 or tip.x < -60.0 or tip.x > Kit.W + 60.0:
		return
	var base := Vector2(tip.x - 0.16 * (COUNTER - tip.y), COUNTER)
	c.draw_line(base, tip, Kit.INK, 4.5)
	c.draw_line(base, tip, Color("8a5a3a"), 2.0)
	var t: float = s.t
	var f := 0.8 + 0.2 * sin(t * 0.5)
	var lean := 1.5 * sin(t * 0.21)
	if not light:
		c.draw_circle(tip + Vector2(0, -3), 10.0, Color(1.0, 0.7, 0.3, 0.16))
	c.draw_colored_polygon(PackedVector2Array([tip + Vector2(-3.2, -1), tip + Vector2(lean, -9.0 * f), tip + Vector2(3.2, -1), tip + Vector2(0, 2)]), Color(1.0, 0.62, 0.18))
	c.draw_circle(tip + Vector2(0, -1.5), 1.8, Color(1.0, 0.95, 0.7))

## Smoke from a lantern that just went out: a thin curl that rises and opens.
func _smoke(c: CanvasItem) -> void:
	var k: int = s.out_k
	if k < 0 or light and not (k in FEW):
		return
	var oa: float = s.t - s.out_t
	if oa < 6.0 or oa > 190.0:
		return
	var p := _pivot(k)
	if p.x < -60.0 or p.x > Kit.W + 60.0:
		return
	var fade := Kit.span(oa, 6.0, 30.0) * (1.0 - Kit.span(oa, 110.0, 190.0))
	var reach := 70.0 * Kit.ease_out(Kit.span(oa, 6.0, 80.0))
	var was := p + Vector2(0, 6)
	for j in range(1, 11):
		var v := j / 10.0
		var roll: float = v * 5.5 - s.t * 0.06 + k
		var at := p + Vector2(sin(roll) * (2.0 + 9.0 * v) + v * v * 16.0 * sin(s.t * 0.011 + k), 6.0 - reach * v)
		c.draw_line(was, at, Color(0.86, 0.82, 0.92, 0.7 * (1.0 - v * 0.8) * fade), 2.5 + 6.0 * v)
		was = at

# ---------------------------------------------------------------- the evening around them

func _veil(c: CanvasItem) -> void:
	var deep: float = 0.88 + 0.12 * Kit.ease_io(Kit.span(s.t, 0.0, 600.0))      # the evening gets a little deeper
	var rows := [[0.0, Color(0.05, 0.03, 0.20, 0.80)], [96.0, Color(0.34, 0.09, 0.36, 0.66)], [190.0, Color(0.10, 0.04, 0.25, 0.64)],
		[360.0, Color(0.06, 0.04, 0.22, 0.62)], [540.0, Color(0.04, 0.03, 0.16, 0.62)]]
	for i in rows.size() - 1:
		var ya: float = rows[i][0]
		var yb: float = rows[i + 1][0]
		var ca: Color = rows[i][1]
		var cb: Color = rows[i + 1][1]
		ca.a *= deep
		cb.a *= deep
		c.draw_primitive(PackedVector2Array([Vector2(0, ya), Vector2(Kit.W, ya), Vector2(Kit.W, yb), Vector2(0, yb)]), PackedColorArray([ca, ca, cb, cb]), PackedVector2Array())

func _stars(c: CanvasItem) -> void:
	var on := Kit.span(s.t, 240.0, 600.0)
	if on <= 0.0:
		return
	for i in STARS.size():
		var x: float = STARS[i][0] - view_x
		if x < -5.0 or x > Kit.W + 5.0:
			continue
		var a: float = on * (0.55 + 0.35 * sin(s.t * (0.02 + 0.01 * Kit.noise(i)) + i * 2.3))
		c.draw_circle(Vector2(x, STARS[i][1]), 1.3, Color(1.0, 0.95, 0.85, a))

## The lamp painted on the pole: it warms up, dips once, and holds.
func _lamp(c: CanvasItem) -> void:
	var x := LAMP.x - view_x
	if x < -90.0:
		return
	var t: float = s.t
	var w := clampf(0.45 * Kit.ease_out(Kit.span(t, 8.0, 22.0)) + 0.55 * Kit.ease_io(Kit.span(t, 46.0, 110.0)) - 0.3 * Kit.swell(Kit.span(t, 24.0, 42.0)), 0.0, 1.0)
	var at := Vector2(x, LAMP.y)
	var top := Color(1.0, 0.9, 0.6, 0.2 * w)
	var none := Color(1.0, 0.85, 0.5, 0.0)
	c.draw_primitive(PackedVector2Array([at + Vector2(-8, 3), at + Vector2(8, 3), Vector2(x + 62, FLOOR - 8), Vector2(x - 62, FLOOR - 8)]), PackedColorArray([top, top, none, none]), PackedVector2Array())
	c.draw_set_transform(Vector2(x, FLOOR), 0.0, Vector2(1.0, 0.25))
	c.draw_circle(Vector2.ZERO, 64.0, Color(1.0, 0.88, 0.55, 0.16 * w))
	c.draw_circle(Vector2.ZERO, 34.0, Color(1.0, 0.92, 0.65, 0.14 * w))
	c.draw_set_transform(Vector2.ZERO)
	if not light:
		c.draw_circle(at, 36.0, Color(1.0, 0.85, 0.5, 0.12 * w))
	c.draw_circle(at, 18.0, Color(1.0, 0.9, 0.6, 0.2 * w))
	_ellipse(c, at, 8.0, 3.2, Color(1.0, 0.97, 0.8, 0.8 * w), 10)

func _church(c: CanvasItem) -> void:
	var t: float = s.t
	for side in 2:
		var mid := (680.0 if side == 0 else 1240.0) - view_x
		if mid < -60.0 or mid > Kit.W + 60.0:
			continue
		for k in WINDOWS.size():
			var a := Kit.ease_out(Kit.span(t - float(s.win[k]), 0.0, 45.0))
			if a <= 0.0:
				continue
			var wx: float = WINDOWS[k][0]
			var x := (wx if side == 0 else 1920.0 - wx) - view_x
			var y: float = WINDOWS[k][1]
			var w: float = WINDOWS[k][2]
			var h: float = WINDOWS[k][3]
			var col := Color(1.0, 0.8, 0.4, a * (0.9 + 0.08 * sin(t * 0.07 + k)))
			if not light:
				c.draw_circle(Vector2(x, y), h * 0.9, Color(1.0, 0.75, 0.35, 0.16 * a))
			c.draw_rect(Rect2(x - w * 0.5, y - h * 0.5 + w * 0.5, w, h - w * 0.5), col)
			c.draw_circle(Vector2(x, y - h * 0.5 + w * 0.5), w * 0.5, col)

## Small paper lanterns that rise far away behind the hill.
func _sky_lanterns(c: CanvasItem) -> void:
	var t: float = s.t
	for i in s.sky.size():
		var l: Array = s.sky[i]
		var age: float = t - float(l[1])
		var rise: float = l[2]
		var y := 96.0 - age * rise
		var x: float = l[0] + 10.0 * sin(age * 0.006 + float(l[3])) + age * 0.012 - view_x
		if x < -10.0 or x > Kit.W + 10.0 or y < -12.0:
			continue
		var a := Kit.span(age, 0.0, 90.0) * (1.0 - Kit.span(-y, 0.0, 12.0))
		var size := 1.35 - 0.45 * Kit.span(age, 0.0, 800.0)
		var f := 0.85 + 0.15 * sin(t * 0.09 + float(l[3]) * 3.0)
		var col: Color = SHINE[int(l[4])]
		c.draw_circle(Vector2(x, y), 9.0 * size, Color(col, 0.12 * a * f))
		c.draw_colored_polygon(PackedVector2Array([Vector2(x - 3.2 * size, y - 4.0 * size), Vector2(x + 3.2 * size, y - 4.0 * size), Vector2(x + 2.2 * size, y + 3.0 * size), Vector2(x - 2.2 * size, y + 3.0 * size)]), Color(col.lightened(0.15), 0.9 * a))
		c.draw_circle(Vector2(x, y + 2.2 * size), 1.4 * size, Color(1.0, 0.97, 0.8, a * f))

func draw(c: CanvasItem) -> void:
	_veil(c)
	if not light:
		_stars(c)
		_sky_lanterns(c)
	_church(c)
	_lamp(c)
	var glows := []
	for k in SPOTS.size():
		glows.append(_glow(k))
	for k in SPOTS.size():
		if not light or k in FEW:
			_pool(c, k, glows[k])
	for k in SPOTS.size():
		if not light or k in FEW:
			_halo(c, k, glows[k])
	_pole(c)
	_cord(c, POLE.x, TREE.x)
	_cord(c, 1920.0 - TREE.x, 1920.0 - POLE.x)
	_smoke(c)
	for k in SPOTS.size():
		if not light or k in FEW:
			_lantern(c, k, glows[k])

func draw_front(_c: CanvasItem) -> void:
	pass      # on purpose: the fighters keep their own light

# ---------------------------------------------------------------- sounds

## Paper in the wind: a soft breath with small dry crackles in it.
func _rustle(seconds: float, volume: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var n := int(seconds * 22050)
	out.resize(n)
	var state := 777
	var last := 0.0
	var crack := 0.0
	for i in n:
		state = (state * 1103515245 + 12345) & 0x7fffffff
		var white := float((state >> 8) % 2001) / 1000.0 - 1.0
		last = lerpf(white, last, 0.7)
		if (state >> 4) % 900 == 0:
			crack = 1.0
		crack *= 0.996
		var u := float(i) / n
		out[i] = (last * 0.6 + white * crack * 0.8) * volume * sin(PI * u)
	return out

func make_sounds() -> Dictionary:
	var scratch := Synth.hiss(0.08, 0.32, 0.0)
	var flare := Synth.mix([Synth.hiss(0.4, 0.10, 0.6), Synth.tone(260, 170, 0.35, 0.05)])
	return {"match": Synth.after(scratch, flare, 0.06),
		"puff": Synth.mix([Synth.hiss(0.45, 0.12, 0.9), Synth.tone(110, 70, 0.3, 0.06)]),
		"paper": _rustle(1.8, 0.16)}
