shader_type canvas_item;
render_mode unshaded;
#include "res://lid.gdshaderinc"
uniform float clock;
uniform float warmth;
varying vec4 tint;
void vertex(){
	tint = COLOR;
}
void fragment(){
	vec4 paint = texture(TEXTURE,UV);
	vec3 colour = paint_eyes(UV,paint.rgb);
	float flicker = .8+.1*sin(clock*8.7)+.1*cos(clock*12.3);
	float edge = 1.-texture(TEXTURE,UV+vec2(.005,0.)).a;
	colour += vec3(1.,.52,.22)*warmth*flicker*(edge*.34+.065*UV.x);
	COLOR = vec4(colour,paint.a)*tint;
}
