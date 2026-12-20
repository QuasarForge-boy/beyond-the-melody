extends RefCounted
## All page changes, including the end of blindness, require reader input.
const FLOW = [
	"hill", "conduit", "boundary",
	"corridor", "moondancerChoice", "reply", "stairs",
	"sill", "mornings", "bouquet", "dust", "tulipChoice", "farewell",
	"frame", "frameEcho", "tome", "sonata", "lucid",
	"stones", "elegy", "abyss", "sugar", "moonEcho", "tulipEcho", "finale"
]
const LOCATIONS = {"hill":0, "corridor":1, "sill":2, "frame":3, "stones":4, "sugar":5}
const BRANCH = {"reply":0, "frameEcho":0, "moonEcho":0, "farewell":1, "tulipEcho":1}
const DAYS = [1,7,14,20]
const NOTES = {"mornings":[0,2,4,3], "sonata":[2,0,3,1,4], "elegy":[4,3,1,2,0]}
const KEYS = [KEY_A,KEY_S,KEY_D,KEY_F,KEY_G]
const CONFIRM = [KEY_SPACE,KEY_ENTER,KEY_E]
var view = preload("res://chapters/act2_tulips/act2_view.gd").new()
var books = {}
var part = ""
var place = 0
var line = 0
var choices = []
var cursor = 0
var menu = 0
var paused = false
var note = 0
var blooms = 0
var warmth = 0.
var frost_level = 0.
var clock = 0.
var age = 0.
var ringing = 0.
var missed = 0.
var cue_delay = -1.

func _init():
	for lang in ["en","zh_CN"]:
		var suffix = "zh" if lang=="zh_CN" else "en"
		books[lang] = JSON.parse_string(FileAccess.get_file_as_string(
			"res://chapters/act2_tulips/story_%s.json" % suffix))

func begin(g):
	g.reset_motion()
	g.position = Vector2.ZERO
	g.scale = Vector2.ONE
	g.back.visible = false
	g.light_plane.visible = false
	g.tag_plane.visible = false
	g.dust.visible = false
	for sheet in g.ink:sheet.visible = false
	g.nocturne.clear()
	g.lyra.visible = true
	g.lyra.wet = false
	g.lyra.facing = 1
	g.pulse.fill(0.)
	choices = []
	blooms = 0
	warmth = 0.
	clock = 0.
	paused = false
	view.setup(g)
	enter(g,"hill")
	tick(g,0.)

func finish(g):
	view.clear()
	g.nocturne.clear()
	g.lyra.forced = ""
	g.lyra.playing = false
	g.lyra.singing = 0.
	g.lyra.modulate = Color.WHITE
	g.lyra.process_mode = Node.PROCESS_MODE_INHERIT
	g.back.visible = true
	g.veil.visible = false
	g.pulse.fill(0.)
	paused = false

func choosing():
	return part in ["moondancerChoice","tulipChoice"]

func playing():
	return part in NOTES

func phrase():
	return NOTES[part]

func blind():
	return part=="sonata" and note>=2

func shielded():
	return part in ["elegy","abyss"] or (part=="stones" and line>=1)

func words(locale):
	var rows = books[locale][part]
	if part in BRANCH:return rows[choices[BRANCH[part]]]
	return rows[note if part=="mornings" else line]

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
	match part:
		"hill":frost_level = 0.
		"conduit":g.score.sound("latch",-12.)
		"boundary":
			g.nocturne.clear()
			frost_level = .86
			g.score.sound("humming",-10.,.56)
		"corridor":
			frost_level = .14
			g.score.sound("paper",-13.)
		"stairs":frost_level = .6
		"sill":frost_level = .72
		"mornings","sonata","elegy":listen(g)
		"dust":g.score.sound("latch",-9.,.55)
		"frame":
			frost_level = 0.
			g.score.sound("paper",-14.)
		"lucid":
			g.nocturne.clear()
			g.score.sound("string7",-13.)
		"stones":frost_level = .39
		"abyss":
			g.nocturne.trigger(6)
			g.score.sound("splash",-7.,.48)
			g.score.sound("humming",-14.,.46)
			frost_level = .22
		"sugar":
			g.nocturne.clear()
			frost_level = .54
			g.score.sound("latch",-12.,1.3)
		"moonEcho","tulipEcho":g.score.sound("quill",-16.)

func advance(g):
	if !playing() and !choosing() and part not in BRANCH and line+1<books.en[part].size():
		line += 1
		if part=="conduit" and line==2:g.nocturne.trigger(0)
		if part=="sugar":frost_level = maxf(0.,.54-line*.11)
		if last_page():g.score.sound("ink",-14.)
	elif part=="finale":
		g.collect.leave_act2(true)
	else:
		enter(g,FLOW[FLOW.find(part)+1])

func listen(g):
	cue_delay = -1.
	ringing = 1.
	g.score.sound("key"+str(phrase()[note]),-9.)

func pluck(g,n):
	g.chime(n)
	if n!=phrase()[note]:
		missed = 1.5
		cue_delay = .48
		return
	missed = 0.
	if part=="mornings":
		blooms = DAYS[note]
		warmth = (note+1)*.25
		frost_level = .72*(1.-warmth)
		g.score.sound("string"+str(n+2),-15.)
		g.score.sound("key"+str(n),-19.,.5)
	note += 1
	if note==phrase().size():
		advance(g)
		return
	# The first two attacks sound in light. The third cue is heard in darkness.
	if part=="sonata" and note==2:g.nocturne.trigger(3)
	ringing = 0.
	cue_delay = .44

func select(g,i):
	if paused:
		paused = false
		if i==1:g.collect.leave_act2(false)
	else:
		choices.append(i)
		g.score.sound("paper",-17.)
		advance(g)

func key(g,k):
	if k==KEY_F2:g.collect.toggle()
	elif k==KEY_F11:g.fullscreen()
	elif k==KEY_ESCAPE:
		paused = !paused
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
		elif k in CONFIRM:pluck(g,phrase()[note] if part=="mornings" else cursor)
		elif n>=0:pluck(g,n)
	elif k in CONFIRM:advance(g)

func click(g,p):
	if paused or choosing():
		for i in 2:
			if view.option(i,paused).has_point(p):
				select(g,i)
				return
	elif part=="mornings":pluck(g,phrase()[note])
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
	missed = maxf(0.,missed-dt)
	ringing = maxf(0.,ringing-dt)
	for i in 5:g.pulse[i] = move_toward(g.pulse[i],0.,dt*1.8)
	if cue_delay>=0.:
		cue_delay -= dt
		if cue_delay<=0.:listen(g)
	g.cold = frost_level
	g.veil.visible = frost_level>.01
	g.veil.material.set_shader_parameter("chill",frost_level)
	var bed = ["vista","lane","desk","desk","dream","vista"][place]
	g.score.mix(dt,bed,0.,frost_level,0,playing())
	stage_actor(g)
	view.animate(self)

func stage_actor(g):
	var b = g.lyra
	var pose = [0,1,0,1,3,5][place]
	if part=="boundary" or (part=="sugar" and line==0):pose = 4
	if part in ["stairs","dust","tulipChoice","farewell"]:pose = 2
	if part=="sonata":pose = 3
	if part in ["bouquet","lucid"]:pose = 5
	b.forced = b.POSES[pose]
	b.playing = pose==3
	b.size = 1.94 if place!=4 else 1.82
	b.position = Vector2(545,757)
	b.speed = 0.
	if part=="hill":
		b.position.x = 354.+minf(age,2.)*96.
		if age<2.:b.speed = 96.
	if part in ["frame","frameEcho","tome"]:b.position.x = 366.
	if place==4:b.position = Vector2(960,693)
	if part=="sonata":b.position = Vector2(553,694)
	b.modulate = Color("fff0d5").lerp(Color("b2c8fb"),frost_level)
	if place==4:b.modulate = Color("baffec")
