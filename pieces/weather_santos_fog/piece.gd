extends "res://kit/piece.gd"
## FOG IN THE HARBOUR. Early morning in Santos, and the harbour is gone: behind the quay there is only a pale grey and gold
## white. The painted storm sky, its bolt, the far shore and the water are all under it (nothing purple is left).
## The fog  has no border anywhere: every layer thickens from nothing, wide soft lumps roll along it (_lump), and the far
##          things fade into it from below. The far layer is the lightest and the slowest.
## Always   three curtains of fog at three depths, each drifting at its own speed with its own slow billows. The nearest
##          stands just behind the quay. In thin places, for a few seconds, the cranes of the port show as grey shapes
##          (each crane has its own slow rhythm), and a far chimney with a thread of smoke. The water is milk, almost flat:
##          a few long ripples. The street is wet and pale; its orange lights are veiled. Thin threads of mist lie on the
##          street, never higher than an ankle; a few of them pass at the very front, under the feet.
## 0.8 s    a horn, far away and low (every 12 to 15 s after that, decided in tick).
## 1.3 s    a light in the white, very high up: the masthead. Nothing else yet.
## 2 s      a vast soft shadow condenses under the light and starts to slide: you feel the size before you see a line.
## 4 to 7 s the shadow becomes a cargo ship: a raked bow with its red or green light, a mast, stacks of cargo, white
##          water at its foot. The fog parts ahead of the stem and closes behind it in slow rolling curls.
## 7 to 9 s the hull passes; the bridge with a few lit windows and the funnel with its smoke come by, high and dim.
## 9 to 13 s the fog swallows it again. Its wave runs over the milk and reaches the quay a few seconds after the stem
##          passed; it slaps the wall (a white lip and a few drops along the stone; one sound at 10.8 s, on the tick it hits in the middle of the screen).
## Between  (first at 5 s) a gull comes out of the white, glides down and sits on one of the iron posts (7 s), looks left
##          and right, calls, then drops off the post and flies back into the white. Drops hang from the coiled ropes,
##          swell and fall. Small waves lap against the wall every few seconds.
## Light    one curtain and the pale sky; the ship still comes, without curls and with less blur; fewer threads.
## Nothing flashes: the only light is the masthead, which comes and goes over seconds. The fighters stand in front of
## a pale background, clearer than without the weather; the mist on the street stays at the height of an ankle.
## The bottom of the fog in painting x 0 to 1920 (the painting, then its mirror): the top of the quay wall, the two iron
## posts, the coiled ropes and the containers. Measured once from kit/backgrounds/santos.png outside the game.
const EDGE: Array[Vector2] = [
	Vector2(0, 299), Vector2(5, 301), Vector2(6, 303), Vector2(12, 303), Vector2(13, 307), Vector2(17, 308), Vector2(23, 314), Vector2(39, 314), Vector2(40, 317),
	Vector2(51, 317), Vector2(52, 314), Vector2(55, 314), Vector2(56, 296), Vector2(58, 293), Vector2(104, 293), Vector2(106, 296), Vector2(106, 314), Vector2(111, 314),
	Vector2(112, 317), Vector2(425, 317), Vector2(426, 314), Vector2(431, 313), Vector2(432, 296), Vector2(434, 293), Vector2(479, 293), Vector2(481, 296), Vector2(482, 314),
	Vector2(491, 314), Vector2(492, 317), Vector2(639, 317), Vector2(640, 314), Vector2(685, 314), Vector2(686, 312), Vector2(691, 310), Vector2(697, 310), Vector2(698, 304),
	Vector2(699, 303), Vector2(713, 302), Vector2(717, 300), Vector2(744, 303), Vector2(747, 304), Vector2(749, 307), Vector2(755, 308), Vector2(758, 314), Vector2(766, 314),
	Vector2(767, 317), Vector2(772, 317), Vector2(773, 136), Vector2(776, 135), Vector2(785, 134), Vector2(791, 131), Vector2(798, 131), Vector2(799, 129), Vector2(806, 129),
	Vector2(815, 125), Vector2(838, 123), Vector2(900, 112), Vector2(907, 114), Vector2(908, 117), Vector2(910, 118), Vector2(913, 118), Vector2(942, 132), Vector2(960, 138),
	Vector2(978, 132), Vector2(1007, 118), Vector2(1010, 118), Vector2(1012, 117), Vector2(1013, 114), Vector2(1020, 112), Vector2(1082, 123), Vector2(1105, 125), Vector2(1114, 129),
	Vector2(1121, 129), Vector2(1122, 131), Vector2(1129, 131), Vector2(1135, 134), Vector2(1144, 135), Vector2(1147, 136), Vector2(1148, 317), Vector2(1153, 317), Vector2(1154, 314),
	Vector2(1162, 314), Vector2(1165, 308), Vector2(1171, 307), Vector2(1173, 304), Vector2(1176, 303), Vector2(1203, 300), Vector2(1207, 302), Vector2(1221, 303), Vector2(1222, 304),
	Vector2(1223, 310), Vector2(1229, 310), Vector2(1234, 312), Vector2(1235, 314), Vector2(1280, 314), Vector2(1281, 317), Vector2(1428, 317), Vector2(1429, 314), Vector2(1438, 314),
	Vector2(1439, 296), Vector2(1441, 293), Vector2(1486, 293), Vector2(1488, 296), Vector2(1489, 313), Vector2(1494, 314), Vector2(1495, 317), Vector2(1808, 317), Vector2(1809, 314),
	Vector2(1814, 314), Vector2(1814, 296), Vector2(1816, 293), Vector2(1862, 293), Vector2(1864, 296), Vector2(1865, 314), Vector2(1868, 314), Vector2(1869, 317), Vector2(1880, 317),
	Vector2(1881, 314), Vector2(1897, 314), Vector2(1903, 308), Vector2(1907, 307), Vector2(1908, 303), Vector2(1914, 303), Vector2(1915, 301), Vector2(1920, 299),]
const WATER := 290.0          # the waterline of the ship; the milk runs from here to the wall
const WALL := 317.0           # the top of the quay wall
const CONT_A := 772.0         # the containers, in painting x (the mirror ends at 1148): fog and ship stay behind them
const CONT_B := 1148.0
const SPEED := 1.8            # px per tick of the ship
const DEPTH := 0.85           # how much the ship and the curls follow the camera
const PASS := 760             # ticks from the horn until the fog has closed over the ship
const SLAP := 600             # ticks from the horn until its wave slaps the wall in the middle of the screen: the sound is on it
const LEAN := 0.2             # the wave comes a little aslant: ticks later for each px along the way of the ship
const FLY := 130              # ticks of a gull's flight in or out
const SKY_Y: Array[float] = [0.0, 110.0, 200.0, 262.0, 290.0, 317.0]
const SKY_C: Array[Color] = [Color(0.76, 0.77, 0.8), Color(0.82, 0.82, 0.84), Color(0.9, 0.87, 0.78), Color(0.93, 0.91, 0.86),
	Color(0.84, 0.85, 0.85), Color(0.77, 0.78, 0.8)]
## Where the water shows between the posts and the ropes (painting x, from - to): ripples and the wave stop at the rest.
const OPEN_WATER: Array[Vector2] = [Vector2(40, 52), Vector2(112, 426), Vector2(492, 640), Vector2(1280, 1428), Vector2(1494, 1808),
	Vector2(1868, 1880)]
## The tops of the two iron posts, where the gull sits.
const POSTS: Array[Vector2] = [Vector2(81, 294), Vector2(457, 294)]
## Drops on the lower rim of the coiled ropes.
const DROPS: Array[Vector3] = [Vector3(664, 327, 343), Vector3(683, 333, 345), Vector3(709, 337, 346), Vector3(738, 335, 346),
	Vector3(757, 327, 343), Vector3(9, 327, 344), Vector3(27, 321, 343)]
## The orange lights on the wet street (x, y, half width, half height), veiled one by one.
const SPOTS: Array[Vector4] = [Vector4(216, 408, 34, 11), Vector4(294, 410, 40, 12), Vector4(300, 428, 22, 11), Vector4(588, 420, 46, 24),
	Vector4(594, 393, 40, 9), Vector4(594, 456, 28, 17), Vector4(600, 483, 22, 9), Vector4(684, 426, 34, 11), Vector4(804, 459, 34, 15),
	Vector4(804, 486, 34, 17), Vector4(810, 417, 40, 32), Vector4(948, 411, 22, 14), Vector4(948, 462, 22, 12)]
## The cranes of the painting, traced as lines: x0, y0, x1, y1, width, which crane.
const CRANES: Array = [
	[350, 153, 578, 153, 7, 0], [444, 158, 444, 258, 6, 0], [516, 158, 516, 258, 6, 0], [444, 202, 516, 202, 3, 0],
	[444, 160, 516, 236, 2, 0], [480, 90, 462, 150, 4, 0], [480, 90, 500, 150, 4, 0], [480, 90, 356, 150, 2, 0],
	[480, 90, 574, 150, 2, 0], [512, 140, 560, 140, 13, 0], [536, 157, 536, 176, 1, 0],
	[214, 193, 355, 193, 6, 1], [270, 196, 270, 262, 5, 1], [327, 196, 327, 262, 5, 1], [270, 226, 327, 226, 3, 1],
	[300, 147, 286, 190, 3, 1], [300, 147, 314, 190, 3, 1], [300, 147, 218, 190, 2, 1], [300, 147, 352, 190, 2, 1],
	[160, 223, 225, 223, 5, 2], [187, 226, 187, 270, 4, 2], [207, 226, 207, 270, 4, 2], [200, 197, 163, 221, 2, 2],
	[200, 197, 223, 221, 2, 2], [200, 197, 194, 221, 3, 2],
	[97, 229, 150, 229, 4, 3], [127, 232, 127, 270, 4, 3], [142, 232, 142, 270, 4, 3], [140, 206, 100, 227, 2, 3],
	[140, 206, 134, 227, 3, 3],
	[685, 185, 766, 185, 5, 4], [747, 188, 747, 256, 5, 4], [765, 188, 765, 256, 5, 4], [762, 145, 690, 183, 2, 4],
	[762, 145, 754, 183, 3, 4]]
const CURTAIN_Y: Array[float] = [150.0, 206.0, 250.0]
## Far fog is the lightest and the slowest; each layer nearer is a little greyer and faster.
const FOG: Array[Color] = [Color(0.99, 0.975, 0.93), Color(0.94, 0.935, 0.92), Color(0.885, 0.89, 0.9)]
const CURTAIN_AMP: Array[float] = [30.0, 22.0, 14.0]
const CURTAIN_PAR: Array[float] = [0.55, 0.75, 0.95]
const CURTAIN_DRIFT: Array[float] = [0.09, -0.18, 0.32]
const CURTAIN_WAVE: Array[float] = [0.0105, 0.016, 0.021]
const THREAD_A: Array[float] = [0.05, 0.07, 0.1]
const THREAD_W: Array[float] = [7.0, 4.5, 2.2]
const WIDTHS: Array[int] = [1, 2, 3, 4, 5, 6, 7, 13]
## The hull, in px behind the stem: how far, the deck (y), the keel line (y). It ends in a stern with an overhang.
const HULL: Array[Vector3] = [Vector3(0, 160, 164), Vector3(5, 161, 196), Vector3(12, 162, 226), Vector3(22, 164, 254), Vector3(36, 167, 278),
	Vector3(50, 170, 290), Vector3(90, 178, 290), Vector3(150, 186, 290), Vector3(260, 190, 290), Vector3(420, 190, 290), Vector3(560, 189, 290),
	Vector3(690, 186, 290), Vector3(720, 184, 286), Vector3(742, 183, 262), Vector3(756, 182, 232)]
## What stands on the deck: from, to (px behind the stem), top, foot. The cargo, the tall bridge in two steps and its wing, the funnel.
const DECK: Array[Vector4] = [Vector4(112, 164, 160, 190), Vector4(168, 220, 146, 192), Vector4(226, 278, 146, 192), Vector4(284, 336, 158, 192),
	Vector4(342, 394, 138, 192), Vector4(400, 452, 150, 192), Vector4(492, 604, 116, 192), Vector4(510, 588, 88, 122), Vector4(482, 520, 98, 106),
	Vector4(622, 662, 72, 190)]
## The lit windows: px behind the stem, y.
const WINDOWS: Array[Vector2] = [Vector2(516, 98), Vector2(532, 98), Vector2(548, 98), Vector2(564, 98), Vector2(506, 140), Vector2(540, 140),
	Vector2(574, 140), Vector2(523, 164), Vector2(590, 164), Vector2(738, 196)]
const MAST_U := 84.0

func info() -> Dictionary:
	return {"kind": "weather", "title": "Fog in the harbour", "city": "santos", "seconds": 20}

func start() -> void:
	s.horn = -100000     # the tick of the last horn: the ship's clock
	s.next = 48          # the next horn
	s.dir = 1            # the ship goes right (1) or left (-1)
	s.lap = 200          # the next small wave against the wall
	s.g0 = 300           # the next gull leaves the white at this tick
	s.post = 1           # on which post it will sit
	s.from = -1          # it comes from the left (-1) or the right (1)
	s.stay = 300         # ticks on the post
	s.face = 1           # where it looks while it sits: 1 right, -1 left
	s.look = 0           # the tick of its next look round

func tick(_inputs: Array) -> void:
	var now: int = s.t
	if now == s.next:
		s.horn = now
		s.dir = rand_int(0, 1) * 2 - 1
		s.next = now + rand_int(720, 900)
		play("horn")
	if now == s.horn + SLAP:
		play("slap")
	if now == s.lap:
		s.lap = now + rand_int(160, 340)
		play("lap")
	# the gull: out of the white, on the post, back into the white
	var g0: int = s.g0
	var stay: int = s.stay
	if now == g0:
		s.post = 1 if rand_int(0, 9) < 7 else 0
		s.from = rand_int(0, 1) * 2 - 1
		s.stay = rand_int(240, 380)
		s.face = -s.from
	elif now == g0 + FLY:
		s.look = now + rand_int(40, 80)
		play("gull")
	elif now == s.look and now < g0 + FLY + stay - 30:
		s.face = -int(s.face)
		s.look = now + rand_int(45, 95)
		if rand_int(0, 2) == 0:
			play("gull")
	elif now == g0 + FLY + stay:
		play("gull")
	elif now == g0 + 2 * FLY + stay:
		s.g0 = now + rand_int(200, 420)

# ---------------------------------------------------------------- places

## A screen x for a painting x of the original (0 to 960) or of its mirror (960 to 1920).
func _sx(px: float) -> float:
	return px - view_x

## The bottom of the fog along the screen: the top of the quay, the posts, the ropes and the containers.
func _profile() -> PackedVector2Array:
	var out := PackedVector2Array()
	var last := EDGE[0]
	for i in range(1, EDGE.size()):
		var p := EDGE[i]
		var a := Vector2(last.x - view_x, last.y)
		var b := Vector2(p.x - view_x, p.y)
		last = p
		if b.x < 0.0 or a.x > Kit.W:
			continue
		if a.x < 0.0:
			a = Vector2(0.0, lerpf(a.y, b.y, (0.0 - a.x) / maxf(b.x - a.x, 0.001)))
		if b.x > Kit.W:
			b = Vector2(Kit.W, lerpf(a.y, b.y, (Kit.W - a.x) / maxf(b.x - a.x, 0.001)))
		if out.is_empty():
			out.append(a)
		out.append(b)
	return out

func _bottom(sp: PackedVector2Array, x: float) -> float:
	for i in range(1, sp.size()):
		if sp[i].x >= x:
			var a := sp[i - 1]
			var b := sp[i]
			return lerpf(a.y, b.y, clampf((x - a.x) / maxf(b.x - a.x, 0.001), 0.0, 1.0))
	return sp[sp.size() - 1].y

## The parts of the screen not hidden by the containers.
func _free() -> Array[Vector2]:
	var a := CONT_A - view_x
	var b := CONT_B - view_x
	var out: Array[Vector2] = []
	if a > 0.0:
		out.append(Vector2(0.0, minf(a, Kit.W)))
	if b < Kit.W:
		out.append(Vector2(maxf(b, 0.0), Kit.W))
	return out

func _behind_boxes(x0: float, x1: float) -> bool:
	return x1 > CONT_A - view_x and x0 < CONT_B - view_x

## A smooth wandering number from 0 to 1.
func _wander(x: float, n: int) -> float:
	var i := int(floor(x))
	var f := x - i
	return lerpf(Kit.noise(n + i), Kit.noise(n + i + 1), f * f * (3.0 - 2.0 * f))

# ---------------------------------------------------------------- the white

func _quad(c: CanvasItem, x0: float, x1: float, top: float, b0: float, b1: float, ct: Color, c0: Color, c1: Color) -> void:
	if x1 - x0 < 0.01:
		return
	c.draw_primitive(PackedVector2Array([Vector2(x0, top), Vector2(x1, top), Vector2(x1, b1), Vector2(x0, b0)]),
		PackedColorArray([ct, ct, c1, c0]), PackedVector2Array())

## A tile with upright sides: the left one from a.y down to a.z, the right one from b.y to b.z (a.x and b.x are their places), each
## corner with its own colour, so an edge can fade to nothing. It is cut where the containers stand.
func _tile(c: CanvasItem, a: Vector3, b: Vector3, a_top: Color, a_low: Color, b_top: Color, b_low: Color) -> void:
	if a.x > b.x:
		_tile(c, b, a, b_top, b_low, a_top, a_low)
		return
	if a.x > Kit.W or b.x < 0.0:
		return
	var left := CONT_A - view_x
	var right := CONT_B - view_x
	if b.x <= left or a.x >= right:                    # nothing to cut: the usual case
		c.draw_primitive(PackedVector2Array([Vector2(a.x, a.y), Vector2(b.x, b.y), Vector2(b.x, b.z), Vector2(a.x, a.z)]),
			PackedColorArray([a_top, b_top, b_low, a_low]), PackedVector2Array())
		return
	for k in 2:
		var x0 := a.x if k == 0 else maxf(a.x, right)
		var x1 := minf(b.x, left) if k == 0 else b.x
		if x1 - x0 < 0.05:
			continue
		var u := (x0 - a.x) / (b.x - a.x)
		var v := (x1 - a.x) / (b.x - a.x)
		c.draw_primitive(PackedVector2Array([Vector2(x0, lerpf(a.y, b.y, u)), Vector2(x1, lerpf(a.y, b.y, v)), Vector2(x1, lerpf(a.z, b.z, v)), Vector2(x0, lerpf(a.z, b.z, u))]),
			PackedColorArray([a_top.lerp(b_top, u), a_top.lerp(b_top, v), a_low.lerp(b_low, v), a_low.lerp(b_low, u)]), PackedVector2Array())

## How much fog a place may take: none on the containers and none below the water, with a soft passage.
func _room(at: Vector2) -> float:
	var low := 1.0 - Kit.span(at.y, WATER - 14.0, WATER + 8.0)
	if at.y < 96.0:
		return low
	var x := at.x + view_x
	var away := maxf(CONT_A - x, x - CONT_B)
	return low * maxf(Kit.span(away, 0.0, 46.0), 1.0 - Kit.span(at.y, 96.0, 126.0))

## A soft lump of fog: full in the middle, nothing at the rim. This is what the fog is made of.
## street: it lies on the wet street, not in the air over the water.
func _lump(c: CanvasItem, at: Vector2, rx: float, ry: float, col: Color, street := false) -> void:
	if at.x + rx < 0.0 or at.x - rx > Kit.W or col.a < 0.004:
		return
	var n := 8 if light or street or rx < 40.0 else 12
	var open := street or at.y + ry * 0.5 < WATER - 14.0 and (at.y + ry * 0.5 < 96.0 or at.x + rx * 0.5 < CONT_A - 46.0 - view_x or at.x - rx * 0.5 > CONT_B + 46.0 - view_x)
	var fair := Color(col, col.a * 0.5)
	var none := PackedVector2Array()
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	var tone := PackedColorArray()
	for i in n + 1:
		var d := Vector2.from_angle(TAU * i / n)
		var p := at + Vector2(d.x * rx, d.y * ry) * 0.5
		inner.append(p)
		outer.append(at + Vector2(d.x * rx, d.y * ry))
		tone.append(fair if open else Color(col, col.a * 0.5 * _room(p)))
	var heart := col if open else Color(col, col.a * _room(at))
	var rim := Color(col, 0.0)
	for i in range(0, n, 2):
		c.draw_primitive(PackedVector2Array([at, inner[i], inner[i + 1], inner[i + 2]]), PackedColorArray([heart, tone[i], tone[i + 1], tone[i + 2]]), none)
	for i in n:
		c.draw_primitive(PackedVector2Array([inner[i], outer[i], outer[i + 1], inner[i + 1]]), PackedColorArray([tone[i], rim, rim, tone[i + 1]]), none)

## The pale sky, opaque down to the top of the quay: no purple and no bolt is left anywhere.
func _sky(c: CanvasItem, sp: PackedVector2Array) -> void:
	for b in SKY_Y.size() - 1:
		var ya := SKY_Y[b]
		var yb := SKY_Y[b + 1]
		var ca := SKY_C[b]
		var cb := SKY_C[b + 1]
		var run := -1.0e9
		for i in range(1, sp.size()):
			var p := sp[i - 1]
			var q := sp[i]
			if p.y >= yb and q.y >= yb:
				if run < -1.0e8:
					run = p.x
				continue
			if run > -1.0e8:
				_quad(c, run, p.x, ya, yb, yb, ca, cb, cb)
				run = -1.0e9
			if p.y <= ya and q.y <= ya:
				continue
			var pb := clampf(p.y, ya, yb)
			var qb := clampf(q.y, ya, yb)
			_quad(c, p.x, q.x, ya, pb, qb, ca, ca.lerp(cb, (pb - ya) / (yb - ya)), ca.lerp(cb, (qb - ya) / (yb - ya)))
		if run > -1.0e8:
			_quad(c, run, sp[sp.size() - 1].x, ya, yb, yb, ca, cb, cb)
	# the sun, low and lost in the white: a warm place that drifts slowly with the camera
	var sun := Vector2(300.0 - view_x * 0.45, 205.0)
	_lump(c, sun, 330.0, 150.0, Color(1.0, 0.88, 0.58, 0.32))
	if not light:
		_lump(c, sun, 130.0, 66.0, Color(1.0, 0.93, 0.72, 0.3))
	# long thin wisps high up, drifting
	var t: float = s.t
	for i in (2 if light else 6):
		var rx := 130.0 + 150.0 * Kit.noise(i + 520)
		var ry := 6.0 + 5.0 * Kit.noise(i + 530)
		var x := fposmod(Kit.noise(i + 500) * 1500.0 + t * (0.06 + 0.1 * Kit.noise(i + 510)) - view_x * 0.4, 1500.0) - 270.0
		var y := 24.0 + 58.0 * Kit.noise(i + 540) + sin(t * 0.004 + i) * 4.0
		_lump(c, Vector2(x, y + ry * 1.6), rx * 1.2, ry * 2.6, Color(0.6, 0.6, 0.65, 0.16))
		_lump(c, Vector2(x, y), rx * 1.3, ry * 2.4, Color(1.0, 1.0, 0.98, 0.34))

## The top line of a curtain at screen x: slow billows that drift and change shape.
func _top(k: int, x: float) -> float:
	var t: float = s.t
	var base: float = CURTAIN_Y[k]
	var amp: float = CURTAIN_AMP[k]
	var par: float = CURTAIN_PAR[k]
	var drift: float = CURTAIN_DRIFT[k]
	var wave: float = CURTAIN_WAVE[k]
	var w := x + view_x * par + t * drift
	var bumps := pow(absf(sin(w * wave + t * 0.0021 * (k + 1))), 0.6)
	var slow := _wander(w * 0.004 + t * 0.0013, 900 + k * 50) - 0.5
	return base - amp * bumps - amp * 1.6 * slow + amp * 0.35 * sin(w * 0.041 - t * 0.006)

## How far the fog has parted ahead of the stem (px down), for the middle and near curtains.
func _part(x: float) -> float:
	var a: float = s.t - s.horn
	if a < 0.0 or a > PASS:
		return 0.0
	var d: float = s.dir
	var ahead := (x - _bow_x()) * d
	var open := Kit.span(a, 140, 300) * (1.0 - Kit.span(a, 520, PASS))
	return open * 70.0 * exp(-pow((ahead - 90.0) / 150.0, 2.0)) + open * 35.0 * Kit.span(-ahead, 0, 60) * (1.0 - Kit.span(-ahead, 60, 400))

## One layer of the fog: it thickens slowly from nothing at its top and thins out on the water; wide lumps roll along the top.
func _curtain(c: CanvasItem, k: int, thick: float) -> void:
	var step := 48.0 if light else 24.0
	var col := FOG[k]
	var none := Color(col, 0.0)
	var half := Color(col, thick * 0.55)
	var full := Color(col, thick)
	var x := 0.0
	var y0 := _top(k, 0.0) + (_part(0.0) if k > 0 else 0.0)
	while x < Kit.W:
		var y1 := _top(k, x + step) + (_part(x + step) if k > 0 else 0.0)
		var a := minf(y0, WATER - 60.0)
		var b := minf(y1, WATER - 60.0)
		var a2 := lerpf(a, WATER - 12.0, 0.45)
		var b2 := lerpf(b, WATER - 12.0, 0.45)
		_tile(c, Vector3(x, a, a2), Vector3(x + step, b, b2), none, half, none, half)
		_tile(c, Vector3(x, a2, WATER - 12.0), Vector3(x + step, b2, WATER - 12.0), half, full, half, full)
		_tile(c, Vector3(x, WATER - 12.0, WATER + 10.0), Vector3(x + step, WATER - 12.0, WATER + 10.0), full, none, full, none)
		x += step
		y0 = y1
	var t: float = s.t
	var n := 5 if light else 9
	for i in n:                    # each lump has its own size and its own slow breath
		var id := k * 40 + i
		var rx := 110.0 + 120.0 * Kit.noise(id + 200)
		var far := 1500.0
		var lx := fposmod((i + 0.7 * Kit.noise(id + 210)) * far / n - view_x * CURTAIN_PAR[k] - t * CURTAIN_DRIFT[k] * (0.8 + 0.4 * Kit.noise(id + 220)), far) - 270.0
		var breath := sin(t * (0.006 + 0.005 * Kit.noise(id + 230)) + id * 2.1)
		var ly := CURTAIN_Y[k] + CURTAIN_AMP[k] * (0.2 + 1.3 * (Kit.noise(id + 240) - 0.5)) + 5.0 * breath + (_part(lx) * 0.8 if k > 0 else 0.0)
		_lump(c, Vector2(lx, ly), rx * (1.0 + 0.06 * breath), rx * (0.3 + 0.1 * Kit.noise(id + 250)), Color(col, thick * (0.75 + 0.2 * breath)))

## How much the ship covers what is behind it at screen x: the port must not show through her.
func _hidden(x: float) -> float:
	var a: float = s.t - s.horn
	if a < 0.0 or a > PASS:
		return 0.0
	var u: float = (_bow_x() - x) * s.dir
	return 0.95 * _shade().y * Kit.span(u, -30.0, 20.0) * (1.0 - Kit.span(u, 750.0, 800.0))

## The cranes and the chimney of the port, grey in the white. Each crane shows for a few seconds now and then.
func _shapes(c: CanvasItem) -> void:
	var t: float = s.t
	var seen := PackedFloat32Array()
	for k in 6:
		var v := Kit.ease_io(Kit.span(_wander(t * 0.0045 + k * 7.3, 400 + k * 31), 0.45, 0.85))
		seen.append(0.03 + 0.36 * v)
	for wi in WIDTHS:
		var lines := PackedVector2Array()
		var tones := PackedColorArray()
		for e: Array in CRANES:
			if int(e[4]) != wi:
				continue
			var a: float = seen[int(e[5])]
			var col := Color(0.47, 0.46, 0.49, a)
			for m in 2:
				var x0: float = e[0]
				var x1: float = e[2]
				if m == 1:
					x0 = 1920.0 - x0
					x1 = 1920.0 - x1
				x0 -= view_x
				x1 -= view_x
				col.a = a * (1.0 - _hidden((x0 + x1) * 0.5))
				if maxf(x0, x1) < -10.0 or minf(x0, x1) > 970.0:
					continue
				if e[0] == e[2] and float(e[3]) - float(e[1]) > 30.0:      # a leg goes down into the fog and is lost there
					if x0 > CONT_B - view_x or x0 < CONT_A - view_x:
						c.draw_polyline_colors(PackedVector2Array([Vector2(x0, float(e[1])), Vector2(x0, float(e[3]))]), PackedColorArray([col, Color(col, 0.0)]), wi * 1.5 + 1.5)
					continue
				lines.append(Vector2(x0, float(e[1])))
				lines.append(Vector2(x1, float(e[3])))
				tones.append(col)
		if lines.size() > 1:
			c.draw_multiline_colors(lines, tones, wi * 1.5 + 1.5)
	# a far chimney with a thread of smoke
	var a5: float = seen[5]
	for m in 2:
		var x := (640.0 if m == 0 else 1280.0) - view_x
		if x < -30.0 or x > 990.0 or _behind_boxes(x - 10.0, x + 10.0):
			continue
		a5 = seen[5] * (1.0 - _hidden(x))
		var col := Color(0.44, 0.42, 0.43, a5 * 0.9)
		var lost := Color(col, 0.0)
		c.draw_primitive(PackedVector2Array([Vector2(x - 5, 132), Vector2(x + 5, 132), Vector2(x + 9, 272), Vector2(x - 9, 272)]), PackedColorArray([col, col, lost, lost]), PackedVector2Array())
		c.draw_line(Vector2(x - 6, 146), Vector2(x + 6, 146), Color(0.5, 0.45, 0.42, a5 * 0.8), 4.0)
		if not light:
			for j in 6:
				var u := fposmod(t * 0.0025 + j / 6.0, 1.0)
				var p := Vector2(x + 70.0 * u + 10.0 * sin(t * 0.01 + j), 128.0 - 60.0 * u)
				_lump(c, p, 9.0 + 26.0 * u, 7.0 + 18.0 * u, Color(0.55, 0.53, 0.54, a5 * 0.9 * (1.0 - u)))

# ---------------------------------------------------------------- the ship

## The screen x of the stem at deck height.
func _bow_x() -> float:
	var a: float = s.t - s.horn
	var d: float = s.dir
	return 684.0 - d * 600.0 + d * SPEED * a - view_x * DEPTH

## The colour of the ship at height y: it is lost in the fog from below.
func _low(col: Color, y: float) -> Color:
	return Color(col, col.a * (1.0 - 0.86 * Kit.span(y, 176.0, WATER)))

## The body of the ship: dark above, lost in the fog below, and no hard line round it. It is drawn in upright tiles.
func _body(c: CanvasItem, col: Color, soft: float) -> void:
	var d: float = s.dir
	var bow := _bow_x()
	var none := Color(col, 0.0)
	for i in range(1, HULL.size()):
		var p := HULL[i - 1]
		var q := HULL[i]
		var a := Vector3(bow - d * p.x, p.y, p.z)
		var b := Vector3(bow - d * q.x, q.y, q.z)
		_tile(c, a, b, col, _low(col, p.z), col, _low(col, q.z))
		_tile(c, Vector3(a.x, a.y - soft, a.y), Vector3(b.x, b.y - soft, b.y), none, col, none, col)
		if q.x <= 50.0:            # the raked stem is soft too
			_tile(c, Vector3(a.x, a.z, a.z + soft), Vector3(b.x, b.z, b.z + soft), _low(col, p.z), none, _low(col, q.z), none)
	var last := HULL[-1]
	var end := bow - d * last.x
	_tile(c, Vector3(end, last.y, last.z), Vector3(end - d * soft, last.y, last.z), col, _low(col, last.z), none, none)
	for k in DECK.size():
		var o := DECK[k]
		var rake := 7.0 if k == DECK.size() - 1 else 0.0           # the funnel is higher in front
		var x0 := bow - d * o.x
		var x1 := bow - d * o.y
		var foot := Color(col, col.a * 0.25)
		_tile(c, Vector3(x0, o.z, o.w), Vector3(x1, o.z + rake, o.w), col, foot, col, foot)
		_tile(c, Vector3(x0, o.z - soft, o.z), Vector3(x1, o.z + rake - soft, o.z + rake), none, col, none, col)
		_tile(c, Vector3(x0 + d * soft, o.z, o.w), Vector3(x0, o.z, o.w), none, none, col, foot)
		_tile(c, Vector3(x1, o.z + rake, o.w), Vector3(x1 - d * soft, o.z + rake, o.w), col, foot, none, none)
		_tile(c, Vector3(x0 + d * soft, o.z - soft, o.z), Vector3(x0, o.z - soft, o.z), none, none, none, col)
		_tile(c, Vector3(x1, o.z + rake - soft, o.z + rake), Vector3(x1 - d * soft, o.z + rake - soft, o.z + rake), none, col, none, none)

## 0 to 1: the soft shadow, the hard wall, the light at the mast.
func _shade() -> Vector3:
	var a: float = s.t - s.horn
	var gone := 1.0 - Kit.ease_io(Kit.span(a, 520, PASS))
	var soft := Kit.ease_io(Kit.span(a, 60, 260)) * gone
	var hard := Kit.ease_io(Kit.span(a, 200, 400)) * gone
	var lamp := Kit.ease_io(Kit.span(a, 28, 110)) * (1.0 - Kit.span(a, 560, PASS - 40))
	return Vector3(soft, hard, lamp)

func _ship(c: CanvasItem) -> void:
	var a: float = s.t - s.horn
	if a < 0.0 or a > PASS:
		return
	var sh := _shade()
	var d: float = s.dir
	var bow := _bow_x()
	var body := Color(0.36, 0.39, 0.47)
	if sh.x > 0.0 and sh.y < 1.0:              # first a vast soft shadow
		var dim := Color(body, 0.42 * sh.x * (1.0 - 0.7 * sh.y))
		for j in 7:
			_lump(c, Vector2(bow - d * (70.0 + 108.0 * j), 212.0 - 12.0 * (j % 2)), 130.0, 62.0, dim)
		_lump(c, Vector2(bow - d * 560.0, 140.0), 110.0, 78.0, dim)
	if sh.y > 0.0:                             # then a ship
		_body(c, Color(body, 0.6 * sh.y), 5.0 if not light else 7.0)
		var band := Color(0.62, 0.36, 0.3, 0.5 * sh.y)                       # the painted band of the funnel
		_tile(c, Vector3(bow - d * 622.0, 84, 98), Vector3(bow - d * 662.0, 90, 104), band, band, band, band)
		if not light:                          # its smoke, blown back
			for j in 6:
				var u := fposmod(s.t * 0.004 + j / 6.0, 1.0)
				_lump(c, Vector2(bow - d * (642.0 + 150.0 * u), 68.0 - 44.0 * u + 4.0 * sin(s.t * 0.02 + j)), 18.0 + 60.0 * u, 12.0 + 26.0 * u, Color(0.5, 0.5, 0.55, 0.42 * sh.y * (1.0 - u) * Kit.span(u, 0.0, 0.12)))
		# a faint reflection in the milk, broken by the ripples
		var lines := PackedVector2Array()
		for j in 4:
			var wob := sin(s.t * 0.05 + j * 1.7) * 6.0
			var x0 := bow - d * (50.0 + j * 9.0) + wob
			var x1 := bow - d * (720.0 - j * 16.0) + wob
			_water_line(lines, minf(x0, x1), maxf(x0, x1), WATER + 3.0 + j * 5.0)
		if lines.size() > 1:
			c.draw_multiline(lines, Color(body, 0.12 * sh.y), 3.0)
		# white water at the stem
		var foot := bow - d * 46.0
		_lump(c, Vector2(foot - d * 24.0, WATER - 12.0), 70.0, 20.0, Color(1.0, 1.0, 1.0, 0.9 * sh.y))
		var foam := PackedVector2Array()
		var sway := sin(s.t * 0.11) * 3.0
		for j in 3:
			var near := foot + d * (3.0 - j)
			var far := foot - d * (40.0 + 35.0 * j + sway)
			_water_line(foam, minf(near, far), maxf(near, far), WATER + 1.5 + j * 3.5)
		if foam.size() > 1:
			c.draw_multiline(foam, Color(1.0, 1.0, 1.0, 0.6 * sh.y), 2.0)
	# the mast and its light: the first thing you see
	var mx := bow - d * MAST_U
	if sh.y > 0.0 and not _behind_boxes(mx - 2.0, mx + 2.0):
		c.draw_polyline_colors(PackedVector2Array([Vector2(mx, 92.0), Vector2(mx, 180.0)]), PackedColorArray([Color(body, 0.3 * sh.y), Color(body, 0.6 * sh.y)]), 3.0)
	if sh.z > 0.0:
		_glow(c, Vector2(mx, 88.0), 62.0, Color(1.0, 0.94, 0.74, sh.z))
		_glow(c, Vector2(bow - d * 22.0, 178.0), 26.0, Color(Color(0.45, 0.95, 0.62) if d > 0.0 else Color(1.0, 0.42, 0.36), 0.8 * sh.z))
	if sh.y > 0.0:
		for w in WINDOWS:
			var x := bow - d * w.x
			_glow(c, Vector2(x, w.y), 15.0, Color(1.0, 0.85, 0.52, 0.85 * sh.y))

## A light in the fog: a small bright heart and a wide soft halo.
func _glow(c: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	if at.x < -r or at.x > Kit.W + r or _behind_boxes(at.x - 4.0, at.x + 4.0) and at.y > 96.0:
		return
	if r > 20.0 or not light:
		_lump(c, at, r, r, Color(col, col.a * 0.7))
	c.draw_circle(at, maxf(r * 0.085, 2.0), Color(col.lightened(0.5), col.a))

## Slow curls where the fog closes behind the ship.
func _curls(c: CanvasItem) -> void:
	var a: float = s.t - s.horn
	if light or a < 0.0 or a > PASS + 340:
		return
	var d: float = s.dir
	var t: float = s.t
	for k in 12:
		var start := (60.0 + k * 105.0 + 170.0) / SPEED
		var age := a - start
		if age < 0.0 or age > 330.0:
			continue
		var u := age / 330.0
		var low := k % 3 == 2
		var r := (14.0 + 16.0 * Kit.ease_out(u)) if low else (18.0 + 38.0 * Kit.ease_out(u))
		var x := 684.0 - d * 600.0 + d * (60.0 + k * 105.0) - view_x * DEPTH + d * 0.12 * age
		var y := (262.0 - 8.0 * u) if low else (132.0 + 30.0 * Kit.noise(k + 70) - 22.0 * u)
		if x < -r or x > Kit.W + r or (_behind_boxes(x - r, x + r) and y + r > 105.0):
			continue
		var al := Kit.swell(u) * (1.0 - Kit.span(a, PASS - 60, PASS + 340))
		var spin := d * (age * 0.018 + k)
		var white := Color(0.99, 0.98, 0.95)
		var mid := Vector2(x, y)
		for j in 3:
			var p := mid + Vector2(r * 0.55, 0).rotated(spin + j * TAU / 3.0)
			_lump(c, p, r * (1.2 + 0.2 * j), r * (0.8 + 0.15 * j), Color(white, 0.42 * al))

# ---------------------------------------------------------------- the water

## Adds a line on the milk from x0 to x1 (screen), only where the water shows between the posts and ropes.
func _water_line(out: PackedVector2Array, x0: float, x1: float, y: float) -> void:
	for w in OPEN_WATER:
		var a := maxf(x0, maxf(w.x - view_x, 0.0))
		var b := minf(x1, minf(w.y - view_x, Kit.W))
		if b - a > 1.0:
			out.append(Vector2(a, y))
			out.append(Vector2(b, y))

func _water(c: CanvasItem) -> void:
	var t: float = s.t
	var light_lines := PackedVector2Array()
	var dark_lines := PackedVector2Array()
	for j in (4 if light else 7):
		var y := 294.0 + j * 3.3
		for k in 5:
			var n := j * 13 + k
			var x := fposmod(Kit.noise(n) * 1400.0 + t * (0.05 + 0.04 * Kit.noise(n + 7)) * (1.0 if j % 2 == 0 else -1.0) - view_x, 1400.0) - 220.0
			var long := 60.0 + 120.0 * Kit.noise(n + 3)
			if k % 2 == 0:
				_water_line(light_lines, x, x + long, y)
			else:
				_water_line(dark_lines, x, x + long, y)
	if light_lines.size() > 1:
		c.draw_multiline(light_lines, Color(1.0, 1.0, 0.98, 0.5), 1.0)
	if dark_lines.size() > 1:
		c.draw_multiline(dark_lines, Color(0.55, 0.57, 0.62, 0.3), 1.0)
	# the wave of the ship: it leaves the hull when the stem passes, and slaps the wall a few seconds later
	var a: float = s.t - s.horn
	if a < 0.0 or a > PASS + 400:
		return
	var d: float = s.dir
	var crest := PackedVector2Array()
	var trough := PackedVector2Array()
	var spray := PackedVector2Array()
	var step := 24.0 if light else 12.0
	var x := 0.0
	while x < Kit.W:
		var mid := x + step * 0.5
		var since := a - (SLAP - 170.0) - d * (mid - 480.0) * LEAN        # 170 when it slaps the wall here: at SLAP in the middle
		if since > 0.0 and since < 170.0:
			var y := WATER + 3.0 + (WALL - WATER - 5.0) * Kit.ease_io(since / 170.0)
			var lift := sin(mid * 0.05) * 0.8
			_water_line(crest, x, x + step, y + lift)
			_water_line(trough, x, x + step, y - 2.5 + lift)
		elif since >= 170.0 and since < 230.0 and not light:
			var u := (since - 170.0) / 60.0
			for k in 2:
				var n := int(x) * 7 + k
				var bx := x + step * Kit.noise(n)
				var by := WALL - 2.0 - 16.0 * (0.6 + 0.6 * Kit.noise(n + 1)) * 4.0 * u * (1.0 - u)
				if _water_free(bx):
					spray.append(Vector2(bx, by))
					spray.append(Vector2(bx, by + 2.2))
		x += step
	if trough.size() > 1:
		c.draw_multiline(trough, Color(0.5, 0.52, 0.58, 0.45 * Kit.span(a, SLAP - 170.0, SLAP - 110.0)), 2.0)
	if crest.size() > 1:
		c.draw_multiline(crest, Color(1.0, 1.0, 1.0, 0.85 * Kit.span(a, SLAP - 170.0, SLAP - 110.0)), 2.0)
	if spray.size() > 1:
		c.draw_multiline(spray, Color(1.0, 1.0, 1.0, 0.9), 2.2)

func _water_free(x: float) -> bool:
	for w in OPEN_WATER:
		if x > w.x - view_x and x < w.y - view_x:
			return true
	return false

# ---------------------------------------------------------------- the quay and the street

func _veil(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, Kit.W, Kit.H), Color(0.84, 0.84, 0.86, 0.2))
	c.draw_rect(Rect2(0, 336, Kit.W, 38), Color(0.82, 0.82, 0.86, 0.22))          # the wet quay, full of orange light
	var box := Vector2(maxf(CONT_A - view_x, 0.0), minf(CONT_B - view_x, Kit.W))      # haze on the containers, so the fighters stand out
	if box.y > box.x:
		c.draw_rect(Rect2(box.x, 100, box.y - box.x, 252), Color(0.86, 0.86, 0.88, 0.2))
	var pale := Color(0.8, 0.8, 0.85, 0.5)
	for p in SPOTS:
		for m in 2:
			var x := (p.x if m == 0 else 1920.0 - p.x) - view_x
			if x < -p.z or x > Kit.W + p.z:
				continue
			_lump(c, Vector2(x, p.y), p.z * 1.35, minf(p.w, p.z * 0.32) * 1.5, pale, true)

func _drops(c: CanvasItem) -> void:
	var t: float = s.t
	for i in DROPS.size():
		var p := DROPS[i]
		for m in 2:
			var x := (p.x if m == 0 else 1920.0 - p.x) - view_x
			if x < -5.0 or x > Kit.W + 5.0:
				continue
			var whole := 110.0 + 70.0 * Kit.noise(i + 30)
			var age := fposmod(t + Kit.noise(i + 40) * 300.0, whole)
			var grow := 70.0
			var col := Color(0.95, 0.97, 1.0, 0.9)
			if age < grow:
				c.draw_circle(Vector2(x, p.y + 1.0 + age / grow * 1.5), 0.8 + 1.4 * age / grow, col)
			elif age < grow + 7.0:
				var u := (age - grow) / 7.0
				c.draw_circle(Vector2(x, lerpf(p.y + 2.5, p.z, u * u)), 1.8, col)
			elif age < grow + 20.0 and not light:
				var u := (age - grow - 7.0) / 13.0
				c.draw_set_transform(Vector2(x, p.z), 0.0, Vector2(1.0, 0.3))
				c.draw_arc(Vector2.ZERO, 2.0 + 6.0 * u, 0.0, TAU, 10, Color(0.95, 0.97, 1.0, 0.6 * (1.0 - u)), 1.4)
				c.draw_set_transform(Vector2.ZERO)

## Thin threads of mist that lie on the street.
func _threads(c: CanvasItem, from: int, many: int, y0: float, y1: float) -> void:
	var t: float = s.t
	for j in 3:
		var lines := PackedVector2Array()
		for i in range(from, from + many):
			var y := y0 + (y1 - y0) * Kit.noise(i + 600) + sin(t * 0.008 + i) * 2.0
			var near := (y - 356.0) / 180.0
			var x := fposmod(Kit.noise(i + 610) * 1500.0 + t * (0.12 + 0.18 * Kit.noise(i + 620)) - view_x * (0.9 + 0.3 * near), 1500.0) - 270.0
			var long := (90.0 + 140.0 * Kit.noise(i + 630)) * (1.0 - 0.3 * j)
			lines.append(Vector2(x - long, y))
			lines.append(Vector2(x + long, y + sin(t * 0.01 + i * 2.0) * 1.5))
		if lines.size() > 1:
			c.draw_multiline(lines, Color(0.96, 0.96, 0.97, THREAD_A[j]), THREAD_W[j])

# ---------------------------------------------------------------- the gull

func _gull(c: CanvasItem) -> void:
	var t: float = s.t
	var g0: float = s.g0
	var stay: float = s.stay
	var age := t - g0
	if age < 0.0 or age > 2.0 * FLY + stay:
		return
	var post := POSTS[int(s.post)]
	var at := Vector2(post.x - view_x, post.y)
	var from: float = s.from
	var face: float = s.face
	if age < FLY:            # out of the white, gliding down to the post
		var u := age / FLY
		var v := Kit.ease_out(u)
		var start := at + Vector2(from * 430.0, -190.0)
		var bend := at + Vector2(from * 150.0, -150.0)
		var p := start.lerp(bend, v).lerp(bend.lerp(at, v), v)
		var flap := sin(age * 0.45) * (1.0 - Kit.span(u, 0.55, 0.8)) + Kit.span(u, 0.8, 1.0) * -0.9
		_flier(c, p, -from, flap, Kit.span(u, 0.0, 0.55), 1.3)
		return
	var off := age - FLY - stay
	if off < 0.0:            # on the post: lands with a small squash, turns to look, bobs
		var land := age - FLY
		var squash := 1.0 - 0.12 * Kit.swell(Kit.span(land, 0, 10))
		var bob := 1.0 - 0.04 * maxf(0.0, sin(t * 0.09)) * Kit.span(land, 20, 40)
		_perch(c, at, face, squash * bob)
		return
	if off < 8.0:            # crouches before it jumps
		_perch(c, at, face, 1.0 - 0.1 * Kit.swell(off / 8.0))
		return
	var u2 := (off - 8.0) / (FLY - 8.0)
	var v2 := Kit.ease_in(u2)
	var away := at + Vector2(face * (60.0 * u2 + 380.0 * v2), -40.0 * u2 - 170.0 * v2)
	_flier(c, away, face, sin(off * 0.5), 1.0 - Kit.span(u2, 0.45, 1.0), 1.3)

func _perch(c: CanvasItem, at: Vector2, face: float, squash: float) -> void:
	Kit.shadow(c, at + Vector2(0, 1), 34.0)
	c.draw_set_transform(at, 0.0, Vector2(-face * 0.72, 0.72 * squash))     # the drawing looks to the left
	Kit.Art.put(c, "beach", "gull", Vector2.ZERO)
	c.draw_set_transform(Vector2.ZERO)

## A gull in flight, seen from the side: white body, grey wings that beat; `seen` 0 is lost in the fog.
func _flier(c: CanvasItem, at: Vector2, face: float, flap: float, seen: float, size: float) -> void:
	if seen <= 0.01:
		return
	var fog := Color(0.92, 0.91, 0.87)
	var alpha := clampf(seen * 1.6, 0.0, 1.0)
	var ink := Color(Color(0.22, 0.2, 0.26).lerp(fog, 1.0 - seen), alpha)
	var white := Color(Color(0.99, 0.99, 0.98).lerp(fog, 1.0 - seen), alpha)
	var grey := Color(Color(0.55, 0.57, 0.66).lerp(fog, 1.0 - seen), alpha)
	var none := PackedVector2Array()
	c.draw_set_transform(at, 0.0, Vector2(face * size, size))
	# the far wing, behind the body: only its upper part shows
	var ff := flap * 0.8
	c.draw_primitive(PackedVector2Array([Vector2(5, -3), Vector2(-5, -3), Vector2(-7, -3.0 - 18.0 * ff)]),
		PackedColorArray([grey.darkened(0.12), grey.darkened(0.12), grey.darkened(0.3)]), none)
	c.draw_set_transform(at, 0.0, Vector2(face * size, size * 0.42))
	c.draw_circle(Vector2.ZERO, 14.5, ink)
	c.draw_circle(Vector2.ZERO, 12.5, white)
	c.draw_set_transform(at, 0.0, Vector2(face * size, size))
	c.draw_circle(Vector2(13, -4), 6.2, ink)
	c.draw_circle(Vector2(13, -4), 4.8, white)
	c.draw_primitive(PackedVector2Array([Vector2(17, -5.5), Vector2(25, -3.5), Vector2(17, -2.5)]),
		PackedColorArray([Color(1.0, 0.72, 0.2, alpha), Color(1.0, 0.72, 0.2, alpha), Color(1.0, 0.72, 0.2, alpha)]), none)
	c.draw_primitive(PackedVector2Array([Vector2(-10, -3), Vector2(-21, -5), Vector2(-20, 2), Vector2(-10, 2)]),
		PackedColorArray([white, white, white, white]), none)
	# the near wing, in front: bent at the elbow, grey with a dark tip
	var wa := Vector2(7, -2)
	var wb := Vector2(-7, -2)
	var wc := Vector2(4, -2.0 - 14.0 * flap)
	var wd := Vector2(-8, -2.0 - 12.0 * flap)
	var we := Vector2(-15, -2.0 - 25.0 * flap)
	c.draw_primitive(PackedVector2Array([wa, wb, wd]), PackedColorArray([grey, grey, grey]), none)
	c.draw_primitive(PackedVector2Array([wa, wd, wc]), PackedColorArray([grey, grey, grey]), none)
	c.draw_primitive(PackedVector2Array([wc, wd, we]), PackedColorArray([grey, grey, ink]), none)
	c.draw_polyline(PackedVector2Array([wa, wc, we, wd, wb]), Color(ink, alpha * 0.7), 1.3)
	c.draw_set_transform(Vector2.ZERO)

# ---------------------------------------------------------------- draw

func draw(c: CanvasItem) -> void:
	var sp := _profile()
	_veil(c)
	_sky(c, sp)
	if light:
		_shapes(c)
		_ship(c)
		_curtain(c, 1, 0.75)
	else:
		_curtain(c, 0, 0.5)
		_shapes(c)
		_curtain(c, 1, 0.42)
		_ship(c)
		_curls(c)
		_curtain(c, 2, 0.6)
	_water(c)
	_drops(c)
	_threads(c, 0, 4 if light else 11, 362.0, 480.0)
	_gull(c)

func draw_front(c: CanvasItem) -> void:
	_threads(c, 40, 2 if light else 4, 494.0, 530.0)

func make_sounds() -> Dictionary:
	# the horn: two low notes a fifth apart, swelling and long, made of many soft overlapping tones; then its echo
	var horn := PackedFloat32Array()
	for k in 12:
		var part := Synth.mix([Synth.tone(110, 109, 0.75, 0.055, "triangle", 0.3), Synth.tone(165, 164, 0.75, 0.03, "sine", 0.3)])
		horn = Synth.after(horn, part, k * 0.19)
	var echo := PackedFloat32Array()
	for k in 7:
		echo = Synth.after(echo, Synth.tone(110, 108, 0.7, 0.018, "triangle", 0.3), k * 0.19)
	horn = Synth.after(horn, echo, 1.9)
	return {
		"horn": horn,
		"slap": Synth.mix([Synth.hiss(0.55, 0.22, 0.75), Synth.tone(150, 70, 0.3, 0.12)]),
		"lap": Synth.hiss(0.9, 0.07, 0.85),
		"gull": Synth.after(Synth.tone(1500, 1080, 0.2, 0.07, "triangle", 0.02), Synth.tone(1380, 880, 0.3, 0.06, "triangle", 0.02), 0.24)}
