extends RefCounted
## The reading room lives outside both bookmark slots. A chapter visit must
## never displace the reader's return point, including on a window close.
const View=preload("res://collector_view.gd")
const SAVE="user://collection.json"
const KEEP_COUNT=7
const LETTER=5
const LUNAR=6
const CHORD=[0,4,2,1,7]
const IVORIES=[KEY_A,KEY_S,KEY_D,KEY_F,KEY_G,KEY_H,KEY_J,KEY_K]
const PATHS=["bunChoice","wireChoice","finalChoice"]
var g
var save_path=SAVE
var books={}
var mirror={}
var mode=""
var stack=[]
var history=[]
var treasures=[]
var routes=[]
var done=false
var act1_done=false
var act1_choices=[]
var act1=preload("res://chapters/act1_hearth/act1_chapter.gd").new()
var act2_done=false
var act2_choices=[]
var act2=preload("res://chapters/act2_tulips/act2_chapter.gd").new()
var act3_done=false
var act3_choices=[]
var act3=preload("res://chapters/act3_comet/act3_chapter.gd").new()
var act4_done=false
var act4_choices=[]
var act4=preload("res://chapters/act4_discord/act4_chapter.gd").new()
var act5_done=false
var act5_choices=[]
var act5=preload("res://chapters/act5_finale/act5_chapter.gd").new()
var met=false
var visit=false
var writing=false
var marked=-1
var notice=0.
var age=0.
var focus=-1
var item=0
var setting=0
var comet=preload("res://comet_cat.gd").new()
var season=0
var season_mix=Vector3.RIGHT
var hearth_wait=0.
var spark_rng=RandomNumberGenerator.new()
var notes=[]
var held=[0.,0.,0.,0.,0.,0.,0.,0.]
var seat={}
var still=0.
var star=-1.
var passed=false
var guide=-1
var phrase_start=0
var next_note=0
var shimmer=0.
var hint_time=0.
var fading_scene
var scene_fade=0.
var lunar_time=0.
var next_piece=0
var rest=0.
var hovered=-1
var gallery_chapter=0
var sparks=[]
var reader=View.new()

func prepare(game):
	g=game
	spark_rng.seed=24013
	books.en=g.d
	books.zh_CN=JSON.parse_string(FileAccess.get_file_as_string("res://story/zh_CN.json"))
	if g.standalone and FileAccess.file_exists(save_path):
		var data=JSON.parse_string(FileAccess.get_file_as_string(save_path))
		if data is Dictionary:
			load_progress(data)
			if !Array(OS.get_cmdline_user_args()).any(func(arg):return arg.begins_with("--story=")):
				g.locale=data.get("language","en")
	if !books.has(g.locale): g.locale="en"
	g.d=books[g.locale]
	map_text(books.en,books.zh_CN)
func load_progress(data):
	# JSON decodes indices as floats. Array membership is type-sensitive.
	treasures=indices(data.get("keeps",[]),KEEP_COUNT)
	routes=indices(data.get("paths",[]),PATHS.size()*2)
	done=data.get("done",false)==true
	met=data.get("met",false)==true
	act1_done=data.get("act1_done") is bool and data.act1_done
	act1_choices=choice_pair(data.get("act1_choices"))
	act2_done=data.get("act2_done") is bool and data.act2_done
	act2_choices=choice_pair(data.get("act2_choices"))
	act3_done=data.get("act3_done") is bool and data.act3_done
	act3_choices=choice_pair(data.get("act3_choices"))
	act4_done=data.get("act4_done") is bool and data.act4_done
	act4_choices=choice_pair(data.get("act4_choices"))
	act5_done=data.get("act5_done") is bool and data.act5_done
	act5_choices=choice_pair(data.get("act5_choices"))

func choice_pair(pair):
	if !(pair is Array) or pair.size()!=2:return []
	for value in pair:
		if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or (value!=0 and value!=1):return []
	return [int(pair[0]),int(pair[1])]

func indices(values,limit):
	var result=[]
	if values is Array:
		for value in values:
			if typeof(value) not in [TYPE_INT,TYPE_FLOAT]:continue
			if value>=0 and value<limit and value==int(value) and int(value) not in result:
				result.append(int(value))
	result.sort()
	return result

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
	var file=FileAccess.open(save_path,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"keeps":treasures,"paths":routes,"done":done,"met":met,"language":g.locale,
			"act1_done":act1_done,"act1_choices":act1_choices,
			"act2_done":act2_done,"act2_choices":act2_choices,
			"act3_done":act3_done,"act3_choices":act3_choices,
			"act4_done":act4_done,"act4_choices":act4_choices,
			"act5_done":act5_done,"act5_choices":act5_choices}))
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
	if !chapter():translate()
	save()
func decide(k,i):
	var idx=2*PATHS.find(k)+i
	if idx not in routes:routes.append(idx);save()
func discover(i):
	if i in treasures:return
	treasures.append(i)
	marked=i
	notice=4.
	if i==LETTER:g.score.sound("string7",-14.)
	if done and treasures.size()>=3 and !unlocked():discover(LETTER)
	if i==LUNAR:marked=LUNAR
	save()
func complete():
	if done or visit:return
	done=true
	if treasures.size()>=3:discover(LETTER)
	save()
func unlocked():
	return LETTER in treasures
func greeting():
	g.say([g.d.warm])
	if g.town:g.town.greet_alder(g.x)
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
func with_comet():
	return live() and setting==0 and g.dlc.has_dlc("comet_cottage")
func pet_comet():
	comet.pet()
	g.score.sound("string0",-22.,.86)
	hint_time=2.8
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
	if mode=="gallery":gallery_chapter=0
	history.clear()
	sparks.clear()
	if mode=="archive" and treasures.size()>0:item=treasures[0];focus=item
	if mode=="free" or mode=="rain":
		setting=which
		item=0
		guide=-1
		shimmer=0.
		hint_time=0.
		season=0
		season_mix=Vector3.RIGHT
		hearth_wait=0.
		start_live()
		if mode=="rain":
			next_piece=0
			rest=2.2
			setting=0
			hint_time=2.6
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
func chapter():
	match mode:
		"act1":return act1
		"act2":return act2
		"act3":return act3
		"act4":return act4
		"act5":return act5
	return null

func open_act1():
	if !home() or !g.dlc.has_dlc("act1_hearth") or mode not in ["","gallery"]:return
	g.score.stop_piece()
	open("act1")
	act1.begin(g)

func leave_act1(completed):
	if completed:
		act1_done=true
		act1_choices=act1.choices.duplicate()
		save()
	turn_home()

func open_act2():
	if !home() or !g.dlc.has_dlc("act2_tulips") or mode not in ["","gallery"]:return
	g.score.stop_piece()
	open("act2")
	act2.begin(g)

func leave_act2(completed):
	if completed:
		act2_done=true
		act2_choices=act2.choices.duplicate()
		save()
	turn_home()

func open_act3():
	if !home() or !g.dlc.has_dlc("act3_comet") or mode not in ["","gallery"]:return
	g.score.stop_piece()
	open("act3")
	act3.begin(g)

func leave_act3(completed):
	if completed:
		act3_done=true
		act3_choices=act3.choices.duplicate()
		save()
	turn_home()

func open_act4():
	if !home() or !g.dlc.has_dlc("act4_discord") or mode not in ["","gallery"]:return
	g.score.stop_piece()
	open("act4")
	act4.begin(g)

func leave_act4(completed):
	if completed:
		act4_done=true
		act4_choices=act4.choices.duplicate()
		save()
	turn_home()

func open_act5():
	if !home() or !g.dlc.has_dlc("act5_finale") or mode not in ["","gallery"]:return
	g.score.stop_piece()
	open("act5")
	act5.begin(g)

func leave_act5(completed):
	if completed:
		act5_done=true
		act5_choices=act5.choices.duplicate()
		save()
	turn_home()

func back():
	if chapter():
		turn_home()
		return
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
	sparks.clear()
	held.fill(0.)
	if !live():g.score.sound("paper",-17.)
func start_live():
	g.nocturne.clear()
	seat={}
	for k in ["stage","x","t","age","cam","act","rain","cold","velocity","target","focus","journal","msg_time","desk_focus","lockout","umber_dip"]:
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
	g.stage=["desk","lane","dream"][n]
	g.reset_motion()
	g.age=0.
	g.cold=0.
	g.rain=1. if n==1 else 0.
	g.x=g.LAMP_SPOT
	g.cam=g.x-738.
	g.act=8 if n else 0
	g.lyra.facing=1
	g.umber_dip=1.
	g.back.push=0.
	g.director.stage=""
	g.score.studio=mode
	notes.clear()
	sparks.clear()
func cycle_scene():
	hint_time=2.6
	scene_fade=1.
	if DisplayServer.get_name()!="headless":
		fading_scene=ImageTexture.create_from_image(g.get_viewport().get_texture().get_image())
	seat_at((setting+1)%3)
func end_live():
	g.nocturne.clear()
	fading_scene=null
	scene_fade=0.
	g.reset_motion()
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
	if chapter():chapter().finish(g)
	if live():end_live()
	if !visit and g.standalone and g.stage!="desk":g.storehouse.write_slot(g,"return")
	g.resume_available=g.standalone and g.storehouse.exists("return")
	visit=false
	lunar_time=0.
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
func track_count():
	return g.score.catalogue.size() if unlocked() else g.score.catalogue.size()-1
func cycle_guide():
	guide+=1
	if guide>=track_count():guide=-1
	phrase_start=0
	next_note=0
	shimmer=0.
func guide_note(i):
	var cues=g.score.catalogue[guide].cues
	return int(cues[(phrase_start+i)%cues.size()][1])
func next_song():
	g.score.play_piece(next_piece)
	next_piece=(next_piece+1)%track_count()
	rest=7.
func lunar_page():
	if LUNAR in treasures:return
	discover(LUNAR)
	g.score.sound("paper",-21.)
func spawn_sparks(count,kind=""):
	var style=kind if kind!="" else ("ember" if setting==0 else "snow")
	for i in count:
		if style=="ember":
			var pos=Vector2(spark_rng.randf_range(160.,580.),spark_rng.randf_range(520.,820.))
			var vel=Vector2(spark_rng.randf_range(-16.,38.),spark_rng.randf_range(-92.,-44.))
			sparks.append([pos,vel,0.,spark_rng.randf_range(1.6,2.9),"ember",spark_rng.randf_range(0.,TAU)])
		else:
			var pos=Vector2(spark_rng.randf_range(120.,1820.),spark_rng.randf_range(40.,360.))
			var vel=Vector2(spark_rng.randf_range(-24.,16.),spark_rng.randf_range(28.,66.))
			sparks.append([pos,vel,0.,spark_rng.randf_range(2.2,3.8),"snow",spark_rng.randf_range(0.,TAU)])
	if count>0 and style=="ember" and with_comet():
		comet.react_ember(sparks.back()[0])
	while sparks.size()>64:sparks.pop_front()

func pluck(n):
	if with_comet():comet.react_music()
	item=n
	g.score.sound("string"+str(n),-11. if mode=="rain" else -5.)
	held[n]=1.
	g.pulse[n%5]=1.
	g.lyra.instrument_note=roundi(float(n)*4./7.)
	g.lyra.singing=1.
	if g.town:g.town.hear_music(g.x,3.8)
	var match_note=mode=="free" and guide>=0 and n==guide_note(next_note)
	notes.append([n,0.,spark_rng.randf_range(-.6,.6),match_note])
	if match_note:
		spawn_sparks(3)
		next_note+=1
		if next_note==8:
			shimmer=1.
			g.nocturne.trigger(g.nocturne.FOLIO[guide])
			next_note=0
			phrase_start=(phrase_start+8)%g.score.catalogue[guide].cues.size()
			spawn_sparks(14)
	if notes.size()>35:notes.pop_front()
	history.append(n)
	if history.size()>5:history.pop_front()
	if history==CHORD:
		discover(LETTER)
		spawn_sparks(18)
func hear(i):
	if i==7 and !unlocked():return
	item=i
	if g.score.track==i:g.score.stop_piece()
	else:g.score.play_piece(i)
func tick(dt):
	if chapter():
		chapter().tick(g,dt)
		return
	if g.paused:return
	age+=dt
	notice=maxf(notice-dt,0.)
	if star>=0. and !blocked() and !g.journal:star+=dt
	g.score.advance_piece(dt)
	for i in 8:held[i]=maxf(0.,held[i]-dt*1.22)
	for n in notes:n[1]+=dt
	while notes.size()>0 and notes.front()[1]>2.4:notes.pop_front()
	var kept=[]
	for sp in sparks:
		sp[2]+=dt
		if sp[2]<sp[3]:
			var sway=sin(sp[2]*2.8+sp[5])*(22. if sp[4]=="snow" else 14.)
			sp[0]+=Vector2(sp[1].x+sway,sp[1].y)*dt
			kept.append(sp)
	sparks=kept
	shimmer=maxf(0.,shimmer-dt)
	if live():g.nocturne.tick(dt)
	if with_comet():comet.tick(dt)
	if mode=="rain":
		season_mix=season_mix.lerp([Vector3.RIGHT,Vector3.UP,Vector3.BACK][season],1.-exp(-dt*3.8))
		if season==1 and setting==0:
			hearth_wait-=dt
			if hearth_wait<=0.:
				spawn_sparks(6,"ember")
				hearth_wait=spark_rng.randf_range(5.2,8.4)
		hint_time=maxf(0.,hint_time-dt)
		scene_fade=maxf(0.,scene_fade-dt*1.25)
		if scene_fade<=0.:fading_scene=null
		if g.score.track<0:
			rest-=dt
			if rest<=0.:next_song()
		elif g.score.picked>=0:g.pulse[g.score.picked%5]=.67
	if mode!="":return
	if g.stage in ["dream","veil"] and g.cut<=0. and !g.journal:
		lunar_time+=dt
		if lunar_time>=3. and LUNAR not in treasures:lunar_page()
	else:lunar_time=0.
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
		"act1":open_act1()
		"act2":open_act2()
		"act3":open_act3()
		"act4":open_act4()
		"act5":open_act5()
		"keep":item=n;age=0.
		"turn":
			item=1-item
			g.score.sound("paper",-16.)
		"guide":cycle_guide()
		"seat":seat_at(1-setting)
		"free":open("free",n)
		"desk":turn_home(true)
		_:open(cmd)
func mouse_press(p):
	if chapter():
		chapter().click(g,p)
		return true
	if with_comet() and comet.hit_test(p):
		pet_comet()
		return true
	if mode=="rain":return true
	if mode=="" and !g.paused and g.stage in ["dream","veil"]:lunar_time=0.
	if mode=="" and !g.paused and g.stage=="dream" and preload("res://dream.gd").on_page(g,p):
		lunar_page()
		return true
	if mode!="" or available():
		var i=point(p)
		if i>=0:activate(i);return true
		if mode=="free" and p.y>=194 and p.y<874 and p.x>854 and p.x<1798:
			pluck(clampi(roundi((p.x-935.)/115.),0,7))
		if mode!="":return true
	if !g.paused and !g.journal and g.active() and g.stage=="lane":
		var at=g.to_local(p)
		var a=g.actors[4]
		var greeting_hit=a.visible and absf(a.position.x-at.x)<77. and at.y>625. and at.y<873.
		if at.distance_to(spot())<(55. if greeting_hit else 76.):flute();return true
		if greeting_hit:
			greeting()
			return true
	return false
func key(k):
	if chapter():
		chapter().key(g,k)
		return true
	if mode=="gallery" and k==KEY_2:
		open_act2()
		return true
	if mode=="gallery" and k==KEY_4:
		open_act4()
		return true
	if mode=="gallery" and k==KEY_5:
		open_act5()
		return true
	if mode=="gallery" and k==KEY_3:
		open_act3()
		return true
	if mode=="gallery" and k==KEY_1:
		open_act1()
		return true
	if mode!="" and k==KEY_ESCAPE:back();return true
	if live():
		if k==KEY_F2:
			toggle()
			return true
		if k==KEY_V:
			g.nocturne.cycle()
			return true
		if k==KEY_C and with_comet():
			pet_comet()
			return true
		# Reserve S only in Ambience. Digit 2 still plays the second string.
		if k==KEY_S and mode=="rain":
			season=(season+1)%3
			hearth_wait=0.
			hint_time=2.8
			return true
		var n=IVORIES.find(k)
		if k>=KEY_1 and k<=KEY_8:n=k-KEY_1
		if n>=0:pluck(n)
		elif k in [KEY_LEFT,KEY_RIGHT]:item=posmod(item+(1 if k==KEY_RIGHT else -1),8)
		elif k in [KEY_SPACE,KEY_ENTER]:pluck(item)
		elif mode=="free":
			if k in [KEY_TAB,KEY_R]:seat_at(1-setting)
			elif k==KEY_Q:cycle_guide()
		elif k==KEY_TAB:cycle_scene()
		elif k==KEY_N:
			next_song()
			hint_time=2.6
		return true
	if g.paused:return false
	if k==KEY_F2:toggle();return true
	if mode=="" and g.stage in ["dream","veil"]:
		lunar_time=0.
		if k==KEY_B:
			lunar_page()
			return true
		if !g.lines.is_empty() and k>=KEY_1 and k<=KEY_5:
			g.chime(k-KEY_1)
			lunar_page()
			return true
	if visit and k==KEY_G:turn_home(true);return true
	if mode=="" and available():
		if k==KEY_M:open("folio");return true
		if k==KEY_K:open("archive");return true
		if k==KEY_L:open("free",int(g.stage=="lane" and g.rain>.4));return true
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
			if mode=="archive" and focus<KEEP_COUNT:item=focus
			if mode=="gallery" and focus<6:gallery_chapter=focus
			return true
		if focus>=0 and k in [KEY_ENTER,KEY_SPACE,KEY_E]:activate(focus);return true
		if mode=="" and k==KEY_ESCAPE and focus>=0:focus=-1
		if mode in ["room","folio"] and k>=KEY_1 and k<=KEY_8:focus=k-KEY_1;hear(focus)
	return mode!=""

