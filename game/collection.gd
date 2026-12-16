extends RefCounted
## The reading room lives outside both bookmark slots. A chapter visit must
## never displace the reader's return point, including on a window close.
const View=preload("res://collector_view.gd")
const SAVE="user://collection.json"
const CHORD=[0,4,2,1,7]
const IVORIES=[KEY_A,KEY_S,KEY_D,KEY_F,KEY_G,KEY_H,KEY_J,KEY_K]
const PATHS=["bunChoice","wireChoice","finalChoice"]
var g
var books={}
var mirror={}
var mode=""
var stack=[]
var history=[]
var treasures=[]
var routes=[]
var done=false
var met=false
var visit=false
var writing=false
var marked=-1
var notice=0.
var age=0.
var focus=-1
var item=0
var setting=0
var notes=[]
var held=[0.,0.,0.,0.,0.,0.,0.,0.]
var seat={}
var still=0.
var star=-1.
var passed=false
var next_piece=0
var rest=0.
var hovered=-1
var reader=View.new()

func prepare(game):
	g=game
	books.en=g.d
	books.zh_CN=JSON.parse_string(FileAccess.get_file_as_string("res://story/zh_CN.json"))
	if g.standalone and FileAccess.file_exists(SAVE):
		var data=JSON.parse_string(FileAccess.get_file_as_string(SAVE))
		if data is Dictionary:
			for i in 6:
				if i in data.get("keeps",[]): treasures.append(i)
				if i in data.get("paths",[]): routes.append(i)
			done=data.get("done",false)==true
			met=data.get("met",false)==true
			if !Array(OS.get_cmdline_user_args()).any(func(arg):return arg.begins_with("--story=")):
				g.locale=data.get("language","en")
	if !books.has(g.locale): g.locale="en"
	g.d=books[g.locale]
	map_text(books.en,books.zh_CN)
func map_text(a,b):
	if a is Dictionary:
		for key in a: map_text(a[key],b[key])
	elif a is Array:
		for i in a.size():map_text(a[i],b[i])
	elif a is String:
		mirror[a]=b
		mirror[b]=a
func save():
	if !g.standalone:return
	var file=FileAccess.open(SAVE,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"keeps":treasures,"paths":routes,"done":done,"met":met,"language":g.locale}))
		file.close()
func translate():
	if mode=="secret":inscription()
	for i in g.lines.size():g.lines[i]=mirror.get(g.lines[i],g.lines[i])
	g.message=mirror.get(g.message,g.message)
	g.feedback=mirror.get(g.feedback,g.feedback)
	g.director.caption=""
	g.prepare_ink()
	if g.handoff:g.letter(4,g.d.signature,686,277,548,g.pen,44,true)
	if !g.lines.is_empty():g.reading=g.duration()+.1
func toggle():
	g.locale="en" if g.locale=="zh_CN" else "zh_CN"
	g.d=books[g.locale]
	g.fonts()
	translate()
	save()
func decide(k,i):
	var idx=2*PATHS.find(k)+i
	if idx not in routes:routes.append(idx);save()
func discover(i):
	if i in treasures:return
	treasures.append(i)
	marked=i
	notice=4.
	if i==5:g.score.sound("string7",-14.)
	if done and treasures.size()>=3 and 5 not in treasures:discover(5)
	save()
func complete():
	if done or visit:return
	done=true
	if treasures.size()>=3:discover(5)
	save()
func unlocked():
	return 5 in treasures
func greeting():
	g.say([g.d.warm])
	if met:discover(2)
	met=true
	save()
func flute():
	g.score.sound("brook",-11.)
	discover(3)
	g.notify_line(g.d.memories[3])
func spot():
	return Vector2(1228.-g.cam,715.)
func near_spot():
	return g.stage=="lane" and absf(g.x-1228.)<290.
func live():
	return mode in ["free","rain"]
func blocked():
	return mode!="" and !live()
func home():
	return g.stage=="desk" and g.lines.is_empty() and !g.journal and !g.paused and g.cut<=0.
func available():
	return home() or (g.journal and !g.paused) or (g.stage in g.TRAVEL and g.active())
func open(screen,which=0):
	if screen=="" or screen==mode:return
	stack.append([mode,item,focus])
	if screen not in ["free","rain"]:g.score.sound("paper",-16.)
	mode=screen
	age=0.
	item=which
	focus=0
	hovered=-1
	history.clear()
	if mode=="archive" and treasures.size()>0:item=treasures[0];focus=item
	if mode=="free" or mode=="rain":
		start_live()
		if mode=="rain":
			next_piece=0
			rest=2.2
			setting=0
		seat_at(setting)
	if mode=="secret":
		g.score.sound("quill",-18.)
		inscription()
func inscription():
	g.letter(5,poem(g.d.readerBody),278,310,597,g.pen,30)
	g.letter(6,poem(g.d.readerEnd),1046,305,591,g.pen,29)
	g.letter(7,"Lyra Heartstrings" if g.locale=="en" else "天琴心弦   ·   Lyra Heartstrings",1054,778,591,g.pen,34,true)
func poem(body):
	var lines=[]
	for line in body.split("\n"):
		lines.append_array(g.line_wrap(line,g.pen,30,580))
	return "\n".join(lines)
func back():
	if mode=="":return
	g.score.stop_piece()
	if live():end_live()
	var state=stack.pop_back() if stack.size() else ["",0,-1]
	mode=state[0]
	item=state[1]
	focus=state[2]
	age=0.
	hovered=-1
	notes.clear()
	held.fill(0.)
	if !live():g.score.sound("paper",-17.)
func start_live():
	seat={}
	for k in ["stage","x","t","age","cam","act","rain","cold","velocity","target","focus","journal","msg_time","desk_focus","lockout"]:
		seat[k]=g.get(k)
	seat.face=g.lyra.facing
	seat.life=g.mem
	g.mem=g.Memory.new()
	g.journal=false
	g.focus=-1
	g.desk_focus=-1
	g.velocity=0.
	g.target=-1.
	g.lockout=false
	g.pulse.fill(0.)
	for letter in g.ink:letter.visible=false
func seat_at(n):
	setting=n
	g.stage="desk" if n==0 else "lane"
	g.age=0.
	g.cold=0.
	g.rain=0. if n==0 else 1.
	g.x=g.LAMP_SPOT
	g.cam=g.x-738.
	g.act=8 if n else 0
	g.lyra.facing=1
	g.umber_dip=1.
	g.back.push=0.
	g.director.stage=""
	g.score.studio=mode
	notes.clear()
func end_live():
	g.score.studio=""
	g.lyra.facing=seat.face
	g.mem=seat.life
	for k in seat:
		if k not in ["face","life"]:g.set(k,seat[k])
	seat.clear()
	g.pulse.fill(0.)
	g.prepare_ink()
	g.director.stage=""
	for actor in g.actors:actor.visible=false
	g.lyra.playing=false
	g.lyra.singing=0.
func turn_home(gallery=false):
	if live():end_live()
	if !visit and g.standalone and g.stage!="desk":g.storehouse.write_slot(g,"return")
	g.resume_available=g.standalone and g.storehouse.exists("return")
	visit=false
	notice=0.
	mode=""
	stack.clear()
	g.score.stop_piece()
	g.paused=false
	g.journal=false
	g.story_reset()
	g.stage="desk"
	g.age=3.
	g.x=230.
	g.prepare_ink()
	if gallery:open("gallery")
func jump(n):
	turn_home()
	visit=true
	match n:
		0: g.change("page",1.3,"zoom")
		1: g.change("vista",1.6,"zoom")
		2:
			g.act=7
			g.x=1240.
			g.rain=1.
			g.mem.events[1].append("lamp")
			g.change("lane",1.3)
		3:
			g.act=6
			g.rain=1.
			g.mem.events[1].append("lamp")
			g.change("pass",1.4)
			g.x=2220.
			g.cam=860.
			g.cold=.83
			g.lines=[]
			g.after=""
			g.lyra.facing=1
		4:
			g.act=8
			g.rain=1.
			g.x=g.LAMP_SPOT
			g.change("dream",1.5)
		5:
			g.act=10
			g.change("coda",1.4)
func pluck(n):
	item=n
	g.score.sound("string"+str(n),-11. if mode=="rain" else -5.)
	held[n]=1.
	g.pulse[n%5]=1.
	g.lyra.instrument_note=roundi(float(n)*4./7.)
	g.lyra.singing=1.
	notes.append([n,0.,randf_range(-.6,.6)])
	if notes.size()>35:notes.pop_front()
	history.append(n)
	if history.size()>5:history.pop_front()
	if history==CHORD:discover(5)
func hear(i):
	if i==7 and !unlocked():return
	item=i
	if g.score.track==i:g.score.stop_piece()
	else:g.score.play_piece(i)
func tick(dt):
	if g.paused:return
	age+=dt
	notice=maxf(notice-dt,0.)
	if star>=0. and !blocked() and !g.journal:star+=dt
	g.score.advance_piece(dt)
	for i in 8:held[i]=maxf(0.,held[i]-dt*1.22)
	for n in notes:n[1]+=dt
	while notes.size()>0 and notes.front()[1]>2.4:notes.pop_front()
	if mode=="rain":
		if g.score.track<0:
			rest-=dt
			if rest<=0.:
				g.score.play_piece(next_piece)
				next_piece=(next_piece+1)%(8 if unlocked() else 7)
				rest=7.
		elif g.score.picked>=0:g.pulse[g.score.picked%5]=.67
	if mode!="":return
	if g.stage=="pass" and g.active() and g.x>1870. and g.lyra.facing>0 and absf(g.velocity)<1.:
		still+=dt
		if still>=4. and !passed:
			passed=true
			star=0.
			g.score.sound("humming",-12.)
			discover(4)
	else:
		still=0.
		if g.stage!="pass":passed=false;star=-1.
	if g.stage=="end" and g.age>=13.5:complete()
	if g.handoff and g.index>=9:discover(1)
func inspect_tulip():
	discover(0)
	g.score.sound("string5",-16.,2.)
	g.score.sound("string2",-19.)
func point(pos):
	var list=reader.items(self)
	for i in list.size():
		if list[i][0].has_point(pos):return i
	return -1
func activate(i):
	if i<0:return
	var list=reader.items(self)
	if i>=list.size():return
	var cmd=list[i][2]
	var n=list[i][3]
	focus=i
	match cmd:
		"back":back()
		"lang":toggle();focus=-1
		"piece":hear(n)
		"listen":hear(item)
		"chapter":jump(n)
		"keep":item=n;age=0.
		"seat":seat_at(1-setting)
		"free":setting=n;open("free")
		"desk":turn_home(true)
		_:open(cmd)
func mouse_press(p):
	if mode=="rain":return true
	if mode!="" or available():
		var i=point(p)
		if i>=0:activate(i);return true
		if mode=="free" and p.y>=194 and p.y<874 and p.x>854 and p.x<1798:
			pluck(clampi(roundi((p.x-935.)/115.),0,7))
		if mode!="":return true
	if !g.paused and !g.journal and g.active() and g.stage=="lane":
		var at=g.to_local(p)
		if at.distance_to(spot())<76.:flute();return true
		var a=g.actors[4]
		if a.visible and absf(a.position.x-at.x)<77. and at.y>625. and at.y<873.:
			greeting()
			return true
	return false
func key(k):
	if mode!="" and k==KEY_ESCAPE:back();return true
	if live():
		var n=IVORIES.find(k)
		if k>=KEY_1 and k<=KEY_8:n=k-KEY_1
		if n>=0:pluck(n)
		elif k in [KEY_LEFT,KEY_RIGHT]:item=posmod(item+(1 if k==KEY_RIGHT else -1),8)
		elif k in [KEY_SPACE,KEY_ENTER]:pluck(item)
		elif k in [KEY_TAB,KEY_R] and mode=="free":seat_at(1-setting)
		return true
	if g.paused:return false
	if k==KEY_F2:toggle();return true
	if visit and k==KEY_G:turn_home(true);return true
	if mode=="" and available():
		if k==KEY_M:open("folio");return true
		if k==KEY_K:open("archive");return true
		if k==KEY_L:setting=int(g.stage=="lane" and g.rain>.4);open("free");return true
		if home() and k==KEY_G:open("gallery");return true
		if !g.journal and g.stage=="lane":
			var a=g.actors[4]
			if k==KEY_B and near_spot():flute();return true
			if k==KEY_T and a.visible and absf(g.lyra.position.x-a.position.x)<381.:greeting();return true
	if mode!="" or home() or g.journal:
		var total=reader.items(self).size()
		if total and (k in [KEY_DOWN,KEY_UP,KEY_TAB] or ((mode!="" or focus>=0) and k in [KEY_LEFT,KEY_RIGHT])):
			var step=1 if k in [KEY_RIGHT,KEY_DOWN,KEY_TAB] else -1
			if mode=="":focus=posmod(focus+1+step,total+1)-1
			else:focus=posmod(focus+step,total)
			if mode in ["folio","room"] and focus<8:item=focus
			if mode=="archive" and focus<6:item=focus
			return true
		if focus>=0 and k in [KEY_ENTER,KEY_SPACE,KEY_E]:activate(focus);return true
		if mode=="" and k==KEY_ESCAPE and focus>=0:focus=-1
		if mode in ["room","folio"] and k>=KEY_1 and k<=KEY_8:focus=k-KEY_1;hear(focus)
	return mode!=""

