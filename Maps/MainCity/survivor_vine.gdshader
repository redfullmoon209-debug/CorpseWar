shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform vec4 seasonal_tint : source_color=vec4(1.0);
uniform float wind_strength=0.45;
void vertex(){
 VERTEX.x+=sin(TIME*1.7+VERTEX.y*2.8+VERTEX.x*1.1)*0.065*wind_strength;
 VERTEX.z+=sin(TIME*2.1+VERTEX.y*3.7)*0.04*wind_strength;
}
void fragment(){ALBEDO=COLOR.rgb*seasonal_tint.rgb;ROUGHNESS=0.95;}
