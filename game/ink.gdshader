shader_type canvas_item;
render_mode unshaded;

uniform float stranger = 0.;
uniform float age = 0.0;
uniform float loss : hint_range(0.0, 1.0) = 0.0;
uniform vec4 pigment : source_color = vec4(0.376, 0.208, 0.133, 1.0);
uniform float writing_time = 1.23;
uniform float em = 50.0;

varying vec3 glyph_info;
varying vec2 page;

void vertex() {
	glyph_info = COLOR.rgb;
	page = VERTEX;
}

float granule(vec2 p) {
	vec3 h = fract(p.xyx * vec3(.1031, .1030, .0973));
	h += dot(h, h.yzx + 33.33);
	return fract((h.x + h.y) * h.z);
}

float pulp(vec2 p) {
	vec2 cell = floor(p);
	vec2 t = smoothstep(vec2(0.), vec2(1.), fract(p));
	return mix(mix(granule(cell), granule(cell + vec2(1., 0.)), t.x),
		mix(granule(cell + vec2(0., 1.)), granule(cell + 1.), t.x), t.y);
}

void fragment() {
	float order = glyph_info.r;
	vec2 origin = glyph_info.gb * 1024.;
	vec2 nib = (page - origin) / em;
	float seed = granule(floor(origin) + 3.);
	float grain = granule(floor(page * 1.32));
	float fibres = pulp(page * vec2(.16, .62) + 29.);
	float pool = pulp(page * .132);

	// A wet nib crosses each letter in reading order. Broad downstrokes
	// break into tiny strands where the ink meets dry paper.
	float track = clamp(.55 + nib.x * .58 + nib.y * .41
		+ (fibres - .5) * .16 + (pool - .5) * .15, .07, .91);
	float elapsed = age - order * writing_time;
	float pen = elapsed / (.146 + seed * .068);
	float written = smoothstep(track - .055, track + .086, pen);
	float wet = 1.0 - smoothstep(.16, 1.65, elapsed);

	// Stagger the loss by glyph, then let the grain fragment each stroke
	// before the last ring of stain lifts. Endpoints are exactly whole/clear.
	float island = clamp(.42 + nib.x * .36 - nib.y * .22, .0, 1.);
	float keep_until = .042 + .595 * order + .098 * seed
		+ .085 * pool + .059 * fibres + .037 * grain + .045 * island;
	float remaining = smoothstep(-.032, .036, keep_until - loss);
	float lifting = 1.0 - smoothstep(.0, .125, abs(keep_until - loss));

	// Sample just beyond the contour in screen pixels. Bound the bleed by
	// atlas coverage so that whitespace always shows the actual page.
	vec2 dx = dFdx(UV) * .82;
	vec2 dy = dFdy(UV) * .82;
	float body = COLOR.a;
	float fringe = (texture(TEXTURE, UV + dx).a + texture(TEXTURE, UV - dx).a
		+ texture(TEXTURE, UV + dy).a + texture(TEXTURE, UV - dy).a) * .25;
	float bloom = max(fringe - body, .0) * (.32 + wet * .4) * (.45 + fibres);
	// When the tag turns away, let the strokes creep into the paper tooth.
	if (stranger>.001) {
		vec2 broken = vec2(sin(page.y*.91 + pool*4.),sin(page.x*.46+grain)) * stranger;
		float smear = 0.;
		for (int j=-2; j<=2; j++) {
			vec2 crawl=dx*(broken.x*3.65+float(j)*1.26)+dy*(broken.y*3.35+float(j)*.62);
			smear+=texture(TEXTURE,UV+crawl).a*.20;
		}
		body=mix(body,smear*(.54+grain*.49),stranger);
		bloom+=stranger*.25*smear;
	}
	float opacity = body * (.91 + .06 * grain + .03 * pool) + bloom;
	vec3 tone = pigment.rgb * (.91 + pool * .135 + grain * .075 - wet * .12);
	tone += vec3(.18, .095, .038) * (lifting + bloom);
	COLOR = vec4(tone, pigment.a * written * remaining * min(opacity, 1.));
}
