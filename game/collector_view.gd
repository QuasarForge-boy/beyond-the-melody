extends RefCounted
## Printed areas follow the two leaves in the approved desk painting.
const INK=Color("532e22")
const RED=Color("9e3e23")
const FADED=Color("775138")
const GOLD=Color("ffdc91")
const CREAM=Color("fff1d5")
const WINE=Color("64362cb3")
func link(x,y,w,text,op,n=0,h=54.):
	return [Rect2(x-w/2.,y-h*.5,w,h),text,op,n]
func items(s):
	var g=s.g
	var d=g.d
	var list=[]
	match s.mode:
		"":
			if g.journal:
				return [link(412,1008,406,d.folio,"folio"),link(1460,1008,440,d.keep+"   "+str(s.treasures.size())+" / "+str(s.KEEP_COUNT),"archive")]
			if s.home():
				var xs=[177,493,800,1075,1422,1770]
				var ws=[292,331,264,245,425,215]
				for i in 6:list.append(link(xs[i],936,ws[i],d.nav[i],["lore","gallery","folio","free","rain","lang"][i]))
			elif s.visit:list.append(link(1584,64,564,d.escape,"desk"))
			return list
		"lore":
			list.append(link(1304,800,594,d.creditButton,"tribute"))
		"tribute":
			return [link(1330,1008,620,d.backDedication if s.item else d.special,"turn"),link(553,1008,482,d.closePanel,"back")]
		"gallery":
			for i in 6:list.append(link(571,356+71*i,588,d.chapters[i],"chapter",i))
			list.append(link(1177,616,286,d.keep+"  "+str(s.treasures.size())+" / "+str(s.KEEP_COUNT),"archive",0,44))
			list.append(link(1479,616,286,d.soundRoom,"room",0,44))
		"archive":
			for i in s.KEEP_COUNT:
				var title=d.keepNames[i] if i in s.treasures else "·   ·   ·"
				list.append(link(558,333+i*72,590,title,"keep",i))
			if s.unlocked():list.append(link(1328,780,600,d.secretGo,"secret"))
		"room","folio":
			for i in 8:
				list.append(link(560,322+i*63,605,d.tracks[i] if i<7 or s.unlocked() else d.locked,"piece",i))
			if s.item<7 or s.unlocked():
				list.append(link(1320,720,540,d.stopSong if g.score.track==s.item else d.startSong,"listen"))
			list.append(link(1166,1008,430,d.nav[3],"free"))
			list.append(link(1640,1008,427,d.lampRoom,"free",1))
			list.append(link(245,1008,387,d.closePanel,"back"))
			return list
		"free":
			var label=d.guideOff if s.guide<0 else d.tracks[s.guide]
			return [link(311,1005,495,d.lampRoom if s.setting==0 else d.cottageRoom,"seat"),link(1702,1005,342,d.closePanel,"back"),link(1337,74,660,"Q    ·    "+label,"guide")]
		"rain","act1","act2","act3","act4","act5":return []
	list.append(link(960,1008,680,d.closePanel,"back"))
	# Append after Back. Five rows fit below the archive, including the finale.
	if s.mode=="gallery":
		var ids=["act1_hearth","act2_tulips","act3_comet","act4_discord","act5_finale"]
		for i in ids.size():
			if !g.dlc.has_dlc(ids[i]):continue
			var manifest=g.dlc.mounted_dlcs[ids[i]]
			var title=manifest.title_zh if g.locale=="zh_CN" else manifest.title_en
			var cmd="act"+str(i+1)
			var label=str(i+1)+"   ·   "+title+("    ✓" if s.get(cmd+"_done") else "")
			list.append(link(1328,662+i*42,588,label,cmd,0,40))
	return list
func fit(g,c,text,pos,w,f,sz,color,align=HORIZONTAL_ALIGNMENT_CENTER):
	var px=sz
	while px>17 and f.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w:px-=1
	c.draw_string(f,pos-Vector2(w*.5 if align==HORIZONTAL_ALIGNMENT_CENTER else 0.,0.),text,align,w,px,color)
func para(g,c,text,x,y,w,sz=31,font=null,shade=INK,lead=45.):
	if !font:font=g.roman
	for block in text.split("\n"):
		if block=="":y+=lead*.59;continue
		for line in g.line_wrap(block,font,sz,w):
			c.draw_string(font,Vector2(x,y),line,HORIZONTAL_ALIGNMENT_LEFT,w,sz,shade)
			y+=lead
	return y
func ornament(c,p,color,size):
	var pts=PackedVector2Array()
	for i in 8:pts.append(p+Vector2.from_angle(i*PI*.25)*size*(.31 if i%2 else 1.))
	c.draw_colored_polygon(pts,color)
func header(g,c,text,x=563.,y=240.,w=608.,sz=53):
	fit(g,c,text,Vector2(x,y),w,g.italic,sz,INK)
	for side in [-1,1]:
		c.draw_line(Vector2(x+side*20,y+33),Vector2(x+side*205,y+33),WINE,1.2,true)
		c.draw_circle(Vector2(x+side*213,y+33),2.1,RED)
	ornament(c,Vector2(x,y+33),RED,9)
func links(s,c):
	var g=s.g
	var list=items(s)
	for i in list.size():
		var entry=list[i]
		var r=entry[0]
		var p=r.get_center()
		var active=s.focus==i or (s.hovered==i and !g.gamepad)
		var index=entry[2] in ["piece","keep","chapter"]
		var current=index and entry[2]!="chapter" and s.item==entry[3]
		var footer=p.y>895 or (s.mode=="" and !g.journal)
		var text=entry[1]
		if entry[2]=="guide":
			fit(g,c,text,p+Vector2(0,10),625,g.italic,32,GOLD if active or s.guide>=0 else CREAM)
			for side in [-1,1]:ornament(c,p+Vector2(side*322,0),GOLD,8. if active else 5.)
		elif footer:
			var tone=GOLD if active else CREAM
			if s.mode=="" and !g.journal and s.home() and i>0:
				ornament(c,Vector2(r.position.x-5,p.y),Color("cdaa6f"),4.4)
			if active:g.light(c,p,107.,Color("eb99432c"))
			fit(g,c,text,p+Vector2(0,10),r.size.x-18.,g.italic,30 if s.mode=="" else 32,tone)
			if active:c.draw_line(p+Vector2(-48,22),p+Vector2(48,22),GOLD,1.4,true)
		elif index:
			var tone=RED if active or current else INK
			var x=r.position.x+25
			var badge="0"+str(entry[3]+1)
			if entry[2]=="piece" and g.score.track==entry[3]:
				for j in 4:
					var h=5.+10.*(.5+.5*sin(5.*s.age+j))
					c.draw_line(Vector2(x+j*6-7,p.y+h),Vector2(x+j*6-7,p.y-h),RED,2.8,true)
			else:fit(g,c,badge,Vector2(x,p.y+8),48.,g.small,23,FADED)
			if active or current:ornament(c,Vector2(x+44,p.y-1),RED,7.)
			fit(g,c,text,Vector2(x+68,p.y+11),r.size.x-100.,g.italic if active or current else g.roman,32,tone,HORIZONTAL_ALIGNMENT_LEFT)
		else:
			var compact=s.mode=="gallery" and r.size.x<300
			var width=r.size.x-(42. if compact else 70.) if s.mode=="gallery" else r.size.x-32.
			fit(g,c,text,p+Vector2(0,9 if compact else 11),width,g.italic,27 if compact else 29 if s.mode=="gallery" else 36,RED if active else INK)
			for j in [-1.,1.]:ornament(c,p+Vector2(j*(r.size.x*.45),0),RED,9. if active else 4.)
func ambience_hint(d,setting,season):
	return d.scenes[setting]+"   ·   "+d.seasons[season]+"   ·   "+d.ambHint

func atmosphere(s,c):
	var g=s.g
	var mix=s.season_mix
	var t=s.age
	c.draw_rect(g.Rect,Color("242761",.095*mix.x))
	if mix.y>.001:
		var flicker=.41+.024*sin(t*3.2)+.018*sin(t*5.7)
		g.light(c,Vector2(227,686),1020,Color("ff8629",mix.y*flicker))
		g.light(c,Vector2(1416,397),640,Color("ffaf4a",mix.y*flicker*.5))
		# Keep most flakes beyond the panes, clear of the page and kitten.
		var window=s.setting==0
		for i in 128:
			var depth=fposmod(i*.618,1.)
			var u=fposmod(i*.379+t*(.034+.06*depth),1.)
			var x=fposmod(i*.731,1.)*(887 if window else 1920)+(311 if window else 0)
			var pos=Vector2(x+sin(t*.76+i)*32,u*(505 if window else 910))
			var alpha=mix.y*(.52+.44*depth)*(1.-smoothstep(.81,1.,u))
			g.light(c,pos,9.+depth*7.,Color("b7deff",.27*alpha))
			c.draw_circle(pos,1.2+2.8*depth,Color("edf7ff",alpha),true,-1,true)
	if mix.z>.001:
		c.draw_rect(g.Rect,Color("ffd7b1",mix.z*.13))
		c.draw_texture_rect(g.halo,Rect2(-530,-500,2710,1650),false,Color("ffcc9f",mix.z*.45))
		for i in 81:
			var u=fposmod(i*.391-t*(.009+.002*(i%7)),1.)
			var pos=Vector2(fposmod(i*382.7+30*sin(t*.45+i),1920),u*925.)
			var alpha=mix.z*sin(PI*u)*(.61+.21*sin(t+i))
			g.light(c,pos,21.,Color("ffcf6c",alpha*.49))
			c.draw_circle(pos,1.4+i%3,Color("fff6c7",alpha),true,-1,true)

func draw(s,c):
	var g=s.g
	var d=g.d
	if s.mode=="rain":
		atmosphere(s,c)
		sparkles(s,c)
		if s.with_comet():s.comet.draw(c,g)
		g.nocturne.draw(c,g)
		if s.fading_scene:
			c.draw_texture_rect(s.fading_scene,g.Rect,false,Color(1,1,1,smoothstep(0.,1.,s.scene_fade)))
		if s.hint_time>0.:
			var a=smoothstep(0.,.64,s.hint_time)
			c.draw_texture_rect(g.floor_wash,Rect2(0,903,1920,177),false,Color(1,1,1,.68*a))
			fit(g,c,ambience_hint(d,s.setting,s.season),Vector2(960,1011),1740,g.italic,26,Color(CREAM,.83*a))
		return
	if s.mode=="free":
		strings(s,c)
		if s.with_comet():s.comet.draw(c,g)
		g.nocturne.draw(c,g)
		links(s,c)
		return
	g.full(c,"book")
	c.draw_texture_rect(g.floor_wash,Rect2(0,902,1920,178),false)
	match s.mode:
		"lore":
			header(g,c,d.loreHead)
			header(g,c,d.loreRight,1323.)
			para(g,c,d.loreText,282,341,585,32)
			para(g,c,d.loreRoad,1040,341,575,31)
			fit(g,c,d.signature,Vector2(677,796),377.,g.pen,36,RED)
			if g.dlc.has_dlc("comet_cottage"):
				var badge=chapter_badge(g)
				for side in [-1,1]:ornament(c,Vector2(566+side*292,834),Color("ad712c"),6.)
				fit(g,c,badge,Vector2(566,842),556,g.italic,23,Color("88501e"))
		"tribute":
			if s.item==0:
				header(g,c,d.tribute)
				header(g,c,d.creditsTitle,1323.)
				para(g,c,d.dedication,282,344,580,32,g.roman,INK,46.)
				for i in d.creditBody.size():
					var y=326.+i*89.
					fit(g,c,d.creditBody[i][0],Vector2(1327,y),587,g.italic,25,RED)
					fit(g,c,d.creditBody[i][1],Vector2(1327,y+38.),591,g.roman,30,INK)
			else:
				header(g,c,d.special)
				header(g,c,d.production,1323.)
				for i in d.thanks.size():
					fit(g,c,d.thanks[i],Vector2(563,351+i*56),581,g.roman,31,INK)
				para(g,c,d.productionNote,1040,344,580,31,g.roman,INK,45.)
		"gallery":
			header(g,c,d.nav[1])
			header(g,c,d.routes,1328.)
			para(g,c,d.galleryNote,290,800,567,23,g.italic,FADED,31.)
			var qidx=s.hovered if s.hovered>=0 and s.hovered<6 and !g.gamepad else (s.focus if s.focus>=0 and s.focus<6 else s.gallery_chapter)
			qidx=clampi(qidx,0,d.chapterQuotes.size()-1)
			s.gallery_chapter=qidx
			for i in 3:
				var line=[]
				for k in 2:
					if i*2+k in s.routes:line.append(d.routeNames[i*2+k])
				var phrase="  /  ".join(line) if line.size() else d.unseen
				fit(g,c,phrase,Vector2(1328,324.+i*50.),552,g.italic,29,INK if line.size() else FADED)
				if i<2:ornament(c,Vector2(1328,344.+i*50.),WINE,3.6)
			c.draw_line(Vector2(1092,450),Vector2(1562,450),WINE,1.4,true)
			var quote=d.chapterQuotes[qidx]
			var qy=para(g,c,quote[0],1044,484,568,23,g.pen,INK,33.)
			fit(g,c,quote[1],Vector2(1328,minf(qy+3.,586.)),568,g.italic,20,FADED)
		"archive":
			header(g,c,d.keep+"    "+str(s.treasures.size())+" / "+str(s.KEEP_COUNT))
			var known=s.item in s.treasures
			header(g,c,d.keepNames[s.item] if known else d.keepMore,1325.,259.,599.,44)
			para(g,c,d.memories[s.item] if known else d.hints[s.item],1049,383,547,34,g.pen if known else g.italic,INK,56.)
			if s.item==0 and known:
				c.draw_set_transform(Vector2(1457,663),1.32,Vector2.ONE*.235)
				c.draw_texture_rect_region(g.images.keepsake,Rect2(-189,-512,379,1024),Rect2(1157,0,379,1024))
				c.draw_set_transform(Vector2.ZERO)
		"secret":
			header(g,c,d.readerTitle,564.,243.,608.,42)
			ornament(c,Vector2(1310,258),RED,12)
		"room","folio":music(s,c)
	links(s,c)
func music(s,c):
	var g=s.g
	var d=g.d
	var id=s.item
	var locked=id==7 and !s.unlocked()
	header(g,c,d.folio if s.mode=="folio" else d.soundRoom)
	header(g,c,d.locked if locked else d.tracks[id],1323.,233.,593.,45)
	var x=1051.
	var y=355.
	var lead=14.
	for r in 5:c.draw_line(Vector2(x,y+r*lead),Vector2(1597,y+r*lead),WINE,1.35,true)
	var song=g.score.catalogue[id]
	var measure=maxi(0,g.score.beat/9) if g.score.track==id else 0
	var count=mini(9,song.cues.size()-measure*9)
	for i in (5 if locked else count):
		var j=measure*9+i
		var n=s.CHORD[i] if locked else int(song.cues[j][1])
		var current=g.score.track==id and g.score.beat==j
		var p=Vector2(x+31+i*477./maxi(1,(4 if locked else count-1)),y+(7.-n)*7.)
		if current:g.light(c,p,38.,Color("ff971eac"))
		c.draw_set_transform(p,-.32,Vector2(1,.65))
		c.draw_circle(Vector2.ZERO,11.,RED if current else INK,true,-1,true)
		c.draw_set_transform(Vector2.ZERO)
		c.draw_line(p+Vector2(9,0),p+Vector2(9,-46),INK,2.,true)
		g.text_at(c,str(n+1),458,g.small,24,RED if current else FADED,p.x,45.)
	para(g,c,d.clue if locked else d.margins[id],1054,533,546,28,g.pen,INK,42.)
	if g.score.track==id:
		var v=g.score.playtime/song.seconds
		c.draw_line(Vector2(1060,774),Vector2(1584,774),WINE,1.35)
		ornament(c,Vector2(1060.+524.*v,774.),RED,9.)
	fit(g,c,d.motif,Vector2(1322,827),560,g.italic,23,FADED)
func strings(s,c):
	var g=s.g
	var d=g.d
	c.draw_texture_rect(g.wash,Rect2(0,0,1920,280),false)
	c.draw_texture_rect(g.floor_wash,Rect2(0,737,1920,343),false)
	c.draw_texture_rect(g.halo,Rect2(548,-155,1622,1440),false,Color("100e29e3"))
	fit(g,c,d.nav[3],Vector2(487,113),673,g.italic,55,CREAM)
	if s.guide>=0:
		c.draw_texture_rect(g.halo,Rect2(574,-90,1526,424),false,Color("100a27ed"))
		c.draw_line(Vector2(930,186),Vector2(1745,186),Color(GOLD,.38),1.2,true)
		for j in 8:
			var at=Vector2(977+103*j,148)
			var active=j==s.next_note
			if active:
				g.light(c,at,68.,Color("ffac33b3"))
				ornament(c,at+Vector2(0,38),GOLD,8.)
			var tint=GOLD if active else Color(CREAM,.67 if j<s.next_note else .96)
			fit(g,c,str(s.guide_note(j)+1),at+Vector2(0,12),69,g.roman,46 if active else 35,tint)
	var labels="ASDFGHJK"
	var pts=PackedVector2Array()
	for i in 81:
		var f=i/80.
		pts.append(Vector2(876.+923.*f,268.-48.*cos(f*TAU)))
	c.draw_polyline(pts,Color("f5c779cc"),2.2,true)
	for i in 8:
		var x=935.+115.*i
		var top=268.-48.*cos((x-876.)*TAU/923.)
		var a=s.held[i]
		var color=GOLD if s.item==i or a>.1 else Color("ebc582")
		var path=PackedVector2Array()
		for j in 39:
			var f=j/38.
			path.append(Vector2(x+sin(PI*f)*a*sin(89.*s.age)*12.,lerpf(top,735.,f)))
		c.draw_polyline(path,Color(.17,.10,.08,.65),5.,true)
		c.draw_polyline(path,color,2.+a*3.,true)
		if s.shimmer>0.:
			var u=(1.-s.shimmer)*1.85-i*.12
			if u>0. and u<1.:
				var p=path[0].lerp(path[-1],u)
				g.light(c,p,114.,Color(1.,.73,.25,.65*sin(PI*u)))
				ornament(c,p,Color(GOLD,sin(PI*u)),15.)
		ornament(c,path[0],color,6.)
		ornament(c,path[-1],color,9.)
		g.light(c,path[-1],52.+a*54.,Color(1.,.55,.11,.31+a*.54))
		g.text_at(c,str(i+1),795,g.roman,36,color,x,73.)
		g.text_at(c,labels[i],843,g.small,26,CREAM,x,73.)
	for v in s.notes:
		var t=v[1]/2.4
		var from=Vector2(935.+115.*v[0],654.)
		if v[3] and v[1]<.53:
			var burst=v[1]/.53
			var center=from-Vector2(0,187)
			g.light(c,center,132.,Color(1.,.62,.12,.53*(1.-burst)))
			for j in 12:
				var ray=Vector2.from_angle(TAU*j/12.+v[2])
				ornament(c,center+ray*sqrt(burst)*(57.+(j%3)*25.),Color(GOLD,1.-burst),8.-4.*burst)
		var line=PackedVector2Array()
		for j in 41:
			var u=j/40.
			line.append(from+Vector2(sin(t*5.+u*4.)*79.*u+v[2]*432.*u*t,-u*(110.+524.*t)))
		c.draw_polyline(line,Color(1.,.78,.33,(1.-t)*.76),1.85,true)
		for j in 7:
			var p=line[40-j*5]+Vector2(sin(j+t*9.)*21.,cos(j)*27.)
			g.light(c,p,22.,Color(1.,.64,.15,.45*(1.-t)))
			ornament(c,p,Color(1.,.95,.65,1.-t),5.+3.*sin(j+t*7.))
		var tip=line[-1]
		c.draw_circle(tip,7.,Color(1.,.87,.47,1.-t))
		c.draw_line(tip+Vector2(6,0),tip+Vector2(6,-27),Color(1.,.87,.47,1.-t),2.2,true)
	sparkles(s,c)
	g.text_at(c,d.freeHint,1015,g.italic,26,CREAM)
	if s.notice>0. and s.marked==5:
		g.text_at(c,d.tracks[7]+"    ·    "+d.secretGo,927,g.italic,34,Color(GOLD,minf(1.,s.notice)))

func sparkles(s,c):
	var g=s.g
	for sp in s.sparks:
		var u=clampf(sp[2]/sp[3],0.,1.)
		var a=sin(u*PI)
		if sp[4]=="ember":
			g.light(c,sp[0],22.,Color(1.,.62,.16,.42*a))
			c.draw_circle(sp[0],3.2*(1.-u*.35),Color(1.,.90,.56,.92*a))
		else:
			g.light(c,sp[0],18.,Color(.82,.91,1.,.28*a))
			ornament(c,sp[0],Color(.94,.98,1.,.86*a),5.2*(1.-u*.25))

func details(s,c):
	var g=s.g
	if g.journal or s.home() or (s.visit and g.active()):links(s,c)
	if g.journal:return
	if g.stage=="desk" and g.lines==g.d.props[3]:
		# The margin rides the camera into the open leaf.
		var z=g.back.scale.x*g.back.texture.get_width()/1920.
		var base=g.back.position+z*(Vector2(1019,623)-g.Center)
		var v=smoothstep(.22,.96,g.back.push)
		if v>.001:para(g,c,g.d.memories[0],base.x,base.y,289.*z,roundi(z*17.5),g.pen,Color(INK,v),31.*z)
	if g.stage=="lane" and g.active():
		var p=g.to_global(s.spot())
		if p.x>30. and p.x<1890.:
			var a=.66+.30*sin(g.t*2.8)
			g.light(c,p,54.,Color(1.,.78,.29,.46*a))
			ornament(c,p,Color(1.,.97,.71,a),16.*a)
			ornament(c,p+Vector2(-19,-8),GOLD,5.)
			if s.near_spot():g.text_at(c,"B   ·   "+g.d.brook,164,g.italic,24,CREAM,1456,540)
		var actor=g.actors[4]
		if actor.visible and absf(g.lyra.position.x-actor.position.x)<381.:
			g.text_at(c,"T   ·   "+g.d.greet,164,g.italic,24,CREAM,434,551)
	if g.stage=="pass" and s.star>=0. and s.star<3.:
		var place=Vector2(431,52)
		var axis=Vector2(935.,198.)
		var v=s.star/3.
		for i in 59:
			var f=maxf(0.,v-i*.0044)
			var p=place+axis*f
			var a=sin(v*PI)*(1.-i/60.)
			c.draw_line(p,p+axis*.005,Color(.97,.98,1.,a*.88),3.7*a+.5,true)
		var tip=place+axis*v
		g.light(c,tip,67.,Color(1.,.95,.76,.81*sin(PI*v)))
		ornament(c,tip,Color(1.,1.,1.,sin(PI*v)),13.)
	if s.marked==s.LUNAR and s.notice>0. and g.stage in ["dream","veil"]:
		var a=minf(1.,s.notice)
		var p=Vector2(960,198 if g.song>=0 or s.visit else 116)
		c.draw_texture_rect(g.halo,Rect2(p-Vector2(601,92),Vector2(1202,184)),false,Color(.09,.04,.15,.84*a))
		fit(g,c,g.d.discovered+"    ·    "+g.d.keepNames[s.LUNAR],p+Vector2(0,10),1020,g.italic,31,Color(GOLD,a))
	elif s.notice>0. and !s.live() and !g.handoff and g.stage!="end" and g.lines.is_empty() and g.msg_time<=0. and (s.star<0. or s.star>=3.):
		c.draw_texture_rect(g.wash,Rect2(0,0,1920,227),false)
		g.text_at(c,g.d.discovered+"    ·    "+g.d.keepNames[s.marked],100,g.italic,31,Color(GOLD,minf(1.,s.notice)))


func chapter_badge(g):
	var slots=g.dlc.list_chapters()
	var ready=slots.filter(func(ch):return ch.installed and ch.playable).size()
	return g.d.dlcBadge+"   ·   %d / %d "%[ready,slots.size()]+g.d.chaptersReady
