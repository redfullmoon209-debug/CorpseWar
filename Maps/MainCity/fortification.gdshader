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
// World-space weathering: continuous across modular spans, no extra textures.
void fragment(){
 vec2 p=vec2(world_pos.x+world_pos.z*0.77,world_pos.y);
 float broad=noise2(p*0.48);
 float aggregate=noise2(p*4.2+vec2(19.0,7.0));
 float grit=noise2(p*27.0);
 float streak=noise2(vec2(p.x*5.8,p.y*0.29));
 float runoff=smoothstep(0.50,0.86,streak)*smoothstep(0.18,0.70,broad);
 float patches=smoothstep(0.46,0.78,broad)*smoothstep(0.27,0.76,aggregate);
 float seam=noise2(p*1.7+vec2(31.0,12.0));
 float fissures=(1.0-smoothstep(0.006,0.023,abs(seam-0.50)))*smoothstep(0.48,0.73,aggregate);
 float pits=smoothstep(0.76,0.96,grit);
 float steel=smoothstep(0.12,0.58,metal_amount);
 // Cold ash concrete and charcoal steel, with restrained earthy variation.
 vec3 c=base_color.rgb*mix(vec3(0.73,0.77,0.75),vec3(0.72,0.78,0.84),steel);
 c*=mix(0.77,1.12,broad)*mix(0.88,1.13,aggregate)*mix(0.87,1.10,grit);
 c=mix(c,c*vec3(0.46,0.51,0.46),runoff*0.70);
 c=mix(c,c*vec3(0.69,0.68,0.57),patches*0.42);
 c*=1.0-fissures*mix(0.40,0.08,steel)-pits*0.13;
 // Oxidation replaces exposed metallic response with rough, dull brown corrosion.
 float rust=steel*smoothstep(0.38,0.77,patches*0.65+runoff*0.65+aggregate*0.20);
 vec3 oxide=mix(vec3(0.075,0.042,0.027),vec3(0.24,0.115,0.045),aggregate);
 c=mix(c,oxide,rust*0.76);
 float wet=clamp(wetness,0.0,1.0);
 ALBEDO=c*seasonal_tint.rgb*mix(1.0,0.75,wet);
 METALLIC=metal_amount*(1.0-rust*0.85);
 ROUGHNESS=clamp(roughness_amount+(grit-0.5)*0.19+rust*0.25+runoff*0.08-wet*0.25,0.25,1.0);
}
