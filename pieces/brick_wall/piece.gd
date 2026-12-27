extends "res://kit/piece.gd"
## THE OLD WALL (Curitiba). Three old brick walls stand one behind the other across the street. Hitting a wall anywhere
## only cracks a brick and raises dust. Each wall has one brick that carries the others, and it gives itself away: it
## trembles, its mortar has crumbled into a dark gap, and a thin stream of dust runs out under it onto a small pale heap.
## Kick it if it is low, punch it if it is at the height of the chest, jump and kick if it is high.
##
## Storyboard
##  0-2 s    A low wall in front, a higher wall with a window behind it, a tall wall behind that, and the roof of an old
##           house at the very back. One brick of the low wall shakes and leaks dust. The fighter walks up to it.
##  ~2.5 s   Hit: the whole stage stops 6 ticks, a white burst, the brick is punched through and tumbles away behind the wall.
##           Then a short silence: grit trickles from the hole, the bricks above it sag. Then the cone of bricks that rested
##           on it falls, the lowest first, and then the rest of the wall goes, from the hole outwards, top rows first.
##           Bricks tumble, bounce, raise dust and stay on the floor in heaps. They never vanish.
##  ~5 s     The dust clears. Behind the fallen wall a man is having lunch at a little table (barreado in a clay pot, a
##           banana). He holds his plate up high out of the dust, looks at the fighter, lowers it and goes on eating.
##  5-13 s   The wall with the window: its left part trembles first. Down it goes; only then the brick over the window starts
##           to shake (a jump kick). The man lifts his plate again.
##  13-19 s  The tall wall leans forward a little more every second and creaks. Its weak brick hides behind a loose one that
##           sticks out and wobbles: knock the loose one out first. With two players there are two of them, far apart, and
##           the two weak bricks must be hit within half a second of each other, or the first one slides back.
##  ~19 s    The last hit: the brick goes, a longer silence, the wall leans, the cone falls, and then the whole wall comes down
##           in one long wave from left to right, falling forward. Step back or guard: a brick on the head hurts.
##           Behind it, on the house, a huge painting: blue sky, sun, araucaria trees, blue jays, yellow ipe and flowers.
##  ~23 s    The dust settles. The fighter is white with dust except the eyes, which blink. Everybody cheers.
##  27 s     If the time runs out first, the bell rings and the walls that are left stay up.
## Points: 10 for every brick that falls (and the loose ones), 200 for a section brought down by one blow (500 for the
## tall wall), 300 for each wall that falls without a single wrong hit.

const BW := 52.0                       # a brick, mortar included
const BH := 26.0
const WX0 := [262.0, 136.0, 112.0]     # the three walls, front to back
const WX1 := [834.0, 760.0, 848.0]
const WY := [470.0, 420.0, 372.0]
const WROWS := [6, 8, 11]
const WIN_X0 := 520.0                  # the window of the middle wall
const WIN_X1 := 624.0
const WIN_R0 := 4
const WIN_R1 := 5
const SPLIT := 470.0                   # the middle wall comes down in two parts, left and right of this
const PLAY := 27 * 60
const SILENCE := 20
const CONE := 28
const WAVE := 120.0
const GRAV := 0.5
const MAN := Vector2(800, 452)
const TIP := {"punch": 100.0, "kick": 108.0, "air": 92.0}
# a flier: [x, y, z, vx, vy, vz, angle, spin, delay, tone, width, settle, pile]
const FX := 0
const FY := 1
const FZ := 2
const FVX := 3
const FVY := 4
const FVZ := 5
const FA := 6
const FVA := 7
const FD := 8
const FT := 9
const FW := 10
const FS := 11
const FP := 12

const INK := Color("1b1020")
const MORTAR := Color("5b3449")
const SHADE := Color("3e2446")
const DUSTC := Color("efe2d6")
const BRICKS := [Color("b4553a"), Color("c0653f"), Color("a84a3a"), Color("c97a52"), Color("9c4236"), Color("b85e48")]
const GOLD := Color("ffd84a")

func info() -> Dictionary:
	return {"kind": "bonus", "title": "The old wall", "city": "curitiba", "seconds": 27}

func start() -> void:
	s.cells = []
	for k in 3:
		var row := []
		for i in _cols(k) * int(WROWS[k]):
			row.append(1 if _rect(k, i).size.x > 0.0 else 0)
		s.cells.append(row)
	s.w = 0            # the wall that stands in front
	s.weak = []
	_add_weak(0, rand_float(430.0, 680.0), 4 if rand_int(0, 1) == 0 else 3, 0, false)
	_add_weak(1, rand_float(200.0, 400.0), 3, 0, false)
	_add_weak(1, rand_float(560.0, 700.0), 6, 1, false)
	if s.players > 1:
		_add_weak(2, rand_float(210.0, 330.0), 3, 0, true)
		_add_weak(2, rand_float(640.0, 760.0), 5, 0, true)
	else:
		_add_weak(2, rand_float(400.0, 580.0), 5, 0, true)
	s.weak[0].on = true
	s.wake = -1        # when the next weak brick starts to tremble
	s.fly = []
	s.rest = [[], [], [], []]   # bricks lying on the floor, by depth band
	s.puffs = []
	s.pops = []
	s.hold = 0
	s.shake = 0
	s.flash = [-1, -1, -99]
	s.wrong = [0, 0, 0]
	s.lean = 0.0
	s.fin = -1         # the tick the tall wall began to fall
	s.end_at = -1
	s.cheered = false
	s.timeup = false
	s.man_t = -999     # the tick he last lifted his plate
	s.dust = [0.0, 0.0]
	s.land_cd = 0
	s.heroes[0].x = 150.0
	s.heroes[0].y = 480.0
	if s.players > 1:
		s.heroes[1].x = 900.0
		s.heroes[1].y = 482.0

func _add_weak(k: int, x: float, r: int, sect: int, loose: bool) -> void:
	var i := _cell_at(k, x, r)
	if i < 0:
		i = _cell_at(k, x + BW * 0.5, r)
	s.cells[k][i] = 5
	s.weak.append({"k": k, "i": i, "on": false, "loose": loose, "push": -1, "sect": sect, "done": false, "by": []})

# ---------------------------------------------------------------- the grid (fixed, computed from the numbers above)

func _cols(k: int) -> int:
	return int(ceil((float(WX1[k]) - float(WX0[k])) / BW)) + 1

## A brick of wall k: x from left to right on the screen, y = height of its bottom above the floor. Empty when there is none.
func _rect(k: int, i: int) -> Rect2:
	var n := _cols(k)
	var r := i / n
	var c := i % n
	var x0: float = WX0[k]
	var x1: float = WX1[k]
	var left := x0 + c * BW - (r % 2) * BW * 0.5
	var right := left + BW
	left = maxf(left, x0)
	right = minf(right, x1)
	if k == 1 and r >= WIN_R0 and r <= WIN_R1:
		var mid := (left + right) * 0.5
		if mid > WIN_X0 and mid < WIN_X1:
			return Rect2()
		if right > WIN_X0 and mid <= WIN_X0:
			right = WIN_X0
		if left < WIN_X1 and mid >= WIN_X1:
			left = WIN_X1
	if right - left < 10.0:
		return Rect2()
	return Rect2(left, r * BH, right - left, BH)

func _cell_at(k: int, x: float, r: int) -> int:
	var n := _cols(k)
	for c in n:
		var q := _rect(k, r * n + c)
		if q.size.x > 0.0 and x >= q.position.x and x <= q.end.x:
			return r * n + c
	return -1

func _band(y: float) -> int:
	if y < 372.0:
		return 0
	if y < 420.0:
		return 1
	if y < 470.0:
		return 2
	return 3

func _standing(k: int) -> bool:
	for v in s.cells[k]:
		if v > 0:
			return true
	return false

# ---------------------------------------------------------------- one tick

func tick(inputs: Array) -> void:
	for p in s.pops:
		p.t += 1
	s.pops = s.pops.filter(func(p): return p.t < 60)
	s.shake = maxi(s.shake - 1, 0)
	if s.hold > 0:
		s.hold -= 1
		return
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		var hand: int = inputs[i] if s.t < PLAY and not s.cheered else 0
		if s.timeup:      # the wall still stands: they cough into their hands, three times
			hand = Kit.GUARD if _cough(i) else 0
		Hero.step(h, hand)
		var back: float = WY[mini(s.w, 2)] + 8.0
		h.y = maxf(h.y, back)
	if s.t >= PLAY and s.fin < 0 and not s.timeup:
		s.timeup = true
		play("bell")
	if s.timeup:
		for i in s.players:
			var since: int = s.t - PLAY - 24 - 9 * i
			if since >= 0 and since < 84 and since % 28 == 4:
				var h: Dictionary = s.heroes[i]
				play("cough")
				for k in 3:
					_puff(h.x + h.dir * rand_float(26, 44), h.y + 1.0, rand_float(140, 158), rand_float(8, 15))
			elif since == 96:
				s.pops.append({"x": s.heroes[i].x, "y": s.heroes[i].y - 196.0, "t": 0, "text": "?", "size": 44})
	if s.w == 2 and s.fin < 0:
		s.lean = minf(s.lean + 1.0 / 900.0, 1.0)
		if s.t % 100 == 0:
			play("creak")
	if s.fin >= 0 and s.t < s.fin + SILENCE + 10:
		s.lean += 0.012
	if s.wake >= 0 and s.t >= s.wake:
		s.wake = -1
		for e in s.weak:
			if e.k == s.w and not e.done and not e.on:
				e.on = true
				if s.w < 2:   # on the tall wall every weak brick trembles at once: with two players they go together
					break
	_springs()
	_hits()
	_fliers()
	_puffs()
	_ending()

func _cough(i: int) -> bool:
	var since: int = s.t - PLAY - 24 - 9 * i
	return since >= 0 and since < 84 and since % 28 < 18

## Two players on the tall wall: a weak brick pushed in alone slides back out after half a second.
func _springs() -> void:
	for e in s.weak:
		if e.push >= 0 and not e.done and s.t - e.push > 30:
			e.push = -1
			play("creak")
			var q := _rect(e.k, e.i)
			_puff(q.get_center().x, WY[e.k] + 4.0, q.position.y + BH * 0.5, 22.0)

func _hits() -> void:
	if s.w > 2 or s.timeup:
		return
	var k: int = s.w
	var blows := []       # every blow is seen first, and only then they land: [who, the weak brick or {}, the other brick]
	for h in s.heroes:
		var b: Dictionary = Hero.blow(h)
		if b.is_empty() or h.get("spent", -1) == h.swing:
			continue
		var hy: float = h.y
		if hy - float(WY[k]) > 42.0:
			continue
		var kind: String = b.kind
		var hz: float = h.z
		var hx: float = h.x + int(h.dir) * float(TIP[kind])
		var lo := 104.0
		var hi := 156.0
		if kind == "kick":
			lo = 50.0
			hi = 104.0
		elif kind == "air":
			lo = hz + 70.0
			hi = hz + 120.0
		var found := {}
		for e in s.weak:
			if e.k != k or e.done:
				continue
			var q := _rect(k, e.i)
			var zc := q.position.y + BH * 0.5
			if zc >= lo and zc <= hi and hx >= q.position.x - 8.0 and hx <= q.end.x + 8.0:
				found = e
				break
		if not found.is_empty():
			h.spent = h.swing
			blows.append([h, found, -1])
			continue
		var best := -1
		var near := 999.0
		var n := _cols(k)
		for r in int(WROWS[k]):
			var zc := r * BH + BH * 0.5
			if zc < lo or zc > hi:
				continue
			for c in n:
				var i := r * n + c
				if int(s.cells[k][i]) == 0:
					continue
				var q := _rect(k, i)
				if hx >= q.position.x and hx <= q.end.x and absf(zc - (lo + hi) * 0.5) < near:
					near = absf(zc - (lo + hi) * 0.5)
					best = i
		if best >= 0:
			h.spent = h.swing
			blows.append([h, {}, best])
	var seen := []
	for one in blows:
		var e: Dictionary = one[1]
		if e.is_empty():
			if int(s.cells[k][one[2]]) > 0:
				_crack(one[0], k, one[2])
			continue
		if seen.has(e.i):
			continue
		seen.append(e.i)
		var who := []
		for other in blows:     # both on the same weak brick: it is a blow of both
			if not other[1].is_empty() and other[1].i == e.i:
				who.append(other[0])
		if not e.done:
			_hit_weak(who, e)

func _crack(h: Dictionary, k: int, i: int) -> void:
	if int(s.cells[k][i]) < 4:
		s.cells[k][i] = mini(int(s.cells[k][i]) + 1, 3)
	s.wrong[k] += 1
	s.hold = 3
	s.shake = 3
	s.flash = [k, i, s.t]
	play("thud")
	var q := _rect(k, i)
	_puff(q.get_center().x - int(h.dir) * 14.0, WY[k] + 6.0, q.position.y + BH * 0.3, 16.0)
	_puff(q.get_center().x, WY[k] + 6.0, q.position.y, 12.0)

func _hit_weak(who: Array, e: Dictionary) -> void:
	var h: Dictionary = who[0]
	var k: int = e.k
	var q := _rect(k, e.i)
	if e.loose:
		e.loose = false
		s.hold = 4
		s.shake = 4
		play("clack")
		s.flash = [k, e.i, s.t]
		s.fly.append([q.get_center().x, WY[k] + 6.0, q.position.y + 2.0, int(h.dir) * 1.6 + rand_float(-0.5, 0.5), rand_float(1.4, 2.2),
			rand_float(2.0, 3.5), 0.0, int(h.dir) * rand_float(0.08, 0.16), 0, rand_int(0, 999), q.size.x, 0, -1.0])
		for one in who:
			s.score[one.slot] += 10 / who.size()
		s.pops.append({"x": q.get_center().x, "y": WY[k] - q.end.y - 10.0, "t": 0, "text": "10", "size": 22})
		_puff(q.get_center().x, WY[k] + 6.0, q.position.y + BH * 0.5, 20.0)
		return
	if not e.on:
		_crack(h, k, e.i)
		return
	e.push = s.t
	e.by = []
	for one in who:
		e.by.append(one.slot)
	var group := []
	for o in s.weak:
		if o.k == k and not o.done and o.sect == e.sect:
			group.append(o)
	for o in group:
		if o.push < 0 or s.t - o.push > 30:
			s.hold = 4
			s.shake = 5
			s.flash = [k, e.i, s.t]
			play("crack")
			play("creak")
			return
	_collapse(k, e.sect, group)

## The weak bricks of a section are out: everything that rested on them comes down.
func _collapse(k: int, sect: int, group: Array) -> void:
	var slots := []
	var holes := []
	for e in group:
		e.done = true
		for slot in e.by:
			if not slots.has(slot):
				slots.append(slot)
		var q := _rect(k, e.i)
		holes.append(q)
		s.cells[k][e.i] = 0
		var dir: int = s.heroes[e.by[0]].dir
		# punched through: it tumbles away behind the wall
		s.fly.append([q.get_center().x, WY[k] - 2.0, q.position.y, dir * 1.2, -2.6, 2.4, 0.0, dir * 0.2, 0, k * 1000 + int(e.i), q.size.x, 0, -1.0])
		s.pops.append({"x": q.get_center().x, "y": WY[k] - q.position.y - BH * 0.5, "t": 0, "text": "", "size": 70, "burst": true})
	var x0: float = WX0[k]
	var span: float = float(WX1[k]) - x0
	var count := 0
	var n := _cols(k)
	for i in s.cells[k].size():
		if int(s.cells[k][i]) == 0:
			continue
		var q := _rect(k, i)
		var mid := q.get_center().x
		if k == 1 and (mid < SPLIT) != (sect == 0):
			continue
		var hole: Rect2 = holes[0]
		for o: Rect2 in holes:
			if absf(o.get_center().x - mid) < absf(hole.get_center().x - mid):
				hole = o
		var dx := mid - hole.get_center().x
		var row: int = i / n
		var dr := float(row) - hole.position.y / BH
		var delay := 0.0
		var vy := rand_float(-0.9, 1.3)
		if dr > 0.0 and absf(dx) < BW * 0.6 + dr * BW * 0.45:
			delay = SILENCE + dr * 3.0 + rand_float(0, 3)
		elif k == 2:
			delay = SILENCE + CONE + (mid - x0) / span * WAVE + (int(WROWS[k]) - row) * 1.2 + rand_float(0, 5)
		else:
			delay = SILENCE + CONE * 0.6 + absf(dx) / BW * 4.0 + (int(WROWS[k]) - row) * 2.0 + rand_float(0, 6)
		if k == 2:
			vy = 0.5 + q.position.y * 0.007 + rand_float(0.0, 0.7)
		s.fly.append([mid, WY[k], q.position.y, rand_float(-0.8, 0.8) + signf(dx) * 0.4, vy, rand_float(0.0, 1.6), 0.0,
			rand_float(-0.1, 0.1), maxi(int(delay), 1), k * 1000 + i, q.size.x, 0, -1.0])
		s.cells[k][i] = 0
		count += 1
	var points := 10 * count + 10 * group.size() + (500 if k == 2 else 200)
	var clean: bool = s.wrong[k] == 0 and not _standing(k)
	var at := Vector2(holes[0].get_center().x, WY[k] - holes[0].end.y - 30.0)
	for slot in slots:
		s.score[slot] += points / slots.size()
		if clean:
			s.score[slot] += 300 / slots.size()
	s.pops.append({"x": at.x, "y": at.y, "t": -70, "text": str(points), "size": 40 if k == 2 else 32})
	if clean:
		s.pops.append({"x": at.x, "y": at.y + 46.0, "t": -90, "text": "CLEAN!", "size": 30})
	s.hold = 6
	s.shake = 9
	play("crack")
	if k == 0 or (k == 1 and sect == 1):
		s.w = k + 1
		s.wake = s.t + 80
	elif k == 1:
		s.wake = s.t + 80
	else:
		s.w = 3
		s.fin = s.t
		s.end_at = maxi(s.t + 400, 21 * 60)

func _fliers() -> void:
	s.land_cd = maxi(s.land_cd - 1, 0)
	var keep := []
	for f in s.fly:
		if f[FD] > 0:
			f[FD] -= 1
			keep.append(f)
			continue
		if f[FS] > 0:   # lying down: it rocks once more and settles flat
			f[FS] += 1
			var flat: float = roundf(f[FA] / PI) * PI + (Kit.noise(int(f[FT])) - 0.5) * 0.3
			f[FA] = lerpf(f[FA], flat, 0.35)
			f[FX] += f[FVX]
			f[FVX] *= 0.6
			if f[FS] >= 8:
				_lie(f)
			else:
				keep.append(f)
			continue
		f[FX] += f[FVX]
		f[FY] += f[FVY]
		f[FZ] += f[FVZ]
		f[FVZ] -= GRAV
		f[FA] += f[FVA]
		if f[FY] > 528.0:
			f[FY] = 528.0
			f[FVY] = 0.0
		elif f[FY] < 358.0:   # the foot of the house: nothing lies beyond the street
			f[FY] = 358.0
			f[FVY] = 0.0
		if f[FZ] < 60.0 and f[FP] < 0.0:
			f[FP] = _pile(f[FX], f[FY])
		if f[FVZ] < 0.0 and f[FZ] > 28.0 and f[FZ] < 178.0:
			_bonk(f)
		if f[FP] >= 0.0 and f[FZ] <= f[FP] and f[FVZ] < 0.0:
			f[FZ] = f[FP]
			if f[FVZ] < -2.6:
				if rand_int(0, 2) == 0:
					_puff(f[FX], f[FY], 4.0, rand_float(14.0, 26.0))
				if s.land_cd == 0:
					play("land")
					s.land_cd = 3
				f[FVZ] = -f[FVZ] * 0.32
				f[FVX] *= 0.6
				f[FVY] *= 0.4
				f[FVA] *= 0.5
			else:
				f[FS] = 1
				f[FVZ] = 0.0
		keep.append(f)
	s.fly = keep

## How high the bricks already lying here are.
func _pile(x: float, y: float) -> float:
	var n := 0
	for r in s.rest[_band(y)]:
		if absf(float(r[0]) - x) < 34.0 and absf(float(r[1]) - y) < 9.0:
			n += 1
	return minf(n * 8.0, 34.0)

func _lie(f: Array) -> void:
	var y: float = f[FY]
	for k in 3:   # never lying inside a wall that still stands
		if _standing(k) and absf(y - float(WY[k])) < 10.0:
			y = float(WY[k]) + (10.0 if y >= float(WY[k]) else -10.0)
	var band: Array = s.rest[_band(y)]
	band.append([f[FX], y, f[FP] if f[FP] >= 0.0 else 0.0, f[FA], f[FT], f[FW]])

func _bonk(f: Array) -> void:
	var x: float = f[FX]
	for h in s.heroes:
		if absf(float(f[FX]) - float(h.x)) < 34.0 and absf(float(f[FY]) - float(h.y)) < 22.0 and f[FZ] < 170.0 and f[FZ] > 60.0:
			var got := Hero.hurt(h, 0, x)
			if got == "":
				continue
			play("bonk" if got == "hit" else "tok")
			f[FVZ] = 2.5
			f[FVX] = (1.0 if x < float(h.x) else -1.0) * -2.0
			if got == "hit":
				s.pops.append({"x": h.x, "y": h.y - 200.0, "t": 0, "text": "OW!", "size": 24})

func _puff(x: float, y: float, z: float, size: float) -> void:
	if s.puffs.size() >= 80:
		s.puffs.pop_front()
	s.puffs.append([x, y, z, 0, size, rand_float(-0.5, 0.5)])
	if absf(x - MAN.x) < 120.0 and absf(y - MAN.y) < 50.0 and s.t - int(s.man_t) > 150 and s.w >= 1:
		s.man_t = s.t

func _puffs() -> void:
	for p in s.puffs:
		p[3] += 1
		p[0] += p[5]
		p[2] += 0.35
	s.puffs = s.puffs.filter(func(p): return p[3] < 80)
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		for p in s.puffs:
			if absf(float(p[0]) - float(h.x)) < float(p[4]) + 20.0 and absf(float(p[1]) - float(h.y)) < 30.0:
				s.dust[i] = minf(s.dust[i] + 0.0015, 1.0)

func _ending() -> void:
	if s.fin < 0:
		return
	var age: int = s.t - s.fin
	for i in s.players:
		var h: Dictionary = s.heroes[i]
		var reach := SILENCE + CONE + (float(h.x) - 112.0) / 736.0 * WAVE + 20.0
		if age > reach:
			s.dust[i] = minf(s.dust[i] + 0.025, 1.0)
	if age > SILENCE + CONE and age < SILENCE + CONE + 150 and age % 7 == 0:   # the dust runs along with the fall
		var x := 112.0 + (age - SILENCE - CONE) / WAVE * 736.0
		_puff(x + rand_float(-30, 30), rand_float(380.0, 460.0), rand_float(0.0, 60.0), rand_float(40.0, 70.0))
	if age >= 240 and not s.cheered:
		s.cheered = true
		play("tada")
		for h in s.heroes:
			Hero.cheer(h)

func finished() -> bool:
	if s.fin >= 0:
		return s.t >= s.end_at
	return s.t >= PLAY + 150

# ---------------------------------------------------------------- the bot

## The brick player p goes for: {"x", "r", "wait", "sync", "shared"}, or {} when there is nothing to do.
func _target(p: int) -> Dictionary:
	if s.w > 2:
		return {}
	var list := []
	for e in s.weak:
		if e.k == s.w and not e.done and (e.on or e.loose):
			list.append(e)
	var wait := false
	if list.is_empty():
		wait = true
		for e in s.weak:
			if e.k == s.w and not e.done:
				list.append(e)
				break
	if list.is_empty():
		return {}
	var e: Dictionary = list[p % list.size()]
	var q := _rect(e.k, e.i)
	return {"x": q.get_center().x, "r": int(q.position.y / BH), "wait": wait, "sync": list.size() > 1 and not e.loose,
		"shared": list.size() == 1}

## Where player p stands and which blow it gives.
func _plan(p: int) -> Dictionary:
	var tg := _target(p)
	if tg.is_empty():
		return {}
	var h: Dictionary = s.heroes[p]
	var r: int = tg.r
	var kind := "kick" if r <= 3 else ("punch" if r <= 5 else "air")
	var tip: float = TIP[kind]
	var x: float = tg.x
	var face := 1 if float(h.x) < x else -1
	if s.players > 1 and tg.shared:
		face = 1 if p == 0 else -1
	if x - tip < 40.0:
		face = -1
	elif x + tip > 920.0:
		face = 1
	return {"x": x - face * tip, "y": float(WY[s.w]) + 16.0, "face": face, "kind": kind, "wait": tg.wait, "sync": tg.sync}

func _ready_at(p: int, plan: Dictionary) -> bool:
	var h: Dictionary = s.heroes[p]
	return absf(float(plan.x) - float(h.x)) <= 5.0 and absf(float(plan.y) - float(h.y)) <= 5.0 and int(h.dir) == int(plan.face) \
		and h.st in ["idle", "walk"]

func _danger(h: Dictionary) -> bool:
	for f in s.fly:
		if f[FD] < 45 and f[FZ] > 10.0 and f[FVY] > -1.0 and absf(float(f[FX]) - float(h.x)) < 80.0 \
			and float(h.y) - float(f[FY]) < 70.0 and float(f[FY]) - float(h.y) < 40.0:
			return true
	return false

func bot(p: int) -> int:
	var h: Dictionary = s.heroes[p]
	if s.t >= PLAY or s.cheered:
		return 0
	if h.st == "jump":
		return Kit.KICK if h.air < 0 and h.t >= 7 else 0
	if h.st in ["punch", "kick", "hurt"]:
		return 0
	if _danger(h):
		return Kit.GUARD
	if s.w > 2:
		return Kit.DOWN if float(h.y) < 472.0 else 0
	var plan := _plan(p)
	if plan.is_empty():
		return 0
	var dx: float = float(plan.x) - float(h.x)
	var dy: float = float(plan.y) - float(h.y)
	var out := 0
	if absf(dx) > 5.0:
		out |= Kit.RIGHT if dx > 0.0 else Kit.LEFT
	if absf(dy) > 5.0:
		out |= Kit.DOWN if dy > 0.0 else Kit.UP
	if out != 0:
		return out
	if int(h.dir) != int(plan.face):
		return Kit.RIGHT if int(plan.face) > 0 else Kit.LEFT
	if plan.wait or int(h.last) != 0:
		return 0
	if plan.sync:
		var other := _plan(1 - p)
		if other.is_empty() or not _ready_at(1 - p, other):
			return 0
	return Kit.JUMP if plan.kind == "air" else (Kit.KICK if plan.kind == "kick" else Kit.PUNCH)

# ---------------------------------------------------------------- drawing

func _tone(t: int) -> Color:
	return (BRICKS[int(Kit.noise(t) * 5.99)] as Color).darkened(0.16 * Kit.noise(t + 7))

## Where a brick of wall k is on the screen. The tall wall leans toward us: its top comes down and grows a little.
func _scr(k: int, q: Rect2) -> Rect2:
	var wy: float = WY[k]
	if k != 2 or s.lean <= 0.0:
		return Rect2(q.position.x, wy - q.position.y - BH, q.size.x, BH)
	var lean: float = s.lean
	var sq := 1.0 - 0.07 * lean
	var g := 1.0 + 0.05 * lean * (q.position.y + BH * 0.5) / 286.0
	return Rect2(480.0 + (q.position.x - 480.0) * g, wy - (q.position.y + BH) * sq, q.size.x * g, BH * sq)

func draw(c: CanvasItem) -> void:
	var jolt: Vector2 = Vector2(sin(s.t * 2.3), cos(s.t * 3.1)) * s.shake * 0.45
	_house(c)
	var moving := [[], [], [], []]
	var waiting := [[], [], [], []]
	for f in s.fly:
		if f[FD] > 0:
			waiting[_band(f[FY])].append(f)
		else:
			moving[_band(f[FY])].append(f)
	var actors := [[], [], [], []]
	for h in s.heroes:
		actors[_band(h.y)].append(h)
	actors[_band(MAN.y)].append({"man": true, "y": MAN.y})
	for b in 4:
		if b >= 1:
			var k := 3 - b
			if k == 2 and s.lean > 0.0 and s.fin < 0:   # the shadow of the leaning wall on the street
				c.draw_rect(Rect2(112, 372, 736, 4.0 + 22.0 * s.lean), Color(0.1, 0.04, 0.14, 0.25 + 0.1 * s.lean))
			_wall(c, k, jolt if k == s.w or (s.w == k + 1 and s.shake > 0) else Vector2.ZERO)
			for f in waiting[b]:
				_waiting(c, f)
		for r in s.rest[b]:
			_lying(c, r)
		var list: Array = actors[b]
		list.sort_custom(func(a, d): return float(a.y) < float(d.y))
		var fs: Array = moving[b]
		var drawn := 0
		fs.sort_custom(func(a, d): return float(a[FY]) < float(d[FY]))
		for a in list:
			while drawn < fs.size() and float(fs[drawn][FY]) <= float(a.y):
				_flier(c, fs[drawn])
				drawn += 1
			if a.has("man"):
				_man(c)
			else:
				_hero(c, a)
		while drawn < fs.size():
			_flier(c, fs[drawn])
			drawn += 1
	_dust(c)
	for p in s.pops:
		if p.t < 0:
			continue
		if p.has("burst"):
			Kit.burst(c, Vector2(p.x, p.y), p.t, p.size, DUSTC, int(p.x))
			continue
		var up := Kit.ease_out(Kit.span(p.t, 0, 14))
		var col := GOLD if p.text != "OW!" else Color("ff7a6b")
		Kit.text(c, p.text, Vector2(p.x, p.y - 34.0 * up), p.size, Color(col, 1.0 - Kit.span(p.t, 44, 60)))
	if s.timeup:
		var u := Kit.overshoot(Kit.span(s.t, PLAY, PLAY + 16))
		c.draw_set_transform(Vector2(480, 210), 0.0, Vector2(u, u))
		Kit.text(c, "TIME!", Vector2.ZERO, 76, GOLD)
		c.draw_set_transform(Vector2.ZERO)

func _wall(c: CanvasItem, k: int, jolt: Vector2) -> void:
	var cells: Array = s.cells[k]
	var back := 0.0 if s.w > 2 else clampf((k - s.w) * 0.2, 0.0, 0.45)
	var mortar := MORTAR.lerp(SHADE, back)
	var flash: Array = s.flash
	for i in cells.size():
		var v: int = cells[i]
		if v == 0 or v == 5:
			continue
		var r := _scr(k, _rect(k, i))
		r.position += jolt
		var col := _tone(k * 1000 + i).lerp(SHADE, back)
		c.draw_rect(r, mortar)
		var inner := Rect2(r.position.x + 1.5, r.position.y + 2.0, r.size.x - 3.0, r.size.y - 3.5)
		c.draw_rect(inner, col)
		c.draw_line(Vector2(inner.position.x + 2.0, inner.position.y + 1.5), Vector2(inner.end.x - 2.0, inner.position.y + 1.5), col.lightened(0.2), 2.0)
		if v >= 2:
			_cracks(c, inner, k * 1000 + i, v - 1)
		if int(flash[0]) == k and int(flash[1]) == i and s.t - int(flash[2]) < 5:
			c.draw_rect(r, Color(1, 1, 1, 0.8))
	if k == 1:
		_window(c, jolt)
	if k == 0 or (k == 1 and int(cells[0]) > 0):
		_moss(c, k)
	for e in s.weak:
		if e.k == k and not e.done:
			_weak(c, e, jolt, back)

func _cracks(c: CanvasItem, r: Rect2, n: int, deep: int) -> void:
	for j in deep:
		var a := Vector2(r.position.x + r.size.x * (0.25 + 0.5 * Kit.noise(n + j * 13)), r.position.y + 1.0)
		var b := a + Vector2(-6.0 + 12.0 * Kit.noise(n + j * 5), r.size.y * 0.45)
		var d := Vector2(a.x + (-8.0 + 16.0 * Kit.noise(n + j * 9)), r.end.y - 1.0)
		c.draw_polyline(PackedVector2Array([a, b, d]), INK, 2.0)
		c.draw_line(b, b + Vector2(9.0 if j % 2 == 0 else -9.0, 3.0), INK, 1.5)

func _window(c: CanvasItem, jolt: Vector2) -> void:
	var cells: Array = s.cells[1]
	var n := _cols(1)
	var still := false
	for r in [WIN_R0, WIN_R1]:
		for x in [WIN_X0 - 10.0, WIN_X1 + 10.0]:
			var i := _cell_at(1, x, r)
			if i >= 0 and int(cells[i]) > 0:
				still = true
	if not still:
		return
	var wy: float = WY[1]
	var top := wy - (WIN_R1 + 1) * BH + jolt.y
	var bot_y := wy - WIN_R0 * BH + jolt.y
	var x0 := WIN_X0 + jolt.x
	var x1 := WIN_X1 + jolt.x
	c.draw_rect(Rect2(x0, top, x1 - x0, 6), Color(0.1, 0.04, 0.14, 0.45))     # the shade inside the opening
	c.draw_rect(Rect2(x0, top, 5, bot_y - top), Color(0.1, 0.04, 0.14, 0.35))
	Kit.box(c, Rect2(x0 - 8, bot_y - 1, x1 - x0 + 16, 8), Color("c9b4ad"), 2.0)   # the sill
	Kit.box(c, Rect2(x0 - 10, top - 8, x1 - x0 + 20, 9), Color("b9a39f"), 2.0)    # the lintel
	c.draw_line(Vector2(x0 - 8, bot_y), Vector2(x1 + 8, bot_y), Color("e3d3cc"), 2.0)
	for j in 3:   # old iron bars, one bent
		var bx := x0 + (x1 - x0) * (j + 1) / 4.0
		var bend := 6.0 if j == 1 else 0.0
		c.draw_polyline(PackedVector2Array([Vector2(bx, top + 1), Vector2(bx + bend, (top + bot_y) * 0.5), Vector2(bx, bot_y)]), INK, 4.0)
		c.draw_polyline(PackedVector2Array([Vector2(bx, top + 1), Vector2(bx + bend, (top + bot_y) * 0.5), Vector2(bx, bot_y)]), Color("6b5a66"), 2.0)

func _moss(c: CanvasItem, k: int) -> void:
	var wy: float = WY[k]
	var n := _cols(k)
	for col in n:
		if int(s.cells[k][col]) == 0 or Kit.noise(k * 50 + col) < 0.45:
			continue
		var q := _rect(k, col)
		var x := q.position.x + q.size.x * Kit.noise(k * 70 + col)
		c.draw_circle(Vector2(x, wy - 3), 6.0, Color("3f6b3a"))
		c.draw_circle(Vector2(x + 6, wy - 2), 4.5, Color("5c8f45"))
		c.draw_circle(Vector2(x - 5, wy - 1), 3.5, Color("4d7d3f"))

## The brick that carries the others. It shakes, its mortar is a dark gap, and dust runs out under it.
func _weak(c: CanvasItem, e: Dictionary, jolt: Vector2, back: float) -> void:
	var k: int = e.k
	var r := _scr(k, _rect(k, e.i))
	r.position += jolt
	var wy: float = WY[k]
	var col := _tone(k * 1000 + int(e.i)).lerp(SHADE, back)
	var live: bool = k == s.w
	if e.loose:
		# the weak one hides in the dark behind a loose brick that sticks out and wobbles
		c.draw_rect(r.grow(1.5), INK)
		var wob := sin(s.t * 0.23 + e.i) * 0.06 if live else 0.0
		var out := Vector2(-2, 6)
		c.draw_rect(Rect2(r.position.x + 2, r.end.y, r.size.x, 6), Color(0.08, 0.03, 0.12, 0.45))   # its shadow on the wall
		var face := Rect2(r.position + out, r.size)
		var lit := col.lightened(0.28)
		Kit.shape(c, PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), face.position + Vector2(face.size.x, 0), face.position]), lit, 2.0)
		_quad(c, face.get_center(), face.size.x, face.size.y, wob, col.lightened(0.05))
		if live and s.t % 50 < 20:
			var u: float = (s.t % 50) / 20.0
			c.draw_circle(Vector2(face.position.x + face.size.x * 0.3, face.end.y + 30.0 * u * u), 2.0, Color(DUSTC, 1.0 - u))
		return
	if not e.on:
		c.draw_rect(r, MORTAR.lerp(SHADE, back))
		var inner := Rect2(r.position.x + 1.5, r.position.y + 2.0, r.size.x - 3.0, r.size.y - 3.5)
		c.draw_rect(inner, col)
		c.draw_line(Vector2(inner.position.x + 2.0, inner.position.y + 1.5), Vector2(inner.end.x - 2.0, inner.position.y + 1.5), col.lightened(0.2), 2.0)
		return
	var pushed: bool = e.push >= 0
	var amp := 1.5
	if k == 0:
		amp = 1.8 + (2.2 if s.t % 55 < 9 else 0.0)
	if pushed:
		amp = 3.2
	var shiver := Vector2(sin(s.t * 2.1 + e.i) * amp, sin(s.t * 3.3) * amp * 0.4)
	c.draw_rect(r.grow(3.0), INK)   # crumbled mortar all round
	var deep: bool = k == 2 or pushed
	var face := r.grow(-2.5 if deep else -1.0)
	face.position += shiver
	if deep:   # sunk into the wall: a dark top edge of the hole above it
		face.position.y += 2.0
	var fill := col.lightened(0.12)
	if deep:
		fill = col.darkened(0.25)
	c.draw_rect(face, fill)
	c.draw_line(Vector2(face.position.x + 2, face.position.y + 2), Vector2(face.end.x - 2, face.position.y + 2), fill.lightened(0.3), 2.0)
	c.draw_line(Vector2(face.position.x + 2, face.end.y - 1), Vector2(face.end.x - 2, face.end.y - 1), fill.darkened(0.35), 2.0)
	if deep:
		c.draw_rect(Rect2(r.position.x - 1, r.position.y - 1, r.size.x + 2, 5), Color(0.06, 0.02, 0.1, 0.8))
	# the dust that runs out of it, down the wall, onto a small heap
	var life := 42.0
	for j in 9:
		var age := fposmod(s.t + j * life / 9.0, life) / life
		var lap := int((s.t + j * life / 9.0) / life)
		var px := r.position.x + 5.0 + (r.size.x - 10.0) * Kit.noise(int(e.i) * 31 + j * 7 + lap * 101)
		var py := r.end.y + 2.0 + age * age * (wy - r.end.y - 2.0)
		c.draw_circle(Vector2(px + sin(age * 7.0 + j) * 2.0, py), 2.6 - 1.4 * age, Color(DUSTC, 0.9 * (1.0 - age * 0.7)))
	var mx := r.get_center().x
	var heap := 9.0 + 3.0 * sin(s.t * 0.05)
	Kit.shape(c, PackedVector2Array([Vector2(mx - 22, wy + 3), Vector2(mx - 8, wy + 3 - heap * 0.8), Vector2(mx + 3, wy + 2 - heap),
		Vector2(mx + 14, wy + 3 - heap * 0.6), Vector2(mx + 24, wy + 3)]), DUSTC.darkened(0.12), 1.5)

## A brick turned by angle a around its middle.
func _quad(c: CanvasItem, ctr: Vector2, w: float, h: float, a: float, col: Color) -> void:
	var ax := Vector2(cos(a), sin(a)) * (w * 0.5)
	var ay := Vector2(-sin(a), cos(a)) * (h * 0.5)
	var pts := PackedVector2Array([ctr - ax - ay, ctr + ax - ay, ctr + ax + ay, ctr - ax + ay, ctr - ax - ay])
	c.draw_colored_polygon(pts.slice(0, 4), col)
	c.draw_polyline(pts, INK, 2.5)
	c.draw_line(ctr - ax * 0.85 - ay * 0.7, ctr + ax * 0.85 - ay * 0.7, col.lightened(0.22), 2.0)

func _waiting(c: CanvasItem, f: Array) -> void:
	# still in the wall, a moment before it lets go: it sags and shivers
	var d: int = f[FD]
	var sag := 2.0 * (1.0 - Kit.span(d, 0, 14)) if d < 14 else 0.0
	var k := 3 - _band(f[FY])
	var r := _scr(k, Rect2(float(f[FX]) - float(f[FW]) * 0.5, f[FZ], f[FW], BH))
	var shiver := sin(s.t * 2.7 + float(f[FT])) * (1.2 if d < 10 else 0.0)
	r.position += Vector2(shiver, sag)
	var col := _tone(int(f[FT]))
	c.draw_rect(r, MORTAR)
	c.draw_rect(Rect2(r.position.x + 1.5, r.position.y + 2.0, r.size.x - 3.0, r.size.y - 3.5), col)
	c.draw_line(Vector2(r.position.x + 3.5, r.position.y + 3.5), Vector2(r.end.x - 3.5, r.position.y + 3.5), col.lightened(0.2), 2.0)

func _flier(c: CanvasItem, f: Array) -> void:
	var z: float = f[FZ]
	var k := clampf(1.0 - z / 300.0, 0.3, 1.0)
	var w: float = f[FW]
	c.draw_rect(Rect2(float(f[FX]) - w * 0.45 * k, float(f[FY]) - 3.0 * k, w * 0.9 * k, 6.0 * k), Color(0.08, 0.03, 0.12, 0.35 * k))
	_quad(c, Vector2(f[FX], float(f[FY]) - z - BH * 0.5), w - 1.0, BH - 2.0, f[FA], _tone(int(f[FT])))

func _lying(c: CanvasItem, r: Array) -> void:
	var w: float = r[5]
	var x: float = r[0]
	var y: float = r[1]
	var z: float = r[2]
	if z < 1.0:
		c.draw_line(Vector2(x - w * 0.5, y + 1.0), Vector2(x + w * 0.5, y + 1.0), Color(0.08, 0.03, 0.12, 0.4), 5.0)
	_quad(c, Vector2(x, y - z - BH * 0.5 + 1.0), w - 1.0, BH - 2.0, r[3], _tone(int(r[4])).darkened(0.08))

# ---------------------------------------------------------------- the house at the back and its painting

func _house(c: CanvasItem) -> void:
	var top := 66.0
	c.draw_rect(Rect2(96, top, 768, 372 - top), Color("e9cdb9"))
	c.draw_rect(Rect2(96, top, 768, 372 - top), INK, false, 3.0)
	Kit.shape(c, PackedVector2Array([Vector2(78, top + 2), Vector2(124, 36), Vector2(836, 36), Vector2(882, top + 2)]), Color("b4523c"))
	for j in 26:
		var x := 112.0 + j * 28.5
		c.draw_line(Vector2(x, 40), Vector2(x - 6.0 + 12.0 * j / 25.0, top - 2), Color("7e3329"), 2.0)
	c.draw_line(Vector2(104, 50), Vector2(856, 50), Color("d97a5c"), 2.0)
	Kit.box(c, Rect2(88, top - 3, 784, 7), Color("f6e6d8"), 2.0)
	if s.fin >= 0:
		_painting(c)

func _oval(c: CanvasItem, at: Vector2, rx: float, ry: float, col: Color, line := 2.5) -> void:
	var pts := PackedVector2Array()
	for j in 12:
		var a := TAU * j / 12.0
		pts.append(at + Vector2(cos(a) * rx, sin(a) * ry))
	c.draw_colored_polygon(pts, col)
	if line > 0.0:
		pts.append(pts[0])
		c.draw_polyline(pts, INK, line)

## Blue sky, a sun, two araucarias, blue jays, a yellow ipe, flowers and a border of triangles. No letters.
func _painting(c: CanvasItem) -> void:
	var px0 := 128.0
	var px1 := 832.0
	var py0 := 116.0
	var py1 := 364.0
	c.draw_rect(Rect2(px0, py0, px1 - px0, 54), Color("2c63b8"))
	c.draw_rect(Rect2(px0, py0 + 54, px1 - px0, 56), Color("3f8fd9"))
	c.draw_rect(Rect2(px0, py0 + 110, px1 - px0, py1 - py0 - 110), Color("7fcbe6"))
	# the sun with its triangle rays
	var sun := Vector2(742, 184)
	for j in 12:
		var a := TAU * j / 12.0 + 0.2
		var d := Vector2(cos(a), sin(a))
		Kit.shape(c, PackedVector2Array([sun + d * 40 + d.orthogonal() * 9, sun + d * 62, sun + d * 40 - d.orthogonal() * 9]), Color("ff9b3d"), 2.0)
	Kit.disc(c, sun, 36, Color("ffd84a"))
	_oval(c, sun, 24, 24, Color("ffe98a"), 0.0)
	# green hills
	var hill := PackedVector2Array([Vector2(px0, 300)])
	for j in 15:
		var x := px0 + (px1 - px0) * j / 14.0
		hill.append(Vector2(x, 292 - 18 * sin(j * 0.9) - 10 * sin(j * 2.3)))
	hill.append(Vector2(px1, py1))
	hill.append(Vector2(px0, py1))
	Kit.shape(c, hill, Color("5aae4f"), 2.5)
	# two araucarias: a straight trunk and a cup of flat dark clumps
	for t in [[232.0, 150.0, 1.0], [372.0, 182.0, 0.8]]:
		var x: float = t[0]
		var top: float = t[1]
		var k: float = t[2]
		c.draw_line(Vector2(x, 330), Vector2(x, top + 14), INK, 11.0 * k)
		c.draw_line(Vector2(x, 330), Vector2(x, top + 14), Color("6b4030"), 7.0 * k)
		for side in [-1.0, 1.0]:
			for j in 3:
				var arm := Vector2(x + side * (26 + j * 18) * k, top + 8 + j * 15 * k)
				c.draw_line(Vector2(x, top + 30 + j * 20 * k), arm, Color("4a2c22"), 4.0 * k)
				_oval(c, arm, (22 - j * 3) * k, 7 * k, Color("2f6b3a"))
				_oval(c, arm + Vector2(0, -3) * k, (16 - j * 3) * k, 3 * k, Color("4f9a4a"), 0.0)
		_oval(c, Vector2(x, top + 6), 24 * k, 8 * k, Color("2f6b3a"))
	# a yellow ipe
	c.draw_line(Vector2(640, 332), Vector2(632, 250), INK, 10.0)
	c.draw_line(Vector2(640, 332), Vector2(632, 250), Color("6b4030"), 6.0)
	for b in [[600.0, 248.0, 30.0], [646.0, 232.0, 34.0], [684.0, 256.0, 26.0], [626.0, 268.0, 24.0], [664.0, 272.0, 22.0]]:
		_oval(c, Vector2(b[0], b[1]), b[2], b[2] * 0.75, Color("ffcf2e"))
		_oval(c, Vector2(float(b[0]) - 6, float(b[1]) - 6), float(b[2]) * 0.5, float(b[2]) * 0.3, Color("ffe77a"), 0.0)
	# blue jays: blue body and wings, black head
	for g in [[300.0, 150.0, 1.0, 1.0], [470.0, 132.0, -1.0, 1.2], [540.0, 196.0, 1.0, 0.9], [452.0, 236.0, -1.0, 0.8], [800.0, 262.0, -1.0, 0.7]]:
		_jay(c, Vector2(g[0], g[1]), g[2], g[3])
	# flowers along the bottom
	for j in 16:
		var at := Vector2(px0 + 24 + j * 43.0, 334.0 - 6.0 * Kit.noise(j))
		var petal := Color("ff5d8f") if j % 3 != 1 else Color("ffffff")
		for q in 4:
			var a := TAU * q / 4.0 + 0.4
			c.draw_circle(at + Vector2(cos(a), sin(a)) * 6.0, 5.5, INK)
		for q in 4:
			var a := TAU * q / 4.0 + 0.4
			c.draw_circle(at + Vector2(cos(a), sin(a)) * 6.0, 4.0, petal)
		c.draw_circle(at, 3.5, GOLD)
	# a border of triangles, top and bottom, like old tiles
	var tri := [Color("ffd84a"), Color("e8493f"), Color("2c63b8")]
	for j in 22:
		var x := px0 + j * 32.0
		Kit.shape(c, PackedVector2Array([Vector2(x, py1), Vector2(x + 16, py1 - 14), Vector2(x + 32, py1)]), tri[j % 3], 2.0)
		Kit.shape(c, PackedVector2Array([Vector2(x, py0), Vector2(x + 16, py0 + 12), Vector2(x + 32, py0)]), tri[(j + 1) % 3], 2.0)
	c.draw_rect(Rect2(px0, py0, px1 - px0, py1 - py0), INK, false, 4.0)

func _jay(c: CanvasItem, at: Vector2, dir: float, k: float) -> void:
	var blue := Color("1f5fd0")
	Kit.shape(c, PackedVector2Array([at + Vector2(-34 * dir, 4) * k, at + Vector2(-16 * dir, -2) * k, at + Vector2(-14 * dir, 6) * k]), blue.darkened(0.2), 2.0)
	Kit.shape(c, PackedVector2Array([at + Vector2(-6 * dir, -2) * k, at + Vector2(-22 * dir, -30) * k, at + Vector2(6 * dir, -4) * k]), blue, 2.0)
	_oval(c, at, 18 * k, 8 * k, blue)
	Kit.shape(c, PackedVector2Array([at + Vector2(-2 * dir, 0) * k, at + Vector2(10 * dir, -26) * k, at + Vector2(12 * dir, -2) * k]), Color("3b86ee"), 2.0)
	_oval(c, at + Vector2(16 * dir, -5) * k, 8 * k, 7 * k, INK, 0.0)
	c.draw_circle(at + Vector2(19 * dir, -7) * k, 1.8 * k, Color.WHITE)
	Kit.shape(c, PackedVector2Array([at + Vector2(22 * dir, -6) * k, at + Vector2(30 * dir, -4) * k, at + Vector2(22 * dir, -2) * k]), Color("2b2140"), 1.0)

# ---------------------------------------------------------------- dust, the man at lunch, the fighters

func _dust(c: CanvasItem) -> void:
	for p in s.puffs:
		var u := float(p[3]) / 80.0
		var r := float(p[4]) * (0.6 + 0.9 * u)
		var at := Vector2(p[0], float(p[1]) - float(p[2]) - r * 0.4)
		c.draw_circle(at, r, Color(DUSTC, 0.42 * (1.0 - u)))
		c.draw_circle(at + Vector2(-r * 0.25, -r * 0.25), r * 0.55, Color(1, 0.98, 0.94, 0.3 * (1.0 - u)))
	if s.fin < 0:
		return
	var age: int = s.t - s.fin
	var clear := 1.0 - Kit.span(age, 170, 270)
	if clear <= 0.0:
		return
	var front := 112.0 + Kit.span(age, SILENCE + CONE, SILENCE + CONE + WAVE) * 760.0
	for j in 14:
		var x := 100.0 + j * 60.0
		if x > front + 40.0:
			break
		var rise := 60.0 + 120.0 * Kit.span(age, SILENCE + CONE + (x - 112.0) / 736.0 * WAVE, SILENCE + CONE + (x - 112.0) / 736.0 * WAVE + 60)
		c.draw_circle(Vector2(x + 10.0 * sin(age * 0.03 + j), 400.0 - rise), 70.0 + 20.0 * Kit.noise(j), Color(DUSTC, 0.33 * clear))

## Behind the first wall somebody has been having lunch all along.
func _man(c: CanvasItem) -> void:
	var o := MAN
	var u: float = s.t - int(s.man_t)
	var lift := 0.0
	if u >= 0.0 and u < 120.0:
		lift = Kit.overshoot(Kit.span(u, 0, 10)) * (1.0 - Kit.ease_io(Kit.span(u, 96, 118)))
	var eat := 0.0
	if lift <= 0.0:
		eat = Kit.swell(Kit.span(s.t % 80, 0, 26))
	var chew := sin(s.t * 0.5) * 1.5 if lift <= 0.0 and s.t % 80 > 20 and s.t % 80 < 60 else 0.0
	Kit.shadow(c, o + Vector2(-20, 0), 120)
	var wood := Color("8a5233")
	# chair behind him
	c.draw_line(o + Vector2(22, -4), o + Vector2(22, -100), INK, 7)
	c.draw_line(o + Vector2(22, -4), o + Vector2(22, -100), wood, 4)
	c.draw_line(o + Vector2(-4, -4), o + Vector2(-4, -44), INK, 6)
	c.draw_line(o + Vector2(-4, -4), o + Vector2(-4, -44), wood.darkened(0.2), 3)
	Kit.box(c, Rect2(o.x - 8, o.y - 48, 34, 6), wood, 2.0)
	c.draw_line(o + Vector2(22, -96), o + Vector2(22, -62), wood.lightened(0.2), 2)
	# the table with its cloth
	var tx := o.x - 60.0
	c.draw_line(Vector2(tx, o.y - 4), Vector2(tx, o.y - 60), INK, 8)
	c.draw_line(Vector2(tx, o.y - 4), Vector2(tx, o.y - 60), wood, 5)
	_oval(c, Vector2(tx, o.y - 4), 16, 4, wood.darkened(0.2), 2.0)
	Kit.shape(c, PackedVector2Array([Vector2(tx - 34, o.y - 66), Vector2(tx + 34, o.y - 66), Vector2(tx + 38, o.y - 44), Vector2(tx + 12, o.y - 40), Vector2(tx - 14, o.y - 44), Vector2(tx - 38, o.y - 42)]), Color("f4efe6"), 2.5)
	for j in 4:
		c.draw_rect(Rect2(tx - 30 + j * 16, o.y - 64, 8, 8), Color("d94a3e"))
		c.draw_rect(Rect2(tx - 22 + j * 16, o.y - 56, 8, 8), Color("d94a3e"))
	_oval(c, Vector2(tx, o.y - 66), 34, 7, Color("f4efe6"), 2.5)
	# the clay pot of barreado and a banana
	Kit.shape(c, PackedVector2Array([Vector2(tx - 30, o.y - 68), Vector2(tx - 32, o.y - 84), Vector2(tx - 12, o.y - 84), Vector2(tx - 14, o.y - 68)]), Color("8e4a2b"), 2.0)
	_oval(c, Vector2(tx - 22, o.y - 85), 12, 3.5, Color("a85a35"), 2.0)
	c.draw_circle(Vector2(tx - 22, o.y - 90), 3.0, Color("6b3420"))
	c.draw_polyline(PackedVector2Array([Vector2(tx + 14, o.y - 70), Vector2(tx + 22, o.y - 73), Vector2(tx + 30, o.y - 71)]), INK, 7.0)
	c.draw_polyline(PackedVector2Array([Vector2(tx + 14, o.y - 70), Vector2(tx + 22, o.y - 73), Vector2(tx + 30, o.y - 71)]), Color("ffd84a"), 4.0)
	# him: seated, looking left, a cap and a moustache
	var skin := Color("c98d63")
	var shirt := Color("4f86c6")
	var pants := Color("3b3a55")
	var hip := o + Vector2(4, -52)
	var knee := o + Vector2(-26, -52)
	var foot := o + Vector2(-30, -6)
	Kit.limb(c, hip, knee, 13, 11, pants)
	Kit.limb(c, knee, foot, 10, 8, pants)
	Kit.limb(c, foot, foot + Vector2(-14, 0), 7, 6, INK.lightened(0.15))
	var chest := o + Vector2(0, -92)
	Kit.limb(c, hip, chest, 20, 18, shirt)
	_oval(c, hip + Vector2(-10, -14), 16, 14, shirt, 0.0)   # the belly
	var head := o + Vector2(-6, -116) + Vector2(0, -3) * lift
	Kit.limb(c, chest, head, 7, 7, skin)
	Kit.disc(c, head, 15, skin)
	Kit.shape(c, PackedVector2Array([head + Vector2(-26, -6), head + Vector2(-6, -8), head + Vector2(-4, -2), head + Vector2(-24, -2)]), Color("8a3b2e"), 2.0)
	Kit.shape(c, PackedVector2Array([head + Vector2(-14, -10), head + Vector2(-2, -20), head + Vector2(14, -14), head + Vector2(14, -6), head + Vector2(-10, -6)]), Color("a8443a"), 2.0)
	c.draw_line(head + Vector2(-16, 6), head + Vector2(-6, 7), INK, 4.0)
	var eye := head + Vector2(-9, -1) + Vector2(-1, -2) * lift
	if lift > 0.3:
		c.draw_circle(eye, 3.5, Color.WHITE)
	c.draw_circle(eye, 2.0, INK)
	c.draw_line(head + Vector2(-16 + chew, 10), head + Vector2(-8, 11 + chew), INK, 2.0)
	# the far hand: the plate, on the table or high above the dust
	var plate_rest := Vector2(tx + 6, o.y - 70)
	var plate_up := head + Vector2(-8, -48)
	var plate := plate_rest.lerp(plate_up, clampf(lift, 0.0, 1.15))
	var shoulder := chest + Vector2(-4, 2)
	var hand_far := plate + Vector2(4, 4) if lift > 0.05 else shoulder + Vector2(-22, 26)
	var elbow := Kit.joint(shoulder, hand_far, 26, 26, 1)
	Kit.limb(c, shoulder, elbow, 7, 6, shirt.darkened(0.15))
	Kit.limb(c, elbow, hand_far, 6, 5, skin.darkened(0.1))
	_oval(c, plate, 22, 5, Color("fbfbf4"), 2.0)
	_oval(c, plate + Vector2(-6, -3), 8, 3, Color("f0e6d2"), 0.0)
	_oval(c, plate + Vector2(6, -3), 8, 3.5, Color("7b3b22"), 0.0)
	c.draw_circle(plate + Vector2(1, -4), 2.5, Color("d9b25a"))
	# the near hand with the fork, from the plate to the mouth
	var mouth := head + Vector2(-14, 8)
	var hand := (plate_rest + Vector2(6, -6)).lerp(mouth + Vector2(0, 4), eat)
	if lift > 0.0:
		hand = chest + Vector2(-26, 10)
	var e2 := Kit.joint(chest + Vector2(4, 4), hand, 26, 26, 1)
	Kit.limb(c, chest + Vector2(4, 4), e2, 7, 6, shirt)
	Kit.limb(c, e2, hand, 6, 5, skin)
	c.draw_line(hand, hand + Vector2(-12, -8), INK, 4.0)
	c.draw_line(hand, hand + Vector2(-12, -8), Color("c9c9d6"), 2.0)

## The fighter as the game draws him, and the dust over him: a pale veil on the body and a few loose puffs.
func _hero(c: CanvasItem, h: Dictionary) -> void:
	Hero.draw(c, h, s.t)
	var dust: float = minf(s.dust[h.slot], 1.0)
	if dust < 0.05 or (h.blink > 0 and h.st != "hurt" and (h.blink / 3) % 2 == 1):
		return
	var low: bool = h.st == "down"
	for j in 32:      # the veil: soft lumps from the shoes to the hair, thicker on the shoulders and the head
		var u := j / 31.0
		var wide := 17.0 - 5.0 * u
		var at := Vector2((Kit.noise(j * 3 + int(h.slot)) - 0.5) * wide * 1.5, -10.0 - 160.0 * u)
		if low:
			at = Vector2(at.y + 85.0, -14.0 + at.x * 0.5)
		c.draw_circle(Vector2(h.x, h.y - h.z) + Vector2(at.x * h.dir, at.y), 13.0 + 5.0 * Kit.noise(j * 7 + 2), Color(DUSTC, dust * (0.1 + 0.08 * u)))
	for j in 6:       # loose puffs that drift off him
		var a := fposmod(s.t * 0.8 + j * 17.0, 100.0) / 100.0
		var side := -1.0 if j % 2 == 0 else 1.0
		c.draw_circle(Vector2(h.x + side * (16.0 + 14.0 * a + 6.0 * Kit.noise(j)), h.y - h.z - 40.0 - j * 22.0 - a * 26.0), 4.0 + 6.0 * a, Color(DUSTC, 0.6 * (1.0 - a) * dust))

func make_sounds() -> Dictionary:
	return {
		"thud": Synth.mix([Synth.tone(170, 70, 0.14, 0.6, "triangle"), Synth.hiss(0.1, 0.35, 0.4)]),
		"crack": Synth.mix([Synth.hiss(0.16, 0.7, 0.05), Synth.tone(420, 90, 0.2, 0.5, "square"), Synth.tone(90, 40, 0.35, 0.6)]),
		"cough": Synth.mix([Synth.hiss(0.09, 0.5, 0.35), Synth.tone(210, 120, 0.1, 0.35, "saw")]),
		"clack": Synth.mix([Synth.tone(620, 380, 0.08, 0.45, "triangle"), Synth.hiss(0.05, 0.3, 0.1)]),
		"creak": Synth.mix([Synth.tone(95, 150, 0.55, 0.22, "saw", 0.08), Synth.tone(190, 240, 0.4, 0.08, "square", 0.1)]),
		"land": Synth.mix([Synth.tone(130, 60, 0.12, 0.45, "triangle"), Synth.hiss(0.12, 0.35, 0.55)]),
		"bonk": Synth.after(Synth.tone(520, 300, 0.1, 0.5, "triangle"), Synth.tone(880, 860, 0.25, 0.25), 0.06),
		"tok": Synth.tone(700, 500, 0.07, 0.35, "triangle"),
		"bell": Synth.mix([Synth.tone(880, 878, 1.2, 0.35), Synth.tone(2217, 2210, 0.7, 0.2), Synth.tone(3520, 3500, 0.3, 0.1)]),
		"tada": Synth.after(Synth.after(Synth.tone(523, 523, 0.18, 0.3, "square"), Synth.tone(659, 659, 0.18, 0.3, "square"), 0.14),
			Synth.mix([Synth.tone(784, 784, 0.8, 0.3, "square"), Synth.tone(1047, 1047, 0.8, 0.2, "square")]), 0.28),
	}
