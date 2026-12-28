shader_type spatial;
varying vec3 coord;
void vertex(){coord=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 float x=coord.x;
 float z=coord.z;
 float u=x*250.+4.*sin(2.3*z+sin(x*5.))+2.*sin(7.*z+24.*x);
 float ring=sin(u+1.6*sin(u*.7))*.5+.5;
 float grit=fract(sin(dot(floor(coord.xz*245.),vec2(41.3,58.3)))*17868.);
 float shade=.54+.17*sin(floor(x*5.+.5)*325.)+.17*ring+.16*grit;
 ALBEDO=mix(vec3(.14,.09,.09),vec3(.61,.42,.29),shade);
 ROUGHNESS=.38+.4*ring;
}
