extends RefCounted
## Comet always greets a stranger. Keep her clock local to the cottage desk.
const HOME := Vector2(350, 852)
const SLEEP = preload("res://art/cast_canon/comet_sleep.png")
const ALERT = preload("res://art/cast_canon/comet_alert.png")
const NUZZLE = preload("res://art/cast_canon/comet_nuzzle.png")
const COATS = [SLEEP,ALERT,NUZZLE]
const GRID = 20
var pose_weights := Vector3(1,0,0)
var indices := PackedInt32Array()
var uvs := PackedVector2Array()
var twitch_time := -1.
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
	for j in GRID+1:
		for i in GRID+1:
			var k := uvs.size()
			uvs.append(Vector2(i,j)/float(GRID))
			if i<GRID and j<GRID:
				indices.append_array([k,k+1,k+GRID+2,k,k+GRID+2,k+GRID+1])
	rng.seed = 13020
	_nap()

func painting() -> Texture2D:
	match state:
		"nap","sleep":return SLEEP
		"nuzzle","petted","purr","groom":return NUZZLE
	return ALERT

func _enter(next: String, seconds: float) -> void:
	state = next
	remaining = seconds
	age = 0.0

func _nap() -> void:
	_enter("nap", rng.randf_range(8, 15))

# Chapter poses hold until the next reader input. Ambience keeps its own schedule.
func story_pose(next: String) -> void:
	_enter(next, INF)
	lift = 0.0 if painting()==SLEEP else 1.0
	if clock==0.:
		pose_weights = Vector3.ZERO
		pose_weights[COATS.find(painting())] = 1.
	if next == "wake_forget":_next_blink = clock + 0.08

func pet() -> void:
	_enter("petted", 3.6)

func react_music() -> void:
	react_ember(Vector2(543, 683))

func react_ember(pos: Vector2) -> void:
	twitch_time = clock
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
		if clock >= _next_twitch:
			twitch_time = clock
			_next_twitch = clock + rng.randf_range(3.7, 6.8)
		var fade := 1.0 - exp(-delta * 4.8)
		var target_pose := Vector3.ZERO
		target_pose[COATS.find(painting())] = 1.
		pose_weights = pose_weights.lerp(target_pose,1.-exp(-delta*10.))
		lift = lerpf(lift, 0.0 if painting()==SLEEP else 1.0, fade)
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
	# Retain the original interaction zones and include the taller ears.
	if painting()!=SLEEP and ((pos-HOME-Vector2(45+step,-121))/Vector2(75,67)).length()<1.:return true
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

# The desk faces right. Story layers mirror this coordinate system to face
# Lyra. The seated tail hangs 29 source pixels below the supporting paws.
func _paint(c, index: int, alpha: float, tint: Color) -> void:
	var anchor := [Vector2(240,395), Vector2(225,381), Vector2(235,406)][index] as Vector2
	var size := .56
	var rise := sin(clock*2.1)
	var twitch := sin(PI*clampf((clock-twitch_time)/.28,0.,1.))
	var points := PackedVector2Array()
	var foot := HOME+Vector2(step,30.)
	for uv in uvs:
		var p := uv*Vector2(480,420)
		var head := (1.-smoothstep(.32,.57,uv.x))*(1.-smoothstep(.27,.52,uv.y))
		var ear := head*(1.-smoothstep(.085,.22,uv.y))
		var v := (p-anchor)*Vector2(-size,size)
		v.y *= 1.+rise*.014+arch*.024
		if index!=0:
			v += head*(head_offset*.38+Vector2(-tilt*24.,4.*sin(clock*1.76)))
			v += Vector2(5.,-8.)*ear*twitch
			if index==1:
				var bat := (1.-smoothstep(.04,.13,absf(uv.x-.4)))*smoothstep(.66,.89,uv.y)
				v += paw*bat*.47
			else:
				v.x += 8.*sin(clock*2.)*smoothstep(.6,.86,uv.x)*(1.-smoothstep(.16,.45,uv.y))
		points.append(foot+v)
	RenderingServer.canvas_item_add_triangle_array(c.get_canvas_item(),indices,points,PackedColorArray([Color(tint,alpha)]),uvs,PackedInt32Array(),PackedFloat32Array(),COATS[index].get_rid())

func draw(c, g, cushion := true) -> void:
	var weights: Vector3 = g.collect.season_mix
	if cushion:_cushion(c,g)
	var warmth := Color("ffe8ce").lerp(Color("fffbec"),weights.z if cushion else .4)
	var p := HOME+Vector2(step,30.)
	g.light(c,p-Vector2(0,69),181.,Color("ffae4d",.14+.21*arch))
	c.draw_texture_rect(g.halo,Rect2(p-Vector2(152,23),Vector2(304,52)),false,Color("210f28dd"))
	for i in 3:
		if pose_weights[i]>.001:_paint(c,i,pose_weights[i],warmth)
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
