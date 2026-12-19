shader_type canvas_item;
// Drift the painted vapour above the horizon. Water ripples only outside
// the iron ellipse, so the actors' hoof contacts stay registered.
uniform float clock;
void fragment() {
	vec2 q = UV;
	float mist = smoothstep(.19,.42,UV.y)*(1.-smoothstep(.42,.49,UV.y));
	float t = clock*.48;
	q.x += .006*sin(UV.y*22.+t)*mist;
	q.y += .006*sin(UV.x*13.+t)*mist;
	float radius = length((UV-vec2(.50,.62))/vec2(.39,.132));
	float water = smoothstep(.50,.53,UV.y)*smoothstep(.99,1.09,radius);
	float wave = sin(UV.y*346.+t*3.+sin(UV.x*52.+t));
	q.x += .0045*wave*water;
	q.y += .0018*cos(q.x*27.+t*2.)*water;
	vec3 paint = texture(TEXTURE,clamp(q,.001,.999)).rgb;
	paint *= 1.+.06*water*wave+.054*mist*sin(14.*q.x+t);
	COLOR = vec4(paint,1.);
}
