shader_type canvas_item;

// Preserve the brushwork and transparent edges of the pressed keepsake.
void fragment() {
	vec4 ink = texture(TEXTURE, UV);
	float wash = dot(ink.rgb, vec3(.65,.25,.1));
	vec3 honey = mix(vec3(.41,.12,.024), vec3(1.,.68,.045), smoothstep(.1,.48,wash));
	vec3 paper = mix(honey, vec3(1.,1.,.74), smoothstep(.45,.87,wash));
	// The lower left corner of the source region also contains a leaf tip.
	float leaf = (1.-step(.789+.47*(UV.y-.25),UV.x))*step(.247,UV.y);
	COLOR = vec4(paper,ink.a*(1.-leaf));
}
