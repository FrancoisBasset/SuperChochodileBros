shader_type canvas_item;
render_mode unshaded;

// Grade the panoramic painting and keep the luminous details intact.
// Texture-space projection is independent of the screen aspect ratio.
uniform vec2 extent = vec2(1280.,720.);
uniform vec2 bias = vec2(.5,.5);
uniform vec3 shade : source_color;
uniform vec3 mid : source_color;
uniform vec3 light : source_color;
uniform vec3 sky : source_color;
uniform vec3 halo : source_color;
uniform float strength = 0.;
uniform float night = 0.;
uniform float phase = 0.;
uniform float mist = .0;
uniform float horizon = .55;
uniform float warmth = .0;
uniform float column = .0;
uniform float flash = .0;
uniform float bend = 0.;
uniform float aurora = 0.;
uniform float vault = 0.;
uniform bool cheap = false;

void fragment() {
	vec2 ratio = extent*TEXTURE_PIXEL_SIZE;
	vec2 crop = ratio/(max(ratio.x,ratio.y)*1.13);
	vec2 at = UV*crop+(1.-crop)*bias;
	float heat = smoothstep(.24,.83,UV.y);
	if (bend>.0 && !cheap) {
		at.x += bend*heat*.0017*sin(UV.y*55.+phase*2.7+sin(UV.x*35.+phase*.61));
	}
	vec3 base = texture(TEXTURE,at).rgb;
	float l = dot(base,vec3(.254,.656,.090));
	vec3 wash = mix(shade,mid,smoothstep(.04,.67,l));
	wash=mix(wash,light,smoothstep(.56,1.,l));
	vec3 tone = (base-l)*vec3(.70,.65,.56)+wash;
	tone = mix(tone,wash,night*.54);
	vec3 result = mix(base,tone,strength);
	float fog = 1.-smoothstep(.0,.6,abs(horizon-UV.y));
	float up = 1.-smoothstep(.04,.65,UV.y);
	float sky_mask = up*smoothstep(.2,.8,l);
	result=mix(result,sky,sky_mask*min(1.0,strength*1.08));
	if (aurora>.0 && !cheap) {
		float x = UV.x * extent.x/extent.y + column*.5;
		float y = UV.y+.067*cos(x*7.+phase*.53)+.11*sin(x*3.1+phase*.31)+.009*sin(x*41.+phase);
		float edge = smoothstep(.03,.29,y)*(1.-smoothstep(.29,.371,y));
		float ribbons = .75+.13*cos(x*46.+phase*2.)+.085*cos(x*118.-phase*1.6);
		result+=mix(vec3(.09,.87,.61),vec3(.58,.14,.93),.5+.5*cos(x*4.29+phase*.81))*aurora*edge*ribbons*(.13+.48*sky_mask);
	}
	float veil = .8+.19*cos(UV.x*3.8+column+phase*.31);
	result=mix(result,halo,clamp(fog*mist*veil,0.,.62));
	float cloud=dot(vec2(1.,.55),UV)*6.-column+phase*.11;
	float penumbra=.75+.21*cos(cloud+.68*sin(cloud*2.));
	result += light*(.11*fog+.14*sky_mask)*warmth*penumbra;
	result+=vec3(.55,.65,.94)*flash*(.62+up*.48);
	// Soft occlusion beneath a roof. The openings still show the moving sky.
	float roof = (1.-smoothstep(.0,.47,UV.y))*.31+.14;
	result = mix(result,shade*.73,vault*roof);
	COLOR=vec4(clamp(result,.0,1.),1.);
}
