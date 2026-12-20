shader_type canvas_item;
render_mode skip_vertex_transform;
#include "res://lid.gdshaderinc"
#include "res://paint_blend.gdshaderinc"

// Work in stage units. A flipped rig should never flip the lamp or sun.
// xy is the world-space hoof line, z is the rendered size of one drawing
// unit, w is the signed horizontal slope of the cast shadow.
uniform vec4 foot = vec4(0.,0.,1.,0.45);
uniform vec4 lamp = vec4(0.,0.,0.,0.); // world xy, radiance, actor facing
uniform vec4 weather = vec4(0.); // rain, frost, atmospheric distance, lyre
uniform vec2 instrument = vec2(0.);
uniform bool shadow_pass = false;
uniform float rime = 0.;
varying vec2 bowed_uv;
varying vec4 pigment;

// The playing portrait is the bind pose for the change of expression.
// Register its muzzle (626,403) to (637,361) and turn the crest around
// that point. Keep the instrument straight and the base of the neck still.
// Only Aria supplies a second painting to this stage material.
vec2 raised_offset(vec2 px) {
	vec2 v = px - vec2(626.,403.);
	vec2 turn = vec2(-.029*v.x - .239*v.y, .239*v.x - .029*v.y);
	vec2 lift = vec2(11.,-42.) + turn * (1.-smoothstep(306.,404.,px.y));
	lift *= (1.-smoothstep(670.,818.,px.x)) * (1.-smoothstep(472.,610.,px.y));
	return lift * clamp(px.y/150.,0.,1.) * clamp(px.x/24.,0.,1.);
}
varying vec2 on_stage;
varying vec2 on_pony;

void vertex() {
	pigment = COLOR;
	bowed_uv = UV;
	if (pose_mix > 0.) {
		vec2 size = vec2(1440.,940.);
		vec2 lift = raised_offset(UV*size);
		UV += lift/size;
		VERTEX += lift*(foot.z*340./size.y)*(1.-smoothstep(0.,.82,pose_mix));
	}
	VERTEX = (MODEL_MATRIX * vec4(VERTEX, 0., 1.)).xy;
	on_stage = VERTEX;
	on_pony = (VERTEX - foot.xy) / max(.01, foot.z);
	if (shadow_pass) {
		float lift = foot.y - VERTEX.y;
		VERTEX.x += foot.w * lift;
		VERTEX.y = foot.y + lift * .225;
	}
}

// Sample the built-in directly, including on the headless compiler.
#define OCCLUSION(ray) (texture(TEXTURE,UV+(ray)*1.4).a*.49 + texture(TEXTURE,UV+(ray)*3.55).a*.32 + texture(TEXTURE,UV+(ray)*8.5).a*.19)
#define RIM(ray) clamp(1.0-OCCLUSION(ray),0.,1.)

void fragment() {
	vec4 paint = blend_paint(texture(TEXTURE,UV),bowed_uv,smoothstep(.19,.91,pose_mix));
	float wet = weather.x;
	float cold = weather.y;
	float distance_haze = weather.z;
	float height = clamp(-on_pony.y / 298.,0.,1.);
	// Jacobian of the skinned texture. Direction and width stay stable
	// under zoom, nonuniform stretching and facing changes.
	vec2 sx = dFdx(UV) / max(.001, length(dFdx(on_pony)));
	vec2 sy = dFdy(UV) / max(.001, length(dFdy(on_pony)));
	if (shadow_pass) {
		float width = 1.8 + 13.5 * height;
		float mask = paint.a * .36;
		mask += .16 * texture(TEXTURE,UV + sx * width).a;
		mask += .16 * texture(TEXTURE,UV - sx * width).a;
		mask += .16 * texture(TEXTURE,UV + sy * width * .73).a;
		mask += .16 * texture(TEXTURE,UV - sy * width * .73).a;
		float amount = mix(.40,.26,wet) * (1. - .78 * height);
		COLOR = vec4(mix(vec3(.155,.073,.152),vec3(.018,.038,.107),wet),
			pigment.a * mask * amount * (1. - .48 * distance_haze));
	} else {
		vec3 rgb = paint.rgb;
		rgb = paint_eyes(UV, rgb);
		float luma = dot(rgb,vec3(.245,.65,.105));
		vec2 local = on_pony / 298.;
		float left = clamp(.50 - local.x,0.,1.);
		float sky = smoothstep(.12,.97,height);
		float sun = .68 * sky + .32 * left;
		float near_floor = 1. - smoothstep(.0,.35,height);
		vec3 afternoon = rgb * mix(vec3(.87,.785,.775),vec3(1.04,1.,.95),sun);
		afternoon += vec3(.075,.037,.017) * sun;
		vec3 dusk = rgb * mix(vec3(.54,.625,.775),vec3(.78,.885,1.03),sky);
		dusk += vec3(.029,.033,.078) * (1. - luma);
		vec3 lit = mix(afternoon,dusk,wet);
		lit *= 1. - near_floor * .108;
		// The lower edge sees reflected ochre stone or cold wet slate.
		lit += near_floor * mix(vec3(.085,.038,.012),vec3(.037,.067,.11),wet);
		vec2 to_lamp = lamp.xy - on_stage;
		vec2 ray = to_lamp / max(1.,length(to_lamp));
		vec2 lamp_uv = sx * ray.x + sy * ray.y;
		float r = length(to_lamp) / max(184., 305. * foot.z);
		float pool = lamp.z * exp(-.66 * r * r);
		float skyrim = RIM(mix(-.72*sx,.52*sx,wet) - .81*sy);
		float lamprim = RIM(lamp_uv);
		float warmth = 1. - cold * .91;
		lit += mix(vec3(.37,.245,.105),vec3(.155,.294,.388),wet)
			* skyrim * (.4 + .6 * sky);
		lit += warmth * pool * (vec3(.174,.085,.024)*(.46+.59*luma)
			+ vec3(.47,.263,.10) * lamprim);
		// A plucked note lights the hoof and muzzle before the rest of the coat.
		if (weather.w > .001) {
			vec2 along = (instrument - on_stage) / max(.01,foot.z);
			float glow = exp(-dot(along,along) / 7744.);
			vec2 towards = along / max(1.,length(along));
			float gold = RIM(sx*towards.x+sy*towards.y);
			lit += vec3(.474,.237,.046) * glow * weather.w * (.72 + gold);
		}
		lit = mix(lit,lit * vec3(.84,.975,1.08) + vec3(.047,.07,.089),cold*.8);
		// Rime clings to raised pigment on the hood, withers at each warm note.
		if (rime > .01) {
			vec2 cell = floor(UV*vec2(284.,337.));
			vec3 seed = fract(cell.xyx * vec3(.1031,.11369,.13787));
			seed += dot(seed,seed.yzx+19.19);
			float glint = fract((seed.x+seed.y)*seed.z);
			float crest = smoothstep(.24,.9,skyrim) + .54*max(0.,1.-height*2.6);
			float fabric = smoothstep(.04,.4,luma)*(1.-smoothstep(.41,.67,luma));
			float flakes = fabric*smoothstep(.75,.99,glint);
			float ice = smoothstep(.12,.94,rime)*(.66*crest+.85*flakes);
			lit = mix(lit,vec3(.83,.958,1.),clamp(ice,0.,.85));
		}
		// Preserve the paper-white reflected points in the eyes.
		lit = mix(lit,max(lit, rgb * vec3(.91,.96,1.)),smoothstep(.86,.998,luma));
		lit = mix(lit,mix(vec3(.79,.553,.347),vec3(.17,.228,.413),wet),distance_haze*.29);
		COLOR = vec4(lit*pigment.rgb,paint.a*pigment.a);
	}
}
