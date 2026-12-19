shader_type canvas_item;

// Two scales of drifting vapour share a horizon with their broken reflection.
uniform float clock;
uniform float fall;

float grain(vec2 p) {
	vec3 q = fract(p.xyx * vec3(.1031, .11369, .13787));
	q += dot(q, q.yzx + 19.19);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 t = smoothstep(vec2(0.), vec2(1.), fract(p));
	return mix(mix(grain(cell), grain(cell+vec2(1,0)), t.x),
		mix(grain(cell+vec2(0,1)), grain(cell+1.), t.x), t.y);
}

float mist(vec2 p) {
	float f = 0.;
	float w = .55;
	for (int j=0; j<5; j++) {
		f += w*noise(p);
		p = mat2(vec2(1.81,1.02), vec2(-1.02,1.81))*p + 8.31;
		w *= .49;
	}
	return f;
}

void fragment() {
	vec2 p = UV * vec2(1920.,1080.);
	float depth = p.y-537.;
	float time = clock*.14;
	float swell = noise(vec2(p.x*.018, depth*.22-time*4.));
	float ripple = noise(vec2(p.x*.042+swell, depth*.51+time*7.));
	float crest = swell*.69+ripple*.31;
	float water = smoothstep(-4., 4., depth+crest*6.);
	vec2 sky = vec2(p.x, 537.-abs(depth));
	sky += water*vec2(68.,109.)*(crest-.5);
	vec2 uv = sky/vec2(483.,241.);
	float wind = mist(uv*.69-vec2(time,.27*time));
	float fog = mist(uv+vec2(wind*.91+time,wind*2.-time*.22));
	float band = exp(-abs(sky.y-412.+(wind-.5)*345.)*.006);
	float light = smoothstep(.24,.78,fog)*(.25+.9*band);
	vec3 col = mix(vec3(.014,.025,.081),vec3(.02,.32,.31),light);
	col += vec3(.12,.78,.46)*pow(light,2.2);
	col += vec3(.26,.46,.57)*pow(band,5.)*.23;
	col *= 1.-.64*water;
	col += vec3(.2,.81,.65)*water*smoothstep(.68,.95,crest)*exp(-max(0.,depth)*.002);
	// The first tear rises through the boards in uneven, wet seams.
	float front = (1.-UV.y)*.76 + .22*wind;
	float open = smoothstep(front-.04,front+.04,fall*1.12);
	COLOR = vec4(col + vec3(.08,.6,.41)*open*(1.-open), open);
}
