extends RefCounted
## Deterministic utility-driven town AI for Ponyville's residents and passersby.
## Replaces mechanical sine-wave pacing and conveyor-belt crowds with purposeful
## POI routines, weather/lamp sheltering, curse-driven gaze erosion, and melody listening.

const RES_POIS=[
	# 0 Honeycomb (Sugarcube Corner): porch, eaves shelter, display window, curb look
	[
		{"dx":0.,"face":1,"sun":1.2,"rain":1.3,"lamp":1.0,"min_d":7.5,"max_d":13.0,"tag":"porch"},
		{"dx":-48.,"face":1,"sun":0.4,"rain":2.4,"lamp":1.0,"min_d":8.0,"max_d":14.5,"tag":"shelter"},
		{"dx":68.,"face":1,"sun":1.5,"rain":0.2,"lamp":1.0,"min_d":6.5,"max_d":11.5,"tag":"window"},
		{"dx":106.,"face":1,"sun":0.9,"rain":0.05,"lamp":1.1,"min_d":5.5,"max_d":9.5,"tag":"curb"}
	],
	# 1 Stitch (Bridge Postman): post spot, bridge rail, hill lookout, warm lamp edge
	[
		{"dx":0.,"face":1,"sun":1.2,"rain":1.1,"lamp":1.1,"min_d":6.5,"max_d":12.0,"tag":"post"},
		{"dx":-88.,"face":-1,"sun":1.3,"rain":0.25,"lamp":0.4,"min_d":6.0,"max_d":10.5,"tag":"rail"},
		{"dx":102.,"face":1,"sun":0.9,"rain":1.2,"lamp":1.0,"min_d":6.5,"max_d":11.5,"tag":"lookout"},
		{"dx":144.,"face":1,"sun":0.35,"rain":0.6,"lamp":2.8,"min_d":8.5,"max_d":15.0,"tag":"lamp"}
	],
	# 2 Folio (Golden Oak Library): porch reading, sleeping-reader window, garden air
	[
		{"dx":0.,"face":-1,"sun":1.3,"rain":1.8,"lamp":1.0,"min_d":10.5,"max_d":17.5,"tag":"porch"},
		{"dx":-64.,"face":-1,"sun":1.0,"rain":2.2,"lamp":1.0,"min_d":10.0,"max_d":18.0,"tag":"window"},
		{"dx":56.,"face":1,"sun":0.85,"rain":0.08,"lamp":1.0,"min_d":7.5,"max_d":12.5,"tag":"garden"}
	]
]
const RES_SPEED=[48.,52.,40.]

const PASSER_STOPS=[
	# 0 Alder (warm elder, sunlit strolls & bakery/lamp stops)
	[
		{"x":545.,"sun":1.3,"rain":1.9,"lamp":1.0,"dwell":[4.5,8.0],"tag":"bakery"},
		{"x":1185.,"sun":1.6,"rain":0.3,"lamp":0.8,"dwell":[5.0,8.5],"tag":"market"},
		{"x":1680.,"sun":0.9,"rain":0.8,"lamp":2.4,"dwell":[5.0,9.0],"tag":"lamp"},
		{"x":2370.,"sun":1.1,"rain":1.6,"lamp":1.0,"dwell":[4.5,7.5],"tag":"library"},
		{"x":3140.,"sun":0.8,"rain":0.5,"lamp":0.7,"dwell":[3.0,5.5],"tag":"east"}
	],
	# 1 Umber (foreground rain silhouette, steady errand walk with warm-lamp slowdowns)
	[
		{"x":220.,"sun":1.0,"rain":1.0,"lamp":1.0,"dwell":[0.8,1.8],"tag":"west"},
		{"x":1760.,"sun":0.6,"rain":0.9,"lamp":1.8,"dwell":[1.5,3.0],"tag":"lamp"},
		{"x":3260.,"sun":1.0,"rain":1.0,"lamp":1.0,"dwell":[0.8,1.8],"tag":"east"}
	],
	# 2 Iris (distant umbrella listener, drawn to lamp pool & lyre music before act 9)
	[
		{"x":460.,"sun":1.0,"rain":1.2,"lamp":0.9,"dwell":[3.0,5.5],"tag":"bakery"},
		{"x":1310.,"sun":1.1,"rain":0.7,"lamp":1.0,"dwell":[3.5,6.0],"tag":"bridge"},
		{"x":1935.,"sun":0.7,"rain":1.0,"lamp":2.6,"dwell":[5.0,9.5],"tag":"lamp"},
		{"x":2580.,"sun":1.0,"rain":1.5,"lamp":1.0,"dwell":[4.0,7.0],"tag":"library"},
		{"x":3190.,"sun":0.7,"rain":0.6,"lamp":0.7,"dwell":[2.5,4.5],"tag":"east"}
	]
]

var rng=RandomNumberGenerator.new()
var residents=[]
var passers=[]
var music_x=-9999.
var music_timer=0.
var warmth_field=0.

func _init():
	reset([604.,1510.,2490.],[0.,0.,0.])

func reset(homes,moves):
	rng.seed=4729
	music_x=-9999.
	music_timer=0.
	warmth_field=0.
	residents.clear()
	for i in 3:
		var dx=moves[i] if i<moves.size() else 0.
		residents.append({
			"home":homes[i],
			"dx":dx,
			"goal_dx":dx,
			"poi":0,
			"state":"dwell",
			"dwell":[7.5,6.5,11.0][i],
			"face":RES_POIS[i][0].face,
			"watch":0.,
			"cue":"",
			"cue_age":0.,
			"forget_cd":0.,
			"forget_t":0.,
			"was_known":false,
			"warm_shown":false,
			"sheltered":false,
			"reversals":0,
			"last_dir":0
		})
	passers.clear()
	var init_x=[820.,2640.,1560.]
	var init_goal=[1680.,220.,2580.]
	var init_speed=[94.,118.,98.]
	for k in 3:
		passers.append({
			"wx":init_x[k],
			"goal_x":init_goal[k],
			"stop":1 if k!=1 else 0,
			"state":"walk",
			"dwell":0.,
			"speed_base":init_speed[k],
			"face":1 if init_goal[k]>=init_x[k] else -1,
			"watch":0.,
			"cue":"",
			"cue_age":0.,
			"listen_t":0.,
			"listen_cd":0.,
			"greet_t":0.,
			"drift":0.,
			"curiosity":[0.72,0.38,0.92][k]
		})

func hear_music(source_x,duration=3.6):
	music_x=source_x
	music_timer=maxf(music_timer,duration)

func greet_alder(lyra_x):
	if passers.is_empty():return
	var p=passers[0]
	p.state="greet"
	p.greet_t=4.2
	p.face=1 if lyra_x>=p.wx else -1
	p.cue="warm"
	p.cue_age=0.

func _pick_weighted(entries,current_idx,rain,lamp_lit):
	var weights=[]
	var total=0.
	for idx in entries.size():
		var e=entries[idx]
		var w=lerpf(e.sun,e.rain,clampf(rain,0.,1.))
		if lamp_lit:w*=e.lamp
		if idx==current_idx:w*=0.18
		weights.append(maxf(0.02,w))
		total+=weights[-1]
	var roll=rng.randf()*total
	for idx in weights.size():
		roll-=weights[idx]
		if roll<=0.:return idx
	return entries.size()-1

func _advance_cue(agent,dt):
	if agent.cue!="":
		agent.cue_age+=dt
		var life=2.6 if agent.cue=="note" else 2.2
		if agent.cue_age>=life:
			agent.cue=""
			agent.cue_age=0.

func _set_cue(agent,kind):
	if agent.cue==kind and agent.cue_age<1.1:return
	agent.cue=kind
	agent.cue_age=0.

func step(dt,g):
	dt=clampf(dt,0.,0.07)
	music_timer=maxf(0.,music_timer-dt)
	var lane=g.stage=="lane"
	var lamp_lit=g.act>=6
	var busy=g.collect.live() or g.song>=0 or !g.lines.is_empty() or g.options!=""
	# Warmth field: repaired bridge lamp, nearby kindness, or active lyre melody
	var target_warm=0.
	if lane and lamp_lit:
		target_warm=maxf(target_warm,(1.-smoothstep(180.,480.,absf(g.x-g.LIGHT)))*0.75)
	if g.song>=0 or music_timer>0.2:
		target_warm=maxf(target_warm,0.55)
	if !g.lines.is_empty() and g.stage=="lane":
		target_warm=maxf(target_warm,0.45)
	warmth_field=lerpf(warmth_field,target_warm,1.-exp(-dt*2.4))
	if !lane:return
	_step_residents(dt,g,lamp_lit,busy)
	_step_passers(dt,g,lamp_lit,busy)

func _step_residents(dt,g,lamp_lit,busy):
	for i in 3:
		var r=residents[i]
		r.home=g.HOMES[i]
		# Preserve external writes from tests or bookmark restoration
		if absf(g.mem.moves[i]-r.dx)>1.5:
			r.dx=g.mem.moves[i]
			r.goal_dx=r.dx
		_advance_cue(r,dt)
		r.forget_cd=maxf(0.,r.forget_cd-dt)
		var world_x=r.home+r.dx
		var gap=absf(g.x-world_x)
		var known=g.mem.knows(i)
		var met_before=!g.mem.events[i].is_empty()
		var rain=g.rain
		var pois=RES_POIS[i]
		r.sheltered=rain>0.45 and pois[r.poi].tag in ["shelter","porch","window"]

		# Director takeover for Stitch reunion or active dialogue
		if (g.act>=9 and i==1) or busy:
			r.watch=0.06*sin(g.t*2.1+i) if gap<420. else 0.
			if g.song>=0 and gap<760.:
				r.state="listen"
				r.face=1 if g.x>=world_x else -1
				_set_cue(r,"note")
			continue

		# 1. Melody resonance: stop and listen warmly when Lyra plays nearby
		if music_timer>0.05 and absf(world_x-music_x)<760.:
			r.state="listen"
			r.face=1 if music_x>=world_x else -1
			r.watch=-0.05+0.04*sin(g.t*3.2+i)
			_set_cue(r,"note")
			continue

		# 2. Curse-driven recognition vs. sudden forgetting
		if known:
			r.was_known=true
			if gap<390.:
				r.state="greet"
				r.face=1 if g.x>=world_x else -1
				r.watch=-0.04+0.03*sin(g.t*2.0+i)
				if !r.warm_shown:
					r.warm_shown=true
					_set_cue(r,"warm")
				continue
			else:
				r.warm_shown=false
		elif (r.was_known or met_before) and gap<330. and r.forget_cd<=0.:
			r.was_known=false
			r.warm_shown=false
			r.state="forget"
			r.forget_t=2.4
			r.forget_cd=18.0
			r.face=1 if g.x>=world_x else -1
			_set_cue(r,"fade")

		if r.state=="forget":
			r.forget_t-=dt
			# First second: puzzled glance toward Lyra; then gaze drifts away as curse wipes memory
			if r.forget_t>1.2:
				r.watch=0.11
			else:
				r.face=pois[r.poi].face
				r.watch=0.04
			if r.forget_t<=0.:
				r.state="dwell"
				r.dwell=rng.randf_range(4.5,8.0)
			continue

		# Weather shelter trigger: if rain starts and resident is out in the open, promptly pick shelter
		if rain>0.55 and pois[r.poi].tag in ["curb","rail","garden"] and r.state=="dwell":
			var shelter_idx=_pick_weighted(pois,r.poi,rain,lamp_lit)
			if shelter_idx!=r.poi:
				r.poi=shelter_idx
				r.goal_dx=pois[shelter_idx].dx
				r.state="walk"

		# Lamp lighting trigger: Stitch feels comforted by the newly lit bridge lamp
		if i==1 and lamp_lit and pois[r.poi].tag=="rail" and r.state=="dwell":
			r.poi=3
			r.goal_dx=pois[3].dx
			r.state="walk"

		# 3. Purposeful POI walk / long natural dwell
		if r.state=="walk":
			var diff=r.goal_dx-r.dx
			if absf(diff)<=1.8:
				r.dx=r.goal_dx
				r.state="dwell"
				var chosen=pois[r.poi]
				r.face=chosen.face
				r.dwell=rng.randf_range(chosen.min_d,chosen.max_d)
			else:
				var dir=1 if diff>0. else -1
				if r.last_dir!=0 and r.last_dir!=dir:r.reversals+=1
				r.last_dir=dir
				r.face=dir
				var spd=RES_SPEED[i]*(1.15 if rain>0.5 else 1.0)
				r.dx=move_toward(r.dx,r.goal_dx,dt*spd)
				r.watch=0.05 if rain>0.5 else 0.
		else:
			r.state="dwell"
			r.dwell-=dt
			# Subtle, meaningful idle head gaze (looking down at rain/book or up at hill)
			if i==1 and lamp_lit:
				r.watch=-0.04+0.03*sin(g.t*1.4)
			elif r.sheltered:
				r.watch=0.07+0.02*sin(g.t*1.2+i)
			else:
				r.watch=0.03*sin(g.t*1.1+i*2.1)
			if r.dwell<=0.:
				var next_idx=_pick_weighted(pois,r.poi,rain,lamp_lit)
				r.poi=next_idx
				r.goal_dx=pois[next_idx].dx
				if absf(r.goal_dx-r.dx)>4.:
					r.state="walk"
				else:
					var p_same=pois[r.poi]
					r.face=p_same.face
					r.dwell=rng.randf_range(p_same.min_d,p_same.max_d)
		g.mem.moves[i]=r.dx

func _step_passers(dt,g,lamp_lit,busy):
	var rain=g.rain
	for k in 3:
		var p=passers[k]
		_advance_cue(p,dt)
		p.listen_cd=maxf(0.,p.listen_cd-dt)
		var active_actor=(k==0 or rain>0.4)
		# Iris becomes the returning sister under director control at act >= 9
		if k==2 and g.act>=9:continue
		if !active_actor or g.collect.live():continue

		# Dialogue / song busy handling: hold cleanly while crowd_drift clears frame
		if busy:
			if g.song>=0 and absf(p.wx-g.x)<860. and k!=1:
				p.state="listen"
				p.face=1 if g.x>=p.wx else -1
				_set_cue(p,"note")
			continue

		# Greet pause for Alder
		if p.state=="greet":
			p.greet_t-=dt
			p.face=1 if g.x>=p.wx else -1
			p.watch=-0.05+0.03*sin(g.t*2.4)
			if p.greet_t<=0.:
				p.state="walk"
			continue

		# Melody curiosity: nearby passers slow down, pause, tilt ear, then move on
		if music_timer>0.1 and p.listen_cd<=0. and absf(p.wx-music_x)<720. and k!=1:
			p.state="listen"
			p.listen_t=rng.randf_range(2.6,4.0)*p.curiosity+1.0
			p.listen_cd=12.0
			p.face=1 if music_x>=p.wx else -1
			_set_cue(p,"note")

		if p.state=="listen":
			p.listen_t-=dt
			p.watch=-0.06+0.04*sin(g.t*3.0+k)
			if p.listen_t<=0.:
				# Memory fades as the note dissolves; resume errand
				_set_cue(p,"fade")
				p.state="walk"
				p.face=1 if p.goal_x>=p.wx else -1
			continue

		var stops=PASSER_STOPS[k]
		if p.state=="dwell":
			p.dwell-=dt
			p.watch=0.05 if rain>0.5 else 0.02*sin(g.t*1.5+k)
			if p.dwell<=0.:
				var next_stop=_pick_weighted(stops,p.stop,rain,lamp_lit)
				p.stop=next_stop
				p.goal_x=stops[next_stop].x
				p.state="walk"
		else:
			var diff=p.goal_x-p.wx
			if absf(diff)<=6.:
				p.wx=p.goal_x
				var st=stops[p.stop]
				# Rain makes outdoor stops shorter unless under shelter or by the warm lamp
				var sheltered_stop=st.tag in ["bakery","library","lamp"]
				var mult=1.0 if (rain<0.45 or sheltered_stop) else 0.35
				p.dwell=rng.randf_range(st.dwell[0],st.dwell[1])*mult
				p.state="dwell"
				if st.tag=="lamp":
					p.face=1 if g.LIGHT>=p.wx else -1
			else:
				var dir=1 if diff>0. else -1
				p.face=dir
				var spd=p.speed_base
				# Rain briskness; slow softly when passing the warm bridge lamp
				if rain>0.45:spd*=1.16
				if lamp_lit and absf(p.wx-g.LIGHT)<260.:spd*=0.78
				if music_timer>0.1 and k==1 and absf(p.wx-music_x)<520.:spd*=0.68
				p.wx=move_toward(p.wx,p.goal_x,dt*spd)
				p.watch=0.07 if rain>0.5 else 0.

func resident_face(i):
	return residents[i].face

func resident_watch(i):
	return residents[i].watch

func passer_world_x(k):
	return passers[k].wx

func passer_face(k):
	return passers[k].face

func passer_watch(k):
	return passers[k].watch

func draw_cues(c,g):
	if g.stage!="lane" or g.journal or g.collect.blocked():return
	# Subtle watercolor visual echoes above NPCs (no immersion-breaking text bubbles)
	for i in 3:
		_paint_cue(c,g,g.actors[i+1],residents[i])
	for k in [0,2]:
		_paint_cue(c,g,g.actors[4+k],passers[k])

func _paint_cue(c,g,actor,agent):
	if !actor.visible or agent.cue=="":return
	var life=2.6 if agent.cue=="note" else 2.2
	var u=clampf(agent.cue_age/life,0.,1.)
	var alpha=sin(u*PI)
	if alpha<=0.02:return
	var head=g.to_global(actor.position+Vector2(actor.facing*18.*actor.size,-295.*actor.size))
	match agent.cue:
		"note":
			var p=head+Vector2(sin(u*5.2)*14.,-28.*u-12.)
			g.light(c,p,28.,Color(1.,.78,.28,.34*alpha))
			c.draw_circle(p,4.6,Color(1.,.91,.55,.88*alpha))
			c.draw_line(p+Vector2(4.2,0.),p+Vector2(4.2,-20.),Color(1.,.91,.55,.88*alpha),1.8,true)
			c.draw_line(p+Vector2(4.2,-20.),p+Vector2(13.,-15.),Color(1.,.91,.55,.88*alpha),1.8,true)
		"warm":
			var p=head+Vector2(0.,-14.*u)
			g.light(c,p,46.+18.*u,Color(1.,.82,.42,.26*alpha))
			for j in 3:
				var a=TAU*j/3.+u*1.8
				c.draw_circle(p+Vector2(cos(a)*20.*u,-10.*u+sin(a)*8.),2.1,Color(1.,.94,.70,.72*alpha))
		"fade":
			for j in 3:
				var spread=Vector2((j-1)*16.*(0.6+u), -12.-26.*u-j*5.)
				c.draw_circle(head+spread,2.4*(1.-u*0.4),Color(.72,.85,.96,.58*alpha))
