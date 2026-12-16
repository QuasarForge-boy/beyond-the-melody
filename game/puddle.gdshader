shader_type canvas_item;
render_mode skip_vertex_transform;
#include "res://rainwater.gdshaderinc"

// The mesh uses the same joint weights as the original. Only its projection
// changes. The puddle therefore follows each shoulder, toe and swaying tail.
uniform vec4 foot = vec4(0.,0.,1.,0.);
uniform vec4 surface = vec4(0.); // time, camera offset, wetness, role strength
uniform vec3 music = vec3(0.);
varying vec2 street;
varying float depth;
varying float opacity;
varying vec2 original;
void vertex() {
	VERTEX = (MODEL_MATRIX*vec4(VERTEX,0.,1.)).xy;
	original = VERTEX;
	float edge = foot.y - foot.z * 4.;
	float height = edge - VERTEX.y;
	depth = height / (289. * max(.001,foot.z));
	VERTEX.y = edge + height * .55;
	street = VERTEX + vec2(surface.y,0.);
	opacity = COLOR.a;
}

void fragment() {
	float u = clamp(depth,0.,1.);
	float time = surface.x;
	vec4 water = surface_wave(street,time);
	// One local unit of the reflected projection in UV space, independent of
	// the scale, facing, or which of the animation strips is being sampled.
	vec2 dx = dFdx(UV)/max(.001,length(dFdx(street)));
	vec2 dy = dFdy(UV)/max(.001,length(dFdy(street)));
	float roughness = (.09 + 1.1*u) * (.88+water.z*.18);
	vec2 uv = UV + (water.x*dx*21. + water.y*dy*10.5) * roughness;
	vec2 delta = (dx * (5.+3.*water.x) + dy * .82) * roughness;
	vec4 a = texture(TEXTURE,uv);
	vec4 b = texture(TEXTURE,uv+delta);
	vec4 c = texture(TEXTURE,uv-delta);
	vec3 color = (a.rgb*a.a*.5 + b.rgb*b.a*.25 + c.rgb*c.a*.25);
	float mask = a.a*.5 + .25*(b.a+c.a);
	color /= max(.01,mask);
	float holes = mix(.80,.043,smoothstep(.03,.54,u));
	float reflection = mix(holes,1.,water.z);
	float falloff = exp(-1.79*u) * (1.-smoothstep(.60,1.,u));
	float alpha = mask*opacity*surface.z*surface.w*reflection*falloff;
	color = color*vec3(.70,.79,.92)+vec3(.034,.039,.082);
	float lyre = music.z*exp(-dot(original-music.xy,original-music.xy)/(4200.*foot.z*foot.z));
	color += lyre*vec3(.63,.325,.086);
	color += vec3(.15,.182,.24)*water.w;
	COLOR = vec4(color,alpha*.64);
}
