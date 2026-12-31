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
uniform vec2 lamp = vec2(-600.,-600.);
uniform vec2 inverse_aspect = vec2(1.,1.);
uniform float ground_shadow = 0.;
uniform float phase = 0.;
uniform float breeze = 0.;
uniform float light_power = 0.;
uniform float oblique=0.;
uniform float visible_width=1280.;
varying vec3 pos;
varying float floor_z;

void vertex() {
	vec3 at = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	VERTEX.x += breeze * max(0.,VERTEX.y) * (sin(phase * 2.8 + at.x * 0.02) + 0.35*sin(phase * 4.4 + at.z * .021));
	pos = at;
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
	if (light_power>0.) {
		float d = distance(SCREEN_UV*inverse_aspect,lamp);
		color += max(0.,1.0-d*4.8)*vec3(0.41,0.23,0.065)*light_power;
	}
	if (oblique > 0.00001) {
		float transition = smoothstep(-110.,-22.,floor_z);
		float shadow = 1.-smoothstep(-128.,-12.,floor_z);
		if (n.y>0.42) color *= 1.-vec3(0.24,0.21,0.11)*shadow;
	}
	color = mix(color,fog_color,haze);
	if (echo>0.0) {
		float luma = dot(color,vec3(0.44,0.42,0.14));
		color = mix(vec3(0.055,0.38,0.86),vec3(0.61,1.0,1.0),luma);
		color += smoothstep(0.46,0.95,rim)*vec3(0.5,0.77,0.86);
	}
	ALBEDO = OUTPUT_IS_SRGB ? color : pow(color,vec3(2.2));
}
