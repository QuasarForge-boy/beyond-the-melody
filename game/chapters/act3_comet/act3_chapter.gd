extends RefCounted
## The archive, its two scores and the kitten all wait for a reader.
const FLOW = [
	"archive", "cemetery", "granite", "graniteChoice", "reply",
	"cellar", "cipher", "tomb", "sanctuary", "carry", "comet", "nuzzle", "cometChoice", "nest",
	"theatre", "lens", "bridge", "answer", "graniteEcho", "cometEcho", "finale"
]
const LOCATIONS = {"archive":0, "cemetery":1, "cellar":2, "sanctuary":3, "theatre":4}
const BRANCH = {"reply":0, "carry":0, "graniteEcho":0, "nest":1, "cometEcho":1}
const NOTES = {"cipher":[1,3,2,4], "bridge":[0,2,4,3,1]}
const KEYS = [KEY_A,KEY_S,KEY_D,KEY_F,KEY_G]
const CONFIRM = [KEY_SPACE,KEY_ENTER,KEY_E]
var view = preload("res://chapters/act3_comet/act3_view.gd").new()
var books = {}
var part = ""
var place = 0
var line = 0
var choices = []
var cursor = 0
var menu = 0
var paused = false
var note = 0
var cat
var purr: AudioStreamPlayer
var clock = 0.
var age = 0.
var ringing = 0.
var missed = 0.
var cue_delay = -1.

func _init():
	for lang in ["en","zh_CN"]:
		var suffix = "zh" if lang=="zh_CN" else "en"
		books[lang] = JSON.parse_string(FileAccess.get_file_as_string(
			"res://chapters/act3_comet/story_%s.json" % suffix))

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
	g.lyra.visible = false
	g.veil.visible = false
	g.lyra.wet = false
	g.lyra.facing = 1
	g.pulse.fill(0.)
	choices = []
	cat = preload("res://comet_cat.gd").new()
	purr = AudioStreamPlayer.new()
	g.add_child(purr)
	clock = 0.
	paused = false
	view.setup(g)
	enter(g,"archive")
	tick(g,0.)

func finish(g):
	view.clear()
	purr.stop()
	purr.queue_free()
	purr = null
	cat = null
	g.lyra.visible = false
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
	return part in ["graniteChoice","cometChoice"]

func playing():
	return part in NOTES

func phrase():
	return NOTES[part]

func sphere():
	return part in ["lens","bridge","answer"]

func rings():
	if part=="answer":return NOTES.bridge.size()
	return note if part=="bridge" else 0

func hearth():
	return part in ["comet","nuzzle","cometChoice","nest","graniteEcho","cometEcho","finale"]

func words(locale):
	var rows = books[locale][part]
	if part in BRANCH:return rows[choices[BRANCH[part]]]
	return rows[note if part=="cipher" else line]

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
		"archive","granite","cellar":g.score.sound("paper",-15.)
		"cemetery","sanctuary","graniteEcho":
			g.nocturne.clear()
			g.score.sound("latch",-18.)
			if part in ["sanctuary","graniteEcho"]:cat.story_pose("watch")
			if part=="graniteEcho":purr.play()
		"cipher":listen(g)
		"bridge":
			g.nocturne.clear()
			listen(g)
		"reply":
			if choices[0]==1:g.score.sound("humming",-17.)
		"nuzzle":
			cat.story_pose("nuzzle")
			purr.stream = make_purr()
			purr.volume_db = -12.
			purr.play()
		"theatre":purr.stop()
		"lens":g.nocturne.trigger(7)
		"answer":
			g.nocturne.trigger(8)
			g.score.sound("humming",-15.,.75)

# A soft throat pulse with a slower breath envelope, generated in memory.
func make_purr():
	var wave = AudioStreamWAV.new()
	wave.mix_rate = 22050
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	var data = PackedByteArray()
	var count = wave.mix_rate*3
	data.resize(count*2)
	for i in count:
		var t = float(i)/wave.mix_rate
		var phase = TAU*25.*t+.7*sin(t*5.)
		var breath = sin(PI*t/3.)*(.62+.38*cos(t*5.))
		var buzz = sin(phase*3.)+.5*sin(phase*5.)+.3*sin(phase*8.)
		data.encode_s16(i*2,roundi(16000.*breath*buzz*(.6+.4*cos(phase))))
	wave.data = data
	return wave

func advance(g):
	if !playing() and !choosing() and part not in BRANCH and line+1<books.en[part].size():
		line += 1
		if part=="comet":
			cat.story_pose("wake_forget")
			g.score.sound("ink",-22.)
		if part=="archive" and line==5:g.nocturne.trigger(0)
	elif part=="finale":
		g.collect.leave_act3(true)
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
	if part=="cipher":g.nocturne.trigger(7)
	note += 1
	if note==phrase().size():
		advance(g)
		return
	ringing = 0.
	cue_delay = .44

func select(g,i):
	if paused:
		paused = false
		purr.stream_paused = false
		if i==1:g.collect.leave_act3(false)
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
		elif k in CONFIRM:pluck(g,cursor)
		elif n>=0:pluck(g,n)
	elif k in CONFIRM or (part=="comet" and k==KEY_C):advance(g)

func click(g,p):
	if paused or choosing():
		for i in 2:
			if view.option(i,paused).has_point(p):
				select(g,i)
				return
	elif part=="comet":
		if view.cat_hit(self,p):advance(g)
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
	if hearth() or part=="sanctuary":cat.tick(dt)
	g.cold = .18 if sphere() else 0.
	var bed = "dream" if sphere() else "vista" if part in ["cemetery","sanctuary"] else "desk"
	g.score.mix(dt,bed,0.,g.cold,0,playing())
	stage_actor(g)
	view.animate(self)

func stage_actor(g):
	var b = g.lyra
	b.visible = place!=0
	b.playing = playing() or sphere() or (part=="reply" and choices[0]==1)
	var pose = 1 if place in [1,2] or part=="comet" else 0
	if hearth() and part!="comet":pose = 5
	b.forced = b.POSES[3 if b.playing else pose]
	b.speed = 0.
	b.size = 1.85
	b.position = Vector2(462,740)
	if part=="theatre":
		b.size = 1.56
		b.position.x = 323
	if hearth():b.position = Vector2(514,764)
	if sphere():
		b.position = Vector2(960,651)
		b.size = 1.68
	b.modulate = Color("b5dfff") if sphere() else Color("fff2dc")
