extends RefCounted
## Scenes change only on a page turn, an answer or a choice. The clock is for acting and sound.
const FLOW = [
	"hall","petition","name",
	"storm","lullaby","embrace","armorChoice","armor","threshold",
	"origin","sphere","duet","answer",
	"price","question","dawnChoice","gift","bow",
	"journal","snow","hearth","armorEcho","dawnEcho","confession","finale"
]
const LOCATIONS = {"hall":0,"storm":1,"origin":2,"price":3,"journal":4}
const BRANCH = {"armor":0,"gift":1,"armorEcho":0,"dawnEcho":1}
const NOTES = {"lullaby":[0,2,4],"duet":[4,2,0,3,1]}
const KEYS = [KEY_A,KEY_S,KEY_D,KEY_F,KEY_G]
const CONFIRM = [KEY_SPACE,KEY_ENTER,KEY_E]
var view = preload("res://chapters/act5_finale/act5_view.gd").new()
var books = {}
var part = ""
var place = 0
var line = 0
var choices = []
var cursor = 0
var menu = 0
var paused = false
var note = 0
var clock = 0.
var age = 0.
var ringing = 0.
var missed = 0.
var cue_delay = -1.
var response = 0.
var breath = 0.
var cat
var purr: AudioStreamPlayer
var room: AudioStreamPlayer
var sounds = preload("res://chapters/act5_finale/winter_sound.gd").new()

func _init():
	for lang in ["en","zh_CN"]:
		var path = "res://chapters/act5_finale/story_%s.json" % ("zh" if lang=="zh_CN" else "en")
		books[lang] = JSON.parse_string(FileAccess.get_file_as_string(path))

func begin(g):
	g.reset_motion()
	g.position = Vector2.ZERO
	g.scale = Vector2.ONE
	for layer in [g.back,g.light_plane,g.tag_plane,g.dust,g.veil]:layer.hide()
	for sheet in g.ink:sheet.hide()
	g.nocturne.clear()
	g.lyra.facing = 1
	g.pulse.fill(0.)
	choices = []
	clock = 0.
	paused = false
	breath = 0.
	response = 0.
	room = AudioStreamPlayer.new()
	g.add_child(room)
	cat = preload("res://comet_cat.gd").new()
	purr = AudioStreamPlayer.new()
	g.add_child(purr)
	view.setup(g)
	enter(g,"hall")
	tick(g,0.)

func finish(g):
	view.clear()
	purr.stop()
	purr.queue_free()
	purr = null
	cat = null
	room.stop()
	room.queue_free()
	room = null
	g.lyra.watching = 0.
	g.lyra.hide()
	g.nocturne.clear()
	g.lyra.forced = ""
	g.lyra.playing = false
	g.lyra.wet = false
	g.lyra.singing = 0.
	g.lyra.lighting.set_shader_parameter("rime",0.)
	g.lyra.modulate = Color.WHITE
	g.lyra.process_mode = Node.PROCESS_MODE_INHERIT
	g.back.show()
	g.pulse.fill(0.)
	g.cold = 0.
	g.rain = 0.
	paused = false

func choosing():
	return part in ["armorChoice","dawnChoice"]

func playing():
	return part in NOTES

func phrase():
	return NOTES[part]

func hearth():
	return place==4 and part not in ["journal","snow"]

func embrace():
	return (part=="embrace" and line>=2) or part in ["armorChoice","armor"]

func words(locale):
	var rows = books[locale][part]
	return rows[choices[BRANCH[part]]] if part in BRANCH else rows[line]

func last_page():
	return part=="finale"

func enter(g,next):
	part = next
	place = LOCATIONS.get(part,place)
	line = 0
	age = 0.
	note = 0
	cursor = 0
	missed = 0.
	ringing = 0.
	cue_delay = -1.
	if part in LOCATIONS:g.nocturne.clear()
	match part:
		"petition":g.score.sound("step",-9.,.74)
		"name":g.score.sound("humming",-20.,.73)
		"storm":g.score.sound("latch",-12.,.51)
		"embrace":g.score.sound("humming",-14.)
		"threshold":g.nocturne.trigger(6,3.,.5)
		"origin":g.score.sound("humming",-17.,.58)
		"sphere":g.score.sound("key4",-17.,.5)
		"price":g.score.sound("paper",-14.)
		"gift":
			# The farewell light is a reflection only. X has no playable score.
			g.nocturne.trigger(9,3.6,.53)
			if choices[1]==0:
				for n in [1,2,4]:g.score.sound("key"+str(n),-12.,.89)
				g.lyra.singing = 1.
			else:g.score.sound("paper",-21.,.74)
		"journal":g.score.sound("quill",-10.)
		"snow":
			breath = 0.
			room.stream = sounds.chains()
			room.volume_db = -18.
			room.play()
		"finale":cat.story_pose("sleep")
		"hearth":
			room.stop()
			room.stream = sounds.fire()
			room.volume_db = -15.
			room.play()
			cat.story_pose("sleep")
			purr.stream = g.collect.act3.make_purr()
			purr.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			purr.stream.loop_end = purr.stream.data.size() >> 1
			purr.volume_db = -12.
	if playing():listen(g)

func advance(g):
	if !playing() and !choosing() and part not in BRANCH and line+1<books.en[part].size():
		line += 1
		if part=="journal" and line in [2,3]:g.score.sound("quill",-13.)
		if part=="hearth":
			if line==1:cat.story_pose("wake_forget")
			if line==2:cat.story_pose("watch")
			if line==3:
				cat.story_pose("nuzzle")
				purr.play()
	elif last_page():g.collect.leave_act5(true)
	else:enter(g,FLOW[FLOW.find(part)+1])

func listen(g):
	cue_delay = -1.
	ringing = 1.
	# Aria sounds an octave below the player's answer.
	g.score.sound("key"+str(phrase()[note]),-9.,.5 if part=="duet" else 1.)

func pluck(g,n):
	g.chime(n)
	if n!=phrase()[note]:
		missed = 1.55
		cue_delay = .52
		return
	missed = 0.
	if part=="duet":
		g.nocturne.trigger(8,2.7,.64)
		response = 1.
	else:
		g.score.sound("key0",-16.,.5)
		g.score.sound("key2",-20.,.5)
	note += 1
	if note==phrase().size():advance(g)
	else:
		ringing = 0.
		cue_delay = .47

func select(g,i):
	if paused:
		paused = false
		purr.stream_paused = false
		room.stream_paused = false
		if i==1:g.collect.leave_act5(false)
	else:
		choices.append(i)
		g.score.sound("paper",-17.)
		advance(g)

func key(g,k):
	if k==KEY_F2:g.collect.toggle()
	elif k==KEY_F11:g.fullscreen()
	elif k==KEY_ESCAPE:
		paused = !paused
		purr.stream_paused = paused
		room.stream_paused = paused
		menu = 0
	elif paused or choosing():
		if k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_TAB]:
			if paused:menu = 1-menu
			else:cursor = 1-cursor
		elif k in CONFIRM:select(g,menu if paused else cursor)
		elif k in [KEY_1,KEY_2]:select(g,k-KEY_1)
	elif playing():
		var n = k-KEY_1 if k>=KEY_1 and k<=KEY_5 else KEYS.find(k)
		if k==KEY_R:listen(g)
		elif k in [KEY_LEFT,KEY_RIGHT]:cursor = posmod(cursor+(1 if k==KEY_RIGHT else -1),5)
		elif k in CONFIRM:pluck(g,cursor)
		elif n>=0:pluck(g,n)
	elif k in CONFIRM:advance(g)

func click(g,p):
	if paused or choosing():
		for i in 2:
			if view.option(i,paused).has_point(p):
				select(g,i)
				return
	elif playing():
		if view.REPLAY.has_point(p):
			listen(g)
			return
		for i in 5:
			if view.string_box(i).has_point(p):
				pluck(g,i)
				return
	else:advance(g)

func tick(g,dt):
	g.lyra.process_mode = Node.PROCESS_MODE_DISABLED if paused else Node.PROCESS_MODE_INHERIT
	if paused:return
	clock += dt
	age += dt
	g.nocturne.tick(dt)
	response = maxf(0.,response-dt*.58)
	missed = maxf(0.,missed-dt)
	ringing = maxf(0.,ringing-dt)
	for i in 5:g.pulse[i] = move_toward(g.pulse[i],0.,dt*1.8)
	if cue_delay>=0.:
		cue_delay -= dt
		if cue_delay<=0.:listen(g)
	if hearth():cat.tick(dt)
	if part=="snow":
		breath = fposmod(age,4.8)/4.8
		room.volume_db = lerpf(-18.,-80.,smoothstep(.43,.49,breath))
	g.cold = .76 if part=="snow" else .18 if place in [2,3] else .04
	g.rain = .83 if part in ["storm","lullaby"] else .23 if part=="embrace" else 0.
	var bed = ["lane","lane","dream","dream","coda"][place]
	g.score.mix(dt,bed,g.rain,g.cold,0,playing())
	stage_actor(g)
	view.animate(self)

func stage_actor(g):
	var b = g.lyra
	b.visible = !embrace() and part not in ["petition","name","origin","threshold"] and place!=4 and !(part=="bow" and line==2)
	b.wet = g.rain>.2
	b.speed = 0.
	b.playing = playing() or part in ["answer","gift","bow"]
	b.watching = .47 if part in ["gift","bow"] else 0.
	b.size = 1.57
	b.position = Vector2(567,764)
	b.modulate = Color("ffe4bd")
	var pose = 1
	if place==1:
		var company = part!="storm" or line==2 or line>=4
		b.position = Vector2(478,778) if company else Vector2(875,803)
		b.size = 2.07 if company else 1.27
		b.modulate = Color("c4d5ff")
		if playing():
			b.position = Vector2(356,797)
			b.size = 2.13
		if part=="embrace":pose = 2
	elif place in [2,3]:
		b.position = Vector2(454,765)
		b.size = 1.65
		b.modulate = Color("e6dfff")
		if part=="question" or part=="dawnChoice":pose = 2
	b.forced = b.POSES[3 if b.playing else pose]
