extends "res://kit/piece.gd"
## THE COLD SOUTH WIND over the river. Winter, the wind that comes over the plains: cold, dry and straight.
## The sunset of the painting is cooled by a thin blue veil, the sun turns into a hard white coin, and long thin clouds
## are pulled across the sky (painted only where the painting shows sky, so the chimney stands in front of them).
## The wind blows from left to right all the time and has a pulse, drawn in tick: strong, stronger, a second of rest.
## 0.0 s  thin lines of dust and dry grass run low over the street, all one way, faster and slower with the pulse.
##        The river has short white caps that come and go. The smoke of the chimney lies flat. Three birds fly into the
##        wind, beating hard, and do not move forward at all. The grass of the lawn leans.
## 0.0 s  the first traveller is a red scarf that swims along the railing like an eel, head first.
## 2.5 s  the next traveller (never the same kind twice in a row): a black gaucho hat that rolls on its brim and wobbles,
##        a newspaper with no letters that opens and folds and slides, a ball of dry grass that hops, an umbrella blown
##        inside out that skids on its ribs. Each one has its own way of moving; nothing goes straight at one speed.
## 2.8 s  THE GUST (then every 7 to 10 s). It comes from far to near: first a dark ruffle runs over the far water and the
##        white caps flare, from the horizon to the railing; then the trees: leaves tear off the palms and the round trees
##        and the lawn flattens; then the street: a sheet of dust runs from the back of the street to the front, and the
##        traveller on the floor takes off. The whistle in the wind rises with it.
## 3.9 s  the scarf is caught: it wraps around the top rail at a post, its end beats in the wind for two seconds and a bit,
##        then it comes loose, jumps up and swims on.
## later  more travellers, more gusts; now and then one leaf passes low in front of the fighters, with low dust.
## The light version: the veil, fewer clouds and dust, the waves, the birds and the travellers.
## Nothing large crosses a fighter: everything that travels goes along the back of the street, behind them.
const END_X := 1580.0          # a traveller is gone after this x of the world
const RAIL_Y := 296.0          # the top rail of the railing in the painting
const POST0 := 8.0             # the first post, and the gap between posts
const POST_GAP := 38.4
const SUN := Vector2(48, 205)
const CHIMNEY := Vector2(733, 13)
## Long clouds: x where it begins in the world, y of its middle, length, thickness.
const CLOUDS: Array[Vector4] = [Vector4(-120, 54, 560, 15), Vector4(520, 90, 680, 12), Vector4(1150, 36, 500, 10),
	Vector4(260, 104, 400, 11), Vector4(1600, 24, 600, 13), Vector4(900, 68, 360, 8)]
const CLOUD_SPEED: Array[float] = [1.0, 0.78, 1.18, 0.66, 0.9, 1.05]
## Palms and round trees of the painting: x, y of the crown, size.
const CROWNS: Array[Vector3] = [Vector3(912, 152, 1.0), Vector3(812, 180, 0.7), Vector3(332, 207, 0.5), Vector3(378, 212, 0.45),
	Vector3(700, 228, 0.8), Vector3(866, 232, 0.75), Vector3(762, 226, 0.6)]
const BIRDS: Array[Vector2] = [Vector2(236, 150), Vector2(281, 131), Vector2(612, 84)]
const HAT := 0
const PAPER := 1
const WEED := 2
const UMBRELLA := 3
const SCARF := 4
const FELT := Color("2a2430")
const RED := Color("d6263a")
const NAVY := Color("2c3558")

func info() -> Dictionary:
	return {"kind": "weather", "title": "The cold south wind", "city": "porto_alegre", "seconds": 20}

func start() -> void:
	s.w = 0.5               # the wind now, 0 calm to 1 hard; a gust adds on top
	s.goal = 0.56
	s.beat = 0              # 0 strong, 1 stronger, 2 rest
	s.beat_next = 100
	s.flow = 0.0            # how far the air has moved: things that run with the wind are drawn from it
	s.sky = 0.0
	s.smoke = 0.0
	s.gust = -5000
	s.gust_next = 170
	s.wind_next = 0
	s.paper_snd = -100
	s.trav = [_traveller(SCARF, -40.0)]
	s.last = SCARF
	s.bag = []              # the first bag holds the four other kinds
	var left := [HAT, PAPER, WEED, UMBRELLA]
	while not left.is_empty():
		s.bag.append(left.pop_at(rand_int(0, left.size() - 1)))
	s.trav_next = 150
	s.leaf = {}
	s.leaf_next = rand_int(300, 520)

func _traveller(kind: int, x: float) -> Dictionary:
	var tr := {"k": kind, "x": x, "y": rand_float(350.0, 376.0), "z": 0.0, "vx": 1.0, "vz": 0.0, "a": 0.0, "va": 0.0,
		"ph": rand_float(0.0, TAU), "seen": -1, "caught": -1, "untie": 0, "cx": 0.0, "cz": 0.0, "fx": 0.0, "fz": 0.0, "land": -100}
	if kind == SCARF:
		tr.y = rand_float(348.0, 354.0)
		tr.z = 44.0
	elif kind == UMBRELLA:
		tr.a = 1.25
	return tr

## How far a gust has come, 0 to 1, for a place that it reaches `delay` ticks after it starts.
func _g(delay: float) -> float:
	var age: float = s.t - s.gust - delay
	if age < 0.0 or age > 260.0:
		return 0.0
	return Kit.ease_out(Kit.span(age, 0, 22)) * (1.0 - Kit.ease_io(Kit.span(age, 70, 250)))

## The gust reaches the street last, the back of the street before the front.
func _street(y: float) -> float:
	return _g(62.0 + (y - 345.0) * 0.3)

func _wind(y: float) -> float:
	var w: float = s.w
	return w + 1.25 * _street(y)

func tick(_inputs: Array) -> void:
	var now: int = s.t
	if now >= s.beat_next:          # the pulse: strong, stronger, a second of rest
		s.beat = (s.beat + 1) % 3
		if s.beat == 0:
			s.goal = rand_float(0.5, 0.62)
			s.beat_next = now + rand_int(80, 130)
		elif s.beat == 1:
			s.goal = rand_float(0.78, 0.92)
			s.beat_next = now + rand_int(60, 100)
			play("whistle")
		else:
			s.goal = rand_float(0.1, 0.2)
			s.beat_next = now + rand_int(45, 70)
	s.w = lerpf(s.w, s.goal, 0.035)
	if now == s.gust_next:
		s.gust = now
		s.gust_next = now + rand_int(420, 600)
		play("gust")
	if now >= s.wind_next:
		s.wind_next = now + 100
		play("wind")
	var mid := _street(410.0)
	s.flow += 1.0 + 5.0 * s.w + 7.0 * mid
	s.sky += 0.22 + 0.45 * s.w + 0.9 * _g(4.0)
	s.smoke += 0.9 + 2.2 * s.w + 2.5 * _g(20.0)
	for tr: Dictionary in s.trav:
		_move(tr, now)
	for i in range(s.trav.size() - 1, -1, -1):
		if s.trav[i].x > END_X:
			s.trav.remove_at(i)
	if now >= s.trav_next:
		if s.trav.size() < 2:
			if s.bag.is_empty():     # all five kinds in a shuffled bag, never the same kind twice in a row
				var left := [HAT, PAPER, WEED, UMBRELLA, SCARF]
				while not left.is_empty():
					var pick: int = left.pop_at(rand_int(0, left.size() - 1))
					if s.bag.is_empty() and pick == s.last and not left.is_empty():
						left.append(pick)
						continue
					s.bag.append(pick)
			var kind: int = s.bag.pop_front()
			s.last = kind
			s.trav.append(_traveller(kind, -70.0))
			s.trav_next = now + rand_int(150, 240)
		else:
			s.trav_next = now + 40
	_move_leaf(now)

func _move(tr: Dictionary, now: int) -> void:
	var y: float = tr.y
	var w := _wind(y)
	var push := _street(y)
	var ph: float = tr.ph
	var kind: int = tr.k
	var on_floor: bool = tr.z <= 0.0 and tr.vz <= 0.0
	if push > 0.55 and int(tr.seen) != int(s.gust) and kind != SCARF:
		tr.seen = s.gust
		if on_floor:               # the gust lifts whatever lies on the floor
			tr.vz = rand_float(3.6, 5.2) if kind != PAPER else rand_float(2.2, 3.0)
			tr.va = rand_float(0.12, 0.26)
			if kind == UMBRELLA:
				play("umbrella")
			on_floor = false
	match kind:
		HAT:
			if on_floor:
				var roll := 0.8 + 4.2 * w + 0.7 * sin(now * 0.05 + ph)
				tr.vx = lerpf(tr.vx, roll, 0.04)
				tr.a += tr.vx / 15.0
			else:
				tr.vz -= 0.22
				tr.vx = lerpf(tr.vx, 2.0 + 7.0 * w, 0.05)
				tr.a += tr.va
				_fall(tr, now, 0.35)
		PAPER:
			if on_floor:
				tr.vx = lerpf(tr.vx, 0.3 + 3.2 * w + 1.2 * maxf(sin(now * 0.07 + ph), 0.0), 0.04)
				tr.a = lerpf(tr.a, 0.0, 0.1)
				if w > 0.72 and rand_int(0, 70) == 0:
					tr.vz = rand_float(1.4, 2.6)
					tr.va = rand_float(-0.1, 0.1)
			else:
				tr.vz += -0.13 + 0.2 * w * maxf(sin(now * 0.12 + ph), 0.0)
				tr.vz = clampf(tr.vz, -2.2, 3.0)
				tr.vx = lerpf(tr.vx, 0.8 + 6.0 * w, 0.03)
				tr.a += tr.va + 0.03 * sin(now * 0.09 + ph)
				if tr.z > 150.0:
					tr.vz = minf(tr.vz, 0.0)
				if now - int(s.paper_snd) > 45 and rand_int(0, 30) == 0:
					s.paper_snd = now
					play("paper")
				_fall(tr, now, 0.0)
		WEED:
			tr.vx = lerpf(tr.vx, 1.0 + 5.0 * w, 0.03)
			tr.a += tr.vx / 14.0
			tr.vz -= 0.21
			tr.z += tr.vz
			if tr.z <= 0.0:
				tr.z = 0.0
				tr.land = now
				tr.vz = clampf(0.8 + 2.4 * w * rand_float(0.5, 1.2), 0.9, 4.2)
		UMBRELLA:
			if on_floor:
				tr.vx = lerpf(tr.vx, 0.5 + 3.8 * w, 0.03)
				var lie: float = 1.25 * (1.0 if sin(ph) >= 0.0 else -1.0)
				tr.va += (lie - tr.a) * 0.02 + 0.012 * sin(now * 0.11 + ph) * (0.4 + w)
				tr.va *= 0.94
				tr.a += tr.va
			else:
				tr.vz += -0.17 + 0.09 * minf(w, 1.6)
				if tr.z > 130.0:
					tr.vz = minf(tr.vz, 0.0)
				tr.vx = lerpf(tr.vx, 1.5 + 7.0 * w, 0.05)
				tr.a += tr.va * 0.5
				if _fall(tr, now, 0.2):
					play("umbrella")
		SCARF:
			_scarf(tr, now, w, push)
	tr.x += tr.vx

## Moves a thing that flies; true on the tick it lands.
func _fall(tr: Dictionary, now: int, bounce: float) -> bool:
	tr.z += tr.vz
	if tr.z > 0.0:
		return false
	tr.z = 0.0
	tr.land = now
	if tr.vz < -1.6 and bounce > 0.0:
		tr.vz = -tr.vz * bounce
	else:
		tr.vz = 0.0
		tr.va = 0.0
	return true

func _scarf(tr: Dictionary, now: int, w: float, push: float) -> void:
	var ph: float = tr.ph
	if tr.caught >= 0:
		tr.vx = 0.0
		if now >= tr.untie:            # it comes loose, jumps up and swims on
			tr.caught = -1
			tr.x = float(tr.cx) + 64.0     # the end that was beating leads now
			tr.z = float(tr.cz) - 12.0
			tr.vx = 4.5
			tr.vz = 1.6
			play("flap")
		return
	tr.vz = lerpf(tr.vz, 0.0, 0.03)
	var goal: float = 44.0 + 16.0 * sin(now * 0.037 + ph) + tr.vz * 12.0
	tr.z = lerpf(tr.z, goal, 0.05)
	tr.vx = lerpf(tr.vx, 1.3 + 3.2 * w + 0.7 * sin(now * 0.03 + ph), 0.04)
	if push > 0.45 and int(tr.seen) != int(s.gust):
		tr.seen = s.gust
		var x: float = tr.x
		var px := x if x < 960.0 else 1920.0 - x
		if px > 30.0 and px < 790.0:        # caught at the next post of the railing
			var ahead := 1.0 if x < 960.0 else -1.0
			var post := px + 10.0 * ahead
			if px < 600.0:
				var k := ceili((px - POST0) / POST_GAP) if ahead > 0.0 else floori((px - POST0) / POST_GAP)
				post = POST0 + k * POST_GAP
			tr.caught = now
			tr.untie = now + rand_int(95, 120)
			tr.fx = x
			tr.fz = tr.z
			tr.cx = post if x < 960.0 else 1920.0 - post
			tr.cz = float(tr.y) - _rail(post) + 2.0
			play("flap")

## The top rail of the railing at this x of the painting: straight along the water, then rising along the bend.
func _rail(px: float) -> float:
	return RAIL_Y - 19.0 * clampf((px - 625.0) / 202.0, 0.0, 1.0)

func _move_leaf(now: int) -> void:
	if s.leaf.is_empty():
		if now >= s.leaf_next:
			s.leaf = {"x": -30.0, "y": rand_float(486.0, 520.0), "z": 20.0, "vx": 2.0, "ph": rand_float(0.0, TAU)}
		return
	var lf: Dictionary = s.leaf
	var w := _wind(lf.y)
	lf.vx = lerpf(lf.vx, 2.0 + 6.0 * w, 0.04)
	lf.x += lf.vx + sin(now * 0.08 + float(lf.ph)) * 0.8
	lf.z = 14.0 + 12.0 * sin(now * 0.06 + float(lf.ph)) + 8.0 * w
	if lf.x > END_X:
		s.leaf = {}
		s.leaf_next = now + rand_int(420, 760)

# ---------------------------------------------------------------- drawing

## Where the painting shows sky above this x of the painting: the lowest y a cloud may reach.
func _ceiling(px: float) -> float:
	if px >= 856.0:
		return 114.0        # the big palm
	if px >= 394.0:
		return 121.0        # the roofs
	return 194.0

## A piece of cloud that passes behind the chimney: what the bricks cover is left out, along their real outline.
func _behind(c: CanvasItem, wx: float, w: float, y0: float, y1: float, col: Color) -> void:
	if y1 <= y0:
		return
	if absf(_paint_x(wx) - 732.0) > 24.0:
		c.draw_rect(Rect2(wx - view_x, y0, w, y1 - y0), col)
		return
	var above := minf(y1, 11.0)           # above the mouth of the chimney
	if above > y0:
		c.draw_rect(Rect2(wx - view_x, y0, w, above - y0), col)
		y0 = above
		if y1 <= y0:
			return
	var y := (y0 + y1) * 0.5
	var a := 720.0 if y < 25.0 else lerpf(722.0, 717.5, y / 200.0)
	var b := 744.0 if y < 25.0 else lerpf(742.0, 747.5, y / 200.0)
	if wx >= 960.0:
		var was := a
		a = 1920.0 - b
		b = 1920.0 - was
	if wx < a:
		c.draw_rect(Rect2(wx - view_x, y0, minf(w, a - wx), y1 - y0), col)
	if wx + w > b:
		var from := maxf(wx, b)
		c.draw_rect(Rect2(from - view_x, y0, wx + w - from, y1 - y0), col)

func _paint_x(wx: float) -> float:
	return wx if wx < 960.0 else 1920.0 - wx

func _veil(c: CanvasItem) -> void:
	var cols := [Color(0.3, 0.45, 0.8, 0.52), Color(0.55, 0.68, 0.92, 0.47), Color(0.74, 0.83, 0.97, 0.4), Color(0.4, 0.5, 0.7, 0.32), Color(0.22, 0.3, 0.5, 0.22)]
	var ys := [0.0, 150.0, 240.0, 330.0, Kit.H]
	for i in 4:
		var a: Color = cols[i]
		var b: Color = cols[i + 1]
		var y0: float = ys[i]
		var y1: float = ys[i + 1]
		c.draw_polygon(PackedVector2Array([Vector2(0, y0), Vector2(Kit.W, y0), Vector2(Kit.W, y1), Vector2(0, y1)]), PackedColorArray([a, a, b, b]))

func _sun(c: CanvasItem) -> void:
	for wx: float in [SUN.x, 1920.0 - SUN.x]:
		var p := Vector2(wx - view_x, SUN.y)
		if p.x < -80.0 or p.x > 1040.0:
			continue
		if not light:
			c.draw_circle(p, 62.0, Color(0.85, 0.92, 1.0, 0.08))
		c.draw_circle(p, 36.0, Color(0.9, 0.95, 1.0, 0.16))
		c.draw_circle(p, 24.0, Color(1.0, 1.0, 0.97, 0.62))
		c.draw_circle(p, 17.0, Color(1.0, 1.0, 1.0, 0.75))

func _clouds(c: CanvasItem) -> void:
	var step := 12.0 if light else 5.0
	for i in (3 if light else CLOUDS.size()):
		var cl := CLOUDS[i]
		var sky: float = s.sky
		var x0 := fposmod(cl.x + sky * CLOUD_SPEED[i] + 700.0, 2700.0) - 700.0
		var cols := int(cl.z / step)
		for j in cols:
			var wx := x0 + j * step
			var sx := wx - view_x
			if sx < -step or sx > Kit.W:
				continue
			var u := float(j) / cols
			var n := i * 300 + j
			var body := pow(sin(u * PI), 0.6) * (0.75 + 0.25 * sin(u * 13.0 + i * 1.7))
			var th := cl.w * 1.7 * body
			var lump := absf(sin(u * cl.z * 0.043 + i * 2.1)) * 0.65 + absf(sin(u * cl.z * 0.101 + i)) * 0.35      # round backs, long and short
			var top := cl.y - th * (0.3 + 0.42 * lump) + 2.5 * sin(u * 9.0 + i * 2.0)
			var bottom := cl.y + th * 0.42
			var ceil_y := _ceiling(_paint_x(wx + step * 0.5))
			var low := minf(bottom, ceil_y)
			if low - top < 1.0:
				continue
			if not light:
				_behind(c, wx, step, top - 3.0, top, Color(0.88, 0.92, 1.0, 0.25))
				_behind(c, wx, step, low, minf(bottom + 3.0, ceil_y), Color(0.7, 0.76, 0.93, 0.25))
			# three tones: lit back, body, and a belly that is deepest under each lump
			var mid := minf(top + th * (0.2 + 0.2 * lump), low)
			var belly := clampf(bottom - th * (0.22 + 0.3 * lump), mid, low)
			_behind(c, wx, step, top, mid, Color(0.98, 0.99, 1.0, 0.86))
			_behind(c, wx, step, mid, belly, Color(0.85, 0.89, 0.98, 0.82))
			_behind(c, wx, step, belly, low, Color(0.62, 0.68, 0.88, 0.8))

func _smoke(c: CanvasItem) -> void:
	var smoke: float = s.smoke
	for wx: float in [CHIMNEY.x, 1920.0 - CHIMNEY.x]:
		var x0 := wx - view_x
		if x0 < -440.0 or x0 > 1000.0:
			continue
		var top := PackedVector2Array()
		var low := PackedVector2Array()
		var tc := PackedColorArray()
		var lc := PackedColorArray()
		for q in 13:                # a flat band that the wind lays down, wavy on top
			var u := q / 12.0
			var d := u * 430.0
			var mid_y := CHIMNEY.y - 1.0 - d * 0.02 + sin(smoke * 0.025 - u * 7.0) * 2.5 * u
			var half := 2.5 + 9.0 * u + 2.0 * sin(smoke * 0.04 - u * 11.0) * u
			top.append(Vector2(x0 + d, mid_y - half))
			low.append(Vector2(x0 + d, mid_y + half * 0.6))
			var col := Color(0.8, 0.82, 0.88, 0.5 * (1.0 - u) * Kit.span(d, 0, 8))
			tc.append(col)
			lc.append(col)
		for q in 12:
			c.draw_polygon(PackedVector2Array([top[q], top[q + 1], low[q + 1], low[q]]), PackedColorArray([tc[q], tc[q + 1], lc[q + 1], lc[q]]))
		if light:
			continue
		for i in 14:
			var d := fposmod(smoke + i * 420.0 / 14.0, 420.0)
			var k := d / 420.0
			var y := CHIMNEY.y - 2.0 - d * 0.02 + sin(smoke * 0.02 + i * 1.7) * 3.0 * k
			c.draw_set_transform(Vector2(x0 + d, y), 0.0, Vector2(2.6, 0.6))
			c.draw_circle(Vector2.ZERO, 2.0 + 8.0 * k, Color(0.84, 0.86, 0.92, 0.35 * (1.0 - k) * Kit.span(d, 0, 10)))
		c.draw_set_transform(Vector2.ZERO)

func _birds(c: CanvasItem) -> void:
	var t: float = s.t
	var back := _g(14.0)
	for i in BIRDS.size():
		var b := BIRDS[i]
		var lag := _g(14.0 + i * 9.0)
		var x := b.x + 7.0 * sin(t * 0.021 + i * 2.1) + 34.0 * Kit.ease_io(lag) + 6.0 * back
		var y := b.y + 3.0 * sin(t * 0.047 + i * 1.3) - 6.0 * lag
		var p := Vector2(x - view_x, y)
		if p.x < -20.0 or p.x > 980.0:
			continue
		var flap := sin(t * (0.42 + 0.05 * i) + i * 1.9)
		var up := 5.0 * flap
		var ink := Color(0.14, 0.13, 0.22)
		c.draw_polyline(PackedVector2Array([p + Vector2(-11, -up - 1), p + Vector2(-5, -up * 0.3 - 1.5), p, p + Vector2(5, -up * 0.3 - 1.5), p + Vector2(11, -up - 1)]), ink, 2.2)
		c.draw_set_transform(p, 0.0, Vector2(1.0, 0.55))
		c.draw_circle(Vector2.ZERO, 3.2, ink)
		c.draw_set_transform(Vector2.ZERO)
		c.draw_circle(p + Vector2(-3.5, -0.5), 1.6, ink)
		c.draw_line(p + Vector2(2, 0), p + Vector2(6, 1.5), ink, 1.6)

## Short white caps on the river, and the dark ruffle of a gust running over the water from far to near.
func _waves(c: CanvasItem) -> void:
	var t: float = s.t
	var age: float = t - s.gust
	var band := 243.0 + 53.0 * Kit.span(age, 0, 42)
	var band_on := 0.0 if age < 0.0 else (1.0 - Kit.span(age, 24, 72))
	if band_on > 0.0:
		for j in (6 if light else 12):
			var bx := 10.0 + j * 52.0 + 22.0 * Kit.noise(j + int(s.gust))
			if bx > (300.0 if band < 278.0 else 615.0) or (band < 262.0 and bx > 250.0):
				continue
			var bw := 26.0 + 22.0 * Kit.noise(j + 7)
			var by := band + 3.0 * (Kit.noise(j + 11) - 0.5)
			c.draw_set_transform(Vector2(bx - view_x, by), 0.0, Vector2(1.0, 0.12))
			c.draw_circle(Vector2.ZERO, bw, Color(0.1, 0.15, 0.36, 0.36 * band_on))
			c.draw_set_transform(Vector2.ZERO)
			for q in 3:
				var lx := bx - view_x + (Kit.noise(j * 5 + q) - 0.5) * bw * 1.4
				c.draw_line(Vector2(lx - 6.0, by - 1.5 + q * 1.5), Vector2(lx + 6.0, by - 2.0 + q * 1.5), Color(0.92, 0.95, 1.0, 0.8 * band_on), 1.2)
	var w: float = s.w
	for i in (16 if light else 40):
		var life := 30.0 + 26.0 * Kit.noise(i + 900)
		var clock := t + Kit.noise(i + 901) * life
		var slot := int(clock / life)
		var u := fmod(clock, life) / life
		var seed := i * 131 + slot * 17
		var low := i % 3 == 0
		var px: float
		var py: float
		if low:
			px = 305.0 + 312.0 * Kit.noise(seed)
			py = 282.0 + 12.0 * Kit.noise(seed + 1)
		else:
			py = 244.0 + 50.0 * pow(Kit.noise(seed + 1), 0.8)
			px = 4.0 + (250.0 if py < 262.0 else 296.0) * Kit.noise(seed)
		var near_band := band_on * (1.0 - Kit.span(absf(py - band), 0, 10))
		if Kit.noise(seed + 2) > 0.25 + 0.6 * w + 0.8 * near_band:
			continue
		px += u * (5.0 + 9.0 * w)
		var k := (py - 240.0) / 56.0
		var length := (4.0 + 8.0 * k) * (0.8 + 0.6 * Kit.noise(seed + 3)) * (1.0 + 0.6 * near_band)
		var a := Kit.swell(u)
		for wx: float in ([px, 1920.0 - px] if low else [px]):
			var sx := wx - view_x
			if sx < -20.0 or sx > 980.0:
				continue
			c.draw_line(Vector2(sx - length * 0.5, py + 1.2), Vector2(sx + length * 0.5, py + 1.2), Color(0.12, 0.16, 0.36, 0.45 * a), 1.5)
			c.draw_polyline(PackedVector2Array([Vector2(sx - length * 0.5, py), Vector2(sx + length * 0.2, py - 1.0), Vector2(sx + length * 0.5, py + 0.3)]), Color(0.96, 0.98, 1.0, 0.95 * a), 1.0 + k)

func _tri(c: CanvasItem, a: Vector2, b: Vector2, d: Vector2, col: Color) -> void:
	c.draw_primitive(PackedVector2Array([a, b, d]), PackedColorArray([col, col, col]), PackedVector2Array())

## Leaves torn off the palms and the round trees when the gust reaches them.
func _trees(c: CanvasItem) -> void:
	var t: float = s.t
	var gust_age: float = t - s.gust - 36.0
	if gust_age < 0.0 or gust_age > 200.0:
		return
	for ci in CROWNS.size():
		var cr := CROWNS[ci]
		for wx: float in [cr.x, 1920.0 - cr.x]:
			var cx := wx - view_x
			if cx < -160.0 or cx > 1000.0:
				continue
			var mirror := wx >= 960.0
			for j in (3 if light else 7):
				var n := ci * 40 + j + (500 if mirror else 0)
				var age := gust_age - j * 5.5 - ci * 2.0
				if age < 0.0 or age > 160.0:
					continue
				var st := Vector2(cx + (Kit.noise(n) - 0.5) * 34.0 * cr.z, cr.y + (Kit.noise(n + 1) - 0.5) * 22.0 * cr.z)
				var sp := 1.8 + 2.4 * Kit.noise(n + 2)
				var p := st + Vector2(age * sp + age * age * 0.006, age * (0.3 * Kit.noise(n + 3) - 0.1) + sin(age * 0.17 + n) * 6.0 + age * age * 0.0018)
				var spin := age * (0.2 + 0.2 * Kit.noise(n + 4)) + n
				var fade := 1.0 - Kit.span(age, 120, 160)
				var col := Color("6f9a3a").lerp(Color("d6c25e"), Kit.noise(n + 5))
				col.a = fade
				var k := 0.8 + 0.5 * cr.z
				c.draw_set_transform(p, spin, Vector2(k * 1.15, k * (0.55 + 0.6 * absf(sin(spin * 1.3)))))
				c.draw_colored_polygon(PackedVector2Array([Vector2(-6, 0), Vector2(-1, -2.6), Vector2(5, -0.6), Vector2(6.5, 0), Vector2(5, 0.6), Vector2(-1, 2.6)]), col)
				c.draw_line(Vector2(-6, 0), Vector2(6, 0), Color(0.3, 0.32, 0.14, fade), 1.0)
			c.draw_set_transform(Vector2.ZERO)

func _lawn(c: CanvasItem) -> void:
	var lean := 0.3 + 0.4 * float(s.w) + 0.8 * _g(48.0)
	var t: float = s.t
	for wx0 in range(768, 952, 11):
		for row in 2:
			var n: int = wx0 * 3 + row
			if Kit.noise(n + 9) < 0.35:
				continue
			var px := float(wx0) + 6.0 * Kit.noise(n)
			var py := 300.0 + row * 9.0 + 4.0 * Kit.noise(n + 1)
			var a := lean + 0.12 * sin(t * 0.2 + px * 0.05)
			for wx: float in [px, 1920.0 - px]:
				var sx := wx - view_x
				if sx < -10.0 or sx > 970.0:
					continue
				var hgt := 6.0 + 3.0 * Kit.noise(n + 2)
				c.draw_line(Vector2(sx, py), Vector2(sx + sin(a) * hgt, py - cos(a) * hgt), Color(0.38, 0.38, 0.15, 0.9), 1.5)
				c.draw_line(Vector2(sx + 2, py), Vector2(sx + 2 + sin(a + 0.15) * hgt * 0.8, py - cos(a + 0.15) * hgt * 0.8), Color(0.7, 0.64, 0.3, 0.9), 1.2)

## Thin lines of dust and dry grass low over the street, all one way. far: from y, to y, how many, first number.
func _dust(c: CanvasItem, y0: float, y1: float, many: int, first: int) -> void:
	var flow: float = s.flow
	for i in many:
		var k := first + i * 7
		var y := y0 + (y1 - y0) * Kit.noise(k)
		var depth := (y - 345.0) / 140.0
		var speed := (0.7 + 0.6 * Kit.noise(k + 1)) * (0.6 + 0.5 * depth)
		var wx := fposmod(Kit.noise(k + 2) * 1700.0 + flow * speed, 1700.0) - 120.0
		var sx := wx - view_x
		if sx < -100.0 or sx > 1060.0:
			continue
		var w := _wind(y)
		var z := 2.0 + 16.0 * Kit.noise(k + 3) * (1.0 if y < 470.0 else 0.4) + sin(flow * 0.015 + k) * 3.0
		var length := (16.0 + 46.0 * Kit.noise(k + 4)) * (0.35 + w) * (0.7 + 0.6 * depth)
		var col := Color(0.94, 0.9, 0.8) if Kit.noise(k + 5) < 0.6 else Color(0.88, 0.82, 0.5)
		col.a = clampf(0.3 + 0.3 * w, 0.0, 0.72)
		var head := Vector2(sx, y - z)
		var sag := 2.0 * sin(flow * 0.02 + k * 1.3)
		c.draw_polyline(PackedVector2Array([head - Vector2(length, sag), head - Vector2(length * 0.5, -sag * 0.5), head]), col, 1.2 + 1.3 * depth)

## The sheet of dust of a gust, from the back of the street to the front.
func _sheet(c: CanvasItem) -> void:
	var age: float = s.t - s.gust - 62.0
	if age < 0.0 or age > 200.0:
		return
	var on := 1.0 - Kit.span(age, 50, 200)
	var front := 345.0 + 125.0 * Kit.ease_out(Kit.span(age, 0, 42))
	var clear := Color(0.88, 0.83, 0.7, 0.0)
	var dust := Color(0.88, 0.83, 0.7, 0.32 * on)
	c.draw_polygon(PackedVector2Array([Vector2(0, front - 44), Vector2(Kit.W, front - 44), Vector2(Kit.W, front), Vector2(0, front)]), PackedColorArray([clear, clear, dust, dust]))
	c.draw_polygon(PackedVector2Array([Vector2(0, front), Vector2(Kit.W, front), Vector2(Kit.W, front + 6), Vector2(0, front + 6)]), PackedColorArray([dust, dust, clear, clear]))
	for i in (8 if light else 26):
		var n := 7000 + i * 3
		var y := 347.0 + (front - 347.0) * Kit.noise(n)
		var x := fposmod(Kit.noise(n + 1) * 1200.0 + age * (9.0 + 5.0 * Kit.noise(n + 2)), 1200.0) - 120.0
		var length := 40.0 + 70.0 * Kit.noise(n + 3)
		var lift := 4.0 + 10.0 * Kit.noise(n + 4)
		c.draw_polyline(PackedVector2Array([Vector2(x - length, y - lift * 0.6), Vector2(x - length * 0.4, y - lift * 1.1), Vector2(x, y - lift)]), Color(0.95, 0.92, 0.82, 0.55 * on), 1.8)
		if i % 2 == 0:
			c.draw_circle(Vector2(x + 6.0, y - lift - 2.0), 1.6, Color(0.7, 0.62, 0.48, 0.8 * on))

## A gaucho hat: flat crown, wide brim, a band. On the floor it rolls on the edge of its brim, leaning and wobbling;
## in the air it turns over.
func _hat(c: CanvasItem, at: Vector2, z: float, a: float, flying: bool) -> void:
	var band := Color("8a6438")
	var tilt := a * 0.6
	var flat := 0.24
	var mid := at - Vector2(0, z + 11.0)
	if not flying:
		tilt = -0.95 + 0.3 * sin(a * 0.5)
		flat = 0.3 + 0.14 * sin(a)
		mid = at + Vector2(cos(tilt), sin(tilt)) * 18.5 + Vector2(0, -1)
	c.draw_set_transform(mid, tilt, Vector2.ONE)
	Kit.shape(c, PackedVector2Array([Vector2(-9, -1), Vector2(-8, -13), Vector2(8, -13), Vector2(9, -1)]), FELT.lightened(0.07), 2.5)
	c.draw_rect(Rect2(-8.5, -5.5, 17, 3.5), band)
	var shine := fposmod(a * 3.0, 22.0) - 11.0      # the light runs round the crown as it turns
	c.draw_line(Vector2(clampf(shine, -7.0, 7.0), -12), Vector2(clampf(shine + 2.0, -7.0, 7.0), -6.5), FELT.lightened(0.4), 2.0)
	c.draw_set_transform(mid, tilt, Vector2(1.0, flat))
	c.draw_circle(Vector2.ZERO, 21.0, Kit.INK)
	c.draw_circle(Vector2.ZERO, 18.5, FELT)
	c.draw_arc(Vector2.ZERO, 16.0, PI * 1.1, PI * 1.9, 10, FELT.lightened(0.3), 2.5)
	c.draw_set_transform(mid, tilt, Vector2.ONE)
	if flat > 0.18:                # the crown in front of the far half of the brim
		Kit.shape(c, PackedVector2Array([Vector2(-9, -1), Vector2(-8.6, -4), Vector2(8.6, -4), Vector2(9, -1)]), FELT.lightened(0.07), 0.0)
		c.draw_rect(Rect2(-8.6, -4.5, 17.2, 3.0), band)
	c.draw_set_transform(Vector2.ZERO)

func _paper(c: CanvasItem, at: Vector2, z: float, a: float, ph: float, flat: bool) -> void:
	var t: float = s.t
	var mid := at - Vector2(0, z + (2.0 if flat else 12.0))
	var beat := 0.06 if flat else 0.16
	var fl := 0.2 + 1.15 * (0.5 + 0.5 * sin(t * beat + ph))
	var fr := 0.2 + 1.15 * (0.5 + 0.5 * sin(t * beat * 1.3 + ph + 1.6))
	if flat:
		fl = 0.25 + 0.35 * (0.5 + 0.5 * sin(t * beat + ph))
		fr = 0.2 + 0.3 * (0.5 + 0.5 * sin(t * beat * 1.4 + ph))
	c.draw_set_transform(mid, a, Vector2(1.35, 0.42 if flat else 1.35))
	for side: float in [-1.0, 1.0]:
		var f := fl if side < 0.0 else fr
		var wide := 21.0 * cos(f) * side
		var lift := 5.0 * sin(f)
		var pts := PackedVector2Array([Vector2(0, -13), Vector2(wide, -13 - lift), Vector2(wide, 13 - lift), Vector2(0, 13)])
		var face := Color("e9e6da") if cos(f) > 0.45 else Color("c9c4b4")
		Kit.shape(c, pts, face, 1.5)
		if absf(wide) > 9.0:
			var gray := Color(0.45, 0.46, 0.5, 0.55)
			var inset := wide * 0.12
			c.draw_rect(Rect2(minf(inset, wide * 0.55), -9.0 - lift * 0.3, absf(wide * 0.43), 7.0), Color(0.35, 0.36, 0.42, 0.6))
			for row in 3:
				var yy := 1.0 + row * 3.5 - lift * 0.5
				c.draw_line(Vector2(inset, yy), Vector2(wide * 0.86, yy - lift * 0.1), gray, 1.2)
	c.draw_line(Vector2(0, -13), Vector2(0, 13), Color(0.55, 0.54, 0.5), 1.2)
	c.draw_set_transform(Vector2.ZERO)

func _weed(c: CanvasItem, at: Vector2, z: float, a: float, squash: float) -> void:
	var r := 15.0
	var mid := at - Vector2(0, z + r * squash)
	c.draw_set_transform(mid, 0.0, Vector2(1.0 + (1.0 - squash) * 0.6, squash))
	c.draw_circle(Vector2.ZERO, r + 1.0, Color(0.25, 0.17, 0.1, 0.35))
	var many := 9 if light else 18
	for j in many:
		var n := 3100 + j * 5
		var ang := a + TAU * Kit.noise(n)
		var off := Vector2(cos(ang), sin(ang)) * r * 0.42 * Kit.noise(n + 1)
		var rr := r * (0.4 + 0.5 * Kit.noise(n + 2))
		var sweep := 2.0 + 1.6 * Kit.noise(n + 3)
		if j % 3 == 0:
			c.draw_arc(off, rr, ang, ang + sweep, 8, Color("4d3820"), 3.0)
		c.draw_arc(off, rr, ang, ang + sweep, 8, Color("c39a5a") if j % 2 == 0 else Color("8f6c3c"), 1.6)
	c.draw_set_transform(Vector2.ZERO)

func _umbrella(c: CanvasItem, at: Vector2, z: float, a: float) -> void:
	var pivot := at - Vector2(0, z + 16.0)
	c.draw_set_transform(pivot, a, Vector2.ONE)
	var tips := PackedVector2Array()
	for j in 5:
		var u := (j - 2.0) / 2.0
		tips.append(Vector2(u * 27.0, -22.0 + absf(u) * 6.0 - (3.0 if j == 1 else 0.0)))
	var cup := PackedVector2Array([Vector2(0, 2)])
	for j in 5:
		cup.append(tips[j])
		if j < 4:
			cup.append((tips[j] + tips[j + 1]) * 0.5 + Vector2(0, 5))
	Kit.shape(c, cup, NAVY, 2.5)
	for j in 5:
		if j % 2 == 1:
			c.draw_colored_polygon(PackedVector2Array([Vector2(0, 2), tips[j], (tips[j] + tips[mini(j + 1, 4)]) * 0.5 + Vector2(0, 5)]), NAVY.lightened(0.18))
	for j in 5:
		var tip: Vector2 = tips[j]
		var past := tip + (tip - Vector2(0, 2)).normalized() * (4.0 if j != 3 else 1.0)
		if j == 3:                     # one rib is broken and hangs
			past += Vector2(5, 4)
		c.draw_line(Vector2(0, 1), past, Color(0.8, 0.82, 0.88), 1.2)
	c.draw_line(Vector2(0, 2), Vector2(0, 24), Kit.INK, 4.0)
	c.draw_line(Vector2(0, 2), Vector2(0, 24), Color(0.6, 0.62, 0.68), 2.0)
	c.draw_arc(Vector2(-4, 24), 4.0, 0.0, PI, 8, Kit.INK, 4.5)
	c.draw_arc(Vector2(-4, 24), 4.0, 0.0, PI, 8, Color("7a4a2a"), 2.5)
	c.draw_set_transform(Vector2.ZERO)

## The red scarf, head first, the body swimming behind it. When it is caught the head stays on the rail, the body
## swings up over the rail and then streams and beats to the right.
func _scarf_draw(c: CanvasItem, tr: Dictionary) -> void:
	var t: float = s.t
	var y: float = tr.y
	var ph: float = tr.ph
	var pts := PackedVector2Array()
	var caught: int = tr.caught
	var length := 76.0
	if caught >= 0:
		var u := Kit.ease_out(Kit.span(t - caught, 0, 16))
		var knot := Vector2(lerpf(tr.fx, tr.cx, u) - view_x, y - lerpf(tr.fz, tr.cz, u))
		var held := Kit.ease_io(Kit.span(t - caught, 8, 30))
		var turn := PI + PI * held          # from behind the knot, over the top, to the right
		var dir := Vector2(cos(turn), sin(turn))
		var side := dir.orthogonal()
		for k in 12:
			var uk := k / 11.0
			var wave := sin(t * (0.22 + 0.4 * held) - uk * (5.5 + 2.0 * held) + ph) * (2.5 + (9.0 + 4.0 * held) * uk)
			var sag := Vector2(0, uk * uk * 14.0 * held)
			pts.append(knot + dir * uk * length * (1.0 - 0.15 * held) + side * wave + sag)
		_ribbon(c, pts, t)
		if held > 0.05:              # the turns around the rail
			c.draw_set_transform(knot + Vector2(1, 1), 0.3, Vector2.ONE)
			c.draw_arc(Vector2.ZERO, 5.5, -0.4, PI + 0.6, 10, Kit.INK, 8.0 * held)
			c.draw_arc(Vector2.ZERO, 5.5, -0.4, PI + 0.6, 10, RED.darkened(0.2), 5.0 * held)
			c.draw_arc(Vector2.ZERO, 5.5, PI * 0.9, PI + 0.6, 6, RED.lightened(0.2), 2.0 * held)
			c.draw_set_transform(Vector2.ZERO)
		return
	var head := Vector2(float(tr.x) - view_x, y - float(tr.z))
	if head.x < -30.0 or head.x > 1060.0:
		return
	for k in 12:
		var uk := k / 11.0
		var wave := sin(t * 0.22 - uk * 5.5 + ph) * (2.5 + 10.0 * uk)
		pts.append(head + Vector2(-uk * length, wave + uk * 5.0))
	_ribbon(c, pts, t)
	Kit.shadow(c, Vector2(head.x - 36.0, y), 56.0, float(tr.z))

func _ribbon(c: CanvasItem, pts: PackedVector2Array, t: float) -> void:
	c.draw_polyline(pts, Kit.INK, 11.0)
	c.draw_polyline(pts, RED.darkened(0.28), 8.0)
	var lit := PackedVector2Array()
	for p in pts:
		lit.append(p + Vector2(0, -2.0))
	c.draw_polyline(lit, RED, 4.0)
	var end: Vector2 = pts[pts.size() - 1]
	var dir: Vector2 = (end - pts[pts.size() - 2]).normalized()
	for f in 4:                     # the fringe
		var side := dir.orthogonal() * (f - 1.5) * 2.6
		c.draw_line(end + side, end + side + dir * (7.0 + 2.0 * sin(t * 0.5 + f)) + dir.orthogonal() * sin(t * 0.4 + f) * 2.0, RED.darkened(0.1), 1.6)

func _one(c: CanvasItem, tr: Dictionary) -> void:
	var kind: int = tr.k
	if kind == SCARF:
		_scarf_draw(c, tr)
		return
	var sx: float = float(tr.x) - view_x
	if sx < -80.0 or sx > 1040.0:
		return
	var y: float = tr.y
	var z: float = tr.z
	var a: float = tr.a
	var on_floor: bool = z <= 0.0
	var since: float = s.t - int(tr.land)
	match kind:
		HAT:
			Kit.shadow(c, Vector2(sx, y), 26.0, z)
			_hat(c, Vector2(sx, y), z, a, not on_floor)
		PAPER:
			Kit.shadow(c, Vector2(sx, y), 40.0, z)
			_paper(c, Vector2(sx, y), z, a, float(tr.ph), on_floor)
		WEED:
			Kit.shadow(c, Vector2(sx, y), 30.0, z)
			var squash := 1.0 - 0.22 * Kit.swell(Kit.span(since, 0, 7))
			_weed(c, Vector2(sx, y), z, a, squash)
		UMBRELLA:
			Kit.shadow(c, Vector2(sx, y), 46.0, z)
			_umbrella(c, Vector2(sx, y), z, a)
	if on_floor and since < 14.0 and kind != PAPER:     # a puff of dust where it lands
		var u := since / 14.0
		for j in 3:
			c.draw_circle(Vector2(sx + (j - 1) * 9.0 * (0.5 + u) + 6.0 * u, y - 3.0 - 5.0 * u), 3.0 + 4.0 * u, Color(0.86, 0.8, 0.68, 0.4 * (1.0 - u)))

## The two tall palms: three fronds on the side of the wind that droop when it is calm and stream out in a gust.
## Drawn before the veil, so that they take the same cold light as the painted palm.
func _fronds(c: CanvasItem) -> void:
	var t: float = s.t
	var w: float = s.w
	var bend := _g(36.0)
	for ci in 2:
		var cr := CROWNS[ci]
		for wx: float in [cr.x, 1920.0 - cr.x]:
			var cx := wx - view_x
			if cx < -100.0 or cx > 1020.0:
				continue
			var sz := cr.z
			for f in 3:
				var n := ci * 10 + f
				var calm := 0.15 + 0.42 * f + 0.1 * Kit.noise(n)
				var flat := -0.1 + 0.12 * f
				var flutter := sin(t * (0.13 + 0.05 * w + 0.17 * bend) + n * 1.7) * (0.04 + 0.04 * w + 0.08 * bend)
				var ang := lerpf(calm, flat, 0.3 * w + 0.7 * bend) + flutter
				var length := (44.0 + 10.0 * Kit.noise(n + 5)) * sz * (0.9 + 0.15 * bend)
				var droop := (0.7 - 0.35 * w - 0.6 * bend) * (0.6 + 0.4 * Kit.noise(n + 6))
				var base := Vector2(cx + 2.0 * sz, cr.y + 4.0 * sz)
				var rib := PackedVector2Array()
				for q in 9:
					var uq := q / 8.0
					var a2 := ang + uq * uq * droop + flutter * uq * 2.5 + 0.04 * sin(t * 0.5 + uq * 6.0 + n) * bend * uq
					rib.append(base + Vector2(cos(a2), sin(a2)) * length * uq)
				var upper := PackedVector2Array()
				var lower := PackedVector2Array()
				for q in 9:
					var uq := q / 8.0
					var dir: Vector2 = (rib[mini(q + 1, 8)] - rib[maxi(q - 1, 0)]).normalized()
					var side := dir.orthogonal()
					var wide := 8.5 * sz * pow(sin(minf(uq * 1.15, 1.0) * PI * 0.5 + uq * PI * 0.5), 0.8) * (1.0 - 0.45 * bend)
					var tooth := 1.0 if q % 2 == 0 else 0.55
					upper.append(rib[q] + side * wide * tooth - dir * 2.0 * sz * tooth)
					lower.append(rib[q] - side * wide * tooth * 0.9 - dir * 2.0 * sz * tooth)
				var dark := Color(0.2, 0.3, 0.16)
				var lit := Color(0.6, 0.66, 0.26)
				for q in 8:
					_tri(c, upper[q], upper[q + 1], lower[q + 1], dark)
					_tri(c, upper[q], lower[q + 1], lower[q], dark)
				for q in 8:
					_tri(c, rib[q], rib[q].lerp(upper[q], 0.8), rib[q + 1].lerp(upper[q + 1], 0.8), lit)
					_tri(c, rib[q], rib[q + 1].lerp(upper[q + 1], 0.8), rib[q + 1], lit)
				c.draw_polyline(rib, Color(0.32, 0.42, 0.18), 1.4 * sz)

func draw(c: CanvasItem) -> void:
	if not light:
		_fronds(c)
	_veil(c)
	_sun(c)
	_clouds(c)
	_smoke(c)
	_birds(c)
	_waves(c)
	_trees(c)
	if not light:
		_lawn(c)
	_dust(c, 348.0, 468.0, 14 if light else 38, 0)
	_sheet(c)
	var order: Array = s.trav.duplicate()
	order.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return float(p.y) < float(q.y))
	for tr: Dictionary in order:
		_one(c, tr)

func draw_front(c: CanvasItem) -> void:
	_dust(c, 476.0, 534.0, 4 if light else 10, 4000)
	if s.leaf.is_empty():
		return
	var lf: Dictionary = s.leaf
	var p := Vector2(float(lf.x) - view_x, float(lf.y) - float(lf.z))
	if p.x < -20.0 or p.x > 980.0:
		return
	var spin: float = float(s.t) * 0.17 + float(lf.ph)
	Kit.shadow(c, Vector2(p.x, lf.y), 12.0, lf.z)
	c.draw_set_transform(p, spin, Vector2(1.3, 1.3 * (0.25 + 0.75 * absf(sin(spin * 1.4)))))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-8, 0), Vector2(-2, -4.2), Vector2(6, -1.2), Vector2(8.5, 0), Vector2(6, 1.2), Vector2(-2, 4.2)]), Kit.INK)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-6.5, 0), Vector2(-1.5, -3), Vector2(5, -0.8), Vector2(7, 0), Vector2(5, 0.8), Vector2(-1.5, 3)]), Color("c49a3e"))
	c.draw_line(Vector2(-6, 0), Vector2(6.5, 0), Color("6e5524"), 1.0)
	c.draw_set_transform(Vector2.ZERO)

## A smooth rise and fall, so that long sounds can overlap without a seam.
func _soft(a: PackedFloat32Array) -> PackedFloat32Array:
	var n := a.size()
	for i in n:
		a[i] *= sin(PI * float(i) / n) * (1.0 + 2.0 * float(i) / n)
	return a

func make_sounds() -> Dictionary:
	var crackle := Synth.after(Synth.hiss(0.05, 0.14, 0.05), Synth.hiss(0.07, 0.12, 0.1), 0.06)
	return {
		"wind": _soft(Synth.mix([Synth.hiss(3.4, 0.07, 0.96), Synth.hiss(3.4, 0.03, 0.8)])),
		"whistle": _soft(Synth.mix([Synth.tone(640, 790, 1.8, 0.035), Synth.hiss(1.8, 0.03, 0.9)])),
		"gust": Synth.mix([_soft(Synth.hiss(3.0, 0.08, 0.95)), _soft(Synth.tone(540, 1020, 2.8, 0.05)), _soft(Synth.tone(1080, 1500, 2.4, 0.015))]),
		"paper": Synth.after(crackle, Synth.hiss(0.08, 0.1, 0.2), 0.1),
		"umbrella": Synth.mix([Synth.tone(150, 90, 0.16, 0.22, "triangle"), Synth.hiss(0.14, 0.12, 0.6), Synth.tone(1900, 1500, 0.03, 0.05, "square")]),
		"flap": Synth.mix([Synth.hiss(0.18, 0.1, 0.45), Synth.after(Synth.hiss(0.06, 0.08, 0.3), Synth.hiss(0.06, 0.07, 0.3), 0.09)])}
