extends "res://chapters/chapter_view.gd"
## The distant storm is distorted independently of the actors and type.
const Guest = preload("res://chapters/act4_discord/guest_rig.gd")
const ARIA = preload("res://art/act4/aria.png")
const HOST = preload("res://art/act4/discord.png")
const CHILD = preload("res://art/act4/filly.png")
const TOWN = preload("res://art/act4/escher_town.png")
const DUSK = preload("res://art/act4/dusk.png")
const HEARTH = preload("res://art/act4/hearth.png")
const STATION = preload("res://art/act4/station.png")
const ALLEY = preload("res://art/act4/alley.png")
const WEDDING = preload("res://art/act4/wedding.png")
const MINT = Color("8affca")
const IRON = preload("res://art/act4/iron.png")
var layers = []
var aria
var host
var filly
var mist
var iron
var chaos
var shadows
var frost
var steam
var kitten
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
	mist = layer(g,TextureRect.new(),0,preload("res://chapters/act4_discord/dark_water.gdshader"))
	mist.texture = IRON
	iron = layer(g,Node2D.new(),1)
	iron.draw.connect(ironwork.bind(g))
	chaos = layer(g,TextureRect.new(),0,preload("res://chapters/act4_discord/chaos_warp.gdshader"))
	chaos.texture = TOWN
	shadows = layer(g,Node2D.new(),1)
	shadows.draw.connect(on_paving.bind(g))
	frost = layer(g,ColorRect.new(),5,preload("res://chapters/act4_discord/sunlit_frost.gdshader"))
	steam = layer(g,ColorRect.new(),4,preload("res://chapters/act4_discord/steam.gdshader"))
	aria = layer(g,Guest.new(),2)
	aria.bind_art("aria",ARIA,641.)
	aria.position = Vector2(1210,699)
	aria.light_stage(g.halo,Vector3(867,312,.28),.68)
	aria.modulate = Color("e0daff")
	host = layer(g,Guest.new(),2)
	host.bind_art("host",HOST,663.)
	host.light_stage(g.halo,Vector3(1039,423,.37),.86)
	invite(g,"twilight",preload("res://art/cast_canon/twilight.png"),Vector2(1390,744),665.,Vector3(733,192,.87),.22)
	host.position = Vector2(1474,746)
	filly = layer(g,Guest.new(),2)
	filly.bind_art("filly",CHILD,253.)
	filly.modulate = Color("d3deff")
	kitten = layer(g,Node2D.new(),4)
	kitten.draw.connect(g.collect.act4.cat.draw.bind(kitten,g,false))

func clear():
	clear_cast()
	for node in layers:
		node.hide()
		node.queue_free()
	layers.clear()
	aria = null
	host = null
	filly = null
	kitten = null
	iron = null
	mist = null
	chaos = null
	shadows = null
	frost = null
	steam = null

func animate(a):
	time = a.clock
	feature("twilight" if a.sunlit() else "",time,.5+.33*a.warmth)
	mist.visible = a.place==0
	iron.visible = mist.visible
	if iron.visible:iron.queue_redraw()
	aria.visible = a.place==0 and a.part!="descent"
	if aria.visible:aria.pose(time,.5+.5*sin(time*2.))
	chaos.visible = a.place==2
	host.visible = a.part=="obelisk"
	filly.visible = a.place==2 and (!host.visible or a.line==0)
	shadows.visible = chaos.visible
	if chaos.visible:
		chaos.material.set_shader_parameter("impulse",a.ringing)
		host.pose(time,1. if a.line in [2,4] else 0.)
		var lift = absf(sin(a.steps*PI))
		filly.position = Vector2(1368-213*a.steps,711-20*lift)
		shadows.queue_redraw()
		filly.pose(time,lift)
	frost.visible = a.sunlit()
	if frost.visible:
		frost.material.set_shader_parameter("chill",a.frost)
		frost.material.set_shader_parameter("thaw",a.warmth)
	steam.visible = a.part=="station"
	kitten.visible = a.hearth()
	if kitten.visible:
		var at = Vector2(1058,711)
		if a.cat.state=="nuzzle":at.x -= 129*smoothstep(0.,1.3,a.cat.age)
		var scale = Vector2(-1.06,1.06)
		kitten.transform = Transform2D(0.,scale,0.,at-a.cat.HOME*scale)
		kitten.queue_redraw()
	for plane in [mist,chaos,frost,steam]:
		if plane.visible:plane.material.set_shader_parameter("clock",time)

func on_paving(g):
	g.Ground.draw(shadows,g.lyra,g,g.lyra.contacts)
	if filly.visible:
		var p = Vector2(filly.position.x,701)
		glow(g,shadows,p,135,23,Color("091422d9"))
		for dx in [-38,14,56]:glow(g,shadows,p+Vector2(dx,0),32,7,Color("080e24e5"))

func ironwork(g):
	g.Ground.draw(iron,g.lyra,g,g.lyra.contacts)
	for i in 95:
		var v = g.drops[i]
		var p = Vector2(v.x+19.*sin(i+time*.6),fposmod(v.y-time*(18.+13*v.z),756.))
		g.light(iron,p,11*v.z,Color(MINT,.26+.19*sin(time+i)))
		iron.draw_circle(p,1.32*v.z,Color(MINT,.67),true,-1,true)
	glow(g,iron,Vector2(1320,348),475,501,Color("69429375"))
	glow(g,iron,Vector2(514,682),205,29,Color("081331dc"))

func background(g,a):
	if a.place==0 or a.place==2:
		g.draw_rect(g.Rect,INK)
		return
	if a.hearth():
		g.draw_texture_rect(HEARTH,g.Rect,false)
		var shimmer = .38+.045*sin(time*8.2)+.04*sin(time*11.)
		g.light(g,Vector2(1579,524),520,Color("ff9727",shimmer))
		for p in [Vector2(654,247),Vector2(694,285),Vector2(1601,47)]:
			g.light(g,p,89,Color("ffcf57",shimmer))
		for i in 27:
			var u = fposmod(i*.134+time*(.35+.16*sin(i*7.)),1.)
			var p = Vector2(1585+104*cos(i*1.8)+26*sin(time*4.+i),573-214*u)
			g.light(g,p,13,Color("ffac45",sin(PI*u)))
		glow(g,g,kitten.transform*a.cat.HOME+Vector2(30,56),227,37,Color("170922e6"))
	elif a.part=="station":
		plate(g,STATION)
	elif a.sunlit():
		street(g,g.images.street,0.,2850,Color("fff3cd"))
		g.light(g,Vector2(696,151),841,Color("ffd249a1"))
	elif a.place==3:
		plate(g,WEDDING)
		g.light(g,Vector2(1530,416),551,Color("ffb64e",.21+.046*sin(3.*time)))
	elif a.part=="dusk":
		plate(g,DUSK)
		g.light(g,Vector2(620,326),539,Color("ffb060",.26+.032*sin(time*1.4)))
		for i in 38:
			var v = g.drops[i]
			var point = Vector2(v.x+24*sin(i+time),fposmod(v.y-time*18*v.z,756.))
			g.light(g,point,12*v.z,Color("ffc25d",.33+.24*sin(time*2.+i)))
	else:
		plate(g,ALLEY)
		g.light(g,Vector2(1491,320),556,Color("ffbe61",.17+.06*sin(time*2.1)))
	g.Ground.draw(g,g.lyra,g,g.lyra.contacts)

func plate(g,tex):
	g.draw_texture_rect(tex,Rect2(-12.+10.*sin(time*.127),-6.,1944,1094),false)

func shield(g,c,a):
	var center = Vector2(534,683)
	var radius = 379.+4.*sin(time*1.31)
	glow(g,c,center-Vector2(0,227),462,394,Color("34ffbd21"))
	var pts = PackedVector2Array()
	for i in 121:
		var angle = PI+PI*i/120.
		var p = center+Vector2.from_angle(angle)*Vector2(radius,545.)
		pts.append(p)
		if i%4==0:g.collect.reader.ornament(c,p,MINT,3.+2.*sin(i+time))
	for width in [28.,10.,2.]:
		c.draw_polyline(pts,Color(MINT,1.6/width),width,true)
	for i in 4:
		var p = pts[[3,34,86,117][i]]
		var hue = Color(JEWELS[i])
		g.light(c,p,92+12*sin(time*3+i),Color(MINT,.8))
		for j in 6:
			var step = Vector2(22,39)
			c.draw_polygon([p,p+Vector2.from_angle(PI/2.+j*PI/3.)*step,p+Vector2.from_angle(PI/2.+(j+1)*PI/3.)*step],[PAPER,hue,hue.darkened(.58)])
		g.collect.reader.ornament(c,p,PAPER,8)
	for i in 5:
		var origin = Vector2(534+(i-2)*54,671)
		var col = GOLD if a.part=="refusal" or i<a.note else MINT
		g.collect.reader.ornament(c,origin,col,9)
		g.light(c,origin,39,Color(col,.58))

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

func leaves(g,c):
	for i in 35:
		var v = g.drops[i]
		var pos = Vector2(fposmod(v.x+57*time+56*sin(i+time*1.3),1920.),fposmod(v.y+time*62.*v.z,825.))
		c.draw_set_transform(pos,time*.94+i,Vector2(v.z,v.z*(.61+.36*sin(time+i))))
		c.draw_colored_polygon([Vector2(-17,0),Vector2(-5,-7),Vector2(3,-6),Vector2(17,0),Vector2(1,6),Vector2(-8,5)],Color(["d9803e","eeae41","b14522"][i%3]))
		c.draw_line(Vector2(-21,0),Vector2(8,0),Color("7d331a"),1.2,true)
	c.draw_set_transform(Vector2.ZERO)

func earmuffs(g,c):
	# The wool pad follows the hood's animated ear joint.
	var rig = g.lyra.current
	if g.lyra.pose!="boundary_cold_shiver":return
	c.draw_set_transform_matrix(rig.bone.ear.global_transform)
	# Short curved headband, tucked under the hood seam.
	var band = PackedVector2Array()
	for i in 21:
		var u = i/20.
		band.append(Vector2(-1.+46*u,-15.-24.*sin(u*PI*.59)))
	for pair in [[8.,Color("542839")],[6.,Color("9b4541")],[2.,Color("edab71")]]:
		c.draw_polyline(band,pair[1],pair[0],true)
	for i in 13:
		var p = Vector2(0,2)+Vector2.from_angle(TAU*i/13.)*16.
		c.draw_circle(p,10.,Color("8f3e38"),true,-1,true)
	for i in 18:
		var r = 23.-i
		c.draw_circle(Vector2(i*.21,2.-i*.32),r,Color("a85143").lerp(Color("ffdbac"),i/20.),true,-1,true)
	for j in 84:
		var angle = j*2.4
		var p = Vector2.from_angle(angle)*sqrt(j)*2.6
		c.draw_arc(p,3.,angle,angle+2.,7,Color("fff1bf81"),.88,true)
	c.draw_set_transform(Vector2.ZERO)

func option(i,paused):
	if paused:return super.option(i,true)
	return Rect2(115,785+i*96,1690,81)

func overlay(g,c,a):
	var d = a.books[g.locale]
	var zh = g.locale=="zh_CN"
	var reader = g.collect.reader
	if a.place==0:shield(g,c,a)
	if a.place==2 or (a.place==1 and a.part!="dusk"):rain(g,c)
	if a.part=="station":earmuffs(g,c)
	if a.part=="station" or (a.place==3 and !a.sunlit()):leaves(g,c)
	if a.sunlit():ice(g,c,a.frost)
	g.lyra.atmosphere(c)
	c.draw_texture_rect(g.wash,Rect2(0,0,1920,184),false)
	if a.sunlit() or a.part=="station":c.draw_texture_rect(g.wash,Rect2(0,0,1920,193),false)
	g.nocturne.draw(c,g)
	var title = ("第四幕   /   " if zh else "Act IV   /   ")+d.titles[a.place]
	reader.fit(g,c,title,Vector2(75,70),593,g.italic,33,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
	reader.fit(g,c,d.ui.keys,Vector2(1675,67),430,g.small,24,PAPER)
	c.draw_texture_rect(g.floor_wash,Rect2(0,513,1920,567),false)
	if a.choosing():options(g,c,a,d[a.part],false)
	elif a.playing():
		var heading = a.words(g.locale) if a.part=="rescue" else d.ui[a.part]
		var prompt = d.ui.guide if a.part=="rescue" else d.ui.play
		if a.missed>0.:prompt = d.ui.miss
		if a.part=="requiem" and a.note>=3:heading = d.ui.slip
		glow(g,c,Vector2(960,802),957,212,Color("0e0926ec"))
		g.text_at(c,heading+"     %d / %d"%[a.note,a.phrase().size()],744,g.roman,39,GOLD)
		g.text_at(c,prompt,793,g.italic,28,PAPER)
		strings(g,c,a,d,a.phrase()[a.note])
	else:g.collect.act3.view.caption(g,c,a,d,zh)
	if a.paused:
		c.draw_rect(g.Rect,Color("0b081fcc"))
		g.text_at(c,d.ui.pause,421,g.italic,46,GOLD)
		options(g,c,a,d.ui.menu,true)
