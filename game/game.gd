extends Node2D
const Pony=preload("res://pony.gd")
const Memory=preload("res://memory.gd")
const TownAI=preload("res://town_ai.gd")
const Rect=Rect2(0,0,1920,1080)
const Center=Vector2(960,540)
const INK=Color("603522")
const GOLD=Color("ffdf9b")
const CREAM=Color("fff6df")
const HOMES=[604.,1510.,2490.]
const LIGHT=1790.
const ROAD=3350.
const END=2780.
const TRAVEL=["lane","pass"]
const TUNES=[[0,2,1],[3,2,0],[0,2,1,3,2],[4,3,2,1],[0,2,1,3,2,4,3,2,1,0]]
var mem=Memory.new()
var town=TownAI.new()
var storehouse=preload("res://persistence.gd").new()
var selected=0
var feedback=""
var autosave=0.
var exiting=false
var standalone=true
var resume_available=false
var desk_focus=-1
var locale="en"
var dlc=preload("res://dlc_registry.gd").new()
var nocturne=preload("res://nocturne_fx.gd").new()
var collect=preload("res://collection.gd").new()
var wraps={}
var d
var images={}
var pen
var roman
var italic
var small
var halo
var wash
var floor_wash
var veil
var top
var light_plane=Node2D.new()
var tag_plane=Node2D.new()
var umber_dip=0.
var ground_x={}
var ground_stage=""
var crowd_drift=[0.,0.,0.]
const LAMP_SPOT=LIGHT+192.
var director=preload("res://direction.gd").new()
var back=preload("res://diary_stage.gd").new()
var passage=Sprite2D.new()
var ink=[]
var dust
var actors=[]
var lyra
var stage="desk"
var age=0.
var t=0.
var act=0
var x=230.
var cam=0.
var velocity=0.
var rain=0.
var cold=0.
var lockout=false
var footbeat=0.
var target=-1.
var focus=-1
var scene_before
var cut=0.
var cut_total=0.
var transition=""
var lines=[]
var index=0
var reading=0.
var after=""
var options=""
var pick=0
var choices={}
var song=-1
var cursor=0
var played=0
var pulse=[0.,0.,0.,0.,0.]
var demo=0.
var heard=0
var phrase_gap=0.
var paused=false
var quality=2
var journal=false
var message=""
var msg_time=0.
var drops=[]
var mouse=Center
var gamepad=false
var paper_age=0.
var handoff=false
var rng=RandomNumberGenerator.new()
var gallery=false
var testing=false
const Ground=preload('res://ground.gd')
@onready var score=$Score
func typeface(names,slant=false):
	var f=SystemFont.new()
	f.font_names=PackedStringArray(names)
	f.font_italic=slant
	f.allow_system_fallback=true
	return f
func ramp(a,b,radial=false):
	var g=Gradient.new()
	g.colors=PackedColorArray([a,b])
	var r=GradientTexture2D.new()
	r.gradient=g
	r.width=256
	r.height=256
	if radial:
		r.fill=GradientTexture2D.FILL_RADIAL
		r.fill_from=Vector2(.5,.5)
		r.fill_to=Vector2(1,.5)
	else:
		r.fill_from=Vector2(.5,0)
		r.fill_to=Vector2(.5,1)
	return r
func fonts():
	wraps.clear()
	if locale=="zh_CN":
		roman=typeface(["FangSong","STFangsong","Microsoft YaHei","Noto Serif CJK SC"])
		italic=typeface(["KaiTi","STKaiti","Microsoft YaHei","Noto Serif CJK SC"])
		pen=italic
		small=typeface(["Microsoft YaHei","DengXian","Noto Sans CJK SC"])
	else:
		roman=typeface(["Georgia","Palatino Linotype","DejaVu Serif"])
		italic=typeface(["Georgia","Palatino Linotype","DejaVu Serif"],true)
		pen=typeface(["Segoe Script","Lucida Handwriting","Gabriola","Georgia"])
		small=typeface(["Palatino Linotype","Georgia","DejaVu Serif"])
	DisplayServer.window_set_title(d.kicker.replace(" ","")+"   •   "+d.title)
func reset_motion():
	collect.lunar_time=0.
	ground_x.clear()
	ground_stage=stage
	crowd_drift.fill(0.)
	for b in actors:
		b.speed=0.
		b.stride=0.
		b.visible=false

func story_reset():
	reset_motion()
	age=0.
	x=230.
	cam=0.
	cold=0.
	rain=0.
	target=-1.
	focus=-1
	velocity=0.
	lockout=false
	lyra.facing=1
	desk_focus=-1
	act=0
	mem=Memory.new()
	town.reset(HOMES,mem.moves)
	song=-1
	played=0
	heard=0
	phrase_gap=0.
	demo=0.
	pulse.fill(0.)
	choices={}
	options=""
	after=""
	lines=[]
	index=0
	reading=0.
	msg_time=0.
	handoff=false
	paper_age=0.
	autosave=0.
	cut=0.
	scene_before=null
	collect.focus=-1
	collect.hovered=-1
	collect.star=-1.
	collect.still=0.
	collect.passed=false
	director.stage=""
func _ready():
	testing=OS.get_cmdline_user_args().has("--capture")
	DisplayServer.window_set_title("Background Pony   •   Beyond the Melody")
	d=JSON.parse_string(FileAccess.get_file_as_string("res://story/en.json"))
	for flag in OS.get_cmdline_user_args():
		if flag.begins_with("--story="):
			locale=flag.trim_prefix("--story=")
		if flag in ["--capture","--rehearse","--check","--measure","--portraits","--collection-check","--collector-frames"]:
			standalone=false
	if standalone:get_tree().auto_accept_quit=false
	dlc.scan_and_mount()
	collect.prepare(self)
	resume_available=standalone and storehouse.exists("return")
	fonts()
	halo=ramp(Color.WHITE,Color(1,1,1,0),true)
	wash=ramp(Color("100d27ca"),Color("100d2700"))
	floor_wash=ramp(Color("0c092000"),Color("090718f8"))
	for k in ["desk","book","meadow","landmarks","epilogue","keepsake","valley","street","rain","edge","strings","night","lamp0","lamp1"]:
		images[k]=load("res://art/"+("cottage" if k=="desk" else k)+".png")
	add_child(back)
	back.init(self)
	passage.top_level=true
	passage.centered=false
	passage.z_index=9
	passage.visible=false
	passage.material=ShaderMaterial.new()
	passage.material.shader=load("res://passage.gdshader")
	add_child(passage)
	for i in 7:
		var b=Pony.new()
		add_child(b)
		b.build(i,i>=4)
		b.visible=false
		actors.append(b)
	lyra=actors[0]
	lyra.z_index=3
	for i in range(1,4): actors[i].z_index=2
	for plane in [light_plane,tag_plane]: add_child(plane)
	light_plane.z_index=1
	tag_plane.top_level=true
	tag_plane.z_index=5
	light_plane.draw.connect(func(): lamp(light_plane))
	tag_plane.draw.connect(func(): address_tag(tag_plane))
	dust=GPUParticles2D.new()
	dust.position=Center
	dust.visibility_rect=Rect2(-1200,-900,2400,1800)
	dust.amount=105
	dust.lifetime=9
	dust.preprocess=8.
	dust.texture=halo
	var mat=ParticleProcessMaterial.new()
	mat.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mat.emission_box_extents=Vector3(1080,600,0)
	mat.direction=Vector3(.3,-1,0)
	mat.spread=55
	mat.initial_velocity_min=8.
	mat.initial_velocity_max=35.
	mat.gravity=Vector3(0,-.4,0)
	mat.scale_min=.006
	mat.scale_max=.038
	var fade=Gradient.new()
	fade.offsets=PackedFloat32Array([0.,.24,.75,1.])
	fade.colors=PackedColorArray([Color.TRANSPARENT,GOLD,GOLD,Color.TRANSPARENT])
	mat.color_ramp=GradientTexture1D.new()
	mat.color_ramp.gradient=fade
	dust.process_material=mat
	add_child(dust)
	dust.z_index=4
	veil=ColorRect.new()
	veil.top_level=true
	veil.size=Rect.size
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	veil.material=ShaderMaterial.new()
	veil.material.shader=load("res://frost.gdshader")
	veil.z_index=5
	add_child(veil)
	top=preload("res://overlay.gd").new()
	top.master=self
	top.top_level=true
	top.z_index=8
	add_child(top)
	for i in 8:
		var l=preload("res://handwriting.gd").new()
		l.material=ShaderMaterial.new()
		l.material.shader=load("res://ink.gdshader")
		l.mouse_filter=Control.MOUSE_FILTER_IGNORE
		l.z_index=10 if i>=5 else 6
		l.top_level=i>=4
		l.visible=false
		add_child(l)
		ink.append(l)
	rng.seed=2247
	for i in 470:
		drops.append(Vector3(rng.randf_range(0.,2020.),rng.randf_range(0.,1180.),rng.randf_range(.38,1.)))
	prepare_ink()
	back.draw_back(0.)
	apply_quality()
	if OS.get_cmdline_user_args().has("--collector-frames") and OS.has_feature("editor"):
		add_child(load("res://collector_frames.gd").new())
	if (OS.get_cmdline_user_args().has("--check") or OS.get_cmdline_user_args().has("--collection-check")) and OS.has_feature("editor"):
		add_child(load("res://checks.gd").new())
	if OS.get_cmdline_user_args().has("--measure"): call_deferred("measure")
	if OS.get_cmdline_user_args().has("--portraits") and OS.has_feature("editor"):
		add_child(load("res://portrait_test.gd").new())
	if testing and OS.has_feature("editor"): call_deferred("shoot")
	if OS.get_cmdline_user_args().has("--rehearse") and OS.has_feature("editor"):
		if OS.get_cmdline_user_args().has("--recital"):recital()
		add_child(load("res://rehearsal.gd").new())
func recital():
	# An editor-only performance excerpt starting just before the bridge solo.
	stage="lane"
	act=7
	x=1274.
	cam=329.
	rain=1.
	t=18.1
	lyra.facing=1
	choices={"bunChoice":1,"wireChoice":0}
	mem.meet(1,"lamp",.55)
	prepare_ink()
	talk("after","start_song")
	index=9
	back.draw_back(0.)
	travel(0.)
	director.compose(self,10.)
func letter(i,content,px,py,w,font,sz,center=false):
	var l=ink[i]
	l.text=content
	l.add_theme_font_override("font",font)
	l.add_theme_font_size_override("font_size",sz)
	l.add_theme_color_override("font_color",INK)
	l.add_theme_constant_override("line_spacing",9)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
	l.position=Vector2(px,py)
	l.size=Vector2(w,0)
	l.visible=true
func prepare_ink():
	for l in ink: l.visible=false
	if stage=="desk":
		letter(0,d.kicker,452,668,487,small,19,true)
		letter(1,d.title,443,709,503,italic,45,true)
		letter(2,d.signature,953,731,461,pen,34,true)
	if stage=="intro":
		letter(0,d.preface,293,214,600,italic,52)
		letter(1,d.firstLeaf,290,325,605,pen,30)
		letter(2,d.secondLeaf,1049,244,620,pen,30)
	if stage in ["page","home","end"] or journal:
		var start=stage=="page" or journal
		letter(0,d.pageTitle,299,228,525,italic,59)
		letter(1,d.entry if start else d.ending,302,358,590,pen,31)
		letter(2,d.pageRight if start else d.endingRight,1066,269,632,pen,31)
		if journal:
			letter(2,"\n".join(d.journal.slice(0,mini(act,9))),1046,247,650,italic,31)
			letter(3,d.steps[act],1045,722,648,italic,23)
		elif stage=="end":
			letter(3,d.signature,1059,686,560,pen,50)
func change(next,seconds=1.65,fx="wash"):
	if is_inside_tree() and DisplayServer.get_name()!="headless" and !testing:
		scene_before=ImageTexture.create_from_image(get_viewport().get_texture().get_image())
	cut=seconds
	cut_total=seconds
	transition=fx
	stage=next
	reset_motion()
	age=0.
	target=-1.
	focus=-1
	velocity=0.
	prepare_ink()
	if next in ["intro","page","popup"]: score.sound("paper")
	if next=="home": score.sound("paper",-21.,.87)
	if next=="vista": talk("vista","viewed")
	if next=="pass":
		x=240.
		cam=0.
		talk("road")
	if next=="dream": talk("dream","more")
	if next=="veil": talk("veil","finalChoice")
	if next=="home":
		rain=0.
		cold=0.
	if next=="lane": cam=clampf(x-960.,0,ROAD-1920.)
func say(s,then=""):
	lines=s.duplicate()
	index=0
	reading=0.
	after=then
	target=-1.
	velocity=0.
func talk(key,then=""):
	say(d[key],then)
	# The same places mean something different after each of the three choices.
	if key=="post" and choices.has("bunChoice"):
		lines[7]=d.bagReply[choices.bunChoice]
	if key=="after" and choices.has("bunChoice"):
		lines[5]=d.crumb[choices.bunChoice]
	if key=="cold" and choices.has("wireChoice"):
		lines[3]=d.windReply[choices.wireChoice]
	if key=="answer" and choices.has("finalChoice"):
		lines[0]=d.riverReply[choices.finalChoice]
	if key=="close" and choices.has("wireChoice"):
		lines.append(d.parting[choices.wireChoice])
func choose(k):
	options=k
	pick=0
func decide(i):
	var k=options
	options=""
	choices[k]=i
	collect.decide(k,i)
	match k:
		"bunChoice": talk("bun"+str(i),"first")
		"wireChoice": talk("wire"+str(i),"kind")
		"finalChoice":
			if i==0:
				for j in 4:
					get_tree().create_timer(.31*(j+1)).timeout.connect(chime.bind([0,2,1,3][j]))
			else: score.sound("key4",-14.,1.99)
			talk("final"+str(i),"last_song")
func proceed():
	if reading<duration():
		reading=duration()+1
		return
	reading=0
	index+=1
	if index<lines.size(): return
	lines=[]
	var a=after
	after=""
	match a:
		"bunChoice","wireChoice","finalChoice": choose(a)
		"first": learn(0)
		"second": learn(1)
		"third": set_act(3)
		"oil": set_act(4)
		"fix": set_act(5)
		"kind":
			score.sound("latch")
			mem.events[1].append("lamp")
			if choices.get('wireChoice')==0: score.sound('key0',-10.,.986)
			mem.comfort[1]+=.6
			set_act(6)
			talk("light")
		"thaw":
			reset_motion()
			x=1110.
			cam=150.
			set_act(7)
		"start_song": set_act(8)
		"more": learn(3)
		"last_song": learn(4)
		"visit": set_act(10)
		"home": change("coda",4.2)
func set_act(i):
	act=i
	if i<9: notify_line(d.journal[i-1])
func notify_line(words):
	message=words
	msg_time=4.6
func duration():
	if lines.is_empty(): return 0.
	return director.length(self)
func station():
	if stage=="pass": return 5 if x<360 and act>=7 else -1
	var best=-1
	var gap=300.
	for i in 3:
		var dist=minf(absf(x-HOMES[i]),absf(x-HOMES[i]-mem.moves[i]))
		if dist<gap:
			best=i
			gap=dist
	if absf(x-LIGHT)<263 and (act in [3,5,8] or (act>=6 and gap>=280.)): return 3
	if x>ROAD-370 and act>=6: return 4
	return best
func interact(i):
	if i<0:
		notify_line(d.steps[act] if stage=="lane" else (d.return if act>=7 else d.steps[6]))
		return
	if i==4:
		if act==6: change("pass",1.7)
		else: notify_line(d.steps[act])
		return
	if i==5:
		x=ROAD-272.
		change("lane",1.7)
		return
	if i==3:
		match act:
			3: talk("dark","oil")
			5: talk("mend","wireChoice")
			8: learn(2)
			_: 
				if act>=6: talk("lit")
				else: notify_line(d.steps[act])
		return
	lyra.facing=1 if HOMES[i]>x else -1
	var known=mem.knows(i)
	if act==0 and i==0: talk("bakery","bunChoice")
	elif act==1 and i==1: talk("post","second")
	elif act==2 and i==2: talk("library","third")
	elif act==4 and i==0: talk("oilKnown" if known else "oil","fix")
	elif act==7 and i==1: talk("near" if known else "after","start_song")
	elif act==10 and i==0: talk("familiar" if known else "close","home")
	else: say(d["repeat" if known else "stranger"][i])
	mem.meet(i,str(act),.5 if act in [1,7,10] else .16)
func learn(n):
	song=n
	cursor=0
	played=0
	replay()
func replay():
	if song<0 or phrase_gap>0. or played>=TUNES[song].size():return
	demo=1.12
	heard=0
	phrase_gap=0.
func chime(n):
	score.sound("key"+str(n),-4)
	pulse[n]=1.
	lyra.singing=1.
	lyra.instrument_note=n
	town.hear_music(x,3.8)
func pluck(n):
	if song<0 or phrase_gap>0 or played>=TUNES[song].size(): return
	if stage in ["dream","veil"]:collect.lunar_page()
	demo=0.
	chime(n)
	var notes=TUNES[song]
	if notes[played]==n: played+=1
	else: played=1 if notes[0]==n else 0
	if played==notes.size(): phrase_gap=2.85 if song>=2 else 2.18
	cursor=n
func melody(dt):
	for i in 5: pulse[i]=maxf(0,pulse[i]-dt*1.4)
	if song<0:return
	if demo>0:
		demo-=dt
		if demo<=0:
			chime(TUNES[song][heard])
			heard+=1
			if heard<TUNES[song].size(): demo=.88
	if phrase_gap>0:
		phrase_gap-=dt
		if phrase_gap<=0:
			var was=song
			song=-1
			match was:
				0,1: set_act(was+1)
				2: change("dream",3.8)
				3: change("veil",3.7)
				4:
					act=9
					lyra.facing=-1
					change("lane",4.1)
					talk("answer","visit")

func active():
	return collect.mode=="" and !paused and !journal and lines.is_empty() and !options and song<0 and cut<=0
func axis():
	var dir=float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	for id in Input.get_connected_joypads():
		var stick=Input.get_joy_axis(id,JOY_AXIS_LEFT_X)
		if absf(stick)>.23: dir=stick
		if Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_LEFT): dir=-1.
		if Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_RIGHT): dir=1.
	return dir
# Sample after camera motion, blocking, and all scripted position overrides.
func ground_speed(b,world_x,dt):
	var actual_vx=0.
	if b.visible and dt>0.:
		if ground_x.has(b):actual_vx=(world_x-ground_x[b])/dt
		ground_x[b]=world_x
	else:ground_x.erase(b)
	b.speed=0. if absf(actual_vx)<4. else actual_vx
	if b.role and absf(b.speed)>6.:b.facing=1 if b.speed>0. else -1

func travel(dt):
	if stage!=ground_stage:reset_motion()
	dt=maxf(0.,dt)
	town.step(dt,self)
	for b in actors:
		if !b.visible:
			ground_x.erase(b)
			b.stride=0.
	lyra.visible=true
	var lane=stage=="lane"
	var stop=ROAD if lane else END
	var dir=axis()
	if !active(): dir=0.
	elif dir!=0:
		target=-1.
		focus=-1
	elif target>=0:
		dir=clampf((target-x)/39.,-1.,1.)
		if absf(target-x)<6:
			target=-1.
			dir=0.
			if focus>=0:
				interact(focus)
				focus=-1
	if lockout:
		if dir<.01: lockout=false
		else: dir=0.
	if after=="thaw":velocity=0.
	velocity=move_toward(velocity,dir*(233. if Input.is_key_pressed(KEY_SHIFT) else 176.),dt*1330.)
	x=clampf(x+velocity*dt,140.,stop-140.)
	if x<=140. or x>=stop-140.:velocity=0.
	if !lane:
		cold=move_toward(cold,smoothstep(1280.,2490.,x),dt*.85)
		if x>2490. and act==6 and lines.is_empty():
			talk("cold","thaw")
			lockout=true
		if after=="thaw" and (index>3 or (index==3 and reading>2.22)):
			var last_x=x
			x=move_toward(x,1110.,dt*168.)
			velocity=(x-last_x)/maxf(.001,dt)
		if x<149 and dir<0 and act==7:
			interact(5)
			return
	elif x>=ROAD-147 and dir>0 and act==6:
		change("pass")
		return
	else: cold=move_toward(cold,0.,dt)
	if collect.live():cam=x-(537. if collect.mode=="free" else 950.)
	else: cam=lerpf(cam,clampf(x-945.+velocity*.74,0.,stop-1920.),1.-exp(-4.*dt))
	if lane and (song==2 or after in ["oil","wireChoice","kind"] or options=="wireChoice" or lines==d.light):
		x=move_toward(x,LAMP_SPOT,dt*170.)
		lyra.facing=1 if song==2 else -1
	var center=x-cam
	lyra.position=Vector2(center,933. if lane else 877.)
	ground_speed(lyra,x,dt)
	if absf(velocity)>5: lyra.facing=1 if velocity>0 else -1
	lyra.size=1.32
	lyra.wet=rain>.54
	lyra.playing=song>=0 or collect.live()
	lyra.modulate=Color.WHITE
	lyra.watching=.08*cold-.08*int(station() in [0,1,2])
	for i in 3:
		var b=actors[i+1]
		var px=HOMES[i]+mem.moves[i]
		var gap=absf(x-px)
		b.visible=lane and !collect.live() and px-cam>-200 and px-cam<2120
		var room=signf(px-x) if absf(px-x)>50 else lyra.facing
		var lean=room*maxf(0,[344.,317.,332.][i]-gap) if !lines.is_empty() or options else 0.
		var previous=ground_x.get(b,px+lean)
		var world_x=lerpf(previous,px+lean,1.-exp(-dt*12.))
		b.position=Vector2(world_x-cam,877+sin(i*3.8)*9)
		b.size=[1.12,1.21,1.08][i]
		b.calm=mem.comfort[i]
		b.watching=town.resident_watch(i)
		b.curious=1. if town.residents[i].state=="listen" else 0.
		b.forgetting=1. if town.residents[i].state=="forget" else 0.
		b.modulate=Color.WHITE
		if act>=9 and i==1 and lane:
			b.position=Vector2(1511.-cam,874.)
			b.watching=.08+.05*cos(3.*t)
			b.curious=0.
			b.forgetting=0.
		ground_speed(b,b.position.x+cam,dt)
		if b.visible and gap<460 and (!lines.is_empty() or options):
			b.facing=1 if center>b.position.x else -1
		elif b.visible and absf(b.speed)<=6. and !(act>=9 and i==1):
			b.facing=town.resident_face(i)
	for i in 3:
		var b=actors[4+i]
		var front=i==1
		var wx=town.passer_world_x(i)
		var sx=wx-cam*(1.12 if front else .91)
		b.visible=lane and !collect.live() and sx>-430 and sx<2390 and (i==0 or rain>.4)
		b.size=1.84 if front else (.69+i*.054)
		b.position=Vector2(sx,1230. if front else 860.+i*4)
		b.wet=rain>.45
		b.watching=town.passer_watch(i)
		b.curious=1. if town.passers[i].state=="listen" else 0.
		b.forgetting=1. if town.passers[i].cue=="fade" else 0.
		if !ground_x.has(b):b.facing=town.passer_face(i)
		b.z_index=4 if front else 0
		b.modulate=Color('666289',.98) if front else Color.WHITE.lerp(Color('aaaedb'),rain*.85)
		if i==2 and lane and act>=9:
			# The figure previously too distant to see comes into the lamp pool.
			var arrival=smoothstep(1.,12.8,age) if act==9 else 1.
			b.visible=true
			b.position=Vector2(712.+arrival*551.-cam,862.)
			b.size=.97
			if !ground_x.has(b):b.facing=1
			b.modulate=Color("dfdbed")
			b.watching=.051*sin(3.4*t)
			b.curious=0.
			b.forgetting=0.
		var busy=collect.live() or song>=0 or !lines.is_empty() or options!=""
		if front:
			# Umber steps down the near curb. She stays opaque all the way out.
			var clear=1.-smoothstep(480.,860.,absf(sx-center))
			umber_dip=move_toward(umber_dip,1. if busy else clear,dt*(4.2 if busy else 2.1))
			b.position.y+=smoothstep(0.,1.,umber_dip)*789.
			if b.position.y>1860.: b.visible=false
			b.modulate=Color("666289")
		elif !(i==2 and act>=9):
			var offset=0.
			if busy:
				var side=1. if i==2 else -1.
				var limits=Vector2(center-595.,center+595.)
				if sx>limits.x-90. and sx<limits.y+90.:
					offset=(limits.y if side>0 else limits.x)-sx
			crowd_drift[i]=lerpf(crowd_drift[i],offset,1.-exp(-dt*3.2))
			b.position.x+=crowd_drift[i]
		ground_speed(b,b.position.x+cam,dt)
		if b.visible and absf(b.speed)<=6. and !(i==2 and act>=9):
			b.facing=town.passer_face(i)
func _process(dt):
	dt=minf(dt,.07)
	collect.tick(dt)
	if collect.chapter():
		queue_redraw()
		top.queue_redraw()
		return
	var frozen=paused or journal or collect.blocked()
	for b in actors: b.process_mode=Node.PROCESS_MODE_DISABLED if frozen else Node.PROCESS_MODE_INHERIT
	if !frozen:
		if standalone and !collect.visit and !collect.live() and cut<=0 and stage!="desk":
			autosave+=dt
			if autosave>=25.:
				autosave=0.
				storehouse.write_slot(self,"return")
		var showing=stage=="lane" and after=="second" and index in [8,9,10]
		if showing and !handoff:
			paper_age=0.
			letter(4,d.signature,686,305,548,pen,44,true)
		if !showing and handoff: ink[4].visible=false
		handoff=showing
		if handoff:
			paper_age+=dt
			if index==9: paper_age=maxf(4.4,paper_age)
			if index>=9: collect.discover(1)
		if stage=="end":
			if age<1.13 and age+dt>=1.13:score.sound("quill",-14.)
			if age<6.4 and age+dt>=6.4:score.sound("ink",-19.)

		t+=dt
		age+=dt
		cut=maxf(0.,cut-dt)
		msg_time-=dt
		if cut<=0:
			scene_before=null
			reading+=dt
			melody(dt)
		if act>=3 and stage in TRAVEL: rain=move_toward(rain,1.,dt*.11)
		if stage in TRAVEL:
			mem.tick(dt,x,HOMES,rain,cold,stage!="lane",town.warmth_field)
			travel(dt)
		else:
			for b in actors:
				b.visible=false
				b.speed=0.
			if stage in ["dream","veil"]: mem.tick(dt,x,HOMES,1.,.8,true,0.)
		director.sound_cues(self)
	director.compose(self,dt if !frozen else 0.)
	score.mix(dt,stage,rain,cold,act,song>=0)
	var chill=clampf(cold+(0.14*rain*(1.-town.warmth_field) if stage=="lane" and rain>0.5 and act<6 else 0.)-(town.warmth_field*0.12 if stage=="lane" else 0.),0.,1.)
	veil.visible=chill>.01 and !journal
	if veil.visible: veil.material.set_shader_parameter("chill",chill)
	dust.visible=quality>0 and !journal
	dust.modulate.a=.07 if stage in TRAVEL and rain>.4 else .69
	for i in ink.size():
		if ink[i].visible:
			ink[i].material.set_shader_parameter("age",10. if journal or (stage=="end" and i<3) else maxf(0.,age-i*.42))
			ink[i].material.set_shader_parameter("loss",clampf((age-6.4)*.15,0.,1.) if i==3 and stage=="end" else 0.)
	if handoff:
		ink[4].material.set_shader_parameter("age",paper_age)
		var glance=smoothstep(.08,.6,reading) if index==9 else (1. if index>9 else 0.)
		ink[4].material.set_shader_parameter("stranger",glance)
		ink[4].material.set_shader_parameter("loss",smoothstep(.64,2.3,reading) if index==9 else (1. if index>9 else 0.))
	for i in range(5,8):
		ink[i].visible=collect.mode=="secret"
		if ink[i].visible:ink[i].material.set_shader_parameter("age",maxf(0.,collect.age-[.14,2.26,5.94][i-5]))
	back.draw_back(0. if frozen else dt)
	passage.visible=cut>0. and scene_before!=null and transition=="zoom" and !paused
	if passage.visible:
		passage.texture=scene_before
		passage.scale=Rect.size/scene_before.get_size()
		passage.material.set_shader_parameter("progress",1.-cut/cut_total)
		passage.material.set_shader_parameter("focus",Vector2(.467,.619) if stage=="vista" else Vector2(.5,.644))
	else: passage.texture=null
	light_plane.visible=stage=="lane" and !journal
	tag_plane.visible=handoff and light_plane.visible
	if light_plane.visible:light_plane.queue_redraw()
	if tag_plane.visible:tag_plane.queue_redraw()
	queue_redraw()
	top.queue_redraw()
func action():
	if stage=='popup' and age<4.83: return
	if journal:
		journal=false
		prepare_ink()
		score.sound("paper")
		return
	if !lines.is_empty():
		proceed()
		return
	if options:
		decide(pick)
		return
	if song>=0:
		pluck(cursor)
		return
	match stage:
		"desk":
			if desk_focus>=0:
				say(d.props[desk_focus])
				if desk_focus==1: chime(2)
				if desk_focus==3: collect.inspect_tulip()
			else: change("intro",2.3,"zoom")
		"intro":change("page",1.94,"turn")
		"page": change("popup",2.14,"turn")
		"popup": change("vista",4.5,"zoom")
		"vista": change("lane",3.7,"zoom")
		"lane","pass": interact(station())
		"coda":
			if age>=7.: change("home",2.7,"zoom")
		"home":
			stage="end"
			age=0.
			prepare_ink()
		"end":
			if age>23 and !exiting:
				exiting=true
				await score.shutdown()
				get_tree().reload_current_scene()
func at_desk(pos):
	if pos.x<0 or pos.y<0: return -1
	if pos.y<516 and pos.x>515 and pos.x<1336: return 0
	if pos.x<520 and pos.y<740: return 1
	if pos.x>1340 and pos.y<690: return 2
	if pos.x>1480 and pos.y>=690: return 3
	return -1
func click(pos):
	if !lines.is_empty() or journal: action()
	elif options:
		pick=0 if pos.y<892 else 1
		action()
	elif song>=0:
		if pos.y>981: replay()
		else: pluck(clampi(roundi((pos.x-music_center())/119.)+2,0,4))
	elif stage=="desk" and resume_available and pos.y>938 and pos.x>1310:
		restore_slot("return")
	elif stage=="desk" and at_desk(pos)>=0:
		var key=at_desk(pos)
		if key==1: chime(2)
		if key==3: collect.inspect_tulip()
		desk_focus=-1
		say(d.props[key])
	elif stage in TRAVEL:
		var screen_y=pos.y
		pos=to_local(pos)
		var at=pos.x+cam
		target=clampf(at,143.,(ROAD if stage=="lane" else END)-143.)
		focus=-1
		if stage=="lane":
			if absf(at-LIGHT)<104 and pos.y>265 and pos.y<885:
				focus=3
				target=LAMP_SPOT
			else:
				for i in 3:
					if absf(at-HOMES[i]-mem.moves[i])<145 and pos.y>505:
						focus=i
						target=HOMES[i]+(-234 if x<HOMES[i] else 234)
		if screen_y>969 and station()>=0:
			target=-1.
			action()
	else:
		if stage=="desk": desk_focus=-1
		action()
func _input(e):
	if e is InputEventMouseMotion:
		mouse=e.position
		if collect.mode=="rain":collect.hint_time=2.6
		collect.hovered=collect.point(e.position) if !paused else -1
		return
	if cut>0: return
	var key=0
	if e is InputEventKey and e.pressed and !e.echo:
		gamepad=false
		key=e.keycode
	elif e is InputEventJoypadButton and e.pressed:
		gamepad=true
		key={JOY_BUTTON_A:KEY_SPACE,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_X:KEY_R,JOY_BUTTON_Y:KEY_J,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_START:KEY_ESCAPE}.get(e.button_index,0)
	elif e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		gamepad=false
		if paused: menu_click(e.position)
		elif !collect.mouse_press(e.position):
			collect.focus=-1
			click(e.position)
		return
	else: return
	if collect.key(key):return
	if key==KEY_ESCAPE:
		if journal: action()
		else:
			paused=!paused
			feedback=''
			selected=0
		return
	if paused:
		menu_key(key)
		return
	if key==KEY_F11:
		fullscreen()
		return
	if key==KEY_F5:
		feedback=d.saved if storehouse.write_slot(self,"manual") else d.failed
		paused=true
		selected=1
		return
	if key==KEY_F9:
		restore_slot("manual")
		return
	if stage=="desk" and lines.is_empty():
		if key in [KEY_R,KEY_C] and resume_available:
			restore_slot("return")
			return
		if key in [KEY_LEFT,KEY_RIGHT]:
			desk_focus=posmod(desk_focus+1+(1 if key==KEY_RIGHT else -1),5)-1
			return
	if key==KEY_J:collect.focus=-1
	if key==KEY_J and stage in TRAVEL and (journal or active()):
		journal=!journal
		if journal:
			for b in actors: b.visible=false
		score.sound("paper")
		prepare_ink()
		return
	if options:
		if key in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_W,KEY_S]: pick=1-pick
		if key in [KEY_1,KEY_2]: decide(key-KEY_1)
		elif key in [KEY_SPACE,KEY_ENTER,KEY_E]: decide(pick)
		return
	if song>=0:
		if key>=KEY_1 and key<=KEY_5: pluck(key-KEY_1)
		if key==KEY_R: replay()
		if key in [KEY_LEFT,KEY_A]: cursor=posmod(cursor-1,5)
		if key in [KEY_RIGHT,KEY_D]: cursor=posmod(cursor+1,5)
	if key in [KEY_SPACE,KEY_ENTER,KEY_E]: action()
func apply_quality():
	get_viewport().msaa_2d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][quality]
	if dust:
		dust.amount_ratio=[.0,.46,1.][quality]
func fullscreen():
	var full=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and standalone and is_inside_tree() and !exiting:
		if collect.live():collect.end_live()
		if !collect.visit and stage!="desk":storehouse.write_slot(self,"return")
		finish()
func finish():
	if exiting:return
	exiting=true
	set_process_input(false)
	await score.shutdown()
	get_tree().quit(0)
func restore_slot(slot):
	if storehouse.restore(self,slot):
		score.sound("paper")
		autosave=0.
		desk_focus=-1
	else:
		paused=true
		feedback=d.failed if storehouse.exists(slot) else d.noSave
func menu_click(pos):
	if absf(pos.x-960.)<493. and pos.y>=214. and pos.y<884.:
		selected=clampi(roundi((pos.y-250.)/69.),0,8)
		menu_key(KEY_ENTER)
func menu_key(k):
	if k in [KEY_UP,KEY_W]: selected=posmod(selected-1,9)
	if k in [KEY_DOWN,KEY_S]: selected=posmod(selected+1,9)
	if k in [KEY_LEFT,KEY_RIGHT] and selected==4:
		quality=posmod(quality+(-1 if k==KEY_LEFT else 1),3)
		apply_quality()
	if k not in [KEY_ENTER,KEY_SPACE,KEY_E]: return
	feedback=""
	match selected:
		0: paused=false
		1: feedback=d.saved if storehouse.write_slot(self,"manual") else d.failed
		2: restore_slot("manual")
		3: restore_slot("return")
		4:
			quality=(quality+1)%3
			apply_quality()
		5: fullscreen()
		6:
			if !collect.visit and stage!="desk" and !storehouse.write_slot(self,"return"):
				feedback=d.failed
				return
			finish()
		7:collect.toggle()
		8:collect.turn_home(collect.visit)
func light(c,p,r,hue):
	c.draw_texture_rect(halo,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2),false,hue)
func text_at(c,s,y,font= null,sz=32,col=CREAM,cx=960.,w=1740.):
	if !font: font=roman
	c.draw_string(font,Vector2(cx-w*.5,y),s,HORIZONTAL_ALIGNMENT_CENTER,w,sz,col)
func full(c,key,mag=1.,shift=Vector2.ZERO,opacity=1.):
	c.draw_texture_rect(images[key],Rect2(Center*(1.-mag)+shift,Rect.size*mag),false,Color(1,1,1,opacity))
func lamp(c):
	var a=Vector2(LIGHT-cam,875)
	c.draw_set_transform(a)
	var lit=act>=6
	c.draw_texture_rect(images.lamp1 if lit else images.lamp0,Rect2(-68,-465,136,475),false)
	if lit:
		light(c,Vector2(0,-355),168.+sin(t*6)*9,Color("ffab394f"))
		light(c,Vector2(0,-354),65,Color("fff8b6"))
		c.draw_texture_rect(halo,Rect2(-128,-18,256,54),false,Color("ffd26877"))
		light(c,Vector2(0,-355),260.,Color('ffc35324'))
	c.draw_set_transform(Vector2.ZERO)
func address_tag(c):
	var v=1.-smoothstep(0.,.57,paper_age)
	var shift=Vector2(0.,-112.*v)
	ink[4].position=Vector2(686,277)+shift
	c.draw_texture_rect(halo,Rect2(Vector2(362,16)+shift,Vector2(1196,647)),false,Color("150e22ea"))
	var slip=Rect2(Vector2(578,157)+shift,Vector2(750,335))
	var reg=Rect2(0,277,1114,498)
	c.draw_texture_rect_region(images.keepsake,Rect2(slip.position+Vector2(-5,9),slip.size),reg,Color("19163366"))
	c.draw_texture_rect_region(images.keepsake,slip,reg)
func village(c):
	var road=stage=="lane"
	for b in actors:
		if b.visible and b.position.y<1080:
			Ground.draw(c,b,self,b.contacts)
	lyra.water(c,self)
	for i in (46 if quality>0 else 13):
		var s=fposmod(t*1.26+i*1.82,1.)
		var a=Vector2(fposmod(i*329.72-cam,1950.),808+fmod(i*87.46,277.))
		c.draw_set_transform(a,0,Vector2(1,.19))
		c.draw_arc(Vector2.ZERO,3.+s*39.,0,TAU,24,Color(.81,.89,1.,.53*rain*(1.-s)),2.8,true)
	c.draw_set_transform(Vector2.ZERO)
func _draw():
	if collect.chapter():
		collect.chapter().view.background(self,collect.chapter())
		return
	if journal: return
	match stage:
		"desk","coda":
			var z=back.scale.x*back.texture.get_width()/1920.
			var place=back.position+z*(Vector2(1642.,816.)-Center)
			draw_set_transform(place,1.22,Vector2.ONE*z)
			var crop=Rect2(1157,0,379,1024)
			draw_texture_rect_region(images.keepsake,Rect2(-49,-125,101,273),crop,Color("29101f80"))
			draw_texture_rect_region(images.keepsake,Rect2(-52,-137,101,273),crop,Color("aa91a9") if stage=="coda" else Color("ffcaa9"))
			draw_set_transform(Vector2.ZERO)
		"popup": preload("res://papercraft.gd").fold(self)
		"end":
			for i in 109:
				var u=smoothstep(5.7+drops[i].z*4.1,13.6,age)
				draw_circle(Vector2(1070+fmod(drops[i].x,442.)+48*sin(i+t)*u,743+30.*sin(i)-u*178),2.,Color(.46,.25,.11,sin(PI*u)*.6))
		"vista":
			light(self,Vector2(483.,311.),398.+sin(t)*21,Color("ffb46630"))
		"lane","pass": village(self)
		"dream","veil": preload("res://dream.gd").paint(self)
func hint(c,s):
	c.draw_texture_rect(floor_wash,Rect2(0,924,1920,156),false)
	text_at(c,s,1022,italic,32,GOLD)
func line_wrap(s,f,sz,width):
	var cache=str(f.get_instance_id())+"/"+str(sz)+"/"+str(width)+"/"+s
	if wraps.has(cache):return wraps[cache]
	var rows=[]
	var row=""
	var han=locale=="zh_CN" or s.contains("。")
	if !han:
		for word in s.split(" "):
			var test=row+" "+word if row else word
			if f.get_string_size(test,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>width and row:
				rows.append(row)
				row=word
			else:row=test
	else:
		var endmarks="，。！？；：、）》」』”……"
		for glyph in s:
			if f.get_string_size(row+glyph,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>width and row:
				var cut_at=row.length()
				if glyph in endmarks or row[-1] in "《“「（":cut_at=maxi(1,cut_at-1)
				while cut_at>1 and row[cut_at-1].unicode_at(0)<128 and glyph.unicode_at(0)<128 and row[cut_at-1]!=" ":cut_at-=1
				rows.append(row.left(cut_at))
				row=row.substr(cut_at)
			row+=glyph
	rows.append(row)
	wraps[cache]=rows
	return rows
func dialogue(c):
	var line=lines[index].split("|")
	var s=line[-1]
	var f=roman if line.size()==2 else italic
	if director.printed(self)==0: return
	var y=902.
	var px=44 if locale=="zh_CN" else 40
	var rows=line_wrap(s,f,px,1410.)
	var offset=(rows.size()-1)*26.
	c.draw_texture_rect(floor_wash,Rect2(0,638-offset,1920,450+offset),false)
	if line.size()==2: text_at(c,line[0],y-63-offset,small,32,GOLD)
	var printed=director.printed(self)
	for row in rows:
		var a=f.get_string_size(row,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		if locale=="zh_CN":c.draw_string(f,Vector2(961.-.5*a,y-offset+2.),row.left(maxi(printed,0)),HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color("140e19f8"))
		c.draw_string(f,Vector2(960.-.5*a,y-offset),row.left(maxi(printed,0)),HORIZONTAL_ALIGNMENT_LEFT,-1,px,CREAM)
		printed-=row.length()+(0 if locale=="zh_CN" else 1)
		y+=53.
	if reading>duration(): text_at(c,d.next,1032,italic,24,Color(1.,.85,.65,.82+.16*sin(t*3)))
func music_center():
	if stage=="veil": return 433.
	if stage=="dream": return 1480.
	return 1504. if x-cam<1080 else 416.
func music_view(c):
	var phrase=TUNES[song]
	var n=phrase.size()
	var anchor=music_center()
	c.draw_texture_rect(floor_wash,Rect2(0,635,1920,446),false)
	var above=stage=="lane"
	var rise=-409. if above else 0.
	c.draw_texture_rect(halo,Rect2(anchor-480,265+rise,960,823),false,Color('0e0a2bea'))
	c.draw_texture_rect(wash,Rect2(0,0,1920,287),false)
	text_at(c,d.notes[song],106,italic,45,CREAM)
	c.draw_set_transform(Vector2(0.,rise))
	for i in 5:
		var xx=anchor+(i-2)*119
		var st=pulse[i]
		if st>.02:
			for j in 13:
				var offset=Vector2(sin(j*13.4+t*1.71)*99*(1.-st),-(1.-st)*(106.+11.*j))
				c.draw_circle(Vector2(xx,677)+offset,(j%3+1)*st,Color(1.,.88,.46,st),true,-1,true)
		var color=GOLD if cursor==i or st>0.01 else Color("ceb482")
		light(c,Vector2(xx,737),65+60*st,Color(1,.65,.13,.15+st*.34))
		for j in 11:
			var a=(j/11.)
			var b=((j+1)/11.)
			var vib=st*sin(t*56.)*13.
			c.draw_line(Vector2(xx+sin(PI*a)*vib,528+a*246.),Vector2(xx+sin(PI*b)*vib,528+b*246.),color,2.+4*st,true)
		c.draw_circle(Vector2(xx,781),5.,color)
		text_at(c,str(i+1),834,roman,35,color,xx,94)
		if cursor==i: c.draw_line(Vector2(xx-18,850),Vector2(xx+18,850),GOLD,2)
	c.draw_set_transform(Vector2.ZERO)
	if !gallery:town.draw_cues(c,self)
	for i in n:
		var xx=960.+(i-(n-1)*.5)*65.
		text_at(c,str(phrase[i]+1),939,italic,41,GOLD if i<played else Color("cfbed7"),xx,55.)
		if played==i: c.draw_line(Vector2(xx-15.,953),Vector2(xx+15,953),GOLD,2.)
	text_at(c,("D-pad   ·   A     /     X   " if gamepad else "1 – 5     /     R   ")+d.listen,1023,italic,26,CREAM)
func page_turn(c,u):
	var progress=smoothstep(0.,1.,u)
	var last=[]
	for i in 85:
		var r=i/84.
		var ang=PI*progress-.47*sin(progress*PI)*sin(r*PI)
		var dx=r*781.*cos(ang)
		var lift=r*196.*sin(ang)
		var top_y=125.-lift*.485+18.*cos(PI*r)
		var bottom_y=893.-lift*.26
		var pair=[Vector2(960+dx,top_y),Vector2(960+dx*1.035,bottom_y)]
		if i:
			var a=(i-1)/84.
			var pts=PackedVector2Array([last[0],pair[0],pair[1],last[1]])
			var uv=PackedVector2Array([Vector2(.5+.39*a,.17),Vector2(.5+.39*r,.17),Vector2(.5+.39*r,.79),Vector2(.5+.39*a,.79)])
			var tone=1.-.28*sin(ang)*(.5+cos(PI*r)*.5)
			if Geometry2D.triangulate_polygon(pts).size()==6:
				c.draw_polygon(pts,PackedColorArray([Color(tone,tone,tone)]),uv,images.book)
		last=pair
func foreground(c):
	if collect.chapter():
		collect.chapter().view.overlay(self,c,collect.chapter())
		return
	if stage in TRAVEL and !journal:
		lyra.atmosphere(c)
		if !gallery:town.draw_cues(c,self)
	if stage in TRAVEL and rain>0. and !journal:
		var drip=lyra.global_position+Vector2(lyra.facing*78.,-234.)*scale.x
		var u=fposmod(t*1.54,1.)
		if !lyra.playing and cold<.12: c.draw_line(drip+Vector2(0,164*u*u),drip+Vector2(-2,164*u*u+9*u),Color(.83,.93,1.,rain*(1.-u)),2.,true)
		for i in [85,216,466][quality]:
			var v=drops[i]
			var y=fposmod(v.y+t*1110*v.z,1180.)
			var p=Vector2(fposmod(v.x-y*.32-cam*.2,2020.),y-76.)
			c.draw_line(p,p+Vector2(-11,34)*v.z,Color(.73,.86,1.,rain*v.z*.32),1.5*v.z,true)
	if gallery: return
	if collect.mode!="":
		collect.reader.draw(collect,c)
		return
	if journal:
		c.draw_texture_rect(floor_wash,Rect2(0,918,1920,162),false)
		text_at(c,d.back,1021,italic,30,CREAM)
	elif !lines.is_empty(): dialogue(c)
	elif options:
		c.draw_texture_rect(floor_wash,Rect2(0,551,1920,529),false)
		for i in 2: text_at(c,d[options][i],858+87*i,italic,43 if pick==i else 37,GOLD if pick==i else CREAM)
	elif song>=0: music_view(c)
	elif cut<=0:
		var button="A    ·    " if gamepad else "Space    ·    "
		match stage:
			"desk":
				c.draw_texture_rect(floor_wash,Rect2(0,818,1920,262),false)
				text_at(c,button+(d.read if desk_focus<0 else d.inspect),1022,italic,32,GOLD)
				if desk_focus>=0:
					light(c,[Vector2(844,251),Vector2(320,392),Vector2(1540,526),Vector2(1680,820)][desk_focus],135.,Color("ffdf8669"))
				if resume_available: text_at(c,("X" if gamepad else "R")+"   ·   "+d.resume,1020,italic,25,CREAM,1570,560)
				if age<13. and !gamepad: text_at(c,d.shortcut,1020,italic,22,CREAM,284,490)
			"intro":hint(c,button+d.more)
			"page": hint(c,button+d.turn)
			"popup":
				if age>4.83: hint(c,button+d.enter)
			"vista": hint(c,button+d.walk)
			"lane","pass":
				var who=station()
				if who>=0:
					var txt=d.people[who] if who<3 else [d.play if act==8 else d.lamp,d.leave,d.return][who-3]
					hint(c,button+txt)
				elif act==0 and age<11.: hint(c,d.pad_walk if gamepad else d.controls)
				elif msg_time<0 and absf(velocity)<1.: hint(c,d.steps[act] if stage=="lane" else (d.walkHill if act==6 else d.return))
				if msg_time>0:
					c.draw_texture_rect(wash,Rect2(0,0,1920,217),false)
					text_at(c,message,94,italic,36,Color(1.,.92,.78,minf(1.,msg_time)))
			"coda":
				if age>7.:hint(c,button+d.homeward)
			"home": hint(c,button+d.sign)
			"end":
				if age>13.8:
					c.draw_rect(Rect,Color(.025,.02,.057,smoothstep(13.8,18.9,age)))
					text_at(c,d.last,542,italic,54,Color(1.,.88,.71,smoothstep(17.6,21.5,age)))
					if age>23: text_at(c,d.again,974,italic,26,GOLD)
	if cut<=0 and !paused:collect.reader.details(collect,c)
	if cut>0 and scene_before and transition!="zoom" and !paused:
		var u=1.-cut/cut_total
		var opacity=1.-smoothstep(.06,.96,u)
		c.draw_texture_rect_region(scene_before,Rect2(0,0,1920,941),Rect2(Vector2.ZERO,scene_before.get_size()*Vector2(1.,941./1080.)),Color(1,1,1,opacity))
		for strip in 8:
			var step=strip/8.
			var from=Vector2(0.,941.+139.*step)
			var extent=Vector2(1920.,139./8.)
			var ratio=scene_before.get_size()/Rect.size
			c.draw_texture_rect_region(scene_before,Rect2(from,extent),Rect2(from*ratio,extent*ratio),Color(1,1,1,lerpf(opacity,1.-smoothstep(.0,.21,u),smoothstep(.0,.48,step))))
		if transition=="turn":
			var curl=PI*smoothstep(0.,1.,u)
			var edge=cos(curl)*711.
			c.draw_texture_rect(halo,Rect2(980.-absf(edge)*.75+edge*.62-145.,24,290.+absf(edge)*1.5,940.),false,Color(.27,.11,.086,sin(curl)*.46))
			page_turn(c,u)
	if paused: pause_view(c)
func pause_view(c):
	c.draw_rect(Rect,Color("0d0b21eb"))
	text_at(c,d.title,148,italic,63,GOLD)
	for i in 9:
		var label=d.escape if i==8 and collect.visit else d.menu[i]
		if i==4: label+="    ·    "+d.levels[quality]
		text_at(c,label,263.+69.*i,italic if selected==i else roman,41 if selected==i else 34,GOLD if selected==i else CREAM)
		if selected==i:
			for side in [-1.,1.]:
				c.draw_line(Vector2(960.+side*314.,250.+69.*i),Vector2(960.+side*421.,250.+69.*i),Color("ac8760"),1.4,true)
	if feedback: text_at(c,feedback,938,italic,31,GOLD)
	elif !gamepad: text_at(c,d.menu_keys,966,italic,25,CREAM)
	else: text_at(c,d.pad_keys,966,italic,25,CREAM)
func shoot():
	seed(5)
	var path=ProjectSettings.globalize_path("res://../proof/")
	var shots=["desk","detail","page","fold","popup","opening","vista","sun","rain","frost","music","dream","veil","coda","home","end","written","blank","journal","plucked","menu"]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--scenes="): shots=Array(arg.trim_prefix("--scenes=").split(","))
	for view in shots:
		journal=false
		stage={"answer":"lane","shelter":"lane","repair":"lane","mist":"pass","baker":"lane","invitation":"lane","dissolved":"end","signed":"end","streetlight":"lane","tulip":"desk","detail":"desk","turn":"popup","fold":"popup","opening":"vista","sun":"lane","rain":"lane","frost":"pass","music":"lane","written":"lane","blank":"lane","journal":"lane","plucked":"lane","menu":"desk"}.get(view,view)
		age={"dissolved":13.44,"signed":5.3,"fold":2.57,"end":9.69,"page":5.9}.get(view,5.)
		if view in ["opening","turn"]:
			scene_before=ImageTexture.create_from_image(get_viewport().get_texture().get_image())
			transition="zoom" if view=="opening" else "turn"
			cut_total=3.
			cut=1.9 if view=="opening" else 1.92
			if view=="turn": age=.44
		else: cut=0.
		song=2 if view=="music" else -1
		act=0 if view=="sun" else 8
		rain=0. if act==0 else 1.
		x=872. if view=="sun" else (2280. if view=="frost" else LAMP_SPOT)
		cold=.83 if view=="frost" else 0.
		cam=clampf(x-950.,0.,860. if stage=="pass" else 1430.)
		lyra.facing=-1 if view=="sun" else 1
		prepare_ink()
		paused=view=='menu'
		if paused:
			for b in actors: b.visible=false
		if view=="rain":
			act=7
			x=1252.
			cam=312.
			say([d.after[4]])
			reading=5.
		else: lines=[]
		if view in ["detail","tulip"]:
			say(d.props[1 if view=="detail" else 3])
			back.push=.93
			reading=8.
		else: back.push=0.
		journal=view=="journal"
		if journal:
			prepare_ink()
			for b in actors: b.visible=false
		if view in ["dream","veil"]:
			song=3 if view=="dream" else 4
			chime(1)
		if view=="plucked":
			song=2
			chime(3)
			lyra.singing=1.
		if view in ["baker","shelter","repair","mist","invitation","answer"]:
			if view=="answer": age=14.65
			var framing={"answer":[9,LAMP_SPOT,1.,"answer","visit",2],"baker":[0,370.,0.,"bakery","bunChoice",4],"shelter":[7,1250.,1.,"after","start_song",4],"repair":[6,LAMP_SPOT,1.,"light","",0],"mist":[6,2485.,1.,"cold","thaw",2],"invitation":[10,830.,1.,"close","home",9]}[view]
			act=framing[0]
			x=framing[1]
			rain=framing[2]
			cam=clampf(x-945.,0.,860. if stage=="pass" else 1430.)
			lyra.facing=-1 if view in ["invitation","repair","answer"] else 1
			if view=="mist": cold=.97
			talk(framing[3],framing[4])
			index=framing[5]
			reading=9.
		if view in ["written","blank"]:
			act=1
			rain=0.
			lyra.facing=1
			talk("post","second")
			x=1180.
			cam=395.
			index=8 if view=="written" else 9
			reading=4.
			await get_tree().process_frame
			await get_tree().process_frame
			for i in 31: await get_tree().process_frame
			paper_age=1.8 if view=="written" else 5.
			reading=6.
		elif lines.is_empty(): after=""
		if view in ["baker","shelter","repair","mist","invitation","answer"]:
			for i in 36: await get_tree().process_frame
		if view=="plucked":
			for hold in 43:await get_tree().process_frame
		for i in 8:
			if i==5: director.compose(self,10.)

			if view=="plucked": lyra.singing=1.
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var frame=get_viewport().get_texture().get_image()
		print(view," ",frame.get_size()," ",frame.save_png(path+view+".png"))
		if view in ["rain","sun","desk","popup","music","plucked"]:
			frame.get_region(Rect2i(618,424,684,549)).save_png(path+view+"-detail.png")
	finish()

func measure():
	# Release-build benchmark with real swapchain presentation, no disk capture.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	stage="lane"
	act=7
	rain=1.
	x=1870.
	cam=945.
	prepare_ink()
	print("DISPLAY ",get_viewport().get_texture().get_size()," ",RenderingServer.get_video_adapter_name())
	for setting in [2,0]:
		quality=setting
		apply_quality()
		for i in 70: await get_tree().process_frame
		var samples=[]
		var start=Time.get_ticks_usec()
		var last=start
		for i in 720:
			x=1730.+sin(.027*i)*403.
			velocity=190.*cos(.027*i)
			await get_tree().process_frame
			var now=Time.get_ticks_usec()
			samples.append((now-last)*.001)
			last=now
		samples.sort()
		print("BENCH ",quality," mean fps ",snappedf(720000000./(last-start),.1)," frame ms p50 ",snappedf(samples[360],.01)," p95 ",snappedf(samples[684],.01)," p99 ",snappedf(samples[712],.01))
		await RenderingServer.frame_post_draw
		print("Verification image ",get_viewport().get_texture().get_image().save_png("user://bench-"+str(setting)+".png"))
	finish()

