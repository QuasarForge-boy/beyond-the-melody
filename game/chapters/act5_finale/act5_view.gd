extends "res://chapters/chapter_view.gd"
const Guest = preload("res://chapters/act4_discord/guest_rig.gd")
const Pose = preload("res://chapters/act5_finale/lyra_pose.gd")
const ARIA = preload("res://art/act4/aria.png")
const FLUTE = preload("res://art/act5/aria_flute.png")
const SWEATER = preload("res://art/act5/lyra_sweater.png")
const PETITION = preload("res://art/act5/petition.png")
const HALL = preload("res://art/act5/hall.png")
const EMBRACE = preload("res://art/act5/embrace.png")
const STORM = preload("res://art/act5/storm_chariot.png")
const SPHERE = preload("res://art/act5/throne_sphere.png")
const JOURNAL = preload("res://art/act5/lantern_room.png")
const SNOW = preload("res://art/act5/snow_finale.png")
const HEARTH = preload("res://art/act5/winter_hearth.png")
var layers = []
var aria
var sweater
var reach
var sphere
var winter
var kitten
var shade
var time = 0.

func layer(g,node,z,shader=null):
	node.z_index = z
	if node is Control:
		node.size = g.Rect.size
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if shader:
		node.material = ShaderMaterial.new()
		node.material.shader = shader
	g.add_child(node)
	layers.append(node)
	return node

func setup(g):
	time = 0.
	sphere = layer(g,TextureRect.new(),0,preload("res://chapters/act5_finale/sphere_mist.gdshader"))
	sphere.texture = SPHERE
	# Keep the painted dais under the far pair of hooves.
	sphere.scale = Vector2(1.1,1.1)
	sphere.position.x = -96.
	winter = layer(g,TextureRect.new(),0,preload("res://chapters/act5_finale/winter_snow.gdshader"))
	shade = layer(g,Node2D.new(),1)
	shade.draw.connect(ground.bind(g))
	aria = layer(g,Guest.new(),2)
	aria.bind_art("aria",ARIA,634.)
	aria.position = Vector2(1240,704)
	aria.light_stage(g.halo,Vector3(912,383,.35),.51)
	invite(g,"rainbow",preload("res://art/cast_canon/rainbow.png"),Vector2(1426,789),673.,Vector3(923,310,.38),.79)
	invite(g,"fluttershy",preload("res://art/cast_canon/fluttershy.png"),Vector2(1527,795),687.,Vector3(1112,523,.53),.74)
	invite(g,"pinkie",preload("res://art/cast_canon/pinkie.png"),Vector2(1386,781),672.,Vector3(1060,422,.53),.62)
	aria.modulate = Color("f2e6ff")
	reach = layer(g,Pose.new(),3)
	reach.dress(PETITION,false)
	reach.position = Vector2(661,770)
	sweater = layer(g,Pose.new(),3)
	sweater.dress(SWEATER,true)
	var fire = ShaderMaterial.new()
	fire.shader = preload("res://chapters/act5_finale/firelight.gdshader")
	fire.set_shader_parameter("near_eye",Vector4(372.,133.,32.,20.))
	fire.set_shader_parameter("far_eye",Vector4(436.,127.,12.,18.))
	sweater.surface.material = fire
	kitten = layer(g,Node2D.new(),4)
	kitten.draw.connect(g.collect.act5.cat.draw.bind(kitten,g,false))

func clear():
	clear_cast()
	for node in layers:
		node.hide()
		node.queue_free()
	layers.clear()
	aria = null
	sweater = null
	reach = null
	sphere = null
	winter = null
	kitten = null
	shade = null

func animate(a):
	var elapsed = maxf(0.,a.clock-time)
	time = a.clock
	var who = ""
	if a.part=="storm" and a.line==2:who = "rainbow"
	if (a.part=="storm" and a.line>=4) or a.part=="lullaby" or (a.part=="embrace" and a.line==0):who = "fluttershy"
	if a.part=="embrace" and a.line==1:who = "pinkie"
	feature(who,time,a.ringing)
	reach.visible = a.part in ["petition","name"]
	if reach.visible:reach.act(time,smoothstep(0.,1.3,a.age) if a.part=="petition" else 0.)
	sphere.visible = a.place in [2,3] and !(a.part=="bow" and a.line==2)
	aria.visible = sphere.visible and a.part!="origin"
	if sphere.visible:
		var reveal = .11 if a.part=="origin" else .22+.78*smoothstep(0.,1.65,a.age) if a.part=="sphere" else 1.
		sphere.material.set_shader_parameter("clock",time)
		sphere.material.set_shader_parameter("reveal",reveal)
		sphere.material.set_shader_parameter("dawn",smoothstep(0.,1.5,a.age) if a.part=="price" else float(a.place==3))
		sphere.material.set_shader_parameter("light",a.response+.045*a.note if a.place==2 else .18)
		aria.modulate.a = reveal
		var target = 1. if a.part in ["duet","answer"] else 0.
		aria.perform(FLUTE,move_toward(aria.flute_mix,target,elapsed/.43))
		aria.pose(time,a.ringing)
		if a.part in ["question","dawnChoice"]:aria.bones[2].rotation -= .075*smoothstep(0.,1.3,a.age+float(a.choosing())*2.)
		if a.part=="bow":aria.bones[1].rotation -= .125*smoothstep(0.,1.6,a.age)
	winter.visible = a.place==4
	sweater.visible = a.hearth() or a.part=="journal"
	kitten.visible = a.hearth()
	if winter.visible:
		var room = 0 if a.part=="snow" else 1 if a.part=="journal" else 2
		winter.texture = [SNOW,JOURNAL,HEARTH][room]
		winter.material.set_shader_parameter("clock",time)
		winter.material.set_shader_parameter("room",room)
		winter.material.set_shader_parameter("breath",a.breath)
	if sweater.visible:
		sweater.position = Vector2(638,810) if a.part=="journal" else Vector2(693,811)
		sweater.modulate = Color("c8ddff") if a.part=="journal" else Color("ffead6")
		var fire = sweater.surface.material
		var blink = 1.-smoothstep(.024,.127,absf(fposmod(time+.32*sin(time),5.3)-2.27))
		fire.set_shader_parameter("blink",blink)
		fire.set_shader_parameter("clock",time)
		fire.set_shader_parameter("warmth",1. if a.hearth() else 0.)
		sweater.act(time,.5 if a.part=="journal" else a.cat.lift)
	if kitten.visible:
		var rub = smoothstep(0.,1.55,a.cat.age) if a.cat.state=="nuzzle" else 1. if a.cat.state=="sleep" and a.part!="hearth" else 0.
		var at = Vector2(1140-168*rub,751-5*sin(rub*PI*5))
		var scale = Vector2(-1.07,1.07)
		kitten.transform = Transform2D(0.,scale,0.,at-a.cat.HOME*scale)
		kitten.queue_redraw()
	shade.queue_redraw()

func ground(g):
	if g.lyra.visible:g.Ground.draw(shade,g.lyra,g,g.lyra.contacts)
	if reach.visible:
		glow(g,shade,Vector2(590,750),493,62,Color("190615f2"))
		glow(g,shade,Vector2(764,768),127,24,Color("100617ec"))
	if sweater.visible:
		glow(g,shade,sweater.position-Vector2(5,18),341,61,Color("200b18f3"))
		glow(g,shade,sweater.position+Vector2(84,-19),150,17,Color("190816e6"))
	if kitten.visible:
		glow(g,shade,kitten.transform*g.collect.act5.cat.HOME+Vector2(10,58),223,36,Color("1b0819ef"))

func background(g,a):
	if sphere.visible or winter.visible:
		g.draw_rect(g.Rect,INK)
		return
	if a.place==0:
		g.draw_texture_rect(HALL,g.Rect,false)
		g.light(g,Vector2(1497,376),714,Color("ffce65",.23+.04*sin(time*1.5)))
		for i in 78:
			var p = Vector2(571+fposmod(i*371.+time*13.,1127.),fposmod(81.*i-time*20.,729.))
			g.light(g,p,9.,Color("ffec94",.4+.33*cos(i+time)))
	elif a.embrace():
		g.draw_texture_rect(EMBRACE,g.Rect,false)
		g.light(g,Vector2(1211,437),422,Color("ffbb74",.13+.041*sin(time*2.)))
	elif a.place==1:
		g.draw_texture_rect(STORM,g.Rect,false)
		var pulse = fposmod(time,8.7)
		var flash = exp(-abs(pulse-1.3)*10.)+.39*exp(-abs(pulse-1.57)*14.)
		g.light(g,Vector2(1540,267),920,Color("dccaff",flash*.62))
		g.light(g,Vector2(433,227),462,Color("4dffcd",.13+.05*sin(time*2.)))
		for i in 66:
			var v = g.drops[i]
			var p = Vector2(fposmod(v.x-time*29.,1920.),fposmod(v.y+7.*time,531.))
			g.light(g,p,14*v.z,Color("d6faff",.38+.35*sin(time*2.+i)))
	else:g.draw_texture_rect(SNOW,g.Rect,false)

# A violet call travels from Aria to the lyre. The answer folds back over it.
func voices(g,c,a):
	if aria.flute_mix<=0. or !g.lyra.current:return
	var strength = smoothstep(.19,.91,aria.flute_mix)
	var tip = aria.flute_point(Vector2(25,466))
	var mouth = aria.flute_point(Vector2(628,403))
	var lyre = g.lyra.to_global(g.lyra.current.pt(398.,288.))
	var silver = Color("ecfaff")
	var tone = a.phrase()[a.note] if a.playing() else 1
	var gleam = maxf(a.ringing,a.response)
	g.light(c,tip,56.+29.*gleam,Color(silver,strength*(.52+.38*gleam)))
	for i in 3:
		var u = fposmod(time*1.18+i/3.,1.)
		var at = mouth.lerp(tip,u)
		var power = strength*sin(PI*u)*(.18+.81*gleam)
		g.light(c,at,28.,Color(silver,power))
		g.collect.reader.ornament(c,at,Color(silver,power),4.+4.*gleam)
	for k in 2:
		var power = strength*(.34+.63*a.ringing if k==0 else .16+.83*a.response)
		var col = Color("d5a1ff") if k==0 else GOLD
		var points = PackedVector2Array()
		for j in 97:
			var u = j/96.
			var p = tip.lerp(lyre,u)
			p.y += sin(PI*u)*(sin(u*15.-time*3.4+PI*k)*23.-75.-tone*13.)
			points.append(p)
			if j%8==0:g.light(c,p,19.,Color(col,.51*power))
		for width in [15.,6.,2.]:
			c.draw_polyline(points,Color(col,power*1.98/width),width,true)
		var travel = 1.-a.ringing if k==0 else a.response
		var bead = points[roundi(96*travel)]
		g.light(c,bead,56.,Color(col,power))
		g.collect.reader.ornament(c,bead,Color(silver if k==0 else GOLD,power),9.)
	g.light(c,lyre,91.+40.*a.response,Color(GOLD,strength*(.2+.58*a.response)))

func writing(g,c):
	var u = fposmod(time*.137,1.)
	var tip = Vector2(1332.+96.*u,565.+u*9.+3.*sin(67.*u))
	var mint = Color("91ffde")
	g.light(c,tip,95.,Color(mint,.51))
	g.light(c,Vector2(838,261),82.,Color(mint,.42+.09*sin(time*2.)))
	c.draw_set_transform(tip,.48+.04*sin(time*3.))
	for i in 72:
		var v = i/72.
		var p = Vector2(21*v*v,-42.-143*v)
		var w = sin(PI*v)*23.*(.89+.1*sin(i))
		c.draw_line(p,p+Vector2(w,-w*.82),Color("aeefdc"),3.,true)
		c.draw_line(p,p+Vector2(-w*.69,-w*.76),Color("60b7af"),3.,true)
	c.draw_polyline([Vector2.ZERO,Vector2(0,-52),Vector2(4,-112),Vector2(20,-183)],Color("edfff2"),3.,true)
	c.draw_set_transform(Vector2.ZERO)

func rain(g,c):
	for i in 187:
		var v = g.drops[i]
		var u = fposmod(v.y+time*(470.+384.*v.z),853.)
		var p = Vector2(fposmod(v.x-.26*u,1920.),u)
		c.draw_line(p,p+Vector2(-7,24)*v.z,Color("c4eaff",.21*v.z),1.3,true)
		if i<33:
			var phase = fposmod(time*1.4+i*.13,1.)
			c.draw_set_transform(Vector2(v.x,732+v.z*87),0,Vector2(1,.22))
			c.draw_arc(Vector2.ZERO,phase*34,0.,TAU,32,Color("cae8ff",.6*(1.-phase)),2.,true)
			c.draw_set_transform(Vector2.ZERO)

func option(i,paused):
	if paused:return super.option(i,true)
	return Rect2(115,785+i*96,1690,81)

func overlay(g,c,a):
	var d = a.books[g.locale]
	var zh = g.locale=="zh_CN"
	var reader = g.collect.reader
	if a.part=="name":c.draw_rect(g.Rect,Color(INK,.91*smoothstep(0.,1.4,a.age)))
	if a.part in ["storm","lullaby"]:rain(g,c)
	if a.part=="threshold":c.draw_rect(g.Rect,Color(INK,.95*smoothstep(0.,2.,a.age)))
	if a.part in ["duet","answer"]:voices(g,c,a)
	if a.part=="bow" and a.line==1:g.light(c,Vector2(513,663),715,Color("bf85ff",.5+.16*sin(2.*time)))
	if a.part=="journal":writing(g,c)
	if a.hearth():
		for i in 31:
			var u = fposmod(time*(.33+.16*sin(i))+i*.135,1.)
			g.light(c,Vector2(1555+123*cos(7.3*i)+21*sin(i+3.*time),581-226*u),12,Color("ffba51",sin(PI*u)))
		g.light(c,Vector2(952,609),453,Color("ff952f",.105+.024*sin(8.*time)))
	if g.lyra.visible:g.lyra.atmosphere(c)
	c.draw_texture_rect(g.wash,Rect2(0,0,1920,182),false)
	g.nocturne.draw(c,g,g.nocturne.active!=9)
	var title = ("第五幕   /   " if zh else "Act V   /   ")+d.titles[a.place]
	reader.fit(g,c,title,Vector2(75,70),593,g.italic,33,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
	reader.fit(g,c,d.ui.keys,Vector2(1675,67),430,g.small,24,PAPER)
	c.draw_texture_rect(g.floor_wash,Rect2(0,538,1920,542),false)
	if a.choosing():options(g,c,a,d[a.part],false)
	elif a.playing():
		var prompt = d.ui.answer if a.part=="duet" else d.ui.play
		glow(g,c,Vector2(960,802),957,212,Color("0e0926ec"))
		g.text_at(c,a.words(g.locale)+"     %d / %d"%[a.note,a.phrase().size()],744,g.roman,39,GOLD)
		g.text_at(c,d.ui.miss if a.missed>0. else prompt,793,g.italic,28,PAPER)
		strings(g,c,a,d,a.phrase()[a.note])
	else:caption(g,c,a,d,zh)
	if a.paused:
		c.draw_rect(g.Rect,Color("0b081fcc"))
		g.text_at(c,d.ui.pause,421,g.italic,46,GOLD)
		options(g,c,a,d.ui.menu,true)

# Prefer a pause near the middle of a long caption to a dangling word or ellipsis.
func lines(g,text,font,px,zh):
	var rows = g.line_wrap(text,font,px,1410.)
	if rows.size()!=2:return rows
	var best = INF
	var breaks = "。！？；，" if zh else " "
	for i in range(1,text.length()):
		if text[i-1] not in breaks:continue
		var left = text.left(i).strip_edges()
		var right = text.substr(i).strip_edges()
		if right.is_empty() or right[0] in "”」』":continue
		var cost = absf(i*2.-text.length())
		if !zh and i>=2 and text[i-2] in ".?!…":cost -= 16.
		if cost>=best:continue
		if font.get_string_size(left,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>1410.:continue
		if font.get_string_size(right,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>1410.:continue
		rows = [left,right]
		best = cost
	return rows

func caption(g,c,a,d,zh):
	var bits = a.words(g.locale).split("|")
	var font = g.roman if bits.size()>1 else g.italic
	var px = 44 if zh else 40
	var rows = lines(g,bits[-1],font,px,zh)
	var y = 906-(rows.size()-1)*26
	if bits.size()>1:g.collect.reader.fit(g,c,bits[0],Vector2(960,y-59),536,g.small,32,GOLD)
	for row in rows:
		g.text_at(c,row,y+2,font,px,INK)
		g.text_at(c,row,y,font,px,PAPER)
		y += 53
	var key = ("空格" if zh else "Space") if !g.gamepad else "A"
	g.text_at(c,key+"    ·    "+(d.ui.home if a.last_page() else g.d.next),1025,g.italic,26,GOLD)
