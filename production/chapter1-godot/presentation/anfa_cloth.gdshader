shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 tint : source_color = vec4(.78,.76,.70,1.0);
uniform float quilting = 0.0;
void fragment() {
	// UV-space pigment and weave stay attached to the skinned fabric.
	float broad=sin(UV.x*37.699+sin(UV.y*17.0)) * cos(UV.y*22.0);
	float weave=sin(UV.x*402.124)*sin(UV.y*310.0);
	float seam=pow(.5+.5*cos(UV.y*37.699),18.0)*quilting;
	ALBEDO=tint.rgb*(.94+.065*broad+.018*weave-.13*seam);
	ROUGHNESS=.86+.08*seam;
}
