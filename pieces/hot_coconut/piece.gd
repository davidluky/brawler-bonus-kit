extends "res://kit/piece.gd"
## THE HISSING COCONUT, a party game for one to four friends. The beach of Fortaleza at sunset.
## Storyboard
##   0 s     Everybody stands on the street, an arrow over each head. A coconut falls out of the palm on somebody's hands.
##   Hold    It hisses. It grows, it drips, it begins to tremble. Who holds it runs slowly, and sweats.
##   Throw   Press any blow: both arms go up with it. Let go: it flies, and a ring on the floor shows where it comes down.
##           Held for long it flies high and slow, a short tap throws it flat.
##           Thrown away in a panic, it jumps off the other one's chest and comes straight back.
##   Catch   Whoever stands in the ring has it, wanted or not. Step out of the ring and it bounces on to the next one.
##           A blow at the right moment strikes it on in the air.
##   Shake   The last third: it shakes, red from inside, and the drops become a spray. 
##           The longer somebody holds it, the more he collects: a number over the coconut, his with the throw, lost with the bang.
##   Bang    2 ticks white, everything stops for 5. The one who held it stands there black and white, blinks twice, and half
##           a shell slides slowly down over his eyes like a hat. He loses 60, all the others get 20.
##   Four friends: from 9 s on there are two coconuts.
##   18 s    The last one is as big as a person at the end, carried over the head, and counts twice.
##   End     It rains coconut water. The best one stands under it with his mouth open.
const LAST := 945              # from here on the next coconut is the big one
const ENDING := 150
const AFTER := 84               # pause between a bang and the next coconut
const SHAKES := 0.66            # part of its life after which it shakes
const HASTY := 26                # ticks: thrown away faster than this, it comes straight back
const STARTS := {2: [300.0, 660.0], 3: [220.0, 480.0, 740.0], 4: [160.0, 380.0, 580.0, 800.0]}

func info() -> Dictionary:
	return {"kind": "bonus", "title": "The hissing coconut", "city": "fortaleza", "seconds": 27, "versus": true, "players": 4}

func start() -> void:
	s.luck = rand_int(0, 9999)
	if s.players == 1:
		s.rival = 0
		s.heroes.append(Hero.make(1, 660.0, 420.0, -1))
	s.points = []
	s.sad = []                 # ticks since the bang in his hands, or -1
	s.up = []                  # how long the button has been held with a coconut in the hands
	s.taken = []               # how often it was thrown to him from the palm
	var n: int = s.heroes.size()
	for i in n:
		var place: int = (i + int(s.luck)) % n
		var h: Dictionary = s.heroes[i]
		h.x = STARTS[n][place]
		h.y = 392.0 + 56.0 * (place % 2)
		h.dir = 1 if h.x < 480.0 else -1
		s.points.append(100)
		s.sad.append(-1)
		s.up.append(0)
		s.taken.append(0)
	s.nuts = []
	s.bits = []                # shells and drops
	s.pops = []
	s.rounds = 0
	s.next = 20
	s.twin = 0
	s.hold = 0
	s.shake = 0
	s.big = false              # the last one is on its way
	s.over = -1                # the tick of the last bang
	s.best = []
	_count()

func tick(inputs: Array) -> void:
	if s.hold > 0:
		s.hold -= 1
		return
	s.shake = maxi(int(s.shake) - 1, 0)
	for i in s.heroes.size():
		_fighter(i, inputs[i] if i < s.players else _think(i))
	_part()
	for n in s.nuts:
		_nut(n)
	s.nuts = s.nuts.filter(func(n): return n.life > 0)
	if s.over < 0:
		_serve()
	elif s.t - s.over == 60:
		var top: int = s.points.max()
		for i in s.heroes.size():
			if s.points[i] == top:
				s.best.append(i)
				s.sad[i] = -1
				Hero.cheer(s.heroes[i])
		play("cheer")
	for b in s.bits:
		b.t += 1
		b.x += b.vx
		b.z += b.vz
		b.vz -= 0.55
		if b.z < 0.0:
			b.z = 0.0
			b.vz *= -0.35
			b.vx *= 0.6
	s.bits = s.bits.filter(func(b): return b.t < b.long)
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 50)
	_count()

func _count() -> void:
	for i in s.players:
		s.score[i] = s.points[i]
	if s.players == 1:
		s.rival = s.points[1]

func finished() -> bool:
	return s.over >= 0 and s.t - s.over >= ENDING

# ---------------------------------------------------------------- the fighters

func _held(i: int) -> Dictionary:
	for n in s.nuts:
		if n.who == i and n.st == "held":
			return n
	return {}

func _fighter(i: int, input: int) -> void:
	var h: Dictionary = s.heroes[i]
	if s.sad[i] >= 0:
		s.sad[i] += 1
		if s.sad[i] > AFTER and s.over < 0:
			s.sad[i] = -1
		else:
			input = 0
	if s.over >= 0:
		Hero.step(h, 0)
		return
	var nut := _held(i)
	if nut.is_empty():
		s.up[i] = 0
		Hero.step(h, input & ~Kit.GUARD)
		return
	var blow: bool = input & (Kit.PUNCH | Kit.KICK | Kit.JUMP) != 0
	var x: float = h.x
	var y: float = h.y
	Hero.step(h, input & (Kit.LEFT | Kit.RIGHT | Kit.UP | Kit.DOWN))
	h.last = input
	var slow := 0.58 if s.up[i] == 0 else 0.25      # it is heavy, and heavier over the head
	h.x = x + (h.x - x) * slow
	h.y = y + (h.y - y) * slow
	if nut.t < 9:
		return
	if blow and (s.up[i] > 0 or nut.fresh):
		s.up[i] = mini(int(s.up[i]) + 1, 40)
	elif not blow:
		nut.fresh = true                            # a button that is still down from before throws nothing
		if s.up[i] > 0:
			_throw(i, nut, Kit.span(s.up[i], 4, 34))
	if s.up[i] >= 40:
		_throw(i, nut, 1.0)

## The friend he looks at: the nearest one on that side. Nobody there: the nearest one at all.
## With three and more, not the one who has just thrown it to him.
func _target(i: int, back: int) -> int:
	var h: Dictionary = s.heroes[i]
	var best := -1
	var least := 1e9
	for j in s.heroes.size():
		if j == i or s.heroes.size() > 2 and j == back or s.sad[j] >= 0:
			continue
		var o: Dictionary = s.heroes[j]
		var far := absf(o.x - h.x) + absf(o.y - h.y)
		if (o.x - h.x) * h.dir < 0.0:
			far += 2000.0
		if far < least:
			least = far
			best = j
	return best if best >= 0 else (back if back >= 0 and back != i else (i + 1) % s.heroes.size())

func _throw(i: int, nut: Dictionary, high: float) -> void:
	var h: Dictionary = s.heroes[i]
	var to := _target(i, nut.back)
	h.st = "punch"
	h.t = 3
	h.swing += 1
	_fly(nut, i, to, Vector2(h.x + 34.0 * h.dir, h.y), 150.0, int(lerpf(34.0, 66.0, high)), lerpf(46.0, 190.0, high))
	var won: int = _pot(nut)
	s.points[i] += won
	if won > 0:
		s.pops.append({"x": h.x, "y": h.y - 214.0, "t": 0, "n": won, "who": i})
	if won >= 40:
		play("brave")
	nut.pot = 0.0
	nut.hasty = nut.t < HASTY       # the time from the catch to the throw
	if nut.hasty:
		nut.high = 24.0
	play("throw")

## What the brave one has collected so far: it is his when he throws, and lost with the bang.
func _pot(nut: Dictionary) -> int:
	return int(nut.pot / 5.0) * 5

func _fly(nut: Dictionary, from: int, to: int, at: Vector2, z: float, long: int, high: float) -> void:
	nut.st = "fly"
	nut.t = 0
	nut.who = -1
	nut.back = from
	nut.to = to
	nut.x0 = at.x
	nut.y0 = at.y
	nut.z0 = z
	nut.x1 = s.heroes[to].x
	nut.y1 = s.heroes[to].y
	nut.long = long
	nut.high = high

## Nobody hides behind another one: two who share a place slide apart, both by the same.
func _part() -> void:
	for i in s.heroes.size():
		for j in i:
			var a: Dictionary = s.heroes[j]
			var b: Dictionary = s.heroes[i]
			if absf(a.x - b.x) < 76.0 and absf(a.y - b.y) < 36.0:
				var way := 1.0 if b.x > a.x or b.x == a.x and int(s.luck) % 2 == 0 else -1.0
				a.x = clampf(a.x - way * 1.8, 60.0, 900.0)
				b.x = clampf(b.x + way * 1.8, 60.0, 900.0)
	for h in s.heroes:
		h.x = clampf(h.x, 60.0, 900.0)

# ---------------------------------------------------------------- the coconut

func _part_of_life(n: Dictionary) -> float:
	return clampf(float(n.age) / float(n.fuse), 0.0, 1.0)

## How fat it is: 1 when it falls out of the palm.
func _fat(n: Dictionary) -> float:
	var u := _part_of_life(n)
	return 1.0 + 0.75 * u if not n.big else 1.3 + 3.0 * u * u

## A new one, when the last one is gone: for who had to begin least often.
func _serve() -> void:
	var two: bool = s.players == 4 and s.t > 540 and not s.big and s.t < LAST - 200
	if two and s.nuts.size() == 1:
		s.twin += 1
		if s.twin == 60:
			_new()
			return
	if s.nuts.size() > 0:
		return
	s.next -= 1
	if s.next <= 0:
		if s.t >= LAST:
			s.big = true
		_new()

func _new() -> void:
	var who := -1
	for k in s.heroes.size():
		var i: int = (k + int(s.luck)) % s.heroes.size()
		if _held(i).is_empty() and s.sad[i] < 0 and (who < 0 or s.taken[i] < s.taken[who]):
			who = i
	s.taken[who] += 1
	s.rounds += 1
	s.twin = 0
	var fuse := rand_int(200, 330) - 8 * mini(int(s.rounds), 8)
	if s.big:
		fuse = rand_int(205, 250)
	elif s.t + fuse > LAST - 20:
		fuse = maxi(LAST - 20 - int(s.t), 130)
	var h: Dictionary = s.heroes[who]
	s.nuts.append({"st": "fly", "t": 0, "age": -44, "fuse": fuse, "who": -1, "to": who, "back": -1, "x0": h.x + (60.0 if h.x < 480.0 else -60.0), "y0": h.y, "z0": 440.0,
		"x1": h.x, "y1": h.y, "long": 44, "high": 10.0, "x": h.x, "y": h.y, "z": 440.0, "life": 1, "fresh": false, "big": s.big, "jumps": 0, "grace": 0, "pot": 0.0, "hasty": false, "id": int(s.rounds)})
	play("rustle")

func _nut(n: Dictionary) -> void:
	n.t += 1
	n.age += 1
	var u := _part_of_life(n)
	if n.age > 0:
		var beat := int(lerpf(44.0, 7.0, u))            # the hiss comes faster and higher
		if n.age % maxi(beat, 1) == 0:
			play("hiss_%d" % mini(int(u * 4.0), 3))
		if u > 0.3 and n.age % int(lerpf(12.0, 3.0, u)) == 0:
			s.bits.append({"x": n.x, "y": n.y, "z": n.z + 20.0, "vx": rand_float(-3.0, 3.0) * (0.5 + u), "vz": rand_float(2.0, 5.0), "t": 0, "long": 30, "kind": 0})
	if n.st == "held":
		var h: Dictionary = s.heroes[n.who]
		n.x = h.x
		n.y = h.y
		n.z = 105.0
		n.pot += 0.5 if u < 0.33 else 1.0 if u < SHAKES else 2.2
		if n.age >= n.fuse:
			_bang(n)
		return
	var k: float = clampf(float(n.t) / float(n.long), 0.0, 1.0)
	n.x = lerpf(n.x0, n.x1, k)
	n.y = lerpf(n.y0, n.y1, k)
	n.z = lerpf(n.z0, 100.0, k) + n.high * 4.0 * k * (1.0 - k)
	if n.back >= 0 and n.jumps < 2 and n.t > 10 and n.t < n.long - 2:                     # struck on in the air
		for q in s.heroes.size():
			var i: int = (q + int(s.t)) % s.heroes.size()
			var h: Dictionary = s.heroes[i]
			if i == n.back or s.sad[i] >= 0:
				continue
			if Hero.touches(h, n, n.x, n.y, 30.0, n.z - 30.0, n.z + 30.0) != "":
				var way := 1.0 if n.x > h.x else -1.0
				var to := _target(i, n.back)
				n.jumps += 1
				s.pops.append({"x": n.x, "y": n.y - n.z, "t": 0, "n": 0, "who": i})
				_fly(n, i, to, Vector2(n.x + 6.0 * way, n.y), n.z, 40, 70.0)
				s.hold = 3
				play("knock")
				return
	if k < 1.0:
		return
	var near := -1
	var least := 52.0 if n.back >= 0 and n.jumps < 2 else 1e9             # out of the palm, and after three jumps, it finds its man
	for q in s.heroes.size():
		var i: int = (q + int(s.t)) % s.heroes.size()
		var h: Dictionary = s.heroes[i]
		var far := Vector2(h.x - n.x, (h.y - n.y) * 1.6).length()
		if s.sad[i] < 0 and _held(i).is_empty() and far < least and (h.z < 60.0 or n.jumps >= 2):
			least = far
			near = i
	if near >= 0:
		if n.hasty and n.back >= 0 and near != n.back and n.age < n.fuse:          # much too fast: it jumps off his chest, straight back
			n.hasty = false
			var o: Dictionary = s.heroes[near]
			if o.st in ["idle", "walk"]:
				Hero.hurt(o, 0, n.x0)
				o.blink = 0
				o.vx *= 0.4
			_fly(n, near, n.back, Vector2(n.x, n.y), n.z, 44, 60.0)
			s.hold = 2
			play("knock")
			return
		n.hasty = false
		n.st = "held"
		n.t = 0
		n.who = near
		n.fresh = false
		n.jumps = 0
		n.age = maxi(int(n.age), 0)
		if n.fuse - n.age < 34 and n.grace < 1:      # nobody gets it too late to do something about it, once
			n.grace += 1
			n.age = int(n.fuse) - 34
		play("catch")
		return
	# nobody there: it bounces on to whoever is nearest
	var to := -1
	least = 1e9
	for i in s.heroes.size():
		var h: Dictionary = s.heroes[i]
		var far := absf(h.x - n.x) + absf(h.y - n.y)
		if s.sad[i] < 0 and far < least and (i != n.back or s.heroes.size() == 2):
			least = far
			to = i
	if to < 0:
		to = (int(n.back) + 1) % s.heroes.size()
	n.jumps += 1
	var back: int = n.back
	_fly(n, back, to, Vector2(n.x, n.y), 24.0, 34, 90.0)
	play("bounce")

func _bang(n: Dictionary) -> void:
	var i: int = n.who
	var h: Dictionary = s.heroes[i]
	var k := 2 if n.big else 1
	n.life = 0
	s.points[i] = maxi(int(s.points[i]) - 60 * k, 0)
	for j in s.heroes.size():
		if j != i:
			s.points[j] += 20 * k
			s.pops.append({"x": s.heroes[j].x, "y": s.heroes[j].y - 214.0, "t": 0, "n": 20 * k, "who": j})
	s.sad[i] = 0
	h.st = "idle"
	h.t = 0
	s.up[i] = 0
	s.hold = 5
	s.shake = 14 * k
	s.next = AFTER
	for j in 26 * k:
		s.bits.append({"x": h.x + rand_float(-20, 20), "y": h.y + rand_float(-6, 14), "z": rand_float(90, 170), "vx": rand_float(-8, 8) * (0.7 + 0.5 * k), "vz": rand_float(2, 12),
			"t": 0, "long": rand_int(44, 80), "kind": 1 if j % 4 == 0 else 2 if j % 4 == 1 else 0})
	play("bang")
	if n.big:
		s.over = s.t
		play("rain")

# ---------------------------------------------------------------- the automatic players

func bot(p: int) -> int:
	return _think(p)

func _think(i: int) -> int:
	var h: Dictionary = s.heroes[i]
	var own: int = i * 131 + int(s.luck)
	if s.over >= 0 or s.sad[i] >= 0:
		return 0
	var nut := _held(i)
	var mood := Kit.noise(int(s.t / 36) * 7 + own)
	if not nut.is_empty():
		var u := _part_of_life(nut)
		var seed_n: int = int(nut.id) * 17 + own + int(nut.back) * 5
		var brave := HASTY + 4.0 + 90.0 * Kit.noise(seed_n) * (1.0 - u) if u < SHAKES else HASTY + 26.0 * Kit.noise(seed_n) * (1.0 - u)
		if i >= s.players:                          # the rival of the piece: brave at the beginning, nervous near the bang
			brave = lerpf(100.0, 26.0, u)
		if s.up[i] > 0:
			return Kit.PUNCH if s.up[i] < 5 + int(26.0 * Kit.noise(seed_n + 3) * (1.0 - u)) else 0
		if nut.t > brave:
			return Kit.PUNCH
		var want := 1 if Kit.noise(seed_n + 9) < (h.x - 60.0) / 840.0 else -1      # looks at one of them
		want = -want
		if nut.t > 6 and h.dir != want:
			return Kit.RIGHT if want > 0 else Kit.LEFT
		return 0
	for n in s.nuts:
		if n.st != "fly" or n.back < 0:
			continue
		var land := Vector2(n.x1 - h.x, (n.y1 - h.y) * 1.6)
		var left: int = int(n.long) - int(n.t)
		if n.to == i or land.length() < 60.0:
			var what := Kit.noise(int(n.id) * 13 + int(n.back) * 7 + own + int(n.x1))
			if what < 0.22 and left < 13 and left > 5 and absf(n.x - h.x) < 120.0:      # strikes it on
				return Kit.PUNCH
			if what > 0.62 and left < 34 - int(12.0 * mood):                            # steps out of the ring
				var away := -1 if h.x > 480.0 else 1
				return (Kit.RIGHT if away > 0 else Kit.LEFT) | (Kit.UP if h.y > 420.0 else Kit.DOWN)
			if (n.x - h.x) * h.dir < -10.0:
				return Kit.RIGHT if n.x > h.x else Kit.LEFT
			return 0
	# keeps away from whoever has it, and walks about
	var to := Vector2(STARTS[s.heroes.size()][(i + int(s.luck) + int(s.t / 170)) % s.heroes.size()] + 110.0 * (Kit.noise(own + int(s.t / 150) * 3) - 0.5), 376.0 + 96.0 * Kit.noise(own + 50 + int(s.t / 150)))
	for n in s.nuts:
		if n.st == "held" and absf(s.heroes[n.who].x - h.x) < 190.0:
			to.x = h.x + (120.0 if h.x > s.heroes[n.who].x else -120.0)
			if to.x < 60.0 or to.x > 900.0:
				to.x = h.x
				to.y = 372.0 if s.heroes[n.who].y > 420.0 else 480.0
	if mood < 0.3:
		return 0
	var out := 0
	if absf(to.x - h.x) > 9.0:
		out |= Kit.RIGHT if to.x > h.x else Kit.LEFT
	if absf(to.y - h.y) > 7.0:
		out |= Kit.DOWN if to.y > h.y else Kit.UP
	return out

# ---------------------------------------------------------------- drawing

func draw(c: CanvasItem) -> void:
	var jolt := Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * float(s.shake) * 0.5
	if s.over >= 0:
		_wet(c)
	for n in s.nuts:
		_ring(c, n)
	for i in s.heroes.size():
		if s.sad[i] >= 0:
			_puddle(c, s.heroes[i], s.sad[i])
	var order := []
	for i in s.heroes.size():
		order.append([s.heroes[i].y, 0, i])
	for k in s.nuts.size():
		if s.nuts[k].st == "fly":
			order.append([s.nuts[k].y + 1.0, 1, k])
	order.sort_custom(func(a, b): return a[0] < b[0])
	for o in order:
		if o[1] == 0:
			_body(c, o[2], jolt)
		else:
			var n: Dictionary = s.nuts[o[2]]
			Kit.shadow(c, Vector2(n.x, n.y), 44.0 * _fat(n), n.z)
			_coconut(c, n, Vector2(n.x, n.y - n.z), 0.16 * n.t * (1.0 if n.x1 > n.x0 else -1.0))
	for b in s.bits:
		_bit(c, b)
	for p in s.pops:
		var up := Kit.ease_out(Kit.span(p.t, 0, 24))
		if p.n > 0:
			Kit.text(c, "+%d" % p.n, Vector2(p.x, p.y - 26.0 * up), 26, Color(Hero.CLOTH[s.heroes[p.who].slot].lightened(0.35), 1.0 - Kit.span(p.t, 34, 50)))
		else:
			Kit.burst(c, Vector2(p.x, p.y), p.t, 58.0, Color("fff3c4"), int(p.x))
	if s.t < 100:                 # everybody finds his own fighter first
		for h in s.heroes:
			var tip := Vector2(h.x, h.y - h.z - 206.0 - 6.0 * absf(sin(s.t * 0.12)))
			Kit.shape(c, PackedVector2Array([tip, tip + Vector2(-13, -20), tip + Vector2(13, -20)]), Hero.CLOTH[h.slot])
	if s.over >= 0:
		_rain(c)

## The place where it comes down, in the colour of the one it is meant for. It closes as the coconut comes.
func _ring(c: CanvasItem, n: Dictionary) -> void:
	if n.st != "fly":
		return
	var k: float = clampf(float(n.t) / float(n.long), 0.0, 1.0)
	var col: Color = Hero.CLOTH[s.heroes[n.to].slot]
	c.draw_set_transform(Vector2(n.x1, n.y1), 0.0, Vector2(1.0, 0.42))
	c.draw_circle(Vector2.ZERO, 52.0, Color(col, 0.16 + 0.2 * k))
	c.draw_arc(Vector2.ZERO, 52.0, 0, TAU, 40, Kit.INK, 8.0)
	c.draw_arc(Vector2.ZERO, 52.0, 0, TAU, 40, col.lightened(0.2), 4.5)
	c.draw_arc(Vector2.ZERO, lerpf(120.0, 52.0, k), 0, TAU, 40, Color(1, 1, 0.9, 0.25 + 0.6 * k), 4.0)
	c.draw_set_transform(Vector2.ZERO)

func _coconut(c: CanvasItem, n: Dictionary, at: Vector2, turn: float) -> void:
	var u := _part_of_life(n)
	var fat := _fat(n)
	var bad := u > SHAKES
	var jump := Vector2.ZERO
	var pump := 1.0 + 0.05 * sin(n.age * lerpf(0.2, 0.9, u)) * (0.4 + u)
	if bad:
		jump = Vector2(sin(n.age * 2.1), cos(n.age * 2.9)) * (1.5 + 5.0 * Kit.span(u, SHAKES, 1.0))
		var glow := 0.5 + 0.5 * sin(n.age * 0.5)
		for r in 3:
			c.draw_circle(at + jump, 24.0 * fat * (1.15 + 0.22 * r), Color(1.0, 0.36, 0.16, (0.12 + 0.1 * glow) * Kit.span(u, SHAKES, 0.85)))
	if n.st == "fly" and n.t > 3:                 # it draws a tail through the air
		var k0: float = maxf(float(n.t) - 7.0, 0.0) / float(n.long)
		for q in 5:
			var k: float = lerpf(k0, float(n.t) / float(n.long), q / 5.0)
			var p := Vector2(lerpf(n.x0, n.x1, k), lerpf(n.y0, n.y1, k) - lerpf(n.z0, 100.0, k) - n.high * 4.0 * k * (1.0 - k))
			c.draw_circle(p, (4.0 + 2.6 * q) * fat, Color(1, 1, 0.92, 0.07 + 0.05 * q))
	var hot := Color.WHITE.lerp(Color(1.5, 0.85, 0.7), Kit.span(u, 0.5, 1.0) * (0.6 + 0.4 * sin(n.age * 0.5)))
	c.draw_set_transform(at + jump, turn, Vector2(pump, 2.0 - pump))
	Kit.Art.put(c, "beach", "coconut_cracked" if bad else "coconut", Vector2(0, 21.0 * fat), hot, fat)
	if bad:                                       # light through the cracks
		for q in 3:
			var a := q * 2.1 + 0.5
			c.draw_line(Vector2(cos(a), sin(a)) * 3.0 * fat, Vector2(cos(a + 0.3), sin(a + 0.3)) * 13.0 * fat, Color(1.0, 0.95, 0.6, 0.55 + 0.4 * sin(n.age * 0.7 + q)), 2.4 * fat)
	c.draw_set_transform(Vector2.ZERO)
	if n.age > 0:                                 # the hiss: thin jets, more and longer
		var jets := 1 + int(u * 5.0)
		for q in jets:
			var a := -PI * 0.5 + (q - (jets - 1) * 0.5) * 0.62 + sin(n.age * 0.21 + q) * 0.2
			var d := Vector2(cos(a), sin(a))
			var far := (24.0 + 30.0 * u) * (0.6 + 0.4 * absf(sin(n.age * 0.33 + q * 1.7)))
			var from := at + jump + d * 21.0 * fat
			c.draw_line(from, from + d * far, Color(1, 1, 1, 0.75), 4.5)
			c.draw_circle(from + d * far, 6.0 + 4.0 * u, Color(1, 1, 1, 0.5))
			c.draw_circle(from + d * far * 1.25 + Vector2(4, -4), 4.0 + 4.0 * u, Color(1, 1, 1, 0.32))

func _body(c: CanvasItem, i: int, jolt: Vector2) -> void:
	var h: Dictionary = s.heroes[i]
	var nut := _held(i)
	var show := h.duplicate()
	show.x += jolt.x
	if s.sad[i] >= 0:
		_soaked(c, show, s.sad[i])
		return
	if nut.is_empty():
		if s.best.size() > 0 and i in s.best:
			_drinks(c, show)
			return
		Hero.draw(c, show, s.t)
		var look := 1.0
		for n in s.nuts:
			look = 1.0 if (n.x - h.x) * h.dir > 0.0 else -1.0
		_face(c, show, look, 0.0)
		return
	var u := _part_of_life(nut)
	var high: bool = nut.big or s.up[i] > 0
	var fat := _fat(nut)
	var up := Kit.ease_out(Kit.span(s.up[i], 0, 7)) if not nut.big else 1.0
	show.x += sin(nut.age * 1.7) * 2.2 * Kit.span(u, SHAKES, 1.0)
	if high:                                       # both arms up with it
		show.st = "cheer"
		show.t = 48
		show.z = -5.0 * Kit.span(s.up[i], 0, 34) - (4.0 if nut.big else 0.0)
	var chest := Vector2(show.x + (30.0 + 6.0 * fat) * h.dir, h.y - 118.0)
	var over := Vector2(show.x + 2.0 * h.dir, h.y - 196.0 - 18.0 * fat - show.z)
	var at := chest.lerp(over, up)
	var in_hands := Kit.swell(Kit.span(nut.t, 0, 9)) * 8.0
	at.y += in_hands
	if high and not nut.big:
		Hero.draw(c, show, s.t)
	elif nut.big:
		Hero.draw(c, show, s.t)
	else:
		Hero.draw(c, show, s.t)
	_face(c, show, 1.0, 0.4 + u)
	_coconut(c, nut, at, 0.05 * sin(nut.age * 0.3))
	if _pot(nut) > 0:
		var warm := Color("fff3c4").lerp(Color("ff5a3c"), Kit.span(u, 0.4, 0.9))
		Kit.text(c, str(_pot(nut)), at + Vector2(0, -44.0 - 26.0 * fat), 24 + int(10.0 * u), warm)
	if not high:                                   # the glove in front holds it
		Kit.disc(c, at + Vector2(-9.0 * h.dir, 15.0 * fat), 10.0, Hero.TRIM[h.slot])
	for q in 3:                                    # sweat
		var v := fmod(s.t * (0.02 + 0.03 * u) + q * 0.33, 1.0)
		if u > 0.25:
			var p := Vector2(show.x - (14.0 + 26.0 * v) * h.dir + (q - 1) * 7.0, h.y - 176.0 - 12.0 * Kit.swell(v * 1.2) + 30.0 * v * v)
			c.draw_circle(p, 4.6, Color(Kit.INK, 1.0 - v))
			c.draw_circle(p, 3.0, Color(0.7, 0.93, 1.0, 1.0 - v))

## Two eyes: they follow the coconut, and grow with the fear.
func _face(c: CanvasItem, h: Dictionary, look: float, fear: float) -> void:
	if h.st in ["hurt", "down"] or h.blink > 0:
		return
	var lean := 9.0
	if h.st == "walk":
		lean = 13.0
	elif h.st == "kick":
		lean = 0.0
	elif h.st == "punch":
		lean = 16.0
	var hop := 12.0 * absf(sin(h.t * 0.13)) if h.st == "cheer" else 0.0
	var at := Vector2(h.x + lean * h.dir, h.y - h.z - 161.0 - hop)
	var wink := (int(s.t) + int(h.slot) * 47) % 170 < 6 and fear < 0.5
	for q in 2:
		var e := at + Vector2((3.0 + 9.0 * q) * h.dir, 1.0)
		if wink:
			c.draw_line(e + Vector2(-3, 0), e + Vector2(3, 0), Kit.INK, 2.5)
			continue
		var r := 3.8 + 1.8 * fear
		c.draw_circle(e, r + 1.6, Kit.INK)
		c.draw_circle(e, r, Color.WHITE)
		c.draw_circle(e + Vector2(1.7 * look * h.dir, 0.6 + (1.5 if fear > 0.3 and h.st != "cheer" else -1.5 if fear > 0.3 else 0.0)), 1.9, Kit.INK)
	if fear > 0.9:                                 # teeth together
		var m := at + Vector2(9.0 * h.dir, 9.0)
		c.draw_rect(Rect2(m.x - 6, m.y - 2, 12, 5), Kit.INK)
		c.draw_rect(Rect2(m.x - 5, m.y - 1, 10, 3), Color.WHITE)

## After the bang: black and white with coconut, he blinks twice, and half a shell slides down over his eyes.
func _soaked(c: CanvasItem, h: Dictionary, t: int) -> void:
	h.st = "idle"
	h.blink = 0
	Hero.draw(c, h, 0)
	var at := Vector2(h.x, h.y)
	var d: float = h.dir
	var soot := Color(0.12, 0.08, 0.12, 0.9)
	c.draw_set_transform(at, 0.0, Vector2(d, 1))
	c.draw_circle(Vector2(9, -163), 19.0, soot)                                     # the face is black
	for q in 14:                                                                    # soot and coconut on the body
		var p := Vector2(-16.0 + 40.0 * Kit.noise(q * 3 + 1), -148.0 + 84.0 * Kit.noise(q * 3 + 2))
		c.draw_circle(p, 5.0 + 8.0 * Kit.noise(q * 3), soot if q % 2 == 0 else Color("fffaf0"))
	for q in 5:                                                                     # it runs down slowly
		var x := -14.0 + 9.0 * q
		var long := (10.0 + 22.0 * Kit.noise(q + 40)) * Kit.span(t, 6, 70)
		Kit.limb(c, Vector2(x, -120.0 + 9.0 * (q % 2)), Vector2(x, -120.0 + 9.0 * (q % 2) + long), 4.0, 5.0, Color("fffaf0"), 0.0)
	var closed := t < 14 or t > 22 and t < 28 or t > 34 and t < 40                  # blinks twice
	for x in [12.0, 22.0]:
		if closed:
			c.draw_line(Vector2(x - 4, -161), Vector2(x + 4, -161), Color.WHITE, 3.0)
		else:
			c.draw_circle(Vector2(x, -161), 6.0, Color.WHITE)
			c.draw_circle(Vector2(x + 0.8, -161), 2.4, Kit.INK)
	c.draw_line(Vector2(12, -150), Vector2(22, -150), Color("fffaf0"), 2.5)
	# the shell: lands on the head, waits, and slides
	var drop := Kit.ease_in(Kit.span(t, 8, 26))
	var slide := Kit.ease_io(Kit.span(t, 44, 72))
	var y := lerpf(-330.0, -181.0, drop) + 17.0 * slide
	var tilt := (0.16 * Kit.swell(Kit.span(t, 26, 36)) - 0.1 + 0.26 * slide) * d
	c.draw_set_transform(at + Vector2((8.0 + 5.0 * slide) * d, y), tilt, Vector2(d, 1))
	if t > 8:
		_half_shell(c)
	c.draw_set_transform(Vector2.ZERO)
	for q in 4:                                                                     # a little smoke
		var v := fmod(t * 0.02 + q * 0.25, 1.0)
		c.draw_circle(at + Vector2((q - 1.5) * 15.0 + 8.0 * sin(v * 5.0 + q), -190.0 - 60.0 * v), 6.0 + 9.0 * v, Color(0.9, 0.88, 0.92, 0.4 * (1.0 - v)))

## Half a coconut, open side down, its rim at 0.
func _half_shell(c: CanvasItem) -> void:
	var line := PackedVector2Array()
	for q in 13:
		var a := PI + PI * q / 12.0
		line.append(Vector2(cos(a) * 25.0, sin(a) * 23.0))
	for q in 7:                                     # the broken rim
		line.append(Vector2(25.0 - 50.0 * (q + 0.5) / 7.0, 3.0 if q % 2 == 0 else -2.0))
	Kit.shape(c, line, Color("7a4a2a"), 3.5)
	c.draw_arc(Vector2(0, 0), 18.0, PI * 1.12, PI * 1.5, 10, Color("a96f40"), 5.0)
	for q in 9:                                     # fibre
		var a := PI + PI * (q + 0.5) / 9.0
		c.draw_line(Vector2(cos(a) * 14.0, sin(a) * 13.0), Vector2(cos(a + 0.1) * 23.0, sin(a + 0.1) * 21.0), Color("54301b"), 1.8)
	for q in 3:                                     # and a tuft on top
		c.draw_line(Vector2(-3 + q * 3, -22), Vector2(-8 + q * 8, -31), Kit.INK, 4.5)
		c.draw_line(Vector2(-3 + q * 3, -22), Vector2(-8 + q * 8, -31), Color("c08a52"), 2.2)

## The winner under the rain: head back, mouth open.
func _drinks(c: CanvasItem, h: Dictionary) -> void:
	Hero.draw(c, h, s.t)
	var hop := 12.0 * absf(sin(h.t * 0.13))
	var at := Vector2(h.x + 9.0 * h.dir, h.y - 163.0 - hop)
	c.draw_circle(at + Vector2(6.0 * h.dir, 5.0), 9.5, Kit.INK)
	c.draw_circle(at + Vector2(6.0 * h.dir, 5.0), 7.0, Color("a83250"))
	c.draw_circle(at + Vector2(6.0 * h.dir, 8.5), 4.0, Color("ff8fa0"))
	for q in 2:                                     # happy eyes
		c.draw_arc(at + Vector2((1.0 + 11.0 * q) * h.dir, -7.0), 4.0, PI, TAU, 8, Kit.INK, 2.6)
	var x: float = at.x + 6.0 * h.dir
	c.draw_line(Vector2(x, -4), Vector2(x, at.y + 4.0), Color(0.93, 1.0, 1.0, 0.75), 6.0)    # one stream just for him
	c.draw_line(Vector2(x - 1, -4), Vector2(x - 1, at.y + 2.0), Color.WHITE, 2.0)
	for q in 5:
		var v := fmod(s.t * 0.05 + q * 0.2, 1.0)
		c.draw_circle(Vector2(x, at.y + 4.0) + Vector2((q - 2) * 14.0 * v, -26.0 * Kit.swell(v) + 14.0 * v), 3.4 * (1.0 - v * 0.5), Color(0.93, 1, 1, 0.9))
	Kit.burst(c, at + Vector2(0, -70), (s.t + h.slot * 5) % 34, 46.0, Hero.CLOTH[h.slot].lightened(0.2), h.slot)

func _bit(c: CanvasItem, b: Dictionary) -> void:
	var fade: float = 1.0 - Kit.span(b.t, b.long - 12, b.long)
	var at := Vector2(b.x, b.y - b.z)
	if b.kind == 0:                                 # a drop
		c.draw_circle(at, 4.6 * fade + 0.6, Color(Kit.INK, 0.7 * fade))
		c.draw_circle(at, 3.4 * fade, Color(0.95, 1.0, 1.0, fade))
		return
	c.draw_set_transform(at, b.t * 0.22 * signf(b.vx + 0.01), Vector2(fade, fade))
	if b.kind == 1:                                 # a piece of the shell, brown outside and white inside
		Kit.shape(c, PackedVector2Array([Vector2(-14, 3), Vector2(-6, -9), Vector2(8, -8), Vector2(14, 4), Vector2(2, 0)]), Color("7a4a2a"), 3.0)
		c.draw_polyline(PackedVector2Array([Vector2(-12, 4), Vector2(2, 1), Vector2(12, 5)]), Color("fffaf0"), 4.0)
	else:
		Kit.shape(c, PackedVector2Array([Vector2(-7, 4), Vector2(-3, -6), Vector2(8, -3), Vector2(5, 6)]), Color("fffaf0"), 2.5)
	c.draw_set_transform(Vector2.ZERO)

func _puddle(c: CanvasItem, h: Dictionary, t: int) -> void:
	c.draw_set_transform(Vector2(h.x, h.y + 4.0), 0.0, Vector2(1.0, 0.26))
	var r := 96.0 * Kit.ease_out(Kit.span(t, 0, 20)) * (1.0 - 0.5 * Kit.span(t, AFTER - 20, AFTER) if s.over < 0 else 1.0)
	c.draw_circle(Vector2.ZERO, r, Color(0.96, 1.0, 1.0, 0.5))
	c.draw_circle(Vector2(-14, -8), r * 0.6, Color(1, 1, 1, 0.5))
	c.draw_set_transform(Vector2.ZERO)

## The street shines, and rings open where the drops fall.
func _wet(c: CanvasItem) -> void:
	var u := Kit.span(s.t - s.over, 10, 60)
	for q in 26:
		var clock: float = (s.t - s.over) * 0.03 + Kit.noise(q)
		var v := fmod(clock, 1.0)
		var turn := int(clock) * 31 + q
		var at := Vector2(Kit.noise(turn) * 960.0, 362.0 + 170.0 * Kit.noise(turn + 9))
		c.draw_set_transform(at, 0.0, Vector2(1.0, 0.35))
		c.draw_arc(Vector2.ZERO, 5.0 + 22.0 * v, 0, TAU, 18, Color(0.95, 1, 1, 0.6 * u * (1.0 - v)), 3.0)
	c.draw_set_transform(Vector2.ZERO)

func _rain(c: CanvasItem) -> void:
	var u := Kit.span(s.t - s.over, 14, 44)
	for q in 46:
		if Kit.noise(q + 300) > u:
			continue
		var speed := 11.0 + 6.0 * Kit.noise(q)
		var x := Kit.noise(q + 100) * 980.0 - 10.0
		var y := fposmod(Kit.noise(q + 200) * 600.0 + s.t * speed, 600.0) - 40.0
		c.draw_line(Vector2(x, y), Vector2(x - 2.0, y + 26.0), Color(0.9, 1.0, 1.0, 0.5), 3.0)
		c.draw_circle(Vector2(x - 2.0, y + 26.0), 3.4, Color(1, 1, 1, 0.75))

func make_sounds() -> Dictionary:
	var out := {
		"rustle": Synth.mix([Synth.hiss(0.35, 0.22, 0.2), Synth.tone(900, 260, 0.5, 0.12)]),
		"catch": Synth.mix([Synth.tone(230, 130, 0.09, 0.5), Synth.hiss(0.05, 0.3, 0.3)]),
		"throw": Synth.mix([Synth.tone(240, 620, 0.22, 0.2), Synth.hiss(0.2, 0.2, 0.2)]),
		"knock": Synth.mix([Synth.tone(520, 240, 0.12, 0.5, "triangle"), Synth.hiss(0.06, 0.45, 0.2)]),
		"bounce": Synth.mix([Synth.tone(190, 90, 0.16, 0.5), Synth.hiss(0.05, 0.3, 0.6)]),
		"brave": Synth.after(Synth.tone(784, 784, 0.1, 0.22, "square"), Synth.tone(1175, 1175, 0.2, 0.22, "square"), 0.07),
		"bang": Synth.mix([Synth.hiss(0.7, 0.7, 0.5), Synth.tone(170, 34, 0.6, 0.9), Synth.after(Synth.tone(500, 90, 0.2, 0.3, "square"), Synth.hiss(0.7, 0.25, 0.1), 0.15)]),
		"rain": Synth.after(Synth.hiss(0.1, 0.01, 0.1), Synth.hiss(2.6, 0.2, 0.25), 0.3),
		"cheer": Synth.after(Synth.mix([Synth.tone(523, 523, 0.25, 0.25, "square"), Synth.tone(659, 659, 0.25, 0.2, "square")]), Synth.mix([Synth.tone(784, 784, 0.7, 0.25, "square"), Synth.tone(1047, 1047, 0.7, 0.2, "square")]), 0.2),
	}
	for q in 4:
		out["hiss_%d" % q] = Synth.mix([Synth.hiss(0.2 - 0.03 * q, 0.16 + 0.05 * q, 0.1), Synth.tone(700.0 + 420.0 * q, 900.0 + 560.0 * q, 0.14, 0.07 + 0.03 * q)])
	return out
