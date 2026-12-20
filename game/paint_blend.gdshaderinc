// Straight-alpha paintings must be interpolated in premultiplied space.
// Registered pixels retain their original opacity through the whole dissolve.
uniform sampler2D second_paint : source_color, filter_linear;
uniform float pose_mix = 0.0;
vec4 blend_paint(vec4 a, vec2 uv, float amount) {
	if (amount <= 0.) return a;
	vec4 b = texture(second_paint,uv);
	float opacity = mix(a.a,b.a,amount);
	return vec4(mix(a.rgb*a.a,b.rgb*b.a,amount)/max(.00001,opacity),opacity);
}
