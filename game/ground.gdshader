shader_type spatial;
uniform int region=0;
#include "res://noise.gdshaderinc"
#include "res://inspect.gdshaderinc"
uniform sampler2D drain : filter_linear,repeat_enable;
uniform sampler2D flow : filter_linear,repeat_enable;
uniform sampler2D soil : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D soil_nh : filter_linear_mipmap,repeat_enable;
uniform sampler2D soil_ar : filter_linear_mipmap,repeat_enable;
uniform sampler2D grit : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D grit_nh : filter_linear_mipmap,repeat_enable;
uniform sampler2D grit_ar : filter_linear_mipmap,repeat_enable;
uniform bool relief=true;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 p=world.xz;
 vec2 loc=p/36.+.5;
 vec4 basin=texture(drain,loc);
 vec3 runoff=texture(flow,loc).rgb;
 vec4 low=texture(field,loc*2.);
 vec2 uv=p*.52+.052*(low.xy-.5);
 vec2 dv=(INV_VIEW_MATRIX*vec4(VIEW,0.)).xz;
 float near_fade=1.-smoothstep(1.,4.,length(VERTEX));
 vec2 grad_x=dFdx(uv),grad_y=dFdy(uv);
 if(relief && near_fade>.01){
  vec2 ray=.009*near_fade*dv/max(.32,dot(NORMAL,VIEW));
  float z=1.;
  for(int i=0;i<7;i++){
   if(textureGrad(soil_nh,uv,grad_x,grad_y).b>=z){break;}
   uv-=ray/7.; z-=1./7.;
  }
 }
 vec2 alt=mat2(vec2(.8,.6),vec2(-.6,.8))*uv*1.18;
 vec3 a=texture(soil_nh,uv).rgb;
 vec3 b=texture(grit_nh,alt).rgb;
 float rock=smoothstep(.35,.69,low.a+.28*(b.b-a.b)+.27*basin.g-.17*runoff.r);
 float h=mix(a.b,b.b,rock);
 float wet=smoothstep(.48,.8,.55*basin.a+.27*runoff.r+.55*low.r+.21*basin.b-.32*h);
 vec3 col=mix(texture(soil,uv).rgb,texture(grit,alt).rgb,rock);
 vec2 ar=mix(texture(soil_ar,uv).rg,texture(grit_ar,alt).rg,rock);
 float r=length(p)+(region==4?4.5:0.);
 float line=min(abs(r-12.06),abs(r-11.91));
 float paint=(1.-smoothstep(.018,.035,line))*smoothstep(.32,.65,h+low.y*.15);
 vec2 detail=mix(a.rg-.5,mat2(vec2(.8,-.6),vec2(.6,.8))*(b.rg-.5),rock)*1.32;
 vec3 n=normalize(vec3(detail.x,1.,-detail.y));
 vec3 mapped=mat3(VIEW_MATRIX)*n;
 NORMAL=normalize(mix(NORMAL,mapped,.86*(1.-wet*.95)));
 ALBEDO=mix(col*(.82+.24*low.a)*(1.-.43*wet),vec3(.64,.48,.32),paint*.79);
 ALBEDO*=mix(vec3(1.),vec3(.63,.82,.52),smoothstep(11.5,13.,r)*basin.b);
 ROUGHNESS=mix(clamp(ar.y+.06,.56,.98),.105+.12*h,wet);
 METALLIC=0.;
 AO=clamp(ar.r+.08,.3,1.);
 if(region==1){
  ALBEDO=vec3(.8,.93,1.)*dot(col,vec3(.3,.55,.15))*.6;
  ROUGHNESS=.26+ar.y*.21;
 }else if(region==2){
  float moss=smoothstep(.34,.71,low.r+basin.g*.4+.17*h);
  float dapples=smoothstep(.27,.66,texture(field,p*.049).a);
  ALBEDO=mix(col*vec3(1.23,.96,.46),vec3(.256,.332,.083)*(.71+.51*h),moss)*(.69+.54*dapples);
  ROUGHNESS=.78+.17*h;
 }else if(region==3){
  float drift=smoothstep(.32,.59,low.a*.63+basin.a*.37+.22*h);
  ALBEDO=mix(col*.61,vec3(.56,.633,.723)*(.82+.24*h),drift);
  ROUGHNESS=mix(.31,.88,drift);
  NORMAL=normalize(mix(NORMAL,mat3(VIEW_MATRIX)*vec3(0.,1.,0.),drift*.73));
 }
 if(region==4){
  float path=min(abs(p.x),abs(p.y));
  float turf=smoothstep(2.,4.,path+low.g+h)*smoothstep(12.,16.,r);
  ALBEDO=mix(ALBEDO,vec3(.22,.245,.064)*(.41+low.r*.56+h*.64),turf*.76);
 }
 inspect_surface(ALBEDO,EMISSION,NORMAL,ROUGHNESS,AO);
}
