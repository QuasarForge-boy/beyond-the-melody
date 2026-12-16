shader_type canvas_item;
// A dry-brush sky, wet stone, ivory paper and varnish share camera-space light.
uniform int place=0;
uniform float clock=0.;
uniform float storm=0.;
uniform float chime=0.;
uniform sampler2D rain_view: source_color,filter_linear;
uniform vec2 flame;
float hash(vec2 p) {
	p=fract(p*vec2(.1031,.1030));
	p+=dot(p,p.yx+33.33);
	return fract((p.x+p.y)*p.x);
}
float noise(vec2 p){
	vec2 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void fragment(){
	vec2 uv=UV;
	vec2 p=uv*vec2(1.77778,1.);
	vec2 st=uv-.5;
	float grit=hash(floor(FRAGCOORD.xy))-.5;
	float low=noise(p*183.);
	float detail=noise(p*vec2(97.,850.));
	float l=0.;
	vec3 sky=vec3(0.);
	float time=clock;
	if(place==0 || place==6){
		float f=sin(time*5.1+.5*sin(time*8.7))*.45+sin(time*14.7)*.28+noise(vec2(49.,time*5.))*.64;
		vec2 away=(uv-flame)*vec2(1.78,1.);
		float candle=exp(-length(away)*3.8);
		float tip=exp(-dot(away,away)*1100.);
		uv.x+=tip*.0022*f;
		uv.y+=tip*.003*sin(11.*time);
		vec2 pane=uv*vec2(8.,5.);
		float window=smoothstep(.222,.33,uv.x)*(1.-smoothstep(.59,.66,uv.x))*(1.-smoothstep(.395,.463,uv.y));
		float moon=uv.x-.33*uv.y;
		float raywidth=noise(vec2(moon*30.+sin(time*.19)*.3,3.));
		float ray=exp(-pow(abs(moon-.315)*10.,2.))*(.32+.68*raywidth);
		sky=vec3(.47,.69,1.)*ray*.16*(1.-smoothstep(.15,.87,uv.y));
		for(int i=0;i<2;i++){
			vec2 g=pane*vec2(12.+float(i)*10.,2.5);
			float n=hash(vec2(floor(g.x),41.));
			g.y-=time*(.2+n*.8)+n*35.;
			vec2 d=fract(g)-.5;
			d.x+=.12*sin(g.y*3.+n*18.);
			float drop=length(d*vec2(1.,1.91));
			float gleam=(1.-smoothstep(.05,.19,drop))*window*step(.49,n);
			uv+=d*gleam*.016;
			sky+=vec3(.17,.28,.36)*gleam;
		}
		float wood=(.28*detail+.35*low+.37*grit-.30)*.045;
		l+=wood+(f-.27)*.16*candle;
		sky+=vec3(1.,.46,.08)*(tip*.23+candle*.048)*(.85+f*.4+1.65*chime);
	}else if(place==1){
		float tooth=(grit+low-.5)*.026;
		float threads=smoothstep(.78,.97,detail)*.028;
		l+=tooth+threads;
		l+=.031*sin(3.2*time+uv.y*4.)*smoothstep(.56,.94,uv.x);
		sky=vec3(.14,.22,.39)*.09*(1.-smoothstep(.01,.54,uv.x));
	}else if(place==2){
		float bands=uv.x-.50*uv.y;
		sky=vec3(1.,.79,.44)*(.05+.14*noise(vec2(32.*bands+sin(time*.16)*.53,2.)))*max(0.,.76-abs(bands-.01)*1.64);
	}else if(place==3 || place==4){
		float road=smoothstep(.754,.85,uv.y);
		float distortion=noise(p*vec2(24.,295.)+vec2(.3*time,.96*time));
		uv.x+=road*storm*(distortion-.5)*.0029;
		uv.y+=road*storm*(noise(p*vec2(49.,387.)+vec2(0.,time*2.))-.5)*.002;
		float shaft=uv.x-.42*uv.y;
		float waves=noise(vec2(shaft*39.+sin(time*.26)*.52,1.));
		sky+=vec3(1.,.69,.28)*(.12*waves+.018)*max(0.,.93-abs(shaft)*2.2)*(1.-storm);
	}else{
		float haze=noise(p*3.+vec2(.12*time,0.));
		float curl=noise(p*5.+haze*1.8-vec2(.17*time,.09*time));
		sky=vec3(.37,.17,.66)*max(.0,curl-.38)*(.19+chime*.24);
		sky+=vec3(.46,.29,.07)*chime*exp(-length(st)*4.);
		l-=.15*length(st);
	}
	vec4 color=texture(TEXTURE,uv);
	if(place==3 && storm>0.){
		float front=storm*1.7-.36-(1.-uv.x)+noise(p*4.)*.11;
		float fade=smoothstep(-.083,.083,front);
		float shadow=exp(-abs(front)*7.);
		color.rgb=mix(color.rgb*mix(vec3(1.),vec3(.70,.65,.82),storm),texture(rain_view,uv).rgb,fade);
		color.rgb*=1.-.35*shadow;
		sky+=vec3(.055,.086,.135)*shadow;
	}
	COLOR=vec4(color.rgb*(1.+l)+sky+grit*.009,1.);
}
