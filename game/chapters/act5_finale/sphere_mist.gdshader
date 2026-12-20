shader_type canvas_item;
render_mode unshaded;
uniform float clock;
uniform float light;
uniform float reveal;
uniform float dawn;

// Register the moving highlights to the painted holes and their projected fans.
float rays(vec2 p, vec2 hole, float slope, float width) {
	vec2 v = p-hole;
	float x = (v.x-v.y*slope) / (width+max(0.,v.y)*.21);
	float fan = (1.-smoothstep(.15,1.,abs(x)))*smoothstep(-.015,.09,v.y);
	float lanes = .47+.21*sin(x*26.+.4*clock)+.22*cos(x*11.-.46*clock);
	return fan*lanes*(1.-smoothstep(.24,.57,v.y));
}
void fragment(){
	vec2 p = UV;
	float shafts = rays(p,vec2(.124,.19),.34,.062)+rays(p,vec2(.54,.19),-.22,.089)
		+rays(p,vec2(.86,.16),.31,.052)+rays(p,vec2(.306,.115),.35,.028);
	float roll = sin(p.x*17.-clock*.24)+cos(p.x*31.+clock*.4);
	float bank = exp(-pow(abs((p.y-.447)*21.+roll*.36),2.));
	vec2 uv = p+bank*vec2(.005*sin(clock*.42+12.*p.x),.0025*roll);
	vec3 paint = texture(TEXTURE,uv).rgb;
	paint += vec3(.44,.39,.84)*(shafts*.46+bank*(.065+.016*roll));
	vec2 sheet = (p-vec2(.497,.585))*vec2(12.,15.);
	paint += vec3(.9,.59,.22)*exp(-dot(sheet,sheet))*(.045+light*.65);
	// A silent ring of light travels out across the engraved stone.
	vec2 stone = (p-vec2(.5,.577))*vec2(4.04,17.9);
	float radius = length(stone);
	float edge = 1.-smoothstep(.0,.033,abs(radius-dawn));
	paint += vec3(.98,.66,.34)*dawn*(.27*edge+.38*exp(-dot(sheet,sheet)));
	COLOR = vec4(mix(vec3(.018,.012,.067),paint,reveal),1.);
}
