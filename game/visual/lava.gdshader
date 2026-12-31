shader_type canvas_item;
render_mode unshaded;

// The field and this surface meet at d = 0. Large glowing bubbles roll
// underneath a broken crust. Coordinates stay attached to the lava pool.
uniform float phase;
uniform vec2 extent;
uniform vec2 origin;
uniform bool cheap = false;

float tongues(vec2 p,float t) {
	float k=sin(p.x+cos(p.y*1.6+t))*cos(p.y*1.24-t*.81);
	float n=sin(1.7*p.x+0.78*p.y+t*.94+.63*k)+cos(p.y*2.7+t*.71+p.x*.18);
	return k+.45*n;
}
void fragment() {
	vec2 pixel=UV*extent;
	float u=(origin.x+pixel.x)*.033;
	float y=pixel.y-12.;
	float phi=phase*1.67;
	float wave=sin(u-phi)*3.+sin(2.3*u+phi)*1.6+cos(3.*u-2.1*phi)*1.7;
	float d=y-wave;
	float rim=1.-smoothstep(.2,4.0,abs(d-2.0));
	float depth=clamp(d/152.,.0,1.0);
	float flare=1.-smoothstep(.0,22.,d);
	vec2 p=vec2(u*.72,y*.045);
	p.x+=.6*sin(.4*p.y+phase*.85);
	p.y+=phase*.94;
	float k=tongues(p,phase*.82);
	float rock=smoothstep(.15,.83,k+depth*.45);
	float bubbles=0.;
	if(!cheap) {
		float small=tongues(p*2.84,phase*.94);
		k+=small*.21;
		bubbles=1.-smoothstep(.05,.4,abs(k-.59));
		rock*=.73+.27*cos(2.7*p.y+small);
	}
	float crack=1.-smoothstep(.02,.16,abs(k-.05));
	vec3 color=mix(vec3(1.,.345,.034),vec3(.69,.049,.097),depth);
	color=mix(color,vec3(.345,.052,.095),rock*.89);
	color+=vec3(.52,.17,.041)*bubbles+vec3(.68,.57,.15)*crack;
	color=mix(color,vec3(1.,.69,.105),flare);
	color=mix(color,vec3(1.,.986,.654),rim);
	float width=extent.x;
	float edge=smoothstep(0.,2.,min(pixel.x,width-pixel.x));
	COLOR=vec4(color,smoothstep(-1.,1.,d)*edge*.97);
}

