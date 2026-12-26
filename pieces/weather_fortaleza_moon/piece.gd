extends "res://kit/piece.gd"
## FULL MOON (Fortaleza). A warm night on the beach. One big yellow moon stands low over the sea, always in the same
## place of the screen: the street goes by in front of her. She lays a road of light on the water up to the sand.
##
## Storyboard, second by second (the events come at random times, decided in tick):
##   0.0  It is night at once: a blue veil (never black) over the whole picture, stars in the open sky, small warm
##        windows in the far towers, the street lamp lit with a soft pool on the promenade. The moon stands over
##        the sea with a pale halo; palms, sails, lamp posts and towers pass before her. The painted sun is gone. Under it the road of light: short strokes that swell and
##        shrink at their own speeds, narrow at the horizon, wide near the sand. It passes behind the boat, the rocks,
##        the sails and the palm trunks.
##   2.5  The first large wave is born at the horizon: a thin bright line where it crosses the road.
##   3.0  It runs toward us, faster as it comes. Where its crest crosses the road the light bends to one side and lifts;
##        behind the crest the road is broken in scattered dim pieces.
##   5.0  It reaches the sand: the foam spreads in a white band, brightest in front of the moon, and the wave sounds.
##        The road closes again from far to near, half a second behind the crest.
##   6.5  The foam thins to lace and draws back. The slow breath of the sea goes on every four or five seconds.
##   Every 5 to 8 s another large wave, each a little different in strength and in the side the road bends to.
##   Now and then a thin cloud slides across the moon: its edge lights up, the road dims, then comes back.
##   Once in a while a fish jumps, golden inside the road, pale outside, and leaves two rings that open and fade.
##   Around the lamp three moths circle on paths that never repeat.
## Light version: the veil, the moon, the road of a few strokes, the waves and the cloud. No fish, no moths, no stars.
##
## A thing drawn at painting x is also at 1920 - x on the turned painting beside it; less view_x on the screen.
const MOON := Vector2(492.0, 126.0)   # a place of the SCREEN: the moon is far away, so the street scrolls and she does not
const SUN := Vector2(492.0, 167.0)    # a place of the painting: its sun, radius about 22, hidden by _no_sun
const MOON_R := 31.0
const SEA_TOP := 191.0                # the line of the sea
const SHORE := 256.0                  # where the water meets the sand
const LAMP := Vector2(877.0, 40.0)    # the glass of the street lamp
const RUN := 150                      # ticks a large wave takes from the horizon to the sand
const HEAL := 230                     # by then the road is whole again
const CLOUD_T := 420
const AIR := 34                       # ticks a fish is out of the water
const LIGHT := Color(1.0, 0.95, 0.74)
# Open water, as pairs of painting x, for each band of 2 px from y 186: palms, boats, sails, rocks, people, umbrellas,
# the tower, the bike, the flowers and the lamp post stand in front of it.
const ROWS := [
	[62, 146, 167, 366, 450, 617, 694, 809, 830, 857, 943, 960], [62, 146, 167, 366, 450, 617, 694, 809, 830, 857, 943, 960],
	[62, 146, 167, 366, 450, 617, 694, 809, 830, 857, 943, 960], [62, 146, 167, 366, 450, 617, 694, 809, 830, 857, 943, 960],
	[62, 146, 167, 366, 450, 617, 694, 809, 830, 857, 943, 960], [62, 146, 167, 366, 450, 617, 694, 809, 830, 857, 943, 960],
	[62, 146, 167, 366, 450, 617, 694, 809, 830, 857, 943, 960], [62, 146, 167, 223, 243, 366, 450, 617, 694, 809, 830, 857, 943, 960],
	[62, 68, 90, 146, 167, 223, 243, 366, 450, 617, 694, 728, 748, 809, 830, 857, 943, 960], [62, 68, 90, 99, 119, 146, 167, 223, 243, 352, 450, 617, 694, 728, 748, 809, 830, 857, 943, 960],
	[62, 68, 90, 99, 119, 146, 167, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 809, 830, 857, 943, 960], [62, 68, 90, 99, 119, 146, 167, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 809, 830, 857, 943, 960],
	[62, 68, 90, 99, 119, 146, 167, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 809, 830, 857, 943, 960], [62, 68, 90, 99, 119, 146, 167, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 809, 830, 857, 943, 960],
	[62, 68, 90, 99, 119, 141, 167, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 809, 830, 857, 943, 960], [62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 757, 777, 809, 830, 857, 943, 960],
	[62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 757, 777, 809, 830, 857, 943, 960], [62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 352, 439, 617, 694, 728, 748, 757, 777, 809, 830, 857, 943, 960],
	[62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 617, 694, 728, 748, 757, 777, 809, 830, 857, 943, 960], [62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 617, 694, 698, 943, 960],
	[62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 617, 694, 698, 943, 960], [62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 617, 694, 698, 943, 960],
	[62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 617, 694, 698, 943, 960], [62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 422, 443, 617, 694, 698, 943, 960],
	[62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 422, 443, 617, 694, 698, 943, 960], [62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 422, 443, 617, 694, 698, 943, 960],
	[62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 422, 443, 617, 694, 698, 943, 960], [62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 422, 443, 617, 694, 698, 943, 960],
	[62, 68, 90, 99, 119, 141, 162, 168, 189, 223, 243, 268, 296, 422, 443, 553, 694, 698, 943, 960], [62, 68, 90, 99, 119, 135, 162, 168, 189, 198, 322, 422, 443, 553, 694, 698, 958, 960],
	[62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960], [62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960],
	[62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960], [62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960],
	[62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960], [62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960],
	[62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960], [62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960],
	[62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960], [62, 68, 90, 99, 119, 135, 157, 168, 189, 198, 322, 402, 472, 553, 694, 698, 958, 960],
]
# Open sky in the same way, for each band of 2 px from y 92 down to the sea: the palms, the sail, the hut, the lamp post and
# the far towers pass in front of the moon and of her cloud.
const SKY_ROWS := [
	[0, 73, 78, 81, 84, 128, 246, 270, 272, 276, 287, 607, 623, 626, 634, 638, 640, 643, 648, 659, 742, 769, 781, 795, 821, 825, 828, 960],
	[0, 73, 77, 81, 83, 127, 161, 164, 246, 276, 287, 606, 629, 643, 647, 658, 743, 769, 782, 796, 828, 960],
	[3, 73, 76, 126, 155, 158, 161, 164, 168, 172, 248, 276, 279, 282, 287, 606, 622, 625, 628, 643, 646, 658, 743, 774, 782, 805, 807, 812, 824, 960],
	[10, 73, 75, 127, 156, 159, 161, 164, 167, 172, 249, 283, 287, 608, 622, 625, 628, 643, 645, 657, 743, 774, 782, 805, 810, 813, 826, 960],
	[10, 124, 156, 171, 182, 189, 250, 283, 287, 608, 616, 619, 622, 655, 712, 715, 745, 779, 782, 806, 821, 960],
	[9, 125, 149, 152, 156, 171, 182, 191, 221, 225, 250, 284, 287, 607, 617, 655, 710, 715, 717, 720, 746, 779, 782, 812, 822, 825, 827, 960],
	[8, 124, 150, 153, 155, 170, 182, 189, 221, 225, 251, 284, 286, 607, 616, 653, 681, 685, 687, 691, 711, 719, 747, 780, 782, 812, 822, 960],
	[8, 123, 151, 170, 181, 189, 220, 225, 252, 607, 611, 653, 682, 691, 712, 719, 748, 810, 824, 960],
	[9, 123, 145, 148, 151, 169, 181, 194, 220, 231, 253, 607, 611, 652, 677, 690, 713, 719, 746, 810, 821, 960],
	[9, 122, 145, 149, 151, 169, 181, 193, 221, 230, 234, 237, 253, 607, 610, 652, 677, 690, 713, 719, 721, 724, 748, 811, 824, 960],
	[0, 5, 10, 121, 139, 142, 146, 169, 180, 193, 195, 198, 221, 230, 233, 237, 253, 652, 677, 690, 711, 724, 748, 812, 822, 960],
	[0, 121, 139, 143, 146, 168, 180, 197, 222, 236, 254, 651, 670, 673, 677, 690, 700, 703, 711, 723, 727, 730, 749, 812, 822, 960],
	[0, 124, 139, 143, 146, 168, 179, 197, 223, 237, 254, 651, 670, 673, 676, 689, 700, 706, 710, 723, 726, 729, 750, 812, 822, 960],
	[0, 124, 134, 137, 140, 167, 179, 196, 223, 236, 239, 242, 255, 650, 671, 689, 700, 706, 710, 730, 750, 812, 822, 960],
	[0, 123, 134, 137, 140, 166, 178, 196, 199, 202, 222, 243, 255, 650, 664, 667, 671, 689, 699, 706, 709, 730, 750, 812, 827, 960],
	[0, 123, 134, 166, 179, 195, 198, 201, 222, 242, 254, 652, 664, 668, 671, 689, 699, 730, 733, 736, 750, 812, 827, 960],
	[0, 123, 134, 166, 178, 201, 223, 242, 245, 248, 253, 652, 664, 688, 699, 730, 733, 736, 750, 812, 827, 960],
	[0, 124, 129, 132, 134, 165, 177, 200, 222, 249, 253, 652, 664, 688, 698, 730, 732, 735, 749, 812, 827, 960],
	[0, 124, 129, 163, 178, 200, 202, 205, 220, 248, 253, 652, 664, 687, 700, 735, 747, 812, 827, 955],
	[0, 125, 129, 163, 177, 200, 202, 205, 220, 249, 252, 654, 664, 687, 700, 735, 738, 741, 747, 812, 827, 955],
	[0, 126, 129, 162, 177, 205, 220, 249, 252, 655, 659, 687, 700, 736, 738, 741, 747, 812, 827, 955],
	[0, 127, 129, 162, 176, 208, 219, 655, 659, 686, 699, 740, 746, 812, 827, 955],
	[0, 161, 176, 207, 217, 395, 398, 656, 659, 686, 699, 742, 746, 812, 827, 955],
	[0, 161, 175, 206, 217, 397, 401, 657, 659, 686, 699, 742, 746, 812, 827, 945],
	[16, 160, 175, 211, 216, 398, 404, 686, 699, 742, 744, 812, 827, 931],
	[31, 160, 175, 211, 215, 399, 407, 686, 699, 812, 827, 931],
	[31, 159, 174, 211, 214, 400, 410, 685, 699, 812, 827, 857, 859, 931],
	[31, 159, 174, 211, 213, 400, 412, 685, 699, 812, 827, 855, 864, 910, 921, 931],
	[31, 158, 173, 400, 413, 685, 698, 812, 827, 850, 870, 905, 925, 931],
	[20, 158, 173, 400, 415, 685, 698, 812, 827, 850, 870, 904],
	[9, 157, 172, 402, 417, 684, 698, 802, 808, 812, 827, 850, 870, 878, 883, 904],
	[9, 157, 172, 402, 418, 684, 698, 797, 827, 850, 870, 876, 885, 893, 895, 904],
	[8, 156, 171, 402, 420, 684, 698, 797, 828, 850, 886, 891],
	[8, 156, 171, 402, 422, 684, 698, 797, 828, 832, 834, 839, 846, 850],
	[8, 155, 170, 401, 423, 684, 697, 773, 779, 797, 828, 832],
	[8, 155, 170, 401, 425, 683, 697, 758, 762, 773, 780, 786, 794, 797, 828, 832],
	[7, 154, 170, 401, 426, 683, 697, 753, 765, 770],
	[7, 154, 169, 401, 428, 683, 697, 735, 745, 753, 766, 770],
	[7, 153, 169, 400, 429, 677, 679, 683, 697, 735, 746, 753],
	[6, 153, 168, 400, 431, 670, 697, 720, 726, 732],
	[6, 152, 168, 400, 432, 670, 697, 702, 704, 716],
	[6, 152, 167, 399, 433, 639, 645, 656, 713, 716],
	[6, 151, 167, 398, 434, 617, 627, 634, 696, 699],
	[5, 151, 166, 327, 329, 372, 377, 397, 436, 602, 607, 613],
	[5, 150, 166, 317, 320, 368, 379, 396, 437, 590],
	[5, 150, 165, 312, 314, 368, 381, 395, 438, 565],
	[26, 149, 165, 306, 308, 368, 381, 393, 439, 552],
	[27, 149, 165, 301, 304, 368, 381, 390, 440, 544],
	[28, 148, 164, 367, 383, 390, 440, 530, 532, 535, 537, 540],
]
const SUN_LEFT := "fda466fdb85cfebb59fdb75efb946bfc936cfc946cfc966bfd9869fdb55ffeb65dfda763feb85ffeb95dfda365fd9769feb461fdad62fc936cfc966bfc946bfd9075fd8b7ffc8688f08097706bb3636db35a6bb64a6cb8516faf4b6da63e75ab2672b42a77b57191971971a11b7dac2586ae3d91a94599a94b9dac"
const SUN_RIGHT := "fd9b6ffd9f6efeb460fda269fc8f77fc8f77fda56afdaf5ffeb35dfeb45dfeb45dfda668fd966afda665fd9b68fda569fda369fd8c73fd9574fd9176fd8f7afc8c83e88aa1cc7ba1de899d5260b65260b75060b96a73ba3e6dbb5375b3346fb33675b33a80b55694a71d73ac2f80b04791b54b96b282adb0f3e4a7"
# (the two strings: the colours of the painting left and right of its sun, for each band of 2 px from y 142)
# open sky without palm leaves or the lamp, for the stars; lower parts of the far towers, for their windows
const SKY := [[300.0, 590.0, 6.0, 118.0], [0.0, 58.0, 4.0, 84.0], [898.0, 960.0, 2.0, 62.0], [455.0, 585.0, 118.0, 140.0]]
const TOWERS := [[562.0, 668.0, 180.0, 187.0], [700.0, 806.0, 173.0, 187.0], [834.0, 856.0, 168.0, 186.0], [856.0, 955.0, 164.0, 175.0]]

func info() -> Dictionary:
	return {"kind": "weather", "title": "Full moon", "city": "fortaleza", "seconds": 20}

func start() -> void:
	s.wave = -1000          # the tick a large wave was born at the horizon
	s.wave_power = 1.0
	s.wave_dir = 1.0        # the side the road bends to
	s.wave_next = 120
	s.foam = -1000          # the wave whose foam is on the sand: it finishes, also when the next wave is already coming
	s.foam_power = 1.0
	s.cloud = -2000
	s.cloud_y = 0.0
	s.cloud_len = 120.0
	s.cloud_dir = 1.0
	s.cloud_next = 300
	s.fish = -2000
	s.fish_x = 500.0        # where it jumps, in the painting
	s.fish_d = 0.5          # depth, 0 at the horizon, 1 at the sand
	s.fish_dir = 1.0
	s.fish_next = 400
	s.breath_next = 30

func tick(_inputs: Array) -> void:
	if s.t >= s.wave_next:
		s.wave = s.t
		s.wave_power = rand_float(0.7, 1.0)
		s.wave_dir = -1.0 if rand_int(0, 1) == 0 else 1.0
		s.wave_next = s.t + rand_int(300, 480)
	if s.foam != s.wave and s.t >= s.wave + RUN - 10:
		s.foam = s.wave
		s.foam_power = s.wave_power
	if s.t == s.wave + RUN - 8:
		play("wave")
	if s.t >= s.cloud_next:
		s.cloud = s.t
		s.cloud_y = rand_float(-12.0, 6.0)
		s.cloud_len = rand_float(100.0, 150.0)
		s.cloud_dir = -1.0 if rand_int(0, 2) == 0 else 1.0
		s.cloud_next = s.t + rand_int(660, 1020)
	if s.t >= s.fish_next:
		s.fish = s.t
		s.fish_x = rand_float(465.0, 600.0)
		s.fish_d = rand_float(0.3, 0.72)
		s.fish_dir = -1.0 if rand_int(0, 1) == 0 else 1.0
		s.fish_next = s.t + rand_int(540, 900)
	if s.t == s.fish + AIR and not light:
		play("plop")
	if s.t >= s.breath_next:
		play("breath")
		s.breath_next = s.t + rand_int(230, 320)

# ---------------------------------------------------------------- helpers

## The panels of the street on the screen now: 0 the painting, 1 its turned copy, 2 the painting again, and so on.
func _panels() -> Array:
	return range(int(floorf(view_x / 960.0)), int(floorf((view_x + 959.0) / 960.0)) + 1)

## Painting x to screen x, on panel k.
func _sx(p: float, k: int) -> float:
	return k * 960.0 + (p if k % 2 == 0 else 960.0 - p) - view_x

## The painting x that is under a screen x.
func _px(x: float) -> float:
	var p := fposmod(x + view_x, 1920.0)
	return p if p <= 960.0 else 1920.0 - p

## The open spans of every band of a table, on the screen now: from, to, from, to, left to right, joined where two panels meet.
func _spans(table: Array) -> Array:
	var out := []
	for row: Array in table:
		var line := PackedFloat32Array()
		for k: int in _panels():
			var n := row.size()
			for i in range(0, n, 2):
				var j := i if k % 2 == 0 else n - 2 - i
				var a := _sx(float(row[j]), k)
				var b := _sx(float(row[j + 1]), k)
				var lo := maxf(minf(a, b), 0.0)
				var hi := minf(maxf(a, b), Kit.W)
				if hi <= lo:
					continue
				if not line.is_empty() and lo - line[-1] < 0.5:
					line[-1] = hi
				else:
					line.append(lo)
					line.append(hi)
		out.append(line)
	return out

func _pt(p: Vector2, k: int) -> Vector2:
	return Vector2(_sx(p.x, k), p.y)

## A thin band of light on the water from screen x a to b at height y, only where the water is open (sea: _spans(ROWS)).
## shape true: thin at both ends, a glint; false: a flat band.
func _band(c: CanvasItem, sea: Array, y: float, a: float, b: float, h: float, col: Color, shape := false) -> void:
	var r := int(floorf((y - 186.0) * 0.5))
	if r < 0 or r >= sea.size():
		return
	var row: PackedFloat32Array = sea[r]
	for i in range(0, row.size(), 2):
		var x0 := maxf(a, row[i])
		var x1 := minf(b, row[i + 1])
		if x1 - x0 < 0.6:
			continue
		if shape and h >= 1.8:
			var mid := (x0 + x1) * 0.5
			c.draw_colored_polygon(PackedVector2Array([Vector2(x0, y), Vector2(mid, y - h * 0.5), Vector2(x1, y), Vector2(mid, y + h * 0.5)]), col)
		else:
			c.draw_rect(Rect2(x0, y - h * 0.5, x1 - x0, h), col)

## The same for things that belong to the street: a and b are x of the painting, on panel k.
func _band_on(c: CanvasItem, sea: Array, k: int, y: float, a: float, b: float, h: float, col: Color, shape := false) -> void:
	var p := _sx(maxf(a, 0.0), k)
	var q := _sx(minf(b, 960.0), k)
	_band(c, sea, y, minf(p, q), maxf(p, q), h, col, shape)

## An ellipse in the sky, line by line, only where the sky is open (sky: _spans(SKY_ROWS)): what stands on the street stays in front.
func _far(c: CanvasItem, sky: Array, at: Vector2, rx: float, ry: float, col: Color, step := 1.0) -> void:
	var y := maxf(floorf(at.y - ry), 92.0)
	while y < minf(at.y + ry, SEA_TOP):
		var v := (y + step * 0.5 - at.y) / ry
		if absf(v) < 1.0:
			var half := rx * sqrt(1.0 - v * v)
			var row: PackedFloat32Array = sky[mini(int((y - 92.0) * 0.5), sky.size() - 1)]
			for i in range(0, row.size(), 2):
				var x0 := maxf(at.x - half, row[i])
				var x1 := minf(at.x + half, row[i + 1])
				if x1 > x0:
					c.draw_rect(Rect2(x0, y, x1 - x0, step), col)
		y += step

## A disc that the sea line cuts: nothing of it goes below SEA_TOP.
func _disc_cut(c: CanvasItem, at: Vector2, r: float, col: Color, n := 28) -> void:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		pts.append(Vector2(at.x + cos(a) * r, minf(at.y + sin(a) * r, SEA_TOP)))
	c.draw_colored_polygon(pts, col)

func _ellipse(c: CanvasItem, at: Vector2, r: float, flat: float, col: Color) -> void:
	c.draw_set_transform(at, 0.0, Vector2(1.0, flat))
	c.draw_circle(Vector2.ZERO, r, col)
	c.draw_set_transform(Vector2.ZERO)

## A flat ring on the water, as a line of points.
func _ring(c: CanvasItem, at: Vector2, r: float, flat: float, col: Color, width: float) -> void:
	var pts := PackedVector2Array()
	for i in 25:
		var a := TAU * i / 24.0
		pts.append(at + Vector2(cos(a) * r, sin(a) * r * flat))
	c.draw_polyline(pts, col, width)

## How deep (0 far to 1 near) the crest of the large wave is, and how far the road has closed behind it.
func _crest() -> float:
	var age := float(s.t - s.wave)
	return pow(clampf(age / RUN, 0.0, 1.0), 1.5)

func _healed() -> float:
	var age := float(s.t - s.wave)
	return pow(clampf((age - 55.0) / (HEAL - 55.0), 0.0, 1.0), 1.5)

func _cloud_x() -> float:
	var u := float(s.t - s.cloud) / CLOUD_T
	var dir: float = s.cloud_dir
	return MOON.x + dir * lerpf(-190.0, 190.0, u)

func _cloud_fade() -> float:
	var age := float(s.t - s.cloud)
	if age < 0.0 or age > CLOUD_T:
		return 0.0
	return Kit.ease_io(minf(minf(age / 70.0, (CLOUD_T - age) / 70.0), 1.0))

## The strength of the moonlight, 1 clear, lower while the cloud is in front of the moon.
func _moonlight() -> float:
	var fade := _cloud_fade()
	if fade <= 0.0:
		return 1.0
	var long: float = s.cloud_len
	var cover := clampf(1.0 - absf(_cloud_x() - MOON.x) / (long * 0.5 + MOON_R * 0.6), 0.0, 1.0)
	return 1.0 - 0.62 * Kit.ease_io(cover) * fade

# ---------------------------------------------------------------- the night

## The painted sun and its glitter on the sea belong to another hour: the colours beside them are drawn over them.
func _no_sun(c: CanvasItem) -> void:
	for k: int in _panels():
		var mid := _sx(SUN.x, k)
		if mid < -40.0 or mid > Kit.W + 40.0:
			continue
		var turned := k % 2 == 1
		for i in SUN_LEFT.length() / 6:
			var y := 142.0 + 2.0 * i
			var a := Color(SUN_LEFT.substr(i * 6, 6))
			var b := Color(SUN_RIGHT.substr(i * 6, 6))
			if turned:
				var keep := a
				a = b
				b = keep
			var half := 27.0 if y < SEA_TOP else 24.0
			var x := [mid - half - 9.0, mid - half, mid + half, mid + half + 9.0]
			var tone := [Color(a, 0.0), a, b, Color(b, 0.0)]
			for j in 3:
				c.draw_polygon(PackedVector2Array([Vector2(x[j], y), Vector2(x[j + 1], y), Vector2(x[j + 1], y + 2.0), Vector2(x[j], y + 2.0)]),
					PackedColorArray([tone[j], tone[j + 1], tone[j + 1], tone[j]]))

func _veil(c: CanvasItem) -> void:
	var stops := [[0.0, Color(0.02, 0.06, 0.34, 0.86)], [120.0, Color(0.02, 0.09, 0.42, 0.8)], [SEA_TOP, Color(0.05, 0.13, 0.48, 0.7)],
		[SEA_TOP + 1.0, Color(0.0, 0.06, 0.32, 0.62)], [266.0, Color(0.02, 0.06, 0.32, 0.6)], [390.0, Color(0.03, 0.06, 0.32, 0.56)],
		[Kit.H, Color(0.02, 0.04, 0.22, 0.66)]]
	for i in stops.size() - 1:
		var y0: float = stops[i][0]
		var y1: float = stops[i + 1][0]
		var c0: Color = stops[i][1]
		var c1: Color = stops[i + 1][1]
		c.draw_polygon(PackedVector2Array([Vector2(0, y0), Vector2(Kit.W, y0), Vector2(Kit.W, y1), Vector2(0, y1)]), PackedColorArray([c0, c0, c1, c1]))

func _stars(c: CanvasItem, glow: float) -> void:
	var clock: float = s.t
	for i in 34:
		var box: Array = SKY[i % SKY.size()]
		var p := Vector2(lerpf(box[0], box[1], Kit.noise(i * 3 + 1)), lerpf(box[2], box[3], Kit.noise(i * 3 + 2)))
		var x := -99.0
		for k: int in _panels():
			if k % 2 == i % 2:
				x = _sx(p.x, k)
		if x < -4.0 or x > Kit.W + 4.0:
			continue
		var near := clampf(Vector2(x, p.y).distance_to(MOON) / 180.0, 0.0, 1.0)     # the moon outshines the stars close to it
		var tw := 0.6 + 0.4 * sin(clock * (0.02 + 0.03 * Kit.noise(i + 90)) + i * 2.3)
		var a := tw * near * (0.35 + 0.65 * Kit.noise(i + 40)) * (1.15 - 0.15 * glow)
		var big := Kit.noise(i + 60) > 0.86
		var size := 2.2 if big else 1.4
		c.draw_rect(Rect2(x - 0.7, p.y - 0.7, size, size), Color(0.92, 0.94, 1.0, a))
		if big:
			c.draw_line(Vector2(x - 3.0, p.y + 0.4), Vector2(x + 3.8, p.y + 0.4), Color(0.85, 0.9, 1.0, a * 0.4), 1.0)
			c.draw_line(Vector2(x + 0.4, p.y - 3.0), Vector2(x + 0.4, p.y + 3.8), Color(0.85, 0.9, 1.0, a * 0.4), 1.0)

## Lit windows in the far towers; one now and then goes out or comes on, slowly.
func _windows(c: CanvasItem) -> void:
	var clock: float = s.t
	for i in 46:
		var box: Array = TOWERS[i % TOWERS.size()]
		var p := Vector2(lerpf(box[0], box[1], Kit.noise(i * 5 + 300)), lerpf(box[2], box[3], Kit.noise(i * 5 + 301)))
		var on := Kit.noise(i * 7 + int(clock / 420.0 + Kit.noise(i + 330) * 9.0)) > 0.18
		if not on:
			continue
		var col := Color(1.0, 0.78 + 0.15 * Kit.noise(i + 340), 0.45, 0.45 + 0.4 * Kit.noise(i + 350))
		for k: int in _panels():
			var x := _sx(p.x, k)
			if x > -2.0 and x < Kit.W + 2.0:
				c.draw_rect(Rect2(floorf(x), floorf(p.y), 1.0 + float(i % 3 == 0), 1.0), col)

## The one moon of the picture, in her place on the screen, behind everything that stands on the street.
func _moon(c: CanvasItem, sky: Array, sea: Array, glow: float) -> void:
	var rings := 4 if light else 9
	for k in rings:
		_disc_cut(c, MOON, MOON_R * (1.2 + 2.3 * k / (rings - 1.0)), Color(1.0, 0.9, 0.62, (0.075 - 0.006 * k) * glow * (0.55 if light else 0.5)), 22 if light else 32)
	_far(c, sky, MOON, MOON_R + 2.0, MOON_R + 2.0, Color(0.86, 0.6, 0.3))
	_far(c, sky, MOON, MOON_R, MOON_R, Color(1.0, 0.95, 0.74))                              # the lit rim, above and to the left
	_far(c, sky, MOON + Vector2(1.2, 1.2), MOON_R - 1.5, MOON_R - 1.5, Color(1.0, 0.86, 0.47))
	_far(c, sky, MOON + Vector2(-2.5, -2.5), MOON_R * 0.84, MOON_R * 0.84, Color(1.0, 0.92, 0.62), 2.0 if light else 1.0)
	var dim := Color(0.92, 0.72, 0.4, 0.3)
	if light:
		_far(c, sky, MOON + Vector2(-9.0, -8.0), 7.0, 4.3, dim)
		_far(c, sky, MOON + Vector2(10.0, 2.0), 7.5, 4.1, dim)
	else:                    # the seas of the moon, soft and darker, and one bright young crater
		for blob: Array in [[-10.0, -8.0, 7.0, 0.62], [-4.0, -14.0, 4.5, 0.7], [7.0, -9.0, 5.0, 0.9], [11.0, 2.0, 7.5, 0.55], [3.0, 3.0, 4.0, 0.8],
				[-12.0, 5.0, 3.5, 1.0], [-2.0, 10.0, 5.5, 0.45]]:
			_far(c, sky, MOON + Vector2(blob[0], blob[1]), blob[2], blob[2] * blob[3], dim)
		_far(c, sky, MOON + Vector2(-7.0, 15.0), 1.8, 1.8, Color(1.0, 0.98, 0.86, 0.75))
	# far away, under her, the water shines
	for j in 3:
		_band(c, sea, SEA_TOP + 0.5 + j, MOON.x - 36.0 + 8.0 * j, MOON.x + 36.0 - 8.0 * j, 1.0, Color(LIGHT, (0.75 - 0.15 * j) * glow))

## A thin cloud that slides across the moon; its edge lights up near the moon.
func _cloud(c: CanvasItem, sky: Array) -> void:
	var fade := _cloud_fade()
	if fade <= 0.0:
		return
	var mid := _cloud_x()
	var step := 2.0 if light else 1.0
	var long: float = s.cloud_len
	var y: float = MOON.y + s.cloud_y
	var n := 6 if light else 15
	var seed_n: int = s.cloud
	var drift: float = (s.t - s.cloud) * 0.02
	var parts := []
	for j in n:
		var u := float(j) / (n - 1) - 0.5
		var top := j % 2 == 1                              # small puffs ride on the long low body
		var r := long * (0.09 if top else 0.15) * (0.6 + 0.6 * Kit.noise(seed_n + j)) * (1.0 - absf(u) * 1.2)
		var p := Vector2(mid + u * long + sin(drift + j) * 2.0, y + (Kit.noise(seed_n + j + 20) - 0.5) * 4.0 - (r * 0.55 if top else 0.0))
		parts.append([p, r, 0.42 if top else 0.3])
	for q: Array in parts:                 # the lit edge first, the body over it
		var p: Vector2 = q[0]
		var r: float = q[1]
		var lit := clampf(1.0 - p.distance_to(MOON) / (MOON_R * 2.6), 0.0, 1.0)
		_far(c, sky, p + Vector2(0, -1.0), r + 1.8, (r + 1.8) * (q[2] + 0.03), Color(1.0, 0.94, 0.72, (0.1 + 0.85 * lit) * fade), step)
	for q: Array in parts:
		var p: Vector2 = q[0]
		var r: float = q[1]
		_far(c, sky, p, r, r * q[2], Color(0.24, 0.26, 0.48, 0.72 * fade), step)
	for q: Array in parts:                 # a darker belly, the light is above
		var p: Vector2 = q[0]
		var r: float = q[1]
		_far(c, sky, p + Vector2(0, r * q[2] * 0.4), r * 0.75, r * q[2] * 0.45, Color(0.14, 0.15, 0.32, 0.45 * fade), step)

# ---------------------------------------------------------------- the road of light

## How much the road is broken at depth d: 0 whole, 1 in pieces (between the healed front and the crest).
func _broken(d: float, dw: float, dh: float) -> float:
	return clampf((dw - d) / 0.07, 0.0, 1.0) * clampf((d - dh) / 0.07, 0.0, 1.0)

func _road(c: CanvasItem, sea: Array, glow: float) -> void:
	var age := float(s.t - s.wave)
	var waving := age >= 0.0 and age < HEAL
	var dw := _crest()
	var dh := _healed()
	var pw: float = s.wave_power
	var turn: float = s.wave_dir
	var clock: float = s.t
	# the soft column under the strokes
	var step := 4.0 if light else 2.0
	var y := SEA_TOP + 1.0
	while y < SHORE:
		var d := (y - SEA_TOP) / (SHORE - SEA_TOP)
		var w := 13.0 + 84.0 * d
		var dx := 0.0
		var a := (0.09 + 0.05 * (1.0 - d)) * glow
		if waving:
			var g := exp(-pow((d - dw) * 11.0, 2.0))
			dx = turn * 9.0 * pw * g * (0.6 + d)
			a *= 1.0 - 0.85 * _broken(d, dw, dh)
		_band(c, sea, y, MOON.x - w * 0.85 + dx, MOON.x + w * 0.85 + dx, step, Color(1.0, 0.86, 0.55, a))
		_band(c, sea, y, MOON.x - w * 0.32 + dx, MOON.x + w * 0.32 + dx, step, Color(1.0, 0.92, 0.66, a * 1.1))
		y += step
	# the strokes: each lives in its own band of depth, swells and shrinks, then comes back somewhere else
	var n := 16 if light else 72
	for i in n:
		var speed := 0.007 + 0.024 * Kit.noise(i + 700)
		var life := clock * speed + Kit.noise(i + 800) * 7.0
		var k := floori(life)
		var f := life - k
		var id := i * 53 + k * 11
		var d := pow((i + Kit.noise(id)) / n, 1.25)
		var sy := SEA_TOP + 1.5 + (SHORE - SEA_TOP - 3.0) * d
		var w := 13.0 + 84.0 * d
		var off := Kit.noise(id + 1) + Kit.noise(id + 2) - 1.0
		var x := MOON.x + off * w + (f - 0.5) * (2.0 + 5.0 * d)
		var long := (3.0 + 17.0 * d) * (0.55 + Kit.noise(id + 3)) * (1.0 - 0.45 * absf(off)) * (1.6 if light else 1.0)
		var a := pow(Kit.swell(f), 0.8) * (1.0 - 0.55 * off * off) * glow
		var h := 1.0 + 2.0 * d
		if waving:
			var g := exp(-pow((d - dw) * 11.0, 2.0))
			x += turn * 9.0 * pw * g * (0.6 + d)
			sy -= 2.5 * pw * g * d
			var b := _broken(d, dw, dh)
			x += b * (Kit.noise(id + 4) - 0.5) * 70.0 * (0.4 + d) * pw
			long *= 1.0 - 0.6 * b
			a *= 1.0 - (0.85 if Kit.noise(id + 5) < 0.6 else 0.3) * b
			a = minf(a + 0.4 * g * pw * glow, 1.0)
		if a < 0.04:
			continue
		_band(c, sea, sy, x - long * 0.5, x + long * 0.5, h, Color(LIGHT, a), true)
		if not light and d > 0.45 and a > 0.5:       # a near stroke has a small bright core
			_band(c, sea, sy, x - long * 0.2, x + long * 0.2, 1.0, Color(1.0, 1.0, 0.95, a * 0.8))

## Faint moonlit ripples over the whole sea, so the water outside the road is alive too.
func _ripples(c: CanvasItem, sea: Array, k: int, glow: float) -> void:
	var clock: float = s.t
	for i in 26:
		var life := clock * (0.008 + 0.006 * Kit.noise(i + 1200)) + Kit.noise(i + 1210) * 5.0
		var n := floori(life)
		var id := i * 41 + n * 17
		var d := Kit.noise(id + 1)
		var y := SEA_TOP + 2.0 + (SHORE - SEA_TOP - 6.0) * d
		var x := Kit.noise(id) * 960.0
		var long := 4.0 + 12.0 * d
		_band_on(c, sea, k, y, x - long, x + long, 1.0, Color(0.78, 0.86, 1.0, 0.3 * Kit.swell(life - n) * glow))

## The crest of the large wave: dark face, thin pale line.
func _wave(c: CanvasItem, sea: Array, k: int) -> void:
	var age := float(s.t - s.wave)
	if age < 4.0 or age > RUN + 4:
		return
	var dw := _crest()
	var pw: float = s.wave_power * (1.0 - Kit.span(age, RUN - 14, RUN + 4))   # it sinks into the foam
	var yw := SEA_TOP + (SHORE - SEA_TOP) * dw
	var thick := 1.0 + 4.5 * dw
	var chunk := 120.0 if light else 40.0
	var born: float = s.wave
	var x := 0.0
	var j := 0
	while x < 960.0:
		var y := yw + 1.6 * dw * sin(x * 0.021 + born * 0.37) + (Kit.noise(j + s.wave) - 0.5) * 1.5 * dw
		var crest := 0.25 + 0.75 * Kit.noise(j * 3 + s.wave + 7)
		_band_on(c, sea, k, y + thick * 0.5 + 0.8, x, x + chunk, thick, Color(0.01, 0.03, 0.16, 0.55 * pw))
		_band_on(c, sea, k, y - 1.0, x + chunk * 0.1, x + chunk * 0.9, 1.0 + 1.2 * dw, Color(0.72, 0.84, 1.0, (0.25 + 0.4 * dw) * pw * crest), true)
		x += chunk
		j += 1

## The same crest where it crosses the road: bright, and a little arched.
func _wave_light(c: CanvasItem, sea: Array, glow: float) -> void:
	var age := float(s.t - s.wave)
	if age < 4.0 or age > RUN + 4:
		return
	var dw := _crest()
	var pw: float = s.wave_power * (1.0 - Kit.span(age, RUN - 14, RUN + 4))
	var yw := SEA_TOP + (SHORE - SEA_TOP) * dw
	var w := 13.0 + 84.0 * dw
	var born: float = s.wave
	var y0 := yw + 1.6 * dw * sin(_px(MOON.x) * 0.021 + born * 0.37)
	var turn: float = s.wave_dir
	var dx := turn * 9.0 * pw * (0.6 + dw)
	for q in 5:                            # the lit crest arches a little where it lifts the road
		var u := q / 5.0 - 0.5
		var lift := (0.25 - u * u - 0.04) * 6.0 * dw * pw
		var a := MOON.x + dx + w * 2.2 * u
		_band(c, sea, y0 - 1.0 - lift, a - 1.0, a + w * 0.44 + 1.0, 2.0 + 2.2 * dw * (1.0 - absf(u)), Color(LIGHT, 0.9 * pw * glow * (1.0 - 0.6 * absf(u))), true)
	_band(c, sea, y0 - 1.0 - 1.2 * dw * pw, MOON.x - w * 0.4 + dx, MOON.x + w * 0.4 + dx, 1.0, Color(1.0, 1.0, 0.95, pw * glow))

## The foam on the sand after the wave breaks: it runs up, shines in front of the moon, thins to lace and draws back.
func _foam(c: CanvasItem, sea: Array, k: int, glow: float) -> void:
	var age := float(s.t - s.foam) - RUN + 10.0
	if age < 0.0 or age > 190.0:
		return
	var pw: float = s.foam_power
	var up := Kit.ease_out(Kit.span(age, 0, 34))
	var back := Kit.ease_io(Kit.span(age, 70, 190))
	var fade := 1.0 - Kit.ease_in(Kit.span(age, 40, 190))
	var seed_n: int = s.foam
	var w := 13.0 + 84.0
	var wash := SHORE - 2.0 + 5.0 * up - 3.0 * back
	var pitch := 60.0 if light else 18.0
	var x0 := 0.0
	var i := 0
	while x0 < 960.0:                      # the edge of the water: scallops that overlap
		var lit := exp(-pow((_sx(x0, k) - MOON.x) / (w * 1.3), 2.0)) * glow
		var long := pitch * (1.3 + 0.9 * Kit.noise(seed_n + i * 3 + 500))
		var yy := wash + (Kit.noise(seed_n + i * 3 + 501) - 0.5) * 3.0
		_band_on(c, sea, k, minf(yy, 261.0), x0, x0 + long, 2.5 + 3.0 * up * (1.0 - back), Color(Color(0.75, 0.85, 1.0).lerp(LIGHT, lit), (0.4 + 0.55 * lit) * fade * pw), true)
		x0 += pitch
		i += 1
	for j in (12 if light else 54):
		var x := Kit.noise(seed_n + j * 7) * 960.0
		var y := SHORE - 3.0 + (6.0 * Kit.noise(seed_n + j * 7 + 1)) * up - 3.5 * back
		var long := (8.0 + 26.0 * Kit.noise(seed_n + j * 7 + 2)) * (1.0 - 0.4 * back)
		var lit := exp(-pow((_sx(x, k) - MOON.x) / (w * 1.3), 2.0)) * glow
		var col := Color(0.78, 0.87, 1.0).lerp(LIGHT, lit)
		var a := fade * pw * (0.4 + 0.4 * Kit.noise(seed_n + j * 7 + 3)) * (0.55 + 0.45 * lit) + 0.3 * lit * fade
		var h := 3.4 - 2.0 * back
		_band_on(c, sea, k, minf(y, 261.0), x - long * 0.5, x + long * 0.5, h, Color(col, minf(a, 1.0)), true)

## Once in a while a fish jumps: a dark shape with a lit back, a splash, and two rings, gold inside the road, pale outside.
func _fish(c: CanvasItem, m: int, glow: float) -> void:
	var age := float(s.t - s.fish)
	if age < 0.0 or age > AIR + 170.0:
		return
	var d: float = s.fish_d
	var dir: float = s.fish_dir
	var y0 := SEA_TOP + (SHORE - SEA_TOP) * d
	var k := 0.7 + 0.9 * d
	var from := Vector2(s.fish_x, y0)
	var land := from + Vector2(dir * 15.0 * k, 0)
	if _sx(from.x, m) < -40.0 or _sx(from.x, m) > Kit.W + 40.0:
		return
	var inside := exp(-pow((_sx(from.x, m) - MOON.x) / (30.0 + 90.0 * d), 2.0))
	var shine := Color(0.74, 0.84, 1.0).lerp(LIGHT, inside)
	glow *= 0.45 + 0.55 * inside
	var ink := Color(0.06, 0.06, 0.18)
	if age < AIR:
		var u := age / AIR
		var at := from.lerp(land, u) + Vector2(0, -sin(u * PI) * 15.0 * k)
		var ang := (u - 0.5) * 2.4 * dir
		var fwd := Vector2(cos(ang) * dir, sin(ang))
		var nrm := Vector2(-fwd.y, fwd.x) * (-dir)
		var bend := sin(u * PI * 3.0) * 0.25
		var head := at + fwd * 6.0 * k
		var tail := at - fwd * 6.0 * k
		var body := PackedVector2Array([head, at + nrm * 2.4 * k, tail + nrm * 0.6 * k, tail - nrm * 0.6 * k, at - nrm * 2.0 * k])
		var fin := PackedVector2Array([tail, tail - fwd * 3.5 * k + nrm * (3.0 + bend * 4.0) * k, tail - fwd * 3.5 * k - nrm * (3.0 - bend * 4.0) * k])
		var pts := PackedVector2Array()
		for p in body:
			pts.append(_pt(p, m))
		var fpts := PackedVector2Array()
		for p in fin:
			fpts.append(_pt(p, m))
		c.draw_colored_polygon(fpts, ink)
		c.draw_colored_polygon(pts, ink)
		c.draw_line(_pt(head, m), _pt(at + nrm * 2.4 * k, m), Color(shine, 0.9 * glow), 1.0)
		c.draw_line(_pt(at + nrm * 2.4 * k, m), _pt(tail + nrm * 0.6 * k, m), Color(shine, 0.7 * glow), 1.0)
		if u < 0.35:                                 # water thrown up as it leaves
			for j in 4:
				var q := from + Vector2((j - 1.5) * 2.2 * k, -sin(minf(u / 0.35, 1.0) * PI) * (3.0 + 2.0 * float(j % 3)) * k)
				c.draw_rect(Rect2(_pt(q, m), Vector2(1.4, 1.4)), Color(shine, 0.8 * glow))
	var after := age - AIR
	if after >= 0.0:
		if after < 16.0:                             # the splash where it falls back
			for j in 5:
				var a := PI + PI * (j + 0.5) / 5.0
				var q := land + Vector2(cos(a) * after * 0.5 * k, sin(a) * after * 0.6 * k + after * after * 0.02 * k)
				c.draw_rect(Rect2(_pt(q, m), Vector2(1.6, 1.6)), Color(shine, (1.0 - after / 16.0) * glow))
		for ring in 2:
			var ra := after - ring * 22.0
			if ra < 0.0 or ra > 150.0:
				continue
			var r := 2.0 + 20.0 * k * Kit.ease_out(ra / 150.0)
			_ring(c, _pt(land, m), r, 0.26, Color(shine, (1.0 - ra / 150.0) * (0.95 - 0.35 * ring) * glow), 1.5)

# ---------------------------------------------------------------- the street lamp

func _lamp(c: CanvasItem, m: int) -> void:
	var x := _sx(LAMP.x, m)
	if x < -160.0 or x > Kit.W + 160.0:
		return
	var warm := Color(1.0, 0.8, 0.48)
	if not light:            # a faint cone down to a soft pool on the promenade
		var top := Color(warm, 0.07)
		var low := Color(warm, 0.0)
		c.draw_polygon(PackedVector2Array([Vector2(x - 9, LAMP.y + 4), Vector2(x + 9, LAMP.y + 4), Vector2(x + 95, 336), Vector2(x - 95, 336)]),
			PackedColorArray([top, top, low, low]))
	for k in (2 if light else 4):
		_ellipse(c, Vector2(x, 344.0), 140.0 - 28.0 * k, 0.21, Color(1.0, 0.76, 0.42, 0.07 if light else 0.1))
	for k in (1 if light else 6):
		c.draw_circle(Vector2(x, LAMP.y + 1.0), 8.0 + 6.0 * k, Color(warm, 0.12 if light else 0.065 - 0.006 * k))
	c.draw_circle(Vector2(x, LAMP.y + 1.0), 5.5, Color(1.0, 0.95, 0.75, 0.85))
	if light:
		return
	var clock: float = s.t
	for i in 3:                                      # moths on paths that do not repeat
		var n := i + (3 if m % 2 == 1 else 0)
		var f1 := 0.031 + 0.013 * i + 0.007 * Kit.noise(i + 900)
		var f2 := 0.083 + 0.021 * Kit.noise(i + 910)
		var f3 := 0.027 + 0.011 * Kit.noise(i + 920)
		var p := Vector2(x + sin(clock * f1 + n * 2.1) * (14.0 + 9.0 * i) + sin(clock * f2 + n) * 6.0,
			LAMP.y + 8.0 + cos(clock * f3 + n * 1.3) * (9.0 + 5.0 * i) + sin(clock * f2 * 1.7 + n) * 3.0)
		var flap := sin(clock * (0.85 + 0.12 * i) + n)
		var col := Color(1.0, 0.94, 0.8)
		var span := 4.0
		c.draw_colored_polygon(PackedVector2Array([p, p + Vector2(-span, -1.6 * flap - 0.6), p + Vector2(-span * 0.6, 1.0)]), col)
		c.draw_colored_polygon(PackedVector2Array([p, p + Vector2(span, -1.6 * flap - 0.6), p + Vector2(span * 0.6, 1.0)]), col)
		c.draw_rect(Rect2(p.x - 0.6, p.y - 0.6, 1.2, 2.2), Color(0.45, 0.35, 0.3))

# ---------------------------------------------------------------- the two layers

func draw(c: CanvasItem) -> void:
	var glow := _moonlight()
	var sky := _spans(SKY_ROWS)
	var sea := _spans(ROWS)
	_no_sun(c)
	_veil(c)
	if not light:
		_stars(c, glow)
		_windows(c)
	_moon(c, sky, sea, glow)
	_cloud(c, sky)
	if not light:
		for k: int in _panels():
			_ripples(c, sea, k, glow)
	_road(c, sea, glow)
	for k: int in _panels():
		_wave(c, sea, k)
	_wave_light(c, sea, glow)
	for k: int in _panels():
		_foam(c, sea, k, glow)
		if not light:
			_fish(c, k, glow)
		_lamp(c, k)

func draw_front(_c: CanvasItem) -> void:
	pass

# ---------------------------------------------------------------- sounds

## Noise through a filter that opens and closes: the sea breathing. rise is the part of the time it takes to open.
func _sea_sound(seconds: float, volume: float, rise: float, low_open: float, seed_n: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var n := int(seconds * 22050)
	out.resize(n)
	var state := seed_n
	var low := 0.0
	var lower := 0.0
	for i in n:
		var u := float(i) / n
		var open := Kit.ease_io(u / rise) if u < rise else 1.0 - Kit.ease_io((u - rise) / (1.0 - rise))
		state = (state * 1103515245 + 12345) & 0x7fffffff
		low += (float((state >> 8) % 2001) / 1000.0 - 1.0 - low) * (low_open + 0.12 * open)
		lower += (low - lower) * 0.08
		out[i] = (low * 0.8 + lower * 1.6) * open * volume
	return out

func make_sounds() -> Dictionary:
	var crash := Synth.after(_sea_sound(1.2, 0.3, 0.35, 0.01, 4321), _sea_sound(2.6, 0.55, 0.08, 0.06, 977), 0.5)
	return {"breath": _sea_sound(4.2, 0.32, 0.42, 0.015, 2468), "wave": crash,
		"plop": Synth.mix([Synth.tone(520, 170, 0.09, 0.12), Synth.hiss(0.12, 0.08, 0.5)])}
