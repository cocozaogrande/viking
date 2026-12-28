shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
uniform float density=.58;
void fragment(){
 vec2 v=UV*2.-1.;
 float g=max(0.,1.-dot(v,v));
 ALBEDO=vec3(.037,.043,.062);
 ALPHA=density*g*g;
}
