shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
varying vec3 p;
void vertex(){p=VERTEX;}
float hash(vec2 a){return fract(sin(dot(a,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 a){vec2 i=floor(a),f=fract(a);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);}
void fragment(){
 float grain=n(p.xz*16.0);
 float patch=n(p.xz*0.58);
 ALBEDO=COLOR.rgb*mix(0.70,1.15,patch)*mix(0.82,1.14,grain);
 ROUGHNESS=0.94;
 SPECULAR=0.22;
}
