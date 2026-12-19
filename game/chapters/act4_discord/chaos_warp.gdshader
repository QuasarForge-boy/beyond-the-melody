shader_type canvas_item;
uniform float clock;
uniform float impulse;
void fragment(){
	// Project the cobbles to the hoof line, keeping the two rooftops in frame.
	vec2 ground=UV;
	ground.y += .172*smoothstep(.02,.625,UV.y)*(1.-smoothstep(.625,1.,UV.y));
	vec2 p = ground - vec2(.496,.52);
	p.x *= 1.778;
	float r = length(p);
	float air = 1.-smoothstep(.53,.8, UV.y);
	float wave = sin(r*31.-clock*2.8);
	float bend = (.011+.017*impulse)*air*sin(clock*.69+3.*r);
	vec2 q = ground + vec2(-p.y*.5625,p.x)*bend;
	q += p*wave*(.005+.02*impulse)*exp(-1.7*r);
	q.y += air*.012*sin(clock*1.34+p.x*7.);
	q.x += smoothstep(.77,.97,UV.y)*.0027*sin(UV.y*412.+clock*3.);
	vec3 col = texture(TEXTURE,clamp(q,.001,.999)).rgb;
	col.r = texture(TEXTURE,q+vec2((.00058+.0011*impulse)*wave*air,0.)).r;
	col += vec3(.38,.54,.72)*pow(max(0.,wave),8.)*impulse*.18;
	COLOR = vec4(col,1.);
}
