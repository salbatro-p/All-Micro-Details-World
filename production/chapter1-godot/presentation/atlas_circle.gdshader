shader_type canvas_item;
uniform bool enabled=false;
uniform vec2 center_uv=vec2(0.0);
uniform vec2 radius_uv=vec2(0.1);
void fragment(){
	if(enabled){
		vec2 d=(SCREEN_UV-center_uv)/max(radius_uv,vec2(0.0001));
		if(abs(d.x)<=1.015 && abs(d.y)<=1.015 && length(d)>1.0){discard;}
	}
}
