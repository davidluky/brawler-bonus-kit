extends "res://kit/piece.gd"
## THE PHOTO BOOTH, a party game for one to four friends in a booth in Curitiba that was made for one.
## Storyboard
##   0 s     The curtain opens. On the wall hang black shapes, a small arrow in the colour of the friend over each.
##   Pose    Left and right move the body. Down and a side: the feet stay, the body leans. Punch holds one arm up, kick one leg,
##           jump makes him small, guard crosses the arms. The more of the shape is filled, the greener its edge.
##   Elbow   Up: whoever stands beside him has to give way.
##   3 2 1   Three lamps under the lens, one after the other. Then a soft light at the edge, a click.
##   Photo   It drops out, still wet: everybody with closed eyes, and a jay that was not there before.
##   Five pictures. Three friends: in the third all change places. Four: the shapes overlap, and the last one is one big shape for all.
##           The last counts double.
##   23 s    The strip comes out, longer and longer, across the street. The best picture, in gold, as large as a house.
const LONGS := [230, 205, 190, 180, 215]
const SHOW := 84                # so long the photo hangs in front
const ENDING := 230
const FLOOR := 452.0
const STEP := 15.0
const REST := {"lean": 0, "arm": 0, "leg": 0, "small": 0, "cross": 0}

func info() -> Dictionary:
	return {"kind": "bonus", "title": "The photo booth", "city": "curitiba", "seconds": 28, "versus": true, "players": 4}

func start() -> void:
	s.luck = rand_int(0, 9999)
	if s.players == 1:
		s.rival = 0
		s.heroes.append(Hero.make(1, 600.0, FLOOR, -1))
	var n: int = s.heroes.size()
	s.me = []
	for i in n:
		var place: int = (i + int(s.luck)) % n
		var x := _place_x(place)
		s.me.append({"place": place, "x": x, "vx": 0.0, "old": 0, "cool": 0, "nudge": 0, "side": 1, "points": 0, "fill": 0.0, "last": 0,
			"now": REST.duplicate(), "soft": {"lean": 0.0, "arm": 0.0, "leg": 0.0, "small": 0.0, "cross": 0.0}, "hit": 0})
	s.round = 0
	s.clock = 0
	s.mode = "pose"             # pose, show, end
	s.goals = []
	s.dots = []
	s.photos = []
	s.pops = []
	s.best = []
	s.gold = 0
	_new_goals()
	_count()

func _gap() -> float:
	return [0.0, 0.0, 250.0, 205.0, 142.0][s.heroes.size()]

func _place_x(place: int) -> float:
	return 480.0 + (place - (s.heroes.size() - 1) * 0.5) * _gap()

func _big() -> bool:
	return s.heroes.size() == 4 and s.round == 4

func _count() -> void:
	for i in s.heroes.size():
		s.heroes[i].x = s.me[i].x
		s.heroes[i].y = FLOOR
		if i < s.players:
			s.score[i] = s.me[i].points
		else:
			s.rival = s.me[i].points

## A new shape for each one: never the pose he has now, never two times the same.
func _new_goals() -> void:
	s.goals = []
	s.dots = []
	var turn: int = 1 if s.heroes.size() == 3 and s.round == 2 else 0
	if _big():
		for q in 27:                                        # a big cloud on the wall
			for w in 14:
				var p := Vector2(480.0 - 260.0 + 20.0 * q, FLOOR - 8.0 - 17.0 * w)
				if _in_cloud(p):
					s.dots.append(p)
		for i in s.heroes.size():
			s.me[i].fill = 0.0
		return
	var hard: int = mini(2 + int(s.round / 2), 3)           # how many things are different from standing
	for i in s.heroes.size():
		if turn != 0:
			s.me[i].place = (int(s.me[i].place) + turn) % 3
		var g := REST.duplicate()
		var keys := ["lean", "arm", "leg", "small", "cross"]
		for k in hard:
			var key: String = keys[rand_int(0, keys.size() - 1)]
			keys.erase(key)
			g[key] = 1
			if key == "leg":
				keys.erase("small")
			elif key == "small":
				keys.erase("leg")
		if g.lean == 1 and rand_int(0, 1) == 0:
			g.lean = -1
		g.x = _place_x(s.me[i].place) + rand_float(-34.0, 34.0) * (1.6 if s.heroes.size() < 4 else 0.8)
		s.goals.append(g)
		s.me[i].fill = 0.0
		var soft := {}
		for key in REST:
			soft[key] = float(g[key])
		var bones := _bones(soft)
		var dots := []
		for q in 15:
			for w in 15:
				var p := Vector2(-105.0 + STEP * q, -6.0 - STEP * w)
				if _inside(bones, p):
					dots.append(p)
		s.dots.append(dots)

func _in_cloud(p: Vector2) -> bool:
	for b in [Vector3(300, 60, 62), Vector3(390, 78, 82), Vector3(480, 100, 98), Vector3(575, 76, 80), Vector3(660, 58, 60), Vector3(430, 150, 66), Vector3(530, 146, 66)]:
		if p.distance_to(Vector2(b.x, FLOOR - b.y)) < b.z and p.y < FLOOR:
			return true
	return false

## The body as a list of round bones: [from, to, how thick at the start, at the end, which part]. Seen from the front, feet at 0.
func _bones(p: Dictionary) -> Array:
	var low: float = 40.0 * p.small
	var hip := Vector2(9.0 * p.lean, -86.0 + low)
	var tilt: float = 0.52 * p.lean
	var up := Vector2(sin(tilt), -cos(tilt))
	var out := Vector2(cos(tilt), sin(tilt))
	var chest := hip + up * 47.0
	var head := hip + up * 82.0
	var knee_l := Vector2(-15.0 - 17.0 * p.small, -45.0 + 7.0 * p.small)
	var foot_l := Vector2(-17.0 - 6.0 * p.small, -7.0)
	var knee_r := Vector2(15.0 + 17.0 * p.small, -45.0 + 7.0 * p.small).lerp(Vector2(50.0, -82.0), p.leg)
	var foot_r := Vector2(17.0 + 6.0 * p.small, -7.0).lerp(Vector2(84.0, -54.0), p.leg)
	var root_l := chest - out * 14.0 + Vector2(0, -2)
	var root_r := chest + out * 14.0 + Vector2(0, -2)
	var hand_l := (root_l - out * 26.0 - up * 50.0).lerp(chest + out * 13.0 - up * 12.0, p.cross)
	var elbow_l := (root_l - out * 21.0 - up * 22.0).lerp(root_l - out * 17.0 - up * 25.0, p.cross)
	var hand_r := (root_r + out * 26.0 - up * 50.0).lerp(chest - out * 13.0 - up * 5.0, p.cross * (1.0 - p.arm)).lerp(root_r + out * 26.0 + up * 62.0, p.arm)
	var elbow_r := (root_r + out * 21.0 - up * 22.0).lerp(root_r + out * 17.0 - up * 25.0, p.cross * (1.0 - p.arm)).lerp(root_r + out * 24.0 + up * 27.0, p.arm)
	return [
		[hip + Vector2(-7, 0), knee_l, 14.0, 12.0, "leg"], [knee_l, foot_l, 12.0, 8.0, "leg"], [foot_l, foot_l + Vector2(-9, 1), 8.0, 7.0, "shoe"],
		[hip + Vector2(7, 0), knee_r, 14.0, 12.0, "leg"], [knee_r, foot_r, 12.0, 8.0, "leg"], [foot_r, foot_r + Vector2(9, 1), 8.0, 7.0, "shoe"],
		[hip, chest, 17.0, 22.0, "shirt"], [chest + up * 14.0, head, 7.0, 7.0, "skin"], [head, head, 18.0, 18.0, "head"],
		[root_l, elbow_l, 10.0, 9.0, "skin"], [elbow_l, hand_l, 9.0, 8.0, "skin"], [hand_l, hand_l, 11.0, 11.0, "hand"],
		[root_r, elbow_r, 10.0, 9.0, "skin"], [elbow_r, hand_r, 9.0, 8.0, "skin"], [hand_r, hand_r, 11.0, 11.0, "hand"]]

func _inside(bones: Array, p: Vector2) -> bool:
	for b in bones:
		var a: Vector2 = b[0]
		var d: Vector2 = b[1] - a
		var l := d.length_squared()
		var u := 0.0 if l < 0.01 else clampf((p - a).dot(d) / l, 0.0, 1.0)
		if p.distance_squared_to(a + d * u) < pow(lerpf(b[2], b[3], u) + 1.5, 2.0):
			return true
	return false

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 78)
	s.clock += 1
	var hands := []
	for i in s.heroes.size():
		hands.append(inputs[i] if i < s.players else _think(i))
	if s.mode == "end":
		_ending()
		return
	for i in s.heroes.size():
		_pose(i, hands[i])
	_crowd()
	if s.mode == "show":
		if s.clock >= SHOW:
			s.round += 1
			s.clock = 0
			if s.round >= LONGS.size():
				s.mode = "end"
				_decide()
				return
			s.mode = "pose"
			_new_goals()
			play("shape")
		_count()
		return
	var left: int = LONGS[s.round] - s.clock
	if not _big():
		if s.t % 4 < s.heroes.size():
			_measure(s.t % 4)
	elif s.t % 6 == 0:
		_measure_all()
	if left in [90, 60, 30]:
		play("tick")
	if left == 0:
		_click()
	_count()

func _pose(i: int, input: int) -> void:
	var m: Dictionary = s.me[i]
	var pressed: int = input & ~int(m.old)
	m.old = input
	m.cool = maxi(int(m.cool) - 1, 0)
	m.nudge = maxi(int(m.nudge) - 1, 0)
	m.hit = maxi(int(m.hit) - 1, 0)
	var dx := int(input & Kit.RIGHT != 0) - int(input & Kit.LEFT != 0)
	var stay: bool = input & Kit.DOWN != 0
	if dx != 0:
		m.side = dx
	m.now.lean = dx if stay else 0
	m.now.arm = int(input & Kit.PUNCH != 0)
	m.now.leg = int(input & Kit.KICK != 0 and input & Kit.JUMP == 0)
	m.now.small = int(input & Kit.JUMP != 0)
	m.now.cross = int(input & Kit.GUARD != 0)
	for key in REST:
		m.soft[key] = lerpf(m.soft[key], m.now[key], 0.24)
	var go: float = 0.0 if stay else (3.6 if s.heroes.size() == 3 and s.round == 2 else 2.7) * dx * (0.45 if m.now.small == 1 or m.now.leg == 1 else 1.0)
	m.vx = lerpf(m.vx, go, 0.3)
	m.x = clampf(m.x + m.vx, 130.0, 830.0)
	if pressed & Kit.UP and m.cool == 0:                    # the elbow
		m.cool = 75
		m.nudge = 14
		play("elbow")
		for j in s.heroes.size():
			var o: Dictionary = s.me[j]
			var gap: float = o.x - m.x
			if j != i and absf(gap) < 150.0:
				o.vx += 8.5 * (signf(gap) if gap != 0.0 else 1.0) * (1.0 - absf(gap) / 220.0)
				o.hit = 24

func _crowd() -> void:
	for i in s.heroes.size():
		for j in i:
			var a: Dictionary = s.me[j]
			var b: Dictionary = s.me[i]
			var gap: float = 54.0 - absf(a.x - b.x)
			if gap > 0.0:
				var way := 1.0 if b.x > a.x or b.x == a.x and b.place > a.place else -1.0
				if s.heroes.size() == 3 and s.round == 2:
					continue                                # everybody changes places: they squeeze past each other
				a.x = clampf(a.x - way * gap * 0.12, 130.0, 830.0)
				b.x = clampf(b.x + way * gap * 0.12, 130.0, 830.0)

func _measure(i: int) -> void:
	var m: Dictionary = s.me[i]
	var bones := _bones(m.soft)
	var shift: float = s.goals[i].x - m.x
	var n := 0
	for p in s.dots[i]:
		if _inside(bones, p + Vector2(shift, 0)):
			n += 1
	m.fill = float(n) / maxi(s.dots[i].size(), 1)

## The big shape: every piece of it belongs to whoever covers it, and to nobody alone if two do.
func _measure_all() -> void:
	var sum := []
	var bones := []
	for m in s.me:
		sum.append(0.0)
		bones.append(_bones(m.soft))
	for p in s.dots:
		var who := []
		for i in s.heroes.size():
			if absf(p.x - s.me[i].x) < 110.0 and _inside(bones[i], p - Vector2(s.me[i].x, FLOOR)):
				who.append(i)
		for i in who:
			sum[i] += 1.0 / who.size()
	for i in s.heroes.size():
		s.me[i].fill = clampf(sum[i] / 33.0, 0.0, 1.0)

## From how much is covered to 0..100: a body that only stands there covers half of any shape, and that is worth nearly nothing.
func _worth(i: int) -> int:
	if _big():
		return int(roundf(100.0 * s.me[i].fill))
	var u := clampf((s.me[i].fill - 0.55) / 0.41, 0.0, 1.0)
	return int(roundf(100.0 * pow(u, 1.35)))

func _click() -> void:
	if _big():
		_measure_all()
	else:
		for i in s.heroes.size():
			_measure(i)
	s.mode = "show"
	s.clock = 0
	play("click")
	var photo := {"who": [], "jay": rand_float(0.12, 0.88), "sort": rand_int(0, 2), "sum": 0, "best": 0}
	var top := -1
	for i in s.heroes.size():
		top = maxi(top, _worth(i))
	for i in s.heroes.size():
		var m: Dictionary = s.me[i]
		var n := _worth(i)
		m.last = n
		if n == top and n > 0:                              # the best of this one
			n += 20
			photo.best = i
		if s.round == LONGS.size() - 1:
			n *= 2
		m.points += n
		photo.sum += n
		photo.who.append({"i": i, "x": m.x, "soft": m.soft.duplicate(), "oops": m.hit > 0 or m.last < 45})
		s.pops.append({"x": m.x, "y": 424.0 - 24.0 * (int(m.place) % 2), "t": 0, "n": n, "who": i})
	s.photos.append(photo)

func _decide() -> void:
	var top := -1
	for m in s.me:
		top = maxi(top, m.points)
	for i in s.me.size():
		if s.me[i].points == top:
			s.best.append(i)
	var most := -1
	for q in s.photos.size():                               # the winner gets the picture in which he looks best
		var n: int = 1000 * int(s.photos[q].best in s.best) + s.photos[q].sum
		if n > most:
			most = n
			s.gold = q
	play("strip")
	_count()

func _ending() -> void:
	if s.clock == 96:
		play("cheer")
	for i in s.me.size():
		for key in REST:
			s.me[i].soft[key] = lerpf(s.me[i].soft[key], 0.0, 0.1)

func finished() -> bool:
	return s.mode == "end" and s.clock >= ENDING

# ---------------------------------------------------------------- the automatic players

func bot(p: int) -> int:
	return _think(p)

func _think(i: int) -> int:
	var m: Dictionary = s.me[i]
	var own: int = i * 97 + int(s.luck)
	var n: int = int(s.round) * 31 + own
	if s.mode != "pose" or s.clock < 14 + int(22.0 * Kit.noise(n)):
		return 0
	var left: int = LONGS[s.round] - s.clock
	var out := 0
	if _big():
		var goal: float = 480.0 + (m.place - 1.5) * 96.0 + 36.0 * (Kit.noise(n + int(s.clock / 50)) - 0.5)
		if absf(goal - m.x) > 8.0:
			out |= Kit.RIGHT if goal > m.x else Kit.LEFT
		if s.clock > 60 + int(50.0 * Kit.noise(n + 1)):
			out |= Kit.KICK if Kit.noise(n + 2) < 0.8 else 0
			out |= Kit.PUNCH if Kit.noise(n + 3) < 0.5 else 0
		if m.cool == 0 and left < 120 and s.clock % 30 == int(29.0 * Kit.noise(n + 4)):
			out |= Kit.UP
		return out
	var g: Dictionary = s.goals[i]
	var at: float = g.x + 13.0 * (Kit.noise(n + 5) - 0.5) * 2.0
	if absf(at - m.x) > 5.0:
		out |= Kit.RIGHT if at > m.x else Kit.LEFT
	elif g.lean != 0 and s.clock > 40 + int(50.0 * Kit.noise(n + 6)):
		if Kit.noise(n + 7) > 0.1:
			out |= Kit.DOWN | (Kit.RIGHT if g.lean > 0 else Kit.LEFT)
	var lost := 0.10 + 0.10 * Kit.noise(own + 8)            # what he does not see
	if s.players == 1 and i == 1:
		lost = 0.22
	var k := 0
	for key in ["arm", "leg", "small", "cross"]:
		k += 1
		var want: bool = g[key] == 1
		if Kit.noise(n * 5 + k) < lost:
			want = not want and key != "small"
		if want and absf(at - m.x) < 45.0 and s.clock > 34 + int(76.0 * Kit.noise(n + 10 + k)):
			out |= [0, Kit.PUNCH, Kit.KICK, Kit.JUMP, Kit.GUARD][k]
	if m.cool == 0 and left < 40 and left > 3 and s.clock % 12 == int(11.0 * Kit.noise(n + 20)) and Kit.noise(n + 21) < 0.35:
		for j in s.heroes.size():
			if j != i and absf(s.me[j].x - m.x) < 150.0:
				return out | Kit.UP
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	_booth(c)
	if s.mode != "end":
		_shapes(c)
	var order := range(s.heroes.size())
	for i: int in order:
		var m: Dictionary = s.me[i]
		if s.mode == "end" and s.clock > 60:
			break
		Kit.shadow(c, Vector2(m.x, FLOOR + 3.0), 92.0)
		var mood := "look"
		if s.mode == "show":
			mood = "shut" if s.clock < 26 else "glad" if m.last > 70 else "sad" if m.last < 35 else "look"
		elif m.hit > 0:
			mood = "ooh"
		var soft: Dictionary = m.soft
		if m.nudge > 0:
			soft = soft.duplicate()
			soft.cross = 0.0
		_figure(c, Vector2(m.x, FLOOR), 1.0, soft, i, mood, Kit.swell(m.nudge / 14.0))
	_front(c)
	if s.mode == "pose":
		for i in s.heroes.size():
			var m: Dictionary = s.me[i]
			if s.t < 100:
				var tip := Vector2(m.x, FLOOR - 192.0 - 6.0 * absf(sin(s.t * 0.12)))
				Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[i])
	if s.mode == "show":
		if s.clock < 16:                                    # a soft light at the edge, no white picture
			var a := 0.5 * (1.0 - Kit.span(s.clock, 0, 16))
			for q in 5:
				var w := 22.0 * (5 - q)
				c.draw_rect(Rect2(0, 0, 960, w), Color(1, 1, 0.92, a * 0.3))
				c.draw_rect(Rect2(0, 540 - w, 960, w), Color(1, 1, 0.92, a * 0.3))
				c.draw_rect(Rect2(0, 0, w, 540), Color(1, 1, 0.92, a * 0.3))
				c.draw_rect(Rect2(960 - w, 0, w, 540), Color(1, 1, 0.92, a * 0.3))
		if s.clock > 14:
			var u := Kit.overshoot(Kit.span(s.clock, 14, 32))
			var off := Kit.ease_in(Kit.span(s.clock, 70, 84))
			_photo(c, s.photos[-1], Vector2(480.0, lerpf(-190.0, 262.0, u) + 480.0 * off), 0.58, 0.10 * (1.0 - u) - 0.03 + 0.5 * off, true, 1.0 - Kit.span(s.clock, 28, 46))
	if s.mode == "end":
		_strip(c)
	for p in s.pops:
		var up := Kit.ease_out(Kit.span(p.t, 0, 22))
		Kit.text(c, "+%d" % p.n, Vector2(p.x, p.y - 12.0 * up), 26 + int(p.n / 9.0), Color(Hero.CLOTH[p.who].lightened(0.4), 1.0 - Kit.span(p.t, 62, 78)))

## The booth from inside: a pale wall, a curtain on both sides, the lens and three lamps above.
func _booth(c: CanvasItem) -> void:
	c.draw_rect(Rect2(0, 470, 960, 70), Color("8f8a98"))
	for q in 9:
		c.draw_rect(Rect2(120.0 * q - 30.0, 474, 116, 28), Color("a19cab"))
	c.draw_rect(Rect2(66, 96, 828, 384), Kit.INK)
	c.draw_rect(Rect2(72, 102, 816, 372), Color("d8434c"))
	c.draw_rect(Rect2(72, 102, 816, 9), Color("f0727a"))
	c.draw_rect(Rect2(98, 178, 764, 290), Kit.INK)
	c.draw_rect(Rect2(103, 183, 754, 282), Color("f3e7cf"))
	for q in 16:                                            # faint paper pattern
		for w in 5:
			var at := Vector2(126.0 + 47.0 * q + 23.0 * (w % 2), 206.0 + 46.0 * w)
			c.draw_circle(at, 4.0, Color("e6d5b6"))
	c.draw_rect(Rect2(103, 446, 754, 19), Color("b98a5e"))
	c.draw_line(Vector2(103, 446), Vector2(857, 446), Kit.INK, 3.0)
	# lamps along the frame
	for q in 21:
		var on := 0.5 + 0.5 * sin(s.t * 0.08 + q * 1.1)
		Kit.disc(c, Vector2(92.0 + 38.8 * q, 168), 6.0, Color("ffd76a").lerp(Color("fff7dc"), on), 2.5)
	# the lens
	Kit.box(c, Rect2(412, 104, 136, 52), Color("3f4a5c"), 4.0)
	Kit.disc(c, Vector2(480, 130), 20.0, Color("20262f"), 4.0)
	var wide := 9.0
	if s.mode == "show":
		wide = lerpf(2.0, 9.0, Kit.span(s.clock, 0, 20))
	c.draw_circle(Vector2(480, 130), 15.0, Color("5f86b8"))
	c.draw_circle(Vector2(480, 130), wide, Kit.INK)
	c.draw_circle(Vector2(474, 124), 4.0, Color.WHITE)
	var left: int = LONGS[mini(int(s.round), 4)] - s.clock if s.mode == "pose" else 999
	for q in 3:
		var on: bool = left <= 90 - 30 * q and left > 0
		for side in [-1.0, 1.0]:
			var at := Vector2(480.0 + side * (102.0 - 26.0 * q + 0.0), 130)
			if q == 2:
				at = Vector2(480.0 + side * 50.0, 130)
			c.draw_circle(at, 13.0, Color(1.0, 0.8, 0.3, 0.45 if on else 0.0))
			Kit.disc(c, at, 7.0, Color("ff5a4a") if on else Color("6a4048"), 2.5)
	if left <= 90 and left > 0:
		var n := int(ceilf(left / 30.0))
		var beat := 1.0 - (left % 30) / 30.0
		Kit.text(c, "%d" % n, Vector2(480, 210), 46 + int(12.0 * (1.0 - Kit.span(beat, 0.0, 0.4))), Color("d8434c"))

func _front(c: CanvasItem) -> void:
	for side in [-1.0, 1.0]:                                # the curtain
		for q in 5:
			var x: float = 480.0 + side * (412.0 - 15.0 * q)
			var sway := 3.0 * sin(s.t * 0.05 + q) * 1.0
			var open := Kit.ease_io(Kit.span(s.t, 0, 34)) if s.t < 40 else 1.0
			x -= side * 60.0 * q * (1.0 - open)
			Kit.shape(c, PackedVector2Array([Vector2(x - 10, 166), Vector2(x + 10, 166), Vector2(x + 12 + sway, 476), Vector2(x - 12 + sway, 476)]), Color("2f8f8a") if q % 2 == 0 else Color("257772"), 3.0)
	Kit.shadow(c, Vector2(838, 500), 60.0)                  # the stool that turns
	var a: float = s.t * 0.04
	c.draw_line(Vector2(838, 498), Vector2(838, 468), Kit.INK, 11.0)
	c.draw_line(Vector2(838, 498), Vector2(838, 468), Color("cfd8de"), 5.5)
	c.draw_set_transform(Vector2(838, 464), 0.0, Vector2(1.0, 0.32))
	Kit.disc(c, Vector2.ZERO, 28.0, Color("d8434c"), 6.0)
	c.draw_line(Vector2.ZERO, Vector2(cos(a), sin(a)) * 24.0, Color("f0a0a4"), 6.0)
	c.draw_set_transform(Vector2.ZERO)

func _shapes(c: CanvasItem) -> void:
	if _big():
		var all := 0.0
		for m in s.me:
			all += m.fill * 0.25
		var pop := Kit.overshoot(Kit.span(s.clock, 0, 14))
		var edge := Color("e8484f").lerp(Color("4fd05a"), Kit.span(all, 0.3, 0.9))
		for layer in 2:
			for b in [Vector3(300, 60, 62), Vector3(390, 78, 82), Vector3(480, 100, 98), Vector3(575, 76, 80), Vector3(660, 58, 60), Vector3(430, 150, 66), Vector3(530, 146, 66)]:
				c.draw_circle(Vector2(480.0 + (b.x - 480.0) * pop, FLOOR - b.y * pop), (b.z + (7.0 if layer == 0 else 0.0)) * pop, edge if layer == 0 else Color("2b2436"))
		c.draw_rect(Rect2(103, FLOOR, 754, 13), Color("b98a5e"))
		return
	for i in s.goals.size():
		var g: Dictionary = s.goals[i]
		var soft := {}
		for key in REST:
			soft[key] = float(g[key])
		var pop := Kit.overshoot(Kit.span(s.clock, 0, 14)) if s.mode == "pose" else 1.0
		var at := Vector2(g.x, FLOOR)
		var bones := _bones(soft)
		var good := Kit.span(s.me[i].fill, 0.55, 0.95)
		var edge := Color("e8484f").lerp(Color("ffd23f"), Kit.span(good, 0.0, 0.5)).lerp(Color("4fd05a"), Kit.span(good, 0.5, 1.0))
		for layer in 3:
			var grow: float = [9.0, 5.5, 0.0][layer]
			var col: Color = [Hero.CLOTH[i].darkened(0.1), edge, Color("2b2436")][layer]
			for b in bones:
				_bar(c, at + b[0] * pop, at + b[1] * pop, (b[2] + grow) * pop, (b[3] + grow) * pop, col)
		var tip := Vector2(g.x, FLOOR - 212.0)              # whose shape is it
		if s.clock < 90 and s.mode == "pose" and s.round > 0:
			tip.y -= 6.0 * absf(sin(s.t * 0.12))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-10, -15), tip + Vector2(10, -15)]), Hero.CLOTH[i])

func _bar(c: CanvasItem, a: Vector2, b: Vector2, ra: float, rb: float, col: Color) -> void:
	c.draw_circle(a, ra, col)
	if a.distance_to(b) < 0.5:
		return
	c.draw_circle(b, rb, col)
	var side := (b - a).normalized().orthogonal()
	c.draw_colored_polygon(PackedVector2Array([a + side * ra, b + side * rb, b - side * rb, a - side * ra]), col)

## A fighter from the front, in any pose and any size.
func _figure(c: CanvasItem, at: Vector2, size: float, soft: Dictionary, i: int, mood: String, elbow := 0.0) -> void:
	var bones := _bones(soft)
	var cloth: Color = Hero.CLOTH[i]
	var trim: Color = Hero.TRIM[i]
	var skin := Color("d9a074")
	var line := 3.0 * maxf(size, 0.5)
	if elbow > 0.0:                                         # both elbows out
		for q in [0, 1]:
			var k: int = 9 + 3 * q
			var side := -1.0 if q == 0 else 1.0
			var root: Vector2 = bones[k][0]
			var tip := root + Vector2(side * (26.0 + 26.0 * elbow), 4.0)
			bones[k][1] = tip
			bones[k + 1][0] = tip
			bones[k + 1][1] = root + Vector2(side * 14.0, 26.0)
			bones[k + 2][0] = bones[k + 1][1]
			bones[k + 2][1] = bones[k + 1][1]
	for b in bones:
		var a: Vector2 = at + b[0] * size
		var e: Vector2 = at + b[1] * size
		var col: Color = {"leg": cloth.darkened(0.35), "shoe": trim, "shirt": cloth, "skin": skin, "head": skin, "hand": trim}[b[4]]
		if b[4] in ["head", "hand"]:
			if b[4] == "head":
				for q in 2:                                 # the ends of the band behind the head
					var wave := sin(s.t * 0.15 + q) * 4.0
					var tail := PackedVector2Array([a + Vector2(-14, -6) * size, a + Vector2(-27, 2 + 7 * q + wave * 0.4) * size, a + Vector2(-38, 10 + 9 * q + wave) * size])
					c.draw_polyline(tail, Kit.INK, 7.5 * size)
					c.draw_polyline(tail, trim, 4.0 * size)
			Kit.disc(c, a, b[2] * size, col, line)
			if b[4] == "head":
				_face(c, a, size, i, mood, trim)
			continue
		Kit.limb(c, a, e, b[2] * size, b[3] * size, col, line)
		if b[4] == "shirt":
			var out: Vector2 = (e - a).normalized().orthogonal() * 16.0 * size
			c.draw_line(a - out, a + out, trim, 6.0 * size)

func _face(c: CanvasItem, head: Vector2, size: float, i: int, mood: String, trim: Color) -> void:
	c.draw_line(head + Vector2(-17, -7) * size, head + Vector2(17, -7) * size, trim, 7.0 * size)
	var look := 0.0
	if s.players == 1 and i == 1:                           # very serious, and to the wrong side
		look = 3.0
		if mood in ["look", "glad"]:
			mood = "proud"
	for q in [-1.0, 1.0]:
		var e := head + Vector2(6.5 * q + look, 2.0) * size
		if mood == "shut":
			c.draw_line(e + Vector2(-4, 0) * size, e + Vector2(4, 1.0 * q) * size, Kit.INK, 2.8 * size)
			continue
		if mood == "glad":
			c.draw_arc(e + Vector2(0, 2) * size, 4.2 * size, PI, TAU, 8, Kit.INK, 2.8 * size)
			continue
		var r := 5.6 if mood == "ooh" else 4.2
		c.draw_circle(e, (r + 1.6) * size, Kit.INK)
		c.draw_circle(e, r * size, Color.WHITE)
		c.draw_circle(e + Vector2(look * 0.8, -1.5 if look == 0.0 and mood == "look" else 0.6) * size, 2.0 * size, Kit.INK)
		if mood == "proud":
			c.draw_line(e + Vector2(-5, -5) * size, e + Vector2(5, -6) * size, Kit.INK, 2.8 * size)
	var mouth := head + Vector2(look, 10.0) * size
	if mood == "glad":
		c.draw_arc(mouth + Vector2(0, -3) * size, 5.0 * size, 0.2, PI - 0.2, 8, Kit.INK, 2.6 * size)
	elif mood == "sad":
		c.draw_arc(mouth + Vector2(0, 3) * size, 4.5 * size, PI, TAU, 8, Kit.INK, 2.6 * size)
	elif mood in ["ooh", "shut"]:
		c.draw_circle(mouth, 3.6 * size, Kit.INK)
	else:
		c.draw_line(mouth + Vector2(-4, 0) * size, mouth + Vector2(4, 0) * size, Kit.INK, 2.6 * size)

## A photo with a white rim. In it are the poses of that moment, all eyes shut, and the guest.
func _photo(c: CanvasItem, photo: Dictionary, at: Vector2, size: float, turn: float, rim: bool, wet: float, gold := false) -> void:
	var left := 1e9
	var right := -1e9
	for w in photo.who:
		left = minf(left, w.x)
		right = maxf(right, w.x)
	var mid := (left + right) * 0.5
	var wide := 660.0 if s.heroes.size() > 2 else 560.0
	var half := Vector2(wide * 0.5, 160.0) * size
	c.draw_set_transform(at, turn, Vector2.ONE)
	if rim:
		Kit.box(c, Rect2(-half - Vector2(13, 13), half * 2.0 + Vector2(26, 46)), Color("fffaf0"), 4.0)
	c.draw_rect(Rect2(-half, half * 2.0), Color("e9d9b8"))
	for q in 7:
		c.draw_rect(Rect2(-half.x + half.x * 2.0 * q / 7.0, -half.y, half.x / 7.0, half.y * 2.0), Color("dfcba4"))
	c.draw_rect(Rect2(Vector2(-half.x, half.y - 26.0 * size), Vector2(half.x * 2.0, 26.0 * size)), Color("b98a5e"))
	var base := Vector2(0, half.y - 14.0 * size)
	var jay := Vector2(lerpf(-half.x, half.x, photo.jay) * 0.86, -half.y * 0.2)
	if photo.sort == 0:                                     # it looks in from below, or sits on a head, or flies
		jay.y = base.y - 4.0
	elif photo.sort == 1:
		var w: Dictionary = photo.who[int(photo.jay * 0.999 * photo.who.size())]
		var b: Array = _bones(w.soft)
		jay = base + (Vector2(w.x - mid, 0) + b[8][0] + Vector2(0, -16)) * size
	c.draw_set_transform(at + jay.rotated(turn), turn, Vector2.ONE * size * 1.25)
	Kit.Art.put(c, "south", "jay_flying" if photo.sort == 2 else "jay", Vector2.ZERO)
	c.draw_set_transform(at, turn, Vector2.ONE)
	for w in photo.who:
		_figure(c, base + Vector2((w.x - mid) * size, 0), size, w.soft, w.i, "ooh" if w.oops else "glad" if gold and w.i in s.best else "shut")
	if wet > 0.0:                                           # it is still wet: brown, and drops
		c.draw_rect(Rect2(-half, half * 2.0), Color(0.45, 0.33, 0.25, 0.75 * wet))
		for q in 5:
			c.draw_circle(Vector2(-half.x + half.x * (0.2 + 0.4 * q), half.y + 34.0 + 20.0 * fmod(s.clock * 0.05 + q * 0.3, 1.0)), 4.0, Color(0.7, 0.88, 1.0, wet))
	if gold:
		for layer in 2:
			var w := 26.0 if layer == 0 else 18.0
			var col := Kit.INK if layer == 0 else Color("ffc928")
			c.draw_rect(Rect2(-half - Vector2(9, 9), half * 2.0 + Vector2(18, 18)), col, false, w)
		c.draw_rect(Rect2(-half - Vector2(15, 15), half * 2.0 + Vector2(30, 30)), Color("fff0a0"), false, 3.0)
		for q in 4:
			var corner := Vector2(half.x + 9.0, half.y + 9.0) * Vector2(-1 if q % 2 == 0 else 1, -1 if q < 2 else 1)
			Kit.disc(c, corner, 17.0, Color("ffd95a"), 4.0)
			c.draw_circle(corner + Vector2(-4, -4), 5.0, Color("fff6c8"))
	c.draw_set_transform(Vector2.ZERO)

## The strip rolls out over the street; then the best one comes, as large as a house.
func _strip(c: CanvasItem) -> void:
	var u := Kit.ease_out(Kit.span(s.clock, 4, 80))
	var gone := Kit.ease_io(Kit.span(s.clock, 92, 118))
	var end := lerpf(-60.0, 990.0, u)
	var y := 300.0 + 330.0 * gone
	if gone < 1.0:
		c.draw_rect(Rect2(-10, y - 70, end + 10, 140), Kit.INK)
		c.draw_rect(Rect2(-10, y - 65, end + 6, 130), Color("fffaf0"))
		for q in s.photos.size():
			var x: float = end - 104.0 - 196.0 * q
			if x > -120.0:
				_photo(c, s.photos[q], Vector2(x, y), 0.27 if s.heroes.size() > 2 else 0.31, 0.02 * sin(q * 2.0), false, 0.0)
		for q in 3:                                         # the roll at the end
			c.draw_circle(Vector2(end, y), maxf(78.0 - 22.0 * q - 40.0 * u, 0.1), Kit.INK)
			c.draw_circle(Vector2(end, y), maxf(74.0 - 22.0 * q - 40.0 * u, 0.1), Color("fffaf0").darkened(0.08 * q))
	var big := Kit.overshoot(Kit.span(s.clock, 96, 124))
	if big > 0.0:
		for q in 14:
			var a: float = TAU * q / 14.0 + s.clock * 0.008
			c.draw_colored_polygon(PackedVector2Array([Vector2(480, 290), Vector2(480, 290) + Vector2(cos(a), sin(a)) * 620.0, Vector2(480, 290) + Vector2(cos(a + 0.2), sin(a + 0.2)) * 620.0]), Color(1.0, 0.9, 0.5, 0.35 * minf(big, 1.0)))
		_photo(c, s.photos[s.gold], Vector2(480, 296 + 5.0 * sin(s.clock * 0.05)), (1.12 if s.heroes.size() > 2 else 1.22) * big, 0.015 * sin(s.clock * 0.04), false, 0.0, true)
		if s.clock > 118:
			for q in s.best.size():
				Kit.burst(c, Vector2(110.0 + 740.0 * ((q + int(s.clock / 28)) % 2), 120.0 + 60.0 * q), s.clock % 28, 58.0, Hero.CLOTH[s.best[q]].lightened(0.15), q)
			for q in 26:                                    # confetti
				var x := 960.0 * Kit.noise(q + 3)
				var fy := fposmod(Kit.noise(q + 50) * 600.0 + (s.clock - 118) * (2.2 + Kit.noise(q)), 600.0) - 30.0
				if (s.clock - 118) * 3.4 < fy:
					continue
				var tone: Color = Hero.CLOTH[s.best[q % s.best.size()]] if q % 2 == 0 else Color("ffd23f")
				c.draw_rect(Rect2(x - 5, fy - 4 * absf(sin(s.clock * 0.2 + q)), 10, 3 + 8 * absf(sin(s.clock * 0.2 + q))), tone)

func make_sounds() -> Dictionary:
	return {
		"tick": Synth.tone(880, 880, 0.08, 0.28, "square"),
		"click": Synth.mix([Synth.hiss(0.04, 0.6, 0.1), Synth.after(Synth.hiss(0.05, 0.5, 0.2), Synth.tone(1600, 5200, 0.5, 0.07), 0.07), Synth.tone(300, 120, 0.06, 0.4, "square")]),
		"shape": Synth.after(Synth.tone(330, 440, 0.07, 0.22, "triangle"), Synth.tone(440, 660, 0.1, 0.22, "triangle"), 0.07),
		"elbow": Synth.mix([Synth.tone(230, 110, 0.1, 0.45), Synth.hiss(0.05, 0.3, 0.3)]),
		"strip": Synth.mix([Synth.tone(90, 130, 1.2, 0.22, "saw", 0.05), Synth.hiss(1.2, 0.14, 0.4)]),
		"cheer": Synth.after(Synth.mix([Synth.tone(523, 523, 0.2, 0.24, "square"), Synth.tone(659, 659, 0.2, 0.2, "square")]), Synth.mix([Synth.tone(784, 784, 0.8, 0.24, "square"), Synth.tone(1047, 1047, 0.8, 0.18, "square"), Synth.hiss(0.8, 0.12, 0.4)]), 0.2),
	}
