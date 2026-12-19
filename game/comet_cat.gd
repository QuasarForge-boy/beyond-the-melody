extends RefCounted
## Comet always greets a stranger. Keep her clock local to the cottage desk.
const HOME := Vector2(350, 852)
const CREAM := Color("ffebca")
const HONEY := Color("e59c61")
const SHADE := Color("967082")
const INK := Color("59333b")
var rng := RandomNumberGenerator.new()
var state := "nap"
var remaining := 0.0
var age := 0.0
var clock := 0.0
var lift := 0.0
var step := 0.0
var tilt := 0.0
var arch := 0.0
var head_offset := Vector2.ZERO
var paw := Vector2.ZERO
var _fur := []
var gaze := Vector2.ZERO
var target := HOME
var _next_blink := 3.0
var _next_twitch := 4.0

func _init() -> void:
	var brush := RandomNumberGenerator.new()
	brush.seed = 1313
	for i in 156:
		var p := Vector2.from_angle(brush.randf() * TAU) * sqrt(brush.randf())
		_fur.append(Vector3(p.x, p.y, brush.randf_range(0.35, 1.0)))
	rng.seed = 13020
	_nap()

func _enter(next: String, seconds: float) -> void:
	state = next
	remaining = seconds
	age = 0.0

func _nap() -> void:
	_enter("nap", rng.randf_range(8, 15))

# Chapter poses hold until the next reader input. Ambience keeps its own schedule.
func story_pose(next: String) -> void:
	_enter(next, INF)
	lift = 1.0
	if next == "wake_forget":_next_blink = clock + 0.08

func pet() -> void:
	_enter("petted", 3.6)

func react_music() -> void:
	react_ember(Vector2(543, 683))

func react_ember(pos: Vector2) -> void:
	if state == "petted":
		return
	target = pos
	# A chord changes her gaze without restarting the reach on every note.
	if state != "chase_ember":
		_enter("chase_ember", 2.45)

func _advance() -> void:
	match state:
		"nap": _enter("wake_forget", 2.2)
		"wake_forget": _enter("nuzzle", 4.1)
		"chase_ember", "nuzzle": _enter("groom", rng.randf_range(3.6, 5.5))
		_: _nap()

func tick(dt: float) -> void:
	while dt > 0.0:
		var delta := minf(dt, remaining)
		age += delta
		clock += delta
		remaining -= delta
		dt -= delta
		if clock > _next_blink + 0.15:
			_next_blink = clock + rng.randf_range(2.7, 5.4)
		if clock > _next_twitch + 0.28:
			_next_twitch = clock + rng.randf_range(3.7, 6.8)
		var fade := 1.0 - exp(-delta * 4.8)
		lift = lerpf(lift, 0.0 if state == "nap" else 1.0, fade)
		arch = lerpf(arch, 1.0 if state == "petted" else 0.0, fade)
		step = lerpf(step, 32.0 * smoothstep(0.0, 0.85, age) if state == "nuzzle" else 0.0, fade)
		var rub := 12 * sin(age * 3.0) if state == "nuzzle" else 0.0
		var dip := 12 * (1 + sin(age * 4.2)) if state == "groom" else 0.0
		head_offset = head_offset.lerp(Vector2(rub, dip), 1.0 - exp(-delta * 9.0))
		var angle := 0.0
		var reach := Vector2.ZERO
		var look := Vector2.ZERO
		match state:
			"wake_forget": angle = -0.25 * sin(PI * age / 2.2)
			"nuzzle": angle = 0.28 * sin(age * 3.0)
			"petted": angle = -0.21 + 0.08 * sin(age * 3.2)
			"chase_ember":
				look = (target - _head()).normalized()
				angle = 0.18 * look.x
				var bat := sin(PI * smoothstep(0.42, 1.69, age))
				reach = Vector2(22 + look.x * 37, -51 + look.y * 20) * bat
			"groom":
				var lick := 0.5 + 0.5 * sin(age * 4.2)
				angle = 0.22 * lick
				reach = Vector2(-9, -51 + 9 * lick)
		tilt = lerpf(tilt, angle, fade)
		paw = paw.lerp(reach, fade)
		gaze = gaze.lerp(look, fade)
		if remaining <= 0.0:
			_advance()

func _body() -> Vector2:
	return HOME + Vector2(step - 19, -8 - 13 * lift - 12 * arch - 2.2 * sin(clock * 2.1))

func _head() -> Vector2:
	return HOME + head_offset + Vector2(57 + step - 15 * lift, -12 - 70 * lift - 5 * arch - 1.8 * sin(clock * 2.1))

func hit_test(pos: Vector2) -> bool:
	return ((pos - _body()) / Vector2(96, 63)).length() < 1 or ((pos - _head()) / Vector2(62, 64)).length() < 1

# Uneven, translucent edges and small overlapping washes keep the silhouette soft.
func _wash(c, p: Vector2, rx: float, ry: float, tint: Color, angle := 0.0) -> void:
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var shadow := Color("623d5b", tint.a)
	var light := Color("ffe8b7", tint.a)
	for i in 36:
		var t := i * TAU / 36
		var edge := 1 + 0.017 * sin(5 * t + rx) + 0.012 * cos(9 * t + ry)
		points.append(p + (Vector2(cos(t) * rx, sin(t) * ry) * edge).rotated(angle))
		var shade := 0.5 + 0.5 * sin(t + angle - 0.53)
		var wash := tint.lerp(shadow, 0.34 * shade * shade).lerp(light, 0.22 * (1 - shade))
		colors.append(wash if rx > 11 else tint)
	c.draw_polygon(points, colors)
	points.append(points[0])
	c.draw_polyline(points, Color(tint, tint.a * 0.32), 2.5, true)

func _texture(c, center: Vector2, radii: Vector2) -> void:
	for i in _fur.size():
		var dab: Vector3 = _fur[i]
		var p := center + Vector2(dab.x, dab.y) * radii
		var tone := Color("723445" if i % 3 == 0 else "fff0cd", 0.16 * dab.z)
		var direction := Vector2(-0.5 + dab.x, 0.5 + absf(dab.y))
		c.draw_line(p, p + direction * 7 * dab.z, tone, 1.6 * dab.z, true)

func _stroke(c, a: Vector2, b: Vector2, d: Vector2, tint: Color, width: float) -> void:
	var path := PackedVector2Array()
	for j in 15:
		var t := j / 14.0
		path.append(a.lerp(b, t).lerp(b.lerp(d, t), t))
	c.draw_polyline(path, tint, width, true)

func _cushion(c, g) -> void:
	c.draw_texture_rect(g.halo, Rect2(113, 842, 474, 126), false, Color("190e23df"))
	var p := HOME + Vector2(0, 31)
	_wash(c, p + Vector2(0, 10), 173, 37, Color("492339"))
	_wash(c, p, 174, 37, Color("985042"))
	_wash(c, p - Vector2(0, 5), 165, 32, Color("bb7655"))
	for i in 73:
		var t := PI * i / 72.0
		var at := p + Vector2(169 * cos(t), 30 * sin(t))
		c.draw_line(at, at + Vector2(3, 6), Color("edb673aa"), 2, true)
		if i % 3 == 0:
			_stroke(c, at + Vector2(-8, -8), at - Vector2(0, 1), at + Vector2(8, -8), Color("70344c99"), 2)
	_wash(c, p - Vector2(0, 4), 139, 24, Color("421d36a8"))
	_texture(c, p, Vector2(165, 28))

func _tail(c, p: Vector2, rim: Color) -> void:
	var sway := sin(clock * 1.65) * (4 + lift * 14)
	var path := PackedVector2Array()
	for i in 37:
		var t := i / 36.0
		path.append(p + Vector2(-51, 11).bezier_interpolate(Vector2(-162, 100), Vector2(-167, -57), Vector2(-113 + sway, -17 - 27 * lift), t))
	for layer in [[32, SHADE], [27, HONEY], [17, Color("ffc48699")]]:
		c.draw_polyline(path, layer[1], layer[0], true)
	for i in [13, 19, 25, 31]:
		c.draw_line(path[i], path[i + 2], Color("ad584488"), 26, true)
	_wash(c, path[-1], 14, 15, CREAM)
	_wash(c, path[-1] - Vector2(4, 6), 9, 7, Color(rim, 0.35))

func _face(c, rim: Color) -> void:
	var twitch := sin(PI * clampf((clock - _next_twitch) / 0.28, 0, 1))
	for side in [-1, 1]:
		var tip := Vector2(side * (47 + 7 * twitch), -49 - lift * 15 - (7 if state == "chase_ember" else 0))
		var root := Vector2(12 * side, -23)
		var base := Vector2(51 * side, 4)
		c.draw_colored_polygon(PackedVector2Array([root, tip, base]), HONEY)
		c.draw_colored_polygon(PackedVector2Array([root + Vector2(side * 8, 1), tip + Vector2(-side * 4, 12), base - Vector2(side * 4, 0)]), Color("c56f6c"))
		c.draw_line(root, tip, rim, 3, true)
	_wash(c, Vector2(0, 2), 55, 44, SHADE)
	_wash(c, Vector2(1, -1), 54, 43, Color("ffdaa5"))
	_wash(c, Vector2(-11, -16), 40, 27, Color("e39358cc"))
	_wash(c, Vector2(7, -1), 12, 39, Color("fff0cbbe"), 0.05)
	for i in [-1, 0, 1]:
		_wash(c, Vector2(-12 + i * 12, -31), 3.4, 10 - 2 * absf(i), Color("a84d398c"), -i * 0.27)
	_texture(c, Vector2.ZERO, Vector2(52, 41))
	_stroke(c, Vector2(-45, -21), Vector2(-6, -60), Vector2(39, -27), Color(rim, 0.74), 2)
	for side in [-1, 1]:
		var cheek := Vector2(side * 23, 19)
		_wash(c, cheek, 28, 20, Color("fff0d7ce"))
		_wash(c, cheek + Vector2(side * 9, -4), 12, 6, Color("f3927677"))
		var eye := Vector2(4 + side * 21, 1)
		if state in ["watch", "wake_forget", "chase_ember"] and absf(clock - _next_blink) > 0.1:
			_wash(c, eye, 10, 13, INK)
			_wash(c, eye + Vector2(0, 2), 8, 10, Color("efa33d"))
			_wash(c, eye + gaze * 3, 5, 10, Color("381e31"))
			c.draw_circle(eye + Vector2(2, -5), 3.1, Color.WHITE, true, -1, true)
			c.draw_circle(eye + Vector2(-3, 6), 1.6, CREAM)
		else:
			var curve := 9 if state == "nap" else -11
			_stroke(c, eye + Vector2(-10, 3), eye + Vector2(0, curve), eye + Vector2(10, 3), INK, 3)
		for j in 3:
			var start := Vector2(side * 29, 17 + j * 4)
			_stroke(c, start, start + Vector2(side * 21, -6 + j * 4), start + Vector2(side * (43 - j * 4), -7 + j * 8), Color("ffefdabb"), 1.4)
		_stroke(c, Vector2(4, 17), Vector2(4 + side * 3, 26), Vector2(4 + side * 11, 20), INK, 1.7)
	_wash(c, Vector2(4, 15), 5.5, 3.8, Color("a95350"))

func draw(c, g, cushion := true) -> void:
	var weights: Vector3 = g.collect.season_mix
	var rim := Color("a7baff").lerp(Color("ffb449"), weights.y).lerp(Color("ffe2ab"), weights.z)
	if cushion:_cushion(c, g)
	var p := _body()
	g.light(c, p, 179 + 12 * sin(clock * 2.1), Color("ffbb55", 0.18 + 0.23 * arch))
	_tail(c, p, rim)
	_wash(c, p, 88, 51 + 17 * lift, SHADE)
	_wash(c, p + Vector2(2, -5), 86, 48 + 17 * lift, HONEY)
	_wash(c, p + Vector2(12, 1), 71, 45 + 15 * lift, Color("ffda9ace"))
	_wash(c, p + Vector2(34, 13), 46, 37 + 12 * lift, CREAM)
	_wash(c, p + Vector2(-40, 19), 46, 32, Color("bc665964"))
	_wash(c, p + Vector2(-44, 16), 40, 29, Color("ffcb8faf"))
	for i in 4:
		_wash(c, p + Vector2(-61 + 16 * i, -30 - lift * 11 + absf(i - 2) * 4), 5, 16, Color("b0533f88"), -0.45 + i * 0.13)
	_stroke(c, p + Vector2(-84, -9), p + Vector2(-58, -66 - 23 * lift), p + Vector2(1, -53 - 17 * lift), Color(rim, 0.78), 4)
	_texture(c, p, Vector2(84, 48 + 17 * lift))
	g.light(c, p + Vector2(-45, 26), 91, Color("76496053"))
	g.light(c, p + Vector2(19, -34), 88, Color("ffdd9b47"))
	c.draw_set_transform(_head(), tilt)
	_face(c, rim)
	c.draw_set_transform(Vector2.ZERO)
	for side in [-1, 1]:
		var foot := HOME + Vector2(43 + step + side * 22, 25)
		if state == "nuzzle" and age < 1:
			foot.y -= 9 * maxf(0, side * sin(age * TAU * 2))
		if side == 1:
			_stroke(c, foot - Vector2(16, 13), foot - Vector2(1, 5), foot + paw, Color("ffddaf"), 21)
			foot += paw
		_wash(c, foot + Vector2(0, 2), 20, 12, SHADE)
		_wash(c, foot, 19, 11, CREAM)
		for i in [-1, 1]:
			c.draw_line(foot + Vector2(i * 5, 4), foot + Vector2(i * 6, 10), Color("b48b81"), 1.4, true)
	if state in ["petted", "nuzzle", "wake_forget"]:
		var mist := state == "wake_forget"
		for i in (2 if mist else 12):
			var u := fposmod(age * 0.56 + i * 0.37, 1)
			var at := _head() + Vector2((1 if i % 2 else -1) * (48 + i * 5 + sin(u * PI) * 19), -16 - u * 99)
			var tint := Color("d6edff" if mist else "ffda7a", sin(PI * u) * smoothstep(0, 0.5, remaining))
			g.light(c, at, 23, Color(tint, tint.a * 0.46))
			if mist:
				c.draw_circle(at, 4, tint, true, -1, true)
			elif i % 3 == 0 and state == "petted":
				for side in [-1, 1]:
					c.draw_circle(at + Vector2(side * 3, -2), 4, tint, true, -1, true)
				c.draw_colored_polygon(PackedVector2Array([at + Vector2(-7, -1), at + Vector2(7, -1), at + Vector2(0, 7)]), tint)
			else:
				g.collect.reader.ornament(c, at, tint, 5)
