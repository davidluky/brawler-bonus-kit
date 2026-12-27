extends "res://kit/piece.gd"
## Everything the conveyor stage paints. Nothing here changes the state.
const BELT_Y := 384.0
const TOP := 50.0
const MID := 480.0
const ENDS := 122.0
const WOOD := Color("e3b069")
const RED := Color("e8263f")
const CLOTH := Color("c9a877")
const BEAN := Color("6b3320")
const RUST := Color("d2562c")
const STEEL := Color("7d86a8")
const YELLOW := Color("ffc02e")

static func _at(c: CanvasItem, p: Vector2, a := 0.0, k := Vector2.ONE) -> void:
	c.draw_set_transform(p, a, k)

static func _home(c: CanvasItem) -> void:
	c.draw_set_transform(Vector2.ZERO)

## The lamps of the sheds shine on the wet quay.
static func wet_light(c: CanvasItem, s: Dictionary) -> void:
	for side in 2:
		var l: Dictionary = s.lamp[side]
		if l.t > 0 and l.kind != "":
			var col := Color("59f58a") if l.kind == "sack" else Color("ff4058")
			var x := 40.0 if side == 0 else 920.0
			for i in 3:
				_at(c, Vector2(x, 412), 0.0, Vector2(1.0, 0.24))
				c.draw_circle(Vector2.ZERO, 60.0 + i * 32.0, Color(col, 0.13))
	_home(c)

## The shared belt drawing stands still, so the rubber that runs and the rollers that turn are painted over it by code.
const ROLLERS := [65.0, 180.0, 294.0, 409.0, 523.0]   # centres of the drawn rollers, in pixels of belt.png

static func belt(c: CanvasItem, s: Dictionary, side: int, jolt: Vector2) -> void:
	var a := 56.0 if side == 0 else MID + ENDS
	var b := MID - ENDS if side == 0 else 904.0   # the shed hides the rest of the belt
	var way := 1.0 if side == 0 else -1.0
	var k := (b - a) / 290.0
	var top := BELT_Y - TOP + jolt.y * 0.4
	var foot := Vector2((a + b) * 0.5, top + 76.5 * k)   # the middle of the rubber is where things stand
	c.draw_rect(Rect2(a + 6, foot.y - 6, b - a - 12, 10), Color(0.08, 0.03, 0.12, 0.36))
	Kit.Art.put(c, "harbour", "belt", foot, Color.WHITE, k)
	# from here on, pixels of belt.png: 580 x 162, the bottom middle on foot
	c.draw_set_transform(foot + Vector2(-145.0 * k, -81.0 * k), 0.0, Vector2(k * 0.5, k * 0.5))
	var rubber := PackedVector2Array([Vector2(44, 5), Vector2(536, 5), Vector2(552, 11), Vector2(561, 19), Vector2(564, 28),
		Vector2(16, 28), Vector2(19, 19), Vector2(28, 11)])
	c.draw_colored_polygon(rubber, Color("47434c"))
	var run := fposmod(float(s.roll) * way * 2.0 / k, 34.0)
	var x := 14.0 + run
	while x < 566.0:   # the seams of the rubber ride along
		if x > 26.0 and x < 556.0:
			c.draw_line(Vector2(x + 7, 6), Vector2(x - 3, 27), Color("1d1a22"), 4)
			c.draw_line(Vector2(x - 2, 25), Vector2(x + 26, 25), Color("8b8794"), 2.5)
			c.draw_line(Vector2(x + 9, 8), Vector2(x + 30, 8), Color("5e5a66"), 2)
		x += 34.0
	c.draw_polyline(PackedVector2Array([Vector2(16, 28), Vector2(19, 19), Vector2(28, 11), Vector2(44, 5), Vector2(536, 5), Vector2(552, 11), Vector2(561, 19), Vector2(564, 28)]), Color("120c18"), 3)
	for rx: float in ROLLERS:   # bolts on each roller go round with the belt
		var q := float(s.roll) * way * 2.0 / (k * 17.5)
		for i in 3:
			var d := Vector2(cos(q + TAU * i / 3.0), sin(q + TAU * i / 3.0))
			c.draw_line(Vector2(rx, 60.5) + d * 6.5, Vector2(rx, 60.5) + d * 13.5, Color("3a2c40"), 4)
			c.draw_circle(Vector2(rx, 60.5) + d * 14.5, 2.4, Color("2a1f30"))
	_home(c)

static func roller(c: CanvasItem, at: Vector2, r: float, turn: float) -> void:
	c.draw_circle(at, r + 2, Kit.INK)
	c.draw_circle(at, r, STEEL)
	var d := Vector2(cos(turn), sin(turn)) * r
	c.draw_line(at - d, at + d, Color("3f4566"), 3)
	c.draw_line(at - d.orthogonal(), at + d.orthogonal(), Color("3f4566"), 3)
	c.draw_circle(at + Vector2(-0.3, -0.4) * r, r * 0.28, Color("d8def2"))

## The loading shed: things come out through rubber strips, the lamp says what.
static func shed(c: CanvasItem, s: Dictionary, side: int, jolt: Vector2) -> void:
	var f := 1.0 if side == 0 else -1.0
	_at(c, Vector2(0.0 if side == 0 else 960.0, 0.0) + jolt * 0.3, 0.0, Vector2(f, 1))
	var body := PackedVector2Array([Vector2(-20, 236), Vector2(62, 236), Vector2(62, 398), Vector2(-20, 398)])
	Kit.shape(c, body, Color("2f7f86"))
	for i in 5:
		c.draw_line(Vector2(6 + i * 11, 242), Vector2(6 + i * 11, 392), Color("226069"), 4)
		c.draw_line(Vector2(3 + i * 11, 242), Vector2(3 + i * 11, 392), Color("4fa7a6"), 1.5)
	Kit.shape(c, PackedVector2Array([Vector2(-20, 214), Vector2(48, 214), Vector2(76, 238), Vector2(-20, 238)]), RUST)
	c.draw_line(Vector2(-10, 218), Vector2(46, 218), RUST.lightened(0.4), 3)
	c.draw_rect(Rect2(38, 256, 27, 82), Color("120c1c"))
	var push := 0.0
	for k in s.things:
		var d: float = k.x if side == 0 else 960.0 - k.x
		if k.side == side and d < 110.0:
			push = maxf(push, Kit.swell(Kit.span(d, 28, 110)))
	for i in 4:
		var y0 := 258.0
		var sway := push * (17.0 - i * 2.0) + sin(s.t * 0.11 + i) * 1.2
		c.draw_polyline(PackedVector2Array([Vector2(42 + i * 7, y0), Vector2(43 + i * 7 + sway * 0.5, y0 + 34), Vector2(43 + i * 7 + sway, y0 + 66 - push * 10)]), Color("d9a13a") if i % 2 == 0 else Color("a8752a"), 7)
	c.draw_rect(Rect2(36, 250, 31, 8), Kit.INK)
	# lamp
	var l: Dictionary = s.lamp[side]
	var on: bool = l.t > 0 and (l.t / 5) % 3 != 0
	var col := Color("463f58")
	if on:
		col = Color("59f58a") if l.kind == "sack" else Color("ff4058")
	if s.siren > 0 and (s.siren / 6) % 2 == 0:
		col = YELLOW
	if col != Color("463f58"):
		for i in 3:
			c.draw_circle(Vector2(50, 200), 26.0 + i * 13.0, Color(col, 0.17))
	c.draw_rect(Rect2(38, 208, 24, 8), Kit.INK)
	Kit.disc(c, Vector2(50, 198), 13, col)
	_home(c)

static func thing(c: CanvasItem, k: Dictionary, foot: Vector2, turn: float, t: int) -> void:
	if k.kind == "sack":
		sack(c, foot, turn, float(k.wob), int(k.grain), int(k.torn), int(k.hit) > 3)
	else:
		crate(c, foot, turn, 62.0, int(k.grain), k.kind == "strap", int(k.hit) > 3, 1 if k.kind == "strap" and k.hp < 2 else 0, t)

## The shared crate with the target; once it cracks, the split crate with the target painted back on by code.
## Drawn in the 70 x 70 of the drawing, so the scale is size / 70.
static func crate(c: CanvasItem, foot: Vector2, turn: float, size: float, grain: int, strap: bool, flash: bool, cracks: int, _t: int, squash := 0.0) -> void:
	var k := size / 70.0
	_at(c, foot, turn, Vector2(k * (1.0 + squash), k * (1.0 - squash)))
	var tint := Color.WHITE.darkened(0.08 * Kit.noise(grain))
	if flash:
		tint = Color(3, 3, 3) if size < 80.0 else Color(1.5, 1.5, 1.9)
	Kit.Art.put(c, "harbour", "crate_split" if cracks > 0 else "crate_target", Vector2.ZERO, tint)
	if cracks > 0:   # the red mark stays: the same rings as on the whole crate, thin enough to let the cracks show
		var red := Color(1.0, 0.3, 0.32, 0.85) if flash else Color(0.83, 0.06, 0.09, 0.8)
		c.draw_arc(Vector2(0, -35), 21.0, 0.0, TAU, 32, red, 6.0)
		c.draw_arc(Vector2(0, -35), 9.0, 0.0, TAU, 20, red, 5.5)
	if strap:   # the steel straps are not in the drawing
		for x: float in [-26.0, 26.0]:
			c.draw_rect(Rect2(x - 5.5, -69, 11, 68), Kit.INK)
			c.draw_rect(Rect2(x - 3.4, -69, 6.8, 67), Color("9fb0d8") if not flash else Color.WHITE)
			c.draw_rect(Rect2(x - 3.4, -45, 6.8, 9), Color("e9f0ff"))
	for i in maxi(cracks - 1, 0) * 2:   # more cracks for every hit the giant load takes
		var a := Vector2(-18 + 32 * Kit.noise(grain + i * 3), -61 + 27 * Kit.noise(grain + i * 5))
		var crack := PackedVector2Array([a, a + Vector2(9, 9), a + Vector2(2, 17), a + Vector2(13, 28)])
		c.draw_polyline(crack, Color("2a120c"), 2.4)
		c.draw_line(a + Vector2(1.5, 1), a + Vector2(10.5, 10), Color("ffd08a", 0.7), 1.0)   # a pale splinter edge
	_home(c)

## The shared coffee sack. It still sags and leans (a skew) on the rollers, and goes flat when it is torn.
const SACK := 0.9

static func sack(c: CanvasItem, foot: Vector2, turn: float, wob: float, _grain: int, torn: int, flash: bool) -> void:
	var empty := Kit.ease_io(Kit.span(torn, 4, 60))
	var sy := SACK * (1.0 - 0.45 * empty) * (1.0 - wob * 0.8)
	var sx := SACK * (1.0 + wob * 0.7) * (1.0 + 0.08 * empty)
	var lean := -wob * 34.0 / 66.0
	c.draw_set_transform_matrix(Transform2D(turn, foot) * Transform2D(Vector2(sx, 0), Vector2(lean, sy), Vector2.ZERO))
	var tint := Color(3, 3, 3) if flash else Color.WHITE
	if torn > 0:   # the torn drawing has its beans spilled to the right: keep the sack itself on the point
		Kit.Art.put(c, "harbour", "coffee_sack_torn", Vector2(8, 0), tint)
	else:
		Kit.Art.put(c, "harbour", "coffee_sack", Vector2.ZERO, tint)
	_home(c)

static func bean(c: CanvasItem, at: Vector2, r: float, turn: float, col: Color, line: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := TAU * i / 10.0
		pts.append(at + Vector2(cos(a) * r, sin(a) * r * 0.68).rotated(turn))
	c.draw_colored_polygon(pts, col)
	var d := Vector2(r * 0.8, 0).rotated(turn)
	var n := d.orthogonal() * 0.22
	c.draw_polyline(PackedVector2Array([at - d, at - d * 0.3 + n, at + d * 0.3 - n, at + d]), line, maxf(r * 0.2, 1.2))

static func _slats(c: CanvasItem, at: Vector2) -> void:
	for i in 3:
		Kit.box(c, Rect2(at.x - 92 + i * 76, at.y - 9, 32, 9), WOOD.darkened(0.45), 2)
	Kit.box(c, Rect2(at.x - 97, at.y - 15, 194, 7), WOOD.darkened(0.16), 2)
	c.draw_line(Vector2(at.x - 95, at.y - 14), Vector2(at.x + 95, at.y - 14), WOOD.lightened(0.25), 2)

const SLOTS := [[-66, 0], [-22, 0], [22, 0], [66, 0], [-44, 1], [0, 1], [44, 1], [0, 2]]

static func pallet(c: CanvasItem, s: Dictionary, jolt: Vector2) -> void:
	Kit.shadow(c, Vector2(MID, BELT_Y + 5), 226)
	var at := Vector2(MID, BELT_Y + 8) + jolt * 0.4
	_slats(c, at)
	for i in s.pile.size():
		_piled(c, at + Vector2(SLOTS[i][0], -16 - SLOTS[i][1] * 30), float(s.pile[i]), i)
	var t: float = s.lift.t
	if t < 110.0:   # the crane takes the full pallet: slings tighten, a jerk, then up it goes
		var go := Kit.span(t, 22, 100)
		var up := 5.0 * Kit.swell(Kit.span(t, 14, 26)) + 560.0 * go * go
		var base := at + Vector2(sin(t * 0.09) * 9.0 * go, -up)
		var hook := base + Vector2(0, lerpf(-480.0, -196.0, Kit.ease_out(Kit.span(t, 0, 14))))
		var bar := hook + Vector2(0, 64)   # the bottom of the shared spreader, above the sacks
		for x: float in [-94.0, 94.0]:
			c.draw_line(bar + Vector2(x * 0.84, -2), base + Vector2(x, -6), Kit.INK, 7)
			c.draw_line(bar + Vector2(x * 0.84, -2), base + Vector2(x, -6), Color("efe3b0"), 3)
		c.draw_line(bar + Vector2(0, -128), Vector2(hook.x * 0.5 + MID * 0.5, -10), Kit.INK, 6)
		c.draw_line(bar + Vector2(0, -128), Vector2(hook.x * 0.5 + MID * 0.5, -10), Color("6d6880"), 2)
		_slats(c, base)
		for i in s.lift.n:
			_piled(c, base + Vector2(SLOTS[i][0], -16 - SLOTS[i][1] * 30), 0.05 * sin(t * 0.4 + i), i)
		Kit.Art.put(c, "harbour", "spreader", bar)

static func _piled(c: CanvasItem, foot: Vector2, squash: float, i: int) -> void:
	var k := 50.0 / 67.0
	_at(c, foot, 0.0, Vector2(k * (1.0 + squash * 0.35) * (1.0 if i % 2 == 0 else -1.0), k * (1.0 - squash)))
	Kit.Art.put(c, "harbour", "coffee_sack", Vector2.ZERO, Color.WHITE.darkened(0.1 * Kit.noise(i * 7 + 2)))
	_home(c)

## Ten clean ones in a row: ten beans that light up.
static func streak(c: CanvasItem, s: Dictionary) -> void:
	var full: bool = s.ten > 0
	for i in 10:
		var at := Vector2(MID - 99 + i * 22, 66)
		var lit: bool = i < s.streak or full and (int(s.ten) / 4 + i) % 3 != 0
		if full:
			at.y -= 7.0 * absf(sin(s.ten * 0.2 + i * 0.5))
		var r := 9.5 if lit else 7.5
		bean(c, at, r + 2.5, -0.9, Kit.INK, Kit.INK)
		bean(c, at, r, -0.9, YELLOW if lit else Color("4b3a55"), Color("8a4a12") if lit else Color("2c2036"))

static func double(c: CanvasItem, s: Dictionary, foot: Vector2, jolt: Vector2) -> void:
	var l: Dictionary = s.load
	var t: float = s.t - s.over
	if l.hp.is_empty():
		cup(c, foot, t, s.t)
		return
	Kit.shadow(c, Vector2(foot.x, 430), 150)
	var full: Array = [5, 7] if s.players == 1 else [8, 11]
	var push := Vector2(l.push, 0)
	var q: float = l.squash
	var flash: bool = l.hit > 3
	var low_hp: int = l.hp[l.hp.size() - 1]
	var both: bool = l.hp.size() == 2
	crate(c, foot + (Vector2.ZERO if both else push + jolt * 0.5), 0.0 if both else push.x * 0.004, 106.0, 31, true, flash and not both, int(3.4 * (1.0 - float(low_hp) / full[1])), s.t, q)
	if both:
		crate(c, foot + Vector2(0, -106.0 * (1.0 - q)) + push + jolt * 0.5, push.x * 0.007, 96.0, 77, true, flash, int(3.4 * (1.0 - float(l.hp[0]) / full[0])), s.t, q)

## The prize: a cup of coffee as tall as a door.
static func cup(c: CanvasItem, foot: Vector2, t: float, clock: int) -> void:
	var u := Kit.overshoot(Kit.span(t, 0, 20))
	if u <= 0.02:
		return
	Kit.shadow(c, foot, 190)
	for i in 12:   # rays
		var a := TAU * i / 12.0 + clock * 0.012
		var from := foot + Vector2(0, -70)
		var side := Vector2(cos(a), sin(a)).orthogonal() * 15
		var far := from + Vector2(cos(a), sin(a)) * 210.0 * u
		c.draw_colored_polygon(PackedVector2Array([from, far + side, far - side]), Color(1.0, 0.85, 0.35, 0.3 * (1.0 - Kit.span(t, 120, 165) * 0.6)))
	_at(c, foot, 0.0, Vector2(2.0 - u if u > 1.0 else 1.0, u))
	c.draw_set_transform(foot + Vector2(0, -7), 0.0, Vector2(1.0, 0.24))
	c.draw_circle(Vector2.ZERO, 90, Kit.INK)
	c.draw_circle(Vector2(0, -8), 85, Color("fff3dc"))
	c.draw_circle(Vector2(0, -8), 60, Color("d9bfa6"))
	_at(c, foot, 0.0, Vector2(1.0, u))
	c.draw_arc(Vector2(66, -76), 25, -PI * 0.55, PI * 0.6, 16, Kit.INK, 19)
	c.draw_arc(Vector2(66, -76), 25, -PI * 0.55, PI * 0.6, 16, Color("ffe9c6"), 12)
	Kit.shape(c, PackedVector2Array([Vector2(-72, -124), Vector2(72, -124), Vector2(66, -72), Vector2(48, -32), Vector2(30, -14), Vector2(-30, -14), Vector2(-48, -32), Vector2(-66, -72)]), Color("fff3dc"), 4)
	c.draw_colored_polygon(PackedVector2Array([Vector2(36, -122), Vector2(70, -122), Vector2(64, -72), Vector2(46, -33), Vector2(29, -16), Vector2(8, -16), Vector2(34, -60)]), Color("e3c4a4"))
	bean(c, Vector2(-8, -68), 27, 0.5, Color("b8432f"), Color("fff3dc"))
	c.draw_set_transform(foot + Vector2(0, -124 * u), 0.0, Vector2(1.0, 0.24))
	c.draw_circle(Vector2.ZERO, 76, Kit.INK)
	c.draw_circle(Vector2.ZERO, 71, Color("fff9ec"))
	c.draw_circle(Vector2(0, 8), 62, Color("4a2114"))
	c.draw_circle(Vector2(-12, 14), 38, Color("8a4a26"))
	_home(c)
	for i in 3:
		var line := PackedVector2Array()
		var thin := Kit.span(t, 14 + i * 5, 44 + i * 5)
		for k in 9:
			var v := k / 8.0
			line.append(foot + Vector2((i - 1) * 32 + sin(v * 6.0 - clock * 0.09 + i * 2.0) * (4.0 + 12.0 * v), -132 - v * (74.0 + 16.0 * (i % 2)) * thin))
		if thin > 0.05:
			c.draw_polyline(line, Color(1, 0.97, 0.9, 0.3), 15)
			c.draw_polyline(line, Color(1, 1, 1, 0.75), 6)

static func forklift(c: CanvasItem, foot: Vector2, up: float, t: int) -> void:
	var f := foot
	var hum := Vector2(0, sin(t * 1.3) * 1.2)
	Kit.shadow(c, f + Vector2(28, 0), 210)
	# mast and forks (it looks left)
	c.draw_line(f + Vector2(-64, -8), f + Vector2(-60, -178), Kit.INK, 17)
	c.draw_line(f + Vector2(-64, -8), f + Vector2(-60, -178), STEEL.darkened(0.2), 10)
	c.draw_line(f + Vector2(-66, -20), f + Vector2(-63, -172), STEEL.lightened(0.35), 3)
	Kit.box(c, Rect2(f.x - 82, f.y - 52 - up, 16, 48), STEEL.darkened(0.35))
	Kit.box(c, Rect2(f.x - 184, f.y - 7 - up, 104, 5), STEEL.lightened(0.2), 2)
	var o := f + hum
	# driver: cap, arms on the wheel
	Kit.limb(c, o + Vector2(28, -78), o + Vector2(22, -112), 15, 17, Color("3f63b8"))
	Kit.disc(c, o + Vector2(17, -138), 14, Color("a86d49"))
	Kit.shape(c, PackedVector2Array([o + Vector2(-6, -143), o + Vector2(2, -154), o + Vector2(14, -160), o + Vector2(28, -156), o + Vector2(33, -143)]), YELLOW)
	c.draw_line(o + Vector2(12, -90), o + Vector2(-20, -104), Kit.INK, 7)
	Kit.limb(c, o + Vector2(20, -112), o + Vector2(-14, -101), 7, 6, Color("3f63b8"))
	# body with its heavy tail
	Kit.shape(c, PackedVector2Array([o + Vector2(-54, -20), o + Vector2(-54, -62), o + Vector2(-28, -70), o + Vector2(2, -52), o + Vector2(20, -52), o + Vector2(28, -88), o + Vector2(94, -84), o + Vector2(110, -62), o + Vector2(110, -20)]), YELLOW)
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(-52, -22), o + Vector2(-52, -36), o + Vector2(108, -40), o + Vector2(108, -22)]), Color("d9851f"))
	c.draw_line(o + Vector2(34, -83), o + Vector2(90, -79), Color("fff0a8"), 4)
	for i in 5:
		c.draw_line(o + Vector2(60 + i * 10, -36), o + Vector2(68 + i * 10, -62), Kit.INK, 5)
	# cage and turning light
	for q in [[Vector2(-34, -66), Vector2(-22, -180)], [Vector2(74, -86), Vector2(62, -180)], [Vector2(-28, -180), Vector2(68, -180)]]:
		c.draw_line(o + q[0], o + q[1], Kit.INK, 11)
		c.draw_line(o + q[0], o + q[1], Color("4a4560"), 5)
	var blink := (t / 8) % 2 == 0
	if blink:
		c.draw_circle(o + Vector2(20, -192), 34, Color(1.0, 0.6, 0.15, 0.3))
	Kit.disc(c, o + Vector2(20, -191), 9, Color("ff9a2e") if blink else Color("8a4420"))
	for x: float in [-30.0, 78.0]:
		var r := 23.0 if x < 0.0 else 19.0
		var hub := f + Vector2(x, -r + 2)
		c.draw_circle(hub, r + 3, Kit.INK)
		c.draw_circle(hub, r, Color("3a3548"))
		roller(c, hub, r * 0.5, f.x / r)

static func bit(c: CanvasItem, b: Dictionary) -> void:
	var fade := 1.0 - Kit.span(b.t, 72, 95)
	var at := Vector2(b.x, b.y - b.z)
	match b.kind:
		"bean":
			if b.z < 40.0:
				c.draw_line(Vector2(b.x - 4, b.y + 1), Vector2(b.x + 4, b.y + 1), Color(0.08, 0.03, 0.12, 0.35 * fade), 3)
			c.draw_circle(at, b.size + 1.5, Color(Kit.INK, fade))
			c.draw_circle(at, b.size, Color("8a4a2a", fade))
			var d := Vector2(b.size * 0.9, 0).rotated(b.a)
			c.draw_line(at - d, at + d, Color("3d1a12", fade), 1.5)
		"plank":
			Kit.shadow(c, Vector2(b.x, b.y), b.size, b.z + 200.0 * (1.0 - fade))
			var n := 1 + int(b.size * 10.0) % 3
			var wide: float = [68.0, 42.0, 45.0][n - 1]
			var tall: float = [32.0, 23.0, 22.0][n - 1]
			var k: float = b.size / wide * 1.15
			_at(c, at, b.a, Vector2(k, k))
			Kit.Art.put(c, "harbour", "plank_%d" % n, Vector2(0, tall * 0.5), Color(1, 1, 1, fade))
			if b.red:   # a piece of the target
				c.draw_arc(Vector2(0, tall * 1.1), tall * 1.05, -PI * 0.5 - 0.42, -PI * 0.5 + 0.42, 8, Color(0.35, 0.02, 0.08, 0.6 * fade), 8.0)
				c.draw_arc(Vector2(0, tall * 1.1), tall * 1.05, -PI * 0.5 - 0.42, -PI * 0.5 + 0.42, 8, Color(0.83, 0.06, 0.1, fade), 5.5)
			_home(c)
		"straw":
			var d := Vector2(b.size * 0.5, 0).rotated(b.a)
			c.draw_line(at - d, at + d, Color("8a5a1c", fade), 4)
			c.draw_line(at - d, at + d, Color("ffe38a", fade), 2)
		"cloth":
			_at(c, at, sin(b.t * 0.1) * 0.2)
			Kit.shape(c, PackedVector2Array([Vector2(-26, 0), Vector2(-18, -9), Vector2(2, -5), Vector2(19, -10), Vector2(27, 0)]), Color(CLOTH.darkened(0.15), 1.0), 2.5)
			_home(c)
		"dust":
			var u := Kit.span(b.t, 0, 30)
			c.draw_circle(at, b.size * (0.6 + 0.8 * u), Color(0.85, 0.78, 0.86, 0.5 * (1.0 - u)))

static func pop(c: CanvasItem, p: Dictionary) -> void:
	var at := Vector2(p.x, p.y)
	if p.size > 0.0:
		Kit.burst(c, at, p.t, p.size, Color("ffcf4a") if not p.bad else Color("b56a3c"), int(p.x))
	if p.bad:   # a puff of breath instead of a number
		var u := Kit.span(p.t, 4, 40)
		if u < 1.0:
			var q := at + Vector2(0, -34 - 26 * Kit.ease_out(u))
			for k in [[Vector2(-10, -10), Vector2(10, 10)], [Vector2(10, -10), Vector2(-10, 10)]]:
				c.draw_line(q + k[0], q + k[1], Kit.INK, 11)
			for k in [[Vector2(-10, -10), Vector2(10, 10)], [Vector2(10, -10), Vector2(-10, 10)]]:
				c.draw_line(q + k[0], q + k[1], Color("a99bc4"), 5)
	if p.n > 0:
		var up := Kit.ease_out(Kit.span(p.t, 0, 16))
		Kit.text(c, str(p.n), at + Vector2(0, -26 - 32 * up), 20 if p.n < 100 else 24 if p.n < 300 else 38, Color(1, 1, 1, 1.0 - Kit.span(p.t, 38, 50)))
