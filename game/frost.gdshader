shader_type canvas_item;
uniform sampler2D view : hint_screen_texture,filter_linear;
uniform float chill=0.0;
float hash2(vec2 p){
	p=fract(p*vec2(.1031,.11369));
	p+=dot(p,p.yx+19.19);
	return fract((p.x+p.y)*p.y);
}
float frost(vec2 p){
	vec2 cell=floor(p);
	vec2 f=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash2(cell),hash2(cell+vec2(1.,0.)),f.x),
	           mix(hash2(cell+vec2(0.,1.)),hash2(cell+1.),f.x),f.y);
}
void fragment(){
	vec2 p=SCREEN_UV-.5;
	vec2 q=SCREEN_UV*vec2(8.7,5.1);
	float cloud=.64*frost(q)+.25*frost(q*2.25+7.)+.11*frost(q*5.1);
	float rim=length(p)+.12*(cloud-.50);
	float v=smoothstep(.60-.23*chill,.87-.21*chill,rim);
	vec3 base=texture(view,SCREEN_UV).rgb;
	vec3 silver=vec3(dot(base,vec3(.28,.61,.11)))*vec3(.73,.93,1.08);
	float retain=.90*smoothstep(.035,.17,base.r-base.b);
	vec3 ice=mix(vec3(.59,.74,.87),vec3(.92,.98,1.),cloud);
	COLOR=vec4(mix(mix(base,silver,.79*chill*(1.-retain)),ice,chill*v*.83),1.);
}
