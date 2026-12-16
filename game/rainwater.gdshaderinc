// Coordinates on the street, before the camera shift. Fine ripples move
// through broad patches of still water. The dry seams stay in place.
float water_grain(vec2 p) {
	vec3 f = fract(vec3(p.xyx) * vec3(.1031,.1030,.0973));
	f += dot(f,f.yzx + 33.33);
	return fract((f.x+f.y)*f.z);
}
float water_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.-2.*f);
	return mix(
		mix(water_grain(cell),water_grain(cell+vec2(1.,0.)),f.x),
		mix(water_grain(cell+vec2(0.,1.)),water_grain(cell+vec2(1.)),f.x),f.y);
}
// xy = local distortion, z = visible water, w = broken wave-crest glints.
vec4 surface_wave(vec2 p, float t) {
	vec2 flow = vec2(.49*t,-.97*t);
	float still = water_noise(p * vec2(.009,.041));
	float facets = water_noise(p*vec2(.049,.156) + vec2(1.8*still,0.));
	float swell = water_noise(p*vec2(.019,.126)+flow);
	float flicker = water_noise(p*vec2(.035,.462)-flow*1.42);
	float fine = water_noise(p*vec2(.068,.825)+flow*1.97);
	float offset_x = (swell-.5)*1.34 + (flicker-.5)*.84 + (fine-.5)*.4;
	float offset_y = (flicker-.5)*1.42 + (fine-.5)*.58;
	float glass = smoothstep(.2,.69,still*.43+facets*.36+flicker*.21);
	float glitter = smoothstep(.598,.81,flicker*.41+swell*.26+fine*.33);
	return vec4(offset_x,offset_y,glass,glitter);
}
