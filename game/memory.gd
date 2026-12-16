extends RefCounted
# An encounter leaves two traces. Only the first is lost to distance.
var faces=[0.,0.,0.]
var events=[[],[],[]]
var comfort=[0.,0.,0.]
var moves=[0.,0.,0.]
var era=0.0
func meet(i,what,warmth):
	faces[i]=1.
	if !events[i].has(what): events[i].append(what)
	comfort[i]=minf(1.,comfort[i]+warmth)
func knows(i):
	return faces[i]>.23
func tick(dt,x,homes,wet,cold,away):
	era+=dt
	for i in 3:
		var gap=absf(x-homes[i])
		var solitude=1. if away else smoothstep(380.,900.,gap)
		faces[i]=maxf(0,faces[i]-dt*solitude*(.043+.031*wet+.21*cold)/(1.+comfort[i]*.6))
		var route=sin(era*(.45+i*.08)+i)*[109,151,86][i]
		if gap<450 and !away: route=0.
		moves[i]=move_toward(moves[i],route,dt*(48+i*3))

