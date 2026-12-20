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
		if "|" in a:
			var cast={"Lyra":"天琴","Alder":"桤木","Honeycomb":"蜜糖","Stitch":"针脚","Folio":"书页",
				"Lyra Heartstrings":"天琴心弦","Caramel":"焦糖","Applejack":"苹果杰克",
				"Spike":"斯派克","Rarity":"瑞瑞","Twilight Sparkle":"暮光闪闪",
				"Scootaloo":"飞板璐","Doctor Whooves":"神秘博士","Moondancer":"月亮舞",
				"Morning Dew":"晨露","Pinkie Pie":"萍琪派","Bon Bon":"糖糖",
				"Dr. Alabaster Comet Hoof":"雪石膏·彗星蹄博士","Granite Shuffle":"花岗岩·曳步",
				"Fluttershy":"小蝶","Octavia":"奥克塔维娅","Melodia":"梅洛蒂娅",
				"J.R. Bard":"巴德先生","Vinyl Scratch":"黑胶","Princess Aria":"阿丽娅公主","Discord":"无序",
				"Sweetie Belle":"甜贝儿","Rumble":"轰隆","Wind Whistler":"风哨子"}
			if cast.get(a.get_slice("|",0))!=b.get_slice("|",0):return false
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
	chinese_layout()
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
	var paper=g.score.drum
	hit(0)
	verify(s.item==1 and s.reader.items(s)[0][1]==g.d.backDedication and g.score.drum==paper+1,"second credit spread and paper sound")
	tap(KEY_ENTER)
	verify(s.item==0 and s.reader.items(s)[0][1]==g.d.special,"keyboard returns to dedication")
	var credits_ok=true
	for book in s.books.values():
		for who in ["shortskirtsandexplosions","fimfiction.net/story/19198/background-pony","PinkieSparle","Nightscream","TNBi Lulamoon","魔法师T_T","Spotlight","Ramiras","矽日锶钇","fimtale.com/t/2520","灵鹏马尾鸢","cv4711879"]:
			if !str(book.creditBody).contains(who):credits_ok=false
		for who in ["NightlySound","Seattle_Lite","TheBrianJ","Laichonious","Gamestop","Spotlight","Ramiras","theworstwriter","Props","Daredevil","Warden","VivaceCapriccioso","Ben","Samrose","RazgrizS57","Demetrius","Melodia"]:
			if !str(book.thanks).contains(who):credits_ok=false
		for term in ["Godot Engine","Blender","Hasbro" if book==s.books.en else "孩之宝"]:
			if !book.productionNote.contains(term):credits_ok=false
	verify(credits_ok,"bilingual original, translation, archive, community and production credits")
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
	verify(s.guide==-1,"guide starts off")
	hit(2)
	verify(s.guide==0 and s.guide_note(0)==g.score.catalogue[0].cues[0][1],"piece badge enables the score")
	tap(KEY_8)
	verify(s.next_note==0 and s.held[7]==1.,"improvised notes sound without disturbing the guide")
	for i in 8:
		var note=int(g.score.catalogue[0].cues[i][1])
		if i%3==0:tap(KEY_1+note)
		elif i%3==1:tap(s.IVORIES[note])
		else:click(Vector2(935+115*note,510))
	verify(s.next_note==0 and s.phrase_start==8 and s.shimmer==1. and s.notes.back()[3],"eight matched plucks via all bindings sparkle and advance the phrase")
	verify(s.sparks.size()>=14 and s.sparks.back()[4]=="ember","cottage play-along emits warm hearth embers")
	s.tick(1.1)
	for i in 7:tap(KEY_Q)
	verify(s.shimmer==0. and s.guide==-1,"guide skips sealed track and returns to improvisation")
	tap(KEY_Q)
	tap(KEY_TAB)
	g.travel(.016)
	verify(s.setting==1 and g.lyra.playing and g.stage=="lane" and g.act==8,"turn from the desk to the rain-lit bridge")
	for n in [1,5,3,2,8]:tap(KEY_1+n-1)
	verify(s.unlocked() and 5 in s.treasures,"hidden motif unseals song and final letter")
	verify(s.sparks.size()>=14 and s.sparks.back()[4]=="snow","bridge motif scatters faint snow motes")
	for i in 7:tap(KEY_Q)
	verify(s.guide==7 and s.guide_note(7)==g.score.catalogue[7].cues[7][1],"secret joins guide after motif")
	s.phrase_start=40
	verify(s.guide_note(7)==g.score.catalogue[7].cues[0][1],"short final phrase continues from the first cue")
	tap(KEY_Q)
	s.treasures.clear()
	for n in s.CHORD:tap(KEY_1+n)
	verify(s.guide==-1 and s.unlocked(),"motif also works without the guide")
	tap(KEY_ESCAPE)
	verify(g.stage=="desk" and !g.lyra.playing and g.rain==0.,"free play restores the previous location")
	hit(2)
	hit(7)
	verify(g.score.track==7 and g.score.solo.stream.get_length()>43.,"eighth melody is audible after the motif")
	tap(KEY_ESCAPE)
	hit(1)
	hit(6)
	hit(s.KEEP_COUNT)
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
	tap(KEY_N)
	verify(g.score.track==2 and g.score.fade>0. and s.hint_time==2.6,"N starts a gentle skip and displays controls")
	s.tick(2.61)
	verify(g.score.fade==0. and s.hint_time==0.,"music settles and hint disappears")
	var mouse=InputEventMouseMotion.new()
	g._input(mouse)
	verify(s.hint_time==2.6,"pointer motion recalls the hint")
	for i in [1,2,0]:
		tap(KEY_TAB)
		g._process(.016)
		var bed=["glass","water","wind"][i]
		for frame in 120:g.score.mix(.05,g.stage,g.rain,0.,g.act,false)
		verify(s.setting==i and g.stage==["desk","lane","dream"][i] and g.score.envelopes[bed]>.08 and g.score.envelopes.values().max()==g.score.envelopes[bed] and s.hint_time>2.5 and s.scene_fade>0.,"ambience scene, transition and bed "+bed)
		if i==1:verify(g.lyra.playing and g.act==8 and g.umber_dip==1. and g.rain==1.,"seated bridge solo without foreground crowd")
		tap(KEY_8)
		verify(s.held[7]==1. and g.score.track==2,"soft accompaniment preserves soundtrack "+bed)
	tap(KEY_TAB)
	tap(KEY_TAB)
	tap(KEY_ESCAPE)
	verify(g.stage=="desk" and s.mode=="" and g.score.track==-1,"escape leaves ambience cleanly")
	s.open("free")
	verify(s.setting==0 and g.stage=="desk" and s.guide==-1,"free play starts at the desk after violet ambience")
	tap(KEY_ESCAPE)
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
	lunar_checks()
	gait_checks()
	town_ai_checks()
	v24_checks()
	act1_checks()
	act2_checks()
	act3_checks()
	# Preserve v3.3's exact slot and link assertions against its five manifests.
	var installed=g.dlc
	g.dlc=preload("res://dlc_registry.gd").new()
	for id in ["comet_cottage","act1_hearth","act2_tulips","act3_comet","act4_discord"]:
		g.dlc.mount_manifest_dict(JSON.parse_string(FileAccess.get_file_as_string("res://dlc/"+id+"/manifest.json")))
	act4_checks()
	g.dlc=installed
	act5_checks()
	v35_cast_checks()
	s.turn_home()
	for suffix in ["",".bak"]:
		DirAccess.remove_absolute(g.storehouse.file("collect")+suffix)


func v24_checks():
	s.turn_home()
	var registry=preload("res://dlc_registry.gd").new()
	# Exercise the original companion-only installation before adding Act I.
	registry.mount_manifest_dict(JSON.parse_string(FileAccess.get_file_as_string(
		"res://dlc/comet_cottage/manifest.json")))
	var chapters=registry.list_chapters()
	verify(g.dlc.has_dlc("comet_cottage") and registry.has_dlc("comet_cottage") and registry.mounted_dlcs.comet_cottage.kind=="companion","bundled Comet manifest loads in the game and on rescan")
	var ids=["prologue","act1_hearth","act2_tulips","act3_comet","act4_discord","act5_finale"]
	var roadmap=chapters.size()==ids.size()
	for i in chapters.size():
		var slot=chapters[i]
		if slot.id!=ids[i] or slot.order!=i or slot.installed!=(i==0) or slot.playable!=(i==0):roadmap=false
	verify(roadmap,"prologue ready with five future story arcs in order")
	var mock={"id":"qa_hearth","kind":"chapter","chapter_id":"act1_hearth","version":"1.0.0","title_en":"Hearth","title_zh":"壁炉"}
	var before=registry.list_dlcs().size()
	verify(registry.mount_manifest_dict(mock) and registry.list_chapters()[1].installed and !registry.list_chapters()[1].playable,"chapter installation does not advertise unimplemented gameplay")
	verify(!registry.mount_manifest_dict(mock) and registry.list_dlcs().size()==before+1 and !g.dlc.has_dlc(mock.id),"duplicate manifest rejected and test registry isolated")
	var invalid=true
	for field in ["id","kind","version","title_en","title_zh"]:
		var broken=mock.duplicate()
		broken.id="qa_invalid"
		broken.erase(field)
		if registry.mount_manifest_dict(broken):invalid=false
		broken[field]=23
		if registry.mount_manifest_dict(broken):invalid=false
	verify(invalid,"missing and non-text manifest fields rejected")
	var fx=g.nocturne
	var names=["阴影序曲","余晖波莱罗舞曲","潮汐进行曲","黑暗奏鸣曲","星之圆舞曲","月之挽歌","夜之悲歌","暮光安魂曲","孤寂的二重奏","破晓将至"]
	var titles=["Overture of Shadows","Afterglow Bolero","March of the Tides","Sonata of Darkness","Waltz of the Stars","Lunar Dirge","Elegy of Night","Twilight Requiem","Duet of Solitude","Before the Dawn"]
	verify(fx.MOVEMENTS.size()==10,"ten movements of the Nocturne")
	fx.clear()
	for i in 10:
		var m=fx.MOVEMENTS[i]
		fx.cycle()
		verify(m.id==i+1 and m.zh==names[i] and m.en==titles[i] and !m.effect_zh.is_empty() and !m.effect_en.is_empty() and !m.cost_zh.is_empty() and !m.cost_en.is_empty() and fx.active==i,"Nocturne preview "+titles[i])
	fx.cycle()
	verify(fx.active==-1 and fx.timer==0.,"tenth preview cycles to Off")
	fx.trigger(-3,.8,2.)
	fx.tick(.4)
	verify(fx.active==0 and fx._intensity==1. and fx.banner>0.,"Nocturne clamps and fades in")
	fx.tick(.5)
	verify(fx.active==-1 and fx.banner==0.,"expired Nocturne clears its caption")
	var cat=preload("res://comet_cat.gd").new()
	var twin=preload("res://comet_cat.gd").new()
	verify(cat.state=="nap" and cat.remaining==twin.remaining and cat.remaining>=8. and cat.remaining<=15.,"seeded Comet nap")
	cat.tick(cat.remaining)
	verify(cat.state=="wake_forget" and cat.remaining==2.2,"Comet wakes without recognition")
	cat.tick(2.21)
	verify(cat.state=="nuzzle","Comet warms to a stranger")
	cat.react_ember(Vector2(482,721))
	verify(cat.state=="chase_ember","Comet follows an ember")
	cat.tick(2.5)
	verify(cat.state=="groom","Comet settles to groom after a bat")
	s.open("rain")
	verify(s.season==0 and s.with_comet(),"Autumn Rain opens with Comet at the desk")
	for season in [1,2,0]:
		tap(KEY_S)
		verify(s.season==season and s.hint_time==2.8 and s.held[1]==0.,"season key and hint "+str(season))
		if season==1:
			s.tick(.25)
			verify(s.sparks.size()>0 and s.season_mix.y>0. and s.season_mix.x>0.,"hearth emits embers during a gentle crossfade")
	tap(KEY_2)
	verify(s.held[1]==1. and s.comet.state=="chase_ember","ambience digit 2 still plucks and attracts Comet")
	var drum=g.score.drum
	tap(KEY_C)
	verify(s.comet.state=="petted" and s.comet.remaining==3.6 and s.hint_time==2.8 and g.score.drum==drum+1,"C pets Comet and plays a harmonic")
	s.tick(3.61)
	click(Vector2(350,852))
	verify(s.comet.state=="petted" and s.comet.remaining==3.6 and g.score.drum==drum+2,"direct click pets Comet")
	tap(KEY_V)
	verify(fx.active==0,"V previews a movement in ambience")
	for language in ["en","zh_CN"]:
		if g.locale!=language:tap(KEY_F2)
		var fit_all=g.locale==language
		for place in 3:
			for season in 3:
				var label=s.reader.ambience_hint(g.d,place,season)
				if g.italic.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x>1740.:fit_all=false
		verify(fit_all,"all nine scene and season hints fit 1740 px at full size "+language)
	tap(KEY_TAB)
	tap(KEY_C)
	verify(!s.with_comet() and g.score.drum==drum+2,"companion controls stay at the desk")
	tap(KEY_ESCAPE)
	verify(fx.active==-1 and !s.with_comet(),"live overlays leave the story desk clear")
	s.open("free")
	tap(KEY_V)
	tap(KEY_V)
	verify(fx.active==1,"V advances in Free Lyre")
	s.comet.tick(3.7)
	tap(KEY_S)
	verify(s.item==1 and s.comet.state=="chase_ember","Free Lyre retains the S string and music response")
	click(Vector2(350,852))
	verify(s.comet.state=="petted" and s.item==1,"Free Lyre companion hit leaves the selected string alone")
	s.treasures=[s.LETTER]
	for movement in [0,1,2,4,5,6,7,9]:
		tap(KEY_Q)
		for i in 8:tap(KEY_1+s.guide_note(s.next_note))
		verify(fx.active==movement and s.next_note==0,"eight-note phrase evokes movement "+str(movement+1))
	tap(KEY_ESCAPE)

func fits(text,font,sz,width,height,lead):
	var used=0.
	for block in text.split("\n"):
		if block.is_empty():
			used+=lead*.59
			continue
		for row in g.line_wrap(block,font,sz,width):
			if font.get_string_size(row,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>width:return false
			used+=lead
	return used<=height

func chinese_layout():
	var d=g.d
	var corpus=JSON.stringify(d)
	var ok=d.title=="旋律之后" and d.signature=="天琴心弦"
	for term in ["小马镇","方糖角落","金橡树图书馆","坎特洛特","月之挽歌","唤夜者","存在之马","生命的交响","背景中的小马","写下的每一个字都会化作白纸"]:
		if !corpus.contains(term):ok=false
	for old in ["小马谷","方糖小屋","旋律之外","莱拉"]:
		if corpus.contains(old):ok=false
	verify(ok,"Chinese names, places and literary motifs")
	ok=true
	for key in ["entry","pageRight","ending","endingRight","firstLeaf","secondLeaf","journal","readerBody","readerEnd"]:
		var body="\n".join(d.journal) if key=="journal" else d[key]
		if key.begins_with("reader"):body=s.poem(body)
		var px=30 if key.begins_with("reader") or key.ends_with("Leaf") else 31
		var rows=body.split("\n")
		if rows.size()*(g.pen.get_height(px)+9)>472.:ok=false
		for row in rows:
			if g.pen.get_string_size(row,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>590.:ok=false
	verify(ok,"Chinese book, journal and unsealed letter fit handwritten leaf bounds")
	ok=true
	for key in ["props","bakery","post","library","oil","oilKnown","dark","mend","light","road","cold","after","near","dream","veil","final0","final1","answer","close","familiar","repeat","stranger","lit","vista","wire0","wire1","bun0","bun1","parting","crumb","riverReply","bagReply","windReply"]:
		for entry in d[key]:
			for line in (entry if entry is Array else [entry]):
				if !fits(line.split("|")[-1],g.roman if "|" in line else g.italic,44,1410,159,53):ok=false
	verify(ok,"Chinese dialogue and branch substitutions fit three rows at 1080p")
	ok=true
	for label in d.menu+[d.menu[4]+"    ·    "+d.levels[2],d.escape]:
		if g.italic.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,41).x>612.:ok=false
	verify(ok,"Chinese pause labels clear the selection ornaments")
	ok=fits(d.loreText,g.roman,32,585,481,45) and fits(d.loreRoad,g.roman,31,575,438,45)
	ok=ok and fits(d.dedication,g.roman,32,580,530,46) and fits(d.productionNote,g.roman,31,580,530,45)
	for line in d.margins+[d.clue]:
		if !fits(line,g.pen,28,546,175,42):ok=false
	for line in d.memories+d.hints:
		if !fits(line,g.pen,34,547,360,56):ok=false
	for qpair in d.chapterQuotes:
		if !fits(qpair[0],g.pen,23,568,104,33):ok=false
	verify(ok,"Chinese collector paragraphs and canonical chapter quotes clear buttons and leaf edges")

func lunar_checks():
	s.load_progress(JSON.parse_string('{"keeps":[0,1,2,3,4,5],"paths":[0,5],"done":true}'))
	verify(s.treasures.size()==6 and s.unlocked() and s.routes==[0,5] and s.LUNAR not in s.treasures,"legacy six-item save retains reader letter and routes")
	s.jump(4)
	g.cut=0.
	s.tick(2.99)
	verify(s.LUNAR not in s.treasures,"violet vigil waits three full seconds")
	s.tick(.02)
	verify(s.treasures.size()==s.KEEP_COUNT and s.LUNAR==s.marked and s.visit,"gallery vigil discovers the seventh page")
	s.treasures.clear()
	g.back.draw_back(0.)
	var center=preload("res://dream.gd").page_position(g.age)-g.back.texture.get_size()*.5
	click(g.back.to_global(center))
	verify(s.treasures==[s.LUNAR] and !s.unlocked() and g.reading==0.,"floating fish hit preserves dialogue and letter lock")
	s.treasures.clear()
	tap(KEY_3)
	verify(s.LUNAR in s.treasures and g.pulse[2]==1. and g.index==0,"pluck during gallery narration preserves the line")
	s.treasures.clear()
	tap(KEY_B)
	verify(s.LUNAR in s.treasures,"B finds the dream page")
	s.turn_home()
	for stage in ["dream","veil"]:
		s.treasures.clear()
		g.stage=stage
		g.learn(3 if stage=="dream" else 4)
		tap(KEY_1+g.TUNES[g.song][0])
		verify(s.LUNAR in s.treasures and g.played==1,"story pluck discovers page and still plays in "+stage)
	s.turn_home()
	s.load_progress({"keeps":range(s.KEEP_COUNT)})
	s.open("archive")
	for i in 6:tap(KEY_DOWN)
	verify(s.item==s.LUNAR and g.d.keepNames.size()==7 and g.d.hints.size()==7 and g.d.memories.size()==7,"archive reaches seventh reflection by keyboard")
	s.turn_home()

func gait_checks():
	g.stage="lane"
	g.rain=1.
	g.act=4
	g.x=750.
	g.t=1.
	g.town.reset(g.HOMES,g.mem.moves)
	g.travel(.016)
	var fresh=true
	for b in g.actors:
		if b.speed!=0.:fresh=false
	verify(fresh,"stage entry resets all world samples")
	g.t+=.02
	g.mem.moves[0]=-12.
	var expected_alder=g.town.passers[0].speed_base*1.16
	g.travel(.02)
	verify(absf(g.actors[4].speed-expected_alder)<1.0 and g.actors[4].size<.7,"distant passer uses world speed without size division")
	verify(g.actors[1].speed< -6. and g.actors[1].facing==-1,"resident faces actual displacement")
	g.actors[4].visible=false
	g.t+=.4
	g.travel(.02)
	verify(g.actors[4].speed==0.,"reappearing actor discards previous sample")
	var before=g.actors[4].position.x+g.cam
	g.cam+=25.
	g.t+=.02
	g.travel(.02)
	verify(absf(g.actors[4].speed-(g.actors[4].position.x+g.cam-before)/.02)<.05,"camera parallax uses actual crowd displacement")
	g.travel(0.)
	g.x+=122.
	g.travel(.016)
	verify(g.lyra.speed==0.,"zero delta cannot produce a teleport step")
	g.x=750.
	g.say(["wait"])
	for i in 140:
		g.t+=.016
		g.travel(.016)
		for b in [g.actors[4],g.actors[6]]:b._process(.016)
	for id in [4,6]:
		var b=g.actors[id]
		verify(b.visible and b.speed==0. and b.stride<.02,"busy crowd comes to rest "+str(id))
	g.lines=[]
	for edge in [140.,g.ROAD-140.]:
		g.x=edge
		var dir=-1. if edge==140. else 1.
		g.travel(.016)
		g.lyra.stride=1.
		for i in 40:
			g.velocity=dir*176.
			g.travel(.016)
			g.lyra._process(.016)
		verify(g.x==edge and g.velocity==0. and g.lyra.speed==0. and g.lyra.stride<.02,"blocked Lyra settles at "+str(edge))
	for b in g.actors:
		b.visible=true
		b.playing=false
		b.facing=-1
		b.phase=0.
		b.stride=.13
		b.speed=-1.*(86. if b.role==0 else 50.)*b.size
		b._process(0.)
		var initial=b.contacts[0].x
		for i in 11:b._process(.05)
		var travel=(initial-b.contacts[0].x)*b.size
		var stance=travel*.56/.55
		verify(absf(stance/(-b.speed*.56)-1.)<.01 and absf(b.phase-.55)<.001,"planted hoof travels one stance at ground speed for "+str(b.role))
		b.speed=0.
		var phase=b.phase
		for i in 36:b._process(.016)
		var grounded=b.phase==phase and b.stride<.02
		for k in b.Rig.LIMBS:
			for part in [k,k+"Toe"]:
				if b.current.bone[part].position.distance_to(b.current.rest[part])>.02:grounded=false
		verify(grounded,"stationary legs and toes settle for "+str(b.role))
	g.ground_speed(g.lyra,g.x,.02)
	g.ground_speed(g.lyra,g.x+.06,.02)
	verify(g.lyra.speed==0.,"sub-four-pixel ground jitter stays still")
	g.storehouse.write_slot(g,"collect")
	g.x=870.
	g.travel(.02)
	g.storehouse.restore(g,"collect")
	g.travel(.02)
	verify(g.lyra.speed==0. and g.actors[3].speed==0.,"bookmark restoration clears world history")

func town_ai_checks():
	s.turn_home()
	g.stage="lane"
	g.act=0
	g.rain=0.
	g.cold=0.
	g.x=2100.
	g.cam=1140.
	g.mem=g.Memory.new()
	g.town.reset(g.HOMES,g.mem.moves)
	var dwell_ticks=[0,0,0]
	for step_i in 600:
		g.t+=.05
		g.travel(.05)
		for i in 3:
			if g.town.residents[i].state=="dwell":dwell_ticks[i]+=1
	var calm_routines=true
	for i in 3:
		if dwell_ticks[i]<270 or g.town.residents[i].reversals>3:calm_routines=false
	verify(calm_routines,"residents dwell naturally at POIs without sine-wave pacing")
	# Rain shelter preference: move resident to open curb, turn on rain, expect shelter walk
	g.town.residents[0].poi=3
	g.town.residents[0].dx=106.
	g.town.residents[0].goal_dx=106.
	g.town.residents[0].state="dwell"
	g.town.residents[0].dwell=12.
	g.mem.moves[0]=106.
	g.rain=1.
	g.travel(.05)
	verify(g.town.residents[0].state=="walk" and g.town.residents[0].poi!=3,"rain prompts an exposed resident to seek shelter")
	# Warmth field slows forgetting under the repaired bridge lamp
	g.act=6
	g.x=g.LIGHT+60.
	for k in 30:g.travel(.05)
	verify(g.town.warmth_field>.5,"repaired bridge lamp generates a comforting warmth field")
	var dark_mem=g.Memory.new()
	var warm_mem=g.Memory.new()
	dark_mem.meet(0,"test",.2)
	warm_mem.meet(0,"test",.2)
	dark_mem.tick(4.,2400.,g.HOMES,1.,0.,false,0.)
	warm_mem.tick(4.,2400.,g.HOMES,1.,0.,false,g.town.warmth_field)
	verify(warm_mem.faces[0]>dark_mem.faces[0],"warmth field measurably slows memory erosion")
	# Melody resonance pauses nearby residents and passersby
	g.town.reset(g.HOMES,[0.,0.,0.])
	g.mem=g.Memory.new()
	g.x=1480.
	g.town.passers[0].wx=1260.
	g.town.passers[0].state="walk"
	g.town.passers[0].listen_cd=0.
	g.chime(2)
	g.travel(.05)
	verify(g.town.residents[1].state=="listen" and g.town.residents[1].cue=="note" and g.actors[2].curious==1.,"nearby resident pauses to listen to Lyra's lyre")
	verify(g.town.passers[0].state=="listen" and g.town.passers[0].cue=="note" and g.actors[4].curious==1.,"nearby passerby pauses in curiosity when Lyra plays")
	# Curse-driven greet -> forget gaze erosion
	g.town.music_timer=0.
	g.town.reset(g.HOMES,[0.,0.,0.])
	g.mem=g.Memory.new()
	g.x=720.
	g.mem.meet(0,"bakery",.3)
	g.travel(.05)
	verify(g.town.residents[0].state=="greet" and g.town.residents[0].cue=="warm","recognized resident turns warmly toward Lyra")
	g.mem.faces[0]=0.
	g.travel(.05)
	verify(g.town.residents[0].state=="forget" and g.town.residents[0].cue=="fade" and g.actors[1].forgetting==1.,"eroded recognition triggers a brief puzzled forgetting pause")
	# Alder greeting pauses him facing Lyra
	g.town.passers[0].wx=900.
	g.town.greet_alder(g.x)
	g.travel(.05)
	verify(g.town.passers[0].state=="greet" and g.town.passers[0].face==-1,"greeting Alder makes him pause and face Lyra")
	# Gallery canonical chapter quote selection tracks focus cleanly
	s.turn_home()
	s.open("gallery")
	verify(s.gallery_chapter==0,"gallery opens on chapter one quote")
	for step in 5:tap(KEY_DOWN)
	verify(s.gallery_chapter==5,"keyboard updates gallery canonical quote to finale")
	tap(KEY_DOWN)
	verify(s.gallery_chapter==5,"moving focus to keepsakes preserves selected chapter quote")
	s.back()

func act1_checks():
	s.turn_home()
	if g.locale!="en":tap(KEY_F2)
	var registry=preload("res://dlc_registry.gd").new()
	registry.scan_and_mount()
	registry.scan_and_mount()
	var slots=registry.list_chapters()
	# Keep the v3.0 readiness assertion scoped to its two shipping slots.
	var ready=slots.slice(0,2).filter(func(ch):return ch.installed and ch.playable)
	verify(g.dlc.has_dlc("act1_hearth") and registry.has_dlc("act1_hearth") and registry.has_dlc("comet_cottage"),"bundled chapter and companion survive repeated scans")
	verify(slots.size()==6 and ready.size()==2 and ready[0].id=="prologue" and ready[1].id=="act1_hearth" and slots==g.dlc.list_chapters(),"two of six chapters ready in order")
	var a=s.act1
	verify(dual(a.books.en,a.books.zh_CN),"Act I bilingual keys, speakers, choices and sequence lengths")
	for locale in ["zh_CN","en"]:
		if g.locale!=locale:tap(KEY_F2)
		var layout=true
		var px=44 if locale=="zh_CN" else 40
		var book=a.books[locale]
		for id in a.FLOW+["retry"]:
			if id in ["stones","overture","dirge","thaw"]:continue
			var entries=[book.retry] if id=="retry" else book[id]
			for entry in entries:
				var font=g.roman if "|" in entry else g.italic
				if !fits(entry.split("|")[-1],font,px,1410.,159.,53.):layout=false
				if id.ends_with("Choice") and !fits(entry,font,35,1190.,53.,53.):layout=false
		verify(layout,"Act I dialogue including retries and both branches fits three rows at 1080p "+locale)
	var icon=load("res://lyre.svg").get_image()
	var ico=FileAccess.open("res://lyre.ico",FileAccess.READ)
	verify(icon.get_size()==Vector2i(512,512) and icon.get_pixel(256,256).a>.95 and icon.get_pixel(0,0).a<.01,"Godot renders the hand-lyre with a transparent rounded frame")
	verify(ico and ico.get_length()>118 and ico.get_16()==0 and ico.get_16()==1 and ico.get_16()==7,"Windows icon contains seven entries")
	s.load_progress(JSON.parse_string('{"act1_done":true,"act1_choices":[1,1]}'))
	verify(s.act1_done and s.act1_choices==[1,1],"identical decisions retain both ordered positions")
	s.load_progress({"act1_done":"yes","act1_choices":[0,1.5]})
	verify(!s.act1_done and s.act1_choices.is_empty(),"invalid chapter fields fall back without affecting the collection")
	s.load_progress({"keeps":[1,2,6],"paths":[0,5],"done":true,"met":true})
	verify(!s.act1_done and s.act1_choices==[] and s.treasures==[1,2,6] and s.routes==[0,5] and s.done and s.met,"v2.4 collector data defaults to an unread Act I")
	# Enable the real writer only with the check suite's private filenames.
	var original=s.save_path
	s.save_path=g.storehouse.prefix+"collection.json"
	g.standalone=true
	g.stage="lane"
	g.act=3
	var leaves={}
	for slot in ["manual","return"]:
		g.x+=325.
		g.storehouse.write_slot(g,slot)
		leaves[slot]=FileAccess.get_file_as_bytes(g.storehouse.file(slot))
	g.stage="desk"
	tap(KEY_G)
	verify(s.reader.items(s)[8][2]=="back" and s.reader.items(s)[9][2]=="act1","new link follows the entire legacy gallery including Back")
	hit(9)
	verify(s.mode=="act1" and a.part=="morning" and g.lyra.visible and !g.light_plane.visible,"click opens a fresh chapter with the painted rig")
	tap(KEY_SPACE)
	s.tick(75.)
	verify(a.line==1 and a.words("en").begins_with("Spike|"),"reading time never consumes a page")
	tap(KEY_F2)
	verify(a.line==1 and g.locale=="zh_CN" and a.words(g.locale)=="斯派克|你好啊！帽衫够帅的！","F2 preserves Spike's line")
	tap(KEY_ESCAPE)
	var t=a.clock
	s.tick(30.)
	verify(a.paused and a.clock==t,"chapter pause stops its clocks")
	click(a.view.option(1,true).get_center())
	verify(s.home() and s.mode=="" and !s.act1_done and g.lyra.forced=="","early exit restores the desk without recording completion")
	for branch in [0,1]:
		act1_route(a,branch)
		var saved=JSON.parse_string(FileAccess.get_file_as_string(s.save_path))
		s.load_progress({})
		s.load_progress(saved)
		verify(s.act1_done and s.act1_choices==[branch,1-branch] and s.routes==[0,5] and s.treasures==[1,2,6] and s.done and s.met,"chapter outcome round-trips alongside old collection fields "+str(branch))
	for slot in leaves:
		var path=g.storehouse.file(slot)
		verify(!leaves[slot].is_empty() and FileAccess.get_file_as_bytes(path)==leaves[slot] and !FileAccess.file_exists(path+".bak"),"prologue bookmark untouched: "+slot)
		DirAccess.remove_absolute(path)
	g.standalone=false
	DirAccess.remove_absolute(s.save_path)
	s.save_path=original

func read_to(a,part):
	for step in 45:
		if s.mode!="act1" or a.part==part or a.choosing() or a.playing():break
		tap(KEY_SPACE)
	verify(a.part==part and s.mode=="act1","read to "+part)

func act1_route(a,branch):
	tap(KEY_G)
	tap(KEY_1)
	verify(s.mode=="act1" and a.part=="morning" and a.choices.is_empty(),"gallery shortcut starts a clean reading")
	read_to(a,"campfireChoice")
	tap(KEY_1+branch)
	verify(a.words(g.locale)==a.books[g.locale].fireReply[branch],"bonfire reply follows choice")
	read_to(a,"barn")
	g._process(.02)
	verify(g.lyra.forced=="boundary_cold_shiver" and is_equal_approx(g.veil.material.get_shader_parameter("chill"),.85),"blizzard drives shiver rig and frost shader")
	read_to(a,"hearth")
	s.tick(2.)
	verify(a.warmth>.4 and a.frost_level<.5 and a.frost_level>.3,"hearth blooms as the frost recedes")
	s.tick(3.)
	verify(!g.veil.visible and a.line==0,"hearth thaws without advancing dialogue")
	read_to(a,"hearthReply")
	verify(a.words(g.locale)==a.books[g.locale].hearthReply[branch],"apple-farm memory answers the bonfire choice")
	read_to(a,"stones")
	g._process(.02)
	g.lyra._process(.02)
	verify(g.lyra.playing and g.lyra.pose=="lyre_eyes_closed" and g.lyra.current.rig is Skeleton2D,"tuning uses the articulated lyre pose")
	var drum=g.score.drum
	click(a.view.stone(a,0))
	tap(KEY_1)
	verify(a.note==0 and g.score.drum==drum+2,"replay stone by click and recover from a wrong note")
	tap(KEY_D)
	s.tick(.6)
	click(a.view.string_box(0).get_center())
	tap(KEY_G)
	verify(a.note==3 and a.part=="stones","three distinct stones via letters and pointer")
	tap(KEY_2)
	verify(a.part=="trade","fourth sound stone attuned")
	read_to(a,"garmentChoice")
	click(a.view.option(1-branch,false).get_center())
	verify(a.choices==[branch,1-branch] and a.words(g.locale)==a.books[g.locale].gift[1-branch],"garment chosen by pointer")
	read_to(a,"overture")
	for n in [0,3,2,4,1]:tap(KEY_1+n)
	verify(a.part=="warning" and g.nocturne.active==0 and g.nocturne._intensity==1.,"first movement restores tenfold brilliance with its shadow cost")
	read_to(a,"dirge")
	var cold=a.frost_level
	for n in [4,2,1,0]:tap(KEY_1+n)
	verify(a.part=="thaw" and g.nocturne.active==5 and is_equal_approx(a.frost_level,3.*cold),"Lunar Dirge triples the chill immediately")
	g._process(.03)
	verify(g.veil.visible and g.cold>.89 and g.lyra.forced=="boundary_cold_shiver","curse reaches the shader and actor")
	var phrases=[[0,3,2],[1,3,4],[4,2,0],[0,1,0],[2,4,3]]
	for i in 5:
		if i==1 and branch==0:
			tap(KEY_2)
			tap(KEY_ESCAPE)
			s.tick(90.)
			verify(a.note==1 and !a.retry,"paused frost cannot steal a note")
			tap(KEY_ESCAPE)
			s.tick(90.)
			verify(a.retry and a.movement==1 and a.note==0 and is_equal_approx(a.frost_level,.62),"frozen hooves restore .62 and only reset the unfinished motif")
			tap(KEY_F2)
			s.tick(90.)
			verify(a.retry and a.movement==1,"retry remains readable across F2 until acknowledged")
			tap(KEY_SPACE)
		var before=a.frost_level
		tap(KEY_1+(phrases[i][0]+1)%5)
		verify(a.movement==i and a.note==0,"out-of-order notes cannot skip motif "+str(i+1))
		for n in phrases[i]:tap(KEY_1+n)
		verify(g.nocturne.active==i and a.movement==i+1 and is_equal_approx(a.frost_level,0. if i==4 else maxf(.04,before-.2)),"ordered thaw and Nocturne effect "+str(i+1))
	g._process(.02)
	verify(a.part=="after" and !g.veil.visible and g.lyra.forced=="serene_acceptance","Waltz clears all ice")
	read_to(a,"giftEcho")
	verify(a.words(g.locale)==a.books[g.locale].giftEcho[1-branch],"finale remembers garment")
	tap(KEY_SPACE)
	verify(a.words(g.locale)==a.books[g.locale].fireEcho[branch],"journal remembers campfire")
	read_to(a,"finale")
	for i in a.books.en.finale.size():tap(KEY_SPACE)
	verify(s.mode=="" and s.home() and g.nocturne.active==-1 and !g.lyra.visible and s.act1_done,"final line returns to the desk with effects cleared")

func act2_checks():
	s.turn_home()
	g.dlc.scan_and_mount()
	var slots=g.dlc.list_chapters()
	# Scope the v3.1 assertions to the slots and links available in that release.
	var ready=slots.slice(0,3).filter(func(ch):return ch.installed and ch.playable)
	verify(g.dlc.has_dlc("act2_tulips") and slots.size()==6 and ready.size()==3 and ready[2].id=="act2_tulips" and slots[2]==ready[2],"Act II mounted and playable, three of six chapters ready")
	var a=s.act2
	verify(dual(a.books.en,a.books.zh_CN),"Act II dialogue, speaker identities, choices and cues match")
	for lang in ["zh_CN","en"]:
		if g.locale!=lang:tap(KEY_F2)
		var layout=true
		var book=a.books[lang]
		var px=44 if lang=="zh_CN" else 40
		for id in a.FLOW:
			if id in ["sonata","elegy"]:continue
			for entry in book[id]:
				var font=g.roman if "|" in entry else g.italic
				if !fits(entry.split("|")[-1],font,px,1410,159,53):layout=false
				if id.ends_with("Choice") and !fits(entry,font,35,1190,53,53):layout=false
		for label in [book.ui.dark,book.ui.play,book.ui.miss+"    ·    "+book.ui.accept%5]:
			if !fits(label,g.italic,28,1740,44,44):layout=false
		verify(layout,"Act II pages, prompts and both choices fit 1080p "+lang)
	s.load_progress({"act2_done":"yes","act2_choices":[1,.5]})
	verify(!s.act2_done and s.act2_choices.is_empty(),"malformed Act II data falls back safely")
	s.load_progress({"keeps":[0,3,6],"paths":[1,4],"done":true,"met":true,"act1_done":true,"act1_choices":[1,0]})
	verify(!s.act2_done and s.act2_choices.is_empty() and s.act1_done and s.act1_choices==[1,0],"v3.0 save defaults to unread Act II")
	var original=s.save_path
	s.save_path=g.storehouse.prefix+"collection.json"
	g.standalone=true
	g.stage="lane"
	g.act=4
	var leaves={}
	for slot in ["manual","return"]:
		g.x+=210.
		g.storehouse.write_slot(g,slot)
		leaves[slot]=FileAccess.get_file_as_bytes(g.storehouse.file(slot))
	g.stage="desk"
	tap(KEY_G)
	var links=s.reader.items(s).slice(0,11)
	var clear_leaf=true
	for i in [6,7,9,10]:
		for j in [6,7,9,10]:
			if i!=j and links[i][0].intersects(links[j][0]):clear_leaf=false
	verify(clear_leaf and links.size()==11 and links[8][2]=="back" and links[9][2]=="act1" and links[10][2]=="act2","Act II appended after Act I, right leaf targets do not overlap")
	hit(10)
	tap(KEY_SPACE)
	s.tick(90.)
	tap(KEY_F2)
	verify(s.mode=="act2" and a.line==1 and g.locale=="zh_CN" and a.words(g.locale).begins_with("飞板璐|"),"click, long pause and language change keep the hill dialogue")
	tap(KEY_ESCAPE)
	var t=a.clock
	s.tick(90.)
	verify(a.paused and a.clock==t,"Act II pause freezes the chapter clock")
	click(a.view.option(1,true).get_center())
	verify(s.mode=="" and s.home() and !s.act2_done and !g.lyra.visible and a.view.mist==null,"early exit releases the chapter without completion")
	for pair in [[0,0],[1,1],[0,1],[1,0]]:
		act2_route(a,pair[0],pair[1])
		var saved=JSON.parse_string(FileAccess.get_file_as_string(s.save_path))
		s.load_progress({})
		s.load_progress(saved)
		verify(s.act2_done and s.act2_choices==pair and s.act1_done and s.act1_choices==[1,0] and s.routes==[1,4] and s.treasures==[0,3,6] and s.met and s.done and saved.language==g.locale,"Act II completion persists beside legacy fields "+str(pair))
	tap(KEY_G)
	tap(KEY_2)
	act2_read(a,"moondancerChoice")
	tap(KEY_1)
	tap(KEY_F2)
	tap(KEY_ESCAPE)
	tap(KEY_2)
	s.load_progress(JSON.parse_string(FileAccess.get_file_as_string(s.save_path)))
	verify(s.act2_done and s.act2_choices==[1,0] and s.home(),"abandoning a replay keeps the last completed pair")
	for slot in leaves:
		var path=g.storehouse.file(slot)
		verify(!leaves[slot].is_empty() and FileAccess.get_file_as_bytes(path)==leaves[slot] and !FileAccess.file_exists(path+".bak"),"Act II preserves prologue bookmark "+slot)
		DirAccess.remove_absolute(path)
	g.standalone=false
	DirAccess.remove_absolute(s.save_path)
	s.save_path=original

func act2_read(a,part):
	for i in 45:
		if s.mode!="act2" or a.part==part or a.choosing() or a.playing():break
		tap(KEY_SPACE)
	verify(s.mode=="act2" and a.part==part,"Act II read to "+part)

func act2_route(a,moon,tulip):
	tap(KEY_G)
	tap(KEY_2)
	verify(s.mode=="act2" and a.part=="hill" and a.choices==[] and a.blooms==0,"G then 2 opens a clean reading")
	act2_read(a,"boundary")
	g._process(.02)
	verify(g.cold>.8 and g.veil.visible and g.lyra.forced=="boundary_cold_shiver","conduit cannot cross the winter boundary")
	act2_read(a,"moondancerChoice")
	tap(KEY_1+moon)
	verify(a.words(g.locale)==a.books[g.locale].reply[moon],"Moondancer reply follows the choice")
	act2_read(a,"mornings")
	tap(KEY_5)
	s.tick(45.)
	verify(a.note==0 and a.blooms==0 and a.warmth==0.,"a missed chord and waiting cannot accept a bloom")
	var days=[1,7,14,20]
	for i in 4:
		var frost=a.frost_level
		var warmth=a.warmth
		match i:
			0:tap(KEY_SPACE)
			1:click(Vector2(1284,460))
			2:tap(KEY_5)
			3:tap(KEY_F)
		g._process(.03)
		verify(a.blooms==days[i] and a.view.bloom_count==days[i] and a.warmth>warmth and g.cold<frost,"bouquet grows and frost retreats on morning "+str(days[i]))
	verify(a.part=="bouquet" and !g.veil.visible and a.warmth==1.,"the twentieth bloom clears the frost")
	act2_read(a,"tulipChoice")
	click(a.view.option(tulip,false).get_center())
	verify(a.choices==[moon,tulip] and a.words(g.locale)==a.books[g.locale].farewell[tulip],"journal or candlelight remembered")
	act2_read(a,"frameEcho")
	verify(a.words(g.locale)==a.books[g.locale].frameEcho[moon],"photograph recalls Moondancer")
	act2_read(a,"sonata")
	tap(KEY_D)
	verify(a.note==1 and !a.blind(),"Sonata opens in candlelight")
	click(a.view.string_box(0).get_center())
	verify(a.note==2 and a.blind() and g.nocturne.active==3,"Movement IV drains sight for the third cue")
	tap(KEY_2)
	s.tick(30.)
	tap(KEY_F2)
	var drum=g.score.drum
	tap(KEY_R)
	verify(a.blind() and a.note==2 and g.score.drum==drum+1 and a.ringing==1.,"blindness survives a miss, preview expiry, F2 and cue replay")
	tap(KEY_4)
	click(a.view.string_box(1).get_center())
	verify(a.note==4 and a.blind(),"fourth note remains in darkness")
	tap(KEY_G)
	verify(a.part=="lucid" and !a.blind() and g.nocturne.active==-1,"fifth note restores sight immediately")
	act2_read(a,"elegy")
	g._process(.02)
	g.lyra._process(.02)
	verify(a.shielded() and g.lyra.pose=="lyre_eyes_closed" and g.lyra.current.rig is Skeleton2D,"four stones shelter the articulated lyre pose")
	tap(KEY_1)
	verify(a.note==0 and !a.view.mist.visible,"a missed Elegy note cannot open the rift")
	for n in [4,3,1,2,0]:tap(KEY_1+n)
	g._process(.02)
	s.tick(1.4)
	verify(a.part=="abyss" and a.shielded() and a.view.mist.visible and a.view.iron.visible and a.view.fall==1. and g.nocturne.active==6,"Movement VII opens the shielded mist and iron platform")
	s.tick(45.)
	verify(a.line==0 and a.view.mist.visible and a.shielded(),"abyss awaits the reader after the Nocturne preview fades")
	act2_read(a,"sugar")
	g._process(.02)
	verify(!a.shielded() and !a.view.mist.visible and g.lyra.forced=="boundary_cold_shiver","Sugarcube Corner returns to the waking cold")
	act2_read(a,"moonEcho")
	verify(a.words(g.locale)==a.books[g.locale].moonEcho[moon],"final dance echoes the corridor choice")
	tap(KEY_SPACE)
	verify(a.words(g.locale)==a.books[g.locale].tulipEcho[tulip],"last rest echoes the tulip choice")
	tap(KEY_SPACE)
	for i in a.books.en.finale.size():tap(KEY_SPACE)
	verify(s.mode=="" and s.home() and s.act2_done and !g.lyra.visible and !g.veil.visible and g.nocturne.active==-1,"Act II concludes at the desk with all effects cleared")

func act3_checks():
	s.turn_home()
	# Reconstruct the v3.2 installation for its exact registry and link assertions.
	var current=g.dlc
	g.dlc=preload("res://dlc_registry.gd").new()
	for id in ["comet_cottage","act1_hearth","act2_tulips","act3_comet"]:
		g.dlc.mount_manifest_dict(JSON.parse_string(FileAccess.get_file_as_string("res://dlc/"+id+"/manifest.json")))
	var slots=g.dlc.list_chapters()
	var ready=slots.filter(func(ch):return ch.installed and ch.playable)
	verify(g.dlc.has_dlc("act3_comet") and slots.size()==6 and ready==slots.slice(0,4) and ready[3].id=="act3_comet","Act III installed and playable, four of six chapters ready")
	var manifest=g.dlc.mounted_dlcs.act3_comet
	verify(manifest.kind=="chapter" and manifest.chapter_id=="act3_comet" and manifest.version=="1.0.0" and !slots[4].playable and !slots[5].playable,"Act III manifest and future chapter slots")
	var a=s.act3
	verify(dual(a.books.en,a.books.zh_CN),"Act III bilingual page, speaker, seal and prompt parity")
	verify(a.books.en.cipher.size()==4 and a.NOTES.cipher==[1,3,2,4] and a.NOTES.bridge==[0,2,4,3,1],"four forbidden phrases and five-note bridge")
	var zh_text=JSON.stringify(a.books.zh_CN)
	var names=["天琴心弦","雪石膏·彗星蹄","半月影","新月辉","露娜公主","唤夜者","苍穹之夜曲","阴影序曲",
		"暮光安魂曲","孤寂的二重奏","破晓将至","半月影的回响曲","花岗岩·曳步","小慈","绿青苹·史密斯",
		"小马镇公墓","琥珀色瞳孔","小蝶","奥克塔维娅","梅洛蒂娅","巴德先生","J.R. 巴德","维尼尔·斯酷奇",
		"黑胶","锈毡剧院","格林·桑德","第九诅咒","时间胶囊","缓冲区"]
	verify(names.all(func(term):return zh_text.contains(term)) and a.books.zh_CN.cipher==["她","夜曲的谱写","遗忘领域","作战室大爆炸"],"canonical Act III names and four forbidden phrases")
	for lang in ["zh_CN","en"]:
		if g.locale!=lang:tap(KEY_F2)
		var book=a.books[lang]
		var px=44 if lang=="zh_CN" else 40
		var layout=true
		for id in a.FLOW:
			for entry in book[id]:
				var font=g.roman if "|" in entry else g.italic
				if !fits(entry.split("|")[-1],font,px,1410,159,53):layout=false
				if id.ends_with("Choice") and !fits(entry,g.italic,35,1284,53,53):layout=false
				if id=="cipher" and !fits(entry,g.roman,40,575,53,53):layout=false
		for label in [book.ui.watch,book.ui.play,book.ui.miss]:
			if !fits(label,g.italic,28,1740,44,44):layout=false
		var headers=true
		for title in book.titles:
			if !fits(title,g.italic,33,593,48,48):headers=false
		for title in [book.ui.buffer+"     3 / 4",book.bridge[0]+"     4 / 5"]:
			if !fits(title,g.roman,39,1740,53,53):headers=false
		verify(headers and fits(book.ui.keys,g.small,24,430,38,38),"Act III headers, control hints and score counters fit "+lang)
		verify(layout,"Act III dialogue, choices, seals and prompts fit 1080p "+lang)
		tap(KEY_G)
		var links=s.reader.items(s)
		var actions=links.map(func(link):return link[2])
		verify(actions==["chapter","chapter","chapter","chapter","chapter","chapter","archive","room","back","act1","act2","act3"],"unchanged gallery indices and Act III at 11 "+lang)
		var clear_leaf=true
		for i in [6,7,9,10,11]:
			var r=links[i][0]
			if r.position.y<=586 or r.end.y>=860 or r.position.x<1020 or r.end.x>1640:clear_leaf=false
			for j in links.size():
				if i!=j and r.intersects(links[j][0]):clear_leaf=false
			var width=r.size.x-(42 if i<8 else 70)
			if !fits(links[i][1]+("    ✓" if i>8 else ""),g.italic,22,width,40,40):clear_leaf=false
		verify(clear_leaf and links[6][0].position.y==links[7][0].position.y,"Act III gallery targets and completed labels fit below epigraph "+lang)
		verify(links[11][1].contains(manifest.title_zh if lang=="zh_CN" else manifest.title_en) and s.point(links[11][0].get_center())==11,"Act III localized manifest title and click target "+lang)
		tap(KEY_ESCAPE)
	for bad in [null,"01",[0],[1,0,1],[1,1.5],[2,0],[false,1],[0,"1"]]:
		s.load_progress({"act3_done":"yes","act3_choices":bad})
		verify(!s.act3_done and s.act3_choices.is_empty(),"invalid Act III fields default safely "+str(bad))
	s.load_progress({"keeps":[0,2,6],"paths":[1,3],"met":true,"done":true,
		"act1_done":true,"act1_choices":[1,0],"act2_done":true,"act2_choices":[0,1]})
	verify(!s.act3_done and s.act3_choices.is_empty() and s.act2_done and s.act1_done,"v3.1 collection opens with Act III unread")
	var original=s.save_path
	s.save_path=g.storehouse.prefix+"collection.json"
	g.standalone=true
	g.stage="lane"
	g.act=5
	var leaves={}
	for slot in ["manual","return"]:
		g.x+=211.
		g.storehouse.write_slot(g,slot)
		leaves[slot]=FileAccess.get_file_as_bytes(g.storehouse.file(slot))
	g.stage="desk"
	tap(KEY_G)
	hit(11)
	tap(KEY_SPACE)
	s.tick(92.)
	tap(KEY_F2)
	verify(s.mode=="act3" and a.line==1 and a.words(g.locale).begins_with("雪石膏·彗星蹄博士|") and !g.lyra.visible,"Act III click and live F2 preserve the private journal")
	tap(KEY_ESCAPE)
	var t=a.clock
	s.tick(60.)
	verify(a.paused and a.clock==t,"Act III pause holds the archive")
	click(a.view.option(0,true).get_center())
	verify(!a.paused and a.line==1,"resume by pointer returns to the same page")
	tap(KEY_ESCAPE)
	tap(KEY_2)
	verify(s.mode=="" and s.home() and !s.act3_done and !g.lyra.visible and a.view.kitten==null,"early Act III exit releases the scene")
	for pair in [[0,0],[0,1],[1,1],[1,0]]:
		act3_route(a,pair)
		var saved=JSON.parse_string(FileAccess.get_file_as_string(s.save_path))
		s.load_progress({})
		s.load_progress(saved)
		verify(s.act3_done and s.act3_choices==pair and saved.language==g.locale,"Act III completion survives reload "+str(pair))
		verify(s.act1_done and s.act1_choices==[1,0] and s.act2_done and s.act2_choices==[0,1] and s.done and s.met and s.routes==[1,3] and s.treasures==[0,2,6],"Act III preserves earlier completions, choices and keepsakes "+str(pair))
	tap(KEY_G)
	verify(s.reader.items(s)[11][1].ends_with("✓"),"gallery marks the completed Act III after reload")
	tap(KEY_ESCAPE)
	s.open_act3()
	verify(s.chapter()==a and a.part=="archive" and a.choices.is_empty(),"direct Act III entry starts a clean replay")
	act3_read(a,"graniteChoice")
	tap(KEY_1)
	tap(KEY_F2)
	tap(KEY_ESCAPE)
	click(a.view.option(1,true).get_center())
	s.load_progress(JSON.parse_string(FileAccess.get_file_as_string(s.save_path)))
	verify(s.home() and s.mode=="" and s.act3_done and s.act3_choices==[1,0],"abandoning Act III after F2 keeps the completed pair")
	for slot in leaves:
		var path=g.storehouse.file(slot)
		verify(!leaves[slot].is_empty() and FileAccess.get_file_as_bytes(path)==leaves[slot] and !FileAccess.file_exists(path+".bak"),"Act III preserves prologue bookmark "+slot)
		DirAccess.remove_absolute(path)
	g.standalone=false
	DirAccess.remove_absolute(s.save_path)
	s.save_path=original
	g.dlc=current

func act3_read(a,part):
	for i in 40:
		if s.mode!="act3" or a.part==part or a.choosing() or a.playing() or a.part=="comet":break
		tap(KEY_SPACE)
	verify(s.mode=="act3" and a.part==part,"Act III read to "+part)

func act3_score(a,notes):
	var id=a.part
	g._process(.02)
	g.lyra._process(.02)
	verify(g.lyra.playing and g.lyra.current.rig is Skeleton2D and g.lyra.pose=="lyre_eyes_closed","articulated lyre in "+id)
	for i in notes.size():
		tap(KEY_1+(notes[i]+1)%5)
		s.tick(90.)
		tap(KEY_F2)
		var drum=g.score.drum
		tap(KEY_R)
		verify(a.part==id and a.note==i and g.score.drum==drum+1 and a.ringing==1.,"miss, wait, language switch and replay preserve "+id+str(i))
		tap(KEY_ESCAPE)
		var t=a.clock
		s.tick(50.)
		tap(KEY_ESCAPE)
		verify(!a.paused and a.clock==t and a.note==i,"pause freezes "+id+str(i))
		match i%3:
			0:tap(KEY_1+notes[i])
			1:click(a.view.string_box(notes[i]).get_center())
			2:tap(a.KEYS[notes[i]])
		if id=="cipher":
			var locked=a.part=="tomb" if i==3 else a.part=="cipher" and a.note==i+1
			verify(locked and g.nocturne.active==7,"Movement VIII stabilizes seal "+str(i+1))
		else:
			verify(a.rings()==i+1 and (g.nocturne.active==8 if i==4 else g.nocturne.active!=8),"bridge weaves ring "+str(i+1))

func act3_route(a,pair):
	tap(KEY_G)
	tap(KEY_3)
	verify(s.mode=="act3" and a.part=="archive" and !g.lyra.visible and a.choices==[],"G then 3 begins a fresh archive "+str(pair))
	act3_read(a,"granite")
	s.tick(.02)
	verify(g.lyra.visible and a.place==1,"Lyra returns beside Granite")
	act3_read(a,"graniteChoice")
	tap(KEY_1+pair[0])
	verify(a.words(g.locale)==a.books[g.locale].reply[pair[0]],"Granite hears the chosen reply")
	act3_read(a,"cipher")
	act3_score(a,[1,3,2,4])
	s.tick(60.)
	verify(a.part=="tomb" and a.line==0 and !a.view.ink.visible,"the tomb remains legible when Movement VIII fades")
	act3_read(a,"carry")
	verify(a.words(g.locale)==a.books[g.locale].carry[pair[0]],"the adoption recalls Granite")
	act3_read(a,"comet")
	s.tick(60.)
	click(Vector2(244,200))
	verify(a.line==0 and a.cat.state=="watch" and a.cat!=s.comet,"Comet waits for direct contact")
	tap(KEY_SPACE if pair[0] else KEY_C)
	s.tick(60.)
	verify(a.line==1 and a.cat.state=="wake_forget" and a.view.kitten.visible,"Comet blinks and waits through a long pause")
	if pair[1]:tap(KEY_C)
	else:click(a.view.kitten.to_global(a.cat.HOME))
	s.tick(1.2)
	verify(a.part=="nuzzle" and a.cat.state=="nuzzle" and a.cat.step>0. and a.purr.stream is AudioStreamWAV,"Comet approaches and purrs")
	act3_read(a,"cometChoice")
	click(a.view.option(pair[1],false).get_center())
	verify(a.choices==pair and a.words(g.locale)==a.books[g.locale].nest[pair[1]],"ordered Comet and Granite choices")
	act3_read(a,"theatre")
	act3_read(a,"bridge")
	act3_score(a,[0,2,4,3,1])
	s.tick(60.)
	verify(a.part=="answer" and a.line==0 and a.rings()==5 and a.view.aura.visible,"five rings remain while the echo waits")
	act3_read(a,"graniteEcho")
	verify(a.words(g.locale)==a.books[g.locale].graniteEcho[pair[0]],"the hearth recalls Granite")
	tap(KEY_SPACE)
	verify(a.words(g.locale)==a.books[g.locale].cometEcho[pair[1]],"the hearth recalls Comet")
	tap(KEY_SPACE)
	verify(a.last_page() and a.hearth(),"last page by the fire")
	tap(KEY_SPACE)
	verify(s.home() and s.mode=="" and s.act3_done and !g.lyra.visible and g.nocturne.active==-1 and a.view.aura==null and a.purr==null,"Act III returns to a clean desk")


func act4_checks():
	s.turn_home()
	var slots=g.dlc.list_chapters()
	var ready=slots.filter(func(ch):return ch.installed and ch.playable)
	verify(g.dlc.has_dlc("act4_discord") and slots.size()==6 and ready==slots.slice(0,5) and ready[4].id=="act4_discord" and !slots[5].playable,"Act IV is the fifth of six chapters")
	var manifest=g.dlc.mounted_dlcs.act4_discord
	verify(manifest.version=="1.0.0" and manifest.chapter_id==manifest.id and manifest.kind=="chapter","Act IV manifest identity")
	var a=s.act4
	for name in ["aria","discord","filly","escher_town","station","wedding","alley","dusk","hearth","iron"]:
		var tex=load("res://art/act4/"+name+".png")
		var sprite=name in ["aria","discord","filly"]
		var valid=tex is Texture2D and tex.get_width()>=1024
		# The approved portrait is narrower than the original landscape artwork.
		if name=="discord":valid=tex is Texture2D and tex.get_size()==Vector2(680,960)
		if valid and sprite:
			var pixels=tex.get_image()
			valid=pixels.get_pixel(0,0).a<.01 and pixels.get_pixelv(pixels.get_size()/2).a>.9
		elif valid:valid=tex.get_size()==Vector2(1920,1080)
		verify(valid,"Act IV paint, size and alpha "+name)
	verify(dual(a.books.en,a.books.zh_CN),"Act IV bilingual speaker and array parity")
	verify(a.NOTES=={"choir":[0,4,2,3,1],"rescue":[1,3,2],"requiem":[2,1,4,0]},"Act IV musical phrases")
	var words=JSON.stringify(a.books.zh_CN)
	for term in ["天琴心弦","阿丽娅公主","遗忘领域","苍穹","无序","甜贝儿","轰隆","规板","风歌","深秋","剪剪","蛋糕太太","焦糖仔","风哨子","暮光闪闪","塞拉斯蒂娅公主","唤夜者","暮光安魂曲","夜之悲歌","彗星","方尖碑","市政厅"]:
		verify(words.contains(term),"Act IV terminology "+term)
	for lang in ["en","zh_CN"]:
		if g.locale!=lang:tap(KEY_F2)
		var d=a.books[lang]
		var px=44 if lang=="zh_CN" else 40
		for id in a.FLOW:
			var valid=true
			for entry in d[id]:
				var bits=entry.split("|")
				if !fits(bits[-1],g.roman if bits.size()>1 else g.italic,px,1410,159,53):valid=false
				if bits.size()>1 and !fits(bits[0],g.small,32,536,48,48):valid=false
				if id.ends_with("Choice") and !fits("1    ·    "+entry,g.italic,35,a.view.option(0,false).size.x-76,53,53):valid=false
			verify(valid,"Act IV measured captions "+lang+" "+id)
		var layout=fits(d.ui.keys,g.small,24,430,38,38)
		for label in d.titles:
			if !fits(("第四幕   /   " if lang=="zh_CN" else "Act IV   /   ")+label,g.italic,33,593,48,48):layout=false
		for label in [d.ui.guide,d.ui.miss,d.ui.play]:
			if !fits(label,g.italic,28,1740,44,44):layout=false
		for label in d.rescue+[d.ui.choir,d.ui.requiem,d.ui.slip]:
			if !fits(label+"     4 / 5",g.roman,39,1740,53,53):layout=false
		verify(layout and fits(d.ui.replay,g.italic,27,280,42,42),"Act IV control and music bounds "+lang)
		tap(KEY_G)
		var links=s.reader.items(s)
		var actions=links.map(func(link):return link[2])
		verify(actions==["chapter","chapter","chapter","chapter","chapter","chapter","archive","room","back","act1","act2","act3","act4"],"Act IV stable gallery indices "+lang)
		for i in [6,7,9,10,11,12]:
			var r=links[i][0]
			var clear=r.position.y>586 and r.end.y<855 and r.position.x>=1020 and r.end.x<=1640
			for j in links.size():
				if i!=j and r.intersects(links[j][0]):clear=false
			var width=r.size.x-(42 if i<8 else 70)
			verify(clear and s.point(r.get_center())==i and fits(links[i][1]+("    ✓" if i>8 else ""),g.italic,22,width,40,40),"Act IV gallery label & target "+lang+" "+str(i))
		verify(links[6][0].position.y==links[7][0].position.y and links[12][0].end.y+42<855 and links[12][1].contains(manifest.title_zh if lang=="zh_CN" else manifest.title_en),"Act IV gallery leaves room for finale "+lang)
		tap(KEY_ESCAPE)
	for bad in [null,"01",[true,1],[1,1,0],[],[1],[2,1],[0,1.5],["0",0],{}]:
		s.load_progress({"act4_done":1,"act4_choices":bad})
		verify(!s.act4_done and s.act4_choices.is_empty(),"invalid Act IV data "+str(bad))
	s.load_progress({"keeps":[0,3,6],"paths":[1,2],"met":true,"done":true,
		"act1_done":true,"act1_choices":[1,0],"act2_done":true,"act2_choices":[0,0],"act3_done":true,"act3_choices":[0,1]})
	verify(!s.act4_done and s.act4_choices.is_empty() and s.act3_done,"pre-3.3 profile opens at the desk")
	var original=s.save_path
	s.save_path=g.storehouse.prefix+"act4.json"
	g.standalone=true
	var bookmarks={}
	g.stage="lane"
	g.act=4
	for slot in ["manual","return"]:
		g.x+=170.
		g.storehouse.write_slot(g,slot)
		bookmarks[slot]=FileAccess.get_file_as_bytes(g.storehouse.file(slot))
	g.stage="desk"
	tap(KEY_G)
	hit(12)
	click(Vector2(880,540))
	s.tick(180.)
	tap(KEY_F2)
	verify(s.chapter()==a and a.part=="descent" and a.line==1 and a.words(g.locale)==a.books.en.descent[1],"Act IV pointer entry and long hold across F2")
	tap(KEY_ESCAPE)
	click(a.view.option(1,true).get_center())
	verify(s.home() and s.mode=="" and !s.act4_done and a.view.layers.is_empty(),"abandon Act IV before first choice")
	for pair in [[0,0],[0,1],[1,0],[1,1]]:
		act4_route(a,pair)
		var saved=JSON.parse_string(FileAccess.get_file_as_string(s.save_path))
		s.load_progress({})
		s.load_progress(saved)
		verify(s.act4_done and s.act4_choices==pair and saved.language==g.locale,"persist both Act IV decisions "+str(pair))
		verify(s.act1_done and s.act2_done and s.act3_done and s.act1_choices==[1,0] and s.act2_choices==[0,0] and s.act3_choices==[0,1] and s.done and s.met and s.routes==[1,2] and s.treasures==[0,3,6],"Act IV leaves earlier routes and keepsakes intact "+str(pair))
	tap(KEY_G)
	verify(s.reader.items(s)[12][1].ends_with("✓"),"Act IV completion marked")
	tap(KEY_ESCAPE)
	s.open_act4()
	verify(s.chapter()==a and a.part=="descent" and a.choices.is_empty(),"Act IV direct replay")
	act4_read(a,"choir")
	for n in a.NOTES.choir:tap(KEY_1+n)
	act4_read(a,"guardianChoice")
	tap(KEY_1)
	tap(KEY_F2)
	tap(KEY_ESCAPE)
	tap(KEY_2)
	s.load_progress(JSON.parse_string(FileAccess.get_file_as_string(s.save_path)))
	verify(s.home() and s.mode=="" and s.act4_done and s.act4_choices==[1,1],"Act IV exit during replay preserves last completed pair")
	for slot in bookmarks:
		var path=g.storehouse.file(slot)
		verify(!bookmarks[slot].is_empty() and FileAccess.get_file_as_bytes(path)==bookmarks[slot] and !FileAccess.file_exists(path+".bak"),"Act IV bookmark byte identity "+slot)
		DirAccess.remove_absolute(path)
	g.standalone=false
	DirAccess.remove_absolute(s.save_path)
	s.save_path=original

func act4_read(a,goal):
	for i in 50:
		if s.mode!="act4" or a.part==goal or a.choosing() or a.playing():break
		tap(KEY_SPACE)
	s.tick(.02)
	verify(s.mode=="act4" and a.part==goal,"Act IV read to "+goal)

func act4_play(a,method):
	var id=a.part
	var notes=a.phrase()
	g.lyra._process(.02)
	verify(g.lyra.current.rig is Skeleton2D and g.lyra.playing==(id!="rescue"),"Act IV registered Lyra pose "+id)
	for i in notes.size():
		var n=notes[i]
		tap(KEY_1+(n+1)%5)
		verify(a.part==id and a.note==i and a.missed>0.,"Act IV rejects wrong note "+id+str(i))
		s.tick(90.)
		tap(KEY_F2)
		var drum=g.score.drum
		if i%2:click(a.view.REPLAY.get_center())
		else:tap(KEY_R)
		verify(a.part==id and a.note==i and g.score.drum==drum+1 and a.ringing==1.,"Act IV explicit replay across F2 "+id+str(i))
		tap(KEY_ESCAPE)
		var t=a.clock
		s.tick(30.)
		if i%2:click(a.view.option(0,true).get_center())
		else:tap(KEY_ESCAPE)
		verify(!a.paused and a.clock==t and a.note==i,"Act IV paused beat "+id+str(i))
		if id=="rescue" and method==0:tap(KEY_SPACE)
		elif id=="rescue" and method==1:click(Vector2(921,511))
		elif method==2:click(a.view.string_box(n).get_center())
		elif method==3:tap(a.KEYS[n])
		else:tap(KEY_1+n)
		s.tick(.24)
		var arrived=a.part==a.FLOW[a.FLOW.find(id)+1] if i+1==notes.size() else a.part==id and a.note==i+1
		verify(arrived,"Act IV correct beat "+id+str(i))
		if id=="requiem":
			if i<2:verify(g.nocturne.active==7 and a.warmth>.8 and a.frost<.7,"Requiem briefly restores warmth")
			else:verify(g.nocturne.active==-1 and a.frost>.83 and a.warmth==0.,"Requiem loses its grip")

func act4_route(a,pair):
	tap(KEY_G)
	tap(KEY_4)
	var method=pair[0]*2+pair[1]
	verify(s.chapter()==a and a.place==0 and a.choices==[],"G then 4 opens the descent "+str(pair))
	act4_read(a,"choir")
	verify(a.view.aria.visible and a.view.mist.visible and a.view.iron.visible,"Aria above rust and water")
	act4_play(a,method)
	act4_read(a,"guardianChoice")
	click(a.view.option(pair[0],false).get_center())
	verify(a.part=="summons" and a.words(g.locale)==a.books[g.locale].summons[pair[0]],"window decision")
	act4_read(a,"rescue")
	verify(a.place==2 and a.view.chaos.visible and a.view.filly.visible,"storm rescue awaits input")
	act4_play(a,method)
	verify(a.part=="obelisk" and a.view.host.visible,"debate beside the obelisk")
	act4_read(a,"requiem")
	act4_play(a,method)
	act4_read(a,"weddingChoice")
	tap(KEY_1+pair[1])
	verify(a.part=="blessing" and a.words(g.locale)==a.books[g.locale].blessing[pair[1]],"wedding decision")
	act4_read(a,"station")
	verify(a.place==4 and a.view.steam.visible,"steam platform")
	act4_read(a,"guardianEcho")
	verify(a.cat.state=="nuzzle" and a.view.kitten.visible and a.purr.playing and a.words(g.locale)==a.books[g.locale].guardianEcho[pair[0]],"Comet and the guardian echo")
	tap(KEY_ESCAPE)
	s.tick(12.)
	verify(a.purr.stream_paused and a.paused and a.part=="guardianEcho","Act IV pause silences the hearth")
	tap(KEY_ESCAPE)
	tap(KEY_SPACE)
	verify(a.words(g.locale)==a.books[g.locale].weddingEcho[pair[1]],"wedding echo under the letter")
	act4_read(a,"finale")
	for i in a.books.en.finale.size():tap(KEY_SPACE)
	verify(s.home() and s.mode=="" and !g.lyra.visible and g.nocturne.active==-1 and a.purr==null and a.view.layers.is_empty(),"Act IV clean return to desk")

func act5_checks():
	s.turn_home()
	g.dlc.scan_and_mount()
	var slots=g.dlc.list_chapters()
	var ready=slots.filter(func(ch):return ch.installed and ch.playable)
	verify(g.dlc.has_dlc("act5_finale") and slots.size()==6 and ready==slots and ready[5].id=="act5_finale","Act V completes six playable chapters")
	var manifest=g.dlc.mounted_dlcs.act5_finale
	verify(manifest.version=="1.0.0" and manifest.chapter_id==manifest.id and manifest.kind=="chapter","finale manifest identity")
	var a=s.act5
	for name in ["lyra_sweater","petition","hall","storm_chariot","throne_sphere","lantern_room","snow_finale","winter_hearth","embrace"]:
		var tex=load("res://art/act5/"+name+".png")
		var valid=tex is Texture2D and tex.get_width()>=1024
		if valid and name in ["lyra_sweater","petition"]:
			var pixels=tex.get_image()
			# The sitting mare's centre is in the air behind her shoulder.
			var cloth=Vector2(.67,.54) if name=="lyra_sweater" else Vector2(.51,.71)
			valid=pixels.get_pixel(0,0).a<.01 and pixels.get_pixelv(Vector2i(tex.get_size()*cloth)).a>.9
			verify(pixels.has_mipmaps() and pixels.get_pixel(pixels.get_width()-1,0).a<.02,"Act V filtered transparent edges "+name)
		elif valid:valid=tex.get_size()==Vector2(1920,1080)
		verify(valid,"Act V paint, size and alpha "+name)
	verify(a.view.ARIA==s.act4.view.ARIA,"one Aria painting across both acts")
	verify(dual(a.books.en,a.books.zh_CN),"Act V bilingual speaker and array parity")
	verify(a.NOTES=={"lullaby":[0,2,4],"duet":[4,2,0,3,1]},"Only the lullaby and IX have playable phrases")
	var words=JSON.stringify(a.books.zh_CN)
	for term in ["天琴心弦","塞拉斯蒂娅公主","露娜公主","夜骐战车","小星座熊","小蝶","云宝黛茜","萍琪派","瑞瑞","阿丽娅公主","宇宙族母","遗忘领域","苍穹","唤夜者","孤寂的二重奏","破晓将至","彗星","红毛衣","锁链"]:
		verify(words.contains(term),"Act V terminology "+term)
	for lang in ["en","zh_CN"]:
		if g.locale!=lang:tap(KEY_F2)
		var d=a.books[lang]
		s.open("lore")
		var badge=s.reader.chapter_badge(g)
		verify(s.mode=="lore" and "6 / 6" in badge and fits(badge,g.italic,21,556,44,44),"Act V Story & Lore badge "+lang)
		tap(KEY_ESCAPE)
		var px=44 if lang=="zh_CN" else 40
		for id in a.FLOW:
			var valid=true
			for entry in d[id]:
				var bits=entry.split("|")
				if !fits(bits[-1],g.roman if bits.size()>1 else g.italic,px,1410,159,53):valid=false
				var font=g.roman if bits.size()>1 else g.italic
				var rows=a.view.lines(g,bits[-1],font,px,lang=="zh_CN")
				if "".join(rows).replace(" ","")!=bits[-1].replace(" ",""):valid=false
				for row in rows:
					if !fits(row,font,px,1410,53,53):valid=false
				if bits.size()>1 and !fits(bits[0],g.small,32,536,48,48):valid=false
				if id.ends_with("Choice") and !fits("1    ·    "+entry,g.italic,35,a.view.option(0,false).size.x-76,53,53):valid=false
			verify(valid,"Act V measured captions "+lang+" "+id)
		var layout=fits(d.ui.keys,g.small,24,430,38,38)
		for label in d.titles:
			if !fits(("第五幕   /   " if lang=="zh_CN" else "Act V   /   ")+label,g.italic,33,593,48,48):layout=false
		for label in [d.ui.answer,d.ui.miss,d.ui.play]:
			if !fits(label,g.italic,28,1740,44,44):layout=false
		for label in d.lullaby+d.duet:
			if !fits(label+"     4 / 5",g.roman,39,1740,53,53):layout=false
		verify(layout and fits(d.ui.replay,g.italic,27,280,42,42),"Act V control and music bounds "+lang)
		tap(KEY_G)
		var links=s.reader.items(s)
		var actions=links.map(func(link):return link[2])
		verify(actions==["chapter","chapter","chapter","chapter","chapter","chapter","archive","room","back","act1","act2","act3","act4","act5"],"Act V stable gallery indices "+lang)
		for i in [6,7,9,10,11,12,13]:
			var r=links[i][0]
			var clear=r.position.y>586 and r.end.y<855 and r.position.x>=1020 and r.end.x<=1640
			for j in links.size():
				if i!=j and r.intersects(links[j][0]):clear=false
			var width=r.size.x-(42 if i<8 else 70)
			verify(clear and s.point(r.get_center())==i and fits(links[i][1]+("    ✓" if i>8 else ""),g.italic,22,width,40,40),"Act V gallery label & target "+lang+" "+str(i))
		verify(links[6][0].position.y==links[7][0].position.y and links[13][0].end.y==850 and links[13][0].get_center().y==830 and links[13][1].contains(manifest.title_zh if lang=="zh_CN" else manifest.title_en),"Act V reserved fifth row "+lang)
		tap(KEY_ESCAPE)
	for bad in [null,"01",[true,1],[1,1,0],[],[1],[2,1],[0,1.5],["0",0],{}]:
		s.load_progress({"act5_done":1,"act5_choices":bad})
		verify(!s.act5_done and s.act5_choices.is_empty(),"invalid Act V data "+str(bad))
	s.load_progress({"keeps":[0,3,6],"paths":[1,2],"met":true,"done":true,
		"act1_done":true,"act1_choices":[1,0],"act2_done":true,"act2_choices":[0,0],"act3_done":true,"act3_choices":[0,1],"act4_done":true,"act4_choices":[1,0]})
	verify(!s.act5_done and s.act5_choices.is_empty() and s.act4_done,"pre-3.4 profile opens at the desk")
	var original=s.save_path
	s.save_path=g.storehouse.prefix+"act5.json"
	g.standalone=true
	var bookmarks={}
	g.stage="lane"
	g.act=4
	for slot in ["manual","return"]:
		g.x+=170.
		g.storehouse.write_slot(g,slot)
		bookmarks[slot]=FileAccess.get_file_as_bytes(g.storehouse.file(slot))
	g.stage="desk"
	tap(KEY_G)
	hit(13)
	click(Vector2(880,540))
	s.tick(180.)
	tap(KEY_F2)
	verify(s.chapter()==a and a.part=="hall" and a.line==1 and a.words(g.locale)==a.books.en.hall[1],"Act V pointer entry and long hold across F2")
	tap(KEY_ESCAPE)
	click(a.view.option(1,true).get_center())
	verify(s.home() and s.mode=="" and !s.act5_done and a.view.layers.is_empty(),"abandon Act V before first choice")
	for pair in [[0,0],[0,1],[1,0],[1,1]]:
		act5_route(a,pair)
		var saved=JSON.parse_string(FileAccess.get_file_as_string(s.save_path))
		s.load_progress({})
		s.load_progress(saved)
		verify(s.act5_done and s.act5_choices==pair and saved.language==g.locale,"persist both Act V decisions "+str(pair))
		verify(s.act1_done and s.act2_done and s.act3_done and s.act1_choices==[1,0] and s.act2_choices==[0,0] and s.act3_choices==[0,1] and s.act4_done and s.act4_choices==[1,0] and s.done and s.met and s.routes==[1,2] and s.treasures==[0,3,6],"Act V leaves earlier routes and keepsakes intact "+str(pair))
	tap(KEY_G)
	verify(s.reader.items(s)[13][1].ends_with("✓"),"Act V completion marked")
	tap(KEY_ESCAPE)
	s.open_act5()
	verify(s.chapter()==a and a.part=="hall" and a.choices.is_empty(),"Act V direct replay")
	act5_read(a,"lullaby")
	for n in a.NOTES.lullaby:tap(KEY_1+n)
	act5_read(a,"armorChoice")
	tap(KEY_1)
	tap(KEY_F2)
	tap(KEY_ESCAPE)
	tap(KEY_2)
	s.load_progress(JSON.parse_string(FileAccess.get_file_as_string(s.save_path)))
	verify(s.home() and s.mode=="" and s.act5_done and s.act5_choices==[1,1],"Act V abandoned replay preserves last completed pair")
	for slot in bookmarks:
		var path=g.storehouse.file(slot)
		verify(!bookmarks[slot].is_empty() and FileAccess.get_file_as_bytes(path)==bookmarks[slot] and !FileAccess.file_exists(path+".bak"),"Act V bookmark byte identity "+slot)
		DirAccess.remove_absolute(path)
	g.standalone=false
	DirAccess.remove_absolute(s.save_path)
	s.save_path=original

func act5_read(a,goal):
	for i in 50:
		if s.mode!="act5" or a.part==goal or a.choosing() or a.playing():break
		tap(KEY_SPACE)
	s.tick(.02)
	verify(s.mode=="act5" and a.part==goal,"Act V read to "+goal)

func act5_play(a,method):
	s.tick(.02)
	var id=a.part
	var notes=a.phrase()
	g.lyra._process(.02)
	verify(g.lyra.current.rig is Skeleton2D and g.lyra.playing,"Act V registered Lyra pose "+id)
	for i in notes.size():
		var n=notes[i]
		tap(KEY_1+(n+1)%5)
		verify(a.part==id and a.note==i and a.missed>0.,"Act V rejects wrong note "+id+str(i))
		s.tick(90.)
		tap(KEY_F2)
		var drum=g.score.drum
		if i%2:click(a.view.REPLAY.get_center())
		else:tap(KEY_R)
		verify(a.part==id and a.note==i and g.score.drum==drum+1 and a.ringing==1.,"Act V explicit replay across F2 "+id+str(i))
		tap(KEY_ESCAPE)
		var t=a.clock
		s.tick(30.)
		if i%2:click(a.view.option(0,true).get_center())
		else:tap(KEY_ESCAPE)
		verify(!a.paused and a.clock==t and a.note==i,"Act V paused beat "+id+str(i))
		match method:
			0:tap(KEY_1+n)
			1:tap(a.KEYS[n])
			2:click(a.view.string_box(n).get_center())
			3:
				while a.cursor!=n:tap(KEY_RIGHT)
				tap(KEY_SPACE)
		s.tick(.24)
		var arrived=a.part==a.FLOW[a.FLOW.find(id)+1] if i+1==notes.size() else a.part==id and a.note==i+1
		verify(arrived,"Act V correct answer "+id+str(i))
		if id=="duet":verify(g.nocturne.active==8 and a.response>.8 and a.view.aria.visible,"IX answers the violet call "+str(i))

func act5_route(a,pair):
	tap(KEY_G)
	tap(KEY_5)
	var method=pair[0]*2+pair[1]
	verify(s.chapter()==a and a.place==0 and a.choices==[],"G then 5 opens the hotel "+str(pair))
	act5_read(a,"petition")
	verify(a.view.reach.visible and !g.lyra.visible and a.view.reach.bones.size()==4,"Act V reaching pose")
	act5_read(a,"lullaby")
	verify(a.place==1,"Act V chariot")
	act5_play(a,method)
	act5_read(a,"armorChoice")
	click(a.view.option(pair[0],false).get_center())
	verify(a.part=="armor" and a.words(g.locale)==a.books[g.locale].armor[pair[0]],"the chosen warmth")
	act5_read(a,"duet")
	verify(a.place==2 and a.view.sphere.visible and a.view.aria.visible,"Act V porous sphere")
	act5_play(a,method)
	act5_read(a,"dawnChoice")
	verify(a.place==3 and a.view.aria.visible and a.choices==[pair[0]],"the unplayed score")
	tap(KEY_1+pair[1])
	verify(a.part=="gift" and a.words(g.locale)==a.books[g.locale].gift[pair[1]] and g.nocturne.active==9 and !a.playing(),"farewell shimmer, no playable tenth movement")
	act5_read(a,"bow")
	verify(a.books.en.bow[1].contains("unplayed") and a.books.zh_CN.bow[1].contains("一个音也没响"),"both branches leave X silent")
	act5_read(a,"journal")
	verify(a.place==4 and a.view.winter.texture==a.view.JOURNAL and g.nocturne.active==-1,"Act V returns to winter")
	act5_read(a,"snow")
	s.tick(.28)
	verify(a.view.winter.texture==a.view.SNOW and a.room.volume_db>-30.,"chain on the exhale")
	s.tick(2.6)
	verify(a.room.volume_db<-70. and a.line==0,"chain rests on the inhale")
	act5_read(a,"hearth")
	tap(KEY_SPACE)
	s.tick(.35)
	verify(a.cat.state=="wake_forget" and "curse was still here" in a.books.en.hearth[1] and "诅咒还在" in a.books.zh_CN.hearth[1],"even Comet forgets, both routes")
	act5_read(a,"armorEcho")
	verify(a.view.kitten.visible and a.view.sweater.visible and a.cat.state=="nuzzle" and a.purr.playing,"a stranger becomes warm again")
	verify(a.words(g.locale)==a.books[g.locale].armorEcho[pair[0]],"winter recalls the first choice")
	tap(KEY_ESCAPE)
	s.tick(1.)
	verify(a.purr.stream_paused and a.room.stream_paused and a.paused,"winter audio pauses")
	tap(KEY_1)
	tap(KEY_SPACE)
	verify(a.part=="dawnEcho" and a.words(g.locale)==a.books[g.locale].dawnEcho[pair[1]],"winter recalls the farewell")
	act5_read(a,"finale")
	s.tick(240.)
	verify(a.last_page() and a.hearth() and a.choices==pair and a.view.winter.texture==a.view.HEARTH,"no timed cut from the final sentence")
	tap(KEY_SPACE)
	verify(s.home() and s.mode=="" and !g.lyra.visible and g.nocturne.active==-1 and a.purr==null and a.room==null and a.view.layers.is_empty(),"Act V clean return to desk")

# Visit real chapter nodes, including intermediate frames of both dissolves.
func v35_cast_checks():
	var sizes = {
		"act4/aria":Vector2(1440,940),"act5/aria_flute":Vector2(1440,940),
		"act4/discord":Vector2(680,960),"cast_canon/granite_shuffle":Vector2(790,900),
		"cast_canon/applejack":Vector2(697,880),"cast_canon/rarity":Vector2(784,860),
		"cast_canon/twilight":Vector2(744,860),"cast_canon/pinkie":Vector2(763,860),
		"cast_canon/fluttershy":Vector2(811,860),"cast_canon/rainbow":Vector2(782,860)
	}
	for id in ["sleep","alert","nuzzle"]:sizes["cast_canon/comet_"+id]=Vector2(480,420)
	for day in ["01","07","14","20"]:sizes["props/tulips_"+day]=Vector2(960,960)
	for path in sizes:
		var art=load("res://art/"+path+".png")
		verify(art is Texture2D and art.get_size()==sizes[path],"approved painting dimensions "+path)
		var image=art.get_image()
		verify(image.get_pixel(0,0).a==0. and image.get_pixel(image.get_width()-1,image.get_height()-1).a==0.,"clear margins "+path)
	var cat=preload("res://comet_cat.gd").new()
	for pose in ["nap","sleep","wake_forget","watch","chase_ember","pounce","wake","forget","nuzzle","purr","petted"]:
		cat.story_pose(pose)
		cat.tick(.8)
		var id="sleep" if pose in ["nap","sleep"] else "nuzzle" if pose in ["nuzzle","purr","petted"] else "alert"
		verify(cat.painting()==load("res://art/cast_canon/comet_"+id+".png") and cat.pose_weights[cat.COATS.find(cat.painting())]>.99,"Comet paint "+pose)
	cat.react_music()
	verify(cat.twitch_time==cat.clock and cat.hit_test(cat.HOME),"pluck reaches the ears and pet target remains active")
	var source=FileAccess.get_file_as_string("res://chapters/act3_comet/act3_view.gd")
	verify(!source.is_empty() and !source.contains("alder.png"),"retire the substitute in Act III")
	s.turn_home()
	var pages=[
		[["hearth","applejack"],["stones","rarity"]],
		[["hill","rainbow"],["conduit","twilight"],["frame","twilight"],["sugar","pinkie"]],
		[["granite","granite_shuffle"],["sanctuary","fluttershy"],["comet","fluttershy"]],
		[["noon","twilight"],["listen","twilight"]],
		[["storm","rainbow",2],["lullaby","fluttershy"],["embrace","pinkie",1]]
	]
	for i in 5:
		tap(KEY_G)
		tap(KEY_1+i)
		var a=[s.act1,s.act2,s.act3,s.act4,s.act5][i]
		verify(s.mode=="act"+str(i+1),"cast visit "+str(i+1))
		a.choices=[0,0]
		for page in pages[i]:
			if page[0]=="granite":a.enter(g,"cemetery")
			if page[0]=="stones":a.enter(g,"boutique")
			a.enter(g,page[0])
			if page.size()>2:a.line=page[2]
			s.tick(.35)
			var guest=a.view.cast[page[1]]
			verify(guest.surface.is_visible_in_tree() and guest.surface.texture==load("res://art/cast_canon/"+page[1]+".png"),"staged "+str(page))
			verify(guest.surface.get_node(guest.surface.skeleton) is Skeleton2D and guest.surface.get_bone_count()>=5 and guest.lighting.shader==guest.LIGHT,"weighted stage lighting "+str(page))
			var head=guest.bones[1].rotation
			s.tick(.21)
			verify(!is_equal_approx(head,guest.bones[1].rotation) and guest.bones[0].transform==guest.bones[0].rest,"moving head, planted feet "+str(page))
			verify(guest.position.x+guest.w*.5<1920 and guest.position.y-guest.h*.97>55 and guest.position.y<810,"cast inside page "+str(page))
			if page[0]=="stones":
				for j in 4:verify(a.view.stone(a,j).x+110<guest.position.x-guest.w*.5,"unobstructed stone "+str(j))
		if i==1:
			a.enter(g,"sill")
			a.enter(g,"mornings")
			var vase=a.view.petals
			var registered=vase.transform
			for day in ["01","07","14","20"]:
				tap(KEY_SPACE)
				s.tick(.02)
				s.tick(.24)
				verify(vase.material.get_shader_parameter("pose_mix")>0. and vase.material.get_shader_parameter("pose_mix")<1.,"morning dissolve "+day)
				s.tick(.41)
				verify(vase.is_visible_in_tree() and vase.texture==load("res://art/props/tulips_"+day+".png") and registered==vase.transform,"registered vessel "+day)
		if i==3:
			a.enter(g,"descent")
			a.enter(g,"aria")
			s.tick(.5)
			verify(a.view.aria.visible and a.view.aria.bones.size()==6 and a.view.aria.local_point(Vector2(744,929)).is_zero_approx(),"Aria's six influences share the hoof anchor")
			a.enter(g,"storm")
			a.enter(g,"obelisk")
			s.tick(.7)
			verify(a.view.host.surface.is_visible_in_tree() and a.view.host.surface.texture==a.view.HOST and a.view.host.rain>.7,"canon Discord under rain")
		if i==4:
			a.line=2
			s.tick(.1)
			verify(a.embrace() and !a.view.cast.pinkie.visible,"preserve the embrace close-up")
			a.enter(g,"origin")
			a.enter(g,"sphere")
			s.tick(2.)
			var aria=a.view.aria
			var base=aria.global_transform
			verify(aria.visible and aria.surface.texture==a.view.ARIA and aria.flute_mix==0.,"standing before IX")
			a.enter(g,"duet")
			s.tick(.21)
			verify(aria.flute_mix>0. and aria.flute_mix<1. and aria.global_transform==base,"flute rise is continuous")
			s.tick(.5)
			for j in 5:
				verify(aria.surface.texture==a.view.FLUTE and aria.global_transform==base and aria.flute_point(Vector2(25,466)).x>690.,"flute registered on call "+str(j))
				tap(KEY_1+a.phrase()[a.note])
				s.tick(.6)
			verify(a.part=="answer" and aria.flute_mix==1.,"hold the final silver note")
			a.enter(g,"price")
			s.tick(.2)
			verify(aria.flute_mix>0. and aria.flute_mix<1.,"lowering flute")
			s.tick(.6)
			verify(aria.visible and aria.surface.texture==a.view.ARIA and aria.flute_mix==0. and aria.global_transform==base,"standing for the unplayed movement")
		s.turn_home()
		verify(a.view.cast.is_empty(),"guest nodes released "+str(i+1))
