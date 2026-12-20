extends Node2D
## Skeleton space starts on the hoof line. The same mesh carries both Aria
## paintings so the instrument, shadows and face share one animation clock.
const LIGHT = preload("res://stagelight.gdshader")
const FEET = {
	"aria":[Vector2(659,918),Vector2(739,929),Vector2(865,917),Vector2(1019,929)],
	"host":[Vector2(204,911),Vector2(449,949)],
	"granite_shuffle":[Vector2(238,866),Vector2(347,887),Vector2(464,845),Vector2(636,871)],
	"applejack":[Vector2(181,840),Vector2(296,870),Vector2(371,833),Vector2(505,842)],
	"rarity":[Vector2(204,823),Vector2(290,850),Vector2(376,822),Vector2(526,827)],
	"twilight":[Vector2(180,821),Vector2(289,850),Vector2(368,818),Vector2(519,826)],
	"pinkie":[Vector2(213,825),Vector2(302,850),Vector2(391,821),Vector2(523,827)],
	"rainbow":[Vector2(178,823),Vector2(295,850),Vector2(370,813),Vector2(535,821)],
	"fluttershy":[Vector2(315,828),Vector2(447,791),Vector2(553,815)]
}
const PIVOTS = {
	"aria":[Vector2(.505,.445),Vector2(.632,.51),Vector2(.666,.521),Vector2(.54,.59),Vector2(.415,.37)],
	"host":[Vector2(.55,.36),Vector2(.46,.54),Vector2(.66,.76),Vector2(.48,.61)],
	"filly":[Vector2(.33,.49),Vector2(.36,.58),Vector2(.67,.54)]
}
var bones = {}
var role
var h
var w
var surface: Polygon2D
var original: Texture2D
var anchor: Vector2
var lighting: ShaderMaterial
var flute_mix = 0.
var contacts = []
var lamp: Vector3
var rain = 0.
var shadow: Texture2D

func bind_art(id,texture,height,pivots=[]):
	role = id
	original = texture
	h = height
	w = h*texture.get_width()/float(texture.get_height())
	var skeleton = Skeleton2D.new()
	add_child(skeleton)
	anchor = Vector2(.5,.98)
	if role=="aria":anchor = Vector2(744,929)/texture.get_size()
	elif role in FEET:anchor.y = FEET[role][1].y/texture.get_height()
	if role=="fluttershy":anchor.y = 828./860.
	var bind_points = [anchor]
	if !pivots.is_empty():bind_points.append_array(pivots)
	elif id in PIVOTS:bind_points.append_array(PIVOTS[id])
	else:bind_points.append_array([Vector2(.38,.455),Vector2(.52,.49),Vector2(.69,.56),Vector2(.5,.61)])
	var weights = []
	for i in bind_points.size():
		var bone = Bone2D.new()
		bone.set_autocalculate_length_and_angle(false)
		bone.name = ["Root","Neck","Gesture","Tail","Chest","Mane"][i]
		bone.length = h*.13
		bone.position = (bind_points[i]-anchor)*Vector2(w,h)
		bone.rest = bone.transform
		bones[i] = bone
		weights.append(PackedFloat32Array())
		if i:bones[0].add_child(bone)
		else:skeleton.add_child(bone)
	surface = Polygon2D.new()
	add_child(surface)
	surface.skeleton = surface.get_path_to(skeleton)
	surface.texture = texture
	surface.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var points = PackedVector2Array()
	var uvs = PackedVector2Array()
	var faces = []
	for j in 49:
		for i in 37:
			var uv = Vector2(i/36.,j/48.)
			var first = points.size()
			points.append((uv-anchor)*Vector2(w,h))
			uvs.append(uv*texture.get_size())
			if i<36 and j<48:faces.append(PackedInt32Array([first,first+1,first+38,first+37]))
			var influences = skin(uv.x,uv.y)
			for k in weights.size():weights[k].append(influences[k])
	surface.polygon = points
	surface.uv = uvs
	surface.polygons = faces
	for i in weights.size():surface.add_bone(skeleton.get_path_to(bones[i]),weights[i])
	if role in FEET:
		lighting = ShaderMaterial.new()
		lighting.shader = LIGHT
		surface.material = lighting
		for point in FEET[role]:contacts.append(local_point(point))

func local_point(pixel):
	return (pixel/original.get_size()-anchor)*Vector2(w,h)

func light_stage(halo,source,wet):
	shadow = halo
	lamp = source
	rain = wet
	queue_redraw()

func _draw():
	if !shadow:return
	var middle = Vector2.ZERO
	for p in contacts:middle += p
	middle /= contacts.size()
	draw_texture_rect(shadow,Rect2(middle-Vector2(h*.45,35),Vector2(h*.9,77)),false,Color("170d24c9"))
	for p in contacts:
		draw_texture_rect(shadow,Rect2(p-Vector2(71,15),Vector2(142,30)),false,Color("100e20ef"))

func skin(x,y):
	var neck = 0.
	var gesture = 0.
	var tail = 0.
	var mane = 0.
	match role:
		"aria":
			# The flute and lower lip form a rigid unit. Drift only at the
			# loose ends of the mane above and below the instrument.
			neck = (1.-smoothstep(.475,.555,x))*(1.-smoothstep(.51,.61,y))
			mane = (1.-smoothstep(.358,.473,x))*smoothstep(.047,.16,absf(y-.46))*(1.-smoothstep(.64,.78,y))
			neck *= 1.-mane
			gesture = smoothstep(.59,.68,x)*(1.-smoothstep(.369,.465,y))
			tail = smoothstep(.662,.76,x)*smoothstep(.34,.53,y)
		"host":
			neck = (1.-smoothstep(.278,.39,y))*smoothstep(.26,.4,x)
			gesture = (1.-smoothstep(.38,.56,x))*smoothstep(.295,.36,y)*(1.-smoothstep(.51,.62,y))
			tail = smoothstep(.67,.79,x)*smoothstep(.39,.5,y)
		"filly":
			neck = (1.-smoothstep(.39,.54,y))*(1.-smoothstep(.46,.62,x))
			gesture = (1.-smoothstep(.235,.35,x))*smoothstep(.55,.72,y)
			tail = smoothstep(.68,.84,x)*(1.-smoothstep(.72,.84,y))
		_:
			neck = (1.-smoothstep(.40,.56,y))*(1.-smoothstep(.44,.65,x))
			tail = smoothstep(.71,.85,x)*smoothstep(.38,.57,y)
			gesture = smoothstep(.41,.54,x)*(1.-smoothstep(.6,.72,x))*(1.-smoothstep(.46,.61,y))
	var chest = (1.-smoothstep(.55,.88,y))*maxf(0.,1.-neck-gesture-tail-mane) if role!="filly" else 0.
	var total = maxf(1.,neck+gesture+tail+chest+mane)
	return [maxf(0.,1.-neck-gesture-tail-chest-mane),neck/total,gesture/total,tail/total,chest/total,mane/total]

func perform(flute,amount):
	flute_mix = amount
	# At either endpoint there is only one sample per fragment.
	surface.texture = flute if amount>=1. else original
	lighting.set_shader_parameter("second_paint",flute)
	lighting.set_shader_parameter("pose_mix",amount if amount<1. else 0.)

func flute_point(pixel):
	var neck = bones[1]
	# Both ends of the flute have the same offset in the raised pose.
	var lift = Vector2(11,-42)*(h/940.)*(1.-smoothstep(0.,.82,flute_mix))
	return to_global(neck.transform*neck.rest.affine_inverse()*local_point(pixel)+lift)

func pose(t,accent):
	var sway = sin(1.62*t)
	bones[1].rotation = .016*sway-.034*accent
	bones[2].rotation = .022*sin(1.13*t+.7)+.021*accent
	bones[3].rotation = .026*sin(1.47*t-1.2)
	if role=="filly":return
	var rise = sin(1.83*t+.35*sin(t*.7))
	bones[4].position.y = bones[4].rest.origin.y-h*rise*.0046
	bones[4].scale.y = 1.+.011*rise
	bones[1].position.y = bones[1].rest.origin.y-h*rise*.004
	if role=="aria":
		bones[5].rotation = .027*sin(1.24*t+.7)
		bones[1].rotation *= 1.-.69*flute_mix
	elif role=="host":
		bones[4].rotation = .048*sway
		bones[1].position.y += 4.*sin(t*3.2)
		bones[1].rotation += .045*sin(t*2.3)
		bones[2].rotation *= 2.4
		bones[3].rotation *= 2.3
	lighting.set_shader_parameter("foot",Vector4(position.x,position.y,h/340.,.32))
	lighting.set_shader_parameter("lamp",Vector4(lamp.x,lamp.y,lamp.z*(1.+.045*sin(7.*t)),1.))
	lighting.set_shader_parameter("weather",Vector4(rain,.14*rain,0.,0.))
