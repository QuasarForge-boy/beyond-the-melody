extends Node
var g
var failures=0
func verify(yes,why):
	if !yes:
		failures+=1
		push_error(why)
	else: print("PASS ",why)
func _ready():
	g=get_parent()
	call_deferred("sweep")
func joy(button):
	var event=InputEventJoypadButton.new()
	event.button_index=button
	event.pressed=true
	g._input(event)
func sweep():
	g.storehouse.prefix="user://qa-"+str(Time.get_ticks_usec())+"-"
	g.stage="lane"
	g.act=8
	g.x=1932.
	g.rain=1.
	g.mem.meet(1,"lamp",.68)
	g.mem.tick(3.,0.,g.HOMES,1.,0.,false)
	var retained=g.mem.faces[1]
	verify(retained>.8 and retained<1.,"warmth slows an absent face")
	g.mem.tick(3.,0.,g.HOMES,1.,1.,true)
	verify(retained-g.mem.faces[1]>(1.-retained)*3.,"equal time in the cold erodes recognition faster")
	g.mem.tick(1.,0.,g.HOMES,1.,1.,true)
	verify(!g.mem.knows(1) and g.mem.events[1].has("lamp"),"frost takes the face and leaves the event")
	g.choices={"wireChoice":1,"bunChoice":0}
	g.learn(2)
	g.pluck(0)
	g.pluck(2)
	g.quality=0
	verify(g.storehouse.write_slot(g,"unit"),"bookmark write")
	g.act=1
	g.x=230.
	g.song=-1
	g.quality=2
	g.choices={}
	g.mem=g.Memory.new()
	verify(g.storehouse.restore(g,"unit") and g.x==1932. and g.act==8 and g.mem.events[1].has("lamp") and g.choices.wireChoice==1,"position, story, choice and event round trip")
	verify(g.song==2 and g.played==2 and g.quality==0,"phrase and detail level round trip")
	joy(JOY_BUTTON_DPAD_LEFT)
	joy(JOY_BUTTON_A)
	verify(g.played==3,"D-pad and primary button pluck the selected string")
	joy(JOY_BUTTON_X)
	verify(g.demo>0,"replay input")
	g.pluck(3)
	g.pluck(2)
	joy(JOY_BUTTON_X)
	g.pluck(0)
	verify(g.phrase_gap>0. and g.played==5 and g.demo<=0.,"late replay or pluck preserves the completed cadence")
	g.phrase_gap=0.
	g.song=-1
	g.demo=0.
	g.talk("post","second")
	g.index=9
	g.paper_age=4.
	verify(g.storehouse.write_slot(g,"unit"),"replace bookmark")
	g.lines=[]
	g.index=0
	verify(g.storehouse.restore(g,"unit") and g.index==9 and g.handoff and g.after=="second","dialogue and dissolving ink round trip")
	var f=FileAccess.open(g.storehouse.file("unit"),FileAccess.WRITE)
	f.store_string("short")
	f.close()
	verify(g.storehouse.restore(g,"unit") and g.played==2,"backup recovery after a truncated write")
	g.song=-1
	joy(JOY_BUTTON_Y)
	verify(g.journal,"open journal")
	joy(JOY_BUTTON_B)
	verify(!g.journal,"close journal")
	joy(JOY_BUTTON_START)
	joy(JOY_BUTTON_DPAD_DOWN)
	verify(g.paused and g.selected==1,"pause navigation")
	joy(JOY_BUTTON_B)
	g.x=235.
	g.cam=0.
	g.act=0
	g.click(Vector2(609.,716.))
	verify(g.focus==0 and g.target>0,"pointer walk to encounter")
	for i in 80: g.travel(.016)
	verify(g.after=="bunChoice" and g.lines.size()>5,"pointer opens the bakery exchange")
	g.say([g.d.close[-1]],"home")
	g.reading=15.
	g.action()
	verify(g.stage=="coda" and g.lines.is_empty(),"final exchange gives way to the silent cottage")
	g.cut=0.
	g.age=8.
	g.choices={"wireChoice":1,"finalChoice":0}
	verify(g.storehouse.write_slot(g,"unit"),"save the return to the cottage")
	g.stage="lane"
	verify(g.storehouse.restore(g,"unit") and g.stage=="coda" and g.choices.finalChoice==0,"return shot and final decision survive reload")
	g.action()
	verify(g.stage=="home","cottage to last page")
	g.cut=0.
	g.action()
	verify(g.stage=="end" and g.ink[3].visible,"signature sits on a separate layer")
	g.talk("cold","thaw")
	g.index=3
	verify(g.lines[3]==g.d.windReply[1] and g.duration()>2.3,"binding wire has a distinct memory and rest")
	g.reading=0.
	g.proceed()
	verify(g.index==3 and g.director.printed(g)==g.lines[3].length(),"a quick press completes the line without losing it")
	g.choices.wireChoice=0
	g.talk("cold","thaw")
	verify(g.lines[3]==g.d.windReply[0],"lyre wire returns as the tuning note")
	g.rain=1.
	g.score.mix(.02,"lane",1.,0.,7,false)
	g.score.sound("step")
	verify(g.score.players[(g.score.drum-1)%24].stream.resource_path.contains("splash"),"a wet hoof selects a splash take")
	for i in 390: g.score.mix(1./24.,"end",0.,0.,10,false)
	verify(g.score.envelopes.values().max()<.0004,"last page recedes to silence")
	for suffix in ["",".bak"]:
		DirAccess.remove_absolute(g.storehouse.file("unit")+suffix)
	load("res://collection_checks.gd").new().run(self)
	print("CHECKS COMPLETE ",failures," failures")
	await g.score.shutdown()
	get_tree().quit(failures)

