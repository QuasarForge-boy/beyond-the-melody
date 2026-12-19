extends RefCounted
## Act IV. Only player input advances a page, a choice or a beat.
const FLOW = [
	"descent","aria","choir","refusal",
	"dusk","alley","guardianChoice","summons","safe",
	"storm","rescue","obelisk",
	"noon","requiem","listen","wedding","weddingChoice","blessing",
	"station","hearth","guardianEcho","weddingEcho","finale"
]
const LOCATIONS = {"descent":0,"dusk":1,"storm":2,"noon":3,"station":4}
const BRANCH = {"summons":0,"blessing":1,"guardianEcho":0,"weddingEcho":1}
const NOTES = {"choir":[0,4,2,3,1],"rescue":[1,3,2],"requiem":[2,1,4,0]}
const KEYS = [KEY_A,KEY_S,KEY_D,KEY_F,KEY_G]
const CONFIRM = [KEY_SPACE,KEY_ENTER,KEY_E]
var view = preload("res://chapters/act4_discord/act4_view.gd").new()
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
var warmth = 0.
var frost = 0.
var steps = 0.
var cat
var purr: AudioStreamPlayer
var music = []

func _init():
	for lang in ["en","zh_CN"]:
		var path = "res://chapters/act4_discord/story_%s.json" % ("zh" if lang=="zh_CN" else "en")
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
	frost = 0.
	steps = 0.
	cat = preload("res://comet_cat.gd").new()
	purr = AudioStreamPlayer.new()
	g.add_child(purr)
	view.setup(g)
	enter(g,"descent")
	tick(g,0.)

func finish(g):
	view.clear()
	purr.stop()
	purr.queue_free()
	purr = null
	cat = null
	music.clear()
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
	return part in ["guardianChoice","weddingChoice"]

func playing():
	return part in NOTES

func phrase():
	return NOTES[part]

func hearth():
	return place==4 and part!="station"

func sunlit():
	return part in ["noon","requiem","listen"]

func words(locale):
	var rows = books[locale][part]
	if part in BRANCH:return rows[choices[BRANCH[part]]]
	return rows[note if part=="rescue" else line]

func last_page():
	return part=="finale" and line==books.en.finale.size()-1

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
	warmth = 0.
	music.clear()
	if part in LOCATIONS or part in ["wedding","hearth"]:g.nocturne.clear()
	match part:
		"descent":g.nocturne.trigger(6,5.,.66)
		"aria":g.score.sound("humming",-16.,.62)
		"refusal":g.score.sound("key4",-10.,1.5)
		"dusk","wedding":g.score.sound("paper",-15.)
		"alley","storm":g.score.sound("latch",-13.,.8)
		"summons":
			if choices[0]:music = [[0.,0],[.06,2],[.11,4]]
			else:g.score.sound("latch",-8.)
		"safe":g.score.sound("step",-14.)
		"obelisk":g.score.sound("key1",-16.,.65)
		"noon":frost = .6
		"listen":frost = 1.
		"blessing":
			if choices[1]:music = [[0.,1],[.43,3],[.82,4],[1.24,2]]
			else:g.score.sound("step",-20.,1.4)
		"station":g.score.sound("latch",-19.,.67)
		"hearth":
			cat.story_pose("watch")
			purr.stream = g.collect.act3.make_purr()
			purr.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			purr.stream.loop_end = purr.stream.data.size() >> 1
			purr.volume_db = -14.
		"weddingEcho":
			if choices[1]:music = [[0.,2],[.43,1],[.82,3],[1.24,0]]
	if playing():listen(g)

func advance(g):
	if !playing() and !choosing() and part not in BRANCH and line+1<books.en[part].size():
		line += 1
		if part=="hearth":
			cat.story_pose("wake_forget" if line==1 else "nuzzle")
			if line==2:purr.play()
	elif part=="finale":g.collect.leave_act4(true)
	else:enter(g,FLOW[FLOW.find(part)+1])

func listen(g):
	cue_delay = -1.
	ringing = 1.
	g.score.sound("key"+str(phrase()[note]),-9.)

func pluck(g,n):
	g.chime(n)
	if n!=phrase()[note]:
		missed = 1.55
		cue_delay = .52
		return
	missed = 0.
	if part=="requiem":
		if note<2:
			g.nocturne.trigger(7,2.1)
			warmth = 1.
		else:
			g.nocturne.clear()
			warmth = 0.
			frost = maxf(.86,frost)
			g.score.sound("key"+str(n),-14.,.78)
	if part=="rescue":g.score.sound("step",-14.)
	note += 1
	if note==phrase().size():
		advance(g)
	else:
		ringing = 0.
		cue_delay = .45

func select(g,i):
	if paused:
		paused = false
		purr.stream_paused = false
		if i==1:g.collect.leave_act4(false)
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
		elif k in CONFIRM:pluck(g,phrase()[note] if part=="rescue" else cursor)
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
		if part=="rescue":pluck(g,phrase()[note])
	else:advance(g)

func tick(g,dt):
	g.lyra.process_mode = Node.PROCESS_MODE_DISABLED if paused else Node.PROCESS_MODE_INHERIT
	if paused:return
	clock += dt
	age += dt
	g.nocturne.tick(dt)
	while music.size() and age>=music[0][0]:
		g.chime(music.pop_front()[1])
	missed = maxf(0.,missed-dt)
	ringing = maxf(0.,ringing-dt)
	for i in 5:g.pulse[i] = move_toward(g.pulse[i],0.,dt*1.8)
	if cue_delay>=0.:
		cue_delay -= dt
		if cue_delay<=0.:listen(g)
	if hearth():cat.tick(dt)
	if part=="rescue":steps = move_toward(steps,note,dt*2.4)
	if part=="obelisk":steps = move_toward(steps,3.,dt*2.4)
	warmth = maxf(0.,warmth-dt*.52)
	var target = .96-.85*smoothstep(.05,.76,warmth) if sunlit() else .0
	frost = move_toward(frost,target,dt*(1.9 if part=="requiem" else .55))
	g.cold = frost if sunlit() else .4 if part=="station" else .14 if place==0 else 0.
	g.rain = 1. if place==2 else .54 if place==1 and part!="dusk" else 0.
	var bed = "desk" if hearth() else "dream" if place==0 else "lane" if g.rain>0. else "vista"
	g.score.mix(dt,bed,g.rain,g.cold,0,playing())
	stage_actor(g)
	view.animate(self)

func stage_actor(g):
	var b = g.lyra
	b.visible = true
	b.wet = g.rain>.35
	b.lighting.set_shader_parameter("rime",frost if sunlit() else 0.)
	b.speed = 0.
	b.playing = part in ["choir","requiem"] or hearth() or (part=="summons" and choices[0]) or (part=="blessing" and choices[1])
	var pose = 1
	b.size = 1.77
	b.position = Vector2(473,749)
	b.modulate = Color("ffebd6")
	match place:
		0:
			b.position = Vector2(544,685)
			b.size = 1.56
			b.modulate = Color("b1ffe2")
		1:
			pose = 0 if part=="dusk" else 5 if part=="safe" else 2
			if b.wet:b.modulate = Color("b8cdff")
		2:
			b.position = Vector2(356+steps*28.,757)
			b.size = 1.52
			b.modulate = Color("c7dcf6")
		3:
			pose = 4 if sunlit() else 5
			b.modulate = Color("deebff") if sunlit() else Color("c3c6f1")
		4:
			pose = 4
			if hearth():b.position = Vector2(551,773)
			else:b.size = 1.64
	b.forced = b.POSES[3 if b.playing else pose]
