extends Node
## A rehearsal sends real player inputs. It never writes story state or a save.
## Run with --fixed-fps 24 or 30. --rehearse alone is a fast regression test.
## --rehearse --reading follows an English reader at 190 words per minute.
## --film uses the same reader. --alternate studies the desk and chooses line one.
## All durations below measure simulated play time, independent of render speed.

const WPM := 190.0
const GOALS := [368.,1270.,2260.,1982.,848.,1982.,3320.,1270.,1982.,1750.,846.]
const STATIONS := [0,1,2,3,0,3,4,1,3,-1,0]
const STAGES := ["desk","intro","page","popup","vista","lane","pass","dream","veil","coda","home","end"]
const RHYTHM := [.63,.71,.66,.85,.61,.72,.68,.79]
var g
var held := 0
var frame := 0
var elapsed := 0.0
var started_ms := 0
var reader := false
var recital := false
var alternate := false
var choice_path=""
func branch(k):
	return int(choice_path[["bunChoice","wireChoice","finalChoice"].find(k)])
var finished := false
var missed: Array[String] = []
var visited := {}
var phrases := {}
var inspected := 0
var note_count := 0
var dialogue_count := 0
var line_inputs := 0
var words := 0
var chapter := ""
var chapter_at := 0.0
var chapter_words := 0
var chapter_lines := 0
var cue := ""
var cue_at := 0.0
var sent := false
var handoff_checked := false
var contact_checked := false
var full_frost := false

func _ready():
	g=get_parent()
	var flags=OS.get_cmdline_user_args()
	recital=flags.has("--recital")
	reader=flags.has("--reading") or flags.has("--film") or recital
	alternate=flags.has("--alternate")
	choice_path="000" if alternate else "111"
	for flag in flags:
		if flag.begins_with("--choices="):choice_path=flag.trim_prefix("--choices=")
	print("PATH ",choice_path)
	started_ms=Time.get_ticks_msec()
	print("REHEARSAL mode=", "reader 190 wpm" if reader else "smoke", " alternate=",alternate," story=",g.locale)

func press(k, down):
	var event=InputEventKey.new()
	event.keycode=k
	event.pressed=down
	Input.parse_input_event(event)

func tap(k):
	press(k,true)
	press(k,false)

func move(k):
	if held==k and (k==0 or Input.is_key_pressed(k)): return
	if held: press(held,false)
	if k: press(k,true)
	held=k

func stamp(seconds: float) -> String:
	return "%02d:%05.2f" % [floori(seconds / 60.),fmod(seconds,60.)]

func count_words(text: String) -> int:
	if g.locale=="zh_CN":return ceili(text.length()*WPM/288.)
	return text.replace("\n"," ").replace("\t"," ").split(" ",false).size()

func missed_step(reason: String):
	missed.append(reason)
	print("MISS ",stamp(elapsed)," ",chapter," ",reason)

func chapter_end():
	if chapter.is_empty(): return
	print("CHAPTER %s start=%s elapsed=%s duration=%.2fs words=%d lines=%d" %
		[chapter,stamp(chapter_at),stamp(elapsed),elapsed-chapter_at,words-chapter_words,dialogue_count-chapter_lines])

func track_chapter():
	var name_now="%s/%02d" % [g.stage,g.act]
	if name_now==chapter: return
	chapter_end()
	chapter=name_now
	chapter_at=elapsed
	chapter_words=words
	chapter_lines=dialogue_count
	visited[g.stage]=true
	cue=""
	print("ENTER ",stamp(elapsed)," ",chapter," x=",roundi(g.x)," frame=",frame)

# Count each passage once, even when input events are buffered until the next frame.
func watch(token: String, length:=0) -> bool:
	if token==cue: return false
	cue=token
	cue_at=elapsed
	sent=false
	words+=length
	return true

func once(k, hold: float):
	if !sent and elapsed-cue_at>=hold:
		sent=true
		tap(k)

func read_line():
	move(0)
	var text: String=g.lines[g.index].split("|")[-1]
	var n=count_words(text)
	var token="line/%s/%s/%d/%s" % [g.stage,g.after,g.index,text]
	if watch(token,n): dialogue_count+=1
	if reader:
		# Read during the ink reveal. Allow a breath at a paragraph ending.
		var pause=.44 if g.index+1<g.lines.size() else 1.04
		if text.ends_with("?"): pause+=.23
		var hold=maxf(1.65,n*60./WPM+pause)
		if !sent and g.reading>=g.duration() and elapsed-cue_at>=hold:
			line_inputs+=1
			once(KEY_SPACE,hold)
	elif frame%5==0:
		# Smoke tests exercise both finish-text and advance-line inputs.
		line_inputs+=1
		tap(KEY_SPACE)

func choose_line():
	move(0)
	var n=count_words(" ".join(g.d[g.options]))
	if watch("choice/"+g.options,n):
		print("CHOICE ",stamp(elapsed)," ",g.options," selected=",branch(g.options))
	var consider=2.75 if g.options=="finalChoice" else 1.35
	once(KEY_1+branch(g.options),n*60./WPM+consider if reader else .1)

func play_phrase():
	move(0)
	var notes=g.TUNES[g.song]
	if reader and g.demo>0:
		watch("listen/%d" % g.song)
		return
	if g.played>=notes.size(): return
	var index: int=g.played
	if watch("play/%d/%d" % [g.song,index]) and index==0:
		print("ECHO ",stamp(elapsed)," phrase=",g.song," heard=",g.heard," notes=",notes.size())
		if reader and g.heard!=notes.size(): missed_step("incomplete example for phrase %d" % g.song)
	var interval=1.16 if index==0 else RHYTHM[(index-1)%RHYTHM.size()]
	if !reader: interval=.18
	if !sent and elapsed-cue_at>=interval:
		note_count+=1
		once(KEY_1+notes[index],interval)

func inspect_desk():
	move(0)
	if alternate and inspected<g.d.props.size():
		if g.desk_focus!=inspected:
			watch("look/%d" % inspected)
			once(KEY_RIGHT,1.1 if reader else .1)
		else:
			watch("study/%d" % inspected)
			if !sent and elapsed-cue_at>=(.95 if reader else .1):
				inspected+=1
				once(KEY_SPACE,0.)
	elif g.desk_focus!=-1:
		watch("back to the book")
		once(KEY_RIGHT,1.05 if reader else .1)
	else:
		watch("open the book")
		if g.age>=(5.2 if reader else 2.45):
			once(KEY_SPACE,1.25 if reader else 0.)

func read_spread():
	var opening=g.stage=="page"
	var pair=[g.d.entry,g.d.pageRight] if opening else [g.d.ending,g.d.endingRight]
	if g.stage=="intro":pair=[g.d.firstLeaf,g.d.secondLeaf]
	var n=count_words(" ".join(pair))
	watch("page/"+g.stage,n)
	# The clock begins when the page transition is over.
	var hold=n*60./WPM+(1.8 if opening else 3.2)
	if g.age>=(2.45 if opening else 3.5):
		once(KEY_SPACE,hold if reader else .18)

func walk_lane():
	var act: int=g.act
	if act<0 or act>=GOALS.size():
		abort("no destination for beat %d"%act)
		return
	var distance: float=GOALS[act]-g.x
	if absf(distance)>40.:
		watch("walk/%d"%act)
		move(KEY_RIGHT if distance>0 else KEY_LEFT)
		return
	move(0)
	if absf(g.velocity)>12.: return
	var station: int=g.station()
	if station!=STATIONS[act] or station<0:
		abort("wrong encounter at x=%d, expected %d, reached %d" % [int(g.x),STATIONS[act],station])
		return
	if act==7 and !contact_checked:
		contact_checked=true
		if g.mem.knows(1): missed_step("Stitch still knows Lyra after the boundary")
		if !g.mem.events[1].has("lamp"): missed_step("the repaired lamp was forgotten")
	watch("interact/%d"%act)
	once(KEY_SPACE,.88 if reader else .03)

func walk_pass():
	if g.act==6:
		watch("approach the boundary")
		move(KEY_RIGHT)
	elif g.x>260.:
		watch("return to the bridge")
		move(KEY_LEFT)
	else:
		move(0)
		watch("leave the hill")
		once(KEY_SPACE,.55 if reader else 0.)

func _process(dt):
	if finished: return
	frame+=1
	elapsed+=dt
	if recital and elapsed>=76.8:
		finished=true
		g.finish()
		return
	track_chapter()
	if g.cold>.9: full_frost=true
	if g.handoff: handoff_checked=true
	if elapsed>(2400. if reader else 600.) or (!cue.is_empty() and elapsed-cue_at>80.):
		abort("timeout at %s x=%d" % [cue,int(g.x)])
		return
	if g.phrase_gap>0 and g.song>=0:
		phrases[g.song]=true
	if g.cut>0 or g.phrase_gap>0:
		move(0)
		return
	if !g.lines.is_empty():
		read_line()
	elif g.options:
		choose_line()
	elif g.song>=0:
		play_phrase()
	else:
		match g.stage:
			"desk": inspect_desk()
			"intro","page","home": read_spread()
			"popup","vista","coda":
				move(0)
				watch("look/"+g.stage)
				var min_age={"popup":4.95,"vista":2.5,"coda":7.1}[g.stage]
				var hold={"popup":5.6,"vista":2.7,"coda":7.85}[g.stage]
				if g.age>=min_age: once(KEY_SPACE,hold if reader else .08)
			"lane": walk_lane()
			"pass": walk_pass()
			"end":
				move(0)
				if watch("the light stayed on"):
					words+=count_words(g.d.signature+" "+g.d.last)
				if g.age>=(25. if reader else 23.4): complete()

func audit():
	for stage in STAGES:
		if !visited.has(stage): missed_step("missing stage "+stage)
	for i in g.TUNES.size():
		if !phrases.has(i): missed_step("missing phrase %d"%i)
	for k in ["bunChoice","wireChoice","finalChoice"]:
		if g.choices.get(k,-1)!=branch(k): missed_step("choice "+k)
	if alternate and inspected!=g.d.props.size(): missed_step("desk study incomplete")
	if !full_frost: missed_step("no deep frost")
	if !handoff_checked: missed_step("no paper exchange")
	if !contact_checked: missed_step("unverified return encounter")
	if reader and line_inputs!=dialogue_count: missed_step("dialogue required repeated input")

func abort(reason: String):
	missed_step(reason)
	complete()

func complete():
	if finished: return
	finished=true
	move(0)
	chapter_end()
	audit()
	print("TOTAL %s elapsed=%.2fs words=%d lines=%d inputs=%d phrases=%d notes=%d props=%d" %
		[stamp(elapsed),elapsed,words,dialogue_count,line_inputs,phrases.size(),note_count,inspected])
	print("ROUTE ", "COMPLETE" if missed.is_empty() else "FAILED", ". Errors ",missed.size()," missed steps ",missed,
		" choices ",g.choices," frames ",frame," wall ms ",Time.get_ticks_msec()-started_ms)
	await g.score.shutdown()
	get_tree().quit(0 if missed.is_empty() else 1)
