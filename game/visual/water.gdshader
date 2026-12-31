shader_type canvas_item;
render_mode unshaded;

// The top twelve pixels are above the mean waterline. Waves share a phase
// between adjacent basins without sampling a copy of the framebuffer.
uniform float phase;
uniform float flow;
uniform vec2 extent;
uniform vec2 origin;
uniform vec2 hero;
uniform bool cheap = false;

void fragment() {
	vec2 pixel = UV*extent;
	vec2 p = origin+pixel;
	float u = p.x*0.033;
	float y = pixel.y-12.0;
	float top = 5.2*sin(u+phase*2.7)+2.4*sin(u*1.66-phase*2.14)+1.2*cos(u*3.1+phase*4.4);
	float d = y-top;
	float depth = clamp(y/(extent.y-12.0),0.,1.);
	float reach = smoothstep(-1.,1.,d)*(1.0-smoothstep(extent.y-20.,extent.y,pixel.y));
	float light = max(0.,1.-d/63.);
	float glint = 1.-smoothstep(0.7,2.1,abs(d-2.));
	float edge = 1.-smoothstep(1.,6.1,abs(d-3.));
	float gleam = 0.;
	if(!cheap) {
		float x = p.x-flow*phase*0.1;
		float h = 0.021*y+sin(0.021*x+phase*0.64);
		float k = sin(x*0.033+sin(h+phase*0.57))+cos(h*1.64+phase*0.29);
		float l = sin(h*1.7+sin(0.02*x+phase*0.7))+cos(x*0.037+phase*0.73);
		float undulation = 0.44+0.38*cos((x-y*0.15)*0.024+phase*0.47)+0.26*sin((x+y*0.22)*0.072+phase);
		gleam = (1.-smoothstep(.0,.17,abs(k*l)))*.21+max(0.,undulation)*.32;
	}
	vec3 pigment=mix(vec3(.05,.81,.94),vec3(.055,.218,.648),depth);
	pigment+=vec3(.12,.33,.32)*light*light+vec3(.64,.83,.94)*gleam;
	pigment=mix(pigment,vec3(.58,.93,1.),edge);
	pigment=mix(pigment,vec3(1.,1.,1.),glint);
	float protection = .43+.57*smoothstep(29.,94.,length(pixel-hero));
	COLOR=vec4(pigment,reach*min(1.,(.093+.193*depth+.16*light+.22*gleam)*protection+edge*.72));
}

