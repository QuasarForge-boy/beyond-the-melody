extends Node
## Visual checks made with the actual world, character meshes, lights and weather.
## From Melody, run with a graphical Godot 4 editor executable
## godot --path game --resolution 1920x1080 --fixed-fps 60 -- --portraits
## Add --steps for wet strides and lyre contact frames, or --only=calm_smile
## to isolate a take. All six expression names are accepted. The named resident
## in each warm take can also be selected, e.g. --only=honeycomb,folio.
##
## Each wide, full and face set is the same moment. The zooms rerender the
## painted assets at display resolution before sampling the viewport. Native
## crops from the unzoomed image give a second check on actual street detail.
## The frames.json file records camera positions and exact crop rectangles.

const FRAME := Vector2(1920, 1080)
const BODY_HEIGHT := 298.0
const RESIDENT := ["", "honeycomb", "stitch", "folio"]
# Each take specifies the expression, road coordinate, story beat, direction,
# weather, street clock and any resident to inspect in the same lighting.
const TAKES := [
	["calm_smile", 1012.0, 0, -1, 0.0, 4.40, 1],
	["wistful_ear_droop", 1110.0, 1, 1, 0.0, 7.10, 2],
	["rain_tears_hooded", 2028.0, 7, -1, 1.0, 4.34, 0],
	["lyre_eyes_closed", 1982.0, 8, 1, 1.0, 6.10, 0],
	["boundary_cold_shiver", 2220.0, 6, 1, 1.0, 2.23, 0],
	["serene_acceptance", 2080.0, 2, 1, 0.0, 4.10, 3],
]
var game
var folder: String
var records: Array = []
var only := PackedStringArray()
var failures := 0

func _ready() -> void:
	game = get_parent()
	process_mode = Node.PROCESS_MODE_ALWAYS
	game.standalone = false
	game.gallery = true
	game.set_process_input(false)
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--only="):
			only = argument.trim_prefix("--only=").to_lower().split(",", false)
	call_deferred("_run")

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Portrait review needs a graphical viewport.")
		get_tree().quit(2)
		return
	folder = ProjectSettings.globalize_path("res://../proof/portraits/")
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		push_error("Cannot create " + folder)
		get_tree().quit(2)
		return
	if get_window().size != Vector2i(FRAME):
		get_window().size = Vector2i(FRAME)
	seed(2247)
	game.quality = 2
	game.apply_quality()
	game.dust.use_fixed_seed = true
	game.dust.seed = 2247
	game.dust.restart()
	for i in game.actors.size():
		var actor = game.actors[i]
		if "personal" in actor:
			actor.personal = 0.73 + 1.19 * i
	await _advance(4)
	for shot in TAKES:
		if !only.is_empty() and !only.has(shot[0]) and !only.has(RESIDENT[shot[6]]):
			continue
		await _stage(shot)
		# In the playing pose capture the leading edge of an actual pluck.
		if game.song >= 0:
			game.chime(2)
			await _advance(3)
		get_tree().paused = true
		get_viewport().canvas_transform = Transform2D.IDENTITY
		var street = await _capture("wide_" + shot[0])
		await _inspect(game.lyra, shot[0], street)
		if shot[6] != 0:
			await _inspect(game.actors[shot[6]], RESIDENT[shot[6]], street)
		get_viewport().canvas_transform = Transform2D.IDENTITY
		get_tree().paused = false
	for i in 3:
		var role = ["alder","umber","iris"][i]
		if !only.is_empty() and !only.has(role): continue
		var weather = 0. if i==0 else 1.
		await _stage(["calm_smile" if i==0 else "rain_tears_hooded",140.,0 if !i else 7,1,weather,[6.21,6.79,1.54][i],0])
		get_tree().paused=true
		var street_extra=await _capture("wide_"+role)
		await _inspect(game.actors[4+i],role,street_extra)
		get_viewport().canvas_transform = Transform2D.IDENTITY
		get_tree().paused=false
	if OS.get_cmdline_user_args().has("--steps"):
		await _motion()
	if records.is_empty():
		push_error("No portrait matched the selected takes.")
		failures += 1
	var log_file := FileAccess.open(folder + "frames.json", FileAccess.WRITE)
	if log_file:
		log_file.store_string(JSON.stringify(records, "  "))
		log_file.close()
	else:
		failures += 1
	print("Portrait review wrote %d frames with %d failures to %s" % [records.size(), failures, folder])
	get_viewport().canvas_transform = Transform2D.IDENTITY
	await game.score.shutdown()
	get_tree().quit(0 if failures == 0 else 1)

func _advance(count: int) -> void:
	for i in count:
		await get_tree().process_frame

func _stage(shot: Array) -> void:
	get_viewport().canvas_transform = Transform2D.IDENTITY
	game.stage = "pass" if shot[0] == "boundary_cold_shiver" else "lane"
	game.lyra.forced = shot[0]
	game.lyra.facing = shot[3]
	game.lyra.singing = 0.0
	game.act = shot[2]
	game.age = 17.0
	game.t = shot[5]
	game.rain = shot[4]
	game.x = shot[1]
	game.cold = smoothstep(1280.0, 2490.0, game.x) if game.stage == "pass" else 0.0
	var road_width: float = game.END if game.stage == "pass" else game.ROAD
	game.cam = clampf(game.x - 945.0, 0.0, road_width - FRAME.x)
	game.target = -1.0
	game.focus = -1
	game.velocity = 0.0
	game.mem.era = shot[5]
	game.mem.moves.fill(0.0)
	game.lines = []
	game.options = ""
	game.after = ""
	game.cut = 0.0
	game.song = 2 if shot[0] == "lyre_eyes_closed" else -1
	game.played = 0
	game.demo = 0.0
	game.phrase_gap = 0.0
	game.pulse.fill(0.0)
	game.prepare_ink()
	# Let cloth settle, footprints dissipate and the expression finish changing.
	await _advance(42)

func _inspect(actor, label: String, street) -> void:
	if !actor.visible:
		push_error(label + " is outside the live scene.")
		failures += 1
		return
	var unit: float = actor.size
	var body: Vector2 = actor.position - Vector2(0, BODY_HEIGHT * 0.5 * unit)
	var head: Vector2 = actor.position + Vector2(56.0 * actor.facing, -211.0) * unit
	if street != null:
		var width := ceili(unit * 436.0)
		var height := ceili(unit * 364.0)
		var corner := Vector2i(body) - Vector2i(width / 2, height / 2)
		var area := Rect2i(corner, Vector2i(width, height)).intersection(Rect2i(Vector2i.ZERO, Vector2i(FRAME)))
		if area.has_area():
			_store(street.get_region(area), "crop_" + label, Transform2D.IDENTITY, area)
	# Equal projected body heights compare the three residents without resampling.
	_frame(body, 885.0 / (BODY_HEIGHT * unit))
	await _capture("full_" + label)
	_frame(head, 1080.0 / (210.0 * unit))
	await _capture("face_" + label)

func _frame(center: Vector2, zoom: float) -> void:
	var half_extent := FRAME * 0.5 / zoom
	var subject := center.clamp(half_extent, FRAME - half_extent)
	get_viewport().canvas_transform = Transform2D(Vector2.RIGHT * zoom, Vector2.DOWN * zoom, FRAME * 0.5 - subject * zoom)

func _capture(label: String):
	# Read after a complete presentation with the new projection, never while
	# a canvas transform change is still waiting for the rendering thread.
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if image == null or image.is_empty() or image.get_size() != Vector2i(FRAME):
		push_error("Missing or incorrectly sized 1080p frame for " + label)
		failures += 1
		return null
	_store(image, label, get_viewport().canvas_transform, Rect2i(Vector2i.ZERO, Vector2i(FRAME)))
	return image

func _store(image: Image, label: String, camera: Transform2D, region: Rect2i) -> void:
	var result := image.save_png(folder + label + ".png")
	if result != OK:
		failures += 1
		push_error("Cannot save " + label + " (" + error_string(result) + ")")
		return
	records.append({
		"file":label + ".png", "expression":game.lyra.forced, "scene":game.stage,
		"time":game.t, "speed":game.velocity, "rain":game.rain, "chill":game.cold,
		"lyra_feet":[game.lyra.position.x, game.lyra.position.y],
		"zoom":camera.x.x, "translation":[camera.origin.x, camera.origin.y],
		"region":[region.position.x, region.position.y, region.size.x, region.size.y]
	})
	print(label, " ", image.get_size())

func _motion() -> void:
	# Keep the game running. Sample a full stride on the road, then verify the
	# playing hoof at rest, on attack, and throughout the return to rest.
	await _stage(TAKES[2])
	game.target = 2490.0
	await _advance(12)
	for i in 10:
		_frame(game.lyra.position - Vector2(0, 164), 2.34)
		await _capture("step_%02d" % i)
		await _advance(5)
	await _stage(TAKES[3])
	_frame(game.lyra.position - Vector2(-33, 169), 2.55)
	await _capture("pluck_00")
	game.chime(3)
	for i in 7:
		await _advance(1 if i == 0 else 4)
		await _capture("pluck_%02d" % (i+1))
