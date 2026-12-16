extends RefCounted
## Painted actor light rig. The same foot-line origin drives the material,
## articulated cast shadow and four individual contacts in the street.
const LIGHT_SHADER = preload("res://stagelight.gdshader")
const PUDDLE_SHADER = preload("res://puddle.gdshader")
const STREET_SHADER = preload("res://streetglow.gdshader")
const SCONCES = [Vector2(102,480),Vector2(1017,568),Vector2(2191,618),Vector2(3001,596)]
const DEFAULT_CONTACTS = [
	[Vector2(-56,-6),Vector2(-15,-12),Vector2(21,0),Vector2(56,-7)],
	[Vector2(-65,-4),Vector2(-21,-12),Vector2(21,0),Vector2(65,-6)],
	[Vector2(-72,-4),Vector2(-25,-11),Vector2(26,0),Vector2(72,-6)]
]

static func material() -> ShaderMaterial:
	var m = ShaderMaterial.new()
	m.shader = LIGHT_SHADER
	return m

class StreetLamp extends Node2D:
	var bulb: Vector2
	var bridge: bool
	var road
	var mask: Texture2D

	func configure(scene,point:Vector2,is_bridge:bool,shader:Shader) -> void:
		road = scene
		bulb = point
		bridge = is_bridge
		name = "Mist_at_" + str(int(bulb.x))
		mask = scene.images.lamp1
		material = ShaderMaterial.new()
		material.shader = shader
		var pavement_y = 875. if bridge else 843.
		material.set_shader_parameter("site",Vector4(bulb.x,bulb.y,pavement_y-bulb.y,1. if bridge else 0.))
		visible = false

	func _process(_delta:float) -> void:
		position = bulb - Vector2(road.cam,0.)
		visible = road.stage == "lane" and !road.journal and road.rain>.005 \
			and position.x > -332. and position.x < 2252. and (road.act>=6 or !bridge)
		if !visible: return
		var pulse: float = 1.+.035*sin(road.t*6.4)+.019*sin(road.t*15.6)
		var power: float = (pulse if bridge else .52)*smoothstep(.005,.85,road.rain)
		if road.handoff: power *= .48
		material.set_shader_parameter("air",Vector3(road.t,road.rain,power))

	func _draw() -> void:
		# The shader uses the real lamp's transparent texture for its reflection.
		draw_texture_rect(mask,Rect2(-332.,-161.,664.,822.),false)

static func _setup_mist(game) -> void:
	if game.has_meta("street_illumination"): return
	game.set_meta("street_illumination",true)
	var lamps = SCONCES.duplicate()
	lamps.append(Vector2(game.LIGHT,520.))
	for p in lamps:
		var pool = StreetLamp.new()
		pool.configure(game,p,p.x==game.LIGHT,STREET_SHADER)
		game.add_child(pool)
		game.move_child(pool,0)

static func _surface_mesh(mesh:Polygon2D, title:String, shader:Shader) -> Polygon2D:
	var copy = Polygon2D.new()
	copy.name = title
	copy.z_as_relative = false
	copy.z_index = 0
	copy.show_behind_parent = true
	copy.material = ShaderMaterial.new()
	copy.material.shader = shader
	copy.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	copy.polygon = mesh.polygon
	copy.uv = mesh.uv
	copy.polygons = mesh.polygons
	copy.offset = mesh.offset
	copy.internal_vertex_count = mesh.internal_vertex_count
	copy.texture = mesh.texture
	for i in mesh.get_bone_count():
		copy.add_bone(mesh.get_bone_path(i),mesh.get_bone_weights(i))
	mesh.add_child(copy)
	if !mesh.skeleton.is_empty() and mesh.has_node(mesh.skeleton):
		copy.skeleton = copy.get_path_to(mesh.get_node(mesh.skeleton))
	return copy

## Call once for a painted mesh. As a child it inherits any pose changes and
## the parent's visibility. Absolute layer zero places it below speaking ponies.
static func cast(actor, mesh: Polygon2D) -> void:
	if mesh.has_meta("stage_shadow"):
		return
	_setup_mist(actor.get_parent())
	var echo = _surface_mesh(mesh,"Mirror_on_paving",PUDDLE_SHADER)
	echo.visible = false
	mesh.set_meta("puddle_echo",echo)
	var shadow = _surface_mesh(mesh,"Cast_on_paving",LIGHT_SHADER)
	shadow.material.set_shader_parameter("shadow_pass",true)
	mesh.set_meta("stage_shadow",shadow)
	if !actor.has_meta("stage_meshes"):
		actor.set_meta("stage_meshes",[])
	actor.get_meta("stage_meshes").append(mesh)

# Return projected street coordinates and effective radiance of the nearest
# lit source. The sun is a separate, parallel light. A distant lamp fades out
# before switching to its neighbour.
static func _nearest(actor, game) -> Vector3:
	var x: float = actor.position.x + game.cam
	var lamp = Vector2(410,422)
	if game.stage == "lane":
		lamp = SCONCES[0]
		for pt in SCONCES:
			if absf(pt.x-x) < absf(lamp.x-x): lamp = pt
		if game.act >= 6 and absf(game.LIGHT-x) < absf(lamp.x-x):
			lamp = Vector2(game.LIGHT,520)
	var strength: float = (1.-smoothstep(145.,385.,absf(x-lamp.x))) * (1.-game.cold)
	if lamp.x == game.LIGHT:
		strength *= 1.13 + .035 * sin(game.t*6.4) + .019 * sin(game.t*15.6)
	else:
		strength *= lerpf(.18,.94,game.rain)
	return Vector3(lamp.x-game.cam,lamp.y,strength)

static func _slope(actor,game,lamp:Vector3) -> float:
	var sky = lerpf(.56,-.21,game.rain)
	var local = clampf((actor.position.x-lamp.x)/302.,-.8,.8)
	return lerpf(sky,local,minf(.97,lamp.z))

static func update(actor, lighting:ShaderMaterial, game, instrument_center_local=Vector2(74,-99)) -> void:
	var at: Vector2 = actor.global_position
	var size: float = maxf(.01,actor.global_transform.y.length())
	var lamp = _nearest(actor,game)
	var source: Vector2 = game.to_global(Vector2(lamp.x,lamp.y))
	var foot = Vector4(at.x,at.y,size,_slope(actor,game,lamp))
	var glow: float = .48+.76*actor.singing if actor.playing else 0.
	var weather = Vector4(game.rain,game.cold,1. if actor.crowd else 0.,glow)
	lighting.set_shader_parameter("foot",foot)
	lighting.set_shader_parameter("lamp",Vector4(source.x,source.y,lamp.z,actor.facing))
	lighting.set_shader_parameter("weather",weather)
	lighting.set_shader_parameter("instrument",actor.to_global(instrument_center_local))
	for mesh in actor.get_meta("stage_meshes",[]):
		if !is_instance_valid(mesh) or !mesh.visible: continue
		var shadow: Polygon2D = mesh.get_meta("stage_shadow")
		var echo: Polygon2D = mesh.get_meta("puddle_echo")
		echo.visible = game.quality>0 and game.rain>.025 and actor.position.y < 1080.
		shadow.visible = game.quality > 0 and actor.position.y < 1080.
		if !shadow.visible: continue
		if shadow.texture != mesh.texture:
			shadow.texture = mesh.texture
			shadow.uv = mesh.uv
			echo.texture = mesh.texture
			echo.uv = mesh.uv
		# Directly animated grids don't have a Skeleton2D to follow.
		if mesh.skeleton.is_empty() and shadow.polygon != mesh.polygon:
			shadow.polygon = mesh.polygon
			echo.polygon = mesh.polygon
		shadow.material.set_shader_parameter("foot",foot)
		shadow.material.set_shader_parameter("weather",weather)
		if echo.visible:
			var instrument: Vector2 = actor.to_global(instrument_center_local)
			var wet: float = smoothstep(.025,.78,game.rain)*(1.-.56*game.cold)
			echo.material.set_shader_parameter("foot",foot)
			echo.material.set_shader_parameter("surface",Vector4(game.t,game.cam,wet,.65 if actor.crowd else 1.))
			echo.material.set_shader_parameter("music",Vector3(instrument.x,instrument.y,glow))

static func _smudge(c, halo, p:Vector2, radii:Vector2, color:Color) -> void:
	c.draw_texture_rect(halo,Rect2(p-radii,radii*2.),false,color)

static func draw(c, actor, game, contacts=[]) -> void:
	if actor == game.lyra and game.stage=="lane":
		var lantern = Vector2(game.LIGHT-game.cam,875.)
		_smudge(c,game.halo,lantern,Vector2(94.,14.),Color("160f23c9"))
		_smudge(c,game.halo,lantern+Vector2(0.,1.),Vector2(46.,6.),Color("0d1024f0"))
	var s: float = actor.size
	var p: Vector2 = actor.position
	var lamp = _nearest(actor,game)
	var slope = _slope(actor,game,lamp)
	var alpha: float = actor.modulate.a * (.77 if actor.crowd else 1.)
	var ink = Color("331729").lerp(Color("070c28"),game.rain)
	# Broad penumbra belongs to the belly, tight contacts belong to the hooves.
	_smudge(c, game.halo, p+Vector2(0.,-3.)*s, Vector2(133.,19.)*s, Color(ink,.57*alpha))
	_smudge(c, game.halo, p+Vector2(86.*slope,13.)*s, Vector2(118.,30.)*s, Color(ink,.32*alpha))
	if actor.playing:
		_smudge(c, game.halo, p+Vector2(9.*actor.facing,-17.)*s, Vector2(107.,25.)*s, Color(ink,.88*alpha))
		_smudge(c, game.halo, p+Vector2(-29.*actor.facing,-5.)*s, Vector2(78.,12.)*s, Color(ink,.68*alpha))
		if game.rain > .1:
			_smudge(c,game.halo,p+Vector2(actor.facing*59.,9.)*s,Vector2(79.,23.)*s,
				Color(1.,.52,.11,game.rain*(.14+.24*actor.singing)))
		return
	if contacts.is_empty():
		contacts = DEFAULT_CONTACTS[actor.role if actor.role in [0,1,2] else 0]
	for point in contacts:
		var lift = maxf(0.,-point.y-13.)
		var sole = p + s*Vector2(point.x*actor.facing,maxf(point.y,-12.)+1.6)
		var contact_alpha = alpha * (1.-.85*smoothstep(0.,13.,lift))
		_smudge(c,game.halo,sole,Vector2(32.,8.0)*s,Color(ink,.92*contact_alpha))
		_smudge(c,game.halo,sole+Vector2(slope*18.,3.)*s,Vector2(35.,9.)*s,Color(ink,.38*contact_alpha))
