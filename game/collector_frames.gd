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
	if result!=OK:push_error(id)
	print("FRAME ",id," ",result)
	counts+=1
func session():
	seed(424)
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
	await shot("free-cottage",19)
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
		await shot(key+"-zh",8)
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
	s.key(KEY_S)
	s.key(KEY_C)
	await shot("ambience-snow-comet",75)
	s.back()
	s.open("free",1)
	g.nocturne.trigger(7)
	await shot("free-nocturne-zh",72)
	s.back()
	print("COLLECTOR FRAMES ",counts)
	g.finish()

