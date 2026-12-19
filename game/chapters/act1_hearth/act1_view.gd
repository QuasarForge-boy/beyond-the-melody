extends RefCounted
## World paint sits behind the live skeleton. Weather, lettering and the
## playable strings are composed above the screen-reading frost material.
const GOLD = Color("ffdf96")
const PAPER = Color("fff7e6")
const INK = Color("100d24")
const REPLAY = Rect2(1450,929,300,77)
const JEWELS = ["8ba5ff","d391ff","6eebdc","ffa4a7"]
const PANEL = Color("100d26cf")

var flame: ColorRect

func setup(g):
	flame = ColorRect.new()
	flame.size = Vector2(490,418)
	flame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flame.material = ShaderMaterial.new()
	flame.material.shader = preload("res://chapters/act1_hearth/hearth.gdshader")
	g.add_child(flame)

func animate(a):
	flame.visible = a.place in [1,3]
	if !flame.visible:return
	flame.position = (Vector2(1305,685) if a.place==1 else Vector2(1330,707))-Vector2(245,399)
	flame.material.set_shader_parameter("clock",a.clock)
	flame.material.set_shader_parameter("warmth",.87 if a.place==1 else .12+.88*smoothstep(0.,1.,a.warmth))

func clear():
	flame.visible = false
	flame.queue_free()
	flame = null

func option(i,paused):
	if paused:return Rect2(598,477+i*88,724,76)
	return Rect2(280,785+i*96,1360,81)

func string_box(i):
	return Rect2(520+i*176,815,176,194)

func stone(a,i):
	return Vector2(898+i*224,468-45*sin(i*PI/3)+10*sin(a.clock*1.6+i*1.7))

func glow(g,c,p,w,h,col):
	c.draw_texture_rect(g.halo,Rect2(p-Vector2(w,h),Vector2(2*w,2*h)),false,col)

func background(g,a):
	var t = a.weather_time
	var drift = 12.*sin(t*.19)
	match a.place:
		0:
			street(g,g.images.street,-65.-minf(a.age,3.)*58.,2760,Color.WHITE)
			g.light(g,Vector2(535,166),460,Color("ffe59861"))
			for i in 25:
				var v = g.drops[i]
				g.light(g,Vector2(fposmod(v.x+21*t,1920.),v.y+28*sin(i+t)),v.z*6,Color("fff6b7bb"))
		1:
			g.full(g,"valley",1.06,Vector2(drift,0))
			g.draw_rect(g.Rect,Color("191235c9"))
			dome(g,g,a,.46)
			g.draw_texture_rect(g.floor_wash,Rect2(0,428,1920,596),false)
			glow(g,g,Vector2(1165,720),802,186,Color("ce62286a"))
			fire(g,a,Vector2(1305,685),.88)
		2:
			g.draw_texture_rect(g.images.edge,Rect2(-1230+drift,-20,3210,1530),false,Color("94a5cb"))
			for i in 16:
				var x = i*131.-60.
				if i in [7,8,9,10]:continue
				g.draw_texture_rect_region(g.images.desk,Rect2(x,0,118+i%3*5,916),
					Rect2(1066+i%3*14,20,36,462),Color("494463"))
			g.draw_line(Vector2(0,65),Vector2(903,617),Color("1b182ddd"),90,true)
			g.draw_rect(g.Rect,Color("12132d55"))
			glow(g,g,Vector2(1120,465),662,741,Color("cedeFF60"))
		3:hearth(g,a)
		4:boutique(g,a)
		5:
			street(g,g.images.rain,-1030+drift,3020,Color("e6bdd7"))
			g.draw_texture_rect(g.images.lamp1,Rect2(1120,91,226,689),false)
			g.light(g,Vector2(1234,245),198,Color("ffaf3f97"))
		6,7:
			g.draw_texture_rect(g.images.edge,Rect2(-1655+drift,-36,3930,1690),false,Color("9aaeda"))
			g.draw_texture_rect(g.wash,Rect2(0,0,1920,825),false)
			glow(g,g,Vector2(1010,800),1330,215,Color("d0e6ff80"))
			for side in [-1,1]:
				for i in 5:
					pine(g,Vector2(960+side*(670+96*i)+drift*(1.+.35*i),843+i*26),570.+i*144.,i)
			if a.place==7:dome(g,g,a,smoothstep(0.,1.3,a.age) if a.part=="after" else 1.)
	if a.place in [2,6,7]:snowbank(g,t)
	if a.place in [2,5,6,7]:snow(g,g,a)
	g.Ground.draw(g,g.lyra,g,g.lyra.contacts)

func street(g,texture,x,width,tint):
	# Register the pavement with the hoof line. Only the foreground cobbles
	# extend below the captions, keeping the whole painted skyline in view.
	var size = texture.get_size()
	var curb = roundf(size.y*.79)
	g.draw_texture_rect_region(texture,Rect2(x,-30,width,758),Rect2(0,0,size.x,curb),tint)
	g.draw_texture_rect_region(texture,Rect2(x,728,width,352),Rect2(0,curb,size.x,size.y-curb),tint)

func snowbank(g,t):
	var bank = PackedVector2Array()
	var colors = PackedColorArray()
	for i in 65:
		var x = i*30.
		var y = 709.-40*cos(i*.14)+10*sin(i*.37)+3*sin(i*2.3)
		bank.append(Vector2(x,y))
		colors.append(Color("839eca").lerp(Color("344067"),.52+.28*cos(i*.12)))
	bank.append_array([Vector2(1920,1080),Vector2(0,1080)])
	colors.append_array([Color("141833"),Color("191735")])
	g.draw_polygon(bank,colors)
	for j in 120:
		var v = g.drops[j]
		var p = Vector2(v.x,781+v.y*.2)
		glow(g,g,p,27+65*v.z,5*v.z,Color("ddeaff",.16*v.z))
		if j%6==0:g.light(g,p,5,Color("f2f4ff",.6+.3*sin(t*2+j)))

func pine(c,p,h,depth):
	var tint = Color("112541").lerp(Color("090f25"),depth*.21)
	c.draw_line(p,p-Vector2(0,h*.94),tint,h*.034,true)
	for i in 27:
		var u = i/27.
		var root = p-Vector2(0,h*(1.-u*.83))
		var w = h*(.024+.224*u)*(.87+.13*sin(i*48.+depth))
		for side in [-1,1]:
			var tip = root+Vector2(side*w,h*(.047+.081*u+.024*sin(i+side)))
			var inner = root+Vector2(-side*w*.095,h*.145)
			c.draw_colored_polygon([root,tip,inner],tint)
			c.draw_line(root+Vector2(0,h*.012),tip,Color("a6c9ed",.18-.03*depth),3.+u*6,true)
			for j in 5:
				var sprig = root.lerp(tip,.28+j*.14)
				c.draw_line(sprig,sprig+Vector2(w*side*.13,h*(.04+.02*sin(j+i))),tint,6.,true)

func snow(g,c,a):
	var storm = a.place==2
	var t = a.weather_time
	for i in (420 if storm else 183):
		var v = g.drops[i]
		var y = fposmod(v.y+t*v.z*(332 if storm else 82),1120.)-20.
		var x = fposmod(v.x-t*v.z*(656 if storm else 23)+25*sin(i+y*.013),1970.)-25.
		var p = Vector2(x,y)
		if storm:c.draw_line(p,p+Vector2(-39,18)*v.z,Color("ddebff",v.z*.6),2.6*v.z,true)
		else:
			c.draw_circle(p,2.8*v.z,Color("effaff",v.z*.75),true,-1,true)
			if i%7==0:g.light(c,p,11,Color("eef8ff63"))

func hearth(g,a):
	var heat = smoothstep(0.,1.,a.warmth)
	var t = a.clock
	g.draw_texture_rect_region(g.images.desk,g.Rect,Rect2(506,18,760,477),Color("bf967c"))
	g.draw_rect(g.Rect,Color("1d112c70"))
	# A stone surround with radial voussoirs, hand-cut lintel and warm joints.
	var center = Vector2(1330,488)
	g.draw_circle(center,362,Color("231329"),true,-1,true)
	g.draw_rect(Rect2(968,488,724,347),Color("231329"))
	for side in [-1,1]:
		for i in 4:
			var r = Rect2(center.x+side*315-68,484+85*i,136,82)
			g.draw_texture_rect_region(g.images.desk,r,Rect2(279+i*22,829,140,65),Color("845744"))
			g.draw_rect(r,Color("331820"),false,4)
	for i in 15:
		var angle = PI+(i+.5)*PI/15.
		g.draw_set_transform(center+Vector2.from_angle(angle)*319.,angle+PI*.5)
		var pts = PackedVector2Array([Vector2(-39,-66),Vector2(39,-66),Vector2(25,64),Vector2(-25,64)])
		var tint = Color("945642").lerp(Color("5e3542"),.45+.36*sin(i*14.))
		g.draw_polygon(pts,[tint],PackedVector2Array([Vector2(.30,.87),Vector2(.42,.87),Vector2(.42,.97),Vector2(.30,.97)]),g.images.desk)
		g.draw_line(pts[2],pts[3],Color("f9a04e",.36+.5*heat),5,true)
	g.draw_set_transform(Vector2.ZERO)
	g.draw_texture_rect_region(g.images.desk,Rect2(848,50,957,81),Rect2(301,864,922,64),Color("c49468"))
	g.draw_texture_rect_region(g.images.desk,Rect2(0,730,1920,350),Rect2(391,884,611,52),Color("996556"))
	# A garland of orchard apples over the mantle.
	for i in 65:
		var u = i/64.
		var p = Vector2(853+u*944,84+68*absf(sin(2.*PI*u)))
		for side in [-1,1]:
			var stem = Vector2.from_angle(.7*sin(9*u)+side*.75)*35.
			g.draw_line(p,p+stem,Color("3c3d28"),12,true)
			g.draw_line(p,p+stem*.9,Color("818047"),2,true)
		if i%8==0:
			g.draw_circle(p,17,Color("841f17"),true,-1,true)
			g.light(g,p-Vector2(5,6),14,Color("ff9162"))
	var light = (.085+heat*.915)*(.97+.03*sin(t*6.))
	fire(g,a,center+Vector2(0,219),light)
	glow(g,g,Vector2(1065,553),1240,800,Color("ff7a19",heat*.32))
	glow(g,g,Vector2(1188,763),736,94,Color("ffae4c",heat*.6))

func fire(g,a,origin,heat):
	var t = a.clock
	g.light(g,origin-Vector2(0,99),484,Color("ff5a0b",heat*.78))
	glow(g,g,origin,300,73,Color("fc5312",heat))
	glow(g,g,origin-Vector2(0,105),287,348,Color("ff8a19",heat*.7))
	for i in 3:
		g.draw_set_transform(origin+Vector2(-10.+i*9,i*20-23),(.18 if i%2 else -.15))
		g.draw_texture_rect_region(g.images.desk,Rect2(-182,-20,366,49),Rect2(414,878,370,43),Color("91422a"))
		g.draw_line(Vector2(-178,-20),Vector2(179,-20),Color("ff9b34",heat),4,true)
	g.draw_set_transform(Vector2.ZERO)
	g.light(g,origin-Vector2(0,85),219,Color("ffdd5c",heat*.48))
	for i in 76:
		var u = fposmod(i*.618+t*(.22+.013*(i%8)),1.)
		var p = origin+Vector2(174*sin(i*13.)+29*sin(i+u*6.),-455*u)
		g.light(g,p,10,Color("ff802d",heat*(1.-u)))
		g.draw_line(p,p+Vector2(2,-7),Color("fff199",heat*(1.-u)),2,true)

func boutique(g,a):
	g.draw_texture_rect_region(g.images.desk,g.Rect,Rect2(908,0,755,534),Color("ba829e"))
	g.draw_rect(g.Rect,Color("35132f65"))
	# Velvet curtains gather at the sides of the candlelit worktable.
	for side in [-1,1]:
		for i in 12:
			var x = 960+side*(559+i*43)
			var fold = PackedVector2Array()
			for j in 45:
				var u = j/44.
				fold.append(Vector2(x+side*209*sin(PI*u*.91),u*910))
			g.draw_polyline(fold,Color("331432"),52,true)
			g.draw_polyline(fold,Color("68204b"),39,true)
			g.draw_polyline(fold,Color("ab4162"),10,true)
			if i==0:g.draw_polyline(fold,GOLD,4,true)
	g.light(g,Vector2(1059,278),324,Color("ff9a4759"))
	glow(g,g,Vector2(1331,654),898,487,Color("a954de69"))
	g.draw_rect(Rect2(705,633,1215,447),Color("381536"))
	g.draw_texture_rect_region(g.images.desk,Rect2(705,633,1215,410),Rect2(10,776,280,158),Color("9e519a"))
	g.draw_line(Vector2(705,633),Vector2(1920,633),Color("f2bd79"),5,true)
	for i in 4:
		var p = stone(a,i)
		var lit = a.part not in ["boutique","stones"] or i<a.note
		var current = a.part=="stones" and i==a.note
		var pulse = 1.+.13*sin(3*a.clock+i)+(.45*a.ringing if current else 0.)
		var hue = Color("ffd77e") if lit else Color(JEWELS[i])
		glow(g,g,Vector2(p.x,667),124,32,Color(hue,.64))
		glow(g,g,p,137*pulse,166*pulse,Color(hue,.72 if lit or current else .38))
		var points = [Vector2(0,-101),Vector2(62,-34),Vector2(53,43),Vector2(0,99),Vector2(-56,29),Vector2(-58,-38)]
		var core = p+Vector2(-16+10*sin(a.clock+i),-22)
		for j in 6:
			var u = p+points[j]
			var v = p+points[(j+1)%6]
			var color = Color(JEWELS[i]).lerp(Color("482062"),[.08,.36,.77,.58,.32,.12][j])
			g.draw_polygon([u,v,core],[color,hue.lightened(.3),Color("fffed5") if lit else color.lightened(.46)])
			g.draw_line(u,v,GOLD if lit else Color("fceaffb3"),2.7,true)
			g.draw_line(v,core,Color("fffdf584"),1.6,true)
		if lit or current:
			g.collect.reader.ornament(g,p,PAPER,22*pulse)
			for j in 12:
				var angle = TAU*j/12.+a.clock*.38
				g.collect.reader.ornament(g,p+Vector2.from_angle(angle)*Vector2(87,120),GOLD,3.5+2*sin(a.clock*3+j))

func dome(g,c,a,alpha):
	for j in 3:
		c.draw_arc(Vector2(1000,1190),991+j*31,PI,TAU,192,Color("f1cd90",alpha*.28),1.6,true)
	for i in 158:
		var v = g.drops[i]
		var p = Vector2(v.x,fposmod(v.y,540.))
		var light = alpha*(.71+.27*sin(i+a.clock*1.8))
		g.light(c,p,19*v.z,Color("ffe3a9",light*.58))
		g.collect.reader.ornament(c,p,Color("ffefc0",light),v.z*(10 if i%6==0 else 4))
	var prev = Vector2.ZERO
	for p in [Vector2(940,307),Vector2(1045,241),Vector2(1133,278),Vector2(1170,368),Vector2(1276,323),Vector2(1324,187),Vector2(1438,154)]:
		if prev!=Vector2.ZERO:c.draw_line(prev,p,Color("fff3cb",alpha*.58),1.5,true)
		g.light(c,p,48,Color("ffce71",alpha*.72))
		g.collect.reader.ornament(c,p,Color(PAPER,alpha),13)
		prev = p

func overlay(g,c,a):
	var d = a.books[g.locale]
	var zh = g.locale=="zh_CN"
	var reader = g.collect.reader
	var fx = g.nocturne
	var power = fx.banner*fx._intensity
	if fx.active==0:
		var source = Vector2(1234,245) if a.place==5 else Vector2(1094,356)
		# The first wick is in the background. Nine extra passes answer it.
		for i in 9:g.light(c,source,112+i*46,Color("ffe382",power*.235))
		for side in [-1,1]:
			var p = Vector2(960+side*(875-38*sin(18*a.clock)),492)
			glow(g,c,p,582,1020,Color("180c36",power*.94))
			for i in 5:
				var end = p+Vector2(-side*(165+99*sin(i+a.clock)),i*120-255+7*sin(a.clock*21+i))
				glow(g,c,end,92,322,Color("100922",power*.29))
	elif fx.active==2:c.draw_rect(g.Rect,Color("385c80",power*.41))
	elif fx.active==3:c.draw_rect(g.Rect,Color("07051a",power*(1.-smoothstep(.54,1.7,fx.phase))))
	if a.place in [2,3,6]:ice(g,c,a.frost_level)
	c.draw_texture_rect(g.wash,Rect2(0,0,1920,175),false)
	fx.draw(c,g)
	var title = ("第一幕   /   " if zh else "Act I   /   ")+d.titles[a.place]
	reader.fit(g,c,title,Vector2(75,70),600,g.italic,33,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
	reader.fit(g,c,d.ui.keys,Vector2(1675,67),430,g.small,24,PAPER)
	c.draw_texture_rect(g.floor_wash,Rect2(0,536,1920,544),false)
	if a.choosing():options(g,c,a,d[a.part],false)
	elif a.playing() and !a.retry:music(g,c,a,d,zh)
	else:
		var words = d.retry if a.retry else a.words(g.locale)
		var bits = words.split("|")
		var font = g.roman if bits.size()>1 else g.italic
		var size = 44 if zh else 40
		var rows = g.line_wrap(bits[-1],font,size,1410.)
		var y = 906-(rows.size()-1)*26
		if bits.size()>1:
			reader.fit(g,c,bits[0],Vector2(960,y-66),536,g.small,32,GOLD)
		for row in rows:
			g.text_at(c,row,y+2,font,size,INK)
			g.text_at(c,row,y,font,size,PAPER)
			y += 53
		var next = d.ui.home if a.last_page() else g.d.next
		var key = ("空格" if zh else "Space") if !g.gamepad else "A"
		g.text_at(c,d.ui.retry if a.retry else key+"    ·    "+next,1025,g.italic,26,GOLD)
		if a.retry:meter(g,c,a,d)
	if a.paused:
		c.draw_rect(g.Rect,Color("0b081fcc"))
		g.text_at(c,d.ui.pause,421,g.italic,46,GOLD)
		options(g,c,a,d.ui.menu,true)

func options(g,c,a,labels,paused):
	for i in 2:
		var r = option(i,paused)
		var current = i==(a.menu if paused else a.cursor)
		var color = GOLD if current or r.has_point(g.mouse) else PAPER
		c.draw_rect(r,PANEL)
		c.draw_rect(r,Color(color,.78 if current else .27),false,1.6,true)
		g.collect.reader.fit(g,c,str(i+1)+"    ·    "+labels[i],r.get_center()+Vector2(0,13),r.size.x-76,g.italic,35,color)
		if current:g.collect.reader.ornament(c,r.position+Vector2(22,40),GOLD,8)

func meter(g,c,a,d):
	var reader = g.collect.reader
	var p = Vector2(1360,212)
	glow(g,c,p+Vector2(0,68),598,295,Color("100e2af5"))
	var title = d.ui.frost+"    "+str(roundi(100.*a.frost_level))+" %"
	reader.fit(g,c,title,p,604,g.roman,39,PAPER)
	var bar = Rect2(1060,242,600,11)
	c.draw_rect(bar,Color("1a1a35"))
	c.draw_rect(Rect2(bar.position,Vector2(600*a.frost_level,11)),Color("aeeaff"))
	c.draw_rect(bar,Color("e1fcff"),false,1.2)
	reader.fit(g,c,d.ui.thaw,p+Vector2(0,107),600,g.italic,28,GOLD)
	for j in 5:
		var pos = Vector2(1120+j*120,374)
		var tint = GOLD if j<=a.movement else Color("a6bbd9")
		if j==a.movement:
			g.light(c,pos-Vector2(0,9),51,Color("e8af5099"))
			c.draw_circle(pos-Vector2(0,10),34,GOLD,false,1.5,true)
		reader.fit(g,c,g.nocturne.NUMERALS[j],pos,85,g.roman,32,tint)
		if j<a.movement:reader.ornament(c,pos+Vector2(0,23),GOLD,6)
	if a.movement>0:
		reader.fit(g,c,d.ui.cost[a.movement-1],p+Vector2(0,245),648,g.italic,29,PAPER)

func music(g,c,a,d,zh):
	var reader = g.collect.reader
	var n = a.phrase()[a.note] # The same cue serves listening and visual play.
	var stones = a.part=="stones"
	var title = d.ui.stones+"    %d / 4"%a.note
	if !stones:
		var idx = a.movement if a.part=="thaw" else (5 if a.part=="dirge" else 0)
		var entry = g.nocturne.MOVEMENTS[idx]
		title = g.nocturne.NUMERALS[idx]+"    ·    "+(entry.zh if zh else entry.en)
		if a.part=="thaw":meter(g,c,a,d)
		for i in a.phrase().size():
			var at = Vector2(1360+83*(i-(a.phrase().size()-1)*.5),597)
			var color = GOLD if i==a.note else PAPER
			c.draw_circle(at,32,PANEL)
			c.draw_circle(at,32,color,false,2. if i==a.note else 1.,true)
			if i<a.note:reader.ornament(c,at,GOLD,13)
			else:reader.fit(g,c,str(a.phrase()[i]+1),at+Vector2(0,11),50,g.roman,35,color)
	glow(g,c,Vector2(960,810),930,231,Color("100924c9"))
	g.text_at(c,title,744,g.roman,41,GOLD)
	var tip = d.ui.listen if stones else d.ui.play
	g.text_at(c,d.ui.miss if a.missed>0. else tip,793,g.italic,28,PAPER)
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
