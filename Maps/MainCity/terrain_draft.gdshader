shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
// Neutral default: recolor materials without modifying approved geometry.
uniform vec3 city_tint : source_color = vec3(1.0);
uniform vec3 forest_tint : source_color = vec3(1.0);
uniform vec3 horizon_tint : source_color = vec3(1.0);
varying vec3 p;
void vertex(){p=VERTEX;}
float hash(vec2 a){return fract(sin(dot(a,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 a){vec2 i=floor(a),f=fract(a);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);}
void fragment(){
 float grain=n(p.xz*16.0);
 float patch=n(p.xz*0.58);
 float a=atan(p.z,p.x);
 float edge=72.0+31.0*pow(max(0.0,-cos(a)),4.0)+3.0*sin(a*3.0)+2.0*cos(a*5.0);
 float city=1.0-smoothstep(edge-3.0,edge+3.0,length(p.xz));
 float far_mix=smoothstep(248.0,252.0,max(abs(p.x),abs(p.z)));
 vec3 tint=mix(mix(forest_tint,city_tint,city),horizon_tint,far_mix);
 ALBEDO=COLOR.rgb*mix(0.70,1.15,patch)*mix(0.82,1.14,grain)*tint;
 ROUGHNESS=0.94;
 SPECULAR=0.22;
}
