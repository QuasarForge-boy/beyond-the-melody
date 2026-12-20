extends RefCounted
## Shared page furniture and five-string keyboard. Hit regions use canvas coordinates.
const GOLD = Color("ffdf96")
const PAPER = Color("fff7e6")
const INK = Color("100d24")
const REPLAY = Rect2(1450,929,300,77)
const JEWELS = ["8ba5ff","d391ff","6eebdc","ffa4a7"]
const PANEL = Color("100d26cf")

func option(i,paused):
	if paused:return Rect2(598,477+i*88,724,76)
	return Rect2(280,785+i*96,1360,81)

func string_box(i):
	return Rect2(520+i*176,815,176,194)

func glow(g,c,p,w,h,col):
	c.draw_texture_rect(g.halo,Rect2(p-Vector2(w,h),Vector2(2*w,2*h)),false,col)

func street(g,texture,x,width,tint):
	# Register the pavement with the hoof line. Only the foreground cobbles
	# extend below the captions, keeping the whole painted skyline in view.
	var size = texture.get_size()
	var curb = roundf(size.y*.79)
	g.draw_texture_rect_region(texture,Rect2(x,-30,width,758),Rect2(0,0,size.x,curb),tint)
	g.draw_texture_rect_region(texture,Rect2(x,728,width,352),Rect2(0,curb,size.x,size.y-curb),tint)

func options(g,c,a,labels,paused):
	for i in 2:
		var r = option(i,paused)
		var current = i==(a.menu if paused else a.cursor)
		var color = GOLD if current or r.has_point(g.mouse) else PAPER
		c.draw_rect(r,PANEL)
		c.draw_rect(r,Color(color,.78 if current else .27),false,1.6,true)
		g.collect.reader.fit(g,c,str(i+1)+"    ·    "+labels[i],r.get_center()+Vector2(0,13),r.size.x-76,g.italic,35,color)
		if current:g.collect.reader.ornament(c,r.position+Vector2(22,40),GOLD,8)

func strings(g,c,a,d,n):
	var reader = g.collect.reader
	for y in [826,963]:
		c.draw_line(Vector2(509,y),Vector2(1411,y),Color("dbb379"),2,true)
		for x in [507,1413]:reader.ornament(c,Vector2(x,y),GOLD,7)
	for i in 5:
		var p = string_box(i).get_center()
		var expected = i==n
		var color = GOLD if expected else Color("e1e1fa")
		if expected or g.pulse[i]>0.:
			glow(g,c,p,96,157,Color("ffb535",(.43 if expected else 0.)+.53*g.pulse[i]))
		var wave = 7.*sin(a.clock*64)*g.pulse[i]
		c.draw_polyline([Vector2(p.x,826),Vector2(p.x+wave,890),Vector2(p.x,963)],color,4. if expected else 2.,true)
		c.draw_circle(Vector2(p.x,892),30,INK)
		c.draw_circle(Vector2(p.x,892),30,color,false,2.,true)
		reader.fit(g,c,str(i+1),Vector2(p.x,904),48,g.roman,35,color)
		reader.fit(g,c,"ASDFG"[i],Vector2(p.x,1007),65,g.small,26,color)
		if a.cursor==i and g.gamepad:reader.ornament(c,Vector2(p.x,1032),GOLD,8)
	reader.fit(g,c,d.ui.replay,REPLAY.get_center()+Vector2(0,10),280,g.italic,27,GOLD)

# Dendrites grow inward from the frosted edges, outside the score and caption.
func ice(g,c,chill):
	var u = smoothstep(.13,.99,chill)
	if u<.01:return
	for side in [-1,1]:
		for i in 29:
			var v = g.drops[i]
			var root = Vector2(960+side*969,i*39+v.z*19)
			var stem = Vector2(-side,0).rotated(.81*sin(i*27.1))*u*(46.+147.*v.z)
			var hue = Color("e3faff",u*(.19+.32*v.z))
			c.draw_line(root,root+stem,hue,2.2,true)
			for j in 5:
				var joint = root+stem*(.21+.14*j)
				for k in [-1,1]:
					var twig = stem.rotated(PI/3*k)*(.31-.044*j)
					c.draw_line(joint,joint+twig,hue,1.4,true)
					c.draw_line(joint+twig*.55,joint+twig*.55+stem*.073,hue,1.,true)
			g.light(c,root+stem,14,Color("ddfaff",.39*u))

func table(g,y):
	g.draw_texture_rect_region(g.images.desk,Rect2(0,y,1920,1080-y),Rect2(0,774,292,163),Color("a67166"))
	g.draw_line(Vector2(0,y),Vector2(1920,y),Color("ffc07b"),3,true)
	glow(g,g,Vector2(1290,y+29),870,176,Color("ff966680"))

func candle(g,p,scale,time):
	# Trace the existing wax, drips and brass socket in source coordinates.
	# The wick and moving flame remain independent of the painted silhouette.
	var outline = PackedVector2Array([
		Vector2(1219,338),Vector2(1228,328),Vector2(1250,331),Vector2(1286,323),
		Vector2(1296,329),Vector2(1297,365),Vector2(1302,386),Vector2(1294,391),
		Vector2(1292,422),Vector2(1296,443),Vector2(1308,450),Vector2(1288,462),
		Vector2(1287,487),Vector2(1276,496),Vector2(1279,518),Vector2(1290,529),
		Vector2(1343,538),Vector2(1330,550),Vector2(1285,561),Vector2(1241,559),
		Vector2(1216,545),Vector2(1211,531),Vector2(1244,527),Vector2(1250,498),
		Vector2(1238,486),Vector2(1236,460),Vector2(1226,456),Vector2(1223,474),
		Vector2(1218,455),Vector2(1211,448),Vector2(1226,441),Vector2(1224,424),
		Vector2(1218,423),Vector2(1224,398),Vector2(1216,394),Vector2(1224,366)
	])
	var uv = PackedVector2Array()
	for v in outline:uv.append(v/g.images.desk.get_size())
	glow(g,g,p,130,23,Color("321120cc"))
	g.draw_set_transform(p-Vector2(1261,558)*scale,0.,Vector2.ONE*scale)
	g.draw_polygon(outline,[Color("ffd4bc")],uv,g.images.desk)
	g.draw_line(Vector2(1259,333),Vector2(1259,308),INK,4,true)
	var flame = Vector2(1259,301)
	var lean = 5*sin(time*4.9)+2*sin(time*8.)
	for i in 28:
		var u = i/28.
		var tip = flame+Vector2(lean*u,12-57*u)
		g.draw_circle(tip,12*(1.-u*u),Color("fff1ab").lerp(Color("ffac45"),u),true,-1,true)
	g.draw_set_transform(Vector2.ZERO)
	flame = p+Vector2(-2,-264)*scale
	g.light(g,flame,scale*(237+11*sin(time*7.)),Color("ff5c559f"))
	g.light(g,flame,scale*73,Color("ffe580cc"))
	glow(g,g,flame+Vector2(0,3),13*scale,33*scale,Color("fffdeb"))

# A chapter owns its guests for one visit. Stage positions are in canvas pixels.
const CAST_RIG = preload("res://chapters/act4_discord/guest_rig.gd")
var cast = {}

func invite(g,id,texture,at,height,lamp,wet=0.):
	var guest = CAST_RIG.new()
	g.add_child(guest)
	guest.z_index = 2
	guest.hide()
	guest.bind_art(id,texture,height)
	guest.position = at
	guest.light_stage(g.halo,lamp,wet)
	cast[id] = guest

func feature(id,clock,accent=0.):
	for guest in cast.values():
		guest.visible = guest.role==id
		if guest.visible:guest.pose(clock,accent)

func clear_cast():
	for guest in cast.values():
		guest.hide()
		guest.queue_free()
	cast.clear()
