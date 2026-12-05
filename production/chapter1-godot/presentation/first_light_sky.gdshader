shader_type sky;
render_mode use_debanding;
uniform float overcast = 0.0;
uniform vec2 cloud_offset = vec2(0.0);
uniform vec3 sun_direction = vec3(-0.650,0.485,0.585);

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}
float brush(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash21(i),hash21(i+vec2(1.,0.)),f.x),
		mix(hash21(i+vec2(0.,1.)),hash21(i+vec2(1.)),f.x),f.y);
}
void sky() {
	vec3 d = normalize(EYEDIR);
	float h = max(d.y,0.0);
	vec3 sun = normalize(sun_direction);
	float facing = clamp(dot(d,sun),0.,1.);
	vec3 ink = vec3(.065,.30,.57);
	vec3 mist = mix(vec3(.60,.78,.89),vec3(.89,.79,.62),pow(facing,4.0));
	vec3 color = mix(mist,ink,smoothstep(-.025,.67,d.y));
	// A painted cloud sheet. Direction-only projection, no horizon poles or time-dependent game state.
	vec2 q = d.xz / max(h+.24,.24)+cloud_offset;
	float mass = brush(q*vec2(1.5,2.2)+vec2(2.0,9.3));
	float stroke = brush(q*vec2(4.5,12.1)+vec2(7.1,2.0));
	float fringe = brush(q*vec2(13.,32.));
	float f = mass*.64+stroke*.26+fringe*.10;
	float cloud = smoothstep(.47,.72,f) * smoothstep(.012,.10,d.y) * (1.-smoothstep(.66,.97,h));
	vec3 shade = mix(vec3(.49,.61,.73),vec3(.74,.68,.61),pow(facing,3.));
	vec3 lit = mix(vec3(.86,.92,.97),vec3(.99,.88,.71),pow(facing,5.));
	// Soft painted cloud edges and brighter sunward rims, using the existing noise.
	float rim=smoothstep(.45,.53,f)*(1.-smoothstep(.53,.62,f))*cloud;
	color = mix(color,mix(shade,lit,smoothstep(.44,.72,f)),cloud*.80);
	color += vec3(.16,.085,.032)*rim*pow(facing,3.0);
	color = mix(color,vec3(.63,.72,.73), (1.-smoothstep(.015,.14,h))*.13*(1.-pow(facing,4.0)));
	color += vec3(.35,.20,.075)*pow(facing,34.);
	color += vec3(.98,.74,.38)*smoothstep(.9993,.99978,facing);
	vec3 rain_sky=mix(vec3(.45,.53,.60),vec3(.20,.29,.38),smoothstep(0.0,.8,h));
	rain_sky+=vec3(.11,.10,.08)*f;
	COLOR=mix(color,rain_sky,overcast*.88);
}