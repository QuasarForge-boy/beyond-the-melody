shader_type canvas_item;
render_mode blend_add;
#include "res://rainwater.gdshaderinc"
// x and y are the lamp's unscrolled street coordinates, z is the distance
// from bulb to paving, w tells the bridge lantern from a distant sconce.
uniform vec4 site;
uniform vec3 air; // time, rain, power

void fragment() {
	vec2 p = UV * vec2(664.,822.) - vec2(332.,161.);
	vec2 world = site.xy + p;
	float above = p.y;
	float depth = above-site.z;
	float t = air.x;
	float rain = air.y;
	float bridge = site.w;
	float beam_size = mix(.76,1.,bridge);
	vec3 radiance = vec3(0.);
	if (depth < 57.) {
		// A warm core, scattering beyond the glass and a broad, asymmetric
		// penumbra. The shaft becomes diffuse before it reaches the ground.
		float v = clamp(above/site.z,0.,1.);
		float haze = water_noise(world*vec2(.013,.021)+t*vec2(.184,-.087));
		float fleck = water_noise(world*vec2(.032,.038)-t*vec2(.13,.32));
		float fog = .69+.37*haze+.22*fleck;
		float dist = length(p*vec2(1.,.87))/beam_size;
		float core = exp(-.000095*dist*dist);
		float width = (29.+v*117.+v*v*30.)*beam_size;
		float drift = (haze-.55)*19.*v - 13.*v;
		float spot = (p.x-drift)/width;
		float beam = exp(-spot*spot*1.7) * smoothstep(-7.,50.,above);
		beam *= 1.-smoothstep(.56,1.14,above/site.z);
		// Bright fine drops cross the cone with the same rake as the
		// separate near-camera rain, in an independent depth plane.
		vec2 falling = vec2(world.x+world.y*.32,world.y-t*782.);
		float streak = water_noise(falling*vec2(.55,.034));
		float drops = smoothstep(.79,.938,streak)*rain;
		float veil = beam*fog*(.14+.16*drops);
		vec3 amber = vec3(1.,.61,.255);
		radiance += amber*(veil+.078*core*fog);
		radiance += vec3(1.,.824,.544)*(core*.067 + drops*core*.155);
		// Preserve the brass rails, which already catch a strong rim light
		// in the baked render. Most scatter belongs outside the glass.
		float sleeve = length(p * vec2(1.16,.7)) / beam_size;
		radiance *= .12 + .88 * smoothstep(29.,83.,sleeve);
	}
	// Pool of light on the road and the deeper, vertically stretched
	// reflection of the glazing interrupted by ripples and dry cobbles.
	if (depth > -47.) {
		vec4 water = surface_wave(world,t);
		float distance_water = smoothstep(-1.,216.,depth);
		float w = beam_size * (29. + 35.*distance_water + 19.*water.z);
		float x = p.x + water.x*(12.+56.*distance_water);
		vec2 ellipse = vec2(x/(127.*beam_size),depth/(22.*beam_size));
		float pool = exp(-dot(ellipse,ellipse))*(.36+.64*water.z);
		float thread = exp(-1.48*x*x/(w*w));
		thread *= smoothstep(-11.,24.,depth)*(1.-smoothstep(132.,309.,depth));
		float window = thread * (.18*water.z + .41*water.w);
		vec3 amber = mix(vec3(.98,.432,.127),vec3(1.,.79,.416),water.w);
		radiance += amber * (pool*.206 + window*rain);
	}
	// The lantern's own model is sampled upside down. Its small railing
	// and its lit pane resolve in the calmest facets closest to the bridge.
	if (bridge>.5 && depth>-.5 && depth<241. && abs(p.x)<134.) {
		vec4 wave = surface_wave(world,t);
		float z = clamp(depth/205.,0.,1.);
		vec2 pixel = vec2(p.x+wave.x*(4.+z*37.), depth+wave.y*(.9+7.*z));
		vec2 uv = vec2(.5 + pixel.x/143., .979-pixel.y/193.);
		vec4 model = texture(TEXTURE,clamp(uv,vec2(.002),vec2(.998)));
		float alpha = model.a*(.28+.72*wave.z)*(1.-smoothstep(136.,219.,depth));
		radiance += (model.rgb*vec3(.66,.54,.38)+vec3(.08,.046,.015))*alpha*.78*rain;
	}
	float soft_edge = (1.-smoothstep(285.,332.,abs(p.x)))*smoothstep(-161.,-95.,p.y);
	COLOR = vec4(radiance,air.z*soft_edge);
}
