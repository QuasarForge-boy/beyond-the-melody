extends Node2D
## Watercolour cast. A common skeleton layout binds twelve separately registered paintings.
const Rig=preload("res://painted_rig.gd")
const Ground=preload("res://ground.gd")
const POSES=["calm_smile","wistful_ear_droop","rain_tears_hooded","lyre_eyes_closed","boundary_cold_shiver","serene_acceptance"]
const CAST=["","honeycomb","stitch","folio","alder","umber","iris"]
const REG={
	"calm_smile":[[325,200],[282,117],[202,249],[161,243,314,395],358,[212,281,344],[205,282,361],[348,128,37,28],[427,126,12,25],"94d4bc"],
	"wistful_ear_droop":[[324,199],[295,94],[200,247],[162,247,323,397],361,[215,281,353],[210,288,366],[348,131,38,25],[430,121,13,20],"9bd8c2"],
	"rain_tears_hooded":[[332,209],[282,91],[222,256],[167,242,306,384],363,[215,278,340],[207,273,352],[359,144,33,12],[431,144,11,11],"93c9b8"],
	"boundary_cold_shiver":[[327,206],[288,81],[223,255],[166,241,305,381],361,[215,278,337],[207,273,350],[353,143,34,12],[428,143,12,11],"8ebcb8"],
	"lyre_eyes_closed":[[278,193],[206,88],[177,362],[146,202,304,389],480,[180,265,347],[180,265,347],[0,0,0,0],[0,0,0,0],"92ceb5"],
	"serene_acceptance":[[331,191],[319,98],[209,239],[150,241,311,388],355,[209,272,349],[197,280,354],[381,132,31,21],[446,124,9,19],"92d5bf"],
	"honeycomb":[[347,209],[309,132],[186,242],[132,215,287,384],409,[172,246,339],[180,255,347],[370,144,33,24],[435,143,11,20],"ffcf9a"],
	"stitch":[[349,199],[287,102],[175,233],[92,192,294,378],410,[141,230,329],[142,245,349],[371,132,29,18],[433,127,8,15],"aca4bd"],
	"folio":[[352,203],[285,120],[220,256],[157,237,311,382],397,[207,275,341],[202,276,351],[375,144,33,22],[439,139,10,18],"f0b3ac"],
	"alder":[[325,191],[289,112],[203,267],[158,236,309,387],417,[194,265,343],[198,274,353],[369,125,28,18],[431,119,9,15],"eed6b5"],
	"umber":[[329,229],[319,146],[174,262],[131,211,292,374],420,[170,241,334],[181,254,346],[354,181,23,16],[402,190,7,10],"be825d"],
	"iris":[[355,254],[337,155],[180,275],[174,231,278,347],417,[204,253,303],[201,262,312],[375,207,23,14],[417,219,8,10],"ab87a2"]}
var role=0
var phase=0.
var stride=0.
var speed=0.
var facing=1
var size=1.
var wet=false
var playing=false
var singing=0.
var calm=0.
var watching=0.
var curious=0.
var forgetting=0.
var personal=0.
var crowd=false
var forced=""
var pose=""
var instrument_note=0
var lighting=Ground.material()
var rigs={}
var current
var contacts=[]
var clock=0.
var tail_angle=0.
var tail_vel=0.
var curl=0.
var curl_vel=0.
var nod=0.
var last_heading=1
var flick_time=0.
var blink_time=1.3
var blind=0.
var attention=0.
var hooves=[false,false,false,false]
var splashes=[]
var ink_hue
var last_reaction=-10.
var seen=false
var t_start=0.
func build(id,extra=false):
	role=id
	crowd=extra
	personal=randf_range(.1,9.)
	blink_time=1.3+fmod(personal,2.4)
	for key in POSES if id==0 else [CAST[id]]:
		var a=REG[key]
		var data={"head":a[0],"ear":a[1],"tail":a[2],"feet":a[3],"split":a[4],"seam":a[5],"ends":a[6],"height":328. if id>=5 else (270. if key==POSES[3] else 298.),"umbrella":id>=5}
		var puppet=Rig.new()
		puppet.setup(self,data,key)
		puppet.activate(false)
		rigs[key]=puppet
	set_pose(POSES[0] if !id else CAST[id])
func set_pose(key):
	if key==pose:return
	if current: current.activate(false)
	current=rigs[key]
	current.activate(true)
	pose=key
	t_start=clock
	var a=REG[key]
	for n in 2:
		var r=a[7+n]
		lighting.set_shader_parameter("near_eye" if !n else "far_eye",Vector4(r[0],r[1],r[2],r[3]))
	lighting.set_shader_parameter("lid_color",Color(a[9]))
	contacts=current.foot.duplicate()
func acting(g):
	if forced:return forced
	if playing:return POSES[3]
	if g.cold>.21:return POSES[4]
	if g.act>=9:return POSES[5]
	if wet:return POSES[2]
	if attention>.36 or g.act>=1 or (g.after=="bunChoice" and g.index>=4):return POSES[1]
	return POSES[0]
func _process(dt):
	if !visible:return
	var g=get_parent()
	dt=clampf(dt,0.,.07)
	clock+=dt
	var t=clock+personal
	var stride_amp=48.16 if !role else 28.0
	var cycle_len=(stride_amp/0.56)*size
	var moving=absf(speed)>=3.5
	var settle=1.-exp(-dt*18.)
	if moving:
		stride=lerpf(stride,1.,1.-exp(-dt*15.))
		phase=fposmod(phase+absf(speed)*dt/cycle_len,1.)
	else:
		stride=lerpf(stride,0.,settle)
		if stride<.001:stride=0.
	scale=Vector2(facing*size,size)
	if !role:
		var glance=0.
		for i in range(4,g.actors.size()):
			var other=g.actors[i]
			if !other.visible:continue
			var gap=(other.position.x-position.x)*facing
			if gap>-67. and gap<231. and absf(other.speed)>25.:
				glance=maxf(glance,1.-smoothstep(30.,231.,absf(gap)))
		if glance>.5 and clock-last_reaction>5.: last_reaction=clock
		attention=lerpf(attention,1. if clock-last_reaction<1.9 else 0.,1.-exp(-dt*4.5))
		set_pose(acting(g))
	var b=current.bone
	var r=current.rest
	var breath=sin(t*2.28+.2*sin(t))*.78+sin(t*4.56)*.17
	var shiver=(sin(t*51.)+.48*sin(t*75.))*g.cold*maxf(.25,sin(t*5.1))
	var beat=phase*TAU
	var step=cos(beat*2.)*stride
	var heave=1.75*breath+step*2.4
	b.chest.position=r.chest+Vector2(shiver*.76,heave)
	b.chest.scale=Vector2(1.-.0035*breath,1.-.011*breath)
	var gaze=watching*.51+attention*.085+.027*sin(t*1.54)+.018*cos(beat)*stride
	nod=lerpf(nod,gaze+shiver*.016+(.073 if playing else .0)-singing*.076,1.-exp(-dt*7.))
	b.neck.rotation=nod
	b.neck.position=r.neck+Vector2(-1.6*attention+.6*breath,breath+1.3*step)
	b.neck.scale.x=1.-.047*attention
	var twitch=maxf(0.,sin(t*2.24))**24*maxf(.0,cos(.87*t))
	b.ear.rotation=-.09*twitch-.06*sin(t*1.8)-.13*attention+.11*curious-.14*forgetting
	b.fringe.rotation=sin(t*2.15)*.021+.031*stride*cos(beat-.35)
	# Two damped angular springs absorb acceleration and the secondary sway of a turn.
	if last_heading!=facing:tail_vel+=.38*stride
	last_heading=facing
	var target=.025*sin(t*2.45)+.072*stride+.024*stride*sin(beat+.54)
	tail_vel+=((target-tail_angle)*84.-tail_vel*10.)*dt
	tail_angle+=tail_vel*dt
	curl_vel+=((tail_angle*.74+.05*sin(2.9*t)-curl)*54.-curl_vel*8.)*dt
	curl+=curl_vel*dt
	b.tail.rotation=tail_angle
	b.tip.rotation=curl
	b.arm.rotation=sin(t*2.3)*.009-.04*singing
	b.arm.position=r.arm+Vector2(2.4+instrument_note*.72,-1.4)*singing
	b.bow.rotation=.014*breath+.021*singing
	singing=move_toward(singing,0.,dt*3.6)
	blink_time-=dt
	if blink_time<-.16:blink_time=2.85+1.9*(.5+.5*sin(3.07*t))
	blind=smoothstep(.0,.054,-blink_time)*(1.-smoothstep(.084,.16,-blink_time))
	lighting.set_shader_parameter("blink",blind)
	lighting.set_shader_parameter("look",1.8*sin(t*.95)+2.2*forgetting)
	Ground.update(self,lighting,g,current.pt(392.,295.))
	if !playing:
		for i in 4:
			var k=Rig.LIMBS[i]
			if !moving:
				var ease=settle if stride>0. else 1.
				b[k].position=b[k].position.lerp(r[k],ease)
				b[k+"Toe"].position=b[k+"Toe"].position.lerp(r[k+"Toe"],ease)
				b[k+"Toe"].rotation=lerpf(b[k+"Toe"].rotation,0.,ease)
				contacts[i]=contacts[i].lerp(current.foot[i],ease)
				hooves[i]=false
				continue
			var f=fposmod(phase+[0.,.5,.72,.22][i],1.)
			var fly=smoothstep(.0,1.,(f-.56)/.44)
			var run=(.5-f/.56) if f<.56 else (fly-.5)
			var lift=sin(fly*PI)
			# Only lift eases in. Scaling stance by stride would slide slow feet.
			var shift=Vector2(run*stride_amp*signf(speed)*facing,-lift*(12.5 if !role else 8.)*stride)
			b[k].position=r[k]+Vector2(shift.x*.45,shift.y*.59)
			b[k+"Toe"].position=r[k+"Toe"]+Vector2(shift.x*.55,shift.y*.41)
			b[k+"Toe"].rotation=-.112*stride*lift
			contacts[i]=current.foot[i]+shift
			if hooves[i] and f<.56 and stride>.35 and !role:
				var point=position+Vector2(facing*contacts[i].x,contacts[i].y)*size
				if wet:splashes.append([point+Vector2(g.cam,0),clock])
				if i in [0,2]:g.score.sound("step",-21.+g.rain*3.,randf_range(.9,1.12))
			hooves[i]=f>=.56
	if !role:
		while !splashes.is_empty() and clock-splashes[0][1]>.59:splashes.pop_front()

func water(c,g):
	for drop in splashes:
		var age=(clock-drop[1])/.59
		var p=drop[0]-Vector2(g.cam,0)
		c.draw_set_transform(p,0,Vector2(1,.24))
		c.draw_arc(Vector2.ZERO,8.+age*48.,0,TAU,36,Color(.72,.89,1.,.81*(1.-age)),3.,true)
		c.draw_set_transform(Vector2.ZERO)
		for j in 5:
			var u=age*1.9
			if u>1.:continue
			c.draw_circle(p+Vector2(cos(j*7.9)*33.*u,-sin(u*PI)*(7.+j*2)),1.5,Color(.83,.91,1.,1.-u))
func atmosphere(c):
	if role or !visible or !current:return
	c.draw_set_transform_matrix(global_transform)
	var g=get_parent()
	if g.cold>.13:
		for i in 17:
			var u=fposmod(clock*.48+.31-.015*i,1.)
			var p=current.pt(405,185)+Vector2(81.*u,-28.*u+sin(u*5+i)*u*21.)
			var a=sin(PI*u)*g.cold*.073
			g.light(c,p,6.+u*30.,Color(.9,.98,1.,a))
	if playing:
		var p=current.pt(390.,291.)
		g.light(c,p,40.+singing*22.,Color(1.,.75,.25,.08+.22*singing))
		if singing>.01:
			var n=instrument_note
			var start=current.pt(397.+11*n,245.)
			var end=current.pt(371.+10*n,331.)
			var points=PackedVector2Array()
			for i in 18:
				var u=i/17.
				points.append(start.lerp(end,u)+Vector2(sin(u*PI)*singing*sin(clock*110)*1.1,0))
			c.draw_polyline(points,Color(1.,.93,.62,singing),.9,true)
	c.draw_set_transform(Vector2.ZERO)

