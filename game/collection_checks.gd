extends RefCounted
# Exercise the public input path. Uses a private bookmark prefix set by checks.gd.
var q
var g
var s
func verify(ok,reason):
	q.verify(ok,reason)
func tap(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._input(e)
func click(pos):
	var e=InputEventMouseButton.new()
	e.position=pos
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	g._input(e)
func hit(idx):
	click(s.reader.items(s)[idx][0].get_center())
func dual(a,b):
	if typeof(a)!=typeof(b):return false
	if a is Dictionary:
		if a.size()!=b.size():return false
		for k in a:
			if !b.has(k) or !dual(a[k],b[k]):return false
	elif a is Array:
		if a.size()!=b.size():return false
		for i in a.size():
			if !dual(a[i],b[i]):return false
	else:
		if b.is_empty() or a.count("|")!=b.count("|"):return false
	return true
func run(checks):
	q=checks
	g=q.g
	s=g.collect
	s.turn_home()
	s.treasures=[]
	s.routes=[]
	s.met=false
	s.done=false
	if g.locale!="en":s.toggle()
	verify(dual(s.books.en,s.books.zh_CN),"matching catalogue keys, array lengths and speaking roles")
	hit(5)
	verify(g.locale=="zh_CN" and g.ink[2].text=="天琴心弦","Chinese desk and localized signature")
	var wide=true
	var text=g.d.library[4]
	var rows=g.line_wrap(text,g.roman,44,575.)
	for line in rows:
		if g.roman.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,44).x>575.:wide=false
	verify(rows.size()>2 and "".join(rows)==text and wide,"long unspaced Chinese lines fit by measured width")
	tap(KEY_ESCAPE)
	g.selected=7
	tap(KEY_ENTER)
	verify(g.locale=="en" and g.paused,"settings language switch")
	tap(KEY_ESCAPE)
	hit(0)
	verify(s.mode=="lore","open the premise from the painted desk")
	hit(0)
	verify(s.mode=="tribute","tribute leaf from story and lore")
	tap(KEY_ESCAPE)
	tap(KEY_ESCAPE)
	hit(1)
	verify(s.mode=="gallery","gallery navigation from main menu")
	hit(7)
	verify(s.mode=="room","soundtrack room navigation")
	hit(7)
	verify(g.score.track<0,"secret cannot be auditioned from the locked room")
	var heard=true
	for n in 7:
		hit(n)
		g.score.advance_piece(g.score.catalogue[n].cues[0][0]+.02)
		if g.score.track!=n or g.score.beat!=0 or g.score.solo.stream.get_length()<31.:heard=false
	verify(heard,"seven unlocked recordings have playable synchronized scores")
	tap(KEY_ESCAPE)
	tap(KEY_ESCAPE)
	hit(3)
	verify(s.mode=="free" and !s.setting,"cottage free lyre")
	var keys_ok=true
	for n in 8:
		tap(s.IVORIES[n])
		if s.item!=n or s.held[n]<.95:keys_ok=false
		tap(KEY_1+n)
		if s.item!=n:keys_ok=false
	verify(keys_ok,"all eight letter and digit bindings")
	click(Vector2(1395.,474.))
	verify(s.item==4,"mouse maps to fifth free string")
	tap(KEY_TAB)
	g.travel(.016)
	verify(s.setting==1 and g.lyra.playing and g.stage=="lane" and g.act==8,"turn from the desk to the rain-lit bridge")
	for n in [1,5,3,2,8]:tap(KEY_1+n-1)
	verify(s.unlocked() and 5 in s.treasures,"hidden motif unseals song and final letter")
	tap(KEY_ESCAPE)
	verify(g.stage=="desk" and !g.lyra.playing and g.rain==0.,"free play restores the previous location")
	hit(2)
	hit(7)
	verify(g.score.track==7 and g.score.solo.stream.get_length()>43.,"eighth melody is audible after the motif")
	tap(KEY_ESCAPE)
	hit(1)
	hit(6)
	hit(6)
	verify(s.mode=="secret" and g.ink[7].text.contains("Lyra Heartstrings"),"unsealed reader letter")
	tap(KEY_F2)
	verify(g.locale=="zh_CN" and g.ink[5].text.contains("手指"),"open letter changes language")
	s.turn_home()
	hit(4)
	s.tick(2.3)
	tap(KEY_A)
	verify(s.mode=="rain" and g.score.track==0 and s.held[0]==1. and s.reader.items(s).is_empty(),"rain room hides controls and permits accompaniment")
	g.score.advance_piece(73.)
	s.tick(8.)
	verify(g.score.track==1,"rain room cycles pieces")
	tap(KEY_ESCAPE)
	verify(g.stage=="desk" and s.mode=="" and g.score.track==-1,"escape leaves ambience cleanly")
	s.treasures=[]
	s.met=false
	s.done=false
	click(Vector2(1650,790))
	verify(0 in s.treasures and g.lines==g.d.props[3],"pressed tulip interaction records its whisper")
	s.turn_home()
	g.action()
	verify(g.stage=="intro","open epigraph before the journal")
	g.cut=0.
	g.action()
	verify(g.stage=="page","turn to the diary")
	s.turn_home()
	g.stage="lane"
	g.act=1
	g.x=1222.
	g.cam=265.
	g.prepare_ink()
	g.talk("post","second")
	g.index=9
	g.reading=.53
	g._process(.016)
	verify(1 in s.treasures and g.ink[4].material.get_shader_parameter("stranger")>.65,"outsider ink and keepsake triggered by the paper exchange")
	var saved=g.storehouse.write_slot(g,"collect")
	tap(KEY_F2)
	verify(saved and g.lines[9]==g.d.post[9] and g.locale=="en" and g.index==9,"change languages mid-sentence without losing the story position")
	verify(g.storehouse.restore(g,"collect") and g.lines[9]==g.d.post[9] and g.handoff,"read a Chinese bookmark in English")
	g.lines=[]
	g.after=""
	g.handoff=false
	g.t=8.
	g.travel(.05)
	var elder=g.actors[4]
	click(g.to_global( elder.position-Vector2(0,82)))
	var first=g.lines.duplicate()
	g.lines=[]
	click(g.to_global( elder.position-Vector2(0,82)))
	verify(first==[g.d.warm] and g.lines==first and 2 in s.treasures,"Alder offers the same welcome on a second encounter")
	g.lines=[]
	click(g.to_global(s.spot()))
	verify(3 in s.treasures,"golden flute at the market brook")
	g.stage="pass"
	g.lyra.facing=1
	g.x=2170.
	g.velocity=0.
	s.tick(3.93)
	verify(4 not in s.treasures,"short pause does not launch the star")
	s.tick(.09)
	verify(s.star>=0. and 4 in s.treasures,"four-second vigil launches the star")
	s.complete()
	verify(s.treasures.size()==6 and s.unlocked(),"story and three or more keepsakes provide the second unlock")
	s.treasures=[0,1]
	s.done=false
	s.complete()
	verify(!s.unlocked(),"finishing alone does not bypass the keepsake condition")
	s.discover(4)
	verify(s.unlocked(),"a later third keepsake also unseals the letter")
	for id in s.PATHS:
		s.decide(id,0)
		s.decide(id,1)
	verify(s.routes.size()==6,"route history retains both decisions for each choice")
	s.turn_home()
	for n in 6:
		hit(1)
		hit(n)
		verify(g.stage==["page","vista","lane","pass","dream","coda"][n] and s.visit,"gallery visit "+str(n+1))
		g.cut=0.
		tap(KEY_G)
		verify(s.mode=="gallery" and g.stage=="desk","gallery return "+str(n+1))
		s.back()
	g.stage="lane"
	g.x=1090.
	g.cam=155.
	g.rain=1.
	g.act=5
	g.journal=true
	g.prepare_ink()
	tap(KEY_M)
	verify(s.mode=="folio","music through the open road journal")
	hit(10)
	tap(KEY_ESCAPE)
	tap(KEY_ESCAPE)
	verify(g.journal and g.stage=="lane" and g.x==1090. and g.act==5,"free lyre round trip preserves road journal and progress")
	s.turn_home()
	for suffix in ["",".bak"]:
		DirAccess.remove_absolute(g.storehouse.file("collect")+suffix)

