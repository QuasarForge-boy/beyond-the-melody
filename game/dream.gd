extends RefCounted
## Paint in the same coordinate space as the vellum and the two lyre plates.
## Everything, including the ripples from a pluck, freezes with the story clock.

static var grids: Dictionary = {}

static func page_position(t: float) -> Vector2:
	return Vector2(293 + sin(t * .17) * 80., 486 + cos(t * .25) * 101.)

static func on_page(g, point: Vector2) -> bool:
	var frame: Transform2D = g.back.global_transform * Transform2D(0., -g.back.texture.get_size() * .5)
	var phase: float = g.age * .62 + .24 * g.pulse.max()
	var local := frame * Transform2D(-.42 + .32 * sin(phase * .68), page_position(g.age))
	var half_height := (252. + 53. * cos(.71 * phase)) * .275
	return Rect2(-76, -half_height - 8., 152, half_height * 2. + 16.).has_point(local.affine_inverse() * point)

static func paint(g) -> void:
	if g.back.texture == null:
		return
	var frame: Transform2D = g.back.transform * Transform2D(0.0, -g.back.texture.get_size() * .5)
	var t: float = g.age
	var pulse: float = g.pulse.max()
	var close_up: bool = g.stage == "veil"
	var resolve := 0.0
	if g.song >= 0:
		resolve = clampf((float(g.played) - pulse) / float(g.TUNES[g.song].size()), 0., 1.)
	g.draw_set_transform_matrix(frame)
	if close_up:
		# The black-violet curls relinquish a little ground with each recovered note.
		var release := 76. * resolve + 12. * pulse
		_vine(g, Vector2(-48, 266), Vector2(204 - release, 344), 41., 1., t, pulse)
		_vine(g, Vector2(1715, 278), Vector2(1481 + release, 362), 47., -1., t + 4., pulse)
		_vine(g, Vector2(-68, 757), Vector2(367 - release, 824), 69., 1., t + 2., pulse)
		_vine(g, Vector2(1732, 823), Vector2(1407 + release, 707), 67., -1., t + 1., pulse)
		# Two teardrops, one of them catching a note from below.
		_glint(g, Vector2(1026, 419), 4., .34 + .22 * sin(t * 1.7))
		_glint(g, Vector2(1239, 432), 4.7, .28 + .56 * pulse)
		_leaf(g, frame, Vector2(523 + sin(t * .21) * 76., 294 + cos(t * .27) * 82.), 81., .42, t, 1, .71, pulse)
		_leaf(g, frame, Vector2(1570 + cos(t * .19) * 64., 490 + sin(t * .31) * 115.), 49., -.71, t, 3, .46, pulse)
		_filigree(g, Vector2(1117, 683), Vector2(498, 654), -1., t, pulse, .57)
		_filigree(g, Vector2(1211, 634), Vector2(1543, 451), 1., t + 2., pulse, .63)
	else:
		if g.collect.mode=="rain":
			g.light(g,Vector2(838,550),410.+35.*sin(t*.64),Color(1.,.67,.22,.115+.09*pulse))
		# Two details mentioned in the narration. Their paths never cross Lyra.
		_leaf(g, frame, page_position(t), 121., -.42, t, 0, .93, pulse)
		_leaf(g, frame, Vector2(1336 + cos(t * .19) * 116., 309 + sin(t * .26) * 82.), 107., .29, t, 1, .89, pulse)
		_leaf(g, frame, Vector2(121 + sin(t * .23) * 65., 343 + sin(t * .3) * 154.), 55., -.82, t, 2, .58, pulse)
		_leaf(g, frame, Vector2(1507 + cos(t * .27) * 71., 659 + sin(t * .24) * 139.), 73., -.51, t, 3, .67, pulse)
		if g.quality > 0:
			_leaf(g, frame, Vector2(444 + cos(t * .23) * 88., 167 + sin(t * .38) * 76.), 43., .55, t, 4, .45, pulse)
			_leaf(g, frame, Vector2(1223 + cos(t * .21) * 90., 714 + cos(t * .34) * 131.), 46., .47, t, 5, .46, pulse)
		_filigree(g, Vector2(821, 616), Vector2(338, 519), -1., t, pulse, .61)
		_filigree(g, Vector2(851, 617), Vector2(1370, 421), 1., t + 2., pulse, .68)
		_orbit(g, t, pulse)
	_strings(g, close_up, t, pulse)
	g.draw_set_transform_matrix(Transform2D.IDENTITY)

# A regular grid preserves the folds and never re-triangulates a concave outline.
static func _mesh(g, verts: PackedVector2Array, colors: PackedColorArray, cols: int,
		uvs := PackedVector2Array(), texture := RID()) -> void:
	var key := Vector2i(cols, verts.size())
	if not grids.has(key):
		var indices := PackedInt32Array()
		for start in range(0, verts.size() - cols, cols):
			for i in range(start, start + cols - 1):
				indices.append_array(PackedInt32Array([i, i + 1, i + cols, i + 1, i + cols + 1, i + cols]))
		grids[key] = indices
	RenderingServer.canvas_item_add_triangle_array(g.get_canvas_item(), grids[key], verts, colors,
		uvs, PackedInt32Array(), PackedFloat32Array(), texture)

# A ruled strip. The paper's cross sections pitch independently in the updraft.
static func _row(v: float, phase: float, h: float) -> Transform2D:
	var lean := .20 * sin(v * 4.1 + phase)
	var mid := Vector2(38. * sin(4.63 * v + phase) + 32. * (v - .5),
		h * (v - .5 + .022 * sin(5. * v + phase)))
	var axis := Vector2(.88 + .12 * sin(phase + 2.45 * v), lean)
	return Transform2D(axis, Vector2(0, h / 295.), mid)

static func _leaf(g, frame: Transform2D, pos: Vector2, w: float, tilt: float,
		t: float, id: int, alpha: float, pulse: float) -> void:
	var phase := t * (.62 + .042 * id) + 2.73 * id + .24 * pulse
	var h := 252. + 53. * cos(.71 * phase)
	var local := frame * Transform2D(tilt + .32 * sin(phase * .68), pos).scaled_local(Vector2.ONE * (w / 220.))
	g.draw_set_transform_matrix(local)
	var uvbox := Rect2(180, 97, 491, 634)
	if id == 1:
		uvbox = Rect2(1010, 96, 458, 631)
	elif id > 1:
		uvbox = Rect2(1490, 825, 158, 113)
	var vertices := PackedVector2Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var rim := PackedVector2Array()
	var gilding := PackedColorArray()
	var edges := PackedFloat32Array([0., .084, .19, .32, .51, .68, .81, .916, 1.])
	var count := 18 if w > 72. else 10
	var incoming := .5 + .5 * sin(phase - .7)
	var book_size: Vector2 = g.images.book.get_size()
	for j in count + 1:
		var v := j / float(count)
		var section := _row(v, phase, h)
		var light := .5 + .5 * sin(4.63 * v + phase - .65)
		for k in edges.size():
			var u := edges[k]
			var p := section * Vector2((u - .5) * 220., 0.)
			if k == 0 or k == 8:
				p.x += 2.1 * sin(51.4 * j + 43. * k + id)
				if (j + k + id) % 7 == 4:
					p.x += 4.5 if k == 0 else -4.5
			if j == 0 or j == count:
				p.y += 1.8 * cos(k * 41.22 + j * 1.21)
			vertices.append(p)
			uvs.append((uvbox.position + Vector2(u, v) * uvbox.size) / book_size)
			var dye := Color("745097").lerp(Color("ffe8ff"), .17 + .54 * light + .10 * incoming + .11 * u)
			if k == 8:
				dye = dye.lerp(Color("ffda9d"), .42 + pulse * .48)
				rim.append(p)
				gilding.append(Color(1., .8, .49, alpha * (.26 + .24 * sin(phase + j * .9) + .45 * pulse)))
			elif k == 0 or j == 0 or j == count:
				dye = dye.lerp(Color("ffcf89"), .22 + .17 * sin(1.9 * k + .8 * j + phase))
			colors.append(Color(dye, alpha))
	_mesh(g, vertices, colors, edges.size(), uvs, g.images.book.get_rid())
	g.draw_polyline_colors(rim, gilding, 2.05, true)
	if id < 2:
		var sepia := Color(.24, .085, .25, alpha * .77)
		var name_text: String = g.d.signature
		var font_size := 23
		var width: float = g.pen.get_string_size(name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var ratio := minf(1.1, 164. / maxf(width, 1.))
		for j in (6 if id == 1 else 1):
			var v := .224 + j * .114 if id == 1 else .846
			var line := local * _row(v, phase, h)
			g.draw_set_transform_matrix(line.scaled_local(Vector2.ONE * ratio))
			g.draw_string(g.pen, Vector2(-.5 * width + 4. * sin(2. * j), 0.), name_text,
				HORIZONTAL_ALIGNMENT_LEFT, -1., font_size, sepia)
		if id == 0:
			g.draw_set_transform_matrix(local * _row(.46, phase, h))
			_fish(g, sepia)
	g.draw_set_transform_matrix(frame)
	var point: Vector2 = frame.affine_inverse() * (local * rim[count / 2])
	_glint(g, point, 4.2 + pulse * 4., alpha * (.21 + .18 * sin(phase * 3.) + .6 * pulse))

static func _fish(g, ink: Color) -> void:
	var line := PackedVector2Array([Vector2(-67,-27), Vector2(-30,-7), Vector2(-8,-26),
		Vector2(19,-31), Vector2(40,-26), Vector2(65,-3), Vector2(50,13), Vector2(23,22),
		Vector2(1,20), Vector2(-31,-7), Vector2(-64,17), Vector2(-61,-3), Vector2(-67,-27)])
	g.draw_polyline(line, ink, 3.2, true)
	g.draw_polyline(PackedVector2Array([Vector2(-8,-26), Vector2(4,-44), Vector2(20,-30)]), ink, 2.8, true)
	g.draw_arc(Vector2(52,-3), 23., 2.3, 3.97, 9, ink, 2.8, true)
	g.draw_polyline(PackedVector2Array([Vector2(17,-7),Vector2(1,-3),Vector2(14,5)]), ink, 2.4, true)
	g.draw_arc(Vector2(-8,-8), 6., -.7, 1.2, 7, ink, 1.6, true)
	g.draw_circle(Vector2(46,-9), 4., ink)
	g.draw_arc(Vector2(62,-29), 5., 0., TAU, 10, ink, 2., true)
	g.draw_arc(Vector2(72,-48), 7., 0., TAU, 10, ink, 2., true)

static func _glint(g, pos: Vector2, size: float, strength: float) -> void:
	if strength < .035:
		return
	g.light(g, pos, size * 3.4, Color(1., .55, .12, strength * .35))
	var ray := PackedVector2Array()
	for i in 8:
		var extent := .14 if i % 2 else (1. if i % 4 else .62)
		ray.append(pos + Vector2.from_angle(i * PI / 4. + .12) * size * extent)
	g.draw_colored_polygon(ray, Color(1., .95, .69, strength))

# Join a loose cubic stem to a tightening spiral at a horizontal tangent.
static func _curl(root: Vector2, eye: Vector2, radius: float, side: float, t: float) -> PackedVector2Array:
	var tip := eye + Vector2(10. * sin(t * .47), 14. * cos(t * .42))
	var neck := tip + Vector2(0., -radius)
	var a := root.lerp(neck, .4) + Vector2(0., 75. * sin(t * .29 + side))
	var b := neck - Vector2(side * radius * 2.2, 0.)
	var path := PackedVector2Array()
	for i in 35:
		path.append(root.bezier_interpolate(a, b, neck, i / 35.))
	for i in 37:
		var u := i / 36.
		var theta := u * (6.78 + .37 * sin(t * .55))
		path.append(tip + Vector2(side * sin(theta), -cos(theta)) * radius * (1. - .93 * u))
	return path

static func _vine(g, root: Vector2, eye: Vector2, radius: float, side: float, t: float, pulse: float) -> void:
	var path := _curl(root, eye, radius, side, t)
	var vertices := PackedVector2Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var sheen := PackedVector2Array()
	var glints := PackedColorArray()
	var layers := [Color("883bdf00"), Color("652a7e99"), Color("330e45e6"), Color("632178ae"), Color("ba39ee00")]
	for i in path.size():
		var f := i / float(path.size() - 1)
		var tangent := path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]
		var n := tangent.normalized().orthogonal() * side
		var half_width := (radius * .66 * pow(1. - f, 2.35) + .69) * (1. + .10 * sin(f * 18. + t * .69))
		for k in 5:
			vertices.append(path[i] + n * half_width * (k - 2) * .91)
			colors.append(layers[k])
			# Use the painted violet mist as the grain inside a turning tendril.
			uvs.append(Vector2(.19 + f * .22, .49 + .037 * k + .021 * sin(t * .17 + f * 9.)))
		sheen.append(path[i] + n * half_width * (.66 + .16 * sin(f * 24. + t * .15)))
		glints.append(Color(.83, .45, 1., (.06 + .12 * pulse) * (.62 + .53 * sin(f * 31. + t * .31))))
	_mesh(g, vertices, colors, 5, uvs, g.images.night.get_rid())
	g.draw_polyline_colors(sheen, glints, 1.06, true)
	g.light(g, path[-1], 32., Color(.47, .08, .95, .08 + pulse * .15))

static func _filigree(g, root: Vector2, eye: Vector2, side: float, t: float, pulse: float, strength: float) -> void:
	var arc := _curl(root, eye, 26., side, t)
	var twin := PackedVector2Array()
	var fine := PackedColorArray()
	var halo := PackedColorArray()
	var travel := fposmod(t * .103, 1.)
	for i in arc.size():
		var f := i / float(arc.size() - 1)
		var envelope := sin(PI * f)
		var glimmer := pow(maxf(0., 1. - absf(travel - f) * 8.), 2.)
		var brightness := strength * envelope * (.56 + .21 * sin(f * 17. - t) + .37 * pulse + .33 * glimmer)
		twin.append(arc[i] + Vector2(0., sin(13. * f + .57 * t) * 8. * envelope))
		halo.append(Color(1., .43, .08, brightness * .17))
		fine.append(Color(1., .83, .42, brightness))
	g.draw_polyline_colors(arc, halo, 6., true)
	g.draw_polyline_colors(twin, halo, 1.4, true)
	g.draw_polyline_colors(arc, fine, 1.12, true)
	for i in [20, 23, 26]:
		var p := arc[i]
		var tangent := (arc[i + 1] - p).normalized()
		var n := tangent.orthogonal() * (1. if i % 2 else -1.)
		var leaf := PackedVector2Array([p, p + tangent * 4. + n * 6., p + tangent * 12. + n * 8., p + tangent * 7. + n * 3.])
		g.draw_colored_polygon(leaf, Color(1., .73, .29, strength * (.36 + .45 * pulse)))
	# Interpolate the spark along the line, including at high refresh rates.
	var k := travel * (arc.size() - 1)
	var idx := mini(int(k), arc.size() - 2)
	_glint(g, arc[idx].lerp(arc[idx + 1], k - idx), 7. + 5. * pulse, strength * sin(travel * PI))

static func _orbit(g, t: float, pulse: float) -> void:
	var path := PackedVector2Array()
	var glow := PackedColorArray()
	var thread := PackedColorArray()
	var shine := fposmod(t * .22, 1.)
	for i in 61:
		var f := i / 60.
		var theta := f * PI + .13 * sin(t * .65)
		var p := Vector2((144. + pulse * 5.) * cos(theta), (39. + 5. * cos(t * .42)) * sin(theta))
		p = Vector2(835, 338 + sin(t * .61) * 8.) + p.rotated(-.54)
		path.append(p)
		var bright := sin(PI * f) * (.4 + pulse * .43 + .34 * pow(maxf(0., 1. - absf(shine - f) * 7.), 2.))
		glow.append(Color(1., .42, .06, .29 * bright))
		thread.append(Color(1., .93, .56, bright))
	g.draw_polyline_colors(path, glow, 7., true)
	g.draw_polyline_colors(path, thread, 1.45, true)
	var at := int(shine * 60.)
	_glint(g, path[at].lerp(path[at + 1], 60. * shine - at), 8., sin(shine * PI) * .79)

# Register a flash to each of the painted strings. The long harp is deliberately
# occluded through the middle, where the picture places Lyra in front of it.
static func _strings(g, close_up: bool, t: float, pulse: float) -> void:
	var focus := Vector2(1161, 630) if close_up else Vector2(835, 565)
	g.light(g, focus, 125. + pulse * 60., Color(1., .64, .18, .067 + pulse * .22))
	if not close_up:
		_glint(g, Vector2(836, 117), 8. + 4. * pulse, .52 + .21 * sin(t * 1.8))
	var tops := [Vector2(792, 118), Vector2(814, 118), Vector2(836, 118), Vector2(881, 118), Vector2(905, 118)]
	var feet := [Vector2(725, 565), Vector2(761, 565), Vector2(835, 565), Vector2(915, 565), Vector2(953, 565)]
	for i in 5:
		var energy: float = g.pulse[i]
		if energy <= .001:
			continue
		var a: Vector2 = tops[i]
		var b: Vector2 = feet[i]
		if close_up:
			a = Vector2(1136 + i * 16., 572 - i * 3.)
			b = Vector2(1110 + i * 15., 657 - i * 5.)
		var hot := Color(1., .96, .67, .92 * energy)
		if close_up:
			g.draw_line(a, b, hot, 1.54, true)
			_glint(g, a.lerp(b, energy), 11., energy)
		else:
			g.draw_line(a, a.lerp(b, .159), hot, 1.81, true)
			g.draw_line(a.lerp(b, .853), b, hot, 1.81, true)
			_glint(g, b.lerp(a, (1. - energy) * .148), 17., energy)
			_glint(g, a, 12., energy)
		g.light(g, b, 49., Color(1., .57, .06, energy * .48))
