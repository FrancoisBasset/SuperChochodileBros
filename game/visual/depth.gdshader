shader_type canvas_item;
render_mode unshaded;
uniform vec3 sunlight : source_color = vec3(1.,.98,.8);
uniform float phase = 0.;
uniform float energy = .22;
uniform float edge = .24;
uniform vec2 source = vec2(.15,0.);
uniform float parallax = 0.;
uniform float shafts = 1.;
uniform vec2 focus;
uniform vec2 flare = vec2(-1.);
uniform vec3 light_color : source_color = vec3(1.,.64,.25);
uniform float aspect = 1.7778;
void fragment() {
	vec2 uv = UV;
	vec2 d = uv - source;
	float ray = 0.;
	if (shafts>.0) {
		float x = (d.x + .21 + parallax) / (d.y + 1.37);
		ray = max(0., .45 * sin(x * 28. + phase * .14) + .36 * sin(x * 47. - phase * .23) + .15 * sin(x * 135. + phase * .11) + .22);
		ray *= shafts*(1.0 - smoothstep(.1,1.04,uv.y));
	}
	float sky = clamp(1.-length(d*vec2(1.75,1.0)),0.,1.);
	float rays = energy * (sky*sky + ray*.49);
	float dist = length((uv-flare)*vec2(aspect,1.));
	float fire = max(0.,1.-dist*3.1);
	float shade = smoothstep(.38,.77,length(uv-vec2(.5,.46))) * edge;
	float protect = smoothstep(.042,.137,distance(uv*vec2(aspect,1.),focus*vec2(aspect,1.)));
	float light = (fire * fire * .16 + rays)*(0.12+0.88*protect);
	vec3 tint = mix(sunlight,light_color,fire);
	COLOR = vec4(mix(vec3(.045,.058,.17),tint,light/(.001+light+shade)),light+shade);
}
