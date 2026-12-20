extends "res://chapters/chapter_view.gd"
## The parchment and distant script sit behind the articulated actor. The
## returning halves of the orbits are painted on the near side of the stage.
const BLUE = Color("83deff")
const VIOLET = Color("d397ff")
const ROSE = Color("ff68d2")
const SKY = Vector2(960,383)
const LEAF = Rect2(850,100,600,650)
const PORTRAIT = preload("res://art/cast/honeycomb.png")
const PLAYERS = [preload("res://art/cast/folio.png"), PORTRAIT, preload("res://art/cast/umber.png"), preload("res://art/cast/stitch.png")]
var aura: ColorRect
var flame: ColorRect
var kitten: Node2D
var ink: Node2D
var time = 0.

func paint_layer(g,layer,shader):
	layer.material = ShaderMaterial.new()
	layer.material.shader = shader
	g.add_child(layer)
	return layer

func setup(g):
	invite(g,"granite_shuffle",preload("res://art/cast_canon/granite_shuffle.png"),Vector2(1152,750),680.,Vector3(846,235,.58))
	invite(g,"fluttershy",preload("res://art/cast_canon/fluttershy.png"),Vector2(1510,741),683.,Vector3(1109,355,.44))
	aura = paint_layer(g,ColorRect.new(),preload("res://chapters/act3_comet/archive_glow.gdshader"))
	aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aura.size = g.Rect.size
	flame = paint_layer(g,ColorRect.new(),preload("res://chapters/act1_hearth/hearth.gdshader"))
	flame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flame.size = Vector2(483,420)
	flame.position = Vector2(1190,264)
	flame.material.set_shader_parameter("warmth",.91)
	ink = paint_layer(g,Node2D.new(),preload("res://chapters/act3_comet/ink_static.gdshader"))
	ink.draw.connect(unstable.bind(g))
	kitten = Node2D.new()
	kitten.z_index = 4
	g.add_child(kitten)
	kitten.draw.connect(g.collect.act3.cat.draw.bind(kitten,g,false))

func clear():
	clear_cast()
	for layer in [aura,flame,ink,kitten]:
		layer.hide()
		layer.queue_free()
	aura = null
	flame = null
	ink = null
	kitten = null

func cat_transform(a):
	var p = Vector2(958,689) if !a.hearth() else Vector2(995,504)
	if a.cat.state=="nuzzle":
		var u = smoothstep(0.,.92,a.cat.age)
		p += Vector2(-126*u,-8*absf(sin(TAU*u)))
	var scale = Vector2(-1.01,1.01)
	return Transform2D(0.,scale,0.,p-a.cat.HOME*scale)

func cat_hit(a,p):
	return a.cat.hit_test(cat_transform(a).affine_inverse()*p)

func animate(a):
	time = a.clock
	var adoption = a.part in ["sanctuary","carry","comet"]
	var elder = a.part in ["granite","graniteChoice","reply"]
	feature("granite_shuffle" if elder else "fluttershy" if adoption else "",time,.62 if adoption else .27)
	cast.fluttershy.lamp = Vector3(1235,571,.84) if a.hearth() else Vector3(1109,355,.44)
	aura.visible = a.sphere() or a.place in [0,2]
	if aura.visible:
		aura.material.set_shader_parameter("sphere",a.sphere())
		aura.material.set_shader_parameter("clock",time)
		aura.material.set_shader_parameter("rings",float(a.rings()))
		aura.material.set_shader_parameter("opening",smoothstep(0.,1.65,a.age) if a.part=="answer" else 0.)
	ink.visible = a.part=="cipher"
	if ink.visible:
		ink.material.set_shader_parameter("clock",time)
		ink.queue_redraw()
	flame.visible = a.hearth()
	if flame.visible:flame.material.set_shader_parameter("clock",time)
	kitten.visible = a.hearth() or a.part in ["sanctuary","carry"]
	if kitten.visible:
		kitten.transform = cat_transform(a)
		kitten.queue_redraw()

func background(g,a):
	var d = a.books[g.locale]
	if a.hearth():fireside(g,a)
	elif a.sphere():firmament(g,a,d)
	else:
		match a.place:
			0:vault(g,d)
			1:autumn(g,a)
			2:cellar(g,a,d)
			3:sanctuary(g)
			4:theatre(g)
	if g.lyra.visible and !a.sphere():g.Ground.draw(g,g.lyra,g,g.lyra.contacts)
	for i in 106:
		var v = g.drops[i]
		var p = Vector2(v.x+17*sin(i+time*.6),fposmod(v.y-time*21*v.z,817.))
		var col = BLUE if a.place in [0,2] or a.sphere() else GOLD
		g.light(g,p,14*v.z,Color(col,.38+.21*sin(time*2.+i)))
		g.draw_circle(p,1.7*v.z,Color(PAPER,.6),true,-1,true)

func vault(g,d):
	g.draw_texture_rect_region(g.images.desk,g.Rect,Rect2(1080,0,584,385),Color("4a538d"))
	g.draw_rect(g.Rect,Color("1115389c"))
	for i in 5:
		var x = 64+i*448+8*sin(time*.16)
		var center = Vector2(x,218)
		var path = PackedVector2Array([Vector2(x-175,636)])
		for j in 49:path.append(center+Vector2.from_angle(PI+j*PI/48.)*Vector2(175,209))
		path.append(Vector2(x+175,636))
		var uv = PackedVector2Array()
		for point in path:uv.append(Vector2(609+(point.x-x)*1.16,point.y*.65)/g.images.desk.get_size())
		g.draw_polygon(path,[Color("96afff") if i==2 else Color("867bc7")],uv,g.images.desk)
		for w in [32,21,14,4]:
			g.draw_polyline(path,Color("adbce6" if w in [21,4] else "292453"),w,true)
		for side in [-1,1]:
			var edge = center+Vector2(side*176,0)
			g.draw_arc(edge,176,PI if side==1 else -PI/2.,PI*1.5 if side==1 else 0.,64,Color("c3d6ffab"),5,true)
			g.draw_line(center,edge+Vector2(0,170),Color("beb4f1a3"),4,true)
			g.draw_rect(Rect2(edge-Vector2(31,12),Vector2(62,24)),Color("6c7195"))
			g.draw_line(edge-Vector2(30,7),edge+Vector2(30,-7),PAPER,2,true)
		g.collect.reader.ornament(g,center,BLUE,18)
		g.light(g,center,389,Color("68baff44"))
	g.draw_rect(g.Rect,Color("0c144047"))
	# The moon-silk cloak falls in folds from the desk edge.
	table(g,575)
	for i in 96:
		var x = i*20
		var colors = []
		for j in [i,i+1,i+1,i]:
			var v = .48+.26*sin(j*.52)+.18*cos(j*1.21)
			colors.append(Color("1e204a").lerp(Color("b0ccf9"),v*(.57 if colors.size()>1 else .98)))
		g.draw_polygon([Vector2(x,575),Vector2(x+20,575),Vector2(x+20,1080),Vector2(x,1080)],colors)
	for y in [695,705]:
		g.draw_line(Vector2(0,y),Vector2(1920,y),Color("dfc9a6"),2,true)
	# Register the outline of the hand-lyre on the original desk painting.
	var outline = PackedVector2Array([Vector2(35,319),Vector2(115,155),Vector2(104,113),Vector2(124,79),
		Vector2(175,62),Vector2(223,86),Vector2(232,111),Vector2(375,130),Vector2(401,112),
		Vector2(441,127),Vector2(452,150),Vector2(426,175),Vector2(388,180),Vector2(378,218),
		Vector2(451,357),Vector2(407,464),Vector2(352,515),Vector2(366,561),Vector2(292,579),
		Vector2(129,571),Vector2(147,505),Vector2(62,427)])
	var uv = PackedVector2Array()
	for v in outline:uv.append(v/g.images.desk.get_size())
	var origin = Vector2(514,360+7*sin(time))
	g.light(g,origin,520,Color("53a7ffa6"))
	g.draw_set_transform(origin-Vector2(240,320)*1.03,-.04,Vector2.ONE*1.03)
	g.draw_polygon(outline,[Color("fff3eb")],uv,g.images.desk)
	g.draw_set_transform(Vector2.ZERO)
	glow(g,g,origin,164,246,Color("a9efff9b"))
	for i in 4:
		var p = Vector2(155+i*243,581+55*sin(i*PI/3.)+7*sin(time*2+i))
		glow(g,g,p+Vector2(0,65),79,16,Color("0a0a30af"))
		var color = Color(JEWELS[i])
		for j in 9:g.light(g,p-Vector2(14*sin(time*4+j*.7+i),j*10),101-j*8,Color(color,.46))
		for j in 6:
			var a0 = Vector2.from_angle(j*TAU/6.)*Vector2(28,46)
			var a1 = Vector2.from_angle((j+1)*TAU/6.)*Vector2(28,46)
			g.draw_polygon([p,p+a0,p+a1],[PAPER,color,color.darkened(.48)])
		g.collect.reader.ornament(g,p,GOLD,13)
		glow(g,g,p-Vector2(0,39),19,47,Color("fffbc6ac"))
	letter(g,d)

func letter(g,d):
	var ui = d.ui
	glow(g,g,Vector2(1326,600),583,258,Color("08081ddb"))
	g.draw_set_transform(Vector2(1337,415),.046)
	var r = Rect2(-325,-285,650,570)
	for j in [14,7,0]:
		g.draw_texture_rect_region(g.images.book,Rect2(r.position+Vector2(-j,j),r.size),LEAF,Color("f9e2cd") if !j else Color("a79397"))
	g.draw_rect(r.grow(-19),Color("a16b46"),false,2,true)
	var brown = Color("55334b")
	g.collect.reader.fit(g,g,ui.vault,Vector2(0,-208),549,g.roman,28,brown)
	g.collect.reader.fit(g,g,ui.date,Vector2(0,-159),543,g.italic,29,brown)
	g.collect.reader.ornament(g,Vector2(0,-115),brown,11)
	g.collect.reader.fit(g,g,ui.dear,Vector2(0,-46),535,g.pen,39,Color("233465"))
	var body = d.archive[1].get_slice("|",1)+"  "+d.archive[2]
	var rows = g.line_wrap(body,g.pen,22,502.)
	for i in mini(rows.size(),5):
		g.draw_string(g.pen,Vector2(-249,-3+i*31),rows[i],HORIZONTAL_ALIGNMENT_LEFT,512,22,Color("344774"))
	g.collect.reader.fit(g,g,ui.signature,Vector2(45,222),442,g.pen,37,brown)
	g.draw_set_transform(Vector2.ZERO)
	g.draw_texture_rect_region(g.images.keepsake,Rect2(1057,553,129,129),Rect2(890,566,221,220))
	g.light(g,Vector2(1669,289),412,Color("ffe7a338"))

func autumn(g,a):
	g.full(g,"valley",1.13,Vector2(11*sin(time*.17),32))
	g.draw_rect(g.Rect,Color("ce641935"))
	g.light(g,Vector2(677,153),810,Color("fff3ab95"))
	var outside = a.part=="cemetery"
	g.draw_texture_rect(g.images.meadow,Rect2(-973,209,3840,887),false,Color("f4bb80"))
	for i in 8:
		var pos = Vector2(18+i*269,582+37*sin(i*15.))
		if outside and i==5:pos = Vector2(1280,690)
		var scale = 1.65 if outside and i==5 else .58+.1*sin(i)
		glow(g,g,pos,175*scale,32*scale,Color("47373bd3"))
		g.draw_set_transform(pos,.04*cos(i),Vector2.ONE*scale)
		for offset in [9,0]:
			var r = Rect2(offset-88,-161,176,173)
			var shade = Color("7a5c51" if offset else "c6b6a4")
			g.draw_circle(Vector2(offset,-161),88,shade,true,-1,true)
			g.draw_rect(r,shade)
		g.draw_texture_rect_region(g.images.book,Rect2(-87,-161,174,169),Rect2(1034,300,247,226),Color("cbdbf7bc"))
		for side in [-1,1]:
			g.draw_line(Vector2(79*side,-161),Vector2(79*side,-15),Color("ffe5ba"),2,true)
		for j in 3:
			var dx = 41-j*7
			g.draw_line(Vector2(-dx,-72+13*j),Vector2(dx,-72+13*j),Color("7b584778"),2,true)
		g.draw_arc(Vector2(0,-161),79,PI,TAU,66,Color("ffe5ba"),2,true)
		g.draw_rect(Rect2(-101,-12,202,21),Color("715c58"))
		g.draw_rect(Rect2(-101,-17,202,10),Color("cfb28d"))
		for j in 5:g.draw_circle(Vector2(0,-181)+Vector2.from_angle(j*TAU/5.)*13,9,Color("fcdfb1"),true,-1,true)
		g.draw_circle(Vector2(0,-181),7,Color("af6731"))
		if outside and i==5:g.collect.reader.fit(g,g,"小慈" if g.locale=="zh_CN" else "Mercy",Vector2(0,-105),135,g.italic,32,Color("544043"))
		else:g.draw_line(Vector2(-41,-109),Vector2(41,-109),Color("856d62"),4)
		for j in 49:
			var root = Vector2(113*sin(j*19),14+6*sin(j))
			var tip = root+Vector2(8*cos(j),-10-16*absf(sin(j*8)))
			g.draw_line(root,tip,Color("827339" if j%2 else "bab054"),2.5,true)
			if j%6==0:g.draw_circle(tip,4,GOLD,true,-1,true)
		g.draw_set_transform(Vector2.ZERO)
	for i in 73:
		var v = g.drops[i]
		var pos = Vector2(fposmod(v.x+time*45+28*sin(i+time),1920.),fposmod(v.y+time*53*v.z,810.))
		g.draw_set_transform(pos,i+time*.53,Vector2.ONE*v.z)
		g.draw_colored_polygon([Vector2(-20,0),Vector2(-4,-9),Vector2(20,0),Vector2(1,8)],Color(["b85025","ef9f31","f7d067"][i%3]))
		g.draw_line(Vector2(-24,0),Vector2(6,0),Color("9a5326"),1,true)
	g.draw_set_transform(Vector2.ZERO)
	if outside:
		g.draw_texture_rect(g.images.meadow,Rect2(-434,670,3200,551),false,Color("edb065"))
		return
	for x in [214,800,1412,1770]:
		g.draw_texture_rect_region(g.images.desk,Rect2(x,0,47,594),Rect2(1064,0,44,414),Color("df9466"))
	g.draw_rect(Rect2(0,165,1920,18),Color("794534"))
	g.draw_line(Vector2(0,184),Vector2(1920,184),Color("ffd999"),4,true)
	for side in [-1,1]:
		g.draw_set_transform(Vector2(960+side*960,0),0.,Vector2(-side,1))
		for j in 15:
			var w = 165+22*j
			var bottom = Vector2(73+j*6+8*sin(time*.7),622)
			var edge = PackedVector2Array()
			for i in 41:
				var u = i/40.
				edge.append(Vector2(w*(1.-u)+u*bottom.x-78*sin(PI*u),u*622))
			g.draw_polyline(edge,Color("fff3d5",.2+.32*pow(sin(j*2.),2)),37,true)
			if j==14:
				for p in edge:
					g.draw_arc(p,15,0,TAU,18,Color("fff9ddee"),2,true)
					g.collect.reader.ornament(g,p,Color("fff7dc"),6)
	g.draw_set_transform(Vector2.ZERO)
	table(g,559)
	# A framed portrait and unanswered envelopes on the bedside table.
	g.draw_set_transform(Vector2(1585,510),.08)
	var frame = Rect2(-114,-149,228,294)
	g.draw_texture_rect_region(g.images.desk,frame,Rect2(111,780,128,154),Color("8e4b35"))
	for i in [6,18]:g.draw_rect(frame.grow(-i),GOLD,false,3,true)
	g.draw_rect(frame.grow(-23),Color("fff0c1"))
	g.draw_texture_rect(PORTRAIT,frame.grow(-28),false,Color("efc695"))
	g.draw_rect(frame.grow(-23),Color("c57f4735"))
	g.draw_set_transform(Vector2.ZERO)
	for j in 3:
		g.draw_set_transform(Vector2(786+34*j,684-j*6),-.18+j*.15)
		g.draw_texture_rect_region(g.images.book,Rect2(-128,-40,256,80),LEAF,Color("ffd69c"))
		g.draw_polyline([Vector2(-126,-39),Vector2(0,17),Vector2(126,-39)],Color("bd895a"),2,true)
		g.draw_circle(Vector2(0,15),12,Color("9c3b37"))
	g.draw_set_transform(Vector2.ZERO)
	glow(g,g,Vector2(920,230),1015,654,Color("ffe0954c"))

func sanctuary(g):
	g.full(g,"valley",1.27,Vector2(-203,-48))
	g.draw_texture_rect(g.images.meadow,Rect2(-649,492,3700,686),false)
	g.light(g,Vector2(1204,291),875,Color("fffbb7a8"))
	for i in 7:
		g.draw_texture_rect_region(g.images.keepsake,Rect2(64+i*314,624+i%2*42,104,232),Rect2(1165,12,339,921),Color("fffab0"))

func fireside(g,a):
	g.draw_texture_rect_region(g.images.desk,g.Rect,Rect2(1077,0,591,444),Color("b67860"))
	g.draw_rect(g.Rect,Color("28122b75"))
	var center = Vector2(1430,404)
	g.draw_circle(center,298,INK,true,-1,true)
	g.draw_rect(Rect2(1132,404,596,298),INK)
	for i in 17:
		var angle = PI+(i+.5)*PI/17.
		g.draw_set_transform(center+Vector2.from_angle(angle)*302,angle+PI/2.)
		g.draw_texture_rect_region(g.images.desk,Rect2(-29,-60,58,120),Rect2(32+i*9,800,90,127),Color("965343"))
		g.draw_line(Vector2(-25,57),Vector2(24,57),GOLD,3,true)
	g.draw_set_transform(Vector2.ZERO)
	for x in [1067,1675]:
		for j in 4:
			g.draw_texture_rect_region(g.images.desk,Rect2(x,403+j*77,119,74),Rect2(55*j,801,122,73),Color("995a48"))
	table(g,700)
	g.light(g,center+Vector2(0,145),590,Color("ff8531bb"))
	glow(g,g,Vector2(1426,653),320,75,Color("ffb137"))
	g.draw_texture_rect_region(g.images.desk,Rect2(1229,652,401,46),Rect2(345,868,404,53))
	# The kitten can step from the book pile to the reader's nose.
	for j in 4:
		var r = Rect2(762+j%2*15,524+j*59,526-j*14,56)
		g.draw_texture_rect_region(g.images.desk,r,Rect2(31,812,245,83),Color(["735091","9f4944","407577","975949"][j]))
		g.draw_rect(r,Color("431d28"),false,4)
		for x in [31,47,424,440]:
			g.draw_line(r.position+Vector2(x,3),r.position+Vector2(x,53),GOLD,4,true)
	g.draw_texture_rect_region(g.images.book,Rect2(707,452,587,105),Rect2(87,80,1494,738),Color("f9f0fb"))
	glow(g,g,Vector2(1012,491),419,109,Color("64caffad"))
	if a.choices.size()==2 and a.choices[1]==1:
		g.draw_texture_rect_region(g.images.desk,Rect2(739,524,456,149),Rect2(0,866,265,75),Color("ffcfda"))
		for x in range(740,1190,13):g.draw_line(Vector2(x,666),Vector2(x-4,691+7*sin(x)),Color("eebc9a"),3,true)
	for i in 37:
		var p = Vector2(1431+sin(i*39.)*172,656-fposmod(13*i+time*67,398.))
		g.light(g,p,13,Color("ffac45a5"))

func theatre(g):
	g.draw_texture_rect_region(g.images.desk,g.Rect,Rect2(1140,0,481,382),Color("7b473e"))
	g.draw_rect(g.Rect,Color("2d1027ad"))
	for i in 47:
		var x = i*42
		var h = 80+86*absf(sin(i*PI/23.))
		g.draw_line(Vector2(x,0),Vector2(x,h),Color("691f38"),48,true)
		g.draw_line(Vector2(x,0),Vector2(x,h),Color("ad484539"),24,true)
		g.draw_circle(Vector2(x,h),6,GOLD)
	for i in 5:
		var p = Vector2(497+i*314,218+18*sin(i))
		g.draw_line(Vector2(p.x,0),p,Color("c98c4c"),3,true)
		g.light(g,p,213,Color("ff8622c7"))
		glow(g,g,p,39,76,Color("fffbb4"))
	for i in 4:
		var pos = Vector2(690+i*308,285+38*cos(i*TAU/3.))
		g.draw_set_transform(pos,0,Vector2(1 if i<2 else -1,1))
		g.draw_texture_rect(PLAYERS[i],Rect2(-170,0,340,414),false,Color(["cac7eb","ffdfbd","f3dbb4","c9e2ff"][i]))
		if i==3:
			for side in [0,1]:
				var eye = Vector2(82+side*45,111)
				g.draw_circle(eye,8 if side==0 else 5,Color("e944af"),true,-1,true)
				g.draw_circle(eye,3,INK)
			g.draw_set_transform(pos+Vector2(-96,131),-.18,Vector2(1,.62))
			g.draw_line(Vector2(-43,0),Vector2(110,-39),INK,7,true)
			for x in [-29,29]:
				g.draw_circle(Vector2(x,0),29,INK,true,-1,true)
				g.draw_arc(Vector2(x,0),29,0,TAU,34,GOLD,2,true)
				g.draw_line(Vector2(x-11,13),Vector2(x+8,-15),Color("a67bd0"),4,true)
	g.draw_set_transform(Vector2(1167,723),0.,Vector2(1.,.212))
	for i in [82,0]:
		g.draw_circle(Vector2(0,i),760,Color("39162a" if i else "884937"),true,-1,true)
	for r in [682,713,753]:g.draw_arc(Vector2.ZERO,r,0,TAU,128,Color("f2bb76"),5,true)
	g.draw_set_transform(Vector2.ZERO)
	for i in 4:
		g.draw_set_transform(Vector2(681+i*321,660+31*cos(i*2)),(i-2)*.125)
		g.draw_texture_rect_region(g.images.book,Rect2(-109,-41,218,82),LEAF)
		for j in 5:g.draw_line(Vector2(-83,-19+j*8),Vector2(83,-19+j*8),Color("926c62"),1.6,true)
	g.draw_set_transform(Vector2.ZERO)
	candle(g,Vector2(1165,716),.63,time)

const PAGE = Vector2(1258,394)
func cellar(g,a,d):
	g.draw_texture_rect_region(g.images.desk,g.Rect,Rect2(1103,0,523,397),Color("794764"))
	g.draw_rect(g.Rect,Color("100d22a5"))
	table(g,603)
	candle(g,Vector2(754,664),.81,time)
	candle(g,Vector2(1781,653),1.24,time)
	glow(g,g,PAGE,716,482,Color("4a6ddd62"))
	for i in range(3,-1,-1):
		g.draw_set_transform(PAGE+Vector2(i*5,i*6),[0.,-.09,.061,-.146][i])
		var r = Rect2(-389,-263,778,526)
		g.draw_texture_rect_region(g.images.book,r,LEAF,Color("bdccea" if !i else "c3a599"))
		g.draw_rect(r,Color("55354a"),false,3,true)
	g.draw_rect(Rect2(-378,-251,756,502),Color("875d8b"),false,2,true)
	g.draw_set_transform(Vector2.ZERO)
	var locked = 4 if a.part=="tomb" else a.note
	for i in 4:
		var at = PAGE+Vector2(0,103*i-165)
		var active = i==a.note and a.part=="cipher"
		var tint = ROSE if active or i<locked else BLUE
		glow(g,g,at,491,85,Color("20135cfb"))
		glow(g,g,at,454,64,Color("17123de3"))
		for j in [-1,1]:
			g.text_at(g,d.ui.script,at.y+j*36+6,g.pen,17,Color("66baf4"),at.x,667)
			g.collect.reader.ornament(g,at+Vector2(323*j,0),Color("77346c"),13)
			g.collect.reader.ornament(g,at+Vector2(323*j,0),tint,8)
		if active or i<locked:
			glow(g,g,at,345,62,Color("fb178f",.6 if active else .29))
			g.collect.reader.fit(g,g,d.cipher[i],at+Vector2(0,14),575,g.roman,40,Color(ROSE,.32) if active else Color("ffb1f1"))
		else:
			g.collect.reader.fit(g,g,d.ui.script,at+Vector2(0,11),606,g.pen,30,BLUE)
	# A single sentence circling in the margin, forever running out of space.
	spiral(g,g,Vector2(1203,389),d.ui.script,0.28)

func unstable(g):
	var a = g.collect.act3
	if a.part!="cipher":return
	var at = PAGE+Vector2(0,103*a.note-151)
	g.collect.reader.fit(g,ink,a.words(g.locale),at,575,g.roman,40,PAPER)

func spiral(g,c,center,words,alpha):
	for i in 124:
		var angle = i*.113+time*.19
		var pos = center+Vector2.from_angle(angle)*Vector2(570-i*1.3,367-i*.88)
		c.draw_set_transform(pos,angle+PI*.5)
		c.draw_string(g.pen,Vector2.ZERO,words[i%words.length()],HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color(BLUE,alpha))
	c.draw_set_transform(Vector2.ZERO)

func firmament(g,a,d):
	# The exposed edges of the painted dream flank the quiet centre.
	g.draw_rect(g.Rect,Color("080b27"))
	for side in [-1,1]:
		g.draw_set_transform(Vector2(960+side*960,0),0,Vector2(-side,1))
		g.draw_texture_rect_region(g.images.strings,Rect2(0,0,960,1080),Rect2(0,0,414,941),Color("989cf5"))
		g.draw_polygon([Vector2(0,0),Vector2(960,0),Vector2(960,1080),Vector2(0,1080)],
			[Color("13103963"),Color("090d30"),Color("090d30"),Color("1310393b")])
	g.draw_set_transform(Vector2.ZERO)
	glow(g,g,SKY,705,515,Color("3854b69a"))
	glow(g,g,Vector2(960,645),415,58,Color("8fd7ffa9"))
	g.draw_arc(SKY,315,0,TAU,168,Color("a6d9ff8a"),2,true)
	for i in 2:
		var path = PackedVector2Array()
		for j in 90:
			var u = j/89.
			var p = Vector2(287+428*u,633-406*u+42*sin(time+u*9+i)*sin(PI*u)+32*i)
			path.append(p)
			if j%3==0:
				var ch = d.ui.script[(j/3+i*9)%d.ui.script.length()]
				g.draw_string(g.pen,p-Vector2(0,7),ch,HORIZONTAL_ALIGNMENT_LEFT,-1,22,BLUE if i==0 else VIOLET)
		g.draw_polyline(path,Color(BLUE,.16),15,true)
		g.draw_polyline(path,Color(PAPER,.66),1.6,true)
	orbits(g,g,a,d,false)

func orbits(g,c,a,d,front):
	var inscription = d.bridge[0]+"  ·  "+d.ui.signature+"  ·  "+d.ui.dear+"  ·  "
	for i in a.rings():
		var tint = BLUE if i%2==0 else VIOLET
		var tilt = [-.73,.58,-.26,1.12,-1.23][i]+.15*sin(time*.48+i)
		var depth = .26+.28*(.5+.5*sin(time*.41+i*2.))
		var axis = Vector2(321,321*depth)
		var path = PackedVector2Array()
		var start = 0. if front else PI
		for j in 81:path.append(SKY+(Vector2.from_angle(start+PI*j/80.)*axis).rotated(tilt))
		var alpha = .83 if front else .54
		for w in [18.,6.,1.6]:c.draw_polyline(path,Color(tint,alpha*1.4/w),w,true)
		for j in 60:
			var angle = fposmod(j*TAU/60.+time*(.26+i*.025)+i,TAU)
			if (angle<PI)!=front:continue
			var pos = SKY+(Vector2.from_angle(angle)*axis).rotated(tilt)
			var tangent = (Vector2.from_angle(angle+PI/2.)*axis).rotated(tilt)
			var size = .48+.51*tangent.length()/321.
			if j%12==0:
				g.light(c,pos,56,Color(tint,.89))
				g.collect.reader.ornament(c,pos,PAPER,10)
			else:
				c.draw_set_transform(pos,tangent.angle(),Vector2.ONE*size)
				c.draw_string(g.pen,Vector2(-10,-6),inscription[j%inscription.length()],HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color(tint.lightened(.32),alpha))
				c.draw_set_transform(Vector2.ZERO)

func overlay(g,c,a):
	var d = a.books[g.locale]
	var zh = g.locale=="zh_CN"
	var reader = g.collect.reader
	if a.sphere():orbits(g,c,a,d,true)
	c.draw_texture_rect(g.wash,Rect2(0,0,1920,188),false)
	g.nocturne.draw(c,g)
	var title = ("第三幕   /   " if zh else "Act III   /   ")+d.titles[a.place]
	reader.fit(g,c,title,Vector2(75,70),593,g.italic,33,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
	reader.fit(g,c,d.ui.keys,Vector2(1675,67),430,g.small,24,PAPER)
	c.draw_texture_rect(g.floor_wash,Rect2(0,510,1920,570),false)
	if a.choosing():options(g,c,a,d[a.part],false)
	elif a.playing():
		var heading = d.ui.buffer if a.part=="cipher" else d.bridge[0]
		glow(g,c,Vector2(960,801),935,220,Color("100924df"))
		g.text_at(c,heading+"     %d / %d"%[a.note,a.phrase().size()],744,g.roman,39,GOLD)
		g.text_at(c,d.ui.miss if a.missed>0. else d.ui.play,793,g.italic,28,PAPER)
		strings(g,c,a,d,a.phrase()[a.note])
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
	if a.part=="comet" and !g.gamepad:tip = d.ui.watch
	if bits.size()>1:g.collect.reader.fit(g,c,bits[0],Vector2(960,y-66),536,g.small,32,GOLD)
	for row in rows:
		g.text_at(c,row,y+2,font,size,INK)
		g.text_at(c,row,y,font,size,PAPER)
		y += 53
	g.text_at(c,tip,1025,g.italic,26,GOLD)
