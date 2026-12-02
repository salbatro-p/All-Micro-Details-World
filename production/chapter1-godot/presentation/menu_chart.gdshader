shader_type canvas_item;
float islands(vec2 p) {
	float ridge=sin(p.x*6.2+sin(p.y*5.0)*0.7)+cos(p.y*6.6+p.x*1.3)*0.84;
	float erosion=sin(p.x*13.5-p.y*11.2)*cos(p.y*10.2+p.x*6.1)*0.12;
	return ridge+erosion-0.9*length(p);
}
void fragment() {
	vec2 p=(UV-vec2(0.73,0.46))*vec2(2.05,1.36);
	float mass=islands(p*2.08);
	float iso=abs(fract(mass*7.7+0.5)-0.5);
	float width=clamp(fwidth(mass*7.7),0.018,0.35);
	float line=(1.0-smoothstep(width*0.3,width*1.55,iso))*smoothstep(0.11,0.42,mass);
	float banks=1.0-smoothstep(0.002,0.016,abs(mass-0.135));
	float extent=smoothstep(0.47,0.66,UV.x)*(1.0-smoothstep(0.58,1.12,length(p)));
	float grid=(1.0-smoothstep(0.0,0.012,min(abs(fract(p.x*10.0)-0.5),abs(fract(p.y*10.0)-0.5))));
	vec3 teal=vec3(0.34,0.71,0.61);
	vec3 brass=vec3(0.73,0.62,0.40);
	COLOR=vec4(mix(teal,brass,banks),clamp((line*0.48+banks*0.75+grid*0.09)*extent,0.0,0.7));
}