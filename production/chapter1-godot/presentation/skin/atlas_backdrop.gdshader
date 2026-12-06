shader_type canvas_item;
void fragment() {
	vec2 p=UV;
	float grain=fract(sin(dot(floor(p*vec2(640.0,360.0)),vec2(12.9898,78.233)))*43758.5453);
	float light=1.0-smoothstep(0.0,0.95,length((p-vec2(0.68,0.18))*vec2(1.0,0.85)));
	float contour=abs(fract((p.y+0.12*sin(p.x*8.0)+0.04*sin(p.x*18.0))*13.0)-0.5);
	float lines=(1.0-smoothstep(0.0,0.028,contour))*smoothstep(0.15,0.95,p.x);
	vec3 ink=mix(vec3(0.025,0.055,0.078),vec3(0.085,0.16,0.18),light);
	ink+=vec3(0.005,0.009,0.009)*(grain-0.5)+vec3(0.015,0.030,0.025)*lines;
	COLOR=vec4(ink,0.97);
}
