shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;

// Paint is authored in display colours. Compatibility renders in sRGB.
// UV.x = specular strength, UV.y = amount of indirect light occlusion.
uniform vec3 sun = vec3(-0.49, 0.77, 0.42);
uniform vec3 fill = vec3(0.99, 0.97, 1.0);
uniform vec3 gleam = vec3(1.0, 0.93, 0.72);
uniform float flash = 0.0;
uniform float echo = 0.0;
uniform float edge = 0.5;
uniform vec3 fog_color = vec3(0.9,0.93,1.0);
uniform float haze = 0.;
uniform vec4 bounce;
uniform vec3 visitor;
uniform bool outdoors = false;
uniform vec2 half_view;
uniform vec2 corner;
uniform vec4 occluders[8];
uniform vec4 beacons[4];
uniform int lamp_count = 0;
uniform int shadow_count = 0;
uniform float ground_shadow = 0.;
uniform float phase = 0.;
uniform float breeze = 0.;
uniform float oblique=0.;
uniform float visible_width=1280.;
varying vec2 plane;
varying float shade;
varying float floor_z;

void vertex() {
	vec3 at = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	VERTEX.x += breeze * max(0.,VERTEX.y) * (sin(phase * 2.8 + at.x * 0.02) + 0.35*sin(phase * 4.4 + at.z * .021));
	vec2 screen = vec2(at.x, -at.y*0.97865+at.z*0.20552)+half_view;
	vec2 loc = screen + corner;
	shade = 0.;
	if (outdoors) {
		// Moving cloud bands stay anchored to the level while the camera pans.
		float x = (loc.x + sun.x*loc.y*0.76 + 0.48*at.z);
		shade = (0.32*sin(x*0.009+phase*0.39)+0.26*cos(x*0.016-phase*0.23)+0.38);
		if (breeze>0.05) {
			float amount = 1.0-smoothstep(12.,112.,distance(loc,visitor.xy));
			VERTEX.x += max(0.,VERTEX.y)*visitor.z*amount;
			VERTEX.y -= max(0.,VERTEX.y)*abs(visitor.z)*amount*0.52;
		}
	}
	plane = screen;
	floor_z = at.z-MODEL_MATRIX[3].z;
	VERTEX.x += clamp(at.x*1280.0/visible_width,-880.,880.)*floor_z*oblique/length(MODEL_MATRIX[0].xyz);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float ndl = dot(n, sun);
	float light = smoothstep(-0.51, 0.68, ndl);
	float sky = clamp(n.y * 0.52 + 0.5, 0.0, 1.0);
	float rim = 1.0 - clamp(n.z, 0.0, 1.0);
	float shine = pow(max(dot(n, normalize(sun+vec3(0.0,0.0,1.0))),0.0),16.0);
	float back = pow(max(dot(n, vec3(0.73,0.69,0.0)),0.0),4.0);
	vec3 paint = COLOR.rgb;
	vec3 ambient = mix(vec3(0.58,0.49,0.56), vec3(0.84,0.87,1.0), sky);
	vec3 pigment = paint * mix(ambient,vec3(1.09,1.034,1.04),light);
	pigment += vec3(0.033,0.023,0.05)*(1.0-light) + paint.r*vec3(0.012,0.005,0.005)*(1.0-sky);
	pigment = mix(pigment,paint,COLOR.a);
	vec3 glints = gleam*(shine*UV.x + back*(0.2+UV.x)*1.21);
	glints += rim*rim*sky*vec3(0.16,0.18,0.27);
	vec3 color = (pigment+glints)*mix(vec3(1.0),vec3(0.53,0.34,0.51),UV.y);
	color *= 1.0-edge*smoothstep(0.68,1.0,rim);
	color = mix(color * fill, vec3(1.0,0.86,0.62),flash);
	if (ground_shadow > 0.) {
		float local = mix(1.0,0.67,smoothstep(0.61,1.0,SCREEN_UV.y));
		color *= mix(1.0,local,ground_shadow);
	}
	if (oblique > 0.00001) {
		float shadow = 1.-smoothstep(-128.,-12.,floor_z);
		if (n.y>0.42) color *= 1.-vec3(0.27,0.22,0.09)*shadow;
	}
	if (outdoors) {
		color *= vec3(1.026,1.023,1.028) - vec3(.19,.16,.072)*max(0.,shade);
		if (n.y>0.33 && shadow_count>0) {
			vec2 deck = plane-vec2(0.,floor_z*0.20552);
			float shadow = 0.;
			for (int i=0; i<shadow_count; i++) {
				vec4 c = occluders[i];
				vec2 d = vec2(deck.x-c.x,floor_z+12.)*c.z;
				float area = 1.-smoothstep(.043,1.,dot(d,d));
				float local = 1.-smoothstep(8.,42.,abs(deck.y-c.y));
				shadow = max(shadow,c.w*area*local);
			}
			color *= vec3(1.)-vec3(.49,.43,.235)*shadow;
		}
		vec3 reflection = vec3(0.);
		for (int i=0; i<lamp_count; i++) {
			vec4 b = beacons[i];
			vec2 drift = (b.xy-plane)*b.z;
			float a = max(0.,1.0-dot(drift,drift));
			vec3 dir = normalize(vec3(drift.x,-drift.y,0.23));
			float weight = a*a*abs(b.w)*max(0.18,dot(n,dir)+.34);
			reflection += (b.w<0.? vec3(.09,.58,.93):vec3(.81,.41,.068))*weight;
		}
		color += reflection / (1.0+0.74*reflection);
	}
	if (bounce.x>0.) {
		vec3 dir = normalize(vec3(bounce.w,0.03,.22));
		float shine_from_side = max(0.,dot(n,dir));
		color += bounce.rgb*(0.12+0.72*shine_from_side*shine_from_side);
	}
	color = mix(color,fog_color,haze);
	if (echo>0.0) {
		float luma = dot(color,vec3(0.44,0.42,0.14));
		color = mix(vec3(0.055,0.38,0.86),vec3(0.61,1.0,1.0),luma);
		color += smoothstep(0.46,0.95,rim)*vec3(0.5,0.77,0.86);
	}
	ALBEDO = OUTPUT_IS_SRGB ? color : pow(color,vec3(2.2));
}
