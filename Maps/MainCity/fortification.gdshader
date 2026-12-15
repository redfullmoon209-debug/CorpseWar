shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec4 base_color : source_color = vec4(0.5,0.5,0.5,1.0);
uniform vec4 seasonal_tint : source_color=vec4(1.0);
uniform float wetness=0.0;
uniform float metal_amount=0.0;
uniform float roughness_amount=0.85;
varying vec3 world_pos;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);}
void fragment(){
 vec2 p=vec2(world_pos.x+world_pos.z*0.77,world_pos.y);
 float broad=noise2(p*0.60);
 float grit=noise2(p*18.0);
 float streak=noise2(vec2(p.x*5.8,p.y*0.32));
 float stain=smoothstep(0.57,0.91,streak)*smoothstep(0.15,0.76,broad);
 vec3 c=base_color.rgb*mix(0.73,1.18,broad)*mix(0.82,1.13,grit);
 c=mix(c,c*vec3(0.61,0.65,0.57),stain*0.47);
 c=mix(c,vec3(0.25,0.15,0.085),metal_amount*stain*0.18);
 ALBEDO=c*seasonal_tint.rgb*mix(1.0,0.75,wetness);
 METALLIC=metal_amount;
 ROUGHNESS=clamp(roughness_amount+(grit-0.5)*0.14-wetness*0.25,0.25,1.0);
}
