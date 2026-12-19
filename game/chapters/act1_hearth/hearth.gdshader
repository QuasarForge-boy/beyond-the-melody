shader_type canvas_item;
render_mode unshaded;
uniform float clock;
uniform float warmth;

float hash(vec2 p) {
	vec3 q = fract(p.xyx * vec3(.1031, .11369, .13787));
	q += dot(q, q.yzx + 19.19);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 a = floor(p);
	vec2 f = smoothstep(vec2(0.), vec2(1.), fract(p));
	return mix(mix(hash(a), hash(a+vec2(1,0)), f.x),
		mix(hash(a+vec2(0,1)), hash(a+1.), f.x), f.y);
}

void fragment() {
	// The hot core hugs the logs. Fine eddies travel faster near the tips.
	vec2 p = vec2(2.*UV.x-1., (1.-UV.y)/(.27+.73*warmth));
	float h = max(0.,p.y-.08);
	float t = clock*1.42;
	p.x += h*(.23*sin(7.*h-1.7*t)+.105*sin(12.*h+2.7*t));
	vec2 flow = vec2(p.x*4.8, h*3.1-t);
	float curl = noise(flow+noise(flow*1.7)*1.35);
	float wisps = noise(flow*2.4-vec2(0.,t))*.26 + noise(flow*5.7)*.13;
	float edge = .64-.6*pow(abs(p.x),1.55)-h*1.21+(curl+wisps-.72)*(.56+.44*h);
	float mask = smoothstep(-.12,.095,edge)*smoothstep(.0,.13,p.y)*(1.-smoothstep(.66,.94,abs(p.x)));
	vec3 coal = mix(vec3(1.,.22,.025),vec3(1.,.65,.045),smoothstep(-.11,.2,edge));
	vec3 gold = mix(coal,vec3(1.,.99,.73),smoothstep(.17,.5,edge));
	COLOR = vec4(gold, mask*min(1.,warmth*2.7));
}
