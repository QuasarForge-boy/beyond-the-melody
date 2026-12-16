extends Sprite2D
# Backdrop camera. Keep captions, interactive strings and handwriting on their own planes.
var detail=-1
var push=0.
var angle=0.
var g
func init(game):
	g=game
	z_index=-4
	material=ShaderMaterial.new()
	material.shader=load("res://velvet.gdshader")
	material.set_shader_parameter("rain_view",g.images.rain)
func draw_back(dt):
	var place=1
	var plate="book"
	var rect=g.Rect
	var flame=Vector2(.754,.314)
	var now=g.stage
	if !g.journal:
		match now:
			"desk":
				place=0
				plate="desk"
				if !g.lines.is_empty():
					for i in 4:
						if g.d.props[i]==g.lines: detail=i
				push=move_toward(push,1. if !g.lines.is_empty() else 0.,dt*.54)
				if detail>=0:
					var ease=smoothstep(0.,1.,push)
					var focus=[Vector2(898,159),Vector2(99,173),Vector2(1770,297),Vector2(1890,998)][detail]
					var z=1.+ease*[.67,.64,.58,.81][detail]
					rect=Rect2(focus*(1.-z),rect.size*z)
				for l in g.ink:
					l.modulate.a=1.-smoothstep(.0,.35,push)
			"vista":
				place=2
				plate="valley"
				var v=1.-exp(-.051*g.age)
				var z=1.035+.126*v
				rect=Rect2(g.Center*(1.-z)+Vector2(22-84*v,12-56*v),rect.size*z)
			"lane","pass":
				place=3 if now=="lane" else 4
				plate="street" if place==3 else "edge"
				rect=Rect2(-g.cam,-64,g.ROAD if place==3 else g.END,1150.)
			"dream","veil":
				place=5
				plate="strings" if now=="dream" else "night"
				var z=1.026+.08*(1.-exp(-g.age*.046))
				rect=Rect2(g.Center*(1.-z)+Vector2(sin(g.t*.29)*16,cos(g.t*.3)*11),rect.size*z)
			"coda":
				plate="epilogue"
				place=6
				flame=Vector2(.76,.47)
	if now!="desk":
		push=0.
		for l in g.ink:l.modulate.a=1.
	texture=g.images[plate]
	position=rect.get_center()
	scale=rect.size/texture.get_size()
	material.set_shader_parameter("place",place)
	material.set_shader_parameter("clock",g.t)
	material.set_shader_parameter("storm",g.rain)
	material.set_shader_parameter("flame",flame)
	material.set_shader_parameter("chime",g.pulse.max())

