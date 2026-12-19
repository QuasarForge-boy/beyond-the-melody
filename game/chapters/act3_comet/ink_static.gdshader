shader_type canvas_item;
render_mode unshaded;
uniform float clock;
varying vec2 paper;

void vertex() {
	paper = VERTEX;
}
void fragment() {
	float flare = .5+.5*sin(clock*3.8);
	float streak = fract(sin(dot(floor(paper/vec2(12.,3.)),vec2(73.,19.)) + floor(clock*9.))*4375.2);
	float grain = smoothstep(.18,.93,streak);
	float bleed = flare*grain;
	vec2 d = vec2(2.8*(streak-.5),.6)*TEXTURE_PIXEL_SIZE*bleed;
	float edge = texture(TEXTURE,UV+d).a + texture(TEXTURE,UV-d).a;
	COLOR = vec4(1.,.35+.45*flare, .88, mix(COLOR.a,edge*.42,bleed)*(1.-bleed*.8));
}
