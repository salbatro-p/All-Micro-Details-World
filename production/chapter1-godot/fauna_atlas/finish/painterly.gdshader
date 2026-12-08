shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;
uniform sampler2D packed_detail : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 repeats=vec2(8.0,12.0);
uniform vec2 phase=vec2(0.0);
uniform float base_roughness=0.76;
uniform float relief=0.06;
uniform float detail_strength=0.75;
uniform float surface_specular=0.35;
void fragment(){
 vec3 tex=texture(packed_detail,UV*repeats+phase).rgb;
 ALBEDO=clamp(COLOR.rgb*mix(1.0,0.79+0.23*tex.r,detail_strength),vec3(0.0),vec3(1.0));
 ROUGHNESS=clamp(base_roughness+(tex.g-0.55)*0.24*detail_strength,0.09,1.0);
 METALLIC=0.0;
 SPECULAR=surface_specular;
 // View-space surface gradient; avoids dependence on absent mesh tangents.
 vec3 n=normalize(NORMAL);
 vec3 px=dFdx(VERTEX),py=dFdy(VERTEX);
 vec3 r1=cross(py,n),r2=cross(n,px);
 float det=dot(px,r1);
 float pixel_scale=sqrt(max(length(px)*length(py),0.00000001));
 float dhx=dFdx(tex.b),dhy=dFdy(tex.b);
 vec3 gradient=sign(det)*(dhx*r1+dhy*r2)*relief*pixel_scale;
 if(abs(det)>0.0000000001) NORMAL=normalize(n-gradient/max(abs(det),0.0000000001));
}
