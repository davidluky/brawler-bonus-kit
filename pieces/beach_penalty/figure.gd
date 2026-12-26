extends "res://kit/piece.gd"
## A fighter with the size and colours of the kit's stand-in, but free: any pose, a face, a tilt.
## A pose is the kit's own set of points: x forward, y up, feet at 0. Only draws, keeps nothing.
const SKIN := Color("d9a074")

static func stand(clock: float, slot: int) -> Dictionary:
	var b := sin(clock * 0.08 + slot * 2.0) * 1.6
	return {"hip": Vector2(-2, 86), "chest": Vector2(2, 134 + b), "head": Vector2(7, 163 + b),
		"hand_a": Vector2(28, 100 + b), "hand_b": Vector2(-20, 96 + b), "foot_a": Vector2(20, 7), "foot_b": Vector2(-22, 7)}

## The pose between a and b: change pose over some ticks, never in one.
static func between(a: Dictionary, b: Dictionary, u: float) -> Dictionary:
	var out := {}
	for k: String in a:
		var from: Vector2 = a[k]
		var to: Vector2 = b[k]
		out[k] = from.lerp(to, u)
	return out

static func _v(p: Vector2) -> Vector2:
	return Vector2(p.x, -p.y)

static func person(c: CanvasItem, at: Vector2, dir: float, p: Dictionary, slot: int, mood: String, clock: float, tilt := 0.0, pull := 0.0) -> void:
	var cloth: Color = Hero.CLOTH[slot]
	var trim: Color = Hero.TRIM[slot]
	var dark := cloth.darkened(0.35)
	c.draw_set_transform(at, tilt, Vector2(dir, 1))
	var hip := _v(p.hip)
	var chest := _v(p.chest)
	var head := _v(p.head)
	var hand_a := _v(p.hand_a)
	var hand_b := _v(p.hand_b)
	var foot_a := _v(p.foot_a)
	var foot_b := _v(p.foot_b)
	var sh_b := chest + Vector2(-9, 3)
	var elbow_b := Kit.joint(sh_b, hand_b, 36, 36, -1)
	Kit.limb(c, sh_b, elbow_b, 9, 8, SKIN.darkened(0.18))
	Kit.limb(c, elbow_b, hand_b, 8, 7, SKIN.darkened(0.18))
	Kit.disc(c, hand_b, 9, trim.darkened(0.2))
	for leg in [[hip + Vector2(-7, 0), foot_b, dark.darkened(0.2), trim.darkened(0.25)], [hip + Vector2(6, 0), foot_a, dark, trim]]:
		var top: Vector2 = leg[0]
		var foot: Vector2 = leg[1]
		var col: Color = leg[2]
		var shoe: Color = leg[3]
		var knee := Kit.joint(top, foot, 43, 43, 1)
		Kit.limb(c, top, knee, 14, 11, col)
		Kit.limb(c, knee, foot, 11, 8, col)
		Kit.limb(c, foot, foot + Vector2(13, 1), 8, 6, shoe)
	Kit.limb(c, hip, chest, 16, 21, cloth)
	c.draw_line(hip + Vector2(-15, -5), hip + Vector2(15, -5), trim, 6)
	for i in 2:   # the ends of the head band blow with the wind
		var w := sin(clock * 0.2 + i) * 5.0
		var tail := PackedVector2Array([head + Vector2(-15, -5), head + Vector2(-27, 2 + i * 6 - w * 0.4), head + Vector2(-40 + pull * 6.0, 6 + i * 9 - w)])
		c.draw_polyline(tail, Kit.INK, 8)
		c.draw_polyline(tail, trim, 4)
	Kit.limb(c, chest + Vector2(2, -12), head, 7, 7, SKIN)
	Kit.disc(c, head, 17, SKIN)
	c.draw_line(head + Vector2(-17, -6), head + Vector2(16, -9), trim, 7)
	face(c, head, mood)
	var sh_a := chest + Vector2(7, 3)
	var elbow_a := Kit.joint(sh_a, hand_a, 36, 36, -1)
	Kit.limb(c, sh_a, elbow_a, 10, 9, SKIN)
	Kit.limb(c, elbow_a, hand_a, 9, 8, SKIN)
	Kit.disc(c, hand_a, 10, trim)
	c.draw_set_transform(Vector2.ZERO)

static func face(c: CanvasItem, head: Vector2, mood: String) -> void:
	var a := head + Vector2(3, -1)
	var b := head + Vector2(12, -1)
	match mood:
		"happy":
			for e in [a, b]:
				c.draw_arc(e, 3.0, PI, TAU, 6, Kit.INK, 2.0)
			c.draw_colored_polygon(PackedVector2Array([head + Vector2(1, 5), head + Vector2(14, 5), head + Vector2(8, 13)]), Color("6b1626"))
		"shock":
			for e in [a, b]:
				c.draw_circle(e, 4.6, Kit.INK)
				c.draw_circle(e, 3.4, Color.WHITE)
				c.draw_circle(e, 1.3, Kit.INK)
			c.draw_circle(head + Vector2(8, 9), 4.0, Color("6b1626"))
		"dizzy":
			for e in [a, b]:
				c.draw_line(e + Vector2(-3, -3), e + Vector2(3, 3), Kit.INK, 2)
				c.draw_line(e + Vector2(3, -3), e + Vector2(-3, 3), Kit.INK, 2)
			c.draw_polyline(PackedVector2Array([head + Vector2(1, 9), head + Vector2(5, 7), head + Vector2(9, 10), head + Vector2(13, 8)]), Kit.INK, 2)
		_:
			c.draw_circle(a, 2.2, Kit.INK)
			c.draw_circle(b, 2.2, Kit.INK)
			c.draw_line(head + Vector2(4, 8), head + Vector2(12, 7), Kit.INK, 2)

## The same fighter seen from the front: hand_l, hand_r, foot_l, foot_r are left and right on the screen.
static func front(c: CanvasItem, at: Vector2, p: Dictionary, slot: int, mood: String, size: float, clock: float) -> void:
	var cloth: Color = Hero.CLOTH[slot]
	var trim: Color = Hero.TRIM[slot]
	c.draw_set_transform(at, 0.0, Vector2(size, size))
	var hip := _v(p.hip)
	var chest := _v(p.chest)
	var head := _v(p.head)
	var up := (chest - hip).normalized()
	var side := Vector2(-up.y, up.x)        # to the right of the body when it stands
	for e in [[-1.0, p.foot_l], [1.0, p.foot_r]]:
		var k: float = e[0]
		var foot_up: Vector2 = e[1]
		var foot := _v(foot_up)
		var top := hip + side * 9.0 * k
		var knee := Kit.joint(top, foot, 42, 42, k)      # knees point outwards
		Kit.limb(c, top, knee, 14, 11, cloth.darkened(0.35))
		Kit.limb(c, knee, foot, 10, 8, SKIN.darkened(0.08))
		Kit.limb(c, foot, foot + Vector2(7 * k, 3), 8, 6, SKIN)
	Kit.limb(c, hip, chest, 19, 25, cloth)
	c.draw_line(hip - side * 17 , hip + side * 17, trim, 7)
	c.draw_line(chest + up * 2 - side * 9, chest + up * 2 + side * 9, trim, 4)
	Kit.limb(c, chest + up * 14, head, 8, 8, SKIN)
	for i in 2:
		var w := sin(clock * 0.2 + i) * 5.0
		c.draw_line(head + side * 15 + up * 3, head + side * (27 + w * 0.5) + Vector2(0, 5 + i * 8), Kit.INK, 8)
		c.draw_line(head + side * 15 + up * 3, head + side * (27 + w * 0.5) + Vector2(0, 5 + i * 8), trim, 4)
	Kit.disc(c, head, 18, SKIN)
	c.draw_line(head + up * 7 - side * 17, head + up * 7 + side * 17, trim, 7)
	face(c, head + Vector2(-7, 0), mood)
	for e in [[-1.0, p.hand_l], [1.0, p.hand_r]]:
		var k: float = e[0]
		var hand_up: Vector2 = e[1]
		var hand := _v(hand_up)
		var top := chest + side * 19.0 * k + up * 2
		var elbow := Kit.joint(top, hand, 34, 34, k)
		Kit.limb(c, top, elbow, 10, 9, SKIN)
		Kit.limb(c, elbow, hand, 9, 8, SKIN)
		Kit.disc(c, hand, 13, Color("fff1d6") if slot == 0 else Color("5fd0ff") if slot == 1 else Hero.TRIM[slot].lightened(0.15))    # gloves
	c.draw_set_transform(Vector2.ZERO)
