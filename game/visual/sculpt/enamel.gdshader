shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;

// Paint is authored in display colours. Compatibility renders in sRGB.
// UV.x = specular strength, UV.y = amount of indirect light occlusion.
uniform vec3 sun = vec3(-0.49, 0.77, 0.42);
uniform vec3 fill = vec3(0.99, 0.97, 1.0);
uniform vec3 gleam = vec3(1.0, 0.93, 0.72);
uniform float flash = 0.0;
uniform float edge = 0.5;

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
	ALBEDO = OUTPUT_IS_SRGB ? color : pow(color,vec3(2.2));
}
