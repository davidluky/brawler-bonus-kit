extends "res://kit/piece.gd"
## MIST AND PINE NUTS on a cold morning.
## Always   three banks of mist slide at their own speed, one of them the other way: over the lawn, over the street, and a thin
##          one at the feet of the picture. Each is a row of soft heaps, thick here and open there; never higher than a knee.
##          The players breathe small clouds.
## 1.3 s    an araucaria branch over the street trembles, and half a second later a pine nut drops from it. It falls through
##          the mist, hits, bounces three times, each lower, rolls and stops. The mist jumps aside in a round hole and needs
##          two and a half seconds to close.
## then     a nut every one or two seconds.
## 6 s      a whole cone falls and breaks: a dozen nuts jump out in all directions and open the mist wide. Again every ten seconds.
const ROAD := 1500.0
const SIDE := 270.0
const BOUGHS: Array[float] = [130.0, 520.0, 890.0, 1270.0]
const SHAKE := 30

func info() -> Dictionary:
	return {"kind": "weather", "title": "Mist and pine nuts", "city": "curitiba", "seconds": 20}

func start() -> void:
	s.nuts = []             # {x, y, z, vx, vy, vz, a, spin, hits, lie, big}
	s.holes = []            # {x, y, t, r}: where the mist was pushed away
	s.shook = [-1000, -1000, -1000, -1000]
	s.wait = []             # {t, k, big}: what will drop from which branch
	s.next = 78
	s.cone = 330

func tick(_inputs: Array) -> void:
	var now: int = s.t
	if now == s.next:
		_loosen(false)
		s.next = now + rand_int(55, 125)
	if now == s.cone:
		_loosen(true)
		s.cone = now + rand_int(540, 700)
	while not s.wait.is_empty() and s.wait[0].t <= now:
		var w: Dictionary = s.wait.pop_front()
		var lawn := rand_float(312.0, 348.0)       # on the lawn behind the fighters, never where they stand
		_drop(BOUGHS[w.k] + rand_float(-95.0, 95.0), lawn, lawn - 20.0, 0.0, 0.0, 0.0, w.big)
	for i in range(s.nuts.size() - 1, -1, -1):
		var n: Dictionary = s.nuts[i]
		if n.lie > 0:
			n.lie += 1
			if n.lie > 260:
				s.nuts.remove_at(i)
			continue
		n.vz -= 0.42
		n.z += n.vz
		n.x += n.vx
		n.y = clampf(n.y + n.vy, 304.0, 352.0)
		n.a += n.spin
		if n.z <= 0.0 and n.vz < 0.0:
			_land(i, n)
	while not s.holes.is_empty() and now - s.holes[0].t > 170:
		s.holes.pop_front()

func _loosen(big: bool) -> void:
	var k := rand_int(0, 3)
	s.shook[k] = s.t
	s.wait.append({"t": s.t + SHAKE, "k": k, "big": big})
	play("creak")

func _drop(x: float, y: float, z: float, vx: float, vy: float, vz: float, big: bool) -> void:
	s.nuts.append({"x": x, "y": y, "z": z, "vx": vx, "vy": vy, "vz": vz, "a": rand_float(0.0, TAU), "spin": rand_float(-0.2, 0.2),
		"hits": 0, "lie": 0, "big": big})

func _land(i: int, n: Dictionary) -> void:
	n.z = 0.0
	if n.big:
		s.nuts.remove_at(i)
		s.holes.append({"x": n.x, "y": n.y, "t": s.t, "r": 175.0})
		for k in 12:
			var a := TAU * k / 12.0 + rand_float(-0.2, 0.2)
			_drop(n.x, n.y, 6.0, cos(a) * rand_float(1.4, 4.2), sin(a) * 0.8, rand_float(3.5, 8.0), false)
		play("break")
		return
	n.hits += 1
	if n.hits == 1 and s.holes.size() < 7:
		s.holes.append({"x": n.x, "y": n.y, "t": s.t, "r": 80.0 if absf(n.vz) > 9.0 else 34.0})
	if n.hits == 1:
		n.vx += rand_float(-1.1, 1.1)
	if n.hits > 4 or absf(n.vz) < 1.0:
		n.lie = 1
		n.vz = 0.0
		return
	play("tock" if n.hits == 1 else "tick")
	n.vz = -n.vz * (0.42 if n.hits == 1 else 0.5)
	n.vx *= 0.75
	n.vy *= 0.6
	n.spin = n.vx * 0.09 + rand_float(-0.12, 0.12)

func _place(x: float) -> float:
	return fposmod(x - view_x + SIDE, ROAD) - SIDE

## One bank of mist: a strip of columns, empty at the top edge, thick in the middle, empty again below.
func _bank(c: CanvasItem, base: float, tall: float, speed: float, depth: float, n: float, thick: float, tint: Color) -> void:
	var cols := 18 if light else 38
	var wide := 980.0 / cols
	var slide: float = s.t * speed + view_x * depth + n * 531.0
	var tops := PackedVector2Array()
	var hearts := PackedVector2Array()
	var feet := PackedVector2Array()
	var a := PackedFloat32Array()
	var open_now: Array[Vector4] = []
	for h: Dictionary in s.holes:
		var age: float = s.t - h.t
		var near := 1.0 - minf(absf(float(h.y) - base) / 110.0, 1.0)
		if near > 0.0:
			var open := near * (1.0 - Kit.ease_io(Kit.span(age, 35, 170)))
			open_now.append(Vector4(_place(h.x), h.r * (0.35 + 0.65 * Kit.ease_out(Kit.span(age, 0, 22))), open, open * 0.45 * (1.0 - Kit.span(age, 10, 70))))
	for i in cols + 1:
		var x := -10.0 + i * wide
		var w := x + slide
		# heaps: round on top, sharp between, of three sizes that never fall together
		var heap := 0.5 * absf(sin(w * 0.0113 + sin(w * 0.0041 + n) * 1.3)) + 0.3 * absf(sin(w * 0.0237 + n * 2.0 + s.t * 0.004)) + 0.2 * sin(w * 0.0061 - s.t * 0.007)
		var body := clampf(0.62 + 0.32 * sin(w * 0.0052 + n) + 0.22 * sin(w * 0.0137 + n * 3.0), 0.24, 1.0)
		var lift := 0.0
		for h in open_now:       # x, radius, how open, how high the rim stands
			var far := absf(x - h.x) / h.y
			if far >= 1.7:
				continue
			var open := h.z
			if far < 1.0:
				body *= 1.0 - open * (1.0 - far * far * far)
			elif far < 1.7:                    # what was pushed out stands up round the hole
				lift += h.w * sin((far - 1.0) / 0.7 * PI)
		var up := tall * (0.35 + 0.65 * maxf(heap, 0.0) + lift)
		tops.append(Vector2(x, base - up))
		hearts.append(Vector2(x, base - up * 0.42))
		feet.append(Vector2(x, base + tall * 0.42))
		a.append(thick * minf(body + lift * 0.5, 1.0))
	var none := Color(tint, 0.0)
	for i in cols:
		var l := Color(tint, a[i])
		var r := Color(tint, a[i + 1])
		c.draw_primitive(PackedVector2Array([tops[i], tops[i + 1], hearts[i + 1], hearts[i]]), PackedColorArray([none, none, r, l]), PackedVector2Array())
		c.draw_primitive(PackedVector2Array([hearts[i], hearts[i + 1], feet[i + 1], feet[i]]), PackedColorArray([l, r, none, none]), PackedVector2Array())

## A branch of araucaria seen from below: a bare arm that rises at the end into a crown of stiff needles, with cones.
func _bough(c: CanvasItem, k: int) -> void:
	var x := _place(BOUGHS[k])
	if x < -190.0 or x > 1150.0:
		return
	var age: float = s.t - s.shook[k]
	var shake := sin(age * 0.75) * 7.0 * exp(-age * 0.045) if age >= 0.0 else 0.0
	var sway := sin(s.t * 0.017 + k * 1.7) * 3.0 + shake
	var way := 1.0 if k % 2 == 0 else -1.0
	var bark := Color("6b3f3a")
	var arm := [Vector2(x - way * 150, -26), Vector2(x - way * 70, 12 + sway * 0.4), Vector2(x + way * 10, 24 + sway * 0.8), Vector2(x + way * 78, 9 + sway)]
	for j in 3:
		Kit.limb(c, arm[j], arm[j + 1], 8.0 - 2.0 * j, 6.0 - 2.0 * j, bark, 2.5)
	for j in 3:
		var side := way if j == 2 else 0.0
		_tuft(c, arm[j + 1] + Vector2(0, -3 + 3 * j), [31.0, 36.0, 33.0][j], side, k * 40 + j * 9, shake)
	var hang: Vector2 = arm[2] + Vector2(-way * 28, 14)
	_cone(c, hang, 11.0, sway * 0.02)

## One crown of needles, like those of the painted araucarias: a dark mass, then stiff needles from the middle outwards,
## in shade below, olive in the middle, lit by the sun on top.
func _tuft(c: CanvasItem, at: Vector2, size: float, side: float, n: int, shake: float) -> void:
	if at.y < -size:
		return
	var many := 20 if light else 32
	var tips := PackedVector2Array()
	var spikes := PackedVector2Array()
	for q in many:
		var a := TAU * q / many
		var up := -sin(a)
		var long := size * (0.86 + 0.24 * Kit.noise(n + q)) * (1.0 + 0.12 * up)
		var tip := Vector2(cos(a) * long * 1.4 + side * size * 0.25, sin(a) * long * (0.78 if up > 0.0 else 0.62) + shake * 0.25 * (1.0 - up))
		tips.append(tip)
		spikes.append(at + tip * 0.5)
		spikes.append(at + tip)
	c.draw_multiline(spikes, Kit.INK, 8.0)
	c.draw_multiline(spikes, Color("17382f"), 4.5)
	c.draw_set_transform(at + Vector2(side * size * 0.2, 0), 0.0, Vector2(1.45, 0.72))
	c.draw_circle(Vector2.ZERO, size * 0.8, Color("17382f"))
	c.draw_set_transform(Vector2.ZERO)
	var tones := [Color("245543"), Color("4d7a35"), Color("7c8f38"), Color("aeac4a")]
	var rows: Array[PackedVector2Array] = [PackedVector2Array(), PackedVector2Array(), PackedVector2Array(), PackedVector2Array()]
	var root := at + Vector2(side * size * 0.1, size * 0.1)
	for ring in 2:
		for q in many:
			var tip: Vector2 = tips[q]
			var grain := Kit.noise(n + q * 7 + ring)
			var to := at + (tip if ring == 0 else tip.lerp(tips[(q + 1) % many], 0.5) * 0.62) * (0.92 + 0.1 * grain)
			var up := (at.y - to.y) / size + 0.25 * grain - 0.12 - side * tip.x / size * 0.07
			var tone := 0 if up < -0.08 else 1 if up < 0.22 else 2 if up < 0.52 else 3
			rows[tone].append(root.lerp(to, 0.45 - 0.2 * ring))
			rows[tone].append(to)
	for tone in 4:
		if rows[tone].size() > 1:
			c.draw_multiline(rows[tone], tones[tone], 2.2)

func _cone(c: CanvasItem, at: Vector2, r: float, turn: float) -> void:
	c.draw_set_transform(at, turn, Vector2.ONE)
	Kit.disc(c, Vector2.ZERO, r, Color("8a5a34"), 2.5)
	for row in 3:
		for q in 3:
			var p := Vector2((q - 1) * r * 0.55, (row - 1) * r * 0.5)
			c.draw_line(p + Vector2(-r * 0.2, -r * 0.16), p + Vector2(0, r * 0.14), Color("4c2a22"), 1.8)
			c.draw_line(p + Vector2(0, r * 0.14), p + Vector2(r * 0.2, -r * 0.16), Color("4c2a22"), 1.8)
	c.draw_set_transform(Vector2.ZERO)

func _nut(c: CanvasItem, n: Dictionary) -> void:
	var x := _place(n.x)
	if x < -40.0 or x > 1000.0:
		return
	var y: float = n.y
	var z: float = n.z
	var alpha := 1.0 - Kit.span(n.lie, 200, 260)
	if alpha > 0.4:
		Kit.shadow(c, Vector2(x, y + 2), 46.0 if n.big else 24.0, z)
	if n.big:
		_cone(c, Vector2(x, y - z - 16), 17.0, n.a)
		return
	var size := 8.0 + 3.0 * (y - 304.0) / 130.0
	if z > 60.0 and n.hits == 0 and not light:      # the air behind a falling nut
		c.draw_line(Vector2(x, y - z - 20), Vector2(x, y - z - 20 + float(n.vz) * 4.0), Color(1, 1, 1, 0.3), 2.0)
	var turn: float = n.a
	var tall := 1.0
	if n.lie > 0:
		turn = 1.45 if sin(turn) > 0.0 else -1.45
	elif z < 5.0:
		tall = 0.75
	c.draw_set_transform(Vector2(x, y - z - 5.0), turn, Vector2(size * (2.0 - tall), size * tall))
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, -1.75), Vector2(0.45, -1.2), Vector2(0.8, 0.3), Vector2(0.62, 1.15), Vector2(0, 1.5), Vector2(-0.62, 1.15), Vector2(-0.8, 0.3), Vector2(-0.45, -1.2)]), Color(Kit.INK, alpha))
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, -1.4), Vector2(0.28, -0.95), Vector2(0.55, 0.3), Vector2(0.42, 0.95), Vector2(0, 1.2), Vector2(-0.42, 0.95), Vector2(-0.55, 0.3), Vector2(-0.28, -0.95)]), Color(0.72, 0.27, 0.14, alpha))
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, -1.4), Vector2(0.28, -0.95), Vector2(0.3, -0.6), Vector2(-0.3, -0.6), Vector2(-0.28, -0.95)]), Color(0.96, 0.8, 0.52, alpha))
	c.draw_line(Vector2(-0.22, -0.4), Vector2(-0.25, 0.7), Color(1.0, 0.62, 0.36, alpha), 0.2)
	c.draw_set_transform(Vector2.ZERO)

func _breath(c: CanvasItem) -> void:
	for h: Dictionary in s.heroes:
		var who: int = h.slot
		var age := (int(s.t) + who * 47) % 118
		if age > 62:
			continue
		var u := age / 62.0
		var way: float = h.dir
		var mouth := Vector2(h.x, h.y - 142.0 - h.z)
		for k in (2 if light else 5):
			var v := u * (1.0 - 0.1 * k)
			var p := mouth + Vector2(way * (24.0 + 52.0 * Kit.ease_out(v) - k * 3.0), -16.0 * v * v + (k % 3 - 1) * 6.0 * v)
			c.draw_circle(p, 3.0 + (7.0 + 2.0 * (k % 2)) * Kit.ease_out(v), Color(1, 1, 1, 0.2 * (1.0 - u) * Kit.span(u, 0.0, 0.1)))

func draw(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 0, Kit.W, Kit.H), Color(0.55, 0.72, 0.95, 0.24))      # the cold
	for k in BOUGHS.size():
		_bough(c, k)
	_bank(c, 348.0, 72.0, 0.32, 0.8, 1.0, 0.62, Color("eaf2ff"))
	for n: Dictionary in s.nuts:
		_nut(c, n)
	if not light:
		_bank(c, 392.0, 52.0, -0.5, 0.95, 2.3, 0.56, Color("dfe6fb"))
	_bank(c, 450.0, 52.0, 0.85, 1.0, 4.1, 0.68, Color("f1f3ff"))

func draw_front(c: CanvasItem) -> void:
	_bank(c, 520.0, 46.0, 1.35, 1.2, 6.7, 0.6, Color("ffffff"))
	_breath(c)

func make_sounds() -> Dictionary:
	return {
		"creak": Synth.mix([Synth.tone(210, 150, 0.22, 0.07, "saw", 0.03), Synth.hiss(0.35, 0.07, 0.3)]),
		"tock": Synth.mix([Synth.tone(620, 380, 0.07, 0.4), Synth.hiss(0.03, 0.2, 0.3)]),
		"tick": Synth.tone(880, 640, 0.045, 0.16),
		"break": Synth.mix([Synth.tone(240, 80, 0.2, 0.5, "triangle"), Synth.hiss(0.25, 0.4, 0.4), Synth.after(Synth.hiss(0.02, 0.0), Synth.hiss(1.2, 0.12, 0.92), 0.1)])}
