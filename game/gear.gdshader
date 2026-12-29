shader_type spatial;
render_mode cull_disabled;
#include "res://inspect.gdshaderinc"
#include "res://noise.gdshaderinc"
#include "res://wind.gdshaderinc"
uniform sampler2D iron_nh : repeat_enable,filter_linear_mipmap;
uniform sampler2D iron_ar : repeat_enable,filter_linear_mipmap;
uniform sampler2D weave_nh : repeat_enable,filter_linear_mipmap;
uniform sampler2D weave_ar : repeat_enable,filter_linear_mipmap;
uniform sampler2D hide_nh : repeat_enable,filter_linear_mipmap;
uniform sampler2D hide_ar : repeat_enable,filter_linear_mipmap;
varying vec3 local;
varying vec3 axis;
varying float base;
void vertex(){
 if(UV.y>0.){vec2 w=breeze(MODEL_MATRIX[3].xz);VERTEX.x+=UV.y*w.x*(.68+.27*sin(VERTEX.x*16.+wind_clock*4.));VERTEX.z+=UV.y*(.76+.16*cos(wind_clock*6.))*length(w);}
 local=VERTEX;
 axis=NORMAL;
 base=(MODEL_MATRIX*vec4(VERTEX,1.)).y;
}
void fragment(){
 float k=UV.x;
 vec3 n=abs(axis);
 vec2 uv=(n.z>max(n.x,n.y)?local.xy:n.x>n.y?local.zy:local.xz);
 vec3 nh;
 vec3 ar;
 float gloss;
 if(k<.5){
  uv=uv*1.61+vec2(.45,.32);
  nh=texture(weave_nh,uv).rgb;
  ar=texture(weave_ar,uv).rgb;
  gloss=.86;
  RIM=.16;
  RIM_TINT=.81;
 }else if(k<1.5){
  nh=texture(iron_nh,uv*1.3).rgb;
  ar=texture(iron_ar,uv*1.3).rgb;
  gloss=.34;
  METALLIC=1.;
 }else{
  uv*=k>2.5?vec2(6.,.97):vec2(2.72);
  nh=texture(hide_nh,uv).rgb;
  ar=texture(hide_ar,uv).rgb;
  gloss=k>3.5?.19:k>2.5?.81:.48;
  if(k>2.5 && k<3.5){
   SPECULAR=.14;
  }
 }
 float relief=nh.z-.5;
 float edge=k>0.5&&k<1.5?clamp(length(fwidth(NORMAL))*.17,0.,.24):0.;
 float damp=1.-smoothstep(.02,.37,base);
 vec3 col=COLOR.rgb;
 col=mix(col,vec3(dot(col,vec3(.26,.63,.11))),.15);
 ALBEDO=col*(.84+.27*ar.b+.18*relief+.2*edge)*(1.-damp*.27);
 ROUGHNESS=clamp(gloss+.36*(ar.g-.56)-.14*edge-.12*damp,.14,.96);
 AO=.38+.62*ar.r;
 vec2 grain=(nh.xy-.5)*(.34+.61*(1.-smoothstep(.55,3.,length(VERTEX))));
 NORMAL=normalize(NORMAL+vec3(grain,0.));
 inspect_surface(ALBEDO,EMISSION,NORMAL,ROUGHNESS,AO);
}
