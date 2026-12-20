extends Node2D
## Pixel registration in fractions of each original painting. Four influences
## share a clavicle, leaving the legs anchored while the neck and cloth move.
var bones = {}
var role
var h
var w
var surface: Polygon2D
const PIVOTS = {
	"aria":[Vector2(.33,.48),Vector2(.45,.42),Vector2(.57,.42)],
	"host":[Vector2(.68,.30),Vector2(.46,.36),Vector2(.45,.58)],
	"filly":[Vector2(.33,.49),Vector2(.36,.58),Vector2(.67,.54)]
}

func bind_art(id,texture,height,pivots=[]):
	role = id
	h = height
	w = h*texture.get_width()/float(texture.get_height())
	var skeleton = Skeleton2D.new()
	add_child(skeleton)
	var bind_points = [Vector2(.5,.98)]
	bind_points.append_array(PIVOTS[id] if pivots.is_empty() else pivots)
	var weights = []
	for i in 4:
		var bone = Bone2D.new()
		bone.set_autocalculate_length_and_angle(false)
		bone.name = ["Root","Neck","Gesture","Tail"][i]
		bone.length = h*.13
		bone.position = (bind_points[i]-bind_points[0])*Vector2(w,h)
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
			points.append((uv-bind_points[0])*Vector2(w,h))
			uvs.append(uv*texture.get_size())
			if i<36 and j<48:faces.append(PackedInt32Array([first,first+1,first+38,first+37]))
			var influences = skin(uv.x,uv.y)
			for k in 4:weights[k].append(influences[k])
	surface.polygon = points
	surface.uv = uvs
	surface.polygons = faces
	for i in 4:surface.add_bone(skeleton.get_path_to(bones[i]),weights[i])

func skin(x,y):
	var head = 0.
	var arm = 0.
	var tail = 0.
	match role:
		"aria":
			head = (1.-smoothstep(.34,.47,x))*(1.-smoothstep(.32,.52,y))
			arm = smoothstep(.45,.58,x)*(1.-smoothstep(.31,.435,y))
			tail = smoothstep(.61,.74,x)*smoothstep(.34,.53,y)
		"host":
			head = (1.-smoothstep(.23,.34,y))*smoothstep(.18,.36,x)
			arm = (1.-smoothstep(.26,.48,x))*smoothstep(.28,.335,y)*(1.-smoothstep(.45,.54,y))
			tail = smoothstep(.57,.81,y)
		"filly":
			head = (1.-smoothstep(.39,.54,y))*(1.-smoothstep(.46,.62,x))
			arm = (1.-smoothstep(.235,.35,x))*smoothstep(.55,.72,y)
			tail = smoothstep(.68,.84,x)*(1.-smoothstep(.72,.84,y))
	var total = maxf(1.,head+arm+tail)
	return [maxf(0.,1.-head-arm-tail),head/total,arm/total,tail/total]

func pose(t,accent):
	var sway = sin(1.62*t)
	bones[1].rotation = .016*sway-.034*accent
	bones[2].rotation = (.032 if role=="aria" else .07)*sin(1.13*t+.7)+.039*accent
	bones[3].rotation = .036*sin(1.47*t-1.2)
	if role=="host":
		bones[0].position.y = 8.*sway
		bones[1].rotation += .033*sin(t*2.3)
		bones[3].rotation *= 2.3
