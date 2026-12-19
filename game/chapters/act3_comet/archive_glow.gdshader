shader_type canvas_item;
render_mode unshaded, blend_add;
uniform float clock;
uniform float rings;
uniform float opening;
uniform bool sphere;

// A mist of fine suspended pigment. Two counter-rotating currents separate
// as the last note lands. The lettering itself passes behind and before the rig.
float grain(vec2 p) {
	vec3 q = fract(p.xyx * vec3(.1031, .11369, .13787));
	q += dot(q, q.yzx + 19.19);
	return fract((q.x + q.y) * q.z);
}
float wash(vec2 p) {
	vec2 b = floor(p);
	vec2 w = smoothstep(vec2(0.), vec2(1.), fract(p));
	return mix(mix(grain(b),grain(b+vec2(1,0)),w.x),
		mix(grain(b+vec2(0,1)),grain(b+1.),w.x),w.y);
}
void fragment() {
	vec2 p = (UV*vec2(1920.,1080.) - vec2(960.,383.))/316.;
	float t = clock*.35;
	vec2 flow = p*2.7 + vec2(-t,t*.6);
	float wisps = wash(flow + 1.8*wash(flow*1.7 + t)) + .36*wash(flow*5.1);
	vec3 hue = mix(vec3(.14,.62,1.),vec3(.66,.28,1.),.5+.5*sin(3.*p.x+t+wisps));
	float ink = 0.;
	if (sphere) {
		float r = length(p);
		float a = atan(p.y,p.x+.0001);
		float arc = abs(r-1.+.013*sin(a*7.-t*3.)+.03*(wisps-.6));
		ink = (.07+.025*rings)*exp(-arc*6.) + .45*exp(-arc*110.);
		ink += .3*pow(wisps,3.)*exp(-arc*2.);
		float gap = smoothstep(.1,.9,abs(p.x)-opening*1.12+.26*wisps);
		ink += gap*pow(wisps,3.)*.57*exp(-abs(p.y-.56)*1.35);
		ink += opening*.32*exp(-abs(p.x)*9.-abs(p.y)*1.8);
	} else {
		for (int i=0;i<3;i++) {
			float f = float(i);
			float dist = abs(p.y-.46*sin(p.x*1.9-t+f*.5)-.19*cos(p.x*4.+t+f)-f*.17);
			ink += (.23*exp(-dist*13.)+.52*exp(-dist*110.))*wisps;
		}
	}
	COLOR = vec4(hue, ink*(1.-smoothstep(.6,.83,UV.y)));
}
