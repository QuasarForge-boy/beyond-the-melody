shader_type canvas_item;
uniform float clock;
uniform float chill;
uniform float thaw;
float rand(vec2 p){
	vec3 a=fract(p.xyx*vec3(.1031,.11369,.13787));
	a+=dot(a,a.yzx+19.19);
	return fract((a.x+a.y)*a.z);
}
float cloud(vec2 p){
	vec2 a=floor(p);
	vec2 b=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(rand(a),rand(a+vec2(1,0)),b.x),mix(rand(a+vec2(0,1)),rand(a+1.),b.x),b.y);
}
// Hairline crystal seams at the two nearest cell boundaries.
float crystals(vec2 p){
	vec2 a=floor(p), b=fract(p);
	float d=3.,e=3.;
	for(int x=-1;x<=1;x++){
		for(int y=-1;y<=1;y++){
			vec2 o=vec2(float(x),float(y));
			vec2 v=o+vec2(rand(a+o),rand(a+o+5.))*.85-b;
			float f=dot(v,v);
			e=min(e,max(f,d));
			d=min(d,f);
		}
	}
	return 1.-smoothstep(.0,.069,e-d);
}
void fragment(){
	vec2 p=UV*vec2(1.778,1.);
	vec2 q=p-vec2(.645,.141);
	float radius=length(q);
	float rays=.55+.24*sin(23.*atan(q.y,q.x)+clock*.11)+.16*sin(41.*atan(q.y,q.x)-clock*.16);
	float sun=exp(-4.5*radius)*(.52+.63*rays)+.67*exp(-20.*radius);
	float border=min(min(UV.x,1.-UV.x)*1.42,min(UV.y,1.-UV.y));
	float grain=cloud(p*17.)*.62+cloud(p*53.)*.27+cloud(p*134.)*.11;
	float ice=1.-smoothstep(-.06,.09,border-.25*chill+.26*(grain-.32));
	float frost=ice*(.28+.47*grain+.55*crystals(p*26.+grain)+.34*crystals(p*71.))*chill;
	vec3 gold=vec3(1.,.86,.41)+vec3(.0,.15,.54)*smoothstep(.57,1.2,sun);
	vec3 tint=mix(gold,vec3(.68,.89,1.)+grain*.24,clamp(frost*2.,0.,1.));
	COLOR=vec4(tint,clamp(sun+thaw*.23+frost,0.,.96));
}
