extends RefCounted
## This visit borrows the painted actor and audio bus. The prologue stays at
## the desk, including during OS close requests and language changes.
const FLOW = [
	"morning", "fire", "campfireChoice", "fireReply", "ashes",
	"barn", "hearth", "hearthReply", "hood",
	"boutique", "stones", "trade", "garmentChoice", "gift",
	"library", "overture", "warning",
	"forest", "dirge", "thaw", "after", "giftEcho", "fireEcho", "finale"
]
const LOCATIONS = {
	"morning":0, "fire":1, "barn":2, "hearth":3,
	"boutique":4, "library":5, "forest":6, "after":7
}
const BRANCH = {"fireReply":0, "hearthReply":0, "gift":1, "giftEcho":1, "fireEcho":0}
const NOTES = {
	"stones":[2,0,4,1], "overture":[0,3,2,4,1], "dirge":[4,2,1,0]
}
const MOTIFS = [[0,3,2], [1,3,4], [4,2,0], [0,1,0], [2,4,3]]
const KEYS = [KEY_A,KEY_S,KEY_D,KEY_F,KEY_G]
const CONFIRM = [KEY_SPACE,KEY_ENTER,KEY_E]
const REST_CHILL = .30
var view = preload("res://chapters/act1_hearth/act1_view.gd").new()
var books = {}
var part = ""
var place = 0
var line = 0
var choices = []
var cursor = 0
var movement = 0
var note = 0
var frost_level = 0.
var warmth = 0.
var clock = 0.
var weather_time = 0.
var age = 0.
var missed = 0.
var ringing = 0.
var cue_delay = -1.
var paused = false
var menu = 0
var retry = false

func _init():
	for lang in ["en","zh_CN"]:
		var suffix = "zh" if lang=="zh_CN" else "en"
		books[lang] = JSON.parse_string(FileAccess.get_file_as_string(
			"res://chapters/act1_hearth/story_%s.json" % suffix))

func begin(g):
	g.reset_motion()
	g.position = Vector2.ZERO
	g.scale = Vector2.ONE
	g.back.visible = false
	g.light_plane.visible = false
	g.tag_plane.visible = false
	view.setup(g)
	g.dust.visible = false
	for sheet in g.ink:sheet.visible = false
	g.nocturne.clear()
	choices = []
	movement = 0
	frost_level = 0.
	warmth = 0.
	clock = 0.
	weather_time = 0.
	paused = false
	retry = false
	g.lyra.visible = true
	g.lyra.wet = false
	g.lyra.facing = 1
	enter(g,"morning")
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
	return part in ["campfireChoice","garmentChoice"]

func playing():
	return part in NOTES or part=="thaw"

func phrase():
	return MOTIFS[movement] if part=="thaw" else NOTES[part]

func words(locale):
	var rows = books[locale][part]
	return rows[choices[BRANCH[part]]] if part in BRANCH else rows[line]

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
		"barn":
			frost_level = .85
			g.score.sound("latch",-11.,.74)
		"hearth":g.score.sound("key0",-14.,.78)
		"boutique":
			frost_level = 0.
			g.score.sound("string6",-13.)
		"stones":listen(g)
		"library":
			frost_level = .12
			g.score.sound("paper",-13.)
		"forest":
			g.nocturne.clear()
			frost_level = REST_CHILL
		"thaw":
			frost_level = REST_CHILL*3.
			g.nocturne.trigger(5,6.)
			g.score.sound("humming",-11.,.52)
		"fireEcho","finale":g.score.sound("quill",-15.)

func advance(g):
	if retry:
		retry = false
		return
	if !playing() and !choosing() and part not in BRANCH and line+1<books.en[part].size():
		line += 1
		if last_page():g.score.sound("ink",-14.)
		return
	if part=="finale":
		g.collect.leave_act1(true)
		return
	enter(g,FLOW[FLOW.find(part)+1])

func listen(g):
	cue_delay = -1.
	ringing = 1.
	g.score.sound("key"+str(phrase()[note]),-8.)

func pluck(g,n):
	g.chime(n)
	if n!=phrase()[note]:
		missed = 1.65
		if part=="stones":cue_delay = .55
		return
	missed = 0.
	note += 1
	if part=="stones":
		g.score.sound("key"+str(n),-14.,2.)
		if note<4:cue_delay = .52
	elif part=="overture":
		g.nocturne.trigger(0,5.,note/5.)
		if note==5:g.score.sound("humming",-19.,.66)
	if note<phrase().size():return
	if part=="thaw":
		g.nocturne.trigger(movement,4.5)
		g.score.sound("key"+str(n),-14.,2.)
		frost_level = maxf(.04,frost_level-.2) # The last ice yields only to the Waltz.
		movement += 1
		note = 0
		if movement<MOTIFS.size():return
		frost_level = 0.
	advance(g)

func select(g,i):
	if paused:
		paused = false
		if i==1:g.collect.leave_act1(false)
	else:
		choices.append(i)
		g.score.sound("paper",-17.)
		advance(g)

func key(g,k):
	if k==KEY_F2:
		g.collect.toggle()
	elif k==KEY_F11:
		g.fullscreen()
	elif k==KEY_ESCAPE:
		paused = !paused
		menu = 0
	elif paused or choosing():
		if k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_TAB]:
			if paused:menu = 1-menu
			else:cursor = 1-cursor
		elif k in CONFIRM:select(g,menu if paused else cursor)
		elif k in [KEY_1,KEY_2]:select(g,k-KEY_1)
	elif playing() and !retry:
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
	elif playing() and !retry:
		if view.REPLAY.has_point(p) or (part=="stones" and p.distance_to(view.stone(self,note))<110.):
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
	var slow = g.nocturne.banner if g.nocturne.active==2 else 0.
	weather_time += dt*(1.-.86*slow)
	missed = maxf(0.,missed-dt)
	ringing = maxf(0.,ringing-dt)
	for i in 5:g.pulse[i] = move_toward(g.pulse[i],0.,dt*1.8)
	if cue_delay>=0.:
		cue_delay -= dt
		if cue_delay<=0.:listen(g)
	if place==3:
		warmth = minf(1.,warmth+dt*.25)
		frost_level = .85*(1.-smoothstep(0.,1.,warmth))
	if part=="thaw" and !retry:
		frost_level += dt*.009
		if frost_level>=1.:
			retry = true
			frost_level = .62
			note = 0
			missed = 0.
	g.cold = frost_level
	g.veil.visible = frost_level>.01
	g.veil.material.set_shader_parameter("chill",frost_level)
	var bed = ["vista","lane","pass","desk","desk","lane","pass","dream"][place]
	g.score.mix(dt,bed,0.,frost_level,0,playing())
	stage_actor(g)
	view.animate(self)

func stage_actor(g):
	var b = g.lyra
	var pose = [0,1,4,2,0,1,4,5][place]
	if place==0 and line>=4:pose = 1
	if place==3 and warmth>.64:pose = 0
	if playing():pose = 4 if part=="thaw" and movement<2 else 3
	if part=="warning":pose = 2
	b.forced = b.POSES[pose]
	b.playing = pose==3
	b.size = 2.24 if b.playing else 2.
	b.position = Vector2(490 if place==4 or playing() else 636,774)
	if place==4:b.position = Vector2(337,720)
	if place==0 or place==5:b.position.y = 795
	b.speed = 0.
	if place==0:
		b.speed = 105. if age<3. else 0.
		b.position.x = 430.+minf(age,3.)*105.
	if place==7:b.position.x = 766.
	var tint = Color("fff1da")
	if place==3:tint = Color("ccd8ff").lerp(Color("ffdea5"),warmth)
	if place>=5:tint = Color("d1dafa").lerp(Color("fff1dd"),.75 if place==7 else 0.)
	b.modulate = tint
