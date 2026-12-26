extends "res://kit/piece.gd"
## The rider: the size and colours of the stand-in fighter, barefoot, with a face, and legs that can straddle a shell.
## A pose is a dictionary of points, x forward and y up, feet at 0.
const SKIN := [Color("b87446"), Color("e0a478"), Color("8a5230"), Color("f0c39a")]
const HAIR := [Color("2a1a22"), Color("6b2f1c"), Color("1c1420"), Color("a8622a")]


static func seat(breath := 0.0) -> Dictionary:
	return {"hip": Vector2(-4, 12), "chest": Vector2(4, 56 + breath), "head": Vector2(12, 90 + breath),
		"hand_a": Vector2(44, 44 + breath), "hand_b": Vector2(36, 50 + breath), "foot_a": Vector2(12, -34), "foot_b": Vector2(30, -20), "toe": -0.5}

static func mix(a: Dictionary, b: Dictionary, u: float) -> Dictionary:
	var out := {}
	for k: String in a:
		out[k] = lerp(a[k], b[k], u)
	return out

static func _v(p: Vector2) -> Vector2:
	return Vector2(p.x, -p.y)

## look: slot, face, eye (where the eyes look), clock, drag (how far the loose ends trail), sand 0..1, flash
static func paint(c: CanvasItem, at: Vector2, dir: float, p: Dictionary, look: Dictionary, turn := 0.0, squash := Vector2.ONE, z := Transform2D.IDENTITY) -> void:
	var slot: int = look.slot
	var cloth: Color = Hero.CLOTH[slot]
	var trim: Color = Hero.TRIM[slot]
	var skin: Color = SKIN[slot]
	var far := skin.darkened(0.24)
	c.draw_set_transform_matrix(z * Transform2D(turn * dir, Vector2(dir * squash.x, squash.y), 0.0, at))
	var hip := _v(p.hip)
	var chest := _v(p.chest)
	var head := _v(p.head)
	var ha := _v(p.hand_a)
	var hb := _v(p.hand_b)
	var fa := _v(p.foot_a)
	var fb := _v(p.foot_b)
	var toe: float = p.toe
	# far arm and leg
	var sb := chest + Vector2(-9, -2)
	var eb := Kit.joint(sb, hb, 34, 34, -1)
	Kit.limb(c, sb, eb, 9, 7, far)
	Kit.limb(c, eb, hb, 7, 6, far)
	Kit.disc(c, hb, 8, far)
	var hb2 := hip + Vector2(-7, 0)
	var kb := Kit.joint(hb2, fb, 42, 42, 1)
	Kit.limb(c, kb, fb, 10, 7, far)
	Kit.limb(c, fb, fb + Vector2(15, 2), 7, 5, far)
	Kit.limb(c, hb2, kb, 15, 13, cloth.darkened(0.45))
	# near leg
	var ha2 := hip + Vector2(6, 0)
	var ka := Kit.joint(ha2, fa, 42, 42, 1)
	Kit.limb(c, ka, fa, 11, 8, skin)
	Kit.limb(c, fa, fa + Vector2(16, 2).rotated(-toe), 7, 5, skin)
	Kit.limb(c, ha2, ka, 16, 14, cloth.darkened(0.28))
	var hem := (ka - ha2).normalized()
	c.draw_line(ka + hem.orthogonal() * 13, ka - hem.orthogonal() * 13, trim, 4)
	# trunk
	Kit.limb(c, hip, chest, 16, 21, cloth)
	var up := (chest - hip).normalized()
	var side := up.orthogonal()
	c.draw_line(hip + up * 22 + side * 19, hip + up * 22 - side * 19, trim, 5)
	c.draw_line(hip - up * 4 + side * 15, hip - up * 4 - side * 15, Kit.INK, 3)
	Kit.limb(c, chest + up * 14, head, 8, 7, skin)
	# head, the ends of the band arrive late
	var drag: float = look.get("drag", 0.0)
	var clock: float = look.get("clock", 0.0)
	var wave := sin(clock * 0.16 + slot) * 4.0
	for i in 2:
		var tail := PackedVector2Array([head + Vector2(-15, -7), head + Vector2(-30, -4 + i * 8 - drag * 0.6 + wave * 0.4), head + Vector2(-44, 2 + i * 10 - drag * 1.4 + wave)])
		c.draw_polyline(tail, Kit.INK, 8)
		c.draw_polyline(tail, trim, 4)
	Kit.disc(c, head + Vector2(-4, -5), 18, HAIR[slot])
	if slot == 1:
		Kit.limb(c, head + Vector2(-12, -20), head + Vector2(-19, -29), 8, 5, HAIR[slot])
	else:
		for i in 4:
			c.draw_circle(head + Vector2(-13 + i * 8, -21 - 3 * sin(i * 1.2)), 7, HAIR[slot])
	Kit.disc(c, head + Vector2(2, 2), 16, skin)
	c.draw_line(head + Vector2(-17, -6), head + Vector2(17, -9), trim, 7)
	c.draw_circle(head + Vector2(-3, 3), 4.5, skin.darkened(0.2))
	_face(c, head, look, skin)
	# near arm
	var sa := chest + Vector2(6, -2)
	var ea := Kit.joint(sa, ha, 34, 34, -1)
	Kit.limb(c, sa, ea, 10, 8, skin)
	Kit.limb(c, ea, ha, 8, 7, skin)
	Kit.disc(c, ha, 9, skin)
	c.draw_set_transform_matrix(z)

static func _face(c: CanvasItem, head: Vector2, look: Dictionary, skin: Color) -> void:
	var face: String = look.get("face", "calm")
	var eye: Vector2 = look.get("eye", Vector2(1, 0))
	var e := head + Vector2(10, 0)
	Kit.limb(c, head + Vector2(16, 4), head + Vector2(19, 6), 3, 3, skin, 1.5)
	if face == "ouch":
		c.draw_polyline(PackedVector2Array([e + Vector2(-5, -4), e + Vector2(2, 0), e + Vector2(-5, 4)]), Kit.INK, 3)
	elif face == "joy":
		c.draw_arc(e, 5, PI, TAU, 7, Kit.INK, 3)
	else:
		var big := 6.5 if face == "shock" else 5.0
		c.draw_circle(e, big, Color.WHITE)
		c.draw_circle(e + eye.limit_length(1.0) * 2.4, 2.8, Kit.INK)
		if face == "strain":
			c.draw_line(e + Vector2(-7, -8), e + Vector2(7, -4), Kit.INK, 4)
	var m := head + Vector2(11, 11)
	match face:
		"joy":
			c.draw_circle(m, 6, Kit.INK)
			c.draw_circle(m + Vector2(0, 2), 3.5, Color("e2506a"))
			c.draw_line(m + Vector2(-4, -3), m + Vector2(4, -3), Color.WHITE, 3)
		"shock":
			c.draw_circle(m + Vector2(1, 1), 5, Kit.INK)
		"ouch":
			c.draw_polyline(PackedVector2Array([m + Vector2(-5, 2), m + Vector2(-1, -1), m + Vector2(2, 2), m + Vector2(6, -1)]), Kit.INK, 3)
		"strain":
			c.draw_line(m + Vector2(-3, 0), m + Vector2(6, 0), Color.WHITE, 5)
			c.draw_line(m + Vector2(-3, 0), m + Vector2(6, 0), Kit.INK, 1.5)
		_:
			c.draw_line(m + Vector2(-2, 1), m + Vector2(6, 0), Kit.INK, 2.5)
