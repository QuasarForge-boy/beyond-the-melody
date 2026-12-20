shader_type canvas_item;
#include "res://paint_blend.gdshaderinc"
uniform float first_light = 0.;
uniform bool pressed = false;

void fragment() {
	vec4 paint = blend_paint(texture(TEXTURE,UV),UV,pose_mix);
	vec2 px = UV*960.;
	// Before the first delivery, show just the glazed vessel. Sample the
	// empty side of the mouth behind the stem, retaining the gold front lip.
	if (first_light < 1. && px.y < 612.) {
		float rim = 588.7+.00097*pow(abs(px.x-480.),2.);
		vec4 empty = paint;
		if (abs(px.x-480.)<21. && px.y>587.) {
			empty = texture(TEXTURE,vec2((px.x+36.)/960.,UV.y+0.0013));
		}
		empty.a *= smoothstep(rim-1.,rim+1.,px.y);
		paint = mix(empty,paint,first_light);
	}
	// The journal choice takes the outermost bloom above the left leaf.
	if (pressed && px.x<208. && px.y<173.) {
		paint.a *= smoothstep(168.,173.,px.y);
	}
	COLOR = paint;
}
