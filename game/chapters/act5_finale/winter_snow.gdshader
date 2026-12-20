shader_type canvas_item;
render_mode unshaded;
uniform float clock;
uniform int room;
uniform float breath;
vec2 seed(vec2 p){
	vec3 h = fract(p.xyx * vec3(.1031,.1030,.0973));
	h += dot(h,h.yzx+33.33);
	return fract((h.xx+h.yz)*h.zy);
}
float drift(vec2 p,float density,float speed,float radius){
	vec2 grid = p*vec2(1.77778,1.)*density;
	grid.y -= clock*speed;
	grid.x += clock*speed*.26+.38*sin(clock*.63+3.*p.y);
	vec2 id = floor(grid);
	vec2 s = seed(id);
	vec2 centre = .17+.66*s;
	centre.x += .074*sin(clock*1.8+27.*s.y);
	vec2 d = fract(grid)-centre;
	float r = radius*(.48+.62*s.x);
	return (1.-smoothstep(.12*r,r,length(d)))*(.52+.44*sin(33.*s.x+clock));
}
void fragment(){
	vec2 p = UV;
	vec3 paint = texture(TEXTURE,p).rgb;
	// Blue glass admits flakes. The warm mullions, lantern and rug stay dry.
	float mask = room==0 ? 1. : smoothstep(.05,.24,paint.b-paint.r);
	if(room==1)mask *= step(.35,p.x)*step(p.x,.65)*step(p.y,.56);
	if(room==2)mask *= step(p.x,.445)*step(p.y,.585);
	float snow = drift(p,42.,1.22,.093)+drift(p,23.,1.74,.106)+.62*drift(p,10.,1.48,.112);
	paint = mix(paint,vec3(.89,.95,1.),mask*min(.91,snow));
	if(room==0){
		float exhale = 1.-smoothstep(.42,.49,breath);
		float shimmer = pow(max(0.,cos(110.*p.x+clock*3.)),14.);
		paint += vec3(.51,.73,1.)*shimmer*exhale*.21*exp(-abs(p.y-.551-.015*sin(p.x*38.))*260.);
	} else if(room==2){
		vec2 fire = (p-vec2(.812,.46))*vec2(5.,3.);
		float flame = exp(-dot(fire,fire));
		paint += vec3(1.,.47,.11)*flame*(.11+.047*sin(clock*8.7)+.033*cos(clock*12.3));
	}
	COLOR = vec4(paint,1.);
}
