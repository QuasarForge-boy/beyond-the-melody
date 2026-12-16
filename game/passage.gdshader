shader_type canvas_item;
uniform float progress;
uniform vec2 focus;
float grain(vec2 p) {
	p=fract(p*.1031);
	p+=dot(p,p.yx+33.33);
	return fract((p.x+p.y)*p.x);
}
float paper(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(grain(i),grain(i+vec2(1,0)),f.x),mix(grain(i+vec2(0,1)),grain(i+1.),f.x),f.y);
}
void fragment(){
	float u=smoothstep(0.,1.,progress);
	vec2 mid=mix(focus,vec2(.5),u);
	vec2 uv=(UV-mid)/(1.+3.7*u*u)+mix(focus,mid,.08);
	vec4 original=texture(TEXTURE,clamp(uv,vec2(.0005),vec2(.9995)));
	vec2 space=(UV-mid)*vec2(1.77778,1.);
	float pigment=paper(space*10.)*.096+paper(space*45.)*.035+paper(space*420.)*.014;
	float spread=length(space)+pigment-1.87*u+.32;
	float alpha=smoothstep(-.23,.30,spread);
	float gold=exp(-abs(spread)*9.)*.54+exp(-abs(spread+.08)*46.)*.27;
	COLOR=vec4(mix(original.rgb,vec3(1.,.87,.58),gold),max(alpha,gold*.8));
}

