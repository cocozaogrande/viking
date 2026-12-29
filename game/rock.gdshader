shader_type spatial;
uniform int region=0;
render_mode cull_disabled;
#include "res://inspect.gdshaderinc"
uniform sampler2D gneiss:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D gneiss_nh:repeat_enable,filter_linear_mipmap;
uniform sampler2D gneiss_ar:repeat_enable,filter_linear_mipmap;
varying vec3 p;
varying vec3 n;
vec3 tri(sampler2D tex,vec3 w){
 return texture(tex,p.yz).rgb*w.x+texture(tex,p.xz).rgb*w.y+texture(tex,p.xy).rgb*w.z;
}
void vertex(){p=VERTEX*.62;n=NORMAL;}
void fragment(){
 vec3 w=pow(abs(n),vec3(4.));
 w/=max(.001,dot(w,vec3(1.)));
 vec3 nh=tri(gneiss_nh,w);
 vec3 ar=tri(gneiss_ar,w);
 float wet=1.-smoothstep(-.06,.19,p.y);
 ALBEDO=tri(gneiss,w)*(.89+COLOR.r*.48)*(1.-wet*.34);
 ROUGHNESS=clamp(ar.g-.38*wet,.19,.95);
 AO=ar.r*.83+.17;
 vec2 micro=(nh.rg-.5)*1.3;
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(micro.x,micro.y*w.z,-micro.y*w.y));
 if(region==3){
  float snow=smoothstep(.27,.68,n.y+.36*(ar.g-.5));
  ALBEDO=mix(ALBEDO*.42,vec3(.71,.81,.94),snow);
 }
 inspect_surface(ALBEDO,EMISSION,NORMAL,ROUGHNESS,AO);
}
