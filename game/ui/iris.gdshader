shader_type canvas_item;
render_mode unshaded;

// A scalloped window cut into three layers of coloured enamel. All distances
// are logical screen units so that the bands keep their width on tablets.
uniform vec2 extent;
uniform vec2 pivot;
uniform float angle;
uniform float radius;
uniform vec3 trim : source_color;
uniform vec3 wash : source_color;
uniform bool cheap;

void fragment() {
	vec2 relative = UV*extent - pivot;
	float r = length(relative);
	float azimuth = atan(relative.y, relative.x + .00001) + angle;
	float wave = cos(6.*azimuth);
	float d = r - radius * (.973 + .054*wave + .033*cos(3.*azimuth-.6));
	float aa = max(.8,fwidth(d)*.7);
	float glow = max(0.,1.-max(0.,d)*.008);
	vec3 paper = mix(vec3(.048,.080,.215), wash, .23+.19*UV.x+.10*(1.-UV.y));
	if (!cheap) {
		// Golden sunburst with widely spaced, drifting glints of reflected light.
		float ray = .5+.5*cos(21.*azimuth+.54*wave);
		paper += wash*(.069*smoothstep(.57,.63,ray)+.062*glow);
		float twirl = smoothstep(.47,.54,.5+.5*sin(azimuth*34.+angle*7.));
		paper += trim*.46*twirl*(1.-smoothstep(1.,2.8,abs(d-34.)));
	}
	paper += trim*(.11*glow*glow);
	vec3 saucer = mix(trim,vec3(1.),.19+.23*sin(azimuth*3.5+angle));
	vec3 col = mix(vec3(.98,.996,1.),saucer,smoothstep(3.,4.5,d));
	col = mix(col,trim*.66,smoothstep(12.,13.5,d));
	col = mix(col,paper,smoothstep(17.,19.,d));
	col += vec3(.98,.85,.39)*(1.-smoothstep(.15,2.1,abs(d-25.)));
	COLOR=vec4(col, smoothstep(-aa,aa,d));
}
