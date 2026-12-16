extends RefCounted
## Maintain independent clocks for the camera, captions and reader.
## No scene advances because a reading timer elapsed.
var stage=""
var zoom=1.
var pan=Vector2.ZERO
var caption=""
var ends=PackedFloat32Array()
var last=""
const PAUSES={
	"bunChoice":{4:.84,6:1.2,10:1.2},
	"second":{8:.72,9:1.24,10:.99},
	"third":{1:.74,5:.91,9:.62,11:.68},
	"fix":{4:1.36,7:.97,8:1.1},
	"thaw":{0:1.2,2:1.58,3:2.34,5:1.42},
	"start_song":{4:1.13,6:1.22,8:1.54},
	"more":{0:2.25,2:1.08},
	"finalChoice":{0:1.88,2:1.38},
	"last_song":{0:1.96,1:1.14},
	"visit":{0:1.41,2:1.25},
	"home":{0:.84,2:1.43,6:1.21,9:1.34,10:1.86}
}
func prepare(g):
	if g.lines.is_empty(): return
	var words=g.lines[g.index].split("|")[-1]
	var key=g.after+str(g.index)+words
	if caption==key:return
	caption=key
	var at=.16+float(PAUSES.get(g.after,{}).get(g.index,0.))
	ends.clear()
	for glyph in words:
		at+=.034 if glyph!=" " else .021
		if glyph.unicode_at(0)>10000:at+=.044
		ends.append(at)
		if glyph in [",","，","—"]: at+=.123
		elif glyph in [".","!","?","。","…","！","？"]: at+=.28
func length(g):
	prepare(g)
	return 0. if ends.is_empty() else ends[-1]+.28
func printed(g):
	prepare(g)
	return ends.bsearch(g.reading,false)
func compose(g,dt):
	if g.gallery:return
	var here=g.stage if !g.journal else "journal"
	if stage!=here:
		stage=here
		zoom=1.
		pan=Vector2.ZERO
		last=""
	var count=g.lines.size()
	var close=count>0 or g.options!=""
	var z=1.
	var center=Vector2(960.,540.)
	var target=center
	var weight=1.03
	if here in g.TRAVEL:
		var x=g.lyra.position.x
		if close:
			var friend=-1
			var who=-1
			if count>0:
				var bits=g.lines[g.index].split("|")
				if bits.size()==2: who=g.d.people.find(bits[0])
			if g.act in [0,4,10]:friend=0
			elif g.act in [1,7]: friend=1
			elif g.act==2: friend=2
			if who>=0:friend=who
			if friend>=0 and here=="lane" and absf(g.actors[friend+1].position.x-x)<560.:
				var mix=.67 if who>=0 else .32
				target.x=lerpf(x,g.actors[friend+1].position.x,mix)
				z=1.71 if who>=0 else 1.84
			elif here=="pass":
				z=1.14+.86*g.cold
				target.x=x-62.*g.cold
			elif g.act in [3,5,6]:
				target.x=lerpf(x,g.LIGHT-g.cam,.5)
				z=1.55
			else:
				target.x=x
				z=1.42
			z+=.022*sin(g.t*.45)
			if g.handoff: z=1.18
			if g.act==9 and g.index>0:
				target.x=1570.-g.cam
				z=1.47
		elif g.song>=0:
			z=1.43
			target.x=x+(-118. if g.music_center()<900 else 118.)
		elif here=="pass":
			z=1.+.18*g.cold
			target.x=x*.8+188.
		if z>1.001:target.y=540.+(z-1.)*333./z
		if g.handoff: target.y=540.
		if !close and g.song<0:weight=1.66
	elif here=="coda":
		z=1.08
		target=Vector2(940.,514.)
		weight=.19
	elif here=="end":
		var v=smoothstep(1.,13.8,g.age)
		z=1.+.39*v
		target=Vector2(960.+209.*v,540.+109.*v)
		weight=2.6
	var dest=Vector2(clampf(960.-target.x*z,1920.*(1.-z),0.),clampf(540.-target.y*z,1080.*(1.-z),0.))
	var ease=1.-exp(-weight*dt)
	zoom=lerpf(zoom,z,ease)
	pan=pan.lerp(dest,ease)
	g.position=pan
	g.scale=Vector2.ONE*zoom
func sound_cues(g):
	if g.lines.is_empty() or g.cut>0.: last="";return
	var token=g.lines[g.index]
	if last==token:return
	last=token
	if g.after=="thaw" and g.index==3:
		g.score.sound("key0",-15.,.982)
	if g.after=="visit" and g.index==0:
		g.score.sound("key4",-17.,1.50)
	if g.after=="third" and g.index==4:
		g.score.sound("paper",-21.,.85)
	if g.after=="bunChoice" and g.index==8:
		g.score.sound("paper",-22.,1.16)
	if g.after=="second" and g.index==8:
		g.score.sound("quill",-17.,1.18)
	if g.after=="second" and g.index==9:
		g.score.sound("ink",-19.)

