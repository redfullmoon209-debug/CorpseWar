shader_type spatial;
render_mode cull_disabled;
uniform sampler2D weather : filter_linear_mipmap, repeat_disable;
uniform sampler2D relief : filter_linear_mipmap, repeat_disable;
varying vec3 wp;
varying vec3 wn;
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec3 n=abs(wn);
 vec2 st=n.y>0.65?wp.xz:(n.x>n.z?wp.zy:wp.xy);
 float m=round(COLOR.a*3.);
 bool glass=m==2. && COLOR.b<0.22 && COLOR.r<0.15 && COLOR.b>COLOR.r;
 vec2 tile=glass?vec2(1.,1.):vec2(mod(m,2.),step(1.5,m));
 vec2 uv=st/5.6;
 if(n.y>0.65){uv+=vec2(sin(st.y*.61+st.x*.14),cos(st.x*.51))*.085;}
 vec2 at=(tile+0.008+fract(uv)*0.984)*0.5;
 vec3 a=textureGrad(weather,at,dFdx(uv)*0.5,dFdy(uv)*0.5).rgb;
 vec3 b=textureGrad(relief,at,dFdx(uv)*0.5,dFdy(uv)*0.5).rgb;
 vec3 base=COLOR.rgb;
 float wet=(m==1.&&n.y>.7)?smoothstep(.38,.74,1.-a.g)*(.6+.4*cos(st.x*.29+st.y*.52)):0.;
 if(m==2.&&!glass){base=mix(base,vec3(.42,.19,.09),b.b*.84);}
 float edge=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),4.);
 ALBEDO=base*(a.r*1.15+.06)*mix(1.,.78,wet);
 ROUGHNESS=m==0.?.89:(m==1.?mix(.83,.15,wet):a.g);
 METALLIC=glass?.46:(m==2.?.53:wet*.32);
 AO=a.b;
 vec3 tx=n.y>.65?vec3(1.,0.,0.):(n.x>n.z?vec3(0.,0.,1.):vec3(1.,0.,0.));
 vec3 ty=n.y>.65?vec3(0.,0.,1.):vec3(0.,1.,0.);
 vec3 perturb=(VIEW_MATRIX*vec4(tx*(b.r-.49)+ty*(b.g-.49),0.)).xyz;
 NORMAL=normalize(NORMAL+perturb*(glass?.18:.72));
 float glow=0.78+0.22*sin(TIME*4.2+wp.x*.1);
 EMISSION=m==3.?base*(base.r>base.g*1.9?glow*1.65:1.15):vec3(.14,.19,.23)*edge*(wet+(glass?.62:0.));
}
