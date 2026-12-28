uniform int inspection=0;
void inspect_surface(inout vec3 base,inout vec3 glow,vec3 normal,float micro,float visibility){
 if(inspection>0){
  glow=inspection==1?base:inspection==2?vec3(micro):inspection==3?normal*.5+.5:vec3(visibility);
  base=vec3(0.);
 }
}
