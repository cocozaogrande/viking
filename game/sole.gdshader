shader_type spatial;
render_mode depth_draw_never;
uniform float density=.48;
uniform sampler2D field:repeat_enable,filter_linear;
void fragment(){
 vec2 p=UV*2.-1.;
 float n=texture(field,UV*.083).r;
 float rim=length(vec2(p.x*(1.2+.21*p.y),p.y*1.12))+.35*(n-.5);
 ALPHA=density*(1.-smoothstep(.76,1.,rim))*(.64+.36*n);
 ALBEDO=vec3(.075,.051,.039);
 ROUGHNESS=.23+n*.25;
}
