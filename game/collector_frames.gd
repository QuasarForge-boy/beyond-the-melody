extends Node
var g
var s
var folder
var counts=0
func _ready():
	get_window().size=Vector2i(1920,1080)
	g=get_parent()
	s=g.collect
	folder=ProjectSettings.globalize_path("res://../proof/collector/")
	DirAccess.make_dir_recursive_absolute(folder)
	g.set_process_input(false)
	call_deferred("session")
func shot(id,hold=6):
	for i in hold:await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img=get_viewport().get_texture().get_image()
	if img.get_size()!=Vector2i(1920,1080):
		push_error(id+" unexpected frame size "+str(img.get_size()))
		get_tree().quit(1)
		return
	var result=img.save_png(folder+id+".png")
	if result!=OK:
		push_error(id)
		get_tree().quit(1)
		return
	print("FRAME ",id," ",result)
	counts+=1
static func icons(path):
	var source=FileAccess.get_file_as_bytes("res://lyre.svg")
	for px in [512,64]:
		var icon=Image.new()
		if icon.load_svg_from_buffer(source,px/512.)!=OK or icon.get_size()!=Vector2i(px,px):return false
		if icon.save_png(path+"icon-%d.png"%px)!=OK:return false
		print("ICON ",px)
	return true

func session():
	if !icons(folder):
		push_error("Hand-lyre render failed")
		get_tree().quit(1)
		return
	seed(424)
	if OS.get_cmdline_user_args().has("--act5-only"):
		g.cut=0.
		s.turn_home()
		await act5_frames()
		g.finish()
		return
	if OS.get_cmdline_user_args().has("--act4-only"):
		g.cut=0.
		s.turn_home()
		await act4_frames()
		g.finish()
		return
	g.age=7.
	await shot("menu")
	s.open("lore")
	await shot("lore")
	s.open("tribute")
	await shot("credits")
	s.activate(0)
	await shot("tribute2")
	s.back()
	s.back()
	g.action()
	g.cut=0.
	g.age=8.
	await shot("epigraph")
	s.turn_home()
	s.open("gallery")
	await shot("gallery")
	s.open("room")
	s.hear(3)
	await shot("room",31)
	s.back()
	s.back()
	s.open("folio")
	s.item=7
	s.focus=7
	await shot("folio-locked")
	s.back()
	s.open("free")
	s.pluck(0)
	await shot("free-cottage",42)
	s.pluck(4)
	s.seat_at(1)
	s.pluck(2)
	for i in 32:await get_tree().process_frame
	s.pluck(1)
	for i in 14:await get_tree().process_frame
	s.pluck(7)
	await shot("free-bridge",9)
	s.back()
	s.open("rain")
	s.rest=0.
	await shot("ambience",167)
	for scene in ["bridge","dream"]:
		s.key(KEY_TAB)
		await shot("ambience-"+scene,166)
	s.back()
	s.open("folio")
	s.hear(7)
	s.focus=7
	await shot("folio",14)
	s.back()
	for i in [0,1,2,3,4,6]:s.discover(i)
	for i in 3:s.decide(s.PATHS[i],i%2)
	s.open("gallery")
	await shot("routes")
	s.open("archive")
	s.item=0
	s.focus=0
	await shot("keepsakes")
	s.open("secret")
	s.age=8.
	await shot("secret")
	s.turn_home()
	g.back.push=1.
	g.desk_focus=3
	g.action()
	await shot("tulip",24)
	s.turn_home()
	s.jump(3)
	g.cut=0.
	s.still=3.99
	await shot("star",70)
	s.turn_home()
	s.toggle()
	await shot("menu-zh")
	for key in ["lore","tribute","gallery","room","folio","archive","secret","free"]:
		s.open(key)
		if key in ["room","folio"]:s.focus=7;s.hear(7)
		if key=="secret":s.age=8.
		if key=="archive":s.item=0;s.focus=0
		if key=="free":s.pluck(3)
		await shot(key+"-zh",42 if key=="free" else 8)
		if key=="tribute":
			s.activate(0)
			await shot("tribute2-zh")
		if key=="free":
			s.key(KEY_TAB)
			s.key(KEY_Q)
			for i in 3:s.pluck(s.guide_note(s.next_note))
			await shot("free-guide-zh",12)
		if key=="archive":
			s.item=s.LUNAR
			s.focus=s.item
			await shot("lunar-zh")
		s.back()
	g.action()
	g.cut=0.
	g.age=8.
	await shot("epigraph-zh")
	g.action()
	g.cut=0.
	g.age=8.
	await shot("page-zh")
	s.jump(2)
	g.cut=0.
	g.talk("after","start_song")
	g.index=2
	g.reading=12.
	g.director.compose(g,8.)
	await shot("dialogue-zh",26)
	g.paused=true
	g.selected=7
	await shot("settings-zh")
	g.paused=false
	g.lines=[]
	g.after=""
	g.journal=true
	for b in g.actors:b.visible=false
	g.prepare_ink()
	await shot("journal-zh")
	g.journal=false
	g.prepare_ink()
	g.talk("post","second")
	g.index=9
	g.reading=.61
	g.director.compose(g,8.)
	await shot("glance",9)
	s.turn_home()
	g.stage="end"
	g.age=6.
	g.prepare_ink()
	await shot("end-zh")
	s.turn_home()
	if g.locale!="zh_CN":s.toggle()
	s.open("rain")
	s.pluck(2)
	await shot("ambience-zh",95)
	s.key(KEY_S)
	s.key(KEY_C)
	await shot("ambience-snow-comet",75)
	s.back()
	s.open("free",1)
	g.nocturne.trigger(7)
	await shot("free-nocturne-zh",72)
	s.back()
	await act1_frames()
	await act2_frames()
	await act3_frames()
	await act4_frames()
	await act5_frames()
	print("COLLECTOR FRAMES ",counts)
	g.finish()


# Follow the same page turns and score as the reader. Only the camera waits.
func act1_frames():
	s.open("gallery")
	s.key(KEY_1)
	var a=s.act1
	for step in 120:
		if s.mode!="act1":
			if !s.act1_done or !s.home():
				push_error("Chapter capture failed to complete")
				get_tree().quit(1)
			return
		if a.line==0 and a.note==0:
			match a.part:
				"morning":await shot("act1-morning-zh",48)
				"fire":await shot("act1-bonfire-zh",26)
				"barn":await shot("act1-barn-zh",30)
				"hearth":await shot("act1-hearth-zh",137)
				"warning":await shot("act1-overture-zh",46)
				"thaw":
					if a.movement==0:await shot("act1-frost-zh",58)
				"finale":await shot("act1-finale-zh",55)
		if a.part=="stones" and a.note==1:await shot("act1-stones-zh",43)
		if a.choosing():s.key(KEY_1)
		elif a.playing():s.key(KEY_1+a.phrase()[a.note])
		else:s.key(KEY_SPACE)
		await get_tree().process_frame
	push_error("Act I did not return to the desk")
	get_tree().quit(1)

func act2_frames():
	if g.locale!="zh_CN":s.toggle()
	s.key(KEY_G)
	s.key(KEY_2)
	var a=s.act2
	var before=counts
	for step in 140:
		if s.mode!="act2":break
		if a.line==0:
			match a.part:
				"hill","conduit","sugar","tome","sill","farewell":await shot("act2-"+a.part+"-zh",52)
				"mornings":
					if a.note>0:await shot("act2-day-"+str(a.blooms)+"-zh",44)
				"bouquet":await shot("act2-tulips-zh",66)
				"frame":await shot("act2-frame-zh",46)
				"sonata":
					if a.note==3:await shot("act2-darkness-zh",42)
				"abyss":await shot("act2-abyss-zh",95)
		if a.choosing():s.key(KEY_1)
		elif a.playing():s.key(KEY_1+a.phrase()[a.note])
		else:s.key(KEY_SPACE)
		await get_tree().process_frame
	if counts!=before+13 or !s.act2_done or !s.home() or s.mode!="":
		push_error("Act II capture incomplete")
		get_tree().quit(1)

func act3_frames():
	if g.locale!="zh_CN":s.toggle()
	s.key(KEY_G)
	s.key(KEY_3)
	var a=s.act3
	var before=counts
	for step in 130:
		if s.mode!="act3":break
		match a.part:
			"archive":
				if a.line==3:await shot("act3-archive-zh",54)
			"cemetery":
				if a.line==1:await shot("act3-cemetery-zh",34)
			"granite":
				if a.line==0:await shot("act3-granite-zh",53)
			"cipher":
				if a.note==2:await shot("act3-magenta-zh",48)
			"sanctuary":
				if a.line==0:await shot("act3-sanctuary-zh",42)
			"comet":
				if a.line==1:await shot("act3-comet-zh",42)
			"nuzzle":await shot("act3-nuzzle-zh",78)
			"theatre":
				if a.line==4:await shot("act3-theatre-zh",34)
			"bridge":
				if a.note==4:await shot("act3-sphere-zh",62)
			"answer":
				if a.line==1:await shot("act3-answer-zh",68)
		if a.choosing():s.key(KEY_1)
		elif a.playing():s.key(KEY_1+a.phrase()[a.note])
		elif a.part=="comet":s.key(KEY_C)
		else:s.key(KEY_SPACE)
		await get_tree().process_frame
	if counts!=before+10 or !s.act3_done or !s.home() or s.mode!="":
		push_error("Act III capture incomplete")
		get_tree().quit(1)

func act4_frames():
	if g.locale!="zh_CN":s.toggle()
	s.key(KEY_G)
	s.key(KEY_4)
	var a=s.act4
	var before=counts
	# Each key designates one player-held page or musical beat.
	var pages={
		"aria:1":"aria", "choir:2":"stand", "dusk:3":"dusk",
		"alley:1":"alley", "guardianChoice:0":"guardian",
		"rescue:1":"rescue", "obelisk:0":"arrival", "obelisk:4":"discord",
		"listen:2":"confession","noon:1":"frost", "requiem:2":"thaw", "requiem:3":"slip",
		"wedding:1":"wedding", "station:3":"station", "hearth:2":"hearth"
	}
	for step in 132:
		if s.mode!="act4":break
		var id=a.part+":"+str(a.note if a.playing() else a.line)
		if pages.has(id):await shot("act4-"+pages[id]+"-zh",76 if a.hearth() else 29 if a.playing() else 51)
		if id in ["guardianChoice:0","obelisk:4","weddingChoice:0","finale:1"]:
			s.key(KEY_F2)
			await shot("act4-"+a.part+"-en",7)
			s.key(KEY_F2)
		if a.choosing():s.key(KEY_2)
		elif a.playing():s.key(KEY_1+a.phrase()[a.note])
		else:s.key(KEY_SPACE)
		await get_tree().process_frame
	if counts!=before+pages.size()+4 or !s.act4_done or !s.home() or s.mode!="":
		push_error("Act IV capture incomplete")
		get_tree().quit(1)

func act5_frames():
	if g.locale!="zh_CN":s.toggle()
	s.key(KEY_G)
	s.key(KEY_5)
	var a=s.act5
	var before=counts
	var pages={
		"hall:1":"aisle", "petition:1":"hall", "name:1":"name",
		"storm:2":"rainbow","storm:3":"chariot", "embrace:1":"pinkie", "hearth:0":"sleep", "answer:0":"echo", "lullaby:1":"lullaby", "embrace:6":"smile",
		"armorChoice:0":"armor", "sphere:4":"sphere", "duet:3":"duet",
		"price:6":"price", "dawnChoice:0":"choice", "gift:0":"gift", "bow:1":"bow",
		"journal:2":"lantern", "snow:0":"snow", "hearth:1":"comet", "hearth:3":"hearth",
		"confession:0":"confession", "finale:0":"finale"
	}
	var english=["lullaby:1","armorChoice:0","duet:2","dawnChoice:0","journal:3","finale:0"]
	for step in 155:
		if s.mode!="act5":break
		var id=a.part+":"+str(a.note if a.playing() else a.line)
		if id=="duet:0":
			await shot("act5-flute-bow-zh",6)
			await shot("act5-flute-rise-zh",8)
			await shot("act5-flute-call-zh",9)
		if id=="price:0":
			await shot("act5-flute-lower-zh",13)
			await shot("act5-flute-rest-zh",25)
		if pages.has(id):
			var hold=107 if a.part in ["sphere","hearth","name","bow"] else 42 if a.playing() else 56
			await shot("act5-"+pages[id]+"-zh",hold)
		if id in english:
			s.key(KEY_F2)
			await shot("act5-"+a.part+"-en",41 if a.playing() else 9)
			s.key(KEY_F2)
		if a.choosing():s.key(KEY_1 if a.part=="dawnChoice" else KEY_2)
		elif a.playing():s.key(KEY_1+a.phrase()[a.note])
		else:s.key(KEY_SPACE)
		await get_tree().process_frame
	if counts!=before+pages.size()+english.size()+5 or !s.act5_done or !s.home() or s.mode!="":
		push_error("Act V capture incomplete")
		get_tree().quit(1)
