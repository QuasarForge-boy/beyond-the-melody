uniform float blink : hint_range(0.0,1.0)=0.;
uniform vec4 near_eye;
uniform vec4 far_eye;
uniform vec3 lid_color : source_color=vec3(.55,.84,.75);
uniform float look=0.;
vec3 lower_lid(vec2 p,vec4 bounds,vec3 base) {
	vec2 q=(p-bounds.xy)/max(vec2(1.),bounds.zw);
	float rim=length(q);
	if(rim>1.24) return base;
	float v=-1.15+blink*1.55+.24*(1.-q.x*q.x);
	float m=1.-smoothstep(1.,1.16,rim);
	float line=smoothstep(v-.06,v+.025,q.y);
	vec3 skin=lid_color*(1.-.16*q.y-.12*q.x*q.x);
	float transition=smoothstep(.72,.98,blink);
	vec3 lid=mix(skin,base,line*(1.-transition));
	float lash=(1.-smoothstep(.026,.095,abs(q.y-v)))*(1.-smoothstep(.94,1.19,abs(q.x)));
	lid=mix(lid,vec3(.12,.105,.14),lash);
	return mix(base,lid,m*smoothstep(.01,.24,blink));
}
vec3 paint_eyes(vec2 uv,vec3 base){
	if(near_eye.z<1.)return base;
	vec2 p=uv*500.;
	base=lower_lid(p,near_eye,base);
	base=lower_lid(p,far_eye,base);
	vec2 s=p-near_eye.xy+near_eye.zw*vec2(.14,.21)-vec2(look,0.);
	float glint=1.-smoothstep(.0,2.9,length(s));
	return mix(base,vec3(1.,.97,.8),glint*(1.-blink)*.65);
}

