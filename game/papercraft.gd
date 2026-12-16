extends RefCounted
# Each crease is connected to the meadow in its own local coordinates.
# Projection of a hinged rectangle, including foreshortening at the far edge.
const HOUSES=[
	[0,Vector2(927,625),464.,1.58],
	[1,Vector2(1268,684),341.,2.01],
	[2,Vector2(611,703),264.,2.46],
	[3,Vector2(1087,770),217.,2.88],
]
static func fold(g):
	var phase=smoothstep(1.,2.44,g.age)
	if phase==0.: return
	var drift=clampf((g.mouse.x-960)/960.,-1,1)*14.
	var depth=1.-phase
	var offset=Vector2(0.,108.*depth)
	var field=Rect2(Vector2(194,377)+offset,Vector2(1532,531))
	g.draw_texture_rect(g.halo,Rect2(Vector2(88,565)+offset,Vector2(1744,390)),false,Color(.24,.073,.025,.66*phase))
	g.draw_texture_rect(g.images.meadow,field,false,Color(1.,1.,1.,phase))
	for h in HOUSES:
		var u=clampf((g.age-h[3])/1.82,0.,1.)
		if u<=0.: continue
		var b=h[1]+offset+Vector2(0.,h[2]*.023)
		var p=smoothstep(0.,.89,u)+.052*sin(PI*smoothstep(.63,1.,u))
		var a=PI*.5*p
		var z=h[2]
		var w=z*.5
		var tint=lerpf(.57,1.,minf(p*1.4,1.))
		var opacity=phase*smoothstep(0.,.23,u)
		var apex=b+Vector2(drift*(.5+float(h[0])*.22),-z*(.20*cos(a)+sin(a)))
		var foot=Vector2(w,0)
		var edge=foot*(1.-.21*cos(a))
		var left=b-foot
		var right=b+foot
		var base=Vector2(h[0]%2,floorf(h[0]*.5))*.5
		var uv=PackedVector2Array([base,base+Vector2(.5,0),base+Vector2(.5,.5),base+Vector2(0,.5)])
		var shape=PackedVector2Array([apex-edge,apex+edge,right,left])
		var light=PackedColorArray([Color(tint,tint,.95*tint,opacity)])
		g.draw_texture_rect(g.halo,Rect2(b-Vector2(w*1.24,z*.105),Vector2(w*2.48,z*.15)),false,Color(.17,.042,.02,.47*opacity))
		g.draw_texture_rect(g.halo,Rect2(b-Vector2(w*.84,z*.052),Vector2(w*1.73,z*.053)),false,Color(.19,.045,.012,.49*opacity))
		var shadow=Vector2(z*.31*sin(a),-z*.16)
		g.draw_polygon(PackedVector2Array([left+shadow,right+shadow,right,left]),PackedColorArray([Color(.21,.08,.16,opacity*.155)]),uv,g.images.landmarks)
		g.draw_polygon(shape,light,uv,g.images.landmarks)
		g.light(g,b-Vector2(z*.08,z*.14),z*.51,Color(1.,.81,.3,.39*sin(u*PI)))
	for i in 88:
		var v=g.drops[i]
		var k=fposmod(g.t*.16+v.z*6.,1.)
		var sparkle=pow(sin(k*PI),3.)*phase
		var loc=Vector2(346.+v.x*.63+32.*sin(i+g.t),774.-k*578.+cos(i)*51.)
		g.light(g,loc,10.+v.z*7.,Color(1.,.72,.23,.55*sparkle))
		g.draw_circle(loc,v.z*2.9,Color(1.,1.,.86,sparkle),true,-1,true)

