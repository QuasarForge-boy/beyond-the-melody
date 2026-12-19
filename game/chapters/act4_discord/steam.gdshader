shader_type canvas_item;
uniform float clock;
float hash(vec2 p){
	vec3 a=fract(p.xyx*vec3(.1031,.11369,.13787));
	a+=dot(a,a.yzx+19.19);
	return fract((a.x+a.y)*a.z);
}
float vapour(vec2 p){
	vec2 q=floor(p), f=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash(q),hash(q+vec2(1,0)),f.x),mix(hash(q+vec2(0,1)),hash(q+1.),f.x),f.y);
}
void fragment(){
	vec2 p=UV*vec2(11.,6.)+clock*vec2(.54,.87);
	float eddy=vapour(p*.73+clock*.25);
	float fog=.63*vapour(p+eddy*2.)+.27*vapour(p*2.4+eddy*3.)+.1*vapour(p*6.);
	float bank=exp(-9.*abs(UV.y-.684+.18*(eddy-.56)));
	float plume=exp(-7.*distance(UV,vec2(.952,.57)));
	COLOR=vec4(1.,.966,.94,clamp((bank+plume)*smoothstep(.27,.76,fog)*.84,0.,.92));
}
