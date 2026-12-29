shader_type spatial;
uniform int region=0;
#include "res://inspect.gdshaderinc"
uniform sampler2D oak:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D oak_nh:filter_linear_mipmap,repeat_enable;
uniform sampler2D oak_ar:filter_linear_mipmap,repeat_enable;
uniform int kind=0;
varying vec3 pos;
varying vec3 local;
varying vec3 axis;
void vertex(){local=VERTEX;axis=NORMAL;pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 float plank=floor(pos.x*5.+.5);
 vec2 uv=vec2(pos.x*.51,pos.z*.5+fract(plank*4.172));
 float edge=abs(local.x)/.096;
 if(kind!=0){
  uv=vec2(atan(local.x,local.z)*.81+fract(MODEL_MATRIX[3].x*1.7),pos.y*.61);
  edge=0.;
 }
 vec3 c=texture(oak,uv).rgb;
 vec3 nt=texture(oak_nh,uv).rgb;
 vec2 ar=texture(oak_ar,uv).rg;
 float wet=1.-smoothstep(-.02,.29,pos.y);
 float worn=smoothstep(.92,1.,edge)*nt.z;
 ALBEDO=c*vec3(.96,.85,.75)*(.84+.15*nt.z+.27*worn-.38*wet);
 ROUGHNESS=clamp(ar.y*.84+.2-.24*wet,.22,.95);
 AO=ar.r*.65+.35;
 if(kind==2){
  ALBEDO=vec3(.28,.235,.19)*(.82+.37*nt.z);
  METALLIC=1.;
  ROUGHNESS=.37+.24*ar.g;
 }
 vec3 tang=abs(axis.y)>.5?vec3(1.,0.,0.):normalize(vec3(axis.z,0.,-axis.x));
 vec3 normal=normalize(axis+tang*(nt.r-.5)*.86+cross(axis,tang)*(nt.g-.5)*.86);
 NORMAL=normalize(mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*normal);
 if(region==1){ALBEDO*=vec3(.66,.74,.82);ROUGHNESS*=.65;}
 if(region==2&&kind!=2){ALBEDO*=vec3(1.,.92,.61);}
 if(region==3&&kind!=2){
  float frost=smoothstep(.29,.69,nt.z+.35*axis.y);
  ALBEDO=mix(ALBEDO*.56,vec3(.67,.76,.86),frost);
  ROUGHNESS=.72+.16*ar.g;
 }
 inspect_surface(ALBEDO,EMISSION,NORMAL,ROUGHNESS,AO);
}
