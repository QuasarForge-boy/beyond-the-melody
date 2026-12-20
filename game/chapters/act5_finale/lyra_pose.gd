extends "res://chapters/act4_discord/guest_rig.gd"
## Register neck, reaching foreleg and tail separately on the two new drawings.
func dress(texture,seated):
	if seated:
		bind_art("sweater",texture,571.,[Vector2(.676,.39),Vector2(.59,.68),Vector2(.34,.79)])
	else:
		bind_art("petition",texture,429.,[Vector2(.625,.56),Vector2(.685,.71),Vector2(.34,.625)])

func skin(x,y):
	var neck
	var reach
	var tail
	if role=="sweater":
		neck = 1.-smoothstep(.34,.48,y)
		reach = smoothstep(.32,.52,x)*smoothstep(.39,.5,y)*(1.-smoothstep(.59,.79,y))
		tail = (1.-smoothstep(.22,.405,x))*smoothstep(.57,.72,y)
	else:
		neck = smoothstep(.33,.54,x)*(1.-smoothstep(.46,.61,y))*(1.-smoothstep(.79,.835,x))
		reach = smoothstep(.644,.8,x)*smoothstep(.38,.59,y+x-.8)
		tail = (1.-smoothstep(.224,.36,x))
	var total = maxf(1.,neck+reach+tail)
	return [maxf(0.,1.-neck-reach-tail),neck/total,reach/total,tail/total]

func act(t,beat):
	var rise = sin(1.33*t+.17*sin(2.1*t))
	if role=="sweater":
		bones[1].rotation = .014*rise+.039*beat
		bones[2].scale.y = 1.-.018*rise
		bones[3].rotation = .023*sin(t*.81)
	else:
		bones[1].rotation = .031*sin(t*2.7)-.069*beat
		bones[2].rotation = -.086*beat+.013*sin(t*4.9)
		bones[3].rotation = .012*rise
