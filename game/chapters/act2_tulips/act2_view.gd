extends "res://chapters/chapter_view.gd"
## Desk fragments form the wood, shelf and candle. The two moving paint
## layers sit below the skeleton, so the frost pass sees the whole tableau.
const MINT = Color("a0ffe0")
const VASE = Vector2(1284,491)
const FLOWERS = [
	Vector2(-10,-293),Vector2(-113,-264),Vector2(104,-264),Vector2(-212,-191),
	Vector2(211,-186),Vector2(-111,-175),Vector2(104,-165),
	Vector2(-306,-137),Vector2(310,-128),Vector2(-199,-92),Vector2(204,-88),
	Vector2(0,-191),Vector2(-63,-84),Vector2(52,-78),
	Vector2(-239,-285),Vector2(227,-279),Vector2(-162,-360),Vector2(168,-349),
	Vector2(55,-372),Vector2(-60,-385)
]
var petals: Node2D
var mist: ColorRect
var iron: Node2D
var bloom_count = 0
var time = 0.
var fall = 0.

func setup(g):
	petals = Node2D.new()
	petals.material = ShaderMaterial.new()
	petals.material.shader = preload("res://chapters/act2_tulips/petals.gdshader")
	petals.draw.connect(buds.bind(g.images.keepsake))
	g.add_child(petals)
	mist = ColorRect.new()
	mist.size = g.Rect.size
	mist.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mist.material = ShaderMaterial.new()
	mist.material.shader = preload("res://chapters/act2_tulips/firmament.gdshader")
	g.add_child(mist)
	iron = Node2D.new()
	iron.draw.connect(platform.bind(g))
	g.add_child(iron)

func clear():
	for layer in [petals,mist,iron]:
		layer.hide()
		layer.queue_free()
	petals = null
	mist = null
	iron = null

func animate(a):
	time = a.clock
	petals.visible = a.place==2
	if petals.visible:
		bloom_count = a.blooms
		if a.part=="farewell" and a.choices[1]==0:bloom_count -= 1
		petals.queue_redraw()
	mist.visible = a.part=="abyss"
	iron.visible = mist.visible
	if mist.visible:
		fall = smoothstep(0.,1.15,a.age)
		mist.material.set_shader_parameter("clock",time)
		mist.material.set_shader_parameter("fall",fall)
		iron.queue_redraw()

func background(g,a):
	var drift = 12.*sin(time*.19)
	match a.place:
		0:
			g.full(g,"valley",1.09,Vector2(drift,-26))
			g.draw_texture_rect(g.images.meadow,Rect2(-1480+drift,431,4740,791),false)
			if a.part!="hill":conduit(g,a)
		1:
			street(g,g.images.street,-1140+drift,3120,Color("bb9ece"))
			g.draw_rect(g.Rect,Color("27194969"))
			g.draw_texture_rect(g.images.lamp1,Rect2(1025,56,223,715),false)
			g.light(g,Vector2(1137,218),275,Color("ffae4ea3"))
			glow(g,g,Vector2(1378,760),179,33,Color("1a1239ed"))
			g.draw_set_transform(Vector2(1360,714),-.18,Vector2(.49,.26))
			book(g,false)
			g.draw_set_transform(Vector2.ZERO)
		2:sill(g,a,drift)
		3,4:
			library(g,a,drift)
		5:
			street(g,g.images.street,-25+drift,2770,Color("ffc8bb"))
			g.light(g,Vector2(606,274),687,Color("ffd9a641"))
			icing(g)
	if a.part!="abyss":
		g.Ground.draw(g,g.lyra,g,g.lyra.contacts)
		for i in 67:
			var v = g.drops[i]
			var p = Vector2(fposmod(v.x+time*(63. if a.place==0 else 9.),1920.),v.y+23*sin(time*.64+i))
			g.light(g,p,9*v.z,Color("fff3b6",.46+.23*sin(i+time)))

func conduit(g,a):
	g.draw_rect(g.Rect,Color("19123699" if a.part=="conduit" else "143063c4"))
	var center = Vector2(1355,444)
	var tint = Color("9decff") if a.part=="boundary" else GOLD
	glow(g,g,center,557,585,Color(tint,.41))
	for j in 2:
		g.draw_set_transform(center+Vector2(84*j,0),0.,Vector2(.69,1.))
		for ring in 3:
			g.draw_arc(Vector2.ZERO,302+ring*14,0,TAU,142,[Color("553124"),Color("cc7638"),tint][ring],14-ring*4,true)
		for i in 36:
			var p = Vector2.from_angle(i*TAU/36.)*315.
			g.draw_circle(p,4,GOLD)
		g.draw_set_transform(Vector2.ZERO)
	for j in 7:
		var pts = PackedVector2Array()
		for i in 121:
			var u = i/120.
			pts.append(Vector2(814+1150*u,460+142*sin(8*u+time+j*.42)+29*sin(u*23+time*2.+j)))
		g.draw_polyline(pts,Color(tint,.085),16,true)
		g.draw_polyline(pts,Color(tint,.78),1.7,true)

func icing(g):
	for i in 98:
		var v = g.drops[i]
		var p = Vector2(fposmod(v.x+85*time,1920.),fposmod(v.y+(96.+v.z*106.)*time,1050.))
		g.draw_set_transform(p,time+i)
		var color = Color(["fff3cf","ff8baf","c6fffc","fcd56c"][i%4])
		g.draw_line(Vector2(-9,0),Vector2(9,0),color,5,true)
		if i%4==0:
			for j in 4:g.draw_circle(Vector2(j*3,-j*5),14-j*3,color,true,-1,true)
	g.draw_set_transform(Vector2.ZERO)

func table(g,y):
	g.draw_texture_rect_region(g.images.desk,Rect2(0,y,1920,1080-y),Rect2(0,774,292,163),Color("a67166"))
	g.draw_line(Vector2(0,y),Vector2(1920,y),Color("ffc07b"),3,true)
	glow(g,g,Vector2(1290,y+29),870,176,Color("ff966680"))

func candle(g,p,scale):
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

func sill(g,a,drift):
	g.full(g,"valley",1.18,Vector2(drift,33))
	g.draw_rect(g.Rect,Color("62274285"))
	for x in [43,828,1663]:
		g.draw_texture_rect_region(g.images.desk,Rect2(x,-8,55,639),Rect2(1064,0,44,414),Color("d59987"))
	g.draw_rect(Rect2(0,117,1920,20),Color("4e2529"))
	g.draw_line(Vector2(0,137),Vector2(1920,137),Color("ffd19a"),3)
	g.light(g,Vector2(412,148),749,Color("ffe596",.20+.44*a.warmth))
	g.draw_rect(g.Rect,Color("ff7044",.145*a.warmth))
	table(g,602)
	candle(g,Vector2(1730,677),1.13)
	glow(g,g,Vector2(1357,466),774,578,Color("ff5e6d",.18+.42*a.warmth))
	glow(g,g,VASE,493,547,Color("57153599"))
	for i in bloom_count:
		var p = flower(i)
		var foot = VASE+Vector2(FLOWERS[i].x*.105,54)
		var stem = PackedVector2Array()
		for k in 15:
			var u = k/14.
			stem.append(foot.lerp(p,u)+Vector2(13.*sin(i)*sin(u*PI),0))
		g.draw_polyline(stem,Color("354228"),8,true)
		g.draw_polyline(stem,Color("bfbb57"),2,true)
		g.light(g,p,98,Color("ffbf36",.36+.27*a.warmth))
	for side in [-1,1]:
		for i in 3:
			var stem = VASE+Vector2(14*side,51)
			var tip = stem+Vector2(side*(88+i*90),-217+i*65)
			var edge = PackedVector2Array()
			var vein = PackedVector2Array()
			for j in 21:
				var u = j*.05
				var bend = stem.lerp(tip,u)+Vector2(side*26,37-i*27)*sin(u*PI)
				var normal = (tip-stem).normalized().orthogonal()*sin(PI*u)*(26.+6*sin(u*TAU))
				vein.append(bend)
				edge.append(bend+normal)
				edge.insert(0,bend-normal)
			g.draw_colored_polygon(edge,Color("536330").lerp(Color("748741"),i*.33))
			g.draw_polyline(vein,Color("cac46d"),2,true)
	vase(g)
	if a.part in ["dust","tulipChoice","farewell"]:
		g.draw_rect(g.Rect,Color("56294070"))
		for i in 160:
			var v = g.drops[i]
			g.light(g,Vector2(v.x,fposmod(v.y+v.z*36*time,855.)),v.z*24,Color("ffe8b58a"))

func flower(i):
	return VASE+FLOWERS[i]+Vector2(sin(time*.85+i)*4.,sin(i+time*.54)*2.)

func buds(texture):
	for i in bloom_count:
		var p = flower(i)
		var scale = .91+.067*sin(i*21.)
		petals.draw_set_transform(p,FLOWERS[i].x*.0017+.19*sin(i*7.),Vector2(scale,scale))
		petals.draw_texture_rect_region(texture,Rect2(-50,-52,100,104),Rect2(1175,21,326,304))
	petals.draw_set_transform(Vector2.ZERO)

func vase(g):
	glow(g,g,VASE+Vector2(0,216),213,37,Color("210f29d9"))
	g.draw_set_transform(VASE)
	# Joined horizontal washes give the enamel a curved shoulder and a foot.
	var rim = PackedVector2Array()
	var stops = [0.,.09,.23,.42,.68,.89,1.]
	var tones = ["274859","479795","daf6cf","72c3ac","328487","285263","f4c781"]
	for j in 51:
		var y = j*4.
		var w = 58.-16.*sin(y*.054)+35.*sin(PI*j/50.)
		rim.append(Vector2(w,y))
		if j==0:continue
		var prev = rim[j-1]
		for k in 6:
			var l = stops[k]*2.-1.
			var r = stops[k+1]*2.-1.
			var shade = .86+.08*sin(y*1.73)+.06*cos(y*.045)
			var left = Color(tones[k])*Color(shade,shade,shade,.95)
			var right = Color(tones[k+1])*Color(shade,shade,shade,.95)
			g.draw_polygon([Vector2(prev.x*l,y-4),Vector2(prev.x*r,y-4),Vector2(w*r,y),Vector2(w*l,y)],[left,right,right,left])
	for side in [-1,1]:
		g.draw_set_transform(VASE,0,Vector2(side,1))
		g.draw_polyline(rim,GOLD,2,true)
	for y in [0,9,182,200]:
		var w = rim[roundi(y*.25)].x
		g.draw_line(Vector2(-w,y),Vector2(w,y),GOLD,4,true)
	for i in 7:
		var p = Vector2((i-3)*29,110+12*cos(i*PI))
		g.collect.reader.ornament(g,p,GOLD,8 if i!=3 else 19)
	g.draw_set_transform(Vector2.ZERO)

func library(g,a,drift):
	g.draw_texture_rect_region(g.images.desk,Rect2(-22+drift,0,1964,1080),Rect2(1083,0,585,394),Color("bb937e"))
	g.draw_rect(g.Rect,Color("21112ca6"))
	table(g,624)
	candle(g,Vector2(897,669),1.02)
	glow(g,g,Vector2(1140,407),832,618,Color("eb884258"))
	if a.part in ["frame","frameEcho"]:
		photograph(g)
	elif a.place==3:
		g.draw_set_transform(Vector2(1360,428),-.067)
		book(g,true)
		g.draw_set_transform(Vector2.ZERO)
	else:
		g.draw_rect(g.Rect,Color("1413298a"))

func photograph(g):
	glow(g,g,Vector2(1354,686),512,52,Color("200e20ed"))
	g.draw_set_transform(Vector2(1350,423),.026)
	var outer = Rect2(-392,-246,784,492)
	g.draw_texture_rect_region(g.images.desk,outer,Rect2(15,773,268,164),Color("b66a39"))
	for i in [0,6,22,31,39]:
		g.draw_rect(outer.grow(-i),GOLD if i in [6,31] else Color("582224"),false,4,true)
	for x in [-1,1]:
		for y in [-1,1]:
			g.collect.reader.ornament(g,Vector2(x*374,y*228),GOLD,11)
	var paper = outer.grow(-42)
	g.draw_rect(paper,Color("f5d6a5"))
	var photo = paper.grow(-16)
	g.draw_texture_rect_region(g.images.valley,photo,Rect2(479,532,692,392),Color("c49472"))
	g.draw_rect(photo,Color("ffe1ad52"))
	# The photograph is deliberately composed for three sitters. The third
	# impression in the grass is still there, beside the sitters.
	for i in 3:
		glow(g,g,Vector2(-218+i*217,148),115,16,Color("5325339c"))
	var friends = [preload("res://art/cast/folio.png"),preload("res://art/cast/honeycomb.png")]
	for i in 2:
		var scale = Vector2(1 if i==0 else -1,1)
		g.draw_set_transform(Vector2(1350,423)+Vector2(-215+i*212,8).rotated(.026),.026,scale)
		g.draw_texture_rect(friends[i],Rect2(-122,-150,244,296),false,Color("ffdeb4"))
	g.draw_set_transform(Vector2(1350,423),.026)
	g.draw_rect(photo,Color("ffca8130"))
	g.draw_rect(photo,Color("823e26"),false,3,true)
	for j in 2:
		var x = 93.+j*78.
		var w = 66. if !j else 12.
		g.draw_colored_polygon([Vector2(x,-186),Vector2(x+w,-186),Vector2(x+w-208,186),Vector2(x-208,186)],Color("fff6df29"))
	for x in [-1,1]:
		for y in [-1,1]:
			var p = Vector2(x*334,y*188)
			g.draw_colored_polygon([p,p-Vector2(x*42,0),p-Vector2(0,y*42)],Color("5c3641"))
	g.draw_set_transform(Vector2.ZERO)
	g.light(g,Vector2(1044,341),295,Color("ffce7a44"))

func book(g,lunar):
	var cover = Rect2(-201,-240,402,480)
	g.draw_rect(Rect2(-194,-233,399,482),Color("ddbc80"))
	g.draw_texture_rect_region(g.images.desk,cover,Rect2(19,787,242,139),Color("724095" if lunar else "438f99"))
	g.draw_rect(cover,Color("260f30a3" if lunar else "17243776"))
	for i in [8,22,33]:
		g.draw_rect(cover.grow(-i),GOLD,false,2,true)
	for y in [-183,-161,161,183]:
		g.draw_line(Vector2(-200,y),Vector2(-169,y),GOLD,6,true)
	for i in 17:
		var p = Vector2.from_angle(TAU*i/17.)*128
		g.collect.reader.ornament(g,p,GOLD,7)
	if !lunar:
		g.collect.reader.ornament(g,Vector2.ZERO,GOLD,86)
		return
	var crescent = PackedVector2Array()
	for j in 65:
		var u = j/64.
		crescent.append(Vector2.from_angle(.24+4.23*u)*81.)
	for j in range(1,48):
		var u = j/48.
		crescent.append(Vector2(30,-30)+Vector2.from_angle(3.93-3.15*u)*69.)
	g.draw_colored_polygon(crescent,GOLD)
	g.collect.reader.ornament(g,Vector2(37,-12),Color("b197fa"),31)

func platform(g):
	var p = Vector2(960,651+156*(1.-fall))
	var tint = Color.WHITE
	tint.a = fall
	iron.modulate = tint
	for side in [-1,1]:
		var end = Vector2(960+side*698,545)
		var pts = PackedVector2Array([Vector2(960+side*806,-4)])
		for j in range(1,26):
			var v = g.drops[j+46*side+48]
			pts.append(end+Vector2((v.z-.65)*104+side*(25-j)*4.,(j-25)*21.))
		var flash = .37+.55*pow(.5+.5*sin(time*2.7+side),7.)
		for width in [23,7,2]:
			iron.draw_polyline(pts,Color("bdfff3",flash*2./width),width,true)
		for j in [8,13,19]:
			var joint = pts[j]
			iron.draw_polyline([joint,joint+Vector2(48*side,38),joint+Vector2(33*side,47),joint+Vector2(110*side,97)],Color(MINT,flash*.72),1.5,true)
	for i in 23:
		iron.draw_set_transform(p+Vector2(0,22-i),0,Vector2(1,.156))
		iron.draw_circle(Vector2.ZERO,636,Color("764433" if i%6==0 else "2b1720"),true,-1,true)
	iron.draw_set_transform(p,0,Vector2(1,.156))
	iron.draw_circle(Vector2.ZERO,636,Color("421f22"),true,-1,true)
	for i in 32:
		var pts = PackedVector2Array()
		for j in [0,1,2]:
			pts.append(Vector2.from_angle((i+j*.5)*TAU/32.)*632)
		for j in [2,1,0]:
			pts.append(Vector2.from_angle((i+j*.5)*TAU/32.)*378)
		iron.draw_colored_polygon(pts,Color("85452f").lerp(Color("24383d"),.43+.39*sin(i*17.)))
		iron.draw_line(pts[0],pts[-1],Color("291b22"),4)
	for r in [363,378,581,630]:
		iron.draw_arc(Vector2.ZERO,r,0,TAU,160,Color("d78350"),5,true)
	iron.draw_set_transform(Vector2.ZERO)
	for i in 48:
		var rivet = p+Vector2.from_angle(TAU*i/48.)*Vector2(603,94)
		iron.draw_circle(rivet,6,Color("251727"))
		iron.draw_circle(rivet-Vector2(0,2),4,Color("bd8151"))
	for i in 110:
		var v = g.drops[i]
		var pos = Vector2(v.x,fposmod(v.y-time*(19.+v.z*18.),760.))
		g.light(iron,pos,15*v.z,Color(MINT,.46))
		iron.draw_circle(pos,1.8*v.z,MINT)
	glow(g,iron,p,461,88,Color("52fcb790"))

func shield(g,c,a):
	var center = Vector2(960,654)
	var r = 530.+4*sin(time*1.6)
	glow(g,c,center-Vector2(0,211),611,437,Color("48ffbb30"))
	for j in 3:
		var radius = r+j*9
		c.draw_arc(center,radius,PI,TAU,160,Color(MINT,.085),22,true)
		c.draw_arc(center,radius,PI,TAU,160,Color(MINT,.88 if j==1 else .35),2,true)
	c.draw_set_transform(center,0.,Vector2(1,.12))
	c.draw_arc(Vector2.ZERO,r+9,0,PI,160,MINT,4,true)
	c.draw_set_transform(Vector2.ZERO)
	for i in 55:
		var p = center+Vector2.from_angle(PI+i*PI/54.)*(r+9)
		g.collect.reader.ornament(c,p,Color(MINT,.7+.27*sin(time+i)),9 if i%6==0 else 3)
	for i in 4:
		var p = center+Vector2.from_angle(PI+[.06,.77,2.37,PI-.06][i])*(r+9)
		var tint = Color(JEWELS[i])
		g.light(c,p,91+9*sin(time*3+i),Color(MINT,.84))
		var corners = [Vector2(0,-50),Vector2(31,-11),Vector2(24,24),Vector2(0,51),Vector2(-28,17),Vector2(-33,-15)]
		for j in 6:
			var start = p+corners[j]
			var end = p+corners[(j+1)%6]
			c.draw_polygon([start,end,p+Vector2(-8,-9)],[tint.darkened(.45),tint,MINT])
			c.draw_line(start,end,PAPER,1.8,true)
		g.collect.reader.ornament(c,p-Vector2(6,8),PAPER,11)

func overlay(g,c,a):
	var d = a.books[g.locale]
	var zh = g.locale=="zh_CN"
	var reader = g.collect.reader
	if a.blind():
		darkness(g,c,a)
	else:
		if a.shielded():shield(g,c,a)
		if a.part=="lucid":c.draw_rect(g.Rect,Color("fff5ce",.51*exp(-a.age*3.6)))
		if a.frost_level>.25:ice(g,c,a.frost_level)
		c.draw_texture_rect(g.wash,Rect2(0,0,1920,188),false)
		g.nocturne.draw(c,g)
		var title = ("第二幕   /   " if zh else "Act II   /   ")+d.titles[a.place]
		reader.fit(g,c,title,Vector2(75,70),593,g.italic,33,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
		reader.fit(g,c,d.ui.keys,Vector2(1675,67),430,g.small,24,PAPER)
		c.draw_texture_rect(g.floor_wash,Rect2(0,510,1920,570),false)
		if a.choosing():options(g,c,a,d[a.part],false)
		elif a.part in ["sonata","elegy"]:music(g,c,a,d,zh)
		else:caption(g,c,a,d,zh)
	if a.paused:
		c.draw_rect(g.Rect,Color("0b081fcc"))
		g.text_at(c,d.ui.pause,421,g.italic,46,GOLD)
		options(g,c,a,d.ui.menu,true)

func caption(g,c,a,d,zh):
	var bits = a.words(g.locale).split("|")
	var font = g.roman if bits.size()>1 else g.italic
	var size = 44 if zh else 40
	var rows = g.line_wrap(bits[-1],font,size,1410.)
	var y = 906-(rows.size()-1)*26
	var key = ("空格" if zh else "Space") if !g.gamepad else "A"
	var tip = key+"    ·    "+(d.ui.home if a.last_page() else g.d.next)
	if a.part=="mornings":
		g.text_at(c,d.ui.morning % a.DAYS[a.note],y-68,g.roman,34,GOLD)
		tip = d.ui.accept % (a.phrase()[a.note]+1)
		if a.missed>0.:tip = d.ui.miss+"    ·    "+tip
	elif bits.size()>1:
		g.collect.reader.fit(g,c,bits[0],Vector2(960,y-66),536,g.small,32,GOLD)
	if a.part in ["mornings","bouquet"]:
		glow(g,c,Vector2(1284,740),230,65,Color("291123d9"))
		g.text_at(c,d.ui.count % a.blooms,750,g.italic,29,GOLD,1284,430)
	for row in rows:
		g.text_at(c,row,y+2,font,size,INK)
		g.text_at(c,row,y,font,size,PAPER)
		y += 53
	g.text_at(c,tip,1025,g.italic,26,GOLD)

func music(g,c,a,d,zh):
	var idx = 3 if a.part=="sonata" else 6
	var entry = g.nocturne.MOVEMENTS[idx]
	var title = g.nocturne.NUMERALS[idx]+"    ·    "+(entry.zh if zh else entry.en)
	var tip = d.ui.dark if idx==3 else d.ui.play
	glow(g,c,Vector2(960,801),935,220,Color("100924df"))
	g.text_at(c,title+"     "+str(a.note)+" / 5",744,g.roman,39,GOLD)
	g.text_at(c,d.ui.miss if a.missed>0. else tip,793,g.italic,28,PAPER)
	strings(g,c,a,d,a.phrase()[a.note])

func darkness(g,c,a):
	# The usual title, grade, banner and controls all disappear. The faint
	# ringing string still occupies exactly the same clickable area.
	c.draw_rect(g.Rect,Color("030308"))
	var n = a.phrase()[a.note]
	var accent = Color("c4c2db")
	var origin = string_box(n).get_center()
	for i in 5:
		var p = string_box(i).get_center()
		var lit = i==n
		var strength = (.56+.26*a.ringing) if lit else .145
		var wave = 8.*sin(time*41)*g.pulse[i]
		c.draw_polyline([p-Vector2(0,96),p+Vector2(wave,0),p+Vector2(0,96)],Color(accent,strength),2. if lit else 1.,true)
		glow(g,c,p,23,109,Color(accent,strength*.38))
		g.collect.reader.ornament(c,p,Color(accent,strength),14 if lit else 5)
		if g.gamepad and a.cursor==i:c.draw_circle(p,22,Color(accent,.48),false,1.5,true)
	for j in 5:
		var u = fposmod(time*.41+j*.2,1.)
		var alpha = (.27+.14*a.ringing)*sin(u*PI)
		c.draw_arc(origin,31+u*646,PI,TAU,144,Color(accent,alpha*.23),7,true)
		c.draw_arc(origin,31+u*646,PI,TAU,144,Color(accent,alpha),1.4,true)
	# Countable glints also identify the cue without audio.
	for j in n+1:
		var p = origin+Vector2(0,-135.-j*24.)
		g.light(c,p,13,Color(accent,.3))
		g.collect.reader.ornament(c,p,Color(accent,.76),6)
