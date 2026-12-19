extends Node
## The three musical layers share a 64-second performance. The glass, distant
## room and wet street run on different clocks, so a rain tap or voice doesn't
## recur at the same point in the tune. All effects use separate musical takes.
const BEDS = ["bow","lace","air","glass","water","voices","wind"]
const TAKES = {
	"paper":["paper","paper2","paper3"],
	"step":["step","step2","step3","step4"],
	"splash":["splash","splash2","splash3","splash4"],
	"latch":["latch","latch2"],
	"quill":["quill","quill2"],
	"ink":["ink","ink2"]
}
var catalogue=JSON.parse_string(FileAccess.get_file_as_string("res://story/repertoire.json"))
var solo=AudioStreamPlayer.new()
var outgoing=AudioStreamPlayer.new()
var fade=0.
var previous_gain=0.
var track=-1
var beat=-1
var picked=-1
var playtime=0.
var studio=""
var stems = {}
var bank = {}
var variations = {}
var previous = {}
var envelopes = {}
var players = []
var drum = 0
var wetness = 0.
var locale_stage = ""
var elapsed = 0.
var quiet = 0.
var note_age = 8.
var spice = RandomNumberGenerator.new()
var closing = false
var release_at = 0
var release_frame = 0

func _ready():
	add_child(solo)
	add_child(outgoing)
	for id in range(10):
		var key=("string"+str(id)) if id<8 else ["brook","humming"][id-8]
		bank[key]=load("res://sound/"+key+".ogg")
	spice.randomize()
	variations = TAKES.duplicate(true)
	for i in 5:
		var n = "key"+str(i)
		variations[n]=[n,n+"b",n+"c"]
	for group in variations:
		for k in variations[group]:
			bank[k] = load("res://sound/"+k+".ogg")
	for k in BEDS:
		var stem = AudioStreamPlayer.new()
		add_child(stem)
		stem.stream = load("res://sound/"+k+".ogg")
		stem.stream.loop = true
		stem.volume_db = -80.
		stems[k] = stem
		envelopes[k] = 0.
	# Start the synchronous music together after every file is resident.
	for k in BEDS: stems[k].play()
	for i in 24:
		var voice = AudioStreamPlayer.new()
		add_child(voice)
		players.append(voice)

func stop_piece():
	fade=0.
	outgoing.stop()
	solo.stop()
	track=-1
	beat=-1
	picked=-1
	playtime=0.
func play_piece(i):
	if studio=="rain" and track>=0:
		var spare=outgoing
		outgoing=solo
		solo=spare
		solo.stop()
		previous_gain=outgoing.volume_linear
		fade=1.
		beat=-1
		picked=-1
		playtime=0.
	else:stop_piece()
	track=i
	solo.stream=load("res://sound/folio"+str(track)+".ogg")
	solo.volume_db=-80. if fade>0. else (-13. if studio=="rain" else -4.)
	solo.play()
func advance_piece(dt):
	picked=-1
	if track<0 or closing:return
	if fade>0.:
		fade=maxf(0.,fade-dt*1.6)
		outgoing.volume_linear=previous_gain*smoothstep(0.,1.,fade)
		solo.volume_linear=db_to_linear(-13.)*smoothstep(0.,1.,1.-fade)
		if fade<=0.:outgoing.stop()
	var song=catalogue[track]
	playtime+=dt
	if DisplayServer.get_name()!="headless" and solo.playing:
		playtime=maxf(0.,solo.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency())
	while beat+1<song.cues.size() and song.cues[beat+1][0]<=playtime:
		beat+=1
		picked=int(song.cues[beat][1])
	if playtime>=song.seconds or (playtime>.35 and !solo.playing and DisplayServer.get_name()!="headless"):
		stop_piece()
func variation(group):
	var takes = variations[group]
	var last = previous.get(group,-1)
	var i = spice.randi_range(0,takes.size()-1)
	if last==i: i=(i+spice.randi_range(1,takes.size()-1))%takes.size()
	previous[group] = i
	return takes[i]

func sound(k,db=-7.0,pitch=1.0):
	if closing or players.is_empty(): return
	var group = k
	if k=="step" and (wetness>.55 or (wetness>.16 and spice.randf()<wetness)):
		group="splash"
	if !variations.has(group) and !bank.has(group):
		push_warning("Unknown journal sound "+str(group))
		return
	var name_key = variation(group) if variations.has(group) else group
	var gain = float(db)
	if group.begins_with("key") or group.begins_with("string"):
		# Fingers touching the same string again damp its old vibration.
		# A very fast sweep uses a gentler attack, with exact tuning preserved.
		for v in players:
			if v.playing and v.get_meta("phrase","")==group:
				v.volume_db=maxf(-75.,v.volume_db-9.)
		gain-=3.7*(1.-smoothstep(.045,.32,note_age))
		gain+=spice.randf_range(-.62,.16)
		note_age=0.
	elif group in ["step","splash"]:
		gain+=spice.randf_range(-.3,1.4)
		if group=="splash": gain+=1.2
		gain-=quiet*10.
	elif group=="paper":
		pitch*=spice.randf_range(.961,1.028)
		gain-=1.
	elif group=="quill":
		pitch*=spice.randf_range(.97,1.03)
	var p = players[drum%players.size()]
	drum+=1
	p.stop()
	p.stream = bank[name_key]
	p.set_meta("phrase",group)
	p.pitch_scale = pitch
	p.volume_db = gain
	p.play()

func release_streams():
	if closing: return
	closing = true
	for p in get_children():
		if p is AudioStreamPlayer:
			p.stop()
			p.stream = null
	players.clear()
	stems.clear()
	bank.clear()
	# A stopped voice is retired by the mixer on its own clock. At fixed FPS
	# an entire simulated second may elapse between two actual mix buffers.
	release_at = Time.get_ticks_msec() + 240
	release_frame = Engine.get_process_frames() + 3

func shutdown():
	release_streams()
	# Multiple quit requests share the same deadline and release only once.
	while is_inside_tree() and (Time.get_ticks_msec() < release_at or Engine.get_process_frames() < release_frame):
		await get_tree().process_frame

func _exit_tree():
	release_streams()

func mix(delta,stage,rain,cold,act,playing):
	if closing: return
	if stage!=locale_stage:
		locale_stage=stage
		elapsed=0.
	elapsed+=delta
	note_age+=delta
	wetness=rain
	quiet=cold
	var inside = stage in ["desk","intro","page","popup"]
	var dream = stage in ["dream","veil"]
	var road = stage in ["lane","pass"]
	var hush = 1.-smoothstep(.03,.99,cold)*.984
	var pickup = 1.-smoothstep(.09,.98,note_age)
	var bow = .265 if !inside else .166
	var lace = .215 if !inside else .157
	var air = 0.
	if stage=="vista":
		bow=.31
		lace=.32
		air=.24
	if stage=="lane":
		# Let the accompaniment retreat as the sky closes in. The upper voice
		# returns only when Stitch's sister answers the tune.
		lace *= 1.-.46*rain
		if act>=9: air=.234
	if stage=="pass": lace=.074
	if dream:
		bow=.32
		lace=0.
	if playing:
		bow*=.53
		lace=0.
		air=0.
	var target = {
		"glass":.30 if inside else 0.,
		"water":rain*.152*hush*(1.-.38*pickup) if road else 0.,
		"wind":.142*cold+(.068 if dream else 0.),
		"voices":.069*hush*(1.-.69*rain)*(.34 if playing else 1.) if stage=="lane" else 0.,
		"bow":bow*hush*(1.-.31*pickup),
		"lace":lace*hush*(1.-.62*pickup),
		"air":air*hush}
	if stage=="coda":
		# One return through the window, with a little time for the last
		# vibration to vanish. No new notes play over the signature.
		var ebb = 1.-smoothstep(0.,5.6,elapsed)
		target.bow=.125*ebb
		target.air=.078*ebb
		target.lace=0.
		target.glass=.067+.128*ebb
	elif stage in ["home","end"]:
		target.bow=0.
		target.lace=0.
		target.air=0.
		target.glass=.064 if stage=="home" else .059*(1.-smoothstep(2.,10.,elapsed))
	if studio!="" or track>=0:
		for part in ["bow","air","lace","voices"]:target[part]=0.
		target.glass=(.35 if studio=="rain" else .14) if inside else 0.
		target.water=rain*(.13 if studio=="rain" else .067) if road else 0.
		if studio=="rain":target.wind=.092 if dream else 0.
	for k in BEDS:
		var rate = 1.02
		if playing or cold>.02: rate=3.48
		if stage in ["coda","home","end"]: rate=.85 if k=="glass" else 1.36
		if k=="voices": rate=2.14
		envelopes[k] = lerpf(envelopes[k],target[k],1.-exp(-delta*rate))
		stems[k].volume_db=linear_to_db(maxf(.000063,envelopes[k]))
